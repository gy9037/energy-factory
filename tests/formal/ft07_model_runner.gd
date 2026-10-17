extends SceneTree
## FT-07 headless model runner (kickoff checklist v0.2 @ b697872, §9 A) for src/formal/model/layout.gd.
## S1a: A01, the §4 refund / C-level total / funding protocol.
## A01-fix  the §4.3 examples and the §4.2 content bounds, restated here as literals.
## A01-ref  every case of the Python exact reference tests/formal/ft07_a01_ref.py (big integers, direct
##          formulas paid*life//(10*lmax) and coins - net*10^6), compared exactly as decimal strings.
## A01-nat  natural progress with real commands and ticks: build, wear to half life and expiry, pause,
##          upgrade, repair (fee not refunded), overheat to heat_broken, storage.
## A01-load a boundary row through the save codec; 2^53 refused at load and by refund_C.
## S1b: A02 / A05, the §5.1 quote and the §5.2 risks (pure: nothing is applied).
## A02-norm  canonical intent order and every structural refusal (field, item form, kind, rotation, out of
##           field incl. huge ints, terrain, overlapping targets), with their Chinese texts.
## A02-match deterministic matching (exact first, then level desc / id asc, each id once), shuffled rows and
##           items, swaps and moves over own cells, L / T holes, four rotations, multi-cell, other fields.
## A02-issue FIELD_DISABLED / UNPURCHASED / TECH_MISSING / ID_EXHAUSTED and their order; funding apart.
## A05       each §5.2 risk with its ids; research stop kept apart from the sales chain; cooling sets;
##           world and intent unchanged by quote, repeated quotes identical.
## Worlds come from the bootstrap via Commands / Tech; rows set by hand are labelled "constructed".
## Not in this batch: quote key / intent hash, apply, ID / rev / log bounds (S2).
## Run: Godot --headless --path <snapshot> --script tests/formal/ft07_model_runner.gd \
##        ++ --out=<abs json path> --cases=<abs case file from ft07_a01_ref.py>
## Writes only to --out. Exit code 0 only if every check passed.

const Catalog = preload("res://src/formal/content/catalog.gd")
const World = preload("res://src/formal/model/world.gd")
const Commands = preload("res://src/formal/model/commands.gd")
const Dec = preload("res://src/formal/model/dec.gd")
const Econ = preload("res://src/formal/model/econ.gd")
const Tick = preload("res://src/formal/model/tick.gd")
const Tech = preload("res://src/formal/model/tech.gd")
const Codec = preload("res://src/formal/save/codec.gd")
const Layout = preload("res://src/formal/model/layout.gd")
const Reasons = preload("res://src/formal/ui/reasons.gd")

const U := Dec.UC_PER_C
const INT64_MIN := -9223372036854775807 - 1
const T2_PATH := ["T1-01", "T1-02", "T2-00"]
const T4_PATH := ["T1-01", "T1-02", "T2-00", "T3-00", "T4-00"]
const ALL5 := ["step_up", "transmission", "step_down", "distribution", "customer"]
const ALL4 := ["step_up", "transmission", "step_down", "distribution"]

var cat
var eco
var results: Array = []
var cur := ""


func _initialize() -> void:
	var out := ""
	var cases := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.substr(6)
		elif a.begins_with("--cases="):
			cases = a.substr(8)
	var t0 := Time.get_ticks_msec()
	cur = "A01-00"
	var lr: Dictionary = Catalog.load_dir()
	ok("catalog loads", lr["ok"], str(lr["error_file"]) + " " + str(lr["error"]))
	var er: Dictionary = Econ.load_dir()
	ok("economy compiles from the same content dir", er["ok"], er["error"])
	if not lr["ok"] or not er["ok"]:
		_finish(out, t0)
		return
	cat = lr["catalog"]
	eco = er["eco"]
	a01_fixed()
	a01_reference(cases)
	a01_natural()
	a01_load()
	a02_normalize()
	a02_match()
	a02_issues()
	a05_risks()
	_finish(out, t0)


func _finish(out: String, t0: int) -> void:
	var fails := 0
	for r in results:
		if not r["ok"]:
			fails += 1
			print("FAIL ", r["id"], " ", r["name"], " :: ", r["detail"])
	var summary := {"runner": "tests/formal/ft07_model_runner.gd", "checks": results.size(), "failures": fails,
		"elapsed_ms": Time.get_ticks_msec() - t0, "engine": Engine.get_version_info()["string"], "results": results}
	if out != "":
		var f := FileAccess.open(out, FileAccess.WRITE)
		f.store_string(JSON.stringify(summary, " ", false))
		f.close()
	print("FT07_MODEL checks=%d failures=%d elapsed_ms=%d" % [results.size(), fails, summary["elapsed_ms"]])
	quit(0 if fails == 0 else 1)


func ok(name: String, cond: bool, detail = "") -> bool:
	results.append({"id": cur, "name": name, "ok": cond, "detail": str(detail)})
	return cond


func eq(name: String, got, want) -> bool:
	return ok(name, got == want, "got=%s want=%s" % [str(got), str(want)])


## Exact, type-carrying signatures, so 36 and 36.0 or "36" never compare equal.
static func rsig(r: Dictionary) -> String:
	return "%s|%s:%s|%s" % [str(r["ok"]), type_string(typeof(r["C"])), str(r["C"]), str(r["err"])]


static func fsig(f: Dictionary) -> String:
	var rs := "null"
	if f["reason"] != null:
		rs = f["reason"]["code"] + ("" if f["reason"]["arg"] == null else ":" + str(f["reason"]["arg"]))
	var est := "null" if f["est_coins_uC"] == null else type_string(typeof(f["est_coins_uC"])) + ":" + str(f["est_coins_uC"])
	return "%s|%s|%s:%s|%s" % [str(f["ok"]), rs, type_string(typeof(f["short_C"])), str(f["short_C"]), est]


static func ssig(s: Dictionary) -> String:
	return "%s|%s:%s" % [str(s["ok"]), type_string(typeof(s["v"])), str(s["v"])]


func refund(d: Dictionary) -> String:
	return rsig(Layout.refund_C(cat, d))


## A full device row as the game creates it (paid_C = catalog price, generator life full).
func dev(kind: String, level := 0) -> Dictionary:
	var d := World.new_device(cat, 1, kind, "F01", 0, 0, 0)
	d["level"] = level
	return d


func uc(w: Dictionary) -> int:
	return World.coins_uC(w)


func bootstrap() -> Dictionary:
	var w := World.new_world(cat, 0)
	var rc = JSON.parse_string(FileAccess.get_file_as_string(Catalog.DEFAULT_DIR.path_join("reference-cases.json")))
	for b in rc["bootstrap_F01"]:
		var r := Commands.build(cat, w, "F01", b["kind"], int(b["anchor"][0]), int(b["anchor"][1]), int(b["rotation"]))
		if not r["ok"]:
			push_error("bootstrap build failed " + str(r["reasons"]))
			return {}
		w = r["world"]
	return w


## Bootstrap (ids 1..8) + `nodes` bought with the research command (RP injected) + each [kind, x, y, rot]
## of `builds` placed with Commands.build (coins injected), ids 9, 10, ...; then coins / RP restored.
func built_world(nodes: Array, builds: Array) -> Dictionary:
	var w := bootstrap()
	var coins: String = w["coins_uC"]
	w["rp_uRP"] = Dec.fmt(100000 * Tech.URP_PER_RP)
	for n in nodes:
		var r := Tech.research(cat, w, n)
		if not r["ok"]:
			push_error("research %s %s" % [n, str(r["reasons"])])
			return {}
		w = r["world"]
	w["coins_uC"] = Dec.fmt(100000 * U)
	for b in builds:
		var r := Commands.build(cat, w, "F01", b[0], b[1], b[2], b[3])
		if not r["ok"]:
			push_error("build %s %s" % [str(b), str(r["reasons"])])
			return {}
		w = r["world"]
	w["coins_uC"] = coins
	w["rp_uRP"] = "0"
	return w


# ---------------------------------------------------------------- A01-fix: §4.3 literals and §4.2 bounds
func a01_fixed() -> void:
	cur = "A01-fix"
	var g1 := dev("G1")
	eq("G1 L0 full life (600000 ms): 36 C", refund(g1), "true|int:36|")
	g1["life_ms"] = 300000
	eq("G1 half life (300000 ms): 18 C", refund(g1), "true|int:18|")
	for st in ["normal_expired", "heat_broken"]:
		var b := dev("G1")
		b["status"] = st
		eq("G1 %s (life field still full): 0 C" % st, refund(b), "true|int:0|")
		b["repair"] = {"kind": "thermal" if st == "heat_broken" else "normal", "end_t": 99, "paid_C": 120}
		eq("G1 %s under repair: 0 C (repair fee never refunded)" % st, refund(b), "true|int:0|")
	var up := dev("G1", 2)
	eq("G1 L2 with paid_C 360 (upgrade fees not in paid_C): still 36 C", refund(up), "true|int:36|")
	var off := dev("G1")
	off["gen_on"] = false
	off["life_ms"] = 300000
	eq("healthy G1 switched off (gen_on false), half life: 18 C, same as on", refund(off), "true|int:18|")
	eq("S1 (paid 300): 30 C", refund(dev("S1")), "true|int:30|")
	var big := dev("G1")
	big["paid_C"] = Dec.MAX_JSON_INT
	eq("paid_C 2^53-1, G1 life 600000: 900719925474099 C, no wrap", refund(big), "true|int:900719925474099|")
	big["life_ms"] = 599999
	eq("paid_C 2^53-1, G1 life 599999: floor((2^53-1) x 599999 / 6000000) = 900718424274223 C",
		refund(big), "true|int:900718424274223|")
	var over := dev("G1")
	over["paid_C"] = Dec.MAX_JSON_INT + 1
	eq("paid_C 2^53 (above the loaded-save bound): refused, not clamped", refund(over), "false|int:0|paid_C")
	var row := dev("G4")
	row["life_ms"] = 450000
	var before := var_to_str(row)
	Layout.refund_C(cat, row)
	eq("refund_C leaves its row unchanged", var_to_str(row), before)
	# §4.1: largest generator life and the remainder product bound for the current content.
	var lmax_all := 0
	for k in cat.kinds:
		if cat.kinds[k]["role"] == "generator":
			lmax_all = maxi(lmax_all, cat.kinds[k]["life_running_s"] * 1000)
	eq("content: largest lmax 2400000 ms; (10 x lmax - 1) x lmax < 57600000000000", [lmax_all, (10 * lmax_all - 1) * lmax_all < 57600000000000], [2400000, true])

	var imax := Dec.INT64_MAX
	eq("c = INT64_MAX, refund 36, buy 50 (net 14): allowed, 9223372036840775807 µC", fsig(Layout.funding(imax, 50 - 36)), "true|null|int:0|int:9223372036840775807")
	eq("c = INT64_MAX, refund 36, buy 36 (net 0): INT64_MAX", fsig(Layout.funding(imax, 36 - 36)), "true|null|int:0|int:9223372036854775807")
	eq("c = INT64_MAX, refund 37, buy 36 (net -1): AMOUNT_RANGE, no balance", fsig(Layout.funding(imax, 36 - 37)), "false|AMOUNT_RANGE|int:0|null")
	eq("c = INT64_MIN, refund 9223372036855, buy 0: allowed, 224192 µC", fsig(Layout.funding(INT64_MIN, 0 - 9223372036855)), "true|null|int:0|int:224192")
	eq("c = INT64_MIN, refund 9223372036854, buy 0: short 1 C", fsig(Layout.funding(INT64_MIN, -9223372036854)), "false|COINS_SHORT:1|int:1|null")
	eq("c = INT64_MIN, net 1: short 9223372036856 C (no wrap)", fsig(Layout.funding(INT64_MIN, 1)), "false|COINS_SHORT:9223372036856|int:9223372036856|null")
	eq("coins 20 C, refund 36, buy 50: 6 C left", fsig(Layout.funding(20 * U, 50 - 36)), "true|null|int:0|int:6000000")
	eq("coins 10 C, refund 36, buy 50: COINS_SHORT 4", fsig(Layout.funding(10 * U, 50 - 36)), "false|COINS_SHORT:4|int:4|null")
	eq("coins 13.5 C, net 14: under 1 C missing counts as 1", fsig(Layout.funding(13500000, 14)), "false|COINS_SHORT:1|int:1|null")
	eq("coins 14 C, net 14: exactly 0 left", fsig(Layout.funding(14 * U, 14)), "true|null|int:0|int:0")
	eq("coins 14.000001 C, net 14: 1 µC left", fsig(Layout.funding(14 * U + 1, 14)), "true|null|int:0|int:1")
	eq("coins -0.5 C, net -1 (income): 0.5 C", fsig(Layout.funding(-500000, -1)), "true|null|int:0|int:500000")
	eq("c = INT64_MAX - 5 µC, refund 900719925474099 C: final not representable → AMOUNT_RANGE",
		fsig(Layout.funding(imax - 5, -900719925474099)), "false|AMOUNT_RANGE|int:0|null")
	eq("c = (Q_MAX - 1) x 10^6 + 999999, net -1: q reaches Q_MAX with r > 775807 → AMOUNT_RANGE",
		fsig(Layout.funding((Layout.Q_MAX - 1) * U + 999999, -1)), "false|AMOUNT_RANGE|int:0|null")
	eq("c = (Q_MAX - 1) x 10^6 + 775807, net -1: exactly INT64_MAX",
		fsig(Layout.funding((Layout.Q_MAX - 1) * U + 775807, -1)), "true|null|int:0|int:9223372036854775807")

	var sales := [refund_C_of(dev("G1")), refund_C_of(g1), refund_C_of(dev("S1")), refund_C_of(dev_status("G1", "heat_broken"))]
	var rs := Layout.sum_C(sales)
	eq("several sales: R = 36 + 18 + 30 + 0 = 84; zero coins, buy 0 → 84 C", [ssig(rs), fsig(Layout.funding(0, 0 - rs["v"]))], ["true|int:84", "true|null|int:0|int:84000000"])
	var none := Layout.sum_C([])
	eq("zero refund (no row sold): R = 0; coins 50 C, buy 50 → 0 left", [ssig(none), fsig(Layout.funding(50 * U, 50 - none["v"]))], ["true|int:0", "true|null|int:0|int:0"])
	var rmax: Array = []
	rmax.resize(936)
	rmax.fill(Dec.MAX_JSON_INT / 10)
	var bmax: Array = []
	bmax.resize(936)
	bmax.fill(6800)
	eq("§4.2 bounds: 936 x 900719925474099 = 843073850243756664, 936 x 6800 = 6364800, both checked sums",
		[ssig(Layout.sum_C(rmax)), ssig(Layout.sum_C(bmax))], ["true|int:843073850243756664", "true|int:6364800"])
	eq("checked sum refuses INT64_MAX + 1, a negative item and a float item (never wraps)",
		[ssig(Layout.sum_C([imax, 1])), ssig(Layout.sum_C([5, -1])), ssig(Layout.sum_C([5, 1.0])), ssig(Layout.sum_C([imax, 0]))],
		["false|int:0", "false|int:0", "false|int:0", "true|int:9223372036854775807"])
	eq("receipt net_C as canonical decimal strings (§4.2): 14, -36, -843073850243756664 round-trip",
		[Dec.fmt(14), Dec.fmt(-36), Dec.fmt(-843073850243756664), Dec.parse(Dec.fmt(-843073850243756664))["v"]],
		["14", "-36", "-843073850243756664", -843073850243756664])
	var t := Reasons.text(cat, {"code": "AMOUNT_RANGE", "arg": null})
	ok("reasons: AMOUNT_RANGE has its own Chinese text (not the code fallback)", t != "" and not t.contains("AMOUNT_RANGE"), t)
	var ts := Reasons.text(cat, {"code": "COINS_SHORT", "arg": 9223372036856})
	ok("reasons: COINS_SHORT shows a 13-digit shortfall exactly", ts.contains("9223372036856"), ts)


func refund_C_of(d: Dictionary) -> int:
	return Layout.refund_C(cat, d)["C"]


func dev_status(kind: String, st: String) -> Dictionary:
	var d := dev(kind)
	d["status"] = st
	return d


# ---------------------------------------------------------------- A01-ref: Python exact reference
static func val(x):
	if x.has("i"):
		var p := Dec.parse(x["i"])
		if not p["ok"]:
			push_error("case int not canonical: " + str(x["i"]))
		return p["v"]
	if x.has("f"):
		return float(x["f"])
	if x.has("s"):
		return String(x["s"])
	return null


static func want_f(w: Dictionary) -> String:
	var rs := "null"
	if w["reason"] != null:
		rs = w["reason"] + (":" + w["short_C"] if w["reason"] == "COINS_SHORT" else "")
	var est: String = "null" if w["est_coins_uC"] == null else "int:" + w["est_coins_uC"]
	return "%s|%s|int:%s|%s" % [str(w["ok"]), rs, w["short_C"], est]


func a01_reference(path: String) -> void:
	cur = "A01-ref"
	if not ok("reference case file given (--cases)", path != "" and FileAccess.file_exists(path), path):
		return
	var doc = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not ok("reference case file parses", typeof(doc) == TYPE_DICTIONARY and doc.has("refund"), path):
		return
	var kmis: Array = []
	for k in doc["kinds"]:
		var r: Dictionary = doc["kinds"][k]
		var life: int = 0 if r["life_running_s"] == null else int(r["life_running_s"])
		if not cat.kinds.has(k) or cat.kinds[k]["role"] != r["role"] or cat.kinds[k]["life_running_s"] != life:
			kmis.append(k)
	eq("reference read the same roles / lives as the catalog (%d kinds)" % doc["kinds"].size(), [kmis, doc["kinds"].size() == cat.kinds.size()], [[], true])
	var bad: Array = []
	var n := 0
	for c in doc["refund"]:
		var row := {}
		for k in c["row"]:
			row[k] = val(c["row"][k])
		var before := var_to_str(row)
		var got := refund(row)
		var want := "%s|int:%s|%s" % [str(c["want"]["ok"]), c["want"]["C"], c["want"]["err"]]
		if got != want or var_to_str(row) != before:
			bad.append([c["tag"], c["row"], got, want])
		n += 1
	eq("refund_C: %d / %d rows equal the reference, rows unchanged" % [n - bad.size(), n], [bad.slice(0, 20), n], [[], int(doc["counts"]["refund"])])
	bad = []
	n = 0
	for c in doc["funding"]:
		var got := fsig(Layout.funding(val({"i": c["coins_uC"]}), val({"i": c["net_C"]})))
		var want := want_f(c["want"])
		if got != want:
			bad.append([c["tag"], c["coins_uC"], c["net_C"], got, want])
		n += 1
	eq("funding: %d / %d (coins, net) pairs equal the reference" % [n - bad.size(), n], [bad.slice(0, 20), n], [[], int(doc["counts"]["funding"])])
	bad = []
	n = 0
	for c in doc["sum"]:
		var vals: Array = []
		for x in c["values"]:
			vals.append(val(x))
		var before := var_to_str(vals)
		var got := ssig(Layout.sum_C(vals))
		var want := "%s|int:%s" % [str(c["want"]["ok"]), c["want"]["v"]]
		if got != want or var_to_str(vals) != before:
			bad.append([c["tag"], got, want])
		n += 1
	eq("sum_C: %d / %d lists equal the reference, lists unchanged" % [n - bad.size(), n], [bad.slice(0, 20), n], [[], int(doc["counts"]["sum"])])


# ---------------------------------------------------------------- A01-nat: real commands and ticks
func a01_natural() -> void:
	cur = "A01-nat"
	var w := bootstrap()
	var g := World.device(w, 1)
	eq("bootstrap G1 #1 (Commands.build): kind, paid_C, life, status, refund 36",
		[g["kind"], g["paid_C"], g["life_ms"], g["status"], refund(g)], ["G1", 360, 600000, "ok", "true|int:36|"])
	var nong: Array = []
	for d in w["devices"]:
		if cat.kinds[d["kind"]]["role"] != "generator":
			nong.append([d["kind"], d["paid_C"], refund_C_of(d)])
	eq("bootstrap non-generators refund floor(paid_C / 10)", nong,
		[["C1", 50, 5], ["N1", 120, 12], ["N2", 80, 8], ["N3", 120, 12], ["N4", 80, 8], ["U1", 70, 7], ["R1", 140, 14]])
	var trail: Array = []
	var half := ""
	var pause := {}
	var ticks := 0
	while ticks < 2000 and World.device(w, 1)["status"] == "ok":
		var rep := Tick.step(cat, eco, w)
		ticks += 1
		g = World.device(w, 1)
		var want: int = 0 if g["status"] != "ok" else 360 * g["life_ms"] / 6000000
		var got := Layout.refund_C(cat, g)
		if not rep["ok"] or not got["ok"] or got["C"] != want:
			trail.append([w["t"], g["life_ms"], g["status"], got])
		if g["status"] == "ok" and g["life_ms"] == 300000:
			half = rsig(got)
		if g["status"] == "ok" and g["life_ms"] == 450000 and pause.is_empty():
			pause = pause_branch(w)
	eq("G1 natural wear, %d ticks to expiry: refund = floor(360 x life / 6000000) on every tick while ok" % ticks, trail, [])
	eq("G1 reached 300000 ms by ticks: 18 C", half, "true|int:18|")
	eq("G1 paused at 450000 ms (Commands.set_gen_on false): 27 C, and still 27 C with life kept after 20 ticks",
		[pause.get("ok"), pause.get("before"), pause.get("after"), pause.get("life"), pause.get("gen_on"), pause.get("status")],
		[true, "true|int:27|", "true|int:27|", 450000, false, "ok"])
	g = World.device(w, 1)
	eq("G1 expired by ticks: normal_expired, life 0, paid_C 360, refund 0",
		[g["status"], g["life_ms"], g["paid_C"], refund(g)], ["normal_expired", 0, 360, "true|int:0|"])
	w["coins_uC"] = Dec.fmt(uc(w) + 1000 * U)
	var rr := Commands.repair(cat, w, 1, "normal_expired")
	w = rr["world"]
	g = World.device(w, 1)
	eq("normal repair started (Commands.repair): still normal_expired, under repair, refund 0",
		[rr["ok"], g["status"], g["repair"] != null, refund(g)], [true, "normal_expired", true, "true|int:0|"])
	var n := 0
	while World.device(w, 1)["repair"] != null and n < 20:
		Tick.step(cat, eco, w)
		n += 1
	g = World.device(w, 1)
	eq("repair finished by ticks: ok, paid_C 360 (repair fee not added), refund = floor(360 x life / 6000000)",
		[g["status"], g["paid_C"], refund(g)], ["ok", 360, "true|int:%d|" % (360 * g["life_ms"] / 6000000)])

	var wu := built_world(["T1-01"], [])
	wu["coins_uC"] = Dec.fmt(uc(wu) + 1000 * U)
	var c0 := uc(wu)
	var ur := Commands.upgrade(cat, wu, 1, 0)
	wu = ur["world"]
	g = World.device(wu, 1)
	eq("G1 upgraded L0→L1 (T1-01 researched, Commands.upgrade): 288 C charged, paid_C 360, refund 36",
		[ur["ok"], g["level"], c0 - uc(wu), g["paid_C"], refund(g)], [true, 1, 288 * U, 360, "true|int:36|"])
	for i in 300:
		Tick.step(cat, eco, wu)
	g = World.device(wu, 1)
	eq("upgraded G1 after 300 ticks: refund = floor(360 x life / 6000000), level not counted",
		[g["status"], g["level"], refund(g)], ["ok", 1, "true|int:%d|" % (360 * g["life_ms"] / 6000000)])

	var wh := built_world(T2_PATH, [["G4", 5, 6, 0]])
	var g4 := World.device(wh, 9)
	eq("G4 #9 built uncooled (Commands.build on the T2 path): paid 1400, life 900000, no adjacent cooler, refund 140",
		[g4["kind"], g4["paid_C"], g4["life_ms"], Commands.adjacent_coolers(cat, wh, "F01", "G4", 5, 6, 0), refund(g4)],
		["G4", 1400, 900000, [], "true|int:140|"])
	trail = []
	ticks = 0
	while ticks < 3000 and World.device(wh, 9)["status"] == "ok":
		var rep := Tick.step(cat, eco, wh)
		ticks += 1
		g4 = World.device(wh, 9)
		var want: int = 0 if g4["status"] != "ok" else 1400 * g4["life_ms"] / 9000000
		var got := Layout.refund_C(cat, g4)
		if not rep["ok"] or not got["ok"] or got["C"] != want:
			trail.append([wh["t"], g4["life_ms"], g4["heat_mH"], g4["status"], got])
	eq("G4 overheating by ticks (%d): refund = floor(1400 x life / 9000000) on every tick while ok" % ticks, trail, [])
	g4 = World.device(wh, 9)
	eq("G4 heat_broken by ticks: life 0, refund 0", [g4["status"], g4["life_ms"], refund(g4)], ["heat_broken", 0, "true|int:0|"])
	wh["coins_uC"] = Dec.fmt(uc(wh) + 10000 * U)
	var hr := Commands.repair(cat, wh, 9, "heat_broken")
	g4 = World.device(hr["world"], 9)
	eq("thermal repair started: still heat_broken, repair kind thermal, refund 0",
		[hr["ok"], g4["status"], g4["repair"]["kind"] if g4["repair"] != null else null, refund(g4)], [true, "heat_broken", "thermal", "true|int:0|"])

	# Three more G1 give the field surplus output, so the battery charges by ticks (FT-04 storage rule).
	var ws := built_world(T2_PATH, [])
	ws["coins_uC"] = Dec.fmt(10000 * U)
	var placed: Array = []
	for kind in ["G1", "G1", "G1", "S1"]:
		var r := place_first(ws, kind)
		placed.append(r["ok"])
		if r["ok"]:
			ws = r["world"]
	var sid: int = ws["next_device_id"] - 1
	var s1 := World.device(ws, sid)
	var r0 := refund(s1)
	for i in 30:
		Tick.step(cat, eco, ws)
	s1 = World.device(ws, sid)
	eq("S1 built after 3 more G1 (Commands.build): paid 300, refund 30; charged by 30 ticks (stock %d mE > 0), still 30" % s1.get("stock_mE", -1),
		[placed, s1.get("kind"), s1.get("paid_C"), r0, s1.get("stock_mE", 0) > 0, refund(s1)],
		[[true, true, true, true], "S1", 300, "true|int:30|", true, "true|int:30|"])
	var full := s1.duplicate(true)
	full["stock_mE"] = 600000
	full["level"] = 2
	eq("constructed: S1 at L2 with a full 600000 mE stock still refunds floor(300 / 10) = 30 (stock and level not counted)",
		refund(full), "true|int:30|")


## Commands.build of `kind` on the first F01 anchor (row-major, rotation 0) where it is legal.
func place_first(w: Dictionary, kind: String) -> Dictionary:
	for y in 32:
		for x in 32:
			var r := Commands.build(cat, w, "F01", kind, x, y, 0)
			if r["ok"]:
				return r
	return {"ok": false}


func pause_branch(w0: Dictionary) -> Dictionary:
	var r := Commands.set_gen_on(cat, w0, 1, false)
	var wp: Dictionary = r["world"]
	var before := refund(World.device(wp, 1))
	for i in 20:
		Tick.step(cat, eco, wp)
	var g := World.device(wp, 1)
	return {"ok": r["ok"], "before": before, "after": refund(g), "life": g["life_ms"], "gen_on": g["gen_on"], "status": g["status"]}


# ---------------------------------------------------------------- A01-load: through the save codec
func a01_load() -> void:
	cur = "A01-load"
	var w := bootstrap()
	World.device(w, 1)["paid_C"] = Dec.MAX_JSON_INT
	var v := World.validate(cat, w)
	var dr: Dictionary = Codec.decode(cat, Codec.envelope_bytes(w))
	var gl: Dictionary = World.device(dr["world"], 1) if dr["kind"] == "valid" else {"kind": "G1"}
	eq("save with G1 paid_C 2^53-1: valid world, encoded + decoded valid, paid_C int, refund 900719925474099",
		[v, dr["kind"], typeof(gl.get("paid_C")), refund(gl)], [[], "valid", TYPE_INT, "true|int:900719925474099|"])
	World.device(w, 1)["paid_C"] = Dec.MAX_JSON_INT + 1
	var dr2: Dictionary = Codec.decode(cat, Codec.envelope_bytes(w))
	eq("paid_C 2^53: the save is refused at load (invalid), refund_C refuses the row (not clamped)",
		[dr2["kind"], refund(World.device(w, 1))], ["invalid", "false|int:0|paid_C"])
	var wl := bootstrap()
	World.device(wl, 1)["life_ms"] = 1
	var d3: Dictionary = Codec.decode(cat, Codec.envelope_bytes(wl))
	eq("save with G1 life 1 ms: decoded valid, refund floor(360 / 6000000) = 0, ok",
		[d3["kind"], refund(World.device(d3["world"], 1)) if d3["kind"] == "valid" else ""], ["valid", "true|int:0|"])


# ---------------------------------------------------------------- A02 / A05 helpers
func tg(kind: String, x: int, y: int, rot := 0) -> Dictionary:
	return {"kind": kind, "x": x, "y": y, "rot": rot}


static func why(code: String, arg = null) -> Dictionary:
	return {"code": code, "arg": arg}


static func overlap(a: Dictionary, b: Dictionary) -> Dictionary:
	return why("OCCUPIED", {"a": a, "b": b})


## The rows of field fid as layout targets, without the ids in drop, moves[id] = [x, y, rot] applied,
## then add appended.
func plan(w: Dictionary, drop := [], add := [], moves := {}, fid := "F01") -> Array:
	var out: Array = []
	for d in w["devices"]:
		if d["field"] != fid or d["id"] in drop:
			continue
		var m: Array = moves.get(d["id"], [d["x"], d["y"], d["rot"]])
		out.append(tg(d["kind"], m[0], m[1], m[2]))
	out.append_array(add)
	return out


func lq(w: Dictionary, items, fid := "F01") -> Dictionary:
	return Layout.quote(cat, eco, w, {"field": fid, "items": items})


func risks_of(w: Dictionary, items) -> Array:
	return lq(w, items)["risks"]


func reasons_of(field, items) -> Array:
	return Layout.normalize_intent(cat, field, items)["reasons"]


## Quote lines as "op#id kind from>target" (id "-" for a buy), all or one kind.
static func lsig_of(q: Dictionary, kind := "") -> Array:
	var out: Array = []
	for l in q["lines"]:
		if kind != "" and l["kind"] != kind:
			continue
		var s: String = "%s#%s %s" % [l["op"], "-" if l["id"] == null else str(l["id"]), l["kind"]]
		if l["from"] != null:
			s += " %d,%d,%d" % [l["from"]["x"], l["from"]["y"], l["from"]["rot"]]
		if l["target"] != null:
			s += ">%d,%d,%d" % [l["target"]["x"], l["target"]["y"], l["target"]["rot"]]
		out.append(s)
	return out


static func lsig(q: Dictionary) -> Array:
	return lsig_of(q, "")


static func ids_of(q: Dictionary) -> Array:
	var out: Array = []
	for l in q["lines"]:
		if l["id"] != null:
			out.append(l["id"])
	out.sort()
	return out


static func line_of(q: Dictionary, op: String, kind: String) -> Dictionary:
	for l in q["lines"]:
		if l["op"] == op and l["kind"] == kind:
			return l
	return {}


## Deterministic Fisher-Yates copy.
static func shuffled(a: Array, seed_v: int) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_v
	var b := a.duplicate(true)
	for i in range(b.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var t = b[i]
		b[i] = b[j]
		b[j] = t
	return b


static func with_devices(w: Dictionary, devs: Array) -> Dictionary:
	var c := w.duplicate(true)
	c["devices"] = devs
	return c


## Device id raised to to_level with Commands.upgrade (coins injected, then restored).
func upgraded(w: Dictionary, id: int, to_level: int) -> Dictionary:
	var c := w.duplicate(true)
	var coins: String = c["coins_uC"]
	c["coins_uC"] = Dec.fmt(100000 * U)
	for lv in range(World.device(c, id)["level"], to_level):
		var r := Commands.upgrade(cat, c, id, lv)
		if not r["ok"]:
			push_error("upgrade #%d %s" % [id, str(r["reasons"])])
			return {}
		c = r["world"]
	c["coins_uC"] = coins
	return c


func first_zone(fid: String, z: String) -> Vector2i:
	for y in cat.fields[fid]["h"]:
		for x in cat.fields[fid]["w"]:
			if cat.zone(fid, x, y) == z:
				return Vector2i(x, y)
	push_error("no zone %s cell in %s" % [z, fid])
	return Vector2i(-1, -1)


## A G4 and an R2 (both L3) that together fill a 2 x 3 block, found from the catalog shapes and placed
## with the block's corner at (5, 6).
func l_pair() -> Array:
	for r1 in 4:
		for r2 in 4:
			for dy in range(-2, 3):
				for dx in range(-2, 3):
					var at := {}
					for c in cat.cells("G4", r1):
						at[c] = true
					var clash := false
					for c in cat.cells("R2", r2):
						var p: Vector2i = c + Vector2i(dx, dy)
						if at.has(p):
							clash = true
						at[p] = true
					if clash:
						continue
					var lo := Vector2i(99, 99)
					var hi := Vector2i(-99, -99)
					for c in at:
						lo = Vector2i(mini(lo.x, c.x), mini(lo.y, c.y))
						hi = Vector2i(maxi(hi.x, c.x), maxi(hi.y, c.y))
					if (hi.x - lo.x + 1) * (hi.y - lo.y + 1) == 6:
						var base := Vector2i(5, 6) - lo
						return [tg("G4", base.x, base.y, r1), tg("R2", base.x + dx, base.y + dy, r2)]
	return []


# ---------------------------------------------------------------- A02-norm: §5.1 item 1
func a02_normalize() -> void:
	cur = "A02-norm"
	var wb := bootstrap()
	var rows: Array = []
	for d in wb["devices"]:
		rows.append([d["id"], d["kind"], d["x"], d["y"], d["rot"]])
	eq("bootstrap F01 (Commands.build, ids 1..8) as the A02 / A05 expectations assume", rows,
		[[1, "G1", 2, 2, 0], [2, "C1", 3, 3, 0], [3, "N1", 4, 2, 0], [4, "N2", 6, 2, 0], [5, "N3", 7, 2, 0],
		[6, "N4", 4, 5, 0], [7, "U1", 6, 5, 0], [8, "R1", 7, 5, 0]])
	var input := plan(wb)
	input.reverse()
	input.append_array([tg("C1", 9, 9), tg("C1", 5, 8), tg("C1", 9, 8)])
	var before := var_to_str(input)
	var n := Layout.normalize_intent(cat, "F01", input)
	eq("canonical order kind → y → x → rot, whatever the input order", [n["ok"], n["reasons"], n["items"]],
		[true, [], [tg("C1", 3, 3), tg("C1", 5, 8), tg("C1", 9, 8), tg("C1", 9, 9), tg("G1", 2, 2), tg("N1", 4, 2),
		tg("N2", 6, 2), tg("N3", 7, 2), tg("N4", 4, 5), tg("R1", 7, 5), tg("U1", 6, 5)]])
	n["items"][0]["x"] = 99
	eq("the normalised items are new dicts: changing them leaves the input unchanged", var_to_str(input), before)
	var ref := var_to_str(Layout.normalize_intent(cat, "F01", input))
	var moved: Array = []
	for s in 6:
		if var_to_str(Layout.normalize_intent(cat, "F01", shuffled(input, 40 + s))) != ref:
			moved.append(s)
	eq("6 shuffles of the same items normalise identically", moved, [])

	eq("unknown field: UNKNOWN_FIELD alone (F99, null, 7)", [reasons_of("F99", []), reasons_of(null, []), reasons_of(7, [tg("C1", 3, 7)])],
		[[why("UNKNOWN_FIELD", "F99")], [why("UNKNOWN_FIELD", null)], [why("UNKNOWN_FIELD", 7)]])
	eq("items not a list (string, dict, null): BAD_ITEM null", [reasons_of("F01", "C1"), reasons_of("F01", {}), reasons_of("F01", null)],
		[[why("BAD_ITEM")], [why("BAD_ITEM")], [why("BAD_ITEM")]])
	var bad := [tg("C1", 3, 7), {"kind": "C1", "x": 3, "y": 8}, {"kind": "C1", "x": 3, "y": 8, "rot": 0, "z": 1},
		{"kind": "C1", "x": 3.0, "y": 8, "rot": 0}, {"kind": 1, "x": 3, "y": 8, "rot": 0}, "C1",
		{"kind": "C1", "x": 3, "y": 8, "rot": "0"}, null]
	var nb := Layout.normalize_intent(cat, "F01", bad)
	eq("malformed items (missing / extra key, float x, int kind, a string, string rot, null): BAD_ITEM by input index; the good one kept",
		[nb["ok"], nb["reasons"], nb["items"]],
		[false, [why("BAD_ITEM", 1), why("BAD_ITEM", 2), why("BAD_ITEM", 3), why("BAD_ITEM", 4), why("BAD_ITEM", 5), why("BAD_ITEM", 6), why("BAD_ITEM", 7)], [tg("C1", 3, 7)]])
	eq("UNKNOWN_KIND and BAD_ROTATION (4, -1), in canonical item order",
		reasons_of("F01", [tg("G9", 3, 7), tg("C1", 3, 7, 4), tg("C1", 3, 8, -1)]),
		[why("BAD_ROTATION", 4), why("BAD_ROTATION", -1), why("UNKNOWN_KIND", "G9")])
	var big := 4611686018427387904
	var outs := [tg("C1", -1, 5), tg("C1", 16, 5), tg("C1", 5, 12), tg("C1", big, 5), tg("C1", 5, -big), tg("C1", INT64_MIN, 5), tg("C1", 5, Dec.INT64_MAX)]
	var want_o: Array = []
	for it in [tg("C1", 5, -big), tg("C1", INT64_MIN, 5), tg("C1", -1, 5), tg("C1", 16, 5), tg("C1", big, 5), tg("C1", 5, 12), tg("C1", 5, Dec.INT64_MAX)]:
		want_o.append(why("OUT_OF_FIELD", it))
	eq("anchors outside F01 (16 x 12), incl. ±2^62, INT64_MIN / MAX: OUT_OF_FIELD with the item, no wrap", reasons_of("F01", outs), want_o)
	eq("G1 across the field edge (2,-2) and (3,10): OUT_OF_FIELD and TERRAIN for each",
		reasons_of("F01", [tg("G1", 3, 10), tg("G1", 2, -2)]),
		[why("OUT_OF_FIELD", tg("G1", 2, -2)), why("TERRAIN", tg("G1", 2, -2)), why("OUT_OF_FIELD", tg("G1", 3, 10)), why("TERRAIN", tg("G1", 3, 10))])
	var water := first_zone("F02", "~")
	eq("terrain: F01 rock (5,0) and (0,5), F02 water %s: TERRAIN with the item" % str(water),
		[reasons_of("F01", [tg("C1", 0, 5), tg("C1", 5, 0)]), reasons_of("F02", [tg("C1", water.x, water.y)])],
		[[why("TERRAIN", tg("C1", 5, 0)), why("TERRAIN", tg("C1", 0, 5))], [why("TERRAIN", tg("C1", water.x, water.y))]])
	eq("one cell twice (exact duplicate): OCCUPIED {a, b}", reasons_of("F01", [tg("C1", 3, 7), tg("C1", 3, 7)]),
		[overlap(tg("C1", 3, 7), tg("C1", 3, 7))])
	eq("G1 (3,6) across C1 (3,7) and U1 (3,8): pairs C1-G1 and G1-U1, none for C1-U1",
		reasons_of("F01", [tg("U1", 3, 8), tg("G1", 3, 6), tg("C1", 3, 7)]),
		[overlap(tg("C1", 3, 7), tg("G1", 3, 6)), overlap(tg("G1", 3, 6), tg("U1", 3, 8))])
	eq("same anchor, rotations 1 and 0: one pair, rotation 0 first", reasons_of("F01", [tg("G1", 5, 6, 1), tg("G1", 5, 6, 0)]),
		[overlap(tg("G1", 5, 6, 0), tg("G1", 5, 6, 1))])
	eq("every reason listed: BAD_ITEM, then per sorted item, overlaps last",
		reasons_of("F01", [tg("C1", 3, 7), tg("C1", 5, 0), 5, tg("C1", 3, 7), tg("G9", 1, 1)]),
		[why("BAD_ITEM", 2), why("TERRAIN", tg("C1", 5, 0)), why("UNKNOWN_KIND", "G9"), overlap(tg("C1", 3, 7), tg("C1", 3, 7))])
	var qr := lq(wb, [tg("C1", 5, 0)])
	eq("quote of a refused intent: ok false, its reasons, no lines / issues / risks, funding null",
		[qr["ok"], qr["reasons"], qr["lines"], qr["issues"], qr["risks"], qr["funding"]], [false, [why("TERRAIN", tg("C1", 5, 0))], [], [], [], null])
	eq("quote of an intent that is not a dict: UNKNOWN_FIELD null", Layout.quote(cat, eco, wb, "F01")["reasons"], [why("UNKNOWN_FIELD", null)])

	var samples := [why("UNKNOWN_FIELD", "F99"), why("UNKNOWN_KIND", "G9"), why("BAD_ROTATION", 4), why("BAD_ITEM"), why("BAD_ITEM", 2),
		why("OUT_OF_FIELD", tg("C1", 16, 5)), why("TERRAIN", tg("C1", 5, 0)), overlap(tg("C1", 3, 7), tg("G1", 3, 6)),
		why("FIELD_DISABLED", "F02"), why("UNPURCHASED", "F01-E1"), why("TECH_MISSING", "T2-00"), why("ID_EXHAUSTED")]
	var fallback: Array = []
	for s in samples:
		var tx := Reasons.text(cat, s)
		if tx == "" or tx.contains(s["code"]):
			fallback.append([s["code"], tx])
	eq("reasons: every §5.1 refusal / issue code has its own Chinese text (not the code fallback)", fallback, [])
	var to := Reasons.text(cat, why("OUT_OF_FIELD", tg("C1", 16, 5)))
	var tt := Reasons.text(cat, why("TERRAIN", tg("C1", 5, 0)))
	ok("reasons: out of field / terrain name the target and never offer buying land",
		to.contains("C1") and to.contains("（16,5）") and tt.contains("（5,0）") and not (to + tt).contains("购") and not (to + tt).contains("扩建"), to + " / " + tt)
	var toc := Reasons.text(cat, overlap(tg("C1", 3, 7), tg("G1", 3, 6)))
	ok("reasons: an overlap names both targets", toc.contains("C1") and toc.contains("（3,7）") and toc.contains("G1") and toc.contains("（3,6）"), toc)
	ok("reasons: BAD_ITEM shows the 1-based item number", Reasons.text(cat, why("BAD_ITEM", 2)).contains("3"), Reasons.text(cat, why("BAD_ITEM", 2)))


# ---------------------------------------------------------------- A02-match: §5.1 items 2–5
func a02_match() -> void:
	cur = "A02-match"
	var wb := bootstrap()
	var q := lq(wb, plan(wb))
	eq("identity: every row kept, B = R = net = 0, no issue, no risk, balance unchanged",
		[q["ok"], lsig(q), q["buy_C"], q["refund_C"], q["net_C"], q["issues"], q["risks"], q["funding"]["est_coins_uC"]],
		[true, ["keep#2 C1 3,3,0>3,3,0", "keep#1 G1 2,2,0>2,2,0", "keep#3 N1 4,2,0>4,2,0", "keep#4 N2 6,2,0>6,2,0",
		"keep#5 N3 7,2,0>7,2,0", "keep#6 N4 4,5,0>4,5,0", "keep#8 R1 7,5,0>7,5,0", "keep#7 U1 6,5,0>6,5,0"], 0, 0, 0, [], [], uc(wb)])

	var wx := upgraded(built_world(["T1-01"], [["G1", 9, 2, 0]]), 1, 1)
	eq("setup: G1 #1 at L1 (Commands.upgrade) on (2,2), G1 #9 at L0 on (9,2)",
		[World.device(wx, 1)["level"], World.device(wx, 9)["level"], World.device(wx, 9)["x"]], [1, 0, 9])
	q = lq(wx, plan(wx, [1, 9], [tg("G1", 9, 2), tg("G1", 2, 7)]))
	eq("exact first: #9 keeps (9,2) although #1 has the higher level; #1 takes the other target",
		[lsig_of(q, "G1"), q["buy_C"], q["refund_C"]], [["keep#9 G1 9,2,0>9,2,0", "move#1 G1 2,2,0>2,7,0"], 0, 0])
	q = lq(wx, plan(wx, [], [], {1: [9, 2, 0], 9: [2, 2, 0]}))
	eq("two G1 trading places is the same set: both kept by the exact rule, no issue, no risk",
		[lsig_of(q, "G1"), q["issues"], q["risks"]], [["keep#1 G1 2,2,0>2,2,0", "keep#9 G1 9,2,0>9,2,0"], [], []])
	q = lq(wx, plan(wx, [1, 9], [tg("G1", 2, 7), tg("G1", 3, 7), tg("G1", 5, 7)]))
	eq("three targets, two rows: each row used once (L1 #1 first), the third bought at L0 for 360 C",
		[lsig_of(q, "G1"), line_of(q, "buy", "G1").get("level"), q["buy_C"]],
		[["move#1 G1 2,2,0>2,7,0", "move#9 G1 9,2,0>3,7,0", "buy#- G1>5,7,0"], 0, 360])

	var to2 := [tg("G1", 2, 7), tg("G1", 3, 7)]
	var wl0 := built_world(["T1-01"], [["G1", 9, 2, 0], ["G1", 9, 6, 0]])
	q = lq(wl0, plan(wl0, [1, 9, 10], to2))
	eq("no exact match, all L0: ids ascending take the targets in y / x order, the last row is sold",
		lsig_of(q, "G1"), ["move#1 G1 2,2,0>2,7,0", "move#9 G1 9,2,0>3,7,0", "sell#10 G1 9,6,0"])
	var wl := upgraded(built_world(T4_PATH + ["T4-01"], [["G1", 9, 2, 0], ["G1", 9, 6, 0]]), 10, 2)
	q = lq(wl, plan(wl, [1, 9, 10], to2))
	eq("#10 at L2 (Commands.upgrade twice) first by level, then #1 before #9 by id; #9 sold",
		lsig_of(q, "G1"), ["move#10 G1 9,6,0>2,7,0", "move#1 G1 2,2,0>3,7,0", "sell#9 G1 9,2,0"])

	var rich := plan(wl, [1, 9, 10, 7], [tg("G1", 2, 7), tg("G1", 3, 7), tg("G1", 5, 7), tg("C1", 3, 2), tg("C1", 6, 8)], {8: [9, 9, 0]})
	q = lq(wl, rich)
	eq("mixed plan (3 G1 re-placed, U1 sold, R1 moved, 2 C1 bought): lines, totals, issues, funding",
		[lsig(q), q["buy_C"], q["refund_C"], q["net_C"], q["issues"], fsig(q["funding"])],
		[["buy#- C1>3,2,0", "keep#2 C1 3,3,0>3,3,0", "buy#- C1>6,8,0", "move#10 G1 9,6,0>2,7,0", "move#1 G1 2,2,0>3,7,0",
		"move#9 G1 9,2,0>5,7,0", "keep#3 N1 4,2,0>4,2,0", "keep#4 N2 6,2,0>6,2,0", "keep#5 N3 7,2,0>7,2,0", "keep#6 N4 4,5,0>4,5,0",
		"move#8 R1 7,5,0>9,9,0", "sell#7 U1 6,5,0"], 100, 7, 93, [], "true|null|int:0|int:887000000"])
	eq("mixed plan: every row id appears in exactly one line", ids_of(q), [1, 2, 3, 4, 5, 6, 7, 8, 9, 10])
	eq("mixed plan risks: CHAIN_BREAK (U1), G1 #1 loses C1 #2, G1 #9 gains the bought C1 (6,8)", q["risks"],
		[{"code": "CHAIN_BREAK", "ids": [7], "before": ALL5, "after": ALL4},
		{"code": "COOLING_CHANGE", "ids": [1], "before": [2], "after": [], "after_new": []},
		{"code": "COOLING_CHANGE", "ids": [9], "before": [], "after": [], "after_new": [tg("C1", 6, 8)]}])
	var multi := plan(wl, [2, 7, 8, 9])
	for p in [rich, multi]:
		var base := var_to_str(lq(wl, p))
		var differ: Array = []
		for s in 6:
			if var_to_str(lq(with_devices(wl, shuffled(wl["devices"], 100 + s)), shuffled(p, 200 + s))) != base:
				differ.append(s)
		eq("6 shuffles of the world rows and of the intent items give the identical quote (%d targets)" % p.size(), differ, [])

	q = lq(wb, plan(wb, [], [], {7: [7, 5, 0], 8: [6, 5, 0]}))
	eq("U1 #7 and R1 #8 swap cells: two moves, no issue, no risk, nothing bought or sold",
		[lsig(q).slice(6), q["buy_C"], q["refund_C"], q["issues"], q["risks"]], [["move#8 R1 7,5,0>6,5,0", "move#7 U1 6,5,0>7,5,0"], 0, 0, [], []])
	q = lq(wb, plan(wb, [], [], {1: [2, 3, 0], 2: [2, 2, 0]}))
	eq("G1 #1 one cell down over its own cells, C1 #2 into G1's old top cell: legal; C1 still touches G1, no risk",
		[lsig(q).slice(0, 2), q["issues"], q["risks"]], [["move#2 C1 3,3,0>2,2,0", "move#1 G1 2,2,0>2,3,0"], [], []])
	q = lq(wb, plan(wb, [7], [tg("C1", 6, 5)]))
	eq("U1 #7 sold and a C1 bought on its cell: legal (own cells are freed first)",
		[lsig(q)[1], lsig(q).back(), q["buy_C"], q["refund_C"], q["net_C"], q["issues"]], ["buy#- C1>6,5,0", "sell#7 U1 6,5,0", 50, 7, 43, []])
	q = lq(wb, plan(wb, [], [tg("C1", 6, 2)], {4: [9, 2, 0]}))
	eq("N2 #4 moved away and a C1 bought on its old cell: legal",
		[lsig(q)[0], lsig_of(q, "N2"), q["issues"]], ["buy#- C1>6,2,0", ["move#4 N2 6,2,0>9,2,0"], []])

	var wt := built_world(T4_PATH, [])
	var kinds := ["U2", "G2", "G3", "G4", "C3", "S3", "R2"]
	var holes := {}
	var want_h := {}
	var bad_fit: Array = []
	var bad_clash: Array = []
	for kind in kinds:
		for rot in 4:
			var cells: Array = cat.cells(kind, rot)
			var sz: Vector2i = cat.size(kind, rot)
			var fill: Array = []
			for yy in sz.y:
				for xx in sz.x:
					if not (Vector2i(xx, yy) in cells):
						fill.append(tg("C1", 5 + xx, 6 + yy))
			holes["%s/%d" % [kind, rot]] = fill.size()
			want_h["%s/%d" % [kind, rot]] = {"G4": 1, "R2": 1, "C3": 2}.get(kind, 0)
			var piece := tg(kind, 5, 6, rot)
			var qh := lq(wt, plan(wt, [], [piece] + fill))
			if not qh["ok"] or not qh["issues"].is_empty() or lsig_of(qh, kind) != ["buy#- %s>5,6,%d" % [kind, rot]] \
					or lsig_of(qh, "C1").size() != fill.size() + 1:
				bad_fit.append([kind, rot, qh["reasons"], qh["issues"], lsig_of(qh, kind)])
			var c0: Vector2i = cells[cells.size() - 1]
			var on := tg("C1", 5 + c0.x, 6 + c0.y)
			var rn := reasons_of("F01", plan(wt, [], [piece, on]))
			if rn != [overlap(on, piece)]:
				bad_clash.append([kind, rot, rn])
	eq("holes (bounding box minus footprint): one per L3 (G4, R2), two per T4 (C3), none for the others, each rotation", holes, want_h)
	eq("7 kinds x 4 rotations bought at (5,6) with a C1 in every hole: ok, no issue, one buy line each", bad_fit, [])
	eq("the same with a C1 on a footprint cell instead: exactly OCCUPIED {C1, piece}", bad_clash, [])
	var pair := l_pair()
	ok("content: a G4 / R2 rotation pair that fills a 2 x 3 block exists", pair.size() == 2, "")
	if pair.size() == 2:
		var qi := lq(wt, plan(wt, [], pair))
		eq("G4 and R2 interlocked, each in the other's hole %s: ok, no issue, both bought" % str(pair),
			[qi["ok"], qi["issues"], lsig_of(qi, "G4").size(), lsig_of(qi, "R2").size()], [true, [], 1, 1])
	var wr := built_world(T2_PATH, [["G4", 5, 6, 0]])
	var turned: Array = []
	for rot in 4:
		var qt := lq(wr, plan(wr, [], [], {9: [5, 6, rot]}))
		turned.append([lsig_of(qt, "G4"), qt["issues"]])
	eq("G4 #9 turned in place to rotations 0..3: keep, then moves over its own cells, no issue", turned,
		[[["keep#9 G4 5,6,0>5,6,0"], []], [["move#9 G4 5,6,0>5,6,1"], []], [["move#9 G4 5,6,0>5,6,2"], []], [["move#9 G4 5,6,0>5,6,3"], []]])

	var wf := built_world(T2_PATH, [])
	World.field_rec(wf, "F02")["enabled"] = true
	wf["coins_uC"] = Dec.fmt(uc(wf) + 1000 * U)
	var a := first_zone("F02", "0")
	var rb := Commands.build(cat, wf, "F02", "C1", a.x, a.y, 0)
	ok("setup: F02 switched on in a copy (constructed: no activation command yet), C1 #9 built there (Commands.build)", rb["ok"], rb["reasons"])
	if rb["ok"]:
		wf = rb["world"]
		eq("F01 quotes never list the F02 row (identity keeps 1..8, empty F01 sells 1..8); the F02 quote keeps #9 only",
			[ids_of(lq(wf, plan(wf))), ids_of(lq(wf, [])), lsig(lq(wf, plan(wf, [], [], {}, "F02"), "F02"))],
			[[1, 2, 3, 4, 5, 6, 7, 8], [1, 2, 3, 4, 5, 6, 7, 8], ["keep#9 C1 %d,%d,0>%d,%d,0" % [a.x, a.y, a.x, a.y]]])


# ---------------------------------------------------------------- A02-issue: what blocks apply
func a02_issues() -> void:
	cur = "A02-issue"
	var wn := World.new_world(cat, 0)
	var a := first_zone("F02", "0")
	var q0 := lq(wn, [], "F02")
	var q1 := lq(wn, [tg("C1", a.x, a.y)], "F02")
	eq("F02 not switched on (new world): quoted, FIELD_DISABLED, for an empty plan and for a C1",
		[q0["ok"], q0["issues"], q1["ok"], q1["issues"]], [true, [why("FIELD_DISABLED", "F02")], true, [why("FIELD_DISABLED", "F02")]])
	var wb := bootstrap()
	var q := lq(wb, plan(wb, [], [tg("C1", 12, 4), tg("C1", 1, 2)]))
	eq("C1 on zone 2 and on zone 1: UNPURCHASED F01-E1, F01-E2 (by eid); still quoted",
		[q["ok"], q["issues"], q["buy_C"]], [true, [why("UNPURCHASED", "F01-E1"), why("UNPURCHASED", "F01-E2")], 100])
	eq("N1 across zone 0 and zone 1 at (9,6): one UNPURCHASED F01-E1", lq(wb, plan(wb, [], [tg("N1", 9, 6)]))["issues"], [why("UNPURCHASED", "F01-E1")])
	eq("an own row moved onto unbought land (C1 #2 to (1,2)) counts too", lq(wb, plan(wb, [], [], {2: [1, 2, 0]}))["issues"], [why("UNPURCHASED", "F01-E1")])
	var we := built_world(["T1-01"], [])
	we["coins_uC"] = Dec.fmt(uc(we) + 1000 * U)
	var be := Commands.buy_expansion(cat, we, "F01", "F01-E1")
	ok("setup: F01-E1 bought (Commands.buy_expansion)", be["ok"], be["reasons"])
	if be["ok"]:
		eq("after buying F01-E1 only F01-E2 is reported", lq(be["world"], plan(be["world"], [], [tg("C1", 12, 4), tg("C1", 1, 2)]))["issues"],
			[why("UNPURCHASED", "F01-E2")])
	eq("bootstrap research only: buying two G4 and a C3: TECH_MISSING T2-00, T4-00 (once each, by node)",
		lq(wb, plan(wb, [], [tg("G4", 5, 6), tg("C3", 7, 6), tg("G4", 5, 8)]))["issues"], [why("TECH_MISSING", "T2-00"), why("TECH_MISSING", "T4-00")])
	var wg := built_world(T2_PATH, [["G4", 5, 6, 0]])
	wg["researched"] = ["T1-00"]
	eq("constructed: research cut back to T1-00; moving G4 #9 needs no research, buying another G4 does",
		[lq(wg, plan(wg, [], [], {9: [7, 6, 0]}))["issues"], lq(wg, plan(wg, [], [tg("G4", 7, 6)]))["issues"]], [[], [why("TECH_MISSING", "T2-00")]])
	var wi := bootstrap()
	wi["next_device_id"] = Dec.MAX_JSON_INT - 1
	var wj := wi.duplicate(true)
	wj["next_device_id"] = Dec.MAX_JSON_INT
	eq("constructed next id 2^53-2: one new device fits (as Commands.build), two do not; next id 2^53-1: one does not (Commands.build agrees), moves / sells only are fine",
		[lq(wi, plan(wi, [], [tg("C1", 9, 9)]))["issues"], Commands.build(cat, wi, "F01", "C1", 9, 9, 0)["ok"],
		lq(wi, plan(wi, [], [tg("C1", 9, 9), tg("C1", 9, 8)]))["issues"], lq(wj, plan(wj, [], [tg("C1", 9, 9)]))["issues"],
		Commands.build(cat, wj, "F01", "C1", 9, 9, 0)["reasons"], lq(wj, plan(wj, [7], [], {8: [9, 9, 0]}))["issues"]],
		[[], true, [why("ID_EXHAUSTED")], [why("ID_EXHAUSTED")], [why("ID_EXHAUSTED")], []])
	var wa := bootstrap()
	World.field_rec(wa, "F01")["enabled"] = false
	wa["next_device_id"] = Dec.MAX_JSON_INT
	eq("constructed (F01 switched off, ids used up): FIELD_DISABLED, UNPURCHASED, TECH_MISSING, ID_EXHAUSTED in this order",
		lq(wa, plan(wa, [], [tg("G4", 5, 6), tg("C1", 12, 4), tg("C1", 1, 2)]))["issues"],
		[why("FIELD_DISABLED", "F01"), why("UNPURCHASED", "F01-E1"), why("UNPURCHASED", "F01-E2"), why("TECH_MISSING", "T2-00"), why("ID_EXHAUSTED")])
	var wc := bootstrap()
	wc["coins_uC"] = "0"
	var qc := lq(wc, plan(wc, [8], [tg("C1", 9, 9)]))
	eq("constructed coins 0: sell R1 (14 C), buy C1 (50 C): net 36, funding COINS_SHORT 36, not an issue",
		[qc["buy_C"], qc["refund_C"], qc["net_C"], fsig(qc["funding"]), qc["issues"]], [50, 14, 36, "false|COINS_SHORT:36|int:36|null", []])
	var qs := lq(wb, plan(wb, [1, 2], [tg("N1", 5, 7)]))
	eq("bootstrap (980 C): sell G1 36 + C1 5, buy N1 120: B 120, R 41, net 79, 901 C left",
		[qs["buy_C"], qs["refund_C"], qs["net_C"], fsig(qs["funding"])], [120, 41, 79, "true|null|int:0|int:901000000"])
	eq("line objects: a sell (from, condition, refund) and a buy (id null, level 0, catalog price)",
		[line_of(qs, "sell", "G1"), line_of(qs, "buy", "N1")],
		[{"op": "sell", "id": 1, "kind": "G1", "level": 0, "condition_class": "ok", "repair_class": "none", "from": {"x": 2, "y": 2, "rot": 0},
		"target": null, "refund_C": 36, "purchase_C": 0},
		{"op": "buy", "id": null, "kind": "N1", "level": 0, "condition_class": "non_g", "repair_class": "none", "from": null,
		"target": {"x": 5, "y": 7, "rot": 0}, "refund_C": 0, "purchase_C": 120}])


# ---------------------------------------------------------------- A05: §5.2 risks
func a05_risks() -> void:
	cur = "A05"
	var wb := bootstrap()
	var rs8 := {"code": "RESEARCH_STOP", "ids": [8], "before": [8], "after": []}
	eq("identity: no risk", risks_of(wb, plan(wb)), [])
	eq("sell R1 #8 only: RESEARCH_STOP alone, no CHAIN_BREAK", risks_of(wb, plan(wb, [8])), [rs8])
	eq("sell U1 #7 only: CHAIN_BREAK (customer), no RESEARCH_STOP", risks_of(wb, plan(wb, [7])),
		[{"code": "CHAIN_BREAK", "ids": [7], "before": ALL5, "after": ALL4}])
	eq("sell N2 #4: CHAIN_BREAK (transmission)", risks_of(wb, plan(wb, [4])),
		[{"code": "CHAIN_BREAK", "ids": [4], "before": ALL5, "after": ["step_up", "step_down", "distribution", "customer"]}])
	eq("sell N1..N4: one CHAIN_BREAK with the four stage rows", risks_of(wb, plan(wb, [3, 4, 5, 6])),
		[{"code": "CHAIN_BREAK", "ids": [3, 4, 5, 6], "before": ALL5, "after": ["customer"]}])
	eq("sell U1 and R1: two separate risks, by code", risks_of(wb, plan(wb, [7, 8])),
		[{"code": "CHAIN_BREAK", "ids": [7], "before": ALL5, "after": ALL4}, rs8])
	eq("empty field: CHAIN_BREAK for all five classes and RESEARCH_STOP; nothing for the sold G1 / C1", risks_of(wb, []),
		[{"code": "CHAIN_BREAK", "ids": [3, 4, 5, 6, 7], "before": ALL5, "after": []}, rs8])
	eq("R1 #8 moved: no risk", risks_of(wb, plan(wb, [], [], {8: [9, 9, 0]})), [])
	var wt := built_world(["T1-01", "T1-02", "T2-00", "T3-00"], [])
	eq("R1 sold with R2 bought / U1 sold with U2 bought: the class stays, no RESEARCH_STOP / CHAIN_BREAK",
		[risks_of(wt, plan(wt, [8], [tg("R2", 5, 7)])), risks_of(wt, plan(wt, [7], [tg("U2", 9, 6)]))], [[], []])

	var ws := built_world(T2_PATH, [["S1", 9, 9, 0], ["S1", 9, 8, 0]])
	World.device(ws, 10)["stock_mE"] = 1500
	eq("sell S1 #9 (empty) and #10 (constructed 1500 mE): STOCK_LOSS zero / nonzero, by id", risks_of(ws, plan(ws, [9, 10])),
		[{"code": "STOCK_LOSS", "ids": [9], "stock": "zero"}, {"code": "STOCK_LOSS", "ids": [10], "stock": "nonzero"}])
	eq("S1 #10 moved with its stock: no risk", risks_of(ws, plan(ws, [], [], {10: [5, 8, 0]})), [])

	var wu := upgraded(upgraded(built_world(["T1-01"], []), 1, 1), 2, 1)
	eq("sell G1 #1 at L1 (Commands.upgrade): UPGRADE_LOSS level 1; a sold generator has no cooling risk",
		risks_of(wu, plan(wu, [1])), [{"code": "UPGRADE_LOSS", "ids": [1], "level": 1}])
	eq("sell C1 #2 at L1: COOLING_CHANGE for G1 #1 and UPGRADE_LOSS #2, by code", risks_of(wu, plan(wu, [2])),
		[{"code": "COOLING_CHANGE", "ids": [1], "before": [2], "after": [], "after_new": []}, {"code": "UPGRADE_LOSS", "ids": [2], "level": 1}])
	eq("sell C1 #2 (L1), U1, R1: four risks sorted by code", risks_of(wu, plan(wu, [2, 7, 8])),
		[{"code": "CHAIN_BREAK", "ids": [7], "before": ALL5, "after": ALL4},
		{"code": "COOLING_CHANGE", "ids": [1], "before": [2], "after": [], "after_new": []}, rs8,
		{"code": "UPGRADE_LOSS", "ids": [2], "level": 1}])
	var wl2 := upgraded(built_world(T4_PATH + ["T4-01"], []), 7, 2)
	eq("sell U1 #7 at L2: CHAIN_BREAK and UPGRADE_LOSS level 2", risks_of(wl2, plan(wl2, [7])),
		[{"code": "CHAIN_BREAK", "ids": [7], "before": ALL5, "after": ALL4}, {"code": "UPGRADE_LOSS", "ids": [7], "level": 2}])

	var rep := {}
	for st in ["normal_expired", "heat_broken"]:
		var wr := bootstrap()
		World.device(wr, 1)["status"] = st
		World.device(wr, 1)["life_ms"] = 0
		wr["coins_uC"] = Dec.fmt(10000 * U)
		var rq := Commands.repair(cat, wr, 1, st)
		var qs := lq(rq["world"], plan(rq["world"], [1]))
		var qm := lq(rq["world"], plan(rq["world"], [], [], {1: [2, 3, 0]}))
		var qb := lq(wr, plan(wr, [1]))
		var mv := line_of(qm, "move", "G1")
		rep[st] = [rq["ok"], qs["risks"], line_of(qs, "sell", "G1").get("refund_C"), qm["risks"], mv.get("condition_class"), mv.get("repair_class"),
			qb["risks"], line_of(qb, "sell", "G1").get("condition_class")]
	eq("constructed broken G1 #1, then Commands.repair: sold under repair → REPAIR_LOSS (refund 0); moved under repair → no risk, line keeps the classes; sold broken without repair → no risk",
		rep, {"normal_expired": [true, [{"code": "REPAIR_LOSS", "ids": [1], "repair_class": "normal"}], 0, [], "normal_expired", "normal", [], "normal_expired"],
		"heat_broken": [true, [{"code": "REPAIR_LOSS", "ids": [1], "repair_class": "thermal"}], 0, [], "heat_broken", "thermal", [], "heat_broken"]})

	var lost := {"code": "COOLING_CHANGE", "ids": [1], "before": [2], "after": [], "after_new": []}
	eq("C1 #2 moved away to (9,9): G1 #1 loses cooler 2", risks_of(wb, plan(wb, [], [], {2: [9, 9, 0]})), [lost])
	eq("C1 #2 moved to (3,2), still next to G1 #1: no risk", risks_of(wb, plan(wb, [], [], {2: [3, 2, 0]})), [])
	eq("G1 #1 moved to (2,7), away from C1 #2: COOLING_CHANGE", risks_of(wb, plan(wb, [], [], {1: [2, 7, 0]})), [lost])
	eq("C1 #2 sold: G1 #1 loses it", risks_of(wb, plan(wb, [2])), [lost])
	eq("a C1 bought at (3,4) next to G1 #1: after_new lists it", risks_of(wb, plan(wb, [], [tg("C1", 3, 4)])),
		[{"code": "COOLING_CHANGE", "ids": [1], "before": [2], "after": [2], "after_new": [tg("C1", 3, 4)]}])
	eq("a G1 bought at (3,4) next to C1 #2: a new generator carries no cooling risk", risks_of(wb, plan(wb, [], [tg("G1", 3, 4)])), [])
	eq("G1 #1 sold: no COOLING_CHANGE", risks_of(wb, plan(wb, [1])), [])

	var intent := {"field": "F01", "items": shuffled(plan(wu, [2, 7, 8], [tg("C1", 3, 4), tg("G1", 5, 7)], {1: [2, 6, 0]}), 3)}
	var w0 := var_to_str(wu)
	var i0 := var_to_str(intent)
	var qa := Layout.quote(cat, eco, wu, intent)
	var qb2 := Layout.quote(cat, eco, wu, intent)
	eq("quote leaves the world and the intent unchanged (var_to_str before / after) and repeats exactly",
		[qa["ok"], qa["risks"].size() > 0, var_to_str(wu) == w0, var_to_str(intent) == i0, var_to_str(qa) == var_to_str(qb2)], [true, true, true, true, true])
	qa["items"][0]["x"] = 77
	for l in qa["lines"]:
		if l["from"] != null:
			l["from"]["x"] = 77
		if l["target"] != null:
			l["target"]["x"] = 77
	for rk in qa["risks"]:
		rk["ids"].append(77)
	eq("the quote shares no container with the world or the intent (its items / lines / risks changed afterwards)",
		[var_to_str(wu) == w0, var_to_str(intent) == i0], [true, true])
