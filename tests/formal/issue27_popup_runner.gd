extends SceneTree
## Issue #27 (V0.1.2) dedicated self-test runner:
## - Any built building -> single floating near-device DevicePopup while right OverviewPanel stays live
## - Lao Chen「定位并去确认维修」direct jump to repair confirm (including when already selected)
## - Accounting & state-change guards (locate/cancel 0 charge, rapid-click single charge, shortfall,
##   already repairing / already healthy / sold)
## - Narrow screen, multi-resolution, zoom, and cross-field jump

const Main = preload("res://src/formal/formal_main.gd")
const World = preload("res://src/formal/model/world.gd")
const Commands = preload("res://src/formal/model/commands.gd")
const Dec = preload("res://src/formal/model/dec.gd")
const HelpPanel = preload("res://src/formal/ui/help_panel.gd")

var checks := 0
var failures := 0
var scratch := ""


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--scratch="):
			scratch = a.substr("--scratch=".length())
	if scratch == "":
		scratch = "/tmp/ef_issue27_scratch"
	DirAccess.make_dir_recursive_absolute(scratch)
	call_deferred("_run")


func ok(label: String, cond: bool, detail: String = "") -> void:
	checks += 1
	if not cond:
		failures += 1
		print("FAIL %s :: %s" % [label, detail])


func eq(label: String, got, want) -> void:
	checks += 1
	if got != want:
		failures += 1
		print("FAIL %s :: got=%s want=%s" % [label, str(got), str(want)])


func _run() -> void:
	# 1. Version sync check (V0.1.2)
	eq("V0.1.3 project config/version", str(ProjectSettings.get_setting("application/config/version", "")), "0.1.3")
	ok("V0.1.2 H14 body omits hardcoded duplicate version", not HelpPanel.BODIES["H14"].contains("V0.1."), HelpPanel.BODIES["H14"].left(32))

	var sv := SubViewport.new()
	sv.size = Vector2i(1280, 720)
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(sv)

	var m := Main.new()
	m.autostart = false
	sv.add_child(m)
	m.boot(PackedStringArray(["--verification-dir=" + scratch.path_join("s1"), "--ui-scale=100"]))
	for _i in 4:
		await process_frame

	# Unlock F01 & finish onboarding so we have a clean operating factory
	m._finish_guide()
	m.session.world["coins_uC"] = Dec.fmt(20000 * Dec.UC_PER_C)
	m.session.world["rp_uRP"] = Dec.fmt(500 * 1000000)
	# Ensure F01 is enabled
	if not World.field_rec(m.session.world, "F01")["enabled"]:
		m.session.submit("enable_field", ["F01"])
	# Build A (G1 #1 normal), B (G1 #2 same model), C (C1 cooler), D (N1 network), E (S1 storage)
	var b1: Dictionary = m.session.submit("build", ["F01", "G1", 2, 2, 0])
	var b2: Dictionary = m.session.submit("build", ["F01", "G1", 5, 2, 0])
	var b3: Dictionary = m.session.submit("build", ["F01", "C1", 4, 2, 0])
	var b4: Dictionary = m.session.submit("build", ["F01", "N1", 2, 5, 0])
	var b5: Dictionary = m.session.submit("build", ["F01", "N2", 5, 5, 0])
	ok("fixture builds succeeded", b1.get("ok", false) and b2.get("ok", false) and b3.get("ok", false) and b4.get("ok", false) and b5.get("ok", false),
		"%s %s %s %s %s" % [str(b1.get("ok")), str(b2.get("ok")), str(b3.get("ok")), str(b4.get("ok")), str(b5.get("ok"))])
	m._refresh()
	await process_frame

	var id_a: int = int(m.session.world["devices"][0]["id"])
	var id_b: int = int(m.session.world["devices"][1]["id"])
	var id_c: int = int(m.session.world["devices"][2]["id"])
	var id_d: int = int(m.session.world["devices"][3]["id"])

	# 2. Normal running A -> same-model faulty B -> other category C/D -> close -> reopen
	m.h_select(id_a)
	await process_frame
	ok("A selected opens floating DevicePopup in info mode", m.device_popup.visible and m.device_popup.mode == "info" and m.device_popup.device_id == id_a, "")
	ok("A selected keeps right OverviewPanel visible (never replaced by SelectionPanel)", m.overview.visible and not m.panel.visible and m.inspector_footer.visible, "")
	ok("A popup displays #id, name, level, status, and full-detail entry",
		m.device_popup.title_label.text.contains("#%d" % id_a) and m.device_popup.sub_label.text.contains("等级") and m.device_popup.detail_btn.visible,
		m.device_popup.title_label.text + " | " + m.device_popup.sub_label.text)
	ok("A selection ring & popup point to same device", m.view.selected == id_a and m.device_popup.device_id == id_a, "")

	# Make B heat_broken (same model as A)
	var db := World.device(m.session.world, id_b)
	db["status"] = "heat_broken"
	db["heat_mH"] = 145000
	db["gen_on"] = false
	m._refresh()
	await process_frame

	var popup_ref = m.device_popup
	m.h_select(id_b)
	await process_frame
	ok("switch A -> faulty B reuses single window instance", m.device_popup == popup_ref and m.device_popup.visible and m.device_popup.device_id == id_b and m.view.selected == id_b, "")
	ok("B shows heat_broken status & repair button while overview stays visible",
		m.device_popup.repair_btn.visible and m.overview.visible and not m.panel.visible, "")

	# Switch to Cooler C (different category)
	m.h_select(id_c)
	await process_frame
	ok("switch B -> Cooler C updates same window with cooler params & hides gen buttons",
		m.device_popup.device_id == id_c and not m.device_popup.repair_btn.visible and not m.device_popup.gen_btn.visible and m.device_popup.upgrade_btn.visible and m.overview.visible,
		m.device_popup.title_label.text)

	# Switch to Network D
	m.h_select(id_d)
	await process_frame
	ok("switch C -> Network D updates same window & keeps overview visible",
		m.device_popup.device_id == id_d and m.device_popup.title_label.text.contains("#%d" % id_d) and m.overview.visible, "")

	# Close popup via close_btn
	m.device_popup.close_btn.pressed.emit()
	await process_frame
	ok("close button closes popup, clears selection, and preserves overview",
		not m.device_popup.visible and m.selected == 0 and m.overview.visible and not m.panel.visible, "")

	# Re-open A
	m.h_select(id_a)
	await process_frame
	ok("reopen A shows popup again with overview intact", m.device_popup.visible and m.device_popup.device_id == id_a and m.overview.visible, "")

	# Full detail entry from popup
	m.device_popup.detail_btn.pressed.emit()
	await process_frame
	ok("完整参数… opens devices page on selected device", m.information.visible and m.information.page == "devices" and m.information.device_id == id_a, "")
	m.information.close_all()
	await process_frame

	# 3. Lao Chen「定位并去确认维修」direct jump to repair confirm (thermal broken B)
	m.onboarding_guide.sync(m, m._task_eval)
	await process_frame
	eq("Lao Chen alert targets heat_broken B", m.onboarding_guide.maint_dev_id, id_b)
	eq("Lao Chen alert stage is stopped", m.onboarding_guide.maint_stage, "stopped")

	var coins0: int = World.coins_uC(m.session.world)
	var q_b: Dictionary = Commands.repair_quote(m.cat, World.device(m.session.world, id_b))
	var fee_b: int = int(q_b["fee_C"])

	# Single click from Lao Chen while A is selected -> jumps to B and opens repair_confirm directly!
	m.onboarding_guide.maint_locate_btn.pressed.emit()
	await process_frame
	ok("Lao Chen locate directly selects B & opens repair_confirm",
		m.selected == id_b and m.view.selected == id_b and m.device_popup.visible and m.device_popup.mode == "repair_confirm" and m.device_popup.device_id == id_b,
		"sel=%d mode=%s" % [m.selected, m.device_popup.mode])
	ok("Lao Chen locate deducts ZERO coins", World.coins_uC(m.session.world) == coins0, "")
	ok("repair_confirm shows cause, thermal cooling/restart impact, fee, duration, ok & cancel",
		m.device_popup.confirm_reason.text.contains("过热损坏") and m.device_popup.confirm_impact.text.contains("热修不降温") and m.device_popup.confirm_impact.text.contains("恢复发电") and m.device_popup.confirm_cost.text.contains(str(fee_b)) and not m.device_popup.confirm_ok_btn.disabled and m.device_popup.confirm_cancel_btn.visible,
		m.device_popup.confirm_reason.text + " | " + m.device_popup.confirm_impact.text + " | " + m.device_popup.confirm_cost.text)
	ok("overview remains visible during repair_confirm", m.overview.visible and not m.panel.visible, "")

	# Cancel -> no charge, returns to info mode
	m.device_popup.confirm_cancel_btn.pressed.emit()
	await process_frame
	ok("cancel repair_confirm returns to info mode with ZERO deduction",
		m.device_popup.visible and m.device_popup.mode == "info" and World.coins_uC(m.session.world) == coins0, "")

	# Already-selected state: B is ALREADY selected -> click Lao Chen again -> MUST STILL open repair_confirm!
	eq("precondition: B is already selected", m.selected, id_b)
	m.onboarding_guide.maint_locate_btn.pressed.emit()
	await process_frame
	ok("already-selected B: clicking Lao Chen reminder STILL opens repair_confirm",
		m.selected == id_b and m.device_popup.visible and m.device_popup.mode == "repair_confirm" and m.device_popup.device_id == id_b, "")

	# Confirm + rapid multi-click anti-double-charge test!
	m.device_popup.confirm_ok_btn.pressed.emit()
	m.device_popup.confirm_ok_btn.pressed.emit()
	m.device_popup.confirm_ok_btn.pressed.emit()
	m._on_popup_repair_submit(id_b, "heat_broken")
	await process_frame
	var coins1: int = World.coins_uC(m.session.world)
	eq("rapid multi-click deducts repair fee STRICTLY ONCE", coins0 - coins1, fee_b * Dec.UC_PER_C)
	ok("after confirm, same window shows live repair countdown in info mode",
		m.device_popup.visible and m.device_popup.mode == "info" and m.device_popup.sub_label.text.contains("热修中") and m.device_popup.cancel_repair_btn.visible,
		m.device_popup.sub_label.text)

	# Simulate repair completion on thermal B -> same window shows paused + 恢复发电 button
	db = World.device(m.session.world, id_b)
	db["status"] = "ok"
	db["repair"] = null
	db["gen_on"] = false
	m._refresh()
	await process_frame
	ok("post-thermal-repair same window shows actual paused state & 恢复发电 action",
		m.device_popup.visible and m.device_popup.mode == "info" and m.device_popup.gen_btn.visible and m.device_popup.gen_btn.text == "恢复发电",
		m.device_popup.gen_btn.text)

	# Dismiss #2 recovery card first so Lao Chen advances to #1 normal_expired alert
	m.onboarding_guide.sync(m, m._task_eval)
	if m.onboarding_guide.maint_active and m.onboarding_guide.maint_stage == "recovered":
		m.onboarding_guide.maint_dismiss_btn.pressed.emit()
	# 4. Insufficient balance shortfall + state-change guards on normal_expired A
	var da := World.device(m.session.world, id_a)
	da["status"] = "normal_expired"
	da["life_ms"] = 0
	var q_a: Dictionary = Commands.repair_quote(m.cat, da)
	var fee_a: int = int(q_a["fee_C"])
	var short_amt := 25
	m.session.world["coins_uC"] = Dec.fmt((fee_a - short_amt) * Dec.UC_PER_C)
	m._refresh()
	m.onboarding_guide.sync(m, m._task_eval)
	await process_frame
	m.onboarding_guide.maint_locate_btn.pressed.emit()
	await process_frame
	ok("insufficient coins: repair_confirm shows exact shortfall & disables confirm button",
		m.device_popup.mode == "repair_confirm" and m.device_popup.confirm_cost.text.contains("还差 %d 金币" % short_amt) and m.device_popup.confirm_ok_btn.disabled,
		m.device_popup.confirm_cost.text)
	var coins_short: int = World.coins_uC(m.session.world)
	m.device_popup.confirm_ok_btn.pressed.emit()
	m._on_popup_repair_submit(id_a, "normal_expired")
	await process_frame
	eq("insufficient coins: clicking confirm deducts ZERO coins", World.coins_uC(m.session.world), coins_short)

	# State-change guard 1: device starts repairing externally while confirm is open
	m.session.world["coins_uC"] = Dec.fmt(10000 * Dec.UC_PER_C)
	m._refresh()
	await process_frame
	ok("coins restored: confirm button re-enables", not m.device_popup.confirm_ok_btn.disabled, "")
	var coins_pre_ext: int = World.coins_uC(m.session.world)
	m.session.submit("repair", [id_a, "normal_expired"])
	m._refresh()
	await process_frame
	ok("already repairing while confirm open: auto-refreshes to info mode with countdown",
		m.device_popup.mode == "info" and m.device_popup.sub_label.text.contains("维修中"), m.device_popup.sub_label.text)
	var coins_post_ext: int = World.coins_uC(m.session.world)
	m._on_popup_repair_submit(id_a, "normal_expired")
	eq("stale submit after already repairing deducts ZERO extra coins", World.coins_uC(m.session.world), coins_post_ext)

	# State-change guard 2: device becomes healthy while confirm open (pause F01 so live sale tick cannot alter coins)
	World.field_rec(m.session.world, "F01")["paused"] = true
	da = World.device(m.session.world, id_a)
	da["status"] = "normal_expired"
	da["repair"] = null
	m._locate_and_select_device(id_a, true)
	await process_frame
	eq("confirm open on A before external heal", m.device_popup.mode, "repair_confirm")
	da = World.device(m.session.world, id_a)
	da["status"] = "ok"
	da["expired_t"] = null
	da["life_ms"] = 60000
	da["heat_mH"] = 0
	var coins_pre_heal: int = World.coins_uC(m.session.world)
	m._refresh()
	await process_frame
	ok("already repaired while confirm open: auto-refreshes to info mode & 0 charge",
		m.device_popup.mode == "info" and World.coins_uC(m.session.world) == coins_pre_heal, "")

	# State-change guard 3: device sold/removed while confirm open
	db = World.device(m.session.world, id_b)
	db["status"] = "normal_expired"
	db["repair"] = null
	m._locate_and_select_device(id_b, true)
	await process_frame
	eq("confirm open on B before sell", m.device_popup.mode, "repair_confirm")
	var coins_pre_sell: int = World.coins_uC(m.session.world)
	var r_sell: Dictionary = m.session.submit("sell", [id_b])
	if not r_sell.get("ok", false):
		m.session.world["devices"] = m.session.world["devices"].filter(func(x): return int(x["id"]) != id_b)
	m._refresh()
	await process_frame
	ok("target sold while confirm open: popup closes cleanly & 0 repair charge",
		not m.device_popup.visible and m.selected == 0 and World.device(m.session.world, id_a).get("status") == "ok", "")
	m._on_popup_repair_submit(id_b, "normal_expired")
	eq("stale submit on sold device does not touch other devices or coins", World.device(m.session.world, id_a).get("repair"), null)

	# 5. Multi-resolution, narrow screen, UI scale & overview non-overlap checks
	m.h_select(id_a)
	await process_frame
	for cfg in [[Vector2i(1280, 720), 100], [Vector2i(1280, 720), 125], [Vector2i(1707, 1230), 100], [Vector2i(1920, 1080), 100], [Vector2i(960, 640), 100]]:
		sv.size = cfg[0]
		m.size = Vector2(cfg[0])
		m.ui_pct = cfg[1]
		m.set_ui_scale(cfg[1] / 100.0)
		m._relayout()
		m._refresh()
		await process_frame
		await process_frame
		var pr: Rect2 = m.device_popup.get_global_rect()
		var mr: Rect2 = m.map_area.get_global_rect()
		var ovr: Rect2 = m.overview.get_global_rect()
		var tag := "%dx%d@%d%%" % [cfg[0].x, cfg[0].y, cfg[1]]
		ok(tag + " popup inside map_area & never overlaps overview",
			m.device_popup.visible and m.overview.visible and not pr.intersects(ovr) and pr.position.x >= mr.position.x - 1.0 and pr.end.x <= mr.end.x + 1.0,
			"pr=%s mr=%s ovr=%s" % [str(pr), str(mr), str(ovr)])
		ok(tag + " selection ring, popup, overview, and top coins simultaneously active",
			m.view.selected == id_a and m.device_popup.visible and m.overview.visible and m.top_coins.visible, "")

	# 6. Cross-field jump (F01 -> F02)
	sv.size = Vector2i(1280, 720)
	m.size = Vector2(1280, 720)
	m.ui_pct = 100
	m.set_ui_scale(1.0)
	# Unlock T1-01/F02 and enable F02
	if not m.session.world["researched"].has("T1-01"):
		m.session.world["researched"].append("T1-01")
	if not m.session.world["researched"].has("T2-02"):
		m.session.world["researched"].append("T2-02")
	var f02_rec := World.field_rec(m.session.world, "F02")
	if not f02_rec["enabled"]:
		f02_rec["enabled"] = true
	var bf2: Dictionary = m.session.submit("build", ["F02", "G1", 2, 2, 0])
	if bf2.get("ok", false):
		var f2_id: int = int(m.session.world["devices"][m.session.world["devices"].size() - 1]["id"])
		var df2 := World.device(m.session.world, f2_id)
		df2["status"] = "heat_broken"
		df2["heat_mH"] = 130000
		df2["gen_on"] = false
		m._switch_field("F01")
		m.h_select(id_a)
		await process_frame
		m.onboarding_guide.sync(m, m._task_eval)
		await process_frame
		m.onboarding_guide.maint_locate_btn.pressed.emit()
		await process_frame
		ok("cross-field Lao Chen jump switches F01 -> F02, selects device & opens repair_confirm",
			m.fid == "F02" and m.selected == f2_id and m.device_popup.visible and m.device_popup.mode == "repair_confirm" and m.overview.visible,
			"fid=%s sel=%d mode=%s" % [m.fid, m.selected, m.device_popup.mode])
		m._switch_field("F01")
		await process_frame
		ok("manual field switch back to F01 closes F02 popup & refreshes overview",
			m.fid == "F01" and not m.device_popup.visible and m.overview.visible, "")

	# 7. 1280x720 P0 real-click & zero-overlap regression (maint_card hidden in repair_confirm, restored on cancel/close, zero overlap in info mode, real mouse click confirms repair + anti-double-charge)
	sv.size = Vector2i(1280, 720)
	m.size = Vector2(1280, 720)
	m.ui_pct = 100
	m.set_ui_scale(1.0)
	m._relayout()
	# Prepare a fresh heat_broken generator on F01 and ensure Lao Chen maint_card is active
	m._switch_field("F01")
	var d_p0 := World.device(m.session.world, id_a)
	d_p0["status"] = "heat_broken"
	d_p0["repair"] = null
	d_p0["heat_mH"] = 130000
	d_p0["gen_on"] = false
	m.session.world["coins_uC"] = Dec.fmt(5000 * Dec.UC_PER_C)
	m.h_select(0)
	m._refresh()
	await process_frame
	m.onboarding_guide.sync(m, m._task_eval)
	await process_frame
	await process_frame
	ok("1280x720 P0 setup: maint_card visible for heat_broken generator",
		m.onboarding_guide.maint_active and m.onboarding_guide.maint_card.visible,
		"active=%s vis=%s" % [str(m.onboarding_guide.maint_active), str(m.onboarding_guide.maint_card.visible)])

	var _click_pt := func(pt: Vector2) -> void:
		var mv := InputEventMouseMotion.new()
		mv.position = pt
		mv.global_position = pt
		sv.push_input(mv)
		var dn := InputEventMouseButton.new()
		dn.button_index = MOUSE_BUTTON_LEFT
		dn.pressed = true
		dn.position = pt
		dn.global_position = pt
		sv.push_input(dn)
		var up := InputEventMouseButton.new()
		up.button_index = MOUSE_BUTTON_LEFT
		up.pressed = false
		up.position = pt
		up.global_position = pt
		sv.push_input(up)

	# Real mouse click on Lao Chen's 「定位并去确认维修」
	var loc_pt: Vector2 = m.onboarding_guide.maint_locate_btn.get_global_rect().get_center()
	_click_pt.call(loc_pt)
	await process_frame
	await process_frame
	ok("1280x720 P0 real-click locate: enters repair_confirm & hides maint_card",
		m.device_popup.visible and m.device_popup.mode == "repair_confirm" and not m.onboarding_guide.maint_card.visible,
		"pop_vis=%s mode=%s maint_vis=%s" % [str(m.device_popup.visible), str(m.device_popup.mode), str(m.onboarding_guide.maint_card.visible)])
	var pr_rc: Rect2 = m.device_popup.get_global_rect()
	var ov_rc: Rect2 = m.overview.get_global_rect()
	ok("1280x720 P0 repair_confirm: popup inside viewport & zero overlap with overview",
		Rect2(Vector2.ZERO, Vector2(1280, 720)).encloses(pr_rc) and not pr_rc.intersects(ov_rc),
		"pr=%s ov=%s" % [str(pr_rc), str(ov_rc)])

	# Real mouse click on 「取消」 -> returns to info mode & restores maint_card with ZERO overlap between popup, maint_card & overview
	var cancel_pt: Vector2 = m.device_popup.confirm_cancel_btn.get_global_rect().get_center()
	_click_pt.call(cancel_pt)
	await process_frame
	await process_frame
	var pr_info: Rect2 = m.device_popup.get_global_rect()
	var mc_info: Rect2 = m.onboarding_guide.maint_card.get_global_rect()
	var ov_info: Rect2 = m.overview.get_global_rect()
	ok("1280x720 P0 cancel confirm: returns to info mode & restores maint_card",
		m.device_popup.visible and m.device_popup.mode == "info" and m.onboarding_guide.maint_card.visible,
		"mode=%s maint_vis=%s" % [str(m.device_popup.mode), str(m.onboarding_guide.maint_card.visible)])
	ok("1280x720 P0 info mode: ZERO overlap between device_popup, maint_card & overview",
		pr_info.intersection(mc_info).get_area() < 1.0 and pr_info.intersection(ov_info).get_area() < 1.0,
		"pr=%s mc=%s ov=%s" % [str(pr_info), str(mc_info), str(ov_info)])

	# Real mouse click on close_btn -> hides popup, maint_card remains restored
	_click_pt.call(m.device_popup.close_btn.get_global_rect().get_center())
	await process_frame
	await process_frame
	ok("1280x720 P0 close popup: popup hidden & maint_card still visible",
		not m.device_popup.visible and m.onboarding_guide.maint_card.visible,
		"pop_vis=%s maint_vis=%s" % [str(m.device_popup.visible), str(m.onboarding_guide.maint_card.visible)])

	# Re-enter repair_confirm via real mouse click on maint_locate_btn -> real mouse click on 「确认热修」 deducts exactly once (120 C)
	_click_pt.call(m.onboarding_guide.maint_locate_btn.get_global_rect().get_center())
	await process_frame
	await process_frame
	var coins_before_rc: int = World.coins_uC(m.session.world)
	var ok_pt: Vector2 = m.device_popup.confirm_ok_btn.get_global_rect().get_center()
	ok("1280x720 P0 confirm button unobstructed by onboarding_guide hit-test",
		not m.onboarding_guide._has_point(ok_pt) and not m.onboarding_guide.maint_card.visible,
		"ok_pt=%s maint_vis=%s" % [str(ok_pt), str(m.onboarding_guide.maint_card.visible)])
	_click_pt.call(ok_pt)
	_click_pt.call(ok_pt)
	await process_frame
	await process_frame
	var d_after_rc := World.device(m.session.world, id_a)
	var spent_c: int = (coins_before_rc - World.coins_uC(m.session.world)) / Dec.UC_PER_C
	ok("1280x720 P0 real double-click confirm: starts repair & deducts exactly 120 C (no double-charge)",
		d_after_rc.get("repair") != null and spent_c == 120 and m.device_popup.mode == "info",
		"repair=%s spent_c=%d mode=%s" % [str(d_after_rc.get("repair")), spent_c, str(m.device_popup.mode)])

	# EF-8149816785: Direct body click on right-neighbor faulty turbine must work without closing popup across 3 resolutions
	m.queue_free()
	await process_frame
	await process_frame
	var rn_dir := scratch.path_join("right_neighbor_75")
	DirAccess.make_dir_recursive_absolute(rn_dir)
	m = load("res://formal_main.tscn").instantiate()
	m.autostart = false
	root.add_child(m)
	m.boot(PackedStringArray(["--verification-dir=" + rn_dir]))
	m.set_process(false)
	await process_frame
	await process_frame
	m.session.submit("enable_field", ["F01"])
	m.session.submit("build", ["F01", "G1", 2, 2, 0, 0])
	m.session.submit("build", ["F01", "G1", 3, 2, 0, 0])
	var rn_devs: Array = m.session.world["devices"]
	var left_id: int = int(rn_devs[0]["id"])
	var right_id: int = int(rn_devs[1]["id"])
	rn_devs[1]["status"] = "heat_broken"
	rn_devs[1]["repair"] = null
	m.session.submit("onboarding", [{"skipped": true}])
	m._refresh()
	await process_frame
	await process_frame
	for rsz in [Vector2i(1280, 720), Vector2i(1707, 1230), Vector2i(1920, 1080)]:
		get_root().size = rsz
		await process_frame
		await process_frame
		if m.view.has_method("zoom_to"):
			m.view.zoom_to(0.75)
		m.selected = left_id
		m._refresh()
		await process_frame
		await process_frame
		var l_rect: Rect2 = m._device_screen_rect_in_map(World.device(m.session.world, left_id))
		var r_rect: Rect2 = m._device_screen_rect_in_map(World.device(m.session.world, right_id))
		var pop_rect := Rect2(m.device_popup.position, m.device_popup.size)
		var r_center_global: Vector2 = r_rect.get_center() + m.map_area.global_position
		var no_cover: bool = pop_rect.intersection(r_rect).get_area() < 1.0 and pop_rect.intersection(l_rect).get_area() < 1.0
		ok("EF-8149816785 %dx%d map75 popup clears both C3 #%d and right-neighbor faulty D3 #%d" % [rsz.x, rsz.y, left_id, right_id],
			no_cover, "pop=%s left=%s right=%s" % [str(pop_rect), str(l_rect), str(r_rect)])
		var mv_r := InputEventMouseMotion.new()
		mv_r.position = r_center_global
		mv_r.global_position = r_center_global
		get_root().push_input(mv_r)
		var dn_r := InputEventMouseButton.new()
		dn_r.button_index = MOUSE_BUTTON_LEFT
		dn_r.pressed = true
		dn_r.position = r_center_global
		dn_r.global_position = r_center_global
		get_root().push_input(dn_r)
		await process_frame
		var up_r := InputEventMouseButton.new()
		up_r.button_index = MOUSE_BUTTON_LEFT
		up_r.pressed = false
		up_r.position = r_center_global
		up_r.global_position = r_center_global
		get_root().push_input(up_r)
		await process_frame
		await process_frame
		ok("EF-8149816785 %dx%d map75 direct click on D3 body switches selection to #%d" % [rsz.x, rsz.y, right_id],
			m.selected == right_id and m.device_popup.visible and m.device_popup.device_id == right_id,
			"click=%s selected=%d pop_id=%d" % [str(r_center_global), m.selected, m.device_popup.device_id])
	get_root().size = Vector2i(1280, 720)
	await process_frame

	print("ISSUE27_POPUP checks=%d failures=%d" % [checks, failures])
	quit(0 if failures == 0 else 1)
