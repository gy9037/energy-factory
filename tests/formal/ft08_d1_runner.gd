extends "res://tests/formal/ft07_ui_runner.gd"
## D1 only: fixed market boundaries and D-C01 real refresh/content/scroll/focus.
const Cmd = preload("res://src/formal/model/commands.gd")
var screens := ""
var oracle_path := ""
var oracle: Dictionary = {}
var boundary_records: Array = []
var guard_records: Array = []
var body_records: Array = []
var key_records: Array = []
var serial := 0


func _initialize() -> void:
	var out := ""
	job=""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out=a.substr(6)
		elif a.begins_with("--scratch="): scratch=a.substr(10)
		elif a.begins_with("--screens="): screens=a.substr(10)
		elif a.begins_with("--oracle="): oracle_path=a.substr(9)
		elif a.begins_with("--job="): job=a.substr(6)
	_main(out)


func _main(out: String) -> void:
	var start := Time.get_ticks_msec()
	cur="D1 setup"
	if not ok("D1 job bounded",job in ["g1","matrix"]): _finish(out,start); return
	if not ok("absolute isolated scratch and oracle",scratch.is_absolute_path() and oracle_path.is_absolute_path()): _finish(out,start); return
	if not ok("screens inside output",screens.is_absolute_path() and screens.begins_with(out.get_base_dir()+"/")): _finish(out,start); return
	var loaded: Dictionary=Catalog.load_dir()
	if not ok("fixed catalog",loaded["ok"]): _finish(out,start); return
	cat=loaded["catalog"]; wall_ms=WorldStore._now_ms()
	oracle=JSON.parse_string(FileAccess.get_file_as_string(oracle_path))
	DirAccess.make_dir_recursive_absolute(screens)
	if job=="g1":
		await boundaries()
		await market_guards()
	else:
		await content_matrix()
	await unmount()
	for pair in [["boundary-18.json",boundary_records],["market-guards.json",guard_records],["content-matrix.json",body_records],["ui-events.json",key_records]]:
		var f := FileAccess.open(out.get_base_dir().path_join(pair[0]),FileAccess.WRITE)
		f.store_string(JSON.stringify(pair[1]," ",false)); f.close()
	cur="D1 completion"
	eq("all chosen D1 phases complete",done,["G1 boundaries","G1 guards"] if job=="g1" else ["D-C01"])
	_finish(out,start)


func display_world(t: int) -> Dictionary:
	var w: Dictionary=MakeSave.build_world(cat,"layout",wall_ms)
	w["t"]=t
	return w


func mount_world(tag: String,w: Dictionary,win: Vector2i=Vector2i(1280,720),pct: int=150,theme_: String="day") -> bool:
	var bad: Array=World.validate(cat,w)
	if not ok(tag+": legal fixture",bad.is_empty(),bad): return false
	var dir := fresh(tag); DirAccess.make_dir_recursive_absolute(dir)
	var store_=WorldStore.new(cat,dir); store_.open()
	var committed: Dictionary=store_.commit(w); store_.close()
	if not ok(tag+": actual initial commit",committed["ok"]): return false
	await mount(dir,win,pct,true,theme_)
	sv.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	eq(tag+": actual ready session",m.session.state,"ready")
	return m.session.state=="ready"


func ui_key(code: Key,shift: bool=false) -> void:
	serial+=1
	m.session.observe_event(cur,"D1/key-"+str(serial))
	var before := {"focus":_nav_focus_key(sv.gui_get_focus_owner()),"t":m.session.world["t"],"trace":m.session.request_trace.size()}
	for pressed in [true,false]:
		var e := InputEventKey.new()
		e.keycode=code; e.physical_keycode=code; e.pressed=pressed; e.shift_pressed=shift
		sv.push_input(e,true)
	await frames(2)
	key_records.append({"keycode":code,"shift":shift,"down_up":true,"before":before,"after":{"focus":_nav_focus_key(sv.gui_get_focus_owner()),"t":m.session.world["t"],"trace":m.session.request_trace.size()}})


func settle(page_: String,t: int) -> bool:
	var stop: int=Time.get_ticks_msec()+5000
	while Time.get_ticks_msec()<stop:
		var p=m.information
		var ready: bool=p.visible and p.page==page_ and not p._dirty and p.state_label.text.contains("当前配置 t=%d " % t)
		if page_=="operations":
			ready=ready and p.market_text.text.contains("已发布配置 t=%d " % t) and p.operations_text.text.contains("当前全局账户")
			for k in p.operation_buttons: ready=ready and not p.operation_buttons[k].text in ["priority","paused","auto_maint"]
		elif page_=="region":
			ready=ready and p._region_left==0
			for f in cat.field_order: ready=ready and not p.region_cards[f]["details"].text.is_empty()
		elif page_=="research":
			for n in cat.node_order: ready=ready and p.research_cards[n]["button"].text.begins_with("阶段") and not p.research_cards[n]["info"].text.is_empty()
		else: ready=ready and not p.selection_notice.text.is_empty() and not p.device_detail.text.is_empty()
		if ready: await frames(3); return true
		await process_frame
	return ok("real refresh completed "+page_+" at "+str(t),false,{"state":m.information.state_label.text,"page":m.information.page})


func shot(tag: String) -> Dictionary:
	await RenderingServer.frame_post_draw
	var image: Image=sv.get_texture().get_image()
	var path: String=screens.path_join(tag+".png")
	eq("PNG "+tag,image.save_png(path),OK)
	return {"path":path,"sha256":FileAccess.get_sha256(path),"size":image.get_size()}


func market_snapshot() -> Dictionary:
	var p=m.information
	return {"published_t":m.session.world["t"],"checkpoint_t":m.session.ckpt_t,"pending_t":m.session.pending.get("t"),
		"job_candidate_t":m.session._job_w.get("t"),"state":m.session.state,"world":m.session.world.duplicate(true),
		"view":m.session.observation_view("F01"),"market_text":p.market_text.text,"history_text":p.operations_text.text,
		"state_text":p.state_label.text,"geometry":p.market_text.get_global_rect(),"viewport":sv.size,"scroll_clip":p.scroll.get_global_rect(),
		"theme":m.view.art_theme,"wall_clock":wall_ms,"monotonic_clock":mono_us,"real_usec":Time.get_ticks_usec()}


func check_market(expected: Dictionary) -> void:
	var text_: String=m.information.market_text.text
	ok("published market source T",text_.contains("已发布配置 t=%d " % int(expected["t"])),text_)
	for line in expected["lines"]: ok("market field "+line,text_.contains(line),text_)
	ok("remaining positive",int(expected["remaining_s"])>0)
	var v: Dictionary=m.session.observation_view("F01")
	var h=v["latest_step"]
	if h!=null:
		eq("history interval source",h["t_begin"],int(expected["t"])-1)
		eq("history old phase",h["phase"],int(expected["history"]["phase"]))
		for i in 3:
			eq("history independent price "+str(i),h["metrics"]["price_mC"][i],str(int(expected["history"]["price_mC"][i])))
			eq("history income never repriced "+str(i),h["metrics"]["class_income_uC"][i],str(int(h["metrics"]["class_sold"][i])*int(expected["history"]["price_mC"][i])))
		ok("history explicitly distinct",m.information.operations_text.text.contains("历史实绩") and m.information.operations_text.text.contains("历史固定价"))


func boundaries() -> void:
	cur="G1 boundaries"
	for b_ in oracle["boundaries"]:
		var b: int=int(b_)
		if not await mount_world("g1-"+str(b),display_world(b-2)): return
		m._open_information("operations")
		for delta in [-1,0,1]:
			var t: int=b+delta
			var before: Dictionary=m.session.world.duplicate(true)
			m.session._online_tick()
			eq("one real step published at "+str(t),m.session.world["t"],t)
			if not await settle("operations",t): return
			var expected: Dictionary={}
			for p in oracle["points"]:
				if int(p["t"])==t: expected=p; break
			check_market(expected)
			var actual := market_snapshot()
			var picture := await shot("boundary-%d-%d" % [b,delta])
			boundary_records.append({"boundary":b,"delta":delta,"expected":expected,"before":before,"actual":actual,"screenshot":picture})
	eq("eighteen real publications",boundary_records.size(),18)
	done.append(cur)


func market_guards() -> void:
	cur="G1 guards"
	var w: Dictionary=display_world(178)
	World.device(w,1)["life_ms"]=2000
	if not await mount_world("g1-candidate",w): return
	m._open_information("operations"); m.session._online_tick()
	if not await settle("operations",179): return
	var before := market_snapshot()
	m.theme_fixed="night"; m._apply_theme()
	await create_timer(1.1).timeout
	var unchanged := market_snapshot()
	eq("same T theme/wall wait market unchanged",unchanged["market_text"],before["market_text"])
	eq("same T theme/wall wait history unchanged",unchanged["history_text"],before["history_text"])
	eq("same T no business step",m.session.world,before["world"])
	m.session.store.fault={"write":true}
	m.session._online_tick()
	eq("real expiry save failure HALTED",m.session.state,"halted")
	eq("candidate T not published",m.session.world["t"],179)
	eq("real candidate reaches boundary",m.session.pending.get("t"),180)
	if not await settle("operations",179): return
	var halted := market_snapshot()
	ok("market stays old phase until publication",halted["market_text"].contains("当前时段：早高峰") and halted["market_text"].contains("还有 1 经营秒"))
	var frozen: Dictionary=m.session.pending.duplicate(true)
	m.session.store.fault={}
	wall_ms=int(frozen["wall_consumed_ms"])+2000
	m._on_retry()
	var accepted := {"state":m.session.state,"published_t":m.session.world["t"],"pending":m.session.pending.duplicate(true)}
	var pumps := 0
	while m.session.state=="recovering" and pumps<10000:
		await process_frame; pumps+=1
	eq("real retry/recovery publishes final trusted T",m.session.world["t"],182)
	if m.recovery_results.visible: await ui_key(KEY_ESCAPE)
	if not await settle("operations",182): return
	var recovered := market_snapshot()
	ok("recovered market uses trusted T",recovered["market_text"].contains("t=182 ") and recovered["market_text"].contains("当前时段：上午") and recovered["market_text"].contains("还有 178 经营秒"))
	# Adopted v0.2.1 §6.3: recovery ends a segment; never count recovery as online.
	eq("recovery aggregate separate from online window",recovered["view"]["window60"]["n"],0)
	eq("recovery global online buckets empty",recovered["view"]["window60"]["global_n"],0)
	ok("real recovery summary retained",recovered["view"]["recovery_summary"]!=null)
	var summary: Dictionary=recovered["view"]["recovery_summary"]
	eq("recovery real interval begin",summary["t_begin"],180)
	eq("recovery real interval end",summary["t_end"],182)
	eq("recovery real seconds",summary["simulated_ticks"],2)
	eq("recovery field real seconds",summary["field_ticks"]["F01"],2)
	ok("recovery complete and committed",summary["complete"] and summary["committed_t"]==182)
	eq("latest recovery source is explicit",recovered["view"]["latest_step"]["source"],"recovery")
	var picture := await shot("candidate-recovered")
	m.session._online_tick()
	if not await settle("operations",183): return
	var next_online := market_snapshot()
	eq("next real online step starts n one",next_online["view"]["window60"]["n"],1)
	eq("next real online source",next_online["view"]["latest_step"]["source"],"online")
	guard_records.append({"before":before,"same_t_theme_wait":unchanged,"halted":halted,"frozen_candidate":frozen,"retry_accept":accepted,"pumps":pumps,"recovered":recovered,"next_online":next_online,"screenshot":picture})
	done.append(cur)


# D-C01: legal display fixtures; no D-C02 transactions or D-C03 full suite.

func rich_seed() -> Dictionary:
	var w: Dictionary=display_world(179)
	w["coins_uC"]=str(World.MONEY_ABS); w["rp_uRP"]=str(World.MONEY_ABS)
	w["researched"]=MakeSave.closure(cat,cat.node_order)
	for fid in cat.field_order:
		if fid!="F01": w=Cmd.enable_field(cat,w,fid)["world"]
	for eid in cat.fields["F01"]["expansions"]: w=Cmd.buy_expansion(cat,w,"F01",eid)["world"]
	var field: Dictionary=cat.fields["F01"]
	for y in field["h"]:
		for x in field["w"]:
			if w["devices"].size()>=66: break
			if Cmd.placement_reasons(cat,w,"F01","C1",x,y,0).is_empty(): w=Cmd.build(cat,w,"F01","C1",x,y,0)["world"]
	for rec in w["fields"]: rec["paused"]=true
	# Explicit maximum legal display fixture, not claimed as earned money.
	w["coins_uC"]=str(World.MONEY_ABS); w["rp_uRP"]=str(World.MONEY_ABS)
	return w


func rect_data(r: Rect2) -> Dictionary:
	return {"x":r.position.x,"y":r.position.y,"w":r.size.x,"h":r.size.y}


func in_clip(c: Control) -> bool:
	return c.is_visible_in_tree() and Rect2(Vector2.ZERO,Vector2(sv.size)).encloses(c.get_global_rect()) and m.information.scroll.get_global_rect().encloses(c.get_global_rect())


func controls(node: Node,out: Array) -> void:
	if node is Control and not node.is_visible_in_tree(): return
	if node is Label or node is Button:
		out.append({"path":str(node.get_path()),"class":node.get_class(),"text":node.text,"geometry":rect_data(node.get_global_rect()),
			"focus":node.has_focus(),"focus_mode":node.focus_mode,"disabled":node.disabled if node is BaseButton else null,
			"tooltip":node.tooltip_text,"in_scroll_clip":in_clip(node)})
	for child in node.get_children(): controls(child,out)


func page_record() -> Dictionary:
	var p=m.information
	var rows: Array=[]; controls(p.panels[p.page],rows)
	var re := RegEx.new(); re.compile("当前配置 t=([0-9]+)")
	var matched=re.search(p.state_label.text)
	var source_t: int=-1 if matched==null else matched.get_string(1).to_int()
	eq("actual rendered source T",source_t,m.session.world["t"])
	for row in rows:
		ok("no horizontal overflow "+row["path"],row["geometry"]["x"]>=-0.5 and row["geometry"]["x"]+row["geometry"]["w"]<=sv.size.x+0.5,row["geometry"])
	return {"page":p.page,"field":p.field_id,"published_t":m.session.world["t"],"source_t":source_t,
		"state_text":p.state_label.text,"message":p.message.text,"viewport":sv.size,"ui_percent":m.ui_pct,
		"actual_ui_percent":m.ui_pct,"typography_scale":m.ui_scale,"map_zoom_percent":m.view.basis.zoom_pct(),
		"theme":m.view.art_theme,"scroll":p.scroll.scroll_vertical,"scroll_clip":rect_data(p.scroll.get_global_rect()),
		"content_geometry":rect_data(p.page_box.get_global_rect()),"controls":rows,"focus":_nav_focus_key(sv.gui_get_focus_owner()),
		"market_text":p.market_text.text if p.page=="operations" else null,"view":m.session.observation_view(p.field_id,p.device_id)}


func wheel(down: bool) -> void:
	var pos: Vector2=m.information.scroll.get_global_rect().get_center()
	var motion := InputEventMouseMotion.new(); motion.position=pos; motion.global_position=pos
	sv.push_input(motion,true)
	var ev := InputEventMouseButton.new()
	ev.position=pos; ev.global_position=pos; ev.button_index=MOUSE_BUTTON_WHEEL_DOWN if down else MOUSE_BUTTON_WHEEL_UP
	ev.pressed=true; ev.factor=1.0
	sv.push_input(ev,true)
	await frames(2)


func scroll_visible(c: Control) -> bool:
	var p=m.information
	for i in 300:
		if in_clip(c): return true
		var old: int=p.scroll.scroll_vertical
		await wheel(c.get_global_rect().position.y>=p.scroll.get_global_rect().position.y)
		if p.scroll.scroll_vertical==old: break
	return ok("required action scroll reachable "+str(c.get_path()),false,rect_data(c.get_global_rect()))


func tab_to(c: Control) -> bool:
	for i in 240:
		if sv.gui_get_focus_owner()==c:
			if not await scroll_visible(c): return false
			ok("required action actual focus "+str(c.get_path()),c.has_focus() and in_clip(c))
			return true
		await ui_key(KEY_TAB)
	return ok("required action Tab reachable "+str(c.get_path()),false,_nav_focus_key(sv.gui_get_focus_owner()))


func open_page(index: int) -> void:
	for i in index+1: await ui_key(KEY_TAB)
	eq("actual source entry",sv.gui_get_focus_owner(),m.information_buttons[NAV_PAGES[index]])
	await ui_key(KEY_ENTER)


func sweep(tag: String) -> Array:
	var p=m.information
	var records: Array=[]
	records.append({"page":page_record(),"screenshot":await shot(tag+"-scroll-0")})
	var last: int=p.scroll.scroll_vertical
	var picture_y: int=last
	var limit: int=600
	while limit>0:
		limit-=1
		var old: int=p.scroll.scroll_vertical
		await wheel(true)
		var now_: int=p.scroll.scroll_vertical
		if now_==old: break
		ok("scroll moves without a viewport gap",now_-old<=p.scroll.size.y,{"before":old,"after":now_,"clip_h":p.scroll.size.y})
		last=now_
		if now_-picture_y>=p.scroll.size.y*0.55:
			records.append({"page":page_record(),"screenshot":await shot(tag+"-scroll-"+str(now_))})
			picture_y=now_
	if picture_y!=last: records.append({"page":page_record(),"screenshot":await shot(tag+"-scroll-"+str(last))})
	var bar=p.scroll.get_v_scroll_bar()
	ok("real wheel reaches body bottom",absf(float(p.scroll.scroll_vertical)-maxf(0,bar.max_value-bar.page))<=2,{"scroll":p.scroll.scroll_vertical,"max":bar.max_value,"page":bar.page})
	ok("bounded scroll sweep completed",limit>0)
	return records


func return_focus(index: int) -> Dictionary:
	var p=m.information
	if p.visible: await ui_key(KEY_ESCAPE)
	ok("page closes",not p.visible)
	eq("Esc/action restores source entry",sv.gui_get_focus_owner(),m.information_buttons[NAV_PAGES[index]])
	for i in 4-index: await ui_key(KEY_TAB)
	ok("continuous return to real map focus",m.view.has_focus())
	return {"focus":_nav_focus_key(sv.gui_get_focus_owner()),"field":m.fid,"map":_nav_map_identity(),"t":m.session.world["t"]}


func content_case(tag: String,w: Dictionary,index: int,win: Vector2i,pct: int,theme_: String,blocked: bool) -> void:
	# The inherited real-arrow helper binds events with nav_case, not cur.
	nav_case="D-C01/"+tag
	if not await mount_world(tag,w,win,pct,theme_): return
	if not blocked:
		m.session._online_tick()
		eq("matrix real step publishes 180",m.session.world["t"],180)
		# Real arrows/Enter select #1 before the information entry.
		await _nav_cursor_to(Vector2i(2,3)); await ui_key(KEY_ENTER)
	var baseline: Dictionary=m.session.world.duplicate(true)
	await open_page(index)
	if not await settle(NAV_PAGES[index],180): return
	var p=m.information
	var top := page_record()
	if index==0:
		eq("six actual cards",p.region_cards.size(),6)
		for f in cat.field_order:
			ok("Chinese region details "+f,p.region_cards[f]["details"].text.contains("扩建顺序"))
	elif index==1:
		var expected: Dictionary=oracle["matrix"].duplicate(true)
		expected["history"]=oracle["points"][1]["history"]
		check_market(expected)
		ok("market snapshot completely visible at top",in_clip(p.market_text),rect_data(p.market_text.get_global_rect()))
		ok("operations actual Chinese body",p.operations_text.text.contains("最近一经营秒") and p.operations_text.text.contains("历史固定价") and p.operations_text.text.contains("维护后净现金"))
		ok("long maximum legal amount rendered",p.operations_text.text.contains("4611686018427.387904"),p.operations_text.text)
	elif index==2:
		eq("all sixteen actual nodes",p.research_cards.size(),16)
		for n in cat.node_order: ok("Chinese research label "+n,p.research_cards[n]["button"].text.contains(cat.nodes[n]["name"]))
	else:
		eq("dense 66-device list",p._list_count,66)
		eq("first page bounded at 64",p.device_buttons.size(),64)
		ok("Chinese selected device details",p.device_detail.text.contains("#1 风力发电机") and p.device_detail.text.contains("维修条件"))  # R9g14b3: player name, no kind code
	var scrolling: Array=await sweep(tag)
	var target: Control
	if index==0: target=p.region_cards["F06"]["button"]
	elif index==1: target=p.panels["operations"].find_child("EventsLatest",true,false)
	elif index==2: target=p.research_cards["T5-02"]["button"]
	else: target=p.panels["devices"].find_child("Next",true,false)
	var actions: Array=[]
	if blocked:
		var text_: String=p.region_cards["F06"]["details"].text if index==0 else p.research_cards["T5-02"]["info"].text
		if index==0:
			ok("multiple independent region reasons visible",text_.contains("科技未解锁："+cat.fields["F06"]["unlock"]) and text_.contains("金币不足"),text_)
		else:
			ok("multiple independent research reasons visible",text_.contains("需先研究 T5-00") and text_.contains("研究点不足，还差 9000 研究点"),text_)
		if index==0:
			if await tab_to(target): await ui_key(KEY_ENTER)
			ok("blocked action shows reasons without confirmation",not p.confirmation.visible and not p.message.text.is_empty(),p.message.text)
		else:
			ok("blocked research explains disabled action",target.disabled)
			await scroll_visible(p.research_cards["T5-02"]["info"])
	else:
		if index==3:
			for k in p.device_actions:
				var button: Button=p.device_actions[k]
				if not button.visible: continue
				await scroll_visible(button)
				if not button.disabled: await tab_to(button)
				actions.append({"key":k,"text":button.text,"disabled":button.disabled,"geometry":rect_data(button.get_global_rect()),"in_clip":in_clip(button),"focus":button.has_focus()})
			ok("generator action controls accounted",actions.size()==6)
		if await tab_to(target): await ui_key(KEY_ENTER)
		if index==0: ok("actual last card enters F06",not p.visible and m.fid=="F06")
		elif index==1:
			if not await settle("operations",180): return
			ok("real latest-events read action",p.event_cursor==null and not p.event_text.text.is_empty())
		elif index==2: ok("last researched node browse action",p.message.text.contains("T5-02") and p.message.text.contains("已研究"))
		else:
			if not await settle("devices",180): return
			eq("real next page",p._page_index,1)
			eq("second page two stable IDs",p.device_buttons.size(),2)
			var last_id: int=p.device_buttons.keys().back()
			if await tab_to(p.device_buttons[last_id]): await ui_key(KEY_ENTER)
			if not await settle("devices",180): return
			eq("actual last ID chosen",p.device_id,last_id)
	var after: Dictionary={} if not p.visible else page_record()
	var final_shot := await shot(tag+"-action")
	eq("content/read actions never change world",m.session.world,baseline)
	var returned: Dictionary=await return_focus(index)
	body_records.append({"tag":tag,"blocked":blocked,"source_t":180,"top":top,"scrolling":scrolling,"actions":actions,"after":after,
		"action_screenshot":final_shot,"returned":returned,"baseline_world":baseline,"world_unchanged":m.session.world==baseline,"trace_rows":m.session.request_trace.size()})


func content_matrix() -> void:
	cur="D-C01"
	var rich: Dictionary=rich_seed()
	var blocked: Dictionary=display_world(180); blocked["coins_uC"]="0"; blocked["rp_uRP"]="0"
	World.field_rec(blocked,"F01")["paused"]=true
	for win in WINDOWS:
		for pct in SCALES:
			for theme_ in ["day","night"]:
				var tag: String="%dx%d-%d-%s" % [win.x,win.y,pct,theme_]
				for index in 4:
					await content_case(tag+"-"+NAV_PAGES[index],rich.duplicate(true),index,win,pct,theme_,false)
				for index in [0,2]:
					await content_case(tag+"-blocked-"+NAV_PAGES[index],blocked.duplicate(true),index,win,pct,theme_,true)
	eq("twelve combinations times six body variants",body_records.size(),72)
	done.append(cur)
