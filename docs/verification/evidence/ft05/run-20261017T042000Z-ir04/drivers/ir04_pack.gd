extends SceneTree
## FT05-IR-04 evidence driver (not product code). Runs on the exported FT05 pack with the pinned editor
## engine: --main-pack <app>/Contents/Resources/Energy Factory Formal Test.pck --script <this file>.
## Every res:// path below therefore resolves inside the fixed pack (compiled .gdc via .remap).
##
## --mode=ui      SubViewport/signal channel (not native input). ui() and the fixtures it uses are copied
##                verbatim from tests/formal/ft05_runner.gd at 8a1fb7f (base/expired 93-105, new_session
##                107-126 minus the lane/fault variants, capture 1910-1914, ui 1916-2012). The one change:
##                ft05_runner preloads res://tests/formal/ft05_ref_noprune_step.gd, which is not (and must
##                not be) in the pack, so this driver carries only the preloads ui() needs.
##                v08() adds the V08 coordinate / terrain / ownership / rejection-reason checks on the same
##                packed formal_main, and records the 1280x720 cell geometry the native session uses.
## --mode=seed    --case=upgrade|aid|bankrupt --dir=DIR: commits the native session's start world with the
##                packed WorldStore. Same world shapes as ui(): upgrade = base()+T1-01; aid = expired();
##                bankrupt = expired()+first_aid_used=1. The clock is the real one here (the native app
##                runs on the real clock): upgrade wall = now; aid/bankrupt wall = now - 61 s.
const Catalog = preload("res://src/formal/content/catalog.gd")
const World = preload("res://src/formal/model/world.gd")
const Commands = preload("res://src/formal/model/commands.gd")
const Codec = preload("res://src/formal/save/codec.gd")
const Store = preload("res://src/formal/save/world_store.gd")
const Session = preload("res://src/formal/session/session.gd")
const Main = preload("res://src/formal/formal_main.gd")
const GridBasis = preload("res://src/formal/ui/grid_basis.gd")
const Reasons = preload("res://src/formal/ui/reasons.gd")

var cat
var mode := ""
var case_ := ""
var seed_dir := ""
var scratch := ""
var out := ""
var screens := ""
var results: Array = []
var records := {}
var wall := 1792100000000
var mono := 1000000
var s

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--mode="): mode = a.substr(7)
		if a.begins_with("--case="): case_ = a.substr(7)
		if a.begins_with("--dir="): seed_dir = a.substr(6)
		if a.begins_with("--scratch="): scratch = a.substr(10)
		if a.begins_with("--out="): out = a.substr(6)
		if a.begins_with("--screens="): screens = a.substr(10)
	call_deferred("run")

func ok(label: String, pass_: bool, detail = "") -> void:
	results.append({"name":label,"ok":pass_,"detail":str(detail) if not pass_ else ""})
	if not pass_: print("FAIL ",label," :: ",detail)

func eq(label: String, a, b) -> void: ok(label,a == b,[a,b])
func rr(code: String, arg = null) -> Dictionary: return {"code":code,"arg":arg}
func hash_(w: Dictionary) -> String:
	return (Codec.payload_text(w) if w.has("devices") else JSON.stringify(w,"",true)).sha256_text()

# ---- verbatim from ft05_runner.gd @ 8a1fb7f (93-105)
func base() -> Dictionary:
	var w := World.new_world(cat,wall)
	for b in [["G1",2,2],["C1",3,3],["N1",4,2],["N2",6,2],["N3",7,2],["N4",4,5],["U1",6,5],["R1",7,5]]:
		w = Commands.build(cat,w,"F01",b[0],b[1],b[2],0)["world"]
	return w

func expired(money := "10000000") -> Dictionary:
	var w := base()
	w["coins_uC"] = money
	w["devices"][0]["status"] = "normal_expired"
	w["devices"][0]["life_ms"] = 0
	w["devices"][0]["expired_t"] = 0
	return w

# ---- ft05_runner.gd new_session (107-126) without the LaneSession / FaultSession / CountedStore variants
func new_session(w: Dictionary, name_: String, gap := 0):
	var dir := scratch.path_join(name_)
	DirAccess.make_dir_recursive_absolute(dir)
	var store = Store.new(cat,dir)
	store.open()
	ok("legal fixture "+name_,World.validate(cat,w).is_empty(),World.validate(cat,w))
	ok("commit fixture "+name_,store.commit(w)["ok"])
	store.close()
	wall = w["wall_consumed_ms"]+gap
	mono = 1000000
	var ns = Session.new()
	ns.wall_clock = func():return wall
	ns.mono_clock = func():return mono
	ns.start(PackedStringArray(["--verification-dir="+dir]))
	while ns.state == "recovering": ns.frame()
	return ns

# ---- verbatim from ft05_runner.gd @ 8a1fb7f (1910-2012)
func capture(sv: SubViewport, name_: String) -> void:
	if DisplayServer.get_name() == "headless": return
	for i in 4: await process_frame
	await RenderingServer.frame_post_draw
	sv.get_texture().get_image().save_png(screens.path_join(name_+".png"))

func ui() -> void:
	var w := base()
	w["researched"].append("T1-01")
	s = new_session(w,"ui")
	var dir: String = s.root
	s.shutdown()
	var sv := SubViewport.new()
	sv.size = Vector2i(1280,720)
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(sv)
	var m = Main.new()
	m.autostart = false
	sv.add_child(m)
	m.set_process(false)
	m.session_hook = func(ns):
		ns.wall_clock = func():return wall
		ns.mono_clock = func():return mono
	m.boot(PackedStringArray(["--verification-dir="+dir,"--theme=day"]))
	m._process(0)
	m.h_select(1)
	ok("upgrade button enabled",m.panel.upgrade_btn.visible and not m.panel.upgrade_btn.disabled)
	var before := hash_(m.session.world)
	m.panel.upgrade_btn.pressed.emit()
	ok("upgrade confirmation",m.confirm.visible and m.confirm.info.text.contains("仅升级 #1"))
	m.confirm.close()
	eq("upgrade cancel no transaction",hash_(m.session.world),before)
	m.panel.upgrade_btn.pressed.emit()
	await capture(sv,"01-upgrade-confirm")
	m.confirm.ok_btn.pressed.emit()
	eq("upgrade UI saved",m.session.world["devices"][0]["level"],1)
	ok("confirm closed after first confirm",not m.confirm.visible)
	eq("upgrade UI notice",m.notice,"本座升级已保存")
	var ui_coins: String = m.session.world["coins_uC"]
	var ui_seq: int = m.session.store.seq_hw
	var stale: Dictionary = m.session.submit("upgrade",[1,0])
	eq("UI stale L0 resubmit rejected",[stale["ok"],stale["reasons"]],[false,[rr("LEVEL_CHANGED",1)]])
	eq("UI stale resubmit no charge no save",[m.session.world["coins_uC"],m.session.store.seq_hw],[ui_coins,ui_seq])
	records["V01_ui"] = {"notice":str(m.notice),"confirm_visible_after":m.confirm.visible,
		"coins_after_first_uC":ui_coins,"stale_reasons":stale["reasons"],"seq_unchanged":m.session.store.seq_hw == ui_seq}
	await capture(sv,"02-upgraded-unit")
	m.h_select(3)
	await capture(sv,"03-normal-no-marks")
	ok("idle availability hidden",not m.view.build_mode and not m._hover_text(Vector2i(9,9)).contains("可建"))
	m.input.begin_build("C1")
	ok("build availability shown",m.view.build_mode and m._hover_text(Vector2i(9,9)).contains("可建"))
	await capture(sv,"04-build-marks")
	m.input.end_build()
	ok("exit build availability hidden",not m.view.build_mode)
	m.h_select(3)
	m.input.begin_key_move()
	ok("move not building availability",not m.view.build_mode)
	await capture(sv,"05-move-no-marks")
	m.input.cancel()
	m.set_ui_scale(1.5)
	m._refresh()
	for i in 4: await process_frame
	ok("150 percent upgrade button fits",Rect2(0,0,1280,720).encloses(m.panel.upgrade_btn.get_global_rect()))
	await capture(sv,"06-upgrade-150")
	sv.free()
	for event in ["aid","bankrupt"]:
		var initial := expired()
		if event == "bankrupt": initial["first_aid_used"] = 1
		var event_dir := scratch.path_join("ui-"+event)
		DirAccess.make_dir_recursive_absolute(event_dir)
		var store = Store.new(cat,event_dir)
		store.open()
		store.commit(initial)
		store.close()
		wall = initial["wall_consumed_ms"]+61000
		sv = SubViewport.new()
		sv.size = Vector2i(1280,720)
		sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		root.add_child(sv)
		m = Main.new()
		m.autostart = false
		sv.add_child(m)
		m.set_process(false)
		m.session_hook = func(ns):
			ns.wall_clock = func():return wall
			ns.mono_clock = func():return mono
		m.boot(PackedStringArray(["--verification-dir="+event_dir,"--theme=day"]))
		while m.session.state == "recovering": m._process(0)
		m._process(0)
		if event == "aid":
			ok("offline aid card",m.recovery_results.visible and m.recovery_results.info.text.contains("救助 1 次"))
			await capture(sv,"07-aid-offline")
		else:
			eq("UI bankrupt state",m.session.state,"bankrupt")
			ok("bankrupt report view enabled",not m.recovery_btn.disabled)
			m.recovery_btn.pressed.emit()
			ok("bankrupt dropped result visible",m.recovery_results.info.text.contains("破产 是") and m.recovery_results.info.text.contains("未计入 60 秒"))
			await capture(sv,"08-bankrupt-result")
			m.recovery_results.close()
			m._open_new_round()
			ok("bankrupt new round confirmation",m.confirm.visible and m.confirm.info.text.contains("本轮已破产"))
			await capture(sv,"09-bankrupt-new-round")
		sv.free()

# ---- IR-04 additions (V08: coordinates / terrain / ownership / rejection reasons; geometry for native)
func v08() -> void:
	var w := base()
	w["researched"].append("T1-01")
	s = new_session(w,"v08")
	var dir: String = s.root
	s.shutdown()
	var sv := SubViewport.new()
	sv.size = Vector2i(1280,720)
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(sv)
	var m = Main.new()
	m.autostart = false
	sv.add_child(m)
	m.set_process(false)
	m.session_hook = func(ns):
		ns.wall_clock = func():return wall
		ns.mono_clock = func():return mono
	m.boot(PackedStringArray(["--verification-dir="+dir,"--theme=day"]))
	m._process(0)
	for i in 4: await process_frame
	var cw: Dictionary = m.session.world
	var free_ := GridBasis.NONE
	for y in range(9,1,-1):
		for x in range(9,1,-1):
			if free_ == GridBasis.NONE and m.view.occ_at(Vector2i(x,y)) == 0 and Commands.placement_reasons(cat,cw,"F01","C1",x,y,0).is_empty():
				free_ = Vector2i(x,y)
	var cells := {"terrain":Vector2i(2,10),"unpurchased":Vector2i(1,5),"occupied":Vector2i(2,2),"buildable":free_}
	eq("V08 land terrain",World.land(cat,cw,"F01",2,10)["state"],"terrain")
	eq("V08 land unpurchased",World.land(cat,cw,"F01",1,5)["state"],"unpurchased")
	eq("V08 occupant at C3",m.view.occ_at(Vector2i(2,2)),1)
	ok("V08 free buildable cell found",free_ != GridBasis.NONE,free_)
	var geo := {"view_global":[m.view.get_global_rect().position.x,m.view.get_global_rect().position.y,m.view.size.x,m.view.size.y],
		"map_rect":[m.view.map_rect().position.x,m.view.map_rect().position.y,m.view.map_rect().size.x,m.view.map_rect().size.y],
		"origin_100":[m.view.basis.origin.x,m.view.basis.origin.y],"cell_100":[m.view.basis.cell_size().x,m.view.basis.cell_size().y],
		"zoom_pct":m.view.basis.zoom_pct(),"cells":{}}
	for k in cells:
		var c: Vector2i = cells[k]
		var r: Rect2i = m.view.basis.cell_rect(c.x,c.y)
		var centre: Vector2 = m.view.get_global_rect().position + Vector2(r.get_center())
		geo["cells"][k] = {"cell":[c.x,c.y],"coord":GridBasis.coord(c.x,c.y),"centre_window_px":[centre.x,centre.y],
			"centre_in_map_rect":m.view.map_rect().has_point(Vector2i(r.get_center()))}
	# the native session's buttons, in window px (same 1280x720 layout)
	geo["buttons"] = {}
	for n in m.menu.find_children("*","Button",true,false):
		var gr: Rect2 = n.get_global_rect()
		geo["buttons"][n.text] = [gr.get_center().x,gr.get_center().y]
	records["V08_geometry"] = geo
	var hov_idle := {}
	for k in cells: hov_idle[k] = m._hover_text(cells[k])
	m.input.begin_build("C1")
	var hov_build := {}
	var pv := {}
	for k in cells:
		var c: Vector2i = cells[k]
		hov_build[k] = m._hover_text(c)
		m.h_preview({"kind":"C1","x":c.x,"y":c.y,"rot":0,"self_id":0})
		pv[k] = {"title":m.panel.title.text,"body":m.panel.body.text,"problems":m.panel.problems.text,
			"problems_visible":m.panel.problems.visible,"reasons":m.preview_reasons.duplicate(true)}
		if k == "occupied": await capture(sv,"10-build-overlap-reason")
		if k == "terrain": await capture(sv,"11-build-terrain-reason")
	var b: Vector2i = cells["buildable"]
	var bc := GridBasis.coord(b.x,b.y)
	eq("V08 build hover terrain",hov_build["terrain"],"C11 · 地形（不可建）")
	eq("V08 build hover unpurchased",hov_build["unpurchased"],"B6 · 未购 F01-E1")
	eq("V08 build hover occupied",hov_build["occupied"],"C3 · 可建地 · #1 G1")
	eq("V08 build hover buildable",hov_build["buildable"],bc+" · 可建地")
	eq("V08 idle hover terrain",hov_idle["terrain"],"C11 · 地形")
	eq("V08 idle hover unpurchased",hov_idle["unpurchased"],"B6 · 未购 F01-E1")
	eq("V08 idle hover occupied",hov_idle["occupied"],"C3 · 草地 · #1 G1")
	eq("V08 idle hover buildable",hov_idle["buildable"],bc+" · 草地")
	ok("V08 reason terrain",pv["terrain"]["problems_visible"] and pv["terrain"]["problems"].contains("压到岩石等地形（永久不可建）") and pv["terrain"]["body"].contains("不能建造："),pv["terrain"])
	ok("V08 reason unpurchased",pv["unpurchased"]["problems"].contains("压到未购土地 F01-E1，需先购买该扩建段"),pv["unpurchased"])
	ok("V08 reason overlap",pv["occupied"]["problems"].contains("与已有设备 #1 重叠"),pv["occupied"])
	ok("V08 buildable no reason",not pv["buildable"]["problems_visible"] and pv["buildable"]["body"].contains("可以建造"),pv["buildable"])
	ok("V08 preview anchor coordinate",pv["buildable"]["body"].contains("格锚 "+bc+" · 朝向 r0 ↑"),pv["buildable"]["body"])
	m.input.end_build()
	ok("V08 flag off after end_build",not m.view.build_mode and m._hover_text(b) == bc+" · 草地")
	records["V08"] = {"cells":geo["cells"],"hover_idle":hov_idle,"hover_build":hov_build,"preview":pv}
	sv.free()

func seed_case() -> void:
	var now := Store._now_ms()
	wall = now if case_ == "upgrade" else now - 61000
	var w: Dictionary
	if case_ == "upgrade":
		w = base()
		w["researched"].append("T1-01")
	else:
		w = expired()
		if case_ == "bankrupt": w["first_aid_used"] = 1
	ok("seed legal "+case_,World.validate(cat,w).is_empty(),World.validate(cat,w))
	DirAccess.make_dir_recursive_absolute(seed_dir)
	var store = Store.new(cat,seed_dir)
	var o: Dictionary = store.open()
	var c: Dictionary = store.commit(w)
	store.close()
	ok("seed commit "+case_,c["ok"],c)
	var d0: Dictionary = w["devices"][0]
	records["seed"] = {"case":case_,"dir":seed_dir,"now_ms":now,"wall_consumed_ms":w["wall_consumed_ms"],
		"coins_uC":w["coins_uC"],"first_aid_used":w["first_aid_used"],"researched":w["researched"],
		"devices":w["devices"].map(func(d):return [d["id"],d["kind"],d["x"],d["y"],d["level"],d["status"]]),
		"device0":{"status":d0["status"],"life_ms":d0["life_ms"]},"payload_sha256":hash_(w),
		"files":Array(DirAccess.get_files_at(seed_dir)),"open_notes":o.get("notes",[])}

func run() -> void:
	cat = Catalog.load_dir()["catalog"]
	if mode == "ui":
		DirAccess.make_dir_recursive_absolute(scratch)
		DirAccess.make_dir_recursive_absolute(screens)
		await ui()
		await v08()
	elif mode == "seed":
		seed_case()
	else:
		ok("known mode",false,mode)
	var fails := results.filter(func(r):return not r["ok"]).size()
	var f := FileAccess.open(out,FileAccess.WRITE)
	f.store_string(JSON.stringify({"runner":"ir04_pack.gd","mode":mode,"checks":results.size(),"failures":fails,"records":records,"results":results},"  "))
	f.close()
	print("IR04 %s checks=%d failures=%d" % [mode,results.size(),fails])
	quit(0 if fails == 0 else 1)
