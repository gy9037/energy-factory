extends SceneTree
## FIRST-RUN-HOTFIX demo save generator: writes a valid content-1.0.1 world-1.json holding the
## reference effect-image layout (G1 1×1 + C1 + N1–N4 + U1 + R1, a complete power chain) into
## --out-dir=<abs>. Reads only the catalog / economy / model code; commits through the real
## WorldStore so the file is a normal first generation (no test hooks). It never touches any
## player save: the caller decides where the directory is (release demo-save/ or a test scratch).
## Run: Godot --headless --path <worktree> --script tests/formal/firstrun_demo_save.gd ++ --out-dir=<abs>

const Catalog = preload("res://src/formal/content/catalog.gd")
const World = preload("res://src/formal/model/world.gd")
const Commands = preload("res://src/formal/model/commands.gd")
const WorldStore = preload("res://src/formal/save/world_store.gd")

## The reference layout of the effect image / release README (same placements as m1_package_probe).
const DEMO_LAYOUT := [["G1", 2, 2, 0], ["C1", 3, 2, 0], ["N1", 4, 2, 0], ["N2", 6, 2, 0], ["N3", 7, 2, 0],
	["N4", 4, 5, 0], ["U1", 6, 5, 0], ["R1", 7, 5, 0]]


func _initialize() -> void:
	var out_dir := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out-dir="):
			out_dir = a.substr(10)
	if out_dir == "" or not out_dir.is_absolute_path():
		push_error("--out-dir=<abs> required")
		quit(1)
		return
	var cat = Catalog.load_dir()["catalog"]
	var w := World.new_world(cat, int(Time.get_unix_time_from_system() * 1000.0))
	for b in DEMO_LAYOUT:
		var r := Commands.build(cat, w, "F01", b[0], b[1], b[2], b[3])
		if not r["ok"]:
			push_error("build failed " + str(b) + " " + str(r.get("reasons")))
			quit(1)
			return
		w = r["world"]
	if not World.validate(cat, w).is_empty():
		push_error("demo world invalid")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(out_dir)
	var st := WorldStore.new(cat, out_dir)
	var o := st.open()
	if o["status"] != "new":
		push_error("out dir not empty/new: " + o["status"])
		quit(1)
		return
	var c := st.commit(w)
	if not c["ok"]:
		push_error("commit failed: " + c["error"])
		quit(1)
		return
	st.close()
	var bytes := FileAccess.get_file_as_bytes(out_dir.path_join("world-1.json"))
	var h := HashingContext.new()
	h.start(HashingContext.HASH_SHA256)
	h.update(bytes)
	var digest := h.finish().hex_encode()
	print("DEMO_SAVE world-1.json bytes=%d sha256=%s content=%s devices=%d" % [bytes.size(), digest, w["content"], w["devices"].size()])
	quit(0)
