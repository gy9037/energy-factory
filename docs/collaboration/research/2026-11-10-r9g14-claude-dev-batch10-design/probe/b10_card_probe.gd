extends "res://tests/formal/ui_r3_s1_runner.gd"
## Batch10 B1/A1 probe (headless, /tmp runtime only): at the screenshot moment of each listed variant, dump every visible
## whole-line ScrollContainer: rect, clip margin, the visible rect (b8_cut_lines), the unit boxes near the edge, and every
## visible card (PanelContainer that is not a leaf chip) inside the content: rect, first text line box, whether the card
## is cut by the visible bottom, the SupplyPath rows, and (layout diff list) each row label rect + text head.
## Args: ++ --out=... --scratch=... --pv=PAGE@W@PCT,...

var pvs: Array = []


func _initialize() -> void:
	var out := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
		elif a.begins_with("--scratch="): scratch = a.substr(10)
		elif a.begins_with("--pv="): pvs = Array(a.substr(5).split(","))
	cat = Catalog.load_dir()["catalog"]
	eco = Econ.load_dir()["eco"]
	await process_frame
	var res: Array = []
	for pv in pvs:
		var p: PackedStringArray = pv.split("@")
		var win := Vector2i(1280, 720) if p[1] == "1280" else Vector2i(1920, 1080)
		await stage_page(p[0], win, int(p[2]), "day")
		await still_frames(3)
		res.append({"pv": pv, "areas": dump_areas()})
		await unmount_fm()
		_release_holder()
	var f := FileAccess.open(out, FileAccess.WRITE)
	f.store_string(JSON.stringify(res, " "))
	f.close()
	quit(0)


func _r(c: Control) -> Array:
	var g := c.get_global_rect()
	return [snappedf(g.position.x, 0.1), snappedf(g.position.y, 0.1), snappedf(g.size.x, 0.1), snappedf(g.size.y, 0.1)]


func dump_areas() -> Array:
	var out: Array = []
	for sc in fm.find_children("*", "ScrollContainer", true, false):
		if not sc.is_visible_in_tree() or not sc.has_meta("whole_lines"):
			continue
		var res := b8_cut_lines(sc)
		var r: Rect2 = res[0]
		var content: Control = sc.get_child(0)
		var y0: float = content.get_global_rect().position.y
		var boxes: Array = []
		for b in R3S.whole_line_boxes(sc):
			boxes.append([snappedf(b[0] + y0, 0.1), snappedf(b[1] + y0, 0.1)])
		var cards: Array = []
		for pc in content.find_children("*", "PanelContainer", true, false):
			if not pc.is_visible_in_tree() or R3S._leaf_chip(pc):
				continue
			var g: Rect2 = pc.get_global_rect()
			var first := {}
			for l in pc.find_children("*", "Label", true, false):
				if l.is_visible_in_tree() and l.text != "":
					first = {"text": l.text.left(12), "rect": _r(l)}
					break
			var sb: StyleBox = pc.get_theme_stylebox("panel")
			var c := {"name": str(pc.name), "path": str(content.get_path_to(pc)), "rect": _r(pc), "first_label": first,
				"sb_top": sb.get_margin(SIDE_TOP) if sb else 0.0, "sb_class": sb.get_class() if sb else "",
				"cut_by_bottom": g.position.y < r.end.y - 0.5 and g.end.y > r.end.y + 0.5,
				"below": g.position.y >= r.end.y - 0.5}
			if pc.get("grid") != null and pc.get("nodes") != null:
				c["rows"] = [_r(pc.nodes[0]), _r(pc.nodes[5])]
			cards.append(c)
		var rows: Array = []
		if str(sc.get_parent().name).contains("差额") or str(sc.name).to_lower().contains("diff"):
			for l in content.find_children("*", "Label", true, false):
				if l.is_visible_in_tree():
					rows.append({"text": l.text.left(24), "rect": _r(l), "lines": l.get_visible_line_count(), "lh": l.get_line_height()})
		out.append({"name": str(sc.get_parent().name), "sc_name": str(sc.name), "sc": _r(sc), "clip": _r(sc.get_parent()),
			"margin": sc.get_meta("whole_lines"), "pad": sc.get_meta("whole_lines_pad", 0.0), "visible": [r.position.y, r.end.y],
			"cut": res[2], "boxes": boxes, "cards": cards, "diff_rows": rows})
	return out
