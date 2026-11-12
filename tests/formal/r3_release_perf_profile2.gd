extends SceneTree
## UI-IMPL-R3 R4: finer catch-up profile (headless, source tree, demo layout). Times the parts of
## Tick.step and of one recovery batch step on copies, N times. Reads only.
## Args: ++ [--n=600] [--out=<abs json>]
const Catalog = preload("res://src/formal/content/catalog.gd")
const Econ = preload("res://src/formal/model/econ.gd")
const World = preload("res://src/formal/model/world.gd")
const Commands = preload("res://src/formal/model/commands.gd")
const Tick = preload("res://src/formal/model/tick.gd")
const Flow = preload("res://src/formal/model/flow.gd")
const Thermal = preload("res://src/formal/model/thermal.gd")
const Dec = preload("res://src/formal/model/dec.gd")
const OperatingStep = preload("res://src/formal/model/operating_step.gd")
const Progress = preload("res://src/formal/model/progress.gd")
const Observations = preload("res://src/formal/session/observations.gd")
const DEMO := [["G1", 2, 2, 0], ["C1", 3, 2, 0], ["N1", 4, 2, 0], ["N2", 6, 2, 0], ["N3", 7, 2, 0],
	["N4", 4, 5, 0], ["U1", 6, 5, 0], ["R1", 7, 5, 0]]
var t := {}


func lap(k: String, t0: int) -> int:
	var now := Time.get_ticks_usec()
	t[k] = t.get(k, 0) + now - t0
	return now


func _initialize() -> void:
	var n := 600
	var out := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--n="): n = int(a.substr(4))
		elif a.begins_with("--out="): out = a.substr(6)
	var cat = Catalog.load_dir()["catalog"]
	var eco = Econ.load_dir()["eco"]
	var w := World.new_world(cat, 0)
	for b in DEMO:
		w = Commands.build(cat, w, "F01", b[0], b[1], b[2], b[3])["world"]
	var op = OperatingStep.new()
	var cur: Dictionary = w.duplicate(true)
	for i in n:
		var c: Dictionary = cur.duplicate(true)
		var t0 := Time.get_ticks_usec()
		var k: int = c["t"]
		var ph: int = eco.phase_index(k)
		Dec.parse(c["coins_uC"]); Dec.parse(c["rp_uRP"])
		t0 = lap("tick.head(phase,parse)", t0)
		var rates: Dictionary = eco.rates(c["researched"])
		t0 = lap("tick.rates", t0)
		var fr: Dictionary = c["fields"][0]
		var devs: Array = []
		var gens: Array = []
		var cools: Array = []
		for d in c["devices"]:
			if d["field"] != "F01": continue
			match eco.role[d["kind"]]:
				"generator":
					var nd: Dictionary = d.duplicate(); gens.append(nd); devs.append(nd)
				"cooler":
					cools.append(d); devs.append(d)
				_:
					devs.append(d)
		t0 = lap("tick.split+dup gens", t0)
		var g := Flow.gather(eco, rates, fr, devs, ph)
		t0 = lap("flow.gather", t0)
		var o := Flow.route(g)
		t0 = lap("flow.route", t0)
		Flow.check(g, o)
		t0 = lap("flow.check", t0)
		var rep := {"repaired": [], "expired": []}
		Thermal.adjacency(cat, gens, cools)
		t0 = lap("thermal.adjacency (inside _heat)", t0)
		Tick._heat(cat, eco, rates, gens, cools, g, o, ph, k, rep)
		t0 = lap("tick._heat (incl. adjacency)", t0)
		# Whole-step references.
		var c2: Dictionary = cur.duplicate(true)
		t0 = Time.get_ticks_usec()
		Tick.step(cat, eco, c2)
		t0 = lap("TICK.STEP total", t0)
		OperatingStep.automatic(cat, c2)
		t0 = lap("operating.automatic", t0)
		# The real catch-up step on cur.
		t0 = Time.get_ticks_usec()
		var before: Dictionary = cur.duplicate(true)
		t0 = lap("SESSION before = duplicate(true)", t0)
		op.begin(cat, eco, cur)
		var r: Dictionary = op.advance(Time.get_ticks_usec() + 100000000)
		t0 = lap("SESSION operating.advance (tick+collect+assess)", t0)
		Progress.advance_candidate(cat, before, cur, {"kind": "tick", "report": r})
		t0 = lap("SESSION progress.advance_candidate", t0)
		for f in r["fields"]: Observations.metrics(f)
		t0 = lap("OBS metrics(fields)", t0)
		Observations.zeros()
		t0 = lap("OBS zeros()", t0)
	var per := {}
	for k2 in t:
		per[k2] = snappedf(t[k2] / float(n) / 1000.0, 0.0001)
	var rec := {"n": n, "per_tick_ms": per}
	print("R4_PROFILE ", JSON.stringify(rec, "  "))
	if out != "":
		var f := FileAccess.open(out, FileAccess.WRITE)
		f.store_string(JSON.stringify(rec, "  "))
		f.close()
	quit(0)
