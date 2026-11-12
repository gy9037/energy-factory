extends "res://tests/formal/ft08_d3a1_runner.gd"
## D3a2-1b only: real sources/100 real commands, separately labelled adapter/precision cases.
const CashObs = preload("res://src/formal/session/observations.gd")
const CashBig = preload("res://src/formal/session/view_numbers.gd")
const EVENT_KEYS := ["epoch","segment_id","event_serial","publication_id","source","t_begin","t_end","kind","scope","device_id","nonce","amount","unit","cursor"]
var seen_kinds: Dictionary = {}


func _main(out: String) -> void:
	var started := Time.get_ticks_msec()
	record_dir=out.get_base_dir(); cur="CASH setup"
	if not ok("bounded CASH job",job in ["sources","zero","adapter","precision"]): _finish(out,started); return
	if not ok("isolated paths",scratch.is_absolute_path() and screens.is_absolute_path() and screens.begins_with(record_dir+"/")): _finish(out,started); return
	cat=Catalog.load_dir()["catalog"]
	oracle=JSON.parse_string(FileAccess.get_file_as_string(oracle_path))
	if not ok("independent integer oracle",oracle.has("adapter") and oracle.has("add")): _finish(out,started); return
	match job:
		"sources": await cash_sources()
		"zero": await cash_zero()
		"adapter": await cash_adapter()
		"precision": await cash_precision()
	await unmount(); cur="CASH completion"
	eq("bounded job reached end",done,[job])
	_finish(out,started)


func cash_mount(tag: String,w: Dictionary) -> bool:
	var expected_t: int=w["t"]
	if not await d3_mount(tag,w): return false
	if not ok("actual clocks pinned before start",m.session.wall_clock.call()==wall_ms and m.session.mono_clock.call()==mono_us): return false
	await frames(12)
	m.session.frame()
	return ok("real frozen-clock boot stable",m.session.state=="ready" and m.session.world["t"]==expected_t and not m.session.resume_hint and m.session._job_kind=="" and m.session.queued()==0)


func cash_snap() -> Dictionary:
	var s=m.session
	return {"world":s.world.duplicate(true),"view":s.observation_view("F01",1),"F02":s.observation_view("F02"),
		"events":s.cash_events(null,64),"step":s.last_step.duplicate(true),"state":s.state,"checkpoint":s.ckpt_t,
		"probe_log":s.operating.probe_log.duplicate(true),"progress":s.operating.job_progress(),
		"pending":s.pending.duplicate(true),"pending_sidecar":s._obs_pending.duplicate(true),
		"trace":s.request_trace.duplicate(true),"clocks":{"wall":wall_ms,"mono":mono_us,"session_wall":s.wall_clock.call(),"session_mono":s.mono_clock.call()}}


func cash_account() -> void:
	var v: Dictionary=m.session.observation_view("F01")
	var coins: int=int(v["window60"]["opening"]["coins_uC"])
	var rp: int=int(v["window60"]["opening"]["rp_uRP"])
	for scope in CashObs.SCOPES:
		for kind in CashObs.KINDS:
			var amount: int=int(v["window60"]["by_scope"][scope][kind])+int(v["open_cash"]["by_scope"][scope][kind])
			if kind.begins_with("research_"): rp+=amount
			else: coins+=amount
	eq("seven scopes counted exactly once: coins/RP",[str(coins),str(rp)],[m.session.world["coins_uC"],m.session.world["rp_uRP"]])


func cash_shape(e: Dictionary) -> void:
	var keys: Array=e.keys(); keys.sort()
	var expected: Array=EVENT_KEYS.duplicate(); expected.sort()
	eq("CashEvent exact 14 public keys",keys,expected)
	ok("canonical source scope kind amount",e["source"] in ["online","command","recovery"] and e["scope"] in CashObs.SCOPES and e["kind"] in CashObs.KINDS and CashBig.valid(e["amount"]),e)
	eq("unit follows RP vs cash kind",e["unit"],"uRP" if e["kind"].begins_with("research_") else "uC")
	if int(e["amount"])!=0: seen_kinds[e["kind"]]=true


func cash_check(before: Dictionary,expected: Array,raw: Dictionary={}) -> Dictionary:
	var after: Dictionary=cash_snap()
	var cursors: Array=before["events"]["events"].map(func(e): return e["cursor"])
	var added: Array=after["events"]["events"].filter(func(e): return not e["cursor"] in cursors)
	for e in added: cash_shape(e)
	var actual: Array=[]
	for e in added:
		if e["amount"]=="0": continue
		var row := {}
		for k in ["source","scope","kind","amount","unit","device_id","nonce"]: row[k]=e[k]
		actual.append(row)
	var normal := func(x): return x["kind"]+"/"+x["scope"]
	actual.sort_custom(func(a,b): return normal.call(a)<normal.call(b))
	expected.sort_custom(func(a,b): return normal.call(a)<normal.call(b))
	eq("all and only expected nonzero events",actual,expected)
	cash_account()
	d3_save({"before":before,"after":after,"actual_new_events":added,"expected_nonzero":expected,"real_return_or_receipt":raw})
	return after


func ce(kind: String,amount: String,id=null,source_: String="command",scope: String="F01",nonce_=null) -> Dictionary:
	return {"source":source_,"scope":scope,"kind":kind,"amount":amount,"unit":"uRP" if kind.begins_with("research_") else "uC","device_id":id,"nonce":nonce_}


func cash_sources() -> void:
	if not await cash_mount("CASH-income-research-upgrade-build-land",d3_seed()): return
	var before: Dictionary=cash_snap()
	if not await d3_step(): return
	cash_check(before,[ce("sale_income","900000",null,"online"),ce("research_gain","600000",null,"online")],m.session.last_step)
	for row in [["research",["T1-01"],ce("research_spend","-120000000",null,"command","global")],
		["upgrade",[1,0],ce("upgrade","-288000000",1)],
		["build",["F01","C1",9,9,0],ce("build","-50000000",9)],
		["buy_expansion",["F01","F01-E1"],ce("land","-492000000")]]:
		before=cash_snap()
		var reply: Dictionary=d3_submit(row[0],row[1])
		if not ok("real successful source "+row[0],reply["ok"],reply): return
		cash_check(before,[row[2]],reply)
		if row[0] in ["research","buy_expansion"]:
			before=cash_snap()
			var repeat: Dictionary=d3_submit(row[0],row[1])
			ok("repeat refused without a new expense",not repeat["ok"],repeat)
			cash_check(before,[],repeat)
	eq("actual land entitlement",World.field_rec(m.session.world,"F01")["expansions_bought"],["F01-E1"])
	if not await cash_mount("CASH-field-enable",d3_seed("",["T2-00"])): return
	before=cash_snap()
	var enable: Dictionary=d3_submit("enable_field",["F02"])
	if not ok("real activation",enable["ok"],enable): return
	cash_check(before,[ce("field_enable","-2000000000",null,"command","F02")],enable)
	before=cash_snap()
	ok("repeat activation refused",not d3_submit("enable_field",["F02"])["ok"])
	cash_check(before,[])
	for mode in ["normal","thermal","thermal-cancel","automatic","aid"]:
		if not await cash_repair_source(mode): return
	if not await cash_transactions(): return
	var got: Array=seen_kinds.keys(); got.sort()
	var want: Array=CashObs.KINDS.duplicate(); want.sort()
	eq("all 14 actual source kinds have nonzero evidence",got,want)
	done.append("sources")


func cash_repair_source(mode: String) -> bool:
	var w: Dictionary=d3_seed("",["T2-01"] if mode=="automatic" else [])
	var g: Dictionary=World.device(w,1)
	g["status"]="heat_broken" if mode.begins_with("thermal") else "normal_expired"
	g["life_ms"]=0; g["expired_t"]=0
	if mode.begins_with("thermal"): g["heat_mH"]=150000
	if mode=="aid": w["coins_uC"]="10123456"
	if not await cash_mount("CASH-"+mode,w): return false
	if mode=="automatic":
		if not ok("real auto maintenance enable",d3_submit("auto_maint",["F01",true])["ok"]): return false
	var before: Dictionary=cash_snap()
	if mode in ["automatic","aid"]:
		if not await d3_step(): return false
		if mode=="automatic":
			eq("actual automatic repair IDs",m.session.last_step["auto_repairs"],[1])
			eq("automatic is not aid",m.session.last_step["first_aid"],0)
			cash_check(before,[ce("repair_normal","-45000000",1,"online")],m.session.last_step)
		else:
			eq("real aid ID/grant/payment",[m.session.last_step["first_aid"],m.session.last_step["aid_device"],m.session.last_step["aid_grant_uC"],World.device(m.session.world,1)["repair"]["paid_C"]],[1,1,34876544,45])
			ok("aid has actual probe work",not m.session.operating.probe_log.is_empty(),m.session.operating.probe_log)
			cash_check(before,[ce("aid_grant","34876544",1,"online"),ce("aid_repair","-45000000",1,"online")],m.session.last_step)
			eq("exact aid balance zero",m.session.world["coins_uC"],"0")
			eq("aid not counted again as normal repair",m.session.observation_view("F01")["window60"]["by_scope"]["F01"]["repair_normal"],"0")
	else:
		var reply: Dictionary=d3_submit("repair",[1,g["status"]])
		if not ok("real manual repair payment",reply["ok"],reply): return false
		cash_check(before,[ce("repair_thermal" if mode.begins_with("thermal") else "repair_normal","-120000000" if mode.begins_with("thermal") else "-45000000",1)],reply)
	if mode=="thermal-cancel":
		before=cash_snap()
		var cancel: Dictionary=d3_submit("cancel_repair",[1])
		if not ok("actual repair cancellation",cancel["ok"],cancel): return false
		cash_check(before,[],cancel)
		return true
	var fee_kind := "aid_repair" if mode=="aid" else ("repair_thermal" if mode=="thermal" else "repair_normal")
	var fee: String=m.session.observation_view("F01")["window60"]["by_scope"]["F01"][fee_kind]
	if fee=="0": fee=m.session.observation_view("F01")["open_cash"]["by_scope"]["F01"][fee_kind]
	var end_t: int=World.device(m.session.world,1)["repair"]["end_t"]
	var started: Dictionary=cash_snap()
	while m.session.world["t"]<=end_t:
		if not await d3_step(): return false
	eq("actual repair completes",[World.device(m.session.world,1)["status"],World.device(m.session.world,1)["repair"]],["ok",null])
	eq("completion does not charge twice",m.session.observation_view("F01")["window60"]["by_scope"]["F01"][fee_kind],fee)
	if mode=="aid": eq("aid grant stays a single payment",m.session.observation_view("F01")["window60"]["by_scope"]["F01"]["aid_grant"],"34876544")
	cash_account()
	d3_save({"started":started,"completion":cash_snap(),"end_t":end_t,"fee_kind":fee_kind,"fee_once":fee})
	return true


func cash_items(w: Dictionary,drop: int) -> Array:
	var items: Array=[]
	for d in w["devices"]:
		if d["field"]=="F01" and d["id"]!=drop: items.append({"kind":d["kind"],"x":d["x"],"y":d["y"],"rot":d["rot"]})
	return items


func cash_transactions() -> bool:
	var w: Dictionary=d3_add(d3_seed(),"C1",9,9)
	if not await cash_mount("CASH-layout-gross",w): return false
	var items: Array=cash_items(m.session.world,9)
	items.append({"kind":"R1","x":9,"y":9,"rot":0})
	var quote: Dictionary=m.session.layout_quote("F01",items)
	if not ok("legal actual mixed quote",quote["ok"],quote): return false
	eq("fixed JSON R1 price corrects plan example",[int(oracle["R1_fixed_purchase_C"]),quote["buy_C"],quote["refund_C"]],[140,140,5])
	eq("one real sell and one buy",quote["lines"].filter(func(x): return x["op"]!="keep").map(func(x): return x["op"]).count("sell"),1)
	d3_bind("layout-issue")
	var issue: Dictionary=m.session.layout_issue_nonce("F01",items,quote["quote_key"])
	if not ok("actual layout nonce",issue["ok"],issue): return false
	var before: Dictionary=cash_snap()
	d3_bind("layout-cancel")
	ok("actual layout cancel",m.session.layout_drop_nonce(issue["nonce"])["ok"])
	cash_check(before,[])
	d3_bind("layout-reissue")
	issue=m.session.layout_issue_nonce("F01",items,quote["quote_key"])
	if not ok("actual reissue",issue["ok"]): return false
	before=cash_snap(); d3_bind("layout-apply")
	var result: Dictionary=m.session.layout_apply("F01",issue["nonce"],quote["quote_key"])
	if not ok("real mixed layout applies",result["ok"],result): return false
	cash_check(before,[ce("layout_buy","-140000000",null,"command","F01",issue["nonce"]),ce("layout_refund","5000000",null,"command","F01",issue["nonce"])],{"quote":quote,"issue":issue,"apply":result})
	before=cash_snap(); d3_bind("layout-replay")
	var replay: Dictionary=m.session.layout_apply("F01",issue["nonce"],quote["quote_key"])
	ok("actual trusted replay",replay["ok"],replay)
	cash_check(before,[],replay)
	w=d3_add(d3_seed("",["T2-00"]),"S1",2,6)
	if not await cash_mount("CASH-independent-sale",w): return false
	var sale: Dictionary=m.session.sell_quote("F01",9)
	if not ok("actual S1 quote",sale["ok"],sale): return false
	d3_bind("sale-issue")
	issue=m.session.sell_issue_nonce("F01",9,sale["quote"]["quote_key"])
	if not ok("actual independent nonce",issue["ok"]): return false
	before=cash_snap(); d3_bind("sale-cancel")
	ok("actual single cancel",m.session.sell_drop_nonce(issue["nonce"])["ok"])
	cash_check(before,[])
	d3_bind("sale-reissue")
	issue=m.session.sell_issue_nonce("F01",9,sale["quote"]["quote_key"])
	if not ok("actual independent reissue",issue["ok"]): return false
	before=cash_snap(); d3_bind("sale-apply")
	result=m.session.sell_apply("F01",9,issue["nonce"],sale["quote"]["quote_key"])
	if not ok("real independent S1 sale",result["ok"],result): return false
	cash_check(before,[ce("single_sale_refund","30000000",9,"command","F01",issue["nonce"])],{"quote":sale,"issue":issue,"apply":result})
	before=cash_snap(); d3_bind("sale-replay")
	replay=m.session.sell_apply("F01",9,issue["nonce"],sale["quote"]["quote_key"])
	ok("actual independent replay",replay["ok"],replay)
	cash_check(before,[],replay)
	return true


func cash_zero() -> void:
	var w: Dictionary=d3_seed("",["T1-01"])
	World.device(w,1)["life_ms"]=1000 # real expiry makes the following tick a real save attempt
	if not await cash_mount("CASH-Z-100",w): return
	var before: Dictionary=cash_snap(); var rows: Array=[]
	for i in 100:
		var cmd := "move"; var args: Array=[]
		if i==0: cmd="build"; args=["F01","C1",9,9,0]
		elif i==1: cmd="upgrade"; args=[1,0]
		else:
			var d: Dictionary=World.device(m.session.world,2)
			args=[2,d["x"],d["y"],d["rot"],9 if i%2==0 else 3,8 if i%2==0 else 3,0]
		var reply: Dictionary=d3_submit(cmd,args)
		if not ok("successful zero-tick command "+str(i+1),reply["ok"],reply): return
		var v: Dictionary=m.session.observation_view("F01")
		eq("zero-tick T/n/publication",[m.session.world["t"],v["window60"]["n"],v["publication_id"]],[0,0,i+1])
		cash_account()
		rows.append({"i":i+1,"cmd":cmd,"args":args,"return":reply,"view":v})
	var paid: Dictionary=cash_snap()
	eq("100 actual commits",paid["world"]["seq"],before["world"]["seq"]+100)
	eq("two real expenses immediate",[paid["view"]["open_cash"]["by_scope"]["F01"]["build"],paid["view"]["open_cash"]["by_scope"]["F01"]["upgrade"]],["-50000000","-288000000"])
	m.session.store.fault={"write":true}
	wall_ms+=1000; mono_us+=1000000; m.session.frame()
	var pumps := 0
	while m.session._job_kind!="" and m.session.state=="ready" and pumps<10000: await process_frame; pumps+=1
	var failed: Dictionary=cash_snap()
	if not ok("actual expiry save fails",m.session.state=="halted",failed): return
	eq("failed tick retains all published zero-tick cash",failed["view"]["open_cash"],paid["view"]["open_cash"])
	eq("failed tick not an online sample",[failed["world"]["t"],failed["view"]["window60"]["n"]],[0,0])
	m.session.store.fault={}; d3_bind("cash-one-retry")
	var retry_: Dictionary=m.session.retry()
	if not ok("actual pending retry publishes",retry_["ok"],retry_): return
	var after: Dictionary=cash_snap()
	eq("one real tick closed once after success",[after["world"]["t"],after["view"]["window60"]["n"]],[1,1])
	eq("open fees folded once",[after["view"]["window60"]["by_scope"]["F01"]["build"],after["view"]["window60"]["by_scope"]["F01"]["upgrade"],after["view"]["open_cash"]["by_scope"]["F01"]["build"]],["-50000000","-288000000","0"])
	cash_account()
	d3_save({"before":before,"successful_commands":rows,"paid":paid,"failed_tick":failed,"retry_return":retry_,"after":after})
	done.append("zero")


func cash_adapter() -> void:
	if not await cash_mount("CASH-A-neutral-observer",d3_seed()): return
	# Standalone adapter only: two legal empty worlds alternate balances, no Session command.
	var a: Dictionary=World.new_world(cat,wall_ms); a["coins_uC"]="0"
	var b: Dictionary=a.duplicate(true); b["coins_uC"]=oracle["adapter"]["amount"]
	ok("adapter low world legal",World.validate(cat,a).is_empty())
	ok("adapter high world legal",World.validate(cat,b).is_empty())
	var obs=CashObs.new(); obs.reset(a)
	var stream := FileAccess.open(record_dir.path_join("adapter-10000.jsonl"),FileAccess.WRITE)
	var previous: Dictionary=a
	for i in 10000:
		var positive: bool=i%2==0
		var next: Dictionary=b if positive else a
		var amount: String=oracle["adapter"]["amount"] if positive else "-"+str(oracle["adapter"]["amount"])
		var kind := "sale_income" if positive else "build"
		var p: Dictionary=obs._packet(CashObs.balance(previous),next,[CashObs._event(kind,"F01",amount)],"command",0,0)
		if not ok("legal adapter packet "+str(i+1),p["valid"],p): stream.close(); return
		obs.accept(p,next)
		if not ok("adapter publication no gap "+str(i+1),obs.publication_id==i+1 and obs.event_serial==i+1 and obs.gap.is_empty() and obs.buckets.is_empty()): stream.close(); return
		stream.store_line(JSON.stringify({"i":i+1,"serial":p["serial"],"publication_id":obs.publication_id,"kind":kind,"amount":amount,"opening":p["opening"],"closing":p["closing"],"valid":p["valid"]},"",false))
		previous=next
	stream.close()
	var v: Dictionary=obs.view(cat,m.session.eco,a,"ready",0,"F01",0)
	eq("independent Python gross exceeds int64",[v["open_cash"]["by_scope"]["F01"]["sale_income"],v["open_cash"]["by_scope"]["F01"]["build"]],[oracle["adapter"]["gross"],oracle["adapter"]["negative_gross"]])
	eq("zero net legal balance no fabricated tick",[v["world_t"],v["window60"]["n"],v["open_cash"]["current"]["coins_uC"]],[0,0,"0"])
	eq("bounded classifications and detail ring",[v["open_cash"]["by_scope"].size(),obs.events.size(),obs.clipped],[7,256,true])
	for scope in CashObs.SCOPES: eq("fixed 14 classification slots "+scope,v["open_cash"]["by_scope"][scope].size(),14)
	d3_save({"scope":"standalone adapter, NOT 10000 Session commands","low_world":a,"high_world":b,"view":v,"events":obs.cash_events(null,64),"packet_rows":10000,"gap":obs.gap,"stream":"adapter-10000.jsonl"})
	done.append("adapter")


func cash_precision() -> void:
	if not await cash_mount("CASH-P-neutral-observer",d3_seed()): return
	for row in oracle["add"]: eq("independent signed addition "+row["a"]+"/"+row["b"],CashBig.add(row["a"],row["b"]),row["out"])
	for row in oracle["divide"]: eq("independent truncated division",CashBig.divide(row["a"],int(row["n"])),row["out"])
	for invalid in ["-0","00","01","+1","1.0","1e3"," 1","","-","9".repeat(65),1,true,null]: ok("reject noncanonical integer "+str(invalid),not CashBig.valid(invalid))
	var w: Dictionary=World.new_world(cat,wall_ms); w["coins_uC"]="0"
	var obs=CashObs.new(); obs.reset(w)
	for i in 300:
		var next: Dictionary=w.duplicate(true); next["coins_uC"]=str(1000000 if i%2==0 else 0)
		var p: Dictionary=obs._packet(CashObs.balance(w),next,[CashObs._event("sale_income" if i%2==0 else "build","F01","1000000" if i%2==0 else "-1000000")],"command",0,0)
		if not ok("real adapter pagination packet",p["valid"]): return
		obs.accept(p,next); w=next
	var pages: Array=[]; var ids: Array=[]; var cursor_=null
	for i in 4:
		var page: Dictionary=obs.cash_events(cursor_,64)
		eq("four full 64-item pages",page["events"].size(),64)
		for e in page["events"]:
			var identity: int=int(e["cursor"].split(":")[1]); ids.append(identity)
			cash_shape(e)
		pages.append(page); cursor_=page["next_cursor"]
	eq("256 records strictly descending without overlap/gaps",ids,oracle["pagination_ids"].map(func(x): return int(x)))
	eq("fourth page ends retained ring",cursor_,null)
	eq("clipping disclosed, totals not clipped",[obs.clipped,obs.open_cash["F01"]["sale_income"],obs.open_cash["F01"]["build"]],[true,"150000000","-150000000"])
	eq("limit one",obs.cash_events(null,1)["events"].size(),1)
	for limit in [0,65,true,"64",null]: eq("bad limit rejected",d3_codes(obs.cash_events(null,limit)),["BAD_LIMIT"])
	for cursor_bad in ["bad",true,obs.epoch+":01",obs.epoch+":0",obs.epoch+":-1"]: eq("bad cursor rejected",d3_codes(obs.cash_events(cursor_bad,64)),["BAD_CURSOR"])
	eq("evicted cursor explicit",d3_codes(obs.cash_events(obs.epoch+":1",64)),["CURSOR_EXPIRED"])
	var old_epoch: String=obs.epoch
	var totals: Dictionary=obs.open_cash.duplicate(true)
	obs.reset(w)
	eq("prior epoch cursor explicit",d3_codes(obs.cash_events(old_epoch+":300",64)),["CURSOR_EXPIRED"])
	var overflow: Array=[]
	# Synthetic balanced 64-digit sidecars only; these are NOT legal world transactions.
	for amount in ["9".repeat(64),"1"]:
		var packet: Dictionary=obs._packet(CashObs.balance(w),w,[CashObs._event("sale_income","F01",amount),CashObs._event("build","F01","-"+amount)],"command",0,0)
		ok("synthetic balanced numeric-boundary packet",packet["valid"])
		obs.accept(packet,w)
		overflow.append({"packet":packet,"view":obs.view(cat,m.session.eco,w,"ready",0,"F01",0)})
	eq("controlled 65th digit becomes gap",overflow[1]["view"]["completeness"]["status"],"gap")
	eq("overflow does not put 64 digits in world",w["coins_uC"],"0")
	var bad_packets: Array=[]
	for es in [[{"kind":"unknown","scope":"F01","amount":"0"}],[{"kind":"build","scope":"unknown","amount":"0"}],[{"kind":"build","scope":"F01","amount":0}],[{"kind":"build","scope":"F01","amount":"-0"}]]:
		var bad: Dictionary=obs._packet(CashObs.balance(w),w,es,"command",0,0)
		eq("invalid adapter scope/kind/amount not accepted as complete",bad["valid"],false)
		bad_packets.append(bad)
	d3_save({"scope":"integer units / standalone adapter pagination / synthetic overflow; not legal 64-digit world balances","oracle":oracle,"pages":pages,"retained_totals":totals,"overflow":overflow,"invalid_packets":bad_packets,"world":w})
	done.append("precision")
