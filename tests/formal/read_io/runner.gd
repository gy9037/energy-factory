extends "res://tests/formal/ft08_life_runner.gd"
## Test-only controlled root IO harness. Never starts a tracer or privileged process.
const IOMarkers = preload("res://tests/formal/read_io/markers.gd")
const IOObservations = preload("res://tests/formal/read_io/observations_probe.gd")
var io_root := ""
var io_out := ""
var io_nonce := ""
var io_log=IOMarkers.new()
var io_controls: Array=[]
var io_probe
var io_keep_extensions: Array=[]
var io_views: Array=[]
var io_begun := 0

func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--io-root="): io_root=arg.substr(10)
	io_nonce=OS.get_environment("FT08_IO_NONCE")
	call_deferred("io_main")

func io_write(name_: String,value) -> void:
	var file=FileAccess.open(io_root.path_join(name_),FileAccess.WRITE)
	if file!=null: file.store_string(JSON.stringify(value,"  ",true)+"\n"); file.close()

func io_state(state_: String) -> void:
	io_write("ready.json",{"state":state_,"pid":OS.get_process_id(),"nonce":io_nonce,"clock":io_log.stamp()})

func io_gap() -> void:
	var end := Time.get_ticks_msec()+100
	while Time.get_ticks_msec()<end: await process_frame

func io_control(phase_: String) -> bool:
	OS.set_environment("FT08_IO_PC",phase_)
	var n: int=io_log.begin_phase("PC_"+phase_.to_upper())
	var extension=load(io_root.path_join("native/"+phase_+".gdextension"))
	io_keep_extensions.append(extension)
	var value=JSON.parse_string(OS.get_environment("FT08_IO_CONTROL_RESULT"))
	io_log.end_phase("PC_"+phase_.to_upper(),n)
	if not ok("same-PID native control "+phase_,extension!=null and value is Dictionary and value.get("ok",false) and value.get("pid")==OS.get_process_id() and value.get("phase")==phase_,value): return false
	io_controls.append(value)
	return true

func io_memory() -> Dictionary:
	var s=m.session
	return {"world":s.world.duplicate(true),"pending":s.pending.duplicate(true),"I":s.layout_issued.duplicate(true),
		"queue":s._queue.duplicate(true),"queue_results":s._queue_results.duplicate(true),"state":s.state,
		"ckpt":s.ckpt_t,"publication":s.observations.publication_id,"buckets":s.observations.buckets.duplicate(true),
		"cash":s.observations.window_cash.duplicate(true),"open":s.observations.open_cash.duplicate(true)}

func io_prepare_session() -> bool:
	var n: int=io_log.begin_phase("BOOT")
	var loaded: Dictionary=Catalog.load_dir()
	if not ok("fixed catalog",loaded["ok"]): io_log.end_phase("BOOT",n); return false
	cat=loaded["catalog"]
	var seed_: Dictionary=d3_seed("",["T2-00"])
	seed_=d3_add(seed_,"S1")
	seed_["coins_uC"]="2000000000"; seed_["rp_uRP"]="0"
	if not await life_mount("READ-ROOT-IO-fresh",seed_,true): io_log.end_phase("BOOT",n); return false
	# start() constructs its own Observations: adopt only after actual trusted boot.
	io_probe=IOObservations.new()
	if not ok("query observer transparent adoption",io_probe.adopt(m.session.observations,io_log)): io_log.end_phase("BOOT",n); return false
	m.session.observations=io_probe
	# 66 real cash events make actual UI32 pagination reachable; all saves are BOOT, not Q/U/C.
	for i in 33:
		if not await d3_step(): io_log.end_phase("BOOT",n); return false
	var ready_: bool=m.session.state=="ready" and m.session._job_kind=="" and m.session.queued()==0 and not m.session.resume_hint and not m.information._built
	io_log.end_phase("BOOT",n,{"t":m.session.world["t"],"checkpoint":m.session.ckpt_t,"shell_built":m.information._built,"budget_us":m.session.budget_us})
	return ok("fresh real ready before query/build, original budget",ready_ and m.session.budget_us==8000)

func io_queries() -> bool:
	var before: Dictionary=io_memory()
	var cold: bool=io_probe.projection.selected_cache.is_empty()
	var n: int=io_log.begin_phase("Q_COLD_IDS")
	for id in [0,1,2,7,8,9]:
		for i in 16:
			var a: Dictionary=m.session.observation_view("F01",id)
			var b: Dictionary=m.session.observation_view("F01",id)
			var e: Dictionary=m.session.cash_events(null,64)
			if not ok("two query readers same immutable value",a==b): io_log.end_phase("Q_COLD_IDS",n); return false
			if i==0: io_views.append({"id":id,"dto":b,"events":e})
	io_log.end_phase("Q_COLD_IDS",n,{"selected_cache_empty_before":cold,"calls":288})
	await io_gap()
	n=io_log.begin_phase("Q_REPEAT_ID")
	for i in 64:
		m.session.observation_view("F01",1)
		m.session.cash_events(null,32)
	io_log.end_phase("Q_REPEAT_ID",n,{"calls":128,"note":"repeated identity; no claimed forecast or projection fast-cache hit"})
	return eq("Q business/core unchanged",io_memory(),before)

func io_first_shell() -> bool:
	var before: Dictionary=io_memory()
	var n: int=io_log.begin_phase("C_FIRST_SHELL")
	m._open_information("region")
	var complete: bool=await settle("region",m.session.world["t"])
	io_log.end_phase("C_FIRST_SHELL",n,{"complete_visible":complete,"page":m.information.page,"built":m.information._built,
		"cache_temperature":"shell cold; resource/process/system caches not assumed cold","state_text":m.information.state_label.text})
	return complete and eq("C business/core unchanged",io_memory(),before)

func io_browse() -> bool:
	var before: Dictionary=io_memory()
	for page_ in ["operations","research","devices","region"]:
		await io_gap()
		var n: int=io_log.begin_phase("U_"+page_.to_upper())
		m.information.show_page(page_)
		if not await settle(page_,m.session.world["t"]): io_log.end_phase("U_"+page_.to_upper(),n); return false
		if page_=="operations":
			m.information.events_older()
			if not await settle(page_,m.session.world["t"]): io_log.end_phase("U_"+page_.to_upper(),n); return false
			m.information.events_latest()
		elif page_=="devices":
			m.information.choose_device(1)
			m.information.type_filter.select(cat.kind_order.find("C1")+1)
			m.information.type_filter.item_selected.emit(m.information.type_filter.selected)
			if not await settle(page_,m.session.world["t"]): io_log.end_phase("U_"+page_.to_upper(),n); return false
			m.information.clear_filters()
		if not await settle(page_,m.session.world["t"]): io_log.end_phase("U_"+page_.to_upper(),n); return false
		io_log.end_phase("U_"+page_.to_upper(),n,{"page":page_,"visible":m.information.visible,"shell_built":m.information._built})
	return eq("U fixed clocks, no business command/save/tick",io_memory(),before)

func io_dump(success: bool) -> void:
	io_write("markers.json",{"schema":"read-root-io-v1","nonce":io_nonce,"pid":OS.get_process_id(),"marker_overflow":io_log.overflow,
		"controls":io_controls,"markers":io_log.rows,"views":io_views,"runtime_pass":success,"query_calls":io_probe.io_calls if io_probe!=null else 0,
		"engine":Engine.get_version_info(),"not_native":true,"no_io_verdict":"parser/trace required; runner success alone is not zero IO"})
	io_state("MEASUREMENT_DONE" if success else "MEASUREMENT_FAILED")

func io_main() -> void:
	io_begun=Time.get_ticks_msec(); cur="READ root IO setup"
	if not io_root.is_absolute_path() or io_nonce.length()!=12 or OS.get_environment("FT08_IO_ROOT")!=io_root:
		quit(2); return
	io_out=io_root.path_join("runtime/result.json"); record_dir=io_root.path_join("runtime")
	scratch=io_root.path_join("runtime/scratch"); screens=io_root.path_join("runtime/screens")
	DirAccess.make_dir_recursive_absolute(scratch); DirAccess.make_dir_recursive_absolute(screens)
	# No Session, catalog or information shell exists yet. The only polling is before measured windows.
	io_state("WAIT_BOOT_GO")
	var valid_go := false
	while Time.get_ticks_msec()-io_begun<1800000:
		if FileAccess.file_exists(io_root.path_join("go.json")):
			var go_=JSON.parse_string(FileAccess.get_file_as_string(io_root.path_join("go.json")))
			valid_go=go_ is Dictionary and go_.get("nonce")==io_nonce and go_.get("pid")==OS.get_process_id()
			break
		await process_frame
	if not valid_go:
		io_dump(false); quit(2); return
	var good: bool=io_control("pre")
	if good: good=await io_prepare_session()
	if good:
		await io_gap()
		good=await io_queries()
	if good:
		await io_gap()
		good=await io_first_shell()
	if good: good=await io_browse()
	if good:
		await io_gap()
		good=io_control("post")
	good=good and not io_log.overflow
	io_dump(good)
	# Hold the PID until the independently started tracer ends. Polling/writes here are TAIL only.
	var deadline: int=Time.get_ticks_msec()+75000
	while Time.get_ticks_msec()<deadline and not FileAccess.file_exists(io_root.path_join("release.json")):
		await process_frame
	if not FileAccess.file_exists(io_root.path_join("release.json")): ok("tracer release within75s",false)
	await unmount()
	cur="READ root IO complete"; ok("all IO harness phases completed",good)
	_finish(io_out,io_begun)
