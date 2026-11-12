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
## S2: A03 / A04, the §6.1 rows 6–9 / §7.2 pure apply and the §7.1 quote_key / §8 intent_hash.
## A03       one transaction: kept columns, new L0 rows with consecutive ids, one net settlement, field_rev once,
##           A03 only on a real anchor / rot change, the §7.2 log entry and its FIFO 32; every refusal (nonce / key
##           format, nonce in the log, reconfirm, coins, amount, ID / rev / log t bounds, invariant) leaves the
##           world as it was; reconfirm on a changed world, none on natural wear / coins.
## A04       the key document field by field: what must change the key and what must not (U-05 / §7.1).
## Worlds come from the bootstrap via Commands / Tech / Tick; rows set by hand are labelled "constructed".
## Not in this batch: nonce issue / receipt replay / state gates / strict log load (Session, S3).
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
	a03_apply()
	a04_key()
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


# ---------------------------------------------------------------- A03 / A04 helpers
## Nonce n as 32 lowercase hex digits.
static func nonce(n: int) -> String:
	return String.num_int64(n, 16).lpad(32, "0")


static func hex64(v) -> bool:
	return typeof(v) == TYPE_STRING and RegEx.create_from_string("^[0-9a-f]{64}$").search(v) != null


func f01(w: Dictionary) -> Dictionary:
	return World.field_rec(w, "F01")


## Layout.apply of items on F01 of w with nonce n, confirmed with the key of a quote taken on w itself.
func la(w: Dictionary, items, n: int) -> Dictionary:
	return Layout.apply(cat, eco, w, {"field": "F01", "items": items}, nonce(n), lq(w, items)["quote_key"])


## A refusal as [ok, reasons, receipt, "the returned world is w itself and w is as `before`"].
static func refused(r: Dictionary, w: Dictionary, before: String) -> Array:
	return [r["ok"], r["reasons"], r["receipt"], is_same(r["world"], w) and var_to_str(w) == before]


## Ids of the rows of w0 (not in sold) that are gone from w1 or differ in any column other than x / y / rot.
static func changed_cols(w0: Dictionary, w1: Dictionary, sold: Array) -> Array:
	var bad: Array = []
	for d in w0["devices"]:
		if d["id"] in sold:
			continue
		var a := World.device(w1, d["id"])
		var want: Dictionary = d.duplicate(true)
		if not a.is_empty():
			for k in ["x", "y", "rot"]:
				want[k] = a[k]
		if a.is_empty() or var_to_str(a) != var_to_str(want):
			bad.append(d["id"])
	return bad


static func xyr(w: Dictionary, idl: Array) -> Array:
	var out: Array = []
	for id in idl:
		var d := World.device(w, id)
		out.append([d.get("x"), d.get("y"), d.get("rot")])
	return out


static func dev_ids(w: Dictionary) -> Array:
	var out: Array = []
	for d in w["devices"]:
		out.append(d["id"])
	return out


static func codes(a: Array) -> Array:
	var out: Array = []
	for x in a:
		out.append(x["code"])
	return out


# ---------------------------------------------------------------- A03: §6.1 rows 6–9 / §7.2 apply
func a03_apply() -> void:
	cur = "A03"
	# Mixed transaction on a bootstrap that ran 40 ticks (coins, life, t, seq moved by the game).
	var w := bootstrap()
	for i in 40:
		Tick.step(cat, eco, w)
	var items := plan(w, [8], [tg("C1", 9, 8), tg("C1", 9, 9)], {1: [2, 6, 0], 2: [3, 2, 0], 7: [6, 5, 1]})
	var intent := {"field": "F01", "items": shuffled(items, 7)}
	var q := Layout.quote(cat, eco, w, intent)
	ok("setup: mixed plan quoted with no issue, net 86 C (two C1 100 C, R1 refund 14 C)",
		q["ok"] and q["issues"].is_empty() and q["net_C"] == 86, [q["reasons"], q["issues"], q["net_C"]])
	var w0 := var_to_str(w)
	var i0 := var_to_str(intent)
	var r := Layout.apply(cat, eco, w, intent, nonce(1), q["quote_key"])
	var c: Dictionary = r["world"]
	eq("sell R1 #8, move G1 #1 / C1 #2, rotate U1 #7, buy two C1: ok, no reason, a new world, World.validate clean",
		[r["ok"], r["reasons"], is_same(c, w), World.validate(cat, c)], [true, [], false, []])
	eq("the input world and intent are unchanged (var_to_str before / after)", [var_to_str(w) == w0, var_to_str(intent) == i0], [true, true])
	eq("R1 #8 gone, ids 1..7 kept, the new C1 get ids 9, 10 in target order, next_device_id 11",
		[dev_ids(c), c["next_device_id"]], [[1, 2, 3, 4, 5, 6, 7, 9, 10], 11])
	eq("moved rows take their target: G1 #1 (2,6), C1 #2 (3,2), U1 #7 rot 1", xyr(c, [1, 2, 7]), [[2, 6, 0], [3, 2, 0], [6, 5, 1]])
	eq("every kept / moved row keeps every other column (life, heat, paid_C, level, status, ... as after the ticks)", changed_cols(w, c, [8]), [])
	eq("new rows are exactly World.new_device L0 rows (catalog paid_C, full life, nothing copied)",
		[World.device(c, 9), World.device(c, 10)], [World.new_device(cat, 9, "C1", "F01", 9, 8, 0), World.new_device(cat, 10, "C1", "F01", 9, 9, 0)])
	eq("coins = funding estimate = before - 86 C (one net settlement)", [uc(c), q["funding"]["est_coins_uC"]], [uc(w) - 86 * U, uc(w) - 86 * U])
	var rev0: int = f01(w)["field_rev"]
	eq("F01 field_rev %d -> %d once (one per transaction, not per row), ach.a03_pending set (matched rows really moved), F02 record untouched" % [rev0, rev0 + 1],
		[f01(c)["field_rev"], f01(c)["ach"]["a03_pending"], World.field_rec(c, "F02") == World.field_rec(w, "F02")], [rev0 + 1, true, true])
	var want := {"v": "layout-txn-1", "nonce": nonce(1), "field": "F01", "quote_key": q["quote_key"], "t": w["t"],
		"result": {"ok": true, "net_C": "86", "sold": [8], "moved": [1, 2, 7], "bought": [9, 10]}}
	var rc0 = r["receipt"]
	eq("receipt = the §7.2 entry (t = world t %d as int, net_C a decimal string, ids ascending) = the only log item" % w["t"],
		[rc0, typeof(rc0["t"]) if rc0 != null else null, typeof(rc0["result"]["net_C"]) if rc0 != null else null, c["layout_txn_log"]],
		[want, TYPE_INT, TYPE_STRING, [want]])
	if rc0 != null:
		rc0["result"]["sold"].append(77)
		rc0["nonce"] = "x"
	eq("the receipt shares no container with the new world's log (receipt changed afterwards)", c["layout_txn_log"], [want])
	var dc: Dictionary = Codec.decode(cat, Codec.envelope_bytes(c))
	eq("the new world encodes and decodes valid, with its log entry, field_rev %d and the A03 flag" % (rev0 + 1),
		[dc["kind"], dc["world"]["layout_txn_log"].size() if dc["kind"] == "valid" else -1,
		f01(dc["world"])["field_rev"] if dc["kind"] == "valid" else -1, f01(dc["world"])["ach"]["a03_pending"] if dc["kind"] == "valid" else null],
		["valid", 1, rev0 + 1, true])

	# Rows whose state the game set: G4 #9 heated and worn by ticks, C1 #2 at L1 (Commands.upgrade), S1 #10
	# holding 1500 mE (constructed), G1 #1 under thermal repair (constructed heat_broken, then Commands.repair).
	var ws := built_world(T2_PATH, [["G4", 5, 6, 0], ["S1", 9, 9, 0]])
	for i in 10:
		Tick.step(cat, eco, ws)
	ws = upgraded(ws, 2, 1)
	World.device(ws, 10)["stock_mE"] = 1500
	World.device(ws, 1)["status"] = "heat_broken"
	World.device(ws, 1)["life_ms"] = 0
	ws["coins_uC"] = Dec.fmt(10000 * U)
	var rq := Commands.repair(cat, ws, 1, "heat_broken")
	ws = rq["world"]
	var g4 := World.device(ws, 9)
	eq("setup: G4 #9 ok with heat > 0 and life < 900000 after 10 ticks; G1 #1 under thermal repair; C1 #2 at L1",
		[g4["status"], g4["heat_mH"] > 0, g4["life_ms"] < 900000, rq["ok"], World.device(ws, 1)["repair"]["kind"] if rq["ok"] else null, World.device(ws, 2)["level"]],
		["ok", true, true, true, "thermal", 1])
	var r2 := la(ws, plan(ws, [10], [tg("S1", 8, 8), tg("S1", 8, 9)], {1: [2, 6, 0], 2: [3, 2, 0], 9: [5, 8, 0]}), 2)
	var c2: Dictionary = r2["world"]
	eq("move G1 #1 (under repair), C1 #2 (L1), G4 #9 (hot), S1 #10 (stock) and buy one S1: ok, moved [1, 2, 9, 10], bought [11], net 300",
		[r2["ok"], r2["reasons"], r2["receipt"]["result"] if r2["ok"] else null],
		[true, [], {"ok": true, "net_C": "300", "sold": [], "moved": [1, 2, 9, 10], "bought": [11]}])
	eq("no column refreshed on a moved row: heat / life of G4, stock of S1, status / repair of G1, level / paid_C of C1", changed_cols(ws, c2, []), [])
	eq("spot values after the move: G4 heat / life, S1 #10 stock 1500, G1 heat_broken + thermal repair, C1 L1 paid 50",
		[World.device(c2, 9)["heat_mH"], World.device(c2, 9)["life_ms"], World.device(c2, 10)["stock_mE"], World.device(c2, 1)["status"],
		World.device(c2, 1)["repair"], World.device(c2, 2)["level"], World.device(c2, 2)["paid_C"]],
		[g4["heat_mH"], g4["life_ms"], 1500, "heat_broken", World.device(ws, 1)["repair"], 1, 50])
	eq("the new S1 #11 is a fresh L0 row (stock 0, paid 300), not a copy of #10", World.device(c2, 11), World.new_device(cat, 11, "S1", "F01", 8, 9, 0))

	# A03 only when a matched row's anchor or rot really changes.
	var wb := bootstrap()
	var bb := var_to_str(wb)
	var w2c := built_world([], [["C1", 9, 9, 0]])
	var rev2c := plan(w2c)
	rev2c.reverse()
	var cases := {
		"identity": [wb, plan(wb)],
		"identity, items shuffled": [wb, shuffled(plan(wb), 5)],
		"sell R1 + buy C1 only": [wb, plan(wb, [8], [tg("C1", 9, 8)])],
		"two C1 rows, targets listed the other way round (both exact keeps)": [w2c, rev2c],
		"U1 #7 rotated in place": [wb, plan(wb, [], [], {7: [6, 5, 1]})],
		"R1 #8 moved, same rot": [wb, plan(wb, [], [], {8: [9, 9, 0]})]}
	var flags := {}
	var n := 10
	for label in cases:
		var rf := la(cases[label][0], cases[label][1], n)
		n += 1
		flags[label] = [rf["ok"], f01(rf["world"])["ach"]["a03_pending"], rf["receipt"]["result"]["moved"] if rf["ok"] else null,
			f01(rf["world"])["field_rev"] - f01(cases[label][0])["field_rev"]]
	eq("A03 set only by a real anchor / rot change of a matched row; field_rev +1 (after - before) for every applied transaction", flags,
		{"identity": [true, false, [], 1], "identity, items shuffled": [true, false, [], 1], "sell R1 + buy C1 only": [true, false, [], 1],
		"two C1 rows, targets listed the other way round (both exact keeps)": [true, false, [], 1],
		"U1 #7 rotated in place": [true, true, [7], 1], "R1 #8 moved, same rot": [true, true, [8], 1]})
	var ri := la(wb, plan(wb), 20)
	eq("identity transaction: receipt net 0, nothing sold / moved / bought, coins and devices unchanged",
		[ri["receipt"]["result"], ri["world"]["coins_uC"], var_to_str(ri["world"]["devices"]) == var_to_str(wb["devices"])],
		[{"ok": true, "net_C": "0", "sold": [], "moved": [], "bought": []}, wb["coins_uC"], true])
	var wp := bootstrap()
	f01(wp)["ach"]["a03_pending"] = true
	f01(wp)["ach"]["a03_t"] = wp["t"]
	var rp := la(wp, plan(wp), 21)
	eq("constructed a03_pending already true: an identity transaction leaves it set (apply never clears it)",
		[rp["ok"], f01(rp["world"])["ach"]["a03_pending"]], [true, true])

	# §7.2 log: FIFO 32, nonce in the log, t bounds.
	var wf := bootstrap()
	var revf: int = f01(wf)["field_rev"]
	var all_ok := true
	var ts := {}
	for k in 33:
		var rf := la(wf, plan(wf), 100 + k)
		all_ok = all_ok and rf["ok"]
		if not rf["ok"]:
			break
		ts[rf["receipt"]["t"]] = typeof(rf["receipt"]["t"])
		wf = rf["world"]
	var txl: Array = wf["layout_txn_log"]
	eq("33 identity transactions: all ok, field_rev %d + 33, the log keeps the last 32 (oldest dropped first), every t the int 0" % revf,
		[all_ok, f01(wf)["field_rev"], txl.size(), txl[0]["nonce"], txl[31]["nonce"], ts], [true, revf + 33, 32, nonce(101), nonce(132), {0: TYPE_INT}])
	var bf := var_to_str(wf)
	var rn := la(wf, plan(wf), 132)
	eq("nonce already in the log: NONCE_CONFLICT, world unchanged, no quote, no receipt",
		refused(rn, wf, bf) + [rn["quote"]], [false, [why("NONCE_CONFLICT", nonce(132))], null, true, null])
	var wt := bootstrap()
	wt["t"] = Dec.MAX_JSON_INT
	var rt := la(wt, plan(wt), 22)
	eq("constructed world t 2^53-1: the entry t is that int exactly (0 <= t <= world t)",
		[rt["ok"], rt["reasons"], rt["receipt"]["t"] if rt["ok"] else null, typeof(rt["receipt"]["t"]) if rt["ok"] else null],
		[true, [], Dec.MAX_JSON_INT, TYPE_INT])

	# Nonce / key format.
	var good: String = lq(wb, plan(wb))["quote_key"]
	var bad_n := ["", nonce(1).substr(1), nonce(1) + "0", nonce(0xabc).to_upper(), "g" + nonce(1).substr(1), 5, null]
	var bad_q := ["", good.substr(1), good + "0", "A".repeat(64), "g" + good.substr(1), 7, null]
	var got: Array = []
	var exp: Array = []
	for v in bad_n:
		var rr := Layout.apply(cat, eco, wb, {"field": "F01", "items": plan(wb)}, v, good)
		got.append(refused(rr, wb, bb) + [rr["quote"]])
		exp.append([false, [why("BAD_NONCE")], null, true, null])
	for v in bad_q:
		var rr := Layout.apply(cat, eco, wb, {"field": "F01", "items": plan(wb)}, nonce(1), v)
		got.append(refused(rr, wb, bb) + [rr["quote"]])
		exp.append([false, [why("BAD_QUOTE_KEY")], null, true, null])
	var rr2 := Layout.apply(cat, eco, wb, {"field": "F01", "items": plan(wb)}, 5, null)
	got.append(refused(rr2, wb, bb) + [rr2["quote"]])
	exp.append([false, [why("BAD_NONCE"), why("BAD_QUOTE_KEY")], null, true, null])
	eq("nonce not 32 lowercase hex / key not 64 lowercase hex (empty, short, long, upper case, non-hex, int, null): BAD_NONCE / BAD_QUOTE_KEY, both when both, unchanged, no quote",
		got, exp)

	# Reconfirm: the world changed between the confirmed quote and apply.
	var wu := built_world(["T1-01"], [])
	var it6 := plan(wu, [2])
	var qk0: String = lq(wu, it6)["quote_key"]
	var wu2 := upgraded(wu, 2, 1)
	var b6 := var_to_str(wu2)
	var r6 := Layout.apply(cat, eco, wu2, {"field": "F01", "items": it6}, nonce(30), qk0)
	var fresh := lq(wu2, it6)
	eq("sell C1 #2 confirmed at L0, then Commands.upgrade to L1: NEEDS_RECONFIRM, unchanged; the reply is the new quote (new key, UPGRADE_LOSS)",
		refused(r6, wu2, b6) + [var_to_str(r6["quote"]) == var_to_str(fresh), fresh["quote_key"] != qk0, codes(fresh["risks"])],
		[false, [why("NEEDS_RECONFIRM")], null, true, true, true, ["COOLING_CHANGE", "UPGRADE_LOSS"]])
	var r6b := Layout.apply(cat, eco, wu2, {"field": "F01", "items": it6}, nonce(30), fresh["quote_key"])
	eq("confirmed again with the new key: applies (C1 L1 refund floor(50 / 10) = 5 C, net -5)",
		[r6b["ok"], r6b["receipt"]["result"]["net_C"] if r6b["ok"] else null], [true, "-5"])
	var it7 := plan(wb, [], [], {8: [9, 9, 0]})
	var qk7: String = lq(wb, it7)["quote_key"]
	var mv := Commands.move(cat, wb, 8, 7, 5, 0, 8, 8, 0)
	var wm: Dictionary = mv["world"]
	var b7 := var_to_str(wm)
	var r7 := Layout.apply(cat, eco, wm, {"field": "F01", "items": it7}, nonce(31), qk7)
	eq("R1 #8 moved by Commands.move after the quote (its source anchor changed): NEEDS_RECONFIRM, unchanged",
		[mv["ok"]] + refused(r7, wm, b7), [true, false, [why("NEEDS_RECONFIRM")], null, true])
	var wn := bootstrap()
	var it8 := plan(wn, [1])
	var q8 := lq(wn, it8)
	for i in 100:
		Tick.step(cat, eco, wn)
	var g1 := World.device(wn, 1)
	var now_c: int = 360 * g1["life_ms"] / 6000000
	var c8 := uc(wn)
	var r8 := Layout.apply(cat, eco, wn, {"field": "F01", "items": it8}, nonce(32), q8["quote_key"])
	eq("sell healthy G1 #1 quoted at 36 C; after 100 ticks (life %d ms, coins / t moved) the same key applies, refund settled on the actual life" % g1["life_ms"],
		[line_of(q8, "sell", "G1")["refund_C"], g1["status"], now_c < 36, r8["ok"], r8["reasons"], uc(r8["world"]) - c8,
		r8["receipt"]["result"]["net_C"] if r8["ok"] else null], [36, "ok", true, true, [], now_c * U, Dec.fmt(-now_c)])

	# Funding, ID and rev bounds, reason order, the intent's own refusal, invariant.
	var wc := bootstrap()
	wc["coins_uC"] = "0"
	var bc := var_to_str(wc)
	var rc := la(wc, plan(wc, [8], [tg("C1", 9, 9)]), 40)
	eq("coins 0, sell R1 (14 C), buy C1 (50 C): COINS_SHORT 36, no id / rev / coins / log change; the quote is returned",
		refused(rc, wc, bc) + [rc["quote"] != null and rc["quote"]["ok"]], [false, [why("COINS_SHORT", 36)], null, true, true])
	var wx := bootstrap()
	wx["coins_uC"] = Dec.fmt(Dec.INT64_MAX)
	var bx := var_to_str(wx)
	var rx := la(wx, plan(wx, [8]), 41)
	eq("constructed coins INT64_MAX, sell R1 (income 14 C): AMOUNT_RANGE, unchanged", refused(rx, wx, bx), [false, [why("AMOUNT_RANGE")], null, true])
	var ry := la(wx, plan(wx, [1], [tg("C1", 9, 9)]), 42)
	eq("§4.3 through apply: coins INT64_MAX, sell G1 36 C, buy C1 50 C (net 14): applies, 9223372036840775807 µC, valid",
		[ry["ok"], ry["reasons"], ry["world"]["coins_uC"], World.validate(cat, ry["world"])], [true, [], "9223372036840775807", []])
	var wi := bootstrap()
	wi["next_device_id"] = Dec.MAX_JSON_INT - 2
	var bi := var_to_str(wi)
	var rid := la(wi, plan(wi, [], [tg("C1", 9, 8), tg("C1", 9, 9)]), 43)
	eq("constructed next id 2^53-3, two C1 bought: ids 2^53-3, 2^53-2 (consecutive), next id 2^53-1, valid",
		[rid["ok"], rid["receipt"]["result"]["bought"] if rid["ok"] else null, rid["world"]["next_device_id"], World.validate(cat, rid["world"])],
		[true, [Dec.MAX_JSON_INT - 2, Dec.MAX_JSON_INT - 1], Dec.MAX_JSON_INT, []])
	var rid3 := la(wi, plan(wi, [], [tg("C1", 9, 7), tg("C1", 9, 8), tg("C1", 9, 9)]), 44)
	eq("three C1 would pass 2^53-1: ID_EXHAUSTED, unchanged (next id still 2^53-3, no log entry)", refused(rid3, wi, bi), [false, [why("ID_EXHAUSTED")], null, true])
	var wr := bootstrap()
	f01(wr)["field_rev"] = Dec.MAX_JSON_INT - 1
	var rr1 := la(wr, plan(wr), 45)
	var wr1: Dictionary = rr1["world"]
	var br := var_to_str(wr1)
	var rr3 := la(wr1, plan(wr1), 46)
	eq("constructed field_rev 2^53-2: one transaction reaches 2^53-1, the next is REV_EXHAUSTED F01, unchanged",
		[rr1["ok"], f01(wr1)["field_rev"]] + refused(rr3, wr1, br), [true, Dec.MAX_JSON_INT, false, [why("REV_EXHAUSTED", "F01")], null, true])
	var wo := bootstrap()
	f01(wo)["enabled"] = false
	f01(wo)["field_rev"] = Dec.MAX_JSON_INT
	wo["coins_uC"] = "0"
	var bo := var_to_str(wo)
	var ro := la(wo, plan(wo, [], [tg("C1", 9, 9)]), 47)
	eq("constructed F01 off, coins 0, field_rev 2^53-1: FIELD_DISABLED, COINS_SHORT 50, REV_EXHAUSTED in this order, unchanged",
		refused(ro, wo, bo), [false, [why("FIELD_DISABLED", "F01"), why("COINS_SHORT", 50), why("REV_EXHAUSTED", "F01")], null, true])
	var rb := Layout.apply(cat, eco, wb, {"field": "F01", "items": plan(wb, [], [tg("C1", 3, 3)])}, nonce(48), "0".repeat(64))
	eq("an intent with two C1 on (3,3): its own OCCUPIED refusal, the quote not ok, unchanged",
		refused(rb, wb, bb) + [rb["quote"]["ok"]], [false, [overlap(tg("C1", 3, 3), tg("C1", 3, 3))], null, true, false])
	var rbu := Layout.apply(cat, eco, wb, "F01", nonce(49), "0".repeat(64))
	eq("an intent that is not a Dictionary: UNKNOWN_FIELD null, unchanged", refused(rbu, wb, bb), [false, [why("UNKNOWN_FIELD")], null, true])
	var wv := bootstrap()
	wv["seq"] = 0
	var bv := var_to_str(wv)
	var rv := la(wv, plan(wv), 50)
	eq("constructed input world with seq 0 (outside World.validate): the candidate is refused as INVARIANT, unchanged",
		[rv["ok"], rv["reasons"].size(), rv["reasons"][0]["code"] if rv["reasons"].size() > 0 else "", rv["receipt"], is_same(rv["world"], wv) and var_to_str(wv) == bv],
		[false, 1, "INVARIANT", null, true])
	var tx: Array = []
	for code in ["NEEDS_RECONFIRM", "REV_EXHAUSTED", "BAD_NONCE", "BAD_QUOTE_KEY", "NONCE_CONFLICT"]:
		var t := Reasons.text(cat, why(code, "F01" if code == "REV_EXHAUSTED" else nonce(1)))
		if t == "" or t.contains(code):
			tx.append([code, t])
	eq("reasons: each new apply code has its own Chinese text (not the code fallback)", tx, [])
	eq("no apply above changed the bootstrap it was given", var_to_str(wb) == bb, true)


# ---------------------------------------------------------------- A04: §7.1 quote_key / §8 intent_hash
## [quote of ia on wa ok, quote of ib on wb2 ok, their quote_keys differ].
func kpair(wa: Dictionary, ia, wb2: Dictionary, ib) -> Array:
	var a := lq(wa, ia)
	var b := lq(wb2, ib)
	return [a["ok"], b["ok"], a["quote_key"] != b["quote_key"]]


## Every dictionary key at any depth of v.
static func all_keys(v, out: Dictionary) -> Dictionary:
	if typeof(v) == TYPE_DICTIONARY:
		for k in v:
			out[k] = true
			all_keys(v[k], out)
	elif typeof(v) == TYPE_ARRAY:
		for x in v:
			all_keys(x, out)
	return out


static func key_of(cat_, w: Dictionary, q: Dictionary) -> String:
	return Layout.canonical(Layout.key_doc(cat_, w, q)).sha256_text()


func a04_key() -> void:
	cur = "A04"
	var wb := bootstrap()
	var base := lq(wb, plan(wb))
	ok("setup: identity quote on the bootstrap ok, quote_key and intent_hash 64 lowercase hex",
		base["ok"] and hex64(base["quote_key"]) and hex64(base["intent_hash"]), [base["quote_key"], base["intent_hash"]])
	eq("canonical JSON: keys sorted at every level, no whitespace, ints exact (2^53-1), no float form",
		Layout.canonical({"n": Dec.MAX_JSON_INT, "b": [true, null, "x"], "a": {"z": 1, "y": -2}}), '{"a":{"y":-2,"z":1},"b":[true,null,"x"],"n":9007199254740991}')

	# The document itself, on constructed rows (G1 #1, C1 #2, R1 #8 of the bootstrap, nothing else).
	var w3 := with_devices(wb, [World.device(wb, 1).duplicate(true), World.device(wb, 2).duplicate(true), World.device(wb, 8).duplicate(true)])
	# U1, not C1, is bought: a C1 target would match C1 #2 (a move), and only a sold row carries a basis.
	var i3 := [tg("U1", 9, 8), tg("R1", 9, 9)]
	var q3 := lq(w3, i3)
	var c_fix := {"id": 2, "kind": "C1", "level": 0, "condition_class": "non_g", "repair_class": "none",
		"refund_basis": {"policy": "fixed", "paid_C": "50", "condition_class": "non_g", "refund_C": "5"}}
	var doc3 := {"qk_v": "layout-quote-2", "rules": "formal-f1-rules-1", "content": wb["content"], "catalog_sha256": cat.catalog_sha256,
		"field": "F01", "intent": {"items": [tg("R1", 9, 9), tg("U1", 9, 8)]},
		"matched": [{"id": 8, "kind": "R1", "level": 0, "condition_class": "non_g", "repair_class": "none",
			"from": {"x": 7, "y": 5, "rot": 0}, "target": {"x": 9, "y": 9, "rot": 0}}],
		"sold": [{"id": 1, "kind": "G1", "level": 0, "condition_class": "ok", "repair_class": "none",
			"refund_basis": {"policy": "healthy_g_actual_life", "paid_C": "360", "lmax_ms": 600000, "status": "ok"}}, c_fix],
		"bought": [{"kind": "U1", "x": 9, "y": 8, "rot": 0, "purchase_C": "70"}], "issues": [], "risks": []}
	eq("constructed rows G1 #1 / C1 #2 / R1 #8; sell G1 + C1, move R1 to (9,9), buy U1 (9,8): key_doc is exactly the §7.1 document (healthy G basis: paid_C / lmax_ms / status, no life, no refund; non-G: fixed basis with refund_C)",
		[q3["ok"], Layout.key_doc(cat, w3, q3)], [true, doc3])
	eq("quote_key = SHA-256 of the canonical JSON of that literal document; catalog_sha256 is the loaded catalog's (64 hex, = world's)",
		[q3["quote_key"], hex64(cat.catalog_sha256), cat.catalog_sha256 == wb["catalog_sha256"]], [JSON.stringify(doc3, "", true).sha256_text(), true, true])
	var w3b := w3.duplicate(true)
	World.device(w3b, 1)["status"] = "heat_broken"
	World.device(w3b, 1)["life_ms"] = 0
	var q3b := lq(w3b, i3)
	eq("same, G1 #1 heat_broken (constructed): its sold entry carries the fixed basis, condition heat_broken, refund 0",
		Layout.key_doc(cat, w3b, q3b)["sold"], [{"id": 1, "kind": "G1", "level": 0, "condition_class": "heat_broken", "repair_class": "none",
			"refund_basis": {"policy": "fixed", "paid_C": "360", "condition_class": "heat_broken", "refund_C": "0"}}, c_fix])
	var forbid := ["coins_uC", "coins", "heat_mH", "life_ms", "stock_mE", "seq", "t", "field_rev", "wall_consumed_ms", "funding",
		"est_coins_uC", "short_C", "net_C", "buy_C", "gen_on", "paused", "quote_key", "intent_hash", "nonce"]

	# A rich quote: C1 #2 at L1 sold, S1 #9 with 1500 mE sold, R1 sold, U1 rotated, G1 kept, G4 bought.
	var wk := upgraded(built_world(T2_PATH, [["S1", 9, 9, 0]]), 2, 1)
	World.device(wk, 9)["stock_mE"] = 1500
	var ik := plan(wk, [2, 8, 9], [tg("G4", 8, 8)], {7: [6, 5, 1]})
	var qk := lq(wk, ik)
	var kk := Layout.key_doc(cat, wk, qk)
	var seen: Array = []
	for k in all_keys(kk, {}):
		if k in forbid:
			seen.append(k)
	eq("rich quote (UPGRADE_LOSS / STOCK_LOSS / RESEARCH_STOP / COOLING_CHANGE risks, moves, buys): no coins / heat / life / stock amount / seq / t / field_rev / funding key at any depth; STOCK_LOSS says nonzero only",
		[qk["ok"], codes(qk["risks"]), seen, var_to_str(kk).contains("1500")], [true, ["COOLING_CHANGE", "RESEARCH_STOP", "STOCK_LOSS", "UPGRADE_LOSS"], [], false])

	# Must change the key (U-05 / §7.1).
	var t1 := built_world(["T1-01"], [])
	var t1u := upgraded(t1, 2, 1)
	var bx := Commands.buy_expansion(cat, t1, "F01", "F01-E1")
	var t1e: Dictionary = bx["world"]
	var wr := bootstrap()
	World.device(wr, 1)["status"] = "heat_broken"
	World.device(wr, 1)["life_ms"] = 0
	wr["coins_uC"] = Dec.fmt(10000 * U)
	var rq := Commands.repair(cat, wr, 1, "heat_broken")
	var wrr: Dictionary = rq["world"]
	var we := bootstrap()
	World.device(we, 1)["status"] = "normal_expired"
	World.device(we, 1)["life_ms"] = 0
	var wpaid := bootstrap()
	World.device(wpaid, 1)["paid_C"] = 359
	World.device(wpaid, 2)["paid_C"] = 59
	var wrules := bootstrap()
	wrules["rules"] = "formal-f1-rules-2"
	var wcont := bootstrap()
	wcont["content"] = "formal-f1-content-9.9.9"
	var woff := bootstrap()
	f01(woff)["enabled"] = false
	var wt2 := built_world(T2_PATH, [])
	var w2c := built_world([], [["C1", 9, 9, 0]])
	var sw := w2c
	var mv_ok: Array = []
	for m in [[9, 9, 9, 9, 8], [2, 3, 3, 9, 9], [9, 9, 8, 3, 3]]:
		var r := Commands.move(cat, sw, m[0], m[1], m[2], 0, m[3], m[4], 0)
		mv_ok.append(r["ok"])
		sw = r["world"]
	var ss := built_world(T2_PATH, [["S1", 9, 9, 0]])
	var ss1 := ss.duplicate(true)
	World.device(ss1, 9)["stock_mE"] = 1500
	var ss2 := ss.duplicate(true)
	World.device(ss2, 9)["stock_mE"] = 2500
	eq("setup: Commands.buy_expansion F01-E1, Commands.repair thermal, three Commands.move exchanging C1 #2 / #9: ok; ids now swapped",
		[bx["ok"], rq["ok"], mv_ok, xyr(sw, [2, 9])], [true, true, [true, true, true], [[9, 9, 0], [3, 3, 0]]])
	var yes := [true, true, true]
	var ch := {
		"bought N1 vs N3 at (8,8) (both 120 C, same square cells)": kpair(wb, plan(wb, [], [tg("N1", 8, 8)]), wb, plan(wb, [], [tg("N3", 8, 8)])),
		"bought N2 vs N4 at (9,6) (both 80 C)": kpair(wb, plan(wb, [], [tg("N2", 9, 6)]), wb, plan(wb, [], [tg("N4", 9, 6)])),
		"N1 #3 / N3 #5 exchange places (net 0, the same cells covered)": kpair(wb, plan(wb), wb, plan(wb, [], [], {3: [7, 2, 0], 5: [4, 2, 0]})),
		"R1 #8 target (9,9) vs (9,8)": kpair(wb, plan(wb, [], [], {8: [9, 9, 0]}), wb, plan(wb, [], [], {8: [9, 8, 0]})),
		"U1 #7 target rot 1 vs rot 2": kpair(wb, plan(wb, [], [], {7: [6, 5, 1]}), wb, plan(wb, [], [], {7: [6, 5, 2]})),
		"bought C1 at (9,9) rot 0 vs rot 1": kpair(wb, plan(wb, [], [tg("C1", 9, 9)]), wb, plan(wb, [], [tg("C1", 9, 9, 1)])),
		"two C1 rows whose ids were exchanged by Commands.move (same targets, the other matched id)": kpair(w2c, plan(w2c), sw, plan(sw)),
		"C1 #2 kept at L0 vs L1 (Commands.upgrade)": kpair(t1, plan(t1), t1u, plan(t1u)),
		"G1 #1 kept, ok vs heat_broken (constructed)": kpair(wb, plan(wb), wr, plan(wr)),
		"G1 #1 kept, heat_broken vs normal_expired (constructed)": kpair(wr, plan(wr), we, plan(we)),
		"G1 #1 kept, heat_broken without vs under thermal repair (Commands.repair)": kpair(wr, plan(wr), wrr, plan(wrr)),
		"G1 #1 sold, healthy vs heat_broken (healthy basis vs fixed basis)": kpair(wb, plan(wb, [1]), wr, plan(wr, [1])),
		"G1 #1 sold, paid_C 360 vs 359 (constructed)": kpair(wb, plan(wb, [1]), wpaid, plan(wpaid, [1])),
		"C1 #2 sold, paid_C 50 vs 59 (constructed; refund 5 C both)": kpair(wb, plan(wb, [2]), wpaid, plan(wpaid, [2])),
		"rules formal-f1-rules-1 vs -2 (constructed)": kpair(wb, plan(wb), wrules, plan(wrules)),
		"content id changed (constructed)": kpair(wb, plan(wb), wcont, plan(wcont)),
		"S1 #9 sold with stock 0 vs 1500 mE (constructed): STOCK_LOSS zero vs nonzero": kpair(ss, plan(ss, [9]), ss1, plan(ss1, [9])),
		"F01 enabled vs off (constructed): FIELD_DISABLED issue": kpair(wb, plan(wb), woff, plan(woff)),
		"G4 bought at (8,8) without / with the T2 path (Tech.research): TECH_MISSING issue": kpair(wb, plan(wb, [], [tg("G4", 8, 8)]), wt2, plan(wt2, [], [tg("G4", 8, 8)])),
		"C1 bought at (1,2) before / after F01-E1 (Commands.buy_expansion): UNPURCHASED issue": kpair(t1, plan(t1, [], [tg("C1", 1, 2)]), t1e, plan(t1e, [], [tg("C1", 1, 2)]))}
	var ch_want := {}
	for k in ch:
		ch_want[k] = yes
	eq("must change the key: kind at the same price / cells, target, rot, matched id, level, condition, repair class, sold basis, paid_C, rules, content, stock class, issues",
		ch, ch_want)
	var sha0: String = cat.catalog_sha256
	var kb: String = base["quote_key"]
	cat.catalog_sha256 = "0".repeat(64)
	var k_sha: String = lq(wb, plan(wb))["quote_key"]
	cat.catalog_sha256 = sha0
	var buy_c1 := plan(wb, [], [tg("C1", 9, 9)])
	var k_c1: String = lq(wb, buy_c1)["quote_key"]
	cat.kinds["C1"]["purchase_C"] = 51
	var q51 := lq(wb, buy_c1)
	cat.kinds["C1"]["purchase_C"] = 50
	eq("constructed catalog (restored after): another catalog_sha256 / C1 price 51 C change the key; once restored the keys are back",
		[k_sha != kb, q51["net_C"], q51["quote_key"] != k_c1, lq(wb, plan(wb))["quote_key"] == kb, lq(wb, buy_c1)["quote_key"] == k_c1],
		[true, 51, true, true, true])

	# Must not change the key.
	var mixed := plan(wb, [8], [tg("C1", 9, 8)], {1: [2, 6, 0], 7: [6, 5, 1]})
	var w40 := bootstrap()
	for i in 40:
		Tick.step(cat, eco, w40)
	var w0c := bootstrap()
	w0c["coins_uC"] = "0"
	var wbig := bootstrap()
	wbig["coins_uC"] = Dec.fmt(1000000 * U)
	var wmeta := bootstrap()
	wmeta["seq"] = 77
	wmeta["t"] = 12345
	wmeta["wall_consumed_ms"] = 999
	f01(wmeta)["field_rev"] = 9
	World.field_rec(wmeta, "F02")["enabled"] = true
	var wap: Dictionary = la(wb, plan(wb), 900)["world"]
	var gq := Commands.set_gen_on(cat, wb, 1, false)
	var wgen: Dictionary = gq["world"]
	var pq := Commands.field_switch(cat, wb, "F01", "paused", true)
	var wpause: Dictionary = pq["world"]
	var prq := Commands.set_priority(wb, "F01", "sale" if f01(wb)["priority"] == "research" else "research")
	var wprio: Dictionary = prq["world"]
	var g40 := World.device(w40, 1)
	var wh := built_world(T2_PATH, [["G4", 5, 6, 0]])
	var wh10 := wh.duplicate(true)
	for i in 10:
		Tick.step(cat, eco, wh10)
	var h10 := World.device(wh10, 9)
	eq("setup: 40 ticks moved coins / life / t with G1 #1 still ok; uncooled G4 #9 heated by 10 ticks, still ok; set_gen_on / field_switch paused / set_priority ok; the mixed plan on coins 0 is COINS_SHORT 36",
		[uc(w40) != uc(wb), g40["life_ms"] < 600000, w40["t"] > 0, g40["status"], h10["heat_mH"] > 0, h10["status"],
		gq["ok"], pq["ok"], prq["ok"], lq(w0c, mixed)["funding"]["reason"]], [true, true, true, "ok", true, "ok", true, true, true, why("COINS_SHORT", 36)])
	var no := [true, true, false]
	var same := {
		"G4 #9 heated by 10 ticks: kept": kpair(wh, plan(wh), wh10, plan(wh10)),
		"G4 #9 heated by 10 ticks: sold": kpair(wh, plan(wh, [9]), wh10, plan(wh10, [9])),
		"40 ticks: identity": kpair(wb, plan(wb), w40, plan(w40)),
		"40 ticks: mixed plan": kpair(wb, mixed, w40, mixed),
		"40 ticks: healthy G1 #1 sold (its refund now lower)": kpair(wb, plan(wb, [1]), w40, plan(w40, [1])),
		"coins 0 (constructed; funding now refused)": kpair(wb, mixed, w0c, mixed),
		"coins 10^6 C (constructed)": kpair(wb, mixed, wbig, mixed),
		"seq / t / wall_consumed_ms / field_rev and the F02 record changed (constructed)": kpair(wb, mixed, wmeta, mixed),
		"after an applied identity transaction (field_rev +1, one log entry)": kpair(wb, mixed, wap, mixed),
		"G1 #1 switched off (Commands.set_gen_on), kept": kpair(wb, plan(wb), wgen, plan(wgen)),
		"G1 #1 switched off, sold (still the healthy basis)": kpair(wb, plan(wb, [1]), wgen, plan(wgen, [1])),
		"F01 generation paused (Commands.field_switch)": kpair(wb, mixed, wpause, mixed),
		"F01 priority changed (Commands.set_priority)": kpair(wb, mixed, wprio, mixed),
		"T1-01 researched (Tech.research; no issue changes)": kpair(wb, mixed, t1, mixed),
		"F01-E1 bought (Commands.buy_expansion), identity": kpair(t1, plan(t1), t1e, plan(t1e)),
		"S1 #9 sold with stock 1500 vs 2500 mE (constructed)": kpair(ss1, plan(ss1, [9]), ss2, plan(ss2, [9])),
		"S1 #9 moved to (8,8) with stock 0 vs 1500 mE (constructed)": kpair(ss, plan(ss, [], [], {9: [8, 8, 0]}), ss1, plan(ss1, [], [], {9: [8, 8, 0]})),
		"items of the mixed plan shuffled": kpair(wb, mixed, wb, shuffled(mixed, 11))}
	var same_want := {}
	for k in same:
		same_want[k] = no
	eq("must not change the key: coins, heat, life, t / seq / field_rev / log, other fields, gen switch, pause, priority, research and land without an issue change, stock amount, item order",
		same, same_want)

	# Natural wear: the key holds on every tick while G1 #1 is ok, changes with its status, and returns after repair.
	var wn := bootstrap()
	var sell1 := plan(wn, [1])
	var k_sell: String = lq(wn, sell1)["quote_key"]
	var k_id: String = lq(wn, plan(wn))["quote_key"]
	var drift: Array = []
	var ticks := 0
	while ticks < 2000:
		Tick.step(cat, eco, wn)
		ticks += 1
		if World.device(wn, 1)["status"] != "ok":
			break
		if lq(wn, sell1)["quote_key"] != k_sell or lq(wn, plan(wn))["quote_key"] != k_id:
			drift.append([wn["t"], World.device(wn, 1)["life_ms"]])
	var st: String = World.device(wn, 1)["status"]
	eq("natural wear, %d ticks: the sell-G1 and identity keys equal the tick-0 keys on every tick while G1 #1 is ok" % ticks, drift, [])
	var qx := lq(wn, sell1)
	eq("G1 #1 leaves ok by ticks (%s): both keys change; the sale is now the fixed basis, refund 0" % st,
		[st, qx["quote_key"] != k_sell, lq(wn, plan(wn))["quote_key"] != k_id, line_of(qx, "sell", "G1").get("refund_C"),
		Layout.key_doc(cat, wn, qx)["sold"][0]["refund_basis"]["policy"]], ["normal_expired", true, true, 0, "fixed"])
	var k_x: String = lq(wn, plan(wn))["quote_key"]
	wn["coins_uC"] = Dec.fmt(uc(wn) + 10000 * U)
	var rpn := Commands.repair(cat, wn, 1, st)
	var wq: Dictionary = rpn["world"]
	var k_rep: String = lq(wq, plan(wq))["quote_key"]
	var n := 0
	while World.device(wq, 1)["repair"] != null and n < 200:
		Tick.step(cat, eco, wq)
		n += 1
	eq("Commands.repair: the key changes again (repair class); repair done by %d ticks (status ok, life %d ms, coins / t moved): identity and sell keys are the tick-0 keys again"
		% [n, World.device(wq, 1)["life_ms"]],
		[rpn["ok"], k_rep != k_x, k_rep != k_id, World.device(wq, 1)["status"], lq(wq, plan(wq))["quote_key"] == k_id, lq(wq, sell1)["quote_key"] == k_sell],
		[true, true, true, "ok", true, true])

	# intent_hash (§8).
	var e0 := with_devices(wb, [])
	var qh := lq(e0, [tg("C1", 9, 8)])
	eq("intent_hash = SHA-256 of the literal text {\"field\":\"F01\",\"items\":[{\"kind\":\"C1\",\"rot\":0,\"x\":9,\"y\":8}],\"v\":\"layout-intent-1\"}",
		qh["intent_hash"], '{"field":"F01","items":[{"kind":"C1","rot":0,"x":9,"y":8}],"v":"layout-intent-1"}'.sha256_text())
	var h0: String = lq(wb, mixed)["intent_hash"]
	var named := Layout.quote(cat, eco, wb, {"field": "F01", "items": mixed, "name": "blueprint A"})
	var other := plan(wb, [8], [tg("C1", 9, 7)], {1: [2, 6, 0], 7: [6, 5, 1]})
	eq("intent_hash: same for the shuffled items, after 40 ticks, on the L1 world (whose quote_key differs), with coins 0, with a blueprint name; another target gives another hash",
		[hex64(h0), lq(wb, shuffled(mixed, 11))["intent_hash"] == h0, lq(w40, mixed)["intent_hash"] == h0, lq(t1u, mixed)["intent_hash"] == h0,
		lq(t1u, mixed)["quote_key"] != lq(wb, mixed)["quote_key"], lq(w0c, mixed)["intent_hash"] == h0,
		named["intent_hash"] == h0, named["quote_key"] == lq(wb, mixed)["quote_key"], lq(wb, other)["intent_hash"] != h0],
		[true, true, true, true, true, true, true, true, true])

	# key_doc field by field on the rich quote (constructed edits of a quote copy).
	var k0 := key_of(cat, wk, qk)
	var edits := {
		"an intent item x": [true, func(m): m["items"][0]["x"] += 1],
		"the moved U1 line: id": [true, func(m): line_of(m, "move", "U1")["id"] = 99],
		"the moved U1 line: level": [true, func(m): line_of(m, "move", "U1")["level"] = 2],
		"the moved U1 line: from x": [true, func(m): line_of(m, "move", "U1")["from"]["x"] += 1],
		"the moved U1 line: target rot": [true, func(m): line_of(m, "move", "U1")["target"]["rot"] = 3],
		"the kept G1 line: condition class": [true, func(m): line_of(m, "keep", "G1")["condition_class"] = "heat_broken"],
		"the kept G1 line: repair class": [true, func(m): line_of(m, "keep", "G1")["repair_class"] = "normal"],
		"the sold C1 line: level": [true, func(m): line_of(m, "sell", "C1")["level"] = 2],
		"the sold C1 line: fixed refund_C": [true, func(m): line_of(m, "sell", "C1")["refund_C"] = 4],
		"the bought G4 line: purchase_C": [true, func(m): line_of(m, "buy", "G4")["purchase_C"] = 1401],
		"the bought G4 line: target y": [true, func(m): line_of(m, "buy", "G4")["target"]["y"] = 7],
		"an issue added": [true, func(m): m["issues"].append(why("FIELD_DISABLED", "F01"))],
		"the STOCK_LOSS class": [true, func(m): m["risks"][2]["stock"] = "zero"],
		"a risk removed": [true, func(m): m["risks"].pop_back()],
		"funding": [false, func(m): m["funding"] = null],
		"net_C total": [false, func(m): m["net_C"] += 1],
		"buy_C total": [false, func(m): m["buy_C"] += 1],
		"refund_C total": [false, func(m): m["refund_C"] += 1],
		"intent_hash field": [false, func(m): m["intent_hash"] = "x"],
		"quote_key field": [false, func(m): m["quote_key"] = "y"],
		"reasons field": [false, func(m): m["reasons"] = [why("X")]]}
	var got_e := {}
	var want_e := {}
	for label in edits:
		var m: Dictionary = qk.duplicate(true)
		edits[label][1].call(m)
		got_e[label] = key_of(cat, wk, m) != k0
		want_e[label] = edits[label][0]
	eq("key_doc field by field: every §7.1 field of the rich quote changes the key; funding, totals and the quote's own hash / key fields do not",
		got_e, want_e)
	var m3: Dictionary = q3.duplicate(true)
	line_of(m3, "sell", "G1")["refund_C"] = 1
	var m3c: Dictionary = q3.duplicate(true)
	line_of(m3c, "sell", "C1")["refund_C"] = 4
	eq("the healthy G1 sale's line refund_C is not in the key (actual life at apply); the non-G C1 sale's fixed refund_C is",
		[key_of(cat, w3, m3) == q3["quote_key"], key_of(cat, w3, m3c) != q3["quote_key"]], [true, true])
	var w3p := w3.duplicate(true)
	World.device(w3p, 1)["life_ms"] = 1
	World.device(w3p, 1)["heat_mH"] = 5
	eq("the world enters key_doc only through the sold rows' paid_C / kind: G1 #1 life 1 ms / heat 5 (constructed) gives the same key",
		key_of(cat, w3p, q3) == q3["quote_key"], true)
