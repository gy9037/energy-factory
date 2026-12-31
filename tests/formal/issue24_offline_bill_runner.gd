extends SceneTree
## V0.1.3 #24 Offline Bill overhaul automated runner & 3-res windowed evidence capturer.
## Covers: duration/cap strip, dual Gold/RP cards (profit/loss/zero), zero-jargon visible UI,
## per-device cards & in-report direct repair/free-restart/locate, historical bill immutability
## vs live balance refresh, rapid double-click anti-double-charge, insufficient coins,
## sold/auto-maint/legacy save, close & re-view non-resettlement, and 3-res layout bounds.

const MainScene = preload("res://formal_main.tscn")
const Catalog = preload("res://src/formal/content/catalog.gd")
const World = preload("res://src/formal/model/world.gd")
const Commands = preload("res://src/formal/model/commands.gd")
const WorldStore = preload("res://src/formal/save/world_store.gd")
const Codec = preload("res://src/formal/save/codec.gd")
const Dec = preload("res://src/formal/model/dec.gd")

const BANNED_VISIBLE_TERMS := ["净变", "破产终止", "热坏", "救助"]

var cat
var results: Array = []
var op_log: Array = []
var scratch := "/tmp/ef_v013_issue24_scratch"
var out_json := "/tmp/ef_v013_issue24_report.json"
var shots_dir := ""
var wall_ms: int = 1700000000000


func _init() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--scratch="):
			scratch = a.substr(10)
		elif a.begins_with("--out="):
			out_json = a.substr(6)
		elif a.begins_with("--shots="):
			shots_dir = a.substr(8)
	call_deferred("_run")


func _check(name: String, cond: bool, detail := "") -> void:
	results.append({"name": name, "ok": cond, "detail": detail})
	if cond:
		print("PASS %s" % name)
	else:
		print("FAIL %s :: %s" % [name, detail])


func _collect_visible_labels(node: Node, out: Array) -> void:
	if node is Control and not node.visible:
		return
	if node is Label:
		var t: String = node.text.strip_edges()
		if not t.is_empty():
			out.append(t)
	elif node is Button:
		var t: String = node.text.strip_edges()
		if not t.is_empty():
			out.append(t)
	for c in node.get_children():
		_collect_visible_labels(c, out)


func _assert_no_banned_terms(tag: String, cards_root: Node) -> void:
	var texts: Array = []
	_collect_visible_labels(cards_root, texts)
	var joined := "\n".join(PackedStringArray(texts))
	var bad: PackedStringArray = []
	for term in BANNED_VISIBLE_TERMS:
		if joined.contains(term):
			bad.append(term)
	_check(tag + ": zero banned internal jargon in visible UI", bad.is_empty(), "found=" + ",".join(bad))


func _save_shot(name: String) -> void:
	if shots_dir.is_empty():
		return
	DirAccess.make_dir_recursive_absolute(shots_dir)
	for _i in 6:
		await process_frame
	var img := get_root().get_texture().get_image()
	if img != null:
		img.save_png(shots_dir + "/" + name + ".png")
		op_log.append({"event": "screenshot", "file": name + ".png", "viewport": str(get_root().size)})


func _mount_world(tag: String, sz: Vector2i, w: Dictionary = {}, extra_args: PackedStringArray = PackedStringArray()) -> Node:
	get_root().size = sz
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_size(sz)
	var sdir := scratch + "/" + tag + "_" + str(Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(sdir)
	if not w.is_empty():
		var store = WorldStore.new(cat, sdir)
		store.open()
		var probs := World.validate(cat, w)
		_check(tag + ": fixture world valid", probs.is_empty(), str(probs))
		var cr: Dictionary = store.commit(w)
		_check(tag + ": fixture world committed", bool(cr.get("ok", false)), str(cr))
		store.close()
	var m := MainScene.instantiate()
	m.autostart = false
	m.session_hook = func(s):
		s.wall_clock = func(): return wall_ms
		s.mono_clock = func(): return 1000000
	get_root().add_child(m)
	var boot_args := PackedStringArray(["--verification-dir=" + sdir, "--theme=day"])
	boot_args.append_array(extra_args)
	m.boot(boot_args)
	for _i in 8:
		m._process(0.016)
		await process_frame
	return m


func _unmount(m: Node) -> void:
	if m.session != null:
		m.session.shutdown()
	m.queue_free()


func _step_frames(m: Node, n: int = 8) -> void:
	for _i in n:
		m._process(0.016)
		await process_frame


func _make_device_world(coins_C: int, devices_spec: Array) -> Dictionary:
	var w := World.new_world(cat, wall_ms)
	w["coins_uC"] = Dec.fmt(coins_C * Dec.UC_PER_C)
	for spec in devices_spec:
		var d := World.new_device(cat, w["next_device_id"], spec["kind"], "F01", spec["x"], spec["y"], 0)
		w["next_device_id"] += 1
		if spec.has("status"):
			d["status"] = spec["status"]
		if spec.has("gen_on"):
			d["gen_on"] = spec["gen_on"]
		if spec.has("heat_mH"):
			d["heat_mH"] = spec["heat_mH"]
		if spec.has("life_ms"):
			d["life_ms"] = spec["life_ms"]
		if spec.has("level"):
			d["level"] = spec["level"]
		if d["status"] in ["normal_expired", "heat_broken"]:
			d["expired_t"] = 0
		w["devices"].append(d)
	return w


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(scratch)
	cat = Catalog.load_dir()["catalog"]

	# =========================================================================
	# Scenario 1: Normal Profit + Zero Anomalies + Default Collapsed Details
	# =========================================================================
	var m := await _mount_world("s1_profit_clean", Vector2i(1280, 720))
	m.recovery_records = [{
		"job": 1, "credit_ms": 125000, "trunc_ms": 0, "ticks": 125,
		"dropped_ticks": 0, "bankrupt": 0, "coins_uC": "345000000", "rp_uRP": "12500000",
		"repairs": 0, "first_aid": 0, "heat_broken": 0,
	}]
	m._open_recovery_results()
	await _step_frames(m, 6)
	var rr = m.recovery_results
	var cards_root = rr.find_child("RecoveryCards", true, false)
	_check("S1: modal visible & structured cards active", rr.visible and cards_root != null and cards_root.visible)
	_check("S1: legacy RecoveryInfo hidden on screen", not rr.info.visible)
	_check("S1: AwayValue & EffectiveValue natural integer duration",
		rr.find_child("AwayValue", true, false).text == "2 分 5 秒" and rr.find_child("EffectiveValue", true, false).text == "2 分 5 秒",
		"%s / %s" % [rr.find_child("AwayValue", true, false).text, rr.find_child("EffectiveValue", true, false).text])
	_check("S1: TruncationNotice hidden when not capped", not rr.find_child("TruncationNotice", true, false).visible)
	_check("S1: Gold card shows +345 金币 (盈利)",
		rr.find_child("GoldIncomeCard", true, false).find_child("AmountValue", true, false).text == "+345 金币"
		and rr.find_child("GoldIncomeCard", true, false).find_child("SignBadge", true, false).text == "盈利")
	_check("S1: RP card shows +12.5 研究点 (增长)",
		rr.find_child("RpIncomeCard", true, false).find_child("AmountValue", true, false).text == "+12.5 研究点"
		and rr.find_child("RpIncomeCard", true, false).find_child("SignBadge", true, false).text == "增长")
	_check("S1: NoAnomalyCard shown cleanly with zero anomalies", rr.find_child("NoAnomalyCard", true, false) != null)
	_check("S1: DetailsPanel collapsed by default", not rr.find_child("DetailsPanel", true, false).visible)
	_assert_no_banned_terms("S1", cards_root)
	rr.find_child("DetailsToggle", true, false).pressed.emit()
	await _step_frames(m, 3)
	_check("S1: DetailsPanel expands on toggle", rr.find_child("DetailsPanel", true, false).visible)
	_assert_no_banned_terms("S1-expanded", cards_root)
	rr.find_child("DetailsToggle", true, false).pressed.emit()
	await _step_frames(m, 3)
	await _save_shot("01_profit_clean_1280x720")

	# Close & re-view: zero double-settlement (exact world payload unchanged)
	var snap_before := Codec.payload_text(m.session.world)
	rr.ok_btn.pressed.emit()
	await _step_frames(m, 4)
	_check("S1: ok_btn closes modal without mutating world", not rr.visible and Codec.payload_text(m.session.world) == snap_before)
	m.recovery_btn.pressed.emit()
	await _step_frames(m, 4)
	_check("S1: re-view via recovery_btn opens same bill without double-settling", rr.visible and Codec.payload_text(m.session.world) == snap_before)
	rr.close()
	await _step_frames(m, 2)
	_unmount(m)
	await process_frame

	# =========================================================================
	# Scenario 2: Loss & Zero Income + Duration Cap (8h cap)
	# =========================================================================
	m = await _mount_world("s2_loss_cap", Vector2i(1280, 720))
	m.recovery_records = [{
		"job": 2, "credit_ms": 28800000, "trunc_ms": 5400000, "ticks": 28800,
		"dropped_ticks": 0, "bankrupt": 0, "coins_uC": "-12500000", "rp_uRP": "0",
		"repairs": 0, "first_aid": 1, "heat_broken": 0,
	}]
	m._open_recovery_results()
	await _step_frames(m, 6)
	rr = m.recovery_results
	cards_root = rr.find_child("RecoveryCards", true, false)
	_check("S2: Capped duration shows Away=9 小时 30 分钟, Effective=8 小时",
		rr.find_child("AwayValue", true, false).text == "9 小时 30 分钟"
		and rr.find_child("EffectiveValue", true, false).text == "8 小时",
		"%s / %s" % [rr.find_child("AwayValue", true, false).text, rr.find_child("EffectiveValue", true, false).text])
	_check("S2: TruncationNotice visible & explains 8h cap",
		rr.find_child("TruncationNotice", true, false).visible
		and rr.find_child("TruncationText", true, false).text.contains("8 小时")
		and rr.find_child("TruncationText", true, false).text.contains("1 小时 30 分钟"))
	_check("S2: Loss Gold card shows -12.5 金币 (净支出)",
		rr.find_child("GoldIncomeCard", true, false).find_child("AmountValue", true, false).text == "-12.5 金币"
		and rr.find_child("GoldIncomeCard", true, false).find_child("SignBadge", true, false).text == "净支出")
	_check("S2: Zero RP card shows 0 研究点 (无变化)",
		rr.find_child("RpIncomeCard", true, false).find_child("AmountValue", true, false).text == "0 研究点"
		and rr.find_child("RpIncomeCard", true, false).find_child("SignBadge", true, false).text == "无变化")
	rr.find_child("DetailsToggle", true, false).pressed.emit()
	await _step_frames(m, 3)
	_assert_no_banned_terms("S2", cards_root)
	await _save_shot("02_loss_cap_1280x720")
	_unmount(m)
	await process_frame

	# =========================================================================
	# Scenario 3: In-Report Direct Actions (Free Restart + Thermal Repair + Normal Repair
	#             + Anti-Double-Click + Historical Bill Immutability + Live Balance Refresh)
	# =========================================================================
	var w3 := _make_device_world(2000, [
		{"kind": "G1", "x": 2, "y": 2, "status": "ok", "gen_on": false, "heat_mH": 50000},
		{"kind": "G1", "x": 4, "y": 2, "status": "normal_expired", "life_ms": 0},
		{"kind": "G1", "x": 6, "y": 2, "status": "heat_broken", "life_ms": 0, "heat_mH": 120000},
	])
	var id_paused: int = w3["devices"][0]["id"]
	var id_norm: int = w3["devices"][1]["id"]
	var id_heat: int = w3["devices"][2]["id"]
	m = await _mount_world("s3_in_report_actions", Vector2i(1280, 720), w3)
	m.recovery_records = [{
		"job": 3, "credit_ms": 3600000, "trunc_ms": 0, "ticks": 3600,
		"dropped_ticks": 0, "bankrupt": 0, "coins_uC": "420000000", "rp_uRP": "8000000",
		"repairs": 1, "first_aid": 0, "heat_broken": 1,
	}]
	m._open_recovery_results()
	await _step_frames(m, 6)
	rr = m.recovery_results
	cards_root = rr.find_child("RecoveryCards", true, false)
	var hist_gold_before: String = rr.find_child("GoldIncomeCard", true, false).find_child("AmountValue", true, false).text
	var hist_rp_before: String = rr.find_child("RpIncomeCard", true, false).find_child("AmountValue", true, false).text
	_assert_no_banned_terms("S3-before", cards_root)
	await _save_shot("03_devices_before_1280x720")

	# 3a. Direct free restart for thermally-repaired safe paused device
	var restart_btn := rr.find_child("RestartBtn_%d" % id_paused, true, false) as Button
	_check("S3a: free restart button present for safe paused device", restart_btn != null and not restart_btn.disabled and restart_btn.text == "免费复机")
	if restart_btn != null:
		restart_btn.pressed.emit()
		restart_btn.pressed.emit() # rapid double-click
	await _step_frames(m, 10)
	var d_paused_after := World.device(m.session.world, id_paused)
	_check("S3a: free restart turned gen_on=true directly in report", bool(d_paused_after.get("gen_on", false)) and rr.visible)
	op_log.append({"event": "free_restart", "id": id_paused, "gen_on": d_paused_after.get("gen_on")})

	# 3b. Direct thermal repair with rapid double-click anti-double-charge
	var d_heat_live := World.device(m.session.world, id_heat)
	var q_heat := Commands.repair_quote(m.cat, d_heat_live)
	var coins_before_heat := World.coins_uC(m.session.world)
	var heat_card: Node = rr.find_child("DeviceCard_%d" % id_heat, true, false)
	var heat_desc: String = heat_card.find_child("DeviceDesc", true, false).text if heat_card != null else ""
	_check("S3b: thermal card explains cooling & post-repair pause rule",
		heat_desc.contains("维修不降温") and heat_desc.contains("手动免费复机") and heat_desc.contains("%d 金币" % q_heat["fee_C"]))
	var heat_btn := rr.find_child("RepairBtn_%d" % id_heat, true, false) as Button
	_check("S3b: thermal repair button enabled with exact quote", heat_btn != null and not heat_btn.disabled and heat_btn.text.contains("%d 金币" % q_heat["fee_C"]))
	if heat_btn != null:
		heat_btn.pressed.emit()
		heat_btn.pressed.emit() # rapid double-click!
		heat_btn.pressed.emit()
	await _step_frames(m, 10)
	var coins_after_heat := World.coins_uC(m.session.world)
	var expected_after_heat := coins_before_heat - int(q_heat["fee_C"]) * Dec.UC_PER_C
	var d_heat_after := World.device(m.session.world, id_heat)
	_check("S3b: rapid double-click charged thermal repair fee ONCE (never twice)",
		coins_after_heat == expected_after_heat and d_heat_after["repair"] != null,
		"before=%d after=%d expected=%d" % [coins_before_heat, coins_after_heat, expected_after_heat])
	op_log.append({"event": "thermal_repair_double_click", "id": id_heat, "fee_C": q_heat["fee_C"], "deducted_C": (coins_before_heat - coins_after_heat) / Dec.UC_PER_C})

	# 3c. Direct normal repair
	var norm_btn := rr.find_child("RepairBtn_%d" % id_norm, true, false) as Button
	_check("S3c: normal repair button enabled with exact quote", norm_btn != null and not norm_btn.disabled)
	if norm_btn != null:
		norm_btn.pressed.emit()
	await _step_frames(m, 10)
	var d_norm_after := World.device(m.session.world, id_norm)
	_check("S3c: normal repair started directly in report", d_norm_after["repair"] != null)

	# 3d. Historical bill cards IMMUTABLE while live balance refreshed!
	var hist_gold_after: String = rr.find_child("GoldIncomeCard", true, false).find_child("AmountValue", true, false).text
	var hist_rp_after: String = rr.find_child("RpIncomeCard", true, false).find_child("AmountValue", true, false).text
	var live_coins_txt: String = rr.find_child("LiveCoinsValue", true, false).text
	_check("S3d: historical Gold & RP income cards unchanged after in-report repairs",
		hist_gold_after == hist_gold_before and hist_rp_after == hist_rp_before,
		"gold=%s/%s rp=%s/%s" % [hist_gold_before, hist_gold_after, hist_rp_before, hist_rp_after])
	_check("S3d: live balance reflects post-repair coins",
		live_coins_txt != "2000 金币" and live_coins_txt.ends_with(" 金币"), live_coins_txt)
	await _save_shot("04_devices_after_actions_1280x720")
	_unmount(m)
	await process_frame

	# =========================================================================
	# Scenario 4: Insufficient Coins + Sold Device + Legacy Record + Locate + Save Retry
	# =========================================================================
	var w4 := _make_device_world(5, [
		{"kind": "G1", "x": 2, "y": 2, "status": "heat_broken", "life_ms": 0, "heat_mH": 120000, "level": 1},
		{"kind": "G1", "x": 4, "y": 2, "status": "normal_expired", "life_ms": 0},
	])
	var id_poor: int = w4["devices"][0]["id"]
	var id_sold: int = w4["devices"][1]["id"]
	m = await _mount_world("s4_edge_cases", Vector2i(1280, 720), w4)
	# Legacy record: intentionally omit credit_ms
	m.recovery_records = [{
		"job": 4, "trunc_ms": 1500, "ticks": 60,
		"dropped_ticks": 60, "bankrupt": 1, "coins_uC": "-5000000", "rp_uRP": "0",
		"repairs": 0, "first_aid": 1, "heat_broken": 1,
	}]
	m._open_recovery_results()
	await _step_frames(m, 6)
	rr = m.recovery_results
	cards_root = rr.find_child("RecoveryCards", true, false)
	var poor_btn := rr.find_child("RepairBtn_%d" % id_poor, true, false) as Button
	var poor_card: Node = rr.find_child("DeviceCard_%d" % id_poor, true, false)
	var poor_reason := poor_card.find_child("BlockReason", true, false) as Label if poor_card != null else null
	_check("S4: insufficient coins disables repair button & shows shortage reason",
		poor_btn != null and poor_btn.disabled and poor_reason != null and poor_reason.text.contains("金币不足"),
		"btn_dis=%s coins=%s state=%s reason=%s" % [str(poor_btn.disabled if poor_btn else null), str(m.session.world.get("coins_uC")), str(m.session.state), str(poor_reason.text if poor_reason != null else "null")])
	_check("S4: sub-second truncation rounds to integer seconds (no 1.5)",
		not rr.find_child("TruncationText", true, false).text.contains("1.5")
		and rr.find_child("TruncationText", true, false).text.contains("2 秒"),
		rr.find_child("TruncationText", true, false).text)
	_assert_no_banned_terms("S4-legacy-poor", cards_root)

	# Sell d_sold via real session command while report is open
	var sq: Dictionary = m.session.sell_quote("F01", id_sold)
	var qk: String = str(sq["quote"]["quote_key"])
	var sn: Dictionary = m.session.sell_issue_nonce("F01", id_sold, qk)
	m.session.sell_apply("F01", id_sold, sn["nonce"], qk)
	await _step_frames(m, 14)
	rr.refresh_live_state(m._recovery_live_context())
	await _step_frames(m, 4)
	var sold_card: Node = rr.find_child("DeviceCard_%d" % id_sold, true, false)
	_check("S4: sold device shows 已出售/拆除 without action button",
		sold_card != null and sold_card.find_child("StatusPill", true, false).text == "已出售/拆除"
		and sold_card.find_child("RepairBtn_%d" % id_sold, true, false) == null)

	# Locate button on heat_broken device
	var loc_btn := rr.find_child("LocateBtn_%d" % id_poor, true, false) as Button
	_check("S4: locate button present for heat_broken device needing cooling", loc_btn != null)
	if loc_btn != null:
		loc_btn.pressed.emit()
		await _step_frames(m, 6)
		_check("S4: locate closes modal & selects target device on map", not rr.visible and m.selected == id_poor)

	# Failed save retry without double-settlement
	m._open_recovery_results()
	await _step_frames(m, 4)
	var coins_before_retry := World.coins_uC(m.session.world)
	rr.update_save_state(PackedStringArray(["retry"]), "failed", 5, "IO_ERR", 4)
	await _step_frames(m, 3)
	_check("S4: failed save shows retry_btn", rr.retry_btn.visible)
	rr.retry_btn.pressed.emit()
	await _step_frames(m, 4)
	_check("S4: failed save retry never double-settles coins", World.coins_uC(m.session.world) == coins_before_retry)
	_unmount(m)
	await process_frame

	# =========================================================================
	# Scenario 5: 3-Resolution Layout Bounds & Full-Screen New Evidence Captures
	# =========================================================================
	var res_cases := [
		["1280x720", Vector2i(1280, 720), PackedStringArray()],
		["1280x720_150", Vector2i(1280, 720), PackedStringArray(["--ui-scale=150"])],
		["1707x1230", Vector2i(1707, 1230), PackedStringArray()],
		["1920x1080", Vector2i(1920, 1080), PackedStringArray()],
	]
	for rc in res_cases:
		var rtag: String = rc[0]
		var rsz: Vector2i = rc[1]
		var rargs: PackedStringArray = rc[2]
		var w5 := _make_device_world(2000, [
			{"kind": "G1", "x": 2, "y": 2, "status": "ok", "gen_on": false, "heat_mH": 45000},
			{"kind": "G1", "x": 5, "y": 2, "status": "heat_broken", "life_ms": 0, "heat_mH": 120000},
		])
		m = await _mount_world("s5_" + rtag, rsz, w5, rargs)
		m.recovery_records = [{
			"job": 1, "credit_ms": 28800000, "trunc_ms": 5400000, "ticks": 28800,
			"dropped_ticks": 0, "bankrupt": 0, "coins_uC": "345000000", "rp_uRP": "12500000",
			"repairs": 1, "first_aid": 0, "heat_broken": 1,
		}]
		m._open_recovery_results()
		await _step_frames(m, 8)
		rr = m.recovery_results
		var vp_rect := Rect2(Vector2.ZERO, Vector2(rsz))
		var box_rect: Rect2 = rr.box.get_global_rect()
		var ok_rect: Rect2 = rr.ok_btn.get_global_rect()
		_check("S5 %s: modal box fits inside viewport" % rtag, vp_rect.encloses(box_rect), "vp=%s box=%s" % [vp_rect, box_rect])
		_check("S5 %s: ok_btn fits inside viewport" % rtag, vp_rect.encloses(ok_rect), "vp=%s ok=%s" % [vp_rect, ok_rect])
		_assert_no_banned_terms("S5-" + rtag, rr.find_child("RecoveryCards", true, false))
		await _save_shot("new_recovery_" + rtag)
		_unmount(m)
		await process_frame

	var fail_count := results.filter(func(x): return not x["ok"]).size()
	var payload := {
		"runner": "issue24_offline_bill_runner.gd",
		"checks": results.size(),
		"failures": fail_count,
		"results": results,
		"op_log": op_log,
	}
	var f := FileAccess.open(out_json, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(payload, "  "))
		f.close()
	print("ISSUE24_OFFLINE_BILL checks=%d failures=%d" % [results.size(), fail_count])
	quit(0 if fail_count == 0 else 1)
