extends SceneTree
# E1-CMPD targeted diagnostic for E1-CMP: (A) compact side height after a real tab click, running vs halted;
# (B) save barrier first screen after the 4 s flash expires. Helpers = e1_cmp_v1.gd minus run(). T2, not human.
const View=preload("res://src/p5_view.gd")
var ui
var steps:Array=[]
var fails:=0
var vdir:=""
var fixture:={}
func _init()->void:call_deferred("run")

func check(name:String,ok:bool,detail="")->void:
	print("E1CHK %s %s %s"%["PASS" if ok else "FAIL",name,str(detail)])
	if not ok:fails+=1
func freeze()->void:ui.session.last_mono=Time.get_ticks_msec()+100000000
func tick(n:int)->void:
	var s=ui.session;s.last_mono=0;s.advance(n*1000);freeze();ui.refresh()
func push(e:InputEvent)->void:freeze();root.push_input(e)
func click_at(p:Vector2,button:=MOUSE_BUTTON_LEFT)->void:
	var q:Vector2=root.get_final_transform()*p
	var mm:=InputEventMouseMotion.new();mm.position=q;mm.global_position=q;push(mm)
	var mb:=InputEventMouseButton.new();mb.button_index=button;mb.pressed=true;mb.position=q;mb.global_position=q;push(mb)
	var mr:InputEventMouseButton=mb.duplicate();mr.pressed=false;push(mr)
func pos_of(c:Control)->Vector2:
	var p:=c.get_global_rect().get_center()
	var w:=c.get_window()
	if w!=root:p+=Vector2(w.position)
	return p
func click(c:Control)->void:click_at(pos_of(c))
func move_to(c:Control)->void:
	var q:Vector2=root.get_final_transform()*pos_of(c)
	var mm:=InputEventMouseMotion.new();mm.position=q;mm.global_position=q;push(mm)
func key(code:int)->void:
	var k:=InputEventKey.new();k.keycode=code;k.physical_keycode=code;k.pressed=true;push(k)
	var kr:InputEventKey=k.duplicate();kr.pressed=false;push(kr)
func frames(n:int=2)->void:
	for i in range(n):await process_frame
	freeze()
func shot(name:String)->void:
	await RenderingServer.frame_post_draw
	var err:int=root.get_texture().get_image().save_png(vdir.path_join(name+".png"))
	print("E1SHOT ",name," err=",err)
func rects()->Array:
	var r:=[]
	for y in range(ui.map.rows()):
		for x in range(6):r.append(ui.map.cell(x,y).get_global_rect())
	return r
func bid(x:int,y:int)->int:
	var b=View.building_at(ui.game(),ui.field,x,y)
	return int(b.id) if not b.is_empty() else -1
func snap(label:String)->Dictionary:
	var s=ui.session;var f=root.gui_get_focus_owner()
	var g=ui.game()
	var d:={"step":label,"selected":ui.selected,"focus":str(f.name) if f!=null else "","hover":str(ui.map.hover_cell.name) if ui.map.hover_cell!=null else "",
		"event_id":int(s.state.event_id),"revision":int(s.store.revision),"ticks":int(g.core.ticks),"coins":int(g.core.coins),
		"field":ui.field,"page":ui.page_name,"halted":s.halted,"repairs":g.repairs.duplicate(true),
		"detail":ui.detail.name.text,"state":ui.detail.state.text if ui.detail.state.visible else "",
		"risk":ui.detail.risk.text if ui.detail.risk.visible else "","rep":ui.detail.rep_text.text if ui.detail.rep_text.visible else "",
		"alert_title":ui.alert_title.text if ui.alert_box.visible else "","alert_text":ui.alert_text.text if ui.alert_box.visible else "",
		"confirm_visible":ui.confirmation.visible,"confirm_title":ui.confirmation.title,"mode_label":ui.mode_label.text,
		"cells":[]}
	for b in g.core.fields[ui.field].buildings:
		var st=View.status(g,ui.field,b)
		d.cells.append({"id":int(b.id),"kind":b.kind,"x":int(b.x),"y":int(b.y),"heat":int(b.heat),"dur":int(b.durability),"damage":b.damage,"paused":b.paused,"label":st.label,"tl":st.tl})
	steps.append(d);print("E1STEP ",JSON.stringify(d))
	return d

func boot(w:int,h:int,theme:String="day")->void:
	root.size=Vector2i(w,h)
	ui=load("res://p5.tscn").instantiate();root.add_child(ui)
	await process_frame
	ui.set_process(false)
	vdir=ui.session.store.directory
	freeze()
	if theme!="":ui.set_theme_pref(theme)
	root.mouse_entered.connect(func():print("E1WM mouse_entered steps=",steps.size()," real=",root.get_mouse_position()))
	root.mouse_exited.connect(func():print("E1WM mouse_exited steps=",steps.size()," real=",root.get_mouse_position()))
	for i in range(30):await process_frame
	freeze()
	root.notification(Window.NOTIFICATION_WM_MOUSE_ENTER)
func inject(desc:Dictionary,fn:Callable)->void:
	# Documented fixture: direct in-memory edit of the independent save's state, then a real
	# checkpoint so the save on disk carries it. Recorded with the resulting save hash.
	fn.call(ui.game())
	var ok:bool=ui.session.checkpoint()
	var rec:={"desc":desc,"checkpoint":ok,"revision":int(ui.session.store.revision),"ticks":int(ui.game().core.ticks),
		"save_sha":FileAccess.get_sha256(vdir.path_join("save.json"))}
	fixture[str(fixture.size())]=rec
	print("E1FIXTURE ",JSON.stringify(rec))
	ui.sig="";ui.refresh()
func build_at(kind:String,cells:Array)->void:
	click(ui.build_btns[kind])
	for c in cells:click(ui.map.cell(c[0],c[1]))
	key(KEY_ESCAPE)
func finish(case_id:String,extra:Dictionary)->void:
	var out:={"case":case_id,"fixture":fixture,"steps":steps,"fails":fails,"window":[root.size.x,root.size.y],
		"content_scale":root.content_scale_factor,"theme":ui.th.mode,"theme_pref":ui.theme_pref}
	out.merge(extra)
	var f:=FileAccess.open(vdir.path_join(case_id.to_lower().replace("-","_")+"_result.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify(out,"\t"));f.close()
	print("E1RESULT case=",case_id," fails=",fails)
	quit(0 if fails==0 else 1)
const Growth=preload("res://src/p4_model.gd")
var meas:={}
var dlg:={}
func r4(r:Rect2)->Array:return [r.position.x,r.position.y,r.size.x,r.size.y]
func vis(c:Control,vp:Rect2)->String:
	if not c.is_visible_in_tree():return "hidden"
	var r:=c.get_global_rect()
	if vp.grow(0.5).encloses(r):return "full"
	if vp.intersects(r):return "partial"
	return "off"
func disk()->Dictionary:
	return {"save":FileAccess.get_sha256(vdir.path_join("save.json")),"revision":int(ui.session.store.revision),"event_id":int(ui.session.state.event_id),
		"ticks":int(ui.game().core.ticks),"state":JSON.stringify(ui.session.state).sha256_text(),"pending":ui.pending.duplicate(),"import_bytes":ui.import_data.size()}
func set_scale(w:int,h:int,s:float)->void:
	root.size=Vector2i(w,h);root.content_scale_factor=s
	await frames(4);ui.sig="";ui.refresh();await frames(2)

# One layout sample of the current state: first screen (outer scroll 0), section overlap,
# horizontal fit, side inner scroll, and whether each critical control can be scrolled into view.
func cmp_measure(name:String)->Dictionary:
	await frames()
	var scroll_before:int=ui.scroller.scroll_vertical
	ui.scroller.scroll_vertical=0;await frames()
	var vp:=Rect2(Vector2.ZERO,ui.get_viewport_rect().size)
	var named:={"header":ui.header,"map":ui.map,"build_bar":ui.build_bar,"mode_label":ui.mode_label,"side":ui.side_scroll,"detail_card":ui.detail_card,
		"risk":ui.detail.risk,"rep_text":ui.detail.rep_text,"repair_btn":ui.detail.repair,"alert_box":ui.alert_box,"alert_title":ui.alert_title,
		"footer":ui.footer,"save_label":ui.save_label,"save_btn":ui.save_btn}
	var first:={};var rr:={}
	for k in named:
		var c:Control=named[k];first[k]=vis(c,vp);rr[k]=r4(c.get_global_rect()) if c.is_visible_in_tree() else []
	var secs:=["header","map","build_bar","side","footer"];var overlaps:=[]
	for i in range(secs.size()):
		for j in range(i+1,secs.size()):
			var a:Control=named[secs[i]];var b:Control=named[secs[j]]
			if a.is_visible_in_tree() and b.is_visible_in_tree() and a.get_global_rect().grow(-0.5).intersects(b.get_global_rect().grow(-0.5)):overlaps.append([secs[i],secs[j]])
	var g:Dictionary=ui.game();var marks:=[]
	for b in g.core.fields[ui.field].buildings:
		var st:Dictionary=View.status(g,ui.field,b)
		if String(st.label)!="":marks.append({"cell":View.coord(int(b.x),int(b.y)),"label":st.label,"first_screen":vis(ui.map.cell(int(b.x),int(b.y)),vp)})
	var sel:Dictionary=View.find(g,ui.field,ui.selected)
	var sv:Rect2=ui.side_scroll.get_global_rect();var ab:Rect2=ui.alert_box.get_global_rect()
	var d:={"window":[root.size.x,root.size.y],"scale":root.content_scale_factor,"logical":[vp.size.x,vp.size.y],"compact":ui.compact,"theme":ui.th.mode,
		"page":ui.side_page,"scroll_before_reset":scroll_before,"first_screen":first,"rects_at_scroll0":rr,"overlaps":overlaps,
		"selected_cell":(View.coord(int(sel.x),int(sel.y))+" "+vis(ui.map.cell(int(sel.x),int(sel.y)),vp)) if not sel.is_empty() else "none",
		"map_status_marks":marks,
		"horizontal":{"vp_w":vp.size.x,"header_end":ui.header.get_global_rect().end.x,"build_bar_end":ui.build_bar.get_global_rect().end.x,"footer_end":ui.footer.get_global_rect().end.x,
			"footer_min_w":ui.footer.get_combined_minimum_size().x,"footer_w":ui.footer.size.x,"bar_min_w":ui.build_bar.get_combined_minimum_size().x,"bar_w":ui.build_bar.size.x,
			"header_min_w":ui.header.get_combined_minimum_size().x,"header_w":ui.header.size.x,"hbar":ui.scroller.get_h_scroll_bar().visible},
		"outer_vbar":ui.scroller.get_v_scroll_bar().visible,"outer_vmax":ui.scroller.get_v_scroll_bar().max_value,
		"page_min":[ui.page.custom_minimum_size.x,ui.page.custom_minimum_size.y],
		"side_need":ui.side.get_combined_minimum_size().y,"side_have":ui.side_scroll.size.y,"side_vbar":ui.side_scroll.get_v_scroll_bar().visible,
		"alert_overflow_side_px":maxf(0.0,ab.end.y-sv.end.y) if ui.alert_box.visible else 0.0,
		"alert_title":ui.alert_title.text if ui.alert_box.visible else "","alert_lines":ui.alert_text.text.split("\n") if ui.alert_box.visible else [],
		"save_label":ui.save_label.text,"mode_label":ui.mode_label.text,"risk_text":ui.detail.risk.text if ui.detail.risk.is_visible_in_tree() else ""}
	await shot("e1_cmp_"+name+"_top")
	var reach:={}
	for k in ["alert_box","risk","repair_btn","save_label","save_btn"]:
		var c:Control=named[k]
		if not c.is_visible_in_tree():reach[k]="hidden";continue
		ui.scroller.ensure_control_visible(c);await frames()
		reach[k]={"scroll":ui.scroller.scroll_vertical,"vis":vis(c,vp)}
		if k=="alert_box":await shot("e1_cmp_"+name+"_alert")
		if k=="save_label":await shot("e1_cmp_"+name+"_footer")
	ui.scroller.scroll_vertical=0;await frames()
	d["reach_by_scroll"]=reach
	meas[name]=d;print("E1MEAS ",name," ",JSON.stringify(d))
	return d

func layout_checks(name:String,d:Dictionary,want_compact:bool)->void:
	check(name+"_compact_flag",d.compact==want_compact,[d.logical,d.compact])
	check(name+"_no_section_overlap",d.overlaps.is_empty(),d.overlaps)
	var h:Dictionary=d.horizontal
	check(name+"_no_horizontal_overflow",h.header_end<=h.vp_w+0.5 and h.build_bar_end<=h.vp_w+0.5 and h.footer_end<=h.vp_w+0.5 and not h.hbar,h)
	var bad:=[]
	for k in d.reach_by_scroll:
		var v=d.reach_by_scroll[k]
		if v is Dictionary and v.vis!="full":bad.append([k,v])
	check(name+"_critical_reachable_by_scroll",bad.is_empty(),d.reach_by_scroll)
	if want_compact:check(name+"_side_no_inner_scroll",d.side_need<=d.side_have+0.5 and not d.side_vbar,[d.side_need,d.side_have])

func dlg_measure(name:String,w:AcceptDialog)->Dictionary:
	await frames(4)
	var vr:Vector2=ui.get_viewport_rect().size
	var p:Vector2i=w.position;var s:Vector2i=w.size
	var frame:=Rect2(p.x-8,p.y-ui.th.TITLE_H,s.x+16,s.y+ui.th.TITLE_H+8)
	var okr:Rect2=w.get_ok_button().get_global_rect();okr.position+=Vector2(p)
	var d:={"visible":w.visible,"title":w.title,"text":w.dialog_text,"ok_text":w.get_ok_button().text,"size":[s.x,s.y],"pos":[p.x,p.y],"frame":r4(frame),
		"viewport":[vr.x,vr.y],"scale":root.content_scale_factor,"inside_window":Rect2(Vector2.ZERO,vr).grow(0.5).encloses(frame),
		"inside_16px":Rect2(Vector2(16,16),vr-Vector2(32,32)).grow(0.5).encloses(frame),"ok_rect":r4(okr),"ok_inside":Rect2(Vector2.ZERO,vr).grow(0.5).encloses(okr)}
	if w is ConfirmationDialog:
		var cr:Rect2=(w as ConfirmationDialog).get_cancel_button().get_global_rect();cr.position+=Vector2(p)
		d["cancel_rect"]=r4(cr);d["cancel_inside"]=Rect2(Vector2.ZERO,vr).grow(0.5).encloses(cr)
	dlg[name]=d;print("E1DLG ",name," ",JSON.stringify(d))
	await shot("e1_cmp_"+name)
	return d

func dlg_checks(name:String,d:Dictionary)->void:
	check(name+"_shown",d.visible,d.title)
	check(name+"_buttons_inside_window",d.ok_inside and d.get("cancel_inside",true),[d.ok_rect,d.get("cancel_rect",[]),d.viewport])
	check(name+"_frame_inside_window",d.inside_window,[d.frame,d.viewport])

# Confirm dialog opened by a real click on its trigger (scrolled into view first), measured,
# then dismissed with a real click on 取消; nothing may change.
func confirm_case(name:String,trigger:Control)->void:
	var before:=disk()
	ui.scroller.ensure_control_visible(trigger);await frames()
	click(trigger);await frames()
	var via:="click"
	if not ui.confirmation.visible:via="click_missed"
	var d:=await dlg_measure(name,ui.confirmation)
	d["opened_via"]=via
	dlg_checks(name,d)
	if ui.confirmation.visible:click(ui.confirmation.get_cancel_button());await frames()
	var after:=disk()
	check(name+"_cancel_no_effect",not ui.confirmation.visible and after==before,{"before":before,"after":after})
	ui.scroller.scroll_vertical=0;await frames()

var diag:={}
func side_nh(label:String)->Dictionary:
	var sv:Rect2=ui.side_scroll.get_global_rect();var ab:Rect2=ui.alert_box.get_global_rect()
	var d:={"page":ui.side_page,"need":ui.side.get_combined_minimum_size().y,"have":ui.side_scroll.size.y,"inner_vbar":ui.side_scroll.get_v_scroll_bar().visible,
		"alert_clipped_px":maxf(0.0,ab.end.y-sv.end.y) if ui.alert_box.visible else 0.0,"halted":ui.session.halted,"ticks":int(ui.game().core.ticks),
		"mode_label":ui.mode_label.text,"real_ms":Time.get_ticks_msec()}
	diag[label]=d;print("E1DIAG ",label," ",JSON.stringify(d))
	return d
func fits(d:Dictionary)->bool:return d.need<=d.have+0.5 and not d.inner_vbar
# Mirrors p3_main._process while halted: no advance, refresh() every frame (early-returns on an unchanged key).
func idle_frames(n:int)->void:
	for i in range(n):
		await process_frame;freeze();ui.refresh()

func run()->void:
	await boot(1280,720)
	inject({"game.eligible_b":true,"game.core.coins":3000000},func(g):g.eligible_b=true;g.core.coins=3000000)
	click(ui.region.card_btn[1]);await frames()
	click(ui.region.card_btn[1]);await frames()
	build_at("g1",[[1,0]]);await frames()
	click(ui.back_btn);await frames();click(ui.region.card_btn[0]);await frames()
	build_at("g1",[[1,1],[3,1],[0,2]]);build_at("cooler",[[0,3]]);build_at("seller",[[0,0]]);await frames()
	tick(17);await frames()
	var guard:=0
	while View.building_at(ui.game(),0,1,1).damage!="heat_broken" and guard<80:tick(1);guard+=1
	await frames()
	click(ui.map.cell(1,1));await frames()
	click(ui.detail.repair);await frames();click(ui.confirmation.get_ok_button());await frames()
	check("M2_state_ready",not ui.game().repairs.is_empty(),ui.game().repairs)
	for sc in [1.5,1.25]:
		var tag:="%d"%int(sc*100)
		await set_scale(1280,720,sc)
		# (A) running: switch with the real tab button, idle frames, then the next business second.
		ui.scroller.ensure_control_visible(ui.side_tabs["ops"]);await frames()
		click(ui.side_tabs["ops"]);await idle_frames(30)
		var a0:=side_nh("run_%s_ops_after_30_idle_frames"%tag)
		check("run_%s_ops_side_fits_after_switch"%tag,fits(a0),a0)
		if not fits(a0):await shot("e1_cmpd_run_%s_ops_stale"%tag)
		tick(1);await frames()
		var a1:=side_nh("run_%s_ops_after_next_tick"%tag)
		check("run_%s_ops_side_fits_after_next_tick"%tag,fits(a1),a1)
		click(ui.side_tabs["device"]);await idle_frames(30)
		var a2:=side_nh("run_%s_device_after_30_idle_frames"%tag)
		check("run_%s_device_side_fits_after_switch"%tag,fits(a2),a2)
		tick(1);await frames()
		side_nh("run_%s_device_after_next_tick"%tag)
		ui.scroller.scroll_vertical=0;await frames()
	# (B) save barrier, then real time past the 4 s flash with no business time (halted).
	await set_scale(1280,720,1.5)
	ui.session.configure_failure("write")
	ui.send({"action":"build","kind":"cooler","x":2,"y":2,"field":0});await frames()
	var t0:=Time.get_ticks_msec()
	side_nh("halted_flash")
	while Time.get_ticks_msec()-t0<4600:await idle_frames(1)
	await idle_frames(4)
	check("halted_flash_expired",ui.mode_label.text.find("尚未保存")<0 and ui.session.halted,ui.mode_label.text)
	for sc in [1.5,1.25]:
		var tag:="%d"%int(sc*100)
		await set_scale(1280,720,sc)
		var mh:=await cmp_measure("M5_halted_after_flash_"+tag)
		var any_first:bool=mh.first_screen.alert_box=="full" or mh.first_screen.save_label=="full" or String(mh.mode_label).find("尚未保存")>=0
		meas["M5_halted_after_flash_"+tag]["halted_text_on_first_screen"]=any_first
		check("M5_%s_first_screen_halted_text_after_flash"%tag,any_first,{"first":mh.first_screen,"mode_label":mh.mode_label,"build_disabled":ui.build_btns["g1"].disabled,"build_tooltip":ui.build_btns["g1"].tooltip_text})
		# (A') page switch while halted: no business tick will come to re-run relayout.
		ui.scroller.ensure_control_visible(ui.side_tabs["ops"]);await frames()
		click(ui.side_tabs["ops"]);await idle_frames(90)
		var h0:=side_nh("halted_%s_ops_after_90_idle_frames"%tag)
		check("halted_%s_ops_side_fits_after_switch"%tag,fits(h0),h0)
		ui.scroller.ensure_control_visible(ui.alert_box);await frames()
		await shot("e1_cmpd_halted_%s_ops_alert"%tag)
		click(ui.side_tabs["device"]);await idle_frames(90)
		var h1:=side_nh("halted_%s_device_after_90_idle_frames"%tag)
		check("halted_%s_device_side_fits_after_switch"%tag,fits(h1),h1)
		if not fits(h1):
			ui.scroller.ensure_control_visible(ui.alert_box);await frames()
			await shot("e1_cmpd_halted_%s_device_alert"%tag)
		ui.scroller.scroll_vertical=0;await frames()
	ui.session.configure_failure("")
	await set_scale(1280,720,1.0)
	finish("E1-CMPD",{"measure":meas,"diag":diag})
