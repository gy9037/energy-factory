extends SceneTree
## FT-07 S9 F04 [R6] layout scale measurement (kickoff checklist F04). Test-only and measure only: no
## product file is changed and no time here is a pass / fail threshold. Fixtures are explicit data
## fixtures (no product command opens F02-F06), built like tests/formal/ft05_v09_runner.gd
## build("regular"): all tech, every expansion bought, per open field N1-N4 + U1 (L2), 4 x G1, 4 x C1,
## then U1 (L2) on every free buildable cell (row scan, rot 0):
##   dense6     all six fields = FT-05 "dense" (world hash asserted equal to the FT-05 profile hash)
##   dense_f01  only F01 open (the first field)
##   dense_f06  only F06 open (the largest field)
##   max_u1     all six fields, one U1 (L2) on every buildable cell (global N = all buildable cells)
## Coins are then set to PERF_COINS so every buy is funded (a fixture value, not a reachable balance).
## Intents per field (F01, F06): keep, rotate_1x1 (every 1x1 row rot + 1: moves), sell_half (every
## second U1 dropped), replace_half (every second U1 -> C1 on its cell: sell + buy), mixed (U1 i % 4:
## keep / rotate / drop / C1), sell_all (empty layout), buy_all (the layout again on the world after
## sell_all).
## model    per fixture / field / intent, K samples: normalize_intent, the sort of the items, match_rows,
##          _issues, _risks, key_doc + SHA-256, quote, apply (pure) and, on its candidate, the world
##          deep copy, World.validate, Codec.envelope_bytes and Codec.decode. Counts: global / field N,
##          keep / move / buy / sell lines, risks (by code) and risk ids, envelope bytes vs MAX_BYTES.
## store    per fixture, K samples: WorldStore.commit of the fixture world (write, read back, decode,
##          rename); the commit result is recorded, not asserted, except for dense6.
## session  per fixture / field: the real Session on a seeded dir (pinned clocks, counter nonces):
##          layout_quote / layout_issue_nonce / layout_apply (incl. the save) of K rotate_1x1 moves,
##          then one replace_half; I entries and I bytes (JSON) right after each issue.
## ui       (unless --no-ui) the real formal main scene (_process timed) in a 1280x720 SubViewport on
##          dense6 (fid F06, F01) and max_u1 (F06): modal open, then per round draft rebuild (re-quote),
##          Apply (frozen summary), Confirm (issue + apply + save); every _process and main-loop
##          interval. Headless: the dummy renderer draws nothing, so these are not real render times;
##          windowed (no --headless): the SubViewport is drawn by the real renderer every frame.
## Every wall-clock value sits under a "timing" key; counts and sizes are outside it.
## Run: HOME=<dir> Godot --headless --path <worktree> --script tests/formal/ft07_perf_runner.gd \
##        ++ --scratch=<abs dir> --out=<abs json path> [--k=N] [--no-ui]
## Writes only below --scratch and to --out. Exit code 0 only if every check passed.

const Catalog = preload("res://src/formal/content/catalog.gd")
const Econ = preload("res://src/formal/model/econ.gd")
const World = preload("res://src/formal/model/world.gd")
const Layout = preload("res://src/formal/model/layout.gd")
const Codec = preload("res://src/formal/save/codec.gd")
const WorldStore = preload("res://src/formal/save/world_store.gd")
const Session = preload("res://src/formal/session/session.gd")

## world_hash of the "dense" scenario in run-20261016T060545Z-profile (= ft05_v09_runner HASH["dense"]).
const HASH_DENSE := "0b895b5945244b981e9599cf56cce31203b2939777c3c312800ce2b64e5c1cc1"
const PERF_COINS := "100000000000000"
const FIELDS := ["F01", "F06"]
const FIXTURES := ["dense6", "dense_f01", "dense_f06", "max_u1"]
const SESSION_CASES := [["dense6", "F01"], ["dense6", "F06"], ["dense_f01", "F01"], ["dense_f06", "F06"], ["max_u1", "F06"]]
const UI_CASES := [["dense6", "F06"], ["dense6", "F01"], ["max_u1", "F06"]]
## FT-02 candidates (not locked): 4 ms / 15 ms / 33 ms. Counted only.
const CANDIDATE_US := [4000, 15000, 33000]


## The product main scene unchanged; only _process is wrapped with a timer.
class TimedMain extends "res://src/formal/formal_main.gd":
	var process_us: Array = []

	func _process(dt: float) -> void:
		var b := Time.get_ticks_usec()
		super._process(dt)
		process_us.append(Time.get_ticks_usec() - b)


var cat
var eco
var results: Array = []
var record := {}
var cur := ""
var scratch := ""
var out := ""
var k := 7
var ui := true
var wall := 0
var mono := 1000000
var nonce_ctr := 0


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--scratch="):
			scratch = a.substr(10).simplify_path()
		elif a.begins_with("--out="):
			out = a.substr(6)
		elif a.begins_with("--k="):
			k = int(a.substr(4))
		elif a == "--no-ui":
			ui = false
	call_deferred("run")


func run() -> void:
	var t0 := Time.get_ticks_msec()
	cur = "setup"
	if not ok("--scratch is an absolute path", scratch != "" and scratch.is_absolute_path(), scratch) \
			or not ok("k >= 3", k >= 3, k):
		finish(t0)
		return
	DirAccess.make_dir_recursive_absolute(scratch)
	var lr: Dictionary = Catalog.load_dir()
	if not ok("catalog loads", lr["ok"], lr.get("error", "")):
		finish(t0)
		return
	cat = lr["catalog"]
	eco = Econ.load_dir()["eco"]
	record = {"runner": "tests/formal/ft07_perf_runner.gd", "engine": Engine.get_version_info()["string"], "k": k,
		"display_server": DisplayServer.get_name(), "video_adapter": RenderingServer.get_video_adapter_name(),
		"perf_coins_uC": PERF_COINS, "max_bytes": Codec.MAX_BYTES, "txn_log_max": World.TXN_LOG_MAX,
		"fields": FIELDS, "ui": ui, "max_fps": Engine.max_fps,
		"vsync_mode": DisplayServer.window_get_vsync_mode(), "screen_refresh_rate": DisplayServer.screen_get_refresh_rate()}
	var fx := fixtures()
	record["model"] = model_phase(fx)
	record["store"] = store_phase(fx)
	record["session"] = session_phase(fx)
	if ui:
		if DisplayServer.get_name() == "headless":
			record["ui_note"] = "headless engine: the viewport draw is the dummy renderer; _process and main-loop intervals only, no real render"
		else:
			record["ui_note"] = "windowed engine (display server %s, adapter %s): the SubViewport (UPDATE_ALWAYS) is drawn by the real renderer every frame; intervals include the render and the vsync wait (vsync mode %d)" % [DisplayServer.get_name(), RenderingServer.get_video_adapter_name(), DisplayServer.window_get_vsync_mode()]
		record["ui_cases"] = await ui_phase(fx)
	finish(t0)


func finish(t0: int) -> void:
	var fails := results.filter(func(r): return not r["ok"])
	for r in fails:
		print("FAIL [%s] %s :: %s" % [r["case"], r["name"], r["detail"]])
	record["checks"] = results.size()
	record["failures"] = fails.size()
	record["timing"] = {"elapsed_ms": Time.get_ticks_msec() - t0}
	record["results"] = results
	if out != "":
		var f := FileAccess.open(out, FileAccess.WRITE)
		f.store_string(JSON.stringify(record, " ", false))
		f.close()
	print("FT07_PERF checks=%d failures=%d elapsed_ms=%d" % [results.size(), fails.size(), record["timing"]["elapsed_ms"]])
	quit(0 if fails.is_empty() and results.size() > 0 else 1)


func ok(name: String, cond: bool, detail = "") -> bool:
	results.append({"case": cur, "name": name, "ok": cond, "detail": "" if cond else str(detail)})
	return cond


func eq(name: String, got, want) -> bool:
	return ok(name, got == want, "got %s want %s" % [str(got), str(want)])


func stats(a: Array) -> Dictionary:
	if a.is_empty():
		return {"n": 0}
	var s := a.duplicate()
	s.sort()
	var over := []
	for lim in CANDIDATE_US:
		over.append(a.filter(func(x): return x > lim).size())
	return {"n": s.size(), "min": s[0], "p50": s[s.size() / 2], "p95": s[mini(s.size() - 1, int(s.size() * 0.95))],
		"max": s.back(), "mean": snappedf(a.reduce(func(x, y): return x + y, 0) / float(a.size()), 0.1),
		"over_4ms_15ms_33ms": over}


func timed(t: Dictionary) -> Dictionary:
	var o := {}
	for key in t:
		o[key] = {"samples_us": t[key], "stats": stats(t[key])}
	return o


static func h(w: Dictionary) -> String:
	return Codec.payload_text(w).sha256_text()


static func nonce(n: int) -> String:
	return String.num_int64(n, 16).lpad(32, "0")


func next_bytes() -> PackedByteArray:
	nonce_ctr += 1
	var b := PackedByteArray()
	b.resize(16)
	b.fill(0)
	for i in 8:
		b[15 - i] = (nonce_ctr >> (8 * i)) & 0xff
	return b


func fresh(name: String) -> String:
	var d := scratch.path_join(name)
	if DirAccess.dir_exists_absolute(d):
		ok("scratch dir %s is new" % name, false, d)
	DirAccess.make_dir_recursive_absolute(d)
	return d


func pin(s) -> void:
	s.wall_clock = func(): return wall
	s.mono_clock = func(): return mono


# ---------------------------------------------------------------- fixtures


func add(w: Dictionary, used: Dictionary, fid: String, kind: String, level: int) -> int:
	var f: Dictionary = cat.fields[fid]
	for y in f["h"]:
		for x in f["w"]:
			var cells := World.placed_cells(cat, kind, x, y, 0)
			var fits := true
			for c in cells:
				if used.has(c) or World.land(cat, w, fid, c.x, c.y)["state"] != "buildable":
					fits = false
					break
			if not fits:
				continue
			for c in cells:
				used[c] = true
			var id: int = w["next_device_id"]
			w["next_device_id"] += 1
			var d := World.new_device(cat, id, kind, fid, x, y, 0)
			d["level"] = level
			w["devices"].append(d)
			return id
	return 0


func open_field(w: Dictionary, fi: int) -> String:
	var fid: String = cat.field_order[fi]
	var fr := World.field_rec(w, fid)
	fr["enabled"] = true
	fr["expansions_bought"] = cat.fields[fid]["expansions"].duplicate()
	fr["priority"] = "sale"
	return fid


func build(fis: Array, regular: bool) -> Dictionary:
	var w := World.new_world(cat, 1792100000000)
	w["researched"] = cat.node_order.duplicate()
	w["coins_uC"] = "1000000000"
	w["t"] = 360
	for fi in fis:
		var fid := open_field(w, fi)
		var used := {}
		if regular:
			for kind in ["N1", "N2", "N3", "N4", "U1"]:
				add(w, used, fid, kind, 2)
			for i in 4:
				add(w, used, fid, "G1", 0)
			for i in 4:
				add(w, used, fid, "C1", 0)
		while add(w, used, fid, "U1", 2) != 0:
			pass
	return w


func fixtures() -> Dictionary:
	cur = "fixtures"
	var fx := {"dense6": build([0, 1, 2, 3, 4, 5], true), "dense_f01": build([0], true),
		"dense_f06": build([5], true), "max_u1": build([0, 1, 2, 3, 4, 5], false)}
	eq("dense6 world hash == FT-05 dense profile hash", h(fx["dense6"]), HASH_DENSE)
	var empty := build([0, 1, 2, 3, 4, 5], false)
	empty["devices"] = []
	var cells := {}
	var total := 0
	for fid in cat.field_order:
		var n := 0
		for y in cat.fields[fid]["h"]:
			for x in cat.fields[fid]["w"]:
				if World.land(cat, empty, fid, x, y)["state"] == "buildable":
					n += 1
		cells[fid] = {"w": cat.fields[fid]["w"], "h": cat.fields[fid]["h"], "buildable": n}
		total += n
	record["buildable"] = {"per_field": cells, "total": total}
	var info := {}
	for name in FIXTURES:
		var w: Dictionary = fx[name]
		var h0 := h(w)
		w["coins_uC"] = PERF_COINS
		eq(name + ": World.validate == [] (coins = PERF_COINS)", World.validate(cat, w), [])
		var per := {}
		for d in w["devices"]:
			if not per.has(d["field"]):
				per[d["field"]] = {"n": 0, "n_1x1": 0, "kinds": {}}
			var p: Dictionary = per[d["field"]]
			p["n"] += 1
			if cat.size(d["kind"], 0) == Vector2i(1, 1):
				p["n_1x1"] += 1
			p["kinds"][d["kind"]] = p["kinds"].get(d["kind"], 0) + 1
		info[name] = {"n_global": w["devices"].size(), "per_field": per, "hash_fixture": h0, "hash_perf": h(w)}
	eq("max_u1 N == buildable cells of all fields", fx["max_u1"]["devices"].size(), total)
	record["fixtures"] = info
	return fx


# ---------------------------------------------------------------- intents


func rows_of(w: Dictionary, fid: String) -> Array:
	var a: Array = []
	for d in w["devices"]:
		if d["field"] == fid:
			a.append(d)
	return a


static func it_of(d: Dictionary, kind := "", rot := -1) -> Dictionary:
	return {"kind": d["kind"] if kind == "" else kind, "x": d["x"], "y": d["y"], "rot": d["rot"] if rot < 0 else rot}


func one(kind: String) -> bool:
	return cat.size(kind, 0) == Vector2i(1, 1)


## name -> {items, want: expected line counts}. Items in world row order (not normalised).
func intents(w: Dictionary, fid: String) -> Dictionary:
	var rows := rows_of(w, fid)
	var n := rows.size()
	var keep: Array = []
	var rot: Array = []
	var half: Array = []
	var repl: Array = []
	var mixed: Array = []
	var n1 := 0
	var u := 0
	var cnt := [0, 0, 0, 0]
	for d in rows:
		keep.append(it_of(d))
		if one(d["kind"]):
			n1 += 1
			rot.append(it_of(d, "", (d["rot"] + 1) % 4))
		else:
			rot.append(it_of(d))
		if d["kind"] != "U1":
			half.append(it_of(d))
			repl.append(it_of(d))
			mixed.append(it_of(d))
			continue
		if u % 2 == 0:
			half.append(it_of(d))
			repl.append(it_of(d))
		else:
			repl.append(it_of(d, "C1"))
		match u % 4:
			0:
				mixed.append(it_of(d))
			1:
				mixed.append(it_of(d, "", (d["rot"] + 1) % 4))
			3:
				mixed.append(it_of(d, "C1"))
		cnt[u % 4] += 1
		u += 1
	var odd := u / 2
	return {
		"keep": {"items": keep, "want": {"keep": n, "move": 0, "buy": 0, "sell": 0}},
		"rotate_1x1": {"items": rot, "want": {"keep": n - n1, "move": n1, "buy": 0, "sell": 0}},
		"sell_half": {"items": half, "want": {"keep": n - odd, "move": 0, "buy": 0, "sell": odd}},
		"replace_half": {"items": repl, "want": {"keep": n - odd, "move": 0, "buy": odd, "sell": odd}},
		"mixed": {"items": mixed, "want": {"keep": n - u + cnt[0], "move": cnt[1], "buy": cnt[3], "sell": cnt[2] + cnt[3]}},
		"sell_all": {"items": [], "want": {"keep": 0, "move": 0, "buy": 0, "sell": n}},
	}


static func ops_of(q: Dictionary) -> Dictionary:
	var o := {"keep": 0, "move": 0, "buy": 0, "sell": 0}
	for l in q["lines"]:
		o[l["op"]] += 1
	return o


static func codes(a: Array) -> Array:
	return a.map(func(x): return x["code"])


# ---------------------------------------------------------------- model


func model_phase(fx: Dictionary) -> Array:
	var rows: Array = []
	for name in FIXTURES:
		var w: Dictionary = fx[name]
		for fid in FIELDS:
			if rows_of(w, fid).is_empty():
				continue
			var its := intents(w, fid)
			for iname in its:
				rows.append(measure(name, w, fid, iname, its[iname]["items"], its[iname]["want"]))
			cur = "model %s %s buy_all setup" % [name, fid]
			var q0 := Layout.quote(cat, eco, w, {"field": fid, "items": []})
			nonce_ctr += 1
			var e := Layout.apply(cat, eco, w, {"field": fid, "items": []}, nonce(nonce_ctr), q0["quote_key"])
			if ok("sell_all applied (base of buy_all)", e["ok"], e["reasons"]):
				var n: int = its["keep"]["items"].size()
				rows.append(measure(name, e["world"], fid, "buy_all", its["keep"]["items"],
					{"keep": 0, "move": 0, "buy": n, "sell": 0}))
	return rows


func measure(fx_name: String, w: Dictionary, fid: String, iname: String, items: Array, want: Dictionary) -> Dictionary:
	cur = "model %s %s %s" % [fx_name, fid, iname]
	var rows := rows_of(w, fid)
	var intent := {"field": fid, "items": items}
	var t := {"normalize": [], "sort": [], "match": [], "issues": [], "risks": [], "key_doc": [], "quote": [],
		"apply": [], "deep_copy": [], "validate": [], "envelope": [], "decode": []}
	var q: Dictionary = {}
	var a: Dictionary = {}
	var bytes := PackedByteArray()
	var dec_kind := ""
	for s in k:
		var b := Time.get_ticks_usec()
		var n := Layout.normalize_intent(cat, fid, items)
		t["normalize"].append(Time.get_ticks_usec() - b)
		var raw := items.duplicate()
		b = Time.get_ticks_usec()
		raw.sort_custom(func(x, y): return Layout._item_less(x, y))
		t["sort"].append(Time.get_ticks_usec() - b)
		b = Time.get_ticks_usec()
		var m := Layout.match_rows(rows, n["items"])
		t["match"].append(Time.get_ticks_usec() - b)
		var bought: Array = []
		for ti in n["items"].size():
			if m["target"][ti] < 0:
				bought.append(n["items"][ti])
		b = Time.get_ticks_usec()
		Layout._issues(cat, w, fid, n["items"], bought)
		t["issues"].append(Time.get_ticks_usec() - b)
		b = Time.get_ticks_usec()
		Layout._risks(cat, eco, rows, n["items"], m)
		t["risks"].append(Time.get_ticks_usec() - b)
		b = Time.get_ticks_usec()
		q = Layout.quote(cat, eco, w, intent)
		t["quote"].append(Time.get_ticks_usec() - b)
		if not q["ok"]:
			break
		b = Time.get_ticks_usec()
		Layout.canonical(Layout.key_doc(cat, w, q)).sha256_text()
		t["key_doc"].append(Time.get_ticks_usec() - b)
		nonce_ctr += 1
		b = Time.get_ticks_usec()
		a = Layout.apply(cat, eco, w, intent, nonce(nonce_ctr), q["quote_key"])
		t["apply"].append(Time.get_ticks_usec() - b)
		b = Time.get_ticks_usec()
		w.duplicate(true)
		t["deep_copy"].append(Time.get_ticks_usec() - b)
		if not a["ok"]:
			continue
		b = Time.get_ticks_usec()
		World.validate(cat, a["world"])
		t["validate"].append(Time.get_ticks_usec() - b)
		b = Time.get_ticks_usec()
		bytes = Codec.envelope_bytes(a["world"])
		t["envelope"].append(Time.get_ticks_usec() - b)
		b = Time.get_ticks_usec()
		dec_kind = Codec.decode(cat, bytes)["kind"]
		t["decode"].append(Time.get_ticks_usec() - b)
	var row := {"fixture": fx_name, "field": fid, "intent": iname, "n_global": w["devices"].size(),
		"n_field": rows.size(), "items": items.size()}
	if not ok("quote ok", q.get("ok", false), q.get("reasons", "")):
		row["timing"] = timed(t)
		return row
	var ops := ops_of(q)
	eq("line counts", ops, want)
	var by := {}
	var ids := 0
	for r in q["risks"]:
		by[r["code"]] = by.get(r["code"], 0) + 1
		ids += r["ids"].size()
	eq("no issues", codes(q["issues"]), [])
	ok("funded", q["funding"]["ok"], q["funding"])
	ok("apply ok", a.get("ok", false), a.get("reasons", ""))
	if a.get("ok", false):
		eq("candidate validates", World.validate(cat, a["world"]), [])
		eq("envelope decodes", dec_kind, "valid")
	row.merge({"ops": ops, "risks": q["risks"].size(), "risk_ids": ids, "risks_by_code": by,
		"buy_C": q["buy_C"], "refund_C": q["refund_C"], "net_C": q["net_C"], "apply_ok": a.get("ok", false),
		"envelope_bytes": bytes.size(), "fits_max_bytes": bytes.size() <= Codec.MAX_BYTES,
		"timing": timed(t)})
	return row


# ---------------------------------------------------------------- store


func seed_dir(w: Dictionary, dir: String) -> Dictionary:
	var st := WorldStore.new(cat, dir)
	st.open()
	var c: Dictionary = st.commit(w)
	st.close()
	return c


func store_phase(fx: Dictionary) -> Array:
	var rows: Array = []
	for name in FIXTURES:
		cur = "store " + name
		var w: Dictionary = fx[name]
		var st := WorldStore.new(cat, fresh("store-" + name))
		st.open()
		var us: Array = []
		var res: Array = []
		var size := 0
		for s in k:
			var b := Time.get_ticks_usec()
			var c: Dictionary = st.commit(w)
			us.append(Time.get_ticks_usec() - b)
			res.append("ok" if c["ok"] else str(c["error"]))
			if c["ok"]:
				size = Codec.envelope_bytes(c["world"]).size()
		st.close()
		var raw := Codec.envelope_bytes(w).size()
		if name == "dense6":
			eq("dense6 commits", res, Array(range(k)).map(func(_i): return "ok"))
		rows.append({"fixture": name, "n_global": w["devices"].size(), "envelope_bytes": raw,
			"committed_bytes": size, "max_bytes": Codec.MAX_BYTES, "fits_max_bytes": raw <= Codec.MAX_BYTES,
			"commit_results": res, "timing": timed({"commit": us})})
	return rows


# ---------------------------------------------------------------- session


func session_phase(fx: Dictionary) -> Array:
	var rows: Array = []
	for cs in SESSION_CASES:
		var name: String = cs[0]
		var fid: String = cs[1]
		cur = "session %s %s" % [name, fid]
		var w: Dictionary = fx[name]
		var dir := fresh("session-%s-%s" % [name, fid])
		var c := seed_dir(w, dir)
		var row := {"fixture": name, "field": fid, "n_global": w["devices"].size(), "n_field": rows_of(w, fid).size(),
			"seeded": c["ok"], "seed_error": "" if c["ok"] else str(c["error"])}
		if not c["ok"]:
			rows.append(row)
			continue
		wall = int(w["wall_consumed_ms"])
		mono = 1000000
		var s = Session.new()
		pin(s)
		s.nonce_bytes = func(): return next_bytes()
		var b := Time.get_ticks_usec()
		s.start(PackedStringArray(["--verification-dir=" + dir]))
		var t := {"start": [Time.get_ticks_usec() - b], "layout_quote": [], "layout_issue_nonce": [], "layout_apply": []}
		var f := 0
		while s.state != "ready" and f < 5:
			s.frame()
			f += 1
		if not eq("ready after start (clocks pinned, no gap)", s.state, "ready"):
			s.store.close()
			rows.append(row)
			continue
		var isz: Array = []
		var moved: Array = []
		var want_moves: Array = []
		var seq0: int = s.world["seq"]
		for r in k + 1:
			var its := intents(s.world, fid)
			var iname := "rotate_1x1" if r < k else "replace_half"
			var items: Array = its[iname]["items"]
			want_moves.append(its[iname]["want"])
			b = Time.get_ticks_usec()
			var q: Dictionary = s.layout_quote(fid, items)
			var tq := Time.get_ticks_usec() - b
			b = Time.get_ticks_usec()
			var iss: Dictionary = s.layout_issue_nonce(fid, items, q["quote_key"])
			var ti := Time.get_ticks_usec() - b
			isz.append({"entries": s.layout_issued.size(), "items": items.size(),
				"bytes_json": JSON.stringify(s.layout_issued).to_utf8_buffer().size()})
			if not ok("%s round %d issued" % [iname, r], iss["ok"], iss["reasons"]):
				break
			b = Time.get_ticks_usec()
			var a: Dictionary = s.layout_apply(fid, iss["nonce"], q["quote_key"])
			var ta := Time.get_ticks_usec() - b
			if not ok("%s round %d applied and saved" % [iname, r], a["ok"] and not a["replayed"], a["reasons"]):
				break
			eq("%s round %d: I empty after apply" % [iname, r], s.layout_issued.size(), 0)
			var res: Dictionary = a["receipt"]["result"]
			var got := {"move": res["moved"].size(), "buy": res["bought"].size(), "sell": res["sold"].size()}
			var wm: Dictionary = its[iname]["want"]
			eq("%s round %d receipt counts" % [iname, r], got, {"move": wm["move"], "buy": wm["buy"], "sell": wm["sell"]})
			moved.append(got)
			if r < k:
				t["layout_quote"].append(tq)
				t["layout_issue_nonce"].append(ti)
				t["layout_apply"].append(ta)
			else:
				row["replace_half"] = {"n": 1, "counts": got, "timing": {"layout_quote_us": tq,
					"layout_issue_nonce_us": ti, "layout_apply_us": ta}}
		eq("one generation per transaction", s.world["seq"] - seq0, k + 1)
		row.merge({"rounds": k, "receipts": moved, "I_after_issue": isz, "state": s.state,
			"envelope_bytes_last": Codec.envelope_bytes(s.world).size(), "timing": timed(t)})
		s.store.close()
		rows.append(row)
	return rows


# ---------------------------------------------------------------- ui


func pump(n: int, into: Array) -> void:
	var last := Time.get_ticks_usec()
	for i in n:
		await process_frame
		var now := Time.get_ticks_usec()
		into.append(now - last)
		last = now


## A synchronous UI action of us microseconds (run inside one main-loop iteration): t[key] gets us, and
## t["frame_" + key] us plus the interval from its end to the next process_frame (the rest of that
## iteration, deferred calls and draw included); the interval also goes to t["interval"].
func act(t: Dictionary, key: String, us: int) -> void:
	var iv: Array = []
	await pump(1, iv)
	t[key].append(us)
	t["frame_" + key].append(us + iv[0])
	t["interval"].append(iv[0])


func rotated(items: Array) -> Array:
	var a: Array = []
	for it in items:
		a.append({"kind": it["kind"], "x": it["x"], "y": it["y"], "rot": (it["rot"] + 1) % 4 if one(it["kind"]) else it["rot"]})
	return a


func ui_phase(fx: Dictionary) -> Array:
	var rows: Array = []
	for cs in UI_CASES:
		var name: String = cs[0]
		var fid: String = cs[1]
		cur = "ui %s %s" % [name, fid]
		var w: Dictionary = fx[name]
		var dir := fresh("ui-%s-%s" % [name, fid])
		var c := seed_dir(w, dir)
		var row := {"fixture": name, "field": fid, "n_global": w["devices"].size(), "n_field": rows_of(w, fid).size(),
			"window": [1280, 720], "ui_scale": 100, "seeded": c["ok"]}
		if not c["ok"]:
			row["seed_error"] = str(c["error"])
			rows.append(row)
			continue
		wall = int(w["wall_consumed_ms"])
		mono = 1000000
		var sv := SubViewport.new()
		sv.size = Vector2i(1280, 720)
		sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		root.add_child(sv)
		var m = TimedMain.new()
		m.autostart = false
		sv.add_child(m)
		m.fid = fid
		m.session_hook = pin
		var t := {"boot": [], "open": [], "rebuild": [], "apply_btn": [], "confirm": [],
			"frame_boot": [], "frame_open": [], "frame_rebuild": [], "frame_apply_btn": [], "frame_confirm": [], "interval": []}
		var b := Time.get_ticks_usec()
		m.boot(PackedStringArray(["--verification-dir=" + dir, "--ui-scale=100"]))
		await act(t, "boot", Time.get_ticks_usec() - b)
		await pump(2, t["interval"])
		if not eq("ready after boot", m.session.state, "ready"):
			await unmount(sv)
			rows.append(row)
			continue
		var d = m.layout_dlg
		b = Time.get_ticks_usec()
		m.layout_btn.pressed.emit()
		var us := Time.get_ticks_usec() - b
		ok("modal open on %s" % fid, d.visible and d.fid == fid, [d.visible, d.fid])
		eq("draft = field rows", d.items.size(), row["n_field"])
		await act(t, "open", us)
		await pump(2, t["interval"])
		var diff_len: Array = []
		for r in k:
			var q0: int = d.quotes_made
			d.items = rotated(d.items)
			d.dirty = true
			b = Time.get_ticks_usec()
			d._rebuild()
			us = Time.get_ticks_usec() - b
			eq("round %d: one re-quote on the draft change" % r, d.quotes_made - q0, 1)
			diff_len.append(d.diff.text.length())
			await act(t, "rebuild", us)
			b = Time.get_ticks_usec()
			d.apply_btn.pressed.emit()
			us = Time.get_ticks_usec() - b
			if not ok("round %d: confirmation open" % r, d.ask.visible, d.apply_msg.text):
				break
			await act(t, "apply_btn", us)
			var rev0: int = World.field_rec(m.session.world, fid)["field_rev"]
			var seq0: int = m.session.world["seq"]
			b = Time.get_ticks_usec()
			d.ask.ok_btn.pressed.emit()
			us = Time.get_ticks_usec() - b
			ok("round %d: applied and saved" % r, World.field_rec(m.session.world, fid)["field_rev"] == rev0 + 1
				and m.session.world["seq"] == seq0 + 1, d.apply_msg.text)
			await act(t, "confirm", us)
			await pump(2, t["interval"])
		t["process"] = m.process_us.duplicate()
		var mx := 0
		for key in ["interval", "process", "frame_boot", "frame_open", "frame_rebuild", "frame_apply_btn", "frame_confirm"]:
			for x in t[key]:
				mx = maxi(mx, x)
		var tt := timed(t)
		tt["max_frame_us"] = mx
		row.merge({"rounds": k, "diff_text_len": diff_len, "state": m.session.state, "frames": t["interval"].size(),
			"timing": tt})
		await unmount(sv)
		rows.append(row)
	return rows


func unmount(sv: SubViewport) -> void:
	root.remove_child(sv)
	sv.free()
	await process_frame
