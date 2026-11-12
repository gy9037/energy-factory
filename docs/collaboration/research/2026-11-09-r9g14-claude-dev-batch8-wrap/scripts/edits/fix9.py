p="tests/formal/ft10_12slot_runner.gd"
s=open(p,encoding="utf-8").read()
a='''## R9g14b8 B2: luminance jumps (> 51 / 255)'''
b='''## R9g14b8 B2: true when the edge row of a visible rect is hidden under a panel of another full-window layer (an
## information page, the layout dialog, a modal box: drawn later, sharing only the main window with the area) — the
## area is not on screen there, so the PNG row shows that layer, not the area (recorded, not pixel-checked).
func b8_edge_covered(sc: ScrollContainer, r: Rect2, y: float) -> bool:
	var row := Rect2(r.position.x, y - 1.0, r.size.x, 1.0)
	for c in fm.find_children("*", "Control", true, false):
		if not (c is PanelContainer or c is Panel) or not c.is_visible_in_tree() or c.is_ancestor_of(sc) or not b8_drawn_after(c, sc):
			continue
		var lca := b8_common(c, sc)
		if lca != null and lca != fm and not lca.is_ancestor_of(fm):
			continue
		if b8_clipped(c).grow(0.5).encloses(row):
			return true
	return false


## R9g14b8 B2: luminance jumps (> 51 / 255)'''
assert s.count(a)==1; s=s.replace(a,b)
a='''		var row := {"area": str(sc.get_path()).right(60), "visible": [r.position.x, r.position.y, r.size.x, r.size.y],
			"scroll": sc.scroll_vertical, "edges": res[1], "cut": res[2], "ink": {}}
		for e in res[1]:
			row["ink"][e[0]] = b8_edge_ink(img, r, e[0]) if r.size.y >= 1.0 else 0'''
b='''		var row := {"area": str(sc.get_path()).right(60), "visible": [r.position.x, r.position.y, r.size.x, r.size.y],
			"scroll": sc.scroll_vertical, "edges": res[1], "cut": res[2], "ink": {}, "covered": {}}
		for e in res[1]:
			if r.size.y >= 1.0 and b8_edge_covered(sc, r, e[1] if e[0] == "bottom" else e[1] + 1.0):
				row["covered"][e[0]] = true
				continue
			row["ink"][e[0]] = b8_edge_ink(img, r, e[0]) if r.size.y >= 1.0 else 0'''
assert s.count(a)==1; s=s.replace(a,b)
open(p,"w",encoding="utf-8").write(s)
