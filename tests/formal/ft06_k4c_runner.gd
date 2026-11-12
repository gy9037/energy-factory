extends "res://tests/formal/ft06_k4b_runner.gd"
## FT-06 K4c A04 / A05 / A06 (contract v0.2.1 §3.2, §3.3 A04–A06, §4; FT-01 §7). Real Catalog, Econ,
## OperatingStep, Commands, Layout, WorldStore and Session on verified dirs under --scratch; no UI.
## UNIT  A04 / A05 predicates on one step report: 299 -> 300, 59 -> 60, waste / no generation / stock-only /
##       no research reset, saturation, fields not joined; pause command clears A04 only; A06 rows from a
##       command candidate (manual normal / thermal / cancel), a step report (repaired, out, auto, aid).
## A04/5 real Session online and recovery (budget 0 and max) against an oracle computed from each step's
##       flow report (independent predicate code), 299/300 and 59/60 on real ticks, pause clears A04 with
##       0 ticks, storage-only (generator off) resets A04 and keeps A05, new round 0, save / reopen.
## A06   manual and auto repair -> row -> await_output -> same-id real output -> earned, row removed;
##       repaired but no output (gen off) not earned; first aid never opens a row and drops an old one;
##       thermal / cancel / delete drop the row; move / rotate keep it; no-source repair not counted;
##       save / reopen and recovery batch completion.
## Run: Godot --headless --path <worktree> --script tests/formal/ft06_k4c_runner.gd ++ --scratch=<abs> --out=<abs>


func _initialize() -> void:
	var out := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
		if a.begins_with("--scratch="): scratch = a.substr(10)
	var t0 := Time.get_ticks_msec()
	cur = "K4c-00"
	if not scratch.is_absolute_path():
		ok("absolute scratch", false, scratch)
		_finish(out, t0)
		return
	cat = Catalog.load_dir()["catalog"]
	eco = Econ.load_dir()["eco"]
	case_unit_streaks()
	case_unit_a06()
	case_real_streaks()
	case_storage_only()
	case_real_a06_manual()
	case_real_a06_auto_aid()
	case_a06_drop_keep()
	_finish(out, t0)


# ---------------------------------------------------------------- helpers


## A step report with full per-field flow keys: per[fid] = {p0, gas, sold, research, waste, income, connected}
## and optional heat {ids, out}; extra merged on top (repaired, auto_repairs, first_aid, aid_device).
static func frep(per: Dictionary, extra := {}) -> Dictionary:
	var r := {"ok": true, "errors": [], "fields": [], "repaired": []}
	for fid in per:
		var v: Dictionary = per[fid]
		var o := {"connected": v.get("connected", true), "p0": v.get("p0", 0), "gas": v.get("gas", 0),
			"sold": v.get("sold", 0), "research": v.get("research", 0), "waste": v.get("waste", 0),
			"income_uC": v.get("income", 0)}
		r["fields"].append({"in": {"field": fid}, "out": o, "heat": v.get("heat", {"ids": [], "out": []})})
	r.merge(extra, true)
	return r


func ftick(w: Dictionary, per: Dictionary, extra := {}) -> Dictionary:
	return adv(w, {"kind": "tick", "report": frep(per, extra)})


func streak(w: Dictionary, fid := "F01") -> Array:
	return [ach(w, fid)["a04_streak"], ach(w, fid)["a05_streak"]]


func rows(w: Dictionary, fid := "F01") -> Array:
	return ach(w, fid)["a06"]


## Independent A04 / A05 oracle from n OperatingStep reports (predicates written here, not in Progress).
func streak_oracle(w0: Dictionary, n: int, s04 := 0, s05 := 0) -> Dictionary:
	var w: Dictionary = w0.duplicate(true)
	var op := OperatingStep.new()
	var a4 := s04
	var a5 := s05
	var hit4 := -1
	var hit5 := -1
	for i in n:
		var r: Dictionary = op.step(cat, eco, w)
		if not r["ok"]:
			return {"ok": false}
		for fr in r["fields"]:
			if fr["in"]["field"] != "F01":
				continue
			var o: Dictionary = fr["out"]
			var good4: bool = o["p0"] + o["gas"] > 0 and (o["sold"] > 0 or o["research"] > 0) and o["waste"] == 0
			a4 = mini(300, a4 + 1) if good4 else 0
			var good5: bool = o["income_uC"] > 0 and o["research"] > 0
			a5 = mini(60, a5 + 1) if good5 else 0
			if a4 == 300 and hit4 < 0: hit4 = w["t"]
			if a5 == 60 and hit5 < 0: hit5 = w["t"]
	return {"ok": true, "a04": a4, "a05": a5, "hit4": hit4, "hit5": hit5}


## Boot world whose G1 #1 is a normal-expired generator (life 0) and enough money.
func expired_world(money_C := 10000) -> Dictionary:
	var w := boot_world(A0)
	var g := World.device(w, 1)
	g["status"] = "normal_expired"
	g["life_ms"] = 0
	g["expired_t"] = 0
	w["coins_uC"] = Dec.fmt(money_C * U)
	return w


func g1(w: Dictionary) -> Dictionary:
	return World.device(w, 1)


## Boot world at research priority: the bootstrap chain sells and researches every step (A05 possible).
func research_world() -> Dictionary:
	return Commands.set_priority(boot_world(A0), "F01", "research")["world"]


## A legal layout that moves / rotates device id (same id) on F01: the first quoted-ok target found.
func move_plan(s, id: int) -> Array:
	var d := World.device(s.world, id)
	for rot in [1, 2, 3, 0]:
		for dy in [0, 1, -1, 2, -2, 3, -3]:
			for dx in [0, 1, -1, 2, -2, 3, -3]:
				if rot == d["rot"] and dx == 0 and dy == 0:
					continue
				var items := plan(s.world, [], [], {id: [d["x"] + dx, d["y"] + dy, rot]})
				var q: Dictionary = s.layout_quote("F01", items)
				if q["ok"] and q["issues"].is_empty() and q["funding"]["ok"]:
					return items
	return []


# ---------------------------------------------------------------- unit


func case_unit_streaks() -> void:
	begin("K4c-unit-A04-A05")
	var good := {"p0": 24, "sold": 18, "research": 6, "waste": 0, "income": 900000}
	var w := boot_world(A0)
	ach(w)["a04_streak"] = 298
	ach(w)["a05_streak"] = 58
	var a := ftick(w, {"F01": good})
	eq("298/58 + 1 -> 299/59, nothing earned", [streak(w), a["earned_delta"].filter(func(x): return x in ["A04", "A05"])], [[299, 59], []])
	a = ftick(w, {"F01": good})
	eq("299/59 + 1 -> 300/60, A04 A05 earned", [streak(w), earned(w).has("A04"), earned(w).has("A05")], [[300, 60], true, true])
	ok("delta has A04 and A05", "A04" in a["earned_delta"] and "A05" in a["earned_delta"], a["earned_delta"])
	a = ftick(w, {"F01": good})
	eq("saturated, no second delta", [streak(w), a["earned_delta"].has("A04") or a["earned_delta"].has("A05")], [[300, 60], false])
	eq("valid", World.validate(cat, w), [])
	# A04 resets
	for c in [["waste 1", {"p0": 24, "sold": 18, "research": 5, "waste": 1, "income": 900000}],
			["no generation, stock-only sale", {"p0": 0, "sold": 10, "research": 0, "waste": 0, "income": 500000}],
			["generation, nothing delivered", {"p0": 24, "sold": 0, "research": 0, "waste": 24, "income": 0}]]:
		w = boot_world(A0)
		ach(w)["a04_streak"] = 299
		ftick(w, {"F01": c[1]})
		eq("A04 299 -> 0: " + c[0], ach(w)["a04_streak"], 0)
	w = boot_world(A0)
	ach(w)["a04_streak"] = 10
	ftick(w, {"F01": {"p0": 0, "gas": 5, "sold": 5, "research": 0, "waste": 0, "income": 1}})
	eq("gas generation counts as P", ach(w)["a04_streak"], 11)
	ftick(w, {"F01": {"p0": 5, "sold": 0, "research": 5, "waste": 0, "income": 0}})
	eq("research-only use counts for A04", ach(w)["a04_streak"], 12)
	# A05 resets
	w = boot_world(A0)
	ach(w)["a05_streak"] = 59
	ftick(w, {"F01": {"p0": 24, "sold": 24, "research": 0, "waste": 0, "income": 900000}})
	eq("A05 59 -> 0 without research", ach(w)["a05_streak"], 0)
	ach(w)["a05_streak"] = 59
	ftick(w, {"F01": {"p0": 24, "sold": 0, "research": 24, "waste": 0, "income": 0}})
	eq("A05 59 -> 0 without sale", ach(w)["a05_streak"], 0)
	ach(w)["a05_streak"] = 30
	ftick(w, {"F01": {"p0": 0, "sold": 4, "research": 2, "waste": 0, "income": 100}})
	eq("A05 counts a step served from storage only (no generation)", streak(w), [0, 31])
	# fields not joined
	w = two_fields()
	ach(w)["a04_streak"] = 299
	ftick(w, {"F02": good})
	eq("another field's good step does not move F01", [streak(w), streak(w, "F02")], [[299, 0], [1, 1]])
	ftick(w, {"F01": {"p0": 0}, "F02": good})
	eq("F01 reset, F02 continues", [streak(w)[0], streak(w, "F02")[0], earned(w).has("A04")], [0, 2, false])
	# pause command: A04 cleared in the candidate, A05 kept; unpause / other commands do not clear
	w = boot_world(A0)
	ach(w)["a04_streak"] = 250
	ach(w)["a05_streak"] = 40
	var c0: Dictionary = w.duplicate(true)
	World.field_rec(w, "F01")["paused"] = true
	a = Progress.advance_candidate(cat, c0, w, {"kind": "command", "cmd": "paused"})
	eq("pause command: A04 0, A05 kept", [a["ok"], streak(w)], [true, [0, 40]])
	ach(w)["a04_streak"] = 5
	c0 = w.duplicate(true)
	World.field_rec(w, "F01")["paused"] = false
	Progress.advance_candidate(cat, c0, w, {"kind": "command", "cmd": "paused"})
	eq("unpause does not clear", streak(w)[0], 5)
	c0 = w.duplicate(true)
	w["fields"][0]["priority"] = "research" if w["fields"][0]["priority"] != "research" else "sale"
	Progress.advance_candidate(cat, c0, w, {"kind": "command", "cmd": "priority"})
	eq("other command does not clear", streak(w)[0], 5)
	# new round
	w = boot_world(A0)
	ach(w)["a04_streak"] = 299
	ach(w)["a05_streak"] = 59
	var nr: Dictionary = Commands.new_round(cat, w, int(w["wall_consumed_ms"]) + 1000)["world"]
	Progress.advance_candidate(cat, w, nr, {"kind": "new_round"})
	eq("new round: 0 / 0", streak(nr), [0, 0])
	ftick(nr, {"F01": good})
	eq("one tick after the new round = 1, never 300", streak(nr), [1, 1])


func case_unit_a06() -> void:
	begin("K4c-unit-A06")
	var w := expired_world()
	var t: int = w["t"]
	var r: Dictionary = Commands.repair(cat, w, 1, "normal_expired")
	ok("repair command", r["ok"], r["reasons"])
	var c: Dictionary = r["world"]
	var end_t: int = g1(c)["repair"]["end_t"]
	var a := Progress.advance_candidate(cat, w, c, {"kind": "command", "cmd": "repair"})
	eq("manual normal repair opens a manual repairing row", [a["ok"], rows(c)], [true, [[1, t, end_t, "manual", "repairing"]]])
	eq("valid with the row", World.validate(cat, c), [])
	# step report: repaired at the step start -> await_output; no output -> stays
	var w2: Dictionary = c.duplicate(true)
	g1(w2)["repair"] = null
	g1(w2)["status"] = "ok"
	w2["t"] = end_t + 1
	ftick(w2, {"F01": {"heat": {"ids": [1], "out": [0]}}}, {"repaired": [{"id": 1, "kind": "normal"}]})
	eq("finished, no output: await_output, not earned", [rows(w2)[0][4] if rows(w2).size() == 1 else rows(w2), earned(w2).has("A06")], ["await_output", false])
	ftick(w2, {"F01": {"heat": {"ids": [2, 1], "out": [5, 0]}}})
	eq("another id's output does not count", [rows(w2).size(), earned(w2).has("A06")], [1, false])
	a = ftick(w2, {"F01": {"heat": {"ids": [1], "out": [3]}}})
	eq("same id output: A06 earned, row removed", [rows(w2), earned(w2), a["earned_delta"]], [[], ["A06"], ["A06"]])
	# finish and output in the same step
	var w3: Dictionary = c.duplicate(true)
	g1(w3)["repair"] = null
	g1(w3)["status"] = "ok"
	w3["t"] = end_t + 1
	ftick(w3, {"F01": {"heat": {"ids": [1], "out": [7]}}}, {"repaired": [{"id": 1, "kind": "normal"}]})
	eq("finished at the step start and produced in the same step: earned", [rows(w3), earned(w3).has("A06")], [[], true])
	# cancel drops the row
	var cc: Dictionary = Commands.cancel_repair(cat, c, 1)["world"]
	Progress.advance_candidate(cat, c, cc, {"kind": "command", "cmd": "cancel_repair"})
	eq("cancel: row dropped", rows(cc), [])
	# auto source and first aid in a step report
	var wa := expired_world()
	g1(wa)["repair"] = {"kind": "normal", "end_t": wa["t"] + 5, "paid_C": 1}
	ftick(wa, {"F01": {}}, {"auto_repairs": [1]})
	eq("auto repair in the step: auto row", rows(wa), [[1, wa["t"], wa["t"] + 5, "auto", "repairing"]])
	var wf := expired_world()
	g1(wf)["status"] = "ok"
	ach(wf)["a06"] = [[1, 0, 0, "manual", "await_output"]]
	eq("await_output fixture valid", World.validate(cat, wf), [])
	g1(wf)["repair"] = {"kind": "normal", "end_t": wf["t"] + 5, "paid_C": 1}
	ftick(wf, {"F01": {}}, {"first_aid": 1, "aid_device": 1})
	eq("first aid: no row, the old row dropped", rows(wf), [])
	# thermal repair command drops an await_output row and opens none
	var wt := expired_world()
	g1(wt)["status"] = "heat_broken"
	g1(wt)["expired_t"] = 0
	ach(wt)["a06"] = [[1, 0, 0, "manual", "await_output"]]
	eq("heat-broken fixture valid", World.validate(cat, wt), [])
	var rt: Dictionary = Commands.repair(cat, wt, 1, "heat_broken")
	ok("thermal repair", rt["ok"], rt["reasons"])
	Progress.advance_candidate(cat, wt, rt["world"], {"kind": "command", "cmd": "repair"})
	eq("thermal: no row, old row dropped", rows(rt["world"]), [])
	# no-source repair: completes and produces, nothing counted
	var wn := expired_world()
	g1(wn)["status"] = "ok"
	ftick(wn, {"F01": {"heat": {"ids": [1], "out": [9]}}}, {"repaired": [{"id": 1, "kind": "normal"}]})
	eq("repair without a row: not earned", [rows(wn), earned(wn).has("A06")], [[], false])
	# new round clears rows
	var nr: Dictionary = Commands.new_round(cat, c, int(c["wall_consumed_ms"]) + 1000)["world"]
	Progress.advance_candidate(cat, c, nr, {"kind": "new_round"})
	eq("new round: rows cleared", [rows(nr)], [[]])


# ---------------------------------------------------------------- real A04 / A05


func case_real_streaks() -> void:
	begin("K4c-A04-A05-online")
	var w0 := research_world()
	ach(w0)["a04_streak"] = 297
	ach(w0)["a05_streak"] = 57
	var d := seed_dir("k4c-streak-online", w0)
	var s = open(d)
	var t0: int = s.world["t"]
	run(s, 3)
	var n: int = s.world["t"] - t0
	var o := streak_oracle(w0, n, 297, 57)
	eq("online %d ticks = oracle" % n, streak(s.world), [o["a04"], o["a05"]])
	eq("earned per oracle", [earned(s.world).has("A04"), earned(s.world).has("A05")], [o["hit4"] >= 0, o["hit5"] >= 0])
	note("online oracle", o)
	ok("boot chain reaches 300 / 60 here (real 299 -> 300, 59 -> 60)", o["a04"] == 300 and o["a05"] == 60, o)
	run(s, Session.SAVE_EVERY + 1)
	crash(s)
	s = open(d)
	eq("saved and reopened", [earned(s.world).has("A04"), earned(s.world).has("A05")], [o["hit4"] >= 0, o["hit5"] >= 0])
	crash(s)
	# recovery batch at budget 0 and max: same streaks = oracle (one step once across frames)
	begin("K4c-A04-A05-recovery")
	var wb := boot_world(A0)
	ach(wb)["a04_streak"] = 100
	ach(wb)["a05_streak"] = 10
	var lanes := {}
	for b in [["max", 1000000000], ["zero", 0]]:
		d = seed_dir("k4c-streak-rec-" + b[0], wb)
		wall = A0 + 25000
		s = open(d, b[1])
		settle(s)
		var k: int = s.world["t"] - wb["t"]
		o = streak_oracle(wb, k, 100, 10)
		eq("%s: recovery streaks = oracle" % b[0], streak(s.world), [o["a04"], o["a05"]])
		lanes[b[0]] = [s.world["t"], streak(s.world)]
		crash(s)
	eq("budget 0 = max", lanes["zero"], lanes["max"])
	# pause: A04 cleared at once with 0 ticks, A05 kept; resume counts from 0
	begin("K4c-A04-pause")
	var wp := boot_world(A0)
	ach(wp)["a04_streak"] = 250
	ach(wp)["a05_streak"] = 40
	d = seed_dir("k4c-pause", wp)
	s = open(d)
	t0 = s.world["t"]
	ok("pause", s.submit("paused", ["F01", true])["ok"])
	eq("pause command: A04 0 with no tick, A05 kept, saved", [s.world["t"], streak(s.world), streak(best(d))], [t0, [0, 40], [0, 40]])
	ok("resume", s.submit("paused", ["F01", false])["ok"])
	run(s, 2)
	eq("resume: counted again from 0", streak(s.world)[0], s.world["t"] - t0)
	crash(s)
	# new round: 0 / 0, one tick = 1
	begin("K4c-A04-A05-new-round")
	d = seed_dir("k4c-nr", w0)
	s = open(d)
	ok("new round", s.new_round()["ok"])
	eq("new round 0/0", streak(s.world), [0, 0])
	crash(s)


func case_storage_only() -> void:
	# F01 with a full S1, G1 switched off: the step sells / researches only from storage.
	begin("K4c-storage-only")
	var w := research_world()
	w["researched"].append_array(["T1-01", "T1-02", "T2-00"])
	w["researched"].sort()
	var placed := 0
	for y in cat.fields["F01"]["h"]:
		for x in cat.fields["F01"]["w"]:
			if placed == 0 and Commands.placement_reasons(cat, w, "F01", "S1", x, y, 0).is_empty():
				w = Commands.build(cat, w, "F01", "S1", x, y, 0)["world"]
				placed = w["next_device_id"] - 1
	ok("S1 placed", placed > 0, placed)
	var sd := World.device(w, placed)
	# S1 L0 capacity is 600 E (buildings.json); half of it, well inside the cap
	sd["stock_mE"] = 300000
	ach(w)["a04_streak"] = 120
	ach(w)["a05_streak"] = 20
	g1(w)["gen_on"] = false
	var v := World.validate(cat, w)
	eq("storage fixture valid", v, [])
	note("S1 stock_mE", sd["stock_mE"])
	var o := streak_oracle(w, 1, 120, 20)
	var d := seed_dir("k4c-storage", w)
	var s = open(d)
	var t0: int = s.world["t"]
	run(s, 1)
	ok("one tick", s.world["t"] == t0 + 1, s.world["t"])
	eq("storage-only step = oracle", streak(s.world), [o["a04"], o["a05"]])
	eq("generator off: A04 reset to 0", streak(s.world)[0], 0)
	ok("storage served sale and research: A05 continued", o["a05"] == 21, o)
	crash(s)


# ---------------------------------------------------------------- real A06


func case_real_a06_manual() -> void:
	var dur: int = cat.repair_duration_s("G1", false)
	begin("K4c-A06-manual")
	var w0 := expired_world()
	var d := seed_dir("k4c-a06-manual", w0)
	var s = open(d)
	var t0: int = s.world["t"]
	var r: Dictionary = s.submit("repair", [1, "normal_expired"])
	ok("manual repair", r["ok"], r.get("reasons"))
	eq("manual repairing row saved with the command", [rows(s.world), rows(best(d))],
		[[[1, t0, t0 + dur, "manual", "repairing"]], [[1, t0, t0 + dur, "manual", "repairing"]]])
	var n := run_until(s, func(): return earned(s.world).has("A06"), dur + 5)
	eq("after the repair: same-id output earns A06, row removed", [earned(s.world).has("A06"), rows(s.world), g1(s.world)["status"]], [true, [], "ok"])
	note("ticks to A06", n)
	run(s, Session.SAVE_EVERY + 1)
	crash(s)
	s = open(d)
	eq("saved and reopened", [earned(s.world).has("A06"), rows(s.world)], [true, []])
	crash(s)
	# repaired but no output (generator switched off during the repair): await_output, not earned
	begin("K4c-A06-no-output")
	d = seed_dir("k4c-a06-nooutput", w0)
	s = open(d)
	ok("repair", s.submit("repair", [1, "normal_expired"])["ok"])
	ok("switch off during the repair", s.submit("gen_on", [1, false])["ok"])
	run(s, dur + 3)
	eq("repaired, no output: await_output, no A06", [g1(s.world)["status"], g1(s.world)["repair"], rows(s.world).map(func(x): return x[4]), earned(s.world).has("A06")],
		["ok", null, ["await_output"], false])
	run(s, Session.SAVE_EVERY + 1)
	crash(s)
	s = open(d)
	eq("await_output saved and reopened", rows(s.world).map(func(x): return x[4]), ["await_output"])
	# move the generator (same id) keeps the row; then switch on -> output -> A06
	var mp := move_plan(s, 1)
	ok("a legal same-id move of G1 #1 found", not mp.is_empty())
	var x := txn(s, mp)
	ok("move G1 #1", x["ok"], x.get("reasons"))
	eq("same-id move keeps the row", rows(s.world).map(func(y): return [y[0], y[4]]), [[1, "await_output"]])
	ok("switch on", s.submit("gen_on", [1, true])["ok"])
	run(s, 1)
	eq("first output after the move: A06, row removed", [earned(s.world).has("A06"), rows(s.world)], [true, []])
	crash(s)
	# recovery: a saved repairing row completes and produces inside a recovery batch
	begin("K4c-A06-recovery")
	d = seed_dir("k4c-a06-recovery", w0)
	s = open(d)
	ok("repair", s.submit("repair", [1, "normal_expired"])["ok"])
	crash(s)
	wall = int(best(d)["wall_consumed_ms"]) + (dur + 10) * 1000
	s = open(d, 0)
	settle(s)
	eq("recovery batch: completed, produced, A06, row removed, disk too",
		[s.state, earned(s.world).has("A06"), rows(s.world), earned(best(d)).has("A06")], ["ready", true, [], true])
	crash(s)


func case_real_a06_auto_aid() -> void:
	var dur: int = cat.repair_duration_s("G1", false)
	begin("K4c-A06-auto")
	var w := expired_world()
	w["researched"].append_array(["T1-01", "T1-02", "T2-00", "T2-01"])
	w["researched"].sort()
	World.field_rec(w, "F01")["auto_maint"] = true
	var v := World.validate(cat, w)
	eq("auto fixture valid", v, [])
	var d := seed_dir("k4c-a06-auto", w)
	var s = open(d)
	run(s, 1)
	eq("the tick's automatic repair opens an auto row", rows(s.world).map(func(x): return [x[0], x[3], x[4]]), [[1, "auto", "repairing"]])
	run_until(s, func(): return earned(s.world).has("A06"), dur + 5)
	eq("auto repair completed and produced: A06", [earned(s.world).has("A06"), rows(s.world)], [true, []])
	crash(s)
	# first aid: the aid repair never opens a row, completion + output is not A06
	begin("K4c-A06-aid")
	var wa := expired_world(0)
	wa["coins_uC"] = "0"
	ok("aid fixture valid", World.validate(cat, wa).is_empty(), World.validate(cat, wa))
	d = seed_dir("k4c-a06-aid", wa)
	s = open(d)
	run(s, 1)
	var aided: bool = s.world["first_aid_used"] == 1 and g1(s.world)["repair"] != null
	ok("first aid started a repair on G1 #1", aided, [s.world["first_aid_used"], g1(s.world)["repair"]])
	eq("first aid: no row", rows(s.world), [])
	run(s, dur + 5)
	eq("aid repair completed and produced: no A06", [g1(s.world)["status"], earned(s.world).has("A06"), rows(s.world)], ["ok", false, []])
	crash(s)


func case_a06_drop_keep() -> void:
	var w0 := expired_world()
	begin("K4c-A06-cancel")
	var d := seed_dir("k4c-a06-cancel", w0)
	var s = open(d)
	ok("repair", s.submit("repair", [1, "normal_expired"])["ok"])
	ok("cancel", s.submit("cancel_repair", [1])["ok"])
	eq("cancel: row dropped, saved", [rows(s.world), rows(best(d))], [[], []])
	crash(s)
	begin("K4c-A06-delete")
	d = seed_dir("k4c-a06-delete", w0)
	s = open(d)
	ok("repair", s.submit("repair", [1, "normal_expired"])["ok"])
	var x := txn(s, plan(s.world, [1]))
	eq("selling the repairing generator through a layout: applied, row dropped", [x["ok"], rows(s.world)], [true, []])
	if not x["ok"]:
		note("delete refusal", codes(x["reasons"]))
	crash(s)
	begin("K4c-A06-move-repairing")
	d = seed_dir("k4c-a06-move", w0)
	s = open(d)
	var t0: int = s.world["t"]
	ok("repair", s.submit("repair", [1, "normal_expired"])["ok"])
	var r0: Array = rows(s.world).duplicate(true)
	x = txn(s, move_plan(s, 1))
	eq("moving the repairing generator: applied, row unchanged", [x["ok"], rows(s.world)], [true, r0])
	if not x["ok"]:
		note("move refusal", codes(x["reasons"]))
	crash(s)
	# thermal repair on a heat-broken generator with an await_output row: row dropped, no new row
	begin("K4c-A06-thermal")
	var wt := expired_world()
	g1(wt)["status"] = "heat_broken"
	ach(wt)["a06"] = [[1, 0, 0, "manual", "await_output"]]
	ok("thermal fixture valid", World.validate(cat, wt).is_empty(), World.validate(cat, wt))
	d = seed_dir("k4c-a06-thermal", wt)
	s = open(d)
	var r: Dictionary = s.submit("repair", [1, "heat_broken"])
	ok("thermal repair", r["ok"], r.get("reasons"))
	eq("thermal: row dropped, none opened, saved", [rows(s.world), rows(best(d))], [[], []])
	run(s, cat.repair_duration_s("G1", true) + 3)
	ok("switch on after thermal", s.submit("gen_on", [1, true])["ok"] or g1(s.world)["gen_on"])
	run(s, 2)
	eq("thermal repair + output: no A06", earned(s.world).has("A06"), false)
	crash(s)
