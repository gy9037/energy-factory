extends SceneTree
const P3=preload("res://src/p3_session.gd")
const P4=preload("res://src/p4_session.gd")
var control:String
var session
func _init()->void:call_deferred("run")
func run()->void:
	var path:="";var version:=""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--volume-dir="):path=arg.trim_prefix("--volume-dir=")
		if arg.begins_with("--control="):control=arg.trim_prefix("--control=")
		if arg.begins_with("--version="):version=arg.trim_prefix("--version=")
	assert(path.begins_with("/Volumes/EF-Closeout/"))
	session=P3.new(path) if version=="p3" else P4.new(path)
	var decoded:Dictionary=session.store.decode_file(path.path_join("save.json"));assert(decoded.status=="valid")
	var original:int=decoded.payload.utc_anchor
	assert(not session.open(original+1000,0))
	assert(session.halted and session.store.anchor==original)
	print("EXISTING_FAILURE original_anchor=",original," revision=",session.store.revision," message=",session.message)
	var marker:=FileAccess.open(control+".failed",FileAccess.WRITE);marker.store_string("failed");marker.close()
	while not FileAccess.file_exists(control+".retry"):await create_timer(0.1).timeout
	assert(session.retry(original+1000,0))
	while not session.settlement.is_empty():session.pump_settlement();await process_frame
	assert(not session.halted and session.store.anchor==original+1000)
	print("EXISTING_RETRY_PASS anchor=",session.store.anchor," revision=",session.store.revision)
	quit()
