extends Control
## Expansion purchase confirmation (FT-03 checklist §4.2; minimal version). Modal overlay that
## shows the five required items: new outline (every separate part, so the E2 one-cell fragment is
## visible), cell count, cost, every missing prerequisite, and the coins left after purchase.
## Confirm is disabled while any reason is listed; nothing is charged by opening or cancelling.

signal confirmed(eid: String)
signal closed
## R3 S3 (EXP-01): 前往研究 — the host opens the 研究 page on that technology.
signal research_requested(tech: String)

const GridBasis = preload("res://src/formal/ui/grid_basis.gd")
## R9b (A2-P2-01, R9d2 addendum §2): the shared pre-purchase note (EXP-01/02/04).
const EXP_NOTE := "购买并保存成功后，仅清除本次扩建范围内的可移除障碍，永久地形保留。"
const FieldView = preload("res://src/formal/ui/field_view.gd")
const Reasons = preload("res://src/formal/ui/reasons.gd")
const World = preload("res://src/formal/model/world.gd")
const Dec = preload("res://src/formal/model/dec.gd")
const R3 = preload("res://src/formal/ui/r3_style.gd")
const UIArt = preload("res://src/formal/ui/ui_art.gd")
const IncomeSummary = preload("res://src/formal/ui/income_summary.gd")

var eid := ""
var title: Label
var outline_view: Control
var info: Label
var problems: Label
var ok_btn: Button
var cancel_btn: Button
var ui_scale := 1.0
var box: PanelContainer
var icon: TextureRect
var esc_hint: Label
var caption: Label
var table: GridContainer
var rows := {}
var cost_icon: TextureRect
var note: Label
var research_btn: Button
var _missing_tech := ""
## Last state, for tests: "ready" / "tech" / "coins" / "prereq".
var state := ""
var _cat = null
var _fid := ""
var _parts: Array = []


## R9g-2 (R9d4 §5): modal [x, y, w, h] (border included), head / foot heights and the two equal column widths
## (24 apart, padding 24) per window class and UI percent; the preview keeps the production canvas ratio.
const EXP_SIZES := {
	"1280": {100: [120, 80, 1040, 560, 64, 68, 484], 125: [80, 40, 1120, 640, 72, 76, 524], 150: [40, 24, 1200, 672, 80, 84, 564]},
	"1920": {100: [340, 180, 1240, 720, 64, 68, 584], 125: [280, 140, 1360, 800, 72, 76, 644], 150: [220, 100, 1480, 880, 80, 84, 704]},
}
## R9g14b9 (EXP-d2, decisions/2026-11-08 §13.2): secondary text (caption under the preview, the footnote, Esc 返回) per
## window class at 100 / 125 / 150 — 1920 one step up (body − 2), 1280 unchanged. This dialog only.
const EXP_SMALL_FS := {"1280": [12, 14, 16], "1920": [14, 16, 18]}
## R9g14b9 (EXP-j, §13.5): table labels in the body text colour, weight 400 (values stay C_TEXT Medium).
const TABLE_LABEL := Color("#deeaed")
## The red of the reason lines (unchanged; R9g14b9 EXP-k keeps it).
const REASON_RED := Color("#ff8a7a")
const LayoutSpec = preload("res://src/formal/ui/layout_spec.gd")
const GradBox = preload("res://src/formal/ui/grad_box.gd")
var art_theme := "day"
var preview: Control
var preview_box: Control
var pack_overlay: Control
var status_line: Label
var head_box: HBoxContainer
var foot_box: HBoxContainer
var cols: Array = []
var table_rows: Array = []
var _world: Dictionary = {}
## FT-03 §4.2: the five items of the dialog (each is shown: caption / money lines / table / status).
var items := PackedStringArray()


## The target land pack over the preview: gold 2 px outline, fill alpha 0.08 (R9d4 §5), from the real zone cells.
class PackOverlay extends Control:
	var view = null
	var parts: Array = []

	func _draw() -> void:
		if view == null or view.basis == null:
			return
		var gold := Color("#EDBA70")
		for p in parts:
			var inset := {}
			for c in p["cells"]:
				inset[c] = true
			for c in p["cells"]:
				var r := Rect2(view.basis.cell_rect(c.x, c.y))
				draw_rect(r, Color(gold, 0.08))
				if not inset.has(c + Vector2i.UP):
					draw_line(r.position, Vector2(r.end.x, r.position.y), gold, 2.0 / view.scale.x)
				if not inset.has(c + Vector2i.DOWN):
					draw_line(Vector2(r.position.x, r.end.y), r.end, gold, 2.0 / view.scale.x)
				if not inset.has(c + Vector2i.LEFT):
					draw_line(r.position, Vector2(r.position.x, r.end.y), gold, 2.0 / view.scale.x)
				if not inset.has(c + Vector2i.RIGHT):
					draw_line(Vector2(r.end.x, r.position.y), r.end, gold, 2.0 / view.scale.x)


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	var dim := ColorRect.new()
	dim.color = Color("#030C12B8")  # R9d4 §5 mask
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)
	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(cc)
	box = PanelContainer.new()
	box.name = "Box"
	cc.add_child(box)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	box.add_child(v)
	# Head: icon, title (left 24) | Esc 返回 (right 24); a 1 px rule; body (two columns); rule; footer.
	head_box = HBoxContainer.new()
	head_box.name = "Head"
	head_box.add_theme_constant_override("separation", 12)
	v.add_child(head_box)
	head_box.add_child(_pad(12))
	icon = TextureRect.new()
	icon.name = "Icon"
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head_box.add_child(icon)
	title = Label.new()
	title.name = "Title"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	head_box.add_child(title)
	esc_hint = Label.new()
	esc_hint.name = "EscHint"
	esc_hint.text = "Esc 返回"
	esc_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	head_box.add_child(esc_hint)
	head_box.add_child(_pad(12))
	v.add_child(_rule())
	var bm := MarginContainer.new()
	bm.name = "BodyMargin"
	bm.size_flags_vertical = Control.SIZE_EXPAND_FILL
	for side in ["left", "right", "top", "bottom"]:
		bm.add_theme_constant_override("margin_" + side, 24)
	v.add_child(bm)
	var body := HBoxContainer.new()
	body.name = "Body"
	body.add_theme_constant_override("separation", 24)
	bm.add_child(body)
	var left := VBoxContainer.new()
	left.name = "Left"
	left.add_theme_constant_override("separation", 8)
	body.add_child(left)
	preview_box = Control.new()
	preview_box.name = "Preview"
	preview_box.clip_contents = true
	preview_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	left.add_child(preview_box)
	preview = FieldView.new()
	preview.name = "PreviewMap"
	preview.coords = "never"
	preview_box.add_child(preview)
	pack_overlay = PackOverlay.new()
	pack_overlay.name = "PackOutline"
	pack_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	preview_box.add_child(pack_overlay)
	outline_view = pack_overlay
	caption = Label.new()
	caption.name = "Caption"
	caption.resized.connect(_caption_frames)
	caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	left.add_child(caption)
	var right := VBoxContainer.new()
	right.name = "Right"
	right.add_theme_constant_override("separation", 0)
	body.add_child(right)
	cols = [left, right]
	status_line = Label.new()
	status_line.name = "Status"
	status_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	right.add_child(status_line)
	info = preload("res://src/formal/ui/money_label.gd").new()
	info.name = "Info"
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	right.add_child(info)
	# R9g14b9 (EXP-k, decisions/2026-11-08 §13.5): the red reason lines draw "还差 N 金币" as coin icon + N, in this dialog
	# only — the text (Reasons.text, also used by formal_main / layout_dialog) is unchanged; same MoneyLabel follow /
	# body-face drawing as the selection panel's red reasons (selection_panel.gd problems), same red #ff8a7a.
	problems = preload("res://src/formal/ui/money_label.gd").new()
	problems.set("follow_label", true)
	problems.set("body_text", true)
	problems.name = "Problems"
	problems.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	problems.add_theme_color_override("font_color", REASON_RED)
	right.add_child(problems)
	right.add_child(_gap(12))
	table = GridContainer.new()
	table.name = "Table"
	table.columns = 1
	table.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	table.add_theme_constant_override("v_separation", 0)
	right.add_child(table)
	for k in ["pack", "cells", "cost", "tech"]:
		var row := HBoxContainer.new()
		row.name = "Row_" + k
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_theme_constant_override("separation", 8)
		table.add_child(row)
		var cap := Label.new()
		cap.name = "Cap_" + k
		cap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cap.size_flags_stretch_ratio = 0.4
		cap.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row.add_child(cap)
		var val := HBoxContainer.new()
		val.name = "Val_" + k
		val.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		val.size_flags_stretch_ratio = 0.6
		val.alignment = BoxContainer.ALIGNMENT_END
		val.add_theme_constant_override("separation", 4)
		row.add_child(val)
		if k == "cost":
			cost_icon = TextureRect.new()
			cost_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			cost_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			cost_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			val.add_child(cost_icon)
		var vl := Label.new()
		vl.autowrap_mode = TextServer.AUTOWRAP_OFF
		vl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		vl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		val.add_child(vl)  # the coin icon sits 4 px before its number (value group right-aligned)
		rows[k] = [cap, vl]
		table_rows.append(row)
		if k != "tech":
			table.add_child(_rule())  # 1 px #344D58 between rows
	right.add_child(_gap(12))
	note = Label.new()
	note.name = "Note"
	# R9b (A2-P2-01, R9d2 addendum §2): no fog (TERRAIN-FOG not adopted); the purchase clears removable obstacles.
	note.text = EXP_NOTE
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	right.add_child(note)
	v.add_child(_rule())
	foot_box = HBoxContainer.new()
	foot_box.name = "Footer"
	foot_box.alignment = BoxContainer.ALIGNMENT_END
	foot_box.add_theme_constant_override("separation", 8)
	v.add_child(foot_box)
	cancel_btn = Button.new()
	cancel_btn.name = "Cancel"
	cancel_btn.text = "取消"
	cancel_btn.pressed.connect(close)
	foot_box.add_child(cancel_btn)
	research_btn = Button.new()
	research_btn.name = "GoResearch"
	research_btn.text = "前往研究"
	research_btn.visible = false
	research_btn.pressed.connect(func():
		var t := _missing_tech
		close()
		research_requested.emit(t))
	foot_box.add_child(research_btn)
	ok_btn = preload("res://src/formal/ui/price_button.gd").new()
	ok_btn.name = "Confirm"
	ok_btn.text = "确认购买"
	ok_btn.pressed.connect(func(): confirmed.emit(eid))
	foot_box.add_child(ok_btn)
	foot_box.add_child(_pad(16))


static func _pad(w: int) -> Control:
	var c := Control.new()
	c.custom_minimum_size.x = w
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c


static func _gap(h: int) -> Control:
	var c := Control.new()
	c.custom_minimum_size.y = h
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c


static func _rule() -> ColorRect:
	var r := ColorRect.new()
	r.color = Color("#344D58")
	r.custom_minimum_size.y = 1
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


## UI percent (100 / 125 / 150) and window class of the current view.
func _combo() -> Array:
	var pct: int = LayoutSpec.pct_of(ui_scale)
	var cls := "1920" if get_viewport_rect().size.x >= 1600 else "1280"
	return [cls, pct]


func _skin() -> void:
	var cp := _combo()
	var g: Array = EXP_SIZES[cp[0]][cp[1]]
	var i: int = [100, 125, 150].find(cp[1])
	var body_fs: int = ([16, 18, 20] if cp[0] == "1920" else [14, 16, 18])[i]
	var small_fs: int = EXP_SMALL_FS[cp[0]][i]
	var title_fs: int = [18, 22, 24][i]
	var line_h: int = [24, 26, 28][i]
	var row_h: int = [36, 40, 44][i]
	var btn_h: int = [36, 44, 48][i]
	# surface.modal (R9d4 §4): #1B2C36 -> #101F29, 1 px #526772, r12 with the specified 0,24 / 70 shadow.
	var mb = GradBox.new()
	mb.bg_color = Color("#1B2C36"); mb.bg_bottom = Color("#101F29"); mb.border_color = Color("#526772")
	mb.border = 1; mb.radius = 12; mb.modal_shadow = true
	box.add_theme_stylebox_override("panel", mb)
	box.custom_minimum_size = Vector2(g[2], g[3])
	head_box.custom_minimum_size.y = g[4] - 1
	foot_box.custom_minimum_size.y = g[5] - 1
	for c in cols:
		c.custom_minimum_size.x = g[6]
	var aspect := 0.6
	if _cat != null and _fid != "":
		var f: Dictionary = _cat.fields[_fid]
		aspect = float((f["h"] + 4) * 75) / float((f["w"] + 4) * 100)
	preview_box.custom_minimum_size = Vector2(g[6], ceili(g[6] * aspect))
	icon.texture = UIArt.texture("icon-help", 1.0)
	icon.custom_minimum_size = Vector2.ONE * [28, 32, 36][i]
	title.add_theme_font_override("font", R3.bold(get_theme_default_font()))
	title.add_theme_font_size_override("font_size", title_fs)
	title.add_theme_color_override("font_color", R3.C_TEXT)
	R3.muted(esc_hint, 1.0, small_fs)
	R3.muted(caption, 1.0, small_fs)
	caption.custom_minimum_size.y = 2 * line_h
	# Two explicit line frames: glyph baselines are line_h apart and each is centred in its frame.
	caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_caption_frames()
	status_line.add_theme_font_override("font", R3.bold(get_theme_default_font()))
	status_line.add_theme_font_size_override("font_size", body_fs + 2)
	status_line.add_theme_color_override("font_color", R3.C_TEXT)
	status_line.custom_minimum_size.y = [28, 30, 32][i]
	for l in [info, problems]:
		l.add_theme_font_size_override("font_size", body_fs)
	info.add_theme_color_override("font_color", R3.C_TEXT)
	info.custom_minimum_size.y = 2 * line_h
	for k in rows:
		rows[k][0].add_theme_font_size_override("font_size", body_fs)
		rows[k][0].add_theme_font_override("font", R3.regular())
		rows[k][0].add_theme_color_override("font_color", TABLE_LABEL)
		rows[k][1].add_theme_font_size_override("font_size", body_fs)
		rows[k][1].add_theme_font_override("font", R3.bold(get_theme_default_font()))
		rows[k][1].add_theme_color_override("font_color", R3.C_TEXT)
	for r in table_rows:
		r.custom_minimum_size.y = row_h
	cost_icon.texture = UIArt.texture("icon-coins", 1.0)
	cost_icon.custom_minimum_size = Vector2.ONE * [16, 18, 20][i]
	R3.muted(note, 1.0, small_fs)
	for b in [cancel_btn, research_btn, ok_btn]:
		b.add_theme_font_size_override("font_size", body_fs)
		b.custom_minimum_size.y = btn_h
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	cancel_btn.custom_minimum_size.x = [96, 112, 128][i]
	research_btn.custom_minimum_size.x = [144, 160, 176][i]
	ok_btn.custom_minimum_size.x = [240, 264, 288][i]
	R3.button(cancel_btn, 1.0)
	R3.primary(ok_btn, 1.0)
	ok_btn.coin_size = [16, 18, 20][i]
	ok_btn.sync_foreground()
	_skin_research()


## 前往研究 is the gold primary when only the technology is missing (EXP-01); with a real coin shortfall too it is
## a normal button beside the dark-gold disabled 确认购买 (EXP-04 double).
func _skin_research() -> void:
	var i: int = [100, 125, 150].find(_combo()[1])
	research_btn.custom_minimum_size.x = ([240, 264, 288] if state == "tech" and not ok_btn.visible else [144, 160, 176])[i]
	if state == "tech" and not ok_btn.visible:
		R3.primary(research_btn, 1.0)
	else:
		R3.button(research_btn, 1.0)


## Places the production terrain of the preview: the whole padded canvas at the largest zoom that fits the box.
func _fit_preview() -> void:
	if preview.basis == null or _cat == null:
		return
	var f: Dictionary = _cat.fields[_fid]
	var w: float = preview_box.custom_minimum_size.x
	# Render at a coherent 100% grid, then uniformly scale the entire production view.
	# Integer cell rounding no longer leaves strips at the right/bottom of the preview.
	preview.basis.zi = 1
	var cs: Vector2i = preview.basis.cell_size()
	var canvas := Vector2((f["w"] + 4) * cs.x, (f["h"] + 4) * cs.y)
	preview.size = canvas
	preview.scale = Vector2.ONE * maxf(w / canvas.x, preview_box.custom_minimum_size.y / canvas.y)
	preview.position = (preview_box.custom_minimum_size - canvas * preview.scale) * 0.5
	pack_overlay.size = canvas
	pack_overlay.scale = preview.scale
	pack_overlay.position = preview.position
	preview.basis.origin = Vector2i(2 * cs.x, 2 * cs.y)
	preview.set("_placed", true)
	preview.set("_user_view", true)
	preview.queue_redraw()
	pack_overlay.queue_redraw()


## Parts of expansion e (connected pieces of its zone), largest first.
static func parts_of(cat, fid: String, e: String) -> Array:
	var out: Array = []
	for comp in FieldView.zone_components(cat, fid):
		if comp["eid"] == e:
			out.append(comp)
	out.sort_custom(func(a, b): return a["cells"].size() > b["cells"].size())
	return out


static func _span(cells: Array) -> String:
	if cells.size() == 1:
		return GridBasis.coord(cells[0].x, cells[0].y)
	var lo: Vector2i = cells[0]
	var hi: Vector2i = cells[0]
	for c in cells:
		lo = Vector2i(mini(lo.x, c.x), mini(lo.y, c.y))
		hi = Vector2i(maxi(hi.x, c.x), maxi(hi.y, c.y))
	return "%s–%s 范围内" % [GridBasis.coord(lo.x, lo.y), GridBasis.coord(hi.x, hi.y)]


func open(cat, world: Dictionary, fid: String, e: String, reasons: Array) -> void:
	_cat = cat
	_fid = fid
	eid = e
	_parts = parts_of(cat, fid, e)
	_world = world
	# R9g-2 (R9d4 §5): the real production terrain + devices + bought state of this field, whole canvas.
	preview.setup(cat, fid)
	preview.set_world(world)
	preview.set_art_theme(art_theme)
	preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	preview.focus_mode = Control.FOCUS_NONE
	pack_overlay.view = preview
	pack_overlay.parts = _parts
	_skin()
	set_world(world, reasons)
	visible = true
	_fit_preview()
	_caption_frames.call_deferred()
	cancel_btn.grab_focus()


## Re-evaluate against the current world (after a refused confirm, or a world change).
func set_world(world: Dictionary, reasons: Array) -> void:
	var n := 0
	var pieces: PackedStringArray = []
	for p in _parts:
		n += p["cells"].size()
		pieces.append("%d 格（%s）" % [p["cells"].size(), _span(p["cells"])])
	var cost: int = _cat.expansions[eid]["cost_C"]
	var have: int = Dec.coins_floor_C(World.coins_uC(world))
	var short := eid.get_slice("-", 1)
	var lines: PackedStringArray = []
	# FT-03 §4.2 keeps its five items (outline, cells, cost, prerequisites, coins after); R3 S3: 金币, no C.
	var outline := "新增轮廓：共 %d 块，" % _parts.size() + " + ".join(pieces)
	if _parts.size() > 1:
		var small: Array = _parts[_parts.size() - 1]["cells"]
		outline += "；含 %d 格分离地块 %s" % [small.size(), _span(small)]
	lines.append(outline)
	lines.append("新增可建格：%d 格" % n)
	var unit := " = %d 格 × %d 金币" % [n, cost / n] if n > 0 and cost % n == 0 else ""
	lines.append("费用：%s 金币%s" % [IncomeSummary.coins_int(cost), unit])
	var pre: PackedStringArray = []
	_missing_tech = ""
	var coins_short := false
	for r in reasons:
		if r["code"] == "COINS_SHORT":
			coins_short = true
		else:
			pre.append(Reasons.text(_cat, r))
		if r["code"] == "TECH_MISSING":
			_missing_tech = _cat.expansions[eid]["tech"]
	lines.append("前置条件：" + ("全部满足" if pre.is_empty() else "缺 %d 项（见下）" % pre.size()))
	lines.append("当前金币 %s → 购买后 %s" % [IncomeSummary.coins_int(have), IncomeSummary.coins_int(have - cost)] if have >= cost \
		else "当前金币 %s，还差 %s；未执行购买，土地保持未购" % [IncomeSummary.coins_int(have), IncomeSummary.coins_int(cost - have)])
	# R9d4 §5: the right column shows the status, two money lines (cost / balance), then the table; the outline
	# pieces go to the preview caption (field / range / real new cells).
	info.text = "\n".join([lines[2], lines[4]])
	items = lines  # FT-03 §4.2 five items: outline (caption), cells (table / caption), cost, prerequisites, coins after
	state = "ready" if reasons.is_empty() else ("tech" if _missing_tech != "" else ("coins" if coins_short and pre.is_empty() else "prereq"))
	title.text = "扩建 %s · %s" % [short, {"ready": "购买确认", "tech": "科技锁定", "coins": "资金不足", "prereq": "前置未满足"}[state]]
	caption.text = "%s %s · 扩建 %s · 新增 %d 格（金色轮廓）\n%s" % [_fid, _cat.fields[_fid]["name"], short, n, lines[0]]
	_caption_frames.call_deferred()
	status_line.text = {"ready": "可购买 · 前置条件全部满足", "tech": "科技未研究，暂不能购买", "coins": "金币不足，暂不能购买",
		"prereq": "前置条件未满足，暂不能购买"}[state]
	if state == "tech" and coins_short:
		status_line.text = "科技未研究，且金币不足"
	var tech: String = _cat.expansions[eid]["tech"]
	var researched: bool = tech in world["researched"]
	var tech_name: String = _cat.nodes[tech]["name"] if _cat.nodes.has(tech) else ""
	for pair in [["pack", "土地包", short], ["cells", "新增格数", "%d 格" % n], ["cost", "总价", IncomeSummary.coins_int(cost)],
			["tech", "科技条件", ("已研究（%s）" % tech_name) if researched else ("未研究（%s）" % tech_name)]]:
		rows[pair[0]][0].text = pair[1]
		rows[pair[0]][1].text = pair[2]
	var bad: PackedStringArray = []
	for r in reasons:
		bad.append("· " + Reasons.text(_cat, r))
	problems.text = "无法购买：\n" + "\n".join(bad) if not bad.is_empty() else ""
	problems.visible = not bad.is_empty()
	ok_btn.disabled = not reasons.is_empty()
	ok_btn.text = ("确认购买 · " + IncomeSummary.coins_int(cost)) if reasons.is_empty() else "确认购买"
	# R9d4 §5: EXP-01 (only the technology) = 返回 + gold 前往研究, no third disabled button; with coins short too
	# = 返回 + normal 前往研究 + dark-gold disabled 确认购买; coins only = 返回 + disabled 确认购买.
	ok_btn.visible = not (state == "tech" and not coins_short)
	ok_btn.set_price("")
	if reasons.is_empty():
		ok_btn.set_price(IncomeSummary.coins_int(cost))
	cancel_btn.text = "取消" if reasons.is_empty() else "返回"
	research_btn.visible = _missing_tech != ""
	if box != null and research_btn.get_theme_stylebox("normal") != null:
		_skin_research()


## Label shapes fallback glyphs with a different ascent/descent from Font.get_height.
## Use the actual shaped line height so each caption frame is exactly 24/26/28px.
func _caption_frames() -> void:
	var line_h: int = [24, 26, 28][[100, 125, 150].find(_combo()[1])]
	var spacing := line_h - maxi(caption.get_line_height(0), caption.get_line_height(1))
	if caption.get_theme_constant("line_spacing") != spacing:
		caption.add_theme_constant_override("line_spacing", spacing)


func close() -> void:
	if visible:
		visible = false
		closed.emit()
