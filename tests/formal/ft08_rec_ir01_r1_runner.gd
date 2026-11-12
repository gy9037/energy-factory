extends "res://tests/formal/ft08_rec_ir01_runner.gd"
## R1: a real committed recovery packet with invalid core is not a zero-credit check.
const R1Codec = preload("res://src/formal/save/codec.gd")


func _main(out: String) -> void:
	if job!="r1":
		await super._main(out)
		return
	var started := Time.get_ticks_msec()
	record_dir=out.get_base_dir(); cur="IR-REC-01-R1 setup"
	if not ok("isolated paths",scratch.is_absolute_path() and screens.is_absolute_path() and screens.begins_with(record_dir+"/") and oracle_path.is_absolute_path()): _finish(out,started); return
	var loaded: Dictionary=Catalog.load_dir()
	if not ok("fixed catalog",loaded["ok"]): _finish(out,started); return
	cat=loaded["catalog"]; oracle=JSON.parse_string(FileAccess.get_file_as_string(oracle_path))
	if not ok("independent integer oracle",oracle.has("ticks")): _finish(out,started); return
	DirAccess.make_dir_recursive_absolute(screens)
	await r1_run()
	if rec_stream!=null: rec_stream.flush(); rec_stream.close()
	if rec_store!=null:
		ok("bounded Store probe",not rec_store.rec_overflow and rec_store.rec_log.size()<=32)
		rec_store.rec_recording=false
	if rec_obs!=null:
		ok("bounded observation probe",not rec_obs.rec_overflow and rec_obs.rec_accepts.size()<=16 and rec_obs.rec_lifecycle.size()<=32)
		rec_obs.rec_recording=false
	await unmount(); cur="IR-REC-01-R1 completion"
	eq("target R1 completed",done,["r1"])
	_finish(out,started)


func r1_run() -> void:
	rec_cash=true; rec_target=3600; cur="IR-REC-01-R1"; nav_case=cur
	if not await d3_mount(cur,rec_seed()): return
	await frames(12); m.session.frame()
	var s=m.session
	if not ok("fresh T0 ready",s.state=="ready" and s.world["t"]==0 and not s.resume_hint and s._job_kind=="" and s.queued()==0): return
	var old_store=s.store; rec_store=RecStore.new(cat,s.root)
	if not ok("transparent Store adoption",rec_store.adopt(old_store,s)): return
	eq("same real writer and superclass",[rec_store.locked,rec_store.token==old_store.token,rec_store.get_script().get_base_script()],[true,true,WorldStore])
	s.store=rec_store
	var old_obs=s.observations; rec_obs=RecObs.new()
	if not ok("transparent Observations adoption",rec_obs.adopt(old_obs,s)): return
	eq("same projection and real superclass",[rec_obs.projection,rec_obs.get_script().get_base_script()],[old_obs.projection,RealSession.Observations])
	s.observations=rec_obs
	rec_tick_path=record_dir.path_join("ticks.jsonl"); rec_stream=FileAccess.open(rec_tick_path,FileAccess.WRITE); rec_obs.rec_stream=rec_stream
	if not ok("isolated stream opened",rec_stream!=null): return
	m.pub_readers=func(): return {"a":s.observation_view("F01"),"b":s.observation_view("F01"),"pending_recoveries":s._completed_recoveries.duplicate(true)}
	s.changed.connect(func():
		if rec_changes.size()>=64: rec_overflow=true
		else: rec_changes.append(rec_snapshot()))
	ir_record("R1-fresh")
	# A short complete nonzero episode makes B's additional money independently observable.
	# The unchanged ir01 job separately retains the complete 3600/7201 chain.
	if not await ir_recover(6): return
	var a_snap: Dictionary=ir_record("R1-A-complete")
	var a: Dictionary=a_snap["view"]["recovery_summary"]
	if not ok("A real complete nonzero history",a!=null and a["complete"] and a["simulated_ticks"]==6): return
	eq("A exact classified six ticks",[a["by_scope"]["F01"]["sale_income"],a["by_scope"]["F01"]["research_gain"],s.world["coins_uC"],s.world["rp_uRP"]],["5400000","3600000","2005400000","3600000"])
	if not ir_readers(a): return
	var episode_before: int=rec_obs.episode_count
	var accept_before: int=rec_obs.rec_accepts.size()
	var commit_before: int=rec_store.rec_log.size()
	rec_obs.fail_core_for_test=true # existing product seam; stepping and saving stay real.
	m.notification(MainLoop.NOTIFICATION_APPLICATION_FOCUS_IN)
	if not ok("original Main requests B recovery",s.resume_hint): return
	wall_ms+=1000; mono_us+=1000000; s.frame()
	var started := Time.get_ticks_msec()
	while s.state=="recovering" and Time.get_ticks_msec()-started<5000: await process_frame
	var b_snap: Dictionary=ir_record("R1-B-ended")
	var v: Dictionary=b_snap["view"]
	if not ok("B real one-second business committed",s.state=="ready" and s.world["t"]==7 and s.ckpt_t==7 and rec_obs.rec_count==7): return
	eq("B exact world money despite core failure",[s.world["coins_uC"],s.world["rp_uRP"]],["2006300000","4200000"])
	var commits: Array=rec_store.rec_log.slice(commit_before)
	eq("B real C0 and one batch both save successfully",commits.map(func(x): return [x["candidate"]["t"],x["result"]["ok"]]),[[6,true],[7,true]])
	var saved: Dictionary=commits.back()["result"]
	var path_: String=s.root.path_join("world-%d.json" % saved["seq"])
	var decoded: Dictionary=R1Codec.decode(cat,FileAccess.get_file_as_bytes(path_))
	eq("B real stored generation passes original Codec",decoded["kind"],"valid")
	if not ok("B decoded stored world is published world",decoded.get("world")==s.world): return
	var saved_copy: String=record_dir.path_join("B-committed-generation.json")
	var f:=FileAccess.open(saved_copy,FileAccess.WRITE); f.store_buffer(FileAccess.get_file_as_bytes(path_)); f.close()
	var accepted: Array=rec_obs.rec_accepts.slice(accept_before).filter(func(x): return x["packet"].get("source")=="recovery")
	eq("one actually accepted B packet invalid only in core",accepted.map(func(x): return [x["packet"]["ticks"],x["packet"]["valid"],x["world_t"]]),[[1,false,7]])
	eq("root gap remains explicit",[v["completeness"]["status"],v["completeness"]["core_status"],v["completeness"]["reasons"].map(func(x): return x["code"])],["gap","gap",["OBS_GAP"]])
	var b=v["recovery_summary"]
	d3_save({"tag":"R1-save-and-gap","saved_generation":saved_copy,"decoded_world":decoded["world"],"A":a,"B_view":v,"accepted_B":accepted})
	if not ok("B stays current incomplete after successful commit",b!=null and b["episode_id"]==rec_obs.epoch+":"+str(episode_before+1) and b["episode_id"]!=a["episode_id"] and b["committed_t"]==7 and not b["complete"],{"A":a,"B":b}): return
	eq("invalid core creates no trusted classified ticks",[b["simulated_ticks"],b["by_scope"]],[0,RealSession.Observations.zeros()])
	eq("B original opening and committed closing",[b["opening"],b["closing"]],[a["closing"],{"coins_uC":"2006300000","rp_uRP":"4200000"}])
	eq("accept-time B already explicit incomplete",accepted[0]["after"]["recovery_summary"],b)
	if not ir_readers(b): return
	ir_record("R1-two-readers-B-incomplete")
	ok("all probes bounded and no unexpected business events",not rec_overflow and not m.pub_delivery_overflow and not m.rec_notification_overflow and rec_obs.rec_unexpected_events.is_empty())
	eq("budget unchanged",s.budget_us,8000)
	done.append("r1")
