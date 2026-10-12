extends SceneTree
# P5 D1 checks (headless): status priority and wording, repair details read from the model
# ("剩余 X / T 秒", cost), normal and heat repair through the real confirm dialog (cancel = no
# effect, confirm = one command), residual-heat risk during repair, hint bubble placement,
# light-motion on/off, side panel pages. Writes p5-d1-report.json into --verification-dir.
# Device states that are hard to reach quickly (expired, heat-broken, overheat) are synthetic
# display fixtures, marked as such in the report; every repair goes through real commands.
const View=preload("res://src/p5_view.gd")
const Base=preload("res://src/p1_model.gd")
const Recovery=preload("res://src/p2_model.gd")
var ui
var failures:=0
var report:={"fixtures":"synthetic coins; expired/heat_broken/overheat device fields set directly (display only); repairs via real commands"}

func check(ok:bool,label:String,extra=null)->void:
	print("PASS " if ok else "FAIL ",label,"" if extra==null else " "+str(extra))
	report[label]=ok if extra==null else {"ok":ok,"detail":extra}
	if not ok:failures+=1

func _init()->void:call_deferred("run")
func g()->Dictionary:return ui.session.state.game
func at(x:int,y:int)->Dictionary:return View.building_at(g(),0,x,y)
func snapshot()->String:
	var f:=FileAccess.open(ui.session.store.path_for("save.json"),FileAccess.READ)
	var bytes:=f.get_buffer(f.get_length()) if f else PackedByteArray()
	return "%s|%d|%d|%s"%[JSON.stringify(ui.session.state),ui.session.store.revision,ui.session.store.anchor,bytes.hex_encode().sha256_text()]

func cmd(c:Dictionary)->void:
	ui.send(c)
	if ui.flash_text!="":print("CMD_REJECTED ",c," ",ui.flash_text);failures+=1;ui.flash_text=""

func tick()->void:
	ui.session.advance(ui.session.last_mono+1000);ui.refresh()

func select(x:int,y:int)->void:
	ui.activate_cell(x,y);ui.refresh()

# Countdown on the selected device until the repair ends; returns [[ticks,left,text],...].
func countdown(id:int,limit:int)->Array:
	var seen:=[]
	for i in range(limit):
		var r:Dictionary=g().repairs.get(str(id),{})
		seen.append([int(g().core.ticks),int(r.get("left",0)),ui.detail.rep_text.text.get_slice("\n",0) if ui.detail.rep_text.visible else ""])
		if r.is_empty():break
		tick()
	return seen

func run()->void:
	root.size=Vector2i(1280,720)
	ui=load("res://p5.tscn").instantiate();root.add_child(ui)
	await process_frame
	ui.set_process(false)
	check(int(g().core.ticks)==0,"fresh_verification_dir")
	g().core.coins=1000000000;ui.session.checkpoint()   # synthetic: 1,000,000.00 coins
	ui.enter_field(0)
	for p in [[0,0],[2,0],[0,2],[2,2],[3,3],[1,3],[0,3],[3,1]]:cmd({"action":"build","kind":"g1","x":p[0],"y":p[1]})
	cmd({"action":"device_pause","id":int(at(2,2).id)});cmd({"action":"device_pause","id":int(at(3,3).id)})
	# Synthetic display fixtures (valid per p1_model.valid: durability 0 <=> damage != none).
	var norm:=at(0,0);norm.durability=0;norm.damage="normal_expired";norm.heat=0
	var hot:=at(2,0);hot.durability=0;hot.damage="heat_broken";hot.heat=72000
	at(0,2).heat=65000;at(0,2).durability=300
	at(2,2).heat=65000;at(2,2).durability=300
	at(3,3).heat=0;at(1,3).heat=0;at(1,3).durability=300
	var combo:=at(0,3);combo.durability=290;combo.heat=70000
	var exphot:=at(3,1);exphot.durability=0;exphot.damage="normal_expired";exphot.heat=70000
	ui.session.checkpoint();ui.sig="";ui.refresh()
	check(Recovery.valid(g()),"fixture_state_valid_for_model")

	# 1. Status priority (A spec §4): 维修中 > 热损坏 > 已耗尽 > 超温 > 暂停 > 运行 (no label).
	var label:=func(x:int,y:int)->String:return View.status(g(),0,at(x,y)).label
	var pri:={"heat_broken+hot":label.call(2,0),"expired":label.call(0,0),"expired+hot":label.call(3,1),
		"overheat_running":label.call(0,2),"overheat+paused":label.call(2,2),"paused":label.call(3,3),"running":label.call(1,3)}
	check(pri=={"heat_broken+hot":"热损坏","expired":"已耗尽","expired+hot":"已耗尽","overheat_running":"超温","overheat+paused":"超温","paused":"暂停","running":""},"status_priority_labels",pri)
	var s_hot:=View.status(g(),0,hot);var s_exp:=View.status(g(),0,norm)
	check(s_hot.detail=="热损坏 · 须手动确认维修" and s_exp.detail=="寿命耗尽 · 维修后恢复" and s_hot.tone=="danger" and s_exp.tone!="danger","normal_vs_heat_wording",[s_hot.detail,s_exp.detail])
	check(View.status(g(),0,exphot).hot and View.status(g(),0,exphot).risk!="","expired_keeps_overheat_risk",View.status(g(),0,exphot).risk)
	# Heat-broken keeps its static danger frame (no ring); overheat elsewhere pulses.
	check(ui.map.pulse_period(s_hot)==0.0 and ui.map.pulse_period(View.status(g(),0,exphot))>0 and ui.map.pulse_period(View.status(g(),0,at(1,3)))==0.0,"ring_only_for_active_risk")

	# 2. Normal repair (expired g1) through the dialog.
	select(0,0)
	var cost_n:int=Recovery.repair_cost(norm)
	check(ui.detail.rep_text.visible and ui.detail.rep_text.text.begins_with("维修：花费 %s 金币 · 预计 5 秒"%View.money(cost_n)),"expired_detail_cost_and_T",ui.detail.rep_text.text)
	var before:=snapshot()
	ui.ask_repair()
	var t1:String=ui.confirmation.title;var x1:String=ui.confirmation.dialog_text
	check(t1=="确认付费维修" and x1=="维修场地A基础机组将花费%s金币，预计5秒。"%View.money(cost_n),"normal_confirm_copy",[t1,x1])
	ui.confirmation.canceled.emit();ui.confirmation.hide()
	check(snapshot()==before and ui.pending.is_empty() and not g().repairs.has(str(int(norm.id))),"normal_cancel_no_effect")
	var coins0:=int(g().core.coins)
	ui.ask_repair();ui.confirmation.confirmed.emit();ui.confirmation.hide()
	var coins1:=int(g().core.coins)
	ui.confirmation.confirmed.emit()     # a second confirm signal must not send again
	var r0:Dictionary=g().repairs.get(str(int(norm.id)),{})
	check(coins0-coins1==cost_n and int(g().core.coins)==coins1 and int(r0.get("left",0))==5 and not bool(r0.get("hot",true)),"normal_confirm_once",[coins0-coins1,r0])
	ui.refresh()
	check(View.status(g(),0,at(0,0)).label=="维修中" and ui.detail.rep_text.text=="剩余 5 / 5 秒 · 费用 %s 金币（开始时已扣）\n完成后恢复发电"%View.money(cost_n) and ui.detail.rep.visible,"normal_repair_detail_X_T_cost",ui.detail.rep_text.text)
	var cd:=countdown(int(norm.id),12)
	report["normal_countdown"]=cd
	var lefts:=[];for e in cd:lefts.append(e[1])
	check(lefts==[5,4,3,2,1,0] and cd[1][2]=="剩余 4 / 5 秒 · 费用 %s 金币（开始时已扣）"%View.money(cost_n) and cd[3][2].begins_with("剩余 2 / 5 秒"),"normal_countdown_points",lefts)
	var done:=at(0,0)
	check(done.damage=="none" and int(done.durability)==300 and not done.paused and not ui.detail.rep_text.visible and ui.detail.state.text=="运行中","normal_completion_restores_running",[done.damage,done.durability,done.paused,ui.detail.state.text])

	# 3. Heat repair (heat-broken g1, residual heat 72) through the dialog.
	select(2,0)
	var cost_h:int=Recovery.repair_cost(hot)
	check(ui.detail.rep_text.text=="维修：花费 %s 金币 · 预计 10 秒 · 完成后保持暂停"%View.money(cost_h) and ui.detail.state.text=="热损坏 · 须手动确认维修" and ui.detail.repair.text=="热损坏维修…","heat_broken_detail_cost_and_T",[ui.detail.state.text,ui.detail.rep_text.text,ui.detail.repair.text])
	check(ui.detail.risk.visible and ui.detail.risk.text=="△ 残热超温：修好后若仍超温，耐久会继续下降","heat_broken_shows_residual_risk",ui.detail.risk.text)
	before=snapshot()
	ui.ask_repair()
	var t2:String=ui.confirmation.title;var x2:String=ui.confirmation.dialog_text
	check(t2=="确认热损坏维修" and x2=="需手动确认。花费%s金币，预计10秒。完成后保持暂停，请确认散热后再启动。"%View.money(cost_h),"heat_confirm_copy",[t2,x2])
	ui.confirmation.canceled.emit();ui.confirmation.hide()
	check(snapshot()==before and ui.pending.is_empty(),"heat_cancel_no_effect")
	coins0=int(g().core.coins)
	ui.ask_repair();ui.confirmation.confirmed.emit();ui.confirmation.hide();ui.confirmation.confirmed.emit()
	var r1:Dictionary=g().repairs.get(str(int(hot.id)),{})
	check(coins0-int(g().core.coins)==cost_h and int(r1.get("left",0))==10 and bool(r1.get("hot",false)),"heat_confirm_once",[coins0-int(g().core.coins),r1])
	ui.refresh()
	var sh:=View.status(g(),0,at(2,0))
	check(sh.label=="维修中" and sh.hot and ui.detail.risk.visible and ui.detail.rep_text.text=="剩余 10 / 10 秒 · 费用 %s 金币（开始时已扣）\n完成后保持暂停，请确认散热后再启动"%View.money(cost_h),"heat_repair_detail_and_risk_not_hidden",[sh.label,ui.detail.rep_text.text,ui.detail.risk.text])
	var cdh:=countdown(int(hot.id),15)
	report["heat_countdown"]=cdh
	lefts=[];for e in cdh:lefts.append(e[1])
	check(lefts==[10,9,8,7,6,5,4,3,2,1,0] and cdh[1][2].begins_with("剩余 9 / 10 秒") and cdh[5][2].begins_with("剩余 5 / 10 秒"),"heat_countdown_points",lefts)
	var hd:=at(2,0)
	check(hd.damage=="none" and hd.paused and ui.detail.pause.text=="恢复发电","heat_completion_stays_paused",[hd.damage,hd.durability,hd.paused,ui.detail.state.text])

	# 4. Voluntary repair while overheated: "维修中" must not hide the overheat risk.
	select(0,3)
	cmd({"action":"repair","id":int(combo.id),"confirmed":true});ui.refresh()
	var sc:=View.status(g(),0,at(0,3))
	check(sc.label=="维修中" and sc.hot and ui.detail.risk.text=="△ 残热超温：耐久仍在下降，降到 0 会变为热损坏并中断本次维修" and "残热超温" in ui.map.cell(0,3).tooltip_text,"repair_plus_overheat_risk_visible",[sc.label,ui.detail.risk.text])

	# 5. Hint bubble never sits over another building's cell, the column letters (strip above row
	# 1) or the 需扩建 tag (field A is not expanded here), and stays inside the map; the build bar
	# always has the text.
	ui.choose_build("g1")
	var bad:=[];var shown:=0;var omitted:=0
	var tag_rects:=[];for t in ui.map.tags():tag_rects.append(t.rect)
	for y in range(4):
		for x in range(6):
			var c=ui.map.cell(x,y);ui.map.set_hover(c,true)
			var bub:Dictionary=ui.map.bubble();var h:Dictionary=ui.cell_hint(x,y)
			if not bub.is_empty():
				shown+=1
				var box:Rect2=bub.rect
				for b in g().core.fields[0].buildings:
					if (int(b.x)!=x or int(b.y)!=y) and ui.map.cell_rect(int(b.x),int(b.y)).intersects(box):bad.append([x,y,int(b.x),int(b.y)])
				if box.position.y<ui.map.origin.y:bad.append([x,y,"column letters"])
				for r in tag_rects:
					if r.intersects(box):bad.append([x,y,"tag"])
				if not Rect2(Vector2.ZERO,ui.map.size).encloses(box):bad.append([x,y,"outside map"])
			else:omitted+=1
			if h.get("text","")!="" and not ui.mode_label.text.contains(h.text):bad.append([x,y,"bar"])
			ui.map.set_hover(c,false)
	check(bad.is_empty() and shown>0 and tag_rects.size()==1,"hint_bubble_avoids_buildings_labels_tags",{"shown":shown,"omitted":omitted,"bad":bad})
	ui.cancel_mode()

	# 6. Light motion: on = ring alpha varies; off = constant, cells still drawn, no state change.
	ui.sig="";ui.refresh()
	# Rings exactly on devices with an active repair or overheat that is not already heat-broken.
	var pulse_cells:=[];for c in ui.map.pulsing:pulse_cells.append(View.coord(c.gx,c.gy))
	var want:=[]
	for b in g().core.fields[0].buildings:
		var hot_now:bool=View.generator(b) and int(b.heat)>View.OVERHEAT
		var rep_now:bool=g().repairs.has(str(int(b.id)))
		if rep_now or (hot_now and b.damage!="heat_broken"):want.append(View.coord(int(b.x),int(b.y)))
	pulse_cells.sort();want.sort()
	check(pulse_cells==want and "A4" in want and "C3" in want and "D2" in want and ui.motion,"pulsing_cells_are_risk_or_repair",pulse_cells)
	ui.map.anim_t=0.3;var a1:float=ui.map.pulse_alpha(1.2);ui.map.anim_t=0.9;var a2:float=ui.map.pulse_alpha(1.2)
	before=snapshot()
	ui.set_motion(false)
	ui.map.anim_t=0.3;var b1:float=ui.map.pulse_alpha(1.2);ui.map.anim_t=0.9;var b2:float=ui.map.pulse_alpha(1.2)
	check(absf(a1-a2)>0.5 and b1==b2 and b1==ui.map.STATIC_ALPHA and ui.motion_btn.text=="动效：关","motion_on_varies_off_static",[a1,a2,b1,b2])
	ui.set_motion(true)
	check(snapshot()==before and ui.motion_btn.text=="动效：开" and not FileAccess.get_file_as_string(ui.session.store.path_for("save.json")).contains("motion"),"motion_toggle_session_only_no_state_change")

	# 7. Side pages: ops page shows research; picking a device returns to details; no state change.
	before=snapshot()
	ui.set_side_page("ops")
	var ops_ok:bool=ui.ops_card.visible and not ui.detail_card.visible and ui.ops.tech_auto.is_visible_in_tree() and ui.ops.offline.is_visible_in_tree() and ui.alert_box.is_visible_in_tree()
	select(1,3)
	check(ops_ok and ui.side_page=="device" and ui.detail_card.visible and ui.side_tabs.device.button_pressed and snapshot()==before,"side_pages_ops_then_device")
	var f:=FileAccess.open(ui.session.store.path_for("p5-d1-report.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify(report,"  ",false));f.close()
	print("P5_D1_RESULT failures=",failures)
	ui.queue_free();await process_frame
	quit(1 if failures>0 else 0)
