extends SceneTree
const Catalog = preload("res://src/formal/content/catalog.gd")
const World = preload("res://src/formal/model/world.gd")
const Codec = preload("res://src/formal/save/codec.gd")
const Session = preload("res://src/formal/session/session.gd")
var ROOT := ""
const A0 := 1760000000000
var cat

func open_case(name: String, anchor: int, clock: Dictionary):
	var dir := ROOT.path_join("own-session-data").path_join(name)
	DirAccess.make_dir_recursive_absolute(dir)
	var w := World.new_world(cat,anchor)
	var f := FileAccess.open(dir.path_join("world-1.json"),FileAccess.WRITE)
	f.store_buffer(Codec.envelope_bytes(w))
	f.close()
	var s = Session.new()
	s.wall_clock = func(): return clock["wall"]
	s.mono_clock = func(): return clock["mono"]
	s.budget_us = 0
	s.start(PackedStringArray(["--verification-dir="+dir]))
	return s

func report_retry(name: String, fail: bool) -> Dictionary:
	var clock := {"wall":A0,"mono":1000000}
	var s = open_case(name,A0,clock)
	clock["wall"] += 100000
	clock["mono"] += 100000000
	s.resume_hint = true
	s.frame()
	var guard := 0
	while s.state == "recovering" and s.progress()["running"] < 99 and guard < 200:
		s.frame()
		guard += 1
	var before := {"state":s.state,"progress":s.progress(),"report_new":s.report_new}
	if fail:
		s.store.fault["readback"] = true
	s.frame()
	var stopped := {"state":s.state,"published_t":s.world["t"],"pending_t":s.pending.get("t"),"report_new":s.report_new}
	var retry := {}
	if fail:
		s.store.fault.clear()
		retry = s.retry()
	var after := {"state":s.state,"t":s.world["t"],"last_report":s.world.get("last_report"),"report_new":s.report_new,"catchup":s.world.get("catchup"),"world_problems":World.validate(cat,s.world)}
	s.shutdown()
	return {"before_last":before,"after_attempt":stopped,"retry":retry,"after":after}

func _initialize() -> void:
	var out := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			out = arg.substr(6)
		elif arg.begins_with("--scratch="):
			ROOT = arg.substr(10)
	cat = Catalog.load_dir()["catalog"]
	var result := {"normal_report":report_retry("normal",false),"retried_report":report_retry("retry",true)}
	var anchor := 9007199254740991-500
	var clock := {"wall":anchor,"mono":1000000}
	var s = open_case("anchor-bound",anchor,clock)
	var before := {"state":s.state,"t":s.world["t"],"anchor":str(s.world["wall_consumed_ms"]),"world_problems":World.validate(cat,s.world)}
	clock["wall"] += 1000
	clock["mono"] += 1000000
	s.frame()
	result["anchor_bound"] = {"before":before,"after":{"state":s.state,"t":s.world["t"],"anchor":str(s.world["wall_consumed_ms"]),"world_problems":World.validate(cat,s.world),"ckpt_t":s.ckpt_t}}
	s.shutdown()
	var f := FileAccess.open(out,FileAccess.WRITE)
	f.store_string(JSON.stringify(result," ",true)+"\n")
	f.close()
	print("FT04_INDEPENDENT_SESSION "+JSON.stringify(result))
	quit()
