extends SceneTree
## Real FormalMain/MapInput/Session consumers. Synthetic notifications/input, NOT native OS evidence.
const S=preload("res://src/formal/session/session.gd")
class CountedSession extends "res://src/formal/session/session.gd":
	var build_calls:=0
	func submit(cmd: String,a: Array) -> Dictionary:
		if cmd=="build":build_calls+=1
		return super.submit(cmd,a)
var out:=""
var scratch:=""
var wall:=1800000000000
var mono:=1000000
var results:Array=[]
var fm
var case_name:=""
func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):out=a.substr(6)
		if a.begins_with("--scratch="):scratch=a.substr(10)
	call_deferred("go")
func check(name_:String,actual,expected) -> void:
	results.append({"case":case_name,"name":name_,"ok":actual==expected,"actual":str(actual),"expected":str(expected)})
func mount(name_:String) -> void:
	case_name=name_;wall=1800000000000;mono=1000000
	fm=load("res://formal_main.tscn").instantiate();fm.autostart=false
	fm.session_factory=func():
		var s=CountedSession.new()
		s.wall_clock=func():return wall
		s.mono_clock=func():return mono
		return s
	root.add_child(fm);fm.set_process(false)
	fm.boot(PackedStringArray(["--verification-dir="+scratch.path_join(name_),"--theme=day"]))
	for i in 10:fm._process(0.0)
	for i in 4:await process_frame
	fm.session.resume_hint=false;fm._on_kind("G1")
	fm.input.anchor=Vector2i(6,6);fm.input.rot=1;fm.input._preview()
	check("initial legal preview",fm.preview_reasons.is_empty(),true)
func click(button := MOUSE_BUTTON_LEFT) -> void:
	var ev:=InputEventMouseButton.new();ev.button_index=button;ev.pressed=true;ev.position=Vector2(fm.view.basis.cell_rect(6,6).get_center());fm.view._gui_input(ev)
func pause() -> void:
	# Explicit state transition fixture exercises the actual UI changed consumer across frames.
	fm.session._to("recovering","fixture recovery")
func ready() -> void:
	fm.session._to("ready","fixture complete")
func go() -> void:
	root.size=Vector2i(1280,720)
	if not out.is_absolute_path() or not scratch.is_absolute_path():quit(2);return
	for mode in ["steady","focus0","focus1","resume0","resume1","long-frame","clock-back","wall-skew"]:
		await mount(mode)
		var delta:int=1100 if mode in ["steady","focus1","resume1"] else 0
		if mode=="long-frame":delta=5100
		wall+=delta;mono+=delta*1000
		if mode=="clock-back":mono-=1
		if mode=="wall-skew":wall+=2500
		if mode.begins_with("focus"):fm._notification(MainLoop.NOTIFICATION_APPLICATION_FOCUS_IN)
		if mode.begins_with("resume"):fm._notification(MainLoop.NOTIFICATION_APPLICATION_RESUMED)
		fm._process(0.0)
		for i in 100:
			if fm.session.state=="ready":break
			fm._process(0.0)
		check("ready",fm.session.state,"ready")
		check("intent retained",[fm.input.state_name(),fm.input.build_kind,fm.input.anchor,fm.input.rot],["BUILD","G1",Vector2i(6,6),1])
		check("no automatic command",fm.session.build_calls,0)
		click()
		check("first actual map event builds once",[fm.session.world["devices"].size(),fm.session.world["coins_uC"],fm.session.build_calls],[1,"1640000000",1])
		fm.free()
	await mount("escape-build")
	fm.input.key(KEY_ESCAPE, true)
	var escape_notice: String = fm.notice
	fm.free()
	await mount("right-click-build")
	var before_cancel: Dictionary = fm.session.world.duplicate(true)
	click(MOUSE_BUTTON_RIGHT)
	check("right press ends build", [fm.input.state_name(), fm.building_kind(), fm.preview], ["IDLE", "", {}])
	check("same notice as Escape", fm.notice, escape_notice)
	check("right press submits no build", fm.session.build_calls, 0)
	check("devices and funds preserved", fm.session.world, before_cancel)
	fm.free()
	await mount("blocked-click-and-repeat")
	pause();pause()
	var original_anchor=fm.input.anchor;var original_rot=fm.input.rot
	check("no active preview during recovering",fm.preview.is_empty(),true)
	click();fm.input.key(KEY_ENTER,true);fm.input.key(KEY_R,true);fm.input.key(KEY_RIGHT,true)
	check("no submit or queue while recovering",[fm.session.build_calls,fm.session.queued(),fm.session.world["devices"].size()],[0,0,0])
	check("anchor/rotation retained",[fm.input.anchor,fm.input.rot],[original_anchor,original_rot])
	ready();check("ready preview rebuilt",not fm.preview.is_empty(),true)
	check("no delayed click",fm.session.build_calls,0)
	click();check("subsequent new click once",[fm.session.build_calls,fm.session.world["devices"].size()],[1,1]);fm.free()
	for action in ["escape","end","collapse","information","layout","locked-kind","choose-other","field","modal","round","root","session","lock"]:
		await mount("cancel-"+action);pause()
		var original_session=fm.session
		match action:
			"escape":fm.input.key(KEY_ESCAPE,true)
			"end":fm.menu.end_requested.emit()
			"collapse":fm.set_build_open(false)
			"information":fm._open_information("operations")
			"layout":fm._open_layout()
			"locked-kind":fm._on_locked_kind("G2")
			"choose-other":fm._on_kind("C1")
			"field":fm._switch_field("F02")
			"modal":fm.history.show()
			"lock":fm.session.lock_conflict=true
			"round":fm.session.world["round_index"]+=1
			"root":fm.session.root+="-different"
			"session":
				var changed=CountedSession.new();changed.world=original_session.world.duplicate(true);changed.cat=original_session.cat;changed.eco=original_session.eco;changed.state="ready";changed.root=original_session.root;changed.observations=original_session.observations;changed.store=original_session.store
				fm.session=changed
		if action=="session":fm._on_session()
		else:ready()
		check("old intention not resurrected",fm.building_kind(),"")
		check("no business command",original_session.build_calls,0)
		if action=="session":fm.session=original_session
		fm.free()
	for bad in ["readonly","halted","bankrupt","blocked"]:
		await mount("terminal-"+bad);pause();fm.session._to(bad,"fixture terminal");ready()
		check("terminal invalidates old intention",fm.building_kind(),"");check("no command",fm.session.build_calls,0);fm.free()
	await mount("pan-rotation")
	fm.input.middle_down(Vector2(300,200));check("PAN returns BUILD",fm.input.pan_back,fm.input.BUILD)
	pause();ready();check("PAN released with intent preserved",[fm.input.state_name(),fm.input.anchor,fm.input.rot],["BUILD",Vector2i(6,6),1]);fm.free()
	for condition in ["money","occupied","field-disabled"]:
		await mount("latest-"+condition);pause()
		match condition:
			"money":fm.session.world["coins_uC"]="0"
			"occupied":
				var cmd=load("res://src/formal/model/commands.gd");fm.session.world=cmd.build(fm.cat,fm.session.world,"F01","G1",6,6,0)["world"]
			"field-disabled":fm.session.world["fields"][0]["enabled"]=false
		ready();check("latest conditions revalidated",not fm.preview_reasons.is_empty(),true)
		var before:Dictionary=fm.session.world.duplicate(true);click();check("invalid click no purchase",fm.session.world,before);fm.free()
	await mount("latest-technology")
	var required: String=fm.cat.kinds["G2"]["unlock"]
	fm.session.world["researched"].append(required);fm._on_kind("G2");fm.input.anchor=Vector2i(6,6);fm.input._preview()
	check("G2 unlocked before recovery",fm.preview_reasons.is_empty(),true)
	pause();fm.session.world["researched"].erase(required);ready()
	check("technology loss revalidated",not fm.preview_reasons.is_empty(),true)
	var tech_before:Dictionary=fm.session.world.duplicate(true);click();check("locked kind no purchase",fm.session.world,tech_before);fm.free()
	await mount("real-save-fault")
	fm.session.store.fault={"write":true};wall+=1100;mono+=1100000;fm._notification(MainLoop.NOTIFICATION_APPLICATION_FOCUS_IN);fm._process(0.0)
	check("real C0 write fails halted",fm.session.state,"halted");check("fault cancels intent",fm.building_kind(),"")
	fm.session.store.fault={};fm.session.retry()
	for i in 100:
		if fm.session.state=="ready":break
		fm._process(0.0)
	check("retry does not resurrect",fm.building_kind(),"");fm.free()
	var failures:Array=results.filter(func(r):return not r["ok"])
	var file:=FileAccess.open(out,FileAccess.WRITE);file.store_string(JSON.stringify({"checks":results.size(),"failures":failures.size(),"results":results,"scope":"actual UI/Session with synthetic input and explicit negative state fixtures, not OS-native"},"  "));file.close()
	print("R9G12 checks=",results.size()," failures=",failures.size())
	quit(0 if failures.is_empty() else 1)
