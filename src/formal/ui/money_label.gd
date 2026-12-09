extends Label
## Preserve the authoritative plain-text value/measurement for callers; draw the same values
## with the shipped coin asset inline. No parsing or recomputation of amounts.
const UIArt = preload("res://src/formal/ui/ui_art.gd")
var rich: RichTextLabel
var last_key := ""
## R9g14 opt-in: draw with the label's own skin colour and horizontal alignment (key / value rows);
## off keeps the original fixed colour and left alignment for the existing callers.
var follow_label := false
var _skin_color := Color("#e8edf0")
## R9g14b4 (C2-R9g14B3-DEV-EMPTY-AMOUNT-BOLD): opt-in for prose (正文 / 说明) follow labels: the amount in a
## sentence keeps the sentence's regular weight. R9g14b6: the body face is the bundled Source Han Sans CN Regular
## (Latin, digits and CJK in one face) instead of a SystemFont lookup, even when the label's theme font is the
## Medium 600 role. Off (default) keeps the theme font: value rows / stat tiles whose numbers use the 600 role.
var body_text := false
## Opt in for a decorated label whose rich text must stay inside the Label style's content area.
## Other callers keep their existing full-rect rich layout.
var respect_content_margins := false
const R3Fonts = preload("res://src/formal/ui/r3_style.gd")

## R9g14b2: a signed amount keeps its sign after the coin ([coin] -1.5); unsigned amounts are unchanged.
const AMOUNT := "([-+]?[0-9][0-9,.]*) 金币"


## R9g14b4 / R9g14b6: the regular body face (the bundled Regular; `base` no longer used).
static func body_font(_base: Font) -> Font:
	return R3Fonts.regular()


## The font the label really draws (and measures) with.
func draw_font() -> Font:
	var f: Font = get_theme_font("font")
	return body_font(f) if follow_label and body_text else f


## The coin size the body text uses for a font size (shared with PriceButton, R9g14b2).
static func coin_px(fs: int) -> int:
	return 20 if fs >= 18 else (18 if fs >= 16 else 16)


func _ready() -> void:
	rich = RichTextLabel.new()
	rich.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rich.bbcode_enabled = true
	rich.scroll_active = false
	rich.fit_content = true
	rich.clip_contents = false
	add_child(rich)
	rich.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_sync()

func _process(_dt: float) -> void:
	_sync()

func _sync() -> void:
	if rich == null: return
	var fs := get_theme_font_size("font_size")
	if follow_label:
		var c := get_theme_color("font_color")
		if c.a > 0.0: _skin_color = c
	var inset := Vector4.ZERO
	if respect_content_margins:
		var box := get_theme_stylebox("normal")
		if box != null:
			inset = Vector4(box.get_margin(SIDE_LEFT), box.get_margin(SIDE_TOP), box.get_margin(SIDE_RIGHT), box.get_margin(SIDE_BOTTOM))
	rich.offset_left = inset.x
	rich.offset_top = inset.y
	rich.offset_right = -inset.z
	rich.offset_bottom = -inset.w
	var key := text + str(size) + str(fs) + str(inset) + (str(_skin_color) + str(horizontal_alignment) + str(body_text) if follow_label else "")
	add_theme_color_override("font_color", Color.TRANSPARENT)
	if key == last_key: return
	last_key = key
	rich.add_theme_font_override("normal_font", draw_font())
	rich.add_theme_font_size_override("normal_font_size", fs)
	rich.add_theme_color_override("default_color", _skin_color if follow_label else Color("#e8edf0"))
	var px := coin_px(fs)
	# ImageTexture has no resource_path in an editor run. Insert the actual shipped texture.
	var display := _display_text()
	var rx := RegEx.new()
	rx.compile(AMOUNT)
	rich.clear()
	var aligned := follow_label and horizontal_alignment != HORIZONTAL_ALIGNMENT_LEFT
	if aligned: rich.push_paragraph(horizontal_alignment)
	var offset := 0
	for match_ in rx.search_all(display):
		rich.add_text(display.substr(offset, match_.get_start() - offset))
		rich.add_image(UIArt.texture("icon-coins", float(px) / 16.0), px, px)
		rich.add_text(" " + match_.get_string(1))
		offset = match_.get_end()
	rich.add_text(display.substr(offset))
	if aligned: rich.pop()


func _display_text() -> String:
	var display := text
	var balance := RegEx.new()
	balance.compile("当前金币 ([0-9][0-9,.]*)")
	display = balance.sub(display, "当前余额 $1 金币", true)
	for prefix in ["购买后 ", "还差 "]:
		var amount := RegEx.new()
		# R9g14b2: an amount already followed by " 金币" (Reasons 还差 N 金币) is not given a second 金币.
		amount.compile(prefix + "([0-9][0-9,.]*)(?![0-9,.]| 金币)")
		display = amount.sub(display, prefix + "$1 金币", true)
	return display


## Measure the existing visible coin+number rendering, not the hidden placeholder word 金币.
func display_width() -> float:
	var font: Font = draw_font()
	var fs := get_theme_font_size("font_size")
	var px := coin_px(fs)
	var display := _display_text()
	var rx := RegEx.new()
	rx.compile(AMOUNT)
	var width := 0.0
	var offset := 0
	for match_ in rx.search_all(display):
		width += font.get_string_size(display.substr(offset, match_.get_start() - offset), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		width += px + font.get_string_size(" " + match_.get_string(1), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		offset = match_.get_end()
	return width + font.get_string_size(display.substr(offset), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
