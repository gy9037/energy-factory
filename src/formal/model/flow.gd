extends RefCounted
## FT-04 per-field energy flow (FT-01 §3.1–§3.3 steps 1–6, FT-02 §5.1–§5.2). Integers only:
## energy mE per tick, income µC, research µRP. gather() reads one field of a world into plain
## request lists; route() is a pure function of those lists; check() re-verifies every §5.2
## assertion on the result. None of them modifies the world.

const KEYS3 := [0, 1, 2]


## Largest-remainder apportion (FT-02 §5.1, K-05). keys/weights are parallel Arrays (keys unique,
## weights >= 0). floor(amount·w/W) first, then one unit each to the largest remainders
## amount·w mod W, ties to the lower key. Sum is exactly amount; with amount <= W no part
## exceeds its weight, and a zero weight never receives a unit.
static func apportion(amount: int, keys: Array, weights: Array) -> Array:
	var n := weights.size()
	var out: Array = []
	out.resize(n)
	out.fill(0)
	var total := 0
	for wv in weights:
		total += wv
	if amount == 0 or total == 0:
		return out
	var given := 0
	var rem: Array = []
	for i in n:
		var p: int = amount * weights[i]
		out[i] = p / total
		given += out[i]
		var r: int = p % total
		if r > 0:
			rem.append([r, keys[i], i])
	var left := amount - given
	if left > 0:
		rem.sort_custom(func(a, b): return a[0] > b[0] or (a[0] == b[0] and a[1] < b[1]))
		for j in left:
			out[rem[j][2]] += 1
	return out


static func _sum(a: Array) -> int:
	var s := 0
	for v in a:
		s += v
	return s


## Empty request record; gather() fills it from a world, tests may fill it directly.
## Lists are parallel per device, in device id order.
static func blank(fid: String, ph: int, priority: String, price_mC: Array, demand_mE: Array) -> Dictionary:
	return {
		"field": fid, "phase": ph, "priority": priority, "price_mC": price_mC.duplicate(),
		"demand": demand_mE.duplicate(), "errors": [],
		"net": [0, 0, 0, 0], "net_n": [0, 0, 0, 0],
		"gen_ids": [], "gen_out": [],
		"gas_ids": [], "gas_rated": [],
		"cu_ids": [[], [], []], "cu_w": [[], [], []],
		"r_ids": [], "r_load": [], "r_eff": [],
		"s_ids": [], "s_stock": [], "s_cap": [], "s_d": [], "s_c": [],
	}


## Step 1–2 inputs of one field (FT-01 §3.3): network sums by stage, running non-gas output P0,
## running G6 rated output, U/R/S request lists with each battery's feasible d_i/c_i.
## devs: the field's device rows in id order. ph: phase index. Generator is running when its
## switch is on, status ok, not under repair and the field is not paused.
static func gather(eco, rates: Dictionary, fr: Dictionary, devs: Array, ph: int) -> Dictionary:
	var fid: String = fr["id"]
	var g := blank(fid, ph, fr["priority"], eco.phases[ph]["price_mC"], eco.demand_mE[fid][ph])
	var kr: Dictionary = rates["kind"]
	for d in devs:
		var k: String = d["kind"]
		var r: Dictionary = kr[k][d["level"]]
		match eco.role[k]:
			"generator":
				var on: bool = d["gen_on"] and d["status"] == "ok" and d["repair"] == null and not fr["paused"]
				if eco.dispatch[k] == "residual_after_storage":
					if on:
						g["gas_ids"].append(d["id"])
						g["gas_rated"].append(r["power"][ph])
				else:
					g["gen_ids"].append(d["id"])
					g["gen_out"].append(r["power"][ph] if on else 0)
			"network":
				var s: int = eco.stage[k]
				g["net"][s] += r["thr"]
				g["net_n"][s] += 1
			"customer":
				var c: int = eco.klass[k]
				g["cu_ids"][c].append(d["id"])
				g["cu_w"][c].append(r["svc"])
			"research":
				g["r_ids"].append(d["id"])
				g["r_load"].append(r["load"])
				g["r_eff"].append(r["eff"])
			"storage":
				var st: int = d["stock_mE"]
				if st < 0 or st > r["cap"]:
					g["errors"].append("device %d stock %d outside [0,%d]" % [d["id"], st, r["cap"]])
				g["s_ids"].append(d["id"])
				g["s_stock"].append(st)
				g["s_cap"].append(r["cap"])
				g["s_d"].append(mini(st, r["dis"]))
				g["s_c"].append(mini(r["cap"] - st, r["chg"]))
	return g


## Steps 3–6 (FT-01 §3.3) on one field, then the per-class / per-device split (FT-01 §3.2,
## FT-02 §5.1). Aggregates: p0 b0 load dis gas a sold research ch waste waste_up (mE),
## income_uC, rp_uRP; requests c_up c_dist class_req sale_req research_req d_sum c_sum gas_cap.
## Per device (parallel to the request lists): gen_out, gas_out, cu_sold[class], r_use, r_rp,
## s_dis, s_ch. Without a complete grid nothing moves and P0 is all waste.
# Bounded pure-input memoization; no world references or caller-owned output escapes.
# Original route calculation remains below as route_uncached; Tick still calls check every tick.
static var _route_cache: Dictionary = {}
const ROUTE_CACHE_FIELDS := ["F01", "F02", "F03", "F04", "F05", "F06"]

static func route(g: Dictionary) -> Dictionary:
	var fid: String = g.get("field", "")
	if not fid in ROUTE_CACHE_FIELDS:
		return route_uncached(g)
	if _route_cache.has(fid) and _route_cache[fid]["input"] == g:
		return _route_cache[fid]["output"].duplicate(true)
	var out: Dictionary = route_uncached(g)
	if out.has("gas_out"):
		_route_cache[fid] = {"input": g.duplicate(true), "output": out.duplicate(true)}
	return out


static func route_uncached(g: Dictionary) -> Dictionary:
	var net: Array = g["net"]
	var connected: bool = g["net_n"][0] > 0 and g["net_n"][1] > 0 and g["net_n"][2] > 0 and g["net_n"][3] > 0
	var c_up: int = mini(net[0], mini(net[1], net[2]))
	var c_dist: int = net[3]
	var class_sum := [0, 0, 0]
	var class_req := [0, 0, 0]
	for c in 3:
		class_sum[c] = _sum(g["cu_w"][c])
		class_req[c] = mini(class_sum[c], g["demand"][c])
	var sreq := _sum(class_req)
	var rreq := _sum(g["r_load"])
	var d_sum := _sum(g["s_d"])
	var c_sum := _sum(g["s_c"])
	var gas_cap := _sum(g["gas_rated"])
	var p0 := _sum(g["gen_out"])
	var o := {
		"connected": connected, "c_up": c_up, "c_dist": c_dist, "class_sum": class_sum,
		"class_req": class_req, "sale_req": sreq, "research_req": rreq,
		"d_sum": d_sum, "c_sum": c_sum, "gas_cap": gas_cap,
		"p0": p0, "b0": 0, "load": 0, "dis": 0, "gas": 0, "a": 0, "sold": 0, "research": 0,
		"ch": 0, "waste": p0, "waste_up": 0, "income_uC": 0, "rp_uRP": 0,
		"class_sold": [0, 0, 0], "gen_out": g["gen_out"].duplicate(),
	}
	var b0 := 0
	var load := 0
	var dis := 0
	var pg := 0
	var a := 0
	var s := 0
	var r := 0
	var ch := 0
	if connected:
		b0 = mini(p0, c_up)
		load = mini(sreq + rreq, c_dist)
		dis = mini(d_sum, maxi(0, load - b0))
		pg = mini(gas_cap, mini(maxi(0, c_up - b0), maxi(0, load - b0 - dis)))
		a = mini(b0 + dis + pg, load)
		if g["priority"] == "research":
			r = mini(a, rreq)
			s = mini(a - r, sreq)
		else:
			s = mini(a, sreq)
			r = mini(a - s, rreq)
		ch = 0 if dis > 0 else mini(maxi(0, b0 - a), c_sum)
		o["waste_up"] = p0 - b0
	o["b0"] = b0
	o["load"] = load
	o["dis"] = dis
	o["gas"] = pg
	o["a"] = a
	o["sold"] = s
	o["research"] = r
	o["ch"] = ch
	o["waste"] = p0 + pg + dis - s - r - ch
	var cs := apportion(s, KEYS3, class_req)
	o["class_sold"] = cs
	var income := 0
	var cu_sold: Array = []
	for c in 3:
		income += cs[c] * g["price_mC"][c]
		cu_sold.append(apportion(cs[c], g["cu_ids"][c], g["cu_w"][c]))
	o["income_uC"] = income
	o["cu_sold"] = cu_sold
	var r_use := apportion(r, g["r_ids"], g["r_load"])
	var r_rp: Array = []
	var rp := 0
	for i in r_use.size():
		r_rp.append(r_use[i] * g["r_eff"][i])
		rp += r_rp[i]
	o["r_use"] = r_use
	o["r_rp"] = r_rp
	o["rp_uRP"] = rp
	o["s_dis"] = apportion(dis, g["s_ids"], g["s_d"])
	o["s_ch"] = apportion(ch, g["s_ids"], g["s_c"])
	o["gas_out"] = apportion(pg, g["gas_ids"], g["gas_rated"])
	return o


## FT-02 §5.2 per-field assertions on route(g). Returns a list of problems (empty = all held).
static func check(g: Dictionary, o: Dictionary) -> Array:
	var bad: Array = []
	var f: String = g["field"]
	if o["p0"] + o["gas"] + o["dis"] != o["sold"] + o["research"] + o["ch"] + o["waste"]:
		bad.append(f + " conservation P0+Pg+D != sold+research+Ch+waste")
	for k in ["p0", "b0", "load", "dis", "gas", "a", "sold", "research", "ch", "waste", "waste_up", "income_uC", "rp_uRP"]:
		if o[k] < 0:
			bad.append("%s negative %s" % [f, k])
	if o["sold"] + o["research"] != o["a"] or o["a"] > o["load"] or o["load"] > o["c_dist"]:
		bad.append(f + " delivery exceeds load/C_dist")
	if o["b0"] > o["p0"] or o["b0"] + o["gas"] > o["c_up"]:
		bad.append(f + " upstream exceeds C_up")
	if o["dis"] > o["d_sum"] or o["ch"] > o["c_sum"] or (o["dis"] > 0 and o["ch"] > 0):
		bad.append(f + " storage bounds / same-tick charge and discharge")
	if o["gas"] > o["gas_cap"]:
		bad.append(f + " gas exceeds rated")
	if not o["connected"] and (o["a"] != 0 or o["dis"] != 0 or o["ch"] != 0 or o["gas"] != 0 or o["waste"] != o["p0"]):
		bad.append(f + " flow without a complete grid")
	if o["sold"] > o["sale_req"] or o["research"] > o["research_req"]:
		bad.append(f + " branch exceeds its request")
	_parts(bad, f + " class split", o["sold"], o["class_sold"], o["class_req"])
	var income := 0
	for c in 3:
		if o["class_req"][c] > g["demand"][c] or o["class_req"][c] > o["class_sum"][c]:
			bad.append("%s class %d request above market cap or U throughput" % [f, c])
		_parts(bad, "%s class %d device split" % [f, c], o["class_sold"][c], o["cu_sold"][c], g["cu_w"][c])
		income += o["class_sold"][c] * g["price_mC"][c]
	if income != o["income_uC"]:
		bad.append(f + " income != Σ class delivered × price")
	_parts(bad, f + " research split", o["research"], o["r_use"], g["r_load"])
	var rp := 0
	for i in o["r_use"].size():
		rp += o["r_use"][i] * g["r_eff"][i]
	if rp != o["rp_uRP"]:
		bad.append(f + " RP != Σ device energy × own efficiency")
	_parts(bad, f + " discharge split", o["dis"], o["s_dis"], g["s_d"])
	_parts(bad, f + " charge split", o["ch"], o["s_ch"], g["s_c"])
	_parts(bad, f + " gas split", o["gas"], o["gas_out"], g["gas_rated"])
	return bad


static func _parts(bad: Array, label: String, amount: int, parts: Array, caps: Array) -> void:
	if parts.size() != caps.size() or _sum(parts) != amount:
		bad.append(label + " sum")
		return
	for i in parts.size():
		if parts[i] < 0 or parts[i] > caps[i]:
			bad.append(label + " part out of [0, cap]")
			return
