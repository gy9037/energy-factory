extends RefCounted
## FT-04 economy compile (FT-01 §2.2/§3, FT-02 §4.1). Reads the economy parameters from the same
## content dir as the catalog (file hashes re-checked here) and turns every decimal value into an
## exact integer in its quantum: energy mE, heat mH, life ms, price mC/E, research mRP/E.
## A product that is not an exact multiple of its quantum fails closed and names the item.
## Decimal strings are parsed as exact rationals; no float is used for any value.

const Catalog = preload("res://src/formal/content/catalog.gd")
const Dec = preload("res://src/formal/model/dec.gd")
const World = preload("res://src/formal/model/world.gd")

const Q := 1000
const CLASSES := ["resident", "commercial", "industrial"]
const STAGES := ["step_up", "transmission", "step_down", "distribution"]
const DISPATCH := ["constant", "sun", "residual_after_storage"]
const FACTORS := ["generator_power_factor", "cooling_factor", "storage_capacity_factor",
	"research_efficiency_factor", "network_factor"]
const FILES := ["buildings.json", "economy-time.json", "fields.json", "technology.json"]

var role := {}          # kind -> generator | cooler | storage | customer | research | network
var dispatch := {}      # generator kind -> constant | sun | residual_after_storage
var klass := {}         # customer kind -> class index (0 resident, 1 commercial, 2 industrial)
var stage := {}         # network kind -> stage index (0 step_up .. 3 distribution)
var life_ms := {}       # generator kind -> running life in ms
var factor_nodes := {}  # factor name -> {node id: decimal string}
var phases: Array = []  # Fixed JSON phase table; sun_factor is retained for display, not recomputed.
var demand_mE := {}     # field id -> [phase][class] = base × demand factor, mE per tick
var cycle_s := 0
var offset_s := 0
var checks := 0         # exactness checks done by the compile
var _tab := {}          # kind -> [level] -> row (values per tech factor where one applies)
var _rates := {}        # cache: factor signature -> rates()
var _bad := ""


## Returns {ok, error, eco}. Re-checks the four file hashes against Catalog.FILE_SHA.
static func load_dir(dir: String = Catalog.DEFAULT_DIR) -> Dictionary:
	var data := {}
	for n in FILES:
		var p := dir.path_join(n)
		if not FileAccess.file_exists(p) or FileAccess.get_sha256(p) != Catalog.FILE_SHA[n]:
			return {"ok": false, "error": n + "|内容文件缺失或哈希不符", "eco": null}
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(p))
		if typeof(parsed) != TYPE_DICTIONARY:
			return {"ok": false, "error": n + "|内容文件无法解析", "eco": null}
		data[n] = parsed
	return compile(data)


## Compile already-parsed content (used by load_dir and by fail-closed tests).
static func compile(data: Dictionary) -> Dictionary:
	var e = load("res://src/formal/model/econ.gd").new()
	var err: String = e._build(data)
	if err != "":
		return {"ok": false, "error": err, "eco": null}
	return {"ok": true, "error": "", "eco": e}


## Exact rational [num, den] of a non-negative decimal: a string of digits with at most one '.'
## (".75", "1.30", "0"), or an integer-valued JSON number. [] if anything else.
static func rat(v) -> Array:
	if typeof(v) == TYPE_INT or typeof(v) == TYPE_FLOAT:
		var r := Dec.json_int(v)
		return [r["v"], 1] if r["ok"] and r["v"] >= 0 else []
	if typeof(v) != TYPE_STRING:
		return []
	var t: String = v
	if t.length() == 0 or t.length() > 12:
		return []
	var num := 0
	var den := 1
	var dot := false
	var digits := 0
	for ch in t:
		if ch == ".":
			if dot:
				return []
			dot = true
			continue
		var dv := "0123456789".find(ch)
		if dv < 0:
			return []
		num = num * 10 + dv
		digits += 1
		if dot:
			den *= 10
	if digits == 0:
		return []
	return [num, den]


## quantum × Π parts as an exact integer: {ok, v}. Not ok if a part is malformed or inexact.
static func scaled(parts: Array, quantum: int) -> Dictionary:
	var n := quantum
	var d := 1
	for p in parts:
		var r := rat(p)
		if r.is_empty():
			return {"ok": false, "v": 0}
		n *= r[0]
		d *= r[1]
		var g := _gcd(n, d)
		n /= g
		d /= g
	if d != 1:
		return {"ok": false, "v": 0}
	return {"ok": true, "v": n}


static func _gcd(a: int, b: int) -> int:
	while b != 0:
		var t := a % b
		a = b
		b = t
	return maxi(a, 1)


## a > b for two decimal strings (exact cross multiplication).
static func dec_gt(a, b) -> bool:
	var x := rat(a)
	var y := rat(b)
	return x[0] * y[1] > y[0] * x[1]


func _need(parts: Array, label: String) -> int:
	checks += 1
	var r := scaled(parts, Q)
	if not r["ok"] and _bad == "":
		_bad = label + "|不是 1/1000 量子的整数倍或格式不符"
	return r["v"]


func _int(v, label: String) -> int:
	var r := Dec.json_int(v)
	if not r["ok"] and _bad == "":
		_bad = label + "|不是整数"
	return r["v"]


## Values a factor can take: "1" plus every node value of that name.
func _values(f: String) -> Array:
	var out := ["1"]
	for nid in factor_nodes[f]:
		var v: String = factor_nodes[f][nid]
		if not (v in out):
			out.append(v)
	return out


func _build(data: Dictionary) -> String:
	for f in FACTORS:
		factor_nodes[f] = {}
	for t in data["technology.json"]["nodes"]:
		for k in t["effects"]:
			if not String(k).ends_with("_factor"):
				continue
			if not (k in FACTORS):
				return "technology.json|未知倍率 %s" % k
			if typeof(t["effects"][k]) != TYPE_STRING or rat(t["effects"][k]).is_empty():
				return "technology.json|%s %s 不是十进制串" % [t["id"], k]
			factor_nodes[k][t["id"]] = t["effects"][k]
	var E: Dictionary = data["economy-time.json"]
	var hour_s := _int(E["seconds_per_operating_hour"], "economy-time.json seconds_per_operating_hour")
	cycle_s = _int(E["cycle_s"], "economy-time.json cycle_s")
	offset_s = _int(E["initial_cycle_offset_s"], "economy-time.json initial_cycle_offset_s")
	if _bad != "":
		return _bad
	if hour_s <= 0 or cycle_s != 24 * hour_s or offset_s < 0 or offset_s >= cycle_s:
		return "economy-time.json|经营时钟参数不符"
	var suns: Array = []
	var dfs: Array = []
	var expect_start := 0
	for p in E["phases"]:
		var a := _int(p["start_hour"], "phase start_hour")
		var b := _int(p["end_hour"], "phase end_hour")
		if _bad != "":
			return _bad
		if a != expect_start or b <= a:
			return "economy-time.json|时段不连续：%s" % str(p.get("name"))
		expect_start = b
		var price: Array = []
		for c in CLASSES:
			price.append(_need([p["price_C_E"][c]], "economy-time.json %s %s 价格" % [p["name"], c]))
		if rat(p["sun_factor"]).is_empty():
			return "economy-time.json|%s 日照系数不是十进制串" % p["name"]
		for c in CLASSES:
			if rat(p["demand_factor"][c]).is_empty():
				return "economy-time.json|%s %s 需求系数不是十进制串" % [p["name"], c]
		phases.append({"name": p["name"], "start_s": a * hour_s, "end_s": b * hour_s, "price_mC": price, "sun_factor": p["sun_factor"]})
		suns.append(p["sun_factor"])
		dfs.append(p["demand_factor"])
	if expect_start != 24:
		return "economy-time.json|时段未覆盖 24 经营小时"
	var lf: Dictionary = data["buildings.json"]["level_factors"]
	for b in data["buildings.json"]["buildings"]:
		var id: String = b["id"]
		var p: Dictionary = b["parameters_L0"]
		role[id] = b["role"]
		var rows: Array = []
		for lv in 3:
			var row := {}
			var at := "buildings.json %s L%d " % [id, lv]
			match role[id]:
				"generator":
					if not (p["dispatch"] in DISPATCH):
						return "buildings.json|%s 未知调度 %s" % [id, str(p["dispatch"])]
					dispatch[id] = p["dispatch"]
					row["power"] = {}
					for tf in _values("generator_power_factor"):
						var arr := PackedInt64Array()
						for i in phases.size():
							var parts := [p["power_E_s"], lf["generator"]["power"][lv], tf]
							if dispatch[id] == "sun":
								parts.append(suns[i])
							arr.append(_need(parts, at + "出力 ×" + tf + " " + phases[i]["name"]))
						if dispatch[id] == "residual_after_storage" and (arr[0] <= 0 or World.G6_D % arr[0] != 0):
							return "buildings.json|%s 燃气额定 %d mE 不整除 G6 余数分母" % [id, arr[0]]
						row["power"][tf] = arr
					row["heat"] = _need([p["heat_H_s"], lf["generator"]["heat"][lv]], at + "产热")
				"cooler":
					row["cool"] = {}
					for tf in _values("cooling_factor"):
						row["cool"][tf] = _need([p["cooling_H_s"], lf["cooler"]["cooling"][lv], tf], at + "散热 ×" + tf)
				"storage":
					row["cap"] = {}
					for tf in _values("storage_capacity_factor"):
						row["cap"][tf] = _need([p["capacity_E"], lf["storage"]["capacity"][lv], tf], at + "容量 ×" + tf)
					row["chg"] = _need([p["charge_E_s"], lf["storage"]["rates"][lv]], at + "充电率")
					row["dis"] = _need([p["discharge_E_s"], lf["storage"]["rates"][lv]], at + "放电率")
				"customer":
					var c := CLASSES.find(p["customer_class"])
					if c < 0:
						return "buildings.json|%s 未知客户类" % id
					klass[id] = c
					row["svc"] = _need([p["service_E_s"], lf["customer"]["service"][lv]], at + "接入吞吐")
				"research":
					row["load"] = _need([p["load_E_s"], lf["research"]["load"][lv]], at + "耗电上限")
					row["eff"] = {}
					for tf in _values("research_efficiency_factor"):
						row["eff"][tf] = _need([p["efficiency_RP_E"], lf["research"]["efficiency"][lv], tf], at + "效率 ×" + tf)
				"network":
					var s := STAGES.find(p["stage"])
					if s < 0:
						return "buildings.json|%s 未知网段" % id
					stage[id] = s
					row["thr"] = {}
					for tf in _values("network_factor"):
						row["thr"][tf] = _need([p["throughput_E_s"], lf["network"]["throughput"][lv], tf], at + "吞吐 ×" + tf)
				_:
					return "buildings.json|%s 未知类别" % id
			rows.append(row)
		_tab[id] = rows
		if role[id] == "generator":
			life_ms[id] = _int(b["maintenance"]["life_running_s"], id + " life_running_s") * 1000
	for f in data["fields.json"]["fields"]:
		var per: Array = []
		for i in phases.size():
			var cls: Array = []
			for c in CLASSES:
				cls.append(_need([f["market_base_E_s"][c], dfs[i][c]], "fields.json %s %s 需求 %s" % [f["id"], c, phases[i]["name"]]))
			per.append(cls)
		demand_mE[f["id"]] = per
	return _bad


## Phase index of the tick that starts at committed time t (FT-01 §1: phase=(360+t)%1440, [start,end)).
func phase_index(t: int) -> int:
	var off := (offset_s + t) % cycle_s
	for i in phases.size():
		if off >= phases[i]["start_s"] and off < phases[i]["end_s"]:
			return i
	return -1


## Strongest researched value of each tech factor (FT-01 §2.2: the max, never a product).
func tech_factors(researched: Array) -> Dictionary:
	var tf := {}
	for f in FACTORS:
		var best := "1"
		for nid in factor_nodes[f]:
			if nid in researched and dec_gt(factor_nodes[f][nid], best):
				best = factor_nodes[f][nid]
		tf[f] = best
	return tf


## Effective integer rates for a researched set: {tf, kind: {id: [L0, L1, L2]}} with per role
## generator {power: PackedInt64Array per phase (mE), heat (mH)}, cooler {cool (mH)},
## storage {cap, chg, dis (mE)}, customer {svc (mE)}, research {load (mE), eff (mRP/E)},
## network {thr (mE)}. Level factor first, then the tech factor (FT-01 §2.2). Cached; read only.
func rates(researched: Array) -> Dictionary:
	var tf := tech_factors(researched)
	var key := ""
	for f in FACTORS:
		key += tf[f] + "|"
	if _rates.has(key):
		return _rates[key]
	var kinds := {}
	for id in _tab:
		var lv: Array = []
		for row in _tab[id]:
			match role[id]:
				"generator":
					lv.append({"power": row["power"][tf["generator_power_factor"]], "heat": row["heat"]})
				"cooler":
					lv.append({"cool": row["cool"][tf["cooling_factor"]]})
				"storage":
					lv.append({"cap": row["cap"][tf["storage_capacity_factor"]], "chg": row["chg"], "dis": row["dis"]})
				"customer":
					lv.append({"svc": row["svc"]})
				"research":
					lv.append({"load": row["load"], "eff": row["eff"][tf["research_efficiency_factor"]]})
				"network":
					lv.append({"thr": row["thr"][tf["network_factor"]]})
		kinds[id] = lv
	var out := {"tf": tf, "kind": kinds}
	_rates[key] = out
	return out
