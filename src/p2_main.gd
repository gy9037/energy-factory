extends Control
const M=preload("res://src/p2_model.gd")
const B=preload("res://src/p1_model.gd")
const Store=preload("res://src/save_store.gd")
var state:Dictionary=M.initial()
var store:FactorySaveStore
var field:=0
var selected:=-1
var kind:="g1"
var moving:=false
var info:Label
var notice:Label
var grid:GridContainer
var confirm:ConfirmationDialog
var pending:Dictionary={}
var clock:int
var base:int
var utc:int
var saved_tick:=0
var halted:=false
var verify_seconds:=0
var elapsed:=0

func _ready()->void:
	get_tree().auto_accept_quit=false
	var location:="user://"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--verification-dir="):location=arg.trim_prefix("--verification-dir=")
		if arg.begins_with("--verification-seconds="):verify_seconds=int(arg.trim_prefix("--verification-seconds="))
	store=Store.new(location);store.state_validator=M.valid;store.format_name="energy-factory-p2";store.schema_version=3
	var loaded:Dictionary=store.load_state()
	if loaded.status=="loaded":state=loaded.state
	elif loaded.status=="blocked":halted=true
	clock=Time.get_ticks_msec();base=clock;utc=maxi(int(Time.get_unix_time_from_system()),store.anchor);saved_tick=int(state.core.ticks)
	var box:=VBoxContainer.new();box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);box.offset_left=16;box.offset_top=16;box.offset_right=-16;box.offset_bottom=-16;add_child(box)
	info=Label.new();info.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;info.custom_minimum_size.y=100;box.add_child(info)
	var row:=HBoxContainer.new();box.add_child(row)
	button(row,"场地A",func():field=0;refresh());button(row,"场地B",func():field=1;refresh())
	button(row,"启用B 600",func():send({"action":"activate"}));button(row,"扩建A 300",func():send({"action":"expand"}))
	button(row,"售电优先",func():send({"action":"priority","value":"sale"}));button(row,"科研优先",func():send({"action":"priority","value":"research"}))
	button(row,"本场发电停/开",func():send({"action":"field_pause"}));button(row,"自动维护开关",func():send({"action":"auto"}))
	row=HBoxContainer.new();box.add_child(row)
	for k in B.TYPES:
		var value:String=k;button(row,value,func():kind=value;refresh())
	for k in ["auto","g2","battery","field_b"]:
		var value:String=k;button(row,"研究"+value,func():send({"action":"research","kind":value}))
	grid=GridContainer.new();grid.columns=6;box.add_child(grid)
	for y in range(6):
		for x in range(6):
			var xx:=x;var yy:=y;button(grid,"",func():cell(xx,yy))
	row=HBoxContainer.new();box.add_child(row)
	button(row,"维修选中设备",func():request_repair())
	button(row,"停/开选中机",func():send({"action":"device_pause","id":selected}))
	button(row,"搬移",func():moving=true)
	button(row,"拆除(残值10%)",func():send({"action":"remove","id":selected}))
	button(row,"当前类型升级",func():send({"action":"upgrade","kind":kind}))
	button(row,"主动结束本轮",func():pending={"action":"restart","confirmed":true};confirm.dialog_text="清除本轮资产/资金/土地投资，保留科技与研究点？";confirm.popup_centered())
	notice=Label.new();notice.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;box.add_child(notice)
	row=HBoxContainer.new();box.add_child(row);button(row,"保存",save_now);button(row,"保存退出",quit_saved)
	confirm=ConfirmationDialog.new();add_child(confirm);confirm.confirmed.connect(func():send(pending);pending={})
	if OS.get_cmdline_user_args().has("--verification-fixture") and loaded.status=="new":
		state.core.coins=5000000;state.core.research=100000;state.core.tech=["g2","battery"];state.eligible_b=true;state.active_b=true;state.expanded=true;state.expired.auto_unlocked=0;state.auto=[true,true]
		for fi in range(2):
			for item in [["g1",0,0],["cooler",1,0],["seller",2,0],["lab",3,0],["battery",4,0]]:
				state=M.command(state,{"action":"build","field":fi,"kind":item[0],"x":item[1],"y":item[2]}).state
		save_now()
	refresh();print("P2_READY ticks=%d revision=%d round=%d"%[state.core.ticks,store.revision,state.round])

func button(parent:Node,text:String,fn:Callable)->void:
	var b:=Button.new();b.text=text;b.custom_minimum_size=Vector2(100,40);b.pressed.connect(fn);parent.add_child(b)
func cell(x:int,y:int)->void:
	if moving:send({"action":"move","id":selected,"x":x,"y":y});moving=false;return
	for b in state.core.fields[field].buildings:
		if b.x==x and b.y==y:selected=int(b.id);refresh();return
	send({"action":"build","kind":kind,"x":x,"y":y})
func request_repair()->void:
	var b:=M.find(state.core,field,selected)
	if b.is_empty():return
	pending={"action":"repair","id":selected,"confirmed":true}
	if b.damage=="heat_broken":confirm.dialog_text="手动修复热损坏：费用%.1f，完成后保持暂停。"%(M.repair_cost(b)/1000.0);confirm.popup_centered()
	else:send(pending);pending={}
func send(cmd:Dictionary)->void:
	if halted:return
	cmd.field=field;var result:=M.command(state,cmd)
	if result.ok:state=result.state;save_now()
	else:notice.text=result.reason
	refresh()
func refresh()->void:
	var f:Dictionary=state.core.fields[field]
	info.text="能源工厂 P2 | 轮%d | 金币%.3f RP%.3f tick%d | 救助%d/1 破产%s\n场地%s 自动维护%s 活跃B%s 扩建%s 类型%s 选中#%d\n%s"%[state.round,state.core.coins/1000.0,state.core.research/1000.0,state.core.ticks,state.aid,str(state.bankrupt),f.id,str(state.auto[field]),str(state.active_b),str(state.expanded),kind,selected,str(state.events)]
	for y in range(6):
		for x in range(6):
			var b:Button=grid.get_child(y*6+x);b.visible=y<(4 if field==0 else 6);b.disabled=halted or not B.valid_cell(field,x,y) or (field==0 and not state.expanded and x>=4) or (field==1 and not state.active_b);b.text="+";b.modulate=Color.WHITE
			for machine in f.buildings:
				if machine.x==x and machine.y==y:
					b.text="%s #%d H%.1f D%d\n%s"%[machine.kind,machine.id,machine.heat/1000.0,machine.durability,str(state.repairs.get(str(int(machine.id)),{}))]
					b.modulate=Color(1,.4,.3) if machine.damage=="heat_broken" else (Color(.4,1,.6) if int(machine.id)==selected else Color(.7,.8,1))
func _process(_delta:float)->void:
	if halted:return
	var now:=Time.get_ticks_msec()
	if now-clock>5000:clock=now;base=now;utc=maxi(int(Time.get_unix_time_from_system()),store.anchor)
	while now-clock>=1000:
		state=M.step(state);clock+=1000;elapsed+=1
		if int(state.core.ticks)-saved_tick>=15:save_now()
		if verify_seconds>0 and elapsed%60==0:field=1-field;print("P2_HEARTBEAT elapsed=%d ticks=%d coins=%d repairs=%d"%[elapsed,state.core.ticks,state.core.coins,state.repairs.size()])
		if halted:break
	refresh()
	if verify_seconds>0 and elapsed>=verify_seconds-5 and not has_meta("p2_verification_capture"):
		set_meta("p2_verification_capture",true)
		capture()
	if verify_seconds>0 and elapsed>=verify_seconds:quit_saved()
func capture()->void:
	await RenderingServer.frame_post_draw
	var result:=get_viewport().get_texture().get_image().save_png(store.path_for("p2-viewport.png"))
	print("P2_CAPTURE result=%d elapsed=%d"%[result,elapsed])
func save_now()->void:
	var result:Dictionary=store.commit(state,utc+int((clock-base)/1000))
	if result.ok:
		if halted:halted=false;clock=Time.get_ticks_msec();base=clock;utc=maxi(int(Time.get_unix_time_from_system()),store.anchor)
		saved_tick=int(state.core.ticks);notice.text="已保存rev%d，P2无离线结算"%store.revision;print("P2_SAVED ticks=%d revision=%d anchor=%d"%[state.core.ticks,store.revision,store.anchor])
	else:halted=true;notice.text="未保存："+result.message;push_error(notice.text)
func quit_saved()->void:
	save_now()
	if not halted:get_tree().quit()
func _notification(what:int)->void:
	if what==NOTIFICATION_WM_CLOSE_REQUEST:quit_saved()
