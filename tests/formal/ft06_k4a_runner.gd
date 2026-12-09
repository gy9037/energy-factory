extends "res://tests/formal/ft06_progress_runner.gd"
## FT-06 K4a A01 / A02 (contract v0.2.1 §3.2, §3.3, §4; FT-01 §7). Real Catalog, Econ, OperatingStep,
## WorldStore and Session on verified dirs under --scratch; no UI, no notifications, no A03–A06.
## UNIT  Progress.advance_candidate on one step report: 999998/999999 -> 1000000, saturation, earned once
##       and in id order, not connected / zero income / first aid / RP / refund-only report adds nothing,
##       fields never added together, missing or failed report refused, command and new round (§4).
## A01   real Session online ticks against an independent oracle (per-field connected income summed and
##       capped), unsaved earned lost on crash and kept after the save point, a paused field and frames
##       without time add nothing, a single sale (refund) adds nothing, recovery batch continues the
##       saved round total at budget 0 and max alike.
## ONCE  _progress is called exactly once per real tick (online, recovery batch, a tick job spanning frames).
## A02   real paid enable_field + F02 chain: both fields sell -> A02; unlocked-only, unaffordable enable,
##       or only one field selling -> not earned; a new round clears both marks and keeps earned.
## Run: Godot --headless --path <worktree> --script tests/formal/ft06_k4a_runner.gd ++ --scratch=<abs> --out=<abs>

const CAP := 1000000


## Counts the real per-step progress calls (facts.kind tick) and the t of each candidate.
class CountingSession extends "res://src/formal/session/session.gd":
	var tick_ts: Array = []

	func _progress(before: Dictionary, cand: Dictionary, facts: Dictionary) -> bool:
		if facts.get("kind") == "tick":
			tick_ts.append(int(cand["t"]))
		return super(before, cand, facts)


func _initialize() -> void:
	var out := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
		if a.begins_with("--scratch="): scratch = a.substr(10)
	var t0 := Time.get_ticks_msec()
	cur = "K4a-00"
	if not scratch.is_absolute_path():
		ok("absolute scratch", false, scratch)
		_finish(out, t0)
		return
	cat = Catalog.load_dir()["catalog"]
	eco = Econ.load_dir()["eco"]
	case_unit_a01()
	case_unit_a02()
	case_online_a01()
	case_recovery_a01()
	case_once()
	case_real_a02()
	_finish(out, t0)


# ---------------------------------------------------------------- helpers


## One step report: {fid: [connected, income_uC]} plus extra top-level keys.
static func rep(per: Dictionary, extra := {}) -> Dictionary:
	var r := {"ok": true, "errors": [], "income_uC": 0, "rp_uRP": 0, "fields": []}
	for fid in per:
		r["fields"].append({"in": {"field": fid}, "out": {"connected": per[fid][0], "income_uC": per[fid][1]}})
		r["income_uC"] += per[fid][1]
	r.merge(extra, true)
	return r


func adv(w: Dictionary, facts: Dictionary) -> Dictionary:
	var before: Dictionary = w.duplicate(true)
	return Progress.advance_candidate(cat, before, w, facts)


func tick(w: Dictionary, per: Dictionary, extra := {}) -> Dictionary:
	return adv(w, {"kind": "tick", "report": rep(per, extra)})


func sale(w: Dictionary, fid := "F01") -> int:
	return Dec.parse(ach(w, fid)["sale_uC"])["v"]


func earned(w: Dictionary) -> Array:
	return w["achievements"]["earned"]


## A v1 boot world with F02 enabled directly (unit fixtures only; the real path is case_real_a02).
func two_fields() -> Dictionary:
	var w := boot_world(A0)
	World.field_rec(w, "F02")["enabled"] = true
	return w


## Independent oracle: n OperatingStep steps on a copy, per field the connected income summed and capped,
## and the first step t at which F01 reached the cap (-1 none). No Progress code.
func oracle(w0: Dictionary, n: int, start := {}) -> Dictionary:
	var w: Dictionary = w0.duplicate(true)
	var op := OperatingStep.new()
	var sums := start.duplicate()
	var sold := {}
	var a01_t := -1
	for i in n:
		var r: Dictionary = op.step(cat, eco, w)
		if not r["ok"]:
			return {"ok": false, "errors": r["errors"]}
		for fr in r["fields"]:
			var fid: String = fr["in"]["field"]
			if fr["out"]["connected"] and fr["out"]["income_uC"] > 0:
				sums[fid] = mini(CAP, sums.get(fid, 0) + fr["out"]["income_uC"])
				sold[fid] = true
				if fid == "F01" and sums[fid] == CAP and a01_t < 0:
					a01_t = w["t"]
	return {"ok": true, "t": w["t"], "sums": sums, "sold": sold, "a01_t": a01_t}


func open_counting(dir: String, budget: int = 1000000000):
	var s = CountingSession.new()
	s.wall_clock = func(): return wall
	s.mono_clock = func(): return mono
	s.nonce_bytes = func(): return next_bytes()
	s.budget_us = budget
	s.start(PackedStringArray(["--verification-dir=" + dir]))
	return s


# ---------------------------------------------------------------- cases


func case_unit_a01() -> void:
	begin("K4a-unit-A01")
	var w := boot_world(A0)
	ach(w)["sale_uC"] = "999998"
	var a := tick(w, {"F01": [true, 1]})
	eq("999998 + 1 -> 999999, not earned", [a["ok"], sale(w), earned(w), a["earned_delta"]], [true, 999999, [], []])
	a = tick(w, {"F01": [true, 1]})
	eq("999999 + 1 -> 1000000 earned A01", [a["ok"], sale(w), earned(w), a["earned_delta"]], [true, CAP, ["A01"], ["A01"]])
	a = tick(w, {"F01": [true, 5]})
	eq("saturated, earned once (no second delta)", [sale(w), earned(w), a["earned_delta"]], [CAP, ["A01"], []])
	eq("saturated world validates", World.validate(cat, w), [])
	w = boot_world(A0)
	a = tick(w, {"F01": [true, 1500000]})
	eq("one step above the cap saturates and earns", [sale(w), earned(w), a["earned_delta"]], [CAP, ["A01"], ["A01"]])
	# not counted
	w = boot_world(A0)
	ach(w)["sale_uC"] = "999999"
	tick(w, {"F01": [false, 7]})
	eq("not connected (four segments incomplete) adds nothing", [sale(w), ach(w)["a02_sold"], earned(w)], [999999, false, []])
	tick(w, {"F01": [true, 0]})
	eq("connected, zero income adds nothing", [sale(w), ach(w)["a02_sold"], earned(w)], [999999, false, []])
	tick(w, {"F01": [true, 0]}, {"first_aid": 1, "aid_grant_uC": 5000000, "aid_device": 1})
	eq("first aid grant adds nothing", [sale(w), earned(w)], [999999, []])
	tick(w, {"F01": [true, 0]}, {"rp_uRP": 9000000})
	eq("RP adds nothing", [sale(w), earned(w)], [999999, []])
	var c0: Dictionary = w.duplicate(true)
	w["coins_uC"] = Dec.fmt(World.coins_uC(w) + 3 * U)
	a = adv(w, {"kind": "command", "cmd": "sell"})
	eq("a command with coins in (refund) adds nothing", [a["ok"], ach(w), earned(w)], [true, ach(c0), []])
	# fields are not added together
	w = two_fields()
	tick(w, {"F01": [true, 600000], "F02": [true, 600000]})
	eq("F01 600000 + F02 600000: no A01", [sale(w, "F01"), sale(w, "F02"), earned(w)], [600000, 600000, ["A02"]])
	tick(w, {"F02": [true, 400000]})
	eq("F02 alone reaches the cap: A01", [sale(w, "F01"), sale(w, "F02"), earned(w)], [600000, CAP, ["A01", "A02"]])
	# report required
	w = boot_world(A0)
	var w0: Dictionary = w.duplicate(true)
	a = adv(w, {"kind": "tick"})
	eq("tick without report refused", [a["ok"], a["reasons"][0]["code"], w == w0], [false, "TICK_REPORT_MISSING", true])
	a = adv(w, {"kind": "tick", "report": {"ok": false, "fields": []}})
	eq("failed step report refused", [a["ok"], a["reasons"][0]["code"]], [false, "TICK_REPORT_MISSING"])
	# legacy candidate: normalized to 0 first, then counted (old counts never inferred)
	w = legacy(boot_world(A0))
	a = tick(w, {"F01": [true, 250000]})
	eq("legacy -> v1 then counted from 0", [a["ok"], Progress.classify(cat, w), sale(w), earned(w)], [true, "v1", 250000, []])
	# new round: unfinished round basis cleared, earned kept
	w = two_fields()
	tick(w, {"F01": [true, CAP], "F02": [true, 5]})
	eq("before new round", [earned(w), sale(w, "F02"), ach(w, "F02")["a02_sold"]], [["A01", "A02"], 5, true])
	var nr: Dictionary = Commands.new_round(cat, w, int(w["wall_consumed_ms"]) + 1000)["world"]
	a = Progress.advance_candidate(cat, w, nr, {"kind": "new_round"})
	var cleared := true
	for f in nr["fields"]:
		cleared = cleared and f["ach"]["sale_uC"] == "0" and f["ach"]["a02_sold"] == false and f["ach"]["round_index"] == nr["round_index"]
	eq("new round clears sale_uC / a02_sold, keeps earned", [a["ok"], cleared, earned(nr)], [true, true, ["A01", "A02"]])


func case_unit_a02() -> void:
	begin("K4a-unit-A02")
	var w := boot_world(A0)
	tick(w, {"F01": [true, 10], "F02": [true, 10]})
	eq("F02 not enabled: both marks but no A02", [ach(w)["a02_sold"], World.field_rec(w, "F02")["enabled"], earned(w)], [true, false, []])
	w = two_fields()
	tick(w, {"F01": [true, 10]})
	eq("F02 enabled, only F01 sold: no A02", [ach(w)["a02_sold"], ach(w, "F02")["a02_sold"], earned(w)], [true, false, []])
	tick(w, {"F02": [true, 0]})
	eq("F02 zero income: no A02", [ach(w, "F02")["a02_sold"], earned(w)], [false, []])
	var a := tick(w, {"F02": [true, 3]})
	eq("F02 sells later: A02 earned once", [ach(w, "F02")["a02_sold"], earned(w), a["earned_delta"]], [true, ["A02"], ["A02"]])
	a = tick(w, {"F01": [true, CAP]})
	eq("A01 after A02: earned in id order", [earned(w), a["earned_delta"]], [["A01", "A02"], ["A01"]])
	eq("A02 world validates", World.validate(cat, w), [])
	w = two_fields()
	tick(w, {"F02": [true, 3]})
	eq("only F02 sold: no A02", [ach(w)["a02_sold"], earned(w)], [false, []])


func case_online_a01() -> void:
	begin("K4a-online")
	var w0 := boot_world(A0)
	var d := seed_dir("k4a-online", w0)
	var s = open(d)
	var t0: int = s.world["t"]
	run(s, 1)
	var n: int = s.world["t"] - t0
	var o := oracle(w0, n)
	ok("one online tick ran", n == 1, n)
	eq("online tick = oracle sale", [sale(s.world), ach(s.world)["a02_sold"]], [o["sums"].get("F01", 0), o["sold"].get("F01", false)])
	note("first tick F01 income_uC", o["sums"].get("F01", 0))
	ok("first tick sells (the boot chain's real income; 999999 -> cap is the unit case)", o["sums"].get("F01", 0) > 0, o["sums"])
	run(s, 3)
	n = s.world["t"] - t0
	o = oracle(w0, n)
	eq("online %d ticks = oracle" % n, [sale(s.world), earned(s.world)], [o["sums"]["F01"], ["A01"] if o["a01_t"] >= 0 else []])
	ok("A01 earned in memory before the save point", "A01" in earned(s.world) and s.world["t"] - s.ckpt_t < Session.SAVE_EVERY, [earned(s.world), s.world["t"], s.ckpt_t])
	eq("disk not yet earned (unsaved)", [earned(best(d)), sale(best(d))], [[], 0])
	crash(s)
	# reopen at the saved anchor (no offline gap, so no recovery replays the lost seconds)
	var wall_lost := wall
	wall = int(best(d)["wall_consumed_ms"])
	s = open(d)
	eq("crash before save point, reopen without gap: earned / sale back to saved", [s.state, earned(s.world), sale(s.world)], ["ready", [], 0])
	crash(s)
	# reopen after the real gap: the recovery batch counts those seconds as real ticks again
	wall = wall_lost
	s = open(d)
	settle(s)
	o = oracle(w0, s.world["t"] - w0["t"])
	eq("crash, reopen after the gap: recovery counts real ticks = oracle", [sale(s.world), earned(s.world)], [o["sums"]["F01"], ["A01"]])
	run(s, Session.SAVE_EVERY + 1)
	var disk := best(d)
	ok("save point reached", disk["t"] > w0["t"], disk["t"])
	eq("saved earned A01 and capped sale", [earned(disk), sale(disk)], [["A01"], CAP])
	crash(s)
	s = open(d)
	eq("reopen keeps earned and sale", [earned(s.world), sale(s.world)], [["A01"], CAP])
	crash(s)
	# paused field: real ticks run, nothing sold, nothing counted
	begin("K4a-paused")
	d = seed_dir("k4a-paused", w0)
	s = open(d)
	ok("pause F01", s.submit("paused", ["F01", true])["ok"])
	t0 = s.world["t"]
	run(s, 5)
	ok("ticks ran while paused", s.world["t"] > t0, [t0, s.world["t"]])
	eq("paused: sale 0, no mark, no earned", [sale(s.world), ach(s.world)["a02_sold"], earned(s.world)], [0, false, []])
	# frames without time: no tick, nothing counted
	t0 = s.world["t"]
	var a0: Dictionary = ach(s.world).duplicate(true)
	for i in 10:
		s.frame()
	eq("frames without time: same t and progress", [s.world["t"], ach(s.world)], [t0, a0])
	crash(s)
	# single sale (refund to coins) adds nothing
	begin("K4a-refund")
	d = seed_dir("k4a-refund", w0)
	s = open(d)
	var sid := non_gen_id(s.world)
	var q: Dictionary = s.sell_quote("F01", sid)
	var iss: Dictionary = s.sell_issue_nonce("F01", sid, q["quote"]["quote_key"])
	var c0 := World.coins_uC(s.world)
	var r: Dictionary = s.sell_apply("F01", sid, iss["nonce"], iss["quote"]["quote_key"])
	ok("single sale applied", r["ok"], r.get("reasons"))
	ok("refund added coins", World.coins_uC(s.world) > c0, [c0, World.coins_uC(s.world)])
	eq("refund: sale 0, no mark, no earned", [sale(s.world), ach(s.world)["a02_sold"], earned(s.world)], [0, false, []])
	crash(s)


func case_recovery_a01() -> void:
	# A saved round total continues through a real recovery batch; budget 0 and max give the same result.
	begin("K4a-recovery")
	var w0 := boot_world(A0)
	ach(w0)["sale_uC"] = "100"
	var lanes := {}
	for b in [["max", 1000000000], ["zero", 0]]:
		var d := seed_dir("k4a-recovery-" + b[0], w0)
		wall = A0 + 30000
		var s = open(d, b[1])
		var frames := settle(s)
		var n: int = s.world["t"] - w0["t"]
		var o := oracle(w0, n, {"F01": 100})
		ok("%s: batch ran" % b[0], n >= 20 and s.state == "ready", [n, s.state, frames])
		eq("%s: recovery sale and earned = oracle from the saved total" % b[0], [sale(s.world), earned(s.world)],
			[o["sums"]["F01"], ["A01"] if o["a01_t"] >= 0 else []])
		eq("%s: disk = memory" % b[0], [sale(best(d)), earned(best(d))], [sale(s.world), earned(s.world)])
		lanes[b[0]] = {"frames": frames, "t": s.world["t"], "ach": ach(s.world).duplicate(true), "earned": earned(s.world).duplicate()}
		crash(s)
	eq("budget 0 and max: same progress", [lanes["zero"]["ach"], lanes["zero"]["earned"], lanes["zero"]["t"]],
		[lanes["max"]["ach"], lanes["max"]["earned"], lanes["max"]["t"]])
	ok("budget 0 used several frames", lanes["zero"]["frames"] > 1, lanes)
	# a round total below the cap carried by a save survives a recovery that sells nothing (paused)
	begin("K4a-recovery-paused")
	var wp := boot_world(A0)
	ach(wp)["sale_uC"] = "999999"
	World.field_rec(wp, "F01")["paused"] = true
	var dp := seed_dir("k4a-recovery-paused", wp)
	wall = A0 + 30000
	var sp = open(dp)
	settle(sp)
	ok("paused recovery ran ticks", sp.world["t"] > wp["t"], sp.world["t"])
	eq("paused recovery: 999999 kept, no A01", [sale(sp.world), earned(sp.world)], [999999, []])
	crash(sp)


func case_once() -> void:
	# online: one progress call per tick
	begin("K4a-once-online")
	var w0 := boot_world(A0)
	var d := seed_dir("k4a-once-online", w0)
	var s = open_counting(d)
	var t0: int = s.world["t"]
	run(s, 6)
	var ts: Array = s.tick_ts.duplicate()
	var want: Array = range(t0 + 1, s.world["t"] + 1)
	eq("online: one call per tick, candidate t in order", ts, want)
	crash(s)
	# recovery at budget 0: one call per tick across frames
	begin("K4a-once-batch")
	d = seed_dir("k4a-once-batch", w0)
	wall = A0 + 30000
	s = open_counting(d, 0)
	settle(s)
	eq("batch budget 0: one call per tick", s.tick_ts, range(w0["t"] + 1, s.world["t"] + 1))
	crash(s)
	# a tick job left running across frames (expired unaffordable generator, budget 0): one call
	begin("K4a-once-span")
	var wx := boot_world(A0)
	wx["coins_uC"] = "0"
	ach(wx)["sale_uC"] = "999999"
	for dv in wx["devices"]:
		if cat.kinds[dv["kind"]]["role"] == "generator":
			dv["status"] = "normal_expired"
			dv["life_ms"] = 0
			dv["expired_t"] = 0
			break
	ok("expired fixture legal", World.validate(cat, wx).is_empty(), World.validate(cat, wx))
	d = seed_dir("k4a-once-span", wx)
	wall = A0 + 30000
	s = open_counting(d, 0)
	var spans := 0
	var frames := 0
	while s.state == "recovering" and frames < 200000:
		var calls: int = s.tick_ts.size()
		s.frame()
		frames += 1
		if s._job_kind == "batch":
			spans += 1
			if s.tick_ts.size() - calls > 1:
				ok("a frame leaving a step running made at most one call", false, [calls, s.tick_ts.size()])
	ok("some tick job spanned frames", spans > 0, [spans, frames])
	eq("spanning: one call per tick", s.tick_ts, range(wx["t"] + 1, s.world["t"] + 1))
	var ox := oracle(wx, s.world["t"] - wx["t"], {"F01": 999999})
	eq("spanning batch: sale / earned = oracle (first aid grant not counted, later real sales are)",
		[sale(s.world), earned(s.world)], [ox["sums"]["F01"], ["A01"] if ox["a01_t"] >= 0 else []])
	note("span fixture oracle", ox)
	crash(s)


func case_real_a02() -> void:
	var base := boot_world(A0)
	base["researched"].append_array(["T1-01", "T1-02", "T2-00"])
	base["researched"].sort()
	base["coins_uC"] = Dec.fmt(10000 * U)
	ok("unlocked fixture legal", World.validate(cat, base).is_empty(), World.validate(cat, base))
	# unlocked only: F02 can be enabled but is not; F01 sells
	begin("K4a-A02-unlocked-only")
	var d := seed_dir("k4a-a02-unlocked", base)
	var s = open(d)
	run(s, 5)
	eq("unlocked only: F01 mark, no A02", [ach(s.world)["a02_sold"], ach(s.world, "F02")["a02_sold"], "A02" in earned(s.world)], [true, false, false])
	crash(s)
	# unaffordable: enable refused, no A02
	begin("K4a-A02-unpaid")
	var poor: Dictionary = base.duplicate(true)
	poor["coins_uC"] = Dec.fmt(100 * U)
	d = seed_dir("k4a-a02-unpaid", poor)
	s = open(d)
	var r: Dictionary = s.submit("enable_field", ["F02"])
	eq("enable refused (COINS_SHORT)", [r["ok"], World.field_rec(s.world, "F02")["enabled"]], [false, false])
	run(s, 5)
	eq("unpaid: no A02", "A02" in earned(s.world), false)
	crash(s)
	# paid enable + F02 chain: F02 enabled but not yet selling -> no A02; then both sell -> A02
	begin("K4a-A02-real")
	d = seed_dir("k4a-a02-real", base)
	s = open(d)
	var c0 := World.coins_uC(s.world)
	r = s.submit("enable_field", ["F02"])
	ok("paid enable F02", r["ok"], r.get("reasons"))
	eq("activation fee paid", c0 - World.coins_uC(s.world), cat.fields["F02"]["activation_C"] * U)
	run(s, 3)
	eq("F02 enabled without devices: no F02 mark, no A02", [ach(s.world, "F02")["a02_sold"], "A02" in earned(s.world)], [false, false])
	var rc = JSON.parse_string(FileAccess.get_file_as_string(Catalog.DEFAULT_DIR.path_join("reference-cases.json")))
	for b in rc["bootstrap_other_fields"]["F02"]:
		r = s.submit("build", ["F02", b["kind"], int(b["anchor"][0]), int(b["anchor"][1]), int(b["rotation"])])
		if not ok("F02 build " + b["kind"], r["ok"], r.get("reasons")):
			break
	var frames := 0
	while not ("A02" in earned(s.world)) and frames < 30:
		run(s, 1)
		frames += 1
	eq("both fields sold: A02", [ach(s.world)["a02_sold"], ach(s.world, "F02")["a02_sold"], "A02" in earned(s.world)], [true, true, true])
	run(s, Session.SAVE_EVERY + 1)
	crash(s)
	s = open(d)
	ok("A02 saved and reopened", "A02" in earned(s.world), earned(s.world))
	# new round: marks and sale cleared, earned kept; F02 must be paid again and both sell again
	var e0: Array = earned(s.world).duplicate()
	r = s.new_round()
	ok("new round", r["ok"], r.get("reasons"))
	var cleared := true
	for f in s.world["fields"]:
		cleared = cleared and f["ach"]["sale_uC"] == "0" and f["ach"]["a02_sold"] == false
	eq("new round: all sale_uC / a02_sold cleared, earned kept", [cleared, earned(s.world)], [true, e0])
	eq("new round: F02 disabled again", World.field_rec(s.world, "F02")["enabled"], false)
	crash(s)
