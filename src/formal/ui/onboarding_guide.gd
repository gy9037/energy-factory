extends Control
## Issue #22 / #77: 4-Act Spotlight + Dynamic Pointer + Old Chen Radio Onboarding Overlay
## + Post-Onboarding Non-Blocking First Maintenance Follow-Up Card.
##
## Features:
## - Full-screen dim mask with exact hole cutout around the active target control or buildable map area.
## - Steady cyan-mint recommended tile (multi-cell footprint, no red flash) separate from amber-red heat alert.
## - Short target-side action chip near the active control or recommended tile.
## - Live income explanation (real sold volume x current phase tariff), pre/post-research guidance,
##   and farewell handoff with next incomplete goal & real panel entries.
## - Non-blocking post-onboarding maintenance follow-up card (low-life -> stopped -> repairing -> recovered).

const World = preload("res://src/formal/model/world.gd")
const Commands = preload("res://src/formal/model/commands.gd")
const Dec = preload("res://src/formal/model/dec.gd")
const NavigationProgress = preload("res://src/formal/ui/navigation_progress.gd")
const FieldView = preload("res://src/formal/ui/field_view.gd")
const IncomeSummary = preload("res://src/formal/ui/income_summary.gd")
const TaskSystem = preload("res://src/formal/ui/task_system.gd")

signal skip_requested
signal finish_requested
signal open_tasks_requested
signal open_help_requested
signal open_devices_requested(dev_id: int)
signal locate_device_requested(dev_id: int)

const HEAT_DELAY_S := 2.0
const LAOCHEN_AVATAR_PATH := "res://assets/formal/ui-remainder-v1/efui-avatar-laochen.svg"
const CJK_NO_LINE_START := "，。！？、：；…」』）】》〉·—,.!?:;)"
const CJK_NO_LINE_END := "「『（【《〈"
const BOTTOM_BAR_GAP := 30.0


class HintIcon extends Control:
	var mode := "normal"
	var icon_color := Color("#ffd97a")

	func _init() -> void:
		custom_minimum_size = Vector2(14, 16)
		size_flags_vertical = Control.SIZE_SHRINK_CENTER
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func set_style(p_mode: String, p_color: Color) -> void:
		if mode != p_mode or icon_color != p_color:
			mode = p_mode
			icon_color = p_color
			queue_redraw()

	func _draw() -> void:
		var cx := size.x * 0.5
		var cy := size.y * 0.5
		if mode == "alert":
			var pts := PackedVector2Array([
				Vector2(cx, cy - 6.0),
				Vector2(cx + 6.5, cy + 5.5),
				Vector2(cx - 6.5, cy + 5.5),
			])
			draw_colored_polygon(pts, icon_color)
		elif mode == "farewell":
			var r_out := 6.5
			var r_in := 2.4
			var pts := PackedVector2Array([
				Vector2(cx, cy - r_out),
				Vector2(cx + r_in, cy - r_in),
				Vector2(cx + r_out, cy),
				Vector2(cx + r_in, cy + r_in),
				Vector2(cx, cy + r_out),
				Vector2(cx - r_in, cy + r_in),
				Vector2(cx - r_out, cy),
				Vector2(cx - r_in, cy - r_in),
			])
			draw_colored_polygon(pts, icon_color)
		else:
			var pts := PackedVector2Array([
				Vector2(cx - 3.5, cy - 5.5),
				Vector2(cx + 5.5, cy),
				Vector2(cx - 3.5, cy + 5.5),
			])
			draw_colored_polygon(pts, icon_color)


const CHAIN_META := {
	"N1": {
		"name": "升压站（N1）",
		"line": "温度稳住了！发出的电必须先升压才能外送，否则电卖不出去。",
		"place": "升压站负责把发电机电能抬升成高压，放好它供电链才算起步。",
		"chip_open": "打开「建造」选 N1",
		"chip_select": "选升压站（N1）",
		"chip_place": "放置升压站（N1）",
	},
	"N2": {
		"name": "输电塔（N2）",
		"line": "升压后还得靠输电塔把高压电送出去，缺这一环电就卡在厂里。",
		"place": "输电塔把高压电从升压站接到下一段，放好就能继续外送。",
		"chip_open": "打开「建造」选 N2",
		"chip_select": "选输电塔（N2）",
		"chip_place": "放置输电塔（N2）",
	},
	"N3": {
		"name": "降压变电站（N3）",
		"line": "高压电进居民区前必须先降压，不然用户接不了电。",
		"place": "降压变电站把高压转成配电电压，占 2×2 格，任意合法空位都行。",
		"chip_open": "打开「建造」选 N3",
		"chip_select": "选降压变电站（N3）",
		"chip_place": "放置降压站（N3）",
	},
	"N4": {
		"name": "配电站（N4）",
		"line": "降压后要靠配电站把电分到各条用户线，缺它用户收不到电。",
		"place": "配电站负责把电分配到户，放好就只差最后一环进账了。",
		"chip_open": "打开「建造」选 N4",
		"chip_select": "选配电站（N4）",
		"chip_place": "放置配电站（N4）",
	},
	"U1": {
		"name": "居民供电接入站（U1）",
		"line": "最后把居民接入站建起来，整条供电链贯通后就会按秒结算电费！",
		"place": "放下居民供电接入站（U1），电就能真正卖给居民并持续进账。",
		"chip_open": "打开「建造」选 U1",
		"chip_select": "选居民接入站（U1）",
		"chip_place": "放置接入站（U1）",
	},
}

const STAGE_LABELS := {
	"N1": "升压（N1）",
	"N2": "输电（N2）",
	"N3": "降压（N3）",
	"N4": "配电（N4）",
	"U1": "居民接入（U1）",
}

const GOAL_GUIDE_COPY := {
	"GOAL_DEVICES_5": {
		"why": "设备越多供电与散热冗余越稳，还能多拿 200 金。",
		"where": "左侧「建造」里继续补发电机、散热或供电链设备。",
	},
	"GOAL_TECH_2": {
		"why": "研究新科技能解锁更高效设备与升级资格，完成后再奖 250 金 + 10 研究点。",
		"where": "先建「研究室」并确保有余电攒研究点，再到左侧「研究」立项第 2 项科技。",
	},
	"GOAL_COINS_3000": {
		"why": "手里留足 3,000 金，后续买地、升级和突发维修都不会断档，还能领 300 金奖励。",
		"where": "保持供电链稳定售电，或右侧看「收入与供电」排查限流环节。",
	},
	"GOAL_FIELD_2": {
		"why": "第二块场地能铺开新产线与市场需求，完成后奖 400 金 + 15 研究点。",
		"where": "攒够资金后点左侧「区域」启封下一块可用厂区。",
	},
	"GOAL_AUTO_MAINT": {
		"why": "开启自动维护后设备到期会自动送修，省心防停机，完成后奖 350 金 + 15 研究点。",
		"where": "先在「研究」解锁自动维护科技，再到场地设置里打开自动维护开关。",
	},
}

## Preferred neat positions in F01 initial rect (x: 2..9, y: 2..9) for recommended tile highlights.
const PREFERRED_CELLS := {
	"G1": [Vector2i(2, 2), Vector2i(3, 2), Vector2i(2, 4)],
	"N1": [Vector2i(5, 2), Vector2i(4, 2), Vector2i(5, 3)],
	"N2": [Vector2i(7, 2), Vector2i(6, 2), Vector2i(7, 3)],
	"N3": [Vector2i(7, 4), Vector2i(7, 5), Vector2i(6, 4)],
	"N4": [Vector2i(5, 5), Vector2i(4, 5), Vector2i(5, 6)],
	"U1": [Vector2i(7, 6), Vector2i(6, 5), Vector2i(7, 7)],
}

var host = null
var active := false
var blocking := false
var act := 0
var step_id := ""

## Act 2 heat-warning timer state (deterministic via _process or advance_heat_timer).
var heat_wait_active := false
var heat_wait_elapsed := 0.0
var heat_alert_triggered := false
var _prev_has_gen := false
var _awaiting_farewell := false
var _started_on_session := false

## Current visual geometry (in global viewport coordinates).
var target_control: Control = null
var hole_rect := Rect2()
var has_hole := false
var map_free_build := false
var recommended_cell := Vector2i(-1, -1)
var recommended_kind := ""
var recommended_cell_rect := Rect2()
var heat_cell := Vector2i(-1, -1)
var heat_cell_rect := Rect2()
var recommended_badge_rect := Rect2()
var heat_pill_rect := Rect2()
var target_chip_text := ""
var target_chip_rect := Rect2()

var _pulse_t := 0.0
var _misclick_flash := 0.0
var _last_scrolled_target: Control = null
var _last_ui_sig: Array = []
var _last_target_rect := Rect2()
var _geom_defer_queued := false

## Old Chen Radio UI nodes
var radio_card: PanelContainer
var led_dot: Panel
var title_label: Label
var skip_btn: Button
var body_label: Label
var detail_toggle_btn: Button
var detail_expanded := false
var _prev_step_id := ""
var extra_label: Label
var hint_label: Label
var finish_btn: Button
var farewell_actions: HBoxContainer
var farewell_tasks_btn: Button
var farewell_help_btn: Button
var farewell_upgrade_btn: Button
var _farewell_upgrade_dev_id := 0
var _card_style: StyleBoxFlat
var _led_style: StyleBoxFlat
var avatar_frame: PanelContainer
var avatar_rect: TextureRect
var _avatar_frame_style: StyleBoxFlat
var hint_panel: PanelContainer
var _hint_panel_style: StyleBoxFlat
var hint_arrow: HintIcon
var hint_rich: RichTextLabel
var _card_root_hb: HBoxContainer
var _card_content_vb: VBoxContainer
var _last_alert_mode := false
var _last_farewell_mode := false
var _raw_body_text := ""
var _raw_extra_text := ""
var _raw_hint_text := ""
var _last_wrap_key := ""

## Post-onboarding non-blocking first-maintenance follow-up card (Item 6)
var maint_card: PanelContainer
var _maint_style: StyleBoxFlat
var maint_title: Label
var maint_body: Label
var maint_locate_btn: Button
var maint_devices_btn: Button
var maint_dismiss_btn: Button
var maint_active := false
var maint_stage := "" # "", "low-life", "stopped", "repairing", "recovered"
var maint_dev_id := 0
var _maint_tracked: Dictionary = {}
var _maint_active_dismiss_key := ""
var _maint_dismissed_keys: Dictionary = {}
var _last_maint_blocked := false
var _maint_raw_body := ""
var _maint_wrap_key := ""


func _ready() -> void:
	name = "OnboardingGuide"
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false
	_build_radio_card()
	_build_maint_card()


func _exit_tree() -> void:
	reset_state()


func _process(_dt: float) -> void:
	if not visible or not active:
		return
	if target_control != null and is_instance_valid(target_control) and target_control.is_visible_in_tree():
		var cur_r: Rect2 = target_control.get_global_rect()
		if cur_r != _last_target_rect:
			_update_geometry()
			queue_redraw()


func _queue_deferred_geometry_refresh() -> void:
	if _geom_defer_queued:
		return
	_geom_defer_queued = true
	call_deferred("_refresh_geometry_deferred")


func _refresh_geometry_deferred() -> void:
	_geom_defer_queued = false
	if visible and active:
		_update_geometry()
		queue_redraw()


func _make_action_btn(label_txt: String, bg_hex: String, border_hex: String, txt_hex: String) -> Button:
	var btn := Button.new()
	btn.text = label_txt
	btn.focus_mode = Control.FOCUS_NONE
	btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	btn.add_theme_font_size_override("font_size", 13)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(bg_hex)
	sb.border_color = Color(border_hex)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(5)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	btn.add_theme_stylebox_override("normal", sb)
	var sb_h: StyleBoxFlat = sb.duplicate()
	sb_h.bg_color = sb.bg_color.lightened(0.14)
	btn.add_theme_stylebox_override("hover", sb_h)
	btn.add_theme_stylebox_override("pressed", sb_h)
	btn.add_theme_color_override("font_color", Color(txt_hex))
	return btn


func _build_radio_card() -> void:
	radio_card = PanelContainer.new()
	radio_card.name = "OldChenRadioCard"
	radio_card.mouse_filter = Control.MOUSE_FILTER_STOP
	radio_card.custom_minimum_size = Vector2(360, 0)
	_card_style = StyleBoxFlat.new()
	_card_style.bg_color = Color("#11202bF7")
	_card_style.border_color = Color("#d9a85b")
	_card_style.set_border_width_all(1)
	_card_style.border_width_left = 4
	_card_style.set_corner_radius_all(10)
	_card_style.content_margin_left = 20
	_card_style.content_margin_right = 20
	_card_style.content_margin_top = 16
	_card_style.content_margin_bottom = 16
	_card_style.shadow_color = Color(0, 0, 0, 0.58)
	_card_style.shadow_size = 16
	radio_card.add_theme_stylebox_override("panel", _card_style)
	add_child(radio_card)

	_card_root_hb = HBoxContainer.new()
	_card_root_hb.name = "CardRootRow"
	_card_root_hb.add_theme_constant_override("separation", 18)
	radio_card.add_child(_card_root_hb)

	avatar_frame = PanelContainer.new()
	avatar_frame.name = "OldChenAvatarFrame"
	avatar_frame.custom_minimum_size = Vector2(104, 104)
	avatar_frame.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	avatar_frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_avatar_frame_style = StyleBoxFlat.new()
	_avatar_frame_style.bg_color = Color("#0c171f")
	_avatar_frame_style.border_color = Color("#c89b54")
	_avatar_frame_style.set_border_width_all(2)
	_avatar_frame_style.set_corner_radius_all(8)
	_avatar_frame_style.content_margin_left = 3
	_avatar_frame_style.content_margin_right = 3
	_avatar_frame_style.content_margin_top = 3
	_avatar_frame_style.content_margin_bottom = 3
	avatar_frame.add_theme_stylebox_override("panel", _avatar_frame_style)
	_card_root_hb.add_child(avatar_frame)

	avatar_rect = TextureRect.new()
	avatar_rect.name = "OldChenAvatar"
	avatar_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	avatar_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	avatar_rect.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	avatar_rect.size_flags_vertical = Control.SIZE_EXPAND_FILL
	if ResourceLoader.exists(LAOCHEN_AVATAR_PATH):
		avatar_rect.texture = load(LAOCHEN_AVATAR_PATH)
	avatar_frame.add_child(avatar_rect)

	_card_content_vb = VBoxContainer.new()
	_card_content_vb.name = "CardContentCol"
	_card_content_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_card_content_vb.add_theme_constant_override("separation", 9)
	_card_root_hb.add_child(_card_content_vb)

	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 8)
	_card_content_vb.add_child(hdr)

	led_dot = Panel.new()
	led_dot.name = "RadioLed"
	led_dot.custom_minimum_size = Vector2(8, 8)
	led_dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_led_style = StyleBoxFlat.new()
	_led_style.bg_color = Color("#6be585")
	_led_style.set_corner_radius_all(4)
	led_dot.add_theme_stylebox_override("panel", _led_style)
	hdr.add_child(led_dot)

	title_label = Label.new()
	title_label.name = "RadioTitle"
	title_label.text = "CH-01 老陈 · 第 1/4 幕"
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_label.clip_text = true
	title_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	title_label.add_theme_font_size_override("font_size", 14)
	title_label.add_theme_color_override("font_color", Color("#9fb6c4"))
	hdr.add_child(title_label)

	skip_btn = Button.new()
	skip_btn.name = "SkipGuideBtn"
	skip_btn.text = "跳过引导"
	skip_btn.focus_mode = Control.FOCUS_NONE
	skip_btn.size_flags_horizontal = Control.SIZE_SHRINK_END
	skip_btn.add_theme_font_size_override("font_size", 12)
	var sb_skip := StyleBoxFlat.new()
	sb_skip.bg_color = Color("#1a2b37")
	sb_skip.border_color = Color("#4d6675")
	sb_skip.set_border_width_all(1)
	sb_skip.set_corner_radius_all(4)
	sb_skip.content_margin_left = 10
	sb_skip.content_margin_right = 10
	sb_skip.content_margin_top = 3
	sb_skip.content_margin_bottom = 3
	skip_btn.add_theme_stylebox_override("normal", sb_skip)
	var sb_skip_h: StyleBoxFlat = sb_skip.duplicate()
	sb_skip_h.bg_color = Color("#284050")
	sb_skip_h.border_color = Color("#d9a85b")
	skip_btn.add_theme_stylebox_override("hover", sb_skip_h)
	skip_btn.add_theme_stylebox_override("pressed", sb_skip_h)
	skip_btn.add_theme_color_override("font_color", Color("#b4c7d4"))
	skip_btn.pressed.connect(func(): skip_requested.emit())
	hdr.add_child(skip_btn)

	body_label = Label.new()
	body_label.name = "RadioLine"
	body_label.text = ""
	body_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body_label.add_theme_font_size_override("font_size", 19)
	body_label.add_theme_color_override("font_color", Color("#f7fbfd"))
	body_label.add_theme_constant_override("line_spacing", 4)
	_card_content_vb.add_child(body_label)

	detail_toggle_btn = Button.new()
	detail_toggle_btn.name = "DetailToggleBtn"
	detail_toggle_btn.text = "展开详情 ▾"
	detail_toggle_btn.visible = false
	detail_toggle_btn.focus_mode = Control.FOCUS_NONE
	detail_toggle_btn.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	detail_toggle_btn.add_theme_font_size_override("font_size", 12)
	var sb_dt := StyleBoxFlat.new()
	sb_dt.bg_color = Color("#162835")
	sb_dt.border_color = Color("#3e5d70")
	sb_dt.set_border_width_all(1)
	sb_dt.set_corner_radius_all(4)
	sb_dt.content_margin_left = 8
	sb_dt.content_margin_right = 8
	sb_dt.content_margin_top = 2
	sb_dt.content_margin_bottom = 2
	detail_toggle_btn.add_theme_stylebox_override("normal", sb_dt)
	var sb_dth: StyleBoxFlat = sb_dt.duplicate()
	sb_dth.bg_color = Color("#203a4b")
	sb_dth.border_color = Color("#d9a85b")
	detail_toggle_btn.add_theme_stylebox_override("hover", sb_dth)
	detail_toggle_btn.add_theme_stylebox_override("pressed", sb_dth)
	detail_toggle_btn.add_theme_color_override("font_color", Color("#9fd0e6"))
	detail_toggle_btn.pressed.connect(func():
		detail_expanded = not detail_expanded
		if detail_toggle_btn != null:
			detail_toggle_btn.text = "收起详情 ▴" if detail_expanded else "展开详情 ▾"
		if extra_label != null:
			extra_label.visible = detail_expanded and not _raw_extra_text.is_empty()
		_last_wrap_key = ""
		_update_geometry()
		queue_redraw()
	)
	_card_content_vb.add_child(detail_toggle_btn)

	extra_label = Label.new()
	extra_label.name = "RadioExtra"
	extra_label.text = ""
	extra_label.visible = false
	extra_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	extra_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	extra_label.add_theme_font_size_override("font_size", 14)
	extra_label.add_theme_color_override("font_color", Color("#c8dce8"))
	extra_label.add_theme_constant_override("line_spacing", 3)
	_card_content_vb.add_child(extra_label)

	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 10)
	_card_content_vb.add_child(foot)

	hint_panel = PanelContainer.new()
	hint_panel.name = "RadioHintPanel"
	hint_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hint_panel_style = StyleBoxFlat.new()
	_hint_panel_style.bg_color = Color("#1c303e")
	_hint_panel_style.border_color = Color("#efb864")
	_hint_panel_style.set_border_width_all(1)
	_hint_panel_style.border_width_left = 4
	_hint_panel_style.set_corner_radius_all(6)
	_hint_panel_style.content_margin_left = 12
	_hint_panel_style.content_margin_right = 12
	_hint_panel_style.content_margin_top = 8
	_hint_panel_style.content_margin_bottom = 8
	hint_panel.add_theme_stylebox_override("panel", _hint_panel_style)
	foot.add_child(hint_panel)

	var hint_hb := HBoxContainer.new()
	hint_hb.add_theme_constant_override("separation", 8)
	hint_panel.add_child(hint_hb)

	hint_arrow = HintIcon.new()
	hint_arrow.name = "RadioHintArrow"
	hint_arrow.set_style("normal", Color("#ffd97a"))
	hint_hb.add_child(hint_arrow)

	hint_rich = RichTextLabel.new()
	hint_rich.name = "RadioHintRich"
	hint_rich.bbcode_enabled = true
	hint_rich.fit_content = true
	hint_rich.scroll_active = false
	hint_rich.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint_rich.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hint_rich.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hint_rich.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint_rich.add_theme_font_size_override("normal_font_size", 17)
	hint_rich.add_theme_font_size_override("bold_font_size", 17)
	hint_rich.add_theme_color_override("default_color", Color("#ffefc2"))
	hint_hb.add_child(hint_rich)

	hint_label = Label.new()
	hint_label.name = "RadioHint"
	hint_label.text = ""
	hint_label.visible = false
	hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint_label.add_theme_font_size_override("font_size", 17)
	hint_label.add_theme_color_override("font_color", Color("#ffefc2"))
	foot.add_child(hint_label)

	finish_btn = Button.new()
	finish_btn.name = "FinishGuideBtn"
	finish_btn.text = "正式接管电厂"
	finish_btn.focus_mode = Control.FOCUS_NONE
	finish_btn.visible = false
	finish_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	finish_btn.add_theme_font_size_override("font_size", 15)
	var sb_fin := StyleBoxFlat.new()
	sb_fin.bg_color = Color("#e0a23a")
	sb_fin.border_color = Color("#ffe6a8")
	sb_fin.set_border_width_all(1)
	sb_fin.set_corner_radius_all(6)
	sb_fin.content_margin_left = 16
	sb_fin.content_margin_right = 16
	sb_fin.content_margin_top = 8
	sb_fin.content_margin_bottom = 8
	finish_btn.add_theme_stylebox_override("normal", sb_fin)
	var sb_fin_h: StyleBoxFlat = sb_fin.duplicate()
	sb_fin_h.bg_color = Color("#f0b54e")
	finish_btn.add_theme_stylebox_override("hover", sb_fin_h)
	finish_btn.add_theme_stylebox_override("pressed", sb_fin_h)
	finish_btn.add_theme_color_override("font_color", Color("#101a21"))
	finish_btn.pressed.connect(func(): finish_requested.emit())
	foot.add_child(finish_btn)

	farewell_actions = HBoxContainer.new()
	farewell_actions.name = "FarewellActions"
	farewell_actions.visible = false
	farewell_actions.add_theme_constant_override("separation", 8)
	_card_content_vb.add_child(farewell_actions)

	farewell_tasks_btn = _make_action_btn("查看任务", "#1a303f", "#5fa8d3", "#e6f4fc")
	farewell_tasks_btn.name = "FarewellTasksBtn"
	farewell_tasks_btn.pressed.connect(func(): open_tasks_requested.emit())
	farewell_actions.add_child(farewell_tasks_btn)

	farewell_help_btn = _make_action_btn("查看帮助", "#1a303f", "#5fa8d3", "#e6f4fc")
	farewell_help_btn.name = "FarewellHelpBtn"
	farewell_help_btn.pressed.connect(func(): open_help_requested.emit())
	farewell_actions.add_child(farewell_help_btn)

	farewell_upgrade_btn = _make_action_btn("去「设备」逐座升级", "#1d382c", "#5fd67a", "#d9fce3")
	farewell_upgrade_btn.name = "FarewellUpgradeBtn"
	farewell_upgrade_btn.pressed.connect(func(): open_devices_requested.emit(_farewell_upgrade_dev_id))
	farewell_actions.add_child(farewell_upgrade_btn)


func _build_maint_card() -> void:
	maint_card = PanelContainer.new()
	maint_card.name = "MaintenanceFollowUpCard"
	maint_card.mouse_filter = Control.MOUSE_FILTER_STOP
	maint_card.visible = false
	maint_card.custom_minimum_size = Vector2(360, 0)
	_maint_style = StyleBoxFlat.new()
	_maint_style.bg_color = Color("#13222dF5")
	_maint_style.border_color = Color("#e8a84b")
	_maint_style.set_border_width_all(1)
	_maint_style.border_width_left = 4
	_maint_style.set_corner_radius_all(9)
	_maint_style.content_margin_left = 16
	_maint_style.content_margin_right = 16
	_maint_style.content_margin_top = 12
	_maint_style.content_margin_bottom = 12
	_maint_style.shadow_color = Color(0, 0, 0, 0.5)
	_maint_style.shadow_size = 12
	maint_card.add_theme_stylebox_override("panel", _maint_style)
	add_child(maint_card)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	maint_card.add_child(vb)

	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 8)
	vb.add_child(hdr)

	maint_title = Label.new()
	maint_title.name = "MaintTitle"
	maint_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	maint_title.add_theme_font_size_override("font_size", 14)
	maint_title.add_theme_color_override("font_color", Color("#ffd480"))
	hdr.add_child(maint_title)

	maint_dismiss_btn = _make_action_btn("知道了", "#1a2b37", "#4d6675", "#b4c7d4")
	maint_dismiss_btn.name = "MaintDismissBtn"
	maint_dismiss_btn.pressed.connect(_on_maint_dismiss)
	hdr.add_child(maint_dismiss_btn)

	maint_body = Label.new()
	maint_body.name = "MaintBody"
	maint_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	maint_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	maint_body.add_theme_font_size_override("font_size", 15)
	maint_body.add_theme_color_override("font_color", Color("#eef6fa"))
	maint_body.add_theme_constant_override("line_spacing", 3)
	vb.add_child(maint_body)

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 8)
	vb.add_child(btn_row)

	maint_locate_btn = _make_action_btn("定位并去确认维修", "#e0a23a", "#ffe6a8", "#101a21")
	maint_locate_btn.name = "MaintLocateBtn"
	maint_locate_btn.pressed.connect(func():
		if maint_dev_id > 0:
			locate_device_requested.emit(maint_dev_id))
	btn_row.add_child(maint_locate_btn)

	maint_devices_btn = _make_action_btn("打开「设备」页", "#1a303f", "#5fa8d3", "#e6f4fc")
	maint_devices_btn.name = "MaintDevicesBtn"
	maint_devices_btn.pressed.connect(func(): open_devices_requested.emit(maint_dev_id))
	btn_row.add_child(maint_devices_btn)


func _is_maint_dismissed(fm, key: String) -> bool:
	if key.is_empty():
		return false
	if NavigationProgress.is_maint_dismissed(_maint_dismissed_keys, key):
		return true
	if fm != null and fm.navigation_state.has("maint_dismissed"):
		return NavigationProgress.is_maint_dismissed(fm.navigation_state["maint_dismissed"], key)
	return false


func _persist_maint_dismiss(fm, key: String, clear_pending_did: int = 0) -> void:
	if not key.is_empty():
		_maint_dismissed_keys[key] = true
		_maint_dismissed_keys = NavigationProgress.compact_maint_dismissed(_maint_dismissed_keys)
	if fm != null:
		if not key.is_empty():
			if not fm.navigation_state.has("maint_dismissed"):
				fm.navigation_state["maint_dismissed"] = {}
			fm.navigation_state["maint_dismissed"][key] = true
			fm.navigation_state["maint_dismissed"] = NavigationProgress.compact_maint_dismissed(fm.navigation_state["maint_dismissed"])
		if clear_pending_did > 0 and fm.navigation_state.has("maint_pending"):
			fm.navigation_state["maint_pending"].erase(clear_pending_did)
			fm.navigation_state["maint_pending"].erase(str(clear_pending_did))
		if fm.session != null and fm.session.store != null:
			fm.persist_navigation_state() if fm.has_method("persist_navigation_state") else NavigationProgress.remember(fm.session.store, fm.navigation_state)


func _on_maint_dismiss() -> void:
	var dkey := _maint_active_dismiss_key
	if dkey.is_empty() and maint_dev_id > 0 and not maint_stage.is_empty():
		dkey = "%d:%s" % [maint_dev_id, maint_stage]
	var clear_did: int = maint_dev_id if maint_stage == "recovered" and maint_dev_id > 0 else 0
	_persist_maint_dismiss(host, dkey, clear_did)
	if clear_did > 0:
		_maint_tracked.erase(clear_did)
	maint_active = false
	maint_stage = ""
	_maint_active_dismiss_key = ""
	if maint_card != null:
		maint_card.visible = false
	if not active:
		visible = false
	if host != null and not active:
		_sync_maintenance_followup(host)


func reset_state() -> void:
	active = false
	blocking = false
	act = 0
	step_id = ""
	heat_wait_active = false
	heat_wait_elapsed = 0.0
	heat_alert_triggered = false
	_prev_has_gen = false
	_awaiting_farewell = false
	_started_on_session = false
	target_control = null
	hole_rect = Rect2()
	has_hole = false
	map_free_build = false
	recommended_cell = Vector2i(-1, -1)
	recommended_kind = ""
	recommended_cell_rect = Rect2()
	heat_cell = Vector2i(-1, -1)
	heat_cell_rect = Rect2()
	recommended_badge_rect = Rect2()
	heat_pill_rect = Rect2()
	target_chip_text = ""
	target_chip_rect = Rect2()
	_misclick_flash = 0.0
	_last_scrolled_target = null
	maint_active = false
	maint_stage = ""
	maint_dev_id = 0
	_maint_tracked.clear()
	_maint_active_dismiss_key = ""
	_last_maint_blocked = false
	_maint_dismissed_keys.clear()
	if radio_card != null:
		radio_card.visible = false
	if maint_card != null:
		maint_card.visible = false
	visible = false


func force_resume() -> void:
	_started_on_session = true
	_awaiting_farewell = false
	detail_expanded = false
	_prev_step_id = ""
	heat_wait_active = false
	heat_wait_elapsed = 0.0
	heat_alert_triggered = false
	_last_ui_sig = []


static func is_eligible(world: Dictionary, nav_state: Dictionary, legacy: bool) -> bool:
	if world.is_empty():
		return false
	if legacy:
		return false
	if world.has("onboarding") and typeof(world["onboarding"]) == TYPE_DICTIONARY:
		var ob: Dictionary = world["onboarding"]
		if bool(ob.get("legacy", false)) or bool(ob.get("skipped", false)) or bool(ob.get("done", false)):
			return false
		return true
	if World.is_legacy_world(world):
		return false
	if nav_state.get("guide_skipped", false) or nav_state.get("onboarding_done", false):
		return false
	return true


func _blocking_modal_open(allow_tutorial: bool = false) -> bool:
	if host == null:
		return true
	for layer in [host.settings_panel, host.confirm, host.dialog, host.layout_dlg, host.recovery_results, host.tutorial_panel, host.help_panel, host.history]:
		if allow_tutorial and layer == host.tutorial_panel:
			continue
		if layer != null and layer.visible:
			return true
	return false


func sync(fm, task_eval: Dictionary) -> void:
	host = fm
	if fm == null or fm.session == null or fm.session.state != "ready" or fm.session.world.is_empty() or task_eval.is_empty():
		_hide_overlay()
		return
	var w: Dictionary = fm.session.world
	var nav_st: Dictionary = fm.navigation_state
	var ob_world: Dictionary = w["onboarding"] if (w.has("onboarding") and typeof(w["onboarding"]) == TYPE_DICTIONARY) else {}
	var is_skipped: bool = bool(ob_world.get("skipped", false)) if not ob_world.is_empty() else bool(nav_st.get("guide_skipped", false))
	var is_done: bool = bool(ob_world.get("done", false)) if not ob_world.is_empty() else bool(nav_st.get("onboarding_done", false))
	var is_leg: bool = bool(ob_world.get("legacy", false)) if not ob_world.is_empty() else (fm._tut_legacy or World.is_legacy_world(w))
	if is_skipped or is_done or is_leg or fm._tut_legacy or fm._tut_card_dismissed:
		_stop_main_onboarding()
		_sync_maintenance_followup(fm)
		return

	if not _started_on_session:
		if not is_eligible(w, nav_st, fm._tut_legacy):
			_stop_main_onboarding()
			_sync_maintenance_followup(fm)
			return
		_started_on_session = true

	# Hide post-onboarding maintenance card during active 4-act onboarding
	maint_active = false
	if maint_card != null:
		maint_card.visible = false

	var f01_on: bool = task_eval.get("f01_on", false)
	if f01_on and not bool(ob_world.get("started", false)):
		var ob_res: Dictionary = fm.session.submit("onboarding", [{"started": true}])
		if ob_res.get("ok", false):
			nav_st["onboarding_started"] = true
			fm.persist_navigation_state() if fm.has_method("persist_navigation_state") else NavigationProgress.remember(fm.session.store, nav_st)
	var has_gen: bool = task_eval.get("has_gen", false)
	var has_cooler: bool = task_eval.get("has_cooler", false)
	var has_sold: bool = task_eval.get("has_sold", false)
	var has_researched: bool = task_eval.get("has_researched", false)
	var missing_chain: Array = task_eval.get("missing_chain", [])

	if has_cooler or not has_gen or has_sold or has_researched:
		heat_wait_active = false
		heat_wait_elapsed = 0.0
		if has_cooler:
			heat_alert_triggered = false
	elif has_gen and not has_cooler:
		if not _prev_has_gen and not heat_wait_active and not heat_alert_triggered:
			heat_wait_active = true
			heat_wait_elapsed = 0.0
		elif not heat_wait_active and not heat_alert_triggered:
			heat_wait_active = true
			heat_wait_elapsed = 0.0
	_prev_has_gen = has_gen

	var handoff_done: bool = bool(nav_st.get("handoff_done", false))
	var goals_arr: Array = task_eval.get("goals", [])
	var incomplete_goals: Array = []
	for g in goals_arr:
		if not bool(g.get("done", false)):
			incomplete_goals.append(g)
	var tracked_id := str(nav_st.get("tracked_goal", ""))
	var tracked_goal: Dictionary = {}
	for g in goals_arr:
		if str(g.get("id", "")) == tracked_id:
			tracked_goal = g
			break
	if has_researched and not handoff_done:
		if incomplete_goals.is_empty():
			handoff_done = true
			nav_st["handoff_done"] = true
			fm.persist_navigation_state() if fm.has_method("persist_navigation_state") else NavigationProgress.remember(fm.session.store, nav_st)
		elif not tracked_goal.is_empty():
			var cur_sig := TaskSystem.handoff_action_signature(w)
			var base_sig := str(nav_st.get("handoff_sig", ""))
			if TaskSystem.handoff_action_advanced(base_sig, cur_sig):
				handoff_done = true
				nav_st["handoff_done"] = true
				fm.persist_navigation_state() if fm.has_method("persist_navigation_state") else NavigationProgress.remember(fm.session.store, nav_st)
	if has_researched and handoff_done:
		_awaiting_farewell = true
		act = 4
		step_id = "ACT4_FAREWELL"
	var allow_tut_modal: bool = has_researched and not handoff_done and not incomplete_goals.is_empty()

	if _blocking_modal_open(allow_tut_modal):
		active = true
		blocking = false
		visible = false
		return

	active = true
	visible = true
	if radio_card != null:
		radio_card.visible = true
	target_control = null
	has_hole = false
	map_free_build = false
	recommended_cell = Vector2i(-1, -1)
	recommended_kind = ""
	recommended_cell_rect = Rect2()
	heat_cell = Vector2i(-1, -1)
	heat_cell_rect = Rect2()
	target_chip_text = ""
	target_chip_rect = Rect2()
	finish_btn.visible = false
	farewell_actions.visible = false
	skip_btn.visible = true
	blocking = true

	var title_txt := ""
	var line_txt := ""
	var extra_txt := ""
	var hint_txt := ""
	var alert_mode := false
	var farewell_mode := false

	if _awaiting_farewell or (has_researched and handoff_done):
		act = 4
		step_id = "ACT4_FAREWELL"
		farewell_mode = true
		skip_btn.visible = false
		title_txt = "CH-01 老陈 · 第 4/4 幕 · 交接完成"
		line_txt = "教学交接完成！你已跑通发电、散热、售电、首项科技，也亲手选定目标迈出第一步，现在正式接管电厂。"
		var upg_txt := _build_upgrade_preview(fm)
		var next_goal_txt := _pick_next_goal_text(fm, task_eval)
		extra_txt = "%s\n%s" % [upg_txt, next_goal_txt]
		hint_txt = "可随时从左侧「任务」跟进目标，或直接点「正式接管电厂」"
		finish_btn.visible = true
		farewell_actions.visible = true
		blocking = true
	elif has_researched and not handoff_done:
		act = 4
		if tracked_goal.is_empty() or bool(tracked_goal.get("done", false)):
			if fm.tutorial_panel != null and fm.tutorial_panel.visible:
				step_id = "ACT4_PICK_GOAL"
				blocking = false
				if fm.tutorial_panel.task_tab != "goals":
					target_control = fm.tutorial_panel.tab_goals_btn
					title_txt = "CH-01 老陈 · 第 4/4 幕 · 任务交接"
					line_txt = "切到「经营/建筑目标」标签，查看未完成目标的实时进度、奖励和差额。"
					hint_txt = "点击「经营/建筑目标」标签"
					target_chip_text = "看未完成目标"
				else:
					target_control = fm.tutorial_panel.first_uncompleted_goal_track_button()
					title_txt = "CH-01 老陈 · 第 4/4 幕 · 选定目标"
					line_txt = "每个未完成目标都标着真实进度、奖励与差额（已完成目标不再催做），亲手挑 1 个点「追踪此目标」。"
					extra_txt = "选定后回到地图迈出真实第一步，才算完成交接；直接关闭窗口不会跳过。"
					hint_txt = "点击任意未完成目标的「追踪此目标」"
					target_chip_text = "点「追踪此目标」"
			elif fm.information != null and fm.information.visible:
				step_id = "ACT4_BACK_TO_MAP"
				target_control = fm.information.back
				title_txt = "CH-01 老陈 · 第 4/4 幕 · 任务交接"
				line_txt = "首项科技已立项！先回地图，带你从左侧「任务」选 1 个未完成目标并迈出第一步。"
				hint_txt = "点击左上角「返回地图」"
				target_chip_text = "返回地图去任务"
			else:
				step_id = "ACT4_OPEN_TASKS"
				target_control = fm.rail_tutorial_btn
				title_txt = "CH-01 老陈 · 第 4/4 幕 · 任务交接"
				line_txt = "左侧「任务」会持续展示未完成目标的真实进度、奖励与差额。点开它亲手选 1 个目标追踪。"
				extra_txt = "后续自主经营时随时可按 T 或点左侧「任务」切换追踪目标；关闭窗口不算完成交接。"
				hint_txt = "点击左侧高亮的「任务」入口"
				target_chip_text = "点左侧「任务」"
		else:
			step_id = "ACT4_HANDOFF_ACTION"
			blocking = false
			var g_title := str(tracked_goal.get("title", tracked_id))
			var g_prog := str(tracked_goal.get("progress_text", ""))
			var g_rew := TaskSystem.reward_text(tracked_goal)
			var g_meta: Dictionary = GOAL_GUIDE_COPY.get(tracked_id, {})
			if fm.tutorial_panel != null and fm.tutorial_panel.visible:
				target_control = fm.tutorial_panel.close_btn
				title_txt = "CH-01 老陈 · 第 4/4 幕 · 迈出第一步"
				line_txt = "已追踪「%s」（%s，奖励 %s）。关闭任务窗回地图迈出第一步。" % [g_title, g_prog, g_rew]
				hint_txt = "点击「关闭」回到地图"
				target_chip_text = "关闭回地图"
			else:
				if fm.information == null or not fm.information.visible:
					if tracked_id == "GOAL_FIELD_2":
						target_control = fm.information_buttons.get("region")
					elif tracked_id == "GOAL_AUTO_MAINT":
						target_control = fm.information_buttons.get("research")
					elif not fm.build_open:
						target_control = fm.nav_build_btn
				title_txt = "CH-01 老陈 · 第 4/4 幕 · 迈出第一步"
				line_txt = "已追踪「%s」（%s，奖励 %s）。回地图做 1 次真实建造、升级或研究即完成交接。" % [g_title, g_prog, g_rew]
				extra_txt = "%s\n%s\n仅等待、误点或关窗不会触发完成，必须执行 1 次真实经营动作。" % [str(g_meta.get("why", "")), str(g_meta.get("where", ""))]
				hint_txt = "在地图建造/升级 1 台设备，或立项/启封新项目迈出第一步"
				target_chip_text = "迈出第一步" if target_control != null else ""
	elif not f01_on:
		act = 1
		if fm.information.visible and fm.information.page == "region":
			if fm.information.confirmation.visible:
				step_id = "ACT1_CONFIRM_F01"
				target_control = fm.information.confirmation.ok_btn
				title_txt = "CH-01 老陈 · 第 1/4 幕 · 接班复电"
				line_txt = "确认启封后，F01 厂区会立刻开放施工网格，你才能在上面放设备。"
				hint_txt = "点击高亮的「确认」按钮"
				target_chip_text = "点「确认」启封"
			else:
				step_id = "ACT1_UNLOCK_F01"
				target_control = fm.information.region_cards["F01"]["button"]
				_ensure_info_scroll(fm, target_control)
				title_txt = "CH-01 老陈 · 第 1/4 幕 · 接班复电"
				line_txt = "F01 厂区免费即可启封，不启封就无法在地图上建造任何设备。"
				hint_txt = "点击 F01 的「免费解锁」按钮"
				target_chip_text = "点「免费解锁」"
		else:
			step_id = "ACT1_OPEN_REGION"
			target_control = fm.information_buttons.get("region")
			title_txt = "CH-01 老陈 · 第 1/4 幕 · 接班复电"
			line_txt = "我是退休总工老陈。必须先在「区域」启封 1 号厂区，地图上才能动工发电。"
			hint_txt = "点击左侧高亮的「区域」入口"
			target_chip_text = "点左侧「区域」"
	elif not has_gen:
		act = 2
		if fm.information.visible:
			step_id = "ACT1_BACK_TO_MAP"
			target_control = fm.information.back
			title_txt = "CH-01 老陈 · 第 1/4 幕 · 接班复电"
			line_txt = "1 号厂区已启封，回地图现场才能把第一台发电机摆下去。"
			hint_txt = "点击左上角「返回地图」"
			target_chip_text = "返回地图现场"
		elif not _can_afford(fm, "G1"):
			step_id = "ACT2_FALLBACK_FUNDS"
			blocking = false
			title_txt = "CH-01 老陈 · 第 2/4 幕 · 点火与降温"
			line_txt = "资金暂不足以建造风力发电机（G1），已放开限制让你先自由调整。"
			hint_txt = "已放行自由操作，随时可跳过引导"
		elif fm.building_kind() == "G1":
			step_id = "ACT2_PLACE_G1"
			target_control = fm.view
			map_free_build = true
			recommended_kind = "G1"
			recommended_cell = _pick_recommended_cell(fm, "G1", Vector2i(-1, -1))
			title_txt = "CH-01 老陈 · 第 2/4 幕 · 点火与降温"
			line_txt = "发电机是整座电厂的电源起点，放到推荐位或任意合法空位都能立刻开机。"
			hint_txt = "在推荐位或任意合法格左键放置风力发电机（G1）"
			target_chip_text = "在此放风力机"
		elif not fm.build_open:
			step_id = "ACT2_OPEN_BUILD_G1"
			target_control = fm.nav_build_btn
			title_txt = "CH-01 老陈 · 第 2/4 幕 · 点火与降温"
			line_txt = "没有发电机就没有电能可卖，先打开「建造」挑一台起步风力发电机。"
			hint_txt = "点击左侧高亮的「建造」按钮"
			target_chip_text = "打开「建造」"
		else:
			step_id = "ACT2_SELECT_G1"
			target_control = _ensure_build_kind(fm, "G1")
			title_txt = "CH-01 老陈 · 第 2/4 幕 · 点火与降温"
			line_txt = "风力发电机（G1）造价低、上手稳，能立刻开始产电并带动整套供电链。"
			hint_txt = "点击建造栏中的「G1 风力发电机」"
			target_chip_text = "选风力机（G1）"
	elif not has_cooler:
		act = 2
		heat_cell = task_eval.get("first_gen_cell", Vector2i(-1, -1))
		if fm.information.visible:
			step_id = "ACT2_BACK_TO_MAP"
			target_control = fm.information.back
			title_txt = "CH-01 老陈 · 第 2/4 幕 · 点火与降温"
			line_txt = "刚开机的发电机正在升温，回地图看温度变化才能及时处理。"
			hint_txt = "点击「返回地图」"
			target_chip_text = "返回地图查看"
		elif not heat_alert_triggered:
			step_id = "ACT2_HEAT_WAIT"
			target_control = fm.view
			map_free_build = true
			var rem: float = maxf(0.0, HEAT_DELAY_S - heat_wait_elapsed)
			title_txt = "CH-01 老陈 · 第 2/4 幕 · 监测温度"
			line_txt = "风机一运行就会持续发热，先观察 2 秒确认升温状态。"
			hint_txt = "监测升温中（%.1fs）……" % rem
		elif not _can_afford(fm, "C1"):
			step_id = "ACT2_FALLBACK_FUNDS_C1"
			blocking = false
			title_txt = "CH-01 老陈 · 第 2/4 幕 · 升温警报"
			line_txt = "温度上来了但资金不足以建散热风扇（C1），已放开操作限制。"
			hint_txt = "已放行自由操作"
		elif fm.building_kind() == "C1":
			step_id = "ACT2_PLACE_C1"
			alert_mode = true
			target_control = fm.view
			map_free_build = true
			recommended_kind = "C1"
			recommended_cell = _pick_cooler_cell(fm, heat_cell)
			title_txt = "CH-01 老陈 · 升温警报"
			line_txt = "风机一开就会发热，风扇贴着它的一条边放，才能帮它散热。"
			hint_txt = "在青色推荐位（或任意合法格）放置散热风扇（C1）"
			target_chip_text = "在风机旁放风扇"
		elif not fm.build_open:
			step_id = "ACT2_OPEN_BUILD_C1"
			alert_mode = true
			target_control = fm.nav_build_btn
			title_txt = "CH-01 老陈 · 升温警报"
			line_txt = "风机持续升温，不加邻格散热会过热损毁停机，马上打开「建造」装风扇。"
			hint_txt = "点击左侧高亮的「建造」按钮"
			target_chip_text = "打开「建造」装风扇"
		else:
			step_id = "ACT2_SELECT_C1"
			alert_mode = true
			target_control = _ensure_build_kind(fm, "C1")
			title_txt = "CH-01 老陈 · 升温警报"
			line_txt = "散热风扇（C1）必须紧挨发热设备的一条边放，才能把热量压下去。"
			hint_txt = "点击建造栏中的「C1 散热风扇」"
			target_chip_text = "选散热风扇（C1）"
	elif not has_sold:
		act = 3
		if fm.information.visible:
			step_id = "ACT3_BACK_TO_MAP"
			target_control = fm.information.back
			title_txt = "CH-01 老陈 · 第 3/4 幕 · 接通供电链"
			line_txt = "回地图补齐剩余供电环节，整条链贯通后才能卖出第一笔电。"
			hint_txt = "点击「返回地图」"
			target_chip_text = "返回地图补链"
		elif not missing_chain.is_empty():
			var next_k: String = String(missing_chain[0])
			var meta: Dictionary = CHAIN_META.get(next_k, {
				"name": next_k, "line": "建造 " + next_k, "place": "放置 " + next_k,
				"chip_open": "打开建造", "chip_select": "选 " + next_k, "chip_place": "放置 " + next_k
			})
			var built_cnt: int = 5 - missing_chain.size()
			if not _can_afford(fm, next_k):
				step_id = "ACT3_FALLBACK_FUNDS_" + next_k
				blocking = false
				title_txt = "CH-01 老陈 · 第 3/4 幕（%d/5）" % built_cnt
				line_txt = "资金不够建 %s 了，已放开操作限制，调整后再补齐供电链。" % meta["name"]
				hint_txt = "已放行自由操作"
			elif fm.building_kind() == next_k:
				step_id = "ACT3_PLACE_" + next_k
				target_control = fm.view
				map_free_build = true
				recommended_kind = next_k
				recommended_cell = _pick_recommended_cell(fm, next_k, heat_cell)
				title_txt = "CH-01 老陈 · 第 3/4 幕（%d/5）· 放置 %s" % [built_cnt + 1, next_k]
				line_txt = meta["place"]
				hint_txt = "点击青色推荐位或地图任意合法格放置 %s" % next_k
				target_chip_text = meta["chip_place"]
			elif not fm.build_open:
				step_id = "ACT3_OPEN_BUILD_" + next_k
				target_control = fm.nav_build_btn
				title_txt = "CH-01 老陈 · 第 3/4 幕（%d/5）· 接通供电链" % [built_cnt + 1]
				line_txt = meta["line"]
				hint_txt = "点击左侧高亮的「建造」按钮"
				target_chip_text = meta["chip_open"]
			else:
				step_id = "ACT3_SELECT_" + next_k
				target_control = _ensure_build_kind(fm, next_k)
				title_txt = "CH-01 老陈 · 第 3/4 幕（%d/5）· 选择 %s" % [built_cnt + 1, next_k]
				line_txt = meta["line"]
				hint_txt = "点击建造栏中的「%s」" % meta["name"]
				target_chip_text = meta["chip_select"]
		else:
			step_id = "ACT3_WAIT_INCOME"
			target_control = fm.view
			map_free_build = true
			var wait_inc: Dictionary = _build_income_explanation(fm)
			title_txt = "CH-01 老陈 · 第 3/4 幕 · 并网通电"
			line_txt = str(wait_inc.get("line", "五件套已放齐，稍等一秒即可完成首笔售电结算。"))
			extra_txt = str(wait_inc.get("detail", ""))
			hint_txt = "等待首次售电结算，可在右侧查看「收入与供电 → 供电路径」"
	else:
		act = 4
		var tech_id := _pick_research_target(fm)
		var rp_now: int = int(Dec.parse(w["rp_uRP"])["v"] / 1000000)
		var inc_info: Dictionary = _build_income_explanation(fm)
		var rp_info: String = _build_pre_research_explanation(fm, tech_id, rp_now)
		if tech_id == "":
			step_id = "ACT4_FALLBACK_NO_TECH"
			blocking = false
			title_txt = "CH-01 老陈 · 第 4/4 幕 · 首次研究"
			line_txt = "当前研究点为 %d 点，暂不足以立项首项科技，已放开自由经营。" % rp_now
			extra_txt = rp_info
			hint_txt = "建「研究室」并留出余电攒够研究点后，再打开「研究」立项"
		elif fm.information.visible and fm.information.page == "research":
			if fm.information.confirmation.visible:
				step_id = "ACT4_CONFIRM_TECH"
				target_control = fm.information.confirmation.ok_btn
				title_txt = "CH-01 老陈 · 第 4/4 幕 · 首次研究"
				line_txt = "确认后将花费 %d 点研究点完成「%s」立项，解锁单座升级资格。" % [int(fm.session.cat.nodes[tech_id]["cost_RP"]), tech_id]
				extra_txt = rp_info
				hint_txt = "点击高亮的「确认」按钮"
				target_chip_text = "点「确认」立项"
			elif fm.information.tech_detail == tech_id and fm.information.research_go != null and fm.information.research_go.is_visible_in_tree():
				step_id = "ACT4_START_TECH"
				target_control = fm.information.research_go
				_ensure_info_scroll(fm, target_control)
				title_txt = "CH-01 老陈 · 第 4/4 幕 · 首次研究"
				line_txt = "立项「%s」需花费 %d 点研究点；完成后设备不会自动升级，需到「设备」逐座花金币升级。" % [tech_id, int(fm.session.cat.nodes[tech_id]["cost_RP"])]
				extra_txt = rp_info
				hint_txt = "点击高亮的「研究」按钮"
				target_chip_text = "点「研究」立项"
			else:
				step_id = "ACT4_SELECT_TECH"
				target_control = fm.information.research_cards[tech_id]["button"] if fm.information.research_cards.has(tech_id) else null
				_ensure_info_scroll(fm, target_control)
				title_txt = "CH-01 老陈 · 第 4/4 幕 · 首次研究"
				line_txt = "选中「%s」查看花费与解锁效果，研究后才拿到单座 1 级改良资格。" % tech_id
				extra_txt = rp_info
				hint_txt = "点击高亮的「%s」科技卡片" % tech_id
				target_chip_text = "点选「%s」" % tech_id
		else:
			step_id = "ACT4_OPEN_RESEARCH"
			target_control = fm.information_buttons.get("research")
			title_txt = "CH-01 老陈 · 第 4/4 幕 · 首次研究"
			line_txt = str(inc_info.get("line", "电费已入账！")) + " 左侧「任务」可随时查看未完成目标的进度、奖励与差额；先点「研究」拿下首项科技。"
			extra_txt = rp_info + "\n任务入口：左侧「任务」按钮（快捷键 T）随时汇总新手主线与长期目标的真实进度、奖励与差额。"
			hint_txt = "点击左侧高亮的「研究」入口"
			target_chip_text = "打开「研究」"

	title_label.text = title_txt
	_raw_body_text = line_txt
	_raw_extra_text = extra_txt
	_raw_hint_text = hint_txt
	hint_label.text = hint_txt
	if step_id != _prev_step_id:
		_prev_step_id = step_id
		detail_expanded = false
	var has_extra := not extra_txt.is_empty()
	if detail_toggle_btn != null:
		detail_toggle_btn.visible = has_extra
		detail_toggle_btn.text = "收起详情 ▴" if detail_expanded else "展开详情 ▾"
	if extra_label != null:
		extra_label.visible = has_extra and detail_expanded
	_apply_card_mood(alert_mode, farewell_mode)
	_last_wrap_key = ""
	_update_geometry()
	_queue_deferred_geometry_refresh()
	queue_redraw()


func _stop_main_onboarding() -> void:
	active = false
	blocking = false
	act = 0
	step_id = ""
	target_control = null
	has_hole = false
	map_free_build = false
	recommended_cell = Vector2i(-1, -1)
	recommended_kind = ""
	recommended_cell_rect = Rect2()
	heat_cell = Vector2i(-1, -1)
	heat_cell_rect = Rect2()
	target_chip_text = ""
	target_chip_rect = Rect2()
	if radio_card != null:
		radio_card.visible = false


func _build_income_explanation(fm) -> Dictionary:
	if fm == null or fm.session == null or fm.session.cat == null or fm.session.eco == null or fm.session.world.is_empty():
		return {"line": "等待供电链结算第一笔电费。", "detail": ""}
	var w: Dictionary = fm.session.world
	var eco = fm.session.eco
	var ph_idx: int = eco.phase_index(w["t"])
	var ph: Dictionary = eco.phases[ph_idx]
	var price_c: float = float(ph["price_mC"][0]) / 1000.0
	var bal_str: String = IncomeSummary.coins2(w["coins_uC"])
	var missing: Array = fm._task_eval.get("missing_chain", [])
	var sold_str := "0"
	var cur_uC_str := "0"
	if fm.overview != null and fm.overview.data.has("income"):
		var inc_d: Dictionary = fm.overview.data["income"]
		if inc_d.get("sold_mE") != null:
			sold_str = str(inc_d.get("sold_mE"))
		if inc_d.get("current_uC") != null:
			cur_uC_str = str(inc_d.get("current_uC"))
	var sold_mE: int = int(sold_str) if sold_str.is_valid_int() else 0
	var cur_uC: int = int(cur_uC_str) if cur_uC_str.is_valid_int() else 0
	if not missing.is_empty() or sold_mE <= 0 or cur_uC <= 0:
		var miss_names: Array[String] = []
		for mk in missing:
			miss_names.append(String(STAGE_LABELS.get(mk, mk)))
		var miss_str := "、".join(miss_names) if not miss_names.is_empty() else "链路未完全贯通或当前无售出电量"
		return {
			"line": "当前实际售电为 0（缺：%s），发电额定出力不等于实际进账。" % miss_str,
			"detail": "请看右侧「收入与供电 → 供电路径」排查卡在哪一环，贯通后才会按实际售电 × 当前电价（%.3f 金/电）每秒进账。" % price_c,
		}
	var sold_e_str: String = IncomeSummary.energy(sold_str)
	var inc_str: String = IncomeSummary.coins2(cur_uC_str)
	# Item 3 fix3: strictly match unit price to the SAME settled tick as sold_mE & current_uC
	var settled_price_c: float = float(cur_uC) / float(sold_mE) / 1000.0
	if fm._income_view is Dictionary:
		var ls = fm._income_view.get("latest_step")
		if typeof(ls) == TYPE_DICTIONARY and typeof(ls.get("metrics")) == TYPE_DICTIONARY:
			var pm = ls["metrics"].get("price_mC")
			if typeof(pm) == TYPE_ARRAY and pm.size() > 0:
				var p0: int = int(pm[0])
				if sold_mE * p0 == cur_uC:
					settled_price_c = float(p0) / 1000.0
	var shift_note := ""
	if absf(price_c - settled_price_c) > 0.0001:
		shift_note = "（新时段电价 %.3f 金/电将于下秒起生效）" % price_c
	return {
		"line": "电费进账了！最近一笔实售 %s 电量/秒 × 成交电价 %.3f 金/电 = %s 金/秒%s（当前余额 %s 金，含一次性任务奖励，持续收入看每秒售电）。" % [
			sold_e_str, settled_price_c, inc_str, shift_note, bal_str
		],
		"detail": "额定发电量不等于售电收入，右侧「收入与供电 → 供电路径」可随时核对实售电量。",
	}


func _build_pre_research_explanation(fm, tech_id: String, rp_now: int) -> String:
	var target_id := tech_id if not tech_id.is_empty() else "T1-01"
	var cost_rp := 120
	var tech_name := "单座一级改良"
	if fm != null and fm.session != null and fm.session.cat != null and fm.session.cat.nodes.has(target_id):
		var nd: Dictionary = fm.session.cat.nodes[target_id]
		cost_rp = int(nd["cost_RP"])
		tech_name = String(nd["name"])
	var lab_note := "当前 120 点研究点来自第 3 幕一次性任务奖励；后续需建「研究室」并靠余电产出研究点（售电优先时可能没有余电）。"
	if rp_now < cost_rp:
		var short_rp := cost_rp - rp_now
		return "「%s %s」需 %d 点研究点，当前仅 %d 点（还差 %d 点）。请建「研究室」并确保有余电后再来研究（不会强制消费）。" % [
			target_id, tech_name, cost_rp, rp_now, short_rp
		]
	return "%s立项「%s %s」花费 %d 点研究点，仅解锁 1 级改良资格（不自动升级），研究完需到「设备」逐座花金币升级。" % [
		lab_note, target_id, tech_name, cost_rp
	]


func _build_upgrade_preview(fm) -> String:
	_farewell_upgrade_dev_id = 0
	if fm == null or fm.session == null or fm.session.cat == null or fm.session.world.is_empty():
		return "下一步：去「设备」页按需逐座升级（不会自动升级，且受链路吞吐与需求限制不保证收入同比例上涨）。"
	var cat = fm.session.cat
	var w: Dictionary = fm.session.world
	var pick: Dictionary = {}
	for d in w["devices"]:
		if d["kind"] == "G1" and int(d["level"]) < 2:
			pick = d
			break
	if pick.is_empty():
		for d in w["devices"]:
			if int(d["level"]) < 2:
				pick = d
				break
	if pick.is_empty():
		return "科技已解锁单座 1 级资格，但不会自动升级；后续有新设备时可到「设备」逐座升级（不保证收入同比例上涨）。"
	_farewell_upgrade_dev_id = int(pick["id"])
	var kd: Dictionary = cat.kinds[pick["kind"]]
	var lv: int = int(pick["level"])
	var fee_c: int = int(kd["upgrade_C"][lv])
	var eff: String = fm._upgrade_effect(pick)
	var coins_c: int = int(World.coins_uC(w) / Dec.UC_PER_C)
	var fund_note := "当前余额足够" if coins_c >= fee_c else ("当前还差 %d 金，可等售电攒够后再升" % (fee_c - coins_c))
	return "研究不会自动升级：以 #%d %s（%s）升至 %d 级为例，需 %d 金（%s），效果：%s；受链路吞吐、散热与需求限制，不保证收入同比例上涨。" % [
		_farewell_upgrade_dev_id, kd["name"], pick["kind"], lv + 1, fee_c, fund_note, eff
	]


func _pick_next_goal_text(fm, task_eval: Dictionary) -> String:
	var goals: Array = task_eval.get("goals", [])
	var w: Dictionary = fm.session.world if (fm != null and fm.session != null) else {}
	for g in goals:
		if bool(g.get("done", false)):
			continue
		var gid: String = String(g.get("id", ""))
		var title: String = String(g.get("title", gid))
		var prog := ""
		if gid == "GOAL_TECH_2":
			var done_n: int = maxi(0, w.get("researched", []).size() - 1)
			prog = "（%d/2）" % mini(done_n, 2)
		elif gid == "GOAL_DEVICES_5":
			prog = "（%d/5）" % mini(w.get("devices", []).size(), 5)
		elif gid == "GOAL_COINS_3000":
			var cc: int = int(World.coins_uC(w) / Dec.UC_PER_C)
			prog = "（%d/3000 金）" % cc
		var copy: Dictionary = GOAL_GUIDE_COPY.get(gid, {
			"why": String(g.get("desc", "")),
			"where": "打开左侧「任务」查看具体进度与奖励。",
		})
		return "下一推荐目标：%s%s — 为什么做：%s 去哪里做：%s" % [title, prog, copy["why"], copy["where"]]
	return "当前阶段目标已全部达成，可点「查看任务」或「查看帮助」自由拓展厂区。"


func _sync_maintenance_followup(fm) -> void:
	if fm == null or fm.session == null or fm.session.cat == null or fm.session.world.is_empty():
		maint_active = false
		if maint_card != null:
			maint_card.visible = false
		visible = false
		return
	var cat = fm.session.cat
	var w: Dictionary = fm.session.world
	if not fm.navigation_state.has("maint_pending"):
		fm.navigation_state["maint_pending"] = {}
	var mp_map: Dictionary = fm.navigation_state["maint_pending"]
	var pending_dirty := false
	var lr = w.get("last_report")
	var has_offline_repairs: bool = typeof(lr) == TYPE_DICTIONARY and int(lr.get("repairs", 0)) > 0

	# 0a-pre. Consume exact repairs completed during offline catch-up (works even on first open of legacy saves without maint_pending)
	var off_evs: Array = fm.session.take_offline_repaired_events() if fm.session.has_method("take_offline_repaired_events") else []
	for ev in off_evs:
		var edid: int = int(ev.get("id", 0))
		var eth: bool = bool(ev.get("thermal", false))
		var eend: int = int(ev.get("end_t", 0))
		if edid <= 0:
			continue
		var ekey := "%d:recovered:%d" % [edid, eend]
		if _is_maint_dismissed(fm, ekey):
			continue
		var cur_mp: Dictionary = mp_map.get(edid, {})
		if cur_mp.is_empty() or bool(cur_mp.get("thermal", false)) != eth or int(cur_mp.get("end_t", -1)) != eend:
			mp_map[edid] = {"thermal": eth, "end_t": eend}
			pending_dirty = true
		_maint_tracked[edid] = {
			"saw_repairing": true,
			"thermal": eth,
			"offline": true,
			"end_t": eend,
			"dismiss_key": ekey,
		}

	# 0a. Hydrate persisted pending repairs / unconfirmed recoveries from navigation-progress.txt
	for raw_k in mp_map.keys():
		var pdid: int = int(raw_k)
		var ent: Dictionary = mp_map[raw_k]
		var pend_t: int = int(ent.get("end_t", 0))
		var pth: bool = bool(ent.get("thermal", false))
		var pkey := "%d:recovered:%d" % [pdid, pend_t]
		if _is_maint_dismissed(fm, pkey):
			mp_map.erase(raw_k)
			_maint_tracked.erase(pdid)
			pending_dirty = true
			continue
		if not _maint_tracked.has(pdid):
			var ptd: Dictionary = World.device(w, pdid)
			var done_offline: bool = has_offline_repairs and not ptd.is_empty() and ptd["repair"] == null and ptd["status"] == "ok"
			_maint_tracked[pdid] = {
				"saw_repairing": true,
				"thermal": pth,
				"offline": done_offline,
				"end_t": pend_t,
				"dismiss_key": pkey,
			}

	# 0b. Update per-device repair tracker for ALL live devices BEFORE modal/page block check
	# so repairs started on the Devices page or right before page close are immediately persisted.
	var live_ids: Dictionary = {}
	for d in w["devices"]:
		var did: int = int(d["id"])
		live_ids[did] = true
		if d["repair"] != null:
			var prev: Dictionary = _maint_tracked.get(did, {})
			var rep_d: Dictionary = d["repair"]
			var is_th: bool = d["status"] == "heat_broken" or str(rep_d.get("kind", "")) == "thermal" or str(rep_d.get("mode", "")) == "thermal" or bool(prev.get("thermal", false))
			var end_t: int = int(rep_d.get("end_t", int(rep_d.get("done_t", int(rep_d.get("started_t", 0))))))
			var dkey := "%d:recovered:%d" % [did, end_t]
			_maint_tracked[did] = {
				"saw_repairing": true,
				"thermal": is_th,
				"offline": false,
				"end_t": end_t,
				"dismiss_key": dkey,
			}
			var cur_ent: Dictionary = mp_map.get(did, {})
			if cur_ent.is_empty() or bool(cur_ent.get("thermal", false)) != is_th or int(cur_ent.get("end_t", -1)) != end_t:
				mp_map[did] = {"thermal": is_th, "end_t": end_t}
				pending_dirty = true
		elif d["status"] in ["heat_broken", "normal_expired"]:
			# Repair was cancelled (back to broken without completing) -> drop stale pending record
			if mp_map.has(did) or mp_map.has(str(did)):
				mp_map.erase(did)
				mp_map.erase(str(did))
				pending_dirty = true
			_maint_tracked[did] = {
				"saw_repairing": false,
				"thermal": d["status"] == "heat_broken",
				"offline": false,
				"end_t": 0,
				"dismiss_key": "",
			}

	# Prune deleted devices from both runtime tracker and persisted pending map
	for tracked_id in _maint_tracked.keys():
		if not live_ids.has(tracked_id):
			_maint_tracked.erase(tracked_id)
	for raw_k in mp_map.keys():
		if not live_ids.has(int(raw_k)):
			mp_map.erase(raw_k)
			pending_dirty = true
	if not live_ids.is_empty() and fm.navigation_state.has("maint_dismissed"):
		var md_map: Dictionary = fm.navigation_state["maint_dismissed"]
		for raw_dk in md_map.keys():
			var dparts := str(raw_dk).split(":", false)
			if dparts.size() >= 2 and dparts[0].is_valid_int() and not live_ids.has(int(dparts[0])):
				md_map.erase(raw_dk)
				_maint_dismissed_keys.erase(raw_dk)
				pending_dirty = true
	if pending_dirty and fm.session.store != null:
		fm.persist_navigation_state() if fm.has_method("persist_navigation_state") else NavigationProgress.remember(fm.session.store, fm.navigation_state)

	var info_open: bool = fm.information != null and bool(fm.information.visible)
	var blocked: bool = _blocking_modal_open() or info_open
	_last_maint_blocked = blocked
	if blocked:
		maint_active = false
		if maint_card != null:
			maint_card.visible = false
		visible = false
		return

	# 1. Collect all pending recovered devices (show one by one: still-OFF / paused first, then by id)
	var recovered_list: Array = []
	for tracked_id in _maint_tracked.keys():
		var info: Dictionary = _maint_tracked[tracked_id]
		if not bool(info.get("saw_repairing", false)):
			continue
		var td: Dictionary = World.device(w, int(tracked_id))
		if td.is_empty() or td["repair"] != null or td["status"] != "ok":
			continue
		var rec_key: String = str(info.get("dismiss_key", ""))
		if rec_key.is_empty():
			rec_key = "%d:recovered" % int(tracked_id)
		if _is_maint_dismissed(fm, rec_key):
			_maint_tracked.erase(tracked_id)
			if mp_map.has(int(tracked_id)) or mp_map.has(str(tracked_id)):
				mp_map.erase(int(tracked_id))
				mp_map.erase(str(tracked_id))
				if fm.session.store != null:
					fm.persist_navigation_state() if fm.has_method("persist_navigation_state") else NavigationProgress.remember(fm.session.store, fm.navigation_state)
			continue
		var fr_chk: Dictionary = World.field_rec(w, td["field"])
		var needs_restart: bool = bool(fr_chk.get("paused", false)) or not bool(td.get("gen_on", true))
		recovered_list.append({
			"did": int(tracked_id),
			"d": td,
			"info": info,
			"rec_key": rec_key,
			"needs_restart": needs_restart,
		})

	if not recovered_list.is_empty():
		recovered_list.sort_custom(func(a, b):
			if a["needs_restart"] != b["needs_restart"]:
				return a["needs_restart"]
			return int(a["did"]) < int(b["did"]))
		var rec: Dictionary = recovered_list[0]
		var td: Dictionary = rec["d"]
		var rdid: int = int(rec["did"])
		var rinfo: Dictionary = rec["info"]
		var nm: String = cat.kinds[td["kind"]]["name"]
		var fr: Dictionary = World.field_rec(w, td["field"])
		var is_paused: bool = bool(fr.get("paused", false))
		var is_off: bool = not bool(td.get("gen_on", true))
		var run_note := "当前已恢复正常运行并继续发电。"
		if is_paused:
			run_note = "注意：场地当前处于「暂停」状态，需取消暂停才会重新发电。"
		elif is_off:
			run_note = "注意：该设备开关当前处于「关闭」状态，需手动开启才会重新发电（系统不会代你自动开机）。"
		var extra_th := "此次为过热损坏修复，请务必检查邻格散热是否充足，确认后点击「定位并去恢复发电」手动恢复开关。" if bool(rinfo.get("thermal", false)) else ""
		var off_tag := "（离线完工）" if bool(rinfo.get("offline", false)) else ""
		var more_rec := ("（另有 %d 台已修好待确认）" % (recovered_list.size() - 1)) if recovered_list.size() > 1 else ""
		_show_maint_card(
			rdid, "recovered",
			"老陈回访 · 设备 #%d 已修好%s%s" % [rdid, off_tag, more_rec],
			"#%d %s 已完成维修。%s%s" % [rdid, nm, run_note, extra_th],
			Color("#e8a84b") if (is_off or is_paused) else Color("#5fd67a"),
			is_off or is_paused,
			"定位并去恢复发电" if (is_off or is_paused) else "定位并去确认维修",
			str(rec["rec_key"])
		)
		return

	# 2. Scan for highest-priority abnormal generator: heat-broken > normal-expired > low-life
	var alerts: Array = []
	for d in w["devices"]:
		var ms := FieldView.status_modes_with_cat(cat, d)
		if ms.is_empty():
			continue
		var m0: String = ms[0]
		if not m0 in ["heat-broken", "normal-expired", "low-life"]:
			continue
		var sev := ["heat-broken", "normal-expired", "low-life"].find(m0)
		alerts.append({"d": d, "mode": m0, "sev": sev})

	if alerts.is_empty():
		maint_active = false
		maint_stage = ""
		_maint_active_dismiss_key = ""
		if maint_card != null:
			maint_card.visible = false
		visible = false
		return

	alerts.sort_custom(func(a, b):
		if a["sev"] != b["sev"]:
			return a["sev"] < b["sev"]
		return int(a["d"]["id"]) < int(b["d"]["id"]))

	var chosen: Dictionary = {}
	for al in alerts:
		var ad: Dictionary = al["d"]
		var amode: String = al["mode"]
		var adid: int = int(ad["id"])
		var akey := ("%d:low-life" % adid) if amode == "low-life" else ("%d:stopped" % adid)
		if not _is_maint_dismissed(fm, akey):
			chosen = al
			chosen["key"] = akey
			break

	if chosen.is_empty():
		maint_active = false
		maint_stage = ""
		_maint_active_dismiss_key = ""
		if maint_card != null:
			maint_card.visible = false
		visible = false
		return

	var d: Dictionary = chosen["d"]
	var mode: String = chosen["mode"]
	var did: int = int(d["id"])
	var dkey: String = str(chosen["key"])
	var nm: String = cat.kinds[d["kind"]]["name"]
	var quote: Dictionary = Commands.repair_quote(cat, d)
	var fee_c: int = int(quote["fee_C"])
	var dur_s: int = int(quote["dur_s"])
	var coins_c: int = int(World.coins_uC(w) / Dec.UC_PER_C)
	var extra_cnt_str := ("（另有 %d 台设备异常）" % (alerts.size() - 1)) if alerts.size() > 1 else ""

	if mode == "low-life":
		var pct: int = FieldView.life_pct(cat, d)
		_show_maint_card(
			did, "low-life",
			"老陈提醒 · 首次寿命预警%s" % extra_cnt_str,
			"#%d %s 剩余寿命约 %d%%，耗尽后会停机断电。届时普通维修预计花费 %d 金、耗时 %d 秒，提前留好维修资金。" % [
				did, nm, pct, fee_c, dur_s
			],
			Color("#e8a84b"), true, "定位并去确认维修", dkey
		)
	else:
		var cause_str := "过热损坏停机（修好前请先补齐邻格散热，避免再次烧毁）" if mode == "heat-broken" else "寿命耗尽停机"
		var fund_str := ""
		if coins_c < fee_c:
			fund_str = "当前余额不足，还差 %d 金——可先等其他机组售电、暂停或拆卖闲置设备筹款。" % (fee_c - coins_c)
		else:
			fund_str = "余额充足，点下方「定位并去确认维修」选中设备后由你亲自确认（不会自动扣费）。"
		_show_maint_card(
			did, "stopped",
			"老陈提醒 · 设备停机待修%s" % extra_cnt_str,
			"#%d %s 因%s。维修费 %d 金、耗时 %d 秒。%s" % [did, nm, cause_str, fee_c, dur_s, fund_str],
			Color("#f06449"), true, "定位并去确认维修", dkey
		)


func _is_repair_confirm_popup_open(fm) -> bool:
	return fm != null and is_instance_valid(fm) and fm.device_popup != null and bool(fm.device_popup.visible) and str(fm.device_popup.mode) == "repair_confirm"


func _show_maint_card(did: int, stage: String, title_txt: String, body_txt: String, accent: Color, show_locate: bool, locate_label: String = "定位并去确认维修", dismiss_key: String = "") -> void:
	maint_active = true
	maint_stage = stage
	maint_dev_id = did
	_maint_active_dismiss_key = dismiss_key if not dismiss_key.is_empty() else ("%d:%s" % [did, stage])
	if _is_repair_confirm_popup_open(host):
		if maint_card != null:
			maint_card.visible = false
		visible = active
		queue_redraw()
		return
	visible = true
	if radio_card != null:
		radio_card.visible = false
	if maint_card != null:
		maint_card.visible = true
	_maint_style.border_color = accent
	maint_title.text = title_txt
	maint_title.add_theme_color_override("font_color", accent.lightened(0.22))
	_maint_raw_body = body_txt
	maint_locate_btn.text = locate_label
	maint_locate_btn.visible = show_locate
	maint_devices_btn.visible = true
	_maint_wrap_key = ""
	_position_maint_card(get_viewport_rect())
	queue_redraw()


func _position_maint_card(vp: Rect2) -> void:
	if maint_card == null or not maint_card.visible:
		return
	var margin := 16.0 if vp.size.x < 960.0 else 20.0
	var card_w := clampf(roundf(vp.size.x * 0.36), 360.0, 520.0)
	card_w = minf(card_w, maxf(320.0, vp.size.x - margin * 2.0))
	var font := maint_body.get_theme_font("font")
	var wkey := "%d|%s" % [int(card_w), _maint_raw_body]
	if wkey != _maint_wrap_key:
		_maint_wrap_key = wkey
		maint_body.text = wrap_cjk_kinsoku(_maint_raw_body, font, 15, card_w - 36.0)
	maint_card.custom_minimum_size.x = card_w
	maint_card.size = Vector2(card_w, 0.0)
	var ms := maint_card.get_combined_minimum_size()
	var cw := minf(maxf(card_w, ms.x), maxf(320.0, vp.size.x - margin * 2.0))
	var ch := maxf(110.0, ms.y)
	maint_card.size = Vector2(cw, ch)
	var bottom_limit := _bottom_limit_y(vp, margin)
	var center_x := (vp.size.x - cw) * 0.5
	var map_r := _map_visible_rect(vp)
	if map_r.size.x >= cw + 16.0 and not (host != null and host.information != null and host.information.visible):
		center_x = map_r.position.x + (map_r.size.x - cw) * 0.5
	var base_x := clampf(center_x, margin, maxf(margin, vp.size.x - cw - margin))
	var base_y := clampf(bottom_limit - ch, margin, maxf(margin, bottom_limit - ch))
	var best_pos := Vector2(base_x, base_y)
	if host != null and is_instance_valid(host) and host.device_popup != null and bool(host.device_popup.visible):
		var dp_r: Rect2 = host.device_popup.get_global_rect()
		if dp_r.size.x > 1.0 and dp_r.size.y > 1.0:
			var lo_x := maxf(margin, map_r.position.x + 8.0) if map_r.size.x >= cw + 16.0 else margin
			var hi_x := minf(vp.size.x - cw - margin, map_r.end.x - cw - 8.0) if map_r.size.x >= cw + 16.0 else maxf(margin, vp.size.x - cw - margin)
			var cands: Array[Vector2] = [
				Vector2(base_x, base_y),
				Vector2(lo_x, base_y),
				Vector2(hi_x, base_y),
			]
			var best_ov := INF
			for cp in cands:
				var cr := Rect2(cp, Vector2(cw, ch))
				var inter := cr.intersection(dp_r.grow(6.0))
				var ov := maxf(0.0, inter.size.x) * maxf(0.0, inter.size.y)
				if ov < best_ov:
					best_ov = ov
					best_pos = cp
					if ov <= 0.1:
						break
	maint_card.position = best_pos


static func _is_ascii_word_char(ch: String) -> bool:
	if ch.is_empty():
		return false
	var cp := ch.unicode_at(0)
	return (cp >= 48 and cp <= 57) or (cp >= 65 and cp <= 90) or (cp >= 97 and cp <= 122) or ch == "-" or ch == "_" or ch == "/" or ch == "." or ch == "%"


static func _tokenize_cjk(raw: String) -> Array[String]:
	var tokens: Array[String] = []
	var i := 0
	var n := raw.length()
	while i < n:
		var ch := raw[i]
		if ch == "\n":
			tokens.append("\n")
			i += 1
		elif _is_ascii_word_char(ch):
			var j := i + 1
			while j < n and _is_ascii_word_char(raw[j]):
				j += 1
			tokens.append(raw.substr(i, j - i))
			i = j
		elif ch == "—" and i + 1 < n and raw[i + 1] == "—":
			tokens.append("——")
			i += 2
		elif ch == "…" and i + 1 < n and raw[i + 1] == "…":
			tokens.append("……")
			i += 2
		else:
			tokens.append(ch)
			i += 1
	return tokens


static func wrap_cjk_kinsoku(raw: String, font: Font, font_size: int, max_width: float) -> String:
	if raw.is_empty() or font == null or max_width <= 40.0:
		return raw
	var avail := maxf(40.0, max_width - 6.0)
	var paragraphs := raw.split("\n")
	var out_paragraphs: Array[String] = []
	for para in paragraphs:
		var tokens := _tokenize_cjk(para)
		var lines: Array[Array] = [[]]
		var cur_text := ""
		for tok in tokens:
			var cur_line: Array = lines[lines.size() - 1]
			var cand := cur_text + tok
			var cand_w := font.get_string_size(cand, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
			if cur_line.is_empty() or cand_w <= avail:
				cur_line.append(tok)
				cur_text = cand
			else:
				var next_line: Array = []
				var is_no_start := not tok.is_empty() and CJK_NO_LINE_START.contains(tok[0])
				if is_no_start and cur_line.size() >= 2:
					var pulled: Array = []
					pulled.push_front(cur_line.pop_back())
					while cur_line.size() >= 2 and CJK_NO_LINE_START.contains(str(pulled[0])[0]):
						pulled.push_front(cur_line.pop_back())
					while cur_line.size() >= 2 and CJK_NO_LINE_END.contains(str(cur_line[cur_line.size() - 1])):
						pulled.push_front(cur_line.pop_back())
					if cur_line.size() >= 2 and str(pulled[0]) == "」":
						while cur_line.size() >= 2 and str(cur_line[cur_line.size() - 1]) != "「":
							pulled.push_front(cur_line.pop_back())
						if cur_line.size() >= 2 and str(cur_line[cur_line.size() - 1]) == "「":
							pulled.push_front(cur_line.pop_back())
					for pt in pulled:
						next_line.append(pt)
					next_line.append(tok)
				else:
					while cur_line.size() >= 2 and CJK_NO_LINE_END.contains(str(cur_line[cur_line.size() - 1])):
						next_line.push_front(cur_line.pop_back())
					next_line.append(tok)
				lines.append(next_line)
				cur_text = "".join(PackedStringArray(next_line))
		var joined_lines: Array[String] = []
		for ln in lines:
			joined_lines.append("".join(PackedStringArray(ln)))
		out_paragraphs.append("\n".join(joined_lines))
	return "\n".join(out_paragraphs)


func _apply_wrapped_texts(card_w: float, compact: bool) -> void:
	if body_label == null:
		return
	var pad_x := 32.0
	var av_w := 54.0 if compact else 64.0
	var sep_x := 10.0 if compact else 14.0
	var content_w := maxf(160.0, card_w - pad_x - av_w - sep_x)
	var body_fs := 14 if compact else 15
	var extra_fs := 12 if compact else 13
	var hint_fs := 13 if compact else 14
	var hint_w := maxf(120.0, content_w - 24.0 - 22.0)
	if finish_btn != null and finish_btn.visible:
		hint_w = maxf(120.0, hint_w - maxf(120.0, finish_btn.get_combined_minimum_size().x + 12.0))
	var font := body_label.get_theme_font("font")
	var wrap_key := "%d|%d|%d|%s|%s|%s|%s|%s" % [
		int(roundf(content_w)), int(roundf(hint_w)), body_fs,
		_raw_body_text, _raw_extra_text, _raw_hint_text, str(_last_alert_mode), str(_last_farewell_mode)
	]
	if wrap_key == _last_wrap_key:
		return
	_last_wrap_key = wrap_key
	body_label.text = wrap_cjk_kinsoku(_raw_body_text, font, body_fs, content_w)
	if extra_label != null:
		extra_label.text = wrap_cjk_kinsoku(_raw_extra_text, font, extra_fs, content_w)
	_set_hint_display(_raw_hint_text, _last_alert_mode, _last_farewell_mode, font, hint_fs, hint_w)


func _set_hint_display(hint_txt: String, alert_mode: bool, farewell_mode: bool, font: Font = null, font_size: int = 17, max_width: float = 0.0) -> void:
	if hint_panel != null:
		hint_panel.visible = not hint_txt.is_empty()
	if hint_rich == null:
		return
	var wrapped := hint_txt
	if font != null and max_width > 40.0:
		wrapped = wrap_cjk_kinsoku(hint_txt, font, font_size, max_width)
	var accent_hex := "#ffe27d"
	if alert_mode:
		accent_hex = "#ff9d8a"
	elif farewell_mode:
		accent_hex = "#8ff5a8"
	var out_lines: Array[String] = []
	for line in wrapped.split("\n"):
		var safe := line.replace("[", "[lb]")
		var bb := ""
		var i := 0
		while i < safe.length():
			var open_idx := safe.find("「", i)
			if open_idx == -1:
				bb += safe.substr(i)
				break
			var close_idx := safe.find("」", open_idx + 1)
			if close_idx == -1:
				bb += safe.substr(i)
				break
			bb += safe.substr(i, open_idx - i)
			var token := safe.substr(open_idx, close_idx - open_idx + 1)
			bb += "[b][color=%s]%s[/color][/b]" % [accent_hex, token]
			i = close_idx + 1
		out_lines.append(bb)
	hint_rich.text = "\n".join(out_lines)


func _apply_card_mood(alert_mode: bool, farewell_mode: bool) -> void:
	_last_alert_mode = alert_mode
	_last_farewell_mode = farewell_mode
	if alert_mode:
		_card_style.border_color = Color("#f06449")
		if _avatar_frame_style != null:
			_avatar_frame_style.border_color = Color("#f06449")
		title_label.add_theme_color_override("font_color", Color("#dfa397"))
		_led_style.bg_color = Color("#ff5e42")
		if _hint_panel_style != null:
			_hint_panel_style.bg_color = Color("#341c1d")
			_hint_panel_style.border_color = Color("#ff6b52")
		if hint_arrow != null:
			hint_arrow.set_style("alert", Color("#ff8b78"))
		if hint_rich != null:
			hint_rich.add_theme_color_override("default_color", Color("#ffd8d0"))
	elif farewell_mode:
		_card_style.border_color = Color("#5fd67a")
		if _avatar_frame_style != null:
			_avatar_frame_style.border_color = Color("#5fd67a")
		title_label.add_theme_color_override("font_color", Color("#98d4a6"))
		_led_style.bg_color = Color("#6be585")
		if _hint_panel_style != null:
			_hint_panel_style.bg_color = Color("#162f23")
			_hint_panel_style.border_color = Color("#6be585")
		if hint_arrow != null:
			hint_arrow.set_style("farewell", Color("#8ff5a8"))
		if hint_rich != null:
			hint_rich.add_theme_color_override("default_color", Color("#d3fbe0"))
	else:
		_card_style.border_color = Color("#d9a85b")
		if _avatar_frame_style != null:
			_avatar_frame_style.border_color = Color("#c89b54")
		title_label.add_theme_color_override("font_color", Color("#9fb6c4"))
		_led_style.bg_color = Color("#efb864")
		if _hint_panel_style != null:
			_hint_panel_style.bg_color = Color("#1c303e")
			_hint_panel_style.border_color = Color("#efb864")
		if hint_arrow != null:
			hint_arrow.set_style("normal", Color("#ffd97a"))
		if hint_rich != null:
			hint_rich.add_theme_color_override("default_color", Color("#ffefc2"))


func _hide_overlay() -> void:
	active = false
	blocking = false
	maint_active = false
	visible = false
	target_control = null
	has_hole = false


func advance_heat_timer(dt: float) -> void:
	if not active or not heat_wait_active or heat_alert_triggered:
		return
	heat_wait_elapsed += maxf(0.0, dt)
	if heat_wait_elapsed >= HEAT_DELAY_S:
		heat_wait_active = false
		heat_alert_triggered = true
		if host != null:
			sync(host, host._task_eval)
	elif hint_label != null and step_id == "ACT2_HEAT_WAIT":
		var rem: float = maxf(0.0, HEAT_DELAY_S - heat_wait_elapsed)
		var wait_hint := "监测升温中（%.1fs）……" % rem
		_raw_hint_text = wait_hint
		hint_label.text = wait_hint
		_last_wrap_key = ""
		_apply_wrapped_texts(radio_card.size.x, get_viewport_rect().size.x < 760.0)


func _ui_sig(fm) -> Array:
	if fm == null:
		return []
	return [
		fm.information.visible if fm.information != null else false,
		fm.information.page if fm.information != null else "",
		fm.information.tech_detail if fm.information != null else "",
		fm.information.confirmation.visible if (fm.information != null and fm.information.confirmation != null) else false,
		fm.build_open,
		fm.building_kind(),
		fm.tutorial_panel.visible if fm.tutorial_panel != null else false,
		fm.tutorial_panel.task_tab if fm.tutorial_panel != null else "",
		_blocking_modal_open(true),
	]


func tick(dt: float) -> void:
	if host != null and active:
		var sig := _ui_sig(host)
		if sig != _last_ui_sig:
			_last_ui_sig = sig
			sync(host, host._task_eval)
	elif host != null and not active:
		var info_open_t: bool = host.information != null and bool(host.information.visible)
		var blk_t: bool = _blocking_modal_open() or info_open_t
		if blk_t != _last_maint_blocked:
			_last_maint_blocked = blk_t
			sync(host, host._task_eval)
			return
		if maint_active:
			if blk_t:
				visible = false
				return
			_position_maint_card(get_viewport_rect())
			return
	if not visible:
		return
	_pulse_t += dt * 4.5
	if _misclick_flash > 0.0:
		_misclick_flash = maxf(0.0, _misclick_flash - dt * 3.0)
	if heat_wait_active and not heat_alert_triggered:
		advance_heat_timer(dt)
	_update_geometry()
	if _led_style != null:
		var a := 0.45 + 0.55 * (0.5 + 0.5 * sin(_pulse_t * 1.4))
		_led_style.bg_color.a = a
	queue_redraw()


func _footprint_global_rect(kind: String, origin_cell: Vector2i) -> Rect2:
	if host == null or host.view == null or not host.view.is_visible_in_tree() or host.view.basis == null:
		return Rect2()
	var vpos: Vector2 = host.view.get_global_rect().position
	var vrect: Rect2 = host.view.get_global_rect()
	var cells: Array = [origin_cell]
	if not kind.is_empty() and host.session != null and host.session.cat != null and host.session.cat.kinds.has(kind):
		cells = World.placed_cells(host.session.cat, kind, origin_cell.x, origin_cell.y, 0)
	var union_r := Rect2()
	var has_any := false
	for c in cells:
		var lr: Rect2 = host.view._rect(c)
		var gr := Rect2(vpos + lr.position, lr.size)
		if not has_any:
			union_r = gr
			has_any = true
		else:
			union_r = union_r.merge(gr)
	if has_any and union_r.intersects(vrect):
		return union_r.intersection(vrect)
	return Rect2()


func _map_visible_rect(vp: Rect2) -> Rect2:
	if host != null and is_instance_valid(host) and host.view != null and host.view.is_visible_in_tree():
		var vr: Rect2 = host.view.get_global_rect().intersection(vp)
		if vr.size.x > 60.0 and vr.size.y > 60.0:
			return vr
	return vp


func _right_panel_rect(vp: Rect2) -> Rect2:
	if host != null and is_instance_valid(host) and host.inspector != null and host.inspector.is_visible_in_tree():
		var ir: Rect2 = host.inspector.get_global_rect().intersection(vp)
		if ir.size.x > 20.0 and ir.size.y > 20.0:
			return ir
	return Rect2()


func _field_title_rect(vp: Rect2) -> Rect2:
	if host != null and is_instance_valid(host) and host.field_title != null and host.field_title.is_visible_in_tree():
		var tr: Rect2 = host.field_title.get_global_rect().intersection(vp)
		if tr.size.x > 10.0 and tr.size.y > 10.0:
			return tr
	return Rect2()


func _update_geometry() -> void:
	var vp: Rect2 = get_viewport_rect()
	has_hole = false
	hole_rect = Rect2()
	recommended_cell_rect = Rect2()
	heat_cell_rect = Rect2()
	recommended_badge_rect = Rect2()
	heat_pill_rect = Rect2()
	target_chip_rect = Rect2()

	_last_target_rect = Rect2()
	if target_control != null and is_instance_valid(target_control) and target_control.is_visible_in_tree():
		var p_ctrl := target_control.get_parent()
		if p_ctrl is Container:
			(p_ctrl as Container).notification(Container.NOTIFICATION_SORT_CHILDREN)
		var r: Rect2 = target_control.get_global_rect()
		_last_target_rect = r
		if r.size.x > 1.0 and r.size.y > 1.0:
			var pad := 0.0 if map_free_build else 4.0
			hole_rect = r.grow(pad).intersection(vp)
			has_hole = hole_rect.size.x > 1.0 and hole_rect.size.y > 1.0

	if host != null and host.view != null and host.view.is_visible_in_tree() and host.view.basis != null:
		if recommended_cell.x >= 0:
			recommended_cell_rect = _footprint_global_rect(recommended_kind, recommended_cell)
		if heat_cell.x >= 0:
			heat_cell_rect = _footprint_global_rect("G1", heat_cell)

	if blocking and step_id != "ACT4_FAREWELL" and not has_hole:
		blocking = false

	_position_radio_card(vp)
	_compute_map_badge_rects(vp)
	_compute_target_chip_rect(vp)


func _compute_map_badge_rects(vp: Rect2) -> void:
	recommended_badge_rect = Rect2()
	heat_pill_rect = Rect2()
	var font := get_theme_default_font()
	if font == null:
		return
	var map_r := _map_visible_rect(vp)
	var card_r := radio_card.get_rect() if (radio_card != null and radio_card.visible) else Rect2()
	var title_r := _field_title_rect(vp)
	var right_r := _right_panel_rect(vp)

	# 1. Recommended-tile corner badge clamped inside visible map area
	if map_free_build and recommended_cell_rect.size.x > 1.0:
		var rc := recommended_cell_rect
		var ts := font.get_string_size("推荐位", HORIZONTAL_ALIGNMENT_LEFT, -1, 12)
		var bw := ts.x + 10.0
		var bh := ts.y + 5.0
		var min_x := map_r.position.x + 4.0
		var max_x := maxf(min_x, map_r.end.x - bw - 4.0)
		var min_y := map_r.position.y + 4.0
		var max_y := maxf(min_y, map_r.end.y - bh - 4.0)
		var bx := clampf(rc.position.x, min_x, max_x)
		var by := rc.position.y - bh - 3.0
		if by < min_y:
			by = clampf(rc.end.y + 4.0, min_y, max_y)
		recommended_badge_rect = Rect2(bx, by, bw, bh)

	# 2. Heating generator reason pill: place with explicit avoidance against recommended badge/tile
	if heat_cell_rect.size.x > 1.0 and step_id in ["ACT2_HEAT_WAIT", "ACT2_OPEN_BUILD_C1", "ACT2_SELECT_C1", "ACT2_PLACE_C1"]:
		var ts_h := font.get_string_size("升温中 · 需邻格散热", HORIZONTAL_ALIGNMENT_LEFT, -1, 12)
		var pw := ts_h.x + 26.0
		var ph := ts_h.y + 8.0
		var min_x := map_r.position.x + 6.0
		var max_x := maxf(min_x, map_r.end.x - pw - 6.0)
		var min_y := map_r.position.y + 6.0
		var max_y := maxf(min_y, map_r.end.y - ph - 6.0)
		var hc_cands: Array[Vector2] = [
			Vector2(heat_cell_rect.position.x + (heat_cell_rect.size.x - pw) * 0.5, heat_cell_rect.end.y + 8.0),
			Vector2(heat_cell_rect.position.x - pw - 8.0, heat_cell_rect.position.y + (heat_cell_rect.size.y - ph) * 0.5),
			Vector2(heat_cell_rect.end.x - pw, heat_cell_rect.position.y - ph - 8.0),
			Vector2(heat_cell_rect.position.x + (heat_cell_rect.size.x - pw) * 0.5, heat_cell_rect.position.y - ph - 8.0),
		]
		var best_r := Rect2()
		var best_pen := INF
		for p in hc_cands:
			var raw_r := Rect2(p, Vector2(pw, ph))
			var cl := Vector2(clampf(p.x, min_x, max_x), clampf(p.y, min_y, max_y))
			var r := Rect2(cl, Vector2(pw, ph))
			var pen := 0.0
			# Penalize clipping/shift so naturally-fitting positions win
			pen += (absf(cl.x - p.x) + absf(cl.y - p.y)) * 12.0
			if recommended_badge_rect.size.x > 1.0:
				var ib := r.intersection(recommended_badge_rect.grow(6.0))
				pen += ib.size.x * ib.size.y * 20.0
			if recommended_cell_rect.size.x > 1.0:
				var irc := r.intersection(recommended_cell_rect.grow(4.0))
				pen += irc.size.x * irc.size.y * 10.0
			var ih := r.intersection(heat_cell_rect)
			pen += ih.size.x * ih.size.y * 6.0
			if card_r.size.x > 1.0:
				var ic := r.intersection(card_r.grow(6.0))
				pen += ic.size.x * ic.size.y * 8.0
			if title_r.size.x > 1.0:
				var it := r.intersection(title_r.grow(6.0))
				pen += it.size.x * it.size.y * 10.0
			if right_r.size.x > 1.0:
				var ir := r.intersection(right_r)
				pen += ir.size.x * ir.size.y * 20.0
			if pen < best_pen:
				best_pen = pen
				best_r = r
				if pen <= 0.1:
					break
		heat_pill_rect = best_r


func _compute_target_chip_rect(vp: Rect2) -> void:
	target_chip_rect = Rect2()
	if target_chip_text.is_empty():
		return
	var anchor := Rect2()
	if map_free_build and recommended_cell_rect.size.x > 1.0:
		anchor = recommended_cell_rect
	elif has_hole and not map_free_build:
		anchor = hole_rect
	else:
		return
	var font := get_theme_default_font()
	var fs := 13
	var ts := font.get_string_size(target_chip_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs) if font != null else Vector2(100.0, 16.0)
	var cw := ts.x + 20.0
	var ch := ts.y + 12.0
	var map_r := _map_visible_rect(vp)
	var right_r := _right_panel_rect(vp)
	var title_r := _field_title_rect(vp)
	var tut_r := _tutorial_box_rect(vp)
	var tut_open := tut_r.size.x > 20.0
	var bounds := map_r if map_free_build else vp
	var min_x := bounds.position.x + 8.0
	var max_x := maxf(min_x, bounds.end.x - cw - 8.0)
	var min_y := bounds.position.y + 8.0
	var max_y := maxf(min_y, bounds.end.y - ch - 8.0)
	var is_goal_track_btn := tut_open and target_control != null and is_instance_valid(target_control) and target_control.name.begins_with("Track_")
	var cands: Array[Vector2] = []
	if map_free_build:
		# Map-tile target: prefer right if it fits inside map_r, else left / above / below inside map_r
		cands.append(Vector2(anchor.end.x + 12.0, anchor.position.y + (anchor.size.y - ch) * 0.5))
		cands.append(Vector2(anchor.position.x - cw - 12.0, anchor.position.y + (anchor.size.y - ch) * 0.5))
		cands.append(Vector2(anchor.position.x + (anchor.size.x - cw) * 0.5, anchor.position.y - ch - 34.0))
		cands.append(Vector2(anchor.position.x + (anchor.size.x - cw) * 0.5, anchor.end.y + 10.0))
	elif is_goal_track_btn:
		# Inside tutorial_panel goal row footer: place directly to the LEFT of 「追踪此目标」 in the same row's blank gap
		cands.append(Vector2(anchor.position.x - cw - 12.0, anchor.position.y + (anchor.size.y - ch) * 0.5))
		cands.append(Vector2(anchor.end.x + 12.0, anchor.position.y + (anchor.size.y - ch) * 0.5))
		cands.append(Vector2(anchor.position.x + (anchor.size.x - cw) * 0.5, anchor.position.y - ch - 10.0))
		cands.append(Vector2(anchor.position.x + (anchor.size.x - cw) * 0.5, anchor.end.y + 10.0))
	else:
		if anchor.position.x < 180.0 and anchor.end.x + cw + 44.0 < vp.size.x:
			cands.append(Vector2(anchor.end.x + 14.0, anchor.position.y + (anchor.size.y - ch) * 0.5))
			cands.append(Vector2(anchor.end.x + 28.0, anchor.position.y + (anchor.size.y - ch) * 0.5))
			cands.append(Vector2(anchor.end.x + 14.0, anchor.position.y))
			cands.append(Vector2(anchor.end.x + 14.0, anchor.end.y - ch))
			if title_r.size.x > 1.0 and absf(anchor.position.y - title_r.position.y) < 110.0:
				cands.append(Vector2(anchor.end.x + 16.0, title_r.end.y + 10.0))
		cands.append(Vector2(anchor.end.x + 12.0, anchor.position.y + (anchor.size.y - ch) * 0.5))
		cands.append(Vector2(anchor.position.x - cw - 12.0, anchor.position.y + (anchor.size.y - ch) * 0.5))
		cands.append(Vector2(anchor.position.x + (anchor.size.x - cw) * 0.5, anchor.position.y - ch - 14.0))
		cands.append(Vector2(anchor.position.x + (anchor.size.x - cw) * 0.5, anchor.end.y + 10.0))
		cands.append(Vector2(anchor.end.x + 12.0, anchor.position.y - ch - 8.0))
		cands.append(Vector2(anchor.end.x + 12.0, anchor.end.y + 8.0))
	var card_r := radio_card.get_rect() if (radio_card != null and radio_card.visible) else Rect2()
	var anchor_in_right := right_r.size.x > 1.0 and right_r.intersects(anchor)
	var tut_avoid: Array[Rect2] = []
	if tut_open and host != null and is_instance_valid(host) and host.tutorial_panel != null:
		var tp = host.tutorial_panel
		if tp.close_btn != null and is_instance_valid(tp.close_btn) and tp.close_btn.is_visible_in_tree() and target_control != tp.close_btn:
			tut_avoid.append(tp.close_btn.get_global_rect().grow(4.0))
		if tp.skip_all_btn != null and is_instance_valid(tp.skip_all_btn) and tp.skip_all_btn.is_visible_in_tree() and target_control == tp.close_btn:
			tut_avoid.append(tp.skip_all_btn.get_global_rect().grow(4.0))
		if is_goal_track_btn:
			for gid in tp.task_rows:
				var row_d: Dictionary = tp.task_rows[gid]
				var st_lbl: Control = row_d.get("state") as Control
				if st_lbl != null and is_instance_valid(st_lbl) and st_lbl.is_visible_in_tree():
					tut_avoid.append(st_lbl.get_global_rect().grow(4.0))
				var row_p: Control = row_d.get("panel") as Control
				var row_tb: Control = row_d.get("track") as Control
				if row_p != null and is_instance_valid(row_p) and row_p.is_visible_in_tree() and row_tb != target_control:
					tut_avoid.append(row_p.get_global_rect().grow(2.0))
	var anchor_ctr := anchor.get_center()
	var best_r := Rect2()
	var best_ov := INF
	for p in cands:
		var cl := Vector2(clampf(p.x, min_x, max_x), clampf(p.y, min_y, max_y))
		var r := Rect2(cl, Vector2(cw, ch))
		var ov := (absf(cl.x - p.x) + absf(cl.y - p.y)) * 14.0
		if card_r.size.x > 1.0:
			var ic := r.intersection(card_r.grow(4.0))
			ov += ic.size.x * ic.size.y * 8.0
		var ia := r.intersection(anchor)
		ov += ia.size.x * ia.size.y * 12.0
		if heat_cell_rect.size.x > 1.0:
			var ih := r.intersection(heat_cell_rect.grow(4.0))
			ov += ih.size.x * ih.size.y * 3.0
		if heat_pill_rect.size.x > 1.0:
			var ihp := r.intersection(heat_pill_rect.grow(4.0))
			ov += ihp.size.x * ihp.size.y * 12.0
		if recommended_badge_rect.size.x > 1.0:
			var irb := r.intersection(recommended_badge_rect.grow(4.0))
			ov += irb.size.x * irb.size.y * 12.0
		if not tut_open and title_r.size.x > 1.0:
			var it := r.intersection(title_r.grow(8.0))
			ov += it.size.x * it.size.y * 16.0
		if not tut_open and right_r.size.x > 1.0 and (map_free_build or not anchor_in_right):
			var ir := r.intersection(right_r)
			ov += ir.size.x * ir.size.y * 24.0
		for ta in tut_avoid:
			var ita := r.intersection(ta)
			ov += ita.size.x * ita.size.y * 24.0
		ov += r.get_center().distance_to(anchor_ctr) * 0.25
		if ov < best_ov:
			best_ov = ov
			best_r = r
	target_chip_rect = best_r

func _bottom_bar_top_y(vp: Rect2) -> float:
	if host != null and is_instance_valid(host):
		var sb: Control = host.get_node_or_null("Root/StatusBar") as Control
		if sb != null and is_instance_valid(sb) and sb.is_visible_in_tree():
			var r: Rect2 = sb.get_global_rect()
			if r.size.y > 1.0 and r.position.y > 0.0 and r.position.y < vp.size.y:
				return r.position.y
	return vp.size.y


func _bottom_limit_y(vp: Rect2, margin: float) -> float:
	var bar_top := _bottom_bar_top_y(vp)
	if bar_top < vp.size.y:
		return minf(vp.size.y - margin, bar_top - BOTTOM_BAR_GAP)
	return vp.size.y - margin


func _top_bar_bottom_y(vp: Rect2) -> float:
	if host != null and is_instance_valid(host):
		var tb: Control = host.get_node_or_null("Root/TopBar") as Control
		if tb != null and is_instance_valid(tb) and tb.is_visible_in_tree():
			var r: Rect2 = tb.get_global_rect()
			if r.size.y > 1.0 and r.end.y > 0.0 and r.end.y < vp.size.y * 0.35:
				return r.end.y
	return 48.0


func _left_rail_rect(vp: Rect2) -> Rect2:
	if host != null and is_instance_valid(host) and host.nav_rail != null and host.nav_rail.is_visible_in_tree():
		var nr: Rect2 = host.nav_rail.get_global_rect().intersection(vp)
		if nr.size.x > 16.0 and nr.size.y > 20.0:
			return nr
	return Rect2()


func _tutorial_box_rect(vp: Rect2) -> Rect2:
	if host != null and is_instance_valid(host) and host.tutorial_panel != null and host.tutorial_panel.visible and host.tutorial_panel.box != null:
		var tr: Rect2 = host.tutorial_panel.box.get_global_rect().intersection(vp)
		if tr.size.x > 20.0 and tr.size.y > 20.0:
			return tr
	return Rect2()


func _compute_target_card_width(vp_w: float, margin: float, is_farewell: bool) -> float:
	var max_avail := maxf(320.0, vp_w - margin * 2.0)
	if is_farewell:
		return minf(clampf(roundf(vp_w * 0.44), 480.0, 620.0), max_avail)
	var target := vp_w * 0.30
	if vp_w >= 960.0:
		target = clampf(roundf(target), 360.0, 448.0)
	else:
		target = clampf(roundf(vp_w * 0.72), 320.0, 420.0)
	return minf(target, max_avail)


func _position_radio_card(vp: Rect2) -> void:
	if radio_card == null:
		return
	var margin := 14.0 if vp.size.x < 960.0 else 16.0
	var top_limit := _top_bar_bottom_y(vp) + 8.0
	var bottom_limit := _bottom_limit_y(vp, margin)
	var tut_r := _tutorial_box_rect(vp)
	var tut_open := tut_r.size.x > 20.0
	var card_w := _compute_target_card_width(vp.size.x, margin, step_id == "ACT4_FAREWELL")
	var compact := vp.size.x < 960.0
	var max_card_w := maxf(320.0, vp.size.x - margin * 2.0)

	var apply_card_metrics := func(target_w: float, is_cmp: bool, max_w: float) -> Vector2:
		if avatar_frame != null:
			var av_sz := 54.0 if is_cmp else 64.0
			if avatar_frame.custom_minimum_size.x != av_sz:
				avatar_frame.custom_minimum_size = Vector2(av_sz, av_sz)
		if _card_root_hb != null:
			_card_root_hb.add_theme_constant_override("separation", 10 if is_cmp else 14)
		if _card_style != null:
			_card_style.content_margin_left = 12 if is_cmp else 14
			_card_style.content_margin_right = 12 if is_cmp else 14
			_card_style.content_margin_top = 10 if is_cmp else 12
			_card_style.content_margin_bottom = 10 if is_cmp else 12
		if body_label != null:
			body_label.add_theme_font_size_override("font_size", 14 if is_cmp else 15)
		if extra_label != null:
			extra_label.add_theme_font_size_override("font_size", 12 if is_cmp else 13)
		if hint_rich != null:
			var h_sz := 13 if is_cmp else 14
			hint_rich.add_theme_font_size_override("normal_font_size", h_sz)
			hint_rich.add_theme_font_size_override("bold_font_size", h_sz)
		_apply_wrapped_texts(target_w, is_cmp)
		radio_card.custom_minimum_size.x = target_w
		radio_card.size = Vector2(target_w, 0.0)
		var m := radio_card.get_combined_minimum_size()
		var w := minf(maxf(target_w, m.x), max_w)
		var h := maxf(108.0, maxf(m.y, radio_card.size.y))
		radio_card.size = Vector2(w, h)
		return Vector2(w, h)

	var measured: Vector2 = apply_card_metrics.call(card_w, compact, max_card_w)
	var cw := measured.x
	var ch := measured.y

	# When modal tutorial_panel is open, ensure Old Chen's card fits in a non-overlapping band beside/above/below tutorial_panel.box
	if step_id != "ACT4_FAREWELL" and tut_open:
		var side_gap := 12.0
		var above_h := tut_r.position.y - top_limit - side_gap
		var below_h := bottom_limit - tut_r.end.y - side_gap
		var right_w := vp.size.x - tut_r.end.x - margin - side_gap
		var left_w := tut_r.position.x - margin - side_gap
		var best_side_w := maxf(right_w, left_w)
		var fits_vert := above_h >= ch or below_h >= ch
		var fits_side := best_side_w >= cw
		if not fits_vert and not fits_side and best_side_w >= 240.0:
			card_w = floorf(best_side_w)
			compact = compact or card_w < 360.0
			measured = apply_card_metrics.call(card_w, compact, card_w)
			cw = measured.x
			ch = measured.y

	if step_id == "ACT4_FAREWELL":
		radio_card.position = Vector2(
			clampf((vp.size.x - cw) * 0.5, margin, maxf(margin, vp.size.x - cw - margin)),
			clampf((vp.size.y - ch) * 0.5, margin, maxf(margin, vp.size.y - ch - margin))
		)
		return

	var map_r := _map_visible_rect(vp)
	var right_r := _right_panel_rect(vp)
	var left_r := _left_rail_rect(vp)
	var title_r := _field_title_rect(vp)
	var info_open: bool = host != null and is_instance_valid(host) and host.information != null and bool(host.information.visible)

	# Interaction Draft 02: Anchor compact Old Chen card right beside the active operation target.
	var anchor := Rect2()
	if map_free_build and recommended_cell_rect.size.x > 1.0:
		anchor = recommended_cell_rect
	elif has_hole and not map_free_build:
		anchor = hole_rect
	elif heat_cell_rect.size.x > 1.0:
		anchor = heat_cell_rect
	elif tut_open:
		anchor = tut_r
	else:
		anchor = Rect2(map_r.position + Vector2(16.0, 16.0), Vector2(40.0, 40.0))

	var avoid_items: Array = []
	if has_hole and not map_free_build:
		avoid_items.append({"r": hole_rect.grow(10.0), "w": 140.0})
	if recommended_cell_rect.size.x > 1.0:
		avoid_items.append({"r": recommended_cell_rect.grow(18.0), "w": 140.0})
	if heat_cell_rect.size.x > 1.0:
		avoid_items.append({"r": heat_cell_rect.grow(16.0), "w": 100.0})
	if not info_open and not tut_open and right_r.size.x > 20.0 and not right_r.intersects(anchor):
		avoid_items.append({"r": right_r.grow(4.0), "w": 85.0})
	if not info_open and not tut_open and left_r.size.x > 16.0:
		avoid_items.append({"r": left_r.grow(6.0), "w": 130.0})
		if has_hole and not map_free_build and not target_chip_text.is_empty() and left_r.intersects(anchor):
			var chip_lane := Rect2(anchor.end.x + 6.0, anchor.position.y - 4.0, 160.0, anchor.size.y + 8.0)
			avoid_items.append({"r": chip_lane, "w": 95.0})
	if not info_open and not tut_open and title_r.size.x > 10.0:
		avoid_items.append({"r": title_r.grow(8.0), "w": 35.0})
	if tut_open:
		avoid_items.append({"r": tut_r.grow(8.0), "w": 260.0})

	var gap := 16.0
	var anchor_ctr := anchor.get_center()
	var candidates: Array[Vector2] = []
	if tut_open:
		var tgap := 12.0
		var tctr := tut_r.get_center()
		candidates.append_array([
			Vector2(tctr.x - cw * 0.5, tut_r.position.y - ch - tgap),
			Vector2(tut_r.end.x + tgap, tut_r.position.y),
			Vector2(tut_r.end.x + tgap, tctr.y - ch * 0.5),
			Vector2(tut_r.end.x + tgap, tut_r.end.y - ch),
			Vector2(tut_r.position.x - cw - tgap, tut_r.position.y),
			Vector2(tut_r.position.x - cw - tgap, tctr.y - ch * 0.5),
			Vector2(tctr.x - cw * 0.5, tut_r.end.y + tgap),
		])
	candidates.append_array([
		Vector2(anchor.end.x + gap, anchor.position.y),
		Vector2(anchor.end.x + gap, anchor_ctr.y - ch * 0.5),
		Vector2(anchor.end.x + gap, anchor.end.y - ch),
		Vector2(anchor.end.x + gap, anchor.position.y - ch - gap),
		Vector2(anchor.end.x + gap, anchor.end.y + gap),
		Vector2(anchor.position.x - cw - gap, anchor.position.y),
		Vector2(anchor.position.x - cw - gap, anchor_ctr.y - ch * 0.5),
		Vector2(anchor.position.x - cw - gap, anchor.end.y - ch),
		Vector2(anchor.position.x, anchor.end.y + gap),
		Vector2(anchor_ctr.x - cw * 0.5, anchor.end.y + gap),
		Vector2(anchor.end.x - cw, anchor.end.y + gap),
		Vector2(anchor.position.x, anchor.position.y - ch - gap),
		Vector2(anchor_ctr.x - cw * 0.5, anchor.position.y - ch - gap),
		Vector2(anchor.end.x - cw, anchor.position.y - ch - gap),
		Vector2(map_r.position.x + 12.0, top_limit),
		Vector2(map_r.end.x - cw - 12.0, top_limit),
		Vector2(map_r.position.x + 12.0, bottom_limit - ch),
		Vector2(map_r.end.x - cw - 12.0, bottom_limit - ch),
		Vector2(vp.size.x - cw - margin, top_limit),
		Vector2(margin, bottom_limit - ch),
	])
	var best_pos := Vector2(margin, top_limit)
	var best_score := INF
	for cpos in candidates:
		var clamped := Vector2(
			clampf(cpos.x, margin, maxf(margin, vp.size.x - cw - margin)),
			clampf(cpos.y, top_limit, maxf(top_limit, bottom_limit - ch))
		)
		var crect := Rect2(clamped, Vector2(cw, ch))
		var score := (absf(clamped.x - cpos.x) + absf(clamped.y - cpos.y)) * 10.0
		for a in avoid_items:
			var inter := crect.intersection(a["r"])
			if inter.size.x > 0.0 and inter.size.y > 0.0:
				score += inter.size.x * inter.size.y * float(a["w"])
		score += crect.get_center().distance_to(anchor_ctr) * 0.06
		if score < best_score:
			best_score = score
			best_pos = clamped
	radio_card.position = best_pos

func _has_point(point: Vector2) -> bool:
	if not visible:
		return false
	if maint_active and maint_card != null and maint_card.visible:
		return maint_card.get_rect().has_point(point)
	if not active:
		return false
	if radio_card != null and radio_card.visible and radio_card.get_rect().has_point(point):
		return true
	if not blocking:
		return false
	if has_hole and hole_rect.has_point(point):
		return false
	return true


func _gui_input(ev: InputEvent) -> void:
	if not visible or not active or not blocking:
		return
	if ev is InputEventMouseButton and ev.pressed:
		var pt: Vector2 = ev.position
		if has_hole and hole_rect.has_point(pt):
			return
		if radio_card != null and radio_card.get_rect().has_point(pt):
			return
		_misclick_flash = 1.0
		accept_event()
		queue_redraw()


func _draw() -> void:
	if not visible or not active:
		return
	var vp := size
	if vp.x <= 1.0 or vp.y <= 1.0:
		return
	var dim := Color(0.03, 0.06, 0.09, 0.64 if blocking else 0.0)
	if blocking:
		if has_hole:
			var h := hole_rect
			if h.position.y > 0.0:
				draw_rect(Rect2(0.0, 0.0, vp.x, h.position.y), dim)
			if h.end.y < vp.y:
				draw_rect(Rect2(0.0, h.end.y, vp.x, vp.y - h.end.y), dim)
			if h.position.x > 0.0:
				draw_rect(Rect2(0.0, h.position.y, h.position.x, h.size.y), dim)
			if h.end.x < vp.x:
				draw_rect(Rect2(h.end.x, h.position.y, vp.x - h.end.x, h.size.y), dim)
		else:
			draw_rect(Rect2(Vector2.ZERO, vp), dim)

	var pulse := 0.65 + 0.35 * sin(_pulse_t)
	var flash_boost := _misclick_flash * 0.35
	var is_alert := step_id in ["ACT2_OPEN_BUILD_C1", "ACT2_SELECT_C1", "ACT2_PLACE_C1"]
	var border_col := Color(0.96, 0.44, 0.28, minf(1.0, pulse + flash_boost)) if is_alert \
		else Color(1.0, 0.82, 0.30, minf(1.0, pulse + flash_boost))

	if has_hole:
		draw_rect(hole_rect.grow(2.5), Color(border_col.r, border_col.g, border_col.b, border_col.a * 0.30), false, 5.0)
		draw_rect(hole_rect, border_col, false, 2.5)
		if not map_free_build:
			_draw_pointer_for(hole_rect, border_col, true)

	# Item 2: Overheated generator uses separate amber-red outline + vector triangle + reason pill
	if heat_cell_rect.size.x > 1.0 and step_id in ["ACT2_HEAT_WAIT", "ACT2_OPEN_BUILD_C1", "ACT2_SELECT_C1", "ACT2_PLACE_C1"]:
		var hc := Color(0.98, 0.42, 0.24, 0.92)
		draw_rect(heat_cell_rect.grow(2.0), Color(hc.r, hc.g, hc.b, 0.16), true)
		draw_rect(heat_cell_rect.grow(2.0), hc, false, 2.5)
		var font_h := get_theme_default_font()
		if font_h != null and heat_pill_rect.size.x > 1.0:
			var pill_r := heat_pill_rect
			var px := pill_r.position.x
			var py := pill_r.position.y
			var ph := pill_r.size.y
			draw_rect(pill_r, Color(0.18, 0.08, 0.07, 0.92), true)
			draw_rect(pill_r, hc, false, 1.5)
			# Small warning triangle icon
			var tcx := px + 10.0
			var tcy := py + ph * 0.5
			var tpts := PackedVector2Array([
				Vector2(tcx, tcy - 4.5),
				Vector2(tcx + 4.8, tcy + 4.0),
				Vector2(tcx - 4.8, tcy + 4.0),
			])
			draw_colored_polygon(tpts, Color("#ff8f6b"))
			draw_string(font_h, Vector2(px + 19.0, py + ph - 6.0), "升温中 · 需邻格散热", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#ffd8cc"))

	# Item 2: Recommended tile ALWAYS uses steady cyan-mint outline, light fill, fixed corner badge & steady short arrow
	if map_free_build and recommended_cell_rect.size.x > 1.0:
		var rc := recommended_cell_rect
		var rcol := Color(0.28, 0.92, 0.78, 0.96)
		draw_rect(rc, Color(rcol.r, rcol.g, rcol.b, 0.18), true)
		draw_rect(rc.grow(2.0), Color(rcol.r, rcol.g, rcol.b, 0.30), false, 4.0)
		draw_rect(rc, rcol, false, 2.5)
		_draw_pointer_for(rc, rcol, false)
		var font := get_theme_default_font()
		if font != null and recommended_badge_rect.size.x > 1.0:
			var br := recommended_badge_rect
			draw_rect(br, Color(0.05, 0.14, 0.18, 0.92), true)
			draw_rect(br, rcol, false, 1.2)
			draw_string(font, Vector2(br.position.x + 5.0, br.position.y + br.size.y - 4.0), "推荐位", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, rcol)

	# Item 1: Short target-side action chip near target / recommended tile
	if not target_chip_text.is_empty() and target_chip_rect.size.x > 1.0:
		var font_c := get_theme_default_font()
		if font_c != null:
			var chip_border := Color(0.28, 0.92, 0.78, 0.95) if map_free_build else Color(1.0, 0.84, 0.38, 0.95)
			var chip_txt_col := Color("#d8fff5") if map_free_build else Color("#fff4cc")
			draw_rect(target_chip_rect, Color(0.06, 0.13, 0.19, 0.94), true)
			draw_rect(target_chip_rect, chip_border, false, 1.8)
			var fs_c := 13
			var ts_c := font_c.get_string_size(target_chip_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs_c)
			var tx := target_chip_rect.position.x + (target_chip_rect.size.x - ts_c.x) * 0.5
			var ty := target_chip_rect.position.y + (target_chip_rect.size.y + ts_c.y) * 0.5 - 3.0
			draw_string(font_c, Vector2(tx, ty), target_chip_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs_c, chip_txt_col)


func _draw_pointer_for(rect: Rect2, col: Color, animated: bool) -> void:
	var bob := (4.0 * sin(_pulse_t * 1.5)) if animated else 0.0
	var vp := size
	var tip: Vector2
	var dir: Vector2
	if rect.position.x < 160.0 and rect.end.x + 48.0 < vp.x:
		tip = Vector2(rect.end.x + 8.0 + bob, rect.position.y + rect.size.y * 0.5)
		dir = Vector2.RIGHT
	elif rect.position.y > 64.0:
		tip = Vector2(rect.position.x + rect.size.x * 0.5, rect.position.y - 8.0 - bob)
		dir = Vector2.UP
	else:
		tip = Vector2(rect.position.x + rect.size.x * 0.5, rect.end.y + 8.0 + bob)
		dir = Vector2.DOWN
	var perp := Vector2(-dir.y, dir.x)
	var head_base := tip + dir * 11.0
	var tail_end := tip + dir * 21.0
	var pts := PackedVector2Array([tip, head_base + perp * 7.0, head_base - perp * 7.0])
	draw_colored_polygon(pts, col)
	draw_line(head_base, tail_end, col, 3.0)


func _ensure_build_kind(fm, kind: String) -> Control:
	if fm.menu == null:
		return null
	if fm.menu.has_method("ensure_kind_visible"):
		return fm.menu.ensure_kind_visible(kind)
	var btn: Control = fm.menu.button(kind)
	return btn


func _ensure_info_scroll(fm, ctrl: Control) -> void:
	if ctrl == null or fm.information == null or fm.information.scroll == null:
		return
	if ctrl == _last_scrolled_target:
		return
	_last_scrolled_target = ctrl
	fm.information.scroll.ensure_control_visible.call_deferred(ctrl)


func _can_afford(fm, kind: String) -> bool:
	if fm == null or fm.session == null or fm.session.cat == null or fm.session.world.is_empty():
		return false
	if not fm.session.cat.kinds.has(kind):
		return false
	var cost_c: int = int(fm.session.cat.kinds[kind]["purchase_C"])
	var coins_c: int = int(World.coins_uC(fm.session.world) / Dec.UC_PER_C)
	return coins_c >= cost_c


func _pick_research_target(fm) -> String:
	if fm == null or fm.session == null or fm.session.cat == null or fm.session.world.is_empty():
		return ""
	var cat = fm.session.cat
	var w: Dictionary = fm.session.world
	var rp: int = int(Dec.parse(w["rp_uRP"])["v"] / 1000000)
	var researched: Array = w["researched"]
	var candidates := ["T1-01"]
	for nid in cat.node_order:
		if nid not in candidates:
			candidates.append(nid)
	for nid in candidates:
		if nid in researched:
			continue
		var n: Dictionary = cat.nodes[nid]
		var ok_pre := true
		for p in n["prereqs"]:
			if p not in researched:
				ok_pre = false
				break
		if ok_pre and rp >= int(n["cost_RP"]):
			return nid
	return ""


func _pick_cooler_cell(fm, gen_cell: Vector2i) -> Vector2i:
	if fm == null or fm.session == null or fm.session.cat == null or fm.session.world.is_empty():
		return Vector2i(-1, -1)
	var cat = fm.session.cat
	var w: Dictionary = fm.session.world
	if gen_cell.x >= 0:
		for off in [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1), Vector2i(2, 0), Vector2i(0, 2), Vector2i(1, 1)]:
			var c: Vector2i = gen_cell + off
			if Commands.placement_reasons(cat, w, fm.fid, "C1", c.x, c.y, 0, 0).is_empty():
				return c
	return _pick_recommended_cell(fm, "C1", gen_cell)


func _pick_recommended_cell(fm, kind: String, _ref_cell: Vector2i) -> Vector2i:
	if fm == null or fm.session == null or fm.session.cat == null or fm.session.world.is_empty():
		return Vector2i(-1, -1)
	var cat = fm.session.cat
	var w: Dictionary = fm.session.world
	for c in PREFERRED_CELLS.get(kind, []):
		if Commands.placement_reasons(cat, w, fm.fid, kind, c.x, c.y, 0, 0).is_empty():
			return c
	var f: Dictionary = cat.fields.get(fm.fid, {})
	var fw: int = int(f.get("w", 16))
	var fh: int = int(f.get("h", 16))
	for y in range(fh):
		for x in range(fw):
			if Commands.placement_reasons(cat, w, fm.fid, kind, x, y, 0, 0).is_empty():
				return Vector2i(x, y)
	return Vector2i(-1, -1)
