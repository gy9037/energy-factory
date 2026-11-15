extends PanelContainer
## Selection / build / move detail panel (FT-03 minimal version; FT-08 redoes the information
## layer). The host composes the text; this panel only lays it out. Buttons never take keyboard
## focus, so they do not cancel a keyboard move on the map. M1 adds the generator row (repair,
## cancel repair, 暂停发电/恢复发电) and a separate heat-risk warning line. FT09 B04 adds the state
## rows (icon + Chinese text per real condition, setting, repair progress or storage flow); an
## animated row (storage flow) steps its frames on a visual clock unless reduced_motion.
## UI-LAYOUT-A A2 (mockups A-selected / A-build): hero (icon, name, level · status), a 2x2 stat grid,
## the 电网连接 (selected) or 放置规则 (build) section, then the full detail text; the actions are
## grouped 升级 / 维修·暂停 / 定位·移动 below the scroll. show_detail() fills the A2 parts; show_info()
## clears them, so the old callers keep their old panel.

signal move_requested
signal clear_requested
signal repair_requested
signal cancel_repair_requested
signal gen_toggle_requested
signal upgrade_requested
signal locate_requested
signal build_cancel_requested
## R3 S2: the long detail / locate / repair history live on the 设备 page.
signal detail_requested
signal risk_detail_requested(full_text: String)
## R3 S3 (BUILD-LOCKED): 前往研究 for the locked kind's technology.
signal research_requested
signal build_confirm_requested

var title: Label
var body: Label
var problems: Label
var warn: Label
var hint: Label
var move_btn: Button
var clear_btn: Button
var repair_btn: PriceButton
var cancel_repair_btn: Button
var gen_btn: Button
var upgrade_btn: Button
var locate_btn: Button
var states: VBoxContainer
## A2 parts.
var hero_icon: TextureRect
var hero_sub: Label
var stats_grid: GridContainer
var stat_caps: Array = []
var stat_vals: Array = []
var section_title: Label
var section_body: Label
var details_title: Label
var actions_title: Label
## Last show_detail() input, for tests ({} when the plain panel is shown).
var detail: Dictionary = {}
var reduced_motion := false
var ui_scale := 1.0
var _rows: Array = []
## [TextureRect, frame paths, fps] of the animated rows.
var _anim: Array = []
var _anim_t := 0.0
var _small: Array = []
## UI-IMPL-R3 S1 (A-02 / A-03): 底座占地 card (logical footprint chip + highlight note) and the 供电路径
## card of the current field, shown when show_detail() gets a "footprint" entry.
const SupplyPath = preload("res://src/formal/ui/supply_path.gd")
const R3 = preload("res://src/formal/ui/r3_style.gd")
const MoneyLabel = preload("res://src/formal/ui/money_label.gd")
const PriceButton = preload("res://src/formal/ui/price_button.gd")
var foot_card: PanelContainer
var foot_title: Label
var foot_chip: Label
var foot_note: Label
## R9g-2 (R9d4 §1.2): 1280 at UI 125 / 150 (0 = normal layout).
var hz := 0
var warn_link: Button
var details_scroll: ScrollContainer
var warn_full := ""
var path
## R3 S1b: device parameter card (3 columns) and the footer (S2: 设备详情… replaces the 更多 toggle).
var params_card: PanelContainer
## R9c: the heat-risk box inside the params card (radius 6, #8E7548 / #423822, text #F3D39A, padding 8, 12 px).
var warn_box: PanelContainer
var warn_gap: Control
var params_title: Label
var params_grid: GridContainer
var param_caps: Array = []
var param_vals: Array = []
var footer: HBoxContainer
var hero_coin: TextureRect
var detail_btn: Button
## R3 S3 locked-kind parts: the amber reason card, the 全部条件 card, the footer buttons.
var lock_card: PanelContainer
var lock_title: Label
var lock_body: Label
var conds_card: PanelContainer
var conds_title: Label
var cond_rows := {}
var research_btn: Button
var place_btn: Button
var footer_sep: HSeparator
var cancel_build_btn: Button
var confirm_build_btn: Button
var _gen: Dictionary = {}


func _ready() -> void:
	var v := VBoxContainer.new()
	add_child(v)
	var hero := HBoxContainer.new()
	hero.name = "Hero"
	v.add_child(hero)
	hero_icon = TextureRect.new()
	hero_icon.name = "HeroIcon"
	hero_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hero_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hero_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hero_icon.visible = false
	hero.add_child(hero_icon)
	var hv := VBoxContainer.new()
	hv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hv.add_theme_constant_override("separation", 0)
	hero.add_child(hv)
	var title_row := HBoxContainer.new()
	title_row.name = "TitleRow"
	hv.add_child(title_row)
	title = Label.new()
	title.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_row.add_child(title)
	detail_btn = Button.new()
	detail_btn.name = "DetailBtn"
	detail_btn.text = "设备详情…"
	detail_btn.flat = true
	detail_btn.focus_mode = Control.FOCUS_NONE
	detail_btn.tooltip_text = "在“设备”页查看这台设备的完整信息、维修与定位"
	detail_btn.visible = false
	detail_btn.pressed.connect(func(): detail_requested.emit())
	# R9g (R9d3 §1.3, A3a P2-02): 设备详情… is a text link in the 设备参数 title row (added below).
	hero_sub = Label.new()
	hero_sub.name = "HeroSub"
	hero_sub.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	hero_sub.add_theme_color_override("font_color", Color(0.98, 0.78, 0.36))
	hero_sub.visible = false
	var sub_row := HBoxContainer.new()
	sub_row.name = "SubRow"
	hv.add_child(sub_row)
	hero_coin = TextureRect.new()
	hero_coin.name = "HeroCoin"
	hero_coin.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hero_coin.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hero_coin.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hero_coin.visible = false
	sub_row.add_child(hero_coin)
	hero_sub.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sub_row.add_child(hero_sub)
	# Details and long risk explanations may scroll; repair/pause actions stay in view.
	var scroll := ScrollContainer.new()
	details_scroll = scroll
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)
	R3.whole_lines(scroll)  # R9g14b7 (B2): first screen ends on a whole line (FLOW-CANCEL-REPAIR ✓ 正常)
	var details := VBoxContainer.new()
	details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(details)
	foot_card = PanelContainer.new()
	foot_card.name = "FootprintCard"
	foot_card.visible = false
	details.add_child(foot_card)
	var fv := VBoxContainer.new()
	foot_card.add_child(fv)
	foot_title = Label.new()
	foot_title.name = "FootTitle"
	foot_title.text = "底座占地"
	fv.add_child(foot_title)
	var fh := HBoxContainer.new()
	fh.add_theme_constant_override("separation", 12)
	fv.add_child(fh)
	foot_chip = Label.new()
	foot_chip.name = "FootChip"
	foot_chip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	foot_chip.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	fh.add_child(foot_chip)
	foot_note = Label.new()
	foot_note.name = "FootNote"
	foot_note.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	foot_note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	foot_note.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	fh.add_child(foot_note)
	params_card = PanelContainer.new()
	params_card.name = "ParamsCard"
	params_card.visible = false
	details.add_child(params_card)
	var pv := VBoxContainer.new()
	params_card.add_child(pv)
	var params_head := HBoxContainer.new()
	params_head.name = "ParamsHead"
	pv.add_child(params_head)
	params_title = Label.new()
	params_title.name = "ParamsTitle"
	params_title.text = "设备参数"
	params_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	params_title.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	params_head.add_child(params_title)
	detail_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	params_head.add_child(detail_btn)
	params_grid = GridContainer.new()
	params_grid.columns = 3
	params_grid.add_theme_constant_override("h_separation", 12)
	pv.add_child(params_grid)
	# R9c (R9d3 §4.2): the heat risk lives inside 设备参数 (after the values), not as a fourth box.
	warn_box = PanelContainer.new()
	warn_box.name = "WarnBox"
	warn_box.visible = false
	for i in 3:
		var pc := BoxContainer.new()  # R9g-2: vertical (cap over value); one row (label left / value right) at hz
		pc.vertical = true
		pc.add_theme_constant_override("separation", 0)
		pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		params_grid.add_child(pc)
		var cap := Label.new()
		cap.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
		pc.add_child(cap)
		var val := Label.new()
		val.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
		pc.add_child(val)
		param_caps.append(cap)
		param_vals.append(val)
	warn_gap = Control.new()
	warn_gap.name = "WarnGap"
	warn_gap.visible = false
	warn_gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pv.add_child(warn_gap)
	pv.add_child(warn_box)
	lock_card = PanelContainer.new()
	lock_card.name = "LockCard"
	lock_card.visible = false
	details.add_child(lock_card)
	var lv := VBoxContainer.new()
	lock_card.add_child(lv)
	lock_title = Label.new()
	lock_title.name = "LockTitle"
	lv.add_child(lock_title)
	lock_body = Label.new()
	lock_body.name = "LockBody"
	lock_body.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	lv.add_child(lock_body)
	conds_card = PanelContainer.new()
	conds_card.name = "CondsCard"
	conds_card.visible = false
	details.add_child(conds_card)
	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 6)
	conds_card.add_child(cv)
	conds_title = Label.new()
	conds_title.text = "全部条件"
	cv.add_child(conds_title)
	for k in ["tech", "price", "coins"]:
		if k != "tech":
			cv.add_child(HSeparator.new())
		var row := HBoxContainer.new()
		row.name = "Cond_" + k
		cv.add_child(row)
		var cap := Label.new()
		cap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(cap)
		var ic := TextureRect.new()
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		ic.visible = k != "tech"
		row.add_child(ic)
		var val := Label.new()
		row.add_child(val)
		cond_rows[k] = [cap, ic, val]
	path = SupplyPath.new()
	path.visible = false
	states = VBoxContainer.new()
	states.name = "States"
	states.visible = false
	details.add_child(states)
	stats_grid = GridContainer.new()
	stats_grid.name = "Stats"
	stats_grid.columns = 2
	stats_grid.visible = false
	details.add_child(stats_grid)
	for i in 4:
		var tile := PanelContainer.new()
		tile.name = "Stat%d" % i
		tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		stats_grid.add_child(tile)
		var tv := VBoxContainer.new()
		tv.add_theme_constant_override("separation", 0)
		tile.add_child(tv)
		var cap := Label.new()
		cap.modulate = Color(1, 1, 1, 0.7)
		cap.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
		tv.add_child(cap)
		_small.append(cap)
		var val: Label = MoneyLabel.new()  # R9g14b2: 已付 / 造价 N 金币 as coin icon + N
		val.set("follow_label", true)
		val.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
		tv.add_child(val)
		stat_caps.append(cap)
		stat_vals.append(val)
	section_title = Label.new()
	section_title.name = "SectionTitle"
	section_title.visible = false
	details.add_child(section_title)
	section_body = Label.new()
	section_body.name = "SectionBody"
	section_body.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	section_body.visible = false
	details.add_child(section_body)
	details.add_child(path)
	details_title = Label.new()
	details_title.name = "DetailsTitle"
	details_title.text = "详情"
	details_title.visible = false
	details.add_child(details_title)
	body = MoneyLabel.new()  # R9g14b2: "N 金币" amounts draw as coin icon + N (text unchanged)
	body.set("follow_label", true)
	body.set("body_text", true)  # R9g14b4: prose in the regular body face (stat tile values stay as they are)
	body.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	details.add_child(body)
	problems = MoneyLabel.new()  # R9g14b2: 还差 N 金币 as coin icon + N, in the red reason colour
	problems.set("follow_label", true)
	problems.set("body_text", true)  # R9g14b4
	problems.set("respect_content_margins", true)  # keep red reason text clear of its notice accent / border
	problems.name = "Problems"
	problems.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	problems.add_theme_color_override("font_color", Color("#ff8a7a"))
	details.add_child(problems)
	warn = Label.new()
	warn.name = "Warn"
	warn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART  # R9c: keep "100" / "10" whole
	warn.add_theme_color_override("font_color", Color("#F3D39A"))
	var wv := VBoxContainer.new()
	wv.name = "WarnV"
	wv.add_theme_constant_override("separation", 0)
	warn_box.add_child(wv)
	wv.add_child(warn)
	# R9g-5: the summary stays in its card; the existing full-text overlay owns scrolling and Esc.
	warn_link = Button.new()
	warn_link.name = "WarnMore"
	warn.add_theme_constant_override("line_spacing", 24 - maxi(warn.get_line_height(0), warn.get_line_height(1)))
	warn_link.text = "查看风险详情"
	warn_link.flat = true
	warn_link.focus_mode = Control.FOCUS_ALL
	warn_link.alignment = HORIZONTAL_ALIGNMENT_LEFT
	warn_link.visible = false
	warn_link.pressed.connect(func():
		risk_detail_requested.emit(warn_full))
	wv.add_child(warn_link)
	actions_title = Label.new()
	actions_title.name = "ActionsTitle"
	actions_title.text = "操作"
	actions_title.visible = false
	v.add_child(actions_title)
	# R3 S1b/S2: on-demand row (维修 / 取消维修 only when they apply; 定位 / 取消选中 only outside R3), then the
	# fixed footer: selected 移动 / 暂停 / 升级, building 取消 / 确认放置 (A-02 / A-03).
	var gb := HFlowContainer.new()
	gb.name = "GenButtons"
	v.add_child(gb)
	# R9g14b2: 热修…（N 金币 · S 秒） draws the coin icon + N like the body text (button text unchanged).
	repair_btn = PriceButton.new()
	repair_btn.name = "RepairBtn"
	repair_btn.focus_mode = Control.FOCUS_NONE
	repair_btn.pressed.connect(func(): repair_requested.emit())
	gb.add_child(repair_btn)
	cancel_repair_btn = _btn(gb, "CancelRepairBtn", cancel_repair_requested)
	cancel_repair_btn.text = "取消维修…"
	var hb := HFlowContainer.new()
	hb.name = "PlaceButtons"
	v.add_child(hb)
	locate_btn = _btn(hb, "LocateBtn", locate_requested)
	locate_btn.text = "定位"
	locate_btn.tooltip_text = "把地图移到这台设备"
	locate_btn.visible = false
	clear_btn = Button.new()
	clear_btn.name = "ClearBtn"
	clear_btn.text = "取消选中"
	clear_btn.tooltip_text = "取消选中（Esc 或点空地）"
	clear_btn.focus_mode = Control.FOCUS_NONE
	clear_btn.pressed.connect(func(): clear_requested.emit())
	hb.add_child(clear_btn)
	footer_sep = HSeparator.new()
	footer_sep.name = "FooterSep"
	v.add_child(footer_sep)
	footer = HBoxContainer.new()
	footer.name = "Footer"
	footer.add_theme_constant_override("separation", 8)
	v.add_child(footer)
	move_btn = Button.new()
	move_btn.name = "MoveBtn"
	move_btn.text = "移动"
	move_btn.tooltip_text = "移动（M；或按住 350 ms 拖动）"
	move_btn.focus_mode = Control.FOCUS_NONE
	move_btn.pressed.connect(func(): move_requested.emit())
	footer.add_child(move_btn)
	gen_btn = _btn(footer, "GenBtn", gen_toggle_requested)
	upgrade_btn = _btn(footer, "UpgradeBtn", upgrade_requested)
	cancel_build_btn = _btn(footer, "CancelBuildBtn", build_cancel_requested)
	cancel_build_btn.text = "取消"
	cancel_build_btn.tooltip_text = "结束建造（Esc）"
	confirm_build_btn = _btn(footer, "ConfirmBuildBtn", build_confirm_requested)
	confirm_build_btn.text = "确认放置"
	confirm_build_btn.tooltip_text = "在当前预览位置建造（同左键 / Enter）"
	for b in [move_btn, gen_btn, upgrade_btn, cancel_build_btn, confirm_build_btn]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.clip_text = false
	cancel_build_btn.visible = false
	confirm_build_btn.visible = false
	research_btn = _btn(footer, "ResearchBtn", research_requested)
	research_btn.text = "前往研究"
	research_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	research_btn.visible = false
	place_btn = Button.new()
	place_btn.name = "PlaceLockedBtn"
	place_btn.text = "放置到场地（不可用）"
	place_btn.disabled = true
	place_btn.focus_mode = Control.FOCUS_NONE
	place_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	place_btn.visible = false
	footer.add_child(place_btn)
	# Fixed hint line, not inside the details scroll: at 1280x720 @150% the long move hint was cut by
	# the scroll viewport's bottom edge. It now stays readable under the actions.
	hint = Label.new()
	hint.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	hint.modulate = Color(1, 1, 1, 0.7)
	v.add_child(hint)
	_small.append(hint)
	set_ui_scale(ui_scale)


func set_ui_scale(s: float) -> void:
	ui_scale = s
	if hero_icon == null:
		return
	footer_sep.remove_theme_stylebox_override("separator")
	footer_sep.remove_theme_constant_override("separation")
	hero_icon.custom_minimum_size = Vector2.ONE * roundi(40 * s)
	# R9c (R9d3 §1.3): A-02 / A-03 cards: padding 9, min heights 96 / 94 / 158, 8 apart (cards at y134 / 238 / 340).
	R3.card(foot_card, s, false, true)
	foot_card.custom_minimum_size.y = roundi(96 * s)
	params_card.custom_minimum_size.y = roundi(94 * s)
	path.custom_minimum_size.y = roundi(158 * s)
	(foot_card.get_parent() as VBoxContainer).add_theme_constant_override("separation", roundi(8 * s))
	warn_box.add_theme_stylebox_override("panel", R3.flat(Color("#423822"), Color("#8E7548"), s, 6, Vector4(8, 8, 8, 8)))
	warn_box.custom_minimum_size.y = roundi(104 * s)
	warn_gap.custom_minimum_size.y = roundi(8 * s)  # R9d3 §4.2: 8 inside the card above the warning  # R9d3 §4.2: 104 base envelope (wraps, never ellipsis)
	# Title area: cards start 65 below the column top padding (y134 at 1280); footer line, 11, buttons 31 high,
	# 13 to the column bottom (y636); A-03's three buttons 6 apart, A-02's two 8 apart.
	(get_node("Hero") if has_node("Hero") else get_child(0).get_node("Hero")).custom_minimum_size.y = roundi(61 * s)
	footer.add_theme_constant_override("separation", roundi((6 if move_btn.visible and upgrade_btn.visible else 8) * s))
	R3.heading(foot_title, s)
	foot_chip.add_theme_font_size_override("font_size", roundi(17 * s))
	foot_chip.add_theme_color_override("font_color", R3.C_TEXT)
	foot_chip.add_theme_stylebox_override("normal", R3.flat(Color("#2a2a22"), R3.C_GOLD, s, 4, Vector4(12, 8, 12, 8), 2))
	foot_chip.custom_minimum_size = Vector2(roundi(56 * s), roundi(44 * s))
	foot_note.add_theme_font_size_override("font_size", roundi(12 * s))
	path.set_skin(s, false)
	R3.card(params_card, s, false, true)
	R3.card(conds_card, s)
	R3.heading(conds_title, s)
	lock_card.add_theme_stylebox_override("panel", R3.flat(Color("#3d2c16"), R3.C_GOLD.darkened(0.2), s, 8, Vector4(12, 10, 12, 10)))
	lock_title.add_theme_font_override("font", R3.bold(get_theme_default_font()))
	lock_title.add_theme_font_size_override("font_size", roundi(14 * s))
	lock_title.add_theme_color_override("font_color", Color("#f5d28a"))
	lock_body.add_theme_font_size_override("font_size", roundi(13 * s))
	lock_body.add_theme_color_override("font_color", Color("#f0e2c0"))
	for k in cond_rows:
		cond_rows[k][0].add_theme_font_size_override("font_size", roundi(14 * s))
		cond_rows[k][2].add_theme_font_size_override("font_size", roundi(14 * s))
		cond_rows[k][2].add_theme_font_override("font", R3.bold(get_theme_default_font()))
		cond_rows[k][1].texture = preload("res://src/formal/ui/ui_art.gd").texture("icon-coins", s)
		cond_rows[k][1].custom_minimum_size = Vector2.ONE * roundi(13 * s)
	for b in [research_btn, place_btn]:
		b.add_theme_font_size_override("font_size", roundi(14 * s))
	place_btn.add_theme_color_override("font_disabled_color", Color(0.78, 0.82, 0.86, 0.85))
	for b in [move_btn, gen_btn, upgrade_btn, cancel_build_btn, confirm_build_btn, repair_btn, cancel_repair_btn, locate_btn, clear_btn, detail_btn]:
		b.add_theme_font_size_override("font_size", roundi(14 * s))
	# R9g: 设备详情… is a compact text link in the params title row (no box, no extra row height).
	detail_btn.add_theme_font_size_override("font_size", roundi(12 * s))
	for slot in ["normal", "hover", "pressed", "hover_pressed", "focus", "disabled"]:
		detail_btn.add_theme_stylebox_override(slot, StyleBoxEmpty.new())
	for k in ["font_color", "font_focus_color", "font_pressed_color"]:
		detail_btn.add_theme_color_override(k, Color("#EFBD76"))
	detail_btn.add_theme_color_override("font_hover_color", Color("#F6D49C"))
	# R3 S1c: readable disabled footer buttons (升级（不可用）).
	for b in [move_btn, gen_btn, upgrade_btn, cancel_build_btn]:
		b.add_theme_color_override("font_disabled_color", Color(0.78, 0.82, 0.86, 0.85))
	# R3: refusal reasons / heat warnings stay visible but compact.
	for l in [problems, warn]:
		l.add_theme_font_size_override("font_size", roundi(12 * s))
	R3.heading(foot_title, s)
	for l in [foot_title]:
		l.add_theme_font_size_override("font_size", roundi(14 * s))
	hero_coin.texture = preload("res://src/formal/ui/ui_art.gd").texture("icon-coins", s)
	hero_coin.custom_minimum_size = Vector2.ONE * roundi(14 * s)
	R3.heading(params_title, s)
	for l in param_caps:
		R3.muted(l, s, 11)
	for l in param_vals:
		l.add_theme_font_size_override("font_size", roundi(16 * s))
		l.add_theme_color_override("font_color", R3.C_TEXT)
	# R9c (R9d3 §1.3): normal / primary button styles (disabled primary = dark gold), footer buttons 31 high.
	for b in [move_btn, gen_btn, cancel_build_btn, repair_btn, cancel_repair_btn, research_btn]:
		R3.button(b, s, Vector4(6, 3, 6, 3))
	repair_btn.fg_color = R3.C_BTN[2]
	repair_btn.fg_disabled_color = Color("#81979D")
	repair_btn.coin_backing = Color.TRANSPARENT  # a dark button already gives the body contrast
	repair_btn.coin_outline = Color.TRANSPARENT  # R9g14b4: no outline ring on the dark button either
	repair_btn.disabled_note = ""  # R9g14b5: "（不可用）" is for the gold primary price buttons only
	repair_btn.coin_size = MoneyLabel.coin_px(roundi(14 * s))
	repair_btn.sync_foreground()
	# 确认放置 and 升级 are the primary actions: gold, and dark gold (not grey) while disabled (A-03, R9c-05).
	for b in [confirm_build_btn, upgrade_btn]:
		R3.primary(b, s, Vector4(6, 3, 6, 3))
	for b in [move_btn, gen_btn, upgrade_btn, cancel_build_btn, confirm_build_btn, research_btn, place_btn]:
		b.custom_minimum_size.y = roundi(31 * s)
	title.add_theme_font_override("font", R3.bold(get_theme_default_font()))
	title.add_theme_font_size_override("font_size", roundi(16 * s))
	for l in _small:
		l.add_theme_font_size_override("font_size", roundi(12 * s))
	for l in [hero_sub, section_body]:
		l.add_theme_font_size_override("font_size", roundi(14 * s))
	var art = preload("res://src/formal/ui/ui_art.gd")
	for i in stats_grid.get_child_count():
		art.panel(stats_grid.get_child(i), "resource-chip", s, Vector4(8, 2, 8, 2))
	for l in [section_title, details_title, actions_title]:
		l.add_theme_font_size_override("font_size", roundi(13 * s))
		l.add_theme_color_override("font_color", Color(0.75, 0.8, 0.86))
	path.hz = hz
	path.set_skin(s, false)
	if hz > 0:
		_apply_hz()
	elif is_inside_tree() and get_viewport_rect().size.x >= 1600:
		var fs := 20 if s > 1.2 else (18 if s > 1.05 else 16)
		for l in param_caps + param_vals + [foot_title, params_title, hero_sub, section_body, foot_note]:
			l.add_theme_font_size_override("font_size", fs)



## `w`: risk warnings (heat), shown apart from the refusal reasons in `bad`.
## R9g-5: retain the complete authoritative warning in the existing scrollable detail overlay.
## The two 24px summary frames include the real risk and direct consequence; the detail row stays at y52.
func _hz_warn() -> void:
	if warn_link == null:
		return
	warn_link.visible = hz > 0 and warn.visible
	warn.custom_minimum_size.y = 48 if hz > 0 else 0
	warn.vertical_alignment = VERTICAL_ALIGNMENT_CENTER if hz > 0 else VERTICAL_ALIGNMENT_TOP
	warn.remove_theme_constant_override("line_spacing")
	if hz == 0 or warn_full == "":
		warn.text = R3.cjk(warn_full)  # R9g14b7 (B1): FLOW-REPAIR 寿命 / 10 秒
		return
	if warn_full.begins_with("超温"):
		warn.text = "超温：每秒额外损失10秒寿命\n暂停后仍超温，也会扣除寿命。"
	elif warn_full.contains("没有相邻散热设施"):
		warn.text = "无相邻散热：超温加速寿命损失\n超温耗尽寿命将发生热损坏。"
	else:
		warn.text = R3.cjk(warn_full)  # do not invent or truncate future warning types
	warn.add_theme_constant_override("line_spacing", 24 - maxi(warn.get_line_height(0), warn.get_line_height(1)))
	warn_link.text = "查看风险详情"


## R9g-2 (R9d4 §1.2 / §4): explicit boxes at 1280 x 125 / 150 — title y68 / h28 (22 / 24), note h22, first card y128,
## cards 10 apart: 底座 84 (title 28 + one 32 row), 参数 144 (title 28 + three 28 rows, label left / value right;
## with a risk 224: an 80 px inset summary), 路径 176; footer buttons 36 high, the column 8 above its bottom.
func _apply_hz() -> void:
	var big := hz == 150
	var body := 18 if big else 16
	var card_t := 20 if big else 18
	var sec := 16 if big else 14
	title.add_theme_font_size_override("font_size", 24 if big else 22)
	title.add_theme_font_override("font", R3.tight(R3.bold(get_theme_default_font()), 24 if big else 22))
	title.custom_minimum_size.y = 28
	hero_sub.add_theme_font_size_override("font_size", sec)
	(get_node("Hero") if has_node("Hero") else get_child(0).get_node("Hero")).custom_minimum_size.y = 56
	(foot_card.get_parent() as VBoxContainer).add_theme_constant_override("separation", 10)
	foot_card.custom_minimum_size.y = 84
	params_card.custom_minimum_size.y = 144
	path.custom_minimum_size.y = 176
	for c in [foot_card, params_card]:
		var sb: StyleBox = c.get_theme_stylebox("panel").duplicate()
		sb.content_margin_top = 8
		sb.content_margin_bottom = 8
		c.add_theme_stylebox_override("panel", sb)
	for l in [foot_title, params_title]:
		l.add_theme_font_size_override("font_size", card_t)
		l.add_theme_font_override("font", R3.tight(R3.bold(get_theme_default_font()), card_t))
		l.custom_minimum_size.y = 28
	foot_chip.custom_minimum_size = Vector2(56, 32)
	foot_chip.add_theme_font_size_override("font_size", body)
	var cb: StyleBoxFlat = foot_chip.get_theme_stylebox("normal").duplicate()
	cb.content_margin_top = 2
	cb.content_margin_bottom = 2
	foot_chip.add_theme_stylebox_override("normal", cb)
	foot_note.add_theme_font_size_override("font_size", sec)
	detail_btn.add_theme_font_size_override("font_size", sec)
	params_grid.columns = 1
	params_grid.add_theme_constant_override("v_separation", 0)
	for i in param_caps.size():
		var pc: BoxContainer = param_caps[i].get_parent()
		pc.vertical = false
		pc.custom_minimum_size.y = 28
		param_caps[i].size_flags_horizontal = Control.SIZE_EXPAND_FILL
		param_caps[i].autowrap_mode = TextServer.AUTOWRAP_OFF
		param_caps[i].add_theme_font_size_override("font_size", body)
		param_caps[i].vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		param_vals[i].autowrap_mode = TextServer.AUTOWRAP_OFF
		param_vals[i].horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		param_vals[i].add_theme_font_size_override("font_size", body)
		param_vals[i].add_theme_font_override("font", R3.bold(get_theme_default_font()))
		param_vals[i].vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	warn_gap.custom_minimum_size.y = 4
	warn_box.custom_minimum_size.y = 80
	if details_scroll != null:  # R9d4 §1.2: the three cards fit; no column scroll bar (wheel still scrolls)
		details_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	warn_box.add_theme_stylebox_override("panel", R3.flat(Color("#423822"), Color("#8E7548"), 1.0, 6, Vector4(8, 4, 8, 4)))
	warn.add_theme_font_size_override("font_size", sec)
	warn.add_theme_font_override("font", R3.tight(get_theme_default_font(), sec))
	warn_link.add_theme_font_size_override("font_size", sec)
	warn_link.add_theme_font_override("font", R3.tight(get_theme_default_font(), sec))
	warn_link.custom_minimum_size.y = 24
	for slot in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		warn_link.add_theme_stylebox_override(slot, StyleBoxEmpty.new())
	for k in ["font_color", "font_focus_color", "font_pressed_color", "font_hover_color"]:
		warn_link.add_theme_color_override(k, Color("#EFBD76"))
	for b in [move_btn, gen_btn, upgrade_btn, cancel_build_btn, confirm_build_btn]:
		b.custom_minimum_size.y = 36
		b.add_theme_font_size_override("font_size", body)
		R3.pad_y(b, 2)
	var rule := StyleBoxLine.new()
	rule.color = Color("#344C56")
	rule.thickness = 1
	footer_sep.add_theme_stylebox_override("separator", rule)
	footer_sep.add_theme_constant_override("separation", 4)
	footer_sep.visible = true
	footer.add_theme_constant_override("separation", 6 if move_btn.visible and upgrade_btn.visible else 8)
	_hz_warn()
	_sync_action_rows()


func show_info(t: String, lines: PackedStringArray, bad: PackedStringArray, h: String, can_move: bool, can_clear: bool,
		w: PackedStringArray = PackedStringArray()) -> void:
	title.text = t
	body.text = "\n".join(lines)
	problems.text = "\n".join(bad)
	problems.visible = not bad.is_empty()
	warn_full = "\n".join(w)
	warn.text = R3.cjk(warn_full)
	warn.visible = not w.is_empty()
	warn_box.visible = warn.visible
	warn_gap.visible = warn.visible
	_hz_warn()
	hint.text = h
	move_btn.visible = can_move
	clear_btn.visible = can_clear
	show_detail({})
	show_gen({})
	show_upgrade({})


## A2 detail: {"icon": res path or "", "sub": "L0 · 运行中", "stats": [[caption, value] x 4],
## "section": "电网连接" / "放置规则", "section_lines": [..], "locate": bool}. {} hides every A2 part.
func show_detail(d: Dictionary) -> void:
	detail = d.duplicate(true)
	foot_card.visible = d.has("footprint")
	path.visible = d.has("footprint") and d.get("path", false)
	if d.has("footprint"):
		foot_chip.text = d["footprint"]
		foot_note.text = d.get("footprint_note", "")
		if hz > 0:  # R9d4 §1.2: one short line; the rules stay in the existing detail
			foot_note.text = "绿勾表示可建位置" if d.get("build", false) or String(d.get("footprint_note", "")).contains("✓") else "选中高亮，其他淡化"
	var icon: String = d.get("icon", "")
	hero_icon.texture = load(icon) if icon != "" else null
	hero_icon.visible = icon != ""
	hero_sub.text = d.get("sub", "")
	hero_sub.visible = hero_sub.text != ""
	# R9g14b2 (pages-r3/A-03): the selected subtitle 已建设 · <状态> is muted grey; the build price stays gold.
	hero_sub.add_theme_color_override("font_color", R3.C_MUTED if d.get("r3", "") == "selected" else Color(0.98, 0.78, 0.36))
	var st: Array = d.get("stats", [])
	stats_grid.visible = st.size() == 4
	for i in 4:
		stat_caps[i].text = st[i][0] if i < st.size() else ""
		stat_vals[i].text = st[i][1] if i < st.size() else ""
	var sl: Array = d.get("section_lines", [])
	section_title.text = d.get("section", "")
	section_title.visible = section_title.text != ""
	section_body.text = "\n".join(PackedStringArray(sl))
	section_body.visible = not sl.is_empty()
	details_title.visible = not d.is_empty()
	actions_title.visible = d.get("locate", false)
	locate_btn.visible = d.get("locate", false)
	var pr: Array = d.get("params", [])
	for i in 3:
		param_caps[i].text = pr[i][0] if i < pr.size() else ""
		param_vals[i].text = pr[i][1] if i < pr.size() else ""
	if d.has("title"):
		title.text = d["title"]
	_apply_r3()


## R3 S1b layout (A-02 build / A-03 selected): hero without icon, 底座占地 / 设备参数 / 供电路径 cards,
## problems and heat warnings always, the long text / 定位 on the 设备 page (设备详情…), 维修 only when it
## can be done, and the footer. Other panels (move preview, plain info) keep the earlier layout.
func _apply_r3() -> void:
	var mode: String = detail.get("r3", "")
	var r3 := mode != ""
	params_card.visible = r3 and not detail.get("params", []).is_empty()
	hero_coin.visible = mode == "build"
	if r3:
		hero_icon.visible = false
		stats_grid.visible = false
		# R3 S2 (review S1c P2): no resident 更多 row; the long text, 定位 and 取消选中 are reached through
		# 设备详情… (the 设备 page) and Esc / an empty-ground click.
		section_title.visible = false
		section_body.visible = false
		details_title.visible = false
		body.visible = false
		actions_title.visible = false
		locate_btn.visible = false
		clear_btn.visible = false
		detail_btn.visible = mode == "selected"
		repair_btn.visible = _gen.get("repair_on", false) and _gen.get("repair_ok", false)
		cancel_build_btn.visible = mode == "build"
		confirm_build_btn.visible = mode == "build"
		if mode == "build":
			cancel_build_btn.text = "取消"
			cancel_build_btn.tooltip_text = "结束建造（Esc）"
		move_btn.visible = mode == "selected"
		if mode == "move":
			gen_btn.visible = false
			upgrade_btn.visible = false
			detail_btn.visible = false
		var locked := mode == "locked"
		lock_card.visible = locked
		conds_card.visible = locked
		research_btn.visible = locked
		place_btn.visible = locked
		if locked:
			hero_icon.visible = hero_icon.texture != null
			hero_coin.visible = true
			gen_btn.visible = false
			upgrade_btn.visible = false
			foot_card.visible = false
			path.visible = false
			var lk: Dictionary = detail.get("locked", {})
			lock_title.text = lk.get("title", "")
			lock_body.text = lk.get("body", "")
			for k in cond_rows:
				var row: Array = lk.get("rows", {}).get(k, ["", ""])
				cond_rows[k][0].text = row[0]
				cond_rows[k][2].text = row[1]
		# R3 S1c: the footer is its own area (separator); the key hints live in the status bar.
		hint.visible = false
		footer_sep.visible = true
		footer.add_theme_constant_override("separation", roundi((6 if mode == "selected" else 8) * ui_scale))
		if mode == "build":
			gen_btn.visible = false
			upgrade_btn.visible = false
	else:
		body.visible = true
		detail_btn.visible = false
		lock_card.visible = false
		conds_card.visible = false
		research_btn.visible = false
		place_btn.visible = false
		hint.visible = true
		footer_sep.visible = false
		cancel_build_btn.visible = false
		confirm_build_btn.visible = false
		repair_btn.visible = _gen.get("repair_on", false)

	_sync_action_rows()


## Build footer: 确认放置 only with a legal preview.
## R3 S3 (BUILD-MOVE): footer 取消 / 放下 (放下 only for the keyboard move; a mouse move drops on release).
func set_move_footer(keyboard: bool, ok: bool) -> void:
	cancel_build_btn.visible = true
	cancel_build_btn.text = "取消"
	cancel_build_btn.tooltip_text = "取消移动（Esc），设备留在原位"
	confirm_build_btn.visible = keyboard
	confirm_build_btn.disabled = not ok
	confirm_build_btn.text = "放下" if ok else "放下（不可用）"
	confirm_build_btn.tooltip_text = "在预览位置放下（Enter）"


func set_build_confirm(ok: bool, why: String) -> void:
	confirm_build_btn.disabled = not ok
	confirm_build_btn.text = "确认放置" if ok else "确认放置（不可用）"
	confirm_build_btn.tooltip_text = "在当前预览位置建造（同左键 / Enter）" if ok else why


## State rows: [{"icons": [res path, ...] (one = still, several = animation frames), "fps",
## "size" (Vector2, px), "text"}]; [] hides them. The host sets them on every panel refresh; the
## same rows again keep the current nodes and animation.
func show_states(rows: Array) -> void:
	if rows == _rows:
		return
	_rows = rows.duplicate(true)
	for c in states.get_children():
		states.remove_child(c)
		c.queue_free()
	_anim.clear()
	for r in rows:
		var hb := HBoxContainer.new()
		# No icon (stopped / pending flow): an empty slot of the same size keeps the text aligned.
		var tr := TextureRect.new()
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.custom_minimum_size = r["size"]
		tr.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		if not r["icons"].is_empty():
			tr.texture = load(r["icons"][0])
		tr.tooltip_text = r["text"]
		hb.add_child(tr)
		var l := Label.new()
		l.text = r["text"]
		l.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		hb.add_child(l)
		states.add_child(hb)
		if r["icons"].size() > 1:
			_anim.append([tr, r["icons"], r.get("fps", 8.0)])
	states.visible = not rows.is_empty()
	_step_anim()


func _process(dt: float) -> void:
	if _anim.is_empty() or reduced_motion:
		return
	_anim_t += dt
	_step_anim()


## Animated rows show frame floor(clock x fps) mod n (frame 0 when reduced_motion).
func _step_anim() -> void:
	for a in _anim:
		var n: int = a[1].size()
		var i := 0 if reduced_motion else int(_anim_t * a[2]) % n
		var t: Texture2D = load(a[1][i])
		if a[0].texture != t:
			a[0].texture = t


func show_upgrade(u: Dictionary) -> void:
	upgrade_btn.visible = not u.is_empty()
	upgrade_btn.text = u.get("text", "")
	upgrade_btn.disabled = not u.get("enabled",false)
	upgrade_btn.tooltip_text = u.get("tip", "")


func _btn(parent: Node, n: String, sig: Signal) -> Button:
	var b := Button.new()
	b.name = n
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(func(): sig.emit())
	parent.add_child(b)
	return b


## Generator buttons; {} hides them (non-G devices get no repair entry). Keys: repair_text,
## repair_on (visible), repair_ok (enabled), cancel_on, gen_text, gen_ok.
func show_gen(g: Dictionary) -> void:
	_gen = g.duplicate()
	repair_btn.visible = g.get("repair_on", false) and (detail.get("r3", "") == "" or g.get("repair_ok", false))
	repair_btn.text = g.get("repair_text", "")
	repair_btn.set_text_price(repair_btn.text)
	repair_btn.disabled = not g.get("repair_ok", false)
	cancel_repair_btn.visible = g.get("cancel_on", false)
	cancel_repair_btn.disabled = not g.get("cancel_ok", false)
	gen_btn.visible = g.has("gen_text")
	gen_btn.text = g.get("gen_text", "")
	gen_btn.disabled = not g.get("gen_ok", false)
	_sync_action_rows()


func _sync_action_rows() -> void:
	# Empty HFlowContainers otherwise reserve two 4px gaps above the fixed footer.
	# Retain every real action; only omit an empty row's layout space at high UI scale.
	repair_btn.get_parent().visible = hz == 0 or repair_btn.visible or cancel_repair_btn.visible
	locate_btn.get_parent().visible = hz == 0 or locate_btn.visible or clear_btn.visible
