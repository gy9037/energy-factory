extends PanelContainer
## Build menu (FT-03 minimal version; FT-08 redoes the information layer). One click on a kind
## enters BUILD mode, which persists until Esc or "结束建造" (FT-01 §8.1). Only unlocked kinds get
## a button; locked kinds are listed with the technology they need. Buttons never take keyboard
## focus, so map keys (R, Esc, arrows, Space) keep working while building.

signal kind_chosen(kind: String)
signal end_requested

var cat = null
var _list: VBoxContainer
var _locked: Label
var _end: Button
var _buttons := {}


func setup(catalog) -> void:
	cat = catalog
	for c in get_children():
		c.queue_free()
	_buttons.clear()
	var v := VBoxContainer.new()
	add_child(v)
	var t := Label.new()
	t.text = "建造"
	v.add_child(t)
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(_list)
	for k in cat.kind_order:
		var b := Button.new()
		b.name = "Kind_" + k
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.focus_mode = Control.FOCUS_NONE
		b.clip_text = true
		b.pressed.connect(_on_kind.bind(k))
		_list.add_child(b)
		_buttons[k] = b
	_locked = Label.new()
	_locked.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	_locked.modulate = Color(1, 1, 1, 0.65)
	_list.add_child(_locked)
	_end = Button.new()
	_end.name = "EndBuild"
	_end.text = "结束建造（Esc）"
	_end.focus_mode = Control.FOCUS_NONE
	_end.pressed.connect(func(): end_requested.emit())
	v.add_child(_end)


func _on_kind(k: String) -> void:
	kind_chosen.emit(k)


func button(k: String) -> Button:
	return _buttons.get(k)


## building: kind currently in BUILD mode ("" if none).
func refresh(world: Dictionary, editable: bool, building: String) -> void:
	if cat == null or world.is_empty():
		return
	var locked: PackedStringArray = []
	for k in cat.kind_order:
		var b: Button = _buttons[k]
		var kd: Dictionary = cat.kinds[k]
		var unlocked: bool = kd["unlock"] in world["researched"]
		b.visible = unlocked
		if not unlocked:
			locked.append("%s（需 %s）" % [k, kd["unlock"]])
			continue
		var mark := "▶ " if k == building else ""
		b.text = "%s%s %s  %d C · %d 格" % [mark, k, kd["name"], kd["purchase_C"], cat.cells(k, 0).size()]
		b.tooltip_text = "%s %s：%d C，占 %d 格（%s）" % [k, kd["name"], kd["purchase_C"], cat.cells(k, 0).size(), kd["shape_name"]]
		b.disabled = not editable
	_locked.text = "未解锁：" + "、".join(locked) if not locked.is_empty() else ""
	_end.visible = building != ""
