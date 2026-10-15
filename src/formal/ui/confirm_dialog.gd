extends Control
## Plain confirmation overlay (M1 minimal version): heat repair, cancel repair, end of round.
## The host composes the text; nothing happens until Confirm. Cancel / Esc only close it.

signal confirmed(tag: String)
signal closed

var tag := ""
var title: Label
var info: Label
var ok_btn: Button
var cancel_btn: Button
var box: PanelContainer


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.45)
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
	box.add_child(v)
	title = Label.new()
	title.name = "Title"
	v.add_child(title)
	# Keep actions visible at 1280x720 / UI 150%; long explanations wrap and scroll.
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)
	info = Label.new()
	info.name = "Info"
	info.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(info)
	var hb := HBoxContainer.new()
	hb.alignment = BoxContainer.ALIGNMENT_END
	v.add_child(hb)
	ok_btn = Button.new()
	ok_btn.name = "Confirm"
	ok_btn.pressed.connect(func(): confirmed.emit(tag))
	hb.add_child(ok_btn)
	cancel_btn = Button.new()
	cancel_btn.name = "Cancel"
	cancel_btn.text = "返回"
	cancel_btn.pressed.connect(close)
	hb.add_child(cancel_btn)
	resized.connect(_fit)
	_fit()


func _fit() -> void:
	if box == null:
		return
	var scale_ := get_theme_default_font_size() / 16.0
	box.custom_minimum_size = Vector2(minf(800 * scale_, maxf(0, size.x - 48)),
		minf(440 * scale_, maxf(0, size.y - 48)))


## Shows the dialog, or only updates its text when it is already open (the host re-composes it
## from the current world on every refresh; focus stays on Back).
func open(t: String, head: String, lines: PackedStringArray, ok_text: String) -> void:
	tag = t
	title.text = head
	info.text = "\n".join(lines)
	ok_btn.text = ok_text
	_fit()
	if not visible:
		visible = true
		cancel_btn.grab_focus()


func close() -> void:
	if visible:
		visible = false
		closed.emit()
