extends SceneTree
## Cost samples only, fixed 3dc7983 implementation, legal explicit test worlds, no fake table.
const Catalog = preload("res://src/formal/content/catalog.gd")
const Econ = preload("res://src/formal/model/econ.gd")
const World = preload("res://src/formal/model/world.gd")
const Step = preload("res://src/formal/model/operating_step.gd")
const Codec = preload("res://src/formal/save/codec.gd")
var cat
var eco
var out := ""
var scenario := ""
var rows: Array = []
var record := {}

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
		if a.begins_with("--scenario="): scenario = a.substr(11)
	call_deferred("run")

func save() -> void:
	var f := FileAccess.open(out,FileAccess.WRITE)
	f.store_string(JSON.stringify(record,"  "))
	f.close()

func add(w: Dictionary, used: Dictionary, fid: String, kind: String, level := 0, broken := false) -> int:
	var f: Dictionary = cat.fields[fid]
	for y in f["h"]:
		for x in f["w"]:
			var cells := World.placed_cells(cat,kind,x,y,0)
			var fits := true
			for c in cells:
				if used.has(c) or World.land(cat,w,fid,c.x,c.y)["state"] != "buildable":
					fits = false
					break
			if not fits: continue
			for c in cells: used[c] = true
			var id: int = w["next_device_id"]
			w["next_device_id"] += 1
			var d := World.new_device(cat,id,kind,fid,x,y,0)
			d["level"] = level
			if broken:
				d["status"] = "normal_expired"
				d["life_ms"] = 0
				d["expired_t"] = 0
				d["heat_mH"] = 100000 if kind == "G1" and scenario == "densefull" else 0
			w["devices"].append(d)
			return id
	return 0

func build() -> Dictionary:
	var w := World.new_world(cat,1792100000000)
	w["researched"] = cat.node_order.duplicate()
	w["coins_uC"] = "0"
	w["t"] = 1080 # midnight; next positive sunlight 361st future tick
	var count := 1 if scenario == "small" else 6
	for fi in count:
		var fid: String = cat.field_order[fi]
		var fr := World.field_rec(w,fid)
		fr["enabled"] = true
		fr["expansions_bought"] = cat.fields[fid]["expansions"].duplicate()
		fr["priority"] = "research" if scenario == "densefull" else "sale"
		var used := {}
		for kind in ["N1","N2","N3","N4","U1"]: add(w,used,fid,kind,2)
		if scenario == "densefull":
			for i in 8: add(w,used,fid,"R1",2)
			if fi == 0:
				add(w,used,fid,"G6",0,true)
				add(w,used,fid,"G2")
			while add(w,used,fid,"G1",0,true) != 0: pass
		else:
			add(w,used,fid,"G1",0,true)
			add(w,used,fid,"G2")
		if scenario != "small":
			while add(w,used,fid,"U1",2) != 0: pass
	return w

func sample(w: Dictionary, engine, label_: String) -> bool:
	var before: String = Codec.payload_text(w)
	var ct: int = engine.candidate_ticks
	var ft: int = engine.forecast_ticks
	var hits: int = engine.cache_hits
	record["in_progress"] = label_
	record["samples"] = rows
	save() # preserve fixture/stage if the external per-process watchdog stops a slow dense call.
	var begin := Time.get_ticks_usec()
	var answer: Dictionary = engine.assess(cat,eco,w,0)
	var took := Time.get_ticks_usec()-begin
	var after: String = Codec.payload_text(w)
	var row := {"label":label_,"elapsed_us":took,"candidate_ticks":engine.candidate_ticks-ct,
		"actual_q":(engine.candidate_ticks-ct)/6,"forecast_ticks":engine.forecast_ticks-ft,
		"cache_hits":engine.cache_hits-hits,"cache_entries":engine.forecast_cache.size(),
		"world_unchanged":before == after,"answer":answer}
	rows.append(row)
	record["samples"] = rows
	record["in_progress"] = ""
	save()
	print("COST ",scenario," ",row)
	return answer["ok"] and before == after

func run() -> void:
	cat = Catalog.load_dir()["catalog"]
	eco = Econ.load_dir()["eco"]
	var fixture_start := Time.get_ticks_usec()
	var w := build()
	var bad := World.validate(cat,w)
	var fields: Array = []
	var candidates := 0
	for fr in w["fields"]:
		if not fr["enabled"]: continue
		var counts := {}
		var occupied := 0
		for d in w["devices"]:
			if d["field"] != fr["id"]: continue
			counts[d["kind"]] = counts.get(d["kind"],0)+1
			occupied += World.placed_cells(cat,d["kind"],d["x"],d["y"],d["rot"]).size()
			if d["status"] == "normal_expired": candidates += 1
		fields.append({"id":fr["id"],"kinds":counts,"occupied_cells":occupied,"owned_cells":World.land_cells(cat,w,fr["id"])})
	record = {"scenario":scenario,"fixture":"explicit all-tech, paid-land data fixture; not natural progression",
		"validation_errors":bad,"fixture_build_and_validation_us":Time.get_ticks_usec()-fixture_start,"world_hash":Codec.payload_text(w).sha256_text(),"devices":w["devices"].size(),
		"enabled_fields":fields.size(),"candidates":candidates,"fields":fields,"samples":rows,
		"measurement_scope":"assess only; no outer real tick/store/UI pump timing","full_v2_plan_executed":false}
	save()
	if not bad.is_empty():
		print("FAIL invalid dense fixture ",bad)
		quit(1)
		return
	var engine = Step.new()
	if not sample(w,engine,"cold"):
		quit(1)
		return
	if scenario != "densefull":
		if not sample(w,engine,"repeat") or not sample(w,Step.new(),"fresh-cold"):
			quit(1)
			return
	else:
		record["repetitions_limited"] = "One bounded cold sample only; full v2 cold/hot/restart repetition plan not executed"
	record["complete"] = true
	save()
	quit(0)
