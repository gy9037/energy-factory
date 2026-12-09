extends "res://tests/formal/ft10_s_runner.gd"
## Real mounted UI; supplied tutorial views are display fixtures, not fabricated business commands.
const Art = preload("res://src/formal/ui/ui_art.gd")
var records: Array = []

func symbol(node: Label, asset: String, tag: String) -> void:
	var icon = node.get_node_or_null("UIResourceIcon")
	if not ok(tag+" icon exists", icon != null): return
	eq(tag+" exact texture", icon.texture, Art.texture(asset,fm.ui_scale) if asset!="" else null)
	eq(tag+" visible", icon.visible, asset!="")
	eq(tag+" noninteractive", [icon.mouse_filter,icon.focus_mode], [Control.MOUSE_FILTER_IGNORE,Control.FOCUS_NONE])
	if asset!="": eq(tag+" 32*s", icon.size, Vector2.ONE*32*fm.ui_scale)
	records.append({"tag":tag,"asset":asset,"text":node.text,"scale":fm.ui_scale,"rect":str(node.get_global_rect())})

func capture(tag: String) -> void:
	await still_frames(3)
	if screens!="": await shot(tag)

func _initialize() -> void:
	_run_s3()

func _run_s3() -> void:
	var out:=""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):out=a.substr(6)
		if a.begins_with("--scratch="):scratch=a.substr(10)
		if a.begins_with("--screens="):screens=a.substr(10)
	var t0:=Time.get_ticks_msec()
	cur="S3"
	if not ok("absolute paths",out.is_absolute_path() and scratch.is_absolute_path()):_finish(out,t0);return
	cat=Catalog.load_dir()["catalog"];eco=Econ.load_dir()["eco"]
	await process_frame
	if screens!="":DirAccess.make_dir_recursive_absolute(screens)
	var d:=seed_dir("s3",world_with({"completed":[],"seen_help":[],"guided":false}))
	for pct in [100,125,150]:
		await mount_args(d,Vector2i(1280,720),pct,[])
		fm.set_process(false)
		var before:Dictionary=fm.session.world.duplicate(true)
		var seq=fm.session.last_saved_seq
		var files:=tree(d)
		await settings_open()
		symbol(sp().note,"icon-settings","settings note")
		eq("session note preserved",sp().note.text,SettingsPanel.NOTE)
		await capture("settings-%d"%pct)
		await press_key(KEY_F1)
		eq("help over settings",fm._top_modal(),fm.help_panel)
		await press_key(KEY_ESCAPE)
		ok("one Esc preserves settings",sp().visible and not fm.help_panel.visible)
		await press_key(KEY_ESCAPE)
		fm._open_tutorial()
		var tp=fm.tutorial_panel
		var v:Dictionary=fm.session.tutorial_view().duplicate(true)
		v["completed"]=["TUT-01","TUT-08"];v["saved_completed"]=[]
		v["skipped"]=["TUT-02"];v["recommended"]="TUT-03";v["seen_help"]=[]
		v["storage_state"]="unsaved"
		tp.refresh(v,"")
		await still_frames(3)
		for id in tp.rows:
			var expected="icon-check" if id in ["TUT-01","TUT-08"] else ("step-skipped" if id=="TUT-02" else ("step-current" if id=="TUT-03" else "step-pending"))
			symbol(tp.rows[id]["text"],expected,"step "+id)
			ok("native state text "+id,tp.rows[id]["text"].text.ends_with(tp.step_state(id)))
		ok("unsaved completion qualifier",tp.rows["TUT-01"]["text"].text.contains("待保存"))
		ok("tour completion qualifier",tp.rows["TUT-08"]["text"].text.contains("导览已阅（待保存）"))
		var priority:Dictionary=v.duplicate(true)
		priority["skipped"].append("TUT-01");priority["recommended"]="TUT-01"
		tp.refresh(priority,"");symbol(tp.rows["TUT-01"]["text"],"icon-check","completed priority")
		priority["completed"]=[];tp.refresh(priority,"")
		symbol(tp.rows["TUT-01"]["text"],"step-skipped","skipped priority")
		tp.refresh(v,"")
		await capture("tutorial-states-%d"%pct)
		tp.review("TUT-01");await still_frames(3)
		symbol(tp.review_title,"icon-check","review complete")
		symbol(tp.help_rows["H01"]["text"],"icon-help","review unread")
		v["seen_help"]=["H01"];tp.refresh(v,"");await still_frames(3)
		symbol(tp.help_rows["H01"]["text"],"icon-check","review read")
		tp.show_result("教程进度未保存：测试显示结果")
		symbol(tp.result,"icon-info","result not inferred success")
		await capture("tutorial-review-%d"%pct)
		for mode in ["unavailable","pending","current","skipped","completed","pending"]:
			var x:Dictionary=v.duplicate(true)
			x["ok"]=mode!="unavailable";x["completed"]=[];x["skipped"]=[];x["recommended"]=null
			if mode=="completed":x["completed"]=["TUT-01"]
			if mode=="skipped":x["skipped"]=["TUT-01"]
			if mode=="current":x["recommended"]="TUT-01"
			tp.refresh(x,"");await still_frames(2)
			var expected={"unavailable":"","pending":"step-pending","current":"step-current","skipped":"step-skipped","completed":"icon-check"}[mode]
			symbol(tp.rows["TUT-01"]["text"],expected,"transition "+mode)
			if mode=="unavailable":
				for id in tp.rows:symbol(tp.rows[id]["text"],"","unavailable "+id)
				await capture("tutorial-unavailable-%d"%pct)
		tp.close()
		fm.open_help("H01")
		var hp_=fm.help_panel
		for hid in hp_.TITLES:
			hp_.show_topic(hid)
			for read_ in [false,true,false]:
				v["seen_help"]=[hid] if read_ else []
				hp_.refresh(v,"");await still_frames(2)
				symbol(hp_.seen_label,"icon-check" if read_ else "icon-help",hid+" read "+str(read_))
				ok("body preserved "+hid,hp_.body.text.begins_with(hp_.BODIES[hid]))
				if hid=="H14":await capture("help-%d-%s-%d"%[pct,str(read_),records.size()])
		hp_.refresh({"ok":false,"reasons":[]},"");await still_frames(2)
		symbol(hp_.seen_label,"","help unavailable clears check")
		hp_.close()
		var toast_index:=0
		for data in [{"achievements":[],"tutorials":[]},{"achievements":["A01"],"tutorials":[]},{"achievements":[],"tutorials":["TUT-01"]},{"achievements":["A01"],"tutorials":["TUT-01"]},{"achievements":[],"tutorials":[]}]:
			toast_index+=1
			fm.completion_shown=data.duplicate(true);fm._refresh_completions();await still_frames(2)
			eq("toast full native text",fm.completion_label.text,fm.completion_text(data))
			for pair in [[fm.completion_achievement,"achievement","achievements"],[fm.completion_tutorial,"tutorial","tutorials"]]:
				eq("toast type visible "+pair[1],pair[0].visible,not data[pair[2]].is_empty())
				eq("toast type texture "+pair[1],pair[0].texture,Art.texture("icon-"+pair[1],fm.ui_scale))
				eq("toast decoration focus",pair[0].focus_mode,Control.FOCUS_NONE)
			await capture("toast-%d-%d-%d-%d"%[pct,toast_index,data["achievements"].size(),data["tutorials"].size()])
			fm.completion_close.pressed.emit()
			ok("ack clears only toast",not fm.completion_bar.visible)
		fm._open_history();await still_frames(3)
		symbol(fm.history.title,"icon-notifications","history title")
		var saved:Dictionary=fm.session.saved_history()
		symbol(fm.history.info,"icon-empty" if saved["achievements"].is_empty() and saved["tutorials"].is_empty() else "icon-notifications","history content")
		eq("history native text",fm.history.info.text,"\n".join(fm.history_lines(saved)))
		await capture("history-%d"%pct)
		fm.history.close()
		var earned:Array=fm.session._saved_earned.duplicate()
		var completed:Array=fm.session._saved_completed.duplicate()
		for nonempty in [true,false,true]:
			# Display fixture at the existing saved snapshot boundary, never an award/save command.
			fm.session._saved_earned=["A01"] if nonempty else []
			fm.session._saved_completed=["TUT-01"] if nonempty else []
			fm._open_history();await still_frames(2)
			symbol(fm.history.info,"icon-notifications" if nonempty else "icon-empty","history roundtrip "+str(nonempty))
			eq("history roundtrip full text",fm.history.info.text,"\n".join(fm.history_lines(fm.session.saved_history())))
			ok("history does not replay toast",not fm.completion_bar.visible)
			await capture("history-roundtrip-%d-%d"%[pct,records.size()])
			fm.history.close()
		fm.session._saved_earned=earned;fm.session._saved_completed=completed
		for next_pct in [100,125,150,100,pct]:
			fm.set_ui_scale(next_pct/100.0);await still_frames(3)
			tp.refresh(v,"");hp_.refresh(v,"")
			symbol(sp().note,"icon-settings","scale roundtrip settings")
			symbol(tp.rows["TUT-03"]["text"],"step-current","scale roundtrip tutorial")
			symbol(hp_.seen_label,"icon-help","scale roundtrip help")
			eq("completion close remains FOCUS_NONE",fm.completion_close.focus_mode,Control.FOCUS_NONE)
		eq("UI world unchanged",fm.session.world,before);eq("UI seq unchanged",fm.session.last_saved_seq,seq)
		eq("UI save root unchanged",tree(d),files)
		eq("no product settings",settings_names(d),[])
		await unmount_fm()
	var f:=FileAccess.open(out.get_base_dir().path_join("s3-records.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify({"records":records,"shots":shots},"  "));f.close()
	_finish(out,t0)
