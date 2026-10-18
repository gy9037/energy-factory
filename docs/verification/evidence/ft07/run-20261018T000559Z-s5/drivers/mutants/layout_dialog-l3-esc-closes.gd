extends Control
## FT-07 S5 layout dialog (kickoff checklist §1, §3.1, §6.2, §8): a full-window modal over the formal
## main scene holding a private draft of one field's layout. The draft has its own FieldView, MapInput
## and build menu, and this node is their host (h_*). Draft rows are virtual: items {kind, x, y, rot}
## drawn as fresh L0 devices with slot ids 1..n, so no real device id, heat, life or level is read into
## the draft or a blueprint, and nothing here submits a command or a layout transaction to the Session.
## Blueprints go through BlueprintStore (only blueprint files are written). The world keeps running
## underneath; the host calls refresh_status() on every session change, so a save fault, read-only,
## catch-up or bankruptcy shows at once even when world.t has not moved. Outside READY the draft is
## kept but cannot be edited, loaded into or saved. Difference table, confirmation and apply: S6.

signal closed

const World = preload("res://src/formal/model/world.gd")
const Layout = preload("res://src/formal/model/layout.gd")
const BlueprintStore = preload("res://src/formal/save/blueprint_store.gd")
const GridBasis = preload("res://src/formal/ui/grid_basis.gd")
const MapInput = preload("res://src/formal/ui/map_input.gd")
const FieldView = preload("res://src/formal/ui/field_view.gd")
const BuildMenu = preload("res://src/formal/ui/build_menu.gd")
const ConfirmDialog = preload("res://src/formal/ui/confirm_dialog.gd")
const Reasons = preload("res://src/formal/ui/reasons.gd")

const ROT_MARK := ["↑", "→", "↓", "←"]
const STATE_CODE := {"halted": "HALTED", "readonly": "READ_ONLY", "recovering": "RECOVERING", "bankrupt": "BANKRUPT"}
const STATE_COLOR := {"ready": Color("#26323d"), "halted": Color("#7a1f1a"), "readonly": Color("#6b5216"),
	"recovering": Color("#1f4a6b"), "bankrupt": Color("#7a1f1a")}

var m = null  # the formal main scene (session, notice, retry)
var cat = null
var fid := "F01"
var bp = null  # BlueprintStore on the session's world store
## The draft: legal layout items {kind, x, y, rot}; slot i is drawn as virtual id i + 1.
var items: Array = []
var dirty := false
## Blueprint the draft was last loaded from or saved to (null: none, "保存" makes a new one).
var bp_id = null
var sel := 0
var preview: Dictionary = {}
var preview_reasons: Array = []
var notice := ""
## Draw-only world of the draft view: real land and research, virtual devices.
var dw: Dictionary = {}
var _bought: Array = []
var _all_kinds := {}
var entries: Array = []  # blueprint list rows shown, in list order
var _ask_id := ""

var box: PanelContainer
var title: Label
var close_btn: Button
var status_box: PanelContainer
var status_label: Label
var retry_btn: Button
var dmenu
var dview
var dinput
var side: VBoxContainer
var info: Label
var remove_btn: Button
var bp_list: ItemList
var bp_used: Label
var name_edit: LineEdit
var load_btn: Button
var save_btn: Button
var save_as_btn: Button
var delete_btn: Button
var bp_msg: Label
var notice_label: Label
var ask


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)
	var mc := MarginContainer.new()
	mc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for s in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		mc.add_theme_constant_override(s, 12)
	add_child(mc)
	box = PanelContainer.new()
	box.name = "Box"
	mc.add_child(box)
	var v := VBoxContainer.new()
	box.add_child(v)
	var head := HBoxContainer.new()
	v.add_child(head)
	title = Label.new()
	title.name = "Title"
	title.text = "布局（草稿预览，未应用）"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	close_btn = _button(head, "LayoutClose", "关闭", close_view)
	status_box = PanelContainer.new()
	status_box.name = "LayoutStatus"
	v.add_child(status_box)
	var sh := HBoxContainer.new()
	status_box.add_child(sh)
	status_label = Label.new()
	status_label.name = "StatusText"
	status_label.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sh.add_child(status_label)
	retry_btn = _button(sh, "LayoutRetry", "重试保存", func(): m._on_retry())
	var body := HBoxContainer.new()
	body.name = "DraftBody"
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(body)
	dmenu = BuildMenu.new()
	dmenu.name = "DraftMenu"
	body.add_child(dmenu)
	dview = FieldView.new()
	dview.name = "DraftView"
	dview.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dview.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(dview)
	side = VBoxContainer.new()
	side.name = "DraftSide"
	body.add_child(side)
	info = Label.new()
	info.name = "DraftInfo"
	info.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	side.add_child(info)
	remove_btn = _button(side, "RemoveSelected", "从草稿移除选中（Delete）", _remove_selected)
	side.add_child(HSeparator.new())
	var bl := Label.new()
	bl.text = "图纸（只保存草稿，不改变游戏）"
	bl.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	side.add_child(bl)
	bp_list = ItemList.new()
	bp_list.name = "BlueprintList"
	bp_list.focus_mode = Control.FOCUS_NONE
	bp_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	bp_list.item_selected.connect(_on_pick)
	side.add_child(bp_list)
	bp_used = Label.new()
	bp_used.name = "BlueprintUsed"
	side.add_child(bp_used)
	name_edit = LineEdit.new()
	name_edit.name = "BlueprintName"
	name_edit.placeholder_text = "图纸名称（1–40 字）"
	side.add_child(name_edit)
	var bh := HFlowContainer.new()
	side.add_child(bh)
	load_btn = _button(bh, "LoadBlueprint", "载入到草稿…", _on_load)
	save_btn = _button(bh, "SaveBlueprint", "保存图纸", func(): _on_save(false))
	save_as_btn = _button(bh, "SaveAsBlueprint", "另存为新图纸", func(): _on_save(true))
	delete_btn = _button(bh, "DeleteBlueprint", "删除图纸…", _on_delete)
	bp_msg = Label.new()
	bp_msg.name = "BlueprintMsg"
	bp_msg.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	side.add_child(bp_msg)
	notice_label = Label.new()
	notice_label.name = "DraftNotice"
	notice_label.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	v.add_child(notice_label)
	ask = ConfirmDialog.new()
	ask.name = "LayoutConfirm"
	add_child(ask)
	ask.confirmed.connect(_on_ask)
	ask.closed.connect(func(): dview.grab_focus())
	dinput = MapInput.new(self)
	dview.input = dinput
	dmenu.kind_chosen.connect(_on_kind)
	dmenu.end_requested.connect(func(): dinput.end_build())
	set_ui_scale(1.0)


static func _button(parent: Node, n: String, t: String, f: Callable) -> Button:
	var b := Button.new()
	b.name = n
	b.text = t
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(f)
	parent.add_child(b)
	return b


func set_ui_scale(s: float) -> void:
	dview.set_ui_scale(s)
	dmenu.custom_minimum_size = Vector2(roundi(210 * s), 0)
	side.custom_minimum_size = Vector2(roundi(270 * s), 0)


func set_art_theme(t: String) -> void:
	dview.set_art_theme(t)


## Opens the modal with a draft equal to the current layout of main's field (L-07). Nothing is issued.
func open(main) -> void:
	m = main
	if cat != m.cat:
		cat = m.cat
		fid = m.fid
		dview.setup(cat, fid)
		dmenu.setup(cat)
		var nodes: Array = []
		for k in cat.kind_order:
			nodes.append(cat.kinds[k]["unlock"])
		_all_kinds = {"researched": nodes}
	dview.set_art_theme(m.view.art_theme)
	dinput.clock = m.input.clock
	bp = BlueprintStore.new(cat, m.session.store)
	items = _field_items()
	dirty = false
	bp_id = null
	name_edit.text = ""
	bp_msg.text = ""
	sel = 0
	dview.selected = 0
	preview = {}
	preview_reasons = []
	dview.set_preview({}, true)
	notice = "草稿已按当前场地布局初始化（预览，未应用）"
	_rebuild()
	_reload_list()
	visible = true
	refresh_status()
	dview.grab_focus()


## §6.2: closing drops the unsaved draft; saved blueprints stay; the game is not touched.
func close_view() -> void:
	if not visible:
		return
	ask.close()
	_stop_input()
	items = []
	dirty = false
	visible = false
	closed.emit()


func _stop_input() -> void:
	if building_kind() != "":
		dinput.end_build()
	dinput.focus_lost()


func can_edit() -> bool:
	return m != null and m.session.state == "ready"


func building_kind() -> String:
	if dinput.st == dinput.BUILD or (dinput.st == dinput.PAN and dinput.pan_back == dinput.BUILD):
		return dinput.build_kind
	return ""


func _field_items() -> Array:
	var raw: Array = []
	for d in m.session.world["devices"]:
		if d["field"] == fid:
			raw.append({"kind": d["kind"], "x": d["x"], "y": d["y"], "rot": d["rot"]})
	return Layout.normalize_intent(cat, fid, raw)["items"]


func _rebuild() -> void:
	var w: Dictionary = m.session.world
	var devs: Array = []
	for i in items.size():
		var it: Dictionary = items[i]
		devs.append(World.new_device(cat, i + 1, it["kind"], fid, it["x"], it["y"], it["rot"]))
	_bought = World.field_rec(w, fid)["expansions_bought"].duplicate()
	dw = {"fields": w["fields"].duplicate(true), "researched": w["researched"].duplicate(), "devices": devs}
	if sel > items.size():
		sel = 0
		dview.selected = 0
	dview.set_world(dw)
	_refresh_side()


## Every session change (host _refresh) and every catch-up frame: state, fault and alert text now.
func refresh_status() -> void:
	if not visible:
		return
	var s = m.session
	if s.world.is_empty():
		close_view()
		return
	if World.field_rec(s.world, fid)["expansions_bought"] != _bought:
		_rebuild()
	if not can_edit():
		ask.close()
		_stop_input()
	var t := ""
	match s.state:
		"ready":
			t = "游戏照常经营（%s）；草稿只是预览，未应用，保存图纸不改变游戏" % m.top_save.text
		"halted":
			if not s.layout_pending.is_empty():
				t = "未应用：保存失败；重试将保存本次交易。%s；时间暂停，草稿暂不能修改" % s.message
			else:
				t = "%s。时间暂停，所有操作已暂停；草稿暂不能修改、图纸暂不能保存，请重试保存或关闭视图" % s.message
		"readonly":
			t = "只读：%s。草稿不能修改，图纸不能保存；关闭视图后可在主界面接管" % s.message
		"recovering":
			t = "%s；草稿暂不能修改，补算完成后可继续编辑" % m.top_save.text
		"bankrupt":
			t = "已破产 · 存档不再推进：草稿不能修改，图纸不能保存；关闭视图后可确认开始新一轮"
		_:
			t = "当前不能修改草稿：%s" % s.message
	if m.notice != "":
		t += "\n经营提示：" + m.notice
	status_label.text = t
	status_box.add_theme_stylebox_override("panel", _style(STATE_COLOR.get(s.state, STATE_COLOR["halted"])))
	retry_btn.visible = s.state == "halted"
	_refresh_side()


static func _style(c: Color) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = c
	b.content_margin_left = 8
	b.content_margin_right = 8
	b.content_margin_top = 4
	b.content_margin_bottom = 4
	return b


func _refresh_side() -> void:
	var editable := can_edit()
	var pick := _picked()
	dview.build_mode = building_kind() != ""
	dview.queue_redraw()
	dmenu.refresh(_all_kinds, editable, building_kind())
	remove_btn.disabled = not editable or sel == 0
	load_btn.disabled = not editable or pick.get("kind", "") != "valid"
	delete_btn.disabled = not editable or not (pick.get("kind", "") in ["valid", "invalid"])
	save_btn.disabled = not editable
	save_as_btn.disabled = not editable
	save_btn.text = "保存图纸" if bp_id == null else "保存到当前图纸"
	name_edit.editable = editable
	if not m.session.layout_pending.is_empty():
		close_btn.text = "关闭视图（待保存交易仍保留）"
	else:
		close_btn.text = "取消并关闭（丢弃未保存的草稿）" if dirty else "关闭"
	info.text = _info_text()
	notice_label.text = notice


func _info_text() -> String:
	var lines: PackedStringArray = []
	var st: int = dinput.st
	if st == dinput.PAN:
		st = dinput.pan_back
	if not preview.is_empty() and (st == dinput.BUILD or st == dinput.MOVE_PREVIEW or st == dinput.KEY_MOVE):
		var kd: Dictionary = cat.kinds[preview["kind"]]
		lines.append("%s %s %s · 格锚 %s · 朝向 r%d %s" % ["放置" if st == dinput.BUILD else "移动", preview["kind"], kd["name"],
			GridBasis.coord(preview["x"], preview["y"]), preview["rot"], ROT_MARK[preview["rot"]]])
		if preview_reasons.is_empty():
			lines.append("可以放入草稿" if st == dinput.BUILD else "可以放下")
		else:
			lines.append("不能放入草稿：" if st == dinput.BUILD else "不能放下（放下会回到原位）：")
			for r in preview_reasons:
				lines.append("· " + Reasons.text(cat, r))
		if st == dinput.BUILD:
			lines.append("左键或 Enter 放置（模式保持）；R 旋转；方向键移动格锚；Esc 或“结束建造”退出")
		elif st == dinput.MOVE_PREVIEW:
			lines.append("松开放下；R 旋转；右键或 Esc 取消")
		else:
			lines.append("方向键移动；R 旋转；Enter 放下；Esc 取消")
	elif sel != 0:
		var it: Dictionary = items[sel - 1]
		lines.append("草稿设备 %s %s · 格锚 %s · 朝向 r%d %s" % [it["kind"], cat.kinds[it["kind"]]["name"],
			GridBasis.coord(it["x"], it["y"]), it["rot"], ROT_MARK[it["rot"]]])
		lines.append("按住拖动移动；M 后方向键移动、Enter 放下；移动时 R 旋转；Delete 移除")
	else:
		lines.append("草稿共 %d 台设备%s" % [items.size(), "（有未保存的编辑）" if dirty else ""])
		lines.append("单击草稿中的设备选中；左侧选种类放置；中键或 Space+左键平移，滚轮缩放")
	var notes := _notes()
	if not notes.is_empty():
		lines.append("提示（可以保存为图纸，应用前需满足）：")
		for n in notes:
			lines.append("· " + n)
	if not can_edit():
		lines.append("当前不能修改草稿")
	return "\n".join(lines)


## Unbought land and missing research may be planned (§7.2; apply refuses them): listed, not refused.
func _notes() -> PackedStringArray:
	var eids := {}
	var nodes := {}
	for it in items:
		var node: String = cat.kinds[it["kind"]]["unlock"]
		if not (node in dw["researched"]):
			nodes[node] = true
		for c in World.placed_cells(cat, it["kind"], it["x"], it["y"], it["rot"]):
			var l := World.land(cat, dw, fid, c.x, c.y)
			if l["state"] == "unpurchased":
				eids[l["eid"]] = true
	var out: PackedStringArray = []
	var ek: Array = eids.keys()
	ek.sort()
	for e in ek:
		out.append(Reasons.text(cat, {"code": "UNPURCHASED", "arg": e}))
	var nk: Array = nodes.keys()
	nk.sort()
	for n in nk:
		out.append(Reasons.text(cat, {"code": "TECH_MISSING", "arg": n}))
	return out


## Hard reasons (normalize_intent) the draft with slot skip replaced by it (skip -1: it added) would
## break. The draft is always a legal layout (current field, a stored blueprint, or checked edits), so
## every reason concerns it.
func _reasons(skip: int, it: Dictionary) -> Array:
	var cand: Array = []
	for i in items.size():
		if i != skip:
			cand.append(items[i])
	cand.append(it)
	return Layout.normalize_intent(cat, fid, cand)["reasons"]


func _remove_selected() -> void:
	if not can_edit() or sel == 0 or dinput.st != dinput.IDLE:
		return
	var it: Dictionary = items[sel - 1]
	items.remove_at(sel - 1)
	dirty = true
	sel = 0
	dview.selected = 0
	notice = "草稿：已移除 %s（%s r%d）；未应用" % [it["kind"], GridBasis.coord(it["x"], it["y"]), it["rot"]]
	_rebuild()


## Keys the host did not route elsewhere while the modal is open. Esc never closes the view.
func key_input(ev: InputEventKey) -> bool:
	if ev.pressed and ev.keycode == KEY_ESCAPE and not ask.visible:
		close_view()
		return true
	if ask.visible:
		if ev.pressed and ev.keycode == KEY_ESCAPE:
			ask.close()
			return true
		return false
	if ev.pressed and not ev.echo and (ev.keycode == KEY_DELETE or ev.keycode == KEY_BACKSPACE) \
			and dinput.st == dinput.IDLE and sel != 0:
		_remove_selected()
		return true
	return dinput.key(ev.keycode, ev.pressed, ev.echo)


func _on_kind(k: String) -> void:
	dinput.begin_build(k)
	dview.grab_focus()
	_refresh_side()


# ---------------------------------------------------------------- blueprints


func _reload_list() -> void:
	var keep = _picked().get("id", bp_id)
	bp_list.clear()
	entries = []
	var r: Dictionary = bp.list(fid)
	if not r["ok"]:
		bp_used.text = "图纸列表读取失败：" + r["error"]
		return
	for e in r["entries"]:
		if e["kind"] == "deleted":
			continue
		if e["kind"] == "valid":
			bp_list.add_item("%s（第 %d 代）" % [e["name"], e["gen"]])
		else:
			bp_list.add_item("［不能载入：%s］%s" % [e["error"], e["name"] if e["name"] != "" else e["id"].substr(0, 8)])
		entries.append(e)
		if e["id"] == keep:
			bp_list.select(entries.size() - 1)
	bp_used.text = "本场地图纸 %d / %d 份" % [r["used"], r["max"]]


func _picked() -> Dictionary:
	var s: PackedInt32Array = bp_list.get_selected_items()
	if s.is_empty() or s[0] >= entries.size():
		return {}
	return entries[s[0]]


func _on_pick(i: int) -> void:
	if i < entries.size() and entries[i]["name"] != "":
		name_edit.text = entries[i]["name"]
	_refresh_side()


## L-07: loading replaces the draft only (never applies); unsaved edits need a confirmation first.
func _on_load() -> void:
	var e := _picked()
	if not can_edit() or e.get("kind", "") != "valid":
		return
	if dirty:
		_ask_id = e["id"]
		ask.open("load", "载入图纸会覆盖草稿", PackedStringArray([
			"草稿里有未保存的编辑，载入“%s”会覆盖它们。" % e["name"],
			"载入只改变草稿，不应用到游戏。"]), "覆盖草稿并载入")
		return
	_load(e["id"])


func _load(id: String) -> void:
	var r: Dictionary = bp.read(fid, id)
	if not r["ok"]:
		bp_msg.text = "未载入：" + r["error"]
		_reload_list()
		_refresh_side()
		return
	if building_kind() == "":
		dinput.focus_lost()
	items = r["items"]
	dirty = false
	bp_id = id
	name_edit.text = r["name"]
	sel = 0
	dview.selected = 0
	bp_msg.text = "已载入图纸“%s”（第 %d 代）到草稿；未应用" % [r["name"], r["gen"]]
	notice = "草稿：" + bp_msg.text
	_rebuild()


## Saves the draft as the current blueprint's next generation, or as a new blueprint. A failure keeps
## the draft and its unsaved mark; only blueprint files are written either way.
func _on_save(as_new: bool) -> void:
	if not can_edit():
		return
	var r: Dictionary = bp.save(fid, null if as_new else bp_id, name_edit.text, items)
	if r["ok"]:
		dirty = false
		bp_id = r["id"]
		name_edit.text = r["name"]
		bp_msg.text = "图纸已保存：“%s”（第 %d 代）；游戏未改变" % [r["name"], r["gen"]]
		if r["cleanup_warning"] != "":
			bp_msg.text += "；" + r["cleanup_warning"]
	else:
		var err: String = r["error"]
		bp_msg.text = (err if err.begins_with("图纸未保存") else "图纸未保存：" + err) + "；草稿保留"
	_reload_list()
	_refresh_side()


func _on_delete() -> void:
	var e := _picked()
	if not can_edit() or not (e.get("kind", "") in ["valid", "invalid"]):
		return
	_ask_id = e["id"]
	ask.open("delete", "删除图纸", PackedStringArray([
		"删除“%s”？删除后不能恢复。" % (e["name"] if e["name"] != "" else e["id"].substr(0, 8)),
		"只删除图纸文件，不改变游戏和草稿。"]), "删除图纸")


func _on_ask(tag: String) -> void:
	ask.close()
	if not can_edit():
		return
	match tag:
		"load":
			_load(_ask_id)
		"delete":
			var r: Dictionary = bp.delete(fid, _ask_id)
			if r["ok"]:
				if bp_id == _ask_id:
					bp_id = null
				bp_msg.text = "图纸已删除" + ("；" + r["cleanup_warning"] if r["cleanup_warning"] != "" else "")
			else:
				bp_msg.text = "未删除：" + r["error"]
			_reload_list()
			_refresh_side()


# ---------------------------------------------------------------- MapInput host (draft only)


func h_cell_at(p: Vector2) -> Vector2i:
	return dview.hit_cell(p)


func h_cell_raw(p: Vector2) -> Vector2i:
	return dview.basis.cell_raw(p)


func h_occupant(c: Vector2i) -> int:
	return dview.occ_at(c)


func h_select(id: int) -> void:
	sel = id
	dview.selected = id
	_refresh_side()


func h_device(id: int) -> Dictionary:
	return World.device(dw, id)


func h_selected() -> int:
	return sel


func h_can_edit() -> bool:
	return can_edit()


func h_preview(p: Dictionary) -> void:
	preview = p
	preview_reasons = []
	if not p.is_empty():
		var it := {"kind": p["kind"], "x": p["x"], "y": p["y"], "rot": p["rot"]}
		if p["self_id"] == 0:
			preview_reasons = _reasons(-1, it)
		else:
			var f: Dictionary = p["from"]
			if not (f["x"] == p["x"] and f["y"] == p["y"] and f["rot"] == p["rot"]):
				preview_reasons = _reasons(p["self_id"] - 1, it)
	dview.set_preview(p, preview_reasons.is_empty())
	_refresh_side()


func h_build(kind: String, a: Vector2i, rot: int) -> void:
	if not can_edit():
		return
	var it := {"kind": kind, "x": a.x, "y": a.y, "rot": rot}
	var why := _reasons(-1, it)
	if not why.is_empty():
		notice = "草稿：不能放置 %s：%s" % [kind, Reasons.join(cat, why)]
		_refresh_side()
		return
	items.append(it)
	dirty = true
	notice = "草稿：已放置 %s 于 %s r%d（未应用）" % [kind, GridBasis.coord(a.x, a.y), rot]
	_rebuild()


func h_move(d: Dictionary, a: Vector2i, rot: int) -> Dictionary:
	if not can_edit():
		return {"ok": false, "reasons": [{"code": STATE_CODE.get(m.session.state, "READ_ONLY"), "arg": null}]}
	var it := {"kind": d["kind"], "x": a.x, "y": a.y, "rot": rot}
	var why := _reasons(d["id"] - 1, it)
	if not why.is_empty():
		return {"ok": false, "reasons": why}
	items[d["id"] - 1] = it
	dirty = true
	notice = "草稿：已移动 %s 到 %s r%d（未应用）" % [d["kind"], GridBasis.coord(a.x, a.y), rot]
	_rebuild()
	return {"ok": true, "reasons": []}


func h_rejected(reasons: Array) -> void:
	notice = "草稿：未移动，留在原位：" + Reasons.join(cat, reasons)
	_refresh_side()


func h_notice(t: String) -> void:
	notice = "草稿：" + t
	_refresh_side()


func h_pan(d: Vector2) -> void:
	dview.pan_by(d)


func h_zoom(p: Vector2, dir: int) -> bool:
	return dview.zoom_step(p, dir)


func h_build_start_anchor() -> Vector2i:
	if dview.hover != GridBasis.NONE:
		return dview.hover
	var mr: Rect2i = dview.map_rect()
	var c: Vector2i = dview.basis.cell_raw(Vector2(mr.get_center()))
	return Vector2i(clampi(c.x, 0, dview.basis.w - 1), clampi(c.y, 0, dview.basis.h - 1))


func h_build_ended() -> void:
	_refresh_side()
