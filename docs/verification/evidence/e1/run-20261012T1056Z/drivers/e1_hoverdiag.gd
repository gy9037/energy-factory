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
	move_to(ui.map.cell(4,2))
	print("HP sync=",ui.map.hover_cell," mouse=",root.get_mouse_position())
	await process_frame
	print("HP f1=",ui.map.hover_cell," mouse=",root.get_mouse_position())
	await process_frame
	print("HP f2=",ui.map.hover_cell)
	move_to(ui.map.cell(4,2))
	print("HP again sync=",ui.map.hover_cell)
	await process_frame;await process_frame
	print("HP again f2=",ui.map.hover_cell)
	move_to(ui.map.cell(5,2));move_to(ui.map.cell(4,2))
	await process_frame;await process_frame
	print("HP via F3 f2=",ui.map.hover_cell)
	var s4:=snap("S4_hover_E3")
	check("s4_hover",s4.hover=="Cell_4_2" and s4.focus=="Cell_3_1" and s4.selected==a_id)
	check("s4_no_command",s4.event_id==s0.event_id and s4.revision==s0.revision)
	quit(0)
