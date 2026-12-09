extends SceneTree
## FT05 V09 measurement driver (test-only, never loaded by the game; no product file is changed).
## Fixtures: the explicit all-tech, paid-land data fixtures of run-20261016T060545Z-profile, rebuilt
## with the same order and values (world hash asserted); "afford" = d with 1000 C, "dusk" = d with
## t = 720 (operating hour 18, sun 0 until the tick that starts at t = 1440, so the first future sale
## is at forecast tick 720, the latest a sun-driven sale can be); neither is a profile fixture.
## Product: HEAD OperatingStep / Session / FormalMain. Reference: the no-cache/no-prune
## tests/formal/ft05_ref_noprune_step.gd (V05).
## --mode=matrix --fixture=F [--cold=K] [--hot=M] [--miss=J]
##   cold  K samples; each a NEW OperatingStep (empty forecast cache) stepping a fresh deep copy of the
##         fixed pre-tick input (core Tick + automatic + assess + aid), as Session does per tick.
##   hot   one warm-up step on a NEW engine (kind "warm"), then M fresh copies of the same input on that
##         engine: an exact cached entry when the warm-up stored a positive suffix, else a plain repeat.
##   miss  on the warmed engine, J inputs with one causal key field changed (rp / coins / research-field
##         heat), so the entry key misses; each against its own reference step.
##   Every sample: report (except recovery_reason) and world equal to the reference step on the same
##   input; reason equal, or the documented can_afford early exit (V05).
##   --job (FT05-IR-02 S1, the path Session now runs): each sample is the same tick as a job, begin()
##         then advance(now + Session.budget_us) back to back until done, every call timed; q is then
##         candidate_ticks / 6 (a probe is 6 ticks) and the probe / forecast wrappers are not used.
## --mode=pump --fixture=F --gap=S [--frames=K] [--ui] [--cap=S] [--fps=N] [--real [--online=S]]
##   RECOVERING pump: the fixture committed to a fresh verification dir, clocks pinned at anchor + S s;
##   Session.start (C0 + first slice), then Session.frame() per call (or, with --ui, FormalMain driven
##   by the engine main loop) until ONLINE, K frames or the cap. Per frame: call time, ticks, commits,
##   counters; checked against a model chain of the same product OperatingStep.
##   --fps   Engine.max_fps for the --ui main loop (0 = unlimited, the default).
##   --real  no pinned clocks: the Session's own wall / monotonic clocks, the fixture anchored S s
##           before now. Every catch-up job (C0) met and every last_report are kept; the pump goes on
##           past ONLINE for --online s (needs --ui), or from the start when S = 0. Checked: sampled
##           slice boundaries (no job in flight, at most one per 2 s) and the final published world
##           against the model chain, each last_report's ticks against its credit.
## Every wall-clock number sits under a "timing" key (or in the *_us arrays of pump rows).
const Catalog = preload("res://src/formal/content/catalog.gd")
const Econ = preload("res://src/formal/model/econ.gd")
const World = preload("res://src/formal/model/world.gd")
const Tick = preload("res://src/formal/model/tick.gd")
const Step = preload("res://src/formal/model/operating_step.gd")
const ProgressV09 = preload("res://src/formal/model/progress.gd")
const Ref = preload("res://tests/formal/ft05_ref_noprune_step.gd")
const Codec = preload("res://src/formal/save/codec.gd")
const Store = preload("res://src/formal/save/world_store.gd")
const Session = preload("res://src/formal/session/session.gd")
const Dec = preload("res://src/formal/model/dec.gd")

## world_hash in run-20261016T060545Z-profile <scenario>/result.json.
const HASH := {"dense": "0b895b5945244b981e9599cf56cce31203b2939777c3c312800ce2b64e5c1cc1",
	"solar": "615d5aadf9164e8b47262f4df24eefbc5b17f43025dc984f93069027d3510131",
	"a": "741939a84cbb20a9764fa08faad1fc4d6238d92e5be120fe73dd38177073bf42",
	"bmid": "980594453151d31a98c58659b5fbb21ac7365e4a2de6e6b1c35c52419bddb185",
	"blate": "85001a1af7b58005707c40f1079b01ae105c1f79742ea4373b5887c84684787f",
	"c": "eec3a2a4e7d3d46f3559df35fd64a29cdcc66b27192b43e2825a147dd884e449",
	"d": "48a9520b158c57f0034aee82e2c61e14b669b6252d83f5eb409540b7e780161f",
	"replica": "77fc9e12dae1119e89703edf2e72793bc49682d98c38a015a411fd2a9c50741a"}
const SCENARIO := {"dense": "regular", "solar": "regular-solar", "afford": "d", "dusk": "d"}
## Expected per-step decisions/counters already recorded by earlier runs (R-V1 / blayer trace) or
## implied by the early exits: [reason, candidate_ticks, forecast_ticks of a cold step].
const EXPECT := {"dense": ["selling", 0, 0], "solar": ["no_normal_sale_candidate", 0, 0],
	"afford": ["can_afford", 0, 0], "c": ["normal_expiry_no_funds", 1914, 1440],
	"d": ["waiting_for_existing_capacity", 1926, 360]}
## First pump ticks of block-c / block-d = R-V1 TRACE: [t_after, reason, first_aid, aid_device, candidate_ticks].
const TRACE := {"c": [[1081, "normal_expiry_no_funds", 1, 522, 1914]],
	"d": [[1081, "waiting_for_existing_capacity", 0, 0, 1926], [1082, "waiting_for_existing_capacity", 0, 0, 1926]]}
## FT02 candidates (not locked): 4 ms per tick, 15 ms / 33 ms per frame. Counted, never a failure.
const CANDIDATE_US := [4000, 15000, 33000]

## The product OperatingStep unchanged; only repair_probe / future_sale are wrapped with timers.
class V09Step extends "res://src/formal/model/operating_step.gd":
	var probe_us := 0
	var probes := 0
	var first_eligible := 0
	var future_us := 0
	var future_calls := 0
	var future_result = null

	func reset_sample() -> void:
		probe_us = 0
		probes = 0
		first_eligible = 0
		future_us = 0
		future_calls = 0
		future_result = null

	func repair_probe(cat, eco, w: Dictionary, id: int) -> Dictionary:
		var b := Time.get_ticks_usec()
		var r: Dictionary = super.repair_probe(cat, eco, w, id)
		probe_us += Time.get_ticks_usec() - b
		probes += 1
		if first_eligible == 0 and r.get("eligible", false):
			first_eligible = probes
		return r

	func future_sale(cat, eco, w: Dictionary) -> Dictionary:
		var b := Time.get_ticks_usec()
		var r: Dictionary = super.future_sale(cat, eco, w)
		future_us += Time.get_ticks_usec() - b
		future_calls += 1
		future_result = r.get("sale", null)
		return r

## The product main scene unchanged; _process only wrapped with a timer, a per-call observer
## (after) and a halt flag that stops pumping once the measured frames are taken.
class TimedMain extends "res://src/formal/formal_main.gd":
	var process_us: Array = []
	var after: Callable
	var halt := false

	func _process(dt: float) -> void:
		if halt: return
		var b := Time.get_ticks_usec()
		super._process(dt)
		var us := Time.get_ticks_usec() - b
		process_us.append(us)
		if after.is_valid(): after.call(us)

var cat
var eco
var scratch := ""
var out := ""
var mode := ""
var fixture := ""
var n_cold := 0
var n_hot := 0
var n_miss := 0
var gap_s := 0
var max_frames := 0
var cap_s := 900
var ui := false
var job := false
var real := false
var online_s := 0
var fps := 0
var budget := 0
var results: Array = []
var record := {}
var wall := 0
var mono := 1000000
var first_sample := true

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--scratch="): scratch = a.substr(10)
		elif a.begins_with("--out="): out = a.substr(6)
		elif a.begins_with("--mode="): mode = a.substr(7)
		elif a.begins_with("--fixture="): fixture = a.substr(10)
		elif a.begins_with("--cold="): n_cold = int(a.substr(7))
		elif a.begins_with("--hot="): n_hot = int(a.substr(6))
		elif a.begins_with("--miss="): n_miss = int(a.substr(7))
		elif a.begins_with("--gap="): gap_s = int(a.substr(6))
		elif a.begins_with("--frames="): max_frames = int(a.substr(9))
		elif a.begins_with("--cap="): cap_s = int(a.substr(6))
		elif a == "--ui": ui = true
		elif a == "--job": job = true
		elif a == "--real": real = true
		elif a.begins_with("--online="): online_s = int(a.substr(9))
		elif a.begins_with("--fps="): fps = int(a.substr(6))
	call_deferred("run")

func ok(label: String, pass_: bool, detail = "") -> void:
	results.append({"name": label, "ok": pass_, "detail": "" if pass_ else str(detail)})
	if not pass_: print("FAIL ", label, " :: ", detail)

func save_out() -> void:
	record["checks"] = results.size()
	record["failures"] = results.filter(func(r): return not r["ok"]).size()
	record["results"] = results
	var f := FileAccess.open(out, FileAccess.WRITE)
	f.store_string(JSON.stringify(record, "  "))
	f.close()

func sha(w: Dictionary) -> String: return Codec.payload_text(w).sha256_text()

## User-approved 2026-10-27: remove current progress values, then restore the fixed legacy empty
## containers used by the original profile. HASH remains the original raw-world anchor, not rebaselined.
static func profile_hash(w: Dictionary) -> String:
	var c: Dictionary = w.duplicate(true)
	c["achievements"] = {}
	c["tutorial"] = {}
	for f in c["fields"]:
		f["ach"] = {"a03_pending":false,"a04_streak":0,"a05_streak":0}
	return Codec.payload_text(c).sha256_text()

static func default_progress(cat_, w: Dictionary) -> bool:
	var parts := ProgressV09.default_world_parts(cat_, w["round_index"])
	if ProgressV09.classify(cat_, w) != "v1" or not World.validate(cat_, w).is_empty(): return false
	if w["achievements"] != parts["achievements"] or w["tutorial"] != parts["tutorial"]: return false
	for f in w["fields"]:
		if f["ach"] != parts["ach"]: return false
	return true

## Gameplay state only (no seq / anchor / job), comparable between a model chain and a Session world.
func game(w: Dictionary) -> String:
	return JSON.stringify([w["t"], w["coins_uC"], w["rp_uRP"], w["researched"], w["devices"], w["fields"],
		w["first_aid_used"], w["bankrupt"]]).sha256_text()

func stats(a: Array) -> Dictionary:
	if a.is_empty(): return {"n": 0}
	var s := a.duplicate()
	s.sort()
	var over := []
	for lim in CANDIDATE_US:
		over.append(a.filter(func(x): return x > lim).size())
	return {"n": s.size(), "min": s[0], "p50": s[s.size() / 2], "p95": s[mini(s.size() - 1, int(s.size() * 0.95))],
		"max": s.back(), "mean": snappedf(a.reduce(func(x, y): return x + y, 0) / float(a.size()), 0.1),
		"over_4ms_15ms_33ms": over}

# ---- fixtures: run-20261016T060545Z-profile build(), same order and values ----
func add(w: Dictionary, used: Dictionary, fid: String, kind: String, level: int, broken: bool, heat: int) -> int:
	var f: Dictionary = cat.fields[fid]
	for y in f["h"]:
		for x in f["w"]:
			var cells := World.placed_cells(cat, kind, x, y, 0)
			var fits := true
			for c in cells:
				if used.has(c) or World.land(cat, w, fid, c.x, c.y)["state"] != "buildable":
					fits = false
					break
			if not fits: continue
			for c in cells: used[c] = true
			var id: int = w["next_device_id"]
			w["next_device_id"] += 1
			var d := World.new_device(cat, id, kind, fid, x, y, 0)
			d["level"] = level
			if broken:
				d["status"] = "normal_expired"
				d["life_ms"] = 0
				d["expired_t"] = 0
				d["heat_mH"] = heat
			w["devices"].append(d)
			return id
	return 0

func open_field(w: Dictionary, fi: int, prio: String) -> String:
	var fid: String = cat.field_order[fi]
	var fr := World.field_rec(w, fid)
	fr["enabled"] = true
	fr["expansions_bought"] = cat.fields[fid]["expansions"].duplicate()
	fr["priority"] = prio
	return fid

func build(scenario: String) -> Dictionary:
	var w := World.new_world(cat, 1792100000000)
	w["researched"] = cat.node_order.duplicate()
	w["coins_uC"] = "0"
	w["t"] = 1080
	if scenario.begins_with("regular"):
		w["coins_uC"] = "1000000000"
		w["t"] = 360 if scenario == "regular" else 1080
		for fi in 6:
			var fid := open_field(w, fi, "sale")
			var used := {}
			for kind in ["N1", "N2", "N3", "N4", "U1"]: add(w, used, fid, kind, 2, false, 0)
			if scenario == "regular":
				for i in 4: add(w, used, fid, "G1", 0, false, 0)
				for i in 4: add(w, used, fid, "C1", 0, false, 0)
			else:
				add(w, used, fid, "G2", 0, false, 0)
			while add(w, used, fid, "U1", 2, false, 0) != 0: pass
		return w
	var sale_fi := -1
	match scenario:
		"bmid": sale_fi = 2
		"blate", "c", "d": sale_fi = 5
	for fi in 6:
		var sale := fi == sale_fi
		var fid := open_field(w, fi, "sale" if sale else "research")
		var used := {}
		for kind in ["N1", "N2", "N3", "N4", "U1"]: add(w, used, fid, kind, 2, false, 0)
		for i in 8: add(w, used, fid, "R1", 2, false, 0)
		if fi == 0 and scenario == "replica":
			add(w, used, fid, "G6", 0, true, 0)
			add(w, used, fid, "G2", 0, false, 0)
		if fi == 0 and scenario in ["a", "c"]:
			add(w, used, fid, "G2", 0, false, 0)
		if sale and scenario == "d":
			add(w, used, fid, "G2", 0, false, 0)
		while add(w, used, fid, "G1", 0, true, 0 if sale else 100000) != 0: pass
		while add(w, used, fid, "U1", 2, false, 0) != 0: pass
	return w

func make_fixture() -> Dictionary:
	var w := build(SCENARIO.get(fixture, fixture))
	if fixture == "afford":
		w["coins_uC"] = "1000000000"
	if fixture == "dusk":
		w["t"] = 720
	return w

func fixture_info(w: Dictionary) -> Dictionary:
	var fields: Array = []
	var expired := 0
	for fr in w["fields"]:
		if not fr["enabled"]: continue
		var counts := {}
		for d in w["devices"]:
			if d["field"] != fr["id"]: continue
			counts[d["kind"]] = counts.get(d["kind"], 0) + 1
			if d["status"] == "normal_expired": expired += 1
		fields.append({"id": fr["id"], "priority": fr["priority"], "kinds": counts})
	# The entry key is built on the post-tick candidate (core Tick + automatic), as in step().
	var post: Dictionary = w.duplicate(true)
	Tick.step(cat, eco, post)
	Step.automatic(cat, post)
	var key_text := JSON.stringify([post["t"], post["coins_uC"], post["rp_uRP"], post["researched"], post["fields"],
		post["devices"], post["first_aid_used"]])
	var key_us: Array = []
	for i in 5:
		var b := Time.get_ticks_usec()
		Step.forecast_key(post)
		key_us.append(Time.get_ticks_usec() - b)
	return {"fixture": fixture, "profile_scenario": SCENARIO.get(fixture, fixture), "world_hash": sha(w), "profile_hash": profile_hash(w),
		"devices_N": w["devices"].size(), "enabled_fields_F": fields.size(), "normal_expired": expired, "t": w["t"],
		"coins_uC": w["coins_uC"], "fields": fields, "validation_errors": World.validate(cat, w),
		"key_input_bytes": key_text.to_utf8_buffer().size(), "envelope_bytes": Codec.envelope_bytes(w).size(),
		"timing": {"forecast_key_us": key_us}}

# ---- matrix ----
func ref_step(w: Dictionary) -> Dictionary:
	var rf = Ref.new()
	var c: Dictionary = w.duplicate(true)
	var b := Time.get_ticks_usec()
	var r: Dictionary = rf.step(cat, eco, c)
	var us := Time.get_ticks_usec() - b
	var fe := 0
	for k in rf.last_probes.size():
		if rf.last_probes[k]["eligible"]:
			fe = k + 1
			break
	return {"report": r, "sha": sha(c), "reason": r.get("recovery_reason", ""), "ok": r["ok"],
		"first_aid": r.get("first_aid", 0), "aid_device": r.get("aid_device", 0), "candidates_probed": rf.last_probes.size(),
		"first_eligible": fe, "first_sale_tick": rf.last_first_sale, "candidate_ticks": rf.candidate_ticks,
		"forecast_ticks": rf.forecast_ticks, "timing": {"us": us}}

func public_ref(rr: Dictionary) -> Dictionary:
	var x := rr.duplicate()
	x.erase("report")
	return x

func sample(eng, input: Dictionary, kind: String, i: int, rr: Dictionary) -> Dictionary:
	eng.reset_sample()
	var n0 := [eng.candidate_ticks, eng.forecast_ticks, eng.cache_hits]
	var e0: int = eng.forecast_cache.size()
	var b := Time.get_ticks_usec()
	var c: Dictionary = input.duplicate(true)
	var dup_us := Time.get_ticks_usec() - b
	b = Time.get_ticks_usec()
	var r: Dictionary = eng.step(cat, eco, c)
	var step_us := Time.get_ticks_usec() - b
	var ct: int = eng.candidate_ticks - n0[0]
	var ft: int = eng.forecast_ticks - n0[1]
	var hits: int = eng.cache_hits - n0[2]
	var x: Dictionary = r.duplicate(true)
	var y: Dictionary = rr["report"].duplicate(true)
	x.erase("recovery_reason")
	y.erase("recovery_reason")
	var reason: String = r.get("recovery_reason", "")
	var early: bool = reason == "can_afford" and ct == 0 and rr["reason"] == "repair_cannot_restore_safe_sale"
	var row := {"kind": kind, "i": i, "process_first": first_sample, "ok": r["ok"], "t_after": c["t"], "reason": reason,
		"ref_reason": rr["reason"], "first_aid": r.get("first_aid", 0), "aid_device": r.get("aid_device", 0),
		"bankrupt": r.get("bankrupt", 0), "income_uC": r.get("income_uC", 0), "auto_repairs": r.get("auto_repairs", []).size(),
		"q": eng.probes, "first_eligible": eng.first_eligible, "candidate_ticks": ct, "forecast_ticks": ft,
		"cache_hits": hits, "future_calls": eng.future_calls, "future_sale": eng.future_result,
		"source_pruned": eng.future_calls == 1 and ft == 0 and hits == 0,
		"cache_entries_before": e0, "cache_entries_after": eng.forecast_cache.size(),
		"world_equal_ref": sha(c) == rr["sha"], "report_equal_ref_except_reason": x == y,
		"reason_equal_ref_or_documented_early_exit": reason == rr["reason"] or early,
		"timing": {"dup_us": dup_us, "step_us": step_us, "probe_us": eng.probe_us, "future_us": eng.future_us,
			"rest_us": step_us - eng.probe_us - eng.future_us}}
	first_sample = false
	print("SAMPLE ", kind, " ", i, " step_us=", step_us, " q=", eng.probes, " ft=", ft, " hits=", hits, " reason=", reason)
	return row

## --job: the same input and checks as sample(), run as Session runs a tick since S1.
func sample_job(eng, input: Dictionary, kind: String, i: int, rr: Dictionary) -> Dictionary:
	var n0 := [eng.candidate_ticks, eng.forecast_ticks, eng.cache_hits]
	var e0: int = eng.forecast_cache.size()
	var p0 := [eng.probe_candidates,eng.baseline_ticks,eng.fast_probes,eng.fallback_probes,eng.classes,eng.class_hits]
	var b := Time.get_ticks_usec()
	var c: Dictionary = input.duplicate(true)
	var dup_us := Time.get_ticks_usec() - b
	var calls: Array = []
	var r: Dictionary = {}
	eng.begin(cat, eco, c)
	while r.is_empty():
		b = Time.get_ticks_usec()
		r = eng.advance(b + budget)
		calls.append(Time.get_ticks_usec() - b)
	var job_us: int = calls.reduce(func(x, y): return x + y, 0)
	var ct: int = eng.candidate_ticks - n0[0]
	var ft: int = eng.forecast_ticks - n0[1]
	var hits: int = eng.cache_hits - n0[2]
	var x: Dictionary = r.duplicate(true)
	var y: Dictionary = rr["report"].duplicate(true)
	x.erase("recovery_reason")
	y.erase("recovery_reason")
	var reason: String = r.get("recovery_reason", "")
	var early: bool = reason == "can_afford" and ct == 0 and rr["reason"] == "repair_cannot_restore_safe_sale"
	var top := 0
	for k in calls.size():
		if calls[k] > calls[top]: top = k
	var row := {"kind": kind, "i": i, "process_first": first_sample, "ok": r["ok"], "t_after": c["t"], "reason": reason,
		"ref_reason": rr["reason"], "first_aid": r.get("first_aid", 0), "aid_device": r.get("aid_device", 0),
		"bankrupt": r.get("bankrupt", 0), "income_uC": r.get("income_uC", 0), "auto_repairs": r.get("auto_repairs", []).size(),
		"q": eng.probe_candidates-p0[0] if eng.use_probe_fast else ct / 6, "s2": {"baseline_ticks":eng.baseline_ticks-p0[1],"tail_ticks":eng.fast_probes-p0[2],"fallback_probes":eng.fallback_probes-p0[3],"classes":eng.classes-p0[4],"class_hits":eng.class_hits-p0[5]}, "first_eligible": -1, "candidate_ticks": ct, "forecast_ticks": ft,
		"cache_hits": hits, "future_calls": -1, "future_sale": null, "source_pruned": null,
		"cache_entries_before": e0, "cache_entries_after": eng.forecast_cache.size(),
		"world_equal_ref": sha(c) == rr["sha"], "report_equal_ref_except_reason": x == y,
		"reason_equal_ref_or_documented_early_exit": reason == rr["reason"] or early, "advance_calls": calls.size(),
		"timing": {"dup_us": dup_us, "step_us": job_us, "advance_us": calls, "advance_first_us": calls[0],
			"advance_max_us": calls[top], "advance_max_at": top, "advance_stats": stats(calls)}}
	first_sample = false
	print("SAMPLE job ", kind, " ", i, " job_us=", job_us, " calls=", calls.size(), " max_us=", calls[top], " ct=", ct, " ft=", ft,
		" hits=", hits, " reason=", reason)
	return row

func take(eng, input: Dictionary, kind: String, i: int, rr: Dictionary) -> Dictionary:
	return sample_job(eng, input, kind, i, rr) if job else sample(eng, input, kind, i, rr)

## One causal key field changed on the pre-tick input; the post-tick entry key then differs.
func mutate(w0: Dictionary, i: int) -> Dictionary:
	var x: Dictionary = w0.duplicate(true)
	match i % 3:
		0: x["rp_uRP"] = Dec.fmt(int(Dec.parse(x["rp_uRP"])["v"]) + i + 1)
		1: x["coins_uC"] = Dec.fmt(int(Dec.parse(x["coins_uC"])["v"]) + i + 1)
		2:
			for d in x["devices"]:
				if d["kind"] == "G1" and d["field"] == cat.field_order[0] and int(d["heat_mH"]) == 100000:
					d["heat_mH"] = 100000 - (i + 1)
					break
	return x

func counters(row: Dictionary) -> Array:
	return [row["reason"], row["q"], row["first_eligible"], row["candidate_ticks"], row["forecast_ticks"],
		row["cache_hits"], row["future_calls"], row["source_pruned"], row["first_aid"], row["aid_device"]]

func check_rows(tag: String, rows: Array) -> void:
	if rows.is_empty(): return
	var bad := rows.filter(func(r): return not (r["ok"] and r["world_equal_ref"] and r["report_equal_ref_except_reason"] \
		and r["reason_equal_ref_or_documented_early_exit"]))
	ok(tag + ": every sample ok, world and report (except reason) == no-cache/no-prune reference, reason == reference or documented early exit",
		bad.is_empty(), bad.slice(0, 2).map(func(r): return [r["i"], r["reason"], r["ref_reason"], r["world_equal_ref"], r["report_equal_ref_except_reason"]]))

func matrix(w0: Dictionary) -> void:
	var rr := ref_step(w0)
	record["reference"] = public_ref(rr)
	ok("reference step ok", rr["ok"], rr["reason"])
	if fixture == "dusk":
		ok("dusk reference: first future sale at forecast tick 720 after a 720-tick forecast",
			rr["first_sale_tick"] == 720 and rr["forecast_ticks"] == 720, public_ref(rr))
	save_out()
	var rows: Array = []
	record["rows"] = rows
	for i in n_cold:
		rows.append(take(V09Step.new(), w0, "cold", i, rr))
		save_out()
	var eng = null
	if n_hot > 0 or n_miss > 0:
		eng = V09Step.new()
		rows.append(take(eng, w0, "warm", 0, rr))
		save_out()
	for i in n_hot:
		rows.append(take(eng, w0, "hot", i, rr))
		save_out()
	var mrefs: Array = []
	record["miss_references"] = mrefs
	for i in n_miss:
		var x := mutate(w0, i)
		ok("miss %d: mutated input legal" % i, World.validate(cat, x).is_empty(), World.validate(cat, x))
		var rx := ref_step(x)
		mrefs.append(public_ref(rx))
		rows.append(take(eng, x, "miss", i, rx))
		save_out()
	var cold := rows.filter(func(r): return r["kind"] == "cold" or r["kind"] == "warm")
	var hot := rows.filter(func(r): return r["kind"] == "hot")
	var miss := rows.filter(func(r): return r["kind"] == "miss")
	check_rows("cold+warm", cold)
	check_rows("hot", hot)
	check_rows("miss", miss)
	if not cold.is_empty():
		var c0 := counters(cold[0])
		ok("cold+warm: identical decision and counters in every sample", cold.all(func(r): return counters(r) == c0),
			cold.map(func(r): return counters(r)).slice(0, 3))
		if EXPECT.has(fixture) and not job:
			var e: Array = EXPECT[fixture]
			ok("cold: reason / candidate_ticks / forecast_ticks == earlier record " + str(e),
				[cold[0]["reason"], cold[0]["candidate_ticks"], cold[0]["forecast_ticks"]] == e, counters(cold[0]))
	var positive: bool = not rows.is_empty() and rows.filter(func(r): return r["kind"] == "warm").any(func(r): return (r["future_sale"] == true or (job and r["reason"] == "waiting_for_existing_capacity")) and r["forecast_ticks"] > 0)
	record["hot_is_exact_cached_entry"] = positive
	if not hot.is_empty():
		var h0 := counters(hot[0])
		ok("hot: identical decision and counters in every sample", hot.all(func(r): return counters(r) == h0), hot.map(func(r): return counters(r)).slice(0, 3))
		if positive:
			ok("hot: every sample hits the entry cache once, 0 forecast ticks, same probes as cold",
				hot.all(func(r): return r["cache_hits"] == 1 and r["forecast_ticks"] == 0 and r["candidate_ticks"] == cold[0]["candidate_ticks"]),
				hot.map(func(r): return counters(r)).slice(0, 3))
		else:
			ok("hot: no positive suffix stored, so a plain repeat (0 hits, cache empty)",
				hot.all(func(r): return r["cache_hits"] == 0 and r["cache_entries_after"] == 0), hot.map(func(r): return counters(r)).slice(0, 3))
	if not miss.is_empty():
		# An early-exit fixture (selling / no candidate / can_afford) never reaches the forecast, so a
		# miss there can only be checked for 0 hits and 0 forecast ticks (v1 asked for ft > 0 everywhere).
		var cold_ft: int = cold[0]["forecast_ticks"] if not cold.is_empty() else 1
		if cold_ft > 0:
			ok("miss: every changed entry misses (0 hits) and runs the forecast", miss.all(func(r): return r["cache_hits"] == 0 and r["forecast_ticks"] > 0),
				miss.map(func(r): return counters(r)).slice(0, 3))
		else:
			ok("miss: cold never reaches the forecast here, so every miss has 0 hits and 0 forecast ticks",
				miss.all(func(r): return r["cache_hits"] == 0 and r["forecast_ticks"] == 0), miss.map(func(r): return counters(r)).slice(0, 3))
	var summ := {}
	for part in [["cold", cold.filter(func(r): return r["kind"] == "cold")], ["warm", rows.filter(func(r): return r["kind"] == "warm")],
			["hot", hot], ["miss", miss], ["process_first", rows.filter(func(r): return r["process_first"])]]:
		var sel: Array = part[1]
		if sel.is_empty(): continue
		var d := {}
		for k in (["step_us", "dup_us", "advance_max_us"] if job else ["step_us", "probe_us", "future_us", "rest_us", "dup_us"]):
			d[k] = stats(sel.map(func(r): return r["timing"][k]))
		summ[part[0]] = d
	record["summary_timing"] = summ

# ---- pump ----
func seed_dir(w: Dictionary, name_: String) -> String:
	var dir := scratch.path_join(name_)
	DirAccess.make_dir_recursive_absolute(dir)
	var st = Store.new(cat, dir)
	st.open()
	ok(name_ + ": fixture committed to a fresh verification dir", st.commit(w)["ok"])
	st.close()
	return dir

func pin(s) -> void:
	s.wall_clock = func(): return wall
	s.mono_clock = func(): return mono

func listing(dir: String) -> Array:
	var names: Array = []
	for f in DirAccess.get_files_at(dir): names.append(f)
	names.sort()
	return names

func snap(s) -> Dictionary:
	var pr: Dictionary = s.progress()
	var bt: int = int(s._batch["t"]) if not s._batch.is_empty() else int(s.world["t"])
	var bs: Dictionary = s._batch_step
	var tj: Dictionary = s.tick_job()
	return {"state": s.state, "t": s.world["t"], "batch_t": bt, "seq": s.last_saved_seq, "done": pr["done"],
		"running": pr["running"], "total": pr["total"], "ct": s.operating.candidate_ticks, "ft": s.operating.forecast_ticks,
		"h": s.operating.cache_hits, "reason": bs.get("recovery_reason", ""), "first_aid": bs.get("first_aid", 0),
		"aid_device": bs.get("aid_device", 0), "job": not tj.is_empty(),
		"jp": [] if tj.is_empty() else [tj["phase"], tj["probe"], tj["probe_tick"], tj["forecast_tick"],tj.get("work",0)]}

## [i, call_us, ticks, committed, state, candidate_ticks, forecast_ticks, cache_hits, reason, batch_t, job, job_pos]
## (job: a tick job still in flight after the frame, batch_t then already counts that tick (S1);
## job_pos: its [phase, probe, probe_tick, forecast_tick])
func frame_row(i: int, a: Dictionary, b: Dictionary, us: int) -> Array:
	return [i, us, b["batch_t"] - a["batch_t"], b["seq"] != a["seq"], b["state"], b["ct"] - a["ct"], b["ft"] - a["ft"],
		b["h"] - a["h"], b["reason"], b["batch_t"], b["job"], b["jp"]]

## Gameplay world at a slice boundary; "" while a tick job is in flight (that boundary is not compared).
func boundary_game(s, p: Dictionary) -> String:
	return "" if p["job"] else game(s._batch if not s._batch.is_empty() else s.world)

## Per tick of the same product OperatingStep from w0 (one engine, like Session):
## [t, reason, first_aid, aid_device, candidate_ticks, forecast_ticks, cache_hits, game]
## FT-06 (FT-04/05 reference migration): each ok step also gets its one progress call with that step's
## report and the world as it was before the step, as the Session does, so game() (fields incl. ach) compares.
func model_chain(w0: Dictionary, n: int, per_tick_game: bool) -> Dictionary:
	var eng = Step.new()
	var w: Dictionary = w0.duplicate(true)
	var trace: Array = []
	var b0 := Time.get_ticks_usec()
	for i in n:
		var n0 := [eng.candidate_ticks, eng.forecast_ticks, eng.cache_hits]
		var before: Dictionary = w.duplicate(true)
		var r: Dictionary = eng.step(cat, eco, w)
		if r["ok"] and (before["t"] + 1 != w["t"] or not ProgressV09.advance_candidate(cat, before, w, {"kind": "tick", "report": r})["ok"]):
			ok("model chain: pre-step before and progress at t=%d" % w["t"], false, [before["t"], w["t"]])
			break
		w["wall_consumed_ms"] = int(w["wall_consumed_ms"]) + 1000
		trace.append([w["t"], r.get("recovery_reason", ""), r.get("first_aid", 0), r.get("aid_device", 0),
			eng.candidate_ticks - n0[0], eng.forecast_ticks - n0[1], eng.cache_hits - n0[2], game(w) if per_tick_game else ""])
		if not r["ok"]: break
	return {"trace": trace, "game": game(w), "t": w["t"], "us": Time.get_ticks_usec() - b0}

func pump_session(w0: Dictionary, dir: String) -> Dictionary:
	var s = Session.new()
	pin(s)
	var b := Time.get_ticks_usec()
	s.start(PackedStringArray(["--verification-dir=" + dir]))
	var start_us := Time.get_ticks_usec() - b
	var p0 := snap(s)
	var rows: Array = []
	var games: Array = [boundary_game(s, p0)]
	var deadline := Time.get_ticks_usec() + cap_s * 1000000
	var prev := p0
	var i := 0
	while s.state == "recovering" and (max_frames == 0 or i < max_frames) and Time.get_ticks_usec() < deadline:
		b = Time.get_ticks_usec()
		s.frame()
		var us := Time.get_ticks_usec() - b
		var p := snap(s)
		rows.append(frame_row(i, prev, p, us))
		if gap_s <= 120: games.append(boundary_game(s, p))
		prev = p
		i += 1
		if i % 500 == 0 or us > 1000000:
			record["frames"] = rows
			save_out()
	return {"s": s, "start": p0, "start_us": start_us, "rows": rows, "games": games}

func pump_ui(w0: Dictionary, dir: String) -> Dictionary:
	var sv := SubViewport.new()
	sv.size = Vector2i(1280, 720)
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(sv)
	var m = TimedMain.new()
	m.autostart = false
	sv.add_child(m)
	m.session_hook = pin
	var b := Time.get_ticks_usec()
	m.boot(PackedStringArray(["--verification-dir=" + dir, "--ui-scale=100", "--theme=day"]))
	var start_us := Time.get_ticks_usec() - b
	var s = m.session
	var p0 := snap(s)
	# Rows are taken right after each FormalMain._process (engine main loop), not at process_frame,
	# which is emitted before the node pass of the same iteration.
	var st := {"prev": p0, "rows": [], "games": [boundary_game(s, p0)]}
	m.after = func(us: int) -> void:
		var p := snap(s)
		st["rows"].append(frame_row(st["rows"].size(), st["prev"], p, us))
		if gap_s <= 120: st["games"].append(boundary_game(s, p))
		st["prev"] = p
	var intervals: Array = []
	var deadline := Time.get_ticks_usec() + cap_s * 1000000
	var last := Time.get_ticks_usec()
	var n_proc0: int = m.process_us.size()
	# The gap between two process_frame emissions is one whole main-loop iteration (FormalMain._process
	# and the viewport draw included) = the pump interval seen by the player.
	while s.state == "recovering" and (max_frames == 0 or st["rows"].size() < max_frames) and Time.get_ticks_usec() < deadline:
		await process_frame
		var now := Time.get_ticks_usec()
		intervals.append(now - last)
		last = now
		if intervals.size() % 500 == 0 or intervals.back() > 1000000:
			record["frames"] = st["rows"]
			save_out()
	m.halt = true
	var proc: Array = m.process_us.slice(n_proc0)
	record["ui_view"] = {"window": [1280, 720], "ui_scale": 100, "theme": "day", "display_server": DisplayServer.get_name(),
		"video_adapter": RenderingServer.get_video_adapter_name(), "max_fps": Engine.max_fps,
		"low_processor_mode": OS.low_processor_usage_mode, "headless_note": "headless engine: the viewport draw is the dummy renderer"}
	return {"s": s, "m": m, "sv": sv, "start": p0, "start_us": start_us, "rows": st["rows"], "games": st["games"],
		"intervals_us": intervals, "process_us": proc}

func pump(w0: Dictionary) -> void:
	var dir := seed_dir(w0, "pump")
	wall = int(w0["wall_consumed_ms"]) + gap_s * 1000
	mono = 1000000
	var t0: int = w0["t"]
	var res: Dictionary
	if ui:
		res = await pump_ui(w0, dir)
	else:
		res = pump_session(w0, dir)
	var s = res["s"]
	var rows: Array = res["rows"]
	record["start"] = res["start"]
	record["frames"] = rows
	record["frame_columns"] = ["i", "0 (wall clock moved to timing.call_us / timing.process_us)", "ticks", "committed", "state",
		"candidate_ticks", "forecast_ticks", "cache_hits", "last reason", "batch_t", "tick job in flight",
		"tick job [phase, probe, probe_tick, forecast_tick]"]
	var tm := {"start_or_boot_us": res["start_us"]}
	if ui:
		tm["intervals_us"] = res["intervals_us"]
		tm["process_us"] = res["process_us"]
		tm["interval_stats"] = stats(res["intervals_us"])
		tm["process_stats"] = stats(res["process_us"])
		tm["process_stats_no_commit"] = stats(rows.filter(func(r): return not r[3]).map(func(r): return r[1]))
		tm["process_stats_commit"] = stats(rows.filter(func(r): return r[3]).map(func(r): return r[1]))
		for r in rows: r[1] = 0
	else:
		tm["call_us"] = rows.map(func(r): return r[1])
		tm["call_stats"] = stats(tm["call_us"])
		tm["call_stats_no_commit"] = stats(rows.filter(func(r): return not r[3]).map(func(r): return r[1]))
		tm["call_stats_commit"] = stats(rows.filter(func(r): return r[3]).map(func(r): return r[1]))
		for r in rows: r[1] = 0
	record["timing"] = tm
	var ticks_done: int = int(prev_batch_t(s)) - t0
	var complete: bool = s.state == "ready"
	record["outcome"] = {"state": s.state, "complete": complete, "frames": rows.size(), "ticks_done": ticks_done,
		"start_ticks": int(res["start"]["batch_t"]) - t0, "seq": s.last_saved_seq, "credit_ticks": gap_s}
	ok("start: C0 committed (seq 2) and a slice ran at least one tick", int(res["start"]["seq"]) == 2 and int(res["start"]["batch_t"]) > t0,
		[res["start"]["seq"], res["start"]["batch_t"]])
	# S1: a frame begins a tick (batch_t moves), finishes the in-flight tick job, or moves it on.
	var stuck: Array = []
	var pos: Array = res["start"]["jp"]
	for r in rows:
		var finished: bool = not pos.is_empty() and not r[10]
		var moved: bool = r[10] and r[11] != pos
		if r[2] < 1 and not finished and not moved:
			stuck.append(r)
		pos = r[11]
	ok("every pumped frame advanced: a tick begun, the in-flight tick job finished, or moved on", stuck.is_empty(), stuck.slice(0, 3))
	record["outcome"]["frames_without_new_tick"] = rows.filter(func(r): return r[2] < 1).size()
	save_out()
	if complete:
		var lr = s.world["last_report"]
		ok("complete: ONLINE, last_report ticks == credit", lr != null and int(lr["ticks"]) == gap_s and s.world["catchup"] == null,
			[lr, s.world["catchup"]])
		var batches := int(ceil(gap_s / float(Session.BATCH)))
		ok("complete: one C0 + one commit per batch (%d)" % batches, s.last_saved_seq == 2 + batches, s.last_saved_seq)
		var mc := model_chain(w0, gap_s, false)
		record["model_chain"] = {"t": mc["t"], "game": mc["game"], "timing": {"us": mc["us"]}}
		ok("complete: published world == model chain of the same OperatingStep (gameplay state)", game(s.world) == mc["game"] and s.world["t"] == mc["t"],
			[s.world["t"], mc["t"]])
	else:
		var games: Array = res["games"]
		var mc := model_chain(w0, ticks_done, true)
		record["model_chain"] = {"trace": mc["trace"], "timing": {"us": mc["us"]}}
		# Slice boundaries (start slice, then each frame). A slice runs whole ticks until the deadline
		# (at least one), so one boundary may follow several ticks; with S1 a tick job may also still be
		# in flight there (batch_t already counts it). Each boundary with no job in flight is compared
		# with the model chain after tick batch_t: t, last tick's reason, cumulative candidate_ticks and
		# the gameplay world.
		var bounds: Array = [[res["start"]["batch_t"], res["start"]["reason"], res["start"]["ct"], res["start"]["job"]]]
		var cum: int = res["start"]["ct"]
		for r in rows:
			cum += int(r[5])
			bounds.append([r[9], r[8], cum, r[10]])
		record["pump_trace"] = bounds
		record["pump_trace_columns"] = ["batch_t", "last reason", "cumulative candidate_ticks", "tick job in flight"]
		var cums: Array = []
		var acc := 0
		for x in mc["trace"]:
			acc += int(x[4])
			cums.append(acc)
		var with_games: bool = games.size() == bounds.size()
		var got: Array = []
		var want: Array = []
		var g_got: Array = []
		var g_want: Array = []
		for k in bounds.size():
			var bd: Array = bounds[k]
			if bd[3]:
				continue
			var i: int = int(bd[0]) - t0 - 1
			var inside: bool = i >= 0 and i < mc["trace"].size()
			got.append([bd[0], bd[1]])
			want.append([mc["trace"][i][0], mc["trace"][i][1]] if inside else [])
			if with_games:
				g_got.append(games[k])
				g_want.append(mc["trace"][i][7] if inside else "")
		record["outcome"]["slice_ticks"] = [int(res["start"]["batch_t"]) - t0] + rows.map(func(r): return r[2])
		record["outcome"]["boundaries_compared"] = got.size()
		record["outcome"]["boundaries_in_flight"] = bounds.size() - got.size()
		ok("incomplete pump: at least one slice boundary with no tick job in flight", got.size() > 0, [bounds.size(), got.size()])
		ok("incomplete pump: per slice boundary (no job in flight) t / last reason / cumulative candidate_ticks == model chain",
			got == want, [got, want])
		if with_games:
			ok("incomplete pump: per slice boundary (no job in flight) gameplay world == model chain", g_got == g_want,
				[g_got.size(), g_want.size(), range(g_got.size()).filter(func(n): return g_got[n] != g_want[n]).slice(0, 3)])
		if TRACE.has(fixture):
			var tr: Array = TRACE[fixture]
			var first: Array = mc["trace"].slice(0, tr.size()).map(func(x): return [x[0], x[1], x[2], x[3], x[4]])
			ok("first ticks == R-V1 / blayer reference trace", first == tr, [first, tr])
		var before := listing(s.root)
		var seq_before: int = s.last_saved_seq
		if ui:
			pass
		else:
			s.shutdown()
			ok("shutdown while RECOVERING commits nothing", listing(s.root) == before and s.last_saved_seq == seq_before, [before, listing(s.root)])
	if ui:
		var sv: SubViewport = res["sv"]
		var before := listing(s.root)
		root.remove_child(sv)  # FormalMain._exit_tree -> Session.shutdown
		sv.free()
		await process_frame
		ok("ui: exit (FormalMain._exit_tree) adds no generation in this state", listing(s.root) == before, [before])
	elif complete:
		var before := listing(s.root)
		s.shutdown()
		ok("shutdown at the checkpoint commits nothing", listing(s.root) == before, [before])

## Actual wall/mono clocks, including any subsequent C0 jobs. No fixtures/commands inserted in flight.
func pump_real(w0: Dictionary) -> void:
	if not ui:
		ok("real pump requires --ui (actual main-loop clocks)", false)
		return
	w0["wall_consumed_ms"] = int(Time.get_unix_time_from_system()*1000)-gap_s*1000
	record["real_input_hash"] = sha(w0)
	var dir := seed_dir(w0,"real-pump")
	var sv := SubViewport.new()
	sv.size = Vector2i(1280,720)
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(sv)
	var m = TimedMain.new()
	m.autostart = false
	sv.add_child(m)
	var start := Time.get_ticks_usec()
	m.boot(PackedStringArray(["--verification-dir="+dir,"--ui-scale=100","--theme=day"]))
	var boot_us := Time.get_ticks_usec()-start
	var s = m.session
	var st := {"prev":snap(s),"rows":[],"boundaries":[],"jobs":{},"reports":{},"transitions":[],
		"sample_at":0,"online_at":0,"first_online_at":0}
	var observe := func(us: int) -> void:
		var now := Time.get_ticks_usec()
		var p := snap(s)
		st["rows"].append(frame_row(st["rows"].size(),st["prev"],p,us))
		if p["state"] != st["prev"]["state"]:
			st["transitions"].append({"elapsed_us":now-start,"from":st["prev"]["state"],"to":p["state"],"t":p["t"]})
		st["prev"] = p
		var cj = s.world.get("catchup")
		if cj != null: st["jobs"][str(cj["job"])] = cj.duplicate(true)
		var lr = s.world.get("last_report")
		if lr != null: st["reports"][str(lr["job"])] = lr.duplicate(true)
		if p["state"] == "ready":
			if st["online_at"] == 0: st["online_at"] = now
			if st["first_online_at"] == 0: st["first_online_at"] = now
		else: st["online_at"] = 0
		if not p["job"] and now >= st["sample_at"]:
			var bw: Dictionary = s._batch if not s._batch.is_empty() else s.world
			st["boundaries"].append({"t":bw["t"],"game":game(bw),"elapsed_us":now-start})
			st["sample_at"] = now+2000000
	m.after = observe
	observe.call(0)
	var intervals: Array = []
	var last := Time.get_ticks_usec()
	var deadline := start+cap_s*1000000
	while s.state in ["ready","recovering"] and Time.get_ticks_usec() < deadline:
		if st["online_at"] > 0 and Time.get_ticks_usec()-st["online_at"] >= online_s*1000000 and s.tick_job().is_empty(): break
		if max_frames > 0 and st["rows"].size() >= max_frames: break
		await process_frame
		var now := Time.get_ticks_usec()
		intervals.append(now-last)
		last = now
		if intervals.size()%120 == 0:
			record["live"] = {"state":s.state,"t":s.world["t"],"frames":st["rows"].size(),"job":s.tick_job()}
			save_out()
	m.halt = true
	var final_world: Dictionary = s.world.duplicate(true)
	var final_state: String = s.state
	var in_flight: bool = not s.tick_job().is_empty()
	var measured_us := Time.get_ticks_usec()-start
	var calls: Array = st["rows"].map(func(r):return r[1])
	record["timing"] = {"boot_us":boot_us,"measured_us":measured_us,"process_us":calls,"intervals_us":intervals,
		"process_stats":stats(calls),"interval_stats":stats(intervals),
		"process_stats_commit":stats(st["rows"].filter(func(r):return r[3]).map(func(r):return r[1])),
		"process_stats_no_commit":stats(st["rows"].filter(func(r):return not r[3]).map(func(r):return r[1]))}
	for r in st["rows"]: r[1] = 0
	record["frames"] = st["rows"]
	record["catchup_jobs"] = st["jobs"]
	record["last_reports"] = st["reports"]
	record["transitions"] = st["transitions"]
	record["boundaries"] = st["boundaries"]
	record["ui_view"] = {"display_server":DisplayServer.get_name(),"max_fps":Engine.max_fps,"window":[1280,720],
		"video_adapter":RenderingServer.get_video_adapter_name(),"clocks":"Session actual wall/mono; no pin"}
	record["outcome"] = {"state":final_state,"converged":st["first_online_at"] > 0,"online_s_requested":online_s,
		"online_run_completed":st["online_at"] > 0 and measured_us+start-st["online_at"] >= online_s*1000000,
		"t":final_world["t"],"published_ticks":final_world["t"]-w0["t"],"tick_job_in_flight":in_flight,
		"cap_reached":Time.get_ticks_usec() >= deadline,"note":"cap/in-flight is evidence, not a claim of convergence"}
	ok("real pump stayed ready/recovering without fault",final_state in ["ready","recovering"],final_state)
	for key in st["reports"]:
		var lr: Dictionary = st["reports"][key]
		ok("real last_report "+key+": committed ticks + dropped == credit",lr["ticks"]+lr["dropped_ticks"] == lr["credit_ms"]/1000,lr)
	# Stop the measured app before expensive reference work; shutdown must discard private work.
	var before := listing(s.root)
	root.remove_child(sv)
	sv.free()
	await process_frame
	ok("real pump exit with in-flight job adds no generation",not in_flight or listing(dir) == before)
	save_out()
	var max_t: int = final_world["t"]
	for bd in st["boundaries"]: max_t = maxi(max_t,int(bd["t"]))
	var mc := model_chain(w0,max_t-w0["t"],true)
	record["reference_chain"] = {"t":mc["t"],"trace":mc["trace"],"timing":{"us":mc["us"]}}
	var hashes := {int(w0["t"]):game(w0)}
	for tr in mc["trace"]: hashes[int(tr[0])] = tr[7]
	ok("real published world == synchronous model chain",hashes.has(final_world["t"]) and hashes[final_world["t"]] == game(final_world))
	ok("real sampled completed boundaries == synchronous model chain",st["boundaries"].all(func(bd):return hashes.get(int(bd["t"]),"") == bd["game"]))

func prev_batch_t(s) -> int:
	return int(s._batch["t"]) if not s._batch.is_empty() else int(s.world["t"])

func run() -> void:
	cat = Catalog.load_dir()["catalog"]
	eco = Econ.load_dir()["eco"]
	DirAccess.make_dir_recursive_absolute(scratch)
	record = {"runner": "ft05_v09_runner.gd", "mode": mode, "fixture": fixture, "args": OS.get_cmdline_user_args(),
		"engine": Engine.get_version_info(), "processor_count": OS.get_processor_count(), "pid": OS.get_process_id(),
		"budget_us": Session.new().budget_us, "job":job, "real":real, "online_s":online_s, "fps":fps}
	budget = Session.new().budget_us
	Engine.max_fps = fps
	if not (fixture in HASH or fixture in ["afford", "dusk"]) or not (mode in ["matrix", "pump"]):
		ok("known mode and fixture", false, [mode, fixture])
		save_out()
		quit(1)
		return
	var b := Time.get_ticks_usec()
	var w0 := make_fixture()
	var fi := fixture_info(w0)
	fi["timing"]["build_and_info_us"] = Time.get_ticks_usec() - b
	record["fixture_info"] = fi
	ok("fixture valid (World.validate)", fi["validation_errors"].is_empty(), fi["validation_errors"])
	ok("fixture progress is exact legal v1 default", default_progress(cat, w0))
	if HASH.has(fixture):
		ok("fixture hash == profile world_hash", fi["profile_hash"] == HASH[fixture], fi["profile_hash"])
	elif fixture == "afford":
		ok("afford fixture = d with coins 1000 C", fi["profile_hash"] != HASH["d"] and fi["coins_uC"] == "1000000000")
	else:
		ok("dusk fixture = d with t 720", fi["profile_hash"] != HASH["d"] and fi["t"] == 720 and fi["coins_uC"] == "0")
	save_out()
	if mode == "matrix":
		matrix(w0)
	elif real:
		await pump_real(w0)
	else:
		await pump(w0)
	save_out()
	var fails: int = record["failures"]
	print("V09 mode=%s fixture=%s checks=%d failures=%d" % [mode, fixture, results.size(), fails])
	quit(0 if fails == 0 else 1)
