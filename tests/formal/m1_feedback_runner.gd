extends SceneTree
## M1-IR-01/02 targeted presentation checks. Real Session/store, controlled clocks and explicit
## bootstrap/repair fixtures. Does not rerun the natural 600-second or research/expansion route.
const Main = preload("res://src/formal/formal_main.gd")
const Catalog = preload("res://src/formal/content/catalog.gd")
const World = preload("res://src/formal/model/world.gd")
const Commands = preload("res://src/formal/model/commands.gd")
const Store = preload("res://src/formal/save/world_store.gd")
const Codec = preload("res://src/formal/save/codec.gd")
const Feedback = preload("res://src/formal/ui/operating_feedback.gd")
var cat
var m
var sv: SubViewport
var wall := 1780000000000
var mono := 1000000
var scratch := ""
var out := ""
var screens := ""
var results: Array = []
var tail_after_t := -1

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--scratch="): scratch = a.substr(10)
		if a.begins_with("--out="): out = a.substr(6)
		if a.begins_with("--screens="): screens = a.substr(10)
	call_deferred("run")

func ok(label: String, pass_: bool, detail = "") -> void:
	results.append({"name":label,"ok":pass_,"detail":str(detail) if not pass_ else ""})
	if not pass_: print("FAIL ",label," :: ",detail)

func eq(label: String, got, want) -> void:
	ok(label,got == want,[got,want])

func bootstrap() -> Dictionary:
	var w := World.new_world(cat,wall)
	for b in [["G1",2,2],["C1",3,2],["N1",4,2],["N2",6,2],["N3",7,2],["N4",4,5],["U1",6,5],["R1",7,5]]:
		w = Commands.build(cat,w,"F01",b[0],b[1],b[2],0)["world"]
	return w

func frames(n := 4) -> void:
	for i in n: await process_frame

func unmount() -> void:
	if sv != null:
		sv.free()
		sv = null
		m = null
	await process_frame

func mount(w: Dictionary, name_: String, gap := 0, pct := 100) -> void:
	await unmount()
	var dir := scratch.path_join(name_)
	DirAccess.make_dir_recursive_absolute(dir)
	var store = Store.new(cat,dir)
	store.open()
	ok("fixture legal " + name_,World.validate(cat,w).is_empty(),World.validate(cat,w))
	ok("fixture committed " + name_,store.commit(w)["ok"])
	store.close()
	wall = w["wall_consumed_ms"] + gap
	mono = 1000000
	sv = SubViewport.new()
	sv.size = Vector2i(1280,720)
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(sv)
	m = Main.new()
	m.autostart = false
	sv.add_child(m)
	m.set_process(false)
	m.session_hook = func(s):
		s.wall_clock = func(): return wall
		s.mono_clock = func(): return mono
		s.changed.connect(func():
			if s.world.get("t",-2) == tail_after_t and s.world.get("catchup") == null:
				tail_after_t = -1
				wall += 1000)
	m.boot(PackedStringArray(["--verification-dir="+dir,"--ui-scale="+str(pct),"--theme=day"]))
	while m.session.state == "recovering": m._process(0)
	m._process(0)
	await frames()

func step() -> void:
	wall += 1000
	mono += 1000000
	m._process(0)

func label_text(name_: String) -> String:
	var n = m.find_child(name_,true,false)
	return n.text if n != null else ""

func capture(name_: String) -> void:
	if DisplayServer.get_name() == "headless": return
	await frames()
	await RenderingServer.frame_post_draw
	sv.get_texture().get_image().save_png(screens.path_join(name_+".png"))

func run() -> void:
	cat = Catalog.load_dir()["catalog"]
	DirAccess.make_dir_recursive_absolute(scratch)
	DirAccess.make_dir_recursive_absolute(screens)
	await mount(bootstrap(),"sale")
	step()
	ok("IR01 operating time visible",label_text("OperatingTime").begins_with("第 ") and label_text("OperatingTime").contains(" 天 · "),label_text("OperatingTime"))  # UI-IMPL-R3 S1: was contains("经营第")
	ok("IR01 actual field flow visible",label_text("OperatingFeedback").contains("售电 24"),label_text("OperatingFeedback"))
	for id in [3,4,5,6]:
		m.h_select(id)
		ok("IR01 network real input/capacity #"+str(id),m.panel.body.text.contains("实际输入") and m.panel.body.text.contains("80 电量/秒"),m.panel.body.text)
	await capture("01-sale-network")
	ok("priority command accepted",m.session.submit("priority",["F01","research"])["ok"])
	eq("command invalidates old-mode snapshot",m.session.last_step,{})
	step()
	var flow: Dictionary = Feedback.field(m.session.last_step,"F01")
	eq("research mode same tick allocation",[flow["out"]["sold"],flow["out"]["research"],flow["out"]["income_uC"],flow["out"]["rp_uRP"]],[18000,6000,900000,600000])
	ok("research split visible",label_text("OperatingFeedback").contains("售电 18 电量/秒") and label_text("OperatingFeedback").contains("科研 6 电量/秒"),label_text("OperatingFeedback"))
	m.h_select(6)
	ok("N4 distribution visible",m.panel.body.text.contains("配电分配：售电 18 电量/秒 · 科研 6 电量/秒"),m.panel.body.text)
	await capture("01b-research-distribution")
	# Checkpoint failure: never expose the candidate's flow ahead of published world.
	for i in 13: step()
	m.session.store.fault = {"write":true}
	var before := Codec.payload_text(m.session.world)
	var old_step: Dictionary = m.session.last_step.duplicate(true)
	step()
	eq("flow checkpoint halted",m.session.state,"halted")
	eq("failed tick not published",Codec.payload_text(m.session.world),before)
	eq("failed tick snapshot not published",m.session.last_step,old_step)
	m.session.store.fault = {}
	m._on_retry()
	eq("retry flow matches committed world",m.session.last_step["t"]+1,m.session.world["t"])
	await unmount()
	for id in [3,4,5,6]:
		var missing := bootstrap()
		missing["devices"].remove_at(id-1)
		await mount(missing,"missing"+str(id))
		step()
		var text_ := label_text("OperatingFeedback")
		ok("missing stage identifies N"+str(id-2),text_.contains("缺段") and text_.contains("N"+str(id-2)),text_)
		ok("missing stage no fake delivery",text_.contains("售电 0 电量/秒") and text_.contains("科研 0 电量/秒") and text_.contains("弃电 24 电量/秒"),text_)
		if id == 4: await capture("01c-missing-transmission")
	# Explicit legal fixture, not natural purchases: 96E source / 80E upstream with parallel N1.
	var limited := bootstrap()
	for at in [Vector2i(2,6),Vector2i(5,6),Vector2i(7,6)]:
		limited["devices"].append(World.new_device(cat,limited["next_device_id"],"G1","F01",at.x,at.y,0))
		limited["next_device_id"] += 1
	limited["devices"].append(World.new_device(cat,limited["next_device_id"],"N1","F01",8,6,0))
	limited["next_device_id"] += 1
	await mount(limited,"capacity")
	step()
	m.h_select(3)
	ok("single vs parallel capacity separated",m.panel.body.text.contains("单座额定容量 80 电量/秒") and m.panel.body.text.contains("有效容量 160 电量/秒"),m.panel.body.text)
	ok("actual upstream throughput 80",m.panel.body.text.contains("实际输入 80 电量/秒") and m.panel.body.text.contains("实际通过 80 电量/秒"),m.panel.body.text)
	ok("bottleneck names N2 and N3",label_text("OperatingFeedback").contains("输电 N2、降压 N3"),label_text("OperatingFeedback"))
	await capture("01d-capacity-bottleneck")
	await unmount()
	var w := bootstrap()
	w["devices"][0]["status"] = "normal_expired"
	w["devices"][0]["life_ms"] = 0
	w["devices"][0]["expired_t"] = 0
	w = Commands.repair(cat,w,1,"normal_expired")["world"]
	await mount(w,"repair61",61000)
	var card = m.find_child("RecoveryResults",true,false)
	ok("IR02 >=60s card visible",card != null and card.visible)
	ok("IR02 acknowledge has keyboard focus",sv.gui_get_focus_owner() == m.recovery_results.ok_btn)
	var text_ := label_text("RecoveryInfo")
	ok("IR02 repair count visible",text_.contains("维修完成 1"),text_)
	ok("IR02 exact net money visible",text_.contains("67.2 金币"),text_)
	await capture("02-repair-long-card")
	# A later one-second focus recovery must not overwrite the unacknowledged 61-second result.
	wall += 1000
	m.session.resume_hint = true
	m._process(0)
	card = m.find_child("RecoveryResults",true,false)
	ok("IR02 long card survives short recovery",card != null and card.visible)
	text_ = label_text("RecoveryInfo")
	ok("IR02 complete recovery includes 62 seconds",text_.contains("有效补算 62 秒") and text_.contains("维修完成 1"),text_)
	await capture("03-short-after-long")
	before = Codec.payload_text(m.session.world)
	m.recovery_results.ok_btn.pressed.emit()
	eq("acknowledge does not credit or save again",Codec.payload_text(m.session.world),before)
	for i in 3: m._process(0)
	ok("acknowledged result does not reopen",not m.recovery_results.visible)
	await unmount()
	tail_after_t = 61
	await mount(w,"two-jobs-one-episode",61000)
	eq("persisted per-job report unchanged",m.session.world["last_report"]["ticks"],1)
	ok("same-episode long+tail fully presented",label_text("RecoveryInfo").contains("有效补算 62 秒") and label_text("RecoveryInfo").contains("维修完成 1"),label_text("RecoveryInfo"))
	await capture("03b-tail-before-first-display")
	await unmount()
	await mount(bootstrap(),"short59",59000)
	card = m.find_child("RecoveryResults",true,false)
	ok("IR02 <60s does not pop",card == null or not card.visible)
	var btn = m.find_child("RecoveryHistory",true,false)
	ok("IR02 short result can be opened",btn != null and not btn.disabled)
	if btn != null: btn.pressed.emit()
	card = m.find_child("RecoveryResults",true,false)
	ok("IR02 short result available on request",card != null and card.visible and label_text("RecoveryInfo").contains("59 秒"))
	await capture("04-short-result-manual")
	await unmount()
	await mount(w,"report-failure")
	m.session.budget_us = 0
	wall += 61000
	m._process(0) # C0 committed, private batch starts, no report yet.
	m.session.store.fault = {"readback":true}
	while m.session.state == "recovering": m._process(0)
	eq("final recovery commit fails",m.session.state,"halted")
	ok("uncommitted result never shown",not m.recovery_results.visible and m.recovery_records.is_empty())
	m.session.store.fault = {}
	m._on_retry()
	m._process(0)
	ok("retried result shows once",m.recovery_results.visible and label_text("RecoveryInfo").contains("维修完成 1"))
	for i in 3: m._process(0)
	ok("retry no duplicated duration",label_text("RecoveryInfo").contains("有效补算 61 秒"),label_text("RecoveryInfo"))
	await unmount()
	var hot := bootstrap()
	hot["devices"].remove_at(1)
	hot["devices"][0]["heat_mH"] = 101000
	hot["devices"][0]["life_ms"] = 1000
	await mount(hot,"heat-event",61000,150)
	ok("thermal breakdown event shown",label_text("RecoveryInfo").contains("热坏 1 台"),label_text("RecoveryInfo"))
	ok("150 percent results box fits",Rect2(0,0,1280,720).encloses(m.recovery_results.box.get_global_rect()),m.recovery_results.box.get_global_rect())
	ok("150 percent acknowledge fits",Rect2(0,0,1280,720).encloses(m.recovery_results.ok_btn.get_global_rect()))
	await capture("05-heat-event-150")
	await unmount()
	# Formatting a complete saved report, including fractional/negative net and event fields.
	var rec := {"ticks":61,"trunc_ms":1500,"dropped_ticks":4,"repairs":2,"heat_broken":3,"first_aid":1,"bankrupt":1,"coins_uC":"-1","rp_uRP":"600000"}
	var full := "\n".join(Feedback.report_lines([rec]))
	ok("all report fields exact",full.contains("1.5 秒") and full.contains("未计入 4 秒") and full.contains("-0.000001 金币") and full.contains("+0.6 研究点") and full.contains("救助 1 次；破产 是"),full)
	eq("report sum avoids int64 overflow",Feedback.add("4611686018427387904","4611686018427387904"),"9223372036854775808")
	eq("report negative cancellation",Feedback.add("-4611686018427387904","4611686018427387905"),"1")
	var fail := results.filter(func(r):return not r["ok"]).size()
	var f := FileAccess.open(out,FileAccess.WRITE)
	f.store_string(JSON.stringify({"runner":"m1_feedback_runner.gd","checks":results.size(),"failures":fail,"input":"controlled-clock Session fixtures, real main UI; rendered screenshots when windowed","results":results},"  "))
	f.close()
	print("M1_FEEDBACK checks=%d failures=%d" % [results.size(),fail])
	quit(0 if fail == 0 else 1)
