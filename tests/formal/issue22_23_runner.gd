extends SceneTree

const World = preload("res://src/formal/model/world.gd")
const Dec = preload("res://src/formal/model/dec.gd")

var wall_ms := 1800000000000
var mono_us := 1000000
var failures := 0


func _initialize() -> void:
	call_deferred("_run")


func check(label: String, actual, expected) -> void:
	if actual != expected:
		failures += 1
		print("FAIL ", label, " | got=", actual, " want=", expected)
	else:
		print("PASS ", label)


func mount(scratch: String):
	var game = load("res://formal_main.tscn").instantiate()
	game.autostart = false
	game.session_hook = func(session):
		session.wall_clock = func(): return wall_ms
		session.mono_clock = func(): return mono_us
	root.add_child(game)
	game.boot(PackedStringArray(["--verification-dir=" + scratch]))
	game.set_process(false)
	return game


func _run() -> void:
	var scratch := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--scratch="):
			scratch = arg.substr("--scratch=".length())
	if scratch.is_empty():
		print("FAIL missing --scratch=<abs>")
		quit(2)
		return

	# 1. Fresh save state: #23 initial left-rail + #22 guide bar & highlight
	var game = mount(scratch)
	check("session ready", game.session.state, "ready")
	check("F01 initially disabled", World.field_rec(game.session.world, "F01").get("enabled", true), false)
	check("nav region visible", game.information_buttons["region"].visible, true)
	check("nav build visible", game.nav_build_btn.visible, true)
	check("nav tutorial renamed to 任务 (N)", game.rail_tutorial_btn.text.begins_with("任务 ("), true)
	check("nav research hidden", game.information_buttons["research"].visible, false)
	check("nav devices hidden", game.information_buttons["devices"].visible, false)
	check("nav operations hidden", game.information_buttons["operations"].visible, false)

	check("old guide bar hidden on fresh start", game.tutorial_card.visible, false)
	check("onboarding guide visible on fresh start", game.onboarding_guide.visible and game.onboarding_guide.active, true)
	check("onboarding guide act 1 title", game.onboarding_guide.act == 1 and game.onboarding_guide.title_label.text.contains("老陈"), true)
	check("guide highlight active", game._guide_highlight != null and game._current_guide_target() != null, true)

	# 2. Unlock F01 via region panel -> completes STEP_1 (+120 C)
	game._open_information("region")
	var panel = game.information
	check("F01 card offers 免费解锁", panel.region_cards["F01"]["button"].text, "免费解锁")
	panel._card_action("F01")
	check("F01 unlock requests confirmation", panel.confirmation.visible, true)
	panel.confirmation.ok_btn.pressed.emit()
	game._refresh()
	check("F01 enabled after confirm", World.field_rec(game.session.world, "F01").get("enabled", false), true)
	check("STEP_1 claimed (+120 C)", int(World.coins_uC(game.session.world) / Dec.UC_PER_C), 2120)
	check("guide advances to act 2", game.onboarding_guide.act == 2, true)

	# Check #23 build menu preview filter: G4 (T2-00) visible, G2 (T2-02) hidden
	game.set_build_open(true)
	check("build preview shows next-tier G4", game.menu.locked_card("G4").visible, true)
	check("build preview hides deeper-tier G2", game.menu.locked_card("G2").visible, false)
	game.set_build_open(false)

	# 3. Build G1 + C1 -> completes STEP_2 (+80 C) and still >= 2 devices
	var r_g1: Dictionary = game.session.submit("build", ["F01", "G1", 2, 2, 0])
	check("build G1 ok", r_g1["ok"], true)
	var r_c1: Dictionary = game.session.submit("build", ["F01", "C1", 3, 2, 0])
	check("build C1 ok", r_c1["ok"], true)
	game._refresh()
	check("STEP_2 claimed (+80 C)", game.navigation_state["claimed"].has("STEP_2"), true)
	check("guide advances to act 3", game.onboarding_guide.act == 3, true)

	# 4. Complete power chain (N1, N2, N3, N4, U1) + tick -> unlocks devices & research, completes STEP_3
	for b in [["F01", "N1", 4, 2, 0], ["F01", "N2", 6, 2, 0], ["F01", "N3", 7, 2, 0], ["F01", "N4", 4, 5, 0], ["F01", "U1", 6, 5, 0]]:
		var rb: Dictionary = game.session.submit("build", b)
		check("build chain " + b[1], rb["ok"], true)
	# Tick 2 seconds so power chain produces coin income
	for _i in range(2):
		wall_ms += 1000
		mono_us += 1000000
		game.session.frame()
	game._refresh()
	check("nav devices unlocked (>=3 devices)", game.information_buttons["devices"].visible, true)
	check("nav research unlocked (power chain sold)", game.information_buttons["research"].visible, true)
	check("STEP_3 claimed", game.navigation_state["claimed"].has("STEP_3"), true)
	check("guide advances to act 4", game.onboarding_guide.act == 4, true)

	# 5. Open 任务 panel -> check 2 tabs
	game.rail_tutorial_btn.pressed.emit()
	check("tutorial panel visible", game.tutorial_panel.visible, true)
	check("tutorial tab main text", game.tutorial_panel.tab_main_btn.text.begins_with("新手主线"), true)
	check("tutorial tab goals text", game.tutorial_panel.tab_goals_btn.text.begins_with("经营/建筑目标"), true)
	check("TabMain visible", game.tutorial_panel.tab_main_btn.visible, true)
	check("TabGoals visible", game.tutorial_panel.tab_goals_btn.visible, true)
	game.tutorial_panel.close()

	# 6. Research T1-01 (via adding RP or R1) -> completes STEP_4
	var r_rp: Dictionary = game.session.submit("task_reward", [0, 200])
	check("grant RP for research test", r_rp["ok"], true)
	var r_tech: Dictionary = game.session.submit("research", ["T1-01"])
	check("research T1-01 ok", r_tech["ok"], true)
	game._refresh()
	check("STEP_4 claimed", game.navigation_state["claimed"].has("STEP_4"), true)
	check("guide enters act 4 task handoff before farewell", game.onboarding_guide.step_id == "ACT4_OPEN_TASKS", true)
	game.rail_tutorial_btn.pressed.emit()
	game._refresh()
	check("guide enters ACT4_PICK_GOAL inside task panel", game.onboarding_guide.step_id == "ACT4_PICK_GOAL", true)
	game.tutorial_panel.task_rows["GOAL_TECH_2"]["track"].pressed.emit()
	game._refresh()
	check("guide enters ACT4_HANDOFF_ACTION after tracking uncompleted goal", game.onboarding_guide.step_id == "ACT4_HANDOFF_ACTION", true)
	var r_step: Dictionary = game.session.submit("build", ["F01", "C1", 2, 4, 0])
	check("handoff real first step build ok", r_step["ok"], true)
	game._refresh()
	check("guide enters act 4 farewell", game.onboarding_guide.step_id == "ACT4_FAREWELL" and game.onboarding_guide.finish_btn.visible, true)

	# 7. Finish farewell -> closes onboarding guide and persists onboarding_done
	game.onboarding_guide.finish_btn.pressed.emit()
	game._open_information("devices")
	game._refresh()
	check("onboarding_done persisted", game.navigation_state.get("onboarding_done", false), true)
	check("onboarding guide hidden after farewell", game.onboarding_guide.visible, false)
	check("guide highlight cleared after farewell", game._current_guide_target() == null, true)

	# 8. Research T2-01 -> unlocks operations
	var r_rp2: Dictionary = game.session.submit("task_reward", [0, 1000])
	check("grant RP for T1-02/T2-00/T2-01", r_rp2["ok"], true)
	game.session.submit("research", ["T1-02"])
	game.session.submit("research", ["T2-00"])
	game.session.submit("research", ["T2-01"])
	game._refresh()
	check("nav operations unlocked", game.information_buttons["operations"].visible, true)

	# 9. Reopen save -> no duplicate rewards, all unlocked navs persist
	var coins_before_reload: int = World.coins_uC(game.session.world)
	game.free()
	game = mount(scratch)
	check("reload preserves coins (no double reward)", World.coins_uC(game.session.world), coins_before_reload)
	check("reload preserves nav research", game.information_buttons["research"].visible, true)
	check("reload preserves nav devices", game.information_buttons["devices"].visible, true)
	check("reload preserves nav operations", game.information_buttons["operations"].visible, true)
	check("reload keeps onboarding guide hidden", game.onboarding_guide.visible, false)

	# 9.5. Settings -> Reset Save (cancel keeps state, confirm wipes disk & memory back to fresh start)
	game.settings_btn.pressed.emit()
	check("settings panel opens", game.settings_panel.visible, true)
	check("reset save button visible", game.settings_panel.reset_save_btn.visible, true)
	game.settings_panel.reset_save_btn.pressed.emit()
	check("reset confirm dialog opens above settings", game.confirm.visible and not game.confirm.ok_btn.disabled, true)
	game.confirm.cancel_btn.pressed.emit()
	check("cancel reset keeps world intact", game.session.world["devices"].size() >= 7 and game.information_buttons["operations"].visible, true)
	game.settings_panel.reset_save_btn.pressed.emit()
	game.confirm.ok_btn.pressed.emit()
	check("reset closes settings panel", game.settings_panel.visible, false)
	check("reset session ready", game.session.state, "ready")
	check("reset F01 disabled again", World.field_rec(game.session.world, "F01").get("enabled", true), false)
	check("reset coins back to 2000", int(World.coins_uC(game.session.world) / Dec.UC_PER_C), 2000)
	check("reset devices cleared", game.session.world["devices"].size(), 0)
	check("reset researched back to T1-00 only", game.session.world["researched"], ["T1-00"])
	check("reset nav research hidden", game.information_buttons["research"].visible, false)
	check("reset nav devices hidden", game.information_buttons["devices"].visible, false)
	check("reset nav operations hidden", game.information_buttons["operations"].visible, false)
	check("reset onboarding guide back to act 1", game.onboarding_guide.visible and game.onboarding_guide.act == 1, true)
	check("reset removed navigation-progress.txt on disk", FileAccess.file_exists(scratch.path_join("navigation-progress.txt")), false)
	check("reset world seq back to 1", int(game.session.world["seq"]), 1)
	game.free()

	# Reopen after reset -> still completely fresh
	game = mount(scratch)
	check("reopen after reset F01 disabled", World.field_rec(game.session.world, "F01").get("enabled", true), false)
	check("reopen after reset coins 2000", int(World.coins_uC(game.session.world) / Dec.UC_PER_C), 2000)
	check("reopen after reset nav research hidden", game.information_buttons["research"].visible, false)
	check("reopen after reset onboarding act 1 visible", game.onboarding_guide.visible and game.onboarding_guide.act == 1, true)
	game.free()

	# 10. Test skip guide on a fresh scratch dir
	var skip_scratch := scratch.path_join("skip_test")
	DirAccess.make_dir_recursive_absolute(skip_scratch)
	var g2 = mount(skip_scratch)
	check("skip_test onboarding guide initially visible", g2.onboarding_guide.visible, true)
	g2._skip_guide()
	check("skip_test onboarding guide hidden after skip", g2.onboarding_guide.visible, false)
	check("skip_test highlight cleared after skip", g2._current_guide_target() == null, true)
	g2.free()
	g2 = mount(skip_scratch)
	check("skip_test persists after reload", g2.onboarding_guide.visible, false)
	g2.free()

	print("ISSUE22_23 failures=%d" % failures)
	quit(1 if failures > 0 else 0)
