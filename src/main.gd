extends Control

const Sim = preload("res://src/simulation.gd")
const Store = preload("res://src/save_store.gd")
var state: Dictionary = Sim.initial()
var store: FactorySaveStore
var clock_base_ms: int
var clock_base_utc: int
var boundary_ms: int
var save_tick: int = 0
var halted: bool = false
var info: Label
var message: Label
var build_button: Button
var auto_exit_seconds: int = 0
var elapsed_seconds: int = 0

func _ready() -> void:
	get_tree().auto_accept_quit = false
	var location := "user://"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--verification-dir="):
			location = arg.trim_prefix("--verification-dir=")
		if arg.begins_with("--verification-seconds="):
			auto_exit_seconds = int(arg.trim_prefix("--verification-seconds="))
	store = Store.new(location)
	var loaded: Dictionary = store.load_state()
	if loaded.has("state"):
		state = loaded.state
		save_tick = int(state.ticks)
	else:
		halted = true
	clock_base_ms = Time.get_ticks_msec()
	boundary_ms = clock_base_ms
	clock_base_utc = maxi(int(Time.get_unix_time_from_system()), store.anchor)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 32)
	add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 20)
	margin.add_child(column)
	var title := Label.new()
	title.text = "ENERGY FACTORY  /  P0"
	title.add_theme_font_size_override("font_size", 32)
	column.add_child(title)
	var caption := Label.new()
	caption.text = "Independent platform and save verification\nOne generator • automatic sale • local save only"
	column.add_child(caption)
	info = Label.new()
	info.add_theme_font_size_override("font_size", 26)
	column.add_child(info)
	build_button = Button.new()
	build_button.text = "Build generator — 40 coins"
	build_button.custom_minimum_size = Vector2(0, 54)
	build_button.pressed.connect(_build)
	column.add_child(build_button)
	var save_button := Button.new()
	save_button.text = "Save checkpoint"
	save_button.custom_minimum_size.y = 48
	save_button.pressed.connect(_save)
	column.add_child(save_button)
	message = Label.new()
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message.text = "P0 awards no offline income. Reopen preserves the last committed checkpoint."
	if loaded.status == "blocked":
		message.text = loaded.message
	elif loaded.get("recovered", false):
		message.text = "Recovered previous valid revision. Current files were preserved."
	column.add_child(message)
	var quit_button := Button.new()
	quit_button.text = "Save and exit"
	quit_button.pressed.connect(_quit_saved)
	column.add_child(quit_button)
	_update_ui()
	print("P0_READY revision=%d ticks=%d coins=%d" % [store.revision, state.ticks, state.coins])
	# Explicit test-only command uses the same UI handler, no alternate simulation.
	if OS.get_cmdline_user_args().has("--verification-build"):
		build_button.pressed.emit()

func _process(_delta: float) -> void:
	if halted:
		return
	var now := Time.get_ticks_msec()
	# P0 excludes offline settlement: a long OS suspend resets the clock, no catch-up.
	if now - boundary_ms > 5000:
		clock_base_ms = now
		boundary_ms = now
		clock_base_utc = maxi(int(Time.get_unix_time_from_system()), store.anchor)
	while now - boundary_ms >= 1000:
		state = Sim.advance(state, 1)
		boundary_ms += 1000
		elapsed_seconds += 1
		if state.ticks - save_tick >= 15:
			_save()
		if halted:
			break
	_update_ui()
	if auto_exit_seconds > 0 and elapsed_seconds >= auto_exit_seconds:
		_quit_saved()
	if auto_exit_seconds > 0 and elapsed_seconds == 295 and not has_meta("verification_shot"):
		set_meta("verification_shot", true)
		_capture_verification()

func _capture_verification() -> void:
	await RenderingServer.frame_post_draw
	var screenshot := store.path_for("verification.png")
	get_viewport().get_texture().get_image().save_png(screenshot)

func _build() -> void:
	if halted:
		return
	state = Sim.build(state)
	_save()
	_update_ui()

func _save() -> void:
	var utc_boundary: int = clock_base_utc + int((boundary_ms - clock_base_ms) / 1000)
	var result: Dictionary = store.commit(state, utc_boundary)
	if result.ok:
		if halted:
			halted = false
			clock_base_ms = Time.get_ticks_msec()
			boundary_ms = clock_base_ms
			clock_base_utc = maxi(int(Time.get_unix_time_from_system()), store.anchor)
		save_tick = int(state.ticks)
		message.text = "Saved revision %d at UTC %d. State and clock anchor committed together." % [store.revision, store.anchor]
		print("P0_SAVED revision=%d ticks=%d coins=%d anchor=%d" % [store.revision, state.ticks, state.coins, store.anchor])
	else:
		halted = true
		message.text = "NOT SAVED — simulation held at checkpoint boundary. " + result.message
		push_error(message.text)

func _quit_saved() -> void:
	_save()
	if not halted:
		get_tree().quit()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		_quit_saved()

func _update_ui() -> void:
	info.text = "Coins  %d\nStored energy  %d\nEnergy sold  %d\nSimulation seconds  %d" % [state.coins, state.energy, state.sold, state.ticks]
	build_button.disabled = bool(state.built) or halted
