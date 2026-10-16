extends SceneTree
## FT05 targeted model/session/UI: explicit legal fixtures, controlled clocks; renderer captures
## are not native mouse/Cmd+Q or natural unlock-route evidence.
const Catalog = preload("res://src/formal/content/catalog.gd")
const Econ = preload("res://src/formal/model/econ.gd")
const World = preload("res://src/formal/model/world.gd")
const Commands = preload("res://src/formal/model/commands.gd")
const Core = preload("res://src/formal/model/tick.gd")
const Step = preload("res://src/formal/model/operating_step.gd")
const Dec = preload("res://src/formal/model/dec.gd")
const Codec = preload("res://src/formal/save/codec.gd")
const Store = preload("res://src/formal/save/world_store.gd")
const Session = preload("res://src/formal/session/session.gd")
const Main = preload("res://src/formal/formal_main.gd")
var cat
var eco
var scratch := ""
var out := ""
var screens := ""
var results: Array = []
var measures := {}
var wall := 1792100000000
var mono := 1000000
var s

class CountedStore extends Store:
	var writes := 0
	func commit(w: Dictionary) -> Dictionary:
		writes += 1
		return super.commit(w)

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--scratch="): scratch = a.substr(10)
		if a.begins_with("--out="): out = a.substr(6)
		if a.begins_with("--screens="): screens = a.substr(10)
	call_deferred("run")

func ok(label: String, pass_: bool, detail = "") -> void:
	results.append({"name":label,"ok":pass_,"detail":str(detail) if not pass_ else ""})
	if not pass_: print("FAIL ",label," :: ",detail)

func eq(label: String, a, b) -> void: ok(label,a == b,[a,b])
func hash_(w: Dictionary) -> String:
	return (Codec.payload_text(w) if w.has("devices") else JSON.stringify(w,"",true)).sha256_text()

func rich() -> Dictionary:
	var w := World.new_world(cat,wall)
	w["coins_uC"] = "1000000000000"
	w["researched"] = cat.node_order.duplicate()
	return w

func place(w: Dictionary, kind: String, fid := "F01") -> int:
	var f: Dictionary = cat.fields[fid]
	for y in f["h"]:
		for x in f["w"]:
			if Commands.placement_reasons(cat,w,fid,kind,x,y,0).is_empty():
				var id: int = w["next_device_id"]
				w["next_device_id"] += 1
				w["devices"].append(World.new_device(cat,id,kind,fid,x,y,0))
				return id
	return 0

func base() -> Dictionary:
	var w := World.new_world(cat,wall)
	for b in [["G1",2,2],["C1",3,3],["N1",4,2],["N2",6,2],["N3",7,2],["N4",4,5],["U1",6,5],["R1",7,5]]:
		w = Commands.build(cat,w,"F01",b[0],b[1],b[2],0)["world"]
	return w

func expired(money := "10000000") -> Dictionary:
	var w := base()
	w["coins_uC"] = money
	w["devices"][0]["status"] = "normal_expired"
	w["devices"][0]["life_ms"] = 0
	w["devices"][0]["expired_t"] = 0
	return w

func new_session(w: Dictionary, name_: String, gap := 0):
	var dir := scratch.path_join(name_)
	DirAccess.make_dir_recursive_absolute(dir)
	var store = CountedStore.new(cat,dir)
	store.open()
	ok("legal fixture "+name_,World.validate(cat,w).is_empty(),World.validate(cat,w))
	ok("commit fixture "+name_,store.commit(w)["ok"])
	store.close()
	wall = w["wall_consumed_ms"]+gap
	mono = 1000000
	var ns = Session.new()
	ns.wall_clock = func():return wall
	ns.mono_clock = func():return mono
	ns.start(PackedStringArray(["--verification-dir="+dir]))
	while ns.state == "recovering": ns.frame()
	return ns

func reopen(ns):
	var dir: String = ns.root
	ns.shutdown()
	var loaded = Session.new()
	loaded.wall_clock = func():return wall
	loaded.mono_clock = func():return mono
	loaded.start(PackedStringArray(["--verification-dir="+dir]))
	while loaded.state == "recovering": loaded.frame()
	return loaded

func upgrades() -> void:
	for kind in cat.kind_order:
		var w := rich()
		var id := place(w,kind)
		var neighbor := place(w,kind)
		ok(kind+" two placements",id > 0 and neighbor > 0)
		var d := World.device(w,id)
		if cat.kinds[kind]["role"] == "generator":
			d["heat_mH"] = 73000
			d["life_ms"] -= 123000
			if kind == "G6":
				d["carry_heat"] = 12345
				d["carry_life"] = 67890
		if cat.kinds[kind]["role"] == "storage": d["stock_mE"] = 123000
		for lv in 2:
			var before: Dictionary = d.duplicate(true)
			var other := hash_(World.device(w,neighbor))
			var money := World.coins_uC(w)
			var rev: int = w["fields"][0]["field_rev"]
			var r := Commands.upgrade(cat,w,id,lv)
			ok(kind+" upgrade"+str(lv),r["ok"],r["reasons"])
			w = r["world"]
			d = World.device(w,id)
			eq(kind+" price"+str(lv),money-World.coins_uC(w),cat.kinds[kind]["upgrade_C"][lv]*Dec.UC_PER_C)
			eq(kind+" only level changes"+str(lv),d.merged({"level":lv},true),before)
			eq(kind+" neighbor unchanged"+str(lv),hash_(World.device(w,neighbor)),other)
			eq(kind+" field revision"+str(lv),w["fields"][0]["field_rev"],rev+1)
			ok(kind+" duplicate CAS rejected"+str(lv),not Commands.upgrade(cat,w,id,lv)["ok"])
			ok(kind+" legal upgraded world"+str(lv),World.validate(cat,w).is_empty(),World.validate(cat,w))
		ok(kind+" level cap",not Commands.upgrade(cat,w,id,2)["ok"])
		var fresh := place(w,kind)
		eq(kind+" new unit L0",World.device(w,fresh)["level"],0)
	var w := base()
	# Cross-field same-kind isolation, explicit enabled F02 fixture (not a natural activation).
	w["coins_uC"] = "1000000000000"
	w["researched"] = cat.node_order.duplicate()
	w["fields"][1]["enabled"] = true
	var foreign := place(w,"G1","F02")
	var foreign_before := hash_(World.device(w,foreign))
	w = Commands.upgrade(cat,w,1,0)["world"]
	eq("cross-field same kind unchanged",hash_(World.device(w,foreign)),foreign_before)
	var rmove := Commands.move(cat,w,1,2,2,0,2,9,1)
	ok("upgraded move legal",rmove["ok"])
	eq("upgraded move keeps level",World.device(rmove["world"],1)["level"],1)
	w = base()
	ok("L1 tech gate",not Commands.upgrade(cat,w,1,0)["ok"])
	w["researched"].append("T1-01")
	w = Commands.upgrade(cat,w,1,0)["world"]
	ok("L2 tech gate",not Commands.upgrade(cat,w,1,1)["ok"])
	w["coins_uC"] = "0"
	ok("money gate",not Commands.upgrade(cat,w,3,0)["ok"])
	w = expired("1000000000")
	w["researched"].append("T1-01")
	ok("damaged gen upgrade rejected",not Commands.upgrade(cat,w,1,0)["ok"])
	w = Commands.repair(cat,w,1,"normal_expired")["world"]
	ok("repairing gen upgrade rejected",not Commands.upgrade(cat,w,1,0)["ok"])
	w = base()
	w["researched"].append("T1-01")
	w = Commands.upgrade(cat,w,1,0)["world"]
	var r := Core.step(cat,eco,w)
	eq("upgraded G1 output",r["fields"][0]["out"]["p0"],31200)
	eq("upgraded G1 heat",r["fields"][0]["heat"]["add_mH"][0],1250)

func recovery() -> void:
	var engine = Step.new()
	var w := expired("10123456")
	var r := engine.step(cat,eco,w)
	ok("aid step legal",r["ok"],r)
	eq("exact aid balance",w["coins_uC"],"0")
	eq("exact fractional missing amount",r["aid_grant_uC"],34876544)
	eq("aid once",[w["first_aid_used"],r["first_aid"]],[1,1])
	eq("aid paid fee and timer",w["devices"][0]["repair"],{"kind":"normal","end_t":6,"paid_C":45})
	for i in 5:
		r = engine.step(cat,eco,w)
		eq("repair no premature income "+str(i),r["income_uC"],0)
	r = engine.step(cat,eco,w)
	eq("first restored income",r["income_uC"],1200000)
	eq("restored life",w["devices"][0]["life_ms"],599000)
	w = expired()
	w["first_aid_used"] = 1
	r = engine.step(cat,eco,w)
	eq("second condition bankrupt",[w["bankrupt"],r["bankrupt"]],[1,1])
	var stopped := hash_(w)
	ok("bankrupt pure step refuses",not engine.step(cat,eco,w)["ok"])
	eq("bankrupt pure world frozen",hash_(w),stopped)
	for label_ in ["missing","pause-unit","pause-field","heat","research","funds","repair-wait"]:
		w = expired()
		match label_:
			"missing": w["devices"].remove_at(3)
			"pause-unit": w["devices"][0]["gen_on"] = false
			"pause-field": w["fields"][0]["paused"] = true
			"heat": w["devices"][0]["status"] = "heat_broken"
			"research":
				w["fields"][0]["priority"] = "research"
				w["devices"][7]["level"] = 2
				place(w,"R1") # >24E research load, no sale after repairing one G1
				w["devices"].back()["level"] = 2
			"funds": w["coins_uC"] = "45000000"
			"repair-wait":
				w["devices"][0]["repair"] = {"kind":"normal","end_t":5,"paid_C":45}
		r = engine.step(cat,eco,w)
		eq("aid exclusion "+label_,[w["first_aid_used"],w["bankrupt"]],[0,0])
	w = expired()
	w["devices"].remove_at(1)
	w["devices"][0]["heat_mH"] = 100000
	r = engine.step(cat,eco,w)
	eq("repair would still overheat excluded",w["first_aid_used"],0)
	w = expired("45000000")
	w["researched"].append("T2-01")
	w["fields"][0]["auto_maint"] = true
	place(w,"G1")
	var second: Dictionary = w["devices"].back()
	second["status"] = "normal_expired"
	second["life_ms"] = 0
	second["expired_t"] = 0
	w["devices"][0]["expired_t"] = 1 # sorting takes earlier expired even higher id
	w["t"] = 2
	r = engine.step(cat,eco,w)
	eq("automatic stable expiry order",r["auto_repairs"],[second["id"]])
	eq("automatic no overdraft",w["coins_uC"],"0")
	eq("other expired unit waits",w["devices"][0]["repair"],null)
	w = expired("43800000")
	w["researched"].append("T2-01")
	w["fields"][0]["auto_maint"] = true
	place(w,"G1")
	r = engine.step(cat,eco,w)
	eq("auto uses current tick income",r["auto_repairs"],[1])
	eq("income then fee",w["coins_uC"],"0")
	for mode in ["off","hot","paused-unit","paused-field","cancelled"]:
		w = expired("100000000")
		w["researched"].append("T2-01")
		w["fields"][0]["auto_maint"] = mode != "off"
		if mode == "hot": w["devices"][0]["status"] = "heat_broken"
		if mode == "paused-unit": w["devices"][0]["gen_on"] = false
		if mode == "paused-field": w["fields"][0]["paused"] = true
		if mode == "cancelled":
			w = Commands.repair(cat,w,1,"normal_expired")["world"]
			w = Commands.cancel_repair(cat,w,1)["world"]
		r = engine.step(cat,eco,w)
		eq("automatic excludes "+mode,r["auto_repairs"],[])
	w = rich()
	w["fields"][1]["enabled"] = true
	var foreign := 0
	for fid in ["F01","F02"]:
		for kind in ["G1","N1","N2","N3","N4","U1"]:
			var id := place(w,kind,fid)
			if kind == "G1":
				var d := World.device(w,id)
				d["status"] = "normal_expired"
				d["expired_t"] = 0
				d["life_ms"] = 0
				if fid == "F01": d["level"] = 1
				else: foreign = id
	w["coins_uC"] = "0"
	var choice := engine.assess(cat,eco,w,0)
	eq("aid chooses lowest level-adjusted fee across fields",choice["id"],foreign)
	w = base()
	ok("auto tech required",not Commands.field_switch(cat,w,"F01","auto_maint",true)["ok"])
	w["researched"].append("T2-01")
	w = Commands.field_switch(cat,w,"F01","auto_maint",true)["world"]
	ok("auto on stored",w["fields"][0]["auto_maint"])
	ok("auto repeat rejected",not Commands.field_switch(cat,w,"F01","auto_maint",true)["ok"])
	# Same-rule projections: real state hash and a live counted store remain untouched.
	w = expired()
	var dir := scratch.path_join("projection-io")
	DirAccess.make_dir_recursive_absolute(dir)
	var spy = CountedStore.new(cat,dir)
	spy.open()
	spy.commit(w)
	var before := hash_(w)
	var writes: int = spy.writes
	var seq: int = spy.seq_hw
	engine.assess(cat,eco,w,0)
	eq("dryrun canonical state unchanged",hash_(w),before)
	eq("dryrun store writes zero",spy.writes-writes,0)
	eq("dryrun store seq unchanged",spy.seq_hw,seq)
	spy.close()
	# Night solar: wait safely for next daylight rather than granting a repair.
	w = expired()
	w["t"] = 1080 # midnight, 360 ticks until 06:00
	place(w,"G2")
	var before_ticks: int = engine.forecast_ticks
	var began := Time.get_ticks_usec()
	var a := engine.assess(cat,eco,w,0)
	measures["night_solar_first_us"] = Time.get_ticks_usec()-began
	measures["night_solar_forecast_ticks"] = engine.forecast_ticks-before_ticks
	eq("night solar no aid",a["id"],0)
	eq("night solar reason",a["reason"],"waiting_for_existing_capacity")
	Core.step(cat,eco,w)
	var hits: int = engine.cache_hits
	a = engine.assess(cat,eco,w,0)
	ok("deterministic suffix cache hit",engine.cache_hits > hits)
	var uncached = Step.new()
	uncached.use_cache = false
	eq("cached vs uncached decision",a,uncached.assess(cat,eco,w,0))
	w["devices"].back()["heat_mH"] = 150000
	w["devices"].back()["life_ms"] = 1000
	a = engine.assess(cat,eco,w,0)
	eq("solar dies before daylight not excluded",a["id"],1)
	# Full day of solar durability and future sale is evaluated, never from kind alone.
	measures["projection_cache_entries"] = engine.forecast_cache.size()

func sessions() -> void:
	var w := base()
	w["researched"].append("T1-01")
	s = new_session(w,"upgrade-failure")
	var before := hash_(s.world)
	s.store.fault = {"write":true}
	ok("upgrade save fails",not s.submit("upgrade",[1,0])["ok"])
	eq("upgrade failure world frozen",hash_(s.world),before)
	eq("upgrade pending level",s.pending["devices"][0]["level"],1)
	s.store.fault = {}
	ok("upgrade retry",s.retry()["ok"])
	eq("retry single fee",[s.world["devices"][0]["level"],s.world["coins_uC"]],[1,"692000000"])
	s = reopen(s)
	eq("upgraded save readback",[s.world["devices"][0]["level"],s.world["coins_uC"]],[1,"692000000"])
	s.shutdown()
	s = new_session(expired(),"aid-failure")
	before = hash_(s.world)
	s.store.fault = {"write":true}
	s._online_tick()
	eq("aid event save halts",s.state,"halted")
	eq("aid failure unpublished",hash_(s.world),before)
	s.store.fault = {}
	ok("aid frozen candidate retry",s.retry()["ok"])
	eq("aid once after retry",s.world["first_aid_used"],1)
	s = reopen(s)
	eq("aid/repair readback does not refresh",[s.world["first_aid_used"],s.world["devices"][0]["repair"]["paid_C"]],[1,45])
	s.shutdown()
	w = expired()
	w["first_aid_used"] = 1
	s = new_session(w,"bankrupt-failure")
	before = hash_(s.world)
	s.store.fault = {"readback":true}
	s._online_tick()
	eq("bankrupt save failure halts",s.state,"halted")
	eq("bankrupt failure unpublished",hash_(s.world),before)
	s.store.fault = {}
	ok("bankrupt retry",s.retry()["ok"])
	eq("bankrupt state after retry",s.state,"bankrupt")
	s = reopen(s)
	eq("bankrupt save readback",s.state,"bankrupt")
	var t: int = s.world["t"]
	wall += 3600000
	s.frame()
	eq("bankrupt clock stops",s.world["t"],t)
	s.store.fault = {"write":true}
	ok("bankrupt new round failure",not s.new_round()["ok"])
	wall += 1000
	s.store.fault = {}
	ok("bankrupt new round retry",s.retry()["ok"])
	eq("new round reset aid and level",[s.world["first_aid_used"],s.world["bankrupt"],s.world["devices"].size()],[0,0,0])
	eq("new round retry anchor",s.world["wall_consumed_ms"],wall)
	s.shutdown()
	s = new_session(w,"bankrupt-offline",61000)
	eq("offline bankrupt first tick",[s.state,s.world["t"]],["bankrupt",1])
	eq("offline bankrupt report",[s.world["last_report"]["bankrupt"],s.world["last_report"]["dropped_ticks"]],[1,60])
	ok("offline bankrupt notification",not s.take_recoveries().is_empty())
	s.shutdown()
	s = new_session(expired(),"aid-offline",61000)
	eq("offline aid report",s.world["last_report"]["first_aid"],1)
	eq("offline aid exact net",s.world["coins_uC"],"66000000") # t6..60, 55 production ticks
	var off: Dictionary = s.world.duplicate(true)
	s.shutdown()
	s = new_session(expired(),"aid-online")
	for i in 61:
		wall += 1000
		mono += 1000000
		s.frame()
	for key in ["t","coins_uC","rp_uRP","devices","fields","first_aid_used","bankrupt"]:
		eq("online/offline aid equivalence "+key,s.world[key],off[key])
	s.shutdown()

func capture(sv: SubViewport, name_: String) -> void:
	if DisplayServer.get_name() == "headless": return
	for i in 4: await process_frame
	await RenderingServer.frame_post_draw
	sv.get_texture().get_image().save_png(screens.path_join(name_+".png"))

func ui() -> void:
	var w := base()
	w["researched"].append("T1-01")
	s = new_session(w,"ui")
	var dir: String = s.root
	s.shutdown()
	var sv := SubViewport.new()
	sv.size = Vector2i(1280,720)
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(sv)
	var m = Main.new()
	m.autostart = false
	sv.add_child(m)
	m.set_process(false)
	m.session_hook = func(ns):
		ns.wall_clock = func():return wall
		ns.mono_clock = func():return mono
	m.boot(PackedStringArray(["--verification-dir="+dir,"--theme=day"]))
	m._process(0)
	m.h_select(1)
	ok("upgrade button enabled",m.panel.upgrade_btn.visible and not m.panel.upgrade_btn.disabled)
	var before := hash_(m.session.world)
	m.panel.upgrade_btn.pressed.emit()
	ok("upgrade confirmation",m.confirm.visible and m.confirm.info.text.contains("仅升级 #1"))
	m.confirm.close()
	eq("upgrade cancel no transaction",hash_(m.session.world),before)
	m.panel.upgrade_btn.pressed.emit()
	await capture(sv,"01-upgrade-confirm")
	m.confirm.ok_btn.pressed.emit()
	eq("upgrade UI saved",m.session.world["devices"][0]["level"],1)
	await capture(sv,"02-upgraded-unit")
	m.h_select(3)
	await capture(sv,"03-normal-no-marks")
	ok("idle availability hidden",not m.view.build_mode and not m._hover_text(Vector2i(9,9)).contains("可建"))
	m.input.begin_build("C1")
	ok("build availability shown",m.view.build_mode and m._hover_text(Vector2i(9,9)).contains("可建"))
	await capture(sv,"04-build-marks")
	m.input.end_build()
	ok("exit build availability hidden",not m.view.build_mode)
	m.h_select(3)
	m.input.begin_key_move()
	ok("move not building availability",not m.view.build_mode)
	await capture(sv,"05-move-no-marks")
	m.input.cancel()
	m.set_ui_scale(1.5)
	m._refresh()
	for i in 4: await process_frame
	ok("150 percent upgrade button fits",Rect2(0,0,1280,720).encloses(m.panel.upgrade_btn.get_global_rect()))
	await capture(sv,"06-upgrade-150")
	sv.free()
	for event in ["aid","bankrupt"]:
		var initial := expired()
		if event == "bankrupt": initial["first_aid_used"] = 1
		var event_dir := scratch.path_join("ui-"+event)
		DirAccess.make_dir_recursive_absolute(event_dir)
		var store = Store.new(cat,event_dir)
		store.open()
		store.commit(initial)
		store.close()
		wall = initial["wall_consumed_ms"]+61000
		sv = SubViewport.new()
		sv.size = Vector2i(1280,720)
		sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		root.add_child(sv)
		m = Main.new()
		m.autostart = false
		sv.add_child(m)
		m.set_process(false)
		m.session_hook = func(ns):
			ns.wall_clock = func():return wall
			ns.mono_clock = func():return mono
		m.boot(PackedStringArray(["--verification-dir="+event_dir,"--theme=day"]))
		while m.session.state == "recovering": m._process(0)
		m._process(0)
		if event == "aid":
			ok("offline aid card",m.recovery_results.visible and m.recovery_results.info.text.contains("救助 1 次"))
			await capture(sv,"07-aid-offline")
		else:
			eq("UI bankrupt state",m.session.state,"bankrupt")
			ok("bankrupt report view enabled",not m.recovery_btn.disabled)
			m.recovery_btn.pressed.emit()
			ok("bankrupt dropped result visible",m.recovery_results.info.text.contains("破产 是") and m.recovery_results.info.text.contains("未计入 60 秒"))
			await capture(sv,"08-bankrupt-result")
			m.recovery_results.close()
			m._open_new_round()
			ok("bankrupt new round confirmation",m.confirm.visible and m.confirm.info.text.contains("本轮已破产"))
			await capture(sv,"09-bankrupt-new-round")
		sv.free()

func run() -> void:
	cat = Catalog.load_dir()["catalog"]
	eco = Econ.load_dir()["eco"]
	DirAccess.make_dir_recursive_absolute(scratch)
	DirAccess.make_dir_recursive_absolute(screens)
	upgrades()
	recovery()
	sessions()
	await ui()
	var fails := results.filter(func(r):return not r["ok"]).size()
	var f := FileAccess.open(out,FileAccess.WRITE)
	f.store_string(JSON.stringify({"runner":"ft05_runner.gd","checks":results.size(),"failures":fails,"measurements":measures,"results":results},"  "))
	f.close()
	print("FT05 checks=%d failures=%d measures=%s" % [results.size(),fails,str(measures)])
	quit(0 if fails == 0 else 1)
