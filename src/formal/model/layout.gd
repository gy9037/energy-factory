extends RefCounted
## FT-07 layout transactions, pure model (kickoff checklist v0.2 @ b697872, adopted baseline).
## Static functions only: they read the catalog and the given rows/values, never a Session, the UI
## or disk, and never change their inputs.
## §4.1 refund_C: what selling one device row returns, in whole coins.
## §4.2 sum_C / funding: C-level totals and the final balance of one net transaction, computed
## on the floor quotient and remainder of the coins so that no avoidable intermediate overflows.
## §5.1 normalize_intent / match_rows / quote: the canonical target layout of one field, its
## deterministic match to the field's rows, the final set placed once on the freed field, every
## blocking issue, and the §5.2 risks.
## §7.1 / §8 intent_hash / key_doc / quote_key: the fixed identity of an intent and of a quote
## (FT01-FT07-BEH-0.2, "layout-quote-2"), canonical JSON hashed with SHA-256.
## §6.1 rows 6–9 / §7.2 apply: one pure transaction for a fixed intent, checked against the confirmed
## quote_key and the world it is given; nonce lookup, receipts and state gates belong to the Session (S3).

const World = preload("res://src/formal/model/world.gd")
const Dec = preload("res://src/formal/model/dec.gd")
const Thermal = preload("res://src/formal/model/thermal.gd")
const Econ = preload("res://src/formal/model/econ.gd")
const Progress = preload("res://src/formal/model/progress.gd")

const U := Dec.UC_PER_C
## INT64_MAX = Q_MAX * U + R_MAX.
const Q_MAX := 9223372036854
const R_MAX := 775807
const ITEM_KEYS := ["kind", "x", "y", "rot"]
const QK_V := "layout-quote-2"
const INTENT_V := "layout-intent-1"
const TXN_V := World.TXN_V
## §7.2: the world keeps the last 32 layout transactions (FIFO); World.validate checks the log strictly.
const LOG_MAX := World.TXN_LOG_MAX
## §5.2 CHAIN_BREAK classes in chain order: the four network stages (Econ.STAGES), then customers.
const CHAIN := ["step_up", "transmission", "step_down", "distribution", "customer"]


static func _r(code: String, arg = null) -> Dictionary:
	return {"code": code, "arg": arg}


## §4.1 refund for selling row d, in C: {ok, C, err}. paid_C is the build price actually paid
## (upgrade and repair fees are not in it). Non-generators return floor(paid_C / 10); a broken
## generator (normal_expired / heat_broken, also while under repair) returns 0; a healthy one
## (status ok, on or paused) returns floor(paid_C * life_ms / (10 * lmax_ms)), computed as
## (p div D) * life + ((p mod D) * life) div D with D = 10 * lmax_ms so that p * life is never formed.
## Every term stays in int64: p <= 2^53 - 1, life <= lmax <= 2^53, (p mod D) * life < D * lmax.
## ok=false (C = 0) when the row is outside the loaded-save ranges; it is never clamped.
static func refund_C(cat, d: Dictionary) -> Dictionary:
	var kind = d.get("kind")
	if typeof(kind) != TYPE_STRING or not cat.kinds.has(kind):
		return {"ok": false, "C": 0, "err": "kind"}
	var p = d.get("paid_C")
	if typeof(p) != TYPE_INT or p < 0 or p > Dec.MAX_JSON_INT:
		return {"ok": false, "C": 0, "err": "paid_C"}
	var k: Dictionary = cat.kinds[kind]
	if k["role"] != "generator":
		return {"ok": true, "C": p / 10, "err": ""}
	var st = d.get("status")
	if typeof(st) != TYPE_STRING or not (st in World.G_STATUS):
		return {"ok": false, "C": 0, "err": "status"}
	if st != "ok":
		return {"ok": true, "C": 0, "err": ""}
	var lmax: int = k["life_running_s"] * 1000
	var life = d.get("life_ms")
	if lmax <= 0 or typeof(life) != TYPE_INT or life < 0 or life > lmax:
		return {"ok": false, "C": 0, "err": "life_ms"}
	var dd: int = 10 * lmax
	return {"ok": true, "C": (p / dd) * life + ((p % dd) * life) / dd, "err": ""}


## Checked sum of non-negative C amounts: {ok, v}. ok=false on a negative or non-int item or when
## the sum would pass INT64_MAX (it is never wrapped).
static func sum_C(values: Array) -> Dictionary:
	var s := 0
	for v in values:
		if typeof(v) != TYPE_INT or v < 0 or s > Dec.INT64_MAX - v:
			return {"ok": false, "v": 0}
		s += v
	return {"ok": true, "v": s}


## §4.2 funding of one transaction with net_C = B - R (positive = spend, negative = income) against
## the current balance coins_uC. Returns {ok, reason, short_C, est_coins_uC}:
## - ok: reason null, est_coins_uC = coins_uC - net_C * 10^6 (exact int64);
## - COINS_SHORT: the final balance would be negative (no overdraft), short_C whole coins missing;
## - AMOUNT_RANGE: the final balance is above INT64_MAX.
## est_coins_uC is null unless ok. Works on c = q * U + r (q floor, 0 <= r < U): only the final
## value decides, never coins + refund * 10^6 or net_C * 10^6. Exact for every int64 pair.
static func funding(coins_uC: int, net_C: int) -> Dictionary:
	var q := Dec.coins_floor_C(coins_uC)
	var r := posmod(coins_uC, U)
	# q is in [-9223372036855, Q_MAX]. The two guards only matter beyond the current content bounds
	# (B <= 936 * 6800 C, R <= 936 * 900719925474099 C): q - net_C above INT64_MAX means a final
	# balance above INT64_MAX; q - net_C <= INT64_MIN means a shortfall that does not fit int64.
	if net_C < 0 and q > Dec.INT64_MAX + net_C:
		return _funded(false, _r("AMOUNT_RANGE"), 0, null)
	if net_C > 0 and q < -Dec.INT64_MAX + net_C:
		return _funded(false, _r("AMOUNT_RANGE"), 0, null)
	var qa: int = q - net_C
	if qa < 0:
		return _funded(false, _r("COINS_SHORT", -qa), -qa, null)
	if qa > Q_MAX or (qa == Q_MAX and r > R_MAX):
		return _funded(false, _r("AMOUNT_RANGE"), 0, null)
	# qa == Q_MAX gives Q_MAX * U + r = INT64_MAX - (R_MAX - r), the §4.2 form.
	return _funded(true, null, 0, qa * U + r)


static func _funded(ok: bool, reason, short: int, est) -> Dictionary:
	return {"ok": ok, "reason": reason, "short_C": short, "est_coins_uC": est}


## §5.1 item 1. Returns {ok, field, items, reasons}. items: new {kind,x,y,rot} dicts (never the
## caller's), sorted kind→y→x→rot; it is the intent only when ok. Every reason is listed:
## - UNKNOWN_FIELD (alone); BAD_ITEM null when items is not an Array;
## - BAD_ITEM i: input item i is not exactly the four keys with a String kind and int x / y / rot;
## - then, per sorted item: UNKNOWN_KIND kind, BAD_ROTATION rot, OUT_OF_FIELD item (a cell outside
##   the field), TERRAIN item (a cell on terrain);
## - last, OCCUPIED {a, b} for every pair of targets that share a field cell (an exact duplicate
##   too), a before b in the sorted order: the §5.1 item 5 category, with the two targets as arg
##   (a build's OCCUPIED carries the occupying device id instead).
## Unbought land and missing research are not checked here: a plan may use them; quote() reports
## them as issues. An anchor outside the field is refused before any cell is formed, so a huge
## int never wraps into a 32-bit Vector2i.
static func normalize_intent(cat, field, items) -> Dictionary:
	if typeof(field) != TYPE_STRING or not cat.fields.has(field):
		return {"ok": false, "field": field, "items": [], "reasons": [_r("UNKNOWN_FIELD", field)]}
	if typeof(items) != TYPE_ARRAY:
		return {"ok": false, "field": field, "items": [], "reasons": [_r("BAD_ITEM")]}
	var reasons: Array = []
	var good: Array = []
	for i in items.size():
		var it = items[i]
		if not _item_shape_ok(it):
			reasons.append(_r("BAD_ITEM", i))
			continue
		good.append({"kind": it["kind"], "x": it["x"], "y": it["y"], "rot": it["rot"]})
	good.sort_custom(func(a, b): return _item_less(a, b))
	var fw: int = cat.fields[field]["w"]
	var fh: int = cat.fields[field]["h"]
	var at := {}  # field cell -> sorted indices of the targets on it
	var pairs: Array = []
	for j in good.size():
		var it: Dictionary = good[j]
		if not cat.kinds.has(it["kind"]):
			reasons.append(_r("UNKNOWN_KIND", it["kind"]))
			continue
		if it["rot"] < 0 or it["rot"] > 3:
			reasons.append(_r("BAD_ROTATION", it["rot"]))
			continue
		var sz: Vector2i = cat.size(it["kind"], it["rot"])
		if it["x"] >= fw or it["y"] >= fh or it["x"] <= -sz.x or it["y"] <= -sz.y:
			reasons.append(_r("OUT_OF_FIELD", it.duplicate()))
			continue
		var out_of := false
		var terrain := false
		var hit := {}
		for c in World.placed_cells(cat, it["kind"], it["x"], it["y"], it["rot"]):
			var z: String = cat.zone(field, c.x, c.y)
			if z == "":
				out_of = true
				continue
			if cat.is_terrain(z) or (z != "0" and cat.fields[field]["zone_eid"].get(z, "") == ""):
				terrain = true
			for i in at.get(c, []):
				hit[i] = true
			if not at.has(c):
				at[c] = []
			at[c].append(j)
		if out_of:
			reasons.append(_r("OUT_OF_FIELD", it.duplicate()))
		if terrain:
			reasons.append(_r("TERRAIN", it.duplicate()))
		var prev: Array = hit.keys()
		prev.sort()
		for i in prev:
			pairs.append(_r("OCCUPIED", {"a": good[i].duplicate(), "b": it.duplicate()}))
	reasons.append_array(pairs)
	return {"ok": reasons.is_empty(), "field": field, "items": good, "reasons": reasons}


static func _item_shape_ok(it) -> bool:
	if typeof(it) != TYPE_DICTIONARY or it.size() != ITEM_KEYS.size():
		return false
	for k in ITEM_KEYS:
		if not it.has(k):
			return false
	return typeof(it["kind"]) == TYPE_STRING and typeof(it["x"]) == TYPE_INT \
		and typeof(it["y"]) == TYPE_INT and typeof(it["rot"]) == TYPE_INT


static func _item_less(a: Dictionary, b: Dictionary) -> bool:
	if a["kind"] != b["kind"]:
		return a["kind"] < b["kind"]
	if a["y"] != b["y"]:
		return a["y"] < b["y"]
	if a["x"] != b["x"]:
		return a["x"] < b["x"]
	return a["rot"] < b["rot"]


static func _place_key(d: Dictionary) -> String:
	return "%s|%d|%d|%d" % [d["kind"], d["x"], d["y"], d["rot"]]


## §5.1 item 2. rows: the field's device rows; items: canonical targets (normalize_intent).
## Returns {target, sold}: target[i] is the index in rows of the device that ends on items[i], or -1
## for a new L0 device; sold lists the indices of the other rows, ascending id.
## First every row with the same kind + anchor + rot as a target keeps it; then, per kind, the
## remaining rows by level descending, id ascending take the remaining targets in y / x / rot order.
## Each row is used once. The result does not depend on the order of rows or items.
static func match_rows(rows: Array, items: Array) -> Dictionary:
	var target: Array = []
	target.resize(items.size())
	target.fill(-1)
	var used := {}
	var exact := {}
	for ri in rows.size():
		exact[_place_key(rows[ri])] = ri
	for ti in items.size():
		var k := _place_key(items[ti])
		if exact.has(k):
			target[ti] = exact[k]
			used[exact[k]] = true
	var free_rows := {}
	var free_items := {}
	for ri in rows.size():
		if not used.has(ri):
			if not free_rows.has(rows[ri]["kind"]):
				free_rows[rows[ri]["kind"]] = []
			free_rows[rows[ri]["kind"]].append(ri)
	for ti in items.size():
		if target[ti] < 0:
			if not free_items.has(items[ti]["kind"]):
				free_items[items[ti]["kind"]] = []
			free_items[items[ti]["kind"]].append(ti)
	for kind in free_items:
		var rs: Array = free_rows.get(kind, [])
		rs.sort_custom(func(a, b): return _row_first(rows[a], rows[b]))
		var ts: Array = free_items[kind]
		ts.sort_custom(func(a, b): return _yxr_less(items[a], items[b]))
		for n in mini(rs.size(), ts.size()):
			target[ts[n]] = rs[n]
			used[rs[n]] = true
	var sold: Array = []
	for ri in rows.size():
		if not used.has(ri):
			sold.append(ri)
	sold.sort_custom(func(a, b): return rows[a]["id"] < rows[b]["id"])
	return {"target": target, "sold": sold}


static func _row_first(a: Dictionary, b: Dictionary) -> bool:
	if a["level"] != b["level"]:
		return a["level"] > b["level"]
	return a["id"] < b["id"]


static func _yxr_less(a: Dictionary, b: Dictionary) -> bool:
	if a["y"] != b["y"]:
		return a["y"] < b["y"]
	if a["x"] != b["x"]:
		return a["x"] < b["x"]
	return a["rot"] < b["rot"]


## §5.1 / §5.2 quote of one field. intent: {field, items}; it is normalised again here, so the result
## never depends on the caller's order. eco gives the network stage / customer class (the catalog has
## no stage). Inputs are never changed. Returns
## {ok, reasons, field, items, lines, buy_C, refund_C, net_C, funding, issues, risks, intent_hash, quote_key}:
## - ok=false: the intent is refused (normalize_intent reasons; INVARIANT / AMOUNT_RANGE if a row or a
##   sum is outside the loaded-save ranges). lines / issues / risks are empty, funding / intent_hash /
##   quote_key are null.
## - lines: per sorted target a keep / move (matched row) or buy line, then the sell lines by id.
##   Each is {op, id, kind, level, condition_class, repair_class, from, target, refund_C, purchase_C};
##   from / target are {x,y,rot} or null; a buy has id null, level 0 and the catalog price.
## - buy_C / refund_C / net_C: checked C sums, net = B - R; funding = funding(coins, net_C).
## - issues: what stops apply for the final set placed once on the field freed of its own rows, in
##   this order: FIELD_DISABLED, UNPURCHASED (by eid), TECH_MISSING (bought kinds, by node),
##   ID_EXHAUSTED (the new ids would pass the JSON bound). COINS_SHORT / AMOUNT_RANGE are only in
##   funding. Other fields are not read.
## - risks: see _risks().
## - intent_hash / quote_key: see intent_hash() / key_doc(); set for every ok quote, issues or not.
static func quote(cat, eco, w: Dictionary, intent) -> Dictionary:
	var fid = null
	var its = null
	if typeof(intent) == TYPE_DICTIONARY:
		fid = intent.get("field")
		its = intent.get("items")
	var n := normalize_intent(cat, fid, its)
	if not n["ok"]:
		return _rejected(fid, n["reasons"])
	var items: Array = n["items"]
	var rows: Array = []
	for d in w["devices"]:
		if d["field"] == fid:
			rows.append(d)
	var m := match_rows(rows, items)
	var lines: Array = []
	var buys: Array = []
	var refunds: Array = []
	var bought: Array = []
	for ti in items.size():
		var it: Dictionary = items[ti]
		var ri: int = m["target"][ti]
		if ri < 0:
			var price: int = cat.kinds[it["kind"]]["purchase_C"]
			buys.append(price)
			bought.append(it)
			lines.append(_line(cat, "buy", null, it, 0, price))
		else:
			var d: Dictionary = rows[ri]
			var op := "move"
			if d["x"] == it["x"] and d["y"] == it["y"] and d["rot"] == it["rot"]:
				op = "keep"
			lines.append(_line(cat, op, d, it, 0, 0))
	for ri in m["sold"]:
		var d: Dictionary = rows[ri]
		var rf := refund_C(cat, d)
		if not rf["ok"]:
			return _rejected(fid, [_r("INVARIANT", "refund #%d %s" % [d["id"], rf["err"]])])
		refunds.append(rf["C"])
		lines.append(_line(cat, "sell", d, null, rf["C"], 0))
	var b := sum_C(buys)
	var r := sum_C(refunds)
	if not b["ok"] or not r["ok"]:
		return _rejected(fid, [_r("AMOUNT_RANGE")])
	var net: int = b["v"] - r["v"]
	var q := {"ok": true, "reasons": [], "field": fid, "items": items, "lines": lines,
		"buy_C": b["v"], "refund_C": r["v"], "net_C": net, "funding": funding(World.coins_uC(w), net),
		"issues": _issues(cat, w, fid, items, bought), "risks": _risks(cat, eco, rows, items, m)}
	q["intent_hash"] = intent_hash(fid, items)
	q["quote_key"] = canonical(key_doc(cat, w, q)).sha256_text()
	return q


static func _rejected(fid, reasons: Array) -> Dictionary:
	return {"ok": false, "reasons": reasons, "field": fid, "items": [], "lines": [], "buy_C": 0,
		"refund_C": 0, "net_C": 0, "funding": null, "issues": [], "risks": [], "intent_hash": null, "quote_key": null}


## Canonical JSON text: dictionary keys sorted at every level, no whitespace. Only used on values made
## of Strings, ints, bools, null, Arrays and String-keyed Dictionaries (C amounts already canonical decimal
## strings), so no float formatting is involved and ints are written exactly.
static func canonical(v) -> String:
	return JSON.stringify(v, "", true)


## §8 identity of an economic intent: SHA-256 (64 lowercase hex) of the canonical JSON
## {v: "layout-intent-1", field, items} of the normalised items. Item order and blueprint names do not
## count; the world is not read.
static func intent_hash(field: String, items: Array) -> String:
	return canonical({"v": INTENT_V, "field": field, "items": items}).sha256_text()


## §7.1 quote_key document ("layout-quote-2") of the ok quote q of world w; quote_key is the SHA-256 of
## its canonical JSON. C amounts are canonical decimal strings, ids / coordinates / levels / lmax_ms ints.
## Arrays keep the quote's fixed orders: intent items, matched and bought by canonical target, sold by id,
## issues in their fixed order, risks by code then ids. It holds the rules / content of w, the catalog
## hash, the intent, every matched row (id, kind, level, condition and repair class, from, target), every
## sold row with its refund_basis, every bought target with its catalog price, the issues and the risks.
## Not in it: coins, heat, life, the actual stock amount, seq / t / field_rev, the funding result.
static func key_doc(cat, w: Dictionary, q: Dictionary) -> Dictionary:
	var by_id := {}
	for d in w["devices"]:
		if d["field"] == q["field"]:
			by_id[d["id"]] = d
	var matched: Array = []
	var sold: Array = []
	var bought: Array = []
	for l in q["lines"]:
		match l["op"]:
			"keep", "move":
				matched.append({"id": l["id"], "kind": l["kind"], "level": l["level"],
					"condition_class": l["condition_class"], "repair_class": l["repair_class"],
					"from": l["from"].duplicate(), "target": l["target"].duplicate()})
			"sell":
				sold.append({"id": l["id"], "kind": l["kind"], "level": l["level"],
					"condition_class": l["condition_class"], "repair_class": l["repair_class"],
					"refund_basis": _refund_basis(cat, by_id[l["id"]], l)})
			"buy":
				bought.append({"kind": l["kind"], "x": l["target"]["x"], "y": l["target"]["y"],
					"rot": l["target"]["rot"], "purchase_C": Dec.fmt(l["purchase_C"])})
	return {"qk_v": QK_V, "rules": w["rules"], "content": w["content"], "catalog_sha256": cat.catalog_sha256,
		"field": q["field"], "intent": {"items": q["items"].duplicate(true)}, "matched": matched,
		"sold": sold, "bought": bought, "issues": q["issues"].duplicate(true), "risks": q["risks"].duplicate(true)}


## §7.1 refund_basis of a sold row. A healthy generator (status ok, on or paused) keeps its paid price
## and lifetime bound only: its refund is settled on the actual life at apply, so normal wear never
## changes the key. Any other row (non-generator, broken generator) keeps its paid price, condition
## class and its fixed refund.
static func _refund_basis(cat, d: Dictionary, l: Dictionary) -> Dictionary:
	if l["condition_class"] == "ok":
		return {"policy": "healthy_g_actual_life", "paid_C": Dec.fmt(d["paid_C"]),
			"lmax_ms": cat.kinds[d["kind"]]["life_running_s"] * 1000, "status": "ok"}
	return {"policy": "fixed", "paid_C": Dec.fmt(d["paid_C"]), "condition_class": l["condition_class"],
		"refund_C": Dec.fmt(l["refund_C"])}


## §6.1 rows 6–9 / §7.2: one layout transaction of the fixed intent on world w, as a pure function. The
## Session passes the intent copy it issued with nonce (rows 0–5, receipts and state gates are its job);
## the quote is computed again here on w. Returns {ok, world, reasons, quote, receipt}:
## - BAD_NONCE / BAD_QUOTE_KEY: nonce is not 32 lowercase hex / confirmed_qk not 64 (quote null);
##   NONCE_CONFLICT nonce: already in w's log (the Session answers its replays before calling apply);
## - the intent's own refusal: the reasons of the not-ok quote;
## - NEEDS_RECONFIRM: the new quote_key differs from confirmed_qk; quote is the new preview;
## - else every blocking reason, in this order: the issues, the funding reason (COINS_SHORT short_C /
##   AMOUNT_RANGE, on the actual refunds now), REV_EXHAUSTED (field_rev already 2^53-1);
## - INVARIANT: the candidate fails World.validate.
## On any refusal world is w itself, unchanged (no id / rev / coins / log change) and receipt is null.
## On success world is a new candidate: sold rows removed; matched rows keep every column except the new
## x / y / rot; bought rows are World.new_device L0 rows with ids next_device_id, +1, ... in target order;
## next_device_id past them; coins = funding.est_coins_uC; field_rev + 1 once; ach.a03_pending (and v1 a03_t = w.t)
## set by Progress when a matched row's anchor or rot changed (never cleared here); the receipt (§7.2 entry, t = w.t, net_C a
## canonical decimal string, ids ascending) appended to layout_txn_log, which keeps the last LOG_MAX.
## w and intent are never changed; the receipt shares no container with the world.
static func apply(cat, eco, w: Dictionary, intent, nonce, confirmed_qk) -> Dictionary:
	var bad: Array = []
	if not _hex(nonce, 32):
		bad.append(_r("BAD_NONCE"))
	if not _hex(confirmed_qk, 64):
		bad.append(_r("BAD_QUOTE_KEY"))
	if not bad.is_empty():
		return _applied(false, w, bad, null, null)
	for e in w["layout_txn_log"]:
		if e["nonce"] == nonce:
			return _applied(false, w, [_r("NONCE_CONFLICT", nonce)], null, null)
	var q := quote(cat, eco, w, intent)
	if not q["ok"]:
		return _applied(false, w, q["reasons"].duplicate(true), q, null)
	if q["quote_key"] != confirmed_qk:
		return _applied(false, w, [_r("NEEDS_RECONFIRM")], q, null)
	var fid: String = q["field"]
	var reasons: Array = q["issues"].duplicate(true)
	if not q["funding"]["ok"]:
		reasons.append(q["funding"]["reason"].duplicate())
	if World.field_rec(w, fid)["field_rev"] >= Dec.MAX_JSON_INT:
		reasons.append(_r("REV_EXHAUSTED", fid))
	if not reasons.is_empty():
		return _applied(false, w, reasons, q, null)
	var c: Dictionary = w.duplicate(true)
	var sold: Array = []
	var moved: Array = []
	var place := {}
	var new_rows: Array = []
	var bought: Array = []
	var next_id: int = c["next_device_id"]
	for l in q["lines"]:
		match l["op"]:
			"sell":
				sold.append(l["id"])
			"move":
				moved.append(l["id"])
				place[l["id"]] = l["target"]
			"buy":
				var t: Dictionary = l["target"]
				new_rows.append(World.new_device(cat, next_id, l["kind"], fid, t["x"], t["y"], t["rot"]))
				bought.append(next_id)
				next_id += 1
	var devs: Array = []
	for d in c["devices"]:
		if d["field"] == fid and d["id"] in sold:
			continue
		if d["field"] == fid and place.has(d["id"]):
			var t: Dictionary = place[d["id"]]
			d["x"] = t["x"]
			d["y"] = t["y"]
			d["rot"] = t["rot"]
		devs.append(d)
	# New ids are above every existing id (World.validate: id < next_device_id), so devs stays sorted.
	devs.append_array(new_rows)
	c["devices"] = devs
	c["next_device_id"] = next_id
	c["coins_uC"] = Dec.fmt(q["funding"]["est_coins_uC"])
	var fr := World.field_rec(c, fid)
	fr["field_rev"] += 1
	sold.sort()
	moved.sort()
	var entry := {"v": TXN_V, "nonce": nonce, "field": fid, "quote_key": q["quote_key"], "t": w["t"],
		"result": {"ok": true, "net_C": Dec.fmt(q["net_C"]), "sold": sold, "moved": moved, "bought": bought}}
	var txl: Array = c["layout_txn_log"]
	txl.append(entry.duplicate(true))
	while txl.size() > LOG_MAX:
		txl.pop_front()
	# FT-06 (decision 2026-10-21 Q1): the one progress update of this candidate, before its only validate.
	var p := Progress.advance_candidate(cat, w, c, {"kind": "layout_apply", "field": fid, "moved": moved, "t": w["t"],
		"nonce": nonce, "quote_key": q["quote_key"]})
	if not p["ok"]:
		return _applied(false, w, [_r("INVARIANT", p["reasons"][0]["code"])], q, null)
	var v := World.validate(cat, c)
	if not v.is_empty():
		return _applied(false, w, [_r("INVARIANT", "; ".join(PackedStringArray(v)))], q, null)
	return _applied(true, c, [], q, entry)


static func _applied(ok: bool, w: Dictionary, reasons: Array, q, receipt) -> Dictionary:
	return {"ok": ok, "world": w, "reasons": reasons, "quote": q, "receipt": receipt}


static func _hex(v, n: int) -> bool:
	return World.is_hex(v, n)


## One quote line. d: the device row or null (buy); it: the target or null (sell).
## condition_class: a generator's status, "non_g" otherwise; repair_class: none | normal | thermal.
static func _line(cat, op: String, d, it, refund: int, purchase: int) -> Dictionary:
	var kind: String = it["kind"] if d == null else d["kind"]
	var gen: bool = cat.kinds[kind]["role"] == "generator"
	var line := {"op": op, "id": null, "kind": kind, "level": 0, "condition_class": "non_g",
		"repair_class": "none", "from": null, "target": null, "refund_C": refund, "purchase_C": purchase}
	if gen:
		line["condition_class"] = "ok"
	if d != null:
		line["id"] = d["id"]
		line["level"] = d["level"]
		line["from"] = {"x": d["x"], "y": d["y"], "rot": d["rot"]}
		if gen:
			line["condition_class"] = d["status"]
			if d["repair"] != null:
				line["repair_class"] = d["repair"]["kind"]
	if it != null:
		line["target"] = {"x": it["x"], "y": it["y"], "rot": it["rot"]}
	return line


## §5.1 items 4–5: the field's own cells are freed first, then the final set is placed once. The only
## occupants of a field are its own rows (World.occupancy is per field) and they are all freed, while
## normalize_intent already refused targets that share a cell, so a swap or any reshuffle inside the
## field is legal and nothing else on the grid can block it: only unbought land, the field switch,
## research for bought kinds and the id range can.
static func _issues(cat, w: Dictionary, fid: String, items: Array, bought: Array) -> Array:
	var out: Array = []
	if not World.field_rec(w, fid).get("enabled", false):
		out.append(_r("FIELD_DISABLED", fid))
	var eids := {}
	for it in items:
		for c in World.placed_cells(cat, it["kind"], it["x"], it["y"], it["rot"]):
			var l := World.land(cat, w, fid, c.x, c.y)
			if l["state"] == "unpurchased":
				eids[l["eid"]] = true
	for e in _sorted(eids.keys()):
		out.append(_r("UNPURCHASED", e))
	var nodes := {}
	for it in bought:
		var node: String = cat.kinds[it["kind"]]["unlock"]
		if not (node in w["researched"]):
			nodes[node] = true
	for nd in _sorted(nodes.keys()):
		out.append(_r("TECH_MISSING", nd))
	# New ids are next_device_id .. next_device_id + n - 1, and next_device_id stays <= MAX_JSON_INT,
	# as for Commands.build (n = 1 is refused when next_device_id >= MAX_JSON_INT).
	if bought.size() > 0 and bought.size() > Dec.MAX_JSON_INT - int(w["next_device_id"]):
		out.append(_r("ID_EXHAUSTED"))
	return out


static func _sorted(a: Array) -> Array:
	var s := a.duplicate()
	s.sort()
	return s


## §5.2 CHAIN_BREAK class of a kind: its network stage, "customer", or "".
static func _chain_class(cat, eco, kind: String) -> String:
	match cat.kinds[kind]["role"]:
		"network":
			return Econ.STAGES[eco.stage[kind]]
		"customer":
			return "customer"
	return ""


## §5.2 risks of one field, from its rows before and the final set after (no day is simulated; other
## fields are not read). Sorted by code, then ids. Objects:
## - STOCK_LOSS {ids:[id], stock: zero|nonzero}: every sold storage row; the amount is not kept.
## - UPGRADE_LOSS {ids:[id], level}: every sold row with level > 0.
## - REPAIR_LOSS {ids:[id], repair_class}: every sold generator under repair (the fee is not refunded).
## - CHAIN_BREAK {ids, before, after}: one, when a CHAIN class present before is absent after; ids are
##   the sold rows of the lost classes, before / after the classes present, in CHAIN order.
## - RESEARCH_STOP {ids, before, after}: one, when the field had research rows and the final set has
##   none; ids = before = those rows, after = []. Kept apart from CHAIN_BREAK.
## - COOLING_CHANGE {ids:[g], before, after, after_new}: a matched generator whose set of coolers with
##   a real cell orthogonally next to a real cell of it changes (Thermal.adjacency): before / after
##   are matched cooler ids, after_new the bought coolers touching it.
static func _risks(cat, eco, rows: Array, items: Array, m: Dictionary) -> Array:
	var out: Array = []
	for ri in m["sold"]:
		var d: Dictionary = rows[ri]
		var role: String = cat.kinds[d["kind"]]["role"]
		if role == "storage":
			var st := "zero"
			if d["stock_mE"] > 0:
				st = "nonzero"
			out.append({"code": "STOCK_LOSS", "ids": [d["id"]], "stock": st})
		if d["level"] > 0:
			out.append({"code": "UPGRADE_LOSS", "ids": [d["id"]], "level": d["level"]})
		if role == "generator" and d["repair"] != null:
			out.append({"code": "REPAIR_LOSS", "ids": [d["id"]], "repair_class": d["repair"]["kind"]})
	var cb := {}
	var ca := {}
	var r_before: Array = []
	var r_after := false
	for d in rows:
		var c := _chain_class(cat, eco, d["kind"])
		if c != "":
			cb[c] = true
		if cat.kinds[d["kind"]]["role"] == "research":
			r_before.append(d["id"])
	for it in items:
		var c := _chain_class(cat, eco, it["kind"])
		if c != "":
			ca[c] = true
		if cat.kinds[it["kind"]]["role"] == "research":
			r_after = true
	var lost: Array = []
	for c in CHAIN:
		if cb.has(c) and not ca.has(c):
			lost.append(c)
	if not lost.is_empty():
		var ids: Array = []
		for ri in m["sold"]:
			if _chain_class(cat, eco, rows[ri]["kind"]) in lost:
				ids.append(rows[ri]["id"])
		ids.sort()
		out.append({"code": "CHAIN_BREAK", "ids": ids, "before": _in_chain(cb), "after": _in_chain(ca)})
	if not r_before.is_empty() and not r_after:
		r_before.sort()
		out.append({"code": "RESEARCH_STOP", "ids": r_before, "before": r_before.duplicate(), "after": []})
	out.append_array(_cooling(cat, rows, items, m["target"]))
	out.sort_custom(func(a, b): return _risk_less(a, b))
	return out


static func _in_chain(present: Dictionary) -> Array:
	var out: Array = []
	for c in CHAIN:
		if present.has(c):
			out.append(c)
	return out


static func _cooling(cat, rows: Array, items: Array, target: Array) -> Array:
	var gb: Array = []
	var cb: Array = []
	for d in rows:
		match cat.kinds[d["kind"]]["role"]:
			"generator":
				gb.append(d)
			"cooler":
				cb.append(d)
	var before := {}
	for g in gb:
		before[g["id"]] = []
	var adj := Thermal.adjacency(cat, gb, cb)
	for ci in cb.size():
		for gi in adj[ci]:
			before[gb[gi]["id"]].append(cb[ci]["id"])
	var ga: Array = []
	var ca: Array = []
	for ti in items.size():
		var it: Dictionary = items[ti]
		var p := {"kind": it["kind"], "x": it["x"], "y": it["y"], "rot": it["rot"], "id": null}
		if target[ti] >= 0:
			p["id"] = rows[target[ti]]["id"]
		match cat.kinds[it["kind"]]["role"]:
			"generator":
				if p["id"] != null:
					ga.append(p)
			"cooler":
				ca.append(p)
	var after := {}
	var after_new := {}
	for g in ga:
		after[g["id"]] = []
		after_new[g["id"]] = []
	adj = Thermal.adjacency(cat, ga, ca)
	for ci in ca.size():
		for gi in adj[ci]:
			if ca[ci]["id"] == null:
				after_new[ga[gi]["id"]].append({"kind": ca[ci]["kind"], "x": ca[ci]["x"], "y": ca[ci]["y"], "rot": ca[ci]["rot"]})
			else:
				after[ga[gi]["id"]].append(ca[ci]["id"])
	var out: Array = []
	for g in ga:
		var b: Array = _sorted(before[g["id"]])
		var a: Array = _sorted(after[g["id"]])
		if b != a or not after_new[g["id"]].is_empty():
			out.append({"code": "COOLING_CHANGE", "ids": [g["id"]], "before": b, "after": a, "after_new": after_new[g["id"]]})
	return out


static func _risk_less(a: Dictionary, b: Dictionary) -> bool:
	if a["code"] != b["code"]:
		return a["code"] < b["code"]
	var x: Array = a["ids"]
	var y: Array = b["ids"]
	for i in mini(x.size(), y.size()):
		if x[i] != y[i]:
			return x[i] < y[i]
	return x.size() < y.size()
