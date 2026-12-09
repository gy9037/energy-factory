extends SceneTree
## FIRST-RUN-HOTFIX real first-run walkthrough (external driver; tests/ is excluded from the exported
## pack, so the packaged run drives the pack's actual main scene through a real renderer/window).
## Walks the actual first-run UX: new save -> 新手引导 · 1/5 entry card -> 开始引导 opens the tutorial
## panel (TUT-01) -> close it -> build G1/C1/N1-N4/U1 through the real map input -> first sale (real
## clock, 2.1 s) -> research priority, earn RP, research T1-01 (accelerated clock, disclosed below) ->
## click a fogged E1 cell, buy it through the dialog, fog gone -> save (shutdown) -> reopen: layout,
## E1 and fog state persist. Screenshots + world snapshots + result.json under --walkout=<abs>.
## Time acceleration: only the RP accumulation is accelerated (wall/mono clocks advanced 1 s per frame,
## ~60x) because T1-01 needs 120 RP and a new save starts at 0 RP (~200 s real time otherwise). All
## interactions (card, panel, builds, fog click, purchase, save/reopen) run on real clocks.
## Run (packaged): <engine> --main-pack <app.pck> --script tests/formal/firstrun_walkthrough.gd ++ \
##        --verification-dir=<abs> --walkout=<abs> --theme=day

const Main = preload("res://src/formal/formal_main.gd")
const World = preload("res://src/formal/model/world.gd")
const Codec = preload("res://src/formal/save/codec.gd")
const Dec = preload("res://src/formal/model/dec.gd")
var m
var out := ""
var source_sha := ""
var results: Array = []
var wall_ms := 0
var mono_us := 0
var accel := false
var _last_real_mono := 0


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--walkout="):
			out = a.substr(10)
		if a.begins_with("--source-sha="):
			source_sha = a.trim_prefix("--source-sha=")
	call_deferred("run")


func ok(name_: String, pass_: bool, detail = "") -> void:
	results.append({"name": name_, "ok": pass_, "detail": str(detail)})
	if not pass_:
		print("FAIL ", name_, " ", detail)


func frames(n := 4) -> void:
	for i in n:
		await process_frame


## Advance the session's virtual clocks by the real elapsed time since the last call (continuous also
## after the disclosed acceleration: the clock never jumps back, so no recovery trigger fires).
func _real_now() -> void:
	var t := Time.get_ticks_usec()
	if _last_real_mono == 0:
		_last_real_mono = t
	var dt := t - _last_real_mono
	_last_real_mono = t
	wall_ms += dt / 1000
	mono_us += dt


## Real-clock frames: the session clocks follow the actual elapsed time, so the game ticks for real.
func real_frames(n := 4) -> void:
	for i in n:
		_real_now()
		await process_frame


## Real-clock wait for the given wall milliseconds (the session keeps ticking meanwhile).
func real_wait(ms: int) -> void:
	var until := Time.get_ticks_msec() + ms
	while Time.get_ticks_msec() < until:
		_real_now()
		await process_frame


func screenshot(name_: String) -> void:
	await real_frames()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out.path_join(name_ + ".png"))


func snapshot(name_: String) -> void:
	var f := FileAccess.open(out.path_join(name_ + ".json"), FileAccess.WRITE)
	f.store_string(Codec.payload_text(m.session.world))
	f.close()


func click(p: Vector2) -> void:
	var motion := InputEventMouseMotion.new()
	motion.position = p
	motion.global_position = p
	root.push_input(motion, true)
	for down in [true, false]:
		var e := InputEventMouseButton.new()
		e.position = p
		e.global_position = p
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = down
		e.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
		root.push_input(e, true)
	await real_frames(4)


func build_at(kind: String, x: int, y: int) -> void:
	# UI-IMPL-R3 R2: the player's way: open the build column from the rail, scroll the card into view,
	# click it (a click on the card is the same kind_chosen the menu emits).
	if not m.menu.visible:
		await click(m.nav_build_btn.get_global_rect().get_center())
	var card: Control = m.menu.button(kind)
	m.menu._scroll.ensure_control_visible(card)
	await real_frames(2)
	await click(card.get_global_rect().get_center())
	ok("build card click starts building " + kind, m.building_kind() == kind, m.building_kind())
	var rect: Rect2i = m.view.basis.cell_rect(x, y)
	await click(m.view.get_global_position() + Vector2(rect.get_center()))


func card_btn(n: String) -> Button:
	return m.tutorial_card.find_child(n, true, false)


## One accelerated game second per frame (~60x) while accel is true: RP research only.
func accel_ticks(game_s: int) -> void:
	accel = true
	for i in game_s:
		wall_ms += 1000
		mono_us += 1000000
		await process_frame
	accel = false


func run() -> void:
	DirAccess.make_dir_recursive_absolute(out)
	m = Main.new()
	m.autostart = false
	root.add_child(m)
	m.session_hook = func(s):
		wall_ms = int(Time.get_unix_time_from_system() * 1000.0)
		mono_us = Time.get_ticks_usec()
		_last_real_mono = 0
		s.wall_clock = func(): return wall_ms
		s.mono_clock = func(): return mono_us
	m.boot(OS.get_cmdline_user_args())
	await real_frames(8)
	ok("real window renderer", DisplayServer.get_name() != "headless", DisplayServer.get_name())
	ok("fresh new save ready, 2000 C, no devices", m.session.state == "ready" and m.session.world["coins_uC"] == "2000000000" and m.session.world["devices"].is_empty(), m.session.state)
	ok("verification root selected", m.session.root_mode == "verification", m.session.root)
	if m.session.state != "ready" or m.session.root_mode != "verification":
		# Fail closed: a blocked / errored boot must not be walked through as if it were a new save.
		finish()
		return
	ok("1280x720 window", DisplayServer.window_get_size() == Vector2i(1280,720), DisplayServer.window_get_size())
	ok("fresh world has F01 locked and construction closed", not World.field_rec(m.session.world,"F01").enabled and not m.nav_build_btn.is_visible_in_tree())
	snapshot("00-new-save")
	# First screen: the effect-image style entry card.
	ok("entry card visible on the first screen", m.tutorial_card.visible)
	ok("card title 新手教程 (R9c / R9d3 §2: no 1/5 promise)", m.tutorial_card_title.text == "新手教程", m.tutorial_card_title.text)
	ok("card directs a new player to the first region", m.tutorial_card_label.text.contains("先打开区域"), m.tutorial_card_label.text)
	await screenshot("01-firstrun-card")
	await click(card_btn("TutorialStart").get_global_rect().get_center())
	await real_frames(2)
	ok("开始引导 opens the tutorial panel on TUT-01", m.tutorial_panel.visible and m.session.tutorial_view()["resume_id"] == "TUT-01")
	ok("guided on, card closed", m.session.tutorial_view()["guided"] and not m.tutorial_card.visible)
	await screenshot("02-tutorial-panel")
	m.tutorial_panel.close_btn.pressed.emit()
	await real_frames(2)
	await click(m.information_buttons["region"].get_global_rect().get_center())
	var first: Button = m.information.region_cards["F01"]["button"]
	ok("region offers free unlock", first.text == "免费解锁", first.text)
	await screenshot("02a-locked-region")
	await click(first.get_global_rect().get_center())
	ok("player must confirm the free unlock", m.information.confirmation.visible and not World.field_rec(m.session.world,"F01").enabled)
	await screenshot("02b-unlock-confirm")
	await click(m.information.confirmation.ok_btn.get_global_rect().get_center())
	ok("explicit unlock gives first region without spending coins", World.field_rec(m.session.world,"F01").enabled and m.session.world.coins_uC == "2000000000")
	ok("separate enter action available with construction still closed", m.information.visible and first.text == "进入区域" and not m.nav_build_btn.is_visible_in_tree(), first.text)
	snapshot("02c-unlocked-before-enter")
	await screenshot("02c-unlocked-before-enter")
	await click(first.get_global_rect().get_center())
	ok("first field entry reveals construction", m.nav_build_btn.is_visible_in_tree())
	await screenshot("02d-entered-region")
	# Build the reference chain through the real map input (G1 1×1 + C1 + N1–N4 + U1 + R1; R1 earns
	# the RP that later pays for T1-01).
	for b in [["G1", 2, 2], ["C1", 3, 2], ["N1", 4, 2], ["N2", 6, 2], ["N3", 7, 2], ["N4", 4, 5], ["U1", 6, 5], ["R1", 7, 5]]:
		await build_at(b[0], b[1], b[2])
		ok("built through map input " + b[0], m.session.world["devices"].any(func(d): return d["kind"] == b[0]), m.notice)
		if b[0] == "G1":
			await screenshot("02e-first-build")
	m.input.end_build()
	var coins_after_build: int = World.coins_uC(m.session.world)
	await real_wait(2100)
	ok("complete chain sells power (real clock)", m.session.world["devices"].size() == 8 and World.coins_uC(m.session.world) > coins_after_build,
		[coins_after_build, World.coins_uC(m.session.world)])
	snapshot("03-first-sale")
	await screenshot("03-chain-day")
	# R3 pages a first player opens from the rail (real clicks); each page is closed with its Back.
	ok("healthy initial equipment stays off the rail", not m.information_buttons["devices"].is_visible_in_tree())
	for pg in [["region", "03b-region"], ["operations", "03c-operations"]]:
		await click(m.information_buttons[pg[0]].get_global_rect().get_center())
		await real_frames(3)
		ok("rail opens the %s page" % pg[0], m.information.visible and m.information.page == pg[0], m.information.page)
		await screenshot(pg[1])
		await click(m.information.back.get_global_rect().get_center())
		await real_frames(2)
		ok("返回地图 closes the %s page" % pg[0], not m.information.visible)
	await click(m.top_help_btn.get_global_rect().get_center())
	await real_frames(3)
	ok("top-bar help opens the help panel", m.help_panel.visible, m.help_panel.topic)
	await screenshot("03f-help")
	await click(m.help_panel.close_btn.get_global_rect().get_center())
	await real_frames(2)
	ok("help closes", not m.help_panel.visible)
	# E1 needs T1-01 (120 RP): research priority, then accelerate the clock to earn it (disclosed).
	# UI-IMPL-R3 S1b: priority is on the 运营 page (rail 运营 -> 售电优先（改科研）), clicked for real.
	await click(m.information_buttons["operations"].get_global_rect().get_center())
	await real_frames(2)
	await click(m.information.operation_buttons["priority"].get_global_rect().get_center())
	await real_frames(2)
	m.information.close()
	await real_frames(2)
	ok("research priority on", World.field_rec(m.session.world, "F01")["priority"] == "research")
	await accel_ticks(260)
	ok("RP earned", Dec.parse(m.session.world["rp_uRP"])["v"] >= 120000000, m.session.world["rp_uRP"])
	# R3: research on the 研究 page: card T1-01 -> detail -> 研究… -> 确认研究 (real clicks).
	await click(m.information_buttons["research"].get_global_rect().get_center())
	await real_frames(3)
	var card_t: Control = m.information.research_cards["T1-01"]["button"]
	m.information.scroll.ensure_control_visible(card_t)
	await real_frames(2)
	await click(card_t.get_global_rect().get_center())
	await real_frames(3)
	ok("T1-01 card opens its detail with research available", m.information.tech_detail == "T1-01" and not m.information.research_go.disabled, m.information.research_go.text)
	await screenshot("03d-research-detail")
	await click(m.information.research_go.get_global_rect().get_center())
	await real_frames(3)
	ok("研究… opens the confirmation", m.information.confirmation.visible)
	await click(m.information.confirmation.ok_btn.get_global_rect().get_center())
	await real_frames(4)
	ok("T1-01 researched", "T1-01" in m.session.world["researched"])
	snapshot("03e-first-research-complete")
	await screenshot("03e-first-research-complete")
	await click(m.information.back.get_global_rect().get_center())
	await real_frames(2)
	# Buy E1 by clicking a fogged cell: dialog opens, purchase fades the fog.
	# R9g-2: notices dock above the map (the map gives way), so pick an E1 cell that is fully inside the visible
	# map rect (the first one in grid order can sit above the top edge while a notice is docked).
	var e1_cell := Vector2i(-1, -1)
	var vis: Rect2 = Rect2(m.view.map_rect()).grow(-4.0)
	for y in m.cat.fields["F01"]["h"]:
		for x in m.cat.fields["F01"]["w"]:
			if World.land(m.cat, m.session.world, "F01", x, y).get("eid", "") == "F01-E1" \
					and vis.encloses(Rect2(m.view.basis.cell_rect(x, y))):
				e1_cell = Vector2i(x, y)
				break
		if e1_cell.x >= 0:
			break
	var e1_rect: Rect2i = m.view.basis.cell_rect(e1_cell.x, e1_cell.y)
	await click(m.view.get_global_position() + Vector2(e1_rect.get_center()))
	await real_frames(2)
	ok("click on a fogged E1 cell opens the purchase dialog", m.dialog.visible and m.dialog.eid == "F01-E1", m.dialog.eid)
	ok("E1 confirm enabled (tech + coins)", not m.dialog.ok_btn.disabled, m.dialog.info.text)
	m.dialog.ok_btn.pressed.emit()
	await real_frames(3)
	ok("E1 bought", "F01-E1" in World.field_rec(m.session.world, "F01")["expansions_bought"])
	ok("E1 fog gone (no non-ghost E1 fog)",
		not (m.view.fog_model.get("fogged", []) as Array).any(func(e): return e["eid"] == "F01-E1" and not e.get("ghost", false)), m.view.fog_model)
	ok("E2 still fogged", (m.view.fog_model.get("fogged", []) as Array).any(func(e): return e["eid"] == "F01-E2"))
	# R7 / R9a (terrain obstacle layers; v3 from R9a): the bought pack's obstacle layer fades out, E2's stays (display only).
	ok("terrain: E1 obstacle fading or gone, E2 obstacle shown",
		not m.view._terr.is_empty() and m.view.obstacle_alphas()["F01-E1"] < 1.0 and m.view.obstacle_alphas()["F01-E2"] == 1.0, m.view.obstacle_alphas())
	await screenshot("04-after-e1")
	snapshot("04-after-e1")
	# Save (shutdown commits) and reopen: everything persists, the fog stays gone.
	m.session.shutdown()
	ok("save shutdown releases lock", not m.session.store.locked)
	var saved_devices: int = m.session.world["devices"].size()
	var saved_bought: Array = World.field_rec(m.session.world, "F01")["expansions_bought"].duplicate()
	root.remove_child(m)
	m.free()
	m = Main.new()
	m.autostart = false
	root.add_child(m)
	m.session_hook = func(s):
		s.wall_clock = func(): return wall_ms
		s.mono_clock = func(): return mono_us
	m.boot(OS.get_cmdline_user_args())
	while m.session.state == "recovering":
		await real_frames(1)
	ok("same dir reopen ready", m.session.state == "ready", m.session.state)
	ok("reopen: devices persist", m.session.world["devices"].size() == saved_devices)
	ok("reopen: E1 still bought, no E1 fog",
		World.field_rec(m.session.world, "F01")["expansions_bought"] == saved_bought
		and not (m.view.fog_model.get("fogged", []) as Array).any(func(e): return e["eid"] == "F01-E1" and not e.get("ghost", false)))
	ok("reopen: terrain E1 obstacle rebuilt cleared (no fade), E2 shown",
		m.view.obstacle_alphas() == {"F01-E1": 0.0, "F01-E2": 1.0} and m.view._fog_ghost.is_empty(), m.view.obstacle_alphas())
	await screenshot("05-reopen")
	snapshot("05-reopen")
	m.session.shutdown()
	finish()


## Writes result.json (used both at the normal end and on a fail-closed abort) and quits.
func finish() -> void:
	var fails := results.filter(func(v): return not v["ok"]).size()
	var f := FileAccess.open(out.path_join("result.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify({"source_sha": source_sha, "window": str(DisplayServer.window_get_size()), "renderer": DisplayServer.get_name(), "checks": results.size(), "failures": fails,
		"input": "synthetic Viewport events / menu signals; real renderer; real clock except the disclosed RP accumulation acceleration (~60x, wall+mono +1 s per frame for ~260 s)", "results": results}, "  "))
	f.close()
	print("FIRSTRUN_WALK checks=%d failures=%d" % [results.size(), fails])
	quit(0 if fails == 0 else 1)
