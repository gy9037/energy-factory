extends PanelContainer
## UI-IMPL-R3 S1: the "供电路径" card. Six Chinese function nodes in a snake (发电 → 升压 → 输电 ↓
## 降压 → 配电 → 接入, the second row read right to left) with continuous arrows between them. Each node
## shows a coloured state with text (never colour alone) and a hover tooltip:
##   bad  (red)    缺少: no device of the stage in this field; 停机: generators exist but none is generating
##   warn (orange) 风险: some generator of the stage is not generating or is over-heated / being repaired
##   ok   (green)  正常
## Read only from the published world (MapOverlay.chain_stage / FieldView status rules); nothing here
## writes, simulates or uses mockup values.

const World = preload("res://src/formal/model/world.gd")
const MapOverlay = preload("res://src/formal/ui/map_overlay.gd")
const FieldView = preload("res://src/formal/ui/field_view.gd")
const R3 = preload("res://src/formal/ui/r3_style.gd")

## Node names in chain order (MapOverlay stage 0..5; stage 5 = customer / research "接入").
const NAMES := ["发电", "升压", "输电", "降压", "配电", "接入"]
## What each stage needs, for the tooltip and the missing text.
const NEEDS := ["发电机", "升压站", "输电塔", "降压站", "配电站", "供电接入站或研究室"]
const STATE_TEXT := {"ok": "✓ 正常", "warn": "! 风险", "bad_missing": "! 缺少", "bad_halt": "! 停机"}
## R9g (R9d §1.2, A3a P1-03): the LAY-01 draft judges structure only — 齐全 / 缺少 / 风险, not a health claim.
const DRAFT_TEXT := {"ok": "齐全", "warn": "风险", "bad_missing": "缺少", "bad_halt": "风险"}
var draft_words := false

var title: Label
var grid: Control
var nodes: Array = []  # PanelContainer per stage
var node_names: Array = []
var node_states: Array = []
var ui_scale := 1.0
var night := false
## Last model, for tests: [{name, state: ok|warn|bad, reason: missing|halt|risk|"", text, tip, count}].
var model: Array = []


func _init() -> void:
	name = "SupplyPath"
	var v := VBoxContainer.new()
	v.name = "V"
	add_child(v)
	title = Label.new()
	title.name = "Title"
	title.text = "供电路径"
	v.add_child(title)
	grid = Control.new()
	grid.name = "Path"
	grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_child(grid)
	grid.resized.connect(_place)
	grid.draw.connect(_draw_arrows)
	for i in 6:
		var p := PanelContainer.new()
		p.name = "Node_%d" % i
		p.mouse_filter = Control.MOUSE_FILTER_STOP
		var nv := VBoxContainer.new()
		nv.add_theme_constant_override("separation", 0)
		nv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p.add_child(nv)
		var a := Label.new()
		a.name = "Name"
		a.text = NAMES[i]
		a.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		a.mouse_filter = Control.MOUSE_FILTER_IGNORE
		nv.add_child(a)
		var b := Label.new()
		b.name = "State"
		b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		nv.add_child(b)
		grid.add_child(p)
		nodes.append(p)
		node_names.append(a)
		node_states.append(b)


## Stage states of field fid from the world.
static func states(cat, eco, w: Dictionary, fid: String) -> Array:
	var fr := World.field_rec(w, fid)
	var per: Array = [[], [], [], [], [], []]
	for d in w["devices"]:
		if d["field"] == fid:
			var s := MapOverlay.chain_stage(cat, eco, d["kind"])
			if s >= 0:
				per[s].append(d)
	var out: Array = []
	for i in 6:
		var ds: Array = per[i]
		var st := "ok"
		var reason := ""
		var tip := "%s：本场 %d 台%s，正常" % [NAMES[i], ds.size(), NEEDS[i]]
		if ds.is_empty():
			st = "bad"
			reason = "missing"
			tip = "%s：本场没有%s，供电路径在此中断，无法售电" % [NAMES[i], NEEDS[i]]
		elif i == 0:
			var running := 0
			var issues: PackedStringArray = []
			for d in ds:
				if FieldView.generating(d, fr):
					running += 1
				var ms: Array = FieldView.status_modes_with_cat(cat, d)
				if not ms.is_empty():
					var extra := "（剩 %d%%）" % FieldView.life_pct(cat, d) if ms[0] == "low-life" else ""
					issues.append("#%d %s%s" % [d["id"], FieldView.modes_text(ms), extra])
			if fr["paused"]:
				issues.append("本场发电已暂停")
			if running == 0:
				st = "bad"
				reason = "halt"
				tip = "发电：%d 台发电机都没有在发电（%s）" % [ds.size(), "；".join(issues) if not issues.is_empty() else "待机"]
			elif not issues.is_empty():
				st = "warn"
				reason = "risk"
				tip = "发电：%d／%d 台在发电；风险：%s" % [running, ds.size(), "；".join(issues)]
			else:
				tip = "发电：%d 台发电机都在发电" % ds.size()
		var key := st if st != "bad" else "bad_" + reason
		out.append({"name": NAMES[i], "state": st, "reason": reason, "text": STATE_TEXT[key], "tip": tip, "count": ds.size()})
	return out


## Short summary for the status bar: "供电链完整" / "缺少输电塔" / "缺少 3 个环节" / "等待建造" (nothing
## built) / "发电停机" / "发电有风险". The node tooltips carry the details.
static func summary(m: Array) -> Dictionary:
	var miss: PackedStringArray = []
	for i in m.size():
		if m[i]["reason"] == "missing":
			miss.append(NEEDS[i])
	if miss.size() == m.size():
		return {"text": "等待建造", "tone": "idle"}
	if miss.size() > 2:
		return {"text": "缺少 %d 个环节" % miss.size(), "tone": "bad"}
	if not miss.is_empty():
		return {"text": "缺少" + "、".join(miss), "tone": "bad"}
	for e in m:
		if e["reason"] == "halt":
			return {"text": e["name"] + "停机", "tone": "bad"}
	for e in m:
		if e["state"] == "warn":
			return {"text": e["name"] + "有风险", "tone": "warn"}
	return {"text": "供电链完整", "tone": "ok"}


static func _state_key(e: Dictionary) -> String:
	if e["state"] == "bad":
		return "bad_missing" if e["reason"] == "missing" else "bad_halt"
	return String(e["state"])


func refresh(cat, eco, w: Dictionary, fid: String) -> void:
	if cat == null or w.is_empty():
		return
	model = states(cat, eco, w, fid)
	for i in 6:
		var e: Dictionary = model[i]
		node_states[i].text = e["text"] if not draft_words else DRAFT_TEXT.get(_state_key(e), e["text"])
		nodes[i].tooltip_text = e["tip"]
	_skin()
	grid.queue_redraw()


## R9b (R9d §1): compact = the LAY-01 draft card (title 28, two node rows of 52, row gap 8, arrow slots 12,
## padding 8 / 6 → 152 px; explicit R9d4 name/state roles on a tighter line box). Main overview unchanged.
var compact := false
## R9g-2 (R9d4 §1.2): 1280 at UI 125 / 150 (0 = off): the 176 card — padding 8, title y8 / h28, node rows y40 and
## y108 (56 high: name 28 + state 28), vertical arrow slot 12, names 18 / 20 / 600, states 14 / 16.
var hz := 0
## R9b: true while the compact card had to tighten (measured rows above the §1 envelope).
var over := false


func set_skin(s: float, is_night: bool) -> void:
	ui_scale = s
	night = is_night
	R3.card(self, s, night)
	R3.heading(title, s)
	if hz > 0 and not compact:
		var hb: StyleBox = get_theme_stylebox("panel").duplicate()
		for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
			hb.set_content_margin(side, 8)
		add_theme_stylebox_override("panel", hb)
		get_child(0).add_theme_constant_override("separation", 4)
		title.add_theme_font_size_override("font_size", 18 if hz == 125 else 20)
		title.add_theme_font_override("font", R3.bold(get_theme_default_font()))
		title.custom_minimum_size = Vector2(0, 28)
		title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if compact:
		get_child(0).add_theme_constant_override("separation", 0)
		var cb := R3.flat(R3.C_CARD, R3.C_CARD_EDGE, s, 8, Vector4(8, 5, 8, 5))
		cb.set_border_width_all(1)
		cb.content_margin_left = 8
		cb.content_margin_right = 8
		cb.content_margin_top = 6
		cb.content_margin_bottom = 6
		add_theme_stylebox_override("panel", cb)
		title.add_theme_font_size_override("font_size", (20 if s >= 1.4 else (18 if s >= 1.2 else 14)))
		title.add_theme_font_override("font", _tight(R3.bold(get_theme_default_font()), 20 if s >= 1.4 else (18 if s >= 1.2 else 14)))
		title.custom_minimum_size = Vector2(0, 28)
	_skin()
	_place()


static func _tight(f: Font, fs := 13) -> Font:
	var fv := FontVariation.new()
	fv.base_font = f
	fv.spacing_top = -roundi(fs * 0.2)
	fv.spacing_bottom = -roundi(fs * 0.2)
	return fv


func _skin() -> void:
	for i in 6:
		var st: String = model[i]["state"] if model.size() == 6 else "ok"
		var tb := R3.tone_box(st, ui_scale, night)
		if compact:
			tb.content_margin_top = 0
			tb.content_margin_bottom = 0
			tb.set_border_width_all(1)
			node_names[i].add_theme_font_override("font", _tight(get_theme_default_font(), roundi(13 * ui_scale)))
			node_states[i].add_theme_font_override("font", _tight(get_theme_default_font(), roundi(12 * ui_scale)))
		nodes[i].add_theme_stylebox_override("panel", tb)
		node_names[i].add_theme_font_size_override("font_size", roundi((13 if compact else 12) * ui_scale))
		if not compact:  # R9g (R9d3 §1.3, A3a P2-01): path names 12 px / 600, states 11 px / 400
			node_names[i].add_theme_font_override("font", R3.bold(get_theme_default_font()))
		node_names[i].add_theme_color_override("font_color", R3.tone_text(st, true))
		node_states[i].add_theme_font_size_override("font_size", roundi((12 if compact else 11) * ui_scale))
		if hz > 0 and not compact:
			tb.content_margin_top = 0
			tb.content_margin_bottom = 0
			node_names[i].add_theme_font_size_override("font_size", 18 if hz == 125 else 20)
			node_states[i].add_theme_font_size_override("font_size", 14 if hz == 125 else 16)
			for l in [node_names[i], node_states[i]]:
				l.custom_minimum_size.y = 28
				l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		if compact:
			var nf := 20 if ui_scale >= 1.4 else (16 if ui_scale >= 1.2 else 13)
			var sf := 18 if ui_scale >= 1.4 else (15 if ui_scale >= 1.2 else 12)
			for pair in [[node_names[i], nf], [node_states[i], sf]]:
				pair[0].add_theme_font_size_override("font_size", pair[1])
				pair[0].add_theme_font_override("font", _tight(get_theme_default_font(), pair[1]))
				pair[0].custom_minimum_size.y = 26
				pair[0].vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		node_states[i].add_theme_color_override("font_color", R3.tone_text(st, false))


## Snake layout: row 0 = stages 0,1,2 left to right; row 1 = stages 5,4,3 left to right.
func _place() -> void:
	var s := ui_scale
	var gap_x := 12 if compact or hz > 0 else roundi(18 * s)
	var gap_y := 8 if compact else (12 if hz > 0 else roundi(22 * s))
	var nh := 0.0
	for n in nodes:
		nh = maxf(nh, n.get_combined_minimum_size().y)
	nh = maxf(nh, roundi(42 * s))
	if hz > 0 and not compact:
		nh = 56.0
	if compact:
		over = false
		gap_y = 8
		nh = 52.0
	var nw := floorf((grid.size.x - 2 * gap_x) / 3.0)
	if nw <= 0:
		return
	var slot := [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(2, 1), Vector2i(1, 1), Vector2i(0, 1)]
	for i in 6:
		nodes[i].position = Vector2(slot[i].x * (nw + gap_x), slot[i].y * (nh + gap_y))
		nodes[i].size = Vector2(nw, nh)
	grid.custom_minimum_size.y = 2 * nh + gap_y
	grid.queue_redraw()


## R9g14b10 (B1 rule 3, batch-12 b): whole-line units for R3.whole_lines (global [top, bottom]). A connector arrow
## belongs to the row after it: the → arrows of a row lie inside that row's height (shown / hidden with it); the ↓ arrow
## 2→3 lies in the gap between the rows, so the second row's unit starts at the first row's bottom.
func whole_line_units() -> Array:
	if nodes.size() < 6 or nodes[0].size.y <= 0.0:
		return []
	var gy: float = grid.get_global_rect().position.y
	return [[gy + nodes[0].position.y + nodes[0].size.y, gy + nodes[3].position.y + nodes[3].size.y]]


## Continuous arrows: 0→1→2 (right), 2↓3, 3→4→5 (left). The arrow out of a broken node is red.
func _draw_arrows() -> void:
	if nodes.is_empty() or nodes[0].size.x <= 0:
		return
	var s := ui_scale
	for i in 5:
		var a: Rect2 = Rect2(nodes[i].position, nodes[i].size)
		var b: Rect2 = Rect2(nodes[i + 1].position, nodes[i + 1].size)
		var p0: Vector2
		var p1: Vector2
		if i == 2:
			p0 = Vector2(a.get_center().x, a.end.y + 3 * s)
			p1 = Vector2(b.get_center().x, b.position.y - 3 * s)
		elif i < 2:
			p0 = Vector2(a.end.x + 3 * s, a.get_center().y)
			p1 = Vector2(b.position.x - 3 * s, b.get_center().y)
		else:
			p0 = Vector2(a.position.x - 3 * s, a.get_center().y)
			p1 = Vector2(b.end.x + 3 * s, b.get_center().y)
		# Energy stops at a broken node: its outgoing arrow is red.
		var st: String = model[i]["state"] if model.size() == 6 else "ok"
		var col := R3.arrow_color(st)
		grid.draw_line(p0, p1, col, maxf(1.5, 1.5 * s), true)
		var dir := (p1 - p0).normalized()
		var hs := 5.0 * s
		var side := Vector2(-dir.y, dir.x)
		grid.draw_colored_polygon(PackedVector2Array([p1, p1 - dir * hs + side * hs * 0.6, p1 - dir * hs - side * hs * 0.6]), col)
