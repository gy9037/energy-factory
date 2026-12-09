extends SceneTree
## UI-IMPL-R3 R3: catch-up equivalence probe. Seeds the demo layout (optionally a broken G1 so repairs /
## aid / forecast paths run) with its wall anchor H hours back, starts a real Session on pinned clocks,
## runs frames until ONLINE and writes: the committed world payload, every save file (sha256), the
## recovery summary and the cash event list of the observations (random epoch / cursor ids removed).
## Run the same args on two source trees and compare the JSON files byte for byte.
## Args: ++ --dir=<abs empty> --out=<abs json> --hours=H [--broken] [--budget=us]
const Catalog = preload("res://src/formal/content/catalog.gd")
const World = preload("res://src/formal/model/world.gd")
const Commands = preload("res://src/formal/model/commands.gd")
const WorldStore = preload("res://src/formal/save/world_store.gd")
const Codec = preload("res://src/formal/save/codec.gd")
const S = preload("res://src/formal/session/session.gd")
const DEMO := [["G1", 2, 2, 0], ["C1", 3, 2, 0], ["N1", 4, 2, 0], ["N2", 6, 2, 0], ["N3", 7, 2, 0],
	["N4", 4, 5, 0], ["U1", 6, 5, 0], ["R1", 7, 5, 0]]
const ANCHOR := 1800000000000


func _initialize() -> void:
	var dir := ""
	var out := ""
	var hours := 2
	var broken := false
	var budget := -1
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--dir="): dir = a.substr(6)
		elif a.begins_with("--out="): out = a.substr(6)
		elif a.begins_with("--hours="): hours = int(a.substr(8))
		elif a == "--broken": broken = true
		elif a.begins_with("--budget="): budget = int(a.substr(9))
	var cat = Catalog.load_dir()["catalog"]
	var w := World.new_world(cat, ANCHOR - hours * 3600 * 1000)
	for b in DEMO:
		w = Commands.build(cat, w, "F01", b[0], b[1], b[2], b[3])["world"]
	if broken:
		w = Commands.build(cat, w, "F01", "G1", 2, 4, 0)["world"]
		for d in w["devices"]:
			if d["kind"] == "G1" and d["y"] == 4:
				d["life_ms"] = 1000
				d["heat_mH"] = 99000
	DirAccess.make_dir_recursive_absolute(dir)
	var st := WorldStore.new(cat, dir)
	st.open()
	st.commit(w)
	st.close()
	var s = S.new()
	var mono := 1000000
	s.wall_clock = func(): return ANCHOR
	s.mono_clock = func(): return mono
	if budget >= 0:
		s.budget_us = budget
	s.start(PackedStringArray(["--verification-dir=" + dir]))
	var frames := 0
	var t0 := Time.get_ticks_usec()
	while frames < 2000000:
		s.frame()
		frames += 1
		if s.state != "recovering" and s.tick_job().is_empty() and s.queued() == 0:
			break
	var elapsed := (Time.get_ticks_usec() - t0) / 1000.0
	var v: Dictionary = s.observation_view("F01")
	var ev: Dictionary = s.cash_events(null, 64)
	var files := {}
	var d := DirAccess.open(dir)
	for n in d.get_files():
		var h := HashingContext.new()
		h.start(HashingContext.HASH_SHA256)
		h.update(FileAccess.get_file_as_bytes(dir.path_join(n)))
		files[n] = h.finish().hex_encode()
	var rec := {"state": s.state, "world": Codec.payload_text(s.world), "files": files,
		"recovery": _scrub(v.get("recovery_summary")), "events": _scrub(ev.get("events", [])),
		"latest_step": _scrub(v.get("latest_step")), "window60": _scrub(v.get("window60"))}
	var f := FileAccess.open(out, FileAccess.WRITE)
	f.store_string(JSON.stringify(rec, "  ", true))
	f.close()
	print("R3_EQ state=%s frames=%d elapsed_ms=%.1f t=%s" % [s.state, frames, elapsed, str(s.world.get("t"))])
	s.shutdown()
	quit(0)


## Removes the random per-session ids (epoch, cursor, episode id) so two runs compare.
func _scrub(x):
	if typeof(x) == TYPE_DICTIONARY:
		var o := {}
		for k in x:
			if k in ["epoch", "cursor", "episode_id"]:
				continue
			o[k] = _scrub(x[k])
		return o
	if typeof(x) == TYPE_ARRAY:
		return x.map(func(e): return _scrub(e))
	return x
