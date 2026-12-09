extends "res://tests/formal/ft05_runner.gd"
## FT05-IR-02 S1 (#116) Session semantics of the tick job (FT05-IR-02 disposition §4 / §7; rulings P-2 b,
## P-3): the real Session on real save dirs under --scratch, fake wall / monotonic clocks, budget_us set
## per case (0 = the deadline has always passed: one Tick.step per frame inside a job).
## J1  ONLINE frozen snapshot: while a tick job runs, memory, last_step, seq, the save dir and changed
##     stay as they were; the job moves one Tick.step per frame (1 + candidate + forecast frames), then
##     publishes once the reference step()'s world and report.
## J2  P-2 (b) queue: submit / layout_apply / new_round during the job are QUEUED with ids (arguments
##     copied), QUEUE_FULL past 16, layout_drop_nonce of a held apply is QUEUED; after the job one runs
##     per frame, checked again on the world the job left (PRIORITY_SAME, layout = Layout.apply there),
##     no tick starts while any is held, results come out of take_command_results() in id order.
## J3  a recovery trigger (resume hint, frame >= 5 s) drops the job and refuses the held commands
##     (RECOVERING); credit then comes from now - anchor and equals the model chain.
## J4  a save fault at the job's save point (write / readback / rename x2): memory stays, HALTED, held
##     commands refused (HALTED), retry() commits the frozen candidate = the model step.
## J5  shutdown / crash mid-job (ONLINE and RECOVERING): nothing committed; reopen recomputes the same.
## J6  RECOVERING at budget 0 / 8000 / max: memory frozen until the batch commit, progress() never counts
##     the tick in flight, tick_job() kind batch, commands refused (RECOVERING); all budgets = model chain.
## J7  the seven V05 session fixtures at the three budgets (offline + 3 online ticks + readback) agree
##     with each other and with the model chain.
const Layout = preload("res://src/formal/model/layout.gd")
const FAR := 1 << 62
const BUDGETS := [["min", 0], ["normal", 8000], ["max", FAR]]

var emits := 0


func bsession(w: Dictionary, name_: String, gap: int, budget: int, arm := {}):
	var dir := scratch.path_join(name_)
	DirAccess.make_dir_recursive_absolute(dir)
	var st = Store.new(cat, dir)
	st.open()
	ok("legal fixture " + name_, World.validate(cat, w).is_empty(), World.validate(cat, w))
	ok("commit fixture " + name_, st.commit(w)["ok"])
	st.close()
	wall = w["wall_consumed_ms"] + gap
	mono = 1000000
	var ns = Session.new() if arm.is_empty() else FaultSession.new()
	if not arm.is_empty():
		ns.arm = arm
	ns.budget_us = budget
	ns.wall_clock = func(): return wall
	ns.mono_clock = func(): return mono
	ns.start(PackedStringArray(["--verification-dir=" + dir]))
	return ns


func files(ns) -> Array:
	var a: Array = []
	for f in DirAccess.get_files_at(ns.root):
		a.append(f)
	a.sort()
	return a


func step1(ns) -> void:
	wall += 1000
	mono += 1000000
	ns.frame()


func settle(ns, cap := 200000) -> int:
	var n := 0
	while ns.state == "recovering" and n < cap:
		ns.frame()
		n += 1
	return n


## Zero-time frames until the running job has ended. Returns the frames made.
func finish_job(ns, cap := 200000) -> int:
	var n := 0
	while not ns.tick_job().is_empty() and n < cap:
		ns.frame()
		n += 1
	return n


func codes(a: Array) -> Array:
	return a.map(func(x): return x["code"])


func other_priority(w: Dictionary) -> String:
	return "sale" if World.field_rec(w, "F01")["priority"] == "research" else "research"


## Sell device id on F01, keep the rest (FT-07 layout targets).
func sell_plan(w: Dictionary, id: int) -> Array:
	var out: Array = []
	for d in w["devices"]:
		if d["field"] == "F01" and d["id"] != id:
			out.append({"kind": d["kind"], "x": d["x"], "y": d["y"], "rot": d["rot"]})
	return out


func on_changed() -> void:
	emits += 1


## One reference OperatingStep on x plus its one progress call (as the Session does per real step, like mref).
## FT-10 T2: progress now writes the step's tutorial facts (phase_mask, storage, RP) on every step, so a reference
## without that call no longer equals the published world.
func pstep(ref, x: Dictionary) -> Dictionary:
	var before: Dictionary = x.duplicate(true)
	var r: Dictionary = ref.step(cat, eco, x)
	if r["ok"] and not ProgressF5.advance_candidate(cat, before, x, {"kind": "tick", "report": r})["ok"]:
		ok("reference progress", false, x["t"])
	return r


# ---------------------------------------------------------------- J1


func j1_frozen() -> void:
	records["J1"] = []
	var w0 := v5_solar()
	var ref = Step.new()
	var x: Dictionary = w0.duplicate(true)
	var r0: Dictionary = pstep(ref, x)
	var s1 = bsession(w0, "j1", 0, 0)
	eq("J1 opens ONLINE with no job", [s1.state, s1.tick_job(), s1.queued()], ["ready", {}, 0])
	var h0 := hash_(s1.world)
	var ls0: Dictionary = s1.last_step.duplicate(true)
	var f0 := files(s1)
	var seq0: int = s1.last_saved_seq
	emits = 0
	s1.changed.connect(on_changed)
	step1(s1)
	var tj: Dictionary = s1.tick_job()
	eq("J1 first frame: job running (online, main done, probing)", [tj.get("kind"), tj.get("phase"), s1.operating.running()],
		["online", "probe", true])
	var frames := 1
	var bad: Array = []
	var prev := -1
	var seen := {}
	while not s1.tick_job().is_empty() and frames < 20000:
		var p: Dictionary = s1.tick_job()
		seen[p["phase"]] = true
		var pos: int = (p.get("work",0)*100000+p["probe"]*6+p["probe_tick"]) if p["phase"] == "probe" else 1000000000000+p["forecast_tick"]
		if pos <= prev and p["phase"] != "post":
			bad.append(["progress", frames, p])
		prev = pos
		if hash_(s1.world) != h0 or s1.last_step != ls0 or files(s1) != f0 or s1.last_saved_seq != seq0 or emits != 0 or s1.state != "ready":
			bad.append(["published", frames])
		s1.frame()
		frames += 1
	eq("J1 nothing published / saved / signalled while the job runs; progress strictly advances", bad, [])
	eq("J1 phases seen", seen.keys().filter(func(k): return k in ["probe", "forecast"]).size(), 2)
	eq("J1 one Tick.step per frame: frames == 1 + candidate + forecast ticks", frames, 1+s1.operating.candidate_ticks+s1.operating.baseline_ticks+s1.operating.probe_candidates+s1.operating.forecast_ticks)
	eq("J1 published once the reference world", [econ(s1.world), s1.world["t"], s1.world["wall_consumed_ms"]],
		[econ(x), x["t"], int(w0["wall_consumed_ms"]) + 1000])
	eq("J1 last_step == reference report", s1.last_step, r0)
	eq("J1 one changed signal, no save (not a save point)", [emits, s1.last_saved_seq, files(s1)], [1, seq0, f0])
	eq("J1 forecast/cache counters == reference",[s1.operating.forecast_ticks,s1.operating.cache_hits],[ref.forecast_ticks,ref.cache_hits])
	eq("J1 logical candidates == reference probes",s1.operating.probe_candidates,ref.candidate_ticks/6)
	records["J1"].append({"frames": frames, "candidate_ticks": ref.candidate_ticks, "forecast_ticks": ref.forecast_ticks, "work_calls":frames, "job_work":s1.operating.candidate_ticks+s1.operating.baseline_ticks+s1.operating.probe_candidates+s1.operating.forecast_ticks,
		"reason": r0["recovery_reason"]})
	# The next tick hits the cache: its probes still run one per frame, then it ends (no forecast).
	var r1: Dictionary = pstep(ref, x)
	step1(s1)
	var n2 := 1 + finish_job(s1)
	eq("J1 second tick (cache hit) == reference", [econ(s1.world), s1.last_step, s1.operating.cache_hits], [econ(x), r1, ref.cache_hits])
	eq("J1 second tick frames == 1 + candidate ticks", n2, 1+s1.operating.candidate_ticks+s1.operating.baseline_ticks+s1.operating.probe_candidates+s1.operating.forecast_ticks-records["J1"][0]["job_work"])
	s1.shutdown()


# ---------------------------------------------------------------- J2


func j2_queue() -> void:
	records["J2"] = []
	var w0 := v5_solar()
	var s2 = bsession(w0, "j2", 0, 0)
	var ref = Step.new()
	var x: Dictionary = w0.duplicate(true)
	pstep(ref, x)
	var pr := other_priority(w0)
	var h0 := hash_(s2.world)
	var f0 := files(s2)
	step1(s2)
	ok("J2 job running", not s2.tick_job().is_empty())
	var pa := ["F01", pr]
	var q1: Dictionary = s2.submit("priority", pa)
	pa[1] = "sale" if pr == "research" else "research"
	eq("J2 submit during the job: QUEUED 1", q1, {"ok": false, "reasons": [rr("QUEUED", 1)], "queued": 1})
	eq("J2 submit again: QUEUED 2", s2.submit("priority", ["F01", pr]), {"ok": false, "reasons": [rr("QUEUED", 2)], "queued": 2})
	var items := sell_plan(s2.world, 8)
	var q: Dictionary = s2.layout_quote("F01", items)
	var iss: Dictionary = s2.layout_issue_nonce("F01", items, q["quote_key"])
	ok("J2 issue during the job (published world)", iss["ok"], iss["reasons"])
	var n: String = iss["nonce"]
	var qa: Dictionary = s2.layout_apply("F01", n, q["quote_key"])
	eq("J2 layout_apply during the job: QUEUED 3", [qa["ok"], qa["reasons"], qa["receipt"], qa.get("queued")], [false, [rr("QUEUED", 3)], null, 3])
	eq("J2 drop of a held apply: QUEUED 3, still issued", [s2.layout_drop_nonce(n), s2.layout_issued.has(n)],
		[{"ok": false, "reasons": [rr("QUEUED", 3)]}, true])
	for i in 12:
		s2.submit("priority", ["F01", pr])
	eq("J2 new_round during the job: QUEUED 16", s2.new_round(), {"ok": false, "reasons": [rr("QUEUED", 16)], "queued": 16})
	eq("J2 17th: QUEUE_FULL (submit, new_round)", [s2.submit("priority", ["F01", pr]), s2.new_round()],
		[{"ok": false, "reasons": [rr("QUEUE_FULL")]}, {"ok": false, "reasons": [rr("QUEUE_FULL")]}])
	eq("J2 held count", s2.queued(), 16)
	eq("J2 nothing ran: memory and save dir unchanged", [hash_(s2.world), files(s2)], [h0, f0])
	finish_job(s2)
	eq("J2 job ended: tick published, no command run yet", [s2.world["t"], econ(s2.world), s2.take_command_results(), s2.queued()],
		[x["t"], econ(x), [], 16])
	var got: Array = []
	var t_hold: int = s2.world["t"]
	var held_ticks: Array = []
	var exp3 := {}
	var after3 := []
	var round0: int = s2.world["round_index"]
	for i in 16:
		if i == 2:
			exp3 = Layout.apply(cat, eco, s2.world, s2.layout_issued[n]["intent"], n, q["quote_key"])
		var before: int = s2.queued()
		step1(s2)
		var res: Array = s2.take_command_results()
		got.append_array(res)
		if i == 2:
			after3 = [s2.world["layout_txn_log"].any(func(e): return e["nonce"] == n), s2.layout_issued.has(n)]
		if res.size() != 1 or s2.queued() != before - 1:
			held_ticks.append(["one per frame", i, res.size(), s2.queued()])
		if i < 15 and s2.world["t"] != t_hold:
			held_ticks.append(["tick while held", i, s2.world["t"]])
	eq("J2 one held command per frame, no tick while any is held", held_ticks, [])
	eq("J2 results in id order", got.map(func(e): return e["id"]), range(1, 17))
	eq("J2 #1 ran with the arguments as queued", [got[0]["kind"], got[0]["cmd"], got[0]["result"]], ["submit", "priority", {"ok": true, "reasons": []}])
	eq("J2 #2 checked again on the new world: PRIORITY_SAME", codes(got[1]["result"]["reasons"]), ["PRIORITY_SAME"])
	var r3: Dictionary = got[2]["result"]
	eq("J2 #3 layout == Layout.apply on the world at its turn", [got[2]["kind"], r3["ok"], codes(r3["reasons"])],
		["layout_apply", exp3["ok"], codes(exp3["reasons"])])
	var codes3: Array = codes(exp3["reasons"])
	eq("J2 #3 after its turn: in L / still issued", after3, [true, false] if exp3["ok"] else [false, not "NEEDS_RECONFIRM" in codes3])
	var same_codes: Array = got.slice(3, 15).map(func(e): return codes(e["result"]["reasons"]))
	eq("J2 #4-#15 PRIORITY_SAME", same_codes, Array(range(12)).map(func(_i): return ["PRIORITY_SAME"]))
	eq("J2 #16 new round ran", [got[15]["kind"], got[15]["result"]["ok"]], ["new_round", true])
	eq("J2 round index + 1", s2.world["round_index"], round0 + 1)
	records["J2"].append({"results": got.map(func(e): return [e["id"], e["kind"], e["cmd"], e["result"]["ok"], codes(e["result"]["reasons"])]),
		"layout_expected": [exp3["ok"], codes(exp3["reasons"])]})
	settle(s2)
	eq("J2 queue empty, ONLINE", [s2.queued(), s2.state], [0, "ready"])
	s2.shutdown()


# ---------------------------------------------------------------- J3


func j3_trigger() -> void:
	records["J3"] = []
	for tr in ["resume_hint", "long_frame"]:
		var w0 := v5_solar()
		var s3 = bsession(w0, "j3-" + tr, 0, 0)
		step1(s3)
		for i in 5:
			s3.frame()
		var pr := other_priority(w0)
		s3.submit("priority", ["F01", pr])
		s3.submit("gen_on", [1, false])
		var t0: int = s3.world["t"]
		var credit := 1
		if tr == "resume_hint":
			s3.resume_hint = true
			s3.frame()
		else:
			wall += 6000
			mono += 6000000
			credit = 7
			s3.frame()
		var res: Array = s3.take_command_results()
		eq("J3 %s: held commands refused RECOVERING" % tr, res.map(func(e): return [e["id"], e["result"]]),
			[[1, {"ok": false, "reasons": [rr("RECOVERING")]}], [2, {"ok": false, "reasons": [rr("RECOVERING")]}]])
		eq("J3 %s: the online tick in flight was not published" % tr, s3.world["t"], t0)
		eq("J3 %s: state RECOVERING, queue empty" % tr, [s3.state, s3.queued(), s3.tick_job().get("kind", "")], ["recovering", 0, "batch"])
		settle(s3)
		var m := mref(w0, credit)
		eq("J3 %s: credit from now - anchor == model chain (%d ticks)" % [tr, credit], [s3.state, s3.world["t"], econ(s3.world)],
			["ready", m["t"], econ(m)])
		eq("J3 %s: report ticks" % tr, s3.world["last_report"]["ticks"], credit)
		records["J3"].append({"trigger": tr, "credit_ticks": credit, "t": s3.world["t"]})
		s3.shutdown()


# ---------------------------------------------------------------- J4


func j4_save_fault() -> void:
	records["J4"] = []
	for fv in V06_FAULTS:
		var tag: String = str(fv[0])
		var w0 := v5_solar(true)
		var ref = Step.new()
		var x: Dictionary = w0.duplicate(true)
		var r0: Dictionary = pstep(ref, x)
		var s4 = bsession(w0, "j4-" + fv[1], 0, 0, {"at": 1, "fault": fv[0]})
		var seq0: int = s4.last_saved_seq
		var h0 := hash_(s4.world)
		step1(s4)
		ok("J4 %s: job running" % tag, not s4.tick_job().is_empty())
		s4.submit("gen_on", [1, false])
		var n := finish_job(s4)
		eq("J4 %s: save point failed -> HALTED, memory unchanged" % tag, [s4.state, hash_(s4.world), s4.message.contains(fv[1])],
			["halted", h0, true])
		eq("J4 %s: frozen candidate == reference step" % tag, [econ(s4.pending), s4.pending["t"]], [econ(x), x["t"]])
		eq("J4 %s: held command refused HALTED" % tag, s4.take_command_results().map(func(e): return e["result"]),
			[{"ok": false, "reasons": [rr("HALTED")]}])
		eq("J4 %s: no generation published" % tag, [s4.last_saved_seq, s4.ckpt_t], [seq0, w0["t"]])
		var rt: Dictionary = s4.retry()
		eq("J4 %s: retry commits the frozen candidate" % tag, [rt["ok"], econ(s4.world), s4.world["t"]], [true, econ(x), x["t"]])
		records["J4"].append({"fault": tag, "frames": n + 1, "reason": r0["recovery_reason"], "expired": r0["expired"].size(),
			"first_aid": r0["first_aid"], "seq": s4.last_saved_seq})
		settle(s4)
		s4.shutdown()


# ---------------------------------------------------------------- J5


func j5_shutdown() -> void:
	records["J5"] = []
	for how in ["shutdown", "crash"]:
		var w0 := v5_solar()
		var s5 = bsession(w0, "j5-online-" + how, 0, 0)
		var f0 := files(s5)
		step1(s5)
		for i in 10:
			s5.frame()
		s5.submit("gen_on", [1, false])
		ok("J5 online %s: mid-job" % how, not s5.tick_job().is_empty())
		if how == "shutdown":
			s5.shutdown()
			eq("J5 online shutdown: job and held commands dropped unrun", [s5.tick_job(), s5.take_command_results(), s5.queued()], [{}, [], 0])
		else:
			s5.store.close()
		eq("J5 online %s: nothing committed" % how, files(s5).filter(func(f): return not f in f0), [])
		var y = open_dir(s5.root)
		var m := mref(w0, 1)
		eq("J5 online %s: reopen recomputes the tick" % how, [y.state, y.world["t"], econ(y.world)], ["ready", m["t"], econ(m)])
		y.shutdown()
		# RECOVERING: C0 committed, the batch half way.
		var s6 = bsession(w0, "j5-batch-" + how, 61000, 0)
		for i in 40:
			s6.frame()
		var seq_mid: int = s6.last_saved_seq
		eq("J5 batch %s: mid-batch (C0 only)" % how, [s6.state, seq_mid], ["recovering", 2])
		if how == "shutdown":
			s6.shutdown()
		else:
			s6.store.close()
		var y6 = open_dir(s6.root)
		var m6 := mref(w0, 61)
		eq("J5 batch %s: reopen finishes the persisted job == model chain" % how, [y6.state, y6.world["t"], econ(y6.world), y6.world["last_report"]["ticks"]],
			["ready", m6["t"], econ(m6), 61])
		records["J5"].append({"how": how, "batch_seq_mid": seq_mid, "reopened_seq": y6.last_saved_seq})
		y6.shutdown()


# ---------------------------------------------------------------- J6


func j6_batch() -> void:
	records["J6"] = []
	var w0 := v5_solar()
	var m := mref(w0, 61)
	var lanes := {}
	for b in BUDGETS:
		var s6 = bsession(w0, "j6-" + b[0], 61000, b[1])
		var bad: Array = []
		var frames := 0
		var prev_run := 0
		var prev_seq: int = s6.last_saved_seq
		var seqs := {s6.last_saved_seq: true}
		var refused := {}
		var kinds := {}
		while s6.state == "recovering" and frames < 200000:
			var h := hash_(s6.world)
			var seq: int = s6.last_saved_seq
			var p: Dictionary = s6.progress()
			if p["running"] < prev_run and seq == prev_seq:
				bad.append(["running went back", frames, p])
			if p["running"] > prev_run + 1 and b[1] == 0:
				bad.append(["min budget: more than one tick in a frame", frames, p])
			prev_run = p["running"]
			prev_seq = seq
			kinds[s6.tick_job().get("kind", "")] = true
			if frames == 3:
				refused = s6.submit("priority", ["F01", other_priority(w0)])
			s6.frame()
			frames += 1
			if s6.last_saved_seq == seq and hash_(s6.world) != h:
				bad.append(["memory moved without a commit", frames])
			seqs[s6.last_saved_seq] = true
		eq("J6 %s: memory changes only at a commit; running never goes back" % b[0], bad, [])
		eq("J6 %s: commands refused RECOVERING (not held)" % b[0], [refused if frames > 3 else {"ok": false, "reasons": [rr("RECOVERING")]}, s6.queued()],
			[{"ok": false, "reasons": [rr("RECOVERING")]}, 0])
		eq("J6 %s: result == model chain (61 ticks)" % b[0], [s6.state, s6.world["t"], econ(s6.world), s6.world["last_report"]["ticks"]],
			["ready", m["t"], econ(m), 61])
		lanes[b[0]] = {"frames": frames, "seqs": seqs.keys(), "world": hash_(s6.world), "report": s6.world["last_report"],
			"job_kinds": kinds.keys(), "candidate_ticks": s6.operating.candidate_ticks, "forecast_ticks": s6.operating.forecast_ticks}
		s6.shutdown()
	eq("J6 three budgets: same world and report", [lanes["min"]["world"], lanes["normal"]["world"], lanes["min"]["report"], lanes["normal"]["report"]],
		[lanes["max"]["world"], lanes["max"]["world"], lanes["max"]["report"], lanes["max"]["report"]])
	ok("J6 min budget: tick in flight seen as a batch job", "batch" in lanes["min"]["job_kinds"], lanes["min"]["job_kinds"])
	eq("J6 max budget: start() finishes the batch (no frame)", lanes["max"]["frames"], 0)
	ok("J6 min budget needs more frames than normal", lanes["min"]["frames"] > lanes["normal"]["frames"], [lanes["min"]["frames"], lanes["normal"]["frames"]])
	records["J6"].append(lanes)


# ---------------------------------------------------------------- J7


func j7_v05_budgets() -> void:
	records["J7"] = []
	var bk := v5_solar(true)
	bk["first_aid_used"] = 1
	var st := expired()
	st["researched"].append("T2-00")
	var sid := place(st, "S1")
	World.device(st, sid)["stock_mE"] = 30000
	var wd := expired()
	var gw := place(wd, "G1")
	broke(wd, gw, 0)
	World.device(wd, gw)["repair"] = {"kind": "normal", "end_t": 1440, "paid_C": 45}
	var au := expired("45000000")
	au["researched"].append_array(["T2-00", "T2-01"])
	au["fields"][0]["auto_maint"] = true
	broke(au, place(au, "G1"), 0)
	var cases := [["night-dawn", v5_night(), 400000, 3], ["solar-dies", v5_solar(true), 61000, 3], ["solar-dies-bankrupt", bk, 61000, 2],
		["stock-only", st, 61000, 3], ["window-1440", wd, 61000, 3], ["fields", v5_fields(false, "0"), 61000, 3], ["same-tick-auto", au, 61000, 3]]
	for cs in cases:
		var label: String = "J7 " + cs[0]
		var ss: Array = []
		var fr: Array = []
		for b in BUDGETS:
			var x = bsession(cs[1], "j7-" + cs[0] + "-" + b[0], cs[2], b[1])
			fr.append(settle(x))
			ss.append(x)
		var hs: Array = ss.map(func(x): return hash_(x.world))
		eq(label + " recovered: three budgets same world", hs, [hs[2], hs[2], hs[2]])
		var lr = ss[2].world["last_report"]
		var credit: int = lr["ticks"] if lr != null else 0
		var m := mref(cs[1], credit)
		eq(label + " recovered == model chain", econ(ss[2].world), econ(m))
		var tick_frames: Array = []
		for i in cs[3]:
			if ss[2].state != "ready":
				break
			for x in ss:
				step1(x)
				tick_frames.append(1 + finish_job(x))
				wall -= 1000
				mono -= 1000000
			wall += 1000
			mono += 1000000
			hs = ss.map(func(x): return hash_(x.world))
			eq(label + " online tick %d: three budgets same world" % (i + 1), hs, [hs[2], hs[2], hs[2]])
			m = mref(cs[1], credit + i + 1)
			eq(label + " online tick %d == model chain" % (i + 1), econ(ss[2].world), econ(m))
		var back: Array = []
		for x in ss:
			var y = reopen(x)
			back.append(hash_(y.world))
			y.shutdown()
		eq(label + " readback identical (3 budgets)", back, [back[0], back[0], back[0]])
		records["J7"].append({"case": cs[0], "gap_ms": cs[2], "state": ss[2].state, "credit_ticks": credit, "settle_frames": fr,
			"tick_frames": tick_frames, "world_sha": hash_(ss[2].world), "readback_sha": back})


func run() -> void:
	cat = Catalog.load_dir()["catalog"]
	eco = Econ.load_dir()["eco"]
	DirAccess.make_dir_recursive_absolute(scratch)
	var t0 := Time.get_ticks_usec()
	for part in [["J1", j1_frozen], ["J2", j2_queue], ["J3", j3_trigger], ["J4", j4_save_fault], ["J5", j5_shutdown],
			["J6", j6_batch], ["J7", j7_v05_budgets]]:
		var t1 := Time.get_ticks_usec()
		part[1].call()
		measures[part[0] + "_us"] = Time.get_ticks_usec() - t1
	measures["run_us"] = Time.get_ticks_usec() - t0
	var fails := results.filter(func(r): return not r["ok"]).size()
	var f := FileAccess.open(out, FileAccess.WRITE)
	f.store_string(JSON.stringify({"runner": "ft05_s1_session_runner.gd", "args": OS.get_cmdline_user_args(),
		"engine": Engine.get_version_info(), "pid": OS.get_process_id(), "checks": results.size(), "failures": fails,
		"measurements": measures, "records": records, "results": results}, "  "))
	f.close()
	print("S1 session checks=%d failures=%d" % [results.size(), fails])
	quit(0 if fails == 0 else 1)
