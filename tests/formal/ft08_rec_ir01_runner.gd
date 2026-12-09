extends "res://tests/formal/ft08_rec_runner.gd"
## IR-REC-01. Real full recovery -> Main notification -> zero-credit frame -> replacement.
var ir_stages: Array = []


func _main(out: String) -> void:
	if job!="ir01":
		await super._main(out)
		return
	var started := Time.get_ticks_msec()
	record_dir=out.get_base_dir(); cur="IR-REC-01 setup"
	if not ok("isolated paths",scratch.is_absolute_path() and screens.is_absolute_path() and screens.begins_with(record_dir+"/") and oracle_path.is_absolute_path()): _finish(out,started); return
	var loaded: Dictionary=Catalog.load_dir()
	if not ok("fixed catalog",loaded["ok"]): _finish(out,started); return
	cat=loaded["catalog"]; oracle=JSON.parse_string(FileAccess.get_file_as_string(oracle_path))
	if not ok("independent integer oracle",oracle.has("cash_total_uC") and oracle.has("cash_total_uRP")): _finish(out,started); return
	DirAccess.make_dir_recursive_absolute(screens)
	await ir_run()
	if rec_stream!=null: rec_stream.flush(); rec_stream.close()
	if rec_store!=null:
		ok("Store probe bounded",not rec_store.rec_overflow and rec_store.rec_log.size()<=32)
		rec_store.rec_recording=false
	if rec_obs!=null:
		ok("observation/lifecycle probes bounded",not rec_obs.rec_overflow and rec_obs.rec_accepts.size()<=16 and rec_obs.rec_lifecycle.size()<=32)
		rec_obs.rec_recording=false
	await unmount(); cur="IR-REC-01 completion"
	eq("complete targeted sequence",done,["ir01"])
	_finish(out,started)


func ir_record(tag: String) -> Dictionary:
	var snap: Dictionary=rec_snapshot()
	snap["tag"]=tag; ir_stages.append(snap)
	rec_write({"stages":ir_stages.duplicate(true),"deliveries":m.pub_delivery.duplicate(true)})
	return snap


func ir_readers(summary: Dictionary) -> bool:
	var s=m.session
	var before := {"world":s.world.duplicate(true),"notifications":s._completed_recoveries.duplicate(true),"pub":rec_obs.publication_id}
	var a: Dictionary=s.observation_view("F01")
	var b: Dictionary=s.observation_view("F01")
	eq("two readers same trusted DTO",a,b)
	eq("two readers preserve summary origin/categories/accounts",[a["recovery_summary"],b["recovery_summary"]],[summary,summary])
	return eq("two readers never take/mutate business",{"world":s.world,"notifications":s._completed_recoveries,"pub":rec_obs.publication_id},before)


func ir_recover(seconds: int) -> bool:
	var s=m.session; var before_t: int=s.world["t"]
	wall_ms+=seconds*1000; mono_us+=seconds*1000000
	s.frame()
	var started := Time.get_ticks_msec()
	while s.state=="recovering" and Time.get_ticks_msec()-started<165000: await process_frame
	var terminal: Dictionary=ir_record("terminal-"+str(seconds))
	if s.state=="ready" and s.world["t"]==before_t+seconds and s.resume_hint:
		# A real pending application notification can arrive during a long recovery.
		# Preserve the completed point, then let the original frame consume the hint.
		s.frame()
		var resumed: Dictionary=ir_record("terminal-pending-resume-"+str(seconds))
		if not ok("pending original resume retains completed summary",terminal["view"]["recovery_summary"]!=null and resumed["view"]["recovery_summary"]==terminal["view"]["recovery_summary"],{"before":terminal["view"]["recovery_summary"],"after":resumed["view"]["recovery_summary"]}): return false
	return ok("real bounded recovery completes "+str(seconds),s.state=="ready" and s.world["t"]==before_t+seconds and not s.resume_hint,{"state":s.state,"t":s.world["t"]})


func ir_zero(summary: Dictionary,tag: String) -> bool:
	cur="IR-REC-01 "+tag
	var s=m.session
	var before: Dictionary=ir_record(tag+"-before")
	var captures: int=rec_obs.rec_count; var commits: int=rec_store.rec_log.size(); var accepts: int=rec_obs.rec_accepts.size()
	var notifications: int=m.rec_notifications.size()
	# Synthetic application notification through Node's engine dispatcher, not a real OS/HID event.
	# The original Main sets the hint and original Session.frame consumes it; no hint assignment.
	m.notification(MainLoop.NOTIFICATION_APPLICATION_FOCUS_IN)
	if not ok("original Main notification requests resume",s.resume_hint and m.rec_notifications.size()==notifications+1): return false
	s.frame()
	var after: Dictionary=ir_record(tag+"-after")
	eq("zero credit goes through one actual episode",rec_obs.episode_count,before["episode_count"]+1)
	eq("zero credit ready without capture/commit/accept",[s.state,rec_obs.rec_count,rec_store.rec_log.size(),rec_obs.rec_accepts.size()],["ready",captures,commits,accepts])
	eq("zero credit keeps published world/clocks/online/core",[s.world,after["view"]["publication_id"],after["view"]["segment_id"],after["view"]["window60"],after["clocks"]],[before["world"],before["view"]["publication_id"],before["view"]["segment_id"],before["view"]["window60"],before["clocks"]])
	if not ok("zero credit preserves last complete summary verbatim",after["view"]["recovery_summary"]==summary,{"expected":summary,"actual":after["view"]["recovery_summary"]}): return false
	ok("retained source belongs to old completed episode",summary["episode_id"]!=rec_obs.epoch+":"+str(rec_obs.episode_count))
	return ir_readers(summary)


func ir_card(seconds: int,summary: Dictionary,tag: String) -> bool:
	cur="IR-REC-01 "+tag
	var s=m.session; var started := Time.get_ticks_msec()
	while (m.recovery_records.is_empty() or m.recovery_records[0]["ticks"]!=seconds) and Time.get_ticks_msec()-started<5000: await process_frame
	if not ok("Main alone receives one full job "+tag,m.recovery_records.size()==1 and m.recovery_records[0]["ticks"]==seconds and s._completed_recoveries.is_empty()): return false
	m._open_recovery_results()
	if not ok("real result card complete "+tag,m.recovery_results.visible and m.recovery_results.info.text.contains(str(seconds)+" 秒")): return false
	var text_: String=m.recovery_results.info.text
	var picture: Dictionary=await shot("IR-REC-01-"+tag)
	m.recovery_results.close()
	await frames(2)
	eq("close only hides card",m.recovery_results.visible,false)
	eq("card close retains complete summary",s.observation_view("F01")["recovery_summary"],summary)
	ir_record(tag+"-closed")
	d3_save({"tag":tag,"text":text_,"picture":picture,"summary":summary.duplicate(true)})
	return ir_readers(summary)


func ir_run() -> void:
	rec_cash=true; rec_target=3600; cur="IR-REC-01"; nav_case=cur
	if not await d3_mount(cur,rec_seed()): return
	await frames(12); m.session.frame()
	var s=m.session
	if not ok("fresh ready T0",s.state=="ready" and s.world["t"]==0 and not s.resume_hint and s._job_kind=="" and s.queued()==0): return
	var old_store=s.store; rec_store=RecStore.new(cat,s.root)
	if not ok("transparent real Store adoption",rec_store.adopt(old_store,s)): return
	eq("same writer and real superclass",[rec_store.locked,rec_store.token==old_store.token,rec_store.get_script().get_base_script()],[true,true,WorldStore])
	s.store=rec_store
	var old_obs=s.observations; rec_obs=RecObs.new()
	if not ok("transparent real Observations adoption",rec_obs.adopt(old_obs,s)): return
	eq("same real projection and superclass",[rec_obs.projection,rec_obs.get_script().get_base_script()],[old_obs.projection,RealSession.Observations])
	s.observations=rec_obs
	rec_tick_path=record_dir.path_join("ticks.jsonl"); rec_stream=FileAccess.open(rec_tick_path,FileAccess.WRITE); rec_obs.rec_stream=rec_stream
	if not ok("isolated stream",rec_stream!=null): return
	m.pub_readers=func(): return {"a":s.observation_view("F01"),"b":s.observation_view("F01"),"pending_recoveries":s._completed_recoveries.duplicate(true)}
	s.changed.connect(func():
		if rec_changes.size()>=64: rec_overflow=true
		else: rec_changes.append(rec_snapshot()))
	var start: Dictionary=ir_record("fresh-before-full")
	if not await ir_recover(3600): return
	var full: Dictionary=ir_record("full3600")
	var old: Dictionary=full["view"]["recovery_summary"]
	if not ok("real full3600 exists",old!=null and old["simulated_ticks"]==3600 and old["complete"]): return
	eq("first episode exact origin and span",[old["episode_id"],old["t_begin"],old["t_end"],old["committed_t"]],[rec_obs.epoch+":"+str(start["episode_count"]+1),0,3600,3600])
	eq("independent nonzero classified history",[old["by_scope"]["F01"]["sale_income"],old["by_scope"]["F01"]["research_gain"],old["opening"],old["closing"]],[oracle["cash_total_uC"],oracle["cash_total_uRP"],{"coins_uC":"2000000000","rp_uRP":"0"},{"coins_uC":"2448200000","rp_uRP":"360000000"}])
	if not ir_zero(old,"zero-after-full3600"): return
	if not await ir_card(3600,old,"retained3600"): return
	if not ir_zero(old,"zero-after-card-close"): return
	var accepted_before: int=rec_obs.rec_accepts.size()
	var episode_before: int=rec_obs.episode_count
	if not await ir_recover(7201): return
	var replaced: Dictionary=ir_record("new-full7201")
	var current: Dictionary=replaced["view"]["recovery_summary"]
	if not ok("new successful recovery replaces old",current!=null and current["episode_id"]!=old["episode_id"]): return
	eq("new actual episode/range",[current["episode_id"],current["t_begin"],current["t_end"],current["simulated_ticks"],current["committed_t"],current["complete"]],[rec_obs.epoch+":"+str(episode_before+1),3600,10801,7201,10801,true])
	eq("new episode zero categories not old income carried forward",current["by_scope"],RealSession.Observations.zeros())
	eq("new opening/closing actual accounts",[current["opening"],current["closing"]],[old["closing"],old["closing"]])
	var new_accepts: Array=rec_obs.rec_accepts.slice(accepted_before)
	var batches: Array=new_accepts.filter(func(a): return a["packet"].get("source")=="recovery")
	eq("three actual committed batches",batches.map(func(a): return [a["packet"]["ticks"],a["world_t"]]),[[3600,7200],[3600,10800],[1,10801]])
	for a in new_accepts:
		if a["packet"].is_empty(): eq("C0 alone retains last complete source",a["after"]["recovery_summary"],old)
	for i in batches.size():
		var r: Dictionary=batches[i]["after"]["recovery_summary"]
		eq("each real successful batch publishes current source",[r["episode_id"],r["t_begin"],r["t_end"],r["simulated_ticks"],r["committed_t"]],[current["episode_id"],3600,batches[i]["world_t"],[3600,7200,7201][i],batches[i]["world_t"]])
		eq("each batch correct new classified totals/accounts",[r["by_scope"],r["opening"],r["closing"]],[RealSession.Observations.zeros(),old["closing"],old["closing"]])
	if not ir_zero(current,"zero-after-replacement"): return
	if not await d3_step(): return
	eq("next real online keeps latest complete summary",[s.observation_view("F01")["recovery_summary"],s.observation_view("F01")["window60"]["n"]],[current,1])
	if not await ir_card(7201,current,"replaced7201"): return
	ir_record("final")
	eq("exact actual captures no zero-credit tick",rec_obs.rec_count,10802)
	ok("no unexpected repair/aid/bankruptcy",rec_obs.rec_unexpected_events.is_empty())
	ok("all probes bounded",not rec_overflow and not m.pub_delivery_overflow and m.pub_delivery.size()<30 and not m.rec_notification_overflow)
	eq("production budget retained",s.budget_us,8000)
	done.append("ir01")
