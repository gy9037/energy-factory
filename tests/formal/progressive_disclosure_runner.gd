extends SceneTree

const Codec = preload("res://src/formal/save/codec.gd")
const World = preload("res://src/formal/model/world.gd")
const Catalog = preload("res://src/formal/content/catalog.gd")

var wall_ms := 1800000000000
var mono_us := 1000000

var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(label: String, actual, expected) -> void:
	if actual != expected:
		failures += 1
		print("FAIL ", label, " expected ", expected, " got ", actual)
	else:
		print("PASS ", label)

func mount(scratch: String):
	var game = load("res://formal_main.tscn").instantiate()
	game.autostart = false
	game.session_hook = func(session):
		session.wall_clock = func(): return wall_ms
		session.mono_clock = func(): return mono_us
	root.add_child(game)
	game.boot(PackedStringArray(["--verification-dir=" + scratch]))
	game.set_process(false)
	return game


func disk_field(game) -> Dictionary:
	var path: String = game.session.root.path_join("world-%d.json" % game.session.world.seq)
	var envelope: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	var payload: Dictionary = JSON.parse_string(envelope.payload)
	return World.field_rec(payload, "F01")


func run() -> void:
	var scratch := OS.get_environment("ENERGY_DISCLOSURE_SCRATCH")
	if not scratch.is_absolute_path():
		quit(2)
		return
	var game = mount(scratch)
	check("fresh F01 is disabled in first committed world", disk_field(game).enabled, false)
	check("fresh F01 owns no revision", disk_field(game).field_rev, 0)
	var refused: Dictionary = game.session.submit("build", ["F01", "G1", 2, 2, 0])
	check("model refuses a build on the locked F01", refused.ok, false)
	check("locked F01 gives field-disabled reason", refused.reasons.any(func(r): return r.code == "FIELD_DISABLED"), true)
	var readonly = mount(scratch)
	check("second window is read-only", readonly.session.state, "readonly")
	readonly._open_information("region")
	readonly.information.activate_card("F01")
	check("read-only cannot open unlock confirmation", readonly.information.confirmation.visible, false)
	check("read-only session rejects unlock", readonly.session.submit("enable_field", ["F01"]).ok, false)
	check("read-only leaves F01 locked on disk", disk_field(readonly).enabled, false)
	check("read-only field entry writes no progress", FileAccess.file_exists(scratch.path_join("navigation-progress.txt")), false)
	readonly.free()
	check("new world is ready", game.session.state, "ready")
	check("region is visible", game.information_buttons.region.visible, true)
	check("build waits for first field entry", game.nav_build_btn.visible, false)
	for page in ["research", "operations", "devices"]:
		check("new world hides " + page, game.information_buttons[page].visible, false)
	check("help cannot locate locked layout", game.request_anchor("layout/save", {}).ok, false)
	game._open_layout()
	check("locked layout stays closed", game.layout_dlg.visible, false)
	game.set_build_open(true)
	check("build hotpath respects field entry", game.build_open, false)
	game._open_information("region")
	var panel = game.information
	check("region offers free unlock in the opening frame", panel.region_cards.F01.button.text, "免费解锁")
	panel._refresh()
	check("region list hides a locked field", panel.region_cards.F06.container.visible, false)
	check("information tabs also hide equipment", panel.nav.devices.visible, false)
	var quote: Dictionary = game.session.field_enable_quote("F01")
	check("first unlock needs no purchase or research", quote.ok and quote.fee_C == 0 and quote.missing_tech.is_empty(), true)
	panel._card_action("F01")
	check("first unlock requests confirmation", panel.confirmation.visible, true)
	panel.confirmation.cancel_btn.pressed.emit()
	check("cancelling leaves on-disk field locked", disk_field(game).enabled, false)
	game.free()
	game = mount(scratch)
	check("reopening before unlock still waits", disk_field(game).enabled or game.nav_build_btn.visible, false)
	game._open_information("region")
	panel = game.information
	panel._card_action("F01")
	var balance: String = game.session.world.coins_uC
	panel.confirmation.ok_btn.pressed.emit()
	check("confirmed unlock changes the committed field", disk_field(game).enabled, true)
	check("unlock increments field revision exactly once", disk_field(game).field_rev, 1)
	check("unlock preserves initial balance", game.session.world.coins_uC, balance)
	check("confirm leaves region open for explicit entry", panel.visible and panel.region_cards.F01.button.text=="进入区域", true)
	check("unlock alone does not grant build navigation", game.nav_build_btn.visible, false)
	var duplicate: Dictionary = game.session.submit("enable_field", ["F01"])
	check("duplicate unlock is rejected", duplicate.ok, false)
	check("duplicate unlock leaves revision and wallet unchanged", disk_field(game).field_rev == 1 and game.session.world.coins_uC == balance, true)
	game.free()
	game = mount(scratch)
	check("reopening after unlock still waits for entry", disk_field(game).enabled and not game.nav_build_btn.visible, true)
	game._open_information("region")
	panel = game.information
	panel._card_action("F01")
	check("entering F01 opens construction", game.nav_build_btn.visible, true)
	check("layout help unlocks on entry", game.resolve_anchor("layout/save").ok, true)
	game.set_build_open(true)
	check("first future building stage visible", game.menu.locked_card("G4").visible, true)
	check("later building stage hidden", game.menu.locked_card("G2").visible, false)
	check("preview gives required research", game.menu.locked_card("G4").tooltip_text.contains("T2-00"), true)
	game.set_build_open(false)
	# Entering an already-enabled area is a presentation event. It must survive
	# reopening even when no first structure has been built yet.
	game.free()
	game = mount(scratch)
	check("reopened field retains construction", game.nav_build_btn.visible, true)

	var chain: Array = JSON.parse_string(FileAccess.get_file_as_string(Catalog.DEFAULT_DIR.path_join("reference-cases.json")))["bootstrap_F01"]
	var research_device: Dictionary
	for item in chain:
		if item.kind == "R1":
			research_device = item
			continue
		var build: Dictionary = game.session.submit("build", ["F01", item.kind, int(item.anchor[0]), int(item.anchor[1]), int(item.rotation)])
		check("real build " + item.kind, build.ok, true)
	check("research waits for sale", game.information_buttons.research.visible, false)
	wall_ms += 1000
	mono_us += 1000000
	for i in 12: game._process(0)
	check("settled sale recorded by simulation", "TUT-01" in game.session.world.tutorial.completed, true)
	check("first settled supply and sale opens research", game.information_buttons.research.visible, true)
	check("no business choice yet", game.information_buttons.operations.visible, false)
	game._open_information("research")
	panel = game.information
	panel._refresh()
	check("research available now", panel.research_cards["T1-01"].container.visible, true)
	check("next research preview", panel.research_cards["T1-02"].container.visible, true)
	check("preview shows its prerequisite", panel.research_cards["T1-02"].info.text.contains("T1-01"), true)
	check("deep research hidden", panel.research_cards["T3-00"].container.visible, false)
	panel.close()
	var lab: Dictionary = game.session.submit("build", ["F01", research_device.kind, int(research_device.anchor[0]), int(research_device.anchor[1]), int(research_device.rotation)])
	check("real research load built", lab.ok, true)
	check("sale and research loads open operating priority", game.information_buttons.operations.visible, true)
	check("healthy devices do not open maintenance", game.information_buttons.devices.visible, false)
	game.free()
	# Old saves have no navigation preferences. Keep production evidence and remove
	# only our test root's optional sidecar before mounting the real saved world.
	DirAccess.remove_absolute(scratch.path_join("navigation-progress.txt"))
	game = mount(scratch)
	check("old save derives build and research from production", game.nav_build_btn.visible and game.information_buttons.research.visible, true)
	check("old save derives its operating choice", game.information_buttons.operations.visible, true)
	var generator: Dictionary = game.session.world.devices[0]
	# A synthetic maintenance event avoids spending the test's runtime on generator age.
	generator.status = "normal_expired"
	game._refresh()
	check("first maintenance opens equipment", game.information_buttons.devices.visible, true)
	check("maintenance is explained", game.notice.contains("设备需要维护"), true)
	generator.status = "ok"
	game._refresh()
	check("equipment stays open after recovery", game.information_buttons.devices.visible, true)
	game.free()
	var fresh = mount(scratch + "-fresh")
	check("separate new save keeps its own progress", fresh.information_buttons.devices.visible or fresh.nav_build_btn.visible, false)
	# Before #23 every pristine save shipped with F01 already enabled at revision 0.
	var legacy_root: String = scratch + "-legacy"
	DirAccess.make_dir_recursive_absolute(legacy_root)
	var legacy: Dictionary = World.new_world(fresh.cat, wall_ms)
	var legacy_file := FileAccess.open(legacy_root.path_join("world-1.json"), FileAccess.WRITE)
	legacy_file.store_buffer(Codec.envelope_bytes(legacy))
	legacy_file.close()
	fresh.free()
	var old_game = mount(legacy_root)
	check("existing enabled revision-zero world loads unchanged", old_game.session.state == "ready" and disk_field(old_game).enabled and disk_field(old_game).field_rev == 0, true)
	old_game._open_information("region")
	old_game.information._card_action("F01")
	check("legacy enabled field enters without repeat unlock", old_game.nav_build_btn.visible and not old_game.information.confirmation.visible, true)
	old_game.free()
	quit(1 if failures else 0)
