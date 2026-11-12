extends "res://tests/formal/ft08_d1_runner.gd"
## D-C02 only. Real saved fixtures, real Session commands/steps, unchanged observer gates.
var d2_out := ""
var d2_cases: Array = []
var d2_checkpoint_serial := 0


func _main(out: String) -> void:
	var start := Time.get_ticks_msec()
	cur="D2 setup"; d2_out=out.get_base_dir()
	if not ok("bounded D2 job",job in ["protocol","queue"]): _finish(out,start); return
	if not ok("absolute private paths",scratch.is_absolute_path() and screens.is_absolute_path() and screens.begins_with(d2_out+"/")): _finish(out,start); return
	var loaded: Dictionary=Catalog.load_dir()
	if not ok("fixed catalog",loaded["ok"]): _finish(out,start); return
	cat=loaded["catalog"]
	DirAccess.make_dir_recursive_absolute(screens)
	if job=="protocol":
		await d2_zero_positive()
		for change in ["related","same-field-remote","other-field"]: await d2_structure(change)
		for level in [0,1]: await d2_level(level)
		for kind in ["normal","thermal"]:
			for change in ["start","cancel","complete"]: await d2_repair(kind,change)
		for kind in ["S2","S3"]: await d2_storage(kind)
		for kind in ["S1","G1"]: await d2_control(kind)
	else: await d2_queue_success()
	await unmount()
	cur="D2 completion"
	eq("all bounded D2 cases reached end",d2_cases.size(),16 if job=="protocol" else 1)
	_finish(out,start)


func d2_bind(event: String,origin: String="calibration") -> void:
	m.session.observe_event(nav_case,nav_case+"/"+event,origin)


func d2_base(kind: String="S1",stock: int=0) -> Dictionary:
	wall_ms=WorldStore._now_ms()
	var w: Dictionary=display_world(0)
	w["researched"]=MakeSave.closure(cat,cat.node_order)
	w["coins_uC"]="100000000000"
	var built: Dictionary=Cmd.build(cat,w,"F01",kind,2,6,0)
	if not ok("real fixture build "+kind,built["ok"],built["reasons"]): return {}
	w=built["world"]
	World.device(w,w["next_device_id"]-1)["stock_mE"]=stock
	World.device(w,1)["gen_on"]=false
	return w


func d2_place(w: Dictionary,fid: String,kind: String) -> Dictionary:
	for y in cat.fields[fid]["h"]:
		for x in cat.fields[fid]["w"]:
			if Cmd.placement_reasons(cat,w,fid,kind,x,y,0).is_empty():
				var r: Dictionary=Cmd.build(cat,w,fid,kind,x,y,0)
				if ok("legal extra fixture "+kind,r["ok"],r["reasons"]): return r["world"]
	ok("fixture placement found "+kind,false)
	return {}


func d2_other_field(w: Dictionary) -> Dictionary:
	var r: Dictionary=Cmd.enable_field(cat,w,"F02")
	if not ok("real fixture enables F02",r["ok"],r["reasons"]): return {}
	w=r["world"]
	r=Cmd.build(cat,w,"F02","C1",2,5,0)
	if not ok("real fixture F02 cooler",r["ok"],r["reasons"]): return {}
	return r["world"]


func d2_mount(label: String,w: Dictionary) -> bool:
	cur=label; nav_case=label
	if w.is_empty(): return ok("nonempty fixture",false)
	if not await mount_world(label,w): return false
	d2_bind("ready","setup")
	return true


func d2_disk() -> Dictionary:
	var d := {}
	for name in DirAccess.get_files_at(m.session.store.root):
		if name.begins_with("world-"): d[name]=FileAccess.get_sha256(m.session.store.root.path_join(name))
	return d


func d2_snapshot(id: int) -> Dictionary:
	var s=m.session; var p=m.information
	var q: Dictionary=s.sell_quote("F01",id)
	var frozen = null
	if not p._sale.is_empty() and s.layout_issued.has(p._sale["nonce"]):
		frozen=Layout.quote(cat,s.eco,s.world,s.layout_issued[p._sale["nonce"]]["intent"])
	return {"world":s.world.duplicate(true),"I":s.layout_issued.duplicate(true),"pending":s.pending.duplicate(true),
		"layout_pending":s.layout_pending.duplicate(true),"queue":s._queue.duplicate(true),"queue_id":s._queue_id,
		"state":s.state,"job":s._job_kind,"progress":s.operating.job_progress(),"candidate_t":s._job_w.get("t"),
		"view":s.observation_view("F01",id),"events":s.cash_events(null,64),"quote":q,
		"key_doc":Layout.key_doc(cat,s.world,q["quote"]) if q["quote"]!=null and q["quote"]["ok"] else null,
		"frozen_intent_quote":frozen,"frozen_key_doc":Layout.key_doc(cat,s.world,frozen) if frozen!=null and frozen["ok"] else null,
		"disk":d2_disk(),"trace":s.request_trace.size(),"page_visible":p.visible,
		"sale":p._sale.duplicate(true),"confirmation_visible":p._built and p.confirmation.visible,
		"text":p.confirmation.info.text if p._built else "","message":p.message.text if p._built else ""}


func d2_record(data: Dictionary) -> void:
	data["case"]=cur
	d2_cases.append(data)
	var f := FileAccess.open(d2_out.path_join("d2-case-records.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify(d2_cases," ",false)); f.close()


func d2_checkpoint(label: String,id: int) -> void:
	d2_checkpoint_serial+=1
	var f := FileAccess.open(d2_out.path_join("progress-%03d-%s.json" % [d2_checkpoint_serial,label]),FileAccess.WRITE)
	f.store_string(JSON.stringify({"case":cur,"state":d2_snapshot(id)}," ",false)); f.close()


func d2_submit(cmd: String,args: Array) -> bool:
	d2_bind("command-"+cmd)
	var r: Dictionary=m.session.submit(cmd,args)
	return ok("real Session "+cmd,r["ok"],r["reasons"])


func d2_open_sale(id: int) -> Dictionary:
	var selected_row: Dictionary=World.device(m.session.world,id)
	if not ok("selected target exists before choose",not selected_row.is_empty() and selected_row.has("kind") and selected_row["field"]=="F01",selected_row):
		d2_checkpoint("missing-target",id); return {}
	d2_bind("open-sale","setup")
	m._open_information("devices"); m.information.choose_device(id)
	if not await settle("devices",m.session.world["t"]): return {}
	m.information.open_sale()
	if not ok("real independent confirmation",m.information.confirmation.visible and not m.information._sale.is_empty()): return {}
	await frames(3)
	return m.information._sale.duplicate(true)


func d2_wait_live(stock: int) -> bool:
	var deadline: int=Time.get_ticks_msec()+5000
	while Time.get_ticks_msec()<deadline:
		if m.information.confirmation.info.text.contains("当前实际库存 %d mE" % stock): return true
		await process_frame
	return ok("natural confirmation refresh",false,m.information.confirmation.info.text)


func d2_ui_apply(id: int) -> Dictionary:
	await _nav_to_control(m.information.confirmation.ok_btn)
	return d2_sync_apply(id)


## No await: a real queued acceptance must be captured before the next natural frame.
func d2_sync_apply(id: int) -> Dictionary:
	var before: Dictionary=d2_snapshot(id)
	var offset: int=m.session.request_trace.size()
	d2_bind("apply","ui")
	for pressed in [true,false]:
		var ev := InputEventKey.new(); ev.keycode=KEY_ENTER; ev.physical_keycode=KEY_ENTER; ev.pressed=pressed
		sv.push_input(ev,true)
	eq("actual one UI sale root",_nav_roots(offset),["sell_apply"])
	var summary: Dictionary={}
	for row in m.session.request_trace.slice(offset):
		if row["phase"]=="exit" and row["depth"]==0 and row["method"]=="sell_apply": summary=row["result_summary"].duplicate(true)
	ok("actual UI return observed",not summary.is_empty())
	return {"before":before,"after":d2_snapshot(id),"summary":summary,"trace_begin":offset,"trace_end":m.session.request_trace.size()}


func d2_reject(it: Dictionary) -> Dictionary:
	var step: Dictionary=await d2_ui_apply(it["device_id"])
	if not eq("old confirmation requires explicit reconfirm",step["summary"].get("reason_codes"),["NEEDS_RECONFIRM"]):
		d2_checkpoint("unexpected-old-confirmation-result",it["device_id"]); return {}
	for key in ["world","pending","layout_pending","events","disk"]: eq("refusal unchanged "+key,step["after"][key],step["before"][key])
	eq("refusal no observation publication",step["after"]["view"]["publication_id"],step["before"]["view"]["publication_id"])
	ok("old I ended",not m.session.layout_issued.has(it["nonce"]))
	ok("old confirmation ended",m.information._sale.is_empty() and not m.information.confirmation.visible)
	ok("explicit next action shown",m.information.message.text.contains("再次点击出售"),m.information.message.text)
	return step


func d2_refund(d: Dictionary) -> int:
	if cat.kinds[d["kind"]]["role"]!="generator": return int(d["paid_C"])/10
	if d["status"]!="ok": return 0
	return int(d["paid_C"])*int(d["life_ms"])/(10*int(cat.kinds[d["kind"]]["life_running_s"])*1000)


func d2_assert_sale(before: Dictionary,after: Dictionary,it: Dictionary,summary: Dictionary) -> void:
	var id: int=it["device_id"]
	var amount: int=d2_refund(World.device(before["world"],id))
	ok("real fresh sale success",summary.get("ok")==true and summary.get("replayed")==false,summary)
	var receipt: Dictionary={}
	for r in after["world"]["layout_txn_log"]:
		if r["nonce"]==it["nonce"]: receipt=r
	if not ok("one persistent receipt found",not receipt.is_empty()): return
	eq("receipt fixed target",receipt["result"]["sold"],[id])
	eq("receipt no move",receipt["result"]["moved"],[]); eq("receipt no buy",receipt["result"]["bought"],[])
	eq("receipt original qk",receipt["quote_key"],it["quote_key"])
	eq("receipt original field",receipt["field"],it["field"])
	eq("receipt exact net",receipt["result"]["net_C"],str(-amount))
	var expected: Dictionary=before["world"].duplicate(true)
	expected["devices"]=expected["devices"].filter(func(d): return d["id"]!=id)
	expected["coins_uC"]=str(World.coins_uC(expected)+amount*1000000)
	World.field_rec(expected,it["field"])["field_rev"]+=1
	expected["layout_txn_log"].append(receipt.duplicate(true))
	while expected["layout_txn_log"].size()>32: expected["layout_txn_log"].pop_front()
	expected["seq"]=before["world"]["seq"]+1
	eq("exact candidate preserves every other column",after["world"],expected)
	var old_cursors: Array=before["events"]["events"].map(func(e): return e["cursor"])
	var added: Array=after["events"]["events"].filter(func(e): return not e["cursor"] in old_cursors)
	eq("exactly one actual cash event including zero",added.size(),1)
	if added.size()==1:
		var e: Dictionary=added[0]
		for pair in [["kind","single_sale_refund"],["amount",str(amount*1000000)],["unit","uC"],["device_id",id],["nonce",it["nonce"]],["scope",it["field"]],["source","command"]]: eq("cash identity "+pair[0],e[pair[0]],pair[1])
	eq("no layout refund double count",after["view"]["open_cash"]["by_scope"]["F01"]["layout_refund"],before["view"]["open_cash"]["by_scope"]["F01"]["layout_refund"])
	eq("one sale publication",after["view"]["publication_id"],before["view"]["publication_id"]+1)


func d2_sale(it: Dictionary) -> Dictionary:
	var step: Dictionary=await d2_ui_apply(it["device_id"])
	d2_assert_sale(step["before"],step["after"],it,step["summary"])
	ok("UI clears accepted confirmation",m.information._sale.is_empty() and not m.information.confirmation.visible)
	return step


func d2_zero_positive() -> void:
	var w: Dictionary=d2_base()
	for i in 3: w=d2_place(w,"F01","G1")
	World.device(w,1)["gen_on"]=true
	if not await d2_mount("D2-ZP",w): return
	var id := 9
	var it: Dictionary=await d2_open_sale(id)
	if it.is_empty(): return
	var issued := d2_snapshot(id)
	var frozen_picture := await shot(cur+"-zero")
	m.session._online_tick()
	var current_stock: int=World.device(m.session.world,id)["stock_mE"]
	if not ok("real step charges zero target",current_stock>0,current_stock): return
	var view: Dictionary=m.session.observation_view("F01")
	ok("real surplus and charge",int(view["latest_step"]["metrics"]["ch"])>0)
	await d2_wait_live(current_stock)
	eq("frozen summary stays zero",m.information._sale["summary"],it["summary"])
	ok("zero snapshot and positive real stock separated",m.information.confirmation.info.text.contains("冻结库存快照 0 mE"))
	var changed := d2_snapshot(id)
	ok("zero classification changes qk",changed["quote"]["quote"]["quote_key"]!=it["quote_key"])
	var charged_picture := await shot(cur+"-charged-old-confirmation")
	var refused := await d2_reject(it)
	if refused.is_empty(): return
	var next: Dictionary=await d2_open_sale(id)
	if next.is_empty(): return
	eq("new snapshot shows actual positive",next["summary"]["stock_snapshot_mE"],str(current_stock))
	var sale: Dictionary=await d2_sale(next)
	d2_record({"issued":issued,"changed":changed,"refused":refused,"new_confirmation":next,"sale":sale,"screens":[frozen_picture,charged_picture]})


func d2_structure(change: String) -> void:
	var w: Dictionary=d2_base()
	var target := 9; var other := 0
	if change=="other-field":
		w=d2_other_field(w); other=w["next_device_id"]-1
	else:
		var xy := Vector2i(3,2) if change=="related" else Vector2i(8,8)
		var built: Dictionary=Cmd.build(cat,w,"F01","C1",xy.x,xy.y,0)
		if not ok("structural fixture build",built["ok"],built["reasons"]): return
		w=built["world"]; other=w["next_device_id"]-1
		if change=="related": target=2
	if not await d2_mount("D2-S-"+change,w): return
	var it: Dictionary=await d2_open_sale(target)
	if it.is_empty(): return
	var issued := d2_snapshot(target)
	var d: Dictionary=World.device(m.session.world,other)
	var to := Vector2i(3,6) if change=="related" else (Vector2i(8,9) if change=="same-field-remote" else Vector2i(3,5))
	if not d2_submit("move",[other,d["x"],d["y"],d["rot"],to.x,to.y,0]): return
	var changed := d2_snapshot(target)
	var flow: Dictionary={}
	if change=="other-field":
		eq("other field qk stable",changed["quote"]["quote"]["quote_key"],it["quote_key"])
		flow=await d2_sale(it)
	else:
		ok("full-field identity changes",changed["quote"]["quote"]["quote_key"]!=it["quote_key"])
		if change=="related": ok("related cooling risk changes",changed["quote"]["quote"]["risks"]!=it["summary"]["risks"])
		flow["refused"]=await d2_reject(it)
		if flow["refused"].is_empty(): return
		var next: Dictionary=await d2_open_sale(target)
		if next.is_empty(): return
		flow["new_confirmation"]=next; flow["sale"]=await d2_sale(next)
	d2_record({"issued":issued,"changed":changed,"target":target,"other":other,"flow":flow})


func d2_level(from_level: int) -> void:
	var w: Dictionary=d2_base()
	if from_level==1: w=Cmd.upgrade(cat,w,9,0)["world"]
	if not await d2_mount("D2-L-"+str(from_level),w): return
	var it: Dictionary=await d2_open_sale(9)
	if it.is_empty(): return
	var issued := d2_snapshot(9)
	if not d2_submit("upgrade",[9,from_level]): return
	var changed := d2_snapshot(9)
	eq("upgrade footprint unchanged",changed["quote"]["target_summary"]["cells"],it["summary"]["cells"])
	eq("target level advanced",World.device(m.session.world,9)["level"],from_level+1)
	ok("level changes qk",changed["quote"]["quote"]["quote_key"]!=it["quote_key"])
	var refused := await d2_reject(it)
	if refused.is_empty(): return
	var next: Dictionary=await d2_open_sale(9)
	if next.is_empty(): return
	eq("new level snapshot",next["summary"]["level"],from_level+1)
	eq("upgrades not refunded",next["summary"]["refund_C"],30)
	d2_record({"issued":issued,"changed":changed,"refused":refused,"new_confirmation":next,"sale":await d2_sale(next)})


func d2_repair(kind: String,change: String) -> void:
	var w: Dictionary=d2_base()
	var d: Dictionary=World.device(w,1)
	d["status"]="normal_expired" if kind=="normal" else "heat_broken"
	if kind=="normal": d["life_ms"]=0; d["expired_t"]=0
	else: d["heat_mH"]=World.HEAT_MAX_MH
	if change!="start": w=Cmd.repair(cat,w,1,d["status"])["world"]
	if not await d2_mount("D2-R-"+kind+"-"+change,w): return
	var it: Dictionary=await d2_open_sale(1)
	if it.is_empty(): return
	var issued := d2_snapshot(1)
	if change=="start":
		if not d2_submit("repair",[1,World.device(m.session.world,1)["status"]]): return
	elif change=="cancel":
		if not d2_submit("cancel_repair",[1]): return
	else:
		var end_t: int=World.device(m.session.world,1)["repair"]["end_t"]
		# Tick finishes repairs at tick-start k>=end_t, then publishes k+1.
		while m.session.world["t"]<=end_t and m.session.state=="ready": m.session._online_tick()
		d2_checkpoint("repair-completion-boundary",1)
		if not eq("actual end_t tick published",m.session.world["t"],end_t+1): return
		eq("real repair completed at end",World.device(m.session.world,1)["status"],"ok")
		eq("real repair object cleared",World.device(m.session.world,1)["repair"],null)
	var changed := d2_snapshot(1)
	ok("repair identity changes qk",changed["quote"]["quote"]["quote_key"]!=it["quote_key"])
	var refused := await d2_reject(it)
	if refused.is_empty(): return
	var next: Dictionary=await d2_open_sale(1)
	if next.is_empty(): return
	if change!="complete": eq("broken target refund excludes paid repair",next["summary"]["refund_C"],0)
	else: ok("repaired actual life refund positive",next["summary"]["refund_C"]>0)
	d2_record({"issued":issued,"changed":changed,"refused":refused,"new_confirmation":next,"sale":await d2_sale(next)})


func d2_storage(kind: String) -> void:
	var w: Dictionary=d2_base(kind,123456 if kind=="S2" else 234567)
	if not await d2_mount("D2-ST-"+kind,w): return
	var it: Dictionary=await d2_open_sale(9)
	if it.is_empty(): return
	var before := d2_snapshot(9)
	eq("actual storage kind",it["summary"]["kind"],kind)
	eq("actual four-cell footprint",it["summary"]["cells"].size(),4)
	eq("fixed storage refund",it["summary"]["refund_C"],240 if kind=="S2" else 320)
	ok("precise stock unit and discard visible",m.information.confirmation.info.text.contains(str(World.device(m.session.world,9)["stock_mE"])+" mE") and m.information.confirmation.info.text.contains("执行时"))
	var picture := await shot(cur+"-confirmation")
	d2_record({"issued":before,"confirmation":it,"screenshot":picture,"sale":await d2_sale(it)})


func d2_control(kind: String) -> void:
	var w: Dictionary=d2_other_field(d2_base("S1",500000))
	if kind=="G1": World.device(w,1)["gen_on"]=true
	if not await d2_mount("D2-CTRL-"+kind,w): return
	var target: int=9 if kind=="S1" else 1
	var it: Dictionary=await d2_open_sale(target)
	if it.is_empty(): return
	var issued := d2_snapshot(target)
	if not d2_submit("upgrade",[w["next_device_id"]-1,0]): return
	m.session._online_tick()
	var changed := d2_snapshot(target)
	ok("real balance changed",changed["world"]["coins_uC"]!=issued["world"]["coins_uC"])
	if kind=="S1":
		var st: int=World.device(m.session.world,target)["stock_mE"]
		ok("real nonzero stock changed without crossing zero",st>0 and st!=500000)
	else:
		ok("real normal wear",World.device(m.session.world,target)["life_ms"]<World.device(issued["world"],target)["life_ms"] and World.device(m.session.world,target)["status"]=="ok")
	eq("excluded live values keep original qk",changed["quote"]["quote"]["quote_key"],it["quote_key"])
	eq("frozen summary remains original",m.information._sale["summary"],it["summary"])
	d2_record({"issued":issued,"changed":changed,"sale":await d2_sale(it)})


func d2_queue_fixture() -> Dictionary:
	var w: Dictionary=d2_base()
	if w.is_empty(): return {}
	w=Cmd.field_switch(cat,w,"F01","paused",true)["world"]
	var enabled: Dictionary=Cmd.enable_field(cat,w,"F02")
	if not ok("QS legal F02 activation",enabled["ok"],enabled["reasons"]): return {}
	w=enabled["world"]
	var reference: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(Catalog.DEFAULT_DIR.path_join("reference-cases.json")))
	for row in reference["bootstrap_F01"]:
		# Translate the existing legal chain into F02's initial rectangle (y+2).
		var r: Dictionary=Cmd.build(cat,w,"F02",row["kind"],int(row["anchor"][0]),int(row["anchor"][1])+2,int(row["rotation"]))
		if not ok("QS real F02 build "+row["kind"],r["ok"],r["reasons"]): return {}
		w=r["world"]
	for d in w["devices"]:
		if d["field"]=="F02" and d["kind"]=="G1":
			d["status"]="normal_expired"; d["life_ms"]=0; d["expired_t"]=0
	# Explicit legal zero-balance late-tech fixture; not natural-route evidence.
	w["coins_uC"]="0"
	return w


func d2_fixed_nonce() -> PackedByteArray:
	return PackedByteArray([1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16])


func d2_key_now(code: Key,event: String) -> void:
	d2_bind(event,"ui")
	for pressed in [true,false]:
		var e := InputEventKey.new(); e.keycode=code; e.physical_keycode=code; e.pressed=pressed
		sv.push_input(e,true)


func d2_normal_events(s) -> Array:
	var rows: Array=[]
	for e in s.cash_events(null,64)["events"]:
		var row := {}
		for k in ["source","t_begin","t_end","kind","scope","device_id","nonce","amount","unit"]: row[k]=e[k]
		rows.append(row)
	return rows


func d2_queue_success() -> void:
	var w: Dictionary=d2_queue_fixture()
	if not await d2_mount("D2-QS-QC",w): return
	var seed: Dictionary=m.session.world.duplicate(true)
	m.session.nonce_bytes=d2_fixed_nonce
	# Genuine keyboard entry/ID selection/independent-sale action, before advancing clocks.
	await open_page(3)
	if not await settle("devices",0): return
	if not await tab_to(m.information.device_buttons[9]): return
	await ui_key(KEY_ENTER)
	if not await settle("devices",0): return
	if not await tab_to(m.information.device_actions["sell"]): return
	await ui_key(KEY_ENTER)
	if not ok("QS keyboard opens real independent confirmation",m.information.confirmation.visible and not m.information._sale.is_empty()): return
	await _nav_to_control(m.information.confirmation.ok_btn)
	var it: Dictionary=m.information._sale.duplicate(true)
	var issued: Dictionary=d2_snapshot(9)
	var initial_picture := await shot("QS-real-confirmation")
	var boundary := {"snapshot":{}}
	var s=m.session
	# Read-only publication probe: capture trusted tick completion, with original queue still held.
	var callback: Callable=func():
		if boundary["snapshot"].is_empty() and s._job_kind=="" and s._queue.size()==1 and s.world["t"]==1:
			boundary["snapshot"]=d2_snapshot(9)
	s.changed.connect(callback)
	s.budget_us=0
	var before_job: Dictionary=d2_snapshot(9)
	wall_ms+=1000; mono_us+=1000000
	s.frame()
	var active: Dictionary=d2_snapshot(9)
	d2_checkpoint("QS-real-active-job",9)
	if not ok("QS real online job spans frames",s._job_kind=="online" and active["progress"].get("phase","") in ["probe","forecast"],active["progress"]):
		s.changed.disconnect(callback); return
	var accepted: Dictionary=d2_sync_apply(9)
	var queue_id=accepted["summary"].get("queued")
	if not ok("QS actual integer QUEUED",typeof(queue_id)==TYPE_INT and accepted["summary"]["reason_codes"]==["QUEUED"] and s._queue.size()==1,accepted["summary"]):
		s.changed.disconnect(callback); return
	eq("QS exactly one queue id",s._queue_id,before_job["queue_id"]+1)
	var baseline: Dictionary=s.observe_existing_queue(nav_case)
	var accepted_identity: Dictionary=s._queue[0].duplicate(true)
	ok("QS confirmation auto-cleared",m.information._sale.is_empty() and not m.information.confirmation.visible)
	var close_offset: int=s.request_trace.size()
	d2_key_now(KEY_ESCAPE,"close-page-after-queued")
	eq("QC actual closing UI root count zero",_nav_roots(close_offset),[])
	ok("QC actual page closes",not m.information.visible)
	var closed: Dictionary=d2_snapshot(9)
	var pumps := 0
	while (s._job_kind!="" or not s._queue.is_empty()) and pumps<10000:
		await process_frame; pumps+=1
	s.changed.disconnect(callback)
	if not ok("QS natural frames complete job and queue",s._job_kind=="" and s._queue.is_empty() and pumps>0,pumps): return
	var before: Dictionary=boundary["snapshot"]
	if not ok("QS true post-tick pre-drain boundary captured",not before.is_empty()): return
	eq("QS live qk still equals confirmed",before["quote"]["quote"]["quote_key"],it["quote_key"])
	var frozen_quote: Dictionary=Layout.quote(cat,s.eco,before["world"],before["I"][it["nonce"]]["intent"])
	eq("QS original frozen intent still same qk",frozen_quote["quote_key"],it["quote_key"])
	var changed_lines: Array=frozen_quote["lines"].filter(func(l): return l["op"]!="keep")
	ok("QS frozen intent still single target",changed_lines.size()==1 and changed_lines[0]["op"]=="sell" and changed_lines[0]["id"]==9)
	var roots: Array=[]; var returns: Array=[]
	for row in s.request_trace.slice(close_offset):
		if row["phase"]=="entry" and row["depth"]==0 and row["origin"]=="queue": roots.append(row)
		if row["phase"]=="drain_return": returns.append(row)
	if not ok("QS one natural independent drain",roots.size()==1 and returns.size()==1): return
	var root_: Dictionary=roots[0]
	ok("QS accepted-root identity preserved",root_["root_id"]!=root_["accepted_root_id"] and root_["accepted_root_id"]!=null and root_["queue_id"]==queue_id and root_["method"]=="layout_apply")
	eq("QS original nonce at drain",root_["args_summary"]["nonce"],it["nonce"])
	eq("QS original qk at drain",root_["args_summary"]["quote_key"],it["quote_key"])
	eq("QS original target at drain",returns[0]["drain"]["identity"]["device_id"],9)
	var after: Dictionary=d2_snapshot(9)
	d2_assert_sale(before,after,it,returns[0]["result_summary"])
	eq("QC no new UI root across close and drain",_nav_roots(close_offset),[])
	eq("QC close never adds queue ids",s._queue_id,queue_id)
	var completed_picture := await shot("QS-completed-while-page-closed")
	var world_after: Dictionary=s.world.duplicate(true)
	var events_after: Array=d2_normal_events(s)
	# The real source entry retains focus after closing; Enter reopens read-only details.
	ok("QC source entry focus returned",sv.gui_get_focus_owner()==m.information_buttons["devices"])
	await ui_key(KEY_ENTER)
	if not await settle("devices",1): return
	ok("QC removed ID not reselected",m.information.device_id==0 and not m.information.device_buttons.has(9))
	await ui_key(KEY_ESCAPE)
	eq("QC reopen/close no world change",s.world,world_after)
	eq("QC reopen/close no cash event",d2_normal_events(s),events_after)
	eq("QC no new UI requests through reopen/close",_nav_roots(close_offset),[])
	var replay_before: Dictionary=d2_snapshot(9)
	d2_bind("explicit-replay-control")
	var replay: Dictionary=s.sell_apply("F01",9,it["nonce"],it["quote_key"])
	ok("QC removed target legal receipt replay",replay["ok"] and replay["replayed"],replay)
	eq("QC replay same persistent receipt",replay["receipt"],s.world["layout_txn_log"].back())
	var replay_after: Dictionary=d2_snapshot(9)
	for key in ["world","events","disk"]: eq("QC replay unchanged "+key,replay_after[key],replay_before[key])
	eq("QC replay no observation publication",replay_after["view"]["publication_id"],replay_before["view"]["publication_id"])
	var reference: Dictionary=d2_default_queue(seed)
	if not ok("default comparison produced actual result",reference.has("world") and reference.has("result")): return
	eq("QS genuine default final world matches",reference["world"],world_after)
	eq("QS default same execution boundary",reference["before"],before["world"])
	eq("QS default same real cash events except epoch/cursor",reference["events"],events_after)
	eq("QS default same real return",s._result_summary(reference["result"]),returns[0]["result_summary"])
	d2_record({"seed":seed,"issued":issued,"before_job":before_job,"active_job":active,"accepted":accepted,
		"queue_identity":accepted_identity,"close_baseline":baseline,"closed":closed,"pumps":pumps,"execution_before":before,"execution_after":after,
		"queue_roots":roots,"drain_returns":returns,"replay":replay,"replay_before":replay_before,"replay_after":replay_after,
		"default":reference,"screens":[initial_picture,completed_picture]})


func d2_default_queue(seed: Dictionary) -> Dictionary:
	var dir := fresh("D2-QS-default"); DirAccess.make_dir_recursive_absolute(dir)
	ok("default legal same seed",World.validate(cat,seed).is_empty())
	var store_=WorldStore.new(cat,dir); store_.open()
	var saved: Dictionary=store_.commit(seed); store_.close()
	if not ok("default real initial save",saved["ok"]): return {}
	var s=RealSession.new()
	var clock := {"wall":int(seed["wall_consumed_ms"]),"mono":0}
	s.wall_clock=func(): return clock["wall"]
	s.mono_clock=func(): return clock["mono"]
	s.nonce_bytes=d2_fixed_nonce
	s.start(PackedStringArray(["--verification-dir="+dir]))
	ok("default is exact unobserved Session",s.get_script()==RealSession and s.state=="ready")
	var q: Dictionary=s.sell_quote("F01",9)
	var it: Dictionary=s.sell_issue_nonce("F01",9,q["quote"]["quote_key"])
	if not ok("default real issue",it["ok"],it["reasons"]): s.shutdown(); return {}
	var boundary := {"world":{}}
	var callback: Callable=func():
		if boundary["world"].is_empty() and s._job_kind=="" and s._queue.size()==1 and s.world["t"]==1: boundary["world"]=s.world.duplicate(true)
	s.changed.connect(callback)
	s.budget_us=0; clock["wall"]+=1000; clock["mono"]+=1000000
	s.frame()
	ok("default same real multi-frame job",s._job_kind=="online")
	var accept: Dictionary=s.sell_apply("F01",9,it["nonce"],q["quote"]["quote_key"])
	if not ok("default genuine QUEUED",accept.has("queued")): s.changed.disconnect(callback); s.shutdown(); return {}
	var pumps := 0
	while (s._job_kind!="" or not s._queue.is_empty()) and pumps<10000: s.frame(); pumps+=1
	s.changed.disconnect(callback)
	ok("default naturally completes",s._job_kind=="" and s._queue.is_empty() and pumps>0,pumps)
	var actual: Dictionary={}
	for r in s._queue_results:
		if r["id"]==accept["queued"]: actual=r["result"].duplicate(true)
	ok("default actual fresh sale succeeds",actual.get("ok")==true and actual.get("replayed")==false,actual)
	var data := {"actual_script":s.get_script().resource_path,"before":boundary["world"],"world":s.world.duplicate(true),"result":actual,
		"accepted":accept,"pumps":pumps,"events":d2_normal_events(s)}
	s.shutdown()
	return data
