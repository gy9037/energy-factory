extends SceneTree
## Automated verification for Issue #22 Onboarding Redesign:
## 1) Full 4-act loop (Act 1 F01 -> Act 2 G1 + 2.0s heat alert + C1 -> Act 3 N1..U1 -> Act 4 T1-01 + Farewell).
## 2) Act 3 dual placement path: both recommended cell AND non-recommended legal cell advance.
## 3) Strong-focus spotlight hit-test: outside blocked, hole passes through, radio card & skip clickable.
## 4) 1280x720 layout sanity: radio card inside viewport, zero overlap with target hole.
## 5) Mid-wait skip cleanly cancels 2s heat timer with zero residual callbacks.
## 6) Legacy / developed save compatibility (never pulled back to Act 1).
## 7) Settings -> Reset Save cleanly restarts onboarding from Act 1.

const World = preload("res://src/formal/model/world.gd")
const Commands = preload("res://src/formal/model/commands.gd")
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
	get_root().size = Vector2i(1280, 720)
	var game = load("res://formal_main.tscn").instantiate()
	game.autostart = false
	game.session_hook = func(session):
		session.wall_clock = func(): return wall_ms
		session.mono_clock = func(): return mono_us
	root.add_child(game)
	game.boot(PackedStringArray(["--verification-dir=" + scratch]))
	game.set_process(false)
	return game


func _pick_other_legal_cell(game, kind: String, avoid: Vector2i) -> Vector2i:
	var cat = game.session.cat
	var w: Dictionary = game.session.world
	var f: Dictionary = cat.fields[game.fid]
	for y in range(int(f["h"])):
		for x in range(int(f["w"])):
			var c := Vector2i(x, y)
			if c == avoid:
				continue
			if Commands.placement_reasons(cat, w, game.fid, kind, x, y, 0, 0).is_empty():
				return c
	return Vector2i(-1, -1)


func _run() -> void:
	var base := "/tmp/ef-onboarding-test-%d" % Time.get_ticks_msec()
	DirAccess.make_dir_recursive_absolute(base)

	# ------------------------------------------------------------------
	# A. Full 4-act walkthrough + 1280x720 geometry + hit-test + dual path
	# ------------------------------------------------------------------
	var dir_a := base.path_join("full_4_acts")
	DirAccess.make_dir_recursive_absolute(dir_a)
	var game = mount(dir_a)
	await process_frame
	await process_frame
	game._refresh()
	await process_frame

	var og = game.onboarding_guide
	check("A1: old top tutorial_card hidden", game.tutorial_card.visible, false)
	check("A1: onboarding_guide visible & active", og.visible and og.active, true)
	check("A1: starts at Act 1 ACT1_OPEN_REGION", og.act == 1 and og.step_id == "ACT1_OPEN_REGION", true)
	check("A1: radio title mentions 老陈 & 1/4", og.title_label.text.contains("老陈") and og.title_label.text.contains("1/4"), true)
	check("A1: skip button always visible", og.skip_btn.is_visible_in_tree(), true)

	# 1280x720 viewport containment & non-overlap check
	var vp := Rect2(Vector2.ZERO, Vector2(1280, 720))
	var card_r: Rect2 = og.radio_card.get_global_rect()
	check("A1: 1280x720 radio card inside viewport", vp.grow(1.0).encloses(card_r), true)
	check("A1: 1280x720 hole exists", og.has_hole, true)
	check("A1: 1280x720 radio card does not cover hole", card_r.intersection(og.hole_rect).size.x * card_r.intersection(og.hole_rect).size.y < 1.0, true)

	# Strong-focus hit-test interception vs pass-through
	var hole_center: Vector2 = og.hole_rect.get_center()
	var outside_pt := Vector2(640.0, 360.0)
	if og.hole_rect.has_point(outside_pt) or card_r.has_point(outside_pt):
		outside_pt = Vector2(900.0, 200.0)
	check("A1: hit-test passes through spotlight hole", og._has_point(hole_center), false)
	check("A1: hit-test blocks misclick outside hole", og._has_point(outside_pt), true)
	check("A1: hit-test accepts radio card / skip btn", og._has_point(og.skip_btn.get_global_rect().get_center()), true)

	# Act 1: Open region -> Unlock F01 -> Confirm -> Back to map
	game._open_information("region")
	await process_frame
	check("A1: step advances to ACT1_UNLOCK_F01", og.step_id, "ACT1_UNLOCK_F01")
	game.information._card_action("F01")
	await process_frame
	check("A1: step advances to ACT1_CONFIRM_F01", og.step_id, "ACT1_CONFIRM_F01")
	game.information.confirmation.ok_btn.pressed.emit()
	game._refresh()
	await process_frame
	check("A1: F01 enabled", World.field_rec(game.session.world, "F01").get("enabled", false), true)
	check("A1: step advances to ACT1_BACK_TO_MAP", og.step_id, "ACT1_BACK_TO_MAP")
	game.information.back.pressed.emit()
	game._refresh()
	await process_frame

	# Act 2: Open build -> Select G1 -> Place G1 -> 2.0s heat wait -> Heat alert -> C1
	check("A2: advances to ACT2_OPEN_BUILD_G1", og.act == 2 and og.step_id == "ACT2_OPEN_BUILD_G1", true)
	game.set_build_open(true)
	await process_frame
	check("A2: advances to ACT2_SELECT_G1", og.step_id, "ACT2_SELECT_G1")
	game.menu.kind_chosen.emit("G1")
	game._refresh()
	await process_frame
	check("A2: advances to ACT2_PLACE_G1 with map_free_build", og.step_id == "ACT2_PLACE_G1" and og.map_free_build, true)
	check("A2: G1 has valid recommended cell", og.recommended_cell.x >= 0, true)
	var g1_cell: Vector2i = og.recommended_cell
	check("A2: map area passes through during build", og._has_point(game.view.get_global_rect().get_center()), false)

	# Place G1 -> triggers 2.0s heat wait
	check("A2: build G1 ok", game.session.submit("build", ["F01", "G1", g1_cell.x, g1_cell.y, 0])["ok"], true)
	game._refresh()
	await process_frame
	check("A2: enters ACT2_HEAT_WAIT", og.step_id, "ACT2_HEAT_WAIT")
	check("A2: heat_wait_active=true & alert=false at 0s", og.heat_wait_active and not og.heat_alert_triggered, true)
	og.advance_heat_timer(1.0)
	check("A2: still waiting at 1.0s", og.heat_wait_active and not og.heat_alert_triggered and og.step_id == "ACT2_HEAT_WAIT", true)
	og.advance_heat_timer(1.1)
	check("A2: heat alert triggered after 2.0s", not og.heat_wait_active and og.heat_alert_triggered, true)
	check("A2: radio alerts about overheat & guides C1", og.title_label.text.contains("升温警报") and og.step_id in ["ACT2_OPEN_BUILD_C1", "ACT2_SELECT_C1"], true)

	# Select & place C1
	game.menu.kind_chosen.emit("C1")
	game._refresh()
	await process_frame
	check("A2: advances to ACT2_PLACE_C1 with recommended cell", og.step_id == "ACT2_PLACE_C1" and og.recommended_cell.x >= 0, true)
	var c1_cell: Vector2i = og.recommended_cell
	check("A2: build C1 ok", game.session.submit("build", ["F01", "C1", c1_cell.x, c1_cell.y, 0])["ok"], true)
	game._refresh()
	await process_frame

	# Act 3: 5-piece chain (N1 on recommended cell, N2 on NON-recommended legal cell, then N3/N4/U1)
	check("A3: advances to Act 3 N1", og.act == 3 and og.step_id == "ACT3_SELECT_N1", true)
	game.menu.kind_chosen.emit("N1")
	game._refresh()
	await process_frame
	check("A3: ACT3_PLACE_N1 has recommended cell", og.step_id == "ACT3_PLACE_N1" and og.recommended_cell.x >= 0, true)
	var n1_rec: Vector2i = og.recommended_cell
	check("A3: place N1 on recommended cell", game.session.submit("build", ["F01", "N1", n1_rec.x, n1_rec.y, 0])["ok"], true)
	game._refresh()
	await process_frame

	check("A3: advances to N2", og.step_id, "ACT3_SELECT_N2")
	game.menu.kind_chosen.emit("N2")
	game._refresh()
	await process_frame
	var n2_rec: Vector2i = og.recommended_cell
	var n2_alt: Vector2i = _pick_other_legal_cell(game, "N2", n2_rec)
	check("A3: found distinct non-recommended legal cell for N2", n2_alt.x >= 0 and n2_alt != n2_rec, true)
	check("A3: place N2 on non-recommended legal cell", game.session.submit("build", ["F01", "N2", n2_alt.x, n2_alt.y, 0])["ok"], true)
	game._refresh()
	await process_frame
	check("A3: non-recommended legal placement advances to N3", og.step_id, "ACT3_SELECT_N3")

	for k in ["N3", "N4", "U1"]:
		game.menu.kind_chosen.emit(k)
		game._refresh()
		await process_frame
		var rec: Vector2i = og.recommended_cell
		check("A3: place " + k, game.session.submit("build", ["F01", k, rec.x, rec.y, 0])["ok"], true)
		game._refresh()
		await process_frame

	check("A3: waits for first income", og.step_id, "ACT3_WAIT_INCOME")
	for _i in range(2):
		wall_ms += 1000
		mono_us += 1000000
		game.session.frame()
	game._refresh()
	await process_frame
	check("A3->A4: research nav unlocked", game.information_buttons["research"].visible, true)
	check("A3->A4: STEP_3 granted >=120 RP for deadlock-free Act 4", int(Dec.parse(game.session.world["rp_uRP"])["v"] / 1000000) >= 120, true)
	check("A4: advances to ACT4_OPEN_RESEARCH", og.act == 4 and og.step_id == "ACT4_OPEN_RESEARCH", true)

	# Act 4: Open research -> Select T1-01 -> Confirm -> Farewell -> Finish
	game._open_information("research")
	await process_frame
	check("A4: advances to ACT4_SELECT_TECH", og.step_id, "ACT4_SELECT_TECH")
	game.information.show_tech("T1-01")
	og.sync(game, game._task_eval)
	await process_frame
	check("A4: advances to ACT4_START_TECH", og.step_id, "ACT4_START_TECH")
	game.information.research_go.pressed.emit()
	await process_frame
	check("A4: advances to ACT4_CONFIRM_TECH", og.step_id, "ACT4_CONFIRM_TECH")
	game.information.confirmation.ok_btn.pressed.emit()
	game._refresh()
	await process_frame
	check("A4: T1-01 researched", "T1-01" in game.session.world["researched"], true)
	check("A4: enters ACT4_FAREWELL with finish button", og.step_id == "ACT4_FAREWELL" and og.finish_btn.visible, true)
	og.finish_btn.pressed.emit()
	await process_frame
	check("A4: overlay dismissed after finish", og.visible == false and og.active == false, true)
	check("A4: onboarding_done persisted", game.navigation_state.get("onboarding_done", false), true)

	# Reload after completion -> stays hidden
	game.free()
	game = mount(dir_a)
	await process_frame
	check("A4 reload: onboarding stays hidden", game.onboarding_guide.visible, false)

	# ------------------------------------------------------------------
	# D. Settings -> Reset Save cleanly restarts onboarding from Act 1
	# ------------------------------------------------------------------
	game.settings_btn.pressed.emit()
	await process_frame
	check("D: settings panel opens cleanly", game.settings_panel.visible, true)
	game.settings_panel.reset_save_btn.pressed.emit()
	game.confirm.ok_btn.pressed.emit()
	await process_frame
	check("D: reset restarts onboarding at Act 1", game.onboarding_guide.visible and game.onboarding_guide.act == 1 and game.onboarding_guide.step_id == "ACT1_OPEN_REGION", true)
	game.free()

	# ------------------------------------------------------------------
	# B. Mid-Act-2 2s heat timer skip safety (no residual callback/overlay)
	# ------------------------------------------------------------------
	var dir_b := base.path_join("skip_mid_wait")
	DirAccess.make_dir_recursive_absolute(dir_b)
	var gb = mount(dir_b)
	await process_frame
	gb.session.submit("enable_field", ["F01"])
	gb.session.submit("build", ["F01", "G1", 2, 2, 0])
	gb._refresh()
	await process_frame
	check("B: entered heat wait before skip", gb.onboarding_guide.heat_wait_active, true)
	gb.onboarding_guide.skip_btn.pressed.emit()
	await process_frame
	check("B: skip hides overlay & cancels heat timer", not gb.onboarding_guide.visible and not gb.onboarding_guide.heat_wait_active, true)
	gb.onboarding_guide.advance_heat_timer(5.0)
	check("B: advancing timer after skip does NOT trigger alert or overlay", not gb.onboarding_guide.visible and not gb.onboarding_guide.heat_alert_triggered, true)
	gb.free()
	gb = mount(dir_b)
	await process_frame
	check("B: skip persists across reload", gb.onboarding_guide.visible, false)
	gb.free()

	# ------------------------------------------------------------------
	# C. Legacy / developed save compatibility (never pulled back to Act 1)
	# ------------------------------------------------------------------
	var dir_c := base.path_join("legacy_developed")
	DirAccess.make_dir_recursive_absolute(dir_c)
	var gc = mount(dir_c)
	await process_frame
	gc.session.submit("enable_field", ["F01"])
	gc.session.submit("build", ["F01", "G1", 2, 2, 0])
	gc.session.submit("build", ["F01", "C1", 3, 2, 0])
	gc.session.submit("build", ["F01", "N1", 4, 2, 0])
	gc.free()
	# Remove navigation-progress.txt to simulate an old pre-redesign developed save
	if FileAccess.file_exists(dir_c.path_join("navigation-progress.txt")):
		DirAccess.remove_absolute(dir_c.path_join("navigation-progress.txt"))
	gc = mount(dir_c)
	await process_frame
	check("C: developed save without nav file does NOT trigger Act 1", gc.onboarding_guide.visible == false and gc.onboarding_guide.active == false, true)
	gc.free()

	print("ONBOARDING_REDESIGN failures=%d" % failures)
	quit(1 if failures > 0 else 0)
