extends "res://tests/formal/ft08_d3a2_pub_runner.gd"
## Approved PUB-D only: real production Result gates, no DTO-producing test overrides.
const DProjection = preload("res://src/formal/ui/information_projection.gd")
var read_fault := ""
var d_snapshots: Array = []


func _main(out: String) -> void:
	var started := Time.get_ticks_msec()
	record_dir=out.get_base_dir(); cur="PUB-D setup"
	if not ok("eight approved PUB-D jobs",job in ["s0","s1","p0","p1","identity","readers","boundary","default"]): _finish(out,started); return
	if not ok("isolated paths",scratch.is_absolute_path() and screens.is_absolute_path() and screens.begins_with(record_dir+"/") and oracle_path.is_absolute_path()): _finish(out,started); return
	var loaded: Dictionary=Catalog.load_dir()
	if not ok("fixed catalog",loaded["ok"]): _finish(out,started); return
	cat=loaded["catalog"]; oracle=JSON.parse_string(FileAccess.get_file_as_string(oracle_path))
	if not ok("independent integer oracle",oracle.has("standard") and oracle.has("historical_parity")): _finish(out,started); return
	DirAccess.make_dir_recursive_absolute(screens)
	match job:
		"s0": await d_seal_cold()
		"s1": await d_seal_warm()
		"p0": await d_project_cold()
		"p1": await d_project_warm()
		"identity": await d_identity()
		"readers":
			for which in ["seal","project"]:
				read_fault=which
				await pub_notifications()
				var v: Dictionary=m.session.observation_view("F01",1)
				eq("real readers under "+which+" failure",v["completeness"]["device_projection_status"],"unavailable")
				ok("real notifications fit unchanged P3 probe",m.pub_delivery.size()<30 and not m.pub_delivery_overflow)
				d_snapshot("readers-"+which)
		"boundary": await d_boundary()
		"default": await d_default()
	if m!=null:
		ok("transparent captures complete",not pub_probe.pub_overflow and pub_probe.pub_log.size()<128)
		ok("unchanged main probe complete",not m.pub_delivery_overflow and m.pub_delivery.size()<30)
	var f := FileAccess.open(record_dir.path_join("pub-d-snapshots.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify(d_snapshots," ",false)); f.close()
	await unmount(); cur="PUB-D completion"
	var expected: Array=[job]
	if job=="readers": expected=["readers","readers"]
	if job=="default": expected=["pubn","pubg","pubs","default"]
	eq("every approved subcase reached its end",done,expected)
	_finish(out,started)


func pub_mount(tag: String,w: Dictionary) -> bool:
	if not await super.pub_mount(tag,w): return false
	# A combined regression remount can still receive startup focus/resume notifications.
	# Let the real main handle them at frozen clocks; never assign resume_hint or job state.
	await frames(12)
	m.session.frame()
	if not ok("settled real T0 before business/fault injection",m.session.state=="ready" and m.session.world["t"]==0 and not m.session.resume_hint and m.session._job_kind=="" and m.session.queued()==0): return false
	eq("production projection script bound",pub_probe.projection.get_script(),DProjection)
	eq("fault gates initially disabled",[pub_probe.projection.fail_seal_for_test,pub_probe.projection.fail_project_for_test],[false,false])
	if job=="readers":
		pub_probe.projection.fail_seal_for_test=read_fault=="seal"
		pub_probe.projection.fail_project_for_test=read_fault=="project"
	return true


func d_snapshot(tag: String) -> Dictionary:
	var snap: Dictionary=pub_snapshot()
	var p=pub_probe.projection
	snap["tag"]=tag; snap["view"]=snap["readers"]["reader_a"]
	snap["gates"]={"seal":p.fail_seal_for_test,"project":p.fail_project_for_test,"seal_error":p._seal_error,"boundary":p._published_boundary.duplicate()}
	snap["internal_query_result"]=p.selected(cat,m.session.eco,m.session.world,"F01",1,pub_probe.configs["F01"],pub_probe.rates_version)
	snap["capture_accept_log"]=pub_probe.pub_log.duplicate(true)
	d_snapshots.append(snap)
	return snap


func d_account(snap: Dictionary,ticks: int,built: bool=false,pub: int=-1) -> void:
	var v: Dictionary=snap["view"]; var e: Dictionary=oracle["built" if built else "standard"][str(ticks)]
	pub_account(v,ticks,e["sale"],e["build"],e["coins"],e["rp"])
	if pub>=0: eq("exact core publication",v["publication_id"],pub)
	eq("no derived core gap/reset",[v["segment_id"],pub_probe.gap],[1,[]])
	eq("core valid independently of derived",v["completeness"]["core_status"],"valid")
	var unique: Array=[]
	for ev in snap["events"]["events"]:
		ok("cash detail cursor unique",not unique.has(ev["cursor"])); unique.append(ev["cursor"])
	var sums := {"coins_uC":int(v["window60"]["opening"]["coins_uC"]),"rp_uRP":int(v["window60"]["opening"]["rp_uRP"])}
	for source_ in [v["window60"]["by_scope"],v["open_cash"]["by_scope"]]:
		for fid in source_:
			for kind in source_[fid]: sums["rp_uRP" if kind.begins_with("research_") else "coins_uC"]+=int(source_[fid][kind])
	eq("independent small integer seven-scope reconciliation",[str(sums["coins_uC"]),str(sums["rp_uRP"])],[e["coins"],e["rp"]])
	for row in pub_probe.pub_log:
		if row["stage"] in ["capture_step_exit","capture_command_exit"]: ok("derived failure leaves real packet valid",row["packet"]["valid"])


func d_actual(snap: Dictionary):
	return null if snap["view"]["latest_step"]==null else snap["view"]["latest_step"]["selected_actual"]


func d_status(snap: Dictionary,status_: String) -> bool:
	var v: Dictionary=snap["view"]
	eq("requested root availability",v["completeness"]["status"],status_)
	eq("requested device availability",v["completeness"]["device_projection_status"],status_)
	eq("requested page availability",v["completeness"]["page_projection_status"],status_)
	eq("production Result failure with no supplied DTO",snap["internal_query_result"],{"ok":false,"value":null,"error":snap["gates"]["seal_error"] if not snap["gates"]["seal_error"].is_empty() else "PROJECT_UNAVAILABLE"})
	return ok("public query is still legal/ok",v["ok"])


func d_same_old(actual,old: Dictionary) -> bool:
	if not ok("real completed cached DTO exists",actual is Dictionary): return false
	for key in ["device_id","kind","sample_t","source","publication_id","config_version","rates_version","scope","values"]:
		eq("original completed fact retained "+key,actual[key],old[key])
	eq("old fact explicitly stale",actual["completeness"]["status"],"stale")
	ok("old trusted boundary disclosed",actual["completeness"]["last_trusted"]!=null)
	ok("private metadata not in public DTO",not actual.has("_field") and not actual.has("_trusted"))
	return true


func d_image(tag: String,contains: String) -> void:
	var page_: Dictionary=await d3_page("devices",1)
	ok("real device page explains "+tag,page_["text"].contains(contains),page_["text"])
	var picture: Dictionary=await shot(tag)
	d3_save({"tag":tag,"page":page_,"picture":picture})
	m.information.close()


func d_seal_cold() -> void:
	if not await pub_mount("D-S0",pub_seed()): return
	pub_probe.projection.fail_seal_for_test=true
	if not await d3_step(): return
	var failed: Dictionary=d_snapshot("cold-seal-failure"); d_account(failed,1,false,1)
	if not d_status(failed,"unavailable"): return
	eq("no fabricated first actual",d_actual(failed),null)
	eq("raw seal failed but packet core valid",pub_probe.pub_log[1]["packet"]["sealed"],{"ok":false,"value":null,"error":"SEAL_UNAVAILABLE"})
	var aggregate: Dictionary=m.session.observation_view("F01")
	eq("aggregate remains usable",[aggregate["completeness"]["status"],aggregate["completeness"]["page_projection_status"],aggregate["completeness"]["device_projection_status"]],["valid","valid","unavailable"])
	await d_image("D-S0-unavailable","逐座实绩暂不可用")
	pub_probe.projection.fail_seal_for_test=false
	var cleared: Dictionary=d_snapshot("seal-cleared-no-business-step")
	d_status(cleared,"unavailable"); eq("clear cannot recreate missing table",pub_probe.projection.source,{})
	var build: Dictionary=d3_submit("build",["F01","C1",9,9,0])
	if not ok("real zero-tick build during missing seal",build["ok"],build): return
	var command: Dictionary=d_snapshot("zero-tick-no-reseal"); d_account(command,1,true,2); d_status(command,"unavailable")
	if not await d3_step(): return
	var recovered: Dictionary=d_snapshot("next-real-step-seals"); d_account(recovered,2,true,3)
	if not ok("latest recovered actual exists",d_actual(recovered)!=null): return
	eq("new real sample not live-world reconstruction",[d_actual(recovered)["sample_t"],d_actual(recovered)["publication_id"],d_actual(recovered)["config_version"],d_actual(recovered)["completeness"]["status"]],[1,3,2,"valid"])
	await d_image("D-S0-recovered","逐座实绩 第 1 秒")  # R9g14b3: 第 n 秒, no t=
	pub_store({"failed":failed,"cleared":cleared,"build_return":build,"command":command,"recovered":recovered})
	done.append("s0")


func d_seal_warm() -> void:
	if not await pub_mount("D-S1",pub_seed()): return
	if not await d3_step(): return
	var warm: Dictionary=d_snapshot("warm-seal-before"); var old: Dictionary=d_actual(warm).duplicate(true)
	pub_probe.projection.fail_seal_for_test=true
	var samples: Array=[]
	for n in [2,3]:
		if n==3:
			var reply: Dictionary=d3_submit("build",["F01","C1",9,9,0])
			if not ok("real command while seal unavailable",reply["ok"],reply): return
		if not await d3_step(): return
		var snap: Dictionary=d_snapshot("warm-seal-T"+str(n)); samples.append(snap)
		d_account(snap,n,n==3,n+1 if n==3 else n); d_status(snap,"stale")
		if not d_same_old(d_actual(snap),old): return
		eq("no old global table retained",pub_probe.projection.source,{})
	await d_image("D-S1-stale","派生暂不可用，保留上述旧实绩")
	pub_probe.projection.fail_seal_for_test=false
	var cleared: Dictionary=d_snapshot("warm-seal-cleared-still-stale"); d_status(cleared,"stale")
	if not await d3_step(): return
	var recovered: Dictionary=d_snapshot("warm-seal-latest-recovery"); d_account(recovered,4,true,5)
	eq("recovered latest sample and source version",[d_actual(recovered)["sample_t"],d_actual(recovered)["config_version"],d_actual(recovered)["publication_id"],d_actual(recovered)["completeness"]["status"]],[3,2,5,"valid"])
	pub_store({"warm":warm,"failed_publications":samples,"cleared":cleared,"recovered":recovered})
	done.append("s1")


func d_project_cold() -> void:
	if not await pub_mount("D-P0",pub_seed()): return
	pub_probe.projection.fail_project_for_test=true
	if not await d3_step(): return
	var failed: Dictionary=d_snapshot("cold-query-failure"); d_account(failed,1,false,1); d_status(failed,"unavailable")
	eq("cold no completed cache",pub_probe.projection.selected_cache,{})
	var source: Dictionary=pub_probe.projection.source.duplicate(true)
	var core: Dictionary=pub_probe.pub_core(); var world: Dictionary=m.session.world.duplicate(true)
	await d_image("D-P0-unavailable","逐座实绩暂不可用")
	pub_probe.projection.fail_project_for_test=false
	var recovered: Dictionary=d_snapshot("query-clear-same-sealed-publication")
	eq("cleared query uses current source only",pub_probe.projection.source,source)
	eq("query recovery does not accept or save",[pub_probe.pub_core(),m.session.world],[core,world])
	eq("same sealed sample becomes valid",[d_actual(recovered)["sample_t"],d_actual(recovered)["publication_id"],d_actual(recovered)["completeness"]["status"]],[0,1,"valid"])
	await d_image("D-P0-recovered-without-tick","逐座实绩 第 0 秒")  # R9g14b3
	pub_store({"failed":failed,"recovered":recovered,"same_source":source})
	done.append("p0")


func d_project_warm() -> void:
	if not await pub_mount("D-P1",pub_seed()): return
	if not await d3_step(): return
	var warm: Dictionary=d_snapshot("warm-query-before"); var old: Dictionary=d_actual(warm).duplicate(true)
	pub_probe.projection.fail_project_for_test=true
	var failed: Dictionary=d_snapshot("warm-query-failed-same-pub"); d_status(failed,"stale")
	if not d_same_old(d_actual(failed),old): return
	var samples: Array=[]
	for n in [2,3]:
		if n==3:
			var reply: Dictionary=d3_submit("build",["F01","C1",9,9,0])
			if not ok("real command while query unavailable",reply["ok"],reply): return
		if not await d3_step(): return
		var snap: Dictionary=d_snapshot("query-fails-after-new-seal-T"+str(n)); samples.append(snap)
		d_account(snap,n,n==3,n+1 if n==3 else n); d_status(snap,"unavailable")
		eq("single latest successful source replaces old",pub_probe.projection.source["t"],n-1)
		eq("normal publish cleared one selected cache",pub_probe.projection.selected_cache,{})
	var source: Dictionary=pub_probe.projection.source.duplicate(true); var core: Dictionary=pub_probe.pub_core()
	pub_probe.projection.fail_project_for_test=false
	var recovered: Dictionary=d_snapshot("query-clear-only-latest-T3")
	eq("no old source replay after query failure",[d_actual(recovered)["sample_t"],d_actual(recovered)["publication_id"],d_actual(recovered)["config_version"],d_actual(recovered)["completeness"]["status"]],[2,4,2,"valid"])
	eq("read-only recovery preserves latest source/core",[pub_probe.projection.source,pub_probe.pub_core()],[source,core])
	pub_store({"warm":warm,"same_pub_failure":failed,"failed_queries":samples,"recovered":recovered})
	done.append("p1")


func d_identity() -> void:
	if not await pub_mount("D-ID",pub_seed()): return
	var zero: Dictionary=m.session.observation_view("F01",1)
	eq("healthy no sample waiting",[zero["completeness"]["status"],zero["latest_step"]],["waiting",null])
	if not await d3_step(): return
	var warm: Dictionary=d_snapshot("identity-warm")
	pub_probe.projection.fail_project_for_test=true
	var other: Dictionary=m.session.observation_view("F01",2)
	eq("other ID cannot borrow G1 cache",other["latest_step"]["selected_actual"],null)
	var foreign: Dictionary=m.session.observation_view("F02",1)
	eq("foreign selection keeps real NOT_FOUND",[foreign["ok"],foreign["current_config"]["selected"],foreign["reasons"]],[false,null,[{"code":"NOT_FOUND","arg":1}]])
	var bad: Dictionary=m.session.observation_view("F01",-1)
	eq("fault does not override BAD_DEVICE_ID",bad["reasons"],[{"code":"BAD_DEVICE_ID","arg":-1}])
	var no_selection: Dictionary=m.session.observation_view("F01")
	eq("normal no selected device does not hit query gate",[no_selection["completeness"]["status"],no_selection["latest_step"]["selected_actual"]],["valid",null])
	d3_bind("identity-sell-quote"); var q: Dictionary=m.session.sell_quote("F01",1)
	if not ok("real delete quote",q["ok"],q): return
	d3_bind("identity-sell-issue"); var issue: Dictionary=m.session.sell_issue_nonce("F01",1,q["quote"]["quote_key"])
	if not ok("real delete issue",issue["ok"],issue): return
	d3_bind("identity-sell-apply"); var sale: Dictionary=m.session.sell_apply("F01",1,issue["nonce"],q["quote"]["quote_key"])
	if not ok("real deletion by independent sale",sale["ok"],sale): return
	var deleted: Dictionary=m.session.observation_view("F01",1)
	eq("deleted identity never gets cached actual",[deleted["ok"],deleted["current_config"]["selected"],deleted["latest_step"]["selected_actual"]],[false,null,null])
	var old_epoch: String=pub_probe.epoch
	d3_bind("identity-new-round"); var next: Dictionary=m.session.new_round()
	if not ok("real successful new round",next["ok"],next): return
	ok("new epoch really changed",pub_probe.epoch!=old_epoch)
	eq("new epoch source/cache/gates reset",[pub_probe.projection.source,pub_probe.projection.selected_cache,pub_probe.projection.fail_seal_for_test,pub_probe.projection.fail_project_for_test],[{},{},false,false])
	pub_store({"warm":warm,"other":other,"foreign":foreign,"bad":bad,"no_selection":no_selection,"quote":q,"issue":issue,"sale":sale,"deleted":deleted,"new_round":next,"new_view":m.session.observation_view("F01")})
	done.append("identity")


func d_boundary() -> void:
	var w: Dictionary=pub_seed(); World.device(w,1)["life_ms"]=2000
	if not await pub_mount("D-B",w): return
	if not await d3_step(): return
	var before: Dictionary=d_snapshot("before-pending-failure"); var old: Dictionary=d_actual(before).duplicate(true)
	pub_probe.projection.fail_seal_for_test=true; m.session.store.fault={"write":true}
	wall_ms+=1000; mono_us+=1000000; m.session.frame()
	var pumps := 0
	while m.session._job_kind!="" and m.session.state=="ready" and pumps<10000: await process_frame; pumps+=1
	if not ok("real required expiry save halted",m.session.state=="halted"): return
	var failed: Dictionary=d_snapshot("failed-save-keeps-published-source")
	eq("pending tick has not published core",[failed["view"]["world_t"],failed["view"]["window60"]["n"],failed["view"]["publication_id"]],[1,1,1])
	eq("capture did not drop old published source",failed["projection"]["source"],before["projection"]["source"])
	eq("capture did not mark published failure",pub_probe.projection._seal_error,"")
	var pending: Dictionary=m.session._obs_pending.duplicate(true)
	eq("pending contains actual failed seal result",pending["sealed"],{"ok":false,"value":null,"error":"SEAL_UNAVAILABLE"})
	pub_probe.projection.fail_seal_for_test=false; m.session.store.fault={}
	eq("clearing does not replace frozen Result",m.session._obs_pending,pending)
	d3_bind("boundary-real-retry"); var retry_: Dictionary=m.session.retry()
	if not ok("real retry publishes once",retry_["ok"],retry_): return
	var accepted: Dictionary=d_snapshot("retry-accepts-original-failed-seal"); d_account(accepted,2,false,2); d_status(accepted,"stale")
	if not d_same_old(d_actual(accepted),old): return
	var core: Dictionary=pub_probe.pub_core(); var after: Dictionary=d_snapshot("repeat-read-no-reaccept")
	eq("subsequent read no extra core/ledger",pub_probe.pub_core(),core)
	pub_store({"before":before,"failed":failed,"frozen_pending":pending,"retry_return":retry_,"accepted":accepted,"repeat":after})
	done.append("boundary")


func d_normalize(value):
	if value is Dictionary:
		var out := {}
		for k in value: out[k]="EPOCH" if k=="epoch" and value[k]!=null else d_normalize(value[k])
		return out
	if value is Array:
		return value.map(d_normalize)
	return int(value) if typeof(value)==TYPE_FLOAT else value


func d_default() -> void:
	if not await pub_mount("D-DEFAULT",pub_seed()): return
	if not await d3_step(): return
	var warm: Dictionary=d_snapshot("default-healthy")
	eq("default public DTO matches historical product",d_normalize(warm["view"]),d_normalize(oracle["historical_parity"]))
	d_account(warm,1,false,1)
	var p=DProjection.new()
	eq("new product instance defaults off",[p.fail_seal_for_test,p.fail_project_for_test],[false,false])
	var source: Dictionary=pub_probe.projection.source.duplicate(true)
	var broken: Dictionary=m.session.last_step.duplicate(true)
	broken["fields"][0]["heat"].erase("out")
	var invalid: Dictionary=p.try_seal(m.session.world,broken,pub_probe.configs,pub_probe.rates_version)
	eq("real seal validator rejects derived-only missing slot",invalid,{"ok":false,"value":null,"error":"SEAL_INPUT_INVALID"})
	var valid: Dictionary=p.try_seal(m.session.world,m.session.last_step,pub_probe.configs,pub_probe.rates_version)
	if not ok("unmodified actual report seals",valid["ok"]): return
	var boundary: Dictionary=pub_probe.projection._published_boundary.duplicate()
	eq("real publish success Result",p.publish(valid,"online",boundary),{"ok":true,"value":null,"error":""})
	# Mutate only this standalone guard adapter copy, never the Session source or core report.
	p.source["fields"]["F01"]["h"]["out"]=[]
	eq("real selected guard rejects invalid selected slot",p.selected(cat,m.session.eco,m.session.world,"F01",1,1,1),{"ok":false,"value":null,"error":"PROJECT_INPUT_INVALID"})
	var wrong: Dictionary=boundary.duplicate(); wrong["world_t"]=2
	valid=p.try_seal(m.session.world,m.session.last_step,pub_probe.configs,pub_probe.rates_version)
	eq("real publish rejects wrong boundary",p.publish(valid,"online",wrong),{"ok":false,"value":null,"error":"PUBLISH_ID_MISMATCH"})
	eq("standalone guard adapters never mutate real source",pub_probe.projection.source,source)
	pub_store({"healthy":warm,"guard_scope":"standalone input adapter only; not a real Session failure","bad_seal_result":invalid,"guard_boundary":wrong})
	# Healthy/hold/core-gap regression with the unchanged real command/observer criteria.
	await pub_normal(); await pub_gap(); await pub_replace()
	done.append("default")
