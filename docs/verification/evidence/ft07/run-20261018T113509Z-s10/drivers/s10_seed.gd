extends SceneTree
## FT-07 S10 evidence driver (not product code). Runs on the fixed FT-07 pack with the pinned editor engine:
## --headless --main-pack <app>/Contents/Resources/Energy Factory Formal Test.pck --script <this file>.
## Every res:// path below resolves inside the fixed pack (compiled .gdc via .remap).
##
## --mode=seed --dir=DIR --out=OUT
##     Commits the native session's start world with the packed WorldStore: the FT-03 "layout" preset
##     (build_world copied from tests/formal/ft03_make_save.gd @ 97161ed, which is not in the pack), the same
##     world the S7 synthetic E01 / E02 runs use (ft07_ui_runner.gd layout_save). Real clock (the native app
##     runs on it): wall = now, so a launch right after the seed has a load gap of seconds, no offline card.
## --mode=geo --scratch=DIR --out=OUT
##     Mounts the packed formal_main in a 1280x720 SubViewport at UI 100 % on a layout save in DIR, clocks
##     pinned (no tick), and records what the native step plan needs, in window-content px: every field cell
##     centre and its press point (centre of its part on the map; the initial view shows edge cells only
##     partly), the column header points, the keyboard cursor's first cell, the
##     menu buttons, the layout dialog (draft cells, its buttons), the new-round confirm, the idle / selected /
##     hover texts, and the pan / zoom probes (the cell under a fixed point after a +2-cell pan and after one
##     wheel step); once at UI 100 % and once at UI 125 % (records.geo["100"] / ["125"]).
const Catalog = preload("res://src/formal/content/catalog.gd")
const World = preload("res://src/formal/model/world.gd")
const Commands = preload("res://src/formal/model/commands.gd")
const Codec = preload("res://src/formal/save/codec.gd")
const Store = preload("res://src/formal/save/world_store.gd")
const Main = preload("res://src/formal/formal_main.gd")
const GridBasis = preload("res://src/formal/ui/grid_basis.gd")

var cat
var mode := ""
var dir := ""
var scratch := ""
var out := ""
var results: Array = []
var cur := ""
var records := {}
var wall := 0
var mono := 1000000
var now_ms := 1000000


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--mode="): mode = a.substr(7)
		if a.begins_with("--dir="): dir = a.substr(6)
		if a.begins_with("--scratch="): scratch = a.substr(10)
		if a.begins_with("--out="): out = a.substr(6)
	call_deferred("run")


func ok(label: String, pass_: bool, detail = "") -> bool:
	label = cur + label
	results.append({"name": label, "ok": pass_, "detail": str(detail) if not pass_ else ""})
	if not pass_: print("FAIL ", label, " :: ", detail)
	return pass_


func eq(label: String, a, b) -> bool: return ok(label, a == b, [a, b])


func frames(n: int) -> void:
	for i in n:
		await process_frame


# ---- copied from tests/formal/ft03_make_save.gd @ 97161ed (build_world, preset "layout" only)
static func build_world(cat_, wall_ms: int) -> Dictionary:
	var w := World.new_world(cat_, wall_ms)
	var rc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(Catalog.DEFAULT_DIR.path_join("reference-cases.json")))
	for b in rc["bootstrap_F01"]:
		var r := Commands.build(cat_, w, "F01", b["kind"], int(b["anchor"][0]), int(b["anchor"][1]), int(b["rotation"]))
		if not r["ok"]:
			return {}
		w = r["world"]
	if not World.validate(cat_, w).is_empty():
		return {}
	return w


func commit(d: String, w: Dictionary) -> Dictionary:
	DirAccess.make_dir_recursive_absolute(d)
	for n in DirAccess.get_files_at(d):
		if n.begins_with("world-"):
			return {"ok": false, "error": "dir already holds a save: " + n}
	var store = Store.new(cat, d)
	var o: Dictionary = store.open()
	var c: Dictionary = store.commit(w)
	store.close()
	c["open_status"] = o.get("status")
	return c


func seed_() -> void:
	var t := Store._now_ms()
	var w := build_world(cat, t)
	if not ok("layout preset world built and valid", not w.is_empty()):
		return
	var c := commit(dir, w)
	ok("seed committed (generation 1, new store)", c["ok"] and c.get("open_status") == "new", c)
	records["seed"] = {"dir": dir, "now_ms": t, "wall_consumed_ms": w["wall_consumed_ms"], "coins_uC": w["coins_uC"],
		"researched": w["researched"], "devices": w["devices"].map(func(d): return [d["id"], d["kind"], d["x"], d["y"], d["rot"]]),
		"payload_sha256": Codec.payload_text(w).sha256_text(), "files": Array(DirAccess.get_files_at(dir))}


func coord(c: Vector2i) -> String:
	return GridBasis.coord(c.x, c.y)


## Cell c in window-content px: its centre, and "pt" = the centre of the part of the cell inside the map
## rect (the point the native plan presses / hovers; the initial view shows edge cells only partly).
## pt_on_map: that point hits c on the map.
func centre(v, c: Vector2i) -> Dictionary:
	var r := Rect2(v.basis.cell_rect(c.x, c.y))
	var o: Vector2 = v.get_global_rect().position
	var vis := r.intersection(Rect2(v.map_rect()))
	var local := vis.get_center() if vis.has_area() else r.get_center()
	return {"centre": [o.x + r.get_center().x, o.y + r.get_center().y], "pt": [o.x + local.x, o.y + local.y],
		"visible_px": [vis.size.x, vis.size.y] if vis.has_area() else [0, 0],
		"pt_on_map": vis.has_area() and v.hit_cell(local) == c and Rect2(v.map_rect()).has_point(local)}


func local_of(v, g: Array) -> Vector2:
	return Vector2(g[0], g[1]) - v.get_global_rect().position


func rect(c: Control) -> Array:
	var r := c.get_global_rect()
	return [r.position.x, r.position.y, r.size.x, r.size.y]


func geo() -> void:
	records["geo"] = {}
	for pct in [100, 125]:
		records["geo"][str(pct)] = await geo_one(pct)


func geo_one(pct: int) -> Dictionary:
	cur = "UI %d: " % pct
	var d0 := scratch.path_join("geo-%d" % pct)
	wall = Store._now_ms()
	var w := build_world(cat, wall)
	ok("geo layout world", not w.is_empty())
	ok("geo save committed", commit(d0, w)["ok"])
	var sv := SubViewport.new()
	sv.size = Vector2i(1280, 720)
	root.add_child(sv)
	var m = Main.new()
	m.autostart = false
	sv.add_child(m)
	m.input.clock = func(): return now_ms
	m.session_hook = func(ns):
		ns.wall_clock = func(): return wall
		ns.mono_clock = func(): return mono
	m.boot(PackedStringArray(["--verification-dir=" + d0, "--ui-scale=%d" % pct, "--theme=day"]))
	await frames(3)
	var v = m.view
	var b = v.basis
	var cs: Vector2i = b.cell_size()
	var g := {"window": [1280, 720], "ui_scale_pct": pct, "view_global": rect(v),
		"map_rect_local": [v.map_rect().position.x, v.map_rect().position.y, v.map_rect().size.x, v.map_rect().size.y],
		"field_wh": [b.w, b.h], "cell_px": [cs.x, cs.y], "origin": [b.origin.x, b.origin.y], "zoom_pct": b.zoom_pct(),
		"hdr": [v.hdr_w, v.hdr_h], "cells": {}, "hdr_pts": {}}
	var all_on := true
	for y in b.h:
		for x in b.w:
			var p := centre(v, Vector2i(x, y))
			g["cells"][coord(Vector2i(x, y))] = p
			all_on = all_on and p["pt_on_map"]
	g["all_cells_on_map"] = all_on
	for x in b.w:
		var cx: float = g["cells"][coord(Vector2i(x, 3))]["pt"][0]
		var hp := [cx, v.get_global_rect().position.y + v.hdr_h * 0.5]
		g["hdr_pts"][str(x)] = hp
		ok("header point of column %d is off the map" % x, v.hit_cell(local_of(v, hp)) == GridBasis.NONE, hp)
	# cells the plans press / hover / drop on: a point of the cell on the map, at least 24 px of it visible
	for k in ["C3", "C4", "C5", "D5", "E4", "F7", "F8", "F9", "F10", "G9"]:
		var cc: Dictionary = g["cells"][k]
		ok("cell %s has a point on the map (>= 24 px visible)" % k, cc["pt_on_map"] and cc["visible_px"][0] >= 24 and cc["visible_px"][1] >= 24, cc)
	g["cursor_first"] = coord(v.cursor_clamp(GridBasis.NONE))
	g["cursor_far"] = coord(Vector2i(b.w - 1, b.h - 1))
	g["buttons"] = {}
	for n in m.find_children("*", "Button", true, false):
		if n.is_visible_in_tree() and n.text != "":
			g["buttons"][n.text] = [n.get_global_rect().get_center().x, n.get_global_rect().get_center().y]
	ok("layout button found", g["buttons"].has(m.layout_btn.text), m.layout_btn.text)
	g["layout_btn"] = {"text": m.layout_btn.text, "centre": [m.layout_btn.get_global_rect().get_center().x, m.layout_btn.get_global_rect().get_center().y]}
	# texts the plan expects (packed formal_main, same world)
	var t := {"idle_title": m.panel.title.text, "hover": {}, "hover_all": {}}
	for y in b.h:
		for x in b.w:
			t["hover_all"][coord(Vector2i(x, y))] = m._hover_text(Vector2i(x, y))
	for k in ["C3", "C4", "C5", "F9", "B2", "D5"]:
		t["hover"][k] = t["hover_all"][k]
	m.h_select(1)
	await frames(2)
	t["selected_1_title"] = m.panel.title.text
	t["selected_1_body"] = m.panel.body.text
	m.h_select(0)
	await frames(2)
	t["idle_title_after"] = m.panel.title.text
	g["texts"] = t
	eq("idle panel title", t["idle_title"], "未选中")
	ok("hover C4 names G1 #1", t["hover"]["C4"].contains("#1 G1"), t["hover"]["C4"])
	# pan probe (e02): +2 cells right from the F9 point, then back
	var f9 := local_of(v, g["cells"]["F9"]["pt"])
	var o0: Vector2i = b.origin
	v.pan_by(Vector2(2 * cs.x, 0))
	var pan := {"delta_px": [2 * cs.x, 0], "origin_after": [b.origin.x, b.origin.y], "f9_point_after": m._hover_text(v.hit_cell(f9))}
	v.pan_by(Vector2(-2 * cs.x, 0))
	pan["origin_back"] = [b.origin.x, b.origin.y]
	pan["f9_point_back"] = m._hover_text(v.hit_cell(f9))
	g["pan_probe"] = pan
	ok("pan probe: the cell under the F9 point changes", not pan["f9_point_after"].begins_with("F9 "), pan)
	ok("pan probe: panning back restores the origin", b.origin == o0, pan)
	# zoom probes: one wheel step at P, the cell under P and under Q (the C3 point), then back
	g["zoom_probe"] = {"q_cell": "C3"}
	var q := local_of(v, g["cells"]["C3"]["pt"])
	for pk in ["F8", "F9"]:
		var p := local_of(v, g["cells"][pk]["pt"])
		var zp := {"q_100": m._hover_text(v.hit_cell(q))}
		v.zoom_step(p, 1)
		zp["zoom_pct"] = b.zoom_pct()
		zp["p_cell"] = coord(v.hit_cell(p))
		zp["q_after"] = m._hover_text(v.hit_cell(q))
		v.zoom_step(p, -1)
		zp["zoom_back_pct"] = b.zoom_pct()
		zp["origin_back"] = [b.origin.x, b.origin.y]
		zp["q_back"] = m._hover_text(v.hit_cell(q))
		g["zoom_probe"][pk] = zp
		ok("zoom probe at %s: 125 %%, P stays on %s, Q changes, back restores" % [pk, pk],
			zp["zoom_pct"] == 125 and zp["p_cell"] == pk and zp["q_after"] != zp["q_100"] and zp["zoom_back_pct"] == 100 and b.origin == o0, zp)
	# layout dialog
	m.layout_btn.pressed.emit()
	await frames(2)
	var dlg = m.layout_dlg
	var dv = dlg.dview
	var dg := {"visible": dlg.visible, "dview_global": rect(dv), "cells": {}, "buttons": {}}
	for k in ["C3", "C4", "C5", "F7", "F8"]:
		for y in dv.basis.h:
			for x in dv.basis.w:
				if coord(Vector2i(x, y)) == k:
					dg["cells"][k] = centre(dv, Vector2i(x, y))
	dg["cursor_first"] = coord(dv.cursor_clamp(GridBasis.NONE))
	for n in dlg.find_children("*", "Button", true, false):
		if n.is_visible_in_tree() and n.text != "":
			dg["buttons"][n.text] = [n.get_global_rect().get_center().x, n.get_global_rect().get_center().y]
	var ttl = dlg.get("title")
	dg["title"] = ttl.text if ttl is Label else ""
	dg["close_btn"] = {"text": dlg.close_btn.text, "centre": [dlg.close_btn.get_global_rect().get_center().x, dlg.close_btn.get_global_rect().get_center().y]}
	var df = dlg.get("diff")
	dg["diff_rect"] = rect(df) if df is Control else []
	dg["focus_on_dview"] = sv.gui_get_focus_owner() == dv
	g["dialog"] = dg
	ok("layout dialog opens with the draft view focused", dg["visible"] and dg["focus_on_dview"], dg)
	eq("layout dialog title", dg["title"], "布局（草稿预览，未应用）")
	dlg.close_btn.pressed.emit()
	await frames(2)
	ok("layout dialog closed", not dlg.visible)
	# recorded only (S7 grabbed the map focus here explicitly); the native e02 plan observes it for real
	dg["map_focus_after_close"] = v.has_focus()
	dg["focus_owner_after_close"] = str(sv.gui_get_focus_owner())
	# new-round confirm (E02 Tab test): opened by the round button, closed by its cancel button
	g["round_btn"] = {"text": m.round_btn.text, "centre": [m.round_btn.get_global_rect().get_center().x, m.round_btn.get_global_rect().get_center().y]}
	m.round_btn.pressed.emit()
	await frames(2)
	var cf = m.confirm
	g["confirm"] = {"visible": cf.visible, "title": cf.title.text, "info": cf.info.text, "ok": cf.ok_btn.text,
		"cancel": cf.cancel_btn.text, "focus_inside": sv.gui_get_focus_owner() != null and cf.is_ancestor_of(sv.gui_get_focus_owner())}
	ok("new-round confirm opens with focus inside", g["confirm"]["visible"] and g["confirm"]["focus_inside"], g["confirm"])
	cf.cancel_btn.pressed.emit()
	await frames(2)
	ok("new-round confirm closed by cancel, map focused", not cf.visible and v.has_focus(), str(sv.gui_get_focus_owner()))
	root.remove_child(sv)
	sv.free()
	await process_frame
	return g


func run() -> void:
	cat = Catalog.load_dir()["catalog"]
	if mode == "seed":
		seed_()
	elif mode == "geo":
		await geo()
	else:
		ok("known mode", false, mode)
	var fails := results.filter(func(r): return not r["ok"]).size()
	var f := FileAccess.open(out, FileAccess.WRITE)
	f.store_string(JSON.stringify({"runner": "s10_seed.gd", "mode": mode, "checks": results.size(), "failures": fails,
		"records": records, "results": results}, "  "))
	f.close()
	print("S10 %s checks=%d failures=%d" % [mode, results.size(), fails])
	quit(0 if fails == 0 else 1)
