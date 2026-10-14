extends Control
## Expansion purchase confirmation (FT-03 checklist §4.2; minimal version). Modal overlay that
## shows the five required items: new outline (every separate part, so the E2 one-cell fragment is
## visible), cell count, cost, every missing prerequisite, and the coins left after purchase.
## Confirm is disabled while any reason is listed; nothing is charged by opening or cancelling.

signal confirmed(eid: String)
signal closed

const GridBasis = preload("res://src/formal/ui/grid_basis.gd")
const FieldView = preload("res://src/formal/ui/field_view.gd")
const Reasons = preload("res://src/formal/ui/reasons.gd")
const World = preload("res://src/formal/model/world.gd")
const Dec = preload("res://src/formal/model/dec.gd")

var eid := ""
var title: Label
var outline_view: Control
var info: Label
var problems: Label
var ok_btn: Button
var cancel_btn: Button
var ui_scale := 1.0
var _cat = null
var _fid := ""
var _parts: Array = []


class Outline extends Control:
	var cat = null
	var fid := ""
	var parts: Array = []
	var bought: Array = []
	var cell := 12

	func _draw() -> void:
		if cat == null:
			return
		var f: Dictionary = cat.fields[fid]
		var mine := {}
		for p in parts:
			for c in p["cells"]:
				mine[c] = true
		for y in f["h"]:
			for x in f["w"]:
				var r := Rect2(x * cell, y * cell, cell, cell)
				var z: String = cat.zone(fid, x, y)
				var col := Color("#6e655c")
				if mine.has(Vector2i(x, y)):
					col = Color("#f2c14e")
				elif z == "0" or (f["zone_eid"].has(z) and f["zone_eid"][z] in bought):
					col = Color("#ebe7d9")
				elif f["zone_eid"].has(z):
					col = Color("#9aa3ab")
				draw_rect(r, col)
				draw_rect(r, Color(0, 0, 0, 0.25), false, 1.0)
		for p in parts:
			var inset := {}
			for c in p["cells"]:
				inset[c] = true
			for c in p["cells"]:
				var r := Rect2(c.x * cell, c.y * cell, cell, cell)
				if not inset.has(c + Vector2i.UP):
					draw_line(r.position, Vector2(r.end.x, r.position.y), Color("#b03a2e"), 2.0)
				if not inset.has(c + Vector2i.DOWN):
					draw_line(Vector2(r.position.x, r.end.y), r.end, Color("#b03a2e"), 2.0)
				if not inset.has(c + Vector2i.LEFT):
					draw_line(r.position, Vector2(r.position.x, r.end.y), Color("#b03a2e"), 2.0)
				if not inset.has(c + Vector2i.RIGHT):
					draw_line(Vector2(r.end.x, r.position.y), r.end, Color("#b03a2e"), 2.0)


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
	var pc := PanelContainer.new()
	pc.name = "Box"
	cc.add_child(pc)
	var v := VBoxContainer.new()
	pc.add_child(v)
	title = Label.new()
	v.add_child(title)
	outline_view = Outline.new()
	v.add_child(outline_view)
	info = Label.new()
	info.name = "Info"
	v.add_child(info)
	problems = Label.new()
	problems.name = "Problems"
	problems.add_theme_color_override("font_color", Color("#ff8a7a"))
	v.add_child(problems)
	var hb := HBoxContainer.new()
	hb.alignment = BoxContainer.ALIGNMENT_END
	v.add_child(hb)
	ok_btn = Button.new()
	ok_btn.name = "Confirm"
	ok_btn.text = "确认购买"
	ok_btn.pressed.connect(func(): confirmed.emit(eid))
	hb.add_child(ok_btn)
	cancel_btn = Button.new()
	cancel_btn.name = "Cancel"
	cancel_btn.text = "取消"
	cancel_btn.pressed.connect(close)
	hb.add_child(cancel_btn)


## Parts of expansion e (connected pieces of its zone), largest first.
static func parts_of(cat, fid: String, e: String) -> Array:
	var out: Array = []
	for comp in FieldView.zone_components(cat, fid):
		if comp["eid"] == e:
			out.append(comp)
	out.sort_custom(func(a, b): return a["cells"].size() > b["cells"].size())
	return out


static func _span(cells: Array) -> String:
	if cells.size() == 1:
		return GridBasis.coord(cells[0].x, cells[0].y)
	var lo: Vector2i = cells[0]
	var hi: Vector2i = cells[0]
	for c in cells:
		lo = Vector2i(mini(lo.x, c.x), mini(lo.y, c.y))
		hi = Vector2i(maxi(hi.x, c.x), maxi(hi.y, c.y))
	return "%s–%s 范围内" % [GridBasis.coord(lo.x, lo.y), GridBasis.coord(hi.x, hi.y)]


func open(cat, world: Dictionary, fid: String, e: String, reasons: Array) -> void:
	_cat = cat
	_fid = fid
	eid = e
	_parts = parts_of(cat, fid, e)
	var o: Outline = outline_view
	o.cat = cat
	o.fid = fid
	o.parts = _parts
	o.bought = World.field_rec(world, fid)["expansions_bought"]
	o.cell = roundi(12 * ui_scale)
	var f: Dictionary = cat.fields[fid]
	o.custom_minimum_size = Vector2(f["w"] * o.cell, f["h"] * o.cell)
	o.queue_redraw()
	title.text = "购买扩建 %s（%s）" % [e, cat.fields[fid]["name"]]
	set_world(world, reasons)
	visible = true
	cancel_btn.grab_focus()


## Re-evaluate against the current world (after a refused confirm, or a world change).
func set_world(world: Dictionary, reasons: Array) -> void:
	var n := 0
	var pieces: PackedStringArray = []
	for p in _parts:
		n += p["cells"].size()
		pieces.append("%d 格（%s）" % [p["cells"].size(), _span(p["cells"])])
	var cost: int = _cat.expansions[eid]["cost_C"]
	var have: int = Dec.coins_floor_C(World.coins_uC(world))
	var lines: PackedStringArray = []
	var outline := "新增轮廓：共 %d 块，" % _parts.size() + " + ".join(pieces)
	if _parts.size() > 1:
		var small: Array = _parts[_parts.size() - 1]["cells"]
		outline += "；含 %d 格分离地块 %s" % [small.size(), _span(small)]
	lines.append(outline)
	lines.append("新增可建格：%d 格" % n)
	var unit := " = %d 格 × %d C" % [n, cost / n] if n > 0 and cost % n == 0 else ""
	lines.append("费用：%d C%s" % [cost, unit])
	var pre: PackedStringArray = []
	for r in reasons:
		if r["code"] != "COINS_SHORT":
			pre.append(Reasons.text(_cat, r))
	lines.append("前置条件：" + ("全部满足" if pre.is_empty() else "缺 %d 项（见下）" % pre.size()))
	lines.append("当前金币 %d C，购买后剩余 %s" % [have, "%d C" % (have - cost) if have >= cost else "不足（还差 %d C）" % (cost - have)])
	info.text = "\n".join(lines)
	var bad: PackedStringArray = []
	for r in reasons:
		bad.append("· " + Reasons.text(_cat, r))
	problems.text = "无法购买：\n" + "\n".join(bad) if not bad.is_empty() else ""
	problems.visible = not bad.is_empty()
	ok_btn.disabled = not reasons.is_empty()


func close() -> void:
	if visible:
		visible = false
		closed.emit()
