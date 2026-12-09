extends SceneTree
## UI-IMPL-R3 R8: terrain-v2 cost on the exported pack (run with --main-pack <pck>, a real window).
## Seeds the demo layout with every field enabled (all field techs, coins), mounts the real main scene on
## real clocks, then for F01..F06 (and back to F01): times _switch_field (synchronous layer decode), the
## next 120 frames (mean / p95 / max frame time) and records the texture memory in use. Measurement only,
## no assertion: the numbers are reported as measured. Writes only into the given dir and --out.
## Args: ++ --verification-dir=<abs empty dir> --out=<abs json> [--theme=day|night]
const Catalog = preload("res://src/formal/content/catalog.gd")
const World = preload("res://src/formal/model/world.gd")
const Commands = preload("res://src/formal/model/commands.gd")
const WorldStore = preload("res://src/formal/save/world_store.gd")
const DEMO := [["G1", 2, 2, 0], ["C1", 3, 2, 0], ["N1", 4, 2, 0], ["N2", 6, 2, 0], ["N3", 7, 2, 0],
	["N4", 4, 5, 0], ["U1", 6, 5, 0], ["R1", 7, 5, 0]]


func _initialize() -> void:
	var dir := ""
	var out := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--verification-dir="): dir = a.substr(19)
		elif a.begins_with("--out="): out = a.substr(6)
	var cat = Catalog.load_dir()["catalog"]
	var now := int(Time.get_unix_time_from_system() * 1000.0)
	var w := World.new_world(cat, now)
	for b in DEMO:
		w = Commands.build(cat, w, "F01", b[0], b[1], b[2], b[3])["world"]
	var need: Array = []
	for f in cat.field_order:
		need.append(cat.fields[f]["unlock"])
	w["researched"] = _closure(cat, need)
	w["coins_uC"] = "1000000000000000"
	for f in cat.field_order:
		if f != "F01":
			w = Commands.enable_field(cat, w, f)["world"]
	DirAccess.make_dir_recursive_absolute(dir)
	var st := WorldStore.new(cat, dir)
	st.open()
	var c := st.commit(w)
	st.close()
	var rec := {"seed_ok": c["ok"], "cpu": OS.get_processor_name(), "renderer": RenderingServer.get_video_adapter_name(),
		"window": [root.size.x, root.size.y], "clock": "real wall / monotonic, no overrides"}
	var main = load("res://formal_main.tscn").instantiate()
	var t_mount := Time.get_ticks_usec()
	root.add_child(main)
	var n := 0
	while n < 20000:
		await process_frame
		n += 1
		var s = main.session
		if s != null and s.state == "ready" and s.tick_job().is_empty() and s.queued() == 0 and n > 10:
			break
	rec["mount_to_ready_ms"] = (Time.get_ticks_usec() - t_mount) / 1000.0
	rec["theme"] = main.view.art_theme
	var rows: Array = []
	rows.append(await _measure(main, "F01", -1.0))
	for f in ["F02", "F03", "F04", "F05", "F06", "F01", "F06"]:
		var t0 := Time.get_ticks_usec()
		main._switch_field(f)
		var sw := (Time.get_ticks_usec() - t0) / 1000.0
		rows.append(await _measure(main, f, sw))
	rec["fields"] = rows
	var fo := FileAccess.open(out, FileAccess.WRITE)
	fo.store_string(JSON.stringify(rec, "  "))
	fo.close()
	print("R8_TERRAIN_PERF ", JSON.stringify(rows.map(func(r): return [r["field"], r["switch_ms"], r["frame_ms_p95"], r["texture_mem_mb"]])))
	main.queue_free()
	await process_frame
	quit(0)


func _measure(main, f: String, sw: float) -> Dictionary:
	var ft: Array = []
	var last := Time.get_ticks_usec()
	for i in 120:
		await process_frame
		var now_us := Time.get_ticks_usec()
		ft.append((now_us - last) / 1000.0)
		last = now_us
	var sorted_ft := ft.duplicate()
	sorted_ft.sort()
	var sum := 0.0
	for x in ft:
		sum += x
	return {"field": main.view.fid, "requested": f, "switch_ms": snappedf(sw, 0.1), "first_frame_ms": snappedf(ft[0], 0.1),
		"frame_ms_mean": snappedf(sum / ft.size(), 0.01), "frame_ms_p95": snappedf(sorted_ft[int(ft.size() * 0.95)], 0.01),
		"frame_ms_max": snappedf(sorted_ft[-1], 0.01),
		"texture_mem_mb": snappedf(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0, 0.1),
		"cached_sets": main.view._terr_cache.map(func(e): return e["key"])}


## Prerequisite closure of the given tech nodes (same rule as tests/formal/ft03_make_save.gd, inlined: the
## exported pack does not carry tests/).
static func _closure(cat, targets: Array) -> Array:
	var need := {}
	var todo: Array = targets.duplicate()
	todo.append("T1-00")
	while not todo.is_empty():
		var t: String = todo.pop_back()
		if need.has(t):
			continue
		need[t] = true
		todo.append_array(cat.nodes[t]["prereqs"])
	var out: Array = []
	for n in cat.node_order:
		if need.has(n):
			out.append(n)
	return out

