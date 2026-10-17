extends SceneTree
## FT-07 headless model runner (kickoff checklist v0.2 @ b697872, §9 A). This batch (S1a): A01, the §4
## refund / C-level total / funding protocol of src/formal/model/layout.gd.
## A01-fix  the §4.3 examples and the §4.2 content bounds, restated here as literals.
## A01-ref  every case of the Python exact reference tests/formal/ft07_a01_ref.py (big integers, direct
##          formulas paid*life//(10*lmax) and coins - net*10^6), compared exactly as decimal strings.
## A01-nat  natural progress with real commands and ticks: build, wear to half life and expiry, pause,
##          upgrade, repair (fee not refunded), overheat to heat_broken, storage.
## A01-load a boundary row through the save codec; 2^53 refused at load and by refund_C.
## Not in this batch: ID / rev / log t bounds and "failure changes nothing", which need apply (S2).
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
