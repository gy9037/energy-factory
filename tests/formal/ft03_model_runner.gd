extends SceneTree
## FT-03 headless model/save runner: T-01..T-09 (FT-03 kickoff checklist §9).
## Run: HOME=/tmp/godot-home Godot --headless --path <worktree> --script tests/formal/ft03_model_runner.gd \
##        ++ --scratch=<abs dir outside default user dirs> --out=<abs json path>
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


func _initialize() -> void:
	var scratch := ""
	var out := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--scratch="):
			scratch = a.substr(10)
		elif a.begins_with("--out="):
			out = a.substr(6)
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
	if scratch != "":
		t09(scratch)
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
	eq("v3 r1 is horizontal", cat.cells("G1", 1), [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0)])
	eq("L3 r1 = r90 formula", cat.cells("G4", 1), [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1)])
	eq("T4 r1", cat.cells("C3", 1), [Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(1, 2)])


# ---------------------------------------------------------------- T-02 / T-03
func t02_t03() -> void:
	var fx = JSON.parse_string(FileAccess.get_file_as_string("res://tests/formal/fixtures/ft01_layout_proofs.json"))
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
	eq("bootstrap 8 devices / 19 cells", [bw["devices"].size(), occupied(bw, "F01")], [8, 19])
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
	eq("alternative: 19 cells, 980 C, valid", [occupied(aw, "F01"), coins_C(aw), World.validate(cat, aw)], [19, 980, []])
	ok("alternative occupancy differs from Appendix E", World.occupancy(cat, aw, "F01") != World.occupancy(cat, bw, "F01"))


# ---------------------------------------------------------------- T-05
func t05() -> void:
	cur = "T-05"
	var w0 := bootstrap()
	var poor: Dictionary = w0.duplicate(true)
	poor["coins_uC"] = Dec.fmt(10 * Dec.UC_PER_C)
	var cases := [
		["build out of field + rock", w0, "build", ["F01", "G1", 15, 10, 0], ["OUT_OF_FIELD", "TERRAIN"]],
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
		["move onto rock + unpurchased", w0, "move", [1, 2, 2, 0, 1, 0, 0], ["TERRAIN", "UNPURCHASED:F01-E1"]],
		["move onto other device", w0, "move", [1, 2, 2, 0, 3, 3, 0], ["OCCUPIED:2"]],
		["move rotate into device", w0, "move", [1, 2, 2, 0, 2, 2, 1], ["OCCUPIED:3"]],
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
	# Commands commit generations; keep 3.
	for b in [["F01", "G1", 2, 2, 0], ["F01", "C1", 3, 3, 0], ["F01", "N2", 6, 2, 0], ["F01", "N1", 4, 2, 0]]:
		s.submit("build", b)
	eq("4 commands -> seq 5, keeps world-3..5", [s.world["seq"], files_of(d)], [5, ["world-3.json", "world-4.json", "world-5.json", "writer.lock/owner.json"]])
	var illegal: Dictionary = s.submit("build", ["F01", "C1", 2, 2, 0])
	eq("illegal command: no save", [illegal["ok"], codes(illegal["reasons"]), s.world["seq"], files_of(d).size()], [false, ["OCCUPIED:1"], 5, 4])
	s.shutdown()
	s = start_session(d)
	eq("reopen after commands: 4 devices", [s.world["seq"], s.world["devices"].size(), coins_C(s.world)], [5, 4, 2000 - 360 - 50 - 80 - 120])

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
	s.submit("build", ["F01", "G1", 2, 2, 0])
	s.submit("build", ["F01", "C1", 3, 3, 0])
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
