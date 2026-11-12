extends "res://tests/formal/ft08_d3a1_runner.gd"
## LIFE only. Actual Main/Session/Store and clocks; no assigned lifecycle/job/observation state.
const LifeStore = preload("res://tests/formal/ft08_life_store_probe.gd")
const LifeCodec = preload("res://src/formal/save/codec.gd")
const LifeProgress = preload("res://src/formal/model/progress.gd")
const LifeMain = preload("res://tests/formal/ft08_rec_main_probe.gd")
var life_spy
var life_partial: Array=[]
var life_comparisons: Array=[]
var life_aux: SubViewport


func pin_clocks(s) -> void:
	super.pin_clocks(s)
	var counter := [0]
	s.nonce_bytes=func():
		counter[0]+=1
		var b := PackedByteArray(); b.resize(16); b.fill(counter[0])
		return b


func _add_main(v: SubViewport,recording: bool=true):
	var fm=LifeMain.new(); fm.autostart=false
	_register_observer_mount(fm,recording)
	if recording: fm.session_factory=func(): return RecordingSession.new()
	v.add_child(fm); fm.input.clock=func(): return now_ms
	fm.session_hook=pin_clocks
	return fm


func _main(out: String) -> void:
	var started := Time.get_ticks_msec(); record_dir=out.get_base_dir(); cur="LIFE setup"
	if not ok("six LIFE jobs only",job in ["readonly","bankrupt","recovery_halt","round_fail","round_ok","reload"]): _finish(out,started); return
	if not ok("absolute isolated LIFE paths",scratch.is_absolute_path() and screens.begins_with(record_dir+"/") and oracle_path.is_absolute_path()): _finish(out,started); return
	var lr: Dictionary=Catalog.load_dir()
	if not ok("catalog",lr["ok"]): _finish(out,started); return
	cat=lr["catalog"]; oracle=JSON.parse_string(FileAccess.get_file_as_string(oracle_path))
	if not ok("independent LIFE oracle",oracle.get("scope")=="LIFE" and oracle.has("initial_coins_uC")): _finish(out,started); return
	DirAccess.make_dir_recursive_absolute(screens)
	match job:
		"readonly": await life_readonly()
		"bankrupt": await life_bankrupt()
		"recovery_halt": await life_recovery_halt()
		"round_fail": await life_round_fail()
		"round_ok": await life_round_ok()
		"reload": await life_reload()
	if life_spy!=null: life_spy.life_recording=false
	if life_aux!=null:
		_archive_observer_mount(life_aux.get_child(0)); root.remove_child(life_aux); life_aux.free(); life_aux=null
	await unmount()
	cur="LIFE completion"; eq("job completed",done,[job])
	d3_save({"partial":life_partial,"comparisons":life_comparisons,"complete":done})
	_finish(out,started)


func life_bind(tag: String) -> void:
	d3_serial+=1
	if m.session.get_script()==RecordingSession: m.session.observe_event(nav_case,"LIFE/%d/%s" % [d3_serial,tag],"calibration")


func life_files(dir: String) -> Dictionary:
	var out := {}
	for name in DirAccess.get_files_at(dir): out[name]=FileAccess.get_sha256(dir.path_join(name))
	for name in DirAccess.get_directories_at(dir): out[name+"/"]=life_files(dir.path_join(name))
	return out


func life_snapshot(s=null) -> Dictionary:
	if s==null: s=m.session
	return {"world":s.world.duplicate(true),"state":s.state,"checkpoint":s.ckpt_t,"last_saved_seq":s.last_saved_seq,
		"view":s.observation_view("F01"),"events":s.cash_events(null,64),"step":s.last_step.duplicate(true),
		"pending":s.pending.duplicate(true),"pending_new_round":s.pending_new_round,"packet":s._obs_pending.duplicate(true),
		"I":s.layout_issued.duplicate(true),"layout_pending":s.layout_pending.duplicate(true),"queue":s._queue.duplicate(true),
		"queue_results":s._queue_results.duplicate(true),"progress":s.progress(),"job":s.tick_job(),
		"epoch":s.observations.epoch,"obs_instance":s.observations.get_instance_id(),"store_instance":s.store.get_instance_id(),
		"clocks":{"wall":s.wall_clock.call(),"mono":s.mono_clock.call()},"files":life_files(s.root),"budget_us":s.budget_us}


func life_record(tag: String,s=null) -> Dictionary:
	var data: Dictionary=life_snapshot(s); data["tag"]=tag
	life_partial.append(data)
	d3_save({"stages":life_partial.duplicate(true)})
	return data


func life_seed() -> Dictionary:
	var w: Dictionary=d3_seed()
	w["coins_uC"]="2000000000"; w["rp_uRP"]="1234567"
	return w


func life_bad_seed() -> Dictionary:
	var w: Dictionary=life_seed(); w["coins_uC"]="0"; w["first_aid_used"]=1
	for d in w["devices"]:
		if d["kind"]=="G1":
			d["status"]="normal_expired"; d["life_ms"]=0; d["expired_t"]=w["t"]
	return w


func life_mount(tag: String,w: Dictionary,recording: bool=true,expected: String="ready") -> bool:
	await unmount(); cur=tag; nav_case=tag
	if not ok("nonempty legal seed",not w.is_empty() and World.validate(cat,w).is_empty(),World.validate(cat,w)): return false
	wall_ms=int(w["wall_consumed_ms"]); mono_us=0
	var dir := fresh(tag); DirAccess.make_dir_recursive_absolute(dir)
	var st=WorldStore.new(cat,dir); st.open(); var r: Dictionary=st.commit(w); st.close()
	if not ok("real seed commit",r["ok"],r): return false
	await mount(dir,Vector2i(1280,720),150,recording,"day")
	sv.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	await frames(12); m.session.frame(); life_bind("boot")
	eq("unchanged production budget",m.session.budget_us,8000)
	return ok("fresh real boot "+expected,m.session.state==expected and not m.session.resume_hint,{"state":m.session.state,"hint":m.session.resume_hint})


func life_readers(s=null) -> bool:
	if s==null: s=m.session
	var before: Dictionary=life_snapshot(s)
	var a: Dictionary=s.observation_view("F01"); var b: Dictionary=s.observation_view("F01")
	eq("two simultaneous readers same public DTO",a,b)
	return eq("readers preserve business, pending, I, queue, published stats and files",life_snapshot(s),before)


func life_replay(s,receipt: Dictionary) -> bool:
	var before: Dictionary=life_snapshot(s)
	if s.get_script()==RecordingSession: s.observe_event(nav_case,"LIFE/replay/"+str(d3_serial),"calibration")
	var r: Dictionary=s.layout_apply(receipt["field"],receipt["nonce"],receipt["quote_key"])
	if not ok("actual L replay succeeds read-only",r["ok"] and r["replayed"],r): return false
	eq("replay returns original receipt",r["receipt"],receipt)
	eq("replay changes no world/files/cash/pending",life_snapshot(s),before)
	d3_save({"replay_return":r,"original":receipt,"before":before,"after":life_snapshot(s)})
	return true


func life_make_receipt() -> Dictionary:
	life_bind("build-receipt-target")
	var id: int=m.session.world["next_device_id"]
	var built: Dictionary=m.session.submit("build",["F01","C1",9,9,0])
	if not ok("real receipt target build",built["ok"],built): return {}
	var q: Dictionary=m.session.sell_quote("F01",id)
	if not ok("real target quote",q["ok"],q): return {}
	life_bind("issue-receipt")
	var issue: Dictionary=m.session.sell_issue_nonce("F01",id,q["quote"]["quote_key"])
	if not ok("actual nonce",issue["ok"],issue): return {}
	life_bind("apply-receipt")
	var applied: Dictionary=m.session.sell_apply("F01",id,issue["nonce"],q["quote"]["quote_key"])
	if not ok("actual committed sale receipt",applied["ok"] and not applied["replayed"],applied): return {}
	return m.session.world["layout_txn_log"].back().duplicate(true)


func life_opening(s=null) -> bool:
	if s==null: s=m.session
	var v: Dictionary=s.observation_view("F01")
	eq("new lifetime zero online samples and no history",[v["window60"]["n"],v["window60"]["global_n"],s.cash_events(null,64)["events"],v["recovery_summary"]],[0,0,[],null])
	return eq("new lifetime opens trusted accounts",v["window60"]["opening"],{"coins_uC":s.world["coins_uC"],"rp_uRP":s.world["rp_uRP"]})


func life_history() -> bool:
	# Positive old-summary precondition: two genuine recovered ticks, then an online sample.
	var s=m.session; var begin: int=s.world["t"]
	wall_ms+=2000; mono_us+=2000000
	m.notification(MainLoop.NOTIFICATION_APPLICATION_FOCUS_IN)
	if not ok("original Main notification requests real recovery",s.resume_hint): return false
	s.frame()
	var started := Time.get_ticks_msec()
	while s.state=="recovering" and Time.get_ticks_msec()-started<30000: await process_frame
	var summary=s.observation_view("F01")["recovery_summary"]
	if not ok("real nonempty completed history before reset",s.state=="ready" and s.world["t"]==begin+2 and summary!=null and summary["simulated_ticks"]==2 and summary["complete"]): return false
	if s.resume_hint: s.frame() # original zero-credit check, never clear the hint by assignment
	if not await d3_step(): return false
	return ok("old recovery and online window coexist",s.observation_view("F01")["recovery_summary"]==summary and s.observation_view("F01")["window60"]["n"]==1)


func life_issue_pending() -> bool:
	var s=m.session; var items: Array=[]
	for d in s.world["devices"]:
		if d["field"]=="F01": items.append({"kind":d["kind"],"x":d["x"],"y":d["y"],"rot":d["rot"]})
	var q: Dictionary=s.layout_quote("F01",items)
	if not ok("real unchanged-layout quote",q["ok"],q): return false
	life_bind("issue-unconfirmed-I")
	var issue: Dictionary=s.layout_issue_nonce("F01",items,q["quote_key"])
	return ok("actual unconfirmed I nonempty",issue["ok"] and s.layout_issued.size()==1,issue)


func life_compare(tag: String,a: Dictionary,b: Dictionary) -> void:
	# Identical fixture/clock/deterministic nonce. No business world field is excluded.
	var x := {"world":a["world"],"state":a["state"],"checkpoint":a["checkpoint"],"pending":a["pending"],"I":a["I"],"queue":a["queue"],"pending_new_round":a["pending_new_round"]}
	var y := {"world":b["world"],"state":b["state"],"checkpoint":b["checkpoint"],"pending":b["pending"],"I":b["I"],"queue":b["queue"],"pending_new_round":b["pending_new_round"]}
	eq("default Session exact full business control "+tag,x,y)
	life_comparisons.append({"tag":tag,"recording":x,"default":y,"excluded_from_business_comparison":["DTO epoch/cursor/publication metadata compared by lifecycle oracle separately","Store/Observations instance IDs","root paths/files/writer token hashes"],"world_exclusions":[]})


func life_readonly() -> void:
	var seed_: Dictionary=life_seed(); var controls: Array=[]
	for recording in [true,false]:
		var suffix := "recording" if recording else "default"
		if not await life_mount("L-RO-writer-"+suffix,seed_,recording): return
		var receipt: Dictionary=life_make_receipt()
		if receipt.is_empty(): return
		var writer=m.session; var dir: String=writer.root
		life_aux=SubViewport.new(); life_aux.size=Vector2i(1280,720); root.add_child(life_aux)
		var reader=_add_main(life_aux,recording); reader.boot(PackedStringArray(["--verification-dir="+dir]))
		await frames(12)
		var s=reader.session
		if s.get_script()==RecordingSession: s.observe_event(cur,"LIFE/readonly","calibration")
		if not ok("real second Session lock-conflict readonly",s.state=="readonly" and s.lock_conflict and not s.store.locked): return
		life_opening(s); var ro: Dictionary=life_record("readonly-loaded",s)
		var future := [wall_ms+900000,mono_us+900000000]
		s.wall_clock=func(): return future[0]
		s.mono_clock=func(): return future[1]
		for i in 4: s.frame()
		life_readers(s)
		var refused: Dictionary=s.submit("priority",["F01","sale"])
		eq("readonly original refusal",d3_codes(refused),["READ_ONLY"])
		if not life_replay(s,receipt): return
		var after: Dictionary=life_record("readonly-after-future-clock",s)
		eq("readonly wall cannot create samples/write",[after["world"],after["view"],after["events"],after["files"]],[ro["world"],ro["view"],ro["events"],ro["files"]])
		# A fresh reader for takeover keeps its own clock at the trusted anchor.
		_archive_observer_mount(reader); root.remove_child(life_aux); life_aux.free(); life_aux=null
		life_aux=SubViewport.new(); life_aux.size=Vector2i(1280,720); root.add_child(life_aux)
		reader=_add_main(life_aux,recording); reader.boot(PackedStringArray(["--verification-dir="+dir])); await frames(3)
		s=reader.session; var before: Dictionary=life_record("takeover-before-writer-exit",s)
		await unmount() # only our writer exits normally; releases the actual lock
		m=reader; sv=life_aux; life_aux=null; nav_case="L-TK-"+suffix
		if not ok("writer released before takeover",not DirAccess.dir_exists_absolute(dir.path_join("writer.lock"))): return
		life_bind("takeover"); s.takeover(PackedStringArray(["--verification-dir="+dir])); await frames(12); s.frame()
		if not ok("real takeover ready and owns lock",s.state=="ready" and s.store.locked and not s.lock_conflict): return
		life_opening(s)
		ok("takeover creates new epoch and actual objects",s.observations.epoch!=before["epoch"] and s.observations.get_instance_id()!=before["obs_instance"] and s.store.get_instance_id()!=before["store_instance"])
		if not life_replay(s,receipt): return
		controls.append(life_record("takeover-success"))
	life_compare("takeover",controls[0],controls[1])
	await unmount()
	# No trusted generation: real writer holds an empty root; no bad save is fabricated.
	cur="L-BLOCK"; nav_case=cur; var emptydir := fresh(cur); DirAccess.make_dir_recursive_absolute(emptydir)
	var holder=WorldStore.new(cat,emptydir); holder.open()
	await mount(emptydir,Vector2i(1280,720),150,true); life_bind("blocked")
	var v: Dictionary=m.session.observation_view("F01")
	eq("actual no-trusted blocked",[m.session.state,v["ok"],v["current_config"],v["latest_step"],v["window60"],v["open_cash"],v["recovery_summary"]],["blocked",false,null,null,null,null,null])
	life_record("blocked-no-trusted"); holder.close(); await unmount()
	cur="L-RO-seq"; nav_case=cur
	var w: Dictionary=seed_.duplicate(true); w["seq"]=9007199254740991
	var maxdir := fresh(cur); DirAccess.make_dir_recursive_absolute(maxdir)
	var f := FileAccess.open(maxdir.path_join("world-9007199254740991.json"),FileAccess.WRITE); f.store_buffer(LifeCodec.envelope_bytes(w)); f.close()
	await mount(maxdir,Vector2i(1280,720),150,true); life_bind("non-lock-takeover")
	var old: Dictionary=life_record("seq-readonly-before")
	m.session.takeover(PackedStringArray(["--verification-dir="+maxdir]))
	eq("non-lock readonly takeover no-op",[m.session.state,m.session.lock_conflict,m.session.store.locked],["readonly",false,false])
	eq("non-lock takeover preserves everything",life_snapshot(),_life_without_tag(old))
	life_record("seq-readonly-after"); done.append(job)


func _life_without_tag(snap: Dictionary) -> Dictionary:
	var copy: Dictionary=snap.duplicate(true); copy.erase("tag"); return copy


func life_freeze(tag: String) -> bool:
	var s=m.session; var before: Dictionary=life_record(tag+"-before")
	wall_ms+=900000; mono_us+=900000000
	for i in 4: s.frame()
	life_bind(tag+"-refused"); var r: Dictionary=s.submit("priority",["F01","sale"])
	eq("original "+s.state+" refusal",d3_codes(r),["BANKRUPT"] if s.state=="bankrupt" else ["HALTED"])
	life_readers()
	var after: Dictionary=life_record(tag+"-after")
	for key in ["world","view","events","pending","pending_new_round","packet","I","layout_pending","queue","files"]: eq(tag+" frozen "+key,after[key],before[key])
	return true


func life_to_bankrupt() -> bool:
	wall_ms+=1000; mono_us+=1000000; m.session.frame()
	var started := Time.get_ticks_msec()
	while m.session.state=="ready" and Time.get_ticks_msec()-started<30000: await process_frame
	return ok("real frame assessment reaches bankrupt",m.session.state=="bankrupt" and m.session.world["bankrupt"]==1 and m.session.world["t"]==1,{"state":m.session.state,"job":m.session.tick_job()})


func life_bankrupt() -> void:
	var seed_: Dictionary=life_seed(); var controls: Array=[]
	for recording in [true,false]:
		if not await life_mount("L-BK-receipt-"+str(recording),seed_,recording): return
		var receipt: Dictionary=life_make_receipt()
		if receipt.is_empty(): return
		var exhausted: Dictionary=m.session.world.duplicate(true)
		exhausted["coins_uC"]="0"; exhausted["first_aid_used"]=1
		for d in exhausted["devices"]:
			if d["kind"]=="G1": d["status"]="normal_expired"; d["life_ms"]=0; d["expired_t"]=exhausted["t"]
		if not await life_mount("L-BK-"+("rec" if recording else "default"),exhausted,recording): return
		var before: Dictionary=life_record("before-real-bankruptcy")
		if not await life_to_bankrupt(): return
		var after: Dictionary=life_record("actual-bankruptcy")
		eq("bankrupt one real zero-flow sample",[after["view"]["window60"]["n"],after["world"]["coins_uC"],after["world"]["rp_uRP"]],[1,"0",seed_["rp_uRP"]])
		if not life_freeze("bankrupt"): return
		if not life_replay(m.session,receipt): return
		controls.append(life_snapshot())
		var loaded: Dictionary=m.session.world.duplicate(true)
		if recording:
			if not await life_mount("L-BK-LOAD",loaded,true,"bankrupt"): return
			life_opening(); life_readers(); life_record("loaded-bankrupt-no-recovery")
	life_compare("bankrupt",controls[0],controls[1]); done.append(job)


func life_recovery_halt() -> void:
	wall_ms=WorldStore._now_ms(); var seed_: Dictionary=World.new_world(cat,wall_ms)
	seed_["researched"]=MakeSave.closure(cat,["T2-00"]); seed_["coins_uC"]="100000000000"
	var en: Dictionary=Cmd.enable_field(cat,seed_,"F02")
	if not ok("legal F02 enable",en["ok"]): return
	seed_=en["world"]; var controls: Array=[]
	for recording in [true,false]:
		if not await life_mount("L-RH-"+("rec" if recording else "default"),seed_,recording): return
		if not life_issue_pending(): return
		var s=m.session; life_spy=LifeStore.new(cat,s.root)
		if not ok("transparent same-writer Store adoption",life_spy.adopt(s.store,s)): return
		eq("real Store superclass",life_spy.get_script().get_base_script(),WorldStore)
		s.store=life_spy; life_spy.life_target=3601; life_spy.life_fail=true
		life_record("before-real-C0"); wall_ms+=3601000; mono_us+=3601000000; s.frame()
		var running: Dictionary={}; var started := Time.get_ticks_msec(); var pumps := 0
		while s.state=="recovering" and Time.get_ticks_msec()-started<165000:
			if running.is_empty() and s.progress()["running"]>0:
				running=life_record("real-uncommitted-running")
			await process_frame; pumps+=1
		if not ok("real cross-frame running was observed",not running.is_empty(),running): return
		eq("uncommitted running not yet published",[running["world"]["t"],running["view"]["recovery_summary"]["simulated_ticks"] if running["view"]["recovery_summary"]!=null else 0],[0,0])
		if not ok("real tail write failure HALTED",s.state=="halted",s.state): return
		var halted: Dictionary=life_record("tail-HALTED")
		eq("only successful first batch is public",[s.world["t"],s.ckpt_t,halted["view"]["recovery_summary"]["committed_t"],halted["view"]["recovery_summary"]["simulated_ticks"]],[3600,3600,3600,3600])
		eq("one real pending tail",[s.pending["t"],s._obs_pending["ticks"]],[3601,1])
		# Fixed target clocks in HALTED: no artificial next catch-up upon retry.
		life_bind("halt-refusal"); var refused: Dictionary=s.submit("priority",["F01","sale"])
		eq("HALTED refusal",d3_codes(refused),["HALTED"])
		for i in 4: s.frame()
		life_readers(); eq("HALTED frozen complete boundary",life_snapshot(),_life_without_tag(halted))
		life_spy.life_fail=false; life_bind("retry-tail"); var reply: Dictionary=s.retry()
		if not ok("actual retry succeeds",reply["ok"] and s.state=="ready",reply): return
		var completed: Dictionary=life_record("tail-retry-success")
		eq("whole recovery once; no online tail",[s.world["t"],completed["view"]["recovery_summary"]["simulated_ticks"],completed["view"]["window60"]["n"]],[3601,3601,0])
		for fid in ["F01","F02"]: eq("real per-field recovered seconds "+fid,completed["view"]["recovery_summary"]["field_ticks"][fid],3601)
		life_bind("retry-no-pending"); eq("second retry cannot commit",d3_codes(s.retry()),["NOTHING_TO_RETRY"])
		if not await d3_step(): return
		eq("next online alone counts",s.observation_view("F01")["window60"]["n"],1)
		controls.append(life_snapshot())
		d3_save({"real_return":reply,"store_commits":life_spy.life_log,"pumps":pumps,"overflow":life_spy.life_overflow})
		ok("bounded Store probe",not life_spy.life_overflow)
		life_spy.life_recording=false; life_spy=null
	life_compare("recovery_halt",controls[0],controls[1]); done.append(job)


func life_new_round_checks(before: Dictionary) -> bool:
	var s=m.session; var w: Dictionary=s.world; var v: Dictionary=s.observation_view("F01"); var old: Dictionary=before["world"]
	eq("new round exact t/round/coins/RP",[w["t"],w["round_index"],w["coins_uC"],w["rp_uRP"]],[old["t"],old["round_index"]+1,oracle["initial_coins_uC"],old["rp_uRP"]])
	for k in ["researched","achievements","next_device_id","layout_txn_log"]: eq("new round preserves "+k,w[k],old[k])
	for k in ["v","completed","skipped","seen_help","guided","resume_id"]: eq("new round keeps tutorial "+k,w["tutorial"][k],old["tutorial"][k])
	eq("new round resets tutorial facts",w["tutorial"]["facts"],LifeProgress.default_facts(cat.field_order,w["round_index"]))
	eq("new round clears devices, aid, bankruptcy, recovery job",[w["devices"],w["first_aid_used"],w["bankrupt"],w["catchup"]],[[],0,0,null])
	for i in w["fields"].size():
		var f: Dictionary=w["fields"][i]; var previous: Dictionary=old["fields"][i]
		eq("field reset and priority kept "+f["id"],[f["enabled"],f["expansions_bought"],f["paused"],f["auto_maint"],f["priority"],f["field_rev"]],[f["id"]=="F01",[],false,false,previous["priority"],previous["field_rev"]+1])
	ok("successful new round creates epoch",v["epoch"]!=before["epoch"])
	life_opening(); life_readers()
	return true


func life_round_fail() -> void:
	var seed_: Dictionary=life_seed(); var controls: Array=[]
	for recording in [true,false]:
		if not await life_mount("L-NF-"+("rec" if recording else "default"),seed_,recording): return
		var receipt: Dictionary=life_make_receipt()
		if receipt.is_empty(): return
		if not await life_history(): return
		if not life_issue_pending(): return
		var s=m.session; var before: Dictionary=life_record("old-window-before-failed-round")
		s.store.fault={"write":true}; life_bind("new-round-write-fail")
		var failed: Dictionary=s.new_round(); var halted: Dictionary=life_record("failed-round-HALTED")
		if not ok("real new round fails in HALTED",not failed["ok"] and s.state=="halted" and s.pending_new_round,failed): return
		eq("failed new round preserves actual unconfirmed I",halted["I"],before["I"])
		for key in ["world","view","events"]:
			# root state is intentionally HALTED; compare old window/publication payload explicitly.
			if key=="view":
				for vk in ["epoch","publication_id","window60","open_cash","recovery_summary"]: eq("failed round preserves "+vk,halted["view"][vk],before["view"][vk])
			else: eq("failed round preserves "+key,halted[key],before[key])
		life_readers(); var original_pending: Dictionary=s.pending.duplicate(true)
		wall_ms+=5000; s.store.fault={}; life_bind("retry-new-round-later-clock")
		var reply: Dictionary=s.retry()
		if not ok("real new round retry success",reply["ok"] and s.state=="ready",reply): return
		eq("retry rebuilt from later wall",s.world["wall_consumed_ms"],wall_ms)
		ok("new-round retry intentionally rebuilds candidate",s.world["wall_consumed_ms"]!=original_pending["wall_consumed_ms"])
		life_new_round_checks(before)
		eq("successful new round retry clears nonempty old I",s.layout_issued,{})
		if not life_replay(s,receipt): return
		life_bind("retry-after-success"); eq("no pending after one successful reset",d3_codes(s.retry()),["NOTHING_TO_RETRY"])
		controls.append(life_record("round-retry-complete"))
		d3_save({"failed_return":failed,"success_return":reply,"original_pending":original_pending})
	life_compare("round_fail",controls[0],controls[1]); done.append(job)


func life_round_ok() -> void:
	for bankrupt_ in [false,true]:
		var seed_: Dictionary=life_bad_seed() if bankrupt_ else life_seed(); var controls: Array=[]
		for recording in [true,false]:
			if not await life_mount("L-NS-"+str(bankrupt_)+"-"+str(recording),seed_,recording): return
			var receipt: Dictionary={}
			if not bankrupt_:
				receipt=life_make_receipt()
				if receipt.is_empty(): return
				life_bind("save-blueprint"); m.layout_btn.pressed.emit(); await frames(2)
				m.layout_dlg.name_edit.text="LIFE 保留图纸"; m.layout_dlg.save_btn.pressed.emit()
				if not ok("real blueprint saved",m.layout_dlg.bp_id!=null and not bp_files(m.session.root).is_empty()): return
				m.layout_dlg.close_btn.pressed.emit(); await frames(2)
			var blueprint_before: Array=bp_files(m.session.root)
			if bankrupt_ and not await life_to_bankrupt(): return
			if not bankrupt_ and not await life_history(): return
			m.h_select(1)
			eq("real old device selected before new round",m.h_selected(),1)
			var before: Dictionary=life_record("before-successful-new-round")
			life_bind("open-new-round-confirm"); m._open_confirm({"tag":"new_round"}); await frames(2)
			if not ok("real confirmation visible",m.confirm.visible): return
			eq("opening confirmation does not reset",m.session.world,before["world"])
			var text_: String=m.confirm.info.text
			m.confirm.close(); eq("cancel does not reset",m.session.world,before["world"])
			m._open_confirm({"tag":"new_round"}); life_bind("confirm-new-round"); m.confirm.ok_btn.pressed.emit(); await frames(2)
			if not ok("actual Main confirms one round",m.session.state=="ready" and m.session.world["round_index"]==before["world"]["round_index"]+1): return
			life_new_round_checks(before)
			eq("successful Main round clears old device selection",m.h_selected(),0)
			eq("successful round keeps blueprint files",bp_files(m.session.root),blueprint_before)
			if not receipt.is_empty() and not life_replay(m.session,receipt): return
			controls.append(life_record("successful-new-round"))
			d3_save({"confirmation_text":text_,"picture":await shot("LIFE-round-"+str(bankrupt_)+"-"+str(recording))})
		life_compare("round_ok/"+str(bankrupt_),controls[0],controls[1])
	done.append(job)


func life_reload() -> void:
	var seed_: Dictionary=life_seed(); var controls: Array=[]
	for recording in [true,false]:
		if not await life_mount("L-LD-"+str(recording),seed_,recording): return
		var receipt: Dictionary=life_make_receipt()
		if receipt.is_empty(): return
		if not await life_history(): return
		var s=m.session; var dir: String=s.root; var before: Dictionary=life_record("before-shutdown-unsaved-online")
		ok("online world actually ahead of checkpoint",s.world["t"]>s.ckpt_t)
		s.shutdown(); var closed: Dictionary=life_record("actual-shutdown-committed")
		eq("shutdown trusted checkpoint catches up",s.ckpt_t,s.world["t"])
		ok("shutdown commits one generation",s.last_saved_seq>before["last_saved_seq"])
		for i in 2:
			await mount(dir,Vector2i(1280,720),150,recording,"day"); await frames(12); m.session.frame(); life_bind("reload-"+str(i))
			var reopened=m.session
			if not ok("actual trusted reload ready",reopened.state=="ready"): return
			eq("reload exact final trusted world",reopened.world,closed["world"])
			ok("reload different epoch from prior lifetime",reopened.observations.epoch!=before["epoch"])
			life_opening(); life_readers()
			if not life_replay(reopened,receipt): return
			life_record("fresh-reload-"+str(i))
		controls.append(life_snapshot())
	life_compare("reload",controls[0],controls[1]); done.append(job)
