extends SceneTree
# E1-09 business barrier driver: offline settlement barrier, first aid / second hardship bankruptcy,
# restart cancel/confirm (T2: package pck + editor engine 4.7.2, synthetic input via Viewport.push_input).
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
const Base=preload("res://src/p1_model.gd")
var rec:={}
func sha(p:String)->String:return FileAccess.get_sha256(p) if FileAccess.file_exists(p) else ""
func disk()->Dictionary:
	var g=ui.game()
	return {"save":sha(vdir.path_join("save.json")),"revision":int(ui.session.store.revision),"event_id":int(ui.session.state.event_id),
		"ticks":int(g.core.ticks),"coins":int(g.core.coins),"research":int(g.core.research),"round":int(g.round),"aid":int(g.aid),"bankrupt":bool(g.bankrupt),
		"buildings":g.core.fields[0].buildings.size(),"settling":not ui.session.settlement.is_empty(),"halted":ui.session.halted}
func ok_info()->void:
	if ui.info_dialog.visible:click(ui.info_dialog.get_ok_button());await frames()
func g1()->Dictionary:return View.building_at(ui.game(),0,1,0)

func run()->void:
	# ---- pre-boot fixture: a save last confirmed 2 h ago (real store.commit with a past boundary) ----
	var dir:=""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--verification-dir="):dir=a.trim_prefix("--verification-dir=")
	var now:=int(Time.get_unix_time_from_system()*1000)
	var pre=load("res://src/p4_session.gd").new(dir)
	pre.open(now-7200000,0,false)
	pre.state.game.core.coins=1000000
	for c in [{"action":"build","kind":"seller","x":0,"y":0,"field":0},{"action":"build","kind":"g1","x":1,"y":0,"field":0},{"action":"build","kind":"cooler","x":1,"y":1,"field":0}]:
		var r:Dictionary=Growth.command(pre.state,c);pre.state=r.state
	var ok_pre:bool=pre.checkpoint()
	fixture["pre_boot"]={"desc":"p4_session.open(now-7200000) on the fresh dir, coins=1000000, build seller A1 / g1 B1 / cooler B2 via Growth.command, checkpoint (anchor 2 h in the past)",
		"checkpoint":ok_pre,"anchor":int(pre.store.anchor),"revision":int(pre.store.revision),"save_sha":sha(dir.path_join("save.json"))}
	print("E1FIXTURE ",JSON.stringify(fixture.pre_boot))
	pre=null
	await boot(1280,720)
	# ---- settlement barrier ----
	ui.sig="";ui.refresh();await frames()
	var s=ui.session
	var b0:=disk();var p0:int=int(s.settlement.get("processed",0));var steps_total:int=int(s.settlement.get("steps",0))
	rec.settle_start={"disk":b0,"processed":p0,"steps":steps_total,"busy_visible":ui.busy.visible,"busy_text":ui.busy_text.text}
	check("settlement_barrier_up",b0.settling and ui.busy.visible and steps_total>=7000,rec.settle_start)
	await shot("e1_09_settlement_start")
	var footer_dis:={}
	for i in range(ui.footer.get_child_count()):
		var c=ui.footer.get_child(i)
		if c is Button:footer_dis[c.text]=c.disabled
	rec.settle_footer=footer_dis
	click(ui.region.card_btn[0]);await frames()
	key(KEY_ENTER);key(KEY_SPACE);await frames()
	click(ui.footer.get_child(7));await frames()
	click(ui.save_btn);await frames()
	ui.send({"action":"build","kind":"g1","x":2,"y":0,"field":0});await frames()
	var b1:=disk()
	rec.settle_probe={"page":ui.page_name,"confirm_visible":ui.confirmation.visible,"flash":ui.mode_label.text,"disk":b1}
	check("settlement_blocks_input_and_commands",ui.page_name=="region" and not ui.confirmation.visible and b1.event_id==b0.event_id and b1.revision==b0.revision and b1.buildings==b0.buildings and b1.settling,rec.settle_probe)
	check("settlement_footer_gated",footer_dis.get("导出存档…",false) and footer_dis.get("导入存档…",false) and footer_dis.get("重开本轮…",false) and footer_dis.get("保存并退出",false),footer_dis)
	# Two progress points, then completion.
	var pts:=[]
	for k in range(2):
		var guard:=0;var target:int=int(s.settlement.processed)+1
		while not s.settlement.is_empty() and int(s.settlement.processed)<target and guard<50:s.pump_settlement();guard+=1
		if s.settlement.is_empty():break
		ui.sig="";ui.refresh();await frames()
		pts.append({"processed":int(s.settlement.processed),"bar":ui.busy_bar.value,"text":ui.busy_text.text})
		if k==0:await shot("e1_09_settlement_progress")
	var n:=0
	while not s.settlement.is_empty() and n<5000:s.pump_settlement();n+=1
	freeze();ui.sig="";ui.refresh();await frames()
	var b2:=disk()
	rec.settle_done={"points":pts,"disk":b2,"busy_visible":ui.busy.visible,"report":s.report}
	check("settlement_progress_points",pts.size()==2 and pts[1].processed>pts[0].processed and pts[0].processed>p0,pts)
	check("settlement_done_saved_once",not ui.busy.visible and not b2.settling and b2.revision==b0.revision+1 and not b2.halted,b2)
	# ---- first aid ----
	ui.enter_field(0);await frames()
	click(ui.map.cell(1,0));await frames()
	snap("B0_after_settlement")
	inject({"game.core.coins":0,"g1@B1":{"damage":"none","durability":2,"heat":0,"paused":false},"repairs":{}},func(g):
		g.core.coins=0;g.repairs={};g.expired.erase(str(int(View.building_at(g,0,1,0).id)))
		var b=View.building_at(g,0,1,0);b.damage="none";b.durability=2;b.heat=0;b.paused=false)
	var a0:=disk()
	var guard2:=0
	while int(ui.game().aid)==0 and not ui.game().bankrupt and guard2<20:tick(1);guard2+=1
	await frames()
	var a1:=disk()
	rec.aid={"before":a0,"after":a1,"ticks_needed":guard2,"repairs":ui.game().repairs.duplicate(true),"events":ui.game().events.slice(-3),"alert_title":ui.alert_title.text,"alert_text":ui.alert_text.text}
	check("first_aid_grants_and_repairs",a1.aid==1 and not a1.bankrupt and ui.game().repairs.has(str(int(g1().id))) and a1.coins>=0,rec.aid)
	check("aid_alert_shown",ui.alert_box.visible and (ui.alert_text.text.find("本轮救助已使用")>=0 or ui.alert_title.text.find("本轮救助已使用")>=0),[ui.alert_title.text,ui.alert_text.text])
	snap("B1_aid")
	await shot("e1_09_first_aid")
	var guard3:=0
	while not ui.game().repairs.is_empty() and guard3<20:tick(1);guard3+=1
	await frames()
	rec.aid_repair_done={"disk":disk(),"g1":g1().duplicate(true)}
	check("aid_repair_completes",g1().damage=="none" and int(g1().durability)==300,rec.aid_repair_done)
	# ---- second hardship -> bankruptcy ----
	tick(3)
	inject({"game.core.coins":0,"g1@B1":{"damage":"none","durability":2}},func(g):
		g.core.coins=0;var b=View.building_at(g,0,1,0);b.damage="none";b.durability=2;b.heat=0)
	var guard4:=0
	while not ui.game().bankrupt and guard4<20:tick(1);guard4+=1
	await frames()
	var k0:=disk()
	rec.bankrupt={"disk":k0,"ticks_needed":guard4,"alert_title":ui.alert_title.text,"alert_text":ui.alert_text.text,"alert_btn":ui.alert_btn.visible,"events":ui.game().events.slice(-3)}
	check("second_hardship_bankrupt",k0.bankrupt and k0.aid==1 and ui.alert_title.text=="△ 本轮破产" and ui.alert_btn.visible,rec.bankrupt)
	snap("B2_bankrupt")
	await shot("e1_09_bankrupt")
	# Bankrupt barrier: time frozen, commands rejected, no extra command from the UI.
	tick(5)
	click(ui.build_btns["cooler"]);await frames();click(ui.map.cell(2,0));await frames()
	var flash:String=ui.mode_label.text
	key(KEY_ESCAPE);await frames()
	click(ui.map.cell(1,0));await frames()
	click(ui.detail.repair);await frames()
	var rep_dlg:bool=ui.confirmation.visible
	if rep_dlg:click(ui.confirmation.get_cancel_button());await frames()
	ui.set_side_page("ops");await frames()
	var ops_dis:={"sale":ui.ops.sale.disabled,"research":ui.ops.research.disabled,"auto":ui.ops.auto.disabled,"field_pause":ui.ops.field_pause.disabled}
	ui.set_side_page("device");await frames()
	var k1:=disk()
	rec.bankrupt_probe={"flash":flash,"repair_disabled":ui.detail.repair.disabled,"repair_dialog":rep_dlg,"ops_disabled":ops_dis,"disk":k1}
	check("bankrupt_barrier_no_command",k1.event_id==k0.event_id and k1.ticks==k0.ticks and k1.buildings==k0.buildings and k1.coins==k0.coins and not ops_dis.values().has(false),rec.bankrupt_probe)
	# Ordinary notice must not mask the bankruptcy alert.
	ui.choose(true);await frames();ui.picker.hide();ui.picker.file_selected.emit(vdir.get_base_dir().path_join("e1_09_export_bankrupt.json"));await frames()
	await ok_info()
	check("bankrupt_notice_does_not_mask",ui.alert_title.text=="△ 本轮破产" and ui.alert_btn.visible,{"alert":ui.alert_title.text,"notice":ui.notice.text})
	await shot("e1_09_bankrupt_with_notice")
	# ---- restart: cancel then confirm (from the alert button) ----
	var kc:=disk()
	click(ui.alert_btn);await frames()
	var dlg:={"visible":ui.confirmation.visible,"title":ui.confirmation.title,"text":ui.confirmation.dialog_text,"ok":ui.confirmation.get_ok_button().text}
	await shot("e1_09_restart_dialog")
	click(ui.confirmation.get_cancel_button());await frames()
	var k2:=disk()
	check("restart_cancel_no_effect",dlg.visible and dlg.title=="确认重开本轮" and k2.event_id==kc.event_id and k2.round==1 and k2.bankrupt and k2.revision==kc.revision and k2.save==kc.save,{"dialog":dlg,"before":kc,"disk":k2})
	var research_before:int=k2.research
	click(ui.alert_btn);await frames();click(ui.confirmation.get_ok_button());await frames()
	var k3:=disk()
	rec.restart_bankrupt={"dialog":dlg,"before":k2,"after":k3}
	check("restart_confirm_once",k3.round==2 and not k3.bankrupt and k3.aid==0 and k3.buildings==0 and k3.research==research_before and k3.event_id==k2.event_id+1 and k3.revision==k2.revision+1,rec.restart_bankrupt)
	snap("B3_round2")
	await shot("e1_09_round2")
	# ---- restart from the footer in a normal round: cancel / confirm ----
	inject({"game.core.coins":1000000},func(g):g.core.coins=1000000)
	build_at("seller",[[0,0]]);await frames()
	var n0:=disk()
	click(ui.footer.get_child(7));await frames()
	click(ui.confirmation.get_cancel_button());await frames()
	var n1:=disk()
	check("footer_restart_cancel_no_effect",n1.event_id==n0.event_id and n1.round==2 and n1.buildings==1 and n1.revision==n0.revision,{"before":n0,"after":n1})
	click(ui.footer.get_child(7));await frames();click(ui.confirmation.get_ok_button());await frames()
	var n2:=disk()
	rec.restart_footer={"before":n1,"after":n2}
	check("footer_restart_confirm_once",n2.round==3 and n2.buildings==0 and n2.event_id==n1.event_id+1 and n2.revision==n1.revision+1,rec.restart_footer)
	finish("E1-09",{"record":rec})
