extends Button
## Keep the native button (input, focus, tooltip, disabled state and authoritative text).
## Only its foreground is drawn as one centred prefix / coin / amount (/ suffix) group.
const UIArt = preload("res://src/formal/ui/ui_art.gd")
var coin_size := 16
var amount := ""
## Text drawn before the coin when an amount is set (R9g14: confirm dialogs reuse this button).
var prefix := "确认购买 · "
## R9g14b2: text drawn after the amount (selection 热修…（N 金币 · S 秒）: " · S 秒）"). Default empty.
var suffix := ""
## R9g14b2: foreground colours (default = the gold primary button; a normal dark button sets its own).
var fg_color := Color("#241C12")
var fg_disabled_color := Color("#C4B28E")
## R9g14b2 (C2-R9g14S-ACTIVATE-BTN-ICON-CONTRAST): the coin is the same icon-coins asset as the body text,
## untinted. R9g14b3 (C2-R9g14B2-ACTIVATE-BTN-ICON-HALO / REPAIR-CONFIRM-COIN-BACKING): no dark disc any more;
## only a light drop shadow the size of the drawn coin (never wider than it), nudged down by COIN_SHADOW_DY
## of the coin size, so the coin's gold rim stays readable on a gold face. TRANSPARENT = no shadow.
## R9g14b4 (C2-R9g14B3-GOLD-BTN-COIN-LOW-CONTRAST): the shadow is a little stronger (0.45 → 0.55) and the coin
## gets a thin dark outline ring (coin_outline) just outside its gold rim, 1 px at the 16 px coin (scaled with the
## coin: coin_size / 16). Ring and shadow stay inside the drawn coin diameter + 2 px (at 100 %; scaled), so this is
## an edge, not a disc. TRANSPARENT = none (the dark selection 热修 button needs neither).
var coin_backing := Color(0.141, 0.110, 0.071, 0.55)
var coin_outline := Color(0.180, 0.122, 0.047, 0.85)
## The drawn coin in icon-coins.svg: r 11 + stroke 1 of a 32 box = 24 / 32 of the icon size.
const COIN_ART_RATIO := 24.0 / 32.0
const COIN_SHADOW_DY := 1.0 / 16.0
## R9g14b4: outline ring width = coin_size × COIN_OUTLINE_W (1 px at the 16 px coin).
const COIN_OUTLINE_W := 1.0 / 16.0
## Disabled: the coin is only desaturated / dimmed (the text keeps its disabled colour).
## R9g14b5 (C2-R9g14B4-REPAIR-DISABLED-COIN-FAINT-100): alpha 0.62 → 0.9. At 0.62 the coin's light rim nearly
## vanished into the dark-gold disabled face (#665139) at 1920@100; the dark outline ring did not help on a dark face.
const COIN_DISABLED := Color(0.78, 0.78, 0.78, 0.9)
## R9g14b5: disabled = a pale outline ring (the disabled text colour) instead of the dark one, and no drop shadow:
## the coin edge reads on the dark face, and it is the opposite of the enabled look (dark ring on a bright face).
## Same ring geometry (inside the drawn coin + 2 px at 100 %), so still an edge, not a disc. A button whose
## coin_outline is TRANSPARENT (the dark selection 热修 button) draws no ring in either state.
var coin_outline_disabled := Color("#C4B28E", 0.9)
## R9g14b5 (C2-R9g14B4-REPAIR-DISABLED-NO-UNAVAILABLE-LABEL): drawn after the text while disabled, like the
## design's "确认启用（不可用）" (FLOW-ACTIVATE) and "确认购买（不可用）" (EXP-04). Only drawn; `text` is unchanged.
## "" = none (the dark selection 热修 button).
var disabled_note := "（不可用）"
var _key := ""
## R9g14b5: the caller's own custom_minimum_size.x (the note may widen the button while disabled).
var _own_min_x := 0.0
var _set_min_x := -1.0

func set_price(value: String) -> void:
	amount = value
	queue_redraw()


## R9g14b2: "<prefix><N> 金币<suffix>" → prefix / coin / N / suffix; other text draws unchanged.
func set_text_price(t: String) -> void:
	var rx := RegEx.new()
	rx.compile("^(.*?)([0-9][0-9,.]*) 金币(.*)$")
	var m := rx.search(t)
	prefix = m.get_string(1) if m != null else ""
	suffix = m.get_string(3) if m != null else ""
	set_price(m.get_string(2) if m != null else "")

func _ready() -> void:
	sync_foreground()

func sync_foreground() -> void:
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color", "font_disabled_color"]:
		add_theme_color_override(k, Color.TRANSPARENT)

func _process(_delta: float) -> void:
	var next := str([text, prefix, amount, suffix, size, disabled, disabled_note, coin_size, get_theme_font_size("font_size")])
	if next != _key:
		_key = next
		_fit_note()
		queue_redraw()
	elif custom_minimum_size.x != _set_min_x:
		_fit_note()  # the caller re-set its own minimum width (e.g. a UI-scale re-skin)


## R9g14b5: while the note is shown the button is at least as wide as what is drawn (+ its content margins);
## otherwise it keeps the caller's own minimum width.
func _fit_note() -> void:
	if custom_minimum_size.x != _set_min_x:
		_own_min_x = custom_minimum_size.x
	var want := _own_min_x
	if note_shown():
		var sb := get_theme_stylebox("disabled")
		var pad: float = sb.get_minimum_size().x if sb != null else 0.0
		want = maxf(_own_min_x, ceilf(price_rects()["width"] + pad))
	_set_min_x = want
	if custom_minimum_size.x != want:
		custom_minimum_size.x = want


func note_shown() -> bool:
	return disabled and disabled_note != ""


## R9g14b5: the text the player sees on the button (the coin as "[金币]").
func visible_text() -> String:
	var t := (prefix + "[金币]" + amount + suffix) if amount != "" else text
	return t + (disabled_note if note_shown() else "")

func price_rects() -> Dictionary:
	var font := get_theme_font("font")
	var fs := get_theme_font_size("font_size")
	var shown := prefix if amount != "" else text
	var pw := font.get_string_size(shown, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var aw := font.get_string_size(amount, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var sw := font.get_string_size(suffix, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x if amount != "" and suffix != "" else 0.0
	var nw := font.get_string_size(disabled_note, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x if note_shown() else 0.0
	var width: float = pw + (coin_size + 4 + aw + sw if amount != "" else 0) + nw
	var x: float = (size.x - width) / 2.0
	var h := font.get_height(fs)
	return {"prefix": Rect2(x, (size.y-h)/2.0, pw, h),
		"coin": Rect2(x+pw, (size.y-coin_size)/2.0, coin_size, coin_size),
		"amount": Rect2(x+pw+coin_size+4, (size.y-h)/2.0, aw, h),
		"suffix": Rect2(x+pw+coin_size+4+aw, (size.y-h)/2.0, sw, h),
		"note": Rect2(x + width - nw, (size.y-h)/2.0, nw, h), "width": width}

func _draw() -> void:
	var font := get_theme_font("font")
	var fs := get_theme_font_size("font_size")
	var rects := price_rects()
	var color := fg_disabled_color if disabled else fg_color
	var origin: Vector2 = rects["prefix"].position + Vector2(0, font.get_ascent(fs))
	draw_string(font, origin, prefix if amount != "" else text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, color)
	if amount != "":
		var cr: Rect2 = rects["coin"]
		var sh := coin_shadow()
		if sh["color"].a > 0.0:
			draw_circle(sh["center"], sh["radius"], sh["color"])
		var ring := coin_ring()
		if ring["color"].a > 0.0:
			draw_arc(ring["center"], ring["radius"], 0.0, TAU, 48, ring["color"], ring["width"], true)
		draw_texture_rect(UIArt.texture("icon-coins", float(coin_size) / 16.0), cr, false, COIN_DISABLED if disabled else Color.WHITE)
		draw_string(font, rects["amount"].position + Vector2(0, font.get_ascent(fs)), amount, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, color)
		if suffix != "":
			draw_string(font, rects["suffix"].position + Vector2(0, font.get_ascent(fs)), suffix, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, color)
	if note_shown():
		draw_string(font, rects["note"].position + Vector2(0, font.get_ascent(fs)), disabled_note, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, color)


## R9g14b3: the coin shadow drawn under the icon (radius = the drawn coin's radius). R9g14b5: none when disabled.
func coin_shadow() -> Dictionary:
	var cr: Rect2 = price_rects()["coin"]
	var c := coin_backing
	if disabled:
		c = Color.TRANSPARENT
	return {"center": cr.get_center() + Vector2(0, maxf(1.0, cr.size.y * COIN_SHADOW_DY)), "radius": cr.size.x * COIN_ART_RATIO * 0.5, "color": c}


## R9g14b4: the thin dark outline ring around the drawn coin (radius = the ring's centre line; outer = the drawn
## coin radius + width). R9g14b5: disabled = the pale coin_outline_disabled (none if coin_outline is transparent).
func coin_ring() -> Dictionary:
	var cr: Rect2 = price_rects()["coin"]
	var w := cr.size.x * COIN_OUTLINE_W
	var r := cr.size.x * COIN_ART_RATIO * 0.5
	var c := coin_outline
	if disabled:
		c = coin_outline_disabled if coin_outline.a > 0.0 else Color.TRANSPARENT
	return {"center": cr.get_center(), "radius": r + w * 0.5, "width": w, "outer": r + w, "color": c}

