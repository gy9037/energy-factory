extends Control
## Field map view (FT-03 checklist §6; M1 art). One node draws terrain, land zones, buildings,
## status icons, selection/preview overlays and the row/column header strips, all through
## GridBasis. Hit-testing uses the same basis and only real footprint cells (L/T holes miss, header
## strips miss); the art never changes what a click hits. M1 draws the FT09 B01/B02 v004 sources
## (assets/formal/art-v004, geometry in art_v004.gd): one display scale 0.96 x map zoom maps the
## 100x75 art cell onto the 96x72 game cell, and the source placement anchor lands exactly on the
## footprint's top-left cell. Day/night is visual only (theme_for_hour, set by the host).
## A field listed in field_art.gd (FT09 whole-field composite, e.g. F01 v006) draws that one image over
## its map rect instead of the per-cell terrain; ground truth (buildable, zones, hits) stays the FT-01
## mask, whatever the picture shows.

const GridBasis = preload("res://src/formal/ui/grid_basis.gd")
const World = preload("res://src/formal/model/world.gd")
const Thermal = preload("res://src/formal/model/thermal.gd")
const Art = preload("res://src/formal/ui/art_v004.gd")
const ArtV005 = preload("res://src/formal/ui/art_v005.gd")
const FieldArt = preload("res://src/formal/ui/field_art.gd")

const BASE_HDR_W := 30
const BASE_HDR_H := 22
const BASE_HDR_FS := 13
const LABEL_FS := 13
const C_BG := Color("#2b2f33")
const C_WATER := Color("#4f7fa6")
const C_TREE := Color("#4d6e45")
## Rock ground under the outcrop tiles (B01 v004 authoring TERRAIN rockDark).
const C_ROCK := {"day": Color("#657367"), "night": Color("#3e4b50")}
const C_ZONE_LINE := [Color("#8fa9cc"), Color("#c99f80"), Color("#9fbf8c")]
const C_HDR := Color("#1d2125")
const C_HDR_TXT := Color("#d6dbe0")
const C_HDR_HOT := Color("#f2c14e")
const C_SEL := Color("#1d5fd1")
const C_OK := Color(0.18, 0.66, 0.33, 0.45)
const C_BAD := Color(0.86, 0.24, 0.2, 0.45)
const C_TAG := Color(0.08, 0.1, 0.12, 0.72)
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
var build_mode := false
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
## "day" or "night": picks the art variant only.
## (Not Control.theme, which is the UI Theme resource.)
var art_theme := "day"
var _tex := {}
## Whole-field composite of the current field (null = per-cell B01 v004 terrain). Day only: no night
## terrain has been delivered, so it is drawn unchanged in both themes.
var _whole: Texture2D = null

signal hover_changed(cell: Vector2i)


## Local clock rule (as P5): 06:00 <= t < 18:00 is day.
static func theme_for_hour(h: int) -> String:
	return "day" if h >= 6 and h < 18 else "night"


func set_art_theme(t: String) -> void:
	if t != art_theme:
		art_theme = t
		queue_redraw()


func _texture(p: String) -> Texture2D:
	if not _tex.has(p):
		_tex[p] = load(p)
	return _tex[p]


## Texture under assets/formal/art-v004/, e.g. "terrain/meadow-floor" (theme and version appended).
func art(name: String) -> Texture2D:
	return _texture("%s%s-%s-v004.svg" % [Art.DIR, name, art_theme])


## v005 entry of this kind/rotation/theme, or null (art_v004 is drawn; see art_v005.gd).
func _v005(kind: String, rot: int) -> Variant:
	return ArtV005.MAP.get("%s-r%d-%s" % [kind, rot * 90, art_theme])


func building_art(kind: String, rot: int) -> Texture2D:
	var o: Variant = _v005(kind, rot)
	if o != null:
		return _texture(o[0])
	return art("buildings/%s-r%d" % [kind.to_lower(), rot * 90])


## [canvas w, h, placement anchor x, y, status anchor x, y] of the source building_art draws.
func building_geom(kind: String, rot: int) -> Array:
	var o: Variant = _v005(kind, rot)
	return o.slice(1) if o != null else Art.GEOM[kind][rot]


## Display scale from art units to view px (one source: 0.96 x map zoom).
func art_scale() -> float:
	return Art.RATIO * basis.zoom_pct() / 100.0


## Sprite rect of a building whose footprint top-left cell is (x, y): the source placement anchor
## sits exactly on that cell's top-left corner.
func sprite_rect(kind: String, x: int, y: int, rot: int) -> Rect2:
	var g: Array = building_geom(kind, rot)
	var s := art_scale()
	return Rect2(Vector2(basis.cell_pos(x, y)) - Vector2(g[2], g[3]) * s, Vector2(g[0], g[1]) * s)


## Status icon rect: the 30x30 source icon's top-left at the source status anchor.
func status_rect(kind: String, x: int, y: int, rot: int) -> Rect2:
	var g: Array = building_geom(kind, rot)
	var s := art_scale()
	return Rect2(sprite_rect(kind, x, y, rot).position + Vector2(g[4], g[5]) * s, Vector2.ONE * Art.STATE_SIZE * s)


## Map icon of a generator row ("" = none): one icon, most urgent first; the panel lists the rest.
## Non-generator rows carry status = null (World.COLS).
static func status_icon(d: Dictionary) -> String:
	if d["status"] == null:
		return ""
	if d["repair"] != null:
		return "repairing"
	if d["status"] == "heat_broken":
		return "heat-broken"
	if d["status"] == "normal_expired":
		return "normal-expired"
	if d["heat_mH"] > Thermal.OVERHEAT_MH:
		return "overheat"
	if not d["gen_on"]:
		return "paused"
	return ""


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
	_whole = load(FieldArt.WHOLE[fid]) if FieldArt.WHOLE.has(fid) else null
	clip_contents = true
	# SVGs are imported at 2x with mipmaps; zoom 75 % draws them at 0.36 of the texture.
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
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


## Painter's order: footprint bottom row, then left column, then id.
func _draw_key(d: Dictionary) -> Array:
	var bb: Vector2i = cat.size(d["kind"], d["rot"])
	return [d["y"] + bb.y, d["x"], d["id"]]


## Small dark chip with white text; `right` anchors the chip's top-right corner at p.
func _tag(font: Font, p: Vector2, txt: String, right := false) -> void:
	var sz := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, LABEL_FS)
	var box := Rect2(p - Vector2(sz.x + 8 if right else 0, 0), Vector2(sz.x + 8, font.get_height(LABEL_FS) + 2))
	draw_rect(box, C_TAG)
	draw_string(font, box.position + Vector2(4, 1 + font.get_ascent(LABEL_FS)), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, LABEL_FS, Color.WHITE)


func _label_cell(cells: Array) -> Vector2i:
	var best: Vector2i = cells[0]
	for c in cells:
		if c.y < best.y or (c.y == best.y and c.x < best.x):
			best = c
	return best


## Land availability marks are transient building aids, never normal terrain decoration.
func _placement_mark(r: Rect2, available: bool) -> void:
	var p := r.position + r.size*Vector2(0.8,0.78)
	var s := minf(r.size.x,r.size.y)*0.12
	var col := Color(0.12,0.42,0.2,0.85) if available else Color(0.62,0.22,0.18,0.85)
	if available:
		draw_line(p+Vector2(-s,0),p+Vector2(-s*0.2,s*0.65),col,2,true)
		draw_line(p+Vector2(-s*0.2,s*0.65),p+Vector2(s,-s*0.7),col,2,true)
	else:
		draw_line(p-Vector2(s,s),p+Vector2(s,s),col,2,true)
		draw_line(p+Vector2(-s,s),p+Vector2(s,-s),col,2,true)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), C_BG)
	if basis == null or cat == null or world.is_empty():
		return
	var font := get_theme_default_font()
	var vr := _visible_range()
	var fw: int = basis.w
	var s := art_scale()
	# Terrain. With a whole-field composite: the image once over the map rect (anchor cell (0,0), same
	# 0.96 x zoom as the sprites), then only the runtime layers per cell: weak grid corners on owned
	# land, the purchase overlay on unpurchased zones. Otherwise the B01 v004 components: meadow +
	# grid corners on land, the purchase overlay on unpurchased zones, outcrops on rock with a fringe
	# above buildable ground.
	if _whole != null:
		draw_texture_rect(_whole, Rect2(Vector2(basis.cell_pos(0, 0)), Vector2(basis.map_size())), false)
	for y in range(vr.position.y, vr.end.y):
		for x in range(vr.position.x, vr.end.x):
			var r := Rect2(basis.cell_rect(x, y))
			var l := lands[y * fw + x]
			if _whole != null:
				if l == L_LAND:
					draw_texture_rect(art("terrain/land-grid-corners"), r, false)
				elif l >= L_ZONE:
					draw_texture_rect(art("terrain/land-purchase-overlay"), r, false)
				if build_mode:
					_placement_mark(r, l == L_LAND and occ[y * fw + x] == 0)
				continue
			match l:
				L_ROCK:
					draw_rect(r, C_ROCK[art_theme])
					draw_texture_rect(art("terrain/rock-outcrop"), r, false)
					if y + 1 < basis.h and (lands[(y + 1) * fw + x] == L_LAND or lands[(y + 1) * fw + x] >= L_ZONE):
						draw_texture_rect(art("terrain/rock-fringe"), r, false)
				L_WATER:
					draw_rect(r, C_WATER)
				L_TREE:
					draw_rect(r, C_TREE)
				L_LAND:
					draw_texture_rect(art("terrain/meadow-floor"), r, false)
					if (x * 5 + y * 11) % 6 == 0:
						draw_texture_rect(art("terrain/grass-cluster"), Rect2(r.position + Vector2(8, 2) * s, Vector2(50, 37.5) * s), false)
					draw_texture_rect(art("terrain/land-grid-corners"), r, false)
				_:
					if l >= L_ZONE:
						draw_texture_rect(art("terrain/meadow-floor"), r, false)
						draw_texture_rect(art("terrain/land-purchase-overlay"), r, false)
			if build_mode:
				_placement_mark(r,l == L_LAND and occ[y*fw+x] == 0)
	# Unpurchased segment outlines and labels (every part, so the E2 one-cell fragment shows).
	var first := {}
	for comp in comps:
		var eid: String = comp["eid"]
		if eid in World.field_rec(world, fid)["expansions_bought"]:
			continue
		var k: int = comp["k"] % C_ZONE_LINE.size()
		_outline(comp["cells"], C_ZONE_LINE[k].darkened(0.35), 2.0)
		var lc: Vector2i = comp["cells"][0]
		var r := _rect(lc)
		var short: String = eid.get_slice("-", 1)
		var txt := short
		if not first.has(eid):
			first[eid] = true
			txt = "%s 未购 %d C" % [short, cat.expansions[eid]["cost_C"]] if comp["cells"].size() > 1 else short
		_tag(font, r.position + Vector2(4, 4), txt)
	# Buildings, back to front (lower footprint bottom first) so tall sprites overlap correctly.
	var moving: int = preview.get("self_id", 0)
	var devs: Array = []
	for d in world["devices"]:
		if d["field"] == fid:
			devs.append(d)
	devs.sort_custom(func(a, b): return _draw_key(a) < _draw_key(b))
	for d in devs:
		var mod := Color(1, 1, 1, 0.35 if d["id"] == moving else 1.0)
		draw_texture_rect(building_art(d["kind"], d["rot"]), sprite_rect(d["kind"], d["x"], d["y"], d["rot"]), false, mod)
	if selected != 0:
		var sd := World.device(world, selected)
		if not sd.is_empty() and sd["field"] == fid:
			_outline(World.placed_cells(cat, sd["kind"], sd["x"], sd["y"], sd["rot"]), C_SEL, 4.0)
	# Status icons and name tags above every sprite.
	for d in devs:
		var ic := status_icon(d)
		if ic != "":
			draw_texture_rect(art("states/" + ic), status_rect(d["kind"], d["x"], d["y"], d["rot"]), false)
		var lc := _label_cell(World.placed_cells(cat, d["kind"], d["x"], d["y"], d["rot"]))
		var r := _rect(lc)
		_tag(font, Vector2(r.end.x, r.position.y) + Vector2(-4, 4), d["kind"], true)
	# Preview (build or move): footprint tint, translucent sprite, outline, name and direction.
	if not preview.is_empty():
		var pc := World.placed_cells(cat, preview["kind"], preview["x"], preview["y"], preview["rot"])
		var pcol := (C_OK if preview_ok else C_BAD) if build_mode else Color(0.7,0.85,1,0.7)
		if build_mode:
			for c in pc: draw_rect(_rect(c), pcol)
		draw_texture_rect(building_art(preview["kind"], preview["rot"]), sprite_rect(preview["kind"], preview["x"], preview["y"], preview["rot"]), false, Color(1, 1, 1, 0.6))
		_outline(pc, pcol.darkened(0.4), 3.0)
		var lc := _label_cell(pc)
		var r := _rect(lc)
		_tag(font, r.position + Vector2(4, 4), preview["kind"])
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
