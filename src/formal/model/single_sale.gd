extends RefCounted
## Pure single-target adapter. The existing Layout quote/key/funding/receipt remains authoritative.
const World = preload("res://src/formal/model/world.gd")
const Layout = preload("res://src/formal/model/layout.gd")
const Dec = preload("res://src/formal/model/dec.gd")
const Progress = preload("res://src/formal/model/progress.gd")


static func valid_id(id) -> bool:
	return typeof(id)==TYPE_INT and id>0 and id<=Dec.MAX_JSON_INT


static func items(w: Dictionary,fid: String,id: int) -> Array:
	var out: Array=[]
	for d in w["devices"]:
		if d["field"]==fid and d["id"]!=id: out.append({"kind":d["kind"],"x":d["x"],"y":d["y"],"rot":d["rot"]})
	return out


static func quote_shape(q: Dictionary,id: int) -> bool:
	if not q["ok"]: return false
	var sold: Array=[]
	for l in q["lines"]:
		if l["op"]=="sell": sold.append(l["id"])
		elif l["op"]!="keep": return false
	return sold==[id] and q["buy_C"]==0


static func receipt_shape(receipt: Dictionary,id: int) -> bool:
	var r: Dictionary=receipt["result"]
	return r["sold"]==[id] and r["moved"].is_empty() and r["bought"].is_empty()


static func candidate_shape(w: Dictionary,c: Dictionary,fid: String,id: int,q: Dictionary,receipt: Dictionary) -> bool:
	if not quote_shape(q,id) or not receipt_shape(receipt,id): return false
	var expected: Dictionary=w.duplicate(true)
	# FT-06: Layout.apply turns a legacy world's progress into v1 defaults (no count); a sale moves nothing.
	if Progress.is_legacy(expected): Progress.legacy_to_v1(expected)
	expected["devices"]=expected["devices"].filter(func(d): return d["id"]!=id)
	expected["coins_uC"]=Dec.fmt(q["funding"]["est_coins_uC"])
	World.field_rec(expected,fid)["field_rev"]+=1
	expected["layout_txn_log"].append(receipt.duplicate(true))
	while expected["layout_txn_log"].size()>Layout.LOG_MAX: expected["layout_txn_log"].pop_front()
	# Every other column, research/RP, next id, settings, other fields, and A03 must match exactly.
	return expected==c


static func summary(cat,w: Dictionary,d: Dictionary,q: Dictionary) -> Dictionary:
	var cells: Array=[]
	for p in cat.kinds[d["kind"]]["cells"][d["rot"]]: cells.append({"x":d["x"]+p.x,"y":d["y"]+p.y})
	cells.sort_custom(func(a,b): return a["y"]<b["y"] or (a["y"]==b["y"] and a["x"]<b["x"]))
	var g: bool=cat.kinds[d["kind"]]["role"]=="generator"
	var rep = d["repair"]
	return {"field":d["field"],"device_id":d["id"],"kind":d["kind"],"display_name":cat.kinds[d["kind"]]["name"],"level":d["level"],
		"anchor":{"x":d["x"],"y":d["y"]},"rot":d["rot"],"cells":cells,"status":d["status"],"gen_on":d["gen_on"],
		"repair_kind":"none" if rep==null else rep["kind"],"repair_paid_C":(0 if rep==null else rep["paid_C"]) if g else null,
		"life_ms":d["life_ms"],"heat_mH":str(d["heat_mH"]) if d["heat_mH"]!=null else null,
		"stock_snapshot_mE":str(d["stock_mE"]) if d["stock_mE"]!=null else null,"refund_C":q["refund_C"],
		"risks":q["risks"].duplicate(true),"quote_key":q["quote_key"],"snapshot_t":w["t"]}
