extends SceneTree
const P3=preload("res://src/p3_session.gd")
const P4=preload("res://src/p4_session.gd")
func _init()->void:call_deferred("run")
func mark(path:String)->void:
	var f:=FileAccess.open(path,FileAccess.WRITE);f.store_string("ready");f.close()
func run()->void:
	var path:="";var control:="";var version:=""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--volume-dir="):path=arg.trim_prefix("--volume-dir=")
		if arg.begins_with("--control="):control=arg.trim_prefix("--control=")
		if arg.begins_with("--version="):version=arg.trim_prefix("--version=")
	assert(path.begins_with("/Volumes/EF-Closeout/"))
	var s=P3.new(path) if version=="p3" else P4.new(path)
	var old:Dictionary=s.store.decode_file(path.path_join("save.json"))
	var anchor:int=old.payload.utc_anchor
	assert(s.open(anchor,0));mark(control+".ready")
	while not FileAccess.file_exists(control+".fault"):await create_timer(.1).timeout
	var cash:int=s.state.game.core.coins;var revision:int=s.store.revision
	var was_paused:bool=s.state.game.core.fields[0].paused
	assert(not s.send({"action":"field_pause","field":0},1000))
	assert(s.halted and s.store.anchor==anchor and s.store.revision==revision)
	print("ONLINE_FAILURE anchor=",anchor," revision=",revision," message=",s.message)
	mark(control+".failed")
	while not FileAccess.file_exists(control+".retry"):await create_timer(.1).timeout
	assert(s.retry(anchor+1000,1000))
	while not s.settlement.is_empty():s.pump_settlement();await process_frame
	assert(not s.halted and s.state.game.core.fields[0].paused!=was_paused)
	print("ONLINE_RETRY_PASS anchor=",s.store.anchor," revision=",s.store.revision)
	quit()
