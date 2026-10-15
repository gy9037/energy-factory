extends SceneTree
## External test driver for the fixed exported pack (tests/ is excluded from that pack).
## Runs a real macOS renderer/window and the pack's actual main scene. Inputs are synthetic
## Viewport events / menu signals, not native mouse. No money, tech or clock acceleration.

const Main = preload("res://src/formal/formal_main.gd")
const World = preload("res://src/formal/model/world.gd")
const Codec = preload("res://src/formal/save/codec.gd")
var m
var out := ""
var results: Array = []


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--probe-out="):
			out = a.substr(12)
	call_deferred("run")


func ok(name_: String, pass_: bool, detail = "") -> void:
	results.append({"name": name_, "ok": pass_, "detail": str(detail)})
	if not pass_:
		print("FAIL ", name_, " ", detail)


func frames(n := 4) -> void:
	for i in n:
		await process_frame


func screenshot(name_: String) -> void:
	await frames()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out.path_join(name_ + ".png"))


func click(p: Vector2) -> void:
	var motion := InputEventMouseMotion.new()
	motion.position = p
	motion.global_position = p
	root.push_input(motion, true)
	for down in [true,false]:
		var e := InputEventMouseButton.new()
		e.position = p
		e.global_position = p
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = down
		e.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
		root.push_input(e, true)
	# Complete one synthetic click before native pointer polling between frames can change hover.
	# Same event timing as the established FT03 SubViewport harness.
	await frames(4)


func snapshot(name_: String) -> void:
	var f := FileAccess.open(out.path_join(name_ + ".json"), FileAccess.WRITE)
	f.store_string(Codec.payload_text(m.session.world))
	f.close()


func run() -> void:
	DirAccess.make_dir_recursive_absolute(out)
	m = Main.new()
	m.autostart = false
	root.add_child(m)
	m.boot(OS.get_cmdline_user_args())
	await frames(8)
	ok("real window renderer", DisplayServer.get_name() != "headless", DisplayServer.get_name())
	ok("fresh formal new save ready", m.session.state == "ready", m.session.state)
	ok("new save 2000C no devices", m.session.world["coins_uC"] == "2000000000" and m.session.world["devices"].is_empty())
	ok("verification root selected", m.session.root_mode == "verification", m.session.root)
	snapshot("initial")
	await screenshot("01-initial")
	for b in [["G1",2,2], ["C1",3,3], ["N1",4,2], ["N2",6,2], ["N3",7,2], ["N4",4,5], ["U1",6,5], ["R1",7,5]]:
		m.menu.kind_chosen.emit(b[0])
		await frames(2)
		var rect: Rect2i = m.view.basis.cell_rect(b[1],b[2])
		await click(m.view.get_global_position() + Vector2(rect.get_center()))
		ok("build through map input " + b[0], m.session.world["devices"].any(func(d): return d["kind"] == b[0]), m.notice)
	m.input.end_build()
	await create_timer(2.1).timeout
	ok("chain actual sale flow", m.session.world["devices"].size() == 8 and World.coins_uC(m.session.world) > 980000000)
	await click(m.prio_btn.get_global_rect().get_center())
	await create_timer(2.1).timeout
	ok("research gains actual RP", m.session.world["rp_uRP"] != "0", m.session.world["rp_uRP"])
	var r: Rect2i = m.view.basis.cell_rect(2,3)
	await click(m.view.get_global_position() + Vector2(r.get_center()))
	ok("G1 selected through map", m.selected == 1, m.selected)
	await click(m.panel.gen_btn.get_global_rect().get_center())
	ok("pause via visible control", not World.device(m.session.world,1)["gen_on"])
	await click(m.panel.gen_btn.get_global_rect().get_center())
	ok("resume via visible control", World.device(m.session.world,1)["gen_on"])
	m.view.set_art_theme("day")
	await screenshot("02-chain-day")
	m.view.set_art_theme("night")
	await screenshot("03-chain-night")
	m.theme_fixed = "night"
	await click(m.round_btn.get_global_rect().get_center())
	ok("end round opens confirmation", m.confirm.visible)
	await screenshot("04-round-confirm")
	await click(m.confirm.cancel_btn.get_global_rect().get_center())
	ok("cancel round keeps built chain", m.session.world["round_index"] == 1 and m.session.world["devices"].size() == 8)
	snapshot("before-shutdown")
	m.session.shutdown()
	ok("save shutdown releases lock", not m.session.store.locked)
	var saved: Dictionary = m.session.world.duplicate(true)
	root.remove_child(m)
	m.free()
	m = Main.new()
	m.autostart = false
	root.add_child(m)
	m.boot(OS.get_cmdline_user_args())
	while m.session.state == "recovering":
		await frames(1)
	ok("same dir reopen", m.session.state == "ready", m.session.state)
	ok("reopen layout persists", m.session.world["devices"].size() == saved["devices"].size())
	ok("reopen research priority persists", m.session.world["fields"][0]["priority"] == "research")
	await screenshot("05-reopen")
	snapshot("reopened")
	m.session.shutdown()
	var fails := results.filter(func(v): return not v["ok"]).size()
	var f := FileAccess.open(out.path_join("result.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify({"checks":results.size(),"failures":fails,"input":"synthetic Viewport events/menu signals; real renderer; unaccelerated new save", "results":results},"  "))
	f.close()
	print("M1_PACKAGE checks=%d failures=%d" % [results.size(),fails])
	quit(0 if fails == 0 else 1)
