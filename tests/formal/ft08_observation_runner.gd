extends "res://tests/formal/ft08_enable_runner.gd"
## Actual Session publications: not synthetic timer buckets. V021-01 uses the real 15th save.
const Obs = preload("res://src/formal/session/observations.gd")
const Big = preload("res://src/formal/session/view_numbers.gd")


func _initialize() -> void:
	var out := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out=a.substr(6)
		if a.begins_with("--scratch="): scratch=a.substr(10)
	var t0 := Time.get_ticks_msec()
	if not scratch.is_absolute_path(): ok("absolute scratch",false); _finish(out,t0); return
	cat=Catalog.load_dir()["catalog"]; eco=Econ.load_dir()["eco"]
	numbers()
	publication()
	checkpoint_fault()
	recovery_capture()
	gaps_and_bounds()
	_finish(out,t0)


func numbers() -> void:
	begin("observation-exact-integers")
	eq("beyond int64 positive",Big.add("9223372036854775807","1"),"9223372036854775808")
	eq("signed expense adds",Big.add("900000","-3000000"),"-2100000")
	eq("gross fee no int64 multiply",Big.micro(9007199254740991),"9007199254740991000000")
	eq("64 digits accepted",Big.add("9".repeat(64),"0"),"9".repeat(64))
	eq("65 digits rejected",Big.add("9".repeat(64),"1"),"")
	for bad in ["-0","00","1.0","","+1"," 1","1e3",true]: ok("reject "+str(bad),not Big.valid(bad))
	eq("integer mean",Big.divide("101",3),"33")


func assert_account(s,label: String) -> void:
	var v: Dictionary=s.observation_view("F01")
	var cash: Dictionary=v["window60"]["by_scope"].duplicate(true)
	Obs.merge_cash(cash,v["open_cash"]["by_scope"])
	ok(label+" exact global balance",Obs.reconciles(v["window60"]["opening"],Obs.balance(s.world),cash),v)


func publication() -> void:
	begin("observation-publication")
	var d := seed_dir("obs-publication",activation_world())
	var s = open(d)
	var v: Dictionary=s.observation_view("F01")
	eq("initial waiting",v["completeness"]["status"],"waiting")
	eq("initial no history",[v["window60"]["n"],v["publication_id"],v["latest_step"]],[0,0,null])
	var disk := gens_bytes(d)
	var untouched: Dictionary=s.world.duplicate(true)
	for i in 3: s.observation_view("F01"); s.cash_events()
	eq("two readers not consumers",s.world,untouched)
	eq("query no IO",gens_bytes(d),disk)
	ok("enable at zero ticks",s.submit("enable_field",["F02"])["ok"])
	v=s.observation_view("F02")
	eq("command not a sample",[v["window60"]["n"],v["window60"]["global_n"]],[0,0])
	eq("actual field enable in open cash",v["open_cash"]["by_scope"]["F02"]["field_enable"],"-2000000000")
	assert_account(s,"zero tick command")
	var pubs: Array=[]
	for i in 61:
		s._online_tick()
		v=s.observation_view("F01")
		pubs.append(v["publication_id"])
		if i in [0,1,58,59,60]:
			eq("window n at "+str(i+1),v["window60"]["n"],mini(i+1,60))
			assert_account(s,"at tick "+str(i+1))
	eq("same seq ticks all published",pubs[1],pubs[0]+1)
	eq("61 whole bucket eviction",[v["window60"]["t_begin"],v["window60"]["t_end"]],[1,61])
	eq("evicted command not retained in 60 window",v["window60"]["by_scope"]["F02"]["field_enable"],"0")
	var other: Dictionary=s.observation_view("F03")
	eq("disabled local n keeps global range",[other["window60"]["n"],other["window60"]["global_n"],other["window60"]["t_begin"],other["window60"]["t_end"]],[0,60,1,61])
	v["window60"]["by_scope"]["F01"]["sale_income"]="999"
	ok("DTO deep isolation",s.observation_view("F01")["window60"]["by_scope"]["F01"]["sale_income"]!="999")
	var id: int=s.world["devices"][0]["id"]
	v=s.observation_view("F01",id)
	ok("selected real ID",v["latest_step"]["selected_actual"]!=null,v)
	eq("illegal id no coercion",codes(s.observation_view("F01",str(id))["reasons"]),["BAD_DEVICE_ID"])
	eq("crossfield selection clears",s.observation_view("F02",id)["current_config"]["selected"],null)
	var before_epoch: String=v["epoch"]
	ok("new round",s.new_round()["ok"])
	v=s.observation_view("F01")
	ok("new round new epoch",before_epoch!=v["epoch"])
	eq("reset not revenue",[v["window60"]["n"],s.cash_events()["events"]],[0,[]])
	crash(s)


func checkpoint_fault() -> void:
	begin("observation-V021-01-real-checkpoint")
	var s = open(seed_dir("obs-checkpoint",activation_world()))
	# Actual unsaved ticks: no ckpt mutation or SAVE_EVERY override.
	for i in 14: s._online_tick()
	eq("14 ticks checkpoint remains real zero",[s.world["t"],s.ckpt_t],[14,0])
	var before: Dictionary=s.observation_view("F01")
	s.store.fault={"write":true}
	s._online_tick()
	eq("15th real save fails",s.state,"halted")
	var failed: Dictionary=s.observation_view("F01")
	eq("failed tick not published",[failed["world_t"],failed["window60"]["n"],failed["publication_id"]],[14,14,before["publication_id"]])
	var serial: int=s._obs_pending["serial"]
	ok("repeat failure preserves sidecar",not s.retry()["ok"])
	eq("serial fixed",s._obs_pending["serial"],serial)
	s.store.fault={}
	ok("retry success",s.retry()["ok"])
	var v: Dictionary=s.observation_view("F01")
	eq("retry adds one",[v["world_t"],v["window60"]["n"],v["publication_id"]],[15,15,before["publication_id"]+1])
	assert_account(s,"retry")
	crash(s)
	# Separate zero-tick successful command followed by failed tick; command has a real save.
	s=open(seed_dir("obs-open-fault",activation_world()))
	ok("paid enable before failure",s.submit("enable_field",["F02"])["ok"])
	for i in 14: s._online_tick()
	s.store.fault={"readback":true}; s._online_tick()
	eq("previous paid command retained",s.observation_view("F01")["window60"]["by_scope"]["F02"]["field_enable"],"-2000000000")
	assert_account(s,"retained prior command")
	s.store.fault={}; s.retry(); assert_account(s,"after second retry")
	crash(s)


func recovery_capture() -> void:
	begin("observation-recovery")
	var s = open(seed_dir("obs-recovery",activation_world()))
	s._online_tick()
	wall=A0+4000
	s._to("recovering","fixture real elapsed recovery")
	while s.state=="recovering": s._recover(Session.FAR_US)
	var v: Dictionary=s.observation_view("F01")
	eq("online resets after recovery",v["window60"]["n"],0)
	eq("recovery actual ticks excludes old online",v["recovery_summary"]["simulated_ticks"],3)
	ok("recovery exact account",Obs.reconciles(v["recovery_summary"]["opening"],v["recovery_summary"]["closing"],v["recovery_summary"]["by_scope"]))
	eq("latest tagged recovery",v["latest_step"]["source"],"recovery")
	s._online_tick()
	eq("next actual online n1",s.observation_view("F01")["window60"]["n"],1)
	assert_account(s,"post recovery")
	crash(s)


func gaps_and_bounds() -> void:
	begin("observation-gap-projection-cursors")
	var s = open(seed_dir("obs-gaps",activation_world()))
	s._online_tick()
	var id: int=s.world["devices"][0]["id"]
	var a: Dictionary=s.observation_view("F01",id)["latest_step"]["selected_actual"]
	s.observations.projection.hold_for_test=true
	s._online_tick()
	var v: Dictionary=s.observation_view("F01",id)
	eq("derived lag does not lose core",[v["window60"]["n"],v["latest_step"]["selected_actual"]["publication_id"]],[2,a["publication_id"]])
	eq("lag marked stale",v["completeness"]["device_projection_status"],"stale")
	s.observations.fail_core_for_test=true
	s._online_tick()
	v=s.observation_view("F01")
	eq("core fault business still advances",v["world_t"],3)
	eq("gap not fake zero bucket",[v["completeness"]["status"],v["window60"]["n"]],["gap",0])
	assert_account(s,"gap baseline")
	s.observations.fail_core_for_test=false
	for i in 140: s._online_tick()
	var page: Dictionary=s.cash_events(null,64)
	eq("detail cap",s.observations.events.size(),256)
	ok("clipping disclosed",page["truncated"])
	eq("newest page size",page["events"].size(),64)
	var page2: Dictionary=s.cash_events(page["next_cursor"],64)
	ok("strict older page",page2["events"][0]["event_serial"]<=page["events"].back()["event_serial"])
	eq("bad limit",codes(s.cash_events(null,true)["reasons"]),["BAD_LIMIT"])
	eq("bad cursor",codes(s.cash_events("bad")["reasons"]),["BAD_CURSOR"])
	eq("expired cursor",codes(s.cash_events(s.observations.epoch+":1")["reasons"]),["CURSOR_EXPIRED"])
	assert_account(s,"clipped details preserve totals")
	crash(s)
