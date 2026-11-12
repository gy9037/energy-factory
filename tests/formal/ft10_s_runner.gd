extends "res://tests/formal/ft10_h_runner.gd"
## FT-10 S session settings (contract v0.2.1 §7.4 display rules; U2=A 2026-10-22; dispatch
## R/tasks/FT10-S-session-settings-dispatch.md). The real formal main in a SubViewport on pinned clocks,
## keys through SubViewport.push_input, real Session / WorldStore on verified dirs under --scratch.
## OPEN    the 设置… entry opens a modal over the idle map with no other layer; the focus starts on the
##         selected scale; the note says 仅本次有效/未保存; motion / window / keys are stated as not wired;
##         opening / browsing / closing writes nothing (world bytes, seq, selection, input, cash,
##         observations, tutorial view unchanged).
## SCALE   100 / 125 / 150 apply at once to the theme font, map HUD, build menu, selection panel, expansion
##         dialog and layout draft; the panel shows the value and source; the world is untouched.
## THEME   auto follows the local clock and 06:00–18:00; day / night apply at once to map, layout and B04
##         rows; 自动 clears the startup theme CLI for this session (§7.4); no world change.
## DEFAULT 恢复默认（本会话） -> 100% + auto (including a startup CLI), no write.
## NOFILE  before / after a full settings session: the save root tree is identical, the save root and the
##         default root hold no settings / .cfg name, and the panel source names no file API or settings
##         path; the world / seq do not change.
## MODAL   settings never opens over a trade confirmation, expansion dialog, layout draft, recovery card,
##         tutorial panel or information page, nor while the map is building/moving; a recovery card that
##         opens later is drawn above settings and Esc closes it first.
## FOCUS   Tab / Shift+Tab / arrows stay in settings; Esc closes only settings and returns the focus; F1
##         opens help over settings (topic H13), Esc closes help first; T does nothing while settings is up.
## ANCHOR  settings/ui_scale and settings/theme resolve, open the panel and focus the selected row (from help
##         and from the map); settings/display|motion|keys|save stay NOT_FOUND (nothing opens); H12 / H13
##         bodies name the session-only settings and the not-wired items.
## GEOM    1280x720 @100 / @150, 1920x1080 @150 (offscreen SubViewport): panel inside, labels unclipped,
##         every button reachable. SHOTS (--job=shots) the same as PNG.
## Run: Godot --headless --path <worktree> --script tests/formal/ft10_s_runner.gd ++ --scratch=<abs> --out=<abs>

const LayoutSpecS = preload("res://src/formal/ui/layout_spec.gd")
const SettingsPanel = preload("res://src/formal/ui/settings_panel.gd")
const FieldView = preload("res://src/formal/ui/field_view.gd")
const R3Style = preload("res://src/formal/ui/r3_style.gd")
const SaveRoot = preload("res://src/formal/save/save_root.gd")


func _initialize() -> void:
	_run_s()


func _run_s() -> void:
	var out := ""
	var job_ := "all"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
		if a.begins_with("--scratch="): scratch = a.substr(10)
		if a.begins_with("--screens="): screens = a.substr(10)
		if a.begins_with("--job="): job_ = a.substr(6)
	var t0 := Time.get_ticks_msec()
	cur = "S-00"
	if not ok("absolute scratch", scratch.is_absolute_path(), scratch) or not ok("bounded job", job_ in ["all", "shots"], job_):
		_finish(out, t0)
		return
	cat = Catalog.load_dir()["catalog"]
	eco = Econ.load_dir()["eco"]
	await process_frame
	await process_frame
	if job_ == "shots":
		if ok("screens inside output", screens.is_absolute_path() and screens.begins_with(out.get_base_dir() + "/"), screens):
			DirAccess.make_dir_recursive_absolute(screens)
			await case_s_geometry(true)
			var f := FileAccess.open(out.get_base_dir().path_join("shots.json"), FileAccess.WRITE)
			f.store_string(JSON.stringify(shots, "  "))
			f.close()
	else:
		await case_s_open()
		await case_s_scale()
		await case_s_theme()
		await case_s_defaults()
		await case_s_no_files()
		await case_s_modal()
		await case_s_focus()
		await case_s_anchors()
		await case_s_geometry(false)
	await unmount_fm()
	_finish(out, t0)


# ---------------------------------------------------------------- helpers


func sp():
	return fm.settings_panel


func font_size() -> int:
	return fm.theme.default_font_size if fm.theme != null else -1


func settings_open() -> void:
	fm.settings_btn.pressed.emit()
	await still_frames(2)


## mount_fm with extra command-line user args (for --theme=).
func mount_args(dir: String, size_: Vector2i, pct: int, extra: Array) -> void:
	await unmount_fm()
	shot_requested_ui_percent = pct
	vp = SubViewport.new()
	vp.size = size_
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	fm = FormalMain.new()
	fm.autostart = false
	vp.add_child(fm)
	fm.session_hook = func(s):
		s.wall_clock = func(): return wall
		s.mono_clock = func(): return mono
		s.nonce_bytes = func(): return next_bytes()
	var args: Array = ["--verification-dir=" + dir]
	if pct > 0:
		args.append("--ui-scale=%d" % pct)
	args.append_array(extra)
	fm.boot(PackedStringArray(args))
	await process_frame
	await process_frame


## UI-IMPL-R3 S1: auto follows the OPERATING clock of the loaded world (was: the computer's local hour).
func clock_theme() -> String:
	return R3Style.theme_for_operating(fm.session.eco, fm.session.world["t"])


## Every file / directory below dir with a hash (a directory marker ends with /).
func tree(dir: String) -> Dictionary:
	var out := {}
	_walk(dir, "", out)
	return out


func _walk(dir: String, rel: String, out: Dictionary) -> void:
	var d := DirAccess.open(dir)
	if d == null:
		return
	for f in d.get_files():
		var p := dir.path_join(f)
		out[rel.path_join(f)] = FileAccess.get_sha256(p)
	for sub in d.get_directories():
		out[rel.path_join(sub) + "/"] = "dir"
		_walk(dir.path_join(sub), rel.path_join(sub), out)


## Names that would be a settings file / generation / pending file (case-insensitive, recursive).
func settings_names(dir: String) -> Array:
	var out: Array = []
	_names_below(dir, "", out)
	return out


func _names_below(dir: String, rel: String, out: Array) -> void:
	var d := DirAccess.open(dir)
	if d == null:
		return
	for f in d.get_files():
		var low := f.to_lower()
		if "settings" in low or low.ends_with(".cfg") or ".cfg." in low:
			out.append(rel.path_join(f))
	for sub in d.get_directories():
		var low := sub.to_lower()
		if "settings" in low or low.ends_with(".cfg") or ".cfg." in low:
			out.append(rel.path_join(sub) + "/")
		_names_below(dir.path_join(sub), rel.path_join(sub), out)


func source_text(p: String) -> String:
	return FileAccess.get_file_as_string(p)


## Own summary name (the inherited tree prints FT07_SESSION); same JSON shape and exit rule.
func _finish(out: String, t0: int) -> void:
	var fails := results.filter(func(r): return not r["ok"])
	for r in fails:
		print("FAIL [%s] %s :: %s" % [r["case"], r["name"], r["detail"]])
	var summary := {"runner": "tests/formal/ft10_s_runner.gd", "checks": results.size(), "failures": fails.size(),
		"elapsed_ms": Time.get_ticks_msec() - t0, "engine": Engine.get_version_info()["string"], "results": results}
	if out != "":
		var f := FileAccess.open(out, FileAccess.WRITE)
		f.store_string(JSON.stringify(summary, "  "))
		f.close()
	print("FT10_S checks=%d failures=%d elapsed_ms=%d" % [results.size(), fails.size(), summary["elapsed_ms"]])
	quit(0 if fails.is_empty() and results.size() > 0 else 1)


# ---------------------------------------------------------------- open / defaults


func case_s_open() -> void:
	begin("S-open")
	var d := seed_dir("s-open", boot_world(A0))
	await mount_args(d, Vector2i(1280, 720), 0, [])
	var r0 := ro()
	eq("boot default: 100%, auto, source default/clock",
		[fm.settings_scale_pct, fm._theme_mode_now(), fm.settings_scale_source, fm.settings_theme_source],
		[100, "auto", "默认", "自动（经营时间）"])
	fm.view.grab_focus()
	await settings_open()
	eq("设置… opens the panel, top layer, focus on the selected scale",
		[sp().visible, fm._top_modal() == sp(), focus_owner() == sp().scale_buttons[100]],
		[true, true, true])
	eq("the note says session only / not saved", sp().note.text, SettingsPanel.NOTE)
	ok("motion / window / keys are stated as not wired",
		"减弱动态" in sp().not_wired.text and "窗口模式" in sp().not_wired.text and "快捷键" in sp().not_wired.text,
		sp().not_wired.text)
	eq("current values / sources shown", [sp().current_pct, sp().current_mode, sp().effective_theme],
		[100, "auto", clock_theme()])
	eq("opening changed no world / save / selection / input / cash / observations / tutorial", ro(), r0)
	await press_key(KEY_ESCAPE)
	eq("Esc closes only settings, focus back on the map",
		[sp().visible, focus_owner() == fm.view, fm._top_modal()], [false, true, null])
	eq("closing changed nothing", ro(), r0)
	await unmount_fm()


# ---------------------------------------------------------------- ui scale


func case_s_scale() -> void:
	begin("S-scale")
	await mount_boot("s-scale")
	var r0 := ro()
	await settings_open()
	# R9g-2 (R9d4 §4): the main window uses the type scale (8/7, 9/7); the layout draft keeps the raw percent.
	var checks := {125: [8.0 / 7.0, 18], 150: [9.0 / 7.0, 21], 100: [1.0, 16]}
	for pct in [125, 150, 100]:
		sp().scale_buttons[pct].pressed.emit()
		await still_frames(2)
		var want: Array = checks[pct]
		# UI-LAYOUT-A: the build column and the inspector take the LayoutSpec widths (README x s, D6);
		# was: menu >= 250*s measured, panel 250*s.
		var vs := Vector2(vp.size)
		var spec: Dictionary = LayoutSpecS.rects(vs, want[0], {"build": fm.menu.visible, "selected": fm.inspector_detail()})
		var menu_w: int = LayoutSpecS.metrics(vs, want[0])["build"]
		ok("scale %d: build column width = LayoutSpec" % pct,
			fm.menu.custom_minimum_size.x == menu_w and fm.menu.required_width() == menu_w,
			[fm.menu.custom_minimum_size.x, menu_w])
		eq("scale %d applies at once (theme font / map / menu / inspector / dialogs)" % pct,
			[fm.ui_scale, font_size(), fm.view.ui_scale, fm.menu.custom_minimum_size.x,
				fm.inspector.custom_minimum_size.x, fm.dialog.ui_scale, fm.layout_dlg.dview.ui_scale, fm.settings_scale_pct],
			[want[0], want[1], want[0], float(menu_w), spec["inspector"].size.x, want[0], pct / 100.0, pct])
		eq("scale %d shown in the panel with its source" % pct,
			[sp().current_pct, ("%d%%" % pct) in sp().status.text, fm.settings_scale_source],
			[pct, true, "本会话设置"])
		eq("scale %d changed no world" % pct, ro(), r0)
		ok("scale %d: the panel stays inside the window" % pct, inside(sp().box))
		ok("scale %d: labels are not clipped" % pct,
			unclipped(sp().note) and unclipped(sp().status) and unclipped(sp().not_wired))
	eq("selected scale button reflects the value", [sp().scale_buttons[100].button_pressed,
		sp().scale_buttons[125].button_pressed, sp().scale_buttons[150].button_pressed], [true, false, false])
	await press_key(KEY_ESCAPE)
	await unmount_fm()


# ---------------------------------------------------------------- theme


func case_s_theme() -> void:
	begin("S-theme")
	var d := seed_dir("s-theme", boot_world(A0))
	await mount_args(d, Vector2i(1280, 720), 100, ["--theme=night"])
	eq("boot --theme=night: map night, source startup, stored for this session",
		[fm.view.art_theme, fm._theme_mode_now(), fm.settings_theme_source, fm.settings_theme],
		["night", "night", "启动参数", ""])
	var r0 := ro()
	await settings_open()
	eq("the panel starts on the CLI theme", [sp().current_mode, sp().theme_buttons["night"].button_pressed], ["night", true])
	sp().theme_buttons["day"].pressed.emit()
	await still_frames(2)
	eq("day applies at once to map / layout / status",
		[fm.view.art_theme, fm.layout_dlg.dview.art_theme, fm._theme_mode_now(), fm.settings_theme_source, sp().current_mode],
		["day", "day", "day", "本会话设置", "day"])
	eq("theme changed no world / save / selection", ro(), r0)
	sp().theme_buttons["auto"].pressed.emit()
	await still_frames(2)
	eq("自动 clears the startup CLI for this session and follows the clock",
		[fm.theme_fixed, fm._theme_mode_now(), fm.view.art_theme, sp().current_mode],
		["", "auto", clock_theme(), "auto"])
	eq("自动 changed no world", ro(), r0)
	sp().theme_buttons["night"].pressed.emit()
	await still_frames(2)
	eq("night applies again", [fm.view.art_theme, sp().current_mode], ["night", "night"])
	eq("clock boundaries: 05 night, 06 day, 17 day, 18 night",
		[FieldView.theme_for_hour(5), FieldView.theme_for_hour(6), FieldView.theme_for_hour(17), FieldView.theme_for_hour(18)],
		["night", "day", "day", "night"])
	await press_key(KEY_ESCAPE)
	await unmount_fm()


# ---------------------------------------------------------------- defaults


func case_s_defaults() -> void:
	begin("S-defaults")
	await mount_boot("s-defaults")
	await settings_open()
	sp().scale_buttons[150].pressed.emit()
	sp().theme_buttons["night"].pressed.emit()
	await still_frames(2)
	eq("before defaults: 150% / night", [fm.ui_pct, fm.view.art_theme], [150, "night"])
	var r0 := ro()
	sp().defaults_btn.pressed.emit()
	await still_frames(2)
	eq("恢复默认（本会话）: 100% + auto, sources default",
		[fm.ui_scale, font_size(), fm.view.art_theme, sp().current_pct, sp().current_mode,
			fm.settings_scale_source, fm.settings_theme_source, fm.theme_fixed],
		[1.0, 16, clock_theme(), 100, "auto", "默认（本会话）", "默认（自动）", ""])
	eq("defaults changed no world", ro(), r0)
	ok("defaults panel still inside / labels unclipped", inside(sp().box) and unclipped(sp().status))
	await press_key(KEY_ESCAPE)
	await unmount_fm()


# ---------------------------------------------------------------- no file


func case_s_no_files() -> void:
	begin("S-no-file")
	await mount_boot("s-no-file")
	var save_root: String = fm.session.root
	var default_root: String = SaveRoot.resolve(PackedStringArray())["root"]
	var files0 := tree(save_root)
	var names0 := settings_names(save_root)
	var def0 := settings_names(default_root)
	var r0 := ro()
	eq("before: no settings / cfg name under the save root", names0, [])
	eq("before: no settings / cfg name under the default root", def0, [])
	await settings_open()
	sp().scale_buttons[150].pressed.emit()
	sp().theme_buttons["night"].pressed.emit()
	await still_frames(2)
	sp().scale_buttons[125].pressed.emit()
	sp().theme_buttons["auto"].pressed.emit()
	await still_frames(2)
	sp().defaults_btn.pressed.emit()
	await still_frames(2)
	await press_key(KEY_ESCAPE)
	eq("after: no settings / cfg name under the save root", settings_names(save_root), [])
	eq("after: no settings / cfg name under the default root", settings_names(default_root), [])
	eq("after: the whole save-root tree (names + hashes) is unchanged", tree(save_root), files0)
	eq("after: world / saved seq / selection / input / cash / observations / tutorial unchanged", ro(), r0)
	var src := source_text("res://src/formal/ui/settings_panel.gd")
	for token in ["FileAccess", "DirAccess", "ConfigFile", "ResourceSaver", "FileDialog", "user://", ".cfg", "settings-"]:
		ok("settings panel source names no " + token, not token in src)
	var host := source_text("res://src/formal/formal_main.gd")
	ok("formal main keeps no settings file / file API / user:// fallback",
		not "settings-" in host and not ".cfg" in host and not "user://" in host
		and not "FileAccess" in host and not "ConfigFile" in host)
	await unmount_fm()


# ---------------------------------------------------------------- modal arbitration


func case_s_modal() -> void:
	begin("S-modal")
	await mount_boot("s-modal")
	var opens := {
		"confirmation": func(): fm._open_new_round(),
		"expansion dialog": func(): fm._open_expansion(fm.cat.fields["F01"]["expansions"][0]),
		"layout draft": func(): fm._open_layout(),
		"recovery card": func(): fm.recovery_results.show_report(PackedStringArray(["S fixture"])),
		"tutorial panel": func(): fm._open_tutorial(),
		"information page": func(): fm._open_information("devices"),
	}
	var layers := {"confirmation": fm.confirm, "expansion dialog": fm.dialog, "layout draft": fm.layout_dlg,
		"recovery card": fm.recovery_results, "tutorial panel": fm.tutorial_panel, "information page": fm.information}
	for k in opens:
		fm.view.grab_focus()
		opens[k].call()
		await still_frames(2)
		eq("fixture: %s is open" % k, layers[k].visible, true)
		await settings_open()
		eq("settings does not open over the %s" % k, [sp().visible, fm._top_modal() == layers[k]], [false, true])
		await press_key(KEY_ESCAPE)
		if k == "layout draft":
			# The layout contract: Esc never closes the draft (it only closes its own confirmation).
			eq("the layout draft keeps its own Esc rule (settings did not take it)", layers[k].visible, true)
			fm.layout_dlg.close_view()
		else:
			eq("the %s still closes with one Esc (settings did not take it)" % k, layers[k].visible, false)
		await still_frames(1)
	# The map input is not idle (build mode): the entry refuses instead of stealing the build.
	fm.view.grab_focus()
	fm.input.begin_build("G1")
	await still_frames(1)
	await settings_open()
	eq("settings does not open while building", [sp().visible, fm._top_modal() == null, fm.building_kind()], [false, true, "G1"])
	fm.input.end_build()
	await still_frames(1)
	# A recovery card raised while settings is open is drawn above it; Esc closes the card first.
	await settings_open()
	fm.recovery_results.show_report(PackedStringArray(["S fixture"]))
	await still_frames(2)
	eq("a recovery card over settings is the top layer", [sp().visible, fm._top_modal() == fm.recovery_results], [true, true])
	await press_key(KEY_ESCAPE)
	eq("Esc closes the recovery card first, settings stays", [fm.recovery_results.visible, sp().visible], [false, true])
	eq("focus returns to settings", sp().is_ancestor_of(focus_owner()) or focus_owner() == sp(), true)
	await press_key(KEY_ESCAPE)
	eq("the next Esc closes settings", [sp().visible, focus_owner() == fm.view], [false, true])
	await unmount_fm()


# ---------------------------------------------------------------- focus / Esc stack


func case_s_focus() -> void:
	begin("S-focus")
	await mount_boot("s-focus")
	var r0 := ro()
	fm.view.grab_focus()
	await settings_open()
	for i in 12:
		await press_key(KEY_TAB)
		ok("Tab %d stays inside settings" % (i + 1), sp().is_ancestor_of(focus_owner()) or focus_owner() == sp())
	for i in 4:
		await press_key(KEY_TAB, true)
		ok("Shift+Tab %d stays inside settings" % (i + 1), sp().is_ancestor_of(focus_owner()) or focus_owner() == sp())
	await press_key(KEY_LEFT)
	await press_key(KEY_DOWN)
	ok("arrows stay inside settings and do not move the map", sp().is_ancestor_of(focus_owner()) or focus_owner() == sp())
	eq("focus keys did not change the world / selection / input", ro(), r0)
	await press_key(KEY_T)
	eq("T does nothing while settings is up", fm.tutorial_panel.visible, false)
	await press_key(KEY_F1)
	await still_frames(2)
	eq("F1 opens help over settings, topic H13", [fm.help_panel.visible, fm._top_modal() == fm.help_panel, fm.help_panel.topic],
		[true, true, "H13"])
	await press_key(KEY_ESCAPE)
	eq("Esc closes help first, settings stays", [fm.help_panel.visible, sp().visible], [false, true])
	ok("help close returns the focus to settings", sp().is_ancestor_of(focus_owner()) or focus_owner() == sp())
	await press_key(KEY_ESCAPE)
	eq("the next Esc closes settings, focus on the map", [sp().visible, focus_owner() == fm.view], [false, true])
	eq("the whole focus / Esc stack changed no world", ro(), r0)
	await unmount_fm()


# ---------------------------------------------------------------- help anchors


func case_s_anchors() -> void:
	begin("S-anchor-help")
	await mount_boot("s-anchor")
	var r0 := ro()
	fm.view.grab_focus()
	await f1()
	hp().show_topic("H12")
	await still_frames(1)
	eq("H12 offers settings/theme first", hp().anchors_for("H12")[0], "settings/theme")
	ok("settings/theme label names the session-only panel",
		"设置" in HelpPanel.anchor_label("settings/theme") and "会话内" in HelpPanel.anchor_label("settings/theme"),
		HelpPanel.anchor_label("settings/theme"))
	var b: Button = null
	for x in hp().anchor_buttons:
		if x.get_meta("anchor") == "settings/theme":
			b = x
	ok("H12 has a settings/theme anchor button", b != null)
	b.pressed.emit()
	await still_frames(3)
	eq("H12 定位: help closes, settings opens, focus on the theme row",
		[hp().visible, sp().visible, fm._top_modal() == sp(), focus_owner() == sp().theme_buttons[sp().current_mode]],
		[false, true, true, true])
	eq("H12 定位: read-only", ro(), r0)
	await press_key(KEY_ESCAPE)
	eq("settings closes after the H12 anchor, focus on the map", [sp().visible, focus_owner() == fm.view], [false, true])

	begin("S-anchor-map")
	var r: Dictionary = fm.request_anchor("settings/ui_scale", {"fid": "F01", "device_id": 0, "source_key": ""})
	await still_frames(2)
	eq("settings/ui_scale resolves and opens the panel", [r["ok"], r["deferred"], sp().visible, fm._top_modal() == sp()], [true, false, true, true])
	eq("it focuses the selected scale row", focus_owner() == sp().scale_buttons[fm.settings_scale_pct], true)
	eq("the anchor changed no world", ro(), r0)
	await press_key(KEY_ESCAPE)
	for s in ["display", "motion", "keys", "save"]:
		var rr: Dictionary = fm.request_anchor("settings/" + s, {"fid": "F01", "device_id": 0, "source_key": ""})
		await still_frames(2)
		eq("settings/%s stays NOT_FOUND, nothing opens" % s,
			[rr["ok"], rr["reasons"][0]["why"], sp().visible, fm._top_modal()], [false, "SETTINGS_NOT_WIRED", false, null])
	eq("the NOT_FOUND anchors changed no world", ro(), r0)

	begin("S-anchor-help-H13")
	await f1()
	hp().show_topic("H13")
	await still_frames(1)
	var anchors: Array = hp().anchors_for("H13")
	eq("H13 offers the wired scale anchor and the not-wired keys anchor",
		["settings/ui_scale" in anchors, "settings/keys" in anchors], [true, true])
	var keys_btn: Button = null
	for x in hp().anchor_buttons:
		if x.get_meta("anchor") == "settings/keys":
			keys_btn = x
	keys_btn.pressed.emit()
	await still_frames(2)
	eq("H13 settings/keys: stated NOT_FOUND, help stays, settings stays closed",
		[hp().visible, sp().visible, hp().result.text.begins_with("未找到定位目标")], [true, false, true])
	var scale_btn: Button = null
	for x in hp().anchor_buttons:
		if x.get_meta("anchor") == "settings/ui_scale":
			scale_btn = x
	scale_btn.pressed.emit()
	await still_frames(3)
	eq("H13 settings/ui_scale: help closes, settings opens on the scale row",
		[hp().visible, sp().visible, focus_owner() == sp().scale_buttons[fm.settings_scale_pct]], [false, true, true])
	await press_key(KEY_ESCAPE)
	eq("H13 anchor body wording: session-only, not persisted",
		["会话" in HelpPanel.BODIES["H13"], "持久化尚未接入" in HelpPanel.BODIES["H13"],
		"减弱动态" in HelpPanel.BODIES["H13"]], [true, true, true])
	# R9g14b7 (A5): H12 follows the design copy (“可在设置手动选择白天或夜晚……本版本设置仅本次会话生效。”): no 设置页 /
	# 持久化尚未接入 (development wording); read on the visible text (R3.plain: no zero-width joins).
	var h12: String = load("res://src/formal/ui/r3_style.gd").plain(HelpPanel.BODIES["H12"])
	eq("H12 anchor body wording: session-only (b7: design copy, no 持久化尚未接入)",
		["可在设置手动选择白天或夜晚" in h12, "仅本次会话生效" in h12, "持久化尚未接入" in h12,
		"06:00–18:00" in h12], [true, true, false, true])
	await unmount_fm()


# ---------------------------------------------------------------- geometry / shots


func case_s_geometry(take: bool) -> void:
	for cfg in [[Vector2i(1280, 720), 100], [Vector2i(1280, 720), 150], [Vector2i(1920, 1080), 150]]:
		var tag := "s-%dx%d-%d" % [cfg[0].x, cfg[0].y, cfg[1]]
		begin("S-geom-" + tag)
		await mount_boot(tag, cfg[0], cfg[1])
		fm.h_select(dev("G1"))
		fm.view.grab_focus()
		await settings_open()
		eq(tag + ": boot scale shown", sp().current_pct, cfg[1])
		ok(tag + ": panel inside the window", inside(sp().box))
		for l in [sp().note, sp().status, sp().not_wired]:
			ok(tag + ": " + l.name + " not clipped", unclipped(l), [l.size, l.get_combined_minimum_size()])
		var all_in := true
		for p in SettingsPanel.SCALES:
			all_in = all_in and inside(sp().scale_buttons[p])
		for m in SettingsPanel.MODES:
			all_in = all_in and inside(sp().theme_buttons[m])
		all_in = all_in and inside(sp().defaults_btn) and inside(sp().close_btn)
		ok(tag + ": every setting control / button inside the window", all_in)
		ok(tag + ": focus owner visible inside the window", focus_owner() != null and focus_owner().is_visible_in_tree() and inside(focus_owner()))
		if take:
			var rec: Dictionary = await shot(tag)
			rec["settings"] = {"pct": sp().current_pct, "mode": sp().current_mode, "effective": sp().effective_theme,
				"note": sp().note.text, "status": sp().status.text, "box_rect": str(sp().box.get_global_rect())}
		await press_key(KEY_ESCAPE)
		await unmount_fm()
