extends RefCounted
## Session: the only path from player intent and elapsed time to the world (FT-02 §7, §9.5, §10;
## K-11, K-15..K-17, U-06, U-13). Commands, online ticks and catch-up batches all run on a candidate
## copy; online and offline use the same OperatingStep (core Tick + FT05 recovery). A candidate that must be saved is committed as a
## new generation and only then published to memory. A failed commit enters HALTED: memory keeps the
## state before the candidate, every command is refused and the candidate is kept fixed for retry().
## States (FT-02 §10.3): boot | error | blocked | readonly | recovering | ready (= ONLINE) | bankrupt
## | halted. Manual repair / cancel / generator switch and the manual new round (§10.6) are here;
## auto-maintenance, first aid and bankruptcy detection are FT-05 (not here).
## Layout transactions (FT-07 checklist v0.2 §6, §7.2 I/L, §8): layout_quote / layout_issue_nonce /
## layout_drop_nonce / layout_apply; the receipts are the trusted layout_txn_log (L) of the published world.

signal changed

const Catalog = preload("res://src/formal/content/catalog.gd")
const SaveRoot = preload("res://src/formal/save/save_root.gd")
const WorldStore = preload("res://src/formal/save/world_store.gd")
const World = preload("res://src/formal/model/world.gd")
const Commands = preload("res://src/formal/model/commands.gd")
const Econ = preload("res://src/formal/model/econ.gd")
const Tick = preload("res://src/formal/model/tick.gd")
const OperatingStep = preload("res://src/formal/model/operating_step.gd")
const Tech = preload("res://src/formal/model/tech.gd")
const Dec = preload("res://src/formal/model/dec.gd")
const Layout = preload("res://src/formal/model/layout.gd")
const Observations = preload("res://src/formal/session/observations.gd")
const SingleSale = preload("res://src/formal/model/single_sale.gd")
const Progress = preload("res://src/formal/model/progress.gd")
const BlueprintStore = preload("res://src/formal/save/blueprint_store.gd")

const BATCH := 3600
## §8: random draws per issued nonce before NONCE_GENERATION_FAILED.
const NONCE_TRIES := 16
const SAVE_EVERY := 15
const TICK_US := 1000000
## Recovery triggers (FT-02 §10.3; thresholds are U-15 candidates for FT-11).
const LONG_FRAME_US := 5000000
const SKEW_MS := 2000
## FT05-IR-02 S1, P-2 (b): ONLINE world-changing commands held while a tick job runs.
const QUEUE_MAX := 16
const FAR_US := 1 << 62

var state := "boot"
var message := ""
var notes: Array = []
var cat = null
var eco = null
var store = null
var root := ""
var root_mode := ""
## Memory: the published world, the only source for the UI (FT-02 §10.4).
var world: Dictionary = {}
## Candidate frozen by a failed commit (HALTED); retry() commits exactly this payload again.
var pending: Dictionary = {}
## true when the frozen candidate is a new round: retry() rebuilds it with the retry-time now.
var pending_new_round := false
var last_saved_seq := 0
## t of the checkpoint (highest committed generation). Online, memory leads it by at most 14 ticks.
var ckpt_t := 0
## true when another writer holds the lock (readonly, or new-save blocked); takeover() applies.
var lock_conflict := false
## Clocks (FT-02 §10.1): wall in ms since the Unix epoch, monotonic in µs. Tests replace both.
var wall_clock: Callable = func(): return WorldStore._now_ms()
var mono_clock: Callable = func(): return Time.get_ticks_usec()
## Real-time budget of catch-up work per frame(); a batch may span frames (memory changes only at
## its commit). At least one tick runs per frame.
var budget_us := 8000
## UI-IMPL-R3 R3 (performance): RECOVERING spends RECOVER_BUDGET_FACTOR x budget_us per frame (24 ms in
## production): operations are paused during catch-up and only the progress is drawn, so a longer slice
## shortens the catch-up; results do not depend on the slice (batches and commits are the same, only the
## frame they finish in moves). A test that sets budget_us = 0 still gets the minimal step.
const RECOVER_BUDGET_FACTOR := 3
## Set by the main scene on platform resume / focus-in (FT-02 §10.3 trigger 1).
var resume_hint := false
## true after a catch-up job finished with a report the UI has not shown yet.
var report_new := false
## Presentation only; never saved or used by Tick. A step is exposed only with its published world.
var last_step: Dictionary = {}
var _saving_step: Dictionary = {}
var _batch_step: Dictionary = {}
## Completed, committed jobs from one recovery episode. Keep all jobs until ONLINE, so a short
## tail job cannot replace the long recovery result. This does not change persisted last_report.
var _recovery_reports: Array = []
var _completed_recoveries: Array = []
## Presentation-only list of repairs completed during offline catch-up batches (never persisted to world-*.json).
var _batch_repaired_events: Array = []
var _pending_repaired_events: Array = []
var offline_repaired_events: Array = []
## FT-06 K4d (contract §3.2 成功保存／通知): earned of the last trusted saved world, and the ids a
## successful save newly persisted that the UI has not taken yet (unique, ACH_IDS order, ≤ 6). Memory
## only: an unsaved earned id, a failed save or a frozen pending raises nothing; a retry raises its
## frozen delta once, when it commits; a load or new process only reads the saved set (no replay).
var _saved_earned: Array = []
var _achievements: Array = []
## FT-06 K4f: the same for tutorials (world.tutorial.completed): the last trusted saved set and the ids a
## successful save newly persisted, not taken yet (unique, TUT_IDS order, ≤ 8). Same producer
## (_published) and one consumer (take_completions) as the achievements above.
var _saved_completed: Array = []
var _tutorials: Array = []
## FT-06 K4f (§5.2 图纸来源桥, UI serial gate): the last bridge record of this start(), {} when none:
## {status, receipt}; status as save_blueprint's tutorial. Read through tutorial_bridge().
var _bridge: Dictionary = {}
## FT-06 K4e: the BlueprintStore whose real saves the TUT-07 bridge records (one per opened store).
var _blueprints = null
var _mono_last := 0
var _wall_last := 0
var _acc_us := 0
## Running catch-up batch: a private copy of memory being stepped ({} when none) and its sums.
var _batch: Dictionary = {}
## FT-06 Q1: _batch as it was before the running tick job began (begin() moves t at once, and the
## job may span frames), the `before` of that step's progress candidate.
var _batch_before: Dictionary = {}
var _batch_stop := 0
var _batch_rep := {}
var operating = OperatingStep.new()
## FT05-IR-02 S1: the tick being worked on is a job of `operating` (at most one): "online" steps
## _job_w, a copy of memory; "batch" steps _batch. Until it ends, memory, last_step, the reports and
## the save stay as they were; a fault, a recovery trigger, start() or shutdown() drops it uncommitted.
var _job_kind := ""
var _job_w: Dictionary = {}
## P-2 (b): ONLINE commands that change the world (submit, layout_apply, new_round) made while a job
## runs or earlier ones still wait, oldest first: {id, kind, ...arguments}. Once the job has ended one
## runs per frame, checked again on the world the job left; a state other than ONLINE refuses the rest.
## Their results wait for take_command_results().
var _queue: Array = []
var _queue_results: Array = []
var _queue_id := 0
var _draining := false
## I (§7.2): at most one issued, not yet ended layout confirmation, nonce -> {field, quote_key,
## intent_hash, intent}; intent is the session's own deep copy of the normalised intent.
var layout_issued: Dictionary = {}
## The layout transaction frozen with `pending` by a failed save (HALTED): {nonce, field, quote_key,
## receipt}; {} otherwise. Cleared when that candidate is committed or a world is loaded again.
var layout_pending: Dictionary = {}
## true once this start() holds a world that was loaded and validated, or committed: only then is its
## layout_txn_log a trusted L for receipts (§6.1 row 0).
var _trusted := false
## 16 random bytes per call (§8). Tests replace it; never a timestamp fallback.
var nonce_bytes: Callable = func(): return Crypto.new().generate_random_bytes(16)
var observations = Observations.new()
var _obs_pending: Dictionary = {}
var _obs_batch: Dictionary = {}
var _obs_before: Dictionary = {}
var _obs_new_round := false


func start(args: PackedStringArray, content_dir: String = Catalog.DEFAULT_DIR) -> void:
	observations = Observations.new()
	_obs_pending={}; _obs_batch={}; _obs_before={}; _obs_new_round=false
	operating = OperatingStep.new()
	_job_kind = ""
	_job_w = {}
	_queue = []
	_queue_results = []
	_draining = false
	pending = {}
	pending_new_round = false
	layout_issued = {}
	layout_pending = {}
	_trusted = false
	_batch = {}
	_batch_before = {}
	_batch_repaired_events = []
	_pending_repaired_events = []
	offline_repaired_events = []
	resume_hint = false
	report_new = false
	last_step = {}
	_saving_step = {}
	_batch_step = {}
	_recovery_reports = []
	_completed_recoveries = []
	_saved_earned = []
	_achievements = []
	_saved_completed = []
	_tutorials = []
	_bridge = {}
	_blueprints = null
	var lr: Dictionary = Catalog.load_dir(content_dir)
	if not lr["ok"]:
		# Fail closed before the save root is even resolved.
		_to("error", "内容校验失败：%s：%s" % [lr["error_file"], lr["error"]])
		return
	var er: Dictionary = Econ.load_dir(content_dir)
	if not er["ok"]:
		_to("error", "内容校验失败：" + er["error"].replace("|", "："))
		return
	cat = lr["catalog"]
	eco = er["eco"]
	var rr := SaveRoot.resolve(args)
	if not rr["ok"]:
		_to("error", "存档目录无效：" + rr["error"])
		return
	root = rr["root"]
	root_mode = rr["mode"]
	store = WorldStore.new(cat, root)
	var o: Dictionary = store.open()
	notes = o["notes"]
	lock_conflict = not store.locked and store.ro_reason == ""
	match o["status"]:
		"new":
			if o["readonly"]:
				_to("blocked", "无法创建新档：" + store.ro_reason if store.ro_reason != "" \
					else "存档目录被另一个窗口占用，无法创建新档")
				return
			var w := World.new_world(cat, wall_clock.call(), false)
			var c: Dictionary = store.commit(w)
			if not c["ok"]:
				if store.ro_reason != "":
					_to("blocked", "无法创建新档：" + store.ro_reason)
					return
				pending = w
				_to("halted", "保存故障：" + c["error"])
				return
			_published(c)
			_resume("新档已创建")
		"loaded", "recovered":
			world = o["world"]
			_trusted = true
			_saved_earned = Progress.earned_of(world)
			_saved_completed = Progress.completed_of(world)
			last_saved_seq = world["seq"]
			ckpt_t = world["t"]
			observations.reset(world)
			if o["readonly"]:
				_to("readonly", "只读：" + store.ro_reason if store.ro_reason != "" \
					else "只读：另一个窗口可能正在使用此存档")
			else:
				_resume("已从上一份存档恢复" if o["status"] == "recovered" else "已加载存档")
		"blocked_future":
			_to("blocked", "存档来自更新版本，原文件已保留")
		"blocked_mismatch":
			_to("blocked", "存档的规则或内容版本不符，原文件已保留")
		_:
			_to("blocked", "存档全部无效，原文件全部保留")


## READ_ONLY and BANKRUPT end every uncommitted confirmation (§7.2); neither state has a pending save.
## Leaving ONLINE refuses every held command with the new state's refusal (P-2 b).
func _to(s: String, msg: String) -> void:
	if _trusted and s == "recovering" and not observations.epoch.is_empty():
		observations.begin_recovery(world)
	elif _trusted and s in ["ready","bankrupt"] and observations.in_recovery:
		observations.end_recovery(world)
	state = s
	message = msg
	if s == "readonly" or s == "bankrupt":
		layout_issued = {}
		layout_pending = {}
	if s != "ready" and not _queue.is_empty():
		var q := _queue
		_queue = []
		for e in q:
			_queue_results.append(_qres(e, _txn([_refusal()]) if e["kind"] == "layout_apply" \
				else {"ok": false, "reasons": [_refusal()]}))
	changed.emit()


static func _r(code: String, arg = null) -> Dictionary:
	return {"code": code, "arg": arg}


## Why a command is refused in the current (non-ONLINE) state.
func _refusal() -> Dictionary:
	match state:
		"halted":
			return _r("HALTED")
		"recovering":
			return _r("RECOVERING")
		"bankrupt":
			return _r("BANKRUPT")
	return _r("READ_ONLY")


## cmd: "build" [fid, kind, x, y, rot] | "move" [id, fx, fy, frot, tx, ty, trot]
##    | "buy_expansion" [fid, eid] | "research" [node id] | "priority" [fid, "sale"|"research"]
##    | "repair" [id, expect_status] | "cancel_repair" [id] | "gen_on" [id, bool]
##    | "tutorial" [action, subject] (FT-10 T1a, see _tutorial).
## Returns {ok, reasons}. The new round is new_round(), not a submit command.
## Only ONLINE accepts commands (U-06: none while RECOVERING). A command runs on a copy of memory
## (which may lead the checkpoint by unsaved online ticks) and is saved at once (U-13).
## While a tick job runs it is held instead (P-2 b): QUEUED with its id, or QUEUE_FULL.
func submit(cmd: String, a: Array) -> Dictionary:
	if state != "ready":
		return {"ok": false, "reasons": [_refusal()]}
	if cmd == "tutorial":
		return _tutorial(a)
	if cmd == "task_reward":
		return _task_reward(a)
	if cmd == "onboarding":
		return _onboarding(a)
	if cmd == "migrate_legacy_onboarding":
		return _migrate_legacy_onboarding(a)
	if _queuing():
		return _enqueue({"kind": "submit", "cmd": cmd, "a": a.duplicate(true)}, {"ok": false, "reasons": []})
	var res: Dictionary
	match cmd:
		"build":
			res = Commands.build(cat, world, a[0], a[1], a[2], a[3], a[4])
		"move":
			res = Commands.move(cat, world, a[0], a[1], a[2], a[3], a[4], a[5], a[6])
		"buy_expansion":
			res = Commands.buy_expansion(cat, world, a[0], a[1])
		"enable_field":
			res = Commands.enable_field(cat, world, a[0] if a.size() == 1 else null)
		"research":
			res = Tech.research(cat, world, a[0])
		"priority":
			res = Commands.set_priority(world, a[0], a[1])
		"repair":
			res = Commands.repair(cat, world, a[0], a[1])
		"cancel_repair":
			res = Commands.cancel_repair(cat, world, a[0])
		"gen_on":
			res = Commands.set_gen_on(cat, world, a[0], a[1])
		"upgrade":
			res = Commands.upgrade(cat, world, a[0], a[1])
		"auto_maint", "paused":
			res = Commands.field_switch(cat, world, a[0], cmd, a[1])
		_:
			return {"ok": false, "reasons": [_r("UNKNOWN_COMMAND", cmd)]}
	if not res["ok"]:
		return {"ok": false, "reasons": res["reasons"]}
	if not _progress(world, res["world"], {"kind": "command", "cmd": cmd}):
		return {"ok": false, "reasons": [_r("INVARIANT", "progress")]}
	var bad := World.validate(cat, res["world"])
	if not bad.is_empty():
		_fault("内部校验失败：" + str(bad[0]))
		return {"ok": false, "reasons": [_r("INVARIANT", str(bad[0]))]}
	_obs_pending=observations.capture_command(cat,world,res["world"],cmd,a)
	var c := _save(res["world"])
	if not c["ok"]:
		return {"ok": false, "reasons": [_r("SAVE_FAILED", c["error"])]}
	if state == "ready":
		_to("ready", "已保存（第 %d 代）" % c["seq"])
	return {"ok": true, "reasons": []}


## FT-10 T1a (contract v0.2.1 §5.1): submit("tutorial", [action, subject]), an explicit tutorial metadata
## write. Player errors and no-ops (Progress.tutorial_action: TUTORIAL_BAD_ACTION, UNKNOWN_TUTORIAL,
## UNKNOWN_HELP, TUTORIAL_ALREADY_COMPLETE, TUTORIAL_NO_CHANGE) are judged first on the published world and
## returned as they are: still ONLINE, nothing saved, nothing held, never a fault. A real change is held like
## a command while a tick job runs (kind "tutorial", checked again when it runs), else one progress-only
## candidate of memory (Progress "tutorial": only world.tutorial changes, a legacy world becomes v1),
## World.validate and a real commit; a failed save is HALTED with the candidate frozen for retry() like any
## other. No observation capture: no CashEvent, no field_rev, coins / RP / t / anchor unchanged.
func _task_reward(a: Array) -> Dictionary:
	if not World.field_rec(world, "F01").get("enabled", false):
		return {"ok": false, "reasons": [_r("FIELD_NOT_ENABLED", "F01")]}
	var coins_c := int(a[0]) if a.size() >= 1 else 0
	var rp_rp := int(a[1]) if a.size() >= 2 else 0
	var reward_id := String(a[2]) if a.size() >= 3 else ""
	if coins_c <= 0 and rp_rp <= 0:
		return {"ok": false, "reasons": [_r("BAD_REWARD", "empty")]}
	if not reward_id.is_empty() and reward_id in world.get("claimed_rewards", []):
		return {"ok": true, "already_claimed": true, "reasons": []}
	if _queuing():
		return _enqueue({"kind": "submit", "cmd": "task_reward", "a": a.duplicate(true)}, {"ok": false, "reasons": []})
	var cand: Dictionary = world.duplicate(true)
	cand["coins_uC"] = Dec.fmt(mini(World.MONEY_ABS, Dec.parse(cand["coins_uC"])["v"] + coins_c * Dec.UC_PER_C))
	cand["rp_uRP"] = Dec.fmt(mini(World.MONEY_ABS, Dec.parse(cand["rp_uRP"])["v"] + rp_rp * 1000000))
	if not reward_id.is_empty():
		var cr: Array = cand.get("claimed_rewards", []).duplicate()
		if not (reward_id in cr):
			cr.append(reward_id)
			cr.sort()
		cand["claimed_rewards"] = cr
	var bad := World.validate(cat, cand)
	if not bad.is_empty():
		_fault("内部校验失败：" + str(bad[0]))
		return {"ok": false, "reasons": [_r("INVARIANT", str(bad[0]))]}
	var c := _save(cand)
	if not c["ok"]:
		return {"ok": false, "reasons": [_r("SAVE_FAILED", c["error"])]}
	if state == "ready":
		_to("ready", "任务奖励已保存（第 %d 代）" % c["seq"])
	return {"ok": true, "reasons": []}


func _onboarding(a: Array) -> Dictionary:
	var patch: Dictionary = a[0] if a.size() >= 1 and typeof(a[0]) == TYPE_DICTIONARY else {}
	if patch.is_empty():
		return {"ok": true, "changed": false, "reasons": []}
	var had_ob: bool = world.has("onboarding") and typeof(world["onboarding"]) == TYPE_DICTIONARY
	var cur_ob: Dictionary = world["onboarding"].duplicate(true) if had_ob else World.default_onboarding()
	if not had_ob:
		cur_ob["legacy"] = World.is_legacy_world(world)
	var next_ob: Dictionary = cur_ob.duplicate(true)
	var changed := not had_ob
	for k in ["started", "done", "skipped", "legacy"]:
		if patch.has(k):
			var bv := bool(patch[k])
			if bool(next_ob.get(k, false)) != bv:
				next_ob[k] = bv
				changed = true
	if patch.has("resume_id"):
		var sv := String(patch["resume_id"])
		if String(next_ob.get("resume_id", "")) != sv:
			next_ob["resume_id"] = sv
			changed = true
	if not changed:
		return {"ok": true, "changed": false, "reasons": []}
	if _queuing():
		return _enqueue({"kind": "submit", "cmd": "onboarding", "a": a.duplicate(true)}, {"ok": false, "reasons": []})
	var cand: Dictionary = world.duplicate(true)
	cand["onboarding"] = next_ob
	var bad := World.validate(cat, cand)
	if not bad.is_empty():
		_fault("内部校验失败：" + str(bad[0]))
		return {"ok": false, "reasons": [_r("INVARIANT", str(bad[0]))]}
	var c := _save(cand)
	if not c["ok"]:
		return {"ok": false, "reasons": [_r("SAVE_FAILED", c["error"])]}
	if state == "ready":
		_to("ready", "引导状态已保存（第 %d 代）" % c["seq"])
	return {"ok": true, "changed": true, "reasons": []}


func _migrate_legacy_onboarding(a: Array) -> Dictionary:
	if world.has("claimed_rewards") and world.has("onboarding"):
		return {"ok": true, "changed": false, "reasons": []}
	if _queuing():
		return _enqueue({"kind": "submit", "cmd": "migrate_legacy_onboarding", "a": a.duplicate(true)}, {"ok": false, "reasons": []})
	var claimed_in: Array = a[0] if a.size() >= 1 and typeof(a[0]) == TYPE_ARRAY else []
	var ob_patch: Dictionary = a[1] if a.size() >= 2 and typeof(a[1]) == TYPE_DICTIONARY else {}
	var cand: Dictionary = world.duplicate(true)
	var cr: Array = cand.get("claimed_rewards", []).duplicate()
	for raw_id in claimed_in:
		var tid := String(raw_id)
		if not tid.is_empty() and not (tid in cr):
			cr.append(tid)
	cr.sort()
	cand["claimed_rewards"] = cr
	var had_ob: bool = cand.has("onboarding") and typeof(cand["onboarding"]) == TYPE_DICTIONARY
	var next_ob: Dictionary = cand["onboarding"].duplicate(true) if had_ob else World.default_onboarding()
	if not had_ob:
		next_ob["legacy"] = World.is_legacy_world(world)
	for k in ["started", "done", "skipped", "legacy"]:
		if ob_patch.has(k):
			next_ob[k] = bool(ob_patch[k])
	if ob_patch.has("resume_id"):
		next_ob["resume_id"] = String(ob_patch["resume_id"])
	cand["onboarding"] = next_ob
	var bad := World.validate(cat, cand)
	if not bad.is_empty():
		_fault("内部校验失败：" + str(bad[0]))
		return {"ok": false, "reasons": [_r("INVARIANT", str(bad[0]))]}
	var c := _save(cand)
	if not c["ok"]:
		return {"ok": false, "reasons": [_r("SAVE_FAILED", c["error"])]}
	if state == "ready":
		_to("ready", "旧档引导迁移已保存（第 %d 代）" % c["seq"])
	return {"ok": true, "changed": true, "reasons": []}


func _tutorial(a: Array) -> Dictionary:
	var act = a[0] if a.size() == 2 else null
	var sub = a[1] if a.size() == 2 else null
	var t := Progress.tutorial_copy(world)
	if not t.is_empty():
		var why := Progress.tutorial_action(t, act, sub)
		if not why.is_empty():
			return {"ok": false, "reasons": why}
	if _queuing():
		return _enqueue({"kind": "tutorial", "cmd": "tutorial", "a": a.duplicate(true)}, {"ok": false, "reasons": []})
	var cand: Dictionary = world.duplicate(true)
	if not _progress(world, cand, {"kind": "tutorial", "action": act, "subject": sub}):
		return {"ok": false, "reasons": [_r("INVARIANT", "progress")]}
	var bad := World.validate(cat, cand)
	if not bad.is_empty():
		_fault("内部校验失败：" + str(bad[0]))
		return {"ok": false, "reasons": [_r("INVARIANT", str(bad[0]))]}
	var c := _save(cand)
	if not c["ok"]:
		return {"ok": false, "reasons": [_r("SAVE_FAILED", c["error"])]}
	if state == "ready":
		_to("ready", "教程进度已保存（第 %d 代）" % c["seq"])
	return {"ok": true, "reasons": []}


## FT-10 T1a (§5.1 Session.tutorial_view, R1–R4): a read-only deep copy of the published world's tutorial,
## {ok, reasons, v, completed, saved_completed, skipped, seen_help, guided, resume_id, recommended,
## storage_state, legacy}. Never reads the frozen pending candidate and writes nothing. completed may hold
## steps met in unsaved memory; saved_completed is the last trusted saved set. R1: no trusted world, or a
## progress that is not legal -> ok false with the reason and every field null (an illegal id is not
## repaired or shown). A legacy world reads as the v1 default with legacy = true (旧版未记录; not written).
## storage_state: "unavailable" (no trusted world, or HALTED with nothing to retry), "pending" (HALTED, a
## failed save waits for retry), "readonly", "unsaved" (memory leads the checkpoint by online ticks),
## "saved". It is not a Session state.
func tutorial_view() -> Dictionary:
	var v := {"ok": false, "reasons": [], "v": null, "completed": null, "saved_completed": null, "skipped": null,
		"seen_help": null, "guided": null, "resume_id": null, "recommended": null, "storage_state": "unavailable",
		"legacy": false}
	if not _trusted or world.is_empty():
		v["reasons"] = [_r("NO_TRUSTED_WORLD")]
		return v
	match Progress.classify(cat, world):
		"v1", "legacy":
			pass
		"future":
			v["reasons"] = [_r("PROGRESS_FUTURE")]
			return v
		_:
			v["reasons"] = [_r("PROGRESS_INVALID")]
			return v
	var t := Progress.tutorial_copy(world)
	v["legacy"] = Progress.is_legacy(world)
	for k in ["v", "completed", "skipped", "seen_help", "guided", "resume_id"]:
		v[k] = t[k]
	v["saved_completed"] = _saved_completed.duplicate()
	v["recommended"] = Progress.recommended(t)
	v["ok"] = true
	if state == "halted":
		v["storage_state"] = "pending" if not pending.is_empty() else "unavailable"
	elif state == "readonly":
		v["storage_state"] = "readonly"
	else:
		v["storage_state"] = "unsaved" if world["t"] != ckpt_t else "saved"
	return v


## FT08 §13.2: all keys exist on failure. Initial cells are the actual mask-zero cells (y then x),
## not the bounding box or future expansions; this query never reads disk or signs an action.
func field_enable_quote(fid) -> Dictionary:
	var q := {"ok": false, "reasons": [], "fid": null, "enabled": null, "fee_C": null,
		"initial_cells": [], "initial_cell_count": 0, "required_tech": [], "missing_tech": [],
		"coins_uC": null, "catalog_identity": null}
	if cat != null:
		q["catalog_identity"] = {"contract_version": Catalog.CONTENT_ID, "sha256": Catalog.FILE_SHA.duplicate(true)}
	if not _trusted:
		q["reasons"] = [_r("NO_TRUSTED_WORLD")]
		return q
	q["coins_uC"] = world["coins_uC"]
	if typeof(fid) != TYPE_STRING or not cat.fields.has(fid):
		q["reasons"] = [_r("UNKNOWN_FIELD", fid)]
		return q
	var f: Dictionary = cat.fields[fid]
	q["fid"] = fid
	q["enabled"] = World.field_rec(world, fid)["enabled"]
	q["fee_C"] = f["activation_C"]
	for y in f["h"]:
		for x in f["w"]:
			if String(f["rows"][y]).substr(x, 1) == "0":
				q["initial_cells"].append({"x": x, "y": y})
	q["initial_cell_count"] = q["initial_cells"].size()
	q["required_tech"] = [f["unlock"]]
	if not f["unlock"] in world["researched"]:
		q["missing_tech"] = [f["unlock"]]
	q["reasons"] = Commands.field_enable_reasons(cat, world, fid)
	if state != "ready":
		q["reasons"].push_front(_refusal())
	q["ok"] = q["reasons"].is_empty()
	return q


## Non-consuming read-only public FT08 DTOs. Only the main scene drains command/recovery notices.
func observation_view(fid, selected_id=0) -> Dictionary:
	return observations.view(cat,eco,world,state,ckpt_t,fid,selected_id)


func cash_events(before_cursor=null, limit=32) -> Dictionary:
	return observations.cash_events(before_cursor,limit)


func sell_quote(fid,device_id) -> Dictionary:
	var out := {"ok":false,"reasons":[],"field":null,"device_id":null,"quote":null,"stock_current_mE":null,"target_summary":null}
	if not _trusted: out["reasons"]=[_r("NO_TRUSTED_WORLD")]; return out
	if typeof(fid)!=TYPE_STRING or not cat.fields.has(fid): out["reasons"]=[_r("UNKNOWN_FIELD",fid)]; return out
	out["field"]=fid
	if not SingleSale.valid_id(device_id): out["reasons"]=[_r("BAD_DEVICE_ID",device_id)]; return out
	out["device_id"]=device_id
	var d := World.device(world,device_id)
	if d.is_empty() or d["field"]!=fid: out["reasons"]=[_r("NOT_FOUND",device_id)]; return out
	var q := Layout.quote(cat,eco,world,{"field":fid,"items":SingleSale.items(world,fid,device_id)})
	out["quote"]=q
	if d["stock_mE"]!=null: out["stock_current_mE"]=str(d["stock_mE"])
	if q["ok"] and SingleSale.quote_shape(q,device_id): out["target_summary"]=SingleSale.summary(cat,world,d,q)
	else: out["reasons"]=q["reasons"].duplicate(true) if not q["ok"] else [_r("SINGLE_SALE_MISMATCH")]
	if q["ok"] and not q["funding"]["ok"]: out["reasons"].append(q["funding"]["reason"].duplicate(true))
	if state!="ready": out["reasons"].push_front(_refusal())
	out["ok"]=out["reasons"].is_empty()
	return out


func sell_issue_nonce(fid,device_id,shown_qk) -> Dictionary:
	var out := {"ok":false,"reasons":[],"nonce":null,"quote":null,"target_summary":null}
	var q := sell_quote(fid,device_id)
	out["quote"]=q["quote"]; out["target_summary"]=q["target_summary"]
	# Funding is deliberately not a nonce-issuance gate (same rule as FT07).
	if q["target_summary"]==null: out["reasons"]=q["reasons"]; return out
	var issued := layout_issue_nonce(fid,SingleSale.items(world,fid,device_id),shown_qk)
	out["ok"]=issued["ok"]; out["reasons"]=issued["reasons"]; out["nonce"]=issued["nonce"]; out["quote"]=issued["quote"]
	if issued["ok"]:
		var n: String=issued["nonce"]
		# Attach only to existing bounded I; freeze the successful issue's own summary.
		out["target_summary"]=SingleSale.summary(cat,world,World.device(world,device_id),issued["quote"])
		layout_issued[n]["single_sale"]={"field":fid,"device_id":device_id,"quote_key":shown_qk,"target_summary":out["target_summary"].duplicate(true)}
	return out


func sell_apply(fid,device_id,nonce,confirmed_qk) -> Dictionary:
	if not _trusted: return _txn([_r("NO_TRUSTED_WORLD")])
	var bad: Array=[]
	if typeof(fid)!=TYPE_STRING or not cat.fields.has(fid): bad.append(_r("UNKNOWN_FIELD",fid))
	if not SingleSale.valid_id(device_id): bad.append(_r("BAD_DEVICE_ID",device_id))
	if not World.is_hex(nonce,32): bad.append(_r("BAD_NONCE"))
	if not World.is_hex(confirmed_qk,64): bad.append(_r("BAD_QUOTE_KEY"))
	if not bad.is_empty(): return _txn(bad)
	# Trusted L is checked before state, target existence and I. Generic same-shape receipts are readable.
	for receipt in world["layout_txn_log"]:
		if receipt["nonce"]!=nonce: continue
		if receipt["field"]!=fid or receipt["quote_key"]!=confirmed_qk or not SingleSale.receipt_shape(receipt,device_id): return _txn([_r("NONCE_CONFLICT",nonce)])
		return {"ok":true,"reasons":[],"receipt":receipt.duplicate(true),"replayed":true,"quote":null}
	if state!="ready": return _txn([_refusal()])
	if not layout_issued.has(nonce): return _txn([_r("NONCE_UNKNOWN")])
	var it: Dictionary=layout_issued[nonce]
	if it["field"]!=fid or it["quote_key"]!=confirmed_qk: return _txn([_r("NONCE_CONFLICT",nonce)])
	if not it.has("single_sale") or it["single_sale"]["device_id"]!=device_id: return _txn([_r("SINGLE_SALE_MISMATCH")])
	var d := World.device(world,device_id)
	if d.is_empty() or d["field"]!=fid: return _txn([_r("NOT_FOUND",device_id)])
	return layout_apply(fid,nonce,confirmed_qk)


func sell_drop_nonce(nonce) -> Dictionary:
	return layout_drop_nonce(nonce)


## §8 read-only preview of items on field against the published world, in any state with a trusted
## world. Nothing is kept or written; the quote is Layout.quote's (new containers, never the caller's).
func layout_quote(field, items) -> Dictionary:
	if not _trusted:
		return Layout._rejected(field, [_r("NO_TRUSTED_WORLD")])
	return Layout.quote(cat, eco, world, {"field": field, "items": items})


## §8: the player confirmed the summary whose key was shown_qk. Only ONLINE, with no other open
## confirmation (a pending save is HALTED, so it is refused by state). items are normalised again on the
## published world; another key now is NEEDS_RECONFIRM with the new preview and nothing issued. Else a
## fresh nonce enters I with the session's own deep copy of the normalised intent; the caller's arrays
## are never kept. Returns {ok, reasons, nonce, quote}.
func layout_issue_nonce(field, items, shown_qk) -> Dictionary:
	if not _trusted:
		return _issue_res([_r("NO_TRUSTED_WORLD")], null, null)
	if not World.is_hex(shown_qk, 64):
		return _issue_res([_r("BAD_QUOTE_KEY")], null, null)
	if state != "ready":
		return _issue_res([_refusal()], null, null)
	if not layout_issued.is_empty():
		return _issue_res([_r("CONFIRM_OPEN")], null, null)
	var q := Layout.quote(cat, eco, world, {"field": field, "items": items})
	if not q["ok"]:
		return _issue_res(q["reasons"].duplicate(true), null, q)
	if q["quote_key"] != shown_qk:
		return _issue_res([_r("NEEDS_RECONFIRM")], null, q)
	var n := _new_nonce()
	if n == "":
		return _issue_res([_r("NONCE_GENERATION_FAILED")], null, q)
	layout_issued[n] = {"field": q["field"], "quote_key": q["quote_key"], "intent_hash": q["intent_hash"],
		"intent": {"field": q["field"], "items": q["items"].duplicate(true)}}
	return _issue_res([], n, q)


## P-2 (b): true while an ONLINE command must wait for the running job or earlier held commands.
func _queuing() -> bool:
	return state == "ready" and not _draining and (_job_kind == "online" or not _queue.is_empty())


## Holds e; res is the caller's refusal shape, returned with QUEUED and the id, or with QUEUE_FULL.
func _enqueue(e: Dictionary, res: Dictionary) -> Dictionary:
	if _queue.size() >= QUEUE_MAX:
		res["reasons"] = [_r("QUEUE_FULL")]
		return res
	_queue_id += 1
	e["id"] = _queue_id
	_queue.append(e)
	res["reasons"] = [_r("QUEUED", _queue_id)]
	res["queued"] = _queue_id
	return res


static func _qres(e: Dictionary, res: Dictionary) -> Dictionary:
	return {"id": e["id"], "kind": e["kind"], "cmd": e.get("cmd", ""), "result": res}


## The oldest held command, run now on memory exactly as if it had just been made.
func _run_queued() -> void:
	var e: Dictionary = _queue.pop_front()
	var at := _queue_results.size()
	_draining = true
	var res: Dictionary
	match e["kind"]:
		"submit", "tutorial":
			res = submit(e["cmd"], e["a"])
		"layout_apply":
			res = layout_apply(e["field"], e["n"], e["qk"])
		"tutorial_save":
			res = _record_save(e["receipt"])
		_:
			res = new_round()
	_draining = false
	_queue_results.insert(at, _qres(e, res))


## Results of held commands, oldest first: {id, kind, cmd, result}; result is what submit /
## layout_apply / new_round returned when it ran, or the refusal of the state that ended the wait.
func take_command_results() -> Array:
	var r := _queue_results
	_queue_results = []
	return r


static func _issue_res(reasons: Array, n, q) -> Dictionary:
	return {"ok": reasons.is_empty(), "reasons": reasons, "nonce": n, "quote": q}


## 16 bytes from nonce_bytes as 32 lowercase hex, drawn again while the value is in L (at most
## NONCE_TRIES draws). "" when the source fails (not exactly 16 bytes) or every draw collides.
func _new_nonce() -> String:
	var used := {}
	for e in world["layout_txn_log"]:
		used[e["nonce"]] = true
	for i in NONCE_TRIES:
		var b = nonce_bytes.call()
		if typeof(b) != TYPE_PACKED_BYTE_ARRAY or b.size() != 16:
			return ""
		var n: String = b.hex_encode()
		if not used.has(n):
			return n
	return ""


## §6.2 cancel / edit / close of an open confirmation: n leaves I (memory only, any state). The
## transaction frozen by a failed save is not cancelled (PENDING_TXN); n not in I is NONCE_UNKNOWN.
## A held apply (P-2 b) is a confirmed transaction too: not cancelled (QUEUED with its id).
func layout_drop_nonce(n) -> Dictionary:
	if not layout_pending.is_empty() and layout_pending["nonce"] == n:
		return {"ok": false, "reasons": [_r("PENDING_TXN")]}
	for e in _queue:
		if e["kind"] == "layout_apply" and e["n"] == n:
			return {"ok": false, "reasons": [_r("QUEUED", e["id"])]}
	if not layout_issued.has(n):
		return {"ok": false, "reasons": [_r("NONCE_UNKNOWN")]}
	layout_issued.erase(n)
	return {"ok": true, "reasons": []}


## §6.1, in this fixed order:
## 0 no trusted world: NO_TRUSTED_WORLD. 1 UNKNOWN_FIELD / BAD_NONCE / BAD_QUOTE_KEY (all listed).
## 2 n in L: same field and key -> the original receipt with replayed = true, in any loaded state, nothing
##   quoted, run or written; else NONCE_CONFLICT. 3 n in I issued for another field / key:
##   NONCE_CONFLICT, I kept. 4 not ONLINE: the state refusal. 5 n in neither: NONCE_UNKNOWN.
## 6–9 Layout.apply of the intent copy in I on the published world (a full tick boundary):
##   NEEDS_RECONFIRM ends I (quote = the new preview); the other refusals keep I and the world (COINS_SHORT
##   may pass later on the actual refunds); INVARIANT is a model fault. A valid candidate is committed
##   like a command; a failed save freezes it with n and its receipt (HALTED, layout_pending) for
##   retry(), and I stays until that commit or a new load.
## Returns {ok, reasons, receipt, replayed, quote}; receipt is a copy, set only on success or replay.
## While a tick job runs, rows 6–9 wait (P-2 b): QUEUED with its id (or QUEUE_FULL), and the call is
## made again from row 0 once the job has ended.
func layout_apply(field, n, qk) -> Dictionary:
	if not _trusted:
		return _txn([_r("NO_TRUSTED_WORLD")])
	var bad: Array = []
	if typeof(field) != TYPE_STRING or not cat.fields.has(field):
		bad.append(_r("UNKNOWN_FIELD", field))
	if not World.is_hex(n, 32):
		bad.append(_r("BAD_NONCE"))
	if not World.is_hex(qk, 64):
		bad.append(_r("BAD_QUOTE_KEY"))
	if not bad.is_empty():
		return _txn(bad)
	for e in world["layout_txn_log"]:
		if e["nonce"] == n:
			if e["field"] == field and e["quote_key"] == qk:
				return {"ok": true, "reasons": [], "receipt": e.duplicate(true), "replayed": true, "quote": null}
			return _txn([_r("NONCE_CONFLICT", n)])
	var it = layout_issued.get(n)
	if it != null and (it["field"] != field or it["quote_key"] != qk):
		return _txn([_r("NONCE_CONFLICT", n)])
	if state != "ready":
		return _txn([_refusal()])
	if it == null:
		return _txn([_r("NONCE_UNKNOWN")])
	if _queuing():
		return _enqueue({"kind": "layout_apply", "field": field, "n": n, "qk": qk}, _txn([]))
	if it.has("single_sale"):
		var target: int=it["single_sale"]["device_id"]
		var d := World.device(world,target)
		if d.is_empty() or d["field"]!=field: return _txn([_r("NOT_FOUND",target)])
		var guard := Layout.quote(cat,eco,world,it["intent"])
		if guard["ok"] and guard["quote_key"]==qk and not SingleSale.quote_shape(guard,target): return _txn([_r("SINGLE_SALE_MISMATCH")],guard)
	var r := Layout.apply(cat, eco, world, it["intent"], n, qk)
	if not r["ok"]:
		var codes: Array = r["reasons"].map(func(x): return x["code"])
		if "NEEDS_RECONFIRM" in codes:
			layout_issued.erase(n)
		elif "INVARIANT" in codes:
			_fault("内部校验失败：" + str(r["reasons"][codes.find("INVARIANT")]["arg"]))
		return _txn(r["reasons"], r["quote"])
	if it.has("single_sale") and not SingleSale.candidate_shape(world,r["world"],field,it["single_sale"]["device_id"],r["quote"],r["receipt"]):
		return _txn([_r("SINGLE_SALE_MISMATCH")],r["quote"])
	layout_pending = {"nonce": n, "field": field, "quote_key": qk, "receipt": r["receipt"].duplicate(true)}
	_obs_pending=observations.capture_layout(world,r["world"],r["quote"],n,it.has("single_sale"),it["single_sale"]["device_id"] if it.has("single_sale") else null)
	var c := _save(r["world"])
	if not c["ok"]:
		return _txn([_r("SAVE_FAILED", c["error"])], r["quote"])
	if state == "ready":
		_to("ready", "布局已应用，已保存（第 %d 代）" % c["seq"])
	return {"ok": true, "reasons": [], "receipt": r["receipt"].duplicate(true), "replayed": false, "quote": r["quote"]}


static func _txn(reasons: Array, q = null) -> Dictionary:
	return {"ok": false, "reasons": reasons, "receipt": null, "replayed": false, "quote": q}


## A model fault (invariant or tick assertion): nothing is published or saved, nothing to retry.
func _fault(msg: String) -> void:
	_obs_pending={}; _obs_batch={}; _obs_new_round=false
	_drop_job()
	pending = {}
	pending_new_round = false
	layout_issued = {}
	layout_pending = {}
	_batch = {}
	_batch_before = {}
	_saving_step = {}
	_batch_step = {}
	_to("halted", msg)


## FT-06 (decision 2026-10-21 Q1/Q2): the single Session adapter to Progress.advance_candidate, called once
## per real private candidate (command, tick step, new round; Layout.apply calls it itself) before that
## candidate's last World.validate, never after a validate, a save or the return to the UI. Online ticks that
## are not saved get no extra validate: the next save point's _save_checked judges them. A refusal is a
## model fault (a trusted world in memory is legacy or v1), so nothing is published or saved.
func _progress(before: Dictionary, cand: Dictionary, facts: Dictionary) -> bool:
	var p: Dictionary = Progress.advance_candidate(cat, before, cand, facts)
	if not p["ok"]:
		_fault("内部校验失败：" + str(p["reasons"][0]["code"]))
	return p["ok"]


## A committed world becomes memory. Every issued confirmation whose nonce is now in L has ended (§7.2),
## and a frozen layout transaction is the candidate just committed.
func _published(c: Dictionary) -> void:
	pending = {}
	pending_new_round = false
	world = c["world"]
	_trusted = true
	if observations.epoch.is_empty() or _obs_new_round:
		observations.reset(world)
	else:
		observations.accept(_obs_pending,world)
	_obs_pending={}; _obs_new_round=false
	layout_pending = {}
	for e in world["layout_txn_log"]:
		layout_issued.erase(e["nonce"])
	last_saved_seq = c["seq"]
	ckpt_t = world["t"]
	var now_earned := Progress.earned_of(world)
	for id in Progress.earned_delta(_saved_earned, now_earned):
		if not id in _achievements:
			_achievements.append(id)
	_achievements = Progress.earned_delta([], _achievements)
	_saved_earned = now_earned
	var now_completed := Progress.completed_of(world)
	for id in Progress.completed_delta(_saved_completed, now_completed):
		if not id in _tutorials:
			_tutorials.append(id)
	_tutorials = Progress.completed_delta([], _tutorials)
	_saved_completed = now_completed
	# A bridge record frozen by a failed save is only ever committed by the retry of that candidate.
	if _bridge.get("status", "") == "pending":
		_bridge["status"] = "saved"
	last_step = _saving_step.duplicate(true) if _saving_step.get("t", -2) + 1 == world["t"] else {}
	_saving_step = {}


## Commits candidate w (FT-02 §9.5) and returns the store result. Success: w becomes memory and the
## checkpoint; a store that turned read-only meanwhile (link found, seq bound) puts the session in
## readonly. Failure: memory unchanged; a read-only store -> readonly with nothing to retry,
## otherwise HALTED with w frozen as the pending candidate.
## A committed w that closes the job memory was running is the last batch with its new last_report
## (FT-02 §10.7): the notice is raised here, after the commit, so the first attempt and a retry() of
## the same frozen payload raise it alike and once.
func _save(w: Dictionary) -> Dictionary:
	var c: Dictionary = store.commit(w)
	if not c["ok"]:
		if store.ro_reason != "":
			pending = {}
			_obs_pending={}; _obs_new_round=false
			_pending_repaired_events = []
			_to("readonly", "只读：" + store.ro_reason)
		else:
			pending = w
			pending_new_round = false
			_to("halted", "保存故障：" + c["error"])
		return c
	if not _pending_repaired_events.is_empty():
		for ev in _pending_repaired_events:
			offline_repaired_events.append(ev)
		_pending_repaired_events = []
	if world.get("catchup") != null and w["catchup"] == null:
		report_new = true
		_recovery_reports.append(c["world"]["last_report"].duplicate(true))
	_published(c)
	if store.ro_reason != "":
		_to("readonly", "已保存（第 %d 代）；只读：%s" % [c["seq"], store.ro_reason])
	return c


## Validated save of a tick/batch candidate. Returns true when committed and still writable.
func _save_checked(w: Dictionary) -> bool:
	var bad := World.validate(cat, w)
	if not bad.is_empty():
		_fault("内部校验失败：" + str(bad[0]))
		return false
	return _save(w)["ok"] and state != "readonly"


## Retry the frozen candidate after a save fault: the same payload, only seq (and the envelope hash)
## change (FT-02 §9.2, §10.4); no tick is run again. Then RECOVERING for the time since its anchor.
## A pending new round is the one exception: it is built again from memory with the retry-time now
## (FT-02 §10.6, IR-04).
func retry() -> Dictionary:
	if state != "halted" or pending.is_empty():
		return {"ok": false, "reasons": [_r("NOTHING_TO_RETRY")]}
	var cand: Dictionary = pending
	var nr := pending_new_round
	if nr:
		cand = _build_new_round_candidate()
		if not _progress(world, cand, {"kind": "new_round"}):
			return {"ok": false, "reasons": [_r("INVARIANT", "progress")]}
		var bad := World.validate(cat, cand)
		if not bad.is_empty():
			_fault("内部校验失败：" + str(bad[0]))
			return {"ok": false, "reasons": [_r("INVARIANT", str(bad[0]))]}
	var c := _save(cand)
	if not c["ok"]:
		pending_new_round = nr and not pending.is_empty()
		return {"ok": false, "reasons": [_r("SAVE_FAILED", c["error"])]}
	if nr:
		operating.forecast_cache.clear()
		layout_issued = {}
	if state != "readonly":
		_resume(("新一轮已开始（第 %d 轮），已保存（第 %d 代）" % [world["round_index"], c["seq"]]) if nr \
			else ("重试成功，已保存（第 %d 代）" % c["seq"]))
	return {"ok": true, "reasons": []}


## Manual end of round in ONLINE, or confirming the new round from BANKRUPT (FT-02 §10.6): one
## candidate built from memory (unsaved online ticks included) with anchor = max(now, old anchor),
## committed as one generation; only then memory, the monotonic base and ONLINE. A failed commit
## pays nothing and starts nothing: memory stays the round before, HALTED, and retry() rebuilds the
## candidate with the retry-time now.
## The forecast cache (FT05 design v2 R2) is cleared only once the new round is published, here or
## in retry(); a failed commit keeps memory, and so the cache, at the round before.
## In ONLINE while a tick job runs it is held (P-2 b) like submit().
func _build_new_round_candidate() -> Dictionary:
	var cand: Dictionary = Commands.new_round(cat, world, wall_clock.call())["world"]
	if world.has("onboarding"):
		cand["onboarding"] = world["onboarding"].duplicate(true)
	elif World.is_legacy_world(world):
		var ob := World.default_onboarding()
		ob["legacy"] = true
		cand["onboarding"] = ob
	if world.has("claimed_rewards"):
		cand["claimed_rewards"] = world["claimed_rewards"].duplicate(true)
	return cand


func new_round() -> Dictionary:
	if state != "ready" and state != "bankrupt":
		return {"ok": false, "reasons": [_refusal()]}
	if _queuing():
		return _enqueue({"kind": "new_round"}, {"ok": false, "reasons": []})
	_saving_step = {}
	var cand: Dictionary = _build_new_round_candidate()
	if not _progress(world, cand, {"kind": "new_round"}):
		return {"ok": false, "reasons": [_r("INVARIANT", "progress")]}
	var bad := World.validate(cat, cand)
	if not bad.is_empty():
		_fault("内部校验失败：" + str(bad[0]))
		return {"ok": false, "reasons": [_r("INVARIANT", str(bad[0]))]}
	_obs_new_round=true
	_obs_pending={}
	var c := _save(cand)
	if not c["ok"]:
		pending_new_round = not pending.is_empty()
		return {"ok": false, "reasons": [_r("SAVE_FAILED", c["error"])]}
	operating.forecast_cache.clear()
	layout_issued = {}
	if state != "readonly":
		_resume("新一轮已开始（第 %d 轮），已保存（第 %d 代）" % [world["round_index"], c["seq"]])
	return {"ok": true, "reasons": []}


## Open / after a retry (FT-02 §10.3): a persisted bankrupt=1 runs nothing and writes nothing;
## otherwise RECOVERING, which goes straight to ONLINE (keeping msg) when there is no job and n = 0.
## Deadline of one RECOVERING slice: now + RECOVER_BUDGET_FACTOR x budget_us, saturated (a test may set
## budget_us near int64 max to mean "unbounded"; it must not wrap into the past).
func _recover_deadline() -> int:
	var now := Time.get_ticks_usec()
	if budget_us >= (FAR_US - now) / RECOVER_BUDGET_FACTOR:
		return FAR_US
	return now + budget_us * RECOVER_BUDGET_FACTOR


func _resume(msg: String) -> void:
	if world["bankrupt"] == 1:
		if not _recovery_reports.is_empty():
			_completed_recoveries.append(_recovery_reports)
			_recovery_reports = []
		_to("bankrupt", "已破产：本轮已结束，存档不再推进")
		return
	_to("recovering", msg)
	_recover(_recover_deadline())


## Per frame from the main scene: catch-up work in RECOVERING, the online clock in ONLINE.
func frame() -> void:
	match state:
		"recovering":
			_recover(_recover_deadline())
		"ready":
			_online()


## RECOVERING: finish the persisted job batch by batch (its target is fixed, not recomputed from
## now), then C0 for the gap since the anchor (FT-02 §10.2), then ONLINE. Stops at the deadline.
func _recover(deadline_us: int) -> void:
	while state == "recovering":
		if world["bankrupt"] == 1:
			if not _recovery_reports.is_empty():
				_completed_recoveries.append(_recovery_reports)
				_recovery_reports = []
			_to("bankrupt", "正常耗尽后再次无力恢复售电，本轮已破产；可确认开始新一轮")
			return
		if world["catchup"] != null:
			if not _batch_run(deadline_us):
				return
			continue
		var now: int = wall_clock.call()
		var gap := maxi(0, now - int(world["wall_consumed_ms"]))
		var credit := mini(gap, World.cap_s(cat, world["researched"]) * 1000)
		if credit < 1000:
			_mono_last = mono_clock.call()
			_wall_last = now
			_acc_us = 0
			if not _recovery_reports.is_empty():
				_completed_recoveries.append(_recovery_reports)
				_recovery_reports = []
			_to("ready", message)
			return
		_c0(now, gap, credit)


## C0: anchor += trunc and the job, in one commit, no tick. rem_ms (< 1000) stays in now - anchor.
func _c0(now: int, gap: int, credit: int) -> void:
	var c: Dictionary = world.duplicate(true)
	var a0: int = c["wall_consumed_ms"]
	var job: int = c["next_job"]
	c["wall_consumed_ms"] = a0 + gap - credit
	c["catchup"] = {"job": job, "start_t": c["t"], "target_t": c["t"] + credit / 1000,
		"start_anchor_ms": a0, "trunc_ms": gap - credit, "credit_ms": credit, "wall0_ms": now,
		"rep_ticks": 0, "rep_coins_uC": "0", "rep_rp_uRP": "0", "rep_repairs": 0,
		"rep_first_aid": 0, "rep_heat_broken": 0}
	c["next_job"] = job + 1
	_save_checked(c)


## Steps the running batch copy until min(t + 3600, target) or the deadline (at least one tick).
## Each tick is a job (S1) that may itself stop at the deadline and go on in a later frame.
## A finished batch adds its sums to rep_*, writes last_report on the last batch and is committed.
## Returns true when a batch was committed and RECOVERING may go on.
func _batch_run(deadline_us: int) -> bool:
	if _batch.is_empty():
		_batch = world.duplicate(true)
		_obs_batch={}
		_batch_stop = mini(int(_batch["t"]) + BATCH, int(_batch["catchup"]["target_t"]))
		_batch_rep = {"ticks": 0, "repairs": 0, "heat_broken": 0, "first_aid": 0}
		_batch_repaired_events = []
	# begin() moves _batch["t"] at once, so a tick job still running is never past the stop.
	while _job_kind == "batch" or int(_batch["t"]) < _batch_stop:
		if _job_kind != "batch":
			_batch_before = _batch.duplicate(true)
			_obs_before=Observations.balance(_batch)
			operating.begin(cat, eco, _batch)
			_job_kind = "batch"
		var r: Dictionary = operating.advance(deadline_us)
		if r.is_empty():
			return false
		_job_kind = ""
		if not r["ok"]:
			_fault("内部校验失败：" + str(r["errors"][0]))
			return false
		var before: Dictionary = _batch_before
		_batch_before = {}
		if not _progress(before, _batch, {"kind": "tick", "report": r}):
			return false
		_batch_step = r
		_obs_batch=observations.capture_recovery(_obs_batch,_batch,r,_obs_before)
		_batch["wall_consumed_ms"] = int(_batch["wall_consumed_ms"]) + 1000
		_count(_batch_rep, r)
		for rep_ev in r["repaired"]:
			_batch_repaired_events.append({
				"id": int(rep_ev["id"]),
				"thermal": str(rep_ev.get("kind", "")) == "thermal",
				"end_t": int(r.get("t", _batch["t"])),
			})
		if _batch["bankrupt"] == 1: break
		if int(_batch["t"]) < _batch_stop and Time.get_ticks_usec() >= deadline_us:
			return false
	var b: Dictionary = _batch
	_batch = {}
	var j: Dictionary = b["catchup"]
	j["rep_ticks"] += _batch_rep["ticks"]
	j["rep_repairs"] += _batch_rep["repairs"]
	j["rep_heat_broken"] += _batch_rep["heat_broken"]
	j["rep_first_aid"] += _batch_rep["first_aid"]
	j["rep_coins_uC"] = _dsum(j["rep_coins_uC"], b["coins_uC"], world["coins_uC"])
	j["rep_rp_uRP"] = _dsum(j["rep_rp_uRP"], b["rp_uRP"], world["rp_uRP"])
	var last: bool = b["t"] == j["target_t"] or b["bankrupt"] == 1
	if last:
		b["last_report"] = {"job": j["job"], "credit_ms": j["credit_ms"], "trunc_ms": j["trunc_ms"],
			"ticks": j["rep_ticks"], "dropped_ticks": j["target_t"]-b["t"], "bankrupt": b["bankrupt"], "coins_uC": j["rep_coins_uC"],
			"rp_uRP": j["rep_rp_uRP"], "repairs": j["rep_repairs"], "first_aid": j["rep_first_aid"],
			"heat_broken": j["rep_heat_broken"]}
		b["catchup"] = null
	_saving_step = _batch_step
	observations.seal_batch(_obs_batch,b,_batch_step)
	_obs_pending=_obs_batch
	_obs_batch={}
	_pending_repaired_events = _batch_repaired_events.duplicate(true)
	_batch_repaired_events = []
	if not _save_checked(b):
		return false
	changed.emit()
	return true


static func _count(sums: Dictionary, r: Dictionary) -> void:
	sums["ticks"] += 1
	sums["repairs"] += r["repaired"].size()
	sums["first_aid"] += r.get("first_aid",0)
	for e in r["expired"]:
		if e["status"] == "heat_broken":
			sums["heat_broken"] += 1


## acc + (after - before) on canonical decimal strings (net change of coins / RP over a batch).
## "" (rejected by World.validate, so the batch faults) when a step would leave int64.
static func _dsum(acc: String, after: String, before: String) -> String:
	var lo := -Dec.INT64_MAX - 1
	var a: int = Dec.parse(after)["v"]
	var b: int = Dec.parse(before)["v"]
	var s: int = Dec.parse(acc)["v"]
	if (b > 0 and a < lo + b) or (b < 0 and a > Dec.INT64_MAX + b):
		return ""
	var d := a - b
	if (d > 0 and s > Dec.INT64_MAX - d) or (d < 0 and s < lo - d):
		return ""
	return Dec.fmt(s + d)


## ONLINE frame (FT-02 §10.3). A recovery trigger (resume hint, monotonic step back, a frame of
## >= 5 s, wall/mono skew > 2 s) drops acc and any running tick job and goes RECOVERING: credit then
## comes only from now - anchor. Otherwise each whole second of monotonic time starts one tick job on a
## candidate, advanced within budget_us (S1); a job that is not done, and whole seconds left once the
## budget is spent, go on next frame while acc keeps counting. Once a job has ended, held commands
## (P-2 b) run, one per frame, before the next tick.
func _online() -> void:
	var now: int = wall_clock.call()
	var mono: int = mono_clock.call()
	var dm := mono - _mono_last
	var dw := now - _wall_last
	_mono_last = mono
	_wall_last = now
	if resume_hint or dm < 0 or dm >= LONG_FRAME_US or absi(dw - dm / 1000) > SKEW_MS:
		resume_hint = false
		_acc_us = 0
		_drop_job()
		_to("recovering", "正在补算离线时间")
		_recover(_recover_deadline())
		return
	_acc_us += dm
	if _job_kind == "" and not _queue.is_empty():
		_run_queued()
		return
	var deadline := Time.get_ticks_usec() + budget_us
	while state == "ready":
		if _job_kind == "":
			if _acc_us < TICK_US:
				return
			_acc_us -= TICK_US
			_begin_online()
		var r: Dictionary = operating.advance(deadline)
		if r.is_empty():
			return
		_online_done(r)
		if not _queue.is_empty() or Time.get_ticks_usec() >= deadline:
			return


func _begin_online() -> void:
	_job_w = world.duplicate(true)
	_obs_before=Observations.balance(world)
	operating.begin(cat, eco, _job_w)
	_job_kind = "online"


## A batch job's tick was being run on _batch itself: that uncommitted batch goes too.
func _drop_job() -> void:
	if _job_kind == "batch":
		_batch = {}
		_obs_batch={}
		_batch_before = {}
	operating.discard()
	_job_kind = ""
	_job_w = {}


## One online tick run to its end now (the tests' direct tick; ONLINE frames use _online()).
func _online_tick() -> void:
	_begin_online()
	_online_done(operating.advance(FAR_US))


## The end of an online tick job, with anchor += 1000 (FT-02 §10.4, IR-02). Not a save point:
## published at once. Save point (15th tick since the last commit, or a repair finished / a unit
## expired this tick): committed first and published only on success; on failure memory stays at the
## tick before. The anchor must stay <= 2^53 - 1 like t (FT-02 §10.1, World.validate; Tick.step guards
## t): past it the candidate is a failed assertion (§9.5) before any publish or save, never clamped.
func _online_done(r: Dictionary) -> void:
	var c: Dictionary = _job_w
	_job_w = {}
	_job_kind = ""
	if not r["ok"]:
		_fault("内部校验失败：" + str(r["errors"][0]))
		return
	c["wall_consumed_ms"] = int(c["wall_consumed_ms"]) + 1000
	if c["wall_consumed_ms"] > Dec.MAX_JSON_INT:
		_fault("内部校验失败：int wall_consumed_ms")
		return
	if not _progress(world, c, {"kind": "tick", "report": r}):
		return
	var packet := observations.capture_step(c,r,_obs_before,"online")
	if c["t"] - ckpt_t < SAVE_EVERY and r["repaired"].is_empty() and r["expired"].is_empty() and r["auto_repairs"].is_empty() and r["first_aid"] == 0 and c["bankrupt"] == 0:
		world = c
		last_step = r
		observations.accept(packet,world)
		changed.emit()
		return
	_saving_step = r
	_obs_pending=packet
	if _save_checked(c):
		_to("bankrupt" if world["bankrupt"] == 1 else "ready", "本轮已破产，可开始新一轮" if world["bankrupt"] == 1 else "已保存（第 %d 代）" % last_saved_seq)


## FT-06 K4e (contract §5.2 图纸来源桥): the BlueprintStore on this session's world store.
func blueprint_store():
	if _blueprints == null and store != null:
		_blueprints = BlueprintStore.new(cat, store)
	return _blueprints


## The one owner of the TUT-07 save fact: a real BlueprintStore.save, then, only if it committed, its
## receipt {field, id, gen, sha256} recorded through the normal candidate path (Progress blueprint_save,
## World.validate, one world commit). Returns the store result plus tutorial: "saved" (recorded and
## saved), "same" (no progress change, nothing written), "pending" (the record's world save failed:
## HALTED, the frozen candidate retries like any other), "queued" (held for the running tick job; at most
## one held record, a newer receipt replaces it), "unrecorded" (no ONLINE world to record into; the
## blueprint stands, a later explicit save records it) or "" (the blueprint itself was not saved).
## Not a receipt injection entry: the receipt only ever comes from this call's own committed save.
func save_blueprint(field, id, name, items) -> Dictionary:
	var bs = blueprint_store()
	if bs == null:
		return {"ok": false, "committed": false, "id": id, "gen": 0, "name": "", "sha256": "",
			"cleanup_warning": "", "error": "没有可用的存档目录", "tutorial": ""}
	var r: Dictionary = bs.save(field, id, name, items)
	r["tutorial"] = ""
	if not r["ok"]:
		return r
	var rc := {"field": field, "id": r["id"], "gen": r["gen"], "sha256": r["sha256"]}
	if state != "ready":
		r["tutorial"] = "unrecorded"
	elif _queuing():
		r["tutorial"] = "queued"
		_bridge = {"status": "queued", "receipt": rc}
		for e in _queue:
			if e["kind"] == "tutorial_save":
				e["receipt"] = rc
				return r
		if not _enqueue({"kind": "tutorial_save", "receipt": rc}, {"ok": false, "reasons": []}).has("queued"):
			r["tutorial"] = "unrecorded"
	else:
		r["tutorial"] = _record_save(rc)["tutorial"]
	_bridge = {"status": r["tutorial"], "receipt": rc}
	return r


## The TUT-07 save fact as one progress-only candidate of memory (a queued record runs here too).
func _record_save(rc: Dictionary) -> Dictionary:
	var res := _record_save_run(rc)
	_bridge = {"status": res["tutorial"], "receipt": rc}
	return res


func _record_save_run(rc: Dictionary) -> Dictionary:
	if state != "ready":
		return {"ok": false, "reasons": [_refusal()], "tutorial": "unrecorded"}
	var cand: Dictionary = world.duplicate(true)
	if not _progress(world, cand, {"kind": "blueprint_save", "receipt": rc}):
		return {"ok": false, "reasons": [_r("INVARIANT", "progress")], "tutorial": "unrecorded"}
	if cand == world:
		return {"ok": true, "reasons": [], "tutorial": "same"}
	var bad := World.validate(cat, cand)
	if not bad.is_empty():
		_fault("内部校验失败：" + str(bad[0]))
		return {"ok": false, "reasons": [_r("INVARIANT", str(bad[0]))], "tutorial": "unrecorded"}
	var c := _save(cand)
	if not c["ok"]:
		return {"ok": false, "reasons": [_r("SAVE_FAILED", c["error"])], "tutorial": "pending"}
	if state == "ready":
		_to("ready", "布局教学记录已保存（第 %d 代）" % c["seq"])
	return {"ok": true, "reasons": [], "tutorial": "saved"}


## Drain the achievement ids newly persisted by successful saves (K4d), ACH_IDS order; presentation
## only, never changes world, money or time. The UI drains through take_completions().
func take_achievements() -> Array:
	var ready := _achievements
	_achievements = []
	return ready


## FT-06 K4f: drain every completion newly persisted by successful saves, {achievements: ACH_IDS order,
## tutorials: TUT_IDS order}; the one UI consumer (formal_main). Presentation only.
func take_offline_repaired_events() -> Array:
	var out: Array = offline_repaired_events
	offline_repaired_events = []
	return out


func take_completions() -> Dictionary:
	var ready := {"achievements": _achievements, "tutorials": _tutorials}
	_achievements = []
	_tutorials = []
	return ready


## FT-06 K4f (§3.2 history): the completions of the last trusted saved world (never unsaved memory),
## {achievements, tutorials}; bounded by ACH_IDS / TUT_IDS. Read-only, nothing is replayed.
func saved_history() -> Dictionary:
	return {"achievements": _saved_earned.duplicate(), "tutorials": _saved_completed.duplicate()}


## FT-06 K4f (§5.2 UI serial gate): the last bridge record for field (any field when null), {} when none:
## {status, receipt}. status: "queued" (held for the running tick job), "pending" (its save failed, the
## frozen candidate waits for retry), "saved" / "same" (recorded), "unrecorded" (not recorded: no ONLINE
## world, or the held / frozen record was dropped). "queued" / "pending" mean the result is not known yet.
func tutorial_bridge(field = null) -> Dictionary:
	if _bridge.is_empty() or (field != null and _bridge["receipt"]["field"] != field):
		return {}
	var st: String = _bridge["status"]
	if st == "queued" and not _queue.any(func(e): return e["kind"] == "tutorial_save"):
		st = "unrecorded"  # refused when ONLINE ended (its result is in take_command_results)
	elif st == "pending" and (state != "halted" or pending.is_empty()):
		st = "unrecorded"  # the frozen candidate was dropped (model fault, read-only, reopen)
	return {"status": st, "receipt": _bridge["receipt"].duplicate()}


## Drain presentation notifications; acknowledgement never changes world, money or time.
func take_recoveries() -> Array:
	var ready := _completed_recoveries
	_completed_recoveries = []
	return ready


## Catch-up progress for display: committed ticks of the running job, its total, and the ticks
## already run in the uncommitted batch (not part of any report; a tick whose job is still running
## is not counted).
func progress() -> Dictionary:
	var j = world.get("catchup")
	if j == null:
		return {"done": 0, "total": 0, "running": 0}
	var run: int = _batch["t"] - world["t"] - (1 if _job_kind == "batch" else 0) if not _batch.is_empty() else 0
	return {"done": world["t"] - j["start_t"], "total": j["target_t"] - j["start_t"], "running": run}


## Display only (P-3): the tick job being worked on, {} when none: kind "online" | "batch", its
## OperatingStep phase and position.
func tick_job() -> Dictionary:
	if _job_kind == "":
		return {}
	var p: Dictionary = operating.job_progress()
	p["kind"] = _job_kind
	return p


## Display only: the number of held commands (P-2 b).
func queued() -> int:
	return _queue.size()


## Explicit takeover of a stale writer lock, then reopen.
func takeover(args: PackedStringArray) -> void:
	if store == null or not lock_conflict or state != "readonly" and state != "blocked":
		return
	store.takeover()
	start(args)


## Exit (U-13): ONLINE memory ahead of the checkpoint is committed; a failure leaves the checkpoint,
## and the next open recomputes the rest from now - anchor. HALTED / RECOVERING commit nothing.
## A running tick job and the commands held for it are dropped: never committed, never run (S1).
func shutdown() -> void:
	if store == null:
		return
	_drop_job()
	_queue = []
	if state == "ready" and world["t"] != ckpt_t and World.validate(cat, world).is_empty():
		var c: Dictionary = store.commit(world)
		if c["ok"]:
			_published(c)
	store.close()


## Checks whether this session currently owns the exclusive writer.lock for a safe reset.
func can_reset_save() -> Dictionary:
	if cat == null or eco == null or root.is_empty() or store == null:
		return {"ok": false, "reason": "存档会话尚未就绪，暂时无法重置。"}
	if store.ro_reason != "":
		return {"ok": false, "reason": "当前存档目录处于只读状态（%s），暂时无法重置。" % store.ro_reason}
	if not store.locked or not store._lock_is_mine():
		store.locked = false
		lock_conflict = true
		return {"ok": false, "reason": "当前存档目录正被其他窗口占用，请先关闭其他游戏窗口或完成接管后再重置。"}
	return {"ok": true, "reason": ""}


## Atomic, lock-holding save reset:
## 1) Keeps writer.lock held continuously (never releases lock before cleaning).
## 2) Moves only whitelisted game-owned entries into a temporary staging dir while verifying lock ownership.
## 3) Commits a fresh world-1.json under the same held lock; on any stage or commit failure, rolls back all
##    staged entries so existing save data is preserved intact.
## 4) Purges the staging dir only after world-1.json is durably committed, then resets in-memory session state.
func reset_to_fresh_world(fault_hook: Callable = Callable(), purge_fault_hook: Callable = Callable()) -> Dictionary:
	var chk := can_reset_save()
	if not chk["ok"]:
		return {"ok": false, "error": chk["reason"]}
	var stage_name := ".reset-staging-%s-%d" % [store.token.substr(0, 8), WorldStore._now_ms()]
	var suffix := 0
	while DirAccess.dir_exists_absolute(root.path_join(stage_name)):
		suffix += 1
		stage_name = ".reset-staging-%s-%d-%d" % [store.token.substr(0, 8), WorldStore._now_ms(), suffix]
	var check_lock := func() -> bool:
		return store != null and store._lock_is_mine()
	var staged := SaveRoot.stage_reset_entries(root, stage_name, check_lock, fault_hook)
	if not staged["ok"]:
		if staged.get("lock_lost", false) or not check_lock.call():
			store.locked = false
			lock_conflict = true
		return {"ok": false, "error": staged["error"]}
	var prev_seq_hw: int = store.seq_hw
	var prev_good_seqs: Dictionary = store.good_seqs.duplicate(true)
	store.seq_hw = 0
	store.good_seqs = {}
	var fresh := World.new_world(cat, wall_clock.call(), false)
	var c: Dictionary = store.commit(fresh)
	if not c["ok"]:
		store.seq_hw = prev_seq_hw
		store.good_seqs = prev_good_seqs
		if not check_lock.call():
			store.locked = false
			lock_conflict = true
			return {"ok": false, "error": "写入全新存档时写锁已被其他窗口接管，已立即中止清理与回滚（原暂存数据保留在 %s）" % staged["stage_name"]}
		var leftover_pending := root.path_join("world-1.json.pending")
		if FileAccess.file_exists(leftover_pending) and WorldStore.member_kind(root, "world-1.json.pending") == "plain":
			if not check_lock.call():
				store.locked = false
				lock_conflict = true
				return {"ok": false, "error": "写锁已被其他窗口接管，已中止删除 pending 与回滚（原暂存数据保留在 %s）" % staged["stage_name"]}
			DirAccess.remove_absolute(leftover_pending)
		var rb := SaveRoot.rollback_reset_stage(root, staged["stage_name"], staged["moved"], check_lock)
		if rb.get("lock_lost", false):
			store.locked = false
			lock_conflict = true
			return {"ok": false, "error": "回滚过程中写锁已被其他窗口接管，已立即中止回滚（原暂存数据保留在 %s）" % staged["stage_name"]}
		var err_msg := "写入全新存档失败（%s）" % c["error"]
		if not rb["ok"]:
			err_msg += "；部分旧档回滚失败，暂存于 %s" % staged["stage_name"]
		else:
			err_msg += "，已回滚保留原存档"
		return {"ok": false, "error": err_msg}
	var purged := SaveRoot.purge_reset_stage(root, staged["stage_name"], check_lock, purge_fault_hook)
	# Reset all in-memory session state cleanly while keeping the same store & held writer.lock.
	observations = Observations.new()
	_obs_pending = {}; _obs_batch = {}; _obs_before = {}; _obs_new_round = false
	operating = OperatingStep.new()
	_job_kind = ""
	_job_w = {}
	_queue = []
	_queue_results = []
	_draining = false
	pending = {}
	pending_new_round = false
	layout_issued = {}
	layout_pending = {}
	_trusted = false
	_batch = {}
	_batch_before = {}
	_batch_stop = 0
	_batch_rep = {}
	resume_hint = false
	report_new = false
	last_step = {}
	_saving_step = {}
	_batch_step = {}
	_recovery_reports = []
	_completed_recoveries = []
	_saved_earned = []
	_achievements = []
	_saved_completed = []
	_tutorials = []
	_bridge = {}
	_blueprints = null
	notes = []
	lock_conflict = false
	world = {}
	_published(c)
	if not purged["ok"]:
		_resume("新档已创建，但旧备份/暂存清理未完成")
		return {
			"ok": true,
			"cleanup_ok": false,
			"cleanup_error": purged["error"],
			"stage_name": staged["stage_name"],
			"error": "",
		}
	_resume("存档已重置")
	return {"ok": true, "cleanup_ok": true, "cleanup_error": "", "stage_name": "", "error": ""}
