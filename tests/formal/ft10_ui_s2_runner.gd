extends "res://tests/formal/ft10_s_runner.gd"
## Mounted real FormalMain/Session fixture; only test-side state injection, no replacement SaveState label.
const UIArt = preload("res://src/formal/ui/ui_art.gd")
var transitions: Array = []
var info_records: Array = []

func stable_info(tag: String) -> void:
	var info=fm.information
	var before: Dictionary=fm.session.world.duplicate(true)
	var seq=fm.session.last_saved_seq
	var start:=Time.get_ticks_msec()
	# Real elapsed time (not merely rendered frames) must cross the 0.2s refresh.
	await create_timer(0.25).timeout
	while Time.get_ticks_msec()-start<250:
		await process_frame
	var frames:=0
	while (info._dirty or info._region_left>0) and frames<180:
		await process_frame;frames+=1
	ok(tag+" stable",not info._dirty and info._region_left==0,[info._dirty,info._region_left])
	ok(tag+" elapsed refresh",Time.get_ticks_msec()-start>=200)
	eq(tag+" world unchanged",fm.session.world,before);eq(tag+" seq unchanged",fm.session.last_saved_seq,seq)
	ok(tag+" ready retry hidden",not info.retry_save.visible)
	ok(tag+" state populated",info.state_label.text!="")
	for k in info.nav:
		eq(tag+" navigation texture "+k,info.nav[k].icon,UIArt.texture("icon-"+k,fm.ui_scale))
	eq(tag+" Back texture",info.back.icon,UIArt.texture("icon-back",fm.ui_scale))
	eq(tag+" Back size",info.back.get_theme_constant("icon_max_width"),roundi(32*fm.ui_scale))
	info_records.append({"tag":tag,"page":info.page,"instance":info.get_instance_id(),"elapsed_ms":Time.get_ticks_msec()-start,"dirty":info._dirty,"region_left":info._region_left,"state":info.state_label.text,"retry_visible":info.retry_save.visible,"seq":seq})

func assert_symbol(node, key: String, tag: String) -> void:
	eq(tag+" metadata",node.get_meta("ui_icon"),key)
	var texture_=node.icon if node is Button else node.get_node("UIResourceIcon").texture
	eq(tag+" texture",texture_,UIArt.texture("icon-"+key,fm.ui_scale))
	info_records.append({"tag":tag,"symbol":key,"text":node.text,"disabled":node.disabled if node is Button else null})

func info_matrix(pct: int) -> void:
	var info=fm.information
	var s=fm.session
	var original: Dictionary=s.world.duplicate(true)
	info.open(fm,"research")
	var nid: String="T1-01"
	var pre: Array=cat.nodes[nid]["prereqs"]
	for mode in ["done","missing","poor","enough","poor","missing","done"]:
		s.world["researched"]=[] if mode=="missing" else pre.duplicate()
		if mode=="done":s.world["researched"].append(nid)
		s.world["rp_uRP"]="0" if mode=="poor" else "1000000000000"
		info.invalidate();await stable_info("research-"+mode)
		var b=info.research_cards[nid]["button"]
		assert_symbol(b,"check" if mode=="done" else ("lock" if mode=="missing" else "info"),"research-"+mode)
		eq("research availability "+mode,b.disabled,mode in ["poor","missing"])
		ok("research refreshed full label",b.text.begins_with("阶段"))
		if screens!="" and pct==150:await shot("research-stable-"+mode+"-"+str(info_records.size()))
	s.world=original.duplicate(true)
	info.show_page("devices")
	var unused:=0
	for i in cat.kind_order.size():
		var count:=0
		for dev_ in s.world["devices"]:
			if dev_["field"]==info.field_id and dev_["kind"]==cat.kind_order[i]:count+=1
		if count==0:unused=i+1;break
	ok("real unused filter found",unused>0)
	for empty in [true,false,true]:
		info.type_filter.select(unused if empty else 0);info.type_filter.item_selected.emit(info.type_filter.selected)
		await stable_info("devices-"+str(empty))
		assert_symbol(info.selection_notice,"empty" if empty else "devices","devices filter")
		eq("actual list emptiness",info._list_count==0,empty)
		if screens!="" and pct==150:await shot("devices-stable-"+str(empty)+"-"+str(info_records.size()))
	info.show_page("operations")
	var old_events: Array=s.observations.events.duplicate(true)
	var old_epoch: String=s.observations.epoch
	# Test-side observation rows, exercised through real cash_events validation/formatter.
	for mode in ["error","empty","info","empty","error","info"]:
		info.event_cursor="bad cursor" if mode=="error" else null
		s.observations.events=[]
		if mode=="info":s.observations.events=[{"t_begin":0,"t_end":1,"source":"online","scope":"F01","kind":"sale_income","amount":"1000000","unit":"uC","device_id":null,"cursor":old_epoch+":1"}]
		info.invalidate();await stable_info("events-"+mode)
		assert_symbol(info.event_text,mode,"cash events")
		info.scroll.scroll_vertical=int(info.scroll.get_v_scroll_bar().max_value);await still_frames(2)
		ok("events target visible",info.scroll.get_global_rect().encloses(info.event_text.get_global_rect()))
		if screens!="" and pct==150:await shot("events-stable-"+mode+"-"+str(info_records.size()))
	s.observations.events=old_events;info.event_cursor=null;s.world=original.duplicate(true)
	info.back.pressed.emit();await still_frames(2);ok("Back closes actual information",not info.visible)

func header_style(title_: Label, scale_: float, tag: String) -> void:
	var box_=title_.get_theme_stylebox("normal")
	if not ok(tag+" actual StyleBoxTexture",box_ is StyleBoxTexture):return
	eq(tag+" current texture",box_.texture,UIArt.texture("page-header",scale_))
	eq(tag+" texture dimensions",box_.texture.get_size(),Vector2(96,48)*scale_)
	for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]:
		eq(tag+" slice "+str(side),box_.get_texture_margin(side),Vector4(32,12,12,12)[side]*scale_)
		eq(tag+" margin "+str(side),box_.get_content_margin(side),Vector4(36,0,12,0)[side]*scale_)

func header_records(start_pct: int) -> void:
	var identities: Dictionary={}
	for overlay in [fm.settings_panel,fm.tutorial_panel,fm.help_panel]:
		var title_=overlay.box.find_child("Title",true,false)
		identities[overlay.name]=[title_.get_instance_id(),title_.text,title_.get_parent(),title_.get_index(),title_.custom_minimum_size]
	# First inspect the actual startup scale before any 100% application in this sequence.
	var sequence=[start_pct,start_pct,100,125,125,150,150,100]
	for step in sequence.size():
		var pct: int=sequence[step]
		if step>0:fm.set_ui_scale(pct/100.0)
		await still_frames(4)
		for overlay in [fm.settings_panel,fm.tutorial_panel,fm.help_panel]:
			var title_=overlay.box.find_child("Title",true,false)
			var identity: Array=identities[overlay.name]
			eq("header identity/text/parent/order/minimum",[title_.get_instance_id(),title_.text,title_.get_parent(),title_.get_index(),title_.custom_minimum_size],identity)
			var font_=title_.get_theme_font_size("font_size")
			var line_=title_.get_line_height()
			var height_=title_.size.y
			var st=title_.get_meta("ui_header_status","")
			var has=title_.has_theme_stylebox_override("normal")
			var actual=title_.get_theme_stylebox("normal")
			var applied: bool=height_>=24*fm.ui_scale
			eq("header height gate status",st=="applied",applied)
			if applied:header_style(title_,fm.ui_scale,"mounted header")
			else:
				ok("deferred removes owned normal override",not has)
				var inherited_probe:=Label.new();inherited_probe.theme=fm.theme
				eq("deferred actual inherited background",actual,inherited_probe.get_theme_stylebox("normal"));inherited_probe.free()
				ok("deferred no page-header texture",not actual is StyleBoxTexture)
			# Repeated calls must preserve geometry, font and line height at this scale.
			UIArt.optional_header(title_,fm.ui_scale);await still_frames(2)
			eq("header call preserves font/line/height",[title_.get_theme_font_size("font_size"),title_.get_line_height(),title_.size.y],[font_,line_,height_])
			eq("header repeated actual background",title_.get_theme_stylebox("normal"),actual)
			overlay.show();await still_frames(2)
			ok("header visible in real overlay",title_.is_visible_in_tree() and overlay.box.get_global_rect().encloses(title_.get_global_rect()))
			var shot_name="header-start%d-step%d-%d-%s"%[start_pct,step,pct,overlay.name]
			info_records.append({"header":overlay.name,"start_scale":start_pct,"step":step,"scale":pct,"instance":title_.get_instance_id(),"height":height_,"font":font_,"line_height":line_,"threshold":24*fm.ui_scale,"status":st,"has_override":has,"actual_style":actual.get_class(),"actual_style_id":actual.get_instance_id(),"visible":title_.is_visible_in_tree(),"screenshot":shot_name})
			if screens!="":await shot(shot_name)
			overlay.hide()
	var short_title:=Label.new();short_title.size=Vector2(100,1)
	eq("fresh short header deferred",UIArt.optional_header(short_title,1.0),false)
	ok("fresh short no override",not short_title.has_theme_stylebox_override("normal"));short_title.free()
	# Existing caller-owned overrides, inherited backgrounds and replacement during ownership.
	var sample:=Label.new()
	var original:=StyleBoxFlat.new();original.bg_color=Color(0.2,0.4,0.6)
	sample.add_theme_stylebox_override("normal",original)
	for scale_ in [1.0,1.25,1.5,1.0]:
		sample.size=Vector2(200,64)
		ok("custom background applied",UIArt.optional_header(sample,scale_))
		header_style(sample,scale_,"custom header")
		UIArt.optional_header(sample,scale_)
		sample.size=Vector2(200,1)
		for repeat_ in 2:
			ok("custom background deferred",not UIArt.optional_header(sample,scale_))
			eq("original override restored",sample.get_theme_stylebox("normal"),original)
	sample.size=Vector2(200,64);UIArt.optional_header(sample,1.0)
	var replacement:=StyleBoxFlat.new();replacement.bg_color=Color(0.6,0.3,0.1)
	sample.add_theme_stylebox_override("normal",replacement)
	sample.size=Vector2(200,1);UIArt.optional_header(sample,1.5)
	eq("foreign replacement preserved",sample.get_theme_stylebox("normal"),replacement)
	sample.size=Vector2(200,64);UIArt.optional_header(sample,1.25);UIArt.optional_header(sample,1.5)
	sample.size=Vector2(200,1);UIArt.optional_header(sample,1.5)
	eq("foreign replacement restored after reapply",sample.get_theme_stylebox("normal"),replacement)
	sample.free()

func _initialize() -> void:
	_run_s2()

func _run_s2() -> void:
	var out := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out=a.substr(6)
		if a.begins_with("--scratch="): scratch=a.substr(10)
		if a.begins_with("--screens="): screens=a.substr(10)
	var t0 := Time.get_ticks_msec()
	cur="S2"
	if not ok("absolute output",out.is_absolute_path() and scratch.is_absolute_path()):_finish(out,t0);return
	cat=Catalog.load_dir()["catalog"];eco=Econ.load_dir()["eco"]
	await process_frame
	var d:=seed_dir("s2-state",world_with({"completed":[],"seen_help":[],"guided":false}))
	for pct in [100,125,150]:
		await mount_args(d,Vector2i(1280,720),pct,[])
		fm.set_process(false)
		var s=fm.session
		var original: Dictionary=s.world.duplicate(true)
		var seq=s.last_saved_seq
		# Populate the real OperatingStep's display-only job fields; a kind without a job
		# is an invalid fixture and must not be masked by relaxing product _job_text.
		s.operating._job={"ph":"forecast","i":0,"ds":[],"k":0,"work":0,"j":3,"eco":eco}
		var cases=[['ready',false,0,'save'],['halted',false,0,'error'],['readonly',false,0,'lock'],['ready',true,0,'clock'],['ready',false,2,'clock'],['ready',true,2,'clock'],['recovering',false,0,'clock'],['recovering',true,0,'clock'],['bankrupt',false,0,'warning'],['blocked',false,0,'']]
		for c in cases:
			for phase in [c,['ready',false,0,'save']]:
				s.state=phase[0];s._job_kind="online" if phase[1] else "";s._queue.clear()
				for i in phase[2]:s._queue.append({"test_only":true})
				fm._refresh_save()
				eq("symbol "+str(phase),fm.top_save.get_meta("ui_icon"),phase[3])
				var icon=fm.top_save.get_node("UIResourceIcon")
				eq("noninteractive",[icon.mouse_filter,icon.focus_mode],[Control.MOUSE_FILTER_IGNORE,Control.FOCUS_NONE])
				eq("texture exact",icon.texture,UIArt.texture("icon-"+phase[3],pct/100.0) if phase[3]!="" else null)
				var expected: String=phase[0]
				match phase[0]:
					"ready":
						expected=(fm._job_text(s.tick_job())+" · 操作将排队"+("（已排队 %d 个）"%phase[2] if phase[2]>0 else "")) if phase[1] else ("已保存"+(" · 正在执行排队的操作（剩 %d 个）"%phase[2] if phase[2]>0 else ""))  # UI-IMPL-R3 S1b/S2: generation + dir tag in the tooltip
					"halted":expected="保存失败"  # UI-IMPL-R3 S2
					"readonly":expected="只读"
					"recovering":expected="正在补算离线时间"+(" · "+fm._job_text(s.tick_job()) if phase[1] else "")
					"bankrupt":expected="本轮结束"  # UI-IMPL-R3 S2
				eq("native text exact",fm.top_save.text,expected)
				eq("UI no world writes",s.world,original);eq("UI no seq writes",s.last_saved_seq,seq)
				transitions.append({"scale":pct,"state":phase[0],"job":phase[1],"q":phase[2],"symbol":phase[3],"text":fm.top_save.text})
			s.state=c[0];s._job_kind="online" if c[1] else "";s._queue.clear()
			for i in c[2]:s._queue.append({"test_only":true})
			fm._refresh_save();await still_frames(2)
			if screens!="":
				DirAccess.make_dir_recursive_absolute(screens)
				await shot("save-%d-%s-job%s-q%d"%[pct,c[0],str(c[1]),c[2]])
			s.state="ready";s._job_kind="";s._queue.clear()
		for page_ in ["region","operations","research","devices"]:
			fm.information.open(fm,page_);await stable_info("page-"+page_)
			if page_=="region":
				ok("F01 enabled detail",fm.information.region_cards["F01"]["details"].text.contains("已启用"))
				ok("F02 fee and expansions",fm.information.region_cards["F02"]["details"].text.contains("启用费"))
			eq("nav symbol "+page_,fm.information.nav[page_].get_meta("ui_icon"),page_)
			if screens!="":await shot("page-%d-%s"%[pct,page_])
			fm.information.close()
		await info_matrix(pct)
		await header_records(pct)
		# Recovery with a real nonzero interval, including a concurrent display job.
		for busy in [false,true]:
			s.world["catchup"]={"start_t":s.world["t"]-2,"target_t":s.world["t"]+8}
			s.state="recovering";s._job_kind="batch" if busy else ""
			fm._refresh_save()
			eq("nonzero recovery clock",fm.top_save.get_meta("ui_icon"),"clock")
			eq("nonzero recovery exact text",fm.top_save.text,"正在补算离线时间 2 / 10 秒（暂不能操作）"+(" · "+fm._job_text(s.tick_job()) if busy else ""))
			s.world=original.duplicate(true);s.state="ready";s._job_kind="";s._queue.clear();fm._refresh_save()
			eq("recovery returns success",fm.top_save.get_meta("ui_icon"),"save")
		await unmount_fm()
	var f:=FileAccess.open(out.get_base_dir().path_join("s2-records.json"),FileAccess.WRITE);f.store_string(JSON.stringify({"transitions":transitions,"information":info_records,"shots":shots},"  "));f.close()
	_finish(out,t0)
