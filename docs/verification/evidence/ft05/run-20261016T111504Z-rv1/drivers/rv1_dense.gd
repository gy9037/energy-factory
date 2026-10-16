extends SceneTree
## R-V1 layered timing driver (evidence driver, not a product test; no product file is changed).
## Scenarios:
##   dense    the legal dense regular world of run-20261016T060545Z-profile "regular" (N=1783, six sale
##            fields, all selling). Model layer: plain Tick.step / 3dc7983 OperatingStep ("old") /
##            fa40e43 OperatingStep ("new"), each on its own caller deep copy, lane order rotated per
##            sample; then validate / payload / envelope / a real WorldStore.commit. Session layer:
##            Session.frame() with the clocks advanced 1 s. UI layer: mounted FormalMain._process().
##   block-c  large-c (= profile c-v2): one online frame through Session.frame, then FormalMain._process.
##   block-d  large-d (= profile d-v2): two online frames each (the second hits the entry cache).
## Every wall-clock number sits under a "timing" key; everything else must repeat exactly.
const Catalog = preload("res://src/formal/content/catalog.gd")
const Econ = preload("res://src/formal/model/econ.gd")
const World = preload("res://src/formal/model/world.gd")
const Tick = preload("res://src/formal/model/tick.gd")
const Step = preload("res://src/formal/model/operating_step.gd")
const Ref = preload("res://tests/formal/ft05_ref_operating_step.gd")
const Codec = preload("res://src/formal/save/codec.gd")
const Store = preload("res://src/formal/save/world_store.gd")
const Session = preload("res://src/formal/session/session.gd")
const FormalMain = preload("res://src/formal/formal_main.gd")

## world_hash of the profile fixtures (regular / c-v2 / d-v2 result.json).
const HASH := {"dense": "0b895b5945244b981e9599cf56cce31203b2939777c3c312800ce2b64e5c1cc1",
	"block-c": "eec3a2a4e7d3d46f3559df35fd64a29cdcc66b27192b43e2825a147dd884e449",
	"block-d": "48a9520b158c57f0034aee82e2c61e14b669b6252d83f5eb409540b7e780161f"}
## ref-lane trace of run-20261016T091913Z-blayer equiv-large-c / equiv-large-d per step:
## [t_after, recovery_reason, first_aid, aid_device, candidate_ticks]; forecast ticks of the cached lane.
const TRACE := {"block-c": [[1081, "normal_expiry_no_funds", 1, 522, 1914]],
	"block-d": [[1081, "waiting_for_existing_capacity", 0, 0, 1926], [1082, "waiting_for_existing_capacity", 0, 0, 1926]]}
const FORECAST := {"block-c": 1440, "block-d": 360}
const K := 45

## The product OperatingStep unchanged; step() only wraps super.step() with a timer and counters.
class TimedStep extends "res://src/formal/model/operating_step.gd":
	var calls: Array = []

	func step(cat, eco, w: Dictionary) -> Dictionary:
		var ct: int = candidate_ticks
		var ft: int = forecast_ticks
		var h: int = cache_hits
		var b := Time.get_ticks_usec()
		var r: Dictionary = super.step(cat, eco, w)
		calls.append({"us": Time.get_ticks_usec() - b, "candidate_ticks": candidate_ticks - ct,
			"forecast_ticks": forecast_ticks - ft, "cache_hits": cache_hits - h})
		return r

var cat
var eco
var scratch := ""
var out := ""
var scenario := ""
var results: Array = []
var record := {}
var timing := {}
var wall := 0
var mono := 1000000

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--scratch="): scratch = a.substr(10)
		if a.begins_with("--out="): out = a.substr(6)
		if a.begins_with("--scenario="): scenario = a.substr(11)
	call_deferred("run")

func ok(label: String, pass_: bool, detail = "") -> void:
	results.append({"name": label, "ok": pass_, "detail": "" if pass_ else str(detail)})
	if not pass_: print("FAIL ", label, " :: ", detail)

func sha(w: Dictionary) -> String: return Codec.payload_text(w).sha256_text()

## Gameplay state only (no seq / anchor), comparable between the model chain and a Session world.
func game(w: Dictionary) -> String:
	return JSON.stringify([w["t"], w["coins_uC"], w["rp_uRP"], w["researched"], w["devices"], w["fields"],
		w["first_aid_used"], w["bankrupt"]]).sha256_text()

func stats(a: Array) -> Dictionary:
	if a.is_empty(): return {"n": 0}
	var s := a.duplicate()
	s.sort()
	return {"n": s.size(), "min": s[0], "p50": s[s.size() / 2], "p90": s[int(s.size() * 0.9)], "max": s.back(),
		"mean": snappedf(a.reduce(func(x, y): return x + y, 0) / float(a.size()), 0.1)}

func save_out() -> void:
	var fails := results.filter(func(r): return not r["ok"]).size()
	record["checks"] = results.size()
	record["failures"] = fails
	record["results"] = results
	record["timing"] = timing
	var f := FileAccess.open(out, FileAccess.WRITE)
	f.store_string(JSON.stringify(record, "  "))
	f.close()

# ---- fixtures: profile build() "regular" branch and equiv large(), same order and values ----
func add(w: Dictionary, used: Dictionary, fid: String, kind: String, level: int, broken: bool, heat: int) -> int:
	var f: Dictionary = cat.fields[fid]
	for y in f["h"]:
		for x in f["w"]:
			var cells := World.placed_cells(cat, kind, x, y, 0)
			var fits := true
			for c in cells:
				if used.has(c) or World.land(cat, w, fid, c.x, c.y)["state"] != "buildable":
					fits = false
					break
			if not fits: continue
			for c in cells: used[c] = true
			var id: int = w["next_device_id"]
			w["next_device_id"] += 1
			var d := World.new_device(cat, id, kind, fid, x, y, 0)
			d["level"] = level
			if broken:
				d["status"] = "normal_expired"
				d["life_ms"] = 0
				d["expired_t"] = 0
				d["heat_mH"] = heat
			w["devices"].append(d)
			return id
	return 0

func open_field(w: Dictionary, fi: int, prio: String) -> String:
	var fid: String = cat.field_order[fi]
	var fr := World.field_rec(w, fid)
	fr["enabled"] = true
	fr["expansions_bought"] = cat.fields[fid]["expansions"].duplicate()
	fr["priority"] = prio
	return fid

func regular() -> Dictionary:
	var w := World.new_world(cat, 1792100000000)
	w["researched"] = cat.node_order.duplicate()
	w["coins_uC"] = "1000000000"
	w["t"] = 360
	for fi in 6:
		var fid := open_field(w, fi, "sale")
		var used := {}
		for kind in ["N1", "N2", "N3", "N4", "U1"]: add(w, used, fid, kind, 2, false, 0)
		for i in 4: add(w, used, fid, "G1", 0, false, 0)
		for i in 4: add(w, used, fid, "C1", 0, false, 0)
		while add(w, used, fid, "U1", 2, false, 0) != 0: pass
	return w

func large(kind: String) -> Dictionary:
	var w := World.new_world(cat, 1792100000000)
	w["researched"] = cat.node_order.duplicate()
	w["coins_uC"] = "0"
	w["t"] = 1080
	var sale_fi := 2 if kind == "bmid" else 5
	for fi in 6:
		var sale := fi == sale_fi
		var fid := open_field(w, fi, "sale" if sale else "research")
		var used := {}
		for k in ["N1", "N2", "N3", "N4", "U1"]: add(w, used, fid, k, 2, false, 0)
		for i in 8: add(w, used, fid, "R1", 2, false, 0)
		if fi == 0 and kind == "c": add(w, used, fid, "G2", 0, false, 0)
		if sale and kind == "d": add(w, used, fid, "G2", 0, false, 0)
		while add(w, used, fid, "G1", 0, true, 0 if sale else 100000) != 0: pass
		while add(w, used, fid, "U1", 2, false, 0) != 0: pass
	return w

func fixture_info(w: Dictionary) -> Dictionary:
	var fields: Array = []
	var expired := 0
	for fr in w["fields"]:
		if not fr["enabled"]: continue
		var n := 0
		for d in w["devices"]:
			if d["field"] != fr["id"]: continue
			n += 1
			if d["status"] == "normal_expired": expired += 1
		fields.append({"id": fr["id"], "priority": fr["priority"], "devices": n})
	return {"world_hash": sha(w), "devices_N": w["devices"].size(), "enabled_fields_F": fields.size(),
		"normal_expired": expired, "t": w["t"], "coins_uC": w["coins_uC"], "fields": fields,
		"validation_errors": World.validate(cat, w), "envelope_bytes": Codec.envelope_bytes(w).size()}

# ---- layers ----
func seed_dir(w: Dictionary, name_: String) -> String:
	var dir := scratch.path_join(name_)
	DirAccess.make_dir_recursive_absolute(dir)
	var st = Store.new(cat, dir)
	st.open()
	ok(name_ + " fixture committed to a fresh verification dir", st.commit(w)["ok"])
	st.close()
	wall = w["wall_consumed_ms"]
	mono = 1000000
	return dir

func pin(s) -> void:
	s.wall_clock = func(): return wall
	s.mono_clock = func(): return mono

func model_layer(w0: Dictionary) -> Dictionary:
	var lanes := ["plain", "ref", "new"]
	var e_ref = Ref.new()
	var e_new = Step.new()
	var dir := scratch.path_join("model-store")
	DirAccess.make_dir_recursive_absolute(dir)
	var store = Store.new(cat, dir)
	store.open()
	var w := w0
	var rows: Array = []
	var games := {}
	var good := true
	for i in K:
		var order: Array = [lanes[i % 3], lanes[(i + 1) % 3], lanes[(i + 2) % 3]]
		var ws := {}
		var rs := {}
		var tm := {}
		for lane in order:
			var b := Time.get_ticks_usec()
			var c: Dictionary = w.duplicate(true)
			var dup_us := Time.get_ticks_usec() - b
			var r: Dictionary
			b = Time.get_ticks_usec()
			match lane:
				"plain": r = Tick.step(cat, eco, c)
				"ref": r = e_ref.step(cat, eco, c)
				"new": r = e_new.step(cat, eco, c)
			tm[lane] = {"caller_dup_us": dup_us, "step_us": Time.get_ticks_usec() - b}
			ws[lane] = c
			rs[lane] = r
		var nw: Dictionary = ws["new"]
		var b := Time.get_ticks_usec()
		var bad := World.validate(cat, nw)
		tm["validate_us"] = Time.get_ticks_usec() - b
		b = Time.get_ticks_usec()
		Codec.payload_text(nw)
		tm["payload_text_us"] = Time.get_ticks_usec() - b
		b = Time.get_ticks_usec()
		var env := Codec.envelope_bytes(nw)
		tm["envelope_bytes_us"] = Time.get_ticks_usec() - b
		b = Time.get_ticks_usec()
		var cr: Dictionary = store.commit(nw)
		tm["commit_us"] = Time.get_ticks_usec() - b
		var nsha := sha(nw)
		var row := {"i": i, "t_before": w["t"], "order": order, "reason": rs["new"]["recovery_reason"],
			"income_uC": rs["new"]["income_uC"], "world_sha": nsha,
			"ok": rs["plain"]["ok"] and rs["ref"]["ok"] and rs["new"]["ok"],
			"ref_world_equal": sha(ws["ref"]) == nsha,
			"ref_report_equal": JSON.stringify(rs["ref"], "", true) == JSON.stringify(rs["new"], "", true),
			"plain_world_equal": sha(ws["plain"]) == nsha, "valid": bad.is_empty(),
			"envelope_bytes": env.size(), "commit_ok": cr["ok"], "commit_seq": cr["seq"], "timing": tm}
		rows.append(row)
		good = good and row["ok"] and row["ref_world_equal"] and row["ref_report_equal"] and row["plain_world_equal"] \
			and row["valid"] and row["commit_ok"]
		games[nw["t"]] = game(nw)
		w = nw
	store.close()
	ok("model: every sample ok, old == new (world + report), plain == new world, valid, committed", good,
		rows.filter(func(r): return not (r["ok"] and r["ref_world_equal"] and r["ref_report_equal"] and r["plain_world_equal"] and r["valid"] and r["commit_ok"])).slice(0, 2))
	ok("model: every sample selling", rows.all(func(r): return r["reason"] == "selling"))
	var summ := {}
	for lane in lanes:
		summ[lane + "_caller_dup_us"] = stats(rows.map(func(r): return r["timing"][lane]["caller_dup_us"]))
		summ[lane + "_step_us"] = stats(rows.map(func(r): return r["timing"][lane]["step_us"]))
		summ[lane + "_dup_plus_step_us"] = stats(rows.map(func(r): return r["timing"][lane]["caller_dup_us"] + r["timing"][lane]["step_us"]))
	for k in ["validate_us", "payload_text_us", "envelope_bytes_us", "commit_us"]:
		summ[k] = stats(rows.map(func(r): return r["timing"][k]))
	timing["model"] = summ
	return {"rows": rows, "games": games}

func row(i: int, s, ts, seq0: int, n0: int, us: int, games: Dictionary) -> Dictionary:
	var calls: Array = ts.calls.slice(n0)
	var step_us := 0
	var ct := 0
	var ft := 0
	var hits := 0
	for c in calls:
		step_us += c["us"]
		ct += c["candidate_ticks"]
		ft += c["forecast_ticks"]
		hits += c["cache_hits"]
	var w: Dictionary = s.world
	var r: Dictionary = s.last_step
	var g := game(w)
	var rw := {"i": i, "t_after": w["t"], "ticks_in_call": calls.size(), "state": s.state,
		"saved": s.last_saved_seq != seq0, "seq": s.last_saved_seq, "reason": r.get("recovery_reason", ""),
		"first_aid": r.get("first_aid", 0), "aid_device": r.get("aid_device", 0), "candidate_ticks": ct,
		"forecast_ticks": ft, "cache_hits": hits, "game_sha": g,
		"timing": {"call_us": us, "operating_step_us": step_us, "outside_operating_step_us": us - step_us}}
	if games.has(w["t"]): rw["matches_model_chain"] = games[w["t"]] == g
	return rw

func session_layer(w0: Dictionary, n: int, games: Dictionary) -> Array:
	var dir := seed_dir(w0, "session")
	var s = Session.new()
	pin(s)
	s.start(PackedStringArray(["--verification-dir=" + dir]))
	while s.state == "recovering": s.frame()
	ok("session: ready after open", s.state == "ready", [s.state, s.message])
	var ts := TimedStep.new()
	s.operating = ts
	var rows: Array = []
	for i in n:
		wall += 1000
		mono += 1000000
		var seq0: int = s.last_saved_seq
		var n0: int = ts.calls.size()
		var b := Time.get_ticks_usec()
		s.frame()
		rows.append(row(i, s, ts, seq0, n0, Time.get_ticks_usec() - b, games))
		print("SESSION ", rows.back())
	s.shutdown()
	return rows

func ui_layer(w0: Dictionary, n: int, games: Dictionary) -> Array:
	var dir := seed_dir(w0, "ui")
	var sv := SubViewport.new()
	sv.size = Vector2i(1280, 720)
	root.add_child(sv)
	var m = FormalMain.new()
	m.autostart = false
	sv.add_child(m)
	m.input.clock = func(): return 1000000
	m.session_hook = pin
	m.boot(PackedStringArray(["--verification-dir=" + dir, "--ui-scale=100"]))
	for i in 3: await process_frame
	var s = m.session
	ok("ui: session ready after mount", s.state == "ready", [s.state, s.message])
	# The engine must not also call _process: each sample is exactly one direct call.
	m.set_process(false)
	var ts := TimedStep.new()
	s.operating = ts
	var draws := [0]
	m.view.draw.connect(func(): draws[0] += 1)
	var idle: Array = []
	for i in 10:
		var b := Time.get_ticks_usec()
		await process_frame
		idle.append(Time.get_ticks_usec() - b)
	var theme: Array = []
	for i in 5:
		var b := Time.get_ticks_usec()
		m._apply_theme()
		theme.append(Time.get_ticks_usec() - b)
	await process_frame
	var rows: Array = []
	for i in n:
		wall += 1000
		mono += 1000000
		var seq0: int = s.last_saved_seq
		var n0: int = ts.calls.size()
		draws[0] = 0
		var b := Time.get_ticks_usec()
		m._process(1.0 / 60.0)
		var us := Time.get_ticks_usec() - b
		var d_call: int = draws[0]
		b = Time.get_ticks_usec()
		await process_frame
		var after := Time.get_ticks_usec() - b
		var rw := row(i, s, ts, seq0, n0, us, games)
		rw["view_draws_in_call"] = d_call
		rw["view_draws_after_call"] = draws[0] - d_call
		rw["timing"]["engine_frame_after_call_us"] = after
		rows.append(rw)
		print("UI ", rw)
	timing["ui_idle_engine_frame_us"] = idle
	timing["ui_apply_theme_us"] = theme
	record["ui_view"] = {"field": m.fid, "view_devices": s.world["devices"].filter(func(d): return d["field"] == m.fid).size(),
		"window": [1280, 720], "ui_scale": 100, "display_server": DisplayServer.get_name(),
		"video_adapter": RenderingServer.get_video_adapter_name()}
	root.remove_child(sv)  # FormalMain._exit_tree releases the writer lock
	sv.free()
	await process_frame
	return rows

func layer_summary(rows: Array) -> Dictionary:
	var res := {}
	for part in [["all", func(r): return true], ["save_point", func(r): return r["saved"]], ["no_save", func(r): return not r["saved"]]]:
		var sel: Array = rows.filter(part[1])
		var d := {}
		for k in ["call_us", "operating_step_us", "outside_operating_step_us", "engine_frame_after_call_us"]:
			if not sel.is_empty() and sel[0]["timing"].has(k):
				d[k] = stats(sel.map(func(r): return r["timing"][k]))
		res[part[0]] = d
	return res

func check_online(tag: String, rows: Array, t0: int, ckpt0: int) -> void:
	var bad: Array = []
	for i in rows.size():
		var r: Dictionary = rows[i]
		var want_save: bool = (r["t_after"] - ckpt0) % Session.SAVE_EVERY == 0
		if r["t_after"] != t0 + i + 1 or r["ticks_in_call"] != 1 or r["state"] != "ready" or r["saved"] != want_save \
				or not r.get("matches_model_chain", false) or r["reason"] != "selling":
			bad.append(r)
	ok(tag + ": one tick per call, ready, saved exactly every 15th tick, same gameplay world as the model chain",
		bad.is_empty(), bad.slice(0, 2))

## Separately timed save-path costs on the world the block frames produced (attribution, not in a frame).
func components(w: Dictionary) -> void:
	var dir := scratch.path_join("components")
	DirAccess.make_dir_recursive_absolute(dir)
	var store = Store.new(cat, dir)
	store.open()
	var tm := {"caller_dup_us": [], "validate_us": [], "envelope_bytes_us": [], "commit_us": []}
	var good := true
	for i in 3:
		var b := Time.get_ticks_usec()
		var c: Dictionary = w.duplicate(true)
		tm["caller_dup_us"].append(Time.get_ticks_usec() - b)
		b = Time.get_ticks_usec()
		good = World.validate(cat, c).is_empty() and good
		tm["validate_us"].append(Time.get_ticks_usec() - b)
		b = Time.get_ticks_usec()
		Codec.envelope_bytes(c)
		tm["envelope_bytes_us"].append(Time.get_ticks_usec() - b)
		b = Time.get_ticks_usec()
		good = store.commit(c)["ok"] and good
		tm["commit_us"].append(Time.get_ticks_usec() - b)
	store.close()
	ok("components: valid and committed", good)
	timing["components_on_block_result"] = tm

func check_block(tag: String, rows: Array) -> void:
	var want: Array = TRACE[scenario]
	var got: Array = rows.map(func(r): return [r["t_after"], r["reason"], r["first_aid"], r["aid_device"], r["candidate_ticks"]])
	ok(tag + ": per-frame t / reason / first_aid / aid_device / candidate_ticks == blayer equiv ref trace", got == want, [got, want])
	ok(tag + ": one tick per call", rows.all(func(r): return r["ticks_in_call"] == 1), rows.map(func(r): return r["ticks_in_call"]))
	ok(tag + ": forecast ticks of the cached product lane", rows.reduce(func(a, r): return a + r["forecast_ticks"], 0) == FORECAST[scenario],
		rows.map(func(r): return r["forecast_ticks"]))
	if scenario == "block-d":
		ok(tag + ": second frame hits the entry cache", rows[1]["cache_hits"] == 1 and rows[0]["cache_hits"] == 0, rows.map(func(r): return r["cache_hits"]))
	if scenario == "block-c":
		ok(tag + ": first-aid frame is a save point", rows[0]["saved"] and rows[0]["state"] == "ready", [rows[0]["saved"], rows[0]["state"]])

func run() -> void:
	cat = Catalog.load_dir()["catalog"]
	eco = Econ.load_dir()["eco"]
	DirAccess.make_dir_recursive_absolute(scratch)
	record = {"runner": "rv1_dense.gd", "scenario": scenario, "engine": Engine.get_version_info(),
		"processor_count": OS.get_processor_count()}
	if not HASH.has(scenario):
		ok("known scenario", false, scenario)
		save_out()
		quit(1)
		return
	var w0 := regular() if scenario == "dense" else large("c" if scenario == "block-c" else "d")
	var fi := fixture_info(w0)
	record["fixture"] = fi
	ok("fixture valid (World.validate)", fi["validation_errors"].is_empty(), fi["validation_errors"])
	ok("fixture hash == profile world_hash", fi["world_hash"] == HASH[scenario], fi["world_hash"])
	save_out()
	if scenario == "dense":
		var m: Dictionary = model_layer(w0)
		record["model_rows"] = m["rows"]
		save_out()
		var srows := session_layer(w0, K, m["games"])
		record["session_rows"] = srows
		timing["session"] = layer_summary(srows)
		check_online("session", srows, w0["t"], w0["t"])
		save_out()
		var urows: Array = await ui_layer(w0, K, m["games"])
		record["ui_rows"] = urows
		timing["ui"] = layer_summary(urows)
		check_online("ui", urows, w0["t"], w0["t"])
	else:
		var n: int = TRACE[scenario].size()
		var srows := session_layer(w0, n, {})
		record["session_rows"] = srows
		check_block("session", srows)
		save_out()
		var urows: Array = await ui_layer(w0, n, {})
		record["ui_rows"] = urows
		check_block("ui", urows)
		ok("session and ui layers reach the same gameplay world each frame",
			srows.map(func(r): return r["game_sha"]) == urows.map(func(r): return r["game_sha"]))
		var s = Session.new()
		pin(s)
		wall = w0["wall_consumed_ms"] + n * 1000
		s.start(PackedStringArray(["--verification-dir=" + scratch.path_join("session")]))
		ok("block result reopened from the session dir", s.state == "ready" and s.world["t"] == w0["t"] + n, [s.state, s.world.get("t")])
		components(s.world)
		s.shutdown()
	save_out()
	var fails: int = record["failures"]
	print("RV1 scenario=%s checks=%d failures=%d" % [scenario, results.size(), fails])
	quit(0 if fails == 0 else 1)
