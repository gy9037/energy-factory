extends SceneTree
## Targeted separate-process, real wall-clock recovery. The seed is explicitly a legal paid
## repair fixture; no fake clock, acceleration, natural-progression or native-input claim.
const Main = preload("res://src/formal/formal_main.gd")
const Catalog = preload("res://src/formal/content/catalog.gd")
const World = preload("res://src/formal/model/world.gd")
const Commands = preload("res://src/formal/model/commands.gd")
const Store = preload("res://src/formal/save/world_store.gd")
const Codec = preload("res://src/formal/save/codec.gd")
const Feedback = preload("res://src/formal/ui/operating_feedback.gd")
var mode := ""
var dir := ""
var out := ""
var screens := ""
var checks: Array = []

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--recovery-mode="): mode = a.substr(16)
		if a.begins_with("--verification-dir="): dir = a.substr(19)
		if a.begins_with("--out="): out = a.substr(6)
		if a.begins_with("--screens="): screens = a.substr(10)
	call_deferred("run")

func ok(label: String, passed: bool, detail = "") -> void:
	checks.append({"name":label,"ok":passed,"detail":str(detail) if not passed else ""})
	if not passed: print("FAIL ",label," :: ",detail)

func run() -> void:
	var cat = Catalog.load_dir()["catalog"]
	var began := Store._now_ms()
	var evidence := {"mode":mode,"pid":OS.get_process_id(),"start_wall_ms":began,
		"clock":"real wall and monotonic, no overrides","fixture":"bootstrap, expired G1, normal repair paid through Commands.repair"}
	if mode == "seed":
		DirAccess.make_dir_recursive_absolute(dir)
		var store = Store.new(cat,dir)
		ok("new isolated save",store.open()["status"] == "new")
		var w := World.new_world(cat,Store._now_ms())
		for b in [["G1",2,2],["C1",3,2],["N1",4,2],["N2",6,2],["N3",7,2],["N4",4,5],["U1",6,5],["R1",7,5]]:
			w = Commands.build(cat,w,"F01",b[0],b[1],b[2],0)["world"]
		w["devices"][0]["status"] = "normal_expired"
		w["devices"][0]["life_ms"] = 0
		w["devices"][0]["expired_t"] = 0
		w = Commands.repair(cat,w,1,"normal_expired")["world"]
		ok("paid repair seed legal",World.validate(cat,w).is_empty(),World.validate(cat,w))
		var c: Dictionary = store.commit(w)
		ok("seed committed",c["ok"],c)
		evidence["world"] = w
		store.close()
	else:
		var sv := SubViewport.new()
		sv.size = Vector2i(1280,720)
		sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		root.add_child(sv)
		var m = Main.new()
		m.autostart = false
		sv.add_child(m)
		m.set_process(false)
		m.boot(PackedStringArray(["--verification-dir="+dir,"--theme=day"]))
		while m.session.state == "recovering":
			m._process(0)
			await process_frame
		m._process(0)
		ok("recovery ready",m.session.state == "ready",m.session.state)
		ok("recovered world legal",World.validate(cat,m.session.world).is_empty())
		var total := Feedback.totals(m.recovery_records)
		var text_: String = m.recovery_results.info.text
		evidence["records"] = m.recovery_records.duplicate(true)
		evidence["totals"] = total
		evidence["auto_card_visible"] = m.recovery_results.visible
		if mode == "long":
			ok("real long duration >=60",total.get("ticks",0) >= 60,total)
			ok("long result automatically visible",m.recovery_results.visible)
			ok("paid repair completed once",total.get("repairs",0) == 1,total)
			ok("repair event and exact duration visible",text_.contains("维修完成 1") and text_.contains("有效补算 %d 秒" % total["ticks"]),text_)
		else:
			ok("real short duration 1..59",total.get("ticks",0) > 0 and total.get("ticks",0) < 60,total)
			ok("short result does not auto-open",not m.recovery_results.visible)
			ok("short result manually available",not m.recovery_btn.disabled)
			m.recovery_btn.pressed.emit()
			text_ = m.recovery_results.info.text
			ok("manual result visible",m.recovery_results.visible)
		ok("committed event fields visible",text_.contains("超出离线上限") and text_.contains("未计入") and text_.contains("金币净变") and text_.contains("热坏") and text_.contains("救助") and text_.contains("破产"),text_)
		evidence["visible_text"] = text_
		evidence["world"] = m.session.world.duplicate(true)
		for i in 4: await process_frame
		await RenderingServer.frame_post_draw
		DirAccess.make_dir_recursive_absolute(screens)
		sv.get_texture().get_image().save_png(screens.path_join(mode+".png"))
		var before := Codec.payload_text(m.session.world)
		m.recovery_results.ok_btn.pressed.emit()
		ok("acknowledge does not credit/save",Codec.payload_text(m.session.world) == before)
		sv.free() # Main._exit_tree -> normal Session.shutdown; quit is script-driven.
	evidence["end_wall_ms"] = Store._now_ms()
	evidence["checks"] = checks.size()
	evidence["failures"] = checks.filter(func(r):return not r["ok"]).size()
	evidence["results"] = checks
	var f := FileAccess.open(out,FileAccess.WRITE)
	f.store_string(JSON.stringify(evidence,"  "))
	f.close()
	print("M1_REAL_RECOVERY mode=%s pid=%d checks=%d failures=%d" % [mode,OS.get_process_id(),evidence["checks"],evidence["failures"]])
	quit(0 if evidence["failures"] == 0 else 1)
