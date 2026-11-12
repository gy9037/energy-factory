extends "res://tests/formal/ft07_ui_runner.gd"
## C2a implementation. --job=gate-selftest is bounded and independent of C2b.
## Future C2b jobs: qc / matrix (--render) / regression / all. All synthetic, not native.
var screens := ""
var negative := "healthy"
var queue_baselines: Array = []
var queue_attributions: Array = []
var halted_records: Array = []
var matrix_records: Array = []
var variant_records: Array = []
var job_stage_records: Array = []
var popup_records: Array = []


func _initialize() -> void:
	var out := ""
	job="all"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="): out=arg.substr(6)
		elif arg.begins_with("--scratch="): scratch=arg.substr(10)
		elif arg.begins_with("--screens="): screens=arg.substr(10)
		elif arg.begins_with("--job="): job=arg.substr(6)
		elif arg.begins_with("--negative="): negative=arg.substr(11)
	_main(out)


func _main(out: String) -> void:
	var start := Time.get_ticks_msec()
	if job=="gate-selftest":
		_gate_selftest()
		_finish(out,start)
		return
	cur="C2 setup"
	if not ok("known C2 runtime job",job in ["qc","matrix","popup","regression","all"],job): _finish(out,start); return
	if not ok("explicit absolute scratch",scratch.is_absolute_path()): _finish(out,start); return
	DirAccess.make_dir_recursive_absolute(scratch)
	var loaded: Dictionary=Catalog.load_dir()
	if not ok("catalog",loaded["ok"]): _finish(out,start); return
	cat=loaded["catalog"]; wall_ms=WorldStore._now_ms()
	var expected: Array=[]
	if job in ["qc","all"]:
		await e02_calibrations()
		await qc_queue_close()
		await qc_halted_close()
		expected.append_array(["E02 calibration","QC-Q0","QC-H0"])
	if job in ["matrix","all"]:
		if screens=="": screens=out.get_base_dir().path_join("screens")
		if not ok("screens inside this result directory",screens.is_absolute_path() and screens.simplify_path().begins_with(out.get_base_dir().simplify_path()+"/")): _finish(out,start); return
		DirAccess.make_dir_recursive_absolute(screens)
		await e02_twelve_matrix()
		await e02_variants()
		expected.append_array(["E02 12 matrix","E02 variants"])
	if job=="popup":
		if screens=="": screens=out.get_base_dir().path_join("screens")
		if not ok("popup screens inside result directory",screens.is_absolute_path() and screens.simplify_path().begins_with(out.get_base_dir().simplify_path()+"/")): _finish(out,start); return
		DirAccess.make_dir_recursive_absolute(screens)
		cur="E02 popup"
		await e02_popup_variant()
		done.append(cur); expected.append(cur)
	if job in ["regression","all"]:
		await e01(); await e02()
		await e02_navigation(); await e02_nav_matrix(); await e02_guards()
		expected.append_array(["E01","E02","E02 K","E02 NAV-05","E02 GUARD"])
	await unmount()
	if nav_writer!=null: nav_writer.shutdown(); nav_writer=null
	eq("all selected C2 phases completed",done,expected)
	for pair in [["queue-close-baseline.json",queue_baselines],["queue-attribution.json",queue_attributions],["halted-close-before-after.json",halted_records],["matrix-12.json",matrix_records],["variants.json",variant_records],["job-stage-before-after.json",job_stage_records],["popup-events.json",popup_records]]:
		var file := FileAccess.open(out.get_base_dir().path_join(pair[0]),FileAccess.WRITE)
		file.store_string(JSON.stringify(pair[1]," ",false)); file.close()
	_finish(out,start)


## Intentional observer faults, with real Session refusals; no Session.start/save/game scene.
## A negative run must exit 1 because the same production _finish gate is used.
func _gate_selftest() -> void:
	cur="observer gate selftest"
	ok("known injected observer condition",negative in ["healthy","overflow","missing-exit","unbound","factory-null"],negative)
	var owner_ = FormalMain.new()
	owner_.autostart=false
	_register_observer_mount(owner_,true)
	owner_.session=RealSession.new() if negative=="unbound" else RecordingSession.new()
	if negative=="factory-null":
		owner_.session_factory=func(): return null
		owner_.session=owner_.session_factory.call()
	if owner_.session!=null and owner_.session.get_script()==RecordingSession:
		owner_.session.observe_event("gate-"+negative,"inject-"+negative,"calibration")
		var count := 2049 if negative=="overflow" else 1
		for i in count:
			var refused: Dictionary=owner_.session.submit("priority",["F01","sale"])
			if i==0: ok("real unstarted Session refuses; no stub",not refused["ok"])
		if negative=="missing-exit":
			# Deliberate logging fault injection, not a claimed UI/business attempt.
			owner_.session._record_enter("injected_unfinished_observation",{})
	_archive_observer_mount(owner_)
	var observed := _observer_final_gate()
	eq("gate detects this predeclared condition",observed["ok"],negative=="healthy")
	owner_.free()


func _qc_key(code: Key, event: String) -> void:
	m.session.observe_event(nav_case,event)
	for pressed in [true,false]:
		var input_event := InputEventKey.new()
		input_event.keycode=code; input_event.physical_keycode=code; input_event.pressed=pressed
		sv.push_input(input_event,true)


func _qc_state() -> Dictionary:
	return {"world":m.session.world.duplicate(true),"pending":m.session.pending.duplicate(true),"layout_pending":m.session.layout_pending.duplicate(true),
		"I":m.session.layout_issued.duplicate(true),"queue":m.session._queue.duplicate(true),"queue_id":m.session._queue_id,
		"job":m.session._job_kind,"page_visible":m.information.visible,"confirmation":m.information.confirmation.visible,"sale":m.information._sale.duplicate(true)}


func _fixed_nonce() -> PackedByteArray:
	return PackedByteArray([1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16])


func _qc_probe_fixture() -> void:
	await unmount()
	if nav_writer!=null: nav_writer.shutdown(); nav_writer=null
	nav_case="QC-Q0"
	# Committed, validated input data: no income, a connected normal-expiry candidate,
	# and insufficient repair cash. _collect therefore reaches a real probe stage.
	var seed: Dictionary=MakeSave.build_world(cat,"layout",wall_ms)
	seed["coins_uC"]="0"
	var generator: Dictionary=World.device(seed,1)
	generator["status"]="normal_expired"; generator["life_ms"]=0; generator["expired_t"]=0
	var directory := _nav_save("QC-Q0-probe",false,seed)
	await mount(directory,WINDOWS[0],100)
	eq("QC probe fixture actual observer",m.session.get_script(),RecordingSession)
	eq("QC probe fixture ready before job",m.session.state,"ready")
	eq("QC probe fixture insufficient cash",m.session.world["coins_uC"],"0")
	ok("QC probe fixture connected expired generator, no auto-maintenance",World.device(m.session.world,1)["status"]=="normal_expired" and World.device(m.session.world,1)["gen_on"] and not World.field_rec(m.session.world,"F01")["auto_maint"])
	await _nav_cursor_to(Vector2i(2,3)); await _nav_step(KEY_ENTER)
	eq("QC probe fixture selected real #1",[m.selected,m.view.selected],[1,1])


func _qc_job_snapshot() -> Dictionary:
	return {"state":m.session.state,"job_kind":m.session._job_kind,"progress":m.session.operating.job_progress(),
		"world_t":m.session.world["t"],"candidate_t":m.session._job_w.get("t"),"resume_hint":m.session.resume_hint,
		"wall_ms":wall_ms,"mono_us":mono_us,"wall_last":m.session._wall_last,"mono_last":m.session._mono_last,
		"candidate_ticks":m.session.operating.candidate_ticks,"forecast_ticks":m.session.operating.forecast_ticks}


func qc_queue_close() -> void:
	cur="QC-Q0"
	await _qc_probe_fixture()
	m.session.nonce_bytes=_fixed_nonce
	var seed: Dictionary=m.session.world.duplicate(true)
	var base_mono := mono_us
	await _nav_prepare_confirm("sale")
	await _nav_to_control(m.information.confirmation.ok_btn)
	var frozen: Dictionary=m.information._sale.duplicate(true)
	var id_before: int=m.session._queue_id
	# Real S1 tick with a test budget, no fake queue/job and no suspended pump.
	m.session.budget_us=0
	var before_pump := _qc_job_snapshot()
	wall_ms+=1000; mono_us+=1000000
	m.session.frame()
	var after_pump := _qc_job_snapshot()
	job_stage_records.append({"case":"QC-Q0","budget_us":0,"before":before_pump,"after":after_pump,"seed_world":seed.duplicate(true)})
	if not ok("QC-Q0 real multi-frame online job still active",m.session._job_kind=="online"):
		done.append(cur); return
	ok("QC-Q0 actual resumable probe/forecast stage",after_pump["progress"].get("phase","") in ["probe","forecast"])
	var accept_start: int=m.session.request_trace.size()
	_qc_key(KEY_ENTER,"QC-Q0/accept")
	var accepted := _qc_state()  # sync input returned, before the next natural _process
	if not ok("QC-Q0 actual single sale accepted as unique QUEUED",accepted["queue"].size()==1 and accepted["queue"][0]["kind"]=="layout_apply" and accepted["queue"][0]["n"]==frozen["nonce"]):
		done.append(cur); return
	eq("QC-Q0 only one new queue id",m.session._queue_id,id_before+1)
	eq("QC-Q0 real acceptance root",_nav_roots(accept_start),["sell_apply"])
	var baseline: Dictionary=m.session.observe_existing_queue(nav_case)
	queue_baselines.append({"case":"QC-Q0","accepted":accepted,"identity":baseline,"frozen":frozen,"accept_start":accept_start,"accept_end":m.session.request_trace.size(),"close_expected_ui_roots":0})
	ok("QC-Q0 source automatically closed confirmation and cleared sale",not m.information.confirmation.visible and m.information._sale.is_empty())
	var close_start: int=m.session.request_trace.size()
	_qc_key(KEY_ESCAPE,"QC-Q0/close-page")
	eq("QC-Q0 closing actual page creates zero UI roots",_nav_roots(close_start),[])
	ok("QC-Q0 actual page closed",not m.information.visible)
	var pumps := 0
	while (m.session._job_kind!="" or not m.session._queue.is_empty()) and pumps<20000:
		await process_frame
		pumps+=1
	ok("QC-Q0 natural pumps completed original job and queue",m.session._job_kind=="" and m.session._queue.is_empty(),pumps)
	eq("QC-Q0 closing/drain added no new queue id",m.session._queue_id,id_before+1)
	eq("QC-Q0 full close window has no new UI root",_nav_roots(close_start),[])
	var drains: Array=[]
	var queue_roots: Array=[]
	for row in m.session.request_trace.slice(close_start):
		if row["phase"]=="drain_return": drains.append(row)
		if row["phase"]=="entry" and row["depth"]==0 and row["origin"]=="queue": queue_roots.append(row)
	ok("QC-Q0 one independent attributed real drain",drains.size()==1 and queue_roots.size()==1)
	if drains.size()==1 and queue_roots.size()==1:
		var root_: Dictionary=queue_roots[0]
		ok("QC-Q0 id/accepted-root/nonce/qk/target mapped",root_["root_id"]!=root_["accepted_root_id"] and root_["accepted_root_id"]!=null and root_["queue_id"]==accepted["queue"][0]["id"] and root_["method"]=="layout_apply" and root_["args_summary"]["nonce"]==frozen["nonce"] and root_["args_summary"]["quote_key"]==frozen["quote_key"] and drains[0]["drain"]["identity"]["device_id"]==1)
		var reference := _qc_default(seed,base_mono)
		eq("QC-Q0 observer world equals default Session",m.session.world,reference["world"])
		eq("QC-Q0 real queued result equals default",drains[0]["result_summary"],reference["result"])
		queue_attributions.append({"case":"QC-Q0","pumps":pumps,"roots":queue_roots,"drains":drains,"default":reference,"closing_roots":_nav_roots(close_start),"final":_qc_state()})
	ok("QC-Q0 final observer health",m.session.observer_health()["ok"],m.session.observer_errors)
	done.append(cur)


func _qc_default(seed: Dictionary, start_mono: int) -> Dictionary:
	var directory := _nav_save("QC-Q0-default",false,seed)
	var s=RealSession.new()
	var clock := {"wall":int(seed["wall_consumed_ms"]),"mono":start_mono}
	s.wall_clock=func(): return clock["wall"]
	s.mono_clock=func(): return clock["mono"]
	s.nonce_bytes=_fixed_nonce
	s.start(PackedStringArray(["--verification-dir="+directory]))
	eq("QC default genuine Session ready",s.state,"ready")
	var quote: Dictionary=s.sell_quote("F01",1)
	var issue: Dictionary=s.sell_issue_nonce("F01",1,quote["quote"]["quote_key"])
	ok("QC default real issue",issue["ok"])
	s.budget_us=0; clock["wall"]+=1000; clock["mono"]+=1000000
	s.frame()
	ok("QC default real S1 job",s._job_kind=="online")
	var accept: Dictionary=s.sell_apply("F01",1,issue["nonce"],issue["quote"]["quote_key"])
	ok("QC default genuine QUEUED",accept.has("queued"))
	var pumps := 0
	while (s._job_kind!="" or not s._queue.is_empty()) and pumps<20000:
		s.frame(); pumps+=1
	ok("QC default naturally finished",s._job_kind=="" and s._queue.is_empty())
	var result: Dictionary={}
	var formatter=RecordingSession.new()  # summary only; never executes the default's business
	for entry in s._queue_results:
		if entry["id"]==accept.get("queued"): result=formatter._result_summary(entry["result"])
	var out := {"world":s.world.duplicate(true),"result":result,"accepted":accept,"pumps":pumps,"actual_script":s.get_script().resource_path}
	s.shutdown()
	return out


func qc_halted_close() -> void:
	cur="QC-H0"
	await _nav_mount("QC-H0","selected",100)
	await _nav_prepare_confirm("sale")
	await _nav_to_control(m.information.confirmation.ok_btn)
	m.session.store.fault={"write":true}
	await _nav_step(KEY_ENTER,false,["sell_apply"])
	eq("QC-H0 real save failure HALTED",m.session.state,"halted")
	ok("QC-H0 real pending candidate",not m.session.pending.is_empty() and not m.session.layout_pending.is_empty())
	var before := _qc_state()
	var expected_roots: Array=[] if m.information._sale.is_empty() else ["sell_drop_nonce"]
	if not m.information._sale.is_empty(): eq("QC-H0 only original pending nonce is cancellable",m.information._sale["nonce"],m.session.layout_pending["nonce"])
	var offset: int=m.session.request_trace.size()
	_qc_key(KEY_ESCAPE,"QC-H0/close")
	await frames(3)
	eq("QC-H0 actual accessible close root count",_nav_roots(offset),expected_roots)
	var after := _qc_state()
	for key_ in ["world","pending","layout_pending","I","queue","queue_id"]:
		eq("QC-H0 frozen "+key_,after[key_],before[key_])
	eq("QC-H0 remains halted without retry",m.session.state,"halted")
	halted_records.append({"case":"QC-H0","expected_roots":expected_roots,"before":before,"after":after,"trace_start":offset,"trace_end":m.session.request_trace.size(),"actual_top_layer_after":_nav_snapshot()})
	done.append(cur)


func _focus_capture(name_: String) -> Dictionary:
	await frames(3)
	var focused=sv.gui_get_focus_owner()
	var rect: Rect2=focused.get_global_rect() if focused is Control else Rect2()
	var inside: bool=focused is Control and focused.is_visible_in_tree() and Rect2(Vector2.ZERO,Vector2(sv.size)).encloses(rect) and rect.size.x>0 and rect.size.y>0
	ok(name_+": actual focused control visible and in viewport",inside,_nav_focus_key(focused))
	await RenderingServer.frame_post_draw
	var image: Image=sv.get_texture().get_image()
	var nonblack := 0
	for y in range(0,image.get_height(),maxi(1,image.get_height()/16)):
		for x in range(0,image.get_width(),maxi(1,image.get_width()/16)):
			var pixel := image.get_pixel(x,y)
			if pixel.r+pixel.g+pixel.b>0.08: nonblack+=1
	ok(name_+": rendered image nonblack",nonblack>32,nonblack)
	var filename := screens.path_join(name_+".png")
	eq(name_+": PNG saved",image.save_png(filename),OK)
	return {"path":filename,"sha256":FileAccess.get_sha256(filename),"focus":_nav_focus_key(focused),"rect":rect,"inside":inside,"nonblack_samples":nonblack,"state":_nav_snapshot()}


func e02_twelve_matrix() -> void:
	cur="E02 12 matrix"
	for window in WINDOWS:
		for pct in SCALES:
			for theme_ in ["day","night"]:
				var tag := "%dx%d-%d-%s" % [window.x,window.y,pct,theme_]
				await _nav_mount("matrix-"+tag,"selected",pct,window,theme_)
				sv.render_target_update_mode=SubViewport.UPDATE_ALWAYS
				eq(tag+": actual fixed theme",m.theme_fixed,theme_)
				var shots: Array=[]
				for index in 4:
					for i in index+1: await _nav_step(KEY_TAB)
					shots.append(await _focus_capture(tag+"-entry-"+NAV_PAGES[index]))
					await _nav_step(KEY_ENTER)
					shots.append(await _focus_capture(tag+"-page-"+NAV_PAGES[index]))
					await _nav_step(KEY_ESCAPE)
					for i in 4-index: await _nav_step(KEY_TAB)
					ok(tag+": continuous return to M",m.view.has_focus())
				for kind in ["research","sale"]:
					await _nav_prepare_confirm(kind)
					shots.append(await _focus_capture(tag+"-confirm-"+kind))
					await _nav_step(KEY_ESCAPE,false,["sell_drop_nonce"] if kind=="sale" else [])
					await _nav_step(KEY_ESCAPE)
					var source: int=2 if kind=="research" else 3
					for i in 4-source: await _nav_step(KEY_TAB)
				matrix_records.append({"tag":tag,"size":window,"ui_percent":pct,"theme":theme_,"screens":shots,"map_zoom_percent":m.view.basis.zoom_pct()})
	eq("all twelve distinct size/UI/theme combinations",matrix_records.size(),12)
	done.append(cur)


## The passive probe sees only ordinary viewport input after a subwindow has closed.
## It never handles/forwards/emits events, changes focus or changes a product field.
class PopupInputProbe extends Node:
	var tag: Dictionary = {}
	var events: Array = []

	func _input(ev: InputEvent) -> void:
		if ev is InputEventKey:
			var focus=get_viewport().gui_get_focus_owner()
			events.append({"tag":tag.duplicate(true),"keycode":ev.keycode,"physical_keycode":ev.physical_keycode,
				"pressed":ev.pressed,"echo":ev.echo,"receiver":str(get_viewport().get_path()),
				"focus":str(focus.get_path()) if focus!=null else null,"usec":Time.get_ticks_usec()})


func _popup_node(node: Node) -> Dictionary:
	if node==null: return {}
	return {"class":node.get_class(),"path":str(node.get_path()),"instance_id":node.get_instance_id()}


## Actual membership is public engine state, not a guessed/renamed sender.
## Window.get_embedder is C++-only in the pinned engine; use its registered subwindow.
func _popup_embedder(popup: PopupMenu) -> Viewport:
	var ancestor: Node=popup.get_parent()
	while ancestor!=null:
		if ancestor is Viewport and ancestor.get_embedded_subwindows().has(popup):
			return ancestor
		ancestor=ancestor.get_parent()
	return null


func _popup_state(popup: PopupMenu) -> Dictionary:
	var chain: Array=[]
	var ancestor: Node=popup.get_parent()
	while ancestor!=null:
		if ancestor is Viewport:
			var windows: Array=[]
			for child in ancestor.get_embedded_subwindows(): windows.append(_popup_node(child))
			chain.append({"viewport":_popup_node(ancestor),"gui_embed_subwindows":ancestor.gui_embed_subwindows,
				"registered_subwindows":windows,"contains_popup":ancestor.get_embedded_subwindows().has(popup)})
		ancestor=ancestor.get_parent()
	var embedder: Viewport=_popup_embedder(popup)
	return {"popup":_popup_node(popup),"is_embedded":popup.is_embedded(),"force_native":popup.force_native,
		"is_native_menu":popup.is_native_menu(),"popup_window_id":popup.get_window_id(),"popup_window_focus":popup.has_focus(),
		"popup_control_focus":_popup_node(popup.gui_get_focus_owner()),"sv_control_focus":_popup_node(sv.gui_get_focus_owner()),
		"root_window":_popup_node(root),"root_window_id":root.get_window_id(),"root_window_focus":root.has_focus(),
		"embedder":_popup_node(embedder),"ancestor_viewports":chain,
		"popup_visible":popup.visible,"information_visible":m.information.visible,
		"focused_item":popup.get_focused_item(),"option_selected":m.information.type_filter.selected,
		"map":_nav_map_identity(),"business":_nav_business(),"trace_offset":m.session.request_trace.size()}


func _popup_capture(tag: String, embedder: Viewport) -> Array:
	var images: Array=[]
	if job!="popup": return images  # Matrix keeps exactly its existing 120 captures.
	await RenderingServer.frame_post_draw
	var targets: Array=[["sv",sv]]
	if embedder!=null and embedder!=sv: targets.append(["embedder",embedder])
	for pair in targets:
		var image: Image=pair[1].get_texture().get_image()
		if not ok("popup "+tag+" "+pair[0]+": render available",image!=null and not image.is_empty()): continue
		var path: String=screens.path_join("popup-"+tag+"-"+pair[0]+".png")
		eq("popup "+tag+" "+pair[0]+": PNG saved",image.save_png(path),OK)
		images.append({"path":path,"sha256":FileAccess.get_sha256(path),"size":image.get_size(),"viewport":_popup_node(pair[1])})
	return images


func _popup_next(popup: PopupMenu, from: int, direction: int) -> int:
	for step in range(1,popup.item_count+1):
		var index: int=posmod(from+step*direction,popup.item_count)
		if not popup.is_item_disabled(index) and not popup.is_item_separator(index): return index
	return -1


func e02_popup_variant() -> void:
	await _nav_mount("variant-popup","selected",150)
	if job=="popup": sv.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	await _nav_open_page(3)
	await _nav_to_control(m.information.type_filter)
	var popup: PopupMenu=m.information.type_filter.get_popup()
	var delivery := {"id":"opening"}
	var received: Array=[]
	var focused_events: Array=[]
	var lifecycle: Array=[]
	# Engine signals are observed only. No emit, grab_focus, hide/close or native input.
	popup.window_input.connect(func(ev: InputEvent):
		if ev is InputEventKey:
			received.append({"tag":delivery.duplicate(true),"keycode":ev.keycode,"physical_keycode":ev.physical_keycode,
				"pressed":ev.pressed,"echo":ev.echo,"receiver":_popup_node(popup),"state":_popup_state(popup),"usec":Time.get_ticks_usec()}))
	popup.id_focused.connect(func(id: int): focused_events.append({"tag":delivery.duplicate(true),"id":id,"focused_item":popup.get_focused_item(),"usec":Time.get_ticks_usec()}))
	popup.about_to_popup.connect(func(): lifecycle.append({"signal":"about_to_popup","tag":delivery.duplicate(true),"usec":Time.get_ticks_usec()}))
	popup.popup_hide.connect(func(): lifecycle.append({"signal":"popup_hide","tag":delivery.duplicate(true),"usec":Time.get_ticks_usec()}))
	var before := _popup_state(popup)
	var shots: Array=await _popup_capture("before",null)
	await _nav_step(KEY_ENTER)
	var opened := _popup_state(popup)
	var embedder: Viewport=_popup_embedder(popup)
	shots.append_array(await _popup_capture("open",embedder))
	popup_records.append({"phase":"open","before":before,"after":opened,"lifecycle":lifecycle.duplicate(true),"shots":shots.duplicate(true)})
	if not ok("real OptionButton popup actually opened",popup.visible):
		variant_records.append({"case":"popup","status":"NOT PASS: real popup did not open","before":before,"opened":opened})
		return
	var reachable: bool=popup.is_embedded() and embedder!=null and not popup.is_native_menu()
	if not ok("popup actual registered embedder reaches window-input route",reachable,opened):
		metrics["popup-route"]="NOT RUN: no reachable registered embedded popup; no permitted native input fallback"
		popup_records.append({"phase":"route","status":metrics["popup-route"],"state":opened,"window_input":received.duplicate(true)})
		variant_records.append({"case":"popup","actual_opened":true,"visible_after":popup.visible,"native":false,"status":metrics["popup-route"],"opened":opened})
		return
	metrics["popup-route"]="synthetic actual embedder.push_input -> engine subwindow forwarding -> Window._window_input; observed window_input"
	var probe := PopupInputProbe.new()
	probe.tag=delivery
	embedder.add_child(probe)
	var map_before := _nav_map_identity()
	var business_before := _nav_business()
	var offset: int=m.session.request_trace.size()
	var start_focus: int=popup.get_focused_item()
	var keys: Array=[]
	for code in [KEY_DOWN,KEY_UP,KEY_ESCAPE]:
		var key_name: String="Down" if code==KEY_DOWN else "Up" if code==KEY_UP else "Esc"
		var key_before := _popup_state(popup)
		var focus_start: int=focused_events.size()
		var expected: int=_popup_next(popup,popup.get_focused_item(),1 if code==KEY_DOWN else -1)
		var halves: Array=[]
		for pressed in [true,false]:
			delivery.clear(); delivery.merge({"id":key_name+("/down" if pressed else "/up"),"keycode":code,"pressed":pressed})
			m.session.observe_event(nav_case,"popup/"+delivery["id"])
			var half_before := _popup_state(popup)
			var received_start: int=received.size()
			var probe_start: int=probe.events.size()
			var key_event := InputEventKey.new()
			key_event.keycode=code; key_event.physical_keycode=code; key_event.pressed=pressed
			# Never call popup.push_input: that bypasses Window._input_from_window.
			embedder.push_input(key_event,true)
			var handled_sync: bool=embedder.is_input_handled()
			await frames(2)
			var actual_received: Array=received.slice(received_start)
			var actual_viewport: Array=probe.events.slice(probe_start)
			var closes_on_down: bool=code==KEY_ESCAPE and not pressed
			if closes_on_down:
				ok("popup Esc up received as ordinary embedder input after close",actual_viewport.size()==1 and actual_viewport[0]["keycode"]==code and not actual_viewport[0]["pressed"],actual_viewport)
			else:
				ok("popup "+delivery["id"]+": genuine Window.window_input received",actual_received.size()==1 and actual_received[0]["keycode"]==code and actual_received[0]["pressed"]==pressed,actual_received)
			eq("popup "+delivery["id"]+": no Session attempts",m.session.request_trace.size(),offset)
			eq("popup "+delivery["id"]+": full business preserved",_nav_business(),business_before)
			eq("popup "+delivery["id"]+": map identity preserved",_nav_map_identity(),map_before)
			halves.append({"delivery":delivery.duplicate(true),"sender":_popup_node(embedder),"before":half_before,"after":_popup_state(popup),
				"handled_sync":handled_sync,"window_input_received":actual_received,"ordinary_viewport_received":actual_viewport,
				"trace_start":half_before["trace_offset"],"trace_end":m.session.request_trace.size()})
		var key_after := _popup_state(popup)
		if code in [KEY_DOWN,KEY_UP]:
			eq("popup "+key_name+": actual next eligible item",popup.get_focused_item(),expected)
			ok("popup "+key_name+": real id_focused navigation",focused_events.size()>focus_start and popup.get_focused_item()!=key_before["focused_item"],focused_events.slice(focus_start))
			ok("popup "+key_name+": popup and information remain open",popup.visible and m.information.visible)
			eq("popup "+key_name+": browsing does not select filter",m.information.type_filter.selected,before["option_selected"])
		else:
			ok("popup Esc closes popup only",not popup.visible and m.information.visible)
		keys.append({"key":key_name,"before":key_before,"after":key_after,"expected_focused_item":expected if code!=KEY_ESCAPE else null,
			"halves":halves,"focused_events":focused_events.slice(focus_start),"shots":await _popup_capture(key_name.to_lower(),embedder)})
	ok("popup no business attempts",m.session.request_trace.size()==offset)
	eq("popup map identity unchanged",_nav_map_identity(),map_before)
	popup_records.append({"phase":"keys","route":metrics["popup-route"],"initial_focused_item":start_focus,"keys":keys,
		"received":received.duplicate(true),"focused_events":focused_events.duplicate(true),"lifecycle":lifecycle.duplicate(true),
		"trace_start":offset,"trace_end":m.session.request_trace.size(),"after":_popup_state(popup)})
	variant_records.append({"case":"popup","actual_opened":true,"visible_after":popup.visible,"information_visible":m.information.visible,
		"native":false,"status":"exercised via actual registered embedder; verdict in result","map_after":_nav_map_identity()})
	probe.queue_free()
	await process_frame


func e02_variants() -> void:
	cur="E02 variants"
	await e02_popup_variant()
	for variant in ["hidden-source","freed-source","disabled-ring"]:
		await _nav_mount("variant-"+variant,"selected",100)
		if variant=="disabled-ring":
			m.information_buttons["devices"].disabled=true
			for i in 4: await _nav_step(KEY_TAB)
			ok("disabled node skipped, actual ring returns M",m.view.has_focus())
		else:
			await _nav_open_page(0)
			if variant=="hidden-source": m.information_buttons["region"].hide()
			else: m.information_buttons["region"].queue_free(); await process_frame
			await _nav_step(KEY_ESCAPE)
			ok(variant+": lost source falls back to M",m.view.has_focus())
		variant_records.append({"case":variant,"state":_nav_snapshot()})
	done.append(cur)
