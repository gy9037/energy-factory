extends "res://tests/formal/ft08_d3a1_runner.gd"
## IR-D3a1-01 only: isolated upgrade/research invalidation, without an earlier move.


func _main(out: String) -> void:
	var started := Time.get_ticks_msec()
	record_dir=out.get_base_dir(); cur="IR-D3a1-01 setup"
	if not ok("bounded supplement job",job=="ir01"): _finish(out,started); return
	if not ok("isolated paths",scratch.is_absolute_path() and screens.is_absolute_path() and screens.begins_with(record_dir+"/")): _finish(out,started); return
	var loaded: Dictionary=Catalog.load_dir()
	if not ok("fixed content",loaded["ok"]): _finish(out,started); return
	cat=loaded["catalog"]; wall_ms=WorldStore._now_ms()
	DirAccess.make_dir_recursive_absolute(screens)
	for command in ["upgrade","research"]:
		if not await ir01_case(command):
			await unmount(); _finish(out,started); return
	await unmount()
	cur="IR-D3a1-01 completion"
	eq("exactly two independent cases",records.size(),2)
	eq("two independent mounts",observer_mounts.size(),2)
	done.append("ir01")
	eq("job reached end",done,[job])
	_finish(out,started)


func ir01_snapshot(id: int) -> Dictionary:
	var d: Dictionary=World.device(m.session.world,id)
	return {"world":m.session.world.duplicate(true),"checkpoint":m.session.ckpt_t,
		"step":m.session.last_step.duplicate(true),"view":m.session.observation_view("F01",id),
		"current_rates":m.session.eco.rates(m.session.world["researched"])["kind"][d["kind"]][d["level"]].duplicate(true),
		"events":m.session.cash_events(null,64),"state":m.session.state,
		"trace":m.session.request_trace.duplicate(true),"health":m.session.observer_health(),
		"clocks":{"wall_ms":wall_ms,"mono_us":mono_us,"resume_hint":m.session.resume_hint}}


func ir01_case(command: String) -> bool:
	# Both seeds contain T1-01/T2-00 prerequisites, but NOT the T2-02 purchase under test.
	# All fixture construction precedes boot; no structural command is made after sampling.
	if not await d3_mount("IR01-"+command,d3_seed("",["T2-00"])): return false
	var id := 1 if command=="upgrade" else 2
	var kind := "G1" if command=="upgrade" else "C1"
	if not ok("selected fixture exists",World.device(m.session.world,id).get("kind")==kind): return false
	eq("fresh boot T0",m.session.world["t"],0)
	eq("research not already bought",m.session.world["researched"].has("T2-02"),false)
	var boot: Dictionary=ir01_snapshot(id)
	# A real focus-in notification may leave resume_hint set after mount. Consume that hint
	# through the real Session.frame at frozen clocks, before granting the first online second.
	# No private clock/job/observation field is written, and no sample is fabricated.
	m.session.frame()
	var settled_boot: Dictionary=ir01_snapshot(id)
	if not ok("zero-time boot pump leaves T0 ready",m.session.world["t"]==0 and m.session.state=="ready",settled_boot["clocks"]): return false
	eq("zero-time boot pump has no sample",settled_boot["view"]["latest_step"],null)
	eq("zero-time boot pump consumes resume hint",settled_boot["clocks"]["resume_hint"],false)
	if not await d3_step(): return false
	var before: Dictionary=ir01_snapshot(id)
	var b: Dictionary=before["view"]
	if not ok("real baseline selected sample present",b["latest_step"]!=null and b["latest_step"]["selected_actual"]!=null): return false
	var ba: Dictionary=b["latest_step"]["selected_actual"]
	eq("baseline sample valid",ba["completeness"]["status"],"valid")
	eq("baseline root valid",b["completeness"]["status"],"valid")
	eq("baseline source/config/rates",[ba["sample_t"],ba["source"],ba["config_version"],ba["rates_version"]],[0,"online",1,1])
	if not ok("hard precondition: online valid baseline",ba["completeness"]["status"]=="valid" and b["completeness"]["status"]=="valid" and ba["source"]=="online"):
		d3_save({"command":command,"boot":boot,"settled_boot":settled_boot,"before":before,"incomplete":true})
		return false
	eq("baseline no preceding side effect",before["trace"].size(),0)
	eq("baseline hand integer actual",int(ba["values"]["out_mE" if command=="upgrade" else "cap_mH"]),24000 if command=="upgrade" else 3000)
	var args: Array=[id,0] if command=="upgrade" else ["T2-02"]
	var reply: Dictionary=d3_submit(command,args)
	# Deliberately no await/frame/UI refresh between the real submit and this DTO capture.
	var changed: Dictionary=ir01_snapshot(id)
	var c: Dictionary=changed["view"]
	if not ok("single real command accepted",reply["ok"],reply):
		d3_save({"command":command,"args":args,"before":before,"return":reply,"before_next_step":changed})
		return false
	var ca: Dictionary=c["latest_step"]["selected_actual"]
	eq("command did not advance business time",[changed["world"]["t"],c["world_t"]],[1,1])
	# Session.last_step is an internal transient cleared by a command commit. The retained
	# historical contract is latest_step/selected_actual in the public DTO, asserted below.
	for key in ["device_id","kind","sample_t","source","publication_id","config_version","rates_version","scope","values"]:
		eq("old selected sample unchanged: "+key,ca[key],ba[key])
	for key in ["field","source","publication_id","t_begin","t_end","phase","metrics"]:
		eq("old field sample unchanged: "+key,c["latest_step"][key],b["latest_step"][key])
	eq("command has separate publication",c["publication_id"],b["publication_id"]+1)
	eq("old selected actual stale",ca["completeness"]["status"],"stale")
	eq("old field actual stale",c["latest_step"]["completeness"]["status"],"stale")
	for key in ["status","device_projection_status","page_projection_status"]:
		eq("root derived stale: "+key,c["completeness"][key],"stale")
	eq("core remains valid",c["completeness"]["core_status"],"valid")
	eq("only intended version changed",[c["current_config"]["config_version"],c["current_config"]["rates_version"]],[2,1] if command=="upgrade" else [1,2])
	var old_d: Dictionary=World.device(before["world"],id)
	var new_d: Dictionary=World.device(changed["world"],id).duplicate(true)
	if command=="upgrade":
		eq("current selected L0 to L1",[b["current_config"]["selected"]["level"],c["current_config"]["selected"]["level"]],[0,1])
		new_d["level"]=old_d["level"]
		eq("upgrade changes only level on selected device",new_d,old_d)
		eq("upgrade leaves research set",changed["world"]["researched"],before["world"]["researched"])
		eq("current hand rated power changes",[before["current_rates"]["power"][1],changed["current_rates"]["power"][1]],[24000,31200])
	else:
		eq("research leaves all devices untouched",changed["world"]["devices"],before["world"]["devices"])
		eq("research leaves field structure untouched",changed["world"]["fields"],before["world"]["fields"])
		var expected_nodes: Array=before["world"]["researched"].duplicate()
		expected_nodes.append("T2-02"); expected_nodes.sort()
		eq("only intended research purchase",changed["world"]["researched"],expected_nodes)
		eq("current hand cooling rate changes",[before["current_rates"]["cool"],changed["current_rates"]["cool"]],[3000,3300])
	var trace: Array=changed["trace"]
	eq("exactly one request entry and exit",trace.size(),2)
	for row in trace:
		eq("only submit observed",row["method"],"submit")
		eq("root request is calibration",row["origin"],"calibration")
		eq("request bound to this isolated case",row["case_id"],cur)
		eq("not queued",row["queue_id"],null)
	if trace.size()==2:
		eq("entry/exit order",[trace[0]["phase"],trace[1]["phase"]],["entry","exit"])
		eq("real command identity",trace[0]["args_summary"],{"cmd":command,"args":{"type":"Array","size":args.size(),"head":args}})
		eq("entry/exit same call",trace[0]["call_serial"],trace[1]["call_serial"])
	ok("pre-step observer healthy",changed["health"]["ok"],changed["health"])
	if not await d3_step():
		d3_save({"command":command,"args":args,"before":before,"return":reply,"before_next_step":changed,"incomplete":true})
		return false
	var after: Dictionary=ir01_snapshot(id)
	var a: Dictionary=after["view"]
	var aa: Dictionary=a["latest_step"]["selected_actual"]
	eq("next real tick published",a["world_t"],2)
	eq("new actual is exactly next sample",[aa["sample_t"],a["latest_step"]["t_begin"],a["latest_step"]["t_end"]],[1,1,2])
	eq("new actual uses current versions",[aa["config_version"],aa["rates_version"]],[c["current_config"]["config_version"],c["current_config"]["rates_version"]])
	eq("new sample publication matches root",aa["publication_id"],a["publication_id"])
	eq("new tick has own publication",a["publication_id"],c["publication_id"]+1)
	eq("next selected actual valid",aa["completeness"]["status"],"valid")
	eq("next field actual valid",a["latest_step"]["completeness"]["status"],"valid")
	eq("next root valid",a["completeness"]["status"],"valid")
	eq("new actual hand integer value",int(aa["values"]["out_mE" if command=="upgrade" else "cap_mH"]),31200 if command=="upgrade" else 3300)
	eq("no second command while publishing",after["trace"],trace)
	ok("next-step observer healthy",after["health"]["ok"],after["health"])
	d3_save({"command":command,"args":args,"selected_id":id,"boot":boot,"settled_boot":settled_boot,"before":before,"return":reply,
		"before_next_step":changed,"after_next_step":after})
	await unmount()
	return true
