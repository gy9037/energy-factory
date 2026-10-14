extends RefCounted
## World commands (FT-02 §7, K-11). Pure functions: they take a world, never touch it or disk,
## and return {ok, world (candidate copy), reasons[]}. Every failing reason is listed, not only
## the first. Reasons are {code, arg} dictionaries; ui/reasons.gd turns them into Chinese text.

const World = preload("res://src/formal/model/world.gd")
const Dec = preload("res://src/formal/model/dec.gd")


static func _r(code: String, arg = null) -> Dictionary:
	return {"code": code, "arg": arg}


static func _done(ok: bool, w, reasons: Array) -> Dictionary:
	return {"ok": ok, "world": w, "reasons": reasons}


## Placement reasons for kind at (x,y,rot) on field, ignoring cells of device `self_id`.
static func placement_reasons(cat, w: Dictionary, fid: String, kind: String, x: int, y: int, rot: int, self_id: int = 0) -> Array:
	var out: Array = []
	if not cat.fields.has(fid):
		return [_r("UNKNOWN_FIELD", fid)]
	if not cat.kinds.has(kind):
		return [_r("UNKNOWN_KIND", kind)]
	if rot < 0 or rot > 3:
		return [_r("BAD_ROTATION", rot)]
	var fr: Dictionary = World.field_rec(w, fid)
	if not fr.get("enabled", false):
		out.append(_r("FIELD_DISABLED", fid))
	var occ := World.occupancy(cat, w, fid)
	var fw: int = cat.fields[fid]["w"]
	var seen := {}
	var out_of := false
	var terrain := false
	for c in World.placed_cells(cat, kind, x, y, rot):
		var l := World.land(cat, w, fid, c.x, c.y)
		match l["state"]:
			"out":
				out_of = true
			"terrain":
				terrain = true
			"unpurchased":
				if not seen.has("U" + l["eid"]):
					seen["U" + l["eid"]] = true
					out.append(_r("UNPURCHASED", l["eid"]))
			"buildable":
				var o := occ[c.y * fw + c.x]
				if o != 0 and o != self_id and not seen.has("O" + str(o)):
					seen["O" + str(o)] = true
					out.append(_r("OCCUPIED", o))
	if terrain:
		out.push_front(_r("TERRAIN"))
	if out_of:
		out.push_front(_r("OUT_OF_FIELD"))
	return out


static func build(cat, w: Dictionary, fid: String, kind: String, x: int, y: int, rot: int) -> Dictionary:
	var reasons := placement_reasons(cat, w, fid, kind, x, y, rot)
	if cat.kinds.has(kind):
		var node: String = cat.kinds[kind]["unlock"]
		if not (node in w["researched"]):
			reasons.append(_r("TECH_MISSING", node))
		var cost: int = cat.kinds[kind]["purchase_C"] * Dec.UC_PER_C
		var have := World.coins_uC(w)
		if have < cost:
			reasons.append(_r("COINS_SHORT", Dec.coins_floor_C(cost - have + Dec.UC_PER_C - 1)))
	if w["next_device_id"] >= Dec.MAX_JSON_INT:
		reasons.append(_r("ID_EXHAUSTED"))
	if not reasons.is_empty():
		return _done(false, w, reasons)
	var c: Dictionary = w.duplicate(true)
	var id: int = c["next_device_id"]
	c["next_device_id"] = id + 1
	c["devices"].append(World.new_device(cat, id, kind, fid, x, y, rot))
	c["coins_uC"] = Dec.fmt(World.coins_uC(c) - cat.kinds[kind]["purchase_C"] * Dec.UC_PER_C)
	World.field_rec(c, fid)["field_rev"] += 1
	return _done(true, c, [])


## CAS: from_* must equal the device's current anchor/rotation. Keeps every other column.
static func move(cat, w: Dictionary, id: int, fx: int, fy: int, frot: int, tx: int, ty: int, trot: int) -> Dictionary:
	var d := World.device(w, id)
	if d.is_empty():
		return _done(false, w, [_r("NOT_FOUND", id)])
	if d["x"] != fx or d["y"] != fy or d["rot"] != frot:
		return _done(false, w, [_r("STALE", id)])
	if fx == tx and fy == ty and frot == trot:
		return _done(false, w, [_r("NO_CHANGE", id)])
	var reasons := placement_reasons(cat, w, d["field"], d["kind"], tx, ty, trot, id)
	if not reasons.is_empty():
		return _done(false, w, reasons)
	var c: Dictionary = w.duplicate(true)
	var cd := World.device(c, id)
	cd["x"] = tx
	cd["y"] = ty
	cd["rot"] = trot
	World.field_rec(c, cd["field"])["field_rev"] += 1
	return _done(true, c, [])


## Reasons why an expansion cannot be bought now (all of them). Empty = purchasable.
static func expansion_reasons(cat, w: Dictionary, fid: String, eid: String) -> Array:
	if not cat.expansions.has(eid) or cat.expansions[eid]["field"] != fid:
		return [_r("UNKNOWN_EXPANSION", eid)]
	var e: Dictionary = cat.expansions[eid]
	var fr := World.field_rec(w, fid)
	var out: Array = []
	if eid in fr["expansions_bought"]:
		return [_r("ALREADY_BOUGHT", eid)]
	if not fr["enabled"]:
		out.append(_r("FIELD_DISABLED", fid))
	for p in e["prereqs"]:
		if not (p in fr["expansions_bought"]):
			out.append(_r("PREREQ_MISSING", p))
	if not (e["tech"] in w["researched"]):
		out.append(_r("TECH_MISSING", e["tech"]))
	var cost: int = e["cost_C"] * Dec.UC_PER_C
	var have := World.coins_uC(w)
	if have < cost:
		out.append(_r("COINS_SHORT", Dec.coins_floor_C(cost - have + Dec.UC_PER_C - 1)))
	return out


## CAS: eid must not be bought yet (a repeat is rejected with ALREADY_BOUGHT, never charged twice).
static func buy_expansion(cat, w: Dictionary, fid: String, eid: String) -> Dictionary:
	var reasons := expansion_reasons(cat, w, fid, eid)
	if not reasons.is_empty():
		return _done(false, w, reasons)
	var c: Dictionary = w.duplicate(true)
	var fr := World.field_rec(c, fid)
	fr["expansions_bought"].append(eid)
	fr["field_rev"] += 1
	c["coins_uC"] = Dec.fmt(World.coins_uC(c) - cat.expansions[eid]["cost_C"] * Dec.UC_PER_C)
	return _done(true, c, [])


## Field priority "sale" | "research" (FT-02 §5.1: which demand the delivered energy meets first).
## Not a layout change, so field_rev is kept (§8.4).
static func set_priority(w: Dictionary, fid: String, pr: String) -> Dictionary:
	if World.field_rec(w, fid).is_empty():
		return _done(false, w, [_r("UNKNOWN_FIELD", fid)])
	if pr != "sale" and pr != "research":
		return _done(false, w, [_r("UNKNOWN_PRIORITY", pr)])
	var fr := World.field_rec(w, fid)
	var out: Array = []
	if not fr["enabled"]:
		out.append(_r("FIELD_DISABLED", fid))
	if fr["priority"] == pr:
		out.append(_r("PRIORITY_SAME", pr))
	if not out.is_empty():
		return _done(false, w, out)
	var c: Dictionary = w.duplicate(true)
	World.field_rec(c, fid)["priority"] = pr
	return _done(true, c, [])
