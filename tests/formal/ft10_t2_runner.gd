extends "res://tests/formal/ft10_t1b_runner.gd"
## FT-10 T2: TUT-03 / 04 / 05 / 06 / 08 facts and completion (contract v0.2.1 §3.1 facts, §3.2, §4, §5.1, §5.2).
## Real Catalog, Econ, WorldStore, Session on verified dirs under --scratch; the real formal main in a SubViewport
## for the UI cases. Facts only at real truth points; completions only through the K4f saved delta.
## UNIT   Progress predicates on hand-built candidates / reports: each fact's positive and negative edges,
##        isolation (only the three containers change), order / dedupe of completions in one candidate.
## TUT03  real RP production then balance >= 1 RP (rp_seen), real research of T1-01, real upgrade of a chosen
##        device to L1 (upgrade_seen) -> completed; upgrade refused without T1-01; an L1 device already there
##        does not count; RP balance without production does not count; opening the research page is nothing.
## TUT04  real buy_expansion -> land_marks; a refused build, a layout preview, opening the region page, a build in
##        the initial land: nothing; then a real build / move / layout_apply onto the new pack -> completed; a pack
##        bought before (not marked) does not count; bought first and the step opened later still completes.
## TUT05  T2-01 + real auto_maint on -> auto_enabled; real storage stock change -> stock_changed; both ->
##        completed; the switch alone, a stock change alone, auto refused without T2-01, off -> nothing.
## TUT06  two real phases, a real charge and a real discharge, and the explicit H07 / H08 / H12 confirmations ->
##        completed (facts first then help at the seen_help save, or help first then facts at a tick save);
##        missing any one -> not completed.
## TUT08  explicit H14 confirmation -> completed (导览已阅) with only seq / tutorial changed (no coin / RP);
##        opening H14 is nothing; the panel shows 导览已阅 and the tour (22 / 16 / 6, next qualification, 定位);
##        the six 定位 buttons are on-screen (inside the window and the review scroll) and clickable at the
##        bottom of the review, 1280x720 @100 / @150 and 1920x1080 @150 (P3-5; SHOTS too).
## LIFE   unsaved ticks raise nothing, the save once; a failed save HALTED with 10 failing retries, one success;
##        crash before the retry -> new PID without it; new PID no replay; new round clears facts, keeps completed.
##        A failed layout_apply save freezes its nonce / receipt, retries change nothing, one success publishes.
## LEGACY a legacy save's first real command converts it and records the fact; a future save stays blocked.
## RECOV  the offline recovery batch is a tick entry: TUT-05 (switch saved before the gap + real stock change)
##        and TUT-06 (two phases, charge, discharge, H07/H08/H12 read) get their facts in the batch and
##        complete there exactly once (P3-3).
## Run: Godot --headless --path <worktree> --script tests/formal/ft10_t2_runner.gd ++ --scratch=<abs> --out=<abs>

const URP := 1000000
const T2_IDS := ["TUT-03", "TUT-04", "TUT-05", "TUT-06", "TUT-08"]


func _initialize() -> void:
	_run_t2()


func _run_t2() -> void:
	var out := ""
	var job_ := "all"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
		if a.begins_with("--scratch="): scratch = a.substr(10)
		if a.begins_with("--screens="): screens = a.substr(10)
		if a.begins_with("--job="): job_ = a.substr(6)
	var t0 := Time.get_ticks_msec()
	cur = "T2-00"
	if not ok("absolute scratch", scratch.is_absolute_path(), scratch) or not ok("bounded job", job_ in ["all", "shots"], job_):
		_finish(out, t0)
		return
	cat = Catalog.load_dir()["catalog"]
	eco = Econ.load_dir()["eco"]
	await process_frame
	await process_frame
	if job_ == "shots":
		if ok("screens inside output", screens.is_absolute_path() and screens.begins_with(out.get_base_dir() + "/"), screens):
			DirAccess.make_dir_recursive_absolute(screens)
			await case_t2_shots()
			var f := FileAccess.open(out.get_base_dir().path_join("shots.json"), FileAccess.WRITE)
			f.store_string(JSON.stringify(shots, "  "))
			f.close()
	else:
		case_unit_t03()
		case_unit_t04()
		case_unit_t05_t06()
		case_unit_t08_order()
		case_unit_isolation()
		case_t03_real()
		case_t03_negatives()
		case_t04_real()
		case_t04_negatives()
		case_t05_real()
		case_t05_negatives()
		case_t06_real()
		case_t06_negatives()
		case_t08_real()
		case_life_fault()
		case_life_round()
		case_legacy_future()
		case_recovery()
		await case_ui_research_page()
		await case_ui_t08()
		await case_ui_t04_open()
	await unmount_fm()
	_finish(out, t0)


# ---------------------------------------------------------------- helpers


func fa(w: Dictionary) -> Dictionary:
	return w["tutorial"]["facts"]


## A control is on-screen: visible in the tree, inside the window and fully inside clip.
func on_screen(c: Control, clip: Control) -> bool:
	return c.is_visible_in_tree() and Rect2(Vector2.ZERO, Vector2(vp.size)).encloses(c.get_global_rect()) \
		and clip.get_global_rect().encloses(c.get_global_rect())


func comp(w: Dictionary) -> Array:
	return w["tutorial"]["completed"]


## A real-shaped step report: phase, total RP, per field {ch, dis, s_ch[], s_dis[], connected, income}.
static func trep(phase, rp: int, per: Dictionary) -> Dictionary:
	var r := {"ok": true, "errors": [], "income_uC": 0, "rp_uRP": rp, "fields": [], "repaired": []}
	if phase != null:
		r["phase"] = phase
	for fid in per:
		var v: Dictionary = per[fid]
		r["fields"].append({"in": {"field": fid}, "out": {"connected": v.get("connected", false), "income_uC": v.get("income", 0),
			"ch": v.get("ch", 0), "dis": v.get("dis", 0), "s_ch": v.get("s_ch", []), "s_dis": v.get("s_dis", [])}})
	return r


func ttick(w: Dictionary, phase, rp: int, per := {}) -> Dictionary:
	return adv(w, {"kind": "tick", "report": trep(phase, rp, per)})


## A command candidate cmd of before (Commands result), advanced like the Session does.
func cmd_adv(before: Dictionary, res: Dictionary, cmd: String) -> Dictionary:
	ok(cmd + ": command ok", res["ok"], res.get("reasons"))
	var c: Dictionary = res["world"]
	var p := Progress.advance_candidate(cat, before, c, {"kind": "command", "cmd": cmd})
	ok(cmd + ": progress ok", p["ok"], p["reasons"])
	return c


## The first legal placement [x, y, rot] of kind on fid (all cells buildable and free), only cells of zone
## eid when eid != "" (at least one of them in it) or only initial cells when eid == "".
func place(w: Dictionary, kind: String, fid := "F01", eid := "") -> Array:
	var cf: Dictionary = cat.fields[fid]
	for rot in 4:
		for y in cf["h"]:
			for x in cf["w"]:
				if not Commands.placement_reasons(cat, w, fid, kind, x, y, rot).is_empty():
					continue
				var hit := false
				var init := true
				for c in World.placed_cells(cat, kind, x, y, rot):
					var l := World.land(cat, w, fid, c.x, c.y)
					if l["eid"] != "":
						init = false
					if eid != "" and l["eid"] == eid:
						hit = true
				if (eid == "" and init) or (eid != "" and hit):
					return [x, y, rot]
	return []


func researched(w: Dictionary, ids: Array) -> Dictionary:
	for n in ids:
		if not n in w["researched"]:
			w["researched"].append(n)
	w["researched"].sort()
	return w


## Boot world with T1-01 (and money) for land / upgrade fixtures.
func t101_world(money_C := 100000) -> Dictionary:
	var w := researched(boot_world(A0), ["T1-01"])
	w["coins_uC"] = Dec.fmt(money_C * U)
	return w


## Boot world through T2-01 with an S1 on F01 (storage fixtures), money, at operating second t.
func storage_world(t := 0) -> Dictionary:
	var w := researched(boot_world(A0), ["T1-01", "T1-02", "T2-00", "T2-01"])
	w["coins_uC"] = Dec.fmt(100000 * U)
	var p := place(w, "S1")
	w = Commands.build(cat, w, "F01", "S1", p[0], p[1], p[2])["world"]
	w = surplus(w)
	w["t"] = t
	return w


## Two more G1 built on the initial land (real Commands.build, paid): 72 E against the bootstrap's 60 E of sale +
## research requests, so a real step has energy left that the storage takes (probe: one G1 sells all 24 E).
func surplus(w: Dictionary) -> Dictionary:
	for i in 2:
		var p := place(w, "G1")
		w = Commands.build(cat, w, "F01", "G1", p[0], p[1], p[2])["world"]
	return w


func s1(w: Dictionary) -> Dictionary:
	for d in w["devices"]:
		if d["kind"] == "S1":
			return d
	return {}


func dev_of(w: Dictionary, kind: String) -> Dictionary:
	for d in w["devices"]:
		if d["kind"] == kind:
			return d
	return {}


## The T2 steps among the tutorials newly raised (TUT-01 completes on its own in a running boot world).
func done_ids(s) -> Array:
	return s.take_completions()["tutorials"].filter(func(x): return x in T2_IDS)


## Runs ticks until cond (at most cap); the count, -1 when not reached.
func until(s, cond: Callable, cap: int) -> int:
	for i in cap:
		if cond.call():
			return i
		run(s, 1)
	return cap if cond.call() else -1


## Saves memory now through a real command that changes nothing else of interest (priority there and back).
func save_now(s) -> void:
	var p0: String = World.field_rec(s.world, "F01")["priority"]
	var other := "research" if p0 == "sale" else "sale"
	ok("save point (priority)", s.submit("priority", ["F01", other])["ok"] and s.submit("priority", ["F01", p0])["ok"])


# ---------------------------------------------------------------- unit


func case_unit_t03() -> void:
	begin("T2-unit-T03-rp")
	# The candidate is the world after the step (its balance includes the step's RP), as in the Session.
	var w := boot_world(A0)
	w["rp_uRP"] = Dec.fmt(URP - 1)
	ttick(w, 0, 1)
	eq("produced, balance 1 RP - 1 uRP after the step: no rp_seen", fa(w)["rp_seen"], false)
	w["rp_uRP"] = Dec.fmt(URP)
	ttick(w, 0, 1)
	eq("produced 1 uRP, balance exactly 1 RP after the step: rp_seen", fa(w)["rp_seen"], true)
	w = boot_world(A0)
	w["rp_uRP"] = Dec.fmt(URP)
	ttick(w, 0, 0)
	eq("balance 1 RP, nothing produced this step: no rp_seen", fa(w)["rp_seen"], false)
	ttick(w, 0, 5)
	eq("produced and balance >= 1 RP: rp_seen", fa(w)["rp_seen"], true)
	var w2 := boot_world(A0)
	w2["rp_uRP"] = Dec.fmt(500 * URP)
	ttick(w2, 0, 0)
	eq("a large balance without production: no rp_seen", fa(w2)["rp_seen"], false)

	begin("T2-unit-T03-upgrade")
	var b := t101_world()
	var g := dev_of(b, "G1")
	var c := cmd_adv(b, Commands.upgrade(cat, b, g["id"], 0), "upgrade")
	eq("T1-01 researched + real upgrade L0 -> L1: upgrade_seen", [fa(c)["upgrade_seen"], World.device(c, g["id"])["level"]], [true, 1])
	var nb := boot_world(A0)
	var fake: Dictionary = nb.duplicate(true)
	dev_of(fake, "G1")["level"] = 1
	Progress.advance_candidate(cat, nb, fake, {"kind": "command", "cmd": "upgrade"})
	eq("a level change without T1-01 researched before: no upgrade_seen", fa(fake)["upgrade_seen"], false)
	var lb := t101_world()
	dev_of(lb, "G1")["level"] = 1
	var lc := cmd_adv(lb, Commands.set_priority(lb, "F01", "research"), "priority")
	eq("an L1 device already there (old L), another command: no upgrade_seen", fa(lc)["upgrade_seen"], false)
	var ob := t101_world()
	dev_of(ob, "G1")["level"] = 1
	var oc: Dictionary = ob.duplicate(true)
	Progress.advance_candidate(cat, ob, oc, {"kind": "command", "cmd": "upgrade"})
	eq("an upgrade candidate where only an old L1 is present (no level raised): no upgrade_seen", fa(oc)["upgrade_seen"], false)
	var mb := t101_world()
	var mc: Dictionary = mb.duplicate(true)
	dev_of(mc, "G1")["level"] = 1
	Progress.advance_candidate(cat, mb, mc, {"kind": "command", "cmd": "move"})
	eq("a level change in a non-upgrade candidate: no upgrade_seen", fa(mc)["upgrade_seen"], false)
	eq("upgrade alone: TUT-03 not completed", "TUT-03" in comp(c), false)
	c["rp_uRP"] = Dec.fmt(2 * URP)
	c["tutorial"]["guided"] = true
	c["tutorial"]["resume_id"] = "TUT-03"
	var a := ttick(c, 0, 3)
	eq("rp_seen + upgrade_seen: TUT-03, resume cleared, guided kept", [comp(c), a["completed_delta"], c["tutorial"]["resume_id"], c["tutorial"]["guided"]],
		[["TUT-03"], ["TUT-03"], null, true])
	a = ttick(c, 0, 3)
	eq("again: once", [comp(c), a["completed_delta"]], [["TUT-03"], []])


func case_unit_t04() -> void:
	begin("T2-unit-T04")
	var b := t101_world()
	var c := cmd_adv(b, Commands.buy_expansion(cat, b, "F01", "F01-E1"), "buy_expansion")
	eq("real buy: land_marks [F01, F01-E1], not completed", [fa(c)["land_marks"], fa(c)["expanded_used"], "TUT-04" in comp(c)],
		[[["F01", "F01-E1"]], false, false])
	eq("World.validate accepts the mark", World.validate(cat, c), [])
	var p0 := place(c, "C1")
	var c2 := cmd_adv(c, Commands.build(cat, c, "F01", "C1", p0[0], p0[1], p0[2]), "build")
	eq("build on the initial land: not used", fa(c2)["expanded_used"], false)
	var p := place(c2, "C1", "F01", "F01-E1")
	ok("a C1 placement on F01-E1", not p.is_empty(), p)
	var c3 := cmd_adv(c2, Commands.build(cat, c2, "F01", "C1", p[0], p[1], p[2]), "build")
	eq("build onto F01-E1: expanded_used, TUT-04 completed", [fa(c3)["expanded_used"], comp(c3)], [true, ["TUT-04"]])
	# move onto the pack
	var m := cmd_adv(c, Commands.set_priority(c, "F01", "research"), "priority")
	var dm := dev_of(m, "C1")
	var pm := place(m, "C1", "F01", "F01-E1")
	var mv: Dictionary = m.duplicate(true)
	var mvr := Commands.move(cat, mv, dm["id"], dm["x"], dm["y"], dm["rot"], pm[0], pm[1], pm[2])
	var m2 := cmd_adv(m, mvr, "move")
	eq("move onto F01-E1: TUT-04 completed", comp(m2), ["TUT-04"])
	# unchanged devices covering the pack never count (a device already there before the mark)
	var u := t101_world()
	u = Commands.buy_expansion(cat, u, "F01", "F01-E1")["world"]
	var pu := place(u, "C1", "F01", "F01-E1")
	u = Commands.build(cat, u, "F01", "C1", pu[0], pu[1], pu[2])["world"]
	ok("fixture: a C1 on F01-E1 bought / built without facts (no candidate)", fa(u)["land_marks"].is_empty())
	var u2 := cmd_adv(u, Commands.buy_expansion(cat, researched(u, ["T1-02", "T2-00"]), "F01", "F01-E2"), "buy_expansion")
	eq("buy E2 later: only E2 marked (E1 was not this candidate)", fa(u2)["land_marks"], [["F01", "F01-E2"]])
	var u3 := cmd_adv(u2, Commands.set_priority(u2, "F01", "research"), "priority")
	eq("the old C1 on unmarked E1 stays: not used", fa(u3)["expanded_used"], false)
	var pe1 := place(u3, "C1", "F01", "F01-E1")
	var u4 := cmd_adv(u3, Commands.build(cat, u3, "F01", "C1", pe1[0], pe1[1], pe1[2]), "build")
	eq("a new build on unmarked E1 (bought earlier, no fact): not used", fa(u4)["expanded_used"], false)
	# catalog order of marks
	var o := t101_world()
	o = researched(o, ["T1-02", "T2-00"])
	var o1 := cmd_adv(o, Commands.buy_expansion(cat, o, "F01", "F01-E1"), "buy_expansion")
	var o2 := cmd_adv(o1, Commands.buy_expansion(cat, o1, "F01", "F01-E2"), "buy_expansion")
	eq("two buys: catalog order, unique", fa(o2)["land_marks"], [["F01", "F01-E1"], ["F01", "F01-E2"]])
	# layout_apply candidate (Layout.apply calls the entry itself): a new row on the pack
	var la := t101_world()
	var la1 := cmd_adv(la, Commands.buy_expansion(cat, la, "F01", "F01-E1"), "buy_expansion")
	var pl := place(la1, "C1", "F01", "F01-E1")
	var c4: Dictionary = la1.duplicate(true)
	c4["devices"].append(World.new_device(cat, c4["next_device_id"], "C1", "F01", pl[0], pl[1], pl[2]))
	c4["next_device_id"] += 1
	Progress.advance_candidate(cat, la1, c4, {"kind": "layout_apply", "field": "F01", "moved": [], "t": 0, "nonce": "", "quote_key": ""})
	eq("layout_apply candidate with a new row on the pack: TUT-04", comp(c4), ["TUT-04"])
	# a tick never places anything
	var tk: Dictionary = la1.duplicate(true)
	tk["devices"].append(World.new_device(cat, tk["next_device_id"], "C1", "F01", pl[0], pl[1], pl[2]))
	ttick(tk, 0, 0)
	eq("a tick candidate (no placement source): not used", fa(tk)["expanded_used"], false)


func case_unit_t05_t06() -> void:
	begin("T2-unit-T05")
	var b := storage_world()
	var c := cmd_adv(b, Commands.field_switch(cat, b, "F01", "auto_maint", true), "auto_maint")
	eq("T2-01 + auto_maint on: auto_enabled, not completed (no stock change)", [fa(c)["auto_enabled"], comp(c)], [true, []])
	var off := cmd_adv(c, Commands.field_switch(cat, c, "F01", "auto_maint", false), "auto_maint")
	eq("switched off: auto_enabled stays (a real event of this round), still not completed", [fa(off)["auto_enabled"], comp(off)], [true, []])
	var nb := boot_world(A0)
	var nc: Dictionary = nb.duplicate(true)
	World.field_rec(nc, "F01")["auto_maint"] = true
	Progress.advance_candidate(cat, nb, nc, {"kind": "command", "cmd": "auto_maint"})
	eq("auto_maint on without T2-01 (forced candidate): no auto_enabled", fa(nc)["auto_enabled"], false)
	var sc := storage_world()
	ttick(sc, 0, 0, {"F01": {"ch": 0, "dis": 0, "s_ch": [0], "s_dis": [0]}})
	eq("storage unchanged: no stock_changed", fa(sc)["stock_changed"], false)
	ttick(sc, 0, 0, {"F01": {"ch": 3, "dis": 0, "s_ch": [3], "s_dis": [0]}})
	eq("stock change alone: stock_changed, TUT-05 not completed", [fa(sc)["stock_changed"], comp(sc)], [true, []])
	var a := ttick(c, 0, 0, {"F01": {"ch": 0, "dis": 2, "s_ch": [0], "s_dis": [2]}})
	eq("auto_enabled + stock change: TUT-05", [comp(c), a["completed_delta"]], [["TUT-05"], ["TUT-05"]])

	begin("T2-unit-T06")
	var w := storage_world()
	w["tutorial"]["seen_help"] = ["H07", "H08", "H12"]
	ttick(w, 0, 0, {"F01": {"ch": 2, "s_ch": [2], "s_dis": [0]}})
	ttick(w, 0, 0, {"F01": {"dis": 2, "s_ch": [0], "s_dis": [2]}})
	eq("one phase, charge and discharge, help read: not completed", [fa(w)["phase_mask"], fa(w)["charge_seen"], fa(w)["discharge_seen"], "TUT-06" in comp(w)], [1, true, true, false])
	ttick(w, 7, 0)
	eq("a phase outside 0..5 is not counted", fa(w)["phase_mask"], 1)
	ttick(w, null, 0)
	eq("a report without a phase is not counted", fa(w)["phase_mask"], 1)
	var a6 := ttick(w, 3, 0)
	eq("second phase: TUT-06 completed (TUT-05 too: auto off -> no)", [fa(w)["phase_mask"], comp(w), a6["completed_delta"]], [9, ["TUT-06"], ["TUT-06"]])
	var w2 := storage_world()
	w2["tutorial"]["seen_help"] = ["H07", "H08"]
	ttick(w2, 0, 0, {"F01": {"ch": 2, "s_ch": [2], "s_dis": [0]}})
	ttick(w2, 1, 0, {"F01": {"dis": 2, "s_ch": [0], "s_dis": [2]}})
	eq("H12 not confirmed: not completed", [fa(w2)["phase_mask"], "TUT-06" in comp(w2)], [3, false])
	var x := adv(w2, {"kind": "tutorial", "action": "seen_help", "subject": "H12"})
	eq("the H12 confirmation completes it at that candidate", [x["ok"], comp(w2), x["completed_delta"]], [true, ["TUT-06"], ["TUT-06"]])
	var w3 := storage_world()
	w3["tutorial"]["seen_help"] = ["H07", "H08", "H12"]
	ttick(w3, 0, 0, {"F01": {"ch": 2, "s_ch": [2], "s_dis": [0]}})
	ttick(w3, 1, 0)
	eq("no discharge: not completed", "TUT-06" in comp(w3), false)


func case_unit_t08_order() -> void:
	begin("T2-unit-T08")
	var w := boot_world(A0)
	var x := adv(w, {"kind": "tutorial", "action": "seen_help", "subject": "H13"})
	eq("H13: no step", [x["ok"], comp(w)], [true, []])
	for k in ["skip_step", "resume_step"]:
		var y := adv(w, {"kind": "tutorial", "action": k, "subject": "TUT-08"})
		eq(k + " TUT-08: never completes it", [y["ok"], comp(w)], [true, []])
	x = adv(w, {"kind": "tutorial", "action": "seen_help", "subject": "H14"})
	eq("H14 confirmed: TUT-08 completed, resume (TUT-08) cleared, guided kept", [comp(w), x["completed_delta"], w["tutorial"]["resume_id"], w["tutorial"]["guided"]],
		[["TUT-08"], ["TUT-08"], null, true])
	eq("no coins / RP / anything outside tutorial", strip(w) == strip(boot_world(A0)), true)

	begin("T2-unit-order")
	var o := storage_world()
	o["tutorial"]["seen_help"] = ["H07", "H08", "H12", "H14"]
	o["tutorial"]["completed"] = ["TUT-07"]
	var fo: Dictionary = fa(o)
	fo["rp_seen"] = true
	fo["upgrade_seen"] = true
	fo["auto_enabled"] = true
	fo["charge_seen"] = true
	fo["discharge_seen"] = true
	fo["phase_mask"] = 1
	var a := ttick(o, 2, 0, {"F01": {"ch": 1, "s_ch": [1], "s_dis": [0]}})
	eq("one step completing TUT-03 / 05 / 06 / 08 (pre-set facts, H14 read before): fixed order, once",
		[comp(o), a["completed_delta"]], [["TUT-03", "TUT-05", "TUT-06", "TUT-07", "TUT-08"], ["TUT-03", "TUT-05", "TUT-06", "TUT-08"]])
	a = ttick(o, 2, 0, {"F01": {"ch": 1, "s_ch": [1], "s_dis": [0]}})
	eq("the next step: no duplicate", [comp(o).size(), a["completed_delta"]], [5, []])
	eq("World.validate accepts it", World.validate(cat, o), [])


## Every T2 path changes only the three progress containers (no coins / RP / t / devices / land / research).
func case_unit_isolation() -> void:
	begin("T2-unit-isolation")
	var b := t101_world()
	var cands := []
	cands.append(["buy_expansion", b, Commands.buy_expansion(cat, b, "F01", "F01-E1")["world"]])
	cands.append(["upgrade", b, Commands.upgrade(cat, b, dev_of(b, "G1")["id"], 0)["world"]])
	var sb := storage_world()
	cands.append(["auto_maint", sb, Commands.field_switch(cat, sb, "F01", "auto_maint", true)["world"]])
	for e in cands:
		var c: Dictionary = e[2]
		var c0: Dictionary = c.duplicate(true)
		Progress.advance_candidate(cat, e[1], c, {"kind": "command", "cmd": e[0]})
		eq(e[0] + ": only the progress containers changed", strip(c) == strip(c0), true)
	var r := OperatingStep.new()
	var tw := storage_world(355)
	tw["rp_uRP"] = Dec.fmt(5 * URP)
	for i in 8:
		var before: Dictionary = tw.duplicate(true)
		var rep: Dictionary = r.step(cat, eco, tw)
		var t0: Dictionary = tw.duplicate(true)
		Progress.advance_candidate(cat, before, tw, {"kind": "tick", "report": rep})
		ok("tick %d: only the progress containers changed" % i, strip(tw) == strip(t0))
	note("8 real steps over the 359/360 phase edge: facts", fa(tw))
	eq("real steps over the edge: two phases seen (independent: Econ.phase_index of 355 and 362)",
		fa(tw)["phase_mask"], (1 << eco.phase_index(355)) | (1 << eco.phase_index(362)))
	ok("two different phases", eco.phase_index(355) != eco.phase_index(362))


# ---------------------------------------------------------------- TUT-03 real


func case_t03_real() -> void:
	begin("T2-T03-real")
	var w: Dictionary = Commands.set_priority(boot_world(A0), "F01", "research")["world"]
	w["rp_uRP"] = Dec.fmt(119 * URP)
	w["coins_uC"] = Dec.fmt(100000 * U)
	var d := seed_dir("t2-t03", w)
	var s = open(d)
	s.take_completions()
	run(s, 1)
	eq("a real step produced RP, balance >= 1 RP: rp_seen (memory)", [fa(s.world)["rp_seen"], Dec.parse(s.world["rp_uRP"])["v"] > 119 * URP], [true, true])
	var g := dev_of(s.world, "G1")
	eq("upgrade before T1-01: TECH_MISSING, no upgrade_seen", [codes(s.submit("upgrade", [g["id"], 0])["reasons"]), fa(s.world)["upgrade_seen"]], [["TECH_MISSING"], false])
	var n := until(s, func(): return Dec.parse(s.world["rp_uRP"])["v"] >= 120 * URP, 60)
	note("ticks to 120 RP", n)
	var r: Dictionary = s.submit("research", ["T1-01"])
	eq("real research T1-01 (saved): not completed yet", [r["ok"], "T1-01" in s.world["researched"], "TUT-03" in comp(s.world), done_ids(s)], [true, true, false, []])
	var c0 := coins(s.world)
	r = s.submit("upgrade", [g["id"], 0])
	eq("real upgrade of the chosen G1 to L1: TUT-03 completed and saved by that command, raised once",
		[r["ok"], World.device(s.world, g["id"])["level"], "TUT-03" in comp(best(d)), done_ids(s), done_ids(s)], [true, 1, true, ["TUT-03"], []])
	ok("the upgrade fee was paid, nothing granted", coins(s.world) < c0, [coins(s.world), c0])
	eq("only G1 changed level (no neighbour)", s.world["devices"].filter(func(x): return x["level"] > 0).map(func(x): return x["id"]), [g["id"]])
	crash(s)
	s = open(d)
	eq("new PID: completed, no replay", ["TUT-03" in tv(s)["completed"], s.take_completions()["tutorials"]], [true, []])
	crash(s)


func case_t03_negatives() -> void:
	begin("T2-T03-old-L")
	var w := t101_world()
	dev_of(w, "G1")["level"] = 1
	w["rp_uRP"] = Dec.fmt(5 * URP)
	w = Commands.set_priority(w, "F01", "research")["world"]
	var d := seed_dir("t2-t03-oldl", w)
	var s = open(d)
	run(s, 3)
	eq("T1-01 researched, an L1 G1 already there, RP produced: rp_seen only, not completed",
		[fa(s.world)["rp_seen"], fa(s.world)["upgrade_seen"], "TUT-03" in comp(s.world)], [true, false, false])
	ok("other commands do not count", s.submit("priority", ["F01", "sale"])["ok"])
	eq("still not completed", [fa(s.world)["upgrade_seen"], "TUT-03" in comp(best(d))], [false, false])
	var c1 := dev_of(s.world, "C1")
	ok("a real upgrade of another device (C1 L0 -> L1)", s.submit("upgrade", [c1["id"], 0])["ok"])
	eq("then completed", "TUT-03" in comp(best(d)), true)
	crash(s)

	begin("T2-T03-no-production")
	var w2 := t101_world()
	w2["rp_uRP"] = Dec.fmt(300 * URP)
	var rid: int = dev_of(w2, "R1")["id"]
	w2["devices"] = w2["devices"].filter(func(x): return x["id"] != rid)
	d = seed_dir("t2-t03-norp", w2)
	s = open(d)
	run(s, 3)
	ok("upgrade G1", s.submit("upgrade", [dev_of(s.world, "G1")["id"], 0])["ok"])
	eq("300 RP balance, no research unit (no RP produced): no rp_seen, not completed",
		[fa(s.world)["rp_seen"], fa(s.world)["upgrade_seen"], "TUT-03" in comp(s.world), s.world["rp_uRP"]], [false, true, false, Dec.fmt(300 * URP)])
	crash(s)


# ---------------------------------------------------------------- TUT-04 real


func case_t04_real() -> void:
	begin("T2-T04-build")
	var d := seed_dir("t2-t04", t101_world())
	var s = open(d)
	s.take_completions()
	var c0 := coins(s.world)
	ok("real buy_expansion F01-E1", s.submit("buy_expansion", ["F01", "F01-E1"])["ok"])
	eq("land_marks saved with the buy; paid; not completed", [fa(best(d))["land_marks"], coins(s.world) < c0, "TUT-04" in comp(best(d))],
		[[["F01", "F01-E1"]], true, false])
	var p := place(s.world, "C1", "F01", "F01-E1")
	var q: Dictionary = s.layout_quote("F01", plan(s.world, [], [tg("C1", p[0], p[1], p[2])]))
	eq("a layout preview onto the pack: quoted, nothing recorded", [q["ok"], fa(s.world)["expanded_used"]], [true, false])
	var bad: Dictionary = s.submit("build", ["F01", "C1", 0, 0, 0])
	eq("a refused build (out of land): nothing recorded", [bad["ok"], fa(s.world)["expanded_used"]], [false, false])
	var pi := place(s.world, "C1")
	ok("a build on the initial land", s.submit("build", ["F01", "C1", pi[0], pi[1], pi[2]])["ok"])
	eq("not used", fa(s.world)["expanded_used"], false)
	ok("a real build onto F01-E1", s.submit("build", ["F01", "C1", p[0], p[1], p[2]])["ok"])
	eq("expanded_used, TUT-04 completed and saved, raised once", [fa(best(d))["expanded_used"], "TUT-04" in comp(best(d)), done_ids(s), done_ids(s)],
		[true, true, ["TUT-04"], []])
	crash(s)

	begin("T2-T04-layout")
	d = seed_dir("t2-t04-l", t101_world())
	s = open(d)
	ok("buy", s.submit("buy_expansion", ["F01", "F01-E1"])["ok"])
	var c1 := dev_of(s.world, "C1")
	var pm := place(s.world, "C1", "F01", "F01-E1")
	var x := txn(s, plan(s.world, [], [], {c1["id"]: pm}))
	eq("a real layout_apply moving the C1 onto the pack: TUT-04 completed", [x["ok"], "TUT-04" in comp(best(d))], [true, true])
	crash(s)

	begin("T2-T04-move-late-open")
	d = seed_dir("t2-t04-m", t101_world())
	s = open(d)
	ok("buy (guided off, the step never opened)", s.submit("buy_expansion", ["F01", "F01-E1"])["ok"])
	var c := dev_of(s.world, "C1")
	var pmv := place(s.world, "C1", "F01", "F01-E1")
	ok("a real move onto the pack", s.submit("move", [c["id"], c["x"], c["y"], c["rot"], pmv[0], pmv[1], pmv[2]])["ok"])
	eq("completed without the step being open", [tv(s)["guided"], "TUT-04" in tv(s)["completed"]], [false, true])
	eq("opening it later: resume_step says ALREADY_COMPLETE (review only)", codes(sub(s, "resume_step", "TUT-04")["reasons"]), ["TUTORIAL_ALREADY_COMPLETE"])
	crash(s)


func case_t04_negatives() -> void:
	begin("T2-T04-refused-buy")
	var w := t101_world(0)
	var d := seed_dir("t2-t04-nobuy", w)
	var s = open(d)
	var r: Dictionary = s.submit("buy_expansion", ["F01", "F01-E1"])
	eq("a refused buy (COINS_SHORT): no mark", [r["ok"], fa(s.world)["land_marks"]], [false, []])
	crash(s)

	begin("T2-T04-old-pack")
	var w2 := t101_world()
	w2 = Commands.buy_expansion(cat, w2, "F01", "F01-E1")["world"]
	d = seed_dir("t2-t04-old", w2)
	s = open(d)
	var p := place(s.world, "C1", "F01", "F01-E1")
	ok("build on a pack bought without a fact (seeded)", s.submit("build", ["F01", "C1", p[0], p[1], p[2]])["ok"])
	eq("no mark, not completed", [fa(s.world)["land_marks"], fa(s.world)["expanded_used"], "TUT-04" in comp(s.world)], [[], false, false])
	crash(s)


# ---------------------------------------------------------------- TUT-05 real


func case_t05_real() -> void:
	begin("T2-T05-real")
	var d := seed_dir("t2-t05", storage_world())
	var s = open(d)
	s.take_completions()
	var n := until(s, func(): return fa(s.world)["stock_changed"], 120)
	note("ticks to the first real stock change", n)
	eq("a real stock change before the switch: stock_changed, not completed", [n >= 0, "TUT-05" in comp(s.world)], [true, false])
	ok("real auto_maint on", s.submit("auto_maint", ["F01", true])["ok"])
	eq("auto_enabled + stock_changed (same round): TUT-05 completed and saved, raised once",
		[fa(best(d))["auto_enabled"], "TUT-05" in comp(best(d)), done_ids(s), done_ids(s)], [true, true, ["TUT-05"], []])
	crash(s)

	begin("T2-T05-switch-first")
	d = seed_dir("t2-t05b", storage_world())
	s = open(d)
	s.take_completions()
	ok("real auto_maint on (no tick yet)", s.submit("auto_maint", ["F01", true])["ok"])
	eq("the switch alone: not completed", [fa(best(d))["auto_enabled"], fa(best(d))["stock_changed"], "TUT-05" in comp(best(d))], [true, false, false])
	n = until(s, func(): return "TUT-05" in comp(s.world), 120)
	eq("a later real stock change completes it in memory: unsaved, nothing raised", [n >= 0, "TUT-05" in comp(best(d)), done_ids(s)], [true, false, []])
	run_until(s, func(): return "TUT-05" in comp(best(d)), Session.SAVE_EVERY + 5)
	eq("the save raises it once", [done_ids(s), done_ids(s)], [["TUT-05"], []])
	crash(s)


func case_t05_negatives() -> void:
	begin("T2-T05-no-T201")
	var w := researched(boot_world(A0), ["T1-01", "T1-02", "T2-00"])
	w["coins_uC"] = Dec.fmt(100000 * U)
	var p := place(w, "S1")
	w = surplus(Commands.build(cat, w, "F01", "S1", p[0], p[1], p[2])["world"])
	var d := seed_dir("t2-t05-not201", w)
	var s = open(d)
	eq("auto_maint without T2-01: TECH_MISSING, no fact", [codes(s.submit("auto_maint", ["F01", true])["reasons"]), fa(s.world)["auto_enabled"]], [["TECH_MISSING"], false])
	until(s, func(): return fa(s.world)["stock_changed"], 120)
	eq("stock changes alone: not completed", [fa(s.world)["stock_changed"], "TUT-05" in comp(s.world)], [true, false])
	crash(s)

	begin("T2-T05-repair-no-storage")
	var we := expired_world()
	researched(we, ["T1-01", "T1-02", "T2-00", "T2-01"])
	World.field_rec(we, "F01")["auto_maint"] = true
	d = seed_dir("t2-t05-auto-repair", we)
	s = open(d)
	run(s, cat.repair_duration_s("G1", false) + 5)
	eq("auto maint already on (seeded, no switch event) and a real auto repair, no storage: no fact, not completed",
		[fa(s.world)["auto_enabled"], fa(s.world)["stock_changed"], "TUT-05" in comp(s.world), "TUT-02" in comp(s.world)], [false, false, false, true])
	crash(s)


# ---------------------------------------------------------------- TUT-06 real


func case_t06_real() -> void:
	begin("T2-T06-facts-then-help")
	var d := seed_dir("t2-t06", storage_world(350))
	var s = open(d)
	s.take_completions()
	var n := until(s, func(): return fa(s.world)["charge_seen"] and Progress._bits(fa(s.world)["phase_mask"]) >= 2, 120)
	note("ticks to charge + two phases", n)
	eq("real charge and two phases", [fa(s.world)["charge_seen"], Progress._bits(fa(s.world)["phase_mask"]) >= 2], [true, true])
	if not fa(s.world)["discharge_seen"]:
		ok("pause generation (storage still serves)", s.submit("paused", ["F01", true])["ok"])
		n = until(s, func(): return fa(s.world)["discharge_seen"], 60)
		note("ticks to the first real discharge after the pause", n)
	eq("real discharge seen; not completed without the help", [fa(s.world)["discharge_seen"], "TUT-06" in comp(s.world)], [true, false])
	save_now(s)
	done_ids(s)
	for hid in ["H07", "H08"]:
		ok("seen_help " + hid, sub(s, "seen_help", hid)["ok"])
	eq("H07 / H08 only: not completed", "TUT-06" in comp(best(d)), false)
	var b := iso(s)
	ok("seen_help H12", sub(s, "seen_help", "H12")["ok"])
	var a := iso(s)
	eq("the H12 confirmation completes TUT-06 in its save, raised once", ["TUT-06" in comp(best(d)), done_ids(s), done_ids(s)], [true, ["TUT-06"], []])
	eq("that save changed only seq / tutorial (no coins / RP / t)", [diff_keys(b["rest"], a["rest"]), a["coins"], a["rp"], a["t"]], [[], b["coins"], b["rp"], b["t"]])
	crash(s)

	begin("T2-T06-help-then-facts")
	var w := storage_world(350)
	w["tutorial"]["seen_help"] = ["H07", "H08", "H12"]
	d = seed_dir("t2-t06b", w)
	s = open(d)
	s.take_completions()
	eq("pause at once: the seeded storage has no stock and nothing discharged yet", [s1(s.world)["stock_mE"], fa(s.world)["discharge_seen"]], [0, false])
	n = until(s, func(): return fa(s.world)["charge_seen"] and Progress._bits(fa(s.world)["phase_mask"]) >= 2, 120)
	ok("pause generation", s.submit("paused", ["F01", true])["ok"])
	n = until(s, func(): return "TUT-06" in comp(s.world), 60)
	eq("help read first, the facts complete it at a real tick (memory)", [n >= 0, fa(s.world)["discharge_seen"]], [true, true])
	run_until(s, func(): return "TUT-06" in comp(best(d)), Session.SAVE_EVERY + 5)
	eq("saved once", [done_ids(s), done_ids(s)], [["TUT-06"], []])
	crash(s)


func case_t06_negatives() -> void:
	begin("T2-T06-one-phase")
	var w := storage_world(0)
	w["tutorial"]["seen_help"] = ["H07", "H08", "H12"]
	var d := seed_dir("t2-t06-one", w)
	var s = open(d)
	until(s, func(): return fa(s.world)["charge_seen"], 60)
	ok("pause", s.submit("paused", ["F01", true])["ok"])
	until(s, func(): return fa(s.world)["discharge_seen"], 60)
	eq("charge + discharge + help, one phase only (t < 360): not completed",
		[Progress._bits(fa(s.world)["phase_mask"]), fa(s.world)["charge_seen"], fa(s.world)["discharge_seen"], "TUT-06" in comp(s.world), s.world["t"] < 360], [1, true, true, false, true])
	crash(s)

	begin("T2-T06-no-storage")
	var w2 := boot_world(A0)
	w2["t"] = 350
	w2["tutorial"]["seen_help"] = ["H07", "H08", "H12"]
	d = seed_dir("t2-t06-nos", w2)
	s = open(d)
	run(s, 20)
	eq("two phases + help, no storage: no charge / discharge, not completed",
		[Progress._bits(fa(s.world)["phase_mask"]), fa(s.world)["charge_seen"], fa(s.world)["discharge_seen"], "TUT-06" in comp(s.world)], [2, false, false, false])
	crash(s)


# ---------------------------------------------------------------- TUT-08 real


func case_t08_real() -> void:
	begin("T2-T08-real")
	var ds := open_tut("t2-t08", {"guided": true, "resume_id": "TUT-08"})
	var d: String = ds[0]
	var s = ds[1]
	run(s, 2)
	eq("not confirmed: not completed", "TUT-08" in tv(s)["completed"], false)
	var b := iso(s)
	var r: Dictionary = sub(s, "seen_help", "H14")
	var a := iso(s)
	eq("H14 confirmed: TUT-08 completed in that save, resume cleared, raised once",
		[r["ok"], "TUT-08" in comp(best(d)), tv(s)["resume_id"], tv(s)["guided"], done_ids(s), done_ids(s)], [true, true, null, true, ["TUT-08"], []])
	eq("isolation: only seq / tutorial; coins / RP / t / devices / fields / qk / cash unchanged",
		[diff_keys(b["rest"], a["rest"]), a["coins"], a["rp"], a["t"], a["devices"] == b["devices"], a["fields"] == b["fields"], a["qk"], a["cash"] == b["cash"]],
		[[], b["coins"], b["rp"], b["t"], true, true, b["qk"], true])
	eq("R4 after it: guided, next open step", tv(s)["recommended"], "TUT-01" if not "TUT-01" in tv(s)["completed"] else "TUT-02")
	crash(s)
	s = open(d)
	eq("new PID: completed, no replay", ["TUT-08" in tv(s)["completed"], done_ids(s)], [true, []])
	crash(s)


# ---------------------------------------------------------------- lifecycle


func case_life_fault() -> void:
	begin("T2-life-fault")
	var w := t101_world()
	w = Commands.buy_expansion(cat, w, "F01", "F01-E1")["world"]
	w["tutorial"]["facts"]["land_marks"] = [["F01", "F01-E1"]]
	var d := seed_dir("t2-fault", w)
	var s = open(d)
	s.take_completions()
	var p := place(s.world, "C1", "F01", "F01-E1")
	s.store.fault = {"write": true}
	var r: Dictionary = s.submit("build", ["F01", "C1", p[0], p[1], p[2]])
	eq("the completing build's save fails: HALTED, pending has TUT-04, disk / view not, nothing raised",
		[r["ok"], s.state, "TUT-04" in comp(s.pending), "TUT-04" in comp(best(d)), tv(s)["storage_state"], "TUT-04" in tv(s)["completed"], s.take_completions()],
		[false, "halted", true, false, "pending", false, NONE])
	var quiet := true
	for i in 10:
		s.retry()
		quiet = quiet and s.take_completions() == NONE and not "TUT-04" in comp(best(d))
	ok("10 failing retries: nothing saved or raised", quiet)
	s.store.fault = {}
	r = s.retry()
	eq("one successful retry: saved, raised once", [r["ok"], "TUT-04" in comp(best(d)), done_ids(s), done_ids(s)], [true, true, ["TUT-04"], []])
	crash(s)

	begin("T2-life-crash-before-retry")
	d = seed_dir("t2-crash", w)
	s = open(d)
	s.store.fault = {"write": true}
	s.submit("build", ["F01", "C1", p[0], p[1], p[2]])
	eq("failed save", s.state, "halted")
	crash(s)
	s = open(d)
	eq("new PID: the last trusted state (not completed, no device there)", ["TUT-04" in tv(s)["completed"], fa(s.world)["expanded_used"], done_ids(s)], [false, false, []])
	crash(s)

	begin("T2-life-layout-fault")
	d = seed_dir("t2-layout-fault", t101_world())
	s = open(d)
	s.take_completions()
	ok("real buy E1 (the pack is marked)", s.submit("buy_expansion", ["F01", "F01-E1"])["ok"])
	var c1 := dev_of(s.world, "C1")
	var pm := place(s.world, "C1", "F01", "F01-E1")
	var items := plan(s.world, [], [], {c1["id"]: pm})
	var lq: Dictionary = s.layout_quote("F01", items)
	var iss: Dictionary = s.layout_issue_nonce("F01", items, lq["quote_key"])
	eq("layout quote and nonce issued", [lq["ok"], iss["ok"]], [true, true])
	s.store.fault = {"write": true}
	var lr: Dictionary = s.layout_apply("F01", iss["nonce"], lq["quote_key"])
	eq("the applying layout's save fails: SAVE_FAILED, HALTED, TUT-04 pending, nonce frozen, disk unchanged",
		[lr["ok"], codes(lr["reasons"]), s.state, "TUT-04" in comp(s.pending), s.layout_pending.get("nonce"),
		"TUT-04" in comp(best(d)), World.device(best(d), c1["id"])["x"]],
		[false, ["SAVE_FAILED"], "halted", true, iss["nonce"], false, c1["x"]])
	var layout_quiet := true
	for i in 10:
		s.retry()
		layout_quiet = layout_quiet and s.state == "halted" and s.take_completions() == NONE \
			and not "TUT-04" in comp(best(d)) and s.layout_pending.get("nonce") == iss["nonce"]
	eq("10 failing retries: still frozen, nothing saved or raised", layout_quiet, true)
	s.store.fault = {}
	lr = s.retry()
	eq("one successful retry: applied and saved once, TUT-04 raised once, frozen nonce cleared",
		[lr["ok"], s.state, "TUT-04" in comp(best(d)), done_ids(s), done_ids(s), s.layout_pending,
		World.device(best(d), c1["id"])["x"]],
		[true, "ready", true, ["TUT-04"], [], {}, pm[0]])
	crash(s)
	s = open(d)
	eq("new PID: completed, no replay", ["TUT-04" in tv(s)["completed"], done_ids(s)], [true, []])
	crash(s)


func case_life_round() -> void:
	begin("T2-life-new-round")
	var w := t101_world()
	w["tutorial"]["completed"] = ["TUT-03"]
	var d := seed_dir("t2-round", w)
	var s = open(d)
	ok("buy", s.submit("buy_expansion", ["F01", "F01-E1"])["ok"])
	run(s, 2)
	eq("before: a mark and facts of this round", fa(s.world)["land_marks"], [["F01", "F01-E1"]])
	var r: Dictionary = s.new_round()
	eq("new round: facts back to default, completed kept", [r["ok"], fa(s.world) == Progress.default_facts(cat.field_order, s.world["round_index"]), "TUT-03" in tv(s)["completed"]],
		[true, true, true])
	eq("saved like that", [fa(best(d))["land_marks"], fa(best(d))["rp_seen"], "TUT-03" in comp(best(d))], [[], false, true])
	crash(s)


func case_legacy_future() -> void:
	begin("T2-legacy")
	var w := t101_world()
	w["achievements"] = {}
	w["tutorial"] = {}
	for f in w["fields"]:
		f["ach"] = {"a03_pending": false, "a04_streak": 0, "a05_streak": 0}
	var d := seed_dir("t2-legacy", w)
	var s = open(d)
	ok("legacy save opened", Progress.is_legacy(best(d)), Progress.classify(cat, best(d)))
	ok("real buy on the legacy world", s.submit("buy_expansion", ["F01", "F01-E1"])["ok"])
	eq("converted to v1 by that real command, its fact recorded", [Progress.classify(cat, best(d)), fa(best(d))["land_marks"]], ["v1", [["F01", "F01-E1"]]])
	crash(s)

	begin("T2-future")
	var fw := t101_world()
	fw["tutorial"]["v"] = 2
	fw["seq"] = 1
	d = fresh("t2-future")
	write_raw(d, "world-1.json", Codec.envelope_bytes(fw))
	s = open(d)
	var r: Dictionary = s.submit("buy_expansion", ["F01", "F01-E1"])
	eq("future progress: blocked, nothing written", [s.state != "ready", r["ok"], gen_files(d)], [true, false, ["world-1.json"]])
	crash(s)


# ---------------------------------------------------------------- recovery batch


## The offline recovery batch is a real tick entry (Session._batch_run -> _progress): TUT-05's stock
## change and TUT-06's phases / charge / discharge are recorded there from the step reports, and their
## saves raise the steps. Only fixtures: the switch is a real command saved before the gap; help is
## read by explicit seen_help.
func case_recovery() -> void:
	begin("T2-T05-recovery-batch")
	var d := seed_dir("t2-t05-rec", storage_world())
	var s = open(d)
	s.take_completions()
	ok("real auto_maint on before the gap (saved)", s.submit("auto_maint", ["F01", true])["ok"])
	eq("the switch alone is saved, no stock change yet, not completed",
		[fa(best(d))["auto_enabled"], fa(best(d))["stock_changed"], "TUT-05" in comp(best(d))], [true, false, false])
	crash(s)
	wall = int(best(d)["wall_consumed_ms"]) + 1000 * 1000
	s = open(d, 2000)
	eq("reopened recovering for the real offline gap", s.state, "recovering")
	settle(s)
	eq("the recovery batch recorded the real stock change and completed TUT-05 once",
		[s.state, fa(best(d))["auto_enabled"], fa(best(d))["stock_changed"], "TUT-05" in comp(best(d)), done_ids(s)],
		["ready", true, true, true, ["TUT-05"]])
	eq("then nothing", done_ids(s), [])
	crash(s)

	begin("T2-T06-recovery-batch")
	var w := storage_world()
	w["tutorial"]["seen_help"] = ["H07", "H08", "H12"]
	d = seed_dir("t2-t06-rec", w)
	s = open(d)
	s.take_completions()
	crash(s)
	wall = int(best(d)["wall_consumed_ms"]) + 1000 * 1000
	s = open(d, 2000)
	eq("reopened recovering for the real offline gap", s.state, "recovering")
	settle(s)
	var f: Dictionary = fa(best(d))
	eq("the recovery batch recorded two phases, a real charge and discharge, and completed TUT-06 once",
		[s.state, Progress._bits(f["phase_mask"]) >= 2, f["charge_seen"], f["discharge_seen"], "TUT-06" in comp(best(d)), done_ids(s)],
		["ready", true, true, true, true, ["TUT-06"]])
	eq("then nothing", done_ids(s), [])
	crash(s)


# ---------------------------------------------------------------- UI


## Opening the research page / the tutorial / help and quoting never writes a fact.
func case_ui_research_page() -> void:
	begin("T2-ui-research-page")
	var w := t101_world()
	w["rp_uRP"] = Dec.fmt(500 * URP)
	var d := seed_dir("t2-ui-rp", w)
	await mount_fm(d, Vector2i(1280, 720), 100)
	var f0: Dictionary = fa(fm.session.world).duplicate(true)
	var hw: int = fm.session.store.seq_hw
	fm._open_information("research")
	await still_frames(2)
	fm.information.close()
	await still_frames(1)
	fm._open_information("devices")
	await still_frames(2)
	fm.information.close()
	await still_frames(1)
	fm._open_tutorial()
	await still_frames(1)
	fm.tutorial_panel.close()
	await still_frames(1)
	fm.open_help("H05")
	await still_frames(1)
	await press_key(KEY_ESCAPE)
	eq("research / devices page, tutorial, help H05 opened: facts and seq unchanged", [fa(fm.session.world), fm.session.store.seq_hw], [f0, hw])
	await unmount_fm()


func case_ui_t08() -> void:
	begin("T2-ui-T08")
	var d := seed_dir("t2-ui-t08", world_with({"completed": ["TUT-01"], "guided": true, "resume_id": "TUT-08"}))
	await mount_fm(d, Vector2i(1280, 720), 100)
	fm.tutorial_btn.pressed.emit()
	await still_frames(1)
	var p = fm.tutorial_panel
	eq("TUT-08 current, not done", row("TUT-08")["text"].text, "TUT-08 后期导览：当前推荐")
	row("TUT-08")["review"].pressed.emit()
	await still_frames(1)
	eq("review TUT-08: goal + the 导览已阅 note; the tour shown", [p.review_text.text, p.tour_box.visible], [p.GOALS["TUT-08"] + "\n" + p.TOUR_NOTE, true])
	for want in ["22 种设施", "16 个科技节点（已研究 1）", "6 个场地", "F01 平原试验站：已启用；下一扩建 F01-E1：需 T1-01（未研究），492 金币，新增 41 格",
			"F02 河湾工厂：未启用；需 T2-00（未研究），启用费 2000 金币"]:
		ok("tour shows " + want, want in preload("res://src/formal/ui/r3_style.gd").plain(p.tour_text.text), p.tour_text.text)
	eq("one 定位 per field", p.tour_buttons.keys().filter(func(k): return p.tour_buttons[k].visible), ["F01", "F02", "F03", "F04", "F05", "F06"])
	# PM T2 P3-5: the 定位 buttons sit at the end of the review scroll; scroll there and check they are
	# on-screen (fully inside the scroll viewport and the window) and clickable, not just present.
	var sc = p.scroll
	sc.scroll_vertical = int(sc.get_v_scroll_bar().max_value)
	await still_frames(2)
	for fid in ["F01", "F02", "F03", "F04", "F05", "F06"]:
		var b: Button = p.tour_buttons[fid]
		ok("1280x720@100: 定位 %s on-screen at the review bottom and clickable" % fid,
			on_screen(b, sc) and not b.disabled, [b.get_global_rect(), sc.get_global_rect(), b.disabled])
	var c0 := coins(fm.session.world)
	p.help_rows["H14"]["read"].pressed.emit()
	await still_frames(1)
	eq("阅读… opens H14", [fm.help_panel.visible, fm.help_panel.topic], [true, "H14"])
	# FT-10 T2-fix P2-1: the shown H14 body states TUT-08 as a reading confirmation, exactly.
	eq("H14 known-limits line, exact", Array(fm.help_panel.body.text.split("\n")).filter(func(l): return l.begins_with("已知限制")),
		["已知限制：本版本设置仅本次会话有效，不保存；持久化尚未接入。教程按真实经营事件或明确阅读确认判定完成（TUT-06 还需确认已阅读 H07、H08、H12；TUT-08 需确认已阅读本页 H14）。确认已阅读本页只表示“导览已阅”，不代表全部解锁或已掌握。完成历史见“通知历史…”。"])
	eq("opening H14: not completed, nothing saved", ["TUT-08" in tv(fm.session)["completed"], best(d)["seq"]], [false, fm.session.store.seq_hw])
	var bi := iso(fm.session)
	var hw: int = fm.session.store.seq_hw
	fm.help_panel.seen_btn.pressed.emit()
	await still_frames(1)
	var ai := iso(fm.session)
	var v := tv(fm.session)
	eq("标记已阅读 H14: one save; TUT-08 completed, resume cleared, guided kept",
		[fm.session.store.seq_hw, v["seen_help"], "TUT-08" in v["completed"], "TUT-08" in v["saved_completed"], v["resume_id"], v["guided"], fm.notice_label.text],
		[hw + 1, ["H14"], true, true, null, true, "已记录 H14 已阅读（教程进度已保存）"])
	eq("isolation: only seq / tutorial; coins / RP / t / devices / fields / qk / cash unchanged (no free resource)",
		[diff_keys(bi["rest"], ai["rest"]), ai["coins"], ai["rp"], ai["t"], ai["devices"] == bi["devices"], ai["fields"] == bi["fields"], ai["qk"], ai["cash"] == bi["cash"]],
		[[], bi["coins"], bi["rp"], bi["t"], true, true, bi["qk"], true])
	eq("no toast while the modals are open", fm.completion_bar.visible, false)
	eq("no coins granted", coins(fm.session.world), c0)
	await press_key(KEY_ESCAPE)
	eq("Esc closes only help; the panel row says 导览已阅", [fm.help_panel.visible, p.visible, row("TUT-08")["text"].text], [false, true, "TUT-08 后期导览：导览已阅"])
	eq("review title 导览已阅", p.review_title.text, "复看 TUT-08 后期导览（导览已阅）")
	p.tour_buttons["F02"].pressed.emit()
	await still_frames(2)
	eq("定位 F02: the panel closed, region page, focus on the F02 card", [p.visible, fm.information.visible, fm.information.page,
		focus_owner() != null and focus_owner().get_meta("focus_key", "") == "page/region/F02"], [false, true, "region", true])
	ok("定位 result on the notice line", fm.notice_label.text.begins_with("已定位：区域页 · F02"), fm.notice_label.text)
	fm.information.close()
	await still_frames(2)
	ok("the toast names TUT-08 once (shown after the modals closed)", fm.completion_label.text.count("TUT-08 后期导览") == 1, fm.completion_label.text)
	await unmount_fm()


## Opening the region page / the expansion dialog (no purchase) and cancelling records nothing.
func case_ui_t04_open() -> void:
	begin("T2-ui-T04-open")
	var d := seed_dir("t2-ui-t04", t101_world())
	await mount_fm(d, Vector2i(1280, 720), 100)
	var f0: Dictionary = fa(fm.session.world).duplicate(true)
	var hw: int = fm.session.store.seq_hw
	fm._open_information("region")
	await still_frames(2)
	fm.information.close()
	await still_frames(1)
	var q: Dictionary = fm.session.layout_quote("F01", plan(fm.session.world, [], []))
	eq("region page opened, a quote: facts / seq unchanged", [q["ok"], fa(fm.session.world), fm.session.store.seq_hw], [true, f0, hw])
	await unmount_fm()


func case_t2_shots() -> void:
	begin("T2-shots")
	for size_ in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
		for pct in [100, 150]:
			var tag := "t2-%dx%d-%d" % [size_.x, size_.y, pct]
			var d := seed_dir(tag, world_with({"completed": ["TUT-01", "TUT-08"], "seen_help": ["H14"], "guided": true}))
			await mount_fm(d, size_, pct)
			fm.tutorial_btn.pressed.emit()
			await still_frames(1)
			row("TUT-08")["review"].pressed.emit()
			await still_frames(2)
			var p = fm.tutorial_panel
			ok(tag + ": tour visible inside the window", p.tour_box.visible and inside(p.box), p.box.get_global_rect())
			ok(tag + ": TUT-08 row 导览已阅", row("TUT-08")["text"].text.ends_with("导览已阅"), row("TUT-08")["text"].text)
			# PM T2 P3-5: the six 定位 buttons are at the end of the review scroll; at the bottom they must
			# be on-screen (inside the viewport and the scroll clip) and enabled. 1280@100 / @150 included.
			var sc = p.scroll
			sc.scroll_vertical = int(sc.get_v_scroll_bar().max_value)
			await still_frames(2)
			var off: Array = []
			for fid in ["F01", "F02", "F03", "F04", "F05", "F06"]:
				var b: Button = p.tour_buttons[fid]
				if not (on_screen(b, sc) and not b.disabled):
					off.append(fid)
			eq(tag + ": all six 定位 buttons on-screen at the review bottom", off, [])
			ok(tag + ": the last 定位 F06 is on-screen and clickable", on_screen(p.tour_buttons["F06"], sc) and not p.tour_buttons["F06"].disabled,
				p.tour_buttons["F06"].get_global_rect())
			await shot(tag)
			p.tour_buttons["F06"].pressed.emit()
			await still_frames(2)
			eq(tag + ": pressing the on-screen F06 定位 closes the review and opens the region page on F06",
				[p.visible, fm.information.visible, fm.information.page,
					focus_owner() != null and focus_owner().get_meta("focus_key", "") == "page/region/F06"],
				[false, true, "region", true])
			await unmount_fm()
