extends SceneTree
# E1-05B: are engine FileDialog tooltips shown in Chinese at runtime? Reads tooltip props, atr(), and the actual
# tooltip popup label after a pointer hover (injected input). T2, not human. v2: v1 parse error. v3: v2 hover raised no tooltip at all
# (embedded picker never got mouse-enter from injected input); v3 sends NOTIFICATION_VP_MOUSE_ENTER to the picker first.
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
var tip:={}
# Visible Label texts anywhere under root, internal children included (tooltip popups are internal).
func labels_visible(n:Node,acc:Array)->void:
	for c in n.get_children(true):
		if c is Label and c.is_visible_in_tree():acc.append(c.text)
		elif c is Window and not c.visible:continue
		labels_visible(c,acc)

func run()->void:
	await boot(1280,720)
	click(ui.region.card_btn[0]);await frames()
	ui.choose(true);await frames(6)
	check("picker_open",ui.picker.visible,ui.picker.title)
	check("translation_installed",TranslationServer.get_locale().begins_with("zh"),TranslationServer.get_locale())
	var btns:Array=[]
	var stack:Array=[ui.picker]
	while not stack.is_empty():
		var n:Node=stack.pop_back()
		for c in n.get_children(true):
			if c is Button:btns.append(c)
			stack.append(c)
	var props:=[]
	for b in btns:
		if b.tooltip_text!="" and b.is_visible_in_tree():
			props.append({"tooltip_text":b.tooltip_text,"atr":b.atr(b.tooltip_text),"translate":String(TranslationServer.translate(b.tooltip_text))})
	tip["props"]=props;print("E1TIP props ",JSON.stringify(props))
	var untranslated:=[]
	for p in props:
		if p.atr==p.tooltip_text:untranslated.append(p.tooltip_text)
	check("tooltip_props_all_have_zh_translation",untranslated.is_empty(),untranslated)
	await shot("e1_05b_picker_open")
	var shown:={}
	for want in ["Go to previous folder.","Refresh files.","Toggle the visibility of hidden files."]:
		var target:Button=null
		for b in btns:
			if b.tooltip_text==want and b.is_visible_in_tree():target=b
		if target==null:
			check("hover_target_found "+want,false,"not visible");continue
		# Park the pointer on a neutral spot, then hover the button and wait past the tooltip delay.
		click_at(Vector2(640,700));await frames(4)
		var before:=[];labels_visible(root,before)
		# v3: injected input does not raise the embedded picker's mouse-enter; send it the way Window does.
		ui.picker.notification(Node.NOTIFICATION_VP_MOUSE_ENTER);await frames()
		move_to(target);await frames();move_to(target)
		var t0:=Time.get_ticks_msec()
		while Time.get_ticks_msec()-t0<1500:await process_frame
		var after:=[];labels_visible(root,after)
		var new:=[]
		for t in after:
			if not before.has(t):new.append(t)
		shown[want]={"new_visible_labels":new,"expected_zh":String(TranslationServer.translate(want))}
		print("E1TIP hover ",want," -> ",JSON.stringify(new))
		var tag:String=want.left(12).replace(" ","_").replace(".","")
		await shot("e1_05b_hover_"+tag)
		check("hover_tooltip_shows_zh "+want,new.has(String(TranslationServer.translate(want))) and not new.has(want),new)
	tip["hover"]=shown
	ui.picker.hide();await frames()
	finish("E1-05B",{"tooltip":tip})
