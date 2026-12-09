extends SceneTree
## UI-LAYOUT-A: table tests of the pure LayoutSpec (no host, no session, no files).
## README values x s; columns tile the body without overlap; map >= 400x300 at 1280/1920 x 100/125/150
## in default / build / selected; fit_pct keeps every field inside the map column.
const Spec = preload("res://src/formal/ui/layout_spec.gd")
const GridBasis = preload("res://src/formal/ui/grid_basis.gd")
var checks := 0
var failures: Array = []
var rows: Array = []
var out := ""

func ok(tag: String, yes: bool, detail = null) -> void:
	checks += 1
	if not yes: failures.append({"tag": tag, "detail": str(detail)})

func _initialize() -> void:
	call_deferred("run")

func r4(r: Rect2) -> Array:
	return [r.position.x, r.position.y, r.size.x, r.size.y]

func run() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="): out = arg.substr(6)
	var readme := {
		# UI-IMPL-R3 R9c (R9d3 §2.1): build column 230 / 260 (was README 208 / 240).
		# UI-IMPL-R3 S1d ledger #21: inspector 330 / 370 from the R3 mockups (was README 300/320, 340/360).
		"narrow": {"top": 56, "nav": 64, "build": 230, "insp": 330, "insp_sel": 330, "status": 40, "margin": 14},
		"wide": {"top": 64, "nav": 72, "build": 260, "insp": 370, "insp_sel": 370, "status": 44, "margin": 18}}
	var fields := {"F01": Vector2i(16, 12), "F02": Vector2i(20, 16), "F03": Vector2i(24, 18),
		"F04": Vector2i(28, 16), "F05": Vector2i(28, 22), "F06": Vector2i(36, 26)}
	for vp in [Vector2(1280, 720), Vector2(1920, 1080)]:
		var cls: String = "narrow" if vp.x < 1600 else "wide"
		ok("%s size class" % vp, Spec.size_class(vp) == cls)
		for pct in [100, 125, 150]:
			var s: float = pct / 100.0
			var m: Dictionary = Spec.metrics(vp, s)
			for k in readme[cls]:
				# R9g-2 (R9d4 §1.1): 1280 x 125 / 150 takes the explicit high-zoom shell; 1920 keeps README x s except
				# the right column 400 / 430 (R9d4 §6).
				var want_k: int = roundi(readme[cls][k] * s)
				if cls == "narrow" and Spec.HZ_NARROW.has(pct):
					want_k = Spec.HZ_NARROW[pct][k]
				elif cls == "wide" and Spec.HZ_WIDE_INSP.has(pct) and k in ["insp", "insp_sel"]:
					want_k = Spec.HZ_WIDE_INSP[pct]
				ok("%dx%d@%d %s = spec value" % [vp.x, vp.y, pct, k], m[k] == want_k, [m[k], want_k])
			for st in [{"name": "default"}, {"name": "build", "build": true}, {"name": "selected", "selected": true}]:
				var tag: String = "%dx%d@%d %s" % [vp.x, vp.y, pct, st["name"]]
				var r: Dictionary = Spec.rects(vp, s, st)
				var parts: Array = ["nav", "build", "map", "inspector"]
				ok(tag + " top/body/status stack", r["top"].end.y == r["body"].position.y and r["body"].end.y == r["status"].position.y and r["status"].end.y == vp.y)
				var x := 0.0
				for p in parts:
					var pr: Rect2 = r[p]
					ok(tag + " " + p + " starts where the previous column ends", is_equal_approx(pr.position.x, x), [p, r4(pr), x])
					ok(tag + " " + p + " spans the body height", pr.position.y == r["body"].position.y and pr.size.y == r["body"].size.y)
					x = pr.end.x
				ok(tag + " columns tile the body width", is_equal_approx(x, vp.x), x)
				for i in parts.size():
					for j in range(i + 1, parts.size()):
						var a: Rect2 = r[parts[i]]
						var b: Rect2 = r[parts[j]]
						ok(tag + " no overlap " + parts[i] + "/" + parts[j], a.size.x == 0 or b.size.x == 0 or not a.intersects(b))
				ok(tag + " map >= 400x300", r["map"].size.x >= 400 and r["map"].size.y >= 300, r4(r["map"]))
				ok(tag + " build column only in build", (r["build"].size.x > 0) == st.has("build"), r4(r["build"]))
				if not r["narrow_inspector"]:
					var want: int = m["insp_sel"] if st.has("selected") else m["insp"]
					ok(tag + " inspector width = README x s", r["inspector"].size.x == want, [r["inspector"].size.x, want])
				else:
					ok(tag + " narrow inspector (D6) only when the map would fall below 560", r["inspector"].size.x == m["insp_narrow"])
				rows.append({"case": tag, "narrow_inspector": r["narrow_inspector"], "top": r4(r["top"]), "nav": r4(r["nav"]),
					"build": r4(r["build"]), "map": r4(r["map"]), "inspector": r4(r["inspector"]), "status": r4(r["status"])})
				if st["name"] == "default":
					# Fit step: the whole field inside the map column minus the safe margin on each side.
					var avail: Vector2 = r["map"].size - Vector2.ONE * 2 * r["margin"]
					for f in fields:
						var fp: int = Spec.fit_pct(fields[f].x, fields[f].y, GridBasis.CW, GridBasis.CH, avail)
						var cw: int = GridBasis.CW * fp / 100
						var ch: int = GridBasis.CH * fp / 100
						ok(tag + " fit " + f + " inside the map", fields[f].x * cw <= avail.x and fields[f].y * ch <= avail.y, [fp, avail])
						var nw: int = GridBasis.CW * (fp + 1) / 100
						var nh: int = GridBasis.CH * (fp + 1) / 100
						ok(tag + " fit " + f + " is the largest whole percent", fp == 150 or fields[f].x * nw > avail.x or fields[f].y * nh > avail.y, fp)
	# R9g-2 (R9d4 §1.1): 1280@150 build keeps the 344 right column (map 624 >= 560); D6 still narrows a sub-560 map.
	var r150: Dictionary = Spec.rects(Vector2(1280, 720), 1.5, {"build": true})
	ok("R9d4: 1280@150 build = build 248 / map 624 / right 344, no D6 narrowing", not r150["narrow_inspector"] and r150["build"].size.x == 248
		and r150["map"].size.x == 624 and r150["inspector"].size.x == 344, [r4(r150["build"]), r4(r150["map"]), r4(r150["inspector"])])
	ok("no world: map takes the body", Spec.rects(Vector2(1280, 720), 1.0, {"has_world": false})["map"].size.x == 1280)
	ok("fit degenerate input", Spec.fit_pct(0, 0, 96, 72, Vector2(100, 100)) == 10)
	var f := FileAccess.open(out, FileAccess.WRITE)
	f.store_string(JSON.stringify({"checks": checks, "failures": failures.size(), "failure_records": failures, "rows": rows}, "  "))
	f.close()
	print("FT10_LAYOUT_SPEC checks=%d failures=%d" % [checks, failures.size()])
	quit(0 if failures.is_empty() else 1)
