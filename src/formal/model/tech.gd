extends RefCounted
## Research command (FT-01 §7): a node is bought once with RP and takes effect at once, if every
## prerequisite is researched. Pure like commands.gd: {ok, world (candidate copy), reasons[]},
## every failing reason listed. Effects are read from w.researched by Econ.rates().

const Dec = preload("res://src/formal/model/dec.gd")

const URP_PER_RP := 1000000


static func _r(code: String, arg = null) -> Dictionary:
	return {"code": code, "arg": arg}


static func research_reasons(cat, w: Dictionary, nid: String) -> Array:
	if not cat.nodes.has(nid):
		return [_r("UNKNOWN_NODE", nid)]
	if nid in w["researched"]:
		return [_r("ALREADY_RESEARCHED", nid)]
	var out: Array = []
	for p in cat.nodes[nid]["prereqs"]:
		if not (p in w["researched"]):
			out.append(_r("PREREQ_MISSING", p))
	var need: int = cat.nodes[nid]["cost_RP"] * URP_PER_RP
	var have: int = Dec.parse(w["rp_uRP"])["v"]
	if have < need:
		out.append(_r("RP_SHORT", (need - have + URP_PER_RP - 1) / URP_PER_RP))
	return out


static func research(cat, w: Dictionary, nid: String) -> Dictionary:
	var reasons := research_reasons(cat, w, nid)
	if not reasons.is_empty():
		return {"ok": false, "world": w, "reasons": reasons}
	var c: Dictionary = w.duplicate(true)
	c["researched"].append(nid)
	c["rp_uRP"] = Dec.fmt(Dec.parse(c["rp_uRP"])["v"] - cat.nodes[nid]["cost_RP"] * URP_PER_RP)
	return {"ok": true, "world": c, "reasons": []}
