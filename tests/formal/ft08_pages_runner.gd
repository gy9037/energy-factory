extends "res://tests/formal/ft07_ui_runner.gd"
## Stage B real scene/controls; synthetic SubViewport, never native/user evidence.
const S = preload("res://src/formal/session/session.gd")
var screens := ""
var ui_only := false


func _initialize() -> void:
	var out := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out=a.substr(6)
		if a.begins_with("--scratch="): scratch=a.substr(10)
		if a.begins_with("--screens="): screens=a.substr(10)
		if a=="--ui-only": ui_only=true
	_main(out)


func _main(out: String) -> void:
	var t0 := Time.get_ticks_msec()
	cat=Catalog.load_dir()["catalog"]
	if not scratch.is_absolute_path(): ok("absolute scratch",false); _finish(out,t0); return
	wall_ms=WorldStore._now_ms()
	await pages()
	await unmount()
	if not ui_only: natural_f02()
	_finish(out,t0)


func pages() -> void:
	cur="FT08 Stage B pages"
	var dir := layout_save("ft08-pages")
	var nf := FileAccess.open(dir.path_join("navigation-progress.txt"), FileAccess.WRITE)
	if nf != null:
		nf.store_string("region\nbuild\nresearch\ndevices\noperations\nguide_skipped\nclaimed:STEP_1\nclaimed:STEP_2\nclaimed:STEP_3\nclaimed:STEP_4\nclaimed:STEP_5")
		nf.close()
	await mount(dir,Vector2i(1280,720),150)
	sv.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	m._open_information("region")
	var p=m.information
	p._process(0.21)
	await frames(8)
	ok("four-page shell opens",p.visible)
	eq("six actual region cards",p.region_cards.size(),6)
	eq("all 16 nodes retained",p.research_cards.size(),16)
	eq("stable field key",p.region_cards["F02"]["button"].get_meta("focus_key"),"page/region/F02")
	var snapshot_: Dictionary=m.session.world.duplicate(true)
	for page_ in ["research","region","research"]: p.show_page(page_); p._process(0.21)
	eq("navigation not a command",m.session.world,snapshot_)
	p.research_request("T1-01")
	ok("research confirmation exists",p.confirmation.visible)
	var escape := InputEventKey.new(); escape.keycode=KEY_ESCAPE; escape.pressed=true
	p.key_input(escape)
	ok("Esc only closes top confirm",p.visible and not p.confirmation.visible)
	eq("cancel pays nothing",m.session.world,snapshot_)
	p.locate_tech("T1-00")
	eq("prerequisite focus stable node",sv.gui_get_focus_owner(),p.research_cards["T1-00"]["button"])
	p.show_page("region")
	p.activate_card("F02")
	ok("unqualified cannot open enable confirmation",not p.confirmation.visible)
	await capture("region-1280-150")
	p.show_page("research"); p._process(0.21); await frames(3)
	await capture("research-1280-150")
	for state_ in ["recovering","halted","readonly","bankrupt"]:
		m.session._to(state_,"gate fixture")
		p.show_page("research"); p.show_tech("T1-01"); p._process(0.21)
		# UI-IMPL-R3 S4: the card opens the detail (read view); the research action is the detail button.
		ok(state_+" research disabled",p.research_go.disabled and not p.research_cards["T1-01"]["button"].disabled)
		ok(state_+" read view available",p.visible)
	m.session._to("ready","fixture complete")
	p.show_page("region"); p.enter_field("F01")
	ok("card enters map",not p.visible and m.fid=="F01")
	for win in WINDOWS:
		for pct in SCALES:
			sv.size=win; m.set_ui_scale(pct/100.0)
			m._open_information("research"); p._process(0.21)
			await frames(3)
			ok("Back reachable %s/%s" % [win,pct],p.back.get_global_rect().end.x<=sv.size.x and p.back.get_global_rect().end.y<=sv.size.y)
			ok("body scroll available %s/%s" % [win,pct],p.scroll.size.y>100)
			p.close()


func natural_f02() -> void:
	cur="FT08 natural F01 to F02"
	var dir := fresh("ft08-natural-f02")
	var s=S.new()
	var anchor: int=WorldStore._now_ms()
	s.wall_clock=func(): return anchor
	s.mono_clock=func(): return 1000000
	s.start(PackedStringArray(["--verification-dir="+dir]))
	ok("natural enable F01",s.submit("enable_field",["F01"])["ok"])
	var rc: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(Catalog.DEFAULT_DIR.path_join("reference-cases.json")))
	for b in rc["bootstrap_F01"]: ok("natural build "+b["kind"],s.submit("build",["F01",b["kind"],int(b["anchor"][0]),int(b["anchor"][1]),int(b["rotation"])])["ok"])
	ok("natural research priority",s.submit("priority",["F01","research"])["ok"])
	var steps := 0
	for nid in ["T1-01","T1-02","T2-00"]:
		while int(s.world["rp_uRP"])<cat.nodes[nid]["cost_RP"]*1000000 and steps<10000:
			natural_tick(s); steps+=1
		ok("natural earned research "+nid,s.submit("research",[nid])["ok"],s.world)
	# Income remains real per-step; no money/technology fixture mutation in this route.
	while World.coins_uC(s.world)<2000*1000000 and steps<10000:
		natural_tick(s); steps+=1
	ok("natural 2000C reached",World.coins_uC(s.world)>=2000*1000000,steps)
	ok("natural F02 eligible",s.field_enable_quote("F02")["ok"])
	ok("natural F02 activates",s.submit("enable_field",["F02"])["ok"])
	var amount: String=s.world["coins_uC"]
	s.store.close()
	var reopened=S.new()
	reopened.wall_clock=func(): return anchor
	reopened.mono_clock=func(): return 1000000
	reopened.start(PackedStringArray(["--verification-dir="+dir]))
	ok("natural F02 enabled after reopen",World.field_rec(reopened.world,"F02")["enabled"])
	eq("natural once-only fee persisted",reopened.world["coins_uC"],amount)
	reopened.shutdown()
	metrics["natural_f02_ticks"]=steps


func natural_tick(s) -> void:
	for d in s.world["devices"]:
		if d["status"]=="normal_expired" and d["repair"]==null:
			ok("natural paid normal repair",s.submit("repair",[d["id"],d["status"]])["ok"])
	s._online_tick()


func capture(name_: String) -> void:
	if screens.is_empty() or DisplayServer.get_name()=="headless": return
	DirAccess.make_dir_recursive_absolute(screens)
	await RenderingServer.frame_post_draw
	var path: String=screens.path_join(name_+".png")
	var img: Image=sv.get_texture().get_image()
	var colors := {}
	for y in range(0,img.get_height(),12):
		for x in range(0,img.get_width(),12): colors[img.get_pixel(x,y).to_rgba32()]=true
	ok("render nonempty pixels "+name_,colors.size()>16,colors.size())
	eq("render screenshot "+name_,img.save_png(path),OK)
