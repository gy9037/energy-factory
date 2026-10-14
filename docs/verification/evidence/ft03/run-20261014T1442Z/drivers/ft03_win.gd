extends SceneTree
## FT-03 windowed matrix (kickoff checklist §9; coordinator authorisation 2026-10-14 "窗口矩阵：授权补跑").
## Tier T2: the exported pck (--main-pack) + the same-version Godot 4.7.2 editor engine, ONE real macOS
## window (no --headless), the real formal_main.tscn from the pck, real session / store on the guard's
## verification dir (layout preset written there first by ft03run.sh PRESET=layout).
## Input is synthetic: InputEvents pushed into the real window's root Viewport (push_input), not OS-level
## and not a human (R-18). Real OS input that reaches the window during the run is counted per cell
## (Window.window_input is emitted only for events coming from the OS, never for push_input).
## Cells: 1280x720 and 1920x1080 window x UI scale 100/125/150 %, in one process (one window, resized).
## Per cell a fresh FormalMain is mounted with --ui-scale=<pct> on the same verification dir, then:
##  1 geometry: OS window size and root viewport = requested, view position / size, header strips,
##    HUD minimum size, initial view (same rule as tests/formal/ft03_ui_runner.gd);
##  2 screenshot "init" and two measurements ON THAT SCREENSHOT:
##    - header labels: ink centroid of every fully visible column / row label (coverage-weighted
##      luminance above the strip colour) vs the cell centre from gridBasis, within 2 px;
##    - land cells: for free land cells whose left and top neighbours are free land too, the centre
##      pixel is the land colour and the grid line is found within 1 px of the gridBasis left / top edge;
##  3 hit: pointer motion over a lattice of view points -> view hover = gridBasis cell (NONE over the
##    header strips) and the status bar names that cell; left click on every fully visible device
##    selects it (screenshot "select"), on empty land clears the selection, on the header does nothing;
##  4 zoom / pan: wheel up at a map point (pivot within 0.5 px, else the clamp moved it: clamp rule),
##    screenshot "zoom"; middle drag (origin = clamp(origin + drag)), screenshot "pan"; a far drag to
##    the field corner (at most one empty cell / centred), screenshot "edge"; drag back, wheel down;
##  5 move preview: press a device, hold >= 450 ms on the product clock (Time.get_ticks_msec), drag 8 px -> MOVE_PREVIEW,
##    drag to a cell two steps away -> preview there, screenshot "move", Esc -> cancelled, release;
##  6 world-1.json sha256 unchanged (no command was committed).
## Writes only <vdir>/win/ (PNG screenshots + win_result.json). Exit 0 only if every check passed.
## ++ --dry-headless: driver pre-flight under --headless (no OS window, no real screenshots); skips the
## OS window size check. Pre-flight output is not evidence of the matrix.

const World = preload("res://src/formal/model/world.gd")
const GridBasis = preload("res://src/formal/ui/grid_basis.gd")

const WINDOWS := [Vector2i(1280, 720), Vector2i(1920, 1080)]
const SCALES := [100, 125, 150]
const C_HDR := Color("#1d2125")
const C_HDR_TXT := Color("#d6dbe0")
const C_LAND := Color("#ebe7d9")
const C_GRID := Color("#c6bfa9")
const L_LAND := 4
const HDR_TOL := 2.0
const PX_TOL := 0.035

var vdir := ""
var wdir := ""
var base_args := PackedStringArray()
var m = null
var results: Array = []
var cells: Dictionary = {}
var shots: Array = []
var real_events: Dictionary = {}
var wm_events: Array = []
var cur := "setup"
var t0 := 0
var dry := false


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a == "--dry-headless":
			dry = true
			continue
		base_args.append(a)
		if a.begins_with("--verification-dir="):
			vdir = a.substr(19)
	call_deferred("_run")


func ok(name: String, cond: bool, detail = "") -> bool:
	results.append({"cell": cur, "name": name, "ok": cond, "detail": str(detail)})
	print("FT03_WIN_CHK %s %s :: %s" % ["PASS" if cond else "FAIL", name, str(detail)])
	return cond


func eq(name: String, got, want) -> bool:
	return ok(name, got == want, "got=%s want=%s" % [str(got), str(want)])


static func v2(v) -> Array:
	return [v.x, v.y]


static func r2(r) -> Array:
	return [r.position.x, r.position.y, r.size.x, r.size.y]


static func cdist(a: Color, b: Color) -> float:
	return maxf(absf(a.r - b.r), maxf(absf(a.g - b.g), absf(a.b - b.b)))


func _on_real(e: InputEvent) -> void:
	var d: Dictionary = real_events.get(cur, {})
	var k := e.get_class()
	d[k] = int(d.get(k, 0)) + 1
	real_events[cur] = d


func _on_wm(what: String) -> void:
	wm_events.append({"cell": cur, "event": what, "t_ms": Time.get_ticks_msec() - t0, "os_mouse": v2(DisplayServer.mouse_get_position())})


func frames(n: int) -> void:
	for i in n:
		await process_frame


func _run() -> void:
	t0 = Time.get_ticks_msec()
	root.window_input.connect(_on_real)
	root.mouse_entered.connect(func(): _on_wm("mouse_entered"))
	root.mouse_exited.connect(func(): _on_wm("mouse_exited"))
	root.focus_entered.connect(func(): _on_wm("focus_entered"))
	root.focus_exited.connect(func(): _on_wm("focus_exited"))
	var env := {"engine": Engine.get_version_info()["string"], "adapter": RenderingServer.get_video_adapter_name(),
		"adapter_vendor": RenderingServer.get_video_adapter_vendor(), "api": RenderingServer.get_video_adapter_api_version(),
		"rendering_method": str(ProjectSettings.get_setting("rendering/renderer/rendering_method")),
		"user_args": Array(base_args), "screens": [], "primary_screen": DisplayServer.get_primary_screen(),
		"window_screen": DisplayServer.window_get_current_screen(),
		"window_at_start": {"size": v2(DisplayServer.window_get_size()), "pos": v2(DisplayServer.window_get_position()), "root": v2(root.size)},
		"os_mouse_at_start": v2(DisplayServer.mouse_get_position())}
	for i in DisplayServer.get_screen_count():
		env["screens"].append({"index": i, "size": v2(DisplayServer.screen_get_size(i)), "usable": r2(DisplayServer.screen_get_usable_rect(i)),
			"scale": DisplayServer.screen_get_scale(i), "dpi": DisplayServer.screen_get_dpi(i)})
	if not ok("verification dir passed by the guard (absolute)", vdir != "" and vdir.is_absolute_path(), vdir):
		_finish(env)
		return
	wdir = vdir.path_join("win")
	DirAccess.make_dir_recursive_absolute(wdir)
	var save := vdir.path_join("world-1.json")
	if not ok("layout preset save present in the verification dir", FileAccess.file_exists(save), save):
		_finish(env)
		return
	var sha0 := FileAccess.get_sha256(save)
	env["save_sha256_start"] = sha0
	for ws in WINDOWS:
		for pct in SCALES:
			await cell(ws, pct, save, sha0)
	cur = "end"
	await unmount()
	env["save_sha256_end"] = FileAccess.get_sha256(save)
	eq("world-1.json unchanged over the whole run", env["save_sha256_end"], sha0)
	var names: Array = []
	for f in DirAccess.get_files_at(vdir):
		names.append(f)
	env["vdir_files_at_end"] = names
	_finish(env)


func _finish(env: Dictionary) -> void:
	var fails := 0
	for r in results:
		if not r["ok"]:
			fails += 1
	var summary := {"driver": "drivers/ft03_win.gd", "tier": "T2: exported pck + editor engine 4.7.2, one real window; synthetic input via Viewport.push_input (R-18: not real mouse)",
		"dry_headless": dry, "checks": results.size(), "failures": fails, "elapsed_ms": Time.get_ticks_msec() - t0, "env": env, "cells": cells,
		"real_os_input_events": real_events, "window_events": wm_events, "shots": shots, "results": results}
	if wdir != "":
		var f := FileAccess.open(wdir.path_join("win_result.json"), FileAccess.WRITE)
		f.store_string(JSON.stringify(summary, " ", false))
		f.close()
	print("FT03_WIN checks=%d failures=%d elapsed_ms=%d" % [results.size(), fails, summary["elapsed_ms"]])
	quit(0 if fails == 0 else 1)


func unmount() -> void:
	if m != null:
		root.remove_child(m)  # FormalMain._exit_tree releases the writer lock
		m.free()
		m = null
	await process_frame


func shot(name: String) -> Image:
	await process_frame
	if not dry:  # the headless dummy renderer never emits frame_post_draw
		await RenderingServer.frame_post_draw
	var img: Image = root.get_texture().get_image()
	var got_null := img == null
	if got_null:
		img = Image.create(root.size.x, root.size.y, false, Image.FORMAT_RGBA8)
	var fname := "%s_%s.png" % [cur.replace("@", "_"), name]
	var err := img.save_png(wdir.path_join(fname))
	ok(cur + " screenshot " + fname, not got_null and err == OK and img.get_size() == root.size, "null=%s err=%d img=%s root=%s" % [str(got_null), err, str(img.get_size()), str(root.size)])
	shots.append({"cell": cur, "file": "win/" + fname, "size": v2(img.get_size())})
	return img


# ---------------------------------------------------------------- synthetic input (window coords)


func _mouse(e: InputEventMouse, p: Vector2, mask: int) -> void:
	e.position = p
	e.global_position = p
	e.button_mask = mask
	root.push_input(e)


func btn(p: Vector2, b: int, pressed: bool, mask: int) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = b
	e.pressed = pressed
	e.factor = 1.0
	_mouse(e, p, mask)


func move(p: Vector2, mask: int = 0) -> void:
	_mouse(InputEventMouseMotion.new(), p, mask)


func click(p: Vector2) -> void:
	move(p)
	btn(p, MOUSE_BUTTON_LEFT, true, MOUSE_BUTTON_MASK_LEFT)
	btn(p, MOUSE_BUTTON_LEFT, false, 0)


func wheel(p: Vector2, dir: int) -> void:
	move(p)
	var b := MOUSE_BUTTON_WHEEL_UP if dir > 0 else MOUSE_BUTTON_WHEEL_DOWN
	btn(p, b, true, 0)
	btn(p, b, false, 0)


func mdrag(a: Vector2, b: Vector2) -> void:
	move(a)
	btn(a, MOUSE_BUTTON_MIDDLE, true, MOUSE_BUTTON_MASK_MIDDLE)
	move(b, MOUSE_BUTTON_MASK_MIDDLE)
	btn(b, MOUSE_BUTTON_MIDDLE, false, 0)


func tap(code: Key) -> void:
	for pressed in [true, false]:
		var e := InputEventKey.new()
		e.keycode = code
		e.physical_keycode = code
		e.pressed = pressed
		root.push_input(e)


# ---------------------------------------------------------------- one cell


func cell(ws: Vector2i, pct: int, save: String, sha0: String) -> void:
	var tag := "%dx%d@%d" % [ws.x, ws.y, pct]
	cur = tag
	var rec := {}
	cells[tag] = rec
	await unmount()
	root.size = ws
	for i in 120:
		await process_frame
		if DisplayServer.window_get_size() == ws and root.size == ws:
			break
	await frames(3)
	rec["window"] = {"requested": v2(ws), "os_window_size": v2(DisplayServer.window_get_size()), "root_size": v2(root.size),
		"os_window_pos": v2(DisplayServer.window_get_position()), "visible_rect": r2(root.get_visible_rect()),
		"screen": DisplayServer.window_get_current_screen(), "os_mouse": v2(DisplayServer.mouse_get_position())}
	if dry:
		rec["window"]["dry_headless"] = true
	elif not eq(tag + " OS window size and root viewport = requested", [DisplayServer.window_get_size(), root.size], [ws, ws]):
		return
	m = load("res://formal_main.tscn").instantiate()
	m.autostart = false
	root.add_child(m)
	var args := base_args.duplicate()
	args.append("--ui-scale=%d" % pct)
	m.boot(args)
	root.notification(Window.NOTIFICATION_WM_MOUSE_ENTER)
	await frames(8)
	rec["args"] = Array(args)
	if not ok(tag + " session ready on the layout save", m.session.state == "ready", m.session.state + " " + m.session.message):
		return
	var v = m.view
	var b = v.basis
	var gr: Rect2 = v.get_global_rect()
	var g := Vector2i(gr.position)
	var gf := Vector2(g)
	rec["session"] = {"state": m.session.state, "message": m.session.message, "root_mode": m.session.root_mode, "ui_scale": m.ui_scale}
	rec["view"] = {"global_pos": v2(g), "size": v2(v.size), "hdr": [v.hdr_w, v.hdr_h, v.hdr_fs], "map_rect": r2(v.map_rect())}
	ok(tag + " view at an integer window position", gf == gr.position, str(gr.position))
	eq(tag + " UI scale applied", m.ui_scale, pct / 100.0)
	eq(tag + " header strips follow UI scale", [v.hdr_w, v.hdr_h], [roundi(30 * pct / 100.0), roundi(22 * pct / 100.0)])
	var need: Vector2 = m.get_node("Root").get_combined_minimum_size()
	ok(tag + " HUD minimum size fits the window", need.x <= ws.x and need.y <= ws.y, str(need))
	ok(tag + " map view keeps room", v.size.x >= 400 and v.size.y >= 300, str(v.size))
	_initial_view(tag, v, rec)
	# 2: screenshot + measurements on it.
	var img: Image = await shot("1_init")
	rec["header_px"] = _header_px(tag, img, v, g)
	rec["land_px"] = _land_px(tag, img, v, g)
	# 3: hit.
	_hover_sweep(tag, v, gf, rec)
	await _clicks(tag, v, gf, rec)
	# 4: zoom / pan.
	await _zoom_pan(tag, v, gf, rec)
	# 5: move preview.
	await _move_preview(tag, v, gf, rec)
	# 6: nothing committed.
	eq(tag + " world-1.json unchanged (no command committed)", FileAccess.get_sha256(save), sha0)
	eq(tag + " session still ready", m.session.state, "ready")
	rec["real_os_input_events"] = real_events.get(tag, {})


func _initial_view(tag: String, v, rec: Dictionary) -> void:
	var b = v.basis
	var ob: Vector2i = b.origin
	var cs: Vector2i = b.cell_size()
	var ms: Vector2i = b.map_size()
	var mr0: Rect2i = v.map_rect()
	var land_c := Vector2(ob) + Vector2(cs) * 6.0
	var map_c := Vector2(mr0.position) + Vector2(mr0.size) * 0.5
	var cx := absf(land_c.x - map_c.x) <= 1.0
	var cy := absf(land_c.y - map_c.y) <= 1.0
	var held := []
	if ms.x <= mr0.size.x:
		cx = ob.x == mr0.position.x + (mr0.size.x - ms.x) / 2
		held.append("x centred")
	elif not cx:
		cx = ob.x == mr0.position.x + cs.x or ob.x + ms.x == mr0.end.x - cs.x
		held.append("x one empty cell")
	if ms.y <= mr0.size.y:
		cy = ob.y == mr0.position.y + (mr0.size.y - ms.y) / 2
		held.append("y centred")
	elif not cy:
		cy = ob.y == mr0.position.y + cs.y or ob.y + ms.y == mr0.end.y - cs.y
		held.append("y one empty cell")
	rec["initial_view"] = {"zoom": b.zoom_pct(), "origin": v2(ob), "land_centre": v2(land_c), "map_centre": v2(map_c), "clamp_held": held}
	ok(tag + " initial view: 100 %, initial land centred (or held by the clamp)", b.zi == 1 and cx and cy,
		"zoom=%d land=%s map=%s origin=%s held=%s" % [b.zoom_pct(), str(land_c), str(map_c), str(ob), str(held)])


## Header labels measured on the screenshot: coverage-weighted ink centroid vs gridBasis cell centre.
func _header_px(tag: String, img: Image, v, g: Vector2i) -> Dictionary:
	var b = v.basis
	var cs: Vector2i = b.cell_size()
	var bg := C_HDR.get_luminance()
	var span := C_HDR_TXT.get_luminance() - bg
	var res := {"cols": 0, "rows": 0, "col_max_px": 0.0, "row_max_px": 0.0, "col_worst": "", "row_worst": "", "no_ink": []}
	for x in b.w:
		var x0: int = b.cell_pos(x, 0).x
		if x0 < v.hdr_w or x0 + cs.x > int(v.size.x):
			continue
		var sw := 0.0
		var sx := 0.0
		for yy in v.hdr_h:
			for xx in range(x0, x0 + cs.x):
				var wgt := clampf((img.get_pixel(g.x + xx, g.y + yy).get_luminance() - bg) / span, 0.0, 1.0)
				sw += wgt
				sx += wgt * (xx + 0.5)
		if sw < 1.0:
			res["no_ink"].append(GridBasis.col_label(x))
			continue
		res["cols"] += 1
		var e := absf(sx / sw - b.col_center(x))
		if e > res["col_max_px"]:
			res["col_max_px"] = e
			res["col_worst"] = GridBasis.col_label(x)
	for y in b.h:
		var y0: int = b.cell_pos(0, y).y
		if y0 < v.hdr_h or y0 + cs.y > int(v.size.y):
			continue
		var sw := 0.0
		var sy := 0.0
		for yy in range(y0, y0 + cs.y):
			for xx in v.hdr_w:
				var wgt := clampf((img.get_pixel(g.x + xx, g.y + yy).get_luminance() - bg) / span, 0.0, 1.0)
				sw += wgt
				sy += wgt * (yy + 0.5)
		if sw < 1.0:
			res["no_ink"].append(GridBasis.row_label(y))
			continue
		res["rows"] += 1
		var e := absf(sy / sw - b.row_center(y))
		if e > res["row_max_px"]:
			res["row_max_px"] = e
			res["row_worst"] = GridBasis.row_label(y)
	ok(tag + " screenshot: every fully visible column / row header has a label (%d cols, %d rows)" % [res["cols"], res["rows"]],
		res["cols"] > 0 and res["rows"] > 0 and res["no_ink"].is_empty(), str(res["no_ink"]))
	ok(tag + " screenshot: header label ink centre within %.0f px of the cell centre" % HDR_TOL,
		res["col_max_px"] <= HDR_TOL and res["row_max_px"] <= HDR_TOL,
		"col max %.3f (%s) row max %.3f (%s)" % [res["col_max_px"], res["col_worst"], res["row_max_px"], res["row_worst"]])
	return res


func _free_land(v, x: int, y: int) -> bool:
	var w: int = v.basis.w
	if x < 0 or y < 0 or x >= w or y >= v.basis.h:
		return false
	return v.lands[y * w + x] == L_LAND and v.occ[y * w + x] == 0


## Land cells measured on the screenshot: fill colour at the centre; grid line within 1 px of the
## gridBasis left / top edge, land colour 2 px inside it.
func _land_px(tag: String, img: Image, v, g: Vector2i) -> Dictionary:
	var b = v.basis
	var n := 0
	var bad: Array = []
	for y in b.h:
		for x in b.w:
			if not (_free_land(v, x, y) and _free_land(v, x - 1, y) and _free_land(v, x, y - 1)):
				continue
			var r: Rect2i = b.cell_rect(x, y)
			if r.position.x - 1 < v.hdr_w or r.position.y - 1 < v.hdr_h or r.end.x > int(v.size.x) or r.end.y > int(v.size.y):
				continue
			if Vector2i(x, y) == v.hover:
				continue
			n += 1
			var px := func(lx: int, ly: int) -> Color: return img.get_pixel(g.x + lx, g.y + ly)
			var mid := r.position + r.size / 2
			var fill_ok := cdist(px.call(mid.x, mid.y), C_LAND) <= PX_TOL
			var left := 9.0
			var top := 9.0
			for d in [-1, 0, 1]:
				left = minf(left, cdist(px.call(r.position.x + d, mid.y), C_GRID))
				top = minf(top, cdist(px.call(mid.x, r.position.y + d), C_GRID))
			var inner_ok := cdist(px.call(r.position.x + 2, mid.y), C_LAND) <= PX_TOL and cdist(px.call(mid.x, r.position.y + 2), C_LAND) <= PX_TOL
			if not (fill_ok and left <= PX_TOL and top <= PX_TOL and inner_ok):
				bad.append("%s fill=%s left=%.3f top=%.3f inner=%s" % [GridBasis.coord(x, y), str(fill_ok), left, top, str(inner_ok)])
	ok(tag + " screenshot: free land cells drawn at the gridBasis rect (%d cells)" % n, n > 0 and bad.is_empty(), str(bad.slice(0, 4)))
	return {"cells": n, "bad": bad.size()}


func _hover_sweep(tag: String, v, gf: Vector2, rec: Dictionary) -> void:
	var b = v.basis
	var n := 0
	var hdr := 0
	var bad: Array = []
	var lbl_bad: Array = []
	for yy in range(1, int(v.size.y) - 1, 29):
		for xx in range(1, int(v.size.x) - 1, 37):
			var lp := Vector2(xx + 0.5, yy + 0.5)
			move(gf + lp)
			var want: Vector2i = GridBasis.NONE if (lp.x < v.hdr_w or lp.y < v.hdr_h) else b.cell_at(lp)
			if want == GridBasis.NONE:
				hdr += 1
			n += 1
			if v.hover != want:
				bad.append("%s want=%s got=%s" % [str(lp), str(want), str(v.hover)])
			elif want != GridBasis.NONE and not m.hover_label.text.begins_with(GridBasis.coord(want.x, want.y) + " "):
				lbl_bad.append("%s %s" % [GridBasis.coord(want.x, want.y), m.hover_label.text])
	ok(tag + " pointer over the view: hover = gridBasis cell, NONE over the headers (%d points, %d on headers/outside)" % [n, hdr],
		bad.is_empty() and n > 0 and hdr > 0, str(bad.slice(0, 4)))
	ok(tag + " status bar names the hovered cell", lbl_bad.is_empty(), str(lbl_bad.slice(0, 4)))
	rec["hover"] = {"points": n, "none_points": hdr, "bad": bad.size(), "label_bad": lbl_bad.size()}


func _clicks(tag: String, v, gf: Vector2, rec: Dictionary) -> void:
	var b = v.basis
	var mr: Rect2i = v.map_rect()
	var n := 0
	var bad: Array = []
	for d in m.session.world["devices"]:
		if d["field"] != m.fid:
			continue
		var fc: Array = World.placed_cells(m.cat, d["kind"], d["x"], d["y"], d["rot"])
		var vis := true
		for c in fc:
			if not mr.encloses(b.cell_rect(c.x, c.y)):
				vis = false
		if not vis:
			continue
		var c0: Vector2i = fc[fc.size() - 1]
		var r: Rect2i = b.cell_rect(c0.x, c0.y)
		click(gf + Vector2(r.position) + Vector2(r.size) * 0.5)
		n += 1
		if m.selected != d["id"] or m.input.state_name() != "IDLE":
			bad.append("#%d %s at %s selected=%d st=%s" % [d["id"], d["kind"], GridBasis.coord(c0.x, c0.y), m.selected, m.input.state_name()])
	ok(tag + " left click on every fully visible device selects it (%d devices)" % n, n > 0 and bad.is_empty(), str(bad))
	await shot("2_select")
	var sel_before: int = m.selected
	var empty := GridBasis.NONE
	for y in b.h:
		for x in b.w:
			if empty == GridBasis.NONE and _free_land(v, x, y) and mr.encloses(b.cell_rect(x, y)):
				empty = Vector2i(x, y)
	var er: Rect2i = b.cell_rect(empty.x, empty.y)
	click(gf + Vector2(er.position) + Vector2(er.size) * 0.5)
	ok(tag + " click on empty land %s clears the selection" % GridBasis.coord(empty.x, empty.y), sel_before != 0 and m.selected == 0, "before=%d after=%d" % [sel_before, m.selected])
	# Header strip: a click there hits nothing (selection unchanged, input idle).
	var hc := Vector2(b.col_center(clampi(b.cell_raw(Vector2(mr.get_center())).x, 0, b.w - 1)), v.hdr_h * 0.5)
	click(gf + hc)
	ok(tag + " click on the column header hits nothing", m.selected == 0 and m.input.state_name() == "IDLE", "selected=%d st=%s" % [m.selected, m.input.state_name()])
	rec["clicks"] = {"devices": n, "bad": bad.size(), "empty_cell": GridBasis.coord(empty.x, empty.y)}


func _zoom_pan(tag: String, v, gf: Vector2, rec: Dictionary) -> void:
	var b = v.basis
	var mr: Rect2i = v.map_rect()
	var lp := Vector2(mr.position) + Vector2(mr.size) * Vector2(0.4, 0.55)
	var o0: Vector2i = b.origin
	var z0: int = b.zi
	var wpt := (lp - Vector2(o0)) / Vector2(b.cell_size())
	var nb = GridBasis.new(b.w, b.h)
	nb.zi = z0
	nb.origin = o0
	nb.zoom_at(lp, z0 + 1)
	wheel(gf + lp, 1)
	var zr := {"point": v2(lp), "zoom_before": GridBasis.ZOOMS[z0], "zoom_after": b.zoom_pct(), "origin_before": v2(o0), "origin_after": v2(b.origin)}
	eq(tag + " wheel up zooms one step", b.zi, z0 + 1)
	var dpx := Vector2(b.origin) + wpt * Vector2(b.cell_size()) - lp
	zr["pivot_err_px"] = v2(dpx)
	zr["clamped"] = b.origin != nb.origin
	if b.origin == nb.origin:
		ok(tag + " wheel zoom keeps the cursor point within 0.5 px", absf(dpx.x) <= 0.5 + 1e-9 and absf(dpx.y) <= 0.5 + 1e-9, str(dpx))
	else:
		nb.clamp_to(mr)
		eq(tag + " wheel zoom at the map edge: origin = clamp(pivot zoom)", b.origin, nb.origin)
	eq(tag + " status hover after zoom = cell under the cursor", v.hover, b.cell_at(lp))
	rec["zoom"] = zr
	await shot("3_zoom")
	# Middle drag.
	var o1: Vector2i = b.origin
	var d := Vector2(-211, -133)
	mdrag(gf + lp, gf + lp + d)
	var nb2 = GridBasis.new(b.w, b.h)
	nb2.zi = b.zi
	nb2.origin = o1 + Vector2i(d)
	nb2.clamp_to(mr)
	eq(tag + " middle drag pans by the drag (then clamp)", b.origin, nb2.origin)
	eq(tag + " input back to IDLE after the pan", m.input.state_name(), "IDLE")
	rec["pan"] = {"drag": v2(d), "origin_before": v2(o1), "origin_after": v2(b.origin)}
	await shot("4_pan")
	# Far drag to the top-left corner of the field: clamp rule.
	mdrag(gf + Vector2(mr.position) + Vector2(10, 10), gf + Vector2(mr.end) - Vector2(10, 10))
	for i in 6:
		mdrag(gf + Vector2(mr.position) + Vector2(10, 10), gf + Vector2(mr.end) - Vector2(10, 10))
	var cs: Vector2i = b.cell_size()
	var ms: Vector2i = b.map_size()
	var want := Vector2i.ZERO
	for ax in 2:
		want[ax] = mr.position[ax] + (mr.size[ax] - ms[ax]) / 2 if ms[ax] <= mr.size[ax] else mr.position[ax] + cs[ax]
	eq(tag + " far drag: field corner shows at most one empty cell (or the field is centred)", b.origin, want)
	rec["edge"] = {"origin": v2(b.origin), "want": v2(want)}
	await shot("5_edge")
	# Drag back to o1 in steps from the map centre, then wheel down.
	var c := Vector2(mr.get_center())
	for i in 20:
		var rem := Vector2(o1 - b.origin)
		if rem == Vector2.ZERO:
			break
		var step := Vector2(clampf(rem.x, -mr.size.x * 0.4, mr.size.x * 0.4), clampf(rem.y, -mr.size.y * 0.4, mr.size.y * 0.4))
		mdrag(gf + c, gf + c + step)
	eq(tag + " drag back restores the origin", b.origin, o1)
	wheel(gf + lp, -1)
	eq(tag + " wheel down returns to 100 %", b.zoom_pct(), 100)
	rec["back"] = {"origin": v2(b.origin)}


func _move_preview(tag: String, v, gf: Vector2, rec: Dictionary) -> void:
	var b = v.basis
	var mr: Rect2i = v.map_rect()
	var pick := {}
	for d in m.session.world["devices"]:
		if not pick.is_empty() or d["field"] != m.fid:
			continue
		var fc: Array = World.placed_cells(m.cat, d["kind"], d["x"], d["y"], d["rot"])
		var c0: Vector2i = fc[0]
		for off in [Vector2i(2, 0), Vector2i(-2, 0), Vector2i(0, 2), Vector2i(0, -2), Vector2i(3, 0), Vector2i(0, 3)]:
			var t: Vector2i = c0 + off
			if mr.encloses(b.cell_rect(c0.x, c0.y)) and mr.encloses(b.cell_rect(t.x, t.y)) and t.x >= 0 and t.y >= 0 and t.x < b.w and t.y < b.h:
				pick = {"dev": d, "c0": c0, "off": off}
				break
	if not ok(tag + " a device and a target two cells away are both on screen", not pick.is_empty(), ""):
		return
	var dv: Dictionary = pick["dev"]
	var c0: Vector2i = pick["c0"]
	var off: Vector2i = pick["off"]
	var r0: Rect2i = b.cell_rect(c0.x, c0.y)
	var p0 := gf + Vector2(r0.position) + Vector2(r0.size) * 0.5
	var r1: Rect2i = b.cell_rect(c0.x + off.x, c0.y + off.y)
	var p1 := gf + Vector2(r1.position) + Vector2(r1.size) * 0.5
	move(p0)
	btn(p0, MOUSE_BUTTON_LEFT, true, MOUSE_BUTTON_MASK_LEFT)
	var tp := Time.get_ticks_msec()
	eq(tag + " press on a device: PRESS_DEVICE", m.input.state_name(), "PRESS_DEVICE")
	# Wait on the product clock itself (a SceneTree timer counts frame deltas and can fire early).
	while Time.get_ticks_msec() - tp < 450:
		await process_frame
	var held_ms := Time.get_ticks_msec() - tp
	ok(tag + " held %d ms (>= 400) without moving: still PRESS_DEVICE" % held_ms, held_ms >= 400 and m.input.state_name() == "PRESS_DEVICE", m.input.state_name())
	move(p0 + Vector2(8, 0), MOUSE_BUTTON_MASK_LEFT)
	eq(tag + " then 8 px: MOVE_PREVIEW", m.input.state_name(), "MOVE_PREVIEW")
	move(p1, MOUSE_BUTTON_MASK_LEFT)
	var want := {"x": int(dv["x"]) + off.x, "y": int(dv["y"]) + off.y}
	ok(tag + " preview follows the pointer to %s" % GridBasis.coord(c0.x + off.x, c0.y + off.y),
		m.preview.get("x") == want["x"] and m.preview.get("y") == want["y"] and m.preview.get("self_id") == dv["id"], "%s want=%s" % [str(m.preview), str(want)])
	ok(tag + " panel shows the move", m.panel.title.text.begins_with("移动 #%d" % dv["id"]), m.panel.title.text)
	rec["move"] = {"device": "#%d %s" % [dv["id"], dv["kind"]], "from": GridBasis.coord(dv["x"], dv["y"]), "to_anchor": GridBasis.coord(want["x"], want["y"]),
		"held_ms": held_ms, "preview_ok": v.preview_ok, "panel_title": m.panel.title.text}
	await shot("6_move")
	tap(KEY_ESCAPE)
	ok(tag + " Esc cancels the move preview", m.input.state_name() == "IDLE" and m.preview.is_empty() and m.notice.begins_with("已取消移动"), "%s %s" % [m.input.state_name(), m.notice])
	btn(p1, MOUSE_BUTTON_LEFT, false, 0)
	await process_frame
	eq(tag + " device still at its place", [World.device(m.session.world, dv["id"])["x"], World.device(m.session.world, dv["id"])["y"]], [dv["x"], dv["y"]])
