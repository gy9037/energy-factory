extends "res://tests/formal/ft08_d1_runner.gd"
## D3a-1 only. Real saved fixtures/Session frames; hand integer expectations, no observation oracle.
const D3Flow = preload("res://src/formal/model/flow.gd")
var records: Array = []
var record_dir := ""
var d3_serial := 0


func _main(out: String) -> void:
	var started := Time.get_ticks_msec()
	record_dir=out.get_base_dir(); cur="D3a1 setup"
	if not ok("bounded functional job",job in ["net","opp","id","heat","tech","win"]): _finish(out,started); return
	if not ok("isolated paths",scratch.is_absolute_path() and screens.is_absolute_path() and screens.begins_with(record_dir+"/")): _finish(out,started); return
	var loaded: Dictionary=Catalog.load_dir()
	if not ok("fixed content",loaded["ok"]): _finish(out,started); return
	cat=loaded["catalog"]; wall_ms=WorldStore._now_ms()
	DirAccess.make_dir_recursive_absolute(screens)
	match job:
		"net": await d3_net()
		"opp": await d3_opp()
		"id": await d3_id()
		"heat": await d3_heat()
		"tech": await d3_tech()
		"win": await d3_win()
	await unmount()
	cur="D3a1 completion"
	eq("job reached end",done,[job])
	_finish(out,started)


func d3_save(data: Dictionary) -> void:
	data["case"]=cur; records.append(data)
	var f := FileAccess.open(record_dir.path_join("cases.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify(records," ",false)); f.close()


func d3_bind(event: String) -> void:
	d3_serial+=1
	m.session.observe_event(nav_case,"D3a1/%d/%s" % [d3_serial,event],"calibration")


func d3_codes(r: Dictionary) -> Array:
	return r["reasons"].map(func(x): return x["code"])


func d3_seed(skip: String="",nodes: Array=[]) -> Dictionary:
	wall_ms=WorldStore._now_ms()
	var w: Dictionary=World.new_world(cat,wall_ms)
	w["researched"]=MakeSave.closure(cat,nodes)
	w["coins_uC"]="100000000000"; w["rp_uRP"]="100000000000"
	var rc: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(Catalog.DEFAULT_DIR.path_join("reference-cases.json")))
	for row in rc["bootstrap_F01"]:
		if row["kind"]==skip: continue
		var built: Dictionary=Cmd.build(cat,w,"F01",row["kind"],int(row["anchor"][0]),int(row["anchor"][1]),int(row["rotation"]))
		if not ok("legal fixture build "+row["kind"],built["ok"],built["reasons"]): return {}
		w=built["world"]
	w=Cmd.set_priority(w,"F01","research")["world"] if World.field_rec(w,"F01")["priority"]!="research" else w
	return w


func d3_add(w: Dictionary,kind: String,x: int=-1,y: int=-1) -> Dictionary:
	if w.is_empty(): return {}
	if x<0:
		for yy in cat.fields["F01"]["h"]:
			for xx in cat.fields["F01"]["w"]:
				if Cmd.placement_reasons(cat,w,"F01",kind,xx,yy,0).is_empty():
					return d3_add(w,kind,xx,yy)
		ok("free fixture cells for "+kind,false); return {}
	var built: Dictionary=Cmd.build(cat,w,"F01",kind,x,y,0)
	if not ok("legal extra "+kind,built["ok"],built["reasons"]): return {}
	return built["world"]


func d3_mount(tag: String,w: Dictionary) -> bool:
	cur=tag; nav_case=tag
	if not ok("nonempty seed",not w.is_empty()): return false
	if not await mount_world(tag,w): return false
	d3_bind("boot-ready")
	return true


func d3_snap() -> Dictionary:
	return {"world":m.session.world.duplicate(true),"checkpoint":m.session.ckpt_t,
		"step":m.session.last_step.duplicate(true),"view":m.session.observation_view("F01"),
		"events":m.session.cash_events(null,64),"state":m.session.state,"trace":m.session.request_trace.size()}


func d3_submit(cmd: String,args: Array) -> Dictionary:
	d3_bind(cmd)
	return m.session.submit(cmd,args)


func d3_step() -> bool:
	var t: int=m.session.world["t"]
	wall_ms+=1000; mono_us+=1000000
	m.session.frame()
	var pumps := 0
	while m.session.world["t"]==t and m.session.state=="ready" and pumps<10000:
		await process_frame; pumps+=1
	if not ok("real Session frame published one tick",m.session.world["t"]==t+1,{"state":m.session.state,"pumps":pumps}): return false
	eq("real report interval",m.session.last_step["t"],t)
	return true


func d3_flow_checks(f: Dictionary) -> void:
	var o: Dictionary=f["out"]; var g: Dictionary=f["in"]
	eq("integer energy conservation",o["p0"]+o["gas"]+o["dis"],o["sold"]+o["research"]+o["ch"]+o["waste"])
	var sold := 0; var income := 0
	for c in 3:
		sold+=o["class_sold"][c]; income+=o["class_sold"][c]*g["price_mC"][c]
	eq("class delivery adds to field",sold,o["sold"])
	eq("historical integer price income",income,o["income_uC"])
	var stock_before := 0; var stock_after := 0
	for i in g["s_ids"].size():
		stock_before+=g["s_stock"][i]
		stock_after+=World.device(m.session.world,g["s_ids"][i])["stock_mE"]
	eq("stock difference equals charge minus discharge",stock_after-stock_before,o["ch"]-o["dis"])
	var v: Dictionary=m.session.observation_view("F01")
	var a: Dictionary=v["latest_step"]["metrics"]
	for k in ["p0","gas","dis","sold","research","ch","waste","waste_up","income_uC","rp_uRP"]:
		eq("published actual "+k,a[k],str(o[k]))
	eq("sample is previous step",v["latest_step"]["t_begin"],m.session.world["t"]-1)


func d3_page(page_: String,id: int=0) -> Dictionary:
	d3_bind("page-read")
	m._open_information(page_)
	if page_=="devices": m.information.choose_device(id)
	if not await settle(page_,m.session.world["t"]): return {}
	return {"page":page_,"device_id":id,"source_t":m.session.world["t"],
		"text":m.information.operations_text.text if page_=="operations" else m.information.device_detail.text,
		"geometry":m.information.operations_text.get_global_rect() if page_=="operations" else m.information.device_detail.get_global_rect()}


func d3_net() -> void:
	for missing in ["","N1","N2","N3","N4","U1"]:
		var w: Dictionary=d3_seed(missing)
		if not await d3_mount("NET-missing-"+missing,w): return
		var before: Dictionary=d3_snap()
		if not await d3_step(): return
		var f: Dictionary=m.session.last_step["fields"][0]; var o: Dictionary=f["out"]
		var expected: Array=[24000,18000,6000,0,900000,600000] if missing=="" else ([24000,0,6000,18000,0,600000] if missing=="U1" else [24000,0,0,24000,0,0])
		eq("hand reference p0/sold/research/waste/income/RP",[o["p0"],o["sold"],o["research"],o["waste"],o["income_uC"],o["rp_uRP"]],expected)
		eq("all four network stages required",o["connected"],missing in ["","U1"])
		d3_flow_checks(f)
		var page_: Dictionary=await d3_page("operations")
		ok("actual explanation is multi-cause comparison",page_["text"].contains("能力／请求比较可同时成立"))
		if missing=="N1": ok("actual missing network explanation",page_["text"].contains("缺少网络段"))
		if missing=="":
			var r: Dictionary=d3_submit("priority",["F01","sale"])
			if not ok("real sale priority switch",r["ok"]): return
			if not await d3_step(): return
			eq("sale priority hand result",[m.session.last_step["income_uC"],m.session.last_step["rp_uRP"]],[1200000,0])
		d3_save({"before":before,"after":d3_snap(),"first_report":f,"expected":expected,"page":page_})
	for variant in ["upstream","distribution","storage-charge","storage-discharge"]:
		var storage: bool=variant.begins_with("storage")
		var w: Dictionary=d3_seed("",["T2-00"] if storage else ["T1-01"])
		if variant!="storage-discharge":
			for i in 3: w=d3_add(w,"G1")
			# One U1 services only 60 E; two are required to expose the 66 E demand cap.
			w=d3_add(w,"U1")
		if storage:
			w=d3_add(w,"S1")
			World.device(w,w["next_device_id"]-1)["stock_mE"]=100000 if variant.ends_with("discharge") else 0
		elif variant=="distribution":
			for d in w["devices"].duplicate(true):
				if d["kind"] in ["N1","N2","N3"]:
					var up: Dictionary=Cmd.upgrade(cat,w,d["id"],0)
					if not ok("legal upstream upgrade",up["ok"]): return
					w=up["world"]
			for i in 2: w=d3_add(w,"R1")
		if not await d3_mount("NET-"+variant,w): return
		if not await d3_step(): return
		var f: Dictionary=m.session.last_step["fields"][0]; var o: Dictionary=f["out"]
		if variant=="upstream": eq("hand upstream cap",[o["p0"],o["c_up"],o["waste_up"],o["sold"],o["research"],o["waste"]],[96000,80000,16000,66000,6000,24000])
		elif variant=="distribution": eq("hand distribution cap",[o["c_up"],o["c_dist"],o["sold"],o["research"],o["waste"]],[112000,80000,62000,18000,16000])
		elif variant=="storage-charge": eq("hand real charge",[o["ch"],o["dis"],o["sold"],o["research"]],[12000,0,66000,6000])
		else: eq("hand real discharge",[o["ch"],o["dis"],o["sold"],o["research"]],[0,12000,30000,6000])
		d3_flow_checks(f); d3_save({"after":d3_snap(),"page":await d3_page("operations")})
	done.append("net")


func d3_opp() -> void:
	# Explicit Flow input-vector counterexample, not a purported fixed-JSON World publication.
	var g: Dictionary=D3Flow.blank("F01",1,"research",[50,60,70],[5000,0,0])
	g["net"]=[80000,80000,80000,80000]; g["net_n"]=[1,1,1,1]
	g["gen_ids"]=[1]; g["gen_out"]=[24000]; g["cu_ids"]=[[2],[],[]]; g["cu_w"]=[[60000],[],[]]
	g["r_ids"]=[3]; g["r_load"]=[6000]; g["r_eff"]=[100]
	var with_r: Dictionary=D3Flow.route(g)
	var no_r: Dictionary=g.duplicate(true); no_r["r_ids"]=[]; no_r["r_load"]=[]; no_r["r_eff"]=[]
	var without: Dictionary=D3Flow.route(no_r)
	cur="OPP-vector-24-5-6"
	eq("hand opportunity counterexample",[with_r["sold"],with_r["research"],with_r["waste"]],[5000,6000,13000])
	eq("without research still demand capped",[without["sold"],without["waste"],without["income_uC"]],[5000,19000,250000])
	d3_save({"scope":"model input vector only; no world publication or changed JSON","input":g,"with_research":with_r,"without_research":without})
	# Real fixed-JSON low-demand case: 96 E supply, 66 E resident request, 6 E research.
	var w: Dictionary=d3_seed()
	for i in 3: w=d3_add(w,"G1")
	w=d3_add(w,"U1")
	if not await d3_mount("OPP-real-fixed-JSON",w): return
	if not await d3_step(): return
	var first: Dictionary=d3_snap()
	eq("real research uses otherwise wasted energy",[first["step"]["fields"][0]["out"]["sold"],first["step"]["fields"][0]["out"]["research"]],[66000,6000])
	var p: Dictionary=await d3_page("operations")
	ok("no invented lost income label",not p["text"].contains("损失收入") and not p["text"].contains("少赚"))
	var picture: Dictionary=await shot("OPP-actual-page")
	var rid := 0
	for d in m.session.world["devices"]:
		if d["kind"]=="R1": rid=d["id"]
	var q: Dictionary=m.session.sell_quote("F01",rid)
	d3_bind("remove-research-control")
	var issue: Dictionary=m.session.sell_issue_nonce("F01",rid,q["quote"]["quote_key"])
	if not ok("real research-device sale issue",issue["ok"]): return
	var sold: Dictionary=m.session.sell_apply("F01",rid,issue["nonce"],q["quote"]["quote_key"])
	if not ok("real research-device removal",sold["ok"]): return
	if not await d3_step(): return
	var second: Dictionary=d3_snap()
	eq("no extra sales after removing research",[second["step"]["fields"][0]["out"]["sold"],second["step"]["fields"][0]["out"]["income_uC"]],[66000,3300000])
	d3_save({"before_removal":first,"after_removal":second,"page":p,"screen":picture})
	done.append("opp")


func d3_id_world() -> Dictionary:
	wall_ms=WorldStore._now_ms()
	var w: Dictionary=World.new_world(cat,wall_ms)
	w["researched"]=MakeSave.closure(cat,["T3-00"]); w["coins_uC"]="100000000000"; w["rp_uRP"]="100000000000"
	for row in [["G1",2,2],["G1",3,3],["C1",2,3],["C1",3,2]]: w=d3_add(w,row[0],row[1],row[2])
	World.device(w,1)["heat_mH"]=5000; World.device(w,2)["heat_mH"]=5000
	for k in ["N1","N2","N3","N4","N1","U1","U2","R1","R2","S1","S1"]: w=d3_add(w,k)
	var si := 0
	for d in w["devices"]:
		if d["kind"]=="S1": d["stock_mE"]=1234 if si==0 else 56789; si+=1
	w=Cmd.set_priority(w,"F01","research")["world"]
	return w


func d3_id() -> void:
	if not await d3_mount("ID-mixed-actual",d3_id_world()): return
	if not await d3_step(): return
	var f: Dictionary=m.session.last_step["fields"][0]; var o: Dictionary=f["out"]
	d3_flow_checks(f)
	eq("hand mixed total flow",[o["p0"],o["dis"],o["research"],o["sold"],o["rp_uRP"]],[48000,13234,30000,31234,4200000])
	var sum_sold := 0; var sum_rp := 0; var sum_r := 0; var sum_ch := 0; var sum_dis := 0; var sum_g := 0; var sum_used := 0; var sum_cooled := 0
	var rows: Array=[]; var roles := {}
	for d in m.session.world["devices"]:
		var v: Dictionary=m.session.observation_view("F01",d["id"])
		var a: Dictionary=v["latest_step"]["selected_actual"]
		eq("actual stable ID",a["device_id"],d["id"])
		eq("actual sample time",a["sample_t"],0)
		var x: Dictionary=a["values"]; var role: String=cat.kinds[d["kind"]]["role"]
		match role:
			"customer": sum_sold+=int(x["delivered_mE"])
			"research":
				sum_r+=int(x["used_mE"]); sum_rp+=int(x["rp_uRP"])
				eq("own research rate by kind",int(x["rp_uRP"]),int(x["used_mE"])*(100 if d["kind"]=="R1" else 150))
			"storage":
				sum_ch+=int(x["charge_mE"]); sum_dis+=int(x["discharge_mE"])
				eq("own storage recurrence",int(x["stock_after_mE"]),int(x["stock_before_mE"])+int(x["charge_mE"])-int(x["discharge_mE"]))
			"generator":
				sum_g+=int(x["out_mE"]); sum_cooled+=int(x["cooled_mH"])
				eq("hand shared cooling per G",[int(x["out_mE"]),int(x["cooled_mH"]),int(x["heat_mH"])],[24000,3000,3000])
			"cooler":
				sum_used+=int(x["used_mH"])
				eq("hand cooler total and adjacency",[int(x["cap_mH"]),int(x["used_mH"]),int(x["remaining_mH"]),x["adjacent_generator_ids"]],[3000,3000,0,[1,2]])
			"network":
				eq("network scope explicitly field",a["scope"],"field")
				if d["kind"]=="N1": eq("two N1 show same field capacity",int(x["field_capacity_mE"]),176000)
		if not roles.has(role):
			roles[role]=true
			rows.append({"id":d["id"],"actual":a,"page":await d3_page("devices",d["id"]),"screen":await shot("ID-"+role)})
		eq("no per-edge cooling matrix invented",x.has("edge_flows"),false)
	eq("all U/R/S/G sums add to field",[sum_sold,sum_r,sum_rp,sum_ch,sum_dis,sum_g],[o["sold"],o["research"],o["rp_uRP"],o["ch"],o["dis"],o["p0"]+o["gas"]])
	eq("cooler use equals generator cooling once",sum_used,sum_cooled)
	var before: Dictionary=d3_snap()
	var moved: Dictionary=d3_submit("move",[3,3,2,0,9,9,0])
	if not ok("real cooler move",moved["ok"],moved): return
	var stale: Dictionary=m.session.observation_view("F01",1)
	eq("move keeps old sample but marks stale",stale["latest_step"]["selected_actual"]["completeness"]["status"],"stale")
	if not ok("real individual upgrade",d3_submit("upgrade",[1,0])["ok"]): return
	if not ok("real cooling research",d3_submit("research",["T2-02"])["ok"]): return
	if not await d3_step(): return
	var fresh: Dictionary=m.session.observation_view("F01",1)
	eq("next publication uses new config",fresh["latest_step"]["selected_actual"]["completeness"]["status"],"valid")
	eq("selected unknown ID clears",m.session.observation_view("F01",9999)["current_config"]["selected"],null)
	eq("selected other field clears",m.session.observation_view("F02",1)["current_config"]["selected"],null)
	d3_save({"original":before,"per_role_pages":rows,"stale":stale,"after":d3_snap(),"fresh":fresh})
	done.append("id")


func d3_heat() -> void:
	for row in [[99000,600000,100000,599000,"ok"],[99001,600000,100001,589000,"ok"],[0,1000,1000,0,"normal_expired"],[99001,1000,100001,0,"heat_broken"]]:
		var w: Dictionary=d3_seed("C1")
		World.device(w,1)["heat_mH"]=row[0]; World.device(w,1)["life_ms"]=row[1]
		if not await d3_mount("HEAT-%s-%s" % [row[0],row[1]],w): return
		if not await d3_step(): return
		var d: Dictionary=World.device(m.session.world,1)
		eq("hand exact threshold and normal wear",[d["heat_mH"],d["life_ms"],d["status"]],[row[2],row[3],row[4]])
		eq("alert never silently switches off",d["gen_on"],true)
		d3_save({"hand_seed_and_expected":row,"after":d3_snap(),"page":await d3_page("devices",1)})
	var w: Dictionary=d3_seed("C1")
	World.device(w,1)["heat_mH"]=150000; World.device(w,1)["gen_on"]=false
	if not await d3_mount("HEAT-paused-residual",w): return
	if not await d3_step(): return
	eq("paused has no ambient cooling but residual wear",[World.device(m.session.world,1)["heat_mH"],World.device(m.session.world,1)["life_ms"]],[150000,590000])
	var not_g: Dictionary=d3_submit("repair",[2,"normal_expired"])
	ok("non-generator repair rejected",not not_g["ok"])
	d3_save({"after":d3_snap(),"non_generator_refusal":not_g})
	w=d3_seed("C1")
	var g: Dictionary=World.device(w,1); g["status"]="heat_broken"; g["life_ms"]=0; g["expired_t"]=0; g["heat_mH"]=150000
	if not await d3_mount("HEAT-real-repair",w): return
	if not ok("real thermal repair",d3_submit("repair",[1,"heat_broken"])["ok"]): return
	var coins: String=m.session.world["coins_uC"]
	if not ok("move broken unit during repair",d3_submit("move",[1,2,2,0,2,6,0])["ok"]): return
	if not ok("real cancel",d3_submit("cancel_repair",[1])["ok"]): return
	eq("cancel does not refund",m.session.world["coins_uC"],coins)
	eq("cancel keeps heat and turns off",[World.device(m.session.world,1)["heat_mH"],World.device(m.session.world,1)["gen_on"]],[150000,false])
	if not ok("real thermal restart",d3_submit("repair",[1,"heat_broken"])["ok"]): return
	var end: int=World.device(m.session.world,1)["repair"]["end_t"]
	while m.session.world["t"]<=end:
		if not await d3_step(): return
	var repaired: Dictionary=World.device(m.session.world,1)
	eq("thermal completion keeps switch off and heat",[repaired["status"],repaired["repair"],repaired["gen_on"],repaired["heat_mH"]],["ok",null,false,150000])
	d3_save({"after":d3_snap(),"page":await d3_page("devices",1),"screen":await shot("HEAT-repaired-paused")})
	done.append("heat")


func d3_tech() -> void:
	for nid in cat.node_order:
		var n: Dictionary=cat.nodes[nid]
		var w: Dictionary=d3_seed()
		w["rp_uRP"]="0"
		if not await d3_mount("TECH-"+nid+"-missing",w): return
		var expected: Array=[]
		if nid=="T1-00": expected=["ALREADY_RESEARCHED"]
		else:
			for p in n["prereqs"]:
				if not p in w["researched"]: expected.append("PREREQ_MISSING")
			if n["cost_RP"]>0: expected.append("RP_SHORT")
		var before: Dictionary=d3_snap()
		var rejected: Dictionary=d3_submit("research",[nid])
		eq("all missing qualifications, exact order",d3_codes(rejected),expected)
		eq("refused research preserves world",m.session.world,before["world"])
		d3_save({"node":nid,"scope":"initial node is necessarily already known" if nid=="T1-00" else "missing prerequisites/funds","expected_codes":expected,"result":rejected,"before":before,"after":d3_snap()})
		if nid=="T1-00": continue
		w=d3_seed("",n["prereqs"])
		w["rp_uRP"]=str(n["cost_RP"]*1000000-1)
		if not await d3_mount("TECH-"+nid+"-short",w): return
		eq("qualified prerequisites still RP short",d3_codes(d3_submit("research",[nid])),["RP_SHORT"])
		d3_save({"node":nid,"scope":"all prerequisites present, one micro-RP short","after":d3_snap()})
		w=d3_seed("",n["prereqs"])
		if nid=="T1-01": w=d3_add(w,"G1")
		if not await d3_mount("TECH-"+nid+"-purchase",w): return
		before=d3_snap()
		var r: Dictionary=d3_submit("research",[nid])
		if not ok("qualified actual research",r["ok"],r): return
		eq("exact independent RP cost",int(m.session.world["rp_uRP"]),int(before["world"]["rp_uRP"])-n["cost_RP"]*1000000)
		eq("research never spends coins",m.session.world["coins_uC"],before["world"]["coins_uC"])
		var es: Array=m.session.cash_events(null,64)["events"]
		eq("one actual global RP event",es.size(),1)
		eq("actual source/scope/kind/unit/amount",[es[0]["source"],es[0]["scope"],es[0]["kind"],es[0]["unit"],es[0]["amount"]],["command","global","research_spend","uRP",str(-n["cost_RP"]*1000000)])
		var bought: Dictionary=m.session.world.duplicate(true)
		eq("repeat rejects",d3_codes(d3_submit("research",[nid])),["ALREADY_RESEARCHED"])
		eq("repeat no additional event",m.session.cash_events(null,64)["events"],es)
		eq("repeat preserves world",m.session.world,bought)
		if nid=="T1-01":
			var gs: Array=m.session.world["devices"].filter(func(d): return d["kind"]=="G1")
			eq("two units do not auto-upgrade",gs.map(func(d): return d["level"]),[0,0])
			if not await d3_step(): return
			eq("next step still no automatic levels",m.session.world["devices"].filter(func(d): return d["kind"]=="G1").map(func(d): return d["level"]),[0,0])
		m._open_information("research")
		if not await settle("research",m.session.world["t"]): return
		ok("real node remains readable after research",m.information.research_cards[nid]["info"].text.length()>0)
		d3_save({"node":nid,"scope":"real purchase and repeat","before":before,"after":d3_snap(),"actual_node_text":m.information.research_cards[nid]["info"].text})
	done.append("tech")


func d3_win() -> void:
	if not await d3_mount("WIN-real-frame-series",d3_seed("",["T2-00"])): return
	var points: Array=[]
	for t in 62:
		if t>0 and not await d3_step(): return
		if t==1:
			if not ok("real paused command",d3_submit("paused",["F01",true])["ok"]): return
		if t==59:
			if not ok("real late field enable",d3_submit("enable_field",["F02"])["ok"]): return
			eq("new field before next step n zero",m.session.observation_view("F02")["window60"]["n"],0)
		if t in [0,1,59,60,61]:
			var v: Dictionary=m.session.observation_view("F01")
			eq("global and local effective seconds",[v["window60"]["global_n"],v["window60"]["n"]],[mini(t,60),mini(t,60)])
			if t>1: eq("real zero sample is valid",int(v["latest_step"]["metrics"]["p0"]),0)
			if t>=60: eq("late field only counts actual seconds",m.session.observation_view("F02")["window60"]["n"],t-59)
			if t==61: eq("61st evicts whole first bucket",[v["window60"]["t_begin"],v["window60"]["t_end"]],[1,61])
			var before: Dictionary=d3_snap()
			var page_: Dictionary=await d3_page("operations")
			eq("navigation preserves effective seconds",m.session.observation_view("F01")["window60"],before["view"]["window60"])
			points.append({"t":t,"before":before,"page":page_})
	d3_save({"points":points,"after":d3_snap()})
	# Functional same-pump counterexample; enlarged test budget is NOT an 8ms performance result.
	var s=m.session; var published: Array=[]
	var cb: Callable=func(): published.append({"t":s.world["t"],"n":s.observation_view("F01")["window60"]["n"],"publication":s.observations.publication_id})
	s.changed.connect(cb)
	s.budget_us=1000000
	wall_ms+=3000; mono_us+=3000000
	s.frame()
	s.changed.disconnect(cb); s.budget_us=8000
	eq("three real ticks in one pump",s.world["t"],64)
	eq("all three actual publications captured",published.map(func(x): return x["t"]),[62,63,64])
	eq("same-pump publication identities distinct",published[2]["publication"]-published[0]["publication"],2)
	d3_save({"scope":"functional same-pump, budget temporarily 1000000us; not performance","published":published,"after":d3_snap()})
	done.append("win")
