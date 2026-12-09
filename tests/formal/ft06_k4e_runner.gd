extends "res://tests/formal/ft06_k4c_runner.gd"
## FT-06 K4e TUT-07 layout chain (contract v0.2.1 §3.1 layout_flow, §5.2 TUT-07 row, 图纸来源桥, the state
## machine and T07-C1..C8). Real Catalog, BlueprintStore, Layout, WorldStore and Session on verified dirs
## under --scratch; S = Session.save_blueprint (real blueprint save + bridge record), A = a real moving
## layout_apply, E = a later real selling tick of the same field.
## UNIT   Progress: malformed receipt refused; saved + S replaces save_ref; applied / sold + S no-op; idle + A
##        no change; A needs before saved and a real nonce / quote key; E needs t_end > apply t; TUT-07 needs
##        F02 enabled, both fields sold this round and a sold row; completion clears its resume_id.
## C1..C8 reverse order, ordered chain (same t), old causes, bridge failure / non-atomic / crash before
##        record, A / E save failure and retry, same-round reopen, new round / failed new round, field and
##        invalid operations; plus the held bridge record during a tick job and the size / validate checks.
## Run: Godot --headless --path <worktree> --script tests/formal/ft06_k4e_runner.gd ++ --scratch=<abs> --out=<abs>


func _initialize() -> void:
	var out := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
		if a.begins_with("--scratch="): scratch = a.substr(10)
	var t0 := Time.get_ticks_msec()
	cur = "K4e-00"
	if not scratch.is_absolute_path():
		ok("absolute scratch", false, scratch)
		_finish(out, t0)
		return
	cat = Catalog.load_dir()["catalog"]
	eco = Econ.load_dir()["eco"]
	case_unit()
	case_c2_ordered()
	case_c1_reverse()
	case_c3_old_causes()
	case_c4_bridge()
	case_c5_apply_sell_faults()
	case_c6_reopen()
	case_c7_new_round()
	case_c8_fields_invalid()
	case_queued_record()
	_finish(out, t0)


# ---------------------------------------------------------------- helpers


func flow(w: Dictionary, fid := "F01") -> Dictionary:
	for e in w["tutorial"]["facts"]["layout_flow"]:
		if e["field"] == fid:
			return e
	return {}


func stage(w: Dictionary, fid := "F01") -> String:
	return flow(w, fid)["stage"]


func done(w: Dictionary) -> bool:
	return "TUT-07" in w["tutorial"]["completed"]


## Both fields running and enabled: unlocked boot world + paid F02 enable + the F02 reference chain.
func dual() -> Dictionary:
	var w := unlocked()
	w = Commands.enable_field(cat, w, "F02")["world"]
	var rc = JSON.parse_string(FileAccess.get_file_as_string(Catalog.DEFAULT_DIR.path_join("reference-cases.json")))
	for b in rc["bootstrap_other_fields"]["F02"]:
		w = Commands.build(cat, w, "F02", b["kind"], int(b["anchor"][0]), int(b["anchor"][1]), int(b["rotation"]))["world"]
	return w


## Open dual() and run one tick so F01 and F02 have really sold this round (A02 marks).
func open_dual(name: String):
	var d := seed_dir(name, dual())
	var s = open(d)
	run(s, 1)
	ok(name + ": both fields sold", ach(s.world)["a02_sold"] and ach(s.world, "F02")["a02_sold"], [ach(s.world)["a02_sold"], ach(s.world, "F02")["a02_sold"]])
	return [d, s]


func S(s, fid := "F01") -> Dictionary:
	return s.save_blueprint(fid, null, "K4e " + fid, plan(s.world, [], [], {}, fid))


func u1(w: Dictionary, fid: String) -> int:
	for d in w["devices"]:
		if d["field"] == fid and d["kind"] == "U1":
			return d["id"]
	return 0


## A: rotate the field's U1 in place (a matched real id whose rot changes).
func A(s, fid := "F01") -> Dictionary:
	var d := World.device(s.world, u1(s.world, fid))
	return txn(s, plan(s.world, [], [], {d["id"]: [d["x"], d["y"], (int(d["rot"]) + 1) % 4]}, fid), fid)


# ---------------------------------------------------------------- unit


func case_unit() -> void:
	begin("K4e-unit")
	var w := dual()
	var rc := {"field": "F01", "id": nonce(5), "gen": 1, "sha256": qkey(9)}
	var a := adv(w, {"kind": "blueprint_save", "receipt": {"field": "F01", "id": "x", "gen": 1, "sha256": qkey(9)}})
	eq("malformed receipt refused", [a["ok"], a["reasons"][0]["code"], stage(w)], [false, "BAD_BLUEPRINT_RECEIPT", "idle"])
	a = adv(w, {"kind": "blueprint_save", "receipt": rc})
	eq("idle + S: saved with save_ref, apply_ref null, bit 0", [a["ok"], stage(w), flow(w)["save_ref"], flow(w)["apply_ref"], w["tutorial"]["facts"]["blueprint_fields"]],
		[true, "saved", {"blueprint_id": nonce(5), "gen": 1, "sha256": qkey(9)}, null, 1])
	eq("valid", World.validate(cat, w), [])
	adv(w, {"kind": "blueprint_save", "receipt": {"field": "F01", "id": nonce(6), "gen": 2, "sha256": qkey(10)}})
	eq("saved + new S: new save_ref", flow(w)["save_ref"], {"blueprint_id": nonce(6), "gen": 2, "sha256": qkey(10)})
	# A without nonce / quote key or with before not saved does nothing
	var b0: Dictionary = dual()
	var c0: Dictionary = b0.duplicate(true)
	Progress.advance_candidate(cat, b0, c0, {"kind": "layout_apply", "field": "F01", "moved": [7], "t": c0["t"], "nonce": nonce(1), "quote_key": qkey(1)})
	eq("idle + A: still idle (A03 pending only)", [stage(c0), ach(c0)["a03_pending"]], ["idle", true])
	var b1: Dictionary = w.duplicate(true)
	var c1: Dictionary = w.duplicate(true)
	Progress.advance_candidate(cat, b1, c1, {"kind": "layout_apply", "field": "F01", "moved": [7], "t": c1["t"]})
	eq("A without its nonce / quote key: still saved", stage(c1), "saved")
	Progress.advance_candidate(cat, b1, c1, {"kind": "layout_apply", "field": "F01", "moved": [], "t": c1["t"], "nonce": nonce(1), "quote_key": qkey(1)})
	eq("A with nothing moved: still saved", stage(c1), "saved")
	var b2: Dictionary = w.duplicate(true)
	var c2: Dictionary = w.duplicate(true)
	Progress.advance_candidate(cat, b2, c2, {"kind": "layout_apply", "field": "F01", "moved": [7], "t": c2["t"], "nonce": nonce(1), "quote_key": qkey(1)})
	eq("saved + A: applied with apply_ref", [stage(c2), flow(c2)["apply_ref"]], ["applied", {"nonce": nonce(1), "quote_key": qkey(1), "t": c2["t"]}])
	var c3: Dictionary = c2.duplicate(true)
	adv(c3, {"kind": "blueprint_save", "receipt": {"field": "F01", "id": nonce(8), "gen": 1, "sha256": qkey(8)}})
	eq("applied + new S: chain kept", [stage(c3), flow(c3)["save_ref"]], ["applied", flow(c2)["save_ref"]])
	# E: same step t as the apply is not after it; next step is
	var c4: Dictionary = c2.duplicate(true)
	ftick(c4, {"F01": {"p0": 1, "sold": 1, "income": 5}})
	eq("E with t_end == apply t: still applied", stage(c4), "applied")
	c4["t"] += 1
	ftick(c4, {"F02": {"p0": 1, "sold": 1, "income": 5}})
	eq("other field's sale: still applied", stage(c4), "applied")
	a = ftick(c4, {"F01": {"p0": 1, "sold": 1, "income": 5}})
	eq("E after the apply: sold; F02 enabled + both marks -> TUT-07", [stage(c4), done(c4), a["completed_delta"]], ["sold", true, ["TUT-07"]])
	eq("valid", World.validate(cat, c4), [])
	a = ftick(c4, {"F01": {"p0": 1, "sold": 1, "income": 5}})
	eq("again: no second completion", [a["completed_delta"], c4["tutorial"]["completed"].count("TUT-07")], [[], 1])
	# completion needs F02 enabled and both marks; resume_id on TUT-07 cleared
	var c5: Dictionary = c2.duplicate(true)
	c5["t"] += 1
	ach(c5, "F02")["a02_sold"] = false
	ftick(c5, {"F01": {"p0": 1, "sold": 1, "income": 5}})
	eq("sold but F02 not sold this round: not complete", [stage(c5), done(c5)], ["sold", false])
	c5["tutorial"]["guided"] = true
	c5["tutorial"]["resume_id"] = "TUT-07"
	a = ftick(c5, {"F02": {"p0": 1, "sold": 1, "income": 5}})
	eq("later F02 sale completes from the kept sold; resume cleared", [done(c5), c5["tutorial"]["resume_id"], a["completed_delta"]], [true, null, ["TUT-07"]])
	eq("valid", World.validate(cat, c5), [])


# ---------------------------------------------------------------- T07-C1..C8


func case_c2_ordered() -> void:
	begin("T07-C2 ordered / same t")
	var ds: Array = open_dual("k4e-c2")
	var d: String = ds[0]
	var s = ds[1]
	var g0 := gens_bytes(d)
	var r := S(s)
	eq("S: blueprint saved and recorded", [r["ok"], r["tutorial"], stage(s.world)], [true, "saved", "saved"])
	eq("save_ref is the real receipt", flow(s.world)["save_ref"], {"blueprint_id": r["id"], "gen": r["gen"], "sha256": r["sha256"]})
	ok("the record is one world commit", gens_bytes(d) != g0 and stage(best(d)) == "saved")
	var bs = s.blueprint_store()
	var rd: Dictionary = bs.read("F01", r["id"])
	ok("blueprint readable", rd["ok"], rd)
	var t_s: int = s.world["t"]
	var x := A(s)
	ok("A applied", x["ok"], x.get("reasons"))
	eq("A at the same t: applied with the real nonce / quote key", [s.world["t"], stage(s.world), flow(s.world)["apply_ref"]],
		[t_s, "applied", {"nonce": x["nonce"], "quote_key": x["quote_key"], "t": t_s}])
	eq("no E yet: not complete", done(s.world), false)
	run(s, 1)
	eq("E: sold, TUT-07 complete", [stage(s.world), done(s.world)], ["sold", true])
	run(s, Session.SAVE_EVERY + 1)
	eq("saved", [stage(best(d)), done(best(d))], ["sold", true])
	var z := Progress.sizes(s.world)
	ok("tutorial within 8 KiB", z["tutorial"] <= 8192, z)
	crash(s)


func case_c1_reverse() -> void:
	begin("T07-C1 reverse")
	var ds: Array = open_dual("k4e-c1")
	var s = ds[1]
	var x := A(s)
	ok("A first", x["ok"])
	eq("idle + A: idle", stage(s.world), "idle")
	run(s, 1)
	eq("E: A03 earned, flow idle", [earned(s.world).has("A03"), stage(s.world)], [true, "idle"])
	var r := S(s)
	eq("S after: saved only; both diagnostic bits set", [r["tutorial"], stage(s.world), s.world["tutorial"]["facts"]["blueprint_fields"] & 1, s.world["tutorial"]["facts"]["layout_sale_fields"] & 1],
		["saved", "saved", 1, 1])
	run(s, 5)
	eq("more sales without a new A: not complete", [stage(s.world), done(s.world)], ["saved", false])
	crash(s)


func case_c3_old_causes() -> void:
	begin("T07-C3 old causes")
	var ds: Array = open_dual("k4e-c3")
	var s = ds[1]
	ok("pause F01 (no sale between A and S)", s.submit("paused", ["F01", true])["ok"])
	var x := A(s)
	ok("A with A03 pending", x["ok"] and ach(s.world)["a03_pending"])
	S(s)
	eq("S after A: saved", stage(s.world), "saved")
	ok("resume F01", s.submit("paused", ["F01", false])["ok"])
	run(s, 1)
	eq("E consumes the old A03 pending: A03 earned, flow stays saved, not complete", [earned(s.world).has("A03"), stage(s.world), done(s.world)], [true, "saved", false])
	var rp: Dictionary = s.layout_apply("F01", x["nonce"], x["quote_key"])
	eq("legal L replay of the old apply after S: replayed, still saved", [rp["ok"], rp["replayed"], stage(s.world)], [true, true, "saved"])
	var x2 := A(s)
	ok("new A", x2["ok"])
	eq("new A: applied", stage(s.world), "applied")
	run(s, 1)
	eq("E: sold, complete", [stage(s.world), done(s.world)], ["sold", true])
	crash(s)


func case_c4_bridge() -> void:
	begin("T07-C4 bridge failure")
	var ds: Array = open_dual("k4e-c4")
	var d: String = ds[0]
	var s = ds[1]
	run(s, Session.SAVE_EVERY + 1)
	s.store.fault = {"write": true}
	var r := S(s)
	eq("blueprint saved, record save failed: pending, HALTED, memory and disk idle", [r["ok"], r["tutorial"], s.state, stage(s.world), stage(best(d))],
		[true, "pending", "halted", "idle", "idle"])
	ok("blueprint file usable", s.blueprint_store().read("F01", r["id"])["ok"])
	eq("frozen record candidate: saved", stage(s.pending), "saved")
	for i in 10:
		s.retry()
	eq("10 failing retries: still idle in memory / disk", [stage(s.world), stage(best(d))], ["idle", "idle"])
	s.store.fault = {}
	ok("retry ok", s.retry()["ok"])
	eq("retry: saved only, not complete", [stage(s.world), stage(best(d)), done(s.world)], ["saved", "saved", false])
	settle(s)
	ok("A", A(s)["ok"])
	run(s, 1)
	eq("then A + E: complete", done(s.world), true)
	crash(s)
	# the blueprint save itself fails: no S, nothing written to the world
	begin("T07-C4 blueprint failure")
	ds = open_dual("k4e-c4b")
	d = ds[0]
	s = ds[1]
	var g0 := gens_bytes(d)
	s.blueprint_store().fault = {"write": true}
	r = S(s)
	eq("blueprint not saved: no record, no world write", [r["ok"], r["tutorial"], stage(s.world), gens_bytes(d) == g0], [false, "", "idle", true])
	s.blueprint_store().fault = {}
	crash(s)
	# a blueprint saved without the bridge (crash before the record): reopen does not scan / guess S
	begin("T07-C4 crash before record")
	ds = open_dual("k4e-c4c")
	d = ds[0]
	s = ds[1]
	var bs = BlueprintStore.new(cat, s.store)
	var bp: Dictionary = bs.save("F01", null, "K4e no bridge", plan(s.world))
	ok("blueprint saved outside the bridge", bp["ok"])
	crash(s)
	s = open(d)
	settle(s)
	eq("reopen: still idle (no directory scan)", stage(s.world), "idle")
	ok("A", A(s)["ok"])
	eq("A without a recorded S: idle", stage(s.world), "idle")
	crash(s)


func case_c5_apply_sell_faults() -> void:
	begin("T07-C5 A failure")
	var ds: Array = open_dual("k4e-c5")
	var d: String = ds[0]
	var s = ds[1]
	S(s)
	var c0 := World.coins_uC(s.world)
	s.store.fault = {"write": true}
	var x := A(s)
	eq("A save fault: refused, HALTED, memory saved, frozen applied", [x["ok"], s.state, stage(s.world), stage(s.pending)], [false, "halted", "saved", "applied"])
	s.retry()
	eq("failing retry: still saved", stage(s.world), "saved")
	s.store.fault = {}
	ok("retry ok", s.retry()["ok"])
	eq("retry: applied once, no coin change", [stage(s.world), stage(best(d)), World.coins_uC(s.world) == c0], ["applied", "applied", true])
	settle(s)
	s.store.fault = {"write": true}
	# E on a save point: the selling tick after a pause is a save point only every SAVE_EVERY; force one
	run_until(s, func(): return s.state == "halted", Session.SAVE_EVERY + 5)
	eq("E step save fault: HALTED, memory before E is applied or sold-unsaved; disk applied", [s.state, stage(best(d))], ["halted", "applied"])
	var frozen: Dictionary = s.pending.duplicate(true)
	eq("frozen: sold + complete", [stage(frozen), done(frozen)], ["sold", true])
	s.retry()
	s.store.fault = {}
	ok("retry ok", s.retry()["ok"])
	eq("retry: sold once, complete once", [stage(best(d)), best(d)["tutorial"]["completed"].count("TUT-07"), prog(best(d))], ["sold", 1, prog(frozen)])
	crash(s)


func case_c6_reopen() -> void:
	begin("T07-C6 reopen")
	var ds: Array = open_dual("k4e-c6")
	var d: String = ds[0]
	var s = ds[1]
	var r := S(s)
	var f_saved: Dictionary = flow(s.world).duplicate(true)
	crash(s)
	s = open(d)
	settle(s)
	eq("saved reopened: same row", flow(s.world), f_saved)
	ok("A", A(s)["ok"])
	var f_applied: Dictionary = flow(s.world).duplicate(true)
	var del: Dictionary = s.blueprint_store().delete("F01", r["id"])
	ok("delete the blueprint", del["ok"], del)
	crash(s)
	wall = int(best(d)["wall_consumed_ms"])
	s = open(d)
	eq("applied reopened (blueprint deleted): same row", flow(s.world), f_applied)
	run(s, 1)
	eq("E after reopen, no new save needed: complete", [stage(s.world), done(s.world)], ["sold", true])
	crash(s)
	# sold before F02 is enabled: completion later when the dual condition holds, across a reopen
	begin("T07-C6 sold then F02")
	var w := unlocked()
	d = seed_dir("k4e-c6b", w)
	s = open(d)
	S(s)
	ok("A", A(s)["ok"])
	run(s, 1)
	eq("F01 sold, F02 not enabled: not complete", [stage(s.world), done(s.world)], ["sold", false])
	run(s, Session.SAVE_EVERY + 1)
	crash(s)
	s = open(d)
	eq("sold reopened", stage(s.world), "sold")
	ok("enable F02 (paid)", s.submit("enable_field", ["F02"])["ok"])
	var rc = JSON.parse_string(FileAccess.get_file_as_string(Catalog.DEFAULT_DIR.path_join("reference-cases.json")))
	for b in rc["bootstrap_other_fields"]["F02"]:
		s.submit("build", ["F02", b["kind"], int(b["anchor"][0]), int(b["anchor"][1]), int(b["rotation"])])
	run(s, 1)
	eq("both fields sold now: complete from the kept sold row", [done(s.world), stage(s.world)], [true, "sold"])
	crash(s)


func case_c7_new_round() -> void:
	begin("T07-C7 new round")
	var ds: Array = open_dual("k4e-c7")
	var s = ds[1]
	S(s)
	ok("A", A(s)["ok"])
	var r0: int = s.world["round_index"]
	ok("new round", s.new_round()["ok"])
	var all_idle: bool = s.world["tutorial"]["facts"]["layout_flow"].all(func(e): return e["stage"] == "idle" and e["round_index"] == r0 + 1 and e["save_ref"] == null and e["apply_ref"] == null)
	eq("all six rows new round / idle / null / null", all_idle, true)
	run(s, 3)
	eq("new round, E only: not complete", done(s.world), false)
	crash(s)
	begin("T07-C7 failed new round")
	ds = open_dual("k4e-c7b")
	var d: String = ds[0]
	s = ds[1]
	S(s)
	s.store.fault = {"write": true}
	var nr: Dictionary = s.new_round()
	eq("failed new round: HALTED, old round's saved kept", [nr["ok"], s.state, stage(s.world)], [false, "halted", "saved"])
	s.store.fault = {}
	ok("retry ok", s.retry()["ok"])
	eq("retry: new round, idle", [s.world["round_index"], stage(s.world), stage(best(d))], [best(d)["round_index"], "idle", "idle"])
	crash(s)
	# completed history kept across the new round, no second completion
	begin("T07-C7 history")
	ds = open_dual("k4e-c7c")
	s = ds[1]
	S(s)
	A(s)
	run(s, 1)
	ok("complete", done(s.world))
	ok("new round", s.new_round()["ok"])
	eq("completed kept", s.world["tutorial"]["completed"].count("TUT-07"), 1)
	crash(s)


func case_c8_fields_invalid() -> void:
	begin("T07-C8 fields")
	var ds: Array = open_dual("k4e-c8")
	var s = ds[1]
	S(s, "F01")
	var x := A(s, "F02")
	ok("A on F02", x["ok"], x.get("reasons"))
	eq("F01 S + F02 A: F01 saved, F02 idle", [stage(s.world, "F01"), stage(s.world, "F02")], ["saved", "idle"])
	run(s, 2)
	eq("F02 E: no chain anywhere", [stage(s.world, "F01"), stage(s.world, "F02"), done(s.world)], ["saved", "idle", false])
	crash(s)
	begin("T07-C8 invalid operations")
	ds = open_dual("k4e-c8b")
	s = ds[1]
	S(s)
	var xb := txn(s, plan(s.world, [], [tg("C1", 9, 8), tg("C1", 9, 9)]))
	ok("pure buy (two coolers that the grid does not need)", xb["ok"], xb.get("reasons"))
	eq("pure buy: saved", stage(s.world), "saved")
	var bought: Array = xb["receipt"]["result"]["bought"] if xb["ok"] else [0, 0]
	ok("pure delete", txn(s, plan(s.world, [bought[0]]))["ok"])
	eq("pure delete: saved", stage(s.world), "saved")
	txn(s, plan(s.world))
	eq("identical: saved", stage(s.world), "saved")
	var items := rot_u1(s.world)
	var q: Dictionary = s.layout_quote("F01", items)
	var iss: Dictionary = s.layout_issue_nonce("F01", items, q["quote_key"])
	eq("quote / issue only: saved", [iss["ok"], stage(s.world)], [true, "saved"])
	var rr: Dictionary = s.layout_apply("F01", iss["nonce"], qkey(77))
	eq("refused apply: saved", [rr["ok"], stage(s.world)], [false, "saved"])
	s.layout_drop_nonce(iss["nonce"])
	var sid: int = bought[1]
	var sq: Dictionary = s.sell_quote("F01", sid)
	var si: Dictionary = s.sell_issue_nonce("F01", sid, sq["quote"]["quote_key"])
	eq("single sale: saved", [s.sell_apply("F01", sid, si["nonce"], sq["quote"]["quote_key"])["ok"], stage(s.world)], [true, "saved"])
	run(s, 2)
	eq("sales after only invalid operations: saved, not complete", [stage(s.world), done(s.world)], ["saved", false])
	# applied + new S / same S: chain kept; E consumed once
	ok("A", A(s)["ok"])
	var f1: Dictionary = flow(s.world).duplicate(true)
	var r2 := S(s)
	eq("applied + new S: no change, nothing written", [r2["tutorial"], flow(s.world)], ["same", f1])
	run(s, 1)
	eq("E: sold", stage(s.world), "sold")
	var f2: Dictionary = flow(s.world).duplicate(true)
	run(s, 2)
	eq("more E: row unchanged", flow(s.world), f2)
	crash(s)


func case_queued_record() -> void:
	begin("K4e-queued-record")
	var ds: Array = open_dual("k4e-queue")
	var d: String = ds[0]
	var s = ds[1]
	s._begin_online()
	var r1 := S(s)
	var r2 := S(s)
	eq("during a tick job: both blueprints saved, records held", [r1["ok"], r1["tutorial"], r2["ok"], r2["tutorial"]], [true, "queued", true, "queued"])
	eq("one held record", s._queue.filter(func(e): return e["kind"] == "tutorial_save").size(), 1)
	eq("not recorded yet", stage(s.world), "idle")
	s._online_done(s.operating.advance(Session.FAR_US))
	for i in 3:
		s.frame()
	s.take_command_results()
	eq("after the job: recorded once with the newer receipt", [stage(s.world), flow(s.world)["save_ref"]["blueprint_id"], stage(best(d))], ["saved", r2["id"], "saved"])
	crash(s)
	begin("K4e-unrecorded")
	ds = open_dual("k4e-unrec")
	s = ds[1]
	s.store.fault = {"write": true}
	run_until(s, func(): return s.state == "halted", Session.SAVE_EVERY + 5)
	s.store.fault = {}
	var r := S(s)
	eq("HALTED: blueprint saved, not recorded", [r["ok"], r["tutorial"], stage(s.world)], [true, "unrecorded", "idle"])
	crash(s)
