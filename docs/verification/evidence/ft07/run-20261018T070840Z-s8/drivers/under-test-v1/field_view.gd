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
## State layer (FT09 B04 v004, art_b04.gd; display policy user-approved 2026-10-16): layer order
## terrain -> ground outline of the selected / hovered building -> buildings (G1 = rotorless body +
## one rotor frame) -> status UI. Healthy buildings carry no badge; each building with real abnormal
## conditions gets ONE fixed 22 px main badge (most severe first) and "+N" for the rest; a paused
## field gets one banner instead of per-device pause badges for it. Badges never take clicks. Badges
## are grouped (unique device ids, most severe kept) when they collide or, at small cell widths, per
## screen bucket. The rotor turns on a visual clock only while that G1 really generates; the clock
## never advances the model, and reduced_motion freezes it.
## Keyboard grid cursor (FT-07 S7, L-08): an amber cell frame on top of the map, drawn while the view
## has focus and the last map use was the keyboard; its column / row headers light up like the hover's.
## follow() pans just enough to keep the cursor (or the placing preview) inside the map rect.

const GridBasis = preload("res://src/formal/ui/grid_basis.gd")
const World = preload("res://src/formal/model/world.gd")
const Thermal = preload("res://src/formal/model/thermal.gd")
const Art = preload("res://src/formal/ui/art_v004.gd")
const ArtV005 = preload("res://src/formal/ui/art_v005.gd")
const ArtB04 = preload("res://src/formal/ui/art_b04.gd")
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
const C_CURSOR := Color("#f2c14e")
const C_CURSOR_EDGE := Color(0.05, 0.06, 0.07, 0.75)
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
## True only for the view of the live world (the host sets it): only there may a G1 rotor turn.
## A layout draft shows real states but is not generating.
var live_motion := false
## Freeze decorative motion (rotor); status badges and texts stay.
var reduced_motion := false
## Visual rotor clock (frames at ArtB04.WIND_FPS); never read by the model.
var wind_frame := 0
var _wind_t := 0.0
var _spinning := false
## Frame each rotor stopped on, so a stopped rotor keeps its phase.
var _rotor_hold := {}
## Badge level from the on-screen cell width (0 detail, 1 compact, 2 overview), with hysteresis.
var map_level := -1

signal hover_changed(cell: Vector2i)
signal pointer_pressed  # a left press: the keyboard cursor is hidden, the pointer leads again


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


## Centre of a building's map badge: the centre of the profile primary slot (the 32-unit badge box
## whose top-left is the status anchor). The badge is drawn around it at a fixed screen size.
func badge_center(kind: String, x: int, y: int, rot: int) -> Vector2:
	var g: Array = building_geom(kind, rot)
	return sprite_rect(kind, x, y, rot).position + (Vector2(g[4], g[5]) + Vector2.ONE * ArtB04.BADGE_UNITS * 0.5) * art_scale()


## Chinese name of each condition (badge, "+N" detail, status bar).
const MODE_TEXT := {"heat-broken": "热损坏", "overheat": "超温", "normal-expired": "寿命耗尽",
	"repairing": "维修中", "paused": "本设备已暂停", "auto-maintenance": "自动维护已开启"}


## Real abnormal conditions of a device row, most severe first (ArtB04.PRIORITY, an information
## order only). Non-generator rows carry status = null (World.COLS) and have none. A repair in
## progress takes the lifecycle slot (the row keeps its expired/broken status until the repair
## finishes). Field pause and the auto-maintenance setting are not device conditions.
static func status_modes(d: Dictionary) -> Array:
	var out: Array = []
	if d["status"] == null:
		return out
	var on := {
		"heat-broken": d["status"] == "heat_broken" and d["repair"] == null,
		"overheat": d["heat_mH"] > Thermal.OVERHEAT_MH,
		"normal-expired": d["status"] == "normal_expired" and d["repair"] == null,
		"repairing": d["repair"] != null,
		"paused": not d["gen_on"],
	}
	for m in ArtB04.PRIORITY:
		if on[m]:
			out.append(m)
	return out


static func modes_text(ms: Array) -> String:
	var parts: PackedStringArray = []
	for m in ms:
		parts.append(MODE_TEXT[m])
	return "、".join(parts)


## Generator really generating (the Flow.gather gate): switch on, status ok, not under repair,
## field not paused. The rotor turns only then.
static func generating(d: Dictionary, fr: Dictionary) -> bool:
	return d["status"] != null and d["gen_on"] and d["status"] == "ok" and d["repair"] == null and not fr["paused"]


## Badge level for on-screen cell width cw (px) after level prev (-1 = none yet): 0 detail, 1
## compact (64 px buckets), 2 overview (96 px buckets); policy thresholds with hysteresis.
static func level_for(cw: float, prev: int) -> int:
	match prev:
		0:
			if cw >= ArtB04.DETAIL_EXIT_BELOW:
				return 0
			return 2 if cw < ArtB04.OVERVIEW_ENTER_BELOW else 1
		1:
			if cw > ArtB04.DETAIL_ENTER_ABOVE:
				return 0
			return 2 if cw < ArtB04.OVERVIEW_ENTER_BELOW else 1
		2:
			if cw <= ArtB04.OVERVIEW_EXIT_ABOVE:
				return 2
			return 0 if cw > ArtB04.DETAIL_ENTER_ABOVE else 1
	if cw >= ArtB04.DETAIL_MIN:
		return 0
	return 2 if cw < ArtB04.OVERVIEW_BELOW else 1


## Map badges of the visible abnormal devices of this field: [{ids (ascending), modes {id: [..]},
## mode (most severe of all members), n (buildings), text ("+N" other conditions of a single
## building, or "N座"), center, badge, chip, rect}]. Each abnormal device is counted once, in one
## group. At level 0 a group is one device; at levels 1/2 devices first share a screen bucket (map
## coordinates, so panning does not regroup). Then groups whose padded badge + chip rects intersect
## merge until none do; the merged badge sits at the members' mean anchor, kept inside the map.
func status_groups() -> Array:
	map_level = level_for(basis.cell_size().x, map_level)
	var mr := Rect2(map_rect())
	var font := get_theme_default_font()
	var devs: Array = []
	for d in world["devices"]:
		if d["field"] == fid:
			devs.append(d)
	devs.sort_custom(func(a, b): return a["id"] < b["id"])
	var groups: Array = []
	var bucket := {}
	for d in devs:
		var ms := status_modes(d)
		if ms.is_empty():
			continue
		var c := badge_center(d["kind"], d["x"], d["y"], d["rot"])
		if not mr.has_point(c):
			continue
		var e := {"ids": [d["id"]], "modes": {d["id"]: ms}, "cs": [c]}
		if map_level > 0:
			var b: float = ArtB04.BUCKET_COMPACT if map_level == 1 else ArtB04.BUCKET_OVERVIEW
			var k := Vector2i(((c - Vector2(basis.origin)) / b).floor())
			if bucket.has(k):
				_join(bucket[k], e, font, mr)
				continue
			bucket[k] = e
		_shape(e, font, mr)
		groups.append(e)
	var merged := true
	while merged:
		merged = false
		for i in groups.size():
			for j in range(i + 1, groups.size()):
				if groups[i]["rect"].intersects(groups[j]["rect"]):
					_join(groups[i], groups[j], font, mr)
					groups.remove_at(j)
					merged = true
					break
			if merged:
				break
	return groups


func _join(a: Dictionary, b: Dictionary, font: Font, mr: Rect2) -> void:
	a["ids"].append_array(b["ids"])
	a["ids"].sort()
	a["modes"].merge(b["modes"])
	a["cs"].append_array(b["cs"])
	_shape(a, font, mr)


func _shape(e: Dictionary, font: Font, mr: Rect2) -> void:
	var c := Vector2.ZERO
	for p in e["cs"]:
		c += p
	c /= e["cs"].size()
	var h := ArtB04.BADGE_PX * 0.5
	c = c.clamp(mr.position + Vector2.ONE * h, mr.end - Vector2.ONE * h)
	var best := ArtB04.PRIORITY.size()
	for id in e["ids"]:
		best = mini(best, ArtB04.PRIORITY.find(e["modes"][id][0]))
	e["mode"] = ArtB04.PRIORITY[best]
	e["n"] = e["ids"].size()
	var extra: int = e["modes"][e["ids"][0]].size() - 1
	e["text"] = ("%d座" % e["n"]) if e["n"] > 1 else ("+%d" % extra if extra > 0 else "")
	e["center"] = c
	e["badge"] = Rect2(c - Vector2.ONE * h, Vector2.ONE * ArtB04.BADGE_PX)
	e["rect"] = e["badge"]
	e["chip"] = Rect2()
	if e["text"] != "":
		var sz := _tag_size(font, e["text"])
		e["chip"] = Rect2(Vector2(e["badge"].end.x + 1, c.y - roundf(sz.y * 0.5)), sz)
		e["rect"] = e["badge"].merge(e["chip"])
	e["rect"] = e["rect"].grow(2)


## One-line banner of a paused field, centred at the top of the map area.
func banner_rect(font: Font, txt: String) -> Rect2:
	var fs := LABEL_FS + 2
	var w: float = ArtB04.BADGE_PX + 6 + font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + 16
	var h: float = maxf(ArtB04.BADGE_PX, font.get_height(fs)) + 8
	var mr := Rect2(map_rect())
	return Rect2(Vector2(roundf(mr.position.x + (mr.size.x - w) * 0.5), mr.position.y + 6), Vector2(w, h))


const FIELD_PAUSED_TEXT := "本场地已暂停发电"


func _banner(font: Font) -> void:
	var fs := LABEL_FS + 2
	var box := banner_rect(font, FIELD_PAUSED_TEXT)
	var bp: float = ArtB04.BADGE_PX
	draw_rect(box, C_TAG)
	draw_texture_rect(_texture(ArtB04.badge("paused", art_theme)), Rect2(box.position + Vector2(8, (box.size.y - bp) * 0.5), Vector2.ONE * bp), false)
	draw_string(font, box.position + Vector2(8 + bp + 6, (box.size.y - font.get_height(fs)) * 0.5 + font.get_ascent(fs)),
		FIELD_PAUSED_TEXT, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color.WHITE)


## Ground outline art (B04) for this kind/rotation/theme: k 0 = selected, 1 = hover. Same canvas
## and sprite rect as the building art drawn for that combination.
func overlay_path(kind: String, rot: int, k: int) -> String:
	return ArtB04.OVERLAY["%s-r%d-%s" % [kind, rot * 90, art_theme]][k]


## Building under the pointer that gets the hover outline (none while building or moving).
func hover_device() -> int:
	return occ_at(hover) if preview.is_empty() and not build_mode else 0


func _ground_outline(id: int, k: int) -> void:
	var d := World.device(world, id)
	if d.is_empty() or d["field"] != fid:
		return
	draw_texture_rect(_texture(overlay_path(d["kind"], d["rot"], k)), sprite_rect(d["kind"], d["x"], d["y"], d["rot"]), false)


func rotor_key(rot: int) -> String:
	return "r%d-%s" % [rot * 90, art_theme]


## Rotor frame of G1 row d: (visual frame + pose offset) % 12 while it really generates in the live
## view; a stopped rotor keeps the frame it stopped on (never run: the pose offset, i.e. the v004
## still pose).
func rotor_index(d: Dictionary, fr: Dictionary) -> int:
	var off: int = ArtB04.ROTOR[rotor_key(d["rot"])][3]
	if live_motion and generating(d, fr):
		var i := (wind_frame + off) % ArtB04.WIND_FRAMES
		_rotor_hold[d["id"]] = i
		return i
	return _rotor_hold.get(d["id"], off)


## Rotor frame rect of a G1 sprite rect r: frame centre on the pivot.
func rotor_rect(rot: int, r: Rect2) -> Rect2:
	var rt: Array = ArtB04.ROTOR[rotor_key(rot)]
	var s := art_scale()
	return Rect2(r.position + (Vector2(rt[1], rt[2]) - Vector2(ArtB04.ROTOR_CENTER[0], ArtB04.ROTOR_CENTER[1])) * s,
		Vector2.ONE * ArtB04.ROTOR_UNITS * s)


func set_wind_frame(i: int) -> void:
	wind_frame = posmod(i, ArtB04.WIND_FRAMES)
	queue_redraw()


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
	_spinning = false
	var fr := World.field_rec(w, fid)
	for d in w["devices"]:
		if d["field"] == fid and d["kind"] == "G1" and generating(d, fr):
			_spinning = true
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
			queue_redraw()
		NOTIFICATION_FOCUS_ENTER:
			queue_redraw()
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


## Keyboard cursor cell to draw, or NONE (hidden after a mouse press, or without focus).
func kbd_cursor() -> Vector2i:
	if input == null or not input.cursor_shown or not has_focus():
		return GridBasis.NONE
	return input.cursor


## c clamped into the field; NONE becomes the cell at the centre of the map rect.
func cursor_clamp(c: Vector2i) -> Vector2i:
	if c == GridBasis.NONE:
		c = basis.cell_raw(Vector2(map_rect().get_center()))
	return Vector2i(clampi(c.x, 0, basis.w - 1), clampi(c.y, 0, basis.h - 1))


## Keep the keyboard focus on screen: the placing preview's footprint, else the cursor cell.
func follow() -> void:
	if not preview.is_empty():
		ensure_visible(World.placed_cells(cat, preview["kind"], preview["x"], preview["y"], preview["rot"]))
	elif input != null and input.cursor != GridBasis.NONE:
		ensure_visible([input.cursor])
	queue_redraw()


## Pan the least amount that brings every cell inside the map rect (top-left wins if they cannot all
## fit), then clamp as any pan does. No-op when they are already inside.
func ensure_visible(cells: Array) -> void:
	if basis == null or cells.is_empty():
		return
	var r := _rect(cells[0])
	for c in cells:
		r = r.merge(_rect(c))
	var mr := Rect2(map_rect())
	var d := Vector2.ZERO
	if r.end.x > mr.end.x:
		d.x = mr.end.x - r.end.x
	if r.position.x + d.x < mr.position.x:
		d.x = mr.position.x - r.position.x
	if r.end.y > mr.end.y:
		d.y = mr.end.y - r.end.y
	if r.position.y + d.y < mr.position.y:
		d.y = mr.position.y - r.position.y
	if d == Vector2.ZERO:
		return
	basis.origin += Vector2i(d)
	basis.clamp_to(map_rect())
	_user_view = true
	queue_redraw()


func set_preview(p: Dictionary, ok: bool) -> void:
	preview = p
	preview_ok = ok
	queue_redraw()


func _process(dt: float) -> void:
	if input != null and input.st == input.PRESS_DEVICE:
		input.tick(last_p)
	if _spinning and live_motion and not reduced_motion and is_visible_in_tree():
		_wind_t += dt
		var f := int(_wind_t * ArtB04.WIND_FPS)
		if f > 0:
			_wind_t -= float(f) / ArtB04.WIND_FPS
			set_wind_frame(wind_frame + f)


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
					queue_redraw()  # a mouse press hides the keyboard cursor
					pointer_pressed.emit()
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


func _tag_size(font: Font, txt: String) -> Vector2:
	return Vector2(font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, LABEL_FS).x + 8, font.get_height(LABEL_FS) + 2)


## Small dark chip with white text; `right` anchors the chip's top-right corner at p.
func _tag(font: Font, p: Vector2, txt: String, right := false) -> void:
	var sz := _tag_size(font, txt)
	var box := Rect2(p - Vector2(sz.x if right else 0.0, 0), sz)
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
	# Ground outline of the interaction targets only (B04): the selected building, and the hovered
	# one when it is another building. Under the sprites, so tall art covers it as on the ground.
	var hv := hover_device()
	if selected != 0:
		_ground_outline(selected, 0)
	if hv != 0 and hv != selected:
		_ground_outline(hv, 1)
	# Buildings, back to front (lower footprint bottom first) so tall sprites overlap correctly. G1:
	# rotorless body + one rotor frame on its pivot (same depth slot); a translucent moving original
	# keeps the single v004 image.
	var moving: int = preview.get("self_id", 0)
	var fr := World.field_rec(world, fid)
	var devs: Array = []
	for d in world["devices"]:
		if d["field"] == fid:
			devs.append(d)
	devs.sort_custom(func(a, b): return _draw_key(a) < _draw_key(b))
	for d in devs:
		var r := sprite_rect(d["kind"], d["x"], d["y"], d["rot"])
		if d["id"] == moving:
			draw_texture_rect(building_art(d["kind"], d["rot"]), r, false, Color(1, 1, 1, 0.35))
		elif d["kind"] == "G1":
			draw_texture_rect(_texture(ArtB04.ROTOR[rotor_key(d["rot"])][0]), r, false)
			draw_texture_rect(_texture(ArtB04.rotor_frame(art_theme, rotor_index(d, fr))), rotor_rect(d["rot"], r), false)
		else:
			draw_texture_rect(building_art(d["kind"], d["rot"]), r, false)
	# Name tags, then the status badges above every sprite.
	for d in devs:
		var lc := _label_cell(World.placed_cells(cat, d["kind"], d["x"], d["y"], d["rot"]))
		var r := _rect(lc)
		_tag(font, Vector2(r.end.x, r.position.y) + Vector2(-4, 4), d["kind"], true)
	for g in status_groups():
		draw_texture_rect(_texture(ArtB04.badge(g["mode"], art_theme)), g["badge"], false)
		if g["text"] != "":
			_tag(font, g["chip"].position, g["text"])
		if g["n"] > 1 and selected in g["ids"]:
			draw_arc(g["center"], ArtB04.BADGE_PX * 0.5 + 3, 0, TAU, 32, C_SEL, 2.0, true)
	if fr["paused"]:
		_banner(font)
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
	# Cell cursor on empty ground and while building/moving (a hovered building has its outline).
	if hover != GridBasis.NONE and hv == 0:
		draw_rect(_rect(hover), Color(1, 1, 1, 0.9), false, 2.0)
	# Keyboard grid cursor: dark edge under an amber frame, inset so a neighbour's frame stays apart.
	var kc := kbd_cursor()
	if kc != GridBasis.NONE:
		var kr := _rect(kc).grow(-3.0)
		draw_rect(kr, C_CURSOR_EDGE, false, 5.0)
		draw_rect(kr, C_CURSOR, false, 3.0)
	# Header strips (follow the map on one axis each; size follows UI scale, not map zoom).
	draw_rect(Rect2(0, 0, size.x, hdr_h), C_HDR)
	draw_rect(Rect2(0, 0, hdr_w, size.y), C_HDR)
	for x in range(vr.position.x, vr.end.x):
		if basis.col_center(x) < hdr_w:
			continue
		var hot := hover.x == x or kc.x == x
		draw_string(font, col_label_pos(x), GridBasis.col_label(x), HORIZONTAL_ALIGNMENT_LEFT, -1, hdr_fs, C_HDR_HOT if hot else C_HDR_TXT)
	for y in range(vr.position.y, vr.end.y):
		if basis.row_center(y) < hdr_h:
			continue
		var hot := hover.y == y or kc.y == y
		draw_string(font, row_label_pos(y), GridBasis.row_label(y), HORIZONTAL_ALIGNMENT_LEFT, -1, hdr_fs, C_HDR_HOT if hot else C_HDR_TXT)
	draw_rect(Rect2(0, 0, hdr_w, hdr_h), C_HDR)
	draw_string(font, Vector2(2, hdr_h - roundi(6 * ui_scale)), "%d%%" % basis.zoom_pct(), HORIZONTAL_ALIGNMENT_LEFT, hdr_w - 2, roundi(10 * ui_scale), C_HDR_TXT)
