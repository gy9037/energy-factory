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

# A1: action-row button positions of the selected device, after the containers have sorted.
var rows:={}
func row_at(label:String)->void:
	for i in range(3):await process_frame
	var p:={}
	for k in ["pause","move","remove","repair","upgrade"]:
		var b:Button=ui.detail[k];if b.visible:p[k]=b.global_position
	rows[label]=p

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
	# 1b. Overheat copy says whether heat can fall: only an adjacent cooler lowers it. Display-only
	# copies of the state (coolers added / field paused); the live fixture is not changed.
	var cooled:Dictionary=g().duplicate(true)
	for p in [[1,2],[1,0]]:cooled.core.fields[0].buildings.append({"id":900+p[1],"kind":"cooler","x":p[0],"y":p[1],"heat":0,"durability":300,"paused":false,"damage":"none"})
	var fpaused:Dictionary=g().duplicate(true);fpaused.core.fields[0].paused=true
	var hot_copy:={"running_no_cooler":View.status(g(),0,at(0,2)).detail,"paused_no_cooler":View.status(g(),0,at(2,2)).detail,
		"field_paused_no_cooler":View.status(fpaused,0,View.building_at(fpaused,0,0,2)).detail,"broken_no_cooler":View.status(g(),0,hot).risk,
		"running_cooled":View.status(cooled,0,View.building_at(cooled,0,0,2)).detail,"paused_cooled":View.status(cooled,0,View.building_at(cooled,0,2,2)).detail,
		"broken_cooled":View.status(cooled,0,View.building_at(cooled,0,2,0)).risk}
	check(hot_copy=={"running_no_cooler":"超温 · 仍在发电并快速损耗；无相邻散热，暂停也不会降温","paused_no_cooler":"超温 · 已暂停但无相邻散热，温度不会下降，将损耗至热损坏",
		"field_paused_no_cooler":"超温 · 已暂停但无相邻散热，温度不会下降，将损耗至热损坏","broken_no_cooler":"残热超温：无相邻散热，修好后仍会损坏",
		"running_cooled":"超温 · 仍在发电并快速损耗；暂停后由相邻散热降温","paused_cooled":"超温 · 已暂停，相邻散热降温中，降到 60 或以下前仍会损耗",
		"broken_cooled":"残热超温：降到 60 或以下前修好，耐久仍会下降"},"overheat_copy_by_adjacent_cooler",hot_copy)
	# The real rule behind the copy: one p1 step on copies, paused C3 without / with a cooler.
	var nc:=View.building_at({"core":Base.step(g().core)},0,2,2);var wc:=View.building_at({"core":Base.step(cooled.core)},0,2,2)
	check(int(nc.heat)==65000 and int(nc.durability)==290 and int(wc.heat)<65000,"rule_backs_overheat_copy",[nc.heat,nc.durability,wc.heat])
	var c3_alert:=""
	for a in View.alerts(g(),false):
		if a.title=="超温" and a.id==int(at(2,2).id):c3_alert=a.text
	check(c3_alert=="场地A C3 基础机组 已暂停但无相邻散热，温度不会下降，将损耗至热损坏。","overheat_alert_full_text",c3_alert)

	for p in [[1,3,"running"],[0,2,"overheat"],[2,2,"overheat_paused"],[2,0,"heat_broken"],[3,1,"expired_hot"]]:
		select(p[0],p[1]);await row_at(p[2])
	# 1c. A3: seller / lab / battery say what the field's last tick gave them. Display-only core
	# built and stepped by the real p1_model (command + step); the live game is not touched.
	var core:Dictionary=Base.initial();core.coins=Base.LIMIT;core.tech.append("battery")
	var put:=func(c:Dictionary,kind:String,x:int,y:int)->Dictionary:return Base.command(c,{"action":"build","field":0,"kind":kind,"x":x,"y":y}).state
	for c in [["g1",0,0],["seller",1,0],["lab",2,0]]:core=put.call(core,c[0],c[1],c[2])
	var note:=func(c:Dictionary,x:int,y:int)->String:
		return View.status({"core":c,"repairs":{},"auto":[false,false]},0,View.building_at({"core":c},0,x,y)).detail
	var flow_copy:={"before_first_tick":[note.call(core,1,0),note.call(core,2,0)]}
	var s1:Dictionary=Base.step(core)
	flow_copy["sale"]=[note.call(s1,1,0),note.call(s1,2,0),View.money(int(s1.coins)-int(core.coins)),View.money(int(s1.research)-int(core.research))]
	var rcore:Dictionary=Base.command(core,{"action":"priority","field":0,"value":"research"}).state
	var s2:Dictionary=Base.step(rcore)
	flow_copy["research"]=[note.call(s2,1,0),note.call(s2,2,0),View.money(int(s2.coins)-int(rcore.coins)),View.money(int(s2.research)-int(rcore.research))]
	var many:Dictionary=rcore
	for p in [[3,0],[0,1],[1,1],[2,1]]:many=put.call(many,"lab",p[0],p[1])
	flow_copy["research_all_to_labs"]=note.call(Base.step(many),1,0)
	var dark:Dictionary=Base.command(core,{"action":"device_pause","field":0,"id":int(View.building_at({"core":core},0,0,0).id)}).state
	var s3:Dictionary=Base.step(dark)
	flow_copy["no_power"]=[note.call(s3,1,0),note.call(s3,2,0)]
	# Two cabinets (A3 round 2): the copy is the field's, not one cabinet's. 20000 discharged in one
	# tick is more than one cabinet's 10000 limit, and both cabinets show the same line.
	var bcore:Dictionary=Base.initial();bcore.coins=Base.LIMIT;bcore.tech.append("battery")
	bcore=put.call(put.call(put.call(bcore,"g1",0,0),"battery",1,1),"battery",2,1)
	var bt0:Dictionary=Base.step(bcore)
	var bdark:Dictionary=Base.step(bt0)
	bdark=Base.command(bdark,{"action":"device_pause","field":0,"id":int(View.building_at({"core":bdark},0,0,0).id)}).state
	var bt_idle:Dictionary=Base.step(bdark)
	var bt2:Dictionary=Base.step(put.call(bdark,"seller",2,2))
	flow_copy["battery"]={"charge":[note.call(bt0,1,1),note.call(bt0,2,1),int(bt0.fields[0].flow.charged)],
		"discharge":[note.call(bt2,1,1),note.call(bt2,2,1),int(bt2.fields[0].flow.discharged),Base.quantity(bt2.fields[0],"battery",10000)],
		"idle":[note.call(bt_idle,1,1),note.call(bt_idle,2,1)]}
	# Two sellers: +3.00 is the field total (one seller takes at most 20000 a tick = 2.00).
	var scores:Dictionary=Base.initial();scores.coins=Base.LIMIT
	for c in [["g1",0,0],["g1",0,1],["g1",0,2],["seller",1,0],["seller",1,1]]:scores=put.call(scores,c[0],c[1],c[2])
	var ss:Dictionary=Base.step(scores)
	flow_copy["two_sellers"]=[note.call(ss,1,0),note.call(ss,1,1),View.money(int(ss.coins)-int(scores.coins))]
	report["flow_copy_fixture"]="display-only p1 core, real p1_model.command/step"
	check(flow_copy=={"before_first_tick":["自动运行","自动运行"],
		"sale":["自动运行 · 本场地售电 +1.00 金币/秒","自动运行 · 本期未获电（电力优先用于售电）","1.00","0.00"],
		"research":["自动运行 · 本场地售电 +0.80 金币/秒","自动运行 · 本场地研究点 +0.20/秒","0.80","0.20"],
		"research_all_to_labs":"自动运行 · 本期未获电（电力优先用于科研）",
		"no_power":["自动运行 · 本期无可用电力","自动运行 · 本期无可用电力"],
		"battery":{"charge":["自动运行 · 本期充电（本场地有余电）","自动运行 · 本期充电（本场地有余电）",10000],
			"discharge":["自动运行 · 本场地本期放电补足用电","自动运行 · 本场地本期放电补足用电",20000,10000],
			"idle":["自动运行 · 本场地本期未充放电","自动运行 · 本场地本期未充放电"]},
		"two_sellers":["自动运行 · 本场地售电 +3.00 金币/秒","自动运行 · 本场地售电 +3.00 金币/秒","3.00"]},"seller_lab_battery_flow_copy",flow_copy)

	# 2. Normal repair (expired g1) through the dialog.
	select(0,0)
	await row_at("expired")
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
	check(ui.detail.risk.visible and ui.detail.risk.text=="△ 残热超温：无相邻散热，修好后仍会损坏","heat_broken_shows_residual_risk",ui.detail.risk.text)
	before=snapshot()
	ui.ask_repair()
	var t2:String=ui.confirmation.title;var x2:String=ui.confirmation.dialog_text
	check(t2=="确认热损坏维修" and x2=="需手动确认。花费%s金币，预计10秒。完成后保持暂停，请确认散热后再启动。"%View.money(cost_h)+
		"\n当前温度 72.0，高于超温线 60。\n无相邻散热，温度不会下降，修好后仍会损耗直至热损坏。\n建议先在上下左右相邻格建散热单元，降到 60 或以下再维修。","heat_confirm_copy",[t2,x2])
	ui.confirmation.canceled.emit();ui.confirmation.hide()
	check(snapshot()==before and ui.pending.is_empty(),"heat_cancel_no_effect")
	coins0=int(g().core.coins)
	ui.ask_repair();ui.confirmation.confirmed.emit();ui.confirmation.hide();ui.confirmation.confirmed.emit()
	var r1:Dictionary=g().repairs.get(str(int(hot.id)),{})
	check(coins0-int(g().core.coins)==cost_h and int(r1.get("left",0))==10 and bool(r1.get("hot",false)),"heat_confirm_once",[coins0-int(g().core.coins),r1])
	ui.refresh()
	var sh:=View.status(g(),0,at(2,0))
	check(sh.label=="维修中" and sh.hot and ui.detail.risk.visible and ui.detail.rep_text.text=="剩余 10 / 10 秒 · 费用 %s 金币（开始时已扣）\n完成后保持暂停，请确认散热后再启动"%View.money(cost_h),"heat_repair_detail_and_risk_not_hidden",[sh.label,ui.detail.rep_text.text,ui.detail.risk.text])
	await row_at("heat_repairing")
	var cdh:=countdown(int(hot.id),15)
	report["heat_countdown"]=cdh
	lefts=[];for e in cdh:lefts.append(e[1])
	check(lefts==[10,9,8,7,6,5,4,3,2,1,0] and cdh[1][2].begins_with("剩余 9 / 10 秒") and cdh[5][2].begins_with("剩余 5 / 10 秒"),"heat_countdown_points",lefts)
	var hd:=at(2,0)
	check(hd.damage=="none" and hd.paused and ui.detail.pause.text=="恢复发电","heat_completion_stays_paused",[hd.damage,hd.durability,hd.paused,ui.detail.state.text])
	await row_at("after_heat_repair_residual")

	# 4. Voluntary repair while overheated: "维修中" must not hide the overheat risk.
	select(0,3)
	cmd({"action":"repair","id":int(combo.id),"confirmed":true});ui.refresh()
	var sc:=View.status(g(),0,at(0,3))
	check(sc.label=="维修中" and sc.hot and ui.detail.risk.text=="△ 残热超温：耐久仍在下降，降到 0 会变为热损坏并中断本次维修" and "残热超温" in ui.map.cell(0,3).tooltip_text,"repair_plus_overheat_risk_visible",[sc.label,ui.detail.risk.text])
	await row_at("repair_plus_overheat")
	# A1: every generator state puts each action button at the same place (the row sits under the
	# name; texts that change have fixed widths), so a state change never moves a button away.
	var ref:Dictionary=rows.running;var moved:={}
	for k in rows:
		if rows[k]!=ref:moved[k]=rows[k]
	report["detail_row_positions"]=rows
	check(ref.size()==5 and moved.is_empty(),"detail_buttons_fixed_across_states",{"ref":ref,"moved":moved})

	# 4b. A4 round 2: the repair dialogs' heat sentence follows the real next tick (one p1 step on
	# a copy), not the mere presence of a cooler. Synthetic devices on a copy of field A (restored
	# afterwards); every dialog is the real ask_repair -> confirmation, then cancelled.
	var keep4:Dictionary=ui.session.state.duplicate(true);var before4:=snapshot();var sel4:int=ui.selected
	var dev:=func(id:int,kind:String,x:int,heat:int,dur:int,paused:bool,damage:String)->Dictionary:
		return {"id":id,"kind":kind,"x":x,"y":0,"heat":heat,"durability":dur,"paused":paused,"damage":damage}
	var cooler:Dictionary=dev.call(951,"cooler",1,0,300,false,"none")
	var a4cases:={"g2_running_one_cooler":[dev.call(950,"g2",0,65000,250,false,"none"),cooler],
		"g1_running_one_cooler":[dev.call(950,"g1",0,65000,250,false,"none"),cooler],
		"g2_paused_one_cooler":[dev.call(950,"g2",0,65000,250,true,"none"),cooler],
		"g2_running_no_cooler":[dev.call(950,"g2",0,65000,250,false,"none")],
		"g2_paused_no_cooler":[dev.call(950,"g2",0,65000,250,true,"none")],
		"heat_broken_unpaused_cooler":[dev.call(950,"g2",0,72000,0,false,"heat_broken"),cooler],
		"heat_broken_no_cooler":[dev.call(950,"g2",0,72000,0,false,"heat_broken")],
		# The cooler's whole share goes to a far hotter neighbour (apportion by heat): paused, yet
		# not cooling this tick. Not reachable in play (heat-break stops heat long before); it only
		# shows the copy follows the rule rather than "paused + cooler".
		"paused_cooler_taken_by_hotter":[dev.call(950,"g1",0,65000,250,true,"none"),cooler,dev.call(952,"g1",2,100000000000,0,true,"heat_broken")]}
	var a4:={};var a4rule:={}
	for k in a4cases:
		var s4:Dictionary=keep4.duplicate(true)
		s4.game.core.fields[0].buildings=a4cases[k].duplicate(true);s4.game.repairs={};s4.game.core.fields[0].paused=false
		ui.session.state=s4;ui.selected=950;ui.sig="";ui.refresh()
		ui.ask_repair()
		var txt:String=ui.confirmation.dialog_text
		a4[k]=[ui.confirmation.title,txt.substr(txt.find("\n")+1) if txt.contains("\n") else "",ui.flash_text]
		ui.confirmation.canceled.emit();ui.confirmation.hide()
		var d0:Dictionary=View.building_at(s4.game,0,0,0);var d1:Dictionary=View.building_at({"core":Base.step(s4.game.core)},0,0,0)
		a4rule[k]=[int(d0.heat),int(d1.heat),d0.damage=="none" and not d0.paused]
	ui.session.state=keep4;ui.selected=sel4;ui.sig="";ui.refresh()
	var hot65:="当前温度 65.0，高于超温线 60。\n";var hot72:="当前温度 72.0，高于超温线 60。\n"
	var falling:="相邻散热正在降温，建议降到 60 或以下再维修。"
	var no_cool:="无相邻散热，温度不会下降，修好后仍会损耗直至热损坏。\n建议先在上下左右相邻格建散热单元，降到 60 或以下再维修。"
	var want4:={"g2_running_one_cooler":["确认付费维修",hot65+"仍在发电，相邻散热不足以降温。\n建议先暂停发电，降到 60 或以下再维修。",""],
		"g1_running_one_cooler":["确认付费维修",hot65+falling,""],
		"g2_paused_one_cooler":["确认付费维修",hot65+falling,""],
		"g2_running_no_cooler":["确认付费维修",hot65+no_cool,""],
		"g2_paused_no_cooler":["确认付费维修",hot65+no_cool,""],
		"heat_broken_unpaused_cooler":["确认热损坏维修",hot72+falling,""],
		"heat_broken_no_cooler":["确认热损坏维修",hot72+no_cool,""],
		"paused_cooler_taken_by_hotter":["确认付费维修",hot65+"相邻散热当前未使温度下降，修好后仍会损耗。",""]}
	# Rule side: "正在降温" exactly when the next tick is cooler; "仍在发电" only while running.
	var rule_bad:=[]
	for k in a4:
		var says_fall:bool=String(a4[k][1]).contains("正在降温");var r:Array=a4rule[k]
		if says_fall!=(r[1]<r[0]):rule_bad.append(k)
		if String(a4[k][1]).contains("仍在发电") and not (r[2] and r[1]>=r[0]):rule_bad.append(k)
	report["a4_confirm_rule"]=a4rule
	check(a4==want4 and rule_bad.is_empty() and a4rule.g2_running_one_cooler==[65000,69000,true] and snapshot()==before4,"a4_repair_confirm_heat_branches",{"dialogs":a4,"rule":a4rule,"rule_bad":rule_bad,"restored":snapshot()==before4})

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
	# 8. A2: in build mode an occupied cell (hover and click) says how to see it, and a visible
	# 结束建造 button leaves the mode; the mode line keeps its rect throughout.
	for i in range(3):await process_frame
	var idle_rect:Rect2=ui.mode_label.get_global_rect();var idle_btn:bool=ui.end_mode_btn.visible
	before=snapshot();var sel0:int=ui.selected
	ui.choose_build("g1");for i in range(3):await process_frame
	var occ:String=ui.cell_hint(1,3).get("text","")
	ui.activate_cell(1,3);ui.refresh()
	var bm:={"idle_btn":idle_btn,"occupied_hint":occ,"click_flash":ui.flash_text,"btn":[ui.end_mode_btn.visible,ui.end_mode_btn.text],
		"rect_same_in_mode":ui.mode_label.get_global_rect()==idle_rect,"selected_unchanged":ui.selected==sel0,"no_command":snapshot()==before}
	ui.flash_text="";ui.end_mode_btn.pressed.emit();ui.refresh();for i in range(3):await process_frame
	bm["after_button"]=[ui.build_kind,ui.end_mode_btn.visible,ui.mode_label.get_global_rect()==idle_rect]
	select(1,3);ui.start_move();ui.refresh()
	bm["move"]=[ui.end_mode_btn.visible,ui.end_mode_btn.text,ui.cell_hint(3,3).get("text","")]
	ui.cancel_mode()
	check(bm=={"idle_btn":false,"occupied_hint":"B4 · 此格已有设备，结束建造后可查看","click_flash":"B4 · 此格已有设备，结束建造后可查看",
		"btn":[true,"结束建造"],"rect_same_in_mode":true,"selected_unchanged":true,"no_command":true,"after_button":["",false,true],
		"move":[true,"取消移动","D4 · 此格已有设备"]},"build_mode_occupied_and_end_button",bm)
	# 9. A5: with a type chosen and no cell targeted, the mode line gives the price and the first
	# unmet condition; the build button tooltip adds it. Every answer agrees with a dry run of the
	# real rule on all cells (some cell ok <=> no condition shown). Display-only fixtures below
	# are restored from a copy afterwards.
	before=snapshot();var keep:Dictionary=ui.session.state.duplicate(true)
	var pre:={};var agree:=[]
	var probe_kind:=func(k:String,tag:String)->void:
		ui.map.hover_cell=null;root.gui_release_focus()
		ui.block_key="";ui.hint_key="";ui.sig="";ui.choose_build(k);ui.refresh();for i in range(2):await process_frame
		var any_ok:=false
		for y in range(View.rows(0)):
			for x in range(6):any_ok=any_ok or bool(ui.dry({"action":"build","kind":k,"x":x,"y":y}).ok)
		pre[tag]=[ui.mode_label.text,ui.build_btns[k].tooltip_text,ui.mode_label.get_global_rect()==idle_rect]
		if any_ok!=(ui.build_block(k)==""):agree.append(tag)
		ui.cancel_mode()
	await probe_kind.call("g1","g1_ok")
	await probe_kind.call("lab","lab_unexpanded")
	await probe_kind.call("g2","g2_no_tech")
	g().core.coins=0
	await probe_kind.call("g1","g1_no_coins")
	g().core.coins=1000000000
	var nid:=900
	for y in range(View.rows(0)):
		for x in range(4):
			if Base.valid_cell(0,x,y) and at(x,y).is_empty():g().core.fields[0].buildings.append({"id":nid,"kind":"cooler","x":x,"y":y,"heat":0,"durability":300,"paused":false,"damage":"none"});nid+=1
	await probe_kind.call("g1","left_full_unexpanded")
	ui.session.state=keep;ui.block_key="";ui.hint_key="";ui.sig="";ui.refresh()
	var ex_cost:String=ui.cost_text("expand")
	check(pre=={"g1_ok":["建造基础机组（100.00 金币）：选择一个空格 · 右键或 Esc 取消","建造基础机组 · 100.00 金币",true],
		"lab_unexpanded":["建造研究室（150.00 金币）：先扩建场地A，再建研究室 · 右键或 Esc 取消","建造研究室 · 150.00 金币\n暂不可建：先扩建场地A，再建研究室",true],
		"g2_no_tech":["建造高载机组（350.00 金币）：需先研究高载机组科技 · 右键或 Esc 取消","建造高载机组 · 350.00 金币\n暂不可建：需先研究高载机组科技",true],
		"g1_no_coins":["建造基础机组（100.00 金币）：金币不足 · 右键或 Esc 取消","建造基础机组 · 100.00 金币\n暂不可建：金币不足",true],
		"left_full_unexpanded":["建造基础机组（100.00 金币）：需先扩建场地A（%s 金币） · 右键或 Esc 取消"%ex_cost,"建造基础机组 · 100.00 金币\n暂不可建：需先扩建场地A（%s 金币）"%ex_cost,true]}
		and agree.is_empty() and snapshot()==before,"build_bar_price_and_first_unmet",{"pre":pre,"disagree":agree,"restored":snapshot()==before})

	# 10. A5 round 2: the compact column (here 150%, 853x480 logical) keeps type, price and the
	# first unmet condition on one line, without the repeated 建造 or the shortcut tail, and every
	# line fits its label in the label's own font. The line and the end button keep their rects.
	# Same fixtures as 9, restored afterwards; the empty cell is targeted by keyboard focus.
	root.content_scale_factor=1.5;for i in range(4):await process_frame
	ui.relayout();for i in range(3):await process_frame
	var cidle:Rect2=ui.mode_label.get_global_rect();var cbtn:Rect2=ui.end_mode_btn.get_parent().get_global_rect()
	var fit:=func(l:Label)->Array:
		var fw:float=l.get_theme_font("font").get_string_size(l.text,HORIZONTAL_ALIGNMENT_LEFT,-1,l.get_theme_font_size("font_size")).x
		return [l.text,ceilf(fw),l.size.x]
	before=snapshot();keep=ui.session.state.duplicate(true)
	var cpt:={};var cfit:={};var cbad:=[]
	var note_c:=func(tag:String)->void:
		for i in range(2):await process_frame
		var m:Array=fit.call(ui.mode_label);cpt[tag]=m[0];cfit[tag]=[m[1],m[2]]
		if m[1]>m[2] or ui.mode_label.get_global_rect()!=cidle or ui.end_mode_btn.get_parent().get_global_rect()!=cbtn or not ui.end_mode_btn.visible:cbad.append(tag)
	var probe_c:=func(k:String,tag:String)->void:
		ui.map.hover_cell=null;root.gui_release_focus()
		ui.block_key="";ui.hint_key="";ui.sig="";ui.choose_build(k);ui.refresh()
		await note_c.call(tag)
		ui.cancel_mode()
	await probe_c.call("g1","g1_ok")
	await probe_c.call("lab","lab_unexpanded")
	await probe_c.call("g2","g2_no_tech")
	g().core.coins=0
	await probe_c.call("g1","g1_no_coins")
	g().core.coins=1000000000
	nid=900
	for y in range(View.rows(0)):
		for x in range(4):
			if Base.valid_cell(0,x,y) and at(x,y).is_empty():g().core.fields[0].buildings.append({"id":nid,"kind":"cooler","x":x,"y":y,"heat":0,"durability":300,"paused":false,"damage":"none"});nid+=1
	await probe_c.call("g1","left_full_unexpanded")
	ui.session.state=keep;ui.block_key="";ui.hint_key="";ui.sig="";ui.refresh()
	ui.choose_build("g1");ui.map.cell(1,1).grab_focus();ui.refresh()
	await note_c.call("keyboard_empty_cell")
	root.gui_release_focus();ui.map.set_hover(ui.map.cell(1,3),true)
	await note_c.call("hover_occupied_cell")
	ui.map.set_hover(ui.map.cell(1,3),false);ui.cancel_mode()
	select(1,3);var mid:int=ui.selected;ui.start_move();ui.map.set_hover(ui.map.cell(3,3),true);ui.refresh()
	await note_c.call("move_occupied_cell")
	ui.map.set_hover(ui.map.cell(3,3),false);ui.cancel_mode()
	report["compact_150_fit"]=cfit
	check(cpt=={"g1_ok":"基础机组 100.00 金币：选择一个空格","lab_unexpanded":"研究室 150.00 金币：先扩建场地A，再建研究室",
		"g2_no_tech":"高载机组 350.00 金币：需先研究高载机组科技","g1_no_coins":"基础机组 100.00 金币：金币不足",
		"left_full_unexpanded":"基础机组 100.00 金币：需先扩建场地A","keyboard_empty_cell":"B2 · 建造基础机组 100.00 金币",
		"hover_occupied_cell":"B4 · 此格已有设备，结束建造后可查看","move_occupied_cell":"移动 #%d：D4 · 此格已有设备"%mid}
		and cbad.is_empty() and ui.compact and snapshot()==before,"compact_mode_line_fits_150",{"text":cpt,"font_w_label_w":cfit,"bad":cbad,"restored":snapshot()==before})
	root.content_scale_factor=1.0;for i in range(3):await process_frame
	var f:=FileAccess.open(ui.session.store.path_for("p5-d1-report.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify(report,"  ",false));f.close()
	print("P5_D1_RESULT failures=",failures)
	ui.queue_free();await process_frame
	quit(1 if failures>0 else 0)
