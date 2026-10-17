extends SceneTree
## FT09 art batch B evidence driver (not product code). Same channel and measurements as batch A
## (ft09/run-20261017T085133Z-artA/drivers/artA_shots.gd): windowed pinned editor engine on a source snapshot,
## --path <source-before|source-after> --script <this file>; the real formal_main inside 1280x720 / 1920x1080
## SubViewports, clocks frozen, main loop not processed, no input events.
## F02 is not reachable by players until FT-06 (formal_main has `var fid := "F01"` and no field switch;
## World.new_world enables only F01). This driver shows F02 by (1) a fixture world in which F02 is enabled
## directly and T1-01/T1-02/T2-00 are researched (no activation command exists yet; World.validate accepts it),
## and (2) setting the main scene's `fid` to "F02" before boot, so the unchanged product code calls
## view.setup(cat, "F02"). Driver-only view; players keep seeing F01 until FT-06.
##   --side=before|after   before = HEAD b450918 (batch A; F02 still draws the B01 v004 per-cell terrain incl.
##                         blue river cells), after = + batch-B overlay (field_art.gd F02 entry, F02 v009 PNG)
##   --compare=<dir>       (after only) the before run's directory: geometry/contract equality, pixel
##                         statistics per shot, labelled before|after composites, F01 pixel identity.
## F02 shots: base world at 75/100/125/150 % day, normal and build mode; night at the four zooms plus build
## 100 %; world with F02-E1/E2/E3 bought and G1@L4 (art: rocks), C1@E15 (yurt), C1@Q5 (yurt), C1@S9 (tan hill);
## 1920x1080 at 75/100 %. F01 regression: base world on F01 (d100, fhd-d075 day/build/night) must be
## pixel-identical before/after. Cost: as batch A (boot, first frame, texture memory, draw calls, pan sweeps).
## Alignment: in the 1920x1080 75 % F02 day shot, contract rock/river cells (no runtime overlay outside build
## mode) are compared with the same cell of the source PNG, against the neighbouring cells as control.
const Catalog = preload("res://src/formal/content/catalog.gd")
const World = preload("res://src/formal/model/world.gd")
const Commands = preload("res://src/formal/model/commands.gd")
const Store = preload("res://src/formal/save/world_store.gd")
const Main = preload("res://src/formal/formal_main.gd")
const Dec = preload("res://src/formal/model/dec.gd")
const GridBasis = preload("res://src/formal/ui/grid_basis.gd")

const FIELD_ART := "res://src/formal/ui/field_art.gd"
const SRC_PNG := "res://assets/formal/fields/F02-v009/F02-whole-day.png"
const F01_PNG := "res://assets/formal/fields/F01-v006/F01-whole-day.png"
const ZOOM_DIR := {75: -1, 100: 0, 125: 1, 150: 2}
const KEY := ["d100", "d100-build", "n100", "d150", "e-d100", "e-d100-build", "fhd-d075", "fhd-d075-build",
	"fhd-n075", "e-fhd-d075", "e-fhd-d075-build", "e-fhd-n075"]
const PROBE := {"L9 contract river / art grass": Vector2i(11, 8), "M5 contract river / art rocks": Vector2i(12, 4),
	"A9 contract rock / art grass": Vector2i(0, 8), "L5 E1 / art rocks": Vector2i(11, 4),
	"E15 E1 / art yurt": Vector2i(4, 14), "Q5 E2 / art yurt": Vector2i(16, 4), "S9 E3 / art tan hill": Vector2i(18, 8),
	"I12 initial / art clear": Vector2i(8, 11), "B5 initial, occupied #9": Vector2i(1, 4)}
## Contract rock/river cells with distinct art (rocks, yurts, hill edge): nothing is drawn over them outside
## build mode in the after view.
const ALIGN := [Vector2i(12, 3), Vector2i(13, 4), Vector2i(17, 3), Vector2i(18, 4), Vector2i(16, 0),
	Vector2i(3, 14), Vector2i(12, 13)]

var cat
var side := ""
var scratch := ""
var out := ""
var screens := ""
var compare := ""
var results: Array = []
var records := {"shots": {}, "sweeps": {}, "mains": {}}
var wall := 1792100000000
var mono := 1000000

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--side="): side = a.substr(7)
		if a.begins_with("--scratch="): scratch = a.substr(10)
		if a.begins_with("--out="): out = a.substr(6)
		if a.begins_with("--screens="): screens = a.substr(10)
		if a.begins_with("--compare="): compare = a.substr(10)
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

# ---- fixtures (base() verbatim from ft05_runner.gd @ 8a1fb7f 93-99, as in ir04_pack.gd / artA_shots.gd)
func base() -> Dictionary:
	var w := World.new_world(cat, wall)
	for b in [["G1",2,2],["C1",3,3],["N1",4,2],["N2",6,2],["N3",7,2],["N4",4,5],["U1",6,5],["R1",7,5]]:
		w = Commands.build(cat, w, "F01", b[0], b[1], b[2], 0)["world"]
	return w

## base() plus F02 enabled (driver-only: activation belongs to FT-06) and the same eight devices on F02's
## initial land (initial_rect [1,4,8,8]; base() layout shifted by (-1, +2)), device ids #9..#16.
func f02_base() -> Dictionary:
	var w := base()
	for n in ["T1-01", "T1-02", "T2-00"]:
		w["researched"].append(n)
	w["coins_uC"] = Dec.fmt(100000 * Dec.UC_PER_C)
	World.field_rec(w, "F02")["enabled"] = true
	for b in [["G1",1,4],["C1",2,5],["N1",3,4],["N2",5,4],["N3",6,4],["N4",3,7],["U1",5,7],["R1",6,7]]:
		var r: Dictionary = Commands.build(cat, w, "F02", b[0], b[1], b[2], 0)
		ok("F02 build %s at %s" % [b[0], GridBasis.coord(b[1], b[2])], r["ok"], r["reasons"])
		w = r["world"]
	return w

func f02_e_world() -> Dictionary:
	var w := f02_base()
	for eid in ["F02-E1", "F02-E2", "F02-E3"]:
		var r: Dictionary = Commands.buy_expansion(cat, w, "F02", eid)
		ok("buy %s (contract)" % eid, r["ok"], r["reasons"])
		w = r["world"]
	for b in [["G1", 11, 3], ["C1", 4, 14], ["C1", 16, 4], ["C1", 18, 8]]:
		var rb: Dictionary = Commands.build(cat, w, "F02", b[0], b[1], b[2], 0)
		ok("contract allows %s at %s (art: obstruction)" % [b[0], GridBasis.coord(b[1], b[2])], rb["ok"], rb["reasons"])
		w = rb["world"]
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

func open_main(name_: String, w: Dictionary, size: Vector2i, field: String) -> Array:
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
	m.fid = field  # driver-only field selection (product: always F01 until FT-06)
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
	eq(name_ + " view field", m.view.fid, field)
	var wt = m.view.get("_whole")
	records["mains"][name_] = {"field": field, "viewport": [size.x, size.y], "boot_ms": boot_ms, "boot_to_first_drawn_frame_ms": first_ms,
		"texture_mem_before_boot": tex0, "texture_mem_after_first_frame": Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED),
		"whole_loaded": wt != null, "whole_path": wt.resource_path if wt != null else "",
		"terrain_textures_loaded": m.view._tex.keys().filter(func(k): return k.contains("/terrain/")),
		"top_land_text": m.top_land.text}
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

func shot(sv: SubViewport, m, name_: String) -> void:
	m.view.queue_redraw()
	for i in 4: await process_frame
	await RenderingServer.frame_post_draw
	var rid := sv.get_viewport_rid()
	var img := sv.get_texture().get_image()
	var path := screens.path_join(name_ + ".png")
	ok("saved " + name_, img.save_png(path) == OK)
	var b = m.view.basis
	var cells := {}
	if m.view.fid == "F02":
		for c in ALIGN:
			cells[GridBasis.coord(c.x, c.y)] = r2a(b.cell_rect(c.x, c.y))
	var mr: Rect2i = m.view.map_rect()
	var whole := Rect2i(b.cell_pos(0, 0), b.map_size())
	var vis := mr.intersection(whole)
	records["shots"][name_] = {"field": m.view.fid, "size": [img.get_width(), img.get_height()],
		"view_rect": r2a(m.view.get_global_rect()), "map_rect": r2a(mr),
		"zoom_pct": b.zoom_pct(), "origin": [b.origin.x, b.origin.y], "map_size": [b.map_size().x, b.map_size().y],
		"map_visible_px": [vis.size.x, vis.size.y],
		"cell_size": [b.cell_size().x, b.cell_size().y], "align_cells_view_px": cells,
		"theme": m.view.art_theme, "build_mode": m.view.build_mode, "whole": m.view.get("_whole") != null,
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

func contract_probe(m, tag: String) -> void:
	var cw: Dictionary = m.session.world
	var rec := {}
	for k in PROBE:
		var c: Vector2i = PROBE[k]
		rec[k] = {"land": World.land(cat, cw, m.fid, c.x, c.y), "hover_idle": m._hover_text(c),
			"reasons_C1": Commands.placement_reasons(cat, cw, m.fid, "C1", c.x, c.y, 0)}
	m.input.begin_build("C1")
	for k in PROBE:
		rec[k]["hover_build"] = m._hover_text(PROBE[k])
	m.input.end_build()
	records["contract_" + tag] = rec

func whole_texture(m) -> void:
	var wt = m.view.get("_whole")
	var table = load(FIELD_ART)
	eq("F01 table entry unchanged", table.WHOLE.get("F01", ""), F01_PNG)
	eq("view field F02 (driver-set)", m.view.fid, "F02")
	eq("initial zoom 100", m.view.basis.zoom_pct(), 100)
	if side == "before":
		ok("before: no F02 table entry", not table.WHOLE.has("F02"))
		ok("before: no F02 whole texture (per-cell terrain)", wt == null)
		return
	eq("after: F02 table entry", table.WHOLE.get("F02", ""), SRC_PNG)
	eq("after: table has exactly F01, F02", table.WHOLE.keys(), ["F01", "F02"])
	ok("after: whole-field texture loaded", wt != null)
	if wt == null:
		return
	eq("after: loaded texture is the F02 PNG", wt.resource_path, SRC_PNG)
	var img: Image = wt.get_image()
	var reload: Array = []
	for i in 3:
		var t0 := Time.get_ticks_usec()
		var r = ResourceLoader.load(SRC_PNG, "", ResourceLoader.CACHE_MODE_IGNORE)
		reload.append((Time.get_ticks_usec() - t0) / 1000.0)
		ok("reload %d" % i, r != null)
	records["whole_texture"] = {"resource_path": wt.resource_path, "class": wt.get_class(), "size": [wt.get_width(), wt.get_height()],
		"image_format": img.get_format(), "mipmaps": img.has_mipmaps(), "mipmap_count": img.get_mipmap_count(),
		"data_bytes_with_mipmaps": img.get_data_size(), "reload_ms_cache_ignore": reload}
	eq("after: texture 2000x1200", [wt.get_width(), wt.get_height()], [2000, 1200])
	ok("after: mipmaps", img.has_mipmaps())
	eq("after: whole drawn rect = map rect at 100 %", m.view.basis.map_size(), Vector2i(1920, 1152))

func capture_side() -> void:
	records["texture_mem_at_start"] = Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)
	# A: F02 base world, 1280x720
	var a: Array = await open_main("base-1280", f02_base(), Vector2i(1280, 720), "F02")
	var sv: SubViewport = a[0]
	var m = a[1]
	whole_texture(m)
	contract_probe(m, "base")
	for pct in [75, 100, 125, 150]:
		set_zoom(m, pct)
		await shot(sv, m, "d%03d" % pct)
		await sweep(sv, m, "d%03d" % pct)
		set_zoom(m, pct)
		m.input.begin_build("C1")
		ok("build mode on", m.view.build_mode)
		await shot(sv, m, "d%03d-build" % pct)
		await sweep(sv, m, "d%03d-build" % pct)
		m.input.end_build()
		ok("build mode off", not m.view.build_mode)
	set_theme(m, "night")
	for pct in [75, 100, 125, 150]:
		set_zoom(m, pct)
		await shot(sv, m, "n%03d" % pct)
	set_zoom(m, 100)
	m.input.begin_build("C1")
	await shot(sv, m, "n100-build")
	m.input.end_build()
	sv.free()
	# B: F02 with E1/E2/E3 bought and devices on cells the art draws as rocks / yurts / tan hill
	a = await open_main("e-1280", f02_e_world(), Vector2i(1280, 720), "F02")
	sv = a[0]
	m = a[1]
	contract_probe(m, "e123")
	set_zoom(m, 100)
	await shot(sv, m, "e-d100")
	m.input.begin_build("C1")
	await shot(sv, m, "e-d100-build")
	m.input.end_build()
	set_theme(m, "night")
	set_zoom(m, 100)
	await shot(sv, m, "e-n100")
	sv.free()
	# C: F02 base world, 1920x1080
	a = await open_main("base-1920", f02_base(), Vector2i(1920, 1080), "F02")
	sv = a[0]
	m = a[1]
	for pct in [75, 100]:
		set_zoom(m, pct)
		await shot(sv, m, "fhd-d%03d" % pct)
	set_zoom(m, 75)
	m.input.begin_build("C1")
	await shot(sv, m, "fhd-d075-build")
	m.input.end_build()
	set_theme(m, "night")
	set_zoom(m, 75)
	await shot(sv, m, "fhd-n075")
	var mr: Rect2i = m.view.map_rect()
	var b = m.view.basis
	var whole := Rect2i(b.cell_pos(0, 0), b.map_size())
	records["fhd_075_fit"] = {"map_rect": r2a(mr), "map": r2a(whole), "visible": r2a(mr.intersection(whole)),
		"whole_map_inside": mr.encloses(whole)}
	ok("fhd 75 %: all 16 rows inside the map rect", whole.position.y >= mr.position.y and whole.end.y <= mr.end.y, [r2a(mr), r2a(whole)])
	sv.free()
	# D: F02 E world, 1920x1080 75 %
	a = await open_main("e-1920", f02_e_world(), Vector2i(1920, 1080), "F02")
	sv = a[0]
	m = a[1]
	set_zoom(m, 75)
	await shot(sv, m, "e-fhd-d075")
	m.input.begin_build("C1")
	await shot(sv, m, "e-fhd-d075-build")
	m.input.end_build()
	set_theme(m, "night")
	set_zoom(m, 75)
	await shot(sv, m, "e-fhd-n075")
	sv.free()
	# F: F01 regression (batch B changes nothing on F01): must be pixel-identical before/after
	a = await open_main("f01-1280", base(), Vector2i(1280, 720), "F01")
	sv = a[0]
	m = a[1]
	eq("F01 whole texture is batch A's", records["mains"]["f01-1280"]["whole_path"], F01_PNG)
	set_zoom(m, 100)
	await shot(sv, m, "f01-d100")
	sv.free()
	a = await open_main("f01-1920", base(), Vector2i(1920, 1080), "F01")
	sv = a[0]
	m = a[1]
	set_zoom(m, 75)
	await shot(sv, m, "f01-fhd-d075")
	m.input.begin_build("C1")
	await shot(sv, m, "f01-fhd-d075-build")
	m.input.end_build()
	set_theme(m, "night")
	set_zoom(m, 75)
	await shot(sv, m, "f01-fhd-n075")
	sv.free()

# ---- after only: comparison against the before run
func crop(img: Image, r: Rect2i) -> Image:
	var c := img.get_region(r)
	c.convert(Image.FORMAT_RGB8)
	return c

func align_check(img: Image, rec: Dictionary) -> void:
	var src := Image.load_from_file(ProjectSettings.globalize_path(SRC_PNG))
	src.convert(Image.FORMAT_RGB8)
	var vr: Array = rec["view_rect"]
	var mr := Rect2i(int(vr[0] + rec["map_rect"][0]), int(vr[1] + rec["map_rect"][1]), int(rec["map_rect"][2]), int(rec["map_rect"][3]))
	var rows := {}
	var skipped: Array = []
	for c in ALIGN:
		var name_ := GridBasis.coord(c.x, c.y)
		var cr: Array = rec["align_cells_view_px"][name_]
		var r := Rect2i(int(vr[0] + cr[0]), int(vr[1] + cr[1]), int(cr[2]), int(cr[3]))
		if not mr.encloses(r):
			skipped.append(name_)
			continue
		var got := crop(img, r)
		var row := {}
		for k in ["same", "right", "down"]:
			var o: Vector2i = {"same": Vector2i.ZERO, "right": Vector2i(1, 0) if c.x < 19 else Vector2i(-1, 0), "down": Vector2i(0, 1) if c.y < 15 else Vector2i(0, -1)}[k]
			var s := src.get_region(Rect2i((c.x + o.x) * 100, (c.y + o.y) * 75, 100, 75))
			s.resize(r.size.x, r.size.y, Image.INTERPOLATE_CUBIC)
			row[k] = got.compute_image_metrics(s, false)["root_mean_squared"]
		ok("aligned %s: same-cell RMS below both neighbours" % name_, row["same"] < row["right"] and row["same"] < row["down"], row)
		rows[name_] = row
	ok("alignment: at least 5 of %d cells fully in view" % ALIGN.size(), rows.size() >= 5, skipped)
	records["alignment_fhd_d075"] = {"method": "screenshot cell crop vs source PNG cell (100x75, cubic-resized to the drawn cell) RMS; neighbour cells as control",
		"cells": rows, "skipped_not_fully_in_view": skipped}

func compose() -> void:
	var bdir := compare
	var brec = JSON.parse_string(FileAccess.get_file_as_string(bdir.path_join("result.json")))
	ok("before result readable", brec != null)
	if brec == null:
		return
	var bshots: Dictionary = brec["records"]["shots"]
	var kb: Array = bshots.keys()
	var ka: Array = records["shots"].keys()
	kb.sort()
	ka.sort()
	eq("same shot list", kb, ka)
	for k in ["contract_base", "contract_e123"]:
		eq("contract unchanged: " + k, JSON.stringify(brec["records"][k]), JSON.stringify(JSON.parse_string(JSON.stringify(records[k]))))
	DirAccess.make_dir_recursive_absolute(out.get_base_dir().path_join("compare"))
	var diff := {}
	for name_ in records["shots"]:
		var ar: Dictionary = JSON.parse_string(JSON.stringify(records["shots"][name_]))
		var br: Dictionary = bshots.get(name_, {})
		for g in ["field", "size", "view_rect", "map_rect", "zoom_pct", "origin", "map_size", "theme", "build_mode"]:
			eq("%s same %s" % [name_, g], br.get(g), ar[g])
		var ia := Image.load_from_file(screens.path_join(name_ + ".png"))
		var ib := Image.load_from_file(bdir.path_join("screens").path_join(name_ + ".png"))
		ia.convert(Image.FORMAT_RGB8)
		ib.convert(Image.FORMAT_RGB8)
		if name_.begins_with("f01-"):
			var same := ia.get_data() == ib.get_data()
			ok("%s: F01 pixel-identical before/after" % name_, same)
			diff[name_] = {"pixel_identical": same, "png_sha256_equal": ar["png_sha256"] == br.get("png_sha256")}
			continue
		var w := ia.get_width()
		var h := ia.get_height()
		var v := Rect2i(int(ar["view_rect"][0]), int(ar["view_rect"][1]), int(ar["view_rect"][2]), int(ar["view_rect"][3]))
		var outside := [Rect2i(0, 0, w, v.position.y), Rect2i(0, v.end.y, w, h - v.end.y),
			Rect2i(0, v.position.y, v.position.x, v.size.y), Rect2i(v.end.x, v.position.y, w - v.end.x, v.size.y)]
		var same_out := true
		for r in outside:
			if r.size.x > 0 and r.size.y > 0 and ia.get_region(r).get_data() != ib.get_region(r).get_data():
				same_out = false
		ok("%s: pixels outside the map view identical" % name_, same_out)
		var inside := crop(ia, v).compute_image_metrics(crop(ib, v), false)
		var changed := 0
		var total := 0
		for y in range(v.position.y, v.end.y, 4):
			for x in range(v.position.x, v.end.x, 4):
				total += 1
				if ia.get_pixel(x, y) != ib.get_pixel(x, y): changed += 1
		ok("%s: map view changed" % name_, changed > 0)
		diff[name_] = {"outside_view_identical": same_out, "view_rect": ar["view_rect"],
			"view_rms": inside["root_mean_squared"], "view_mean_abs": inside["mean"],
			"view_changed_fraction_stride4": float(changed) / total}
		if name_ == "fhd-d075":
			align_check(ia, ar)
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
	var labels := ["改前 HEAD b450918 · F02 B01 v004 逐格地形（蓝色为合同河道）· " + name_,
		"改后 批B · F02 v009 整图（占格仍按 FT-01 合同；驱动视图，玩家要等 FT-06）· " + name_]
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
	f.store_string(JSON.stringify({"runner": "artB_shots.gd", "side": side, "checks": results.size(), "failures": fails,
		"records": records, "results": results}, "  "))
	f.close()
	print("ARTB %s checks=%d failures=%d" % [side, results.size(), fails])
	quit(0 if fails == 0 else 1)
