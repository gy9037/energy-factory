extends Control
## FT-03 formal main: the minimal operable shell. Session + field view + build menu + selection
## panel + expansion dialog + save-fault bar. Implements the MapInput host callbacks (h_*).
## Placeholder visuals only (not B01 art). Optional ++ --ui-scale=100|125|150 scales the HUD and
## the header strips only; map cells follow the map zoom only (Q-09 proposal, PM to confirm).

const Session = preload("res://src/formal/session/session.gd")
const World = preload("res://src/formal/model/world.gd")
const Commands = preload("res://src/formal/model/commands.gd")
const Tech = preload("res://src/formal/model/tech.gd")
const Dec = preload("res://src/formal/model/dec.gd")
const GridBasis = preload("res://src/formal/ui/grid_basis.gd")
const MapInput = preload("res://src/formal/ui/map_input.gd")
const FieldView = preload("res://src/formal/ui/field_view.gd")
const BuildMenu = preload("res://src/formal/ui/build_menu.gd")
const SelectionPanel = preload("res://src/formal/ui/selection_panel.gd")
const ExpansionDialog = preload("res://src/formal/ui/expansion_dialog.gd")
const Reasons = preload("res://src/formal/ui/reasons.gd")

const UI_SCALES := [100, 125, 150]
const ROT_MARK := ["↑", "→", "↓", "←"]
const REPAIR_HINT := "散热连接会变化；维修时间不缩短"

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
var _view_ready := false

var top_title: Label
var top_coins: Label
var top_land: Label
var top_tech: Label
var top_rp: Label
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
func _process(_dt: float) -> void:
	if session == null:
		return
	session.frame()
	if session.state == "recovering":
		_refresh_save()
	if session.report_new:
		session.report_new = false
		notice = _report_text(session.world["last_report"])
		_refresh()


## Platform resume / focus-in is recovery trigger 1 (FT-02 §10.3); credit then comes from the anchor.
func _notification(what: int) -> void:
	if session != null and (what == NOTIFICATION_APPLICATION_RESUMED or what == NOTIFICATION_APPLICATION_FOCUS_IN):
		session.resume_hint = true


func _report_text(lr: Dictionary) -> String:
	var s := "离线补算 %d 秒：金币 %s C，科研点 %s RP" % [lr["ticks"], _signed(lr["coins_uC"]), _signed(lr["rp_uRP"])]
	if lr["trunc_ms"] > 0:
		s += "；超出离线上限的 %d 秒未计入" % (lr["trunc_ms"] / 1000)
	return s


## Signed whole units of a canonical µ-amount, rounded toward zero ("+12", "-3", "0").
static func _signed(d: String) -> String:
	var v: int = Dec.parse(d)["v"]
	var u: int = absi(v) / Dec.UC_PER_C
	return "0" if u == 0 else ("+%d" % u if v > 0 else "-%d" % u)


# ------------------------------------------------------------------ boot


func boot(a: PackedStringArray) -> void:
	args = a
	var pct := 100
	var bad_scale := ""
	for s in a:
		if s.begins_with("--ui-scale="):
			var v := s.substr(11)
			if v.is_valid_int() and int(v) in UI_SCALES:
				pct = int(v)
			else:
				bad_scale = v
	set_ui_scale(pct / 100.0)
	if bad_scale != "":
		notice = "忽略无效的 --ui-scale=%s（可用 100/125/150）" % bad_scale
	session = Session.new()
	if session_hook.is_valid():
		session_hook.call(session)
	session.changed.connect(_on_session)
	session.start(a)
	_on_session()
	if not session.notes.is_empty():
		notice = "；".join(PackedStringArray(session.notes)) + ("；" + notice if notice != "" else "")
		_refresh()
	view.grab_focus()


func set_ui_scale(s: float) -> void:
	ui_scale = s
	var t := Theme.new()
	t.default_font_size = roundi(16 * s)
	theme = t
	view.set_ui_scale(s)
	menu.custom_minimum_size = Vector2(roundi(210 * s), 0)
	panel.custom_minimum_size = Vector2(roundi(250 * s), 0)
	dialog.ui_scale = s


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
	top_title = _label(th, "能源工厂 FT-03（占位图形）")
	top_coins = _label(th, "")
	top_coins.name = "Coins"
	top_land = _label(th, "")
	top_rp = _label(th, "")
	top_rp.name = "RP"
	top_tech = _label(th, "")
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
	top_save = _label(th, "")
	top_save.name = "SaveState"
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
	dialog = ExpansionDialog.new()
	dialog.name = "ExpansionDialog"
	add_child(dialog)
	input = MapInput.new(self)
	view.input = input
	view.hover_changed.connect(func(_c): _refresh_status())
	menu.kind_chosen.connect(_on_kind)
	menu.end_requested.connect(func(): input.end_build())
	panel.move_requested.connect(_on_move_btn)
	panel.clear_requested.connect(func(): h_select(0))
	dialog.confirmed.connect(_on_buy)
	dialog.closed.connect(func(): view.grab_focus())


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
	if has_world:
		var w: Dictionary = session.world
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
	_refresh_panel()
	_refresh_status()


## Save / time state in the top bar; while RECOVERING the catch-up progress (committed + running).
func _refresh_save() -> void:
	match session.state:
		"ready":
			top_save.text = "已保存 · 第 %d 代%s" % [session.last_saved_seq, _root_tag()]
		"halted":
			top_save.text = "保存故障%s" % _root_tag()
		"readonly":
			top_save.text = "只读%s" % _root_tag()
		"recovering":
			var p: Dictionary = session.progress()
			top_save.text = "正在补算离线时间 %d / %d 秒（暂不能操作）" % [p["done"] + p["running"], p["total"]] \
				if p["total"] > 0 else "正在补算离线时间"
		"bankrupt":
			top_save.text = "已破产 · 存档不再推进%s" % _root_tag()
		_:
			top_save.text = session.state


func _root_tag() -> String:
	return "（验证目录）" if session.root_mode == "verification" else ""


func _refresh_status() -> void:
	hover_label.text = _hover_text(view.hover) if session != null and not session.world.is_empty() else ""
	notice_label.text = notice


func _hover_text(c: Vector2i) -> String:
	if c == GridBasis.NONE or cat == null:
		return "—"
	var l := World.land(cat, session.world, fid, c.x, c.y)
	var s := GridBasis.coord(c.x, c.y) + " · "
	match l["state"]:
		"terrain":
			s += "地形（不可建）"
		"unpurchased":
			s += "未购 %s" % l["eid"]
		"buildable":
			s += "可建地"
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
			"可以建造" if bad.is_empty() else "不能建造：",
		]
		panel.show_info("建造 %s %s" % [preview["kind"], kd["name"]], lines, bad,
			"左键或 Enter 建造（模式保持）；R 旋转；方向键移动格锚；Esc 或“结束建造”退出", false, false)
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
		var h := "松开放下；R 旋转；右键、Esc 或切走窗口取消" if st == input.MOVE_PREVIEW else "方向键移动；R 旋转；Enter 放下；Esc 取消"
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
		if kd["role"] == "generator":
			lines.append("寿命 %d s · 热 %d mH · 状态 %s" % [d["life_ms"] / 1000, d["heat_mH"], d["status"]])
		if kd["role"] == "storage":
			lines.append("库存 %d mE" % d["stock_mE"])
		if d.get("repair") != null:
			lines.append("维修中（%s）：可以移动；%s" % [d["repair"]["kind"], REPAIR_HINT])
		var h := "按住 350 ms 并拖动 6 px 移动；或按 M 用方向键移动" if editable() else "当前不能修改"
		panel.show_info("#%d %s %s" % [d["id"], d["kind"], kd["name"]], lines, [], h, editable(), true)
		return
	panel.show_info("未选中", ["单击设备选中", "按住拖动：移动设备", "中键或 Space+左键拖动：平移", "滚轮：缩放 75/100/125/150%"], [], "", false, false)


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


func _on_buy(eid: String) -> void:
	var before: int = World.land_cells(cat, session.world, fid)
	var r: Dictionary = session.submit("buy_expansion", [fid, eid])
	if r["ok"]:
		dialog.close()
		notice = "已购买 %s：+%d 格，-%d C" % [eid, World.land_cells(cat, session.world, fid) - before, cat.expansions[eid]["cost_C"]]
	else:
		dialog.set_world(session.world, r["reasons"])
		notice = "未购买 %s：%s" % [eid, Reasons.join(cat, r["reasons"])]
	_refresh()


func _on_retry() -> void:
	var r: Dictionary = session.retry()
	if r["ok"]:
		notice = "重试成功，已保存（第 %d 代）" % session.last_saved_seq
	else:
		notice = "重试未成功：" + Reasons.join(cat, r["reasons"])
	_refresh()


func _on_priority() -> void:
	var to: String = "sale" if World.field_rec(session.world, fid)["priority"] == "research" else "research"
	var r: Dictionary = session.submit("priority", [fid, to])
	var nm: String = "科研" if to == "research" else "售电"
	notice = ("已改为%s优先" % nm) if r["ok"] else ("未改为%s优先：%s" % [nm, Reasons.join(cat, r["reasons"])])
	_refresh()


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
	if r["ok"]:
		notice = "已研究 %s %s（-%d RP）" % [nid, cat.nodes[nid]["name"], cat.nodes[nid]["cost_RP"]]
	else:
		notice = "未研究 %s：%s" % [nid, Reasons.join(cat, r["reasons"])]
	_refresh()


func _on_takeover() -> void:
	selected = 0
	session.takeover(args)
	notice = "已接管存档目录"
	_refresh()


func _unhandled_key_input(ev: InputEvent) -> void:
	if not ev is InputEventKey:
		return
	if dialog.visible:
		if ev.pressed and ev.keycode == KEY_ESCAPE:
			dialog.close()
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
	if r["ok"]:
		notice = "已建造 %s 于 %s r%d（-%d C）" % [kind, GridBasis.coord(a.x, a.y), rot, cat.kinds[kind]["purchase_C"]]
	else:
		notice = "未建造 %s：%s" % [kind, Reasons.join(cat, r["reasons"])]
	_refresh()


func h_move(dev: Dictionary, a: Vector2i, rot: int) -> Dictionary:
	var r: Dictionary = session.submit("move", [dev["id"], dev["x"], dev["y"], dev["rot"], a.x, a.y, rot])
	if r["ok"]:
		notice = "已移动 #%d %s 到 %s r%d" % [dev["id"], dev["kind"], GridBasis.coord(a.x, a.y), rot]
		if World.device(session.world, dev["id"]).get("repair") != null:
			notice += "（维修中：%s）" % REPAIR_HINT
		_refresh()
	return r


func h_rejected(reasons: Array) -> void:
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
