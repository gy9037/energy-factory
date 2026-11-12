extends RefCounted
## S2-a+ / S2-b: private six-tick baseline and one tail tick per strict candidate class.
## Proof: docs/FT05-S2-proof-draft.md, accepted 2026-10-19. Never publishes a projected world.
## An unsafe guard returns fallback; caller runs the ORIGINAL whole-world P(X), including its errors.
const Tick = preload("res://src/formal/model/tick.gd")
const World = preload("res://src/formal/model/world.gd")
const Dec = preload("res://src/formal/model/dec.gd")
const Thermal = preload("res://src/formal/model/thermal.gd")
const Commands = preload("res://src/formal/model/commands.gd")

var cat
var eco
var world: Dictionary
var use_classes: bool
var baseline_ticks := 0
var tail_ticks := 0
var classes := 0
var class_hits := 0
var candidates := 0
var _fields: Array = []
var _entries := {}
var _memo := {}
var _built := false
var _safe := true
var _fi := 0
var _k := 0
var _id := 0

func _init(c, e, w: Dictionary, memo_enabled := true) -> void:
	cat = c
	eco = e
	world = w
	use_classes = memo_enabled

func begin_candidate(id: int) -> void:
	_id = id
	candidates += 1

## One local Tick.step at most per call; {} means continue on the next job slice.
func advance() -> Dictionary:
	if not _built: _prepare()
	if not _safe: return {"fallback":true}
	if _fi < _fields.size():
		var e: Dictionary = _entries[_fields[_fi]]
		if _k == 5: e["s5"] = e["w"].duplicate(true)
		var r := Tick.step(cat,eco,e["w"])
		baseline_ticks += 1
		if not r["ok"]:
			e["error_tick"] = _k
			_fi += 1
			_k = 0
		else:
			e["income"].append(r["income_uC"])
			e["rp"].append(r["rp_uRP"])
			_k += 1
			if _k == 6:
				_fi += 1
				_k = 0
		return {}
	var d := World.device(world,_id)
	var fid: String = d["field"]
	for f in _fields:
		var err: int = _entries[f]["error_tick"]
		if err >= 0 and (err < 5 or f != fid): return {"fallback":true}
	if not _entries.has(fid) or _entries[fid]["s5"].is_empty(): return {"fallback":true}
	# Baseline MUST exist before class_key, including the very first representative.
	var key := class_key(d)
	if use_classes and not key.is_empty() and _memo.has(key):
		class_hits += 1
		var reused: Dictionary = _memo[key].duplicate(true)
		reused["id"] = _id
		return reused
	classes += 1
	var v: Dictionary = _entries[fid]["s5"].duplicate(true)
	var target := World.device(v,_id)
	var fee: int = Commands.repair_quote(cat,d)["fee_C"]
	target["repair"] = {"kind":"normal","end_t":world["t"]+5,"paid_C":fee}
	var r := Tick.step(cat,eco,v)
	tail_ticks += 1
	if not r["ok"]: return {"fallback":true}
	var income := 0
	var rp := 0
	for f in _fields:
		var e: Dictionary = _entries[f]
		for k in 6:
			var inc: int = r["income_uC"] if f == fid and k == 5 else e["income"][k]
			var gain: int = r["rp_uRP"] if f == fid and k == 5 else e["rp"][k]
			if not can_add(income,inc) or not can_add(rp,gain): return {"fallback":true}
			income += inc
			rp += gain
	var have := World.coins_uC(world)
	var cp := have-fee*Dec.UC_PER_C if have > fee*Dec.UC_PER_C else 0
	var r0: int = Dec.parse(world["rp_uRP"])["v"]
	if not can_add(cp,income) or not can_add(r0,rp): return {"fallback":true}
	var sales: Array = _entries[fid]["income"].slice(0,5)
	sales.append(r["income_uC"])
	var answer := {"ok":true,"eligible":r["income_uC"] > 0 and target["heat_mH"] <= 100000,
		"id":_id,"fee_C":fee,"sale_uC_per_tick":sales,"heat_mH":target["heat_mH"],"status":target["status"]}
	# Only successful fast results are memoized. Every fallback member calls its own P(X).
	if use_classes and not key.is_empty(): _memo[key] = answer.duplicate(true)
	return answer

static func can_add(x: int, y: int) -> bool:
	return x >= 0 and y >= 0 and x <= Dec.INT64_MAX-y

func _prepare() -> void:
	_built = true
	var rp := Dec.parse(world["rp_uRP"])
	_safe = rp["ok"] and rp["v"] >= 0 and Dec.parse(world["coins_uC"])["ok"] and world["t"] <= Dec.MAX_JSON_INT-6
	for kind in cat.kind_order:
		if cat.kinds[kind]["role"] == "generator" and cat.repair_duration_s(kind,false) < 5: _safe = false
	if not _safe: return
	for fr in world["fields"]:
		if not fr["enabled"]: continue
		var fid: String = fr["id"]
		_fields.append(fid)
		var local := {"t":world["t"],"coins_uC":"0","rp_uRP":"0","researched":world["researched"].duplicate(),
			"fields":[fr.duplicate(true)],"devices":[]}
		for d in world["devices"]:
			if d["field"] == fid: local["devices"].append(d.duplicate(true))
		_entries[fid] = {"w":local,"s5":{},"income":[],"rp":[],"error_tick":-1,"contact_ready":false,"contact":{},"rows":{}}

## Same assess, same field/kind/level and complete S5 GEN_COLS except expired_t.
## G6 and ANY actual cooler contact are deliberately excluded (integer apportion ties use IDs).
func class_key(d: Dictionary) -> String:
	if eco.dispatch[d["kind"]] == "residual_after_storage": return ""
	var fid: String = d["field"]
	if not _entries.has(fid) or _entries[fid]["s5"].is_empty(): return ""
	var e: Dictionary = _entries[fid]
	if not e["contact_ready"]:
		var gens: Array = []
		var cools: Array = []
		for row in e["s5"]["devices"]:
			e["rows"][row["id"]] = row
			if eco.role[row["kind"]] == "generator": gens.append(row)
			elif eco.role[row["kind"]] == "cooler": cools.append(row)
		for adj in Thermal.adjacency(cat,gens,cools):
			for gi in adj: e["contact"][gens[gi]["id"]] = true
		e["contact_ready"] = true
	if e["contact"].has(d["id"]): return ""
	var values: Array = [fid,d["kind"],d["level"]]
	var row: Dictionary = e["rows"][d["id"]]
	for col in Tick.GEN_COLS:
		if col != "expired_t": values.append(row[col])
	return JSON.stringify(values)
