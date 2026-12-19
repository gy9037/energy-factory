extends SceneTree
## FT-03 headless UI runner (kickoff checklist §9): T-10 (gridBasis labels, hit round trip, header
## alignment, zoom pivot, pan clamp, UI scale vs occupancy, HUD fit) and T-11 (map input state
## machine driven by synthetic events through the real formal main scene), plus the §4.2 expansion
## dialog, the K-15 halt bar and the read-only second window.
## Run: HOME=/tmp/godot-home Godot --headless --path <worktree> --script tests/formal/ft03_ui_runner.gd \
##        ++ --scratch=<abs dir outside default user dirs> --out=<abs json path>
## Writes only below --scratch (verification dirs) and to --out. Exit code 0 only if every check
## passed. The 350 ms hold uses an injected clock. Synthetic events are not real mouse input
## (R-18); the windowed run of the exported build covers the real event path.

const Catalog = preload("res://src/formal/content/catalog.gd")
const World = preload("res://src/formal/model/world.gd")
const Dec = preload("res://src/formal/model/dec.gd")
const GridBasis = preload("res://src/formal/ui/grid_basis.gd")
const IncomeSummary = preload("res://src/formal/ui/income_summary.gd")
const FormalMain = preload("res://src/formal/formal_main.gd")
const MakeSave = preload("res://tests/formal/ft03_make_save.gd")

const WINDOWS := [Vector2i(1280, 720), Vector2i(1920, 1080)]
const SCALES := [100, 125, 150]

var cat
var results: Array = []
var metrics := {}
var cur := ""
var scratch := ""
var now_ms := 1000000
var wall_ms := 0
var mono_us := 0
var sv: SubViewport = null
var m = null


func _initialize() -> void:
	var out := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--scratch="):
			scratch = a.substr(10).simplify_path()
		elif a.begins_with("--out="):
			out = a.substr(6)
	_main(out)


func _main(out: String) -> void:
	var t0 := Time.get_ticks_msec()
	cur = "T-10"
	var lr: Dictionary = Catalog.load_dir()
	if not ok("catalog loads", lr["ok"], str(lr["error"])):
		_finish(out, t0)
		return
	cat = lr["catalog"]
	if not ok("scratch dir given (absolute)", scratch != "" and scratch.is_absolute_path(), scratch):
		_finish(out, t0)
		return
	DirAccess.make_dir_recursive_absolute(scratch)
	wall_ms = int(Time.get_unix_time_from_system() * 1000.0)
	t10_labels()
	t10_pivot()
	await t10_views()
	await t11()
	await t_dialog_blocked()
	await t_readonly()
	await t_halt()
	await t_dialog_buy()
	await t_session_ui()
	await unmount()
	_finish(out, t0)


func _finish(out: String, t0: int) -> void:
	var fails := 0
	for r in results:
		if not r["ok"]:
			fails += 1
			print("FAIL ", r["id"], " ", r["name"], " :: ", r["detail"])
	var summary := {"runner": "tests/formal/ft03_ui_runner.gd", "checks": results.size(), "failures": fails,
		"elapsed_ms": Time.get_ticks_msec() - t0, "engine": Engine.get_version_info()["string"],
		"input": "synthetic InputEvent via SubViewport.push_input; injected clock for the 350 ms hold (not real mouse, R-18)",
		"metrics": metrics, "results": results}
	if out != "":
		var f := FileAccess.open(out, FileAccess.WRITE)
		f.store_string(JSON.stringify(summary, " ", false))
		f.close()
	print("FT03_UI checks=%d failures=%d elapsed_ms=%d" % [results.size(), fails, summary["elapsed_ms"]])
	quit(0 if fails == 0 else 1)


func ok(name: String, cond: bool, detail = "") -> bool:
	results.append({"id": cur, "name": name, "ok": cond, "detail": str(detail)})
	return cond


func eq(name: String, got, want) -> bool:
	return ok(name, got == want, "got=%s want=%s" % [str(got), str(want)])


# ---------------------------------------------------------------- harness


func rm_tree(d: String) -> void:
	if not d.begins_with(scratch + "/") or not DirAccess.dir_exists_absolute(d):
		return
	for sub in DirAccess.get_directories_at(d):
		rm_tree(d.path_join(sub))
	for f in DirAccess.get_files_at(d):
		DirAccess.remove_absolute(d.path_join(f))
	DirAccess.remove_absolute(d)


func fresh(name: String) -> String:
	var d := scratch.path_join(name)
	rm_tree(d)
	return d


func frames(n: int) -> void:
	for i in n:
		await process_frame


## Mount the real formal main scene in a window-sized SubViewport on a verification dir.
func mount(dir: String, wsize: Vector2i, pct: int) -> void:
	await unmount()
	sv = SubViewport.new()
	sv.size = wsize
	root.add_child(sv)
	m = FormalMain.new()
	m.autostart = false
	sv.add_child(m)
	m.input.clock = func(): return now_ms
	m.session_hook = pin_clocks
	m.boot(PackedStringArray(["--verification-dir=" + dir, "--ui-scale=%d" % pct]))
	await frames(3)


## Session clocks are pinned: wall_ms is taken before any save is written, so the load gap is 0 and
## no online tick or catch-up runs unless a test advances wall_ms / mono_us.
func pin_clocks(s) -> void:
	s.wall_clock = func(): return wall_ms
	s.mono_clock = func(): return mono_us


func unmount() -> void:
	if sv != null:
		root.remove_child(sv)  # FormalMain._exit_tree releases the writer lock
		sv.free()
		sv = null
		m = null
	await process_frame


func st() -> String:
	return m.input.state_name()


func dev(id: int) -> Dictionary:
	return World.device(m.session.world, id)


func seq() -> int:
	return m.session.world["seq"]


func coins() -> int:
	return Dec.coins_floor_C(World.coins_uC(m.session.world))


func snap() -> String:
	return JSON.stringify([m.session.world["seq"], m.session.world["devices"], m.session.world["coins_uC"]])

func _seed_nav_claimed(dir: String) -> void:
	DirAccess.make_dir_recursive_absolute(dir)
	var all_claimed := [
		"GOAL_AUTO_MAINT", "GOAL_COINS_3000", "GOAL_DEVICES_5", "GOAL_FIELD_2", "GOAL_TECH_2",
		"STEP_1", "STEP_2", "STEP_3", "STEP_4",
	]
	var lines := PackedStringArray([
		"region", "build", "research", "devices", "operations",
		"guide_skipped", "devices_visited", "offline_settled",
		"claimed:STEP_1", "claimed:STEP_2", "claimed:STEP_3", "claimed:STEP_4", "claimed:STEP_5",
		"claimed:GOAL_DEVICES_5", "claimed:GOAL_TECH_2", "claimed:GOAL_COINS_3000", "claimed:GOAL_FIELD_2", "claimed:GOAL_AUTO_MAINT",
	])
	var f := FileAccess.open(dir.path_join("navigation-progress.txt"), FileAccess.WRITE)
	if f != null:
		f.store_string("\n".join(lines))
		f.close()
	# Also seed world-*.json (single authoritative source for onboarding & claimed_rewards).
	var codec = preload("res://src/formal/save/codec.gd")
	var found_world := false
	var da := DirAccess.open(dir)
	if da != null:
		for fn in da.get_files():
			if fn.begins_with("world-") and fn.ends_with(".json"):
				found_world = true
				var full := dir.path_join(fn)
				var dec: Dictionary = codec.decode(cat, FileAccess.get_file_as_bytes(full))
				if dec["kind"] == "valid":
					var w: Dictionary = dec["world"]
					var ob: Dictionary = w.get("onboarding", World.default_onboarding()).duplicate(true)
					ob["skipped"] = true
					w["onboarding"] = ob
					w["claimed_rewards"] = all_claimed.duplicate()
					var wf := FileAccess.open(full, FileAccess.WRITE)
					wf.store_buffer(codec.envelope_bytes(w))
					wf.close()
	if not found_world:
		var w := World.new_world(cat, wall_ms, false)
		w["onboarding"]["skipped"] = true
		w["claimed_rewards"] = all_claimed.duplicate()
		var wf := FileAccess.open(dir.path_join("world-1.json"), FileAccess.WRITE)
		wf.store_buffer(codec.envelope_bytes(w))
		wf.close()


## View-local centre of cell c -> viewport position. The initial 100 % view centres the 8x8 initial land,
## which is one row taller than the map area at 1280x720 (the top row sits under the header), so pan the
## view by the minimum amount that puts this cell's centre inside the map rect (a real user pan; no
## assertion is weakened). Then the guard requires the point to hit that very cell.
func cpt(c: Vector2i) -> Vector2:
	var v = m.view
	var mr: Rect2i = v.map_rect()
	var r: Rect2i = v.basis.cell_rect(c.x, c.y)
	var local := Vector2(r.position) + Vector2(r.size) * 0.5
	var delta := Vector2i.ZERO
	if local.x < mr.position.x:
		delta.x = mr.position.x - int(local.x)
	elif local.x >= mr.end.x:
		delta.x = mr.end.x - 1 - int(local.x)
	if local.y < mr.position.y:
		delta.y = mr.position.y - int(local.y)
	elif local.y >= mr.end.y:
		delta.y = mr.end.y - 1 - int(local.y)
	if delta != Vector2i.ZERO:
		v.basis.origin += delta
		v.queue_redraw()
		r = v.basis.cell_rect(c.x, c.y)
		local = Vector2(r.position) + Vector2(r.size) * 0.5
	# Guard against test mistakes: the point must be on screen and hit that very cell.
	if v.hit_cell(local) != c:
		ok("test point for cell %s is on screen" % GridBasis.coord(c.x, c.y), false, "local=%s view=%s map=%s" % [str(local), str(v.size), str(mr)])
	return v.get_global_rect().position + local


func center_of(c: Control) -> Vector2:
	return c.get_global_rect().get_center()


func _mouse(e: InputEventMouse, p: Vector2, mask: int) -> void:
	e.position = p
	e.global_position = p
	e.button_mask = mask
	sv.push_input(e, true)


func btn(p: Vector2, b: int, pressed: bool, mask: int) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = b
	e.pressed = pressed
	e.factor = 1.0
	_mouse(e, p, mask)


func hover(p: Vector2) -> void:
	_mouse(InputEventMouseMotion.new(), p, 0)


func drag(p: Vector2, mask: int = MOUSE_BUTTON_MASK_LEFT) -> void:
	_mouse(InputEventMouseMotion.new(), p, mask)


func press(p: Vector2) -> void:
	hover(p)
	btn(p, MOUSE_BUTTON_LEFT, true, MOUSE_BUTTON_MASK_LEFT)


func release(p: Vector2) -> void:
	btn(p, MOUSE_BUTTON_LEFT, false, 0)


func click(p: Vector2) -> void:
	press(p)
	release(p)
	await process_frame


func wheel(p: Vector2, dir: int, held: int = 0) -> void:
	var b := MOUSE_BUTTON_WHEEL_UP if dir > 0 else MOUSE_BUTTON_WHEEL_DOWN
	btn(p, b, true, held)
	btn(p, b, false, held)


func key(code: Key, pressed: bool, echo: bool = false) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.physical_keycode = code
	e.pressed = pressed
	e.echo = echo
	sv.push_input(e, true)


func tap(code: Key) -> void:
	key(code, true)
	key(code, false)


# ---------------------------------------------------------------- T-10


func t10_labels() -> void:
	cur = "T-10"
	eq("col label 0 = A", GridBasis.col_label(0), "A")
	eq("col label 25 = Z", GridBasis.col_label(25), "Z")
	eq("col label 26 = AA", GridBasis.col_label(26), "AA")
	eq("col label 35 = AJ", GridBasis.col_label(35), "AJ")
	eq("col label 52 = BA", GridBasis.col_label(52), "BA")
	eq("row label 0 = 1", GridBasis.row_label(0), "1")
	eq("coord (11,1) = L2 (the E2 one-cell fragment)", GridBasis.coord(11, 1), "L2")
	var b = GridBasis.new(16, 12)
	var sizes: Array = []
	var exact := true
	for zi in GridBasis.ZOOMS.size():
		b.zi = zi
		var z: int = GridBasis.ZOOMS[zi]
		exact = exact and (GridBasis.CW * z) % 100 == 0 and (GridBasis.CH * z) % 100 == 0
		sizes.append([b.cell_size().x, b.cell_size().y])
	ok("cell px are integers at 75/100/125/150 %", exact, str(sizes))
	eq("cell px per zoom", sizes, [[72, 54], [96, 72], [120, 90], [144, 108]])
	metrics["cell_px"] = sizes


func t10_pivot() -> void:
	cur = "T-10"
	var b = GridBasis.new(16, 12)
	var origins := [Vector2i(30, 22), Vector2i(-417, -233), Vector2i(123, 77), Vector2i(-1000, -500), Vector2i(7, -3)]
	var pts: Array = []
	for y in range(0, 1080, 83):
		for x in range(0, 1920, 131):
			pts.append(Vector2(x, y) + Vector2(0.37, 0.61) * float((x + y) % 3))
	var worst := 0.0
	var worst_e := 0.0
	var n := 0
	for o in origins:
		for a in 4:
			for c in 4:
				if a == c:
					continue
				for p: Vector2 in pts:
					b.zi = a
					b.origin = o
					# Measured with 64-bit scalars: Vector2 math is 32-bit and adds ~1e-4 px of its own error.
					var px: float = p.x
					var py: float = p.y
					var cs0: Vector2i = b.cell_size()
					var wx: float = (px - b.origin.x) / float(cs0.x)
					var wy: float = (py - b.origin.y) / float(cs0.y)
					b.zoom_at(p, c)
					var cs1: Vector2i = b.cell_size()
					var dx: float = b.origin.x + wx * cs1.x - px
					var dy: float = b.origin.y + wy * cs1.y - py
					worst = maxf(worst, maxf(absf(dx), absf(dy)))
					worst_e = maxf(worst_e, sqrt(dx * dx + dy * dy))
					n += 1
	ok("zoom pivot: world point under the cursor stays within 0.5 px per axis (%d cases)" % n, worst <= 0.5 + 1e-9,
		"max_axis=%.4f max_euclid=%.4f" % [worst, worst_e])
	metrics["pivot_cases"] = n
	metrics["pivot_max_axis_px"] = worst
	metrics["pivot_max_euclid_px"] = worst_e


func t10_views() -> void:
	cur = "T-10"
	var dir := fresh("t10-layout")
	var w: Dictionary = MakeSave.write(cat, PackedStringArray(["--verification-dir=" + dir]), "layout")
	if not ok("layout preset save written to the verification dir", w["ok"], w.get("error", "")):
		return
	var ref_occ := PackedInt64Array()
	var ref_snap := ""
	for ws in WINDOWS:
		for pct in SCALES:
			await mount(dir, ws, pct)
			var tag := "%dx%d@%d%%" % [ws.x, ws.y, pct]
			if not ok(tag + " session ready", m.session.state == "ready", m.session.message):
				continue
			var v = m.view
			# UI-IMPL-R3 S1d ledger #22: the main map hides the coordinate strips by default (shown while
			# building / with the keyboard cursor); this block tests the strip mechanics, so turn them on.
			# R9c (R9d3 §2.4): the production map never shows the ruler; the strip mechanics stay testable.
			eq(tag + " coordinate strips off on the main map (R9d3)", [v.coords, v.hdr_w, v.hdr_h], ["never", 0, 0])
			v.coords = "always"
			v.queue_redraw()
			await process_frame
			var need: Vector2 = m.get_node("Root").get_combined_minimum_size()
			ok(tag + " HUD minimum size fits the window", need.x <= ws.x and need.y <= ws.y, str(need))
			ok(tag + " map view keeps room", v.size.x >= 400 and v.size.y >= 300, str(v.size))
			var rows: Array = []
			for c in m.get_node("Root").get_children() + m.body.get_children():
				rows.append([String(c.name), c.visible, [c.size.x, c.size.y], [c.get_combined_minimum_size().x, c.get_combined_minimum_size().y]])
			metrics["layout_" + tag] = {"min_size": [need.x, need.y], "view": [v.size.x, v.size.y], "hdr": [v.hdr_w, v.hdr_h, v.hdr_fs], "parts": rows}
			# R9g-2 (R9d4 §4): the strips follow the type scale (100 / 125 / 150 % -> 1, 8/7, 9/7).
			var ts: float = preload("res://src/formal/ui/layout_spec.gd").type_scale(pct)
			eq(tag + " header strips follow UI scale", [v.hdr_w, v.hdr_h], [roundi(30 * ts), roundi(22 * ts)])
			# Initial view: 100 %, initial land (C3..J10) centred in the map area within 1 px per axis,
			# unless that axis is held by the clamp (whole field centred when it fits, else exactly one
			# empty cell beyond the field edge).
			# R9b (R9d §5): the initial composition adds one minimal pan (camera_model.shift) to the centring.
			var ob: Vector2i = v.basis.origin - Vector2i(v.camera_model.get("shift", Vector2.ZERO))
			var cs: Vector2i = v.basis.cell_size()
			var ms: Vector2i = v.basis.map_size()
			# R3 S1d ledger #22: the map was placed with the strips hidden (map rect = the whole view); showing
			# them later does not re-fit the map, so the centring is checked against that placement rect.
			var mr0 := Rect2i(Vector2i.ZERO, Vector2i(v.size))
			var land_c := Vector2(ob) + Vector2(cs) * 6.0
			var map_c := Vector2(mr0.position) + Vector2(mr0.size) * 0.5
			var cx := absf(land_c.x - map_c.x) <= 1.0
			var cy := absf(land_c.y - map_c.y) <= 1.0
			if ms.x <= mr0.size.x:
				cx = ob.x == mr0.position.x + (mr0.size.x - ms.x) / 2
			elif not cx:
				cx = ob.x == mr0.position.x + cs.x or ob.x + ms.x == mr0.end.x - cs.x
			if ms.y <= mr0.size.y:
				cy = ob.y == mr0.position.y + (mr0.size.y - ms.y) / 2
			elif not cy:
				cy = ob.y == mr0.position.y + cs.y or ob.y + ms.y == mr0.end.y - cs.y
			# UI-LAYOUT-A D7: the main map opens at 75 % (zi 0); the layout draft keeps 100 %.
			if ws == Vector2i(1920, 1080) and pct == 100:
				ok(tag + " approved COVER keeps terrain and initial extent inside their bounds", v.basis.zoom_pct() >= 75 and v.camera_model.get("fits", false) and v.terrain_rect().encloses(Rect2(v.map_rect()).grow(2)), v.camera_model)
				eq(tag + " COVER explicitly displays actual percentage", v.initial_fit_note, "" if v.basis.zi == 0 else "适配视口 · %d%%" % v.basis.zoom_pct())
			else:
				ok(tag + " initial view: 75 % (D7), initial land centred (or clamped at one empty cell)", v.basis.zi == 0 and cx and cy, "zi=%d land=%s map=%s origin=%s" % [v.basis.zi, str(land_c), str(map_c), str(ob)])
			metrics["initial_view_" + tag] = {"origin": [ob.x, ob.y], "land_centre": [land_c.x, land_c.y], "map_centre": [map_c.x, map_c.y]}
			ok(tag + " occupancy = World.occupancy", v.occ == World.occupancy(cat, m.session.world, "F01"), "")
			if ref_snap == "":
				ref_occ = v.occ
				ref_snap = snap()
				var used := 0
				for o in ref_occ:
					used += 1 if o != 0 else 0
				ok("layout preset occupies cells", used > 0, str(used))
				metrics["layout_occupied_cells"] = used
			else:
				ok(tag + " occupancy identical across window size and UI scale", v.occ == ref_occ, "")
				ok(tag + " opening at another UI scale wrote nothing", snap() == ref_snap, "")
			t10_grid(tag, v)


func t10_grid(tag: String, v) -> void:
	var b = v.basis
	var mr: Rect2i = v.map_rect()
	var worst_hdr := 0.0
	var trips := 0
	var hdr_none := 0
	var bad: Array = []
	var clamp_bad: Array = []
	var cell_ok := true
	var piv_n := 0
	var piv_clamped := 0
	var piv_worst := 0.0
	for zi in GridBasis.ZOOMS.size():
		b.zoom_at(Vector2(mr.get_center()), zi)
		b.clamp_to(mr)
		var z: int = GridBasis.ZOOMS[zi]
		cell_ok = cell_ok and b.cell_size() == Vector2i(GridBasis.CW * z / 100, GridBasis.CH * z / 100)
		for d in [Vector2.ZERO, Vector2(-5000, -5000), Vector2(5000, 5000), Vector2(-137.4, 59.6), Vector2(211, -83), Vector2(-5000, 5000)]:
			v.pan_by(d)
			var cs: Vector2i = b.cell_size()
			var ms: Vector2i = b.map_size()
			var o: Vector2i = b.origin
			for ax in 2:
				if ms[ax] <= mr.size[ax]:
					if o[ax] != mr.position[ax] + (mr.size[ax] - ms[ax]) / 2:
						clamp_bad.append("z%d ax%d centred o=%d" % [z, ax, o[ax]])
				elif o[ax] > mr.position[ax] + cs[ax] or o[ax] + ms[ax] < mr.end[ax] - cs[ax]:
					clamp_bad.append("z%d ax%d o=%d ms=%d mr=%s" % [z, ax, o[ax], ms[ax], str(mr)])
			for y in b.h:
				for x in b.w:
					var rc: Rect2i = b.cell_rect(x, y)
					for p in [rc.position, rc.position + rc.size - Vector2i.ONE, rc.get_center()]:
						var pp := Vector2(p)
						if pp.x < 0 or pp.y < 0 or pp.x >= v.size.x or pp.y >= v.size.y:
							continue
						if pp.x < v.hdr_w or pp.y < v.hdr_h:
							hdr_none += 1
							if v.hit_cell(pp) != GridBasis.NONE:
								bad.append("header hit z%d %s" % [z, str(pp)])
							continue
						trips += 1
						var got: Vector2i = v.hit_cell(pp)
						if got != Vector2i(x, y):
							bad.append("z%d cell=%s p=%s got=%s" % [z, str(Vector2i(x, y)), str(pp), str(got)])
			for x in b.w:
				var cx: float = b.col_center(x)
				if cx >= v.hdr_w and cx < v.size.x:
					worst_hdr = maxf(worst_hdr, absf(v.col_label_center(x) - cx))
			for y in b.h:
				var cy: float = b.row_center(y)
				if cy >= v.hdr_h and cy < v.size.y:
					worst_hdr = maxf(worst_hdr, absf(v.row_label_center(y) - cy))
		# Wheel pivot through the view: measured where the clamp did not have to move the map.
		if zi < GridBasis.ZOOMS.size() - 1:
			for f: Vector2 in [Vector2(0.5, 0.5), Vector2(0.3, 0.6), Vector2(0.8, 0.25)]:
				var p: Vector2 = Vector2(mr.position) + Vector2(mr.size) * f
				var nb = GridBasis.new(b.w, b.h)
				nb.zi = b.zi
				nb.origin = b.origin
				nb.zoom_at(p, b.zi + 1)
				var wpt: Vector2 = (p - Vector2(b.origin)) / Vector2(b.cell_size())
				v.zoom_step(p, 1)
				if b.origin != nb.origin:
					piv_clamped += 1
				else:
					piv_n += 1
					var d: Vector2 = Vector2(b.origin) + wpt * Vector2(b.cell_size()) - p
					piv_worst = maxf(piv_worst, maxf(absf(d.x), absf(d.y)))
				v.zoom_step(p, -1)
	ok(tag + " cell px follow map zoom only", cell_ok, "")
	ok(tag + " hit round trip at 4 zooms x 6 pans (%d points)" % trips, bad.is_empty() and trips > 0, str(bad.slice(0, 5)))
	ok(tag + " points over the header strips hit nothing (%d points)" % hdr_none, hdr_none > 0, "")
	ok(tag + " header label centre within 2 px of the cell centre", worst_hdr <= 2.0, "max=%.3f" % worst_hdr)
	ok(tag + " pan clamp: smaller map centred, larger map shows at most one empty cell", clamp_bad.is_empty(), str(clamp_bad.slice(0, 5)))
	ok(tag + " wheel zoom keeps the cursor point within 0.5 px (%d unclamped cases)" % piv_n, piv_n > 0 and piv_worst <= 0.5 + 1e-9, "max=%.4f clamped=%d" % [piv_worst, piv_clamped])
	metrics["grid_" + tag] = {"round_trip_points": trips, "header_points": hdr_none, "header_max_err_px": worst_hdr,
		"view_pivot_cases": piv_n, "view_pivot_clamped": piv_clamped, "view_pivot_max_px": piv_worst}


# ---------------------------------------------------------------- T-11


func t11() -> void:
	cur = "T-11"
	var dir := fresh("t11-input")
	_seed_nav_claimed(dir)
	await mount(dir, WINDOWS[0], 100)
	if not ok("new save ready with 2000 C", m.session.state == "ready" and coins() == 2000, m.session.message):
		return
	ok("unlock F01 before build", m.session.submit("enable_field", ["F01"])["ok"], "")
	await frames(2)
	var c0 := coins()
	var inp = m.input
	# Build mode persists until Esc.
	m.menu.button("G1").pressed.emit()
	eq("build menu G1 enters BUILD", st(), "BUILD")
	ok("build preview shown before the click", m.preview.get("kind") == "G1", str(m.preview))
	await click(cpt(Vector2i(2, 2)))
	ok("left click builds G1 at C3 r0", dev(1).get("x") == 2 and dev(1).get("y") == 2 and dev(1).get("rot") == 0, str(dev(1)))
	eq("build mode persists after a build", st(), "BUILD")
	var s0 := seq()
	await click(cpt(Vector2i(2, 2)))
	ok("build on an occupied cell is refused with a reason, mode stays", seq() == s0 and m.session.world["devices"].size() == 1 and st() == "BUILD" and m.notice.begins_with("未建造"), m.notice)
	m.menu.button("C1").pressed.emit()
	eq("choosing another kind keeps BUILD with the new kind", [st(), inp.build_kind], ["BUILD", "C1"])
	await click(cpt(Vector2i(7, 7)))
	ok("C1 built at H8", dev(2).get("x") == 7 and dev(2).get("y") == 7, str(dev(2)))
	eq("coins after G1 + C1", coins(), c0 - 360 - 50)
	tap(KEY_ESCAPE)
	ok("Esc ends build mode and clears the preview", st() == "IDLE" and m.preview.is_empty(), st())
	var g0: Vector2i = World.placed_cells(cat, "G1", 2, 2, 0)[0]
	# Selection.
	await click(cpt(Vector2i(5, 8)))
	eq("click on empty ground selects nothing", m.selected, 0)
	await click(cpt(g0))
	eq("click on G1 selects it", m.selected, 1)
	await click(cpt(Vector2i(5, 8)))
	eq("click on empty ground clears the selection", m.selected, 0)
	var base := snap()
	# < 350 ms: selection only, even after 20 px of motion.
	var gp := cpt(g0)
	press(gp)
	now_ms += 100
	drag(gp + Vector2(20, 0))
	now_ms += 100
	release(gp + Vector2(20, 0))
	await process_frame
	ok("press < 350 ms with 20 px motion only selects", st() == "IDLE" and m.selected == 1 and snap() == base, st())
	# Holding still never enters the move.
	press(gp)
	now_ms += 1000
	await frames(2)
	drag(gp + Vector2(3, 2))
	await frames(1)
	eq("held 1000 ms with < 6 px: still PRESS_DEVICE", st(), "PRESS_DEVICE")
	release(gp + Vector2(3, 2))
	await process_frame
	ok("release after holding still: selection only, nothing saved", st() == "IDLE" and snap() == base, st())
	# 350 ms boundary.
	press(gp)
	now_ms += 349
	drag(gp + Vector2(10, 0))
	eq("349 ms + 10 px: not yet", st(), "PRESS_DEVICE")
	now_ms += 1
	drag(gp + Vector2(10, 1))
	eq("350 ms + 10 px: MOVE_PREVIEW", st(), "MOVE_PREVIEW")
	# UI-IMPL-R3 S3 ledger #30: title "移动 · <name>（#id）" (was "移动 #id kind"); from/to text kept.
	ok("move preview shows from/to in the panel", m.panel.title.text.begins_with("移动 · ") and m.panel.body.text.contains("从 C3"), m.panel.title.text)
	tap(KEY_ESCAPE)
	release(gp + Vector2(10, 1))
	await process_frame
	ok("Esc cancels the move: device stays, nothing saved", st() == "IDLE" and snap() == base and m.notice.begins_with("已取消移动"), m.notice)
	# 6 px boundary.
	press(gp)
	now_ms += 400
	drag(gp + Vector2(5.9, 0))
	eq("400 ms + 5.9 px: not yet", st(), "PRESS_DEVICE")
	drag(gp + Vector2(6, 0))
	eq("400 ms + 6 px: MOVE_PREVIEW", st(), "MOVE_PREVIEW")
	btn(gp + Vector2(6, 0), MOUSE_BUTTON_RIGHT, true, MOUSE_BUTTON_MASK_LEFT | MOUSE_BUTTON_MASK_RIGHT)
	btn(gp + Vector2(6, 0), MOUSE_BUTTON_RIGHT, false, MOUSE_BUTTON_MASK_LEFT)
	ok("right click cancels the move", st() == "IDLE" and m.preview.is_empty(), st())
	release(gp + Vector2(6, 0))
	await process_frame
	ok("release after right-click cancel: nothing saved", st() == "IDLE" and snap() == base, st())
	# Either order (Q-07): 6 px first, then the hold completes while still.
	press(gp)
	now_ms += 100
	drag(gp + Vector2(10, 0))
	eq("6 px before 350 ms: still PRESS_DEVICE", st(), "PRESS_DEVICE")
	now_ms += 300
	await frames(2)
	eq("hold completes while still -> MOVE_PREVIEW (per-frame check)", st(), "MOVE_PREVIEW")
	m.view.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	ok("focus loss cancels the move", st() == "IDLE" and snap() == base and m.notice.begins_with("已取消移动"), st())
	release(gp + Vector2(10, 0))
	await process_frame
	# R in the move preview, then Esc: rotation is not applied.
	press(gp)
	now_ms += 400
	drag(gp + Vector2(8, 0))
	tap(KEY_R)
	ok("R rotates the move preview", inp.rot == 1 and m.preview.get("rot") == 1, str(m.preview))
	tap(KEY_ESCAPE)
	release(gp + Vector2(8, 0))
	await process_frame
	ok("R then Esc: G1 keeps r0, nothing saved", snap() == base, str(dev(1)))
	# R then release on the same cell: a rotation-only move is committed.
	var c1 := cpt(Vector2i(7, 7))
	press(c1)
	now_ms += 400
	drag(c1 + Vector2(8, 0))
	tap(KEY_R)
	release(c1 + Vector2(8, 0))
	await process_frame
	ok("R then release: C1 rotated in place and saved", dev(2)["rot"] == 1 and dev(2)["x"] == 7 and seq() == s0 + 2 and m.notice.begins_with("已移动"), "%s seq=%d" % [str(dev(2)), seq()])
	base = snap()
	# Illegal release onto another device: back to the original position.
	press(c1)
	now_ms += 400
	drag(c1 + Vector2(8, 0))
	drag(cpt(g0))
	ok("preview over G1 is marked illegal with a reason", not m.view.preview_ok and not m.preview_reasons.is_empty(), str(m.preview_reasons))
	release(cpt(g0))
	await process_frame
	ok("illegal release (overlap): C1 stays at H8, nothing saved, reason shown", st() == "IDLE" and snap() == base and m.notice.begins_with("未移动，设备留在原位"), m.notice)
	# Illegal release onto terrain (column A is rock). Column A is off screen in the centred initial
	# view at 1280x720, so first pan it in with a middle drag on empty ground.
	var bp: Vector2 = cpt(Vector2i(5, 8))
	btn(bp, MOUSE_BUTTON_MIDDLE, true, MOUSE_BUTTON_MASK_MIDDLE)
	drag(bp + Vector2(160, 0), MOUSE_BUTTON_MASK_MIDDLE)
	btn(bp + Vector2(160, 0), MOUSE_BUTTON_MIDDLE, false, 0)
	await process_frame
	ok("setup pan: nothing saved, still IDLE", st() == "IDLE" and snap() == base, st())
	c1 = cpt(Vector2i(7, 7))
	press(c1)
	now_ms += 400
	drag(c1 + Vector2(8, 0))
	drag(cpt(Vector2i(0, 5)))
	release(cpt(Vector2i(0, 5)))
	await process_frame
	ok("illegal release (terrain A6): C1 stays, nothing saved", st() == "IDLE" and snap() == base and m.notice.contains("地形"), m.notice)
	# Pan back to the initial view.
	btn(bp + Vector2(160, 0), MOUSE_BUTTON_MIDDLE, true, MOUSE_BUTTON_MASK_MIDDLE)
	drag(bp, MOUSE_BUTTON_MASK_MIDDLE)
	btn(bp, MOUSE_BUTTON_MIDDLE, false, 0)
	await process_frame
	c1 = cpt(Vector2i(7, 7))
	# Legal drag.
	press(c1)
	now_ms += 400
	drag(c1 + Vector2(8, 0))
	drag(cpt(Vector2i(8, 8)))
	release(cpt(Vector2i(8, 8)))
	await process_frame
	ok("legal drag: C1 moved to I9 and saved", dev(2)["x"] == 8 and dev(2)["y"] == 8 and seq() == s0 + 3, "%s seq=%d" % [str(dev(2)), seq()])
	base = snap()
	# Space + left drag pans; the device under the cursor is not moved or selected.
	var b = m.view.basis
	var mr: Rect2i = m.view.map_rect()
	var lo: int = mr.end.x - b.map_size().x - b.cell_size().x
	var hi: int = mr.position.x + b.cell_size().x
	# Pan right when there is room, so G1 (column C) stays on screen for the middle-drag case.
	var dx := 100.0 if hi - b.origin.x >= 100 else -100.0
	var sel0: int = m.selected
	var o0: Vector2i = b.origin
	gp = cpt(g0)
	key(KEY_SPACE, true)
	press(gp)
	drag(gp + Vector2(dx * 0.5, 0))
	drag(gp + Vector2(dx, 0))
	release(gp + Vector2(dx, 0))
	key(KEY_SPACE, false)
	await process_frame
	ok("Space + left drag pans the map", b.origin.x != o0.x, "o0=%s o=%s" % [str(o0), str(b.origin)])
	ok("Space + left drag over G1: no move, no selection change, nothing saved", st() == "IDLE" and m.selected == sel0 and snap() == base, st())
	# Middle drag pans back.
	o0 = b.origin
	gp = cpt(g0)
	hover(gp)
	btn(gp, MOUSE_BUTTON_MIDDLE, true, MOUSE_BUTTON_MASK_MIDDLE)
	drag(gp - Vector2(dx, 0), MOUSE_BUTTON_MASK_MIDDLE)
	btn(gp - Vector2(dx, 0), MOUSE_BUTTON_MIDDLE, false, 0)
	await process_frame
	ok("middle drag pans the map", b.origin.x != o0.x, "o0=%s o=%s" % [str(o0), str(b.origin)])
	ok("middle drag over G1: no move, no selection change, nothing saved", st() == "IDLE" and m.selected == sel0 and snap() == base, st())
	var ground := cpt(Vector2i(5, 8))
	o0 = b.origin
	press(ground)
	drag(ground + Vector2(6, 0))
	eq("ground press tolerates six pixels of jitter", b.origin, o0)
	drag(ground + Vector2(dx, 0))
	release(ground + Vector2(dx, 0))
	ok("left ground drag pans without selecting or saving", b.origin.x != o0.x and st() == "IDLE" and m.selected == sel0 and snap() == base, {"before": o0.x, "after": b.origin.x, "drag": dx})
	# Wheel.
	var zi0: int = b.zi
	wheel(center_of(m.panel), 1)
	eq("wheel over the selection panel does not zoom", b.zi, zi0)
	wheel(center_of(m.menu), 1)
	eq("wheel over the build menu does not zoom", b.zi, zi0)
	var vc: Vector2 = m.view.get_global_rect().position + Vector2(mr.get_center())
	wheel(vc, 1)
	eq("wheel over the map zooms one step", b.zi, zi0 + 1)
	wheel(vc, -1)
	eq("wheel back", b.zi, zi0)
	gp = cpt(g0)
	press(gp)
	wheel(gp, 1, MOUSE_BUTTON_MASK_LEFT)
	ok("wheel while a device is pressed does not zoom", b.zi == zi0 and st() == "PRESS_DEVICE", "%d %s" % [b.zi, st()])
	release(gp)
	await process_frame
	ok("wheel/press sequence saved nothing", snap() == base, "")
	# Keyboard move.
	await click(cpt(g0))
	tap(KEY_M)
	eq("M on the selected device enters KEY_MOVE", st(), "KEY_MOVE")
	tap(KEY_ENTER)
	ok("Enter without a change: no command, nothing saved", st() == "IDLE" and snap() == base, st())
	tap(KEY_M)
	tap(KEY_RIGHT)
	key(KEY_RIGHT, true, true)
	key(KEY_RIGHT, false)
	eq("arrow keys (incl. repeat) move the anchor", inp.anchor, Vector2i(4, 2))
	tap(KEY_ENTER)
	ok("Enter commits the keyboard move: G1 at E3", dev(1)["x"] == 4 and dev(1)["y"] == 2 and st() == "IDLE" and seq() == s0 + 4, "%s seq=%d" % [str(dev(1)), seq()])
	base = snap()
	tap(KEY_M)
	tap(KEY_DOWN)
	tap(KEY_R)
	tap(KEY_ESCAPE)
	ok("M, arrow, R, Esc: cancelled, nothing saved", st() == "IDLE" and snap() == base, st())
	ok("selection panel offers the move button", m.panel.move_btn.visible, "")
	m.panel.move_btn.pressed.emit()
	eq("move button enters KEY_MOVE", st(), "KEY_MOVE")
	tap(KEY_ESCAPE)
	eq("Esc leaves KEY_MOVE", st(), "IDLE")
	m.panel.clear_btn.pressed.emit()
	eq("clear button clears the selection", m.selected, 0)
	ok("T-11 sequence leaves a valid world", World.validate(cat, m.session.world).is_empty(), str(World.validate(cat, m.session.world)))


# ---------------------------------------------------------------- §4.2 / K-15 / read-only


func t_dialog_blocked() -> void:
	cur = "FT-03 §4.2"
	var d = m.dialog
	var s := seq()
	var c := coins()
	m.exp_box.get_node("Exp_F01-E1").pressed.emit()
	ok("E1 dialog opens", d.visible, "")
	var lines: PackedStringArray = d.items
	eq("dialog shows the 5 items (outline, cells, cost, prerequisites, coins after)", lines.size(), 5)
	# UI-IMPL-R3 S3 ledger #27: same five items, 金币 instead of C, "当前金币 N → 购买后 M" (EXP-02 copy).
	ok("E1 cells and cost", lines[1] == "新增可建格：41 格" and lines[2] == "费用：492 金币 = 41 格 × 12 金币", d.info.text)
	ok("E1 coins after purchase", lines[4] == "当前金币 %s → 购买后 %s" % [IncomeSummary.coins_int(c), IncomeSummary.coins_int(c - 492)], lines[4])
	ok("E1 blocked by T1-01: listed, confirm disabled", d.ok_btn.disabled and d.problems.visible and d.problems.text.contains("T1-01"), d.problems.text)
	d.cancel_btn.pressed.emit()
	ok("cancel closes; nothing charged or saved", not d.visible and seq() == s and coins() == c, "")
	m.exp_box.get_node("Exp_F01-E2").pressed.emit()
	lines = d.items
	ok("E2 outline lists both parts incl. the one-cell fragment L2", lines[0].contains("共 2 块") and lines[0].contains("含 1 格分离地块 L2"), lines[0])
	ok("E2 cells and cost", lines[1] == "新增可建格：23 格" and lines[2] == "费用：414 金币 = 23 格 × 18 金币", d.info.text)  # UI-IMPL-R3 S3 ledger #27
	ok("E2 lists both missing prerequisites (E1, T2-00)", lines[3].contains("缺 2 项") and d.problems.text.contains("F01-E1") and d.problems.text.contains("T2-00"), d.problems.text)
	ok("E2 confirm disabled", d.ok_btn.disabled, "")
	var parts: Array = d._parts
	eq("outline view draws 2 parts (22 + 1 cells)", [parts.size(), parts[0]["cells"].size(), parts[1]["cells"].size()], [2, 22, 1])
	tap(KEY_ESCAPE)
	ok("Esc closes the dialog; nothing saved", not d.visible and seq() == s and coins() == c, "")


func t_readonly() -> void:
	cur = "read-only"
	var dir: String = m.session.root
	var keep_sv := sv
	var keep_m = m
	sv = SubViewport.new()
	sv.size = WINDOWS[0]
	root.add_child(sv)
	m = FormalMain.new()
	m.autostart = false
	sv.add_child(m)
	m.input.clock = func(): return now_ms
	m.session_hook = pin_clocks
	m.boot(PackedStringArray(["--verification-dir=" + dir]))
	await frames(3)
	var base := snap()
	ok("second window on the same dir opens read-only", m.session.state == "readonly" and m.ro_bar.visible and m.takeover_btn.visible, m.session.state)
	ok("read-only: build buttons disabled", m.menu.button("C1").disabled, "")
	var gp := cpt(World.placed_cells(cat, "G1", 4, 2, 0)[0])
	press(gp)
	now_ms += 400
	drag(gp + Vector2(10, 0))
	ok("read-only: press-and-drag does not enter the move", st() != "MOVE_PREVIEW", st())
	release(gp + Vector2(10, 0))
	m.input.begin_build("C1")
	ok("read-only: build mode refused", st() != "BUILD", st())
	eq("read-only: refused command", m.session.submit("build", ["F01", "C1", 9, 9, 0])["reasons"][0]["code"], "READ_ONLY")
	ok("read-only window wrote nothing", snap() == base, "")
	root.remove_child(sv)
	sv.free()
	sv = keep_sv
	m = keep_m
	await process_frame
	eq("first window still the writer", m.session.state, "ready")


func t_halt() -> void:
	cur = "K-15"
	var s := seq()
	var n: int = m.session.world["devices"].size()
	m.session.store.fault = {"write": true}
	m.menu.button("C1").pressed.emit()
	await click(cpt(Vector2i(9, 9)))
	ok("save fault: HALTED, halt bar shown, map keeps the last saved world", m.session.state == "halted" and m.halt_bar.visible and seq() == s and m.session.world["devices"].size() == n, m.session.state)
	ok("save fault ends build mode", st() != "BUILD", st())
	ok("halt bar text names the fault and the pause", m.halt_label.text.contains("保存故障") and m.halt_label.text.contains("请重试保存"), m.halt_label.text)
	var gp := cpt(World.placed_cells(cat, "G1", 4, 2, 0)[0])
	press(gp)
	now_ms += 400
	drag(gp + Vector2(10, 0))
	ok("halted: press-and-drag does not enter the move", st() != "MOVE_PREVIEW", st())
	release(gp + Vector2(10, 0))
	await process_frame
	eq("halted: commands refused", m.session.submit("build", ["F01", "C1", 9, 8, 0])["reasons"][0]["code"], "HALTED")
	m.retry_btn.pressed.emit()
	ok("retry while the fault persists stays halted", m.session.state == "halted", m.session.state)
	m.session.store.fault = {}
	m.retry_btn.pressed.emit()
	ok("retry after the fault clears: ready, the pending build is saved, halt bar hidden",
		m.session.state == "ready" and not m.halt_bar.visible and m.session.world["devices"].size() == n + 1 and seq() > s,
		"%s seq=%d->%d" % [m.session.state, s, seq()])


func t_dialog_buy() -> void:
	cur = "FT-03 §4.2"
	var dir := fresh("t42-expansion")
	var w: Dictionary = MakeSave.write(cat, PackedStringArray(["--verification-dir=" + dir]), "expansion")
	if not ok("expansion preset save written to the verification dir", w["ok"], w.get("error", "")):
		return
	_seed_nav_claimed(dir)
	await mount(dir, WINDOWS[0], 125)
	if not ok("expansion save ready", m.session.state == "ready", m.session.message):
		return
	var d = m.dialog
	var s := seq()
	eq("starts with 64 buildable cells and 2000 C", [World.land_cells(cat, m.session.world, "F01"), coins()], [64, 2000])
	m.exp_box.get_node("Exp_F01-E1").pressed.emit()
	ok("E1 purchasable: no reasons, confirm enabled", d.visible and not d.ok_btn.disabled and not d.problems.visible, d.problems.text)
	ok("E1 dialog says prerequisites all met, 1508 C left", "\n".join(d.items).contains("前置条件：全部满足") and d.info.text.contains("购买后 1,508") and d.status_line.text.contains("全部满足"), d.info.text)
	d.ok_btn.pressed.emit()
	ok("E1 bought: +41 cells, -492 C, one save, dialog closed",
		not d.visible and World.land_cells(cat, m.session.world, "F01") == 105 and coins() == 1508 and seq() == s + 1, m.notice)
	var e1: Button = m.exp_box.get_node("Exp_F01-E1")
	ok("E1 button shows bought and is disabled", e1.disabled and e1.text.contains("已购"), e1.text)
	m.exp_box.get_node("Exp_F01-E2").pressed.emit()
	ok("E2 purchasable after E1 with T2-00", d.visible and not d.ok_btn.disabled, d.problems.text)
	d.ok_btn.pressed.emit()
	ok("E2 bought: +23 cells (incl. L2), -414 C", World.land_cells(cat, m.session.world, "F01") == 128 and coins() == 1094 and seq() == s + 2, m.notice)
	eq("L2 fragment is buildable after E2", World.land(cat, m.session.world, "F01", 11, 1)["state"], "buildable")
	ok("expansion world valid", World.validate(cat, m.session.world).is_empty(), "")


func rp_u() -> int:
	return Dec.parse(m.session.world["rp_uRP"])["v"]


## FT-04 R2 in the real scene: priority button, research menu, online ticks from frame(),
## the RECOVERING display (commands refused) and the offline report notice.
func t_session_ui() -> void:
	cur = "FT-04 R2 UI"
	var dir := fresh("r2-session")
	var w: Dictionary = MakeSave.write(cat, PackedStringArray(["--verification-dir=" + dir]), "layout")
	if not ok("layout preset save written", w["ok"], w.get("error", "")):
		return
	_seed_nav_claimed(dir)
	await mount(dir, WINDOWS[0], 100)
	if not ok("layout save ready, clocks pinned (no tick on load)", m.session.state == "ready" and m.session.world["t"] == 0, m.session.message):
		return
	eq("RP label and priority button on a new save", [m.top_rp.text, m.prio_btn.text], ["0 研究点", "售电优先（改为科研）"])  # UI-IMPL-R3 S1: was "科研点 0 RP"
	m._fill_research()
	var pm: PopupMenu = m.research_btn.get_popup()
	var i: int = m.research_ids.find("T1-01")
	ok("research menu: T1-01 disabled, names the RP shortfall", i >= 0 and pm.is_item_disabled(i) and pm.get_item_text(i).contains("研究点不足，还差 120 研究点"),
		pm.get_item_text(i) if i >= 0 else str(m.research_ids))
	var s := seq()
	var rev: int = World.field_rec(m.session.world, "F01")["field_rev"]
	m.prio_btn.pressed.emit()
	var fr: Dictionary = World.field_rec(m.session.world, "F01")
	ok("priority -> research: one save, field_rev kept, button flips",
		fr["priority"] == "research" and seq() == s + 1 and fr["field_rev"] == rev and m.prio_btn.text == "科研优先（改为售电）", m.notice)
	for k in 3:
		wall_ms += 1000
		mono_us += 1000000
		await process_frame
	eq("3 s online: t=3, +0.60 RP per tick, RP label floors", [m.session.world["t"], rp_u(), m.top_rp.text], [3, 1800000, "1 研究点"])  # UI-IMPL-R3 S1: was "科研点 1 RP"
	m.session.budget_us = 0
	wall_ms = int(m.session.world["wall_consumed_ms"]) + 200000  # credit comes from the anchor, not from wall_ms
	m.session.resume_hint = true
	await frames(2)  # process_frame resumes before that frame's _process
	ok("resume -> RECOVERING shown with progress, buttons disabled",
		m.session.state == "recovering" and m.top_save.text.begins_with("正在补算离线时间") and m.top_save.text.contains("/ 200 秒") and m.prio_btn.disabled and m.research_btn.disabled,
		"%s | %s" % [m.session.state, m.top_save.text])
	eq("RECOVERING refuses commands", m.session.submit("priority", ["F01", "sale"])["reasons"][0]["code"], "RECOVERING")
	m.session.budget_us = 1000000
	for k in 20:
		if m.session.state != "recovering":
			break
		await process_frame
	ok("catch-up done: ready, t=203, report notice", m.session.state == "ready" and m.session.world["t"] == 203 and m.notice.begins_with("离线经营结果已保存：有效 200 秒"),
		"%s t=%d | %s" % [m.session.state, m.session.world["t"], m.notice])
	m._fill_research()
	i = m.research_ids.find("T1-01")
	ok("T1-01 now researchable", i >= 0 and not pm.is_item_disabled(i), pm.get_item_text(i) if i >= 0 else "")
	var before := rp_u()
	s = seq()
	pm.id_pressed.emit(i)
	ok("research T1-01 from the menu: -120 RP, one save, notice",
		"T1-01" in m.session.world["researched"] and rp_u() == before - 120000000 and seq() == s + 1 and m.notice.begins_with("已研究 T1-01"), m.notice)
