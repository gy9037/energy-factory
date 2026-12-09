extends SceneTree
## UI-IMPL-R3 R2: release-quality performance probe on the exported pack (run with --main-pack <pck>).
## One case per process, real wall / monotonic clocks, no acceleration, no clock overrides:
##   new    new save (empty dir) -> main ready
##   demo   the demo layout (8 devices) just saved -> main ready
##   offN   the demo layout whose wall anchor is N hours in the past -> the real offline catch-up
##          (capped by the save's research, 8 h by default) until the session is back ONLINE
## Measured: engine start -> probe start (OS ticks), mount -> first frame, mount -> ready (the catch-up
## included), the longest frame while catching up, simulated seconds. The target compared is the project's
## existing candidate "offline catch-up <= 3 s on the reference machine" (docs/P3-contract.md §19); the
## result is recorded as measured, never adjusted.
## Args: ++ --case=new|demo|off1|off8|off24 --verification-dir=<abs empty dir> --out=<abs json>
const Catalog = preload("res://src/formal/content/catalog.gd")
const World = preload("res://src/formal/model/world.gd")
const Commands = preload("res://src/formal/model/commands.gd")
const WorldStore = preload("res://src/formal/save/world_store.gd")
const Feedback = preload("res://src/formal/ui/operating_feedback.gd")
const DEMO := [["G1", 2, 2, 0], ["C1", 3, 2, 0], ["N1", 4, 2, 0], ["N2", 6, 2, 0], ["N3", 7, 2, 0],
	["N4", 4, 5, 0], ["U1", 6, 5, 0], ["R1", 7, 5, 0]]
var case_ := ""
var dir := ""
var out := ""


func _initialize() -> void:
	var t_probe := Time.get_ticks_msec()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--case="): case_ = a.substr(7)
		elif a.begins_with("--verification-dir="): dir = a.substr(19)
		elif a.begins_with("--out="): out = a.substr(6)
	var rec := {"case": case_, "engine_to_probe_ms": t_probe, "clock": "real wall / monotonic, no overrides",
		"os": OS.get_name(), "cpu": OS.get_processor_name(), "cores": OS.get_processor_count(),
		"renderer": RenderingServer.get_video_adapter_name()}
	if not case_ in ["new", "demo", "off1", "off8", "off24"] or not dir.is_absolute_path() or not out.is_absolute_path():
		_write(rec.merged({"error": "bad args"}))
		quit(2)
		return
	var cat = Catalog.load_dir()["catalog"]
	if case_ != "new":
		var hours: int = {"demo": 0, "off1": 1, "off8": 8, "off24": 24}[case_]
		var now := int(Time.get_unix_time_from_system() * 1000.0)
		var w := World.new_world(cat, now - hours * 3600 * 1000)
		for b in DEMO:
			w = Commands.build(cat, w, "F01", b[0], b[1], b[2], b[3])["world"]
		DirAccess.make_dir_recursive_absolute(dir)
		var st := WorldStore.new(cat, dir)
		st.open()
		var c := st.commit(w)
		st.close()
		rec["seed"] = {"ok": c["ok"], "offline_hours": hours, "devices": w["devices"].size()}
	var main = load("res://formal_main.tscn").instantiate()
	var t_mount := Time.get_ticks_usec()
	root.add_child(main)
	await process_frame
	rec["mount_to_first_frame_ms"] = (Time.get_ticks_usec() - t_mount) / 1000.0
	var longest := 0.0
	var frames := 0
	var last := Time.get_ticks_usec()
	var saw_recovering := false
	var reached_idle := false
	while frames < 20000:
		await process_frame
		var now_us := Time.get_ticks_usec()
		longest = maxf(longest, (now_us - last) / 1000.0)
		last = now_us
		frames += 1
		var s = main.session
		if s == null:
			continue
		if s.state == "recovering":
			saw_recovering = true
		if s.state in ["ready", "bankrupt"] and s.tick_job().is_empty() and s.queued() == 0:
			reached_idle = true
			break
	var t_ready := Time.get_ticks_usec()
	var s2 = main.session
	rec["reached_idle"] = reached_idle
	rec["mount_to_ready_ms"] = (t_ready - t_mount) / 1000.0 if reached_idle else null
	rec["frames"] = frames
	rec["longest_frame_ms"] = longest
	rec["saw_recovering"] = saw_recovering
	rec["state"] = s2.state if s2 != null else null
	rec["world_t"] = s2.world.get("t") if s2 != null and not s2.world.is_empty() else null
	var recs: Array = main.recovery_records
	var simulated: int = Feedback.totals(recs)["ticks"]
	rec["recovery_simulated_ticks"] = simulated
	rec["recovery_records"] = recs.size()
	rec["results_card_open"] = main.recovery_results.visible
	await process_frame
	main.queue_free()
	await process_frame
	_write(rec)
	print("R3_PERF ", JSON.stringify(rec))
	var valid := reached_idle
	if case_ == "off8":
		valid = valid and rec["seed"]["ok"] and rec["state"] == "ready" and simulated >= 8 * 3600
	quit(0 if valid else 1)


func _write(rec: Dictionary) -> void:
	var f := FileAccess.open(out, FileAccess.WRITE)
	f.store_string(JSON.stringify(rec, "  "))
	f.close()
