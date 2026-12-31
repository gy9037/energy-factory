extends "res://src/formal/ui/confirm_dialog.gd"
## V0.1.3 #24: Offline Bill card-based modal with in-report direct actions.
## Historical offline settlement income (Gold & RP cards) is immutable once settled;
## in-report repair/restart actions only update live current balance and device status.
## Legacy `info` (RecoveryInfo) text is preserved hidden in structured mode for test compatibility.

const Feedback = preload("res://src/formal/ui/operating_feedback.gd")
const Reasons = preload("res://src/formal/ui/reasons.gd")
const World = preload("res://src/formal/model/world.gd")
const Commands = preload("res://src/formal/model/commands.gd")
const Thermal = preload("res://src/formal/model/thermal.gd")

signal retry_requested
signal repair_requested(device_id: int, expect_status: String)
signal restart_requested(device_id: int)
signal locate_requested(device_id: int)

var retry_btn: Button
var _last_state := "saved"
var _last_seq := -1
var _last_prev_seq := -1
var _last_err := ""

var _structured_mode := false
var _records: Array = []
var _tracked_ids: Array[int] = []
var _tracked_meta: Dictionary = {} # id -> {kind, name, field}
var _pending_action_ids: Dictionary = {} # id -> true (anti-double-click lock)
var _action_feedback: Dictionary = {} # id -> {text, tone}
var _details_expanded := false

var _body_box: VBoxContainer
var _cards_root: VBoxContainer
var _dur_card: PanelContainer
var _away_val: Label
var _eff_val: Label
var _trunc_panel: PanelContainer
var _trunc_lbl: Label
var _income_grid: GridContainer
var _gold_card: PanelContainer
var _gold_val: Label
var _gold_tag: Label
var _gold_sub: Label
var _rp_card: PanelContainer
var _rp_val: Label
var _rp_tag: Label
var _rp_sub: Label
var _live_bar: PanelContainer
var _live_coins_lbl: Label
var _live_rp_lbl: Label
var _live_note_lbl: Label
var _dev_hdr_lbl: Label
var _dev_badge_lbl: Label
var _dev_list: VBoxContainer
var _details_toggle: Button
var _details_panel: PanelContainer
var _details_lbl: Label
var _save_strip: PanelContainer
var _save_lbl: Label

var _last_live_ctx: Dictionary = {}


func _ready() -> void:
	super._ready()
	if dim != null:
		dim.mouse_filter = Control.MOUSE_FILTER_STOP
	info.name = "RecoveryInfo"
	cancel_btn.hide()
	retry_btn = Button.new()
	retry_btn.name = "RecoveryRetry"
	retry_btn.text = "重试保存"
	retry_btn.visible = false
	retry_btn.pressed.connect(func(): retry_requested.emit())
	var footer := ok_btn.get_parent()
	if footer != null:
		footer.add_child(retry_btn)
		footer.move_child(retry_btn, ok_btn.get_index())
	confirmed.connect(func(_tag): close())
	_build_structured_ui()
	_fit()


func _build_structured_ui() -> void:
	_body_box = VBoxContainer.new()
	_body_box.name = "RecoveryBody"
	_body_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body_box.add_theme_constant_override("separation", 10)
	_scroll.remove_child(info)
	_scroll.add_child(_body_box)
	_body_box.add_child(info)

	_cards_root = VBoxContainer.new()
	_cards_root.name = "RecoveryCards"
	_cards_root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cards_root.add_theme_constant_override("separation", 10)
	_cards_root.visible = false
	_body_box.add_child(_cards_root)

	# 1. Top Duration Strip
	_dur_card = PanelContainer.new()
	_dur_card.name = "DurationStrip"
	_dur_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cards_root.add_child(_dur_card)
	var dv := VBoxContainer.new()
	dv.add_theme_constant_override("separation", 6)
	_dur_card.add_child(dv)
	var drow := HBoxContainer.new()
	drow.add_theme_constant_override("separation", 14)
	dv.add_child(drow)
	var clk := TextureRect.new()
	clk.name = "ClockIcon"
	clk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	clk.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	clk.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	drow.add_child(clk)
	var away_box := VBoxContainer.new()
	away_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	away_box.add_theme_constant_override("separation", 2)
	drow.add_child(away_box)
	var away_cap := Label.new()
	away_cap.name = "AwayCaption"
	away_cap.text = "离开时长"
	away_box.add_child(away_cap)
	_away_val = Label.new()
	_away_val.name = "AwayValue"
	away_box.add_child(_away_val)
	var eff_box := VBoxContainer.new()
	eff_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	eff_box.add_theme_constant_override("separation", 2)
	drow.add_child(eff_box)
	var eff_cap := Label.new()
	eff_cap.name = "EffectiveCaption"
	eff_cap.text = "实际计入时长"
	eff_box.add_child(eff_cap)
	_eff_val = Label.new()
	_eff_val.name = "EffectiveValue"
	eff_box.add_child(_eff_val)

	_trunc_panel = PanelContainer.new()
	_trunc_panel.name = "TruncationNotice"
	_trunc_panel.visible = false
	dv.add_child(_trunc_panel)
	_trunc_lbl = Label.new()
	_trunc_lbl.name = "TruncationText"
	_trunc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_trunc_panel.add_child(_trunc_lbl)

	# 2. Dual Side-by-Side Independent Income Cards (Gold & Purple)
	_income_grid = GridContainer.new()
	_income_grid.name = "IncomeGrid"
	_income_grid.columns = 2
	_income_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_income_grid.add_theme_constant_override("h_separation", 10)
	_income_grid.add_theme_constant_override("v_separation", 10)
	_cards_root.add_child(_income_grid)

	_gold_card = _make_income_card("GoldIncomeCard", "本次离线金币", "GoldIcon")
	_gold_val = _gold_card.find_child("AmountValue", true, false)
	_gold_tag = _gold_card.find_child("SignBadge", true, false)
	_gold_sub = _gold_card.find_child("SubCaption", true, false)
	_income_grid.add_child(_gold_card)

	_rp_card = _make_income_card("RpIncomeCard", "本次离线研究点", "RpIcon")
	_rp_val = _rp_card.find_child("AmountValue", true, false)
	_rp_tag = _rp_card.find_child("SignBadge", true, false)
	_rp_sub = _rp_card.find_child("SubCaption", true, false)
	_income_grid.add_child(_rp_card)

	# 3. Live Balance Bar (updates independently of historical bill)
	_live_bar = PanelContainer.new()
	_live_bar.name = "LiveBalanceBar"
	_live_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cards_root.add_child(_live_bar)
	var lbv := VBoxContainer.new()
	lbv.add_theme_constant_override("separation", 3)
	_live_bar.add_child(lbv)
	var lbh := HBoxContainer.new()
	lbh.add_theme_constant_override("separation", 12)
	lbv.add_child(lbh)
	var lcap := Label.new()
	lcap.name = "LiveBalanceCaption"
	lcap.text = "当前实时余额"
	lcap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbh.add_child(lcap)
	_live_coins_lbl = Label.new()
	_live_coins_lbl.name = "LiveCoinsValue"
	lbh.add_child(_live_coins_lbl)
	_live_rp_lbl = Label.new()
	_live_rp_lbl.name = "LiveRpValue"
	lbh.add_child(_live_rp_lbl)
	_live_note_lbl = Label.new()
	_live_note_lbl.name = "LiveBalanceNote"
	_live_note_lbl.text = "历史离线收益已计入存档且不再变动；下方操作仅实时更新余额与设备状态。"
	_live_note_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbv.add_child(_live_note_lbl)

	# 4. Per-Device Dynamic Cards Section
	var dev_hdr := HBoxContainer.new()
	dev_hdr.name = "DeviceSectionHeader"
	dev_hdr.add_theme_constant_override("separation", 8)
	_cards_root.add_child(dev_hdr)
	_dev_hdr_lbl = Label.new()
	_dev_hdr_lbl.name = "DeviceSectionTitle"
	_dev_hdr_lbl.text = "设备状态与现场处理"
	_dev_hdr_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dev_hdr.add_child(_dev_hdr_lbl)
	_dev_badge_lbl = Label.new()
	_dev_badge_lbl.name = "DeviceSectionBadge"
	dev_hdr.add_child(_dev_badge_lbl)

	_dev_list = VBoxContainer.new()
	_dev_list.name = "DeviceList"
	_dev_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_dev_list.add_theme_constant_override("separation", 8)
	_cards_root.add_child(_dev_list)

	# 5. Save Persistence Strip
	_save_strip = PanelContainer.new()
	_save_strip.name = "SaveStateStrip"
	_save_strip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cards_root.add_child(_save_strip)
	_save_lbl = Label.new()
	_save_lbl.name = "SaveStateText"
	_save_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_save_strip.add_child(_save_lbl)

	# 6. Collapsible Details Section (collapsed by default)
	_details_toggle = Button.new()
	_details_toggle.name = "DetailsToggle"
	_details_toggle.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_details_toggle.text = "展开结算明细 ▸"
	_details_toggle.pressed.connect(_on_toggle_details)
	_cards_root.add_child(_details_toggle)

	_details_panel = PanelContainer.new()
	_details_panel.name = "DetailsPanel"
	_details_panel.visible = false
	_details_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cards_root.add_child(_details_panel)
	_details_lbl = Label.new()
	_details_lbl.name = "DetailsText"
	_details_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_details_panel.add_child(_details_lbl)


func _make_income_card(card_name: String, caption_text: String, icon_name: String) -> PanelContainer:
	var card := PanelContainer.new()
	card.name = card_name
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	card.add_child(v)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 8)
	v.add_child(top)
	var ic := TextureRect.new()
	ic.name = icon_name
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(ic)
	var cap := Label.new()
	cap.name = "CardCaption"
	cap.text = caption_text
	cap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(cap)
	var tag_lbl := Label.new()
	tag_lbl.name = "SignBadge"
	top.add_child(tag_lbl)
	var val := Label.new()
	val.name = "AmountValue"
	val.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(val)
	var sub := Label.new()
	sub.name = "SubCaption"
	sub.text = "历史账单 · 已入账"
	v.add_child(sub)
	return card


func _on_toggle_details() -> void:
	_details_expanded = not _details_expanded
	if _details_panel != null:
		_details_panel.visible = _details_expanded
	if _details_toggle != null:
		_details_toggle.text = "收起结算明细 ▾" if _details_expanded else "展开结算明细 ▸"
	_fit_body()


static func human_duration_cn(sec: int) -> String:
	var s := maxi(0, sec)
	if s < 60:
		return "%d 秒" % s
	var h := s / 3600
	var m := (s % 3600) / 60
	var rem := s % 60
	if h > 0:
		if m > 0:
			return "%d 小时 %d 分钟" % [h, m]
		return "%d 小时" % h
	if rem > 0:
		return "%d 分 %d 秒" % [m, rem]
	return "%d 分钟" % m


static func _signed_class(raw_u: String) -> String:
	var trimmed := raw_u.strip_edges()
	if trimmed.is_empty() or trimmed == "0" or trimmed == "-0" or trimmed == "+0":
		return "zero"
	if trimmed.begins_with("-"):
		return "neg"
	var digits := trimmed.lstrip("+-0")
	return "zero" if digits.is_empty() else "pos"


static func _offline_cap_hours(world: Dictionary) -> int:
	var res: Array = world.get("researched", [])
	if "T5-02" in res:
		return 24
	if "T3-02" in res:
		return 16
	return 8


static func title_for_state(save_state: String, seq: int = -1, prev_saved_seq: int = -1) -> String:
	var has_prev := prev_saved_seq >= 0 and seq > prev_saved_seq
	if save_state == "syncing":
		if has_prev:
			return "离线账单（第 %d 代已保存，第 %d 代正在同步…）" % [prev_saved_seq, seq]
		return ("离线账单（第 %d 代正在同步保存…）" % seq) if seq >= 0 else "离线账单（正在同步保存…）"
	if save_state == "failed":
		if has_prev:
			return "离线账单（第 %d 代已保存，第 %d 代同步失败，请重试）" % [prev_saved_seq, seq]
		return ("离线账单（第 %d 代同步失败，请重试）" % seq) if seq >= 0 else "离线账单（同步失败，请重试）"
	return ("离线账单（已计入存档 · 第 %d 代）" % seq) if seq >= 0 else "离线账单（已计入存档）"


## Legacy raw-text entry point (kept 100% compatible with existing modal/layer tests).
func show_report(lines: PackedStringArray, save_state: String = "saved", seq: int = -1, err: String = "", prev_saved_seq: int = -1) -> void:
	_structured_mode = false
	_records = []
	_tracked_ids.clear()
	_tracked_meta.clear()
	_pending_action_ids.clear()
	_action_feedback.clear()
	_last_live_ctx = {}
	if info != null:
		info.visible = true
	if _cards_root != null:
		_cards_root.visible = false
	var was_open := visible
	_last_state = save_state
	_last_seq = seq
	_last_prev_seq = prev_saved_seq
	_last_err = err
	var hdr := title_for_state(save_state, seq, prev_saved_seq)
	open("recovery", hdr, lines, "知道了")
	if retry_btn != null:
		retry_btn.visible = save_state == "failed"
		retry_btn.disabled = false
	if not was_open:
		if save_state == "failed" and retry_btn != null:
			retry_btn.grab_focus()
		else:
			ok_btn.grab_focus()


## V0.1.3 #24 structured entry point: renders card-based bill + live in-report device actions.
func show_structured_report(records: Array, lines: PackedStringArray, live_ctx: Dictionary,
		save_state: String = "saved", seq: int = -1, err: String = "", prev_saved_seq: int = -1) -> void:
	var was_open := visible
	_structured_mode = true
	_records = records.duplicate(true)
	_last_live_ctx = live_ctx
	if not was_open:
		_details_expanded = false
		_tracked_ids.clear()
		_tracked_meta.clear()
		_pending_action_ids.clear()
		_action_feedback.clear()
	_last_state = save_state
	_last_seq = seq
	_last_prev_seq = prev_saved_seq
	_last_err = err
	var hdr := title_for_state(save_state, seq, prev_saved_seq)
	open("recovery", hdr, lines, "知道了")
	if info != null:
		info.visible = false
	if _cards_root != null:
		_cards_root.visible = true
	if _details_panel != null:
		_details_panel.visible = _details_expanded
	if _details_toggle != null:
		_details_toggle.text = "收起结算明细 ▾" if _details_expanded else "展开结算明细 ▸"
	_render_historical_bill(live_ctx)
	_render_save_strip(save_state, seq, err, prev_saved_seq)
	_render_live_section(live_ctx)
	if retry_btn != null:
		retry_btn.visible = save_state == "failed"
		retry_btn.disabled = false
	_fit()
	if not was_open:
		if save_state == "failed" and retry_btn != null:
			retry_btn.grab_focus()
		else:
			ok_btn.grab_focus()


func update_save_state(lines: PackedStringArray, save_state: String, seq: int = -1, err: String = "", prev_saved_seq: int = -1) -> void:
	if not visible:
		return
	var changed := save_state != _last_state or seq != _last_seq or prev_saved_seq != _last_prev_seq or err != _last_err or info.text != "\n".join(lines)
	if not changed:
		return
	_last_state = save_state
	_last_seq = seq
	_last_prev_seq = prev_saved_seq
	_last_err = err
	title.text = title_for_state(save_state, seq, prev_saved_seq)
	info.text = "\n".join(lines)
	if _structured_mode:
		_render_save_strip(save_state, seq, err, prev_saved_seq)
		_render_details_text(_last_live_ctx)
	if retry_btn != null:
		retry_btn.visible = save_state == "failed"
		retry_btn.disabled = false
	_fit_body()


## Refresh ONLY live balance and per-device cards (never modifies historical offline income cards).
func refresh_live_state(live_ctx: Dictionary) -> void:
	if not visible or not _structured_mode:
		return
	_last_live_ctx = live_ctx
	_render_live_section(live_ctx)
	_fit_body()


## Clear pending double-click lock for a device once command result returns, and show inline feedback.
func finish_device_action(device_id: int, ok: bool, message: String, live_ctx: Dictionary) -> void:
	_pending_action_ids.erase(device_id)
	if not message.is_empty():
		var prev_ok := _action_feedback.has(device_id) and str(_action_feedback[device_id].get("tone", "")) == "ok"
		if ok or not prev_ok:
			_action_feedback[device_id] = {"text": message, "tone": "ok" if ok else "bad"}
	if visible and _structured_mode:
		_last_live_ctx = live_ctx
		_render_live_section(live_ctx)
		_fit_body()


func _render_historical_bill(live_ctx: Dictionary) -> void:
	var tot := Feedback.totals(_records)
	var eff_s: int = int(tot.get("ticks", 0))
	var drop_s: int = int(tot.get("dropped_ticks", 0))
	var trunc_ms: int = int(tot.get("trunc_ms", 0))
	var trunc_s: int = ceili(float(trunc_ms) / 1000.0) if trunc_ms > 0 else 0
	var credit_ms_sum := 0
	var has_credit := false
	for r in _records:
		if r.has("credit_ms"):
			credit_ms_sum += int(r["credit_ms"])
			has_credit = true
	var credit_s: int = roundi(float(credit_ms_sum) / 1000.0) if has_credit else (eff_s + drop_s)
	var away_s: int = maxi(eff_s + drop_s, credit_s + trunc_s)

	_away_val.text = human_duration_cn(away_s)
	_eff_val.text = human_duration_cn(eff_s)

	var trunc_notes: PackedStringArray = []
	var world: Dictionary = live_ctx.get("world", {})
	if trunc_s > 0:
		var cap_h := _offline_cap_hours(world)
		trunc_notes.append("超出当前离线计入上限（%d 小时），未计入部分（%s）已自动截断。" % [cap_h, human_duration_cn(trunc_s)])
	if drop_s > 0:
		trunc_notes.append("本轮因资金耗尽提前停止结算，剩余 %s 未计入。" % human_duration_cn(drop_s))
	_trunc_panel.visible = not trunc_notes.is_empty()
	_trunc_lbl.text = "\n".join(trunc_notes)

	# Dual independent income cards (immutable snapshot from _records)
	var coins_raw := str(tot.get("coins_uC", "0"))
	var rp_raw := str(tot.get("rp_uRP", "0"))
	var c_cls := _signed_class(coins_raw)
	var r_cls := _signed_class(rp_raw)
	var c_txt := Feedback.fixed(coins_raw, 6, true)
	var r_txt := Feedback.fixed(rp_raw, 6, true)

	_gold_val.text = ("%s 金币" % c_txt) if c_cls != "zero" else "0 金币"
	_gold_tag.text = "盈利" if c_cls == "pos" else ("净支出" if c_cls == "neg" else "无变化")
	_gold_card.set_meta("sign_cls", c_cls)

	_rp_val.text = ("%s 研究点" % r_txt) if r_cls != "zero" else "0 研究点"
	_rp_tag.text = "增长" if r_cls == "pos" else ("净支出" if r_cls == "neg" else "无变化")
	_rp_card.set_meta("sign_cls", r_cls)

	_render_details_text(live_ctx)


func _render_details_text(live_ctx: Dictionary) -> void:
	var tot := Feedback.totals(_records)
	var eff_s: int = int(tot.get("ticks", 0))
	var drop_s: int = int(tot.get("dropped_ticks", 0))
	var trunc_ms: int = int(tot.get("trunc_ms", 0))
	var trunc_s: int = ceili(float(trunc_ms) / 1000.0) if trunc_ms > 0 else 0
	var away_s: int = eff_s + drop_s + trunc_s
	var lines: PackedStringArray = [
		"结算批次：%d 笔；离开时长 %s，实际计入 %s。" % [maxi(1, _records.size()), human_duration_cn(away_s), human_duration_cn(eff_s)],
	]
	if trunc_s > 0:
		lines.append("离线时长截断：%s 未计入（上限 %d 小时）。" % [human_duration_cn(trunc_s), _offline_cap_hours(live_ctx.get("world", {}))])
	if drop_s > 0:
		lines.append("提前停止结算：剩余 %s 未计入。" % human_duration_cn(drop_s))
	if int(tot.get("repairs", 0)) > 0:
		lines.append("离线期间维修完工：%d 次。" % int(tot["repairs"]))
	if int(tot.get("heat_broken", 0)) > 0:
		lines.append("离线期间过热停机：%d 台。" % int(tot["heat_broken"]))
	if int(tot.get("first_aid", 0)) > 0:
		lines.append("资金应急支援：%d 次。" % int(tot["first_aid"]))
	if int(tot.get("bankrupt", 0)) > 0:
		lines.append("本轮状态：已触发资金耗尽停机，可开启新一轮。")
	if lines.size() == 1:
		lines.append("离线期间未触发维修、过热停机或资金异常。")
	_details_lbl.text = "\n".join(lines)


func _render_save_strip(save_state: String, seq: int, err: String, prev_saved_seq: int) -> void:
	var seq_tag := ("第 %d 代" % seq) if seq >= 0 else "当前存档"
	var has_prev := prev_saved_seq >= 0 and seq > prev_saved_seq
	if save_state == "syncing":
		if has_prev:
			_save_lbl.text = "上一笔离线账单（第 %d 代）已落盘，最新进度（第 %d 代）正在同步中，请稍候…（“知道了”仅关闭窗口）" % [prev_saved_seq, seq]
		else:
			_save_lbl.text = "离线账单正在同步至持久存档（%s），请稍候…（“知道了”仅关闭窗口）" % seq_tag
		_save_strip.set_meta("tone", "warn")
	elif save_state == "failed":
		var err_sfx := ("：" + err) if not err.is_empty() else ""
		if has_prev:
			_save_lbl.text = "上一笔离线账单（第 %d 代）已落盘，最新进度（第 %d 代）同步失败%s，请点击「重试保存」确认后再关闭。" % [prev_saved_seq, seq, err_sfx]
		else:
			_save_lbl.text = "存档同步失败（%s%s），请点击「重试保存」确认落盘后再关闭。" % [seq_tag, err_sfx]
		_save_strip.set_meta("tone", "bad")
	else:
		_save_lbl.text = "以上离线收益已自动计入存档%s，无需手动领取；关闭或重看不会重复结算。" % (("（%s）" % seq_tag) if seq >= 0 else "")
		_save_strip.set_meta("tone", "ok")


func _render_live_section(live_ctx: Dictionary) -> void:
	var world: Dictionary = live_ctx.get("world", {})
	var cat = live_ctx.get("cat")
	var editable_now: bool = bool(live_ctx.get("editable", false))
	var session_state: String = str(live_ctx.get("session_state", "ready"))

	# Live balance bar
	if not world.is_empty():
		var c_str := Feedback.fixed(str(world.get("coins_uC", "0")), 6, false)
		var r_str := Feedback.fixed(str(world.get("rp_uRP", "0")), 6, false)
		_live_coins_lbl.text = "%s 金币" % c_str
		_live_rp_lbl.text = "%s 研究点" % r_str
	else:
		_live_coins_lbl.text = "-- 金币"
		_live_rp_lbl.text = "-- 研究点"

	# Collect relevant devices (abnormal, repairing, paused generators, plus any previously tracked IDs)
	var dev_map: Dictionary = {}
	var order_ids: Array[int] = []
	if not world.is_empty() and cat != null:
		for d in world.get("devices", []):
			var id: int = int(d["id"])
			dev_map[id] = d
			var role: String = str(cat.kinds.get(d["kind"], {}).get("role", ""))
			if role != "generator":
				continue
			var st: String = str(d.get("status", "ok"))
			var rep = d.get("repair")
			var gen_on: bool = bool(d.get("gen_on", true))
			var needs_attention := (st == "heat_broken" or st == "normal_expired" or rep != null or not gen_on)
			if needs_attention:
				if not (id in _tracked_ids):
					_tracked_ids.append(id)
				_tracked_meta[id] = {
					"kind": str(d["kind"]),
					"name": str(cat.kinds.get(d["kind"], {}).get("name", d["kind"])),
					"field": str(d.get("field", "F01")),
				}
	for id in _tracked_ids:
		if not (id in order_ids):
			order_ids.append(id)

	# Clear existing device cards
	for c in _dev_list.get_children():
		_dev_list.remove_child(c)
		c.queue_free()

	var s := get_theme_default_font_size() / 16.0
	if order_ids.is_empty():
		_dev_badge_lbl.text = "运行平稳"
		_dev_badge_lbl.add_theme_color_override("font_color", R3.TONE_TEXT["ok"])
		var clean_card := PanelContainer.new()
		clean_card.name = "NoAnomalyCard"
		clean_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		clean_card.add_theme_stylebox_override("panel", R3.flat(Color("#152E28"), Color("#3C705B"), s, 8, Vector4(12, 10, 12, 10)))
		var ch := HBoxContainer.new()
		ch.add_theme_constant_override("separation", 10)
		clean_card.add_child(ch)
		var ic := TextureRect.new()
		ic.texture = UIArt.texture("icon-check", s)
		ic.custom_minimum_size = Vector2.ONE * roundi(20 * s)
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ch.add_child(ic)
		var lbl := Label.new()
		lbl.name = "NoAnomalyText"
		lbl.text = "离线期间无设备停机或待处理异常，全场运行平稳。"
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.add_theme_font_size_override("font_size", roundi(14 * s))
		lbl.add_theme_color_override("font_color", R3.TONE_TEXT["ok"])
		ch.add_child(lbl)
		_dev_list.add_child(clean_card)
		return

	var pending_count := 0
	for id in order_ids:
		var d: Dictionary = dev_map.get(id, {})
		if not d.is_empty():
			var st: String = str(d.get("status", "ok"))
			var rep = d.get("repair")
			var gen_on: bool = bool(d.get("gen_on", true))
			if st != "ok" or rep != null or not gen_on:
				pending_count += 1
		var card := _build_device_card(id, d, world, cat, editable_now, session_state, s)
		_dev_list.add_child(card)

	if pending_count > 0:
		_dev_badge_lbl.text = "%d 台待处理" % pending_count
		_dev_badge_lbl.add_theme_color_override("font_color", R3.TONE_TEXT["warn"])
	else:
		_dev_badge_lbl.text = "已全部处理"
		_dev_badge_lbl.add_theme_color_override("font_color", R3.TONE_TEXT["ok"])


func _has_adjacent_buildable_cell(cat, world: Dictionary, d: Dictionary) -> bool:
	if cat == null or world.is_empty() or d.is_empty():
		return true
	var fid_str := str(d["field"])
	var occ: Dictionary = {}
	for other in world.get("devices", []):
		if str(other["field"]) != fid_str:
			continue
		for cell in World.placed_cells(cat, str(other["kind"]), int(other["x"]), int(other["y"]), int(other["rot"])):
			occ[cell] = true
	for cell in World.placed_cells(cat, str(d["kind"]), int(d["x"]), int(d["y"]), int(d["rot"])):
		for dir in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var nb: Vector2i = cell + dir
			if not occ.has(nb) and World.land(cat, world, fid_str, nb.x, nb.y)["state"] == "buildable":
				return true
	return false


func _build_device_card(id: int, d: Dictionary, world: Dictionary, cat, editable_now: bool, session_state: String, s: float) -> PanelContainer:
	var card := PanelContainer.new()
	card.name = "DeviceCard_%d" % id
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var meta: Dictionary = _tracked_meta.get(id, {})
	var d_name: String = str(meta.get("name", "发电设备"))
	var d_field: String = str(meta.get("field", "F01"))
	if not d.is_empty() and cat != null:
		d_name = str(cat.kinds.get(d["kind"], {}).get("name", d_name))
		d_field = str(d.get("field", d_field))

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	card.add_child(v)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 8)
	v.add_child(top)
	var title_lbl := Label.new()
	title_lbl.name = "DeviceTitle"
	title_lbl.text = "#%d %s · %s" % [id, d_name, d_field]
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_lbl.add_theme_font_override("font", R3.bold(get_theme_default_font()))
	title_lbl.add_theme_font_size_override("font_size", roundi(14 * s))
	title_lbl.add_theme_color_override("font_color", R3.C_TEXT)
	top.add_child(title_lbl)

	var pill := Label.new()
	pill.name = "StatusPill"
	pill.add_theme_font_size_override("font_size", roundi(12 * s))
	top.add_child(pill)

	var desc := Label.new()
	desc.name = "DeviceDesc"
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.add_theme_font_size_override("font_size", roundi(13 * s))
	desc.add_theme_color_override("font_color", R3.C_MUTED)
	v.add_child(desc)

	var pending_lock: bool = _pending_action_ids.has(id)

	# Case A: Device already sold or demolished
	if d.is_empty():
		card.add_theme_stylebox_override("panel", R3.flat(Color("#172229"), Color("#334550"), s, 8, Vector4(12, 10, 12, 10)))
		pill.text = "已出售/拆除"
		pill.add_theme_color_override("font_color", R3.C_MUTED)
		desc.text = "该设备已出售或拆除，无需在报告内继续处理。"
		_append_action_feedback(v, id, s)
		return card

	var st: String = str(d.get("status", "ok"))
	var rep = d.get("repair")
	var gen_on: bool = bool(d.get("gen_on", true))
	var heat_mH: int = int(d.get("heat_mH", 0))
	var overheated := heat_mH > Thermal.OVERHEAT_MH
	var field_rec := World.field_rec(world, d_field)
	var auto_on: bool = bool(field_rec.get("auto_maint", false))

	# Case B: Repair in progress
	if rep != null:
		card.add_theme_stylebox_override("panel", R3.flat(Color("#242A1E"), Color("#7B8A4E"), s, 8, Vector4(12, 10, 12, 10)))
		var is_th := str(rep.get("kind", "normal")) == "thermal"
		var rem_s: int = maxi(0, int(rep.get("end_t", 0)) - int(world.get("t", 0)))
		pill.text = "热修中 · 剩 %d 秒" % rem_s if is_th else "维修中 · 剩 %d 秒" % rem_s
		pill.add_theme_color_override("font_color", R3.TONE_TEXT["warn"])
		var txt := "正在执行%s（已付 %d 金币），预计剩余 %d 秒完成。" % ["高温专项维修" if is_th else "常规维修", int(rep.get("paid_C", 0)), rem_s]
		if is_th:
			txt += "维修过程不降温，完工后将保持暂停状态，届时可直接免费复机。"
		desc.text = txt
		_append_action_feedback(v, id, s)
		return card

	# Case C: Healthy & running (resolved)
	if st == "ok" and gen_on:
		card.add_theme_stylebox_override("panel", R3.flat(Color("#152D26"), Color("#3D745C"), s, 8, Vector4(12, 10, 12, 10)))
		pill.text = "已恢复运行"
		pill.add_theme_color_override("font_color", R3.TONE_TEXT["ok"])
		desc.text = "已由本场自动维护修复并恢复发电。" if auto_on else "设备状态正常，当前已恢复发电运行。"
		_append_action_feedback(v, id, s)
		return card

	var actions := HFlowContainer.new()
	actions.name = "ActionRow"
	actions.add_theme_constant_override("h_separation", 8)
	actions.add_theme_constant_override("v_separation", 6)
	v.add_child(actions)

	# Case D: Healthy & paused (e.g. post-thermal repair waiting for restart)
	if st == "ok" and not gen_on:
		var adj_cool := Commands.adjacent_coolers(cat, world, d_field, str(d["kind"]), int(d["x"]), int(d["y"]), int(d["rot"]))
		if not overheated:
			card.add_theme_stylebox_override("panel", R3.flat(Color("#1A2D33"), Color("#4B8B9E"), s, 8, Vector4(12, 10, 12, 10)))
			pill.text = "待复机 · 温度安全"
			pill.add_theme_color_override("font_color", Color("#8FDCAA"))
			desc.text = "维修已完成且当前温度安全（%s 热量），当前处于暂停状态，可直接免费复机恢复发电。" % Feedback.amount(heat_mH)
			var rbtn := Button.new()
			rbtn.name = "RestartBtn_%d" % id
			rbtn.text = "处理中…" if pending_lock else "免费复机"
			rbtn.disabled = pending_lock or not editable_now
			R3.primary(rbtn, s, Vector4(12, 5, 12, 5))
			rbtn.add_theme_font_size_override("font_size", roundi(13 * s))
			rbtn.pressed.connect(func(): _trigger_restart(id))
			actions.add_child(rbtn)
			if not editable_now:
				_append_reason_label(v, _non_editable_reason(session_state), s)
		else:
			card.add_theme_stylebox_override("panel", R3.flat(Color("#362618"), Color("#B87E3E"), s, 8, Vector4(12, 10, 12, 10)))
			pill.text = "待复机 · 仍偏热"
			pill.add_theme_color_override("font_color", R3.TONE_TEXT["warn"])
			var has_space := _has_adjacent_buildable_cell(cat, world, d)
			var space_hint := "周边暂无空位，可前往地图调整布局。" if not has_space else "可前往地图在相邻格补充散热设施。"
			desc.text = "当前温度 %s 热量（高于 100 热量），直接复机仍会加速寿命损耗。%s" % [Feedback.amount(heat_mH), space_hint]
			if adj_cool.is_empty() or overheated:
				var lbtn := Button.new()
				lbtn.name = "LocateBtn_%d" % id
				lbtn.text = "前往地图布置散热" if has_space else "前往地图调整位置"
				R3.button(lbtn, s, Vector4(12, 5, 12, 5))
				lbtn.add_theme_font_size_override("font_size", roundi(13 * s))
				lbtn.pressed.connect(func(): locate_requested.emit(id))
				actions.add_child(lbtn)
			var rbtn := Button.new()
			rbtn.name = "RestartBtn_%d" % id
			rbtn.text = "处理中…" if pending_lock else "仍要免费复机"
			rbtn.disabled = pending_lock or not editable_now
			R3.button(rbtn, s, Vector4(12, 5, 12, 5))
			rbtn.add_theme_font_size_override("font_size", roundi(13 * s))
			rbtn.pressed.connect(func(): _trigger_restart(id))
			actions.add_child(rbtn)
			if not editable_now:
				_append_reason_label(v, _non_editable_reason(session_state), s)
		_append_action_feedback(v, id, s)
		return card

	# Case E: Broken (heat_broken or normal_expired)
	var is_heat := st == "heat_broken"
	var q := Commands.repair_quote(cat, d)
	var fee_C: int = int(q["fee_C"])
	var dur_s: int = int(q["dur_s"])
	var reasons := Commands.repair_reasons(cat, world, id, st)
	var can_repair := editable_now and reasons.is_empty() and not pending_lock

	if is_heat:
		card.add_theme_stylebox_override("panel", R3.flat(Color("#361E20"), Color("#BE625B"), s, 8, Vector4(12, 10, 12, 10)))
		pill.text = "过热停机"
		pill.add_theme_color_override("font_color", R3.TONE_TEXT["bad"])
		desc.text = "原因：运行期间温度超过 100 热量且寿命归零停机，当前已停止发电。\n热修费用：%d 金币 · 耗时：%d 秒。说明：维修不降温，修完后保持暂停，需查看温度后手动免费复机。" % [fee_C, dur_s]
	else:
		card.add_theme_stylebox_override("panel", R3.flat(Color("#322619"), Color("#B48341"), s, 8, Vector4(12, 10, 12, 10)))
		pill.text = "寿命耗尽停机"
		pill.add_theme_color_override("font_color", R3.TONE_TEXT["warn"])
		var auto_note := "（本场已开启自动维护，资金充足时将自动处理）" if auto_on else ""
		desc.text = "原因：运行寿命归零停机，当前已停止发电。%s\n常规维修费用：%d 金币 · 耗时：%d 秒，修完后自动恢复运行。" % [auto_note, fee_C, dur_s]

	var rep_btn := Button.new()
	rep_btn.name = "RepairBtn_%d" % id
	rep_btn.text = "提交中…" if pending_lock else (("确认热修 · %d 金币" % fee_C) if is_heat else ("确认维修 · %d 金币" % fee_C))
	rep_btn.disabled = not can_repair
	R3.primary(rep_btn, s, Vector4(12, 5, 12, 5))
	rep_btn.add_theme_font_size_override("font_size", roundi(13 * s))
	rep_btn.pressed.connect(func(): _trigger_repair(id, st))
	actions.add_child(rep_btn)

	# Locate button ONLY when cooling/relocation is needed (heat_broken or overheated)
	if is_heat or overheated:
		var adj_cool := Commands.adjacent_coolers(cat, world, d_field, str(d["kind"]), int(d["x"]), int(d["y"]), int(d["rot"]))
		var has_space := _has_adjacent_buildable_cell(cat, world, d)
		if adj_cool.is_empty() or overheated:
			var lbtn := Button.new()
			lbtn.name = "LocateBtn_%d" % id
			lbtn.text = "前往地图布置散热" if has_space else "前往地图调整位置"
			R3.button(lbtn, s, Vector4(12, 5, 12, 5))
			lbtn.add_theme_font_size_override("font_size", roundi(13 * s))
			lbtn.pressed.connect(func(): locate_requested.emit(id))
			actions.add_child(lbtn)
			if not has_space:
				_append_reason_label(v, "提示：该设备周边暂无相邻空位，如需降温请前往地图调整位置。", s, "SpaceHint")

	# Show concrete blocking reason if cannot repair
	if not editable_now:
		_append_reason_label(v, _non_editable_reason(session_state), s)
	elif not reasons.is_empty():
		var rtxt := Reasons.join(cat, reasons)
		if not rtxt.is_empty():
			_append_reason_label(v, rtxt, s)

	_append_action_feedback(v, id, s)
	return card


func _trigger_repair(id: int, expect_status: String) -> void:
	if _pending_action_ids.has(id):
		return
	_pending_action_ids[id] = true
	_render_live_section(_last_live_ctx)
	repair_requested.emit(id, expect_status)


func _trigger_restart(id: int) -> void:
	if _pending_action_ids.has(id):
		return
	_pending_action_ids[id] = true
	_render_live_section(_last_live_ctx)
	restart_requested.emit(id)


static func _non_editable_reason(session_state: String) -> String:
	if session_state == "readonly":
		return "当前存档处于只读状态，接管后可直接在报告内处理。"
	if session_state == "bankrupt":
		return "本轮资金已耗尽，暂不可维修或复机，请开启新一轮。"
	if session_state == "halted":
		return "存档同步暂停中，请先点击「重试保存」恢复后再操作。"
	return "当前状态暂不可执行操作。"


static func _format_repair_reasons(reasons: Array) -> String:
	var parts: PackedStringArray = []
	for r in reasons:
		var code := str(r.get("code", ""))
		if code == "COINS_SHORT":
			parts.append("金币不足：还差 %s 金币" % str(r.get("need", "")))
		elif code == "ALREADY_REPAIRING":
			parts.append("该设备正在维修中")
		elif code == "NOT_BROKEN":
			parts.append("该设备无需维修")
		elif code == "STATUS_CHANGED":
			parts.append("设备状态已更新，请查看最新状态")
	return "；".join(parts)


func _append_reason_label(parent: VBoxContainer, text: String, s: float, node_name: String = "BlockReason") -> void:
	var lbl := Label.new()
	lbl.name = node_name
	lbl.text = text
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.add_theme_font_size_override("font_size", roundi(12 * s))
	lbl.add_theme_color_override("font_color", R3.TONE_TEXT["bad"])
	parent.add_child(lbl)


func _append_action_feedback(parent: VBoxContainer, id: int, s: float) -> void:
	if not _action_feedback.has(id):
		return
	var fb: Dictionary = _action_feedback[id]
	var lbl := Label.new()
	lbl.name = "ActionFeedback"
	lbl.text = str(fb.get("text", ""))
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.add_theme_font_size_override("font_size", roundi(12 * s))
	var tone := str(fb.get("tone", "ok"))
	lbl.add_theme_color_override("font_color", R3.TONE_TEXT.get(tone, R3.C_TEXT))
	parent.add_child(lbl)


func _fit() -> void:
	super._fit()
	if box == null or _cards_root == null:
		return
	var s := get_theme_default_font_size() / 16.0
	var bw := minf(760.0 * s, maxf(320.0, size.x - 48.0))
	box.custom_minimum_size = Vector2(bw, 0)
	if icon != null:
		icon.texture = UIArt.texture("icon-operations", s)
	if _income_grid != null:
		_income_grid.columns = 1 if bw < 460.0 * s else 2
	if retry_btn != null:
		retry_btn.add_theme_font_size_override("font_size", roundi(15 * s))
		R3.button(retry_btn, s, Vector4(14, 6, 14, 6))
	_style_structured_ui(s)
	_fit_body.call_deferred()


func _style_structured_ui(s: float) -> void:
	if _dur_card == null:
		return
	_dur_card.add_theme_stylebox_override("panel", R3.flat(Color("#15242E"), Color("#304754"), s, 9, Vector4(14, 10, 14, 10)))
	var clk := _dur_card.find_child("ClockIcon", true, false) as TextureRect
	if clk != null:
		clk.texture = UIArt.texture("icon-clock", s)
		clk.custom_minimum_size = Vector2.ONE * roundi(22 * s)
	for cap_name in ["AwayCaption", "EffectiveCaption"]:
		var lbl := _dur_card.find_child(cap_name, true, false) as Label
		if lbl != null:
			R3.muted(lbl, s, 12)
	for val_lbl in [_away_val, _eff_val]:
		if val_lbl != null:
			val_lbl.add_theme_font_override("font", R3.bold(get_theme_default_font()))
			val_lbl.add_theme_font_size_override("font_size", roundi(16 * s))
			val_lbl.add_theme_color_override("font_color", R3.C_TEXT)
	if _trunc_panel != null:
		_trunc_panel.add_theme_stylebox_override("panel", R3.flat(Color("#362816"), Color("#B9813A"), s, 6, Vector4(10, 6, 10, 6)))
	if _trunc_lbl != null:
		_trunc_lbl.add_theme_font_size_override("font_size", roundi(12 * s))
		_trunc_lbl.add_theme_color_override("font_color", R3.TONE_TEXT["warn"])

	# Gold Income Card styling
	var c_cls := str(_gold_card.get_meta("sign_cls", "pos"))
	var g_edge := Color("#D8A24A") if c_cls != "neg" else Color("#C9605A")
	_gold_card.add_theme_stylebox_override("panel", R3.grad(Color("#2D2516"), Color("#1C170E"), g_edge, s, 10, Vector4(14, 12, 14, 12)))
	var g_ic := _gold_card.find_child("GoldIcon", true, false) as TextureRect
	if g_ic != null:
		g_ic.texture = UIArt.texture("icon-coins", s)
		g_ic.custom_minimum_size = Vector2.ONE * roundi(22 * s)
	var g_cap := _gold_card.find_child("CardCaption", true, false) as Label
	if g_cap != null:
		g_cap.add_theme_font_size_override("font_size", roundi(13 * s))
		g_cap.add_theme_color_override("font_color", Color("#E8C98A"))
	_gold_val.add_theme_font_override("font", R3.bold(get_theme_default_font()))
	_gold_val.add_theme_font_size_override("font_size", roundi(22 * s))
	_gold_val.add_theme_color_override("font_color", Color("#F5CE7C") if c_cls == "pos" else (R3.TONE_TEXT["bad"] if c_cls == "neg" else R3.C_MUTED))
	_gold_tag.add_theme_font_size_override("font_size", roundi(12 * s))
	_gold_tag.add_theme_color_override("font_color", R3.TONE_TEXT["ok"] if c_cls == "pos" else (R3.TONE_TEXT["bad"] if c_cls == "neg" else R3.C_MUTED))
	R3.muted(_gold_sub, s, 11)

	# Purple RP Income Card styling
	var r_cls := str(_rp_card.get_meta("sign_cls", "pos"))
	var r_edge := Color("#9A7BE6") if r_cls != "neg" else Color("#C9605A")
	_rp_card.add_theme_stylebox_override("panel", R3.grad(Color("#241C36"), Color("#171225"), r_edge, s, 10, Vector4(14, 12, 14, 12)))
	var r_ic := _rp_card.find_child("RpIcon", true, false) as TextureRect
	if r_ic != null:
		r_ic.texture = UIArt.texture("icon-rp", s)
		r_ic.custom_minimum_size = Vector2.ONE * roundi(22 * s)
	var r_cap := _rp_card.find_child("CardCaption", true, false) as Label
	if r_cap != null:
		r_cap.add_theme_font_size_override("font_size", roundi(13 * s))
		r_cap.add_theme_color_override("font_color", Color("#C9B4FA"))
	_rp_val.add_theme_font_override("font", R3.bold(get_theme_default_font()))
	_rp_val.add_theme_font_size_override("font_size", roundi(22 * s))
	_rp_val.add_theme_color_override("font_color", Color("#D2BEFF") if r_cls == "pos" else (R3.TONE_TEXT["bad"] if r_cls == "neg" else R3.C_MUTED))
	_rp_tag.add_theme_font_size_override("font_size", roundi(12 * s))
	_rp_tag.add_theme_color_override("font_color", Color("#C9B4FA") if r_cls == "pos" else (R3.TONE_TEXT["bad"] if r_cls == "neg" else R3.C_MUTED))
	R3.muted(_rp_sub, s, 11)

	# Live balance bar
	_live_bar.add_theme_stylebox_override("panel", R3.flat(Color("#132028"), Color("#2A3D47"), s, 7, Vector4(12, 8, 12, 8)))
	var lcap := _live_bar.find_child("LiveBalanceCaption", true, false) as Label
	if lcap != null:
		R3.muted(lcap, s, 12)
	_live_coins_lbl.add_theme_font_override("font", R3.bold(get_theme_default_font()))
	_live_coins_lbl.add_theme_font_size_override("font_size", roundi(13 * s))
	_live_coins_lbl.add_theme_color_override("font_color", Color("#F0C775"))
	_live_rp_lbl.add_theme_font_override("font", R3.bold(get_theme_default_font()))
	_live_rp_lbl.add_theme_font_size_override("font_size", roundi(13 * s))
	_live_rp_lbl.add_theme_color_override("font_color", Color("#C9B4FA"))
	R3.muted(_live_note_lbl, s, 11)

	# Device section header
	_dev_hdr_lbl.add_theme_font_override("font", R3.bold(get_theme_default_font()))
	_dev_hdr_lbl.add_theme_font_size_override("font_size", roundi(14 * s))
	_dev_hdr_lbl.add_theme_color_override("font_color", R3.C_TEXT)
	_dev_badge_lbl.add_theme_font_size_override("font_size", roundi(12 * s))

	# Save strip
	var st_tone := str(_save_strip.get_meta("tone", "ok"))
	_save_strip.add_theme_stylebox_override("panel", R3.flat(R3.TONE_BG.get(st_tone, R3.TONE_BG["idle"]), R3.TONE_EDGE.get(st_tone, R3.TONE_EDGE["idle"]), s, 7, Vector4(10, 7, 10, 7)))
	_save_lbl.add_theme_font_size_override("font_size", roundi(12 * s))
	_save_lbl.add_theme_color_override("font_color", R3.TONE_TEXT.get(st_tone, R3.C_TEXT))

	# Collapsible details
	R3.button(_details_toggle, s, Vector4(10, 5, 10, 5))
	_details_toggle.add_theme_font_size_override("font_size", roundi(13 * s))
	_details_panel.add_theme_stylebox_override("panel", R3.flat(Color("#121D24"), Color("#293A44"), s, 7, Vector4(12, 8, 12, 8)))
	_details_lbl.add_theme_font_size_override("font_size", roundi(12 * s))
	_details_lbl.add_theme_color_override("font_color", R3.C_MUTED)


func _measure_body() -> void:
	if not is_inside_tree():
		return
	if not _structured_mode:
		super._measure_body()
		return
	var s := get_theme_default_font_size() / 16.0
	var cap := maxf(80.0 * s, size.y - 48.0 - 180.0 * s)
	var content_h := _cards_root.get_combined_minimum_size().y + 12.0 * s
	_scroll.custom_minimum_size.y = clampf(content_h, 120.0 * s, cap)
