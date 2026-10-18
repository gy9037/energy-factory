extends Control
## Formal main (FT-03 shell + M1): session + field view + build menu + selection panel + expansion
## dialog + save-fault bar, and for M1 the generator repair / cancel / 暂停发电 controls, heat-risk
## hints and the manual end of round. Implements the MapInput host callbacks (h_*).
## Optional ++ --ui-scale=100|125|150 scales the HUD and the header strips only; map cells follow
## the map zoom only (Q-09 proposal, PM to confirm).

const Session = preload("res://src/formal/session/session.gd")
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
const ExpansionDialog = preload("res://src/formal/ui/expansion_dialog.gd")
const Reasons = preload("res://src/formal/ui/reasons.gd")
const Feedback = preload("res://src/formal/ui/operating_feedback.gd")
const RecoveryResults = preload("res://src/formal/ui/recovery_results.gd")
const LayoutDialog = preload("res://src/formal/ui/layout_dialog.gd")
const ArtB04 = preload("res://src/formal/ui/art_b04.gd")

const UI_SCALES := [100, 125, 150]
const ROT_MARK := ["↑", "→", "↓", "←"]
const REPAIR_HINT := "散热连接会变化；维修时间不缩短"
const STATUS_TEXT := {"ok": "正常", "normal_expired": "寿命耗尽", "heat_broken": "热损坏"}
const REPAIR_TEXT := {"normal": "普通维修", "thermal": "热修"}
## FT-07 S8 (§6.2 成功新轮): what a committed new round kept, and that a blueprint is not applied by it.
const NEW_ROUND_KEPT := "；已保留科技、科研点、成就和图纸（图纸可在布局视图载入，应用时按本轮报价）"
const OVERHEAT_WARN := "⚠ 超温（高于 100 H）：继续发电，但每秒另扣 10 寿命秒；暂停发电后残热仍超温也照扣；只有相邻散热设施能降温"
const NO_COOLER_WARN := "⚠ 没有相邻散热设施：运行时热量只升不降，超过 100 H 后每秒另扣 10 寿命秒，寿命耗尽时变为热损坏（热修更贵，修后暂停）"

## Tests set this to false before adding the node, then call boot() themselves.
var autostart := true
## Tests may set this to configure the new Session (e.g. fake clocks) before its start().
var session_hook: Callable
var args := PackedStringArray()
var ui_scale := 1.0
var session = null
var cat = null
var fid := "F01"
var input = null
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
## "" = follow the local clock; "day" / "night" from ++ --theme=.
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
var exp_box: HBoxContainer
var halt_bar: PanelContainer
var halt_label: Label
var retry_btn: Button
var ro_bar: PanelContainer
var ro_label: Label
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
var hover_label: Label
var notice_label: Label
var blocked_box: CenterContainer
var blocked_label: Label
var blocked_retry: Button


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
	var busy: bool = session.state == "recovering" or not session.tick_job().is_empty() or session.queued() > 0
	if busy or _busy:
		_refresh_save()
		layout_dlg.refresh_status()
	_busy = busy
	_command_results()
	# Consume complete recovery episodes, not only world.last_report (the final short tail job).
	session.report_new = false
	for records in session.take_recoveries():
		if recovery_results.visible:
			recovery_records.append_array(records)
		else:
			recovery_records = records.duplicate(true)
		var total := Feedback.totals(recovery_records)
		notice = "离线经营结果已保存：有效 %d 秒，维修完成 %d 次，热坏 %d 台；可查看“离线结果”" % [total["ticks"],total["repairs"],total["heat_broken"]]
		if total["ticks"] >= 60 or recovery_results.visible:
			_open_recovery_results()
		_refresh()


## P-2 (b): held commands that have now run, or were refused when ONLINE ended, oldest first. Each one's
## notice is what its handler shows for that result, marked with its queue number.
func _command_results() -> void:
	var texts: PackedStringArray = []
	for e in session.take_command_results():
		var r: Dictionary = e["result"]
		if e["kind"] == "layout_apply":
			notice = layout_dlg.queued_result(e["id"], r)
			if notice == "":
				notice = "布局已应用到游戏并保存" if r["ok"] else "布局未应用：" + Reasons.join(cat, r["reasons"])
		elif _held.has(e["id"]):
			_held[e["id"]].call(r)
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
	if session != null and (what == NOTIFICATION_APPLICATION_RESUMED or what == NOTIFICATION_APPLICATION_FOCUS_IN):
		session.resume_hint = true


func _report_text(lr: Dictionary) -> String:
	return "\n".join(Feedback.report_lines([lr]))


func _open_recovery_results() -> void:
	if not recovery_records.is_empty():
		recovery_results.show_report(Feedback.report_lines(recovery_records))


# ------------------------------------------------------------------ boot


func boot(a: PackedStringArray) -> void:
	args = a
	var pct := 100
	var bad_scale := ""
	var bad_theme := ""
	theme_fixed = ""
	for s in a:
		if s.begins_with("--ui-scale="):
			var v := s.substr(11)
			if v.is_valid_int() and int(v) in UI_SCALES:
				pct = int(v)
			else:
				bad_scale = v
		elif s.begins_with("--theme="):
			var v := s.substr(8)
			if v in ["day", "night"]:
				theme_fixed = v
			else:
				bad_theme = v
	set_ui_scale(pct / 100.0)
	_apply_theme()
	if bad_scale != "":
		notice = "忽略无效的 --ui-scale=%s（可用 100/125/150）" % bad_scale
	if bad_theme != "":
		notice += ("；" if notice != "" else "") + "忽略无效的 --theme=%s（可用 day/night）" % bad_theme
	session = Session.new()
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


## Map art theme: ++ --theme=day|night fixes it, otherwise the local clock decides (re-checked
## once a second). Visual only: no model, save or market input reads it.
func _apply_theme() -> void:
	var t := theme_fixed
	if t == "":
		t = FieldView.theme_for_hour(Time.get_datetime_dict_from_system()["hour"])
	var changed: bool = t != view.art_theme
	view.set_art_theme(t)
	layout_dlg.set_art_theme(t)
	# The B04 panel state rows carry themed icons.
	if changed and session != null:
		_refresh_panel()


func set_ui_scale(s: float) -> void:
	ui_scale = s
	var t := Theme.new()
	t.default_font_size = roundi(16 * s)
	theme = t
	view.set_ui_scale(s)
	menu.custom_minimum_size = Vector2(roundi(210 * s), 0)
	panel.custom_minimum_size = Vector2(roundi(250 * s), 0)
	dialog.ui_scale = s
	layout_dlg.set_ui_scale(s)


func _build_ui() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color("#14181c")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	var root := VBoxContainer.new()
	root.name = "Root"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 0)
	add_child(root)
	# Top bar.
	var tb := PanelContainer.new()
	tb.name = "TopBar"
	root.add_child(tb)
	# Flow container: items wrap to a second row instead of widening the window (1280@150%).
	var th := HFlowContainer.new()
	th.add_theme_constant_override("h_separation", 16)
	tb.add_child(th)
	top_title = _label(th, "能源工厂 M1")
	top_coins = _label(th, "")
	top_coins.name = "Coins"
	top_land = _label(th, "")
	top_rp = _label(th, "")
	top_rp.name = "RP"
	top_tech = _label(th, "")
	operating_time = _label(th, "")
	operating_time.name = "OperatingTime"
	prio_btn = Button.new()
	prio_btn.name = "Priority"
	prio_btn.focus_mode = Control.FOCUS_NONE
	prio_btn.pressed.connect(_on_priority)
	th.add_child(prio_btn)
	research_btn = MenuButton.new()
	research_btn.name = "Research"
	research_btn.text = "研究…"
	research_btn.flat = false
	research_btn.focus_mode = Control.FOCUS_NONE
	research_btn.about_to_popup.connect(_fill_research)
	research_btn.get_popup().id_pressed.connect(_on_research)
	th.add_child(research_btn)
	exp_box = HBoxContainer.new()
	exp_box.name = "Expansions"
	th.add_child(exp_box)
	round_btn = Button.new()
	round_btn.name = "NewRound"
	round_btn.focus_mode = Control.FOCUS_NONE
	round_btn.pressed.connect(_open_new_round)
	th.add_child(round_btn)
	top_save = _label(th, "")
	top_save.name = "SaveState"
	recovery_btn = Button.new()
	recovery_btn.name = "RecoveryHistory"
	recovery_btn.text = "离线结果…"
	recovery_btn.focus_mode = Control.FOCUS_NONE
	recovery_btn.pressed.connect(_open_recovery_results)
	th.add_child(recovery_btn)
	auto_btn = Button.new()
	auto_btn.name = "AutoMaintenance"
	auto_btn.focus_mode = Control.FOCUS_NONE
	auto_btn.pressed.connect(func(): _field_switch("auto_maint"))
	th.add_child(auto_btn)
	field_gen_btn = Button.new()
	field_gen_btn.name = "FieldGeneration"
	field_gen_btn.focus_mode = Control.FOCUS_NONE
	field_gen_btn.pressed.connect(func(): _field_switch("paused"))
	th.add_child(field_gen_btn)
	layout_btn = Button.new()
	layout_btn.name = "Layout"
	layout_btn.text = "布局…"
	layout_btn.focus_mode = Control.FOCUS_NONE
	layout_btn.tooltip_text = "在草稿里规划本场布局、保存图纸；草稿是预览，查看差额并确认后才应用到游戏，游戏照常经营"
	layout_btn.pressed.connect(_open_layout)
	th.add_child(layout_btn)
	operating_feedback = Label.new()
	operating_feedback.name = "OperatingFeedback"
	operating_feedback.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	root.add_child(operating_feedback)
	# Save-fault bar (K-15): shown while halted; every command is refused until retry succeeds.
	halt_bar = PanelContainer.new()
	halt_bar.name = "HaltBar"
	halt_bar.add_theme_stylebox_override("panel", _box(Color("#7a1f1a")))
	root.add_child(halt_bar)
	var hh := HBoxContainer.new()
	halt_bar.add_child(hh)
	halt_label = _label(hh, "")
	halt_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	halt_label.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	retry_btn = Button.new()
	retry_btn.name = "Retry"
	retry_btn.text = "重试保存"
	retry_btn.focus_mode = Control.FOCUS_NONE
	retry_btn.pressed.connect(_on_retry)
	hh.add_child(retry_btn)
	# Read-only bar (another writer holds the lock).
	ro_bar = PanelContainer.new()
	ro_bar.name = "ReadOnlyBar"
	ro_bar.add_theme_stylebox_override("panel", _box(Color("#6b5216")))
	root.add_child(ro_bar)
	var rh := HBoxContainer.new()
	ro_bar.add_child(rh)
	ro_label = _label(rh, "")
	ro_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ro_label.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	takeover_btn = Button.new()
	takeover_btn.name = "Takeover"
	takeover_btn.text = "接管（确认另一个窗口已关闭）"
	takeover_btn.focus_mode = Control.FOCUS_NONE
	takeover_btn.pressed.connect(_on_takeover)
	rh.add_child(takeover_btn)
	# Body: build menu | map | selection panel.
	body = HBoxContainer.new()
	body.name = "Body"
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 0)
	root.add_child(body)
	menu = BuildMenu.new()
	menu.name = "BuildMenu"
	body.add_child(menu)
	view = FieldView.new()
	view.name = "FieldView"
	view.live_motion = true
	view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(view)
	panel = SelectionPanel.new()
	panel.name = "SelectionPanel"
	body.add_child(panel)
	# Blocked / error screen (no map).
	blocked_box = CenterContainer.new()
	blocked_box.name = "Blocked"
	blocked_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(blocked_box)
	var bv := VBoxContainer.new()
	blocked_box.add_child(bv)
	blocked_label = _label(bv, "")
	blocked_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	blocked_retry = Button.new()
	blocked_retry.text = "重试保存"
	blocked_retry.pressed.connect(_on_retry)
	bv.add_child(blocked_retry)
	# Status bar.
	var sb := PanelContainer.new()
	sb.name = "StatusBar"
	root.add_child(sb)
	var sh := HBoxContainer.new()
	sh.add_theme_constant_override("separation", 16)
	sb.add_child(sh)
	hover_label = _label(sh, "")
	hover_label.name = "Hover"
	notice_label = _label(sh, "")
	notice_label.name = "Notice"
	notice_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	notice_label.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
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
	recovery_results = RecoveryResults.new()
	recovery_results.name = "RecoveryResults"
	add_child(recovery_results)
	recovery_results.closed.connect(func(): (layout_dlg.dview if layout_dlg.visible else view).grab_focus())
	input = MapInput.new(self)
	view.input = input
	view.hover_changed.connect(func(_c):
		_status_kbd = false
		_refresh_status())
	view.pointer_pressed.connect(func():
		_status_kbd = false
		_refresh_status())
	menu.kind_chosen.connect(_on_kind)
	menu.end_requested.connect(func(): input.end_build())
	panel.move_requested.connect(_on_move_btn)
	panel.clear_requested.connect(func(): h_select(0))
	dialog.confirmed.connect(_on_buy)
	dialog.closed.connect(func(): view.grab_focus())
	panel.repair_requested.connect(_on_repair)
	panel.cancel_repair_requested.connect(_open_cancel_repair)
	panel.gen_toggle_requested.connect(_on_gen_toggle)
	panel.upgrade_requested.connect(_open_upgrade)
	confirm.confirmed.connect(_on_confirm)
	confirm.closed.connect(func():
		confirm_args = {}
		view.grab_focus())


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
			notice = "本轮一次救助：为 #%d 补维修差额 %s C 并立即付费开修，余额为0；再次无力恢复将结束本轮" % [r["aid_device"],Feedback.amount(r["aid_grant_uC"],6)]
		elif not r.get("auto_repairs",[]).is_empty():
			notice = "自动维护已付费开始：" + str(r["auto_repairs"]) + "；正常维修5秒，不清热，可选中查看"
		if r.get("bankrupt",0) > 0: notice = "本轮再次因正常耗尽无力恢复，已破产；经营停止，请确认开始新一轮"
		last_recovery_notice_t = r.get("t",-1)
	if session.cat != null and not _view_ready:
		_view_ready = true
		cat = session.cat
		view.setup(cat, fid)
		menu.setup(cat)
		_build_exp_buttons()
	if not session.world.is_empty():
		view.set_world(session.world)
		if selected != 0 and World.device(session.world, selected).is_empty():
			h_select(0)
	if session.state != "ready" and input != null:
		if input.st == input.BUILD or (input.st == input.PAN and input.pan_back == input.BUILD):
			input.end_build()
		input.focus_lost()
	_refresh()


func _build_exp_buttons() -> void:
	for c in exp_box.get_children():
		c.queue_free()
	for eid in cat.fields[fid]["expansions"]:
		var b := Button.new()
		b.name = "Exp_" + eid
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(_open_expansion.bind(eid))
		exp_box.add_child(b)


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
	view.build_mode = building_kind() != ""
	view.queue_redraw()
	body.visible = has_world
	blocked_box.visible = not has_world
	halt_bar.visible = st == "halted"
	halt_label.text = "%s。地图停在保存失败之前的状态，时间暂停；所有操作已暂停，请重试保存。" % session.message
	ro_bar.visible = st == "readonly" or (st == "blocked" and session.lock_conflict)
	ro_label.text = session.message
	takeover_btn.visible = session.lock_conflict
	blocked_label.text = "无法进入游戏：%s" % session.message
	if not session.notes.is_empty():
		blocked_label.text += "\n" + "\n".join(PackedStringArray(session.notes))
	blocked_retry.visible = st == "halted"
	_refresh_save()
	recovery_btn.disabled = recovery_records.is_empty()
	# Opens in every state with a world: outside READY it is a read-only view of the draft.
	layout_btn.visible = has_world
	layout_btn.disabled = not has_world
	operating_feedback.visible = has_world
	round_btn.visible = has_world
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
		operating_time.text = Feedback.clock(step["t"] if not perf.is_empty() else w["t"],session.eco)
		operating_feedback.text = Feedback.summary(perf,step["t"]) if not perf.is_empty() else "本场实绩：暂无当前状态下的已结算秒，下一经营秒更新"
		top_coins.text = "金币 %d C" % Dec.coins_floor_C(World.coins_uC(w))
		top_rp.text = "科研点 %d RP" % (Dec.parse(w["rp_uRP"])["v"] / 1000000)
		top_land.text = "%s 可建 %d 格" % [cat.fields[fid]["name"], World.land_cells(cat, w, fid)]
		top_tech.text = "已研究 " + " ".join(PackedStringArray(w["researched"]))
		var pr: String = World.field_rec(w, fid)["priority"]
		prio_btn.text = "科研优先（改为售电）" if pr == "research" else "售电优先（改为科研）"
		prio_btn.disabled = not editable()
		research_btn.disabled = not editable()
		var bought: Array = World.field_rec(w, fid)["expansions_bought"]
		for b in exp_box.get_children():
			var eid: String = String(b.name).substr(4)
			if eid in bought:
				b.text = "%s 已购" % eid.get_slice("-", 1)
				b.disabled = true
			else:
				b.text = "扩建 %s（%d C）" % [eid.get_slice("-", 1), cat.expansions[eid]["cost_C"]]
				b.disabled = not editable()
		menu.refresh(w, editable(), building_kind())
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


## Save / time state in the top bar; while RECOVERING the catch-up progress (committed + running). A tick
## job running across frames shows its position instead (P-3), and held commands their count (P-2 b).
func _refresh_save() -> void:
	var j: Dictionary = session.tick_job()
	match session.state:
		"ready":
			var q: int = session.queued()
			if not j.is_empty():
				top_save.text = "%s%s · 操作将排队" % [_job_text(j), _root_tag()] + ("（已排队 %d 个）" % q if q > 0 else "")
			else:
				top_save.text = "已保存 · 第 %d 代%s" % [session.last_saved_seq, _root_tag()] \
					+ (" · 正在执行排队的操作（剩 %d 个）" % q if q > 0 else "")
		"halted":
			top_save.text = "保存故障%s" % _root_tag()
		"readonly":
			top_save.text = "只读%s" % _root_tag()
		"recovering":
			var p: Dictionary = session.progress()
			top_save.text = "正在补算离线时间 %d / %d 秒（暂不能操作）" % [p["done"] + p["running"], p["total"]] \
				if p["total"] > 0 else "正在补算离线时间"
			if not j.is_empty():
				top_save.text += " · " + _job_text(j)
		"bankrupt":
			top_save.text = "已破产 · 存档不再推进%s" % _root_tag()
		_:
			top_save.text = session.state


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


func _hover_text(c: Vector2i) -> String:
	if c == GridBasis.NONE or cat == null:
		return "—"
	var l := World.land(cat, session.world, fid, c.x, c.y)
	var s := GridBasis.coord(c.x, c.y) + " · "
	match l["state"]:
		"terrain":
			s += "地形（不可建）" if building_kind() != "" else "地形"
		"unpurchased":
			s += "未购 %s" % l["eid"]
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
			"价格 %d C（L0）" % kd["purchase_C"],
			"格锚 %s · 朝向 r%d %s" % [GridBasis.coord(preview["x"], preview["y"]), preview["rot"], ROT_MARK[preview["rot"]]],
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
		return
	if (st == input.MOVE_PREVIEW or st == input.KEY_MOVE) and not preview.is_empty():
		var f: Dictionary = preview["from"]
		var same: bool = f["x"] == preview["x"] and f["y"] == preview["y"] and f["rot"] == preview["rot"]
		var lines: PackedStringArray = [
			"从 %s r%d %s" % [GridBasis.coord(f["x"], f["y"]), f["rot"], ROT_MARK[f["rot"]]],
			"到 %s r%d %s" % [GridBasis.coord(preview["x"], preview["y"]), preview["rot"], ROT_MARK[preview["rot"]]],
			"位置和朝向未变（放下不保存）" if same else ("可以放下" if bad.is_empty() else "不能放下（放下会回到原位）："),
		]
		var dv := World.device(w, f["id"])
		if not dv.is_empty() and dv.get("repair") != null:
			lines.append("维修中：可以移动；" + REPAIR_HINT)
		var h := "松开放下；R 旋转；右键、Esc、切走窗口或在地图外松开取消" if st == input.MOVE_PREVIEW else "方向键移动；R 旋转；Enter 放下；Esc 取消"
		panel.show_info("移动 #%d %s" % [f["id"], f["kind"]], lines, bad, h, false, false)
		return
	if selected != 0:
		var d := World.device(w, selected)
		var kd: Dictionary = cat.kinds[d["kind"]]
		var cells := World.placed_cells(cat, d["kind"], d["x"], d["y"], d["rot"])
		var lines: PackedStringArray = [
			"格锚 %s · 朝向 r%d %s" % [GridBasis.coord(d["x"], d["y"]), d["rot"], ROT_MARK[d["rot"]]],
			"占格 %d 格：%s" % [cells.size(), _cells_text(cells)],
			"等级 L%d · 已付 %d C" % [d["level"], d["paid_C"]],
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
				lines.append("单座额定容量 %s E/s；本场网段实绩待下一经营秒" % Feedback.amount(cap))
			else:
				lines.append_array(Feedback.network(perf,session.eco.stage[d["kind"]],cap,step["t"]))
		var h := "按住 350 ms 并拖动 6 px 移动；或按 M 用方向键移动" if editable() else "当前不能修改"
		panel.show_info("#%d %s %s" % [d["id"], d["kind"], kd["name"]], lines, dbad, h, editable(), true, warn)
		panel.show_gen(g)
		var ur := Commands.upgrade_reasons(cat,w,d["id"],d["level"])
		var utext := "已达 L2" if d["level"] == 2 else "升级到 L%d（%d C）…" % [d["level"]+1,kd["upgrade_C"][d["level"]]]
		panel.show_upgrade({"text":utext,"enabled":editable() and ur.is_empty()})
		if not ur.is_empty():
			panel.body.text += "\n升级：" + Reasons.join(cat,ur)
		else:
			panel.body.text += "\n本座可升级；" + _upgrade_effect(d)
		return
	panel.show_info("未选中", ["单击设备选中", "按住拖动：移动设备", "方向键移动格光标，Enter 选中光标处设备", "中键或 Space+左键拖动：平移", "滚轮：缩放 75/100/125/150%"], [], "", false, false)


## Generator detail (FT-01 §1, §4): status, switch, life, heat, cooling, repair; heat warnings;
## and the generator button row. Healthy units get a disabled repair button with the reason.
func _gen_info(w: Dictionary, d: Dictionary, kd: Dictionary, lines: PackedStringArray, bad: PackedStringArray, warn: PackedStringArray) -> Dictionary:
	var st: String = d["status"]
	var rep = d["repair"]
	var hr := _heat_rate(d["kind"], d["level"])
	var adj := Commands.adjacent_coolers(cat, w, d["field"], d["kind"], d["x"], d["y"], d["rot"])
	lines.append("状态 %s · 发电开关 %s" % [STATUS_TEXT[st], "开" if d["gen_on"] else "已暂停"])
	lines.append("寿命 %d / %d 秒 · 温度 %s H（高于 100 H 为超温）" % [d["life_ms"] / 1000, kd["life_running_s"], _h(d["heat_mH"])])
	lines.append("散热：" + _cool_text(adj, hr))
	if d["heat_mH"] > Thermal.OVERHEAT_MH:
		warn.append(OVERHEAT_WARN)
	if hr > 0 and adj.is_empty():
		warn.append(NO_COOLER_WARN)
	var g := {"repair_on": rep == null, "cancel_on": rep != null, "cancel_ok": editable(),
		"gen_text": "暂停发电" if d["gen_on"] else "恢复发电", "gen_ok": editable()}
	if rep != null:
		lines.append("%s中：剩 %d 秒，已付 %d C；可以移动；%s" % [REPAIR_TEXT[rep["kind"]], maxi(0, rep["end_t"] - w["t"]), rep["paid_C"], REPAIR_HINT])
		if rep["kind"] == "thermal":
			lines.append("热修完成后暂停发电，需手动恢复；维修不降温")
		return g
	var why: Array = Commands.repair_reasons(cat, w, d["id"], st)
	if st == "ok":
		g["repair_text"] = "维修"
		lines.append("维修：" + Reasons.join(cat, why))
		return g
	var q := Commands.repair_quote(cat, d)
	g["repair_text"] = ("热修…（%d C · %d 秒）" if q["kind"] == "thermal" else "维修（%d C · %d 秒）") % [q["fee_C"], q["dur_s"]]
	g["repair_ok"] = editable() and why.is_empty()
	lines.append("%s：%d C（L%d），%d 秒；期间不发电，散热继续" % [REPAIR_TEXT[q["kind"]], q["fee_C"], d["level"], q["dur_s"]])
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
	var txt := ("充电 ↓ %s E/s" if delta > 0 else "放电 ↑ %s E/s") % Feedback.amount(absi(delta))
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


func _on_kind(k: String) -> void:
	input.begin_build(k)
	view.grab_focus()
	_refresh()


func _on_move_btn() -> void:
	input.begin_key_move()
	view.grab_focus()
	_refresh()


func _open_expansion(eid: String) -> void:
	if input.st != input.IDLE and input.st != input.BUILD:
		return
	if input.st == input.BUILD:
		input.end_build()
	dialog.open(cat, session.world, fid, eid, Commands.expansion_reasons(cat, session.world, fid, eid))


## FT-07 layout modal over the whole window: the map input of the main view is ended first; the
## world keeps running underneath and nothing is paused.
func _open_layout() -> void:
	if session == null or session.world.is_empty() or layout_dlg.visible:
		return
	if building_kind() != "":
		input.end_build()
	input.focus_lost()
	dialog.close()
	confirm.close()
	layout_dlg.open(self)
	_refresh()


func _on_buy(eid: String) -> void:
	var r: Dictionary = session.submit("buy_expansion", [fid, eid])
	if r.has("queued"):
		dialog.close()
	_after(r, "购买 %s" % eid, func(x: Dictionary) -> void:
		if x["ok"]:
			dialog.close()
			notice = "已购买 %s：+%d 格，-%d C" % [eid, _exp_cells(eid), cat.expansions[eid]["cost_C"]]
		else:
			if dialog.visible and dialog.eid == eid:
				dialog.set_world(session.world, x["reasons"])
			notice = "未购买 %s：%s" % [eid, Reasons.join(cat, x["reasons"])])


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
	var nr: bool = session.pending_new_round
	var r: Dictionary = session.retry()
	if r["ok"]:
		if nr:
			notice = "新一轮已开始（第 %d 轮），已保存（第 %d 代）" % [session.world["round_index"], session.last_saved_seq] + NEW_ROUND_KEPT
		else:
			notice = "重试成功，已保存（第 %d 代）" % session.last_saved_seq
	else:
		notice = "重试未成功：" + Reasons.join(cat, r["reasons"])
	_refresh()


# ---- generator: repair / cancel repair / switch (FT-01 §1, §4)

func _field_switch(key: String) -> void:
	var f := World.field_rec(session.world,fid)
	var r: Dictionary = session.submit(key,[fid,not f[key]])
	var what: String = (("关闭" if f[key] else "开启") + "自动维护") if key == "auto_maint" else (("恢复" if f[key] else "暂停") + "本场发电")
	_after(r, what, func(x: Dictionary) -> void:
		notice = "本场设置已保存" if x["ok"] else Reasons.join(cat,x["reasons"]))


func _upgrade_effect(d: Dictionary) -> String:
	var role: String = cat.kinds[d["kind"]]["role"]
	var tab: Array = session.eco.rates(session.world["researched"])["kind"][d["kind"]]
	var a: Dictionary = tab[d["level"]]
	var b: Dictionary = tab[mini(2,d["level"]+1)]
	var keys: Array
	match role:
		"generator": keys = [["power","出力","E/s"],["heat","新增热","H/s"]]
		"cooler": keys = [["cool","散热","H/s"]]
		"storage": keys = [["cap","容量","E"],["chg","充电","E/s"],["dis","放电","E/s"]]
		"research": keys = [["load","科研耗电上限","E/s"]]
		"customer": keys = [["svc","接入吞吐","E/s"]]
		_: keys = [["thr","吞吐","E/s"]]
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
			notice = "已开始%s #%d：-%d C，%d 秒后完成" % [REPAIR_TEXT[rep["kind"]], id, rep["paid_C"], rep["end_t"] - session.world["t"]]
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
	confirm_args = a
	_fill_confirm()


## (Re)composes the open confirmation from the current world (temperature, coins, time left).
func _fill_confirm() -> void:
	var w: Dictionary = session.world
	var tag: String = confirm_args.get("tag", "")
	var lines: PackedStringArray = []
	confirm.ok_btn.disabled = false
	match tag:
		"upgrade":
			var d := World.device(w,confirm_args["id"])
			var rs := Commands.upgrade_reasons(cat,w,confirm_args["id"],confirm_args["level"])
			if not d.is_empty():
				lines.append("仅升级 #%d %s：L%d→L%d" % [d["id"],d["kind"],confirm_args["level"],mini(2,confirm_args["level"]+1)])
				if confirm_args["level"] < 2: lines.append("本次费用 %d C；%s" % [cat.kinds[d["kind"]]["upgrade_C"][confirm_args["level"]],_upgrade_effect(d)])
			lines.append("占地、位置、温度、剩余寿命、现有库存与实际建造购价保持；同类其它设备不变，新建仍为L0")
			if not rs.is_empty(): lines.append(Reasons.join(cat,rs))
			confirm.open(tag,"单座升级",lines,"确认升级")
			confirm.ok_btn.disabled = not editable() or not rs.is_empty()
		"heat_repair":
			var d := World.device(w, confirm_args["id"])
			if d.is_empty():
				confirm.open(tag, "热修", ["设备已不存在"], "确认热修")
				return
			var q := Commands.repair_quote(cat, d)
			var adj := Commands.adjacent_coolers(cat, w, d["field"], d["kind"], d["x"], d["y"], d["rot"])
			var have: int = Dec.coins_floor_C(World.coins_uC(w))
			lines.append("设备：#%d %s %s（L%d）" % [d["id"], d["kind"], cat.kinds[d["kind"]]["name"], d["level"]])
			lines.append("类别：%s" % STATUS_TEXT[confirm_args["status"]])
			lines.append("费用：%d C（一次付清，取消不退）" % q["fee_C"])
			lines.append("时长：%d 秒（期间不发电，散热继续）" % q["dur_s"])
			lines.append("当前温度 %s H；维修不降温；热修后暂停" % _h(d["heat_mH"]))
			lines.append("散热：" + _cool_text(adj, _heat_rate(d["kind"], d["level"])))
			lines.append("修完后需手动“恢复发电”；温度仍高于 100 H 时发电，每秒另扣 10 寿命秒")
			lines.append("当前金币 %d C，%s" % [have, "维修后剩余 %d C" % (have - q["fee_C"]) if have >= q["fee_C"] else "不足（还差 %d C）" % (q["fee_C"] - have)])
			confirm.open(tag, "热修 #%d" % d["id"], lines, "确认热修")
		"cancel_repair":
			var d := World.device(w, confirm_args["id"])
			if d.is_empty() or d["repair"] == null:
				confirm.open(tag, "取消维修", ["设备已不在维修中"], "确认取消维修")
				return
			var rep: Dictionary = d["repair"]
			lines.append("取消 #%d %s 的%s（还剩 %d 秒）" % [d["id"], d["kind"], REPAIR_TEXT[rep["kind"]], maxi(0, rep["end_t"] - w["t"])])
			lines.append("已付 %d C 不退还" % rep["paid_C"])
			lines.append("保留当前温度 %s H 和剩余寿命，回到“%s”" % [_h(d["heat_mH"]), STATUS_TEXT[d["status"]]])
			lines.append("取消后这台暂停发电，不会自动再修；需要时请手动维修或恢复发电")
			confirm.open(tag, "取消维修 #%d" % d["id"], lines, "确认取消维修")
		"new_round":
			var bk: bool = session.state == "bankrupt"
			lines.append(("本轮已破产。" if bk else "") + "结束第 %d 轮，开始第 %d 轮。此操作不可撤销。" % [w["round_index"], w["round_index"] + 1])
			lines.append("清除：金币（重置为 %d C）、全部设备（含库存、单座等级和维修）、已购扩建土地、已付费启用的场地、各场暂停与自动维护开关" % cat.initial_coins_C)
			lines.append("保留：科技（已研究 %d 项）、科研点 %d RP、成就、图纸" % [w["researched"].size(), Dec.parse(w["rp_uRP"])["v"] / 1000000])
			lines.append("新一轮只启用 %s，回到初始土地" % cat.fields["F01"]["name"])
			lines.append("保存成功才开始新一轮；保存失败会停在本轮并提示重试")
			confirm.open(tag, "开始新一轮" if bk else "结束本轮", lines, "确认开始新一轮" if bk else "确认结束本轮")


func _on_confirm(tag: String) -> void:
	var a: Dictionary = confirm_args
	confirm.close()
	match tag:
		"upgrade":
			var r: Dictionary = session.submit("upgrade",[a["id"],a["level"]])
			_after(r, "升级 #%d" % a["id"], func(x: Dictionary) -> void:
				notice = "本座升级已保存" if x["ok"] else "未升级："+Reasons.join(cat,x["reasons"]))
		"heat_repair":
			_submit_repair(a["id"], a["status"])
		"cancel_repair":
			var rep = World.device(session.world, a["id"]).get("repair")
			var r: Dictionary = session.submit("cancel_repair", [a["id"]])
			_after(r, "取消 #%d 维修" % a["id"], func(x: Dictionary) -> void:
				if x["ok"]:
					var nd := World.device(session.world, a["id"])
					var fee: String = ("已付 %d C 不退" % rep["paid_C"]) if rep != null else "已付维修费不退"
					notice = "已取消 #%d 维修：%s，回到“%s”，已暂停发电" % [a["id"], fee, STATUS_TEXT[nd["status"]]]
				else:
					notice = "未取消 #%d 维修：%s" % [a["id"], Reasons.join(cat, x["reasons"])])
		"new_round":
			var r: Dictionary = session.new_round()
			_after(r, "结束本轮并开始新一轮", func(x: Dictionary) -> void:
				if x["ok"]:
					h_select(0)
					notice = "新一轮已开始（第 %d 轮），已保存（第 %d 代）" % [session.world["round_index"], session.last_saved_seq] + NEW_ROUND_KEPT
				else:
					notice = "未开始新一轮，仍在本轮：%s" % Reasons.join(cat, x["reasons"]))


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
		if nid in session.world["researched"]:
			continue
		var n: Dictionary = cat.nodes[nid]
		var why: Array = Tech.research_reasons(cat, session.world, nid)
		var label: String = "%s %s（%d RP）" % [nid, n["name"], n["cost_RP"]]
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
			notice = "已研究 %s %s（-%d RP）" % [nid, cat.nodes[nid]["name"], cat.nodes[nid]["cost_RP"]]
		else:
			notice = "未研究 %s：%s" % [nid, Reasons.join(cat, x["reasons"])])


func _on_takeover() -> void:
	selected = 0
	session.takeover(args)
	notice = "已接管存档目录"
	_refresh()


func _unhandled_key_input(ev: InputEvent) -> void:
	if not ev is InputEventKey:
		return
	if layout_dlg.visible and not recovery_results.visible:
		if layout_dlg.key_input(ev):
			get_viewport().set_input_as_handled()
		return
	if dialog.visible or confirm.visible or recovery_results.visible:
		if ev.pressed and ev.keycode == KEY_ESCAPE:
			dialog.close()
			confirm.close()
			recovery_results.close()
			get_viewport().set_input_as_handled()
		return
	if session != null and not session.world.is_empty() and input.key(ev.keycode, ev.pressed, ev.echo):
		get_viewport().set_input_as_handled()


# ------------------------------------------------------------------ MapInput host (h_*)


func h_cell_at(p: Vector2) -> Vector2i:
	return view.hit_cell(p)


func h_cell_raw(p: Vector2) -> Vector2i:
	return view.basis.cell_raw(p)


func h_occupant(c: Vector2i) -> int:
	return view.occ_at(c)


func h_select(id: int) -> void:
	selected = id
	view.selected = id
	view.queue_redraw()
	_refresh_panel()


func h_device(id: int) -> Dictionary:
	return World.device(session.world, id)


func h_selected() -> int:
	return selected


func h_can_edit() -> bool:
	return editable()


func h_preview(p: Dictionary) -> void:
	view.build_mode = building_kind() != ""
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
	view.set_preview(p, preview_reasons.is_empty())
	_refresh_panel()


func h_build(kind: String, a: Vector2i, rot: int) -> void:
	var r: Dictionary = session.submit("build", [fid, kind, a.x, a.y, rot])
	_after(r, "建造 %s 于 %s r%d" % [kind, GridBasis.coord(a.x, a.y), rot], func(x: Dictionary) -> void:
		if x["ok"]:
			notice = "已建造 %s 于 %s r%d（-%d C）" % [kind, GridBasis.coord(a.x, a.y), rot, cat.kinds[kind]["purchase_C"]]
		else:
			notice = "未建造 %s：%s" % [kind, Reasons.join(cat, x["reasons"])])


## A held move (QUEUED) leaves the device in place until it runs; MapInput then calls h_rejected,
## which keeps the queued notice.
func h_move(dev: Dictionary, a: Vector2i, rot: int) -> Dictionary:
	var r: Dictionary = session.submit("move", [dev["id"], dev["x"], dev["y"], dev["rot"], a.x, a.y, rot])
	var id: int = dev["id"]
	var to := "#%d %s 到 %s r%d" % [id, dev["kind"], GridBasis.coord(a.x, a.y), rot]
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
	_refresh()


func h_follow() -> void:
	view.follow()
	_status_kbd = true
	_refresh_status()


func h_cursor_ok() -> bool:
	return session != null and not session.world.is_empty() and view.has_focus()


func h_cursor_clamp(c: Vector2i) -> Vector2i:
	return view.cursor_clamp(c)
