extends RefCounted
## World commands (FT-02 §7, K-11). Pure functions: they take a world, never touch it or disk,
## and return {ok, world (candidate copy), reasons[]}. Every failing reason is listed, not only
## the first. Reasons are {code, arg} dictionaries; ui/reasons.gd turns them into Chinese text.

const World = preload("res://src/formal/model/world.gd")
const Dec = preload("res://src/formal/model/dec.gd")
const Thermal = preload("res://src/formal/model/thermal.gd")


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
			reasons.append(_r("COINS_SHORT", Dec.short_C(cost, have)))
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


## FT08 adopted §3/13: field activation is separate from buying land. All missing qualifications
## and funding are returned; the model never charges twice or edits the caller's world.
static func field_enable_reasons(cat, w: Dictionary, fid) -> Array:
	if typeof(fid) != TYPE_STRING or not cat.fields.has(fid):
		return [_r("UNKNOWN_FIELD", fid)]
	var fr := World.field_rec(w, fid)
	if fr.get("enabled", false):
		return [_r("ALREADY_ENABLED", fid)]
	var out: Array = []
	var node: String = cat.fields[fid]["unlock"]
	if not node in w["researched"]:
		out.append(_r("TECH_MISSING", node))
	var cost: int = cat.fields[fid]["activation_C"] * Dec.UC_PER_C
	if World.coins_uC(w) < cost:
		out.append(_r("COINS_SHORT", Dec.short_C(cost, World.coins_uC(w))))
	if fr.get("field_rev", 0) >= Dec.MAX_JSON_INT:
		out.append(_r("REV_EXHAUSTED", fid))
	return out


static func enable_field(cat, w: Dictionary, fid) -> Dictionary:
	var reasons := field_enable_reasons(cat, w, fid)
	if not reasons.is_empty():
		return _done(false, w, reasons)
	var c: Dictionary = w.duplicate(true)
	var fr := World.field_rec(c, fid)
	fr["enabled"] = true
	fr["field_rev"] += 1
	c["coins_uC"] = Dec.fmt(World.coins_uC(c) - cat.fields[fid]["activation_C"] * Dec.UC_PER_C)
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
		out.append(_r("COINS_SHORT", Dec.short_C(cost, have)))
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


## The generator row `id`, or a reason why the command cannot target it.
static func _gen(cat, w: Dictionary, id: int) -> Dictionary:
	var d := World.device(w, id)
	if d.is_empty():
		return {"d": d, "r": _r("NOT_FOUND", id)}
	if cat.kinds[d["kind"]]["role"] != "generator":
		return {"d": d, "r": _r("NOT_GENERATOR", id)}
	return {"d": d, "r": null}


## FT01 §2.2 / FT02 §7: per-device CAS, no skipped levels and no healing/refilling.
static func upgrade_reasons(cat, w: Dictionary, id: int, from_level: int) -> Array:
	var d := World.device(w,id)
	if d.is_empty(): return [_r("NOT_FOUND",id)]
	if d["level"] != from_level: return [_r("LEVEL_CHANGED",id)]
	if from_level >= 2: return [_r("MAX_LEVEL")]
	var k: Dictionary = cat.kinds[d["kind"]]
	var out: Array = []
	if not (k["upgrade_tech"][from_level] in w["researched"]): out.append(_r("TECH_MISSING",k["upgrade_tech"][from_level]))
	if k["role"] == "generator" and (d["status"] != "ok" or d["repair"] != null): out.append(_r("REPAIR_BEFORE_UPGRADE"))
	var fee: int = k["upgrade_C"][from_level] * Dec.UC_PER_C
	if World.coins_uC(w) < fee: out.append(_r("COINS_SHORT",Dec.short_C(fee,World.coins_uC(w))))
	return out


static func upgrade(cat, w: Dictionary, id: int, from_level: int) -> Dictionary:
	var reasons := upgrade_reasons(cat,w,id,from_level)
	if not reasons.is_empty(): return _done(false,w,reasons)
	var c: Dictionary = w.duplicate(true)
	var d := World.device(c,id)
	c["coins_uC"] = Dec.fmt(World.coins_uC(c)-cat.kinds[d["kind"]]["upgrade_C"][from_level]*Dec.UC_PER_C)
	d["level"] += 1
	World.field_rec(c,d["field"])["field_rev"] += 1
	return _done(true,c,[])


## Stored field switches: generation pause does not pause cooling, paid repair or stock delivery.
static func field_switch(cat, w: Dictionary, fid: String, key: String, value: bool) -> Dictionary:
	var f := World.field_rec(w,fid)
	if f.is_empty(): return _done(false,w,[_r("UNKNOWN_FIELD",fid)])
	if not f["enabled"]: return _done(false,w,[_r("FIELD_DISABLED",fid)])
	if not (key in ["paused","auto_maint"]): return _done(false,w,[_r("UNKNOWN_COMMAND",key)])
	if key == "auto_maint" and value and not ("T2-01" in w["researched"]): return _done(false,w,[_r("TECH_MISSING","T2-01")])
	if f[key] == value: return _done(false,w,[_r("SWITCH_SAME")])
	var c: Dictionary = w.duplicate(true)
	World.field_rec(c,fid)[key] = value
	return _done(true,c,[])


## Repair kind and price for a broken generator row: {kind: normal|thermal, fee_C, dur_s}.
static func repair_quote(cat, d: Dictionary) -> Dictionary:
	var th: bool = d["status"] == "heat_broken"
	return {"kind": "thermal" if th else "normal", "fee_C": cat.repair_fee_C(d["kind"], d["level"], th),
		"dur_s": cat.repair_duration_s(d["kind"], th)}


## Reasons why repair(id, expect_status) is refused now (all of them). Empty = allowed.
## FT-01 §4: only a normal_expired / heat_broken generator, never twice, fee paid once.
static func repair_reasons(cat, w: Dictionary, id: int, expect_status: String) -> Array:
	var g := _gen(cat, w, id)
	if g["r"] != null:
		return [g["r"]]
	var d: Dictionary = g["d"]
	if d["repair"] != null:
		return [_r("ALREADY_REPAIRING", id)]
	if d["status"] != expect_status:
		return [_r("STATUS_CHANGED", id)]
	if d["status"] == "ok":
		return [_r("NOT_BROKEN", id)]
	var out: Array = []
	var cost: int = repair_quote(cat, d)["fee_C"] * Dec.UC_PER_C
	var have := World.coins_uC(w)
	if have < cost:
		out.append(_r("COINS_SHORT", Dec.short_C(cost, have)))
	return out


## CAS repair(id, expect_status) (FT-02 §7): starts at the committed t, ends at t + 5 / t + 10.
## The fee is paid now and once; gen_on, heat and the layout (field_rev) are kept (FT-02 §3.1).
static func repair(cat, w: Dictionary, id: int, expect_status: String) -> Dictionary:
	var reasons := repair_reasons(cat, w, id, expect_status)
	if not reasons.is_empty():
		return _done(false, w, reasons)
	var c: Dictionary = w.duplicate(true)
	var d := World.device(c, id)
	var q := repair_quote(cat, d)
	d["repair"] = {"kind": q["kind"], "end_t": c["t"] + q["dur_s"], "paid_C": q["fee_C"]}
	c["coins_uC"] = Dec.fmt(World.coins_uC(c) - q["fee_C"] * Dec.UC_PER_C)
	return _done(true, c, [])


## Cancel a running repair: no refund, heat and life kept, back to the broken status it had, and the
## unit switched off so it is not repaired again on its own (FT-01 §4, FT-02 §3.1).
static func cancel_repair(cat, w: Dictionary, id: int) -> Dictionary:
	var g := _gen(cat, w, id)
	if g["r"] != null:
		return _done(false, w, [g["r"]])
	if g["d"]["repair"] == null:
		return _done(false, w, [_r("NOT_REPAIRING", id)])
	var c: Dictionary = w.duplicate(true)
	var d := World.device(c, id)
	d["repair"] = null
	d["gen_on"] = false
	return _done(true, c, [])


## Single-generator switch (FT-01 §1 "暂停发电"). Only gen_on changes, also during a repair; a
## switch to the value it already has is refused (a stale double click). Not a layout change.
static func set_gen_on(cat, w: Dictionary, id: int, on: bool) -> Dictionary:
	var g := _gen(cat, w, id)
	if g["r"] != null:
		return _done(false, w, [g["r"]])
	if g["d"]["gen_on"] == on:
		return _done(false, w, [_r("GEN_SAME", on)])
	var c: Dictionary = w.duplicate(true)
	World.device(c, id)["gen_on"] = on
	return _done(true, c, [])


## Ids of the coolers on `fid` with a real cell orthogonally next to the placement (kind, x, y, rot).
static func adjacent_coolers(cat, w: Dictionary, fid: String, kind: String, x: int, y: int, rot: int) -> Array:
	var cools: Array = []
	for d in w["devices"]:
		if d["field"] == fid and cat.kinds[d["kind"]]["role"] == "cooler":
			cools.append(d)
	var adj := Thermal.adjacency(cat, [{"kind": kind, "x": x, "y": y, "rot": rot}], cools)
	var out: Array = []
	for i in cools.size():
		if not adj[i].is_empty():
			out.append(cools[i]["id"])
	return out


## New round (FT-01 §1, FT-02 §10.6), one candidate for one commit: t kept; 2000 C; devices, levels,
## stock, paid field enables, expansions and maintenance switches cleared, only F01 enabled with its
## initial land; RP, research, achievements, tutorial and priority kept; first aid restored,
## bankrupt = 0, round_index + 1, catchup = null, anchor = max(now, old anchor). next_device_id is
## not reset (U-14). field_rev goes up, as for any layout change.
static func new_round(cat, w: Dictionary, now_ms: int) -> Dictionary:
	var c: Dictionary = w.duplicate(true)
	c["round_index"] += 1
	c["coins_uC"] = Dec.fmt(cat.initial_coins_C * Dec.UC_PER_C)
	c["devices"] = []
	c["first_aid_used"] = 0
	c["bankrupt"] = 0
	c["catchup"] = null
	c["wall_consumed_ms"] = maxi(now_ms, int(w["wall_consumed_ms"]))
	for f in c["fields"]:
		f["enabled"] = f["id"] == "F01"
		f["expansions_bought"] = []
		f["paused"] = false
		f["auto_maint"] = false
		f["field_rev"] += 1
	return _done(true, c, [])
