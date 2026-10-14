extends RefCounted
## FT-04 one-second step, economy part (FT-01 §3.3 steps 1–6 and the commit, FT-02 §5.2).
## The phase is sampled at tick start from the committed t; enabled fields run F01→F06; each is
## gathered, routed and checked (Flow); battery stock changes per battery; coins and RP are summed
## over all fields. The world changes only if every assertion held: otherwise ok=false and the
## world is untouched, so the session can stop at its fault barrier (FT-02 §9.5).
## Not in this step yet (next FT-04/FT-05 commits): repair completion, heat add / cooling /
## overheat, life wear and expiry classification, G6 heat/life carry, auto-maintenance, first aid.

const World = preload("res://src/formal/model/world.gd")
const Dec = preload("res://src/formal/model/dec.gd")
const Flow = preload("res://src/formal/model/flow.gd")


## One tick on w (in place, only when ok). Returns
## {ok, errors[], t (tick start), phase, income_uC, rp_uRP, fields: [{in: gather, out: route}]}.
static func step(eco, w: Dictionary) -> Dictionary:
	var k: int = w["t"]
	var ph: int = eco.phase_index(k)
	var rep := {"ok": false, "errors": [], "t": k, "phase": ph, "income_uC": 0, "rp_uRP": 0, "fields": []}
	if ph < 0:
		rep["errors"].append("no phase for t=%d" % k)
		return rep
	var rates: Dictionary = eco.rates(w["researched"])
	var by_field := {}
	for d in w["devices"]:
		if not by_field.has(d["field"]):
			by_field[d["field"]] = []
		by_field[d["field"]].append(d)
	var stock := {}
	var errors: Array = rep["errors"]
	for fr in w["fields"]:
		if not fr["enabled"]:
			continue
		var g := Flow.gather(eco, rates, fr, by_field.get(fr["id"], []), ph)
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
		rep["income_uC"] += o["income_uC"]
		rep["rp_uRP"] += o["rp_uRP"]
		rep["fields"].append({"in": g, "out": o})
	if not errors.is_empty():
		return rep
	for d in w["devices"]:
		if stock.has(d["id"]):
			d["stock_mE"] = stock[d["id"]]
	w["coins_uC"] = Dec.fmt(World.coins_uC(w) + rep["income_uC"])
	w["rp_uRP"] = Dec.fmt(Dec.parse(w["rp_uRP"])["v"] + rep["rp_uRP"])
	w["t"] = k + 1
	rep["ok"] = true
	return rep
