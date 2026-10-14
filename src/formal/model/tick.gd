extends RefCounted
## FT-04 one-second step, economy part (FT-01 §3.3 steps 1–6 and the commit, FT-02 §5.2).
## The phase is sampled at tick start from the committed t; enabled fields run F01→F06; each is
## gathered, routed and checked (Flow); battery stock changes per battery; coins and RP are summed
## over all fields. The world changes only if every assertion held, including canonical balances,
## RP >= 0, coins + income and RP + gain within int64 and t + 1 within 2^53 - 1: otherwise ok=false
## and the world is untouched, so the session can stop at its fault barrier (FT-02 §9.5).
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
	w["coins_uC"] = Dec.fmt(c0["v"] + rep["income_uC"])
	w["rp_uRP"] = Dec.fmt(r0["v"] + rep["rp_uRP"])
	w["t"] = k + 1
	rep["ok"] = true
	return rep
