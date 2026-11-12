extends "res://tests/formal/ft06_k4f_runner.gd"
## FT-10 T1a tutorial state and actions (contract v0.2.1 §3.1, §3.2, §4, §5.1 R1–R4 and the action table;
## G0 PM review P1 #1–#3, P2 #1–#4, #8; coordinator confirmation §四). Real Catalog, Econ, WorldStore and
## Session on verified dirs under --scratch; no new UI.
## VIEW   tutorial_view: no trusted world / blocked future save / new / legacy / future and invalid memory /
##        readonly / unsaved; deep copy, no write; a frozen candidate is never shown (FAULT).
## RULE   R1–R4 (the V10-02 example), R4 order and none left, resume cleared by a real completion (TUT-07
##        chain), a new round keeps the choices, a new PID reads the same.
## ERR    bad action / unknown id / NO_CHANGE / ALREADY_COMPLETE (the idempotence matrix): ready, memory /
##        seq / files unchanged, nothing held, no toast; the same while a tick job runs.
## ACT    the four actions with memory ahead of the checkpoint; skip_all keeps completed / skipped /
##        seen_help / facts; every write isolated (ISO): only seq and world.tutorial change; t / anchor /
##        coins / RP / field_rev / devices / fields / layout qk / forecast_key / observations unchanged.
## LEGACY a legacy world: NO_CHANGE writes nothing; the first real action converts it to v1 once.
## TAIL   Progress "tutorial" kind: no a06 clean-up, no TUT-07 check (control: a command runs both).
## QUEUE  held during a tick job (kind tutorial), run once and checked again (NO_CHANGE when it runs);
##        refused when ONLINE ends.
## FAULT  save fault: HALTED, view pending with the old recommendation, 10 failing retries change nothing,
##        one success; crash before it -> new PID sees the last trusted state; after it the same.
## TUT01  unit truth point (connected and sold, any field, before A01's 1C, resume cleared); two legal build
##        orders; no completion before the chain is whole / for a refund / first aid / no sale; offline batch;
##        unsaved memory raises nothing, the save once, a frozen save nothing until its retry; new round, PID.
## TUT02  unit (manual / auto rows, same-id output, other id, thermal, aid, delete, A06 already earned);
##        real manual, auto (Q2), no output, cancel, aid, A06 already earned; saved once.
## TUTUI  real FormalMain: the TUT-01 toast only after the save, with its §5.2 name, once.
## Run: Godot --headless --path <worktree> --script tests/formal/ft10_t1a_runner.gd ++ --scratch=<abs> --out=<abs>

const NONE := {"achievements": [], "tutorials": []}


func _initialize() -> void:
	_run_t1a()


func _run_t1a() -> void:
	var out := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
		if a.begins_with("--scratch="): scratch = a.substr(10)
		if a.begins_with("--screens="): screens = a.substr(10)
	var t0 := Time.get_ticks_msec()
	cur = "T1a-00"
	if not ok("absolute scratch", scratch.is_absolute_path(), scratch):
		_finish(out, t0)
		return
	cat = Catalog.load_dir()["catalog"]
	eco = Econ.load_dir()["eco"]
	await process_frame
	case_view()
	case_rules()
	case_errors()
	case_actions()
	case_legacy_write()
	case_tail()
	case_queue()
	case_fault()
	await t1a_tut()
	await unmount_fm()
	_finish(out, t0)


## T1a-TUT: TUT-01 / TUT-02 (§5.2; Q2 manual | auto), presented only through the K4f saved delta.
func t1a_tut() -> void:
	case_tut01_unit()
	case_tut01_real()
	case_tut01_negatives()
	case_tut01_batch_fault()
	case_tut02_unit()
	case_tut02_real()
	await case_tut_ui()


func tdone(w: Dictionary, id: String) -> bool:
	return id in w["tutorial"]["completed"]


# ---------------------------------------------------------------- helpers


func tv(s) -> Dictionary:
	return s.tutorial_view()


func sub(s, act, subj) -> Dictionary:
	return s.submit("tutorial", [act, subj])


## Independent R4 oracle on a view: first of TUT-01..08 in neither completed nor skipped (no Progress code).
static func r4(v: Dictionary):
	for id in ["TUT-01", "TUT-02", "TUT-03", "TUT-04", "TUT-05", "TUT-06", "TUT-07", "TUT-08"]:
		if not id in v["completed"] and not id in v["skipped"]:
			return id
	return null


## The persistent choice of a view: [completed, skipped, seen_help, guided, resume_id, recommended].
static func pick(v: Dictionary) -> Array:
	return [v["completed"], v["skipped"], v["seen_help"], v["guided"], v["resume_id"], v["recommended"]]


## A v1 boot world (or w0) whose tutorial takes the keys of tut, seeded on a fresh dir and opened.
func open_tut(name: String, tut := {}, w0 = null) -> Array:
	var w: Dictionary = boot_world(A0) if w0 == null else w0
	w["tutorial"].merge(tut.duplicate(true), true)
	var v := World.validate(cat, w)
	ok(name + ": fixture valid", v.is_empty(), v)
	var d := seed_dir(name, w)
	var s = open(d)
	ok(name + ": ready", s.state == "ready", s.message)
	s.take_completions()
	return [d, s]


## A U1 rotation on F01 as layout items (quoted, never applied): the same-config layout quote key.
func qk_of(s) -> String:
	var d := World.device(s.world, u1(s.world, "F01"))
	var q: Dictionary = s.layout_quote("F01", plan(s.world, [], [], {d["id"]: [d["x"], d["y"], (int(d["rot"]) + 1) % 4]}))
	return str(q.get("quote_key"))


## Everything a tutorial write must not change: the world without seq / tutorial, and its keys.
func iso(s) -> Dictionary:
	var w: Dictionary = s.world.duplicate(true)
	w.erase("seq")
	w.erase("tutorial")
	var revs: Array = []
	for f in s.world["fields"]:
		revs.append(f["field_rev"])
	return {"rest": w, "t": s.world["t"], "anchor": s.world["wall_consumed_ms"], "coins": s.world["coins_uC"],
		"rp": s.world["rp_uRP"], "field_rev": revs, "devices": s.world["devices"].duplicate(true),
		"fields": s.world["fields"].duplicate(true), "qk": qk_of(s), "fk": OperatingStep.forecast_key(s.world),
		"pub": s.observations.publication_id, "cash": s.cash_events(), "ckpt_lead": s.world["t"] - s.ckpt_t}


static func diff_keys(a: Dictionary, b: Dictionary) -> Array:
	var out: Array = []
	for k in a:
		if not b.has(k) or a[k] != b[k]:
			out.append(k)
	for k in b:
		if not a.has(k):
			out.append(k)
	return out


## Player input that changes nothing: ok false with want, still ready, memory / seq / files unchanged,
## nothing held or queued, no toast.
func refused_a(s, d: String, label: String, a: Array, want: Array) -> void:
	var g0 := gens_bytes(d)
	var hw: int = s.store.seq_hw
	var w0 := Codec.payload_text(s.world)
	var q0: int = s.queued()
	var r: Dictionary = s.submit("tutorial", a)
	eq(label, [r["ok"], codes(r["reasons"]), r.has("queued"), s.state, Codec.payload_text(s.world) == w0, s.store.seq_hw,
		gens_bytes(d) == g0, s.queued(), s.take_completions(), s.take_command_results()],
		[false, want, false, "ready", true, hw, true, q0, NONE, []])


func refused(s, d: String, label: String, act, subj, want: Array) -> void:
	refused_a(s, d, label, [act, subj], want)


## A real metadata write: ok, exactly one generation (memory = disk), isolation holds, no tutorial
## completion raised. Returns the view after.
func wrote(s, d: String, label: String, act, subj) -> Dictionary:
	var b := iso(s)
	var hw: int = s.store.seq_hw
	var r: Dictionary = sub(s, act, subj)
	var a := iso(s)
	var top := best(d)
	eq(label + ": saved once", [r["ok"], r["reasons"], s.state, s.world["seq"], top.get("seq"), h(top) == h(s.world)],
		[true, [], "ready", hw + 1, hw + 1, true])
	eq(label + ": isolation (only seq / tutorial)", diff_keys(b["rest"], a["rest"]), [])
	eq(label + ": t / anchor / coins / RP / field_rev / devices / fields / qk / forecast_key / observations",
		[a["t"], a["anchor"], a["coins"], a["rp"], a["field_rev"], a["devices"] == b["devices"], a["fields"] == b["fields"],
		a["qk"], a["fk"], a["pub"], a["cash"] == b["cash"]],
		[b["t"], b["anchor"], b["coins"], b["rp"], b["field_rev"], true, true, b["qk"], b["fk"], b["pub"], true])
	eq(label + ": no tutorial completion raised", s.take_completions()["tutorials"], [])
	return tv(s)


# ---------------------------------------------------------------- view


func case_view() -> void:
	begin("T1a-view-none")
	var s0 = Session.new()
	var v: Dictionary = s0.tutorial_view()
	eq("no trusted world: ok false, NO_TRUSTED_WORLD, every field null, unavailable",
		[v["ok"], codes(v["reasons"]), v["v"], v["completed"], v["saved_completed"], v["skipped"], v["seen_help"], v["guided"],
		v["resume_id"], v["recommended"], v["storage_state"]],
		[false, ["NO_TRUSTED_WORLD"], null, null, null, null, null, null, null, null, "unavailable"])
	eq("no trusted world: an action is refused by state", codes(s0.submit("tutorial", ["skip_all", ""])["reasons"]), ["READ_ONLY"])

	begin("T1a-view-blocked")
	var fw := boot_world(A0)
	fw["tutorial"]["v"] = 2
	fw["seq"] = 1
	var d := fresh("t1a-view-future")
	write_raw(d, "world-1.json", Codec.envelope_bytes(fw))
	var g0 := gens_bytes(d)
	var s = open(d)
	v = tv(s)
	eq("future save: blocked, view NO_TRUSTED_WORLD / unavailable, file kept", [s.state, v["ok"], codes(v["reasons"]), v["recommended"],
		v["storage_state"], gens_bytes(d) == g0], ["blocked", false, ["NO_TRUSTED_WORLD"], null, "unavailable", true])
	crash(s)

	begin("T1a-view-new")
	var ds := open_tut("t1a-view-new")
	d = ds[0]
	s = ds[1]
	v = tv(s)
	eq("new world: v1 defaults, guided false, recommended null (R2), saved",
		[v["ok"], v["reasons"], v["v"], v["completed"], v["saved_completed"], v["skipped"], v["seen_help"], v["guided"], v["resume_id"],
		v["recommended"], v["storage_state"], v["legacy"]],
		[true, [], 1, [], [], [], [], false, null, null, "saved", false])
	v["completed"].append("TUT-01")
	v["seen_help"].append("H01")
	v["saved_completed"].append("TUT-02")
	eq("deep copy: changing a view changes neither memory nor the next view",
		[tv(s)["completed"], tv(s)["seen_help"], tv(s)["saved_completed"], s.world["tutorial"]["completed"], s.world["tutorial"]["seen_help"]],
		[[], [], [], [], []])
	g0 = gens_bytes(d)
	var hw: int = s.store.seq_hw
	var w0 := Codec.payload_text(s.world)
	for i in 20:
		tv(s)
	eq("20 views: nothing written, memory unchanged", [gens_bytes(d) == g0, s.store.seq_hw, Codec.payload_text(s.world) == w0], [true, hw, true])
	run(s, 1)
	eq("one unsaved online tick: storage unsaved, still readable", [tv(s)["ok"], tv(s)["storage_state"]], [true, "unsaved"])
	var s2 = open(d)
	v = s2.tutorial_view()
	eq("a second window: readonly, readable from its loaded world, actions refused READ_ONLY",
		[s2.state, v["ok"], v["storage_state"], v["guided"], codes(s2.submit("tutorial", ["resume_step", "TUT-01"])["reasons"])],
		["readonly", true, "readonly", false, ["READ_ONLY"]])
	s2.store.close()
	# R1 on memory that is not legal (a trusted world never holds it; the view must not repair or show it)
	var keep: Dictionary = s.world["tutorial"].duplicate(true)
	s.world["tutorial"]["v"] = 2
	v = tv(s)
	eq("future tutorial in memory: PROGRESS_FUTURE, every field null", [v["ok"], codes(v["reasons"]), v["completed"], v["guided"], v["recommended"]],
		[false, ["PROGRESS_FUTURE"], null, null, null])
	s.world["tutorial"] = keep.duplicate(true)
	s.world["tutorial"]["guided"] = true
	s.world["tutorial"]["resume_id"] = "TUT-99"
	v = tv(s)
	eq("illegal resume_id in memory: PROGRESS_INVALID, not repaired, the id not shown",
		[v["ok"], codes(v["reasons"]), v["resume_id"], v["recommended"], "TUT-99" in JSON.stringify(v), s.world["tutorial"]["resume_id"]],
		[false, ["PROGRESS_INVALID"], null, null, false, "TUT-99"])
	s.world["tutorial"] = keep.duplicate(true)
	s.world["tutorial"]["completed"] = ["TUT-02", "TUT-01"]
	eq("unordered completed in memory: PROGRESS_INVALID", codes(tv(s)["reasons"]), ["PROGRESS_INVALID"])
	s.world["tutorial"] = keep
	eq("restored: readable again", tv(s)["ok"], true)
	crash(s)

	begin("T1a-view-legacy")
	d = seed_dir("t1a-view-legacy", legacy(boot_world(A0)))
	g0 = gens_bytes(d)
	s = open(d)
	v = tv(s)
	eq("legacy world: readable as the v1 default, legacy true, nothing written, memory still legacy",
		[v["ok"], v["legacy"], v["v"], v["completed"], v["skipped"], v["seen_help"], v["guided"], v["resume_id"], v["recommended"],
		v["storage_state"], gens_bytes(d) == g0, Progress.is_legacy(s.world)],
		[true, true, 1, [], [], [], false, null, null, "saved", true, true])
	crash(s)


# ---------------------------------------------------------------- R1–R4


func case_rules() -> void:
	begin("T1a-R1-R4")
	var ds := open_tut("t1a-rules", {"completed": ["TUT-01", "TUT-02"], "guided": true})
	var d: String = ds[0]
	var s = ds[1]
	var v := tv(s)
	eq("R4: guided, no resume, TUT-03/04 open -> TUT-03", [v["recommended"], r4(v)], ["TUT-03", "TUT-03"])
	v = wrote(s, d, "resume_step TUT-04", "resume_step", "TUT-04")
	eq("R3: resume_step(TUT-04) -> TUT-04 although its conditions are missing", [v["guided"], v["resume_id"], v["recommended"]], [true, "TUT-04", "TUT-04"])
	v = wrote(s, d, "skip_step current TUT-04", "skip_step", "TUT-04")
	eq("skip_step(current): resume cleared, guided kept, R4 -> TUT-03", [v["skipped"], v["guided"], v["resume_id"], v["recommended"]],
		[["TUT-04"], true, null, "TUT-03"])
	v = wrote(s, d, "resume_step skipped TUT-04", "resume_step", "TUT-04")
	eq("resume_step of a skipped step: leaves skipped, R3 -> TUT-04", [v["skipped"], v["resume_id"], v["recommended"]], [[], "TUT-04", "TUT-04"])
	v = wrote(s, d, "skip_step other TUT-03", "skip_step", "TUT-03")
	eq("skip_step(not the resume): resume kept", [v["skipped"], v["resume_id"], v["recommended"]], [["TUT-03"], "TUT-04", "TUT-04"])
	v = wrote(s, d, "seen_help H07", "seen_help", "H07")
	v = wrote(s, d, "skip_all", "skip_all", "")
	eq("skip_all: guided false, resume null, R2 -> null; completed / skipped / seen_help kept",
		pick(v), [["TUT-01", "TUT-02"], ["TUT-03"], ["H07"], false, null, null])
	v = wrote(s, d, "resume_step TUT-06 after skip_all", "resume_step", "TUT-06")
	eq("explicit resume_step turns guidance on again", [v["guided"], v["resume_id"], v["recommended"]], [true, "TUT-06", "TUT-06"])
	v = wrote(s, d, "skip_step TUT-06", "skip_step", "TUT-06")
	eq("R4 skips completed and skipped, in fixed order -> TUT-04", [v["skipped"], v["recommended"], r4(v)], [["TUT-03", "TUT-06"], "TUT-04", "TUT-04"])
	for id in ["TUT-04", "TUT-05", "TUT-07"]:
		v = wrote(s, d, "skip_step " + id, "skip_step", id)
		eq("R4 after skipping %s (oracle)" % id, v["recommended"], r4(v))
	eq("R4 -> TUT-08, the last left", v["recommended"], "TUT-08")
	v = wrote(s, d, "skip_step TUT-08", "skip_step", "TUT-08")
	eq("R4: none left -> null while guided", [v["guided"], v["recommended"]], [true, null])
	var before := pick(v)
	crash(s)
	s = open(d)
	eq("new PID: the same saved choice", pick(tv(s)), before)
	var r: Dictionary = s.new_round()
	eq("new round: ok, completed / skipped / seen_help / guided / resume kept", [r["ok"], pick(tv(s))], [true, before])
	crash(s)
	s = open(d)
	eq("new round saved: the same choice in a new PID", pick(tv(s)), before)
	crash(s)

	# R3 cleared by a real completion: the TUT-07 chain (S -> A -> E) on resume TUT-07
	begin("T1a-R3-clear")
	var w := dual()
	w["tutorial"]["guided"] = true
	w["tutorial"]["resume_id"] = "TUT-07"
	ds = open_tut("t1a-r3", {}, w)
	d = ds[0]
	s = ds[1]
	run(s, 1)
	eq("resume TUT-07 recommended", tv(s)["recommended"], "TUT-07")
	chain(s)
	v = tv(s)
	eq("TUT-07 completed in memory: resume cleared, guided kept, R4 next; not yet saved",
		[v["completed"].has("TUT-07"), v["resume_id"], v["guided"], v["recommended"], v["saved_completed"].has("TUT-07")],
		[true, null, true, r4(v), false])
	run_until(s, func(): return done(best(d)), Session.SAVE_EVERY + 5)
	crash(s)
	s = open(d)
	v = tv(s)
	eq("saved and reopened: completed / resume / recommendation as in memory",
		[v["completed"].has("TUT-07"), v["saved_completed"].has("TUT-07"), v["resume_id"], v["recommended"]], [true, true, null, r4(v)])
	crash(s)


# ---------------------------------------------------------------- errors / idempotence


func case_errors() -> void:
	begin("T1a-errors")
	var ds := open_tut("t1a-err", {"completed": ["TUT-01"], "skipped": ["TUT-02"], "seen_help": ["H03"], "guided": true, "resume_id": "TUT-04"})
	var d: String = ds[0]
	var s = ds[1]
	_error_matrix(s, d, "")
	s._begin_online()
	ok("a tick job runs", not s.tick_job().is_empty())
	_error_matrix(s, d, " (tick job)")
	s._online_done(s.operating.advance(Session.FAR_US))
	eq("job ended: nothing was held", [s.queued(), s.take_command_results()], [0, []])
	var v := wrote(s, d, "skip_all", "skip_all", "")
	refused(s, d, "skip_all when already off: NO_CHANGE", "skip_all", "", ["TUTORIAL_NO_CHANGE"])
	eq("guidance off, the sets kept", pick(v), [["TUT-01"], ["TUT-02"], ["H03"], false, null, null])
	crash(s)


func _error_matrix(s, d: String, tag: String) -> void:
	refused(s, d, "unknown action" + tag, "restart", "TUT-03", ["TUTORIAL_BAD_ACTION"])
	refused(s, d, "action not a string" + tag, 7, "TUT-03", ["TUTORIAL_BAD_ACTION"])
	refused(s, d, "action null" + tag, null, "", ["TUTORIAL_BAD_ACTION"])
	refused_a(s, d, "no arguments" + tag, [], ["TUTORIAL_BAD_ACTION"])
	refused_a(s, d, "one argument" + tag, ["skip_all"], ["TUTORIAL_BAD_ACTION"])
	refused_a(s, d, "three arguments" + tag, ["skip_step", "TUT-03", "x"], ["TUTORIAL_BAD_ACTION"])
	refused(s, d, "skip_all with a subject" + tag, "skip_all", "TUT-01", ["TUTORIAL_BAD_ACTION"])
	refused(s, d, "resume_step TUT-09" + tag, "resume_step", "TUT-09", ["UNKNOWN_TUTORIAL"])
	refused(s, d, "resume_step 3" + tag, "resume_step", 3, ["UNKNOWN_TUTORIAL"])
	refused(s, d, "skip_step a help id" + tag, "skip_step", "H01", ["UNKNOWN_TUTORIAL"])
	refused(s, d, "skip_step lower case" + tag, "skip_step", "tut-03", ["UNKNOWN_TUTORIAL"])
	refused(s, d, "seen_help H15" + tag, "seen_help", "H15", ["UNKNOWN_HELP"])
	refused(s, d, "seen_help a step id" + tag, "seen_help", "TUT-01", ["UNKNOWN_HELP"])
	refused(s, d, "seen_help null" + tag, "seen_help", null, ["UNKNOWN_HELP"])
	refused(s, d, "skip_step completed TUT-01: NO_CHANGE (not undone, not skipped)" + tag, "skip_step", "TUT-01", ["TUTORIAL_NO_CHANGE"])
	refused(s, d, "skip_step skipped TUT-02: NO_CHANGE" + tag, "skip_step", "TUT-02", ["TUTORIAL_NO_CHANGE"])
	refused(s, d, "resume_step completed TUT-01: ALREADY_COMPLETE" + tag, "resume_step", "TUT-01", ["TUTORIAL_ALREADY_COMPLETE"])
	refused(s, d, "resume_step current TUT-04: NO_CHANGE" + tag, "resume_step", "TUT-04", ["TUTORIAL_NO_CHANGE"])
	refused(s, d, "seen_help H03 again: NO_CHANGE" + tag, "seen_help", "H03", ["TUTORIAL_NO_CHANGE"])
	eq("after the matrix" + tag + ": state unchanged", pick(tv(s)), [["TUT-01"], ["TUT-02"], ["H03"], true, "TUT-04", "TUT-04"])


# ---------------------------------------------------------------- actions / isolation


func case_actions() -> void:
	begin("T1a-actions")
	var ds := open_tut("t1a-act", {"completed": ["TUT-01"], "seen_help": ["H02"]})
	var d: String = ds[0]
	var s = ds[1]
	run(s, 3)
	eq("memory leads the checkpoint by 3 unsaved ticks", s.world["t"] - s.ckpt_t, 3)
	var v := wrote(s, d, "resume_step TUT-03 (with unsaved ticks)", "resume_step", "TUT-03")
	eq("resume_step: guided, resume TUT-03; the unsaved ticks committed with it (checkpoint = memory)",
		[v["guided"], v["resume_id"], v["recommended"], s.world["t"] - s.ckpt_t, v["storage_state"]], [true, "TUT-03", "TUT-03", 0, "saved"])
	v = wrote(s, d, "seen_help H01", "seen_help", "H01")
	eq("seen_help: fixed H order", v["seen_help"], ["H01", "H02"])
	# FT-10 T2: H14 now completes TUT-08 (ft10_t2_runner TUT08); this metadata-only case uses H13 (no step).
	v = wrote(s, d, "seen_help H13", "seen_help", "H13")
	v = wrote(s, d, "skip_step TUT-03 (current)", "skip_step", "TUT-03")
	eq("skip_step current", [v["skipped"], v["resume_id"], v["guided"]], [["TUT-03"], null, true])
	v = wrote(s, d, "skip_step TUT-05", "skip_step", "TUT-05")
	v = wrote(s, d, "resume_step TUT-05", "resume_step", "TUT-05")
	eq("resume_step leaves skipped only for that id", [v["skipped"], v["resume_id"]], [["TUT-03"], "TUT-05"])
	var facts0: Dictionary = s.world["tutorial"]["facts"].duplicate(true)
	run(s, 2)
	facts0 = s.world["tutorial"]["facts"].duplicate(true)
	v = wrote(s, d, "skip_all", "skip_all", "")
	eq("skip_all keeps completed / skipped / seen_help / facts; only guided / resume change",
		[pick(v), s.world["tutorial"]["facts"] == facts0], [[["TUT-01"], ["TUT-03"], ["H01", "H02", "H13"], false, null, null], true])
	var keep := pick(v)
	crash(s)
	s = open(d)
	eq("new PID: the same", pick(tv(s)), keep)
	crash(s)


func case_legacy_write() -> void:
	begin("T1a-legacy-write")
	var lw0 := legacy(boot_world(A0))
	var d := seed_dir("t1a-legw", lw0)
	var s = open(d)
	refused(s, d, "legacy: skip_all on the default is NO_CHANGE, nothing written", "skip_all", "", ["TUTORIAL_NO_CHANGE"])
	ok("still legacy in memory and on disk", Progress.is_legacy(s.world) and Progress.is_legacy(best(d)))
	var before := strip(s.world)
	var r: Dictionary = sub(s, "seen_help", "H01")
	var top := best(d)
	var after := strip(top)
	before.erase("seq")
	after.erase("seq")
	eq("legacy: the first real action saves a v1 world once (§3.1), economy unchanged",
		[r["ok"], Progress.classify(cat, top), top["tutorial"]["seen_help"], top["achievements"], ach(top), diff_keys(before, after)],
		[true, "v1", ["H01"], Progress.default_achievements(), Progress.default_field_ach(top["round_index"]), []])
	crash(s)


# ---------------------------------------------------------------- tail


func case_tail() -> void:
	begin("T1a-tail")
	var w := dual()
	ach(w)["a02_sold"] = true
	ach(w, "F02")["a02_sold"] = true
	var f := flow(w)
	f["stage"] = "sold"
	f["save_ref"] = {"blueprint_id": "a".repeat(32), "gen": 1, "sha256": "b".repeat(64)}
	f["apply_ref"] = {"nonce": "c".repeat(32), "quote_key": "d".repeat(64), "t": 0}
	ach(w)["a06"] = [[999, 0, 0, "manual", "await_output"]]
	var c1: Dictionary = w.duplicate(true)
	var r := Progress.advance_candidate(cat, w, c1, {"kind": "tutorial", "action": "seen_help", "subject": "H01"})
	var x0: Dictionary = w.duplicate(true)
	var x1: Dictionary = c1.duplicate(true)
	x0.erase("tutorial")
	x1.erase("tutorial")
	eq("tutorial kind: only the metadata; no TUT-07 completion, the stale a06 row untouched",
		[r["ok"], c1["tutorial"]["seen_help"], c1["tutorial"]["completed"], r["completed_delta"], r["earned_delta"], ach(c1)["a06"].size(), x0 == x1],
		[true, ["H01"], [], [], [], 1, true])
	var c2: Dictionary = w.duplicate(true)
	r = Progress.advance_candidate(cat, w, c2, {"kind": "command", "cmd": "priority"})
	eq("control: a command candidate runs the tail (TUT-07, a06 clean-up)", [c2["tutorial"]["completed"], ach(c2)["a06"]], [["TUT-07"], []])
	var c3: Dictionary = w.duplicate(true)
	r = Progress.advance_candidate(cat, w, c3, {"kind": "tutorial", "action": "bogus", "subject": ""})
	eq("tutorial kind with an unchecked action: ok false (the Session never sends one)", [r["ok"], codes(r["reasons"])], [false, ["TUTORIAL_BAD_ACTION"]])
	var lw0 := legacy(boot_world(A0))
	r = Progress.advance_candidate(cat, lw0.duplicate(true), lw0, {"kind": "tutorial", "action": "resume_step", "subject": "TUT-02"})
	eq("legacy candidate: v1 with the action", [r["ok"], Progress.classify(cat, lw0), lw0["tutorial"]["resume_id"]], [true, "v1", "TUT-02"])


# ---------------------------------------------------------------- queue


func case_queue() -> void:
	begin("T1a-queue")
	var ds := open_tut("t1a-queue")
	var d: String = ds[0]
	var s = ds[1]
	var hw: int = s.store.seq_hw
	s._begin_online()
	var r1 := sub(s, "resume_step", "TUT-02")
	var r2 := sub(s, "resume_step", "TUT-02")
	eq("tick job: both held (QUEUED with ids, not a success), memory and disk unchanged",
		[r1["ok"], codes(r1["reasons"]), r2["queued"] == r1["queued"] + 1, s.queued(), tv(s)["guided"], s.store.seq_hw],
		[false, ["QUEUED"], true, 2, false, hw])
	s._online_done(s.operating.advance(Session.FAR_US))
	for i in 3:
		s.frame()
	var res: Array = s.take_command_results()
	eq("after the job: run in order, once; the second checked again is NO_CHANGE",
		[res.map(func(e): return [e["kind"], e["cmd"], e["id"]]), res[0]["result"]["ok"] if res.size() > 0 else null,
		codes(res[1]["result"]["reasons"]) if res.size() > 1 else null],
		[[["tutorial", "tutorial", r1["queued"]], ["tutorial", "tutorial", r2["queued"]]], true, ["TUTORIAL_NO_CHANGE"]])
	eq("one write: resume TUT-02 in memory and on disk", [tv(s)["resume_id"], best(d)["tutorial"]["resume_id"], s.store.seq_hw], ["TUT-02", "TUT-02", hw + 1])
	s._begin_online()
	var r3 := sub(s, "skip_step", "TUT-03")
	ok("held again", r3.has("queued"), r3)
	s.resume_hint = true
	s.frame()
	res = s.take_command_results()
	eq("ONLINE ended (recovery): the held action refused, not run",
		[res.map(func(e): return [e["kind"], e["id"], codes(e["result"]["reasons"])]), tv(s)["skipped"], best(d)["tutorial"]["skipped"]],
		[[["tutorial", r3["queued"], ["RECOVERING"]]], [], []])
	settle(s)
	eq("ready again", s.state, "ready")
	crash(s)


# ---------------------------------------------------------------- fault / retry / PID


func case_fault() -> void:
	begin("T1a-fault-crash")
	var tut := {"completed": ["TUT-01", "TUT-02"], "guided": true}
	var ds := open_tut("t1a-fault-c", tut)
	var d: String = ds[0]
	var s = ds[1]
	s.store.fault = {"write": true}
	var r := sub(s, "resume_step", "TUT-04")
	eq("save fault: SAVE_FAILED, HALTED", [codes(r["reasons"]), s.state], [["SAVE_FAILED"], "halted"])
	crash(s)
	s = open(d)
	var v := tv(s)
	eq("crash before retry: new PID sees the last trusted state", [v["resume_id"], v["recommended"], v["storage_state"]], [null, "TUT-03", "saved"])
	crash(s)

	begin("T1a-fault-retry")
	ds = open_tut("t1a-fault-r", tut)
	d = ds[0]
	s = ds[1]
	var v0 := tv(s)
	eq("before: R4 TUT-03", v0["recommended"], "TUT-03")
	s.store.fault = {"write": true}
	r = sub(s, "resume_step", "TUT-04")
	v = tv(s)
	eq("frozen: view pending, old choice and recommendation; the candidate holds the new one (not shown)",
		[s.state, v["ok"], v["storage_state"], pick(v), s.pending.get("tutorial", {}).get("resume_id")],
		["halted", true, "pending", pick(v0), "TUT-04"])
	eq("HALTED: further actions refused by state (user errors too), nothing held",
		[codes(sub(s, "skip_all", "")["reasons"]), codes(sub(s, "bogus", "")["reasons"]), s.queued()], [["HALTED"], ["HALTED"], 0])
	var frozen := Codec.payload_text(s.pending)
	var g0 := gen_files(d)
	var top0: int = best(d)["seq"]
	var all_failed := true
	var same := true
	for i in 10:
		var rr: Dictionary = s.retry()
		all_failed = all_failed and not rr["ok"] and codes(rr["reasons"]) == ["SAVE_FAILED"] and s.state == "halted"
		same = same and pick(tv(s)) == pick(v0) and Codec.payload_text(s.pending) == frozen
	eq("10 failing retries: still HALTED, the recommendation does not switch, the same frozen payload, no new generation (only the store's unloaded .pending traces)",
		[all_failed, same, gen_files(d) == g0, best(d)["seq"], s.take_completions()], [true, true, true, top0, NONE])
	s.store.fault = {}
	r = s.retry()
	v = tv(s)
	eq("successful retry: switched once (R3 TUT-04), saved, ready", [r["ok"], s.state, v["resume_id"], v["recommended"], v["storage_state"],
		best(d)["tutorial"]["resume_id"]], [true, "ready", "TUT-04", "TUT-04", "saved", "TUT-04"])
	eq("no completion raised by the metadata retry", s.take_completions(), NONE)
	crash(s)
	s = open(d)
	eq("new PID after success: the same", [tv(s)["resume_id"], tv(s)["recommended"]], ["TUT-04", "TUT-04"])
	crash(s)


# ---------------------------------------------------------------- TUT-01


func case_tut01_unit() -> void:
	begin("T1a-TUT01-unit")
	var w := boot_world(A0)
	var a := tick(w, {"F01": [false, 9]})
	eq("not connected: no TUT-01", [tdone(w, "TUT-01"), a["completed_delta"]], [false, []])
	a = tick(w, {"F01": [true, 0]})
	eq("connected, no sale: no TUT-01", [tdone(w, "TUT-01"), a["completed_delta"]], [false, []])
	w["tutorial"]["guided"] = true
	w["tutorial"]["resume_id"] = "TUT-01"
	a = tick(w, {"F01": [true, 5]})
	eq("connected and sold 5 uC: TUT-01, resume cleared, guided kept; A01 not earned (1C not reached)",
		[w["tutorial"]["completed"], a["completed_delta"], w["tutorial"]["resume_id"], w["tutorial"]["guided"], earned(w), sale(w)],
		[["TUT-01"], ["TUT-01"], null, true, [], 5])
	a = tick(w, {"F01": [true, 5]})
	eq("again: once", [w["tutorial"]["completed"], a["completed_delta"]], [["TUT-01"], []])
	var w2 := two_fields()
	a = tick(w2, {"F01": [false, 0], "F02": [true, 3]})
	eq("any field: an F02 sale completes it", [w2["tutorial"]["completed"], a["completed_delta"]], [["TUT-01"], ["TUT-01"]])
	var w3 := boot_world(A0)
	w3["tutorial"]["skipped"] = ["TUT-01"]
	tick(w3, {"F01": [true, 1]})
	eq("a skipped step still completes by the real event (completed wins in queries)", [w3["tutorial"]["completed"], w3["tutorial"]["skipped"]], [["TUT-01"], ["TUT-01"]])


func case_tut01_real() -> void:
	begin("T1a-TUT01-bootstrap")
	var w0 := boot_world(A0)
	var d := seed_dir("t1a-tut01-a", w0)
	var s = open(d)
	s.take_completions()
	run(s, 1)
	var v := tv(s)
	eq("bootstrap order, first tick: completed in memory, not saved, nothing raised, storage unsaved",
		[v["completed"], v["saved_completed"], v["storage_state"], s.take_completions(), sale(s.world) > 0],
		[["TUT-01"], [], "unsaved", NONE, true])
	note("first tick F01 sale_uC / A01 (the boot chain may reach 1C at once; the unit case shows TUT-01 below 1C)", [sale(s.world), earned(s.world).has("A01")])
	var n := run_until(s, func(): return tdone(best(d), "TUT-01"), Session.SAVE_EVERY + 5)
	note("ticks to the TUT-01 save", n)
	var got: Array = s.take_completions()["tutorials"]
	eq("saved: raised once through the K4f delta", [got, tv(s)["saved_completed"]], [["TUT-01"], ["TUT-01"]])
	run(s, Session.SAVE_EVERY + 1)
	eq("the next save: not again", s.take_completions()["tutorials"], [])
	crash(s)
	s = open(d)
	eq("new PID: history has it, no replay", [s.saved_history()["tutorials"], s.take_completions()["tutorials"], tv(s)["completed"]],
		[["TUT-01"], [], ["TUT-01"]])
	var r: Dictionary = s.new_round()
	eq("new round: completed kept", [r["ok"], tv(s)["completed"], best(d)["tutorial"]["completed"]], [true, ["TUT-01"], ["TUT-01"]])
	crash(s)

	begin("T1a-TUT01-reverse")
	d = seed_dir("t1a-tut01-b", World.new_world(cat, A0))
	s = open(d)
	s.take_completions()
	var rc = JSON.parse_string(FileAccess.get_file_as_string(Catalog.DEFAULT_DIR.path_join("reference-cases.json")))
	var order: Array = rc["bootstrap_F01"].duplicate()
	order.reverse()
	var early := false
	for i in order.size():
		var b: Dictionary = order[i]
		var br: Dictionary = s.submit("build", ["F01", b["kind"], int(b["anchor"][0]), int(b["anchor"][1]), int(b["rotation"])])
		ok("build %s (reverse order)" % b["kind"], br["ok"], br.get("reasons"))
		if i < order.size() - 1:
			run(s, 2)
			early = early or tdone(s.world, "TUT-01")
	eq("chain incomplete during the reverse build: never completed", early, false)
	run(s, 1)
	eq("chain whole: the first sale completes TUT-01 (another legal build order)", [tdone(s.world, "TUT-01"), sale(s.world) > 0], [true, true])
	run_until(s, func(): return tdone(best(d), "TUT-01"), Session.SAVE_EVERY + 5)
	eq("saved once", s.take_completions()["tutorials"], ["TUT-01"])
	crash(s)


func case_tut01_negatives() -> void:
	begin("T1a-TUT01-refund")
	var w := boot_world(A0)
	var rid := -1
	for dv in w["devices"]:
		if dv["kind"] == "U1":
			rid = dv["id"]
	var d := seed_dir("t1a-tut01-refund", w)
	var s = open(d)
	var c0 := coins(s.world)
	var x := txn(s, plan(s.world, [rid]))
	ok("sell the customer U1 (refund)", x["ok"] and coins(s.world) > c0, [x.get("reasons"), coins(s.world), c0])
	run(s, 3)
	eq("refund then ticks without a customer: no TUT-01", [tdone(s.world, "TUT-01"), tdone(best(d), "TUT-01"), sale(s.world)], [false, false, 0])
	crash(s)

	begin("T1a-TUT01-aid")
	var wa := expired_world(0)
	wa["coins_uC"] = "0"
	d = seed_dir("t1a-tut01-aid", wa)
	s = open(d)
	run(s, 1)
	eq("first aid tick (aid repair started, nothing sold): no TUT-01", [s.world["first_aid_used"], tdone(s.world, "TUT-01"), sale(s.world)], [1, false, 0])
	crash(s)


func case_tut01_batch_fault() -> void:
	begin("T1a-TUT01-batch")
	var d := seed_dir("t1a-tut01-batch", boot_world(A0))
	var s = open(d)
	crash(s)
	wall = int(best(d)["wall_consumed_ms"]) + 120 * 1000
	s = open(d)
	settle(s)
	eq("offline batch: completed and saved by the batch commit; raised once after ready",
		[s.state, tdone(best(d), "TUT-01"), s.take_completions()["tutorials"], s.take_completions()["tutorials"]], ["ready", true, ["TUT-01"], []])
	crash(s)

	begin("T1a-TUT01-fault")
	d = seed_dir("t1a-tut01-fault", boot_world(A0))
	s = open(d)
	s.take_completions()
	s.store.fault = {"write": true}
	run_until(s, func(): return s.state == "halted", Session.SAVE_EVERY + 5)
	eq("save point fails: HALTED, the frozen candidate has TUT-01, disk does not, view pending, nothing raised",
		[s.state, tdone(s.pending, "TUT-01"), tdone(best(d), "TUT-01"), tv(s)["storage_state"], s.take_completions()], ["halted", true, false, "pending", NONE])
	var quiet := true
	for i in 5:
		s.retry()
		quiet = quiet and s.take_completions() == NONE
	ok("5 failing retries raise nothing", quiet)
	s.store.fault = {}
	var r: Dictionary = s.retry()
	eq("successful retry: saved, raised once", [r["ok"], tdone(best(d), "TUT-01"), s.take_completions()["tutorials"], s.take_completions()["tutorials"]],
		[true, true, ["TUT-01"], []])
	crash(s)


# ---------------------------------------------------------------- TUT-02


func case_tut02_unit() -> void:
	begin("T1a-TUT02-unit")
	var w := expired_world()
	var t: int = w["t"]
	var c: Dictionary = Commands.repair(cat, w, 1, "normal_expired")["world"]
	Progress.advance_candidate(cat, w, c, {"kind": "command", "cmd": "repair"})
	var end_t: int = g1(c)["repair"]["end_t"]
	eq("manual row", rows(c), [[1, t, end_t, "manual", "repairing"]])
	g1(c)["repair"] = null
	g1(c)["status"] = "ok"
	c["t"] = end_t + 1
	var a := ftick(c, {"F01": {"heat": {"ids": [1], "out": [0]}}}, {"repaired": [{"id": 1, "kind": "normal"}]})
	eq("repaired, no output: no TUT-02", [tdone(c, "TUT-02"), a["completed_delta"]], [false, []])
	a = ftick(c, {"F01": {"heat": {"ids": [2, 1], "out": [4, 0]}}})
	eq("another id's output: no TUT-02", tdone(c, "TUT-02"), false)
	c["tutorial"]["guided"] = true
	c["tutorial"]["resume_id"] = "TUT-02"
	a = ftick(c, {"F01": {"heat": {"ids": [1], "out": [3]}}})
	eq("same-id output: TUT-02 with A06, resume cleared", [c["tutorial"]["completed"], a["completed_delta"], earned(c), c["tutorial"]["resume_id"]],
		[["TUT-02"], ["TUT-02"], ["A06"], null])
	# A06 already earned: a later normal repair still completes TUT-02, A06 not raised again
	var w2 := expired_world()
	w2["achievements"]["earned"] = ["A06"]
	var c2: Dictionary = Commands.repair(cat, w2, 1, "normal_expired")["world"]
	Progress.advance_candidate(cat, w2, c2, {"kind": "command", "cmd": "repair"})
	g1(c2)["repair"] = null
	g1(c2)["status"] = "ok"
	a = ftick(c2, {"F01": {"heat": {"ids": [1], "out": [2]}}}, {"repaired": [{"id": 1, "kind": "normal"}]})
	eq("A06 already earned: TUT-02 completes, no A06 delta", [c2["tutorial"]["completed"], a["completed_delta"], a["earned_delta"]], [["TUT-02"], ["TUT-02"], []])
	# auto source (Q2): the step's automatic repair opens an auto row
	var c3: Dictionary = expired_world()
	g1(c3)["repair"] = {"kind": "normal", "end_t": t + 5, "paid_C": 1}
	ftick(c3, {"F01": {"heat": {"ids": [1], "out": [0]}}}, {"auto_repairs": [1]})
	eq("auto row", rows(c3).map(func(r): return [r[0], r[3], r[4]]), [[1, "auto", "repairing"]])
	g1(c3)["repair"] = null
	a = ftick(c3, {"F01": {"heat": {"ids": [1], "out": [6]}}}, {"repaired": [{"id": 1, "kind": "normal"}]})
	eq("auto repaired and produced: TUT-02 (Q2)", [tdone(c3, "TUT-02"), a["completed_delta"]], [true, ["TUT-02"]])
	# thermal: no row, its completion and output do not complete it
	var w4 := expired_world()
	var c4: Dictionary = w4.duplicate(true)
	g1(c4)["repair"] = {"kind": "thermal", "end_t": t + 10, "paid_C": 1}
	Progress.advance_candidate(cat, w4, c4, {"kind": "command", "cmd": "repair"})
	eq("thermal repair: no row", rows(c4), [])
	g1(c4)["repair"] = null
	a = ftick(c4, {"F01": {"heat": {"ids": [1], "out": [6]}}}, {"repaired": [{"id": 1, "kind": "thermal"}]})
	eq("thermal repaired and produced: no TUT-02", [tdone(c4, "TUT-02"), a["completed_delta"]], [false, []])
	# first aid drops the row
	var w5 := expired_world()
	var c5: Dictionary = Commands.repair(cat, w5, 1, "normal_expired")["world"]
	Progress.advance_candidate(cat, w5, c5, {"kind": "command", "cmd": "repair"})
	ftick(c5, {"F01": {"heat": {"ids": [1], "out": [0]}}}, {"first_aid": 1, "aid_device": 1})
	eq("first aid: row dropped", rows(c5), [])
	g1(c5)["repair"] = null
	ftick(c5, {"F01": {"heat": {"ids": [1], "out": [6]}}}, {"repaired": [{"id": 1, "kind": "normal"}]})
	eq("aid repaired and produced: no TUT-02", tdone(c5, "TUT-02"), false)
	# deleted during the repair: the row goes
	var w6 := expired_world()
	var c6: Dictionary = Commands.repair(cat, w6, 1, "normal_expired")["world"]
	Progress.advance_candidate(cat, w6, c6, {"kind": "command", "cmd": "repair"})
	var c7: Dictionary = c6.duplicate(true)
	c7["devices"] = c7["devices"].filter(func(dv): return dv["id"] != 1)
	Progress.advance_candidate(cat, c6, c7, {"kind": "command", "cmd": "move"})
	eq("deleted: row dropped", rows(c7), [])
	ftick(c7, {"F01": {"heat": {"ids": [1], "out": [6]}}}, {"repaired": [{"id": 1, "kind": "normal"}]})
	eq("deleted then output on the id: no TUT-02", tdone(c7, "TUT-02"), false)


func case_tut02_real() -> void:
	var dur: int = cat.repair_duration_s("G1", false)
	begin("T1a-TUT02-manual")
	var d := seed_dir("t1a-tut02-m", expired_world())
	var s = open(d)
	s.take_completions()
	ok("manual repair", s.submit("repair", [1, "normal_expired"])["ok"])
	run_until(s, func(): return tdone(s.world, "TUT-02"), dur + 5)
	eq("repaired, same-id output: TUT-02 with A06 in memory", [tdone(s.world, "TUT-02"), earned(s.world).has("A06")], [true, true])
	run_until(s, func(): return tdone(best(d), "TUT-02"), Session.SAVE_EVERY + 5)
	var got: Array = s.take_completions()["tutorials"]
	ok("saved: TUT-02 raised once", got.count("TUT-02") == 1, got)
	run(s, Session.SAVE_EVERY + 1)
	eq("not again", s.take_completions()["tutorials"].has("TUT-02"), false)
	crash(s)

	begin("T1a-TUT02-no-output")
	d = seed_dir("t1a-tut02-off", expired_world())
	s = open(d)
	ok("repair", s.submit("repair", [1, "normal_expired"])["ok"])
	ok("switch off during the repair", s.submit("gen_on", [1, false])["ok"])
	run(s, dur + 3)
	eq("repaired, no output: no TUT-02", [g1(s.world)["status"], tdone(s.world, "TUT-02")], ["ok", false])
	crash(s)

	begin("T1a-TUT02-cancel")
	d = seed_dir("t1a-tut02-cancel", expired_world())
	s = open(d)
	ok("repair", s.submit("repair", [1, "normal_expired"])["ok"])
	ok("cancel", s.submit("cancel_repair", [1])["ok"])
	run(s, dur + 3)
	eq("cancelled: no TUT-02", tdone(s.world, "TUT-02"), false)
	crash(s)

	begin("T1a-TUT02-auto")
	var w := expired_world()
	w["researched"].append_array(["T1-01", "T1-02", "T2-00", "T2-01"])
	w["researched"].sort()
	World.field_rec(w, "F01")["auto_maint"] = true
	d = seed_dir("t1a-tut02-auto", w)
	s = open(d)
	run_until(s, func(): return tdone(s.world, "TUT-02"), dur + 5)
	eq("auto repair completed and produced: TUT-02 (Q2)", tdone(s.world, "TUT-02"), true)
	crash(s)

	begin("T1a-TUT02-aid")
	var wa := expired_world(0)
	wa["coins_uC"] = "0"
	d = seed_dir("t1a-tut02-aid", wa)
	s = open(d)
	run(s, dur + 5)
	eq("aid repair completed and produced: no TUT-02, no A06",
		[g1(s.world)["status"], s.world["first_aid_used"], tdone(s.world, "TUT-02"), earned(s.world).has("A06")], ["ok", 1, false, false])
	crash(s)

	begin("T1a-TUT02-a06-earned")
	var we := expired_world()
	we["achievements"]["earned"] = ["A06"]
	d = seed_dir("t1a-tut02-a06", we)
	s = open(d)
	s.take_completions()
	ok("repair", s.submit("repair", [1, "normal_expired"])["ok"])
	run_until(s, func(): return tdone(best(d), "TUT-02"), dur + Session.SAVE_EVERY + 5)
	var c: Dictionary = s.take_completions()
	eq("A06 already earned: TUT-02 completes and is raised; A06 not raised again",
		[tdone(best(d), "TUT-02"), c["tutorials"].has("TUT-02"), c["achievements"].has("A06")], [true, true, false])
	crash(s)


# ---------------------------------------------------------------- UI (K4f path)


func case_tut_ui() -> void:
	begin("T1a-TUT-ui")
	var d := seed_dir("t1a-tut-ui", boot_world(A0))
	await mount_fm(d, Vector2i(1280, 720), 100)
	ok("formal main ready", fm.session.state == "ready", fm.session.message)
	await tick_frames(1)
	eq("TUT-01 in memory only: no toast", [tdone(fm.session.world, "TUT-01"), fm.completion_label.text], [true, ""])
	var n := 0
	while not tdone(best(d), "TUT-01") and n < Session.SAVE_EVERY + 5:
		await tick_frames(1)
		n += 1
	await still_frames(2)
	ok("saved: the toast names TUT-01 首次供电 (§5.2)", "TUT-01 首次供电" in fm.completion_label.text, fm.completion_label.text)
	var t1: String = fm.completion_label.text
	await tick_frames(Session.SAVE_EVERY + 1)
	await still_frames(2)
	eq("a later save: TUT-01 not added again", fm.completion_label.text.count("TUT-01"), t1.count("TUT-01"))
	await unmount_fm()
