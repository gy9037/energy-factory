extends PanelContainer
## Issue #27 (V0.1.2): Floating near-device info & repair-confirmation window inside MapArea.
## - Single window instance that follows whichever built building is selected.
## - Keeps the right-hand 本场概览 (OverviewPanel) visible at all times while viewing/operating devices.
## - Supports two modes:
##     "info"           — device name, #id, level, real running status, key parameters, and actions.
##     "repair_confirm" — direct repair / thermal-repair confirmation (cause, impact, fee, duration,
##                        balance/shortfall, confirm & cancel) with rapid-click anti-double-charge guard.

const R3 = preload("res://src/formal/ui/r3_style.gd")

signal close_requested
signal repair_confirm_requested
signal repair_submit_requested(device_id: int, expect_status: String)
signal repair_cancel_confirm_requested
signal cancel_repair_requested
signal gen_toggle_requested
signal upgrade_requested
signal move_requested
signal detail_requested

var device_id: int = 0
var mode: String = "info"
var confirm_expect_status: String = ""
var ui_scale: float = 1.0
var _submit_locked: bool = false
var _night: bool = false

## Header controls
var header_icon: TextureRect
var title_label: Label
var sub_label: Label
var close_btn: Button

## Info mode controls
var info_box: VBoxContainer
var status_label: Label
var params_grid: GridContainer
var param_caps: Array = []
var param_vals: Array = []
var extra_label: Label
var action_row: HFlowContainer
var repair_btn: Button
var cancel_repair_btn: Button
var gen_btn: Button
var upgrade_btn: Button
var move_btn: Button
var detail_btn: Button

## Repair confirm mode controls
var confirm_box: VBoxContainer
var confirm_title: Label
var confirm_reason: Label
var confirm_impact: Label
var confirm_cost: Label
var confirm_state_note: Label
var confirm_ok_btn: Button
var confirm_cancel_btn: Button

var _card_style: StyleBoxFlat
var _tile_styles: Array = []
var _confirm_banner_style: StyleBoxFlat


func _ready() -> void:
	name = "DevicePopup"
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	top_level = false
	clip_contents = true
	custom_minimum_size = Vector2(284, 0)
	size = Vector2(284, 220)
	_build_ui()
	_apply_palette(false)


func _gui_input(event: InputEvent) -> void:
	# Consume clicks and mouse wheel inside the floating popup so they never zoom or deselect the map.
	if event is InputEventMouseButton:
		accept_event()


func _build_ui() -> void:
	_card_style = StyleBoxFlat.new()
	_card_style.set_corner_radius_all(10)
	_card_style.set_border_width_all(2)
	_card_style.content_margin_left = 12
	_card_style.content_margin_right = 12
	_card_style.content_margin_top = 6
	_card_style.content_margin_bottom = 6
	_card_style.shadow_color = Color(0.0, 0.0, 0.0, 0.36)
	_card_style.shadow_size = 8
	_card_style.shadow_offset = Vector2(0, 3)
	add_theme_stylebox_override("panel", _card_style)

	var root_vb := VBoxContainer.new()
	root_vb.name = "RootVBox"
	root_vb.add_theme_constant_override("separation", 3)
	add_child(root_vb)

	# Header: icon + title/sub + close button
	var hdr := HBoxContainer.new()
	hdr.name = "Header"
	hdr.add_theme_constant_override("separation", 8)
	root_vb.add_child(hdr)

	header_icon = TextureRect.new()
	header_icon.name = "Icon"
	header_icon.custom_minimum_size = Vector2(28, 28)
	header_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	header_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	header_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	header_icon.visible = false
	hdr.add_child(header_icon)

	var hv := VBoxContainer.new()
	hv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hv.add_theme_constant_override("separation", 2)
	hdr.add_child(hv)

	title_label = Label.new()
	title_label.name = "Title"
	title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_label.custom_minimum_size.x = 160
	title_label.add_theme_font_size_override("font_size", 15)
	hv.add_child(title_label)

	sub_label = Label.new()
	sub_label.name = "Sub"
	sub_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sub_label.custom_minimum_size.x = 160
	sub_label.add_theme_font_size_override("font_size", 12)
	hv.add_child(sub_label)

	close_btn = _make_btn("CloseBtn", "×", "关闭设备信息窗（Esc 或点空地）")
	close_btn.custom_minimum_size = Vector2(28, 28)
	close_btn.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	close_btn.pressed.connect(func(): close_requested.emit())
	hdr.add_child(close_btn)

	# --- Info mode container ---
	info_box = VBoxContainer.new()
	info_box.name = "InfoBox"
	info_box.add_theme_constant_override("separation", 3)
	root_vb.add_child(info_box)

	status_label = Label.new()
	status_label.name = "StatusLabel"
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status_label.add_theme_font_size_override("font_size", 12)
	info_box.add_child(status_label)

	params_grid = GridContainer.new()
	params_grid.name = "ParamsGrid"
	params_grid.columns = 2
	params_grid.add_theme_constant_override("h_separation", 6)
	params_grid.add_theme_constant_override("v_separation", 4)
	info_box.add_child(params_grid)

	for i in 4:
		var tile := PanelContainer.new()
		tile.name = "Param%d" % i
		tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var ts := StyleBoxFlat.new()
		ts.set_corner_radius_all(6)
		ts.set_border_width_all(1)
		ts.content_margin_left = 7
		ts.content_margin_right = 7
		ts.content_margin_top = 2
		ts.content_margin_bottom = 2
		tile.add_theme_stylebox_override("panel", ts)
		_tile_styles.append(ts)
		params_grid.add_child(tile)
		var tv := HBoxContainer.new()
		tv.add_theme_constant_override("separation", 4)
		tile.add_child(tv)
		var cap := Label.new()
		cap.name = "Cap"
		cap.add_theme_font_size_override("font_size", 11)
		tv.add_child(cap)
		var val := Label.new()
		val.name = "Val"
		val.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		val.clip_text = true
		val.add_theme_font_size_override("font_size", 11)
		tv.add_child(val)
		param_caps.append(cap)
		param_vals.append(val)

	extra_label = Label.new()
	extra_label.name = "ExtraLabel"
	extra_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	extra_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	extra_label.custom_minimum_size.x = 240
	extra_label.add_theme_font_size_override("font_size", 12)
	info_box.add_child(extra_label)

	var sep := HSeparator.new()
	info_box.add_child(sep)

	action_row = HFlowContainer.new()
	action_row.name = "ActionRow"
	action_row.add_theme_constant_override("h_separation", 6)
	action_row.add_theme_constant_override("v_separation", 4)
	info_box.add_child(action_row)

	repair_btn = _make_btn("RepairBtn", "维修确认…", "打开维修确认界面")
	repair_btn.visible = false
	repair_btn.pressed.connect(func(): repair_confirm_requested.emit())
	action_row.add_child(repair_btn)

	cancel_repair_btn = _make_btn("CancelRepairBtn", "取消维修…", "取消当前维修（已付费用不退）")
	cancel_repair_btn.visible = false
	cancel_repair_btn.pressed.connect(func(): cancel_repair_requested.emit())
	action_row.add_child(cancel_repair_btn)

	gen_btn = _make_btn("GenBtn", "暂停发电", "切换该台发电机开关")
	gen_btn.visible = false
	gen_btn.pressed.connect(func(): gen_toggle_requested.emit())
	action_row.add_child(gen_btn)

	upgrade_btn = _make_btn("UpgradeBtn", "升级", "升级此设备")
	upgrade_btn.pressed.connect(func(): upgrade_requested.emit())
	action_row.add_child(upgrade_btn)

	move_btn = _make_btn("MoveBtn", "移动", "进入键盘移动（M）")
	move_btn.pressed.connect(func(): move_requested.emit())
	action_row.add_child(move_btn)

	detail_btn = _make_btn("DetailBtn", "完整参数…", "在“设备”页查看完整参数、维修记录与操作")
	detail_btn.pressed.connect(func(): detail_requested.emit())
	action_row.add_child(detail_btn)

	# --- Repair confirm mode container ---
	confirm_box = VBoxContainer.new()
	confirm_box.name = "ConfirmBox"
	confirm_box.visible = false
	confirm_box.add_theme_constant_override("separation", 6)
	root_vb.add_child(confirm_box)

	var banner := PanelContainer.new()
	banner.name = "ConfirmBanner"
	_confirm_banner_style = StyleBoxFlat.new()
	_confirm_banner_style.set_corner_radius_all(6)
	_confirm_banner_style.set_border_width_all(1)
	_confirm_banner_style.content_margin_left = 8
	_confirm_banner_style.content_margin_right = 8
	_confirm_banner_style.content_margin_top = 6
	_confirm_banner_style.content_margin_bottom = 6
	banner.add_theme_stylebox_override("panel", _confirm_banner_style)
	confirm_box.add_child(banner)

	var bv := VBoxContainer.new()
	bv.add_theme_constant_override("separation", 4)
	banner.add_child(bv)

	confirm_title = Label.new()
	confirm_title.name = "ConfirmTitle"
	confirm_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	confirm_title.custom_minimum_size.x = 220
	confirm_title.add_theme_font_size_override("font_size", 14)
	bv.add_child(confirm_title)

	confirm_reason = Label.new()
	confirm_reason.name = "ConfirmReason"
	confirm_reason.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	confirm_reason.custom_minimum_size.x = 220
	confirm_reason.add_theme_font_size_override("font_size", 13)
	bv.add_child(confirm_reason)

	confirm_impact = Label.new()
	confirm_impact.name = "ConfirmImpact"
	confirm_impact.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	confirm_impact.custom_minimum_size.x = 220
	confirm_impact.add_theme_font_size_override("font_size", 12)
	bv.add_child(confirm_impact)

	confirm_cost = Label.new()
	confirm_cost.name = "ConfirmCost"
	confirm_cost.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	confirm_cost.custom_minimum_size.x = 220
	confirm_cost.add_theme_font_size_override("font_size", 13)
	bv.add_child(confirm_cost)

	confirm_state_note = Label.new()
	confirm_state_note.name = "ConfirmStateNote"
	confirm_state_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	confirm_state_note.custom_minimum_size.x = 220
	confirm_state_note.add_theme_font_size_override("font_size", 12)
	confirm_state_note.visible = false
	bv.add_child(confirm_state_note)

	var cbtns := HBoxContainer.new()
	cbtns.name = "ConfirmButtons"
	cbtns.add_theme_constant_override("separation", 8)
	confirm_box.add_child(cbtns)

	confirm_ok_btn = _make_btn("ConfirmOkBtn", "确认维修", "按上述费用与耗时开始维修")
	confirm_ok_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	confirm_ok_btn.pressed.connect(_on_confirm_ok_pressed)
	cbtns.add_child(confirm_ok_btn)

	confirm_cancel_btn = _make_btn("ConfirmCancelBtn", "取消", "取消维修确认（不扣费）")
	confirm_cancel_btn.pressed.connect(func():
		_submit_locked = false
		repair_cancel_confirm_requested.emit())
	cbtns.add_child(confirm_cancel_btn)


func _make_btn(btn_name: String, txt: String, tip: String) -> Button:
	var b := Button.new()
	b.name = btn_name
	b.text = txt
	b.tooltip_text = tip
	b.focus_mode = Control.FOCUS_NONE
	return b


func _on_confirm_ok_pressed() -> void:
	if _submit_locked or confirm_ok_btn.disabled or device_id <= 0 or mode != "repair_confirm":
		return
	_submit_locked = true
	confirm_ok_btn.disabled = true
	repair_submit_requested.emit(device_id, confirm_expect_status)


func unlock_submit() -> void:
	_submit_locked = false


func set_skin(s: float, night: bool) -> void:
	ui_scale = clampf(s, 0.85, 1.6)
	_night = night
	_apply_palette(night)
	title_label.add_theme_font_size_override("font_size", roundi(15 * ui_scale))
	sub_label.add_theme_font_size_override("font_size", roundi(12 * ui_scale))
	status_label.add_theme_font_size_override("font_size", roundi(13 * ui_scale))
	extra_label.add_theme_font_size_override("font_size", roundi(12 * ui_scale))
	confirm_title.add_theme_font_size_override("font_size", roundi(14 * ui_scale))
	confirm_reason.add_theme_font_size_override("font_size", roundi(13 * ui_scale))
	confirm_impact.add_theme_font_size_override("font_size", roundi(12 * ui_scale))
	confirm_cost.add_theme_font_size_override("font_size", roundi(13 * ui_scale))
	confirm_state_note.add_theme_font_size_override("font_size", roundi(12 * ui_scale))
	for c in param_caps:
		c.add_theme_font_size_override("font_size", roundi(11 * ui_scale))
	for v in param_vals:
		v.add_theme_font_size_override("font_size", roundi(12 * ui_scale))
	var icon_px := roundi(28 * ui_scale)
	header_icon.custom_minimum_size = Vector2(icon_px, icon_px)
	for b in [repair_btn, cancel_repair_btn, gen_btn, upgrade_btn, move_btn, detail_btn, confirm_ok_btn, confirm_cancel_btn, close_btn]:
		b.add_theme_font_size_override("font_size", roundi(12 * ui_scale))


func _apply_palette(night: bool) -> void:
	if _card_style == null:
		return
	if night:
		_card_style.bg_color = Color("#13222B", 0.97)
		_card_style.border_color = Color("#E0A84C")
	else:
		_card_style.bg_color = Color("#182B36", 0.97)
		_card_style.border_color = Color("#E0A84C")
	title_label.add_theme_color_override("font_color", Color("#F4F8FB"))
	sub_label.add_theme_color_override("font_color", Color("#F4C86C"))
	status_label.add_theme_color_override("font_color", Color("#E4F1F8"))
	extra_label.add_theme_color_override("font_color", Color("#B9CFD9"))
	for ts in _tile_styles:
		ts.bg_color = Color("#1F3542", 0.94)
		ts.border_color = Color("#365363")
	for c in param_caps:
		c.add_theme_color_override("font_color", Color("#9CB7C4"))
	for v in param_vals:
		v.add_theme_color_override("font_color", Color("#EEF6FA"))
	_confirm_banner_style.bg_color = Color("#2A2218", 0.96)
	_confirm_banner_style.border_color = Color("#E89B48")
	confirm_title.add_theme_color_override("font_color", Color("#FFD584"))
	confirm_reason.add_theme_color_override("font_color", Color("#FFF0D8"))
	confirm_impact.add_theme_color_override("font_color", Color("#E9C9A0"))
	confirm_cost.add_theme_color_override("font_color", Color("#F7F9FB"))
	confirm_state_note.add_theme_color_override("font_color", Color("#FF8E7C"))


func open_repair_confirm(id: int, expect_status: String) -> void:
	device_id = id
	mode = "repair_confirm"
	confirm_expect_status = expect_status
	_submit_locked = false
	visible = true


func show_info_mode(id: int) -> void:
	device_id = id
	mode = "info"
	confirm_expect_status = ""
	_submit_locked = false
	visible = true


func hide_popup() -> void:
	visible = false
	device_id = 0
	mode = "info"
	confirm_expect_status = ""
	_submit_locked = false


## Populate the popup from a structured dictionary prepared by FormalMain.
## data keys:
##   id, title, sub, icon_path, status_text, status_color, params (Array of [cap, val]),
##   extra_text, is_generator, repair_visible, repair_text, repair_enabled, repair_tip,
##   cancel_repair_visible, cancel_repair_enabled, gen_visible, gen_text, gen_enabled,
##   upgrade_text, upgrade_enabled, upgrade_tip, move_enabled,
##   repair_confirm (Dictionary when mode == "repair_confirm"):
##     title, reason, impact, cost_text, ok_text, can_confirm, state_note, shortfall
func apply_data(data: Dictionary) -> void:
	if data.is_empty():
		hide_popup()
		return
	device_id = int(data.get("id", 0))
	title_label.text = str(data.get("title", ""))
	sub_label.text = str(data.get("sub", ""))
	var ipath: String = str(data.get("icon_path", ""))
	if ipath != "" and ResourceLoader.exists(ipath):
		header_icon.texture = load(ipath)
		header_icon.visible = true
	else:
		header_icon.texture = null
		header_icon.visible = false

	var is_confirm: bool = mode == "repair_confirm" and not data.get("repair_confirm", {}).is_empty()
	info_box.visible = not is_confirm
	confirm_box.visible = is_confirm

	# Always refresh info controls too so transitions back to info are instant and accurate.
	status_label.text = str(data.get("status_text", ""))
	status_label.visible = false
	if data.has("status_color"):
		status_label.add_theme_color_override("font_color", data["status_color"])
	var params: Array = data.get("params", [])
	for i in 4:
		var tile: Control = params_grid.get_child(i)
		if i < params.size():
			tile.visible = true
			param_caps[i].text = str(params[i][0])
			param_vals[i].text = str(params[i][1])
		else:
			tile.visible = false
	var extra: String = str(data.get("extra_text", ""))
	extra_label.text = extra
	extra_label.visible = extra != ""

	repair_btn.visible = bool(data.get("repair_visible", false))
	repair_btn.text = str(data.get("repair_text", "维修确认…"))
	repair_btn.disabled = not bool(data.get("repair_enabled", false))
	repair_btn.tooltip_text = str(data.get("repair_tip", ""))

	cancel_repair_btn.visible = bool(data.get("cancel_repair_visible", false))
	cancel_repair_btn.disabled = not bool(data.get("cancel_repair_enabled", false))

	gen_btn.visible = bool(data.get("gen_visible", false))
	gen_btn.text = str(data.get("gen_text", "暂停发电"))
	gen_btn.disabled = not bool(data.get("gen_enabled", false))

	upgrade_btn.text = str(data.get("upgrade_text", "升级"))
	upgrade_btn.disabled = not bool(data.get("upgrade_enabled", false))
	upgrade_btn.tooltip_text = str(data.get("upgrade_tip", ""))

	move_btn.disabled = not bool(data.get("move_enabled", false))
	detail_btn.visible = true

	if is_confirm:
		var rc: Dictionary = data["repair_confirm"]
		confirm_title.text = str(rc.get("title", "维修确认"))
		confirm_reason.text = str(rc.get("reason", ""))
		confirm_impact.text = str(rc.get("impact", ""))
		confirm_cost.text = str(rc.get("cost_text", ""))
		var snote: String = str(rc.get("state_note", ""))
		confirm_state_note.text = snote
		confirm_state_note.visible = snote != ""
		confirm_ok_btn.text = str(rc.get("ok_text", "确认维修"))
		var can_ok: bool = bool(rc.get("can_confirm", false)) and not _submit_locked
		confirm_ok_btn.disabled = not can_ok
		confirm_cancel_btn.disabled = false
	visible = true


## Position near target_rect inside bounds (MapArea local space), avoiding target_rect, avoid_rects, and peer devices.
func place_near(target_rect: Rect2, bounds: Rect2, avoid_rects: Array = [], peer_rects: Dictionary = {}) -> void:
	if not visible or bounds.size.x <= 40.0 or bounds.size.y <= 40.0:
		return
	var margin := 8.0
	var gap := 12.0
	var narrow := bounds.size.x < 540.0
	var max_w := maxf(210.0, bounds.size.x - margin * 2.0)
	var target_w: float = minf(roundf(268.0 * ui_scale), max_w) if narrow else clampf(roundf(284.0 * ui_scale), 252.0, minf(330.0, max_w))
	custom_minimum_size.x = target_w
	var inner_w := maxf(160.0, target_w - 32.0)
	extra_label.custom_minimum_size.x = inner_w
	for cl in [confirm_title, confirm_reason, confirm_impact, confirm_cost, confirm_state_note]:
		cl.custom_minimum_size.x = maxf(140.0, inner_w - 16.0)
	size.x = target_w
	var min_sz := get_combined_minimum_size()
	var w := clampf(maxf(target_w, min_sz.x), 210.0, max_w)
	var raw_h := min_sz.y if min_sz.y > 0.0 and min_sz.y < bounds.size.y else 196.0
	var h := clampf(raw_h, 130.0, maxf(150.0, bounds.size.y - margin * 2.0))
	size = Vector2(w, h)

	var min_x := bounds.position.x + margin
	var max_x := maxf(min_x, bounds.end.x - w - margin)
	var min_y := bounds.position.y + margin
	var max_y := maxf(min_y, bounds.end.y - h - margin)

	var top_y := clampf(target_rect.position.y - 24.0, min_y, max_y)
	var bot_y := clampf(target_rect.end.y - h + 24.0, min_y, max_y)
	var cx := clampf(target_rect.get_center().x - w * 0.5, min_x, max_x)
	var edge_y := min_y if target_rect.get_center().y < bounds.get_center().y else max_y
	var raw_candidates: Array = [
		Vector2(target_rect.end.x + gap, edge_y),
		Vector2(cx, target_rect.position.y - gap - h),
		Vector2(cx, min_y),
		Vector2(target_rect.position.x - gap - w, edge_y),
		Vector2(target_rect.end.x + gap, top_y),
		Vector2(target_rect.position.x - gap - w, top_y),
		Vector2(target_rect.end.x + gap, bot_y),
		Vector2(target_rect.position.x - gap - w, bot_y),
		Vector2(cx, target_rect.end.y + gap),
		Vector2(min_x, min_y),
		Vector2(max_x, min_y),
		Vector2(min_x, max_y),
		Vector2(max_x, max_y),
	]
	var all_peers: Array = peer_rects.get("all", [])
	var faulty_peers: Array = peer_rects.get("faulty", [])
	var cluster := target_rect
	for pr in all_peers:
		if pr is Rect2 and pr.size.x > 0.0 and pr.size.y > 0.0 and cluster.grow(maxf(target_rect.size.x, target_rect.size.y) * 1.25).intersects(pr):
			cluster = cluster.merge(pr)
	raw_candidates.append(Vector2(cluster.end.x + gap, edge_y))
	raw_candidates.append(Vector2(cluster.end.x + gap, top_y))
	raw_candidates.append(Vector2(cluster.end.x + gap, bot_y))
	raw_candidates.append(Vector2(cluster.position.x - gap - w, edge_y))
	raw_candidates.append(Vector2(cx, cluster.end.y + gap))
	raw_candidates.append(Vector2(cluster.position.x, cluster.end.y + gap))
	raw_candidates.append(Vector2(cx, cluster.position.y - gap - h))
	for av in avoid_rects:
		if av is Rect2 and av.size.x > 0.0 and av.size.y > 0.0:
			raw_candidates.append(Vector2(cx, av.position.y - gap - h))
			raw_candidates.append(Vector2(min_x, av.position.y - gap - h))
			raw_candidates.append(Vector2(max_x, av.position.y - gap - h))
			raw_candidates.append(Vector2(av.position.x - gap - w, min_y))
			raw_candidates.append(Vector2(av.end.x + gap, min_y))

	var map_center := bounds.get_center()
	var best_pos := Vector2(min_x, min_y)
	var best_score := 1e18
	for idx in raw_candidates.size():
		var raw_p: Vector2 = raw_candidates[idx]
		var clamped_p := Vector2(clampf(raw_p.x, min_x, max_x), clampf(raw_p.y, min_y, max_y))
		var out_dist := raw_p.distance_to(clamped_p)
		var cand := Rect2(clamped_p, Vector2(w, h))
		var score := float(idx) * 2.0 + out_dist * 40.0
		# Keep near the target while avoiding target overlap, HUD avoid_rects, and map center.
		score += cand.get_center().distance_to(target_rect.get_center()) * 0.02
		var target_ov := _overlap_area(cand, target_rect)
		score += target_ov * 180.0
		if cand.has_point(map_center):
			score += 600.0
		for av in avoid_rects:
			if av is Rect2 and av.size.x > 0.0 and av.size.y > 0.0:
				score += _overlap_area(cand, av.grow(4.0)) * 450.0
		for fp in faulty_peers:
			if fp is Rect2 and fp.size.x > 0.0 and fp.size.y > 0.0:
				score += _overlap_area(cand, fp.grow(4.0)) * 260.0
		for ap in all_peers:
			if ap is Rect2 and ap.size.x > 0.0 and ap.size.y > 0.0:
				score += _overlap_area(cand, ap.grow(4.0)) * 110.0
		if score < best_score:
			best_score = score
			best_pos = clamped_p
	position = best_pos.round()


static func _overlap_area(a: Rect2, b: Rect2) -> float:
	if not a.intersects(b):
		return 0.0
	var inter := a.intersection(b)
	return maxf(0.0, inter.size.x) * maxf(0.0, inter.size.y)
