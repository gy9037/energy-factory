extends "res://tests/formal/ft03_ui_runner.gd"
## M1 A+ regression through Commands, Tick, real saved Sessions and the real UI.
## Fake clocks / explicit broken-state fixtures are not a natural real-time playtest.
## The inherited harness mounts the actual UI and records synthetic input separately.

const CommandsM1 = preload("res://src/formal/model/commands.gd")
const SessionM1 = preload("res://src/formal/session/session.gd")
const StoreM1 = preload("res://src/formal/save/world_store.gd")
const CodecM1 = preload("res://src/formal/save/codec.gd")
const TickM1 = preload("res://src/formal/model/tick.gd")
const EconM1 = preload("res://src/formal/model/econ.gd")
const ProgressM1 = preload("res://src/formal/model/progress.gd")
const ArtM1 = preload("res://src/formal/ui/art_v004.gd")
var eco_m1
var out_dir := ""


func _main(out: String) -> void:
	var t0 := Time.get_ticks_msec()
	out_dir = out.get_base_dir()
	DirAccess.make_dir_recursive_absolute(out_dir)
	DirAccess.make_dir_recursive_absolute(scratch)
	cat = Catalog.load_dir()["catalog"]
	eco_m1 = EconM1.load_dir()["eco"]
	wall_ms = 1780000000000
	mono_us = 1000000
	cur = "M1-repair"
	t_repair()
	cur = "M1-saved-commands"
	t_saved_commands()
	cur = "M1-round"
	t_round()
	cur = "M1-UI"
	await t_ui_m1()
	await unmount()
	_finish(out, t0)


func boot_m1() -> Dictionary:
	var w := World.new_world(cat, wall_ms)
	for b in [["G1",2,2], ["C1",3,2], ["N1",4,2], ["N2",6,2], ["N3",7,2], ["N4",4,5], ["U1",6,5], ["R1",7,5]]:
		w = CommandsM1.build(cat, w, "F01", b[0], b[1], b[2], 0)["world"]
	return w


func broken(w: Dictionary, thermal := false) -> Dictionary:
	var d := World.device(w, 1)
	d["life_ms"] = 0
	d["status"] = "heat_broken" if thermal else "normal_expired"
	d["heat_mH"] = 200000 if thermal else 0
	d["expired_t"] = w["t"]
	return w


func payload(w: Dictionary) -> String:
	return CodecM1.payload_text(w)


func valid(w: Dictionary, why: String) -> void:
	eq(why + " world valid", World.validate(cat, w), [])


func t_repair() -> void:
	var w := boot_m1()
	var before := payload(w)
	var r := CommandsM1.repair(cat, w, 1, "ok")
	ok("healthy generator repair refused", not r["ok"])
	eq("healthy refusal immutable", payload(w), before)
	ok("non-generator repair refused", not CommandsM1.repair(cat, w, 2, "ok")["ok"])
	ok("missing generator refused", not CommandsM1.repair(cat, w, 999, "ok")["ok"])
	for level in 3:
		eq("G1 normal fee L%d" % level, cat.repair_fee_C("G1", level, false), [45,54,68][level])
		eq("G1 thermal fee L%d" % level, cat.repair_fee_C("G1", level, true), [120,144,180][level])
	for thermal in [false, true]:
		w = broken(boot_m1(), thermal)
		var status: String = w["devices"][0]["status"]
		before = payload(w)
		var poor: Dictionary = w.duplicate(true)
		poor["coins_uC"] = "0"
		var poor_before := payload(poor)
		ok("insufficient repair refused", not CommandsM1.repair(cat, poor, 1, status)["ok"])
		eq("poor immutable", payload(poor), poor_before)
		ok("stale status refused", not CommandsM1.repair(cat, w, 1, "ok")["ok"])
		r = CommandsM1.repair(cat, w, 1, status)
		ok("broken repair accepted", r["ok"])
		eq("command input immutable", payload(w), before)
		var c: Dictionary = r["world"]
		var d := World.device(c, 1)
		var fee: int = 120 if thermal else 45
		var duration: int = 10 if thermal else 5
		eq("charged once", World.coins_uC(w) - World.coins_uC(c), fee * Dec.UC_PER_C)
		eq("repair deadline", d["repair"]["end_t"], w["t"] + duration)
		eq("repair does not reset heat", d["heat_mH"], w["devices"][0]["heat_mH"])
		eq("repair not layout revision", c["fields"][0]["field_rev"], w["fields"][0]["field_rev"])
		ok("repeat repair refused", not CommandsM1.repair(cat, c, 1, status)["ok"])
		valid(c, "repair")
		var cancel: Dictionary = CommandsM1.cancel_repair(cat, c, 1)["world"]
		eq("cancel no refund", cancel["coins_uC"], c["coins_uC"])
		eq("cancel same breakdown", cancel["devices"][0]["status"], status)
		eq("cancel paused", cancel["devices"][0]["gen_on"], false)
		eq("cancel cleared timer", cancel["devices"][0]["repair"], null)
		ok("repeat cancel refused", not CommandsM1.cancel_repair(cat, cancel, 1)["ok"])
		for i in duration:
			var tick := TickM1.step(cat, eco_m1, c)
			eq("repair tick has no sale income %d" % i, tick["income_uC"], 0)
		d = World.device(c, 1)
		# Completion is at the next tick's start, not an early generating tick.
		eq("at deadline still timer", d["repair"]["end_t"], c["t"])
		var life_before: int = d["life_ms"]
		TickM1.step(cat, eco_m1, c)
		eq("completion clears timer", d["repair"], null)
		eq("completion class healthy", d["status"], "ok")
		eq("thermal stays paused; normal restores switch", d["gen_on"], not thermal)
		ok("life restored", d["life_ms"] > life_before)
		valid(c, "completion")
	# Real 600 simulation seconds, normal new-world rates, no pre-expired fixture.
	w = boot_m1()
	for i in 600:
		var tick := TickM1.step(cat, eco_m1, w)
		if not tick["ok"]:
			ok("natural tick", false, tick["errors"])
			break
	eq("normal lifetime reaches 600 seconds", w["devices"][0]["status"], "normal_expired")
	eq("adjacent C1 keeps G1 cold", w["devices"][0]["heat_mH"], 0)
	ok("natural chain earns money", World.coins_uC(w) > 980 * Dec.UC_PER_C)
	w = CommandsM1.repair(cat, w, 1, "normal_expired")["world"]
	valid(w, "natural repair")
	# Paused residual heat still wears; no automatic cooling without C.
	w = boot_m1()
	w["devices"].remove_at(1)
	w["devices"][0]["heat_mH"] = 101000
	w = CommandsM1.set_gen_on(cat, w, 1, false)["world"]
	var life: int = w["devices"][0]["life_ms"]
	TickM1.step(cat, eco_m1, w)
	eq("paused residual heat unchanged", w["devices"][0]["heat_mH"], 101000)
	eq("paused residual overheat wears 10s", w["devices"][0]["life_ms"], life - 10000)
	ok("stale pause refused", not CommandsM1.set_gen_on(cat, w, 1, false)["ok"])


func saved_session(name: String, w: Dictionary):
	var dir := fresh(name)
	DirAccess.make_dir_recursive_absolute(dir)
	var store = StoreM1.new(cat, dir)
	store.open()
	ok("fixture committed", store.commit(w)["ok"])
	store.close()
	var s = SessionM1.new()
	pin_clocks(s)
	s.start(PackedStringArray(["--verification-dir=" + dir]))
	while s.state == "recovering":
		s.frame()
	return s


func t_saved_commands() -> void:
	for command in ["repair", "cancel_repair", "gen_on"]:
		var w := broken(boot_m1())
		if command == "cancel_repair":
			w = CommandsM1.repair(cat, w, 1, "normal_expired")["world"]
		var s = saved_session("cmd-" + command, w)
		var before := payload(s.world)
		var args_: Array = [1, "normal_expired"] if command == "repair" else ([1] if command == "cancel_repair" else [1, false])
		s.store.fault = {"rename": "absent"}
		ok(command + " save failure", not s.submit(command, args_)["ok"])
		eq(command + " halted", s.state, "halted")
		eq(command + " candidate not published", payload(s.world), before)
		ok(command + " halted command refused", not s.submit(command, args_)["ok"])
		var candidate: Dictionary = s.pending.duplicate(true)
		s.store.fault = {}
		ok(command + " retry", s.retry()["ok"])
		# Store changes seq only. Verify each relevant value survived exactly once.
		var after: Dictionary = s.world.duplicate(true)
		after["seq"] = candidate["seq"]
		eq(command + " fixed candidate published once", payload(after), payload(candidate))
		var cand: Dictionary = CodecM1.decode(cat, CodecM1.envelope_bytes(s.world))["world"]
		ok(command + " successful saved state valid", not cand.is_empty())
		valid(s.world, command)
		s.store.close()


func t_round() -> void:
	for bankrupt in [0, 1]:
		var w := broken(boot_m1())
		w["t"] = 20
		w["bankrupt"] = bankrupt
		w["rp_uRP"] = "123456789"
		w["first_aid_used"] = 1
		w["achievements"] = {"v": 1, "earned": ["A01"]}
		w["tutorial"] = ProgressM1.default_tutorial(cat.field_order, w["round_index"])
		w["tutorial"]["completed"] = ["TUT-01"]
		w["tutorial"]["skipped"] = ["TUT-02"]
		w["tutorial"]["seen_help"] = ["H01"]
		w["tutorial"]["guided"] = true
		w["tutorial"]["resume_id"] = "TUT-03"
		var s = saved_session("round-" + str(bankrupt), w)
		var before := payload(s.world)
		var id_before: int = s.world["next_device_id"]
		s.store.fault = {"write": true}
		ok("round commit fails", not s.new_round()["ok"])
		eq("round failure old memory", payload(s.world), before)
		eq("round failure halted", s.state, "halted")
		ok("round pending marked", s.pending_new_round)
		wall_ms += 3600000
		s.store.fault = {"rename": "absent"}
		ok("round repeated failure", not s.retry()["ok"])
		ok("round flag kept", s.pending_new_round)
		wall_ms += 1000
		s.store.fault = {}
		ok("round retry succeeds", s.retry()["ok"])
		eq("round retry current anchor", s.world["wall_consumed_ms"], wall_ms)
		eq("round keeps simulation time", s.world["t"], 20)
		eq("round increments once", s.world["round_index"], 2)
		eq("round money", s.world["coins_uC"], "2000000000")
		eq("round devices empty", s.world["devices"], [])
		eq("round keeps RP", s.world["rp_uRP"], "123456789")
		eq("round keeps research", s.world["researched"], w["researched"])
		eq("round keeps achievements", s.world["achievements"], w["achievements"])
		for k in ["v", "completed", "skipped", "seen_help", "guided", "resume_id"]:
			eq("round keeps tutorial " + k, s.world["tutorial"][k], w["tutorial"][k])
		eq("round resets tutorial facts", s.world["tutorial"]["facts"],
			ProgressM1.default_facts(cat.field_order, s.world["round_index"]))
		eq("round id monotonic", s.world["next_device_id"], id_before)
		eq("round aid reset", s.world["first_aid_used"], 0)
		eq("round bankruptcy reset", s.world["bankrupt"], 0)
		ok("round pending cleared", not s.pending_new_round)
		valid(s.world, "round")
		s.store.close()
	var w := boot_m1()
	var r := CommandsM1.new_round(cat, w, wall_ms - 100000)
	eq("round never moves anchor back", r["world"]["wall_consumed_ms"], w["wall_consumed_ms"])
	# Crash after a failed manual round: ONLINE replays the old checkpoint; BANKRUPT stays stopped.
	for bankrupt in [0, 1]:
		w = boot_m1()
		w["bankrupt"] = bankrupt
		var s = saved_session("round-crash-" + str(bankrupt), w)
		if bankrupt == 0:
			for i in 20:
				wall_ms += 1000
				mono_us += 1000000
				s.frame()
			eq("online unsaved t", s.world["t"], 20)
			eq("online saved checkpoint t", s.ckpt_t, 15)
		s.store.fault = {"write": true}
		ok("crash branch round fails", not s.new_round()["ok"])
		var dir: String = s.root
		s.store.close() # no exit save; drop the pending candidate as a killed process would
		wall_ms += 3600000
		s = SessionM1.new()
		pin_clocks(s)
		s.start(PackedStringArray(["--verification-dir=" + dir]))
		while s.state == "recovering":
			s.frame()
		eq("crash keeps old round", s.world["round_index"], 1)
		eq("crash original round t replay", s.world["t"], 3620 if bankrupt == 0 else 0)
		eq("crash source state restored", s.state, "ready" if bankrupt == 0 else "bankrupt")
		s.store.close()


func inside(rect: Rect2, bounds: Rect2) -> bool:
	return bounds.encloses(rect)


func t_ui_m1() -> void:
	for dims in WINDOWS:
		for pct in SCALES:
			await mount(fresh("ui-%d-%d" % [dims.x,pct]), dims, pct)
			var w := broken(boot_m1(), true)
			w["devices"].remove_at(1) # no C: both warnings must fit with the action buttons.
			m.session.world = w
			m.h_select(1)
			await frames(5)
			var bounds := Rect2(Vector2.ZERO, Vector2(dims))
			ok("selected generator has no-C/overheat warning %s/%s" % [dims,pct], m.panel.warn.visible and m.panel.warn.text.contains("超温"))
			ok("repair button fits %s/%s" % [dims,pct], inside(m.panel.repair_btn.get_global_rect(), bounds), m.panel.repair_btn.get_global_rect())
			ok("pause button fits %s/%s" % [dims,pct], inside(m.panel.gen_btn.get_global_rect(), bounds), m.panel.gen_btn.get_global_rect())
			m._on_repair()
			await frames(5)
			ok("heat repair needs confirmation", m.confirm.visible)
			ok("heat confirmation fits %s/%s" % [dims,pct], inside(m.confirm.title.get_parent().get_parent().get_global_rect(), bounds), m.confirm.title.get_parent().get_parent().get_global_rect())
			var before := payload(m.session.world)
			m.confirm.cancel_btn.pressed.emit()
			eq("cancel confirm unchanged", payload(m.session.world), before)
			m._open_new_round()
			await frames(5)
			ok("round confirmation fits %s/%s" % [dims,pct], inside(m.confirm.title.get_parent().get_parent().get_global_rect(), bounds), m.confirm.title.get_parent().get_parent().get_global_rect())
			m.confirm.close()
			# Anchors: art scale matches real cell geometry independently of HUD scale.
			for zoom in GridBasis.ZOOMS:
				m.view.basis.zi = GridBasis.ZOOMS.find(zoom)
				var sr: Rect2 = m.view.sprite_rect("G1",2,2,0)
				var expected := Vector2(m.view.basis.cell_pos(2,2))
				# UI-IMPL-R3 S1c: G1 is 1x1; its art base point (FieldView.G1_BASE) sits on the logical cell centre.
				var base_px: Vector2 = sr.position + m.view.G1_BASE[0] * 0.96 * zoom / 100.0
				var centre: Vector2 = expected + Vector2(m.view.basis.cell_size()) * 0.5
				ok("G1 anchor %s/%s/%s" % [dims,pct,zoom], base_px.distance_to(centre) < 1.0, [base_px, centre])
			for kind in ArtM1.GEOM:
				for rot in 4:
					ok("asset exists %s r%d" % [kind,rot], m.view.building_art(kind,rot) != null)
			# Drawing all eight together exercises painter sorting in a rendering run.
			for theme_ in ["day","night"]:
				m.view.set_art_theme(theme_)
				m.view.queue_redraw()
				await frames(3)
				if DisplayServer.get_name() != "headless":
					await RenderingServer.frame_post_draw
					var img := sv.get_texture().get_image()
					img.save_png(out_dir.path_join("%dx%d-%d-%s.png" % [dims.x,dims.y,pct,theme_]))
