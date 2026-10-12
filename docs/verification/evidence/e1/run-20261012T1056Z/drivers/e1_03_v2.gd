extends SceneTree
# E1-03 selection / focus sequence driver (T2: package pck + editor engine 4.7.2, synthetic
# input through Viewport.push_input; not the template binary, not a human).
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

func run()->void:
	root.size=Vector2i(1280,720)
	ui=load("res://p5.tscn").instantiate();root.add_child(ui)
	await process_frame
	ui.set_process(false)
	vdir=ui.session.store.directory
	freeze()
	# Deep operations run in the day theme (checklist §4). Session-only override, not saved.
	ui.set_theme_pref("day")
	# The real OS cursor stays outside the window; log any real WM enter/exit so a cleared
	# hover can be attributed. Let window activation settle before synthetic input starts.
	root.mouse_entered.connect(func():print("E1WM mouse_entered steps=",steps.size()," real=",root.get_mouse_position()))
	root.mouse_exited.connect(func():print("E1WM mouse_exited steps=",steps.size()," real=",root.get_mouse_position()))
	for i in range(30):await process_frame
	freeze()
	root.notification(Window.NOTIFICATION_WM_MOUSE_ENTER)
	# Fixture (documented): make field B activatable and give enough coins for the layout.
	var g=ui.game();g.eligible_b=true;g.core.coins=2000000
	check("fixture_checkpoint",ui.session.checkpoint())
	fixture={"injected":{"game.eligible_b":true,"game.core.coins":2000000},"save_sha_after":FileAccess.get_sha256(vdir.path_join("save.json")),"revision":ui.session.store.revision}
	print("E1FIXTURE ",JSON.stringify(fixture))
	ui.sig="";ui.refresh();await frames()
	# Activate field B with the real region button, enter it, build one g1 at B1 via the build bar.
	click(ui.region.card_btn[1]);await frames()
	check("field_b_active",bool(ui.game().active_b))
	click(ui.region.card_btn[1]);await frames()
	check("entered_field_b",ui.page_name=="field" and ui.field==1)
	click(ui.build_btns["g1"]);click(ui.map.cell(1,0));await frames()
	key(KEY_ESCAPE);await frames()
	click(ui.back_btn);await frames()
	click(ui.region.card_btn[0]);await frames()
	check("entered_field_a",ui.page_name=="field" and ui.field==0)
	click(ui.build_btns["g1"]);click(ui.map.cell(1,1));click(ui.map.cell(3,1))
	click(ui.build_btns["seller"]);click(ui.map.cell(0,0))
	key(KEY_ESCAPE);await frames()
	var a_id:=bid(1,1);var b_id:=bid(3,1)
	check("built_layout",a_id>0 and b_id>0 and bid(0,0)>0 and ui.build_kind=="","a=%d b=%d"%[a_id,b_id])
	var s0:=snap("S0_layout_ready")
	var base_rects:=rects()
	await shot("e1_03_s0")

	# 1 pointer select B2
	click(ui.map.cell(1,1));await frames()
	var s1:=snap("S1_pointer_select_B2")
	check("s1_selected",s1.selected==a_id and s1.focus=="Cell_1_1")
	check("s1_no_command",s1.event_id==s0.event_id and s1.revision==s0.revision)
	# 2/3 keyboard focus only (two Right presses), selection must stay on B2
	key(KEY_RIGHT);await frames()
	var s2:=snap("S2_key_right_C2")
	check("s2_focus_only",s2.focus=="Cell_2_1" and s2.selected==a_id and s2.detail==s1.detail)
	key(KEY_RIGHT);await frames()
	var s3:=snap("S3_key_right_D2_device")
	check("s3_focus_device_not_selected",s3.focus=="Cell_3_1" and s3.selected==a_id and s3.detail==s1.detail)
	check("s3_no_command",s3.event_id==s0.event_id and s3.revision==s0.revision)
	await shot("e1_03_s3_focus_vs_selected")
	# 4 hover a third cell (E3, locked column)
	move_to(ui.map.cell(4,2));await frames()
	var s4:=snap("S4_hover_E3")
	check("s4_hover",s4.hover=="Cell_4_2" and s4.focus=="Cell_3_1" and s4.selected==a_id)
	check("s4_no_command",s4.event_id==s0.event_id and s4.revision==s0.revision)
	# 5 refresh: 17 model seconds -> both g1 overheat
	tick(17);await frames()
	var s5:=snap("S5_refresh_overheat")
	check("s5_keep",s5.selected==a_id and s5.focus=="Cell_3_1" and s5.hover=="Cell_4_2")
	check("s5_overheat_label",s5.state.begins_with("超温") and s5.alert_title.contains("超温"),s5.state)
	check("s5_rects_stable",rects()==base_rects)
	await shot("e1_03_s5_selected_focus_overheat")
	# 6 refresh until heat_broken
	var guard:=0
	while View.find(ui.game(),0,a_id).damage!="heat_broken" and guard<80:tick(1);guard+=1
	await frames()
	var s6:=snap("S6_refresh_heat_broken")
	check("s6_keep",s6.selected==a_id and s6.focus=="Cell_3_1" and s6.hover=="Cell_4_2")
	check("s6_heat_broken",s6.state=="热损坏 · 须手动确认维修" and s6.alert_title.contains("热损坏"),s6.state)
	check("s6_rects_stable",rects()==base_rects)
	await shot("e1_03_s6_heat_broken")
	# 7 heat repair: open, cancel (no command)
	click(ui.detail.repair);await frames()
	var s7:=snap("S7_repair_dialog_open")
	check("s7_dialog",s7.confirm_visible and s7.confirm_title=="确认热损坏维修")
	await shot("e1_03_s7_heat_repair_dialog")
	click(ui.confirmation.get_cancel_button());await frames()
	var s7b:=snap("S7b_repair_cancel")
	check("s7b_cancel_no_command",not s7b.confirm_visible and s7b.event_id==s6.event_id and s7b.revision==s6.revision and s7b.coins==s6.coins and s7b.repairs.is_empty())
	check("s7b_keep",s7b.selected==a_id)
	# 8 open again and confirm once
	click(ui.detail.repair);await frames()
	var ok_btn:Button=ui.confirmation.get_ok_button()
	click(ok_btn);await frames()
	var s8:=snap("S8_repair_confirm")
	check("s8_once",s8.event_id==s6.event_id+1 and s8.revision==s6.revision+1 and s8.coins==s6.coins-50000,"ev %d->%d rev %d->%d coins %d->%d"%[s6.event_id,s8.event_id,s6.revision,s8.revision,s6.coins,s8.coins])
	check("s8_repair_10",s8.repairs.has(str(a_id)) and int(s8.repairs[str(a_id)].left)==10 and s8.rep.begins_with("剩余 10 / 10 秒"),s8.rep)
	check("s8_residual_heat_risk",s8.risk.contains("残热超温"),s8.risk)
	check("s8_keep",s8.selected==a_id)
	# a second click on the now-disabled repair button must not start anything
	click(ui.detail.repair);await frames()
	var s8b:=snap("S8b_repair_button_again")
	check("s8b_no_second",not s8b.confirm_visible and s8b.event_id==s8.event_id and s8b.coins==s8.coins and ui.detail.repair.disabled)
	await shot("e1_03_s8_repairing_residual_heat")
	# 9 countdown points (pointer back on E3 first: clicking side buttons moved it)
	move_to(ui.map.cell(4,2));await frames()
	tick(3);await frames()
	var s9:=snap("S9_countdown_7")
	check("s9_left7",s9.rep.begins_with("剩余 7 / 10 秒") and s9.selected==a_id and s9.focus==s8b.focus and s9.hover=="Cell_4_2",s9.rep)
	check("s9_rects_stable",rects()==base_rects)
	tick(4);await frames()
	var s9b:=snap("S9b_countdown_3")
	check("s9b_left3",s9b.rep.begins_with("剩余 3 / 10 秒") and s9b.selected==a_id,s9b.rep)
	await shot("e1_03_s9_countdown")
	# 10 switch field during the repair (back -> region -> field B)
	click(ui.back_btn);await frames()
	click(ui.region.card_btn[1]);await frames()
	var s10:=snap("S10_switch_to_field_B")
	check("s10_selection_cleared",s10.field==1 and s10.selected==-1 and s10.detail.begins_with("未选择设备"))
	check("s10_other_field_alert",s10.alert_text.contains("另一场地"),s10.alert_text)
	tick(1);await frames()
	var s10b:=snap("S10b_tick_on_B")
	check("s10b_repair_continues",int(s10b.repairs[str(a_id)].left)==2)
	await shot("e1_03_s10_field_b")
	# 11 back to A, re-select B2, finish the repair
	click(ui.back_btn);await frames()
	click(ui.region.card_btn[0]);await frames()
	var s11:=snap("S11_back_to_A")
	check("s11_no_stale_selection",s11.field==0 and s11.selected==-1)
	click(ui.map.cell(1,1));await frames()
	tick(2);await frames()
	var s11b:=snap("S11b_repair_done")
	var a=View.find(ui.game(),0,a_id)
	check("s11b_done_paused",s11b.repairs.is_empty() and a.damage=="none" and int(a.durability)>=280 and a.paused==true,a)
	check("s11b_still_hot_risk",s11b.state.begins_with("超温 · 已暂停"),s11b.state)
	check("s11b_selected_focus_same",s11b.selected==a_id and s11b.focus=="Cell_1_1")
	await shot("e1_03_s11_repair_done_paused")
	# 12 keyboard select D2 (Right x2 + Enter), then remove it via the detail button
	key(KEY_RIGHT);key(KEY_RIGHT);await frames()
	var s12a:=snap("S12a_focus_D2")
	check("s12a_focus_only",s12a.focus=="Cell_3_1" and s12a.selected==a_id)
	key(KEY_ENTER);await frames()
	var s12b:=snap("S12b_enter_selects_D2")
	check("s12b_enter_selects",s12b.selected==b_id and s12b.event_id==s12a.event_id)
	click(ui.detail.remove);await frames()
	var s12c:=snap("S12c_remove_selected")
	check("s12c_removed_once",s12c.event_id==s12b.event_id+1 and s12c.revision==s12b.revision+1 and bid(3,1)==-1)
	check("s12c_selection_reset",s12c.selected==-1 and s12c.detail.begins_with("未选择设备"))
	check("s12c_rects_stable",rects()==base_rects)
	await shot("e1_03_s12_removed")
	var out:={"case":"E1-03","fixture":fixture,"steps":steps,"fails":fails,"window":root.size,"final_transform":str(root.get_final_transform()),
		"theme":ui.th.mode,"theme_pref":ui.theme_pref}
	var f:=FileAccess.open(vdir.path_join("e1_03_steps.json"),FileAccess.WRITE);f.store_string(JSON.stringify(out,"\t"));f.close()
	print("E1RESULT case=E1-03 fails=",fails)
	ui.session.checkpoint()
	quit(0 if fails==0 else 1)
