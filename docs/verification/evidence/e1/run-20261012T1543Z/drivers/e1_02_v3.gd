extends SceneTree
# E1-02 v3 (E1 fix recheck: F1/F2/F10). Lines 5-103 are the shared helper block of run-20261012T1056Z
# drivers, copied unchanged; the case body follows (T2: synthetic input, not the template binary, not a human).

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

# ==== E1-02 v3: same flow as e1_02_v2.gd, re-measured for the fix ====
# Changed vs v2 (only these):
# - side_measure: the alert card is no longer inside the side scroll; "alert in view" now means the
#   card is fully inside the visible scroller area at the current scroll, has its full minimum
#   height (F1) and does not overlap the side column or the footer.
# - same(): unchanged and still includes mode_label (F2: the hint line may not move when it shows a
#   flash in another font variation).
# - F10: right after the 重试保存 click (before the settlement is pumped) the build-bar line, the
#   footer and the status line may no longer say 尚未保存.
# - M7 adds 1920x1080 at content scale 1.5 (logical 1280x720).
const Growth=preload("res://src/p4_model.gd")
const Base=preload("res://src/p1_model.gd")
var meas:={}
var masks:={}

# v3 change: the alert card now sits below the side scroll in the same right column (F1), so in
# the wide layout the side scroll's own height shrinks by design when the card grows. The fixed
# region is the column (side scroll + gap + card); its split is reported in each check's detail
# ("side_split") instead of being compared.
func side_column()->Rect2:
	var r:Rect2=ui.side_scroll.get_global_rect()
	if ui.alert_box.visible and not ui.compact:r=r.merge(ui.alert_box.get_global_rect())
	return r
func header_rects()->Array:
	var r:=[]
	for n in [ui.header,ui.coins_label,ui.research_label,ui.round_label,ui.title_label,ui.map,null,ui.build_bar,ui.footer,ui.mode_label]:
		r.append(side_column() if n==null else n.get_global_rect())
	return r
const HDR_NAMES:=["header","coins_label","research_label","round_label","title_label","map","side_column","build_bar","footer","mode_label"]
func same(name:String,r0:Array,h0:Array,extra_ok:bool=true,detail="")->void:
	var r:=rects();var h:=header_rects();var diff:=[]
	for i in range(mini(r.size(),r0.size())):
		if r[i]!=r0[i]:diff.append(["cell",i,r4(r0[i]),r4(r[i])])
	if r.size()!=r0.size():diff.append(["cell_count",r0.size(),r.size()])
	for i in range(h.size()):
		if h[i]!=h0[i]:diff.append([HDR_NAMES[i],r4(h0[i]),r4(h[i])])
	var foot:={"save_label":r4(ui.save_label.get_global_rect()),"notice":r4(ui.notice.get_global_rect()),"save_text":ui.save_label.text,"notice_text":ui.notice.text,
		"mode_text":ui.mode_label.text,"mode_variation":ui.mode_label.theme_type_variation}
	var split:={"side_scroll":r4(ui.side_scroll.get_global_rect()),"alert_box":r4(ui.alert_box.get_global_rect()) if ui.alert_box.visible else [],
		"side_need":ui.side.get_combined_minimum_size().y,"side_inner_vbar":ui.side_scroll.get_v_scroll_bar().visible}
	check(name,diff.is_empty() and extra_ok,{"diff":diff,"detail":detail,"footer_text_slots":foot,"side_split":split})

func r4(r:Rect2)->Array:return [r.position.x,r.position.y,r.size.x,r.size.y]

func side_measure(name:String)->Dictionary:
	await frames()
	var sv:Rect2=ui.side_scroll.get_global_rect();var sc:Rect2=ui.scroller.get_global_rect()
	var view:=Rect2(Vector2.ZERO,ui.get_viewport_rect().size).intersection(sc)
	var ab:Rect2=ui.alert_box.get_global_rect();var fr:Rect2=ui.footer.get_global_rect()
	var av:bool=ui.alert_box.visible;var amin:float=ui.alert_box.get_combined_minimum_size().y
	var d:={"window":[root.size.x,root.size.y],"scale":root.content_scale_factor,"compact":ui.compact,"page":ui.side_page,"selected":ui.selected,
		"need":ui.side.get_combined_minimum_size().y,"have":ui.side_scroll.size.y,"vbar":ui.side_scroll.get_v_scroll_bar().visible,
		"alert_visible":av,"alert_rect":r4(ab),"side_rect":r4(sv),"scroller_view":r4(view),"outer_scroll":ui.scroller.scroll_vertical,
		"alert_in_view":view.grow(0.5).encloses(ab) if av else true,
		"alert_self_clip_px":maxf(0.0,amin-ab.size.y) if av else 0.0,
		"alert_overlap_side_px":maxf(0.0,sv.end.y-ab.position.y) if av else 0.0,
		"alert_overlap_footer_px":maxf(0.0,ab.end.y-fr.position.y) if av else 0.0,
		"alert_lines":ui.alert_text.text.split("\n") if av else [],
		"risk":ui.detail.risk.text if ui.detail.risk.visible else "",
		"risk_in_view":sv.encloses(ui.detail.risk.get_global_rect()) if ui.detail.risk.is_visible_in_tree() else true,
		"rep_text":ui.detail.rep_text.text if ui.detail.rep_text.is_visible_in_tree() else "",
		"mode_label":ui.mode_label.text,"save_label":ui.save_label.text,"strip_visible":ui.status_strip.visible,"strip_save":ui.strip_save.text}
	d["alert_ok"]=bool(d.alert_in_view) and d.alert_self_clip_px<=0.5 and d.alert_overlap_side_px<=0.5 and d.alert_overlap_footer_px<=0.5
	meas[name]=d;print("E1MEAS ",name," ",JSON.stringify(d))
	await shot("e1_02_"+name)
	return d
func alert_detail(d:Dictionary)->Dictionary:
	return {"alert_rect":d.alert_rect,"scroller_view":d.scroller_view,"self_clip":d.alert_self_clip_px,"overlap_side":d.alert_overlap_side_px,"overlap_footer":d.alert_overlap_footer_px,"need":d.need,"have":d.have}

func mask_check(label:String,g:Dictionary)->Dictionary:
	var res:={}
	for fi in [0,1]:
		var counts:={"open":0,"locked":0,"blocked":0};var mism:=[];var visible:=0
		for y in range(View.rows(fi)):
			for x in range(6):
				var m:String=View.mask(g,fi,x,y);counts[m]+=1
				var probe:Dictionary=ui.session.state.duplicate(true);probe.game=g.duplicate(true);probe.game.core.coins=Base.LIMIT
				var keep:=[]
				for b in probe.game.core.fields[fi].buildings:
					if not(int(b.x)==x and int(b.y)==y):keep.append(b)
				probe.game.core.fields[fi].buildings=keep
				var r:Dictionary=Growth.command(probe,{"action":"build","kind":"cooler","x":x,"y":y,"field":fi})
				if bool(r.ok)!=(m=="open"):mism.append([x,y,m,r.get("reason","")])
		res[["A","B"][fi]]={"cells":View.rows(fi)*6,"counts":counts,"buildable":counts.open,"mask_vs_model_mismatch":mism}
	masks[label]=res;print("E1MASK ",label," ",JSON.stringify(res))
	return res

func run()->void:
	await boot(1280,720)
	inject({"game.eligible_b":true,"game.core.coins":3000000},func(g):g.eligible_b=true;g.core.coins=3000000)
	click(ui.region.card_btn[1]);await frames()
	click(ui.region.card_btn[1]);await frames()
	build_at("g1",[[1,0]]);await frames()
	var b_cells:=0
	for c in ui.map.cells:if c.visible:b_cells+=1
	click(ui.back_btn);await frames();click(ui.region.card_btn[0]);await frames()
	var a_cells:=0
	for c in ui.map.cells:if c.visible:a_cells+=1
	build_at("g1",[[1,1],[3,1],[0,2]]);build_at("cooler",[[0,3]]);build_at("seller",[[0,0]]);await frames()
	var m0:=mask_check("unexpanded",ui.game())
	var gx:Dictionary=ui.game().duplicate(true);gx.expanded=true
	var m1:=mask_check("expanded_probe",gx)
	check("mask_A24",a_cells==24 and m0.A.cells==24 and m0.A.counts.open==16 and m0.A.counts.locked==8 and m1.A.counts.open==24,{"a_cells":a_cells,"un":m0.A.counts,"ex":m1.A.counts})
	check("mask_B32",b_cells==36 and m0.B.counts.open==32 and m0.B.counts.blocked==4 and m1.B.counts.open==32,{"b_cells":b_cells,"counts":m0.B.counts})
	check("mask_matches_model",m0.A.mask_vs_model_mismatch.is_empty() and m0.B.mask_vs_model_mismatch.is_empty() and m1.A.mask_vs_model_mismatch.is_empty() and m1.B.mask_vs_model_mismatch.is_empty())
	var r0:=rects();var h0:=header_rects()
	snap("T0_layout");await shot("e1_02_t0")
	inject({"game.core.coins":Base.LIMIT,"game.core.research":Base.LIMIT},func(g):g.core.coins=Base.LIMIT;g.core.research=Base.LIMIT)
	await frames()
	var font:Font=ui.coins_label.get_theme_font("font");var fs:int=ui.coins_label.get_theme_font_size("font_size")
	var need_w:float=font.get_string_size(ui.coins_label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x
	var rf:Font=ui.research_label.get_theme_font("font");var rfs:int=ui.research_label.get_theme_font_size("font_size")
	var rneed:float=rf.get_string_size(ui.research_label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,rfs).x
	check("long_amount_text",ui.coins_label.text=="1,000,000,000.00" and ui.research_label.text=="1,000,000,000.00",ui.coins_label.text)
	check("long_amount_fits",need_w<=ui.coins_label.size.x and rneed<=ui.research_label.size.x,[need_w,ui.coins_label.size.x,rneed,ui.research_label.size.x])
	same("long_amount_no_shift",r0,h0)
	snap("T1_long_amounts");await shot("e1_02_t1_long_amounts")
	tick(17);await frames()
	same("refresh_overheat_no_shift",r0,h0)
	var guard:=0
	while View.building_at(ui.game(),0,1,1).damage!="heat_broken" and guard<80:tick(1);guard+=1
	await frames()
	click(ui.map.cell(1,1));await frames()
	snap("T2_heat_broken_selected")
	var mh:=await side_measure("M1_heat_broken_selected_1280")
	check("M1_alert_in_view",mh.alert_ok,alert_detail(mh))
	click(ui.detail.repair);await frames();click(ui.confirmation.get_ok_button());await frames()
	var mr:=await side_measure("M2_heat_repair_residual_1280")
	check("M2_alert_in_view",mr.alert_ok,alert_detail(mr))
	check("M2_risk_in_view",mr.risk_in_view)
	same("countdown_no_shift_10",r0,h0)
	tick(3);await frames()
	same("countdown_no_shift_7",r0,h0,ui.detail.rep_text.text.begins_with("剩余 7 / 10 秒"),ui.detail.rep_text.text)
	snap("T3_countdown_7")
	click(ui.build_btns["g1"]);click(ui.map.cell(3,1));await frames()
	var flash:String=ui.mode_label.text
	same("notice_flash_no_shift",r0,h0,flash!="" and ui.mode_label.theme_type_variation=="DangerTitle",flash)
	await shot("e1_02_notice_flash")
	key(KEY_ESCAPE);await frames()
	ui.choose(true);await frames()
	check("picker_chinese",ui.picker.visible and ui.picker.title=="导出经营存档" and ui.picker.ok_button_text=="保存文件",[ui.picker.title,ui.picker.ok_button_text])
	ui.picker.hide();ui.picker.file_selected.emit(vdir.path_join("refused.json"));await frames()
	same("notice_dialog_no_shift",r0,h0,ui.info_dialog.visible and ui.info_dialog.title=="导出失败",ui.info_dialog.dialog_text)
	await shot("e1_02_notice_export_refused")
	click(ui.info_dialog.get_ok_button());await frames()
	var outside:=vdir.get_base_dir().path_join("e1_02_export.json")
	ui.choose(true);await frames();ui.picker.hide();ui.picker.file_selected.emit(outside);await frames()
	same("notice_export_ok_no_shift",r0,h0,ui.info_dialog.visible and ui.info_dialog.title=="已导出最后确认快照" and ui.notice.text=="已导出最后确认快照",ui.notice.text)
	await shot("e1_02_notice_export_ok")
	click(ui.info_dialog.get_ok_button());await frames()
	guard=0
	while View.building_at(ui.game(),0,0,2).damage!="normal_expired" and guard<400:tick(1);guard+=1
	await frames()
	click(ui.map.cell(0,2));await frames()
	var me:=await side_measure("M3_expired_selected_1280")
	check("M3_alert_in_view",me.alert_ok,alert_detail(me))
	click(ui.detail.repair);await frames();click(ui.confirmation.get_ok_button());await frames()
	var mn:=await side_measure("M4_normal_repair_1280")
	check("M4_alert_in_view",mn.alert_ok,alert_detail(mn))
	same("expiry_repair_no_shift",r0,h0)
	ui.session.configure_failure("write")
	build_at("cooler",[[2,2]]);await frames()
	var mb:=await side_measure("M5_halted_1280")
	check("M5_halted_first",ui.session.halted and mb.alert_lines.size()>0 and ui.alert_title.text=="△ 尚未保存",ui.alert_title.text)
	check("M5_alert_in_view",mb.alert_ok,alert_detail(mb))
	check("M5_flash_says_unsaved",ui.mode_label.text.begins_with("尚未保存") and ui.save_label.text.begins_with("尚未保存"),[ui.mode_label.text,ui.save_label.text])
	same("halted_no_shift",r0,h0)
	ui.session.configure_failure("")
	click(ui.save_btn);ui.refresh();await frames(1)
	# F10: the 尚未保存 flash raised by the failed write is gone as soon as the retry has saved,
	# also while the retry's settlement is still running (no sig reset, no pump, no expiry wait).
	var f10:={"halted":ui.session.halted,"settling":not ui.session.settlement.is_empty(),"mode_label":ui.mode_label.text,"flash":ui.flash_text,
		"flash_ms_left":ui.flash_until-Time.get_ticks_msec(),"save_label":ui.save_label.text,"notice":ui.notice.text,"alert_title":ui.alert_title.text if ui.alert_box.visible else ""}
	print("E1F10 ",JSON.stringify(f10))
	check("F10_retry_clears_unsaved_text",not ui.session.halted and ui.mode_label.text.find("尚未保存")<0 and ui.save_label.text.begins_with("已保存") and ui.notice.text.find("尚未保存")<0 and String(f10.alert_title).find("尚未保存")<0,f10)
	check("F10_flash_not_just_expired",int(f10.flash_ms_left)>0,f10.flash_ms_left)
	# ...without hiding the heat risk that is still real (D2 heat_broken, B2 residual overheat).
	var live:Array=ui.current_alerts()
	check("F10_real_heat_risk_still_shown",not live.is_empty() and ui.alert_box.visible and ui.alert_title.text=="△ "+String(live[0].title) and String(live[0].title).find("热")>=0,
		{"alert_title":f10.alert_title,"live":live.map(func(a):return a.title)})
	await shot("e1_02_F10_after_retry")
	guard=0
	while not ui.session.settlement.is_empty() and guard<1000:ui.session.pump_settlement();guard+=1
	freeze();ui.sig="";ui.refresh();await frames()
	check("retry_cleared",not ui.session.halted)
	ui.set_side_page("ops")
	var mo:=await side_measure("M6_ops_page_1280")
	check("M6_alert_in_view",mo.alert_ok,alert_detail(mo))
	ui.set_side_page("device")
	click(ui.map.cell(1,1));await frames()
	root.size=Vector2i(1920,1080);await frames(4)
	var r19:=rects()
	var m19:=await side_measure("M7_heat_repair_or_after_1920")
	check("M7_alert_in_view",m19.alert_ok,alert_detail(m19))
	tick(2);await frames()
	check("refresh_no_shift_1920",rects()==r19)
	# 1920x1080 at content scale 1.5 = logical 1280x720 (programmatic, not a real HiDPI client area).
	root.content_scale_factor=1.5;await frames(4);ui.sig="";ui.refresh();await frames(2)
	var m15:=await side_measure("M7b_1920_scale150")
	check("M7b_1920_150_alert_in_view_or_reachable",m15.alert_ok or (m15.compact and m15.alert_self_clip_px<=0.5 and m15.alert_overlap_side_px<=0.5 and m15.alert_overlap_footer_px<=0.5),alert_detail(m15))
	check("M7b_1920_150_strip_shown_when_compact",(not m15.compact) or (m15.strip_visible and String(m15.strip_save).begins_with("已保存")),[m15.compact,m15.strip_visible,m15.strip_save])
	root.content_scale_factor=1.0
	root.size=Vector2i(1280,720);await frames(4);ui.sig="";ui.refresh();await frames(2)
	same("back_1280_same_rects",r0,h0)
	finish("E1-02",{"measure":meas,"masks":masks,"cell_rects_1280":r0.map(func(r):return r4(r)),"cell_rects_1920":r19.map(func(r):return r4(r))})
