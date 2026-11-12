extends "res://tests/formal/ft10_12slot_runner.gd"
## Full-page native captures supplement the unchanged twelve-slot behavioral matrix.
const Art4 = preload("res://src/formal/ui/ui_art.gd")
var coverage: Array = []
var consumers: Array = []
var slot4 := ""

func one_slot(win: Vector2i, pct: int, theme_: String, take: bool) -> void:
	await super.one_slot(win,pct,theme_,take)
	slot4="%dx%d-%d-%s"%[win.x,win.y,pct,theme_]
	var d:=seed_dir("s4-"+slot4,world_with({"completed":["TUT-01","TUT-08"],"seen_help":["H14"],"guided":true}))
	await mount_args(d,win,100,[])
	fm.session.take_completions()
	await apply_settings(slot4+" supplemental",pct,theme_,false,false)
	fm.set_process(false)
	var before:Dictionary=fm.session.world.duplicate(true)
	var seq=fm.session.last_saved_seq
	var files:=tree(d)
	fm.h_select(dev("G1"));await capture4("hud-selection")
	fm.h_select(0)
	fm.menu.button("U3").pressed.emit();await capture4("build-selected")
	await press_key(KEY_ESCAPE)
	for page in ["region","operations","research","devices"]:
		fm._open_information(page)
		await stable4(page)
		await capture4(page+"-top")
		fm.information.scroll.scroll_vertical=int(fm.information.scroll.get_v_scroll_bar().max_value)
		await capture4(page+"-bottom")
		await press_key(KEY_ESCAPE)
		ok("information Esc restores exact navigation source",not fm.information.visible and focus_owner()==fm.information_buttons[page])
	await settings_open();await capture4("settings")
	await press_key(KEY_TAB);ok("settings Tab contained",sp().is_ancestor_of(focus_owner()))
	await capture4("settings-tab-focus")
	await press_key(KEY_ESCAPE)
	fm._open_tutorial()
	var v:Dictionary=fm.session.tutorial_view().duplicate(true)
	v["completed"]=["TUT-01","TUT-08"];v["skipped"]=["TUT-02"];v["recommended"]="TUT-03"
	fm.tutorial_panel.refresh(v,"")
	await capture4("tutorial-four-states")
	fm.tutorial_panel.review("TUT-08")
	await still_frames(2)
	fm.tutorial_panel.scroll.scroll_vertical=int(fm.tutorial_panel.scroll.get_v_scroll_bar().max_value)
	await capture4("tutorial-review-bottom")
	await press_key(KEY_ESCAPE)
	fm.open_help("H01")
	for hid in Progress.HELP_IDS:
		fm.help_panel.show_topic(hid);await still_frames(2)
		# No-device context adds NEED_DEVICE: unlike the selected-device baseline it may scroll.
		ok(hid+" help bounds and controls",inside(fm.help_panel.box) and inside(fm.help_panel.close_btn) and inside(fm.help_panel.seen_btn))
		eq(hid+" no clipped label minimums",clipped_texts(fm.help_panel.box),[])
		await capture4("help-"+hid)
		fm.help_panel.body_scroll.scroll_vertical=int(fm.help_panel.body_scroll.get_v_scroll_bar().max_value)
		await still_frames(2)
		ok(hid+" body end reachable",fm.help_panel.body.get_global_rect().end.y<=fm.help_panel.body_scroll.get_global_rect().end.y+0.5)
		await capture4("help-"+hid+"-bottom")
	await press_key(KEY_ESCAPE)
	# Display-only fixture; the unchanged K4f job covers persistence-before-notification.
	fm.completion_shown={"achievements":["A01"],"tutorials":["TUT-01"]}
	fm._refresh_completions();await capture4("notification-mixed")
	ok("both notification types visible",fm.completion_achievement.visible and fm.completion_tutorial.visible)
	fm.completion_close.pressed.emit()
	fm._open_history();await capture4("history-saved")
	await press_key(KEY_ESCAPE)
	fm.h_select(dev("G1"));fm.view.grab_focus();fm._open_upgrade()
	await still_frames(2)
	ok("confirmation opens",fm.confirm.visible)
	await capture4("confirmation")
	await press_key(KEY_F1);await capture4("help-over-confirm")
	await press_key(KEY_ESCAPE)
	ok("Esc preserves confirmation",fm.confirm.visible and not fm.help_panel.visible)
	await capture4("confirmation-after-esc")
	await press_key(KEY_ESCAPE)
	fm.open_help("H01");await still_frames(2)
	fm.recovery_records=[REC];fm._open_recovery_results();await capture4("recovery-over-help")
	await press_key(KEY_ESCAPE)
	ok("Esc preserves underlying help",fm.help_panel.visible and not fm.recovery_results.visible)
	await capture4("help-after-recovery-esc")
	await press_key(KEY_ESCAPE)
	eq("S4 display world unchanged",fm.session.world,before)
	eq("S4 display seq unchanged",fm.session.last_saved_seq,seq)
	eq("S4 save tree unchanged",tree(d),files)
	eq("S4 no settings persistence",settings_names(d),[])
	await unmount_fm()
	var f:=FileAccess.open(screens.get_base_dir().path_join("s4-coverage.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify({"coverage":coverage,"consumers":consumers},"  "));f.close()

func stable4(tag: String) -> void:
	var start:=Time.get_ticks_msec()
	await create_timer(0.25).timeout
	while Time.get_ticks_msec()-start<250:await process_frame
	var frames:=0
	while (fm.information._dirty or fm.information._region_left>0) and frames<180:
		await process_frame;frames+=1
	ok(tag+" stable populated page",not fm.information._dirty and fm.information._region_left==0 and fm.information.state_label.text!="")
	ok(tag+" ready retry hidden",not fm.information.retry_save.visible)

func capture4(page: String) -> void:
	await still_frames(3)
	var record:Dictionary=await shot(slot4+"-s4-"+page)
	record["slot"]=slot4;record["page"]=page
	record["viewport"]=[vp.size.x,vp.size.y]
	record["physical_window"]=[root.size.x,root.size.y]
	record["system_dpi"]=DisplayServer.screen_get_dpi()
	record["rendering"]="native Godot SubViewport; not physical 1920/DPI validation"
	record["scale"]=fm.ui_scale;record["theme"]=fm.view.art_theme
	record["focus"]=focus_record()
	coverage.append(record)
	scan4(fm,page)

func scan4(node: Node, page: String) -> void:
	if node is Control and not node.is_visible_in_tree():return
	if node is Control:
		var candidates:Dictionary={}
		if node is TextureRect:candidates["texture"]=node.texture
		if node is Button:candidates["icon"]=node.icon
		var slots:Array=[]
		if node is Button:slots=["normal","hover","pressed","disabled","focus","hover_pressed"]
		elif node is PanelContainer or node is Panel:slots=["panel"]
		elif node is Label:slots=["normal"]
		elif node is HSeparator:slots=["separator"]
		for style_slot in slots:
			var style_=node.get_theme_stylebox(style_slot)
			if style_ is StyleBoxTexture:candidates["style/"+style_slot]=style_.texture
		for property in candidates:
			if candidates[property]==null:continue
			for key in Art4._textures:
				if Art4._textures[key]==candidates[property]:
					consumers.append({"asset":str(key).split("@")[0],"slot":slot4,"page":page,"node":str(node.get_path()),"property":property,"rect":rect_data(node.get_global_rect()),"focus_mode":node.focus_mode,"mouse_filter":node.mouse_filter,"evidence_kind":"installed style on visible consumer" if str(property).begins_with("style/") else "visible texture consumer"})
	for child in node.get_children():scan4(child,page)
