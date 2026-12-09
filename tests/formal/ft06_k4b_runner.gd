extends "res://tests/formal/ft06_k4a_runner.gd"
## FT-06 K4b A03 + K4a P2 #1/#2 (contract v0.2.1 §3.2, §3.3 A03, §4; FT-01 §7; decision 2026-10-21 Q1/Q2).
## Real Catalog, Econ, Layout, BlueprintStore, WorldStore and Session on verified dirs under --scratch.
## BEFORE  every real tick's progress call gets the world as it was before that step (t - 1, carrying the
##         previous step's progress), online, recovery batch and a tick job spanning frames (P2 #2).
## SAVE    A01 / A02 under save faults: online save point, recovery batch and a paid enable_field; the
##         failed candidate is frozen, failing retries change nothing, one successful retry publishes it
##         as frozen (no recount), earned once (P2 #1).
## UNIT    A03 consumption on one step report: t_end > a03_t, same field sells, bit, once, already earned.
## A03     real layout_apply move / rotate -> pending + a03_t; the next real selling tick earns, clears and
##         sets the bit (online and recovery); paused field keeps it; negatives: save_blueprint, preview /
##         issue / drop, buy-only, sell-only, identical, refused, failed save, legal L replay, single sale;
##         new round clears; sell / cancel / later layout keep a legal pending; a second move after earned
##         sets the bit again without a second award.
## Run: Godot --headless --path <worktree> --script tests/formal/ft06_k4b_runner.gd ++ --scratch=<abs> --out=<abs>


## Records each real tick progress call: [before.t, cand.t, before F01 sale_uC, before earned].
class BeforeSession extends "res://src/formal/session/session.gd":
	var calls: Array = []

	func _progress(before: Dictionary, cand: Dictionary, facts: Dictionary) -> bool:
		if facts.get("kind") == "tick":
			var a = before["fields"][0]["ach"]
			calls.append([int(before["t"]), int(cand["t"]), a.get("sale_uC", "legacy"),
				before["achievements"].get("earned", []).duplicate()])
		var ok_: bool = super(before, cand, facts)
		if facts.get("kind") == "tick":
			calls[-1].append(cand["fields"][0]["ach"]["sale_uC"])
			calls[-1].append(cand["achievements"]["earned"].duplicate())
		return ok_


func _initialize() -> void:
	var out := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
		if a.begins_with("--scratch="): scratch = a.substr(10)
	var t0 := Time.get_ticks_msec()
	cur = "K4b-00"
	if not scratch.is_absolute_path():
		ok("absolute scratch", false, scratch)
		_finish(out, t0)
		return
	cat = Catalog.load_dir()["catalog"]
	eco = Econ.load_dir()["eco"]
	case_before()
	case_save_a01()
	case_save_a02()
	case_unit_a03()
	case_real_a03()
	case_a03_negatives()
	case_a03_lifecycle()
	_finish(out, t0)


# ---------------------------------------------------------------- helpers


func open_before(dir: String, budget: int = 1000000000):
	var s = BeforeSession.new()
	s.wall_clock = func(): return wall
	s.mono_clock = func(): return mono
	s.nonce_bytes = func(): return next_bytes()
	s.budget_us = budget
	s.start(PackedStringArray(["--verification-dir=" + dir]))
	return s


## Each call's before is the pre-step world (t - 1) and carries the previous call's resulting progress.
func before_chain(label: String, calls: Array) -> void:
	var bad: Array = []
	for i in calls.size():
		var c: Array = calls[i]
		if c[0] + 1 != c[1]:
			bad.append(["before t", i, c])
		if i > 0 and (c[2] != calls[i - 1][4] or c[3] != calls[i - 1][5]):
			bad.append(["before progress != previous step result", i, c, calls[i - 1]])
	ok(label + ": %d calls" % calls.size(), calls.size() > 0, calls.size())
	eq(label + ": before = pre-step world carrying the previous step's progress", bad, [])


func pend(w: Dictionary, fid := "F01") -> Array:
	var a := ach(w, fid)
	return [a["a03_pending"], a["a03_t"]]


func bits(w: Dictionary) -> int:
	return w["tutorial"]["facts"]["layout_sale_fields"]


func run_until(s, cond: Callable, cap := 60) -> int:
	var n := 0
	while not cond.call() and n < cap:
		run(s, 1)
		n += 1
	return n


## Progress parts of a world (achievements, tutorial, every ach) as canonical text.
func prog(w: Dictionary) -> String:
	return JSON.stringify([w["achievements"], w["tutorial"], w["fields"].map(func(f): return f["ach"])], "", true)


## Rotate U1 #7 in place on F01 (a matched real id whose rot changes).
func rot_u1(w: Dictionary) -> Array:
	var d := World.device(w, 7)
	return plan(w, [], [], {7: [d["x"], d["y"], (int(d["rot"]) + 1) % 4]})


func unlocked() -> Dictionary:
	var w := boot_world(A0)
	w["researched"].append_array(["T1-01", "T1-02", "T2-00"])
	w["researched"].sort()
	w["coins_uC"] = Dec.fmt(10000 * U)
	return w


# ---------------------------------------------------------------- P2 #2 before


func case_before() -> void:
	begin("K4b-before-online")
	var w0 := boot_world(A0)
	ach(w0)["sale_uC"] = "0"
	var d := seed_dir("k4b-before-online", w0)
	var s = open_before(d)
	run(s, 6)
	before_chain("online", s.calls)
	crash(s)
	begin("K4b-before-batch")
	d = seed_dir("k4b-before-batch", w0)
	wall = A0 + 30000
	s = open_before(d, 0)
	settle(s)
	before_chain("batch budget 0", s.calls)
	crash(s)
	begin("K4b-before-span")
	var wx := boot_world(A0)
	wx["coins_uC"] = "0"
	for dv in wx["devices"]:
		if cat.kinds[dv["kind"]]["role"] == "generator":
			dv["status"] = "normal_expired"
			dv["life_ms"] = 0
			dv["expired_t"] = 0
			break
	d = seed_dir("k4b-before-span", wx)
	wall = A0 + 30000
	s = open_before(d, 0)
	var spans := 0
	var f := 0
	while s.state == "recovering" and f < 200000:
		s.frame()
		f += 1
		if s._job_kind == "batch":
			spans += 1
	ok("span: a tick job spanned frames", spans > 0, spans)
	before_chain("span budget 0", s.calls)
	crash(s)
	# the reference chains (ft04 ref / ft05 mref) now pass the pre-step snapshot: same world as Session
	begin("K4b-before-ref")
	d = seed_dir("k4b-before-ref", w0)
	s = open(d)
	var t0: int = s.world["t"]
	run(s, 5)
	var m := oracle(w0, s.world["t"] - t0)
	var c: Dictionary = w0.duplicate(true)
	var op := OperatingStep.new()
	for i in s.world["t"] - t0:
		var b: Dictionary = c.duplicate(true)
		var r: Dictionary = op.step(cat, eco, c)
		Progress.advance_candidate(cat, b, c, {"kind": "tick", "report": r})
	eq("pre-step reference chain = Session progress", prog(c), prog(s.world))
	eq("and = independent oracle sale", sale(c), m["sums"]["F01"])
	crash(s)


# ---------------------------------------------------------------- P2 #1 save / retry


func case_save_a01() -> void:
	begin("K4b-save-online-A01")
	var w0 := boot_world(A0)
	var d := seed_dir("k4b-save-online", w0)
	var s = open(d)
	s.store.fault = {"write": true}
	var n := run_until(s, func(): return s.state == "halted", Session.SAVE_EVERY + 5)
	eq("save point write fault: HALTED", s.state, "halted")
	var frozen: Dictionary = s.pending.duplicate(true)
	eq("frozen candidate carries A01 and the capped sale", [earned(frozen), sale(frozen)], [["A01"], CAP])
	eq("disk has no A01", [earned(best(d)), sale(best(d))], [[], 0])
	var mem_t: int = s.world["t"]
	for i in 10:
		s.retry()
	eq("10 failing retries: pending identical, memory t unchanged, disk unchanged",
		[s.pending == frozen, s.world["t"], earned(best(d))], [true, mem_t, []])
	s.store.fault = {}
	var r: Dictionary = s.retry()
	var disk := best(d)
	ok("retry ok", r["ok"], r)
	eq("retry publishes the frozen progress (no recount) and t", [prog(disk), disk["t"]], [prog(frozen), frozen["t"]])
	eq("earned once", earned(disk), ["A01"])
	note("online frames to halt", n)
	crash(s)
	begin("K4b-save-batch-A01")
	d = seed_dir("k4b-save-batch", w0)
	wall = A0 + 30000
	s = open(d, 1)
	eq("batch partial after C0", s.state, "recovering")
	s.budget_us = 1000000000
	s.store.fault = {"write": true}
	settle(s, 100)
	eq("batch save fault: HALTED", s.state, "halted")
	frozen = s.pending.duplicate(true)
	var o := oracle(w0, frozen["t"] - w0["t"])
	eq("frozen batch progress = oracle once", [sale(frozen), earned(frozen)], [o["sums"]["F01"], ["A01"]])
	eq("disk at C0, no A01", earned(best(d)), [])
	for i in 3:
		s.retry()
	eq("failing retries keep the frozen batch", s.pending == frozen, true)
	s.store.fault = {}
	ok("batch retry ok", s.retry()["ok"])
	disk = best(d)
	eq("batch retry publishes the frozen progress and t", [prog(disk), disk["t"]], [prog(frozen), frozen["t"]])
	settle(s)
	eq("recovery goes on from the published progress = oracle", [sale(s.world), earned(s.world)],
		[oracle(w0, s.world["t"] - w0["t"])["sums"]["F01"], ["A01"]])
	crash(s)


func case_save_a02() -> void:
	begin("K4b-save-A02")
	var base := unlocked()
	var d := seed_dir("k4b-save-a02", base)
	var s = open(d)
	var c0 := World.coins_uC(s.world)
	s.store.fault = {"write": true}
	var r: Dictionary = s.submit("enable_field", ["F02"])
	eq("paid enable with a write fault: refused SAVE_FAILED-like, HALTED, memory F02 off, coins kept",
		[r["ok"], s.state, World.field_rec(s.world, "F02")["enabled"], World.coins_uC(s.world)], [false, "halted", false, c0])
	eq("frozen candidate: F02 on, fee once", [World.field_rec(s.pending, "F02")["enabled"], c0 - World.coins_uC(s.pending)],
		[true, cat.fields["F02"]["activation_C"] * U])
	for i in 3:
		s.retry()
	s.store.fault = {}
	ok("enable retry ok", s.retry()["ok"])
	eq("after retry: F02 on, fee paid once, disk too",
		[World.field_rec(s.world, "F02")["enabled"], c0 - World.coins_uC(s.world), World.field_rec(best(d), "F02")["enabled"]],
		[true, cat.fields["F02"]["activation_C"] * U, true])
	var rc = JSON.parse_string(FileAccess.get_file_as_string(Catalog.DEFAULT_DIR.path_join("reference-cases.json")))
	for b in rc["bootstrap_other_fields"]["F02"]:
		r = s.submit("build", ["F02", b["kind"], int(b["anchor"][0]), int(b["anchor"][1]), int(b["rotation"])])
		if not ok("F02 build " + b["kind"], r["ok"], r.get("reasons")):
			break
	s.store.fault = {"write": true}
	run_until(s, func(): return s.state == "halted", Session.SAVE_EVERY + 5)
	eq("A02 reached in memory, its save point fails: HALTED", s.state, "halted")
	var frozen: Dictionary = s.pending.duplicate(true)
	eq("frozen candidate has A02 and both marks", ["A02" in earned(frozen), ach(frozen)["a02_sold"], ach(frozen, "F02")["a02_sold"]], [true, true, true])
	ok("disk has no A02", not ("A02" in earned(best(d))), earned(best(d)))
	s.store.fault = {}
	ok("retry ok", s.retry()["ok"])
	var disk := best(d)
	eq("retry publishes it as frozen; each id once", [prog(disk), earned(disk)], [prog(frozen), ["A01", "A02"]])
	crash(s)


# ---------------------------------------------------------------- A03 unit


func case_unit_a03() -> void:
	begin("K4b-unit-A03")
	var w := boot_world(A0)
	var t: int = w["t"]
	ach(w)["a03_pending"] = true
	ach(w)["a03_t"] = t
	# a step ending at t_end = a03_t is not after the apply (only constructible synthetically)
	var a := tick(w, {"F01": [true, 10]})
	eq("t_end == a03_t: not consumed", [pend(w), earned(w).has("A03"), bits(w)], [[true, t], false, 0])
	w["t"] = t + 1
	a = tick(w, {"F01": [false, 10]})
	eq("not connected: not consumed", [pend(w), earned(w).has("A03")], [[true, t], false])
	a = tick(w, {"F01": [true, 0]})
	eq("zero income: not consumed", pend(w), [true, t])
	w = two_fields()
	w["t"] = t + 1
	ach(w)["a03_pending"] = true
	ach(w)["a03_t"] = t
	a = tick(w, {"F02": [true, 10]})
	eq("another field sells: F01 mark kept", [pend(w), earned(w).has("A03"), bits(w)], [[true, t], false, 0])
	a = tick(w, {"F01": [true, 10]})
	# F02 sold one step before, so this F01 sale also completes A02 (both marks, F02 enabled)
	eq("same field sells after t: A03 earned, mark cleared, bit 0", [pend(w), earned(w), bits(w), a["earned_delta"]],
		[[false, null], ["A02", "A03"], 1, ["A03", "A02"]])
	eq("valid", World.validate(cat, w), [])
	ach(w, "F02")["a03_pending"] = true
	ach(w, "F02")["a03_t"] = t
	a = tick(w, {"F02": [true, 10]})
	eq("already earned: F02 mark cleared, bit 1 added, no second award", [pend(w, "F02"), earned(w), bits(w), a["earned_delta"]],
		[[false, null], ["A02", "A03"], 3, []])
	eq("valid after", World.validate(cat, w), [])
	# new round clears the mark, keeps earned and resets the facts bits (§4)
	ach(w)["a03_pending"] = true
	ach(w)["a03_t"] = t
	var nr: Dictionary = Commands.new_round(cat, w, int(w["wall_consumed_ms"]) + 1000)["world"]
	a = Progress.advance_candidate(cat, w, nr, {"kind": "new_round"})
	eq("new round: pending false/null, earned kept, bits 0", [a["ok"], pend(nr), earned(nr), bits(nr)], [true, [false, null], ["A02", "A03"], 0])


# ---------------------------------------------------------------- A03 real


func case_real_a03() -> void:
	begin("K4b-A03-online")
	var w0 := boot_world(A0)
	var d := seed_dir("k4b-a03-online", w0)
	var s = open(d)
	var t0: int = s.world["t"]
	var x := txn(s, rot_u1(s.world))
	ok("rotate U1 applied", x["ok"], x.get("reasons"))
	eq("pending + a03_t = apply second, receipt moved [7], no award",
		[pend(s.world), x["receipt"]["result"]["moved"], earned(s.world).has("A03")], [[true, t0], [7], false])
	eq("saved with the apply", pend(best(d)), [true, t0])
	run(s, 1)
	ok("one tick after the apply", s.world["t"] == t0 + 1, s.world["t"])
	eq("next selling tick: A03 earned, pending cleared, F01 bit", [pend(s.world), earned(s.world).has("A03"), bits(s.world) & 1],
		[[false, null], true, 1])
	run(s, Session.SAVE_EVERY + 1)
	eq("saved and reopened", [pend(best(d)), best(d)["achievements"]["earned"].has("A03"), bits(best(d)) & 1], [[false, null], true, 1])
	# a second move after earned: pending again, consumed, no second award
	var e0: Array = earned(s.world).duplicate()
	x = txn(s, rot_u1(s.world))
	ok("second rotate", x["ok"], x.get("reasons"))
	eq("pending again", pend(s.world)[0], true)
	run(s, 1)
	eq("consumed again, earned unchanged", [pend(s.world), earned(s.world), bits(s.world) & 1], [[false, null], e0, 1])
	crash(s)
	# paused field: the mark waits through ticks, consumed on the first selling tick after resuming
	begin("K4b-A03-paused")
	d = seed_dir("k4b-a03-paused", w0)
	s = open(d)
	ok("pause", s.submit("paused", ["F01", true])["ok"])
	t0 = s.world["t"]
	x = txn(s, rot_u1(s.world))
	ok("rotate while paused", x["ok"], x.get("reasons"))
	run(s, 5)
	eq("paused ticks: mark kept, no award", [pend(s.world), earned(s.world).has("A03")], [[true, t0], false])
	ok("unpause", s.submit("paused", ["F01", false])["ok"])
	run(s, 1)
	eq("first selling tick after resume: earned", [pend(s.world)[0], earned(s.world).has("A03")], [false, true])
	crash(s)
	# recovery: a saved pending is consumed by a real recovery batch tick
	begin("K4b-A03-recovery")
	d = seed_dir("k4b-a03-recovery", w0)
	s = open(d)
	t0 = s.world["t"]
	x = txn(s, rot_u1(s.world))
	ok("rotate", x["ok"], x.get("reasons"))
	crash(s)
	wall = int(best(d)["wall_consumed_ms"]) + 20000
	s = open(d, 0)
	settle(s)
	eq("recovery batch consumed the saved mark", [s.state, pend(s.world), earned(s.world).has("A03"), bits(s.world) & 1],
		["ready", [false, null], true, 1])
	eq("disk too", [pend(best(d)), best(d)["achievements"]["earned"].has("A03")], [[false, null], true])
	crash(s)
	# the selling tick's save fails: frozen with A03, retry publishes once
	begin("K4b-A03-save-fault")
	d = seed_dir("k4b-a03-fault", w0)
	s = open(d)
	run(s, Session.SAVE_EVERY + 1)
	x = txn(s, rot_u1(s.world))
	ok("rotate", x["ok"], x.get("reasons"))
	s.store.fault = {"write": true}
	run_until(s, func(): return s.state == "halted", Session.SAVE_EVERY + 5)
	var frozen: Dictionary = s.pending.duplicate(true)
	eq("halted with A03 frozen, disk still pending", [s.state, earned(frozen).has("A03"), pend(best(d))[0]], ["halted", true, true])
	s.store.fault = {}
	ok("retry", s.retry()["ok"])
	eq("retry publishes the frozen A03 once", [prog(best(d)), earned(best(d)).count("A03")], [prog(frozen), 1])
	crash(s)


func case_a03_negatives() -> void:
	var w0 := boot_world(A0)
	begin("K4b-A03-neg")
	var d := seed_dir("k4b-a03-neg", w0)
	var s = open(d)
	var bs = BlueprintStore.new(cat, s.store)
	var g0 := gens_bytes(d)
	var bp: Dictionary = bs.save("F01", null, "K4b move", mixed(s.world))
	eq("save_blueprint: no world write, no mark", [bp["ok"], gens_bytes(d) == g0, pend(s.world)[0]], [true, true, false])
	var items := rot_u1(s.world)
	var q: Dictionary = s.layout_quote("F01", items)
	var iss: Dictionary = s.layout_issue_nonce("F01", items, q["quote_key"])
	eq("preview (quote) and issue: no mark, no write", [q["ok"], iss["ok"], pend(s.world)[0], gens_bytes(d) == g0], [true, true, false, true])
	var dr: Dictionary = s.layout_drop_nonce(iss["nonce"])
	eq("drop (cancel the confirmation): no mark", [dr["ok"], pend(s.world)[0]], [true, false])
	var x := txn(s, plan(s.world, [], [tg("C1", 9, 8)]))
	eq("buy-only applied: no mark", [x["ok"], x["receipt"]["result"]["moved"] if x["ok"] else null, pend(s.world)[0]], [true, [], false])
	x = txn(s, plan(s.world, [non_gen_id(s.world)]))
	eq("sell-only (pure delete) applied: no mark", [x["ok"], x["receipt"]["result"]["moved"] if x["ok"] else null, pend(s.world)[0]], [true, [], false])
	x = txn(s, plan(s.world))
	eq("identical layout: no move line, no mark", [x["receipt"]["result"]["moved"] if x["ok"] else [], pend(s.world)[0]], [[], false])
	note("identical layout result", [x["ok"], codes(x["reasons"])])
	items = rot_u1(s.world)
	q = s.layout_quote("F01", items)
	iss = s.layout_issue_nonce("F01", items, q["quote_key"])
	var rr: Dictionary = s.layout_apply("F01", iss["nonce"], qkey(77))
	eq("refused (wrong confirmed key): no mark", [rr["ok"], pend(s.world)[0]], [false, false])
	s.layout_drop_nonce(iss["nonce"])
	# single sale (sell_apply) never marks
	var sid := non_gen_id(s.world)
	var sq: Dictionary = s.sell_quote("F01", sid)
	var si: Dictionary = s.sell_issue_nonce("F01", sid, sq["quote"]["quote_key"])
	var sr: Dictionary = s.sell_apply("F01", sid, si["nonce"], sq["quote"]["quote_key"])
	eq("single sale: no mark", [sr["ok"], pend(s.world)[0]], [true, false])
	if not sr["ok"]:
		note("single sale refusal", [sid, sq, si, sr["reasons"]])
	run(s, 3)
	eq("ticks after all negatives: no A03", earned(s.world).has("A03"), false)
	crash(s)
	# failed apply (save fault): memory and disk not marked; the frozen candidate is the apply itself
	begin("K4b-A03-failed-apply")
	d = seed_dir("k4b-a03-failed", w0)
	s = open(d)
	s.store.fault = {"write": true}
	x = txn(s, rot_u1(s.world))
	eq("apply save fault: refused, HALTED, memory and disk not pending",
		[x["ok"], s.state, pend(s.world)[0], pend(best(d))[0]], [false, "halted", false, false])
	s.store.fault = {}
	crash(s)
	s = open(d)
	run(s, 3)
	eq("after the failed apply and reopen: no mark, no A03", [pend(s.world)[0], earned(s.world).has("A03")], [false, false])
	crash(s)
	# legal L replay after a new round: receipt replayed, no mark
	begin("K4b-A03-replay")
	d = seed_dir("k4b-a03-replay", w0)
	s = open(d)
	x = txn(s, rot_u1(s.world))
	ok("rotate", x["ok"])
	ok("new round", s.new_round()["ok"])
	eq("new round clears the mark", pend(s.world), [false, null])
	var rp: Dictionary = s.layout_apply("F01", x["nonce"], x["quote_key"])
	eq("legal L replay: replayed, no mark", [rp["ok"], rp["replayed"], pend(s.world)[0]], [true, true, false])
	crash(s)


func case_a03_lifecycle() -> void:
	var w0 := boot_world(A0)
	begin("K4b-A03-keep")
	var d := seed_dir("k4b-a03-keep", w0)
	var s = open(d)
	ok("pause F01", s.submit("paused", ["F01", true])["ok"])
	var t0: int = s.world["t"]
	var x := txn(s, rot_u1(s.world))
	ok("rotate", x["ok"])
	# single sale of another device keeps the pending
	var sid := non_gen_id(s.world)
	var sq: Dictionary = s.sell_quote("F01", sid)
	var si: Dictionary = s.sell_issue_nonce("F01", sid, sq["quote"]["quote_key"])
	ok("single sale", s.sell_apply("F01", sid, si["nonce"], sq["quote"]["quote_key"])["ok"])
	eq("single sale keeps the pending and its t", pend(s.world), [true, t0])
	# cancel (drop) another issued confirmation keeps it
	var items := rot_u1(s.world)
	var q: Dictionary = s.layout_quote("F01", items)
	var iss: Dictionary = s.layout_issue_nonce("F01", items, q["quote_key"])
	s.layout_drop_nonce(iss["nonce"])
	eq("cancel keeps it", pend(s.world), [true, t0])
	# pure delete through a layout keeps it
	run(s, 2)
	x = txn(s, plan(s.world, [non_gen_id(s.world)]))
	ok("sell-only layout", x["ok"], x.get("reasons"))
	eq("pure delete keeps it", pend(s.world), [true, t0])
	# a later move refreshes T (FT-07 behaviour kept)
	var t1: int = s.world["t"]
	x = txn(s, rot_u1(s.world))
	eq("a later move: pending with the later T", pend(s.world), [true, t1])
	crash(s)
	s = open(d)
	eq("saved pending reopened", pend(s.world), [true, t1])
	crash(s)
