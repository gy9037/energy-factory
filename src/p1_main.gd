extends Control
const M=preload("res://src/p1_model.gd")
const Store=preload("res://src/save_store.gd")
var state:Dictionary=M.initial()
var store:FactorySaveStore
var field:int=0
var kind:String="g1"
var selected:int=-1
var moving:bool=false
var stats:Label
var detail:Label
var notice:Label
var grid:GridContainer
var cells:Array=[]
var base_ms:int
var base_utc:int
var boundary:int
var last_saved:int=0
var halted:bool=false
var verify_seconds:int=0
var local_ticks:int=0
var verify_dir:String=""

func _ready()->void:
	get_tree().auto_accept_quit=false
	var location:="user://"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--verification-dir="):location=arg.trim_prefix("--verification-dir=");verify_dir=location
		if arg.begins_with("--verification-seconds="):verify_seconds=int(arg.trim_prefix("--verification-seconds="))
	store=Store.new(location);store.state_validator=M.valid;store.format_name="energy-factory-p1";store.schema_version=2
	var loaded:Dictionary=store.load_state()
	if loaded.status=="loaded":state=loaded.state
	elif loaded.status=="blocked":halted=true
	base_ms=Time.get_ticks_msec();boundary=base_ms;base_utc=maxi(int(Time.get_unix_time_from_system()),store.anchor);last_saved=int(state.ticks)
	var margin:=MarginContainer.new();margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left","right","top","bottom"]:margin.add_theme_constant_override("margin_"+side,16)
	add_child(margin)
	var col:=VBoxContainer.new();margin.add_child(col)
	var title:=Label.new();title.text="能源工厂 · P1 双场地能源/热布局";title.add_theme_font_size_override("font_size",26);col.add_child(title)
	stats=Label.new();stats.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;stats.custom_minimum_size.y=80;col.add_child(stats)
	var tabs:=HBoxContainer.new();col.add_child(tabs)
	button(tabs,"场地A",func():field=0;selected=-1;refresh())
	button(tabs,"场地B",func():field=1;selected=-1;refresh())
	button(tabs,"售电优先",func():send({"action":"priority","value":"sale"}))
	button(tabs,"科研优先",func():send({"action":"priority","value":"research"}))
	button(tabs,"本场地发电 暂停/恢复",func():send({"action":"field_pause"}))
	var palette:=HBoxContainer.new();col.add_child(palette)
	for k in M.TYPES:
		var current:String=k
		button(palette,current+" $"+str(M.COST[current]/1000),func():kind=current;moving=false;refresh())
	var actions:=HBoxContainer.new();col.add_child(actions)
	button(actions,"科技G2 20RP",func():send({"action":"research","kind":"g2"}))
	button(actions,"科技储能 10RP",func():send({"action":"research","kind":"battery"}))
	button(actions,"当前类型升级",func():send({"action":"upgrade","kind":kind}))
	button(actions,"选中机组暂停/恢复",func():send({"action":"device_pause","id":selected}))
	button(actions,"搬移到空格",func():moving=true;refresh())
	button(actions,"移除(验证版不退款)",func():send({"action":"remove","id":selected}))
	grid=GridContainer.new();grid.columns=6;col.add_child(grid)
	for y in range(6):
		for x in range(6):
			var cx:=x;var cy:=y;var cell:=Button.new();cell.custom_minimum_size=Vector2(145,54);grid.add_child(cell);cells.append(cell)
			cell.pressed.connect(func():cell_click(cx,cy))
	detail=Label.new();detail.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;col.add_child(detail)
	notice=Label.new();notice.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;col.add_child(notice)
	var footer:=HBoxContainer.new();col.add_child(footer)
	button(footer,"保存",save_checkpoint);button(footer,"保存退出",quit_saved)
	notice.text="" if not halted else "存档不可读或版本不支持：未覆盖原文件。"
	if OS.get_cmdline_user_args().has("--verification-fixture") and loaded.status=="new":
		state.coins=5000000;state.research=100000;state.tech=["g2","battery"]
		for fi in range(2):
			for entry in [["g1",0,0],["cooler",1,0],["seller",2,0],["lab",3,0],["battery",4,0]]:
				state=M.command(state,{"action":"build","field":fi,"kind":entry[0],"x":entry[1],"y":entry[2]}).state
		save_checkpoint()
	refresh();print("P1_READY ticks=%d revision=%d"%[state.ticks,store.revision])

func button(parent:Node,text:String,callback:Callable)->void:
	var b:=Button.new();b.text=text;b.custom_minimum_size.y=36;b.pressed.connect(callback);parent.add_child(b)

func send(cmd:Dictionary)->void:
	if halted:return
	cmd.field=field
	var result:=M.command(state,cmd)
	if result.ok:state=result.state;save_checkpoint()
	else:notice.text=result.reason
	refresh()

func cell_click(x:int,y:int)->void:
	if moving:send({"action":"move","id":selected,"x":x,"y":y});moving=false;return
	for b in state.fields[field].buildings:
		if b.x==x and b.y==y:selected=int(b.id);refresh();return
	send({"action":"build","kind":kind,"x":x,"y":y})

func refresh()->void:
	var f:Dictionary=state.fields[field]
	stats.text="金币 %.3f | 科研 %.3f | tick %d | 科技 %s\n场地%s 电池%.3f | 优先%s | 暂停发电%s | 能源流 %s"%[state.coins/1000.0,state.research/1000.0,state.ticks,str(state.tech),f.id,f.stored/1000.0,f.priority,str(f.paused),str(f.flow)]
	for y in range(6):
		for x in range(6):
			var cell:Button=cells[y*6+x];cell.visible=y<(4 if field==0 else 6);cell.disabled=not M.valid_cell(field,x,y) or halted;cell.text="+ %s"%kind;cell.modulate=Color.WHITE
			for b in f.buildings:
				if b.x==x and b.y==y:
					cell.text="%s #%d\nH%.1f D%d%s"%[b.kind,b.id,b.heat/1000.0,b.durability," 停" if b.paused else ""]
					cell.modulate=Color(1,.45,.35) if b.heat>60000 else (Color(.5,1,.7) if b.id==selected else Color(.7,.85,1))
	detail.text="选中#%d | 类型%s | %s | 正交散热共享；超温仍生产并快速损耗；维修/救助在P2，损坏可移除重建。"%[selected,kind,"点空格搬移" if moving else "点空格建造，点设备选中"]

func _process(_delta:float)->void:
	if halted:return
	var now:=Time.get_ticks_msec()
	if now-boundary>5000:base_ms=now;boundary=now;base_utc=maxi(int(Time.get_unix_time_from_system()),store.anchor)
	while now-boundary>=1000:
		state=M.step(state);boundary+=1000;local_ticks+=1
		if state.ticks-last_saved>=15:save_checkpoint()
		if verify_seconds>0 and local_ticks%60==0:
			field=1-field
			print("P1_HEARTBEAT ticks=%d field=%d coins=%d rp=%d"%[state.ticks,field,state.coins,state.research])
		if verify_seconds>0 and OS.get_cmdline_user_args().has("--verification-fixture") and local_ticks%240==0:
			# Explicit fixture actions only: same public command path, no durability reset.
			var previous_field:=field
			for fi in range(2):
				field=fi
				for b in state.fields[fi].buildings.duplicate():
					if b.kind=="g1":send({"action":"remove","id":b.id})
				send({"action":"build","kind":"g1","x":0,"y":0})
				send({"action":"priority","value":"research" if local_ticks%480==0 else "sale"})
			field=previous_field
			print("P1_FIXTURE_REPLACEMENT ticks=%d"%state.ticks)
		if halted:break
	refresh()
	if verify_seconds>0 and local_ticks==verify_seconds-5 and not has_meta("shot"):
		set_meta("shot",true);capture()
	if verify_seconds>0 and local_ticks>=verify_seconds:quit_saved()

func capture()->void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(store.path_for("p1-viewport.png"))

func save_checkpoint()->void:
	var result:Dictionary=store.commit(state,base_utc+int((boundary-base_ms)/1000))
	if result.ok:
		if halted:
			halted=false;base_ms=Time.get_ticks_msec();boundary=base_ms;base_utc=maxi(int(Time.get_unix_time_from_system()),store.anchor)
		last_saved=int(state.ticks);notice.text="已保存revision%d；P1暂无离线结算。"%store.revision;print("P1_SAVED ticks=%d revision=%d anchor=%d"%[state.ticks,store.revision,store.anchor])
	else:halted=true;notice.text="未保存："+result.message;push_error(notice.text)

func quit_saved()->void:
	save_checkpoint()
	if not halted:get_tree().quit()

func _notification(what:int)->void:
	if what==NOTIFICATION_WM_CLOSE_REQUEST:quit_saved()
