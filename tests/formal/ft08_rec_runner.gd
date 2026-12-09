extends "res://tests/formal/ft08_d3a1_runner.gd"
## REC only. Six real saved fixtures, original Session frames, no synthetic job/clock state.
const RecStore = preload("res://tests/formal/ft08_rec_store_probe.gd")
const RecObs = preload("res://tests/formal/ft08_rec_observations_probe.gd")
const RecMain = preload("res://tests/formal/ft08_rec_main_probe.gd")
var rec_store
var rec_obs
var rec_changes: Array = []
var rec_overflow := false
var rec_start_wall := 0
var rec_start_mono := 0
var rec_target := 0
var rec_cash := false
var rec_fields: Array = []
var rec_stream: FileAccess
var rec_tick_path := ""


func _add_main(v: SubViewport,recording: bool=true):
	var fm=RecMain.new()
	fm.autostart=false; _register_observer_mount(fm,recording)
	if recording: fm.session_factory=func(): return RecordingSession.new()
	v.add_child(fm); fm.input.clock=func(): return now_ms
	fm.session_hook=pin_clocks
	return fm


func _main(out: String) -> void:
	var started := Time.get_ticks_msec()
	record_dir=out.get_base_dir(); cur="REC setup"; nav_case=job
	if not ok("six REC jobs only",job in ["zero3600","zero7201","cash7201","tailw","tailr","tailn"]): _finish(out,started); return
	if not ok("isolated paths",scratch.is_absolute_path() and screens.is_absolute_path() and screens.begins_with(record_dir+"/") and oracle_path.is_absolute_path()): _finish(out,started); return
	var loaded: Dictionary=Catalog.load_dir()
	if not ok("fixed catalog",loaded["ok"]): _finish(out,started); return
	cat=loaded["catalog"]; oracle=JSON.parse_string(FileAccess.get_file_as_string(oracle_path))
	if not ok("independent integer REC oracle",oracle.has("ticks") and oracle["ticks"].size()==7202): _finish(out,started); return
	DirAccess.make_dir_recursive_absolute(screens)
	await rec_run()
	if rec_stream!=null: rec_stream.flush(); rec_stream.close()
	if rec_store!=null:
		ok("Store spy bounded/no overflow",not rec_store.rec_overflow and rec_store.rec_log.size()<=32)
		rec_store.rec_recording=false
	if rec_obs!=null:
		ok("capture/accept probe bounded/no overflow",not rec_obs.rec_overflow and rec_obs.rec_accepts.size()<=16)
		rec_obs.rec_recording=false
	await unmount()
	cur="REC completion"; eq("requested job completed",done,[job])
	_finish(out,started)


func rec_seed() -> Dictionary:
	var w: Dictionary
	if rec_cash: w=d3_seed()
	else:
		wall_ms=WorldStore._now_ms(); w=World.new_world(cat,wall_ms)
		if rec_target==7201:
			# A second legally enabled empty field proves per-field counts are not global counts x 2.
			w["researched"]=MakeSave.closure(cat,["T2-00"]); w["coins_uC"]="100000000000"
			var enabled: Dictionary=Cmd.enable_field(cat,w,"F02")
			if not ok("legal second empty field",enabled["ok"],enabled): return {}
			w=enabled["world"]
	w["coins_uC"]="2000000000"; w["rp_uRP"]="0"
	return w


func rec_snapshot() -> Dictionary:
	var s=m.session
	return {"world":s.world.duplicate(true),"view":s.observation_view("F01",7 if rec_cash else 0),"events":s.cash_events(null,64),
		"state":s.state,"checkpoint":s.ckpt_t,"pending":s.pending.duplicate(true),"obs_pending":s._obs_pending.duplicate(true),
		"progress":s.progress(),"capture_count":rec_obs.rec_count if rec_obs!=null else 0,"job":s._job_kind,
		"clocks":{"wall":wall_ms,"mono":mono_us,"session_wall":s.wall_clock.call(),"session_mono":s.mono_clock.call(),"wall_last":s._wall_last,"mono_last":s._mono_last},
		"episode_count":rec_obs.episode_count if rec_obs!=null else s.observations.episode_count,"resume_hint":s.resume_hint,
		"queued_results":s._queue_results.duplicate(true),"recovery_results":s._completed_recoveries.duplicate(true),
		"budget_us":s.budget_us}


func rec_write(data: Dictionary) -> void:
	data["store_commits"]=rec_store.rec_log.duplicate(true)
	data["accept_boundaries"]=rec_obs.rec_accepts.duplicate(true)
	data["changed"]=rec_changes.duplicate(true)
	data["tick_stream"]={"path":rec_tick_path,"captures":rec_obs.rec_count,"convention":"fixed 7 scopes x 14 signed slots; every unlisted cash slot is exactly zero"}
	data["copied_store_properties"]=rec_store.rec_copied.duplicate()
	data["copied_observation_properties"]=rec_obs.rec_copied.duplicate()
	data["begin_end_lifecycle"]=rec_obs.rec_lifecycle.duplicate(true)
	data["platform_notifications"]=m.rec_notifications.duplicate(true)
	d3_save(data)


func rec_run() -> void:
	rec_target=3600 if job=="zero3600" else 7201; rec_cash=job=="cash7201"
	cur="REC-"+job; nav_case=cur
	if not await d3_mount(cur,rec_seed()): return
	await frames(12); m.session.frame()
	if not ok("fresh T0 ready after real startup notifications",m.session.state=="ready" and m.session.world["t"]==0 and not m.session.resume_hint and m.session._job_kind=="" and m.session.queued()==0): return
	var s=m.session; var previous=s.store
	rec_store=RecStore.new(cat,s.root)
	if not ok("Store adopts every actual property",rec_store.adopt(previous,s)): return
	eq("same real writer ownership",[rec_store.locked,rec_store.token==previous.token],[true,true])
	eq("Store superclass is real product",rec_store.get_script().get_base_script(),WorldStore)
	s.store=rec_store
	var previous_obs=s.observations
	rec_obs=RecObs.new()
	if not ok("Observations adopts every actual property",rec_obs.adopt(previous_obs,s)): return
	eq("projection object unchanged",rec_obs.projection,previous_obs.projection)
	eq("Observations superclass is real product",rec_obs.get_script().get_base_script(),RealSession.Observations)
	s.observations=rec_obs
	rec_tick_path=record_dir.path_join("ticks.jsonl")
	rec_stream=FileAccess.open(rec_tick_path,FileAccess.WRITE); rec_obs.rec_stream=rec_stream
	if not ok("isolated tick stream opened",rec_stream!=null): return
	rec_fields=s.world["fields"].filter(func(f): return f["enabled"]).map(func(f): return f["id"])
	m.pub_readers=func(): return {"a":s.observation_view("F01"),"b":s.observation_view("F01"),"pending_recoveries":s._completed_recoveries.duplicate(true)}
	s.changed.connect(func():
		if rec_changes.size()>=64: rec_overflow=true
		else: rec_changes.append(rec_snapshot()))
	match job:
		"tailw": rec_store.rec_fault_kind="write"
		"tailr": rec_store.rec_fault_kind="readback"
		"tailn": rec_store.rec_fault_kind="absent"
	eq("unchanged production budget",s.budget_us,8000)
	rec_start_wall=wall_ms; rec_start_mono=mono_us
	var start: Dictionary=rec_snapshot(); var epoch: String=rec_obs.epoch
	wall_ms+=rec_target*1000; mono_us+=rec_target*1000000
	s.frame() # actual long-frame trigger -> C0 -> original batched recovery
	var wait_start: int=Time.get_ticks_msec(); var pumps := 0
	while s.state=="recovering" and Time.get_ticks_msec()-wait_start<165000:
		await process_frame; pumps+=1
		if pumps%300==0: print("REC progress ",job," ",s.world["t"]," captures=",rec_obs.rec_count)
	var reached: Dictionary=rec_snapshot()
	if not ok("bounded real recovery reached ready/HALTED",s.state in ["ready","halted"],reached): rec_write({"start":start,"partial":reached}); return
	if rec_cash:
		var preconditions: bool=rec_obs.rec_unexpected_events.is_empty()
		for row in rec_store.rec_log:
			var w: Dictionary=row["candidate"]
			preconditions=preconditions and w["bankrupt"]==0 and w["first_aid_used"]==0
		if not ok("cash fixture no aid/bankruptcy",preconditions): rec_write({"start":start,"partial":reached}); return
	var retries: Array=[]
	if job.begins_with("tail"):
		if not ok("first actual tail failure HALTED",s.state=="halted",reached): rec_write({"start":start,"missed_fault":reached}); return
		eq("only first 7200 published",[s.world["t"],s.ckpt_t,reached["view"]["recovery_summary"]["simulated_ticks"],reached["view"]["recovery_summary"]["committed_t"]],[7200,7200,7200,7200])
		eq("real last one-second candidate",[s.pending["t"],s._obs_pending["ticks"],s._obs_pending["t_begin"],s._obs_pending["t_end"]],[7201,1,7200,7201])
		var pending: Dictionary=s.pending.duplicate(true); var packet: Dictionary=s._obs_pending.duplicate(true)
		var view: Dictionary=reached["view"].duplicate(true)
		for i in 10:
			d3_bind("REC-retry-failed-"+str(i+1)); var result: Dictionary=s.retry()
			if not ok("real failed retry "+str(i+1),not result["ok"] and s.state=="halted",result): return
			eq("candidate frozen after failed retry",s.pending,pending)
			eq("sidecar frozen after failed retry",s._obs_pending,packet)
			eq("published whole DTO frozen",s.observation_view("F01"),view)
			eq("retry never recaptures any tick",rec_obs.rec_count,rec_target)
			retries.append({"i":i+1,"return":result,"snapshot":rec_snapshot()})
		rec_store.rec_clear=true
		d3_bind("REC-retry-success"); var success: Dictionary=s.retry()
		if not ok("clear existing fault and retry once",success["ok"] and s.state=="ready",success): return
		retries.append({"i":11,"return":success,"snapshot":rec_snapshot()})
		var targets: Array=rec_store.rec_log.filter(func(x): return x["target"])
		eq("exact last batch commit attempts / failures",[targets.size(),targets.filter(func(x): return not x["result"]["ok"]).size()],[12,11])
		for row in targets:
			eq("one unchanged candidate across all 12 attempts",row["candidate"],pending)
			eq("retry dual clocks fixed",row["clocks"],{"wall":rec_start_wall+rec_target*1000,"mono":rec_start_mono+rec_target*1000000})
			eq("same last serial across all attempts",row["obs_pending_before"]["serial"],packet["serial"])
	else:
		if not ok("normal recovery completed without fault",s.state=="ready",reached): rec_write({"start":start,"partial":reached}); return
	var end: Dictionary=rec_snapshot(); var v: Dictionary=end["view"]
	if not ok("complete actual recovery summary",v["recovery_summary"]!=null): rec_write({"start":start,"partial":end}); return
	var summary: Dictionary=v["recovery_summary"]
	eq("same epoch, exactly one actual episode above boot baseline",[rec_obs.epoch,rec_obs.episode_count],[epoch,start["episode_count"]+1])
	eq("whole requested interval committed",[s.world["t"],s.ckpt_t,summary["t_begin"],summary["t_end"],summary["simulated_ticks"],summary["committed_t"],summary["complete"]],[rec_target,rec_target,0,rec_target,rec_target,rec_target,true])
	for fid in cat.field_order: eq("real enabled-field count "+fid,summary["field_ticks"][fid],rec_target if fid in rec_fields else 0)
	eq("no invented online tail or open cash",[v["window60"]["n"],v["window60"]["global_n"],v["window60"]["t_begin"],v["window60"]["t_end"],v["open_cash"]["by_scope"]],[0,0,null,null,RealSession.Observations.zeros()])
	eq("new online segment once",v["segment_id"],2)
	eq("latest actual explicitly recovery final second",[v["latest_step"]["source"],v["latest_step"]["t_begin"],v["latest_step"]["t_end"]],["recovery",rec_target-1,rec_target])
	var sale: String=oracle["cash_total_uC"] if rec_cash else "0"
	var rp: String=oracle["cash_total_uRP"] if rec_cash else "0"
	eq("independent exact recovery income/RP",[summary["by_scope"]["F01"]["sale_income"],summary["by_scope"]["F01"]["research_gain"],s.world["coins_uC"],s.world["rp_uRP"]],[sale,rp,str(2000000000+int(sale)),rp])
	for fid in summary["by_scope"]:
		for kind in summary["by_scope"][fid]:
			if fid=="F01" and kind in ["sale_income","research_gain"]: continue
			eq("no extra expense/aid category "+fid+"/"+kind,summary["by_scope"][fid][kind],"0")
	var batches: Array=rec_obs.rec_accepts.filter(func(x): return x["packet"].get("source")=="recovery")
	eq("actual accepted batch lengths",batches.map(func(x): return x["packet"]["ticks"]),[3600] if rec_target==3600 else [3600,3600,1])
	for row in batches:
		eq("accepted only committed boundary",[row["after"]["recovery_summary"]["committed_t"],row["world_t"]],[row["packet"]["t_end"],row["packet"]["t_end"]])
		eq("whole batch core valid",row["packet"]["valid"],true)
	eq("C0 exactly once",rec_store.rec_log.filter(func(x): return x["candidate"]["t"]==0 and x["candidate"]["catchup"]!=null).size(),1)
	var c0: Dictionary=rec_store.rec_log[0]["candidate"]["catchup"]
	eq("real target/credit/trunc",[c0["target_t"],c0["credit_ms"],c0["trunc_ms"]],[rec_target,rec_target*1000,0])
	# Test the immediately following ONLINE step in this same episode, before UI waits can
	# legitimately deliver a separate platform-resume/zero-credit recovery.
	if not ok("ready fixed target before one real online step",s.state=="ready" and s.world["t"]==rec_target and not s.resume_hint): return
	var before_online: Dictionary=rec_snapshot()
	if not await d3_step(): return
	var online: Dictionary=rec_snapshot()
	eq("no intervening recovery before next online publication",rec_obs.episode_count,start["episode_count"]+1)
	eq("only subsequent real online second counts",[online["view"]["window60"]["n"],online["view"]["window60"]["global_n"],online["view"]["latest_step"]["source"]],[1,1,"online"])
	eq("recovery summary retained after online step",online["view"]["recovery_summary"],summary)
	# Let the real Main consume its complete episode; readers only inspect.
	var deliver_start: int=Time.get_ticks_msec()
	while m.recovery_records.is_empty() and Time.get_ticks_msec()-deliver_start<5000: await process_frame
	eq("one full job notification, not one tail second",[m.recovery_records.size(),m.recovery_records[0]["ticks"] if not m.recovery_records.is_empty() else -1],[1,rec_target])
	eq("main sole recovery consumer",s._completed_recoveries,[])
	ok("main read probe complete below unchanged P3 limit",not m.pub_delivery_overflow and m.pub_delivery.size()<30)
	ok("two nonconsuming readers saw full result",m.pub_delivery.any(func(x): return x["stage"]=="before_main_take" and x["readers"]!=null and x["readers"]["a"]==x["readers"]["b"] and not x["readers"]["pending_recoveries"].is_empty()))
	m._open_recovery_results()
	ok("real result card whole duration",m.recovery_results.visible and m.recovery_results.info.text.contains(str(rec_target)+" 秒"),m.recovery_results.info.text)
	var card := {"text":m.recovery_results.info.text,"records":m.recovery_records.duplicate(true),"picture":await shot("REC-"+job+"-whole-result")}
	m.recovery_results.close()
	await frames(2)
	eq("only actual requested ticks plus one online",rec_obs.rec_count,rec_target+1)
	eq("unchanged final budget",s.budget_us,8000)
	ok("bounded changed records",not rec_overflow)
	ok("bounded real platform notifications",not m.rec_notification_overflow)
	rec_stream.flush()
	rec_write({"start":start,"first_terminal":reached,"retries":retries,"end":end,"result_card":card,"deliveries":m.pub_delivery.duplicate(true),"before_online":before_online,"next_online":online,"after_presentation":rec_snapshot(),"pumps":pumps,"elapsed_recovery_ms":Time.get_ticks_msec()-wait_start})
	done.append(job)
