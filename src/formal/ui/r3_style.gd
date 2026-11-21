extends RefCounted
## UI-IMPL-R3 S1: display-only look of the R3 main screen (dark slate chrome, rounded cards, tone
## colours for state with text) and the operating-clock theme rule. No world, save or market input.
## Colours sampled from the R3-income1 mockups (A-01 / A-06 / A-03 / SET-AUTO); the UI chrome stays
## the same dark slate by day and by night, only the map art follows the theme.

const C_BG := Color("#111a20")
const C_BAR := Color("#141e25")
const C_CARD := Color("#18232b")
const C_CARD_EDGE := Color("#2b3a44")
const C_TEXT := Color("#e8edf0")
const C_MUTED := Color("#9aa8b2")
const C_GOLD := Color("#e7b45a")
const TONE_BG := {"ok": Color("#16352b"), "warn": Color("#3d2c16"), "bad": Color("#3c1d1e"), "idle": Color("#1b2730")}
const TONE_EDGE := {"ok": Color("#3f7a5c"), "warn": Color("#b9813a"), "bad": Color("#c9605a"), "idle": Color("#334550")}
const TONE_TEXT := {"ok": Color("#8fdcaa"), "warn": Color("#f2b56b"), "bad": Color("#f39a92"), "idle": Color("#b9c4cc")}
## Income card background tones (A-01 green, A-06 red, waiting neutral).
const INCOME_BG := {"ok": Color("#1d3a33"), "warn": Color("#3a2f1c"), "bad": Color("#4a2224"), "idle": Color("#1d2c32")}

## Operating day: 06:00 <= hour < 18:00 is day (same boundaries as FieldView.theme_for_hour, but on
## the OPERATING clock, never the computer's clock).
const DAY_FROM_H := 6
const DAY_TO_H := 18


## Operating hour (0..23) at world time t; -1 when the clock cannot be read.
static func operating_hour(eco, t) -> int:
	if eco == null or typeof(t) != TYPE_INT or t < 0:
		return -1
	var cyc = eco.get("cycle_s")
	var off = eco.get("offset_s")
	if typeof(cyc) != TYPE_INT or typeof(off) != TYPE_INT or cyc <= 0:
		return -1
	return ((off + t) % cyc) / 60


## Auto theme: day/night from the operating clock; unreadable -> day (never the computer clock).
static func theme_for_operating(eco, t) -> String:
	var h := operating_hour(eco, t)
	if h < 0:
		return "day"
	return "day" if h >= DAY_FROM_H and h < DAY_TO_H else "night"


## Top-bar clock: "第 1 天 · 06:10 早高峰".
static func clock_text(eco, t: int) -> String:
	var minute: int = (eco.offset_s + t) % eco.cycle_s
	return "第 %d 天 · %02d:%02d %s" % [(eco.offset_s + t) / eco.cycle_s + 1, minute / 60, minute % 60,
		eco.phases[eco.phase_index(t)]["name"]]


static func flat(bg: Color, edge: Color, s: float, radius := 8, pad := Vector4(12, 10, 12, 10), border := 1) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = bg
	b.border_color = edge
	b.set_border_width_all(maxi(1, roundi(border * s)))
	b.set_corner_radius_all(roundi(radius * s))
	b.content_margin_left = roundi(pad.x * s)
	b.content_margin_top = roundi(pad.y * s)
	b.content_margin_right = roundi(pad.z * s)
	b.content_margin_bottom = roundi(pad.w * s)
	b.anti_aliasing = true
	return b


## UI-IMPL-R3 R9c / R9g (R9d3 §1.3 style values; shared by day and night). R9g draws the design's two-stop
## vertical gradients with GradBox (A3a P2-01); the single colours below are the R9c midpoints (kept for callers).
const C_CARD_R9 := Color("#172630")
const C_CARD_EDGE_R9 := Color("#344C56")
const C_INCOME_R9 := Color("#1d3434")
const C_INCOME_EDGE_R9 := Color("#496B66")
const C_NODE := {"ok": [Color("#19352D"), Color("#527467"), Color("#A8D6B4")], "bad": [Color("#3B2528"), Color("#BD7064"), Color("#BD7064")],
	"warn": [Color("#3F3423"), Color("#C79B59"), Color("#C79B59")]}
const C_BTN := [Color("#1b2c34"), Color("#3C535B"), Color("#D8E6E9")]
const C_PRIMARY := [Color("#e1aa5e"), Color("#EDBD77"), Color("#241C12")]
const C_PRIMARY_OFF := [Color("#665139"), Color("#81704F"), Color("#C4B28E")]
const C_NAV_ON := [Color("#213039"), Color("#E5B16D"), Color("#EFBD76")]
const GradBox = preload("res://src/formal/ui/grad_box.gd")
const G_CARD := [Color("#1A2A32"), Color("#13222A")]
const G_INCOME := [Color("#223C38"), Color("#172B30")]
const G_BTN := [Color("#20323B"), Color("#17262E")]
const G_PRIMARY := [Color("#EDBA70"), Color("#D59A4B")]


## Rounded box with a vertical gradient (top -> bottom), 1 px border, padding (l, t, r, b) x s.
static func grad(top: Color, bottom: Color, edge: Color, s: float, radius := 8, pad := Vector4(12, 10, 12, 10), border := 1):
	var b = GradBox.new()
	b.bg_color = top
	b.bg_bottom = bottom
	b.border_color = edge
	b.border = maxi(1, roundi(border * s))
	b.radius = roundi(radius * s)
	b.content_margin_left = roundi(pad.x * s)
	b.content_margin_top = roundi(pad.y * s)
	b.content_margin_right = roundi(pad.z * s)
	b.content_margin_bottom = roundi(pad.w * s)
	return b


## Card: radius 9, 1 px #344C56, padding 12 (compact = 9, the A-02 / A-03 cards).
static func card(node: Control, s: float, _night := false, compact := false) -> void:
	var p := 9 if compact else 12
	node.add_theme_stylebox_override("panel", grad(G_CARD[0], G_CARD[1], C_CARD_EDGE_R9, s, 9, Vector4(p, p, p, p)))


## Path node: radius 6; ok / missing (bad) / risk (warn) per R9d3 §1.3; other tones keep the earlier colours.
static func tone_box(tone: String, s: float, _night := false) -> StyleBoxFlat:
	if C_NODE.has(tone):
		return flat(C_NODE[tone][0], C_NODE[tone][1], s, 6, Vector4(4, 3, 4, 3))
	return flat(TONE_BG.get(tone, TONE_BG["idle"]), TONE_EDGE.get(tone, TONE_EDGE["idle"]), s, 6, Vector4(4, 3, 4, 3))


## Income card: radius 7, padding 9 / 11, border #496B66 (warn / bad keep their state colours).
static func income_box(tone: String, s: float) -> StyleBox:
	if tone in ["ok", "idle", "bad"]:
		# R9d4 §4 surface.income / surface.income-error: local (0, 0.32) -> (1, 0.68), clamped outside.
		var ok := tone != "bad"
		var b = grad(G_INCOME[0] if ok else Color("#4C2E2C"), G_INCOME[1] if ok else Color("#30232A"), C_INCOME_EDGE_R9 if ok else Color("#B46E60"), s, 7, Vector4(11, 9, 11, 9))
		b.grad_from = Vector2(0, 0.32)
		b.grad_to = Vector2(1, 0.68)
		return b
	return flat(INCOME_BG.get(tone, INCOME_BG["idle"]), TONE_EDGE.get(tone, TONE_EDGE["idle"]).darkened(0.25), s, 7, Vector4(11, 9, 11, 9))


## Normal button (radius 6, 1 px #3C535B, text #D8E6E9 regular).
static func button(b: Button, s: float, pad := Vector4(10, 4, 10, 4)) -> void:
	for slot in ["normal", "hover", "pressed", "hover_pressed", "focus", "disabled"]:
		# R9d4 §4 button.normal: hover = white 6 % + border #A1B9BC; pressed = black 10 %; focus = 2 px #F4D99F
		# ring 2 px outside; disabled = fill #18262C, border #36484E, text #81979D (no whole-control opacity).
		var st = grad(G_BTN[0], G_BTN[1], C_BTN[1], s, 6, pad)
		if slot == "hover":
			st.overlay = Color(1, 1, 1, 0.06); st.border_color = Color("#A1B9BC")
		elif slot in ["pressed", "hover_pressed"]:
			st.overlay = Color(0, 0, 0, 0.10)
		elif slot == "focus":
			st.draw_center = false; st.border_color = Color("#F4D99F"); st.border = maxi(1, roundi(2 * s)); st.ring_outset = 2.0 * s
		elif slot == "disabled":
			st.bg_color = Color("#18262C"); st.bg_bottom = Color("#18262C"); st.border_color = Color("#36484E")
		b.add_theme_stylebox_override(slot, st)
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(k, C_BTN[2])
	b.add_theme_color_override("font_disabled_color", Color("#81979D"))


## Primary button (gold #EDBA70→#D59A4B, border #EDBD77, text #241C12 semibold); disabled = dark gold
## (fill #665139, border #81704F, text #C4B28E), no whole-control opacity. Disabled stays non-executable.
static func primary(b: Button, s: float, pad := Vector4(10, 4, 10, 4)) -> void:
	for slot in ["normal", "hover", "pressed", "hover_pressed", "focus"]:
		var st = grad(G_PRIMARY[0], G_PRIMARY[1], C_PRIMARY[1], s, 6, pad)
		if slot == "hover":
			st.overlay = Color(1, 1, 1, 0.06); st.border_color = Color("#FFD99A")
		elif slot in ["pressed", "hover_pressed"]:
			st.overlay = Color(0, 0, 0, 0.10)
		elif slot == "focus":
			st.draw_center = false; st.border_color = Color("#F4D99F"); st.border = maxi(1, roundi(2 * s)); st.ring_outset = 2.0 * s
		b.add_theme_stylebox_override(slot, st)
	b.add_theme_stylebox_override("disabled", flat(C_PRIMARY_OFF[0], C_PRIMARY_OFF[1], s, 6, pad))
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(k, C_PRIMARY[2])
	b.add_theme_color_override("font_disabled_color", C_PRIMARY_OFF[2])
	b.add_theme_font_override("font", bold(b.get_theme_default_font()))


## R9g-2: a font with a tighter line box (−20 % of fs above and below), glyph size unchanged (R9b LAY-01 rule).
static func tight(f: Font, fs: int) -> Font:
	var fv := FontVariation.new()
	fv.base_font = f
	fv.spacing_top = -roundi(fs * 0.2)
	fv.spacing_bottom = -roundi(fs * 0.2)
	return fv


## R9g-2: vertical content padding px on every slot of a button (fixed-height rows keep their height).
static func pad_y(b: Button, px: int) -> void:
	for slot in ["normal", "hover", "pressed", "hover_pressed", "focus", "disabled"]:
		if b.has_theme_stylebox_override(slot):
			var st: StyleBox = b.get_theme_stylebox(slot).duplicate()
			st.content_margin_top = px
			st.content_margin_bottom = px
			b.add_theme_stylebox_override(slot, st)


static func _shade(c: Color, amt: float) -> Color:
	return c.lightened(amt) if amt > 0 else (c.darkened(-amt) if amt < 0 else c)


static func tone_text(tone: String, strong: bool) -> Color:
	if tone == "ok":
		return C_TEXT if strong else TONE_TEXT["ok"]
	return TONE_TEXT.get(tone, C_MUTED) if not strong or tone != "idle" else C_TEXT


static func arrow_color(tone: String) -> Color:
	return TONE_EDGE["bad"] if tone == "bad" else Color("#7fa9a0")


static func heading(l: Label, s: float) -> void:
	l.add_theme_font_size_override("font_size", roundi(15 * s))
	l.add_theme_color_override("font_color", C_TEXT)


static func muted(l: Label, s: float, size := 12) -> void:
	l.add_theme_font_size_override("font_size", roundi(size * s))
	l.add_theme_color_override("font_color", C_MUTED)


## R9g14b6: the bundled faces (Source Han Sans CN 2.005R, SIL OFL 1.1; licenses/SourceHanSans/LICENSE.txt).
## Regular is the default font of every Control (install_fonts(), called by FormalMain._init); Medium is the 600 role.
## Not project.godot gui/theme/custom_font: a fresh checkout's first editor import reads that setting before the font
## is imported and logs "Error loading custom project font" (the suite's import error gate rejects it).
const FONT_REGULAR := "res://assets/formal/fonts/SourceHanSansCN-Regular.otf"
const FONT_MEDIUM := "res://assets/formal/fonts/SourceHanSansCN-Medium.otf"
static var _regular: Font
static var _medium: Font


## R9g14b6: make the bundled faces the engine defaults for this process — the default theme's default font (every
## Label / Button / LineEdit / RichTextLabel / tooltip without its own font override), RichTextLabel's explicit
## bold / italics / mono variants, and ThemeDB.fallback_font. No system font is the primary face; the FontFile's
## allow_system_fallback (Godot default) only serves glyphs the face lacks. Idempotent.
static func install_fonts() -> void:
	var dt := ThemeDB.get_default_theme()
	if dt.default_font != regular():
		dt.default_font = regular()
	for k in ["bold_font", "bold_italics_font"]:
		dt.set_font(k, "RichTextLabel", bold(null))
	for k in ["italics_font", "mono_font"]:
		dt.set_font(k, "RichTextLabel", regular())
	ThemeDB.fallback_font = regular()


## The bundled regular face (the default font after install_fonts()).
static func regular() -> Font:
	if _regular == null:
		_regular = load(FONT_REGULAR)
	return _regular


## The 600 role. R9g-2 (R9d4 §4): no synthetic bold. R9g14b6: a real face — Source Han Sans CN Medium (500),
## user decision 2026-11-09 (Medium, not Bold). `base` is kept for the callers' signature and is not used.
static func bold(_base: Font) -> Font:
	if _medium == null:
		_medium = load(FONT_MEDIUM)
	return _medium


static var _trimmed := {}
## R9g14b6: the bundled regular (or Medium) face with a line box `top` / `bottom` px shorter. Source Han Sans' line box is
## 1–2 px taller than the old default face's at 12–21 px; fixed-count stacks (rail items, help topic rows) use this
## to keep their old envelope. Glyph size unchanged (R9b LAY-01 rule).
static func trimmed(top: int, bottom: int, medium := false) -> Font:
	var k := Vector3i(top, bottom, 1 if medium else 0)
	if not _trimmed.has(k):
		var fv := FontVariation.new()
		fv.base_font = bold(null) if medium else regular()
		fv.spacing_top = -top
		fv.spacing_bottom = -bottom
		_trimmed[k] = fv
	return _trimmed[k]


static var _half_dot: Font
## R9g14b6: Source Han Sans CN draws "·" U+00B7 full-width (1 em; the old default face drew it ~0.3 em). For a
## short metadata line without CJK punctuation (build card "1,400 · 2×2 · 3格 · 可建造") the OpenType `halt`
## feature draws "·" half-width so the line stays inside its card. `halt` also halves CJK punctuation, so it is
## only used on such lines, never as the default face. Glyph size is unchanged.
static func half_dot() -> Font:
	if _half_dot == null:
		var fv := FontVariation.new()
		fv.base_font = regular()
		fv.opentype_features = {TextServerManager.get_primary_interface().name_to_tag("halt"): 1}
		_half_dot = fv
	return _half_dot


## R9g14b7 (B1) / R9g14b8 (W1): Chinese line breaking for wrapped player text, to the 2026-11-09 standard
## (decisions/2026-11-08-r9g14-followups-offscreen-render.md §12.2): a break between two ideographs is normal
## Chinese typesetting and allowed; only (1) no closing / middle punctuation, "×" or "→" at a line start, (2) a
## number never leaves its unit, (3) Latin words and digit strings stay whole, (4) no ≥ 2-character ragged line
## end made by a large unbreakable unit. The labels that use it wrap with AUTOWRAP_WORD_SMART (ICU UAX #14: no
## closing CJK punctuation at a line start, Latin words / numbers kept whole); `cjk()` adds, on the text itself:
##  - a number and its unit stay together: the space between becomes NBSP (no space: WJ) and a unit of several
##    characters is joined inside with U+2060 (WORD JOINER, zero width) — CJK_UNITS only, real units;
##  - "×" and "→" never start a line (WJ before; a plain space before them becomes NBSP); a "×" followed by a digit
##    allows a break after it (U+200B), so "价×10%×剩余" is not one ~4-character unbreakable block (the line
##    ends with "×", the next starts with the number — neither is a rule break);
##  - a range "A–Z" / "F01–F06" / "06:00–18:00" stays whole (WJ after the en dash, which ICU may break after).
## b8: the b7 CJK_WORDS list (words joined so they never split) is gone: it made 4–7 character unbreakable units
## and the ragged line ends of SET-DAY / SET-NIGHT / 12SLOT-settings, and only moved splits elsewhere.
## Idempotent. It changes no character the player sees; WJ / ZWSP are zero width, NBSP is a space. Not used for
## fill-justified text, single-line labels or the map.
## Units after a number, longest first ("1440 经营秒", "10 寿命秒", "120 研究点", "2000 金币", "100 热量", "350 毫秒",
## "0 电量/秒", "10 秒", "3 段", "1000 mE", "1 E"). Not 经营 / 寿命 on their own: "10 秒寿命" is 10 秒 + a noun.
const CJK_UNITS := ["经营秒", "寿命秒", "研究点", "科研点", "电量/秒", "分钟", "小时", "毫秒", "像素", "金币", "热量",
	"秒", "天", "格", "台", "座", "个", "段", "次", "种", "倍", "代", "mE", "E"]
const WJ := "⁠"
const NBSP := " "
const ZWSP := "​"
static var _cjk_re: Array = []


## R9g14b8: the regex source of a number + unit: "[digit](space | NBSP | WJ)?unit", the unit's characters
## optionally joined by WJ, a Latin unit not followed by a letter. Shared with the tests.
static func unit_pattern() -> String:
	var alts: Array = []
	for u in CJK_UNITS:
		var chars: Array = []
		for c in u:
			chars.append(c)
		alts.append("\\x{2060}?".join(PackedStringArray(chars)) + ("(?![A-Za-z])" if u.is_valid_identifier() else ""))
	return "([0-9])([ \\x{00a0}\\x{2060}]?)(%s)" % "|".join(alts)


static func cjk(t: String) -> String:
	if _cjk_re.is_empty():
		_cjk_re = [RegEx.create_from_string(unit_pattern()),
			RegEx.create_from_string(" (?=[×→])"), RegEx.create_from_string("(?<=[^\\x{2060}\\x{00a0}\\s])(?=[×→])"),
			RegEx.create_from_string("(?<=[A-Za-z0-9])–(?=[A-Za-z0-9])"), RegEx.create_from_string("×(?=[0-9])")]
	var out := ""
	var at := 0
	for m in _cjk_re[0].search_all(t):
		var unit: String = m.get_string(3).replace(WJ, "")
		out += t.substr(at, m.get_start() - at) + m.get_string(1) + (WJ if m.get_string(2) in ["", WJ] else NBSP) \
			+ WJ.join(PackedStringArray(Array(unit.split("", false))))
		at = m.get_end()
	t = out + t.substr(at)
	t = _cjk_re[1].sub(t, NBSP, true)
	t = _cjk_re[2].sub(t, WJ, true)
	t = _cjk_re[3].sub(t, "–" + WJ, true)
	t = _cjk_re[4].sub(t, "×" + ZWSP, true)
	return t


## R9g14b7 (B1): a wrapped label that follows the cjk() rules (word-bound ICU wrapping instead of arbitrary
## per-character breaks). Returns the label.
const CjkLayout = preload("res://src/formal/ui/cjk_layout.gd")


static func cjk_wrap(l: Label) -> Label:
	CjkLayout.attach(l, cjk)
	return l


## Tail protection is paired with a measured consumer, never added blindly to every raw cjk string.
static func cjk_text(l: Label, text: String) -> void:
	cjk_wrap(l)
	CjkLayout.set_text(l, cjk(text))


## R9g14b7: the visible text without the zero-width joins cjk() adds (for comparisons with plain copy).
static func plain(t: String) -> String:
	return t.replace(WJ, "").replace(NBSP, " ").replace("\u200b", "")


## R9g14b7 / R9g14b8 (B2): the R9d4 first-screen whole-line rule for a scroll area — at scroll 0 the last visible text
## line (Labels: each wrapped line; Buttons: the whole button) is either complete or not shown at all; and at the end
## of the scroll range the first visible line is complete too (12SLOT-locate). Font size and content are unchanged;
## the area still scrolls to everything.
## b8 root cause of the b7 half lines (probe batch-8 report §B2): b7 gave the ScrollContainer's own "panel" stylebox a
## bottom margin, but Godot clips a ScrollContainer's content at the control's full rect, not at the panel's content
## rect — the margin only shortened the scroll page while the cut line still drew in the margin strip (the b7 check
## measured "size − margin" and passed). b8 puts the scroll area in a MarginContainer ("clip"; it takes the area's
## place, name and size flags, so a TabContainer tab keeps its title) whose bottom margin makes the ScrollContainer's
## own rect — its real clip edge — end on the last whole line. The panel bottom margin now only pads the scroll range so
## that the last scroll position starts on a whole line. Recomputed (deferred) when the area or its content changes
## size or the area is shown. Idempotent per scroll container; call it after adding `sc` to its parent.
static func whole_lines(sc: ScrollContainer) -> void:
	if sc.has_meta("whole_lines"):
		return
	sc.set_meta("whole_lines", 0.0)
	var clip := MarginContainer.new()
	clip.set_meta("whole_lines_clip", true)
	clip.mouse_filter = Control.MOUSE_FILTER_PASS
	for k in ["margin_left", "margin_top", "margin_right", "margin_bottom"]:
		clip.add_theme_constant_override(k, 0)
	var p := sc.get_parent()
	if p != null:
		var idx := sc.get_index()
		p.remove_child(sc)
		clip.name = sc.name
		p.add_child(clip)
		p.move_child(clip, idx)
	clip.add_child(sc)
	_whole_lines_flags(clip, sc)
	# A bound static callable (not a lambda): a deferred call queued just before the area is freed gets an invalid
	# instance (checked in whole_lines_fit) instead of the engine's "Lambda capture ... was freed" error.
	var f := whole_lines_fit.bind(sc)
	clip.resized.connect(f, CONNECT_DEFERRED)
	sc.visibility_changed.connect(f, CONNECT_DEFERRED)  # a hidden tab measures nothing; refit when shown
	sc.sort_children.connect(f, CONNECT_DEFERRED)  # content minimum size / text changes re-sort the area


static func _whole_lines_flags(clip: Control, sc: Control) -> void:
	clip.size_flags_horizontal = sc.size_flags_horizontal
	clip.size_flags_vertical = sc.size_flags_vertical
	clip.size_flags_stretch_ratio = sc.size_flags_stretch_ratio


## R9g14b7 (B2): the text-line / button boxes of a scroll area's content, [top, bottom] from the content's top.
## b8: a label's lines are placed by its vertical alignment inside its box (centred chip labels); a small leaf card
## (a PanelContainer with no nested panel and at most two text lines — the 供电路径 node chips) is one unit like a
## button, so a chip row is whole or hidden (FLOW-CANCEL-REPAIR 1920@150 cut the 接入 / 配电 / 降压 chips).
## R9g14b10 (B1, batch-12 b / decision §16-2): cards. A drawn card (`whole_line_cards`) adds one unit, its head = top
## border + top padding + the first text line (to that line's ink bottom): the head is whole on screen or the card is not
## shown at all, so no bare card edge peeks in (FLOW-CANCEL-REPAIR 1280@100 / 125). A node may add its own units with
## `whole_line_units() -> Array` of global [top, bottom] (SupplyPath: a connector arrow belongs to the row after it, so
## the second node row's unit starts at the first row's bottom — the ↓ arrow is never shown without that row).
static func whole_line_boxes(sc) -> Array:
	var out: Array = []
	if sc.get_child_count() == 0 or not sc.get_child(0) is Control:
		return out
	var content: Control = sc.get_child(0)
	var y0: float = content.get_global_rect().position.y
	for n in [content] + content.find_children("*", "", true, false):
		if n is Control and n != content and n.is_visible_in_tree() and n.has_method("whole_line_units"):
			for u in n.whole_line_units():
				out.append([u[0] - y0, u[1] - y0])
		if n is PanelContainer and n != content and n.is_visible_in_tree() and _leaf_chip(n):
			var pt: float = n.get_global_rect().position.y - y0
			out.append([pt, pt + n.size.y])
			continue
		if n is PanelContainer and n != content and n.is_visible_in_tree() and _drawn_card(n):
			var head := card_head(n)
			if head.y > head.x:
				out.append([head.x - y0, head.y - y0])
		if not (n is Label or n is Button) or not n.is_visible_in_tree():
			continue
		var top: float = n.get_global_rect().position.y - y0
		if n is Button:
			out.append([top, top + n.size.y])
			continue
		var l: Label = n
		if l.text == "" or l.get_parent() is Button:
			continue
		for b in label_line_boxes(l):
			out.append([b[0] - y0, b[1] - y0])
	return out


## R9g14b10: the global [top, bottom] ink box of every visible line of a label (b8 line placement, b9 ink band).
static func label_line_boxes(l: Label) -> Array:
	var out: Array = []
	var top: float = l.get_global_rect().position.y
	var sb := l.get_theme_stylebox("normal")
	var mt: float = sb.get_margin(SIDE_TOP) if sb != null else 0.0
	var mb: float = sb.get_margin(SIDE_BOTTOM) if sb != null else 0.0
	var lh: float = l.get_line_height()
	var step: float = lh + l.get_theme_constant("line_spacing")
	var nl: int = l.get_visible_line_count()
	var free: float = maxf(0.0, l.size.y - mt - mb - (nl * step - l.get_theme_constant("line_spacing")))
	var t0: float = top + mt + (free * 0.5 if l.vertical_alignment == VERTICAL_ALIGNMENT_CENTER else (free if l.vertical_alignment == VERTICAL_ALIGNMENT_BOTTOM else 0.0))
	var band := ink_band(l)
	for i in nl:
		out.append([t0 + i * step + band.x, t0 + i * step + band.y])
	return out


## R9g14b10 (B1): a PanelContainer that draws a card (a visible background / border), not a leaf chip.
static func _drawn_card(p: PanelContainer) -> bool:
	var sb := p.get_theme_stylebox("panel")
	return sb != null and not sb is StyleBoxEmpty and p.self_modulate.a > 0.0 and not _leaf_chip(p)


## R9g14b10 (B1): the drawn cards inside a whole-line area's content (global rects), for the fit and the tests.
static func whole_line_cards(sc) -> Array:
	var out: Array = []
	if sc.get_child_count() == 0 or not sc.get_child(0) is Control:
		return out
	for n in sc.get_child(0).find_children("*", "PanelContainer", true, false):
		if n.is_visible_in_tree() and _drawn_card(n):
			out.append(n)
	return out


## R9g14b10 (B1): a card's head, global [top, bottom]: from the card's top (border + padding) to the ink bottom of its
## first visible text line; a card without text: the whole card. x == y when nothing is visible.
static func card_head(p: Control) -> Vector2:
	var g := p.get_global_rect()
	for n in p.find_children("*", "", true, false):
		if not n is Control or not n.is_visible_in_tree():
			continue
		if n is Button:
			return Vector2(g.position.y, minf(g.end.y, n.get_global_rect().end.y))
		if n is Label and n.text.strip_edges() != "" and not n.get_parent() is Button:
			var lines := label_line_boxes(n)
			if not lines.is_empty():
				return Vector2(g.position.y, minf(g.end.y, lines[0][1]))
	return Vector2(g.position.y, g.end.y)


## R9g14b9 (R1, C2-R9g14B8-FCR-1280-150-PROGRESS-HIDDEN; probe batch-9 report §R1): the drawn part of one text line of
## a label, [top, bottom] from the line's top. b8 used the font's whole line box (ascent + descent): FLOW-CANCEL-REPAIR
## 1280@150 维修进度 (21 px, line box 32 = 25 + 7) had its glyph ink 6–29 px into the line and the clip edge 29 px in, so
## a line whose glyphs were all on screen (b7 screenshot) was hidden for the 3 px empty descent strip under them. The
## band is the union of the shaped glyph rects of the label's text (TextServer glyph offset / size, incl. fallback faces,
## relative to the baseline at the font ascent), so it never under-reports ink; empty text = the line box.
static var _ink_cache := {}
static func ink_band(l: Label) -> Vector2:
	var lh: float = l.get_line_height()
	var font: Font = l.get_theme_font("font")
	var fs: int = l.get_theme_font_size("font_size")
	# A MoneyLabel draws through its own rich text with inline coin icons: keep its whole line box.
	if font == null or l.text.strip_edges() == "" or l.get("rich") != null:
		return Vector2(0.0, lh)
	var key := "%d|%d|%s" % [font.get_instance_id(), fs, l.text]
	if _ink_cache.has(key):
		return _ink_cache[key]
	var ts := TextServerManager.get_primary_interface()
	var tl := TextLine.new()
	tl.add_string(l.text.replace("\n", " "), font, fs)
	var asc: float = tl.get_line_ascent()
	var top := INF
	var bot := -INF
	for g in ts.shaped_text_get_glyphs(tl.get_rid()):
		if g["font_rid"] == RID():
			continue
		var gs := Vector2i(g["font_size"], 0)
		var sz: Vector2 = ts.font_get_glyph_size(g["font_rid"], gs, g["index"])
		if sz.y <= 0.0:
			continue  # spaces and other blank glyphs
		var oy: float = ts.font_get_glyph_offset(g["font_rid"], gs, g["index"]).y + g["offset"].y
		top = minf(top, oy)
		bot = maxf(bot, oy + sz.y)
	var band := Vector2(0.0, lh) if top == INF else Vector2(floorf(asc + top), ceilf(asc + bot))
	if _ink_cache.size() > 4096:
		_ink_cache.clear()
	_ink_cache[key] = band
	return band


static func _leaf_chip(p: PanelContainer) -> bool:
	if p.find_children("*", "PanelContainer", true, false).any(func(c): return c.is_visible_in_tree()):
		return false
	var lines := 0
	for l in p.find_children("*", "Label", true, false):
		if l.is_visible_in_tree() and l.text != "":
			lines += maxi(1, l.get_visible_line_count())
	return lines >= 1 and lines <= 2


## R9g14b7 / b8 (B2): apply the whole-line rule now; returns the bottom margin (px) given to the clip (the strip
## below the ScrollContainer, i.e. below its last whole first-screen line).
static func whole_lines_fit(sc) -> float:  # untyped: a queued call may carry a freed instance
	if not is_instance_valid(sc) or not sc is ScrollContainer or sc.get_child_count() == 0:
		return 0.0
	var clip = sc.get_parent()
	if not (clip is MarginContainer and clip.has_meta("whole_lines_clip")) or not sc.is_visible_in_tree():
		return float(sc.get_meta("whole_lines", 0.0))
	_whole_lines_flags(clip, sc)
	var view: float = clip.size.y
	var fit := whole_lines_measure(sc, view)
	var margin: float = fit.x
	var pad: float = fit.y
	if absf(margin - float(sc.get_meta("whole_lines", -1.0))) >= 0.5 or absf(pad - float(sc.get_meta("whole_lines_pad", -1.0))) >= 0.5:
		sc.set_meta("whole_lines", margin)
		sc.set_meta("whole_lines_pad", pad)
		clip.add_theme_constant_override("margin_bottom", int(margin))
		var st := StyleBoxEmpty.new()
		st.content_margin_bottom = pad
		sc.add_theme_stylebox_override("panel", st)
	return margin


## R3 top-bar chip on a Label already carrying ui_art.label_icon: an 18*s icon at the left, thin border
## and rounded corners (framed = false: no box, plain text with a 16*s icon). Keeps the Label, its text,
## its UIResourceIcon child and the ui_icon meta.
static func chip(l: Label, s: float, framed := true) -> void:
	var px := 18.0 if framed else 16.0
	var icon := l.get_node_or_null("UIResourceIcon") as TextureRect
	if icon != null:
		icon.offset_left = (10 if framed else 0) * s
		icon.offset_right = icon.offset_left + px * s
		icon.offset_top = -px * 0.5 * s
		icon.offset_bottom = px * 0.5 * s
	var lead := 0.0
	if icon != null and icon.visible:
		lead = (10.0 + px + 6.0) * s if framed else (px + 6.0) * s
	elif framed:
		lead = 12.0 * s
	var box: StyleBox
	if framed:
		var f := flat(C_CARD, Color("#2f3f49"), s, 8, Vector4(0, 4, 12, 4))
		f.content_margin_left = lead
		box = f
	else:
		box = StyleBoxEmpty.new()
		box.content_margin_left = lead
	l.add_theme_stylebox_override("normal", box)
	l.custom_minimum_size.y = roundi((34 if framed else 24) * s)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", roundi((15 if framed else 13) * s))
	l.add_theme_color_override("font_color", C_TEXT if framed else C_MUTED)


## Measure the existing endpoint rule without requiring a particular wrapper node.
## Callers apply x as real clip-edge inset and y as end-of-range padding.
static func whole_lines_measure(sc: ScrollContainer, view: float, units: Array = []) -> Vector2:
	var content: Control = sc.get_child(0)
	var boxes := whole_line_boxes(sc)
	boxes.append_array(units)
	var cut: float = view
	if content.size.y > view + 0.5:
		var moved := true
		while moved:
			moved = false
			for b in boxes:
				if b[0] < cut - 0.5 and b[1] > cut + 0.5:
					cut = b[0]
					moved = true
		if cut <= 0.0:
			cut = view
		# R9g14b10 (B1 rule 4): a card cut by the edge ends at the ink bottom of its last visible unit, open below — no
		# empty strip of card background (the gap before the hidden unit) and no bottom border (the card's own border is
		# below the clip edge, never drawn).
		var cy0: float = content.get_global_rect().position.y
		for card in whole_line_cards(sc):
			var cg: Rect2 = card.get_global_rect()
			if cg.position.y - cy0 < cut - 0.5 and cg.end.y - cy0 > cut + 0.5:
				var last := cg.position.y - cy0
				for b in boxes:
					if b[1] <= cut + 0.5 and b[1] > last:
						last = b[1]
				cut = minf(cut, ceilf(last))
	# Explicit indivisible rows also include their background; card ink trimming
	# may not cut back into a previously complete row. Default callers add no units.
	var trim_units := true
	while trim_units:
		trim_units = false
		for unit in units:
			if unit[0] < cut - 0.5 and unit[1] > cut + 0.5:
				cut = unit[0]
				trim_units = true
	var margin: float = floorf(view - cut)
	# End of the scroll range: the page is (view − margin − pad), so the last position starts at content − page.
	var h: float = view - margin
	var pad: float = 0.0
	if content.size.y > h + 0.5:
		var top: float = content.size.y - h
		var moved2 := true
		while moved2:
			moved2 = false
			for b in boxes:
				if b[0] < top + pad - 0.5 and b[1] > top + pad + 0.5:
					pad = b[1] - top
					moved2 = true
		pad = ceilf(pad)
	return Vector2(margin, pad)
