extends RefCounted
## World state (FT-02 §3, schema 1). In memory a world is a plain Dictionary with the same keys
## as the saved payload, except devices, which is an Array of row Dictionaries sorted by id.
## Occupancy is never stored: it is derived from kind + rot + (x,y). All values are ints/strings.

const Dec = preload("res://src/formal/model/dec.gd")
const Catalog = preload("res://src/formal/content/catalog.gd")
const Progress = preload("res://src/formal/model/progress.gd")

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
## Schema 1 key sets of the catch-up job and its report (FT-02 §10.1 item 2, §10.7). rep_* are the
## committed-batch sums: ticks, coins, RP, finished repairs, first aid uses, heat breakdowns.
## Money sums are canonical decimal strings like coins_uC, bounded by -MONEY_ABS <= v <= MONEY_ABS.
const CATCHUP_KEYS := ["credit_ms", "job", "rep_coins_uC", "rep_first_aid", "rep_heat_broken",
	"rep_repairs", "rep_rp_uRP", "rep_ticks", "start_anchor_ms", "start_t", "target_t", "trunc_ms", "wall0_ms"]
const REPORT_KEYS := ["bankrupt", "coins_uC", "credit_ms", "dropped_ticks", "first_aid", "heat_broken",
	"job", "repairs", "rp_uRP", "ticks", "trunc_ms"]
const MONEY_KEYS := ["rep_coins_uC", "rep_rp_uRP", "coins_uC", "rp_uRP"]
const MONEY_ABS := 4611686018427387904  # 2^62
## FT-07 §7.2 (FT02-FT07-TXN-0.2) layout_txn_log entry: version, key sets and window (FIFO 32).
const TXN_V := "layout-txn-1"
const TXN_LOG_MAX := 32
const TXN_KEYS := ["field", "nonce", "quote_key", "result", "t", "v"]
const TXN_RESULT_KEYS := ["bought", "moved", "net_C", "ok", "sold"]


## The two-argument form preserves the original activated-field model fixtures.
## Session.start supplies false for every genuinely new player save.
static func new_world(cat, wall_ms: int, first_field_enabled: bool = true) -> Dictionary:
	var parts: Dictionary = Progress.default_world_parts(cat, 1)
	var fl: Array = []
	for fid in cat.field_order:
		fl.append({
			"id": fid, "enabled": first_field_enabled and fid == "F01", "expansions_bought": [], "paused": false,
			"priority": cat.initial_priority, "auto_maint": false, "field_rev": 0,
			"ach": parts["ach"].duplicate(true),
		})
	return {
		"format": FORMAT, "schema": SCHEMA, "rules": RULES,
		"content": Catalog.CONTENT_ID, "catalog_sha256": cat.catalog_sha256,
		"seq": 1, "t": 0, "round_index": 1,
		"wall_consumed_ms": wall_ms, "catchup": null, "last_report": null, "next_job": 1,
		"coins_uC": Dec.fmt(cat.initial_coins_C * Dec.UC_PER_C),
		"rp_uRP": Dec.fmt(cat.initial_research_RP * 1000000),
		"researched": ["T1-00"], "achievements": parts["achievements"], "tutorial": parts["tutorial"],
		"first_aid_used": 0, "bankrupt": 0,
		"next_device_id": 1, "fields": fl, "devices": [], "layout_txn_log": [],
		"onboarding": default_onboarding(), "claimed_rewards": [],
	}


static func default_onboarding() -> Dictionary:
	return {
		"v": 1,
		"started": false,
		"done": false,
		"skipped": false,
		"legacy": false,
		"resume_id": "",
	}


static func is_legacy_world(w: Dictionary) -> bool:
	if w.is_empty():
		return false
	if w.has("onboarding") and typeof(w["onboarding"]) == TYPE_DICTIONARY:
		return bool(w["onboarding"].get("legacy", false))
	# No "onboarding" field => baseline/pre-redesign save. Any player progress marks it legacy.
	var f01 := field_rec(w, "F01")
	if f01.get("enabled", false):
		return true
	if w.get("devices", []).size() > 0:
		return true
	if w.get("researched", []).size() > 1:
		return true
	if not w.get("tutorial", {}).get("completed", []).is_empty():
		return true
	if int(w.get("seq", 1)) > 1:
		return true
	return false


static func claimed_rewards_map(w: Dictionary) -> Dictionary:
	var out := {}
	for tid in w.get("claimed_rewards", []):
		out[String(tid)] = true
	return out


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


## Occupancy grid for one field: w*h device ids (0 = empty). 64-bit, so every id up to the
## declared bound Dec.MAX_JSON_INT is stored exactly.
static func occupancy(cat, w: Dictionary, fid: String) -> PackedInt64Array:
	var f: Dictionary = cat.fields[fid]
	var g := PackedInt64Array()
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
		if not _int_in(w.get(k), 0, Dec.MAX_JSON_INT):
			bad.append("int " + k)
	if bad.size() > 0:
		return bad
	if w["seq"] < 1 or w["round_index"] < 1 or w["next_job"] < 1 or w["next_device_id"] < 1:
		bad.append("lower bound")
	if w["first_aid_used"] > 1 or w["bankrupt"] > 1:
		bad.append("flag range")
	if typeof(w.get("researched")) != TYPE_ARRAY:
		bad.append("researched type")
		return bad
	bad.append_array(catchup_problems(cat, w))
	bad.append_array(txn_log_problems(cat, w))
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
	if not field_rec(w, "F01").get("enabled", false):
		# Time, save generations and tutorial preferences can advance before the free unlock.
		if w["round_index"] != 1 or w["next_device_id"] != 1 or not w["devices"].is_empty() or w["researched"] != ["T1-00"]:
			bad.append("progress before F01 activation")
		for field in w["fields"]:
			if field["enabled"] or field["field_rev"] != 0 or not field["expansions_bought"].is_empty():
				bad.append("field progress before F01 activation")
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
	if w.has("onboarding"):
		var ob = w["onboarding"]
		if typeof(ob) != TYPE_DICTIONARY or int(ob.get("v", 0)) != 1:
			bad.append("onboarding shape")
		else:
			for bk in ["started", "done", "skipped", "legacy"]:
				if typeof(ob.get(bk)) != TYPE_BOOL:
					bad.append("onboarding " + bk)
			if typeof(ob.get("resume_id", "")) != TYPE_STRING:
				bad.append("onboarding resume_id")
	if w.has("claimed_rewards"):
		var cr = w["claimed_rewards"]
		if typeof(cr) != TYPE_ARRAY:
			bad.append("claimed_rewards type")
		else:
			var seen_cr := {}
			for tid in cr:
				if typeof(tid) != TYPE_STRING or String(tid).is_empty() or seen_cr.has(tid):
					bad.append("claimed_rewards item")
					break
				seen_cr[tid] = true
	# FT-06 progress sub-protocols (v1 or the narrow legacy shapes), after every other rule.
	bad.append_array(Progress.validate(cat, w))
	return bad


static func _int_in(v, lo: int, hi: int) -> bool:
	return typeof(v) == TYPE_INT and v >= lo and v <= hi  # bool and float are other types


static func _sorted_keys(d: Dictionary) -> Array:
	var k: Array = d.keys()
	k.sort()
	return k


## Catch-up cap in seconds, derived from researched[] (FT-02 §10.1 cap_s): the largest of the
## content's initial cap and the offline_cap_s of every researched node.
static func cap_s(cat, researched: Array) -> int:
	var c: int = cat.offline_cap_initial_s
	for r in researched:
		if cat.nodes.has(r):
			c = maxi(c, cat.nodes[r]["offline_cap_s"])
	return c


## FT-02 v1.0.2 §10.1 load invariants for catchup / last_report (IR-03), same list as
## problems() in docs/ft02/ft02_r2_anchor_model.py. FT-03 never creates a job, but every loaded
## generation is checked: a hash-valid generation that breaks any rule is invalid.
## Expects the top-level ints already checked. Returns every violated rule.
static func catchup_problems(cat, w: Dictionary) -> Array:
	var p: Array = []
	var j = w.get("catchup")
	var lr = w.get("last_report")
	if j != null and (typeof(j) != TYPE_DICTIONARY or _sorted_keys(j) != CATCHUP_KEYS):
		p.append("catchup keys")
	if lr != null and (typeof(lr) != TYPE_DICTIONARY or _sorted_keys(lr) != REPORT_KEYS):
		p.append("last_report keys")
	if not p.is_empty():
		return p
	for rec in [["catchup", j], ["last_report", lr]]:
		if rec[1] == null:
			continue
		for k in rec[1]:
			var v = rec[1][k]
			if k in MONEY_KEYS:
				# both bounds compared directly: absi(-2^63) wraps to -2^63 and would pass
				var m := Dec.parse(v)
				if not m["ok"] or m["v"] < -MONEY_ABS or m["v"] > MONEY_ABS:
					p.append("%s range %s" % [rec[0], k])
			elif not _int_in(v, 1 if k == "job" else 0, 1 if k == "bankrupt" else Dec.MAX_JSON_INT):
				p.append("%s range %s" % [rec[0], k])
	if not p.is_empty():
		return p
	var t: int = w["t"]
	if j != null:
		var cap: int = cap_s(cat, w["researched"]) * 1000
		if w["bankrupt"] == 1:
			p.append("bankrupt with catchup")
		if j["job"] != w["next_job"] - 1:
			p.append("catchup job != next_job - 1")
		if j["credit_ms"] < 1000 or j["credit_ms"] > cap:
			p.append("catchup credit_ms not in [1000, cap_ms]")
		if j["trunc_ms"] > 0 and j["credit_ms"] != cap:
			p.append("catchup trunc_ms > 0 but credit_ms != cap_ms")
		if j["wall0_ms"] - j["start_anchor_ms"] != j["credit_ms"] + j["trunc_ms"]:
			p.append("catchup wall0_ms - start_anchor_ms != credit_ms + trunc_ms")
		if j["target_t"] - j["start_t"] != j["credit_ms"] / 1000:
			p.append("catchup target_t - start_t != credit_ms // 1000")
		if not (j["start_t"] <= t and t <= j["target_t"]):
			p.append("catchup t not in [start_t, target_t]")
		if j["rep_ticks"] != t - j["start_t"]:
			p.append("catchup rep_ticks != t - start_t")
		if w["wall_consumed_ms"] != j["start_anchor_ms"] + j["trunc_ms"] + (t - j["start_t"]) * 1000:
			p.append("catchup anchor identity")
	if lr != null:
		if lr["job"] >= w["next_job"]:
			p.append("last_report job >= next_job")
		if j != null and lr["job"] >= j["job"]:
			p.append("last_report job >= running job")
		if lr["credit_ms"] < 1000:
			p.append("last_report credit_ms < 1000")
		if lr["ticks"] + lr["dropped_ticks"] != lr["credit_ms"] / 1000:
			p.append("last_report ticks + dropped_ticks != credit_ms // 1000")
		if lr["dropped_ticks"] > 0 and lr["bankrupt"] != 1:
			p.append("last_report dropped_ticks without bankrupt")
	return p


## FT-07 §7.2 load / commit rules for layout_txn_log (IR-05): an Array of at most TXN_LOG_MAX entries
## {v: "layout-txn-1", nonce, field, quote_key, t, result: {ok: true, net_C, sold, moved, bought}}, each
## exactly these keys. nonce is 32 and quote_key 64 lowercase hex, the nonce unique in the log; field is
## a known field id; t an int with 0 <= t <= w.t; net_C a canonical signed decimal string in int64 C;
## sold / moved / bought Arrays of ints in [1, 2^53-1], no id twice in one entry (within or across
## the three). Ids need not be current devices nor unique across entries; the old [] is valid. An
## unknown v or any other shape is a problem: the log is never dropped, trimmed or reset here.
## Expects w.t already checked. Returns every violated rule.
static func txn_log_problems(cat, w: Dictionary) -> Array:
	var txl = w.get("layout_txn_log")
	if typeof(txl) != TYPE_ARRAY:
		return ["txn_log type"]
	var p: Array = []
	if txl.size() > TXN_LOG_MAX:
		p.append("txn_log size %d > %d" % [txl.size(), TXN_LOG_MAX])
	var seen := {}
	for i in txl.size():
		var e = txl[i]
		var at := "txn_log[%d]" % i
		if typeof(e) != TYPE_DICTIONARY or _sorted_keys(e) != TXN_KEYS:
			p.append(at + " keys")
			continue
		if typeof(e["v"]) != TYPE_STRING or e["v"] != TXN_V:
			p.append(at + " v")
			continue
		if not is_hex(e["nonce"], 32):
			p.append(at + " nonce")
		elif seen.has(e["nonce"]):
			p.append(at + " nonce repeated")
		else:
			seen[e["nonce"]] = true
		if not is_hex(e["quote_key"], 64):
			p.append(at + " quote_key")
		if typeof(e["field"]) != TYPE_STRING or not cat.fields.has(e["field"]):
			p.append(at + " field")
		if not _int_in(e["t"], 0, w["t"]):
			p.append(at + " t")
		var r = e["result"]
		if typeof(r) != TYPE_DICTIONARY or _sorted_keys(r) != TXN_RESULT_KEYS:
			p.append(at + " result keys")
			continue
		if typeof(r["ok"]) != TYPE_BOOL or not r["ok"]:
			p.append(at + " result ok")
		if not Dec.parse(r["net_C"])["ok"]:
			p.append(at + " net_C")
		var ids := {}
		for k in ["sold", "moved", "bought"]:
			if typeof(r[k]) != TYPE_ARRAY:
				p.append("%s %s type" % [at, k])
				continue
			for id in r[k]:
				if not _int_in(id, 1, Dec.MAX_JSON_INT):
					p.append("%s %s id" % [at, k])
				elif ids.has(id):
					p.append("%s %s id %d repeated" % [at, k, id])
				else:
					ids[id] = true
	return p


## v is a String of exactly n lowercase hex digits.
static func is_hex(v, n: int) -> bool:
	if typeof(v) != TYPE_STRING or v.length() != n:
		return false
	for ch in v:
		if not (ch in "0123456789abcdef"):
			return false
	return true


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
