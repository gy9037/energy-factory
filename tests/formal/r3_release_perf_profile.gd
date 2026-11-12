extends SceneTree
## UI-IMPL-R3 R2: where one catch-up second goes (headless, source tree, demo layout). Times each part
## of a recovery batch step as Session._batch_run does it, N times, on copies; reads only, writes nothing.
## Args: ++ --out=<abs json> [--n=600]
const Catalog = preload("res://src/formal/content/catalog.gd")
const Econ = preload("res://src/formal/model/econ.gd")
const World = preload("res://src/formal/model/world.gd")
const Commands = preload("res://src/formal/model/commands.gd")
const Tick = preload("res://src/formal/model/tick.gd")
const OperatingStep = preload("res://src/formal/model/operating_step.gd")
const Progress = preload("res://src/formal/model/progress.gd")
const Observations = preload("res://src/formal/session/observations.gd")
const DEMO := [["G1", 2, 2, 0], ["C1", 3, 2, 0], ["N1", 4, 2, 0], ["N2", 6, 2, 0], ["N3", 7, 2, 0],
	["N4", 4, 5, 0], ["U1", 6, 5, 0], ["R1", 7, 5, 0]]


func _initialize() -> void:
	var out := ""
	var n := 600
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
		elif a.begins_with("--n="): n = int(a.substr(4))
	var cat = Catalog.load_dir()["catalog"]
	var eco = Econ.load_dir()["eco"]
	var w := World.new_world(cat, 0)
	for b in DEMO:
		w = Commands.build(cat, w, "F01", b[0], b[1], b[2], b[3])["world"]
	var t := {"duplicate_world": 0, "tick_step": 0, "automatic": 0, "operating_advance_total": 0,
		"progress_advance_candidate": 0, "observations_balance": 0, "observations_capture_step": 0, "observations_batch_add": 0}
	var batch := {}
	var obs = Observations.new()
	obs.reset(w)
	var op = OperatingStep.new()
	var cur: Dictionary = w.duplicate(true)
	for i in n:
		var t0 := Time.get_ticks_usec()
		var before: Dictionary = cur.duplicate(true)
		t["duplicate_world"] += Time.get_ticks_usec() - t0
		t0 = Time.get_ticks_usec()
		var bal: Dictionary = Observations.balance(cur)
		t["observations_balance"] += Time.get_ticks_usec() - t0
		t0 = Time.get_ticks_usec()
		op.begin(cat, eco, cur)
		var r: Dictionary = op.advance(Time.get_ticks_usec() + 10000000)
		t["operating_advance_total"] += Time.get_ticks_usec() - t0
		t0 = Time.get_ticks_usec()
		Progress.advance_candidate(cat, before, cur, {"kind": "tick", "report": r})
		t["progress_advance_candidate"] += Time.get_ticks_usec() - t0
		t0 = Time.get_ticks_usec()
		var pk: Dictionary = obs.capture_step(cur, r, bal, "recovery", false)
		t["observations_capture_step"] += Time.get_ticks_usec() - t0
		t0 = Time.get_ticks_usec()
		batch = obs.batch_add(batch, pk)
		t["observations_batch_add"] += Time.get_ticks_usec() - t0
		# Tick.step / automatic alone, on a throwaway copy (part of operating_advance_total above).
		var c2: Dictionary = before.duplicate(true)
		t0 = Time.get_ticks_usec()
		Tick.step(cat, eco, c2)
		t["tick_step"] += Time.get_ticks_usec() - t0
		t0 = Time.get_ticks_usec()
		OperatingStep.automatic(cat, c2)
		t["automatic"] += Time.get_ticks_usec() - t0
	var per := {}
	var sum := 0.0
	for k in t:
		per[k] = snappedf(t[k] / float(n) / 1000.0, 0.001)
	for k in ["duplicate_world", "operating_advance_total", "progress_advance_candidate", "observations_balance", "observations_capture_step", "observations_batch_add"]:
		sum += per[k]
	var rec := {"n": n, "world_t_end": cur["t"], "per_tick_ms": per, "batch_step_sum_ms": snappedf(sum, 0.001),
		"projected_8h_cpu_s": snappedf(sum * 28800 / 1000.0, 0.1), "note": "tick_step and automatic are parts of operating_advance_total"}
	print("R3_PROFILE ", JSON.stringify(rec))
	if out != "":
		var f := FileAccess.open(out, FileAccess.WRITE)
		f.store_string(JSON.stringify(rec, "  "))
		f.close()
	quit(0)
