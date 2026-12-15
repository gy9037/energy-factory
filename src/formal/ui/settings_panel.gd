extends Control
## FT-10 S session settings panel (contract v0.2.1 §7.4 display rules; U2=A 2026-10-22).
## Session-only on purpose: choosing a scale or theme applies it now, and nothing is read from or written
## to a settings file. There is no SettingsStore, no generation or pending file and no default-root
## fallback here; persistence stays in FT-11. The panel is UI copy only: it does not submit a command,
## touch the world, or change the operating clock. Reduced motion, window mode, key overview and
## persistence are stated as not wired instead of being faked.
## Modal like HelpPanel: the host owns the Esc / focus stack and applies the choice.

signal scale_requested(pct: int)
signal theme_requested(mode: String)
signal defaults_requested
signal reset_save_requested
signal closed

const SCALES := [100, 125, 150]
const MODES := ["auto", "day", "night"]
const MODE_TEXT := {"auto": "自动 · 跟经营时间", "day": "白天", "night": "夜晚"}
const NOTE := "本版本设置仅本次有效，未保存。"
const NOTE_DETAIL := "重新启动后使用默认设置。持久化由后续任务处理。"
const NOT_WIRED := "减弱动态、窗口模式、快捷键配置：当前版本尚未接入。"
## UI-IMPL-R3 S1 (SET-AUTO / SET-DAY / SET-NIGHT): auto follows the OPERATING clock, never the computer's.
const AUTO_RULE := "自动：经营 06:00–18:00 白天，其余夜晚。无法读取经营时间时使用白天。"
const AUTO_NOTE := "不读取电脑凌晨来决定新档画面；手动主题不改变经营时段。"
const SCALE_NOTE := "调整文字与控件大小，地图缩放独立控制。"
const LANG_NOTE := "语言只改变界面文字，不改变存档、数值或经营时间。"

var current_pct := 100
var current_mode := "auto"
var effective_theme := "day"
var scale_source := "默认"
var theme_source := "自动（经营时间）"
var box: PanelContainer
var note: Label
var note_box: PanelContainer
var scale_buttons := {}
var theme_buttons := {}
var lang_buttons := {}
var status: Label
var not_wired: Label
var reset_save_btn: Button
var defaults_btn: Button
var close_btn: Button
var _muted: Array = []
var _heads: Array = []
## Secondary explanations and separators, hidden when the window is too short for the whole panel
## (1280x720 at 150 %); the rule line, the session note and every control stay.
var _secondary: Array = []


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)
	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(cc)
	box = PanelContainer.new()
	box.name = "Box"
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color("#20262c")
	bg.content_margin_left = 14
	bg.content_margin_right = 14
	bg.content_margin_top = 10
	bg.content_margin_bottom = 10
	box.add_theme_stylebox_override("panel", bg)
	cc.add_child(box)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	box.add_child(v)
	var head := HBoxContainer.new()
	head.name = "Head"
	v.add_child(head)
	var title := Label.new()
	title.name = "Title"
	title.text = "设置 · 仅本次会话"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	var esc := Label.new()
	esc.name = "EscHint"
	esc.text = "Esc 返回"
	head.add_child(esc)
	_muted.append(esc)
	_secondary.append(_sep(v))
	_heads.append(_plain(v, "ScaleLabel", "界面缩放"))
	_muted.append(_wrap(v, "ScaleNote", SCALE_NOTE))
	_secondary.append(_muted.back())
	var sh := HBoxContainer.new()
	sh.name = "ScaleRow"
	sh.add_theme_constant_override("separation", 8)
	v.add_child(sh)
	var sgroup := ButtonGroup.new()
	for p in SCALES:
		var b := _button(sh, "Scale%d" % p, "%d%%" % p, scale_requested.emit.bind(p))
		b.toggle_mode = true
		b.button_group = sgroup
		b.set_meta("focus_key", "settings/ui_scale")
		scale_buttons[p] = b
	_secondary.append(_sep(v))
	_heads.append(_plain(v, "ThemeLabel", "主题"))
	var th := HBoxContainer.new()
	th.name = "ThemeRow"
	th.add_theme_constant_override("separation", 8)
	v.add_child(th)
	var tgroup := ButtonGroup.new()
	for m in MODES:
		var b := _button(th, "Theme_" + m, MODE_TEXT[m], theme_requested.emit.bind(m))
		b.toggle_mode = true
		b.button_group = tgroup
		b.set_meta("focus_key", "settings/theme")
		if m == "auto":
			b.tooltip_text = "按经营时间：06:00–18:00 白天，其余夜晚；读不到经营时间时白天；只改画面，不影响经营"
		theme_buttons[m] = b
	_wrap(v, "AutoRule", AUTO_RULE)
	_muted.append(_wrap(v, "AutoNote", AUTO_NOTE))
	_secondary.append(_muted.back())
	_secondary.append(_sep(v))
	_heads.append(_plain(v, "LangLabel", "语言"))
	var lh := HBoxContainer.new()
	lh.name = "LangRow"
	lh.add_theme_constant_override("separation", 8)
	v.add_child(lh)
	for entry in [["zh", "简体中文"], ["en", "英语（待接入）"]]:
		var b := _button(lh, "Lang_" + entry[0], entry[1], func(): pass)
		b.toggle_mode = true
		b.button_pressed = entry[0] == "zh"
		b.disabled = entry[0] != "zh"
		b.focus_mode = Control.FOCUS_NONE
		b.tooltip_text = "当前界面语言" if entry[0] == "zh" else "英文界面尚未接入；中文确认后另行制作"
		lang_buttons[entry[0]] = b
	_muted.append(_wrap(v, "LangNote", LANG_NOTE))
	_secondary.append(_muted.back())
	_secondary.append(_sep(v))
	note_box = PanelContainer.new()
	note_box.name = "NoteBox"
	v.add_child(note_box)
	var nv := VBoxContainer.new()
	note_box.add_child(nv)
	note = _wrap(nv, "SessionNote", NOTE)
	_wrap(nv, "SessionNoteDetail", NOTE_DETAIL)
	status = _wrap(v, "Status", "")
	_muted.append(status)
	not_wired = _wrap(v, "NotWired", NOT_WIRED)
	not_wired.modulate = Color(1, 1, 1, 0.72)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 8)
	v.add_child(hb)
	reset_save_btn = _button(hb, "ResetSave", "重置存档（从头开始）", func(): reset_save_requested.emit())
	reset_save_btn.tooltip_text = "清空当前全部经营进度、蓝图、任务/引导进度及目录内历史备份，从全新存档重新开始（需二次确认）"
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hb.add_child(spacer)
	defaults_btn = _button(hb, "Defaults", "恢复默认（本会话）", func(): defaults_requested.emit())
	defaults_btn.tooltip_text = "恢复界面 100%、主题自动；只影响本次会话，不写盘"
	close_btn = _button(hb, "Close", "关闭", close)
	close_btn.tooltip_text = "关闭设置（Esc）"
	resized.connect(_fit)
	_fit()


static func _sep(parent: Node) -> HSeparator:
	var h := HSeparator.new()
	parent.add_child(h)
	return h


static func _plain(parent: Node, n: String, t: String) -> Label:
	var l := Label.new()
	l.name = n
	l.text = t
	parent.add_child(l)
	return l


static func _wrap(parent: Node, n: String, t: String) -> Label:
	var l := Label.new()
	l.name = n
	l.text = t
	# R9g14b7 (B1, SET-DAY / SET-NIGHT / 12SLOT-settings): word-bound wrapping (no "。" / "）" at a line start).
	preload("res://src/formal/ui/r3_style.gd").cjk_wrap(l)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(l)
	return l


static func _button(parent: Node, n: String, t: String, f: Callable) -> Button:
	var b := Button.new()
	b.name = n
	b.text = t
	b.pressed.connect(f)
	parent.add_child(b)
	return b


func _fit() -> void:
	if box == null:
		return
	var scale_ := get_theme_default_font_size() / 16.0
	box.custom_minimum_size = Vector2(minf(760.0 * scale_, maxf(0, size.x - 48)), 0)
	var skin := preload("res://src/formal/ui/r3_style.gd")
	for l in _muted:
		skin.muted(l, scale_, 12)
	for l in _heads:
		skin.heading(l, scale_)
	note_box.add_theme_stylebox_override("panel", skin.flat(Color("#4a3a22"), Color("#a07a3e"), scale_, 6, Vector4(12, 10, 12, 10)))
	note.add_theme_color_override("font_color", Color("#f5d28a"))
	if reset_save_btn != null:
		_style_danger(reset_save_btn, scale_)
	for c in _secondary:
		c.visible = true
	_fit_height.call_deferred()


## After layout (wrapped labels know their width): drop the secondary lines when the panel is taller
## than the window allows.
func _fit_height() -> void:
	if not is_inside_tree() or size.y <= 0:
		return
	if box.get_combined_minimum_size().y > size.y - 24:
		for c in _secondary:
			c.visible = false


## Shows the panel with the current session values (no write, no command).
func open(pct: int, mode: String, effective: String, scale_src: String, theme_src: String) -> void:
	refresh(pct, mode, effective, scale_src, theme_src)
	visible = true
	_fit()
	scale_buttons[current_pct].grab_focus()


## Updates the shown values and sources without moving the focus.
func refresh(pct: int, mode: String, effective: String, scale_src: String, theme_src: String) -> void:
	if not pct in SCALES:
		pct = 100
	if not mode in MODES:
		mode = "auto"
	current_pct = pct
	current_mode = mode
	effective_theme = effective if effective in ["day", "night"] else "day"
	scale_source = scale_src
	theme_source = theme_src
	scale_buttons[pct].button_pressed = true
	theme_buttons[mode].button_pressed = true
	var art = preload("res://src/formal/ui/ui_art.gd")
	var scale_ := get_theme_default_font_size() / 16.0
	# UI-IMPL-R3 R3 (SET-AUTO / DAY / NIGHT): the chosen value is a gold-tinted chip with gold text.
	for p in scale_buttons: _choice(scale_buttons[p], p == pct, scale_)
	for m in theme_buttons: _choice(theme_buttons[m], m == mode, scale_)
	_choice(lang_buttons["zh"], true, scale_)
	# R9g14b7 (B1) / b8 (W2): R3.cjk (number + unit, ×/→, ranges; no word list since b8). b8: no final "。" — "间）。"
	# was the smallest unbreakable end (no break before ）/ 。) and left a 2.4 em ragged line after 主题自动（经营时 at
	# 1280@100 / 1920@100; "间）" keeps any such end under 2 em. The line is not in the SET-* design (product-only).
	preload("res://src/formal/ui/r3_style.gd").cjk_text(status, "界面：%d%%（来源：%s）· 主题：%s（生效：%s；来源：%s）· 默认：界面 100%%、主题按经营时间自动切换" % [
		pct, scale_source, MODE_TEXT[mode], "白天" if effective_theme == "day" else "夜晚", theme_source])
	_fit()


static func _choice(b: Button, on: bool, s: float) -> void:
	var skin := preload("res://src/formal/ui/r3_style.gd")
	if on:
		var st := skin.flat(Color("#3a3220"), skin.C_GOLD.darkened(0.15), s, 6, Vector4(14, 5, 14, 5))
		for slot in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
			b.add_theme_stylebox_override(slot, st)
		for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color", "font_disabled_color"]:
			b.add_theme_color_override(k, skin.C_GOLD)
	else:
		for slot in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
			b.remove_theme_stylebox_override(slot)
		for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color", "font_disabled_color"]:
			b.remove_theme_color_override(k)


## The control an anchor to this panel points at (the selected value of that row).
func target(key: String) -> Button:
	if key == "settings/ui_scale":
		return scale_buttons[current_pct]
	if key == "settings/theme":
		return theme_buttons[current_mode]
	return null


func restore_focus() -> void:
	scale_buttons[current_pct].grab_focus()


func close() -> void:
	if visible:
		visible = false
		closed.emit()
static func _style_danger(b: Button, s: float) -> void:
	var skin := preload("res://src/formal/ui/r3_style.gd")
	var n := skin.flat(Color("#4d2326"), Color("#c95a5f"), s, 6, Vector4(12, 5, 12, 5))
	var h := skin.flat(Color("#632b30"), Color("#e06d72"), s, 6, Vector4(12, 5, 12, 5))
	var p := skin.flat(Color("#3b1a1d"), Color("#c95a5f"), s, 6, Vector4(12, 5, 12, 5))
	b.add_theme_stylebox_override("normal", n)
	b.add_theme_stylebox_override("hover", h)
	b.add_theme_stylebox_override("pressed", p)
	b.add_theme_stylebox_override("focus", h)
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(k, Color("#ffd6d6"))
