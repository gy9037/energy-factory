extends ScrollContainer
## UI-LAYOUT-A default right column, R3 (UI-IMPL-R3 S1, mockups A-01 / A-05 / A-06 / A-INCOME-PENDING):
## "收入与供电" + field subtitle, then three cards — 当前收入 (IncomeSummary contract: latest settled
## second / 累计收入 · 近60秒), 供电路径 (SupplyPath, six Chinese function nodes with arrows) and 经营概况
## (devices, sale strategy, research points) — followed by the existing detail sections: 本场实绩, the
## host's 运营 / 扩建 controls (its own buttons, re-parented into ops_box and more_box), the device list
## and progress. Read-only: nothing here writes or simulates; values come from the published world and
## Session.view().

const World = preload("res://src/formal/model/world.gd")
const MapOverlay = preload("res://src/formal/ui/map_overlay.gd")
const Progress = preload("res://src/formal/model/progress.gd")
const Dec = preload("res://src/formal/model/dec.gd")
const IncomeSummary = preload("res://src/formal/ui/income_summary.gd")
const SupplyPath = preload("res://src/formal/ui/supply_path.gd")
const R3 = preload("res://src/formal/ui/r3_style.gd")
const UIArt = preload("res://src/formal/ui/ui_art.gd")
const FieldView = preload("res://src/formal/ui/field_view.gd")
const Commands = preload("res://src/formal/model/commands.gd")

signal build_requested
signal alert_locate_requested(device_id: int)

const FLOW := ["发电", "升压", "输电", "降压", "配电"]
const LIST_MAX := 6

var title: Label
var field_line: Label
## Income card.
var income_card: PanelContainer
var income_caption: Label
var income_icon: TextureRect
var income_value: Label
var income_unit: Label
var total_caption: Label
var total_icon: TextureRect
var total_value: Label
var income_message: Label
var income_rule: HSeparator
## Supply path card.
var path
## Issue #27: actionable abnormal / low-life device alert card with direct locate-and-repair button.
var alert_card: PanelContainer
var alert_title: Label
var alert_body: Label
var alert_btn: Button
var _alert_target_id := 0
## 经营概况 card.
var summary_card: PanelContainer
var summary_title: Label
var summary_rows := {}
## Bankrupt cards (A-11), shown instead of income / path / summary while the round is over:
## the red reason card, 本轮状态 (金币 / 收入 / 发电机 / 本轮救助) and 新一轮.
var end_card: PanelContainer
var end_title: Label
var end_body: Label
var round_card: PanelContainer
var round_title: Label
var round_rows := {}
var round_coin: TextureRect
var next_card: PanelContainer
var next_title: Label
var next_body: Label
## S1b: the old detail sections (本场实绩, 运营 / 扩建, 设备, 进度, 更多) are no longer shown in the
## right column (the information pages own them); they live in this hidden container so the host's
## controls keep their handlers and state text. Never visible.
var offstage: VBoxContainer
var device_title: Label
var device_list: VBoxContainer
var feedback_box: VBoxContainer
var ops_box: VBoxContainer
var more_box: VBoxContainer
var progress_label: Label
var tech_line: Label
var _sections: Array = []
var ui_scale := 1.0
var night := false
## R9g-2 (R9d4 §1.2): 125 / 150 at 1280 (0 = the normal layout): explicit card boxes, no column scroll.
var hz := 0
## Last refresh, for tests: {missing, flow, devices, achievements, tutorials, income, path}.
var data: Dictionary = {}


func _init() -> void:
	name = "Overview"
	horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	var v := VBoxContainer.new()
	v.name = "V"
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 10)
	add_child(v)
	var head := VBoxContainer.new()
	head.add_theme_constant_override("separation", 0)
	v.add_child(head)
	title = _label(head, "收入与供电", "Title")
	field_line = _label(head, "", "FieldLine")
	end_card = PanelContainer.new()
	end_card.name = "EndCard"
	end_card.visible = false
	v.add_child(end_card)
	var ev := VBoxContainer.new()
	end_card.add_child(ev)
	end_title = _label(ev, "资金不足以恢复经营", "EndTitle")
	end_body = R3.cjk_wrap(_label(ev, "", "EndBody"))  # R9g14b7 (B1): word-bound wrapping + R3.cjk line-break protection (STATE-BANKRUPT ；)
	round_card = PanelContainer.new()
	round_card.name = "RoundCard"
	round_card.visible = false
	v.add_child(round_card)
	var rv := VBoxContainer.new()
	rv.add_theme_constant_override("separation", 0)  # R9g: rows carry their own 36 px boxes
	round_card.add_child(rv)
	round_title = _label(rv, "本轮状态", "RoundTitle")
	for entry in [["coins", "金币"], ["income", "收入"], ["generator", "发电设备状态"], ["aid", "本轮救助"]]:
		if entry[0] != "coins":
			rv.add_child(HSeparator.new())
		var rr := HBoxContainer.new()
		rr.name = "Round_" + entry[0]
		rv.add_child(rr)
		var rc := _label(rr, entry[1], "Caption")
		rc.autowrap_mode = TextServer.AUTOWRAP_OFF
		rc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if entry[0] == "coins":
			round_coin = _icon(rr, "Coin")  # R3 S1d: coin icon on the 金币 row (A-11)
		var rval := _label(rr, "", "Value")
		rval.autowrap_mode = TextServer.AUTOWRAP_OFF
		rval.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		round_rows[entry[0]] = rval
	next_card = PanelContainer.new()
	next_card.name = "NextRoundCard"
	next_card.visible = false
	v.add_child(next_card)
	var nv := VBoxContainer.new()
	next_card.add_child(nv)
	next_title = _label(nv, "新一轮", "NextTitle")
	next_body = _label(nv, "设备与土地将重置；科技、研究点、成就与图纸保留。", "NextBody")
	# Income card.
	income_card = PanelContainer.new()
	income_card.name = "IncomeCard"
	v.add_child(income_card)
	var iv := VBoxContainer.new()
	iv.add_theme_constant_override("separation", 2)  # R9c: income card 88 min (R9d3 §1.3)
	income_card.add_child(iv)
	var r1 := HBoxContainer.new()
	r1.name = "CurrentRow"
	iv.add_child(r1)
	income_caption = _label(r1, "当前收入", "CurrentCaption")
	income_caption.autowrap_mode = TextServer.AUTOWRAP_OFF
	income_caption.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	income_icon = _icon(r1, "CurrentCoin")
	income_value = _label(r1, "—", "CurrentValue")
	income_value.autowrap_mode = TextServer.AUTOWRAP_OFF
	income_unit = _label(r1, "/秒", "CurrentUnit")
	income_unit.autowrap_mode = TextServer.AUTOWRAP_OFF
	income_rule = HSeparator.new()
	iv.add_child(income_rule)
	var r2 := HBoxContainer.new()
	r2.name = "TotalRow"
	iv.add_child(r2)
	total_caption = _label(r2, IncomeSummary.LABEL_TOTAL, "TotalCaption")
	total_caption.autowrap_mode = TextServer.AUTOWRAP_OFF
	total_caption.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	total_icon = _icon(r2, "TotalCoin")
	total_value = _label(r2, "—", "TotalValue")
	total_value.autowrap_mode = TextServer.AUTOWRAP_OFF
	income_message = R3.cjk_wrap(_label(iv, "", "IncomeMessage"))  # R9g14b7 (B1): word-bound wrapping + R3.cjk line-break protection (T-07 当前 / 售电)
	# Supply path card.
	path = SupplyPath.new()
	v.add_child(path)
	# Issue #27: abnormal / low-life device alert card (hidden when all devices are healthy).
	alert_card = PanelContainer.new()
	alert_card.name = "DeviceAlertCard"
	alert_card.visible = false
	v.add_child(alert_card)
	var av := VBoxContainer.new()
	av.add_theme_constant_override("separation", 6)
	alert_card.add_child(av)
	var ah := HBoxContainer.new()
	ah.add_theme_constant_override("separation", 6)
	av.add_child(ah)
	var adot := Panel.new()
	adot.name = "AlertDot"
	adot.custom_minimum_size = Vector2(10, 10)
	adot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var adb := StyleBoxFlat.new()
	adb.bg_color = Color("#e53935")
	adb.set_corner_radius_all(5)
	adot.add_theme_stylebox_override("panel", adb)
	ah.add_child(adot)
	alert_title = _label(ah, "设备异常提醒", "AlertTitle")
	alert_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	alert_body = R3.cjk_wrap(_label(av, "", "AlertBody"))
	alert_btn = Button.new()
	alert_btn.name = "AlertLocateBtn"
	alert_btn.text = "定位并去维修"
	alert_btn.focus_mode = Control.FOCUS_NONE
	alert_btn.pressed.connect(func():
		if _alert_target_id != 0:
			alert_locate_requested.emit(_alert_target_id))
	av.add_child(alert_btn)
	# 经营概况 card.
	summary_card = PanelContainer.new()
	summary_card.name = "SummaryCard"
	v.add_child(summary_card)
	var sv := VBoxContainer.new()
	sv.add_theme_constant_override("separation", 6)
	summary_card.add_child(sv)
	summary_title = _label(sv, "经营概况", "SummaryTitle")
	for entry in [["devices", "设备"], ["strategy", "经营策略"], ["rp", "研究点"]]:
		if entry[0] != "devices":
			sv.add_child(HSeparator.new())
		var row := HBoxContainer.new()
		row.name = "Row_" + entry[0]
		sv.add_child(row)
		var cap := _label(row, entry[1], "Caption")
		cap.autowrap_mode = TextServer.AUTOWRAP_OFF
		cap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var val := _label(row, "", "Value")
		val.autowrap_mode = TextServer.AUTOWRAP_OFF
		val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		summary_rows[entry[0]] = val
	# Old detail sections: hidden (S1b), see offstage.
	offstage = VBoxContainer.new()
	offstage.name = "Offstage"
	offstage.visible = false
	v.add_child(offstage)
	v = offstage
	feedback_box = VBoxContainer.new()
	feedback_box.name = "Feedback"
	v.add_child(feedback_box)
	_sections.append(_label(v, "运营 / 扩建", "OpsTitle"))
	ops_box = VBoxContainer.new()
	ops_box.name = "Operations"
	v.add_child(ops_box)
	device_title = _label(v, "设备", "DevicesTitle")
	_sections.append(device_title)
	device_list = VBoxContainer.new()
	device_list.name = "Devices"
	v.add_child(device_list)
	_sections.append(_label(v, "进度", "ProgressTitle"))
	progress_label = _label(v, "", "Progress")
	tech_line = _label(v, "", "Tech")
	_sections.append(_label(v, "更多", "MoreTitle"))
	more_box = VBoxContainer.new()
	more_box.name = "More"
	v.add_child(more_box)


static func _label(parent: Node, t: String, n: String) -> Label:
	var l := Label.new()
	l.name = n
	l.text = t
	l.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	parent.add_child(l)
	return l


static func _icon(parent: Node, n: String) -> TextureRect:
	var r := TextureRect.new()
	r.name = n
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(r)
	return r


## Device counts per chain stage of field fid (0 generator .. 4 distribution, 5 customer / research).
static func stage_counts(cat, eco, w: Dictionary, fid: String) -> Array:
	var n := [0, 0, 0, 0, 0, 0]
	for d in w["devices"]:
		if d["field"] == fid:
			var s := MapOverlay.chain_stage(cat, eco, d["kind"])
			if s >= 0:
				n[s] += 1
	return n


## Missing chain stage names ("" none missing) in chain order.
static func missing_stages(counts: Array) -> PackedStringArray:
	var out: PackedStringArray = []
	for i in 6:
		if counts[i] == 0:
			out.append(MapOverlay.STAGE_NAMES[i])
	return out


func set_skin(s: float, is_night: bool) -> void:
	ui_scale = s
	night = is_night
	R3.heading(title, s)
	# R9c (R9d3 §1.3): page title 16 / 600 in a 53 px title area (cards from y134 at 1280), cards 10 apart with
	# minimum heights income 88 / path 164 / summary 164 (minimums, never a clipping cap).
	title.add_theme_font_size_override("font_size", roundi(16 * s))
	title.add_theme_font_override("font", R3.bold(get_theme_default_font()))
	(get_node("V") as VBoxContainer).add_theme_constant_override("separation", roundi(10 * s))
	(get_node("V").get_child(0) as Control).custom_minimum_size.y = roundi(55 * s)
	income_card.custom_minimum_size.y = roundi(88 * s)
	path.custom_minimum_size.y = roundi(164 * s)
	summary_card.custom_minimum_size.y = roundi(164 * s)
	for l in [summary_title, round_title, next_title]:
		l.add_theme_font_override("font", R3.bold(get_theme_default_font()))
	path.title.add_theme_font_override("font", R3.bold(get_theme_default_font()))
	round_coin.texture = UIArt.texture("icon-coins", s)
	round_coin.custom_minimum_size = Vector2.ONE * roundi(14 * s)
	R3.muted(field_line, s, 12)
	for c in [summary_card, end_card, round_card, next_card]:
		R3.card(c, s, night)
	for l in [summary_title, round_title, next_title]:
		R3.heading(l, s)
	next_body.add_theme_font_size_override("font_size", roundi(13 * s))
	# R9g (R9d4 §6, 1280 / 100): 风险 88, 本轮状态 202 (title 28 + four 36 rows), 新一轮 112; titles 28.
	end_card.custom_minimum_size.y = roundi(88 * s)
	round_card.custom_minimum_size.y = roundi(202 * s)
	next_card.custom_minimum_size.y = roundi(112 * s)
	for l in [round_title, next_title, end_title]:
		l.custom_minimum_size.y = roundi(28 * s)
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	for k in round_rows:
		round_rows[k].get_parent().custom_minimum_size.y = roundi(36 * s)
		round_rows[k].add_theme_font_override("font", R3.bold(get_theme_default_font()))
	for k in round_rows:
		(round_rows[k].get_parent().get_node("Caption") as Label).add_theme_font_size_override("font_size", roundi(14 * s))
		round_rows[k].add_theme_font_size_override("font_size", roundi(14 * s))
	for l in _sections:
		R3.heading(l, s)
	for k in summary_rows:
		var row: Node = summary_rows[k].get_parent()
		(row.get_node("Caption") as Label).add_theme_font_size_override("font_size", roundi(14 * s))
		summary_rows[k].add_theme_font_size_override("font_size", roundi(14 * s))
		summary_rows[k].add_theme_font_override("font", R3.bold(get_theme_default_font()))
	for l in [summary_title, round_title, next_title, path.title, alert_title]:
		l.add_theme_font_size_override("font_size", roundi(14 * s))
	alert_title.add_theme_font_override("font", R3.bold(get_theme_default_font()))
	alert_title.add_theme_color_override("font_color", R3.TONE_TEXT["bad"])
	alert_body.add_theme_font_size_override("font_size", roundi(12 * s))
	alert_card.add_theme_stylebox_override("panel", R3.income_box("bad", s))
	alert_btn.add_theme_font_size_override("font_size", roundi(12 * s))
	R3.muted(income_caption, s, 12)
	income_value.add_theme_font_override("font", R3.bold(get_theme_default_font()))
	income_value.add_theme_font_size_override("font_size", roundi(16 * s))
	income_value.add_theme_color_override("font_color", R3.C_TEXT)
	R3.muted(income_unit, s, 11)
	R3.muted(total_caption, s, 11)
	total_value.add_theme_font_size_override("font_size", roundi(13 * s))
	income_message.add_theme_font_size_override("font_size", roundi(11 * s))
	end_title.add_theme_color_override("font_color", R3.TONE_TEXT["bad"])
	R3.heading(end_title, s)
	end_title.add_theme_color_override("font_color", R3.TONE_TEXT["bad"])
	end_body.add_theme_font_size_override("font_size", roundi(12 * s))
	end_card.add_theme_stylebox_override("panel", R3.income_box("bad", s))
	for pair in [[income_icon, 18], [total_icon, 13]]:
		pair[0].texture = UIArt.texture("icon-coins", s)
		pair[0].custom_minimum_size = Vector2.ONE * roundi(pair[1] * s)
	path.hz = hz
	path.set_skin(s, night)
	_tone(data.get("income", {}).get("tone", "idle"))
	# Explicit title + row boxes; decorative separators must not inflate the fixed end card.
	for c in round_title.get_parent().get_children():
		if c is HSeparator: c.visible = false
	if hz > 0:
		_apply_hz()
	elif is_inside_tree() and get_viewport_rect().size.x >= 1600:
		_apply_wide()



## R9g-2 (R9d4 §1.2 / §4 / §6): 1280 at UI 125 / 150 — page title y68 / h28 (22 / 24), note h22, first card y128,
## cards 10 apart; 收入 128 (current y8 / h28, 累计 y36 / h28, status y72 / h48), 路径 176, 概况 184 (title 28,
## rows 32, labels and values 16 / 18); A-11: 风险 112, 本轮状态 184, 新一轮 184. Text never shrinks below the role.
func _apply_hz() -> void:
	var big := hz == 150
	var body := 18 if big else 16
	var card_t := 20 if big else 18
	var sec := 16 if big else 14
	title.add_theme_font_size_override("font_size", 24 if big else 22)
	title.add_theme_font_override("font", R3.tight(R3.bold(get_theme_default_font()), 24 if big else 22))
	title.custom_minimum_size.y = 28
	vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER  # R9d4 §1.2: the cards fit; no column scroll bar
	field_line.add_theme_font_size_override("font_size", sec)
	field_line.add_theme_font_override("font", R3.tight(get_theme_default_font(), sec))
	field_line.custom_minimum_size.y = 22
	(get_node("V").get_child(0) as Control).custom_minimum_size.y = 50
	(get_node("V") as VBoxContainer).add_theme_constant_override("separation", 10)
	income_card.custom_minimum_size.y = 128
	path.custom_minimum_size.y = 176
	summary_card.custom_minimum_size.y = 184
	end_card.custom_minimum_size.y = 112
	round_card.custom_minimum_size.y = 184
	next_card.custom_minimum_size.y = 184
	# 收入
	var iv: VBoxContainer = income_card.get_child(0)
	iv.add_theme_constant_override("separation", 0)
	income_rule.visible = false
	for r in [income_caption.get_parent(), total_caption.get_parent()]:
		(r as Control).custom_minimum_size.y = 28
	income_caption.add_theme_font_size_override("font_size", sec)
	total_caption.add_theme_font_size_override("font_size", sec)
	income_value.add_theme_font_size_override("font_size", 20 if big else 18)
	income_unit.add_theme_font_size_override("font_size", sec)
	total_value.add_theme_font_size_override("font_size", body)
	income_message.add_theme_font_size_override("font_size", sec)
	income_message.custom_minimum_size.y = 56
	income_message.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	for pair in [[income_icon, 20 if big else 18], [total_icon, 18 if big else 16]]:
		pair[0].custom_minimum_size = Vector2.ONE * pair[1]
	# 概况 / 本轮状态 / 新一轮
	for box in [summary_title.get_parent(), round_title.get_parent()]:
		box.add_theme_constant_override("separation", 0)
		for c in box.get_children():
			if c is HSeparator:
				c.visible = false
	for l in [summary_title, round_title, next_title, end_title]:
		l.add_theme_font_size_override("font_size", card_t)
		l.custom_minimum_size.y = 32 if l == summary_title else 28
	for k in summary_rows:
		var row: Control = summary_rows[k].get_parent()
		row.custom_minimum_size.y = 32
		(row.get_node("Caption") as Label).add_theme_font_size_override("font_size", body)
		summary_rows[k].add_theme_font_size_override("font_size", body)
	for k in round_rows:
		round_rows[k].get_parent().custom_minimum_size.y = 32
		(round_rows[k].get_parent().get_node("Caption") as Label).add_theme_font_size_override("font_size", body)
		round_rows[k].add_theme_font_size_override("font_size", body)
	for l in [next_body, end_body]:
		l.add_theme_font_size_override("font_size", sec)
	round_coin.custom_minimum_size = Vector2.ONE * (18 if big else 16)
	for c in [summary_card, end_card, round_card, next_card]:
		var sb: StyleBox = c.get_theme_stylebox("panel").duplicate()
		sb.content_margin_top = 8
		sb.content_margin_bottom = 8
		c.add_theme_stylebox_override("panel", sb)


func _apply_wide() -> void:
	var i := 2 if ui_scale > 1.2 else (1 if ui_scale > 1.05 else 0)
	var fs: int = [16, 18, 20][i]
	for rows_ in [summary_rows, round_rows]:
		for l in rows_.values():
			l.add_theme_font_size_override("font_size", fs)
			l.get_parent().get_node("Caption").add_theme_font_size_override("font_size", fs)
	for l in [summary_title, round_title, next_title, end_title, path.title]:
		l.add_theme_font_size_override("font_size", [16, 18, 20][i])
	title.add_theme_font_size_override("font_size", [18, 22, 24][i])
	for l in [income_caption, total_caption, income_value, total_value, income_message]:
		l.add_theme_font_size_override("font_size", fs)
	for l in [next_body, end_body]:
		l.add_theme_font_size_override("font_size", fs)
	end_card.custom_minimum_size.y = [104, 112, 120][i]
	round_card.custom_minimum_size.y = [224, 232, 240][i]
	next_card.custom_minimum_size.y = [128, 144, 160][i]
	(get_node("V") as VBoxContainer).add_theme_constant_override("separation", 10)
	(get_node("V").get_child(0) as Control).custom_minimum_size.y = 55
	for c in [end_card, round_card, next_card]:
		var sb: StyleBox = c.get_theme_stylebox("panel").duplicate()
		sb.content_margin_top = 8; sb.content_margin_bottom = 8
		c.add_theme_stylebox_override("panel", sb)

func _tone(tone: String) -> void:
	var ib: StyleBox = R3.income_box(tone, ui_scale)
	if hz > 0:  # R9d4 §1.2: income padding 8 left / right, rows from y8
		ib.content_margin_left = 8
		ib.content_margin_right = 8
		ib.content_margin_top = 8
		ib.content_margin_bottom = 0
	income_card.add_theme_stylebox_override("panel", ib)
	income_message.add_theme_color_override("font_color", R3.TONE_TEXT["bad"] if tone == "bad" else R3.C_TEXT)


## 发电机 row of A-11: 运行中 if any generator of the field is generating, else the most severe B04
## condition (寿命耗尽 / 热损坏 …), 已暂停 when the field is paused, 无发电机 when there is none.
## R9b (A1-P2-01): once the round has stopped it never asserts a current 运行中: 本轮已停止, plus the most severe
## recorded condition as 最后记录 when there is one.
static func generator_text(w: Dictionary, fid: String, fr: Dictionary, stopped := false) -> String:
	var gens: Array = w["devices"].filter(func(d): return d["field"] == fid and d["status"] != null)
	if gens.is_empty():
		return "无发电机"
	if stopped:
		for d in gens:
			var sm: Array = FieldView.status_modes(d)
			if not sm.is_empty():
				return "%s · 最后记录：%s" % [MapOverlay.STOPPED_TEXT, FieldView.MODE_TEXT[sm[0]]]
		return MapOverlay.STOPPED_TEXT
	for d in gens:
		if FieldView.generating(d, fr):
			return "运行中"
	for d in gens:
		var ms: Array = FieldView.status_modes(d)
		if not ms.is_empty():
			return FieldView.MODE_TEXT[ms[0]]
	return "本场暂停发电" if fr["paused"] else "待机"


## v = Session.view(fid, 0) (may be {} when unavailable); state = Session.state.
func refresh(cat, eco, w: Dictionary, fid: String, history: Dictionary, v := {}, state := "ready") -> void:
	if cat == null or w.is_empty():
		return
	var counts := stage_counts(cat, eco, w, fid)
	var miss := missing_stages(counts)
	var fr := World.field_rec(w, fid)
	var mine: Array = w["devices"].filter(func(d): return d["field"] == fid)
	# Income card (contract in IncomeSummary).
	var inc := IncomeSummary.summarize(v, mine.size(), Array(miss))
	income_value.text = inc["current"]
	income_unit.visible = true
	income_icon.visible = inc["current"] != IncomeSummary.DASH
	total_value.text = inc["total"]
	total_icon.visible = inc["total"] != IncomeSummary.DASH
	R3.cjk_text(income_message, inc["message"])
	_tone(inc["tone"])
	var over: bool = state == "bankrupt"
	title.text = "本轮已结束" if over else "收入与供电"
	for c in [end_card, round_card, next_card]:
		c.visible = over
	for c in [income_card, path, summary_card]:
		c.visible = not over
	var aid: bool = int(w.get("first_aid_used", 0)) != 0
	var gen := generator_text(w, fid, fr, over or MapOverlay.round_stopped(w))
	if over:
		# A-11: only real fields — wallet, aid flag, generator states. Income after bankruptcy is not
		# settled any more: "—" (never a fake 0).
		# R9g14b8 (W2): "，本轮救助已使用" (was "（本轮救助已使用）": "用）；" could not break and left 2.3 em at 1920@125).
		R3.cjk_text(end_body, "本轮已破产，经营停止%s；设备与场地保持可查看。" % ("，本轮救助已使用" if aid else ""))
		round_rows["coins"].text = IncomeSummary.coins_int(Dec.coins_floor_C(World.coins_uC(w)))
		round_rows["income"].text = "— /秒"
		round_rows["generator"].text = gen
		round_rows["aid"].text = "已使用" if aid else "未使用"
	# Supply path.
	path.refresh(cat, eco, w, fid)
	# Issue #27: device alert card with direct locate/repair entry.
	_refresh_alert_card(cat, w, fid, over)
	# 经营概况.
	summary_rows["devices"].text = "%d 台" % mine.size()
	summary_rows["strategy"].text = "科研优先" if fr["priority"] == "research" else "售电优先"
	summary_rows["rp"].text = "%s 研究点" % IncomeSummary.coins_int(Dec.parse(w["rp_uRP"])["v"] / 1000000)
	# Detail sections.
	device_title.text = "设备 · %d" % mine.size()
	for c in device_list.get_children():
		device_list.remove_child(c)
		c.queue_free()
	var rows: Array = []
	for d in mine.slice(0, LIST_MAX):
		var st: Array = MapOverlay.status_text(d, fr, MapOverlay.round_stopped(w))
		var l := Label.new()
		l.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
		l.text = "#%d %s %s · %s" % [d["id"], d["kind"], cat.kinds[d["kind"]]["name"], st[0]]
		device_list.add_child(l)
		rows.append(l.text)
	if mine.size() > LIST_MAX:
		var more := Label.new()
		more.text = "另有 %d 台（见“设备”页）" % (mine.size() - LIST_MAX)
		device_list.add_child(more)
	elif mine.is_empty():
		var none := Label.new()
		none.text = "本场还没有设备"
		device_list.add_child(none)
	var a: int = history.get("achievements", []).size()
	var t: int = history.get("tutorials", []).size()
	progress_label.text = "成就 %d／%d · 教程 %d／%d" % [a, Progress.ACH_IDS.size(), t, Progress.TUT_IDS.size()]
	data = {"missing": Array(miss), "flow": counts.slice(0, 5), "devices": rows, "achievements": a, "tutorials": t,
		"income": inc, "path": path.model.duplicate(true), "path_summary": SupplyPath.summary(path.model)}


func _refresh_alert_card(cat, w: Dictionary, fid: String, over: bool) -> void:
	if over or cat == null or w.is_empty():
		alert_card.visible = false
		_alert_target_id = 0
		return
	var alerts: Array = []
	for d in w["devices"]:
		var ms := FieldView.status_modes_with_cat(cat, d)
		if ms.is_empty():
			continue
		var m0: String = ms[0]
		if not m0 in ["heat-broken", "normal-expired", "overheat", "low-life"]:
			continue
		var sev := ["heat-broken", "normal-expired", "overheat", "low-life"].find(m0)
		alerts.append({"d": d, "mode": m0, "sev": sev, "same_field": d["field"] == fid})
	if alerts.is_empty():
		alert_card.visible = false
		_alert_target_id = 0
		return
	alerts.sort_custom(func(a, b):
		if a["sev"] != b["sev"]:
			return a["sev"] < b["sev"]
		if a["same_field"] != b["same_field"]:
			return a["same_field"]
		return a["d"]["id"] < b["d"]["id"])
	var top: Dictionary = alerts[0]
	_alert_target_id = int(top["d"]["id"])
	var has_urgent: bool = top["mode"] in ["heat-broken", "normal-expired"]
	alert_card.add_theme_stylebox_override("panel", R3.income_box("bad" if has_urgent else "warn", ui_scale))
	alert_title.add_theme_color_override("font_color", R3.TONE_TEXT["bad"] if has_urgent else R3.TONE_TEXT["warn"])
	alert_title.text = "设备异常提醒（%d）" % alerts.size()
	var lines: PackedStringArray = []
	for i in mini(alerts.size(), 3):
		var item: Dictionary = alerts[i]
		var d: Dictionary = item["d"]
		var nm: String = cat.kinds[d["kind"]]["name"]
		var ftag := "" if item["same_field"] else ("[%s] " % d["field"])
		var m: String = item["mode"]
		var st_str: String = ("寿命预警（剩 %d%%）" % FieldView.life_pct(cat, d)) if m == "low-life" else FieldView.MODE_TEXT[m]
		var q_str := ""
		if m in ["low-life", "normal-expired", "heat-broken"]:
			var q: Dictionary = Commands.repair_quote(cat, d)
			var fee_c: int = int(q["fee_C"])
			var dur_s: int = int(q["dur_s"])
			var coins_c: int = int(World.coins_uC(w) / Dec.UC_PER_C)
			if m == "low-life":
				q_str = " · 预计维修 %d 金/%d 秒" % [fee_c, dur_s]
			elif coins_c < fee_c:
				q_str = " · 维修 %d 金/%d 秒（还差 %d 金）" % [fee_c, dur_s, fee_c - coins_c]
			else:
				q_str = " · 维修 %d 金/%d 秒" % [fee_c, dur_s]
		lines.append("%s#%d %s · %s%s" % [ftag, d["id"], nm, st_str, q_str])
	if alerts.size() > 3:
		lines.append("另有 %d 台异常设备，可在「设备」页查看" % (alerts.size() - 3))
	R3.cjk_text(alert_body, "\n".join(lines))
	alert_btn.text = "定位并去维修（#%d）" % _alert_target_id if has_urgent else "定位异常设备（#%d）" % _alert_target_id
	alert_card.visible = true
