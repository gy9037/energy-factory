extends SceneTree
# E1-CMP r2b (round 2 batch 2, A6/A7). Copy of e1/run-20261012T1543Z/drivers/e1_cmp_v2.gd (sha256
# e4f95f3ee2497a0bdf49097a2a10a3b21b2c022abf75ef62c78035901d0baac1); v2 and its evidence are kept unchanged.
# The shared helper block (v2's lines 5-103) follows this header unchanged. Every r2b change is marked "r2b":
# - A7: outside a halt the save status must read "已保存 · HH:MM:SS" (local time of store.anchor, computed
#   here with Time.get_time_string_from_unix_time, not the product's helper), tooltip "保存版本 N"; the strip
#   text and tooltip must equal the footer's. The halted expectations are v2's, unchanged.
# - A6: tick() moves the save boundary ahead of the wall clock (synthetic time), so each 重试保存 settlement
#   in this driver reports clock_backwards and the offline result card opens. card_case() measures it
#   (inside the viewport, no line cut), checks its lines against the report, and closes it with a click on
#   知道了 (no save / revision / state change), so the later measurements and dialogs see v2's page.
# T2: synthetic input via Viewport.push_input; not the template binary, not a human.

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

# ==== E1-CMP v2: post-fix recheck of F1 / F7 / F10 in the crowded state + riskiest dialogs ====
# Same crowded state, scales and dialog set as e1_cmp_v1.gd (run-20261012T1056Z). T2: package pck +
# editor engine 4.7.2, synthetic input via Viewport.push_input; not the template binary, not a human.
# Measurement changes in v2, because the fix moved controls:
# - AlertCard is now a page child laid out below the side scroll (it was the last child inside it).
#   "Clipped" = its rect is shorter than its minimum size, it is cut by the area it is seen in, or it
#   overlaps another section; no longer "overflow of the side scroll".
# - The compact column adds StatusStrip (top alert + save status) pinned to the window bottom; the
#   outer scroller ends at the strip, so page content is judged against the scroller's rect.
# - After the retry the driver calls ui.refresh() only (what _process does every frame), without
#   the forced sig reset v1 used, so a stale flash would still be on screen.
const Growth=preload("res://src/p4_model.gd")
const SECTIONS:=["header","map","build_bar","side","alert_box","footer"]
var meas:={}
var dlg:={}
func r4(r:Rect2)->Array:return [r.position.x,r.position.y,r.size.x,r.size.y]
# Where a control can actually be seen: page content inside the outer scroller's rect, side content
# also inside the side scroll's rect; the strip and dialogs anywhere in the viewport.
func region_of(c:Control,vp:Rect2)->Rect2:
	var reg:=vp
	if ui.scroller.is_ancestor_of(c):reg=reg.intersection(ui.scroller.get_global_rect())
	if ui.side_scroll.is_ancestor_of(c):reg=reg.intersection(ui.side_scroll.get_global_rect())
	return reg
func vis(c:Control,vp:Rect2)->String:
	if not c.is_visible_in_tree():return "hidden"
	var r:=c.get_global_rect();var reg:=region_of(c,vp)
	if reg.grow(0.5).encloses(r):return "full"
	if reg.intersects(r):return "partial"
	return "off"
func disk()->Dictionary:
	return {"save":FileAccess.get_sha256(vdir.path_join("save.json")),"revision":int(ui.session.store.revision),"event_id":int(ui.session.state.event_id),
		"ticks":int(ui.game().core.ticks),"state":JSON.stringify(ui.session.state).sha256_text(),"pending":ui.pending.duplicate(),"import_bytes":ui.import_data.size()}
func set_scale(w:int,h:int,s:float)->void:
	root.size=Vector2i(w,h);root.content_scale_factor=s
	await frames(4);ui.sig="";ui.refresh();await frames(2)
func text_w(l:Label)->float:
	return l.get_theme_font("font").get_string_size(l.text,HORIZONTAL_ALIGNMENT_LEFT,-1,l.get_theme_font_size("font_size")).x
func named_controls()->Dictionary:
	return {"header":ui.header,"map":ui.map,"build_bar":ui.build_bar,"mode_label":ui.mode_label,"side":ui.side_scroll,"detail_card":ui.detail_card,
		"risk":ui.detail.risk,"rep_text":ui.detail.rep_text,"repair_btn":ui.detail.repair,"alert_box":ui.alert_box,"alert_title":ui.alert_title,
		"footer":ui.footer,"save_label":ui.save_label,"save_btn":ui.save_btn,"status_strip":ui.status_strip,"strip_alert":ui.strip_alert,"strip_save":ui.strip_save}

func cmp_measure(name:String)->Dictionary:
	await frames()
	var scroll_before:int=ui.scroller.scroll_vertical
	ui.scroller.scroll_vertical=0;ui.side_scroll.scroll_vertical=0;await frames()
	var vp:=Rect2(Vector2.ZERO,ui.get_viewport_rect().size)
	var sc:Rect2=ui.scroller.get_global_rect()
	var named:=named_controls()
	var first:={};var rr:={}
	for k in named:
		var c:Control=named[k];first[k]=vis(c,vp);rr[k]=r4(c.get_global_rect()) if c.is_visible_in_tree() else []
	var overlaps:=[]
	for i in range(SECTIONS.size()):
		for j in range(i+1,SECTIONS.size()):
			var a:Control=named[SECTIONS[i]];var b:Control=named[SECTIONS[j]]
			if a.is_visible_in_tree() and b.is_visible_in_tree() and a.get_global_rect().grow(-0.5).intersects(b.get_global_rect().grow(-0.5)):overlaps.append([SECTIONS[i],SECTIONS[j]])
	if ui.status_strip.visible and ui.status_strip.get_global_rect().grow(-0.5).intersects(sc):overlaps.append(["status_strip","scroller"])
	var g:Dictionary=ui.game();var marks:=[]
	for b in g.core.fields[ui.field].buildings:
		var st:Dictionary=View.status(g,ui.field,b)
		if String(st.label)!="":marks.append({"cell":View.coord(int(b.x),int(b.y)),"label":st.label,"first_screen":vis(ui.map.cell(int(b.x),int(b.y)),vp)})
	var sel:Dictionary=View.find(g,ui.field,ui.selected)
	var ab:Rect2=ui.alert_box.get_global_rect();var amin:float=ui.alert_box.get_combined_minimum_size().y
	var alerts:Array=ui.current_alerts()
	var d:={"window":[root.size.x,root.size.y],"scale":root.content_scale_factor,"logical":[vp.size.x,vp.size.y],"compact":ui.compact,"theme":ui.th.mode,
		"page":ui.side_page,"scroll_before_reset":scroll_before,"scroller_rect":r4(sc),"first_screen":first,"rects_at_scroll0":rr,"overlaps":overlaps,
		"selected_cell":(View.coord(int(sel.x),int(sel.y))+" "+vis(ui.map.cell(int(sel.x),int(sel.y)),vp)) if not sel.is_empty() else "none",
		"map_status_marks":marks,
		"horizontal":{"vp_w":vp.size.x,"header_end":ui.header.get_global_rect().end.x,"build_bar_end":ui.build_bar.get_global_rect().end.x,"footer_end":ui.footer.get_global_rect().end.x,
			"footer_min_w":ui.footer.get_combined_minimum_size().x,"footer_w":ui.footer.size.x,"bar_min_w":ui.build_bar.get_combined_minimum_size().x,"bar_w":ui.build_bar.size.x,
			"header_min_w":ui.header.get_combined_minimum_size().x,"header_w":ui.header.size.x,"hbar":ui.scroller.get_h_scroll_bar().visible},
		"outer_vbar":ui.scroller.get_v_scroll_bar().visible,"outer_vmax":ui.scroller.get_v_scroll_bar().max_value,
		"page_min":[ui.page.custom_minimum_size.x,ui.page.custom_minimum_size.y],
		"side_need":ui.side.get_combined_minimum_size().y,"side_have":ui.side_scroll.size.y,"side_vbar":ui.side_scroll.get_v_scroll_bar().visible,
		"alert":{"visible":ui.alert_box.visible,"rect":r4(ab),"min_h":amin,"self_clip_px":maxf(0.0,amin-ab.size.y) if ui.alert_box.visible else 0.0,
			"gap_below_side":ab.position.y-ui.side_scroll.get_global_rect().end.y if ui.alert_box.visible else 0.0,
			"title":ui.alert_title.text if ui.alert_box.visible else "","lines":ui.alert_text.text.split("\n") if ui.alert_box.visible else []},
		"strip":{"visible":ui.status_strip.visible,"rect":r4(ui.status_strip.get_global_rect()),"alert_text":ui.strip_alert.text,"alert_variation":ui.strip_alert.theme_type_variation,
			"alert_text_w":text_w(ui.strip_alert),"alert_label_w":ui.strip_alert.size.x,"alert_tooltip":ui.strip_alert.tooltip_text,
			"save_text":ui.strip_save.text,"save_variation":ui.strip_save.theme_type_variation,"save_text_w":text_w(ui.strip_save),"save_label_w":ui.strip_save.size.x,
			"save_tooltip":ui.strip_save.tooltip_text},
		"top_alert":String(alerts[0].title) if not alerts.is_empty() else "","alert_count":alerts.size(),"halted":ui.session.halted,"revision":int(ui.session.store.revision),
		"anchor":int(ui.session.store.anchor),"result_open":ui.result_open,
		"build_g1":{"disabled":ui.build_btns["g1"].disabled,"tooltip":ui.build_btns["g1"].tooltip_text},"lock_text":ui.lock_text(),
		"save_label":ui.save_label.text,"save_label_tooltip":ui.save_label.tooltip_text,"mode_label":ui.mode_label.text,"flash_text":ui.flash_text,
		"risk_text":ui.detail.risk.text if ui.detail.risk.is_visible_in_tree() else ""}
	await shot("e1_cmp_"+name+"_top")
	var reach:={}
	for k in ["alert_box","risk","repair_btn","save_label","save_btn"]:
		var c:Control=named[k]
		if not c.is_visible_in_tree():reach[k]="hidden";continue
		if ui.side_scroll.is_ancestor_of(c):ui.side_scroll.ensure_control_visible(c)
		ui.scroller.ensure_control_visible(c);await frames()
		reach[k]={"scroll":ui.scroller.scroll_vertical,"side_scroll":ui.side_scroll.scroll_vertical,"vis":vis(c,vp)}
		if k=="alert_box":await shot("e1_cmp_"+name+"_alert")
		if k=="save_label":await shot("e1_cmp_"+name+"_footer")
	# Page scrolled to its end: the strip must still be on screen (it is outside the scroller).
	ui.scroller.scroll_vertical=int(ui.scroller.get_v_scroll_bar().max_value);await frames()
	d["strip_at_page_end"]={"scroll":ui.scroller.scroll_vertical,"strip":vis(ui.status_strip,vp),"strip_alert":vis(ui.strip_alert,vp),"strip_save":vis(ui.strip_save,vp)}
	ui.scroller.scroll_vertical=0;ui.side_scroll.scroll_vertical=0;await frames()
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
	# F1: the card keeps its full minimum height and is fully visible once scrolled to.
	var reach_alert=d.reach_by_scroll.get("alert_box","hidden")
	check(name+"_F1_alert_not_clipped",not d.alert.visible or (d.alert.self_clip_px<=0.5 and reach_alert is Dictionary and reach_alert.vis=="full"),{"alert":d.alert,"reach":reach_alert})
	if want_compact:
		check(name+"_side_no_inner_scroll",d.side_need<=d.side_have+0.5 and not d.side_vbar,[d.side_need,d.side_have,d.side_vbar])
		f7_checks(name,d)
	else:
		check(name+"_no_strip_when_wide",not d.strip.visible,d.strip.visible)
		check(name+"_alert_and_save_on_first_screen",(not d.alert.visible or d.first_screen.alert_box=="full") and d.first_screen.save_label=="full",
			{"alert_box":d.first_screen.alert_box,"save_label":d.first_screen.save_label})

# F7 (A spec §3 125/150% rows; PM: a fixed status summary that is always visible).
func f7_checks(name:String,d:Dictionary)->void:
	var s:Dictionary=d.strip;var fs:Dictionary=d.first_screen
	check(name+"_F7_strip_on_first_screen",s.visible and fs.status_strip=="full" and fs.strip_alert=="full" and fs.strip_save=="full",
		{"first":[fs.status_strip,fs.strip_alert,fs.strip_save],"rect":s.rect})
	var e:Dictionary=d.strip_at_page_end
	check(name+"_F7_strip_on_screen_at_page_end",e.strip=="full" and e.strip_alert=="full" and e.strip_save=="full",e)
	var alert_ok:bool=(d.alert_count==0 and s.alert_text=="无告警") or (d.alert_count>0 and String(s.alert_text).begins_with("△ ") and String(s.alert_text).find(d.top_alert)>=0)
	check(name+"_F7_strip_shows_top_alert",alert_ok,{"strip":s.alert_text,"top_alert":d.top_alert,"count":d.alert_count})
	var save_ok:bool
	if d.halted:save_ok=s.save_text=="尚未保存 · 经营已暂停" and s.save_variation=="DangerTitle"
	# r2b (A7): time of the last confirmed save + revision in the tooltip, mirrored from the footer.
	else:save_ok=String(s.save_text)=="已保存 · "+local_hms(int(d.anchor)) and String(s.save_tooltip)=="保存版本 %d"%int(d.revision) and s.save_text==d.save_label and s.save_tooltip==d.save_label_tooltip
	check(name+"_F7_strip_shows_save_status",save_ok,{"halted":d.halted,"save":s.save_text,"variation":s.save_variation,"revision":d.revision,
		"tooltip":s.save_tooltip,"anchor_local":local_hms(int(d.anchor)),"footer":[d.save_label,d.save_label_tooltip]})

# r2b (A7): local wall-clock time of a UTC ms value, the way a player reads the system clock.
func local_hms(utc_ms:int)->String:
	var bias:=int(Time.get_time_zone_from_system().get("bias",0))*60
	return Time.get_time_string_from_unix_time(utc_ms/1000+bias)

# r2b (A6): measure the offline result card if it is up, then close it with a click on 知道了.
var cards:={}
func card_case(name:String)->void:
	ui.refresh();await frames()
	var r:Dictionary=ui.session.report
	var vp:=Rect2(Vector2.ZERO,ui.get_viewport_rect().size)
	var d:={"open":ui.result_open,"wanted":View.offline_result_wanted(r),"queued":ui.results.size(),"report":r.duplicate(true),"viewport":[vp.size.x,vp.size.y],"scale":root.content_scale_factor}
	if ui.result_open:
		var crd:Rect2=ui.busy_card.get_global_rect()
		var lines:={};var cut:=[]
		for k in ui.result_lines:
			var l:Label=ui.result_lines[k]
			if not l.is_visible_in_tree():continue
			lines[k]=l.text
			if l.get_visible_line_count()<l.get_line_count() or not crd.grow(0.5).encloses(l.get_global_rect()):cut.append(k)
		var f:=root.gui_get_focus_owner()
		d.merge({"title":ui.busy_title.text,"lines":lines,"cut":cut,"card_rect":r4(crd),"inside_window":vp.grow(0.5).encloses(crd),
			"ok_rect":r4(ui.result_ok.get_global_rect()),"ok_text":ui.result_ok.text,"focus":str(f.name) if f!=null else ""})
		await shot("e1_cmp_"+name+"_result_card")
	cards[name]=d;print("E1CARD ",name," ",JSON.stringify(d))
	check(name+"_card_follows_rule",d.open==d.wanted and d.queued<=1,{"open":d.open,"wanted":d.wanted,"queued":d.queued})
	if not ui.result_open:return
	var x:Dictionary=View.offline_result(r)
	check(name+"_card_lines_match_report",d.title=="离线结算结果" and d.lines.main==x.main and d.lines.coins==x.coins and d.lines.research==x.research and d.lines.get("notes","")=="\n".join(x.notes),{"lines":d.lines,"expected":x})
	check(name+"_card_inside_window_not_cut",d.inside_window and d.cut.is_empty() and vp.grow(0.5).encloses(ui.result_ok.get_global_rect()),{"card":d.card_rect,"cut":d.cut,"ok":d.ok_rect,"viewport":d.viewport})
	check(name+"_card_has_focus",d.focus=="ResultOk",d.focus)
	var before:=disk()
	click(ui.result_ok);await frames()
	var after:=disk()
	check(name+"_card_closed_by_click_no_save_change",not ui.result_open and not ui.busy.visible and after==before,{"open":ui.result_open,"before":before,"after":after})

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

func run()->void:
	# ---- crowded state: identical setup to E1-02 / e1_cmp_v1.gd ----
	await boot(1280,720)
	inject({"game.eligible_b":true,"game.core.coins":3000000},func(g):g.eligible_b=true;g.core.coins=3000000)
	click(ui.region.card_btn[1]);await frames()
	click(ui.region.card_btn[1]);await frames()
	build_at("g1",[[1,0]]);await frames()
	click(ui.back_btn);await frames();click(ui.region.card_btn[0]);await frames()
	build_at("g1",[[1,1],[3,1],[0,2]]);build_at("cooler",[[0,3]]);build_at("seller",[[0,0]]);await frames()
	check("setup_buildings",ui.game().core.fields[0].buildings.size()==5 and ui.game().core.fields[1].buildings.size()==1,[ui.game().core.fields[0].buildings.size(),ui.game().core.fields[1].buildings.size()])
	tick(17);await frames()
	var guard:=0
	while View.building_at(ui.game(),0,1,1).damage!="heat_broken" and guard<80:tick(1);guard+=1
	await frames()
	click(ui.map.cell(1,1));await frames()
	click(ui.detail.repair);await frames();click(ui.confirmation.get_ok_button());await frames()
	var b2:Dictionary=View.building_at(ui.game(),0,1,1)
	check("M2_state_ready",ui.game().repairs.has(str(int(b2.id))) and ui.selected==int(b2.id),{"b2":b2,"repairs":ui.game().repairs})
	snap("C0_M2_heat_repair")
	var m100:=await cmp_measure("M2_1280x720_100_device")
	layout_checks("M2_100_device",m100,false)
	ui.set_side_page("ops");await frames()
	var m100o:=await cmp_measure("M2_1280x720_100_ops")
	layout_checks("M2_100_ops",m100o,false)
	ui.set_side_page("device");await frames()
	for sc in [1.25,1.5]:
		var tag:="%d"%int(sc*100)
		await set_scale(1280,720,sc)
		var md:=await cmp_measure("M2_1280x720_"+tag+"_device")
		layout_checks("M2_"+tag+"_device",md,true)
		ui.set_side_page("ops");await frames()
		var mo:=await cmp_measure("M2_1280x720_"+tag+"_ops")
		layout_checks("M2_"+tag+"_ops",mo,true)
		ui.set_side_page("device");await frames()
	# 1920x1080 at 150% is logical 1280x720 (wide layout); programmatic viewport, not a real client area.
	await set_scale(1920,1080,1.5)
	var m19:=await cmp_measure("M2_1920x1080_150_device")
	layout_checks("M2_1920_150_device",m19,false)
	ui.set_side_page("ops");await frames()
	var m19o:=await cmp_measure("M2_1920x1080_150_ops")
	layout_checks("M2_1920_150_ops",m19o,false)
	ui.set_side_page("device");await frames()
	# Night visual recheck of the compact crowded state.
	await set_scale(1280,720,1.5)
	ui.set_theme_pref("night");await frames()
	var mn:=await cmp_measure("M2_1280x720_150_device_night")
	check("night_applied",mn.theme=="night",mn.theme)
	layout_checks("M2_150_device_night",mn,true)
	ui.set_theme_pref("day");await frames()
	# ---- save barrier (highest-priority alert) in compact ----
	ui.session.configure_failure("write")
	ui.send({"action":"build","kind":"cooler","x":2,"y":2,"field":0});await frames()
	check("halted_on",ui.session.halted,ui.save_label.text)
	for sc in [1.5,1.25]:
		var tag:="%d"%int(sc*100)
		await set_scale(1280,720,sc)
		var mh:=await cmp_measure("M5_halted_1280x720_"+tag)
		layout_checks("M5_"+tag,mh,true)
		check("M5_%s_disabled_build_tooltip_is_lock_reason"%tag,mh.build_g1.disabled and mh.build_g1.tooltip==mh.lock_text and String(mh.lock_text).begins_with("尚未保存"),mh.build_g1)
		check("M5_%s_strip_save_tooltip_has_reason"%tag,String(mh.strip.save_tooltip).begins_with("原因："),mh.strip.save_tooltip)
	# ---- retry by a real click on 重试保存 (125%), then what _process does each frame ----
	ui.session.configure_failure("")
	ui.scroller.ensure_control_visible(ui.save_btn);await frames()
	var save_text_before:String=ui.save_btn.text
	click(ui.save_btn);await frames()
	guard=0
	while not ui.session.settlement.is_empty() and guard<1000:ui.session.pump_settlement();guard+=1
	freeze();ui.refresh();await frames()
	check("M5_125_retry_by_click_clears",save_text_before=="重试保存" and not ui.session.halted,[save_text_before,ui.save_label.text])
	# F10: no "尚未保存" left on screen right after the successful retry (no 4 s wait).
	check("M5_125_retry_F10_no_stale_flash",ui.mode_label.text.find("尚未保存")<0 and ui.flash_text=="",{"mode_label":ui.mode_label.text,"flash":ui.flash_text,"save_label":ui.save_label.text})
	await card_case("M5_retry_125")   # r2b (A6)
	var mr:=await cmp_measure("M5_recovered_1280x720_125")
	layout_checks("M5r_125",mr,true)
	check("M5r_125_build_enabled_with_price_tooltip",not mr.build_g1.disabled and String(mr.build_g1.tooltip).begins_with("建造"),mr.build_g1)
	ui.scroller.scroll_vertical=0;await frames()
	# ---- F10 tight sequence at 125%: a fresh failure, then 重试保存 clicked while its 4 s flash is
	# still up (the M5 measurements above take longer than 4 s, so the check above alone could pass
	# by plain expiry). The failing command is a priority switch, switched back afterwards. ----
	var pr0:String=String(ui.game().core.fields[0].priority)
	var pr1:="research" if pr0=="sale" else "sale"
	ui.session.configure_failure("write")
	ui.send({"action":"priority","value":pr1,"field":0});await frames(1)
	var fb:={"halted":ui.session.halted,"flash":ui.flash_text,"mode_label":ui.mode_label.text,"flash_ms_left":ui.flash_until-Time.get_ticks_msec(),
		"strip_save":ui.strip_save.text,"strip_alert":ui.strip_alert.text}
	check("F10t_failure_flash_up",ui.session.halted and ui.flash_text.begins_with("尚未保存") and ui.mode_label.text==ui.flash_text and int(fb.flash_ms_left)>0,fb)
	ui.session.configure_failure("")
	ui.scroller.ensure_control_visible(ui.save_btn);await frames(1)
	click(ui.save_btn);ui.refresh();await frames(1)
	var fa:={"halted":ui.session.halted,"settling":not ui.session.settlement.is_empty(),"flash":ui.flash_text,"mode_label":ui.mode_label.text,
		"save_label":ui.save_label.text,"strip_save":ui.strip_save.text,"flash_ms_left":ui.flash_until-Time.get_ticks_msec()}
	check("F10t_retry_clears_flash_before_expiry",not ui.session.halted and ui.flash_text=="" and ui.mode_label.text.find("尚未保存")<0 and ui.strip_save.text.find("尚未保存")<0 and int(fa.flash_ms_left)>0,fa)
	await shot("e1_cmp_F10t_after_retry_125")
	guard=0
	while not ui.session.settlement.is_empty() and guard<1000:ui.session.pump_settlement();guard+=1
	freeze();ui.refresh();await frames()
	var fc:={"halted":ui.session.halted,"settling":not ui.session.settlement.is_empty(),"mode_label":ui.mode_label.text,"save_label":ui.save_label.text,"strip_save":ui.strip_save.text,"revision":int(ui.session.store.revision)}
	# r2b (A7): the settled save shows its time; the revision is in the tooltip.
	fc.merge({"anchor_local":local_hms(int(ui.session.store.anchor)),"strip_tooltip":ui.strip_save.tooltip_text})
	check("F10t_settled_saved",not ui.session.halted and ui.session.settlement.is_empty() and ui.strip_save.text=="已保存 · "+local_hms(int(ui.session.store.anchor))
		and ui.strip_save.tooltip_text=="保存版本 %d"%int(ui.session.store.revision) and ui.mode_label.text.find("尚未保存")<0,fc)
	await card_case("F10t_retry_125")   # r2b (A6)
	ui.send({"action":"priority","value":pr0,"field":0});await frames()
	check("F10t_priority_restored",String(ui.game().core.fields[0].priority)==pr0 and not ui.session.halted,[pr0,ui.game().core.fields[0].priority])
	ui.scroller.scroll_vertical=0;await frames()
	# ---- riskiest dialogs at 150% then 125%: repair (heat), restart, import replace ----
	inject({"game.core.coins":3000000},func(g):g.core.coins=3000000)
	guard=0
	var tgt:Dictionary={}
	while guard<200:
		for p in [[3,1],[0,2]]:
			var b:Dictionary=View.building_at(ui.game(),0,p[0],p[1])
			if not b.is_empty() and b.damage!="none" and not ui.game().repairs.has(str(int(b.id))):tgt=b
		if not tgt.is_empty():break
		tick(1);guard+=1
	await frames()
	check("repair_target_found",not tgt.is_empty(),{"ticks":guard,"target":tgt})
	var outside:=vdir.get_base_dir().path_join("e1_cmp_export.json")
	for sc in [1.5,1.25]:
		var tag:="%d"%int(sc*100)
		await set_scale(1280,720,sc)
		if not tgt.is_empty():
			click(ui.map.cell(int(tgt.x),int(tgt.y)));await frames()
			await confirm_case("repair_confirm_"+tag,ui.detail.repair)
		await confirm_case("restart_confirm_"+tag,ui.footer.get_child(7))
		ui.picker.current_dir=vdir.get_base_dir()
		ui.choose(true);await frames()
		var pe:=await dlg_measure("export_picker_"+tag,ui.picker)
		dlg_checks("export_picker_"+tag,pe)
		ui.picker.hide();ui.picker.file_selected.emit(outside);await frames()
		var ie:=await dlg_measure("export_info_"+tag,ui.info_dialog)
		dlg_checks("export_info_"+tag,ie)
		click(ui.info_dialog.get_ok_button());await frames()
		ui.picker.current_dir=vdir.get_base_dir()
		ui.choose(false);await frames()
		var pi:=await dlg_measure("import_picker_"+tag,ui.picker)
		dlg_checks("import_picker_"+tag,pi)
		var before:=disk()
		ui.picker.hide();ui.picker.file_selected.emit(outside);await frames()
		var di:=await dlg_measure("import_confirm_"+tag,ui.confirmation)
		dlg_checks("import_confirm_"+tag,di)
		if ui.confirmation.visible:click(ui.confirmation.get_cancel_button());await frames()
		var after:=disk()
		check("import_confirm_"+tag+"_cancel_no_effect",not ui.confirmation.visible and after==before,{"before":before,"after":after})
	await set_scale(1280,720,1.0)
	finish("E1-CMP",{"measure":meas,"dialogs":dlg,"result_cards":cards})   # r2b: + result_cards
