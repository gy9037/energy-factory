extends "res://tests/formal/ft10_h_runner.gd"
const R3A = preload("res://src/formal/ui/r3_style.gd")
## Art integration (A1 v005 35 combinations + A2 F01 night terrain + 10 registered menus; research
## decisions/2026-10-22-art-a1-a2-user-choice.md, tasks/ART-INTEGRATION-dispatch.md). The real formal main in a
## SubViewport (its real FieldView) on pinned clocks, theme fixed by ++ --theme=, real Session / WorldStore on
## verified dirs under --scratch.
## TABLE  art_v005.gd MAP = exactly the 40 C1/S1/C3/G2/G3 x r0..r270 x day/night rows; every path exists, loads
##        at the svg 2x size of its canvas, has no ns0 prefix; each row = the same-rotation art_v004 GEOM with
##        h + 18 and the same placement / status anchors; other kinds have no row (art_v004).
## MENU   the old A 100x100 menu stays registered but unread; the v2 B table has exactly 22 kinds x day/night
##        (44 SVG, 32x32 viewBox, loaded at 2x); every build-menu button carries its theme icon, the exact
##        old text / price / tooltip, icon_max_width = roundi(32*s), FOCUS_NONE, and the host theme / scale
##        setters update all icons. The new menu is 250*s wide (text budget >= the old 210*s).
## THUMB  the region page thumbnails follow the art theme: F01/F02 take the whole day/night composite, F03-F06
##        take the -day/-night-v004 components; a theme change reloads in place (no page rebuild, no world write).
## VIEW   two worlds (rotations 0/1 and 2/3 of the five kinds on F01): in both themes the view draws the MAP
##        texture (never v004) with the MAP geometry; sprite rect top-left / width / badge centre / hit test
##        are the v004 ones (only 18 px more below); the B04 outline of an A1 combination keeps its v004
##        canvas from the sprite top-left, batch C r0/day keeps the v005 outline = sprite rect.
## NIGHT  F01/F02 draw their N2/N3 v2 night composites at night and their day composites by day (same size,
##        same rect), set_art_theme switches both ways and redraws; F03-F06 (no whole day composite) stay
##        null; --theme=night boots on the night composite; F01 no longer carries the old A2 composite.
## B04    an overheated G3 / G2 (v005) and G1 (v004) get the overheat badge (night badge art at night).
## PLATE  (ART-P2-badge + r2, research decisions/2026-10-22-art-p2-badge-enhancement.md) a world with all five main
##        badge modes: at map zoom 100 / 75 / 125 / 150 an overheat main badge is 28 px and every other one 22 px;
##        badge_plate is the badge grown by exactly 2 px (32 px, whatever the zoom) for an overheat main badge and
##        empty for every other mode; a plate stays inside its group's collision rect and the map, off every other
##        group's rect and off its own "+N" chip; group rects never intersect. An overheat badge panned to the map
##        corner keeps its whole plate inside the map; an overheat + paused G1 ("+1") puts the chip right of the
##        plate. World (seq), occupancy and the hit cell of every field cell centre are the same before and after.
## SHOTS  (--job=shots, windowed) 1280x720 @100 / @150, 1920x1080 @150, day and night, worlds A and B: every
##        test building inside the map view, no clipped status text; night terrain darker and bluer than day
##        on an empty patch; overheat badge vs its v005 warm-lit / v004 neighbourhood: luminance contrast and
##        the share of amber-like pixels (record for the follow-up decision, not a pass/fail on taste).
##        PLATE shots: the all-modes world at the same three sizes, day and night: per main badge (its real 28 / 22 px
##        rect) the 1st and 2nd px bands just outside it (r2: both = the 2 px plate edge), its own outermost px band
##        (B04 outline over the dark plate), the 3rd / 5th px bands (outside) and the icon inside; an overheat badge
##        has both edge bands above the theme floor (night 0.45, day 0.6; no-plate badges measured <= 0.30 / 0.54)
##        and 0.2 above its outermost band, and its icon still shows (the plate is under the badge); no other-mode
##        badge shows that pattern.
## Run: Godot --headless --path <worktree> --script tests/formal/ft10_art_runner.gd ++ --scratch=<abs> --out=<abs>

const ArtV004 = preload("res://src/formal/ui/art_v004.gd")
const ArtV005T = preload("res://src/formal/ui/art_v005.gd")
const ArtB04T = preload("res://src/formal/ui/art_b04.gd")
const ArtG1T = preload("res://src/formal/ui/art_g1_lower.gd")
const FieldArtT = preload("res://src/formal/ui/field_art.gd")
## R7 (AC-R3-01, D12): terrain-production-v2 supersedes the FT09 whole composites / v004 per-cell terrain on the
## map and the region thumbnails (the composites stay on disk, untouched).
const TerrainT = preload("res://src/formal/ui/terrain_v3.gd")  # R9a: v3 is the drawn table
const MenuArtT = preload("res://src/formal/ui/menu_art.gd")
const LayoutSpecA = preload("res://src/formal/ui/layout_spec.gd")
const Commands2 = preload("res://src/formal/model/commands.gd")
const Thermal2 = preload("res://src/formal/model/thermal.gd")
const KINDS5 := ["C1", "S1", "C3", "G2", "G3"]
const MENU_DIR := "res://assets/formal/art-v005/menu/"
const MENU_B_DIR := "res://assets/formal/art-v005/menu-b/"
const NIGHT_F01 := "res://assets/formal/fields/F01-v006/F01-whole-night.png"
const DAY_F01 := "res://assets/formal/fields/F01-v006/F01-whole-day.png"
const NIGHT_F02 := "res://assets/formal/fields/F02-v009/F02-whole-night.png"
const DAY_F02 := "res://assets/formal/fields/F02-v009/F02-whole-day.png"
const NIGHT_SHA := {"F01": "1a45786655cb82cad595dc564c9a7e9e5cab30aa95934698f92e73c8458e9900",
	"F02": "bfa5e27c67ad21582e3df5eba3f6d28fe0dcffdef6ee3bca49ca282985137564"}
const OLD_A2_SHA := "beb460036540bd8893e375c77447c1d7f528359fca01fdce83e23d6ca2a1cd76"
## [kind, x, y, rot index offset] on F01's initial land, rows 2..7 (x 2..9); world A uses rot 0 / 1,
## world B rot 2 / 3 (same footprint sizes). G1 rot 1 (v004, 3x1) at (7, 4) is the v004 badge reference.
const LAYOUT := [["G3", 2, 2, 0], ["G3", 5, 2, 1], ["C3", 7, 2, 0], ["C3", 2, 5, 1], ["G2", 4, 5, 0], ["G2", 6, 5, 1],
	["C1", 8, 5, 0], ["C1", 9, 5, 1], ["S1", 8, 6, 0], ["S1", 9, 6, 1]]
## Overall amber (B04 overheat night badge #edbc75) distance for "amber-like" pixels, in 0..1 RGB.
const AMBER := Color("#edbc75")
const AMBER_DIST := 0.16

var art_records := {"contrast": [], "terrain": [], "plate": []}
var fp0 := {}
var redraws := 0


func _initialize() -> void:
	_run_art()


func _run_art() -> void:
	var out := ""
	var job_ := "all"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
		if a.begins_with("--scratch="): scratch = a.substr(10)
		if a.begins_with("--screens="): screens = a.substr(10)
		if a.begins_with("--job="): job_ = a.substr(6)
	var t0 := Time.get_ticks_msec()
	cur = "ART-00"
	if not ok("absolute scratch", scratch.is_absolute_path(), scratch) or not ok("bounded job", job_ in ["all", "shots"], job_):
		_finish(out, t0)
		return
	cat = Catalog.load_dir()["catalog"]
	eco = Econ.load_dir()["eco"]
	await process_frame
	await process_frame
	if job_ == "shots":
		if ok("screens inside output", screens.is_absolute_path() and screens.begins_with(out.get_base_dir() + "/"), screens):
			DirAccess.make_dir_recursive_absolute(screens)
			var watchdog := create_timer(600.0)
			watchdog.timeout.connect(func():
				print("ART shots watchdog: 600 s elapsed without exit; quitting FAIL")
				quit(2))
			await case_art_shots()
			await case_art_menu_selected_shots()
			await case_art_thumb_shots()
			await case_plate_shots()
			var f := FileAccess.open(out.get_base_dir().path_join("shots.json"), FileAccess.WRITE)
			f.store_string(JSON.stringify({"shots": shots, "art": art_records}, "  "))
			f.close()
	else:
		case_art_table()
		case_art_menu()
		await case_art_menu_ui()
		await case_art_menu_selected()
		await case_art_view()
		await case_art_night()
		await case_art_thumb()
		await case_art_b04()
		await case_art_plate()
	await unmount_fm()
	_finish(out, t0)


# ---------------------------------------------------------------- helpers


func key5(kind: String, ri: int, theme: String) -> String:
	return "%s-r%d-%s" % [kind, ri * 90, theme]


## The art world: every node researched, coins raised, LAYOUT with rotation offset off (0 or 2), plus
## an overheated G1 r1 (v004) at (2, 8); G3 / G2 of the first rotation overheated when hot.
func art_world(off: int, hot: bool) -> Dictionary:
	var w := World.new_world(cat, A0)
	w["researched"] = cat.node_order.duplicate()
	w["coins_uC"] = str(1000000 * 1000000)
	for b in LAYOUT + [["G1", 7, 4, 1]]:
		var rot: int = 1 if b[0] == "G1" else b[3] + off
		var r: Dictionary = Commands2.build(cat, w, "F01", b[0], b[1], b[2], rot)
		ok("fixture build %s rot %d" % [b, rot], r["ok"], r.get("reasons"))
		w = r["world"]
	if hot:
		for d in w["devices"]:
			if (d["kind"] == "G1" or d["kind"] in ["G3", "G2"] and d["rot"] % 2 == 0) and d["status"] != null:
				d["heat_mH"] = Thermal2.OVERHEAT_MH + 1000
	ok("legal art world", World.validate(cat, w).is_empty(), World.validate(cat, w))
	return w


func mount_art(tag: String, w: Dictionary, theme: String, size_ := Vector2i(1280, 720), pct := 100) -> void:
	var d := seed_dir(tag, w)
	await unmount_fm()
	vp = SubViewport.new()
	vp.size = size_
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	fm = FormalMain.new()
	fm.autostart = false
	vp.add_child(fm)
	fm.session_hook = func(s):
		s.wall_clock = func(): return wall
		s.mono_clock = func(): return mono
		s.nonce_bytes = func(): return next_bytes()
	fm.boot(PackedStringArray(["--verification-dir=" + d, "--ui-scale=%d" % pct, "--theme=" + theme]))
	await process_frame
	await process_frame
	fm.view.reduced_motion = true
	fm.session.take_completions()


## Centre the view on the layout cells (x 2..9, y 2..7) at 100 %, or 75 % when the sprites do not fit;
## returns the union of the sprite rects (view px).
func frame_layout() -> Rect2:
	var v = fm.view
	v._user_view = true
	var u := Rect2()
	for attempt in 2:
		v.basis.center_on(Rect2i(2, 2, 8, 6), v.map_rect())
		v.queue_redraw()
		u = Rect2()
		for d in fm.session.world["devices"]:
			var sr: Rect2 = v.sprite_rect(d["kind"], d["x"], d["y"], d["rot"])
			u = sr if not u.has_area() else u.merge(sr)
		if Rect2(v.map_rect()).grow(0.5).encloses(u) or attempt == 1:
			break
		fm.h_zoom(Vector2(v.map_rect().get_center()), -1)
	return u


func path_of(t: Texture2D) -> String:
	return t.resource_path if t != null else ""


# ---------------------------------------------------------------- table / menu


func case_art_table() -> void:
	begin("ART-table")
	var want: Array = []
	for k in KINDS5:
		for ri in 4:
			for t in ["day", "night"]:
				want.append(key5(k, ri, t))
	want.sort()
	var got: Array = ArtV005T.MAP.keys()
	got.sort()
	eq("MAP = the 40 C1/S1/C3/G2/G3 x 4 rotations x day/night rows", got, want)
	var bad_geom: Array = []
	var bad_file: Array = []
	var ns0: Array = []
	for key in want:
		var row: Array = ArtV005T.MAP.get(key, [])
		if row.is_empty():
			continue
		var p: String = row[0]
		var kind: String = key.split("-")[0]
		var ri := int(key.split("-")[1].substr(1)) / 90
		var g: Array = ArtV004.GEOM[kind][ri]
		if row.slice(1) != [g[0], g[1] + 18, g[2], g[3], g[4], g[5]]:
			bad_geom.append([key, row.slice(1), g])
		var expect_name := ("%s-v005-proposal.svg" if key.ends_with("r0-day") else "%s-v005-a1.svg") % key
		var tex: Texture2D = load(p) if ResourceLoader.exists(p) else null
		if p != "res://assets/formal/art-v005/buildings/" + expect_name or tex == null \
				or tex.get_size() != Vector2(row[1], row[2]) * ArtV004.SVG_SCALE:
			bad_file.append([key, p, tex.get_size() if tex != null else null])
		if FileAccess.get_file_as_string(p).contains("ns0"):
			ns0.append(key)
	eq("every row = same-rotation v004 GEOM, h + 18, same placement / status anchors", bad_geom, [])
	eq("every row: expected file, loads at 2x canvas", bad_file, [])
	eq("no ns0 prefix in any v005 building SVG", ns0, [])
	var others: Array = []
	for k in ArtV004.GEOM:
		if not k in KINDS5:
			for ri in 4:
				for t in ["day", "night"]:
					if ArtV005T.MAP.has(key5(k, ri, t)):
						others.append(key5(k, ri, t))
	eq("other kinds have no v005 row (art_v004)", others, [])


func case_art_menu() -> void:
	begin("ART-menu")
	var files: Array = []
	for f in DirAccess.get_files_at(MENU_DIR):
		if f.ends_with(".svg"):
			files.append(f)
	files.sort()
	var want: Array = []
	for k in KINDS5:
		for t in ["day", "night"]:
			want.append("%s-menu-%s-v005-a1.svg" % [k, t])
	want.sort()
	eq("10 old A menu SVGs stay registered (reference only)", files, want)
	var not100: Array = []
	for f in files:
		if not FileAccess.get_file_as_string(MENU_DIR + f).contains('viewBox="0 0 100 100"'):
			not100.append(f)
	eq("old A menus are 100x100", not100, [])
	var readers: Array = []
	_scan_src("res://src", readers)
	eq("nothing under src/ reads the old A menu", readers, [])
	var b_hits: Array = []
	_scan_src_b("res://src", b_hits)
	eq("only the generated menu_art.gd names the B asset directory", b_hits, ["res://src/formal/ui/menu_art.gd"])
	var bm := FileAccess.get_file_as_string("res://src/formal/ui/build_menu.gd")
	ok("build_menu.gd preloads MenuArt and names no old A path",
		bm.contains("menu_art.gd") and not bm.contains("art-v005/menu/") and not bm.contains("-v005-a1"))
	var want_b: Array = []
	for k in cat.kind_order:
		for t in ["day", "night"]:
			want_b.append("%s-%s" % [k, t])
	want_b.sort()
	var got: Array = MenuArtT.MAP.keys()
	got.sort()
	eq("MenuArt.MAP = 22 kinds x day/night (44 entries)", got, want_b)
	var bad: Array = []
	for key in want_b:
		var p: String = MenuArtT.MAP.get(key, "")
		var kind := String(key).split("-")[0]
		var theme := String(key).split("-")[1]
		var expect := MENU_B_DIR + "%s-menu-B-32-%s.svg" % [kind, theme]
		var tex: Texture2D = load(p) if ResourceLoader.exists(p) else null
		var src := FileAccess.get_file_as_string(p)
		if p != expect or tex == null or tex.get_size() != Vector2(64, 64) \
				or not src.contains('width="32" height="32" viewBox="0 0 32 32"'):
			bad.append([key, p, tex.get_size() if tex != null else null])
	eq("every B row: expected file, 32x32 viewBox, 2x texture", bad, [])


func _scan_src(dir: String, hits: Array) -> void:
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".gd") or f.ends_with(".tscn"):
			var s := FileAccess.get_file_as_string(dir.path_join(f))
			if s.contains("art-v005/menu/") or s.contains("-menu-day") or s.contains("-menu-night"):
				hits.append(dir.path_join(f))
	for d in DirAccess.get_directories_at(dir):
		_scan_src(dir.path_join(d), hits)


func _scan_src_b(dir: String, hits: Array) -> void:
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".gd") or f.ends_with(".tscn"):
			if FileAccess.get_file_as_string(dir.path_join(f)).contains("menu-b/"):
				hits.append(dir.path_join(f))
	for d in DirAccess.get_directories_at(dir):
		_scan_src_b(dir.path_join(d), hits)


## The real build menu, R3 S1c cards (UI-IMPL-R3 S1c ledger #17; was: Button text "G1 风力发电机\n360 C ·
## 1x1 · 24 E/s", Button.icon 32*s): every kind has a card whose round icon is its theme MenuArt icon at
## 24*s, name = content name, second line = price · W×H [· N格] · state computed here from the world,
## tooltip with ID / price / cells / shape, FOCUS_NONE, texts unclipped; width = LayoutSpec.
func _expect_line(k: String, editable := true) -> String:
	var kd: Dictionary = cat.kinds[k]
	var sz: Vector2i = kd["size"][0]
	var cells: int = cat.cells(k, 0).size()
	var have: int = Dec.coins_floor_C(World.coins_uC(fm.session.world))
	var state := "可建造"
	if not kd["unlock"] in fm.session.world["researched"]: state = "需 " + kd["unlock"]
	elif not editable: state = "只读"
	elif have < kd["purchase_C"]: state = "金币不足"
	var price := str(kd["purchase_C"])
	if kd["purchase_C"] >= 1000: price = price.left(price.length() - 3) + "," + price.right(3)
	# R9g-2 (R9d4 §1.3): at 1280 x 125 / 150 a buildable card's second line is cost + footprint only.
	if fm._hz_applied > 0 and state == "可建造":
		return "%s · %d×%d%s" % [price, sz.x, sz.y, (" · %d格" % cells) if cells != sz.x * sz.y else ""]
	return "%s · %d×%d%s · %s" % [price, sz.x, sz.y, (" · %d格" % cells) if cells != sz.x * sz.y else "", state]


func _card_bad(m, k: String, theme: String, s: float) -> Array:
	var b: Button = m.button(k) if cat.kinds[k]["unlock"] in fm.session.world["researched"] else m.locked_card(k)
	var c: Dictionary = m._cards[b.name]
	var kd: Dictionary = cat.kinds[k]
	var ip: String = c["icon"].texture.resource_path if c["icon"].texture != null else ""
	var tip_head := "%s %s：" % [k, kd["name"]]
	var fits: bool = c["name"].size.x + 0.5 >= c["name"].get_combined_minimum_size().x and c["line"].size.x + 0.5 >= c["line"].get_combined_minimum_size().x \
		and b.get_global_rect().grow(0.5).encloses(c["line"].get_global_rect()) and b.get_global_rect().grow(0.5).encloses(c["name"].get_global_rect())
	if ip != MenuArtT.MAP.get("%s-%s" % [k, theme], "") or c["name"].text != kd["name"] or c["line"].text != _expect_line(k) \
			or not b.tooltip_text.begins_with(tip_head) or b.focus_mode != Control.FOCUS_NONE or b.text != "" \
			or c["icon"].custom_minimum_size.x != roundi(24 * s) or not fits:
		return [k, ip, c["name"].text, c["line"].text, _expect_line(k), b.tooltip_text, b.focus_mode, c["icon"].custom_minimum_size, fits]
	return []


func case_art_menu_ui() -> void:
	for theme in ["day", "night"]:
		var tag := "art-menu-ui-%s" % theme
		begin("ART-" + tag)
		await mount_art(tag, art_world(0, false), theme)
		# UI-LAYOUT-A: the build column is collapsed by default; open it like the 建造 rail button.
		fm.set_build_open(true)
		await still_frames(2)
		var m = fm.menu
		var s: float = fm.ui_scale
		eq(tag + ": menu width = its measured required width", m.custom_minimum_size.x, m.required_width())
		eq(tag + ": build column width = LayoutSpec", m.custom_minimum_size.x, float(LayoutSpecA.metrics(Vector2(vp.size), s)["build"]))
		var bad: Array = []
		for k in cat.kind_order:
			var r := _card_bad(m, k, theme, s)
			if not r.is_empty(): bad.append(r)
		eq(tag + ": 22 kinds: R3 card (theme icon 24*s, name, price · box · state, tooltip, FOCUS_NONE, fits)", bad, [])
		var other := "night" if theme == "day" else "day"
		fm.settings_theme = other
		fm._apply_theme()
		await still_frames(1)
		var switched: Array = []
		for k in cat.kind_order:
			var b: Button = m.button(k) if cat.kinds[k]["unlock"] in fm.session.world["researched"] else m.locked_card(k)
			var t: Texture2D = m._cards[b.name]["icon"].texture
			if t == null or t.resource_path != MenuArtT.MAP.get("%s-%s" % [k, other], ""):
				switched.append(k)
		eq(tag + ": host theme switch updates all 22 card icons", switched, [])
		fm.set_ui_scale(1.25)
		await still_frames(1)
		var scaled: Array = []
		for k in cat.kind_order:
			var b: Button = m.button(k) if cat.kinds[k]["unlock"] in fm.session.world["researched"] else m.locked_card(k)
			if m._cards[b.name]["icon"].custom_minimum_size.x != roundi(24 * fm.ui_scale):  # R9g-2: type scale
				scaled.append(k)
		eq(tag + ": set_ui_scale(1.25) scales every card icon (24*s)", scaled, [])
		eq(tag + ": menu width follows set_ui_scale (measured)", m.custom_minimum_size.x, m.required_width())
		eq(tag + ": build column width = LayoutSpec at 125%", m.custom_minimum_size.x, float(LayoutSpecA.metrics(Vector2(vp.size), 1.25)["build"]))
		await unmount_fm()
	await unmount_fm()


## 1280x720 @125/150 selected state (R3 S1c ledger #17; was: the "▶ " prefix in the measured text):
## press every kind in turn; its card is the selected (gold) one, the others are not, and it still fits.
func case_art_menu_selected() -> void:
	for pct in [125, 150]:
		for theme in ["day", "night"]:
			var tag := "art-menu-selected-%d-%s" % [pct, theme]
			begin("ART-" + tag)
			await mount_art(tag, art_world(0, false), theme, Vector2i(1280, 720), pct)
			var m = fm.menu
			var s: float = fm.ui_scale
			eq(tag + ": menu width = measured required width", m.custom_minimum_size.x, m.required_width())
			eq(tag + ": build column width = LayoutSpec", m.custom_minimum_size.x, float(LayoutSpecA.metrics(Vector2(vp.size), s)["build"]))
			fm.set_build_open(true)
			await still_frames(2)
			ok(tag + ": map view stays at least 400 px wide", fm.view.size.x + 0.5 >= 400.0, fm.view.size.x)
			var bad: Array = []
			for k in cat.kind_order:
				if not cat.kinds[k]["unlock"] in fm.session.world["researched"]:
					continue
				m.button(k).pressed.emit()
				await still_frames(1)
				var others: Array = cat.kind_order.filter(func(o): return o != k and m.card_model(o).get("selected", false))
				var sb: StyleBox = m.button(k).get_theme_stylebox("normal")
				var gold: bool = sb is StyleBoxFlat and (sb as StyleBoxFlat).border_color == R3A.C_GOLD
				var r := _card_bad(m, k, theme, s)
				if not m.card_model(k).get("selected", false) or not others.is_empty() or not gold or not r.is_empty():
					bad.append([k, m.card_model(k), others, gold, r])
			eq(tag + ": every selected kind: gold card, only one selected, card still exact and fitting", bad, [])
			await unmount_fm()
	await unmount_fm()


# ---------------------------------------------------------------- view


func case_art_view() -> void:
	for off in [0, 2]:
		for theme in ["day", "night"]:
			var tag := "art-view-%d-%s" % [off, theme]
			begin("ART-" + tag)
			await mount_art(tag, art_world(off, false), theme)
			var v = fm.view
			eq(tag + ": theme fixed", v.art_theme, theme)
			var s: float = v.art_scale()
			var drawn_v004: Array = []
			var bad: Array = []
			for d in fm.session.world["devices"]:
				var kind: String = d["kind"]
				var ri: int = d["rot"]
				var key := key5(kind, ri, theme)
				var tp := path_of(v.building_art(kind, ri))
				if kind == "G1":
					# R7a (C-03, D10): G1 now draws the versioned G1-lower-v1 static art (not v005).
					ok(tag + ": G1 draws G1-lower-v1", tp == ArtG1T.BUILDING["r%d-%s" % [ri * 90, theme]] and not ArtV005T.MAP.has(key), tp)
					continue
				var row: Array = ArtV005T.MAP.get(key, [])
				if row.is_empty() or tp != row[0]:
					drawn_v004.append([key, tp])
					continue
				var g: Array = ArtV004.GEOM[kind][ri]
				var sr: Rect2 = v.sprite_rect(kind, d["x"], d["y"], ri)
				var top := Vector2(v.basis.cell_pos(d["x"], d["y"])) - Vector2(g[2], g[3]) * s
				var bc_v004 := top + (Vector2(g[4], g[5]) + Vector2.ONE * ArtB04T.BADGE_UNITS * 0.5) * s
				var orr: Rect2 = v._outline_rect(kind, d["x"], d["y"], ri)
				var batch_c := key.ends_with("r0-day")
				var out_size := sr.size if batch_c else Vector2(g[0], g[1]) * s
				var olp: String = v.overlay_path(kind, ri, 0)
				var checks := [v.building_geom(kind, ri) == row.slice(1), sr.position.is_equal_approx(top),
					is_equal_approx(sr.size.x, g[0] * s), is_equal_approx(sr.size.y, (g[1] + 18) * s),
					v.badge_center(kind, d["x"], d["y"], ri).is_equal_approx(bc_v004),
					orr.position.is_equal_approx(sr.position), orr.size.is_equal_approx(out_size),
					olp.ends_with("-v005-proposal.svg") == batch_c]
				var hit := true
				for y in v.basis.h:
					for x in v.basis.w:
						var mine: bool = v.occ_at(Vector2i(x, y)) == d["id"]
						var inside_fp := _in_fp(kind, ri, d["x"], d["y"], x, y)
						if mine != inside_fp:
							hit = false
				checks.append(hit)
				if checks.has(false):
					bad.append([key, checks])
			eq(tag + ": every v005 kind/rotation draws its MAP texture (none falls back to v004)", drawn_v004, [])
			eq(tag + ": geometry / sprite top-left / width / h+18 / badge centre / outline rect / outline family / hit = footprint", bad, [])
	await unmount_fm()


## The FT-01 footprint of kind at rotation ri (Shapes.rot90 rule) placed at (x0, y0) holds (x, y).
func _in_fp(kind: String, ri: int, x0: int, y0: int, x: int, y: int) -> bool:
	for c in _rot_cells(kind, ri):
		if c[0] + x0 == x and c[1] + y0 == y:
			return true
	return false


func _rot_cells(kind: String, ri: int) -> Array:
	if fp0.is_empty():
		var bj = JSON.parse_string(FileAccess.get_file_as_string(Catalog.DEFAULT_DIR.path_join("buildings.json")))
		for b in bj["buildings"]:
			fp0[b["id"]] = b["footprint_r0"]
	var f: Array = []
	for c in fp0[kind]:
		f.append([int(c[0]), int(c[1])])
	for i in ri:
		var h := 0
		for c in f:
			h = maxi(h, c[1] + 1)
		var n: Array = []
		for c in f:
			n.append([h - 1 - c[1], c[0]])
		f = n
	var mx := 1 << 30
	var my := 1 << 30
	for c in f:
		mx = mini(mx, c[0])
		my = mini(my, c[1])
	var out: Array = []
	for c in f:
		out.append([c[0] - mx, c[1] - my])
	return out


# ---------------------------------------------------------------- night terrain


func case_art_night() -> void:
	begin("ART-night")
	eq("WHOLE_NIGHT = F01/F02 v2", FieldArtT.WHOLE_NIGHT, {"F01": NIGHT_F01, "F02": NIGHT_F02})
	eq("WHOLE day composites unchanged", [FieldArtT.WHOLE["F01"], FieldArtT.WHOLE["F02"]], [DAY_F01, DAY_F02])
	eq("F01/F02 v2 night SHA", [FileAccess.get_sha256(NIGHT_F01), FileAccess.get_sha256(NIGHT_F02)],
		[NIGHT_SHA["F01"], NIGHT_SHA["F02"]])
	ok("F01 no longer carries the superseded A2 composite", FileAccess.get_sha256(NIGHT_F01) != OLD_A2_SHA)
	var dt: Texture2D = load(DAY_F01)
	var nt: Texture2D = load(NIGHT_F01)
	var dt2: Texture2D = load(DAY_F02)
	var nt2: Texture2D = load(NIGHT_F02)
	eq("F01 night composite = day composite size (1600x900)", [nt.get_size(), dt.get_size()], [Vector2(1600, 900), Vector2(1600, 900)])
	eq("F02 night composite = day composite size (2000x1200)", [nt2.get_size(), dt2.get_size()], [Vector2(2000, 1200), Vector2(2000, 1200)])
	await mount_art("art-night", art_world(0, false), "night")
	var v = fm.view
	eq("--theme=night boots on the F01 terrain (v3) night base (no whole composite)", [path_of(v._terr.get("ground")), v._whole], [TerrainT.FIELDS["F01"]["night"]["ground"], null])
	eq("F02 has no whole composite either (terrain layers)", v._whole_for("F02"), null)
	var rect_n: Rect2 = v.terrain_rect()
	v.draw.connect(func(): redraws += 1)
	await still_frames(2)
	var d0 := redraws
	v.set_art_theme("day")
	eq("set_art_theme(day): the F01 terrain (v3) day layers", [path_of(v._terr.get("ground")), path_of(v._terr.get("F01-E1")), path_of(v._terr.get("F01-E2"))],
		[TerrainT.FIELDS["F01"]["day"]["ground"], TerrainT.FIELDS["F01"]["day"]["F01-E1"], TerrainT.FIELDS["F01"]["day"]["F01-E2"]])
	await still_frames(1)
	ok("theme switch redraws the view", redraws > d0, [d0, redraws])
	var rect_d: Rect2 = v.terrain_rect()
	eq("same terrain canvas rect in both themes (cell (0,0) at the canvas origin)", rect_d, rect_n)
	v.set_art_theme("night")
	eq("set_art_theme(night): the F01 night layers again", path_of(v._terr.get("ground")), TerrainT.FIELDS["F01"]["night"]["ground"])
	var nulls: Array = []
	for f in cat.fields:
		if not FieldArtT.WHOLE.has(f) and v._whole_for(f) != null:
			nulls.append(f)
	eq("F03-F06 (no whole day composite) stay null at night", nulls, [])
	eq("F03 has no whole night fallback", [FieldArtT.WHOLE.has("F03"), FieldArtT.WHOLE_NIGHT.has("F03")], [false, false])
	v.set_art_theme("day")
	eq("F02 by day: no whole composite (terrain v2)", v._whole_for("F02"), null)
	eq("host theme still fixed (the view follows the host)", fm.theme_fixed, "night")
	await unmount_fm()


## Region page thumbnails follow the theme in place: whole composites for F01/F02, v004 components for F03-F06.
func case_art_thumb() -> void:
	begin("ART-thumb")
	await mount_art("art-thumb", art_world(0, false), "day")
	fm._open_information("region")
	await still_frames(1)
	var th: Dictionary = fm.information.region_thumbs
	eq("six region thumbnails", th.size(), 6)
	var bad: Array = []
	for f in th:
		if path_of(th[f].whole) != TerrainT.FIELDS[f]["day"]["thumb"]:
			bad.append([f, path_of(th[f].whole)])
	eq("day: all six thumbnails use the terrain (v3) day thumbnail", bad, [])
	var node0 = th["F03"]
	var page0: String = fm.information.page
	var world0 := JSON.stringify(fm.session.world)
	var seq0 = fm.session.world["seq"]
	fm.settings_theme = "night"
	fm._apply_theme()
	await still_frames(1)
	var bad_n: Array = []
	for f in th:
		if path_of(th[f].whole) != TerrainT.FIELDS[f]["night"]["thumb"]:
			bad_n.append([f, path_of(th[f].whole)])
	eq("night: all six thumbnails switch to the terrain (v3) night thumbnail", bad_n, [])
	ok("theme change reloads the same thumbnail nodes (no page rebuild)",
		th["F03"] == node0 and fm.information.page == page0 and fm.information._built)
	eq("thumbnail theme change writes nothing", [JSON.stringify(fm.session.world), fm.session.world["seq"]], [world0, seq0])
	fm.information.close()
	await still_frames(1)
	fm.view.set_art_theme("day")
	await still_frames(1)
	fm._open_information("region")
	await still_frames(1)
	eq("open syncs the thumbnails from host.view.art_theme", path_of(th["F01"].whole), TerrainT.FIELDS["F01"]["day"]["thumb"])
	await unmount_fm()


# ---------------------------------------------------------------- B04


func case_art_b04() -> void:
	for theme in ["day", "night"]:
		begin("ART-b04-" + theme)
		await mount_art("art-b04-" + theme, art_world(0, true), theme)
		var v = fm.view
		frame_layout()
		var hot: Array = []
		for d in fm.session.world["devices"]:
			if d["heat_mH"] != null and d["heat_mH"] > Thermal2.OVERHEAT_MH:
				hot.append(d["id"])
		ok(theme + ": overheated fixture devices (G3 / G2 / G1)", hot.size() >= 3, hot)
		var badged := {}
		for g in v.status_groups():
			for id in g["ids"]:
				badged[id] = g["mode"]
		var miss: Array = []
		for id in hot:
			if badged.get(id, "") != "overheat":
				var d := World.device(fm.session.world, id)
				miss.append([id, d["kind"], v.badge_center(d["kind"], d["x"], d["y"], d["rot"]), v.map_rect(), v.size])
		eq(theme + ": every overheated device has the overheat badge (v005 and v004 neighbours)", miss, [])
		ok(theme + ": overheat badge art of this theme exists", ResourceLoader.exists(ArtB04T.badge("overheat", theme)))
	await unmount_fm()


## The art world (world A, hot) plus one non-hot device with a status in each other main badge mode.
const OTHER_MODES := ["heat-broken", "normal-expired", "repairing", "paused"]


func plate_world() -> Dictionary:
	var w := art_world(0, true)
	# Only generators carry a status: two more G1 r1 (3x1) on the first free layout cells.
	var extra := 0
	for y in range(2, 8):
		for x in range(2, 8):
			if extra < 2:
				var r: Dictionary = Commands2.build(cat, w, "F01", "G1", x, y, 1)
				if r["ok"]:
					w = r["world"]
					extra += 1
	ok("plate world: two extra G1 inside the layout", extra == 2, extra)
	var i := 0
	for d in w["devices"]:
		if i >= OTHER_MODES.size():
			break
		if d["status"] == null or d["heat_mH"] > Thermal2.OVERHEAT_MH:
			continue
		match OTHER_MODES[i]:
			"heat-broken": d["status"] = "heat_broken"
			"normal-expired": d["status"] = "normal_expired"
			"repairing": d["repair"] = {"kind": "normal", "end_t": 1000000000, "paid_C": 45}
			"paused": d["gen_on"] = false
		i += 1
	ok("plate world: one device for each other mode", i == OTHER_MODES.size(), i)
	ok("legal plate world", World.validate(cat, w).is_empty(), World.validate(cat, w))
	return w


## Device id hit at the centre of every field cell (0 = none) at the current view.
func hit_map(v) -> Array:
	var out: Array = []
	for y in v.basis.h:
		for x in v.basis.w:
			out.append(v.occ_at(v.hit_cell(Vector2(v.basis.cell_rect(x, y).get_center()))))
	return out


func case_art_plate() -> void:
	for theme in ["day", "night"]:
		begin("ART-plate-" + theme)
		await mount_art("art-plate-" + theme, plate_world(), theme)
		var v = fm.view
		frame_layout()
		await still_frames(2)
		var w0 := JSON.stringify(fm.session.world)
		var seq0 = fm.session.world["seq"]
		var occ0: PackedInt64Array = v.occ.duplicate()
		var hits0 := hit_map(v)
		var zi0: int = v.basis.zi
		var o0: Vector2i = v.basis.origin
		ok(theme + ": badge stays 22 px (art_b04.gd)", ArtB04T.BADGE_PX == 22, ArtB04T.BADGE_PX)
		eq(theme + ": map badge px overheat 28, other modes 22", ArtB04T.PRIORITY.map(func(m): return v.badge_px(m)), [22.0, 28.0, 22.0, 22.0, 22.0])
		for zi in [1, 0, 2, 3]:
			var pct: int = v.basis.ZOOMS[zi]
			fm.h_zoom(Vector2(v.map_rect().get_center()), zi - v.basis.zi)
			v.queue_redraw()
			await still_frames(1)
			eq(theme + ": map zoom %d %%" % pct, v.basis.zoom_pct(), pct)
			var groups: Array = v.status_groups()
			var seen := {}
			eq(theme + " @%d: overheat 28 px / plate 32 px, other modes 22 px / no plate, plates inside, no overlap" % pct, plate_bad(v, groups, seen), [])
			if pct == 100:
				var got := seen.keys()
				got.sort()
				var want_modes: Array = ArtB04T.PRIORITY.duplicate()
				want_modes.sort()
				eq(theme + ": all five main badge modes on the map", got, want_modes)
		fm.h_zoom(Vector2(v.map_rect().get_center()), zi0 - v.basis.zi)
		# Each overheated device's badge anchor panned just inside each map corner: the badge centre is kept
		# 16 px (half 28 + 2 plate px) inside, so the whole plate stays in the map.
		var mr := Rect2(v.map_rect())
		var corners := [mr.position + Vector2(3, 3), Vector2(mr.end.x - 3, mr.position.y + 3), mr.end - Vector2(3, 3),
			Vector2(mr.position.x + 3, mr.end.y - 3)]
		var edge_bad: Array = []
		var edge_n := 0
		for d in fm.session.world["devices"]:
			if not "overheat" in v.status_modes(d):
				continue
			for k in corners:
				var c: Vector2 = v.badge_center(d["kind"], d["x"], d["y"], d["rot"])
				v.basis.origin += Vector2i((k - c).round())
				v.queue_redraw()
				for g in v.status_groups():
					if d["id"] in g["ids"] and g["mode"] == "overheat":
						edge_n += 1
						if not mr.encloses(v.badge_plate(g)) or g["badge"].size != Vector2(28, 28):
							edge_bad.append([d["id"], str(k), str(g["badge"]), str(v.badge_plate(g)), str(mr)])
				edge_bad.append_array(plate_bad(v, v.status_groups(), {}))
		ok(theme + ": overheat badges panned to the map corners", edge_n >= 12, edge_n)
		eq(theme + ": at the map corners every overheat plate stays inside the map (and no overlap)", edge_bad, [])
		v.basis.origin = o0
		v.queue_redraw()
		await still_frames(2)
		eq(theme + ": world (seq) unchanged by the plate redraws", [JSON.stringify(fm.session.world), fm.session.world["seq"]], [w0, seq0])
		eq(theme + ": occupancy unchanged", v.occ, occ0)
		eq(theme + ": hit cell of every field cell centre unchanged", hit_map(v), hits0)
	# An overheat + paused G1 ("+1" chip): the chip starts right of the 32 px plate.
	var w := plate_world()
	var hot_id := 0
	for d in w["devices"]:
		if d["kind"] == "G1" and d["heat_mH"] > Thermal2.OVERHEAT_MH:
			d["gen_on"] = false
			hot_id = d["id"]
			break
	ok("plate chip world: an overheated G1 paused", hot_id > 0 and World.validate(cat, w).is_empty(), hot_id)
	begin("ART-plate-chip")
	await mount_art("art-plate-chip", w, "night")
	frame_layout()
	await still_frames(2)
	var chip_n := 0
	var chip_bad: Array = []
	for g in fm.view.status_groups():
		if g["mode"] == "overheat" and g["text"] != "":
			chip_n += 1
			var p: Rect2 = fm.view.badge_plate(g)
			if g["chip"].position.x < p.end.x + 1 or g["chip"].intersects(p) or not g["rect"].encloses(g["chip"]):
				chip_bad.append([g["ids"], g["text"], str(p), str(g["chip"])])
	ok("plate chip: an overheat group with a +N / N座 chip", chip_n >= 1, chip_n)
	eq("plate chip: the chip starts 1 px right of the plate, off it, inside the group rect", chip_bad, [])
	eq("plate chip: groups still pass the plate / overlap checks", plate_bad(fm.view, fm.view.status_groups(), {}), [])
	await unmount_fm()


## Plate / size / overlap problems of these groups (empty = fine); marks each main mode in seen.
func plate_bad(v, groups: Array, seen: Dictionary) -> Array:
	var bad: Array = []
	var mr := Rect2(v.map_rect())
	for g in groups:
		seen[g["mode"]] = true
		var p: Rect2 = v.badge_plate(g)
		var b: Rect2 = g["badge"]
		var hot: bool = g["mode"] == "overheat"
		var want := Rect2(b.position - Vector2(2, 2), b.size + Vector2(4, 4)) if hot else Rect2()
		if b.size != Vector2.ONE * (28 if hot else 22) or p != want or not mr.encloses(b):
			bad.append([g["mode"], g["ids"], str(b), str(p)])
		if hot and (p.size != Vector2(32, 32) or not mr.encloses(p)):
			bad.append(["plate not 32 px inside the map", g["ids"], str(p), str(mr)])
		if p.has_area():
			if not g["rect"].encloses(p):
				bad.append(["plate outside group rect", g["ids"], str(p), str(g["rect"])])
			if g["chip"].has_area() and g["chip"].intersects(p):
				bad.append(["plate under its chip", g["ids"]])
		for h in groups:
			if h == g:
				continue
			if p.has_area() and (p.intersects(h["rect"]) or p.intersects(h["badge"])):
				bad.append(["plate over another group", g["ids"], h["ids"]])
			if g["rect"].intersects(h["rect"]) and g["ids"][0] < h["ids"][0]:
				bad.append(["group rects overlap", g["ids"], h["ids"]])
	return bad


# ---------------------------------------------------------------- shots (windowed)


func lum(c: Color) -> float:
	var f := func(x: float) -> float: return x / 12.92 if x <= 0.04045 else pow((x + 0.055) / 1.055, 2.4)
	return 0.2126 * f.call(c.r) + 0.7152 * f.call(c.g) + 0.0722 * f.call(c.b)


func mean_rect(img: Image, r: Rect2i, exclude := Rect2i()) -> Dictionary:
	var acc := Color(0, 0, 0)
	var n := 0
	var amber := 0
	var lsum := 0.0
	var rr := r.intersection(Rect2i(Vector2i.ZERO, img.get_size()))
	for y in range(rr.position.y, rr.end.y):
		for x in range(rr.position.x, rr.end.x):
			if exclude.has_area() and exclude.has_point(Vector2i(x, y)):
				continue
			var c := img.get_pixel(x, y)
			acc += c
			lsum += lum(c)
			n += 1
			if Vector3(c.r - AMBER.r, c.g - AMBER.g, c.b - AMBER.b).length() < AMBER_DIST:
				amber += 1
	if n == 0:
		return {"n": 0}
	return {"n": n, "mean": (acc / n).to_html(false), "lum": lsum / n, "amber_share": float(amber) / n}


## One contrast record per status group on this image (overview overview or dedicated hot shot).
func _add_contrast(tag: String, theme: String, img: Image, v) -> void:
	for g in v.status_groups():
		var id: int = g["ids"][0]
		var d := World.device(fm.session.world, id)
		var b := Rect2i(Vector2i(v.get_global_rect().position + g["badge"].position), Vector2i(g["badge"].size))
		var ring := b.grow(14)
		var sr2: Rect2 = v.sprite_rect(d["kind"], d["x"], d["y"], d["rot"])
		var sprite := Rect2i(Vector2i(v.get_global_rect().position + sr2.position), Vector2i(sr2.size))
		var inner := b.grow(-4)
		var cb := mean_rect(img, inner)
		var cr := mean_rect(img, ring, b)
		var cs := mean_rect(img, sprite, b.grow(2))
		var l1: float = maxf(cb.get("lum", 0.0), cr.get("lum", 0.0))
		var l2: float = minf(cb.get("lum", 0.0), cr.get("lum", 0.0))
		art_records["contrast"].append({"shot": tag, "theme": theme, "device": id, "kind": d["kind"], "rot": d["rot"],
			"art": "v005" if ArtV005T.MAP.has(key5(d["kind"], d["rot"], theme)) else "v004", "mode": g["mode"], "badge_px": str(b),
			"badge_inner": cb, "ring_14px": cr, "sprite_without_badge": cs,
			"contrast_ratio_badge_vs_ring": (l1 + 0.05) / (l2 + 0.05)})


func case_art_shots() -> void:
	for cfg in [[Vector2i(1280, 720), 100], [Vector2i(1280, 720), 150], [Vector2i(1920, 1080), 150]]:
		var terrain := {}
		for off in [0, 2]:
			for theme in ["day", "night"]:
				var tag := "art-%dx%d-%d-w%s-%s" % [cfg[0].x, cfg[0].y, cfg[1], "A" if off == 0 else "B", theme]
				print("ART shot ", tag, " start")
				begin("ART-shot-" + tag)
				await mount_art(tag, art_world(off, off == 0), theme, cfg[0], cfg[1])
				var v = fm.view
				var union := frame_layout()
				await still_frames(3)
				eq(tag + ": theme", v.art_theme, theme)
				eq(tag + ": terrain composite of the theme", path_of(v._whole), NIGHT_F01 if theme == "night" else DAY_F01)
				var vr := Rect2(v.get_global_rect().position, v.size)
				var mr := Rect2(v.map_rect())
				var outside: Array = []
				var lay: Array = []
				for d in fm.session.world["devices"]:
					var sr: Rect2 = v.sprite_rect(d["kind"], d["x"], d["y"], d["rot"])
					lay.append([d["kind"], d["rot"], str(sr)])
					if not mr.grow(0.5).encloses(sr):
						outside.append([d["kind"], d["rot"], str(sr), str(mr)])
				var fits: bool = mr.grow(0.5).encloses(union)
				if fits:
					eq(tag + ": every test building fully inside the map view (not clipped)", outside, [])
				else:
					# The map view (e.g. 1280x720 @150 % UI) is smaller than the layout even at 75 %: the overview shot
					# shows part of it; below, each building is centred on its own and must then be fully in view.
					ok(tag + ": layout larger than the map view only at the minimum map zoom", v.basis.zoom_pct() == 75, v.basis.zoom_pct())
				var cut: Array = []
				for d in fm.session.world["devices"]:
					var sz: Vector2i = cat.kinds[d["kind"]]["size"][d["rot"]]
					v.basis.center_on(Rect2i(d["x"], d["y"], sz.x, sz.y), v.map_rect())
					var sr3: Rect2 = v.sprite_rect(d["kind"], d["x"], d["y"], d["rot"])
					if not mr.grow(0.5).encloses(sr3):
						cut.append([d["kind"], d["rot"], str(sr3)])
				eq(tag + ": each test building centred on its own is fully in the map view", cut, [])
				if off == 0 and not fits:
					# 1280x720 @150 %: the map view is narrower than the 8-cell layout even at 75 %. Frame the
					# hot cluster (G3 2,2 / G2 4,5 / G1 7,4 with their footprints) so all three overheat badges
					# are in the overview shot; the full-layout cut check above already ran per building.
					v.basis.center_on(Rect2i(2, 2, 6, 6), v.map_rect())
					v.queue_redraw()
					await still_frames(1)
					var hot_missing: Array = []
					var seen_hot := {}
					for g in v.status_groups():
						for id in g["ids"]:
							seen_hot[id] = true
					for d in fm.session.world["devices"]:
						if d["heat_mH"] != null and d["heat_mH"] > Thermal2.OVERHEAT_MH and not seen_hot.has(d["id"]):
							hot_missing.append(d["id"])
					# If the hot cluster is still wider than the 472 px map at this menu width, take one
					# dedicated synced shot per missing hot device; the contrast assertion then covers all
					# three without relying on a single overview.
					for id in hot_missing:
						var hd := World.device(fm.session.world, id)
						var hsz: Vector2i = cat.kinds[hd["kind"]]["size"][hd["rot"]]
						v.basis.center_on(Rect2i(hd["x"], hd["y"], hsz.x, hsz.y), v.map_rect())
						v.queue_redraw()
						await still_frames(2)
						var htag := "%s-hot-%s-%d" % [tag, hd["kind"], id]
						await shot(htag)
						_add_contrast(htag, theme, vp.get_texture().get_image(), v)
					v.basis.center_on(Rect2i(2, 2, 6, 6), v.map_rect())
					v.queue_redraw()
					await still_frames(1)
				else:
					union = frame_layout()
				await still_frames(2)
				var clipped: Array = []
				var labels: Array = []
				_labels(fm, labels)
				for l in labels:
					if l.is_visible_in_tree() and Rect2(Vector2.ZERO, Vector2(vp.size)).intersects(l.get_global_rect()) and not unclipped(l):
						clipped.append(str(l.get_path()))
				eq(tag + ": no clipped visible label", clipped, [])
				var rec: Dictionary = await shot(tag)
				rec["theme"] = theme
				rec["rotor_px"] = rotor_px(v)
				rec["world"] = "A (rot 0/1, overheated G3/G2/G1)" if off == 0 else "B (rot 2/3)"
				rec["map_zoom"] = v.basis.zoom_pct()
				rec["layout_union"] = str(union)
				rec["layout_fits_view"] = fits
				rec["map_rect"] = str(mr)
				lay = []
				for d in fm.session.world["devices"]:
					lay.append([d["kind"], d["rot"], str(v.sprite_rect(d["kind"], d["x"], d["y"], d["rot"]))])
				rec["sprites"] = lay
				var img: Image = vp.get_texture().get_image()
				# Empty terrain patch: the middle band of the first free layout cell whose band no sprite covers.
				var pr := Rect2i()
				for cy in range(2, 8):
					for cx in range(2, 10):
						if pr.has_area() or v.occ_at(Vector2i(cx, cy)) != 0:
							continue
						var cr0 := Rect2(v.basis.cell_rect(cx, cy))
						var band := Rect2(cr0.position + cr0.size * Vector2(0.15, 0.42), cr0.size * Vector2(0.7, 0.16))
						var free := mr.encloses(band)
						for d in fm.session.world["devices"]:
							free = free and not v.sprite_rect(d["kind"], d["x"], d["y"], d["rot"]).intersects(band)
						if free:
							pr = Rect2i(Vector2i(v.get_global_rect().position + band.position), Vector2i(band.size))
							rec["terrain_patch_cell"] = [cx, cy]
				if ok(tag + ": an empty terrain patch in view", pr.has_area()) and off == 0:
					terrain[theme] = mean_rect(img, pr)
				if off == 0:
					_add_contrast(tag, theme, img, v)
					var covered := {}
					for row in art_records["contrast"]:
						if row["shot"] == tag or String(row["shot"]).begins_with(tag + "-hot-"):
							covered[row["device"]] = true
					var uncovered: Array = []
					for d in fm.session.world["devices"]:
						if d["heat_mH"] != null and d["heat_mH"] > Thermal2.OVERHEAT_MH and not covered.has(d["id"]):
							uncovered.append(d["id"])
					eq(tag + ": every overheated device has a synced overview or dedicated contrast record", uncovered, [])
				await unmount_fm()
		if terrain.has("day") and terrain.has("night"):
			var td: Dictionary = terrain["day"]
			var tn: Dictionary = terrain["night"]
			var cd := Color(td["mean"])
			var cn := Color(tn["mean"])
			art_records["terrain"].append({"cfg": [cfg[0].x, cfg[0].y, cfg[1]], "day": td, "night": tn})
			ok("%dx%d@%d: night terrain patch darker than day" % [cfg[0].x, cfg[0].y, cfg[1]], tn["lum"] < td["lum"] * 0.6, [td, tn])
			ok("%dx%d@%d: night terrain patch bluer than day (b - r)" % [cfg[0].x, cfg[0].y, cfg[1]], (cn.b - cn.r) > (cd.b - cd.r) + 0.05, [td, tn])
	var n_hot: int = art_records["contrast"].size()
	ok("contrast records for the overheated v005 and v004 devices (3 sizes x 2 themes x >= 3)", n_hot >= 18, n_hot)
	await unmount_fm()


## Mean luminance of the middle 8 px of each side of the 1 px square band at distance off (px) outside b.
func band_lum(img: Image, b: Rect2i, off: int) -> float:
	var r := b.grow(off)
	var pts: Array = []
	var c := r.get_center()
	for k in range(-4, 4):
		pts.append_array([Vector2i(c.x + k, r.position.y), Vector2i(c.x + k, r.end.y - 1),
			Vector2i(r.position.x, c.y + k), Vector2i(r.end.x - 1, c.y + k)])
	var s := 0.0
	var n := 0
	for p in pts:
		if Rect2i(Vector2i.ZERO, img.get_size()).has_point(p):
			s += lum(img.get_pixel(p.x, p.y))
			n += 1
	return s / n if n > 0 else -1.0


## Mean sRGB colour (hex) of the bands at offsets a..b outside r (record only: cold white vs warm light).
func band_rgb(img: Image, r: Rect2i, a: int, b: int) -> String:
	var acc := Color(0, 0, 0)
	var n := 0
	for off in range(a, b + 1):
		var q := r.grow(off)
		for x in range(q.position.x, q.end.x):
			for y in [q.position.y, q.end.y - 1]:
				if Rect2i(Vector2i.ZERO, img.get_size()).has_point(Vector2i(x, y)):
					acc += img.get_pixel(x, y)
					n += 1
	return (acc / maxi(n, 1)).to_html(false)


## Screen rects (image px, grown 1) of the G1 rotor frames: their frame depends on how many frames ran before
## reduced_motion froze them, so a before / after pixel diff reports them apart from the badge plates.
func rotor_px(v) -> Array:
	var out: Array = []
	var gp: Vector2 = v.get_global_rect().position
	for d in fm.session.world["devices"]:
		if d["kind"] == "G1":
			var r: Rect2 = v.rotor_rect(d["rot"], v.sprite_rect(d["kind"], d["x"], d["y"], d["rot"]))
			out.append(str(Rect2i(Vector2i((gp + r.position).floor()), Vector2i(r.size.ceil()) + Vector2i.ONE).grow(1)))
	return out


## Brightest pixel luminance inside the badge (inset 3 px): the icon stroke (night) / light body (day) when the
## badge is drawn over its plate; a plate drawn over the badge would dim it.
func icon_max_lum(img: Image, b: Rect2i) -> float:
	var rr := b.grow(-3)
	var m := 0.0
	for y in range(rr.position.y, rr.end.y):
		for x in range(rr.position.x, rr.end.x):
			m = maxf(m, lum(img.get_pixel(x, y)))
	return m


## Icon visibility floor per theme (night amber stroke #edbc75 ~0.53; day cream body #fff3dd ~0.9).
const ICON_MAX_MIN := {"night": 0.35, "day": 0.7}
## Plate edge band floor per theme (r2 dev run: plated 28 px >= 0.55 / 0.64, no-plate 22 px <= 0.30 / 0.54).
const EDGE_MIN := {"night": 0.45, "day": 0.6}


## 1280x150 / 1920x150 selected-menu screenshots (all 22 kinds unlocked; U3 selected).
func case_art_menu_selected_shots() -> void:
	for cfg in [[Vector2i(1280, 720), 150], [Vector2i(1920, 1080), 150]]:
		for theme in ["day", "night"]:
			var tag := "menu-selected-%dx%d-%d-%s" % [cfg[0].x, cfg[0].y, cfg[1], theme]
			begin("ART-" + tag)
			await mount_art(tag, art_world(0, false), theme, cfg[0], cfg[1])
			fm.menu.button("U3").pressed.emit()
			await still_frames(2)
			ok(tag + ": U3 selected (R3 gold card; was the ▶ prefix)", fm.menu.card_model("U3").get("selected", false), fm.menu.card_model("U3"))
			var sc = fm.menu._scroll
			if sc is ScrollContainer:
				var ub: Button = fm.menu.button("U3")
				sc.scroll_horizontal = 0
				sc.scroll_vertical = maxi(0, int(ub.position.y) - 4)
				await still_frames(2)
			var rec: Dictionary = await shot(tag)
			rec["menu_width"] = fm.menu.custom_minimum_size.x
			rec["selected"] = "U3"
			await unmount_fm()
	await unmount_fm()


## Real information region page at 1280/1920 @150: one mount per size, day then night on the SAME
## thumbnail nodes. Wait for the 0.2 s information refresh (state/details/disabled), then capture the
## top and scrolled-bottom view. All six cards are covered; F01/F02 show the whole composites, F03-F06
## the v004 themed fallback. Field enable rules and F02 locking are untouched.
func case_art_thumb_shots() -> void:
	for cfg in [[Vector2i(1280, 720), 150], [Vector2i(1920, 1080), 150]]:
		var base := "thumb-region-%dx%d-%d" % [cfg[0].x, cfg[0].y, cfg[1]]
		begin("ART-" + base)
		await mount_art(base + "-day", art_world(0, false), "day", cfg[0], cfg[1])
		fm._open_information("region")
		await _wait_info_stable(base)
		ok(base + ": region page open on F01", fm.information.visible and fm.information.page == "region")
		eq(base + ": six region thumbnails", fm.information.region_thumbs.size(), 6)
		var th: Dictionary = fm.information.region_thumbs
		var nodes := {}
		for f in th:
			nodes[f] = th[f].get_instance_id()
		var day_paths := _thumb_paths(th)
		eq(base + ": day F01/F02 whole composites", [day_paths["F01"]["whole"], day_paths["F02"]["whole"]], [DAY_F01, DAY_F02])
		ok(base + ": day has no retry/halted state", not fm.information.retry_save.visible 			and not fm.information.state_label.text.contains("halted"), fm.information.state_label.text)
		ok(base + ": day F01 enabled and F02 fee/expansion state filled",
			fm.information.region_cards["F01"]["details"].text.contains("已启用") 			and fm.information.region_cards["F02"]["details"].text.contains("启用费"), fm.information.region_cards["F02"]["details"].text)
		# UI-IMPL-R3 S4: expansions are reached from the region detail (REG-DETAIL / REG-LOCKED).
		fm.information.show_region("F02")
		ok(base + ": F02 启用条件 has no expansion entry and enable stays unavailable (enable rule untouched)",
			not fm.information.rd_expand.visible and fm.information.rd_enable.disabled, fm.information.rd_reasons.text)
		fm.information.show_region("F01")
		ok(base + ": F01 detail expansion entry enabled", fm.information.rd_expand.visible and not fm.information.rd_expand.disabled, fm.information.rd_rows["b"].text)
		fm.information._tab("region")
		fm.information._refresh()
		var world0 := JSON.stringify(fm.session.world)
		var seq0 = fm.session.world["seq"]
		var rec_top: Dictionary = await shot(base + "-day-top")
		rec_top["theme"] = "day"; rec_top["scale"] = roundi(fm.ui_scale * 100)
		rec_top["save"] = str(fm.session.root); rec_top["nodes"] = nodes; rec_top["thumbs"] = day_paths
		rec_top["retry_visible"] = fm.information.retry_save.visible
		rec_top["scroll_top"] = fm.information.scroll.scroll_vertical
		var mid := int(fm.information.scroll.get_v_scroll_bar().max_value * 0.5)
		fm.information.scroll.scroll_vertical = mid
		await still_frames(2)
		var rec_mid: Dictionary = await shot(base + "-day-mid")
		rec_mid["theme"] = "day"; rec_mid["scale"] = roundi(fm.ui_scale * 100)
		rec_mid["save"] = str(fm.session.root); rec_mid["nodes"] = nodes; rec_mid["thumbs"] = day_paths
		rec_mid["scroll_mid"] = fm.information.scroll.scroll_vertical
		rec_mid["scroll_max"] = fm.information.scroll.get_v_scroll_bar().max_value
		fm.information.scroll.scroll_vertical = int(fm.information.scroll.get_v_scroll_bar().max_value)
		await still_frames(2)
		var rec_bottom: Dictionary = await shot(base + "-day-bottom")
		rec_bottom["theme"] = "day"; rec_bottom["scale"] = roundi(fm.ui_scale * 100)
		rec_bottom["save"] = str(fm.session.root); rec_bottom["nodes"] = nodes; rec_bottom["thumbs"] = day_paths
		rec_bottom["retry_visible"] = fm.information.retry_save.visible
		rec_bottom["scroll_bottom"] = fm.information.scroll.scroll_vertical
		rec_bottom["scroll_max"] = fm.information.scroll.get_v_scroll_bar().max_value
		fm.information.scroll.scroll_vertical = 0
		fm.settings_theme = "night"
		fm._apply_theme()
		await _wait_info_stable(base + "-night")
		var same := true
		for f in th:
			same = same and th[f].get_instance_id() == nodes[f]
		ok(base + ": theme switch keeps the same six thumbnail nodes", same)
		var night_paths := _thumb_paths(th)
		eq(base + ": night F01/F02 whole night composites", [night_paths["F01"]["whole"], night_paths["F02"]["whole"]], [NIGHT_F01, NIGHT_F02])
		var fb := []
		for f in ["F03", "F04", "F05", "F06"]:
			if night_paths[f]["whole"] != "" or not night_paths[f]["meadow"].ends_with("meadow-floor-night-v004.svg"):
				fb.append([f, night_paths[f]])
		eq(base + ": night F03-F06 use the v004 themed fallback", fb, [])
		ok(base + ": night has no retry/halted state", not fm.information.retry_save.visible 			and not fm.information.state_label.text.contains("halted"), fm.information.state_label.text)
		eq(base + ": world/save unchanged by the thumbnail theme switch", [JSON.stringify(fm.session.world), fm.session.world["seq"]], [world0, seq0])
		var rec_ntop: Dictionary = await shot(base + "-night-top")
		rec_ntop["theme"] = "night"; rec_ntop["scale"] = roundi(fm.ui_scale * 100)
		rec_ntop["save"] = str(fm.session.root); rec_ntop["nodes"] = nodes; rec_ntop["thumbs"] = night_paths
		rec_ntop["retry_visible"] = fm.information.retry_save.visible
		rec_ntop["scroll_top"] = fm.information.scroll.scroll_vertical
		var nmid := int(fm.information.scroll.get_v_scroll_bar().max_value * 0.5)
		fm.information.scroll.scroll_vertical = nmid
		await still_frames(2)
		var rec_nmid: Dictionary = await shot(base + "-night-mid")
		rec_nmid["theme"] = "night"; rec_nmid["scale"] = roundi(fm.ui_scale * 100)
		rec_nmid["save"] = str(fm.session.root); rec_nmid["nodes"] = nodes; rec_nmid["thumbs"] = night_paths
		rec_nmid["scroll_mid"] = fm.information.scroll.scroll_vertical
		rec_nmid["scroll_max"] = fm.information.scroll.get_v_scroll_bar().max_value
		fm.information.scroll.scroll_vertical = int(fm.information.scroll.get_v_scroll_bar().max_value)
		await still_frames(2)
		var rec_nbottom: Dictionary = await shot(base + "-night-bottom")
		rec_nbottom["theme"] = "night"; rec_nbottom["scale"] = roundi(fm.ui_scale * 100)
		rec_nbottom["save"] = str(fm.session.root); rec_nbottom["nodes"] = nodes; rec_nbottom["thumbs"] = night_paths
		rec_nbottom["retry_visible"] = fm.information.retry_save.visible
		rec_nbottom["scroll_bottom"] = fm.information.scroll.scroll_vertical
		rec_nbottom["scroll_max"] = fm.information.scroll.get_v_scroll_bar().max_value
		await unmount_fm()
	await unmount_fm()


func _wait_info_stable(tag: String) -> void:
	await create_timer(0.25).timeout
	var n := 0
	while fm.information._region_left > 0 and n < 30:
		await still_frames(1)
		n += 1
	eq(tag + ": region state refresh settled (0.2 s + stats)", [fm.information._dirty, fm.information._region_left], [false, 0])


func _thumb_paths(th: Dictionary) -> Dictionary:
	var out := {}
	for f in th:
		out[f] = {"whole": path_of(th[f].whole), "meadow": path_of(th[f].meadow),
			"rock": path_of(th[f].rock), "grass": path_of(th[f].grass)}
	return out


func case_plate_shots() -> void:
	for cfg in [[Vector2i(1280, 720), 100], [Vector2i(1280, 720), 150], [Vector2i(1920, 1080), 150]]:
		for theme in ["day", "night"]:
			var tag := "plate-%dx%d-%d-%s" % [cfg[0].x, cfg[0].y, cfg[1], theme]
			begin("ART-plate-shot-" + tag)
			await mount_art(tag, plate_world(), theme, cfg[0], cfg[1])
			var v = fm.view
			frame_layout()
			await still_frames(3)
			var rec: Dictionary = await shot(tag)
			var img: Image = vp.get_texture().get_image()
			var gp: Vector2 = v.get_global_rect().position
			var bad: Array = []
			var extra: Array = []
			var hot := 0
			var others := 0
			for g in v.status_groups():
				var b := Rect2i(Vector2i((gp + g["badge"].position).round()), Vector2i(g["badge"].size.round()))
				var edge1 := band_lum(img, b, 1)
				var edge2 := band_lum(img, b, 2)
				var out := band_lum(img, b, 5)
				var inner := band_lum(img, b, 0)
				var icon := icon_max_lum(img, b)
				var row := {"shot": tag, "theme": theme, "ids": g["ids"], "mode": g["mode"], "badge_px": str(b),
					"badge_size": b.size.x, "plate_px": str(Rect2i(b.grow(2))) if g["mode"] == "overheat" else "",
					"edge_band1_lum": edge1, "edge_band2_lum": edge2, "edge_band_rgb": band_rgb(img, b, 1, 2),
					"badge_band0_lum": inner, "outside_3px_lum": band_lum(img, b, 3), "outside_5px_lum": out, "icon_max_lum": icon}
				art_records["plate"].append(row)
				var e := minf(edge1, edge2)
				var plated: bool = e > EDGE_MIN[theme] and e > inner + 0.2
				if g["mode"] == "overheat":
					hot += 1
					if not (plated and icon > ICON_MAX_MIN[theme]):
						bad.append(row)
				else:
					others += 1
					if plated:
						extra.append(row)
			rec["plate_groups"] = hot
			rec["rotor_px"] = rotor_px(v)
			ok(tag + ": overheat badges in view", hot >= 2, hot)
			ok(tag + ": other-mode badges in view", others >= 2, others)
			var sizes := {}
			for row in art_records["plate"]:
				if row["shot"] == tag:
					sizes[row["mode"]] = row["badge_size"]
			eq(tag + ": badge px on screen overheat 28, other modes 22", sizes, {"overheat": 28, "heat-broken": 22,
				"normal-expired": 22, "repairing": 22, "paused": 22})
			eq(tag + ": every overheat badge: 2 px light edge bands over its outline, icon pixels still visible", bad, [])
			eq(tag + ": no other-mode badge has the plate bands", extra, [])
			await unmount_fm()
