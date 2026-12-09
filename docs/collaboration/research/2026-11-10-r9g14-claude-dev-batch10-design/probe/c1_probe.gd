extends "res://tests/formal/ui_r3_s1_runner.gd"
## Batch10 C1 probe (from batch-9 r2_probe) (headless, /tmp runtime only): with the tutorial panel open over the map (as FIRSTRUN-tutorial /
## 12SLOT-tutorial), dump the box rect, the map tool row (title, zoom label, tool buttons), the land chip, the left
## rail and the right column, per window × UI percent. Args: ++ --out=... --scratch=...


func _initialize() -> void:
	var out := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
		elif a.begins_with("--scratch="): scratch = a.substr(10)
	cat = Catalog.load_dir()["catalog"]
	eco = Econ.load_dir()["eco"]
	await process_frame
	var res: Array = []
	for win in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
		for pct in [100, 125, 150]:
			await mount_world("r2-%d-%d" % [win.x, pct], demo_world(), win, pct)
			await ticks(2)
			fm._open_tutorial()
			await still_frames(3)
			var tp = fm.tutorial_panel
			var rec := {"win": win.x, "pct": pct, "box": _r(tp.box), "cc": _r(tp._cc), "title": _r(fm.field_title), "title_text": fm.field_title.text,
				"map_tools": _r(fm.map_tools), "zoom_label": _r(fm.zoom_label), "fit_btn": _r(fm.fit_btn), "layout_btn": _r(fm.layout_btn),
				"land_chip": _r(fm.land_chip) if fm.land_chip.is_visible_in_tree() else null, "nav": _r(fm.nav_rail), "inspector": _r(fm.inspector),
				"map_area": _r(fm.map_area), "status": _r(fm.get_node("Root/StatusBar")), "topbar_end": 0, "c1": tp.c1_placed, "c1_area": [tp.c1_area().position.x, tp.c1_area().position.y, tp.c1_area().end.x, tp.c1_area().end.y], "scroll": _r(tp.scroll), "cut": b8_cut_lines(tp.scroll)[2]}
			res.append(rec)
			await unmount_fm()
			_release_holder()
	var f := FileAccess.open(out, FileAccess.WRITE)
	f.store_string(JSON.stringify(res, " "))
	f.close()
	quit(0)


func _r(c: Control) -> Array:
	var g := c.get_global_rect()
	return [snappedf(g.position.x, 0.1), snappedf(g.position.y, 0.1), snappedf(g.end.x, 0.1), snappedf(g.end.y, 0.1)]
