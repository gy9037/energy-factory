extends PanelContainer
## Selection / build / move detail panel (FT-03 minimal version; FT-08 redoes the information
## layer). The host composes the text; this panel only lays it out. Buttons never take keyboard
## focus, so they do not cancel a keyboard move on the map. M1 adds the generator row (repair,
## cancel repair, 暂停发电/恢复发电) and a separate heat-risk warning line. FT09 B04 adds the state
## rows (icon + Chinese text per real condition, setting, repair progress or storage flow); an
## animated row (storage flow) steps its frames on a visual clock unless reduced_motion.

signal move_requested
signal clear_requested
signal repair_requested
signal cancel_repair_requested
signal gen_toggle_requested
signal upgrade_requested

var title: Label
var body: Label
var problems: Label
var warn: Label
var hint: Label
var move_btn: Button
var clear_btn: Button
var repair_btn: Button
var cancel_repair_btn: Button
var gen_btn: Button
var upgrade_btn: Button
var states: VBoxContainer
var reduced_motion := false
var _rows: Array = []
## [TextureRect, frame paths, fps] of the animated rows.
var _anim: Array = []
var _anim_t := 0.0


func _ready() -> void:
	var v := VBoxContainer.new()
	add_child(v)
	title = Label.new()
	title.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	v.add_child(title)
	# Details and long risk explanations may scroll; repair/pause actions stay in view.
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)
	var details := VBoxContainer.new()
	details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(details)
	states = VBoxContainer.new()
	states.name = "States"
	states.visible = false
	details.add_child(states)
	body = Label.new()
	body.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	details.add_child(body)
	problems = Label.new()
	problems.name = "Problems"
	problems.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	problems.add_theme_color_override("font_color", Color("#ff8a7a"))
	details.add_child(problems)
	warn = Label.new()
	warn.name = "Warn"
	warn.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	warn.add_theme_color_override("font_color", Color("#f2c14e"))
	details.add_child(warn)
	var hb := HBoxContainer.new()
	v.add_child(hb)
	move_btn = Button.new()
	move_btn.name = "MoveBtn"
	move_btn.text = "移动（M）"
	move_btn.focus_mode = Control.FOCUS_NONE
	move_btn.pressed.connect(func(): move_requested.emit())
	hb.add_child(move_btn)
	clear_btn = Button.new()
	clear_btn.name = "ClearBtn"
	clear_btn.text = "取消选中"
	clear_btn.focus_mode = Control.FOCUS_NONE
	clear_btn.pressed.connect(func(): clear_requested.emit())
	hb.add_child(clear_btn)
	# Generator row (FT-01 §1, §4): repair / cancel repair / single-unit switch.
	var gb := HFlowContainer.new()
	gb.name = "GenButtons"
	v.add_child(gb)
	repair_btn = _btn(gb, "RepairBtn", repair_requested)
	cancel_repair_btn = _btn(gb, "CancelRepairBtn", cancel_repair_requested)
	cancel_repair_btn.text = "取消维修…"
	gen_btn = _btn(gb, "GenBtn", gen_toggle_requested)
	upgrade_btn = _btn(v, "UpgradeBtn", upgrade_requested)
	hint = Label.new()
	hint.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	hint.modulate = Color(1, 1, 1, 0.7)
	details.add_child(hint)


## `w`: risk warnings (heat), shown apart from the refusal reasons in `bad`.
func show_info(t: String, lines: PackedStringArray, bad: PackedStringArray, h: String, can_move: bool, can_clear: bool,
		w: PackedStringArray = PackedStringArray()) -> void:
	title.text = t
	body.text = "\n".join(lines)
	problems.text = "\n".join(bad)
	problems.visible = not bad.is_empty()
	warn.text = "\n".join(w)
	warn.visible = not w.is_empty()
	hint.text = h
	move_btn.visible = can_move
	clear_btn.visible = can_clear
	show_gen({})
	show_upgrade({})


## State rows: [{"icons": [res path, ...] (one = still, several = animation frames), "fps",
## "size" (Vector2, px), "text"}]; [] hides them. The host sets them on every panel refresh; the
## same rows again keep the current nodes and animation.
func show_states(rows: Array) -> void:
	if rows == _rows:
		return
	_rows = rows.duplicate(true)
	for c in states.get_children():
		states.remove_child(c)
		c.queue_free()
	_anim.clear()
	for r in rows:
		var hb := HBoxContainer.new()
		# No icon (stopped / pending flow): an empty slot of the same size keeps the text aligned.
		var tr := TextureRect.new()
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.custom_minimum_size = r["size"]
		tr.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		if not r["icons"].is_empty():
			tr.texture = load(r["icons"][0])
		tr.tooltip_text = r["text"]
		hb.add_child(tr)
		var l := Label.new()
		l.text = r["text"]
		l.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		hb.add_child(l)
		states.add_child(hb)
		if r["icons"].size() > 1:
			_anim.append([tr, r["icons"], r.get("fps", 8.0)])
	states.visible = not rows.is_empty()
	_step_anim()


func _process(dt: float) -> void:
	if _anim.is_empty() or reduced_motion:
		return
	_anim_t += dt
	_step_anim()


## Animated rows show frame floor(clock x fps) mod n (frame 0 when reduced_motion).
func _step_anim() -> void:
	for a in _anim:
		var n: int = a[1].size()
		var i := 0 if reduced_motion else int(_anim_t * a[2]) % n
		var t: Texture2D = load(a[1][i])
		if a[0].texture != t:
			a[0].texture = t


func show_upgrade(u: Dictionary) -> void:
	upgrade_btn.visible = not u.is_empty()
	upgrade_btn.text = u.get("text", "")
	upgrade_btn.disabled = not u.get("enabled",false)


func _btn(parent: Node, n: String, sig: Signal) -> Button:
	var b := Button.new()
	b.name = n
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(func(): sig.emit())
	parent.add_child(b)
	return b


## Generator buttons; {} hides them (non-G devices get no repair entry). Keys: repair_text,
## repair_on (visible), repair_ok (enabled), cancel_on, gen_text, gen_ok.
func show_gen(g: Dictionary) -> void:
	repair_btn.visible = g.get("repair_on", false)
	repair_btn.text = g.get("repair_text", "")
	repair_btn.disabled = not g.get("repair_ok", false)
	cancel_repair_btn.visible = g.get("cancel_on", false)
	cancel_repair_btn.disabled = not g.get("cancel_ok", false)
	gen_btn.visible = g.has("gen_text")
	gen_btn.text = g.get("gen_text", "")
	gen_btn.disabled = not g.get("gen_ok", false)
