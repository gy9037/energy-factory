extends SceneTree

var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(label: String, actual, expected) -> void:
	if actual != expected:
		failures += 1
		print("FAIL ", label, " expected ", expected, " got ", actual)
	else:
		print("PASS ", label)

func run() -> void:
	var scratch := OS.get_environment("ENERGY_DISCLOSURE_SCRATCH")
	if not scratch.is_absolute_path():
		quit(2)
		return
	var game = load("res://formal_main.tscn").instantiate()
	game.autostart = false
	root.add_child(game)
	game.boot(PackedStringArray(["--verification-dir=" + scratch]))
	game.set_process(false)
	check("new world is ready", game.session.state, "ready")
	check("region is visible", game.information_buttons.region.visible, true)
	check("build waits for first field entry", game.nav_build_btn.visible, false)
	for page in ["research", "operations", "devices"]:
		check("new world hides " + page, game.information_buttons[page].visible, false)
	game.free()
	quit(1 if failures else 0)
