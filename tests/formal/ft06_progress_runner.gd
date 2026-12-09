extends "res://tests/formal/ft07_session_runner.gd"
## FT-06 K3a progress containers (contract v0.2.1 §3.1/§4; decision 2026-10-21 Q1/Q2). Real Catalog, World,
## Codec, WorldStore and Session on verified dirs under --scratch; no counting, no A01–A06, no UI.
## P7  strict input: legacy {} / three keys, unknown non-empty, v2 future, bool-as-int, negative / over-bound,
##     unknown / cross-field / duplicate ids, wrong stage / ref, unknown keys -> World.validate and Codec.decode.
## RT  a new save is v1 and round-trips; a legacy save is read without changing a byte; the first real
##     candidate (command / online tick / recovery batch / layout / single sale / new round / queued / retry)
##     normalizes to v1 with 0 / false, saved and reopened.
## P8  legal representative maximum (all six fields, all packs, dense G1, one a06 row per generator, full
##     tutorial / earned) against 256 / 8 / 1 KiB and the 1 MiB envelope.
## ECO the same world as legacy and as v1, and OperatingStep with / without Progress: coins, RP, t, devices equal.
## Run: Godot --headless --path <worktree> --script tests/formal/ft06_progress_runner.gd ++ --scratch=<abs> --out=<abs>

const Progress = preload("res://src/formal/model/progress.gd")
const OperatingStep = preload("res://src/formal/model/operating_step.gd")
const SingleSale = preload("res://src/formal/model/single_sale.gd")

const PROGRESS_KEYS := ["achievements", "tutorial"]


func _initialize() -> void:
	var out := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
		if a.begins_with("--scratch="): scratch = a.substr(10)
	var t0 := Time.get_ticks_msec()
	cur = "K3a-00"
	if not scratch.is_absolute_path():
		ok("absolute scratch", false, scratch)
		_finish(out, t0)
		return
	cat = Catalog.load_dir()["catalog"]
	eco = Econ.load_dir()["eco"]
	case_shapes()
	case_p7()
	case_new_save()
	case_legacy_read()
	case_normalize_paths()
	case_new_round()
	case_p8()
	case_economy()
	_finish(out, t0)


# ---------------------------------------------------------------- helpers


func note(name: String, data) -> void:
	results.append({"case": cur, "name": name, "ok": true, "detail": JSON.stringify(data)})


func legacy(w: Dictionary, a03 := false, a04 := 0, a05 := 0) -> Dictionary:
	var c: Dictionary = w.duplicate(true)
	c["achievements"] = {}
	c["tutorial"] = {}
	for f in c["fields"]:
		f["ach"] = {"a03_pending": a03, "a04_streak": a04, "a05_streak": a05}
	return c


func kind_of(w: Dictionary) -> String:
	return Codec.decode(cat, Codec.envelope_bytes(w))["kind"]


## Bad v1 variant: rejected by World.validate (naming progress) and by Codec.decode as invalid.
func rejects(label: String, w: Dictionary, want_kind := "invalid") -> void:
	var v := World.validate(cat, w)
	ok(label + " validate rejects", not v.is_empty() and str(v[0]).begins_with("progress"), v)
	eq(label + " decode " + want_kind, kind_of(w), want_kind)


func accepts(label: String, w: Dictionary, want := "v1") -> void:
	eq(label + " validate", World.validate(cat, w), [])
	eq(label + " classify", Progress.classify(cat, w), want)
	eq(label + " decode valid", kind_of(w), "valid")


## A v1 world with real generators: boot F01 (G1 #1 ...), t = 20, one normal repair on G1 #1.
func rich_world() -> Dictionary:
	var w := boot_world(A0)
	var placed := false
	for y in cat.fields["F01"]["h"]:
		for x in cat.fields["F01"]["w"]:
			var r: Dictionary = Commands.build(cat, w, "F01", "G1", x, y, 0)
			if r["ok"] and not placed:
				w = r["world"]
				placed = true
	w["t"] = 20
	return w


func gen_ids(w: Dictionary, fid := "F01") -> Array:
	var out: Array = []
	for d in w["devices"]:
		if d["field"] == fid and cat.kinds[d["kind"]]["role"] == "generator":
			out.append(d["id"])
	return out


func non_gen_id(w: Dictionary) -> int:
	for d in w["devices"]:
		if cat.kinds[d["kind"]]["role"] != "generator":
			return d["id"]
	return 0


func strip(w: Dictionary) -> Dictionary:
	var c: Dictionary = w.duplicate(true)
	for k in PROGRESS_KEYS:
		c.erase(k)
	for f in c["fields"]:
		f.erase("ach")
	return c


func ach(w: Dictionary, fid := "F01") -> Dictionary:
	return World.field_rec(w, fid)["ach"]


# ---------------------------------------------------------------- cases


func case_shapes() -> void:
	begin("K3a-shapes")
	var w := World.new_world(cat, A0)
	accepts("new world", w)
	eq("new world achievements", w["achievements"], {"v": 1, "earned": []})
	eq("new world F06 ach", ach(w, "F06"), Progress.default_field_ach(1))
	eq("new world tutorial", w["tutorial"], Progress.default_tutorial(cat.field_order, 1))
	eq("six layout_flow records idle", w["tutorial"]["facts"]["layout_flow"].map(func(e): return [e["field"], e["stage"]]),
		cat.field_order.map(func(f): return [f, "idle"]))
	var parts := Progress.default_world_parts(cat, 3)
	eq("default parts round", [parts["ach"]["round_index"], parts["tutorial"]["facts"]["layout_flow"][0]["round_index"]], [3, 3])
	var lg := legacy(w, true, 300, 60)
	accepts("legacy three keys at bounds", lg, "legacy")
	eq("legacy is_legacy", Progress.is_legacy(lg), true)
	var n: Dictionary = lg.duplicate(true)
	eq("normalize_v1 legacy", Progress.normalize_v1(cat, n), true)
	eq("normalized == new defaults (0/false, nothing inferred)", [n["achievements"], n["tutorial"], ach(n)],
		[w["achievements"], w["tutorial"], ach(w)])
	var fut: Dictionary = w.duplicate(true)
	fut["achievements"]["v"] = 2
	var fut0: Dictionary = fut.duplicate(true)
	eq("normalize_v1 leaves future", [Progress.normalize_v1(cat, fut), fut == fut0], [false, true])
	var adv: Dictionary = Progress.advance_candidate(cat, w, fut, {"kind": "tick"})
	eq("advance refuses future", [adv["ok"], adv["reasons"][0]["code"], fut == fut0], [false, "PROGRESS_FUTURE", true])
	var inv: Dictionary = w.duplicate(true)
	inv["achievements"] = {"A01": true}
	adv = Progress.advance_candidate(cat, w, inv, {"kind": "tick"})
	eq("advance refuses invalid", [adv["ok"], adv["reasons"][0]["code"]], [false, "PROGRESS_INVALID"])
	adv = Progress.advance_candidate(cat, w, w.duplicate(true), {"kind": "nope"})
	eq("advance refuses unknown fact kind", [adv["ok"], adv["reasons"][0]["code"]], [false, "UNKNOWN_PROGRESS_FACT"])
	var before: Dictionary = lg.duplicate(true)
	var cand: Dictionary = lg.duplicate(true)
	adv = Progress.advance_candidate(cat, before, cand, {"kind": "command", "cmd": "priority"})
	eq("advance normalizes candidate only, empty deltas", [adv["ok"], Progress.classify(cat, cand), before == lg, adv["earned_delta"], adv["completed_delta"]],
		[true, "v1", true, [], []])
	eq("advance changes only progress", strip(cand), strip(lg))


func case_p7() -> void:
	begin("K3a-P7")
	var w := rich_world()
	var g: Array = gen_ids(w)
	accepts("rich base", w)
	# --- legacy / unknown / mixed / future
	var lg := legacy(w)
	for v in [-1, 301, true, 1.5]:
		var bb: Dictionary = lg.duplicate(true)
		ach(bb)["a04_streak"] = v
		rejects("legacy a04 " + str(v), bb)
	var b := lg.duplicate(true)
	ach(b)["a03_pending"] = 1
	rejects("legacy a03_pending int (int-as-bool)", b)
	b = lg.duplicate(true)
	ach(b)["a05_streak"] = 61
	rejects("legacy a05 61", b)
	b = lg.duplicate(true)
	ach(b)["x"] = 0
	rejects("legacy unknown key", b)
	b = lg.duplicate(true)
	b["achievements"] = {"A01": true}
	rejects("unknown non-empty achievements", b)
	b = lg.duplicate(true)
	b["tutorial"] = {"intro": true}
	rejects("unknown non-empty tutorial", b)
	b = w.duplicate(true)
	b["achievements"] = {}
	rejects("mixed legacy achievements + v1", b)
	b = lg.duplicate(true)
	ach(b, "F03")["v"] = 1
	rejects("mixed legacy fields + one v1 key", b)
	for where in ["achievements", "tutorial", "F02"]:
		b = w.duplicate(true)
		if where == "F02": ach(b, "F02")["v"] = 2
		else: b[where]["v"] = 2
		eq("future v2 " + where + " classify", Progress.classify(cat, b), "future")
		rejects("future v2 " + where, b, "future")
	b = legacy(w)
	b["tutorial"] = {"v": 7, "anything": "new"}
	eq("future tutorial over legacy rest decodes future", kind_of(b), "future")
	# Future sub-version wins over schema-1 number-literal checks (P2 #3).
	b = w.duplicate(true)
	b["tutorial"]["v"] = 2
	b["t"] = Dec.MAX_JSON_INT + 1
	eq("future v2 with out-of-range number decodes future", kind_of(b), "future")
	b = w.duplicate(true)
	b["tutorial"]["v"] = 2.0
	b["t"] = 1.5
	eq("future v2.0 with float number decodes future", kind_of(b), "future")
	b = w.duplicate(true)
	b["t"] = Dec.MAX_JSON_INT + 1
	eq("v1 with out-of-range number still decodes invalid", kind_of(b), "invalid")
	b = w.duplicate(true)
	b["t"] = 1.5
	eq("v1 with float number still decodes invalid", kind_of(b), "invalid")
	for v in [0, "1", true]:
		b = w.duplicate(true)
		b["achievements"]["v"] = v
		rejects("achievements v " + str(v), b)
	# --- achievements
	for e in [["A02", "A01"], ["A01", "A01"], ["A07"], [1], "A01"]:
		b = w.duplicate(true)
		b["achievements"]["earned"] = e
		rejects("earned " + str(e), b)
	b = w.duplicate(true)
	b["achievements"]["x"] = 1
	rejects("achievements unknown key", b)
	b = w.duplicate(true)
	b["achievements"]["earned"] = ["A01", "A03", "A06"]
	accepts("earned ordered subset", b)
	# --- per field ach
	var cases := [["round_index", 2], ["round_index", true], ["sale_uC", "1000001"], ["sale_uC", "-1"], ["sale_uC", "007"],
		["sale_uC", 5], ["a02_sold", 0], ["a03_pending", 1], ["a04_streak", 301], ["a04_streak", -1], ["a04_streak", true],
		["a05_streak", 61], ["a05_streak", false], ["a06", {}], ["v", 0]]
	for c in cases:
		b = w.duplicate(true)
		ach(b)[c[0]] = c[1]
		rejects("ach %s=%s" % [c[0], str(c[1])], b)
	b = w.duplicate(true)
	ach(b)["extra"] = 0
	rejects("ach unknown key", b)
	b = w.duplicate(true)
	ach(b).erase("a06")
	rejects("ach missing key", b)
	b = w.duplicate(true)
	ach(b)["a03_pending"] = true
	rejects("a03 pending without t", b)
	ach(b)["a03_t"] = 21
	rejects("a03_t above world t", b)
	ach(b)["a03_t"] = 20
	accepts("a03 pending at t", b)
	b = w.duplicate(true)
	ach(b)["a03_t"] = 0
	rejects("a03_t set while not pending", b)
	b = w.duplicate(true)
	ach(b)["sale_uC"] = "1000000"
	ach(b)["a04_streak"] = 300
	ach(b)["a05_streak"] = 60
	ach(b)["a02_sold"] = true
	accepts("ach at bounds", b)
	# --- a06 rows
	World.device(w, g[0])["repair"] = {"kind": "normal", "end_t": 25, "paid_C": 1}
	ok("two F01 generators for row cases", g.size() > 1, g)
	var good: Array = [[g[0], 20, 25, "manual", "repairing"], [g[1], 3, 9, "auto", "await_output"]] if g.size() > 1 else [[g[0], 20, 25, "manual", "repairing"]]
	b = w.duplicate(true)
	ach(b)["a06"] = good
	accepts("a06 legal rows", b)
	var bad_rows := {
		"unknown id": [[999, 0, 1, "manual", "await_output"]],
		"non-generator": [[non_gen_id(w), 0, 1, "manual", "await_output"]],
		"duplicate": [[g[0], 20, 25, "manual", "repairing"], [g[0], 20, 25, "manual", "repairing"]],
		"source aid": [[g[0], 20, 25, "aid", "repairing"]],
		"stage done": [[g[0], 20, 25, "manual", "done"]],
		"repairing end mismatch": [[g[0], 20, 26, "manual", "repairing"]],
		"await while repairing": [[g[0], 20, 25, "manual", "await_output"]],
		"start above t": [[g[0], 21, 25, "manual", "repairing"]],
		"end before start": [[g[0], 20, 19, "manual", "repairing"]],
		"negative start": [[g[0], -1, 25, "manual", "repairing"]],
		"short row": [[g[0], 20, 25, "manual"]],
		"bool id": [[true, 20, 25, "manual", "repairing"]],
	}
	if g.size() > 1:
		bad_rows["descending"] = [[g[1], 3, 9, "auto", "await_output"], [g[0], 20, 25, "manual", "repairing"]]
	for k in bad_rows:
		b = w.duplicate(true)
		ach(b)["a06"] = bad_rows[k]
		rejects("a06 " + k, b)
	b = w.duplicate(true)
	ach(b, "F02")["a06"] = [[g[0], 20, 25, "manual", "repairing"]]
	rejects("a06 cross-field row", b)
	b = w.duplicate(true)
	World.device(b, g[0])["repair"]["kind"] = "thermal"
	ach(b)["a06"] = [[g[0], 20, 25, "manual", "repairing"]]
	rejects("a06 repairing on thermal repair", b)
	# --- tutorial
	var tcases := [["completed", ["TUT-09"]], ["completed", ["TUT-02", "TUT-01"]], ["skipped", ["TUT-01", "TUT-01"]],
		["seen_help", ["H15"]], ["seen_help", ["H02", "H01"]], ["guided", 1], ["resume_id", "TUT-99"], ["resume_id", 1], ["v", 2.5]]
	for c in tcases:
		b = w.duplicate(true)
		b["tutorial"][c[0]] = c[1]
		rejects("tutorial %s=%s" % [c[0], str(c[1])], b)
	b = w.duplicate(true)
	b["tutorial"]["resume_id"] = "TUT-02"
	rejects("resume_id without guided", b)
	b["tutorial"]["guided"] = true
	accepts("guided resume_id", b)
	b["tutorial"]["completed"] = ["TUT-02"]
	rejects("resume_id completed", b)
	b["tutorial"]["completed"] = []
	b["tutorial"]["skipped"] = ["TUT-02"]
	rejects("resume_id skipped", b)
	b = w.duplicate(true)
	b["tutorial"]["completed"] = ["TUT-01", "TUT-03"]
	b["tutorial"]["skipped"] = ["TUT-01", "TUT-08"]
	b["tutorial"]["seen_help"] = ["H01", "H14"]
	accepts("completed and skipped together", b)
	b = w.duplicate(true)
	b["tutorial"]["x"] = 1
	rejects("tutorial unknown key", b)
	# --- facts
	var fcases := [["rp_seen", 1], ["expanded_used", 0], ["phase_mask", 64], ["phase_mask", true], ["blueprint_fields", -1],
		["layout_sale_fields", 64], ["land_marks", {}]]
	for c in fcases:
		b = w.duplicate(true)
		b["tutorial"]["facts"][c[0]] = c[1]
		rejects("facts %s=%s" % [c[0], str(c[1])], b)
	b = w.duplicate(true)
	b["tutorial"]["facts"].erase("phase_mask")
	rejects("facts missing key", b)
	b = w.duplicate(true)
	b["tutorial"]["facts"]["x"] = 1
	rejects("facts unknown key", b)
	b = w.duplicate(true)
	b["tutorial"]["facts"]["land_marks"] = [["F01", "F01-E1"]]
	rejects("land mark not bought", b)
	World.field_rec(b, "F01")["expansions_bought"] = ["F01-E1", "F01-E2"]
	accepts("land mark bought", b)
	b["tutorial"]["facts"]["land_marks"] = [["F01", "F01-E2"], ["F01", "F01-E1"]]
	rejects("land marks out of order", b)
	b["tutorial"]["facts"]["land_marks"] = [["F01", "F01-E1"], ["F01", "F01-E1"]]
	rejects("land marks duplicate", b)
	b["tutorial"]["facts"]["land_marks"] = [["F02", "F01-E1"]]
	rejects("land mark cross-field", b)
	b["tutorial"]["facts"]["land_marks"] = [["F01", "F09-E1"]]
	rejects("land mark unknown pack", b)
	# --- layout_flow
	var sref := {"blueprint_id": "0123456789abcdef0123456789abcdef", "gen": 1, "sha256": "ab".repeat(32)}
	var aref := {"nonce": "fedcba9876543210fedcba9876543210", "quote_key": "cd".repeat(32), "t": 20}
	b = w.duplicate(true)
	var fl: Array = b["tutorial"]["facts"]["layout_flow"]
	fl[0]["stage"] = "saved"
	fl[0]["save_ref"] = sref.duplicate()
	fl[1]["stage"] = "applied"
	fl[1]["save_ref"] = sref.duplicate()
	fl[1]["apply_ref"] = aref.duplicate()
	fl[2]["stage"] = "sold"
	fl[2]["save_ref"] = sref.duplicate()
	fl[2]["apply_ref"] = aref.duplicate()
	accepts("layout_flow saved/applied/sold", b)
	var flows := {
		"size 5": func(x): x.pop_back(),
		"order": func(x): x.reverse(),
		"round": func(x): x[3]["round_index"] = 2,
		"stage done": func(x): x[3]["stage"] = "done",
		"idle with save_ref": func(x): x[3]["save_ref"] = sref.duplicate(),
		"saved without save_ref": func(x): x[3]["stage"] = "saved",
		"saved with apply_ref": func(x): x[0]["apply_ref"] = aref.duplicate(),
		"applied without apply_ref": func(x): x[1]["apply_ref"] = null,
		"upper hex blueprint_id": func(x): x[0]["save_ref"]["blueprint_id"] = "0123456789ABCDEF0123456789ABCDEF",
		"gen 0": func(x): x[0]["save_ref"]["gen"] = 0,
		"gen bool": func(x): x[0]["save_ref"]["gen"] = true,
		"short sha": func(x): x[0]["save_ref"]["sha256"] = "ab",
		"apply t above world": func(x): x[1]["apply_ref"]["t"] = 21,
		"ref unknown key": func(x): x[1]["apply_ref"]["path"] = "/tmp/x",
		"record unknown key": func(x): x[4]["note"] = 1,
	}
	for k in flows:
		var bb: Dictionary = b.duplicate(true)
		flows[k].call(bb["tutorial"]["facts"]["layout_flow"])
		rejects("layout_flow " + k, bb)


func case_new_save() -> void:
	begin("K3a-new-save")
	var d := fresh("new-save")
	var s = open(d)
	eq("new save state", s.state, "ready")
	eq("new save v1 in memory", Progress.classify(cat, s.world), "v1")
	var disk := best(d)
	eq("new save v1 on disk", Progress.classify(cat, disk), "v1")
	eq("disk == memory progress", [disk["achievements"], disk["tutorial"], disk["fields"].map(func(f): return f["ach"])],
		[s.world["achievements"], s.world["tutorial"], s.world["fields"].map(func(f): return f["ach"])])
	crash(s)
	s = open(d)
	eq("reopen v1 equal", [s.world["achievements"], s.world["tutorial"], ach(s.world)], [disk["achievements"], disk["tutorial"], ach(disk)])
	crash(s)
	# A future sub-version generation alone blocks read-only; the file is kept byte for byte.
	var f := World.new_world(cat, A0)
	f["tutorial"]["v"] = 2
	var fd := fresh("future-only")
	write_raw(fd, "world-1.json", Codec.envelope_bytes(f))
	var before := snapshot(fd)
	s = open(fd)
	eq("future progress blocks", s.state, "blocked")
	crash(s)
	eq("future file kept", snapshot(fd).get("world-1.json"), before["world-1.json"])


func case_legacy_read() -> void:
	begin("K3a-legacy-read")
	var lgr := legacy(boot_world(A0), true, 299, 59)
	eq("legacy seed classify", Progress.classify(cat, lgr), "legacy")
	var d := seed_dir("legacy-read", lgr)
	var g0 := gens_bytes(d)
	var s = open(d)
	settle(s)
	eq("legacy opened ready", s.state, "ready")
	eq("legacy kept in memory", Progress.classify(cat, s.world), "legacy")
	eq("legacy open writes nothing", gens_bytes(d), g0)
	var s2 = open(d)
	eq("second window read-only", s2.state, "readonly")
	eq("read-only legacy kept", Progress.classify(cat, s2.world), "legacy")
	crash(s2)
	crash(s)
	eq("legacy bytes unchanged after read-only and close", gens_bytes(d), g0)


func case_normalize_paths() -> void:
	var lg0 := legacy(boot_world(A0), true, 299, 59)
	# command (submit before its only validate)
	begin("K3a-submit")
	var d := seed_dir("norm-submit", lg0)
	var s = open(d)
	var r: Dictionary = s.submit("priority", ["F01", "research"])
	ok("command ok", r["ok"], r["reasons"])
	eq("memory v1 after command", Progress.classify(cat, s.world), "v1")
	eq("legacy counts not inferred", [ach(s.world)["a03_pending"], ach(s.world)["a04_streak"], ach(s.world)["a05_streak"]], [false, 0, 0])
	var disk := best(d)
	eq("disk v1 after command", Progress.classify(cat, disk), "v1")
	crash(s)
	s = open(d)
	eq("reopen v1 after command", [Progress.classify(cat, s.world), s.world["achievements"]], ["v1", {"v": 1, "earned": []}])
	crash(s)
	# refused command: nothing normalized or written
	begin("K3a-submit-refused")
	d = seed_dir("norm-refused", lg0)
	var g0 := gens_bytes(d)
	s = open(d)
	r = s.submit("priority", ["F01", "sale"])
	ok("refused", not r["ok"])
	eq("refused keeps legacy", Progress.classify(cat, s.world), "legacy")
	eq("refused writes nothing", gens_bytes(d), g0)
	crash(s)
	# online tick: unsaved ticks v1 in memory only; the save point writes v1
	begin("K3a-online")
	d = seed_dir("norm-online", lg0)
	g0 = gens_bytes(d)
	s = open(d)
	run(s, 1)
	eq("one online tick", s.world["t"], lg0["t"] + 1)
	eq("unsaved tick memory v1", Progress.classify(cat, s.world), "v1")
	eq("unsaved tick disk unchanged", gens_bytes(d), g0)
	run(s, 15)
	disk = best(d)
	ok("save point reached", disk["t"] > lg0["t"], disk["t"])
	eq("save point disk v1", Progress.classify(cat, disk), "v1")
	crash(s)
	# recovery batch: each step's candidate normalized before the batch commit
	begin("K3a-batch")
	d = seed_dir("norm-batch", lg0)
	wall = A0 + 40000
	s = open(d)
	settle(s)
	disk = best(d)
	ok("batch ticks ran", disk["t"] >= lg0["t"] + 30, [disk["t"], s.state])
	eq("batch disk v1", Progress.classify(cat, disk), "v1")
	crash(s)
	# recovery batch: a failed batch save freezes the v1 step payload, the C0 anchor stays legacy,
	# and retry publishes the frozen payload without running the steps or progress again (P2 #4).
	begin("K3a-batch-retry")
	d = seed_dir("norm-batch-retry", lg0)
	wall = A0 + 40000
	s = open(d, 1)
	eq("batch partial after C0", s.state, "recovering")
	eq("C0 anchor generation stays legacy", Progress.classify(cat, best(d)), "legacy")
	# P2 #2: C0 is recovery bookkeeping (anchor + job, no tick, no business facts), not the first real
	# business candidate: its generation writes the three legacy containers back byte-identical.
	var c0: Dictionary = best(d)
	eq("C0 keeps legacy containers verbatim",
		[JSON.stringify(c0["achievements"], "", true), JSON.stringify(c0["tutorial"], "", true),
			JSON.stringify(c0["fields"].map(func(f): return f["ach"]), "", true)],
		[JSON.stringify(lg0["achievements"], "", true), JSON.stringify(lg0["tutorial"], "", true),
			JSON.stringify(lg0["fields"].map(func(f): return f["ach"]), "", true)])
	ok("C0 wrote a catch-up job", c0["catchup"] != null and c0["t"] == lg0["t"], [c0["t"], c0["catchup"]])
	s.budget_us = 1000000000
	s.store.fault = {"write": true}
	var frames := 0
	while s.state == "recovering" and frames < 100:
		s.frame()
		frames += 1
	eq("failed batch halted", s.state, "halted")
	eq("failed batch pending v1", Progress.classify(cat, s.pending), "v1")
	eq("failed batch disk still C0 legacy", Progress.classify(cat, best(d)), "legacy")
	var frozen_batch: Dictionary = s.pending.duplicate(true)
	s.store.fault = {}
	ok("batch retry ok", s.retry()["ok"])
	disk = best(d)
	eq("batch retry publishes frozen t", disk["t"], frozen_batch["t"])
	eq("batch retry disk v1", Progress.classify(cat, disk), "v1")
	crash(s)
	# recovery batch, a tick job spanning frames: the step's progress `before` is _batch as it was
	# before begin() (t not yet moved), held across frames and dropped when the step ends (P2 #4).
	# An expired generator that cannot be paid for sends each tick job into its probe phases, where a
	# zero budget stops it after the main tick (FT-05 J6 shape) so the job spans frames.
	begin("K3a-batch-before")
	var lgp: Dictionary = lg0.duplicate(true)
	lgp["coins_uC"] = "0"
	for dv in lgp["devices"]:
		if cat.kinds[dv["kind"]]["role"] == "generator":
			dv["status"] = "normal_expired"
			dv["life_ms"] = 0
			dv["expired_t"] = 0
			break
	ok("expired legacy fixture legal", World.validate(cat, lgp).is_empty(), World.validate(cat, lgp))
	d = seed_dir("norm-batch-before", lgp)
	wall = A0 + 40000
	s = open(d, 0)
	frames = 0
	while s.state == "recovering" and s._job_kind != "batch" and frames < 1000:
		s.frame()
		frames += 1
	ok("tick job left running across a frame", s._job_kind == "batch", [s.state, frames])
	if s._job_kind == "batch":
		eq("before is pre-begin t", s._batch_before["t"], s._batch["t"] - 1)
		# the batch's first step starts from the C0 legacy world; later steps from the v1 previous step
		eq("before progress kind is the pre-step's", Progress.classify(cat, s._batch_before),
			"legacy" if s._batch_before["t"] == s.world["t"] else "v1")
		var bt: int = s._batch_before["t"]
		s.frame()
		while s._job_kind == "batch" and s._batch_before.get("t", -1) == bt and frames < 100000:
			s.frame()
			frames += 1
		ok("next step's before moved on or cleared", s._batch_before.is_empty() or s._batch_before["t"] > bt, s._batch_before.get("t"))
	s.budget_us = 1000000000
	settle(s)
	eq("multi-frame batch disk v1", Progress.classify(cat, best(d)), "v1")
	ok("batch before cleared after settle", s._batch_before.is_empty())
	crash(s)
	# layout: Layout.apply sets pending with a03_t = w.t before its validate
	begin("K3a-layout")
	d = seed_dir("norm-layout", lg0)
	s = open(d)
	var t0: int = s.world["t"]
	var x := txn(s, plan(s.world, [], [], {7: [6, 5, 1]}))
	ok("move applied", x["ok"], x.get("reasons"))
	eq("v1 pending + a03_t", [Progress.classify(cat, s.world), ach(s.world)["a03_pending"], ach(s.world)["a03_t"]], ["v1", true, t0])
	eq("disk pending + a03_t", [ach(best(d))["a03_pending"], ach(best(d))["a03_t"]], [true, t0])
	# K4b: a selling tick consumes the mark (A03), so F01 is paused for the ticks before the buy-only
	ok("pause F01 (keeps the mark through non-selling ticks)", s.submit("paused", ["F01", true])["ok"])
	run(s, 3)
	x = txn(s, plan(s.world, [], [tg("C1", 9, 8)]))
	ok("buy-only applied", x["ok"], x.get("reasons"))
	eq("buy-only keeps pending and its t", [ach(s.world)["a03_pending"], ach(s.world)["a03_t"]], [true, t0])
	crash(s)
	# single sale on a legacy world (SingleSale.candidate_shape mirrors the normalization)
	begin("K3a-single-sale")
	d = seed_dir("norm-sale", lg0)
	s = open(d)
	var sid := non_gen_id(s.world)
	var q: Dictionary = s.sell_quote("F01", sid)
	var iss: Dictionary = s.sell_issue_nonce("F01", sid, q["quote"]["quote_key"])
	ok("sale issued", iss["ok"], iss["reasons"])
	r = s.sell_apply("F01", sid, iss["nonce"], iss["quote"]["quote_key"])
	ok("legacy single sale applies", r["ok"], r["reasons"])
	eq("sale v1, no pending", [Progress.classify(cat, s.world), ach(s.world)["a03_pending"]], ["v1", false])
	crash(s)
	# queued command re-enters submit
	begin("K3a-queue")
	d = seed_dir("norm-queue", lg0)
	s = open(d)
	s._begin_online()
	r = s.submit("priority", ["F01", "research"])
	eq("held", r.get("queued"), 1)
	s._online_done(s.operating.advance(Session.FAR_US))
	for i in 3: s.frame()
	var rs: Array = s.take_command_results()
	ok("queued ran", rs.size() == 1 and rs[0]["result"]["ok"], rs)
	eq("queued disk v1", Progress.classify(cat, best(d)), "v1")
	crash(s)
	# frozen retry: same payload committed, progress not re-run
	begin("K3a-retry")
	d = seed_dir("norm-retry", lg0)
	s = open(d)
	s.store.fault = {"write": true}
	r = s.submit("priority", ["F01", "research"])
	ok("save fails", not r["ok"])
	eq("halted, memory legacy", [s.state, Progress.classify(cat, s.world)], ["halted", "legacy"])
	eq("pending v1", Progress.classify(cat, s.pending), "v1")
	var frozen: Dictionary = s.pending.duplicate(true)
	s.store.fault = {}
	ok("retry ok", s.retry()["ok"])
	eq("retry commits the frozen progress", [best(d)["achievements"], best(d)["tutorial"], ach(best(d))],
		[frozen["achievements"], frozen["tutorial"], ach(frozen)])
	crash(s)


func case_new_round() -> void:
	begin("K3a-new-round")
	var w := boot_world(A0)
	w["t"] = 30
	w["achievements"]["earned"] = ["A01"]
	w["tutorial"]["completed"] = ["TUT-01"]
	w["tutorial"]["skipped"] = ["TUT-08"]
	w["tutorial"]["seen_help"] = ["H03"]
	w["tutorial"]["guided"] = true
	w["tutorial"]["resume_id"] = "TUT-02"
	w["tutorial"]["facts"]["rp_seen"] = true
	w["tutorial"]["facts"]["phase_mask"] = 5
	w["tutorial"]["facts"]["layout_flow"][0]["stage"] = "saved"
	w["tutorial"]["facts"]["layout_flow"][0]["save_ref"] = {"blueprint_id": "0".repeat(32), "gen": 2, "sha256": "f".repeat(64)}
	ach(w)["a03_pending"] = true
	ach(w)["a03_t"] = 10
	ach(w)["a04_streak"] = 299
	ach(w)["a05_streak"] = 59
	ach(w)["sale_uC"] = "999999"
	ach(w)["a02_sold"] = true
	eq("round fixture legal", World.validate(cat, w), [])
	var keep := {"earned": ["A01"], "completed": ["TUT-01"], "skipped": ["TUT-08"], "seen_help": ["H03"], "guided": true, "resume_id": "TUT-02"}
	var d := seed_dir("round", w)
	var s = open(d)
	var r: Dictionary = s.new_round()
	ok("new round ok", r["ok"], r["reasons"])
	for label in ["memory", "disk"]:
		var x: Dictionary = s.world if label == "memory" else best(d)
		eq(label + " round 2", x["round_index"], 2)
		eq(label + " history kept", {"earned": x["achievements"]["earned"], "completed": x["tutorial"]["completed"],
			"skipped": x["tutorial"]["skipped"], "seen_help": x["tutorial"]["seen_help"], "guided": x["tutorial"]["guided"],
			"resume_id": x["tutorial"]["resume_id"]}, keep)
		eq(label + " every ach reset to round 2", x["fields"].map(func(f): return f["ach"]), cat.field_order.map(func(f): return Progress.default_field_ach(2)))
		eq(label + " facts reset to round 2", x["tutorial"]["facts"], Progress.default_facts(cat.field_order, 2))
	crash(s)
	begin("K3a-new-round-retry")
	d = seed_dir("round-retry", w)
	s = open(d)
	s.store.fault = {"write": true}
	r = s.new_round()
	ok("new round save fails", not r["ok"])
	eq("failed new round keeps old round and progress", [s.world["round_index"], ach(s.world)["a04_streak"], s.world["tutorial"]["facts"]["rp_seen"]], [1, 299, true])
	s.store.fault = {}
	ok("retry rebuilds new round", s.retry()["ok"])
	var x2 := best(d)
	eq("retry new round reset + history", [x2["round_index"], ach(x2), x2["achievements"]["earned"], x2["tutorial"]["completed"]],
		[2, Progress.default_field_ach(2), ["A01"], ["TUT-01"]])
	crash(s)
	begin("K3a-new-round-legacy")
	d = seed_dir("round-legacy", legacy(boot_world(A0), true, 5, 5))
	s = open(d)
	r = s.new_round()
	ok("legacy new round ok", r["ok"], r["reasons"])
	eq("legacy new round -> v1 round 2 defaults", [Progress.classify(cat, best(d)), ach(best(d)), best(d)["achievements"]],
		["v1", Progress.default_field_ach(2), {"v": 1, "earned": []}])
	crash(s)


## Every buildable cell of every field, all packs bought, filled greedily with G1 in all rotations.
func dense_world() -> Dictionary:
	var w := World.new_world(cat, A0)
	w["researched"] = cat.node_order.duplicate()
	w["coins_uC"] = "1000000000000"
	var id := 1
	var devs: Array = []
	for f in w["fields"]:
		f["enabled"] = true
		f["expansions_bought"] = cat.fields[f["id"]]["expansions"].duplicate()
	for fid in cat.field_order:
		var cf: Dictionary = cat.fields[fid]
		var used := {}
		for y in cf["h"]:
			for x in cf["w"]:
				for rot in 4:
					var cells: Array = World.placed_cells(cat, "G1", x, y, rot)
					var fits := true
					for c in cells:
						if used.has(c) or World.land(cat, w, fid, c.x, c.y)["state"] != "buildable":
							fits = false
							break
					if fits:
						for c in cells: used[c] = true
						devs.append(World.new_device(cat, id, "G1", fid, x, y, rot))
						id += 1
						break
	w["devices"] = devs
	w["next_device_id"] = id
	w["t"] = 100000
	return w


func case_p8() -> void:
	begin("K3a-P8")
	var w := dense_world()
	eq("dense legacy-free world validates before progress rows", World.validate(cat, w), [])
	for f in w["fields"]:
		var rows: Array = []
		for d in w["devices"]:
			if d["field"] == f["id"]:
				rows.append([d["id"], 99999, 100000, "manual", "await_output"])
		f["ach"]["a06"] = rows
		f["ach"]["sale_uC"] = "1000000"
		f["ach"]["a03_pending"] = true
		f["ach"]["a03_t"] = 100000
		f["ach"]["a04_streak"] = 300
		f["ach"]["a05_streak"] = 60
		f["ach"]["a02_sold"] = true
	w["achievements"]["earned"] = Progress.ACH_IDS.duplicate()
	var t: Dictionary = w["tutorial"]
	t["completed"] = Progress.TUT_IDS.duplicate()
	t["skipped"] = Progress.TUT_IDS.duplicate()
	t["seen_help"] = Progress.HELP_IDS.duplicate()
	t["guided"] = true
	var fa: Dictionary = t["facts"]
	for k in Progress.FACT_BOOLS: fa[k] = true
	for k in Progress.FACT_MASKS: fa[k] = 63
	fa["land_marks"] = []
	for fid in cat.field_order:
		for eid in cat.fields[fid]["expansions"]: fa["land_marks"].append([fid, eid])
	for e in fa["layout_flow"]:
		e["stage"] = "sold"
		e["save_ref"] = {"blueprint_id": "f".repeat(32), "gen": Dec.MAX_JSON_INT, "sha256": "f".repeat(64)}
		e["apply_ref"] = {"nonce": "f".repeat(32), "quote_key": "f".repeat(64), "t": 100000}
	var v := World.validate(cat, w)
	eq("legal representative maximum validates", v, [])
	var z := Progress.sizes(w)
	var envb := Codec.envelope_bytes(w)
	var gcount: int = w["devices"].size()
	note("P8 legal representative maximum (greedy dense G1, not proven global max)", {"generators": gcount,
		"a06_rows": gcount, "progress_total_B": z["total"], "tutorial_B": z["tutorial"], "achievements_B": z["achievements"],
		"envelope_B": envb.size(), "limits": [Progress.MAX_TOTAL, Progress.MAX_TUTORIAL, Progress.MAX_EARNED, Codec.MAX_BYTES]})
	ok("total <= 256 KiB", z["total"] <= Progress.MAX_TOTAL, z)
	ok("tutorial <= 8 KiB", z["tutorial"] <= Progress.MAX_TUTORIAL, z)
	ok("achievements <= 1 KiB", z["achievements"] <= Progress.MAX_EARNED, z)
	ok("envelope <= 1 MiB", envb.size() <= Codec.MAX_BYTES, envb.size())
	var dec := Codec.decode(cat, envb)
	eq("max envelope decodes valid", dec["kind"], "valid")
	if dec["kind"] == "valid":
		eq("max envelope round-trips", Codec.payload_text(dec["world"]), Codec.payload_text(w))
	var d := seed_dir("p8-max", w)
	eq("max world commits through the real store", Progress.classify(cat, best(d)), "v1")
	# The byte limits as rules (§3.1): legal containers cannot reach them (all lists are id-bounded), so the
	# branch is shown on the size function with a synthetic over-limit value, which is rejected, not stored.
	var big: Dictionary = w.duplicate(true)
	big["achievements"]["earned"] = []
	for i in 200: big["achievements"]["earned"].append("A01")
	ok("synthetic over-1KiB earned is invalid (ids first)", not World.validate(cat, big).is_empty())
	ok("synthetic over-1KiB size measured", Progress.sizes(big)["achievements"] > Progress.MAX_EARNED, Progress.sizes(big))


func case_economy() -> void:
	begin("K3a-ECO")
	var base := boot_world(A0)
	var lg1 := legacy(base)
	var sl = open(seed_dir("eco-legacy", lg1))
	run(sl, 45)
	var wl: Dictionary = sl.world.duplicate(true)
	crash(sl)
	begin("K3a-ECO")
	var sv = open(seed_dir("eco-v1", base))
	run(sv, 45)
	eq("legacy vs v1, 45 online s: same coins / RP / t / devices / fields", strip(sv.world), strip(wl))
	ok("both advanced", sv.world["t"] >= base["t"] + 40, sv.world["t"])
	crash(sv)
	# Same candidate stepped with and without the per-step Progress call.
	var op_a := OperatingStep.new()
	var op_b := OperatingStep.new()
	var wa: Dictionary = lg1.duplicate(true)
	var wb: Dictionary = lg1.duplicate(true)
	for i in 120:
		var ra: Dictionary = op_a.step(cat, eco, wa)
		var rb: Dictionary = op_b.step(cat, eco, wb)
		Progress.advance_candidate(cat, wb, wb, {"kind": "tick", "report": rb})
		if not ra["ok"] or not rb["ok"]:
			ok("steps ok", false, [ra.get("errors"), rb.get("errors")])
			break
		ra.erase("fields")
		rb.erase("fields")
		if ra != rb:
			eq("step report %d equal" % i, rb, ra)
			break
	eq("120 steps with / without Progress: world equal except progress", strip(wb), strip(wa))
	eq("with Progress v1, without legacy", [Progress.classify(cat, wb), Progress.classify(cat, wa)], ["v1", "legacy"])
