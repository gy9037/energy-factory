extends SceneTree
# E1-07 theme clock driver v4 (T2): fake clock via product clock_source seam, injected before _ready; v4 = file-list excludes driver e1_* outputs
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
# E1-07 theme clock. Test clock = the product's own clock_source seam (same one tests/p5_theme_runner.gd uses),
# assigned on the instance BEFORE add_child so _ready's launch read uses it. The Mac system clock is never changed;
# the business clock (Time.get_unix_time_from_system / get_ticks_msec) is untouched by this seam.
var rec:={}
var clk_base:=0
var clk_live:=false
var clk_t0:=0
var phase:="launch"
func fake_now()->Dictionary:
	var s:int=clk_base
	if clk_live:s+=int((Time.get_ticks_msec()-clk_t0)/1000)
	s=posmod(s,86400)
	return {"year":2026,"month":10,"day":12,"weekday":1,"hour":s/3600,"minute":(s/60)%60,"second":s%60,"dst":false}
func fake_sec()->int:
	var t:Dictionary=fake_now();return int(t.hour)*3600+int(t.minute)*60+int(t.second)
func hms(s:int)->String:return "%02d:%02d:%02d"%[s/3600,(s/60)%60,s%60]
func parse_clock(v:String)->int:
	var p:=v.split(":");var s:=int(p[0])*3600+int(p[1])*60
	if p.size()>2:s+=int(p[2])
	return s
func sha(p:String)->String:return FileAccess.get_sha256(p) if FileAccess.file_exists(p) else ""
func expect_mode(s:int)->String:return "day" if s>=6*3600 and s<18*3600 else "night"
func zh(m:String)->String:return "白天" if m=="day" else "夜晚"
func px_bg()->String:
	await RenderingServer.frame_post_draw
	return "#"+root.get_texture().get_image().get_pixel(2,2).to_html(false)
func base_state()->Dictionary:
	var s=ui.session
	return {"state_json_sha":JSON.stringify(s.state).sha256_text(),"save":sha(vdir.path_join("save.json")),"backup":sha(vdir.path_join("backup.json")),
		"revision":int(s.store.revision),"event_id":int(s.state.event_id),"ticks":int(s.state.game.core.ticks),"selected":str(ui.selected),
		"build_kind":ui.build_kind,"page":ui.page_name}
func theme_view()->Dictionary:
	return {"mode":ui.th.mode,"pref":ui.theme_pref,"btn":ui.theme_btn.text,"fake":hms(fake_sec()),"foreground":ui.foreground,
		"next_check_in_ms":int(ui.next_theme_check)-Time.get_ticks_msec()}
func dir_list()->Array:
	# Product-written files only: the driver's own outputs are named e1_* (screenshots, result json).
	var a:=[]
	for f in DirAccess.get_files_at(vdir):
		if not String(f).begins_with("e1_"):a.append(f)
	a.sort();return a
func boot_clock(w:int,h:int,sec:int,live:bool,keep_process:bool)->void:
	clk_base=sec;clk_live=live;clk_t0=Time.get_ticks_msec()
	root.size=Vector2i(w,h)
	ui=load("res://p5.tscn").instantiate()
	ui.clock_source=Callable(self,"fake_now")
	root.add_child(ui)
	vdir=ui.session.store.directory
	rec.at_ready={"fake":hms(fake_sec()),"mode":ui.th.mode,"pref":ui.theme_pref,"next_check_in_ms":int(ui.next_theme_check)-Time.get_ticks_msec(),
		"real_local":Time.get_datetime_string_from_system(false,true),"real_hour":int(Time.get_datetime_dict_from_system().hour)}
	print("E1CLOCK ready ",JSON.stringify(rec.at_ready))
	if not keep_process:
		await process_frame;ui.set_process(false);freeze()
	for i in range(20):await process_frame
	if not keep_process:freeze()
	ui.sig="";ui.refresh()
	for i in range(2):await process_frame
func save_result_noquit(case_id:String)->void:
	var out:={"case":case_id,"phase":phase,"fixture":fixture,"steps":steps,"fails":fails,"window":[root.size.x,root.size.y],"record":rec}
	var f:=FileAccess.open(vdir.path_join(case_id.to_lower().replace("-","_")+"_"+phase+"_result.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify(out,"\t"));f.close()
	print("E1RESULT case=",case_id," phase=",phase," fails=",fails)

func run()->void:
	var clock_arg:="10:00"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--e1-phase="):phase=a.trim_prefix("--e1-phase=")
		if a.begins_with("--e1-clock="):clock_arg=a.trim_prefix("--e1-clock=")
	var sec:int=parse_clock(clock_arg)
	match phase:
		"launch":await run_launch(sec)
		"live":await run_live(sec)
		"override":await run_override(sec)
		"reopen":await run_reopen(sec)
	save_result_noquit("E1-07")
	quit(0 if fails==0 else 1)

# Launch at a fixed local time: first frame must already show the clock's class, pref = auto.
func run_launch(sec:int)->void:
	await boot_clock(1280,720,sec,false,false)
	var want:=expect_mode(sec)
	var bg:String=await px_bg()
	rec.launch={"theme":theme_view(),"want":want,"render_bg":bg,"files":dir_list()}
	check("launch_%s_is_%s"%[hms(sec),want],rec.at_ready.mode==want and ui.th.mode==want and ui.theme_pref=="auto" and ui.theme_btn.text=="主题：自动（%s）"%zh(want),rec.launch)
	# Region page is full-bleed ground, whose colour differs per page; classify the rendered pixel by relative luminance.
	var c:Color=Color.html(bg)
	var lum:float=0.2126*c.srgb_to_linear().r+0.7152*c.srgb_to_linear().g+0.0722*c.srgb_to_linear().b
	check("launch_render_class_matches",(lum>0.3) if want=="day" else (lum<0.1),{"px":bg,"lum":snappedf(lum,0.001)})
	check("launch_first_check_within_60s",int(rec.at_ready.next_check_in_ms)<=60000 and int(rec.at_ready.next_check_in_ms)>55000,rec.at_ready)
	check("save_has_no_theme",FileAccess.get_file_as_string(vdir.path_join("save.json")).find("theme")<0)
	await shot("e1_07_launch_"+hms(sec).replace(":",""))

# Foreground live minute check across 18:00 in real time, then background/focus and pause/resume rechecks.
func run_live(sec:int)->void:
	await boot_clock(1280,720,sec,true,true)
	var t_start:=Time.get_ticks_msec();var ticks0:int=int(ui.session.state.game.core.ticks)
	rec.live_start={"theme":theme_view(),"ticks":ticks0}
	check("live_start_day",ui.th.mode=="day",rec.live_start)
	var flip:={}
	var crossed_ms:=-1
	while Time.get_ticks_msec()-t_start<100000:
		await process_frame
		if crossed_ms<0 and fake_sec()>=18*3600:crossed_ms=Time.get_ticks_msec()-t_start
		if ui.th.mode!="day":
			flip={"real_ms_since_start":Time.get_ticks_msec()-t_start,"fake":hms(fake_sec()),"fake_sec":fake_sec(),"theme":theme_view()}
			break
	var real_s:float=(Time.get_ticks_msec()-t_start)/1000.0
	var ticks1:int=int(ui.session.state.game.core.ticks)
	rec.live_flip={"flip":flip,"fake_crossed_1800_at_real_ms":crossed_ms,"real_elapsed_s":real_s,"ticks_delta":ticks1-ticks0}
	check("live_flips_to_night_within_60s_after_1800",not flip.is_empty() and int(flip.fake_sec)>=18*3600 and int(flip.fake_sec)-18*3600<=60 and ui.th.mode=="night" and ui.theme_btn.text=="主题：自动（夜晚）",rec.live_flip)
	check("live_business_clock_follows_real_time",absf(float(ticks1-ticks0)-real_s)<=3.0,rec.live_flip)
	await shot("e1_07_live_after_1800")
	# Background: no polling even when the check is due; focus-in rechecks at once.
	ui.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	clk_live=false;clk_base=6*3600+30*60
	ui.next_theme_check=Time.get_ticks_msec()-1
	for i in range(30):await process_frame
	var bgv:=theme_view()
	ui.notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	await process_frame
	var fgv:=theme_view()
	rec.focus={"background":bgv,"after_focus_in":fgv}
	check("background_no_poll",bgv.mode=="night" and not bgv.foreground,bgv)
	check("focus_in_rechecks_now",fgv.mode=="day" and fgv.foreground,fgv)
	ui.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	clk_base=19*3600;ui.next_theme_check=Time.get_ticks_msec()-1
	for i in range(30):await process_frame
	var pv:=theme_view()
	ui.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	await process_frame
	var rv:=theme_view()
	rec.pause={"paused":pv,"after_resume":rv}
	check("paused_no_poll",pv.mode=="day",pv)
	check("resume_rechecks_now",rv.mode=="night",rv)

# Session override via the real footer button; no command, no save change; holds across the boundary;
# then the real "保存并退出" path ends the process (the reopen phase checks restart = auto).
func run_override(sec:int)->void:
	await boot_clock(1280,720,sec,false,false)
	ui.enter_field(0);await frames()
	click(ui.map.cell(2,1));await frames()
	var b0:=base_state()
	var files0:=dir_list()
	var seq:=[]
	for i in range(2):
		click(ui.theme_btn);await frames()
		seq.append(theme_view())
	var b1:=base_state()
	await shot("e1_07_override_night_at_"+hms(sec).replace(":",""))
	clk_base=12*3600;ui.check_theme();await frames()
	var hold:=theme_view()
	clk_base=20*3600;ui.check_theme();clk_base=7*3600;ui.check_theme();await frames()
	var hold2:=theme_view()
	var b2:=base_state()
	rec.override={"before":b0,"cycle":seq,"after_cycle":b1,"hold_12":hold,"hold_07":hold2,"after_hold":b2,"files_before":files0,"files_after":dir_list()}
	check("override_cycle_via_button",seq.size()==2 and seq[0].pref=="day" and seq[0].mode=="day" and seq[0].btn=="主题：白天" and seq[1].pref=="night" and seq[1].mode=="night" and seq[1].btn=="主题：夜晚",seq)
	check("override_holds_against_clock",hold.mode=="night" and hold2.mode=="night" and hold2.pref=="night",[hold,hold2])
	check("theme_no_state_save_selection_change",b0.state_json_sha==b2.state_json_sha and b0.save==b2.save and b0.backup==b2.backup and b0.revision==b2.revision and b0.event_id==b2.event_id and b0.ticks==b2.ticks and b0.selected==b2.selected and b0.page==b2.page,{"before":b0,"after":b2})
	check("theme_writes_no_file",files0==dir_list(),[files0,dir_list()])
	check("save_has_no_theme",FileAccess.get_file_as_string(vdir.path_join("save.json")).find("theme")<0)
	snap("O1_override_night")
	save_result_noquit("E1-07")
	print("E1CLOCK override pref=",ui.theme_pref," mode=",ui.th.mode," -> footer 保存并退出")
	click(ui.footer.get_child(8));await frames(4)
	print("E1-07 override still running after quit click (unexpected)")
	fails+=1

func run_reopen(sec:int)->void:
	var pre:=""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--verification-dir="):pre=a.trim_prefix("--verification-dir=")
	var prior:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(pre.path_join("e1_07_override_result.json")))
	await boot_clock(1280,720,sec,false,false)
	var want:=expect_mode(sec)
	rec.reopen={"prior_override":prior.record.override.hold_07,"theme":theme_view(),"files":dir_list(),
		"save":sha(vdir.path_join("save.json"))}
	check("reopen_same_dir",vdir.simplify_path()==pre.simplify_path(),[vdir,pre])
	check("prior_process_ended_on_night_override",String(prior.record.override.hold_07.pref)=="night")
	check("restart_is_auto_following_clock",ui.theme_pref=="auto" and ui.th.mode==want and ui.theme_btn.text=="主题：自动（%s）"%zh(want),rec.reopen)
	check("save_has_no_theme",FileAccess.get_file_as_string(vdir.path_join("save.json")).find("theme")<0)
	await shot("e1_07_reopen_auto_at_"+hms(sec).replace(":",""))
