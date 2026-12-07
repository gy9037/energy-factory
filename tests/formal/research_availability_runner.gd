extends SceneTree
## Godot --path <candidate> --script res://tests/formal/research_availability_runner.gd --
## --verification-dir=<fresh absolute directory> --out=<absolute evidence directory>
const Catalog = preload("res://src/formal/content/catalog.gd")
const World = preload("res://src/formal/model/world.gd")
const Codec = preload("res://src/formal/save/codec.gd")
const Main = preload("res://src/formal/formal_main.gd")

var checks: Array = []
var out := ""
var native := false
var wall := 1800000000000


func _initialize() -> void:
	call_deferred("run")


func check(label: String, condition: bool) -> void:
	checks.append({"label": label, "ok": condition})
	if not condition: print("FAIL ", label)


func mount(scratch: String):
	var game = Main.new()
	game.autostart = false
	game.session_hook = func(s):
		s.wall_clock = func(): return wall
		s.mono_clock = func(): return 0
	root.add_child(game)
	game.boot(PackedStringArray(["--verification-dir=" + scratch, "--theme=day"]))
	return game


func frames() -> void:
	for i in 4: await process_frame
	if native: await RenderingServer.frame_post_draw


func capture(name_: String) -> void:
	await frames()
	if native: root.get_texture().get_image().save_png(out.path_join(name_ + ".png"))


func press(button: Button) -> void:
	if native:
		var point := button.get_global_rect().get_center()
		var motion := InputEventMouseMotion.new()
		motion.position=point
		motion.global_position=point
		root.push_input(motion,true)
		for down in [true, false]:
			var e := InputEventMouseButton.new()
			e.position = point
			e.global_position = point
			e.button_index = MOUSE_BUTTON_LEFT
			e.pressed = down
			e.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
			root.push_input(e, true)
	else:
		button.pressed.emit()
	await frames()


func run() -> void:
	var scratch := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--verification-dir="): scratch=arg.trim_prefix("--verification-dir=")
		if arg.begins_with("--out="): out=arg.trim_prefix("--out=")
	if not scratch.is_absolute_path() or not out.is_absolute_path() or DirAccess.dir_exists_absolute(scratch):
		quit(2)
		return
	native = DisplayServer.get_name() != "headless"
	if not native: root.size = Vector2i(1280,720)
	DirAccess.make_dir_recursive_absolute(scratch)
	DirAccess.make_dir_recursive_absolute(out)
	# Valid, isolated midgame fixture at a real tech fork; production balances are fixed point.
	var cat = Catalog.load_dir().catalog
	var w := World.new_world(cat,wall)
	w.researched = ["T1-00","T1-01","T1-02","T2-00"]
	w.rp_uRP = "300250000"
	check("seed world validates", World.validate(cat,w).is_empty())
	var save := FileAccess.open(scratch.path_join("world-1.json"),FileAccess.WRITE)
	save.store_buffer(Codec.envelope_bytes(w))
	save.close()
	var game = mount(scratch)
	await frames()  # Native pointer coordinates are valid after the first window layout.
	check("research available on the normal navigation rail", game.session.state=="ready" and game.information_buttons.research.visible)
	await press(game.information_buttons.research)
	var panel = game.information
	var cards: Dictionary=panel.research_cards
	check("real research navigation opens its list", panel.visible and panel.page=="research" and cards.has("T1-00"))
	if not cards.has("T1-00"):
		await capture("navigation-failed")
		game.session.shutdown()
		game.free()
		finish()
		return
	check("initial technology keeps its original subtitle", cards["T1-00"].info.text.ends_with(" · 初始科技"))
	check("finished technology keeps its original subtitle", cards["T1-01"].info.text.ends_with(" · 已生效"))
	check("ready tech has the action and its price", cards["T2-01"].status.text=="可研究" and cards["T2-01"].info.text.contains("240"))
	check("shortage displays the exact outstanding points", cards["T2-02"].status.text=="点数不足" and cards["T2-02"].info.text.contains("179.75 研究点"))
	check("prerequisite preview identifies id and name", cards["T3-01"].status.text=="缺少前置" and cards["T3-01"].info.text.contains("T3-00 时段与容量管理"))
	check("dual blockers both visible", cards["T3-01"].info.text.contains("1499.75"))
	check("finished state remains separate", cards["T2-00"].status.text=="已研究")
	var tones := {}
	for nid in ["T2-01","T2-02","T3-01","T2-00"]:
		var status: Label=cards[nid].status
		tones[status.get_theme_color("font_color")]=true
	check("four distinct status colors", tones.size()==4)
	check("later descendant stays hidden", not cards["T4-01"].container.visible)
	await capture("01-four-states")
	panel.scroll.ensure_control_visible(cards["T2-02"].button)
	await frames()
	await press(cards["T2-02"].button)
	check("shortage details explain exact amount and disable purchase", panel.tech_detail=="T2-02" and panel.research_go.disabled and panel.rs_rows.short.text=="179.75 研究点")
	panel.research_request("T2-02")
	check("blocked purchase cannot start a confirmation", not panel.confirmation.visible)
	await capture("02-points-short")
	await press(panel.rs_all)
	panel.scroll.ensure_control_visible(cards["T3-01"].button)
	await frames()
	await press(cards["T3-01"].button)
	check("prerequisite details stay inspectable and block purchase", panel.tech_detail=="T3-01" and panel.research_go.disabled and panel.rs_reasons.text.contains("T3-00 时段与容量管理"))
	await capture("03-missing-prerequisite")
	await press(panel.rs_all)
	panel.scroll.ensure_control_visible(cards["T2-01"].button)
	await frames()
	await press(cards["T2-01"].button)
	check("ready detail enables the real action", panel.tech_detail=="T2-01" and not panel.research_go.disabled)
	await press(panel.research_go)
	check("ready action opens normal confirmation", panel.confirmation.visible)
	await press(panel.confirmation.ok_btn)
	check("confirmed research charges exact cost and persists", game.session.world.rp_uRP=="60250000" and "T2-01" in game.session.world.researched)
	await press(panel.rs_all)
	check("completed action reclassifies without reopening page", cards["T2-01"].status.text=="已研究" and cards["T2-01"].info.text.ends_with(" · 已生效"))
	check("other deficit updates to new balance", cards["T2-02"].info.text.contains("419.75"))
	await capture("04-after-research")
	game.session.shutdown()
	game.free()
	var reopened = mount(scratch)
	check("actual saved research survives restart", reopened.session.world.rp_uRP=="60250000" and "T2-01" in reopened.session.world.researched)
	reopened.session.shutdown()
	reopened.free()
	# Repeat from the original valid seed, holding the writer open and then testing failed saves.
	var blocked_root := scratch + "-blocked"
	DirAccess.make_dir_recursive_absolute(blocked_root)
	save=FileAccess.open(blocked_root.path_join("world-1.json"),FileAccess.WRITE)
	save.store_buffer(Codec.envelope_bytes(w))
	save.close()
	var writer=mount(blocked_root)
	var reader=mount(blocked_root)
	reader._open_information("research")
	check("two-window reader cannot advertise an executable purchase", reader.session.state=="readonly" and reader.information.research_cards["T2-01"].status.text=="暂不可研究")
	reader.information.research_request("T2-01")
	check("read-only cannot confirm or debit", not reader.information.confirmation.visible and reader.session.world.rp_uRP=="300250000")
	reader.free()
	writer.session.store.fault={"write":true}
	writer.session.submit("research",["T2-01"])
	writer._open_information("research")
	check("failed save preserves the published balance", writer.session.state=="halted" and writer.session.world.rp_uRP=="300250000")
	check("halted alert keeps initial suffix and suppresses ready", writer.information.research_cards["T1-00"].info.text.ends_with(" · 初始科技") and writer.information.research_cards["T2-01"].status.text=="暂不可研究")
	writer.free()
	finish()


func finish() -> void:
	var failed:=checks.filter(func(item): return not item.ok).size()
	var file:=FileAccess.open(out.path_join("result.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify({"renderer":DisplayServer.get_name(),"window":str(DisplayServer.window_get_size()),"checks":checks.size(),"failures":failed,"results":checks},"  "))
	file.close()
	print("RESEARCH_AVAILABILITY checks=%d failures=%d" % [checks.size(),failed])
	quit(1 if failed else 0)
