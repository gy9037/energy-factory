extends SceneTree
## FT09 art batch D evidence driver (not product code). Same channel as batches A-C
## (ft09/run-20261017T212338Z-artC/drivers/artC_shots.gd): windowed pinned editor engine on a source snapshot,
## --path <source-before|source-after> --script <this file>; the real formal_main inside 1280x720 / 1920x1080
## SubViewports, clocks controlled, main loop not processed (operating seconds only by explicit step()), no input
## events. F01 only. Decorative motion frozen for the captures: view/panel reduced_motion and wind frame 0 (the
## after view's live rotor then shows each G1 at its pose offset = the v004 still pose); before has no motion.
##   --side=before|after   before = HEAD 3874d88 (v004 state icons, C_SEL footprint outline, hover cell rect,
##                         G1 single image); after = + batch-D overlay (B04: 22 px badges, ground outlines,
##                         G1 rotorless body + rotor frame, field-pause banner, panel state rows)
##   --ref=<dir>           eight B04 package previews (1x canvas PNGs from the delivery ZIP; raster reference only)
##   --compare=<dir>       (after only) the before run's directory: contract/hit equality, building art and
##                         placement equality, masked pixel identity per shot, labelled before|after composites.
## Fixtures (driver-only, World.validate must accept them): base() (ft05_runner); state world = ft09_b04_runner
## state_world() (CHAIN + EXTRA, every node researched, coins raised; #9 S1 half full, #10 heat-broken + switched
## off, #11 normal-expired under a 5 s normal repair, #12 normal-expired) after one controlled operating second
## (so S1 has a published delta); the same world with the field paused (+ auto-maintenance) after one more
## second; crowd = 16 expired G1 r90 (ft09_b04_runner).
## Pixel rule (after vs before, per shot): pixels outside the union of the change masks must be identical:
##   every G1 sprite rect (+ after rotor rect); before status icon rects; after badge group rects (+ selection arc
##   room); the selected device's sprite rect + footprint (before outline width 4); the hovered building's sprite
##   rect + hover cell (after draws its outline instead of the cell rect); the field-pause banner; the selection
##   panel when a device is selected. All masks grown 2 px. Inside, badge/icon, selection, hover-outline and
##   banner masks must change, and the panel mask when after shows state rows.
const Catalog = preload("res://src/formal/content/catalog.gd")
const World = preload("res://src/formal/model/world.gd")
const Commands = preload("res://src/formal/model/commands.gd")
const Store = preload("res://src/formal/save/world_store.gd")
const Main = preload("res://src/formal/formal_main.gd")
const GridBasis = preload("res://src/formal/ui/grid_basis.gd")

const B04 := "res://src/formal/ui/art_b04.gd"
const B04_DIR := "res://assets/formal/art-b04/"
const ZOOM_DIR := {75: -1, 100: 0, 125: 1, 150: 2}
const CHAIN := [["G1",2,2],["C1",3,3],["N1",4,2],["N2",6,2],["N3",7,2],["N4",4,5],["U1",6,5],["R1",7,5]]
const EXTRA := [["S1",2,5],["G1",9,2],["G1",2,7],["G1",9,6],["G1",6,6]]
const HOVER_DEV := Vector2i(2, 3)  # G1 #1
const HOVER_EMPTY := Vector2i(5, 8)
const PROBE_N := 12
const PROBE_KINDS := ["G1", "S1", "C1", "N1"]
const REFS := ["common/badge-heat-broken-day", "common/badge-paused-night", "wind-body/g1-r0-day-rotorless",
	"motion/wind-rotor-day-00", "motion/storage-charge-day-00", "motion/repair-progress-day-03",
	"overlays/g1-r0-day-selected", "overlays/s1-r0-day-hover-v005-proposal"]
const SHIFTS_SMALL := [[0, 0], [2, 0], [-2, 0], [0, 2], [0, -2], [4, 4], [-4, -4]]
const SHIFTS_VIEWBOX := [[12, 30], [-12, -30], [6, 15], [-6, -15]]
const COVER_TOL := 0.15

var cat
var AB = null
var side := ""
var scratch := ""
var out := ""
var screens := ""
var compare := ""
var ref_dir := ""
var results: Array = []
var records := {"shots": {}, "sweeps": {}, "mains": {}, "contract": {}, "hit": {}}
var wall := 1780000000000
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

func a2r(a: Array) -> Rect2: return Rect2(a[0], a[1], a[2], a[3])

func stats(a: Array) -> Dictionary:
	if a.is_empty(): return {}
	var s := a.duplicate()
	s.sort()
	var sum := 0.0
	for v in s: sum += v
	return {"n": s.size(), "min": s[0], "mean": sum / s.size(), "p95": s[int(floor(0.95 * (s.size() - 1)))], "max": s[-1]}

# ---- fixtures
func base() -> Dictionary:
	var w := World.new_world(cat, wall)
	for b in CHAIN:
		w = Commands.build(cat, w, "F01", b[0], b[1], b[2], 0)["world"]
	return w

func world_of(list: Array) -> Dictionary:
	var w := World.new_world(cat, wall)
	w["researched"] = cat.node_order.duplicate()
	w["coins_uC"] = str(1000000 * 1000000)
	for b in list:
		var r: Dictionary = Commands.build(cat, w, "F01", b[0], b[1], b[2], b[3] if b.size() > 3 else 0)
		ok("fixture build %s" % [b], r["ok"], r.get("reasons"))
		w = r["world"]
	return w

func expire(w: Dictionary, id: int, thermal: bool) -> void:
	var d := World.device(w, id)
	d["life_ms"] = 0
	d["status"] = "heat_broken" if thermal else "normal_expired"
	d["heat_mH"] = 200000 if thermal else 0
	d["expired_t"] = w["t"]

func state_world() -> Dictionary:
	var w := world_of(CHAIN + EXTRA)
	World.device(w, 9)["stock_mE"] = 300000
	expire(w, 10, true)
	World.device(w, 10)["gen_on"] = false
	expire(w, 11, false)
	var q := Commands.repair_quote(cat, World.device(w, 11))
	World.device(w, 11)["repair"] = {"kind": "normal", "end_t": w["t"] + q["dur_s"], "paid_C": q["fee_C"]}
	expire(w, 12, false)
	return w

func crowd_world() -> Dictionary:
	var crowd: Array = []
	for y in range(2, 10):
		crowd.append(["G1", 2, y, 1])
		crowd.append(["G1", 6, y, 1])
	var w := world_of(crowd)
	for d in w["devices"]:
		expire(w, d["id"], d["id"] % 3 == 0)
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
	# Freeze decorative motion (properties exist only after; set() is a no-op before).
	m.view.set("reduced_motion", true)
	m.panel.set("reduced_motion", true)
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
	if side == "after":
		ok(name_ + " live map view (rotor may turn)", m.view.get("live_motion") == true)
	records["mains"][name_] = {"viewport": [size.x, size.y], "devices": m.session.world["devices"].size(), "boot_ms": boot_ms,
		"boot_to_first_drawn_frame_ms": first_ms, "texture_mem_before_boot": tex0,
		"texture_mem_after_first_frame": Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED),
		"b04_textures_loaded": m.view._tex.keys().filter(func(k): return k.begins_with(B04_DIR)).size()}
	return [sv, m]

## One operating second on the controlled clocks (same on both sides: the batch changes no model code).
func step(m) -> void:
	wall += 1000
	mono += 1000000
	m._process(0)

func set_zoom(m, pct: int) -> void:
	m.view._user_view = false
	m.view._fit()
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

func fp_rect(v, d: Dictionary) -> Rect2:
	var r := Rect2()
	var first := true
	for c in World.placed_cells(cat, d["kind"], d["x"], d["y"], d["rot"]):
		var cr := Rect2(v.basis.cell_rect(c.x, c.y))
		r = cr if first else r.merge(cr)
		first = false
	return r

## What the view draws per device, as it resolves it (side-specific API only through the untyped view).
func draw_rec(m) -> Dictionary:
	var v = m.view
	var w: Dictionary = m.session.world
	var fr := World.field_rec(w, v.fid)
	var devs := {}
	for d in w["devices"]:
		if d["field"] != v.fid:
			continue
		var k: String = d["kind"]
		var sr: Rect2 = v.sprite_rect(k, d["x"], d["y"], d["rot"])
		var e := {"id": d["id"], "kind": k, "rot": d["rot"], "texture": v.building_art(k, d["rot"]).resource_path,
			"sprite_rect": r2a(sr), "footprint_rect": r2a(fp_rect(v, d))}
		if v.has_method("status_rect"):
			e["status_icon"] = v.call("status_icon", d)
			e["status_rect"] = r2a(v.status_rect(k, d["x"], d["y"], d["rot"]))
		if v.has_method("status_modes"):
			e["modes"] = v.call("status_modes", d)
			var bc: Vector2 = v.badge_center(k, d["x"], d["y"], d["rot"])
			e["badge_center"] = [bc.x, bc.y]
		if k == "G1" and v.has_method("rotor_rect"):
			var ri: int = v.rotor_index(d, fr)
			e["body"] = AB.ROTOR[v.rotor_key(d["rot"])][0]
			e["rotor_frame"] = AB.rotor_frame(v.art_theme, ri)
			e["rotor_index"] = ri
			e["rotor_rect"] = r2a(v.rotor_rect(d["rot"], sr))
		devs["#%d %s r%d %s" % [d["id"], k, d["rot"] * 90, GridBasis.coord(d["x"], d["y"])]] = e
	return devs

## Rows around the map (their heights set the view rect): rect and text of each.
func bars(m) -> Dictionary:
	var outd := {}
	for c in [m.find_child("TopBar", true, false), m.operating_feedback, m.find_child("HaltBar", true, false),
			m.find_child("ReadOnlyBar", true, false), m.find_child("StatusBar", true, false), m.hover_label, m.notice_label]:
		if c != null:
			outd[str(c.name)] = {"rect": r2a(c.get_global_rect()), "visible": c.visible, "text": c.text if c is Label else ""}
	return outd

func shot(sv: SubViewport, m, name_: String) -> void:
	m.view.queue_redraw()
	for i in 4: await process_frame
	await RenderingServer.frame_post_draw
	var rid := sv.get_viewport_rid()
	var img := sv.get_texture().get_image()
	var path := screens.path_join(name_ + ".png")
	ok("saved " + name_, img.save_png(path) == OK)
	var v = m.view
	var b = v.basis
	var rec := {"size": [img.get_width(), img.get_height()],
		"view_rect": r2a(v.get_global_rect()), "map_rect": r2a(v.map_rect()), "panel_rect": r2a(m.panel.get_global_rect()),
		"zoom_pct": b.zoom_pct(), "origin": [b.origin.x, b.origin.y], "art_scale": v.art_scale(),
		"theme": v.art_theme, "build_mode": v.build_mode, "hover": [v.hover.x, v.hover.y], "selected": v.selected,
		"hover_cell_rect": r2a(Rect2(b.cell_rect(v.hover.x, v.hover.y))) if v.hover != GridBasis.NONE else null,
		"field_paused": World.field_rec(m.session.world, v.fid)["paused"], "draw": draw_rec(m),
		"panel_title_and_body": m.panel.body.text,
		"bars": bars(m),
		"draw_calls_in_frame": Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
		"canvas_draw_calls_viewport": canvas_calls(sv),
		"texture_mem_used": Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED),
		"viewport_render_cpu_ms": RenderingServer.viewport_get_measured_render_time_cpu(rid),
		"viewport_render_gpu_ms": RenderingServer.viewport_get_measured_render_time_gpu(rid),
		"png_sha256": FileAccess.get_sha256(path)}
	if side == "after":
		var gs: Array = []
		for g in v.status_groups():
			gs.append({"ids": g["ids"], "mode": g["mode"], "n": g["n"], "text": g["text"], "badge": r2a(g["badge"]),
				"chip": r2a(g["chip"]), "rect": r2a(g["rect"]), "badge_texture": AB.badge(g["mode"], v.art_theme)})
		rec["groups"] = gs
		rec["map_level"] = v.map_level
		rec["hover_device"] = v.hover_device()
		rec["wind_frame"] = v.wind_frame
		rec["banner_rect"] = null
		if rec["field_paused"]:
			var txt: String = v.get_script().get_script_constant_map()["FIELD_PAUSED_TEXT"]
			rec["banner_rect"] = r2a(v.banner_rect(v.get_theme_default_font(), txt))
			rec["banner_text"] = txt
		var rows: Array = []
		for r in m.get("_panel_rows"):
			rows.append({"text": r["text"], "icons": r["icons"], "size": [r["size"].x, r["size"].y]})
		rec["panel_rows"] = rows
		rec["panel_states_visible"] = m.panel.states.visible
	records["shots"][name_] = rec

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
		"frame_interval_ms": stats(frame_ms), "viewport_render_cpu_plus_gpu_ms": stats(render_ms),
		"draw_calls_in_frame": stats(calls)}

## Contract probe (must be identical before/after): occupancy, per-cell occupant / hover text (idle and in build
## mode), placement reasons, cell hits at fixed view points. After only: each badge centre hits its cell
## (badges never take clicks).
func contract_probe(m, tag: String) -> void:
	set_zoom(m, 100)
	var w: Dictionary = m.session.world
	var v = m.view
	var b = v.basis
	var cells := {}
	var reasons := {}
	for y in PROBE_N:
		for x in PROBE_N:
			var c := Vector2i(x, y)
			var key := GridBasis.coord(x, y)
			cells[key] = {"occ_view": v.occ_at(c), "occ_main": m.h_occupant(c), "occ_model": World.occupant(cat, w, m.fid, x, y),
				"land": World.land(cat, w, m.fid, x, y)["state"], "hover_idle": m._hover_text(c)}
			ok("%s %s occupant view = model" % [tag, key], v.occ_at(c) == World.occupant(cat, w, m.fid, x, y))
			for k in PROBE_KINDS:
				for r in 4:
					reasons["%s %s r%d" % [key, k, r * 90]] = Commands.placement_reasons(cat, w, m.fid, k, x, y, r)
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
	records["contract"][tag] = {"occupancy": Array(World.occupancy(cat, w, m.fid)), "cells": cells,
		"placement_reasons_sha256": JSON.stringify(reasons).sha256_text(), "placement_reasons_n": reasons.size()}
	records["hit"][tag] = {"zoom_pct": b.zoom_pct(), "origin": [b.origin.x, b.origin.y], "points": hits}
	if side == "after":
		var bh := {}
		for g in v.status_groups():
			var c: Vector2 = g["center"]
			var hc: Vector2i = m.h_cell_at(c)
			var raw: Vector2i = b.cell_at(c)
			bh[str(g["ids"])] = {"center": [c.x, c.y], "hit": [hc.x, hc.y], "occupant": m.h_occupant(hc)}
			ok("%s badge %s: the click under it hits the cell (occupant from the model)" % [tag, g["ids"]],
				hc == raw and m.h_occupant(hc) == World.occupant(cat, w, m.fid, hc.x, hc.y), bh[str(g["ids"])])
		records["badge_hits_after"] = records.get("badge_hits_after", {})
		records["badge_hits_after"][tag] = bh

# ---- raster rule (after only): eight B04 package previews vs the imported textures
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

func cover(img: Image) -> int:
	var src: Image = img.duplicate()
	src.convert(Image.FORMAT_RGBA8)
	var data := src.get_data()
	var n := 0
	for i in range(3, data.size(), 4):
		if data[i] >= 128: n += 1
	return n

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
	var rec := {}
	for r in REFS:
		var refp := ref_dir.path_join(r.replace("/", "__") + ".png")
		var raw := Image.load_from_file(refp)
		ok("reference %s readable" % r, raw != null and not raw.is_empty(), refp)
		if raw == null or raw.is_empty():
			continue
		var cw := raw.get_width()
		var ch := raw.get_height()
		var tp: String = B04_DIR + r + ".svg"
		var tex: Texture2D = load(tp)
		eq("B04 %s texture is 2x the preview canvas (svg/scale 2.0)" % r, [tex.get_width(), tex.get_height()], [cw * 2, ch * 2])
		var timg: Image = tex.get_image()
		ok("B04 %s mipmaps" % r, timg.has_mipmaps())
		var ref := on_grey(raw)
		var row := {"texture": tp, "texture_size": [tex.get_width(), tex.get_height()], "mipmaps": timg.has_mipmaps(),
			"reference": "reference/" + r.replace("/", "__") + ".png", "reference_sha256": FileAccess.get_sha256(refp),
			"canvas_1x": [cw, ch], "background": "50% grey"}
		var cov_r := cover(raw)
		var cov_t := cover(tex_rgba_1x(tex, cw, ch))
		ok("B04 %s not blank: opaque pixels (alpha >= 128, 1x) within %d%% of the preview" % [r, int(COVER_TOL * 100)],
			cov_r > 0 and absf(float(cov_t) / cov_r - 1.0) <= COVER_TOL, [cov_t, cov_r])
		var empty := Image.create(cw, ch, false, Image.FORMAT_RGB8)
		empty.fill(Color(0.5, 0.5, 0.5, 1.0))
		var rms_empty: float = empty.compute_image_metrics(ref, false)["root_mean_squared"]
		row["opaque_px_1x"] = {"texture": cov_t, "preview": cov_r}
		row["rms_empty_texture"] = rms_empty
		var shifts_all: Array = SHIFTS_SMALL.duplicate()
		if cw >= 100 and ch >= 100:
			shifts_all.append_array(SHIFTS_VIEWBOX)
		var cands := {"image_resize_lanczos": on_grey(tex_rgba_1x(tex, cw, ch)), "viewport_draw_1x": await draw_1x(tex, cw, ch)}
		for how in cands:
			var shifts := {}
			var best := ""
			var best_v := INF
			var other := INF
			for sh in shifts_all:
				var val := shift_rms(ref, cands[how], sh[0], sh[1])
				shifts["%d,%d" % [sh[0], sh[1]]] = val
				if sh != [0, 0]: other = minf(other, val)
				if val < best_v:
					best_v = val
					best = "%d,%d" % [sh[0], sh[1]]
			eq("raster %s %s: best match at shift 0,0" % [r, how], best, "0,0")
			ok("raster %s %s: 0,0 strictly better than every other shift" % [r, how], shifts["0,0"] < other, [shifts["0,0"], other])
			ok("raster %s %s: 0,0 RMS below half of the empty-texture RMS" % [r, how], shifts["0,0"] < 0.5 * rms_empty,
				[shifts["0,0"], rms_empty])
			row[how] = {"rms_by_shift": shifts, "best_shift": best}
		rec[r] = row
	records["raster"] = {"method": "package preview (1x canvas RGBA) and the imported B04 texture, both over 50% grey; " +
		"texture reduced to 1x by Image.resize (Lanczos) and by a 1x TextureRect draw with LINEAR_WITH_MIPMAPS; RMS at " +
		"shifts 0,0 / +-2 / +-4 (and the viewBox origin 12,30 and its half where the canvas is >= 100 px both ways); best " +
		"must be 0,0 and strictly below every other shift; non-blank: opaque-pixel count within %d%% of the preview and " % int(COVER_TOL * 100) +
		"0,0 RMS below half of an empty texture's", "files": rec}

func hover_shot(sv: SubViewport, m, c: Vector2i, name_: String) -> void:
	m.view._set_hover(c)
	eq(name_ + " hover cell", m.view.hover, c)
	await shot(sv, m, name_)
	m.view._set_hover(GridBasis.NONE)

func select_shot(sv: SubViewport, m, id: int, name_: String) -> void:
	m.h_select(id)
	eq(name_ + " selected", m.view.selected, id)
	await shot(sv, m, name_)
	m.h_select(0)

func wind(m, i: int) -> void:
	if m.view.has_method("set_wind_frame"):
		m.view.set_wind_frame(i)

func capture_side() -> void:
	records["texture_mem_at_start"] = Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)
	# A: base world (ft05 fixture, every device healthy), 1280x720
	var a: Array = await open_main("base-1280", base(), Vector2i(1280, 720))
	var sv: SubViewport = a[0]
	var m = a[1]
	contract_probe(m, "base")
	set_zoom(m, 100)
	wind(m, 0)
	await shot(sv, m, "base-d100")
	wind(m, 3)
	await shot(sv, m, "base-d100-wind3")
	wind(m, 0)
	sv.free()
	if side == "after":
		await raster_check()
	# B: state world after one operating second, 1280x720
	a = await open_main("state-1280", state_world(), Vector2i(1280, 720))
	sv = a[0]
	m = a[1]
	step(m)
	eq("state world: one operating second published", m.session.last_step.get("t", -2) + 1, m.session.world["t"])
	wind(m, 0)
	contract_probe(m, "state")
	for pct in [75, 100, 150]:
		set_zoom(m, pct)
		await shot(sv, m, "st-d%03d" % pct)
	await sweep(sv, m, "st-d150")
	set_zoom(m, 100)
	for id in [10, 11, 9]:
		await select_shot(sv, m, id, "st-d100-sel%d" % id)
	await hover_shot(sv, m, HOVER_DEV, "st-d100-hover1")
	await hover_shot(sv, m, HOVER_EMPTY, "st-d100-hover-empty")
	set_zoom(m, 75)
	await sweep(sv, m, "st-d075")
	set_theme(m, "night")
	set_zoom(m, 100)
	await shot(sv, m, "st-n100")
	await select_shot(sv, m, 10, "st-n100-sel10")
	set_theme(m, "day")
	# Field pause (+ auto-maintenance) through the session, then one more operating second.
	ok("field pause", m.session.submit("paused", ["F01", true])["ok"])
	ok("auto maintenance on", m.session.submit("auto_maint", ["F01", true])["ok"])
	step(m)
	ok("field F01 paused", World.field_rec(m.session.world, "F01")["paused"])
	set_zoom(m, 100)
	await shot(sv, m, "fp-d100")
	await select_shot(sv, m, 12, "fp-d100-sel12")
	sv.free()
	# C: state world, 1920x1080
	a = await open_main("state-1920", state_world(), Vector2i(1920, 1080))
	sv = a[0]
	m = a[1]
	step(m)
	wind(m, 0)
	set_zoom(m, 75)
	await shot(sv, m, "st-fhd-d075")
	await sweep(sv, m, "st-fhd-d075")
	sv.free()
	# D: crowd (16 expired G1 r90), 1280x720
	a = await open_main("crowd-1280", crowd_world(), Vector2i(1280, 720))
	sv = a[0]
	m = a[1]
	contract_probe(m, "crowd")
	set_zoom(m, 75)
	await shot(sv, m, "crowd-d075")
	await sweep(sv, m, "crowd-d075")
	set_zoom(m, 100)
	await shot(sv, m, "crowd-d100")
	sv.free()

# ---- after only: comparison against the before run
func mask_of(r: Rect2, vr: Array, grow: float) -> Rect2i:
	var x0 := int(floor(vr[0] + r.position.x - grow))
	var y0 := int(floor(vr[1] + r.position.y - grow))
	var x1 := int(ceil(vr[0] + r.end.x + grow))
	var y1 := int(ceil(vr[1] + r.end.y + grow))
	return Rect2i(x0, y0, x1 - x0, y1 - y0)

func changed_px(ia: Image, ib: Image, r: Rect2i) -> int:
	var n := 0
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			if ia.get_pixel(x, y) != ib.get_pixel(x, y): n += 1
	return n

func crop_rms(ia: Image, ib: Image, r: Rect2i) -> float:
	return ia.get_region(r).compute_image_metrics(ib.get_region(r), false)["root_mean_squared"]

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
	DirAccess.make_dir_recursive_absolute(out.get_base_dir().path_join("compare"))
	var diff := {}
	for name_ in ka:
		var ar: Dictionary = JSON.parse_string(JSON.stringify(records["shots"][name_]))
		var br: Dictionary = bshots.get(name_, {})
		for g in ["size", "view_rect", "map_rect", "zoom_pct", "origin", "art_scale", "theme", "build_mode", "hover", "selected",
				"hover_cell_rect", "field_paused", "panel_title_and_body"]:
			eq("%s same %s" % [name_, g], br.get(g), ar[g])
		var ad: Dictionary = ar["draw"]
		var bd: Dictionary = br.get("draw", {})
		var dk: Array = ad.keys()
		var bk: Array = bd.keys()
		dk.sort()
		bk.sort()
		eq(name_ + " same drawn devices", bk, dk)
		var vr: Array = ar["view_rect"]
		var masks := {}
		var must := {}
		var flagged_b: Array = []
		var flagged_a: Array = []
		# Badges whose centre lies outside the map rect are not drawn (the before icon there is clipped too).
		var visible_a: Array = []
		var mrl := a2r(ar["map_rect"])
		for key in dk:
			if not bd.has(key):
				continue
			var A: Dictionary = ad[key]
			var Bd: Dictionary = bd[key]
			eq("%s %s building texture unchanged" % [name_, key], A["texture"], Bd["texture"])
			eq("%s %s sprite rect / footprint unchanged" % [name_, key], [A["sprite_rect"], A["footprint_rect"]], [Bd["sprite_rect"], Bd["footprint_rect"]])
			ok("%s %s before has a HEAD status icon rect, after none" % [name_, key], Bd.has("status_rect") and not A.has("status_rect"))
			if Bd.get("status_icon", "") != "":
				flagged_b.append(int(A["id"]))
				masks["icon " + key] = mask_of(a2r(Bd["status_rect"]), vr, 2)
				must["icon " + key] = a2r(Bd["status_rect"]).intersects(mrl)
			if not (A.get("modes", []) as Array).is_empty():
				flagged_a.append(int(A["id"]))
				if mrl.has_point(Vector2(A["badge_center"][0], A["badge_center"][1])):
					visible_a.append(int(A["id"]))
			if A["kind"] == "G1":
				ok("%s %s G1 = rotorless body + rotor frame" % [name_, key], A.has("body") and A.has("rotor_rect"))
				masks["G1 " + key] = mask_of(a2r(A["sprite_rect"]).merge(a2r(A["rotor_rect"])), vr, 2)
			if int(A["id"]) == int(ar["selected"]):
				masks["selected " + key] = mask_of(a2r(A["sprite_rect"]).merge(a2r(A["footprint_rect"]).grow(4)), vr, 2)
				must["selected " + key] = true
			if int(A["id"]) == int(ar["hover_device"]):
				masks["hover " + key] = mask_of(a2r(A["sprite_rect"]).merge(a2r(ar["hover_cell_rect"]).grow(1)), vr, 2)
				must["hover " + key] = true
		flagged_b.sort()
		flagged_a.sort()
		visible_a.sort()
		eq(name_ + " same devices flagged (HEAD icon before, B04 conditions after)", flagged_a, flagged_b)
		var gids: Array = []
		for g in ar["groups"]:
			for i in g["ids"]:
				gids.append(int(i))
			var gk := "badge " + str(g["ids"])
			masks[gk] = mask_of(a2r(g["rect"]).merge(a2r(g["badge"]).grow(6)), vr, 2)
			must[gk] = true
		gids.sort()
		eq(name_ + " each flagged device with its badge centre in the map rect has exactly one badge (healthy none)", gids, visible_a)
		if ar["banner_rect"] != null:
			masks["banner"] = mask_of(a2r(ar["banner_rect"]), vr, 2)
			must["banner"] = true
		if int(ar["selected"]) != 0:
			masks["panel"] = mask_of(a2r(ar["panel_rect"]).merge(a2r(br["panel_rect"])), [0, 0], 2)
			must["panel"] = not (ar["panel_rows"] as Array).is_empty()
		else:
			eq(name_ + " no selection: panel rect unchanged", ar["panel_rect"], br["panel_rect"])
		var ia := Image.load_from_file(screens.path_join(name_ + ".png"))
		var ib := Image.load_from_file(bdir.path_join("screens").path_join(name_ + ".png"))
		ia.convert(Image.FORMAT_RGB8)
		ib.convert(Image.FORMAT_RGB8)
		var full := Rect2i(Vector2i.ZERO, ia.get_size())
		var ma: Image = ia.duplicate()
		var mb: Image = ib.duplicate()
		for key in masks:
			var r: Rect2i = masks[key].intersection(full)
			ma.fill_rect(r, Color(1, 0, 1))
			mb.fill_rect(r, Color(1, 0, 1))
		var same_out := ma.get_data() == mb.get_data()
		var outside := 0
		if not same_out:
			outside = changed_px(ma, mb, full)
		ok("%s: pixels outside the change masks (+2 px) identical" % name_, same_out, [outside, masks.keys()])
		var per := {}
		for key in masks:
			var r: Rect2i = masks[key].intersection(full)
			var n := changed_px(ia, ib, r)
			per[key] = {"rect_px": [r.position.x, r.position.y, r.size.x, r.size.y], "changed_px": n, "area_px": r.get_area(),
				"must_change": must.get(key, false)}
			if must.get(key, false):
				ok("%s %s: pixels changed inside its mask" % [name_, key], n > 0)
		diff[name_] = {"outside_masks_identical": same_out, "outside_changed_px": outside, "masks": per,
			"flagged": flagged_a, "flagged_badge_in_map_rect": visible_a,
			"png_sha256_equal": ar["png_sha256"] == br.get("png_sha256")}
		await composite(name_, ib, ia)
	# Rotor pose: the healthy G1 #1 at wind frame 0 (pose offset 0) is closer to the v004 still than at frame 3.
	var pa := Image.load_from_file(screens.path_join("base-d100.png"))
	var p3 := Image.load_from_file(screens.path_join("base-d100-wind3.png"))
	var pb := Image.load_from_file(bdir.path_join("screens").path_join("base-d100.png"))
	for im in [pa, p3, pb]: im.convert(Image.FORMAT_RGB8)
	var g1: Dictionary = {}
	for e in records["shots"]["base-d100"]["draw"].values():
		if e["id"] == 1:
			g1 = e
	eq("base world #1 is a healthy G1 r0", [g1.get("kind"), g1.get("rot"), g1.get("modes")], ["G1", 0, []])
	var r0 := mask_of(a2r(g1["sprite_rect"]), records["shots"]["base-d100"]["view_rect"], 0).intersection(Rect2i(Vector2i.ZERO, pa.get_size()))
	var e0 := crop_rms(pa, pb, r0)
	var e3 := crop_rms(p3, pb, r0)
	ok("G1 #1 rotor at its pose offset reproduces the v004 still better than frame +3", e0 < e3, [e0, e3])
	ok("G1 #1 frame 3 differs from frame 0 (the rotor frame really changes)", changed_px(pa, p3, r0) > 0)
	records["rotor_pose_control"] = {"region_px": [r0.position.x, r0.position.y, r0.size.x, r0.size.y],
		"rms_frame0_vs_v004": e0, "rms_frame3_vs_v004": e3, "changed_px_frame0_vs_v004": changed_px(pa, pb, r0)}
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
	var labels := ["改前 HEAD 3874d88 · v004 状态图标/蓝框选中/格框悬停/G1 单图 · " + name_,
		"改后 批D · B04 v004 状态层（22px 角标/地面描边/G1 转子/暂停横幅/面板状态行）· " + name_]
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
		lb.add_theme_font_size_override("font_size", 16)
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
	eq("art_b04.gd present only after", ResourceLoader.exists(B04), side == "after")
	if side == "after":
		AB = load(B04)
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
	f.store_string(JSON.stringify({"runner": "artD_shots.gd", "side": side, "checks": results.size(), "failures": fails,
		"records": records, "results": results}, "  "))
	f.close()
	print("ARTD %s checks=%d failures=%d" % [side, results.size(), fails])
	quit(0 if fails == 0 else 1)
