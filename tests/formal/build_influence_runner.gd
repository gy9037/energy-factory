extends SceneTree
## Godot --path <project> --script res://tests/formal/build_influence_runner.gd -- \
##     --verification-dir=<fresh absolute directory> --out=<evidence directory>
## With a native renderer, also checks the drawn selections and saves 1280x720 screenshots.
const World = preload("res://src/formal/model/world.gd")
const Thermal = preload("res://src/formal/model/thermal.gd")
const Main = preload("res://src/formal/formal_main.gd")

var game
var out := ""
var checks: Array = []
var native := false

func _initialize() -> void:
	call_deferred("run")


func check(label: String, condition: bool) -> void:
	checks.append({"label": label, "ok": condition})
	if not condition: print("FAIL ", label)


func frames() -> void:
	for i in 4: await process_frame
	if native: await RenderingServer.frame_post_draw


func capture(label: String) -> void:
	if native:
		root.get_texture().get_image().save_png(out.path_join(label + ".png"))


func sample(kind: String, pos: Vector2i, rot: int) -> Dictionary:
	return {"kind": kind, "x": pos.x, "y": pos.y, "rot": rot, "self_id": 0}


func compare_to_simulation(cooler: Dictionary) -> bool:
	var cat = game.cat
	var footprint := World.placed_cells(cat, cooler.kind, cooler.x, cooler.y, cooler.rot)
	var rect := Rect2i(Vector2i(cooler.x, cooler.y) - Vector2i.ONE, cat.size(cooler.kind, cooler.rot) + Vector2i(2, 2))
	var actual: Array = game.view.cooling_range_cells(cooler)
	var expected: Array = []
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			var cell := Vector2i(x, y)
			if cell in footprint or World.land(cat, game.session.world, "F01", x, y).state != "buildable":
				continue
			# A real 1-cell generator at each candidate receives thermal contact iff the cell lights up.
			var adjacency := Thermal.adjacency(cat, [sample("G1", cell, 0)], [cooler])
			if not adjacency[0].is_empty(): expected.append(cell)
	actual.sort()
	expected.sort()
	return actual == expected


func run() -> void:
	var scratch := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--verification-dir="): scratch = a.trim_prefix("--verification-dir=")
		if a.begins_with("--out="): out = a.trim_prefix("--out=")
	if not scratch.is_absolute_path() or not out.is_absolute_path():
		quit(2)
		return
	DirAccess.make_dir_recursive_absolute(out)
	native = DisplayServer.get_name() != "headless"
	game = Main.new()
	game.autostart = false
	root.add_child(game)
	game.boot(OS.get_cmdline_user_args())
	if game.session.root_mode != "verification" or game.session.state != "ready" or not game.session.submit("enable_field", ["F01"]).ok:
		quit(2)
		return
	game._open_information("region")
	game.information.enter_field("F01")
	game.set_build_open(true)
	await frames()
	var menu = game.menu
	var staged: Dictionary = game.session.world.duplicate(true)
	staged.researched = game.cat.nodes.keys()
	menu.refresh(staged, true, "")
	var role_filters := {"generator": "gen", "cooler": "cool", "network": "net", "storage": "storage", "customer": "customer", "research": "research"}
	var found: Array = []
	for role in role_filters:
		var key: String = role_filters[role]
		menu._filter_btns[key].pressed.emit()
		var expected: Array = game.cat.kind_order.filter(func(k): return game.cat.kinds[k].role == role)
		var visible: Array = game.cat.kind_order.filter(func(k): return menu.button(k).visible)
		check("category " + key + " contains exactly " + str(expected), expected == visible)
		found.append_array(visible)
	check("all 22 buildings found outside All", found.size() == 22 and game.cat.kind_order.all(func(k): return found.count(k) == 1))
	menu.refresh(game.session.world, true, "")
	menu._filter_btns.research.pressed.emit()
	check("first lab still available and later research tiers stay hidden", menu.button("R1").visible and not menu.locked_card("R3").visible)
	for percent in [100, 125, 150]:
		game.set_ui_scale(percent / 100.0)
		await frames()
		var bottom: float = 0
		var within := true
		for button in menu._filter_btns.values():
			var bounds: Rect2 = button.get_global_rect()
			bottom = maxf(bottom, bounds.end.y)
			within = within and menu.get_global_rect().grow(1).encloses(bounds)
		check("all filters fit at %s%% and leave list unobstructed" % percent, within and bottom <= menu._scroll.global_position.y)
	game.set_ui_scale(1.0)
	menu._filter_btns.research.pressed.emit()
	await frames()
	capture("01-research-category")
	for kind in game.cat.kind_order:
		if game.cat.kinds[kind].role == "cooler":
			for rotation in 4:
				var valid := true
				for anchor in [Vector2i(4, 4), Vector2i(2, 2), Vector2i(0, 0)]:
					valid = valid and compare_to_simulation(sample(kind, anchor, rotation))
				check("%s rotation %d matches simulation on open land and borders" % [kind, rotation], valid)
		else:
			check(kind + " has no positional effect", game.view.cooling_range_cells(sample(kind, Vector2i(4, 4), 0)).is_empty())
	menu._filter_btns.cool.pressed.emit()
	menu.button("C1").pressed.emit()
	var cooler := sample("C1", Vector2i(4, 4), 0)
	game.h_preview(cooler)
	await frames()
	if native:
		check("real placement draws four cooling cells and names them", game.view.cooling_range.size() == 4 and game.view.preview_tag.contains("相邻散热"))
		capture("02-placement-range")
	game.input.end_build()
	check("cooler placed through real model", game.session.submit("build", ["F01", "C1", 4, 4, 0]).ok)
	game.h_select(game.session.world.devices.back().id)
	await frames()
	if native:
		check("real selection draws same four cells and names them", game.view.cooling_range.size() == 4 and game.view.selection_model.tag.contains("相邻散热"))
		capture("03-selected-range")
	game.h_select(0)
	await frames()
	if native:
		check("clearing selection clears range", game.view.cooling_range.is_empty())
		# Draw the two later tiers from a separate, fully researched fixture. The live save stays intact.
		game.set_process(false)
		for kind in ["C2", "C3"]:
			var late: Dictionary = staged.duplicate(true)
			var device := World.new_device(game.cat, 1, kind, "F01", 4, 4, 1)
			late.devices = [device]
			late.next_device_id = 2
			game.view.set_world(late)
			game.view.selected = 1
			game.view.queue_redraw()
			await frames()
			var old_cells: Array = game.view.cooling_range.duplicate()
			check("rotated selection " + kind + " matches its cooling geometry", old_cells.size() > 4 and old_cells == game.view.cooling_range_cells(device))
			if kind == "C3": capture("04-rotated-cooling-tower")
			var moved := sample(kind, Vector2i(6, 5), 2)
			moved.self_id = 1
			game.view.set_preview(moved, true)
			await frames()
			check("rotated move preview " + kind + " replaces old cells", game.view.cooling_range != old_cells and game.view.cooling_range == game.view.cooling_range_cells(moved))
			game.view.set_preview({}, true)
		game.view.set_world(game.session.world)
	game.session.shutdown()
	var failed: int = checks.filter(func(c): return not c.ok).size()
	var file := FileAccess.open(out.path_join("result.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify({"checks": checks.size(), "failures": failed, "renderer": DisplayServer.get_name(), "window": str(DisplayServer.window_get_size()), "results": checks}, "  "))
	file.close()
	print("BUILD_INFLUENCE checks=%d failures=%d" % [checks.size(), failed])
	quit(1 if failed else 0)
