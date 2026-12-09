extends SceneTree
## UI-IMPL-R3 R2: save-migration probe on the exported pack (--main-pack <pck>). Opens a COPY of an
## existing save directory with the real main scene and clocks, waits until the session settles (ready /
## blocked / readonly / bankrupt / error), then records the state, the world summary, the files before
## and after (sha256), and a screenshot. Writes only into the given copy and --out.
## Args: ++ --verification-dir=<abs copy> --out=<abs json> [--shot=<abs png>]
const World = preload("res://src/formal/model/world.gd")
var dir := ""
var out := ""
var shot := ""


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--verification-dir="): dir = a.substr(19)
		elif a.begins_with("--out="): out = a.substr(6)
		elif a.begins_with("--shot="): shot = a.substr(7)
	var before := _files()
	var main = load("res://formal_main.tscn").instantiate()
	root.add_child(main)
	var n := 0
	while n < 20000:
		await process_frame
		n += 1
		var s = main.session
		if s != null and s.state in ["ready", "blocked", "readonly", "bankrupt", "error"] and s.tick_job().is_empty() and s.queued() == 0 and n > 30:
			break
	for i in 6:
		await process_frame
	var s2 = main.session
	var rec := {"dir": dir, "frames": n, "state": s2.state, "message": s2.message, "files_before": before}
	if not s2.world.is_empty():
		var w: Dictionary = s2.world
		rec["world"] = {"content": w["content"], "t": w["t"], "devices": w["devices"].map(func(d): return d["kind"]),
			"coins_uC": w["coins_uC"], "rp_uRP": w["rp_uRP"], "researched": w["researched"],
			"F01_expansions": World.field_rec(w, "F01")["expansions_bought"], "round": w["round_index"]}
	rec["blocked_visible"] = main.blocked_box.visible if main.get("blocked_box") != null else null
	rec["top_save"] = main.top_save.text
	if shot != "":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(shot)
	main.queue_free()
	await process_frame
	await process_frame
	rec["files_after"] = _files()
	var f := FileAccess.open(out, FileAccess.WRITE)
	f.store_string(JSON.stringify(rec, "  "))
	f.close()
	print("R3_OPEN ", rec["state"], " ", JSON.stringify(rec.get("world", {})))
	quit(0)


func _files() -> Dictionary:
	var m := {}
	var d := DirAccess.open(dir)
	if d == null: return m
	for name_ in d.get_files():
		if name_.begins_with("world-"):
			var ctx := HashingContext.new()
			ctx.start(HashingContext.HASH_SHA256)
			ctx.update(FileAccess.get_file_as_bytes(dir.path_join(name_)))
			m[name_] = ctx.finish().hex_encode()
	return m
