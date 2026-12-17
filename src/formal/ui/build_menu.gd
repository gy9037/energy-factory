extends PanelContainer
## Build menu (FT-03 minimal version; FT-08 redoes the information layer). One click on a kind
## enters BUILD mode, which persists until Esc or "结束建造" (FT-01 §8.1). Only unlocked kinds get
## a button; locked kinds are listed with the technology they need. Buttons never take keyboard
## focus, so map keys (R, Esc, arrows, Space) keep working while building.
## FT-10 art v2: every one of the 22 kinds carries its 32x32 B role-symbol icon for the current art
## theme, scaled with the UI (icon_max_width = 32 * ui_scale). Text, prices and tooltips are unchanged.

const NavigationProgress = preload("res://src/formal/ui/navigation_progress.gd")
const MenuArt = preload("res://src/formal/ui/menu_art.gd")
const R3 = preload("res://src/formal/ui/r3_style.gd")
const UIArt = preload("res://src/formal/ui/ui_art.gd")
const World = preload("res://src/formal/model/world.gd")
const Dec = preload("res://src/formal/model/dec.gd")
## UI-IMPL-R3 S1c (A-02, main build column only; the layout draft keeps the one-line rows):
## heading 建造 + "22 类" (content count, always the total — D3), filters 全部 / 发电 / 散热 / 电网 (D1,
## by content role), two-line cards (round icon, name; coin price · W×H [· N格] · state), the selected
## card gold, locked kinds under 未解锁 · N with "需 <tech>" (D2), a scrolling list and an always-shown
## 结束建造（Esc）. State words: 可建造 (tech + coins + editable; the map ✓ decides the spot — D6),
## 金币不足, 只读, 需 <tech>. A building kind hidden by the filter keeps building and is named (D4).
const FILTERS := [["all", "全部", []], ["gen", "发电", ["generator"]], ["cool", "散热", ["cooler"]], ["net", "电网", ["network"]]]

signal kind_chosen(kind: String)
## R3 S3: a locked card was opened (show its conditions; nothing is built).
signal locked_chosen(kind: String)
var locked_open := ""
signal end_requested

var cat = null
var _list: VBoxContainer
var _locked: Label
var _end: Button
var list_note: Label
var _buttons := {}
var _locked_cards := {}
var _art_theme := "day"
var _ui_scale := 1.0
var _scroll: ScrollContainer
var width_budget: Dictionary = {}
## UI-LAYOUT-A: the build column width from LayoutSpec (208 / 240 * s); 0 = the old measured width.
var spec_width := 0
## Economy (for the card output line) and the researched set of the last refresh.
var eco = null
var _researched: Array = []
## R3 mode (set by the main screen before setup); the draft menu leaves it false.
var r3 := false
## UI-IMPL-R3 R5 (LAY-01): the layout draft uses the R3 two-line cards too; a draft does not pay at
## placement (the quote settles on apply), so the card state ignores coins and says so in the tooltip.
var draft := false
## R9g-2 (R9d4 §1.3): 1280 at UI 125 / 150 (0 = normal) — main build column only.
var hz := 0
var filter := "all"
var _filter_btns := {}
var _count: Label
var _hidden_note: Label
var _cards := {}
var _models := {}
var _building := ""


func set_art_theme(t: String) -> void:
	_art_theme = t
	_apply_art()


func set_ui_scale(s: float) -> void:
	_ui_scale = s
	preload("res://src/formal/ui/ui_art.gd").panel(self, "panel", s, Vector4(2, 2, 2, 2))
	if r3:
		# R9g (R9d3 §4.1): main build column padding 9 left / right, 12 top / bottom (the draft keeps 6 / 8).
		var pad := Vector4(6, 8, 6, 8) if draft else Vector4(9, 12, 9, 12)
		add_theme_stylebox_override("panel", R3.flat(Color("#141e25"), R3.C_CARD_EDGE, s, 0, pad))
	_apply_art()
	if r3 and not _cards.is_empty():
		_skin_r3()
	_update_width()


## The menu must be wide enough for the longest real row at the current font, not a fixed 250*s. The
## icon, the theme separation and 16*s of panel/button margins are added to the measured glyph width.
## This keeps every b.text unclipped at 100/125/150 without reducing the map below its 400 px floor.
func required_width() -> int:
	if spec_width > 0:
		return spec_width
	var base := roundi(250 * _ui_scale)
	# 1280x720 @100% keeps the historical 250*s width (its long-row clipping predates this slice and is
	# outside F4's 150% requirement); at 125/150 the measured width prevents the PM-flagged clipping.
	if _ui_scale <= 1.0 or cat == null:
		return base
	var font: Font = get_theme_font("font")
	var fs: int = get_theme_font_size("font_size")
	if font == null or fs <= 0:
		return base
	var tw := 0.0
	var prefix := font.get_string_size("▶ ", HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	for k in cat.kind_order:
		var kd: Dictionary = cat.kinds[k]
		var text := "%s %s %d金币·%d格" % [k, kd["name"], kd["purchase_C"], cat.cells(k, 0).size()]
		tw = maxf(tw, prefix + font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x)
	var sep := 0.0
	var icon := 0.0
	var button_lr := 0.0
	for b in _buttons.values():
		sep = maxf(sep, b.get_theme_constant("h_separation"))
		if b.icon != null: icon = maxf(icon, minf(b.icon.get_width(), b.get_theme_constant("icon_max_width")))
		for state in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
			button_lr = maxf(button_lr, b.get_theme_stylebox(state).get_minimum_size().x)
	var art = preload("res://src/formal/ui/ui_art.gd")
	button_lr = maxf(button_lr, art.style("selection", _ui_scale, Vector4(4,4,4,4)).get_minimum_size().x)
	var panel_lr := get_theme_stylebox("panel").get_minimum_size().x
	var scroll_lr := _scroll.get_theme_stylebox("panel").get_minimum_size().x if _scroll != null else 0.0
	var scrollbar := _scroll.get_v_scroll_bar().get_combined_minimum_size().x if _scroll != null else 0.0
	width_budget = {"glyph":tw,"icon":icon,"separation":sep,"button_lr":button_lr,"panel_lr":panel_lr,"scroll_lr":scroll_lr,"scrollbar":scrollbar}
	# Even-pixel outer width avoids a half-pixel map origin after the remaining layout split.
	return maxi(base, ceili((tw + icon + sep + button_lr + panel_lr + scroll_lr + scrollbar) / 2.0) * 2)


func _update_width() -> void:
	custom_minimum_size = Vector2(required_width(), 0)


## Icon and icon size only: button text / tooltip / disabled / focus stay owned by refresh / setup.
func _apply_art() -> void:
	if r3:
		for key in _cards:
			var k: String = String(key).get_slice("_", 1)
			var p: String = MenuArt.MAP.get("%s-%s" % [k, _art_theme], "")
			_cards[key]["icon"].texture = load(p) if p != "" else null
			_cards[key]["icon"].set_meta("art_path", p)
		return
	for k in _locked_cards:
		var lb: Button = _locked_cards[k]
		var lp: String = MenuArt.MAP.get("%s-%s" % [k, _art_theme], "")
		lb.icon = load(lp) if lp != "" else null
		lb.add_theme_constant_override("icon_max_width", roundi(24 * _ui_scale))
	for k in _buttons:
		var b: Button = _buttons[k]
		var p: String = MenuArt.MAP.get("%s-%s" % [k, _art_theme], "")
		b.icon = load(p) if p != "" else null
		b.add_theme_constant_override("icon_max_width", roundi(32 * _ui_scale))
		var art = preload("res://src/formal/ui/ui_art.gd")
		for state in ["normal", "hover", "pressed", "disabled", "focus"]:
			b.add_theme_stylebox_override(state, art.style("button-"+state, _ui_scale, Vector4(4,4,4,4)))
		b.add_theme_stylebox_override("hover_pressed", art.style("button-pressed", _ui_scale, Vector4(4,4,4,4)))
		if b.text.begins_with("▶ "):
			for state in ["normal", "hover", "pressed", "hover_pressed"]:
				b.add_theme_stylebox_override(state, art.style("selection", _ui_scale, Vector4(4,4,4,4)))


func setup(catalog) -> void:
	cat = catalog
	if r3:
		_setup_r3()
		return
	for c in get_children():
		c.queue_free()
	_buttons.clear()
	_locked_cards.clear()
	var v := VBoxContainer.new()
	add_child(v)
	var t := Label.new()
	t.text = "建造"
	v.add_child(t)
	var sc := ScrollContainer.new()
	_scroll = sc
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(_list)
	for k in cat.kind_order:
		var b := Button.new()
		b.name = "Kind_" + k
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.focus_mode = Control.FOCUS_NONE
		b.clip_text = true
		b.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER
		b.pressed.connect(_on_kind.bind(k))
		_list.add_child(b)
		_buttons[k] = b
	_locked = Label.new()
	_locked.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	_locked.modulate = Color(1, 1, 1, 0.65)
	_list.add_child(_locked)
	# A2: one disabled card per locked kind (its icon, name and the technology it needs) under the
	# 未解锁 heading; never pressable, never focused.
	for k in cat.kind_order:
		var lb := Button.new()
		lb.name = "Locked_" + k
		lb.alignment = HORIZONTAL_ALIGNMENT_LEFT
		lb.focus_mode = Control.FOCUS_NONE
		lb.disabled = true
		lb.clip_text = true
		lb.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER
		lb.modulate = Color(1, 1, 1, 0.6)
		lb.visible = false
		_list.add_child(lb)
		_locked_cards[k] = lb
	_end = Button.new()
	_end.name = "EndBuild"
	_end.text = "结束建造（Esc）"
	_end.focus_mode = Control.FOCUS_NONE
	_end.pressed.connect(func(): end_requested.emit())
	v.add_child(_end)
	_apply_art()
	_update_width()


func _setup_r3() -> void:
	for c in get_children():
		c.queue_free()
	_buttons.clear()
	_locked_cards.clear()
	_cards.clear()
	_filter_btns.clear()
	var v: Control = VBoxContainer.new() if draft else Control.new()
	v.add_theme_constant_override("separation", 8)
	add_child(v)
	var head := HBoxContainer.new()
	head.name = "Head"
	v.add_child(head)
	var t := Label.new()
	t.name = "Title"
	t.text = "建造"
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(t)
	_count = Label.new()
	_count.name = "Count"
	_count.text = "%d 类" % cat.kind_order.size()
	head.add_child(_count)
	var fr := HFlowContainer.new()
	fr.name = "Filters"
	v.add_child(fr)
	var group := ButtonGroup.new()
	for f in FILTERS:
		var fb := Button.new()
		fb.name = "Filter_" + f[0]
		fb.text = f[1]
		fb.toggle_mode = true
		fb.button_group = group
		fb.focus_mode = Control.FOCUS_NONE
		fb.button_pressed = f[0] == filter
		fb.pressed.connect(set_filter.bind(f[0]))
		fr.add_child(fb)
		_filter_btns[f[0]] = fb
	_hidden_note = Label.new()
	_hidden_note.name = "HiddenNote"
	_hidden_note.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	_hidden_note.visible = false
	v.add_child(_hidden_note)
	var sc := ScrollContainer.new()
	_scroll = sc
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	# Building cards are button-sized whole units: never leave a clipped last card or a bare top edge.
	R3.whole_lines(sc)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 7)  # R9c (R9d3 §4.1): 7 between cards
	sc.add_child(_list)
	for k in cat.kind_order:
		_buttons[k] = _make_card(k, "Kind_")
		_buttons[k].pressed.connect(_on_kind.bind(k))
	_locked = Label.new()
	_locked.name = "LockedHeading"
	_list.add_child(_locked)
	for k in cat.kind_order:
		var lb := _make_card(k, "Locked_")
		# R3 S3 (BUILD-LOCKED): a locked card can be opened to read why (never builds); dimmed.
		lb.visible = false
		lb.pressed.connect(func(): locked_chosen.emit(k))
		_locked_cards[k] = lb
	if not draft:
		list_note = Label.new()
		list_note.name = "ListNote"
		list_note.text = "滚动查看全部建筑"
		v.add_child(list_note)
		resized.connect(_place_r3)
	_end = Button.new()
	_end.name = "EndBuild"
	_end.text = "结束建造（Esc）"
	_end.focus_mode = Control.FOCUS_NONE
	_end.tooltip_text = "结束建造并收起建造栏"
	_end.pressed.connect(func(): end_requested.emit())
	v.add_child(_end)
	_apply_art()
	_update_width()


## One card: a Button (name, pressed, disabled, tooltip) whose drawn content is a child layout that
## never takes the pointer: round icon | name / coin + "price · W×H · state".
func _make_card(k: String, prefix: String) -> Button:
	var b := Button.new()
	b.name = prefix + k
	b.focus_mode = Control.FOCUS_NONE
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_child(b)
	var m := MarginContainer.new()
	m.name = "Card"
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	b.add_child(m)
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_theme_constant_override("separation", 6)
	m.add_child(h)
	var disc := PanelContainer.new()
	disc.name = "Disc"
	disc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	disc.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(disc)
	var icon := TextureRect.new()
	icon.name = "Icon"
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	disc.add_child(icon)
	var tv := VBoxContainer.new()
	tv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tv.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tv.add_theme_constant_override("separation", 0)
	h.add_child(tv)
	var nm := Label.new()
	nm.name = "Name"
	nm.mouse_filter = Control.MOUSE_FILTER_IGNORE
	nm.text = cat.kinds[k]["name"]
	tv.add_child(nm)
	var l2 := HBoxContainer.new()
	l2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l2.add_theme_constant_override("separation", 2)
	tv.add_child(l2)
	var coin := TextureRect.new()
	coin.name = "Coin"
	coin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	coin.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	coin.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	coin.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	l2.add_child(coin)
	var line := Label.new()
	line.name = "Line"
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l2.add_child(line)
	_cards[b.name] = {"button": b, "margin": m, "disc": disc, "icon": icon, "name": nm, "coin": coin, "line": line}
	return b


func set_filter(f: String) -> void:
	filter = f
	if _filter_btns.has(f):
		_filter_btns[f].set_pressed_no_signal(true)
	if cat != null and not _researched.is_empty():
		_refresh_r3_visibility()


## Kinds in filter f (content role).
func in_filter(k: String, f: String = "") -> bool:
	var roles: Array = []
	for e in FILTERS:
		if e[0] == (f if f != "" else filter):
			roles = e[2]
	return roles.is_empty() or cat.kinds[k]["role"] in roles


## The R3 card of kind k as shown, for tests: {name, price, bbox, cells, state, line2, selected,
## visible, locked}.
func card_model(k: String) -> Dictionary:
	return _models.get(k, {})


func _on_kind(k: String) -> void:
	kind_chosen.emit(k)


func button(k: String) -> Button:
	return _buttons.get(k)


func ensure_kind_visible(k: String) -> Button:
	if r3 and filter != "all":
		set_filter("all")
	var b: Button = _buttons.get(k)
	if b != null and _scroll != null and is_instance_valid(b):
		_scroll.ensure_control_visible.call_deferred(b)
	return b


## UI-LAYOUT-A two-line card: "[▶ ]G1 风力发电机" / "360 C · 1x3 · 24 E/s" (price, footprint box at
## rotation 0, the L0 output of its role at the researched tech; read only from the catalog / economy).
func card_text(k: String, active: bool) -> String:
	var kd: Dictionary = cat.kinds[k]
	var sz: Vector2i = kd["size"][0]
	var line2 := "%d C · %dx%d" % [kd["purchase_C"], sz.x, sz.y]
	var out := output_text(k)
	if out != "":
		line2 += " · " + out
	return "%s%s %s\n%s" % ["▶ " if active else "", k, kd["name"], line2]


## A2 locked card: "G2 <name>" / "需 T2-00 <tech name>".
func locked_text(k: String) -> String:
	var kd: Dictionary = cat.kinds[k]
	var nid: String = kd["unlock"]
	var tech: String = cat.nodes[nid]["name"] if cat.nodes.has(nid) else ""
	return "%s %s\n需 %s %s" % [k, kd["name"], nid, tech]


func locked_card(k: String) -> Button:
	return _locked_cards.get(k)


func output_text(k: String) -> String:
	if eco == null:
		return ""
	var r: Dictionary = eco.rates(_researched)["kind"][k][0]
	match cat.kinds[k]["role"]:
		"generator":
			var best := 0
			for v in r["power"]:
				best = maxi(best, v)
			return "%s E/s" % _milli(best)
		"cooler":
			return "-%s H/s" % _milli(r["cool"])
		"storage":
			return "%s E" % _milli(r["cap"])
		"customer":
			return "%s E/s" % _milli(r["svc"])
		"research":
			return "%s E/s" % _milli(r["load"])
		"network":
			return "%s E/s" % _milli(r["thr"])
	return ""


static func _milli(v: int) -> String:
	return str(v / 1000) if v % 1000 == 0 else String.num(v / 1000.0, 1)


## building: kind currently in BUILD mode ("" if none).
func refresh(world: Dictionary, editable: bool, building: String) -> void:
	if cat == null or world.is_empty():
		return
	if r3:
		_refresh_r3(world, editable, building)
		return
	var locked: PackedStringArray = []
	_researched = world["researched"]
	var next_stage := NavigationProgress.next_build_stage(cat, _researched)
	for k in cat.kind_order:
		var b: Button = _buttons[k]
		var kd: Dictionary = cat.kinds[k]
		var unlocked: bool = kd["unlock"] in world["researched"]
		b.visible = unlocked
		var lc: Button = _locked_cards[k]
		var preview: bool = cat.nodes[kd["unlock"]]["stage"] == next_stage
		lc.visible = not unlocked and preview and spec_width > 0
		if not unlocked:
			if not preview:
				continue
			locked.append("%s（需 %s）" % [k, kd["unlock"]])
			lc.text = locked_text(k)
			lc.tooltip_text = "%s %s：需先研究 %s" % [k, kd["name"], kd["unlock"]]
			lc.add_theme_font_size_override("font_size", roundi(12 * _ui_scale))
			continue
		if spec_width > 0:
			# UI-LAYOUT-A main build column: two-line card. The layout draft keeps the one-line row.
			b.text = card_text(k, k == building)
			b.add_theme_font_size_override("font_size", roundi(12 * _ui_scale))
		else:
			# R3 R4: 金币 instead of C, compact so the 1280x720 @150 % draft map keeps its 400 px floor.
			b.text = "%s%s %s %d金币·%d格" % ["▶ " if k == building else "", k, kd["name"], kd["purchase_C"], cat.cells(k, 0).size()]
		b.tooltip_text = "%s %s：%d 金币，占 %d 格（%s）" % [k, kd["name"], kd["purchase_C"], cat.cells(k, 0).size(), kd["shape_name"]]
		b.disabled = not editable
		preload("res://src/formal/ui/ui_art.gd").selected(b, k == building, _ui_scale)
	if spec_width > 0:
		# A2 main build column: the heading only; each locked kind is its own card below it.
		_locked.text = "未解锁 · %d" % locked.size() if not locked.is_empty() else ""
	else:
		_locked.text = "未解锁：" + "、".join(locked) if not locked.is_empty() else ""
	_locked.visible = _locked.text != ""
	_end.visible = building != ""
	_apply_art()
	_update_width()


func _refresh_r3(world: Dictionary, editable: bool, building: String) -> void:
	_researched = world["researched"]
	_building = building
	var have: int = 0 if draft else Dec.coins_floor_C(World.coins_uC(world))
	_models = {}
	for k in cat.kind_order:
		var kd: Dictionary = cat.kinds[k]
		var unlocked: bool = kd["unlock"] in _researched
		var sz: Vector2i = kd["size"][0]
		var cells: int = cat.cells(k, 0).size()
		var state := "可规划" if draft else "可建造"  # R9g (R9d §1.1): the draft plans, it does not build
		if not unlocked:
			state = "未解锁" if draft else "需 " + kd["unlock"]
		elif not editable:
			state = "只读"
		elif not draft and have < kd["purchase_C"]:
			state = "金币不足"
		var price := _group(kd["purchase_C"])
		var line2 := "%s · %d×%d%s · %s" % [price, sz.x, sz.y, (" · %d格" % cells) if cells != sz.x * sz.y else "", state]
		if hz > 0 and not draft and state == "可建造":
			# R9g-2 (R9d4 §1.3): at 1280 x 125 / 150 the second line is cost + footprint only; a blocking state
			# (未解锁 / 金币不足 / 只读) stays in its place. The full wording stays in the tooltip.
			line2 = "%s · %d×%d%s" % [price, sz.x, sz.y, (" · %d格" % cells) if cells != sz.x * sz.y else ""]
		var b: Button = _buttons[k] if unlocked else _locked_cards[k]
		var c: Dictionary = _cards[b.name]
		c["line"].text = line2
		var nid: String = kd["unlock"]
		var tech: String = cat.nodes[nid]["name"] if cat.nodes.has(nid) else ""
		b.tooltip_text = (("%s %s：%s 金币，占 %d 格（%s）。草稿放置不扣款，应用时按报价结算；落点以地图上的 ✓ 为准" if draft else "%s %s：%s 金币，占 %d 格（%s）。“可建造”只表示科技与金币满足，落点以地图上的 ✓ 为准") % [k, kd["name"], price, cells, kd["shape_name"]]) if unlocked \
			else "%s %s：需先研究 %s %s" % [k, kd["name"], nid, tech]
		if unlocked:
			b.disabled = not editable
		_models[k] = {"name": kd["name"], "price": price, "bbox": "%d×%d" % [sz.x, sz.y], "cells": cells, "state": state,
			"line2": line2, "selected": k == building, "locked": not unlocked}
	_refresh_r3_visibility()
	_apply_art()
	_update_width()


func _refresh_r3_visibility() -> void:
	var locked_n := 0
	var next_stage := NavigationProgress.next_build_stage(cat, _researched)
	for k in cat.kind_order:
		var unlocked: bool = cat.kinds[k]["unlock"] in _researched
		var shown: bool = in_filter(k) and (unlocked or cat.nodes[cat.kinds[k]["unlock"]]["stage"] == next_stage)
		_buttons[k].visible = unlocked and shown
		_locked_cards[k].visible = not unlocked and shown
		if not unlocked and shown:
			locked_n += 1
		if _models.has(k):
			_models[k]["visible"] = shown
	_locked.text = "未解锁 · %d" % locked_n if locked_n > 0 else ""
	_locked.visible = locked_n > 0
	var hidden: bool = _building != "" and not in_filter(_building)
	_hidden_note.visible = hidden
	_hidden_note.text = "正在建造：%s（不在当前分类）" % cat.kinds[_building]["name"] if hidden else ""
	_place_r3.call_deferred()
	_end.visible = true
	_skin_r3()


static func _group(n: int) -> String:
	var d := str(n)
	var out := ""
	for i in d.length():
		out += d[i]
		var left := d.length() - 1 - i
		if left > 0 and left % 3 == 0:
			out += ","
	return out


func _skin_r3() -> void:
	var s := _ui_scale
	for key in _cards:
		var c: Dictionary = _cards[key]
		var b: Button = c["button"]
		var k: String = String(key).get_slice("_", 1)
		var sel: bool = (k == _building and String(key).begins_with("Kind_")) or (k == locked_open and String(key).begins_with("Locked_"))
		# R9c (R9d3 §4.1): card radius 7 (main build column and draft alike).
		var box := R3.flat(Color("#3a2f1c") if sel else R3.C_CARD, R3.C_GOLD if sel else R3.C_CARD_EDGE, s, 7, Vector4(0, 0, 0, 0), 2 if sel else 1)
		for slot in ["normal", "pressed", "focus", "disabled"]:
			b.add_theme_stylebox_override(slot, box)
		for slot in ["hover", "hover_pressed"]:
			b.add_theme_stylebox_override(slot, R3.flat(Color("#3a2f1c") if sel else R3.C_CARD.lightened(0.06), R3.C_GOLD if sel else R3.C_GOLD.darkened(0.3), s, 6, Vector4.ZERO, 2 if sel else 1))
		# R9c (R9d3 §4.1): padding 9 / 7, a 38 px icon disc 9 px from the text (main build column: min 63 px cards,
		# 7 apart; the LAY-01 draft keeps its R9d §1 card height 64 / 80 / 96).
		for side in ["left", "right"]:
			c["margin"].add_theme_constant_override("margin_" + side, roundi(9 * s))
		for side in ["top", "bottom"]:
			c["margin"].add_theme_constant_override("margin_" + side, roundi(7 * s))
		(c["disc"].get_parent() as HBoxContainer).add_theme_constant_override("separation", roundi(9 * s))
		c["disc"].custom_minimum_size = Vector2.ONE * roundi(38 * s)
		c["disc"].add_theme_stylebox_override("panel", R3.flat(Color("#e9eef0"), Color("#9fb4bd"), s, 16, Vector4(2, 2, 2, 2)))
		c["icon"].custom_minimum_size = Vector2.ONE * roundi(24 * s)
		c["name"].add_theme_font_size_override("font_size", roundi(13 * s))
		c["name"].add_theme_font_override("font", R3.bold(get_theme_default_font()))
		c["name"].add_theme_color_override("font_color", R3.C_TEXT)
		R3.muted(c["line"], s, 11)
		c["line"].add_theme_font_override("font", R3.half_dot())  # R9g14b6: full-width "·" overflowed the 1280 card
		c["coin"].texture = UIArt.texture("icon-coins", s)
		c["coin"].custom_minimum_size = Vector2.ONE * roundi(11 * s)
		var dim: bool = b.disabled or String(key).begins_with("Locked_")
		c["margin"].modulate = Color(1, 1, 1, 0.55 if dim else 1.0)
		b.custom_minimum_size.y = maxf(roundi((64 if draft else 63) * s), c["margin"].get_combined_minimum_size().y)
	for f in _filter_btns:
		var fb: Button = _filter_btns[f]
		var on: bool = f == filter
		fb.add_theme_font_size_override("font_size", roundi(12 * s))
		for slot in ["normal", "hover", "pressed", "hover_pressed", "focus"]:
			fb.add_theme_stylebox_override(slot, R3.flat(Color("#3a2f1c") if on else R3.C_CARD, R3.C_GOLD if on else R3.C_CARD_EDGE, s, 4, Vector4(8, 3, 8, 3)))
		fb.add_theme_color_override("font_color", R3.C_GOLD if on else R3.C_TEXT)
	# R9g (R9d3 §4.1, A3a P2-02): main column rows — head 24, filters 28 (gap 5), 12 between rows, so the
	# first card sits at y144 at 1280 / 100; no visible scrollbar (wheel / drag still scroll); 结束建造 35 high.
	if not draft and _count != null:
		var v: Control = _count.get_parent().get_parent()
		v.add_theme_constant_override("separation", roundi(12 * s))
		_count.get_parent().custom_minimum_size.y = roundi(24 * s)
		var fr: HFlowContainer = _filter_btns.values()[0].get_parent()
		fr.add_theme_constant_override("h_separation", roundi(5 * s))
		fr.add_theme_constant_override("v_separation", roundi(5 * s))
		for f in _filter_btns:
			_filter_btns[f].custom_minimum_size.y = roundi(28 * s)
		if _scroll != null:
			_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
		if _end != null:
			_end.custom_minimum_size.y = roundi(35 * s)
		if hz > 0:
			# title y68 / h28, filter row 40 (36 px buttons) from y104, first card y152, cards >= 80 / 88 and
			# 8 apart, icon 40, name / second line rows 24 / 28; 结束建造 40 high, 12 above the column bottom.
			var big := hz == 150
			v.add_theme_constant_override("separation", 8)
			_count.get_parent().custom_minimum_size.y = 28
			fr.custom_minimum_size.y = 40
			for f in _filter_btns:
				_filter_btns[f].custom_minimum_size.y = 36
				_filter_btns[f].add_theme_font_size_override("font_size", 14)  # four filters on one row in 230 / 232 px
				_filter_btns[f].size_flags_vertical = Control.SIZE_SHRINK_CENTER
			_list.add_theme_constant_override("separation", 8)
			if _end != null:
				_end.custom_minimum_size.y = 40
				_end.add_theme_font_size_override("font_size", 18 if big else 16)
			for key in _cards:
				var c: Dictionary = _cards[key]
				c["disc"].custom_minimum_size = Vector2.ONE * 40
				c["name"].add_theme_font_size_override("font_size", 18 if big else 16)
				c["name"].custom_minimum_size.y = 28 if big else 24
				c["line"].add_theme_font_size_override("font_size", 16 if big else 14)
				c["line"].custom_minimum_size.y = 28 if big else 24
				# The high-zoom second line is cost + footprint only (short); no autowrap — a wrapping label inside the
				# card's shrink-wrapped row measured its height at ~0 width and made the cards 200+ px tall.
				c["button"].custom_minimum_size.y = maxf(88 if big else 80, c["margin"].get_combined_minimum_size().y)
	if _count != null:
		R3.muted(_count, s, 12)
		R3.muted(_locked, s, 12)
		_hidden_note.add_theme_font_size_override("font_size", roundi(11 * s))
		_hidden_note.add_theme_color_override("font_color", R3.C_GOLD)
		(_count.get_parent().get_node("Title") as Label).add_theme_font_size_override("font_size", 20 if hz == 150 else (18 if hz > 0 else 17))
		(_count.get_parent().get_node("Title") as Label).add_theme_font_override("font", R3.tight(get_theme_default_font(), 20 if hz == 150 else 18))
	_place_r3.call_deferred()


func _place_r3() -> void:
	if draft or _count == null or not is_inside_tree(): return
	var v: Control = _count.get_parent().get_parent()
	var top := get_global_rect().position.y
	var bottom := get_global_rect().end.y
	var high := hz > 0
	var width := size.x - 18
	var x := get_global_rect().position.x + 9 - v.global_position.x
	var oy := v.global_position.y
	_count.get_parent().position = Vector2(x, top + 12 - oy)
	_count.get_parent().size = Vector2(width, 28 if high else 24)
	var fr: Control = _filter_btns.values()[0].get_parent()
	fr.position = Vector2(x, top + 48 - oy)
	fr.size = Vector2(width, 36 if high else 28)
	var first := top + (96 if high else 88)
	var end_y := bottom - (52 if high else 47)
	var note_y := end_y - (32 if high else 25)
	var list_clip: Control = _scroll.get_parent() if _scroll.get_parent().has_meta("whole_lines_clip") else _scroll
	list_clip.position = Vector2(x, first - oy)
	list_clip.size = Vector2(width, note_y - 4 - first)
	R3.whole_lines_fit.call_deferred(_scroll)
	_hidden_note.position = Vector2(x, note_y - oy)
	_hidden_note.size = Vector2(width, 24)
	_hidden_note.tooltip_text = _hidden_note.text
	list_note.visible = not _hidden_note.visible
	list_note.position = Vector2(x, note_y - oy)
	list_note.size = Vector2(width, 24)
	list_note.add_theme_font_size_override("font_size", 14 if high else 12)
	list_note.add_theme_color_override("font_color", R3.C_MUTED)
	_end.position = Vector2(x, end_y - oy)
	_end.size = Vector2(width, 40 if high else 35)
	R3.pad_y(_end, 2)
