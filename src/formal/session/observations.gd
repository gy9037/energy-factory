extends RefCounted
## Memory-only sidecar. Core capture is synchronous, before any subsequent business publication.
## No Tick/forecast invocation, disk access, persisted fields, or retained raw report queue.
const Big = preload("res://src/formal/session/view_numbers.gd")
const InfoProjection = preload("res://src/formal/ui/information_projection.gd")
const World = preload("res://src/formal/model/world.gd")
const SCOPES := ["F01","F02","F03","F04","F05","F06","global"]
const KINDS := ["sale_income","repair_normal","repair_thermal","aid_grant","aid_repair","build","upgrade","land","field_enable","layout_buy","layout_refund","single_sale_refund","research_gain","research_spend"]
const FLOW := ["p0","gas","dis","sold","research","ch","waste","waste_up","income_uC","rp_uRP"]
const MAX_SAFE := 9007199254740991
var epoch := ""
var segment_id := 1
var publication_id := 0
var event_serial := 0
var detail_id := 0
var clipped := false
var configs: Dictionary = {}
var rates_version := 1
var buckets: Array = []
var window_cash: Dictionary = zeros()
var open_cash: Dictionary = zeros()
var opening: Dictionary = {}
var open_opening: Dictionary = {}
var latest: Dictionary = {}
var totals: Dictionary = {}
var counts: Dictionary = {}
var events: Array = []
var recovery = null
## One memory-only completed summary; no history list or retained per-tick reports.
var _last_complete_recovery = null
var _recovery_committed := false
var in_recovery := false
var episode_count := 0
var gap: Array = []
var projection = InfoProjection.new()
## Test seams only. Production always observes; the A/B/C harness may switch observation off.
var enabled_for_test := true
var fail_core_for_test := false
var capture_us: Array = []
var accept_us: Array = []
var query_us: Array = []


static func balance(w: Dictionary) -> Dictionary:
	return {"coins_uC":w["coins_uC"],"rp_uRP":w["rp_uRP"]}


static func zeros() -> Dictionary:
	# UI-IMPL-R3 R3 (performance): a deep copy of one prebuilt table; same keys, order and "0" values.
	if _ZEROS.is_empty():
		for f in SCOPES:
			_ZEROS[f]={}
			for k in KINDS: _ZEROS[f][k]="0"
	return _ZEROS.duplicate(true)


static var _ZEROS: Dictionary = {}


## UI-IMPL-R3 R3 (performance): Big.add with the zero operand short-cut. Exactly Big.add: for a valid
## canonical x, add(x, "0") == add("0", x) == x, and an invalid operand still gives "" (failure). Most of
## the 7 x 14 cash cells of a catch-up second are "0", and string addition was ~3/4 of a catch-up second.
static func _add(a: String,b: String) -> String:
	if b=="0": return a if Big.valid(a) else ""
	if a=="0": return b if Big.valid(b) else ""
	return Big.add(a,b)


static func _r(code: String,arg=null) -> Dictionary:
	return {"code":code,"arg":arg}


static func _sample_time(a: Array,t0: int) -> void:
	a.append(Time.get_ticks_usec()-t0)
	if a.size()>256: a.pop_front()


func _segment(w: Dictionary) -> void:
	buckets=[]; window_cash=zeros(); open_cash=zeros(); totals={}; counts={}
	opening=balance(w); open_opening=balance(w)


func reset(w: Dictionary) -> void:
	epoch=Crypto.new().generate_random_bytes(16).hex_encode()
	segment_id=1; publication_id=0; event_serial=0; detail_id=0
	clipped=false; events=[]; latest={}; recovery=null; _last_complete_recovery=null; _recovery_committed=false; in_recovery=false; gap=[]
	configs={}; rates_version=1
	for f in SCOPES.slice(0,6): configs[f]=1
	projection=InfoProjection.new()
	_segment(w)


func begin_recovery(w: Dictionary) -> void:
	if in_recovery: return
	in_recovery=true
	_recovery_committed=false
	episode_count+=1
	recovery={"episode_id":epoch+":"+str(episode_count),"t_begin":w["t"],"t_end":w["t"],
		"simulated_ticks":0,"field_ticks":{},"by_scope":zeros(),"opening":balance(w),
		"closing":balance(w),"committed_t":w["t"],"complete":true}
	for f in SCOPES.slice(0,6): recovery["field_ticks"][f]=0


func end_recovery(w: Dictionary) -> void:
	if not in_recovery: return
	in_recovery=false
	# No elapsed-time recovery creates neither fake samples nor a new segment.
	if recovery["simulated_ticks"]>0 or not recovery["complete"]:
		segment_id+=1
		_segment(w)
	if _recovery_committed:
		if recovery["complete"]: _last_complete_recovery=recovery.duplicate(true)
	else:
		# An elapsed-time check with no accepted batch cannot replace completed history.
		recovery=_last_complete_recovery


static func _sum(a: Array) -> String:
	var n := "0"
	for v in a: n=_add(n,str(v))
	return n


static func metrics(f: Dictionary) -> Dictionary:
	var g: Dictionary=f["in"]; var o: Dictionary=f["out"]
	var m := {}
	for k in FLOW: m[k]=str(o[k])
	for k in ["sale_req","research_req","c_up","c_dist"]: m[k]=str(o[k])
	for pair in [["class_sold",o["class_sold"]],["class_req",o["class_req"]],["price_mC",g["price_mC"]],
		["demand_mE",g["demand"]],["service_mE",o["class_sum"]],["net_capacity_mE",g["net"]]]:
		m[pair[0]]=[]
		for v in pair[1]: m[pair[0]].append(str(v))
	m["class_income_uC"]=[]
	for c in 3: m["class_income_uC"].append(str(o["class_sold"][c]*g["price_mC"][c]))
	m["stock_before_mE"]=_sum(g["s_stock"])
	m["stock_after_mE"]=_add(_add(m["stock_before_mE"],m["ch"]),Big.neg(m["dis"]))
	m["stock_capacity_mE"]=_sum(g["s_cap"])
	m["connected"]=o["connected"]; m["priority"]=g["priority"]
	return m


static func _event(kind: String,scope: String,amount: String,id=null,nonce=null) -> Dictionary:
	return {"kind":kind,"scope":scope,"amount":amount,"device_id":id,"nonce":nonce}


static func _add_cash(cash: Dictionary,es: Array) -> bool:
	for e in es:
		if not cash.has(e["scope"]) or not KINDS.has(e["kind"]) or not Big.valid(e["amount"]): return false
		var v: String=_add(cash[e["scope"]][e["kind"]],e["amount"])
		if v.is_empty(): return false
		cash[e["scope"]][e["kind"]]=v
	return true


static func merge_cash(a: Dictionary,b: Dictionary,subtract := false) -> bool:
	# R3 (performance): a cash table cell is only ever written with a valid value (zeros() or a checked
	# add), so adding a "0" cell of b leaves a's cell as it is: only non-zero cells are added.
	for f in SCOPES:
		var ra: Dictionary=a[f]
		var rb: Dictionary=b[f]
		for k in KINDS:
			var bv: String=rb[k]
			if bv=="0": continue
			var v: String=_add(ra[k],Big.neg(bv) if subtract else bv)
			if v.is_empty(): return false
			ra[k]=v
	return true


static func reconciles(before: Dictionary,after: Dictionary,cash: Dictionary) -> bool:
	# R3 (performance): adding "0" to a valid value leaves it unchanged and to an invalid one gives "", so
	# only the non-zero cells need the string addition; an invalid start becomes "" as before.
	var c: String=before["coins_uC"] if Big.valid(before["coins_uC"]) else ""
	var rp: String=before["rp_uRP"] if Big.valid(before["rp_uRP"]) else ""
	for f in SCOPES:
		var row: Dictionary=cash[f]
		for k in KINDS:
			var v: String=row[k]
			if v=="0": continue
			if k.begins_with("research_"): rp=Big.add(rp,v) if rp!="" else ""
			else: c=Big.add(c,v) if c!="" else ""
	return c==after["coins_uC"] and rp==after["rp_uRP"]


func _packet(before: Dictionary,w: Dictionary,es: Array,source_: String,t0: int,t1: int) -> Dictionary:
	event_serial+=1
	var cash := zeros()
	var valid := _add_cash(cash,es) and reconciles(before,balance(w),cash) and not fail_core_for_test
	return {"source":source_,"t_begin":t0,"t_end":t1,"serial":event_serial,"cash":cash,
		"events":es,"opening":before.duplicate(),"closing":balance(w),"valid":valid,"fields":{},"sealed":{},"config_fields":[],"research":false}


func capture_step(w: Dictionary,r: Dictionary,before: Dictionary,source_: String,seal := true) -> Dictionary:
	if not enabled_for_test: return {}
	var t0 := Time.get_ticks_usec()
	var es: Array=[]
	for f in r["fields"]:
		var fid: String=f["in"]["field"]
		es.append(_event("sale_income",fid,str(f["out"]["income_uC"])))
		es.append(_event("research_gain",fid,str(f["out"]["rp_uRP"])))
	var need := {}
	for id in r["auto_repairs"]: need[id]=false
	if r["first_aid"]!=0: need[r["aid_device"]]=true
	for d in w["devices"]:
		if not need.has(d["id"]): continue
		var rep: Dictionary=d["repair"]
		es.append(_event("aid_repair" if need[d["id"]] else "repair_"+rep["kind"],d["field"],Big.micro(rep["paid_C"],true),d["id"]))
		if need[d["id"]]: es.append(_event("aid_grant",d["field"],str(r["aid_grant_uC"]),d["id"]))
	var p := _packet(before,w,es,source_,r["t"],r["t"]+1)
	p["phase"]=r["phase"]
	for f in r["fields"]:
		var m := metrics(f)
		if _sum(m["class_income_uC"])!=m["income_uC"]: p["valid"]=false
		p["fields"][f["in"]["field"]]=m
	if seal: p["sealed"]=projection.try_seal(w,r,configs,rates_version)
	_sample_time(capture_us,t0)
	return p


func capture_command(cat,w: Dictionary,candidate: Dictionary,cmd: String,a: Array) -> Dictionary:
	if not enabled_for_test: return {}
	var t0 := Time.get_ticks_usec()
	var es: Array=[]; var affected: Array=[]; var d: Dictionary={}
	if cmd in ["repair","cancel_repair","gen_on","upgrade","move"]: d=World.device(w,a[0])
	match cmd:
		"build": es.append(_event("build",a[0],Big.micro(cat.kinds[a[1]]["purchase_C"],true),w["next_device_id"]))
		"buy_expansion": es.append(_event("land",a[0],Big.micro(cat.expansions[a[1]]["cost_C"],true)))
		"enable_field": es.append(_event("field_enable",a[0],Big.micro(cat.fields[a[0]]["activation_C"],true)))
		"research": es.append(_event("research_spend","global",Big.micro(cat.nodes[a[0]]["cost_RP"],true)))
		"upgrade": es.append(_event("upgrade",d["field"],Big.micro(cat.kinds[d["kind"]]["upgrade_C"][a[1]],true),a[0]))
		"repair":
			var rep: Dictionary=World.device(candidate,a[0])["repair"]
			es.append(_event("repair_"+rep["kind"],d["field"],Big.micro(rep["paid_C"],true),a[0]))
	if not d.is_empty(): affected.append(d["field"])
	elif cmd in ["build","buy_expansion","enable_field","priority","paused","auto_maint"]: affected.append(a[0])
	var p := _packet(balance(w),candidate,es,"command",w["t"],w["t"])
	p["config_fields"]=affected; p["research"]=cmd=="research"
	_sample_time(capture_us,t0)
	return p


func capture_layout(w: Dictionary,candidate: Dictionary,q: Dictionary,n: String,single := false,device_id=null) -> Dictionary:
	if not enabled_for_test: return {}
	var es: Array=[]
	var fid: String=q["field"]
	if q["buy_C"]!=0: es.append(_event("layout_buy",fid,Big.micro(q["buy_C"],true),null,n))
	if q["refund_C"]!=0 or single: es.append(_event("single_sale_refund" if single else "layout_refund",fid,Big.micro(q["refund_C"]),device_id if single else null,n))
	var p := _packet(balance(w),candidate,es,"command",w["t"],w["t"])
	p["config_fields"]=[fid]
	return p


func batch_add(batch: Dictionary,p: Dictionary) -> Dictionary:
	if p.is_empty(): return batch
	if batch.is_empty():
		batch={"source":"recovery","t_begin":p["t_begin"],"t_end":p["t_end"],"serial":p["serial"],
			"opening":p["opening"],"closing":p["closing"],"cash":zeros(),"valid":true,"ticks":0,
			"field_ticks":{},"fields":{},"sealed":{},"phase":p["phase"],"config_fields":[],"research":false,"events":[]}
	batch["valid"]=batch["valid"] and p["valid"] and merge_cash(batch["cash"],p["cash"])
	batch["ticks"]+=1; batch["t_end"]=p["t_end"]; batch["closing"]=p["closing"]
	for f in p["fields"]: batch["field_ticks"][f]=batch["field_ticks"].get(f,0)+1
	batch["fields"]=p["fields"]; batch["phase"]=p["phase"]
	return batch


func seal_batch(batch: Dictionary,w: Dictionary,r: Dictionary) -> void:
	if not batch.is_empty(): batch["sealed"]=projection.try_seal(w,r,configs,rates_version)


func _details(p: Dictionary) -> void:
	var es: Array=p["events"]
	if p["source"]=="recovery":
		es=[]
		for f in SCOPES:
			for k in KINDS:
				if p["cash"][f][k]!="0": es.append(_event(k,f,p["cash"][f][k]))
	es.sort_custom(_event_less)
	for e in es:
		detail_id+=1
		events.append({"epoch":epoch,"segment_id":segment_id,"event_serial":p["serial"],"publication_id":publication_id,
			"source":p["source"],"t_begin":p["t_begin"],"t_end":p["t_end"],"kind":e["kind"],"scope":e["scope"],
			"device_id":e["device_id"],"nonce":e["nonce"],"amount":e["amount"],
			"unit":"uRP" if e["kind"].begins_with("research_") else "uC","cursor":epoch+":"+str(detail_id)})
		if events.size()>256: events.pop_front(); clipped=true


static func _event_less(a: Dictionary,b: Dictionary) -> bool:
	var af: int=SCOPES.find(a["scope"]); var bf: int=SCOPES.find(b["scope"])
	if af!=bf: return af<bf
	var ak: int=KINDS.find(a["kind"]); var bk: int=KINDS.find(b["kind"])
	if ak!=bk: return ak<bk
	return int(a["device_id"] if a["device_id"]!=null else 0)<int(b["device_id"] if b["device_id"]!=null else 0)


static func _acc_metrics(dst: Dictionary,src: Dictionary,subtract := false) -> bool:
	for k in FLOW+["class_sold","class_income_uC"]:
		if typeof(src[k])==TYPE_ARRAY:
			if not dst.has(k): dst[k]=["0","0","0"]
			for i in 3:
				dst[k][i]=_add(dst[k][i],Big.neg(src[k][i]) if subtract else src[k][i])
				if dst[k][i].is_empty(): return false
		else:
			dst[k]=_add(dst.get(k,"0"),Big.neg(src[k]) if subtract else src[k])
			if dst[k].is_empty(): return false
	return true


func accept(p: Dictionary,w: Dictionary) -> void:
	if p.is_empty(): return
	var t0 := Time.get_ticks_usec()
	if publication_id>=MAX_SAFE or event_serial>=MAX_SAFE or detail_id>=MAX_SAFE-256:
		reset(w); gap=[_r("OBS_ID_BOUND")]; return
	# accept follows a real business commit; an invalid core packet is still a committed batch.
	if in_recovery and p["source"]=="recovery": _recovery_committed=true
	publication_id+=1
	if not p["valid"]:
		gap=[_r("OBS_GAP",{"t_begin":p["t_begin"],"t_end":p["t_end"]})]
		segment_id+=1; _segment(w); latest={}; projection=InfoProjection.new()
		if in_recovery: recovery["complete"]=false; recovery["closing"]=balance(w); recovery["committed_t"]=w["t"]
		_sample_time(accept_us,t0)
		return
	for f in p["config_fields"]: configs[f]+=1
	if p["research"]: rates_version+=1
	if p["source"]=="command":
		if not merge_cash(open_cash,p["cash"]): gap=[_r("OBS_OVERFLOW")]; segment_id+=1; _segment(w)
	elif p["source"]=="online":
		var cash: Dictionary=open_cash.duplicate(true)
		var valid := merge_cash(cash,p["cash"])
		valid=valid and merge_cash(window_cash,cash)
		for f in p["fields"]:
			if not totals.has(f): totals[f]={}
			valid=valid and _acc_metrics(totals[f],p["fields"][f])
			counts[f]=counts.get(f,0)+1
		if not valid:
			gap=[_r("OBS_OVERFLOW")]; segment_id+=1; _segment(w)
		else:
			buckets.append({"t_begin":p["t_begin"],"t_end":p["t_end"],"fields":p["fields"],"cash":cash,"closing":p["closing"]})
			if buckets.size()>60:
				var old: Dictionary=buckets.pop_front()
				opening=old["closing"]
				merge_cash(window_cash,old["cash"],true)
				for f in old["fields"]: _acc_metrics(totals[f],old["fields"][f],true); counts[f]-=1
		open_cash=zeros(); open_opening=balance(w)
	else:
		if recovery==null: begin_recovery(w); recovery["opening"]=p["opening"]; recovery["t_begin"]=p["t_begin"]
		recovery["complete"]=recovery["complete"] and merge_cash(recovery["by_scope"],p["cash"])
		recovery["simulated_ticks"]+=p["ticks"]
		for f in p["field_ticks"]: recovery["field_ticks"][f]+=p["field_ticks"][f]
		recovery["t_end"]=p["t_end"]; recovery["closing"]=p["closing"]; recovery["committed_t"]=w["t"]
	if p["source"]!="command":
		latest={"source":p["source"],"publication_id":publication_id,"t_begin":p["t_end"]-1,"t_end":p["t_end"],"phase":p["phase"],"fields":p["fields"],"configs":configs.duplicate(),"rates_version":rates_version}
		projection.publish(p["sealed"],p["source"],{"epoch":epoch,"segment_id":segment_id,"publication_id":publication_id,"world_t":w["t"]})
	_details(p)
	_sample_time(accept_us,t0)


func view(cat,eco,w: Dictionary,state_: String,checkpoint: int,fid,selected_id) -> Dictionary:
	var t0 := Time.get_ticks_usec()
	var trusted := not epoch.is_empty() and not w.is_empty()
	var out := {"ok":true,"reasons":[],"epoch":epoch if trusted else null,"segment_id":segment_id if trusted else null,
		"publication_id":publication_id if trusted else null,"world_t":w.get("t"),"checkpoint_t":checkpoint if trusted else null,"state":state_,
		"current_config":null,"latest_step":null,"window60":null,"open_cash":null,"recovery_summary":null,"completeness":InfoProjection.completeness("unavailable")}
	if not trusted: out["ok"]=false; out["reasons"]=[_r("NO_TRUSTED_WORLD")]; return out
	if typeof(fid)!=TYPE_STRING or not cat.fields.has(fid): out["ok"]=false; out["reasons"]=[_r("UNKNOWN_FIELD",fid)]; return out
	var d := {}
	if typeof(selected_id)!=TYPE_INT or selected_id<0 or selected_id>MAX_SAFE:
		out["ok"]=false; out["reasons"]=[_r("BAD_DEVICE_ID",selected_id)]
	elif selected_id!=0:
		d=World.device(w,selected_id)
		if d.is_empty() or d["field"]!=fid: d={}; out["ok"]=false; out["reasons"]=[_r("NOT_FOUND",selected_id)]
	var f: Dictionary=World.field_rec(w,fid)
	out["current_config"]={"field":fid,"field_rev":f["field_rev"],"config_version":configs[fid],"rates_version":rates_version,"world_t":w["t"],
		"coins_uC":w["coins_uC"],"rp_uRP":w["rp_uRP"],"paused":f["paused"],"priority":f["priority"],"auto_maint":f["auto_maint"],"selected":InfoProjection.current_device(d)}
	var n: int=counts.get(fid,0)
	out["window60"]={"field":fid,"n":n,"global_n":buckets.size(),"t_begin":null if buckets.is_empty() else buckets[0]["t_begin"],
		"t_end":null if buckets.is_empty() else buckets.back()["t_end"],"totals":totals.get(fid,{}).duplicate(true),"by_scope":window_cash.duplicate(true),
		"opening":opening.duplicate(),"closing":open_opening.duplicate()}
	out["open_cash"]={"t":w["t"],"by_scope":open_cash.duplicate(true),"opening":open_opening.duplicate(),"current":balance(w)}
	var shown_recovery=recovery
	if recovery!=null and not _recovery_committed and _last_complete_recovery!=null:
		shown_recovery=_last_complete_recovery
	out["recovery_summary"]=shown_recovery.duplicate(true) if shown_recovery!=null else null
	var status := "waiting" if n==0 else "valid"
	var derived := status
	var device_status := status
	var derived_failure := false
	if not latest.is_empty() and latest["fields"].has(fid):
		derived="valid" if latest["configs"].get(fid)==configs[fid] and latest["rates_version"]==rates_version else "stale"
		var projected: Dictionary=projection.selected(cat,eco,w,fid,selected_id if not d.is_empty() else 0,configs[fid],rates_version)
		var actual=projected["value"]
		if projection.hold_for_test: derived="stale"
		device_status=derived
		if not projected["ok"]:
			actual=projection.cached_selected(w,fid,selected_id,{"epoch":epoch,"segment_id":segment_id})
			device_status="unavailable" if actual==null else "stale"
			if actual!=null:
				actual["completeness"]=InfoProjection.completeness("stale",[],projection.selected_cache["_trusted"].duplicate())
			if not d.is_empty(): derived=device_status; derived_failure=true
		elif not projection._seal_error.is_empty(): device_status="unavailable"
		out["latest_step"]={"field":fid,"source":latest["source"],"publication_id":latest["publication_id"],"t_begin":latest["t_begin"],"t_end":latest["t_end"],
			"phase":latest["phase"],"metrics":latest["fields"][fid].duplicate(true),"selected_actual":actual,"completeness":InfoProjection.completeness(derived)}
	if in_recovery: status="stale"
	if not gap.is_empty(): status="gap"
	var comp := InfoProjection.completeness(status,gap,{"epoch":epoch,"segment_id":segment_id,"publication_id":publication_id,"world_t":w["t"]})
	comp["core_status"]=status; comp["device_projection_status"]=device_status; comp["page_projection_status"]=derived
	if status=="valid" and derived=="stale": comp["status"]="stale"
	if derived_failure and status!="gap": comp["status"]=derived
	out["completeness"]=comp
	_sample_time(query_us,t0)
	return out


func cash_events(cursor=null,limit=32) -> Dictionary:
	var out := {"ok":true,"reasons":[],"events":[],"next_cursor":null,"truncated":clipped,"epoch":epoch if not epoch.is_empty() else null,
		"segment_id":segment_id if not epoch.is_empty() else null,"publication_id":publication_id if not epoch.is_empty() else null}
	var reason := ""
	if epoch.is_empty(): reason="NO_TRUSTED_WORLD"
	elif typeof(limit)!=TYPE_INT or limit<1 or limit>64: reason="BAD_LIMIT"
	var end := events.size()
	if reason.is_empty() and cursor!=null:
		if typeof(cursor)!=TYPE_STRING or cursor.count(":")!=1: reason="BAD_CURSOR"
		else:
			var parts: PackedStringArray=cursor.split(":")
			if parts[0].length()!=32 or not parts[0].is_valid_hex_number() or not parts[1].is_valid_int() or str(parts[1].to_int())!=parts[1] or parts[1].to_int()<1: reason="BAD_CURSOR"
			else:
				end=-1
				for i in events.size():
					if events[i]["cursor"]==cursor: end=i; break
				if end<0: reason="CURSOR_EXPIRED"; out["truncated"]=true
	if not reason.is_empty(): out["ok"]=false; out["reasons"]=[_r(reason)]; return out
	var start: int=maxi(0,end-limit)
	for i in range(end-1,start-1,-1): out["events"].append(events[i].duplicate(true))
	if start>0: out["next_cursor"]=events[start]["cursor"]
	return out


## Recovery-only sparse accumulation; original capture_step/batch_add above remain the reference.
func step_events(w:Dictionary,r:Dictionary)->Array:
	var es: Array=[]
	for f in r["fields"]:
		var fid: String=f["in"]["field"]
		es.append(_event("sale_income",fid,str(f["out"]["income_uC"])))
		es.append(_event("research_gain",fid,str(f["out"]["rp_uRP"])))
	var need := {}
	for id in r["auto_repairs"]: need[id]=false
	if r["first_aid"]!=0: need[r["aid_device"]]=true
	for d in w["devices"]:
		if not need.has(d["id"]): continue
		var rep: Dictionary=d["repair"]
		es.append(_event("aid_repair" if need[d["id"]] else "repair_"+rep["kind"],d["field"],Big.micro(rep["paid_C"],true),d["id"]))
		if need[d["id"]]: es.append(_event("aid_grant",d["field"],str(r["aid_grant_uC"]),d["id"]))
	return es

func compact_cells(es:Array)->Dictionary:
	var cells:Dictionary={}
	for e in es:
		var fi:int=SCOPES.find(e["scope"]);var ki:int=KINDS.find(e["kind"])
		if fi<0 or ki<0 or not Big.valid(e["amount"]):return {"valid":false,"cells":cells,"order":[]}
		var key:int=fi*KINDS.size()+ki
		var v:String=_add(cells.get(key,"0"),e["amount"])
		if v.is_empty():return {"valid":false,"cells":cells,"order":[]}
		cells[key]=v
	var order:Array=cells.keys();order.sort()
	return {"valid":true,"cells":cells,"order":order}
func compact_reconciles(before:Dictionary,after:Dictionary,compact:Dictionary)->bool:
	var c:String=before["coins_uC"] if Big.valid(before["coins_uC"]) else ""
	var rp:String=before["rp_uRP"] if Big.valid(before["rp_uRP"]) else ""
	for key in compact.order:
		var v:String=compact.cells[key]
		if v=="0":continue
		if String(KINDS[key%KINDS.size()]).begins_with("research_"):rp=Big.add(rp,v) if rp!="" else ""
		else:c=Big.add(c,v) if c!="" else ""
	return c==after["coins_uC"] and rp==after["rp_uRP"]
func compact_merge(target:Dictionary,compact:Dictionary)->bool:
	for key in compact.order:
		var bv:String=compact.cells[key]
		if bv=="0":continue
		var field:String=SCOPES[key/KINDS.size()];var kind:String=KINDS[key%KINDS.size()]
		var row:Dictionary=target[field]
		var v:String=_add(row[kind],bv)
		if v.is_empty():return false
		row[kind]=v
	return true
func capture_recovery(batch:Dictionary,w:Dictionary,r:Dictionary,before:Dictionary)->Dictionary:
	if not enabled_for_test:return batch
	var started:=Time.get_ticks_usec()
	var es:Array=step_events(w,r)
	event_serial+=1
	var compact:Dictionary=compact_cells(es)
	var closing:Dictionary=balance(w)
	var valid:bool=compact.valid and compact_reconciles(before,closing,compact) and not fail_core_for_test
	var fields:Dictionary={}
	for f in r["fields"]:
		var m:Dictionary=metrics(f)
		if _sum(m["class_income_uC"])!=m["income_uC"]:valid=false
		fields[f["in"]["field"]]=m
	_sample_time(capture_us,started)
	_recovery_tick_captured(w,r,before,es,compact,fields,valid)
	if batch.is_empty():
		batch={"source":"recovery","t_begin":r["t"],"t_end":r["t"]+1,"serial":event_serial,
			"opening":before.duplicate(),"closing":closing,"cash":zeros(),"valid":true,"ticks":0,
			"field_ticks":{},"fields":{},"sealed":{},"phase":r["phase"],"config_fields":[],"research":false,"events":[]}
	batch["valid"]=batch["valid"] and valid and compact_merge(batch["cash"],compact)
	batch["ticks"]+=1;batch["t_end"]=r["t"]+1;batch["closing"]=closing
	for f in fields:batch["field_ticks"][f]=batch["field_ticks"].get(f,0)+1
	batch["fields"]=fields;batch["phase"]=r["phase"]
	return batch


## Test-only transparent observation boundary. Production retains no per-tick log.
## Probes read the actual sparse cells and the already computed validity; they
## neither re-run capture_step nor replace any business packet/DTO.
func _recovery_tick_captured(_w:Dictionary,_r:Dictionary,_before:Dictionary,_es:Array,_compact:Dictionary,_fields:Dictionary,_valid:bool)->void:
	pass
