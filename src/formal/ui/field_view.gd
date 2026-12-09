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
## A3 (visual convergence): unpurchased expansion zones no longer get corner brackets / grid frames /
## 未购 outlines. Instead a soft programmatic fog (three nested translucent layers per cell, no asset,
## nothing to license) covers only the unpurchased zone cells — never owned land or the central mask —
## and does not change buildability (ground truth stays World.land). Hovering a fogged cell shows a
## price chip "E1 · 492 C" (display only; the status bar text carries the price too). A left click on a
## fogged cell (idle state only) emits expansion_clicked(eid) so the host can open the purchase dialog;
## build / move / pan clicks are untouched. After a purchase the fog fades out (FOG_FADE_S) and is
## removed.
## State layer (FT09 B04 v004, art_b04.gd; display policy user-approved 2026-10-16): layer order
## terrain -> ground outline of the selected / hovered building -> buildings (G1 = rotorless body +
## one rotor frame) -> status UI. Healthy buildings carry no badge; each building with real abnormal
## conditions gets ONE fixed 22 px main badge (overheat 28 px, ART-P2-badge r2; most severe first) and
## "+N" for the rest; a paused field gets one banner instead of per-device pause badges for it. Badges
## never take clicks. Badges are grouped (unique device ids, most severe kept) when they collide or, at
## small cell widths, per screen bucket. The rotor turns on a visual clock only while that G1 really
## generates; the clock never advances the model, and reduced_motion freezes it.
## Keyboard grid cursor (FT-07 S7, L-08): an amber cell frame on top of the map, drawn while the view
## has focus and the last map use was the keyboard; its column / row headers light up like the hover's.
## follow() pans just enough to keep the cursor (or the placing preview) inside the map rect.

const GridBasis = preload("res://src/formal/ui/grid_basis.gd")
const World = preload("res://src/formal/model/world.gd")
const Commands = preload("res://src/formal/model/commands.gd")
const Thermal = preload("res://src/formal/model/thermal.gd")
const Art = preload("res://src/formal/ui/art_v004.gd")
const ArtV005 = preload("res://src/formal/ui/art_v005.gd")
## UI-IMPL-R3 R7a (C-03, D10): the lowered G1 (G1-lower-v1) — static art, rotorless body, rotor frames and
## rotor pivots of one version; canvas / G1_BASE / G1_SPLIT / logical 1x1 unchanged.
const ArtG1 = preload("res://src/formal/ui/art_g1_lower.gd")
## UI-IMPL-R3 R7 (AC-R3-01, D12): terrain-production-v2 layers (2-cell padded canvas per field: cleared base,
## permanent outer / inner, one obstacle layer per expansion id). A field listed there draws these instead of
## the FT09 whole composite / per-cell terrain, and its unpurchased zones show their obstacle layer instead
## of the A3 fog (TERRAIN-FOG not adopted); a zone bought since the last published world fades its layer out
## over FOG_FADE_S. Display only: buildability, hits and purchase stay World.land / fields.json.
## UI-IMPL-R3 R9a (V-P1-01): the drawn table is terrain-production-v3 (candidate, not user-approved; same consumer
## structure; its base is RGBA clearable ground that, with the permanent outer / inner layers always drawn
## under the obstacles, makes the opaque continuous ground). terrain_v2.gd stays in the tree as history.
const Terrain = preload("res://src/formal/ui/terrain_v3.gd")
const ArtB04 = preload("res://src/formal/ui/art_b04.gd")
const FieldArt = preload("res://src/formal/ui/field_art.gd")
const LayoutSpec = preload("res://src/formal/ui/layout_spec.gd")

const BASE_HDR_W := 30
const BASE_HDR_H := 22
const BASE_HDR_FS := 13
const LABEL_FS := 13
const C_BG := Color("#2b2f33")
const C_WATER := Color("#4f7fa6")
const C_TREE := Color("#4d6e45")
## Rock ground under the outcrop tiles (B01 v004 authoring TERRAIN rockDark).
const C_ROCK := {"day": Color("#657367"), "night": Color("#3e4b50")}
const C_HDR := Color("#1d2125")
const C_HDR_TXT := Color("#d6dbe0")
const C_HDR_HOT := Color("#f2c14e")
const C_SEL := Color("#1d5fd1")
const C_CURSOR := Color("#f2c14e")
const C_CURSOR_EDGE := Color(0.05, 0.06, 0.07, 0.75)
const C_OK := Color(0.18, 0.66, 0.33, 0.45)
const C_BAD := Color(0.86, 0.24, 0.2, 0.45)
const C_TAG := Color(0.08, 0.1, 0.12, 0.72)
## UI-IMPL-R3 S1 (A-03): the selected building is highlighted by a gold frame around its logical
## footprint (G1: its 1x1 base cell; the rotor may reach beyond it) and the other buildings are drawn
## faded. Display only; the footprint is the content footprint (World.placed_cells), not the art.
const C_PICK := Color("#f0c766")
const C_PICK_FILL := Color(0.94, 0.78, 0.4, 0.16)
const DIM_ALPHA := 0.4
## Overheat badge backplate (ART-P2-badge, user choice 2026-10-22; r2 12:43 "still too small"): the amber
## B04 overheat badge sits near the warm v005 window / LED light, so only that main badge is drawn at
## OVERHEAT_BADGE_PX (other badges keep ArtB04.BADGE_PX) on a dark rounded plate whose 2 px light edge is
## the BADGE_PLATE_PAD screen px around the badge (= the group collision padding, so a plate never reaches
## another group). Fixed screen size; night stronger than day. B04 art (64 px SVG texture) unchanged.
const OVERHEAT_BADGE_PX := 28
const BADGE_PLATE_PAD := 2
const BADGE_PLATE_EDGE := 2
const BADGE_PLATE_RADIUS := 9
const C_BADGE_PLATE := {"night": Color(0.03, 0.035, 0.05, 0.82), "day": Color(0.1, 0.08, 0.06, 0.62)}
const C_BADGE_PLATE_EDGE := {"night": Color(0.93, 0.96, 1.0, 0.9), "day": Color(1, 1, 1, 0.75)}
const L_OUT := 0
const L_ROCK := 1
const L_WATER := 2
const L_TREE := 3
const L_LAND := 4
const L_ZONE := 10  # + index of the expansion in the field's list (unpurchased)
## A3 expansion fog (programmatic, no asset): light mist base colour; per cell three nested layers —
## inner (smaller rect, highest alpha) to outer (full cell, lowest alpha) — read as a soft cloud; the
## total at a cell centre stays well below 1 so the land / grid stays visible through it.
## FIRST-RUN-HOTFIX: the A3 first release read too blue / too heavy (FOG_ALPHA 0.85): lightened to a
## neutral warm-gray veil with a slight blue cast and roughly half the alpha, so the terrain and the
## unpurchased-zone boundary stay recognisable under it. Coverage rule unchanged (never the owned
## land / central mask / terrain; hover price chip, click-to-buy and purchase fade all kept).
const C_FOG := Color(0.78, 0.79, 0.83)
const FOG_ALPHA := 0.5
const FOG_LAYERS := [0.30, 0.20, 0.12]
## Seconds the fog takes to fully fade after its expansion is bought.
const FOG_FADE_S := 0.6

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
## Highlight the selection and fade the other buildings (R3 A-03). Last drawn, for tests:
## {id, box: Rect2, cells: [Vector2i], tag: String, dimmed: [id]} ({} when nothing is selected).
var dim_unselected := true
var selection_model: Dictionary = {}
## R9a: the G1 place / move preview frame drawn last ({frame: S, cells, tag_box}), {} otherwise (tests).
var preview_frame: Dictionary = {}
## R9c (R9d3 §4.3): legal anchor cells of this draw, painted as ONE layer above the buildings, the preview and
## the base frame (never cut to a half circle); mark_model = [{cell, center, radius}] for tests.
var _mark_cells: Array = []
var mark_model: Array = []
## Outer radius of a legal ✓ at map zoom >= 75 % (16 px diameter; a map annotation, not scaled with the UI).
const MARK_R := 8.0
## R3 S2: per drawn G1 {id, occluding, base_alpha, upper_alpha} (tests).
var occlusion_model: Array = []
## R3 S1b (A-02): while building, a green ✓ only on anchors where the whole footprint of build_kind at
## build_rot is legal now (Commands.placement_reasons empty); nothing on other cells. Cached per
## (kind, rot, world seq, t). Set by the host. Last drawn anchors in build_marks (tests).
var build_kind := ""
var build_rot := 0
## UI-IMPL-R3 R5 (LAY-01): the layout draft judges its ✓ by the draft rules (Layout.normalize_intent: no
## coins at placement). legal_fn(kind, x, y, rot, self_id) -> bool replaces Commands.placement_reasons when
## valid; marks_version is bumped by the host whenever the draft changes (the cache key).
var legal_fn := Callable()
var marks_version := 0
var build_marks: Array = []
var _marks_key := []
var _marks: Dictionary = {}
## R3 S1b: building name tags only for the hovered building (default hidden).
var name_tags := "hover"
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
## UI-IMPL-R3 S1d: "always" draws the coordinate strips (the layout draft); "auto" (main map) shows
## them only while placing (build / move preview) or with the keyboard cursor. Hidden strips take no room (hdr 0) and the
## map is not re-fitted when they appear: they cover the map's top / left edge, cells do not move.
var coords := "always"
var hdr_fs := BASE_HDR_FS
## "day" or "night": picks the art variant only.
## (Not Control.theme, which is the UI Theme resource.)
var art_theme := "day"
var _tex := {}
## Whole-field composite of the current field for art_theme (null = per-cell B01 v004 terrain): the
## night composite when the field has one (FieldArt.WHOLE_NIGHT), else the day composite in both themes.
var _whole: Texture2D = null
## R7: loaded terrain-v2 layers of the current field and theme ({base, outer, inner, <eid>: Texture2D}),
## {} when the field has none. Only the current field / theme is held (large canvases).
var _terr := {}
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
## A3: a left press on a fogged (unpurchased expansion) cell while idle — the host may open the
## purchase dialog. Not emitted while building / moving / panning.
signal expansion_clicked(eid: String)
## R9b (A2-P2-01): a bought expansion's obstacle layer has finished fading out (display only).
signal obstacles_cleared(eid: String)
## R9b: the initial composition (zoom / pan, camera_model, initial_fit_note) has just been (re)computed.
signal framed
## R9d §3: enabled by a host with an existing current-object toolbar slot (layout draft).
signal toolbar_tag_changed
signal badge_clicked(device_id: int)
## Issue #27: cached rendered status groups for badge tooltips and click-to-locate.
var _last_groups: Array = []
var toolbar_tag_enabled := false
var toolbar_tag := ""
## A3 fog draw state, for tests: {fogged: [{eid, cells, alpha}], chips: [{eid, text, box}],
## ghost_eids: [eid]} rebuilt on every draw.
var fog_model: Dictionary = {}
## Bought expansions fading out: [{eid, cells, a}]; a drops to 0 over FOG_FADE_S, then the entry goes.
var _fog_ghost: Array = []


## Local clock rule (as P5): 06:00 <= t < 18:00 is day.
static func theme_for_hour(h: int) -> String:
	return "day" if h >= 6 and h < 18 else "night"


func set_art_theme(t: String) -> void:
	if t != art_theme:
		art_theme = t
		_whole = _whole_for(fid)
		_terr = _terrain_for(fid)
		queue_redraw()


## R7: decoded terrain-v2 layer sets shared by every FieldView (the map and the layout draft), most recent
## first: [{key "<field>|<theme>", pixels, tex}]. Loading a set decodes up to six large canvases (F01 about
## 0.26 s, F06 about 0.9 s), so a theme flip back or the draft view reuses it; older sets are dropped while
## the cache holds more than TERR_CACHE_PIXELS (one set always stays). Display only.
const TERR_CACHE_PIXELS := 64000000
static var _terr_cache: Array = []


## R7: terrain-v2 layer textures of field f in art_theme, or {} (f has no v2 layers).
func _terrain_for(f: String) -> Dictionary:
	if not Terrain.FIELDS.has(f):
		return {}
	var key := "%s|%s" % [f, art_theme]
	for i in _terr_cache.size():
		if _terr_cache[i]["key"] == key:
			var hit: Dictionary = _terr_cache[i]
			_terr_cache.remove_at(i)
			_terr_cache.push_front(hit)
			return hit["tex"]
	var e: Dictionary = Terrain.FIELDS[f]
	var out := {}
	# R9a: "ground" = the importer's exact opaque base + outer + inner composite (drawing the three RGBA layers
	# separately left a filtered seam on their shared edges at map scale), then one obstacle layer per expansion.
	for k in ["ground"] + Array(e["expansions"]):
		out[k] = load(e[art_theme][k])
	var cv: Array = e["canvas"]
	_terr_cache.push_front({"key": key, "pixels": out.size() * cv[0] * cv[1], "tex": out})
	var total := 0
	for c in _terr_cache:
		total += c["pixels"]
	while _terr_cache.size() > 1 and total > TERR_CACHE_PIXELS:
		total -= _terr_cache.pop_back()["pixels"]
	return out


## View rect of the complete terrain canvas. Each field places cell (0,0) at its own art origin, scaled by cell size
## on each axis (cell_size / ART_CELL; fit may round the axes differently). Empty when no v2 layers.
func terrain_rect() -> Rect2:
	if _terr.is_empty() or basis == null:
		return Rect2()
	var k := Vector2(basis.cell_size()) / Terrain.ART_CELL
	var field: Dictionary = Terrain.FIELDS[fid]
	var origin := Vector2(field["origin"][0], field["origin"][1])
	var canvas := Vector2(field["canvas"][0], field["canvas"][1])
	return Rect2(Vector2(basis.cell_pos(0, 0)) - origin * k, canvas * k)


## R7: obstacle-layer alpha per expansion id: 1 while unbought, the fade alpha while a just-bought zone's
## ghost fades, 0 once bought. From the published world only (a failed purchase never clears).
func obstacle_alphas() -> Dictionary:
	var out := {}
	if _terr.is_empty() or world.is_empty():
		return out
	var bought: Array = World.field_rec(world, fid)["expansions_bought"]
	for eid in Terrain.FIELDS[fid]["expansions"]:
		out[eid] = 0.0 if eid in bought else 1.0
	for g in _fog_ghost:
		out[g["eid"]] = maxf(out.get(g["eid"], 0.0), g["a"])
	return out


func _whole_for(f: String) -> Texture2D:
	if Terrain.FIELDS.has(f):
		return null
	if art_theme == "night" and FieldArt.WHOLE_NIGHT.has(f):
		return _texture(FieldArt.WHOLE_NIGHT[f])
	return _texture(FieldArt.WHOLE[f]) if FieldArt.WHOLE.has(f) else null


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
	if kind == "G1":
		return _texture(ArtG1.BUILDING["r%d-%s" % [rot * 90, art_theme]])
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
	if kind == "G1":
		# UI-IMPL-R3 S1c: G1 is a logical 1x1 (content 1.0.1) but its v004/B04 art was drawn for the old
		# 1x3 footprint, with the tower base ~1.8 cells below the placement anchor. Calibrate the
		# projection: the base (platform + ground shadow centre, G1_BASE) sits on the centre of the
		# logical cell; the tower and rotor overflow upward (D-04 visual overflow). Display only.
		var b: Vector2 = G1_BASE[rot % 2]
		var cell := Vector2(Art.ART_CELL) * 0.5
		return Rect2(Vector2(basis.cell_pos(x, y)) - (b - cell) * s, Vector2(g[0], g[1]) * s)
	return Rect2(Vector2(basis.cell_pos(x, y)) - Vector2(g[2], g[3]) * s, Vector2(g[0], g[1]) * s)


## Issue #27: centre of a building's map badge sits on the centre of its logical footprint so
## G1 stays on the fan itself (never drifting onto an adjacent cooler) and multi-cell buildings
## do not pin badges to the top-left corner of cell (0,0).
func badge_center(kind: String, x: int, y: int, rot: int) -> Vector2:
	if cat != null and basis != null and cat.kinds.has(kind):
		var cells: Array = World.placed_cells(cat, kind, x, y, rot)
		if not cells.is_empty():
			var b := _rect(cells[0])
			for c in cells:
				b = b.merge(_rect(c))
			return b.get_center()
	var g: Array = building_geom(kind, rot)
	return sprite_rect(kind, x, y, rot).position + (Vector2(g[4], g[5]) + Vector2.ONE * ArtB04.BADGE_UNITS * 0.5) * art_scale()


## G1 base centre in its canvas (art units), measured from the B04 rotorless body SVGs: the base
## mast foot (mast x 56.5-67.5 / 156.5-167.5, = the rotor pivot x) on the base platform (top 211.5 /
## 136.5) and its ground-shadow ellipse (cy 224 / 149);
## index 0 = r0 / r180 (124x321 canvas), 1 = r90 / r270 (324x171 canvas).
const G1_BASE := [Vector2(62, 219), Vector2(162, 144)]
## Canvas y (art units) just above the G1 base platform: above it = tower + rotor, below = the base
## (platform, side box, shadow); index as G1_BASE. Measured from the same B04 rotorless SVGs.
const G1_SPLIT := [200.0, 125.0]
## Upper-part alpha of a G1 that covers the focus footprint; the preview base / upper alphas.
const OCCLUDE_ALPHA := 0.35
const PREVIEW_BASE_ALPHA := 0.9
const PREVIEW_UPPER_ALPHA := 0.45


## R3 S3: host-set short reason of an illegal preview ("该格已占用" …) and the hovered status text;
## last drawn tags, for tests.
var preview_note := ""
var hover_status := ""
var preview_tag := ""
var hover_tag := ""


## A tag centred under rect b (clamped into the map).
func _under_tag(font: Font, b: Rect2, text: String) -> void:
	_tag(font, _under_tag_rect(font, b, text).position, text)


func _under_tag_rect(font: Font, b: Rect2, text: String) -> Rect2:
	var tsz := _tag_size(font, text)
	var tp := Vector2(b.get_center().x - tsz.x * 0.5, b.end.y + 4)
	var mr := Rect2(map_rect())
	return Rect2(tp.clamp(mr.position, mr.end - tsz), tsz)


## Same geometry as the rendered hover tag, available before draw for sibling note avoidance.
## It never changes the camera, hit region, world, or hover identity.
func hover_text_rect() -> Rect2:
	var id := hover_device() if name_tags == "hover" and not build_mode else 0
	if id == 0 or id == selected or world.is_empty():
		return Rect2()
	var d := World.device(world, id)
	if d.is_empty():
		return Rect2()
	var cells: Array = World.placed_cells(cat, d["kind"], d["x"], d["y"], d["rot"])
	var b := _rect(cells[0])
	for c in cells:
		b = b.merge(_rect(c))
	return _under_tag_rect(get_theme_default_font(), b, "%s · %s" % [cat.kinds[d["kind"]]["name"], hover_status])


## Short names for the footprint tag (A-03: "风机底座 · 1×1"); others use the content name.
const SHORT_NAME := {"G1": "风机"}


## Issue #27: remaining-life warning threshold (percent).
const LOW_LIFE_PCT := 20
## Badge severity order including low-life early warning.
const BADGE_PRIORITY := ["heat-broken", "overheat", "normal-expired", "low-life", "repairing", "paused"]
## Chinese name of each condition (badge, "+N" detail, status bar).
const MODE_TEXT := {"heat-broken": "热损坏", "overheat": "超温", "normal-expired": "寿命耗尽",
	"low-life": "寿命预警", "repairing": "维修中", "paused": "本设备已暂停", "auto-maintenance": "自动维护已开启"}
## Issue #27: human-readable meaning and handling guidance shown on badge/device hover.
const MODE_DESC := {
	"heat-broken": "因超温停机。点击设备后执行「热修」，并在相邻格子加装散热器降温。",
	"overheat": "热量超过 100，寿命正在加速损耗。请在相邻格子加装散热器或暂停发电降温。",
	"normal-expired": "设备寿命已用完并停机。点击设备后点「维修」（研究 T2-01 后可开自动维护）。",
	"low-life": "剩余寿命不足 20%，即将停机。请预留维修金币，或开启自动维护。",
	"repairing": "正在维修恢复寿命，期间不发电；热修完成后需手动恢复发电。",
	"paused": "本设备发电开关已关闭，点击设备后可点「恢复发电」。",
}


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


static func life_pct(cat_, d: Dictionary) -> int:
	if cat_ == null or d.get("status") == null or not cat_.kinds.has(d["kind"]):
		return 100
	var max_ms: int = int(cat_.kinds[d["kind"]].get("life_running_s", 0)) * 1000
	if max_ms <= 0:
		return 100
	return clampi(int(round(float(int(d.get("life_ms", 0))) * 100.0 / float(max_ms))), 0, 100)


static func is_low_life(cat_, d: Dictionary) -> bool:
	if cat_ == null or d.get("status") != "ok" or d.get("repair") != null:
		return false
	if not cat_.kinds.has(d["kind"]):
		return false
	var max_ms: int = int(cat_.kinds[d["kind"]].get("life_running_s", 0)) * 1000
	var cur_ms: int = int(d.get("life_ms", 0))
	return max_ms > 0 and cur_ms > 0 and cur_ms * 100 <= max_ms * LOW_LIFE_PCT


static func status_modes_with_cat(cat_, d: Dictionary) -> Array:
	var out := status_modes(d)
	if out.is_empty() and is_low_life(cat_, d):
		out.append("low-life")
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
		var ms := status_modes_with_cat(cat, d)
		if ms.is_empty():
			continue
		var c := badge_center(d["kind"], d["x"], d["y"], d["rot"])
		if not mr.has_point(c):
			continue
		var e := {"ids": [d["id"]], "modes": {d["id"]: ms}, "cs": [c], "devs": [d]}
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
	# R9b (R9d §2): groups that found no side / below place go to the top-right status dock (rows H+4).
	_dock(groups, font, mr)
	return groups


func _join(a: Dictionary, b: Dictionary, font: Font, mr: Rect2) -> void:
	a["ids"].append_array(b["ids"])
	a["ids"].sort()
	a["modes"].merge(b["modes"])
	a["cs"].append_array(b["cs"])
	a["devs"].append_array(b["devs"])
	_shape(a, font, mr)


func _shape(e: Dictionary, font: Font, mr: Rect2) -> void:
	var c := Vector2.ZERO
	for p in e["cs"]:
		c += p
	c /= e["cs"].size()
	var best := BADGE_PRIORITY.size()
	for id in e["ids"]:
		var idx := BADGE_PRIORITY.find(e["modes"][id][0])
		if idx >= 0:
			best = mini(best, idx)
	e["mode"] = BADGE_PRIORITY[best] if best < BADGE_PRIORITY.size() else e["modes"][e["ids"][0]][0]
	var bp := badge_px(e["mode"])
	var h := bp * 0.5
	# Keep the badge (and an overheat plate) inside the map.
	var hk := h + (BADGE_PLATE_PAD if e["mode"] == "overheat" else 0)
	c = c.clamp(mr.position + Vector2.ONE * hk, mr.end - Vector2.ONE * hk)
	e["n"] = e["ids"].size()
	var extra: int = e["modes"][e["ids"][0]].size() - 1
	e["text"] = ("%d座" % e["n"]) if e["n"] > 1 else ("+%d" % extra if extra > 0 else "")
	e["center"] = c
	e["badge"] = Rect2(c - Vector2.ONE * h, Vector2.ONE * bp)
	e["rect"] = e["badge"]
	e["chip"] = Rect2()
	if e["text"] != "":
		var sz := _tag_size(font, e["text"])
		var bx: float = e["badge"].end.x + (BADGE_PLATE_PAD if e["mode"] == "overheat" else 0)
		e["chip"] = Rect2(Vector2(bx + 1, c.y - roundf(sz.y * 0.5)), sz)
		e["rect"] = e["badge"].merge(e["chip"])
	e["rect"] = e["rect"].grow(2)
	_place_g1_aware(e, font, mr)


## R9b (R9d §2): view rects every badge / chip must keep 4 px clear of: the visible upper part U of every G1
## on screen, and the current selection's base frame S and label T.
func badge_keepout() -> Array:
	var mr := Rect2(map_rect())
	var out: Array = []
	for d in world.get("devices", []):
		if d["kind"] == "G1" and d["field"] == fid:
			var u := g1_upper_rect(d["rot"], sprite_rect("G1", d["x"], d["y"], d["rot"]))
			if u.intersects(mr):
				out.append(u)
	if preview_mark_rect().has_area():
		out.append(preview_mark_rect())
	if selection_model.get("kind", "") == "G1":
		out.append(selection_model["frame"])
		var tb: Rect2 = selection_model.get("tag_box", Rect2())
		if tb.has_area():
			out.append(tb)
	return out


## Badge (with an overheat plate) size b and the combo size (W, H) of group e (R9d §2).
func _combo_size(e: Dictionary, font: Font) -> Array:
	var b: float = badge_px(e["mode"]) + (2.0 * BADGE_PLATE_PAD if e["mode"] == "overheat" else 0.0)
	var cs := _tag_size(font, e["text"]) if e["text"] != "" else Vector2.ZERO
	var w := b + (4.0 + cs.x if cs.x > 0 else 0.0)
	return [b, cs, Vector2(w, maxf(b, cs.y))]


## Lays out group e as one combo whose top-left is tl: badge (plate) left, vertically centred; chip 4 px right.
func _combo_at(e: Dictionary, tl: Vector2, font: Font) -> void:
	var sz: Array = _combo_size(e, font)
	var b: float = sz[0]
	var cs: Vector2 = sz[1]
	var wh: Vector2 = sz[2]
	var c := tl + Vector2(b * 0.5, wh.y * 0.5)
	var bp := badge_px(e["mode"])
	e["center"] = c
	e["badge"] = Rect2(c - Vector2.ONE * bp * 0.5, Vector2.ONE * bp)
	e["chip"] = Rect2(tl + Vector2(b + 4, (wh.y - cs.y) * 0.5), cs) if cs.x > 0 else Rect2()
	e["combo"] = Rect2(tl, wh)
	e["rect"] = e["combo"].grow(2)


## R9b (R9d §2): a group whose anchor (most severe member) is a G1 — or whose default place touches a protected
## rect — docks beside the anchor's logical cell: right (L.end.x + 8), left (L.x − 8 − W), below
## (max(L, S, T bottoms) + 8); each fully inside map_rect shrunk by 4 and 4 px clear of every protected rect
## (0 px² overlap). None fits: e["dock"] = true (the top-right status dock places it).
## Issue #27: keep badges anchored inside the owning building's own footprint so G1 badges never
## drift onto adjacent coolers/buildings and multi-cell badges stay centered on the building.
func _place_g1_aware(e: Dictionary, font: Font, mr: Rect2) -> void:
	e["dock"] = false
	var safe := mr.grow(-4)
	var anchor: Dictionary = e["devs"][0]
	var rank := BADGE_PRIORITY.size()
	for d in e["devs"]:
		var ms := status_modes_with_cat(cat, d)
		var r := BADGE_PRIORITY.find(ms[0]) if not ms.is_empty() else BADGE_PRIORITY.size()
		if r < rank or (r == rank and d["id"] < anchor["id"]):
			rank = r
			anchor = d
	var wh: Vector2 = _combo_size(e, font)[2]
	var center: Vector2 = e["center"]
	if e["n"] == 1:
		center = badge_center(anchor["kind"], anchor["x"], anchor["y"], anchor["rot"])
	var tl := (center - wh * 0.5).clamp(safe.position, safe.end - wh)
	_combo_at(e, tl, font)
	e["side"] = "center"


## R9b (R9d §2): the top-right status dock (inset 8, one row of H + 4 per group, the badge plus the device's short
## Chinese name or "N座"); never over a protected rect. Rows that no longer fit collapse into one "异常 N" row (the
## count of the abnormal devices not shown). Display only: modes, severity and members are unchanged.
func _dock(groups: Array, font: Font, mr: Rect2) -> void:
	var keep: Array = badge_keepout()
	var y := mr.position.y + 8
	var rest := 0
	for e in groups:
		if not e.get("dock", false):
			continue
		var d0: Dictionary = e["devs"][0]
		var extra: int = e["modes"][e["ids"][0]].size() - 1
		e["text"] = ("%d座" % e["n"]) if e["n"] > 1 else "%s%s" % [SHORT_NAME.get(d0["kind"], cat.kinds[d0["kind"]]["name"]), " +%d" % extra if extra > 0 else ""]
		var wh: Vector2 = _combo_size(e, font)[2]
		var placed := false
		while y + wh.y <= mr.end.y - 8:
			var rc := Rect2(Vector2(mr.end.x - 8 - wh.x, y), wh)
			y += wh.y + 4
			if not keep.any(func(k): return k.grow(4).intersects(rc)):
				_combo_at(e, rc.position, font)
				e["side"] = "dock"
				placed = true
				break
		if not placed:
			rest += e["n"]
			e["hidden"] = true
	if rest > 0:
		for e in groups:
			if e.get("hidden", false):
				e["text"] = "异常 %d" % rest
				var wh2: Vector2 = _combo_size(e, font)[2]
				_combo_at(e, Vector2(mr.end.x - 8 - wh2.x, maxf(mr.position.y + 8, mr.end.y - 8 - wh2.y)), font)
				e["hidden"] = false
				e["side"] = "dock-summary"
				break
	for i in range(groups.size() - 1, -1, -1):
		if groups[i].get("hidden", false):
			groups.remove_at(i)


## Screen size (px) of a map main badge: OVERHEAT_BADGE_PX for overheat, else ArtB04.BADGE_PX.
static func badge_px(mode: String) -> float:
	return OVERHEAT_BADGE_PX if mode == "overheat" else ArtB04.BADGE_PX


## Backplate rect of a status group's main badge (view px): the badge grown by BADGE_PLATE_PAD when
## its main mode is overheat, else an empty Rect2 (no plate). Never scaled with the map zoom.
static func badge_plate(g: Dictionary) -> Rect2:
	if g["mode"] != "overheat":
		return Rect2()
	return g["badge"].grow(BADGE_PLATE_PAD)


func _plate_box() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = C_BADGE_PLATE[art_theme]
	sb.border_color = C_BADGE_PLATE_EDGE[art_theme]
	sb.set_border_width_all(BADGE_PLATE_EDGE)
	sb.set_corner_radius_all(BADGE_PLATE_RADIUS)
	sb.anti_aliasing = true
	return sb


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
## as the building art drawn for that combination, except the A1 v005 combinations (no v005 outline
## delivered): their v004 outline keeps its v004 canvas, see _outline_rect.
func overlay_path(kind: String, rot: int, k: int) -> String:
	return ArtB04.OVERLAY["%s-r%d-%s" % [kind, rot * 90, art_theme]][k]


## Rect of the ground outline: the sprite rect, or for a v004 outline under v005 art the v004 canvas
## from the same top-left (both share the placement anchor; the v005 canvas only adds 18 px below).
func _outline_rect(kind: String, x: int, y: int, rot: int) -> Rect2:
	var r := sprite_rect(kind, x, y, rot)
	if _v005(kind, rot) != null and not overlay_path(kind, rot, 0).ends_with("-v005-proposal.svg"):
		var g: Array = Art.GEOM[kind][rot]
		r.size = Vector2(g[0], g[1]) * art_scale()
	return r


## Building under the pointer that gets the hover outline (none while building or moving).
func hover_device() -> int:
	return occ_at(hover) if preview.is_empty() and not build_mode else 0


func _ground_outline(id: int, k: int) -> void:
	var d := World.device(world, id)
	if d.is_empty() or d["field"] != fid:
		return
	if d["kind"] == "G1":
		# R9a (R9d §3): the one G1 frame wraps only the base (S), not the full cell / old 1x3 outline art.
		_draw_g1_frame(g1_frame_rect(d["x"], d["y"], d["rot"]), Color(0.96, 0.97, 0.93, 0.8) if k == 1 else C_PICK)
		return
	draw_texture_rect(_texture(overlay_path(d["kind"], d["rot"], k)), _outline_rect(d["kind"], d["x"], d["y"], d["rot"]), false)


## View rect of the VISIBLE tower + rotor of a G1 sprite rect r (R7a: the manifest's visible upper bounds
## over all 12 rotor frames, padded; not the transparent canvas above G1_SPLIT). Occlusion uses this.
func g1_upper_rect(rot: int, r: Rect2) -> Rect2:
	var b: Array = ArtG1.UPPER_VISIBLE[rot % 2]
	var pad: float = ArtG1.UPPER_PAD
	var s := art_scale()
	return Rect2(r.position + Vector2(b[0] - pad, b[1] - pad) * s, Vector2(b[2] + 2 * pad, b[3] + 2 * pad) * s)


## UI-IMPL-R3 R9a (V-P2-03; R9d r9-design-decisions.md §3): the ONE visible interaction frame of a G1 wraps only
## its main concrete base, S_art in the sprite canvas (art units; index 0 = r0/r180, 1 = r90/r270), i.e.
## L.position + (0.26, 0.38) * L.size with size (0.55, 0.20) * L.size on the same transform as the sprite.
## Display only: hits, placement, occupancy, occlusion and keyboard focus keep the full logical 1x1 cell.
const G1_FRAME_ART := [Rect2(38, 210, 55, 15), Rect2(138, 135, 55, 15)]
## Fill of the full logical cell under a G1 frame (R9d §3: at most alpha 0.08; no second cell edge).
const G1_CELL_FILL_ALPHA := 0.08


## View rect S of the G1 base frame at (x, y, rot).
func g1_frame_rect(x: int, y: int, rot: int) -> Rect2:
	var r := sprite_rect("G1", x, y, rot)
	var a: Rect2 = G1_FRAME_ART[rot % 2]
	var s := art_scale()
	return Rect2(r.position + a.position * s, a.size * s)


## Stroke width of the G1 base frame: round(2 * ui_scale), drawn inward (R9d §3).
func g1_frame_width() -> float:
	return float(roundi(2.0 * ui_scale))


func _draw_g1_frame(sf: Rect2, col: Color) -> void:
	var w := g1_frame_width()
	draw_rect(sf.grow(-w * 0.5), col, false, w)


## R9d §3 label T for a G1 frame S on logical cell L: below S (4 px, centred), else right of L (8 px, centred on
## S), else left of L (8 px); each fully inside map_rect shrunk by 4 and clear (4 px) of every visible G1's
## upper bounds and of S. Returns the position, or null when all three fail (the caller then draws no floating
## tag; a host with toolbar_tag_enabled receives that exact label in its existing current-object slot).
func g1_tag_pos(font: Font, sf: Rect2, cell: Rect2, text: String) -> Variant:
	var tsz := _tag_size(font, text)
	var cy := sf.get_center().y - tsz.y * 0.5
	var cands := [Vector2(sf.get_center().x - tsz.x * 0.5, sf.end.y + 4), Vector2(cell.end.x + 8, cy), Vector2(cell.position.x - 8 - tsz.x, cy)]
	var safe := Rect2(map_rect()).grow(-4)
	var keep: Array = [sf.grow(4)]
	if toolbar_tag_enabled:
		# Every drawn circle, including edge-clamped neighbours, precedes the tag in the layer order.
		for c in _mark_cells:
			var mr := _mark_rect(c)
			if mr.has_area(): keep.append(mr.grow(4))
	elif preview_mark_rect().has_area():
		keep.append(preview_mark_rect().grow(4))
	for d in world.get("devices", []):
		if d["kind"] == "G1" and d["field"] == fid:
			keep.append(g1_upper_rect(d["rot"], sprite_rect("G1", d["x"], d["y"], d["rot"])).grow(4))
	for c in cands:
		var tr := Rect2(c, tsz)
		if safe.encloses(tr) and keep.all(func(k): return not k.intersects(tr)):
			return c
	return null


## G1 from its existing layers (rotorless body + one rotor frame): the body split at G1_SPLIT so the
## base and the upper part take their own alpha; the rotor follows the upper alpha.
func _draw_g1(rot: int, r: Rect2, frame: int, base_a: float, upper_a: float) -> void:
	var tex := _texture(ArtG1.ROTOR[rotor_key(rot)][0])
	var g: Array = building_geom("G1", rot)
	var k: float = G1_SPLIT[rot % 2] / float(g[1])
	var ts := tex.get_size()
	draw_texture_rect_region(tex, Rect2(r.position, Vector2(r.size.x, r.size.y * k)), Rect2(0, 0, ts.x, ts.y * k), Color(1, 1, 1, upper_a))
	draw_texture_rect_region(tex, Rect2(r.position + Vector2(0, r.size.y * k), Vector2(r.size.x, r.size.y * (1.0 - k))),
		Rect2(0, ts.y * k, ts.x, ts.y * (1.0 - k)), Color(1, 1, 1, base_a))
	draw_texture_rect(_texture(ArtG1.rotor_frame(art_theme, frame)), rotor_rect(rot, r), false, Color(1, 1, 1, upper_a))


func rotor_key(rot: int) -> String:
	return "r%d-%s" % [rot * 90, art_theme]


## Rotor frame of G1 row d: (visual frame + pose offset) % 12 while it really generates in the live
## view; a stopped rotor keeps the frame it stopped on (never run: the pose offset, i.e. the v004
## still pose).
func rotor_index(d: Dictionary, fr: Dictionary) -> int:
	var off: int = ArtG1.ROTOR[rotor_key(d["rot"])][3]
	if live_motion and generating(d, fr):
		var i := (wind_frame + off) % ArtB04.WIND_FRAMES
		_rotor_hold[d["id"]] = i
		return i
	return _rotor_hold.get(d["id"], off)


## Rotor frame rect of a G1 sprite rect r: frame centre on the pivot.
func rotor_rect(rot: int, r: Rect2) -> Rect2:
	var rt: Array = ArtG1.ROTOR[rotor_key(rot)]
	var s := art_scale()
	return Rect2(r.position + (Vector2(rt[1], rt[2]) - Vector2(ArtB04.ROTOR_CENTER[0], ArtB04.ROTOR_CENTER[1])) * s,
		Vector2.ONE * ArtB04.ROTOR_UNITS * s)


func set_wind_frame(i: int) -> void:
	wind_frame = posmod(i, ArtB04.WIND_FRAMES)
	queue_redraw()


## UI-LAYOUT-A (D7): the zoom step the first view opens at (the main map 75 %, the layout draft 100 %),
## and the safe margin the 全场 step keeps around the whole field.
var initial_zi := 1
var fit_margin := 0


## 全场: the largest whole percent at which the whole field (every cell) fits the map area less
## fit_margin on each side; centred. Counts as a player view change (not re-centred on resize).
func fit_whole() -> void:
	if basis == null:
		return
	initial_fit_note = ""
	_refit()
	_user_view = true
	_placed = true
	queue_redraw()


func _refit() -> void:
	var mr := map_rect()
	var avail := Vector2(mr.size) - Vector2.ONE * 2 * fit_margin
	basis.fit = LayoutSpec.fit_pct(basis.w, basis.h, GridBasis.CW, GridBasis.CH, avail)
	basis.zi = -1
	basis.clamp_to(mr)


func set_ui_scale(s: float) -> void:
	ui_scale = s
	hdr_fs = roundi(BASE_HDR_FS * s)
	_sync_coords()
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
		if basis.zi < 0:
			_refit()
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
	_fog_ghost.clear()
	_whole = _whole_for(fid)
	_terr = _terrain_for(fid)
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
	var had: bool = not world.is_empty()
	var prev_bought: Array = World.field_rec(world, fid)["expansions_bought"] if had else []
	world = w
	var f: Dictionary = cat.fields[fid]
	occ = World.occupancy(cat, w, fid)
	lands.resize(f["w"] * f["h"])
	var bought: Array = World.field_rec(w, fid)["expansions_bought"]
	# A3: a zone bought since the last published world fades its fog out (same field record compared,
	# so switching fields never re-ghosts a zone that was already bought).
	if had:
		for comp in comps:
			if not comp["eid"] in prev_bought and comp["eid"] in bought:
				_fog_ghost.append({"eid": comp["eid"], "cells": comp["cells"], "a": 1.0})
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


func coords_shown() -> bool:
	# Placement modes (build, move preview) and the keyboard cursor show them. R9b: "never" (the LAY-01 draft,
	# R9d §1 reference) keeps the whole net map for the initial land; cells stay readable from the hover / tags.
	if coords == "never":
		return false
	return coords == "always" or build_mode or not preview.is_empty() or kbd_cursor() != GridBasis.NONE


func _sync_coords() -> void:
	var on := coords_shown()
	hdr_w = roundi(BASE_HDR_W * ui_scale) if on else 0
	hdr_h = roundi(BASE_HDR_H * ui_scale) if on else 0


## Map area (excludes the header strips).
func map_rect() -> Rect2i:
	return Rect2i(hdr_w, hdr_h, maxi(int(size.x) - hdr_w, 0), maxi(int(size.y) - hdr_h, 0))


## R5 (LAY-01): pixel height the initial land (zone "0" bounding box) needs at the initial zoom, plus the
## header strip and the fit margins (the layout draft keeps its map at least this tall).
func initial_land_height() -> float:
	if cat == null or basis == null:
		return 0.0
	var f: Dictionary = cat.fields[fid]
	var lo: int = f["h"]
	var hi := -1
	for y in f["h"]:
		for x in f["w"]:
			if cat.zone(fid, x, y) == "0":
				lo = mini(lo, y)
				hi = maxi(hi, y)
	if hi < lo:
		return 0.0
	var zi: int = basis.zi
	basis.zi = initial_zi
	var ch: float = basis.cell_size().y
	basis.zi = zi
	return (hi - lo + 1) * ch + hdr_h + 2 * fit_margin + 2


func _place_initial() -> void:
	if _placed or basis == null or size.x < 1 or size.y < 1:
		return
	_placed = true
	var f: Dictionary = cat.fields[fid]
	# Initial view: initial_zi (main 75 %, draft 100 %), centred on the initial land (zone "0") bounding box.
	var lo := Vector2i(f["w"], f["h"])
	var hi := Vector2i(-1, -1)
	for y in f["h"]:
		for x in f["w"]:
			if cat.zone(fid, x, y) == "0":
				lo = Vector2i(mini(lo.x, x), mini(lo.y, y))
				hi = Vector2i(maxi(hi.x, x), maxi(hi.y, y))
	basis.zi = initial_zi
	var ir := Rect2i(lo, hi - lo + Vector2i.ONE)
	basis.center_on(ir, map_rect())
	# R9b (R9d §5): minimal pan so the initial land and its G1 visible tops (E) sit inside the map less 8 px;
	# F05 / F06 (user decision 2026-11-02) may open at the largest zoom below 75 % that fits, labelled.
	camera_model = _frame_initial(ir)
	if cover_fit_allowed() and not camera_model.get("adapted", false) and not camera_model.has("blocked"):
		camera_model = _cover_initial(ir, camera_model)
	initial_fit_note = camera_model.get("note", "")
	framed.emit()
	queue_redraw()


## R9b (R9d §5): safe inset of the initial composition inside the map rect (px, every side).
const CAMERA_SAFE := 8.0
## R9b (user decision 2026-11-02, B-LAY-WIDE): fields that may open at an explicit "适配初始地块" zoom when the
## initial land cannot fit at the default zoom.
const ADAPT_FIELDS := ["F05", "F06"]
## R9g-3 (user decision 2026-11-03, COVER-1920; R9d4 §2): the main map only. When at the composed zoom no single pan
## lets the production terrain T cover V.grow(2) while E stays inside V less CAMERA_SAFE, the initial / reset view
## uses the smallest whole percent above it at which both hold, labelled "适配视口 · N%". Computed from the real
## V / T / E (no fixed percent); any other field / window / scale keeps its composition (75 %).
var cover_fit := false

## Approved measurement set: r9g2/terrain/manifest.json cover_1920_vte.
## Other pages/scales with newly observed exposure require a separate decision.
func cover_fit_allowed() -> bool:
	return cover_fit and fid == "F01" and get_viewport_rect().size == Vector2(1920, 1080) and is_equal_approx(ui_scale, 1.0)

const COVER_PAD := 2.0
## R9b: the last initial-composition measurement ({V, I, E, shift, fits, zoom_pct, adapted, blocked}) and the
## "适配初始地块 · N%" note while that zoom is still the view's ("" otherwise; hosts show it in an existing chip).
var camera_model := {}
var initial_fit_note := ""


## E of the initial land rect ir at the current basis: the land plus the visible upper part of every G1 on it.
func _initial_extent(ir: Rect2i) -> Dictionary:
	var I := Rect2(basis.cell_rect(ir.position.x, ir.position.y)).merge(Rect2(basis.cell_rect(ir.end.x - 1, ir.end.y - 1)))
	var E := I
	var us: Array = []
	for d in world.get("devices", []):
		if d["kind"] == "G1" and d["field"] == fid and ir.has_point(Vector2i(d["x"], d["y"])):
			var u := g1_upper_rect(d["rot"], sprite_rect("G1", d["x"], d["y"], d["rot"]))
			us.append(u)
			E = E.merge(u)
	return {"I": I, "E": E, "U": us}


## One minimal shift of the whole basis (sprites, terrain, frames and hits move together) bringing E inside V
## less CAMERA_SAFE; the shift nearest 0 in each axis's feasible range. Returns the measurement.
func _frame_initial(ir: Rect2i) -> Dictionary:
	var V := Rect2(map_rect())
	var m := _shift_into(ir, V)
	m["zoom_pct"] = basis.zoom_pct()
	if m["fits"] and fid in ADAPT_FIELDS and is_inside_tree() and get_viewport_rect().size.x < 1600.0:
		# R9g (A3a terrain T-P2-01; user decision 2026-11-02): the 1280 initial view of F05 / F06 always names the
		# explicit initial-land composition with the real percent, also when the default 75 % already fits.
		m["note"] = "适配初始地块 · %d%%" % basis.zoom_pct()
		return m
	if m["fits"] or not fid in ADAPT_FIELDS:
		if not m["fits"]:
			m["blocked"] = "B-CAMERA-FIT: the initial land and its G1 tops do not fit %s at %d%%" % [V.size, basis.zoom_pct()]
		return m
	# F05 / F06: the largest whole percent below the default at which E fits (never a silent whole-field fit).
	for pct in range(GridBasis.ZOOMS[initial_zi] - 1, 9, -1):
		basis.zi = -1
		basis.fit = pct
		basis.center_on(ir, map_rect())
		var m2 := _shift_into(ir, V)
		if m2["fits"]:
			m2["zoom_pct"] = pct
			m2["adapted"] = true
			m2["note"] = "适配初始地块 · %d%%" % pct
			return m2
	basis.zi = initial_zi
	basis.center_on(ir, map_rect())
	m["blocked"] = "B-CAMERA-FIT: no zoom fits the initial land of %s" % fid
	return m


## R9g-3: the pan (nearest 0) that keeps E in V less CAMERA_SAFE and makes T cover V.grow(COVER_PAD), or ok = false.
func _cover_try(ir: Rect2i, V: Rect2) -> Dictionary:
	var E: Rect2 = _initial_extent(ir)["E"]
	var T := terrain_rect()
	var Vg := V.grow(COVER_PAD)
	var lo := Vector2.ZERO
	var hi := Vector2.ZERO
	for a in 2:
		var c_lo: float = V.position[a] + CAMERA_SAFE - E.position[a]
		var c_hi: float = V.end[a] - CAMERA_SAFE - E.end[a]
		var t_lo: float = Vg.end[a] - T.end[a]
		var t_hi: float = Vg.position[a] - T.position[a]
		lo[a] = maxf(c_lo, t_lo)
		hi[a] = minf(c_hi, t_hi)
	var ok := T.size.x > 0 and lo.x <= hi.x and lo.y <= hi.y
	var sh := Vector2(clampf(0.0, lo.x, hi.x), clampf(0.0, lo.y, hi.y)) if ok else Vector2.ZERO
	# whole-px pan that stays inside both intervals
	sh = Vector2(clampf(roundf(sh.x), ceilf(lo.x), floorf(hi.x)), clampf(roundf(sh.y), ceilf(lo.y), floorf(hi.y))) if ok else sh
	ok = ok and ceilf(lo.x) <= floorf(hi.x) and ceilf(lo.y) <= floorf(hi.y)
	return {"ok": ok, "shift": sh, "T": T, "E": E}


## R9g-3 (COVER-1920): see cover_fit. Returns the measurement with T, the cover state and, when the zoom had to
## rise, adapted / note "适配视口 · N%"; blocked (with V / T / E) when no zoom up to 150 % works.
func _cover_initial(ir: Rect2i, m: Dictionary) -> Dictionary:
	if _terr.is_empty():
		return m
	var V := Rect2(map_rect())
	var base_zi: int = basis.zi
	var base_fit: int = basis.fit
	var base_origin: Vector2i = basis.origin
	var r := _cover_try(ir, V)
	if r["ok"]:
		basis.origin += Vector2i(r["shift"])
		var ex := _initial_extent(ir)
		m["I"] = ex["I"]; m["E"] = ex["E"]; m["T"] = terrain_rect(); m["cover"] = "covered"
		return m
	var start: int = basis.zoom_pct()
	for pct in range(start + 1, 151):
		basis.zi = -1
		basis.fit = pct
		basis.center_on(ir, map_rect())
		var r2 := _cover_try(ir, V)
		if r2["ok"]:
			basis.origin += Vector2i(r2["shift"])
			var ex2 := _initial_extent(ir)
			return {"V": V, "I": ex2["I"], "E": ex2["E"], "U": ex2["U"], "T": terrain_rect(), "shift": r2["shift"],
				"fits": true, "adapted": true, "cover": "viewport-fit", "zoom_pct": pct, "from_pct": start,
				"note": "适配视口 · %d%%" % pct}
	basis.zi = base_zi
	basis.fit = base_fit
	basis.origin = base_origin
	m["T"] = r["T"]
	m["cover"] = "blocked"
	m["blocked"] = "COVER-1920: no zoom up to 150 %% covers V %s with T and keeps E (V %s, T %s, E %s)" % [V.size, V, r["T"], r["E"]]
	return m


func _shift_into(ir: Rect2i, V: Rect2) -> Dictionary:
	var ex := _initial_extent(ir)
	var E: Rect2 = ex["E"]
	var lo := V.position + Vector2.ONE * CAMERA_SAFE - E.position
	var hi := V.end - Vector2.ONE * CAMERA_SAFE - E.end
	# The basis is integer-pixel aligned. A feasible continuous interval can have no
	# integer point; rounding its lower bound can also leave E short of the safe inset.
	var ilo := lo.ceil()
	var ihi := hi.floor()
	var fits := ilo.x <= ihi.x and ilo.y <= ihi.y
	var sh := Vector2.ZERO
	if fits:
		sh = Vector2(clampf(0.0, ilo.x, ihi.x), clampf(0.0, ilo.y, ihi.y))
		basis.origin += Vector2i(sh)
		ex = _initial_extent(ir)
		fits = V.grow(-CAMERA_SAFE).encloses(ex["E"])
	return {"V": V, "I": ex["I"], "E": ex["E"], "U": ex["U"], "shift": sh, "fits": fits, "adapted": false,
		"content_lo": lo, "content_hi": hi, "integer_lo": ilo, "integer_hi": ihi}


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
	_sync_coords()
	if p.x < hdr_w or p.y < hdr_h or p.x >= size.x or p.y >= size.y:
		return GridBasis.NONE
	return basis.cell_at(p)


func occ_at(c: Vector2i) -> int:
	if c == GridBasis.NONE or c.x < 0 or c.y < 0 or c.x >= basis.w or c.y >= basis.h:
		return 0
	return occ[c.y * basis.w + c.x]


func pan_by(d: Vector2) -> void:
	initial_fit_note = ""
	var t := d + _pan_rem
	var step := Vector2i(roundi(t.x), roundi(t.y))
	_pan_rem = t - Vector2(step)
	basis.origin += step
	basis.clamp_to(map_rect())
	_user_view = true
	queue_redraw()


func zoom_step(p: Vector2, dir: int) -> bool:
	var before: int = basis.zi
	basis.zoom_at(p, basis.next_zi(dir) if absi(dir) == 1 else clampi(basis.zi + dir, 0, GridBasis.ZOOMS.size() - 1))
	if basis.zi == before:
		return false
	initial_fit_note = ""  # R9b: a player zoom is the real zoom from now on, never "适配初始地块"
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
		# R9b: with strips that do not re-fit the map ("auto" / "never") the first cursor cell is the centre of
		# the placement rect (the whole view), so strips appearing with the cursor never change it.
		var pr: Rect2 = Rect2(map_rect()) if coords == "always" else Rect2(Vector2.ZERO, size)
		c = basis.cell_raw(pr.get_center())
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
	initial_fit_note = ""
	basis.origin += Vector2i(d)
	basis.clamp_to(map_rect())
	_user_view = true
	queue_redraw()


## A2 定位: centre the view on the bounding box of cells at the current zoom (a player view change).
func center_cells(cells: Array) -> void:
	if basis == null or cells.is_empty():
		return
	var r := Rect2i(cells[0], Vector2i.ONE)
	for c in cells:
		r = r.merge(Rect2i(c, Vector2i.ONE))
	initial_fit_note = ""
	basis.center_on(r, map_rect())
	_user_view = true
	_placed = true
	queue_redraw()


func set_preview(p: Dictionary, ok: bool) -> void:
	preview = p
	preview_ok = ok
	queue_redraw()


## A3 fog: advance every ghost's alpha by dt (the same code path _process uses; callable with a fixed
## dt from tests so the fade is deterministic in headless runs).
func fog_fade_tick(dt: float) -> void:
	if _fog_ghost.is_empty():
		return
	for g in _fog_ghost:
		g["a"] = maxf(g["a"] - dt / FOG_FADE_S, 0.0)
	var done := {}
	for g in _fog_ghost:
		if g["a"] <= 0.0: done[g["eid"]] = true
	_fog_ghost = _fog_ghost.filter(func(g): return g["a"] > 0.0)
	for eid in done:
		if not _fog_ghost.any(func(g): return g["eid"] == eid):
			obstacles_cleared.emit(eid)
	queue_redraw()


## The unpurchased expansion component the cell belongs to, or {} (a cell on owned / central / terrain
## land returns {}). Ground truth is the same World.land the economy uses; the fog never changes it.
func fog_comp_at(c: Vector2i) -> Dictionary:
	if c == GridBasis.NONE or world.is_empty():
		return {}
	for comp in comps:
		if comp["eid"] in World.field_rec(world, fid)["expansions_bought"]:
			continue
		if comp["cells"].has(c):
			return comp
	return {}


## The expansion a fogged cell can buy (short label + cost), or "" — the hover chip / status text.
func fog_label(c: Vector2i) -> String:
	var comp := fog_comp_at(c)
	if comp.is_empty():
		return ""
	var eid: String = comp["eid"]
	return "%s · %d 金币" % [eid.get_slice("-", 1), cat.expansions[eid]["cost_C"]]


## Soft programmatic fog over the given cells (alpha 0..1 scales every layer): per cell three nested
## translucent rects (outer -> inner, alpha rising) merge into a soft cloud without any asset.
func _fog_draw(cells: Array, a: float) -> void:
	for c in cells:
		var r := _rect(c)
		var inset: float = r.size.y * 0.30
		for i in FOG_LAYERS.size():
			var lay: float = FOG_LAYERS[i] * FOG_ALPHA * a
			draw_rect(r.grow(-inset * (1.0 - float(i) / float(FOG_LAYERS.size() - 1))), Color(C_FOG, lay))


func _process(dt: float) -> void:
	if input != null and input.st == input.PRESS_DEVICE:
		input.tick(last_p)
	if not _fog_ghost.is_empty():
		fog_fade_tick(dt)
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
					# Issue #27: clicking a status badge selects and locates the abnormal device.
					if input.st == input.IDLE:
						for g in _last_groups:
							if (g["rect"] as Rect2).has_point(ev.position) and not g["ids"].is_empty():
								badge_clicked.emit(int(g["ids"][0]))
								queue_redraw()
								pointer_pressed.emit()
								accept_event()
								return
					# A3: a press on a fogged expansion cell while idle may open the purchase dialog
					# (the host decides); build / move / pan presses never trigger it.
					if input.st == input.IDLE:
						var fc := hit_cell(ev.position)
						var fc_comp := fog_comp_at(fc)
						if not fc_comp.is_empty():
							expansion_clicked.emit(fc_comp["eid"])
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


## Issue #27: hover tooltip explaining status badges and actionable repair/cooling guidance.
func _get_tooltip(at_position: Vector2) -> String:
	if world.is_empty() or cat == null:
		return ""
	for g in _last_groups:
		if (g["rect"] as Rect2).has_point(at_position):
			var lines: PackedStringArray = []
			var shown := 0
			for d in g["devs"]:
				var ms: Array = g["modes"].get(d["id"], [])
				if ms.is_empty():
					continue
				var nm: String = cat.kinds[d["kind"]]["name"]
				var extra := "（剩 %d%%）" % life_pct(cat, d) if ms[0] == "low-life" else ""
				lines.append("#%d %s：%s%s" % [d["id"], nm, modes_text(ms), extra])
				shown += 1
				if shown >= 3:
					break
			if g["devs"].size() > shown:
				lines.append("另有 %d 台设备存在状态提示" % (g["devs"].size() - shown))
			var main_mode: String = g["mode"]
			if MODE_DESC.has(main_mode):
				lines.append("说明：" + MODE_DESC[main_mode])
			lines.append("操作：点击角标可直接选中并定位该设备")
			return "\n".join(lines)
	var id := hover_device()
	if id != 0:
		var d := World.device(world, id)
		if not d.is_empty():
			var ms := status_modes_with_cat(cat, d)
			if not ms.is_empty():
				var nm: String = cat.kinds[d["kind"]]["name"]
				var extra := "（剩 %d%%）" % life_pct(cat, d) if ms[0] == "low-life" else ""
				return "#%d %s：%s%s\n%s" % [d["id"], nm, modes_text(ms), extra, MODE_DESC.get(ms[0], "")]
	return ""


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


## R9g14b7 (B3, LAY-01 "风机底座 · 1×1"): text 4 px from each side; a tag ending in a Latin letter / digit / "×" gets
## 2 px more on the right — Source Han Sans' digits have almost no right side bearing (CJK glyphs keep ~1 px), so
## the last digit sat on the edge; this matches the right inner space of the CJK-ended tags.
func _tag_size(font: Font, txt: String) -> Vector2:
	var tail := 2.0 if txt != "" and txt.unicode_at(txt.length() - 1) < 0x2E80 else 0.0
	return Vector2(font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, LABEL_FS).x + 8 + tail, font.get_height(LABEL_FS) + 2)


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
## R9c (R9d3 §4.3): the ✓ centre of cell c: the cell centre, or for the current preview anchor its logical cell's
## bottom-right corner inset (L.right − 10, L.bottom − 10), clear of the base frame.
func mark_center(c: Vector2i) -> Vector2:
	var L := _rect(c)
	if not preview.is_empty() and c == Vector2i(preview["x"], preview["y"]):
		return L.end - Vector2(MARK_R + 2, MARK_R + 2)
	return L.get_center()


func mark_radius() -> float:
	return minf(MARK_R, minf(basis.cell_size().x, basis.cell_size().y) * 0.2) if basis.zoom_pct() < 75 else MARK_R


## Actual circle bounds shared by drawing and avoidance. This never changes the legal anchor set.
func _mark_rect(c: Vector2i) -> Rect2:
	var r := mark_radius()
	var vis := _rect(c).intersection(Rect2(map_rect()).grow(-2.0)).grow(-r)
	if vis.size.x < 0.0 or vis.size.y < 0.0:
		return Rect2()
	var p := mark_center(c).clamp(vis.position, vis.end)
	return Rect2(p - Vector2.ONE * r, Vector2.ONE * 2 * r)


## Rect of the drawn preview anchor's ✓ circle, including its edge clamp, or Rect2().
func preview_mark_rect() -> Rect2:
	if preview.is_empty() or basis == null:
		return Rect2()
	var c := Vector2i(preview["x"], preview["y"])
	return _mark_rect(c) if c in _mark_cells else Rect2()


func _draw_marks() -> void:
	mark_model = []
	var rad := mark_radius()
	for c in _mark_cells:
		var bounds := _mark_rect(c)
		if not bounds.has_area(): continue
		var p := bounds.get_center()
		# #173B31 at 86 % disc, 1.5 px #B7E6AC ring, 2 px #D3F6BC tick (R9d3 §4.3).
		draw_circle(p, rad, Color(Color("#173B31"), 0.86))
		draw_arc(p, rad - 0.75, 0, TAU, 32, Color("#B7E6AC"), 1.5, true)
		var t := rad * 0.5
		draw_line(p + Vector2(-t, 0.05 * t), p + Vector2(-0.25 * t, 0.7 * t), Color("#D3F6BC"), 2.0, true)
		draw_line(p + Vector2(-0.25 * t, 0.7 * t), p + Vector2(t, -0.6 * t), Color("#D3F6BC"), 2.0, true)
		mark_model.append({"cell": c, "center": p, "radius": rad})


func _placement_mark(r: Rect2, available: bool) -> void:
	var p := r.position + r.size*Vector2(0.8,0.78)
	var s := minf(r.size.x,r.size.y)*0.12
	var col := Color(0.12,0.42,0.2,0.85) if available else Color(0.62,0.22,0.18,0.85)
	if available:
		# R3 S1c (A-02): a centred deep-green disc with a light tick (stable contrast on any ground).
		var c := r.get_center()
		var rad := clampf(minf(r.size.x, r.size.y) * 0.2, 6.0, 14.0)
		draw_circle(c, rad + 1.5, Color(0.93, 0.97, 0.92, 0.85))
		draw_circle(c, rad, Color(0.13, 0.42, 0.25, 0.95))
		var t := rad * 0.55
		draw_line(c + Vector2(-t, 0.05 * t), c + Vector2(-0.25 * t, 0.7 * t), Color(0.93, 0.98, 0.92), maxf(1.6, rad * 0.22), true)
		draw_line(c + Vector2(-0.25 * t, 0.7 * t), c + Vector2(t, -0.6 * t), Color(0.93, 0.98, 0.92), maxf(1.6, rad * 0.22), true)
		return
	if available:
		draw_line(p+Vector2(-s,0),p+Vector2(-s*0.2,s*0.65),col,2,true)
		draw_line(p+Vector2(-s*0.2,s*0.65),p+Vector2(s,-s*0.7),col,2,true)
	else:
		draw_line(p-Vector2(s,s),p+Vector2(s,s),col,2,true)
		draw_line(p+Vector2(-s,s),p+Vector2(s,-s),col,2,true)


## Legal build anchors of build_kind / build_rot in the current world (whole footprint, coins, tech).
func _legal_anchor(x: int, y: int) -> bool:
	# R3 S3 (BUILD-MOVE): while moving, the moved kind / rotation, with the device itself excluded.
	var k := build_kind
	var rot := build_rot
	var self_id := 0
	if not build_mode and not preview.is_empty() and preview.get("self_id", 0) != 0:
		k = preview["kind"]
		rot = preview["rot"]
		self_id = preview["self_id"]
	if k == "" or not cat.kinds.has(k):
		return false
	var key := [k, rot, self_id, world.get("seq"), world.get("t"), fid, world["devices"].size(), marks_version]
	if key != _marks_key:
		_marks_key = key
		_marks = {}
		build_marks = []
	var c := Vector2i(x, y)
	if not _marks.has(c):
		_marks[c] = bool(legal_fn.call(k, x, y, rot, self_id)) if legal_fn.is_valid() \
			else Commands.placement_reasons(cat, world, fid, k, x, y, rot, self_id).is_empty()
		if _marks[c]:
			build_marks.append(c)
	return _marks[c]


func _draw() -> void:
	_mark_cells.clear()
	_sync_coords()
	var placing: bool = build_mode or (not preview.is_empty() and preview.get("self_id", 0) != 0)
	draw_rect(Rect2(Vector2.ZERO, size), C_BG)
	if basis == null or cat == null or world.is_empty():
		return
	var font := get_theme_default_font()
	var vr := _visible_range()
	var fw: int = basis.w
	var s := art_scale()
	# Terrain. With a whole-field composite: the image once over the map rect (anchor cell (0,0), same
	# 0.96 x zoom as the sprites), then only the runtime layers per cell: weak grid corners on owned
	# land. Otherwise the B01 v004 components: meadow + grid corners on land, outcrops on rock with a
	# fringe above buildable ground. Unpurchased zones: meadow (v004) + the A3 fog pass below.
	var terr_v2 := not _terr.is_empty()
	if terr_v2:
		# R7 / R9a: the opaque ground (base + permanent outer / inner, pre-composited) over the padded canvas, then
		# the obstacles of unbought (or fading) expansions only.
		var tr := terrain_rect()
		draw_texture_rect(_terr["ground"], tr, false)
		var oa := obstacle_alphas()
		for eid in Terrain.FIELDS[fid]["expansions"]:
			if oa.get(eid, 0.0) > 0.0:
				draw_texture_rect(_terr[eid], tr, false, Color(1, 1, 1, oa[eid]))
	elif _whole != null:
		draw_texture_rect(_whole, Rect2(Vector2(basis.cell_pos(0, 0)), Vector2(basis.map_size())), false)
	for y in range(vr.position.y, vr.end.y):
		for x in range(vr.position.x, vr.end.x):
			var r := Rect2(basis.cell_rect(x, y))
			var l := lands[y * fw + x]
			if _whole != null or terr_v2:
				if l == L_LAND:
					draw_texture_rect(art("terrain/land-grid-corners"), r, false)
				if placing and _legal_anchor(x, y):
					_mark_cells.append(Vector2i(x, y))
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
			if placing and _legal_anchor(x, y):
				_mark_cells.append(Vector2i(x, y))
	# A3: soft fog over the unpurchased expansion zones only — no corner brackets, grid frames or 未购
	# outlines. Owned land, the central mask and terrain stay untouched; buildability stays World.land.
	var fogged: Array = []
	var chips: Array = []
	var bought: Array = World.field_rec(world, fid)["expansions_bought"]
	for comp in comps:
		if comp["eid"] in bought:
			continue
		if not terr_v2:
			_fog_draw(comp["cells"], 1.0)
		fogged.append({"eid": comp["eid"], "cells": comp["cells"], "alpha": 1.0, "render": "obstacle-layer" if terr_v2 else "fog"})
	for g in _fog_ghost:
		if not terr_v2:
			_fog_draw(g["cells"], g["a"])
		fogged.append({"eid": g["eid"], "cells": g["cells"], "alpha": g["a"], "ghost": true, "render": "obstacle-layer" if terr_v2 else "fog"})
	# Hover price chip on a fogged cell (not while building: the placement marks own the cell then).
	var fc_comp := fog_comp_at(hover) if not build_mode else {}
	if not fc_comp.is_empty():
		var label: String = fog_label(hover)
		var sz := _tag_size(font, label)
		var mr := Rect2(map_rect())
		var cp := Vector2(_rect(hover).position.x + 4, _rect(hover).position.y - sz.y - 4).clamp(mr.position, mr.end - sz)
		draw_rect(Rect2(cp, sz), C_TAG)
		draw_string(font, cp + Vector2(4, 1 + font.get_ascent(LABEL_FS)), label, HORIZONTAL_ALIGNMENT_LEFT, -1, LABEL_FS, Color.WHITE)
		chips.append({"eid": fc_comp["eid"], "text": label, "box": Rect2(cp, sz)})
	fog_model = {"fogged": fogged, "chips": chips, "ghost_eids": _fog_ghost.map(func(g): return g["eid"])}
	# Ground outline of the interaction targets only (B04): the selected building, and the hovered
	# one when it is another building. Under the sprites, so tall art covers it as on the ground.
	var hv := hover_device()
	selection_model = {}
	var pick := World.device(world, selected) if selected != 0 else {}
	# R3 S3 (BUILD-MOVE): while the selected building is being moved, the move preview frame is the
	# only focus (no second frame / tag at its old place).
	var moving_sel: bool = not preview.is_empty() and preview.get("self_id", 0) == selected and selected != 0
	if moving_sel:
		pick = {}
	if not pick.is_empty() and pick["field"] != fid:
		pick = {}
	if not pick.is_empty():
		var pcells: Array = World.placed_cells(cat, pick["kind"], pick["x"], pick["y"], pick["rot"])
		var box := _rect(pcells[0])
		for c in pcells:
			box = box.merge(_rect(c))
		box = box.grow(-1.0)
		var is_g1: bool = pick["kind"] == "G1"
		# R9a (R9d §3): a G1 keeps a faint full-cell fill (alpha <= 0.08, no edge) and draws only the base frame S.
		draw_rect(box, Color(C_PICK_FILL, G1_CELL_FILL_ALPHA) if is_g1 else C_PICK_FILL)
		var bsz: Vector2i = cat.size(pick["kind"], pick["rot"])
		# "box" / "logical_box": the full logical footprint (occlusion focus, keyboard, hits); "frame": the one
		# drawn frame (G1: the base frame S; other kinds: the logical box, unchanged).
		selection_model = {"id": selected, "box": box, "logical_box": box, "cells": pcells, "dimmed": [],
			"frame": g1_frame_rect(pick["x"], pick["y"], pick["rot"]) if is_g1 else box, "kind": pick["kind"],
			"tag": "%s底座 · %d×%d" % [SHORT_NAME.get(pick["kind"], cat.kinds[pick["kind"]]["name"]), bsz.x, bsz.y]}
		if is_g1:
			# R9b: T is placed before the badges (R9d §3 → §2), so the badges can keep clear of it.
			var gp0 = g1_tag_pos(get_theme_default_font(), selection_model["frame"], box.grow(1.0), selection_model["tag"])
			selection_model["tag_box"] = Rect2(gp0, _tag_size(get_theme_default_font(), selection_model["tag"])) if gp0 != null else Rect2()
	# R3: the gold footprint frame replaces the sprite-sized B04 selected outline (one frame, around
	# the logical footprint); the B04 outline stays for the hovered building.
	if selected != 0 and not moving_sel and (selection_model.is_empty() or not dim_unselected):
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
	var fade: bool = dim_unselected and not selection_model.is_empty() and preview.is_empty() and not build_mode
	# Footprints whose base must stay readable (selection, build / move preview), for the G1 occlusion.
	occlusion_model = []
	var focus: Array = []
	if not selection_model.is_empty():
		focus.append(Rect2(selection_model["box"]).grow(-1.0))
	if not preview.is_empty():
		var fp: Array = World.placed_cells(cat, preview["kind"], preview["x"], preview["y"], preview["rot"])
		var fb := _rect(fp[0])
		for c in fp:
			fb = fb.merge(_rect(c))
		focus.append(fb.grow(-1.0))
	for d in devs:
		var r := sprite_rect(d["kind"], d["x"], d["y"], d["rot"])
		var mod := Color.WHITE
		if fade and d["id"] != selected:
			mod = Color(1, 1, 1, DIM_ALPHA)
			selection_model["dimmed"].append(d["id"])
		if d["id"] == moving:
			draw_texture_rect(building_art(d["kind"], d["rot"]), r, false, Color(1, 1, 1, 0.35))
		elif d["kind"] == "G1":
			# R3 S2 (BUILD-MOVE / A-03 occlusion): a G1 whose tower / rotor covers the selected or previewed
			# footprint fades only that upper part; its base stays as drawn. The focus building itself is
			# never faded as a whole.
			var occ := false
			if d["id"] != selected:
				var up := g1_upper_rect(d["rot"], r)
				for f in focus:
					if up.intersects(f):
						occ = true
			var up_a: float = minf(mod.a, OCCLUDE_ALPHA) if occ else mod.a
			_draw_g1(d["rot"], r, rotor_index(d, fr), mod.a, up_a)
			occlusion_model.append({"id": d["id"], "occluding": occ, "base_alpha": mod.a, "upper_alpha": up_a})
		else:
			draw_texture_rect(building_art(d["kind"], d["rot"]), r, false, mod)
	# Name tags, then the status badges above every sprite.
	var named := hover_device() if name_tags == "hover" and not build_mode else 0
	hover_tag = ""
	for d in devs:
		if name_tags != "all" and (d["id"] != named or d["id"] == selected):
			continue
		if name_tags == "all":
			var lc := _label_cell(World.placed_cells(cat, d["kind"], d["x"], d["y"], d["rot"]))
			var r := _rect(lc)
			_tag(font, Vector2(r.end.x, r.position.y) + Vector2(-4, 4), d["kind"], true)
			continue
		# R3 S3 (BUILD-HOVER): one name tip — name · status — under the hovered footprint.
		var hc: Array = World.placed_cells(cat, d["kind"], d["x"], d["y"], d["rot"])
		var hb := _rect(hc[0])
		for c in hc:
			hb = hb.merge(_rect(c))
		hover_tag = "%s · %s" % [cat.kinds[d["kind"]]["name"], hover_status]
		_under_tag(font, hb, hover_tag)
	var plate_box: StyleBoxFlat = null
	_last_groups = status_groups()
	for g in _last_groups:
		var pr := badge_plate(g)
		if pr.has_area():
			if plate_box == null:
				plate_box = _plate_box()
			draw_style_box(plate_box, pr)
		if g["mode"] == "low-life":
			var br: Rect2 = g["badge"]
			var bc := br.get_center()
			var rad := br.size.x * 0.5
			draw_circle(bc, rad + 1.5, Color(0.12, 0.08, 0.04, 0.88))
			draw_circle(bc, rad, Color("#e88b26"))
			draw_arc(bc, rad - 0.5, 0.0, TAU, 24, Color("#fff3d6"), 1.5, true)
			var excl_fs := maxi(12, roundi(rad * 1.25))
			var excl_sz := font.get_string_size("!", HORIZONTAL_ALIGNMENT_LEFT, -1, excl_fs)
			draw_string(font, Vector2(bc.x - excl_sz.x * 0.5, bc.y + font.get_ascent(excl_fs) * 0.36), "!", HORIZONTAL_ALIGNMENT_LEFT, -1, excl_fs, Color.WHITE)
		else:
			draw_texture_rect(_texture(ArtB04.badge(g["mode"], art_theme)), g["badge"], false)
			# Issue #27: high-contrast red indicator dot on repair-needed badges for clear visibility.
			if g["mode"] in ["heat-broken", "normal-expired"]:
				var br2: Rect2 = g["badge"]
				draw_arc(br2.get_center(), br2.size.x * 0.5 + 1.5, 0.0, TAU, 24, Color("#ff4d4f"), 2.0, true)
				var dot_c := Vector2(br2.end.x - 1.0, br2.position.y + 1.0)
				draw_circle(dot_c, 4.5, Color.WHITE)
				draw_circle(dot_c, 3.3, Color("#e53935"))
		if g["text"] != "":
			_tag(font, g["chip"].position, g["text"])
		# UI-IMPL-R3 R2 (C-02): no second selection mark on a merged badge; the footprint frame below is
		# the only selection mark (the badge and its count stay).
	if fr["paused"]:
		_banner(font)
	# The selection frame over the footprint and its tag just below it: drawn after the sprites,
	# names and badges (R3 S2: the frame is the top layer of the map).
	var kc := kbd_cursor()
	if not selection_model.is_empty():
		var sb: Rect2 = selection_model["box"]
		var tsz := _tag_size(font, selection_model["tag"])
		if selection_model["kind"] == "G1":
			# R9a (R9d §3): the base frame S only; keyboard focus on it shows as the cursor colour (no extra frame).
			var on_kc: bool = kc != GridBasis.NONE and kc in selection_model["cells"]
			_draw_g1_frame(selection_model["frame"], C_CURSOR if on_kc else C_PICK)
			var gp = g1_tag_pos(font, selection_model["frame"], sb.grow(1.0), selection_model["tag"])
			if gp != null:
				_tag(font, gp, selection_model["tag"])
				selection_model["tag_box"] = Rect2(gp, tsz)
			else:
				selection_model["tag_box"] = Rect2()
				selection_model["tag_fallback"] = selection_model["tag"]
		else:
			draw_rect(sb, C_PICK, false, maxf(2.0, 2.0 * ui_scale))
			var tp := Vector2(sb.get_center().x - tsz.x * 0.5, sb.end.y + 4)
			var mr := Rect2(map_rect())
			tp = tp.clamp(mr.position, mr.end - tsz)
			_tag(font, tp, selection_model["tag"])
			selection_model["tag_box"] = Rect2(tp, tsz)
	# Preview (build or move): footprint tint, translucent sprite, outline, name and direction.
	if not preview.is_empty():
		var pc := World.placed_cells(cat, preview["kind"], preview["x"], preview["y"], preview["rot"])
		var pcol := (C_OK if preview_ok else C_BAD) if build_mode else Color(0.7,0.85,1,0.7)
		var pg1: bool = preview["kind"] == "G1"
		if pg1:
			# R9a (R9d §3): G1 place / move: legal green or illegal red on the base frame S only; the full cell
			# keeps a faint fill (alpha <= 0.08), no second cell edge.
			pcol = C_OK if preview_ok else C_BAD
			for c in pc: draw_rect(_rect(c), Color(pcol, G1_CELL_FILL_ALPHA))
		elif build_mode:
			for c in pc: draw_rect(_rect(c), pcol)
		var psr := sprite_rect(preview["kind"], preview["x"], preview["y"], preview["rot"])
		if preview["kind"] == "G1":
			# R3 S2: the previewed base reads solid; tower / rotor stay a translucent preview.
			_draw_g1(preview["rot"], psr, ArtG1.ROTOR[rotor_key(preview["rot"])][3], PREVIEW_BASE_ALPHA, PREVIEW_UPPER_ALPHA)
		else:
			draw_texture_rect(building_art(preview["kind"], preview["rot"]), psr, false, Color(1, 1, 1, 0.6))
		var psf := g1_frame_rect(preview["x"], preview["y"], preview["rot"]) if pg1 else Rect2()
		if pg1:
			_draw_g1_frame(psf, Color(pcol.darkened(0.25), 1.0))
		else:
			_outline(pc, pcol.darkened(0.4), 3.0)
		_draw_marks()  # R9c: ✓ above buildings, preview and the base frame; below the tag
		var lc := _label_cell(pc)
		var r := _rect(lc)
		_arrow(r.position + Vector2(r.size.x - 12, 14), preview["rot"], 7.0, Color.WHITE)
		# R3 S3 (BUILD-PLACE / INVALID / MOVE): the footprint tag under the frame, with why it cannot go
		# there or that it is a move preview.
		var pb := _rect(pc[0])
		for c in pc:
			pb = pb.merge(_rect(c))
		var bsz: Vector2i = cat.size(preview["kind"], preview["rot"])
		preview_tag = "%s底座 · %d×%d" % [SHORT_NAME.get(preview["kind"], cat.kinds[preview["kind"]]["name"]), bsz.x, bsz.y]
		if preview.get("self_id", 0) != 0:
			preview_tag += " 移动预览" if preview_ok else " " + preview_note
		elif not preview_ok and preview_note != "":
			preview_tag += " " + preview_note
		if pg1:
			var ptp = g1_tag_pos(font, psf, pb, preview_tag)
			preview_frame = {"frame": psf, "cells": pc, "tag_box": Rect2(ptp, _tag_size(font, preview_tag)) if ptp != null else Rect2()}
			if ptp != null:
				_tag(font, ptp, preview_tag)
			else:
				preview_frame["tag_fallback"] = preview_tag
		else:
			preview_frame = {}
			_under_tag(font, pb, preview_tag)
	else:
		preview_frame = {}
		_draw_marks()
	# Notify the host only when the chosen fallback changes; CONNECT_DEFERRED avoids layout during draw.
	var next_tag: String = preview_frame.get("tag_fallback", "") if not preview.is_empty() else selection_model.get("tag_fallback", "")
	if toolbar_tag_enabled and toolbar_tag != next_tag:
		toolbar_tag = next_tag
		toolbar_tag_changed.emit()
	# Cell cursor on empty ground and while building/moving (a hovered building has its outline).
	# R9a (R9d §3): no hover white cell / keyboard frame on a G1 target that already shows its base frame S.
	var g1_target: Array = (preview_frame.get("cells", []) as Array) + ((selection_model.get("cells", []) as Array) if selection_model.get("kind", "") == "G1" else [])
	if hover != GridBasis.NONE and hv == 0 and not hover in g1_target:
		draw_rect(_rect(hover), Color(1, 1, 1, 0.9), false, 2.0)
	# Keyboard grid cursor: dark edge under an amber frame, inset so a neighbour's frame stays apart.
	if kc != GridBasis.NONE and not kc in g1_target:
		var kr := _rect(kc).grow(-3.0)
		draw_rect(kr, C_CURSOR_EDGE, false, 5.0)
		draw_rect(kr, C_CURSOR, false, 3.0)
	# Header strips (follow the map on one axis each; size follows UI scale, not map zoom). R3 S1d:
	# only when shown (coords).
	if hdr_w == 0 or hdr_h == 0:
		return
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
