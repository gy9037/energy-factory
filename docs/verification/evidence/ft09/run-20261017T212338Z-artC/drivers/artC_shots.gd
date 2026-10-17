extends SceneTree
## FT09 art batch C evidence driver (not product code). Same channel and measurements as batches A/B
## (ft09/run-20261017T100308Z-artB/drivers/artB_shots.gd): windowed pinned editor engine on a source snapshot,
## --path <source-before|source-after> --script <this file>; the real formal_main inside 1280x720 / 1920x1080
## SubViewports, clocks frozen, main loop not processed, no input events. F01 only (the player's field).
##   --side=before|after   before = HEAD (v004 buildings everywhere), after = + batch-C overlay (art_v005.gd MAP:
##                         C1/S1/C3/G2/G3 r0/day draw the v005 source; the other 35 combinations of these kinds
##                         stay on v004 as an explicit fallback; field_view.gd building_geom)
##   --ref=<dir>           package previews (1x canvas PNGs from the delivery ZIP; raster reference only)
##   --compare=<dir>       (after only) the before run's directory: contract/hit equality, geometry rules,
##                         masked pixel identity per shot, labelled before|after composites.
## Fixtures (driver-only, World.validate must accept them): base() (ft05_runner) and four "kind" worlds with
## T1-01..T4-00 researched, coins, and C1/S1/C3/G2/G3 all at one rotation (r0, r90, r180, r270) on F01's
## initial land; G2/G3 paused so the status icon is drawn. Rows 7..9 stay free for the build preview.
## Pixel rule: in every shot, pixels outside the union of the before and after sprite rects (grown 2 px) of the
## devices/preview whose texture or rect changed must be identical; shots with no such device (night, r90..r270,
## other kinds) must be pixel-identical. Raster rule: each v005 texture, reduced to 1x canvas (Image resize and
## drawn 1x in a SubViewport with the view's filter), matches the package preview best at shift (0,0) among
## shifts of the viewBox origin (12,30) and fractions of it, so the negative viewBox is not shifted twice; 0,0 must be
## strictly better than every other shift, and the texture must not be blank (opaque-pixel count within 10% of the
## preview; 0,0 RMS below half of an empty texture's): void run 211020Z imported the ns0-prefixed sources as fully
## transparent textures, which tie every shift.
const Catalog = preload("res://src/formal/content/catalog.gd")
const World = preload("res://src/formal/model/world.gd")
const Commands = preload("res://src/formal/model/commands.gd")
const Store = preload("res://src/formal/save/world_store.gd")
const Main = preload("res://src/formal/formal_main.gd")
const Dec = preload("res://src/formal/model/dec.gd")
const GridBasis = preload("res://src/formal/ui/grid_basis.gd")
const FieldView = preload("res://src/formal/ui/field_view.gd")
const Art = preload("res://src/formal/ui/art_v004.gd")

const V005 := "res://src/formal/ui/art_v005.gd"
const V005_DIR := "res://assets/formal/art-v005/buildings/"
const KINDS := ["C1", "S1", "C3", "G2", "G3"]
const TECH := ["T1-01", "T1-02", "T2-00", "T3-00", "T4-00"]
const ZOOM_DIR := {75: -1, 100: 0, 125: 1, 150: 2}
## F01 initial land is x 2..9, y 2..9. Wide layout for r0/r180, tall for r90/r270.
const WIDE := [["G3", 2, 2], ["C3", 6, 2], ["G2", 2, 5], ["S1", 5, 5], ["C1", 7, 5]]
const TALL := [["G3", 2, 2], ["C3", 5, 2], ["G2", 8, 2], ["S1", 8, 5], ["C1", 2, 6]]
const PREVIEW_AT := Vector2i(3, 8)
const PREVIEW_ROT_AT := Vector2i(6, 7)
## D5: empty, under the G3 v005 bottom strip and the G2 top overhang (r0 world).
const HOVER_AT := Vector2i(3, 4)
const SHIFTS := [[0, 0], [12, 30], [-12, -30], [12, 0], [-12, 0], [0, 30], [0, -30], [6, 15], [-6, -15], [3, 8], [-3, -8]]
const KEY := ["base-d100", "r0-d075", "r0-d100", "r0-d150", "r0-d100-hover", "r0-d100-build-C1", "r0-d100-build-S1",
	"r0-d100-build-C3", "r0-d100-build-G2", "r0-d100-build-G3", "r0-d100-build-C3-r90", "r0-fhd-d075", "r0-n100", "r90-d100"]

var cat
var side := ""
var scratch := ""
var out := ""
var screens := ""
var compare := ""
var ref_dir := ""
var results: Array = []
var records := {"shots": {}, "sweeps": {}, "mains": {}, "contract": {}, "hit": {}}
var wall := 1792100000000
var mono := 1000000

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--side="): side = a.substr(7)
		if a.begins_with("--scratch="): scratch = a.substr(10)
		if a.begins_with("--out="): out = a.substr(6)
		if a.begins_with("--screens="): screens = a.substr(10)
		if a.begins_with("--compare="): compare = a.substr(10)
		if a.begins_with("--ref="): ref_dir = a.substr(6)
	call_deferred("run")

func ok(label: String, pass_: bool, detail = "") -> void:
	results.append({"name": label, "ok": pass_, "detail": str(detail) if not pass_ else ""})
	if not pass_: print("FAIL ", label, " :: ", detail)

func eq(label: String, a, b) -> void: ok(label, a == b, [a, b])

func r2a(r) -> Array: return [r.position.x, r.position.y, r.size.x, r.size.y]

func stats(a: Array) -> Dictionary:
	if a.is_empty(): return {}
	var s := a.duplicate()
	s.sort()
	var sum := 0.0
	for v in s: sum += v
	return {"n": s.size(), "min": s[0], "mean": sum / s.size(), "p95": s[int(floor(0.95 * (s.size() - 1)))], "max": s[-1]}

# ---- fixtures (base() verbatim from ft05_runner.gd @ 8a1fb7f 93-99, as in artA/artB_shots.gd)
func base() -> Dictionary:
	var w := World.new_world(cat, wall)
	for b in [["G1",2,2],["C1",3,3],["N1",4,2],["N2",6,2],["N3",7,2],["N4",4,5],["U1",6,5],["R1",7,5]]:
		w = Commands.build(cat, w, "F01", b[0], b[1], b[2], 0)["world"]
	return w

## The five batch-C kinds at one rotation (driver-only research/coins; no layout command beyond build).
func kind_world(rot: int) -> Dictionary:
	var w := World.new_world(cat, wall)
	for n in TECH:
		w["researched"].append(n)
	w["coins_uC"] = Dec.fmt(100000 * Dec.UC_PER_C)
	for b in (WIDE if rot % 2 == 0 else TALL):
		var r: Dictionary = Commands.build(cat, w, "F01", b[0], b[1], b[2], rot)
		ok("build %s r%d at %s" % [b[0], rot * 90, GridBasis.coord(b[1], b[2])], r["ok"], r["reasons"])
		w = r["world"]
	for d in w["devices"].duplicate():
		if d["kind"] in ["G2", "G3"]:
			var r: Dictionary = Commands.set_gen_on(cat, w, d["id"], false)
			ok("pause #%d %s r%d" % [d["id"], d["kind"], rot * 90], r["ok"], r["reasons"])
			w = r["world"]
	return w

func seed_dir(w: Dictionary, name_: String) -> String:
	var dir := scratch.path_join(name_)
	DirAccess.make_dir_recursive_absolute(dir)
	ok("legal fixture " + name_, World.validate(cat, w).is_empty(), World.validate(cat, w))
	var store = Store.new(cat, dir)
	store.open()
	ok("commit fixture " + name_, store.commit(w)["ok"])
	store.close()
	return dir

func open_main(name_: String, w: Dictionary, size: Vector2i) -> Array:
	var dir := seed_dir(w, name_)
	wall = w["wall_consumed_ms"]
	mono = 1000000
	var sv := SubViewport.new()
	sv.size = size
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(sv)
	RenderingServer.viewport_set_measure_render_time(sv.get_viewport_rid(), true)
	var m = Main.new()
	m.autostart = false
	sv.add_child(m)
	m.set_process(false)
	m.session_hook = func(ns):
		ns.wall_clock = func(): return wall
		ns.mono_clock = func(): return mono
	var tex0: float = Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)
	var t0 := Time.get_ticks_usec()
	m.boot(PackedStringArray(["--verification-dir=" + dir, "--theme=day"]))
	var boot_ms := (Time.get_ticks_usec() - t0) / 1000.0
	var n := 0
	while m.session.state == "recovering" and n < 1000:
		m._process(0)
		n += 1
	m._process(0)
	await process_frame
	await RenderingServer.frame_post_draw
	var first_ms := (Time.get_ticks_usec() - t0) / 1000.0
	eq(name_ + " session ready (operating)", m.session.state, "ready")
	eq(name_ + " view field", m.view.fid, "F01")
	eq(name_ + " art theme day", m.view.art_theme, "day")
	records["mains"][name_] = {"viewport": [size.x, size.y], "devices": m.session.world["devices"].size(), "boot_ms": boot_ms,
		"boot_to_first_drawn_frame_ms": first_ms, "texture_mem_before_boot": tex0,
		"texture_mem_after_first_frame": Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED),
		"building_textures_loaded": m.view._tex.keys().filter(func(k): return k.contains("/buildings/"))}
	return [sv, m]

func set_zoom(m, pct: int) -> void:
	m.view._user_view = false
	m.view._fit()  # back to the initial 100 % view centred on the initial land
	var c := Vector2(m.view.map_rect().get_center())
	var d: int = ZOOM_DIR[pct]
	for i in absi(d):
		m.h_zoom(c, signi(d))
	eq("zoom %d" % pct, m.view.basis.zoom_pct(), pct)

func set_theme(m, t: String) -> void:
	m.theme_fixed = t
	m._apply_theme()
	eq("art theme " + t, m.view.art_theme, t)

func canvas_calls(sv: SubViewport):
	if not ClassDB.class_has_integer_constant("RenderingServer", "VIEWPORT_RENDER_INFO_TYPE_CANVAS"):
		return null
	var t: int = ClassDB.class_get_integer_constant("RenderingServer", "VIEWPORT_RENDER_INFO_TYPE_CANVAS")
	return RenderingServer.viewport_get_render_info(sv.get_viewport_rid(), t, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME)

## Draw source per device (and preview) as the view resolves it: geometry, texture, sprite/status rects.
func geom(v, kind: String, rot: int) -> Array:
	return v.building_geom(kind, rot) if v.has_method("building_geom") else Art.GEOM[kind][rot]

func draw_rec(m) -> Dictionary:
	var v = m.view
	var devs := {}
	for d in m.session.world["devices"]:
		var k: String = d["kind"]
		devs["#%d %s r%d %s" % [d["id"], k, d["rot"] * 90, GridBasis.coord(d["x"], d["y"])]] = {"kind": k, "rot": d["rot"],
			"texture": v.building_art(k, d["rot"]).resource_path, "geom": geom(v, k, d["rot"]),
			"sprite_rect": r2a(v.sprite_rect(k, d["x"], d["y"], d["rot"])),
			"status_rect": r2a(v.status_rect(k, d["x"], d["y"], d["rot"])), "status_icon": FieldView.status_icon(d)}
	var p: Dictionary = v.preview
	if not p.is_empty():
		devs["preview %s r%d %s" % [p["kind"], p["rot"] * 90, GridBasis.coord(p["x"], p["y"])]] = {"kind": p["kind"], "rot": p["rot"],
			"texture": v.building_art(p["kind"], p["rot"]).resource_path, "geom": geom(v, p["kind"], p["rot"]),
			"sprite_rect": r2a(v.sprite_rect(p["kind"], p["x"], p["y"], p["rot"])), "preview_ok": v.preview_ok}
	return devs

func shot(sv: SubViewport, m, name_: String) -> void:
	m.view.queue_redraw()
	for i in 4: await process_frame
	await RenderingServer.frame_post_draw
	var rid := sv.get_viewport_rid()
	var img := sv.get_texture().get_image()
	var path := screens.path_join(name_ + ".png")
	ok("saved " + name_, img.save_png(path) == OK)
	var b = m.view.basis
	records["shots"][name_] = {"size": [img.get_width(), img.get_height()],
		"view_rect": r2a(m.view.get_global_rect()), "map_rect": r2a(m.view.map_rect()),
		"zoom_pct": b.zoom_pct(), "origin": [b.origin.x, b.origin.y], "art_scale": m.view.art_scale(),
		"theme": m.view.art_theme, "build_mode": m.view.build_mode, "hover": [m.view.hover.x, m.view.hover.y],
		"draw": draw_rec(m),
		"draw_calls_in_frame": Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
		"canvas_draw_calls_viewport": canvas_calls(sv),
		"texture_mem_used": Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED),
		"viewport_render_cpu_ms": RenderingServer.viewport_get_measured_render_time_cpu(rid),
		"viewport_render_gpu_ms": RenderingServer.viewport_get_measured_render_time_gpu(rid),
		"png_sha256": FileAccess.get_sha256(path)}

func sweep(sv: SubViewport, m, name_: String) -> void:
	var rid := sv.get_viewport_rid()
	var steps: Array = []
	for i in 40: steps.append(Vector2(-24, 0))
	for i in 40: steps.append(Vector2(24, 0))
	for i in 30: steps.append(Vector2(0, -24))
	for i in 30: steps.append(Vector2(0, 24))
	var frame_ms: Array = []
	var render_ms: Array = []
	var calls: Array = []
	await process_frame
	var t := Time.get_ticks_usec()
	for d in steps:
		m.view.pan_by(d)
		await process_frame
		var n := Time.get_ticks_usec()
		frame_ms.append((n - t) / 1000.0)
		t = n
		render_ms.append(RenderingServer.viewport_get_measured_render_time_cpu(rid) + RenderingServer.viewport_get_measured_render_time_gpu(rid))
		calls.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	records["sweeps"][name_] = {"frames": steps.size(), "pan_px_per_frame": 24, "zoom_pct": m.view.basis.zoom_pct(),
		"build_mode": m.view.build_mode, "frame_interval_ms": stats(frame_ms), "viewport_render_cpu_plus_gpu_ms": stats(render_ms),
		"draw_calls_in_frame": stats(calls)}

## v005 geometry from the package previews (1x canvas sizes; anchors as v004 r0). Independent of art_v005.gd.
const V005_GEOM := {"C1": [124, 135, 12, 30, 20, 37], "S1": [124, 135, 12, 30, 20, 37], "C3": [324, 210, 12, 30, 20, 37],
	"G2": [224, 210, 12, 30, 20, 37], "G3": [324, 210, 12, 30, 20, 37]}
const PROBE_N := 12  # cells x 0..11, y 0..11 (F01 initial land x 2..9, y 2..9 plus a ring outside)

func v005_path(k: String) -> String: return V005_DIR + "%s-r0-day-v005-proposal.svg" % k
func v004_path(k: String, rot: int, th: String) -> String: return Art.DIR + "buildings/%s-r%d-%s-v004.svg" % [k.to_lower(), rot * 90, th]

## Contract probe (must be identical before/after): occupancy, per-cell occupant / hover text (idle and in
## build mode), placement reasons for the five kinds x 4 rotations, cell hits at fixed view points, and the
## hit under each device's v005 bottom strip (the sprite overhang never captures the hit: cells are footprint-only).
func contract_probe(m, tag: String) -> void:
	set_zoom(m, 100)
	var w: Dictionary = m.session.world
	var v = m.view
	var b = v.basis
	var cells := {}
	var reasons := {}
	var placeable := {}
	for y in PROBE_N:
		for x in PROBE_N:
			var c := Vector2i(x, y)
			var key := GridBasis.coord(x, y)
			cells[key] = {"occ_view": v.occ_at(c), "occ_main": m.h_occupant(c), "occ_model": World.occupant(cat, w, m.fid, x, y),
				"land": World.land(cat, w, m.fid, x, y)["state"], "hover_idle": m._hover_text(c)}
			ok("%s %s occupant view = model" % [tag, key], v.occ_at(c) == World.occupant(cat, w, m.fid, x, y))
			for k in KINDS:
				for r in 4:
					var rs: Array = Commands.placement_reasons(cat, w, m.fid, k, x, y, r)
					reasons["%s %s r%d" % [key, k, r * 90]] = rs
					if rs.is_empty(): placeable[k] = placeable.get(k, 0) + 1
	m.input.begin_build("C1")
	for y in PROBE_N:
		for x in PROBE_N:
			cells[GridBasis.coord(x, y)]["hover_build"] = m._hover_text(Vector2i(x, y))
	m.input.end_build()
	var hits := {}
	for y in PROBE_N:
		for x in PROBE_N:
			var p0 := Vector2(b.cell_pos(x, y))
			var sz := Vector2(b.cell_pos(x + 1, y + 1)) - p0
			for f in [Vector2(0.5, 0.5), Vector2(0.1, 0.1), Vector2(0.9, 0.9)]:
				var p: Vector2 = p0 + sz * f
				var hc: Vector2i = m.h_cell_at(p)
				hits["%.1f,%.1f" % [p.x, p.y]] = [hc.x, hc.y, m.h_occupant(hc)]
	var over := {}
	var s: float = v.art_scale()
	for d in w["devices"]:
		if not d["kind"] in KINDS:
			continue
		var g: Array = V005_GEOM[d["kind"]]
		var p := Vector2(b.cell_pos(d["x"], d["y"])) + Vector2(g[0] * 0.5 - g[2], g[1] - g[3] - 9) * s
		var hc: Vector2i = v.hit_cell(p)
		var fp: Array = World.placed_cells(cat, d["kind"], d["x"], d["y"], d["rot"])
		var key := "#%d %s r%d %s" % [d["id"], d["kind"], d["rot"] * 90, GridBasis.coord(d["x"], d["y"])]
		over[key] = {"point": [p.x, p.y], "hit": [hc.x, hc.y], "in_footprint": hc in fp, "occupant": m.h_occupant(hc),
			"hover": m._hover_text(hc)}
		if d["rot"] == 0:
			ok("%s %s: v005 bottom strip point hits the cell below, not the device" % [tag, key], not hc in fp and m.h_occupant(hc) != d["id"], over[key])
	records["contract"][tag] = {"occupancy": Array(World.occupancy(cat, w, m.fid)), "cells": cells,
		"placement_reasons_sha256": JSON.stringify(reasons).sha256_text(), "placement_reasons_n": reasons.size(),
		"placeable_by_kind": placeable}
	records["hit"][tag] = {"zoom_pct": b.zoom_pct(), "origin": [b.origin.x, b.origin.y], "points": hits, "v005_bottom_strip": over}

## 5 kinds x 4 rotations x day/night: which source the view draws. After: exactly the 5 r0/day are v005,
## the other 35 are the v004 file and geometry (explicit fallback). Before: all 40 v004, no art_v005.gd.
func table_check(m) -> void:
	var v = m.view
	eq("art_v005.gd present only after", ResourceLoader.exists(V005), side == "after")
	var t0: String = v.art_theme
	var rows := {}
	var n5 := 0
	for th in ["day", "night"]:
		v.set_art_theme(th)
		for k in KINDS:
			for r in 4:
				var key := "%s-r%d-%s" % [k, r * 90, th]
				var p: String = v.building_art(k, r).resource_path
				var g: Array = geom(v, k, r)
				if side == "after" and r == 0 and th == "day":
					n5 += 1
					eq(key + " draws v005", p, v005_path(k))
					eq(key + " v005 geometry (package preview size, v004 anchors)", g, V005_GEOM[k])
					var g4: Array = Art.GEOM[k][0]
					eq(key + " same width/anchors as v004, 18 units taller", [g[0], g[1] - 18, g[2], g[3], g[4], g[5]], g4)
				else:
					eq(key + " draws v004 (explicit fallback)" if side == "after" else key + " draws v004", p, v004_path(k, r, th))
					eq(key + " v004 geometry", g, Art.GEOM[k][r])
				rows[key] = {"texture": p, "geom": g, "source": "v005" if p.begins_with(V005_DIR) else "v004"}
	v.set_art_theme(t0)
	eq("v005 combinations drawn", n5, 5 if side == "after" else 0)
	if side == "after":
		var V = load(V005)
		var ks: Array = V.MAP.keys()
		ks.sort()
		eq("art_v005 MAP keys", ks, ["C1-r0-day", "C3-r0-day", "G2-r0-day", "G3-r0-day", "S1-r0-day"])
	records["table"] = rows

## Building textures the first frame loaded: v005 only after, one per distinct batch-C kind placed at r0.
func loaded_check(name_: String, w: Dictionary) -> void:
	var want := {}
	for d in w["devices"]:
		if d["kind"] in KINDS and d["rot"] == 0:
			want[v005_path(d["kind"])] = true
	var got: Array = records["mains"][name_]["building_textures_loaded"].filter(func(p): return p.begins_with(V005_DIR))
	got.sort()
	var exp: Array = want.keys() if side == "after" else []
	exp.sort()
	eq(name_ + " v005 textures loaded at first frame", got, exp)

# ---- raster rule (after only)
func on_grey(img: Image) -> Image:
	var g := Image.create(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8)
	g.fill(Color(0.5, 0.5, 0.5, 1.0))
	var src: Image = img.duplicate()
	src.convert(Image.FORMAT_RGBA8)
	g.blend_rect(src, Rect2i(Vector2i.ZERO, src.get_size()), Vector2i.ZERO)
	g.convert(Image.FORMAT_RGB8)
	return g

func tex_rgba_1x(tex: Texture2D, cw: int, ch: int) -> Image:
	var img: Image = tex.get_image()
	if img.is_compressed(): img.decompress()
	img.clear_mipmaps()
	img.convert(Image.FORMAT_RGBA8)
	img.resize(cw, ch, Image.INTERPOLATE_LANCZOS)
	return img

func tex_1x(tex: Texture2D, cw: int, ch: int) -> Image:
	return on_grey(tex_rgba_1x(tex, cw, ch))

## Pixels with alpha >= 128.
func cover(img: Image) -> int:
	var src: Image = img.duplicate()
	src.convert(Image.FORMAT_RGBA8)
	var data := src.get_data()
	var n := 0
	for i in range(3, data.size(), 4):
		if data[i] >= 128: n += 1
	return n

## Drawn 1x by a TextureRect with the view's filter over a 50 % grey ColorRect (opaque viewport).
func draw_1x(tex: Texture2D, cw: int, ch: int) -> Image:
	var sv := SubViewport.new()
	sv.size = Vector2i(cw, ch)
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(sv)
	var bg := ColorRect.new()
	bg.color = Color(0.5, 0.5, 0.5, 1.0)
	bg.size = Vector2(cw, ch)
	sv.add_child(bg)
	var tr := TextureRect.new()
	tr.texture = tex
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	tr.size = Vector2(cw, ch)
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sv.add_child(tr)
	for i in 4: await process_frame
	await RenderingServer.frame_post_draw
	var img := sv.get_texture().get_image()
	sv.free()
	img.convert(Image.FORMAT_RGB8)
	return img

## RMS of ref vs img with img's content shifted by (dx, dy): ref(x, y) against img(x - dx, y - dy) on the overlap.
func shift_rms(ref: Image, img: Image, dx: int, dy: int) -> float:
	var w := ref.get_width()
	var h := ref.get_height()
	var x0 := maxi(0, dx)
	var y0 := maxi(0, dy)
	var x1 := mini(w, w + dx)
	var y1 := mini(h, h + dy)
	var r := ref.get_region(Rect2i(x0, y0, x1 - x0, y1 - y0))
	var c := img.get_region(Rect2i(x0 - dx, y0 - dy, x1 - x0, y1 - y0))
	return c.compute_image_metrics(r, false)["root_mean_squared"]

func raster_check() -> void:
	var V = load(V005)
	var rec := {}
	for k in KINDS:
		var e: Array = V.MAP["%s-r0-day" % k]
		var cw: int = e[1]
		var ch: int = e[2]
		var refp := ref_dir.path_join(k + "-r0-day.png")
		var raw := Image.load_from_file(refp)
		ok("reference %s readable" % k, raw != null and not raw.is_empty(), refp)
		if raw == null or raw.is_empty():
			continue
		eq("reference %s is the 1x canvas" % k, [raw.get_width(), raw.get_height()], [cw, ch])
		var ref := on_grey(raw)
		var tex: Texture2D = load(e[0])
		eq("v005 %s texture is 2x canvas (svg/scale 2.0)" % k, [tex.get_width(), tex.get_height()], [cw * 2, ch * 2])
		var timg: Image = tex.get_image()
		var row := {"texture": e[0], "texture_size": [tex.get_width(), tex.get_height()], "mipmaps": timg.has_mipmaps(),
			"reference": "reference/%s-r0-day.png" % k, "reference_sha256": FileAccess.get_sha256(refp), "background": "50% grey"}
		ok("v005 %s mipmaps" % k, timg.has_mipmaps())
		# Non-blank gates (void run 211020Z: a fully transparent texture ties every shift, so 0,0 wins by order).
		var cov_r := cover(raw)
		var cov_t := cover(tex_rgba_1x(tex, cw, ch))
		ok("v005 %s not blank: opaque pixels (alpha >= 128, 1x) within 10%% of the preview" % k,
			cov_r > 0 and absf(float(cov_t) / cov_r - 1.0) <= 0.1, [cov_t, cov_r])
		var empty := Image.create(cw, ch, false, Image.FORMAT_RGB8)
		empty.fill(Color(0.5, 0.5, 0.5, 1.0))
		var rms_empty: float = empty.compute_image_metrics(ref, false)["root_mean_squared"]
		row["opaque_px_1x"] = {"texture": cov_t, "preview": cov_r}
		row["rms_empty_texture"] = rms_empty
		var cands := {"image_resize_lanczos": tex_1x(tex, cw, ch), "viewport_draw_1x": await draw_1x(tex, cw, ch)}
		for how in cands:
			var shifts := {}
			var best := ""
			var best_v := INF
			var other := INF
			for sh in SHIFTS:
				var val := shift_rms(ref, cands[how], sh[0], sh[1])
				shifts["%d,%d" % [sh[0], sh[1]]] = val
				if sh != [0, 0]: other = minf(other, val)
				if val < best_v:
					best_v = val
					best = "%d,%d" % [sh[0], sh[1]]
			eq("raster %s %s: best match at shift 0,0" % [k, how], best, "0,0")
			ok("raster %s %s: 0,0 strictly better than every other shift" % [k, how], shifts["0,0"] < other, [shifts["0,0"], other])
			ok("raster %s %s: 0,0 RMS below half of the empty-texture RMS" % [k, how], shifts["0,0"] < 0.5 * rms_empty,
				[shifts["0,0"], rms_empty])
			row[how] = {"rms_by_shift": shifts, "best_shift": best}
		# control: the v004 r0/day of the same kind against the same reference, on the common top region
		var t4: Texture2D = load(v004_path(k, 0, "day"))
		var g4: Array = Art.GEOM[k][0]
		var c4 := tex_1x(t4, g4[0], g4[1])
		var top := Rect2i(0, 0, g4[0], g4[1])
		var r4: float = c4.compute_image_metrics(ref.get_region(top), false)["root_mean_squared"]
		var r5: float = cands["image_resize_lanczos"].get_region(top).compute_image_metrics(ref.get_region(top), false)["root_mean_squared"]
		ok("raster %s: v005 closer to the package preview than v004 (control)" % k, r5 < r4, [r5, r4])
		row["control_top_region"] = {"region": [0, 0, g4[0], g4[1]], "rms_v005": r5, "rms_v004": r4}
		rec[k] = row
	records["raster"] = {"method": "package preview (1x canvas RGBA) and the imported v005 texture, both over 50% grey; " +
		"texture reduced to 1x by Image.resize (Lanczos) and by a 1x TextureRect draw with LINEAR_WITH_MIPMAPS; " +
		"RMS at each shift of the viewBox origin (12,30) and fractions; best must be 0,0 and strictly below every other " +
		"shift; non-blank: opaque-pixel count within 10% of the preview and 0,0 RMS below half of an empty texture's", "kinds": rec}

## Build preview of kind k at cell `at` (hover sets the start anchor, as for a player entering build mode
## with the pointer on that cell), rotated `rot` times with R.
func build_shot(sv: SubViewport, m, k: String, at: Vector2i, rot: int, name_: String) -> void:
	m.view._set_hover(at)
	m.input.begin_build(k)
	for i in rot:
		m.input.key(KEY_R, true)
	ok(name_ + " build mode on", m.view.build_mode)
	var p: Dictionary = m.view.preview
	eq(name_ + " preview", [p.get("kind"), p.get("x"), p.get("y"), p.get("rot")], [k, at.x, at.y, rot])
	ok(name_ + " preview placeable", m.view.preview_ok, m.preview_reasons)
	await shot(sv, m, name_)
	m.input.end_build()
	m.view._set_hover(GridBasis.NONE)
	ok(name_ + " build mode off", not m.view.build_mode)

func capture_side() -> void:
	records["texture_mem_at_start"] = Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)
	# A: base world (ft05 fixture: C1 r0 at D4 among v004-only kinds), 1280x720
	var w := base()
	var a: Array = await open_main("base-1280", w, Vector2i(1280, 720))
	var sv: SubViewport = a[0]
	var m = a[1]
	loaded_check("base-1280", w)
	table_check(m)
	contract_probe(m, "base")
	set_zoom(m, 100)
	await shot(sv, m, "base-d100")
	set_theme(m, "night")
	set_zoom(m, 100)
	await shot(sv, m, "base-n100")
	sv.free()
	if side == "after":
		await raster_check()
	# B: the five kinds at each rotation, 1280x720
	for rot in 4:
		var tag := "r%d" % (rot * 90)
		w = kind_world(rot)
		a = await open_main(tag + "-1280", w, Vector2i(1280, 720))
		sv = a[0]
		m = a[1]
		loaded_check(tag + "-1280", w)
		contract_probe(m, tag)
		if rot == 0:
			for pct in [75, 100, 125, 150]:
				set_zoom(m, pct)
				await shot(sv, m, "r0-d%03d" % pct)
				await sweep(sv, m, "r0-d%03d" % pct)
			set_zoom(m, 100)
			m.view._set_hover(HOVER_AT)
			eq("hover cell", m.view.hover, HOVER_AT)
			await shot(sv, m, "r0-d100-hover")
			m.view._set_hover(GridBasis.NONE)
			for k in KINDS:
				set_zoom(m, 100)
				await build_shot(sv, m, k, PREVIEW_AT, 0, "r0-d100-build-" + k)
			set_zoom(m, 100)
			await build_shot(sv, m, "C3", PREVIEW_ROT_AT, 1, "r0-d100-build-C3-r90")
			set_theme(m, "night")
			set_zoom(m, 100)
			await shot(sv, m, "r0-n100")
			await build_shot(sv, m, "C1", PREVIEW_AT, 0, "r0-n100-build-C1")
		else:
			set_zoom(m, 100)
			await shot(sv, m, tag + "-d100")
			set_zoom(m, 150)
			await shot(sv, m, tag + "-d150")
			set_theme(m, "night")
			set_zoom(m, 100)
			await shot(sv, m, tag + "-n100")
		sv.free()
	# C: r0 world, 1920x1080
	w = kind_world(0)
	a = await open_main("r0-1920", w, Vector2i(1920, 1080))
	sv = a[0]
	m = a[1]
	loaded_check("r0-1920", w)
	for pct in [75, 100]:
		set_zoom(m, pct)
		await shot(sv, m, "r0-fhd-d%03d" % pct)
	set_zoom(m, 75)
	await build_shot(sv, m, "G3", PREVIEW_AT, 0, "r0-fhd-d075-build-G3")
	set_theme(m, "night")
	set_zoom(m, 75)
	await shot(sv, m, "r0-fhd-n075")
	sv.free()

# ---- after only: comparison against the before run
func mask_rect(r: Array, vr: Array) -> Rect2i:
	var x0 := int(floor(vr[0] + r[0] - 2.0))
	var y0 := int(floor(vr[1] + r[1] - 2.0))
	var x1 := int(ceil(vr[0] + r[0] + r[2] + 2.0))
	var y1 := int(ceil(vr[1] + r[1] + r[3] + 2.0))
	return Rect2i(x0, y0, x1 - x0, y1 - y0)

func compose() -> void:
	var bdir := compare
	var brec = JSON.parse_string(FileAccess.get_file_as_string(bdir.path_join("result.json")))
	ok("before result readable", brec != null)
	if brec == null:
		return
	var B: Dictionary = brec["records"]
	var bshots: Dictionary = B["shots"]
	var kb: Array = bshots.keys()
	var ka: Array = records["shots"].keys()
	kb.sort()
	ka.sort()
	eq("same shot list", kb, ka)
	for g in ["contract", "hit"]:
		eq("contract unchanged: " + g, JSON.stringify(B[g]), JSON.stringify(JSON.parse_string(JSON.stringify(records[g]))))
	var at: Dictionary = JSON.parse_string(JSON.stringify(records["table"]))
	var fallback: Array = []
	for key in at:
		if at[key]["source"] == "v004":
			eq(key + ": fallback identical to before (file + geometry)", JSON.stringify(at[key]), JSON.stringify(B["table"].get(key)))
			fallback.append(key)
	eq("explicit v004 fallbacks", fallback.size(), 35)
	records["fallback_35"] = fallback
	DirAccess.make_dir_recursive_absolute(out.get_base_dir().path_join("compare"))
	var diff := {}
	for name_ in ka:
		var ar: Dictionary = JSON.parse_string(JSON.stringify(records["shots"][name_]))
		var br: Dictionary = bshots.get(name_, {})
		for g in ["size", "view_rect", "map_rect", "zoom_pct", "origin", "art_scale", "theme", "build_mode", "hover"]:
			eq("%s same %s" % [name_, g], br.get(g), ar[g])
		var ad: Dictionary = ar["draw"]
		var bd: Dictionary = br.get("draw", {})
		var dk: Array = ad.keys()
		var bk: Array = bd.keys()
		dk.sort()
		bk.sort()
		eq(name_ + " same drawn devices/preview", bk, dk)
		var s: float = ar["art_scale"]
		var vr: Array = ar["view_rect"]
		var masks := {}
		for key in dk:
			if not bd.has(key):
				continue
			var A: Dictionary = ad[key]
			var Bd: Dictionary = bd[key]
			var v5: bool = A["kind"] in KINDS and int(A["rot"]) == 0 and ar["theme"] == "day"
			eq("%s %s texture" % [name_, key], A["texture"], v005_path(A["kind"]) if v5 else Bd["texture"])
			eq("%s %s texture before is v004" % [name_, key], Bd["texture"], v004_path(A["kind"], int(A["rot"]), ar["theme"]))
			var asr: Array = A["sprite_rect"]
			var bsr: Array = Bd["sprite_rect"]
			eq("%s %s placement anchor, width unchanged" % [name_, key], [asr[0], asr[1], asr[2]], [bsr[0], bsr[1], bsr[2]])
			ok("%s %s height %s" % [name_, key, "+18 art units" if v5 else "unchanged"],
				is_equal_approx(asr[3] - bsr[3], 18.0 * s if v5 else 0.0), [asr[3], bsr[3], s])
			if A.has("status_rect"):
				eq("%s %s status icon rect unchanged" % [name_, key], A["status_rect"], Bd["status_rect"])
				eq("%s %s status icon unchanged" % [name_, key], A["status_icon"], Bd["status_icon"])
			if A.has("preview_ok"):
				eq("%s %s preview_ok unchanged" % [name_, key], A["preview_ok"], Bd["preview_ok"])
			if v5 or A["texture"] != Bd["texture"] or asr != bsr:
				var ra := mask_rect(asr, vr)
				masks[key] = ra.merge(mask_rect(bsr, vr))
		var ia := Image.load_from_file(screens.path_join(name_ + ".png"))
		var ib := Image.load_from_file(bdir.path_join("screens").path_join(name_ + ".png"))
		ia.convert(Image.FORMAT_RGB8)
		ib.convert(Image.FORMAT_RGB8)
		var rec := {"changed_draws": masks.keys(), "mask_rects_px": masks.values().map(func(r): return [r.position.x, r.position.y, r.size.x, r.size.y])}
		if masks.is_empty():
			var same := ia.get_data() == ib.get_data()
			ok("%s: no v005 draw, pixel-identical before/after" % name_, same)
			rec["pixel_identical"] = same
			rec["png_sha256_equal"] = ar["png_sha256"] == br.get("png_sha256")
		else:
			var ma: Image = ia.duplicate()
			var mb: Image = ib.duplicate()
			var full := Rect2i(Vector2i.ZERO, ia.get_size())
			for key in masks:
				var r: Rect2i = masks[key].intersection(full)
				ma.fill_rect(r, Color(1, 0, 1))
				mb.fill_rect(r, Color(1, 0, 1))
			var same_out := ma.get_data() == mb.get_data()
			ok("%s: pixels outside the changed sprite rects (+2 px) identical" % name_, same_out, masks.keys())
			rec["outside_masks_identical"] = same_out
			var per := {}
			for key in masks:
				var r: Rect2i = masks[key].intersection(full)
				var n := 0
				for y in range(r.position.y, r.end.y):
					for x in range(r.position.x, r.end.x):
						if ia.get_pixel(x, y) != ib.get_pixel(x, y): n += 1
				per[key] = {"changed_px": n, "area_px": r.get_area()}
				ok("%s %s: pixels changed inside its sprite rect" % [name_, key], n > 0)
			rec["inside"] = per
		diff[name_] = rec
		if name_ in KEY:
			await composite(name_, ib, ia)
	records["before_after"] = diff

func composite(name_: String, before: Image, after: Image) -> void:
	var sc := minf(1.0, 1280.0 / before.get_width())
	var w := int(round(before.get_width() * sc))
	var h := int(round(before.get_height() * sc))
	var sv := SubViewport.new()
	sv.size = Vector2i(w * 2 + 24, h + 44)
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(sv)
	var bg := ColorRect.new()
	bg.color = Color("#14181c")
	bg.size = Vector2(sv.size)
	sv.add_child(bg)
	var labels := ["改前 HEAD ccd66a8 · v004 建筑 · " + name_,
		"改后 批C · C1/S1/C3/G2/G3 r0 昼 v005（其余 35 组合显式回退 v004）· " + name_]
	var imgs := [before, after]
	for i in 2:
		var tr := TextureRect.new()
		tr.texture = ImageTexture.create_from_image(imgs[i])
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_SCALE
		tr.position = Vector2(8 + i * (w + 8), 36)
		tr.size = Vector2(w, h)
		sv.add_child(tr)
		var lb := Label.new()
		lb.text = labels[i]
		lb.position = Vector2(8 + i * (w + 8), 6)
		lb.add_theme_font_size_override("font_size", 18)
		lb.add_theme_color_override("font_color", Color(0.92, 0.92, 0.92))
		sv.add_child(lb)
	for i in 4: await process_frame
	await RenderingServer.frame_post_draw
	var p := out.get_base_dir().path_join("compare").path_join(name_ + "-before-left-after-right.png")
	ok("composite " + name_, sv.get_texture().get_image().save_png(p) == OK)
	records.get_or_add("composites", {})[name_] = {"file": "compare/" + name_ + "-before-left-after-right.png", "scale": sc,
		"sha256": FileAccess.get_sha256(p)}
	sv.free()

func run() -> void:
	cat = Catalog.load_dir()["catalog"]
	ok("windowed (SubViewport capture needs a renderer)", DisplayServer.get_name() != "headless", DisplayServer.get_name())
	ok("side given", side in ["before", "after"], side)
	if DisplayServer.get_name() != "headless" and side in ["before", "after"]:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		Engine.max_fps = 0
		records["renderer"] = {"method": RenderingServer.get_current_rendering_method(), "adapter": RenderingServer.get_video_adapter_name(),
			"vendor": RenderingServer.get_video_adapter_vendor(), "api": RenderingServer.get_video_adapter_api_version(),
			"engine": Engine.get_version_info()["string"], "vsync": DisplayServer.window_get_vsync_mode()}
		DirAccess.make_dir_recursive_absolute(scratch)
		DirAccess.make_dir_recursive_absolute(screens)
		await capture_side()
		if side == "after" and compare != "":
			await compose()
	var fails := results.filter(func(r): return not r["ok"]).size()
	var f := FileAccess.open(out, FileAccess.WRITE)
	f.store_string(JSON.stringify({"runner": "artC_shots.gd", "side": side, "checks": results.size(), "failures": fails,
		"records": records, "results": results}, "  "))
	f.close()
	print("ARTC %s checks=%d failures=%d" % [side, results.size(), fails])
	quit(0 if fails == 0 else 1)
