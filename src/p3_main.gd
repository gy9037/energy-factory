extends Control
const Session=preload("res://src/p3_session.gd")
const B=preload("res://src/p1_model.gd")
var session
var field:=0
var selected:=-1
var kind:="g1"
var moving:=false
var info:Label
var notice:Label
var grid:GridContainer
var confirmation:ConfirmationDialog
var pending:Dictionary={}
var import_data:PackedByteArray
var picker:FileDialog
var duration:=0
var started:=0
var captured:=false
var last_frame:=0

func wall()->int:return int(Time.get_unix_time_from_system()*1000)
func create_session(location:String):return Session.new(location)
func _ready()->void:
	get_tree().auto_accept_quit=false
	var location:="user://"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--verification-dir="):location=arg.trim_prefix("--verification-dir=")
		if arg.begins_with("--verification-seconds="):duration=int(arg.trim_prefix("--verification-seconds="))
	session=create_session(location);started=Time.get_ticks_msec();last_frame=started
	session.open(wall(),started,true)
	var box:=VBoxContainer.new();box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(box)
	info=Label.new();info.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;box.add_child(info)
	var row:=HBoxContainer.new();box.add_child(row)
	button(row,"场地A",func():field=0);button(row,"场地B",func():field=1)
	button(row,"启用B",func():send({"action":"activate"}));button(row,"扩建A",func():send({"action":"expand"}))
	button(row,"售电优先",func():send({"action":"priority","value":"sale"}));button(row,"科研优先",func():send({"action":"priority","value":"research"}))
	button(row,"场地发电停/开",func():send({"action":"field_pause"}));button(row,"自动维护",func():send({"action":"auto"}))
	row=HBoxContainer.new();box.add_child(row)
	for k in B.TYPES:
		var value:String=k;button(row,value,func():kind=value)
	row=HBoxContainer.new();box.add_child(row)
	for k in ["auto","g2","battery","field_b"]:
		var value:String=k;button(row,"研究"+value,func():send({"action":"research","kind":value}))
	button(row,"研究离线时长",func():send({"action":"offline_research"}))
	grid=GridContainer.new();grid.columns=6;box.add_child(grid)
	for y in range(6):
		for x in range(6):
			var xx:=x;var yy:=y;button(grid,"+",func():cell(xx,yy))
	row=HBoxContainer.new();box.add_child(row)
	button(row,"维修（确认付费）",func():ask({"action":"repair","id":selected,"confirmed":true},"确认付费维修选中机组？热修完成后保持暂停。"))
	button(row,"设备停/开",func():send({"action":"device_pause","id":selected}))
	button(row,"移动",func():moving=true);button(row,"拆除",func():send({"action":"remove","id":selected}))
	button(row,"类型升级",func():send({"action":"upgrade","kind":kind}))
	button(row,"重开本轮",func():ask({"action":"restart","confirmed":true},"确认清除本轮资产？长期科技及RP保留。"))
	row=HBoxContainer.new();box.add_child(row)
	button(row,"保存/重试",save_now);button(row,"导出",func():choose(true));button(row,"导入",func():choose(false));button(row,"保存退出",quit_saved)
	notice=Label.new();notice.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;box.add_child(notice)
	confirmation=ConfirmationDialog.new();add_child(confirmation)
	confirmation.confirmed.connect(func():
		if pending.get("action")=="import":session.import_save(import_data,true,wall(),Time.get_ticks_msec())
		else:send(pending)
		pending={};import_data=PackedByteArray())
	confirmation.canceled.connect(func():pending={};import_data=PackedByteArray())
	picker=FileDialog.new();picker.access=FileDialog.ACCESS_FILESYSTEM;picker.filters=PackedStringArray(["*.json ; Energy Factory save"]);add_child(picker);picker.file_selected.connect(file_selected)
	print("P3_READY ticks=%d revision=%d anchor_ms=%d report=%s"%[session.state.game.core.ticks,session.store.revision,session.store.anchor,JSON.stringify(session.report)])
	refresh()

func button(parent:Node,text:String,fn:Callable)->void:
	var b:=Button.new();b.text=text;b.custom_minimum_size=Vector2(120,36);b.pressed.connect(fn);parent.add_child(b)
func ask(cmd:Dictionary,text:String)->void:
	pending=cmd;pending.field=field;confirmation.dialog_text=text;confirmation.popup_centered()
func send(cmd:Dictionary)->void:
	if not cmd.has("field"):cmd.field=field
	session.send(cmd,Time.get_ticks_msec());refresh()
func cell(x:int,y:int)->void:
	if moving:send({"action":"move","id":selected,"x":x,"y":y});moving=false;return
	for b in session.state.game.core.fields[field].buildings:
		if b.x==x and b.y==y:selected=int(b.id);return
	send({"action":"build","kind":kind,"x":x,"y":y})
func save_now()->void:
	if session.halted:session.retry(wall(),Time.get_ticks_msec())
	elif session.advance(Time.get_ticks_msec()):session.checkpoint()
func choose(exporting:bool)->void:
	picker.file_mode=FileDialog.FILE_MODE_SAVE_FILE if exporting else FileDialog.FILE_MODE_OPEN_FILE
	picker.popup_centered(Vector2i(900,600))
func file_selected(path:String)->void:
	if picker.file_mode==FileDialog.FILE_MODE_SAVE_FILE:
		if path.get_base_dir().simplify_path()==session.store.directory.simplify_path():session.message="导出请选择存档目录外的路径";return
		if not session.halted:save_now()
		var bytes:PackedByteArray=session.store.export_bytes()
		var out:=FileAccess.open(path,FileAccess.WRITE)
		if out==null or bytes.is_empty():session.message="导出失败";return
		out.store_buffer(bytes);out.flush();out.close();session.message="已导出最后确认快照（非未保存内存）"
	else:
		var file:=FileAccess.open(path,FileAccess.READ)
		if file==null or file.get_length()>65536:session.message="导入无法读取或过大";return
		import_data=file.get_buffer(file.get_length())
		var checked:Dictionary=session.store.validate_import_bytes(import_data)
		if not checked.ok:session.message=checked.message;return
		ask({"action":"import"},"替换当前档并保存旧档备份？导入不会补算文件年代。")
func refresh()->void:
	var g:Dictionary=session.state.game
	info.text="能源工厂 P3 | tick%d | 金币%.3f RP%.3f | 轮%d | cap%dh | 场地%d\n离线报告：%s"%[g.core.ticks,g.core.coins/1000.0,g.core.research/1000.0,g.round,int(session.state.cap)/3600,field,JSON.stringify(session.report)]
	notice.text=session.message+" | 最后确认rev%d UTCms%d"%[session.store.revision,session.store.anchor]
	for y in range(6):
		for x in range(6):
			var b:Button=grid.get_child(y*6+x);b.visible=y<(4 if field==0 else 6);b.text="+";b.disabled=session.halted or not B.valid_cell(field,x,y)
			for machine in g.core.fields[field].buildings:
				if machine.x==x and machine.y==y:b.text="%s #%d D%d\nH%.1f %s"%[machine.kind,machine.id,machine.durability,machine.heat/1000.0,machine.damage]
func _process(_dt:float)->void:
	var now:=Time.get_ticks_msec()
	if not session.settlement.is_empty():
		last_frame=now
		session.pump_settlement();refresh()
		notice.text="正在结算离线，操作暂不可用；"+session.message
		return
	if not session.halted:
		if now-last_frame>5000:session.resume(wall(),now,true)
		else:session.advance(now)
	last_frame=now;refresh()
	if duration>0 and now-started>=(duration-2)*1000 and not captured:
		captured=true;capture()
	if duration>0 and now-started>=duration*1000:quit_saved()
func capture()->void:
	await RenderingServer.frame_post_draw
	print("P3_CAPTURE result=",get_viewport().get_texture().get_image().save_png(session.store.path_for("viewport.png")))
func quit_saved()->void:
	save_now()
	if not session.halted:
		print("P3_EXIT ticks=%d revision=%d anchor_ms=%d"%[session.state.game.core.ticks,session.store.revision,session.store.anchor]);get_tree().quit()
func _notification(what:int)->void:
	if what==NOTIFICATION_WM_CLOSE_REQUEST:quit_saved()
