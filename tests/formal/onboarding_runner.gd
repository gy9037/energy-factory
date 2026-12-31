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
const Codec = preload("res://src/formal/save/codec.gd")
const SingleSale = preload("res://src/formal/model/single_sale.gd")
const NavigationProgress = preload("res://src/formal/ui/navigation_progress.gd")
const Catalog = preload("res://src/formal/content/catalog.gd")
const WorldStore = preload("res://src/formal/save/world_store.gd")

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


func _strip_to_baseline(dir_path: String, cat) -> void:
	var da := DirAccess.open(dir_path)
	for fn in da.get_files():
		if fn.begins_with("world-") and fn.ends_with(".json"):
			var full := dir_path.path_join(fn)
			var dec := Codec.decode(cat, FileAccess.get_file_as_bytes(full))
			if dec["kind"] == "valid":
				var w: Dictionary = dec["world"]
				w.erase("onboarding")
				w.erase("claimed_rewards")
				var f := FileAccess.open(full, FileAccess.WRITE)
				f.store_buffer(Codec.envelope_bytes(w))
				f.close()


func _copy_save_dir(src: String, dst: String, copy_nav: bool) -> void:
	DirAccess.make_dir_recursive_absolute(dst)
	var da := DirAccess.open(src)
	for fn in da.get_files():
		if (fn.begins_with("world-") and fn.ends_with(".json")) or (copy_nav and fn == "navigation-progress.txt"):
			var bytes := FileAccess.get_file_as_bytes(src.path_join(fn))
			var f := FileAccess.open(dst.path_join(fn), FileAccess.WRITE)
			f.store_buffer(bytes)
			f.close()


func _run() -> void:
	var base := "/tmp/ef-onboarding-test-%d-%d-%d" % [int(Time.get_unix_time_from_system()), OS.get_process_id(), Time.get_ticks_usec()]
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
	check("A4: enters ACT4_BACK_TO_MAP before task handoff", og.step_id, "ACT4_BACK_TO_MAP")
	game.information.back.pressed.emit()
	await process_frame
	check("A4: enters ACT4_OPEN_TASKS on map", og.step_id, "ACT4_OPEN_TASKS")
	game.rail_tutorial_btn.pressed.emit()
	await process_frame
	check("A4: enters ACT4_PICK_GOAL on goals tab", og.step_id == "ACT4_PICK_GOAL" and game.tutorial_panel.task_tab == "goals", true)
	# Closing panel without picking must NOT advance
	game.tutorial_panel.close()
	await process_frame
	check("A4: closing task panel without picking reverts to ACT4_OPEN_TASKS", og.step_id, "ACT4_OPEN_TASKS")
	game.rail_tutorial_btn.pressed.emit()
	await process_frame
	# Completed goal (GOAL_DEVICES_5, 7 devices already built) must not offer track button
	check("A4: completed goal GOAL_DEVICES_5 not urged", not game.tutorial_panel.task_rows["GOAL_DEVICES_5"]["track"].visible, true)
	# Pick uncompleted goal GOAL_TECH_2
	game.tutorial_panel.task_rows["GOAL_TECH_2"]["track"].pressed.emit()
	await process_frame
	check("A4: enters ACT4_HANDOFF_ACTION after tracking GOAL_TECH_2", og.step_id == "ACT4_HANDOFF_ACTION" and not game.tutorial_panel.visible, true)
	# Passive waiting must NOT advance ACT4_HANDOFF_ACTION
	for _wi in range(3):
		wall_ms += 1000
		mono_us += 1000000
		game.session.frame()
	game._refresh()
	await process_frame
	check("A4: passive waiting does NOT complete handoff", og.step_id, "ACT4_HANDOFF_ACTION")
	# Take real first step on map (build R1 research lab for GOAL_TECH_2)
	var h_cell: Vector2i = _pick_other_legal_cell(game, "R1", Vector2i(-1, -1))
	check("A4: real first step build ok", game.session.submit("build", ["F01", "R1", h_cell.x, h_cell.y, 0])["ok"], true)
	game._refresh()
	await process_frame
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

	# Snapshot completed 4-act save BEFORE Section D resets dir_a
	var dir_a_done_wall_ms: int = int(game.session.world.get("wall_consumed_ms", wall_ms))
	var dir_a_done_snap := base.path_join("dir_a_done_snap")
	DirAccess.make_dir_recursive_absolute(dir_a_done_snap)
	var da_snap := DirAccess.open(dir_a)
	for fn in da_snap.get_files():
		if (fn.begins_with("world-") and fn.ends_with(".json")) or fn == "navigation-progress.txt":
			var b := FileAccess.get_file_as_bytes(dir_a.path_join(fn))
			var fs := FileAccess.open(dir_a_done_snap.path_join(fn), FileAccess.WRITE)
			fs.store_buffer(b); fs.close()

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
	var cat_ref = gc.session.cat
	gc.free()
	# Strip onboarding/claimed_rewards & remove navigation-progress.txt to simulate an old pre-redesign save
	_strip_to_baseline(dir_c, cat_ref)
	if FileAccess.file_exists(dir_c.path_join("navigation-progress.txt")):
		DirAccess.remove_absolute(dir_c.path_join("navigation-progress.txt"))
	gc = mount(dir_c)
	await process_frame
	check("C: developed save without nav file does NOT trigger Act 1", gc.onboarding_guide.visible == false and gc.onboarding_guide.active == false, true)
	gc.free()

	# ------------------------------------------------------------------
	# E. PR #59 Fix #1: Mid-Act-3 (G1+C1+N1) & Pre-Act-4 Reload Resume (no re-reward)
	# ------------------------------------------------------------------
	var dir_e := base.path_join("resume_act3_act4")
	DirAccess.make_dir_recursive_absolute(dir_e)
	var ge = mount(dir_e)
	await process_frame
	ge.session.submit("enable_field", ["F01"])
	ge._refresh()
	ge.session.submit("build", ["F01", "G1", 2, 2, 0])
	ge.session.submit("build", ["F01", "C1", 3, 2, 0])
	ge.session.submit("build", ["F01", "N1", 5, 2, 0])
	ge._refresh()
	ge.set_build_open(true)
	await process_frame
	check("E1: before reload at ACT3_SELECT_N2", ge.onboarding_guide.visible and ge.onboarding_guide.step_id == "ACT3_SELECT_N2", true)
	check("E1: onboarding_started persisted", ge.navigation_state.get("onboarding_started", false), true)
	var coins_e1: int = World.coins_uC(ge.session.world)
	ge.free()

	# Reload mid-Act-3 with 3 devices intact
	ge = mount(dir_e)
	await process_frame
	check("E1 reload: 3 devices intact", ge.session.world["devices"].size(), 3)
	check("E1 reload: onboarding still active at Act 3", ge.onboarding_guide.visible and ge.onboarding_guide.act == 3, true)
	ge.set_build_open(true)
	await process_frame
	check("E1 reload: resumes cleanly at ACT3_SELECT_N2", ge.onboarding_guide.step_id, "ACT3_SELECT_N2")
	check("E1 reload: no duplicate reward", World.coins_uC(ge.session.world), coins_e1)

	# Complete chain & sell power -> enter Act 4, then exit & reload before researching T1-01
	for b in [["F01", "N2", 7, 2, 0], ["F01", "N3", 7, 4, 0], ["F01", "N4", 5, 5, 0], ["F01", "U1", 7, 6, 0]]:
		check("E2 build " + b[1], ge.session.submit("build", b)["ok"], true)
	for _i in range(2):
		wall_ms += 1000
		mono_us += 1000000
		ge.session.frame()
	ge._refresh()
	await process_frame
	check("E2: before reload at ACT4_OPEN_RESEARCH", ge.onboarding_guide.visible and ge.onboarding_guide.step_id == "ACT4_OPEN_RESEARCH", true)
	var coins_e2: int = World.coins_uC(ge.session.world)
	var rp_e2: int = Dec.parse(ge.session.world["rp_uRP"])["v"]
	ge.free()

	ge = mount(dir_e)
	await process_frame
	check("E2 reload: resumes cleanly at ACT4_OPEN_RESEARCH", ge.onboarding_guide.visible and ge.onboarding_guide.act == 4 and ge.onboarding_guide.step_id == "ACT4_OPEN_RESEARCH", true)
	check("E2 reload: coins unchanged (no duplicate reward)", World.coins_uC(ge.session.world), coins_e2)
	check("E2 reload: RP unchanged (no duplicate reward)", Dec.parse(ge.session.world["rp_uRP"])["v"], rp_e2)
	ge.free()

	# ------------------------------------------------------------------
	# F. PR #59 Fix #2: Skip -> Task Panel Resume ("从这里开始") -> Close & Reload
	# ------------------------------------------------------------------
	var dir_f := base.path_join("skip_then_resume")
	DirAccess.make_dir_recursive_absolute(dir_f)
	var gf = mount(dir_f)
	await process_frame
	gf.onboarding_guide.skip_btn.pressed.emit()
	await process_frame
	check("F: skipped hides onboarding", not gf.onboarding_guide.visible and gf.navigation_state.get("guide_skipped", false), true)
	# Open task panel and verify Fix #3 (4/4 step count consistency) at the same time
	gf.rail_tutorial_btn.pressed.emit()
	await process_frame
	check("F/Fix3: task panel tab main shows /4", gf.tutorial_panel.tab_main_btn.text.contains("/4)"), true)
	for idx in range(1, 5):
		var row_title: String = gf.tutorial_panel.task_rows["STEP_%d" % idx]["title"].text
		check("F/Fix3: STEP_%d shows 第 %d/4 步 (no /5)" % [idx, idx], row_title.begins_with("第 %d/4 步" % idx) and not row_title.contains("/5"), true)
	# Trigger resume_step for TUT-01 via _tutorial_action
	gf._tutorial_action("resume_step", "TUT-01")
	await process_frame
	check("F: guide_skipped cleared after resume", gf.navigation_state.get("guide_skipped", true), false)
	check("F: onboarding_started set after resume", gf.navigation_state.get("onboarding_started", false), true)
	# Close task panel -> spotlight & radio card immediately visible
	gf.tutorial_panel.close()
	await process_frame
	check("F: closing task panel immediately shows spotlight & radio", gf.onboarding_guide.visible and gf.onboarding_guide.has_hole and gf.onboarding_guide.step_id == "ACT1_OPEN_REGION", true)
	gf.free()

	# Reload same save -> resumed onboarding persists
	gf = mount(dir_f)
	await process_frame
	check("F reload: resumed onboarding still active", gf.onboarding_guide.visible and gf.onboarding_guide.step_id == "ACT1_OPEN_REGION", true)
	gf.free()

	# ------------------------------------------------------------------
	# G. PR #59 Fix #4: Missing navigation-progress.txt must NOT re-grant rewards
	# ------------------------------------------------------------------
	var dir_g_full := base.path_join("completed_full")
	var dir_g_nonav := base.path_join("completed_no_nav")
	DirAccess.make_dir_recursive_absolute(dir_g_full)
	DirAccess.make_dir_recursive_absolute(dir_g_nonav)
	# Copy completed 4-act save from dir_a into both directories
	var da_a := DirAccess.open(dir_a_done_snap)
	for fn in da_a.get_files():
		if fn.begins_with("world-") and fn.ends_with(".json"):
			var bytes := FileAccess.get_file_as_bytes(dir_a_done_snap.path_join(fn))
			var f1 := FileAccess.open(dir_g_full.path_join(fn), FileAccess.WRITE)
			f1.store_buffer(bytes); f1.close()
			var f2 := FileAccess.open(dir_g_nonav.path_join(fn), FileAccess.WRITE)
			f2.store_buffer(bytes); f2.close()
		elif fn == "navigation-progress.txt":
			var bytes := FileAccess.get_file_as_bytes(dir_a_done_snap.path_join(fn))
			var f1 := FileAccess.open(dir_g_full.path_join(fn), FileAccess.WRITE)
			f1.store_buffer(bytes); f1.close()

	wall_ms = dir_a_done_wall_ms
	var g_clock_w := wall_ms
	var g_clock_m := mono_us
	var g_full = mount(dir_g_full)
	await process_frame
	while g_full.session.state != "ready":
		g_full.session.frame()
	g_full._refresh()
	wall_ms = g_clock_w
	mono_us = g_clock_m
	var g_nonav = mount(dir_g_nonav)
	await process_frame
	while g_nonav.session.state != "ready":
		g_nonav.session.frame()
	g_nonav._refresh()
	check("G: coins strictly equal with vs without navigation-progress.txt", World.coins_uC(g_nonav.session.world), World.coins_uC(g_full.session.world))
	check("G: RP strictly equal with vs without navigation-progress.txt", Dec.parse(g_nonav.session.world["rp_uRP"])["v"], Dec.parse(g_full.session.world["rp_uRP"])["v"])
	check("G: incomplete_count strictly equal", g_nonav._task_eval.get("incomplete_count", -1), g_full._task_eval.get("incomplete_count", -2))
	check("G: no cascading GOAL_COINS_3000 trigger", g_nonav.navigation_state["claimed"].has("GOAL_COINS_3000"), g_full.navigation_state["claimed"].has("GOAL_COINS_3000"))
	check("G: onboarding stays hidden on completed save without nav file", g_nonav.onboarding_guide.visible, false)
	g_full.free()
	g_nonav.free()

	# ------------------------------------------------------------------
	# H1. Fault Matrix #1: Baseline main old save (F01 enabled + 1 G1, no onboarding field)
	#     Reload 2x with nav file + 2x without nav file -> NEVER enters Act 2 or writes started=true
	# ------------------------------------------------------------------
	var dir_h1 := base.path_join("h1_baseline_1g1")
	DirAccess.make_dir_recursive_absolute(dir_h1)
	var gh1 = mount(dir_h1)
	await process_frame
	gh1.session.submit("enable_field", ["F01"])
	gh1.session.submit("build", ["F01", "G1", 2, 2, 0])
	var h1_cat = gh1.session.cat
	gh1.free()
	_strip_to_baseline(dir_h1, h1_cat)
	# Put baseline nav file ("region\nbuild")
	var fn_h1 := FileAccess.open(dir_h1.path_join("navigation-progress.txt"), FileAccess.WRITE)
	fn_h1.store_string("region\nbuild")
	fn_h1.close()
	for r_idx in range(1, 3):
		gh1 = mount(dir_h1)
		await process_frame
		gh1._refresh()
		check("H1 with-nav reload %d: never enters onboarding" % r_idx, gh1.onboarding_guide.visible == false and gh1.onboarding_guide.active == false, true)
		check("H1 with-nav reload %d: started remains false" % r_idx, gh1.navigation_state.get("onboarding_started", false) == false and not gh1.session.world.get("onboarding", {}).get("started", false), true)
		gh1.free()
	if FileAccess.file_exists(dir_h1.path_join("navigation-progress.txt")):
		DirAccess.remove_absolute(dir_h1.path_join("navigation-progress.txt"))
	for r_idx in range(1, 3):
		gh1 = mount(dir_h1)
		await process_frame
		gh1._refresh()
		check("H1 no-nav reload %d: never enters onboarding" % r_idx, gh1.onboarding_guide.visible == false and gh1.onboarding_guide.active == false, true)
		check("H1 no-nav reload %d: started remains false" % r_idx, gh1.navigation_state.get("onboarding_started", false) == false and not gh1.session.world.get("onboarding", {}).get("started", false), true)
		gh1.free()

	# ------------------------------------------------------------------
	# H2. Fault Matrix #2: Completed save -> Sell C1 -> 3 nav states (full / missing / stale)
	#     2 reloads each on same clock + rebuy C1 -> 0 diff in coins & RP
	# ------------------------------------------------------------------
	var dir_h2_base := base.path_join("h2_sold_c1")
	wall_ms = dir_a_done_wall_ms
	_copy_save_dir(dir_a_done_snap, dir_h2_base, true)
	var gh2 = mount(dir_h2_base)
	await process_frame
	var c1_id := 0
	var c1_pos := Vector2i(3, 2)
	for d in gh2.session.world["devices"]:
		if d["kind"] == "C1":
			c1_id = int(d["id"])
			c1_pos = Vector2i(int(d["x"]), int(d["y"]))
			break
	check("H2: found C1 to sell", c1_id > 0, true)
	var sale_items: Array = SingleSale.items(gh2.session.world, "F01", c1_id)
	var q: Dictionary = gh2.session.layout_quote("F01", sale_items)
	var ni: Dictionary = gh2.session.layout_issue_nonce("F01", sale_items, q["quote_key"])
	var ap: Dictionary = gh2.session.layout_apply("F01", ni["nonce"], q["quote_key"])
	check("H2: sold C1 via SingleSale + layout_apply", ap["ok"], true)
	check("H2: C1 removed from world", gh2.session.world["devices"].all(func(d): return d["kind"] != "C1"), true)
	gh2.free()

	var dir_h2_full := base.path_join("h2_full")
	var dir_h2_nonav := base.path_join("h2_nonav")
	var dir_h2_stale := base.path_join("h2_stale")
	_copy_save_dir(dir_h2_base, dir_h2_full, true)
	_copy_save_dir(dir_h2_base, dir_h2_nonav, false)
	_copy_save_dir(dir_h2_base, dir_h2_stale, false)
	var fn_stale := FileAccess.open(dir_h2_stale.path_join("navigation-progress.txt"), FileAccess.WRITE)
	fn_stale.store_string("region\nbuild")
	fn_stale.close()

	var h2_clock_w := wall_ms
	var h2_clock_m := mono_us
	var h2_results := {}
	for variant in [["full", dir_h2_full], ["nonav", dir_h2_nonav], ["stale", dir_h2_stale]]:
		wall_ms = h2_clock_w
		mono_us = h2_clock_m
		var vname: String = variant[0]
		var vdir: String = variant[1]
		# Reload #1 + rebuy C1
		var gv = mount(vdir)
		await process_frame
		gv._refresh()
		var coins_before_rebuy: int = World.coins_uC(gv.session.world)
		check("H2 %s: rebuy C1 succeeds" % vname, gv.session.submit("build", ["F01", "C1", c1_pos.x, c1_pos.y, 0])["ok"], true)
		gv._refresh()
		await process_frame
		check("H2 %s: rebuy C1 did NOT re-grant STEP_2 +150C" % vname, World.coins_uC(gv.session.world) < coins_before_rebuy, true)
		gv.free()
		# Reload #2
		gv = mount(vdir)
		await process_frame
		gv._refresh()
		h2_results[vname] = [World.coins_uC(gv.session.world), Dec.parse(gv.session.world["rp_uRP"])["v"]]
		gv.free()
	check("H2: full vs nonav coins & RP strictly equal (0 diff)", h2_results["nonav"], h2_results["full"])
	check("H2: full vs stale coins & RP strictly equal (0 diff)", h2_results["stale"], h2_results["full"])

	# ------------------------------------------------------------------
	# H3. Fault Matrix #3: WorldStore write failure on STEP_3 reward -> halted -> clear fault ->
	#     reload -> resume sale -> +200C +120RP granted cleanly & T1-01 researches (no RP_SHORT)
	# ------------------------------------------------------------------
	var dir_h3_seed := base.path_join("h3_seed")
	DirAccess.make_dir_recursive_absolute(dir_h3_seed)
	var gh3 = mount(dir_h3_seed)
	await process_frame
	gh3.session.submit("enable_field", ["F01"])
	gh3._refresh()
	for b in [["F01", "G1", 2, 2, 0], ["F01", "C1", 3, 2, 0], ["F01", "N1", 5, 2, 0], ["F01", "N2", 7, 2, 0], ["F01", "N3", 7, 4, 0], ["F01", "N4", 5, 5, 0], ["F01", "U1", 7, 6, 0]]:
		check("H3 seed build " + b[1], gh3.session.submit("build", b)["ok"], true)
	gh3._refresh()
	await process_frame
	gh3.free()

	var dir_h3_ok := base.path_join("h3_healthy")
	var dir_h3_fault := base.path_join("h3_fault")
	_copy_save_dir(dir_h3_seed, dir_h3_ok, true)
	_copy_save_dir(dir_h3_seed, dir_h3_fault, true)
	var h3_w0 := wall_ms
	var h3_m0 := mono_us

	# Healthy control
	wall_ms = h3_w0
	mono_us = h3_m0
	var g3_ok = mount(dir_h3_ok)
	await process_frame
	for _i in range(2):
		wall_ms += 1000
		mono_us += 1000000
		g3_ok.session.frame()
	g3_ok._refresh()
	await process_frame
	var h3_ok_coins: int = World.coins_uC(g3_ok.session.world)
	var h3_ok_rp: int = Dec.parse(g3_ok.session.world["rp_uRP"])["v"]
	check("H3 healthy: STEP_3 claimed & >=120 RP", "STEP_3" in g3_ok.session.world.get("claimed_rewards", []) and h3_ok_rp >= 120 * 1000000, true)
	g3_ok.free()

	# Fault-injected path: fail WorldStore write right when STEP_3 reward commits
	wall_ms = h3_w0
	mono_us = h3_m0
	var g3_f = mount(dir_h3_fault)
	await process_frame
	g3_f.session.store.fault["write"] = true
	for _i in range(2):
		wall_ms += 1000
		mono_us += 1000000
		g3_f.session.frame()
	g3_f._refresh()
	await process_frame
	check("H3 fault: WorldStore write failure enters halted", g3_f.session.state, "halted")
	check("H3 fault: STEP_3 NOT marked claimed in world", not ("STEP_3" in g3_f.session.world.get("claimed_rewards", [])), true)
	check("H3 fault: STEP_3 NOT pre-marked in navigation_state", not g3_f.navigation_state.get("claimed", {}).has("STEP_3"), true)
	var nav_txt_fault := FileAccess.get_file_as_string(dir_h3_fault.path_join("navigation-progress.txt")) if FileAccess.file_exists(dir_h3_fault.path_join("navigation-progress.txt")) else ""
	check("H3 fault: navigation-progress.txt has NO claimed:STEP_3", not nav_txt_fault.contains("claimed:STEP_3"), true)
	g3_f.free()

	# Clear fault (reopen cleanly on same starting clock) -> resume sale -> reward granted & T1-01 researches
	wall_ms = h3_w0
	mono_us = h3_m0
	g3_f = mount(dir_h3_fault)
	await process_frame
	for _i in range(2):
		wall_ms += 1000
		mono_us += 1000000
		g3_f.session.frame()
	g3_f._refresh()
	await process_frame
	check("H3 recovery: STEP_3 granted cleanly after fault clears", "STEP_3" in g3_f.session.world.get("claimed_rewards", []), true)
	check("H3 recovery: coins match healthy control", World.coins_uC(g3_f.session.world), h3_ok_coins)
	check("H3 recovery: RP matches healthy control", Dec.parse(g3_f.session.world["rp_uRP"])["v"], h3_ok_rp)
	var t1_res: Dictionary = g3_f.session.submit("research", ["T1-01"])
	check("H3 recovery: T1-01 researches cleanly (no RP_SHORT)", t1_res["ok"], true)
	g3_f.free()

	# ------------------------------------------------------------------
	# H4. Fault Matrix #4: navigation-progress.txt write refusal (navigation-progress.txt.pending/ dir)
	#     Build C1 & N1 -> Skip -> 2 reloads -> NO repeated +150C & Act 3 does NOT reopen
	# ------------------------------------------------------------------
	var dir_h4 := base.path_join("h4_nav_refusal")
	DirAccess.make_dir_recursive_absolute(dir_h4)
	var gh4 = mount(dir_h4)
	await process_frame
	gh4.session.submit("enable_field", ["F01"])
	gh4._refresh()
	gh4.session.submit("build", ["F01", "G1", 2, 2, 0])
	gh4._refresh()
	# Create blocking directory navigation-progress.txt.pending/
	DirAccess.make_dir_recursive_absolute(dir_h4.path_join("navigation-progress.txt.pending"))
	var nav_err_res: Dictionary = NavigationProgress.remember(gh4.session.store, gh4.navigation_state)
	check("H4: NavigationProgress.remember reports explicit error (not swallowed)", nav_err_res["ok"] == false and not String(nav_err_res["error"]).is_empty(), true)
	# Build C1 (grants STEP_2 +150C atomically into world-*.json) & N1
	check("H4: build C1 succeeds", gh4.session.submit("build", ["F01", "C1", 3, 2, 0])["ok"], true)
	gh4._refresh()
	await process_frame
	check("H4: build N1 succeeds", gh4.session.submit("build", ["F01", "N1", 5, 2, 0])["ok"], true)
	gh4._refresh()
	await process_frame
	check("H4: STEP_2 recorded atomically in world.claimed_rewards", "STEP_2" in gh4.session.world.get("claimed_rewards", []), true)
	# Click Skip
	gh4.onboarding_guide.skip_btn.pressed.emit()
	await process_frame
	check("H4: skip persisted atomically in world.onboarding.skipped", gh4.session.world.get("onboarding", {}).get("skipped", false), true)
	check("H4: onboarding hidden after skip", gh4.onboarding_guide.visible, false)
	var h4_coins: int = World.coins_uC(gh4.session.world)
	var h4_rp: int = Dec.parse(gh4.session.world["rp_uRP"])["v"]
	gh4.free()

	# Reload #1 and Reload #2 with navigation-progress.txt.pending/ STILL blocking nav writes
	for r_idx in range(1, 3):
		gh4 = mount(dir_h4)
		await process_frame
		gh4._refresh()
		check("H4 reload %d: Act 3 does NOT reopen" % r_idx, gh4.onboarding_guide.visible == false and gh4.onboarding_guide.active == false, true)
		check("H4 reload %d: coins unchanged (no repeated +150C)" % r_idx, World.coins_uC(gh4.session.world), h4_coins)
		check("H4 reload %d: RP unchanged" % r_idx, Dec.parse(gh4.session.world["rp_uRP"])["v"], h4_rp)
		gh4.free()

	# ------------------------------------------------------------------
	# H5. PR #60 Fix3 Blocker #1: 4 baseline old saves (F01 only / F01+G1 / 3 devices / researched)
	#     carrying STALE navigation-progress.txt ("region\nbuild"), reloaded 2x each -> 0 overflow!
	# ------------------------------------------------------------------
	var h5_cases := [
		{"name": "f01_only", "builds": [], "research": false},
		{"name": "f01_g1", "builds": [["F01", "G1", 2, 2, 0]], "research": false},
		{"name": "3_devices", "builds": [["F01", "G1", 2, 2, 0], ["F01", "C1", 3, 2, 0], ["F01", "N1", 5, 2, 0]], "research": false},
		{"name": "completed", "builds": [], "research": true},
	]
	for hc in h5_cases:
		var cname: String = hc["name"]
		var cdir := base.path_join("h5_" + cname)
		var exp_coins := 0
		var exp_rp := 0
		var h5_cat = null
		if hc["research"]:
			wall_ms = dir_a_done_wall_ms
			_copy_save_dir(dir_a_done_snap, cdir, false)
			var tmp_g = mount(cdir)
			await process_frame
			exp_coins = World.coins_uC(tmp_g.session.world)
			exp_rp = Dec.parse(tmp_g.session.world["rp_uRP"])["v"]
			h5_cat = tmp_g.session.cat
			tmp_g.free()
		else:
			DirAccess.make_dir_recursive_absolute(cdir)
			var tmp_g = mount(cdir)
			await process_frame
			tmp_g.session.submit("enable_field", ["F01"])
			for b in hc["builds"]:
				tmp_g.session.submit("build", b)
			exp_coins = World.coins_uC(tmp_g.session.world)
			exp_rp = Dec.parse(tmp_g.session.world["rp_uRP"])["v"]
			h5_cat = tmp_g.session.cat
			tmp_g.free()
		_strip_to_baseline(cdir, h5_cat)
		# Write STALE navigation-progress.txt ("region\nbuild")
		var fn_h5 := FileAccess.open(cdir.path_join("navigation-progress.txt"), FileAccess.WRITE)
		fn_h5.store_string("region\nbuild")
		fn_h5.close()
		for r_idx in range(1, 3):
			var gh5 = mount(cdir)
			await process_frame
			gh5._refresh()
			check("H5 %s reload %d: coins 0 overflow" % [cname, r_idx], World.coins_uC(gh5.session.world), exp_coins)
			check("H5 %s reload %d: RP 0 overflow" % [cname, r_idx], Dec.parse(gh5.session.world["rp_uRP"])["v"], exp_rp)
			check("H5 %s reload %d: world.claimed_rewards migrated" % [cname, r_idx], gh5.session.world.has("claimed_rewards"), true)
			check("H5 %s reload %d: onboarding hidden & legacy=true" % [cname, r_idx],
				gh5.onboarding_guide.visible == false and gh5.session.world.get("onboarding", {}).get("legacy", false) == true, true)
			gh5.free()

	# ------------------------------------------------------------------
	# H6. PR #60 Fix3 Blocker #2: Baseline completed save (no onboarding/claimed_rewards,
	#     missing nav file) loaded -> then claims new GOAL_COINS_3000 (+300 C) ->
	#     balance increases by STRICTLY +300 C (0 overflow, STEP_1..4 never re-granted)
	# ------------------------------------------------------------------
	var dir_h6 := base.path_join("h6_baseline_new_goal")
	_copy_save_dir(dir_a_done_snap, dir_h6, false)
	# Set coins to 2999 C (just below 3000 C) and strip onboarding/claimed_rewards
	var da_h6 := DirAccess.open(dir_h6)
	var max_seq_h6 := -1
	var latest_h6 := ""
	for fn in da_h6.get_files():
		if fn.begins_with("world-") and fn.ends_with(".json"):
			var full := dir_h6.path_join(fn)
			var dec := Codec.decode(h1_cat, FileAccess.get_file_as_bytes(full))
			if dec["kind"] == "valid":
				var w: Dictionary = dec["world"]
				w.erase("onboarding")
				w.erase("claimed_rewards")
				w["coins_uC"] = Dec.fmt(2999 * Dec.UC_PER_C)
				var f := FileAccess.open(full, FileAccess.WRITE)
				f.store_buffer(Codec.envelope_bytes(w))
				f.close()
				if int(w["seq"]) > max_seq_h6:
					max_seq_h6 = int(w["seq"])
					latest_h6 = fn
					wall_ms = int(w["wall_consumed_ms"])
	var gh6 = mount(dir_h6)
	await process_frame
	gh6._refresh()
	check("H6 load: coins unchanged at 2999 C (0 overflow)", World.coins_uC(gh6.session.world), 2999 * Dec.UC_PER_C)
	var cr_h6: Array = gh6.session.world.get("claimed_rewards", [])
	check("H6 load: STEP_1..4 & GOAL_DEVICES_5 migrated into world.claimed_rewards",
		"STEP_1" in cr_h6 and "STEP_2" in cr_h6 and "STEP_3" in cr_h6 and "STEP_4" in cr_h6 and "GOAL_DEVICES_5" in cr_h6 and not ("GOAL_COINS_3000" in cr_h6), true)
	var rp_h6_before: int = Dec.parse(gh6.session.world["rp_uRP"])["v"]
	# Advance clock by 2 ticks so power sale crosses 3,000 C and triggers GOAL_COINS_3000 (+300 C)
	var coins_before_ticks: int = World.coins_uC(gh6.session.world)
	for _i in range(2):
		wall_ms += 1000
		mono_us += 1000000
		gh6.session.frame()
	gh6._refresh()
	await process_frame
	var coins_after_goal: int = World.coins_uC(gh6.session.world)
	var rp_h6_after: int = Dec.parse(gh6.session.world["rp_uRP"])["v"]
	check("H6 goal: GOAL_COINS_3000 now in world.claimed_rewards", "GOAL_COINS_3000" in gh6.session.world.get("claimed_rewards", []), true)
	# Delta must be strictly 2s power sale (< 20 C) + 300 C goal reward (never +970 C STEP_1..4 overflow!)
	var delta_c: int = (coins_after_goal - coins_before_ticks) / Dec.UC_PER_C
	check("H6 goal: coin delta is strictly +300 C + 2s sale (no STEP_1..4 re-grant)", delta_c >= 300 and delta_c < 330, true)
	check("H6 goal: RP did NOT jump by +120/+135 RP", (rp_h6_after - rp_h6_before) < 10 * 1000000, true)
	gh6.free()

	# ------------------------------------------------------------------
	# H7. PR #61 Fix4: Real baseline (no onboarding/claimed_rewards) G1+C1->STEP_2->Sell C1
	#     AND Fix1 completed->Sell C1 across 4 nav states (full/nonav/stale/corrupt) ->
	#     upgrade -> rebuy C1 -> 2 reloads -> 0 diff across all 4 variants!
	# ------------------------------------------------------------------
	# H7a: main baseline G1+C1 -> STEP_2 claimed (1860 C) -> Sell C1 (1865 C)
	var dir_h7a_seed := base.path_join("h7a_main_sold_c1")
	DirAccess.make_dir_recursive_absolute(dir_h7a_seed)
	var g7a = mount(dir_h7a_seed)
	await process_frame
	g7a.session.submit("enable_field", ["F01"])
	g7a._refresh()
	g7a.session.submit("build", ["F01", "G1", 2, 2, 0])
	g7a._refresh()
	g7a.session.submit("build", ["F01", "C1", 3, 2, 0])
	g7a._refresh()
	await process_frame
	check("H7a seed: G1+C1+STEP_2 coins == 1860 C", World.coins_uC(g7a.session.world), 1860 * Dec.UC_PER_C)
	var h7a_c1_id := 0
	for d in g7a.session.world["devices"]:
		if d["kind"] == "C1":
			h7a_c1_id = int(d["id"])
			break
	var h7a_items: Array = SingleSale.items(g7a.session.world, "F01", h7a_c1_id)
	var h7a_q: Dictionary = g7a.session.layout_quote("F01", h7a_items)
	var h7a_ni: Dictionary = g7a.session.layout_issue_nonce("F01", h7a_items, h7a_q["quote_key"])
	var h7a_ap: Dictionary = g7a.session.layout_apply("F01", h7a_ni["nonce"], h7a_q["quote_key"])
	check("H7a seed: sell C1 ok & coins == 1865 C", h7a_ap["ok"] and World.coins_uC(g7a.session.world) == 1865 * Dec.UC_PER_C, true)
	var h7a_w_ms: int = int(g7a.session.world["wall_consumed_ms"])
	g7a.free()
	_strip_to_baseline(dir_h7a_seed, h1_cat)

	var h7a_res := {}
	for vname in ["full", "nonav", "stale", "corrupt"]:
		var vdir := base.path_join("h7a_" + vname)
		_copy_save_dir(dir_h7a_seed, vdir, vname == "full")
		if vname == "stale":
			var fs := FileAccess.open(vdir.path_join("navigation-progress.txt"), FileAccess.WRITE)
			fs.store_string("region\nbuild")
			fs.close()
		elif vname == "corrupt":
			var fc := FileAccess.open(vdir.path_join("navigation-progress.txt"), FileAccess.WRITE)
			fc.store_string("!!!corrupt@@@\nclaimed:INVALID\n\tbroken")
			fc.close()
		wall_ms = h7a_w_ms
		mono_us = 1000000
		var gv = mount(vdir)
		await process_frame
		gv._refresh()
		check("H7a %s: rebuy C1 succeeds" % vname, gv.session.submit("build", ["F01", "C1", 3, 2, 0])["ok"], true)
		gv._refresh()
		await process_frame
		gv.free()
		# 2 consecutive reloads
		for _r in range(2):
			gv = mount(vdir)
			await process_frame
			gv._refresh()
			if _r == 1:
				h7a_res[vname] = [World.coins_uC(gv.session.world), Dec.parse(gv.session.world["rp_uRP"])["v"], gv.session.world.get("claimed_rewards", [])]
			gv.free()
	check("H7a full: final coins == 1815 C", h7a_res["full"][0], 1815 * Dec.UC_PER_C)
	for vname in ["nonav", "stale", "corrupt"]:
		check("H7a %s vs full: strictly 0 diff (coins, RP, claimed_rewards)" % vname, h7a_res[vname], h7a_res["full"])

	# H7b: Fix1 completed save -> Sell C1 (stripped to pre-fix2 baseline format) across 4 nav states
	var dir_h7b_seed := base.path_join("h7b_fix1_done_sold_c1")
	_copy_save_dir(dir_h2_base, dir_h7b_seed, true)
	_strip_to_baseline(dir_h7b_seed, h1_cat)
	var h7b_res := {}
	for vname in ["full", "nonav", "stale", "corrupt"]:
		var vdir := base.path_join("h7b_" + vname)
		_copy_save_dir(dir_h7b_seed, vdir, vname == "full")
		if vname == "stale":
			var fs := FileAccess.open(vdir.path_join("navigation-progress.txt"), FileAccess.WRITE)
			fs.store_string("region\nbuild")
			fs.close()
		elif vname == "corrupt":
			var fc := FileAccess.open(vdir.path_join("navigation-progress.txt"), FileAccess.WRITE)
			fc.store_string("!!!corrupt@@@\nclaimed:INVALID")
			fc.close()
		wall_ms = h2_clock_w
		mono_us = h2_clock_m
		var gv = mount(vdir)
		await process_frame
		gv._refresh()
		check("H7b %s: rebuy C1 succeeds" % vname, gv.session.submit("build", ["F01", "C1", c1_pos.x, c1_pos.y, 0])["ok"], true)
		gv._refresh()
		await process_frame
		gv.free()
		for _r in range(2):
			gv = mount(vdir)
			await process_frame
			gv._refresh()
			if _r == 1:
				h7b_res[vname] = [World.coins_uC(gv.session.world), Dec.parse(gv.session.world["rp_uRP"])["v"], gv.session.world.get("claimed_rewards", [])]
			gv.free()
	for vname in ["nonav", "stale", "corrupt"]:
		check("H7b %s vs full: strictly 0 diff (coins, RP, claimed_rewards)" % vname, h7b_res[vname], h7b_res["full"])

	# ------------------------------------------------------------------
	# H8. PR #61 Fix4 Control Group: Real main single-G1 save (NEVER built C1, missing nav) ->
	#     upgrade -> first-ever C1 build grants +150 C EXACTLY ONCE (1760 - 50 + 150 = 1860 C)
	# ------------------------------------------------------------------
	var dir_h8 := base.path_join("h8_main_single_g1_ctrl")
	DirAccess.make_dir_recursive_absolute(dir_h8)
	var g8 = mount(dir_h8)
	await process_frame
	g8.session.submit("enable_field", ["F01"])
	g8._refresh()
	g8.session.submit("build", ["F01", "G1", 2, 2, 0])
	g8._refresh()
	await process_frame
	check("H8 seed: single G1 coins == 1760 C", World.coins_uC(g8.session.world), 1760 * Dec.UC_PER_C)
	var h8_w_ms: int = int(g8.session.world["wall_consumed_ms"])
	g8.free()
	_strip_to_baseline(dir_h8, h1_cat)
	if FileAccess.file_exists(dir_h8.path_join("navigation-progress.txt")):
		DirAccess.remove_absolute(dir_h8.path_join("navigation-progress.txt"))
	wall_ms = h8_w_ms
	mono_us = 1000000
	g8 = mount(dir_h8)
	await process_frame
	g8._refresh()
	check("H8 upgrade: only STEP_1 claimed (STEP_2 NOT falsely marked)", g8.session.world.get("claimed_rewards", []), ["STEP_1"])
	check("H8 upgrade: coins stay 1760 C before C1", World.coins_uC(g8.session.world), 1760 * Dec.UC_PER_C)
	check("H8 upgrade: build C1 for first time succeeds", g8.session.submit("build", ["F01", "C1", 3, 2, 0])["ok"], true)
	g8._refresh()
	await process_frame
	check("H8 first C1: STEP_2 granted exactly once (1860 C)", World.coins_uC(g8.session.world), 1860 * Dec.UC_PER_C)
	check("H8 first C1: STEP_2 recorded in world.claimed_rewards", "STEP_2" in g8.session.world.get("claimed_rewards", []), true)
	g8.free()
	for r_idx in range(1, 3):
		g8 = mount(dir_h8)
		await process_frame
		g8._refresh()
		check("H8 reload %d: coins remain 1860 C" % r_idx, World.coins_uC(g8.session.world), 1860 * Dec.UC_PER_C)
		g8.free()

	# ------------------------------------------------------------------
	# H9. PR #62 Fix6: Exact Coin-Conservation Subset-Sum Matrix (Issue #22 3 rows + 2xG1 control)
	#     All 4 nav states (full / nonav / stale / corrupt) + 2 reloads each -> exact 0 diff!
	# ------------------------------------------------------------------
	var h9_specs := [
		{
			"tag": "H9a_sell_G1",
			"builds": [["F01", "G1", 2, 2, 0], ["F01", "C1", 3, 2, 0]],
			"sell_kind": "G1",
			"seed_coins": 1896,
			"next_build": ["F01", "G1", 2, 2, 0],
			"want_coins": 1536,
			"nav_states": ["full", "nonav", "stale", "corrupt"],
		},
		{
			"tag": "H9b_5dev_sell_N3",
			"builds": [["F01", "G1", 2, 2, 0], ["F01", "C1", 3, 2, 0], ["F01", "N1", 5, 2, 0], ["F01", "N2", 7, 2, 0], ["F01", "N3", 7, 4, 0]],
			"sell_kind": "N3",
			"seed_coins": 1752,
			"next_build": ["F01", "N3", 7, 4, 0],
			"want_coins": 1632,
			"nav_states": ["full", "nonav", "stale", "corrupt"],
		},
		{
			"tag": "H9c_5dev_noC1_sell_N4",
			"builds": [["F01", "G1", 2, 2, 0], ["F01", "N1", 5, 2, 0], ["F01", "N2", 7, 2, 0], ["F01", "N3", 7, 4, 0], ["F01", "N4", 5, 5, 0]],
			"sell_kind": "N4",
			"seed_coins": 1568,
			"next_build": ["F01", "C1", 3, 2, 0],
			"want_coins": 1668,
			"nav_states": ["full", "nonav", "stale", "corrupt"],
		},
		{
			"tag": "H9d_2xG1_sell_G1_ctrl",
			"builds": [["F01", "G1", 2, 2, 0], ["F01", "G1", 2, 4, 0]],
			"sell_kind": "G1",
			"seed_coins": 1436,
			"next_build": ["F01", "C1", 3, 2, 0],
			"want_coins": 1536,
			"nav_states": ["full", "nonav", "stale", "corrupt"],
		},
	]
	for sp in h9_specs:
		var tag: String = sp["tag"]
		var sdir := base.path_join(tag + "_seed")
		DirAccess.make_dir_recursive_absolute(sdir)
		var gs = mount(sdir)
		await process_frame
		gs.session.submit("enable_field", ["F01"])
		gs._refresh()
		for b in sp["builds"]:
			gs.session.submit("build", b)
			gs._refresh()
		await process_frame
		var sell_id := 0
		for d in gs.session.world["devices"]:
			if d["kind"] == sp["sell_kind"]:
				sell_id = int(d["id"])
		var sitems: Array = SingleSale.items(gs.session.world, "F01", sell_id)
		var sq: Dictionary = gs.session.layout_quote("F01", sitems)
		var sni: Dictionary = gs.session.layout_issue_nonce("F01", sitems, sq["quote_key"])
		var sap: Dictionary = gs.session.layout_apply("F01", sni["nonce"], sq["quote_key"])
		gs._refresh()
		await process_frame
		check("%s seed: sold %s & coins == %d C" % [tag, sp["sell_kind"], int(sp["seed_coins"])],
			sap["ok"] and World.coins_uC(gs.session.world) == int(sp["seed_coins"]) * Dec.UC_PER_C, true)
		var sp_w_ms: int = int(gs.session.world["wall_consumed_ms"])
		gs.free()
		_strip_to_baseline(sdir, h1_cat)

		for vname in sp["nav_states"]:
			var vdir := base.path_join("%s_%s" % [tag, vname])
			_copy_save_dir(sdir, vdir, vname == "full")
			if vname == "stale":
				var fs := FileAccess.open(vdir.path_join("navigation-progress.txt"), FileAccess.WRITE)
				fs.store_string("region\nbuild")
				fs.close()
			elif vname == "corrupt":
				var fc := FileAccess.open(vdir.path_join("navigation-progress.txt"), FileAccess.WRITE)
				fc.store_string("!!!corrupt@@@\nclaimed:STEP_2\nclaimed:BAD")
				fc.close()
			wall_ms = sp_w_ms
			mono_us = 1000000
			var gv = mount(vdir)
			await process_frame
			gv._refresh()
			check("%s %s: next build ok" % [tag, vname], gv.session.submit("build", sp["next_build"])["ok"], true)
			gv._refresh()
			await process_frame
			gv.free()
			for _r in range(2):
				gv = mount(vdir)
				await process_frame
				gv._refresh()
				if _r == 1:
					check("%s %s: final coins == %d C after 2 reloads" % [tag, vname, int(sp["want_coins"])],
						World.coins_uC(gv.session.world), int(sp["want_coins"]) * Dec.UC_PER_C)
				gv.free()

	# ------------------------------------------------------------------
	# H10. PR #63 Fix7 Adversarial Matrix (4 scenarios x 4 nav states x 2 reloads):
	#   H10a: G1+C1 -> tick 2s -> sell G1 (refund 35, 1895 C) -> rebuy G1 => 1535 C
	#   H10b: G1+C1 -> tick 240s -> sell G1 (refund 21, 1881 C) -> rebuy G1 => 1521 C
	#   H10c: build C1 alone -> sell C1 (refund 5) -> build G1+N1..N4+U1 -> tick 1s sale (1646.2 C) -> first C1 => 1746.2 C
	#   H10d: G1+C1+N1..N4+U1 -> tick 1s sale -> sell G1 (refund 35, 1826.2 C) -> rebuy G1 => 1466.2 C
	# ------------------------------------------------------------------
	var h10_specs := [
		{
			"tag": "H10a_worn_G1_2s",
			"pre_builds": [["F01", "G1", 2, 2, 0], ["F01", "C1", 3, 2, 0]],
			"pre_ticks": 2,
			"sell_kind": "G1",
			"post_builds": [],
			"post_ticks": 0,
			"seed_coins_uC": 1895 * Dec.UC_PER_C,
			"next_build": ["F01", "G1", 2, 2, 0],
			"want_coins_uC": 1535 * Dec.UC_PER_C,
		},
		{
			"tag": "H10b_worn_G1_240s",
			"pre_builds": [["F01", "G1", 2, 2, 0], ["F01", "C1", 3, 2, 0]],
			"pre_ticks": 240,
			"sell_kind": "G1",
			"post_builds": [],
			"post_ticks": 0,
			"seed_coins_uC": 1881 * Dec.UC_PER_C,
			"next_build": ["F01", "G1", 2, 2, 0],
			"want_coins_uC": 1521 * Dec.UC_PER_C,
		},
		{
			"tag": "H10c_sell_C1_then_sale_1s",
			"pre_builds": [["F01", "C1", 3, 2, 0]],
			"pre_ticks": 0,
			"sell_kind": "C1",
			"post_builds": [["F01", "G1", 2, 2, 0], ["F01", "N1", 5, 2, 0], ["F01", "N2", 7, 2, 0], ["F01", "N3", 7, 4, 0], ["F01", "N4", 5, 5, 0], ["F01", "U1", 7, 6, 0]],
			"post_ticks": 1,
			"seed_coins_uC": 1646200000,
			"next_build": ["F01", "C1", 3, 2, 0],
			"want_coins_uC": 1746200000,
		},
		{
			"tag": "H10d_G1_C1_sale_1s_sell_G1",
			"pre_builds": [["F01", "G1", 2, 2, 0], ["F01", "C1", 3, 2, 0], ["F01", "N1", 5, 2, 0], ["F01", "N2", 7, 2, 0], ["F01", "N3", 7, 4, 0], ["F01", "N4", 5, 5, 0], ["F01", "U1", 7, 6, 0]],
			"pre_ticks": 1,
			"sell_kind": "G1",
			"post_builds": [],
			"post_ticks": 0,
			"seed_coins_uC": 1826200000,
			"next_build": ["F01", "G1", 2, 2, 0],
			"want_coins_uC": 1466200000,
		},
	]
	for sp in h10_specs:
		var tag: String = sp["tag"]
		var sdir := base.path_join(tag + "_seed")
		DirAccess.make_dir_recursive_absolute(sdir)
		wall_ms = 1800000000000
		mono_us = 1000000
		var gs = mount(sdir)
		await process_frame
		gs.session.submit("enable_field", ["F01"])
		gs._refresh()
		for b in sp["pre_builds"]:
			gs.session.submit("build", b)
			gs._refresh()
		for _t in range(int(sp["pre_ticks"])):
			wall_ms += 1000
			mono_us += 1000000
			gs.session.frame()
		gs._refresh()
		var sell_id := 0
		for d in gs.session.world["devices"]:
			if d["kind"] == sp["sell_kind"]:
				sell_id = int(d["id"])
		var sitems: Array = SingleSale.items(gs.session.world, "F01", sell_id)
		var sq: Dictionary = gs.session.layout_quote("F01", sitems)
		var sni: Dictionary = gs.session.layout_issue_nonce("F01", sitems, sq["quote_key"])
		var sap: Dictionary = gs.session.layout_apply("F01", sni["nonce"], sq["quote_key"])
		gs._refresh()
		for b in sp["post_builds"]:
			gs.session.submit("build", b)
			gs._refresh()
		for _t in range(int(sp["post_ticks"])):
			wall_ms += 1000
			mono_us += 1000000
			gs.session.frame()
		gs._refresh()
		await process_frame
		check("%s seed: sold %s & coins == %d uC" % [tag, sp["sell_kind"], int(sp["seed_coins_uC"])],
			sap["ok"] and World.coins_uC(gs.session.world) == int(sp["seed_coins_uC"]), true)
		var sp_w_ms: int = int(gs.session.world["wall_consumed_ms"])
		gs.free()
		_strip_to_baseline(sdir, h1_cat)

		for vname in ["full", "nonav", "stale", "corrupt"]:
			var vdir := base.path_join("%s_%s" % [tag, vname])
			_copy_save_dir(sdir, vdir, vname == "full")
			if vname == "stale":
				var fs := FileAccess.open(vdir.path_join("navigation-progress.txt"), FileAccess.WRITE)
				fs.store_string("region\nbuild")
				fs.close()
			elif vname == "corrupt":
				var fc := FileAccess.open(vdir.path_join("navigation-progress.txt"), FileAccess.WRITE)
				fc.store_string("!!!corrupt@@@\nclaimed:STEP_2\nclaimed:BAD")
				fc.close()
			wall_ms = sp_w_ms
			mono_us = 1000000
			var gv = mount(vdir)
			await process_frame
			gv._refresh()
			check("%s %s: next build ok" % [tag, vname], gv.session.submit("build", sp["next_build"])["ok"], true)
			gv._refresh()
			await process_frame
			gv.free()
			for _r in range(2):
				gv = mount(vdir)
				await process_frame
				gv._refresh()
				if _r == 1:
					check("%s %s: final coins == %d uC after 2 reloads" % [tag, vname, int(sp["want_coins_uC"])],
						World.coins_uC(gv.session.world), int(sp["want_coins_uC"]))
				gv.free()

	# ------------------------------------------------------------------
	# H11. PR #64 Fix8 Matrix:
	#   H11a: Pre-sale continuous C1 sells #8 / #9 / #32 / #33 across 4 nav states -> 1500 / 1455 / 420 / 375 C
	#   H11b: Post-sale 124s / 125s / 126s / 180s / 240s sell G1 & C1 across 4 nav states -> 0 diff vs full (0 re-grant)
	# ------------------------------------------------------------------
	for sell_n in [8, 9, 32, 33]:
		var tag := "H11a_c1_sell_%d" % sell_n
		var sdir := base.path_join(tag + "_seed")
		DirAccess.make_dir_recursive_absolute(sdir)
		wall_ms = 1800000000000
		mono_us = 1000000
		var gs = mount(sdir)
		await process_frame
		gs.session.submit("enable_field", ["F01"])
		gs._refresh()
		gs.session.submit("build", ["F01", "G1", 2, 2, 0])
		gs._refresh()
		for _k in range(sell_n):
			gs.session.submit("build", ["F01", "C1", 3, 2, 0])
			gs._refresh()
			var cid := 0
			for d in gs.session.world["devices"]:
				if d["kind"] == "C1":
					cid = int(d["id"])
			var si: Array = SingleSale.items(gs.session.world, "F01", cid)
			var sq: Dictionary = gs.session.layout_quote("F01", si)
			var sni: Dictionary = gs.session.layout_issue_nonce("F01", si, sq["quote_key"])
			gs.session.layout_apply("F01", sni["nonce"], sq["quote_key"])
			gs._refresh()
		await process_frame
		var want_c: int = 1860 - sell_n * 45
		var sp_w_ms: int = int(gs.session.world["wall_consumed_ms"])
		gs.free()
		_strip_to_baseline(sdir, h1_cat)
		for vname in ["full", "nonav", "stale", "corrupt"]:
			var vdir := base.path_join("%s_%s" % [tag, vname])
			_copy_save_dir(sdir, vdir, vname == "full")
			if vname == "stale":
				var fs := FileAccess.open(vdir.path_join("navigation-progress.txt"), FileAccess.WRITE)
				fs.store_string("region\nbuild")
				fs.close()
			elif vname == "corrupt":
				var fc := FileAccess.open(vdir.path_join("navigation-progress.txt"), FileAccess.WRITE)
				fc.store_string("!!!corrupt@@@\nclaimed:BAD")
				fc.close()
			wall_ms = sp_w_ms
			mono_us = 1000000
			var gv = mount(vdir)
			await process_frame
			gv._refresh()
			check("%s %s: rebuy C1 ok" % [tag, vname], gv.session.submit("build", ["F01", "C1", 3, 2, 0])["ok"], true)
			gv._refresh()
			await process_frame
			gv.free()
			for _r in range(2):
				gv = mount(vdir)
				await process_frame
				gv._refresh()
				if _r == 1:
					check("%s %s: final coins == %d C" % [tag, vname, want_c], World.coins_uC(gv.session.world), want_c * Dec.UC_PER_C)
				gv.free()

	for sale_s in [124, 125]:
		for skind in ["G1", "C1"]:
			var tag := "H11b_sale_%ds_sell_%s" % [sale_s, skind]
			var sdir := base.path_join(tag + "_seed")
			DirAccess.make_dir_recursive_absolute(sdir)
			wall_ms = 1800000000000
			mono_us = 1000000
			var gs = mount(sdir)
			await process_frame
			gs.session.submit("enable_field", ["F01"])
			for b in [["F01","G1",2,2,0],["F01","C1",3,2,0],["F01","N1",5,2,0],["F01","N2",7,2,0],["F01","N3",7,4,0],["F01","N4",5,5,0],["F01","U1",7,6,0]]:
				gs.session.submit("build", b)
			gs._refresh()
			for _t in range(sale_s):
				wall_ms += 1000
				mono_us += 1000000
				gs.session.frame()
			gs._refresh()
			var sid := 0
			for d in gs.session.world["devices"]:
				if d["kind"] == skind:
					sid = int(d["id"])
			var si: Array = SingleSale.items(gs.session.world, "F01", sid)
			var sq: Dictionary = gs.session.layout_quote("F01", si)
			var sni: Dictionary = gs.session.layout_issue_nonce("F01", si, sq["quote_key"])
			gs.session.layout_apply("F01", sni["nonce"], sq["quote_key"])
			gs._refresh()
			await process_frame
			var sp_w_ms: int = int(gs.session.world["wall_consumed_ms"])
			gs.free()
			_strip_to_baseline(sdir, h1_cat)
			var rebuy_arg: Array = ["F01", "G1", 2, 2, 0] if skind == "G1" else ["F01", "C1", 3, 2, 0]
			var res_by_nav := {}
			for vname in ["full", "nonav", "stale", "corrupt"]:
				var vdir := base.path_join("%s_%s" % [tag, vname])
				_copy_save_dir(sdir, vdir, vname == "full")
				if vname == "stale":
					var fs := FileAccess.open(vdir.path_join("navigation-progress.txt"), FileAccess.WRITE)
					fs.store_string("region\nbuild")
					fs.close()
				elif vname == "corrupt":
					var fc := FileAccess.open(vdir.path_join("navigation-progress.txt"), FileAccess.WRITE)
					fc.store_string("!!!corrupt@@@\nclaimed:BAD")
					fc.close()
				wall_ms = sp_w_ms
				mono_us = 1000000
				var gv = mount(vdir)
				await process_frame
				gv._refresh()
				check("%s %s: rebuy %s ok" % [tag, vname, skind], gv.session.submit("build", rebuy_arg)["ok"], true)
				gv._refresh()
				await process_frame
				gv.free()
				for _r in range(2):
					gv = mount(vdir)
					await process_frame
					gv._refresh()
					if _r == 1:
						res_by_nav[vname] = World.coins_uC(gv.session.world)
					gv.free()
			for vname in ["nonav", "stale", "corrupt"]:
				check("%s %s vs full: strictly 0 diff" % [tag, vname], res_by_nav[vname], res_by_nav["full"])

	# ------------------------------------------------------------------
	# H12. PR #65 Fix9 Lagging & Ahead Navigation Matrix (2 reloads each):
	#   H12a: G1+C1 sell C1 (1865) + lagging nav (STEP_1 only) -> rebuy C1 == 1815 C
	#   H12b: 5-dev sell N3 (1752) + lagging nav (STEP_1, STEP_2) -> rebuy N3 == 1632 C
	#   H12c: 9th C1 sell (1505) + lagging nav (STEP_1 only) -> rebuy C1 == 1455 C
	#   H12d: 33rd C1 sell (425) + lagging nav (STEP_1 only) -> rebuy C1 == 375 C
	#   H12e: Gen 4/5/6 with Gen 5/6 truncated to 17B + ahead nav (STEP_1, STEP_2) -> first C1 == 1860 C
	# ------------------------------------------------------------------
	var h12_lag_cases := [
		{"tag": "H12a_lag_sell_C1", "seed_dir": base.path_join("h7a_main_sold_c1"), "lag_nav": "region\nbuild\nclaimed:STEP_1", "next": ["F01","C1",3,2,0], "want_c": 1815},
		{"tag": "H12b_lag_5dev_N3", "seed_dir": base.path_join("H9b_5dev_sell_N3_seed"), "lag_nav": "region\nbuild\nclaimed:STEP_1\nclaimed:STEP_2", "next": ["F01","N3",7,4,0], "want_c": 1632},
		{"tag": "H12c_lag_c1_9", "seed_dir": base.path_join("H11a_c1_sell_9_seed"), "lag_nav": "region\nbuild\nclaimed:STEP_1", "next": ["F01","C1",3,2,0], "want_c": 1455},
		{"tag": "H12d_lag_c1_33", "seed_dir": base.path_join("H11a_c1_sell_33_seed"), "lag_nav": "region\nbuild\nclaimed:STEP_1", "next": ["F01","C1",3,2,0], "want_c": 375},
	]
	for hc12 in h12_lag_cases:
		var ldir := base.path_join(String(hc12["tag"]))
		_copy_save_dir(String(hc12["seed_dir"]), ldir, false)
		var fl := FileAccess.open(ldir.path_join("navigation-progress.txt"), FileAccess.WRITE)
		fl.store_string(String(hc12["lag_nav"]))
		fl.close()
		wall_ms = 1800000000000
		mono_us = 1000000
		var gl = mount(ldir)
		await process_frame
		gl._refresh()
		check("%s: next build ok" % hc12["tag"], gl.session.submit("build", hc12["next"])["ok"], true)
		gl._refresh()
		await process_frame
		gl.free()
		for _r in range(2):
			gl = mount(ldir)
			await process_frame
			gl._refresh()
			if _r == 1:
				check("%s: final coins == %d C" % [hc12["tag"], int(hc12["want_c"])], World.coins_uC(gl.session.world), int(hc12["want_c"]) * Dec.UC_PER_C)
			gl.free()

	# H12e: Gen 4 (single G1, 1760 C) + Gen 5/6 truncated to 17 bytes + ahead nav (STEP_1, STEP_2)
	var dir_h12e := base.path_join("H12e_ahead_trunc_gen4")
	DirAccess.make_dir_recursive_absolute(dir_h12e)
	wall_ms = 1800000000000
	mono_us = 1000000
	var g12e = mount(dir_h12e)
	await process_frame
	g12e.session.submit("enable_field", ["F01"])
	g12e._refresh()
	g12e.session.submit("build", ["F01", "G1", 2, 2, 0])
	g12e._refresh()
	var gen4_seq: int = int(g12e.session.world["seq"])
	g12e.session.submit("build", ["F01", "C1", 3, 2, 0])
	g12e._refresh()
	await process_frame
	g12e.free()
	_strip_to_baseline(dir_h12e, h1_cat)
	# Truncate generations > gen4_seq to 17 bytes while keeping ahead nav (claimed:STEP_1 + claimed:STEP_2)
	var da12 := DirAccess.open(dir_h12e)
	for fn in da12.get_files():
		if fn.begins_with("world-") and fn.ends_with(".json"):
			var s_num := int(fn.trim_prefix("world-").trim_suffix(".json"))
			if s_num > gen4_seq:
				var fullp := dir_h12e.path_join(fn)
				var b17 := FileAccess.get_file_as_bytes(fullp).slice(0, 17)
				var ft := FileAccess.open(fullp, FileAccess.WRITE)
				ft.store_buffer(b17)
				ft.close()
	var fn12 := FileAccess.open(dir_h12e.path_join("navigation-progress.txt"), FileAccess.WRITE)
	fn12.store_string("region\nbuild\nclaimed:STEP_1\nclaimed:STEP_2")
	fn12.close()
	wall_ms = 1800000000000
	mono_us = 1000000
	g12e = mount(dir_h12e)
	await process_frame
	g12e._refresh()
	check("H12e ahead nav: reverted to gen4 single G1 (1760 C)", World.coins_uC(g12e.session.world), 1760 * Dec.UC_PER_C)
	check("H12e ahead nav: first C1 build ok", g12e.session.submit("build", ["F01", "C1", 3, 2, 0])["ok"], true)
	g12e._refresh()
	await process_frame
	g12e.free()
	for _r in range(2):
		g12e = mount(dir_h12e)
		await process_frame
		g12e._refresh()
		if _r == 1:
			check("H12e ahead nav: final coins == 1860 C (not 1710)", World.coins_uC(g12e.session.world), 1860 * Dec.UC_PER_C)
		g12e.free()

	# ------------------------------------------------------------------
	# H13. Fix10 regression suite:
	#   H13a: Legacy Devices-page RP (STEP_5 + STEP_3 -> 2060 C, 15 RP, no sale) -> first C1=2160, 5th N3=2240, reload x2=2240 (ctrl=1740)
	#   H13b: Empty 60s -> chain+C1 -> sell 1s -> sell C1 (1796.2 C) + lagging nav -> rebuy C1 == 1746.2 C
	#   H13c: Sell C1 -> chain 126s (1796.2 C) -> truncated ahead nav & missing nav -> first C1 == 1896.2 C
	#   H13d: Single G1 + lagging STEP_1 nav + 33/35/36/37/40x C1 sells -> 0 re-grant of 150 C (36x == 240 C)
	#   H13e: Single G1 + 33x C1 sells (missing/page/corrupt nav) -> rebuy C1=375 C -> +3 C1 (5th dev) == 425 C
	# ------------------------------------------------------------------
	# H13a: Legacy Devices page opened (2060 C, 15 RP, claimed:STEP_1/STEP_3/STEP_5, no power sale)
	var dir_h13a := base.path_join("H13a_legacy_devices_rp")
	DirAccess.make_dir_recursive_absolute(dir_h13a)
	wall_ms = 1800000000000
	mono_us = 1000000
	var g13a = mount(dir_h13a)
	await process_frame
	g13a.session.submit("enable_field", ["F01"])
	g13a._refresh()
	g13a.session.submit("build", ["F01", "G1", 2, 2, 0])
	g13a.session.submit("build", ["F01", "N1", 5, 2, 0])
	g13a.session.submit("build", ["F01", "N2", 7, 2, 0])
	g13a._refresh()
	await process_frame
	g13a.free()
	# Inject authentic origin/main Devices-page state (STEP_5 +300 C +10 RP & STEP_3 +200 C +5 RP -> 2060 C, 15 RP)
	var da13a := DirAccess.open(dir_h13a)
	for fn in da13a.get_files():
		if fn.begins_with("world-") and fn.ends_with(".json"):
			var full := dir_h13a.path_join(fn)
			var dec := Codec.decode(h1_cat, FileAccess.get_file_as_bytes(full))
			if dec["kind"] == "valid":
				var ww: Dictionary = dec["world"]
				ww.erase("onboarding")
				ww.erase("claimed_rewards")
				if ww["devices"].size() == 3:
					ww["coins_uC"] = Dec.fmt(2060 * Dec.UC_PER_C)
					ww["rp_uRP"] = Dec.fmt(15 * 1000000)
				var fw := FileAccess.open(full, FileAccess.WRITE)
				fw.store_buffer(Codec.envelope_bytes(ww))
				fw.close()
	var nf13a := FileAccess.open(dir_h13a.path_join("navigation-progress.txt"), FileAccess.WRITE)
	nf13a.store_string("region\nbuild\nresearch\ndevices\ndevices_visited\nclaimed:STEP_1\nclaimed:STEP_3\nclaimed:STEP_5")
	nf13a.close()
	g13a = mount(dir_h13a)
	await process_frame
	g13a._refresh()
	check("H13a: preserves 15 RP", Dec.parse(g13a.session.world["rp_uRP"])["v"], 15 * 1000000)
	check("H13a: build C1 ok", g13a.session.submit("build", ["F01", "C1", 3, 2, 0])["ok"], true)
	g13a._refresh()
	check("H13a: after first C1 == 2160 C", World.coins_uC(g13a.session.world), 2160 * Dec.UC_PER_C)
	check("H13a: build 5th N3 ok", g13a.session.submit("build", ["F01", "N3", 7, 4, 0])["ok"], true)
	g13a._refresh()
	check("H13a: after 5th N3 == 2240 C", World.coins_uC(g13a.session.world), 2240 * Dec.UC_PER_C)
	g13a.free()
	for _r in range(2):
		g13a = mount(dir_h13a)
		await process_frame
		g13a._refresh()
		check("H13a: reload keeps 2240 C", World.coins_uC(g13a.session.world), 2240 * Dec.UC_PER_C)
		g13a.free()

	# H13b: Empty 60s -> chain+C1 -> sell 1s -> sell C1 (1796.2 C) + lagging nav -> rebuy C1 == 1746.2 C
	var dir_h13b := base.path_join("H13b_empty60_sell1_lag")
	DirAccess.make_dir_recursive_absolute(dir_h13b)
	wall_ms = 1800000000000
	mono_us = 1000000
	var g13b = mount(dir_h13b)
	await process_frame
	g13b.session.submit("enable_field", ["F01"])
	g13b._refresh()
	for _t in range(60):
		wall_ms += 1000
		mono_us += 1000000
		g13b.session.frame()
	g13b.session.submit("build", ["F01", "G1", 2, 2, 0])
	g13b.session.submit("build", ["F01", "C1", 3, 2, 0])
	g13b._refresh()
	var c1_id_13b := 0
	for d in g13b.session.world["devices"]:
		if d["kind"] == "C1":
			c1_id_13b = int(d["id"])
	for k in ["N1", "N2", "N3", "N4", "U1"]:
		var cell := _pick_other_legal_cell(g13b, k, Vector2i(-1, -1))
		g13b.session.submit("build", ["F01", k, cell.x, cell.y, 0])
		g13b._refresh()
	wall_ms += 1000
	mono_us += 1000000
	g13b.session.frame()
	g13b._refresh()
	var si13b: Array = SingleSale.items(g13b.session.world, "F01", c1_id_13b)
	var q13b: Dictionary = g13b.session.layout_quote("F01", si13b)
	var ni13b: Dictionary = g13b.session.layout_issue_nonce("F01", si13b, q13b["quote_key"])
	check("H13b: sell C1 ok", g13b.session.layout_apply("F01", ni13b["nonce"], q13b["quote_key"])["ok"], true)
	g13b._refresh()
	g13b.free()
	_strip_to_baseline(dir_h13b, h1_cat)
	var nf13b := FileAccess.open(dir_h13b.path_join("navigation-progress.txt"), FileAccess.WRITE)
	nf13b.store_string("region\nbuild\nresearch\ndevices\nclaimed:STEP_1\nclaimed:STEP_3\nclaimed:GOAL_DEVICES_5")
	nf13b.close()
	g13b = mount(dir_h13b)
	await process_frame
	g13b._refresh()
	var c1_re_13b := _pick_other_legal_cell(g13b, "C1", Vector2i(-1, -1))
	check("H13b: rebuy C1 ok", g13b.session.submit("build", ["F01", "C1", c1_re_13b.x, c1_re_13b.y, 0])["ok"], true)
	g13b._refresh()
	check("H13b: empty60+sell1s lag nav rebuy == 1746.2 C", World.coins_uC(g13b.session.world), 1746200000)
	g13b.free()

	# H13c: Sell C1 -> chain 126s (1796.2 C) -> ahead nav & missing nav -> first C1 == 1896.2 C
	var dir_h13c_base := base.path_join("H13c_sell126_base")
	DirAccess.make_dir_recursive_absolute(dir_h13c_base)
	wall_ms = 1800000000000
	mono_us = 1000000
	var g13c = mount(dir_h13c_base)
	await process_frame
	g13c.session.submit("enable_field", ["F01"])
	g13c._refresh()
	g13c.session.submit("build", ["F01", "C1", 3, 2, 0])
	g13c._refresh()
	var si13c: Array = SingleSale.items(g13c.session.world, "F01", int(g13c.session.world["devices"][0]["id"]))
	var q13c: Dictionary = g13c.session.layout_quote("F01", si13c)
	var ni13c: Dictionary = g13c.session.layout_issue_nonce("F01", si13c, q13c["quote_key"])
	check("H13c: pre-sell C1 ok", g13c.session.layout_apply("F01", ni13c["nonce"], q13c["quote_key"])["ok"], true)
	g13c._refresh()
	for k in ["G1", "N1", "N2", "N3", "N4", "U1"]:
		var cell := _pick_other_legal_cell(g13c, k, Vector2i(-1, -1))
		g13c.session.submit("build", ["F01", k, cell.x, cell.y, 0])
		g13c._refresh()
	for _t in range(126):
		wall_ms += 1000
		mono_us += 1000000
		g13c.session.frame()
	g13c.session.submit("priority", ["F01", "research"])
	g13c.session.submit("priority", ["F01", "sale"])
	g13c._refresh()
	var seq13c: int = int(g13c.session.world["seq"])
	g13c.free()
	_strip_to_baseline(dir_h13c_base, h1_cat)
	for mode13c in ["ahead", "missing"]:
		var d13c := base.path_join("H13c_" + String(mode13c))
		_copy_save_dir(dir_h13c_base, d13c, false)
		if mode13c == "ahead":
			var nf13c := FileAccess.open(d13c.path_join("navigation-progress.txt"), FileAccess.WRITE)
			nf13c.store_string("region\nbuild\nresearch\ndevices\nclaimed:STEP_1\nclaimed:STEP_2\nclaimed:STEP_3\nclaimed:GOAL_DEVICES_5")
			nf13c.close()
		var g13c_v = mount(d13c)
		await process_frame
		g13c_v._refresh()
		var c1_cell_c := _pick_other_legal_cell(g13c_v, "C1", Vector2i(-1, -1))
		check("H13c %s: first C1 ok" % String(mode13c), g13c_v.session.submit("build", ["F01", "C1", c1_cell_c.x, c1_cell_c.y, 0])["ok"], true)
		g13c_v._refresh()
		check("H13c %s: first C1 == 1896.2 C" % String(mode13c), World.coins_uC(g13c_v.session.world), 1896200000)
		g13c_v.free()

	# H13d (36x C1 sell + lagging STEP_1 nav -> rebuy == 240 C) & H13e (33x C1 sell missing/page/corrupt -> rebuy 375, +3 C1 == 425)
	for n_sells_13 in [33, 36]:
		var d13_src := base.path_join("H13de_src_%d" % n_sells_13)
		DirAccess.make_dir_recursive_absolute(d13_src)
		wall_ms = 1800000000000
		mono_us = 1000000
		var g13s = mount(d13_src)
		await process_frame
		g13s.session.submit("enable_field", ["F01"])
		g13s._refresh()
		g13s.session.submit("build", ["F01", "G1", 2, 2, 0])
		g13s._refresh()
		for _k in range(n_sells_13):
			g13s.session.submit("build", ["F01", "C1", 3, 2, 0])
			g13s._refresh()
			var cid := 0
			for d in g13s.session.world["devices"]:
				if d["kind"] == "C1":
					cid = int(d["id"])
			var si: Array = SingleSale.items(g13s.session.world, "F01", cid)
			var qq: Dictionary = g13s.session.layout_quote("F01", si)
			var nni: Dictionary = g13s.session.layout_issue_nonce("F01", si, qq["quote_key"])
			g13s.session.layout_apply("F01", nni["nonce"], qq["quote_key"])
			g13s._refresh()
		g13s.free()
		_strip_to_baseline(d13_src, h1_cat)
		if n_sells_13 == 36:
			var d13d := base.path_join("H13d_36_lag")
			_copy_save_dir(d13_src, d13d, false)
			var nf13d := FileAccess.open(d13d.path_join("navigation-progress.txt"), FileAccess.WRITE)
			nf13d.store_string("region\nbuild\nclaimed:STEP_1")
			nf13d.close()
			var g13d = mount(d13d)
			await process_frame
			g13d._refresh()
			check("H13d: 36x lag rebuy ok", g13d.session.submit("build", ["F01", "C1", 3, 2, 0])["ok"], true)
			g13d._refresh()
			check("H13d: 36x lag rebuy == 240 C", World.coins_uC(g13d.session.world), 240 * Dec.UC_PER_C)
			g13d.free()
		else:
			for nav_e in ["missing", "page_only", "corrupt"]:
				var d13e := base.path_join("H13e_33_" + String(nav_e))
				_copy_save_dir(d13_src, d13e, false)
				if nav_e == "page_only":
					var nf := FileAccess.open(d13e.path_join("navigation-progress.txt"), FileAccess.WRITE)
					nf.store_string("region\nbuild")
					nf.close()
				elif nav_e == "corrupt":
					var nf := FileAccess.open(d13e.path_join("navigation-progress.txt"), FileAccess.WRITE)
					nf.store_string("???corrupt\nclaimed:BAD")
					nf.close()
				var g13e = mount(d13e)
				await process_frame
				g13e._refresh()
				g13e.session.submit("build", ["F01", "C1", 3, 2, 0])
				g13e._refresh()
				check("H13e %s: rebuy C1 == 375 C" % String(nav_e), World.coins_uC(g13e.session.world), 375 * Dec.UC_PER_C)
				for _extra in range(3):
					var ce := _pick_other_legal_cell(g13e, "C1", Vector2i(-1, -1))
					g13e.session.submit("build", ["F01", "C1", ce.x, ce.y, 0])
					g13e._refresh()
				check("H13e %s: +3 C1 (5th dev) == 425 C" % String(nav_e), World.coins_uC(g13e.session.world), 425 * Dec.UC_PER_C)
				g13e.free()

	# H14a (Fix11 Defect 1): C1-only built/sold 1/31/32/33/36x (NO G1) + 1 C1, complete nav -> first G1 grants +150 C
	var h14a_cases := [[1, 1815], [31, 465], [32, 420], [33, 375], [36, 240]]
	for c14a in h14a_cases:
		var n_sells_14a: int = int(c14a[0])
		var exp_14a: int = int(c14a[1])
		var d14a := base.path_join("H14a_c1only_%d" % n_sells_14a)
		DirAccess.make_dir_recursive_absolute(d14a)
		wall_ms = 1800000000000
		mono_us = 1000000
		var g14a = mount(d14a)
		await process_frame
		g14a.session.submit("enable_field", ["F01"])
		g14a._refresh()
		for _k in range(n_sells_14a):
			g14a.session.submit("build", ["F01", "C1", 3, 2, 0])
			g14a._refresh()
			var cid := int(g14a.session.world["devices"][0]["id"])
			var si: Array = SingleSale.items(g14a.session.world, "F01", cid)
			var qq: Dictionary = g14a.session.layout_quote("F01", si)
			var nni: Dictionary = g14a.session.layout_issue_nonce("F01", si, qq["quote_key"])
			g14a.session.layout_apply("F01", nni["nonce"], qq["quote_key"])
			g14a._refresh()
		g14a.session.submit("build", ["F01", "C1", 3, 2, 0])
		g14a._refresh()
		g14a.free()
		_strip_to_baseline(d14a, h1_cat)
		var nf14a := FileAccess.open(d14a.path_join("navigation-progress.txt"), FileAccess.WRITE)
		nf14a.store_string("region\nbuild\nclaimed:STEP_1")
		nf14a.close()
		var g14a_v = mount(d14a)
		await process_frame
		g14a_v._refresh()
		check("H14a %dx: first G1 ok" % n_sells_14a, g14a_v.session.submit("build", ["F01", "G1", 2, 2, 0])["ok"], true)
		g14a_v._refresh()
		check("H14a %dx: first G1 == %d C" % [n_sells_14a, exp_14a], World.coins_uC(g14a_v.session.world), exp_14a * Dec.UC_PER_C)
		g14a_v.free()
		for r14a in range(2):
			var g14a_r = mount(d14a)
			await process_frame
			g14a_r._refresh()
			check("H14a %dx reload %d == %d C" % [n_sells_14a, r14a + 1, exp_14a], World.coins_uC(g14a_r.session.world), exp_14a * Dec.UC_PER_C)
			g14a_r.free()

	# H14b (Fix11 Defect 2): Was 5 devices (G1 + 4 C1, +200 C) -> sold 4 C1 + 29x C1 sells = 33x (625 C) -> 4 nav modes -> build 4 C1 == 425 C
	var d14b_src := base.path_join("H14b_was5_33sells_src")
	DirAccess.make_dir_recursive_absolute(d14b_src)
	wall_ms = 1800000000000
	mono_us = 1000000
	var g14b_s = mount(d14b_src)
	await process_frame
	g14b_s.session.submit("enable_field", ["F01"])
	g14b_s._refresh()
	g14b_s.session.submit("build", ["F01", "G1", 2, 2, 0])
	g14b_s._refresh()
	for _i in range(4):
		var ce := _pick_other_legal_cell(g14b_s, "C1", Vector2i(-1, -1))
		g14b_s.session.submit("build", ["F01", "C1", ce.x, ce.y, 0])
		g14b_s._refresh()
	for _i in range(4):
		var cid := 0
		for d in g14b_s.session.world["devices"]:
			if d["kind"] == "C1":
				cid = int(d["id"])
				break
		var si: Array = SingleSale.items(g14b_s.session.world, "F01", cid)
		var qq: Dictionary = g14b_s.session.layout_quote("F01", si)
		var nni: Dictionary = g14b_s.session.layout_issue_nonce("F01", si, qq["quote_key"])
		g14b_s.session.layout_apply("F01", nni["nonce"], qq["quote_key"])
		g14b_s._refresh()
	for _k in range(29):
		g14b_s.session.submit("build", ["F01", "C1", 3, 2, 0])
		g14b_s._refresh()
		var cid := 0
		for d in g14b_s.session.world["devices"]:
			if d["kind"] == "C1":
				cid = int(d["id"])
				break
		var si: Array = SingleSale.items(g14b_s.session.world, "F01", cid)
		var qq: Dictionary = g14b_s.session.layout_quote("F01", si)
		var nni: Dictionary = g14b_s.session.layout_issue_nonce("F01", si, qq["quote_key"])
		g14b_s.session.layout_apply("F01", nni["nonce"], qq["quote_key"])
		g14b_s._refresh()
	check("H14b src coins == 625 C", World.coins_uC(g14b_s.session.world), 625 * Dec.UC_PER_C)
	g14b_s.free()
	_strip_to_baseline(d14b_src, h1_cat)
	for nav_14b in ["complete", "missing", "page_only", "corrupt"]:
		var d14b := base.path_join("H14b_" + String(nav_14b))
		_copy_save_dir(d14b_src, d14b, false)
		if nav_14b == "complete":
			var nf := FileAccess.open(d14b.path_join("navigation-progress.txt"), FileAccess.WRITE)
			nf.store_string("region\nbuild\nclaimed:STEP_1\nclaimed:STEP_2\nclaimed:GOAL_DEVICES_5")
			nf.close()
		elif nav_14b == "page_only":
			var nf := FileAccess.open(d14b.path_join("navigation-progress.txt"), FileAccess.WRITE)
			nf.store_string("region\nbuild")
			nf.close()
		elif nav_14b == "corrupt":
			var nf := FileAccess.open(d14b.path_join("navigation-progress.txt"), FileAccess.WRITE)
			nf.store_string("???corrupt\nclaimed:BAD")
			nf.close()
		var g14b = mount(d14b)
		await process_frame
		g14b._refresh()
		for _i in range(4):
			var ce := _pick_other_legal_cell(g14b, "C1", Vector2i(-1, -1))
			g14b.session.submit("build", ["F01", "C1", ce.x, ce.y, 0])
			g14b._refresh()
		check("H14b %s: 4 C1 rebuy == 425 C" % String(nav_14b), World.coins_uC(g14b.session.world), 425 * Dec.UC_PER_C)
		g14b.free()
		for r14b in range(2):
			var g14b_r = mount(d14b)
			await process_frame
			g14b_r._refresh()
			check("H14b %s reload %d == 425 C" % [String(nav_14b), r14b + 1], World.coins_uC(g14b_r.session.world), 425 * Dec.UC_PER_C)
			g14b_r.free()

	# H15a (Fix12 Issue 2): Mod-9 coin conservation — C1-only 33/36x -> leave G1 (4 nav modes -> first C1 == 375/240) & leave C1 (missing/page_only/corrupt -> first G1 == 375/240)
	for c15a in [[33, 375], [36, 240]]:
		var n15a: int = int(c15a[0])
		var exp15a: int = int(c15a[1])
		var d15a_g1_src := base.path_join("H15a_g1_src_%d" % n15a)
		DirAccess.make_dir_recursive_absolute(d15a_g1_src)
		wall_ms = 1800000000000; mono_us = 1000000
		var g15a = mount(d15a_g1_src)
		await process_frame
		g15a.session.submit("enable_field", ["F01"]); g15a._refresh()
		for _k in range(n15a):
			g15a.session.submit("build", ["F01", "C1", 3, 2, 0]); g15a._refresh()
			var cid := int(g15a.session.world["devices"][0]["id"])
			var si: Array = SingleSale.items(g15a.session.world, "F01", cid)
			var qq: Dictionary = g15a.session.layout_quote("F01", si)
			var nni: Dictionary = g15a.session.layout_issue_nonce("F01", si, qq["quote_key"])
			g15a.session.layout_apply("F01", nni["nonce"], qq["quote_key"]); g15a._refresh()
		g15a.session.submit("build", ["F01", "G1", 2, 2, 0]); g15a._refresh()
		g15a.free()
		_strip_to_baseline(d15a_g1_src, h1_cat)
		for nav15 in ["complete", "missing", "page_only", "corrupt"]:
			var d15v := base.path_join("H15a_g1_%d_%s" % [n15a, String(nav15)])
			_copy_save_dir(d15a_g1_src, d15v, false)
			if nav15 == "complete":
				var nf := FileAccess.open(d15v.path_join("navigation-progress.txt"), FileAccess.WRITE)
				nf.store_string("region\nbuild\nclaimed:STEP_1"); nf.close()
			elif nav15 == "page_only":
				var nf := FileAccess.open(d15v.path_join("navigation-progress.txt"), FileAccess.WRITE)
				nf.store_string("region\nbuild"); nf.close()
			elif nav15 == "corrupt":
				var nf := FileAccess.open(d15v.path_join("navigation-progress.txt"), FileAccess.WRITE)
				nf.store_string("???corrupt\nclaimed:BAD"); nf.close()
			var gv = mount(d15v)
			await process_frame
			gv._refresh()
			check("H15a %dx G1 %s: build C1" % [n15a, String(nav15)], gv.session.submit("build", ["F01", "C1", 3, 2, 0])["ok"], true)
			gv._refresh()
			check("H15a %dx G1 %s: == %d C" % [n15a, String(nav15), exp15a], World.coins_uC(gv.session.world), exp15a * Dec.UC_PER_C)
			gv.free()

	# H15b (Fix12 Issue 2c): 180s power sale unpaired (missing/ahead -> first C1 == 1920.2 C) & paired control (missing/lagging -> 1920.2 C, 0 re-grant)
	var d15b_unp := base.path_join("H15b_180s_unp_src")
	DirAccess.make_dir_recursive_absolute(d15b_unp)
	wall_ms = 1800000000000; mono_us = 1000000
	var g15b = mount(d15b_unp)
	await process_frame
	g15b.session.submit("enable_field", ["F01"]); g15b._refresh()
	g15b.session.submit("build", ["F01", "C1", 3, 2, 0]); g15b._refresh()
	var si15b: Array = SingleSale.items(g15b.session.world, "F01", int(g15b.session.world["devices"][0]["id"]))
	var q15b: Dictionary = g15b.session.layout_quote("F01", si15b)
	var ni15b: Dictionary = g15b.session.layout_issue_nonce("F01", si15b, q15b["quote_key"])
	g15b.session.layout_apply("F01", ni15b["nonce"], q15b["quote_key"]); g15b._refresh()
	for k in ["G1", "N1", "N2", "N3", "N4", "U1"]:
		var cell := _pick_other_legal_cell(g15b, k, Vector2i(-1, -1))
		g15b.session.submit("build", ["F01", k, cell.x, cell.y, 0]); g15b._refresh()
	wall_ms += 180000; mono_us += 180000000
	var g15b_guard := 0
	while int(g15b.session.world["t"]) < 180 and g15b_guard < 1000:
		g15b.session.frame()
		g15b_guard += 1
	g15b.session.submit("priority", ["F01", "research"])
	g15b.session.submit("priority", ["F01", "sale"]); g15b._refresh()
	g15b.free()
	_strip_to_baseline(d15b_unp, h1_cat)
	for mode15b in ["complete", "missing", "ahead"]:
		var d15bv := base.path_join("H15b_unp_" + String(mode15b))
		_copy_save_dir(d15b_unp, d15bv, false)
		if mode15b == "complete":
			var nf := FileAccess.open(d15bv.path_join("navigation-progress.txt"), FileAccess.WRITE)
			nf.store_string("region\nbuild\nresearch\ndevices\nclaimed:STEP_1\nclaimed:STEP_3\nclaimed:GOAL_DEVICES_5"); nf.close()
		elif mode15b == "ahead":
			var nf := FileAccess.open(d15bv.path_join("navigation-progress.txt"), FileAccess.WRITE)
			nf.store_string("region\nbuild\nresearch\ndevices\nclaimed:STEP_1\nclaimed:STEP_2\nclaimed:STEP_3\nclaimed:GOAL_DEVICES_5"); nf.close()
		var gv = mount(d15bv)
		await process_frame
		gv._refresh()
		var c1_cell_15b := _pick_other_legal_cell(gv, "C1", Vector2i(-1, -1))
		check("H15b 180s %s: build C1" % String(mode15b), gv.session.submit("build", ["F01", "C1", c1_cell_15b.x, c1_cell_15b.y, 0])["ok"], true)
		gv._refresh()
		check("H15b 180s %s: == 1920.2 C" % String(mode15b), World.coins_uC(gv.session.world), 1920200000)
		gv.free()

	# H15c (Fix12 Issue 3): Was 5 devices -> 37/38/40 total C1 sells -> 4 nav modes -> build 4 C1s == 245/200/110 C (0 re-grant of +200 C)
	for c15c in [[37, 245], [38, 200], [40, 110]]:
		var n15c: int = int(c15c[0])
		var exp15c: int = int(c15c[1])
		var d15c_src := base.path_join("H15c_was5_src_%d" % n15c)
		DirAccess.make_dir_recursive_absolute(d15c_src)
		wall_ms = 1800000000000; mono_us = 1000000
		var g15c = mount(d15c_src)
		await process_frame
		g15c.session.submit("enable_field", ["F01"]); g15c._refresh()
		g15c.session.submit("build", ["F01", "G1", 2, 2, 0]); g15c._refresh()
		for _i in range(4):
			var ce := _pick_other_legal_cell(g15c, "C1", Vector2i(-1, -1))
			g15c.session.submit("build", ["F01", "C1", ce.x, ce.y, 0]); g15c._refresh()
		for _i in range(4):
			var cid := 0
			for d in g15c.session.world["devices"]:
				if d["kind"] == "C1":
					cid = int(d["id"]); break
			var si: Array = SingleSale.items(g15c.session.world, "F01", cid)
			var qq: Dictionary = g15c.session.layout_quote("F01", si)
			var nni: Dictionary = g15c.session.layout_issue_nonce("F01", si, qq["quote_key"])
			g15c.session.layout_apply("F01", nni["nonce"], qq["quote_key"]); g15c._refresh()
		for _k in range(n15c - 4):
			g15c.session.submit("build", ["F01", "C1", 3, 2, 0]); g15c._refresh()
			var cid := 0
			for d in g15c.session.world["devices"]:
				if d["kind"] == "C1":
					cid = int(d["id"]); break
			var si: Array = SingleSale.items(g15c.session.world, "F01", cid)
			var qq: Dictionary = g15c.session.layout_quote("F01", si)
			var nni: Dictionary = g15c.session.layout_issue_nonce("F01", si, qq["quote_key"])
			g15c.session.layout_apply("F01", nni["nonce"], qq["quote_key"]); g15c._refresh()
		g15c.free()
		_strip_to_baseline(d15c_src, h1_cat)
		for nav15c in ["missing", "page_only", "corrupt"]:
			var d15cv := base.path_join("H15c_%d_%s" % [n15c, String(nav15c)])
			_copy_save_dir(d15c_src, d15cv, false)
			if nav15c == "page_only":
				var nf := FileAccess.open(d15cv.path_join("navigation-progress.txt"), FileAccess.WRITE)
				nf.store_string("region\nbuild"); nf.close()
			elif nav15c == "corrupt":
				var nf := FileAccess.open(d15cv.path_join("navigation-progress.txt"), FileAccess.WRITE)
				nf.store_string("???corrupt\nclaimed:BAD"); nf.close()
			var gv = mount(d15cv)
			await process_frame
			gv._refresh()
			for _i in range(4):
				var ce := _pick_other_legal_cell(gv, "C1", Vector2i(-1, -1))
				gv.session.submit("build", ["F01", "C1", ce.x, ce.y, 0]); gv._refresh()
			check("H15c %dx %s: 4 C1 == %d C" % [n15c, String(nav15c), exp15c], World.coins_uC(gv.session.world), exp15c * Dec.UC_PER_C)
			gv.free()

	# H16a (Fix13 Blocker 2): Delayed U1 at 125s -> 180s -> build/sell C1 -> complete/missing -> rebuy C1 == 1770.2 C (0 re-grant)
	var d16a_src := base.path_join("H16a_delay125_src")
	DirAccess.make_dir_recursive_absolute(d16a_src)
	wall_ms = 1800000000000; mono_us = 1000000
	var g16a = mount(d16a_src)
	await process_frame
	g16a.session.submit("enable_field", ["F01"]); g16a._refresh()
	for k in ["G1", "N1", "N2", "N3", "N4"]:
		var cell := _pick_other_legal_cell(g16a, k, Vector2i(-1, -1))
		g16a.session.submit("build", ["F01", k, cell.x, cell.y, 0]); g16a._refresh()
	for _t in range(125):
		wall_ms += 1000; mono_us += 1000000
		g16a.session.frame()
	var u1_16a := _pick_other_legal_cell(g16a, "U1", Vector2i(-1, -1))
	g16a.session.submit("build", ["F01", "U1", u1_16a.x, u1_16a.y, 0]); g16a._refresh()
	for _t in range(55):
		wall_ms += 1000; mono_us += 1000000
		g16a.session.frame()
	var c1_16a := _pick_other_legal_cell(g16a, "C1", Vector2i(-1, -1))
	g16a.session.submit("build", ["F01", "C1", c1_16a.x, c1_16a.y, 0]); g16a._refresh()
	var cid_16a := 0
	for d in g16a.session.world["devices"]:
		if d["kind"] == "C1": cid_16a = int(d["id"]); break
	var si16a: Array = SingleSale.items(g16a.session.world, "F01", cid_16a)
	var q16a: Dictionary = g16a.session.layout_quote("F01", si16a)
	var ni16a: Dictionary = g16a.session.layout_issue_nonce("F01", si16a, q16a["quote_key"])
	g16a.session.layout_apply("F01", ni16a["nonce"], q16a["quote_key"]); g16a._refresh()
	g16a.free()
	_strip_to_baseline(d16a_src, h1_cat)
	for mode16a in ["complete", "missing"]:
		var d16av := base.path_join("H16a_" + String(mode16a))
		_copy_save_dir(d16a_src, d16av, false)
		if mode16a == "complete":
			var nf := FileAccess.open(d16av.path_join("navigation-progress.txt"), FileAccess.WRITE)
			nf.store_string("region\nbuild\nresearch\ndevices\nclaimed:STEP_1\nclaimed:STEP_2\nclaimed:STEP_3\nclaimed:GOAL_DEVICES_5"); nf.close()
		var gv = mount(d16av)
		await process_frame
		gv._refresh()
		var c1_re := _pick_other_legal_cell(gv, "C1", Vector2i(-1, -1))
		check("H16a %s: rebuy C1" % String(mode16a), gv.session.submit("build", ["F01", "C1", c1_re.x, c1_re.y, 0])["ok"], true)
		gv._refresh()
		check("H16a %s: == 1770.2 C" % String(mode16a), World.coins_uC(gv.session.world), 1770200000)
		gv.free()

	# H16b (Fix13 Blocker 3): Worn 30s G1 sold + 32 C1 sells -> missing/corrupt -> rebuild G1 + 4 C1 == 144 C (0 re-grant)
	var d16b_src := base.path_join("H16b_worn_g1_src")
	DirAccess.make_dir_recursive_absolute(d16b_src)
	wall_ms = 1800000000000; mono_us = 1000000
	var g16b = mount(d16b_src)
	await process_frame
	g16b.session.submit("enable_field", ["F01"]); g16b._refresh()
	g16b.session.submit("build", ["F01", "G1", 2, 2, 0]); g16b._refresh()
	for _i in range(4):
		var ce := _pick_other_legal_cell(g16b, "C1", Vector2i(-1, -1))
		g16b.session.submit("build", ["F01", "C1", ce.x, ce.y, 0]); g16b._refresh()
	for _t in range(30):
		wall_ms += 1000; mono_us += 1000000
		g16b.session.frame()
	var gid_16b := 0
	for d in g16b.session.world["devices"]:
		if d["kind"] == "G1": gid_16b = int(d["id"]); break
	var si_g16b: Array = SingleSale.items(g16b.session.world, "F01", gid_16b)
	var q_g16b: Dictionary = g16b.session.layout_quote("F01", si_g16b)
	var ni_g16b: Dictionary = g16b.session.layout_issue_nonce("F01", si_g16b, q_g16b["quote_key"])
	g16b.session.layout_apply("F01", ni_g16b["nonce"], q_g16b["quote_key"]); g16b._refresh()
	for _i in range(4):
		var cid := int(g16b.session.world["devices"][0]["id"])
		var si: Array = SingleSale.items(g16b.session.world, "F01", cid)
		var qq: Dictionary = g16b.session.layout_quote("F01", si)
		var nni: Dictionary = g16b.session.layout_issue_nonce("F01", si, qq["quote_key"])
		g16b.session.layout_apply("F01", nni["nonce"], qq["quote_key"]); g16b._refresh()
	for _k in range(28):
		g16b.session.submit("build", ["F01", "C1", 3, 2, 0]); g16b._refresh()
		var cid := int(g16b.session.world["devices"][0]["id"])
		var si: Array = SingleSale.items(g16b.session.world, "F01", cid)
		var qq: Dictionary = g16b.session.layout_quote("F01", si)
		var nni: Dictionary = g16b.session.layout_issue_nonce("F01", si, qq["quote_key"])
		g16b.session.layout_apply("F01", nni["nonce"], qq["quote_key"]); g16b._refresh()
	g16b.free()
	_strip_to_baseline(d16b_src, h1_cat)
	for mode16b in ["missing", "corrupt"]:
		var d16bv := base.path_join("H16b_" + String(mode16b))
		_copy_save_dir(d16b_src, d16bv, false)
		if mode16b == "corrupt":
			var nf := FileAccess.open(d16bv.path_join("navigation-progress.txt"), FileAccess.WRITE)
			nf.store_string("???corrupt\nclaimed:BAD"); nf.close()
		var gv = mount(d16bv)
		await process_frame
		gv._refresh()
		gv.session.submit("build", ["F01", "G1", 2, 2, 0]); gv._refresh()
		for _i in range(4):
			var ce := _pick_other_legal_cell(gv, "C1", Vector2i(-1, -1))
			gv.session.submit("build", ["F01", "C1", ce.x, ce.y, 0]); gv._refresh()
		check("H16b %s: rebuild G1+4C1 == 144 C" % String(mode16b), World.coins_uC(gv.session.world), 144 * Dec.UC_PER_C)
		gv.free()

	# H16c (Fix13 Blocker 4): Devices-page 15 RP + 40 sells -> missing nav preserves STEP_3/STEP_5 & ahead 4-dev 460 C -> 5th C1 == 610 C
	var d16c_src := base.path_join("H16c_devpage40_src")
	DirAccess.make_dir_recursive_absolute(d16c_src)
	wall_ms = 1800000000000; mono_us = 1000000
	var g16c = mount(d16c_src)
	await process_frame
	g16c.session.submit("enable_field", ["F01"]); g16c._refresh()
	g16c.session.submit("build", ["F01", "G1", 2, 2, 0]); g16c._refresh()
	for _k in range(40):
		g16c.session.submit("build", ["F01", "C1", 3, 2, 0]); g16c._refresh()
		var cid := 0
		for d in g16c.session.world["devices"]:
			if d["kind"] == "C1": cid = int(d["id"]); break
		var si: Array = SingleSale.items(g16c.session.world, "F01", cid)
		var qq: Dictionary = g16c.session.layout_quote("F01", si)
		var nni: Dictionary = g16c.session.layout_issue_nonce("F01", si, qq["quote_key"])
		g16c.session.layout_apply("F01", nni["nonce"], qq["quote_key"]); g16c._refresh()
	g16c.free()
	_strip_to_baseline(d16c_src, h1_cat)
	# Adjust baseline save to reflect legacy main STEP_3 (+200 C, +5 RP) + STEP_5 (+300 C, +10 RP) = +500 C, 15 RP -> 610 C
	for fn in DirAccess.get_files_at(d16c_src):
		if fn.begins_with("world-") and fn.ends_with(".json"):
			var fp := d16c_src.path_join(fn)
			var dec := Codec.decode(h1_cat, FileAccess.get_file_as_bytes(fp))
			if dec.get("world") != null:
				var ww: Dictionary = dec["world"]
				ww["coins_uC"] = Dec.fmt(610 * Dec.UC_PER_C)
				ww["rp_uRP"] = "15000000"
				var wf := FileAccess.open(fp, FileAccess.WRITE)
				wf.store_buffer(Codec.envelope_bytes(ww)); wf.close()
	var d16c_miss := base.path_join("H16c_missing")
	_copy_save_dir(d16c_src, d16c_miss, false)
	var g16cm = mount(d16c_miss)
	await process_frame
	g16cm._refresh()
	for _i in range(4):
		var ce := _pick_other_legal_cell(g16cm, "C1", Vector2i(-1, -1))
		g16cm.session.submit("build", ["F01", "C1", ce.x, ce.y, 0]); g16cm._refresh()
	var cl16cm: Array = g16cm.session.world.get("claimed_rewards", [])
	check("H16c missing: == 610 C", World.coins_uC(g16cm.session.world), 610 * Dec.UC_PER_C)
	check("H16c missing: STEP_3 preserved", "STEP_3" in cl16cm, true)
	check("H16c missing: STEP_5 preserved", "STEP_5" in cl16cm, true)
	g16cm.free()

	# H17a (Fix14 Blocker 2): C1-first then G1 -> sell C1 -> N1..N4 -> delayed U1 125s -> 180s -> complete/missing == 1770.2 C
	var d17a_src := base.path_join("H17a_c1first_delay125_src")
	DirAccess.make_dir_recursive_absolute(d17a_src)
	wall_ms = 1800000000000; mono_us = 1000000
	var g17a = mount(d17a_src)
	await process_frame
	g17a.session.submit("enable_field", ["F01"]); g17a._refresh()
	var c1_17a := _pick_other_legal_cell(g17a, "C1", Vector2i(-1, -1))
	g17a.session.submit("build", ["F01", "C1", c1_17a.x, c1_17a.y, 0]); g17a._refresh()
	var g1_17a := _pick_other_legal_cell(g17a, "G1", Vector2i(-1, -1))
	g17a.session.submit("build", ["F01", "G1", g1_17a.x, g1_17a.y, 0]); g17a._refresh()
	var cid_17a := 0
	for d in g17a.session.world["devices"]:
		if d["kind"] == "C1": cid_17a = int(d["id"]); break
	var si17a: Array = SingleSale.items(g17a.session.world, "F01", cid_17a)
	var q17a: Dictionary = g17a.session.layout_quote("F01", si17a)
	var ni17a: Dictionary = g17a.session.layout_issue_nonce("F01", si17a, q17a["quote_key"])
	g17a.session.layout_apply("F01", ni17a["nonce"], q17a["quote_key"]); g17a._refresh()
	for k in ["N1", "N2", "N3", "N4"]:
		var cn := _pick_other_legal_cell(g17a, k, Vector2i(-1, -1))
		g17a.session.submit("build", ["F01", k, cn.x, cn.y, 0]); g17a._refresh()
	g17a.free()
	wall_ms += 125000; mono_us += 125000000
	g17a = mount(d17a_src); await process_frame
	while g17a.session.state != "ready": g17a.session.frame()
	g17a._refresh()
	var u1_17a := _pick_other_legal_cell(g17a, "U1", Vector2i(-1, -1))
	g17a.session.submit("build", ["F01", "U1", u1_17a.x, u1_17a.y, 0]); g17a._refresh()
	g17a.free()
	wall_ms += 55000; mono_us += 55000000
	g17a = mount(d17a_src); await process_frame
	while g17a.session.state != "ready": g17a.session.frame()
	g17a._refresh()
	g17a.free()
	_strip_to_baseline(d17a_src, h1_cat)
	for mode17a in ["complete", "missing"]:
		var d17av := base.path_join("H17a_" + String(mode17a))
		_copy_save_dir(d17a_src, d17av, false)
		if mode17a == "complete":
			var nf := FileAccess.open(d17av.path_join("navigation-progress.txt"), FileAccess.WRITE)
			nf.store_string("region\nbuild\nresearch\ndevices\nclaimed:STEP_1\nclaimed:STEP_2\nclaimed:STEP_3\nclaimed:GOAL_DEVICES_5"); nf.close()
		var gv = mount(d17av)
		await process_frame
		gv._refresh()
		var c1_re := _pick_other_legal_cell(gv, "C1", Vector2i(-1, -1))
		gv.session.submit("build", ["F01", "C1", c1_re.x, c1_re.y, 0]); gv._refresh()
		check("H17a %s: C1-first delay125 == 1770.2 C" % String(mode17a), World.coins_uC(gv.session.world), 1770200000)
		gv.free()

	# H17b (Fix14 Blocker 3): Worn 30s G1 sold + 4 C1 + 28x C1 + rebuild G1 before upgrade -> missing/corrupt == 144 C
	var d17b_src := base.path_join("H17b_worn_rebuild_g1_src")
	DirAccess.make_dir_recursive_absolute(d17b_src)
	wall_ms = 1800000000000; mono_us = 1000000
	var g17b = mount(d17b_src)
	await process_frame
	g17b.session.submit("enable_field", ["F01"]); g17b._refresh()
	g17b.session.submit("build", ["F01", "G1", 2, 2, 0]); g17b._refresh()
	for _i in range(4):
		var ce := _pick_other_legal_cell(g17b, "C1", Vector2i(-1, -1))
		g17b.session.submit("build", ["F01", "C1", ce.x, ce.y, 0]); g17b._refresh()
	for _t in range(30):
		wall_ms += 1000; mono_us += 1000000
		g17b.session.frame()
	var gid_17b := 0
	for d in g17b.session.world["devices"]:
		if d["kind"] == "G1": gid_17b = int(d["id"]); break
	var si_g17b: Array = SingleSale.items(g17b.session.world, "F01", gid_17b)
	var q_g17b: Dictionary = g17b.session.layout_quote("F01", si_g17b)
	var ni_g17b: Dictionary = g17b.session.layout_issue_nonce("F01", si_g17b, q_g17b["quote_key"])
	g17b.session.layout_apply("F01", ni_g17b["nonce"], q_g17b["quote_key"]); g17b._refresh()
	for _i in range(4):
		var cid := int(g17b.session.world["devices"][0]["id"])
		var si: Array = SingleSale.items(g17b.session.world, "F01", cid)
		var qq: Dictionary = g17b.session.layout_quote("F01", si)
		var nni: Dictionary = g17b.session.layout_issue_nonce("F01", si, qq["quote_key"])
		g17b.session.layout_apply("F01", nni["nonce"], qq["quote_key"]); g17b._refresh()
	for _k in range(28):
		g17b.session.submit("build", ["F01", "C1", 3, 2, 0]); g17b._refresh()
		var cid := int(g17b.session.world["devices"][0]["id"])
		var si: Array = SingleSale.items(g17b.session.world, "F01", cid)
		var qq: Dictionary = g17b.session.layout_quote("F01", si)
		var nni: Dictionary = g17b.session.layout_issue_nonce("F01", si, qq["quote_key"])
		g17b.session.layout_apply("F01", nni["nonce"], qq["quote_key"]); g17b._refresh()
	g17b.session.submit("build", ["F01", "G1", 2, 2, 0]); g17b._refresh()
	g17b.free()
	_strip_to_baseline(d17b_src, h1_cat)
	for mode17b in ["missing", "corrupt"]:
		var d17bv := base.path_join("H17b_" + String(mode17b))
		_copy_save_dir(d17b_src, d17bv, false)
		if mode17b == "corrupt":
			var nf := FileAccess.open(d17bv.path_join("navigation-progress.txt"), FileAccess.WRITE)
			nf.store_string("???corrupt\nclaimed:BAD"); nf.close()
		var gv = mount(d17bv)
		await process_frame
		gv._refresh()
		for _i in range(4):
			var ce := _pick_other_legal_cell(gv, "C1", Vector2i(-1, -1))
			gv.session.submit("build", ["F01", "C1", ce.x, ce.y, 0]); gv._refresh()
		check("H17b %s: worn30 rebuilt G1 + 4 C1 == 144 C" % String(mode17b), World.coins_uC(gv.session.world), 144 * Dec.UC_PER_C)
		gv.free()

	# H17c (Fix14 Blocker 4A/4B): G1 run 10s + 40 sells + 15 RP preserves STEP_3/STEP_5 & wait 1s ahead nav -> 610 C
	var d17c_src := base.path_join("H17c_run10s_40_src")
	DirAccess.make_dir_recursive_absolute(d17c_src)
	wall_ms = 1800000000000; mono_us = 1000000
	var g17c = mount(d17c_src)
	await process_frame
	g17c.session.submit("enable_field", ["F01"]); g17c._refresh()
	g17c.session.submit("build", ["F01", "G1", 2, 2, 0]); g17c._refresh()
	for _t in range(10):
		wall_ms += 1000; mono_us += 1000000
		g17c.session.frame()
	for _k in range(40):
		g17c.session.submit("build", ["F01", "C1", 3, 2, 0]); g17c._refresh()
		var cid := 0
		for d in g17c.session.world["devices"]:
			if d["kind"] == "C1": cid = int(d["id"]); break
		var si: Array = SingleSale.items(g17c.session.world, "F01", cid)
		var qq: Dictionary = g17c.session.layout_quote("F01", si)
		var nni: Dictionary = g17c.session.layout_issue_nonce("F01", si, qq["quote_key"])
		g17c.session.layout_apply("F01", nni["nonce"], qq["quote_key"]); g17c._refresh()
	g17c.free()
	_strip_to_baseline(d17c_src, h1_cat)
	for fn in DirAccess.get_files_at(d17c_src):
		if fn.begins_with("world-") and fn.ends_with(".json"):
			var fp := d17c_src.path_join(fn)
			var dec := Codec.decode(h1_cat, FileAccess.get_file_as_bytes(fp))
			if dec.get("world") != null:
				var ww: Dictionary = dec["world"]
				ww["coins_uC"] = Dec.fmt(610 * Dec.UC_PER_C)
				ww["rp_uRP"] = "15000000"
				var wf := FileAccess.open(fp, FileAccess.WRITE)
				wf.store_buffer(Codec.envelope_bytes(ww)); wf.close()
	var d17c_miss := base.path_join("H17c_missing")
	_copy_save_dir(d17c_src, d17c_miss, false)
	var g17cm = mount(d17c_miss)
	await process_frame
	g17cm._refresh()
	for _i in range(4):
		var ce := _pick_other_legal_cell(g17cm, "C1", Vector2i(-1, -1))
		g17cm.session.submit("build", ["F01", "C1", ce.x, ce.y, 0]); g17cm._refresh()
	var cl17cm: Array = g17cm.session.world.get("claimed_rewards", [])
	check("H17c run10s missing: == 610 C", World.coins_uC(g17cm.session.world), 610 * Dec.UC_PER_C)
	check("H17c run10s missing: STEP_3 preserved", "STEP_3" in cl17cm, true)
	check("H17c run10s missing: STEP_5 preserved", "STEP_5" in cl17cm, true)
	g17cm.free()

	# H18a (Fix15 Blocker 3): Worn 30s G1 + 2 C1 (never 5 devs, 15 RP), 34 sells + rebuild G1 -> missing nav == 599 C
	var d18a_src := base.path_join("H18a_worn_lt5_s34_src")
	DirAccess.make_dir_recursive_absolute(d18a_src)
	wall_ms = 1800000000000; mono_us = 1000000
	var g18a = mount(d18a_src)
	await process_frame
	g18a.session.submit("enable_field", ["F01"]); g18a._refresh()
	g18a.session.submit("build", ["F01", "G1", 2, 2, 0]); g18a._refresh()
	for _i in range(2):
		var ce := _pick_other_legal_cell(g18a, "C1", Vector2i(-1, -1))
		g18a.session.submit("build", ["F01", "C1", ce.x, ce.y, 0]); g18a._refresh()
	for _t in range(30):
		wall_ms += 1000; mono_us += 1000000
		g18a.session.frame()
	var gid_18a := 0
	for d in g18a.session.world["devices"]:
		if d["kind"] == "G1": gid_18a = int(d["id"]); break
	var si_g18a: Array = SingleSale.items(g18a.session.world, "F01", gid_18a)
	var q_g18a: Dictionary = g18a.session.layout_quote("F01", si_g18a)
	var ni_g18a: Dictionary = g18a.session.layout_issue_nonce("F01", si_g18a, q_g18a["quote_key"])
	g18a.session.layout_apply("F01", ni_g18a["nonce"], q_g18a["quote_key"]); g18a._refresh()
	for _i in range(2):
		var cid := int(g18a.session.world["devices"][0]["id"])
		var si: Array = SingleSale.items(g18a.session.world, "F01", cid)
		var qq: Dictionary = g18a.session.layout_quote("F01", si)
		var nni: Dictionary = g18a.session.layout_issue_nonce("F01", si, qq["quote_key"])
		g18a.session.layout_apply("F01", nni["nonce"], qq["quote_key"]); g18a._refresh()
	for _k in range(31):
		g18a.session.submit("build", ["F01", "C1", 3, 2, 0]); g18a._refresh()
		var cid := int(g18a.session.world["devices"][0]["id"])
		var si: Array = SingleSale.items(g18a.session.world, "F01", cid)
		var qq: Dictionary = g18a.session.layout_quote("F01", si)
		var nni: Dictionary = g18a.session.layout_issue_nonce("F01", si, qq["quote_key"])
		g18a.session.layout_apply("F01", nni["nonce"], qq["quote_key"]); g18a._refresh()
	g18a.session.submit("build", ["F01", "G1", 2, 2, 0]); g18a._refresh()
	g18a.free()
	_strip_to_baseline(d18a_src, h1_cat)
	for fn in DirAccess.get_files_at(d18a_src):
		if fn.begins_with("world-") and fn.ends_with(".json"):
			var fp := d18a_src.path_join(fn)
			var dec := Codec.decode(h1_cat, FileAccess.get_file_as_bytes(fp))
			if dec.get("world") != null:
				var ww: Dictionary = dec["world"]
				ww["coins_uC"] = Dec.fmt(599 * Dec.UC_PER_C)
				ww["rp_uRP"] = "15000000"
				var wf := FileAccess.open(fp, FileAccess.WRITE)
				wf.store_buffer(Codec.envelope_bytes(ww)); wf.close()
	var d18a_miss := base.path_join("H18a_missing")
	_copy_save_dir(d18a_src, d18a_miss, false)
	var g18am = mount(d18a_miss)
	await process_frame
	g18am._refresh()
	for _i in range(4):
		var ce := _pick_other_legal_cell(g18am, "C1", Vector2i(-1, -1))
		g18am.session.submit("build", ["F01", "C1", ce.x, ce.y, 0]); g18am._refresh()
	check("H18a worn30 lt5 s34 missing: == 599 C", World.coins_uC(g18am.session.world), 599 * Dec.UC_PER_C)
	g18am.free()

	# H18b (Fix15 Blocker 4): Merged 2-C1 sale (40 devices in 39 txns, 15 RP) -> missing nav preserves STEP_3/STEP_5 & 610 C
	var d18b_src := base.path_join("H18b_merged40_39_src")
	DirAccess.make_dir_recursive_absolute(d18b_src)
	wall_ms = 1800000000000; mono_us = 1000000
	var g18b = mount(d18b_src)
	await process_frame
	g18b.session.submit("enable_field", ["F01"]); g18b._refresh()
	g18b.session.submit("build", ["F01", "G1", 2, 2, 0]); g18b._refresh()
	for _i in range(2):
		var ce := _pick_other_legal_cell(g18b, "C1", Vector2i(-1, -1))
		g18b.session.submit("build", ["F01", "C1", ce.x, ce.y, 0]); g18b._refresh()
	for _k in range(38):
		var cid := 0
		for d in g18b.session.world["devices"]:
			if d["kind"] == "C1": cid = int(d["id"]); break
		var si: Array = SingleSale.items(g18b.session.world, "F01", cid)
		var qq: Dictionary = g18b.session.layout_quote("F01", si)
		var nni: Dictionary = g18b.session.layout_issue_nonce("F01", si, qq["quote_key"])
		g18b.session.layout_apply("F01", nni["nonce"], qq["quote_key"]); g18b._refresh()
		var ce := _pick_other_legal_cell(g18b, "C1", Vector2i(-1, -1))
		g18b.session.submit("build", ["F01", "C1", ce.x, ce.y, 0]); g18b._refresh()
	var keep_g1: Array = []
	for d in g18b.session.world["devices"]:
		if d["kind"] == "G1":
			keep_g1.append({"kind": d["kind"], "x": int(d["x"]), "y": int(d["y"]), "rot": int(d["rot"])})
	var qm: Dictionary = g18b.session.layout_quote("F01", keep_g1)
	var nm: Dictionary = g18b.session.layout_issue_nonce("F01", keep_g1, qm["quote_key"])
	g18b.session.layout_apply("F01", nm["nonce"], qm["quote_key"]); g18b._refresh()
	g18b.free()
	_strip_to_baseline(d18b_src, h1_cat)
	for fn in DirAccess.get_files_at(d18b_src):
		if fn.begins_with("world-") and fn.ends_with(".json"):
			var fp := d18b_src.path_join(fn)
			var dec := Codec.decode(h1_cat, FileAccess.get_file_as_bytes(fp))
			if dec.get("world") != null:
				var ww: Dictionary = dec["world"]
				ww["coins_uC"] = Dec.fmt(610 * Dec.UC_PER_C)
				ww["rp_uRP"] = "15000000"
				var wf := FileAccess.open(fp, FileAccess.WRITE)
				wf.store_buffer(Codec.envelope_bytes(ww)); wf.close()
	var d18b_miss := base.path_join("H18b_missing")
	_copy_save_dir(d18b_src, d18b_miss, false)
	var g18bm = mount(d18b_miss)
	await process_frame
	g18bm._refresh()
	for _i in range(4):
		var ce := _pick_other_legal_cell(g18bm, "C1", Vector2i(-1, -1))
		g18bm.session.submit("build", ["F01", "C1", ce.x, ce.y, 0]); g18bm._refresh()
	var cl18bm: Array = g18bm.session.world.get("claimed_rewards", [])
	check("H18b merged40_39 missing: == 610 C", World.coins_uC(g18bm.session.world), 610 * Dec.UC_PER_C)
	check("H18b merged40_39 missing: STEP_3 preserved", "STEP_3" in cl18bm, true)
	check("H18b merged40_39 missing: STEP_5 preserved", "STEP_5" in cl18bm, true)
	g18bm.free()

	# H19a (Fix16 Blocker 1): Split power sale 179s + 1s (last_report.ticks == 1) -> missing nav still gets 1920.2 C
	var d19a_src := base.path_join("H19a_split_179_1_src")
	DirAccess.make_dir_recursive_absolute(d19a_src)
	wall_ms = 1800000000000; mono_us = 1000000
	var g19a = mount(d19a_src)
	await process_frame
	g19a.session.submit("enable_field", ["F01"]); g19a._refresh()
	g19a.session.submit("build", ["F01", "C1", 3, 2, 0]); g19a._refresh()
	var c19a_id := 0
	for d in g19a.session.world["devices"]:
		if d["kind"] == "C1": c19a_id = int(d["id"]); break
	var si19a: Array = SingleSale.items(g19a.session.world, "F01", c19a_id)
	var q19a: Dictionary = g19a.session.layout_quote("F01", si19a)
	var n19a: Dictionary = g19a.session.layout_issue_nonce("F01", si19a, q19a["quote_key"])
	g19a.session.layout_apply("F01", n19a["nonce"], q19a["quote_key"]); g19a._refresh()
	g19a.session.submit("build", ["F01", "G1", 2, 2, 0]); g19a._refresh()
	for k19 in ["N1", "N2", "N3", "N4", "U1"]:
		var ce := _pick_other_legal_cell(g19a, k19, Vector2i(-1, -1))
		g19a.session.submit("build", ["F01", k19, ce.x, ce.y, 0]); g19a._refresh()
	g19a.free()
	# Settle 179s then close, then settle 1s (so latest world has last_report.ticks == 1)
	wall_ms += 179000; mono_us += 179000000
	g19a = mount(d19a_src)
	await process_frame
	while g19a.session.state != "ready":
		g19a.session.frame()
	g19a._refresh()
	g19a.free()
	wall_ms += 1000; mono_us += 1000000
	g19a = mount(d19a_src)
	await process_frame
	while g19a.session.state != "ready":
		g19a.session.frame()
	g19a._refresh()
	g19a.free()
	_strip_to_baseline(d19a_src, h1_cat)
	# Align baseline coins to exact main baseline (1820.2 C) on latest world
	var max19a_seq := -1
	var max19a_fp := ""
	for fn in DirAccess.get_files_at(d19a_src):
		if fn.begins_with("world-") and fn.ends_with(".json"):
			var fp := d19a_src.path_join(fn)
			var dec := Codec.decode(h1_cat, FileAccess.get_file_as_bytes(fp))
			if dec.get("world") != null and int(dec["world"].get("seq", -1)) > max19a_seq:
				max19a_seq = int(dec["world"]["seq"]); max19a_fp = fp
	var dec19a := Codec.decode(h1_cat, FileAccess.get_file_as_bytes(max19a_fp))
	var w19a: Dictionary = dec19a["world"]
	w19a["coins_uC"] = Dec.fmt(1820200000)
	var wf19a := FileAccess.open(max19a_fp, FileAccess.WRITE)
	wf19a.store_buffer(Codec.envelope_bytes(w19a)); wf19a.close()
	var d19a_miss := base.path_join("H19a_missing")
	_copy_save_dir(d19a_src, d19a_miss, false)
	var g19am = mount(d19a_miss)
	await process_frame
	g19am._refresh()
	var c19a_cell := _pick_other_legal_cell(g19am, "C1", Vector2i(-1, -1))
	g19am.session.submit("build", ["F01", "C1", c19a_cell.x, c19a_cell.y, 0]); g19am._refresh()
	check("H19a split 179s+1s missing: first pair == 1920.2 C", World.coins_uC(g19am.session.world), 1920200000)
	g19am.free()

	# H19b (Fix16 Blocker 2): Mixed buy+sell txn (sell 2 C1 + buy N1, then sell N1) -> missing nav preserves STEP_3/STEP_5 & 502 C
	var d19b_src := base.path_join("H19b_mixed_src")
	DirAccess.make_dir_recursive_absolute(d19b_src)
	wall_ms = 1800000000000; mono_us = 1000000
	var g19b = mount(d19b_src)
	await process_frame
	g19b.session.submit("enable_field", ["F01"]); g19b._refresh()
	for _k in range(38):
		var ce := _pick_other_legal_cell(g19b, "C1", Vector2i(-1, -1))
		g19b.session.submit("build", ["F01", "C1", ce.x, ce.y, 0]); g19b._refresh()
		var cid := int(g19b.session.world["devices"][-1]["id"])
		var si: Array = SingleSale.items(g19b.session.world, "F01", cid)
		var qq: Dictionary = g19b.session.layout_quote("F01", si)
		var nni: Dictionary = g19b.session.layout_issue_nonce("F01", si, qq["quote_key"])
		g19b.session.layout_apply("F01", nni["nonce"], qq["quote_key"]); g19b._refresh()
	for _i in range(2):
		var ce := _pick_other_legal_cell(g19b, "C1", Vector2i(-1, -1))
		g19b.session.submit("build", ["F01", "C1", ce.x, ce.y, 0]); g19b._refresh()
	# Mixed layout txn: sell both C1s and buy 1 N1 simultaneously
	var mix_items: Array = [{"kind": "N1", "x": 2, "y": 2, "rot": 0}]
	var qmix: Dictionary = g19b.session.layout_quote("F01", mix_items)
	var nmix: Dictionary = g19b.session.layout_issue_nonce("F01", mix_items, qmix["quote_key"])
	g19b.session.layout_apply("F01", nmix["nonce"], qmix["quote_key"]); g19b._refresh()
	var n1_id := int(g19b.session.world["devices"][0]["id"])
	var si_n1: Array = SingleSale.items(g19b.session.world, "F01", n1_id)
	var qn1: Dictionary = g19b.session.layout_quote("F01", si_n1)
	var nn1: Dictionary = g19b.session.layout_issue_nonce("F01", si_n1, qn1["quote_key"])
	g19b.session.layout_apply("F01", nn1["nonce"], qn1["quote_key"]); g19b._refresh()
	g19b.free()
	_strip_to_baseline(d19b_src, h1_cat)
	for fn in DirAccess.get_files_at(d19b_src):
		if fn.begins_with("world-") and fn.ends_with(".json"):
			var fp := d19b_src.path_join(fn)
			var dec := Codec.decode(h1_cat, FileAccess.get_file_as_bytes(fp))
			if dec.get("world") != null:
				var ww: Dictionary = dec["world"]
				ww["coins_uC"] = Dec.fmt(712 * Dec.UC_PER_C)
				ww["rp_uRP"] = "15000000"
				var wf := FileAccess.open(fp, FileAccess.WRITE)
				wf.store_buffer(Codec.envelope_bytes(ww)); wf.close()
	var d19b_miss := base.path_join("H19b_missing")
	_copy_save_dir(d19b_src, d19b_miss, false)
	var g19bm = mount(d19b_miss)
	await process_frame
	g19bm._refresh()
	g19bm.session.submit("build", ["F01", "G1", 2, 2, 0]); g19bm._refresh()
	for _i in range(4):
		var ce := _pick_other_legal_cell(g19bm, "C1", Vector2i(-1, -1))
		g19bm.session.submit("build", ["F01", "C1", ce.x, ce.y, 0]); g19bm._refresh()
	var cl19bm: Array = g19bm.session.world.get("claimed_rewards", [])
	check("H19b mixed buy+sell missing: == 502 C", World.coins_uC(g19bm.session.world), 502 * Dec.UC_PER_C)
	check("H19b mixed buy+sell missing: STEP_3 preserved", "STEP_3" in cl19bm, true)
	check("H19b mixed buy+sell missing: STEP_5 preserved", "STEP_5" in cl19bm, true)
	g19bm.free()

	# H19c (Fix16 Blocker 3B): Uncooled G1 run 150s -> heat_broken -> sold for 0 C (claimed 5-dev, 32 txns) -> 155 C
	var d19c_src := base.path_join("H19c_broken0_src")
	DirAccess.make_dir_recursive_absolute(d19c_src)
	wall_ms = 1800000000000; mono_us = 1000000
	var g19c = mount(d19c_src)
	await process_frame
	g19c.session.submit("enable_field", ["F01"]); g19c._refresh()
	g19c.session.submit("build", ["F01", "G1", 2, 2, 0]); g19c._refresh()
	for _i in range(4):
		var ce := _pick_other_legal_cell(g19c, "C1", Vector2i(-1, -1))
		g19c.session.submit("build", ["F01", "C1", ce.x, ce.y, 0]); g19c._refresh()
	for _i in range(4):
		var cid := 0
		for d in g19c.session.world["devices"]:
			if d["kind"] == "C1": cid = int(d["id"]); break
		var si: Array = SingleSale.items(g19c.session.world, "F01", cid)
		var qq: Dictionary = g19c.session.layout_quote("F01", si)
		var nni: Dictionary = g19c.session.layout_issue_nonce("F01", si, qq["quote_key"])
		g19c.session.layout_apply("F01", nni["nonce"], qq["quote_key"]); g19c._refresh()
	g19c.free()
	wall_ms += 150000; mono_us += 150000000
	g19c = mount(d19c_src)
	await process_frame
	while g19c.session.state != "ready":
		g19c.session.frame()
	g19c._refresh()
	var g19c_id := 0
	for d in g19c.session.world["devices"]:
		if d["kind"] == "G1": g19c_id = int(d["id"]); break
	var si_g0: Array = SingleSale.items(g19c.session.world, "F01", g19c_id)
	var qg0: Dictionary = g19c.session.layout_quote("F01", si_g0)
	var ng0: Dictionary = g19c.session.layout_issue_nonce("F01", si_g0, qg0["quote_key"])
	g19c.session.layout_apply("F01", ng0["nonce"], qg0["quote_key"]); g19c._refresh()
	for _k in range(27):
		var ce := _pick_other_legal_cell(g19c, "C1", Vector2i(-1, -1))
		g19c.session.submit("build", ["F01", "C1", ce.x, ce.y, 0]); g19c._refresh()
		var cid := int(g19c.session.world["devices"][-1]["id"])
		var si: Array = SingleSale.items(g19c.session.world, "F01", cid)
		var qq: Dictionary = g19c.session.layout_quote("F01", si)
		var nni: Dictionary = g19c.session.layout_issue_nonce("F01", si, qq["quote_key"])
		g19c.session.layout_apply("F01", nni["nonce"], qq["quote_key"]); g19c._refresh()
	g19c.session.submit("build", ["F01", "G1", 2, 2, 0]); g19c._refresh()
	g19c.free()
	_strip_to_baseline(d19c_src, h1_cat)
	for fn in DirAccess.get_files_at(d19c_src):
		if fn.begins_with("world-") and fn.ends_with(".json"):
			var fp := d19c_src.path_join(fn)
			var dec := Codec.decode(h1_cat, FileAccess.get_file_as_bytes(fp))
			if dec.get("world") != null:
				var ww: Dictionary = dec["world"]
				ww["coins_uC"] = Dec.fmt(355 * Dec.UC_PER_C)
				ww["rp_uRP"] = "0"
				var wf := FileAccess.open(fp, FileAccess.WRITE)
				wf.store_buffer(Codec.envelope_bytes(ww)); wf.close()
	var d19c_miss := base.path_join("H19c_missing")
	_copy_save_dir(d19c_src, d19c_miss, false)
	var g19cm = mount(d19c_miss)
	await process_frame
	g19cm._refresh()
	for _i in range(4):
		var ce := _pick_other_legal_cell(g19cm, "C1", Vector2i(-1, -1))
		g19cm.session.submit("build", ["F01", "C1", ce.x, ce.y, 0]); g19cm._refresh()
	check("H19c 150s broken G1 0C sale missing: == 155 C (no +200 re-grant)", World.coins_uC(g19cm.session.world), 155 * Dec.UC_PER_C)
	g19cm.free()

	# H20a (Fix17 Blocker 1): Unpaired C1-sold -> G1+N1..N4+U1 online 180s (last_report==null) & 3-split 178+1+1s -> missing nav -> 1920.2 C / 5 RP
	for h20_mode in ["online180", "split178_1_1"]:
		var d20a_src := base.path_join("H20a_%s_src" % h20_mode)
		DirAccess.make_dir_recursive_absolute(d20a_src)
		wall_ms = 1800000000000; mono_us = 1000000
		var g20a = mount(d20a_src)
		await process_frame
		g20a.session.submit("enable_field", ["F01"]); g20a._refresh()
		g20a.session.submit("build", ["F01", "C1", 3, 2, 0]); g20a._refresh()
		var c1_id20 := int(g20a.session.world["devices"][0]["id"])
		var si20: Array = SingleSale.items(g20a.session.world, "F01", c1_id20)
		var q20: Dictionary = g20a.session.layout_quote("F01", si20)
		var n20: Dictionary = g20a.session.layout_issue_nonce("F01", si20, q20["quote_key"])
		g20a.session.layout_apply("F01", n20["nonce"], q20["quote_key"]); g20a._refresh()
		g20a.session.submit("build", ["F01", "G1", 2, 2, 0]); g20a._refresh()
		for kn in ["N1", "N2", "N3", "N4", "U1"]:
			var cn := _pick_other_legal_cell(g20a, kn, Vector2i(-1, -1))
			g20a.session.submit("build", ["F01", kn, cn.x, cn.y, 0]); g20a._refresh()
		if h20_mode == "online180":
			for _s in range(180):
				wall_ms += 1000; mono_us += 1000000
				g20a.session.frame()
			g20a._refresh()
			g20a.free()
		else:
			g20a.free()
			for step_s in [178, 1, 1]:
				wall_ms += step_s * 1000; mono_us += step_s * 1000000
				g20a = mount(d20a_src)
				await process_frame
				while g20a.session.state != "ready":
					g20a.session.frame()
				g20a._refresh()
				g20a.free()
		_strip_to_baseline(d20a_src, h1_cat)
		for fn in DirAccess.get_files_at(d20a_src):
			if fn.begins_with("world-") and fn.ends_with(".json"):
				var fp := d20a_src.path_join(fn)
				var dec := Codec.decode(h1_cat, FileAccess.get_file_as_bytes(fp))
				if dec.get("world") != null:
					var ww: Dictionary = dec["world"]
					ww["coins_uC"] = Dec.fmt(1820200000)
					ww["rp_uRP"] = "5000000"
					var wf := FileAccess.open(fp, FileAccess.WRITE)
					wf.store_buffer(Codec.envelope_bytes(ww)); wf.close()
		var d20a_miss := base.path_join("H20a_%s_missing" % h20_mode)
		_copy_save_dir(d20a_src, d20a_miss, false)
		var g20am = mount(d20a_miss)
		await process_frame
		g20am._refresh()
		var ce20 := _pick_other_legal_cell(g20am, "C1", Vector2i(-1, -1))
		g20am.session.submit("build", ["F01", "C1", ce20.x, ce20.y, 0]); g20am._refresh()
		check("H20a %s missing: == 1920.2 C" % h20_mode, World.coins_uC(g20am.session.world), 1920200000)
		check("H20a %s missing: == 5 RP" % h20_mode, Dec.parse(g20am.session.world["rp_uRP"])["v"], 5000000)
		g20am.free()

	# H20b (Fix17 Blocker 2): Ahead nav by 1 gen on Devices page (rp=5, researched=[T1-00], nav claims STEP_5) -> STEP_5 NOT falsely claimed
	var d20b_src := base.path_join("H20b_ahead_src")
	DirAccess.make_dir_recursive_absolute(d20b_src)
	wall_ms = 1800000000000; mono_us = 1000000
	var g20b = mount(d20b_src)
	await process_frame
	g20b.session.submit("enable_field", ["F01"]); g20b._refresh()
	g20b.session.submit("build", ["F01", "G1", 2, 2, 0]); g20b._refresh()
	var c20b := _pick_other_legal_cell(g20b, "C1", Vector2i(-1, -1))
	g20b.session.submit("build", ["F01", "C1", c20b.x, c20b.y, 0]); g20b._refresh()
	g20b.free()
	_strip_to_baseline(d20b_src, h1_cat)
	for fn in DirAccess.get_files_at(d20b_src):
		if fn.begins_with("world-") and fn.ends_with(".json"):
			var fp := d20b_src.path_join(fn)
			var dec := Codec.decode(h1_cat, FileAccess.get_file_as_bytes(fp))
			if dec.get("world") != null:
				var ww: Dictionary = dec["world"]
				ww["coins_uC"] = Dec.fmt(1820200000)
				ww["rp_uRP"] = "5000000"
				var wf := FileAccess.open(fp, FileAccess.WRITE)
				wf.store_buffer(Codec.envelope_bytes(ww)); wf.close()
	var nav20b := FileAccess.open(d20b_src.path_join("navigation-progress.txt"), FileAccess.WRITE)
	nav20b.store_string("devices_visited=1\nresearch_visited=0\ntech_visited=0\nclaimed:STEP_1,STEP_2,STEP_3,STEP_5\n")
	nav20b.close()
	var g20bm = mount(d20b_src)
	await process_frame
	g20bm._refresh()
	check("H20b ahead nav: coins == 1820.2 C", World.coins_uC(g20bm.session.world), 1820200000)
	check("H20b ahead nav: rp == 5 RP", Dec.parse(g20bm.session.world["rp_uRP"])["v"], 5000000)
	check("H20b ahead nav: STEP_5 not falsely claimed", "STEP_5" in g20bm.session.world.get("claimed_rewards", []), false)
	check("H20b ahead nav: devices_visited cleared", bool(g20bm.navigation_state.get("devices_visited", true)), false)
	g20bm.free()

	# H20c (Fix17 Blocker 3): Mixed buy 2 N1 + sell 2 C1 then merged sell both N1 -> missing nav -> 394 C / 15 RP, STEP_3 & STEP_5 preserved
	var d20c_src := base.path_join("H20c_buy2n1_src")
	DirAccess.make_dir_recursive_absolute(d20c_src)
	wall_ms = 1800000000000; mono_us = 1000000
	var g20c = mount(d20c_src)
	await process_frame
	g20c.session.submit("enable_field", ["F01"]); g20c._refresh()
	g20c.session.submit("build", ["F01", "G1", 2, 2, 0]); g20c._refresh()
	g20c.session.world["coins_uC"] = Dec.fmt(5000 * Dec.UC_PER_C)
	for _k in range(38):
		g20c.session.submit("build", ["F01", "C1", 3, 2, 0]); g20c._refresh()
		var cid := int(g20c.session.world["devices"][-1]["id"])
		var si: Array = SingleSale.items(g20c.session.world, "F01", cid)
		var qq: Dictionary = g20c.session.layout_quote("F01", si)
		var nni: Dictionary = g20c.session.layout_issue_nonce("F01", si, qq["quote_key"])
		g20c.session.layout_apply("F01", nni["nonce"], qq["quote_key"]); g20c._refresh()
	var g20c_gid := int(g20c.session.world["devices"][0]["id"])
	g20c.session.submit("build", ["F01", "C1", 3, 2, 0]); g20c._refresh()
	g20c.session.submit("build", ["F01", "C1", 4, 2, 0]); g20c._refresh()
	var mix20: Array = [
		{"kind": "G1", "x": 2, "y": 2, "rot": 0},
		{"kind": "N1", "x": 5, "y": 2, "rot": 0},
		{"kind": "N1", "x": 7, "y": 2, "rot": 0},
	]
	var qm20: Dictionary = g20c.session.layout_quote("F01", mix20)
	var nm20: Dictionary = g20c.session.layout_issue_nonce("F01", mix20, qm20["quote_key"])
	g20c.session.layout_apply("F01", nm20["nonce"], qm20["quote_key"]); g20c._refresh()
	var n1_ids: Array = []
	for d in g20c.session.world["devices"]:
		if d["kind"] == "N1": n1_ids.append(int(d["id"]))
	check("H20c setup: bought 2 N1", n1_ids.size(), 2)
	if n1_ids.size() == 2:
		var sell2n1: Array = [{"kind": "G1", "x": 2, "y": 2, "rot": 0}]
		var qs20: Dictionary = g20c.session.layout_quote("F01", sell2n1)
		var ns20: Dictionary = g20c.session.layout_issue_nonce("F01", sell2n1, qs20["quote_key"])
		g20c.session.layout_apply("F01", ns20["nonce"], qs20["quote_key"]); g20c._refresh()
	g20c.free()
	_strip_to_baseline(d20c_src, h1_cat)
	for fn in DirAccess.get_files_at(d20c_src):
		if fn.begins_with("world-") and fn.ends_with(".json"):
			var fp := d20c_src.path_join(fn)
			var dec := Codec.decode(h1_cat, FileAccess.get_file_as_bytes(fp))
			if dec.get("world") != null:
				var ww: Dictionary = dec["world"]
				ww["coins_uC"] = Dec.fmt(594 * Dec.UC_PER_C)
				ww["rp_uRP"] = "15000000"
				var wf := FileAccess.open(fp, FileAccess.WRITE)
				wf.store_buffer(Codec.envelope_bytes(ww)); wf.close()
	var d20c_miss := base.path_join("H20c_missing")
	_copy_save_dir(d20c_src, d20c_miss, false)
	var g20cm = mount(d20c_miss)
	await process_frame
	g20cm._refresh()
	for _i in range(4):
		var ce := _pick_other_legal_cell(g20cm, "C1", Vector2i(-1, -1))
		g20cm.session.submit("build", ["F01", "C1", ce.x, ce.y, 0]); g20cm._refresh()
	var cl20cm: Array = g20cm.session.world.get("claimed_rewards", [])
	check("H20c mixed buy 2 N1 + merged sell missing: == 394 C", World.coins_uC(g20cm.session.world), 394 * Dec.UC_PER_C)
	check("H20c mixed buy 2 N1 + merged sell missing: == 15 RP", Dec.parse(g20cm.session.world["rp_uRP"])["v"], 15000000)
	check("H20c mixed buy 2 N1 + merged sell missing: STEP_3 preserved", "STEP_3" in cl20cm, true)
	check("H20c mixed buy 2 N1 + merged sell missing: STEP_5 preserved", "STEP_5" in cl20cm, true)
	g20cm.free()

	# H20d (Fix17 QA regression): Real power-sold (has_sold==true) + STEP_5 claimed (15 RP, rp_seen==false)
	# + 38x C1 + mixed buy 2 N1 & merged sell 2 N1 under missing/pages_only/corrupt/lagging nav -> preserves STEP_3 & STEP_5
	var d20d_src := base.path_join("H20d_sold_step5_src")
	DirAccess.make_dir_recursive_absolute(d20d_src)
	wall_ms = 1800000000000; mono_us = 1000000
	var g20d = mount(d20d_src)
	await process_frame
	g20d.session.submit("enable_field", ["F01"]); g20d._refresh()
	g20d.session.submit("build", ["F01", "G1", 2, 2, 0]); g20d._refresh()
	g20d.session.submit("build", ["F01", "C1", 3, 2, 0]); g20d._refresh()
	for kn in ["N1", "N2", "N3", "N4", "U1"]:
		var cn := _pick_other_legal_cell(g20d, kn, Vector2i(-1, -1))
		g20d.session.submit("build", ["F01", kn, cn.x, cn.y, 0]); g20d._refresh()
	for _s in range(10):
		wall_ms += 1000; mono_us += 1000000
		g20d.session.frame()
	g20d._refresh()
	# Sell all except G1(2,2)
	var keep_g20d: Array = [{"kind": "G1", "x": 2, "y": 2, "rot": 0}]
	var qk20d: Dictionary = g20d.session.layout_quote("F01", keep_g20d)
	var nk20d: Dictionary = g20d.session.layout_issue_nonce("F01", keep_g20d, qk20d["quote_key"])
	g20d.session.layout_apply("F01", nk20d["nonce"], qk20d["quote_key"]); g20d._refresh()
	g20d.session.world["coins_uC"] = Dec.fmt(5000 * Dec.UC_PER_C)
	for _k in range(38):
		g20d.session.submit("build", ["F01", "C1", 3, 2, 0]); g20d._refresh()
		var cid := int(g20d.session.world["devices"][-1]["id"])
		var si: Array = SingleSale.items(g20d.session.world, "F01", cid)
		var qq: Dictionary = g20d.session.layout_quote("F01", si)
		var nni: Dictionary = g20d.session.layout_issue_nonce("F01", si, qq["quote_key"])
		g20d.session.layout_apply("F01", nni["nonce"], qq["quote_key"]); g20d._refresh()
	g20d.session.submit("build", ["F01", "C1", 3, 2, 0]); g20d._refresh()
	g20d.session.submit("build", ["F01", "C1", 4, 2, 0]); g20d._refresh()
	var mix20d: Array = [
		{"kind": "G1", "x": 2, "y": 2, "rot": 0},
		{"kind": "N1", "x": 5, "y": 2, "rot": 0},
		{"kind": "N1", "x": 7, "y": 2, "rot": 0},
	]
	var qm20d: Dictionary = g20d.session.layout_quote("F01", mix20d)
	var nm20d: Dictionary = g20d.session.layout_issue_nonce("F01", mix20d, qm20d["quote_key"])
	g20d.session.layout_apply("F01", nm20d["nonce"], qm20d["quote_key"]); g20d._refresh()
	var qs20d: Dictionary = g20d.session.layout_quote("F01", keep_g20d)
	var ns20d: Dictionary = g20d.session.layout_issue_nonce("F01", keep_g20d, qs20d["quote_key"])
	g20d.session.layout_apply("F01", ns20d["nonce"], qs20d["quote_key"]); g20d._refresh()
	g20d.free()
	_strip_to_baseline(d20d_src, h1_cat)
	for fn in DirAccess.get_files_at(d20d_src):
		if fn.begins_with("world-") and fn.ends_with(".json"):
			var fp := d20d_src.path_join(fn)
			var dec := Codec.decode(h1_cat, FileAccess.get_file_as_bytes(fp))
			if dec.get("world") != null:
				var ww: Dictionary = dec["world"]
				ww["coins_uC"] = Dec.fmt(306 * Dec.UC_PER_C)
				ww["rp_uRP"] = "15000000"
				var wf := FileAccess.open(fp, FileAccess.WRITE)
				wf.store_buffer(Codec.envelope_bytes(ww)); wf.close()
	for nav20d in ["missing", "pages_only", "corrupt", "lagging"]:
		var d20dv := base.path_join("H20d_%s" % nav20d)
		_copy_save_dir(d20d_src, d20dv, false)
		if nav20d == "pages_only":
			var nf := FileAccess.open(d20dv.path_join("navigation-progress.txt"), FileAccess.WRITE)
			nf.store_string("region\nbuild\ndevices\n"); nf.close()
		elif nav20d == "corrupt":
			var nf := FileAccess.open(d20dv.path_join("navigation-progress.txt"), FileAccess.WRITE)
			nf.store_string("???corrupt\nclaimed:BAD\n"); nf.close()
		elif nav20d == "lagging":
			var nf := FileAccess.open(d20dv.path_join("navigation-progress.txt"), FileAccess.WRITE)
			nf.store_string("region\nbuild\nclaimed:STEP_1\nclaimed:STEP_2\n"); nf.close()
		var g20dm = mount(d20dv)
		await process_frame
		g20dm._refresh()
		for _i in range(4):
			var ce := _pick_other_legal_cell(g20dm, "C1", Vector2i(-1, -1))
			g20dm.session.submit("build", ["F01", "C1", ce.x, ce.y, 0]); g20dm._refresh()
		var cl20dm: Array = g20dm.session.world.get("claimed_rewards", [])
		check("H20d sold+STEP_5 %s: == 106 C" % nav20d, World.coins_uC(g20dm.session.world), 106 * Dec.UC_PER_C)
		check("H20d sold+STEP_5 %s: == 15 RP" % nav20d, Dec.parse(g20dm.session.world["rp_uRP"])["v"], 15000000)
		check("H20d sold+STEP_5 %s: STEP_3 preserved" % nav20d, "STEP_3" in cl20dm, true)
		check("H20d sold+STEP_5 %s: STEP_5 preserved" % nav20d, "STEP_5" in cl20dm, true)
		g20dm.free()

	# H21a (Fix18): Early-paired C1->G1->sell C1->N1..N4->125s online->U1->55s online (no offline report)
	# under missing/ahead nav: quote_key proof preserves STEP_2, rebuy C1 == 1770.2 C / 5 RP (no +150 C re-grant)
	var d21a_src := base.path_join("H21a_early_online_src")
	DirAccess.make_dir_recursive_absolute(d21a_src)
	wall_ms = 1800000000000; mono_us = 1000000
	var g21a = mount(d21a_src)
	await process_frame
	g21a.session.submit("enable_field", ["F01"]); g21a._refresh()
	g21a.session.submit("build", ["F01", "C1", 2, 2, 0]); g21a._refresh()
	g21a.session.submit("build", ["F01", "G1", 3, 2, 0]); g21a._refresh()
	var cid21a := int(g21a.session.world["devices"][0]["id"])
	var si21a: Array = SingleSale.items(g21a.session.world, "F01", cid21a)
	var q21a: Dictionary = g21a.session.layout_quote("F01", si21a)
	var n21a: Dictionary = g21a.session.layout_issue_nonce("F01", si21a, q21a["quote_key"])
	g21a.session.layout_apply("F01", n21a["nonce"], q21a["quote_key"]); g21a._refresh()
	for kn in ["N1", "N2", "N3", "N4"]:
		var cn := _pick_other_legal_cell(g21a, kn, Vector2i(-1, -1))
		g21a.session.submit("build", ["F01", kn, cn.x, cn.y, 0]); g21a._refresh()
	for _s in range(125):
		wall_ms += 1000; mono_us += 1000000
		g21a.session.frame()
	g21a._refresh()
	var cu21a := _pick_other_legal_cell(g21a, "U1", Vector2i(-1, -1))
	g21a.session.submit("build", ["F01", "U1", cu21a.x, cu21a.y, 0]); g21a._refresh()
	for _s in range(55):
		wall_ms += 1000; mono_us += 1000000
		g21a.session.frame()
	g21a._refresh()
	g21a.free()
	_strip_to_baseline(d21a_src, h1_cat)
	for fn in DirAccess.get_files_at(d21a_src):
		if fn.begins_with("world-") and fn.ends_with(".json"):
			var fp := d21a_src.path_join(fn)
			var dec := Codec.decode(h1_cat, FileAccess.get_file_as_bytes(fp))
			if dec.get("world") != null:
				var ww: Dictionary = dec["world"]
				ww["rp_uRP"] = "5000000"
				var wf := FileAccess.open(fp, FileAccess.WRITE)
				wf.store_buffer(Codec.envelope_bytes(ww)); wf.close()
	for nav21a in ["missing", "ahead"]:
		var d21av := base.path_join("H21a_%s" % nav21a)
		_copy_save_dir(d21a_src, d21av, false)
		if nav21a == "ahead":
			var nf := FileAccess.open(d21av.path_join("navigation-progress.txt"), FileAccess.WRITE)
			nf.store_string("region\nbuild\ndevices\nclaimed:STEP_1\nclaimed:STEP_2\nclaimed:STEP_3\nclaimed:STEP_5\n"); nf.close()
		var g21am = mount(d21av)
		await process_frame
		g21am._refresh()
		var cl21a_pre: Array = g21am.session.world.get("claimed_rewards", [])
		check("H21a early online %s: pre STEP_2 preserved" % nav21a, "STEP_2" in cl21a_pre, true)
		check("H21a early online %s: pre STEP_5 absent" % nav21a, "STEP_5" in cl21a_pre, false)
		var ce21a := _pick_other_legal_cell(g21am, "C1", Vector2i(-1, -1))
		g21am.session.submit("build", ["F01", "C1", ce21a.x, ce21a.y, 0]); g21am._refresh()
		check("H21a early online %s: rebuy C1 == 1770.2 C" % nav21a, World.coins_uC(g21am.session.world), 1770200000)
		check("H21a early online %s: rp == 5 RP" % nav21a, Dec.parse(g21am.session.world["rp_uRP"])["v"], 5000000)
		g21am.free()

	# H21b (Fix18): Early-paired split offline 125+53+1+1s (prior-world partial-hb + quote_key)
	# preserves STEP_2 under missing/corrupt nav -> rebuy C1 == 1770.2 C / 5 RP
	var d21b_src := base.path_join("H21b_early_split_src")
	DirAccess.make_dir_recursive_absolute(d21b_src)
	wall_ms = 1800000000000; mono_us = 1000000
	var g21b = mount(d21b_src)
	await process_frame
	g21b.session.submit("enable_field", ["F01"]); g21b._refresh()
	g21b.session.submit("build", ["F01", "C1", 2, 2, 0]); g21b._refresh()
	g21b.session.submit("build", ["F01", "G1", 3, 2, 0]); g21b._refresh()
	var cid21b := int(g21b.session.world["devices"][0]["id"])
	var si21b: Array = SingleSale.items(g21b.session.world, "F01", cid21b)
	var q21b: Dictionary = g21b.session.layout_quote("F01", si21b)
	var n21b: Dictionary = g21b.session.layout_issue_nonce("F01", si21b, q21b["quote_key"])
	g21b.session.layout_apply("F01", n21b["nonce"], q21b["quote_key"]); g21b._refresh()
	for kn in ["N1", "N2", "N3", "N4"]:
		var cn := _pick_other_legal_cell(g21b, kn, Vector2i(-1, -1))
		g21b.session.submit("build", ["F01", kn, cn.x, cn.y, 0]); g21b._refresh()
	g21b.free()
	wall_ms += 125000; mono_us += 125000000
	g21b = mount(d21b_src); await process_frame
	while g21b.session.state != "ready": g21b.session.frame()
	g21b._refresh()
	var cu21b := _pick_other_legal_cell(g21b, "U1", Vector2i(-1, -1))
	g21b.session.submit("build", ["F01", "U1", cu21b.x, cu21b.y, 0]); g21b._refresh()
	g21b.free()
	for ts in [53, 1, 1]:
		wall_ms += int(ts) * 1000; mono_us += int(ts) * 1000000
		g21b = mount(d21b_src); await process_frame
		while g21b.session.state != "ready": g21b.session.frame()
		g21b._refresh(); g21b.free()
	_strip_to_baseline(d21b_src, h1_cat)
	for fn in DirAccess.get_files_at(d21b_src):
		if fn.begins_with("world-") and fn.ends_with(".json"):
			var fp := d21b_src.path_join(fn)
			var dec := Codec.decode(h1_cat, FileAccess.get_file_as_bytes(fp))
			if dec.get("world") != null:
				var ww: Dictionary = dec["world"]
				ww["rp_uRP"] = "5000000"
				var wf := FileAccess.open(fp, FileAccess.WRITE)
				wf.store_buffer(Codec.envelope_bytes(ww)); wf.close()
	for nav21b in ["missing", "corrupt"]:
		var d21bv := base.path_join("H21b_%s" % nav21b)
		_copy_save_dir(d21b_src, d21bv, false)
		if nav21b == "corrupt":
			var nf := FileAccess.open(d21bv.path_join("navigation-progress.txt"), FileAccess.WRITE)
			nf.store_string("???corrupt\nclaimed:BAD\n"); nf.close()
		var g21bm = mount(d21bv)
		await process_frame
		g21bm._refresh()
		check("H21b split 125+53+1+1 %s: pre STEP_2 preserved" % nav21b, "STEP_2" in g21bm.session.world.get("claimed_rewards", []), true)
		var ce21b := _pick_other_legal_cell(g21bm, "C1", Vector2i(-1, -1))
		g21bm.session.submit("build", ["F01", "C1", ce21b.x, ce21b.y, 0]); g21bm._refresh()
		check("H21b split 125+53+1+1 %s: rebuy C1 == 1770.2 C" % nav21b, World.coins_uC(g21bm.session.world), 1770200000)
		check("H21b split 125+53+1+1 %s: rp == 5 RP" % nav21b, Dec.parse(g21bm.session.world["rp_uRP"])["v"], 5000000)
		g21bm.free()

	# H21c (Fix18): Gen-20 recovery after truncated Devices-visit gen with ahead nav (STEP_5)
	# preserves STEP_2, clears ahead STEP_5, and rebuy C1 == 1770.2 C / 5 RP
	var d21c := base.path_join("H21c_gen20_recovery")
	_copy_save_dir(d21b_src, d21c, false)
	var nf21c := FileAccess.open(d21c.path_join("navigation-progress.txt"), FileAccess.WRITE)
	nf21c.store_string("region\nbuild\ndevices\nclaimed:STEP_1\nclaimed:STEP_2\nclaimed:STEP_3\nclaimed:STEP_5\n"); nf21c.close()
	var max_gen21c := 0
	for fn in DirAccess.get_files_at(d21c):
		if fn.begins_with("world-") and fn.ends_with(".json"):
			var gv := int(fn.substr(6, fn.length() - 11))
			if gv > max_gen21c: max_gen21c = gv
	var trunc_f := FileAccess.open(d21c.path_join("world-%06d.json" % (max_gen21c + 1)), FileAccess.WRITE)
	trunc_f.store_string("{trunc"); trunc_f.close()
	var g21c = mount(d21c)
	await process_frame
	g21c._refresh()
	var cl21c: Array = g21c.session.world.get("claimed_rewards", [])
	check("H21c gen20 recovery: pre STEP_2 preserved", "STEP_2" in cl21c, true)
	check("H21c gen20 recovery: pre STEP_5 absent", "STEP_5" in cl21c, false)
	check("H21c gen20 recovery: pre coins == 1820.2 C", World.coins_uC(g21c.session.world), 1820200000)
	var ce21c := _pick_other_legal_cell(g21c, "C1", Vector2i(-1, -1))
	g21c.session.submit("build", ["F01", "C1", ce21c.x, ce21c.y, 0]); g21c._refresh()
	check("H21c gen20 recovery: rebuy C1 == 1770.2 C", World.coins_uC(g21c.session.world), 1770200000)
	check("H21c gen20 recovery: rp == 5 RP", Dec.parse(g21c.session.world["rp_uRP"])["v"], 5000000)
	g21c.free()

	# H22a (Fix19): N1 built BEFORE G1 (C1 ID1 -> N1 ID2 -> G1 ID3 -> sell C1 -> N2..N4 -> 125s online -> U1 -> 55s online)
	# under missing/corrupt/ahead nav: monotonic-prefix quote_key proof preserves STEP_2, rebuy C1 == 1770.2 C / 5 RP
	var d22a_src := base.path_join("H22a_n1pre_online_src")
	DirAccess.make_dir_recursive_absolute(d22a_src)
	wall_ms = 1800000000000; mono_us = 1000000
	var g22a = mount(d22a_src)
	await process_frame
	g22a.session.submit("enable_field", ["F01"]); g22a._refresh()
	g22a.session.submit("build", ["F01", "C1", 3, 2, 0]); g22a._refresh()
	g22a.session.submit("build", ["F01", "N1", 4, 2, 0]); g22a._refresh()
	g22a.session.submit("build", ["F01", "G1", 2, 2, 0]); g22a._refresh()
	var cid22a := int(g22a.session.world["devices"][0]["id"])
	var si22a: Array = SingleSale.items(g22a.session.world, "F01", cid22a)
	var q22a: Dictionary = g22a.session.layout_quote("F01", si22a)
	var n22a: Dictionary = g22a.session.layout_issue_nonce("F01", si22a, q22a["quote_key"])
	g22a.session.layout_apply("F01", n22a["nonce"], q22a["quote_key"]); g22a._refresh()
	for kn in ["N2", "N3", "N4"]:
		var cn := _pick_other_legal_cell(g22a, kn, Vector2i(3, 2))
		g22a.session.submit("build", ["F01", kn, cn.x, cn.y, 0]); g22a._refresh()
	for _s in range(125):
		wall_ms += 1000; mono_us += 1000000
		g22a.session.frame()
	g22a._refresh()
	var cu22a := _pick_other_legal_cell(g22a, "U1", Vector2i(3, 2))
	g22a.session.submit("build", ["F01", "U1", cu22a.x, cu22a.y, 0]); g22a._refresh()
	for _s in range(55):
		wall_ms += 1000; mono_us += 1000000
		g22a.session.frame()
	g22a._refresh()
	g22a.free()
	_strip_to_baseline(d22a_src, h1_cat)
	for fn in DirAccess.get_files_at(d22a_src):
		if fn.begins_with("world-") and fn.ends_with(".json"):
			var fp := d22a_src.path_join(fn)
			var dec := Codec.decode(h1_cat, FileAccess.get_file_as_bytes(fp))
			if dec.get("world") != null:
				var ww: Dictionary = dec["world"]
				ww["rp_uRP"] = "5000000"
				var wf := FileAccess.open(fp, FileAccess.WRITE)
				wf.store_buffer(Codec.envelope_bytes(ww)); wf.close()
	for nav22a in ["missing", "corrupt", "ahead"]:
		var d22av := base.path_join("H22a_%s" % nav22a)
		_copy_save_dir(d22a_src, d22av, false)
		if nav22a == "corrupt":
			var nf := FileAccess.open(d22av.path_join("navigation-progress.txt"), FileAccess.WRITE)
			nf.store_string("???corrupt\nclaimed:BAD\n"); nf.close()
		elif nav22a == "ahead":
			var nf := FileAccess.open(d22av.path_join("navigation-progress.txt"), FileAccess.WRITE)
			nf.store_string("region\nbuild\ndevices\nclaimed:STEP_1\nclaimed:STEP_2\nclaimed:STEP_3\nclaimed:STEP_5\n"); nf.close()
		var g22am = mount(d22av)
		await process_frame
		g22am._refresh()
		var cl22a: Array = g22am.session.world.get("claimed_rewards", [])
		check("H22a N1-before-G1 online %s: pre STEP_2 preserved" % nav22a, "STEP_2" in cl22a, true)
		check("H22a N1-before-G1 online %s: pre STEP_5 absent" % nav22a, "STEP_5" in cl22a, false)
		g22am.session.submit("build", ["F01", "C1", 3, 2, 0]); g22am._refresh()
		check("H22a N1-before-G1 online %s: rebuy C1 == 1770.2 C" % nav22a, World.coins_uC(g22am.session.world), 1770200000)
		check("H22a N1-before-G1 online %s: rp == 5 RP" % nav22a, Dec.parse(g22am.session.world["rp_uRP"])["v"], 5000000)
		g22am.free()

	# H22b (Fix19): N1 built BEFORE G1, split offline 125+53+1+1s under missing/lagging nav -> 1770.2 C / 5 RP
	var d22b_src := base.path_join("H22b_n1pre_split_src")
	DirAccess.make_dir_recursive_absolute(d22b_src)
	wall_ms = 1800000000000; mono_us = 1000000
	var g22b = mount(d22b_src)
	await process_frame
	g22b.session.submit("enable_field", ["F01"]); g22b._refresh()
	g22b.session.submit("build", ["F01", "C1", 3, 2, 0]); g22b._refresh()
	g22b.session.submit("build", ["F01", "N1", 4, 2, 0]); g22b._refresh()
	g22b.session.submit("build", ["F01", "G1", 2, 2, 0]); g22b._refresh()
	var cid22b := int(g22b.session.world["devices"][0]["id"])
	var si22b: Array = SingleSale.items(g22b.session.world, "F01", cid22b)
	var q22b: Dictionary = g22b.session.layout_quote("F01", si22b)
	var n22b: Dictionary = g22b.session.layout_issue_nonce("F01", si22b, q22b["quote_key"])
	g22b.session.layout_apply("F01", n22b["nonce"], q22b["quote_key"]); g22b._refresh()
	for kn in ["N2", "N3", "N4"]:
		var cn := _pick_other_legal_cell(g22b, kn, Vector2i(3, 2))
		g22b.session.submit("build", ["F01", kn, cn.x, cn.y, 0]); g22b._refresh()
	g22b.free()
	wall_ms += 125000; mono_us += 125000000
	g22b = mount(d22b_src); await process_frame
	while g22b.session.state != "ready": g22b.session.frame()
	g22b._refresh()
	var cu22b := _pick_other_legal_cell(g22b, "U1", Vector2i(3, 2))
	g22b.session.submit("build", ["F01", "U1", cu22b.x, cu22b.y, 0]); g22b._refresh()
	g22b.free()
	for ts in [53, 1, 1]:
		wall_ms += int(ts) * 1000; mono_us += int(ts) * 1000000
		g22b = mount(d22b_src); await process_frame
		while g22b.session.state != "ready": g22b.session.frame()
		g22b._refresh(); g22b.free()
	_strip_to_baseline(d22b_src, h1_cat)
	for fn in DirAccess.get_files_at(d22b_src):
		if fn.begins_with("world-") and fn.ends_with(".json"):
			var fp := d22b_src.path_join(fn)
			var dec := Codec.decode(h1_cat, FileAccess.get_file_as_bytes(fp))
			if dec.get("world") != null:
				var ww: Dictionary = dec["world"]
				ww["rp_uRP"] = "5000000"
				var wf := FileAccess.open(fp, FileAccess.WRITE)
				wf.store_buffer(Codec.envelope_bytes(ww)); wf.close()
	for nav22b in ["missing", "lagging"]:
		var d22bv := base.path_join("H22b_%s" % nav22b)
		_copy_save_dir(d22b_src, d22bv, false)
		if nav22b == "lagging":
			var nf := FileAccess.open(d22bv.path_join("navigation-progress.txt"), FileAccess.WRITE)
			nf.store_string("region\nbuild\nclaimed:STEP_1\n"); nf.close()
		var g22bm = mount(d22bv)
		await process_frame
		g22bm._refresh()
		check("H22b N1-before-G1 split %s: pre STEP_2 preserved" % nav22b, "STEP_2" in g22bm.session.world.get("claimed_rewards", []), true)
		g22bm.session.submit("build", ["F01", "C1", 3, 2, 0]); g22bm._refresh()
		check("H22b N1-before-G1 split %s: rebuy C1 == 1770.2 C" % nav22b, World.coins_uC(g22bm.session.world), 1770200000)
		check("H22b N1-before-G1 split %s: rp == 5 RP" % nav22b, Dec.parse(g22bm.session.world["rp_uRP"])["v"], 5000000)
		g22bm.free()

	# H22c (Fix19): Reverse-regression unpaired N1-before-G1 (C1 ID1 -> N1 ID2 -> sell C1 -> G1 ID3 -> N2..N4 -> U1 -> online 180s)
	# under missing/lagging nav: prefix S(3)=[N1] matches quote_key -> STEP_2 absent, first C1 grants +150 C (1920.2 C / 5 RP)
	var d22c_src := base.path_join("H22c_unpaired_n1pre_src")
	DirAccess.make_dir_recursive_absolute(d22c_src)
	wall_ms = 1800000000000; mono_us = 1000000
	var g22c = mount(d22c_src)
	await process_frame
	g22c.session.submit("enable_field", ["F01"]); g22c._refresh()
	g22c.session.submit("build", ["F01", "C1", 3, 2, 0]); g22c._refresh()
	g22c.session.submit("build", ["F01", "N1", 4, 2, 0]); g22c._refresh()
	var cid22c := int(g22c.session.world["devices"][0]["id"])
	var si22c: Array = SingleSale.items(g22c.session.world, "F01", cid22c)
	var q22c: Dictionary = g22c.session.layout_quote("F01", si22c)
	var n22c: Dictionary = g22c.session.layout_issue_nonce("F01", si22c, q22c["quote_key"])
	g22c.session.layout_apply("F01", n22c["nonce"], q22c["quote_key"]); g22c._refresh()
	g22c.session.submit("build", ["F01", "G1", 2, 2, 0]); g22c._refresh()
	for kn in ["N2", "N3", "N4", "U1"]:
		var cn := _pick_other_legal_cell(g22c, kn, Vector2i(3, 2))
		g22c.session.submit("build", ["F01", kn, cn.x, cn.y, 0]); g22c._refresh()
	for _s in range(180):
		wall_ms += 1000; mono_us += 1000000
		g22c.session.frame()
	g22c._refresh()
	g22c.free()
	_strip_to_baseline(d22c_src, h1_cat)
	for fn in DirAccess.get_files_at(d22c_src):
		if fn.begins_with("world-") and fn.ends_with(".json"):
			var fp := d22c_src.path_join(fn)
			var dec := Codec.decode(h1_cat, FileAccess.get_file_as_bytes(fp))
			if dec.get("world") != null:
				var ww: Dictionary = dec["world"]
				ww["rp_uRP"] = "5000000"
				var wf := FileAccess.open(fp, FileAccess.WRITE)
				wf.store_buffer(Codec.envelope_bytes(ww)); wf.close()
	for nav22c in ["missing", "lagging"]:
		var d22cv := base.path_join("H22c_%s" % nav22c)
		_copy_save_dir(d22c_src, d22cv, false)
		if nav22c == "lagging":
			var nf := FileAccess.open(d22cv.path_join("navigation-progress.txt"), FileAccess.WRITE)
			nf.store_string("region\nbuild\nclaimed:STEP_1\n"); nf.close()
		var g22cm = mount(d22cv)
		await process_frame
		g22cm._refresh()
		check("H22c unpaired N1-before-G1 %s: pre STEP_2 absent" % nav22c, "STEP_2" in g22cm.session.world.get("claimed_rewards", []), false)
		g22cm.session.submit("build", ["F01", "C1", 3, 2, 0]); g22cm._refresh()
		check("H22c unpaired N1-before-G1 %s: first C1 == 1920.2 C" % nav22c, World.coins_uC(g22cm.session.world), 1920200000)
		check("H22c unpaired N1-before-G1 %s: rp == 5 RP" % nav22c, Dec.parse(g22cm.session.world["rp_uRP"])["v"], 5000000)
		g22cm.free()

	# H22d (Fix19 QA P0 regression): C1(1)->N1(2)->G1(3)->sell C1->move N1 to (4,3) (and sell N1 variant)
	# continuous online 180s under missing/ahead nav: has_unresolved_early_cooler_sale gates Case 2a -> preserves STEP_2
	var d22d_src := base.path_join("H22d_move_n1_src")
	DirAccess.make_dir_recursive_absolute(d22d_src)
	wall_ms = 1800000000000; mono_us = 1000000
	var g22d = mount(d22d_src)
	await process_frame
	g22d.session.submit("enable_field", ["F01"]); g22d._refresh()
	g22d.session.submit("build", ["F01", "C1", 3, 2, 0]); g22d._refresh()
	g22d.session.submit("build", ["F01", "N1", 4, 2, 0]); g22d._refresh()
	g22d.session.submit("build", ["F01", "G1", 2, 2, 0]); g22d._refresh()
	var cid22d := int(g22d.session.world["devices"][0]["id"])
	var si22d: Array = SingleSale.items(g22d.session.world, "F01", cid22d)
	var q22d: Dictionary = g22d.session.layout_quote("F01", si22d)
	var n22d: Dictionary = g22d.session.layout_issue_nonce("F01", si22d, q22d["quote_key"])
	g22d.session.layout_apply("F01", n22d["nonce"], q22d["quote_key"]); g22d._refresh()
	var mv22d: Array = [{"kind": "G1", "x": 2, "y": 2, "rot": 0}, {"kind": "N1", "x": 4, "y": 3, "rot": 0}]
	var qm22d: Dictionary = g22d.session.layout_quote("F01", mv22d)
	var nm22d: Dictionary = g22d.session.layout_issue_nonce("F01", mv22d, qm22d["quote_key"])
	g22d.session.layout_apply("F01", nm22d["nonce"], qm22d["quote_key"]); g22d._refresh()
	for kn in ["N2", "N3", "N4"]:
		var cn := _pick_other_legal_cell(g22d, kn, Vector2i(3, 2))
		g22d.session.submit("build", ["F01", kn, cn.x, cn.y, 0]); g22d._refresh()
	for _s in range(125):
		wall_ms += 1000; mono_us += 1000000
		g22d.session.frame()
	g22d._refresh()
	var cu22d := _pick_other_legal_cell(g22d, "U1", Vector2i(3, 2))
	g22d.session.submit("build", ["F01", "U1", cu22d.x, cu22d.y, 0]); g22d._refresh()
	for _s in range(55):
		wall_ms += 1000; mono_us += 1000000
		g22d.session.frame()
	g22d._refresh()
	g22d.free()
	_strip_to_baseline(d22d_src, h1_cat)
	for fn in DirAccess.get_files_at(d22d_src):
		if fn.begins_with("world-") and fn.ends_with(".json"):
			var fp := d22d_src.path_join(fn)
			var dec := Codec.decode(h1_cat, FileAccess.get_file_as_bytes(fp))
			if dec.get("world") != null:
				var ww: Dictionary = dec["world"]
				ww["rp_uRP"] = "5000000"
				var wf := FileAccess.open(fp, FileAccess.WRITE)
				wf.store_buffer(Codec.envelope_bytes(ww)); wf.close()
	for nav22d in ["missing", "ahead"]:
		var d22dv := base.path_join("H22d_%s" % nav22d)
		_copy_save_dir(d22d_src, d22dv, false)
		if nav22d == "ahead":
			var nf := FileAccess.open(d22dv.path_join("navigation-progress.txt"), FileAccess.WRITE)
			nf.store_string("region\nbuild\ndevices\nclaimed:STEP_1\nclaimed:STEP_2\nclaimed:STEP_3\nclaimed:STEP_5\n"); nf.close()
		var g22dm = mount(d22dv)
		await process_frame
		g22dm._refresh()
		var cl22d: Array = g22dm.session.world.get("claimed_rewards", [])
		check("H22d move-N1 online %s: pre STEP_2 preserved" % nav22d, "STEP_2" in cl22d, true)
		check("H22d move-N1 online %s: pre STEP_5 absent" % nav22d, "STEP_5" in cl22d, false)
		g22dm.session.submit("build", ["F01", "C1", 3, 2, 0]); g22dm._refresh()
		check("H22d move-N1 online %s: rebuy C1 == 1770.2 C" % nav22d, World.coins_uC(g22dm.session.world), 1770200000)
		check("H22d move-N1 online %s: rp == 5 RP" % nav22d, Dec.parse(g22dm.session.world["rp_uRP"])["v"], 5000000)
		g22dm.free()

	# ------------------------------------------------------------------
	# I77. Issue #77: Old Chen Avatar + Responsive Width + Typography + Resize Hit-Test
	# ------------------------------------------------------------------
	var d77 := base.path_join("i77_dialog_ui")
	DirAccess.make_dir_recursive_absolute(d77)
	wall_ms = 1800000000000
	mono_us = 1000000
	var g77 = mount(d77)
	await process_frame
	g77._refresh()
	await process_frame
	var og77 = g77.onboarding_guide
	check("I77: avatar_rect exists & texture loaded", og77.avatar_rect != null and og77.avatar_rect.texture != null, true)
	check("I77: avatar keeps aspect centered (no distortion)", og77.avatar_rect.stretch_mode == TextureRect.STRETCH_KEEP_ASPECT_CENTERED and og77.avatar_rect.expand_mode == TextureRect.EXPAND_IGNORE_SIZE, true)
	check("I77: led_dot remains separate secondary node", og77.led_dot != null and og77.led_dot != og77.avatar_rect, true)
	check("I77-D02: compact card body font >= 15 & hint >= 14 & header subdued <= 14",
		og77.body_label.get_theme_font_size("font_size") >= 15 and og77.hint_rich.get_theme_font_size("normal_font_size") >= 14 and og77.title_label.get_theme_font_size("font_size") <= 14 and og77.skip_btn.get_theme_font_size("font_size") <= 13, true)
	check("I77: Act 1 hint spotlights 「区域」 in BBCode", og77.hint_rich != null and og77.hint_rich.text.contains("[b][color=") and og77.hint_rich.text.contains("区域"), true)
	# EF-7883662404: Vector HintIcon (no missing Web glyphs ▸/✦) + full-corpus font coverage + zero leading-punctuation orphans
	check("I77-fix2: hint_arrow is vector Control (not Label with tofu glyphs)", og77.hint_arrow != null and not (og77.hint_arrow is Label), true)
	var font_reg: FontFile = load("res://assets/formal/fonts/SourceHanSansCN-Regular.otf")
	var font_med: FontFile = load("res://assets/formal/fonts/SourceHanSansCN-Medium.otf")
	var og_src := FileAccess.get_file_as_string("res://src/formal/ui/onboarding_guide.gd")
	var rx_copy := RegEx.new()
	rx_copy.compile('(?:title_txt|line_txt|hint_txt|"line":|"place":)\\s*=?\\s*"([^"]+)"')
	var missing_glyphs := 0
	var all_dialog_lines: Array[String] = []
	for m in rx_copy.search_all(og_src):
		var s: String = m.get_string(1).replace("%s", "T1-01").replace("%.1f", "1.5")
		if not all_dialog_lines.has(s):
			all_dialog_lines.append(s)
		for ci in range(s.length()):
			var cp: int = s.unicode_at(ci)
			if cp >= 128 and (not font_reg.has_char(cp) or not font_med.has_char(cp)):
				missing_glyphs += 1
	check("I77-fix2: zero missing glyphs in SourceHanSansCN across all onboarding copy", missing_glyphs, 0)
	check("I77-fix2: onboarding_guide.gd contains no U+25B8 / U+2726 / U+2060",
		not og_src.contains(String.chr(0x25B8)) and not og_src.contains(String.chr(0x2726)) and not og_src.contains(String.chr(0x2060)), true)

	# Exhaustive kinsoku line-break audit across all 4 acts & 5 viewport widths (including Act 3 U1 & Act 4 T1-01 at 1280x720)
	var ts := TextServerManager.get_primary_interface()
	var orphan_count := 0
	for vw in [700.0, 960.0, 1280.0, 1707.0, 1920.0]:
		var c_compact: bool = vw < 960.0
		var c_margin: float = 14.0 if vw < 960.0 else 16.0
		var cw_card: float = og77._compute_target_card_width(vw, c_margin, false)
		var cw_body: float = maxf(160.0, cw_card - 32.0 - (54.0 if c_compact else 64.0) - (10.0 if c_compact else 14.0))
		var cfs: int = 14 if c_compact else 15
		for s in all_dialog_lines:
			var wr: String = og77.wrap_cjk_kinsoku(s, font_reg, cfs, cw_body)
			var rid := ts.create_shaped_text()
			ts.shaped_text_add_string(rid, wr, font_reg.get_rids(), cfs, {})
			var br := ts.shaped_text_get_line_breaks(rid, cw_body, 0, TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE)
			var rlines: Array[String] = []
			for bi in range(0, br.size(), 2):
				var seg := wr.substr(br[bi], br[bi + 1] - br[bi]).strip_edges()
				if not seg.is_empty():
					rlines.append(seg)
			ts.free_rid(rid)
			for li in range(1, rlines.size()):
				if og77.CJK_NO_LINE_START.contains(rlines[li][0]):
					orphan_count += 1
	check("I77-fix2: zero leading-punctuation orphans across all 4 acts & 5 viewports", orphan_count, 0)
	var u1_1280: PackedStringArray = og77.wrap_cjk_kinsoku("最后一环——选「居民供电接入站（U1）」，接上就能收电费！", font_reg, 18, 492.0).split("\n")
	var t1_1280: PackedStringArray = og77.wrap_cjk_kinsoku("点「T1-01」，给老设备提提效，后面就能解锁更多新玩意儿！", font_reg, 18, 492.0).split("\n")
	check("I77-fix2: 1280x720 Act3 U1 & Act4 T1-01 have no orphan exclamation mark",
		u1_1280.size() >= 1 and not u1_1280[u1_1280.size() - 1].begins_with("！") and t1_1280.size() >= 1 and not t1_1280[t1_1280.size() - 1].begins_with("！"), true)

	# Interaction Draft 02: Compact target-adjacent card widths & avoidance across 1280x720, 1707x1230, 1920x1080, and 700x640
	var vp_specs := [
		{"size": Vector2i(1280, 720), "min_w": 350.0, "max_w": 470.0},
		{"size": Vector2i(1707, 1230), "min_w": 350.0, "max_w": 470.0},
		{"size": Vector2i(1920, 1080), "min_w": 350.0, "max_w": 470.0},
		{"size": Vector2i(700, 640), "min_w": 320.0, "max_w": 440.0},
	]
	for vs in vp_specs:
		var sz: Vector2i = vs["size"]
		get_root().size = sz
		await process_frame
		await process_frame
		og77._update_geometry()
		await process_frame
		og77._update_geometry()
		var cr: Rect2 = og77.radio_card.get_rect()
		var vpr := Rect2(Vector2.ZERO, Vector2(sz.x, sz.y))
		var av_r: Rect2 = og77.avatar_rect.get_global_rect()
		var skip_r: Rect2 = og77.skip_btn.get_global_rect()
		check("I77-D02 %dx%d: compact card width in range (not legacy bottom huge box)" % [sz.x, sz.y],
			cr.size.x >= float(vs["min_w"]) and cr.size.x <= float(vs["max_w"]), true)
		check("I77-D02 %dx%d: card enclosed in viewport & zero overlap with hole" % [sz.x, sz.y],
			vpr.encloses(cr) and (not og77.has_hole or not cr.intersects(og77.hole_rect)), true)
		check("I77-D02 %dx%d: avatar 1:1 square & zero overlap with skip button" % [sz.x, sz.y],
			av_r.size.x >= 44.0 and absf(av_r.size.x - av_r.size.y) <= 1.5 and not av_r.intersects(skip_r), true)
		check("I77-D02 %dx%d: hole passes clicks & card captures clicks after resize" % [sz.x, sz.y],
			og77.has_hole and not og77._has_point(og77.hole_rect.get_center()) and og77._has_point(cr.get_center()), true)
		var sb77: Control = g77.get_node_or_null("Root/StatusBar") as Control
		var sbr77: Rect2 = sb77.get_global_rect() if sb77 != null else Rect2()
		var tb77: Control = g77.get_node_or_null("Root/TopBar") as Control
		var tbr77: Rect2 = tb77.get_global_rect() if tb77 != null else Rect2()
		check("I77-D02 %dx%d: target-adjacent card clears TopBar and StatusBar" % [sz.x, sz.y],
			sb77 != null and sb77.is_visible_in_tree() and not cr.intersects(sbr77) and (tb77 == null or not cr.intersects(tbr77)), true)
		if sz.x >= 1280:
			check("I77-D02 %dx%d: card anchors near target instead of bottom-center" % [sz.x, sz.y],
				cr.position.y < float(sz.y) * 0.55 and cr.position.x >= og77.hole_rect.end.x, true)

	# Restore 1280x720 and verify clicking Region advances Act 1 cleanly
	get_root().size = Vector2i(1280, 720)
	await process_frame
	og77._update_geometry()
	# P1-3: 1280x720 Old Chen dialog must not intrude into right Inspector panel
	var insp77: Rect2 = g77.inspector.get_global_rect() if (g77.inspector != null and g77.inspector.is_visible_in_tree()) else Rect2()
	var cr1280: Rect2 = og77.radio_card.get_rect()
	check("I77-fix2 P1-3: 1280x720 radio card zero overlap with right Inspector",
		insp77.size.x > 20.0 and cr1280.intersection(insp77).get_area() < 1.0, true)

	g77.information_buttons["region"].pressed.emit()
	await process_frame
	check("I77: clicking Region advances ACT1_OPEN_REGION -> ACT1_UNLOCK_F01", og77.step_id, "ACT1_UNLOCK_F01")
	g77.free()

	# I77-fix2 QA regression checks: P0-2 (gen_on == false), P1-1 (heat pill vs rec badge), P1-2 (N3 chip in map), P1-3 (build chip avoids field_title)
	var dir_qafix := base.path_join("i77_fix2_qa")
	DirAccess.make_dir_recursive_absolute(dir_qafix)
	get_root().size = Vector2i(1280, 720)
	var gq = mount(dir_qafix)
	await process_frame
	await process_frame
	gq.session.submit("enable_field", ["F01"])
	gq._refresh()
	await process_frame
	await process_frame
	var ogq = gq.onboarding_guide
	ogq.sync(gq, gq._task_eval)
	await process_frame
	var ft_r: Rect2 = gq.field_title.get_global_rect() if (gq.field_title != null and gq.field_title.is_visible_in_tree()) else Rect2()
	check("I77-fix2 P1-3: Act2 open-build target chip avoids F01 field_title",
		ogq.step_id == "ACT2_OPEN_BUILD_G1" and ogq.target_chip_rect.size.x > 10.0 and (ft_r.size.x <= 1.0 or ogq.target_chip_rect.intersection(ft_r).get_area() < 1.0), true)

	# P1-1: G1 built + heat alert + C1 build -> heat_pill_rect & recommended_badge_rect zero overlap
	gq.session.submit("build", ["F01", "G1", 2, 2, 0])
	gq._refresh()
	ogq.sync(gq, gq._task_eval)
	ogq.advance_heat_timer(2.5)
	gq.input.begin_build("C1")
	gq._refresh()
	ogq.sync(gq, gq._task_eval)
	await process_frame
	ogq._update_geometry()
	check("I77-fix2 P1-1: heat_pill_rect & recommended_badge_rect both valid and non-overlapping",
		ogq.heat_pill_rect.size.x > 20.0 and ogq.recommended_badge_rect.size.x > 10.0 and ogq.heat_pill_rect.intersection(ogq.recommended_badge_rect).get_area() < 0.5, true)

	# P1-2: Multi-cell N3 at 125% zoom -> target_chip_rect strictly inside map & zero overlap with Inspector
	gq.session.submit("build", ["F01", "C1", 2, 3, 0])
	gq.session.submit("build", ["F01", "N1", 4, 2, 0])
	gq.session.submit("build", ["F01", "N2", 6, 2, 0])
	gq.input.begin_build("N3")
	gq._refresh()
	ogq.sync(gq, gq._task_eval)
	gq._zoom_btn(1)
	await process_frame
	ogq._update_geometry()
	var map_rq: Rect2 = gq.view.get_global_rect()
	var insp_rq: Rect2 = gq.inspector.get_global_rect()
	check("I77-fix2 P1-2: N3 zoom125 target chip inside map & zero overlap with Inspector",
		ogq.target_chip_rect.size.x > 10.0 and map_rq.grow(1.0).encloses(ogq.target_chip_rect) and ogq.target_chip_rect.intersection(insp_rq).get_area() < 0.5, true)

	# P0-2: Thermal-broken generator repaired with gen_on == false -> must NOT claim running/generating, must prompt manual switch on
	gq.session.world["onboarding"]["done"] = true
	gq.session.world["devices"][0]["status"] = "heat_broken"
	gq.session.world["devices"][0]["gen_on"] = false
	gq.session.world["devices"][0]["repair"] = null
	gq._refresh()
	ogq.sync(gq, gq._task_eval)
	gq.session.world["devices"][0]["repair"] = {"mode": "thermal", "started_t": 0, "done_t": 10}
	gq._refresh()
	ogq.sync(gq, gq._task_eval)
	gq.session.world["devices"][0]["status"] = "ok"
	gq.session.world["devices"][0]["repair"] = null
	gq.session.world["devices"][0]["gen_on"] = false
	gq._refresh()
	ogq.sync(gq, gq._task_eval)
	await process_frame
	var rec_txt: String = ogq.maint_body.text.replace("\n", "")
	check("I77-fix2 P0-2: repaired thermal gen with gen_on=false does NOT claim running/generating",
		ogq.maint_stage == "recovered" and not rec_txt.contains("已恢复正常运行并继续发电") and rec_txt.contains("关闭") and rec_txt.contains("手动"), true)
	gq.free()

	# I77-fix3 QA regression checks: Item 3 (same-tick price at phase shift), Item 4 (farewell -> devices unblocks), Item 6 (dual recovery + offline 11s recovery + persisted dismiss)
	var dir_f3 := base.path_join("i77_fix3_qa")
	DirAccess.make_dir_recursive_absolute(dir_f3)
	get_root().size = Vector2i(1280, 720)
	var gf3 = mount(dir_f3)
	await process_frame
	await process_frame
	gf3.session.submit("enable_field", ["F01"])
	gf3.session.submit("build", ["F01", "G1", 2, 2, 0])
	gf3.session.submit("build", ["F01", "C1", 2, 3, 0])
	gf3.session.submit("build", ["F01", "N1", 5, 2, 0])
	gf3.session.submit("build", ["F01", "N2", 7, 2, 0])
	gf3.session.submit("build", ["F01", "N3", 7, 4, 0])
	gf3.session.submit("build", ["F01", "N4", 5, 5, 0])
	gf3.session.submit("build", ["F01", "U1", 7, 6, 0])
	gf3._refresh()
	gf3.session.world["t"] = 180
	gf3._income_key = []
	gf3._income_view = {"ok": true, "latest_step": {"t": 179, "metrics": {"sold": "24000", "income_uC": "1200000", "price_mC": ["50", "60", "35"], "connected": true}}, "window60": {"n": 10, "totals": {"income_uC": "12000000"}}}
	gf3.overview.data["income"] = {"kind": "earning", "sold_mE": "24000", "current_uC": "1200000"}
	var inc180: Dictionary = gf3.onboarding_guide._build_income_explanation(gf3)
	var line180: String = str(inc180.get("line", ""))
	check("I77-fix3 Item3: t=180 uses settled 0.050 (NOT mixed 0.040=1.20)",
		line180.contains("24 电量/秒 × 成交电价 0.050 金/电 = 1.20 金/秒") and not line180.contains("0.040 金/电 = 1.20"), true)
	gf3.session.world["t"] = 360
	gf3._income_view = {"ok": true, "latest_step": {"t": 359, "metrics": {"sold": "24000", "income_uC": "960000", "price_mC": ["40", "75", "35"], "connected": true}}, "window60": {"n": 10, "totals": {"income_uC": "9600000"}}}
	gf3.overview.data["income"] = {"kind": "earning", "sold_mE": "24000", "current_uC": "960000"}
	var inc360: Dictionary = gf3.onboarding_guide._build_income_explanation(gf3)
	var line360: String = str(inc360.get("line", ""))
	check("I77-fix3 Item3: t=360 uses settled 0.040 (NOT mixed 0.030=0.96)",
		line360.contains("24 电量/秒 × 成交电价 0.040 金/电 = 0.96 金/秒") and not line360.contains("0.030 金/电 = 0.96"), true)

	gf3.session.world["t"] = 2
	gf3.session.world["rp_uRP"] = Dec.fmt(120 * 1000000)
	gf3.session.submit("research", ["T1-01"])
	gf3._refresh()
	gf3.onboarding_guide.sync(gf3, gf3._task_eval)
	await process_frame
	check("I77-fix3 Item4: enters ACT4_OPEN_TASKS before farewell", gf3.onboarding_guide.step_id, "ACT4_OPEN_TASKS")
	gf3.rail_tutorial_btn.pressed.emit()
	await process_frame
	gf3.tutorial_panel.task_rows["GOAL_TECH_2"]["track"].pressed.emit()
	await process_frame
	var f3_c: Vector2i = _pick_other_legal_cell(gf3, "R1", Vector2i(3, 2))
	gf3.session.submit("build", ["F01", "R1", f3_c.x, f3_c.y, 0])
	gf3._refresh()
	gf3.onboarding_guide.sync(gf3, gf3._task_eval)
	await process_frame
	check("I77-fix3 Item4: enters ACT4_FAREWELL", gf3.onboarding_guide.step_id, "ACT4_FAREWELL")
	gf3.onboarding_guide.farewell_upgrade_btn.pressed.emit()
	await process_frame
	await process_frame
	check("I77-fix3 Item4: farewell_upgrade_btn dismisses overlay & opens devices page",
		not gf3.onboarding_guide.active and not gf3.onboarding_guide.blocking and not gf3.onboarding_guide.visible and gf3.information.visible and gf3.information.page == "devices" and gf3.selected == 1, true)
	gf3.information.device_actions["upgrade"].pressed.emit()
	await process_frame
	check("I77-fix3 Item4: 288 C upgrade confirmation opens directly",
		gf3.confirm.visible and gf3.confirm.info.text.contains("288"), true)
	gf3.confirm.cancel_btn.pressed.emit()
	gf3.information.back.pressed.emit()
	await process_frame

	gf3.session.world["coins_uC"] = Dec.fmt(5000 * Dec.UC_PER_C)
	var r_b_f3: Dictionary = gf3.session.submit("build", ["F01", "G1", 3, 2, 0])
	check("I77-fix3 Item6a: second G1 built cleanly", r_b_f3.get("ok", false), true)
	var d_th_id: int = int(gf3.session.world["devices"][gf3.session.world["devices"].size() - 1]["id"])
	gf3.session.world["devices"][0]["status"] = "normal_expired"
	gf3.session.world["devices"][0]["life_ms"] = 0
	gf3.session.world["devices"][gf3.session.world["devices"].size() - 1]["status"] = "heat_broken"
	gf3.session.world["devices"][gf3.session.world["devices"].size() - 1]["gen_on"] = false
	gf3._refresh()
	gf3.onboarding_guide.sync(gf3, gf3._task_eval)
	check("I77-fix3 Item6a: dual fault prioritizes thermal broken device", gf3.onboarding_guide.maint_dev_id, d_th_id)
	gf3.session.submit("repair", [d_th_id, "heat_broken"])
	gf3._refresh()
	gf3.onboarding_guide.sync(gf3, gf3._task_eval)
	check("I77-fix3 Item6a: after repairing thermal device, alert shifts to #1", gf3.onboarding_guide.maint_dev_id, 1)
	gf3.session.submit("repair", [1, "normal_expired"])
	gf3._refresh()
	gf3.onboarding_guide.sync(gf3, gf3._task_eval)
	gf3.session.world["devices"][0]["status"] = "ok"
	gf3.session.world["devices"][0]["repair"] = null
	gf3._refresh()
	gf3.onboarding_guide.sync(gf3, gf3._task_eval)
	check("I77-fix3 Item6a: #1 recovery card shown first", gf3.onboarding_guide.maint_stage == "recovered" and gf3.onboarding_guide.maint_dev_id == 1, true)
	gf3.onboarding_guide.maint_dismiss_btn.pressed.emit()
	gf3.session.world["devices"][gf3.session.world["devices"].size() - 1]["status"] = "ok"
	gf3.session.world["devices"][gf3.session.world["devices"].size() - 1]["repair"] = null
	gf3.session.world["devices"][gf3.session.world["devices"].size() - 1]["gen_on"] = false
	gf3._refresh()
	gf3.onboarding_guide.sync(gf3, gf3._task_eval)
	check("I77-fix3 Item6a: thermal device still gets its own recovery card with restart button",
		gf3.onboarding_guide.maint_stage == "recovered" and gf3.onboarding_guide.maint_dev_id == d_th_id and gf3.onboarding_guide.maint_locate_btn.visible, true)
	gf3.onboarding_guide.maint_dismiss_btn.pressed.emit()

	# I77-fix4 Item6-1A: Healthy #1 manually OFF + thermal repair on #d_th_id -> offline 11s -> ONLY #d_th_id pops, NEVER #1
	gf3.onboarding_guide.reset_state()
	gf3.onboarding_guide._maint_dismissed_keys.clear()
	gf3.navigation_state["maint_dismissed"] = {}
	gf3.navigation_state["maint_pending"] = {}
	NavigationProgress.remember(gf3.session.store, gf3.navigation_state)
	gf3.session.world["devices"][0]["status"] = "ok"
	gf3.session.world["devices"][0]["life_ms"] = 60000
	gf3.session.world["devices"][0]["repair"] = null
	gf3.session.world["devices"][0]["gen_on"] = false
	gf3.session.world["devices"][gf3.session.world["devices"].size() - 1]["status"] = "heat_broken"
	gf3.session.world["devices"][gf3.session.world["devices"].size() - 1]["gen_on"] = false
	gf3.session.submit("repair", [d_th_id, "heat_broken"])
	var end_t_a: int = int(gf3.session.world["devices"][gf3.session.world["devices"].size() - 1]["repair"]["end_t"])
	gf3._refresh()
	gf3.onboarding_guide.sync(gf3, gf3._task_eval)
	# Simulate offline 11s completion + reload
	gf3.onboarding_guide.reset_state()
	gf3.navigation_state = NavigationProgress.restore(dir_f3)
	gf3.session.world["last_report"] = {"job": 77, "ticks": 11, "dropped_ticks": 0, "credit_ms": 11000, "trunc_ms": 0, "coins_uC": "0", "rp_uRP": "0", "repairs": 1, "heat_broken": 0, "first_aid": 0, "bankrupt": 0}
	gf3.session.world["devices"][gf3.session.world["devices"].size() - 1]["status"] = "ok"
	gf3.session.world["devices"][gf3.session.world["devices"].size() - 1]["repair"] = null
	gf3.session.world["devices"][gf3.session.world["devices"].size() - 1]["gen_on"] = false
	gf3._refresh()
	gf3.onboarding_guide.sync(gf3, gf3._task_eval)
	check("I77-fix4 Item6-1A: offline 11s ONLY notifies repaired #d_th_id (not healthy OFF #1)",
		gf3.onboarding_guide.maint_stage == "recovered" and gf3.onboarding_guide.maint_dev_id == d_th_id and not gf3.onboarding_guide.maint_title.text.contains("另有") and gf3.onboarding_guide.maint_locate_btn.visible, true)
	gf3.onboarding_guide.maint_dismiss_btn.pressed.emit()
	check("I77-fix4 Item6-1A: after dismissing #d_th_id, healthy OFF #1 is NEVER misreported",
		not gf3.onboarding_guide.maint_active and not bool(gf3.session.world["devices"][0]["gen_on"]), true)
	var nav_reloaded_a: Dictionary = NavigationProgress.restore(dir_f3)
	check("I77-fix4 Item6-1A: dismissed key persisted & maint_pending cleared",
		nav_reloaded_a.get("maint_dismissed", {}).has("%d:recovered:%d" % [d_th_id, end_t_a]) and not nav_reloaded_a.get("maint_pending", {}).has(d_th_id), true)

	# I77-fix4 Item6-1B: Swapped IDs — thermal repair on #1 + healthy #d_th_id manually OFF -> ONLY #1 pops, NEVER #d_th_id
	gf3.onboarding_guide.reset_state()
	gf3.onboarding_guide._maint_dismissed_keys.clear()
	gf3.navigation_state["maint_dismissed"] = {}
	gf3.navigation_state["maint_pending"] = {}
	NavigationProgress.remember(gf3.session.store, gf3.navigation_state)
	gf3.session.world["last_report"] = null
	gf3.session.world["devices"][0]["status"] = "heat_broken"
	gf3.session.world["devices"][0]["gen_on"] = false
	gf3.session.world["devices"][gf3.session.world["devices"].size() - 1]["status"] = "ok"
	gf3.session.world["devices"][gf3.session.world["devices"].size() - 1]["repair"] = null
	gf3.session.world["devices"][gf3.session.world["devices"].size() - 1]["gen_on"] = false
	gf3.session.submit("repair", [1, "heat_broken"])
	gf3._refresh()
	gf3.onboarding_guide.sync(gf3, gf3._task_eval)
	gf3.onboarding_guide.reset_state()
	gf3.navigation_state = NavigationProgress.restore(dir_f3)
	gf3.session.world["last_report"] = {"job": 78, "ticks": 11, "dropped_ticks": 0, "credit_ms": 11000, "trunc_ms": 0, "coins_uC": "0", "rp_uRP": "0", "repairs": 1, "heat_broken": 0, "first_aid": 0, "bankrupt": 0}
	gf3.session.world["devices"][0]["status"] = "ok"
	gf3.session.world["devices"][0]["repair"] = null
	gf3.session.world["devices"][0]["gen_on"] = false
	gf3._refresh()
	gf3.onboarding_guide.sync(gf3, gf3._task_eval)
	check("I77-fix4 Item6-1B: swapped IDs offline 11s ONLY notifies repaired #1 (not healthy OFF #d_th_id)",
		gf3.onboarding_guide.maint_stage == "recovered" and gf3.onboarding_guide.maint_dev_id == 1 and not gf3.onboarding_guide.maint_title.text.contains("另有"), true)
	gf3.onboarding_guide.maint_dismiss_btn.pressed.emit()
	check("I77-fix4 Item6-1B: after dismissing #1, healthy OFF #d_th_id is NEVER misreported",
		not gf3.onboarding_guide.maint_active and not bool(gf3.session.world["devices"][gf3.session.world["devices"].size() - 1]["gen_on"]), true)

	# I77-fix4 Item6-2: Dual-machine completion + 0 / 1 / 2 confirmed normal reload persistence
	gf3.onboarding_guide.reset_state()
	gf3.onboarding_guide._maint_dismissed_keys.clear()
	gf3.navigation_state["maint_dismissed"] = {}
	gf3.navigation_state["maint_pending"] = {}
	NavigationProgress.remember(gf3.session.store, gf3.navigation_state)
	gf3.session.world["last_report"] = null
	gf3.session.world["devices"][0]["status"] = "normal_expired"
	gf3.session.world["devices"][0]["life_ms"] = 0
	gf3.session.world["devices"][0]["gen_on"] = true
	gf3.session.world["devices"][gf3.session.world["devices"].size() - 1]["status"] = "heat_broken"
	gf3.session.world["devices"][gf3.session.world["devices"].size() - 1]["gen_on"] = false
	gf3.session.submit("repair", [d_th_id, "heat_broken"])
	gf3.session.submit("repair", [1, "normal_expired"])
	gf3._refresh()
	gf3.onboarding_guide.sync(gf3, gf3._task_eval)
	# Both finish
	gf3.session.world["devices"][0]["status"] = "ok"
	gf3.session.world["devices"][0]["repair"] = null
	gf3.session.world["devices"][gf3.session.world["devices"].size() - 1]["status"] = "ok"
	gf3.session.world["devices"][gf3.session.world["devices"].size() - 1]["repair"] = null
	gf3.session.world["devices"][gf3.session.world["devices"].size() - 1]["gen_on"] = false
	# Confirm 0 -> reload -> 2 pending recoveries preserved
	gf3.onboarding_guide.reset_state()
	gf3.navigation_state = NavigationProgress.restore(dir_f3)
	gf3._refresh()
	gf3.onboarding_guide.sync(gf3, gf3._task_eval)
	check("I77-fix4 Item6-2 (0 confirmed + reload): 2 pending recoveries preserved (#d_th_id first + 另有 1 台)",
		gf3.onboarding_guide.maint_stage == "recovered" and gf3.onboarding_guide.maint_dev_id == d_th_id and gf3.onboarding_guide.maint_title.text.contains("另有 1 台"), true)
	# Confirm 1 (#d_th_id) -> reload -> 1 pending recovery (#1 only, #d_th_id never re-pops)
	gf3.onboarding_guide.maint_dismiss_btn.pressed.emit()
	gf3.onboarding_guide.reset_state()
	gf3.navigation_state = NavigationProgress.restore(dir_f3)
	gf3._refresh()
	gf3.onboarding_guide.sync(gf3, gf3._task_eval)
	check("I77-fix4 Item6-2 (1 confirmed + reload): 1 pending recovery preserved (#1 only, no 另有)",
		gf3.onboarding_guide.maint_stage == "recovered" and gf3.onboarding_guide.maint_dev_id == 1 and not gf3.onboarding_guide.maint_title.text.contains("另有"), true)
	# Confirm 2 (#1) -> reload -> 0 pending recoveries
	gf3.onboarding_guide.maint_dismiss_btn.pressed.emit()
	gf3.onboarding_guide.reset_state()
	gf3.navigation_state = NavigationProgress.restore(dir_f3)
	gf3._refresh()
	gf3.onboarding_guide.sync(gf3, gf3._task_eval)
	check("I77-fix4 Item6-2 (2 confirmed + reload): 0 pending recoveries (neither re-pops)",
		not gf3.onboarding_guide.maint_active, true)
	gf3.free()

	# I77-fix5: Cross-version first open of legacy save (NO maint_pending in navigation-progress.txt)
	# 2 pairs (rep #1 / off #9, and rep #2 / off #1) x 2 branches (Branch A: first open after 11s offline; Branch B: open while repairing then 11s offline)
	var cat = Catalog.load_dir()["catalog"]
	var fix5_pairs: Array = [
		{"tag": "pair1_rep1_off9", "rep_id": 1, "off_id": 9, "two_gens_first": false},
		{"tag": "pair2_rep2_off1", "rep_id": 2, "off_id": 1, "two_gens_first": true},
	]
	for pr in fix5_pairs:
		var ptag: String = str(pr["tag"])
		var rep_id: int = int(pr["rep_id"])
		var off_id: int = int(pr["off_id"])
		var dir_leg := base.path_join("i77_fix5_" + ptag + "_legacy")
		DirAccess.make_dir_recursive_absolute(dir_leg)
		var w_leg := World.new_world(cat, wall_ms)
		w_leg = Commands.enable_field(cat, w_leg, "F01")["world"]
		w_leg["coins_uC"] = Dec.fmt(5000 * Dec.UC_PER_C)
		w_leg["rp_uRP"] = Dec.fmt(200 * 1000000)
		w_leg = Commands.build(cat, w_leg, "F01", "G1", 2, 2, 0)["world"] # #1 G1
		if bool(pr["two_gens_first"]):
			w_leg = Commands.build(cat, w_leg, "F01", "G1", 3, 2, 0)["world"] # #2 G1
			w_leg = Commands.build(cat, w_leg, "F01", "C1", 2, 3, 0)["world"] # #3 C1
			w_leg = Commands.build(cat, w_leg, "F01", "N1", 5, 2, 0)["world"] # #4 N1
			w_leg = Commands.build(cat, w_leg, "F01", "N2", 7, 2, 0)["world"] # #5 N2
			w_leg = Commands.build(cat, w_leg, "F01", "N3", 7, 4, 0)["world"] # #6 N3
			w_leg = Commands.build(cat, w_leg, "F01", "N4", 5, 5, 0)["world"] # #7 N4
			w_leg = Commands.build(cat, w_leg, "F01", "U1", 7, 6, 0)["world"] # #8 U1
		else:
			w_leg = Commands.build(cat, w_leg, "F01", "C1", 2, 3, 0)["world"] # #2 C1
			w_leg = Commands.build(cat, w_leg, "F01", "N1", 5, 2, 0)["world"] # #3 N1
			w_leg = Commands.build(cat, w_leg, "F01", "N2", 7, 2, 0)["world"] # #4 N2
			w_leg = Commands.build(cat, w_leg, "F01", "N3", 7, 4, 0)["world"] # #5 N3
			w_leg = Commands.build(cat, w_leg, "F01", "N4", 5, 5, 0)["world"] # #6 N4
			w_leg = Commands.build(cat, w_leg, "F01", "U1", 7, 6, 0)["world"] # #7 U1
			w_leg = Commands.build(cat, w_leg, "F01", "C1", 3, 3, 0)["world"] # #8 C1
			w_leg = Commands.build(cat, w_leg, "F01", "G1", 3, 2, 0)["world"] # #9 G1
		w_leg["onboarding"]["done"] = true
		var d_rep := World.device(w_leg, rep_id)
		d_rep["status"] = "heat_broken"
		d_rep["gen_on"] = false
		var d_off := World.device(w_leg, off_id)
		d_off["gen_on"] = false
		var r_prep := Commands.repair(cat, w_leg, rep_id, "heat_broken")
		check("I77-fix5 %s: legacy save thermal repair started (120 C)" % ptag, r_prep["ok"], true)
		w_leg = r_prep["world"]
		# Seed two identical copies (Branch A and Branch B) with legacy navigation-progress.txt (NO maint_pending)
		for br in ["A", "B"]:
			var bdir := base.path_join("i77_fix5_%s_br%s" % [ptag, br])
			DirAccess.make_dir_recursive_absolute(bdir)
			var st_b := WorldStore.new(cat, bdir)
			st_b.open()
			st_b.commit(w_leg.duplicate(true))
			st_b.close()
			var nf := FileAccess.open(bdir.path_join("navigation-progress.txt"), FileAccess.WRITE)
			nf.store_string("region\nbuild\nresearch\ndevices\nonboarding_started\nonboarding_done\ndevices_visited\n")
			nf.close()
		# Branch A: First open on new version AFTER 11s offline (NO prior maint_pending!)
		var base_wall := wall_ms
		var base_mono := mono_us
		wall_ms = base_wall + 11000
		mono_us = base_mono + 11000000
		var g_a = mount(base.path_join("i77_fix5_%s_brA" % ptag))
		await process_frame
		await process_frame
		g_a._refresh()
		g_a.onboarding_guide.sync(g_a, g_a._task_eval)
		var lr_a = g_a.session.world.get("last_report")
		check("I77-fix5 %s BrA: offline 11s report repairs==1" % ptag, typeof(lr_a) == TYPE_DICTIONARY and int(lr_a.get("repairs", 0)) == 1, true)
		check("I77-fix5 %s BrA: cross-version first open pops ONLY #%d (no 另有, restart btn visible)" % [ptag, rep_id],
			g_a.onboarding_guide.maint_stage == "recovered" and g_a.onboarding_guide.maint_dev_id == rep_id and not g_a.onboarding_guide.maint_title.text.contains("另有") and g_a.onboarding_guide.maint_locate_btn.visible and not bool(World.device(g_a.session.world, rep_id)["gen_on"]), true)
		g_a.onboarding_guide.maint_dismiss_btn.pressed.emit()
		check("I77-fix5 %s BrA: after dismiss, healthy OFF #%d NEVER misreported" % [ptag, off_id],
			not g_a.onboarding_guide.maint_active and not bool(World.device(g_a.session.world, off_id)["gen_on"]), true)
		g_a.free()
		# Branch B: Open on new version while repairing, then 11s offline, then reopen
		wall_ms = base_wall
		mono_us = base_mono
		var bdir_b := base.path_join("i77_fix5_%s_brB" % ptag)
		var g_b1 = mount(bdir_b)
		await process_frame
		await process_frame
		g_b1._refresh()
		g_b1.onboarding_guide.sync(g_b1, g_b1._task_eval)
		check("I77-fix5 %s BrB: first open sees #%d still repairing & persists maint_pending" % [ptag, rep_id],
			World.device(g_b1.session.world, rep_id)["repair"] != null and NavigationProgress.restore(bdir_b).get("maint_pending", {}).has(rep_id), true)
		g_b1.free()
		await process_frame
		wall_ms = base_wall + 11000
		mono_us = base_mono + 11000000
		var g_b2 = mount(bdir_b)
		await process_frame
		await process_frame
		g_b2._refresh()
		g_b2.onboarding_guide.sync(g_b2, g_b2._task_eval)
		check("I77-fix5 %s BrB: reopen after 11s pops ONLY #%d once (no 另有)" % [ptag, rep_id],
			g_b2.onboarding_guide.maint_stage == "recovered" and g_b2.onboarding_guide.maint_dev_id == rep_id and not g_b2.onboarding_guide.maint_title.text.contains("另有"), true)
		g_b2.onboarding_guide.maint_dismiss_btn.pressed.emit()
		check("I77-fix5 %s BrB: after dismiss, healthy OFF #%d NEVER misreported" % [ptag, off_id],
			not g_b2.onboarding_guide.maint_active and not bool(World.device(g_b2.session.world, off_id)["gen_on"]), true)
		g_b2.free()
		wall_ms = base_wall + 20000
		mono_us = base_mono + 20000000

	# Issue #77 Fix6: Item 6 Path 1 (4000s segmented recovery close-after-batch1-then-reopen) & Path 2 (write-fault -> retry) + Item 5 Skip Guide persistence
	var p1_dir := base.path_join("i77_fix6_path1_4000s")
	DirAccess.make_dir_recursive_absolute(p1_dir)
	var w_p1 := World.new_world(cat, wall_ms)
	w_p1 = Commands.enable_field(cat, w_p1, "F01")["world"]
	w_p1["coins_uC"] = Dec.fmt(5000 * Dec.UC_PER_C)
	w_p1["rp_uRP"] = Dec.fmt(200 * 1000000)
	w_p1["onboarding"]["done"] = true
	w_p1 = Commands.build(cat, w_p1, "F01", "G1", 2, 2, 0)["world"] # #1 G1
	w_p1 = Commands.build(cat, w_p1, "F01", "C1", 2, 3, 0)["world"] # #2 C1
	w_p1 = Commands.build(cat, w_p1, "F01", "N1", 5, 2, 0)["world"] # #3 N1
	w_p1 = Commands.build(cat, w_p1, "F01", "N2", 7, 2, 0)["world"] # #4 N2
	w_p1 = Commands.build(cat, w_p1, "F01", "N3", 7, 4, 0)["world"] # #5 N3
	w_p1 = Commands.build(cat, w_p1, "F01", "N4", 5, 5, 0)["world"] # #6 N4
	w_p1 = Commands.build(cat, w_p1, "F01", "U1", 7, 6, 0)["world"] # #7 U1
	w_p1 = Commands.build(cat, w_p1, "F01", "C1", 3, 3, 0)["world"] # #8 C1
	w_p1 = Commands.build(cat, w_p1, "F01", "G1", 3, 2, 0)["world"] # #9 G1
	var p1_off_id := 9
	World.device(w_p1, 1)["status"] = "heat_broken"
	World.device(w_p1, 1)["gen_on"] = false
	World.device(w_p1, p1_off_id)["gen_on"] = false
	var r_p1 := Commands.repair(cat, w_p1, 1, "heat_broken")
	check("I77-fix6 Path1: legacy Save A thermal repair started on #1", r_p1["ok"], true)
	w_p1 = r_p1["world"]
	var p1_start_t := int(w_p1["t"])
	var st_p1 := WorldStore.new(cat, p1_dir)
	st_p1.open()
	st_p1.commit(w_p1.duplicate(true))
	st_p1.close()
	var nf_p1 := FileAccess.open(p1_dir.path_join("navigation-progress.txt"), FileAccess.WRITE)
	nf_p1.store_string("region\nbuild\nresearch\ndevices\nonboarding_started\nonboarding_done\ndevices_visited\n")
	nf_p1.close()
	var p1_base_wall := wall_ms
	var p1_base_mono := mono_us
	wall_ms = p1_base_wall + 4000000
	mono_us = p1_base_mono + 4000000000
	var g_p1a = load("res://formal_main.tscn").instantiate()
	g_p1a.autostart = false
	g_p1a.session_hook = func(s):
		s.wall_clock = func(): return wall_ms
		s.mono_clock = func(): return mono_us
		s.budget_us = 1000
	root.add_child(g_p1a)
	g_p1a.boot(PackedStringArray(["--verification-dir=" + p1_dir]))
	g_p1a.set_process(false)
	var p1_guard := 0
	while int(g_p1a.session.world["t"]) < p1_start_t + 3600 and p1_guard < 4000:
		g_p1a.session.frame()
		p1_guard += 1
	check("I77-fix6 Path1: batch 1 (3600s) committed while still RECOVERING",
		g_p1a.session.state == "recovering" and g_p1a.session.world.get("catchup") != null and int(g_p1a.session.world["t"]) == p1_start_t + 3600, true)
	check("I77-fix6 Path1: maint_pending for #1 already persisted after batch 1 before close",
		NavigationProgress.restore(p1_dir).get("maint_pending", {}).has(1) and not NavigationProgress.restore(p1_dir).get("maint_pending", {}).has(p1_off_id), true)
	g_p1a.free()
	await process_frame
	var g_p1b = mount(p1_dir)
	g_p1b.session.budget_us = 2000000
	var p1b_guard := 0
	while g_p1b.session.state == "recovering" and p1b_guard < 200:
		g_p1b.session.frame()
		p1b_guard += 1
	await process_frame
	g_p1b._refresh()
	g_p1b.onboarding_guide.sync(g_p1b, g_p1b._task_eval)
	check("I77-fix6 Path1: reopen finishes 400s & pops ONLY #1 once (no 另有, locate btn visible)",
		g_p1b.session.state == "ready" and g_p1b.onboarding_guide.maint_stage == "recovered" and g_p1b.onboarding_guide.maint_dev_id == 1 and not g_p1b.onboarding_guide.maint_title.text.contains("另有") and g_p1b.onboarding_guide.maint_locate_btn.visible and not bool(World.device(g_p1b.session.world, 1)["gen_on"]), true)
	g_p1b.onboarding_guide.maint_dismiss_btn.pressed.emit()
	check("I77-fix6 Path1: after dismiss, healthy OFF #%d NEVER misreported" % p1_off_id,
		not g_p1b.onboarding_guide.maint_active and not bool(World.device(g_p1b.session.world, p1_off_id)["gen_on"]), true)
	g_p1b.free()
	await process_frame

	for p2_cfg in [{"tag": "SaveA", "rep_id": 1, "off_id": 9, "two_gens_first": false}, {"tag": "SaveB", "rep_id": 2, "off_id": 1, "two_gens_first": true}]:
		var p2_tag: String = p2_cfg["tag"]
		var p2_rep: int = int(p2_cfg["rep_id"])
		var p2_off: int = int(p2_cfg["off_id"])
		var p2_dir := base.path_join("i77_fix6_path2_" + p2_tag)
		DirAccess.make_dir_recursive_absolute(p2_dir)
		var w_p2 := World.new_world(cat, wall_ms)
		w_p2 = Commands.enable_field(cat, w_p2, "F01")["world"]
		w_p2["coins_uC"] = Dec.fmt(5000 * Dec.UC_PER_C)
		w_p2["rp_uRP"] = Dec.fmt(200 * 1000000)
		w_p2["onboarding"]["done"] = true
		w_p2 = Commands.build(cat, w_p2, "F01", "G1", 2, 2, 0)["world"] # #1
		if bool(p2_cfg["two_gens_first"]):
			w_p2 = Commands.build(cat, w_p2, "F01", "G1", 3, 2, 0)["world"] # #2
			w_p2 = Commands.build(cat, w_p2, "F01", "C1", 2, 3, 0)["world"]
			w_p2 = Commands.build(cat, w_p2, "F01", "N1", 5, 2, 0)["world"]
			w_p2 = Commands.build(cat, w_p2, "F01", "N2", 7, 2, 0)["world"]
			w_p2 = Commands.build(cat, w_p2, "F01", "N3", 7, 4, 0)["world"]
			w_p2 = Commands.build(cat, w_p2, "F01", "N4", 5, 5, 0)["world"]
			w_p2 = Commands.build(cat, w_p2, "F01", "U1", 7, 6, 0)["world"]
		else:
			w_p2 = Commands.build(cat, w_p2, "F01", "C1", 2, 3, 0)["world"]
			w_p2 = Commands.build(cat, w_p2, "F01", "N1", 5, 2, 0)["world"]
			w_p2 = Commands.build(cat, w_p2, "F01", "N2", 7, 2, 0)["world"]
			w_p2 = Commands.build(cat, w_p2, "F01", "N3", 7, 4, 0)["world"]
			w_p2 = Commands.build(cat, w_p2, "F01", "N4", 5, 5, 0)["world"]
			w_p2 = Commands.build(cat, w_p2, "F01", "U1", 7, 6, 0)["world"]
			w_p2 = Commands.build(cat, w_p2, "F01", "C1", 3, 3, 0)["world"]
			w_p2 = Commands.build(cat, w_p2, "F01", "G1", 3, 2, 0)["world"] # #9
		World.device(w_p2, p2_rep)["status"] = "heat_broken"
		World.device(w_p2, p2_rep)["gen_on"] = false
		World.device(w_p2, p2_off)["gen_on"] = false
		var r_p2 := Commands.repair(cat, w_p2, p2_rep, "heat_broken")
		w_p2 = r_p2["world"]
		var st_p2 := WorldStore.new(cat, p2_dir)
		st_p2.open()
		st_p2.commit(w_p2.duplicate(true))
		st_p2.close()
		var nf_p2 := FileAccess.open(p2_dir.path_join("navigation-progress.txt"), FileAccess.WRITE)
		nf_p2.store_string("region\nbuild\nresearch\ndevices\nonboarding_started\nonboarding_done\ndevices_visited\n")
		nf_p2.close()
		wall_ms += 11000
		mono_us += 11000000
		var g_p2 = load("res://formal_main.tscn").instantiate()
		g_p2.autostart = false
		g_p2.session_hook = func(s):
			s.wall_clock = func(): return wall_ms
			s.mono_clock = func(): return mono_us
			s.budget_us = 0
		root.add_child(g_p2)
		g_p2.boot(PackedStringArray(["--verification-dir=" + p2_dir]))
		g_p2.set_process(false)
		check("I77-fix6 Path2 %s: booted into RECOVERING before batch commit" % p2_tag,
			g_p2.session.state == "recovering" and g_p2.session.world.get("catchup") != null, true)
		g_p2.session.store.fault["write"] = true
		g_p2.session.budget_us = 2000000
		g_p2.session.frame()
		g_p2._refresh()
		g_p2.onboarding_guide.sync(g_p2, g_p2._task_eval)
		check("I77-fix6 Path2 %s: write fault halts session without premature popup" % p2_tag,
			g_p2.session.state == "halted" and not g_p2.onboarding_guide.maint_active, true)
		g_p2.session.store.fault["write"] = false
		var r_ret: Dictionary = g_p2.session.retry()
		await process_frame
		g_p2._refresh()
		g_p2.onboarding_guide.sync(g_p2, g_p2._task_eval)
		check("I77-fix6 Path2 %s: retry() succeeds & pops ONLY #%d once (no 另有, locate btn visible)" % [p2_tag, p2_rep],
			r_ret["ok"] and g_p2.session.state == "ready" and g_p2.onboarding_guide.maint_stage == "recovered" and g_p2.onboarding_guide.maint_dev_id == p2_rep and not g_p2.onboarding_guide.maint_title.text.contains("另有") and g_p2.onboarding_guide.maint_locate_btn.visible, true)
		g_p2.free()
		await process_frame
		var g_p2r = mount(p2_dir)
		await process_frame
		g_p2r._refresh()
		g_p2r.onboarding_guide.sync(g_p2r, g_p2r._task_eval)
		check("I77-fix6 Path2 %s: unread #%d survives reload without dismiss" % [p2_tag, p2_rep],
			g_p2r.onboarding_guide.maint_stage == "recovered" and g_p2r.onboarding_guide.maint_dev_id == p2_rep and not g_p2r.onboarding_guide.maint_title.text.contains("另有"), true)
		g_p2r.onboarding_guide.maint_dismiss_btn.pressed.emit()
		check("I77-fix6 Path2 %s: after dismiss, healthy OFF #%d NEVER misreported" % [p2_tag, p2_off],
			not g_p2r.onboarding_guide.maint_active and not bool(World.device(g_p2r.session.world, p2_off)["gen_on"]), true)
		g_p2r.free()
		await process_frame

	for sk_i in range(1, 4):
		var sk_dir := base.path_join("i77_fix6_skip_%d" % sk_i)
		var g_sk = mount(sk_dir)
		await process_frame
		check("I77-fix6 Item5 save%d: initial seq==1 and Act 1 active" % sk_i,
			g_sk.session.last_saved_seq == 1 and g_sk.onboarding_guide.active, true)
		g_sk._skip_guide()
		await process_frame
		check("I77-fix6 Item5 save%d: Skip Guide bumps seq>=2, shows 已保存, hides guide" % sk_i,
			g_sk.session.last_saved_seq >= 2 and g_sk.top_save.text == "已保存" and not g_sk.onboarding_guide.active and bool(g_sk.session.world.get("onboarding", {}).get("skipped", false)), true)
		g_sk.free()
		await process_frame
		var g_sk2 = mount(sk_dir)
		await process_frame
		g_sk2._refresh()
		check("I77-fix6 Item5 save%d: reload preserves skipped & never replays Act 1" % sk_i,
			g_sk2.session.last_saved_seq >= 2 and bool(g_sk2.session.world.get("onboarding", {}).get("skipped", false)) and not g_sk2.onboarding_guide.active, true)
		g_sk2.free()
		await process_frame

	var skf_dir := base.path_join("i77_fix6_skip_fault")
	var g_skf = mount(skf_dir)
	await process_frame
	g_skf.session.store.fault["write"] = true
	g_skf._skip_guide()
	await process_frame
	check("I77-fix6 Item5 fault: failed skip write does NOT claim saved or hide guide",
		g_skf.session.state == "halted" and g_skf.top_save.text == "保存失败" and not bool(g_skf.session.world.get("onboarding", {}).get("skipped", false)) and not bool(g_skf.navigation_state.get("guide_skipped", false)), true)
	g_skf.free()
	await process_frame

	# Issue #77 Fix7:
	# 1) Item 6 Sub-issue 2: 4000s offline branch -> confirm follow-up + manual restart #1 -> wait -> reload preserves #1 ON & dismissed
	var f7_4k_dir := base.path_join("i77_fix7_4000s_confirm_restart")
	DirAccess.make_dir_recursive_absolute(f7_4k_dir)
	var w_f7a := World.new_world(cat, wall_ms)
	w_f7a = Commands.enable_field(cat, w_f7a, "F01")["world"]
	w_f7a["coins_uC"] = Dec.fmt(5000 * Dec.UC_PER_C)
	w_f7a["rp_uRP"] = Dec.fmt(200 * 1000000)
	w_f7a["onboarding"]["done"] = true
	w_f7a = Commands.build(cat, w_f7a, "F01", "G1", 2, 2, 0)["world"]
	w_f7a = Commands.build(cat, w_f7a, "F01", "C1", 2, 3, 0)["world"]
	w_f7a = Commands.build(cat, w_f7a, "F01", "N1", 5, 2, 0)["world"]
	w_f7a = Commands.build(cat, w_f7a, "F01", "N2", 7, 2, 0)["world"]
	w_f7a = Commands.build(cat, w_f7a, "F01", "N3", 7, 4, 0)["world"]
	w_f7a = Commands.build(cat, w_f7a, "F01", "N4", 5, 5, 0)["world"]
	w_f7a = Commands.build(cat, w_f7a, "F01", "U1", 7, 6, 0)["world"]
	w_f7a = Commands.build(cat, w_f7a, "F01", "C1", 3, 3, 0)["world"]
	w_f7a = Commands.build(cat, w_f7a, "F01", "G1", 3, 2, 0)["world"]
	World.device(w_f7a, 1)["status"] = "heat_broken"
	World.device(w_f7a, 1)["gen_on"] = false
	World.device(w_f7a, 9)["gen_on"] = false
	w_f7a = Commands.repair(cat, w_f7a, 1, "heat_broken")["world"]
	var st_f7a := WorldStore.new(cat, f7_4k_dir)
	st_f7a.open()
	st_f7a.commit(w_f7a.duplicate(true))
	st_f7a.close()
	var nf_f7a := FileAccess.open(f7_4k_dir.path_join("navigation-progress.txt"), FileAccess.WRITE)
	nf_f7a.store_string("region\nbuild\nresearch\ndevices\nonboarding_started\nonboarding_done\ndevices_visited\n")
	nf_f7a.close()
	wall_ms += 4000000
	mono_us += 4000000000
	var g_f7a = mount(f7_4k_dir)
	g_f7a.session.budget_us = 2000000
	var f7a_guard := 0
	while g_f7a.session.state == "recovering" and f7a_guard < 200:
		g_f7a.session.frame()
		f7a_guard += 1
	await process_frame
	g_f7a._refresh()
	g_f7a.onboarding_guide.sync(g_f7a, g_f7a._task_eval)
	check("I77-fix7 4000s: initial recovered popup for #1 shown",
		g_f7a.onboarding_guide.maint_active and g_f7a.onboarding_guide.maint_dev_id == 1, true)
	g_f7a.onboarding_guide.maint_dismiss_btn.pressed.emit()
	var r_f7a_on: Dictionary = g_f7a.session.submit("gen_on", [1, true])
	check("I77-fix7 4000s: confirm + manual restart #1 ok",
		bool(r_f7a_on.get("ok", false)) and bool(World.device(g_f7a.session.world, 1)["gen_on"]), true)
	var f7a_saved_seq := int(g_f7a.session.last_saved_seq)
	g_f7a.free()
	await process_frame
	wall_ms += 15000
	mono_us += 15000000
	var g_f7a2 = mount(f7_4k_dir)
	await process_frame
	g_f7a2._refresh()
	g_f7a2.onboarding_guide.sync(g_f7a2, g_f7a2._task_eval)
	check("I77-fix7 4000s reload: keeps #1 ON, #9 OFF, dismissed card does NOT re-pop, seq >= saved",
		g_f7a2.session.last_saved_seq >= f7a_saved_seq and bool(World.device(g_f7a2.session.world, 1)["gen_on"]) and not bool(World.device(g_f7a2.session.world, 9)["gen_on"]) and not g_f7a2.onboarding_guide.maint_active, true)
	g_f7a2.free()
	await process_frame

	# 2) Item 6 Sub-issue 3: navigation-progress.txt temporarily unwritable while world-*.json succeeds -> dirty retry preserves unread #1 across reload
	var f7_ro_dir := base.path_join("i77_fix7_nav_temp_unwritable")
	DirAccess.make_dir_recursive_absolute(f7_ro_dir)
	var w_f7r := World.new_world(cat, wall_ms)
	w_f7r = Commands.enable_field(cat, w_f7r, "F01")["world"]
	w_f7r["coins_uC"] = Dec.fmt(5000 * Dec.UC_PER_C)
	w_f7r["rp_uRP"] = Dec.fmt(200 * 1000000)
	w_f7r["onboarding"]["done"] = true
	w_f7r = Commands.build(cat, w_f7r, "F01", "G1", 2, 2, 0)["world"]
	w_f7r = Commands.build(cat, w_f7r, "F01", "C1", 2, 3, 0)["world"]
	w_f7r = Commands.build(cat, w_f7r, "F01", "N1", 5, 2, 0)["world"]
	w_f7r = Commands.build(cat, w_f7r, "F01", "N2", 7, 2, 0)["world"]
	w_f7r = Commands.build(cat, w_f7r, "F01", "N3", 7, 4, 0)["world"]
	w_f7r = Commands.build(cat, w_f7r, "F01", "N4", 5, 5, 0)["world"]
	w_f7r = Commands.build(cat, w_f7r, "F01", "U1", 7, 6, 0)["world"]
	w_f7r = Commands.build(cat, w_f7r, "F01", "C1", 3, 3, 0)["world"]
	w_f7r = Commands.build(cat, w_f7r, "F01", "G1", 3, 2, 0)["world"]
	World.device(w_f7r, 1)["status"] = "heat_broken"
	World.device(w_f7r, 1)["gen_on"] = false
	World.device(w_f7r, 9)["gen_on"] = false
	w_f7r = Commands.repair(cat, w_f7r, 1, "heat_broken")["world"]
	var st_f7r := WorldStore.new(cat, f7_ro_dir)
	st_f7r.open()
	st_f7r.commit(w_f7r.duplicate(true))
	st_f7r.close()
	var nf_f7r := FileAccess.open(f7_ro_dir.path_join("navigation-progress.txt"), FileAccess.WRITE)
	nf_f7r.store_string("region\nbuild\nresearch\ndevices\nonboarding_started\nonboarding_done\ndevices_visited\n")
	nf_f7r.close()
	# Block navigation-progress.txt.pending writes by placing a directory with that name
	var block_dir := f7_ro_dir.path_join("navigation-progress.txt.pending")
	DirAccess.make_dir_absolute(block_dir)
	wall_ms += 11000
	mono_us += 11000000
	var g_f7r = mount(f7_ro_dir)
	await process_frame
	g_f7r._refresh()
	g_f7r.onboarding_guide.sync(g_f7r, g_f7r._task_eval)
	check("I77-fix7 NavDeny: world succeeded, #1 card shown, _nav_persist_dirty==true, top_save honest",
		g_f7r.session.state == "ready" and g_f7r.onboarding_guide.maint_active and g_f7r.onboarding_guide.maint_dev_id == 1 and g_f7r._nav_persist_dirty and g_f7r.top_save.text == "导航记录待重试保存…", true)
	# Restore writability
	DirAccess.remove_absolute(block_dir)
	g_f7r._refresh()
	check("I77-fix7 NavDeny: after writability restored, auto-retry flushes maint_pending for #1 & clears dirty flag",
		not g_f7r._nav_persist_dirty and g_f7r.top_save.text == "已保存" and NavigationProgress.restore(f7_ro_dir).get("maint_pending", {}).has(1), true)
	g_f7r.free()
	await process_frame
	var g_f7r2 = mount(f7_ro_dir)
	await process_frame
	g_f7r2._refresh()
	g_f7r2.onboarding_guide.sync(g_f7r2, g_f7r2._task_eval)
	check("I77-fix7 NavDeny reload: unread #1 card survives reload, #1 still OFF, #9 zero false alert",
		g_f7r2.onboarding_guide.maint_active and g_f7r2.onboarding_guide.maint_dev_id == 1 and not bool(World.device(g_f7r2.session.world, 1)["gen_on"]) and not bool(World.device(g_f7r2.session.world, 9)["gen_on"]), true)
	g_f7r2.onboarding_guide.maint_dismiss_btn.pressed.emit()
	check("I77-fix7 NavDeny dismiss: #9 healthy OFF zero false alert",
		not g_f7r2.onboarding_guide.maint_active and not bool(World.device(g_f7r2.session.world, 9)["gen_on"]), true)
	g_f7r2.free()
	await process_frame

	# ------------------------------------------------------------------
	# V0.1.1: #77 Teaching Handoff & Interaction Draft 02 Verification
	# ------------------------------------------------------------------
	check("V0.1.3: project config version is 0.1.3", str(ProjectSettings.get_setting("application/config/version", "")), "0.1.3")
	var dir_v11 := base.path_join("v011_handoff")
	DirAccess.make_dir_recursive_absolute(dir_v11)
	get_root().size = Vector2i(1280, 720)
	var gv = mount(dir_v11)
	await process_frame
	# H14 shows V0.1.1 without breaking BODY_COPY["H14"]
	gv.open_help("H14")
	await process_frame
	check("V0.1.3: H14 displays V0.1.3 once and keeps H14 body prefix",
		gv.help_panel.body.text.count("当前版本：V0.1.3。") == 1 and gv.help_panel.body.text.count("V0.1.") == 1 and gv.help_panel.body.text.begins_with(gv.help_panel.BODIES["H14"].substr(0, 12)), true)
	gv.help_panel.close()
	await process_frame
	# Card moves when target switches regions (left rail -> region card)
	var pos_rail: Vector2 = gv.onboarding_guide.radio_card.position
	gv.information_buttons["region"].pressed.emit()
	await process_frame
	gv.onboarding_guide._update_geometry()
	var pos_region: Vector2 = gv.onboarding_guide.radio_card.position
	check("V0.1.1 Draft02: card moves when target switches from left rail to region card", pos_rail.distance_to(pos_region) > 40.0, true)
	gv.session.submit("enable_field", ["F01"])
	gv.information.back.pressed.emit()
	for b in [["F01", "G1", 2, 2, 0], ["F01", "C1", 3, 2, 0], ["F01", "N1", 5, 2, 0], ["F01", "N2", 7, 2, 0], ["F01", "N3", 7, 4, 0], ["F01", "N4", 5, 5, 0], ["F01", "U1", 7, 6, 0]]:
		gv.session.submit("build", b)
	for _t in range(2):
		wall_ms += 1000
		mono_us += 1000000
		gv.session.frame()
	gv._refresh()
	await process_frame
	# First actual power sale points out left-side 任务 entrance & collapsible extra_label
	check("V0.1.1: first sale ACT4_OPEN_RESEARCH points out 任务 entrance",
		gv.onboarding_guide.step_id == "ACT4_OPEN_RESEARCH" and gv.onboarding_guide._raw_body_text.contains("任务"), true)
	check("V0.1.1 Draft02: long explanation collapsed by default and expands on click",
		gv.onboarding_guide.detail_toggle_btn.visible and not gv.onboarding_guide.extra_label.visible, true)
	gv.onboarding_guide.detail_toggle_btn.pressed.emit()
	await process_frame
	check("V0.1.1 Draft02: detail_toggle_btn expands extra_label", gv.onboarding_guide.extra_label.visible, true)
	# Research T1-01 -> ACT4_OPEN_TASKS -> reopen persists ACT4_OPEN_TASKS
	gv.session.submit("research", ["T1-01"])
	gv._refresh()
	await process_frame
	check("V0.1.1: after T1-01 enters ACT4_OPEN_TASKS & collapses detail on step change",
		gv.onboarding_guide.step_id == "ACT4_OPEN_TASKS" and not gv.onboarding_guide.extra_label.visible, true)
	gv.free()
	await process_frame
	gv = mount(dir_v11)
	await process_frame
	check("V0.1.1 reopen: resumes cleanly at ACT4_OPEN_TASKS", gv.onboarding_guide.step_id, "ACT4_OPEN_TASKS")
	# Geometry hard assertions #1: ACT4_OPEN_TASKS across 1280x720, 1707x1230, 1920x1080
	for rsz in [Vector2i(1280, 720), Vector2i(1707, 1230), Vector2i(1920, 1080)]:
		get_root().size = rsz
		await process_frame
		await process_frame
		gv.onboarding_guide._update_geometry()
		var rcr: Rect2 = gv.onboarding_guide.radio_card.get_rect()
		var rvpr := Rect2(Vector2.ZERO, Vector2(rsz.x, rsz.y))
		var rrail: Rect2 = gv.nav_rail.get_global_rect()
		var rinsp: Rect2 = gv.inspector.get_global_rect() if (gv.inspector != null and gv.inspector.is_visible_in_tree()) else Rect2()
		var rsb: Rect2 = (gv.get_node_or_null("Root/StatusBar") as Control).get_global_rect()
		var rtb: Rect2 = (gv.get_node_or_null("Root/TopBar") as Control).get_global_rect()
		var rbtn: Rect2 = gv.rail_tutorial_btn.get_global_rect()
		var rchip: Rect2 = gv.onboarding_guide.target_chip_rect
		var chip_dy: float = absf(rchip.get_center().y - rbtn.get_center().y)
		var chip_dist: float = rchip.get_center().distance_to(rbtn.get_center())
		check("V0.1.1 %dx%d: ACT4_OPEN_TASKS card clears TopBar/StatusBar/LeftRail/Inspector" % [rsz.x, rsz.y],
			rvpr.encloses(rcr) and not rcr.intersects(rsb) and not rcr.intersects(rtb) and rcr.intersection(rrail).get_area() < 1.0 and rcr.intersection(rinsp).get_area() < 1.0, true)
		check("V0.1.1 %dx%d: ACT4_OPEN_TASKS target_chip tightly adjacent to rail_tutorial_btn & zero overlap" % [rsz.x, rsz.y],
			rchip.size.x > 10.0 and rvpr.encloses(rchip) and chip_dy < 56.0 and chip_dist < 160.0 and rchip.intersection(rbtn).get_area() < 1.0 and rchip.intersection(rcr).get_area() < 1.0, true)
	get_root().size = Vector2i(1280, 720)
	await process_frame

	# Open 任务 -> verify live progress & gap -> Geometry hard assertions #2: ACT4_PICK_GOAL
	gv.rail_tutorial_btn.pressed.emit()
	await process_frame
	var prog_coins: String = gv.tutorial_panel.task_rows["GOAL_COINS_3000"]["progress"].text
	check("V0.1.1: task panel shows real live progress & gap", prog_coins.contains("/ 3000") and prog_coins.contains("还差"), true)
	check("V0.1.1: opening task panel enters ACT4_PICK_GOAL", gv.onboarding_guide.step_id, "ACT4_PICK_GOAL")
	for rsz in [Vector2i(1280, 720), Vector2i(1707, 1230), Vector2i(1920, 1080)]:
		get_root().size = rsz
		await process_frame
		await process_frame
		gv.tutorial_panel._fit()
		await process_frame
		gv.onboarding_guide._update_geometry()
		var rcr: Rect2 = gv.onboarding_guide.radio_card.get_rect()
		var rvpr := Rect2(Vector2.ZERO, Vector2(rsz.x, rsz.y))
		var rtut: Rect2 = gv.tutorial_panel.box.get_global_rect()
		var rsb: Rect2 = (gv.get_node_or_null("Root/StatusBar") as Control).get_global_rect()
		var rtb: Rect2 = (gv.get_node_or_null("Root/TopBar") as Control).get_global_rect()
		var rchip: Rect2 = gv.onboarding_guide.target_chip_rect
		var rclose: Rect2 = gv.tutorial_panel.close_btn.get_global_rect()
		var rtgt: Control = gv.onboarding_guide.target_control
		var chip_clean := rchip.size.x > 10.0 and rvpr.encloses(rchip) and rchip.intersection(rcr).get_area() < 1.0 and rchip.intersection(rclose).get_area() < 1.0
		if rtgt != null:
			chip_clean = chip_clean and rchip.intersection(rtgt.get_global_rect()).get_area() < 1.0
		for gid in gv.tutorial_panel.task_rows:
			var rd: Dictionary = gv.tutorial_panel.task_rows[gid]
			var stc: Control = rd.get("state") as Control
			if stc != null and stc.is_visible_in_tree() and rchip.intersection(stc.get_global_rect()).get_area() >= 1.0:
				chip_clean = false
			var pc: Control = rd.get("panel") as Control
			var tc: Control = rd.get("track") as Control
			if pc != null and pc.is_visible_in_tree() and tc != rtgt and rchip.intersection(pc.get_global_rect()).get_area() >= 1.0:
				chip_clean = false
		check("V0.1.1 %dx%d: ACT4_PICK_GOAL zero overlap between radio_card & tutorial_panel.box" % [rsz.x, rsz.y],
			rvpr.encloses(rcr) and not rcr.intersects(rsb) and not rcr.intersects(rtb) and rcr.intersection(rtut).get_area() < 1.0, true)
		check("V0.1.1 %dx%d: ACT4_PICK_GOAL target_chip clears other goal rows, status labels & close_btn" % [rsz.x, rsz.y], chip_clean, true)
	get_root().size = Vector2i(1280, 720)
	await process_frame

	gv.tutorial_panel.task_rows["GOAL_COINS_3000"]["track"].pressed.emit()
	await process_frame
	check("V0.1.1: tracking GOAL_COINS_3000 enters ACT4_HANDOFF_ACTION", gv.onboarding_guide.step_id, "ACT4_HANDOFF_ACTION")
	# Close task window -> Geometry hard assertions #3: ACT4_HANDOFF_ACTION on map (highlighting nav_build_btn)
	gv.tutorial_panel.close()
	await process_frame
	for rsz in [Vector2i(1280, 720), Vector2i(1707, 1230), Vector2i(1920, 1080)]:
		get_root().size = rsz
		await process_frame
		await process_frame
		gv.onboarding_guide._update_geometry()
		var rcr: Rect2 = gv.onboarding_guide.radio_card.get_rect()
		var rvpr := Rect2(Vector2.ZERO, Vector2(rsz.x, rsz.y))
		var rrail: Rect2 = gv.nav_rail.get_global_rect()
		var rinsp: Rect2 = gv.inspector.get_global_rect() if (gv.inspector != null and gv.inspector.is_visible_in_tree()) else Rect2()
		var rsb: Rect2 = (gv.get_node_or_null("Root/StatusBar") as Control).get_global_rect()
		var rtb: Rect2 = (gv.get_node_or_null("Root/TopBar") as Control).get_global_rect()
		check("V0.1.1 %dx%d: ACT4_HANDOFF_ACTION card enclosed & clears TopBar/StatusBar/LeftRail/Inspector" % [rsz.x, rsz.y],
			rvpr.encloses(rcr) and not rcr.intersects(rsb) and not rcr.intersects(rtb) and rcr.intersection(rrail).get_area() < 1.0 and rcr.intersection(rinsp).get_area() < 1.0, true)
	get_root().size = Vector2i(1280, 720)
	await process_frame
	# Reopen mid-handoff with +120s offline return (settle offline frames cleanly)
	gv.free()
	await process_frame
	wall_ms += 120000
	mono_us += 120000000
	gv = mount(dir_v11)
	await process_frame
	var _r_guard := 0
	while gv.session.state != "ready" and _r_guard < 30:
		gv.session.frame()
		_r_guard += 1
	gv._refresh()
	await process_frame
	if gv.recovery_results.visible:
		check("V0.1.1 offline return: onboarding hidden while recovery_results open", not gv.onboarding_guide.visible, true)
		gv.recovery_results.close()
		await process_frame
	check("V0.1.1 offline/reopen: resumes ACT4_HANDOFF_ACTION with tracked_goal intact",
		gv.onboarding_guide.visible and gv.onboarding_guide.step_id == "ACT4_HANDOFF_ACTION" and gv.navigation_state.get("tracked_goal", "") == "GOAL_COINS_3000", true)
	# Skip during handoff cleanly dismisses & persists
	gv.onboarding_guide.skip_btn.pressed.emit()
	await process_frame
	check("V0.1.1 skip: dismisses onboarding during handoff", not gv.onboarding_guide.visible and not gv.onboarding_guide.active, true)
	gv.free()
	await process_frame
	gv = mount(dir_v11)
	await process_frame
	check("V0.1.1 skip reload: stays dismissed", not gv.onboarding_guide.visible, true)
	gv.free()
	await process_frame

	# Legacy save: onboarding does not hijack, but task panel still shows live progress & tracking
	var dir_v11_leg := base.path_join("v011_legacy")
	DirAccess.make_dir_recursive_absolute(dir_v11_leg)
	var st_leg := WorldStore.new(cat, dir_v11_leg)
	st_leg.open()
	var w_leg := World.new_world(cat, wall_ms)
	w_leg["fields"][0]["enabled"] = true
	w_leg["t"] = 400
	w_leg.erase("onboarding")
	st_leg.commit(w_leg)
	st_leg.close()
	var gl = mount(dir_v11_leg)
	await process_frame
	check("V0.1.1 legacy: onboarding does not hijack legacy save", not gl.onboarding_guide.active and not gl.onboarding_guide.visible, true)
	gl.rail_tutorial_btn.pressed.emit()
	await process_frame
	gl.tutorial_panel.show_goals_tab()
	check("V0.1.1 legacy: task panel goals show live progress & track button",
		gl.tutorial_panel.task_rows["GOAL_DEVICES_5"]["progress"].text.contains("0 / 5") and gl.tutorial_panel.task_rows["GOAL_DEVICES_5"]["track"].visible, true)
	gl.free()
	await process_frame

	# V0.1.1 Regression A: ACT4_OPEN_RESEARCH highlight strictly aligns with research button (never build) across 3 resolutions
	var dir_v11_res := base.path_join("v011_research_align")
	DirAccess.make_dir_recursive_absolute(dir_v11_res)
	var gr = mount(dir_v11_res)
	await process_frame
	gr.session.submit("enable_field", ["F01"])
	var _r_cells := {
		"G1": Vector2i(3, 4), "C1": Vector2i(4, 4), "N1": Vector2i(5, 4),
		"N2": Vector2i(6, 4), "N3": Vector2i(7, 4), "N4": Vector2i(8, 4), "U1": Vector2i(9, 4)
	}
	for rk in ["G1", "C1", "N1", "N2", "N3", "N4", "U1"]:
		var rc: Vector2i = _r_cells[rk]
		if not Commands.placement_reasons(gr.session.cat, gr.session.world, "F01", rk, rc.x, rc.y, 0, 0).is_empty():
			rc = _pick_other_legal_cell(gr, rk, Vector2i(-1, -1))
		gr.session.submit("build", ["F01", rk, rc.x, rc.y, 0, 0])
	gr._refresh()
	await process_frame
	# Advance until first sale flips research button visible (false -> true)
	var _sale_guard := 0
	while not gr._task_eval.get("has_sold", false) and _sale_guard < 15:
		wall_ms += 1000
		mono_us += 1000000
		gr.session.frame()
		gr._refresh()
		_sale_guard += 1
	check("V0.1.1 ACT4_OPEN_RESEARCH reached on first sale", gr.onboarding_guide.step_id, "ACT4_OPEN_RESEARCH")
	for rsz in [Vector2i(1280, 720), Vector2i(1707, 1230), Vector2i(1920, 1080)]:
		get_root().size = rsz
		await process_frame
		await process_frame
		var btn_res: Control = gr.information_buttons["research"]
		var btn_bld: Control = gr.nav_build_btn
		var rr_res: Rect2 = btn_res.get_global_rect()
		var rr_bld: Rect2 = btn_bld.get_global_rect()
		var hr_res: Rect2 = gr.onboarding_guide.hole_rect
		var cr_res: Rect2 = gr.onboarding_guide.target_chip_rect
		var aligned_res: bool = hr_res.get_center().distance_to(rr_res.get_center()) < 2.0 and hr_res.get_center().distance_to(rr_bld.get_center()) > 50.0
		var chip_near_res: bool = absf(cr_res.get_center().y - rr_res.get_center().y) < 40.0 and absf(cr_res.get_center().y - rr_bld.get_center().y) > 50.0
		check("V0.1.1 %dx%d: ACT4_OPEN_RESEARCH hole & chip align with research (not build)" % [rsz.x, rsz.y],
			gr.onboarding_guide.target_control == btn_res and aligned_res and chip_near_res, true)
	get_root().size = Vector2i(1280, 720)
	await process_frame

	# V0.1.1 Regression B: Real mouse click on tutorial_panel.close_btn never clicks through to underlying E2 fog across 3 resolutions
	gr.session.submit("research", ["T1-01"])
	gr._refresh()
	await process_frame
	for rsz in [Vector2i(1280, 720), Vector2i(1707, 1230), Vector2i(1920, 1080)]:
		get_root().size = rsz
		await process_frame
		await process_frame
		gr.rail_tutorial_btn.pressed.emit()
		await process_frame
		await process_frame
		var c_rect: Rect2 = gr.tutorial_panel.close_btn.get_global_rect()
		var click_pt: Vector2 = c_rect.position + Vector2(1.0, 1.0)
		var ev_d := InputEventMouseButton.new()
		ev_d.button_index = MOUSE_BUTTON_LEFT
		ev_d.pressed = true
		ev_d.position = click_pt
		ev_d.global_position = click_pt
		get_root().push_input(ev_d)
		await process_frame
		var ev_u := InputEventMouseButton.new()
		ev_u.button_index = MOUSE_BUTTON_LEFT
		ev_u.pressed = false
		ev_u.position = click_pt
		ev_u.global_position = click_pt
		get_root().push_input(ev_u)
		await process_frame
		# Also verify a stray fog click on F01-E2 immediately after close is blocked by close-click guard
		gr._on_fog_click("F01-E2")
		await process_frame
		check("V0.1.1 %dx%d: clicking tutorial close_btn never triggers E2 expansion dialog" % [rsz.x, rsz.y],
			not gr.tutorial_panel.visible and not gr.dialog.visible, true)
	get_root().size = Vector2i(1280, 720)
	await process_frame

	# V0.1.1 Regression C: Passive power sale & offline catch-up crossing 3000 C grant +300 C reward normally
	# while keeping handoff_done == false (never entering ACT4_FAREWELL until a real management action runs)
	gr.rail_tutorial_btn.pressed.emit()
	await process_frame
	gr.tutorial_panel.show_goals_tab()
	gr.tutorial_panel.task_rows["GOAL_COINS_3000"]["track"].pressed.emit()
	await process_frame
	check("V0.1.1 passive3k setup: tracking GOAL_COINS_3000 with handoff_done=false",
		gr.navigation_state.get("tracked_goal", "") == "GOAL_COINS_3000" and not bool(gr.navigation_state.get("handoff_done", false)), true)
	# Set world coins to 2999 C in save & reopen to test passive sale crossing 3000 C
	var dir_v11_p3k_off := base.path_join("v011_offline3k")
	var w_p3k: Dictionary = gr.session.world.duplicate(true)
	gr.free()
	await process_frame
	var st_p3k := WorldStore.new(cat, dir_v11_res)
	st_p3k.open()
	w_p3k["coins_uC"] = str(2999 * Dec.UC_PER_C)
	st_p3k.commit(w_p3k)
	st_p3k.close()
	_copy_save_dir(dir_v11_res, dir_v11_p3k_off, true)
	# C1: Live passive sale crossing 3000 C
	var gp = mount(dir_v11_res)
	await process_frame
	var _p3k_guard := 0
	while not ("GOAL_COINS_3000" in gp.session.world.get("claimed_rewards", [])) and _p3k_guard < 30:
		wall_ms += 1000
		mono_us += 1000000
		gp.session.frame()
		gp._refresh()
		_p3k_guard += 1
	await process_frame
	check("V0.1.1 passive sale >3000C: reward +300C claimed normally",
		"GOAL_COINS_3000" in gp.session.world.get("claimed_rewards", []) and int(World.coins_uC(gp.session.world) / Dec.UC_PER_C) >= 3300, true)
	check("V0.1.1 passive sale >3000C: handoff_done stays false & does not enter ACT4_FAREWELL",
		not bool(gp.navigation_state.get("handoff_done", false)) and gp.onboarding_guide.step_id != "ACT4_FAREWELL", true)
	gp.free()
	await process_frame
	# C2: Offline catch-up crossing 3000 C (cold reopen) -> still handoff_done=false -> real build -> ACT4_FAREWELL
	wall_ms += 180000
	mono_us += 180000000
	var goff = mount(dir_v11_p3k_off)
	await process_frame
	var _off3k_guard := 0
	while goff.session.state != "ready" and _off3k_guard < 30:
		goff.session.frame()
		_off3k_guard += 1
	goff._refresh()
	await process_frame
	if goff.recovery_results.visible:
		goff.recovery_results.close()
		await process_frame
	check("V0.1.1 offline >3000C: reward +300C claimed normally",
		"GOAL_COINS_3000" in goff.session.world.get("claimed_rewards", []) and int(World.coins_uC(goff.session.world) / Dec.UC_PER_C) >= 3300, true)
	check("V0.1.1 offline >3000C: handoff_done stays false & does not enter ACT4_FAREWELL",
		not bool(goff.navigation_state.get("handoff_done", false)) and goff.onboarding_guide.step_id != "ACT4_FAREWELL", true)
	var real_cell: Vector2i = _pick_other_legal_cell(goff, "G1", Vector2i(-1, -1))
	goff.session.submit("build", ["F01", "G1", real_cell.x, real_cell.y, 0, 0])
	goff._refresh()
	await process_frame
	check("V0.1.1 after real build: handoff_done becomes true & enters ACT4_FAREWELL",
		bool(goff.navigation_state.get("handoff_done", false)) and goff.onboarding_guide.step_id == "ACT4_FAREWELL", true)
	goff.free()
	await process_frame

	# V0.1.1 EF-8148944294 Regression: Untracked close vs tracked GOAL_COINS_3000 close across 3 resolutions
	for rsz in [Vector2i(1280, 720), Vector2i(1707, 1230), Vector2i(1920, 1080)]:
		var dir_cmp := base.path_join("v011_ef8148_%dx%d" % [rsz.x, rsz.y])
		DirAccess.make_dir_recursive_absolute(dir_cmp)
		var gcf = mount(dir_cmp)
		get_root().size = rsz
		await process_frame
		await process_frame
		gcf.session.submit("enable_field", ["F01"])
		for gk in ["G1", "C1", "N1", "N2", "N3", "N4", "U1"]:
			var gcell := _pick_other_legal_cell(gcf, gk, Vector2i(-1, -1))
			gcf.session.submit("build", ["F01", gk, gcell.x, gcell.y, 0, 0])
		gcf._refresh()
		await process_frame
		var _sg := 0
		while not gcf._task_eval.get("has_sold", false) and _sg < 15:
			wall_ms += 1000
			mono_us += 1000000
			gcf.session.frame()
			gcf._refresh()
			_sg += 1
		gcf.session.submit("research", ["T1-01"])
		gcf._refresh()
		await process_frame
		await process_frame
		# Path 1: open task panel -> do NOT track -> click close (press+release)
		gcf.rail_tutorial_btn.pressed.emit()
		await process_frame
		await process_frame
		var close_rect: Rect2 = gcf.tutorial_panel.close_btn.get_global_rect()
		var close_pt: Vector2 = close_rect.get_center()
		var c_dn := InputEventMouseButton.new()
		c_dn.button_index = MOUSE_BUTTON_LEFT
		c_dn.pressed = true
		c_dn.position = close_pt
		c_dn.global_position = close_pt
		get_root().push_input(c_dn)
		var p1_press_ok: bool = not gcf.dialog.visible and not gcf.layout_dlg.visible
		await process_frame
		var c_up := InputEventMouseButton.new()
		c_up.button_index = MOUSE_BUTTON_LEFT
		c_up.pressed = false
		c_up.position = close_pt
		c_up.global_position = close_pt
		get_root().push_input(c_up)
		await process_frame
		check("V0.1.1 %dx%d EF8148 untracked close: no dialog/layout_dlg & handoff_done=false" % [rsz.x, rsz.y],
			p1_press_ok and not gcf.tutorial_panel.visible and not gcf.dialog.visible and not gcf.layout_dlg.visible and not bool(gcf.navigation_state.get("handoff_done", false)) and gcf.onboarding_guide.step_id != "ACT4_FAREWELL", true)
		# Path 2: reopen task panel -> track GOAL_COINS_3000 (press+release) -> stray click at former close_pt -> verify zero E2 popup
		gcf.rail_tutorial_btn.pressed.emit()
		await process_frame
		await process_frame
		gcf.tutorial_panel.show_goals_tab()
		await process_frame
		var tb_btn: Button = gcf.tutorial_panel.task_rows["GOAL_COINS_3000"]["track"]
		var tb_pt: Vector2 = tb_btn.get_global_rect().get_center()
		var t_dn := InputEventMouseButton.new()
		t_dn.button_index = MOUSE_BUTTON_LEFT
		t_dn.pressed = true
		t_dn.position = tb_pt
		t_dn.global_position = tb_pt
		get_root().push_input(t_dn)
		await process_frame
		var t_up := InputEventMouseButton.new()
		t_up.button_index = MOUSE_BUTTON_LEFT
		t_up.pressed = false
		t_up.position = tb_pt
		t_up.global_position = tb_pt
		get_root().push_input(t_up)
		await process_frame
		# Stray click on former close button position right after auto-close (over E2 at 1280x720)
		var s_dn := InputEventMouseButton.new()
		s_dn.button_index = MOUSE_BUTTON_LEFT
		s_dn.pressed = true
		s_dn.position = close_pt
		s_dn.global_position = close_pt
		get_root().push_input(s_dn)
		await process_frame
		var s_up := InputEventMouseButton.new()
		s_up.button_index = MOUSE_BUTTON_LEFT
		s_up.pressed = false
		s_up.position = close_pt
		s_up.global_position = close_pt
		get_root().push_input(s_up)
		await process_frame
		check("V0.1.1 %dx%d EF8148 tracked GOAL_COINS_3000 + stray close_pt: no dialog/layout_dlg & stays ACT4_HANDOFF_ACTION" % [rsz.x, rsz.y],
			not gcf.tutorial_panel.visible and not gcf.dialog.visible and not gcf.layout_dlg.visible and not bool(gcf.navigation_state.get("handoff_done", false)) and gcf.onboarding_guide.step_id == "ACT4_HANDOFF_ACTION", true)
		# Build real G1 -> verify SAME FRAME handoff_done=true AND step_id=ACT4_FAREWELL (even while modal guard is checked)
		var bcell := _pick_other_legal_cell(gcf, "G1", Vector2i(-1, -1))
		gcf.session.submit("build", ["F01", "G1", bcell.x, bcell.y, 0, 0])
		gcf._refresh()
		var same_frame_ok: bool = bool(gcf.navigation_state.get("handoff_done", false)) and gcf.onboarding_guide.step_id == "ACT4_FAREWELL"
		await process_frame
		await process_frame
		check("V0.1.1 %dx%d EF8148 after real G1 build: same-frame ACT4_FAREWELL & no dialog/layout_dlg" % [rsz.x, rsz.y],
			same_frame_ok and gcf.onboarding_guide.step_id == "ACT4_FAREWELL" and not gcf.dialog.visible and not gcf.layout_dlg.visible, true)
		gcf.free()
		await process_frame
	get_root().size = Vector2i(1280, 720)
	await process_frame

	print("ONBOARDING_REDESIGN failures=%d" % failures)
	quit(1 if failures > 0 else 0)
