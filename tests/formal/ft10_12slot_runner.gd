extends "res://tests/formal/ft10_s_runner.gd"
## FT-10 12-slot UI matrix (test-only; task R/tasks/FT10-12slot-dispatch.md).
## The real formal main in a SubViewport on pinned clocks, one engine. 1280x720 / 1920x1080 x UI
## 100 / 125 / 150 % x day / night = 12 slots. The scale and theme are applied through the host's
## session-settings panel (SettingsPanel.scale_buttons / theme_buttons -> _on_settings_scale /
## _on_settings_theme), never by writing a theme constant. Each slot covers the entry card, the
## settings panel (open / scale / theme / defaults / Esc), the tutorial panel with the TUT-08
## review (scroll top and the six 定位 buttons on-screen at the bottom), help H01..H14 (body,
## anchors, return, Esc stack) and the modal arbitration with an information page, the layout
## draft, a confirmation and a recovery card. Read-only UI: the world payload, saved seq, cash
## events, observation id and tutorial view stay the same; the save-root tree (names + SHA256)
## stays the same; no settings / .cfg file appears in the save root or the default root.
## Shots (--job=shots, windowed): 5 PNG per slot (settings, entry card, tutorial, locate, help).
## Run: Godot --headless --path <worktree> --script tests/formal/ft10_12slot_runner.gd ++ \
##        --scratch=<abs> --out=<abs> [--job=matrix]
##      Godot --path <worktree> --script tests/formal/ft10_12slot_runner.gd ++ --job=shots \
##        --scratch=<abs> --out=<abs> --screens=<abs inside out dir>

const LayoutDialogM = preload("res://src/formal/ui/layout_dialog.gd")
const LayoutSpecM = preload("res://src/formal/ui/layout_spec.gd")
const SlotSaveRoot = preload("res://src/formal/save/save_root.gd")
const MenuArt = preload("res://src/formal/ui/menu_art.gd")

const SLOT_WINDOWS := [Vector2i(1280, 720), Vector2i(1920, 1080)]
const SLOT_SCALES := [100, 125, 150]
const SLOT_THEMES := ["day", "night"]

var matrix_records: Array = []
var default_names0: Array = []


func _initialize() -> void:
	var out := ""
	var job_ := "matrix"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
		elif a.begins_with("--scratch="): scratch = a.substr(10)
		elif a.begins_with("--screens="): screens = a.substr(10)
		elif a.begins_with("--job="): job_ = a.substr(6)
	_run_matrix(out, job_)


func _run_matrix(out: String, job_: String) -> void:
	var t0 := Time.get_ticks_msec()
	cur = "FT10-12SLOT-00"
	if not ok("absolute scratch", scratch.is_absolute_path(), scratch):
		_finish(out, t0)
		return
	if not ok("bounded job", job_ in ["matrix", "shots"], job_):
		_finish(out, t0)
		return
	cat = Catalog.load_dir()["catalog"]
	eco = Econ.load_dir()["eco"]
	await process_frame
	await process_frame
	var take: bool = job_ == "shots"
	if take and not ok("screens inside output", screens.is_absolute_path() and screens.begins_with(out.get_base_dir() + "/"), screens):
		_finish(out, t0)
		return
	if take:
		DirAccess.make_dir_recursive_absolute(screens)
		# Test-only hard stop: a windowed run must never hang past ten minutes; the watchdog records a
		# FAIL exit instead of leaving an unbounded Godot process.
		var watchdog := create_timer(600.0)
		watchdog.timeout.connect(func():
			print("FT10_12SLOT shots watchdog: 600 s elapsed without exit; quitting FAIL")
			quit(2))
	default_names0 = settings_names(SlotSaveRoot.resolve(PackedStringArray())["root"])
	eq("default root holds no settings / cfg name before the matrix", default_names0, [])
	for win in SLOT_WINDOWS:
		for pct in SLOT_SCALES:
			for theme_ in SLOT_THEMES:
				await one_slot(win, pct, theme_, take)
	eq("twelve slots ran", matrix_records.size(), 12)
	if take:
		ok("at least four screenshots per slot", shots.size() >= 12 * 4, shots.size())
		var f := FileAccess.open(out.get_base_dir().path_join("shots.json"), FileAccess.WRITE)
		f.store_string(JSON.stringify(shots, "  "))
		f.close()
	var mf := FileAccess.open(out.get_base_dir().path_join("matrix.json"), FileAccess.WRITE)
	mf.store_string(JSON.stringify(matrix_records, "  "))
	mf.close()
	check_no_settings_io()
	await unmount_fm()
	_finish(out, t0)


# ---------------------------------------------------------------- helpers


func rect_data(r: Rect2) -> Dictionary:
	return {"x": r.position.x, "y": r.position.y, "w": r.size.x, "h": r.size.y}


func focus_record() -> Dictionary:
	var f := focus_owner()
	if f == null:
		return {"path": "", "key": "", "rect": {}, "inside": false}
	return {"path": str(f.get_path()), "key": f.get_meta("focus_key", ""), "rect": rect_data(f.get_global_rect()),
		"inside": inside(f)}


func visible_controls(n: Node, out: Array) -> void:
	if n is Control and not n.is_visible_in_tree():
		return
	if n is Label or n is BaseButton:
		out.append(n)
	for c in n.get_children():
		visible_controls(c, out)


func clipped_texts(root: Node) -> Array:
	var out: Array = []
	var labels: Array = []
	_labels(root, labels)
	for l in labels:
		if l.is_visible_in_tree() and not unclipped(l):
			out.append({"path": str(l.get_path()), "need": [l.get_combined_minimum_size().x, l.get_combined_minimum_size().y],
				"size": [l.size.x, l.size.y], "text": l.text})
	var controls: Array = []
	visible_controls(root, controls)
	for c in controls:
		if c is BaseButton:
			var need: Vector2 = c.get_combined_minimum_size()
			if c.size.x + 0.5 < need.x or c.size.y + 0.5 < need.y:
				out.append({"path": str(c.get_path()), "need": [need.x, need.y], "size": [c.size.x, c.size.y], "text": c.text})
	return out


func overflow_controls(root: Node) -> Array:
	var out: Array = []
	var controls: Array = []
	visible_controls(root, controls)
	for c in controls:
		var r: Rect2 = c.get_global_rect()
		if r.position.x < -0.5 or r.position.y < -0.5 or r.end.x > vp.size.x + 0.5 or r.end.y > vp.size.y + 0.5:
			out.append({"path": str(c.get_path()), "rect": rect_data(r), "text": control_text(c)})
	return out


func overlap_children(flow: Control) -> Array:
	var rows: Array = []
	for c in flow.get_children():
		if c is Control and c.is_visible_in_tree():
			rows.append(c)
	var out: Array = []
	for i in rows.size():
		for j in range(i + 1, rows.size()):
			var r: Rect2 = rows[i].get_global_rect().intersection(rows[j].get_global_rect())
			if r.get_area() > 0.5:
				out.append([str(rows[i].get_path()), str(rows[j].get_path()), rect_data(r)])
	return out


func control_text(c: Control) -> String:
	return c.text if c is Label or c is BaseButton else ""


func on_screen(c: Control, clip: Control) -> bool:
	return c.is_visible_in_tree() and Rect2(Vector2.ZERO, Vector2(vp.size)).encloses(c.get_global_rect()) \
		and clip.get_global_rect().encloses(c.get_global_rect())


func bar_record(tag: String, bar: Control) -> Dictionary:
	var clipped := clipped_texts(bar)
	var overflow := overflow_controls(bar)
	var flow = bar.get_child(0) if bar.get_child_count() > 0 else null
	var overlaps: Array = overlap_children(flow) if flow != null else []
	var controls: Array = []
	visible_controls(bar, controls)
	var rows: Array = []
	for c in controls:
		rows.append({"path": str(c.get_path()), "class": c.get_class(), "text": control_text(c),
			"rect": rect_data(c.get_global_rect()), "focus": c.has_focus(), "disabled": c.disabled if c is BaseButton else null})
	ok(tag + ": top / status bar inside the window", inside(bar), rect_data(bar.get_global_rect()))
	eq(tag + ": no clipped bar text", clipped, [])
	eq(tag + ": no bar control crosses the window", overflow, [])
	eq(tag + ": bar items do not overlap", overlaps, [])
	return {"bar": str(bar.get_path()), "rect": rect_data(bar.get_global_rect()), "controls": rows,
		"clipped": clipped, "overflow": overflow, "overlaps": overlaps}


func bars_record(tag: String) -> Dictionary:
	var top: Control = fm.get_node("Root/TopBar")
	var status: Control = fm.get_node("Root/StatusBar")
	var body: Control = fm.get_node("Root/Body")
	var rec := {"top": bar_record(tag + " top", top), "status": bar_record(tag + " status", status),
		"top_above_body": top.get_global_rect().end.y <= body.get_global_rect().position.y + 0.5,
		"status_below_body": status.get_global_rect().position.y >= body.get_global_rect().end.y - 0.5}
	ok(tag + ": top bar above the body", rec["top_above_body"], [rect_data(top.get_global_rect()), rect_data(body.get_global_rect())])
	ok(tag + ": status bar below the body", rec["status_below_body"], [rect_data(body.get_global_rect()), rect_data(status.get_global_rect())])
	return rec


func panel_record(tag: String, box: Control, scroll: Control, buttons: Array) -> Dictionary:
	var clipped := clipped_texts(box)
	eq(tag + ": no clipped panel text", clipped, [])
	ok(tag + ": panel box inside the window", inside(box), rect_data(box.get_global_rect()))
	var rows: Array = []
	for b in buttons:
		if not is_instance_valid(b) or not b.is_visible_in_tree():
			continue
		ok(tag + ": button inside " + str(b.get_path()), inside(b), rect_data(b.get_global_rect()))
		rows.append({"path": str(b.get_path()), "text": b.text, "rect": rect_data(b.get_global_rect()),
			"focus": b.has_focus(), "disabled": b.disabled})
	var rec := {"box": rect_data(box.get_global_rect()), "viewport": [vp.size.x, vp.size.y], "clipped": clipped,
		"buttons": rows, "focus": focus_record()}
	if scroll != null:
		rec["scroll_clip"] = rect_data(scroll.get_global_rect())
		rec["scroll_vertical"] = scroll.scroll_vertical
		rec["scroll_max"] = scroll.get_v_scroll_bar().max_value
		rec["scroll_page"] = scroll.get_v_scroll_bar().page
	return rec


func help_geometry(tag: String, p) -> Dictionary:
	var clipped := clipped_texts(p.box)
	eq(tag + ": no clipped help text", clipped, [])
	ok(tag + ": help box inside the window", inside(p.box), rect_data(p.box.get_global_rect()))
	ok(tag + ": 标记已阅读 / 关闭 inside the window", inside(p.seen_btn) and inside(p.close_btn))
	ok(tag + ": the whole body in view (no scrolling needed)",
		p.body_scroll.get_global_rect().grow(0.5).encloses(p.body.get_global_rect()),
		[rect_data(p.body_scroll.get_global_rect()), rect_data(p.body.get_global_rect())])
	var anchors: Array = []
	for b in p.anchor_buttons:
		ok(tag + ": anchor button inside " + b.text, inside(b), rect_data(b.get_global_rect()))
		anchors.append({"anchor": b.get_meta("anchor", ""), "text": b.text, "rect": rect_data(b.get_global_rect())})
	var f := focus_owner()
	ok(tag + ": focus owner visible inside the window", f != null and f.is_visible_in_tree() and inside(f),
		f.get_path() if f != null else "null")
	return {"box": rect_data(p.box.get_global_rect()), "viewport": [vp.size.x, vp.size.y],
		"body_scroll": rect_data(p.body_scroll.get_global_rect()), "body": rect_data(p.body.get_global_rect()),
		"clipped": clipped, "anchors": anchors, "focus": focus_record(), "topic": p.topic,
		"seen_label": p.seen_label.text}


func no_file_state() -> Array:
	return [Codec2.payload_text(fm.session.world), fm.session.store.seq_hw, fm.session.cash_events().size(),
		fm.session.observations.publication_id, pick(tv(fm.session))]


func apply_settings(tag: String, pct: int, theme_: String, take: bool, with_defaults: bool) -> Dictionary:
	var p = sp()
	var f0 := focus_record()
	await settings_open()
	ok(tag + ": settings panel open, the top layer", p.visible and fm._top_modal() == p)
	ok(tag + ": session-only wording, not-wired items", R3Style.plain(p.note.text).contains("仅本次有效") and R3Style.plain(p.note.text).contains("未保存")
		and R3Style.plain(p.not_wired.text).contains("未接入"))
	eq(tag + ": boot scale is 100 and selected", [p.current_pct, p.scale_buttons[100].button_pressed], [100, true])
	var f_open := focus_record()
	p.scale_buttons[pct].pressed.emit()
	await still_frames(2)
	p.scale_buttons[pct].grab_focus()
	eq(tag + ": session scale applies", [fm.ui_scale, roundi(fm.theme.default_font_size), p.current_pct, p.scale_source],
		[LayoutSpecM.type_scale(pct), roundi(16 * LayoutSpecM.type_scale(pct)), pct, "本会话设置"])  # R9g-2 type scale
	p.theme_buttons[theme_].pressed.emit()
	await still_frames(2)
	p.theme_buttons[theme_].grab_focus()
	eq(tag + ": session theme applies", [fm.view.art_theme, p.current_mode, p.theme_source], [theme_, theme_, "本会话设置"])
	ok(tag + ": status names the value and source",
		p.status.text.contains("%d%%（来源：本会话设置）" % pct) and p.status.text.contains(SettingsPanel.MODE_TEXT[theme_]),
		p.status.text)
	ok(tag + ": the chosen scale / theme buttons are selected",
		p.scale_buttons[pct].button_pressed and p.theme_buttons[theme_].button_pressed)
	var geom := panel_record(tag + " settings", p.box, null,
		[p.scale_buttons[100], p.scale_buttons[125], p.scale_buttons[150],
			p.theme_buttons["auto"], p.theme_buttons["day"], p.theme_buttons["night"], p.defaults_btn, p.close_btn])
	var picture: Dictionary = {}
	if take:
		picture = await shot(tag + "-settings")
		picture["panel"] = geom
		picture["focus_before"] = f0
		picture["focus_open"] = f_open
		picture["focus_after"] = focus_record()
	if with_defaults:
		p.defaults_btn.pressed.emit()
		await still_frames(2)
		eq(tag + ": defaults are 100% + auto for this session",
			[fm.ui_scale, roundi(fm.theme.default_font_size), p.current_pct, p.current_mode,
				fm.settings_scale_source, fm.settings_theme_source],
			[1.0, 16, 100, "auto", "默认（本会话）", "默认（自动）"])
		p.scale_buttons[pct].pressed.emit()
		p.theme_buttons[theme_].pressed.emit()
		await still_frames(2)
		eq(tag + ": target scale / theme re-applied after defaults", [fm.ui_scale, fm.view.art_theme], [LayoutSpecM.type_scale(pct), theme_])
	var f_close := focus_record()
	await press_key(KEY_ESCAPE)
	eq(tag + ": Esc closes only settings, focus back on the map", [p.visible, fm.view.has_focus()], [false, true])
	return {"scale": pct, "theme": theme_, "panel": geom, "focus_before": f0, "focus_open": f_open,
		"focus_close": f_close, "focus_after": focus_record(), "screenshot": picture}


## FT-10 art v2: the build menu / draft menu at this slot's scale and theme. All 22 buttons carry the
## theme icon and 32*s width; visible rows stay inside and keep their text; the menu is 250*s wide.
func menu_record(tag: String, m, theme_: String, scale: float, view: Control) -> Dictionary:
	var icon_px := roundi(32 * scale)
	var bad: Array = []
	var hbad: Array = []
	var rows: Array = []
	var visible_n := 0
	var mr: Rect2 = m.get_global_rect()
	# UI-IMPL-R3 S1c ledger #17: the main build column (m.r3) draws its icon in the card (24*s round
	# icon node, the same MenuArt resource); the layout draft menu keeps Button.icon at 32*s.
	if m.r3: icon_px = roundi(24 * scale)
	for k in cat.kind_order:
		var b: Button = m.button(k)
		var tex: Texture2D = m._cards[b.name]["icon"].texture if m.r3 else b.icon
		var ip := tex.resource_path if tex != null else ""
		var mw: int = int(m._cards[b.name]["icon"].custom_minimum_size.x) if m.r3 else b.get_theme_constant("icon_max_width")
		var row := {"kind": k, "text": b.text, "icon": ip, "max_width": mw,
			"focus_mode": b.focus_mode, "visible": b.is_visible_in_tree(), "rect": rect_data(b.get_global_rect())}
		rows.append(row)
		if tex == null or ip != MenuArt.MAP.get("%s-%s" % [k, theme_], "") \
				or mw != icon_px or b.focus_mode != Control.FOCUS_NONE:
			bad.append(row)
		if b.is_visible_in_tree():
			visible_n += 1
			if b.size.y + 0.5 < icon_px:
				bad.append(row)
			var br: Rect2 = b.get_global_rect()
			if br.position.x < mr.position.x - 0.5 or br.end.x > mr.end.x + 0.5:
				hbad.append(row)
	eq(tag + ": all 22 buttons carry the theme icon at 32*s, FOCUS_NONE; buttons not cropped", bad, [])
	eq(tag + ": every menu row stays horizontally inside the menu", hbad, [])
	eq(tag + ": menu width = its measured required width", m.custom_minimum_size.x, m.required_width())
	if m.spec_width > 0:
		# UI-LAYOUT-A main build column: README 208 / 240 * s (two-line cards; glyph fit by text_audit).
		# R9b (R9d §1): the LAY-01 draft menu takes the §1 left-column width; the main build column keeps LayoutSpec.
		var want_w: float = float(LayoutSpecM.metrics(Vector2(vp.size), scale)["build"])
		if m.draft:
			var pct := 150 if scale >= 1.4 else (125 if scale >= 1.2 else 100)
			want_w = float(LayoutDialogM.LAY01_COLS["1920" if vp.size.x >= 1600 else "1280"][pct][0])
		eq(tag + ": build column width = LayoutSpec / R9d §1", m.custom_minimum_size.x, want_w)
	else:
		ok(tag + ": menu width >= 250*s", m.custom_minimum_size.x >= roundi(250 * scale), [m.custom_minimum_size.x])
		ok(tag + ": icon + text budget keeps the old 210*s",
			m.custom_minimum_size.x - icon_px >= roundi(210 * scale), [m.custom_minimum_size.x, icon_px])
	ok(tag + ": menu inside the window", inside(m), rect_data(mr))
	ok(tag + ": menu sits left of the map view",
		mr.end.x <= view.get_global_rect().position.x + 0.5,
		[rect_data(mr), rect_data(view.get_global_rect())])
	ok(tag + ": map width floor 400 (main and draft)", view.size.x >= 400, view.size.x)
	return {"min_width": m.custom_minimum_size.x, "budget":m.width_budget.duplicate(true), "map_width":view.size.x, "icon_px": icon_px, "visible": visible_n, "buttons": rows, "bad": bad, "hbad": hbad}


## Real glyph / minimum-size audit for the four 1280x150 areas the PM flagged (menu, selection panel,
## status bar, draft, tutorial). A Button must fit its text after icon/style margins; an auto-wrapping
## Label must fit vertically; a non-wrapping Label must fit horizontally. Scroll content is allowed to
## extend below its viewport, but each label/control still has to fit its own minimum size.
func text_fit_bad(root: Node, tag_: String) -> Array:
	var bad: Array = []
	var rows: Array = []
	_text_rows(root, bad, rows, tag_)
	return bad


func _text_rows(n: Node, bad: Array, rows: Array, tag_: String) -> void:
	if n is Control and n.is_visible_in_tree():
		var c: Control = n
		if c is Label or c is Button:
			var text_: String = c.text
			if text_ != "":
				var font: Font = c.get_theme_font("font")
				var fs: int = c.get_theme_font_size("font_size")
				# UI-LAYOUT-A: a two-line text (build cards) is as wide as its widest line.
				var tw := 0.0
				if font != null:
					for line in text_.split("\n"):
						tw = maxf(tw, font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x)
				var avail: float = c.size.x
				var icon := 0.0
				if c is Button and c.icon != null:
					icon = minf(c.icon.get_width(), c.get_theme_constant("icon_max_width"))
					var sb: StyleBox = c.get_theme_stylebox("normal")
					if sb != null:
						avail -= sb.get_content_margin(SIDE_LEFT) + sb.get_content_margin(SIDE_RIGHT)
					avail -= icon + c.get_theme_constant("h_separation")
				var need: Vector2 = c.get_combined_minimum_size()
				var row := {"path": str(c.get_path()), "text": text_, "tw": tw, "avail": avail,
					"need": [need.x, need.y], "size": [c.size.x, c.size.y], "button": c is Button,
					"wrap": c.autowrap_mode if c is Label else -1}
				var over_h: bool = (c is Label and c.autowrap_mode == TextServer.AUTOWRAP_OFF and tw > avail + 0.5)
				var over_b: bool = c is Button and tw > avail + 0.5
				var clip_v: bool = c.size.y + 0.5 < need.y
				if over_h or over_b or clip_v:
					row["why"] = [over_h, over_b, clip_v]
					bad.append(row)
				rows.append(row)
	for ch in n.get_children():
		_text_rows(ch, bad, rows, tag_)


func text_audit(tag: String, roots: Array) -> Dictionary:
	var bad: Array = []
	for pair in roots:
		var root: Node = pair[1]
		var rows: Array = []
		_text_rows(root, bad, rows, pair[0])
		eq(tag + ": " + pair[0] + " text fits glyphs / minimum size", bad, [])
	return {"roots": roots.map(func(p): return p[0]), "bad": bad}


## Bounds assertions for the PM-flagged areas: status-bar rows keep a right margin inside the bar,
## the fixed selection hint is inside the panel, and the tutorial bottom row is inside its panel.
func bounds_audit(tag: String, include_draft := false) -> Dictionary:
	var bad: Array = []
	var sb: Control = fm.get_node("Root/StatusBar")
	var sbr := sb.get_global_rect()
	if not Rect2(Vector2.ZERO, Vector2(vp.size)).grow(0.5).encloses(sbr):
		bad.append(["status outside window", rect_data(sbr)])
	var sh = sb.get_child(0)
	if sh != null:
		for c in sh.get_children():
			if c is Control and c.is_visible_in_tree():
				var r: Rect2 = c.get_global_rect()
				if r.position.x < sbr.position.x - 0.5 or r.end.x > sbr.end.x - 3.5:
					bad.append(["status row outside content margin", str(c.get_path()), rect_data(r), rect_data(sbr)])
	var hint: Label = fm.panel.hint
	if hint != null and hint.is_visible_in_tree():
		if not fm.panel.get_global_rect().grow(0.5).encloses(hint.get_global_rect()):
			bad.append(["selection hint outside panel", rect_data(hint.get_global_rect()), rect_data(fm.panel.get_global_rect())])
	var p = fm.tutorial_panel
	for b in [p.skip_all_btn, p.close_btn]:
		if b != null and b.is_visible_in_tree() and not p.box.get_global_rect().grow(0.5).encloses(b.get_global_rect()):
			bad.append(["tutorial bottom outside panel", b.text, rect_data(b.get_global_rect()), rect_data(p.box.get_global_rect())])
	if include_draft:
		for pair in [["draft menu", fm.layout_dlg.dmenu], ["draft side", fm.layout_dlg.side_col]]:
			if pair[1].is_visible_in_tree() and not fm.layout_dlg.box.get_global_rect().grow(0.5).encloses(pair[1].get_global_rect()):
				bad.append([pair[0] + " outside dialog", rect_data(pair[1].get_global_rect())])
	eq(tag + ": PM-flagged regions stay inside their content bounds", bad, [])
	return {"bad": bad}


## Draft-menu selected state at 125/150: press U1/U2/U3 for real, check the ▶ prefix and exact
## text/tooltip/price/FOCUS_NONE/theme icon/glyph; at 1280@150 also take a scrolled screenshot.
func draft_selected_audit(tag: String, pct: int, theme_: String, take: bool) -> Dictionary:
	var rec := {"pressed": [], "bad": [], "screenshot": {}}
	if pct < 125:
		return rec
	var d = fm.layout_dlg.dmenu
	var bad: Array = []
	# UI-IMPL-R3 R5 (LAY-01): the draft menu is the R3 two-line card menu in draft mode (was the one-line
	# "▶ U1 … 70金币·1格" rows): selected card model, price / size / state line, draft tooltip, theme icon.
	for k in ["U1", "U2", "U3"]:
		d.button(k).pressed.emit()
		await still_frames(1)
		rec["pressed"].append(k)
		var b: Button = d.button(k)
		var kd: Dictionary = cat.kinds[k]
		var cm: Dictionary = d.card_model(k)
		var line: Label = d._cards[b.name]["line"]
		var tex: Texture2D = d._cards[b.name]["icon"].texture
		var ip := tex.resource_path if tex != null else ""
		var lf: Font = line.get_theme_font("font")
		var lw: float = lf.get_string_size(line.text, HORIZONTAL_ALIGNMENT_LEFT, -1, line.get_theme_font_size("font_size")).x
		if not cm.get("selected", false) or cm.get("state") != "可规划" or not line.text.contains(cm.get("price", "?")) \
				or not b.tooltip_text.contains("草稿放置不扣款") or b.focus_mode != Control.FOCUS_NONE \
				or ip != MenuArt.MAP.get("%s-%s" % [k, theme_], "") or lw > line.size.x + 0.5:
			bad.append([k, cm, line.text, b.tooltip_text, b.focus_mode, ip, lw, line.size.x])
	eq(tag + " draft selected U1/U2/U3: R3 card selected / price line / draft tooltip / FOCUS_NONE / theme icon / fits", bad, [])
	rec["bad"] = bad
	eq(tag + " draft selected: menu width = measured required width", d.custom_minimum_size.x, d.required_width())
	var ub: Button = d.button("U3")
	var sc = d.get_child(0).get_child(1) if d.get_child_count() > 0 and d.get_child(0).get_child_count() > 1 else null
	if sc is ScrollContainer:
		sc.scroll_horizontal = 0
		sc.scroll_vertical = maxi(0, int(ub.position.y) - 4)
		await still_frames(2)
	if take and pct == 150:
		var shot_rec: Dictionary = await shot(tag + "-draft-selected")
		shot_rec["selected"] = "U3"
		shot_rec["menu_width"] = d.custom_minimum_size.x
		rec["screenshot"] = shot_rec
	rec["bounds"] = bounds_audit(tag + " draft-selected", true)
	fm.layout_dlg.dinput.end_build()
	await still_frames(1)
	return rec


# ---------------------------------------------------------------- slots






func one_slot(win: Vector2i, pct: int, theme_: String, take: bool) -> void:
	var tag := "%dx%d-%d-%s" % [win.x, win.y, pct, theme_]
	print("FT10_12SLOT slot ", tag, " start")
	begin("12slot-" + tag)
	var entry := await entry_case(tag, win, pct, theme_, take)
	var tour := await tour_case(tag, win, pct, theme_, take)
	matrix_records.append({"slot": tag, "window": [win.x, win.y], "ui_percent": pct, "theme": theme_,
		"entry": entry, "tour": tour})
	print("FT10_12SLOT slot ", tag, " done")


func entry_case(tag: String, win: Vector2i, pct: int, theme_: String, take: bool) -> Dictionary:
	var d := seed_dir("ft10m-" + tag + "-entry", boot_world(A0))
	await mount_args(d, win, 100, [])
	fm.session.take_completions()
	var before := no_file_state()
	var files0 := tree(fm.session.root)
	var bars0 := bars_record(tag + " entry-before")
	var setrec := await apply_settings(tag, pct, theme_, take, true)
	# UI-LAYOUT-A: the build column is collapsed by default; open it for the menu audit.
	fm.set_build_open(true)
	await still_frames(2)
	var menu_rec := menu_record(tag + " menu", fm.menu, theme_, fm.ui_scale, fm.view)  # R9g-2: the main window type scale
	var menu_shot: Dictionary = {}
	if take:
		menu_shot = await shot(tag + "-menu")
		menu_shot["menu"] = menu_rec
	fm.h_select(dev("G1"))
	await still_frames(2)
	var roots: Array = [["selection", fm.panel], ["status", fm.get_node("Root/StatusBar")],
		["tutorial-card", fm.tutorial_card]]
	if pct >= 125:
		roots.push_front(["menu", fm.menu])
	var text_rec := text_audit(tag, roots)
	var bounds_rec := bounds_audit(tag)
	fm.h_select(0)
	fm.set_build_open(false)
	# UI-LAYOUT-A (plan §4.2): the card is hidden while selected and laid out again when it returns.
	await still_frames(2)
	ok(tag + ": entry card shown on F01", fm.tutorial_card.visible and fm.fid == "F01")
	ok(tag + ": entry card inside, text not clipped, both buttons inside",
		inside(fm.tutorial_card) and unclipped(fm.tutorial_card_label)
		and inside(fm.tutorial_card.find_child("TutorialStart", true, false))
		and inside(fm.tutorial_card.find_child("TutorialSkip", true, false)))
	var card_rect := rect_data(fm.tutorial_card.get_global_rect())
	var card_clipped := clipped_texts(fm.tutorial_card)
	var f_card := focus_record()
	var card_picture: Dictionary = {}
	if take:
		card_picture = await shot(tag + "-entry")
		card_picture["card"] = card_rect
		card_picture["label_clipped"] = card_clipped
		card_picture["focus_before"] = f_card
	fm.tutorial_btn.pressed.emit()
	await still_frames(2)
	var p = fm.tutorial_panel
	ok(tag + ": tutorial panel open, the top layer, focus on Close", p.visible and fm._top_modal() == p and focus_owner() == p.close_btn)
	ok(tag + ": panel shows the real view and all eight steps",
		p.status.text.contains("引导：") and p.rows.size() == 8 and p.status.text.contains("已完成 0／8"))
	var pgeom := panel_record(tag + " tutorial-new", p.box, p.scroll, [p.skip_all_btn, p.close_btn])
	pgeom["rows"] = p.rows.size()
	await press_key(KEY_ESCAPE)
	eq(tag + ": Esc closes only the tutorial panel, focus back on the map",
		[p.visible, fm.view.has_focus(), fm.tutorial_card.visible], [false, true, true])
	eq(tag + ": world / seq / cash / observations / tutorial unchanged (entry + settings + panel)",
		no_file_state(), before)
	eq(tag + ": save-root tree names + hashes unchanged (entry)", tree(fm.session.root), files0)
	eq(tag + ": no settings / cfg name under the save root (entry)", settings_names(fm.session.root), [])
	eq(tag + ": no settings / cfg name under the default root (entry)", settings_names(SlotSaveRoot.resolve(PackedStringArray())["root"]), default_names0)
	var bars1 := bars_record(tag + " entry-after")
	await unmount_fm()
	return {"settings": setrec, "menu": menu_rec, "menu_screenshot": menu_shot, "text": text_rec, "bounds": bounds_rec,
		"card": {"rect": card_rect, "screenshot": card_picture, "label_clipped": card_clipped,
		"focus": f_card}, "tutorial": pgeom, "bars_before": bars0, "bars_after": bars1,
		"world_unchanged": true, "save_tree_unchanged": true}


func tour_case(tag: String, win: Vector2i, pct: int, theme_: String, take: bool) -> Dictionary:
	var w := world_with({"completed": ["TUT-01", "TUT-08"], "seen_help": ["H14"], "guided": true})
	var d := seed_dir("ft10m-" + tag + "-tour", w)
	await mount_args(d, win, 100, [])
	fm.session.take_completions()
	var before := no_file_state()
	var files0 := tree(fm.session.root)
	var setrec := await apply_settings(tag + " tour", pct, theme_, false, false)
	var bars0 := bars_record(tag + " tour-before")
	var ro0 := no_file_state()
	var text_status := text_audit(tag + " tour", [["status", fm.get_node("Root/StatusBar")]])
	fm.tutorial_btn.pressed.emit()
	await still_frames(1)
	var p = fm.tutorial_panel
	ok(tag + ": TUT-08 is completed and reviewable", fm._top_modal() == p and p.visible
		and R3Style.plain(p.rows["TUT-08"]["text"].text).ends_with("导览已阅"))
	p.rows["TUT-08"]["review"].pressed.emit()
	await still_frames(2)
	eq(tag + ": review TUT-08 shows the goal and the 导览已阅 note", R3Style.plain(p.review_text.text), R3Style.plain(p.GOALS["TUT-08"] + "\n" + p.TOUR_NOTE))
	ok(tag + ": the real tour is shown (22 / 16 / 6)",
		p.tour_box.visible and R3Style.plain(p.tour_text.text).contains("22 种设施") and R3Style.plain(p.tour_text.text).contains("16 个科技节点")
		and R3Style.plain(p.tour_text.text).contains("6 个场地"))
	var sc = p.scroll
	sc.scroll_vertical = 0
	await still_frames(2)
	var top_geom := panel_record(tag + " tutorial-top", p.box, sc, [p.skip_all_btn, p.close_btn])
	top_geom["review_title"] = p.review_title.text
	var tutorial_picture: Dictionary = {}
	if take:
		tutorial_picture = await shot(tag + "-tutorial")
		tutorial_picture["panel"] = top_geom
	sc.scroll_vertical = int(sc.get_v_scroll_bar().max_value)
	await still_frames(2)
	ok(tag + ": review scrolls (top -> bottom moved)", sc.scroll_vertical > 0,
		{"scroll": sc.scroll_vertical, "max": sc.get_v_scroll_bar().max_value, "page": sc.get_v_scroll_bar().page})
	var off: Array = []
	var locate_rows: Array = []
	for fid in ["F01", "F02", "F03", "F04", "F05", "F06"]:
		var b: Button = p.tour_buttons[fid]
		var on := on_screen(b, sc)
		if not (on and not b.disabled):
			off.append(fid)
		locate_rows.append({"field": fid, "rect": rect_data(b.get_global_rect()), "in_scroll": on,
			"scroll_clip": rect_data(sc.get_global_rect()), "window": [vp.size.x, vp.size.y], "disabled": b.disabled})
	# R9g14b10 (C1): at 1280@125 / 150 the box is narrowed into the map column (864 / 856 px wide), the locate buttons
	# flow onto more rows and not all six fit on the review's last screen; each must still be reachable by scrolling.
	# Old expectation: all six on-screen at the review bottom (still the expectation where the box is not C1-placed).
	var unreached: Array = []
	if p.c1_placed:
		for fid in off:
			var b: Button = p.tour_buttons[fid]
			sc.ensure_control_visible(b)
			await still_frames(2)
			if not (on_screen(b, sc) and not b.disabled):
				unreached.append(fid)
		sc.scroll_vertical = int(sc.get_v_scroll_bar().max_value)
		await still_frames(2)
	ok(tag + ": (record) 定位 buttons off-screen at the review bottom", true, {"off": off, "c1_placed": p.c1_placed})
	eq(tag + ": all six TUT-08 定位 buttons on-screen at the review bottom (C1-placed box: reachable by scrolling) and clickable",
		unreached if p.c1_placed else off, [])
	for key in ["text", "review", "resume", "skip"]:
		ok(tag + ": final step reachable " + key, on_screen(p.rows["TUT-08"][key], sc))
	ok(tag + ": EndReview reachable at bottom", on_screen(p.find_child("EndReview", true, false), sc))
	ok(tag + ": SkipAll / Close reachable", inside(p.skip_all_btn) and inside(p.close_btn) and not p.close_btn.disabled)
	var text_tutorial := text_audit(tag + " tutorial", [["tutorial", p]])
	var bounds_tutorial := bounds_audit(tag + " tutorial")
	var bottom_geom := panel_record(tag + " tutorial-bottom", p.box, sc, [p.skip_all_btn, p.close_btn])
	var locate_picture: Dictionary = {}
	if take:
		locate_picture = await shot(tag + "-locate")
		locate_picture["panel"] = bottom_geom
		locate_picture["locate"] = locate_rows
	var f_locate := focus_record()
	p.tour_buttons["F06"].pressed.emit()
	await still_frames(2)
	eq(tag + ": pressing the on-screen F06 定位 closes the review and opens the region page on F06",
		[p.visible, fm.information.visible, fm.information.page, focus_key()], [false, true, "region", "page/region/F06"])
	ok(tag + ": 定位 result on the notice line", fm.notice_label.text.begins_with("已定位：区域页 · F06"), fm.notice_label.text)
	await press_key(KEY_ESCAPE)
	eq(tag + ": Esc closes only the region page", [fm.information.visible, fm._top_modal()], [false, null])
	await press_key(KEY_ESCAPE)
	eq(tag + ": a second Esc on the map closes nothing", [fm._top_modal(), fm.view.has_focus()], [null, true])
	fm.h_select(dev("G1"))
	fm.view.grab_focus()
	await still_frames(1)
	fm.open_help("H01")
	await still_frames(1)
	var hp = fm.help_panel
	eq(tag + ": help opens from the map with H01", [hp.visible, fm._top_modal() == hp, hp.topic], [true, true, "H01"])
	var topics: Dictionary = {}
	for hid in Progress.HELP_IDS:
		hp.show_topic(hid)
		await still_frames(2)
		var exact := false
		if hid == "H14":
			exact = R3Style.plain(hp.body.text).begins_with(R3Style.plain(HelpPanel.BODIES["H14"])) and R3Style.plain(hp.body.text).contains("本地进度（已保存）")
		else:
			exact = R3Style.plain(hp.body.text) == R3Style.plain(HelpPanel.BODIES[hid])
		ok(tag + ": " + hid + " body readable and exact", exact, hp.body.text)
		var hg := help_geometry(tag + " " + hid, hp)
		topics[hid] = {"body_len": hp.body.text.length(), "body_exact": exact, "geometry": hg}
	var help_picture: Dictionary = {}
	if take:
		help_picture = await shot(tag + "-help")
		help_picture["topic"] = hp.topic
		help_picture["body"] = hp.body.text
		help_picture["geometry"] = topics[hp.topic]["geometry"]
	var f_help_open := focus_record()
	await press_key(KEY_ESCAPE)
	eq(tag + ": Esc closes help, focus returns to the map", [hp.visible, fm.view.has_focus()], [false, true])
	# settings anchors: H13 ui_scale and H12 theme open the settings panel and focus the selected row
	fm.open_help("H13")
	await still_frames(1)
	var scale_anchor = anchor_button("settings/ui_scale")
	ok(tag + ": H13 has the settings/ui_scale anchor", scale_anchor != null)
	if scale_anchor != null:
		scale_anchor.pressed.emit()
		await still_frames(2)
		eq(tag + ": settings/ui_scale opens settings with the current scale focused",
			[fm.settings_panel.visible, focus_owner() == fm.settings_panel.scale_buttons[fm.settings_scale_pct]],
			[true, true])
		await press_key(KEY_ESCAPE)
		eq(tag + ": Esc closes only settings after the scale anchor", [fm.settings_panel.visible, hp.visible], [false, false])
	fm.open_help("H12")
	await still_frames(1)
	var theme_anchor = anchor_button("settings/theme")
	ok(tag + ": H12 has the settings/theme anchor", theme_anchor != null)
	if theme_anchor != null:
		theme_anchor.pressed.emit()
		await still_frames(2)
		eq(tag + ": settings/theme opens settings with the current theme focused",
			[fm.settings_panel.visible, focus_owner() == fm.settings_panel.theme_buttons[fm.settings_panel.current_mode]],
			[true, true])
		await press_key(KEY_ESCAPE)
		eq(tag + ": Esc closes only settings after the theme anchor", [fm.settings_panel.visible, hp.visible], [false, false])
	# anchor to the region page and back
	fm.open_help("H06")
	await still_frames(1)
	var region_anchor = anchor_button("region.field/F01")
	ok(tag + ": H06 has the region anchor", region_anchor != null)
	if region_anchor != null:
		region_anchor.pressed.emit()
		await still_frames(2)
		eq(tag + ": region anchor opens the region page on F01", [fm.information.visible, fm.information.page, focus_key()],
			[true, "region", "page/region/F01"])
		await press_key(KEY_ESCAPE)
		eq(tag + ": Esc closes the located region page", [fm.information.visible, fm._top_modal()], [false, null])
	# modal arbitration: information page
	fm._open_information("region")
	await still_frames(2)
	await press_key(KEY_F1)
	await still_frames(1)
	eq(tag + ": F1 opens help over the region page (H06)", [fm.help_panel.visible, fm.help_panel.topic, fm._top_modal() == fm.help_panel],
		[true, "H06", true])
	await press_key(KEY_ESCAPE)
	eq(tag + ": Esc closes only help, the region page stays", [fm.help_panel.visible, fm.information.visible], [false, true])
	await press_key(KEY_ESCAPE)
	eq(tag + ": Esc then closes the region page", [fm.information.visible, fm._top_modal()], [false, null])
	var f_map := focus_record()
	# modal arbitration: layout draft
	fm._open_layout()
	await still_frames(2)
	var draft_rec := menu_record(tag + " draft", fm.layout_dlg.dmenu, theme_, pct / 100.0, fm.layout_dlg.dview)
	var draft_root: Node = fm.layout_dlg if pct >= 125 else fm.layout_dlg.side_col
	var draft_text := text_audit(tag + " draft", [["draft", draft_root]])
	var draft_bounds := bounds_audit(tag + " draft", true)
	var draft_shot: Dictionary = {}
	if take:
		draft_shot = await shot(tag + "-draft")
		draft_shot["menu"] = draft_rec
	await press_key(KEY_F1)
	await still_frames(1)
	eq(tag + ": F1 opens help over the layout draft (H09)", [fm.help_panel.visible, fm.help_panel.topic, fm._top_modal() == fm.help_panel],
		[true, "H09", true])
	await press_key(KEY_ESCAPE)
	eq(tag + ": Esc closes only help, the layout draft stays", [fm.help_panel.visible, fm.layout_dlg.visible], [false, true])
	var draft_sel := await draft_selected_audit(tag, pct, theme_, take)
	fm.layout_dlg.close_btn.pressed.emit()
	await still_frames(2)
	eq(tag + ": the layout close button closes the draft", [fm.layout_dlg.visible, fm._top_modal()], [false, null])
	# modal arbitration: confirmation
	fm.h_select(dev("G1"))
	fm.view.grab_focus()
	fm._open_upgrade()
	await still_frames(2)
	eq(tag + ": fixture: the upgrade confirmation is open", [fm.confirm.visible, fm.confirm_args.get("tag")], [true, "upgrade"])
	var f_confirm := focus_record()
	await press_key(KEY_F1)
	await still_frames(1)
	eq(tag + ": F1 opens help over the confirmation (H05)", [fm.help_panel.visible, fm.help_panel.topic, fm._top_modal() == fm.help_panel],
		[true, "H05", true])
	await press_key(KEY_ESCAPE)
	eq(tag + ": Esc closes only help, the confirmation stays", [fm.help_panel.visible, fm.confirm.visible, fm.confirm_args.get("tag")],
		[false, true, "upgrade"])
	await press_key(KEY_ESCAPE)
	eq(tag + ": Esc then closes the confirmation (cancelled)", [fm.confirm.visible, fm._top_modal(), fm.view.has_focus()], [false, null, true])
	# modal arbitration: recovery card above help
	fm.h_select(dev("G1"))
	fm.view.grab_focus()
	await press_key(KEY_F1)
	await still_frames(1)
	var help_focus := focus_owner()
	fm.recovery_records = [REC]
	fm._open_recovery_results()
	await still_frames(1)
	eq(tag + ": the recovery card is drawn above help", [fm.recovery_results.visible, fm.help_panel.visible, fm._top_modal() == fm.recovery_results],
		[true, true, true])
	await press_key(KEY_ESCAPE)
	eq(tag + ": Esc closes only the recovery card, help stays and keeps its focus",
		[fm.recovery_results.visible, fm.help_panel.visible, fm._top_modal() == fm.help_panel, focus_owner() == help_focus],
		[false, true, true, true])
	await press_key(KEY_ESCAPE)
	eq(tag + ": Esc then closes help, focus back on the map", [fm.help_panel.visible, fm.view.has_focus()], [false, true])
	# Esc stack: help over the tutorial panel
	fm._open_tutorial()
	await still_frames(1)
	fm.tutorial_panel.review("TUT-08")
	await still_frames(1)
	await press_key(KEY_F1)
	await still_frames(1)
	eq(tag + ": F1 over the TUT-08 review opens H14", [fm.help_panel.visible, fm.help_panel.topic], [true, "H14"])
	await press_key(KEY_ESCAPE)
	eq(tag + ": Esc closes only help, the tutorial panel stays", [fm.help_panel.visible, fm.tutorial_panel.visible], [false, true])
	await press_key(KEY_ESCAPE)
	eq(tag + ": Esc then closes the tutorial panel", [fm.tutorial_panel.visible, fm._top_modal()], [false, null])
	# Esc stack: help over the settings panel
	await settings_open()
	await press_key(KEY_F1)
	await still_frames(1)
	eq(tag + ": F1 over settings opens H13", [fm.help_panel.visible, fm.help_panel.topic, fm._top_modal() == fm.help_panel], [true, "H13", true])
	await press_key(KEY_ESCAPE)
	eq(tag + ": Esc closes only help, settings stays", [fm.help_panel.visible, fm.settings_panel.visible], [false, true])
	await press_key(KEY_ESCAPE)
	eq(tag + ": Esc then closes settings", [fm.settings_panel.visible, fm._top_modal()], [false, null])
	eq(tag + ": the whole slot left the world / seq / cash / observations / tutorial unchanged", no_file_state(), ro0)
	eq(tag + ": save-root tree names + hashes unchanged", tree(fm.session.root), files0)
	eq(tag + ": no settings / cfg name under the save root", settings_names(fm.session.root), [])
	eq(tag + ": no settings / cfg name under the default root", settings_names(SlotSaveRoot.resolve(PackedStringArray())["root"]), default_names0)
	var bars1 := bars_record(tag + " tour-after")
	var f_final := focus_record()
	await unmount_fm()
	return {"settings": setrec, "menu": draft_rec, "menu_screenshot": draft_shot,
		"text": {"status": text_status, "tutorial": text_tutorial, "draft": draft_text},
		"draft_selected": draft_sel,
		"bounds": {"tutorial": bounds_tutorial, "draft": draft_bounds},
		"tutorial_top": top_geom, "tutorial_bottom": bottom_geom,
		"tutorial_screenshot": tutorial_picture, "locate_screenshot": locate_picture, "locate": locate_rows,
		"help": {"topics": topics, "screenshot": help_picture, "focus_before": f_help_open, "focus_after": f_final},
		"arbitration": {"information": "help over page, Esc top only", "layout": "help over layout, Esc top only",
			"confirmation": {"focus": f_confirm}, "recovery": "card above help, Esc card then help",
			"tutorial_help": "help over tutorial, Esc help then panel", "settings_help": "help over settings, Esc help then settings"},
		"bars_before": bars0, "bars_after": bars1, "map_focus": f_map,
		"world_unchanged": true, "save_tree_unchanged": true}


func anchor_button(anchor: String) -> Button:
	for b in fm.help_panel.anchor_buttons:
		if b.get_meta("anchor", "") == anchor:
			return b
	return null


func check_no_settings_io() -> void:
	cur = "FT10-12SLOT-sources"
	var src := FileAccess.get_file_as_string("res://src/formal/ui/settings_panel.gd")
	for token in ["FileAccess", "DirAccess", "ConfigFile", "ResourceSaver", "FileDialog", "user://", ".cfg", "settings-"]:
		ok("settings panel source names no " + token, not token in src)
	var host := FileAccess.get_file_as_string("res://src/formal/formal_main.gd")
	ok("formal main keeps no settings file / file API / user:// fallback",
		not "settings-" in host and not ".cfg" in host and not "user://" in host
		and not "FileAccess" in host and not "ConfigFile" in host)


# ---------------------------------------------------------------- R9g14b8 B2: whole-line scroll areas, at the screenshot

const B8_R3 = preload("res://src/formal/ui/r3_style.gd")
## Pixel row next to a clip edge: at most this many adjacent-pixel luminance jumps > 51/255 (a text line cut by the
## edge gives 12–92 in the b7 half-line shots; card borders crossing the row give 2 each).
const B8_EDGE_INK_MAX := 6


## R9g14b8 B2: the lowest common ancestor of two nodes.
func b8_common(a: Node, b: Node) -> Node:
	var n: Node = a
	while n != null and not (n == b or n.is_ancestor_of(b)):
		n = n.get_parent()
	return n


## R9g14b8 B2: true when `a` is drawn after `b` (later in tree order; neither contains the other).
func b8_drawn_after(a: Node, b: Node) -> bool:
	var pa: Array = []
	var pb: Array = []
	var n: Node = a
	while n != null:
		pa.push_front(n)
		n = n.get_parent()
	n = b
	while n != null:
		pb.push_front(n)
		n = n.get_parent()
	var i := 0
	while i < pa.size() and i < pb.size() and pa[i] == pb[i]:
		i += 1
	if i >= pa.size() or i >= pb.size():
		return false
	return pa[i].get_index() > pb[i].get_index()


## R9g14b8 B2: a control's rect cut by its clipping ancestors (what of it can show).
func b8_clipped(c: Control) -> Rect2:
	var r: Rect2 = c.get_global_rect()
	var a: Node = c.get_parent()
	while a is Control:
		if a.clip_contents:
			r = r.intersection(a.get_global_rect())
		a = a.get_parent()
	return r


## R9g14b8 B2: where a scroll area's content really shows on screen: the ScrollContainer's own rect (its clip edge —
## not "size − panel margins", which b7 measured while the cut line still drew in the margin strip), cut by its
## clipping ancestors, minus its sibling controls drawn over it (later in tree order, visible, neither its ancestor nor
## inside it; buttons / labels / panels; sharing an ancestor below the main window — a separate full-window layer such
## as an information page or a modal over the whole window is not a sibling of the area) across at least half its
## width, from the edge they cover.
func b8_visible_rect(sc: ScrollContainer) -> Rect2:
	var r := b8_clipped(sc)
	for c in fm.find_children("*", "Control", true, false):
		if not (c is Button or c is Label or c is PanelContainer or c is Panel) or not c.is_visible_in_tree():
			continue
		if c == sc or sc.is_ancestor_of(c) or c.is_ancestor_of(sc) or not b8_drawn_after(c, sc):
			continue
		var lca := b8_common(c, sc)
		if lca == null or lca == fm or lca.is_ancestor_of(fm):
			continue
		var cr := b8_clipped(c)
		var i: Rect2 = cr.intersection(r)
		if i.size.y < 1.0 or i.size.x < r.size.x * 0.5:
			continue
		if cr.get_center().y >= r.get_center().y:
			r.size.y = maxf(0.0, minf(r.end.y, cr.position.y) - r.position.y)
		else:
			var top := maxf(r.position.y, cr.end.y)
			r = Rect2(r.position.x, top, r.size.x, maxf(0.0, r.end.y - top))
	return r


## R9g14b8 B2: the text lines / buttons of a whole-line scroll area cut by its visible rect — the bottom edge at scroll
## 0 (first screen), the top edge at the end of the scroll range. [rect, edges, cut boxes].
func b8_cut_lines(sc: ScrollContainer) -> Array:
	var r := b8_visible_rect(sc)
	var bar := sc.get_v_scroll_bar()
	var edges: Array = []
	if sc.scroll_vertical == 0:
		edges.append(["bottom", r.end.y])
	if sc.scroll_vertical > 0 and sc.scroll_vertical >= bar.max_value - bar.page - 0.5:
		edges.append(["top", r.position.y])
	var y0: float = sc.get_child(0).get_global_rect().position.y
	var cut: Array = []
	if r.size.y >= 1.0:
		for b in B8_R3.whole_line_boxes(sc):
			for e in edges:
				if b[0] + y0 < e[1] - 0.5 and b[1] + y0 > e[1] + 0.5:
					cut.append([e[0], snappedf(b[0] + y0, 0.1), snappedf(b[1] + y0, 0.1), snappedf(e[1], 0.1)])
	return [r, edges, cut]


## R9g14b10 (B1, batch-12 b rules 1, 3, 4; review R04): the cards of a whole-line area against its visible rect (the
## screenshot's clip rect − overlays, b8). Bad when (1) a card is partly on screen but its head (top border + padding +
## first text line, R3.card_head) is not whole inside; (3) a node row's unit (whole_line_units: the arrow before the row
## + the row) is partly on screen; (4) a card cut by the bottom edge shows more than 1 px of card below its last
## visible unit. Returns [bad, records].
func b10_card_bad(sc: ScrollContainer) -> Array:
	var r := b8_visible_rect(sc)
	var bad: Array = []
	var recs: Array = []
	if r.size.y < 1.0:
		return [bad, recs]
	var top: float = r.position.y
	var bot: float = r.end.y
	var y0: float = sc.get_child(0).get_global_rect().position.y
	var boxes: Array = B8_R3.whole_line_boxes(sc)
	for card in B8_R3.whole_line_cards(sc):
		var g: Rect2 = card.get_global_rect()
		var head: Vector2 = B8_R3.card_head(card)
		var on := g.position.y < bot - 0.5 and g.end.y > top + 0.5
		var rec := {"card": str(card.name), "rect": [g.position.y, g.end.y], "head": [head.x, head.y], "visible": [top, bot], "on": on}
		if on and g.position.y >= top - 0.5 and head.y > bot + 0.5:
			bad.append(["head cut", rec])
		if card.has_method("whole_line_units"):
			for u in card.whole_line_units():
				if u[0] < bot - 0.5 and u[1] > bot + 0.5:
					bad.append(["row / arrow cut", rec, u])
		if on and g.end.y > bot + 0.5 and g.position.y < bot - 0.5:
			var last: float = g.position.y
			for b in boxes:
				if b[1] + y0 <= bot + 0.5 and b[1] + y0 > last:
					last = b[1] + y0
			rec["last_unit_bottom"] = last
			if bot - last > 1.0:
				bad.append(["card strip below its last unit", rec])
		recs.append(rec)
	return [bad, recs]


## R9g14b8 B2: true when the edge row of a visible rect is hidden under a panel of another full-window layer (an
## information page, the layout dialog, a modal box: drawn later, sharing only the main window with the area) — the
## area is not on screen there, so the PNG row shows that layer, not the area (recorded, not pixel-checked).
func b8_edge_covered(sc: ScrollContainer, r: Rect2, y: float) -> bool:
	var row := Rect2(r.position.x, y - 1.0, r.size.x, 1.0)
	for c in fm.find_children("*", "Control", true, false):
		if not (c is PanelContainer or c is Panel) or not c.is_visible_in_tree() or c.is_ancestor_of(sc) or not b8_drawn_after(c, sc):
			continue
		var lca := b8_common(c, sc)
		if lca != null and lca != fm and not lca.is_ancestor_of(fm):
			continue
		var cov: Rect2 = b8_clipped(c).grow(0.5).intersection(row)
		if cov.size.y >= 0.5 and cov.size.x >= row.size.x * 0.9:  # ≥ 90 % of the row (a page may stop short of the window edge)
			return true
	return false


## R9g14b8 B2: luminance jumps (> 51 / 255) along the pixel row just inside an edge of the visible rect, over its
## width less the scroll bar (pixel check of the screenshot itself).
func b8_edge_ink(img: Image, r: Rect2, side: String) -> int:
	var y: int = int(floorf(r.end.y)) - 1 if side == "bottom" else int(ceilf(r.position.y))
	if img == null or y < 0 or y >= img.get_height():
		return -1
	var n := 0
	var prev := -1.0
	for x in range(int(ceilf(r.position.x)) + 2, mini(int(floorf(r.end.x)) - 14, img.get_width())):
		var l: float = img.get_pixel(x, y).get_luminance()
		if prev >= 0.0 and absf(l - prev) > 0.2:
			n += 1
		prev = l
	return n


## R9g14b8 B2: every capture also checks the whole-line scroll areas on it, in the same frame and on the saved PNG.
func shot(tag: String) -> Dictionary:
	var rec: Dictionary = await super(tag)
	if not rec.get("synced", false) or fm == null:
		return rec
	var img := Image.load_from_file(rec["path"]) if FileAccess.file_exists(rec["path"]) else null
	var areas: Array = []
	for sc in fm.find_children("*", "ScrollContainer", true, false):
		if not sc.has_meta("whole_lines") or not sc.is_visible_in_tree():
			continue
		var res := b8_cut_lines(sc)
		var r: Rect2 = res[0]
		var row := {"area": str(sc.get_path()).right(60), "visible": [r.position.x, r.position.y, r.size.x, r.size.y],
			"scroll": sc.scroll_vertical, "edges": res[1], "cut": res[2], "ink": {}, "covered": {}}
		for e in res[1]:
			if r.size.y >= 1.0 and b8_edge_covered(sc, r, e[1] if e[0] == "bottom" else e[1] + 1.0):
				row["covered"][e[0]] = true
				continue
			row["ink"][e[0]] = b8_edge_ink(img, r, e[0]) if r.size.y >= 1.0 else 0
		areas.append(row)
		eq(tag + ": R9g14b8 B2 %s (screenshot): no line cut by the visible edge (rect − overlays)" % sc.get_parent().name, res[2], [])
		for side in row["ink"]:
			ok(tag + ": R9g14b8 B2 %s (screenshot pixels): no glyph ink on the %s clip edge row" % [sc.get_parent().name, side], row["ink"][side] <= B8_EDGE_INK_MAX, row["ink"][side])
		# R9g14b10 (B1): every card on the area: head whole on screen or the card not on screen; an arrow shown only with
		# its row; a cut card ends at its last visible unit (no empty card strip, its bottom border below the clip).
		if sc.scroll_vertical == 0:
			var cb := b10_card_bad(sc)
			row["b10_cards"] = cb[1]
			eq(tag + ": R9g14b10 B1 %s (screenshot): card head whole or card hidden, arrow with its row, cut card open at its last unit" % sc.get_parent().name, cb[0], [])
	rec["b8_whole_lines"] = areas
	# R9g14b9 (R1, C2-R9g14B8-FCR-1280-150-PROGRESS-HIDDEN): on FLOW-CANCEL-REPAIR the 维修进度 line of the right column is
	# on screen at the capture — its glyph ink band inside the area's visible rect (geometry) and ink drawn there (pixels).
	if tag.contains("FLOW-CANCEL-REPAIR") and fm.panel != null and fm.panel.is_visible_in_tree():
		var prog := b9_progress_line(img)
		rec["b9_progress_line"] = prog
		ok(tag + ": R9g14b9 R1 维修进度 line on screen whole (ink band inside the visible rect)", prog.get("inside", false), prog)
		ok(tag + ": R9g14b9 R1 维修进度 line drawn in the PNG (ink across its middle row)", prog.get("mid_ink", 0) >= B9_LINE_INK_MIN, prog)
	# R9g14b9 (R2): with the tutorial box open (12SLOT-tutorial / -locate), the map title / tool row is wholly visible or
	# wholly covered (no sliver above the box edge); the known 1280@125 title case is recorded apart.
	var tb: Array = b9_tool_row_bad()
	if not b9_tool_row_cover().is_empty():
		rec["b9_tool_row"] = b9_tool_row_cover()
		rec["b9_tool_row_known"] = tb[1]
		eq(tag + ": R9g14b9 R2 map title / tool row wholly visible or wholly covered by the tutorial box (no sliver)", tb[0], [])
	return rec


## R9g14b9 (R1): luminance jumps along the middle row of a text line that mark drawn glyphs (a one-line label of ≥ 4
## ideographs crosses ≥ 20 in the b7 / b8 PNGs; a blank row 0).
const B9_LINE_INK_MIN := 8


## R9g14b9 (R1): the 维修进度 label of the selection panel's whole-line area at the capture: its rect, glyph ink band
## (R3.ink_band, the unit the whole-line rule now uses), the area's visible rect, and the PNG ink across the band's middle.
func b9_progress_line(img: Image) -> Dictionary:
	for sc in fm.panel.find_children("*", "ScrollContainer", true, false):
		if not sc.has_meta("whole_lines") or not sc.is_visible_in_tree():
			continue
		for l in sc.find_children("*", "Label", true, false):
			if not l.is_visible_in_tree() or not l.text.begins_with("维修进度"):
				continue
			var g: Rect2 = l.get_global_rect()
			var sb: StyleBox = l.get_theme_stylebox("normal")
			var mt: float = sb.get_margin(SIDE_TOP) if sb != null else 0.0
			var band: Vector2 = B8_R3.ink_band(l)
			var free: float = maxf(0.0, g.size.y - mt - (sb.get_margin(SIDE_BOTTOM) if sb != null else 0.0) - l.get_line_height())
			var t0: float = g.position.y + mt + (free * 0.5 if l.vertical_alignment == VERTICAL_ALIGNMENT_CENTER else (free if l.vertical_alignment == VERTICAL_ALIGNMENT_BOTTOM else 0.0))
			var ink := Vector2(t0 + band.x, t0 + band.y)
			var r := b8_visible_rect(sc)
			var mid := -1
			if img != null:
				var y := int(floorf((ink.x + ink.y) * 0.5))
				var w: float = l.get_theme_font("font").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size("font_size")).x
				mid = 0
				var prev := -1.0
				for x in range(int(g.position.x), mini(int(g.position.x + w), img.get_width())):
					var lum: float = img.get_pixel(x, y).get_luminance()
					if prev >= 0.0 and absf(lum - prev) > 0.2:
						mid += 1
					prev = lum
			return {"text": l.text, "rect": [g.position.x, g.position.y, g.size.x, g.size.y], "ink": [ink.x, ink.y],
				"visible": [r.position.y, r.end.y], "inside": l.get_visible_line_count() == 1 and ink.x >= r.position.y - 0.5 and ink.y <= r.end.y + 0.5,
				"mid_ink": mid}
	return {"found": false}
