extends PanelContainer
## Selection / build / move detail panel (FT-03 minimal version; FT-08 redoes the information
## layer). The host composes the text; this panel only lays it out. Buttons never take keyboard
## focus, so they do not cancel a keyboard move on the map.

signal move_requested
signal clear_requested

var title: Label
var body: Label
var problems: Label
var hint: Label
var move_btn: Button
var clear_btn: Button


func _ready() -> void:
	var v := VBoxContainer.new()
	add_child(v)
	title = Label.new()
	title.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	v.add_child(title)
	body = Label.new()
	body.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	v.add_child(body)
	problems = Label.new()
	problems.name = "Problems"
	problems.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	problems.add_theme_color_override("font_color", Color("#ff8a7a"))
	v.add_child(problems)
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
	hint = Label.new()
	hint.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	hint.modulate = Color(1, 1, 1, 0.7)
	v.add_child(hint)


func show_info(t: String, lines: PackedStringArray, bad: PackedStringArray, h: String, can_move: bool, can_clear: bool) -> void:
	title.text = t
	body.text = "\n".join(lines)
	problems.text = "\n".join(bad)
	problems.visible = not bad.is_empty()
	hint.text = h
	move_btn.visible = can_move
	clear_btn.visible = can_clear
