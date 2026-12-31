extends Control
## Formal main (FT-03 shell + M1): session + field view + build menu + selection panel + expansion
## dialog + save-fault bar, and for M1 the generator repair / cancel / 暂停发电 controls, heat-risk
## hints and the manual end of round. Implements the MapInput host callbacks (h_*).
## Optional ++ --ui-scale=100|125|150 scales the HUD and the header strips only; map cells follow
## the map zoom only (Q-09 proposal, PM to confirm). FT-10 S adds a session-only settings panel
## (ui scale / theme; no settings file and no persistence — U2=A).

const NavigationProgress = preload("res://src/formal/ui/navigation_progress.gd")
const TaskSystem = preload("res://src/formal/ui/task_system.gd")
const OnboardingGuide = preload("res://src/formal/ui/onboarding_guide.gd")
const Session = preload("res://src/formal/session/session.gd")
const SaveRoot = preload("res://src/formal/save/save_root.gd")
const World = preload("res://src/formal/model/world.gd")
const Commands = preload("res://src/formal/model/commands.gd")
const Tech = preload("res://src/formal/model/tech.gd")
const Dec = preload("res://src/formal/model/dec.gd")
const Thermal = preload("res://src/formal/model/thermal.gd")
const ConfirmDialog = preload("res://src/formal/ui/confirm_dialog.gd")
const GridBasis = preload("res://src/formal/ui/grid_basis.gd")
const MapInput = preload("res://src/formal/ui/map_input.gd")
const FieldView = preload("res://src/formal/ui/field_view.gd")
const BuildMenu = preload("res://src/formal/ui/build_menu.gd")
const SelectionPanel = preload("res://src/formal/ui/selection_panel.gd")
const DevicePopup = preload("res://src/formal/ui/device_popup.gd")
const ExpansionDialog = preload("res://src/formal/ui/expansion_dialog.gd")
const Reasons = preload("res://src/formal/ui/reasons.gd")
const Feedback = preload("res://src/formal/ui/operating_feedback.gd")
const RecoveryResults = preload("res://src/formal/ui/recovery_results.gd")
const LayoutDialog = preload("res://src/formal/ui/layout_dialog.gd")
const ArtB04 = preload("res://src/formal/ui/art_b04.gd")
const InformationShell = preload("res://src/formal/ui/information_shell.gd")
const Progress = preload("res://src/formal/model/progress.gd")
const TutorialPanel = preload("res://src/formal/ui/tutorial_panel.gd")
const HelpPanel = preload("res://src/formal/ui/help_panel.gd")
const SettingsPanel = preload("res://src/formal/ui/settings_panel.gd")
const LayoutSpec = preload("res://src/formal/ui/layout_spec.gd")
const MapOverlay = preload("res://src/formal/ui/map_overlay.gd")
const OverviewPanel = preload("res://src/formal/ui/overview_panel.gd")
const UIArt = preload("res://src/formal/ui/ui_art.gd")
const MenuArt = preload("res://src/formal/ui/menu_art.gd")
const IncomeSummary = preload("res://src/formal/ui/income_summary.gd")
const SupplyPath = preload("res://src/formal/ui/supply_path.gd")
const R3 = preload("res://src/formal/ui/r3_style.gd")

const UI_SCALES := [100, 125, 150]
const REPAIR_HINT := "散热连接会变化；维修时间不缩短"
const STATUS_TEXT := {"ok": "正常", "normal_expired": "寿命耗尽", "heat_broken": "热损坏"}
const REPAIR_TEXT := {"normal": "普通维修", "thermal": "热修"}
## FT-07 S8 (§6.2 成功新轮): what a committed new round kept, and that a blueprint is not applied by it.
const NEW_ROUND_KEPT := "；已保留科技、科研点、成就和图纸（图纸可在布局视图载入，应用时按本轮报价）"
## R9c (R9d3 §4.2): the exact Chinese wording (阈值 100 / 每秒 10 秒 unchanged; H shown as 热量).
const OVERHEAT_WARN := "超温（高于 100 热量）：继续发电，每秒额外损失 10 秒寿命；暂停后若仍超温，仍会扣除寿命。只有相邻散热设施能降温。"
## FT-06 K4f: presentation names only (ID -> short name), never a content, economy or contract value.
## A01..A06 from FT-01 contract v1.0.0 §7; TUT-01..08 from the FT06/FT10 contract v0.2.1 §5.2 table.
## An id not listed is shown as the id alone.
const COMPLETION_NAMES := {"A01": "接通第一条供电链", "A02": "双场经营", "A03": "新布局已投产",
	"A04": "少浪费", "A05": "兼顾科技与收入", "A06": "完成首次维护",
	"TUT-01": "首次供电", "TUT-02": "热与维护", "TUT-03": "科研／逐座升级", "TUT-04": "扩建与落位",
	"TUT-05": "自动维护／储能", "TUT-06": "经营时段／储能", "TUT-07": "双场／布局", "TUT-08": "后期导览"}
## R9g14b8 (W2, g01 / g04 / g10): "热量超过 100 后" (was "超过 100 热量后"): the "100 热量" unit left a 3 em line end at
## 1920@125 / 150 after the b8 number + unit join; measured clean at the six window / scale widths.
const NO_COOLER_WARN := "没有相邻散热设施：运行时热量只升不降。热量超过 100 后，每秒额外损失 10 秒寿命；寿命耗尽会发生热损坏，热修更贵，修后暂停。"

## Tests set this to false before adding the node, then call boot() themselves.
var autostart := true
## Tests may set this to configure the new Session (e.g. fake clocks) before its start().
var session_hook: Callable
## Test-only construction seam; ordinary boot still constructs the real Session.
var session_factory: Callable
var _information_source_key := ""
var args := PackedStringArray()
var ui_scale := 1.0
## R9g-2: the UI percent the player chose (100 / 125 / 150); ui_scale is its type scale.
var ui_pct := 100
var tool_info: VBoxContainer
var tool_info_row: HBoxContainer
var land_line: Label
var _hz_applied := -1
var tutorial_btns: HBoxContainer
var session = null
var cat = null
var fid := "F01"
var input = null
var _build_recovery_context: Array = []
var selected := 0
var preview: Dictionary = {}
var preview_reasons: Array = []
var notice := ""
## P-2 (b): commands held for the running tick job, id -> Callable(result) that writes their notice.
var _held := {}
## A tick job or held commands were shown in the top bar last frame (P-3).
var _busy := false
var _status_kbd := false  # the status line describes the keyboard cursor (last moved by keys)
var _view_ready := false
## B04 state rows of the selected device, collected by _fill_panel (SelectionPanel.show_states).
var _panel_rows: Array = []
## "" = follow the operating clock (UI-IMPL-R3 S1); "day" / "night" from ++ --theme=.
var theme_fixed := ""
var _theme_acc := 0.0

var top_title: Label
var top_coins: Label
var top_land: Label
var top_tech: Label
var top_rp: Label
var operating_time: Label
var operating_feedback: Label
var recovery_btn: Button
var recovery_results
var recovery_records: Array = []
var prio_btn: Button
var research_btn: MenuButton
## Node ids of the research popup items, by item id.
var research_ids: Array = []
var top_save: Label
var save_detail_tip: PanelContainer = null
var save_detail_label: Label = null
var _save_detail_text := ""
var _save_hover_acc := 0.0
var _save_hover_pos_override = null
var _save_sync_override: Dictionary = {}
const SAVE_DETAIL_HOVER_DELAY := 0.5
var exp_box: Container
var halt_bar: PanelContainer
var halt_label: Label
var retry_btn: Button
var ro_bar: PanelContainer
var ro_label: Label
var ro_title: Label
var halt_title: Label
## R3 S2: the readonly explanation when another window (or a lock left by a crash) holds the save.
const RO_LOCK_TITLE := "另一窗口可能正在使用这份存档"
const RO_LOCK_TEXT := "当前仅可查看地图和帮助，不能建造或保存。若是上次异常退出留下的锁，确认其他窗口已关闭后可接管。"
var takeover_btn: Button
var body: HBoxContainer
var view
var menu
var panel
var dialog
## Heat repair / cancel repair / end of round confirmation, and what it was opened for:
## {id, status} captured at open time (the repair CAS uses the status the player confirmed).
var confirm
var confirm_args: Dictionary = {}
var round_btn: Button
var auto_btn: Button
var field_gen_btn: Button
## FT-07 layout modal (S5: draft, initial layout, status strip, blueprints; nothing applied yet).
var layout_btn: Button
var layout_dlg
var last_recovery_notice_t := -1
## Issue #27: tracks last alerted abnormal/low-life state per device id.
var _alerted_devices: Dictionary = {}
var hover_label: Label
var notice_label: Label
## FT-06 K4f: completions shown in the closable toast row, {achievements, tutorials} (ids, stable
## order, bounded 6 / 8); appended to, never written over the notice line; emptied by its close button.
var completion_shown := {"achievements": [], "tutorials": []}
var completion_bar: PanelContainer
var completion_label: Label
var completion_achievement: TextureRect
var completion_tutorial: TextureRect
var completion_close: Button
var history_btn: Button
var history
var blocked_box: CenterContainer
var blocked_label: Label
var blocked_retry: Button
## FIRST-RUN-HOTFIX: blocked-screen entry to archive the incompatible save dir and start a new run.
var blocked_new_run: Button
## R3 blocked card parts.
var blocked_card: PanelContainer
var blocked_icon: TextureRect
var blocked_title: Label
var blocked_kicker: Label
var blocked_body: Label
const BLOCKED_MISMATCH := "存档的规则或内容版本不符，原文件已保留"
const BLOCKED_MISMATCH_TEXT := "当前存档的内容或规则版本与本版本不一致。旧档仍完整保留，尚未进行迁移。\n\n你可以备份旧档并创建一份当前版本的新档，从初始 8×8 空场开始。"
var blocked_help: Button
var blocked_note: Label
var information
var information_buttons := {}
var _information_recovery_pending := false
## FT-10 T1b: per modal layer, the control that had the focus when it opened (Esc returns below it).
var _cover_focus := {}
## FT-10 T1b: the tutorial entry card, the panel and its status-bar button. The card follows the tutorial
## and Session state only (an open modal covers it and takes its input; toggling it would move the map);
## _tut_card_dismissed after the player's skip this session; _tut_pending while a tutorial action waits in
## the queue (no resubmit). T1b-fix: _tut_legacy once this session's world was read as a legacy save (it
## turns v1 in memory on its first tick; the card stays off: an old save is not a new player).
var tutorial_card: PanelContainer
var tutorial_card_title: Label
var tutorial_card_label: Label
var tutorial_card_note: Label
const TUT_NOTE := "打开入门教程，了解建造与供电步骤。"
## R9c (R9d3 §2): A-05 new-save tutorial strip copy.
const TUT_TITLE := "新手教程"
const TUT_BODY := "先建造风力发电机，再补齐供电路径。"
var tutorial_btn: Button
var tutorial_panel
var _tut_card_dismissed := false
var _tut_pending := false
var _tut_legacy := false
## FT-10 H: the help panel and its status-bar button; the control that had the focus when help opened
## (return_to_source), the context given to it, at most one 定位 request held until the modal below help
## closes (re-checked then, never applying anything), and a located control to scroll into view next frame.
var help_btn: Button
var help_panel
var _help_source = null
## Help was opened and its close returns the focus (false when a 定位 closed it and moved the focus).
var _help_restore := false
var _help_context: Dictionary = {}
var _help_deferred: Dictionary = {}
var _help_scroll: Array = []
## FT-10 S: the session-only settings panel, its entry and values. settings_theme "" = the startup CLI
## (or auto) still decides; "auto" / "day" / "night" = an explicit choice for this session only.
## Nothing here is saved: no SettingsStore, no settings file and no default-root fallback (U2=A, FT-11).
var settings_btn: Button
var settings_panel
var settings_scale_pct := 100
var settings_theme := ""
var settings_scale_source := "默认"
var settings_theme_source := "自动（经营时间）"
var _settings_source = null
var _settings_restore := false
## UI-LAYOUT-A workbench parts (LayoutSpec columns; see _build_ui / _relayout).
var nav_rail: PanelContainer
var navigation_state: Dictionary = NavigationProgress.default_state()
var navigation_pages: Dictionary = navigation_state["pages"]
var navigation_root := ""
var navigation_notices: PackedStringArray = []
var _newly_unlocked_pages := {}
var _task_eval: Dictionary = {}
var _reward_pending := false
var _legacy_migration_pending := false
var _nav_persist_dirty := false
var _nav_retry_acc := 0.0
var _pending_save_saved := ""
var _pending_save_syncing := ""
var _pending_save_failed := ""
var _pending_save_shown := ""
var _pending_save_seq := -1
var _last_sync_sig := ""
var _offline_result_seq := -1
var _offline_result_summary := ""
var _guide_highlight: Control
var onboarding_guide: Control
var _guide_pulse_t := 0.0
var nav_build_btn: Button
## The build column is open (collapsed by default); also open while a kind is being built.
var build_open := false
var map_stack: VBoxContainer
var map_tools: HBoxContainer
var field_tabs: HBoxContainer
var field_tabs_box: ScrollContainer
## R9b (A2-P1-01): label level of the field tabs (0 full, 1 current full / others code, 2 all code).
var field_tab_level := 0
var zoom_out_btn: Button
var zoom_in_btn: Button
var zoom_label: Label
var fit_btn: Button
var map_area: Control
var map_hud: MarginContainer
var overlay
var goal_card: PanelContainer
var goal_label: Label
var toast_stack: VBoxContainer
var offline_toast: PanelContainer
var offline_toast_label: Label
var offline_toast_title: Label
var offline_toast_note: Label
var _offline_toast_text := ""
var inspector: VBoxContainer
var overview
var device_popup
## The tutorial entry card is offered (tutorial / Session state); shown only outside build / selection.
var _tut_offered := false
var _tabs_key := ""
var _stats_key := ""
## UI-IMPL-R3 S1 shell parts: brand subtitle, top-bar 通知 / 帮助 icons, rail 教程 / 设置, the inspector
## footer (查看运营 / 扩建土地, or 查看帮助 / 开始新一轮… when the round is over), the bankrupt bar, and
## the status-bar chain / theme labels. All call the existing handlers; nothing new is written.
var top_sub: Label
var brand_box: HBoxContainer
var brand_icon: TextureRect
## R3 S1d: single-field title (plain text) and the inspector footer separator.
var field_title: Label
var footer_sep: HSeparator
var tool_pad: Control
var land_chip: Label
## R3 S3 (BUILD-LOCKED): the locked kind whose conditions the right column shows ("" none).
var locked_kind := ""
var remote_chip: Label
var top_notify_btn: Button
## R9g-2: the waiting notice text behind the 通知 entry's unread dot ("" = nothing unread).
var unread_notice := ""
var top_help_btn: Button
var rail_tutorial_btn: Button
var rail_settings_btn: Button
var inspector_footer: HBoxContainer
## R9c: the right column's fixed footer panel (flat background, 1 px left divider; separator + actions).
var inspector_foot: PanelContainer
var footer_left_btn: Button
var footer_right_btn: Button
var bankrupt_bar: PanelContainer
var bankrupt_label: Label
var bankrupt_title: Label
var bankrupt_text_col: VBoxContainer
var bankrupt_round_btn: Button
var chain_status: Label
## R3 S1b: shown in the status bar while there is no notice.
var key_hint: Label
const KEY_HINT := "鼠标悬停查看 · M 移动 · R 旋转 · Esc 返回"
var theme_status: Label
## Session.observation_view(fid, 0) cache: [publication_id, world_t, fid, state] -> view.
var _income_key := []
var _income_view := {}


func _init() -> void:
	R3.install_fonts()  # R9g14b6: bundled Source Han Sans CN before any part of the UI exists


func _ready() -> void:
	_build_ui()
	if autostart:
		boot(OS.get_cmdline_user_args())


func _exit_tree() -> void:
	if session != null:
		session.shutdown()


## The session clock: catch-up slices while RECOVERING, online ticks while ONLINE (FT-02 §10.3).
func _process(dt: float) -> void:
	if session == null:
		return
	_theme_acc += dt
	if _theme_acc >= 1.0:
		_theme_acc = 0.0
		_apply_theme()
	session.frame()
	# Catch-up, a tick job running across frames or held commands (P-3): their progress every frame,
	# and once more on the frame they end.
	if _nav_persist_dirty:
		_nav_retry_acc += dt
		if _nav_retry_acc >= 0.5:
			_nav_retry_acc = 0.0
			persist_navigation_state()
	var ws := _web_sync_state()
	var sync_sig := "%d|%d|%d|%s|%d" % [int(ws["syncing"]), int(ws["failed"]), int(ws["vseq"]), str(ws["err"]), session.last_saved_seq]
	var sync_changed := sync_sig != _last_sync_sig
	_last_sync_sig = sync_sig
	var busy: bool = session.state == "recovering" or not session.tick_job().is_empty() or session.queued() > 0 or ws["syncing"] or ws["failed"] or _nav_persist_dirty
	var notice_swapped := _sync_pending_save_notice()
	if busy or _busy or notice_swapped or sync_changed:
		_refresh_save()
		_refresh_halt_bar()
		_sync_recovery_results_state()
		layout_dlg.refresh_status()
		if notice_swapped or sync_changed:
			_refresh_status()
	_busy = busy
	_update_save_detail_tip(dt)
	_guide_pulse_t += dt * 4.5
	if onboarding_guide != null:
		onboarding_guide.tick(dt)
	_command_results()
	if _information_recovery_pending and not information.visible and not confirm.visible and not layout_dlg.visible and not dialog.visible:
		_information_recovery_pending=false
		_open_recovery_results()
	# Consume complete recovery episodes, not only world.last_report (the final short tail job).
	session.report_new = false
	var recovered := false
	for records in session.take_recoveries():
		recovered = true
		navigation_state["offline_settled"] = true
		if recovery_results.visible:
			recovery_records.append_array(records)
		else:
			recovery_records = records.duplicate(true)
		var total := Feedback.totals(recovery_records)
		var _off_seq: int = session.last_saved_seq
		_offline_result_seq = _off_seq
		_offline_result_summary = "有效 %d 秒，维修完成 %d 次，热坏 %d 台" % [total["ticks"],total["repairs"],total["heat_broken"]]
		set_save_notice(
			"离线经营结果已保存：%s（第 %d 代）；可查看“离线结果”" % [_offline_result_summary, _off_seq],
			"离线经营结果已记录（第 %d 代正在同步至持久库，请稍候…）：%s" % [_off_seq, _offline_result_summary],
			"离线经营结果同步失败（第 %d 代，请点重试）" % _off_seq)
		_offline_toast_text = "离线经营 %d 秒：维修完成 %d 次，热坏 %d 台" % [total["ticks"],total["repairs"],total["heat_broken"]]
		if total["ticks"] >= 60 or recovery_results.visible:
			_open_recovery_results()
		_refresh()
	_completion_notice()
	_help_frame()


## FT-06 K4d/K4f: achievements and tutorials newly persisted by a successful save (the Session's one
## completion queue), shown once in the closable toast row; the notice line (command, recovery, layout
## results) is left as it is. Taken only once ONLINE (or bankrupt / read-only) with no confirmation,
## layout, result or other dialog open (T1b-fix: nor the tutorial panel or the history, so it is not
## raised behind them), so a recovery waits for ready and the toast comes last after a
## transaction, fault or result card. Presentation only: nothing is written back or saved.
func _completion_notice() -> void:
	if not session.state in ["ready", "bankrupt", "readonly"] or confirm.visible or layout_dlg.visible \
			or dialog.visible or recovery_results.visible or tutorial_panel.visible or history.visible or help_panel.visible:
		return
	var got: Dictionary = session.take_completions()
	if got["achievements"].is_empty() and got["tutorials"].is_empty():
		return
	completion_shown["achievements"] = _merge_ids(completion_shown["achievements"], got["achievements"], Progress.ACH_IDS)
	completion_shown["tutorials"] = _merge_ids(completion_shown["tutorials"], got["tutorials"], Progress.TUT_IDS)
	_refresh_completions()


## a ∪ b, unique, in the order of ids (unknown ids last, as given).
static func _merge_ids(a: Array, b: Array, ids: Array) -> Array:
	var out: Array = []
	for id in ids:
		if id in a or id in b:
			out.append(id)
	for id in a + b:
		if not id in out:
			out.append(id)
	return out


## "A01 接通第一条供电链"; an id without a presentation name is shown alone.
static func completion_name(id: String) -> String:
	return id + " " + COMPLETION_NAMES[id] if COMPLETION_NAMES.has(id) else id


static func _names(ids: Array) -> String:
	return "、".join(PackedStringArray(ids.map(func(id): return completion_name(id))))


## The toast text: achievements first, the tutorial line last.
static func completion_text(shown: Dictionary) -> String:
	var lines: PackedStringArray = []
	if not shown["achievements"].is_empty():
		lines.append("成就已达成并保存：" + _names(shown["achievements"]))
	if not shown["tutorials"].is_empty():
		lines.append("教程完成并保存：" + _names(shown["tutorials"]))
	return "\n".join(lines)


func _refresh_completions() -> void:
	completion_label.text = completion_text(completion_shown)
	_refresh_hud_cards()
	_refresh_completion_symbols()


func _refresh_completion_symbols() -> void:
	var art = preload("res://src/formal/ui/ui_art.gd")
	for pair in [[completion_achievement, "achievement", "achievements"], [completion_tutorial, "tutorial", "tutorials"]]:
		var icon: TextureRect = pair[0]
		icon.texture = art.texture("icon-" + pair[1], ui_scale)
		icon.custom_minimum_size = Vector2.ONE * 32 * ui_scale
		icon.visible = not completion_shown[pair[2]].is_empty()


func _close_completions() -> void:
	completion_shown = {"achievements": [], "tutorials": []}
	_refresh_completions()


## The history of saved completions (Session.saved_history: the last trusted saved world, not memory);
## opening it replays no toast. Read-only.
static func history_lines(h: Dictionary) -> PackedStringArray:
	var lines: PackedStringArray = ["只列出已保存的完成记录；查看历史不会重新弹出提示，也不改变游戏。", ""]
	lines.append("成就（已保存 %d／%d）：" % [h["achievements"].size(), Progress.ACH_IDS.size()])
	for id in h["achievements"]:
		lines.append("· " + completion_name(id))
	if h["achievements"].is_empty():
		lines.append("· 暂无")
	lines.append("")
	lines.append("教程（已保存完成 %d／%d）：" % [h["tutorials"].size(), Progress.TUT_IDS.size()])
	for id in h["tutorials"]:
		lines.append("· " + completion_name(id))
	if h["tutorials"].is_empty():
		lines.append("· 暂无")
	return lines


## R9g-2: the 通知 entry's unread state — a gold dot and the waiting text in its tooltip (completions saved since the
## last look, or an offline result not opened yet). Opening 通知历史 acknowledges the completions (as 知道了 did).
func _refresh_unread() -> void:
	if top_notify_btn == null:
		return
	var waiting: PackedStringArray = []
	if completion_label != null and completion_label.text != "":
		waiting.append(completion_label.text)
	if _offline_toast_text != "":
		waiting.append("离线报告可查看：" + _offline_toast_text)
	waiting.append_array(navigation_notices)
	unread_notice = "\n".join(waiting)
	var dot: Control = top_notify_btn.get_node_or_null("UnreadDot")
	if dot == null:
		dot = Panel.new()
		dot.name = "UnreadDot"
		dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var db := StyleBoxFlat.new()
		db.bg_color = R3.C_GOLD
		db.set_corner_radius_all(4)
		dot.add_theme_stylebox_override("panel", db)
		dot.size = Vector2(8, 8)
		dot.position = Vector2(top_notify_btn.size.x - 9, 1)
		top_notify_btn.add_child(dot)
	dot.position = Vector2(maxf(top_notify_btn.size.x - 9, 0), 1)
	dot.visible = unread_notice != ""
	top_notify_btn.tooltip_text = ("通知历史 · 有新通知：\n" + unread_notice) if unread_notice != "" else "通知历史"
	_refresh_device_alert_dot()


func _open_history() -> void:
	if session == null or session.world.is_empty():
		return
	if completion_label != null and completion_label.text != "":
		_close_completions()
	if information != null and information.visible:
		information.close_all()
	var saved: Dictionary = session.saved_history()
	var lines := history_lines(saved)
	if not navigation_notices.is_empty():
		lines = navigation_notices + PackedStringArray([""]) + lines
		navigation_notices.clear()
		_refresh_unread()
	history.open("history", "通知历史 · 成就与教程进度", lines, "关闭")
	# R3 S4 (SYS-PROGRESS): saved counts as two stat cards; one close action (the back button is the same).
	history.set_stats([["本地成就（已保存）", "%d / %d" % [saved["achievements"].size(), Progress.ACH_IDS.size()]],
		["经营教程（已保存完成）", "%d / %d" % [saved["tutorials"].size(), Progress.TUT_IDS.size()]]])
	history.cancel_btn.visible = false
	history.icon.visible = false  # the title carries the notifications icon
	var art = preload("res://src/formal/ui/ui_art.gd")
	art.label_icon(history.title, "notifications", ui_scale)
	# The body is a MoneyLabel: its rich text fills the label and does not use Label's icon margin.
	# Keep the notification symbol in the title, not over a line in the multiline history body.
	art.label_icon(history.info, "", ui_scale)


## P-2 (b): held commands that have now run, or were refused when ONLINE ended, oldest first. Each one's
## notice is what its handler shows for that result, marked with its queue number.
func _command_results() -> void:
	var texts: PackedStringArray = []
	for e in session.take_command_results():
		var r: Dictionary = e["result"]
		if _held.has(e["id"]):
			_held[e["id"]].call(r)
		elif e["kind"] == "tutorial":
			if r["ok"]:
				set_save_notice("教程进度已保存", "教程进度正在同步至持久库（第 %d 代，请稍候…）" % session.last_saved_seq, "教程进度同步失败（第 %d 代，请点重试）" % session.last_saved_seq)
			else:
				_clear_pending_save_notice()
				notice = "教程进度未保存：" + Reasons.join(cat, r["reasons"])
		elif e["kind"] == "layout_apply":
			notice = layout_dlg.queued_result(e["id"], r)
			if notice == "":
				notice = "布局已应用到游戏并保存" if r["ok"] else "布局未应用：" + Reasons.join(cat, r["reasons"])
		else:
			notice = "已执行" if r["ok"] else "未执行：" + Reasons.join(cat, r["reasons"])
		_held.erase(e["id"])
		texts.append("（排队第 %d 号）%s" % [e["id"], notice])
	if not texts.is_empty():
		notice = "；".join(texts)
		_refresh()


## P-2 (b): a command held for the running tick job (QUEUED) is announced now and finished by done with
## its result once it has run (_command_results); any other result, QUEUE_FULL included, at once.
func _after(r: Dictionary, what: String, done: Callable) -> void:
	if r.has("queued"):
		_held[r["queued"]] = done
		notice = "已排队（第 %d 号）：%s。正在评估恢复，结束后按顺序重新检查并执行，结果会显示在这里" % [r["queued"], what]
	else:
		done.call(r)
	_refresh()


## Platform resume / focus-in is recovery trigger 1 (FT-02 §10.3); credit then comes from the anchor.
func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and body != null:
		_relayout()
	if session != null and (what == NOTIFICATION_APPLICATION_RESUMED or what == NOTIFICATION_APPLICATION_FOCUS_IN):
		session.resume_hint = true
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT or what == NOTIFICATION_WM_MOUSE_EXIT:
		_hide_save_detail_tip()


func _report_text(lr: Dictionary) -> String:
	return "\n".join(Feedback.report_lines([lr]))


func _recovery_live_context() -> Dictionary:
	return {
		"world": session.world if session != null else {},
		"cat": cat,
		"editable": editable(),
		"session_state": session.state if session != null else "idle",
	}


func _on_recovery_repair(id: int, expect_status: String) -> void:
	if session == null or session.world.is_empty():
		return
	var r: Dictionary = session.submit("repair", [id, expect_status])
	_after(r, "维修 #%d" % id, func(x: Dictionary) -> void:
		var msg := ""
		if x["ok"]:
			var d := World.device(session.world, id)
			var rep = d.get("repair") if not d.is_empty() else null
			if rep != null:
				var is_th := str(rep.get("kind", "")) == "thermal"
				msg = "已开始%s（#%d %s）：花费 %s 金币，预计 %d 秒完成" % [REPAIR_TEXT[rep["kind"]], id, cat.kinds[d["kind"]]["name"], IncomeSummary.coins_int(rep["paid_C"]), maxi(0, int(rep["end_t"]) - int(session.world["t"]))]
				if is_th:
					msg += "；维修不降温，完工后需手动免费复机"
			else:
				msg = "#%d 已提交维修" % id
			notice = msg
		else:
			msg = "未维修 #%d：%s" % [id, Reasons.join(cat, x["reasons"])]
			notice = msg
		if recovery_results != null:
			recovery_results.finish_device_action(id, bool(x["ok"]), msg, _recovery_live_context()))


func _on_recovery_restart(id: int) -> void:
	if session == null or session.world.is_empty():
		return
	var r: Dictionary = session.submit("gen_on", [id, true])
	_after(r, "#%d 免费复机" % id, func(x: Dictionary) -> void:
		var msg := ("#%d 已免费复机并恢复发电" % id) if x["ok"] else ("#%d 未能复机：%s" % [id, Reasons.join(cat, x["reasons"])])
		notice = msg
		if recovery_results != null:
			recovery_results.finish_device_action(id, bool(x["ok"]), msg, _recovery_live_context()))


func _on_recovery_locate(id: int) -> void:
	if recovery_results != null and recovery_results.visible:
		recovery_results.close()
	_locate_and_select_device(id)


func _open_recovery_results() -> void:
	if information!=null and information.visible:
		_information_recovery_pending=true
		return
	if not recovery_records.is_empty():
		var _rs := _current_save_state()
		var _rseq: int = session.last_saved_seq if session != null else -1
		var _rerr := str(_web_sync_state()["err"])
		var _rprev := _offline_prev_saved_seq(_rseq)
		recovery_results.show_structured_report(recovery_records, Feedback.report_lines(recovery_records, _rs, _rseq, _rerr, _rprev), _recovery_live_context(), _rs, _rseq, _rerr, _rprev)
		if _offline_toast_text != "":  # R9g-2: opening the report reads the unread offline notice
			_offline_toast_text = ""
			_refresh_hud_cards()
		# FT-10 H: a result card is above an open help panel (it has priority; Esc closes it first).
		if help_panel.visible and recovery_results.get_index() < help_panel.get_index():
			move_child(recovery_results, help_panel.get_index())


# ------------------------------------------------------------------ boot


func boot(a: PackedStringArray) -> void:
	if input != null and building_kind() != "":
		input.end_build()
	args = a
	navigation_state = NavigationProgress.default_state()
	navigation_pages = navigation_state["pages"]
	navigation_root = ""
	_offline_result_seq = -1
	_offline_result_summary = ""
	navigation_notices.clear()
	_newly_unlocked_pages.clear()
	_task_eval = {}
	if onboarding_guide != null:
		onboarding_guide.reset_state()
	_reward_pending = false
	var pct := 100
	var scale_src := "默认"
	var theme_src := "自动（经营时间）"
	var bad_scale := ""
	var bad_theme := ""
	theme_fixed = ""
	for s in a:
		if s.begins_with("--ui-scale="):
			var v := s.substr(11)
			if v.is_valid_int() and int(v) in UI_SCALES:
				pct = int(v)
				scale_src = "启动参数"
			else:
				bad_scale = v
		elif s.begins_with("--theme="):
			var v := s.substr(8)
			if v in ["day", "night"]:
				theme_fixed = v
				theme_src = "启动参数"
			else:
				bad_theme = v
	settings_scale_pct = pct
	settings_scale_source = scale_src
	settings_theme = ""
	settings_theme_source = theme_src
	set_ui_scale(pct / 100.0)
	_apply_theme()
	if bad_scale != "":
		notice = "忽略无效的 --ui-scale=%s（可用 100/125/150）" % bad_scale
	if bad_theme != "":
		notice += ("；" if notice != "" else "") + "忽略无效的 --theme=%s（可用 day/night）" % bad_theme
	session = session_factory.call() if session_factory.is_valid() else Session.new()
	if session_hook.is_valid():
		session_hook.call(session)
	session.changed.connect(_on_session)
	session.start(a)
	# A loaded, stopped bankrupt round has no new recovery episode. Keep its committed receipt
	# manually accessible without auto-opening an old report or re-crediting anything.
	if session.state == "bankrupt" and session.world["last_report"] != null:
		recovery_records = [session.world["last_report"].duplicate(true)]
	_on_session()
	if not session.notes.is_empty():
		notice = "；".join(PackedStringArray(session.notes)) + ("；" + notice if notice != "" else "")
		_refresh()
	view.grab_focus()


## Map art theme: a this-session day/night choice wins, else ++ --theme=day|night, else auto = the
## OPERATING clock (06:00–18:00 day; unreadable -> day; never the computer's clock; UI-IMPL-R3 S1),
## re-checked once a second. Visual only: no model, save or market input reads it.
func _apply_theme() -> void:
	var t := _theme_mode_now()
	if t == "auto":
		t = auto_theme()
	var changed: bool = t != view.art_theme
	view.set_art_theme(t)
	layout_dlg.set_art_theme(t)
	menu.set_art_theme(t)
	if information != null:
		information.set_art_theme(t)
	# The B04 panel state rows carry themed icons.
	if changed and session != null:
		_refresh_panel()
	_refresh_theme_status()
	_refresh_settings_panel()
	if recovery_results != null and recovery_results.visible:
		recovery_results.refresh_live_state(_recovery_live_context())


## Status-bar theme line: the effective theme and why ("主题：白天 · 自动跟经营时间").
func _refresh_theme_status() -> void:
	if theme_status == null:
		return
	var mode := _theme_mode_now()
	var why := "自动跟经营时间" if mode == "auto" else ("启动参数" if settings_theme == "" else "手动")
	theme_status.text = "主题：%s · %s" % ["白天" if view.art_theme == "day" else "夜晚", why]


## Auto theme from the operating clock of the current world ("day" when it cannot be read).
func auto_theme() -> String:
	if session == null or session.world.is_empty() or session.eco == null:
		return "day"
	return R3.theme_for_operating(session.eco, session.world.get("t"))


## The theme the session currently asks for: an explicit panel choice, else the startup CLI, else auto.
func _theme_mode_now() -> String:
	if settings_theme in ["auto", "day", "night"]:
		return settings_theme
	if theme_fixed in ["day", "night"]:
		return theme_fixed
	return "auto"


func set_ui_scale(raw: float) -> void:
	# R9g-2 (R9d4 §4): the main window uses the type scale (100 / 125 / 150 % -> 1, 8/7, 9/7), not raw x 1.25 /
	# x 1.5; the layout draft keeps its own per-percent table (R9d §1) and gets the raw scale.
	ui_pct = LayoutSpec.pct_of(raw)
	var s: float = LayoutSpec.type_scale(ui_pct)
	ui_scale = s
	var t := Theme.new()
	t.default_font_size = roundi(16 * s)
	preload("res://src/formal/ui/ui_art.gd").apply_theme(t, s)
	theme = t
	_apply_ui_skin(s)
	view.set_ui_scale(s)
	menu.set_ui_scale(s)
	panel.set_ui_scale(s)
	overlay.ui_scale = s
	_relayout()
	dialog.ui_scale = s
	layout_dlg.set_ui_scale(ui_pct / 100.0)
	if settings_panel != null:
		settings_panel.refresh(settings_scale_pct, _theme_mode_now(), view.art_theme,
			settings_scale_source, settings_theme_source)


func _apply_ui_skin(s: float) -> void:
	var art = preload("res://src/formal/ui/ui_art.gd")
	# R9g-2: the high-zoom layout (1280 x 125 / 150) is decided before the parts skin themselves.
	_hz_applied = _hz_now()
	overview.hz = _hz_applied
	panel.hz = _hz_applied
	menu.hz = _hz_applied
	# R3 S1d: flat dark bars (top: bottom edge line; status: top edge line), thin-bordered chips with an
	# 18*s icon, vertically centred; the save state is plain text with a small state icon.
	# R9g (R9d4 §4 shell.top): vertical #182730 -> #101B23, bottom line 1 #344A53, r0.
	var bar_top = R3.grad(Color("#182730"), Color("#101B23"), Color(0, 0, 0, 0), s, 0, Vector4(16, 0, 12, 0), 0)
	bar_top.content_margin_left = 16
	bar_top.content_margin_right = 12
	bar_top.border = 0
	bar_top.side_widths = Vector4(0, 0, 0, 1)
	bar_top.side_colors = [Color.TRANSPARENT, Color.TRANSPARENT, Color.TRANSPARENT, Color("#344A53")]
	get_node("Root/TopBar").add_theme_stylebox_override("panel", bar_top)
	var bar_bottom := R3.flat(R3.C_BAR, R3.C_CARD_EDGE, s, 0, Vector4(8 / s, 0, 8 / s, 0))
	bar_bottom.border_width_left = 0; bar_bottom.border_width_right = 0; bar_bottom.border_width_bottom = 0
	get_node("Root/StatusBar").add_theme_stylebox_override("panel", bar_bottom)
	for pair in [[top_coins,"coins"],[top_rp,"rp"],[operating_time,"clock"]]:
		art.label_icon(pair[0], pair[1], s, "resource-chip")
		R3.chip(pair[0], s)
	top_coins.add_theme_font_override("font", R3.bold(get_theme_default_font()))
	art.label_icon(top_tech, "tech", s)
	var rail := R3.flat(R3.C_BAR, R3.C_CARD_EDGE, s, 0, Vector4(4, 8, 4, 8))
	rail.border_width_left = 0; rail.border_width_top = 0; rail.border_width_bottom = 0
	nav_rail.add_theme_stylebox_override("panel", rail)
	# R9c (R9d3 §1.2): 建造 keeps the layered land icon (the lightning stays the brand mark only).
	art.button_icon(nav_build_btn, "land", s)
	art.button_icon(rail_tutorial_btn, "tutorial", s)
	art.button_icon(rail_settings_btn, "settings", s)
	for pair in [["region","region"],["operations","operations"],["research","research"],["devices","devices"]]:
		art.button_icon(information_buttons[pair[0]], pair[1], s)
	# Rail items: a 24*s icon over a 12*s caption so the rail keeps its LayoutSpec width (64 / 72 * s).
	for b in [nav_build_btn, rail_tutorial_btn, rail_settings_btn] + information_buttons.values():
		b.add_theme_constant_override("icon_max_width", roundi(24 * s))
		b.add_theme_font_size_override("font_size", roundi(12 * s))
		b.remove_theme_font_override("font")  # R9g14b6: the 1280 x 125 / 150 shell re-applies its tighter caption
		# R3 S1d: flat rail items; only the active one (建造 open) gets the gold frame.
		var idle := R3.flat(Color(0, 0, 0, 0), Color(0, 0, 0, 0), s, 8, Vector4(2, 2, 2, 2))
		var hov := R3.flat(Color("#1f2b33"), Color("#2b3a44"), s, 8, Vector4(2, 2, 2, 2))
		# R9c (R9d3 §1.3): active = radius 7, #213039, a 2 px gold left edge, gold text.
		var act := R3.flat(R3.C_NAV_ON[0], R3.C_NAV_ON[1], s, 7, Vector4(2, 2, 2, 2))
		act.set_border_width_all(0)
		act.border_width_left = maxi(2, roundi(2 * s))
		for slot in ["normal", "disabled", "focus"]:
			b.add_theme_stylebox_override(slot, idle)
		b.add_theme_stylebox_override("hover", hov)
		b.add_theme_stylebox_override("pressed", act)
		b.add_theme_stylebox_override("hover_pressed", act)
		b.add_theme_color_override("font_color", R3.C_MUTED)
		b.add_theme_color_override("font_pressed_color", R3.C_NAV_ON[2])
		b.add_theme_color_override("font_hover_pressed_color", R3.C_NAV_ON[2])
		b.add_theme_color_override("font_hover_color", R3.C_TEXT)
	art.panel(goal_card, "notice-neutral", s, Vector4(8, 4, 8, 4))
	offline_toast.add_theme_stylebox_override("panel", R3.flat(Color("#163236"), Color("#2f6b66"), s, 10, Vector4(14, 10, 14, 12)))
	offline_toast_title.add_theme_font_override("font", R3.bold(get_theme_default_font()))
	offline_toast_title.add_theme_font_size_override("font_size", roundi(14 * s))
	offline_toast_title.add_theme_color_override("font_color", Color("#8fdcc8"))
	offline_toast_label.add_theme_font_size_override("font_size", roundi(13 * s))
	offline_toast_label.add_theme_color_override("font_color", R3.C_TEXT)
	R3.muted(offline_toast_note, s, 12)
	art.button_icon(settings_btn, "settings", s)
	art.button_icon(top_notify_btn, "notifications", s)
	art.button_icon(top_help_btn, "help", s)
	for b in [settings_btn, top_notify_btn, top_help_btn]:
		b.add_theme_constant_override("icon_max_width", roundi(22 * s))
	brand_icon.texture = art.texture("icon-energy", s)
	brand_icon.custom_minimum_size = Vector2.ONE * roundi(28 * s)
	top_title.add_theme_font_override("font", R3.bold(get_theme_default_font()))
	top_title.add_theme_font_size_override("font_size", roundi(18 * s))
	top_title.add_theme_color_override("font_color", R3.C_TEXT)
	R3.muted(top_sub, s, 10)
	# R9c (R9d3 §1.2): brand area 160 wide from x16, 12 to the time block (x188, 188 x 38); coins min 84, research
	# points min 102, 12 apart; values grow to the right (never cut).
	brand_box.custom_minimum_size = Vector2(roundi(160 * s), 0)  # R9g14: also clears the 125 / 150 shell height floor
	operating_time.custom_minimum_size = Vector2(roundi(188 * s), roundi(38 * s))
	operating_time.add_theme_font_size_override("font_size", roundi(14 * s))
	top_coins.custom_minimum_size = Vector2(roundi(84 * s), roundi(38 * s))
	top_rp.custom_minimum_size = Vector2(roundi(102 * s), roundi(38 * s))
	brand_icon.custom_minimum_size = Vector2.ONE * roundi(30 * s)
	halt_bar.add_theme_stylebox_override("panel", R3.flat(Color("#3c1d1e"), Color("#9a4a46"), s, 0, Vector4(14, 8, 10, 8)))
	ro_bar.add_theme_stylebox_override("panel", R3.flat(Color("#3d2c16"), R3.C_GOLD.darkened(0.25), s, 0, Vector4(14, 8, 10, 8)))
	for t in [halt_title, ro_title]:
		t.add_theme_font_override("font", R3.bold(get_theme_default_font()))
		t.add_theme_font_size_override("font_size", roundi(14 * s))
	halt_title.add_theme_color_override("font_color", R3.TONE_TEXT["bad"])
	ro_title.add_theme_color_override("font_color", Color("#f5d28a"))
	for l in [halt_label, ro_label]:
		l.add_theme_font_size_override("font_size", roundi(13 * s))
		l.add_theme_color_override("font_color", R3.C_TEXT)
	# R3 S1d (A-11): dark amber bar, gold edge, bold first line.
	# R9g (R9d4 §6): the end strip — 60 high, #483A22, bottom line 1 #A68B57, left padding 14; title 600 /
	# note 400 in 24 px rows; 开始新一轮… a normal 132 x 32 button 404 px from the map column's left, 14 from the top.
	var kb := R3.flat(Color("#483A22"), Color("#A68B57"), 1.0, 0, Vector4(14, 6, 10, 6))
	kb.set_border_width_all(0)
	kb.border_width_bottom = 1
	bankrupt_bar.add_theme_stylebox_override("panel", kb)
	bankrupt_bar.custom_minimum_size.y = 60
	var hi := s > 1.05
	bankrupt_text_col.position = Vector2.ZERO
	bankrupt_text_col.size = Vector2(374, 48)
	bankrupt_text_col.custom_minimum_size = Vector2(374, 48)
	bankrupt_title.custom_minimum_size.y = 24
	bankrupt_label.custom_minimum_size.y = 24
	bankrupt_title.add_theme_font_size_override("font_size", 18 if hi else 14)
	bankrupt_title.add_theme_font_override("font", R3.tight(get_theme_default_font(), 18 if hi else 14))
	bankrupt_label.add_theme_font_size_override("font_size", 16 if hi else 12)
	bankrupt_label.add_theme_font_override("font", R3.tight(get_theme_default_font(), 16 if hi else 12))
	bankrupt_label.text = "设备与场地仍可查看；重开前请核对保留项。"
	bankrupt_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	bankrupt_title.add_theme_color_override("font_color", Color("#f5d28a"))
	bankrupt_label.add_theme_color_override("font_color", Color("#f5d28a"))
	bankrupt_round_btn.position = Vector2(390, 6 if hi else 8)
	bankrupt_round_btn.custom_minimum_size = Vector2(160, 36) if hi else Vector2(132, 32)
	bankrupt_round_btn.size = bankrupt_round_btn.custom_minimum_size
	tool_pad.custom_minimum_size.x = 4  # 4 + the single 8px HBox gap = 12px left inset
	# R9c (R9d3 §1.2): the map tool bar is 52 px (scaled), buttons 30 / 72 / 30 / 58 x 28, 8 apart, 12 from the right.
	map_tools.custom_minimum_size.y = roundi(52 * s)
	map_tools.add_theme_constant_override("separation", 8)
	for pair in [[zoom_out_btn, 30], [fit_btn, 72], [zoom_in_btn, 30], [layout_btn, 58]]:
		pair[0].custom_minimum_size = Vector2(roundi(pair[1] * s), roundi(28 * s))
		pair[0].size_flags_vertical = Control.SIZE_SHRINK_CENTER
		R3.button(pair[0], s, Vector4(4, 2, 4, 2))
		pair[0].add_theme_font_size_override("font_size", roundi(12 * s))
	map_tools.get_node("ToolEnd").custom_minimum_size.x = 4
	R3.muted(zoom_label, s, 12)
	for chip in [land_chip, remote_chip]:
		# R9c (R9d3 §1.4): radius 6, padding 5 / 10, 11 px, #1B312B at 86 %, text #EDF5DD.
		chip.add_theme_stylebox_override("normal", R3.flat(Color(Color("#1B312B"), 0.86), Color(Color("#1B312B"), 0.86), s, 6, Vector4(10, 5, 10, 5)))
		chip.add_theme_font_size_override("font_size", roundi(11 * s))
		chip.add_theme_color_override("font_color", Color("#EDF5DD"))
	blocked_card.add_theme_stylebox_override("panel", R3.flat(R3.C_CARD, Color("#8a6a45"), s, 10, Vector4(32, 28, 32, 24)))
	blocked_card.custom_minimum_size.x = roundi(520 * s)
	blocked_icon.texture = art.texture("icon-lock", s)
	blocked_icon.custom_minimum_size = Vector2.ONE * roundi(40 * s)
	blocked_title.add_theme_font_size_override("font_size", roundi(22 * s))
	blocked_title.add_theme_font_override("font", R3.bold(get_theme_default_font()))
	blocked_kicker.add_theme_color_override("font_color", R3.C_GOLD)
	blocked_kicker.add_theme_font_size_override("font_size", roundi(12 * s))
	blocked_body.add_theme_font_size_override("font_size", roundi(14 * s))
	blocked_body.add_theme_color_override("font_color", R3.C_TEXT.darkened(0.1))
	R3.muted(blocked_label, s, 12)
	blocked_title.add_theme_color_override("font_color", R3.C_TEXT)
	R3.muted(blocked_note, s, 12)
	overview.set_skin(s, view.art_theme == "night")
	if device_popup != null:
		device_popup.set_skin(s, view.art_theme == "night")
	for l in [chain_status, theme_status]:
		l.add_theme_font_size_override("font_size", roundi(12 * s))
	R3.muted(theme_status, s, 12)
	for b in [footer_right_btn, blocked_new_run]:
		_gold(b, s)
	# R9g (A3a P2-04; R3 A-11 design): the bar's 开始新一轮… is a secondary button right after the text (the
	# gold primary stays in the fixed footer).
	R3.button(bankrupt_round_btn, s, Vector4(12, 5, 12, 5))
	bankrupt_round_btn.add_theme_font_size_override("font_size", 18 if hi else 14)
	bankrupt_round_btn.add_theme_font_override("font", R3.tight(get_theme_default_font(), 18 if hi else 14))
	R3.pad_y(bankrupt_round_btn, 2)
	bankrupt_round_btn.size = bankrupt_round_btn.custom_minimum_size
	art.label_icon(operating_feedback, "energy", s)
	# The map's compact navigation stays textual; full-size symbols live in the
	# information shell navigation, avoiding a taller HUD at 1280@150.
	art.panel(menu, "panel", s)
	# R9c (R9d3 §1.3): no whole-column rounded frame — a flat background with a 1 px left divider and 13 px
	# content padding; only the cards inside are rounded. The fixed footer continues the same background.
	# R9g (R9d4 §4 shell.aside): vertical #13212A -> #0E1C24, left line 1 #344C56 only, r0. The three parts
	# (overview / selection / fixed footer) share one column: each draws the gradient over its own rect.
	for c in [panel, overview, inspector_foot]:
		var col = R3.grad(Color("#13212A"), Color("#0E1C24"), Color(0, 0, 0, 0), s, 0, Vector4(14, 13, 13, 13 if c in [inspector_foot, panel] else 0), 0)
		col.border = 0
		col.side_widths = Vector4(1, 0, 0, 0)
		col.side_colors = [R3.C_CARD_EDGE, Color.TRANSPARENT, Color.TRANSPARENT, Color.TRANSPARENT]
		col.content_margin_left = 1 + roundi(13 * s)  # 1 px divider + 13
		if c == inspector_foot:
			col.content_margin_top = 0
		if get_viewport_rect().size.x >= 1600:
			col.content_margin_left = 13
			col.content_margin_right = 13
			col.content_margin_top = 0 if c == inspector_foot else 13
			col.content_margin_bottom = 13 if c in [inspector_foot, panel] else 0
		c.add_theme_stylebox_override("panel", col)
	# Fixed actions: the divider line, 11 px, 35 px buttons, 13 px to the column bottom.
	inspector_footer.custom_minimum_size.y = roundi(35 * s)
	(inspector_foot.get_child(0) as VBoxContainer).add_theme_constant_override("separation", roundi(11 * s) - 4)
	for b in [footer_left_btn]:
		R3.button(b, s, Vector4(10, 6, 10, 6))
	# R9c (R9d3 §2): full-width strip 116 high, 3 px gold left edge #EFB864, 1 px top line #52666D, radius 0,
	# #22383E→#152630 (mid colour); content from x+16; title 14 / 600, body and note 12; buttons 28 high
	# (跳过 64, 查看入门教程 156, 8 apart).
	# R9g (R9d4 §4 surface.guide): horizontal #22383E -> #152630, top 1 #52666D, left 3 #EFB864, r0.
	var strip = R3.grad(Color("#22383E"), Color("#152630"), Color(0, 0, 0, 0), s, 0, Vector4(16, 10, 16, 9), 0)
	strip.border = 0
	strip.grad_from = Vector2(0, 0)
	strip.grad_to = Vector2(1, 0)
	strip.side_widths = Vector4(maxi(3, roundi(3 * s)), 1, 0, 0)
	strip.side_colors = [Color("#EFB864"), Color("#52666D"), Color.TRANSPARENT, Color.TRANSPARENT]
	tutorial_card.add_theme_stylebox_override("panel", strip)
	tutorial_card.custom_minimum_size.y = roundi(116 * s)
	tutorial_card_title.add_theme_color_override("font_color", R3.C_TEXT)
	# R9g14b6: at 100 % the 14 px Medium line box is 22 px (old face 21); −1 below keeps the 21 px title frame.
	tutorial_card_title.add_theme_font_override("font", R3.trimmed(0, 1, true) if is_equal_approx(s, 1.0) else R3.bold(get_theme_default_font()))
	tutorial_card_title.add_theme_font_size_override("font_size", roundi(14 * s))
	# R9d3 §2: a 21px title frame and 4px row gaps place the 28px actions at y+79.
	tutorial_card_title.custom_minimum_size.y = 21 if is_equal_approx(s, 1.0) else 0
	tutorial_card_label.add_theme_color_override("font_color", R3.C_TEXT)
	tutorial_card_label.add_theme_font_size_override("font_size", roundi(12 * s))
	R3.muted(tutorial_card_note, s, 12)
	(tutorial_card_title.get_parent() as VBoxContainer).add_theme_constant_override("separation", 4 if is_equal_approx(s, 1.0) else roundi(3 * s))
	var tstart: Button = tutorial_card.find_child("TutorialStart", true, false)
	var tskip: Button = tutorial_card.find_child("TutorialSkip", true, false)
	_gold(tstart, s)
	R3.pad_y(tstart, 2)
	R3.button(tskip, s, Vector4(8, 2, 8, 2))
	for pair in [[tskip, 64], [tstart, 156]]:
		pair[0].custom_minimum_size = Vector2(roundi(pair[1] * s), roundi(28 * s))
		pair[0].add_theme_font_size_override("font_size", roundi(12 * s))
	# R3 S4 (SYS-PROGRESS-DONE): the non-modal saved-completion card in the R3 look (gold accent, gold 知道了).
	completion_bar.add_theme_stylebox_override("panel", R3.flat(Color("#2a2618"), R3.C_GOLD.darkened(0.15), s, 8, Vector4(12, 8, 10, 8)))
	completion_label.add_theme_font_size_override("font_size", roundi(14 * s))
	completion_label.add_theme_color_override("font_color", R3.C_TEXT)
	_gold(completion_close, s)
	art.label(notice_label, "notice-neutral", s, Vector4(6, 0, 6, 0))
	R3.muted(key_hint, s, 12)
	R3.muted(hover_label, s, 12)
	for b in [tutorial_btn, help_btn, recovery_btn, history_btn]:
		b.flat = true
		b.add_theme_font_size_override("font_size", roundi(13 * s))
		b.add_theme_color_override("font_color", R3.C_TEXT.darkened(0.1))
		b.add_theme_color_override("font_hover_color", R3.C_GOLD)
		for slot in ["normal", "hover", "pressed", "hover_pressed", "focus", "disabled"]:
			var e := StyleBoxEmpty.new()
			e.content_margin_left = 6 * s
			e.content_margin_right = 6 * s
			b.add_theme_stylebox_override(slot, e)
	# R3 R4 (P3): the notice art has its accent bar in the left 12-unit slice; keep the text clear of it
	# (with a zero margin the wrapped lines ran over the bar).
	# R9c: the warning is styled by its box inside the params card (no separate warning panel).
	art.label(panel.problems, "notice-error", s, Vector4(14, 4, 8, 4))
	# UI-IMPL-R3 S4: help (H01–H14) and the notification history (SYS-NOTICE) carry their own R3 skin.
	for overlay in [confirm, recovery_results, settings_panel, tutorial_panel]:
		if overlay != null and overlay.box != null:
			art.panel(overlay.box, "dialog", s, Vector4(12, 8, 12, 8))
	if tutorial_panel != null: tutorial_panel.apply_compact_skin(s)
	if help_panel != null:
		help_panel.apply_r3(s)
		help_panel.apply_symbols()
	if history != null: history._fit()
	_refresh_completion_symbols()
	if information != null: information.apply_ui_skin(s)
	for overlay in [settings_panel, tutorial_panel]:
		if overlay != null: _ui_optional_title.call_deferred(overlay, s)


## R3 primary action: gold button with dark text (A-01 扩建土地, A-09 新开一局, A-11 开始新一轮…).
func _gold(b: Button, s: float) -> void:
	# R9c (R9d3 §1.3): the primary button style (disabled = dark gold, not a greyed default skin).
	R3.primary(b, s, Vector4(10, 6, 10, 6))


func _ui_optional_title(overlay: Control, s: float) -> void:
	var title_ := overlay.box.find_child("Title", true, false) as Label
	if title_ != null: preload("res://src/formal/ui/ui_art.gd").optional_header(title_, s)


func _build_ui() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color("#14181c")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	# UI-LAYOUT-A workbench: Root = TopBar / Body / StatusBar (paths kept, A0 ledger). Body = NavRail |
	# BuildMenu (build state only) | MapStack | Inspector (本场概览 or the selection panel). Column
	# widths come from LayoutSpec in _relayout(). Modals stay children of this node.
	var root := VBoxContainer.new()
	root.name = "Root"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 0)
	add_child(root)
	# Top bar: brand, operating time, resource chips, save state, settings (wraps at 1280@150).
	var tb := PanelContainer.new()
	tb.name = "TopBar"
	root.add_child(tb)
	var th := HFlowContainer.new()
	th.name = "TopRow"
	th.add_theme_constant_override("h_separation", 16)
	th.alignment = FlowContainer.ALIGNMENT_BEGIN
	th.size_flags_vertical = Control.SIZE_SHRINK_CENTER  # R3 S1b: chips centred in the bar
	tb.add_child(th)
	# R3 S1d: brand = icon + two lines (能源工厂 / 经营与建设).
	brand_box = HBoxContainer.new()
	brand_box.name = "BrandBox"
	brand_box.add_theme_constant_override("separation", 6)
	th.add_child(brand_box)
	brand_icon = TextureRect.new()
	brand_icon.name = "BrandIcon"
	brand_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	brand_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	brand_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	brand_box.add_child(brand_icon)
	var brand_lines := VBoxContainer.new()
	brand_lines.add_theme_constant_override("separation", -2)
	brand_lines.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	brand_box.add_child(brand_lines)
	top_title = _label(brand_lines, "能源工厂")
	top_title.name = "Brand"
	top_sub = _label(brand_lines, "经营与建设")
	top_sub.name = "BrandSub"
	operating_time = _label(th, "")
	operating_time.name = "OperatingTime"
	operating_time.tooltip_text = "当前经营时间；已结算实绩按各记录标注的时点显示。"
	operating_time.mouse_filter = Control.MOUSE_FILTER_PASS
	top_coins = _label(th, "")
	top_coins.name = "Coins"
	top_rp = _label(th, "")
	top_rp.name = "RP"
	var top_gap := Control.new()
	top_gap.name = "Gap"
	top_gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	th.add_child(top_gap)
	top_save = _label(th, "")
	top_save.name = "SaveState"
	top_notify_btn = Button.new()
	top_notify_btn.name = "TopNotifications"
	top_notify_btn.focus_mode = Control.FOCUS_NONE
	top_notify_btn.flat = true
	top_notify_btn.tooltip_text = "通知历史"
	top_notify_btn.pressed.connect(_open_history)
	th.add_child(top_notify_btn)
	top_help_btn = Button.new()
	top_help_btn.name = "TopHelp"
	top_help_btn.focus_mode = Control.FOCUS_NONE
	top_help_btn.flat = true
	top_help_btn.tooltip_text = "帮助（F1）"
	top_help_btn.pressed.connect(func(): open_help())
	th.add_child(top_help_btn)
	settings_btn = Button.new()
	settings_btn.name = "Settings"
	settings_btn.text = ""
	settings_btn.flat = true
	settings_btn.focus_mode = Control.FOCUS_NONE
	settings_btn.tooltip_text = "打开设置（仅本次会话，不保存）"
	settings_btn.pressed.connect(_open_settings)
	th.add_child(settings_btn)
	# Body.
	body = HBoxContainer.new()
	body.name = "Body"
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 0)
	root.add_child(body)
	nav_rail = PanelContainer.new()
	nav_rail.name = "NavRail"
	body.add_child(nav_rail)
	var nv := VBoxContainer.new()
	nv.add_theme_constant_override("separation", 6)
	nav_rail.add_child(nv)
	nav_build_btn = Button.new()
	nav_build_btn.name = "NavBuild"
	nav_build_btn.text = "建造"
	nav_build_btn.toggle_mode = true
	nav_build_btn.focus_mode = Control.FOCUS_NONE
	nav_build_btn.tooltip_text = "展开 / 收起建造栏"
	# R3 S4: the information page sits beside the rail; 建造 leaves it and opens the build column.
	nav_build_btn.pressed.connect(func():
		if information != null and information.visible:
			information.close_all()
			set_build_open(true)
		else:
			set_build_open(not build_open))
	nv.add_child(nav_build_btn)
	for entry in [["region","区域"],["operations","运营"],["research","研究"],["devices","设备"]]:
		var b := Button.new()
		b.name="Information_"+entry[0]; b.text=entry[1]; b.tooltip_text="打开%s页" % entry[1]
		b.set_meta("focus_key","map/page/"+entry[0])
		b.pressed.connect(_open_information.bind(entry[0]))
		nv.add_child(b); information_buttons[entry[0]]=b
	var rail_gap := Control.new()
	rail_gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rail_gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	nv.add_child(rail_gap)
	rail_tutorial_btn = Button.new()
	rail_tutorial_btn.name = "RailTutorial"
	rail_tutorial_btn.text = "任务"
	rail_tutorial_btn.tooltip_text = "打开任务与新手主线（快捷键 T）"
	rail_tutorial_btn.focus_mode = Control.FOCUS_NONE
	rail_tutorial_btn.pressed.connect(_open_tutorial)
	nv.add_child(rail_tutorial_btn)
	rail_settings_btn = Button.new()
	rail_settings_btn.name = "RailSettings"
	rail_settings_btn.text = "设置"
	rail_settings_btn.tooltip_text = "打开设置（仅本次会话，不保存）"
	rail_settings_btn.focus_mode = Control.FOCUS_NONE
	rail_settings_btn.pressed.connect(_open_settings)
	nv.add_child(rail_settings_btn)
	for b in [nav_build_btn, rail_tutorial_btn, rail_settings_btn] + information_buttons.values():
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	menu = BuildMenu.new()
	menu.name = "BuildMenu"
	menu.r3 = true  # UI-IMPL-R3 S1c main build column (the layout draft keeps the one-line menu)
	menu.visible = false
	body.add_child(menu)
	map_stack = VBoxContainer.new()
	map_stack.name = "MapStack"
	map_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_stack.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map_stack.add_theme_constant_override("separation", 0)
	map_stack.custom_minimum_size = LayoutSpec.MAP_MIN
	body.add_child(map_stack)
	# D3: save fault / read-only banners over the map column only; not closable.
	halt_bar = PanelContainer.new()
	halt_bar.name = "HaltBar"
	halt_bar.add_theme_stylebox_override("panel", _box(Color("#7a1f1a")))
	map_stack.add_child(halt_bar)
	var hh := HBoxContainer.new()
	halt_bar.add_child(hh)
	# R3 S2 (STATE-HALT): bold title over the real fault text.
	var hv2 := VBoxContainer.new()
	hv2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hv2.add_theme_constant_override("separation", 0)
	hh.add_child(hv2)
	halt_title = _label(hv2, "保存失败，经营已暂停")
	halt_title.name = "HaltTitle"
	halt_label = _label(hv2, "")
	halt_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	halt_label.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	retry_btn = Button.new()
	retry_btn.name = "Retry"
	retry_btn.text = "重试保存"
	retry_btn.focus_mode = Control.FOCUS_NONE
	retry_btn.pressed.connect(_on_retry)
	hh.add_child(retry_btn)
	ro_bar = PanelContainer.new()
	ro_bar.name = "ReadOnlyBar"
	ro_bar.add_theme_stylebox_override("panel", _box(Color("#6b5216")))
	map_stack.add_child(ro_bar)
	var rh := HBoxContainer.new()
	ro_bar.add_child(rh)
	# R3 S2 (STATE-READONLY / STALE-LOCK): bold title over the explanation.
	var rv2 := VBoxContainer.new()
	rv2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rv2.add_theme_constant_override("separation", 0)
	rh.add_child(rv2)
	ro_title = _label(rv2, "")
	ro_title.name = "ReadOnlyTitle"
	ro_label = _label(rv2, "")
	ro_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ro_label.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	takeover_btn = Button.new()
	takeover_btn.name = "Takeover"
	takeover_btn.text = "接管此存档…"
	takeover_btn.tooltip_text = "先确认另一个游戏窗口已关闭；接管前会再次确认"
	takeover_btn.focus_mode = Control.FOCUS_NONE
	takeover_btn.pressed.connect(func(): _open_confirm({"tag": "takeover"}))
	rh.add_child(takeover_btn)
	# UI-IMPL-R3 S1 (A-11): the round is over — the map stays viewable; the bar names the next step.
	bankrupt_bar = PanelContainer.new()
	bankrupt_bar.name = "BankruptBar"
	bankrupt_bar.visible = false
	map_stack.add_child(bankrupt_bar)
	var kh := Control.new()
	kh.custom_minimum_size.y = 48
	bankrupt_bar.add_child(kh)
	bankrupt_text_col = VBoxContainer.new()
	bankrupt_text_col.name = "BankruptTextCol"
	bankrupt_text_col.add_theme_constant_override("separation", 0)
	kh.add_child(bankrupt_text_col)
	bankrupt_title = _label(bankrupt_text_col, "本轮已结束")
	bankrupt_title.name = "BankruptTitle"
	bankrupt_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bankrupt_label = _label(bankrupt_text_col, "设备与场地保持可查看；开始新一轮前会说明清除与保留项。")
	bankrupt_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bankrupt_label.name = "BankruptText"
	bankrupt_label.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	bankrupt_label.autowrap_mode = TextServer.AUTOWRAP_OFF

	bankrupt_round_btn = Button.new()
	bankrupt_round_btn.name = "BankruptNewRound"
	bankrupt_round_btn.text = "开始新一轮…"
	bankrupt_round_btn.focus_mode = Control.FOCUS_NONE
	bankrupt_round_btn.pressed.connect(_open_new_round)
	bankrupt_round_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	kh.add_child(bankrupt_round_btn)
	var kgap := Control.new()
	kgap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kgap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kh.add_child(kgap)
	# Map tools: field tabs | zoom − % + 全场 | 布局.
	map_tools = HBoxContainer.new()
	map_tools.name = "MapTools"
	# The toolbar owns its surface; painting here leaves HBox layout and the terrain untouched.
	map_tools.draw.connect(func(): map_tools.draw_rect(Rect2(Vector2.ZERO, map_tools.size), Color("#17272D")))
	map_stack.add_child(map_tools)
	tool_pad = Control.new()
	tool_pad.name = "ToolPad"
	tool_pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	map_tools.add_child(tool_pad)
	# R9b (A2-P1-01): the tabs sit in a horizontal scroll box of minimum width 0, so six field tabs can never
	# widen the map column (they pushed the right panel / top bar out of a 1280 window); labels are fitted to the
	# box (_fit_field_tabs), the full name stays in each tab's tooltip.
	field_tabs_box = ScrollContainer.new()
	field_tabs_box.name = "FieldTabsBox"
	field_tabs_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	field_tabs_box.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	field_tabs_box.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	field_tabs_box.resized.connect(_fit_field_tabs)
	field_tabs_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER  # R9c: centred in the 52 px tool bar
	# R9g-2 (R9d4 §1.1): the left info is two lines — region / real percent (24), and at 125 / 150 % or while
	# building the land note (20) that otherwise floats over the map's bottom row.
	tool_info = VBoxContainer.new()
	tool_info.name = "ToolInfo"
	tool_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tool_info.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tool_info.add_theme_constant_override("separation", 0)
	map_tools.add_child(tool_info)
	tool_info_row = HBoxContainer.new()
	tool_info_row.name = "ToolInfoRow"
	tool_info.add_child(tool_info_row)
	tool_info_row.add_child(field_tabs_box)
	land_line = Label.new()
	land_line.name = "LandLine"
	land_line.visible = false
	land_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	land_line.autowrap_mode = TextServer.AUTOWRAP_OFF
	tool_info.add_child(land_line)
	field_tabs = HBoxContainer.new()
	field_tabs.name = "FieldTabs"
	field_tabs_box.add_child(field_tabs)
	# R9c (R9d3 §1.2): the left info shows the real map percent (or the F05 / F06 adapted label); the four buttons
	# are − / 场地总览 / + / 布局…, 30 / 72 / 30 / 58 x 28, 8 apart, 12 from the column's right edge.
	zoom_label = _label(tool_info_row, "")
	zoom_label.name = "ZoomPercent"
	zoom_out_btn = _tool_btn("ZoomOut", "−", "缩小", func(): _zoom_btn(-1))
	fit_btn = _tool_btn("ZoomFit", "场地总览", "缩放到能看见整个场地（全场）", func():
		view.fit_whole()
		_refresh_zoom())
	zoom_in_btn = _tool_btn("ZoomIn", "+", "放大", func(): _zoom_btn(1))
	layout_btn = _tool_btn("Layout", "布局…", "在草稿里规划本场布局、保存图纸；草稿是预览，查看差额并确认后才应用到游戏，游戏照常经营", _open_layout)
	var tool_end := Control.new()
	tool_end.name = "ToolEnd"
	tool_end.mouse_filter = Control.MOUSE_FILTER_IGNORE
	map_tools.add_child(tool_end)
	map_area = Control.new()
	map_area.name = "MapArea"
	map_area.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_area.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map_area.clip_contents = true
	map_area.mouse_filter = Control.MOUSE_FILTER_IGNORE
	map_stack.add_child(map_area)
	view = FieldView.new()
	view.name = "FieldView"
	# R9c (R9d3 §4.1): no coordinate strips on the production map (also while building); the keyboard cell stays
	# in the status text. Keyboard moves, hits and logical coordinates are unchanged.
	view.coords = "never"
	view.cover_fit = true  # R9g-3 (COVER-1920): the main map only
	view.live_motion = true
	view.initial_zi = 0  # D7: the main map opens at 75 %; the layout draft keeps 100 %.
	map_area.add_child(view)
	view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay = MapOverlay.new()
	overlay.name = "MapOverlay"
	map_area.add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.view = view
	view.draw.connect(overlay.queue_redraw)
	view.draw.connect(_refresh_zoom)
	# HUD layer over the map: every container ignores the pointer (map click / wheel / keys pass
	# through); only the cards' own buttons and the closable toasts / tutorial card take it.
	map_hud = MarginContainer.new()
	map_hud.name = "MapHud"
	map_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	map_area.add_child(map_hud)
	map_hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	device_popup = DevicePopup.new()
	map_area.add_child(device_popup)
	device_popup.close_requested.connect(func(): h_select(0))
	device_popup.repair_confirm_requested.connect(_on_popup_open_repair_confirm)
	device_popup.repair_submit_requested.connect(_on_popup_repair_submit)
	device_popup.repair_cancel_confirm_requested.connect(_on_popup_repair_cancel)
	device_popup.cancel_repair_requested.connect(_open_cancel_repair)
	device_popup.gen_toggle_requested.connect(_on_gen_toggle)
	device_popup.upgrade_requested.connect(_open_upgrade)
	device_popup.move_requested.connect(_on_move_btn)
	device_popup.detail_requested.connect(_open_device_detail)
	var hv := VBoxContainer.new()
	hv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	map_hud.add_child(hv)
	var top_row := HBoxContainer.new()
	top_row.name = "TopRow"
	top_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hv.add_child(top_row)
	var fill := Control.new()
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fill.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hv.add_child(fill)
	var bottom_row := HBoxContainer.new()
	bottom_row.name = "BottomRow"
	bottom_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hv.add_child(bottom_row)
	# 本场目标, display only: it never takes the pointer. A2: bottom-left above the tutorial card (top-left
	# it covered the map's first rows and column labels).
	var bottom_left := VBoxContainer.new()
	bottom_left.name = "BottomLeft"
	bottom_left.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom_left.size_flags_vertical = Control.SIZE_SHRINK_END
	bottom_row.add_child(bottom_left)
	# R3 S3: land chip (EXP-03 "扩建开放 · N 格" / "已购 8×8 · 64 格") bottom-left, and the far-view summary
	# (BUILD-REMOTE) bottom-right; display only, they never take the pointer.
	land_chip = _label(bottom_left, "")
	land_chip.name = "LandChip"
	land_chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var chip_gap := Control.new()
	chip_gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chip_gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bottom_row.add_child(chip_gap)
	remote_chip = _label(bottom_row, "")
	remote_chip.name = "RemoteChip"
	remote_chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	remote_chip.size_flags_vertical = Control.SIZE_SHRINK_END
	remote_chip.visible = false
	goal_card = PanelContainer.new()
	goal_card.name = "GoalCard"
	goal_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	goal_card.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	bottom_left.add_child(goal_card)
	var gap := Control.new()
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_row.add_child(gap)
	goal_label = _label(goal_card, "")
	goal_label.name = "GoalText"
	goal_label.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	# Blocked / error screen (no map), in the map column.
	blocked_box = CenterContainer.new()
	blocked_box.name = "Blocked"
	blocked_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map_stack.add_child(blocked_box)
	# R3 (A-09): the blocked screen is one centred card — lock, title, the real reason(s), actions.
	blocked_card = PanelContainer.new()
	blocked_card.name = "BlockedCard"
	blocked_box.add_child(blocked_card)
	var bv := VBoxContainer.new()
	bv.add_theme_constant_override("separation", 10)
	blocked_card.add_child(bv)
	blocked_icon = TextureRect.new()
	blocked_icon.name = "BlockedIcon"
	blocked_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	blocked_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	blocked_icon.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	bv.add_child(blocked_icon)
	blocked_kicker = _label(bv, "存档兼容性")
	blocked_kicker.name = "BlockedKicker"
	blocked_title = _label(bv, "暂时无法进入这份存档")
	blocked_title.name = "BlockedTitle"
	# R3 S2 (STATE-BLOCKED): the design copy for the content/rule mismatch only; future-version / all-
	# invalid saves keep the session's real text (their own copy is not designed yet, HANDOFF §3).
	blocked_body = _label(bv, BLOCKED_MISMATCH_TEXT)
	blocked_body.name = "BlockedBody"
	blocked_body.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	blocked_label = _label(bv, "")
	blocked_label.name = "BlockedText"
	blocked_label.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	var bb := HBoxContainer.new()
	bb.name = "BlockedActions"
	bb.add_theme_constant_override("separation", 8)
	bv.add_child(bb)
	blocked_help = Button.new()
	blocked_help.name = "BlockedHelp"
	blocked_help.text = "查看帮助"
	blocked_help.tooltip_text = "打开存档与保存的帮助（只读）"
	blocked_help.pressed.connect(func(): open_help("H11"))
	bb.add_child(blocked_help)
	blocked_note = _label(bv, "备份失败时保留原档并显示原因，不进入新局。")
	blocked_note.name = "BlockedNote"
	blocked_note.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	blocked_retry = Button.new()
	blocked_retry.text = "重试保存"
	blocked_retry.pressed.connect(_on_retry)
	bb.add_child(blocked_retry)
	# FIRST-RUN-HOTFIX: a blocked (content/rule mismatch, future or invalid) save screen offers
	# "新开一局（保留旧档）" — archive the save directory to <root>-backup-<timestamp> (rename,
	# nothing deleted) and start a fresh world of the current content version.
	blocked_new_run = Button.new()
	blocked_new_run.name = "BlockedNewRun"
	blocked_new_run.text = "新开一局（保留旧档）"
	blocked_new_run.tooltip_text = "把当前存档目录备份为“存档目录名-backup-时间戳”（不删除任何文件），再创建新存档目录并开始新档"
	blocked_new_run.pressed.connect(_open_archive_new_run)
	bb.add_child(blocked_new_run)
	# FT-10 T1b: tutorial entry card (Q1: shown, never started on its own; only 开始引导 writes resume_step);
	# UI-LAYOUT-A: docked bottom-left of the map. FIRST-RUN-HOTFIX: effect-image style short card —
	# a "新手引导 · 1/5" title and one short line instead of the old long prompt; 开始引导 (R3 S1c: 查看入门教程) writes
	# resume_step(TUT-01) and then opens the tutorial panel (进入 TUT-01); 跳过 stays non-locking.
	tutorial_card = PanelContainer.new()
	tutorial_card.name = "TutorialEntry"
	tutorial_card.add_theme_stylebox_override("panel", _box(Color("#24406a")))
	tutorial_card.visible = false
	tutorial_card.mouse_filter = Control.MOUSE_FILTER_STOP
	# R3 S1b (A-05): a full-width strip docked at the bottom of the map column; the map gives way
	# (it is a MapStack row, not a HUD card over the map). Copy: 查看入门教程 / 跳过 + what it opens (no
	# GUIDE highlight promise).
	map_stack.add_child(tutorial_card)
	map_stack.move_child(tutorial_card, map_area.get_index())
	var tcv := VBoxContainer.new()
	tcv.add_theme_constant_override("separation", 4)
	tutorial_card.add_child(tcv)
	# R9c: the 3 px gold left edge (#EFB864) over the strip's left border (a StyleBox has one border colour);
	# drawn from the draw signal (after the panel) so the container does not stretch it over the strip.
	# (R9g: the 3 px gold edge is part of the surface.guide box now.)
	# R9c (R9d3 §2, R9c-07): no GUIDE yet — the real tutorial entry; no "1/5" step promise without real progress.
	tutorial_card_title = _label(tcv, TUT_TITLE)
	tutorial_card_title.name = "TutorialEntryTitle"
	tutorial_card_label = _label(tcv, TUT_BODY)
	tutorial_card_label.name = "TutorialEntryText"
	tutorial_card_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tutorial_card_label.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	# R3 S1c: what the button really does (opens the tutorial panel on TUT-01; no GUIDE highlight).
	tutorial_card_note = _label(tcv, TUT_NOTE)
	tutorial_card_note.name = "TutorialEntryNote"
	tutorial_card_note.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	var tc := HBoxContainer.new()
	tc.name = "TutorialButtons"
	tcv.add_child(tc)
	tc.add_theme_constant_override("separation", 8)
	tutorial_btns = tc
	for entry in [["TutorialSkip", "跳过引导"], ["TutorialStart", "查看任务"]]:
		var b := Button.new()
		b.name = entry[0]
		b.text = entry[1]
		b.focus_mode = Control.FOCUS_NONE
		if entry[0] == "TutorialStart":
			b.pressed.connect(_open_tutorial)
		else:
			b.pressed.connect(_skip_guide)
		tc.add_child(b)
	# Toasts (top-right of the map): offline result and completions; closed only by their own buttons.
	toast_stack = VBoxContainer.new()
	toast_stack.name = "ToastStack"
	toast_stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toast_stack.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	top_row.add_child(toast_stack)
	offline_toast = PanelContainer.new()
	offline_toast.name = "OfflineToast"
	offline_toast.add_theme_stylebox_override("panel", _box(Color("#203a52")))
	offline_toast.mouse_filter = Control.MOUSE_FILTER_STOP
	offline_toast.visible = false
	toast_stack.add_child(offline_toast)
	# R3 S2 (T-07 / STATE-OFFLINE): title + the real summary + "already counted" + 查看离线报告; × closes.
	var otv := VBoxContainer.new()
	otv.add_theme_constant_override("separation", 4)
	offline_toast.add_child(otv)
	var oh := HBoxContainer.new()
	otv.add_child(oh)
	offline_toast_title = _label(oh, "离线报告可查看")
	offline_toast_title.name = "OfflineToastTitle"
	offline_toast_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	offline_toast_label = _label(otv, "")
	offline_toast_label.name = "OfflineToastText"
	offline_toast_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	offline_toast_label.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	offline_toast_note = _label(otv, "结果已计入存档，无需领取。")
	offline_toast_note.name = "OfflineToastNote"
	offline_toast_note.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	var ov := Button.new()
	ov.name = "OfflineToastOpen"
	ov.text = "查看离线报告"
	ov.focus_mode = Control.FOCUS_NONE
	ov.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	ov.pressed.connect(_open_recovery_results)
	otv.add_child(ov)
	var ox := Button.new()
	ox.name = "OfflineToastClose"
	ox.text = "×"
	ox.focus_mode = Control.FOCUS_NONE
	ox.pressed.connect(func():
		_offline_toast_text = ""
		_refresh_hud_cards())
	oh.add_child(ox)
	# FT-06 K4f: completion toast, shown only while it holds completions; closed by its own button.
	completion_bar = PanelContainer.new()
	completion_bar.name = "CompletionToast"
	completion_bar.add_theme_stylebox_override("panel", _box(Color("#1f4a3a")))
	completion_bar.visible = false
	completion_bar.mouse_filter = Control.MOUSE_FILTER_STOP
	toast_stack.add_child(completion_bar)
	var ch := HBoxContainer.new()
	completion_bar.add_child(ch)
	for kind in ["achievement", "tutorial"]:
		var icon := TextureRect.new()
		icon.name = "Completion" + kind.capitalize() + "Icon"
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon.focus_mode = Control.FOCUS_NONE
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ch.add_child(icon)
		if kind == "achievement": completion_achievement = icon
		else: completion_tutorial = icon
	completion_label = _label(ch, "")
	completion_label.name = "CompletionText"
	completion_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# R3 R3: break between words / ideographs, never inside an id such as TUT-01.
	completion_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	completion_close = Button.new()
	completion_close.name = "CompletionClose"
	completion_close.text = "知道了"
	completion_close.focus_mode = Control.FOCUS_NONE
	completion_close.pressed.connect(_close_completions)
	ch.add_child(completion_close)
	# Inspector: 本场概览 by default, the selection / build / move panel otherwise.
	inspector = VBoxContainer.new()
	inspector.name = "Inspector"
	inspector.add_theme_constant_override("separation", 0)
	inspector.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(inspector)
	overview = OverviewPanel.new()
	inspector.add_child(overview)
	overview.build_requested.connect(func(): set_build_open(true))
	overview.alert_locate_requested.connect(_on_alert_locate_device)
	panel = SelectionPanel.new()
	panel.name = "SelectionPanel"
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.visible = false
	inspector.add_child(panel)
	# UI-IMPL-R3 S1: fixed footer under the overview (A-01: 查看运营 / 扩建土地; A-11: 查看帮助 / 开始新一轮…).
	inspector_foot = PanelContainer.new()
	inspector_foot.name = "InspectorFoot"
	inspector.add_child(inspector_foot)
	var ifv := VBoxContainer.new()
	ifv.add_theme_constant_override("separation", 0)
	inspector_foot.add_child(ifv)
	footer_sep = HSeparator.new()
	footer_sep.name = "InspectorFooterSep"
	ifv.add_child(footer_sep)
	inspector_footer = HBoxContainer.new()
	inspector_footer.name = "InspectorFooter"
	inspector_footer.add_theme_constant_override("separation", 8)
	ifv.add_child(inspector_footer)
	footer_left_btn = Button.new()
	footer_left_btn.name = "FooterLeft"
	footer_left_btn.focus_mode = Control.FOCUS_NONE
	footer_left_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer_left_btn.pressed.connect(_footer_left)
	inspector_footer.add_child(footer_left_btn)
	footer_right_btn = Button.new()
	footer_right_btn.name = "FooterRight"
	footer_right_btn.focus_mode = Control.FOCUS_NONE
	footer_right_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer_right_btn.pressed.connect(_footer_right)
	inspector_footer.add_child(footer_right_btn)
	top_land = overview.field_line
	top_tech = overview.tech_line
	operating_feedback = Label.new()
	operating_feedback.name = "OperatingFeedback"
	operating_feedback.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	overview.feedback_box.add_child(operating_feedback)
	# 运营 / 扩建 (D4) and 更多 (D5) in the overview: the same buttons and handlers as before.
	prio_btn = Button.new()
	prio_btn.name = "Priority"
	prio_btn.focus_mode = Control.FOCUS_NONE
	prio_btn.pressed.connect(_on_priority)
	overview.ops_box.add_child(prio_btn)
	research_btn = MenuButton.new()
	research_btn.name = "Research"
	research_btn.text = "研究…"
	research_btn.flat = false
	research_btn.focus_mode = Control.FOCUS_NONE
	research_btn.about_to_popup.connect(_fill_research)
	research_btn.get_popup().id_pressed.connect(_on_research)
	overview.ops_box.add_child(research_btn)
	auto_btn = Button.new()
	auto_btn.name = "AutoMaintenance"
	auto_btn.focus_mode = Control.FOCUS_NONE
	auto_btn.pressed.connect(func(): _field_switch("auto_maint"))
	overview.ops_box.add_child(auto_btn)
	field_gen_btn = Button.new()
	field_gen_btn.name = "FieldGeneration"
	field_gen_btn.focus_mode = Control.FOCUS_NONE
	field_gen_btn.pressed.connect(func(): _field_switch("paused"))
	overview.ops_box.add_child(field_gen_btn)
	exp_box = HFlowContainer.new()
	exp_box.name = "Expansions"
	overview.ops_box.add_child(exp_box)
	round_btn = Button.new()
	round_btn.name = "NewRound"
	round_btn.focus_mode = Control.FOCUS_NONE
	round_btn.pressed.connect(_open_new_round)
	overview.more_box.add_child(round_btn)
	# Status bar.
	var sb := PanelContainer.new()
	sb.name = "StatusBar"
	var sb_style := StyleBoxEmpty.new()
	sb_style.content_margin_left = 8
	sb_style.content_margin_right = 8
	sb.add_theme_stylebox_override("panel", sb_style)
	root.add_child(sb)
	var sh := HBoxContainer.new()
	sh.add_theme_constant_override("separation", 16)
	sb.add_child(sh)
	chain_status = _label(sh, "")
	chain_status.name = "ChainStatus"
	theme_status = _label(sh, "")
	theme_status.name = "ThemeStatus"
	hover_label = _label(sh, "")
	hover_label.name = "Hover"
	notice_label = _label(sh, "")
	notice_label.name = "Notice"
	notice_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	notice_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	notice_label.clip_text = true
	# The fixed status bar holds one whole line; the existing tooltip retains the full unchanged notice.
	notice_label.max_lines_visible = 1
	notice_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	notice_label.mouse_filter = Control.MOUSE_FILTER_PASS
	key_hint = _label(sh, KEY_HINT)
	key_hint.name = "KeyHint"
	key_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tutorial_btn = Button.new()
	tutorial_btn.name = "Tutorial"
	tutorial_btn.text = "教程"
	tutorial_btn.focus_mode = Control.FOCUS_NONE
	tutorial_btn.tooltip_text = "打开教程（快捷键 T）"
	tutorial_btn.pressed.connect(_open_tutorial)
	sh.add_child(tutorial_btn)
	help_btn = Button.new()
	help_btn.name = "Help"
	help_btn.text = "帮助"
	help_btn.focus_mode = Control.FOCUS_NONE
	help_btn.tooltip_text = "打开帮助（快捷键 F1，按当前位置选主题）；只读"
	help_btn.pressed.connect(func(): open_help())
	sh.add_child(help_btn)
	recovery_btn = Button.new()
	recovery_btn.name = "RecoveryHistory"
	recovery_btn.text = "离线结果"
	recovery_btn.focus_mode = Control.FOCUS_NONE
	recovery_btn.pressed.connect(_open_recovery_results)
	sh.add_child(recovery_btn)
	history_btn = Button.new()
	history_btn.name = "NotificationHistory"
	history_btn.text = "通知历史"
	history_btn.focus_mode = Control.FOCUS_NONE
	history_btn.pressed.connect(_open_history)
	sh.add_child(history_btn)
	# Below the other overlays: a catch-up result opened while the layout modal is up stays readable.
	layout_dlg = LayoutDialog.new()
	layout_dlg.name = "LayoutDialog"
	add_child(layout_dlg)
	layout_dlg.closed.connect(func():
		view.grab_focus()
		_refresh())
	dialog = ExpansionDialog.new()
	dialog.name = "ExpansionDialog"
	add_child(dialog)
	confirm = ConfirmDialog.new()
	confirm.name = "ConfirmDialog"
	add_child(confirm)
	# FT-10 T1b: drawn in the key priority of _top_modal (history below a recovery card opened over it).
	history = ConfirmDialog.new()
	history.name = "NotificationHistoryPanel"
	add_child(history)
	history.cancel_btn.hide()
	history.box.add_theme_stylebox_override("panel", _box(Color("#20262c")))
	history.confirmed.connect(func(_tag): history.close())
	history.closed.connect(func(): _focus_below(history, view.grab_focus))
	tutorial_panel = TutorialPanel.new()
	tutorial_panel.name = "TutorialPanel"
	add_child(tutorial_panel)
	tutorial_panel.avoid_left = nav_rail  # R9g14b8 (B2b): centred between the rail and the right column when it fits
	tutorial_panel.avoid_right = inspector
	tutorial_panel.avoid_top = map_tools  # R9g14b9 (R2): the box never cuts through the map title / tool row
	# R9g14b9 cont1 (R2): the whole map column (tool row + map + the docked first-run entry strip), not map_area — map_area
	# shrinks to 456 px at first run (1280@100) when the entry strip is docked under it, which made the box "not fit".
	tutorial_panel.place_area = map_stack
	tutorial_panel.avoid_bottom = get_node("Root/StatusBar")  # R9g14b10 (C1): 1280@125/150 free area ends 8 above it
	tutorial_panel.action_requested.connect(_tutorial_action)
	tutorial_panel.help_requested.connect(func(hid): open_help(hid))
	tutorial_panel.locate_requested.connect(_tutorial_locate)
	tutorial_panel.goal_tracked.connect(_on_goal_tracked)
	tutorial_panel.closed.connect(func():
		input.focus_lost()
		var src = _cover_focus.get(tutorial_panel)
		_focus_below(tutorial_panel, func(): (src if is_instance_valid(src) and _navigation_control(src) else view).grab_focus())
		_refresh_tutorial())
	recovery_results = RecoveryResults.new()
	recovery_results.name = "RecoveryResults"
	add_child(recovery_results)
	recovery_results.closed.connect(func(): _focus_below(recovery_results, func(): (layout_dlg.dview if layout_dlg.visible else view).grab_focus()))
	recovery_results.retry_requested.connect(_on_retry)
	recovery_results.repair_requested.connect(_on_recovery_repair)
	recovery_results.restart_requested.connect(_on_recovery_restart)
	recovery_results.locate_requested.connect(_on_recovery_locate)
	save_detail_tip = PanelContainer.new()
	save_detail_tip.name = "SaveDetailTip"
	save_detail_tip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	save_detail_tip.visible = false
	save_detail_tip.z_index = 100
	save_detail_tip.add_theme_stylebox_override("panel", R3.flat(R3.C_CARD, R3.C_CARD_EDGE_R9, ui_scale, 6, Vector4(10, 6, 10, 6), 1))
	save_detail_label = Label.new()
	save_detail_label.name = "SaveDetailText"
	save_detail_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	save_detail_label.add_theme_color_override("font_color", R3.C_TEXT)
	save_detail_label.add_theme_font_size_override("font_size", maxi(12, int(round(12.0 * ui_scale))))
	save_detail_tip.add_child(save_detail_label)
	add_child(save_detail_tip)
	if get_window() != null and not get_window().mouse_exited.is_connected(_hide_save_detail_tip):
		get_window().mouse_exited.connect(_hide_save_detail_tip)
	input = MapInput.new(self)
	view.input = input
	view.hover_changed.connect(func(_c):
		_status_kbd = false
		_refresh_status())
	view.pointer_pressed.connect(func():
		_status_kbd = false
		_refresh_status())
	# A3: a click on a fogged expansion cell opens its purchase dialog (same entry as 扩建 buttons).
	view.expansion_clicked.connect(_on_fog_click)
	view.badge_clicked.connect(_locate_and_select_device)
	view.obstacles_cleared.connect(_on_obstacles_cleared)
	menu.kind_chosen.connect(_on_kind)
	menu.locked_chosen.connect(_on_locked_kind)
	panel.research_requested.connect(func():
		var t: String = cat.kinds[locked_kind]["unlock"] if locked_kind != "" else ""
		_set_locked_kind("")
		_open_information("research")
		if information != null and information.visible and t != "":
			information.locate_tech(t))
	# R3 S1c: 结束建造（Esc） is always shown; while not building it collapses the column.
	menu.end_requested.connect(func():
		if building_kind() != "":
			input.end_build()
		set_build_open(false))
	panel.move_requested.connect(_on_move_btn)
	panel.clear_requested.connect(func(): h_select(0))
	dialog.confirmed.connect(_on_buy)
	# R3 S3 (EXP-01): 前往研究 opens the 研究 page on the missing technology.
	dialog.research_requested.connect(func(t: String):
		_open_information("research")
		if information != null and information.visible and t != "":
			information.locate_tech(t))
	dialog.closed.connect(func(): _focus_below(dialog, view.grab_focus))
	panel.repair_requested.connect(_on_repair)
	panel.cancel_repair_requested.connect(_open_cancel_repair)
	panel.gen_toggle_requested.connect(_on_gen_toggle)
	panel.upgrade_requested.connect(_open_upgrade)
	panel.locate_requested.connect(_locate_selected)
	panel.build_cancel_requested.connect(func():
		if input.st == input.MOVE_PREVIEW or input.st == input.KEY_MOVE:
			input.cancel()  # R3 S3: 取消 during a move = Esc
			_refresh()
		else:
			input.end_build())
	panel.detail_requested.connect(_open_device_detail)
	panel.risk_detail_requested.connect(func(full_text: String): _open_confirm({"tag": "risk_details", "text": full_text}))
	panel.build_confirm_requested.connect(_confirm_build)
	confirm.confirmed.connect(_on_confirm)
	confirm.closed.connect(func():
		var risk_detail: bool = confirm_args.get("tag", "") == "risk_details"
		confirm_args = {}
		_focus_below(confirm, func():
			if risk_detail and _navigation_control(panel.warn_link): panel.warn_link.grab_focus()
			else: view.grab_focus()))
	for layer in [dialog, confirm, history, tutorial_panel, recovery_results]:
		layer.visibility_changed.connect(_on_layer_shown.bind(layer))
	information=InformationShell.new()
	information.name="InformationPages"
	add_child(information)
	information.closed.connect(func():
		var source = _information_source()
		if source != null: source.grab_focus()
		else: view.grab_focus())
	help_panel = HelpPanel.new()
	help_panel.name = "HelpPanel"
	add_child(help_panel)
	help_panel.anchor_requested.connect(func(a): _help_locate(a))
	onboarding_guide = OnboardingGuide.new()
	onboarding_guide.skip_requested.connect(_skip_guide)
	onboarding_guide.finish_requested.connect(_finish_guide)
	onboarding_guide.open_tasks_requested.connect(_open_tutorial)
	onboarding_guide.open_help_requested.connect(func(): open_help())
	onboarding_guide.open_devices_requested.connect(func(dev_id: int):
		if onboarding_guide != null and onboarding_guide.active and onboarding_guide.step_id == "ACT4_FAREWELL":
			_finish_guide()
		if dev_id > 0:
			selected = dev_id
		_open_information("devices"))
	onboarding_guide.locate_device_requested.connect(_on_onboarding_locate_device)
	add_child(onboarding_guide)
	_guide_highlight = onboarding_guide
	var sync_og := func():
		if onboarding_guide != null:
			onboarding_guide.sync(self, _task_eval)
	for obs_layer in [information, information.confirmation, dialog, confirm, history, tutorial_panel, recovery_results, help_panel]:
		if obs_layer != null:
			obs_layer.visibility_changed.connect(sync_og)
	help_panel.seen_requested.connect(func(hid): _tutorial_action("seen_help", hid))
	help_panel.closed.connect(_help_returned)
	settings_panel = SettingsPanel.new()
	settings_panel.name = "SettingsPanel"
	add_child(settings_panel)
	settings_panel.scale_requested.connect(_on_settings_scale)
	settings_panel.theme_requested.connect(_on_settings_theme)
	settings_panel.defaults_requested.connect(_on_settings_defaults)
	settings_panel.reset_save_requested.connect(_on_settings_reset_save)
	settings_panel.closed.connect(_settings_returned)
	settings_panel.visibility_changed.connect(_on_layer_shown.bind(settings_panel))
	settings_panel.visibility_changed.connect(func():
		if onboarding_guide != null:
			onboarding_guide.sync(self, _task_eval))


func _tool_btn(n: String, t: String, tip: String, cb: Callable) -> Button:
	var b := Button.new()
	b.name = n
	b.text = t
	b.tooltip_text = tip
	b.set_meta("tip_base", tip)
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(cb)
	map_tools.add_child(b)
	return b


# ------------------------------------------------------------------ UI-LAYOUT-A workbench


## Open / collapse the build column (collapsed by default). Collapsing ends a running build.
func set_build_open(v: bool) -> void:
	if v and (not navigation_pages.has("build") or (session != null and not session.world.is_empty() and not World.field_rec(session.world, "F01").get("enabled", false))):
		notice = "请先点击左侧「区域」免费解锁并进入首个场地 F01，再开始建造。"
		_refresh_status()
		return
	build_open = v
	if not v:
		locked_kind = ""
		menu.locked_open = ""
	if not v and input != null and building_kind() != "":
		input.end_build()
	_refresh()


## Inspector shows the selection panel (a device selected, building or moving) instead of 本场概览.
func inspector_detail() -> bool:
	if input == null:
		return false
	var st: int = input.st
	if st == input.PAN:
		st = input.pan_back
	# Issue #27 (V0.1.2): selecting an existing building opens the floating near-device DevicePopup
	# so the right column always keeps 本场概览 (overview) visible and live.
	return locked_kind != "" or st in [input.BUILD, input.MOVE_PREVIEW, input.KEY_MOVE]


## Column widths of the current window / scale / state from LayoutSpec (README table x s, D6).
## R9g-2 (R9d4 §1): 1280-class window at UI 125 / 150 -> that percent (explicit high-zoom layout), else 0.
func _hz_now() -> int:
	var vp: Vector2 = size if size.x > 0 else get_viewport_rect().size
	return ui_pct if ui_pct > 100 and LayoutSpec.size_class(vp) == "narrow" else 0


func _relayout() -> void:
	if body == null:
		return
	if _hz_now() != _hz_applied:
		if _hz_applied > 0:
			_unhz_shell()
		set_ui_scale(ui_pct / 100.0)  # re-skins every part for the new layout class, then lays out again
		return
	var has_world: bool = session != null and not session.world.is_empty()
	var vp: Vector2 = size if size.x > 0 else get_viewport_rect().size
	var detail := inspector_detail()
	var state := {"build": build_open or building_kind() != "", "selected": detail, "has_world": has_world}
	var r: Dictionary = LayoutSpec.rects(vp, ui_scale, state)
	var m: Dictionary = LayoutSpec.metrics(vp, ui_scale)
	get_node("Root/TopBar").custom_minimum_size.y = m["top"]
	# A2: at 1280 x 150 % the full top bar (brand, chips, save, 设置…) was wider than the window and wrapped
	# to two rows. Compact = no brand, icon-only 设置 (tooltip kept) and half the item spacing: one row.
	var compact: bool = LayoutSpec.size_class(vp) == "narrow" and ui_scale >= 1.5
	top_title.visible = not compact
	top_sub.visible = not compact
	brand_box.visible = not compact
	theme_status.visible = not (LayoutSpec.size_class(vp) == "narrow" and ui_pct >= 125)
	fit_btn.text = "全场" if compact or (state["build"] and LayoutSpec.size_class(vp) == "narrow" and ui_scale > 1.0) else "场地总览"
	get_node("Root/TopBar/TopRow").add_theme_constant_override("h_separation", 8 if compact else roundi(12 * ui_scale))
	get_node("Root/StatusBar").custom_minimum_size.y = m["status"]
	nav_rail.visible = has_world
	nav_build_btn.visible = navigation_pages.has("build")
	for page in information_buttons:
		information_buttons[page].visible = navigation_pages.has(page)
	nav_rail.custom_minimum_size.x = m["nav"]
	var item_h: float = nav_build_btn.get_combined_minimum_size().y
	var rail_items := navigation_pages.size() + 2
	var rail_need: float = rail_items * item_h + (rail_items - 1) * 6 + 16 * ui_scale
	for b in [rail_tutorial_btn, rail_settings_btn]:
		b.visible = has_world and rail_need <= r["nav"].size.y
	nav_rail.size_flags_horizontal = Control.SIZE_FILL
	menu.visible = has_world and state["build"]
	menu.spec_width = m["build"]
	menu.custom_minimum_size.x = m["build"]
	# R9c (R9d3 §1.2): on the map page 建造 shows its gold active state (the build column toggles separately).
	nav_build_btn.set_pressed_no_signal(menu.visible or information == null or not information.visible)
	inspector.visible = has_world
	inspector.custom_minimum_size.x = r["inspector"].size.x
	overview.visible = not detail
	panel.visible = detail
	inspector_footer.visible = has_world and not detail
	footer_sep.visible = inspector_footer.visible
	inspector_foot.visible = inspector_footer.visible
	var mg: int = r["margin"]
	for side in ["left", "top", "right", "bottom"]:
		map_hud.add_theme_constant_override("margin_" + side, 14 if side == "left" else (12 if side == "bottom" else mg))
	view.fit_margin = mg
	var map_w: float = r["map"].size.x - 2 * mg
	goal_label.custom_minimum_size.x = minf(roundi(220 * ui_scale), map_w * 0.4)
	goal_label.add_theme_font_size_override("font_size", roundi(13 * ui_scale))
	toast_stack.custom_minimum_size.x = minf(roundi(300 * ui_scale), map_w * 0.5)
	tutorial_card_label.custom_minimum_size.x = 0
	tutorial_card_title.custom_minimum_size.x = 0
	tutorial_card_title.add_theme_font_size_override("font_size", roundi(14 * ui_scale))
	# R9g-2 (R9d4 §1.1): the land note moves into the tool bar's second line at 125 / 150 % and while building.
	var two_line: bool = _hz_applied > 0 or state["build"] or _land_chip_obstructs_g1()
	land_line.visible = two_line and has_world
	land_chip.visible = not two_line
	if _hz_applied > 0:
		_apply_hz_shell()
	_fit_field_tabs()
	_position_device_popup()


## R9g-2 (R9d4 §1.1 / §1.3 / §4): the 1280 x 125 / 150 shell — top bar 56 (40 high blocks at y8: time 220 / 244,
## coins 104 / 120, research 128 / 144, 12 apart; brand 160 kept), nav items 56 high (icon 28, label 14 / 16),
## tool bar 52 (buttons 30 / 72 / 30 / 58 x 36, 8 apart; left info 24 + 20), right column content 10 from each
## side with the fixed actions y644 / h36 and 8 to the bottom, the A-05 strip in two columns.
func _apply_hz_shell() -> void:
	var big := _hz_applied == 150
	brand_box.visible = true
	top_title.visible = true
	top_sub.visible = true
	brand_box.custom_minimum_size.x = 160
	# R9g14 (C2-SHELL-125-Y, R9d4 §1.1 y8): the 125 brand is 45 high, so the centred 40-high blocks landed
	# on y7.5 -> 7; an even 48 floor puts them on y8 (150 is already 50 high, unchanged).
	brand_box.custom_minimum_size.y = 48
	get_node("Root/TopBar/TopRow").add_theme_constant_override("h_separation", 12)
	operating_time.custom_minimum_size = Vector2(244 if big else 220, 40)
	top_coins.custom_minimum_size = Vector2(120 if big else 104, 40)
	top_rp.custom_minimum_size = Vector2(144 if big else 128, 40)
	for b in [nav_build_btn, rail_tutorial_btn, rail_settings_btn] + information_buttons.values():
		b.custom_minimum_size.y = 56
		b.add_theme_font_size_override("font_size", 16 if big else 14)
		b.add_theme_constant_override("icon_max_width", 28)
		# R9g14b6: the Source Han Sans line box is 1–2 px taller than the old default face's; seven rail items
		# then made the body 4 px taller than the window at 1280 x 150. Tighter line box (−1 above),
		# glyph size unchanged (R9b LAY-01 rule).
		b.add_theme_font_override("font", _rail_font())
	map_tools.custom_minimum_size.y = 52
	var widths := {zoom_out_btn: 30, fit_btn: 72, zoom_in_btn: 30, layout_btn: 58}
	for b in widths:
		b.custom_minimum_size = Vector2(widths[b], 36)
		b.add_theme_font_size_override("font_size", 14)
	fit_btn.text = "场地总览"
	# Status bar 32 (R9d4 §1.1): the notice is one secondary line (14 / 16); the rest stays on hover / in history.
	notice_label.max_lines_visible = 1
	notice_label.add_theme_font_size_override("font_size", 16 if big else 14)
	tool_info_row.custom_minimum_size.y = 24
	land_line.custom_minimum_size.y = 20
	R3.muted(land_line, 1.0, 12)
	land_line.add_theme_color_override("font_color", Color("#EDF5DD"))
	for c in [panel, overview, inspector_foot]:
		var sb: StyleBox = c.get_theme_stylebox("panel").duplicate()
		sb.content_margin_left = 10
		sb.content_margin_right = 10
		if c != inspector_foot:
			sb.content_margin_top = 12
		if c != overview:
			sb.content_margin_bottom = 8
		c.add_theme_stylebox_override("panel", sb)
	# 4px separator + 4px gap + 36px actions + 8px bottom = 52; overview ends at y636.
	var foot_rule := StyleBoxLine.new()
	foot_rule.color = Color("#344C56")
	foot_rule.thickness = 1
	footer_sep.add_theme_stylebox_override("separator", foot_rule)
	footer_sep.add_theme_constant_override("separation", 4)
	(inspector_foot.get_child(0) as VBoxContainer).add_theme_constant_override("separation", 4)
	inspector_footer.custom_minimum_size.y = 36
	for b in [footer_left_btn, footer_right_btn]:
		b.custom_minimum_size.y = 36
		b.add_theme_font_size_override("font_size", 18 if big else 16)
		R3.pad_y(b, 2)
	# A-05 strip: 116 high, padding 12; text column (title 26, body 24, note 24) and a 248 px button column
	# (查看入门教程 168 x 36, 跳过 72 x 36, 8 apart, y68).
	tutorial_card.custom_minimum_size.y = 116
	var strip: StyleBox = tutorial_card.get_theme_stylebox("panel").duplicate()
	strip.content_margin_left = 12
	strip.content_margin_right = 12
	strip.content_margin_top = 8
	strip.content_margin_bottom = 12
	tutorial_card.add_theme_stylebox_override("panel", strip)
	tutorial_card_title.add_theme_font_size_override("font_size", 18 if big else 16)
	tutorial_card_title.custom_minimum_size.y = 26
	tutorial_card_label.add_theme_font_size_override("font_size", 18 if big else 16)
	tutorial_card_note.add_theme_font_size_override("font_size", 16 if big else 14)
	var tcv: VBoxContainer = tutorial_card_title.get_parent()
	if tutorial_btns.get_parent() == tcv:
		var th := HBoxContainer.new()
		th.name = "TutorialTwoCol"
		th.add_theme_constant_override("separation", 24)
		tutorial_card.remove_child(tcv)
		tutorial_card.add_child(th)
		th.add_child(tcv)
		tcv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tcv.remove_child(tutorial_btns)
		var col := VBoxContainer.new()
		col.name = "TutorialButtonCol"
		col.custom_minimum_size.x = 248
		col.alignment = BoxContainer.ALIGNMENT_END
		th.add_child(col)
		col.add_child(tutorial_btns)
		tutorial_btns.alignment = BoxContainer.ALIGNMENT_END
	for b in tutorial_btns.get_children():
		R3.pad_y(b, 2)
		b.add_theme_font_override("font", R3.tight(get_theme_default_font(), 18 if big else 16))
		b.custom_minimum_size = Vector2(168 if b.name == "TutorialStart" else 72, 36)
		b.add_theme_font_size_override("font_size", 18 if big else 16)


## R9g14b6: the 1280 x 125 / 150 rail caption face — the bundled regular face, line box −1 px above (each rail
## item measured 82 px against 80 with the old face; −1 above brings it back to 80).
func _rail_font() -> Font:
	return R3.trimmed(1, 0)


## Leaving the high-zoom layout in the same session (window class or percent changed): undo what the skin
## pass does not reset by itself.
func _unhz_shell() -> void:
	footer_sep.remove_theme_stylebox_override("separator")
	footer_sep.remove_theme_constant_override("separation")
	notice_label.max_lines_visible = 1
	notice_label.remove_theme_font_size_override("font_size")
	for b in [nav_build_btn, rail_tutorial_btn, rail_settings_btn] + information_buttons.values():
		b.custom_minimum_size.y = 0
		b.remove_theme_font_size_override("font_size")
		b.remove_theme_constant_override("icon_max_width")
		b.remove_theme_font_override("font")  # R9g14b6
	var col: Node = tutorial_btns.get_parent()
	if col != null and col.name == "TutorialButtonCol":
		var th: Node = col.get_parent()
		var tcv: VBoxContainer = tutorial_card_title.get_parent()
		col.remove_child(tutorial_btns)
		tcv.add_child(tutorial_btns)
		tutorial_btns.alignment = BoxContainer.ALIGNMENT_BEGIN
		th.remove_child(tcv)
		tutorial_card.remove_child(th)
		th.queue_free()
		tutorial_card.add_child(tcv)
	for b in tutorial_btns.get_children():
		b.custom_minimum_size = Vector2.ZERO


func _zoom_btn(dir: int) -> void:
	if view.basis == null:
		return
	view.zoom_step(Vector2(view.map_rect().get_center()), dir)
	_refresh_zoom()


## R3 S3 map chips. Land: zone-0 bounding box (when it is a full rectangle) and cells from World.land
## (content geometry, not the art). Remote: shown only zoomed far out (status dots instead of art).
func _refresh_map_chips() -> void:
	if land_chip == null or session == null or session.world.is_empty() or cat == null:
		return
	var w: Dictionary = session.world
	var cells: int = World.land_cells(cat, w, fid)
	var bought: Array = World.field_rec(w, fid)["expansions_bought"]
	if not World.field_rec(w, fid)["enabled"]:
		land_chip.text = "区域未解锁"
	elif bought.is_empty():
		var rows: Array = cat.fields[fid]["rows"]
		var lo := Vector2i(999, 999)
		var hi := Vector2i(-1, -1)
		var n := 0
		for y in rows.size():
			for x in String(rows[y]).length():
				if String(rows[y])[x] == "0":
					n += 1
					lo = Vector2i(mini(lo.x, x), mini(lo.y, y))
					hi = Vector2i(maxi(hi.x, x), maxi(hi.y, y))
		var bw := hi.x - lo.x + 1
		var bh := hi.y - lo.y + 1
		land_chip.text = ("已购 %d×%d · %d 格" % [bw, bh, cells]) if n == bw * bh else ("已购 %d 格" % cells)
	else:
		land_chip.text = "已购 %d 格" % cells
	# R9c (R9d3 §1.4): the land note always says the outer ring is permanent terrain.
	land_chip.text += " · 外围为永久地貌"
	if land_line != null:
		land_line.text = land_chip.text
		# Preserve the normal bottom-left note; a real main-base or hover-text collision uses the
		# existing toolbar line. This consumer never moves the map, device, or hit region.
		var two_line: bool = _hz_applied > 0 or build_open or building_kind() != "" or _land_chip_obstructs_g1()
		land_line.visible = two_line
		land_chip.visible = not two_line
	var far: bool = view.basis != null and view.basis.cell_size().x < overlay.DOT_MIN_CELL * ui_scale
	var mine: Array = w["devices"].filter(func(d): return d["field"] == fid)
	remote_chip.visible = far and not mine.is_empty()
	if remote_chip.visible:
		var gens := 0
		var nets := 0
		for d in mine:
			match cat.kinds[d["kind"]]["role"]:
				"generator": gens += 1
				"network": nets += 1
		var ps: Dictionary = overview.data.get("path_summary", {"text": ""})
		remote_chip.text = "%d 台设备 · %d 发电 · %d 电网 · %s" % [mine.size(), gens, nets, "全链已接通" if ps.get("tone", "") == "ok" else ps.get("text", "")]


## Evaluate the note's normal anchor even while hidden, so avoiding an overlap cannot oscillate.
func _land_chip_obstructs_g1() -> bool:
	if ui_pct != 100 or view == null or view.basis == null or view.world.is_empty() or land_chip == null:
		return false
	var chip_size: Vector2 = land_chip.get_combined_minimum_size()
	var note := Rect2(map_area.global_position + Vector2(14, map_area.size.y - 12 - chip_size.y), chip_size)
	var hovered := World.device(view.world, view.hover_device())
	if hovered.get("kind", "") == "G1":
		var text_rect: Rect2 = view.hover_text_rect()
		text_rect.position += view.global_position
		if text_rect.has_area() and note.intersects(text_rect):
			return true
	for d in view.world["devices"]:
		if d["field"] == fid and d["kind"] == "G1":
			var base: Rect2 = view.g1_frame_rect(d["x"], d["y"], d["rot"])
			base.position += view.global_position
			if note.intersects(base):
				return true
	return false


func _refresh_zoom() -> void:
	if view.basis == null:
		zoom_label.text = ""
		return
	var z: int = view.basis.zoom_pct()
	zoom_label.text = view.initial_fit_note if view.initial_fit_note != "" else "%d%%" % z
	# R9c (R9d3 §1.2): the real map percent in the tool bar's left info (adapted F05 / F06: the approved label).
	zoom_label.visible = true
	for b in [zoom_out_btn, zoom_in_btn, fit_btn]:
		b.tooltip_text = "%s（当前 %d%%）" % [b.get_meta("tip_base", ""), z]
	_refresh_map_chips()
	_position_device_popup()
	zoom_out_btn.disabled = view.basis.next_zi(-1) == view.basis.zi
	zoom_in_btn.disabled = view.basis.next_zi(1) == view.basis.zi


## Field tabs: one per enabled field (the current one pressed); switching keeps each field's view.
func _refresh_field_tabs() -> void:
	var w: Dictionary = session.world
	var on: PackedStringArray = []
	for f in cat.field_order:
		if World.field_rec(w, f)["enabled"]:
			on.append(f)
	var key := fid + "|" + ",".join(on)
	if key == _tabs_key:
		return
	_tabs_key = key
	for c in field_tabs.get_children():
		field_tabs.remove_child(c)
		c.queue_free()
	# R3 S1d: one enabled field = a plain title (A-01); two or more = the switching tabs.
	field_title = null
	if on.size() == 1:
		field_title = Label.new()
		field_title.name = "FieldTitle"
		field_title.text = "%s %s" % [on[0], cat.fields[on[0]]["name"]]
		field_title.add_theme_font_override("font", R3.bold(get_theme_default_font()))
		field_title.add_theme_font_size_override("font_size", roundi(14 * ui_scale))
		field_title.add_theme_color_override("font_color", R3.C_TEXT)
		field_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		field_tabs.add_child(field_title)
		return
	for f in on:
		var b := Button.new()
		b.name = "Field_" + f
		b.text = "%s %s" % [f, cat.fields[f]["name"]]
		b.toggle_mode = true
		b.button_pressed = f == fid
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(_switch_field.bind(f))
		field_tabs.add_child(b)
		UIArt.selected(b, f == fid, ui_scale)
	_fit_field_tabs()


## R9b (A2-P1-01): the longest tab wording that fits the tab box whole: every tab "F0x 名称" → the current tab
## full, the others "F0x" → all "F0x". Never a clipped label; the full "F0x 名称" is every tab's tooltip. The box
## scrolls (keyboard / wheel) only if even the codes do not fit.
func _fit_field_tabs() -> void:
	if field_tabs == null or field_tabs_box == null:
		return
	# The single-field label also participates in the compact 24px row. Keep glyph size,
	# removing only excess font line-box spacing, as for the multi-field buttons below.
	if is_instance_valid(field_title) and field_title.get_parent() == field_tabs:
		var title_key := "%d/%d" % [ui_pct, _hz_applied]
		if field_title.get_meta("compact_title_skin", "") != title_key:
			field_title.set_meta("compact_title_skin", title_key)
			var fs := roundi(14 * ui_scale)
			var font: Font = R3.bold(get_theme_default_font())
			field_title.add_theme_font_size_override("font_size", fs)
			field_title.add_theme_font_override("font", R3.tight(font, fs) if _hz_applied > 0 else font)
	var tabs: Array = field_tabs.get_children().filter(func(c): return c is Button)
	if tabs.is_empty():
		return
	# R9d4: the high-zoom toolbar's first line is 24px. Preserve button glyph size;
	# ordinary button padding must not expand this line to 42px and the toolbar to 62px.
	for b in tabs:
		var skin_key := "%d/%d/%s" % [ui_pct, _hz_applied, b.button_pressed]
		if b.get_meta("compact_tab_skin", "") == skin_key:
			continue
		b.set_meta("compact_tab_skin", skin_key)
		for slot in ["normal", "hover", "pressed", "hover_pressed", "focus", "disabled"]:
			b.remove_theme_stylebox_override(slot)
		UIArt.selected(b, b.button_pressed, ui_scale)
		b.remove_theme_font_override("font")
		b.remove_theme_font_size_override("font_size")
		b.custom_minimum_size.y = 0
		if _hz_applied > 0:
			var fs := 18 if _hz_applied == 150 else 16
			b.add_theme_font_size_override("font_size", fs)
			b.add_theme_font_override("font", R3.tight(get_theme_default_font(), fs))
			b.custom_minimum_size.y = 24
			for slot in ["normal", "hover", "pressed", "hover_pressed", "focus", "disabled"]:
				var sb: StyleBox = b.get_theme_stylebox(slot).duplicate()
				sb.content_margin_top = 0
				sb.content_margin_bottom = 0
				b.add_theme_stylebox_override(slot, sb)
	var avail: float = field_tabs_box.size.x
	var sep: float = field_tabs.get_theme_constant("separation")
	var pick := 2
	for level in 3:
		var total := 0.0
		for b in tabs:
			var f: String = String(b.name).trim_prefix("Field_")
			var t := _field_tab_text(f, level)
			var font: Font = b.get_theme_font("font")
			var fs: int = b.get_theme_font_size("font_size")
			var sb: StyleBox = b.get_theme_stylebox("normal")
			total += font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + (sb.get_minimum_size().x if sb != null else 16.0) + 2.0
		total += sep * (tabs.size() - 1)
		if total <= avail or level == 2:
			pick = level
			break
	field_tab_level = pick
	for b in tabs:
		var f: String = String(b.name).trim_prefix("Field_")
		b.text = _field_tab_text(f, pick)
		b.tooltip_text = "%s %s" % [f, cat.fields[f]["name"]]


func _field_tab_text(f: String, level: int) -> String:
	if level == 0 or (level == 1 and f == fid):
		return "%s %s" % [f, cat.fields[f]["name"]]
	return f


func _switch_field(f: String) -> void:
	if f == fid:
		_tabs_key = ""
		_refresh()
		return
	if building_kind() != "":
		input.end_build()
	information.host = self
	information._set_map_field(f)
	_tabs_key = ""
	_refresh()


## 本场目标: the recommended tutorial step's goal, else the chain state of this field.
func _goal_text(miss: Array) -> String:
	var cur = _task_eval.get("current_step")
	if cur != null:
		return "新手引导 · 第 %d/%d 步：%s\n%s" % [cur["step"], TaskSystem.MAIN_TASKS.size(), cur["title"], cur["guide"]]
	var v: Dictionary = session.tutorial_view()
	if v["ok"] and v["recommended"] != null and TutorialPanel.GOALS.has(v["recommended"]):
		return "本场目标 · %s\n%s" % [completion_name(v["recommended"]), TutorialPanel.GOALS[v["recommended"]]]
	if not miss.is_empty():
		return "本场目标 · 接通全链\n缺少：" + "、".join(PackedStringArray(miss))
	return "本场目标 · 全链已接通\n扩建、研究和升级可以提高收益"


## Plan §4.2: in the build / selected state the tutorial card and the toasts are hidden, not
## dismissed (only their own ×, 知道了 or 跳过 dismiss them); they come back when the state ends.
func _refresh_hud_cards() -> void:
	var calm: bool = not inspector_detail()
	var cur = _task_eval.get("current_step")
	if cur != null:
		tutorial_card_title.text = "新手引导 · 第 %d/4 步：%s" % [cur["step"], cur["title"]]
		tutorial_card_label.text = cur["guide"]
		tutorial_card_note.text = "完成奖励：%s（可随时自由操作或跳过）" % TaskSystem.reward_text(cur)
	tutorial_card.visible = false
	offline_toast_label.text = _offline_toast_text
	# R9g-2 (R9d4 §1.3, A3a A-01): no notice card floats over the map (it covered the land / devices, and a docked
	# strip shrank the map below the initial land). The existing 通知 entry shows the unread state instead; the
	# completion text and the offline result keep their data, history (通知历史) and the 离线结果 entry.
	completion_bar.visible = false
	offline_toast.visible = false
	_refresh_unread()
	var has_world: bool = session != null and not session.world.is_empty()
	# R3 S1b: the main screen shows no 本场目标 card (not in the R3 mockups); its text is still
	# computed (tutorial panel / tests) but the card stays hidden.
	goal_card.visible = false and has_world


static func _label(parent: Node, t: String) -> Label:
	var l := Label.new()
	l.text = t
	parent.add_child(l)
	return l


static func _box(c: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = c
	s.content_margin_left = 8
	s.content_margin_right = 8
	s.content_margin_top = 4
	s.content_margin_bottom = 4
	return s


# ------------------------------------------------------------------ session -> view


func _on_session() -> void:
	if session.last_step.get("t",-1) != last_recovery_notice_t:
		var r: Dictionary = session.last_step
		if r.get("first_aid",0) > 0:
			notice = "本轮一次救助：为 #%d 补维修差额 %s 金币并立即付费开修，余额为0；再次无力恢复将结束本轮" % [r["aid_device"],Feedback.amount(r["aid_grant_uC"],6)]
		elif not r.get("auto_repairs",[]).is_empty():
			notice = "自动维护已付费开始：" + str(r["auto_repairs"]) + "；正常维修5秒，不清热，可选中查看"
		if r.get("bankrupt",0) > 0: notice = "本轮再次因正常耗尽无力恢复，已破产；经营停止，请确认开始新一轮"
		last_recovery_notice_t = r.get("t",-1)
	_check_device_alerts()
	if session.cat != null and not _view_ready:
		_view_ready = true
		cat = session.cat
		view.setup(cat, fid)
		menu.setup(cat)
		menu.eco = session.eco
		tutorial_panel.setup(cat, COMPLETION_NAMES)
		help_panel.setup(cat)
		_build_exp_buttons()
	if not session.world.is_empty():
		view.set_world(session.world)
		if selected != 0 and World.device(session.world, selected).is_empty():
			h_select(0)
	_sync_build_recovery()
	_refresh()


## Recovery may temporarily disable editing without cancelling the user's BUILD choice (FT-03).
## Only UI intent survives; clicks are neither submitted nor saved for later execution.
func _sync_build_recovery() -> void:
	if input == null:
		return
	var context := [session.get_instance_id(), session.root, fid, session.world.get("round_index", -1)]
	if input.build_paused and context != _build_recovery_context:
		input.end_build()
	if session.state == "recovering":
		if building_kind() != "" and not input.build_paused:
			_build_recovery_context = context
			input.pause_build()
		input.focus_lost()
	elif session.state == "ready":
		if input.build_paused:
			if _top_modal() == null and not session.lock_conflict:
				input.resume_build()
			else:
				input.end_build()
		_build_recovery_context.clear()
	else:
		if building_kind() != "":
			input.end_build()
		_build_recovery_context.clear()
		input.focus_lost()


func _build_exp_buttons() -> void:
	for c in exp_box.get_children():
		exp_box.remove_child(c)
		c.queue_free()
	for eid in cat.fields[fid]["expansions"]:
		var b := Button.new()
		b.name = "Exp_" + eid
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(_open_expansion.bind(eid))
		exp_box.add_child(b)


## Session.observation_view(fid, 0) for the income card, re-read only when a publication, the world
## second, the field or the state moved (the DTO is a copy; nothing is consumed).
func income_view() -> Dictionary:
	if session == null or session.world.is_empty():
		return {}
	if not session.has_method("observation_view"):
		return {}
	var obs = session.get("observations")
	var key := [obs.publication_id if obs != null else -1, session.world["t"], fid, session.state]
	if key != _income_key:
		_income_key = key
		_income_view = session.observation_view(fid, 0)
	return _income_view


## Next expansion of this field not bought yet ("" when all are bought).
func _next_expansion() -> String:
	var bought: Array = World.field_rec(session.world, fid)["expansions_bought"]
	for eid in cat.fields[fid]["expansions"]:
		if not eid in bought:
			return eid
	return ""


func _refresh_footer() -> void:
	var over: bool = session.state == "bankrupt"
	footer_left_btn.text = "查看帮助" if over else "查看运营"
	footer_left_btn.tooltip_text = "打开帮助" if over else "打开运营页"
	footer_left_btn.visible = over or navigation_pages.has("operations")
	footer_left_btn.disabled = false
	if over:
		footer_right_btn.visible = true
		footer_right_btn.text = "开始新一轮…"
		footer_right_btn.tooltip_text = "确认后开始新一轮（会先说明清除与保留项）"
		footer_right_btn.disabled = round_btn.disabled
		return
	var eid := _next_expansion()
	footer_right_btn.text = "扩建土地" if eid != "" else "已全部扩建"
	footer_right_btn.tooltip_text = ("查看下一块扩建土地 %s（确认框显示费用和前置）" % eid) if eid != "" else "本场扩建土地已全部购买"
	footer_right_btn.visible = navigation_pages.has("build")
	footer_right_btn.disabled = eid == "" or not editable()


func _footer_left() -> void:
	if session == null or session.world.is_empty():
		return
	if session.state == "bankrupt":
		open_help()
	else:
		_open_information("operations")


func _footer_right() -> void:
	if session == null or session.world.is_empty():
		return
	if session.state == "bankrupt":
		_open_new_round()
		return
	var eid := _next_expansion()
	if eid != "":
		_open_expansion(eid)


func editable() -> bool:
	return session != null and session.state == "ready"


func building_kind() -> String:
	if input.st == input.BUILD or (input.st == input.PAN and input.pan_back == input.BUILD):
		return input.build_kind
	return ""


func _refresh() -> void:
	if session == null:
		return
	var st: String = session.state
	var has_world: bool = not session.world.is_empty()
	_update_navigation()
	_task_eval = TaskSystem.evaluate(cat, session.world, navigation_state) if has_world else {}
	view.build_mode = building_kind() != ""
	view.build_kind = building_kind()
	view.build_rot = input.rot
	view.queue_redraw()
	map_tools.visible = has_world
	map_area.visible = has_world
	blocked_box.visible = not has_world
	_refresh_halt_bar()
	ro_bar.visible = st == "readonly" or (st == "blocked" and session.lock_conflict)
	bankrupt_bar.visible = st == "bankrupt" and has_world
	# The product cannot tell a live window from a lock left by a crash (no staleness check), so one
	# honest text covers both (STATE-READONLY + STATE-STALE-LOCK); the session's own message is the tooltip.
	ro_title.text = RO_LOCK_TITLE if session.lock_conflict else "存档仅可浏览"
	ro_label.text = RO_LOCK_TEXT if session.lock_conflict else session.message
	ro_label.tooltip_text = session.message
	ro_label.mouse_filter = Control.MOUSE_FILTER_PASS
	takeover_btn.visible = session.lock_conflict
	blocked_label.text = "无法进入游戏：%s" % session.message
	if not session.notes.is_empty():
		blocked_label.text += "\n" + "\n".join(PackedStringArray(session.notes))
	var mismatch: bool = st == "blocked" and session.message == BLOCKED_MISMATCH and not session.lock_conflict
	blocked_kicker.visible = mismatch
	blocked_body.visible = mismatch
	blocked_retry.visible = st == "halted"
	# FIRST-RUN-HOTFIX: the archive-and-new-run entry on the blocked screen. Kept off while another
	# window holds the write lock (ro_bar shows 接管 there; renaming the dir out from under it would
	# disturb the other window).
	blocked_new_run.visible = st == "blocked" and not session.lock_conflict
	blocked_note.visible = blocked_new_run.visible
	for chip in [operating_time, top_coins, top_rp]:
		chip.visible = has_world
	_refresh_save()
	recovery_btn.disabled = recovery_records.is_empty()
	recovery_btn.visible = not recovery_records.is_empty()
	# Opens in every state with a world: outside READY it is a read-only view of the draft.
	layout_btn.visible = has_world and navigation_pages.has("build")
	layout_btn.disabled = not has_world
	history_btn.visible = has_world
	tutorial_btn.visible = has_world
	operating_feedback.visible = has_world
	round_btn.visible = has_world
	_relayout()
	if has_world:
		var w: Dictionary = session.world
		var fr := World.field_rec(w,fid)
		auto_btn.text = "自动维护：" + ("开（点击关闭）" if fr["auto_maint"] else "关（点击开启）")
		auto_btn.disabled = not editable() or not ("T2-01" in w["researched"])
		auto_btn.tooltip_text = "需T2-01；只自动付费修正常耗尽，不修热坏、不清热；取消后该机暂停"
		field_gen_btn.text = "恢复本场发电" if fr["paused"] else "暂停本场发电"
		field_gen_btn.disabled = not editable()
		field_gen_btn.tooltip_text = "只暂停发电；储能交付、科研、散热与已付维修继续，残热仍会损耗"
		var step: Dictionary = session.last_step
		var perf := Feedback.field(step,fid) if step.get("t",-2)+1 == w["t"] else {}
		# Current operating clock follows the published world, as do the OPS market rows.
		# Settled performance retains its own labelled step/interval below.
		operating_time.text = R3.clock_text(session.eco, w["t"])
		operating_feedback.text = Feedback.summary(perf,step["t"]) if not perf.is_empty() else "本场实绩：暂无当前状态下的已结算秒，下一经营秒更新"
		# UI-IMPL-R3 S1: coin icon + grouped number, no "C" suffix; RP as 研究点.
		top_coins.text = IncomeSummary.coins_int(Dec.coins_floor_C(World.coins_uC(w)))
		top_coins.tooltip_text = "金币余额（钱包），不是收入"
		top_coins.mouse_filter = Control.MOUSE_FILTER_PASS
		top_rp.text = "%s 研究点" % IncomeSummary.coins_int(Dec.parse(w["rp_uRP"])["v"] / 1000000)
		# R3 S2 (STATE-BANKRUPT): the ended round names field and round; otherwise the field name.
		top_land.text = ("%s · 第 %d 轮" % [fid, int(w.get("round_index", 1))]) if st == "bankrupt" else cat.fields[fid]["name"]
		top_land.tooltip_text = "%s · 可建 %d 格" % [fid, World.land_cells(cat, w, fid)]
		top_land.mouse_filter = Control.MOUSE_FILTER_PASS
		top_tech.text = "已研究 " + " ".join(PackedStringArray(w["researched"]))
		var pr: String = World.field_rec(w, fid)["priority"]
		prio_btn.text = "科研优先（改为售电）" if pr == "research" else "售电优先（改为科研）"
		prio_btn.disabled = not editable()
		research_btn.visible = navigation_pages.has("research")
		for control in [field_gen_btn, prio_btn, auto_btn]:
			control.visible = navigation_pages.has("operations")
		research_btn.disabled = not editable()
		var bought: Array = World.field_rec(w, fid)["expansions_bought"]
		for b in exp_box.get_children():
			var eid: String = String(b.name).substr(4)
			if eid in bought:
				b.text = "%s 已购" % eid.get_slice("-", 1)
				b.disabled = true
			else:
				b.text = "扩建 %s（%d 金币）" % [eid.get_slice("-", 1), cat.expansions[eid]["cost_C"]]
				b.disabled = not editable()
		menu.refresh(w, editable(), building_kind())
		_refresh_field_tabs()
		var hist: Dictionary = session.saved_history()
		overview.refresh(cat, session.eco, w, fid, hist, income_view(), st)
		goal_label.text = _goal_text(overview.data["missing"])
		var ps: Dictionary = overview.data["path_summary"]
		chain_status.text = ps["text"]
		chain_status.add_theme_color_override("font_color", R3.TONE_TEXT[ps["tone"]])
		chain_status.tooltip_text = "供电路径：" + "；".join(PackedStringArray(overview.data["path"].map(func(e): return e["tip"])))
		chain_status.mouse_filter = Control.MOUSE_FILTER_PASS
		_refresh_footer()
		overlay.cat = cat
		overlay.eco = session.eco
		overlay.world = w
		overlay.fid = fid
		overlay.selected = selected
		overlay.build = building_kind() != ""
		overlay.queue_redraw()
		_refresh_zoom()
		if dialog.visible:
			dialog.set_world(w, Commands.expansion_reasons(cat, w, fid, dialog.eid))
		round_btn.text = "开始新一轮…" if st == "bankrupt" else "结束本轮…"
		round_btn.disabled = not (st == "ready" or st == "bankrupt")
		if confirm.visible:
			_fill_confirm()
	_refresh_panel()
	_refresh_status()
	# §6.2: state, save fault and alerts reach the modal on every session change, t moved or not.
	layout_dlg.refresh_status()
	if information!=null: information.invalidate()
	_refresh_tutorial()
	_claim_completed_tasks()
	_refresh_rail_badges()
	_refresh_settings_panel()
	# R3: auto theme follows the operating clock as the world advances (also polled once a second).
	if _theme_mode_now() == "auto" and auto_theme() != view.art_theme:
		_apply_theme()


## Save / time state in the top bar; while RECOVERING the catch-up progress (committed + running). A tick
## job running across frames shows its position instead (P-3), and held commands their count (P-2 b).
## EF-OPS-02 Fix9: Only show "已保存" after IndexedDB durable readback succeeds.
## While syncing or failed, keep truthful status text and swap notice + top bar + tooltip once verified.
func _web_sync_state() -> Dictionary:
	if not _save_sync_override.is_empty():
		return {
			"syncing": bool(_save_sync_override.get("syncing", false)),
			"failed": bool(_save_sync_override.get("failed", false)),
			"vseq": int(_save_sync_override.get("vseq", -1)),
			"err": str(_save_sync_override.get("err", "")),
		}
	return {
		"syncing": SaveRoot.web_fs_syncing(),
		"failed": SaveRoot.web_fs_sync_failed(),
		"vseq": SaveRoot.web_fs_verified_seq(),
		"err": SaveRoot.web_fs_last_error(),
	}


func _current_save_state() -> String:
	if session != null and session.state == "halted":
		return "failed"
	var ws := _web_sync_state()
	if ws["failed"]:
		return "failed"
	if ws["syncing"]:
		return "syncing"
	return "saved"


func _refresh_halt_bar() -> void:
	if halt_bar == null or halt_label == null or session == null:
		return
	var ws := _web_sync_state()
	var web_fail: bool = session.state == "ready" and ws["failed"]
	halt_bar.visible = session.state == "halted" or web_fail
	if session.state == "halted":
		halt_label.text = "%s。地图停在保存失败之前的状态，时间暂停；所有操作已暂停，请重试保存。" % session.message
	elif web_fail:
		var err := str(ws["err"])
		var err_sfx := ("（%s）" % err) if not err.is_empty() else ""
		halt_label.text = "保存同步失败（第 %d 代）%s；请点击「重试保存」确认落盘后再关闭页面。" % [session.last_saved_seq, err_sfx]


func _offline_prev_saved_seq(cur_seq: int) -> int:
	if _offline_result_seq < 0 or cur_seq <= _offline_result_seq:
		return -1
	var vseq := int(_web_sync_state()["vseq"])
	if vseq >= 0 and vseq < _offline_result_seq:
		return -1
	return _offline_result_seq


func _is_offline_notice(text: String) -> bool:
	return text.begins_with("离线经营结果已保存") or text.begins_with("上一笔离线结果（") or text.begins_with("离线经营结果已记录") or text.begins_with("离线经营结果同步失败")


func _sync_recovery_results_state() -> void:
	if recovery_results == null or not recovery_results.visible or recovery_records.is_empty():
		return
	var rs := _current_save_state()
	var rseq: int = session.last_saved_seq if session != null else -1
	var rerr := str(_web_sync_state()["err"])
	var rprev := _offline_prev_saved_seq(rseq)
	recovery_results.update_save_state(Feedback.report_lines(recovery_records, rs, rseq, rerr, rprev), rs, rseq, rerr, rprev)


func set_save_notice(saved_text: String, syncing_text: String, failed_text: String = "") -> void:
	var fail_base := failed_text if not failed_text.is_empty() else syncing_text.replace("正在同步至持久库，请稍候…", "同步失败（请点重试）")
	var cur_seq: int = session.last_saved_seq if session != null else -1
	if SaveRoot.web_fs_sync_failed():
		_pending_save_saved = saved_text
		_pending_save_syncing = syncing_text
		_pending_save_failed = fail_base
		_pending_save_seq = cur_seq
		var err := SaveRoot.web_fs_last_error()
		_pending_save_shown = fail_base + (("：" + err) if not err.is_empty() else "")
		notice = _pending_save_shown
	elif SaveRoot.web_fs_syncing():
		_pending_save_saved = saved_text
		_pending_save_syncing = syncing_text
		_pending_save_failed = fail_base
		_pending_save_seq = cur_seq
		_pending_save_shown = syncing_text
		notice = _pending_save_shown
	else:
		_clear_pending_save_notice()
		notice = saved_text


func _clear_pending_save_notice() -> void:
	_pending_save_saved = ""
	_pending_save_syncing = ""
	_pending_save_failed = ""
	_pending_save_shown = ""
	_pending_save_seq = -1


func _sync_pending_save_notice() -> bool:
	var cur_seq: int = session.last_saved_seq if session != null else -1
	var is_failed := SaveRoot.web_fs_sync_failed()
	var is_syncing := SaveRoot.web_fs_syncing()
	var vseq := SaveRoot.web_fs_verified_seq()
	var prev_off := _offline_prev_saved_seq(cur_seq)
	# EF-OPS-02 Fix10/Fix11: Never leave a stale older-generation syncing/failed banner once durable DB confirmed.
	if not is_failed and not is_syncing:
		if not _pending_save_saved.is_empty():
			var final_msg := _pending_save_saved
			if _pending_save_seq >= 0 and cur_seq > _pending_save_seq:
				final_msg = final_msg.replace("第 %d 代" % _pending_save_seq, "第 %d 代" % cur_seq)
			_clear_pending_save_notice()
			if notice != final_msg:
				notice = final_msg
				return true
			return false
		if notice.begins_with("上一笔离线结果（"):
			var resolved_off := ("离线经营结果已保存：%s（已更新至第 %d 代）；可查看“离线结果”" % [_offline_result_summary, cur_seq]) if not _offline_result_summary.is_empty() else ("已保存（第 %d 代）" % cur_seq)
			if notice != resolved_off:
				notice = resolved_off
				return true
			return false
		if notice.contains("正在同步至持久库") or notice.contains("同步失败（"):
			var resolved := "已保存（第 %d 代）" % (vseq if vseq > cur_seq else cur_seq)
			if notice != resolved:
				notice = resolved
				return true
		return false
	# EF-OPS-02 Fix11: While an offline result (gen N) is already saved and a newer auto-save (gen M)
	# is syncing or failed, keep the bottom notice explicitly distinguishing gen N vs gen M.
	if _pending_save_saved.is_empty():
		if prev_off >= 0 and _is_offline_notice(notice):
			var trans_msg := ""
			if is_failed:
				var err_t := SaveRoot.web_fs_last_error()
				var err_sfx := ("：" + err_t) if not err_t.is_empty() else ""
				trans_msg = "上一笔离线结果（第 %d 代）已保存，最新进度（第 %d 代）同步失败（请点重试）%s" % [prev_off, cur_seq, err_sfx]
			elif is_syncing:
				var sum_sfx := ("；" + _offline_result_summary) if not _offline_result_summary.is_empty() else ""
				trans_msg = "上一笔离线结果（第 %d 代）已保存，最新进度（第 %d 代）正在同步至持久库，请稍候…%s" % [prev_off, cur_seq, sum_sfx]
			if not trans_msg.is_empty() and notice != trans_msg:
				notice = trans_msg
				return true
		return false
	if notice != _pending_save_shown and not notice.contains("正在同步至持久库") and not notice.contains("同步失败"):
		_clear_pending_save_notice()
		return false
	if _pending_save_seq >= 0 and cur_seq > _pending_save_seq:
		_pending_save_saved = _pending_save_saved.replace("第 %d 代" % _pending_save_seq, "第 %d 代" % cur_seq)
		_pending_save_syncing = _pending_save_syncing.replace("第 %d 代" % _pending_save_seq, "第 %d 代" % cur_seq)
		_pending_save_failed = _pending_save_failed.replace("第 %d 代" % _pending_save_seq, "第 %d 代" % cur_seq)
		_pending_save_seq = cur_seq
	if is_failed:
		var err := SaveRoot.web_fs_last_error()
		var fail_msg := _pending_save_failed + (("：" + err) if not err.is_empty() else "")
		if notice != fail_msg:
			_pending_save_shown = fail_msg
			notice = fail_msg
			return true
		return false
	if is_syncing:
		if notice != _pending_save_syncing:
			_pending_save_shown = _pending_save_syncing
			notice = _pending_save_syncing
			return true
		return false
	return false


static func save_tooltip_seq_desc(cur_seq: int, vseq: int, syncing: bool, failed: bool) -> String:
	if failed:
		if vseq > 0:
			return "当前第 %d 代 / 上次已验证第 %d 代（本次回读未确认）" % [cur_seq, vseq]
		return "当前第 %d 代 / 尚未完成回读验证（本次回读未确认）" % cur_seq
	if syncing:
		if vseq > 0:
			return "当前第 %d 代 / 上次已验证第 %d 代（核验中）" % [cur_seq, vseq]
		return "当前第 %d 代 / 尚未完成回读验证（核验中）" % cur_seq
	return "已保存第 %d 代" % cur_seq


func _refresh_save() -> void:
	var j: Dictionary = session.tick_job()
	match session.state:
		"ready":
			var q: int = session.queued()
			if not j.is_empty():
				top_save.text = "%s%s · 操作将排队" % [_job_text(j), _root_tag()] + ("（已排队 %d 个）" % q if q > 0 else "")
			elif _nav_persist_dirty:
				top_save.text = "导航记录待重试保存…"
			elif _web_sync_state()["failed"]:
				top_save.text = "保存同步失败（第 %d 代）" % session.last_saved_seq
			elif _web_sync_state()["syncing"]:
				top_save.text = "正在同步保存（第 %d 代）…" % session.last_saved_seq + ("（剩 %d 个）" % q if q > 0 else "")
			else:
				# R3 S1b: the bar says 已保存; the generation and the verification-dir tag are in the tooltip.
				top_save.text = "已保存" + (" · 正在执行排队的操作（剩 %d 个）" % q if q > 0 else "")
		"halted":
			top_save.text = "保存失败%s" % _root_tag()  # R3 S2 (STATE-HALT)
		"readonly":
			top_save.text = "只读%s" % _root_tag()
		"recovering":
			var p: Dictionary = session.progress()
			top_save.text = "正在补算离线时间 %d / %d 秒（暂不能操作）" % [p["done"] + p["running"], p["total"]] \
				if p["total"] > 0 else "正在补算离线时间"
			if not j.is_empty():
				top_save.text += " · " + _job_text(j)
		"bankrupt":
			top_save.text = "本轮结束%s" % _root_tag()  # R3 S2 (STATE-BANKRUPT); the bar / card explain it
		"blocked":
			top_save.text = "无法进入存档"
		_:
			top_save.text = {"boot": "加载中", "error": "启动失败"}.get(session.state, session.state)
	var ws := _web_sync_state()
	var sync_err := str(ws["err"])
	var vseq := int(ws["vseq"])
	var seq_desc := save_tooltip_seq_desc(session.last_saved_seq, vseq, bool(ws["syncing"]), bool(ws["failed"]))
	_save_detail_text = "%s · %s%s%s" % [top_save.text, seq_desc, _root_tag(), ("（" + sync_err + "）" if not sync_err.is_empty() else "")]
	top_save.tooltip_text = ""
	if save_detail_label != null and save_detail_label.text != _save_detail_text:
		save_detail_label.text = _save_detail_text
		if save_detail_tip != null and save_detail_tip.visible:
			_position_save_detail_tip()
	top_save.text = top_save.text.replace(_root_tag(), "") if _root_tag() != "" else top_save.text
	top_save.mouse_filter = Control.MOUSE_FILTER_PASS
	# Same state/job snapshot as the text above. Never infer success from localized text.
	var save_symbol := ""
	match session.state:
		"ready": save_symbol = "error" if ws["failed"] else ("save" if j.is_empty() and session.queued() == 0 and not ws["syncing"] and not _nav_persist_dirty else "clock")
		"halted": save_symbol = "error"
		"readonly": save_symbol = "lock"
		"recovering": save_symbol = "clock"
		"bankrupt": save_symbol = "warning"
	preload("res://src/formal/ui/ui_art.gd").label_icon(top_save, save_symbol, ui_scale)
	R3.chip(top_save, ui_scale, false)


func _hide_save_detail_tip() -> void:
	_save_hover_acc = 0.0
	if save_detail_tip != null:
		save_detail_tip.visible = false


func _position_save_detail_tip() -> void:
	if save_detail_tip == null or top_save == null or not is_instance_valid(top_save):
		return
	var tip_sz: Vector2 = save_detail_tip.get_combined_minimum_size()
	save_detail_tip.size = tip_sz
	var tr: Rect2 = top_save.get_global_rect()
	var vp_sz: Vector2 = get_viewport_rect().size
	if vp_sz.x <= 0.0 or vp_sz.y <= 0.0:
		vp_sz = Vector2(1280.0, 720.0)
	var margin := 8.0
	var x := clampf(tr.end.x - tip_sz.x, margin, maxf(margin, vp_sz.x - tip_sz.x - margin))
	var y := tr.end.y + 6.0
	if y + tip_sz.y > vp_sz.y - margin:
		y = maxf(margin, tr.position.y - tip_sz.y - 6.0)
	y = clampf(y, margin, maxf(margin, vp_sz.y - tip_sz.y - margin))
	save_detail_tip.position = Vector2(x, y)


func _update_save_detail_tip(dt: float) -> void:
	if top_save == null or not is_instance_valid(top_save) or not top_save.is_visible_in_tree() or save_detail_tip == null or _save_detail_text.is_empty():
		_hide_save_detail_tip()
		return
	var mp: Vector2
	if _save_hover_pos_override is Vector2:
		mp = _save_hover_pos_override
	else:
		var vp := get_viewport()
		if vp == null:
			_hide_save_detail_tip()
			return
		mp = vp.get_mouse_position()
	if top_save.get_global_rect().has_point(mp):
		_save_hover_acc += maxf(dt, 0.0)
		if _save_hover_acc >= SAVE_DETAIL_HOVER_DELAY:
			if save_detail_label != null and save_detail_label.text != _save_detail_text:
				save_detail_label.text = _save_detail_text
			if not save_detail_tip.visible:
				save_detail_tip.visible = true
				if save_detail_tip.get_parent() == self:
					move_child(save_detail_tip, get_child_count() - 1)
			_position_save_detail_tip()
	else:
		_hide_save_detail_tip()


## P-3: where the tick job is. It yields only while trying a repair candidate (6 projected seconds each)
## or forecasting future sales (up to one operating day); nothing of it is published until it ends.
func _job_text(j: Dictionary) -> String:
	match j["phase"]:
		"probe":
			return "正在评估恢复：试修候选 %d / %d，已推演 %d / 6 秒" % [j["probe"] + 1, j["probes"], j["probe_tick"]]
		"forecast":
			return "正在评估恢复：预测售电，已推演 %d / %d 秒" % [j["forecast_tick"], j["window"]]
	return "正在评估恢复"


func _root_tag() -> String:
	return "（验证目录）" if session.root_mode == "verification" else ""


func _refresh_status() -> void:
	var kc: Vector2i = view.kbd_cursor() if _status_kbd else GridBasis.NONE
	if session == null or session.world.is_empty():
		hover_label.text = ""
	elif kc != GridBasis.NONE:
		hover_label.text = "光标 " + _hover_text(kc)
	else:
		hover_label.text = _hover_text(view.hover)
	notice_label.text = notice
	notice_label.tooltip_text = notice
	# R3 S1b: no empty notice capsule; the key hint takes the space instead. Hover text only on a cell.
	notice_label.visible = notice != ""
	key_hint.visible = notice == "" and session != null and not session.world.is_empty()
	hover_label.visible = hover_label.text != "" and hover_label.text != "—"
	# R3 S3 (BUILD-HOVER): one name tip drawn by the FieldView (name · status).
	var hd: int = view.hover_device()
	if hd != 0 and session != null and not session.world.is_empty():
		var hdev := World.device(session.world, hd)
		view.hover_status = MapOverlay.status_text(hdev, World.field_rec(session.world, hdev["field"]), MapOverlay.round_stopped(session.world))[0] if not hdev.is_empty() else ""
	# R9g11: update note avoidance immediately when the hover text changes, including mouse leave.
	_refresh_map_chips()
	# A3: the overlay shows the hovered device's round node / tag only (R3: none, see map_overlay).
	if overlay != null:
		overlay.hover_id = view.hover_device()
		overlay.queue_redraw()


func _hover_text(c: Vector2i) -> String:
	if c == GridBasis.NONE or cat == null:
		return "—"
	var l := World.land(cat, session.world, fid, c.x, c.y)
	var s := GridBasis.coord(c.x, c.y) + " · "
	match l["state"]:
		"terrain":
			s += "地形（不可建）" if building_kind() != "" else "地形"
		"unpurchased":
			s += "未购 %s · %d 金币（点击购买）" % [l["eid"].get_slice("-", 1), cat.expansions[l["eid"]]["cost_C"]]
		"buildable":
			s += "可建地" if building_kind() != "" else "草地"
		_:
			s += "场地外"
	var o: int = view.occ_at(c)
	if o != 0:
		s += " · #%d %s" % [o, World.device(session.world, o)["kind"]]
	return s


static func _cells_text(cells: Array) -> String:
	var parts: PackedStringArray = []
	for c in cells:
		parts.append(GridBasis.coord(c.x, c.y))
	return " ".join(parts)


func _refresh_panel() -> void:
	_panel_rows = []
	_fill_panel()
	panel.show_states(_panel_rows)
	if not navigation_pages.has("devices"):
		panel.detail_btn.visible = false
		panel.warn_link.visible = false
	if not navigation_pages.has("research"):
		panel.research_btn.visible = false
	elif locked_kind != "" and not NavigationProgress.research_visible(cat, session.world["researched"], cat.kinds[locked_kind]["unlock"]):
		panel.research_btn.visible = false
	if overlay != null:
		overlay.selected = selected
		overlay.queue_redraw()
	_relayout()
	_refresh_hud_cards()


func _fill_panel() -> void:
	if session == null or session.world.is_empty() or cat == null:
		panel.show_info("", [], [], "", false, false)
		return
	var w: Dictionary = session.world
	var bad: PackedStringArray = []
	for r in preview_reasons:
		bad.append("· " + Reasons.text(cat, r))
	var st: int = input.st
	if st == input.PAN:
		st = input.pan_back
	if st == input.BUILD and not preview.is_empty():
		var kd: Dictionary = cat.kinds[preview["kind"]]
		var cells := World.placed_cells(cat, preview["kind"], preview["x"], preview["y"], preview["rot"])
		var lines: PackedStringArray = [
			"价格 %d 金币（等级 0）" % kd["purchase_C"],
			"格锚 %s" % LayoutDialog._at(preview),
			"占格 %d 格：%s" % [cells.size(), _cells_text(cells)],
		]
		var warn: PackedStringArray = []
		if kd["role"] == "generator":
			# FT-01 §1: the no-C heat risk is shown already while placing.
			var hr := _heat_rate(preview["kind"], 0)
			var adj := Commands.adjacent_coolers(cat, w, fid, preview["kind"], preview["x"], preview["y"], preview["rot"])
			lines.append("运行时每秒最多产热 %s H · %s" % [_h(hr), _cool_text(adj, hr)])
			if hr > 0 and adj.is_empty():
				warn.append(NO_COOLER_WARN)
		lines.append("可以建造" if bad.is_empty() else "不能建造：")
		panel.show_info("建造 %s %s" % [preview["kind"], kd["name"]], lines, bad,
			"左键或 Enter 建造（模式保持）；R 旋转；方向键移动格锚；Esc 或“结束建造”退出", false, false, warn)
		var bdp := build_detail(preview["kind"], preview["rot"], preview_reasons, true)
		_r3_detail(bdp, preview["kind"], preview["rot"], "✓ 标记可建空位")
		panel.show_detail(bdp)
		return
	if (st == input.MOVE_PREVIEW or st == input.KEY_MOVE) and not preview.is_empty():
		var f: Dictionary = preview["from"]
		var same: bool = f["x"] == preview["x"] and f["y"] == preview["y"] and f["rot"] == preview["rot"]
		var lines: PackedStringArray = [
			"从 %s" % LayoutDialog._at(f),
			"到 %s" % LayoutDialog._at(preview),
			"位置和朝向未变（放下不保存）" if same else ("可以放下" if bad.is_empty() else "不能放下（放下会回到原位）："),
		]
		var dv := World.device(w, f["id"])
		if not dv.is_empty() and dv.get("repair") != null:
			lines.append("维修中：可以移动；" + REPAIR_HINT)
		var h := "松开放下；R 旋转；右键、Esc、切走窗口或在地图外松开取消" if st == input.MOVE_PREVIEW else "方向键移动；R 旋转；Enter 放下；Esc 取消"
		panel.show_info("移动 · %s（#%d）" % [cat.kinds[f["kind"]]["name"], f["id"]], lines, bad, h, false, false)
		# R3 S3 (BUILD-MOVE): the A-03 cards for the moved building, a move subtitle and 取消 / 放下.
		if not dv.is_empty():
			var md := selected_detail(dv)
			_r3_detail(md, f["kind"], preview["rot"], "移动预览：%s → %s\n%s" % [GridBasis.coord(f["x"], f["y"]), GridBasis.coord(preview["x"], preview["y"]), h], dv)
			md["r3"] = "move"
			md["title"] = "移动 · %s（#%d）" % [cat.kinds[f["kind"]]["name"], f["id"]]
			md["sub"] = "可以放下" if bad.is_empty() and not same else ("位置和朝向未变" if same else "不能放下（放下会回到原位）")
			panel.show_detail(md)
			panel.set_move_footer(st == input.KEY_MOVE, bad.is_empty() and not same)
		if device_popup != null:
			device_popup.visible = false
		return
	if selected != 0:
		var d := World.device(w, selected)
		if d.is_empty():
			_refresh_device_popup()
			return
		var kd: Dictionary = cat.kinds[d["kind"]]
		var cells := World.placed_cells(cat, d["kind"], d["x"], d["y"], d["rot"])
		var lines: PackedStringArray = [
			"格锚 %s" % LayoutDialog._at(d),
			"占格 %d 格：%s" % [cells.size(), _cells_text(cells)],
			"等级 %d · 已付 %d 金币" % [d["level"], d["paid_C"]],
		]
		var dbad: PackedStringArray = []
		var warn: PackedStringArray = []
		var g := {}
		if kd["role"] == "generator":
			g = _gen_info(w, d, kd, lines, dbad, warn)
			_gen_rows(w, d)
		if kd["role"] == "storage":
			lines.append("库存 %d mE" % d["stock_mE"])
			_storage_row(w, d)
		if kd["role"] == "network":
			var step: Dictionary = session.last_step
			var perf := Feedback.field(step,fid) if step.get("t",-2)+1 == w["t"] else {}
			var cap: int = session.eco.rates(w["researched"])["kind"][d["kind"]][d["level"]]["thr"]
			if perf.is_empty():
				lines.append("单座额定容量 %s 电量/秒；本场网段实绩待下一经营秒" % Feedback.amount(cap))
			else:
				lines.append_array(Feedback.network(perf,session.eco.stage[d["kind"]],cap,step["t"]))
		var h := "按住 350 ms 并拖动 6 px 移动；或按 M 用方向键移动" if editable() else "当前不能修改"
		panel.show_info("#%d %s %s" % [d["id"], d["kind"], kd["name"]], lines, dbad, h, editable(), true, warn)
		panel.show_gen(g)
		var ur := Commands.upgrade_reasons(cat,w,d["id"],d["level"])
		# R3: no "C" on the button; the cost and the reason are in its tooltip and the confirmation.
		var can_up: bool = editable() and ur.is_empty()
		# R9c (R9d3 §1.3): the button says 升级; a disabled reason (or 已达最高等级) is in its tooltip, never "（不可用）".
		var utext := "升级"
		var utip := "已达最高等级" if d["level"] == 2 else "升级到 等级 %d · 费用 %d 金币%s" % [d["level"] + 1, kd["upgrade_C"][d["level"]], "" if ur.is_empty() else "；" + Reasons.join(cat, ur)]
		panel.show_upgrade({"text":utext,"enabled":can_up,"tip":utip})
		if not ur.is_empty():
			panel.body.text += "\n升级：" + Reasons.join(cat,ur)
		else:
			panel.body.text += "\n本座可升级；" + _upgrade_effect(d)
		var sd := selected_detail(d)
		_r3_detail(sd, d["kind"], d["rot"], "选中建筑高亮\n其他建筑淡化", d)
		panel.show_detail(sd)
		_refresh_device_popup()
		return
	if locked_kind != "" and building_kind() == "":
		_fill_locked(locked_kind)
		if device_popup != null:
			device_popup.visible = false
		return
	var bk := building_kind()
	if bk != "":
		var bd: Dictionary = cat.kinds[bk]
		panel.show_info("建造 %s %s" % [bk, bd["name"]], ["价格 %d 金币（等级 0）" % bd["purchase_C"], "占格 %d 格（%s）" % [cat.cells(bk, 0).size(), bd["shape_name"]],
			"把光标移到地图上预览落位"], [], "左键或 Enter 建造（模式保持）；R 旋转；方向键移动格锚；Esc 或“结束建造”退出", false, false)
		var bdk := build_detail(bk, 0, [], false)
		_r3_detail(bdk, bk, 0, "✓ 标记可建空位")
		panel.show_detail(bdk)
		if device_popup != null:
			device_popup.visible = false
		return
	# UI-LAYOUT-A: nothing selected = the 本场概览 column (the panel is hidden); keep the map help here.
	panel.show_info("本场概览", ["单击设备选中", "按住拖动：移动设备", "方向键移动格光标，Enter 选中光标处设备", "中键或 Space+左键拖动：平移", "滚轮或 − / + / 全场：缩放"], [], "", false, false)
	_refresh_device_popup()


## A2 role metric of a kind at a level: [caption, value text] (generator output of the current phase).
func _role_stat(kind: String, level: int) -> Array:
	var r: Dictionary = session.eco.rates(session.world["researched"])["kind"][kind][level]
	match cat.kinds[kind]["role"]:
		"generator":
			return ["出力", "%s 电量/秒" % Feedback.amount(r["power"][session.eco.phase_index(session.world["t"])])]
		"cooler":
			return ["散热", "%s 热量/秒" % Feedback.amount(r["cool"])]
		"storage":
			return ["容量", "%s E" % Feedback.amount(r["cap"])]
		"customer":
			return ["接入吞吐", "%s 电量/秒" % Feedback.amount(r["svc"])]
		"research":
			return ["科研耗电", "%s 电量/秒" % Feedback.amount(r["load"])]
	return ["吞吐", "%s 电量/秒" % Feedback.amount(r["thr"])]


## UI-IMPL-R3 S1: the 底座占地 chip (logical footprint, content size) and the 供电路径 card of this field.
## R3 S3 (BUILD-LOCKED): 未解锁设施 — hero, the missing technology, all conditions (tech / price /
## coins), 前往研究 and a disabled 放置到场地. Read only; nothing is built or charged.
func _fill_locked(k: String) -> void:
	var kd: Dictionary = cat.kinds[k]
	var w: Dictionary = session.world
	var have: int = Dec.coins_floor_C(World.coins_uC(w))
	var nid: String = kd["unlock"]
	var tech_name: String = cat.nodes[nid]["name"] if cat.nodes.has(nid) else ""
	var sz: Vector2i = kd["size"][0]
	panel.show_info("未解锁设施", [], [], "", false, false)
	var enough: bool = have >= kd["purchase_C"]
	panel.show_detail({"r3": "locked", "title": "未解锁设施", "icon": _kind_icon(k),
		"sub": "%s %s · %s · %d×%d" % [k, kd["name"], IncomeSummary.coins_int(kd["purchase_C"]), sz.x, sz.y],
		"locked": {"title": "需要研究 %s %s" % [nid, tech_name],
			"body": "科技未研究；资金足够仍不能建造。" if enough else "科技未研究，金币也不足。",
			"rows": {"tech": ["科技", "%s · 未满足" % nid], "price": ["价格", IncomeSummary.coins_int(kd["purchase_C"])],
				"coins": ["当前资金", IncomeSummary.coins_int(have)]}}})


## S1b: also the R3 mode ("build" / "selected"), the hero title / subtitle and the 设备参数 card
## (three values in Chinese units; d = the selected device row, {} while building).
func _r3_detail(dd: Dictionary, kind: String, rot: int, note: String, d: Dictionary = {}) -> void:
	var kd: Dictionary = cat.kinds[kind]
	var sz: Vector2i = kd["size"][rot]
	dd["footprint"] = "%d×%d" % [sz.x, sz.y]
	dd["footprint_note"] = note + ("\n叶轮可超出底座" if kind == "G1" and d.is_empty() else "")
	dd["path"] = true
	dd["r3"] = "selected" if not d.is_empty() else "build"
	var level: int = d.get("level", 0)
	var rs := _role_stat(kind, level)
	var p: Array = [[("额定" + rs[0]) if kd["role"] == "generator" else rs[0], _cn_units(rs[1])]]
	if kd["role"] == "generator":
		if d.is_empty():
			p.append(["热量", "+%s 热量/秒" % _h(_heat_rate(kind, 0))])
			p.append(["寿命", "%d 秒" % kd["life_running_s"]])
		else:
			p.append(["热量", "%s 热量" % _h(d["heat_mH"])])
			p.append(["剩余寿命", "%d 秒" % (d["life_ms"] / 1000)])
	else:
		p.append(["占地", "%d 格" % cat.cells(kind, rot).size()])
		p.append(["等级", "%d" % level])
	dd["params"] = p
	if d.is_empty():
		dd["title"] = "建造" + kd["name"]
		dd["sub"] = IncomeSummary.coins_int(kd["purchase_C"])
	else:
		dd["title"] = kd["name"]
		# R9g14b2 (pages-r3/A-03): 已建设 · <真实状态>, no level here (the level stays in 参数 / 设备详情 / 升级).
		dd["sub"] = "已建设 · %s" % MapOverlay.status_text(d, World.field_rec(session.world, d["field"]), MapOverlay.round_stopped(session.world))[0]
	panel.path.refresh(cat, session.eco, session.world, fid)
	var ok: bool = d.is_empty() and not preview.is_empty() and preview_reasons.is_empty() and editable()
	panel.set_build_confirm(ok, "先把光标移到地图上的绿色 ✓ 位置" if preview.is_empty() else ("不能在这里建造：" + Reasons.join(cat, preview_reasons) if not preview_reasons.is_empty() else "当前不能修改"))


static func _cn_units(t: String) -> String:
	return t.replace(" E/s", " 电量/秒").replace(" H/s", " 热量/秒").replace(" E", " 电量")


## R3 S2: 设备详情… opens the 设备 page on the selected device (its full text, repair, locate).
func _open_device_detail() -> void:
	var id := selected
	if id == 0:
		return
	_open_information("devices")
	if information != null and information.visible:
		information.choose_device(id)


## R3 build footer 确认放置: the same build command as a left click / Enter at the previewed anchor.
## Short refusal text for the map tag (BUILD-INVALID "该格已占用"); falls back to the full reason.
func _short_reason(r: Dictionary) -> String:
	match r.get("code", ""):
		"OCCUPIED": return "该格已占用"
		"TERRAIN": return "永久地形不可建"
		"UNPURCHASED": return "土地未购"
		"OUT_OF_FIELD": return "超出场地"
		"COINS_SHORT": return "金币不足"
		"TECH_MISSING": return "科技未研究"
	return Reasons.text(cat, r)


func _confirm_build() -> void:
	if input.st == input.KEY_MOVE:
		input.key(KEY_ENTER, true)  # R3 S3: 放下 = Enter of the keyboard move (same commit path)
		_refresh()
		return
	if preview.is_empty() or building_kind() == "" or preview.get("self_id", 0) != 0:
		return
	h_build(preview["kind"], Vector2i(preview["x"], preview["y"]), preview["rot"])


func _footprint(kind: String, rot: int) -> String:
	var sz: Vector2i = cat.kinds[kind]["size"][rot]
	return "%dx%d · %d 格" % [sz.x, sz.y, cat.cells(kind, rot).size()]


func _kind_icon(kind: String) -> String:
	return MenuArt.MAP.get("%s-%s" % [kind, view.art_theme], "")


## A2 selected detail (mockup A-selected): hero, 2x2 stats, 电网连接 (上游 / 下游 / 当前产能) from the
## overlay chain model and the published world. Presentation only.
func selected_detail(d: Dictionary) -> Dictionary:
	var w: Dictionary = session.world
	var kd: Dictionary = cat.kinds[d["kind"]]
	var fr := World.field_rec(w, d["field"])
	var stx: Array = MapOverlay.status_text(d, fr, MapOverlay.round_stopped(w))
	var rs := _role_stat(d["kind"], d["level"])
	var stats: Array
	if kd["role"] == "generator":
		var rep = d["repair"]
		var maint := "%s中 · 剩 %d 秒" % [REPAIR_TEXT[rep["kind"]], maxi(0, rep["end_t"] - w["t"])] if rep != null \
			else ("自动维护 开" if fr["auto_maint"] else "手动维修")
		stats = [rs, ["热度", "%s H" % _h(d["heat_mH"])], ["寿命", "%d / %d 秒" % [d["life_ms"] / 1000, kd["life_running_s"]]], ["维护", maint]]
	else:
		stats = [rs, ["占地", _footprint(d["kind"], d["rot"])], ["等级", "%d" % d["level"]], ["已付", "%d 金币" % d["paid_C"]]]
	var up: PackedStringArray = []
	var down: PackedStringArray = []
	var m: Dictionary = overlay.build_model() if overlay != null else {}
	for l in m.get("links", []):
		if l["to"] == d["id"]:
			up.append(_dev_ref(l["from"]) + ("（未接通）" if l["broken"] else ""))
		if l["from"] == d["id"]:
			down.append(_dev_ref(l["to"]) + ("（未接通）" if l["broken"] else ""))
	var st := MapOverlay.chain_stage(cat, session.eco, d["kind"])
	var none := "—" if st < 0 else "无"
	var now: String
	if kd["role"] == "generator":
		now = rs[1] if FieldView.generating(d, fr) else "0 电量/秒（%s）" % stx[0]
	else:
		now = "%s %s" % [rs[0], rs[1]]
	var lines: Array = ["上游：" + ("、".join(up) if not up.is_empty() else none),
		"下游：" + ("、".join(down) if not down.is_empty() else none), "当前产能：" + now]
	if st < 0:
		lines.append("不在供电链上（散热 / 储能按相邻或本场计算）")
	return {"icon": _kind_icon(d["kind"]), "sub": "等级 %d · %s" % [d["level"], stx[0]], "stats": stats,
		"section": "电网连接", "section_lines": lines, "locate": true}


func _dev_ref(id: int) -> String:
	var dv := World.device(session.world, id)
	return "#%d %s" % [id, dv["kind"]] if not dv.is_empty() else "#%d" % id


## A2 build detail (mockup A-build): hero, 2x2 (造价 / 占地 / 出力 / 热度) and the 放置规则 list; with a
## preview, the rules its refusal reasons break are marked 未满足.
func build_detail(kind: String, rot: int, reasons: Array, has_preview: bool) -> Dictionary:
	var kd: Dictionary = cat.kinds[kind]
	var codes := {}
	for r in reasons:
		codes[r["code"]] = true
	var rs := _role_stat(kind, 0)
	var heat := "不产热"
	if kd["role"] == "generator":
		heat = "+%s 热量/秒" % _h(_heat_rate(kind, 0))
	elif kd["role"] == "cooler":
		heat = "-" + rs[1]
	var rules: Array = [
		[["OUT_OF_FIELD", "UNPURCHASED"], "只建在初始土地或已购扩建段内"],
		[["TERRAIN"], "不能压到岩石、水面、树木等地形"],
		[["OCCUPIED"], "不能与已有设备重叠"],
		[["COINS_SHORT"], "金币不少于造价 %d 金币" % kd["purchase_C"]],
		[["TECH_MISSING"], "所需科技已研究（%s）" % kd["unlock"]],
	]
	var lines: Array = []
	for r in rules:
		var broken := false
		for c in r[0]:
			broken = broken or codes.has(c)
		lines.append(("× " if broken else ("✓ " if has_preview else "· ")) + r[1] + ("（未满足）" if broken else ""))
	lines.append("· R 旋转（%s）；朝向不影响价格" % kd["shape_name"])
	match kd["role"]:
		"generator":
			lines.append("· 发电机需相邻散热设施才会降温")
		"cooler":
			lines.append("· 只给相邻的发电机降温")
		"network", "customer", "research":
			lines.append("· 供电链：发电→升压→输电→降压→配电→用户")
	var sub := "放置预览 · " + ("可以建造" if reasons.is_empty() else "不能建造") if has_preview else "等级 0 · 把光标移到地图上预览"
	var out_v: String = rs[1] if kd["role"] != "cooler" else "—"
	return {"icon": _kind_icon(kind), "sub": sub,
		"stats": [["造价", "%d 金币" % kd["purchase_C"]], ["占地", _footprint(kind, rot)], ["出力" if kd["role"] != "cooler" else rs[0], rs[1] if kd["role"] == "cooler" else out_v], ["热度", heat]],
		"section": "放置规则", "section_lines": lines, "locate": false}


func _locate_selected() -> void:
	var d := World.device(session.world, selected)
	if d.is_empty():
		return
	view.center_cells(World.placed_cells(cat, d["kind"], d["x"], d["y"], d["rot"]))
	_refresh_zoom()


## Issue #27 (V0.1.2): switch field if needed, close overlay, select and center on a device.
## When open_repair_confirm is true (e.g. Lao Chen's 「定位并去确认维修」), open the repair
## confirmation view directly in DevicePopup — even if the device was already selected.
func _locate_and_select_device(id: int, open_repair_confirm: bool = false) -> void:
	if session == null or session.world.is_empty():
		return
	var d := World.device(session.world, id)
	if d.is_empty():
		notice = "设备 #%d 已不存在或已出售，已刷新状态" % id
		if device_popup != null and device_popup.device_id == id:
			device_popup.hide_popup()
		_refresh()
		return
	if information != null and information.visible:
		information.close_all()
	if building_kind() != "":
		input.end_build()
	if locked_kind != "":
		locked_kind = ""
		menu.locked_open = ""
	if d["field"] != fid:
		_switch_field(d["field"])
	selected = id
	view.selected = id
	view.queue_redraw()
	_locate_selected()
	if device_popup != null:
		var kd: Dictionary = cat.kinds[d["kind"]]
		if open_repair_confirm and kd["role"] == "generator" and d["repair"] == null and str(d["status"]) in ["normal_expired", "heat_broken"]:
			device_popup.open_repair_confirm(id, str(d["status"]))
		else:
			device_popup.show_info_mode(id)
	_refresh()


func _on_onboarding_locate_device(id: int) -> void:
	var want_confirm: bool = onboarding_guide != null and onboarding_guide.maint_stage == "stopped"
	_locate_and_select_device(id, want_confirm)


func _on_alert_locate_device(id: int) -> void:
	var want_confirm := false
	if session != null and not session.world.is_empty():
		var d := World.device(session.world, id)
		want_confirm = not d.is_empty() and d.get("repair") == null and str(d.get("status", "")) in ["normal_expired", "heat_broken"]
	_locate_and_select_device(id, want_confirm)


func _on_popup_open_repair_confirm() -> void:
	if session == null or session.world.is_empty() or selected == 0 or device_popup == null:
		return
	var d := World.device(session.world, selected)
	if d.is_empty():
		notice = "设备 #%d 已不存在或已出售" % selected
		h_select(0)
		return
	var kd: Dictionary = cat.kinds[d["kind"]]
	if kd["role"] != "generator" or d["repair"] != null or not str(d["status"]) in ["normal_expired", "heat_broken"]:
		device_popup.show_info_mode(selected)
		_refresh_device_popup()
		return
	device_popup.open_repair_confirm(selected, str(d["status"]))
	_refresh_device_popup()


func _on_popup_repair_cancel() -> void:
	if device_popup == null:
		return
	device_popup.unlock_submit()
	if selected != 0:
		device_popup.show_info_mode(selected)
		_refresh_device_popup()
	else:
		device_popup.hide_popup()
		if onboarding_guide != null and not onboarding_guide.active:
			onboarding_guide.sync(self, _task_eval)


func _on_popup_repair_submit(id: int, expect_status: String) -> void:
	if session == null or session.world.is_empty() or device_popup == null:
		return
	if id <= 0 or id != selected:
		device_popup.unlock_submit()
		_refresh_device_popup()
		return
	var w: Dictionary = session.world
	var d := World.device(w, id)
	if d.is_empty():
		notice = "未维修 #%d：设备已不存在或已出售" % id
		device_popup.hide_popup()
		h_select(0)
		return
	if d["repair"] != null:
		notice = "设备 #%d 已在维修中，无需重复扣费" % id
		device_popup.show_info_mode(id)
		_refresh_device_popup()
		return
	if str(d["status"]) != expect_status or not str(d["status"]) in ["normal_expired", "heat_broken"]:
		notice = "设备 #%d 状态已变化，已刷新当前状态（未扣费）" % id
		device_popup.show_info_mode(id)
		_refresh_device_popup()
		return
	var why: Array = Commands.repair_reasons(cat, w, id, expect_status)
	if not editable() or not why.is_empty():
		notice = "未维修 #%d：%s" % [id, Reasons.join(cat, why) if not why.is_empty() else "当前不能修改"]
		device_popup.unlock_submit()
		_refresh_device_popup()
		return
	_submit_repair(id, expect_status)
	var after_d := World.device(session.world, id)
	if not after_d.is_empty() and after_d.get("repair") != null:
		device_popup.show_info_mode(id)
	else:
		device_popup.unlock_submit()
	_refresh_device_popup()


func _device_screen_rect_in_map(d: Dictionary) -> Rect2:
	if view == null or view.basis == null or map_area == null or d.is_empty():
		return Rect2()
	var cells := World.placed_cells(cat, d["kind"], d["x"], d["y"], d["rot"])
	if cells.is_empty():
		return Rect2()
	var first: Rect2 = view._rect(cells[0])
	var min_p := first.position
	var max_p := first.end
	for i in range(1, cells.size()):
		var cr: Rect2 = view._rect(cells[i])
		min_p.x = minf(min_p.x, cr.position.x)
		min_p.y = minf(min_p.y, cr.position.y)
		max_p.x = maxf(max_p.x, cr.end.x)
		max_p.y = maxf(max_p.y, cr.end.y)
	var off: Vector2 = view.global_position - map_area.global_position
	return Rect2(min_p + off, max_p - min_p)


func _device_popup_avoid_rects() -> Array:
	var avoids: Array = []
	if map_area == null:
		return avoids
	var map_g := map_area.global_position
	var candidates: Array = [goal_card, toast_stack]
	if onboarding_guide != null and onboarding_guide.visible:
		if onboarding_guide.maint_card != null and onboarding_guide.maint_card.visible:
			candidates.append(onboarding_guide.maint_card)
		if onboarding_guide.radio_card != null and onboarding_guide.radio_card.visible:
			candidates.append(onboarding_guide.radio_card)
	for c in candidates:
		if c != null and c.visible and c.size.x > 0.0 and c.size.y > 0.0:
			var gr: Rect2 = c.get_global_rect()
			avoids.append(Rect2(gr.position - map_g, gr.size))
	return avoids


func _device_popup_peer_rects(exclude_id: int) -> Dictionary:
	var all_peers: Array = []
	var faulty_peers: Array = []
	if session == null or session.world.is_empty() or map_area == null:
		return {"all": all_peers, "faulty": faulty_peers}
	var bounds := Rect2(Vector2.ZERO, map_area.size)
	for d in session.world.get("devices", []):
		if d.get("field", "") != fid or int(d.get("id", 0)) == exclude_id:
			continue
		var pr := _device_screen_rect_in_map(d)
		if pr.size.x <= 0.0 or pr.size.y <= 0.0 or not pr.intersects(bounds):
			continue
		all_peers.append(pr)
		if not FieldView.status_modes(d).is_empty():
			faulty_peers.append(pr)
	return {"all": all_peers, "faulty": faulty_peers}


func _position_device_popup() -> void:
	if device_popup == null or not device_popup.visible or session == null or session.world.is_empty() or selected == 0 or map_area == null:
		return
	var d := World.device(session.world, selected)
	if d.is_empty() or d["field"] != fid:
		return
	var target_r := _device_screen_rect_in_map(d)
	var bounds := Rect2(Vector2.ZERO, map_area.size)
	device_popup.place_near(target_r, bounds, _device_popup_avoid_rects(), _device_popup_peer_rects(selected))


func _refresh_device_popup() -> void:
	if device_popup == null:
		return
	if session == null or session.world.is_empty() or selected == 0 or inspector_detail():
		if device_popup.visible:
			var was_confirm: bool = str(device_popup.mode) == "repair_confirm"
			device_popup.hide_popup()
			if was_confirm and onboarding_guide != null and not onboarding_guide.active:
				onboarding_guide.sync(self, _task_eval)
		return
	var w: Dictionary = session.world
	var d := World.device(w, selected)
	if d.is_empty():
		if device_popup.mode == "repair_confirm":
			notice = "设备 #%d 已不存在或已出售，已取消维修确认" % selected
		selected = 0
		if view != null:
			view.selected = 0
			view.queue_redraw()
		device_popup.hide_popup()
		return
	if d["field"] != fid:
		device_popup.hide_popup()
		return
	var kd: Dictionary = cat.kinds[d["kind"]]
	var fr := World.field_rec(w, d["field"])
	var stx: Array = MapOverlay.status_text(d, fr, MapOverlay.round_stopped(w))
	var status_str: String = str(stx[0])
	var status_col: Color = stx[1] if stx.size() > 1 and stx[1] is Color else Color("#E4F1F8")
	var rs := _role_stat(d["kind"], d["level"])
	var params: Array = []
	var extra_parts: PackedStringArray = []
	var rep = d.get("repair")
	var is_gen: bool = kd["role"] == "generator"
	if is_gen:
		var now_out: String = _cn_units(rs[1]) if FieldView.generating(d, fr) else "0 电量/秒（%s）" % status_str
		var maint_str := "%s中 · 剩 %d 秒" % [REPAIR_TEXT[rep["kind"]], maxi(0, rep["end_t"] - w["t"])] if rep != null else ("自动维护 开" if fr["auto_maint"] else "手动维修")
		params = [
			["当前出力", now_out],
			["热量", "%s 热量" % _h(d["heat_mH"])],
			["剩余寿命", "%d / %d 秒" % [d["life_ms"] / 1000, kd["life_running_s"]]],
			["维护状态", maint_str],
		]
		var adj := Commands.adjacent_coolers(cat, w, d["field"], d["kind"], d["x"], d["y"], d["rot"])
		extra_parts.append("散热：" + _cool_text(adj, _heat_rate(d["kind"], d["level"])))
		if rep != null:
			status_str = "%s中 · 剩 %d 秒" % [REPAIR_TEXT[rep["kind"]], maxi(0, rep["end_t"] - w["t"])]
			if rep["kind"] == "thermal":
				extra_parts.append("热修期间不降温，完工后需手动点击「恢复发电」。")
		elif str(d["status"]) == "ok" and not bool(d.get("gen_on", true)):
			extra_parts.append("当前手动暂停发电，点击「恢复发电」即可继续运行。")
	elif kd["role"] == "storage":
		params = [
			[rs[0], _cn_units(rs[1])],
			["当前库存", "%s 电量" % Feedback.amount(d["stock_mE"])],
			["占地", _footprint(d["kind"], d["rot"])],
			["已付造价", "%d 金币" % d["paid_C"]],
		]
	elif kd["role"] == "cooler":
		params = [
			[rs[0], _cn_units(rs[1])],
			["占地", _footprint(d["kind"], d["rot"])],
			["等级", "等级 %d" % d["level"]],
			["已付造价", "%d 金币" % d["paid_C"]],
		]
		extra_parts.append("只为相邻格子上的发电机提供持续降温。")
	else:
		params = [
			[rs[0], _cn_units(rs[1])],
			["占地", _footprint(d["kind"], d["rot"])],
			["等级", "等级 %d" % d["level"]],
			["已付造价", "%d 金币" % d["paid_C"]],
		]
		if kd["role"] == "network":
			var step: Dictionary = session.last_step
			var perf := Feedback.field(step, fid) if step.get("t", -2) + 1 == w["t"] else {}
			if not perf.is_empty():
				var stg: int = session.eco.stage[d["kind"]]
				extra_parts.append("本场该网段有效容量 %s 电量/秒" % Feedback.amount(perf["in"]["net"][stg]))
	# Build repair action state
	var repair_vis := false
	var repair_txt := "维修确认…"
	var repair_en := false
	var repair_tip := ""
	var cancel_vis := false
	var cancel_en := false
	var gen_vis := false
	var gen_txt := "暂停发电"
	var gen_en := false
	if is_gen:
		gen_vis = true
		gen_txt = "暂停发电" if bool(d.get("gen_on", true)) else "恢复发电"
		gen_en = editable()
		if rep != null:
			cancel_vis = true
			cancel_en = editable()
		elif str(d["status"]) in ["normal_expired", "heat_broken"]:
			var q := Commands.repair_quote(cat, d)
			var why: Array = Commands.repair_reasons(cat, w, d["id"], str(d["status"]))
			repair_vis = true
			repair_txt = ("%s确认（%d 金币 · %d 秒）" % ["热修" if q["kind"] == "thermal" else "维修", q["fee_C"], q["dur_s"]])
			repair_en = true
			repair_tip = "打开维修确认界面" if why.is_empty() else Reasons.join(cat, why)
	var ur := Commands.upgrade_reasons(cat, w, d["id"], d["level"])
	var can_up: bool = editable() and ur.is_empty()
	var utip := "已达最高等级" if d["level"] == 2 else "升级到 等级 %d · 费用 %d 金币%s" % [d["level"] + 1, kd["upgrade_C"][d["level"]], "" if ur.is_empty() else "；" + Reasons.join(cat, ur)]
	# Repair confirm payload (auto-guards state changes while confirm view is open)
	var rc_data := {}
	if device_popup.mode == "repair_confirm":
		if device_popup.device_id != d["id"] or not is_gen or rep != null or not str(d["status"]) in ["normal_expired", "heat_broken"]:
			device_popup.show_info_mode(d["id"])
		else:
			var cur_st: String = str(d["status"])
			device_popup.confirm_expect_status = cur_st
			var q := Commands.repair_quote(cat, d)
			var fee_c: int = int(q["fee_C"])
			var dur_s: int = int(q["dur_s"])
			var have_c: int = Dec.coins_floor_C(World.coins_uC(w))
			var is_th: bool = q["kind"] == "thermal"
			var why_rc: Array = Commands.repair_reasons(cat, w, d["id"], cur_st)
			var reason_txt := "停机原因：过热损坏停机（当前温度 %s 热量）" % _h(d["heat_mH"]) if is_th else "停机原因：运行寿命耗尽停机（剩余寿命 0 秒）"
			var impact_txt := "停机影响：当前发电 0 电量/秒，维修期间不发电。"
			if is_th:
				var adj_rc := Commands.adjacent_coolers(cat, w, d["field"], d["kind"], d["x"], d["y"], d["rot"])
				impact_txt += "热修不降温（%s），修完后需手动点击「恢复发电」。" % _cool_text(adj_rc, _heat_rate(d["kind"], d["level"]))
			else:
				impact_txt += "普通维修不清零当前热量，修完后按当前开关恢复运行。"
			var cost_txt := ""
			var state_note := ""
			if have_c >= fee_c:
				cost_txt = "维修费用：%d 金币（一次付清，取消不退） · 耗时 %d 秒\n当前余额：%d 金币（确认后剩余 %d 金币）" % [fee_c, dur_s, have_c, have_c - fee_c]
			else:
				var short_c: int = fee_c - have_c
				cost_txt = "维修费用：%d 金币 · 耗时 %d 秒\n余额不足：当前 %d 金币，还差 %d 金币" % [fee_c, dur_s, have_c, short_c]
				state_note = "金币不足，还差 %d 金币，无法确认扣费。" % short_c
			if state_note == "" and (not editable() or not why_rc.is_empty()):
				state_note = Reasons.join(cat, why_rc) if not why_rc.is_empty() else "当前状态不可修改，无法提交维修。"
			rc_data = {
				"title": "%s · #%d %s（等级 %d）" % ["热修确认" if is_th else "维修确认", d["id"], kd["name"], d["level"]],
				"reason": reason_txt,
				"impact": impact_txt,
				"cost_text": cost_txt,
				"ok_text": "%s · %s 金币" % ["确认热修" if is_th else "确认维修", IncomeSummary.coins_int(fee_c)],
				"can_confirm": editable() and why_rc.is_empty() and have_c >= fee_c,
				"state_note": state_note,
				"shortfall": maxi(0, fee_c - have_c),
			}
	device_popup.apply_data({
		"id": d["id"],
		"title": "#%d %s" % [d["id"], kd["name"]],
		"sub": "等级 %d · %s · 位置 %s" % [d["level"], status_str, LayoutDialog._at(d)],
		"icon_path": _kind_icon(d["kind"]),
		"status_text": "运行状态：%s" % status_str,
		"status_color": status_col,
		"params": params,
		"extra_text": "\n".join(extra_parts),
		"is_generator": is_gen,
		"repair_visible": repair_vis,
		"repair_text": repair_txt,
		"repair_enabled": repair_en,
		"repair_tip": repair_tip,
		"cancel_repair_visible": cancel_vis,
		"cancel_repair_enabled": cancel_en,
		"gen_visible": gen_vis,
		"gen_text": gen_txt,
		"gen_enabled": gen_en,
		"upgrade_text": "升级",
		"upgrade_enabled": can_up,
		"upgrade_tip": utip,
		"move_enabled": editable(),
		"repair_confirm": rc_data,
	})
	if onboarding_guide != null and not onboarding_guide.active:
		onboarding_guide.sync(self, _task_eval)
	_position_device_popup()
	if onboarding_guide != null and not onboarding_guide.active and onboarding_guide.maint_active and onboarding_guide.maint_card != null and onboarding_guide.maint_card.visible:
		onboarding_guide._position_maint_card(onboarding_guide.get_viewport_rect())


## Issue #27: red dot indicator on the left sidebar 「设备」 button when any device needs attention.
func _refresh_device_alert_dot() -> void:
	var btn: Button = information_buttons.get("devices")
	if btn == null or session == null or session.world.is_empty() or cat == null:
		return
	var urgent := 0
	var warn := 0
	for d in session.world["devices"]:
		var ms := FieldView.status_modes_with_cat(cat, d)
		if ms.is_empty():
			continue
		if ms[0] in ["heat-broken", "normal-expired"]:
			urgent += 1
		elif ms[0] in ["overheat", "low-life"]:
			warn += 1
	var dot: Control = btn.get_node_or_null("AlertDot")
	if dot == null:
		dot = Panel.new()
		dot.name = "AlertDot"
		dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var db := StyleBoxFlat.new()
		db.bg_color = Color("#e53935")
		db.set_corner_radius_all(4)
		dot.add_theme_stylebox_override("panel", db)
		dot.size = Vector2(8, 8)
		btn.add_child(dot)
	dot.position = Vector2(maxf(btn.size.x - 12, 0), 4)
	dot.visible = urgent > 0 or warn > 0
	if urgent > 0 or warn > 0:
		var parts: PackedStringArray = []
		if urgent > 0:
			parts.append("%d 台需维修" % urgent)
		if warn > 0:
			parts.append("%d 台预警/超温" % warn)
		btn.tooltip_text = "设备 · " + "，".join(parts)
	else:
		btn.tooltip_text = "设备"


## Issue #27: emit immediate notice when a device newly enters low-life, overheat, or repair-needed.
func _check_device_alerts() -> void:
	if session == null or session.world.is_empty() or cat == null:
		return
	var seen := {}
	for d in session.world["devices"]:
		var id: int = d["id"]
		var ms := FieldView.status_modes_with_cat(cat, d)
		if ms.is_empty() or not ms[0] in ["heat-broken", "normal-expired", "overheat", "low-life"]:
			continue
		var m0: String = ms[0]
		seen[id] = m0
		if _alerted_devices.get(id, "") != m0:
			_alerted_devices[id] = m0
			var nm: String = cat.kinds[d["kind"]]["name"]
			match m0:
				"heat-broken":
					notice = "异常提醒：#%d %s 热损坏已停机；请点击右侧「定位并去维修」或选中设备执行热修" % [id, nm]
				"normal-expired":
					notice = "异常提醒：#%d %s 寿命耗尽已停机；请点击右侧「定位并去维修」或选中设备维修" % [id, nm]
				"overheat":
					notice = "超温预警：#%d %s 热量超过 100，耐久加速损耗；请在相邻格子加装散热器" % [id, nm]
				"low-life":
					notice = "寿命预警：#%d %s 剩余寿命仅 %d%%，即将停机；请预留维修金币或开启自动维护" % [id, nm, FieldView.life_pct(cat, d)]
	for id in _alerted_devices.keys():
		if not seen.has(id):
			_alerted_devices.erase(id)


## Generator detail (FT-01 §1, §4): status, switch, life, heat, cooling, repair; heat warnings;
## and the generator button row. Healthy units get a disabled repair button with the reason.
func _gen_info(w: Dictionary, d: Dictionary, kd: Dictionary, lines: PackedStringArray, bad: PackedStringArray, warn: PackedStringArray) -> Dictionary:
	var st: String = d["status"]
	var rep = d["repair"]
	var hr := _heat_rate(d["kind"], d["level"])
	var adj := Commands.adjacent_coolers(cat, w, d["field"], d["kind"], d["x"], d["y"], d["rot"])
	lines.append("状态 %s · 发电开关 %s" % [STATUS_TEXT[st], "开" if d["gen_on"] else "已暂停"])
	lines.append("寿命 %d / %d 秒 · 热量 %s（高于 100 热量为超温）" % [d["life_ms"] / 1000, kd["life_running_s"], _h(d["heat_mH"])])
	lines.append("散热：" + _cool_text(adj, hr))
	if d["heat_mH"] > Thermal.OVERHEAT_MH:
		warn.append(OVERHEAT_WARN)
	if hr > 0 and adj.is_empty():
		warn.append(NO_COOLER_WARN)
	var g := {"repair_on": rep == null, "cancel_on": rep != null, "cancel_ok": editable(),
		"gen_text": "暂停发电" if d["gen_on"] else "恢复发电", "gen_ok": editable()}
	if rep != null:
		lines.append("%s中：剩 %d 秒，已付 %d 金币；可以移动；%s" % [REPAIR_TEXT[rep["kind"]], maxi(0, rep["end_t"] - w["t"]), rep["paid_C"], REPAIR_HINT])
		if rep["kind"] == "thermal":
			lines.append("热修完成后暂停发电，需手动恢复；维修不降温")
		return g
	var why: Array = Commands.repair_reasons(cat, w, d["id"], st)
	if st == "ok":
		g["repair_text"] = "维修"
		lines.append("维修：" + Reasons.join(cat, why))
		return g
	var q := Commands.repair_quote(cat, d)
	g["repair_text"] = ("热修…（%d 金币 · %d 秒）" if q["kind"] == "thermal" else "维修（%d 金币 · %d 秒）") % [q["fee_C"], q["dur_s"]]
	g["repair_ok"] = editable() and why.is_empty()
	lines.append("%s：%d 金币（等级 %d），%d 秒；期间不发电，散热继续" % [REPAIR_TEXT[q["kind"]], q["fee_C"], d["level"], q["dur_s"]])
	for r in why:
		bad.append("· 不能维修：" + Reasons.text(cat, r))
	return g


func _gen_rows(w: Dictionary, d: Dictionary) -> void:
	_panel_rows.append_array(gen_state_rows(cat, w, d, view.art_theme))


func _storage_row(w: Dictionary, d: Dictionary) -> void:
	var step: Dictionary = session.last_step
	var perf := Feedback.field(step, d["field"]) if step.get("t", -2) + 1 == w["t"] else {}
	_panel_rows.append_array(storage_state_rows(d, perf, view.art_theme))


## B04 detail rows of a generator (badge + Chinese text per real condition, most severe first),
## then the field switch, the auto-maintenance setting (not a repair) and the repair progress.
## Progress = elapsed / the model duration; frame floor(8 x progress) capped at 7, so the full bar
## (frame 8) never shows before the model finishes the repair.
static func gen_state_rows(cat, w: Dictionary, d: Dictionary, theme: String) -> Array:
	var rows: Array = []
	var bp := Vector2(ArtB04.BADGE_PX, ArtB04.BADGE_PX)
	for m in FieldView.status_modes(d):
		rows.append({"icons": [ArtB04.badge(m, theme)], "size": bp, "text": FieldView.MODE_TEXT[m]})
	var fr := World.field_rec(w, d["field"])
	if fr["paused"]:
		rows.append({"icons": [ArtB04.badge("paused", theme)], "size": bp, "text": "本场地已暂停发电（场地开关）"})
	if fr["auto_maint"] and "T2-01" in w["researched"]:
		rows.append({"icons": [ArtB04.badge("auto-maintenance", theme)], "size": bp, "text": "自动维护已开启（设置，不是正在维修）"})
	var rep = d["repair"]
	if rep != null:
		var dur: int = cat.repair_duration_s(d["kind"], rep["kind"] == "thermal")
		var left := clampi(rep["end_t"] - w["t"], 0, dur)
		var done := dur - left
		rows.append({"icons": [ArtB04.repair_frame(theme, mini(ArtB04.REPAIR_FRACTIONS.size() - 2, done * 8 / dur))],
			"size": Vector2(ArtB04.REPAIR_UNITS[0], ArtB04.REPAIR_UNITS[1]),
			"text": "维修进度 %d%% · 剩 %d 秒" % [mini(99, done * 100 / dur), left]
				+ ("（下一经营秒完成）" if left == 0 else "")})
	return rows


## B04 storage flow row (S1/S2/S3 only) from the real published delta of this device in the
## latest operating second: charge ↓, discharge ↑ (a fixed screen axis), 0 = stopped (no motion).
## No published second for the current time = pending, no motion.
static func storage_state_rows(d: Dictionary, perf: Dictionary, theme: String) -> Array:
	if not (d["kind"] in ArtB04.STORAGE_KINDS):
		return []
	var sz := Vector2(ArtB04.STORAGE_UNITS[0], ArtB04.STORAGE_UNITS[1]) * 0.5
	var i: int = perf["in"]["s_ids"].find(d["id"]) if not perf.is_empty() else -1
	if i < 0:
		return [{"icons": [], "size": sz, "text": "充放电：待下一经营秒"}]
	var ch: int = perf["out"]["s_ch"][i]
	var dis: int = perf["out"]["s_dis"][i]
	var delta := ch - dis
	if delta == 0:
		return [{"icons": [], "size": sz, "text": "充放电：停止（本秒无净充放）"}]
	var dir := "charge" if delta > 0 else "discharge"
	var icons: Array = []
	for f in ArtB04.STORAGE_FRAMES:
		icons.append(ArtB04.storage_frame(dir, theme, f))
	var txt := ("充电 ↓ %s 电量/秒" if delta > 0 else "放电 ↑ %s 电量/秒") % Feedback.amount(absi(delta))
	return [{"icons": icons, "fps": float(ArtB04.STORAGE_FRAMES), "size": sz, "text": txt}]


## Heat a generator kind adds per running second at full output (mH), current research.
func _heat_rate(kind: String, level: int) -> int:
	return session.eco.rates(session.world["researched"])["kind"][kind][level]["heat"]


func _cool_text(adj: Array, heat_rate: int) -> String:
	if adj.is_empty():
		return "没有相邻散热设施" + ("" if heat_rate > 0 else "（本机不产热）")
	var ids: PackedStringArray = []
	for id in adj:
		ids.append("#%d" % id)
	return "相邻散热设施 %d 台（%s）" % [adj.size(), " ".join(ids)]


## Heat in H from mH, exact ("12", "100.5", "0.125").
static func _h(mh: int) -> String:
	var s := "%d" % (mh / 1000)
	if mh % 1000 != 0:
		s += (".%03d" % (mh % 1000)).rstrip("0")
	return s


# ------------------------------------------------------------------ UI actions


## R3 S3 (BUILD-LOCKED): open a locked kind's conditions (ends a running build; builds nothing).
func _on_locked_kind(k: String) -> void:
	if building_kind() != "":
		input.end_build()
	selected = 0
	_set_locked_kind(k)


func _set_locked_kind(k: String) -> void:
	locked_kind = k
	menu.locked_open = k
	_refresh()


func _on_kind(k: String) -> void:
	if not navigation_pages.has("build") or not World.field_rec(session.world, "F01").get("enabled", false): return
	locked_kind = ""
	menu.locked_open = ""
	build_open = true
	input.begin_build(k)
	view.grab_focus()
	_refresh()


func _on_move_btn() -> void:
	input.begin_key_move()
	view.grab_focus()
	_refresh()


func _open_expansion(eid: String) -> void:
	if not navigation_pages.has("build") or _top_modal() != null: return
	if tutorial_panel != null and tutorial_panel.is_close_click_guarded(): return
	if input.st != input.IDLE and input.st != input.BUILD:
		return
	if input.st == input.BUILD:
		input.end_build()
	dialog.art_theme = view.art_theme
	dialog.open(cat, session.world, fid, eid, Commands.expansion_reasons(cat, session.world, fid, eid))


## A3: a left click on a fogged (unpurchased expansion) cell — open the purchase dialog, like the
## 扩建 buttons do. Ignored while the world cannot be edited (the buttons are disabled there too).
func _on_fog_click(eid: String) -> void:
	if not editable() or _top_modal() != null:
		return
	if tutorial_panel != null and tutorial_panel.is_close_click_guarded():
		return
	_open_expansion(eid)


## FT-07 layout modal over the whole window: the map input of the main view is ended first; the
## world keeps running underneath and nothing is paused.
func _open_layout() -> void:
	if not navigation_pages.has("build"): return
	if session == null or session.world.is_empty() or layout_dlg.visible or information.visible:
		return
	if building_kind() != "":
		input.end_build()
	input.focus_lost()
	dialog.close()
	confirm.close()
	layout_dlg.open(self)
	_refresh()


func entered_region() -> void:
	if not navigation_pages.has("build"):
		navigation_pages["build"] = true
		persist_navigation_state()


func visited_devices() -> void:
	if not navigation_state.get("devices_visited", false):
		navigation_state["devices_visited"] = true
		persist_navigation_state()


func _skip_guide() -> void:
	var r: Dictionary = session.submit("onboarding", [{"skipped": true}]) if session != null and session.state == "ready" else {"ok": false, "reasons": [{"code": "NOT_READY", "text": "当前尚未就绪，跳过状态未保存"}]}
	_after(r, "跳过引导", func(x: Dictionary) -> void:
		var ob_now: Dictionary = session.world.get("onboarding", {}) if session != null else {}
		if x["ok"] and bool(ob_now.get("skipped", false)):
			navigation_state["guide_skipped"] = true
			persist_navigation_state()
			_tut_card_dismissed = true
			if onboarding_guide != null:
				onboarding_guide.reset_state()
			var _skip_seq: int = session.last_saved_seq
			set_save_notice(
				"已跳过新手引导（第 %d 代已保存），可随时在左侧「任务」中查看步骤与奖励。" % _skip_seq,
				"已跳过新手引导（第 %d 代正在同步至持久库，请稍候…），可随时在左侧「任务」中查看步骤与奖励。" % _skip_seq,
				"跳过新手引导同步失败（第 %d 代，请点重试）" % _skip_seq)
			_refresh()
		else:
			notice = "跳过引导未能保存，请先重试保存后再试。"
			_refresh())


func _finish_guide() -> void:
	var r: Dictionary = session.submit("onboarding", [{"done": true}]) if session != null and session.state == "ready" else {"ok": false, "reasons": []}
	_after(r, "完成引导", func(x: Dictionary) -> void:
		if x["ok"]:
			navigation_state["onboarding_done"] = true
			persist_navigation_state()
			_tut_card_dismissed = true
			if onboarding_guide != null:
				onboarding_guide.reset_state()
			notice = "已正式接管电厂！后续长期目标可在左侧「任务」面板查看。"
			_refresh())


## Persists navigation_state to navigation-progress.txt. If the file is temporarily unwritable
## or lock is unavailable, keeps _nav_persist_dirty = true so _process() / _update_navigation()
## automatically retries and flushes once writable again without losing maint_pending or dismissals.
func persist_navigation_state() -> bool:
	if session == null or session.store == null:
		return false
	if not session.store.locked:
		_nav_persist_dirty = true
		return false
	var res: Dictionary = NavigationProgress.remember(session.store, navigation_state)
	if bool(res.get("ok", false)):
		_nav_persist_dirty = false
		_nav_retry_acc = 0.0
		return true
	_nav_persist_dirty = true
	return false


func _update_navigation() -> void:
	var w: Dictionary = session.world
	if w.is_empty():
		return
	if navigation_root != session.root:
		navigation_root = session.root
		_legacy_migration_pending = false
		_nav_persist_dirty = false
		_nav_retry_acc = 0.0
		navigation_state = NavigationProgress.restore(navigation_root)
		navigation_pages = navigation_state["pages"]
	# Immediately persist any offline catch-up repairs committed in the latest batch (including mid-recovery
	# segmented batches and retry() commits after a write fault) so closing before recovery finishes never loses them.
	var off_rep_evs: Array = session.take_offline_repaired_events() if session.has_method("take_offline_repaired_events") else []
	if not off_rep_evs.is_empty():
		if not navigation_state.has("maint_pending"):
			navigation_state["maint_pending"] = {}
		var mp_now: Dictionary = navigation_state["maint_pending"]
		var md_now: Dictionary = navigation_state.get("maint_dismissed", {})
		var mp_dirty := false
		for ev in off_rep_evs:
			var edid: int = int(ev.get("id", 0))
			var eth: bool = bool(ev.get("thermal", false))
			var eend: int = int(ev.get("end_t", 0))
			if edid <= 0:
				continue
			var ekey := "%d:recovered:%d" % [edid, eend]
			if NavigationProgress.is_maint_dismissed(md_now, ekey):
				continue
			var cur_mp: Dictionary = mp_now.get(edid, {})
			if cur_mp.is_empty() or bool(cur_mp.get("thermal", false)) != eth or int(cur_mp.get("end_t", -1)) != eend:
				mp_now[edid] = {"thermal": eth, "end_t": eend}
				mp_dirty = true
		if mp_dirty:
			persist_navigation_state()
	elif _nav_persist_dirty:
		persist_navigation_state()
	# Atomic baseline legacy migration: regardless of whether navigation-progress.txt is missing,
	# stale, or corrupted, persist all already-satisfied tasks + legacy=true atomically to world-*.json.
	if not w.has("claimed_rewards") and cat != null and World.is_legacy_world(w):
		if session.state == "ready" and not _legacy_migration_pending:
			var init_eval: Dictionary = TaskSystem.evaluate(cat, w, navigation_state)
			var claimed_ids: Array = TaskSystem.legacy_inferred_claimed_ids(cat, w, navigation_state, session.root)
			var ob_patch := {
				"legacy": true,
				"started": false,
				"done": bool(init_eval.get("main_done", false)) or bool(navigation_state.get("onboarding_done", false)),
				"skipped": bool(navigation_state.get("guide_skipped", false)),
			}
			_legacy_migration_pending = true
			var mres: Dictionary = session.submit("migrate_legacy_onboarding", [claimed_ids, ob_patch])
			var on_migrated := func(x: Dictionary, is_async: bool) -> void:
				_legacy_migration_pending = false
				if x["ok"]:
					navigation_state["claimed"] = World.claimed_rewards_map(session.world)
					var ob_m: Dictionary = session.world.get("onboarding", {})
					navigation_state["guide_skipped"] = bool(ob_m.get("skipped", false))
					navigation_state["onboarding_started"] = bool(ob_m.get("started", false))
					navigation_state["onboarding_done"] = bool(ob_m.get("done", false))
					if not navigation_state["claimed"].has("STEP_5") and session.world.get("researched", ["T1-00"]).size() == 1 and Dec.parse(str(session.world.get("rp_uRP", "0")))["v"] < 10000000:
						navigation_state["devices_visited"] = false
					persist_navigation_state()
					if is_async:
						_refresh()
			if mres.has("queued"):
				_held[mres["queued"]] = func(x: Dictionary) -> void: on_migrated.call(x, true)
			else:
				on_migrated.call(mres, false)
			if session.world.has("claimed_rewards"):
				w = session.world
	# Authoritative sync from world-*.json (overrides stale or missing navigation-progress.txt).
	if w.has("claimed_rewards"):
		navigation_state["claimed"] = World.claimed_rewards_map(w)
	if w.has("onboarding") and typeof(w["onboarding"]) == TYPE_DICTIONARY:
		var ob_w: Dictionary = w["onboarding"]
		navigation_state["guide_skipped"] = bool(ob_w.get("skipped", false))
		navigation_state["onboarding_started"] = bool(ob_w.get("started", false))
		navigation_state["onboarding_done"] = bool(ob_w.get("done", false))
	if not World.field_rec(w, "F01").get("enabled", false):
		navigation_pages.clear()
		navigation_pages["region"] = true
		navigation_pages["build"] = true
		return
	var before := navigation_pages.size()
	var complete: Array = w["tutorial"].get("completed", [])
	var has_sold: bool = "TUT-01" in complete or w["researched"].size() > 1 or Dec.parse(w["rp_uRP"])["v"] > 0
	var enabled_fields := 0
	var any_auto: bool = "T2-01" in w["researched"]
	var life_drop: bool = "TUT-02" in complete
	for f in w["fields"]:
		if f["enabled"]:
			enabled_fields += 1
		if f.get("auto_maint", false):
			any_auto = true
		var ach: Dictionary = f.get("ach", {})
		if ach.get("a02_sold", false) or str(ach.get("sale_uC", "0")) != "0":
			has_sold = true
	for d in w["devices"]:
		var kd: Dictionary = cat.kinds[d["kind"]]
		if kd["role"] == "generator" and d["life_ms"] != null and int(d["life_ms"]) < int(kd["life_running_s"]) * 1000:
			life_drop = true
		if d["status"] in ["normal_expired", "heat_broken"] or d["repair"] != null:
			life_drop = true
	var discovered: PackedStringArray = []
	if has_sold and not navigation_pages.has("research"):
		navigation_pages["research"] = true
		_newly_unlocked_pages["research"] = true
		discovered.append("「研究」入口已开放！可查看并研究首项科技。")
	if (w["devices"].size() >= 3 or life_drop) and not navigation_pages.has("devices"):
		navigation_pages["devices"] = true
		_newly_unlocked_pages["devices"] = true
		discovered.append("「设备」入口已开放！可集中查看设备运行与耐久状态。")
	var ops_trigger: bool = enabled_fields >= 2 or any_auto or navigation_state.get("offline_settled", false) or not recovery_records.is_empty() or session.state == "bankrupt"
	if ops_trigger and not navigation_pages.has("operations"):
		navigation_pages["operations"] = true
		_newly_unlocked_pages["operations"] = true
		discovered.append("「运营」入口已开放！可查看场地收支与自动维护设置。")
	if navigation_pages.size() != before:
		persist_navigation_state()
	if not discovered.is_empty():
		navigation_notices.append_array(discovered)
		var nav_msg := " ".join(discovered)
		notice = nav_msg if notice.is_empty() else "%s｜%s" % [notice, nav_msg]


func _claim_completed_tasks() -> void:
	if session == null or session.state != "ready" or _reward_pending or _legacy_migration_pending or _task_eval.is_empty():
		return
	if not session.world.has("claimed_rewards") and World.is_legacy_world(session.world):
		return
	if not World.field_rec(session.world, "F01").get("enabled", false):
		return
	for row in _task_eval.get("main", []) + _task_eval.get("goals", []):
		if row["done"] and not row.get("claimed", false):
			var tid: String = row["id"]
			var cc := int(row.get("reward_C", 0))
			var rp := int(row.get("reward_RP", 0))
			if cc > 0 or rp > 0:
				_reward_pending = true
				var res: Dictionary = session.submit("task_reward", [cc, rp, tid])
				_after(res, "任务奖励", func(x: Dictionary) -> void:
					_reward_pending = false
					if x["ok"]:
						navigation_state["claimed"][tid] = true
						persist_navigation_state()
						if not x.get("already_claimed", false):
							notice = "任务完成「%s」：获得 %s！" % [row["title"], TaskSystem.reward_text(row)]
						_refresh())
			break


func _refresh_rail_badges() -> void:
	var inc := int(_task_eval.get("incomplete_count", 0))
	if rail_tutorial_btn != null:
		rail_tutorial_btn.text = ("任务 (%d)" % inc) if inc > 0 else "任务"
	for page in information_buttons:
		var btn: Button = information_buttons[page]
		var new_dot: Control = btn.get_node_or_null("NewUnlockDot")
		if new_dot == null:
			new_dot = Panel.new()
			new_dot.name = "NewUnlockDot"
			new_dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var sb := StyleBoxFlat.new()
			sb.bg_color = Color("#ffca28")
			sb.set_corner_radius_all(4)
			new_dot.add_theme_stylebox_override("panel", sb)
			new_dot.size = Vector2(8, 8)
			btn.add_child(new_dot)
		new_dot.position = Vector2(maxf(btn.size.x - 12, 0), 4)
		new_dot.visible = _newly_unlocked_pages.has(page)


func _current_guide_target() -> Control:
	if onboarding_guide != null and onboarding_guide.visible and onboarding_guide.active:
		return onboarding_guide.target_control
	return null


func _legacy_current_guide_target_unused() -> Control:
	if not tutorial_card.visible or _task_eval.is_empty():
		return null
	if tutorial_panel.visible or settings_panel.visible or history.visible or help_panel.visible or layout_dlg.visible or dialog.visible:
		return null
	var cur = _task_eval.get("current_step")
	if cur == null:
		return null
	match cur["id"]:
		"STEP_1":
			if information.visible and information.page == "region":
				if information.confirmation.visible:
					return information.confirmation.ok_btn
				return information.region_cards["F01"]["button"]
			return information_buttons.get("region")
		"STEP_2":
			if information.visible:
				return information.back
			if building_kind() != "":
				return null
			if not build_open:
				return nav_build_btn
			if not _task_eval.get("has_gen", false):
				return menu._buttons.get("G1")
			return menu._buttons.get("C1")
		"STEP_3":
			if information.visible:
				return information.back
			if building_kind() != "":
				return null
			if not build_open:
				return nav_build_btn
			var miss: Array = _task_eval.get("missing_chain", [])
			if not miss.is_empty():
				return menu._buttons.get(miss[0])
			return null
		"STEP_4":
			if information.visible and information.page == "research":
				if information.confirmation.visible:
					return information.confirmation.ok_btn
				if information.research_cards.has("T1-01"):
					return information.research_cards["T1-01"]["button"]
			if not _task_eval.get("has_research_dev", false) and Dec.parse(session.world["rp_uRP"])["v"] == 0:
				if building_kind() != "":
					return null
				if not build_open:
					return nav_build_btn
				return menu._buttons.get("R1")
			return information_buttons.get("research")
		"STEP_5":
			if information.visible:
				return null
			if navigation_pages.has("devices") and not navigation_state.get("devices_visited", false):
				return information_buttons.get("devices")
			if navigation_pages.has("operations"):
				return information_buttons.get("operations")
			return information_buttons.get("region")
	return null


func _draw_guide_highlight() -> void:
	var target := _current_guide_target()
	if target == null or not is_instance_valid(target) or not target.is_visible_in_tree():
		return
	var rect := target.get_global_rect().grow(3.0)
	var alpha := 0.55 + 0.45 * sin(_guide_pulse_t)
	_guide_highlight.draw_rect(rect.grow(2.0), Color(1.0, 0.84, 0.25, alpha * 0.30), false, 4.0)
	_guide_highlight.draw_rect(rect, Color(1.0, 0.84, 0.25, alpha), false, 2.5)


func _open_information(page: String) -> void:
	if not navigation_pages.has(page): return
	_newly_unlocked_pages.erase(page)
	if page == "devices":
		visited_devices()
	if session==null or session.world.is_empty() or layout_dlg.visible or dialog.visible or confirm.visible or recovery_results.visible: return
	if building_kind()!="": input.end_build()
	input.focus_lost()
	_information_source_key = "map/page/" + page
	information.open(self,page)
	if onboarding_guide != null:
		onboarding_guide.sync(self, _task_eval)


func _information_source():
	for button in information_buttons.values():
		if _navigation_control(button) and button.get_meta("focus_key", "") == _information_source_key:
			return button
	return null


func _navigation_control(control) -> bool:
	return is_instance_valid(control) and control is Control and control.is_visible_in_tree() and not (control is BaseButton and control.disabled)


## Explicit map + entry ring: the map deliberately remains FOCUS_CLICK.
func _map_focus_ring() -> Array:
	var ring: Array = []
	for control in [view, information_buttons.get("region"), information_buttons.get("operations"), information_buttons.get("research"), information_buttons.get("devices")]:
		if _navigation_control(control): ring.append(control)
	return ring


func _on_buy(eid: String) -> void:
	var r: Dictionary = session.submit("buy_expansion", [fid, eid])
	if r.has("queued"):
		dialog.close()
	_after(r, "购买 %s" % eid, func(x: Dictionary) -> void:
		# R9b (A2-P2-01, R9d2 addendum §2): saved (ok) -> clearing in progress until the map's fade ends
		# (_on_obstacles_cleared switches to the completed sentence); a refusal never committed -> 未生效; a
		# save failure leaves the result unconfirmed -> the safety sentence before the original error.
		if x["ok"]:
			dialog.close()
			_buy_head = "已购买扩建土地 %s：+%d 格，花费 %s 金币。" % [eid.get_slice("-", 1), _exp_cells(eid), IncomeSummary.coins_int(cat.expansions[eid]["cost_C"])]
			_buy_clearing = eid
			notice = _buy_head + EXP_CLEARING
		else:
			if dialog.visible and dialog.eid == eid:
				dialog.set_world(session.world, x["reasons"])
			if x["reasons"].any(func(r): return r.get("code", "") == "SAVE_FAILED"):
				notice = "未确认 %s：%s%s" % [eid, EXP_UNKNOWN, Reasons.join(cat, x["reasons"])]
			else:
				notice = "未购买 %s：%s。%s" % [eid, Reasons.join(cat, x["reasons"]), EXP_NOT_APPLIED])


## R9b (A2-P2-01, R9d2 addendum §2): expansion feedback sentences (existing notice consumer only).
const EXP_CLEARING := "扩建已保存，正在清理本次扩建范围内的可移除障碍，永久地形保留。"
const EXP_CLEARED := "扩建已保存，本次扩建范围内的可移除障碍已清除，永久地形保留。"
const EXP_NOT_APPLIED := "本次扩建未生效，土地与障碍保持购买前状态。"
const EXP_UNKNOWN := "扩建结果尚未确认，请先处理保存或恢复错误，再核对土地状态。"
var _buy_head := ""
var _buy_clearing := ""


## The bought pack's obstacle layer finished fading: the completed sentence, only if the notice still shows the
## in-progress one for that purchase (a newer notice is never overwritten).
func _on_obstacles_cleared(eid: String) -> void:
	if eid == _buy_clearing and notice == _buy_head + EXP_CLEARING:
		notice = _buy_head + EXP_CLEARED
		_refresh()
	if eid == _buy_clearing:
		_buy_clearing = ""


## Cells of expansion eid on this field (all buildable once it is bought).
func _exp_cells(eid: String) -> int:
	var f: Dictionary = cat.fields[fid]
	var n := 0
	for y in f["h"]:
		for x in f["w"]:
			if World.land(cat, session.world, fid, x, y)["eid"] == eid:
				n += 1
	return n


func _on_retry() -> void:
	if session != null and session.state == "ready" and SaveRoot.web_fs_sync_failed():
		SaveRoot.retry_web_fs()
		var rseq: int = session.last_saved_seq
		var rprev := _offline_prev_saved_seq(rseq)
		if rprev >= 0 and _is_offline_notice(notice):
			var sum_sfx := ("；" + _offline_result_summary) if not _offline_result_summary.is_empty() else ""
			set_save_notice(
				"离线经营结果已保存：%s（已更新至第 %d 代）；可查看“离线结果”" % [_offline_result_summary, rseq],
				"上一笔离线结果（第 %d 代）已保存，最新进度（第 %d 代）正在同步至持久库，请稍候…%s" % [rprev, rseq, sum_sfx],
				"上一笔离线结果（第 %d 代）已保存，最新进度（第 %d 代）同步失败（请点重试）" % [rprev, rseq])
		else:
			set_save_notice(
				"已保存（第 %d 代）" % rseq,
				"第 %d 代正在重试同步至持久库，请稍候…" % rseq,
				"同步失败（第 %d 代，请点重试）" % rseq)
		_refresh_save()
		_refresh_halt_bar()
		_sync_recovery_results_state()
		_refresh()
		return
	var nr: bool = session.pending_new_round
	var r: Dictionary = session.retry()
	if r["ok"]:
		if nr:
			set_save_notice(
				"新一轮已开始（第 %d 轮），已保存（第 %d 代）" % [session.world["round_index"], session.last_saved_seq] + NEW_ROUND_KEPT,
				"新一轮已开始（第 %d 轮），第 %d 代正在同步至持久库，请稍候…" % [session.world["round_index"], session.last_saved_seq] + NEW_ROUND_KEPT,
				"新一轮同步失败（第 %d 代，请点重试）" % session.last_saved_seq)
		else:
			set_save_notice(
				"重试成功，已保存（第 %d 代）" % session.last_saved_seq,
				"重试成功，第 %d 代正在同步至持久库，请稍候…" % session.last_saved_seq,
				"重试同步失败（第 %d 代，请点重试）" % session.last_saved_seq)
	else:
		notice = "重试未成功：" + Reasons.join(cat, r["reasons"])
	_refresh()


# ---- FIRST-RUN-HOTFIX: blocked screen "新开一局（保留旧档）"


## The blocked screen's archive entry opens the confirmation; the exact backup path is computed again
## at execution time (a name collision takes the next free name, never overwriting). The filesystem
## work lives in SaveRoot: this file stays free of settings / file APIs / the user directory.
func _open_archive_new_run() -> void:
	if session == null or session.state != "blocked" or session.lock_conflict:
		return
	_open_confirm({"tag": "archive_new_run"})


## Backup directory name: <save-root>-backup-<YYYYMMDD-HHMMSS>, with -1, -2 … on a collision.
## Content version shown to the player ("1.0.1" of formal-f1-content-1.0.1).
func _content_version() -> String:
	var id: String = preload("res://src/formal/content/catalog.gd").CONTENT_ID
	return id.get_slice("content-", 1) if id.contains("content-") else id


func _archive_backup_path() -> String:
	return SaveRoot.backup_path_for(session.root)


## UI-IMPL-R3 R2 (C-01): the failure notice of 新开一局（保留旧档）, from the real result: the old save is
## in its old place, or (the rename back failed) in the backup folder. Folder names only, no full path.
static func archive_failure_notice(r: Dictionary, src: String, backup_exists: bool, src_exists: bool) -> String:
	var in_backup: bool = String(r["error"]).contains("放回失败") or (backup_exists and not src_exists)
	var where: String = ("旧档在备份目录 %s（与原存档目录同级），未删除；需要时可把它改回原名 %s" % [String(r["backup"]).get_file(), src.get_file()]) \
		if in_backup else "旧档仍在原位置 %s，未改动" % src.get_file()
	return "开新局未完成：" + String(r["error"]).get_slice("，且", 0) + "；" + where


## Rename the incompatible save directory to its backup name (nothing is deleted: every old file is
## moved as-is), recreate an empty save directory and restart the Session on it, which creates a fresh
## world of the current content version. On any failure the rename is rolled back and the old save
## stays exactly where it was.
func _archive_and_new_run() -> void:
	var src: String = session.root
	# Release our writer lock first, so the backup directory carries no stale lock: if the player
	# later restores the backup by renaming it back, it opens writable at once.
	session.shutdown()
	var r: Dictionary = SaveRoot.archive_for_new_run(src)
	if not r["ok"]:
		# UI-IMPL-R3 R2 (C-01): say where the old save really is. The rename back can itself fail
		# (SaveRoot.archive_for_new_run): then it is in the backup folder, not in its old place.
		notice = archive_failure_notice(r, src, DirAccess.dir_exists_absolute(r["backup"]), DirAccess.dir_exists_absolute(src))
		_refresh()
		return
	notice = "已把旧档完整备份到 %s（与原存档目录同级，未删除任何文件），现在开新局" % r["backup"].get_file()
	_refresh()
	session.start(args)
	_on_session()


# ---- generator: repair / cancel repair / switch (FT-01 §1, §4)

func _field_switch(key: String) -> void:
	var f := World.field_rec(session.world,fid)
	var r: Dictionary = session.submit(key,[fid,not f[key]])
	var what: String = (("关闭" if f[key] else "开启") + "自动维护") if key == "auto_maint" else (("恢复" if f[key] else "暂停") + "本场发电")
	_after(r, what, func(x: Dictionary) -> void:
		if x["ok"]:
			set_save_notice("本场设置已保存", "本场设置正在同步至持久库（第 %d 代，请稍候…）" % session.last_saved_seq, "本场设置同步失败（第 %d 代，请点重试）" % session.last_saved_seq)
		else:
			_clear_pending_save_notice()
			notice = Reasons.join(cat,x["reasons"]))


func _upgrade_effect(d: Dictionary) -> String:
	var role: String = cat.kinds[d["kind"]]["role"]
	var tab: Array = session.eco.rates(session.world["researched"])["kind"][d["kind"]]
	var a: Dictionary = tab[d["level"]]
	var b: Dictionary = tab[mini(2,d["level"]+1)]
	var keys: Array
	match role:
		# R9b (A2-P2-02): Chinese units on the confirmation (电量/秒, 热量/秒, 电量).
		"generator": keys = [["power","出力","电量/秒"],["heat","新增热","热量/秒"]]
		"cooler": keys = [["cool","散热","热量/秒"]]
		"storage": keys = [["cap","容量","电量"],["chg","充电","电量/秒"],["dis","放电","电量/秒"]]
		"research": keys = [["load","科研耗电上限","电量/秒"]]
		"customer": keys = [["svc","接入吞吐","电量/秒"]]
		_: keys = [["thr","吞吐","电量/秒"]]
	var lines: PackedStringArray = []
	for item in keys:
		var av: int = a[item[0]][session.eco.phase_index(session.world["t"])] if item[0] == "power" else a[item[0]]
		var bv: int = b[item[0]][session.eco.phase_index(session.world["t"])] if item[0] == "power" else b[item[0]]
		lines.append("%s %s→%s %s" % [item[1],Feedback.amount(av),Feedback.amount(bv),item[2]])
	return "；".join(lines)


func _open_upgrade() -> void:
	var d := World.device(session.world,selected)
	if d.is_empty() or not editable(): return
	_open_confirm({"tag":"upgrade","id":d["id"],"level":d["level"]})


func _on_repair() -> void:
	var d := World.device(session.world, selected)
	if d.is_empty():
		return
	if d["status"] == "heat_broken":
		# Heat repair needs an explicit confirmation (FT-01 §4).
		_open_confirm({"tag": "heat_repair", "id": d["id"], "status": d["status"]})
		return
	_submit_repair(d["id"], d["status"])


## CAS repair with the status the player saw / confirmed.
func _submit_repair(id: int, expect: String) -> void:
	var r: Dictionary = session.submit("repair", [id, expect])
	_after(r, "维修 #%d" % id, func(x: Dictionary) -> void:
		if x["ok"]:
			var rep: Dictionary = World.device(session.world, id)["repair"]
			notice = "已开始%s（#%d %s）：花费 %s 金币，%d 秒后完成" % [REPAIR_TEXT[rep["kind"]], id, cat.kinds[World.device(session.world, id)["kind"]]["name"], IncomeSummary.coins_int(rep["paid_C"]), rep["end_t"] - session.world["t"]]
			if rep["kind"] == "thermal":
				notice += "；修完后暂停发电，需手动恢复；维修不降温"
		else:
			notice = "未维修 #%d：%s" % [id, Reasons.join(cat, x["reasons"])])


func _open_cancel_repair() -> void:
	var d := World.device(session.world, selected)
	if d.is_empty() or d["repair"] == null:
		return
	_open_confirm({"tag": "cancel_repair", "id": d["id"], "status": d["status"]})


func _on_gen_toggle() -> void:
	var d := World.device(session.world, selected)
	if d.is_empty():
		return
	var on: bool = not d["gen_on"]
	var r: Dictionary = session.submit("gen_on", [d["id"], on])
	var what: String = "恢复发电" if on else "暂停发电"
	_after(r, "#%d %s" % [d["id"], what], func(x: Dictionary) -> void:
		notice = ("#%d 已%s" % [d["id"], what]) if x["ok"] else ("#%d 未%s：%s" % [d["id"], what, Reasons.join(cat, x["reasons"])]))


# ---- end of round (FT-01 §1/§4, FT-02 §10.6)


func _open_new_round() -> void:
	if session.state != "ready" and session.state != "bankrupt":
		return
	if input.st != input.IDLE and input.st != input.BUILD:
		return
	if input.st == input.BUILD:
		input.end_build()
	dialog.close()
	_open_confirm({"tag": "new_round"})


# ---- confirmation dialog


func _open_confirm(a: Dictionary) -> void:
	move_child(confirm,get_child_count()-1)
	confirm_args = a
	_fill_confirm()


## (Re)composes the open confirmation from the current world (temperature, coins, time left).
func _fill_confirm() -> void:
	var w: Dictionary = session.world
	var tag: String = confirm_args.get("tag", "")
	var lines: PackedStringArray = []
	confirm.ok_btn.disabled = false
	match tag:
		"risk_details":
			confirm.open(tag, "风险详情", [confirm_args["text"]], "关闭", "返回")
		"upgrade":
			var d := World.device(w,confirm_args["id"])
			var rs := Commands.upgrade_reasons(cat,w,confirm_args["id"],confirm_args["level"])
			if not d.is_empty():
				lines.append("仅升级 #%d %s：等级 %d→等级 %d" % [d["id"],d["kind"],confirm_args["level"],mini(2,confirm_args["level"]+1)])
				if confirm_args["level"] < 2: lines.append("本次费用 %d 金币；%s" % [cat.kinds[d["kind"]]["upgrade_C"][confirm_args["level"]],_upgrade_effect(d)])
			lines.append("占地、位置、温度、剩余寿命、现有库存与实际建造购价保持；同类其它设备不变，新建仍为等级 0")
			if not rs.is_empty(): lines.append(Reasons.join(cat,rs))
			confirm.open(tag,"%s · 单座升级确认" % (d["kind"] if not d.is_empty() else ""),lines,"确认升级")
			confirm.ok_btn.disabled = not editable() or not rs.is_empty()
		"heat_repair":
			var d := World.device(w, confirm_args["id"])
			if d.is_empty():
				confirm.open(tag, "热修确认", ["设备已不存在"], "确认热修")
				return
			var q := Commands.repair_quote(cat, d)
			var adj := Commands.adjacent_coolers(cat, w, d["field"], d["kind"], d["x"], d["y"], d["rot"])
			var have: int = Dec.coins_floor_C(World.coins_uC(w))
			# R9g14b4: player words — no kind code; heat as 热量 like the other pages.
			lines.append("设备：#%d %s（等级 %d）" % [d["id"], cat.kinds[d["kind"]]["name"], d["level"]])
			lines.append("类别：%s" % STATUS_TEXT[confirm_args["status"]])
			lines.append("费用：%d 金币（一次付清，取消不退）" % q["fee_C"])
			lines.append("时长：%d 秒（期间不发电，散热继续）" % q["dur_s"])
			lines.append("当前温度 %s 热量；维修不降温；热修后暂停" % _h(d["heat_mH"]))
			lines.append("散热：" + _cool_text(adj, _heat_rate(d["kind"], d["level"])))
			lines.append("修完后需手动“恢复发电”；热量仍高于 100 时发电，每秒额外损失 10 秒寿命")
			lines.append("当前金币 %d，%s" % [have, "维修后剩余 %d 金币" % (have - q["fee_C"]) if have >= q["fee_C"] else "不足（还差 %d 金币）" % (q["fee_C"] - have)])
			confirm.open(tag, "%s · 热修确认（#%d）" % [STATUS_TEXT[confirm_args["status"]], d["id"]], lines, "确认热修 · %s 金币" % IncomeSummary.coins_int(q["fee_C"]))
		"cancel_repair":
			var d := World.device(w, confirm_args["id"])
			if d.is_empty() or d["repair"] == null:
				confirm.open(tag, "取消维修确认", ["设备已不在维修中"], "确认取消维修", "继续维修")
				return
			var rep: Dictionary = d["repair"]
			lines.append("取消 #%d %s 的%s（还剩 %d 秒）" % [d["id"], d["kind"], REPAIR_TEXT[rep["kind"]], maxi(0, rep["end_t"] - w["t"])])
			lines.append("已付 %d 金币不退还" % rep["paid_C"])
			lines.append("保留当前温度 %s H 和剩余寿命，回到“%s”" % [_h(d["heat_mH"]), STATUS_TEXT[d["status"]]])
			lines.append("取消后这台暂停发电，不会自动再修；需要时请手动维修或恢复发电")
			confirm.open(tag, "取消维修确认（#%d）" % d["id"], lines, "确认取消维修", "继续维修")
		"new_round":
			var bk: bool = session.state == "bankrupt"
			lines.append(("本轮已破产。" if bk else "") + "结束第 %d 轮，开始第 %d 轮。此操作不可撤销。" % [w["round_index"], w["round_index"] + 1])
			lines.append("清除：金币（重置为 %d）、全部设备（含库存、单座等级和维修）、已购扩建土地、已付费启用的场地、各场暂停与自动维护开关" % cat.initial_coins_C)
			lines.append("保留：科技（已研究 %d 项）、研究点 %d、成就、图纸" % [w["researched"].size(), Dec.parse(w["rp_uRP"])["v"] / 1000000])
			lines.append("新一轮只启用 %s，回到初始土地" % cat.fields["F01"]["name"])
			lines.append("保存成功才开始新一轮；保存失败会停在本轮并提示重试")
			confirm.open(tag, ("开始新一轮" if bk else "结束本轮") + " · 明确清除与保留", lines, "确认开始新一轮" if bk else "确认结束本轮")
		"archive_new_run":
			# R3 S2 (T-06): the design copy; the backup is named by its folder only (beside the save folder),
			# so no personal directory path appears on screen.
			lines.append("当前存档与内容 %s 不兼容。" % _content_version())
			lines.append("完整备份旧档后，在原位置创建当前版本的新档。")
			lines.append("不删除旧文件；失败时会尝试改回原名，并如实显示旧档所在位置，仍停留在当前界面。")
			lines.append("备份目录：%s（与原存档目录同级）" % _archive_backup_path().get_file())
			confirm.open(tag, "旧档 · 保留备份开新局", lines, "备份旧档并开新局")
		"takeover":
			# R3 S2 (T-08): takeover asks first; 保持只读 keeps everything as it is.
			lines.append("检测到存档占用或上次异常退出留下的锁。")
			lines.append("请先确认另一个游戏窗口已关闭。接管成功后重新读取存档。")
			lines.append("接管失败仍保持只读，不丢弃当前文件。")
			confirm.open(tag, "存档占用 · 接管确认", lines, "已关闭其他窗口，接管")
			confirm.cancel_btn.text = "保持只读"
		"reset_save":
			var chk: Dictionary = session.can_reset_save() if session != null else {"ok": false, "reason": "存档会话尚未就绪，暂时无法重置。"}
			if not chk["ok"]:
				lines.append(String(chk["reason"]))
				lines.append("本次不会修改或删除任何存档文件。")
				confirm.open(tag, "重置存档（从头开始）", lines, "确认重置并从头开始")
				confirm.ok_btn.disabled = true
			else:
				lines.append("将彻底清空以下游戏存档数据并立即从全新存档重新开始：")
				lines.append("• 当前全部经营进度、设备、金币、科技、研究点、蓝图（blueprints/）与异常隔离文件（quarantine/）")
				lines.append("• 任务与新手引导/左侧栏解锁进度（navigation-progress.txt）")
				lines.append("• 当前存档目录内的游戏历史备份目录（backup-YYYYMMDD-HHMMSS）")
				lines.append("此操作不可撤销；不会删除目录内的非游戏文件，也不会影响本次会话的界面缩放与主题设置。")
				lines.append("重置后将回到全新首次进入状态（F01 未解锁、初始金币，并重新展示第 1 步新手引导）。")
				confirm.open(tag, "重置存档（从头开始）", lines, "确认重置并从头开始")


func _on_confirm(tag: String) -> void:
	if tag == "risk_details":
		confirm.close()
		return  # informational only: no command or save mutation
	var a: Dictionary = confirm_args
	confirm.close()
	match tag:
		"upgrade":
			var r: Dictionary = session.submit("upgrade",[a["id"],a["level"]])
			_after(r, "升级 #%d" % a["id"], func(x: Dictionary) -> void:
				if x["ok"]:
					var _u_seq: int = session.last_saved_seq
					set_save_notice("本座升级已保存", "本座升级正在同步至持久库（第 %d 代，请稍候…）" % _u_seq, "本座升级同步失败（第 %d 代，请点重试）" % _u_seq)
				else:
					_clear_pending_save_notice()
					notice = "未升级："+Reasons.join(cat,x["reasons"]))
		"heat_repair":
			_submit_repair(a["id"], a["status"])
		"cancel_repair":
			var rep = World.device(session.world, a["id"]).get("repair")
			var r: Dictionary = session.submit("cancel_repair", [a["id"]])
			_after(r, "取消 #%d 维修" % a["id"], func(x: Dictionary) -> void:
				if x["ok"]:
					var nd := World.device(session.world, a["id"])
					var fee: String = ("已付 %d 金币 不退" % rep["paid_C"]) if rep != null else "已付维修费不退"
					notice = "已取消 #%d 维修：%s，回到“%s”，已暂停发电" % [a["id"], fee, STATUS_TEXT[nd["status"]]]
				else:
					notice = "未取消 #%d 维修：%s" % [a["id"], Reasons.join(cat, x["reasons"])])
		"new_round":
			var r: Dictionary = session.new_round()
			_after(r, "结束本轮并开始新一轮", func(x: Dictionary) -> void:
				if x["ok"]:
					h_select(0)
					set_save_notice(
						"新一轮已开始（第 %d 轮），已保存（第 %d 代）" % [session.world["round_index"], session.last_saved_seq] + NEW_ROUND_KEPT,
						"新一轮已开始（第 %d 轮），第 %d 代正在同步至持久库，请稍候…" % [session.world["round_index"], session.last_saved_seq] + NEW_ROUND_KEPT,
						"新一轮同步失败（第 %d 代，请点重试）" % session.last_saved_seq)
				else:
					notice = "未开始新一轮，仍在本轮：%s" % Reasons.join(cat, x["reasons"]))
		"archive_new_run":
			_archive_and_new_run()
		"takeover":
			_on_takeover()
		"reset_save":
			_reset_save_and_restart()


func _on_priority() -> void:
	var to: String = "sale" if World.field_rec(session.world, fid)["priority"] == "research" else "research"
	var r: Dictionary = session.submit("priority", [fid, to])
	var nm: String = "科研" if to == "research" else "售电"
	_after(r, "改为%s优先" % nm, func(x: Dictionary) -> void:
		notice = ("已改为%s优先" % nm) if x["ok"] else ("未改为%s优先：%s" % [nm, Reasons.join(cat, x["reasons"])]))


func _fill_research() -> void:
	var pm: PopupMenu = research_btn.get_popup()
	pm.clear()
	research_ids.clear()
	for nid in cat.node_order:
		if nid in session.world["researched"] or not NavigationProgress.research_visible(cat, session.world["researched"], nid):
			continue
		var n: Dictionary = cat.nodes[nid]
		var why: Array = Tech.research_reasons(cat, session.world, nid)
		var label: String = "%s %s（%d 研究点）" % [nid, n["name"], n["cost_RP"]]
		if not why.is_empty():
			label += " — " + Reasons.join(cat, why, "，")
		pm.add_item(label, research_ids.size())
		pm.set_item_disabled(pm.get_item_count() - 1, not why.is_empty() or not editable())
		research_ids.append(nid)
	if research_ids.is_empty():
		pm.add_item("全部科技已研究", 0)
		pm.set_item_disabled(0, true)


func _on_research(id: int) -> void:
	if id < 0 or id >= research_ids.size():
		return
	var nid: String = research_ids[id]
	var r: Dictionary = session.submit("research", [nid])
	_after(r, "研究 %s" % nid, func(x: Dictionary) -> void:
		if x["ok"]:
			notice = "已研究 %s %s（-%d 研究点）" % [nid, cat.nodes[nid]["name"], cat.nodes[nid]["cost_RP"]]
		else:
			notice = "未研究 %s：%s" % [nid, Reasons.join(cat, x["reasons"])])


# ---- tutorial (FT-10 T1b: entry card, panel, review; only Session.tutorial_view / submit("tutorial"))


## Why tutorial actions cannot run now ("" when they can be submitted): the Session state's refusal, or
## an action of the panel / card already waiting in the queue (queued is not success; never resubmitted).
func _tutorial_blocked() -> String:
	if session.state != "ready":
		return Reasons.join(cat, [session._refusal()])
	if _tut_pending:
		return "上一个教程操作已排队，结果出来前不重复提交"
	return ""


## The card, the button text and an open panel, from one read-only tutorial_view (nothing written).
func _refresh_tutorial() -> void:
	if session == null or tutorial_panel == null:
		return
	var v: Dictionary = session.tutorial_view()
	_tut_legacy = _tut_legacy or v["legacy"]
	_tut_offered = session.state == "ready" and v["ok"] and fid == "F01" and not _tut_legacy and not _tut_card_dismissed \
		and not navigation_state.get("guide_skipped", false) and not _task_eval.get("main_done", false)
	_refresh_hud_cards()
	if onboarding_guide != null:
		onboarding_guide.sync(self, _task_eval)
	var inc := int(_task_eval.get("incomplete_count", 0))
	tutorial_btn.text = ("任务 (%d)" % inc) if inc > 0 else "任务"
	tutorial_btn.tooltip_text = "打开任务与新手主线（快捷键 T）"
	if tutorial_panel.visible:
		tutorial_panel.tour = tutorial_tour()
		tutorial_panel.refresh(v, _tutorial_blocked())
		tutorial_panel.refresh_tasks(_task_eval)
	if help_panel.visible:
		help_panel.refresh(v, _tutorial_blocked())


## FT-10 T2 (§5.2 TUT-08): the tour of the published world, read only: the catalog's real counts (22 / 16 / 6)
## and per field its next qualification (enable: tech + fee; else the next pack: tech + cost + cells), each
## with a 定位 to its region card. Nothing is bought, researched or granted here.
func tutorial_tour() -> Dictionary:
	if session == null or session.world.is_empty():
		return {}
	var w: Dictionary = session.world
	var res: Array = w["researched"]
	var lines: Array = ["内容导览：%d 种设施、%d 个科技节点（已研究 %d）、%d 个场地。当前存档的下一资格：" % [cat.kinds.size(),
		cat.node_order.size(), res.size(), cat.field_order.size()]]
	for f in cat.field_order:
		var cf: Dictionary = cat.fields[f]
		var fr: Dictionary = World.field_rec(w, f)
		var tech := func(n: String) -> String: return n + ("（已研究）" if n in res else "（未研究）")
		if not fr["enabled"]:
			lines.append("%s %s：未启用；需 %s，启用费 %d 金币" % [f, cf["name"], tech.call(cf["unlock"]), cf["activation_C"]])
			continue
		var next := ""
		for eid in cf["expansions"]:
			if not eid in fr["expansions_bought"]:
				var e: Dictionary = cat.expansions[eid]
				next = "下一扩建 %s：需 %s，%d 金币，可新增 %d 格" % [eid, tech.call(e["tech"]), e["cost_C"], e["cells"]]
				break
		lines.append("%s %s：已启用；%s" % [f, cf["name"], next if next != "" else "已全部扩建"])
	return {"lines": lines, "fields": cat.field_order.duplicate()}


## A 定位 of the TUT-08 tour: the panel closes, then the help anchor is located like help's 定位 (a layer that
## would hold it is named instead; nothing is deferred, bought or granted).
func _tutorial_locate(a: String) -> void:
	tutorial_panel.close()
	if _anchor_blocker(a) != null:
		notice = "未定位：先关闭当前窗口再从教程定位"
		_refresh()
		return
	notice = HelpPanel.anchor_result_text(a, request_anchor(a, {}))
	_refresh()


func _open_tutorial() -> void:
	if information != null and information.visible and not information.confirmation.visible:
		information.close_all()
	if session == null or session.world.is_empty() or _top_modal() != null:
		return
	if building_kind() != "":
		input.end_build()
	input.focus_lost()
	tutorial_panel.tour = tutorial_tour()
	tutorial_panel.refresh_tasks(_task_eval)
	if onboarding_guide != null and onboarding_guide.active and onboarding_guide.step_id in ["ACT4_OPEN_TASKS", "ACT4_PICK_GOAL"]:
		tutorial_panel.show_goals_tab()
	tutorial_panel.open(session.tutorial_view(), _tutorial_blocked())
	_refresh_tutorial()


## FIRST-RUN-HOTFIX: the entry card's 开始引导 = the established one-shot resume_step(TUT-01) save,
## then the tutorial panel actually opens on that step (the old card only wrote the resume point and
## left the player on the map). Building is never locked by any of this.
func _on_goal_tracked(goal_id: String) -> void:
	if session == null or session.state != "ready" or session.world.is_empty():
		return
	var target_goal: Dictionary = {}
	for g in _task_eval.get("goals", []):
		if str(g.get("id", "")) == goal_id:
			target_goal = g
			break
	if target_goal.is_empty() or bool(target_goal.get("done", false)):
		return
	var was_handoff_pick: bool = onboarding_guide != null and onboarding_guide.active and onboarding_guide.step_id in ["ACT4_OPEN_TASKS", "ACT4_PICK_GOAL"]
	navigation_state["tracked_goal"] = goal_id
	navigation_state["handoff_sig"] = TaskSystem.handoff_action_signature(session.world)
	persist_navigation_state()
	notice = "已开始追踪目标「%s」" % str(target_goal.get("title", goal_id))
	_refresh()
	if was_handoff_pick and tutorial_panel != null and tutorial_panel.visible:
		tutorial_panel.close()
	elif onboarding_guide != null:
		onboarding_guide.sync(self, _task_eval)


func _tutorial_start() -> void:
	_tutorial_action("resume_step", "TUT-01")
	_open_tutorial()


## One tutorial action of the card or the panel: submit("tutorial") once; the result (or the queued
## notice, then the result when it has run) goes to the notice line and the panel.
func _tutorial_action(act: String, sub: String) -> void:
	if session == null or _tut_pending:
		return
	var r: Dictionary = session.submit("tutorial", [act, sub])
	if r.has("queued"):
		_tut_pending = true
	_after(r, "教程：" + _tutorial_what(act, sub), func(x: Dictionary) -> void:
		_tut_pending = false
		var codes: Array = x["reasons"].map(func(e): return e["code"])
		notice = _tutorial_result(act, sub, x, codes)
		tutorial_panel.show_result(notice)
		help_panel.show_result(notice)
		if act == "skip_all" and (x["ok"] or codes == ["TUTORIAL_NO_CHANGE"]):
			var ob_s: Dictionary = session.submit("onboarding", [{"skipped": true}])
			if ob_s.has("queued"):
				_tut_pending = true
			_after(ob_s, "跳过引导", func(ox: Dictionary) -> void:
				_tut_pending = false
				if ox["ok"]:
					_tut_card_dismissed = true
					navigation_state["guide_skipped"] = true
					persist_navigation_state()
					if onboarding_guide != null:
						onboarding_guide.reset_state()
				else:
					notice = "引导状态未保存：" + Reasons.join(cat, ox["reasons"])
					tutorial_panel.show_result(notice)
					help_panel.show_result(notice))
		elif act == "resume_step" and (x["ok"] or codes == ["TUTORIAL_NO_CHANGE"]):
			var ob_r: Dictionary = session.submit("onboarding", [{"started": true, "skipped": false, "done": false, "legacy": false, "resume_id": sub}])
			if ob_r.has("queued"):
				_tut_pending = true
			_after(ob_r, "恢复引导", func(ox: Dictionary) -> void:
				_tut_pending = false
				if ox["ok"]:
					_tut_legacy = false
					_tut_card_dismissed = false
					navigation_state["guide_skipped"] = false
					navigation_state["onboarding_done"] = false
					navigation_state["onboarding_started"] = true
					persist_navigation_state()
					if onboarding_guide != null:
						onboarding_guide.force_resume()
						onboarding_guide.sync(self, _task_eval)
				else:
					notice = "引导状态未保存：" + Reasons.join(cat, ox["reasons"])
					tutorial_panel.show_result(notice)
					help_panel.show_result(notice)))
	if r.has("queued"):
		tutorial_panel.show_result(notice)
		help_panel.show_result(notice)
	_refresh_tutorial()


func _tutorial_what(act: String, sub: String) -> String:
	match act:
		"resume_step":
			return "从 %s 开始引导" % completion_name(sub)
		"skip_step":
			return "跳过 %s" % completion_name(sub)
		"seen_help":
			return "记录 %s 已阅读" % sub
	return "跳过全部引导"


## P2-③ (T1a review): tutorial wording for every result; a failed save says the progress was not saved.
func _tutorial_result(act: String, sub: String, x: Dictionary, codes: Array) -> String:
	if x["ok"]:
		match act:
			"resume_step":
				return "已从 %s 开始引导（教程进度已保存）" % completion_name(sub)
			"skip_step":
				return "已跳过 %s（教程进度已保存；可随时从这一步重新开始）" % completion_name(sub)
			"seen_help":
				return "已记录 %s 已阅读（教程进度已保存）" % sub
		# FT-10 H (T1b-fix P2-1): with no completed / skipped / seen_help record the start card comes back on
		# the next start (nothing marks it skipped), so this says 本次 like the card's skip.
		var v: Dictionary = session.tutorial_view()
		if v["ok"] and v["completed"].is_empty() and v["skipped"].is_empty() and v["seen_help"].is_empty():
			return "已关闭引导（教程进度已保存）；本次不再提示：目前还没有完成、跳过或已阅读的记录，下次启动若仍无教程记录会再提示，需要时可从“教程…”开始"
		return "已关闭引导（教程进度已保存；已完成、已跳过和已阅读的记录保留）"
	if act == "skip_all" and codes == ["TUTORIAL_NO_CHANGE"]:
		return "本次不再提示：引导本来就未开启，无需保存；下次启动若仍无教程记录会再提示，需要时可从“教程…”开始"
	if "SAVE_FAILED" in codes:
		return "教程进度未保存，可重试（顶部“重试保存”）：" + Reasons.join(cat, x["reasons"])
	return "教程未改动：" + Reasons.tutorial_join(cat, x["reasons"])


func _on_takeover() -> void:
	selected = 0
	session.takeover(args)
	notice = "已接管存档目录"
	_refresh()


# ------------------------------------------------------------------ FT-10 H help (contract v0.2.1 §5.1, §6)


## The fixed anchor table: contract anchor -> existing focus_key (FT-08 page/* keys unchanged; the ops flow
## section, the layout keys and the session settings rows were added for it). {f} field, {id} device,
## {n} tech node. Settings anchors other than ui_scale / theme are not wired (S, U2=A).
const ANCHOR_TABLE := {"region.field/{f}": "page/region/{f}", "ops.field/{f}/flow": "page/operations/flow",
	"ops.field/{f}/cash": "page/operations/events/latest", "ops.field/{f}/risk": "page/operations/risks",
	"research.node/{n}": "page/research/{n}", "devices/{f}/{id}/select": "page/devices/{f}/{id}",
	"devices/{f}/{id}/upgrade": "page/devices/{f}/{id}/upgrade", "devices/{f}/{id}/repair": "page/devices/{f}/{id}/repair",
	"devices/{f}/{id}/sell": "page/devices/{f}/{id}/sell", "layout/save": "layout/save", "layout/apply": "layout/apply",
	"layout/confirm": "layout/confirm", "settings/ui_scale": "settings/ui_scale", "settings/theme": "settings/theme"}


static func _focus_key(c) -> String:
	return c.get_meta("focus_key", "") if is_instance_valid(c) and c is Control else ""


## The help topic for the place the player is (§6 权威页面), when help opens without an id.
func _help_for_place() -> String:
	var top = _top_below_help()
	var key := _focus_key(get_viewport().gui_get_focus_owner())
	if top == information:
		if key.begins_with("page/devices/"):
			for pair in [["/upgrade", "H05"], ["/repair", "H03"], ["/cancel_repair", "H03"], ["/sell", "H10"]]:
				if key.ends_with(pair[0]):
					return pair[1]
		if key.begins_with("page/operations/events/"):
			return "H10"
		if key == "page/operations/risks":
			return "H03"
		return {"region": "H06", "operations": "H01", "research": "H04", "devices": "H02"}[information.page]
	if top == layout_dlg:
		return "H09"
	if top == recovery_results:
		return "H11"
	if top == history:
		return "H14"
	if top == dialog:
		return "H06"
	if top == tutorial_panel:
		var id = tutorial_panel.review_id if tutorial_panel.review_id != "" else tutorial_panel.view.get("recommended")
		return TutorialPanel.STEP_HELP[id][0] if id != null and TutorialPanel.STEP_HELP.has(id) else "H14"
	if top == settings_panel:
		return "H13"
	if top == confirm:
		return {"upgrade": "H05", "heat_repair": "H03", "cancel_repair": "H03"}.get(confirm_args.get("tag", ""), "H11")
	if session.state in ["halted", "readonly", "recovering"]:
		return "H11"
	return "H02" if selected != 0 else "H01"


## HelpUI.open(help_id, context): over any layer; help_id "" = the topic for the current place, context {}
## = the current field / device (the page's own when an information page is open) and the source key.
## Read-only: nothing is submitted, saved or selected; the map input must be idle (a build ends first).
func open_help(help_id := "", ctx := {}) -> void:
	if session == null or session.world.is_empty() or help_panel.visible:
		return
	if layout_dlg.visible and layout_dlg.dinput.st != layout_dlg.dinput.IDLE:
		return
	if not layout_dlg.visible and input.st != input.IDLE:
		if input.st != input.BUILD:
			return
		input.end_build()
	_help_source = get_viewport().gui_get_focus_owner()
	_help_restore = true
	if ctx.is_empty():
		var f: String = information.field_id if information.visible else fid
		var id: int = information.device_id if information.visible else selected
		if World.device(session.world, id).get("field") != f:
			id = 0
		ctx = {"fid": f, "device_id": id, "source_key": _focus_key(_help_source)}
	_help_context = ctx.duplicate(true)
	var hid := help_id if help_id != "" else _help_for_place()
	move_child(help_panel, get_child_count() - 1)
	help_panel.open(hid, _help_context, session.tutorial_view(), _tutorial_blocked(), session.saved_history())


## return_to_source (help closed): the control that had the focus, if it is still there in the layer now
## on top; otherwise a safe place of that layer (an information page: its own title; the map: the map
## view) -- never a neighbouring device, the next row or another field.
func _help_returned() -> void:
	var src = _help_source
	_help_source = null
	if not _help_restore:
		return
	_help_restore = false
	var top = _top_modal()
	var valid: bool = is_instance_valid(src) and src is Control and src.is_visible_in_tree() and src.focus_mode != Control.FOCUS_NONE
	if valid and (top == null or top.is_ancestor_of(src)):
		src.grab_focus()
	elif top == null:
		view.grab_focus()
	elif top == information:
		(information.confirmation.cancel_btn if information.confirmation.visible else information.nav[information.page]).grab_focus()
	elif top == layout_dlg:
		(layout_dlg.ask.cancel_btn if layout_dlg.ask.visible else layout_dlg.dview).grab_focus()
	elif top == tutorial_panel:
		tutorial_panel.restore_focus()
	elif top == settings_panel:
		settings_panel.restore_focus()
	elif top == confirm or top == dialog:
		top.cancel_btn.grab_focus()
	else:
		top.ok_btn.grab_focus()


func _help_locate(a: String) -> void:
	help_panel.show_result(HelpPanel.anchor_result_text(a, request_anchor(a, _help_context)))


## The layer below help that a 定位 of a must wait for (null: none). Page anchors go to the information
## page (map or an open page without its confirmation), layout anchors to the layout modal (map, or the
## layout without its own confirmation; layout/confirm is that confirmation).
func _anchor_blocker(a: String):
	var below = _top_below_help()
	if below == null:
		return null
	if a.begins_with("settings/"):
		return null if below == settings_panel else below
	if a.begins_with("layout/"):
		return null if below == layout_dlg and (a == "layout/confirm" or not layout_dlg.ask.visible) else below
	return null if below == information and not information.confirmation.visible else below


static func _not_found(why: String, detail = null) -> Dictionary:
	return {"ok": false, "reasons": [{"code": "NOT_FOUND", "why": why, "arg": detail}], "deferred": false}


## The fixed table resolved on the published world and the page state (nothing changed): the target page,
## field, device, list page and focus_key, or NOT_FOUND with why.
func resolve_anchor(a: String) -> Dictionary:
	if session == null or session.world.is_empty():
		return _not_found("NO_WORLD")
	var w: Dictionary = session.world
	var rx := RegEx.new()
	rx.compile("^(?:region\\.field/([^/]+)|ops\\.field/([^/]+)/(flow|cash|risk)|research\\.node/([^/]+)|devices/([^/]+)/([0-9]+)/(select|upgrade|repair|sell)|layout/(save|apply|confirm)|settings/(display|ui_scale|motion|theme|keys|save))$")
	var m := rx.search(a)
	if m == null:
		return _not_found("ANCHOR_UNKNOWN", a)
	if m.get_string(9) != "":
		var s := m.get_string(9)
		if s == "ui_scale" or s == "theme":
			return {"ok": true, "page": "settings", "key": "settings/" + s}
		return _not_found("SETTINGS_NOT_WIRED", s)
	if m.get_string(8) != "":
		var k := "layout/" + m.get_string(8)
		if not navigation_pages.has("build"): return _not_found("NOT_ON_PAGE", k)
		if k == "layout/confirm" and not (layout_dlg.visible and layout_dlg.ask.visible and layout_dlg.ask.tag == "apply"):
			return _not_found("NO_APPLY_CONFIRM")
		return {"ok": true, "page": "layout", "key": k}
	if m.get_string(4) != "":
		var nid := m.get_string(4)
		if not cat.nodes.has(nid):
			return _not_found("TECH_UNKNOWN", nid)
		if not navigation_pages.has("research") or not NavigationProgress.research_visible(cat, w["researched"], nid):
			return _not_found("NOT_ON_PAGE", nid)
		return {"ok": true, "page": "research", "key": "page/research/" + nid}
	var f := m.get_string(1) + m.get_string(2) + m.get_string(5)
	if not f in cat.field_order:
		return _not_found("FIELD_UNKNOWN", f)
	if m.get_string(1) != "":
		var quote: Dictionary = session.field_enable_quote(f)
		if not quote["enabled"] and not quote["ok"]: return _not_found("NOT_ON_PAGE", f)
		return {"ok": true, "page": "region", "key": "page/region/" + f}
	if m.get_string(2) != "":
		if not navigation_pages.has("operations"): return _not_found("NOT_ON_PAGE", a)
		if not World.field_rec(w, f)["enabled"]:
			return _not_found("FIELD_NOT_ENABLED", f)
		return {"ok": true, "page": "operations", "field": f,
			"key": {"flow": "page/operations/flow", "cash": "page/operations/events/latest", "risk": "page/operations/risks"}[m.get_string(3)]}
	if not navigation_pages.has("devices"): return _not_found("NOT_ON_PAGE", a)
	var id := int(m.get_string(6))
	var act := m.get_string(7)
	var d: Dictionary = World.device(w, id)
	if d.is_empty():
		return _not_found("DEVICE_GONE", id)
	if d["field"] != f:
		return _not_found("DEVICE_OTHER_FIELD", [id, f])
	if act == "repair" and cat.kinds[d["kind"]]["role"] != "generator":
		return _not_found("NO_REPAIR", id)
	var ids: Array = []
	var saved: String = information.field_id
	information.field_id = f
	for e in w["devices"]:
		if not information._built or information._matches(e):
			ids.append(e["id"])
	information.field_id = saved
	if not id in ids:
		return _not_found("DEVICE_FILTERED", id)
	return {"ok": true, "page": "devices", "field": f, "device": id, "list_page": ids.find(id) / 64,
		"key": "page/devices/%s/%d" % [f, id] + ("" if act == "select" else "/" + act)}


## request_anchor(anchor, context) -> {ok, reasons, deferred} (contract §6): read-only navigation. NOT_FOUND
## changes nothing (no neighbour, no next device, no other field). With a modal below help the request is
## kept (one at most, the last) and re-checked when that closes; otherwise help closes and the page /
## layout / session settings opens with the target focused. Opening a page, the layout draft or settings
## writes nothing; no command.
func request_anchor(a: String, ctx: Dictionary) -> Dictionary:
	var r := resolve_anchor(a)
	if not r["ok"]:
		return r
	if _anchor_blocker(a) != null:
		_help_deferred = {"anchor": a, "context": ctx.duplicate(true)}
		return {"ok": true, "reasons": [], "deferred": true}
	_help_deferred = {}
	var src_key: String = ctx.get("source_key", "")
	if help_panel.visible:
		_help_restore = false
		help_panel.return_to_source()
	var target: Control = null
	if r["page"] == "settings":
		if not settings_panel.visible:
			_settings_source = null
			_settings_restore = true
			move_child(settings_panel, get_child_count() - 1)
			settings_panel.open(settings_scale_pct, _theme_mode_now(), view.art_theme,
				settings_scale_source, settings_theme_source)
		target = settings_panel.target(r["key"])
		if target == null:
			return _not_found("NOT_ON_PAGE", r["key"])
	elif r["page"] == "layout":
		if not layout_dlg.visible:
			_open_layout()
		target = {"layout/save": layout_dlg.save_btn, "layout/apply": layout_dlg.apply_btn, "layout/confirm": layout_dlg.ask.cancel_btn}[r["key"]]
	else:
		if not information.visible:
			_open_information(r["page"])
			# Closing the page later returns to the help's source entry, else to the map.
			_information_source_key = src_key if src_key.begins_with("map/page/") else ""
		elif information.page != r["page"]:
			information.show_page(r["page"])
		if r.has("field"):
			information.field_id = r["field"]
		if r.has("device"):
			information.device_id = r["device"]
			information._page_index = r["list_page"]
		information.prepare_anchor(r["key"])
		information._refresh()
		information._dirty = false
		information.focus_key = r["key"]
		target = _keyed(information, r["key"])
		if target == null:
			information.nav[information.page].grab_focus()
			return _not_found("NOT_ON_PAGE", r["key"])
	if target.focus_mode == Control.FOCUS_NONE:
		# Layout buttons are click-only; focusable while located, then click-only again.
		target.focus_mode = Control.FOCUS_ALL
		target.focus_exited.connect(func(): target.focus_mode = Control.FOCUS_NONE, CONNECT_ONE_SHOT)
	target.grab_focus()
	_help_scroll = [target, 2]
	return {"ok": true, "reasons": [], "deferred": false}


## The visible control under n whose focus_key is key (disabled ones too), or null.
static func _keyed(n: Node, key: String) -> Control:
	if n is Control and n.is_visible_in_tree() and n.get_meta("focus_key", "") == key:
		return n
	for c in n.get_children():
		var got := _keyed(c, key)
		if got != null:
			return got
	return null


## Per frame: scroll a located control into view once laid out (two frames), and run a held 定位 once the
## modal it waited for has closed (re-checked; a NOT_FOUND then is stated, nothing else happens).
func _help_frame() -> void:
	if not _help_scroll.is_empty():
		var c = _help_scroll[0]
		_help_scroll[1] -= 1
		if is_instance_valid(c) and c.is_visible_in_tree():
			var s = c.get_parent()
			while s != null and not s is ScrollContainer:
				s = s.get_parent()
			if s != null:
				s.ensure_control_visible(c)
		if _help_scroll[1] <= 0 or not is_instance_valid(c):
			_help_scroll = []
	if _help_deferred.is_empty() or help_panel.visible or _anchor_blocker(_help_deferred["anchor"]) != null:
		return
	var d := _help_deferred
	_help_deferred = {}
	notice = "帮助定位：" + HelpPanel.anchor_result_text(d["anchor"], request_anchor(d["anchor"], d["context"]))
	_refresh()


# ------------------------------------------------------------------ FT-10 S session settings (U2=A)

## Session-only settings (contract v0.2.1 §7.4 display rules): applies the UI scale and the day/night/auto
## theme now. No settings file is read or written, no SettingsStore exists here and the world is untouched.
func _refresh_settings_panel() -> void:
	if settings_panel == null or not settings_panel.visible:
		return
	settings_panel.refresh(settings_scale_pct, _theme_mode_now(), view.art_theme,
		settings_scale_source, settings_theme_source)


## The 设置… entry: only over the map with idle input and no other modal, so it never covers a trade
## confirmation, a recovery result, the layout draft or a tutorial/help panel.
func _open_settings() -> void:
	if settings_panel == null or settings_panel.visible:
		return
	if session == null or (session.world.is_empty() and session.state != "blocked") or _top_modal() != null:
		return
	if input == null or input.st != input.IDLE:
		return
	_settings_source = get_viewport().gui_get_focus_owner()
	_settings_restore = true
	move_child(settings_panel, get_child_count() - 1)
	settings_panel.open(settings_scale_pct, _theme_mode_now(), view.art_theme,
		settings_scale_source, settings_theme_source)


func _on_settings_scale(pct: int) -> void:
	if not pct in UI_SCALES:
		return
	settings_scale_pct = pct
	settings_scale_source = "本会话设置"
	set_ui_scale(pct / 100.0)
	_refresh()
	_refresh_settings_panel()


func _on_settings_theme(mode: String) -> void:
	if not mode in ["auto", "day", "night"]:
		return
	settings_theme = mode
	# 恢复自动 clears the startup theme CLI for this session too (§7.4); nothing is saved.
	if mode == "auto":
		theme_fixed = ""
	settings_theme_source = "本会话设置"
	_apply_theme()
	_refresh_settings_panel()


func _on_settings_defaults() -> void:
	settings_scale_pct = 100
	settings_scale_source = "默认（本会话）"
	settings_theme = "auto"
	settings_theme_source = "默认（自动）"
	theme_fixed = ""
	set_ui_scale(1.0)
	_apply_theme()
	_refresh()
	_refresh_settings_panel()


func _on_settings_reset_save() -> void:
	if session == null or session.root.is_empty():
		return
	_open_confirm({"tag": "reset_save"})


func _reset_save_and_restart() -> void:
	if session == null or session.root.is_empty():
		return
	var chk: Dictionary = session.can_reset_save()
	if not chk["ok"]:
		notice = String(chk["reason"])
		_refresh()
		return
	if input != null and building_kind() != "":
		input.end_build()
	set_build_open(false)
	for layer in [settings_panel, information, tutorial_panel, help_panel, history, dialog, layout_dlg, recovery_results]:
		if layer != null and layer.visible:
			layer.close()
	_settings_source = null
	_settings_restore = false
	var had_conn: bool = session.changed.is_connected(_on_session)
	if had_conn:
		session.changed.disconnect(_on_session)
	var r: Dictionary = session.reset_to_fresh_world()
	if had_conn and not session.changed.is_connected(_on_session):
		session.changed.connect(_on_session)
	if not r["ok"]:
		notice = "重置存档失败：" + String(r["error"])
		_on_session()
		return
	fid = "F01"
	selected = 0
	preview = {}
	preview_reasons = []
	navigation_state = NavigationProgress.default_state()
	navigation_pages = navigation_state["pages"]
	navigation_root = ""
	navigation_notices.clear()
	_newly_unlocked_pages.clear()
	_task_eval = {}
	_reward_pending = false
	_tut_card_dismissed = false
	if onboarding_guide != null:
		onboarding_guide.reset_state()
	_tut_pending = false
	_tut_legacy = false
	recovery_records.clear()
	_offline_toast_text = ""
	completion_shown = {"achievements": [], "tutorials": []}
	if not r.get("cleanup_ok", true):
		notice = "新档已创建，但旧备份/暂存清理未完成（仍有残留：%s）：%s" % [String(r.get("stage_name", "")), String(r.get("cleanup_error", ""))]
	else:
		notice = "存档已重置，已从全新初始状态开始。"
	_on_session()
	_apply_theme()
	view.grab_focus()


## return_to_source for settings: the focus goes back to the control that had it when the panel opened
## (the map view in the ordinary case), unless a layer opened above it meanwhile.
func _settings_returned() -> void:
	var src = _settings_source
	_settings_source = null
	if not _settings_restore:
		return
	_settings_restore = false
	var top = _top_modal()
	if top == null:
		var valid: bool = is_instance_valid(src) and src is Control and src.is_visible_in_tree() and src.focus_mode != Control.FOCUS_NONE
		if valid:
			src.grab_focus()
		else:
			view.grab_focus()
	elif top == help_panel or top == tutorial_panel or top == settings_panel:
		top.restore_focus()
	elif top == information:
		information.restore_focus()
	elif top == layout_dlg:
		layout_dlg.dview.grab_focus()
	elif top == confirm or top == dialog:
		top.cancel_btn.grab_focus()
	elif top == recovery_results:
		top.ok_btn.grab_focus()
	else:
		view.grab_focus()


## FT-10 T1b (contract v0.2.1 §6, V10-08): the open modal layer on top, or null. One priority for keys, Tab
## and Esc: confirmation > information page > recovery result card > tutorial panel > notification history >
## expansion dialog > layout modal (the existing order; a recovery card waits while the information page
## is open; the tutorial panel, opened only from the map view, sits under a recovery card).
## FT-10 H: the help panel opens over any of them (read-only help inside a modal) and is on top, unless a
## layer drawn above it opened later (a recovery result card, which has priority).
## FT-10 S: the settings panel is a map-level modal like the tutorial panel; a recovery card opened over it
## is drawn above it and closes first.
## FT-10 H-fix (P1-①): with help open, the top is the one drawn highest of help and the confirmation /
## recovery card above it (the visible top), not the fixed order below help; e.g. 确认 -> F1 -> a recovery
## card: the card, then help, then the confirmation. Without help the fixed order stays (confirmation first).
func _top_modal():
	if help_panel != null and help_panel.visible:
		var top = help_panel
		for layer in [confirm, recovery_results]:
			if layer.visible and layer.get_index() > top.get_index():
				top = layer
		return top
	if settings_panel != null and settings_panel.visible:
		var top = settings_panel
		for layer in [confirm, recovery_results]:
			if layer.visible and layer.get_index() > top.get_index():
				top = layer
		return top
	return _top_below_help()


## The top layer of the existing order, help left out.
func _top_below_help():
	for layer in [settings_panel, confirm, information, recovery_results, tutorial_panel, history, dialog, layout_dlg]:
		if layer != null and layer.visible:
			return layer
	return null


func _on_layer_shown(layer) -> void:
	if layer.visible:
		if input != null and input.build_paused:
			input.end_build()
		_cover_focus[layer] = get_viewport().gui_get_focus_owner()
		# A recovery card that opens while the session settings panel is up is drawn above it.
		if layer == recovery_results and settings_panel != null and settings_panel.visible \
				and layer.get_index() < settings_panel.get_index():
			move_child(layer, settings_panel.get_index())


## After closed was closed: the focus goes back into the layer still open below it (the control closed
## covered when it opened, if that lies inside it, else that layer's own first control); with no layer left
## above the map or the layout modal, fallback (the existing return target).
func _focus_below(closed, fallback: Callable) -> void:
	var prev = _cover_focus.get(closed)
	_cover_focus.erase(closed)
	var top = _top_modal()
	if top == null or top == layout_dlg:
		fallback.call()
	elif top == information:
		information.restore_focus()
	elif is_instance_valid(prev) and top.is_ancestor_of(prev) and _navigation_control(prev):
		prev.grab_focus()
	elif top == tutorial_panel or top == help_panel:
		top.restore_focus()
	elif top == settings_panel:
		top.restore_focus()
	elif top == confirm or top == dialog:
		top.cancel_btn.grab_focus()
	else:
		top.ok_btn.grab_focus()


## Trap Tab before GUI traversal; background page/map controls never receive a modal's focus.
func _input(ev: InputEvent) -> void:
	if not ev is InputEventKey or not ev.pressed: return
	var active = _top_modal()
	if active==information and information.confirmation.visible: active=information.confirmation
	if active==null:
		# GUI traversal must not steal a held drag/key-move's focus before MapInput sees Tab.
		if ev.keycode==KEY_TAB and input!=null and input.st in [input.PRESS_DEVICE,input.MOVE_PREVIEW,input.KEY_MOVE,input.PAN]:
			get_viewport().set_input_as_handled()
			return
		if input==null or input.st!=input.IDLE or ev.ctrl_pressed or ev.alt_pressed or ev.meta_pressed: return
		var focused = get_viewport().gui_get_focus_owner()
		if ev.keycode==KEY_TAB:
			if session==null or not session._trusted or session.world.is_empty() or not _navigation_control(view): return
			var ring := _map_focus_ring()
			var at: int = ring.find(focused)
			if ring.is_empty() or (focused!=null and at<0): return
			if not ev.echo:
				var target: int = (ring.size()-1 if ev.shift_pressed else 0) if focused==null else posmod(at+(-1 if ev.shift_pressed else 1),ring.size())
				ring[target].grab_focus()
			get_viewport().set_input_as_handled()
		elif focused in information_buttons.values() and ev.keycode in [KEY_M,KEY_R,KEY_ESCAPE,KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN,KEY_SPACE]:
			# Enter remains a native Button activation; neutral entry keys never reach the map.
			get_viewport().set_input_as_handled()
		return
	# Preserve modal Esc / Enter and other keys for their existing GUI / unhandled routes.
	if not ev.keycode in [KEY_TAB,KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN]: return
	var focused = get_viewport().gui_get_focus_owner()
	if ev.keycode!=KEY_TAB:
		# The layout's own grid retains arrow movement; all other modal directions stay local.
		if active==layout_dlg and focused==layout_dlg.dview: return
		if active==information and focused is OptionButton: return
		get_viewport().set_input_as_handled()
		return
	var controls: Array=[]
	_focus_controls(active,controls)
	if not controls.is_empty():
		var at: int=controls.find(get_viewport().gui_get_focus_owner())
		controls[posmod(at+(-1 if ev.shift_pressed else 1),controls.size())].grab_focus()
	get_viewport().set_input_as_handled()


func _focus_controls(node: Node,out: Array) -> void:
	if node is Control and node.is_visible_in_tree() and node.focus_mode==Control.FOCUS_ALL and not (node is BaseButton and node.disabled): out.append(node)
	for child in node.get_children(): _focus_controls(child,out)


func _unhandled_key_input(ev: InputEvent) -> void:
	if not ev is InputEventKey:
		return
	# FT-10 H: F1 opens help for the current place, over any layer (idle map / draft input only).
	if ev.pressed and not ev.echo and ev.keycode == KEY_F1 and not (ev.ctrl_pressed or ev.alt_pressed or ev.meta_pressed or ev.shift_pressed):
		open_help()
		get_viewport().set_input_as_handled()
		return
	var top = _top_modal()
	if top == information:
		if information.key_input(ev): get_viewport().set_input_as_handled()
		return
	if top == layout_dlg:
		if layout_dlg.key_input(ev):
			get_viewport().set_input_as_handled()
		return
	if top != null:
		# FT-10 T1b: Esc closes only the top layer; the ones below stay open as they are.
		if ev.pressed and ev.keycode == KEY_ESCAPE:
			top.close()
			get_viewport().set_input_as_handled()
		return
	if session == null or session.world.is_empty() or input == null: return
	# T1b-fix: T opens the tutorial panel from the map or a page entry (the keyboard way in; idle map only).
	if ev.pressed and not ev.echo and ev.keycode == KEY_T and input.st == input.IDLE \
			and not (ev.ctrl_pressed or ev.alt_pressed or ev.meta_pressed or ev.shift_pressed):
		_open_tutorial()
		get_viewport().set_input_as_handled()
		return
	if ev.pressed and not ev.echo and ev.keycode == KEY_ESCAPE and input.st == input.IDLE and device_popup != null and device_popup.visible and device_popup.mode == "repair_confirm":
		_on_popup_repair_cancel()
		get_viewport().set_input_as_handled()
		return
	if input.st == input.IDLE and not view.has_focus(): return
	if input.key(ev.keycode, ev.pressed, ev.echo):
		get_viewport().set_input_as_handled()


# ------------------------------------------------------------------ MapInput host (h_*)


func h_cell_at(p: Vector2) -> Vector2i:
	return view.hit_cell(p)


func h_cell_raw(p: Vector2) -> Vector2i:
	return view.basis.cell_raw(p)


func h_occupant(c: Vector2i) -> int:
	return view.occ_at(c)


func h_select(id: int) -> void:
	if locked_kind != "":
		locked_kind = ""
		menu.locked_open = ""
	var changed: bool = selected != id
	selected = id
	view.selected = id
	view.queue_redraw()
	if device_popup != null:
		if id == 0:
			device_popup.hide_popup()
		elif changed:
			device_popup.show_info_mode(id)
	_refresh_panel()
	if information!=null and information.visible:
		information.device_id=id
		information.invalidate()


func h_device(id: int) -> Dictionary:
	return World.device(session.world, id)


func h_selected() -> int:
	return selected


func h_can_edit() -> bool:
	return editable()


func h_preview(p: Dictionary) -> void:
	view.build_mode = building_kind() != ""
	view.build_kind = building_kind()
	view.build_rot = input.rot
	_refresh_status()
	preview = p
	preview_reasons = []
	if not p.is_empty():
		var w: Dictionary = session.world
		if p["self_id"] == 0:
			preview_reasons = Commands.build(cat, w, fid, p["kind"], p["x"], p["y"], p["rot"])["reasons"]
		else:
			var f: Dictionary = p["from"]
			if not (f["x"] == p["x"] and f["y"] == p["y"] and f["rot"] == p["rot"]):
				preview_reasons = Commands.placement_reasons(cat, w, fid, p["kind"], p["x"], p["y"], p["rot"], p["self_id"])
	# R3 S3 (BUILD-INVALID): the first refusal, shortened for the footprint tag.
	view.preview_note = _short_reason(preview_reasons[0]) if not preview_reasons.is_empty() else ""
	view.set_preview(p, preview_reasons.is_empty())
	_refresh_panel()


func h_build(kind: String, a: Vector2i, rot: int) -> void:
	if not editable():
		return
	var r: Dictionary = session.submit("build", [fid, kind, a.x, a.y, rot])
	_after(r, "建造 %s 于 %s · 朝向 %d°" % [kind, GridBasis.coord(a.x, a.y), rot * 90], func(x: Dictionary) -> void:
		if x["ok"]:
			# R3 S2 (review S1c P2): Chinese name, cell and direction, the cost in 金币 (no internal code / C).
			notice = "已建造%s（%s，朝向 %d°），花费 %s 金币" % [cat.kinds[kind]["name"], GridBasis.coord(a.x, a.y), rot * 90, IncomeSummary.coins_int(cat.kinds[kind]["purchase_C"])]
		else:
			notice = "未建造 %s：%s" % [kind, Reasons.join(cat, x["reasons"])])


## A held move (QUEUED) leaves the device in place until it runs; MapInput then calls h_rejected,
## which keeps the queued notice.
func h_move(dev: Dictionary, a: Vector2i, rot: int) -> Dictionary:
	var r: Dictionary = session.submit("move", [dev["id"], dev["x"], dev["y"], dev["rot"], a.x, a.y, rot])
	var id: int = dev["id"]
	var to := "#%d %s 到 %s · 朝向 %d°" % [id, dev["kind"], GridBasis.coord(a.x, a.y), rot * 90]
	if r["ok"] or r.has("queued"):
		_after(r, "移动 " + to, func(x: Dictionary) -> void:
			if x["ok"]:
				notice = "已移动 " + to
				if World.device(session.world, id).get("repair") != null:
					notice += "（维修中：%s）" % REPAIR_HINT
			else:
				notice = "未移动，设备留在原位：" + Reasons.join(cat, x["reasons"]))
	return r


func h_rejected(reasons: Array) -> void:
	if not reasons.is_empty() and reasons[0]["code"] == "QUEUED":
		return
	notice = "未移动，设备留在原位：" + Reasons.join(cat, reasons)
	_refresh()


func h_notice(t: String) -> void:
	notice = t
	_refresh()


func h_pan(d: Vector2) -> void:
	view.pan_by(d)


func h_zoom(p: Vector2, dir: int) -> bool:
	return view.zoom_step(p, dir)


func h_build_start_anchor() -> Vector2i:
	if view.hover != GridBasis.NONE:
		return view.hover
	var mr: Rect2i = view.map_rect()
	var c: Vector2i = view.basis.cell_raw(Vector2(mr.get_center()))
	return Vector2i(clampi(c.x, 0, view.basis.w - 1), clampi(c.y, 0, view.basis.h - 1))


func h_build_ended() -> void:
	_build_recovery_context.clear()
	_refresh()


func h_follow() -> void:
	view.follow()
	_status_kbd = true
	_refresh_status()


func h_cursor_ok() -> bool:
	return session != null and not session.world.is_empty() and view.has_focus()


func h_cursor_clamp(c: Vector2i) -> Vector2i:
	return view.cursor_clamp(c)
