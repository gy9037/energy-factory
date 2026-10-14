extends SceneTree
## FT-03 one-off test-save generator (Q-02(a) proposal). Writes one generation-1 save into a
## verification directory only; it refuses the default user dir, the legacy demo dir and any dir
## that already holds a save. Not part of the game or the export.
## Run: HOME=/tmp/godot-home Godot --headless --path <worktree> --script tests/formal/ft03_make_save.gd \
##        ++ --verification-dir=<abs empty dir> --preset=layout|expansion
## Presets (t stays 0; FT-03 has no tick, Q-03):
##   layout     F01 bootstrap from reference-cases.json (G1 C1 N1 N2 N3 N4 U1 R1), T1-00 only
##   expansion  no devices, 2000 C, T1-01 and T2-00 researched (with prerequisites) so that
##              F01-E1 and then F01-E2 can be bought from the UI

const Catalog = preload("res://src/formal/content/catalog.gd")
const SaveRoot = preload("res://src/formal/save/save_root.gd")
const WorldStore = preload("res://src/formal/save/world_store.gd")
const World = preload("res://src/formal/model/world.gd")
const Commands = preload("res://src/formal/model/commands.gd")

const PRESETS := ["layout", "expansion"]


func _initialize() -> void:
	var preset := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--preset="):
			preset = a.substr(9)
	var lr: Dictionary = Catalog.load_dir()
	if not lr["ok"]:
		print("FT03_MAKE_SAVE error=content ", lr["error"])
		quit(1)
		return
	var r := write(lr["catalog"], OS.get_cmdline_user_args(), preset)
	print("FT03_MAKE_SAVE ok=%s preset=%s root=%s seq=%s error=%s" % [str(r["ok"]), preset, r.get("root", ""), str(r.get("seq", 0)), r.get("error", "")])
	quit(0 if r["ok"] else 1)


## Researched set: the targets plus every prerequisite, in catalog order.
static func closure(cat, targets: Array) -> Array:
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


## The world for a preset, or {} for an unknown preset / failed build.
static func build_world(cat, preset: String, wall_ms: int) -> Dictionary:
	var w := World.new_world(cat, wall_ms)
	match preset:
		"layout":
			var rc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(Catalog.DEFAULT_DIR.path_join("reference-cases.json")))
			for b in rc["bootstrap_F01"]:
				var r := Commands.build(cat, w, "F01", b["kind"], int(b["anchor"][0]), int(b["anchor"][1]), int(b["rotation"]))
				if not r["ok"]:
					return {}
				w = r["world"]
		"expansion":
			w["researched"] = closure(cat, ["T1-01", "T2-00"])
		_:
			return {}
	if not World.validate(cat, w).is_empty():
		return {}
	return w


## args must carry --verification-dir=<abs>; the same resolver as the game enforces the dir rules.
static func write(cat, args: PackedStringArray, preset: String) -> Dictionary:
	if not preset in PRESETS:
		return {"ok": false, "error": "unknown preset (layout|expansion): " + preset}
	var rr := SaveRoot.resolve(args)
	if not rr["ok"]:
		return {"ok": false, "error": rr["error"]}
	if rr["mode"] != "verification":
		return {"ok": false, "error": "--verification-dir is required"}
	var root: String = rr["root"]
	for n in DirAccess.get_files_at(root):
		if n.begins_with("world-"):
			return {"ok": false, "root": root, "error": "dir already holds a save: " + n}
	var w := build_world(cat, preset, WorldStore._now_ms())
	if w.is_empty():
		return {"ok": false, "root": root, "error": "preset world invalid"}
	var store = WorldStore.new(cat, root)
	var o: Dictionary = store.open()
	if o["status"] != "new" or o["readonly"]:
		store.close()
		return {"ok": false, "root": root, "error": "store not new/writable: " + str(o["status"])}
	var c: Dictionary = store.commit(w)
	store.close()
	if not c["ok"]:
		return {"ok": false, "root": root, "error": c["error"]}
	return {"ok": true, "root": root, "seq": c["seq"], "error": ""}
