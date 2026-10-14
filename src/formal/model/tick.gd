extends RefCounted
## FT-04 one-second step (FT-01 §3.3 steps 1–7 and the commit; FT-02 §5.2–§5.6).
## The phase is sampled at tick start from the committed t (= k); enabled fields run F01→F06.
## Per field:
##   1. repairs with end_t ≤ k finish first (life to max, status ok, expired_t null, thermal repair
##      switches the unit off, G6 carry_life to 0; heat and carry_heat are kept);
##   2–6. gather, route and check the energy flow (Flow);
##   7. heat and normal wear from the actual output (wind/coal whenever running, solar only with
##      sun, G6 in proportion with the fixed-denominator carry), clamp to 1000 H, cooling share over
##      orthogonal C–G contacts for every generator of the field (paused, broken and under repair
##      included), overheat wear, expiry class with expired_t = k (Thermal).
## Battery stock changes per battery; coins and RP are summed over all fields. Generator changes
## are made on copies: the world changes only if every assertion held, including canonical
## balances, RP >= 0, coins + income and RP + gain within int64 and t + 1 within 2^53 - 1;
## otherwise ok=false and the world is untouched (FT-02 §9.5 fault barrier).
## Auto-maintenance and first aid (FT-02 §6) run after the commit and are not part of this step (FT-05).

const World = preload("res://src/formal/model/world.gd")
const Dec = preload("res://src/formal/model/dec.gd")
const Flow = preload("res://src/formal/model/flow.gd")
const Thermal = preload("res://src/formal/model/thermal.gd")

const GEN_COLS := ["gen_on", "heat_mH", "life_ms", "status", "expired_t", "repair", "carry_heat", "carry_life"]


## One tick on w (in place, only when ok). Returns {ok, errors[], t (tick start), phase, income_uC,
## rp_uRP, repaired: [{id, kind}], expired: [{id, status}], fields: [{in: gather, out: route, heat}]}
## with heat = per generator (id order) ids/out/add_mH/cut_mH/wear_ms/cooled_mH/over_ms/heat_mH/
## life_ms/status, per cooler c_ids/c_cap/c_used/c_adj, and rounds.
static func step(cat, eco, w: Dictionary) -> Dictionary:
	var k: int = w["t"]
	var ph: int = eco.phase_index(k)
	var rep := {"ok": false, "errors": [], "t": k, "phase": ph, "income_uC": 0, "rp_uRP": 0,
		"repaired": [], "expired": [], "fields": []}
	if ph < 0:
		rep["errors"].append("no phase for t=%d" % k)
		return rep
	var c0 := Dec.parse(w["coins_uC"])
	var r0 := Dec.parse(w["rp_uRP"])
	if not c0["ok"] or not r0["ok"] or r0["v"] < 0:
		rep["errors"].append("coins_uC / rp_uRP not canonical int64 (RP >= 0) at tick start")
	if k >= Dec.MAX_JSON_INT:
		rep["errors"].append("t + 1 above 2^53 - 1")
	var rates: Dictionary = eco.rates(w["researched"])
	var by_field := {}
	for d in w["devices"]:
		if not by_field.has(d["field"]):
			by_field[d["field"]] = []
		by_field[d["field"]].append(d)
	var stock := {}
	var staged := {}
	var errors: Array = rep["errors"]
	for fr in w["fields"]:
		if not fr["enabled"]:
			continue
		var devs: Array = []
		var gens: Array = []
		var cools: Array = []
		for d in by_field.get(fr["id"], []):
			match eco.role[d["kind"]]:
				"generator":
					var nd: Dictionary = d.duplicate()
					_finish_repair(eco, nd, k, rep)
					staged[nd["id"]] = nd
					gens.append(nd)
					devs.append(nd)
				"cooler":
					cools.append(d)
					devs.append(d)
				_:
					devs.append(d)
		var g := Flow.gather(eco, rates, fr, devs, ph)
		var o := Flow.route(g)
		errors.append_array(g["errors"])
		errors.append_array(Flow.check(g, o))
		var delta := 0
		for i in g["s_ids"].size():
			var nv: int = g["s_stock"][i] - o["s_dis"][i] + o["s_ch"][i]
			if nv < 0 or nv > g["s_cap"][i]:
				errors.append("device %d stock after tick %d outside [0,%d]" % [g["s_ids"][i], nv, g["s_cap"][i]])
			stock[g["s_ids"][i]] = nv
			delta += nv - g["s_stock"][i]
		if delta != o["ch"] - o["dis"]:
			errors.append(fr["id"] + " Σ stock change != Ch - D")
		var th := _heat(cat, eco, rates, gens, cools, g, o, ph, k, rep)
		errors.append_array(th["errors"])
		rep["income_uC"] += o["income_uC"]
		rep["rp_uRP"] += o["rp_uRP"]
		rep["fields"].append({"in": g, "out": o, "heat": th})
	# Both sums are checked before anything is written (income / RP are >= 0 by Flow.check, so
	# INT64_MAX - inc cannot wrap); a sum above int64 fails the tick instead of wrapping.
	if c0["v"] > Dec.INT64_MAX - rep["income_uC"]:
		errors.append("coins_uC %d + income %d above int64" % [c0["v"], rep["income_uC"]])
	if r0["v"] > Dec.INT64_MAX - rep["rp_uRP"]:
		errors.append("rp_uRP %d + %d above int64" % [r0["v"], rep["rp_uRP"]])
	if not errors.is_empty():
		return rep
	for d in w["devices"]:
		if stock.has(d["id"]):
			d["stock_mE"] = stock[d["id"]]
		elif staged.has(d["id"]):
			var s: Dictionary = staged[d["id"]]
			for c in GEN_COLS:
				d[c] = s[c]
	w["coins_uC"] = Dec.fmt(c0["v"] + rep["income_uC"])
	w["rp_uRP"] = Dec.fmt(r0["v"] + rep["rp_uRP"])
	w["t"] = k + 1
	rep["ok"] = true
	return rep


## §5.2 step 1 on a staged generator row: a repair whose end_t ≤ k is finished before this tick
## produces. Heat and carry_heat are kept; gen_on is kept by a normal repair (FT-02 §3.1).
static func _finish_repair(eco, d: Dictionary, k: int, rep: Dictionary) -> void:
	var r = d["repair"]
	if r == null or r["end_t"] > k:
		return
	d["life_ms"] = eco.life_ms[d["kind"]]
	d["status"] = "ok"
	d["expired_t"] = null
	if r["kind"] == "thermal":
		d["gen_on"] = false
	d["repair"] = null
	if d["carry_life"] != null:
		d["carry_life"] = 0
	rep["repaired"].append({"id": d["id"], "kind": r["kind"]})


## §5.2 step 2 (heat and wear of what was actually produced) and step 7 (clamp, cooling, overheat,
## expiry) on the staged generator rows of one field. g/o: this field's gather/route.
static func _heat(cat, eco, rates: Dictionary, gens: Array, cools: Array, g: Dictionary, o: Dictionary, ph: int, k: int, rep: Dictionary) -> Dictionary:
	var kr: Dictionary = rates["kind"]
	var th := {"ids": [], "out": [], "add_mH": [], "cut_mH": [], "wear_ms": [], "cooled_mH": [],
		"over_ms": [], "heat_mH": [], "life_ms": [], "status": [],
		"c_ids": [], "c_cap": [], "c_used": [], "c_adj": [], "rounds": 0, "errors": []}
	var errors: Array = th["errors"]
	var out := {}
	for i in g["gen_ids"].size():
		out[g["gen_ids"][i]] = g["gen_out"][i]
	for i in g["gas_ids"].size():
		out[g["gas_ids"][i]] = o["gas_out"][i]
	var dem: Array = []
	for d in gens:
		var id: int = d["id"]
		var lmax: int = eco.life_ms[d["kind"]]
		if d["heat_mH"] < 0 or d["heat_mH"] > World.HEAT_MAX_MH or d["life_ms"] < 0 or d["life_ms"] > lmax \
				or not (d["status"] in World.G_STATUS):
			errors.append("generator %d state out of range at tick start" % id)
		var r: Dictionary = kr[d["kind"]][d["level"]]
		var po: int = out.get(id, 0)
		var add := 0
		var wear := 0
		if eco.dispatch[d["kind"]] == "residual_after_storage":
			var c := Thermal.g6(po, r["power"][ph], r["heat"], d["carry_heat"], d["carry_life"])
			errors.append_array(c["errors"])
			add = c["add_mH"]
			wear = c["wear_ms"]
			d["carry_heat"] = c["carry_heat"]
			d["carry_life"] = c["carry_life"]
		elif po > 0:
			add = r["heat"]
			wear = Thermal.WEAR_MS
		var h: int = d["heat_mH"] + add
		var cut := maxi(0, h - World.HEAT_MAX_MH)
		d["heat_mH"] = h - cut
		wear = mini(wear, d["life_ms"])
		d["life_ms"] -= wear
		dem.append(d["heat_mH"])
		th["ids"].append(id)
		th["out"].append(po)
		th["add_mH"].append(add)
		th["cut_mH"].append(cut)
		th["wear_ms"].append(wear)
	for d in cools:
		th["c_ids"].append(d["id"])
		th["c_cap"].append(kr[d["kind"]][d["level"]]["cool"])
	th["c_adj"] = Thermal.adjacency(cat, gens, cools)
	var sh := Thermal.share(th["c_cap"], dem, th["c_adj"], th["c_ids"], th["ids"])
	errors.append_array(sh["errors"])
	th["c_used"] = sh["used"]
	th["rounds"] = sh["rounds"]
	for i in gens.size():
		var d: Dictionary = gens[i]
		d["heat_mH"] -= sh["cooled"][i]
		var over := 0
		if d["heat_mH"] > Thermal.OVERHEAT_MH:
			over = mini(Thermal.OVERHEAT_WEAR_MS, d["life_ms"])
			d["life_ms"] -= over
		if d["status"] == "ok" and d["life_ms"] == 0:
			d["status"] = "heat_broken" if d["heat_mH"] > Thermal.OVERHEAT_MH else "normal_expired"
			d["expired_t"] = k
			rep["expired"].append({"id": d["id"], "status": d["status"]})
		if d["heat_mH"] < 0 or d["heat_mH"] > World.HEAT_MAX_MH or d["life_ms"] < 0:
			errors.append("generator %d heat/life out of range after tick" % d["id"])
		th["cooled_mH"].append(sh["cooled"][i])
		th["over_ms"].append(over)
		th["heat_mH"].append(d["heat_mH"])
		th["life_ms"].append(d["life_ms"])
		th["status"].append(d["status"])
	return th
