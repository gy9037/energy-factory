extends SceneTree
## FT-03 headless model/save runner: T-01..T-09 (FT-03 kickoff checklist §9), plus the regressions
## for the independent review findings F03-01..F03-06 (research/2026-10-14-FT03-independent-review.md).
## Run: HOME=/tmp/godot-home Godot --headless --path <worktree> --script tests/formal/ft03_model_runner.gd \
##        ++ --scratch=<abs dir outside default user dirs> --out=<abs json path>
## Against an exported package (tests/ is not in the pck, so the fixture comes from the worktree):
##      Godot --headless --main-pack <pck> --script <abs path of this file> \
##        ++ --scratch=<abs dir> --out=<abs json path> --fixture-dir=<worktree>/tests/formal/fixtures
## Writes only below --scratch and to --out. Exit code 0 only if every check passed.

const Catalog = preload("res://src/formal/content/catalog.gd")
const Shapes = preload("res://src/formal/model/shapes.gd")
const World = preload("res://src/formal/model/world.gd")
const Commands = preload("res://src/formal/model/commands.gd")
const Dec = preload("res://src/formal/model/dec.gd")
const Codec = preload("res://src/formal/save/codec.gd")
const WorldStore = preload("res://src/formal/save/world_store.gd")
const Session = preload("res://src/formal/session/session.gd")
const SaveRoot = preload("res://src/formal/save/save_root.gd")

var cat
var results: Array = []
var cur := ""
var fixture_dir := "res://tests/formal/fixtures"


func _initialize() -> void:
	var scratch := ""
	var out := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--scratch="):
			scratch = a.substr(10)
		elif a.begins_with("--out="):
			out = a.substr(6)
		elif a.begins_with("--fixture-dir="):
			fixture_dir = a.substr(14)
	var t0 := Time.get_ticks_msec()
	var lr: Dictionary = Catalog.load_dir()
	cur = "T-00"
	ok("catalog loads and catalog_sha256 matches", lr["ok"] and lr["catalog"].catalog_sha256 == Catalog.CATALOG_SHA, str(lr["error_file"]) + " " + str(lr["error"]))
	if not lr["ok"]:
		_finish(out, t0)
		return
	cat = lr["catalog"]
	ok("22 kinds / 6 fields / 16 nodes", cat.kind_order.size() == 22 and cat.field_order.size() == 6 and cat.node_order.size() == 16, "")
	t01()
	t02_t03()
	t04()
	t05()
	t06()
	t07()
	t08()
	r02_catchup()
	r04_ids()
	r05_literals()
	if scratch != "":
		t09(scratch)
		r01_links(scratch)
		r03_versions(scratch)
		r06_seq(scratch)
	else:
		cur = "T-09"
		ok("scratch dir given", false, "T-09 needs ++ --scratch=<abs>")
	_finish(out, t0)


func _finish(out: String, t0: int) -> void:
	var fails := 0
	for r in results:
		if not r["ok"]:
			fails += 1
			print("FAIL ", r["id"], " ", r["name"], " :: ", r["detail"])
	var summary := {"runner": "tests/formal/ft03_model_runner.gd", "checks": results.size(), "failures": fails,
		"elapsed_ms": Time.get_ticks_msec() - t0, "engine": Engine.get_version_info()["string"], "results": results}
	if out != "":
		var f := FileAccess.open(out, FileAccess.WRITE)
		f.store_string(JSON.stringify(summary, " ", false))
		f.close()
	print("FT03_MODEL checks=%d failures=%d elapsed_ms=%d" % [results.size(), fails, summary["elapsed_ms"]])
	quit(0 if fails == 0 else 1)


func ok(name: String, cond: bool, detail = "") -> bool:
	results.append({"id": cur, "name": name, "ok": cond, "detail": str(detail)})
	return cond


func eq(name: String, got, want) -> bool:
	return ok(name, got == want, "got=%s want=%s" % [str(got), str(want)])


static func codes(reasons: Array) -> Array:
	var out: Array = []
	for r in reasons:
		out.append(r["code"] + ("" if r["arg"] == null else ":" + str(r["arg"])))
	out.sort()
	return out


func ref_cases() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(Catalog.DEFAULT_DIR.path_join("reference-cases.json")))


## World with field fid enabled, its first n expansions bought; optional all tech and coins (C).
func staged(fid: String, n: int, all_tech := false, coins_C := -1) -> Dictionary:
	var w := World.new_world(cat, 0)
	var fr := World.field_rec(w, fid)
	fr["enabled"] = true
	for i in n:
		fr["expansions_bought"].append(cat.fields[fid]["expansions"][i])
	if all_tech:
		w["researched"] = cat.node_order.duplicate()
	if coins_C >= 0:
		w["coins_uC"] = Dec.fmt(coins_C * Dec.UC_PER_C)
	return w


func bootstrap() -> Dictionary:
	var w := World.new_world(cat, 0)
	for b in ref_cases()["bootstrap_F01"]:
		var r := Commands.build(cat, w, "F01", b["kind"], int(b["anchor"][0]), int(b["anchor"][1]), int(b["rotation"]))
		if not r["ok"]:
			push_error("bootstrap build failed " + str(r["reasons"]))
			return {}
		w = r["world"]
	return w


func occupied(w: Dictionary, fid: String) -> int:
	var n := 0
	for v in World.occupancy(cat, w, fid):
		if v != 0:
			n += 1
	return n


func coins_C(w: Dictionary) -> int:
	return Dec.coins_floor_C(World.coins_uC(w))


# ---------------------------------------------------------------- T-01
func t01() -> void:
	cur = "T-01"
	var distinct_bad := []
	var want_distinct := {"one": 1, "square4": 1, "v2": 2, "v3": 2, "v4": 2, "rect6": 2, "L3": 4, "T4": 4}
	for k in cat.kind_order:
		var four: Array = cat.kinds[k]["cells"]
		var back := Shapes.rot90(four[3])
		ok("%s four rotations close" % k, back == four[0], str(back))
		var seen := {}
		for r in 4:
			var c: Array = four[r]
			var mnx := 99
			var mny := 99
			for v in c:
				mnx = mini(mnx, v.x)
				mny = mini(mny, v.y)
			if not (mnx == 0 and mny == 0 and c.size() == four[0].size() and cat.size(k, r) == Shapes.bbox(c)):
				ok("%s r%d normalised" % [k, r], false, str(c))
			seen[str(c)] = true
		if seen.size() != want_distinct[cat.kinds[k]["shape_name"]]:
			distinct_bad.append(k)
	ok("distinct footprints per shape (one/sq4=1, v2/v3/v4/rect6=2, L3/T4=4)", distinct_bad.is_empty(), str(distinct_bad))
	# G1-FOOTPRINT-1X1: G1 r0 is now the single cell (0,0); every rotation is the same one cell.
	eq("G1 r0..r3 all the single cell", [cat.cells("G1", 0), cat.cells("G1", 1), cat.cells("G1", 2), cat.cells("G1", 3)],
		[[Vector2i(0, 0)], [Vector2i(0, 0)], [Vector2i(0, 0)], [Vector2i(0, 0)]])
	eq("G1 size r0..r3 all 1x1", [cat.size("G1", 0), cat.size("G1", 1), cat.size("G1", 2), cat.size("G1", 3)],
		[Vector2i(1, 1), Vector2i(1, 1), Vector2i(1, 1), Vector2i(1, 1)])
	eq("G1 shape_name is one", cat.kinds["G1"]["shape_name"], "one")
	eq("v3 r1 is horizontal (C2 still v3)", cat.cells("C2", 1), [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0)])
	eq("L3 r1 = r90 formula", cat.cells("G4", 1), [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1)])
	eq("T4 r1", cat.cells("C3", 1), [Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(1, 2)])


# ---------------------------------------------------------------- T-02 / T-03
func t02_t03() -> void:
	var fx = JSON.parse_string(FileAccess.get_file_as_string(fixture_dir.path_join("ft01_layout_proofs.json")))
	cur = "T-02"
	ok("fixture loaded", typeof(fx) == TYPE_DICTIONARY, "")
	for proof in fx["field_layout_proofs"]:
		var fid: String = proof["field"]
		var stages: Array = proof["stages"]
		for si in stages.size():
			var st: Dictionary = stages[si]
			var w := staged(fid, si)
			cur = "T-02"
			eq("%s %s land cells" % [fid, st["stage"]], World.land_cells(cat, w, fid), int(st["land_cells"]))
			var mism: Array = []
			var fw: int = cat.fields[fid]["w"]
			var fh: int = cat.fields[fid]["h"]
			for k in st["legal_anchor_counts"]:
				var want: Array = st["legal_anchor_counts"][k]
				for r in 4:
					var n := 0
					for y in fh:
						for x in fw:
							if Commands.placement_reasons(cat, w, fid, k, x, y, r).is_empty():
								n += 1
					if n != int(want[r]):
						mism.append("%s r%d got %d want %d" % [k, r, n, int(want[r])])
			ok("%s %s legal anchor counts, %d kinds x 4 rotations" % [fid, st["stage"], st["legal_anchor_counts"].size()], mism.is_empty(), str(mism))
			cur = "T-03"
			if st.has("new_layout_proofs"):
				var eid: String = cat.fields[fid]["expansions"][si - 1]
				for p in st["new_layout_proofs"]:
					var wa := staged(fid, si, true, 1000000)
					var b := Commands.build(cat, wa, fid, p["building"], int(p["anchor"][0]), int(p["anchor"][1]), int(p["rotation"]))
					var c := Commands.build(cat, b["world"], fid, p["cooler"], int(p["cooler_anchor"][0]), int(p["cooler_anchor"][1]), 0) if b["ok"] else b
					# new_cells_used (FT-01 checks) counts the building's own cells on the new segment.
					var used := 0
					if c["ok"]:
						for cell in World.placed_cells(cat, p["building"], int(p["anchor"][0]), int(p["anchor"][1]), int(p["rotation"])):
							if World.land(cat, c["world"], fid, cell.x, cell.y)["eid"] == eid:
								used += 1
					ok("%s %s new layout %s@%s r%d + %s@%s legal, new cells %d" % [fid, st["stage"], p["building"], str(p["anchor"]), int(p["rotation"]), p["cooler"], str(p["cooler_anchor"]), int(p["new_cells_used"])],
						b["ok"] and c["ok"] and used == int(p["new_cells_used"]), "b=%s c=%s used=%d" % [str(codes(b["reasons"])), str(codes(c["reasons"])), used])
	cur = "T-03"
	# Independent recount of every zone from the mask rows (catalog also enforces this at load).
	var raw = JSON.parse_string(FileAccess.get_file_as_string(Catalog.DEFAULT_DIR.path_join("fields.json")))
	for f in raw["fields"]:
		var rows: Array = f["mask_rows"]
		var cnt := {}
		for row in rows:
			for ch in String(row):
				cnt[ch] = cnt.get(ch, 0) + 1
		var good: bool = cnt.get("0", 0) == int(f["initial_buildable_cells"])
		var det := "%s init %d" % [f["id"], cnt.get("0", 0)]
		for e in f["expansions"]:
			var n: int = cnt.get(e["zone"], 0)
			good = good and n == int(e["new_buildable_cells"]) and int(e["cost_C"]) == n * int(e["unit_C"])
			det += " %s %d×%d=%d" % [e["id"], n, int(e["unit_C"]), int(e["cost_C"])]
		ok("%s mask zones and expansion costs (data layer)" % f["id"], good, det)
	eq("F01 E1 cells/cost", [cat.expansions["F01-E1"]["cells"], cat.expansions["F01-E1"]["cost_C"]], [41, 492])
	eq("F01 E2 cells/cost", [cat.expansions["F01-E2"]["cells"], cat.expansions["F01-E2"]["cost_C"]], [23, 414])


# ---------------------------------------------------------------- T-04
func t04() -> void:
	cur = "T-04"
	var w := World.new_world(cat, 0)
	eq("new world validates", World.validate(cat, w), [])
	eq("new world coins 2000 C", coins_C(w), 2000)
	eq("new world F01 land 64, no devices", [World.land_cells(cat, w, "F01"), w["devices"].size()], [64, 0])
	var initial_ok := true
	for y in 12:
		for x in 16:
			var b: bool = World.land(cat, w, "F01", x, y)["state"] == "buildable"
			if b != (x >= 2 and x <= 9 and y >= 2 and y <= 9):
				initial_ok = false
	ok("initial land is exactly C3–J10 (x 2–9, y 2–9)", initial_ok)
	var bw := bootstrap()
	ok("Appendix E bootstrap builds", not bw.is_empty())
	if bw.is_empty():
		return
	eq("bootstrap 8 devices / 17 cells (G1 1x1)", [bw["devices"].size(), occupied(bw, "F01")], [8, 17])
	eq("bootstrap remaining 980 C (spent 1020)", coins_C(bw), 980)
	eq("bootstrap validates", World.validate(cat, bw), [])
	eq("ids 1..8, next 9", [bw["devices"][0]["id"], bw["devices"][7]["id"], bw["next_device_id"]], [1, 8, 9])
	eq("field_rev = 8", World.field_rec(bw, "F01")["field_rev"], 8)
	# A second legal 3/4-cell layout using r1/r2/r3 (same eight kinds).
	var alt := [["G1", 2, 2, 1], ["C1", 2, 3, 0], ["N1", 5, 3, 2], ["N2", 7, 2, 3], ["N3", 7, 3, 3],
		["N4", 2, 6, 3], ["U1", 6, 6, 0], ["R1", 7, 6, 0]]
	var aw := World.new_world(cat, 0)
	var all_ok := true
	for a in alt:
		var r := Commands.build(cat, aw, "F01", a[0], a[1], a[2], a[3])
		all_ok = all_ok and r["ok"]
		if r["ok"]:
			aw = r["world"]
	ok("alternative rotated layout builds", all_ok)
	eq("alternative: 17 cells, 980 C, valid", [occupied(aw, "F01"), coins_C(aw), World.validate(cat, aw)], [17, 980, []])
	ok("alternative occupancy differs from Appendix E", World.occupancy(cat, aw, "F01") != World.occupancy(cat, bw, "F01"))


# ---------------------------------------------------------------- T-05
func t05() -> void:
	cur = "T-05"
	var w0 := bootstrap()
	var poor: Dictionary = w0.duplicate(true)
	poor["coins_uC"] = Dec.fmt(10 * Dec.UC_PER_C)
	var cases := [
		["build out of field + rock (N4 v3 spans past the edge)", w0, "build", ["F01", "N4", 15, 10, 0], ["OUT_OF_FIELD", "TERRAIN"]],
		["build on rock", w0, "build", ["F01", "C1", 0, 0, 0], ["TERRAIN"]],
		["build on unpurchased E1", w0, "build", ["F01", "C1", 1, 1, 0], ["UNPURCHASED:F01-E1"]],
		["build on unpurchased E2", w0, "build", ["F01", "C1", 11, 1, 0], ["UNPURCHASED:F01-E2"]],
		["build overlapping G1", w0, "build", ["F01", "C1", 2, 2, 0], ["OCCUPIED:1"]],
		["build overlapping two devices", w0, "build", ["F01", "N1", 3, 2, 0], ["OCCUPIED:2", "OCCUPIED:3"]],
		["build without tech", w0, "build", ["F01", "C2", 9, 7, 0], ["TECH_MISSING:T2-00"]],
		["build without tech and coins", w0, "build", ["F01", "G4", 8, 8, 0], ["COINS_SHORT:420", "TECH_MISSING:T2-00"]],
		["build without coins", poor, "build", ["F01", "G1", 9, 7, 0], ["COINS_SHORT:350"]],
		["build: every reason listed", poor, "build", ["F01", "G4", 9, 9, 0], ["COINS_SHORT:1390", "TECH_MISSING:T2-00", "UNPURCHASED:F01-E1"]],
		["build on disabled field", w0, "build", ["F02", "C1", 1, 4, 0], ["FIELD_DISABLED:F02"]],
		["move onto rock + unpurchased (N4 v3 spans both)", w0, "move", [6, 4, 5, 0, 1, 0, 0], ["TERRAIN", "UNPURCHASED:F01-E1"]],
		["move onto other device (C1 at D3)", w0, "move", [1, 2, 2, 0, 3, 2, 0], ["OCCUPIED:2"]],
		["move rotate into device (N2 onto N3)", w0, "move", [4, 6, 2, 0, 6, 2, 1], ["OCCUPIED:5"]],
		["move stale from", w0, "move", [1, 3, 2, 0, 9, 2, 0], ["STALE:1"]],
		["move missing device", w0, "move", [99, 2, 2, 0, 9, 2, 0], ["NOT_FOUND:99"]],
		["move no change", w0, "move", [1, 2, 2, 0, 2, 2, 0], ["NO_CHANGE:1"]],
		["buy E1 without T1-01", w0, "buy", ["F01", "F01-E1"], ["TECH_MISSING:T1-01"]],
		["buy E2 without E1/T2-00", w0, "buy", ["F01", "F01-E2"], ["PREREQ_MISSING:F01-E1", "TECH_MISSING:T2-00"]],
		["buy E1 poor, no tech", poor, "buy", ["F01", "F01-E1"], ["COINS_SHORT:482", "TECH_MISSING:T1-01"]],
	]
	for c in cases:
		var w: Dictionary = c[1]
		var before := Codec.envelope_bytes(w).hex_encode().sha256_text()
		var a: Array = c[3]
		var r: Dictionary
		match c[2]:
			"build":
				r = Commands.build(cat, w, a[0], a[1], a[2], a[3], a[4])
			"move":
				r = Commands.move(cat, w, a[0], a[1], a[2], a[3], a[4], a[5], a[6])
			"buy":
				r = Commands.buy_expansion(cat, w, a[0], a[1])
		var after := Codec.envelope_bytes(w).hex_encode().sha256_text()
		var want: Array = c[4].duplicate()
		want.sort()
		ok(c[0], not r["ok"] and is_same(r["world"], w) and before == after and codes(r["reasons"]) == want,
			"ok=%s same=%s bytes_same=%s reasons=%s want=%s" % [r["ok"], is_same(r["world"], w), before == after, str(codes(r["reasons"])), str(want)])


# ---------------------------------------------------------------- T-06
func t06() -> void:
	cur = "T-06"
	var w := bootstrap()
	var d := World.device(w, 1)
	d["level"] = 2
	d["heat_mH"] = 12345
	d["life_ms"] = 1000
	d["status"] = "normal_expired"
	d["expired_t"] = 7
	d["repair"] = {"kind": "normal", "end_t": 99, "paid_C": 432}
	d["gen_on"] = false
	d["paid_C"] = 333
	eq("constructed test state validates", World.validate(cat, w), [])
	var steps := [[9, 2, 0], [2, 9, 1], [7, 8, 3]]
	var prev := w
	for s in steps:
		var pd := World.device(prev, 1)
		var r := Commands.move(cat, prev, 1, pd["x"], pd["y"], pd["rot"], s[0], s[1], s[2])
		if not ok("move G1 -> %s" % str(s), r["ok"], str(codes(r["reasons"]))):
			return
		var nd := World.device(r["world"], 1)
		var same := true
		for col in World.COLS:
			if col in ["x", "y", "rot"]:
				continue
			if nd[col] != pd[col]:
				same = false
		ok("move %s keeps every non-position column" % str(s), same and [nd["x"], nd["y"], nd["rot"]] == s, str(nd))
		eq("device count and order unchanged", r["world"]["devices"].map(func(x): return x["id"]), prev["devices"].map(func(x): return x["id"]))
		eq("field_rev +1", World.field_rec(r["world"], "F01")["field_rev"], World.field_rec(prev, "F01")["field_rev"] + 1)
		eq("coins unchanged by move", r["world"]["coins_uC"], prev["coins_uC"])
		eq("valid after move", World.validate(cat, r["world"]), [])
		prev = r["world"]
	# G6 carries and S1 stock survive moves.
	var g := staged("F01", 2, true, 100000)
	var b := Commands.build(cat, g, "F01", "G6", 11, 4, 0)
	b = Commands.build(cat, b["world"], "F01", "S1", 9, 9, 0)
	if not ok("build G6 + S1 on bought land", b["ok"], str(codes(b["reasons"]))):
		return
	var gw: Dictionary = b["world"]
	World.device(gw, 1)["carry_heat"] = 123
	World.device(gw, 1)["carry_life"] = World.G6_D - 1
	World.device(gw, 2)["stock_mE"] = 4567
	var m1 := Commands.move(cat, gw, 1, 11, 4, 0, 12, 7, 1)
	var m2 := Commands.move(cat, m1["world"], 2, 9, 9, 0, 9, 8, 2) if m1["ok"] else m1
	ok("G6 carry and S1 stock preserved", m2["ok"] and World.device(m2["world"], 1)["carry_heat"] == 123 and World.device(m2["world"], 1)["carry_life"] == World.G6_D - 1 and World.device(m2["world"], 2)["stock_mE"] == 4567, str(codes(m2["reasons"])))


# ---------------------------------------------------------------- T-07
func t07() -> void:
	cur = "T-07"
	var w := bootstrap()
	var a := Commands.move(cat, w, 1, 2, 2, 0, 9, 2, 0)
	var b := Commands.move(cat, a["world"], 1, 2, 2, 0, 9, 2, 0)
	ok("repeat move applies once (second is STALE)", a["ok"] and not b["ok"] and codes(b["reasons"]) == ["STALE:1"] and is_same(b["world"], a["world"]), str(codes(b["reasons"])))
	var e := staged("F01", 0)
	e["researched"].append("T1-01")
	var p1 := Commands.buy_expansion(cat, e, "F01", "F01-E1")
	var p2 := Commands.buy_expansion(cat, p1["world"], "F01", "F01-E1")
	ok("repeat buy applies once (ALREADY_BOUGHT, charged once)", p1["ok"] and not p2["ok"] and codes(p2["reasons"]) == ["ALREADY_BOUGHT:F01-E1"] and coins_C(p2["world"]) == 2000 - 492, "%s coins=%d" % [str(codes(p2["reasons"])), coins_C(p2["world"])])
	var c := Commands.build(cat, w, "F01", "C1", 9, 2, 0)
	var c2 := Commands.build(cat, c["world"], "F01", "C1", 9, 2, 0)
	ok("repeat build at same cell fails on occupancy", c["ok"] and not c2["ok"] and codes(c2["reasons"]) == ["OCCUPIED:9"], str(codes(c2["reasons"])))


# ---------------------------------------------------------------- T-08
func t08() -> void:
	cur = "T-08"
	var w := World.new_world(cat, 0)
	var r := Commands.buy_expansion(cat, w, "F01", "F01-E1")
	eq("E1 refused without T1-01", codes(r["reasons"]), ["TECH_MISSING:T1-01"])
	w["researched"].append("T1-01")
	r = Commands.buy_expansion(cat, w, "F01", "F01-E1")
	ok("E1 bought", r["ok"], str(codes(r["reasons"])))
	var w1: Dictionary = r["world"]
	eq("E1: -492 C, 105 cells, field_rev 1", [coins_C(w1), World.land_cells(cat, w1, "F01"), World.field_rec(w1, "F01")["field_rev"]], [1508, 105, 1])
	r = Commands.buy_expansion(cat, w1, "F01", "F01-E2")
	eq("E2 refused without T2-00", codes(r["reasons"]), ["TECH_MISSING:T2-00"])
	var no_e1: Dictionary = w.duplicate(true)
	no_e1["researched"].append("T2-00")
	r = Commands.buy_expansion(cat, no_e1, "F01", "F01-E2")
	eq("E2 refused without E1", codes(r["reasons"]), ["PREREQ_MISSING:F01-E1"])
	w1["researched"].append("T2-00")
	r = Commands.buy_expansion(cat, w1, "F01", "F01-E2")
	ok("E2 bought", r["ok"], str(codes(r["reasons"])))
	var w2: Dictionary = r["world"]
	eq("E2: -414 C, 128 cells, field_rev 2", [coins_C(w2), World.land_cells(cat, w2, "F01"), World.field_rec(w2, "F01")["field_rev"]], [1094, 128, 2])
	eq("E2 detached cell L2 (11,1) buildable", World.land(cat, w2, "F01", 11, 1)["state"], "buildable")
	eq("valid after both", World.validate(cat, w2), [])
	var poor: Dictionary = w.duplicate(true)
	poor["coins_uC"] = "400000000"
	eq("E1 coins short lists shortfall 92 C", codes(Commands.buy_expansion(cat, poor, "F01", "F01-E1")["reasons"]), ["COINS_SHORT:92"])
	eq("E1 on F02 rejected as unknown", codes(Commands.buy_expansion(cat, w, "F02", "F01-E1")["reasons"]), ["UNKNOWN_EXPANSION:F01-E1"])


# ---------------------------------------------------------------- T-09
func files_of(dir: String) -> Array:
	var out: Array = []
	var d := DirAccess.open(dir)
	if d == null:
		return out
	for n in d.get_files():
		out.append(n)
	for n in d.get_directories():
		for m in files_of(dir.path_join(n)):
			out.append(n + "/" + m)
	out.sort()
	return out


func snapshot(dir: String) -> Dictionary:
	var s := {}
	for n in files_of(dir):
		s[n] = FileAccess.get_sha256(dir.path_join(n))
	return s


func fresh(scratch: String, name: String) -> String:
	var d := scratch.path_join(name)
	if DirAccess.dir_exists_absolute(d):
		for n in files_of(d):
			DirAccess.remove_absolute(d.path_join(n))
		for sub in ["quarantine", "writer.lock"]:
			DirAccess.remove_absolute(d.path_join(sub))
	DirAccess.make_dir_recursive_absolute(d)
	return d


func start_session(dir: String):
	var s = Session.new()
	# FT-04 sessions run time from their clocks. Both are pinned at 0 here, so now - anchor is 0 for
	# every save (no catch-up) and frame() is never called (no online tick); time is FT-04's runner.
	s.wall_clock = func(): return 0
	s.mono_clock = func(): return 0
	s.start(PackedStringArray(["--verification-dir=" + dir]))
	return s


func write_raw(path: String, text: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(text)
	f.close()


func envelope_of(p: Dictionary) -> String:
	var txt := JSON.stringify(p, "", true)
	return JSON.stringify({"payload": txt, "sha256": txt.sha256_text()}, "", true)


func t09(scratch: String) -> void:
	cur = "T-09"
	# SaveRoot guards.
	eq("relative verification dir rejected", SaveRoot.resolve(PackedStringArray(["--verification-dir=rel/x"]))["ok"], false)
	eq("EnergyFactoryP4 in path rejected", SaveRoot.resolve(PackedStringArray(["--verification-dir=" + scratch.path_join("EnergyFactoryP4")]))["ok"], false)
	var ur := ProjectSettings.globalize_path("user://")
	eq("default user dir rejected", SaveRoot.resolve(PackedStringArray(["--verification-dir=" + ur.path_join("x")]))["ok"], false)

	# New save becomes world-1; reopen does not rebuild.
	var d := fresh(scratch, "new")
	var s = start_session(d)
	eq("new: state ready, seq 1", [s.state, s.world.get("seq")], ["ready", 1])
	eq("new: files", files_of(d), ["world-1.json", "writer.lock/owner.json"])
	var w1 := FileAccess.get_sha256(d.path_join("world-1.json"))
	s.shutdown()
	eq("shutdown removes lock", files_of(d), ["world-1.json"])
	s = start_session(d)
	eq("reopen loads world-1 unchanged", [s.state, s.message, s.world.get("seq"), FileAccess.get_sha256(d.path_join("world-1.json")) == w1, files_of(d)], ["ready", "已加载存档", 1, true, ["world-1.json", "writer.lock/owner.json"]])
	# The free first activation is a committed command too. Then place four devices.
	eq("first field unlock commits generation 2", s.submit("enable_field", ["F01"])["ok"] and s.world["seq"] == 2, true)
	for b in [["F01", "G1", 2, 2, 0], ["F01", "C1", 3, 3, 0], ["F01", "N2", 6, 2, 0], ["F01", "N1", 4, 2, 0]]:
		s.submit("build", b)
	eq("unlock + 4 placements -> seq 6, keeps world-4..6", [s.world["seq"], files_of(d)], [6, ["world-4.json", "world-5.json", "world-6.json", "writer.lock/owner.json"]])
	var illegal: Dictionary = s.submit("build", ["F01", "C1", 2, 2, 0])
	eq("illegal command: no save", [illegal["ok"], codes(illegal["reasons"]), s.world["seq"], files_of(d).size()], [false, ["OCCUPIED:1"], 6, 4])
	s.shutdown()
	s = start_session(d)
	eq("reopen after commands: 4 devices", [s.world["seq"], s.world["devices"].size(), coins_C(s.world)], [6, 4, 2000 - 360 - 50 - 80 - 120])

	# Fault injection: write / readback / rename(absent) -> halted, world unchanged, retry works.
	for fk in [["write", true], ["readback", true], ["rename", "absent"], ["rename", "other"]]:
		var before := Codec.payload_text(s.world)
		var seq_before: int = s.world["seq"]
		s.store.fault = {fk[0]: fk[1]}
		var r: Dictionary = s.submit("build", ["F01", "C1", 9, 9, 0])
		var halted_ok: bool = not r["ok"] and s.state == "halted" and Codec.payload_text(s.world) == before
		var r2: Dictionary = s.submit("build", ["F01", "C1", 9, 8, 0])
		ok("fault %s=%s: halted, world unchanged, commands refused" % [fk[0], str(fk[1])], halted_ok and codes(r2["reasons"]) == ["HALTED"], "%s %s %s" % [str(codes(r["reasons"])), s.state, str(codes(r2["reasons"]))])
		s.store.fault = {}
		var rr: Dictionary = s.retry()
		ok("fault %s: retry commits with a new seq above the failed one" % fk[0], rr["ok"] and s.state == "ready" and s.world["seq"] == seq_before + 2 and World.occupant(cat, s.world, "F01", 9, 9) != 0, "seq=%d state=%s" % [s.world["seq"], s.state])
		# Move the C1 away (also proves the session accepts commands again) so (9,9) is free next round.
		var cid := World.occupant(cat, s.world, "F01", 9, 9)
		var free := Vector2i(-1, -1)
		for yy in range(2, 10):
			for xx in range(2, 10):
				if free.x < 0 and Commands.placement_reasons(cat, s.world, "F01", "C1", xx, yy, 0).is_empty():
					free = Vector2i(xx, yy)
		var mv: Dictionary = s.submit("move", [cid, 9, 9, 0, free.x, free.y, 0])
		ok("fault %s: session accepts commands after retry" % fk[0], mv["ok"], str(codes(mv["reasons"])))
	s.store.fault = {"rename": "done"}
	var seq_b: int = s.world["seq"]
	var rdone: Dictionary = s.submit("build", ["F01", "C1", 9, 9, 0])
	ok("rename error but target hash equals candidate: committed", rdone["ok"] and s.state == "ready" and s.world["seq"] == seq_b + 1, str(codes(rdone["reasons"])))
	s.store.fault = {}
	var names := files_of(d)
	var hw := 0
	for n in names:
		hw = maxi(hw, WorldStore.name_seq(n.get_file()))
	ok("no committed name collides; highest file seq is current", hw == s.world["seq"], str(names))
	s.shutdown()

	# Bad highest generation -> fall back + quarantine; next seq above the bad one.
	d = fresh(scratch, "fallback")
	s = start_session(d)
	s.submit("enable_field", ["F01"])
	s.submit("build", ["F01", "G1", 2, 2, 0])
	s.shutdown()
	write_raw(d.path_join("world-3.json"), "{\"payload\": \"x\", \"sha256\": \"0\"}")
	s = start_session(d)
	var q: Array = files_of(d.path_join("quarantine"))
	eq("bad world-3: recovered from world-2, world-3 quarantined", [s.state, s.message, s.world.get("seq"), q.size(), q[0].begins_with("world-3.json.q-") if q.size() > 0 else false], ["ready", "已从上一份存档恢复", 2, 1, true])
	s.submit("build", ["F01", "C1", 9, 9, 0])
	eq("next commit seq 4 (above quarantined 3)", s.world["seq"], 4)
	s.shutdown()

	# Payload seq not equal to file name -> invalid.
	d = fresh(scratch, "seqname")
	s = start_session(d)
	s.shutdown()
	DirAccess.rename_absolute(d.path_join("world-1.json"), d.path_join("world-2.json"))
	s = start_session(d)
	eq("payload seq != name: all invalid -> blocked, file kept", [s.state, files_of(d)], ["blocked", ["world-2.json", "writer.lock/owner.json"]])
	s.shutdown()

	# Future schema -> read-only block, nothing written.
	d = fresh(scratch, "future")
	s = start_session(d)
	var fp: Dictionary = JSON.parse_string(Codec.payload_text(s.world))
	s.shutdown()
	fp["schema"] = 2
	fp["seq"] = 2
	write_raw(d.path_join("world-2.json"), envelope_of(fp))
	var snap := snapshot(d)
	s = start_session(d)
	s.shutdown()
	var snap2 := snapshot(d)
	eq("future schema: blocked, files untouched", [s.state, snap2 == snap], ["blocked", true])

	# Content mismatch (U-16) -> read-only block.
	d = fresh(scratch, "mismatch")
	s = start_session(d)
	fp = JSON.parse_string(Codec.payload_text(s.world))
	s.shutdown()
	fp["rules"] = "formal-f1-rules-0"
	fp["seq"] = 2
	write_raw(d.path_join("world-2.json"), envelope_of(fp))
	snap = snapshot(d)
	s = start_session(d)
	s.shutdown()
	eq("rules mismatch: blocked, files untouched", [s.state, snapshot(d) == snap], ["blocked", true])

	# Only garbage -> blocked, original kept.
	d = fresh(scratch, "garbage")
	write_raw(d.path_join("world-1.json"), "not json")
	s = start_session(d)
	s.shutdown()
	eq("all invalid: blocked, original kept, no quarantine", [s.state, files_of(d)], ["blocked", ["world-1.json"]])

	# Demo format -> ignored (untouched), new save above it.
	d = fresh(scratch, "demo")
	write_raw(d.path_join("world-1.json"), "{\"format\": \"energy-factory-p4\", \"t\": 5}")
	var demo_sha := FileAccess.get_sha256(d.path_join("world-1.json"))
	s = start_session(d)
	eq("demo file ignored, untouched; new save is world-2", [s.state, s.world.get("seq"), FileAccess.get_sha256(d.path_join("world-1.json")) == demo_sha], ["ready", 2, true])
	s.shutdown()

	# Oversize envelope rejected before parse.
	d = fresh(scratch, "oversize")
	write_raw(d.path_join("world-1.json"), " ".repeat(Codec.MAX_BYTES + 1))
	s = start_session(d)
	s.shutdown()
	eq("oversize: blocked", s.state, "blocked")

	# Second writer is read-only and cannot commit.
	d = fresh(scratch, "lock")
	var a = start_session(d)
	var b = start_session(d)
	var bc: Dictionary = b.submit("build", ["F01", "C1", 9, 9, 0])
	eq("second session read-only, command refused, no write", [a.state, b.state, codes(bc["reasons"]), files_of(d)], ["ready", "readonly", ["READ_ONLY"], ["world-1.json", "writer.lock/owner.json"]])
	b.shutdown()
	eq("read-only shutdown keeps other's lock", files_of(d), ["world-1.json", "writer.lock/owner.json"])
	a.shutdown()

	# Codec: round trip and strictness.
	cur = "T-09"
	var gw := staged("F01", 2, true, 100000)
	gw = Commands.build(cat, gw, "F01", "G6", 11, 4, 0)["world"]
	gw = Commands.build(cat, gw, "F01", "S1", 9, 9, 0)["world"]
	World.device(gw, 1)["repair"] = {"kind": "thermal", "end_t": 5, "paid_C": 4000}
	World.device(gw, 1)["carry_life"] = World.G6_D - 1
	gw["wall_consumed_ms"] = 1760000000123
	var dec := Codec.decode(cat, Codec.envelope_bytes(gw))
	ok("codec round trip equal (G6 carry, repair, S1 stock, large ms)", dec["kind"] == "valid" and Codec.payload_text(dec["world"]) == Codec.payload_text(gw), str(dec["error"]))
	var pt: Dictionary = JSON.parse_string(Codec.payload_text(gw))
	var variants := {
		"heat 1.5": func(p): p["devices"]["rows"][0][World.COLS.find("heat_mH")] = 1.5,
		"coins 007": func(p): p["coins_uC"] = "007",
		"coins +5": func(p): p["coins_uC"] = "+5",
		"extra key": func(p): p["extra"] = 1,
		"missing column": func(p): p["devices"]["cols"].pop_back(),
		"int above 2^53": func(p): p["t"] = 1.0e17,
		"overlap (S1 onto G6)": func(p): p["devices"]["rows"][1][World.COLS.find("x")] = 11,
		"unknown kind": func(p): p["devices"]["rows"][1][World.COLS.find("kind")] = "X9",
		"carry_life = D": func(p): p["devices"]["rows"][0][World.COLS.find("carry_life")] = World.G6_D,
	}
	for k in variants:
		var cp: Dictionary = pt.duplicate(true)
		if k.begins_with("overlap"):
			cp["devices"]["rows"][1][World.COLS.find("y")] = 4
		variants[k].call(cp)
		var txt := JSON.stringify(cp, "", true)
		var env := JSON.stringify({"payload": txt, "sha256": txt.sha256_text()}, "", true).to_utf8_buffer()
		eq("codec rejects " + k, Codec.decode(cat, env)["kind"], "invalid")
	var good := Codec.envelope_bytes(gw)
	var bad_sha := good.duplicate()
	bad_sha[bad_sha.size() - 5] = 48 if bad_sha[bad_sha.size() - 5] != 48 else 49
	eq("codec rejects wrong envelope sha", Codec.decode(cat, bad_sha)["kind"], "invalid")
	# FT05-IR-03: the demo save_store envelope {"payload", "checksum"} (format inside the payload) is a demo
	# save for every demo format, whatever its checksum; the formal envelope stays {payload, sha256} only.
	for n in 5:
		var dtxt := JSON.stringify({"format": "energy-factory-p%d" % n, "schema": n + 1, "state": {}})
		var denv := JSON.stringify({"payload": dtxt, "checksum": dtxt.sha256_text()}).to_utf8_buffer()
		eq("codec: demo store envelope p%d is demo" % n, [Codec.decode(cat, denv)["kind"], Codec.decode(cat, denv)["error"]], ["demo", "旧 demo 存档"])
	var p4txt := JSON.stringify({"format": "energy-factory-p4", "schema": 5})
	eq("codec: demo store envelope with a wrong checksum is still demo, not damaged",
		Codec.decode(cat, JSON.stringify({"payload": p4txt, "checksum": "0".repeat(64)}).to_utf8_buffer())["kind"], "demo")
	var ftxt := Codec.payload_text(gw)
	eq("codec: a formal payload in the demo {payload, checksum} envelope is invalid",
		Codec.decode(cat, JSON.stringify({"payload": ftxt, "checksum": ftxt.sha256_text()}).to_utf8_buffer())["kind"], "invalid")
	eq("codec: {payload, checksum} with a non-JSON payload is invalid",
		Codec.decode(cat, JSON.stringify({"payload": "not json", "checksum": "not json".sha256_text()}).to_utf8_buffer())["kind"], "invalid")


# ---------------------------------------------------------------- review regressions F03-01..06
const A0 := 1760000000000  # a wall-clock anchor in ms
const H_MS := 3600000
const MAX := 9007199254740991  # 2^53 - 1, same value as Dec.MAX_JSON_INT


func write_bytes(path: String, b: PackedByteArray) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_buffer(b)
	f.close()


## Valid new-world envelope with the given seq.
func gen_bytes(seq: int) -> PackedByteArray:
	var w := World.new_world(cat, 0)
	w["seq"] = seq
	return Codec.envelope_bytes(w)


func env_of_text(txt: String) -> PackedByteArray:
	return JSON.stringify({"payload": txt, "sha256": txt.sha256_text()}, "", true).to_utf8_buffer()


func decodes_to(w: Dictionary) -> bool:
	var d := Codec.decode(cat, Codec.envelope_bytes(w))
	return d["kind"] == "valid" and Codec.payload_text(d["world"]) == Codec.payload_text(w)


## Copy of src with changes applied. Keys "c.<k>" / "r.<k>" address catchup / last_report;
## the value "<erase>" removes the key.
func mutate(src: Dictionary, ch: Dictionary) -> Dictionary:
	var x: Dictionary = src.duplicate(true)
	for k in ch:
		var key: String = k
		var tgt: Dictionary = x
		if key.begins_with("c."):
			tgt = x["catchup"]
			key = key.substr(2)
		elif key.begins_with("r."):
			tgt = x["last_report"]
			key = key.substr(2)
		if typeof(ch[k]) == TYPE_STRING and ch[k] == "<erase>":
			tgt.erase(key)
		else:
			tgt[key] = ch[k]
	return x


func job_rec(job: int, start_t: int, credit_ms: int, trunc_ms: int, rep_ticks: int) -> Dictionary:
	return {"job": job, "start_t": start_t, "target_t": start_t + credit_ms / 1000, "start_anchor_ms": A0,
		"trunc_ms": trunc_ms, "credit_ms": credit_ms, "wall0_ms": A0 + credit_ms + trunc_ms, "rep_ticks": rep_ticks,
		"rep_coins_uC": "-1500000", "rep_rp_uRP": "250000", "rep_repairs": 0, "rep_first_aid": 0, "rep_heat_broken": 0}


func report_rec(job: int, ticks: int, dropped: int) -> Dictionary:
	return {"job": job, "ticks": ticks, "dropped_ticks": dropped, "credit_ms": (ticks + dropped) * 1000, "trunc_ms": 0,
		"bankrupt": 1 if dropped > 0 else 0, "coins_uC": "123000000", "rp_uRP": "0", "repairs": 0, "first_aid": 0,
		"heat_broken": 0}


## World with job 1 running from t=0 (anchor A0) and t committed ticks done.
func cu_job(credit_ms: int, trunc_ms: int, t: int) -> Dictionary:
	var w := World.new_world(cat, A0)
	w["next_job"] = 2
	w["t"] = t
	w["catchup"] = job_rec(1, 0, credit_ms, trunc_ms, t)
	w["wall_consumed_ms"] = A0 + trunc_ms + t * 1000
	return w


## World after job 1 finished (dropped > 0: bankrupt during catch-up).
func cu_report(ticks: int, dropped: int) -> Dictionary:
	var w := World.new_world(cat, A0)
	w["next_job"] = 2
	w["t"] = ticks
	w["wall_consumed_ms"] = A0 + (ticks + dropped) * 1000
	w["last_report"] = report_rec(1, ticks, dropped)
	if dropped > 0:
		w["bankrupt"] = 1
	return w


# F03-02: FT-02 v1.0.2 §10.1 catch-up load list (mirrors problems() and the IR-03 table of
# docs/ft02/ft02_r2_anchor_model.py with the schema-1 key names).
func r02_catchup() -> void:
	cur = "F03-02"
	eq("cap_s from researched: 28800 / T3-02 57600 / T5-02 86400 / both 86400",
		[World.cap_s(cat, ["T1-00"]), World.cap_s(cat, ["T1-00", "T3-02"]), World.cap_s(cat, ["T1-00", "T5-02"]),
			World.cap_s(cat, ["T1-00", "T3-02", "T5-02"])], [28800, 57600, 86400, 86400])
	var mid := cu_job(3 * H_MS, 0, 3600)
	var done := cu_report(10800, 0)
	var brk := cu_report(5000, 5800)
	var cap2 := cu_job(57600000, 0, 0)
	cap2["researched"].append("T3-02")
	var cap3 := cu_job(86400000, 0, 0)
	cap3["researched"].append("T5-02")
	var both := cu_job(3 * H_MS, 0, 3600)
	both["next_job"] = 3
	both["catchup"]["job"] = 2
	both["last_report"] = report_rec(1, 10800, 0)
	var controls := {
		"C0 (t = start_t, rep_ticks 0)": cu_job(3 * H_MS, 0, 0),
		"mid job t=3600 of 10800": mid,
		"job at target t=10800": cu_job(3 * H_MS, 0, 10800),
		"truncated job (credit = cap 28800 s, trunc 5 s)": cu_job(28800000, 5000, 100),
		"credit 57600 s with T3-02": cap2,
		"credit 86400 s with T5-02": cap3,
		"finished job report": done,
		"bankrupt report (dropped ticks)": brk,
		"running job 2 + report of job 1": both,
	}
	for k in controls:
		var w: Dictionary = controls[k]
		var bad := World.validate(cat, w)
		ok("valid: " + k, bad.is_empty() and decodes_to(w), str(bad))
	var rep0 := {"rep_coins_uC": "0", "rep_rp_uRP": "0", "rep_repairs": 0, "rep_first_aid": 0, "rep_heat_broken": 0}
	var rj := {"job": 1, "start_t": 0, "target_t": 86400, "start_anchor_ms": 0, "trunc_ms": 0, "credit_ms": 1000,
		"wall0_ms": 1000, "rep_ticks": 0}
	rj.merge(rep0)
	var w0 := World.new_world(cat, 0)
	var c999 := job_rec(1, 0, 999, 0, 0)
	c999["target_t"] = 0
	# [name, base, changes, wanted problem]
	var bad_cases := [
		["review probe: catchup with 4 keys only", w0, {"catchup": {"start_t": 0, "target_t": 86400, "start_anchor_ms": 0, "trunc_ms": 0}}, "catchup keys"],
		["review probe: 9 keys with rep_coins, next_job 2", w0, {"next_job": 2, "catchup": {"job": 1, "start_t": 0, "target_t": 86400,
			"start_anchor_ms": 0, "trunc_ms": 0, "credit_ms": 1000, "wall0_ms": 1000, "rep_ticks": 0, "rep_coins": "0"}}, "catchup keys"],
		["ir03 reviewer_job_target86400_credit1000_next_job2", w0, {"next_job": 2, "catchup": rj}, "catchup target_t - start_t != credit_ms // 1000"],
		["ir03 reviewer_job_exact_next_job1", w0, {"next_job": 1, "catchup": rj}, "catchup target_t - start_t != credit_ms // 1000"],
		["ir03 job_credit_over_cap", mid, {"c.credit_ms": 28801000, "c.target_t": 28801, "c.wall0_ms": A0 + 28801000}, "catchup credit_ms not in [1000, cap_ms]"],
		["ir03 job_zero_tick_credit999", cu_job(3 * H_MS, 0, 0), {"catchup": c999}, "catchup credit_ms not in [1000, cap_ms]"],
		["ir03 job_c0_gap_mismatch", mid, {"c.wall0_ms": A0 + 3 * H_MS + 5000}, "catchup wall0_ms - start_anchor_ms != credit_ms + trunc_ms"],
		["ir03 job_trunc_without_full_credit", mid, {"c.trunc_ms": 1000, "c.wall0_ms": A0 + 3 * H_MS + 1000, "wall_consumed_ms": A0 + 3600000 + 1000}, "catchup trunc_ms > 0 but credit_ms != cap_ms"],
		["ir03 job_rep_ticks_mismatch", mid, {"c.rep_ticks": 7200}, "catchup rep_ticks != t - start_t"],
		["ir03 job_number_not_next_job_minus_1", mid, {"next_job": 5}, "catchup job != next_job - 1"],
		["ir03 job_anchor_identity", mid, {"wall_consumed_ms": A0 + 3600000 + 1000}, "catchup anchor identity"],
		["ir03 job_t_beyond_target", mid, {"t": 10801}, "catchup t not in [start_t, target_t]"],
		["ir03 job_negative_trunc", mid, {"c.trunc_ms": -1000}, "catchup range trunc_ms"],
		["ir03 job_float_credit", mid, {"c.credit_ms": 10800000.0}, "catchup range credit_ms"],
		["ir03 job_bool_rep_ticks", mid, {"c.rep_ticks": true}, "catchup range rep_ticks"],
		["ir03 job_missing_key_wall0", mid, {"c.wall0_ms": "<erase>"}, "catchup keys"],
		["ir03 job_extra_key", mid, {"c.extra": 1}, "catchup keys"],
		["ir03 bankrupt_save_with_job", mid, {"bankrupt": 1}, "bankrupt with catchup"],
		["ir03 negative_t", w0, {"t": -1}, "int t"],
		["ir03 report_ticks_plus_dropped_mismatch", done, {"r.ticks": 10799}, "last_report ticks + dropped_ticks != credit_ms // 1000"],
		["ir03 report_dropped_without_bankrupt", brk, {"r.bankrupt": 0}, "last_report dropped_ticks without bankrupt"],
		["ir03 report_job_not_below_next_job", done, {"r.job": 2}, "last_report job >= next_job"],
		["ir03 report_job_not_below_running_job", mid, {"last_report": report_rec(1, 1, 0)}, "last_report job >= running job"],
		["credit 57600 s without T3-02", cu_job(57600000, 0, 0), {}, "catchup credit_ms not in [1000, cap_ms]"],
		["catchup not an object", w0, {"catchup": 5}, "catchup keys"],
		["last_report missing dropped_ticks", done, {"r.dropped_ticks": "<erase>"}, "last_report keys"],
		["job 0", mid, {"c.job": 0, "next_job": 1}, "catchup range job"],
		["report credit_ms 999", done, {"r.credit_ms": 999, "r.ticks": 0}, "last_report credit_ms < 1000"],
		["report bankrupt 2", brk, {"r.bankrupt": 2}, "last_report range bankrupt"],
		["money sum not canonical (007)", mid, {"c.rep_coins_uC": "007"}, "catchup range rep_coins_uC"],
		["money sum as JSON number", mid, {"c.rep_coins_uC": 5}, "catchup range rep_coins_uC"],
		["money sum above 2^62", done, {"r.coins_uC": "4611686018427387905"}, "last_report range coins_uC"],
		["start_t above 2^53-1", mid, {"c.start_t": MAX + 1}, "catchup range start_t"],
	]
	for bc in bad_cases:
		var x := mutate(bc[1], bc[2])
		var probs := World.validate(cat, x)
		# JSON.stringify writes a whole float as an integer literal, so the codec side of the float
		# case is the literal-text check right after this loop.
		var kind: String = "n/a" if bc[0] == "ir03 job_float_credit" else Codec.decode(cat, Codec.envelope_bytes(x))["kind"]
		ok("reject: %s -> %s" % [bc[0], bc[3]], bc[3] in probs and kind in ["invalid", "n/a"], "%s codec=%s" % [str(probs), kind])
	var mtxt := Codec.payload_text(mid)
	if ok("mid payload text carries \"credit_ms\":10800000,", mtxt.contains("\"credit_ms\":10800000,"), ""):
		eq("codec: mid text valid; literal credit_ms 10800000.0 invalid",
			[Codec.decode(cat, env_of_text(mtxt))["kind"],
				Codec.decode(cat, env_of_text(mtxt.replace("\"credit_ms\":10800000,", "\"credit_ms\":10800000.0,")))["kind"]],
			["valid", "invalid"])
	var two := World.validate(cat, mutate(w0, {"next_job": 1, "catchup": rj}))
	ok("every violated rule is listed (job number and target both)", "catchup job != next_job - 1" in two
		and "catchup target_t - start_t != credit_ms // 1000" in two, str(two))
	ok("money sum at -2^62 accepted", World.validate(cat, mutate(mid, {"c.rep_coins_uC": "-4611686018427387904"})).is_empty(), "")
	# FT-03 recheck residual: absi(-2^63) wrapped, so -2^63 passed. Every money key of both records,
	# both sides: ±2^62 valid (validate + codec), ±(2^62+1), -2^63 and 2^63-1 invalid.
	var c0 := World.new_world(cat, 0)
	c0["next_job"] = 2
	var cj := rj.duplicate()
	cj["target_t"] = 1
	c0["catchup"] = cj
	var c0bad := World.validate(cat, c0)
	ok("review probe C0 (job 1, next_job 2, target 1, credit 1000, anchor 0, money 0) valid", c0bad.is_empty() and decodes_to(c0), str(c0bad))
	var p63 := mutate(c0, {"c.rep_coins_uC": "-9223372036854775808"})
	eq("review probe C0 with rep_coins_uC -2^63: validate / codec", [World.validate(cat, p63), Codec.decode(cat, Codec.envelope_bytes(p63))["kind"]],
		[["catchup range rep_coins_uC"], "invalid"])
	var money_cases := [["4611686018427387904", true], ["-4611686018427387904", true], ["4611686018427387905", false],
		["-4611686018427387905", false], ["-9223372036854775808", false], ["9223372036854775807", false]]
	for rec in [["c.", mid, ["rep_coins_uC", "rep_rp_uRP"]], ["r.", done, ["coins_uC", "rp_uRP"]]]:
		for mk in rec[2]:
			for mc in money_cases:
				var x := mutate(rec[1], {rec[0] + mk: mc[0]})
				var probs := World.validate(cat, x)
				var kind: String = Codec.decode(cat, Codec.envelope_bytes(x))["kind"]
				var want: String = ("catchup range " if rec[0] == "c." else "last_report range ") + mk
				if mc[1]:
					ok("money %s%s = %s accepted (validate + codec)" % [rec[0], mk, mc[0]], probs.is_empty() and decodes_to(x), "%s codec=%s" % [str(probs), kind])
				else:
					ok("money %s%s = %s rejected -> %s" % [rec[0], mk, mc[0], want], want in probs and kind == "invalid", "%s codec=%s" % [str(probs), kind])


# F03-04: device ids are stored exactly up to the declared bound; no 32-bit wrap.
func r04_ids() -> void:
	cur = "F03-04"
	for id in [2147483647, 2147483648, 4294967296, MAX - 1]:
		var w := World.new_world(cat, 0)
		w["devices"].append(World.new_device(cat, id, "G1", "F01", 2, 2, 0))
		w["next_device_id"] = id + 1
		var mv := Commands.move(cat, w, id, 2, 2, 0, 2, 3, 0)
		eq("id %d: valid, occupant exact, overlap names it, move off itself ok" % id,
			[World.validate(cat, w), Codec.decode(cat, Codec.envelope_bytes(w))["kind"], World.occupant(cat, w, "F01", 2, 2),
				codes(Commands.placement_reasons(cat, w, "F01", "C1", 2, 2, 0)), mv["ok"], World.occupant(cat, mv["world"], "F01", 2, 3)],
			[[], "valid", id, ["OCCUPIED:%d" % id], true, id])
	var w := World.new_world(cat, 0)
	w["next_device_id"] = MAX - 1
	var b1 := Commands.build(cat, w, "F01", "C1", 3, 3, 0)
	eq("build at next_device_id 2^53-2: id 2^53-2, next 2^53-1, valid", [b1["ok"], b1["world"]["devices"][0]["id"] if b1["ok"] else 0,
		b1["world"]["next_device_id"], World.validate(cat, b1["world"])], [true, MAX - 1, MAX, []])
	var b2 := Commands.build(cat, b1["world"], "F01", "C1", 5, 5, 0)
	eq("build at next_device_id 2^53-1: refused ID_EXHAUSTED, world unchanged", [b2["ok"], codes(b2["reasons"]), b2["world"] == b1["world"]],
		[false, ["ID_EXHAUSTED"], true])
	eq("next_device_id 2^53 rejected on load", "int next_device_id" in World.validate(cat, mutate(w, {"next_device_id": MAX + 1})), true)


# F03-05: JSON integer bound is 2^53 - 1, checked on the literal text (no rounded value accepted).
func r05_literals() -> void:
	cur = "F03-05"
	eq("json_int: 2^53-1 / -(2^53-1) ok; 2^53, float 2^53 rejected",
		[Dec.json_int(MAX)["ok"], Dec.json_int(-MAX)["ok"], Dec.json_int(MAX + 1)["ok"], Dec.json_int(9007199254740992.0)["ok"]],
		[true, true, false, false])
	var w := World.new_world(cat, 0)
	w["t"] = MAX
	w["wall_consumed_ms"] = MAX
	var d := Codec.decode(cat, Codec.envelope_bytes(w))
	eq("t = wall_consumed_ms = 2^53-1: valid, exact", [d["kind"], d["world"]["t"] if d["kind"] == "valid" else 0,
		d["world"]["wall_consumed_ms"] if d["kind"] == "valid" else 0], ["valid", MAX, MAX])
	for v in [MAX + 1, MAX + 2]:
		w["t"] = v
		eq("t = %d (above 2^53-1, review probe 2^53+1) rejected" % v, Codec.decode(cat, Codec.envelope_bytes(w))["kind"], "invalid")
	var txt := Codec.payload_text(World.new_world(cat, 0))
	if not ok("payload text carries \"t\":0,", txt.contains("\"t\":0,"), ""):
		return
	eq("literal t 9007199254740991 accepted", Codec.decode(cat, env_of_text(txt.replace("\"t\":0,", "\"t\":9007199254740991,")))["kind"], "valid")
	for lit in ["9007199254740992", "9007199254740993", "12345678901234567", "1e3", "1E3", "1.0e2", "1000.0", "0.5", "9007199254740990.6"]:
		eq("literal t %s rejected" % lit, Codec.decode(cat, env_of_text(txt.replace("\"t\":0,", "\"t\":%s," % lit)))["kind"], "invalid")


## Lists one directory without recursing (links appear by name, nothing is opened through them).
func names_at(dir: String) -> Array:
	var out: Array = Array(DirAccess.get_files_at(dir)) + Array(DirAccess.get_directories_at(dir))
	out.sort()
	return out


func is_link_at(p: String) -> bool:
	var d := DirAccess.open(p.get_base_dir())
	return d != null and d.is_link(p)


func ln_s(src: String, dst: String) -> bool:
	return OS.execute("/bin/ln", PackedStringArray(["-s", src, dst])) == 0 and is_link_at(dst)


# F03-01: links among the game paths are never followed, moved or removed; the root turns read-only.
func r01_links(scratch: String) -> void:
	cur = "F03-01"
	var base := scratch.path_join("links")
	OS.execute("/bin/rm", PackedStringArray(["-rf", base]))  # rm does not follow links
	var out := base.path_join("outside")
	DirAccess.make_dir_recursive_absolute(out.path_join("qdir"))
	DirAccess.make_dir_recursive_absolute(out.path_join("lockdir"))
	write_bytes(out.path_join("valid.json"), gen_bytes(1))
	write_raw(out.path_join("owner.json"), "{\"pid\":1,\"token\":\"x\",\"wall_ms\":0}")
	var out_snap := snapshot(out)
	var build := ["F01", "C1", 3, 3, 0]

	# Plain control: same layout without links -> ready, lock held, bad world-2 quarantined in the root.
	var d := base.path_join("plain")
	DirAccess.make_dir_recursive_absolute(d)
	write_bytes(d.path_join("world-1.json"), gen_bytes(1))
	write_raw(d.path_join("world-2.json"), "{}")
	var s = start_session(d)
	eq("plain paths: ready, lock held, bad world-2 quarantined inside the root",
		[s.state, s.store.locked, s.store.ro_reason, s.world.get("seq"), Array(DirAccess.get_files_at(d.path_join("quarantine"))).size()],
		["ready", true, "", 1, 1])
	s.shutdown()

	# File link as the only generation (review probe root_file_link).
	d = base.path_join("file-link")
	DirAccess.make_dir_recursive_absolute(d)
	ok("setup: world-1.json -> outside valid file", ln_s(out.path_join("valid.json"), d.path_join("world-1.json")))
	s = start_session(d)
	var r: Dictionary = s.submit("build", build)
	eq("file link: not followed (nothing loaded), no lock, blocked with link notice, command refused",
		[s.state, s.store.locked, s.world.is_empty(), s.message.contains("链接（world-1.json）"), s.lock_conflict, codes(r["reasons"])],
		["blocked", false, true, true, false, ["READ_ONLY"]])
	s.shutdown()
	eq("file link: root holds only the link, link kept, outside untouched",
		[names_at(d), is_link_at(d.path_join("world-1.json")), snapshot(out) == out_snap], [["world-1.json"], true, true])

	# File link beside a plain valid generation.
	d = base.path_join("file-link-beside")
	DirAccess.make_dir_recursive_absolute(d)
	write_bytes(d.path_join("world-1.json"), gen_bytes(1))
	var w1sha := FileAccess.get_sha256(d.path_join("world-1.json"))
	ok("setup: world-2.json -> outside valid file", ln_s(out.path_join("valid.json"), d.path_join("world-2.json")))
	s = start_session(d)
	r = s.submit("build", build)
	eq("link beside plain world-1: world-1 loaded read-only with link notice, no takeover offered, command refused",
		[s.state, s.world.get("seq"), s.store.locked, s.message.contains("world-2.json"), s.lock_conflict, codes(r["reasons"])],
		["readonly", 1, false, true, false, ["READ_ONLY"]])
	s.shutdown()
	eq("link beside: nothing written, world-1 unchanged, link kept, outside untouched",
		[names_at(d), FileAccess.get_sha256(d.path_join("world-1.json")) == w1sha, is_link_at(d.path_join("world-2.json")), snapshot(out) == out_snap],
		[["world-1.json", "world-2.json"], true, true, true])

	# quarantine/ is a link to an outside dir (review probe quarantine_dir_link).
	d = base.path_join("quarantine-link")
	DirAccess.make_dir_recursive_absolute(d)
	write_bytes(d.path_join("world-1.json"), gen_bytes(1))
	write_raw(d.path_join("world-2.json"), "{}")
	var w2sha := FileAccess.get_sha256(d.path_join("world-2.json"))
	ok("setup: quarantine -> outside dir", ln_s(out.path_join("qdir"), d.path_join("quarantine")))
	s = start_session(d)
	eq("quarantine/ link: bad world-2 not moved, world-1 loaded read-only with link notice",
		[s.state, s.world.get("seq"), s.store.locked, s.message.contains("quarantine")], ["readonly", 1, false, true])
	s.shutdown()
	eq("quarantine/ link: world-2 still in the root unchanged, outside dir still empty",
		[names_at(d), FileAccess.get_sha256(d.path_join("world-2.json")) == w2sha, Array(DirAccess.get_files_at(out.path_join("qdir"))), snapshot(out) == out_snap],
		[["quarantine", "world-1.json", "world-2.json"], true, [], true])

	# A link inside a plain quarantine/.
	d = base.path_join("quarantine-entry-link")
	DirAccess.make_dir_recursive_absolute(d.path_join("quarantine"))
	write_bytes(d.path_join("world-1.json"), gen_bytes(1))
	write_raw(d.path_join("world-2.json"), "{}")
	ok("setup: quarantine/world-5.json.q-1-0 -> outside file", ln_s(out.path_join("valid.json"), d.path_join("quarantine/world-5.json.q-1-0")))
	s = start_session(d)
	eq("link inside quarantine/: read-only, world-2 not moved",
		[s.state, s.message.contains("quarantine/world-5.json.q-1-0"), names_at(d), names_at(d.path_join("quarantine"))],
		["readonly", true, ["quarantine", "world-1.json", "world-2.json"], ["world-5.json.q-1-0"]])
	s.shutdown()

	# writer.lock is a link to an outside dir: no lock through it, takeover refused.
	d = base.path_join("lock-link")
	DirAccess.make_dir_recursive_absolute(d)
	write_bytes(d.path_join("world-1.json"), gen_bytes(1))
	ok("setup: writer.lock -> outside dir", ln_s(out.path_join("lockdir"), d.path_join("writer.lock")))
	s = start_session(d)
	var tk: bool = s.store.takeover()
	s.takeover(PackedStringArray(["--verification-dir=" + d]))
	eq("writer.lock link: read-only, no takeover offered, store takeover refused, still read-only",
		[s.state, s.lock_conflict, tk, s.store.locked, s.message.contains("writer.lock")], ["readonly", false, false, false, true])
	s.shutdown()
	eq("writer.lock link: link kept, nothing written into the outside dir",
		[names_at(d), is_link_at(d.path_join("writer.lock")), Array(DirAccess.get_files_at(out.path_join("lockdir"))), snapshot(out) == out_snap],
		[["world-1.json", "writer.lock"], true, [], true])

	# writer.lock/owner.json is a link.
	d = base.path_join("owner-link")
	DirAccess.make_dir_recursive_absolute(d.path_join("writer.lock"))
	write_bytes(d.path_join("world-1.json"), gen_bytes(1))
	ok("setup: writer.lock/owner.json -> outside file", ln_s(out.path_join("owner.json"), d.path_join("writer.lock/owner.json")))
	s = start_session(d)
	tk = s.store.takeover()
	eq("owner.json link: read-only, no takeover offered, takeover refused", [s.state, s.lock_conflict, tk], ["readonly", false, false])
	s.shutdown()
	eq("owner.json link: link kept, outside owner untouched", [is_link_at(d.path_join("writer.lock/owner.json")), snapshot(out) == out_snap], [true, true])

	# .pending is a link.
	d = base.path_join("pending-link")
	DirAccess.make_dir_recursive_absolute(d)
	write_bytes(d.path_join("world-1.json"), gen_bytes(1))
	ok("setup: world-2.json.pending -> outside file", ln_s(out.path_join("valid.json"), d.path_join("world-2.json.pending")))
	s = start_session(d)
	r = s.submit("build", build)
	eq("pending link: read-only, command refused", [s.state, s.message.contains("world-2.json.pending"), codes(r["reasons"])], ["readonly", true, ["READ_ONLY"]])
	s.shutdown()
	eq("pending link: nothing written, outside untouched", [names_at(d), snapshot(out) == out_snap], [["world-1.json", "world-2.json.pending"], true])

	# Dangling link.
	d = base.path_join("dangling")
	DirAccess.make_dir_recursive_absolute(d)
	write_bytes(d.path_join("world-1.json"), gen_bytes(1))
	ok("setup: world-3.json -> missing outside path", ln_s(out.path_join("missing.json"), d.path_join("world-3.json")))
	s = start_session(d)
	eq("dangling link: read-only, link target not created", [s.state, FileAccess.file_exists(out.path_join("missing.json"))], ["readonly", false])
	s.shutdown()

	# A link that appears at the commit target after open: not written through, session read-only.
	d = base.path_join("commit-target")
	DirAccess.make_dir_recursive_absolute(d)
	s = start_session(d)
	var ready_first: bool = s.state == "ready" and s.world.get("seq") == 1
	ok("setup: world-2.json -> outside file after open", ln_s(out.path_join("valid.json"), d.path_join("world-2.json")))
	r = s.submit("enable_field", ["F01"])
	var r2: Dictionary = s.submit("build", ["F01", "C1", 6, 6, 0])
	var c1: Array = codes(r["reasons"])
	eq("link at commit target: save refused, session read-only, world unchanged, next command refused",
		[ready_first, r["ok"], c1.size() == 1 and String(c1[0]).begins_with("SAVE_FAILED"), s.state, s.world["seq"], s.world["devices"].size(), codes(r2["reasons"])],
		[true, false, true, "readonly", 1, 0, ["READ_ONLY"]])
	eq("link at commit target: no pending, own lock released, link kept, outside untouched",
		[names_at(d), is_link_at(d.path_join("world-2.json")), snapshot(out) == out_snap], [["world-1.json", "world-2.json"], true, true])
	s.shutdown()

	# Cleanup meets a link: the commit stands, the link is not removed, the root turns read-only.
	d = base.path_join("cleanup")
	DirAccess.make_dir_recursive_absolute(d)
	s = start_session(d)
	s.submit("enable_field", ["F01"])
	s.submit("build", ["F01", "G1", 2, 2, 0])
	var three: bool = s.world.get("seq") == 3 and s.state == "ready"
	DirAccess.remove_absolute(d.path_join("world-1.json"))
	ok("setup: world-1.json replaced by a link before the 4th commit", ln_s(out.path_join("valid.json"), d.path_join("world-1.json")))
	r = s.submit("build", ["F01", "N2", 6, 2, 0])
	r2 = s.submit("build", ["F01", "C1", 9, 9, 0])
	eq("cleanup meets link: commit 4 stands, session read-only with link notice, next command refused",
		[three, r["ok"], s.world["seq"], s.state, s.message.contains("world-1.json"), codes(r2["reasons"])],
		[true, true, 4, "readonly", true, ["READ_ONLY"]])
	s.shutdown()
	eq("cleanup meets link: link kept, generations 2..4 kept, lock released, outside untouched",
		[names_at(d), is_link_at(d.path_join("world-1.json")), snapshot(out) == out_snap],
		[["world-1.json", "world-2.json", "world-3.json", "world-4.json"], true, true])


# F03-03: a newer schema or other rules/content is classified before any schema-1 number rule.
func r03_versions(scratch: String) -> void:
	cur = "F03-03"
	var cases := [
		["future schema 2 with a fraction (review probe)", {"seq": 2, "schema": 2, "new_ratio": 0.5}, "future", "blocked"],
		["future schema 2 without schema-1 keys", {"seq": 2, "schema": 2, "fields": "<erase>", "researched": "<erase>", "t": 0.25}, "future", "blocked"],
		["other rules with a fraction", {"seq": 2, "rules": "formal-f1-rules-2", "new_ratio": 0.5}, "mismatch", "blocked"],
		["other content with a fraction", {"seq": 2, "content": "formal-f1-content-9.9.9", "t": 1.5}, "mismatch", "blocked"],
		["other catalog_sha256 with a big number", {"seq": 2, "catalog_sha256": "0".repeat(64), "t": 1.0e17}, "mismatch", "blocked"],
	]
	var i := 0
	for c in cases:
		i += 1
		var d := fresh(scratch, "version-%d" % i)
		write_bytes(d.path_join("world-1.json"), gen_bytes(1))
		var fw := mutate(World.new_world(cat, 0), c[1])
		var fb := Codec.envelope_bytes(fw)
		var kind: String = Codec.decode(cat, fb)["kind"]
		write_bytes(d.path_join("world-2.json"), fb)
		var snap := snapshot(d)
		var s = start_session(d)
		var r: Dictionary = s.submit("build", ["F01", "C1", 3, 3, 0])
		s.shutdown()
		eq("%s: codec %s; session %s, build refused, no quarantine, no new generation, files untouched" % [c[0], c[2], c[3]],
			[kind, s.state, codes(r["reasons"]), files_of(d), snapshot(d) == snap],
			[c[2], c[3], ["READ_ONLY"], ["world-1.json", "world-2.json"], true])
	var w := World.new_world(cat, 0)
	for sv in [1.5, "2", 0, true]:
		eq("schema %s (%s) is invalid, not future" % [str(sv), type_string(typeof(sv))],
			Codec.decode(cat, Codec.envelope_bytes(mutate(w, {"schema": sv})))["kind"], "invalid")


# F03-06: file-name seq range equals the codec's (1..2^53-1); a high generation loads, an
# exhausted or over-bound root never silently becomes a new save.
func r06_seq(scratch: String) -> void:
	cur = "F03-06"
	eq("name_seq: 16 digits, 2^53-1, 2^53, 17 digits, leading zero, pending suffix",
		[WorldStore.name_seq("world-1000000000000000.json"), WorldStore.name_seq("world-9007199254740991.json"),
			WorldStore.name_seq("world-9007199254740992.json"), WorldStore.name_seq("world-10000000000000000.json"),
			WorldStore.name_seq("world-01.json"), WorldStore.name_seq("world-7.json.pending")],
		[1000000000000000, MAX, -1, -1, -1, 7])

	# 16-digit generation (review probe sixteen_digit_generation).
	var d := fresh(scratch, "seq16")
	var p16 := d.path_join("world-1000000000000000.json")
	write_bytes(p16, gen_bytes(1000000000000000))
	var sha16 := FileAccess.get_sha256(p16)
	var s = start_session(d)
	eq("16-digit generation loads (not a new save)", [s.state, s.message, s.world.get("seq"), s.store.seq_hw],
		["ready", "已加载存档", 1000000000000000, 1000000000000000])
	var r: Dictionary = s.submit("build", ["F01", "C1", 3, 3, 0])
	eq("next commit is seq 1000000000000001; original unchanged",
		[r["ok"], s.world["seq"], files_of(d), FileAccess.get_sha256(p16) == sha16],
		[true, 1000000000000001, ["world-1000000000000000.json", "world-1000000000000001.json", "writer.lock/owner.json"], true])
	s.shutdown()

	# Generation at the bound: loads read-only, nothing written.
	d = fresh(scratch, "seq-max")
	write_bytes(d.path_join("world-9007199254740991.json"), gen_bytes(MAX))
	var snap := snapshot(d)
	s = start_session(d)
	r = s.submit("build", ["F01", "C1", 3, 3, 0])
	eq("seq 2^53-1: loaded read-only (seq exhausted), no takeover offered, command refused",
		[s.state, s.world.get("seq"), s.store.locked, s.lock_conflict, s.message.contains("上限"), codes(r["reasons"])],
		["readonly", MAX, false, false, true, ["READ_ONLY"]])
	s.shutdown()
	eq("seq 2^53-1: files untouched", snapshot(d) == snap, true)

	# Commit reaching the bound: it stands, then the session is read-only.
	d = fresh(scratch, "seq-max-1")
	write_bytes(d.path_join("world-9007199254740990.json"), gen_bytes(MAX - 1))
	s = start_session(d)
	var st0: String = s.state
	r = s.submit("build", ["F01", "C1", 3, 3, 0])
	var r2: Dictionary = s.submit("build", ["F01", "C1", 6, 6, 0])
	eq("commit of seq 2^53-1 stands, then read-only and refused",
		[st0, r["ok"], s.world["seq"], s.state, s.message.contains("上限"), codes(r2["reasons"])],
		["ready", true, MAX, "readonly", true, ["READ_ONLY"]])
	s.shutdown()
	eq("seq bound: lock released, both generations kept", files_of(d), ["world-9007199254740990.json", "world-9007199254740991.json"])

	# Over-bound names: never read, never a silent new save.
	d = fresh(scratch, "seq-over-only")
	write_bytes(d.path_join("world-10000000000000000.json"), gen_bytes(1))
	snap = snapshot(d)
	s = start_session(d)
	var note_ok := false
	for n in s.notes:
		note_ok = note_ok or String(n).begins_with("world-10000000000000000.json：编号超出上限")
	eq("17-digit name only: blocked (no new save), over-bound note, files untouched",
		[s.state, s.world.is_empty(), note_ok, snapshot(d) == snap], ["blocked", true, true, true])
	s.shutdown()
	d = fresh(scratch, "seq-over-beside")
	write_bytes(d.path_join("world-1.json"), gen_bytes(1))
	write_raw(d.path_join("world-9007199254740992.json"), "{}")
	snap = snapshot(d)
	s = start_session(d)
	r = s.submit("build", ["F01", "C1", 3, 3, 0])
	eq("2^53 name beside world-1: world-1 loaded read-only, command refused, files untouched",
		[s.state, s.world.get("seq"), codes(r["reasons"]), snapshot(d) == snap], ["readonly", 1, ["READ_ONLY"], true])
	s.shutdown()
