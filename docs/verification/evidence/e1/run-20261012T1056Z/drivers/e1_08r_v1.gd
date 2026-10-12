extends SceneTree
# E1-08 reopen driver: second process on the run1 directory (T2: package pck + editor engine 4.7.2).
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
func sha(p:String)->String:return FileAccess.get_sha256(p) if FileAccess.file_exists(p) else ""
func run()->void:
	# Reopen the E1-08 run1 directory in a new process (argv overrides --verification-dir).
	var pre_save:=""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--verification-dir="):pre_save=a.trim_prefix("--verification-dir=")
	var expect:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(pre_save.path_join("e1_08_result.json"))).record.final
	var e_final:String=expect.export
	var before:={"save":sha(pre_save.path_join("save.json")),"backup":sha(pre_save.path_join("backup.json")),"export":sha(e_final)}
	await boot(1280,720)
	var s=ui.session
	var outer:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(e_final))
	var payload:Dictionary=JSON.parse_string(String(outer.payload))
	check("reopen_same_dir",vdir.simplify_path()==pre_save.simplify_path(),[vdir,pre_save])
	check("reopen_files_untouched_before_open",before.save==expect.disk.save and before.export==expect.export_sha,before)
	check("reopen_loaded_revision",int(s.store.revision)==int(expect.revision) or int(s.store.revision)==int(expect.revision)+1,[int(s.store.revision),int(expect.revision)])
	check("reopen_state_equals_final_export",JSON.stringify(s.state)==JSON.stringify(payload.state) or not s.settlement.is_empty() and JSON.stringify(s.state)==JSON.stringify(payload.state),{"settling":not s.settlement.is_empty(),"ticks":int(s.state.game.core.ticks)})
	check("reopen_export_validates",bool(s.store.validate_import_bytes(FileAccess.get_file_as_bytes(e_final)).ok))
	var busy0:bool=not s.settlement.is_empty()
	ui.sig="";ui.refresh();await frames()
	var busy_vis:bool=ui.busy.visible;var busy_txt:String=ui.busy_text.text
	if busy_vis:await shot("e1_08r_settlement")
	var n:=0
	while not s.settlement.is_empty() and n<2000:s.pump_settlement();n+=1
	freeze();ui.enter_field(0);await frames()
	check("reopen_settled_saved",not s.halted and s.settlement.is_empty() and sha(vdir.path_join("save.json"))!=before.save,{"revision":int(s.store.revision),"pumps":n,"busy_at_open":busy0,"busy_visible":busy_vis,"busy_text":busy_txt,"report":s.report})
	snap("R1_reopened")
	await shot("e1_08r_reopened")
	var out:={"case":"E1-08-reopen","fails":fails,"before":before,"expect":expect,"after":{"save":sha(vdir.path_join("save.json")),"backup":sha(vdir.path_join("backup.json")),"revision":int(s.store.revision)},"steps":steps}
	var f:=FileAccess.open(vdir.path_join("e1_08_reopen_result.json"),FileAccess.WRITE);f.store_string(JSON.stringify(out,"\t"));f.close()
	print("E1RESULT case=E1-08-reopen fails=",fails)
	# Real exit path: the footer "保存并退出" button (quit_saved) ends the process when saved.
	click(ui.footer.get_child(8));await frames(4)
	print("E1-08R still running after quit click (unexpected)")
	quit(2)
