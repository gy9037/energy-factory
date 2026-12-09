extends "res://tests/formal/ft08_observation_runner.gd"
## FT08 independent sale: actual Session/Layout/store; explicit later-tech storage fixtures.
const Sale = preload("res://src/formal/model/single_sale.gd")


func _initialize() -> void:
	var out := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out=a.substr(6)
		if a.begins_with("--scratch="): scratch=a.substr(10)
	var t0 := Time.get_ticks_msec()
	if not scratch.is_absolute_path(): ok("absolute scratch",false); _finish(out,t0); return
	cat=Catalog.load_dir()["catalog"]; eco=Econ.load_dir()["eco"]
	stock_and_replay()
	cross_zero()
	sale_faults()
	sale_queue_and_guards()
	amount_limits()
	window_and_generic_receipt()
	_finish(out,t0)


func storage_world(stock: int) -> Dictionary:
	var w := activation_world()
	w=Commands.build(cat,w,"F01","S1",2,6,0)["world"]
	World.device(w,w["next_device_id"]-1)["stock_mE"]=stock
	World.device(w,1)["gen_on"]=false
	ok("explicit legal storage fixture",World.validate(cat,w).is_empty(),World.validate(cat,w))
	return w


func issue(s,id: int) -> Dictionary:
	var q: Dictionary=s.sell_quote("F01",id)
	if not ok("single quote",q["ok"],q["reasons"]): return {"ok":false,"nonce":null,"quote":null}
	var r: Dictionary=s.sell_issue_nonce("F01",id,q["quote"]["quote_key"])
	ok("single issue",r["ok"],r["reasons"])
	return r


func same_others(before: Dictionary,after: Dictionary,id: int,label: String) -> void:
	eq(label+" every other device column",after["devices"],before["devices"].filter(func(d): return d["id"]!=id))
	for k in ["rp_uRP","researched","next_device_id","round_index","t","first_aid_used","bankrupt"]: eq(label+" kept "+k,after[k],before[k])
	for fr in before["fields"]:
		var want: Dictionary=fr.duplicate(true)
		if fr["id"]=="F01": want["field_rev"]+=1
		eq(label+" field "+fr["id"],World.field_rec(after,fr["id"]),want)


func stock_and_replay() -> void:
	begin("sale-positive-stock-and-L")
	var dir := seed_dir("sale-stock",storage_world(500000))
	var s=open(dir)
	var id: int=s.world["next_device_id"]-1
	for bad in [str(id),true,0,-1,1.5]: eq("strict ID "+str(bad),codes(s.sell_quote("F01",bad)["reasons"]),["BAD_DEVICE_ID"])
	var q: Dictionary=s.sell_quote("F01",id)
	eq("canonical stock",q["stock_current_mE"],"500000")
	var confirmed: Dictionary=issue(s,id)
	var frozen: Dictionary=confirmed["target_summary"].duplicate(true)
	s._online_tick()
	q=s.sell_quote("F01",id)
	ok("actual nonzero changed",q["stock_current_mE"]!="500000" and q["stock_current_mE"]!="0",q)
	eq("nonzero to nonzero qk stable",q["quote"]["quote_key"],confirmed["quote"]["quote_key"])
	eq("frozen snapshot unchanged",confirmed["target_summary"],frozen)
	confirmed["target_summary"]["anchor"]["x"]=999
	eq("caller summary cannot mutate I",s.layout_issued[confirmed["nonce"]]["single_sale"]["target_summary"],frozen)
	var before: Dictionary=s.world.duplicate(true)
	var r: Dictionary=s.sell_apply("F01",id,confirmed["nonce"],confirmed["quote"]["quote_key"])
	ok("sale succeeds",r["ok"],r["reasons"])
	same_others(before,s.world,id,"positive sale")
	eq("stock-bearing target removed",World.device(s.world,id),{})
	eq("exact actual refund",World.coins_uC(s.world),World.coins_uC(before)+q["quote"]["refund_C"]*U)
	eq("single category only",s.observation_view("F01")["open_cash"]["by_scope"]["F01"]["single_sale_refund"],Big.micro(q["quote"]["refund_C"]))
	eq("no layout refund double count",s.observation_view("F01")["open_cash"]["by_scope"]["F01"]["layout_refund"],"0")
	assert_account(s,"single sale")
	var disk := gens_bytes(dir)
	var pub: int=s.observations.publication_id
	for state_ in ["ready","recovering","readonly","bankrupt","halted"]:
		s._to(state_,"legal replay gate")
		var replay: Dictionary=s.sell_apply("F01",id,confirmed["nonce"],confirmed["quote"]["quote_key"])
		ok(state_+" removed target legal replay",replay["ok"] and replay["replayed"])
		eq(state_+" exact receipt",replay["receipt"],r["receipt"])
	eq("replay no save",gens_bytes(dir),disk)
	eq("replay no publication",s.observations.publication_id,pub)
	eq("wrong ID receipt conflict",codes(s.sell_apply("F01",1,confirmed["nonce"],confirmed["quote"]["quote_key"])["reasons"]),["NONCE_CONFLICT"])
	eq("wrong field receipt conflict",codes(s.sell_apply("F02",id,confirmed["nonce"],confirmed["quote"]["quote_key"])["reasons"]),["NONCE_CONFLICT"])
	s._to("ready","return")
	ok("new round keeps L",s.new_round()["ok"])
	var reset_balance: String=s.world["coins_uC"]
	ok("old round receipt replay",s.sell_apply("F01",id,confirmed["nonce"],confirmed["quote"]["quote_key"])["replayed"])
	eq("new round not refunded again",s.world["coins_uC"],reset_balance)
	crash(s)
	s=open(dir)
	ok("restart removed target receipt replay",s.sell_apply("F01",id,confirmed["nonce"],confirmed["quote"]["quote_key"])["replayed"])
	crash(s)


func cross_zero() -> void:
	begin("sale-stock-cross-zero")
	for stock in [0,100]:
		var s=open(seed_dir("sale-cross-"+str(stock),storage_world(stock)))
		var id: int=s.world["next_device_id"]-1
		var it := issue(s,id)
		if stock==100:
			s._online_tick()
			eq("real discharge reaches zero",s.sell_quote("F01",id)["stock_current_mE"],"0")
			var before: Dictionary=s.world.duplicate(true)
			eq("cross zero reconfirm",codes(s.sell_apply("F01",id,it["nonce"],it["quote"]["quote_key"])["reasons"]),["NEEDS_RECONFIRM"])
			eq("reconfirm no world change",s.world,before)
			ok("old I ended",not s.layout_issued.has(it["nonce"]))
			it=issue(s,id)
		ok("zero storage sells",s.sell_apply("F01",id,it["nonce"],it["quote"]["quote_key"])["ok"])
		crash(s)


func sale_faults() -> void:
	for fault in [{"write":true},{"readback":true},{"rename":"absent"}]:
		begin("sale-save-fault-"+str(fault))
		var dir := seed_dir("sale-fault-"+str(results.size()),storage_world(321))
		var s=open(dir)
		var id: int=s.world["next_device_id"]-1
		var it := issue(s,id)
		var before: Dictionary=s.world.duplicate(true)
		var pub: int=s.observations.publication_id
		s.store.fault=fault
		eq("save refused",codes(s.sell_apply("F01",id,it["nonce"],it["quote"]["quote_key"])["reasons"]),["SAVE_FAILED"])
		eq("old world unchanged",s.world,before)
		eq("no cash publication",s.observations.publication_id,pub)
		var pending_: Dictionary=s.pending.duplicate(true)
		var serial: int=s._obs_pending["serial"]
		eq("pending cannot cancel",codes(s.sell_drop_nonce(it["nonce"])["reasons"]),["PENDING_TXN"])
		ok("retry still fails",not s.retry()["ok"])
		eq("payload same",s.pending,pending_)
		eq("serial same",s._obs_pending["serial"],serial)
		s.store.fault={}; ok("retry saved",s.retry()["ok"])
		same_others(before,s.world,id,"retry")
		eq("published once",s.observations.publication_id,pub+1)
		assert_account(s,"retry sale")
		crash(s); s=open(dir)
		ok("reopen receipt no re-execution",s.sell_apply("F01",id,it["nonce"],it["quote"]["quote_key"])["replayed"])
		crash(s)


func sale_queue_and_guards() -> void:
	begin("sale-shared-queue")
	var s=open(seed_dir("sale-queue",storage_world(500000)))
	var id: int=s.world["next_device_id"]-1
	var it := issue(s,id)
	s._begin_online()
	var q1: Dictionary=s.sell_apply("F01",id,it["nonce"],it["quote"]["quote_key"])
	var q2: Dictionary=s.sell_apply("F01",id,it["nonce"],it["quote"]["quote_key"])
	eq("queue integer IDs",[q1.get("queued"),q2.get("queued")],[1,2])
	eq("queue not cancel",codes(s.sell_drop_nonce(it["nonce"])["reasons"]),["QUEUED"])
	s._online_done(s.operating.advance(Session.FAR_US))
	var before: Dictionary=s.world.duplicate(true)
	s.frame(); s.frame()
	var rs: Array=s.take_command_results()
	eq("both queue notifications",rs.size(),2)
	ok("first actual sale",rs[0]["result"]["ok"] and not rs[0]["result"]["replayed"])
	ok("duplicate replay",rs[1]["result"]["replayed"])
	same_others(before,s.world,id,"queued")
	var sales: Array=s.cash_events(null,64)["events"].filter(func(e): return e["kind"]=="single_sale_refund")
	eq("one cash event for duplicate queue",sales.size(),1)
	crash(s)
	begin("sale-shared-guards")
	s=open(seed_dir("sale-guards",storage_world(0)))
	id=s.world["next_device_id"]-1; it=issue(s,id)
	var n: String=it["nonce"]
	var wrong_items: Array=Sale.items(s.world,"F01",id).slice(1)
	var wrong: Dictionary=s.layout_quote("F01",wrong_items)
	s.layout_issued[n]["intent"]["items"]=wrong_items
	s.layout_issued[n]["quote_key"]=wrong["quote_key"]
	var unchanged: Dictionary=s.world.duplicate(true)
	eq("generic shared apply rejects two-target shape",codes(s.layout_apply("F01",n,wrong["quote_key"])["reasons"]),["SINGLE_SALE_MISMATCH"])
	eq("guard no changes",s.world,unchanged)
	crash(s)


func amount_limits() -> void:
	for overflow in [false,true]:
		begin("sale-int64-"+str(overflow))
		var w := storage_world(0)
		var id: int=w["next_device_id"]-1
		var fee: int=Layout.refund_C(cat,World.device(w,id))["C"]
		w["coins_uC"]=str(Dec.INT64_MAX-fee*U+(1 if overflow else 0))
		var s=open(seed_dir("sale-limit-"+str(overflow),w))
		var q: Dictionary=s.sell_quote("F01",id)
		var issued: Dictionary=s.sell_issue_nonce("F01",id,q["quote"]["quote_key"])
		ok("nonce issuance has no funding gate",issued["ok"],issued["reasons"])
		var before: Dictionary=s.world.duplicate(true)
		var r: Dictionary=s.sell_apply("F01",id,issued["nonce"],q["quote"]["quote_key"])
		if overflow:
			eq("overflow rejected",codes(r["reasons"]),["AMOUNT_RANGE"])
			eq("overflow no changes",s.world,before)
		else:
			ok("exact int64 max allowed",r["ok"],r["reasons"])
			eq("no clipping",s.world["coins_uC"],str(Dec.INT64_MAX))
		crash(s)


func window_and_generic_receipt() -> void:
	begin("sale-L-window-and-generic")
	var fixture := storage_world(0)
	fixture["coins_uC"]="100000000000"
	var s=open(seed_dir("sale-L-window",fixture))
	var id: int=s.world["next_device_id"]-1
	var q: Dictionary=s.layout_quote("F01",Sale.items(s.world,"F01",id))
	var old: Dictionary=s.layout_issue_nonce("F01",q["items"],q["quote_key"])
	ok("generic same-shape original apply",s.layout_apply("F01",old["nonce"],q["quote_key"])["ok"])
	ok("generic old receipt readable via single wrapper",s.sell_apply("F01",id,old["nonce"],q["quote_key"])["replayed"])
	for i in 32:
		var built: Dictionary=s.submit("build",["F01","S1",2,6,0])
		if not ok("window build",built["ok"],built["reasons"]): crash(s); return
		var target: int=s.world["next_device_id"]-1
		var issued: Dictionary=issue(s,target)
		ok("window sale",s.sell_apply("F01",target,issued["nonce"],issued["quote"]["quote_key"])["ok"])
	eq("L bounded32",s.world["layout_txn_log"].size(),32)
	eq("evicted receipt no invented replay",codes(s.sell_apply("F01",id,old["nonce"],q["quote_key"])["reasons"]),["NONCE_UNKNOWN"])
	assert_account(s,"L clipping")
	crash(s)
