extends Control
## Issue #22 Redesign: 4-Act Spotlight + Dynamic Pointer + Old Chen Radio Onboarding Overlay.
##
## Features:
## - Full-screen dim mask with exact hole cutout around the active target control or buildable map area.
## - High-contrast pulsing border + animated directional arrow pointing to the target (or recommended tile).
## - Strong focus click interception: blocks misclicks outside the spotlight hole while allowing clicks
##   inside the hole, on the Old Chen radio card, or on the always-visible "跳过引导" button.
## - Act 2 2.0-second post-G1 heat rise & warning trigger (cleanly cancelled on skip/reset/reload/leave).
## - Act 3 N1->U1 5-piece chain with pulsing recommended cell on the map while accepting ANY legal tile.
## - Zero-deadlock fallbacks: auto-expands filters/scrolls target into view, skips pre-completed steps,
##   and releases blocking mask if funds/targets are unavailable.

const World = preload("res://src/formal/model/world.gd")
const Commands = preload("res://src/formal/model/commands.gd")
const Dec = preload("res://src/formal/model/dec.gd")
const NavigationProgress = preload("res://src/formal/ui/navigation_progress.gd")

signal skip_requested
signal finish_requested

const HEAT_DELAY_S := 2.0

const CHAIN_META := {
	"N1": {"name": "升压站（N1）", "line": "温度稳住了！现在把电送出去卖钱——先点「升压站（N1）」。", "place": "把升压站放到推荐亮格，或者地图上任意绿标合法格都行。"},
	"N2": {"name": "输电塔（N2）", "line": "漂亮！接着选「输电塔（N2）」，把高压电架出去。", "place": "放好输电塔，推荐格已标亮，任意合法格位都算通过。"},
	"N3": {"name": "降压变电站（N3）", "line": "再选「降压变电站（N3）」，进居民区前得把电压降下来。", "place": "把降压变电站放到推荐格或任意合法空位。"},
	"N4": {"name": "配电站（N4）", "line": "快通了！选「配电站（N4）」把电分配到户。", "place": "放好配电站，还差最后一环就进账了！"},
	"U1": {"name": "居民供电接入站（U1）", "line": "最后一环——选「居民供电接入站（U1）」，接上就能收电费！", "place": "放下居民供电接入站（推荐格或任意合法格），首条供电链立马贯通！"},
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
var recommended_cell_rect := Rect2()
var heat_cell := Vector2i(-1, -1)
var heat_cell_rect := Rect2()

var _pulse_t := 0.0
var _misclick_flash := 0.0
var _last_scrolled_target: Control = null
var _last_ui_sig: Array = []

## Old Chen Radio UI nodes
var radio_card: PanelContainer
var led_dot: Panel
var title_label: Label
var skip_btn: Button
var body_label: Label
var hint_label: Label
var finish_btn: Button
var _card_style: StyleBoxFlat
var _led_style: StyleBoxFlat


func _ready() -> void:
	name = "OnboardingGuide"
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false
	_build_radio_card()


func _exit_tree() -> void:
	reset_state()


func _build_radio_card() -> void:
	radio_card = PanelContainer.new()
	radio_card.name = "OldChenRadioCard"
	radio_card.mouse_filter = Control.MOUSE_FILTER_STOP
	radio_card.custom_minimum_size = Vector2(360, 0)
	_card_style = StyleBoxFlat.new()
	_card_style.bg_color = Color("#13222dF2")
	_card_style.border_color = Color("#efb864")
	_card_style.set_border_width_all(2)
	_card_style.border_width_left = 5
	_card_style.set_corner_radius_all(8)
	_card_style.content_margin_left = 14
	_card_style.content_margin_right = 14
	_card_style.content_margin_top = 10
	_card_style.content_margin_bottom = 10
	_card_style.shadow_color = Color(0, 0, 0, 0.45)
	_card_style.shadow_size = 8
	radio_card.add_theme_stylebox_override("panel", _card_style)
	add_child(radio_card)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	radio_card.add_child(vb)

	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 8)
	vb.add_child(hdr)

	led_dot = Panel.new()
	led_dot.name = "RadioLed"
	led_dot.custom_minimum_size = Vector2(10, 10)
	led_dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_led_style = StyleBoxFlat.new()
	_led_style.bg_color = Color("#6be585")
	_led_style.set_corner_radius_all(5)
	led_dot.add_theme_stylebox_override("panel", _led_style)
	hdr.add_child(led_dot)

	title_label = Label.new()
	title_label.name = "RadioTitle"
	title_label.text = "CH-01 老陈 · 第 1/4 幕"
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_label.add_theme_font_size_override("font_size", 14)
	title_label.add_theme_color_override("font_color", Color("#f6d38b"))
	hdr.add_child(title_label)

	skip_btn = Button.new()
	skip_btn.name = "SkipGuideBtn"
	skip_btn.text = "跳过引导"
	skip_btn.focus_mode = Control.FOCUS_NONE
	skip_btn.add_theme_font_size_override("font_size", 12)
	var sb_skip := StyleBoxFlat.new()
	sb_skip.bg_color = Color("#243947")
	sb_skip.border_color = Color("#6e8796")
	sb_skip.set_border_width_all(1)
	sb_skip.set_corner_radius_all(4)
	sb_skip.content_margin_left = 10
	sb_skip.content_margin_right = 10
	sb_skip.content_margin_top = 3
	sb_skip.content_margin_bottom = 3
	skip_btn.add_theme_stylebox_override("normal", sb_skip)
	var sb_skip_h: StyleBoxFlat = sb_skip.duplicate()
	sb_skip_h.bg_color = Color("#345063")
	sb_skip_h.border_color = Color("#efb864")
	skip_btn.add_theme_stylebox_override("hover", sb_skip_h)
	skip_btn.add_theme_stylebox_override("pressed", sb_skip_h)
	skip_btn.add_theme_color_override("font_color", Color("#eaf2f6"))
	skip_btn.pressed.connect(func(): skip_requested.emit())
	hdr.add_child(skip_btn)

	body_label = Label.new()
	body_label.name = "RadioLine"
	body_label.text = ""
	body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body_label.custom_minimum_size = Vector2(332, 0)
	body_label.add_theme_font_size_override("font_size", 14)
	body_label.add_theme_color_override("font_color", Color("#f2f7fa"))
	vb.add_child(body_label)

	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 8)
	vb.add_child(foot)

	hint_label = Label.new()
	hint_label.name = "RadioHint"
	hint_label.text = ""
	hint_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint_label.add_theme_font_size_override("font_size", 12)
	hint_label.add_theme_color_override("font_color", Color("#9fc2d4"))
	foot.add_child(hint_label)

	finish_btn = Button.new()
	finish_btn.name = "FinishGuideBtn"
	finish_btn.text = "正式接管电厂"
	finish_btn.focus_mode = Control.FOCUS_NONE
	finish_btn.visible = false
	finish_btn.add_theme_font_size_override("font_size", 13)
	var sb_fin := StyleBoxFlat.new()
	sb_fin.bg_color = Color("#d99a36")
	sb_fin.border_color = Color("#ffe09e")
	sb_fin.set_border_width_all(1)
	sb_fin.set_corner_radius_all(4)
	sb_fin.content_margin_left = 12
	sb_fin.content_margin_right = 12
	sb_fin.content_margin_top = 5
	sb_fin.content_margin_bottom = 5
	finish_btn.add_theme_stylebox_override("normal", sb_fin)
	var sb_fin_h: StyleBoxFlat = sb_fin.duplicate()
	sb_fin_h.bg_color = Color("#ebb04b")
	finish_btn.add_theme_stylebox_override("hover", sb_fin_h)
	finish_btn.add_theme_stylebox_override("pressed", sb_fin_h)
	finish_btn.add_theme_color_override("font_color", Color("#101a21"))
	finish_btn.pressed.connect(func(): finish_requested.emit())
	foot.add_child(finish_btn)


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
	recommended_cell_rect = Rect2()
	heat_cell = Vector2i(-1, -1)
	heat_cell_rect = Rect2()
	_misclick_flash = 0.0
	_last_scrolled_target = null
	visible = false


func force_resume() -> void:
	_started_on_session = true
	_awaiting_farewell = false
	heat_wait_active = false
	heat_wait_elapsed = 0.0
	heat_alert_triggered = false
	_last_ui_sig = []


## Check if this save qualifies for the 4-act onboarding (world.onboarding is the single source of truth;
## baseline saves without world.onboarding that have any progress are classified legacy and never pulled back).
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
	# Baseline save without world.onboarding: any player progress marks it legacy.
	if World.is_legacy_world(world):
		return false
	if nav_state.get("guide_skipped", false) or nav_state.get("onboarding_done", false):
		return false
	return true


func _blocking_modal_open() -> bool:
	if host == null:
		return true
	for layer in [host.settings_panel, host.confirm, host.dialog, host.layout_dlg, host.recovery_results, host.tutorial_panel, host.help_panel, host.history]:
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
		reset_state()
		return

	# Check eligibility only when onboarding hasn't started yet in this session (so mid-onboarding
	# building 3+ devices or completing first research smoothly continues into Act 3 & Act 4 farewell).
	if not _started_on_session:
		if not is_eligible(w, nav_st, fm._tut_legacy):
			reset_state()
			return
		_started_on_session = true

	var f01_on: bool = task_eval.get("f01_on", false)
	if f01_on and not bool(ob_world.get("started", false)):
		var ob_res: Dictionary = fm.session.submit("onboarding", [{"started": true}])
		if ob_res.get("ok", false):
			nav_st["onboarding_started"] = true
			NavigationProgress.remember(fm.session.store, nav_st)
	var has_gen: bool = task_eval.get("has_gen", false)
	var has_cooler: bool = task_eval.get("has_cooler", false)
	var has_sold: bool = task_eval.get("has_sold", false)
	var has_researched: bool = task_eval.get("has_researched", false)
	var missing_chain: Array = task_eval.get("missing_chain", [])

	# Manage Act 2 2-second heat timer lifecycle cleanly.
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
			# Reloaded mid-Act 2 with G1 built and no C1: start clean 2s wait.
			heat_wait_active = true
			heat_wait_elapsed = 0.0
	_prev_has_gen = has_gen

	if has_researched:
		_awaiting_farewell = true

	# Pause spotlight overlay while system modals (settings / reset confirm / task panel / etc.) are open.
	if _blocking_modal_open():
		active = true
		blocking = false
		visible = false
		return

	# Determine current act, sub-step, copy, spotlight target & recommended map cell.
	active = true
	visible = true
	target_control = null
	has_hole = false
	map_free_build = false
	recommended_cell = Vector2i(-1, -1)
	recommended_cell_rect = Rect2()
	heat_cell = Vector2i(-1, -1)
	heat_cell_rect = Rect2()
	finish_btn.visible = false
	blocking = true

	var title_txt := ""
	var line_txt := ""
	var hint_txt := ""
	var alert_mode := false
	var farewell_mode := false

	if _awaiting_farewell or has_researched:
		act = 4
		step_id = "ACT4_FAREWELL"
		farewell_mode = true
		title_txt = "CH-01 老陈 · 第 4/4 幕 · 交接完成"
		line_txt = "漂亮！发、散、送、研全跑顺了，这厂子交给你我彻底放心。后续目标都在左边「任务」里，老陈先撤频啦——祝大卖！"
		hint_txt = "点击右侧按钮正式接管电厂"
		finish_btn.visible = true
		blocking = true
	elif not f01_on:
		act = 1
		if fm.information.visible and fm.information.page == "region":
			if fm.information.confirmation.visible:
				step_id = "ACT1_CONFIRM_F01"
				target_control = fm.information.confirmation.ok_btn
				title_txt = "CH-01 老陈 · 第 1/4 幕 · 接班复电"
				line_txt = "点「确认」，1 号厂区就正式归你管了！"
				hint_txt = "点击高亮的「确认」按钮"
			else:
				step_id = "ACT1_UNLOCK_F01"
				target_control = fm.information.region_cards["F01"]["button"]
				_ensure_info_scroll(fm, target_control)
				title_txt = "CH-01 老陈 · 第 1/4 幕 · 接班复电"
				line_txt = "就是这块 F01，老底子还在，免费就能启封。点「免费解锁」。"
				hint_txt = "点击 F01 的「免费解锁」按钮"
		else:
			step_id = "ACT1_OPEN_REGION"
			target_control = fm.information_buttons.get("region")
			title_txt = "CH-01 老陈 · 第 1/4 幕 · 接班复电"
			line_txt = "喂，听得见吗？我是退休老总工老陈。先点左边「区域」，把 1 号厂区开起来。"
			hint_txt = "点击左侧高亮的「区域」入口"
	elif not has_gen:
		act = 2
		if fm.information.visible:
			step_id = "ACT1_BACK_TO_MAP"
			target_control = fm.information.back
			title_txt = "CH-01 老陈 · 第 1/4 幕 · 接班复电"
			line_txt = "好，厂区通了！点「返回地图」，咱们去现场点火开工。"
			hint_txt = "点击左上角「返回地图」"
		elif not _can_afford(fm, "G1"):
			step_id = "ACT2_FALLBACK_FUNDS"
			blocking = false
			title_txt = "CH-01 老陈 · 第 2/4 幕 · 点火与降温"
			line_txt = "资金有点紧张，先自由调整一下布局，攒够钱再建风力发电机（G1）。"
			hint_txt = "已放行自由操作，随时可跳过引导"
		elif fm.building_kind() == "G1":
			step_id = "ACT2_PLACE_G1"
			target_control = fm.view
			map_free_build = true
			recommended_cell = _pick_recommended_cell(fm, "G1", Vector2i(-1, -1))
			title_txt = "CH-01 老陈 · 第 2/4 幕 · 点火与降温"
			line_txt = "地图上闪亮的格子我帮你挑好了，放那儿或者任意绿标合法格都行！"
			hint_txt = "在地图任意合法格左键放置风力发电机（G1）"
		elif not fm.build_open:
			step_id = "ACT2_OPEN_BUILD_G1"
			target_control = fm.nav_build_btn
			title_txt = "CH-01 老陈 · 第 2/4 幕 · 点火与降温"
			line_txt = "先点左边「建造」，挑一台风力发电机把电厂的火点起来。"
			hint_txt = "点击左侧高亮的「建造」按钮"
		else:
			step_id = "ACT2_SELECT_G1"
			target_control = _ensure_build_kind(fm, "G1")
			title_txt = "CH-01 老陈 · 第 2/4 幕 · 点火与降温"
			line_txt = "选「风力发电机（G1）」，便宜皮实，最适合起手。"
			hint_txt = "点击建造栏中的「G1 风力发电机」"
	elif not has_cooler:
		act = 2
		heat_cell = task_eval.get("first_gen_cell", Vector2i(-1, -1))
		if fm.information.visible:
			step_id = "ACT2_BACK_TO_MAP"
			target_control = fm.information.back
			title_txt = "CH-01 老陈 · 第 2/4 幕 · 点火与降温"
			line_txt = "先点「返回地图」，盯紧刚刚转起来的发电机！"
			hint_txt = "点击「返回地图」"
		elif not heat_alert_triggered:
			step_id = "ACT2_HEAT_WAIT"
			target_control = fm.view
			map_free_build = true
			var rem: float = maxf(0.0, HEAT_DELAY_S - heat_wait_elapsed)
			title_txt = "CH-01 老陈 · 第 2/4 幕 · 监测温度"
			line_txt = "发电机转起来了！先别急，盯紧它的温度表，马上就有动静……"
			hint_txt = "监测升温中（%.1fs）……" % rem
		elif not _can_afford(fm, "C1"):
			step_id = "ACT2_FALLBACK_FUNDS_C1"
			blocking = false
			title_txt = "CH-01 老陈 · 第 2/4 幕 · 过热警报"
			line_txt = "温度上来了但资金不足，已解除操作限制，调整后再补散热风扇（C1）。"
			hint_txt = "已放行自由操作"
		elif fm.building_kind() == "C1":
			step_id = "ACT2_PLACE_C1"
			alert_mode = true
			target_control = fm.view
			map_free_build = true
			recommended_cell = _pick_cooler_cell(fm, heat_cell)
			title_txt = "CH-01 老陈 · ⚠ 升温警报！"
			line_txt = "把散热风扇紧挨着发电机放下去（任意合法格也能通过），先把温度压住！"
			hint_txt = "在推荐格或任意合法格放置散热风扇（C1）"
		elif not fm.build_open:
			step_id = "ACT2_OPEN_BUILD_C1"
			alert_mode = true
			target_control = fm.nav_build_btn
			title_txt = "CH-01 老陈 · ⚠ 升温警报！"
			line_txt = "坏了，温度蹿上来了！不降温马上过热停机，快点「建造」装台散热风扇！"
			hint_txt = "点击左侧高亮的「建造」按钮"
		else:
			step_id = "ACT2_SELECT_C1"
			alert_mode = true
			target_control = _ensure_build_kind(fm, "C1")
			title_txt = "CH-01 老陈 · ⚠ 升温警报！"
			line_txt = "快选「散热风扇（C1）」，紧挨发电机放最管用！"
			hint_txt = "点击建造栏中的「C1 散热风扇」"
	elif not has_sold:
		act = 3
		if fm.information.visible:
			step_id = "ACT3_BACK_TO_MAP"
			target_control = fm.information.back
			title_txt = "CH-01 老陈 · 第 3/4 幕 · 接通供电链"
			line_txt = "回地图继续把供电链补齐，咱们马上就能收第一笔电费。"
			hint_txt = "点击「返回地图」"
		elif not missing_chain.is_empty():
			var next_k: String = String(missing_chain[0])
			var meta: Dictionary = CHAIN_META.get(next_k, {"name": next_k, "line": "建造 " + next_k, "place": "放置 " + next_k})
			var built_cnt: int = 5 - missing_chain.size()
			if not _can_afford(fm, next_k):
				step_id = "ACT3_FALLBACK_FUNDS_" + next_k
				blocking = false
				title_txt = "CH-01 老陈 · 第 3/4 幕（%d/5）" % built_cnt
				line_txt = "资金不够建 %s 了，我先把限制放开，你自由调整一下。" % meta["name"]
				hint_txt = "已放行自由操作"
			elif fm.building_kind() == next_k:
				step_id = "ACT3_PLACE_" + next_k
				target_control = fm.view
				map_free_build = true
				recommended_cell = _pick_recommended_cell(fm, next_k, heat_cell)
				title_txt = "CH-01 老陈 · 第 3/4 幕（%d/5）· 放置 %s" % [built_cnt + 1, next_k]
				line_txt = meta["place"]
				hint_txt = "点击推荐亮格或地图任意合法格放置 %s" % next_k
			elif not fm.build_open:
				step_id = "ACT3_OPEN_BUILD_" + next_k
				target_control = fm.nav_build_btn
				title_txt = "CH-01 老陈 · 第 3/4 幕（%d/5）· 接通供电链" % [built_cnt + 1]
				line_txt = meta["line"]
				hint_txt = "点击左侧高亮的「建造」按钮"
			else:
				step_id = "ACT3_SELECT_" + next_k
				target_control = _ensure_build_kind(fm, next_k)
				title_txt = "CH-01 老陈 · 第 3/4 幕（%d/5）· 选择 %s" % [built_cnt + 1, next_k]
				line_txt = meta["line"]
				hint_txt = "点击建造栏中的「%s」" % meta["name"]
		else:
			step_id = "ACT3_WAIT_INCOME"
			target_control = fm.view
			map_free_build = true
			title_txt = "CH-01 老陈 · 第 3/4 幕 · 并网通电"
			line_txt = "五件套全通了！稍等一秒，第一笔电费马上进账，右侧还能看供电路径。"
			hint_txt = "等待首次售电结算……"
	else:
		act = 4
		var tech_id := _pick_research_target(fm)
		if tech_id == "":
			# Fallback: no immediately researchable tech -> release lock so player never deadlocks.
			step_id = "ACT4_FALLBACK_NO_TECH"
			blocking = false
			title_txt = "CH-01 老陈 · 第 4/4 幕 · 首次研究"
			line_txt = "研究点还差一点，先自由经营攒够研究点再点「研究」完成首项科技。"
			hint_txt = "已放行自由操作"
		elif fm.information.visible and fm.information.page == "research":
			if fm.information.confirmation.visible:
				step_id = "ACT4_CONFIRM_TECH"
				target_control = fm.information.confirmation.ok_btn
				title_txt = "CH-01 老陈 · 第 4/4 幕 · 首次研究"
				line_txt = "点「确认」，拿下咱们电厂的第一项技改！"
				hint_txt = "点击高亮的「确认」按钮"
			elif fm.information.tech_detail == tech_id and fm.information.research_go != null and fm.information.research_go.is_visible_in_tree():
				step_id = "ACT4_START_TECH"
				target_control = fm.information.research_go
				_ensure_info_scroll(fm, target_control)
				title_txt = "CH-01 老陈 · 第 4/4 幕 · 首次研究"
				line_txt = "经费够了！点「研究」，把「%s」立项拿下！" % tech_id
				hint_txt = "点击高亮的「研究」按钮"
			else:
				step_id = "ACT4_SELECT_TECH"
				target_control = fm.information.research_cards[tech_id]["button"] if fm.information.research_cards.has(tech_id) else null
				_ensure_info_scroll(fm, target_control)
				title_txt = "CH-01 老陈 · 第 4/4 幕 · 首次研究"
				line_txt = "点「%s」，给老设备提提效，后面就能解锁更多新玩意儿！" % tech_id
				hint_txt = "点击高亮的「%s」科技卡片" % tech_id
		else:
			step_id = "ACT4_OPEN_RESEARCH"
			target_control = fm.information_buttons.get("research")
			title_txt = "CH-01 老陈 · 第 4/4 幕 · 首次研究"
			line_txt = "电费进账了，左边「研究」也解锁了！我刚拨了 120 研究点，点「研究」升级首个科技。"
			hint_txt = "点击左侧高亮的「研究」入口"

	title_label.text = title_txt
	body_label.text = line_txt
	hint_label.text = hint_txt
	_apply_card_mood(alert_mode, farewell_mode)
	_update_geometry()
	queue_redraw()


func _apply_card_mood(alert_mode: bool, farewell_mode: bool) -> void:
	if alert_mode:
		_card_style.border_color = Color("#f06449")
		title_label.add_theme_color_override("font_color", Color("#ff9c8a"))
		_led_style.bg_color = Color("#ff5e42")
	elif farewell_mode:
		_card_style.border_color = Color("#6be585")
		title_label.add_theme_color_override("font_color", Color("#9cf2ad"))
		_led_style.bg_color = Color("#6be585")
	else:
		_card_style.border_color = Color("#efb864")
		title_label.add_theme_color_override("font_color", Color("#f6d38b"))
		_led_style.bg_color = Color("#efb864")


func _hide_overlay() -> void:
	active = false
	blocking = false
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
		hint_label.text = "监测升温中（%.1fs）……" % rem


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
		_blocking_modal_open(),
	]


func tick(dt: float) -> void:
	if host != null and active:
		var sig := _ui_sig(host)
		if sig != _last_ui_sig:
			_last_ui_sig = sig
			sync(host, host._task_eval)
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


func _update_geometry() -> void:
	var vp: Rect2 = get_viewport_rect()
	has_hole = false
	hole_rect = Rect2()
	recommended_cell_rect = Rect2()
	heat_cell_rect = Rect2()

	if target_control != null and is_instance_valid(target_control) and target_control.is_visible_in_tree():
		var r: Rect2 = target_control.get_global_rect()
		if r.size.x > 1.0 and r.size.y > 1.0:
			var pad := 0.0 if map_free_build else 4.0
			hole_rect = r.grow(pad).intersection(vp)
			has_hole = hole_rect.size.x > 1.0 and hole_rect.size.y > 1.0

	if host != null and host.view != null and host.view.is_visible_in_tree() and host.view.basis != null:
		var vpos: Vector2 = host.view.get_global_rect().position
		var vrect: Rect2 = host.view.get_global_rect()
		if recommended_cell.x >= 0:
			var lr: Rect2 = host.view._rect(recommended_cell)
			var gr := Rect2(vpos + lr.position, lr.size)
			if gr.intersects(vrect):
				recommended_cell_rect = gr.intersection(vrect)
		if heat_cell.x >= 0:
			var hlr: Rect2 = host.view._rect(heat_cell)
			var hgr := Rect2(vpos + hlr.position, hlr.size)
			if hgr.intersects(vrect):
				heat_cell_rect = hgr.intersection(vrect)

	# Safety: if blocking is enabled on a non-farewell step but target control disappeared, don't deadlock.
	if blocking and step_id != "ACT4_FAREWELL" and not has_hole:
		blocking = false

	_position_radio_card(vp)


func _position_radio_card(vp: Rect2) -> void:
	if radio_card == null:
		return
	var margin := 16.0
	var card_w := clampf(390.0, 320.0, maxf(320.0, vp.size.x - margin * 2.0))
	radio_card.custom_minimum_size.x = card_w
	radio_card.size.x = card_w
	var ms := radio_card.get_combined_minimum_size()
	var cw := maxf(card_w, ms.x)
	var ch := maxf(104.0, ms.y)
	radio_card.size = Vector2(cw, ch)

	if step_id == "ACT4_FAREWELL":
		radio_card.position = Vector2(
			clampf((vp.size.x - cw) * 0.5, margin, maxf(margin, vp.size.x - cw - margin)),
			clampf((vp.size.y - ch) * 0.5, margin, maxf(margin, vp.size.y - ch - margin))
		)
		return

	var avoid: Array[Rect2] = []
	if has_hole and not map_free_build:
		avoid.append(hole_rect.grow(12.0))
	if recommended_cell_rect.size.x > 1.0:
		avoid.append(recommended_cell_rect.grow(20.0))
	if heat_cell_rect.size.x > 1.0:
		avoid.append(heat_cell_rect.grow(16.0))

	# Candidate anchors: bottom-center, bottom-right, top-center, top-right, bottom-left.
	var candidates: Array[Vector2] = [
		Vector2((vp.size.x - cw) * 0.5, vp.size.y - ch - margin),
		Vector2(vp.size.x - cw - margin, vp.size.y - ch - margin),
		Vector2((vp.size.x - cw) * 0.5, 56.0),
		Vector2(vp.size.x - cw - margin, 56.0),
		Vector2(margin, vp.size.y - ch - margin),
	]
	var best_pos := candidates[0]
	var best_overlap := INF
	for cpos in candidates:
		var clamped := Vector2(
			clampf(cpos.x, margin, maxf(margin, vp.size.x - cw - margin)),
			clampf(cpos.y, margin, maxf(margin, vp.size.y - ch - margin))
		)
		var crect := Rect2(clamped, Vector2(cw, ch))
		var ov := 0.0
		for a in avoid:
			var inter := crect.intersection(a)
			ov += inter.size.x * inter.size.y
		if ov < best_overlap:
			best_overlap = ov
			best_pos = clamped
			if ov <= 0.1:
				break
	radio_card.position = best_pos


## Native Godot hit-test hook:
## - Returns false inside the spotlight hole so clicks/hovers/drags pass directly through to real UI/map.
## - Returns true outside the hole (and over the radio card) to intercept misclicks during strong focus.
func _has_point(point: Vector2) -> bool:
	if not visible or not active:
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
	var dim := Color(0.03, 0.06, 0.09, 0.66 if blocking else 0.0)
	if blocking:
		if has_hole:
			var h := hole_rect
			# 4-rect cutout around hole_rect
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

	var pulse := 0.55 + 0.45 * sin(_pulse_t)
	var flash_boost := _misclick_flash * 0.35
	var is_alert := step_id in ["ACT2_OPEN_BUILD_C1", "ACT2_SELECT_C1", "ACT2_PLACE_C1"]
	var border_col := Color(0.96, 0.38, 0.28, minf(1.0, pulse + flash_boost)) if is_alert \
		else Color(1.0, 0.82, 0.30, minf(1.0, pulse + flash_boost))

	if has_hole:
		draw_rect(hole_rect.grow(2.5), Color(border_col.r, border_col.g, border_col.b, border_col.a * 0.32), false, 5.0)
		draw_rect(hole_rect, border_col, false, 2.5)
		if not map_free_build:
			_draw_pointer_for(hole_rect, border_col)

	# Draw Act 2 heat warning glow on G1 cell during wait & alert steps
	if heat_cell_rect.size.x > 1.0 and step_id in ["ACT2_HEAT_WAIT", "ACT2_OPEN_BUILD_C1", "ACT2_SELECT_C1", "ACT2_PLACE_C1"]:
		var hc := Color(1.0, 0.32, 0.22, 0.55 + 0.45 * absf(sin(_pulse_t * 1.8)))
		draw_rect(heat_cell_rect.grow(2.0), Color(hc.r, hc.g, hc.b, 0.22), true)
		draw_rect(heat_cell_rect.grow(2.0), hc, false, 3.0)

	# Draw recommended build cell pulse + arrow inside map_free_build steps
	if map_free_build and recommended_cell_rect.size.x > 1.0:
		var rc := recommended_cell_rect
		var rcol := Color(0.42, 0.96, 0.62, minf(1.0, pulse + flash_boost)) if not is_alert else border_col
		draw_rect(rc, Color(rcol.r, rcol.g, rcol.b, 0.22), true)
		draw_rect(rc.grow(2.0), Color(rcol.r, rcol.g, rcol.b, 0.35), false, 4.0)
		draw_rect(rc, rcol, false, 2.5)
		_draw_pointer_for(rc, rcol)
		var font := get_theme_default_font()
		if font != null:
			var tag := "推荐位"
			var fs := 12
			var ts := font.get_string_size(tag, HORIZONTAL_ALIGNMENT_LEFT, -1, fs)
			var tp := Vector2(rc.position.x + (rc.size.x - ts.x) * 0.5, maxf(18.0, rc.position.y - 6.0))
			draw_rect(Rect2(tp.x - 4.0, tp.y - ts.y + 1.0, ts.x + 8.0, ts.y + 4.0), Color(0.06, 0.12, 0.17, 0.88), true)
			draw_string(font, tp, tag, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, rcol)


func _draw_pointer_for(rect: Rect2, col: Color) -> void:
	var bob := 5.0 * sin(_pulse_t * 1.5)
	var vp := size
	var tip: Vector2
	var dir: Vector2
	# Prefer pointing from right if near left edge (left rail), else from top/bottom.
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
	var head_base := tip + dir * 13.0
	var tail_end := tip + dir * 26.0
	var pts := PackedVector2Array([tip, head_base + perp * 8.0, head_base - perp * 8.0])
	draw_colored_polygon(pts, col)
	draw_line(head_base, tail_end, col, 3.5)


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
