extends SceneTree
const S=preload("res://src/p4_session.gd")
func _init()->void:
	var path:=""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--volume-dir="):path=arg.trim_prefix("--volume-dir=")
	assert(path.begins_with("/Volumes/EF-P4-Test"))
	var s=S.new(path)
	var ok:bool=s.open(1000000,0)
	print("REAL_VOLUME_PROBE ok=",ok," halted=",s.halted," revision=",s.store.revision," message=",s.message)
	assert(not ok and s.halted and s.store.revision==0)
	quit()
