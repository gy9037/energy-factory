extends "res://tests/formal/ft10_12slot_runner.gd"
## PM S4 P2-01: actual host consumers, no product overrides or fabricated labels.
const NoticeArt = preload("res://src/formal/ui/ui_art.gd")
var notice_records: Array = []
var isolation_records: Array = []
var notice_slot := ""

func one_slot(win: Vector2i, pct: int, theme_: String, take: bool) -> void:
	notice_slot = "%dx%d-%d-%s" % [win.x,win.y,pct,theme_]
	cur = "S4-P2-01/" + notice_slot
	var d := fresh("notice-entry-" + notice_slot)
	await mount_args(d,win,100,[])
	fm.set_process(false)
	var before := snapshot_notice(d)
	await apply_settings(notice_slot,pct,theme_,false,false)
	ok("entry from real new-save tutorial state",fm.tutorial_card.visible and not fm.session.tutorial_view()["guided"])
	await capture_notice("tutorial-entry",fm.tutorial_card,"notice-info","panel",fm.tutorial_card_label)
	await passive_click(fm.tutorial_card_label)
	check_isolation(d,before,"entry settings and passive click")
	await unmount_fm()
	# A seeded valid published world uses the real menu signal and preview computation.
	var selection_world := World.new_world(cat,A0)
	selection_world["tutorial"]["guided"] = true
	d = seed_dir("notice-selection-" + notice_slot,selection_world)
	await mount_args(d,win,100,[])
	fm.set_process(false)
	before = snapshot_notice(d)
	await apply_settings(notice_slot,pct,theme_,false,false)
	fm.menu.button("G1").pressed.emit()
	await still_frames(3)
	var scroll := fm.panel.warn.get_parent().get_parent() as ScrollContainer
	scroll.ensure_control_visible(fm.panel.warn)
	await still_frames(3)
	eq("selection warning original computed text",fm.panel.warn.text,FormalMain.NO_COOLER_WARN)
	await capture_notice("selection-warning",fm.panel.warn,"notice-warning","normal",fm.panel.warn)
	await passive_click(fm.panel.warn)
	await press_key(KEY_ESCAPE)
	ok("Esc ends preview",fm.building_kind()=="")
	check_isolation(d,before,"preview and Esc")
	await unmount_fm()
	# Hold the actual writer lock; the mounted host discovers it through normal boot.
	for empty in [false,true]:
		d = fresh("notice-blocked-"+notice_slot) if empty else seed_dir("notice-readonly-"+notice_slot,world_with({"guided":true}))
		var holder := WorldStore.new(cat,d)
		holder.open()
		ok("holder owns actual writer lock",holder.locked)
		var disk_before := tree(d)
		await mount_args(d,win,pct if empty else 100,["--theme="+theme_] if empty else [])
		fm.set_process(false)
		before = snapshot_notice(d)
		eq("real boot lock-conflict state",[fm.session.state,fm.session.lock_conflict,fm.session.store.locked],["blocked" if empty else "readonly",true,false])
		if empty:
			eq("blocked boot CLI scale/theme",[fm.ui_scale,fm.view.art_theme],[pct/100.0,theme_])
			fm._open_settings()
			ok("no-world settings intentionally unavailable",not fm.settings_panel.visible)
		else:
			await apply_settings(notice_slot,pct,theme_,false,false)
		eq("readonly original dynamic message",fm.ro_label.text,fm.session.message)
		await capture_notice("blocked-lock" if empty else "readonly-lock",fm.ro_bar,"notice-warning","panel",fm.ro_label)
		await passive_click(fm.ro_label)
		check_isolation(d,before,"lock-conflict settings and passive click")
		eq("reader boot and UI do not alter writer files",tree(d),disk_before)
		await unmount_fm()
		holder.close()
	matrix_records.append({"slot":notice_slot,"scenes":4})
	var f := FileAccess.open(screens.get_base_dir().path_join("notice-consumers.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify({"consumers":notice_records,"isolation":isolation_records},"  "));f.close()

func snapshot_notice(d: String) -> Dictionary:
	return {"world_sha256":("{}" if fm.session.world.is_empty() else Codec2.payload_text(fm.session.world)).sha256_text(),"seq":fm.session.last_saved_seq,"store_seq":fm.session.store.seq_hw,"files":tree(d),"state":fm.session.state,"settings_files":settings_names(d)}

func check_isolation(d: String, before: Dictionary, tag: String) -> void:
	var after := snapshot_notice(d)
	eq(tag+" world/seq/save unchanged",after,before)
	isolation_records.append({"slot":notice_slot,"tag":tag,"before":before,"after":after})

func passive_click(label: Label) -> void:
	var f0 = focus_owner()
	await click_at(center(label))
	eq("passive notice click preserves focus",focus_owner(),f0)
	ok("passive notice click opens no modal",fm._top_modal()==null)

func capture_notice(scene: String, node: Control, asset: String, property: String, text_node: Label) -> void:
	await still_frames(3)
	var box: StyleBox = node.get_theme_stylebox(property)
	var rec := {"slot":notice_slot,"scene":scene,"node":str(node.get_path()),"class":node.get_class(),"visible":node.visible,"visible_in_tree":node.is_visible_in_tree(),"rect":rect_data(node.get_global_rect()),"inside":inside(node),"style_slot":property,"style_type":box.get_class(),"style_instance":box.get_instance_id(),"focus_mode":node.focus_mode,"mouse_filter":node.mouse_filter,"text":text_node.text,"text_node":str(text_node.get_path()),"text_rect":rect_data(text_node.get_global_rect()),"text_mouse_filter":text_node.mouse_filter,"scale":fm.ui_scale,"theme":fm.view.art_theme,"state":fm.session.state,"lock_conflict":fm.session.lock_conflict,"source_product_path":NoticeArt.ROOT+asset+".svg","product_sha256":FileAccess.get_sha256(NoticeArt.ROOT+asset+".svg"),"texture_match":false,"clipping_ancestors":[]}
	ok(scene+" actual node visible inside viewport",node.is_visible_in_tree() and inside(node),rec)
	ok(scene+" original text fits",unclipped(text_node) and inside(text_node),rec)
	eq(scene+" no focus",node.focus_mode,Control.FOCUS_NONE)
	eq(scene+" label ignores mouse",text_node.mouse_filter,Control.MOUSE_FILTER_IGNORE)
	var parent := node.get_parent()
	while parent != null:
		if parent is Control and parent.clip_contents:
			var enclosed: bool = parent.get_global_rect().encloses(node.get_global_rect())
			rec["clipping_ancestors"].append({"path":str(parent.get_path()),"rect":rect_data(parent.get_global_rect()),"encloses":enclosed})
			ok(scene+" not clipped by "+str(parent.get_path()),enclosed)
		parent=parent.get_parent()
	# UI-IMPL-R3 S1b ledger #12: the tutorial entry is the R3 docked strip (flat box, gold left edge),
	# no longer the notice-info SVG card.
	if scene == "tutorial-entry":
		ok(scene+" R3 strip: flat box with the gold left edge",box is StyleBoxFlat and (box as StyleBoxFlat).border_width_left > 0,box.get_class())
	else:
		ok(scene+" actual StyleBoxTexture",box is StyleBoxTexture,box.get_class())
	if box is StyleBoxTexture:
		var expected: Texture2D = NoticeArt.texture(asset,fm.ui_scale)
		rec["texture_match"] = box.texture == expected
		rec["texture_instance"] = box.texture.get_instance_id()
		rec["texture_class"] = box.texture.get_class()
		rec["texture_key"] = "%s@%d" % [asset,roundi(fm.ui_scale*100)]
		rec["texture_size"] = [box.texture.get_width(),box.texture.get_height()]
		rec["texture_margin_ltrb"] = [];rec["content_margin_ltrb"] = []
		for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]:
			rec["texture_margin_ltrb"].append(box.get_texture_margin(side))
			rec["content_margin_ltrb"].append(box.get_content_margin(side))
			eq(scene+" slice "+str(side),box.get_texture_margin(side),12*fm.ui_scale)
			# UI-IMPL-R3 R4: the selection warning keeps its text clear of the accent bar (14 / 4 / 8 / 4).
			var want_c: float = ([14.0,4.0,8.0,4.0][side]*fm.ui_scale) if scene.begins_with("selection-") else 0.0
			eq(scene+" content "+str(side),box.get_content_margin(side),want_c)
		ok(scene+" actual texture identity",rec["texture_match"])
	if not fm.session.world.is_empty():
		ok(scene+" map minimum width",fm.view.size.x>=400,fm.view.size)
		ok(scene+" map minimum height",fm.view.size.y>=300,fm.view.size)
	rec["status_bar"] = bar_record(scene+" bottom",fm.get_node("Root/StatusBar"))
	if node is PanelContainer:rec["bar"] = bar_record(scene,node)
	# Snapshot attributes and texture from the same quiescent host frame as the original PNG.
	rec["screenshot"] = await shot(notice_slot+"-"+scene)
	notice_records.append(rec)
