extends "res://tests/formal/ft08_d3a1_runner.gd"
## D3a2-1a only. PUB-D has no independent product failure seam and is NOT RUN.
const PubObs = preload("res://tests/formal/ft08_pub_observations_probe.gd")
const PubMain = preload("res://tests/formal/ft08_pub_main_probe.gd")
var pub_changes: Array = []
var pub_probe


func _main(out: String) -> void:
	var started := Time.get_ticks_msec()
	record_dir=out.get_base_dir(); cur="PUB setup"
	if not ok("bounded PUB job",job in ["pubn","pubg","pubs","readers"]): _finish(out,started); return
	if not ok("private paths",scratch.is_absolute_path() and screens.is_absolute_path() and screens.begins_with(record_dir+"/")): _finish(out,started); return
	var loaded: Dictionary=Catalog.load_dir()
	if not ok("fixed catalog",loaded["ok"]): _finish(out,started); return
	cat=loaded["catalog"]; DirAccess.make_dir_recursive_absolute(screens)
	match job:
		"pubn": await pub_normal()
		"pubg": await pub_gap()
		"pubs": await pub_replace()
		"readers": await pub_notifications()
	if m!=null:
		ok("transparent capture probe has no overflow",not pub_probe.pub_overflow)
		ok("main delivery probe has no overflow",not m.pub_delivery_overflow)
	await unmount(); cur="PUB completion"
	eq("bounded job reached end",done,[job])
	_finish(out,started)


func _add_main(v: SubViewport,recording: bool=true):
	var fm=PubMain.new()
	fm.autostart=false; _register_observer_mount(fm,recording)
	if recording: fm.session_factory=func(): return RecordingSession.new()
	v.add_child(fm)
	fm.input.clock=func(): return now_ms
	fm.session_hook=pin_clocks
	return fm


func pub_seed() -> Dictionary:
	var w: Dictionary=d3_seed()
	w["coins_uC"]="2000000000"; w["rp_uRP"]="0"
	return w


func pub_mount(tag: String,w: Dictionary) -> bool:
	if not await d3_mount(tag,w): return false
	if not ok("boot clocks actually pinned",m.session.wall_clock.call()==wall_ms and m.session.mono_clock.call()==mono_us,
		{"wall":wall_ms,"actual_wall":m.session.wall_clock.call(),"mono":mono_us,"actual_mono":m.session.mono_clock.call()}): return false
	m.session.frame() # real zero-time pump; do not assign resume_hint/job/observation state
	if not ok("boot stays T0 ready",m.session.world["t"]==0 and m.session.state=="ready"): return false
	var before: Dictionary=m.session.observation_view("F01",1)
	var previous=m.session.observations
	pub_probe=PubObs.new()
	if not ok("transparent probe adopts every original script property",pub_probe.adopt(previous,m.session),pub_probe.copied_properties): return false
	m.session.observations=pub_probe
	eq("probe handoff does not change DTO",m.session.observation_view("F01",1),before)
	eq("projection object retained",pub_probe.projection,previous.projection)
	eq("probe extends real observations",pub_probe.get_script().get_base_script(),RealSession.Observations)
	pub_changes=[]
	m.session.changed.connect(func(): pub_changes.append(pub_snapshot()))
	return true


func pub_read_pair() -> Dictionary:
	var s=m.session
	var before := {"world":s.world.duplicate(true),"commands":s._queue_results.duplicate(true),"recoveries":s._completed_recoveries.duplicate(true)}
	var first: Dictionary=s.observation_view("F01",1)
	var second: Dictionary=s.observation_view("F01",1)
	eq("two readers see one publication",first,second)
	eq("two readers do not consume notifications/world",{"world":s.world,"commands":s._queue_results,"recoveries":s._completed_recoveries},before)
	return {"reader_a":first,"reader_b":second,"commands":before["commands"],"recoveries":before["recoveries"]}


func pub_snapshot() -> Dictionary:
	var s=m.session; var p=pub_probe.projection
	return {"frame_id":Engine.get_process_frames(),"world":s.world.duplicate(true),"checkpoint":s.ckpt_t,"state":s.state,
		"readers":pub_read_pair(),"step":s.last_step.duplicate(true),"events":s.cash_events(null,64),
		"core":pub_probe.pub_core(),"projection":{"source":p.source.duplicate(true),"selected_cache":p.selected_cache.duplicate(true),"hold":p.hold_for_test},
		"job":s._job_kind,"progress":s.operating.job_progress(),"queue":s._queue.duplicate(true),"trace":s.request_trace.duplicate(true),
		"clocks":{"wall_ms":wall_ms,"mono_us":mono_us,"session_wall":s.wall_clock.call(),"session_mono":s.mono_clock.call(),
			"wall_last":s._wall_last,"mono_last":s._mono_last,"acc_us":s._acc_us,"resume_hint":s.resume_hint}}


func pub_account(v: Dictionary,n: int,sale: String,build: String,coins: String,rp: String) -> void:
	eq("real online sample count",v["window60"]["n"],n)
	eq("hand accumulated sale",v["window60"]["by_scope"]["F01"]["sale_income"],sale)
	eq("hand build expense window plus open",RealSession.Observations.Big.add(v["window60"]["by_scope"]["F01"]["build"],v["open_cash"]["by_scope"]["F01"]["build"]),build)
	eq("hand business balance and RP",[m.session.world["coins_uC"],m.session.world["rp_uRP"]],[coins,rp])


func pub_store(data: Dictionary) -> void:
	data["capture_accept_log"]=pub_probe.pub_log.duplicate(true)
	data["changed_boundaries"]=pub_changes.duplicate(true)
	data["adopted_properties"]=pub_probe.copied_properties.duplicate()
	d3_save(data)


func pub_normal() -> void:
	if not await pub_mount("PUB-N",pub_seed()): return
	pub_probe.projection.hold_for_test=true
	var zero: Dictionary=pub_snapshot()
	eq("T0 waiting without fabricated selected sample",[zero["readers"]["reader_a"]["completeness"]["status"],zero["readers"]["reader_a"]["latest_step"]],["waiting",null])
	if not await d3_step(): return
	var one: Dictionary=pub_snapshot()
	pub_account(one["readers"]["reader_a"],1,"900000","0","2000900000","600000")
	eq("held first projection has no invented old DTO",one["readers"]["reader_a"]["latest_step"]["selected_actual"],null)
	eq("held derived root marked stale",one["readers"]["reader_a"]["completeness"]["device_projection_status"],"stale")
	var first_frame: int=Engine.get_process_frames()
	await frames(2)
	var lagged: Dictionary=pub_snapshot()
	ok("derived lag spans two actual engine frames",Engine.get_process_frames()>=first_frame+2)
	eq("two held frames retain complete core",lagged["readers"],one["readers"])
	var built: Dictionary=d3_submit("build",["F01","C1",9,9,0])
	if not ok("real T1 C1 build",built["ok"],built): return
	var command: Dictionary=pub_snapshot()
	pub_account(command["readers"]["reader_a"],1,"900000","-50000000","1950900000","600000")
	eq("command clears transient report after captured first fact",command["step"],{})
	eq("build commits actual checkpoint",command["checkpoint"],1)
	var reject: Dictionary=d3_submit("priority",["F01","research"])
	eq("same priority real refusal",d3_codes(reject),["PRIORITY_SAME"])
	eq("refusal not accepted twice",pub_snapshot()["readers"],command["readers"])
	if not await d3_step(): return
	var two: Dictionary=pub_snapshot()
	pub_account(two["readers"]["reader_a"],2,"1800000","-50000000","1951800000","1200000")
	eq("open build folded once into next bucket",[two["readers"]["reader_a"]["window60"]["by_scope"]["F01"]["build"],two["readers"]["reader_a"]["open_cash"]["by_scope"]["F01"]["build"]],["-50000000","0"])
	var stages: Array=pub_probe.pub_log.map(func(x): return x["stage"])
	eq("capture precedes accept for all three publications",stages,["capture_step_enter","capture_step_exit","accept_enter","accept_exit","capture_command_enter","capture_command_exit","accept_enter","accept_exit","capture_step_enter","capture_step_exit","accept_enter","accept_exit"])
	eq("first packet captured before memory tick publish",[pub_probe.pub_log[1]["world_t"],pub_probe.pub_log[1]["packet"]["t_begin"],pub_probe.pub_log[1]["packet"]["cash"]["F01"]["sale_income"]],[0,0,"900000"])
	eq("first acceptance already complete before build capture",pub_probe.pub_log[4]["core"]["window_cash"]["F01"]["sale_income"],"900000")
	pub_probe.projection.hold_for_test=false
	var released: Dictionary=pub_snapshot()
	eq("release uses latest immutable source",[released["readers"]["reader_a"]["latest_step"]["selected_actual"]["sample_t"],released["readers"]["reader_a"]["latest_step"]["selected_actual"]["completeness"]["status"]],[1,"valid"])
	pub_store({"zero":zero,"one":one,"lagged":lagged,"build_return":built,"command":command,"same_priority_return":reject,"two":two,"released":released})
	done.append("pubn")


func pub_gap() -> void:
	if not await pub_mount("PUB-G",pub_seed()): return
	var before: Dictionary=pub_snapshot()
	pub_probe.fail_core_for_test=true
	if not await d3_step(): return
	var gap_: Dictionary=pub_snapshot(); var g: Dictionary=gap_["readers"]["reader_a"]
	eq("failed core does not block real business",[g["world_t"],m.session.world["coins_uC"],m.session.world["rp_uRP"]],[1,"2000900000","600000"])
	eq("gap without fake bucket or old sample",[g["completeness"]["status"],g["window60"]["n"],g["latest_step"]],["gap",0,null])
	eq("missing interval is exact",g["completeness"]["reasons"],[{"code":"OBS_GAP","arg":{"t_begin":0,"t_end":1}}])
	eq("new segment uses actual balance",[g["segment_id"],g["window60"]["opening"]],[before["readers"]["reader_a"]["segment_id"]+1,{"coins_uC":"2000900000","rp_uRP":"600000"}])
	eq("missing revenue not invented",[g["window60"]["by_scope"]["F01"]["sale_income"],gap_["events"]["events"]],["0",[]])
	pub_probe.fail_core_for_test=false
	if not await d3_step(): return
	var next: Dictionary=pub_snapshot(); var v: Dictionary=next["readers"]["reader_a"]
	pub_account(v,1,"900000","0","2001800000","1200000")
	eq("post-gap window excludes missing first second",[v["window60"]["t_begin"],v["window60"]["t_end"]],[1,2])
	eq("gap disclosure retained",v["completeness"]["status"],"gap")
	eq("new actual is trusted new source",[v["latest_step"]["selected_actual"]["sample_t"],v["latest_step"]["selected_actual"]["completeness"]["status"]],[1,"valid"])
	pub_store({"before":before,"gap":gap_,"after_fault_cleared":next})
	done.append("pubg")


func pub_replace() -> void:
	if not await pub_mount("PUB-S",pub_seed()): return
	if not await d3_step(): return
	var warm: Dictionary=pub_snapshot(); var old: Dictionary=warm["readers"]["reader_a"]["latest_step"]["selected_actual"].duplicate(true)
	pub_probe.projection.hold_for_test=true
	var samples: Array=[]
	for i in 3:
		if i==1:
			var built: Dictionary=d3_submit("build",["F01","C1",9,9,0])
			if not ok("real replacement-period build",built["ok"],built): return
		if not await d3_step(): return
		await frames(2)
		var snap: Dictionary=pub_snapshot(); var a: Dictionary=snap["readers"]["reader_a"]["latest_step"]["selected_actual"]
		for key in ["device_id","sample_t","source","publication_id","config_version","rates_version","values"]: eq("old completed DTO retained: "+key,a[key],old[key])
		eq("old actual explicitly stale",a["completeness"]["status"],"stale")
		eq("single latest source replaces pending one",pub_probe.projection.source["t"],i+1)
		eq("one selected cache identity",pub_probe.projection.selected_cache["device_id"],1)
		eq("fixed projection state, no history table",pub_probe.projection.get_script().get_script_property_list().filter(func(x): return not (int(x["usage"]) & PROPERTY_USAGE_CATEGORY)).map(func(x): return x["name"]),["source","selected_cache","hold_for_test","fail_seal_for_test","fail_project_for_test","_seal_error","_published_boundary"])
		eq("held cache never reused for different id",m.session.observation_view("F01",2)["latest_step"]["selected_actual"],null)
		eq("cross-field ID not transplanted",m.session.observation_view("F02",1)["current_config"]["selected"],null)
		samples.append(snap)
	pub_probe.projection.hold_for_test=false
	var released: Dictionary=pub_snapshot(); var v: Dictionary=released["readers"]["reader_a"]
	eq("only latest sealed source resumes",[v["latest_step"]["selected_actual"]["sample_t"],v["latest_step"]["selected_actual"]["config_version"],v["latest_step"]["selected_actual"]["completeness"]["status"]],[3,2,"valid"])
	eq("four core ticks all present",[v["window60"]["n"],v["window60"]["by_scope"]["F01"]["sale_income"]],[4,"3600000"])
	eq("build only once through source replacement",v["window60"]["by_scope"]["F01"]["build"],"-50000000")
	pub_store({"warm":warm,"held_publications":samples,"released":released,"old_dto_unchanged":old})
	done.append("pubs")


func pub_queue_seed() -> Dictionary:
	var w: Dictionary=d3_seed("",cat.node_order)
	w=d3_add(w,"S1",2,6)
	World.device(w,1)["gen_on"]=false
	w=Cmd.field_switch(cat,w,"F01","paused",true)["world"]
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


func pub_notifications() -> void:
	if not await pub_mount("PUB-readers",pub_queue_seed()): return
	m.pub_readers=pub_read_pair
	var s=m.session
	# Let startup focus/resume notifications pass through the real main at frozen clocks.
	# Starting a multi-frame job before those events settle legitimately aborts its queue.
	var startup: Dictionary=pub_snapshot()
	await frames(12)
	s.frame()
	var settled: Dictionary=pub_snapshot()
	if not ok("settled online T0 before starting real job",s.state=="ready" and s.world["t"]==0 and not s.resume_hint and s._job_kind=="" and s.queued()==0,settled):
		pub_store({"startup":startup,"settled":settled,"incomplete":"startup not settled"}); return
	eq("startup settling does not create business sample",settled["readers"]["reader_a"]["latest_step"],null)
	eq("priority command is a real change",World.field_rec(s.world,"F01")["priority"],"research")
	s.budget_us=0
	var before_job: Dictionary=pub_snapshot()
	wall_ms+=1000; mono_us+=1000000; s.frame()
	var active: Dictionary=pub_snapshot()
	if not ok("real online probe spans frames",s._job_kind=="online" and s.operating.job_progress().get("phase","") in ["probe","forecast"],active):
		pub_store({"startup":startup,"settled":settled,"before_job":before_job,"active":active,"incomplete":"no real multi-frame job; command not submitted"})
		return
	d3_bind("real-main-priority")
	m._on_priority()
	if not ok("real main priority is genuinely queued",s._queue.size()==1 and s._queue_id==1,s._queue): return
	var accepted: Dictionary=pub_snapshot()
	var pumps := 0
	while (s._job_kind!="" or not s._queue.is_empty() or m.pub_delivery.is_empty()) and pumps<10000:
		await process_frame; pumps+=1
	if not ok("natural drain and real main take delivered",s._job_kind=="" and s._queue.is_empty() and not m.pub_delivery.is_empty() and pumps>0,pumps): return
	var queued_done: Dictionary=pub_snapshot()
	eq("main handled real priority result",World.field_rec(s.world,"F01")["priority"],"sale")
	ok("real main notice has queued identity",m.notice.contains("排队第 1 号") and m.notice.contains("已改为售电优先"),m.notice)
	eq("main is sole command consumer",s._queue_results,[])
	var queued_delivery: Array=m.pub_delivery.duplicate(true)
	ok("two readers saw pending real result before main take",queued_delivery[0]["readers"]["commands"].size()==1,queued_delivery)
	var roots: Array=s.request_trace.filter(func(x): return x["phase"]=="entry" and x["origin"]=="queue")
	if not ok("one real queue execution root",roots.size()==1,roots):
		pub_store({"startup":startup,"settled":settled,"before_job":before_job,"active":active,"accepted":accepted,
			"queued_done":queued_done,"queued_delivery":queued_delivery,"queue_execution_roots":roots,"incomplete":"queue did not execute"}); return
	ok("independent root retains accepted provenance",roots[0]["root_id"]!=roots[0]["accepted_root_id"] and roots[0]["accepted_root_id"]!=null and roots[0]["queue_id"]==1,roots)
	s.budget_us=8000
	# Real >=5s long frame triggers recovery; no _to/_recover/queue/job assignment.
	wall_ms+=6000; mono_us+=6000000
	var rec_before: Dictionary=pub_snapshot()
	s.frame()
	var rec_pumps := 0
	while (s.state=="recovering" or m.recovery_records.is_empty()) and rec_pumps<10000:
		await process_frame; rec_pumps+=1
	if not ok("real complete recovery episode reaches main",s.state=="ready" and not m.recovery_records.is_empty(),s.state): return
	var after: Dictionary=pub_snapshot()
	eq("recovery aggregate contains six real seconds",after["readers"]["reader_a"]["recovery_summary"]["simulated_ticks"],6)
	eq("recovery has no fake online tail",after["readers"]["reader_a"]["window60"]["n"],0)
	eq("main is sole recovery consumer",s._completed_recoveries,[])
	var deliveries: Array=m.pub_delivery.duplicate(true)
	ok("two readers saw real episode before main take",deliveries.any(func(x): return x["stage"]=="before_main_take" and not x["recoveries"].is_empty() and not x["readers"]["recoveries"].is_empty()),deliveries)
	m._open_recovery_results()
	ok("actual read-only result card opens",m.recovery_results.visible)
	ok("actual result card includes six seconds",m.recovery_results.info.text.contains("6 秒"),m.recovery_results.info.text)
	var picture := await shot("PUB-two-readers-real-recovery-card")
	var card: Dictionary={"text":m.recovery_results.info.text,"visible":m.recovery_results.visible,"screen":picture,"records":m.recovery_records.duplicate(true)}
	var before_close: Dictionary=pub_read_pair()
	m.recovery_results.close()
	eq("closing presentation does not clear statistics",pub_read_pair(),before_close)
	pub_store({"startup":startup,"settled":settled,"before_job":before_job,"active":active,"accepted":accepted,"natural_queue_pumps":pumps,"queued_done":queued_done,"queued_delivery":queued_delivery,
		"queue_execution_roots":roots,"recovery_before":rec_before,"recovery_after":after,"recovery_pumps":rec_pumps,"deliveries":deliveries,"result_card":card})
	done.append("readers")
