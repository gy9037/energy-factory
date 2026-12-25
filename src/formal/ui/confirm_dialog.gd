extends Control
## Plain confirmation overlay (M1 minimal version): heat repair, cancel repair, end of round.
## The host composes the text; nothing happens until Confirm. Cancel / Esc only close it.
## UI-IMPL-R3 S2 (T-06 / T-08 look): header (icon, title, "Esc 返回"), the text, a footer with the
## cancel button first and the gold confirm button last; the body takes its text height (scrolls when
## longer than the window allows). Behaviour, signals and node names (title / info / ok_btn /
## cancel_btn / box) unchanged.

const R3 = preload("res://src/formal/ui/r3_style.gd")
const UIArt = preload("res://src/formal/ui/ui_art.gd")
const PriceButton = preload("res://src/formal/ui/price_button.gd")

signal confirmed(tag: String)
signal closed

var tag := ""
var title: Label
var info: Label
var ok_btn: Button
var cancel_btn: Button
var dim: ColorRect
var box: PanelContainer
var icon: TextureRect
var esc_hint: Label
var _scroll: ScrollContainer
var _seps: Array = []
var stats_box: HBoxContainer


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	dim = ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)
	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(cc)
	box = PanelContainer.new()
	box.name = "Box"
	cc.add_child(box)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	box.add_child(v)
	var head := HBoxContainer.new()
	head.name = "Head"
	head.add_theme_constant_override("separation", 10)
	v.add_child(head)
	icon = TextureRect.new()
	icon.name = "Icon"
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(icon)
	title = Label.new()
	title.name = "Title"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	head.add_child(title)
	esc_hint = Label.new()
	esc_hint.name = "EscHint"
	esc_hint.text = "Esc 返回"
	head.add_child(esc_hint)
	_seps.append(_sep(v))
	# R3 S4 (SYS-PROGRESS): optional stat cards above the text (empty unless set_stats is called).
	stats_box = HBoxContainer.new()
	stats_box.name = "Stats"
	stats_box.add_theme_constant_override("separation", 10)
	stats_box.visible = false
	v.add_child(stats_box)
	# Keep actions visible at 1280x720 / UI 150%; long explanations wrap and scroll.
	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(_scroll)
	info = preload("res://src/formal/ui/money_label.gd").new()
	info.name = "Info"
	info.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(info)
	_seps.append(_sep(v))
	var hb := HBoxContainer.new()
	hb.name = "Footer"
	hb.alignment = BoxContainer.ALIGNMENT_END
	hb.add_theme_constant_override("separation", 10)
	v.add_child(hb)
	cancel_btn = Button.new()
	cancel_btn.name = "Cancel"
	cancel_btn.text = "返回"
	cancel_btn.pressed.connect(close)
	hb.add_child(cancel_btn)
	# R9g14 (C2-FLOW-REPAIR-MONEY): an amount on the confirm button is drawn as coin icon + value,
	# like the body; ok_btn.text keeps the authoritative plain text.
	ok_btn = PriceButton.new()
	ok_btn.name = "Confirm"
	ok_btn.pressed.connect(func(): confirmed.emit(tag))
	hb.add_child(ok_btn)
	resized.connect(_fit)
	_fit()


static func _sep(parent: Node) -> HSeparator:
	var h := HSeparator.new()
	parent.add_child(h)
	return h


func _fit() -> void:
	if box == null:
		return
	var s := get_theme_default_font_size() / 16.0
	box.custom_minimum_size = Vector2(minf(760 * s, maxf(0, size.x - 48)), 0)
	var modal = R3.grad(Color("#1B2C36"), Color("#101F29"), Color("#526772"), 1.0, 12, Vector4(24, 18, 24, 18))
	modal.modal_shadow = true
	box.add_theme_stylebox_override("panel", modal)
	icon.texture = UIArt.texture("icon-help", s)
	icon.custom_minimum_size = Vector2.ONE * roundi(26 * s)
	title.add_theme_font_override("font", R3.bold(get_theme_default_font()))
	title.add_theme_font_size_override("font_size", roundi(18 * s))
	title.add_theme_color_override("font_color", R3.C_TEXT)
	R3.muted(esc_hint, s, 13)
	info.add_theme_font_size_override("font_size", roundi(15 * s))
	info.add_theme_color_override("font_color", R3.C_TEXT)
	for b in [cancel_btn, ok_btn]:
		b.add_theme_font_size_override("font_size", roundi(15 * s))
	R3.primary(ok_btn, s, Vector4(14, 6, 14, 6))
	ok_btn.coin_size = 20 if s > 1.2 else (18 if s > 1.05 else 16)
	ok_btn.sync_foreground()
	R3.button(cancel_btn, s, Vector4(14, 6, 14, 6))
	_fit_body.call_deferred()


## The body takes its wrapped text height, capped so the header and footer stay in the window.
func _fit_body() -> void:
	if not is_inside_tree() or _scroll == null:
		return
	# Measure after a layout pass, when the label wraps at its real width (before it, an autowrap label
	# reports one glyph per line and the box would fill the window). A one-shot signal, not an await:
	# it is dropped with the node if the dialog is freed first.
	if not get_tree().process_frame.is_connected(_measure_body):
		get_tree().process_frame.connect(_measure_body, CONNECT_ONE_SHOT)


func _measure_body() -> void:
	if not is_inside_tree():
		return
	var s := get_theme_default_font_size() / 16.0
	var cap := maxf(48.0 * s, size.y - 48 - 190 * s - (stats_box.get_combined_minimum_size().y + 12 * s if stats_box.visible else 0.0))
	# Lines plus their spacing and a small slack, so text that fits never shows a scroll bar.
	var n := info.get_line_count()
	var h := float(n) * float(info.get_line_height()) + float(maxi(n - 1, 0) * info.get_theme_constant("line_spacing")) + 12.0 * s
	_scroll.custom_minimum_size.y = clampf(h, 40 * s, cap)


## Shows the dialog, or only updates its text when it is already open (the host re-composes it
## from the current world on every refresh; focus stays on Back).
## cancel_text: the design's back label of this dialog (FLOW / LAY: 返回草稿 / 继续维修 / 保留图纸 …).
func open(t: String, head: String, lines: PackedStringArray, ok_text: String, cancel_text := "返回") -> void:
	tag = t
	cancel_btn.text = cancel_text
	set_stats([])
	title.text = head
	info.text = "\n".join(lines)
	ok_btn.text = ok_text
	_set_ok_price(ok_text)
	_fit()
	if not visible:
		visible = true
		cancel_btn.grab_focus()


## "<prefix><amount> 金币" on the confirm button: the prefix, the coin icon and the amount (no parsing of
## any other text; a button without a trailing amount draws its text unchanged).
func _set_ok_price(ok_text: String) -> void:
	var rx := RegEx.new()
	rx.compile("^(.*?)([0-9][0-9,.]*) 金币$")
	var m := rx.search(ok_text)
	ok_btn.prefix = m.get_string(1) if m != null else ""
	ok_btn.set_price(m.get_string(2) if m != null else "")


## Stat cards [[caption, value], …] above the text (SYS-PROGRESS 本地成就 / 经营教程); [] hides them.
func set_stats(pairs: Array) -> void:
	for c in stats_box.get_children():
		stats_box.remove_child(c)
		c.queue_free()
	var s := get_theme_default_font_size() / 16.0
	for p in pairs:
		var card := PanelContainer.new()
		card.name = "Stat"
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", R3.flat(R3.C_CARD, Color("#3a4a54"), s, 8, Vector4(12, 10, 12, 10)))
		var cv := VBoxContainer.new()
		card.add_child(cv)
		var cap := Label.new()
		cap.name = "Caption"
		cap.text = p[0]
		R3.muted(cap, s, 12)
		cv.add_child(cap)
		var val := Label.new()
		val.name = "Value"
		val.text = p[1]
		val.add_theme_font_override("font", R3.bold(get_theme_default_font()))
		val.add_theme_font_size_override("font_size", roundi(18 * s))
		val.add_theme_color_override("font_color", R3.C_TEXT)
		cv.add_child(val)
		stats_box.add_child(card)
	stats_box.visible = not pairs.is_empty()
	if is_inside_tree():
		_fit_body()


func close() -> void:
	if visible:
		visible = false
		closed.emit()
