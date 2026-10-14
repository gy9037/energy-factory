extends Control
## Field map view (FT-03 checklist §6). One node draws terrain, land zones, grid lines,
## placeholder buildings, selection/preview overlays and the row/column header strips, all through
## GridBasis. Hit-testing uses the same basis and only real footprint cells (L/T holes miss, header
## strips miss). Visuals are temporary placeholders, not B01 art.

const GridBasis = preload("res://src/formal/ui/grid_basis.gd")
const World = preload("res://src/formal/model/world.gd")

const BASE_HDR_W := 30
const BASE_HDR_H := 22
const BASE_HDR_FS := 13
const LABEL_FS := 13
const C_BG := Color("#2b2f33")
const C_ROCK := Color("#6e655c")
const C_WATER := Color("#4f7fa6")
const C_TREE := Color("#4d6e45")
const C_LAND := Color("#ebe7d9")
const C_GRID := Color("#c6bfa9")
const C_ZONE := [Color("#bcd0ea"), Color("#ecc9ae"), Color("#cfe3c0")]
const C_ZONE_LINE := [Color("#8fa9cc"), Color("#c99f80"), Color("#9fbf8c")]
const C_HDR := Color("#1d2125")
const C_HDR_TXT := Color("#d6dbe0")
const C_HDR_HOT := Color("#f2c14e")
const C_EDGE := Color("#22262a")
const C_SEL := Color("#1d5fd1")
const C_OK := Color(0.18, 0.66, 0.33, 0.55)
const C_BAD := Color(0.86, 0.24, 0.2, 0.55)
const ROLE := {
	"generator": Color("#d98c3a"), "cooler": Color("#5fa8d3"), "storage": Color("#8a6fc0"),
	"customer": Color("#5fb36b"), "research": Color("#cdb84a"), "network": Color("#8e959c"),
}
const L_OUT := 0
const L_ROCK := 1
const L_WATER := 2
const L_TREE := 3
const L_LAND := 4
const L_ZONE := 10  # + index of the expansion in the field's list (unpurchased)

var cat = null
var fid := "F01"
var basis = null
var world: Dictionary = {}
var occ := PackedInt64Array()
var lands := PackedInt32Array()
var comps: Array = []  # [{eid, k, cells[]}] connected parts of every expansion zone
var selected := 0
var hover := GridBasis.NONE
var preview: Dictionary = {}
var preview_ok := true
var input = null  # MapInput
var last_p := Vector2.ZERO
var _pan_rem := Vector2.ZERO
var _placed := false
## False until the player pans or zooms; until then every resize re-centres the initial land, so a
## transient first layout size cannot leave the initial view off-centre.
var _user_view := false
## Header strips follow UI scale only; map cells follow map zoom only (Q-09 proposal).
var ui_scale := 1.0
var hdr_w := BASE_HDR_W
var hdr_h := BASE_HDR_H
var hdr_fs := BASE_HDR_FS

signal hover_changed(cell: Vector2i)


func set_ui_scale(s: float) -> void:
	ui_scale = s
	hdr_w = roundi(BASE_HDR_W * s)
	hdr_h = roundi(BASE_HDR_H * s)
	hdr_fs = roundi(BASE_HDR_FS * s)
	_fit()
	queue_redraw()


## Keep the view valid after a size or header change.
func _fit() -> void:
	if basis == null:
		return
	if not _user_view:
		_placed = false
		_place_initial()
	elif _placed:
		basis.clamp_to(map_rect())


func setup(catalog, field_id: String) -> void:
	cat = catalog
	fid = field_id
	var f: Dictionary = cat.fields[fid]
	if basis == null or basis.w != f["w"] or basis.h != f["h"]:
		basis = GridBasis.new(f["w"], f["h"])
		_placed = false
		_user_view = false
	comps = zone_components(cat, fid)
	clip_contents = true
	focus_mode = Control.FOCUS_CLICK
	mouse_filter = Control.MOUSE_FILTER_STOP
	_place_initial()


## Connected (4-neighbour) parts of every expansion zone, from the mask only.
static func zone_components(c, field_id: String) -> Array:
	var f: Dictionary = c.fields[field_id]
	var out: Array = []
	for k in f["expansions"].size():
		var eid: String = f["expansions"][k]
		var z: String = c.expansions[eid]["zone"]
		var seen := {}
		for y in f["h"]:
			for x in f["w"]:
				var s := Vector2i(x, y)
				if seen.has(s) or c.zone(field_id, x, y) != z:
					continue
				var cells: Array = []
				var todo: Array = [s]
				seen[s] = true
				while not todo.is_empty():
					var q: Vector2i = todo.pop_back()
					cells.append(q)
					for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
						var n: Vector2i = q + d
						if not seen.has(n) and c.zone(field_id, n.x, n.y) == z:
							seen[n] = true
							todo.append(n)
				cells.sort_custom(func(a, b): return a.y < b.y or (a.y == b.y and a.x < b.x))
				out.append({"eid": eid, "k": k, "cells": cells})
	return out


func set_world(w: Dictionary) -> void:
	world = w
	var f: Dictionary = cat.fields[fid]
	occ = World.occupancy(cat, w, fid)
	lands.resize(f["w"] * f["h"])
	var bought: Array = World.field_rec(w, fid)["expansions_bought"]
	for y in f["h"]:
		for x in f["w"]:
			var z: String = cat.zone(fid, x, y)
			var v := L_OUT
			match z:
				"^":
					v = L_ROCK
				"~":
					v = L_WATER
				"t":
					v = L_TREE
				"0":
					v = L_LAND
				_:
					var eid: String = f["zone_eid"].get(z, "")
					if eid == "":
						v = L_ROCK
					elif eid in bought:
						v = L_LAND
					else:
						v = L_ZONE + f["expansions"].find(eid)
			lands[y * f["w"] + x] = v
	queue_redraw()


## Map area (excludes the header strips).
func map_rect() -> Rect2i:
	return Rect2i(hdr_w, hdr_h, maxi(int(size.x) - hdr_w, 0), maxi(int(size.y) - hdr_h, 0))


func _place_initial() -> void:
	if _placed or basis == null or size.x < 1 or size.y < 1:
		return
	_placed = true
	var f: Dictionary = cat.fields[fid]
	# Initial view: 100 %, centred on the initial land (zone "0") bounding box.
	var lo := Vector2i(f["w"], f["h"])
	var hi := Vector2i(-1, -1)
	for y in f["h"]:
		for x in f["w"]:
			if cat.zone(fid, x, y) == "0":
				lo = Vector2i(mini(lo.x, x), mini(lo.y, y))
				hi = Vector2i(maxi(hi.x, x), maxi(hi.y, y))
	basis.zi = 1
	basis.center_on(Rect2i(lo, hi - lo + Vector2i.ONE), map_rect())
	queue_redraw()


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_RESIZED:
			_fit()
			queue_redraw()
		NOTIFICATION_FOCUS_EXIT, NOTIFICATION_WM_WINDOW_FOCUS_OUT, NOTIFICATION_APPLICATION_FOCUS_OUT:
			if input != null:
				input.focus_lost()
		NOTIFICATION_MOUSE_EXIT:
			_set_hover(GridBasis.NONE)


func _set_hover(h: Vector2i) -> void:
	if h != hover:
		hover = h
		queue_redraw()
		hover_changed.emit(h)


## Cell hit at view point p: NONE over the header strips or outside the field.
func hit_cell(p: Vector2) -> Vector2i:
	if p.x < hdr_w or p.y < hdr_h or p.x >= size.x or p.y >= size.y:
		return GridBasis.NONE
	return basis.cell_at(p)


func occ_at(c: Vector2i) -> int:
	if c == GridBasis.NONE or c.x < 0 or c.y < 0 or c.x >= basis.w or c.y >= basis.h:
		return 0
	return occ[c.y * basis.w + c.x]


func pan_by(d: Vector2) -> void:
	var t := d + _pan_rem
	var step := Vector2i(roundi(t.x), roundi(t.y))
	_pan_rem = t - Vector2(step)
	basis.origin += step
	basis.clamp_to(map_rect())
	_user_view = true
	queue_redraw()


func zoom_step(p: Vector2, dir: int) -> bool:
	var before: int = basis.zi
	basis.zoom_at(p, basis.zi + dir)
	if basis.zi == before:
		return false
	basis.clamp_to(map_rect())
	_user_view = true
	queue_redraw()
	return true


func set_preview(p: Dictionary, ok: bool) -> void:
	preview = p
	preview_ok = ok
	queue_redraw()


func _process(_dt: float) -> void:
	if input != null and input.st == input.PRESS_DEVICE:
		input.tick(last_p)


func _gui_input(ev: InputEvent) -> void:
	if input == null or basis == null:
		return
	if ev is InputEventKey:
		if input.key(ev.keycode, ev.pressed, ev.echo):
			accept_event()
	elif ev is InputEventMouseMotion:
		last_p = ev.position
		_set_hover(hit_cell(ev.position))
		input.motion(ev.position)
		accept_event()
	elif ev is InputEventMouseButton:
		last_p = ev.position
		match ev.button_index:
			MOUSE_BUTTON_LEFT:
				if ev.pressed:
					grab_focus()
					input.left_down(ev.position)
				else:
					input.left_up(ev.position)
			MOUSE_BUTTON_MIDDLE:
				if ev.pressed:
					input.middle_down(ev.position)
				else:
					input.middle_up(ev.position)
			MOUSE_BUTTON_RIGHT:
				if ev.pressed:
					input.right_down()
			MOUSE_BUTTON_WHEEL_UP:
				if ev.pressed:
					input.wheel(ev.position, 1)
			MOUSE_BUTTON_WHEEL_DOWN:
				if ev.pressed:
					input.wheel(ev.position, -1)
		accept_event()


func _visible_range() -> Rect2i:
	var cs: Vector2i = basis.cell_size()
	var x0 := clampi(floori(float(hdr_w - basis.origin.x) / cs.x), 0, basis.w - 1)
	var y0 := clampi(floori(float(hdr_h - basis.origin.y) / cs.y), 0, basis.h - 1)
	var x1 := clampi(floori((size.x - basis.origin.x) / cs.x), 0, basis.w - 1)
	var y1 := clampi(floori((size.y - basis.origin.y) / cs.y), 0, basis.h - 1)
	return Rect2i(x0, y0, x1 - x0 + 1, y1 - y0 + 1)


## Top-left text position of a column / row header label (shared by drawing and T-10).
func col_label_pos(x: int) -> Vector2:
	var font := get_theme_default_font()
	var t := GridBasis.col_label(x)
	var tw := font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, hdr_fs).x
	return Vector2(roundf(basis.col_center(x) - tw * 0.5), roundf((hdr_h + font.get_ascent(hdr_fs) - font.get_descent(hdr_fs)) * 0.5))


func row_label_pos(y: int) -> Vector2:
	var font := get_theme_default_font()
	var t := GridBasis.row_label(y)
	var tw := font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, hdr_fs).x
	var mid: float = basis.row_center(y)
	return Vector2(roundf((hdr_w - tw) * 0.5), roundf(mid + (font.get_ascent(hdr_fs) - font.get_descent(hdr_fs)) * 0.5))


## Visual centre of a header label as drawn (x for columns, y for rows).
func col_label_center(x: int) -> float:
	var font := get_theme_default_font()
	return col_label_pos(x).x + font.get_string_size(GridBasis.col_label(x), HORIZONTAL_ALIGNMENT_LEFT, -1, hdr_fs).x * 0.5


func row_label_center(y: int) -> float:
	var font := get_theme_default_font()
	return row_label_pos(y).y - (font.get_ascent(hdr_fs) - font.get_descent(hdr_fs)) * 0.5


func _rect(c: Vector2i) -> Rect2:
	return Rect2(basis.cell_rect(c.x, c.y))


func _outline(cells: Array, col: Color, width: float) -> void:
	var inset := {}
	for c in cells:
		inset[c] = true
	for c in cells:
		var r := _rect(c)
		if not inset.has(c + Vector2i.UP):
			draw_line(r.position, Vector2(r.end.x, r.position.y), col, width)
		if not inset.has(c + Vector2i.DOWN):
			draw_line(Vector2(r.position.x, r.end.y), r.end, col, width)
		if not inset.has(c + Vector2i.LEFT):
			draw_line(r.position, Vector2(r.position.x, r.end.y), col, width)
		if not inset.has(c + Vector2i.RIGHT):
			draw_line(Vector2(r.end.x, r.position.y), r.end, col, width)


func _arrow(center: Vector2, rot: int, s: float, col: Color) -> void:
	var pts := [Vector2(0, -1), Vector2(0.75, 0.6), Vector2(-0.75, 0.6)]
	var out := PackedVector2Array()
	for q in pts:
		out.append(center + q.rotated(PI * 0.5 * rot) * s)
	draw_colored_polygon(out, col)


func _label_cell(cells: Array) -> Vector2i:
	var best: Vector2i = cells[0]
	for c in cells:
		if c.y < best.y or (c.y == best.y and c.x < best.x):
			best = c
	return best


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), C_BG)
	if basis == null or cat == null or world.is_empty():
		return
	var font := get_theme_default_font()
	var vr := _visible_range()
	var fw: int = basis.w
	# Terrain, land, unpurchased zones, grid lines (grid only on land cells).
	for y in range(vr.position.y, vr.end.y):
		for x in range(vr.position.x, vr.end.x):
			var r := Rect2(basis.cell_rect(x, y))
			var l := lands[y * fw + x]
			match l:
				L_ROCK:
					draw_rect(r, C_ROCK)
				L_WATER:
					draw_rect(r, C_WATER)
				L_TREE:
					draw_rect(r, C_TREE)
				L_LAND:
					draw_rect(r, C_LAND)
					draw_rect(r, C_GRID, false, 1.0)
				_:
					if l >= L_ZONE:
						var k: int = (l - L_ZONE) % C_ZONE.size()
						draw_rect(r, C_ZONE[k])
						draw_rect(r.grow(-3), C_ZONE_LINE[k], false, 1.0)
	# Unpurchased segment outlines and labels (every part, so the E2 one-cell fragment shows).
	var f: Dictionary = cat.fields[fid]
	var first := {}
	for comp in comps:
		var eid: String = comp["eid"]
		if eid in World.field_rec(world, fid)["expansions_bought"]:
			continue
		var k: int = comp["k"] % C_ZONE.size()
		_outline(comp["cells"], C_ZONE_LINE[k].darkened(0.35), 2.0)
		var lc: Vector2i = comp["cells"][0]
		var r := _rect(lc)
		var short: String = eid.get_slice("-", 1)
		var txt := short
		if not first.has(eid):
			first[eid] = true
			txt = "%s 未购 %d C" % [short, cat.expansions[eid]["cost_C"]] if comp["cells"].size() > 1 else short
		draw_string(font, r.position + Vector2(4, 4 + font.get_ascent(LABEL_FS)), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, LABEL_FS, C_ZONE_LINE[k].darkened(0.55))
	# Devices (real footprint cells only; L/T holes stay empty).
	var moving: int = preview.get("self_id", 0)
	for d in world["devices"]:
		if d["field"] != fid:
			continue
		var cells := World.placed_cells(cat, d["kind"], d["x"], d["y"], d["rot"])
		var col: Color = ROLE.get(cat.kinds[d["kind"]]["role"], Color.GRAY)
		if d["id"] == moving:
			col.a = 0.35
		for c in cells:
			draw_rect(_rect(c).grow(-1), col)
		_outline(cells, C_EDGE, 2.0)
		var lc := _label_cell(cells)
		var r := _rect(lc)
		draw_string(font, r.position + Vector2(5, 4 + font.get_ascent(LABEL_FS)), d["kind"], HORIZONTAL_ALIGNMENT_LEFT, -1, LABEL_FS, C_EDGE)
		_arrow(r.position + Vector2(r.size.x - 12, 14), d["rot"], 7.0, C_EDGE)
		if d.get("repair") != null:
			draw_string(font, r.position + Vector2(5, r.size.y - 6), "维修中", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, C_EDGE)
	if selected != 0:
		var sd := World.device(world, selected)
		if not sd.is_empty() and sd["field"] == fid:
			_outline(World.placed_cells(cat, sd["kind"], sd["x"], sd["y"], sd["rot"]), C_SEL, 4.0)
	# Preview (build or move).
	if not preview.is_empty():
		var pc := World.placed_cells(cat, preview["kind"], preview["x"], preview["y"], preview["rot"])
		var pcol := C_OK if preview_ok else C_BAD
		for c in pc:
			draw_rect(_rect(c), pcol)
		_outline(pc, pcol.darkened(0.4), 3.0)
		var lc := _label_cell(pc)
		var r := _rect(lc)
		draw_string(font, r.position + Vector2(5, 4 + font.get_ascent(LABEL_FS)), preview["kind"], HORIZONTAL_ALIGNMENT_LEFT, -1, LABEL_FS, Color.WHITE)
		_arrow(r.position + Vector2(r.size.x - 12, 14), preview["rot"], 7.0, Color.WHITE)
	if hover != GridBasis.NONE:
		draw_rect(_rect(hover), Color(1, 1, 1, 0.9), false, 2.0)
	# Header strips (follow the map on one axis each; size follows UI scale, not map zoom).
	draw_rect(Rect2(0, 0, size.x, hdr_h), C_HDR)
	draw_rect(Rect2(0, 0, hdr_w, size.y), C_HDR)
	for x in range(vr.position.x, vr.end.x):
		if basis.col_center(x) < hdr_w:
			continue
		var hot := hover.x == x
		draw_string(font, col_label_pos(x), GridBasis.col_label(x), HORIZONTAL_ALIGNMENT_LEFT, -1, hdr_fs, C_HDR_HOT if hot else C_HDR_TXT)
	for y in range(vr.position.y, vr.end.y):
		if basis.row_center(y) < hdr_h:
			continue
		var hot := hover.y == y
		draw_string(font, row_label_pos(y), GridBasis.row_label(y), HORIZONTAL_ALIGNMENT_LEFT, -1, hdr_fs, C_HDR_HOT if hot else C_HDR_TXT)
	draw_rect(Rect2(0, 0, hdr_w, hdr_h), C_HDR)
	draw_string(font, Vector2(2, hdr_h - roundi(6 * ui_scale)), "%d%%" % basis.zoom_pct(), HORIZONTAL_ALIGNMENT_LEFT, hdr_w - 2, roundi(10 * ui_scale), C_HDR_TXT)
