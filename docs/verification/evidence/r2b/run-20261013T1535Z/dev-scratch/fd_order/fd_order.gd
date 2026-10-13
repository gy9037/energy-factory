extends SceneTree
# DEV ONLY: does Godot's own FileDialog emit file_selected before or after it hides itself?
var fd:FileDialog
var seen:=[]
func _init()->void:call_deferred("run")
func run()->void:
	root.size=Vector2i(1280,720)
	fd=FileDialog.new();fd.access=FileDialog.ACCESS_FILESYSTEM;fd.use_native_dialog=false;root.add_child(fd)
	fd.file_selected.connect(func(p):seen.append({"path":p,"visible_in_handler":fd.visible}))
	var d:String=OS.get_cmdline_user_args()[0].trim_prefix("--verification-dir=")
	DirAccess.make_dir_recursive_absolute(d)
	for mode in [FileDialog.FILE_MODE_SAVE_FILE,FileDialog.FILE_MODE_OPEN_FILE]:
		fd.file_mode=mode;fd.popup(Rect2i(100,100,900,500))
		for i in range(5):await process_frame
		fd.current_dir=d;fd.current_file="fd_probe.json"
		for i in range(3):await process_frame
		if mode==FileDialog.FILE_MODE_SAVE_FILE:
			# Leave the file absent for SAVE (no overwrite prompt), then create it for OPEN.
			fd.get_ok_button().pressed.emit()
			for i in range(3):await process_frame
			var f:=FileAccess.open(d.path_join("fd_probe.json"),FileAccess.WRITE);f.store_string("{}");f.close()
		else:
			fd.get_ok_button().pressed.emit()
			for i in range(3):await process_frame
		print("FDORDER mode=",mode," seen=",JSON.stringify(seen)," visible_after=",fd.visible)
		seen.clear()
	quit(0)
