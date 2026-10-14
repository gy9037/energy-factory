extends RefCounted
## World state (FT-02 §3, schema 1). In memory a world is a plain Dictionary with the same keys
## as the saved payload, except devices, which is an Array of row Dictionaries sorted by id.
## Occupancy is never stored: it is derived from kind + rot + (x,y). All values are ints/strings.

const Dec = preload("res://src/formal/model/dec.gd")
const Catalog = preload("res://src/formal/content/catalog.gd")

const FORMAT := "energy-factory-formal-f1"
const SCHEMA := 1
const RULES := "formal-f1-rules-1"
const G6_D := 340340000
## Device column list for schema 1 (FT-02 §3.1), fixed order. Non-applicable columns are null.
const COLS := ["id", "kind", "field", "x", "y", "rot", "level", "paid_C",
	"gen_on", "heat_mH", "life_ms", "status", "expired_t", "repair",
	"carry_heat", "carry_life", "stock_mE"]
const HEAT_MAX_MH := 1000000
const G_STATUS := ["ok", "normal_expired", "heat_broken"]


static func new_world(cat, wall_ms: int) -> Dictionary:
	var fl: Array = []
	for fid in cat.field_order:
		fl.append({
			"id": fid, "enabled": fid == "F01", "expansions_bought": [], "paused": false,
			"priority": cat.initial_priority, "auto_maint": false, "field_rev": 0,
			"ach": {"a03_pending": false, "a04_streak": 0, "a05_streak": 0},
		})
	return {
		"format": FORMAT, "schema": SCHEMA, "rules": RULES,
		"content": Catalog.CONTENT_ID, "catalog_sha256": cat.catalog_sha256,
		"seq": 1, "t": 0, "round_index": 1,
		"wall_consumed_ms": wall_ms, "catchup": null, "last_report": null, "next_job": 1,
		"coins_uC": Dec.fmt(cat.initial_coins_C * Dec.UC_PER_C),
		"rp_uRP": Dec.fmt(cat.initial_research_RP * 1000000),
		"researched": ["T1-00"], "achievements": {}, "tutorial": {},
		"first_aid_used": 0, "bankrupt": 0,
		"next_device_id": 1, "fields": fl, "devices": [], "layout_txn_log": [],
	}


## New device row with FT-01 §1 initial values for its role.
static func new_device(cat, id: int, kind: String, field: String, x: int, y: int, rot: int) -> Dictionary:
	var k: Dictionary = cat.kinds[kind]
	var d := {}
	for c in COLS:
		d[c] = null
	d["id"] = id
	d["kind"] = kind
	d["field"] = field
	d["x"] = x
	d["y"] = y
	d["rot"] = rot
	d["level"] = 0
	d["paid_C"] = k["purchase_C"]
	if k["role"] == "generator":
		d["gen_on"] = true
		d["heat_mH"] = 0
		d["life_ms"] = k["life_running_s"] * 1000
		d["status"] = "ok"
		d["expired_t"] = null
		d["repair"] = null
		if kind == "G6":
			d["carry_heat"] = 0
			d["carry_life"] = 0
	elif k["role"] == "storage":
		d["stock_mE"] = 0
	return d


static func field_rec(w: Dictionary, fid: String) -> Dictionary:
	for f in w["fields"]:
		if f["id"] == fid:
			return f
	return {}


static func device(w: Dictionary, id: int) -> Dictionary:
	for d in w["devices"]:
		if d["id"] == id:
			return d
	return {}


static func coins_uC(w: Dictionary) -> int:
	return Dec.parse(w["coins_uC"])["v"]


## Absolute cells of a placement.
static func placed_cells(cat, kind: String, x: int, y: int, rot: int) -> Array:
	var out: Array = []
	for c in cat.cells(kind, rot):
		out.append(Vector2i(x + c.x, y + c.y))
	return out


## Occupancy grid for one field: PackedInt32Array of w*h device ids (0 = empty).
static func occupancy(cat, w: Dictionary, fid: String) -> PackedInt32Array:
	var f: Dictionary = cat.fields[fid]
	var g := PackedInt32Array()
	g.resize(f["w"] * f["h"])
	for d in w["devices"]:
		if d["field"] != fid:
			continue
		for c in placed_cells(cat, d["kind"], d["x"], d["y"], d["rot"]):
			if c.x >= 0 and c.y >= 0 and c.x < f["w"] and c.y < f["h"]:
				g[c.y * f["w"] + c.x] = d["id"]
	return g


static func occupant(cat, w: Dictionary, fid: String, x: int, y: int) -> int:
	var f: Dictionary = cat.fields[fid]
	if x < 0 or y < 0 or x >= f["w"] or y >= f["h"]:
		return 0
	return occupancy(cat, w, fid)[y * f["w"] + x]


## Land state of a cell: {state: out|terrain|unpurchased|buildable, eid}
static func land(cat, w: Dictionary, fid: String, x: int, y: int) -> Dictionary:
	var z: String = cat.zone(fid, x, y)
	if z == "":
		return {"state": "out", "eid": ""}
	if cat.is_terrain(z):
		return {"state": "terrain", "eid": ""}
	if z == "0":
		return {"state": "buildable", "eid": ""}
	var eid: String = cat.fields[fid]["zone_eid"].get(z, "")
	if eid == "":
		return {"state": "terrain", "eid": ""}
	if eid in field_rec(w, fid)["expansions_bought"]:
		return {"state": "buildable", "eid": eid}
	return {"state": "unpurchased", "eid": eid}


## Buildable cell count of a field in the current world.
static func land_cells(cat, w: Dictionary, fid: String) -> int:
	var f: Dictionary = cat.fields[fid]
	var n := 0
	for y in f["h"]:
		for x in f["w"]:
			if land(cat, w, fid, x, y)["state"] == "buildable":
				n += 1
	return n


## Full invariant check. Returns list of problem strings (empty = valid). Never repairs.
static func validate(cat, w: Dictionary) -> Array:
	var bad: Array = []
	if w.get("format") != FORMAT or w.get("schema") != SCHEMA or w.get("rules") != RULES:
		bad.append("identity")
	if w.get("content") != Catalog.CONTENT_ID or w.get("catalog_sha256") != cat.catalog_sha256:
		bad.append("content")
	for k in ["coins_uC", "rp_uRP"]:
		if not Dec.parse(w.get(k))["ok"]:
			bad.append("decimal " + k)
	if Dec.parse(w.get("rp_uRP"))["v"] < 0:
		bad.append("rp negative")
	for k in ["seq", "t", "round_index", "wall_consumed_ms", "next_job", "next_device_id", "first_aid_used", "bankrupt"]:
		if typeof(w.get(k)) != TYPE_INT or w[k] < 0:
			bad.append("int " + k)
	if bad.size() > 0:
		return bad
	if w["seq"] < 1 or w["round_index"] < 1 or w["next_job"] < 1 or w["next_device_id"] < 1:
		bad.append("lower bound")
	if w["first_aid_used"] > 1 or w["bankrupt"] > 1:
		bad.append("flag range")
	# FT-02 §10.1 invariants (FT-03 never creates a catch-up job).
	if w["bankrupt"] == 1 and w["catchup"] != null:
		bad.append("bankrupt with catchup")
	if w["catchup"] != null:
		var cu = w["catchup"]
		if typeof(cu) != TYPE_DICTIONARY:
			bad.append("catchup type")
		else:
			for k in ["start_t", "target_t", "start_anchor_ms", "trunc_ms"]:
				if typeof(cu.get(k)) != TYPE_INT:
					bad.append("catchup " + k)
			if bad.is_empty():
				if not (cu["start_t"] <= w["t"] and w["t"] <= cu["target_t"]):
					bad.append("catchup t range")
				if w["wall_consumed_ms"] != cu["start_anchor_ms"] + cu["trunc_ms"] + (w["t"] - cu["start_t"]) * 1000:
					bad.append("catchup anchor")
	var seen_r := {}
	for r in w["researched"]:
		if not cat.nodes.has(r) or seen_r.has(r):
			bad.append("researched " + str(r))
		seen_r[r] = true
	if not seen_r.has("T1-00"):
		bad.append("researched T1-00 missing")
	if w["fields"].size() != cat.field_order.size():
		bad.append("fields count")
		return bad
	for i in cat.field_order.size():
		var f: Dictionary = w["fields"][i]
		var fid: String = cat.field_order[i]
		if f.get("id") != fid:
			bad.append("field order")
			continue
		if typeof(f.get("field_rev")) != TYPE_INT or f["field_rev"] < 0:
			bad.append(fid + " field_rev")
		if not (f.get("priority") in ["sale", "research"]):
			bad.append(fid + " priority")
		var bought: Array = f.get("expansions_bought", [])
		for j in bought.size():
			var eid = bought[j]
			if not cat.expansions.has(eid) or cat.expansions[eid]["field"] != fid or bought.find(eid) != j:
				bad.append(fid + " expansion " + str(eid))
				continue
			for p in cat.expansions[eid]["prereqs"]:
				if bought.find(p) < 0 or bought.find(p) > j:
					bad.append(fid + " expansion order " + str(eid))
		if fid == "F01" and not f["enabled"]:
			bad.append("F01 disabled")
	var ids := {}
	var last_id := 0
	for d in w["devices"]:
		var e := _validate_device(cat, w, d)
		if e != "":
			bad.append("device %s: %s" % [str(d.get("id")), e])
			continue
		if d["id"] <= last_id:
			bad.append("device order/dup %d" % d["id"])
		last_id = d["id"]
		ids[d["id"]] = true
		if d["id"] >= w["next_device_id"]:
			bad.append("device id >= next_device_id %d" % d["id"])
	if not bad.is_empty():
		return bad
	# Occupancy: every cell buildable and purchased, no overlap.
	for fid in cat.field_order:
		var f: Dictionary = cat.fields[fid]
		var g := {}
		for d in w["devices"]:
			if d["field"] != fid:
				continue
			if not field_rec(w, fid)["enabled"]:
				bad.append("device %d on disabled field" % d["id"])
			for c in placed_cells(cat, d["kind"], d["x"], d["y"], d["rot"]):
				if land(cat, w, fid, c.x, c.y)["state"] != "buildable":
					bad.append("device %d cell %s not buildable" % [d["id"], str(c)])
				var key: int = c.y * f["w"] + c.x
				if g.has(key):
					bad.append("overlap %d/%d at %s" % [g[key], d["id"], str(c)])
				g[key] = d["id"]
	return bad


static func _validate_device(cat, w: Dictionary, d) -> String:
	if typeof(d) != TYPE_DICTIONARY or d.size() != COLS.size():
		return "shape"
	for c in COLS:
		if not d.has(c):
			return "column " + c
	for k in ["id", "x", "y", "rot", "level", "paid_C"]:
		if typeof(d[k]) != TYPE_INT:
			return "int " + k
	if d["id"] < 1 or d["rot"] < 0 or d["rot"] > 3 or d["level"] < 0 or d["level"] > 2 or d["paid_C"] < 0:
		return "range"
	if not cat.kinds.has(d["kind"]):
		return "kind"
	if not cat.fields.has(d["field"]):
		return "field"
	var role: String = cat.kinds[d["kind"]]["role"]
	if role == "generator":
		if typeof(d["gen_on"]) != TYPE_BOOL:
			return "gen_on"
		if typeof(d["heat_mH"]) != TYPE_INT or d["heat_mH"] < 0 or d["heat_mH"] > HEAT_MAX_MH:
			return "heat_mH"
		var lmax: int = cat.kinds[d["kind"]]["life_running_s"] * 1000
		if typeof(d["life_ms"]) != TYPE_INT or d["life_ms"] < 0 or d["life_ms"] > lmax:
			return "life_ms"
		if not (d["status"] in G_STATUS):
			return "status"
		if d["expired_t"] != null and (typeof(d["expired_t"]) != TYPE_INT or d["expired_t"] < 0):
			return "expired_t"
		if d["repair"] != null:
			var r = d["repair"]
			if typeof(r) != TYPE_DICTIONARY or r.size() != 3 or not (r.get("kind") in ["normal", "thermal"]) \
					or typeof(r.get("end_t")) != TYPE_INT or typeof(r.get("paid_C")) != TYPE_INT:
				return "repair"
		if d["kind"] == "G6":
			for k in ["carry_heat", "carry_life"]:
				if typeof(d[k]) != TYPE_INT or d[k] < 0 or d[k] >= G6_D:
					return k
		elif d["carry_heat"] != null or d["carry_life"] != null:
			return "carry on non-G6"
		if d["stock_mE"] != null:
			return "stock on generator"
	else:
		for k in ["gen_on", "heat_mH", "life_ms", "status", "expired_t", "repair", "carry_heat", "carry_life"]:
			if d[k] != null:
				return k + " on non-generator"
		if role == "storage":
			if typeof(d["stock_mE"]) != TYPE_INT or d["stock_mE"] < 0:
				return "stock_mE"
		elif d["stock_mE"] != null:
			return "stock on non-storage"
	return ""
