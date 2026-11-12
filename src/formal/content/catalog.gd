extends RefCounted
## Content catalog (FT-02 §2, K-02). Loads the five shipped FT-01 JSON files, checks every file
## hash and the catalog hash against values embedded here (fail-closed, names the bad file),
## and builds int-only tables: kinds with four precomputed rotations, fields, expansions, tech.
## Economy parameters (444-item integer compile) belong to FT-04 and are not built here.

const Shapes = preload("res://src/formal/model/shapes.gd")
const Dec = preload("res://src/formal/model/dec.gd")

## G1-FOOTPRINT-1X1 (content contract v1.0.1): G1 r0 1×3 -> 1×1 (shape v3 -> one), reference
## bootstrap C1 re-anchored orthogonally adjacent to the single-cell G1; no other building changed.
const CONTENT_ID := "formal-f1-content-1.0.1"
const DEFAULT_DIR := "res://content/formal-f1-content-1.0.1"
const FILE_SHA := {
	"buildings.json": "f75f734343924eaad094268556befeeeddd25a3c3f4ca44650ee26651665e265",
	"economy-time.json": "c5a0c4866e33e7796726ac4fa7172e858a678cfb09be759dccc875a11deec8fe",
	"fields.json": "7d24b70651d2a8a74ead3c2188af946e63965c73bad68eaf94193ca3cadfd0f2",
	"reference-cases.json": "d639b3b90eab9767696853c31cd73b4cf4f579b89fdc938b5497b32447facadb",
	"technology.json": "3dd826ac3af368d388094dab13e99f3543aff4402b12e9a86a080fb7a7bbcce1",
}
const CATALOG_SHA := "7245c4103f372e83cc11cd8e302e5779a760ea0842acaf3ccec8a9d836716580"
const TERRAIN := ["~", "^", "t"]
## Generator repair (FT-01 §4, FT-02 §2): fee = ceil(base × {1, 6/5, 3/2}[level]) whole C.
const MAINT_KEYS := ["normal_C_L0", "thermal_C_L0", "normal_duration_s", "thermal_duration_s"]
const MAINT_FACTORS := ["1", "1.20", "1.50"]

var catalog_sha256 := ""
var kind_order: Array = []      # 22 ids in JSON order
var kinds := {}                  # id -> {id,name,role,shape_name,purchase_C,unlock,cells[4],size[4]}
var field_order: Array = []      # F01..F06
var fields := {}                 # id -> {id,name,w,h,unlock,activation_C,rows,expansions[],zone_eid{}}
var expansions := {}             # eid -> {id,field,zone,cells,unit_C,cost_C,prereqs[],tech}
var nodes := {}                  # tech id -> {id,stage,name,prereqs[],cost_RP,unlock_buildings[],unlock_fields[],offline_cap_s}
var node_order: Array = []
var offline_cap_initial_s := 0   # catch-up cap without T3-02/T5-02 (FT-02 §10.1 cap_s)
var initial_coins_C := 0
var initial_research_RP := 0
var initial_priority := ""


## Returns {ok, error_file, error, catalog}.
static func load_dir(dir: String = DEFAULT_DIR) -> Dictionary:
	var names: Array = FILE_SHA.keys()
	names.sort()
	var lines := ""
	for n in names:
		var p := dir.path_join(n)
		if not FileAccess.file_exists(p):
			return _fail(n, "内容文件缺失")
		var sha := FileAccess.get_sha256(p)
		if sha != FILE_SHA[n]:
			return _fail(n, "内容文件哈希不符")
		lines += sha + "  " + n + "\n"
	var cat_sha := lines.sha256_text()
	if cat_sha != CATALOG_SHA:
		return _fail("(catalog)", "内容目录哈希不符")
	var c = load("res://src/formal/content/catalog.gd").new()
	c.catalog_sha256 = cat_sha
	var data := {}
	for n in names:
		var txt := FileAccess.get_file_as_string(dir.path_join(n))
		var parsed = JSON.parse_string(txt)
		if typeof(parsed) != TYPE_DICTIONARY:
			return _fail(n, "内容文件无法解析")
		if parsed.get("contract_version", "") != CONTENT_ID:
			return _fail(n, "内容版本不符")
		data[n] = parsed
	var err: String = c._build(data)
	if err != "":
		return _fail(err.get_slice("|", 0), err.get_slice("|", 1))
	return {"ok": true, "error_file": "", "error": "", "catalog": c}


static func _fail(file: String, msg: String) -> Dictionary:
	return {"ok": false, "error_file": file, "error": msg, "catalog": null}


func _i(v, ctx: String) -> int:
	var r := Dec.json_int(v)
	if not r["ok"]:
		push_error("catalog: non-integer " + ctx)
		_bad = ctx
	return r["v"]


var _bad := ""


func _build(data: Dictionary) -> String:
	for b in data["buildings.json"]["buildings"]:
		var r0: Array = []
		for xy in b["footprint_r0"]:
			r0.append(Vector2i(_i(xy[0], b["id"] + " cell"), _i(xy[1], b["id"] + " cell")))
		var four := Shapes.four(r0)
		var sizes: Array = []
		for s in four:
			sizes.append(Shapes.bbox(s))
		var m: Dictionary = b["maintenance"]
		var life = m.get("life_running_s")  # null for non-generators
		if life == null:
			life = 0
		kinds[b["id"]] = {
			"id": b["id"], "name": b["name"], "role": b["role"], "shape_name": b["shape_name"],
			"purchase_C": _i(b["purchase_C"], b["id"] + " purchase_C"), "unlock": b["unlock"],
			"cells": four, "size": sizes,
			"life_running_s": _i(life, b["id"] + " life"),
		}
		for k in MAINT_KEYS:
			kinds[b["id"]][k] = _i(m[k], b["id"] + " " + k)
		var u: Dictionary = b["upgrades"]
		kinds[b["id"]]["upgrade_C"] = [_i(u["0_to_1_C"], b["id"]+" upgrade1"), _i(u["1_to_2_C"], b["id"]+" upgrade2")]
		kinds[b["id"]]["upgrade_tech"] = [u["level1_requires"], u["level2_requires"]]
		if b["role"] == "generator" and (kinds[b["id"]]["normal_C_L0"] <= 0 or kinds[b["id"]]["thermal_C_L0"] <= 0 \
				or kinds[b["id"]]["normal_duration_s"] <= 0 or kinds[b["id"]]["thermal_duration_s"] <= 0):
			return "buildings.json|%s 维修费或时长不是正整数" % b["id"]
		kind_order.append(b["id"])
	if kind_order.size() != 22:
		return "buildings.json|建筑种类数不是 22"
	if data["buildings.json"]["level_factors"]["maintenance_cost"] != MAINT_FACTORS:
		return "buildings.json|维修费等级倍率不是 1/1.20/1.50"
	for f in data["fields.json"]["fields"]:
		var w := _i(f["width"], f["id"] + " width")
		var h := _i(f["height"], f["id"] + " height")
		var rows: Array = f["mask_rows"]
		if rows.size() != h:
			return "fields.json|%s mask 行数不符" % f["id"]
		for row in rows:
			if String(row).length() != w:
				return "fields.json|%s mask 列数不符" % f["id"]
		var fe := {"id": f["id"], "name": f["name"], "w": w, "h": h, "unlock": f["unlock"],
			"activation_C": _i(f["activation_C"], f["id"] + " activation"),
			"rows": rows, "expansions": [], "zone_eid": {}}
		var init_cells := 0
		for row in rows:
			init_cells += String(row).count("0")
		if init_cells != _i(f["initial_buildable_cells"], f["id"] + " initial"):
			return "fields.json|%s 初始格数不符" % f["id"]
		for e in f["expansions"]:
			var z: String = e["zone"]
			var n := 0
			for row in rows:
				n += String(row).count(z)
			var ex := {"id": e["id"], "field": f["id"], "zone": z,
				"cells": _i(e["new_buildable_cells"], e["id"] + " cells"),
				"unit_C": _i(e["unit_C"], e["id"] + " unit"), "cost_C": _i(e["cost_C"], e["id"] + " cost"),
				"prereqs": e["prerequisites"], "tech": e["technology_requires"]}
			if n != ex["cells"] or ex["cost_C"] != ex["cells"] * ex["unit_C"]:
				return "fields.json|%s 格数或费用不符" % e["id"]
			fe["expansions"].append(e["id"])
			fe["zone_eid"][z] = e["id"]
			expansions[e["id"]] = ex
		fields[f["id"]] = fe
		field_order.append(f["id"])
	for t in data["technology.json"]["nodes"]:
		nodes[t["id"]] = {"id": t["id"], "stage": _i(t["stage"], t["id"] + " stage"), "name": t["name"],
			"prereqs": t["prerequisites"], "cost_RP": _i(t["cost_RP"], t["id"] + " cost"),
			"unlock_buildings": t.get("unlock_buildings", []), "unlock_fields": t.get("unlock_fields", []),
			"effects": t.get("effects", {}).duplicate(true),
			"offline_cap_s": _i(t.get("effects", {}).get("offline_cap_s", 0), t["id"] + " offline_cap_s")}
		node_order.append(t["id"])
	var eco: Dictionary = data["economy-time.json"]
	offline_cap_initial_s = _i(eco["offline_cap_initial_s"], "offline_cap_initial_s")
	initial_coins_C = _i(eco["initial_coins_C"], "initial_coins_C")
	initial_research_RP = _i(eco["initial_research_RP"], "initial_research_RP")
	initial_priority = eco["initial_priority"]
	if _bad != "":
		return "(int)|内容数值不是整数：" + _bad
	return ""


func cells(kind: String, rot: int) -> Array:
	return kinds[kind]["cells"][rot]


func size(kind: String, rot: int) -> Vector2i:
	return kinds[kind]["size"][rot]


## Repair fee in whole C for a generator of `level` (0..2): ceil(base × 1 | 6/5 | 3/2).
func repair_fee_C(kind: String, level: int, thermal: bool) -> int:
	var base: int = kinds[kind]["thermal_C_L0" if thermal else "normal_C_L0"]
	match level:
		0:
			return base
		1:
			return (base * 6 + 4) / 5
		_:
			return (base * 3 + 1) / 2


func repair_duration_s(kind: String, thermal: bool) -> int:
	return kinds[kind]["thermal_duration_s" if thermal else "normal_duration_s"]


## Zone char at (x,y) or "" if outside the field.
func zone(field: String, x: int, y: int) -> String:
	var f: Dictionary = fields[field]
	if x < 0 or y < 0 or x >= f["w"] or y >= f["h"]:
		return ""
	return String(f["rows"][y])[x]


func is_terrain(z: String) -> bool:
	return z in TERRAIN
