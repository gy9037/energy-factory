extends "res://tests/formal/ft08_life_runner.gd"
## READ only, real Session/DTO/controls/Main consumer; synthetic actions, no native claim.
const ReadStep = preload("res://tests/formal/ft08_read_step_probe.gd")
var read_records: Array=[]
var read_probe

func _main(out: String) -> void:
	var started := Time.get_ticks_msec(); record_dir=out.get_base_dir(); cur="READ setup"
	if not ok("bounded READ functional jobs",job in ["dto","cursor","browse","predict","notify"]): _finish(out,started); return
	if not ok("isolated READ paths",scratch.is_absolute_path() and screens.begins_with(record_dir+"/") and oracle_path.is_absolute_path()): _finish(out,started); return
	var lr: Dictionary=Catalog.load_dir()
	if not ok("fixed catalog",lr["ok"]): _finish(out,started); return
	cat=lr["catalog"]; oracle=JSON.parse_string(FileAccess.get_file_as_string(oracle_path))
	if not ok("independent READ oracle",oracle.get("scope")=="READ"): _finish(out,started); return
	DirAccess.make_dir_recursive_absolute(screens)
	match job:
		"dto": await read_dto()
		"cursor": await read_cursor()
		"browse": await read_browse()
		"predict": await read_predict()
		"notify": await read_notify()
	d3_save({"read_records":read_records.duplicate(true),"completed":done})
	await unmount(); cur="READ completion"; eq("selected job completed",done,[job])
	_finish(out,started)

func read_save(data: Dictionary) -> void:
	read_records.append(data)
	d3_save({"read_records":read_records.duplicate(true)})

func read_core() -> Dictionary:
	var s=m.session; var o=s.observations; var ledger := {}
	for k in ["epoch","segment_id","publication_id","event_serial","detail_id","clipped","configs","rates_version","buckets","window_cash","open_cash","opening","open_opening","latest","totals","counts","events","recovery","_last_complete_recovery","_recovery_committed","in_recovery","episode_count","gap"]:
		var v=o.get(k); ledger[k]=v.duplicate(true) if v is Dictionary or v is Array else v
	return {"snapshot":life_snapshot(),"ledger":ledger}

func read_poison(v) -> void:
	if v is Dictionary:
		for k in v.keys():
			if v[k] is Dictionary or v[k] is Array: read_poison(v[k])
			else: v[k]=null
		v["READ_MUTATION"]=true
	elif v is Array:
		for i in v.size():
			if v[i] is Dictionary or v[i] is Array: read_poison(v[i])
			else: v[i]=null
		v.append("READ_MUTATION")

func read_pair(tag: String,ids: Array) -> bool:
	var s=m.session; var before: Dictionary=read_core(); var reads: Array=[]
	for id in ids:
		for i in 32:
			var a: Dictionary=s.observation_view("F01",id); var b: Dictionary=s.observation_view("F01",id)
			var expected: Dictionary=b.duplicate(true)
			var ea: Dictionary=s.cash_events(null,64); var eb: Dictionary=s.cash_events(null,64); var expected_events: Dictionary=eb.duplicate(true)
			read_poison(a); read_poison(ea)
			if not eq(tag+" other retained reader never aliases",[b,eb],[expected,expected_events]): return false
			if not eq(tag+" future read never aliases",[s.observation_view("F01",id),s.cash_events(null,64)],[expected,expected_events]): return false
			if i==0: reads.append({"id":id,"expected":expected,"events":expected_events,"mutated_reader":a})
	if not eq(tag+" core/world/pending/I/L/queue/files unchanged",read_core(),before): return false
	read_save({"tag":tag,"before":before,"after":read_core(),"readers":reads,"rounds":32})
	return true

func read_seed() -> Dictionary:
	var w: Dictionary=d3_seed("",["T2-00"])
	w=d3_add(w,"S1"); w=d3_add(w,"G1")
	World.device(w,w["next_device_id"]-1)["status"]="normal_expired"
	World.device(w,w["next_device_id"]-1)["life_ms"]=0
	World.device(w,w["next_device_id"]-1)["expired_t"]=w["t"]
	w["coins_uC"]="2000000000"; w["rp_uRP"]="1234567"
	return w

func read_dto() -> void:
	var seed_: Dictionary=read_seed(); var control: Array=[]
	for recording in [true,false]:
		if not await life_mount("R-D-"+str(recording),seed_,recording): return
		if not read_pair("waiting",[0,1,2,9,10]): return
		life_bind("real-repair-for-nested-DTO")
		var repair: Dictionary=m.session.submit("repair",[10,"normal_expired"])
		if not ok("real repair creates nested current row",repair["ok"],repair): return
		if not await life_history(): return
		if not ok("real nonempty nested DTO inputs",m.session.observation_view("F01",10)["current_config"]["selected"]["repair"]!=null and m.session.observation_view("F01",2)["latest_step"]["selected_actual"]!=null): return
		if not read_pair("valid-and-recovery",[0,1,2,9,10]): return
		life_bind("real-config-change")
		var changed: Dictionary=m.session.submit("priority",["F01","sale"])
		if not ok("real config becomes stale",changed["ok"] and m.session.observation_view("F01")["completeness"]["status"]=="stale"): return
		if not read_pair("stale",[1,2,9,10]): return
		m.session.observations.projection.fail_project_for_test=true
		if not read_pair("original-query-failure",[1,2,9,10]): return
		m.session.observations.projection.fail_project_for_test=false
		var before: Dictionary=read_core()
		for row in [["NO_FIELD",0,"UNKNOWN_FIELD"],[null,0,"UNKNOWN_FIELD"],[true,0,"UNKNOWN_FIELD"],["F01",-1,"BAD_DEVICE_ID"],["F01",true,"BAD_DEVICE_ID"],["F01","1","BAD_DEVICE_ID"],["F01",1.0,"BAD_DEVICE_ID"],["F01",9007199254740992,"BAD_DEVICE_ID"],["F01",9007199254740991,"NOT_FOUND"],["F02",1,"NOT_FOUND"]]:
			eq("exact invalid query reason",d3_codes(m.session.observation_view(row[0],row[1])),[row[2]])
		eq("invalid queries preserve core",read_core(),before)
		m.session.store.fault={"write":true}; life_bind("real-pending-build")
		var target := Vector2i(-1,-1)
		for y in cat.fields["F01"]["h"]:
			for x in cat.fields["F01"]["w"]:
				if target.x<0 and Cmd.placement_reasons(cat,m.session.world,"F01","C1",x,y,0).is_empty(): target=Vector2i(x,y)
		var failed: Dictionary=m.session.submit("build",["F01","C1",target.x,target.y,0])
		if not ok("real save failure freezes candidate",not failed["ok"] and m.session.state=="halted" and not m.session.pending.is_empty()): return
		if not read_pair("HALTED-pending-detached",[0,1,2,9,10]): return
		control.append(life_snapshot()); read_save({"repair":repair,"changed":changed,"failed_save":failed})
	life_compare("READ DTO",control[0],control[1]); done.append(job)

func read_cursor() -> void:
	var seed_: Dictionary=life_seed(); seed_["rp_uRP"]="0"
	if not await life_mount("R-C-real-session",seed_): return
	var first_cursor=""; var raw: Array=[]
	for i in 130:
		if not await d3_step(): return
		var report: Dictionary=m.session.last_step
		if not eq("real step integer sale/RP",[str(report["income_uC"]),str(report["rp_uRP"])],[oracle["ticks"][i]["sale_uC"],oracle["ticks"][i]["rp_uRP"]]): return
		raw.append({"t":report["t"],"income_uC":str(report["income_uC"]),"rp_uRP":str(report["rp_uRP"]),"phase":report["phase"]})
		if i==0: first_cursor=m.session.cash_events()["events"][0]["cursor"]
	var before: Dictionary=read_core(); var cursor_=null; var pages: Array=[]; var cursors: Array=[]
	for i in 4:
		var page_: Dictionary=m.session.cash_events(cursor_,64)
		eq("four full retained pages",page_["events"].size(),64)
		for e in page_["events"]:
			ok("opaque cursor unique across pages",not cursors.has(e["cursor"])); cursors.append(e["cursor"])
		pages.append(page_); cursor_=page_["next_cursor"]
	eq("fourth page ends",cursor_,null)
	eq("earliest real cursor expired",d3_codes(m.session.cash_events(first_cursor,64)),["CURSOR_EXPIRED"])
	eq("default API32",m.session.cash_events()["events"].size(),32)
	eq("limit1",m.session.cash_events(null,1)["events"].size(),1)
	for bad in [0,65,true,"64",null]: eq("BAD_LIMIT exact",d3_codes(m.session.cash_events(null,bad)),["BAD_LIMIT"])
	for bad in ["bad",true,1,[],"x:y:z"]: eq("BAD_CURSOR exact",d3_codes(m.session.cash_events(bad,64)),["BAD_CURSOR"])
	eq("all reads leave world/core unchanged",read_core(),before)
	read_save({"tag":"actual-130-session-steps","steps":raw,"pages":pages,"before":before,"after":read_core(),"expired":first_cursor})
	m._open_information("operations")
	if not await settle("operations",m.session.world["t"]): return
	var ui_pages: Array=[]
	for i in 3:
		var expected: Dictionary=m.session.cash_events(m.information.event_cursor,32)
		eq("UI uses actual API32 next cursor",m.information._event_next,expected["next_cursor"])
		ui_pages.append({"cursor":m.information.event_cursor,"expected":expected,"text":m.information.event_text.text})
		m.information.events_older()
		if not await settle("operations",m.session.world["t"]): return
	m.information.events_latest()
	if not await settle("operations",m.session.world["t"]): return
	eq("UI latest returns original null cursor",m.information.event_cursor,null)
	eq("API and UI pagination preserve core",read_core(),before)
	read_save({"tag":"U-cash-pagination","pages":ui_pages,"picture":await shot("READ-real-cash-pagination")})
	var dir: String=m.session.root; m.session.shutdown()
	await mount(dir,Vector2i(1280,720),150,true); await frames(12); m.session.frame(); life_bind("old-cursor-after-trusted-reload")
	eq("old epoch actual cursor expired after reload",d3_codes(m.session.cash_events(cursors[0],64)),["CURSOR_EXPIRED"])
	eq("reload does not reconstruct old cash detail",m.session.cash_events()["events"],[])
	read_save({"tag":"trusted-reload","state":life_snapshot()}); done.append(job)

func read_many_seed() -> Dictionary:
	wall_ms=WorldStore._now_ms(); var w: Dictionary=World.new_world(cat,wall_ms)
	w["researched"]=MakeSave.closure(cat,["T3-00"]); w["coins_uC"]="1000000000000"
	for eid in cat.fields["F01"]["expansions"]:
		var result: Dictionary=Cmd.buy_expansion(cat,w,"F01",eid)
		if not ok("legal expansion for 65-plus list",result["ok"],result): return {}
		w=result["world"]
	var enabled: Dictionary=Cmd.enable_field(cat,w,"F02")
	if not ok("legal second field",enabled["ok"],enabled): return {}
	w=enabled["world"]
	for k in ["G1","G1","G1","G1","G1","S1","U1","R1","N1","N2","N3","N4"]: w=d3_add(w,k)
	for i in 56: w=d3_add(w,"C1")
	for id in [2,3,4]:
		var d: Dictionary=World.device(w,id); d["status"]="normal_expired"; d["life_ms"]=0; d["expired_t"]=w["t"]
	World.device(w,3)["status"]="heat_broken"; World.device(w,3)["heat_mH"]=1000000
	World.device(w,5)["heat_mH"]=150000
	return w

func read_expected_ids(kind: String,status_: int) -> Array:
	var expected: Array=[]
	for d in m.session.world["devices"]:
		if d["field"]!="F01" or (kind!="" and d["kind"]!=kind): continue
		var match_: bool=true
		match status_:
			1: match_=d["status"] in [null,"ok"]
			2: match_=d["status"]=="normal_expired"
			3: match_=d["status"]=="heat_broken"
			4: match_=d["repair"]!=null
			5: match_=d["status"] in ["normal_expired","heat_broken"] or (d["heat_mH"]!=null and int(d["heat_mH"])>100000)
		if match_: expected.append(d["id"])
	return expected

func read_shell_record(tag: String,start_cpu: int,start_wall: int,was_built: bool) -> Dictionary:
	var thumbnails: Array=[]
	for node in m.information.find_children("*","",true,false):
		if node.get_script()==null or node.get_script().resource_path!="res://src/formal/ui/field_thumbnail.gd": continue
		var paths: Array=[]
		for key in ["whole","meadow","rock","grass"]:
			var texture=node.get(key)
			if texture!=null: paths.append(texture.resource_path)
		thumbnails.append({"fid":node.fid,"instance":node.get_instance_id(),"held_texture_paths":paths})
	return {"tag":tag,"Q_U_C":"C" if not was_built else "U","pid":OS.get_process_id(),"first_shell_build":not was_built,"built_after":m.information._built,
		"end_cpu_us":Time.get_ticks_usec(),"begin_cpu_us":start_cpu,"begin_wall_ms":start_wall,"end_wall_ms":Time.get_ticks_msec(),
		"page":m.information.page,"state_text":m.information.state_label.text,"thumbnails":thumbnails,"page_work_us":m.information.work_us.duplicate(),
		"resource_cache_temperature":"not system-measured; first shell is not assumed process-resource cold","resource_cpu_us":null,"projection_cpu_us":null,
		"cost_limit":"total first-visible includes build/refresh/render; resource and projection CPU not independently separated; D3b NOT RUN","dynamic_system_io":"NOT RUN here"}

func read_browse() -> void:
	if not await life_mount("R-B-actual-pages",read_many_seed()): return
	life_bind("real-nested-repair"); var repaired: Dictionary=m.session.submit("repair",[4,"normal_expired"])
	if not ok("actual repair state filter fixture",repaired["ok"],repaired): return
	var before: Dictionary=read_core(); var cpu := Time.get_ticks_usec(); var wall := Time.get_ticks_msec(); var built: bool=m.information._built
	m._open_information("region")
	if not await settle("region",m.session.world["t"]): return
	read_save(read_shell_record("first-open-before-to-visible",cpu,wall,built))
	for page_ in ["operations","research","devices"]:
		m.information.show_page(page_)
		if not await settle(page_,m.session.world["t"]): return
		eq("real visible page "+page_,m.information.page,page_)
	var panel=m.information; panel.clear_filters()
	if not await settle("devices",m.session.world["t"]): return
	eq("first64 real devices",panel._listed_ids,read_expected_ids("",0).slice(0,64))
	panel.device_page(1)
	if not await settle("devices",m.session.world["t"]): return
	eq("second page real remaining devices",panel._listed_ids,read_expected_ids("",0).slice(64,128))
	panel.choose_device(1); panel.type_filter.select(cat.kind_order.find("C1")+1); panel.type_filter.item_selected.emit(panel.type_filter.selected)
	if not await settle("devices",m.session.world["t"]): return
	eq("filter-hidden selection remains exact ID",panel.device_id,1)
	ok("hidden selection message",panel.selection_notice.text.contains("筛选隐藏"))
	var rows: Array=[]
	for kind in cat.kind_order:
		panel.type_filter.select(cat.kind_order.find(kind)+1); panel.type_filter.item_selected.emit(panel.type_filter.selected)
		if not await settle("devices",m.session.world["t"]): return
		var expected: Array=read_expected_ids(kind,0)
		eq("real type filter "+kind,panel._listed_ids,expected.slice(0,64)); eq("type count",panel._list_count,expected.size())
		rows.append({"kind":kind,"actual":panel._listed_ids.duplicate(),"expected":expected,"text":panel.selection_notice.text})
	panel.type_filter.select(0); panel.type_filter.item_selected.emit(0)
	for state_ in 6:
		panel.state_filter.select(state_); panel.state_filter.item_selected.emit(state_)
		if not await settle("devices",m.session.world["t"]): return
		var expected: Array=read_expected_ids("",state_)
		eq("real status filter",panel._listed_ids,expected.slice(0,64)); eq("state count",panel._list_count,expected.size())
		rows.append({"state":state_,"actual":panel._listed_ids.duplicate(),"expected":expected,"text":panel.selection_notice.text})
	panel.clear_filters(); panel.change_field("F02")
	if not await settle("devices",m.session.world["t"]): return
	eq("cross-field old selection clears",panel.device_id,0)
	panel.change_field("F01"); panel.show_page("operations")
	if not await settle("operations",m.session.world["t"]): return
	panel.events_older(); panel.events_latest(); panel.close(); m._open_information("region")
	if not await settle("region",m.session.world["t"]): return
	eq("all browsing core unchanged",read_core(),before)
	read_save({"tag":"U-real-controls","rows":rows,"before":before,"after":read_core(),"picture":await shot("READ-pages-filter-region"),"window":read_shell_record("reopen-same-shell",Time.get_ticks_usec(),Time.get_ticks_msec(),true)})
	done.append(job)

func read_predict() -> void:
	var seed_: Dictionary=life_seed(); var controls: Array=[]
	for recording in [true,false]:
		if not await life_mount("R-P-"+str(recording),seed_,recording): return
		var s=m.session; read_probe=ReadStep.new()
		if not ok("transparent full OperatingStep adoption",read_probe.adopt(s.operating)): return
		eq("real OperatingStep superclass",read_probe.get_script().get_base_script(),RealSession.OperatingStep)
		s.operating=read_probe
		if not await d3_step(): return
		if not ok("real business positive control seen",read_probe.read_calls.get("begin",0)>0 and read_probe.read_calls.get("advance",0)>0): return
		var before: Dictionary=read_core(); var counts: Dictionary=read_probe.read_calls.duplicate(true); var cache: Dictionary=read_probe.forecast_cache.duplicate(true)
		var counters := [read_probe.forecast_ticks,read_probe.candidate_ticks,read_probe.probe_candidates]
		var start := Time.get_ticks_usec()
		for id in [0,1,2,7,8]:
			for i in 32: s.observation_view("F01",id); s.cash_events(null,64)
		var end := Time.get_ticks_usec()
		eq("Q no model entry",read_probe.read_calls,counts); eq("Q no forecast/probe counters",[read_probe.forecast_ticks,read_probe.candidate_ticks,read_probe.probe_candidates],counters)
		eq("Q forecast cache unchanged",read_probe.forecast_cache,cache); eq("Q core unchanged",read_core(),before)
		m._open_information("region")
		if not await settle("region",s.world["t"]): return
		for page_ in ["operations","research","devices","region"]:
			m.information.show_page(page_)
			if not await settle(page_,s.world["t"]): return
		eq("U no model entry",read_probe.read_calls,counts); eq("U forecast cache unchanged",read_probe.forecast_cache,cache); eq("U core unchanged",read_core(),before)
		controls.append(life_snapshot()); read_save({"tag":"Q-U-no-prediction","recording":recording,"counts_before":counts,"counts_after":read_probe.read_calls.duplicate(),"counter_values":counters,"cache_before":cache,"cache_after":read_probe.forecast_cache.duplicate(),"Q_begin_us":start,"Q_end_us":end,"pid":OS.get_process_id(),"before":before,"after":read_core()})
	life_compare("READ prediction",controls[0],controls[1]); done.append(job)

func read_notify_seed() -> Dictionary:
	var w: Dictionary=d3_seed("",cat.node_order)
	w=d3_add(w,"S1",2,6)
	# Proven FT05 v5_solar boundary: pre-tick1079, night starts1080, dawn1440.
	# A healthy connected G2 is real future capacity, not a fake job/cache/deadline.
	w=d3_add(w,"G2")
	w["t"]=1079
	World.device(w,1)["gen_on"]=false
	var enabled: Dictionary=Cmd.enable_field(cat,w,"F02")
	if not ok("queue fixture legal F02",enabled["ok"],enabled): return {}
	w=enabled["world"]
	var reference: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(Catalog.DEFAULT_DIR.path_join("reference-cases.json")))
	for row in reference["bootstrap_F01"]:
		var built: Dictionary=Cmd.build(cat,w,"F02",row["kind"],int(row["anchor"][0]),int(row["anchor"][1])+2,int(row["rotation"]))
		if not ok("queue fixture legal F02 "+row["kind"],built["ok"],built): return {}
		w=built["world"]
	for d in w["devices"]:
		if d["field"]=="F02" and d["kind"]=="G1": d["status"]="normal_expired"; d["life_ms"]=0; d["expired_t"]=0
	w["coins_uC"]="0"
	return w


func read_notify() -> void:
	var seed_: Dictionary=read_notify_seed()
	if not await life_mount("R-N-real-producer-consumer",seed_): return
	var s=m.session
	m.pub_readers=func(): return {"a":s.observation_view("F01"),"b":s.observation_view("F01"),"events_a":s.cash_events(null,64),"events_b":s.cash_events(null,64),"commands":s._queue_results.duplicate(true),"recoveries":s._completed_recoveries.duplicate(true)}
	var start: Dictionary=life_snapshot(); wall_ms+=1000; mono_us+=1000000; s.frame()
	read_save({"tag":"original8000-real-active-precondition","before":start,"after":life_snapshot(),"progress":s.operating.job_progress(),"forecast_ticks":s.operating.forecast_ticks,"probe_candidates":s.operating.probe_candidates,"test_budget_assignment":false})
	if not ok("real multiframe online job at original8000",s._job_kind=="online" and s.operating.job_progress().get("phase","") in ["probe","forecast"],s.tick_job()): return
	life_bind("Main-actual-queued-priority"); m._on_priority()
	if not ok("real QUEUED acceptance",s.queued()==1 and s._queue[0]["kind"]=="submit",s._queue): return
	var accepted: Dictionary=life_snapshot(); var t0 := Time.get_ticks_msec()
	while (s._job_kind!="" or not s._queue.is_empty() or m.pub_delivery.is_empty()) and Time.get_ticks_msec()-t0<30000: await process_frame
	if not ok("natural drain and Main-only take",not m.pub_delivery.is_empty() and s._queue_results.is_empty() and World.field_rec(s.world,"F01")["priority"]=="sale"): return
	var commands: Array=m.pub_delivery.duplicate(true)
	var roots: Array=s.request_trace.filter(func(x): return x["phase"]=="entry" and x["origin"]=="queue")
	if not ok("one independently traced queue execution",roots.size()==1,roots): return
	ok("original queue and acceptance provenance",roots[0]["queue_id"]==1 and roots[0]["root_id"]!=roots[0]["accepted_root_id"] and roots[0]["accepted_root_id"]!=null,roots)
	ok("two readers before original Main take",commands.any(func(x): return x["stage"]=="before_main_take" and x["readers"]!=null and not x["readers"]["commands"].is_empty() and x["readers"]["a"]==x["readers"]["b"]))
	ok("queue identity reaches notice",m.notice.contains("排队第") and m.notice.contains("售电"))
	wall_ms+=6000; mono_us+=6000000; s.frame(); t0=Time.get_ticks_msec()
	while (s.state=="recovering" or m.recovery_records.is_empty()) and Time.get_ticks_msec()-t0<30000: await process_frame
	if not ok("actual complete recovery reaches original Main",s.state=="ready" and not m.recovery_records.is_empty() and s._completed_recoveries.is_empty()): return
	var before: Dictionary=read_core(); m._open_recovery_results()
	ok("whole recovery six-second result",m.recovery_results.info.text.contains("6 秒"))
	m.recovery_results.close(); m._open_information("operations")
	if not await settle("operations",s.world["t"]): return
	if not read_pair("after-Main-take",[0,1]): return
	eq("closing result and browsing preserve actual ledger",read_core(),before)
	ok("bounded Main delivery probe",not m.pub_delivery_overflow and m.pub_delivery.size()<30)
	read_save({"tag":"unique-take","start":start,"accepted":accepted,"commands":commands,"queue_execution_roots":roots,"deliveries":m.pub_delivery.duplicate(true),"notice":m.notice,"result_records":m.recovery_records.duplicate(true),"before":before,"after":read_core(),"picture":await shot("READ-two-readers-after-original-Main")})
	done.append(job)
