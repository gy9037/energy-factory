extends "res://tests/formal/ft08_pages_runner.gd"
## Stage C actual scene, DTO text, immutable/live confirmation, real queue and save-fault paths.
const Cmd = preload("res://src/formal/model/commands.gd")


func _main(out: String) -> void:
	var t0 := Time.get_ticks_msec()
	cat=Catalog.load_dir()["catalog"]
	if not scratch.is_absolute_path(): ok("absolute scratch",false); _finish(out,t0); return
	cur="FT08 details fixture"
	var dir := fresh("ft08-details")
	DirAccess.make_dir_recursive_absolute(dir)
	wall_ms=WorldStore._now_ms()
	var w: Dictionary=MakeSave.build_world(cat,"layout",wall_ms)
	w["researched"]=MakeSave.closure(cat,["T2-00"])
	w["coins_uC"]="5000000000"
	w=Cmd.build(cat,w,"F01","S1",2,6,0)["world"]
	var id: int=w["next_device_id"]-1
	World.device(w,id)["stock_mE"]=500000
	World.device(w,1)["gen_on"]=false
	var store_=WorldStore.new(cat,dir); store_.open()
	ok("legal later-tech fixture saved",store_.commit(w)["ok"])
	store_.close()
	await mount(dir,Vector2i(1280,720),150)
	sv.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	m.session._online_tick()
	m._open_information("operations")
	var p=m.information
	p._process(0.21); await frames(3)
	ok("online window visible",p.operations_text.text.contains("在线近 1 有效秒"))
	ok("fixed price explicit",p.operations_text.text.contains("固定分时价"))
	ok("global current account distinct",p.operations_text.text.contains("当前全局账户"))
	await capture("operations-1280-150")
	p.show_page("devices"); p.choose_device(id); p._process(0.21); await frames(3)
	ok("selected stable ID",p.device_detail.text.contains("#%d" % id))
	ok("storage current exact mE",p.device_detail.text.contains("mE"))
	ok("nonG no fictional repair",not p.device_actions["repair"].visible and not p.device_actions["gen_on"].visible)
	for i in cat.kind_order.size():
		p.type_filter.select(i+1); p.invalidate(); p._process(0.21)
		ok("real catalog role "+cat.kind_order[i],p.catalog_detail.text.contains(cat.kind_order[i]))
	p.clear_filters(); p._process(0.21)
	await capture("devices-1280-150")
	p.open_sale()
	ok("independent confirmation",p.confirmation.visible and p.confirmation.tag=="single_sale")
	var frozen: Dictionary=p._sale["summary"].duplicate(true)
	m.session._online_tick(); p._process(0.21)
	eq("running operation does not replace frozen summary",p._sale["summary"],frozen)
	ok("frozen and current stock labeled separately",p.confirmation.info.text.contains("冻结库存快照") and p.confirmation.info.text.contains("当前实际库存"))
	ok("execution discard visible",p.confirmation.info.text.contains("执行时"))
	await capture("single-sale-1280-150")
	var tab := InputEventKey.new(); tab.keycode=KEY_TAB; tab.pressed=true
	for i in 5:
		m._input(tab)
		ok("confirm Tab stays in top layer",p.confirmation.is_ancestor_of(sv.gui_get_focus_owner()))
	p._apply_sale(); p._process(0.21)
	eq("sale removes chosen ID",World.device(m.session.world,id),{})
	eq("deletion clears selection without choosing next",[p.device_id,m.selected],[0,0])
	ok("stale selected actual absent",m.session.observation_view("F01",id)["current_config"]["selected"]==null)
	# Underlying upgrade dialog remains the existing CAS/fee protocol, now above the page.
	p.choose_device(1); p._process(0.21)
	p.device_action("upgrade")
	ok("existing upgrade confirm above information",m.confirm.visible and m.get_child(m.get_child_count()-1)==m.confirm)
	m._input(tab)
	ok("main confirm focus trap",m.confirm.is_ancestor_of(sv.gui_get_focus_owner()))
	var old: Dictionary=World.device(m.session.world,1).duplicate(true)
	m._on_confirm("upgrade")
	var changed: Dictionary=World.device(m.session.world,1)
	eq("per-device upgrade",changed["level"],1)
	for k in ["x","y","rot","stock_mE","heat_mH","life_ms"]: eq("upgrade retains "+k,changed[k],old[k])
	# Pending save close is presentation only; source transaction/observer packet is retained.
	ok("new storage for pending",m.session.submit("build",["F01","S1",2,6,0])["ok"])
	id=m.session.world["next_device_id"]-1
	p.choose_device(id); p._process(0.21); p.open_sale()
	m.session.store.fault={"write":true}; p._apply_sale(); p._process(0.21)
	eq("pending HALTED",m.session.state,"halted")
	ok("pending message and retry reachable",p.message.text.contains("重试") and p.retry_save.visible)
	ok("pending target not deleted",not World.device(m.session.world,id).is_empty())
	m.session.store.fault={}; m._on_retry(); p._process(0.21)
	eq("retry commits original target removal",World.device(m.session.world,id),{})
	await unmount()
	_finish(out,t0)
