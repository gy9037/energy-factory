extends SceneTree
# E1-04 v1 driver: states/repair/auto-maint at 1280x720 day. T2 tier.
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
var rec:={}
func sha(p:String)->String:return FileAccess.get_sha256(p) if FileAccess.file_exists(p) else ""
func disk()->Dictionary:
	var g=ui.game()
	return {"save":sha(vdir.path_join("save.json")),"revision":int(ui.session.store.revision),"event_id":int(ui.session.state.event_id),
		"ticks":int(g.core.ticks),"coins":int(g.core.coins),"research":int(g.core.research),"repairs":g.repairs.duplicate(true),"halted":ui.session.halted}
func dev(x:int,y:int)->Dictionary:return View.building_at(ui.game(),0,x,y)
func st(x:int,y:int)->Dictionary:
	var b:=dev(x,y);var s:=View.status(ui.game(),0,b)
	return {"id":int(b.id),"damage":b.damage,"dur":int(b.durability),"heat":int(b.heat),"paused":b.paused,"label":s.label,"tl":s.tl,
		"detail":s.detail,"risk":s.risk,"tooltip":ui.map.cell(x,y).tooltip_text,"repair":View.repair_info(ui.game(),0,b)}
func produced()->int:return int(ui.game().core.fields[0].flow.get("produced",0))
func sel(x:int,y:int)->void:click(ui.map.cell(x,y))
func alerts()->Array:
	var out:=[]
	for a in ui.current_alerts():out.append({"title":a.title,"text":a.text,"short":a.get("short","")})
	return out
func has_alert(title:String)->bool:
	for a in ui.current_alerts():
		if a.title==title:return true
	return false
func panel()->Dictionary:
	return {"name":ui.detail.name.text,"state":ui.detail.state.text,"risk":ui.detail.risk.text if ui.detail.risk.visible else "",
		"rep_text":ui.detail.rep_text.text if ui.detail.rep_text.visible else "","rep_bar":[ui.detail.rep.value,ui.detail.rep.max_value] if ui.detail.rep.visible else [],
		"repair_btn":ui.detail.repair.text,"repair_disabled":ui.detail.repair.disabled,"pause_btn":ui.detail.pause.text,
		"alert_title":ui.alert_title.text if ui.alert_box.visible else "","alert_text":ui.alert_text.text if ui.alert_box.visible else ""}

func press(b:Button)->void:
	ui.side_scroll.ensure_control_visible(b);await frames()
	rec.get_or_add("press_log",[]).append({"text":b.text,"disabled":b.disabled,"visible":b.is_visible_in_tree(),"rect":str(b.get_global_rect()),"scroll":ui.side_scroll.get_global_rect().encloses(b.get_global_rect())})
	click(b);await frames()

func run()->void:
	await boot(1280,720)
	ui.enter_field(0);await frames()
	inject({"game.core.coins":2000000},func(g):g.core.coins=2000000)
	await frames()
	# Legal UI builds. H = g1 B1 without any adjacent cooler (natural overheat -> heat_broken);
	# N1 = g1 D1 + cooler D2, N2 = g1 A3 + cooler B3 (natural normal wear -> normal_expired at 300 s).
	build_at("seller",[[0,0]]);build_at("g1",[[1,0],[3,0],[0,2]]);build_at("cooler",[[3,1],[1,2]]);await frames()
	var built:=[]
	for c in ui.game().core.fields[0].buildings:built.append([c.kind,int(c.x),int(c.y),int(c.id)])
	rec.setup={"built":built,"disk":disk()}
	check("setup_built_by_ui",built.size()==6 and dev(1,0).kind=="g1" and dev(3,0).kind=="g1" and dev(0,2).kind=="g1",built)
	var hid:int=int(dev(1,0).id);var n1:int=int(dev(3,0).id);var n2:int=int(dev(0,2).id)
	tick(1);await frames()
	# ---- pause / resume (N1) ----
	sel(3,0);await frames()
	var p0:=disk();var prod0:=produced();var dur0:int=int(dev(3,0).durability)
	await press(ui.detail.pause)
	var p1:=disk()
	tick(2);await frames()
	var sp:=st(3,0);var pp:=panel()
	rec.pause={"before":p0,"after":p1,"status":sp,"panel":pp,"produced_before":prod0,"produced_paused":produced(),"dur_at_pause":dur0}
	check("pause_command_once",p1.event_id==p0.event_id+1 and p1.revision==p0.revision+1,rec.pause)
	check("pause_state_text",sp.paused and sp.label=="暂停" and pp.state=="发电暂停（残热与冷却照常）" and pp.pause_btn=="恢复发电",rec.pause)
	check("pause_stops_output_and_wear",prod0==30000 and produced()==20000 and sp.dur==dur0,rec.pause)
	snap("P1_paused")
	await shot("e1_04_paused")
	var q0:=disk()
	await press(ui.detail.pause)
	var q1:=disk()
	rec.resume={"before":q0,"after":q1,"status":st(3,0)}
	check("resume_command_once",q1.event_id==q0.event_id+1 and q1.revision==q0.revision+1 and not dev(3,0).paused and st(3,0).label=="",rec.resume)
	# ---- overheat keeps generating (H) ----
	var g0:=0
	while int(dev(1,0).heat)<=View.OVERHEAT and g0<40:tick(1);g0+=1
	sel(1,0);await frames()
	var o0:=st(1,0);var oc0:=disk();var op:=panel()
	tick(1);await frames()
	var o1:=st(1,0);var oc1:=disk()
	rec.overheat={"ticks_to_overheat":g0,"before":o0,"after":o1,"panel":op,"produced":produced(),"coins":[oc0.coins,oc1.coins],"event_id":[oc0.event_id,oc1.event_id],"alerts":alerts()}
	check("overheat_label_detail_alert",o0.label=="超温" and op.state=="超温 · 仍在发电并快速损耗" and has_alert("超温"),rec.overheat)
	check("overheat_does_not_stop_generation",not o1.paused and o1.damage=="none" and produced()==30000 and oc1.coins>oc0.coins and o1.dur==o0.dur-11 and o1.heat>o0.heat,rec.overheat)
	snap("P2_overheat")
	await shot("e1_04_overheat")
	# ---- heat broken (H) ----
	var g1n:=0
	while dev(1,0).damage=="none" and g1n<60:tick(1);g1n+=1
	await frames()
	var hb:=st(1,0);var hp:=panel()
	rec.heat_broken={"ticks":g1n,"status":hb,"panel":hp,"alerts":alerts()}
	check("heat_broken_state",hb.damage=="heat_broken" and hb.label=="热损坏" and hp.state=="热损坏 · 须手动确认维修" and hp.repair_btn=="热损坏维修…" and has_alert("热损坏"),rec.heat_broken)
	check("heat_broken_cost_rule",hp.rep_text=="维修：花费 %s 金币 · 预计 10 秒 · 完成后保持暂停"%View.money(50000),hp.rep_text)
	snap("P3_heat_broken")
	await shot("e1_04_heat_broken")
	# ---- natural normal expiry (N1, N2), auto maintenance still locked ----
	tick(240)
	var g2n:=0
	while (dev(3,0).damage=="none" or dev(0,2).damage=="none") and g2n<80:tick(1);g2n+=1
	sel(3,0);await frames()
	var e1:=st(3,0);var e2:=st(0,2);var ep:=panel()
	rec.expired={"extra_ticks":g2n,"ticks":int(ui.game().core.ticks),"n1":e1,"n2":e2,"panel":ep,"alerts":alerts(),"aid":int(ui.game().aid),"bankrupt":ui.game().bankrupt}
	var exp_alert:=false
	for a in alerts():
		if a.title=="寿命耗尽" and a.text.find("停止发电，维修后恢复")>=0:exp_alert=true
	check("expired_short_label_only",e1.damage=="normal_expired" and e2.damage=="normal_expired" and e1.label=="已耗尽" and e2.label=="已耗尽",rec.expired)
	check("expired_full_detail",ep.state=="寿命耗尽 · 维修后恢复" and e1.tooltip.find("寿命耗尽 · 维修后恢复")>=0 and exp_alert,rec.expired)
	check("expired_cost_rule",ep.rep_text=="维修：花费 %s 金币 · 预计 5 秒"%View.money(20000) and int(ui.game().aid)==0 and not ui.game().bankrupt,ep.rep_text)
	snap("P4_expired")
	await shot("e1_04_expired")
	# ---- normal repair N1: cancel, confirm, two countdown points, completion ----
	var r0:=disk()
	await press(ui.detail.repair)
	var nd:={"visible":ui.confirmation.visible,"title":ui.confirmation.title,"text":ui.confirmation.dialog_text,"ok":ui.confirmation.get_ok_button().text}
	await shot("e1_04_normal_repair_dialog")
	click(ui.confirmation.get_cancel_button());await frames()
	var r1:=disk()
	rec.normal_cancel={"dialog":nd,"before":r0,"after":r1}
	check("normal_repair_dialog_rule",nd.visible and nd.title=="确认付费维修" and nd.text=="维修场地A基础机组将花费%s金币，预计5秒。"%View.money(20000) and nd.ok=="确认维修",nd)
	check("normal_repair_cancel_no_effect",not ui.confirmation.visible and r1.event_id==r0.event_id and r1.revision==r0.revision and r1.coins==r0.coins and r1.repairs.is_empty() and r1.save==r0.save,rec.normal_cancel)
	await press(ui.detail.repair);click(ui.confirmation.get_ok_button());await frames()
	var r2:=disk()
	rec.normal_confirm={"before":r1,"after":r2,"status":st(3,0),"panel":panel()}
	check("normal_repair_confirm_once",r2.event_id==r1.event_id+1 and r2.revision==r1.revision+1 and r1.coins-r2.coins==20000 and r2.repairs.size()==1 and int(r2.repairs[str(n1)].left)==5 and not bool(r2.repairs[str(n1)].hot),rec.normal_confirm)
	var npts:=[]
	for n in [1,2]:
		tick(n);await frames()
		var s:=st(3,0)
		npts.append({"left":int(s.repair.left),"total":int(s.repair.total),"label":s.label,"panel":panel(),"tooltip":s.tooltip,"ticks":int(ui.game().core.ticks)})
		if n==1:await shot("e1_04_normal_repair_progress")
	rec.normal_points=npts
	check("normal_repair_countdown_points",npts[0].left==4 and npts[1].left==2 and npts[0].label=="维修中" and npts[0].panel.rep_text.begins_with("剩余 4 / 5 秒") and npts[1].panel.rep_text.begins_with("剩余 2 / 5 秒") and npts[0].panel.rep_text.find("完成后恢复发电")>=0 and npts[0].tooltip.find("剩余 4 / 5 秒")>=0,npts)
	var gN:=0
	while ui.game().repairs.has(str(n1)) and gN<10:tick(1);gN+=1
	await frames()
	var nd2:=st(3,0)
	rec.normal_done={"ticks":gN,"status":nd2,"panel":panel()}
	check("normal_repair_completes_and_resumes",gN==2 and nd2.damage=="none" and nd2.dur==300 and not nd2.paused and nd2.label=="",rec.normal_done)
	snap("P5_normal_done")
	await shot("e1_04_normal_repair_done")
	# ---- auto maintenance: repairs normal expiry (N2), never heat damage (H) ----
	inject({"game.core.research":60000},func(g):g.core.research=60000)
	ui.set_side_page("ops");await frames()
	var a0:=disk()
	await press(ui.ops.tech_auto)
	var a1:=disk()
	await press(ui.ops.auto)
	var a2:=disk()
	rec.auto_enable={"before":a0,"unlock":a1,"enable":a2,"auto_btn":ui.ops.auto.text,"tech_btn":ui.ops.tech_auto.text}
	check("auto_unlock_enable_once_each",a1.event_id==a0.event_id+1 and a2.event_id==a1.event_id+1 and a2.revision==a0.revision+2 and ui.game().expired.has("auto_unlocked") and bool(ui.game().auto[0]) and ui.ops.auto.text=="自动维护：开",rec.auto_enable)
	await shot("e1_04_auto_on")
	tick(1);await frames()
	var am:=disk()
	check("auto_repairs_normal_expired",am.repairs.has(str(n2)) and not bool(am.repairs[str(n2)].hot) and not am.repairs.has(str(hid)),am.repairs)
	tick(3);sel(1,0);await frames()
	var am2:=disk();var hb2:=st(1,0);var hp2:=panel()
	rec.auto_skip={"after_1":am,"after_4":am2,"h":hb2,"panel":hp2}
	check("auto_does_not_repair_heat_broken",not am2.repairs.has(str(hid)) and hb2.damage=="heat_broken" and hb2.label=="热损坏" and am2.coins>=50000 and hp2.rep_text.find("自动维护")<0,rec.auto_skip)
	snap("P6_auto_skips_heat")
	await shot("e1_04_auto_skips_heat")
	# ---- heat repair H: cooler first, cancel, confirm, two countdown points, completion keeps paused ----
	build_at("cooler",[[1,1]]);await frames()
	sel(1,0);await frames()
	var h0:=disk()
	await press(ui.detail.repair)
	var hd:={"visible":ui.confirmation.visible,"title":ui.confirmation.title,"text":ui.confirmation.dialog_text,"ok":ui.confirmation.get_ok_button().text}
	await shot("e1_04_heat_repair_dialog")
	click(ui.confirmation.get_cancel_button());await frames()
	var h1:=disk()
	rec.heat_cancel={"dialog":hd,"before":h0,"after":h1}
	check("heat_repair_dialog_rule",hd.visible and hd.title=="确认热损坏维修" and hd.text=="需手动确认。花费%s金币，预计10秒。完成后保持暂停，请确认散热后再启动。"%View.money(50000) and hd.ok=="确认维修",hd)
	check("heat_repair_cancel_no_effect",not ui.confirmation.visible and h1.event_id==h0.event_id and h1.revision==h0.revision and h1.coins==h0.coins and not h1.repairs.has(str(hid)) and h1.save==h0.save,rec.heat_cancel)
	await press(ui.detail.repair);click(ui.confirmation.get_ok_button());await frames()
	var h2:=disk()
	rec.heat_confirm={"before":h1,"after":h2,"status":st(1,0),"panel":panel()}
	check("heat_repair_confirm_once",h2.event_id==h1.event_id+1 and h2.revision==h1.revision+1 and h1.coins-h2.coins==50000 and h2.repairs.has(str(hid)) and int(h2.repairs[str(hid)].left)==10 and bool(h2.repairs[str(hid)].hot) and dev(1,0).paused,rec.heat_confirm)
	var hpts:=[]
	for n in [1,3]:
		tick(n);await frames()
		var s:=st(1,0)
		hpts.append({"left":int(s.repair.left),"total":int(s.repair.total),"label":s.label,"heat":s.heat,"panel":panel(),"tooltip":s.tooltip,"ticks":int(ui.game().core.ticks)})
		if n==1:await shot("e1_04_heat_repair_progress")
	rec.heat_points=hpts
	check("heat_repair_countdown_points",hpts[0].left==9 and hpts[1].left==6 and hpts[0].label=="维修中" and hpts[0].panel.rep_text.begins_with("剩余 9 / 10 秒") and hpts[1].panel.rep_text.begins_with("剩余 6 / 10 秒") and hpts[0].panel.rep_text.find("完成后保持暂停，请确认散热后再启动")>=0,hpts)
	var gH:=0
	while ui.game().repairs.has(str(hid)) and gH<20:tick(1);gH+=1
	await frames()
	var hd2:=st(1,0);var hdp:=panel()
	rec.heat_done={"ticks":gH,"status":hd2,"panel":hdp}
	check("heat_repair_completes_keeps_paused",gH==6 and hd2.damage=="none" and hd2.dur==300 and hd2.paused and hdp.pause_btn=="恢复发电",rec.heat_done)
	snap("P7_heat_done")
	await shot("e1_04_heat_repair_done")
	var k0:=disk();var kd0:=st(1,0)
	tick(2);await frames()
	var k1:=disk();var kd1:=st(1,0)
	rec.heat_stays_paused={"before":kd0,"after":kd1,"event_id":[k0.event_id,k1.event_id]}
	check("heat_repaired_not_auto_resumed",kd1.paused and kd1.heat<=kd0.heat,rec.heat_stays_paused)
	var w0:=disk()
	await press(ui.detail.pause)
	var w1:=disk()
	tick(1);await frames()
	var wd:=st(1,0)
	rec.heat_manual_resume={"before":w0,"after":w1,"status":wd,"produced":produced()}
	check("heat_manual_resume_once",w1.event_id==w0.event_id+1 and w1.revision==w0.revision+1 and not wd.paused and wd.dur<300,rec.heat_manual_resume)
	snap("P8_resumed")
	finish("E1-04",{"record":rec})
