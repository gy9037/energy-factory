extends SceneTree
## FT-03 S9 T2 probe. External SceneTree driver, NOT part of the pck. Run as
##   <Godot 4.7.2 editor engine> --log-file <vdir>/godot.log --main-pack <exported pck> -s <this file> --headless
##     ++ --verification-dir=<vdir> [--ui-scale=N]
## (argv built by the FT-02 pre-launch guard). Instantiates res://formal_main.tscn from the exported pck, lets
## it boot with the real cmdline user args, waits a few frames, prints one FT03_T2_PROBE JSON line with the
## session state, then quits (exit 0 iff state == ready). Injects no input events.

var frames := 0
var m


func _initialize() -> void:
	m = load("res://formal_main.tscn").instantiate()
	root.add_child(m)


func _process(_d: float) -> bool:
	frames += 1
	if frames < 5:
		return false
	var s = m.session
	var r := {
		"state": s.state, "message": s.message, "root_mode": s.root_mode, "root": s.root,
		"last_saved_seq": s.last_saved_seq, "world_seq": s.world.get("seq", -1),
		"researched": s.world.get("researched", []), "ui_scale": m.ui_scale, "top_save": m.top_save.text,
		"notice": m.notice, "lock_conflict": s.lock_conflict, "frames": frames,
	}
	print("FT03_T2_PROBE " + JSON.stringify(r))
	quit(0 if s.state == "ready" else 3)
	return false
