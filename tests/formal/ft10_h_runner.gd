extends "res://tests/formal/ft10_t1b_runner.gd"
## FT-10 H help (contract v0.2.1 §5.1 HelpUI.open / return_to_source, §6 anchors / modals / return,
## §8.2 V10-08 parts). The real formal main in a SubViewport on pinned clocks, keys through
## SubViewport.push_input, real Session / WorldStore on verified dirs under --scratch.
## OPEN    help opens from the map (F1 / 帮助…), every information page, a device action, the layout, the
##         tutorial panel (阅读…) and over a confirmation, with the topic of that place; it is the top layer,
##         focus on its topic; read-only: world bytes / seq / t / coins / RP / selection / field / map input /
##         cash events / observations unchanged, no tutorial write.
## BODY    H01..H11 / H14 bodies (key facts: 四段电网, 100 热量 / 10 寿命秒, 120 研究点 / 缺 119 (b7), 0.8 / 1.6, mE,
##         固定价, 两步确认, 10%, 8 小时, 云存档未启用); H12 / H13 bodies name the session-only settings
##         (ui_scale / theme wired, motion / keys / save not); the tutorial panel no longer says the body is pending.
## ANCHOR  the fixed table: region / ops flow-cash-risk / research / devices select-upgrade-repair-sell /
##         layout save-apply-confirm / settings ui_scale-theme succeed with the mapped focus_key focused
##         (read-only, the map selection unchanged); NOT_FOUND for an unknown field / node / anchor, a field
##         not enabled, a device gone / in another field / hidden by the filter / repair of a non-generator,
##         layout/confirm without the apply confirmation, settings display / motion / keys / save: nothing
##         opened, nothing selected (no neighbour), help stays.
##         A 定位 with a modal below help is held (one, the last) and re-checked when that closes.
## RETURN  closing help returns the focus to its source (map, page entry, page control, layout, confirm);
##         a source gone (sold device row, filtered) -> the page title / map view, never a neighbour.
## ESC     Esc closes only help over a page / layout / confirmation / tutorial panel; a recovery card that
##         opens over help is above it and closes first; a completion toast waits behind help.
## SEEN    opening / browsing / locating never records seen_help; 标记已阅读 = one real
##         submit("tutorial",["seen_help",id]) (only seq / tutorial change), then NO_CHANGE; a failed save:
##         not saved, retry, 10 failing retries change nothing, a success once; a new PID reads it.
## SKIP    (T1b-fix P2-1) 开始引导 -> panel 跳过全部引导 with no record says 本次 / 下次启动会再提示;
##         a new PID shows the card again; with records the T1b wording stays.
## H-FIX   (P1-①) help open: Esc / Tab / keys go to the one drawn highest of help and the confirmation /
##         recovery card above it: 确认 -> F1 -> a recovery card closes the card, then help, then the
##         confirmation (focus / selection / world / saved seq unchanged); without help confirmation first.
##         (P2-1) the tutorial help row has only 阅读…: no seen_help without opening the body; 阅读… -> the
##         body -> 标记已阅读 saves once.
## KEYS    F1 (no modifier) opens, Tab stays in help, Enter on a topic switches it, focus visible.
## GEOM    1280x720 @100 / @150, 1920x1080 @150 (offscreen SubViewport): help box inside, every topic body
##         fully in view (no scrolling needed), labels not clipped, buttons inside. SHOTS (--job=shots).
## Run: Godot --headless --path <worktree> --script tests/formal/ft10_h_runner.gd ++ --scratch=<abs> --out=<abs>

const HelpPanel = preload("res://src/formal/ui/help_panel.gd")
## R9g14b7: help bodies carry zero-width line-break joins (R3.cjk); facts are read on R3.plain(text).
const R3P = preload("res://src/formal/ui/r3_style.gd")
## A recovery result record (fixture) for the host's own card path.
const REC := {"ticks": 120, "trunc_ms": 0, "dropped_ticks": 0, "repairs": 0, "first_aid": 0, "heat_broken": 0, "bankrupt": 0,
	"coins_uC": "0", "rp_uRP": "0"}


func _initialize() -> void:
	_run_h()


func _run_h() -> void:
	var out := ""
	var job_ := "all"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
		if a.begins_with("--scratch="): scratch = a.substr(10)
		if a.begins_with("--screens="): screens = a.substr(10)
		if a.begins_with("--job="): job_ = a.substr(6)
	var t0 := Time.get_ticks_msec()
	cur = "H-00"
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
			await case_h_geometry(true)
			var f := FileAccess.open(out.get_base_dir().path_join("shots.json"), FileAccess.WRITE)
			f.store_string(JSON.stringify(shots, "  "))
			f.close()
	else:
		await case_h_open()
		await case_h_bodies()
		await case_h_anchors()
		await case_h_anchor_ui()
		await case_h_deferred()
		await case_h_return()
		await case_h_esc()
		await case_hfix_esc()
		await case_h_seen()
		await case_hfix_seen()
		await case_h_seen_fault()
		await case_h_skip()
		await case_h_keys()
		await case_h_geometry(false)
	await unmount_fm()
	_finish(out, t0)


# ---------------------------------------------------------------- helpers


func hp():
	return fm.help_panel


## Everything help must not change: world bytes, saved seq, selection, field, map input, cash events,
## the published observation id, the tutorial view.
func ro() -> Array:
	return [Codec2.payload_text(fm.session.world), fm.session.store.seq_hw, fm.selected, fm.fid, fm.input.st,
		fm.session.cash_events().size(), fm.session.observations.publication_id, pick(tv(fm.session))]


func mount_boot(tag: String, size_ := Vector2i(1280, 720), pct := 100) -> String:
	var d := seed_dir(tag, boot_world(A0))
	await mount_fm(d, size_, pct)
	fm.session.take_completions()
	return d


## The id of the first device of kind on F01.
func dev(kind: String) -> int:
	for d in fm.session.world["devices"]:
		if d["field"] == "F01" and d["kind"] == kind:
			return d["id"]
	return 0


func f1() -> void:
	await press_key(KEY_F1)


func help_is(label: String, topic: String) -> void:
	eq(label + ": help open, the top layer, topic, focus on its topic entry",
		[hp().visible, fm._top_modal() == hp(), hp().topic, focus_owner() == hp().topic_buttons.get(topic)], [true, true, topic, true])


## Closes help with a real Esc.
func esc() -> void:
	await press_key(KEY_ESCAPE)


func rq(a: String) -> Dictionary:
	return fm.request_anchor(a, {"fid": "F01", "device_id": 0, "source_key": ""})


func nf_why(r: Dictionary) -> String:
	return r["reasons"][0]["why"] if not r["ok"] else ""


func focus_key() -> String:
	var f := focus_owner()
	return f.get_meta("focus_key", "") if f != null else ""


# ---------------------------------------------------------------- open


func case_h_open() -> void:
	begin("H-open-map")
	await mount_boot("h-open")
	fm.view.grab_focus()
	var r0 := ro()
	await f1()
	help_is("F1 on the map, nothing selected", "H01")
	eq("opening help wrote / changed nothing", ro(), r0)
	await esc()
	eq("Esc: help closed, focus back on the map", [hp().visible, focus_owner() == fm.view, fm._top_modal()], [false, true, null])
	fm.h_select(dev("G1"))
	fm.view.grab_focus()
	r0 = ro()
	fm.help_btn.pressed.emit()
	await still_frames(1)
	help_is("帮助… with a device selected", "H02")
	eq("context: the field and the selected device", [hp().context["fid"], hp().context["device_id"]], ["F01", dev("G1")])
	ok("device anchor offered for the selected device", "devices/F01/%d/select" % dev("G1") in hp().anchors_for("H02"), hp().anchors_for("H02"))
	for hid in Progress.HELP_IDS:
		hp().topic_buttons[hid].pressed.emit()
		await still_frames(1)
	eq("browsing all 14 topics wrote / changed nothing (no seen_help)", ro(), r0)
	await esc()
	eq("closed: focus on the map, the selection kept", [focus_owner() == fm.view, fm.selected], [true, dev("G1")])
	eq("help over the map: read-only", ro(), r0)

	begin("H-open-pages")
	var pages := {"region": "H06", "operations": "H01", "research": "H04", "devices": "H02"}
	for page in pages:
		fm.information_buttons[page].grab_focus()
		fm._open_information(page)
		await still_frames(2)
		var src := focus_owner()
		r0 = ro()
		await f1()
		help_is("F1 on the %s page" % page, pages[page])
		eq(page + ": the page stays open below help", [fm.information.visible, fm.information.page], [true, page])
		await esc()
		eq(page + ": Esc closes only help, focus back on the page control", [hp().visible, fm.information.visible, focus_owner() == src], [false, true, true])
		eq(page + ": read-only", ro(), r0)
		await esc()
		eq(page + ": the page closes on the next Esc, focus on its entry", [fm.information.visible, focus_owner() == fm.information_buttons[page]], [false, true])

	begin("H-open-device-action")
	fm._open_information("devices")
	await still_frames(2)
	fm.information.choose_device(dev("G1"))
	fm.information._refresh()
	await still_frames(2)
	for pair in [["upgrade", "H05"], ["repair", "H03"], ["sell", "H10"]]:
		var b: Button = fm.information.device_actions[pair[0]]
		b.grab_focus()
		r0 = ro()
		await f1()
		help_is("F1 on the device action " + pair[0], pair[1])
		eq(pair[0] + ": context is the page device", hp().context["device_id"], dev("G1"))
		await esc()
		eq(pair[0] + ": focus back on the action button, read-only", [focus_owner() == b, ro() == r0], [true, true])
	fm.information.close()
	await still_frames(1)

	begin("H-open-layout")
	fm._open_layout()
	await still_frames(2)
	var items0: Array = fm.layout_dlg.items.duplicate(true)
	r0 = ro()
	await f1()
	help_is("F1 in the layout", "H09")
	await esc()
	eq("Esc closes only help; the layout and its draft stay; focus on the draft map",
		[hp().visible, fm.layout_dlg.visible, fm.layout_dlg.items == items0, focus_owner() == fm.layout_dlg.dview], [false, true, true, true])
	eq("layout: read-only", ro(), r0)
	fm.layout_dlg.close_view()
	await still_frames(1)

	begin("H-open-confirm")
	fm.h_select(dev("G1"))
	fm._open_upgrade()
	await still_frames(1)
	var cf := focus_owner()
	r0 = ro()
	await f1()
	help_is("F1 over the upgrade confirmation", "H05")
	ok("help drawn above the confirmation", hp().get_index() > fm.confirm.get_index())
	await esc()
	eq("Esc closes only help: the confirmation stays (nothing confirmed), focus back in it",
		[hp().visible, fm.confirm.visible, focus_owner() == cf, fm.confirm_args.get("tag")], [false, true, true, "upgrade"])
	eq("confirm: read-only", ro(), r0)
	await esc()
	eq("the confirmation closes on the next Esc", fm.confirm.visible, false)

	begin("H-open-tutorial")
	await unmount_fm()
	seed_dir("h-open-tut", world_with({"completed": ["TUT-01"], "guided": true}))
	await mount_fm(scratch.path_join("h-open-tut"), Vector2i(1280, 720), 100)
	fm.session.take_completions()
	fm.tutorial_btn.pressed.emit()
	await still_frames(1)
	fm.tutorial_panel.review("TUT-01")
	await still_frames(1)
	var rd: Button = fm.tutorial_panel.help_rows["H02"]["read"]
	rd.grab_focus()
	r0 = ro()
	rd.pressed.emit()
	await still_frames(1)
	help_is("阅读… of H02 in the tutorial review", "H02")
	ok("help above the tutorial panel", hp().get_index() > fm.tutorial_panel.get_index())
	await esc()
	eq("Esc closes only help; the panel stays, focus back on 阅读…", [hp().visible, fm.tutorial_panel.visible, focus_owner() == rd], [false, true, true])
	eq("tutorial: read-only (阅读… records nothing)", ro(), r0)
	ok("tutorial help row: no pending-body note any more", not "待帮助页接入" in fm.tutorial_panel.help_rows["H01"]["text"].text, fm.tutorial_panel.help_rows["H01"]["text"].text)
	# FT-10 H-fix P2-1 (migrated): the row's only button is 阅读…; 标记已阅读 is in the help body.
	eq("tutorial help row H02: only 阅读… (no direct 标记已阅读)",
		fm.tutorial_panel.help_rows["H02"]["row"].get_children().filter(func(c): return c is Button).map(func(c): return c.text), ["阅读…"])
	await f1()
	help_is("F1 over the tutorial review of TUT-01", "H01")
	await esc()
	await esc()
	await unmount_fm()


# ---------------------------------------------------------------- bodies


func case_h_bodies() -> void:
	begin("H-bodies")
	await mount_boot("h-bodies")
	await f1()
	var facts := {"H01": ["N1", "N2", "N3", "N4", "四段", "全部弃掉"], "H02": ["L 形", "R 旋转", "AA–AJ", "永久禁建"],
		"H03": ["100 热量", "10 寿命秒", "5 秒", "10 秒", "T2-01", "救助", "不会要求你故意"], "H04": ["120 研究点", "119 研究点", "不会让你少赚"],
		"H05": ["T1-01", "T4-01", "×0.8", "×1.6"], "H06": ["F01 免费", "两段", "三段", "永久禁建"], "H07": ["mE", "1000 mE", "既充又放"],
		"H08": ["固定", "六个时段", "1440"], "H09": ["两步", "确认应用", "同一个场地"], "H10": ["10%", "退 0", "净结算"],
		"H11": ["重试保存", "8 小时", "16 小时", "24 小时", "知道了"], "H12": ["06:00–18:00", "1440", "仅本次会话生效"],
		"H13": ["350 毫秒", "6 像素", "M", "F1", "T 打开教程", "Delete", "尚未接入"], "H14": ["16 个节点", "22 种设施", "6 个场地", "云存档未启用", "导览已阅"]}
	for hid in Progress.HELP_IDS:
		hp().topic_buttons[hid].pressed.emit()
		await still_frames(1)
		eq(hid + ": title and body", [hp().topic_title.text, hp().body.text.begins_with(HelpPanel.BODIES[hid])], [hid + " " + HelpPanel.TITLES[hid], true])
		var missing: Array = facts[hid].filter(func(s): return not s in R3P.plain(hp().body.text))
		eq(hid + ": key facts present", missing, [])
		ok(hid + ": has a source note", HelpPanel.SOURCE.has(hid) and HelpPanel.SOURCE[hid] != "")
		ok(hid + ": no forced damage / payment teaching", not "付费购买" in hp().body.text and not "充值" in hp().body.text)
	hp().show_topic("H14")
	await still_frames(1)
	ok("H14 shows the saved local progress", "本地进度（已保存）：成就 0／6 · 教程完成 0／8 · 已阅读帮助 0／14" in R3P.plain(hp().body.text), hp().body.text)
	# FT-10 T2-fix P2-1: the known-limits line, exactly (TUT-08 is a reading confirmation, not an operating event).
	eq("H14 known-limits line, exact (b7: plain text; 明确的阅读确认, 导览已阅 without quotes — line-end fit)", Array(R3P.plain(hp().body.text).split("\n")).filter(func(l): return l.begins_with("已知限制")),
		["已知限制：本版本设置仅本次会话有效，不保存；持久化尚未接入。教程按真实经营事件或明确的阅读确认判定完成（TUT-06 还需确认已阅读 H07、H08、H12；TUT-08 需确认已阅读本页 H14）。确认已阅读本页只表示导览已阅，不代表全部解锁或已掌握。完成历史见“通知历史…”。"])
	ok("H14: the old limits sentence is gone", not "八段教程都按真实经营事件判定完成" in hp().body.text, hp().body.text)
	for hid in ["H12", "H13"]:
		hp().show_topic(hid)
		await still_frames(1)
		for a in hp().anchors_for(hid):
			if a.begins_with("settings/"):
				var rr: Dictionary = fm.resolve_anchor(a)
				var wired: bool = a in ["settings/theme", "settings/ui_scale"]
				eq(hid + " " + a + ": " + ("wired to the session panel" if wired else "NOT_FOUND (not wired)"),
					[rr["ok"], "" if rr["ok"] else rr["reasons"][0]["why"]],
					[true, ""] if wired else [false, "SETTINGS_NOT_WIRED"])
	hp().show_topic("H11")
	await still_frames(1)
	eq("H11: no anchor, says where to look", [hp().anchor_buttons.size(), hp().anchor_note.text], [0, HelpPanel.NO_ANCHOR["H11"]])
	await esc()
	await unmount_fm()


# ---------------------------------------------------------------- anchors


## Success: the result, the page / layout and the focused control's key; read-only.
func located(label: String, a: String, page: String, key: String) -> void:
	var r0 := ro()
	var r := rq(a)
	await still_frames(3)
	var where: String = "settings" if fm.settings_panel.visible else ("layout" if fm.layout_dlg.visible else (fm.information.page if fm.information.visible else "map"))
	eq(label + ": ok, page, focused key", [r["ok"], r.get("deferred"), where, focus_key()], [true, false, page, key])
	var f := focus_owner()
	ok(label + ": the target is visible inside the window", f != null and f.is_visible_in_tree() and inside(f), f.get_global_rect() if f != null else null)
	eq(label + ": read-only (world / seq / selection / field / input / cash / observations / tutorial)", ro(), r0)


func not_found(label: String, a: String, want: String) -> void:
	var r0 := ro()
	var st0 := [fm.information.visible, fm.information.page, fm.information.device_id, fm.information.field_id, fm.layout_dlg.visible, fm.settings_panel.visible, focus_owner()]
	var r := rq(a)
	await still_frames(2)
	eq(label + ": NOT_FOUND " + want, [r["ok"], nf_why(r), r["deferred"]], [false, want, false])
	eq(label + ": nothing opened, nothing selected or focused instead (no neighbour)",
		[fm.information.visible, fm.information.page, fm.information.device_id, fm.information.field_id, fm.layout_dlg.visible, fm.settings_panel.visible, focus_owner()], st0)
	eq(label + ": read-only", ro(), r0)


func case_h_anchors() -> void:
	begin("H-anchor-pages")
	await mount_boot("h-anchors")
	var g := dev("G1")
	var c := dev("C1")
	fm.view.grab_focus()
	await located("region.field/F01", "region.field/F01", "region", "page/region/F01")
	await located("ops flow", "ops.field/F01/flow", "operations", "page/operations/flow")
	ok("ops flow: the flow text holds the focus and is highlighted",
		fm.information.operations_text.has_focus() and fm.information.operations_text.has_theme_stylebox_override("normal"))
	await located("ops cash", "ops.field/F01/cash", "operations", "page/operations/events/latest")
	ok("ops flow highlight cleared when it loses the focus", not fm.information.operations_text.has_theme_stylebox_override("normal"))
	await located("ops risk", "ops.field/F01/risk", "operations", "page/operations/risks")
	await located("research.node/T1-01 (0 RP, still focused)", "research.node/T1-01", "research", "page/research/T1-01")
	# UI-IMPL-R3 S4: the card is the read entry (opens RES-DETAIL, never disabled); research is the detail button.
	ok("research T1-01 card focused; its card shows the shortfall state", fm.information.research_cards["T1-01"]["button"].has_focus() and fm.information.research_cards["T1-01"]["info"].text.contains("尚未满足"))
	await located("research.node/T5-03 (scrolled into view)", "research.node/T5-03", "research", "page/research/T5-03")
	await located("devices select", "devices/F01/%d/select" % g, "devices", "page/devices/F01/%d" % g)
	eq("devices select: the page shows that device, the map selection is not changed", [fm.information.device_id, fm.selected], [g, 0])
	await located("devices upgrade", "devices/F01/%d/upgrade" % g, "devices", "page/devices/F01/%d/upgrade" % g)
	await located("devices repair (G1)", "devices/F01/%d/repair" % g, "devices", "page/devices/F01/%d/repair" % g)
	await located("devices sell", "devices/F01/%d/sell" % c, "devices", "page/devices/F01/%d/sell" % c)
	eq("devices sell: no sale started (no confirmation)", fm.information.confirmation.visible, false)

	begin("H-anchor-not-found")
	await not_found("unknown field", "region.field/F09", "FIELD_UNKNOWN")
	await not_found("ops of a field not enabled", "ops.field/F02/flow", "FIELD_NOT_ENABLED")
	await not_found("unknown node", "research.node/T9-99", "TECH_UNKNOWN")
	await not_found("device gone", "devices/F01/999/select", "DEVICE_GONE")
	await not_found("device in another field", "devices/F02/%d/select" % g, "DEVICE_OTHER_FIELD")
	await not_found("repair of a non-generator", "devices/F01/%d/repair" % c, "NO_REPAIR")
	await not_found("unknown anchor", "help/progress/A01", "ANCHOR_UNKNOWN")
	await not_found("bad action", "devices/F01/%d/move" % g, "ANCHOR_UNKNOWN")
	for s in ["display", "motion", "keys", "save"]:
		await not_found("settings/" + s, "settings/" + s, "SETTINGS_NOT_WIRED")
	# The settings panel is a map-level modal: leave the devices page before locating it.
	fm.information.close()
	await still_frames(1)
	await located("settings/ui_scale", "settings/ui_scale", "settings", "settings/ui_scale")
	ok("settings/ui_scale: focus on the selected scale button", fm.settings_panel.scale_buttons[fm.settings_scale_pct].has_focus())
	await esc()
	eq("settings closed after its 定位, focus back on the map", [fm.settings_panel.visible, focus_owner() == fm.view], [false, true])
	await located("settings/theme", "settings/theme", "settings", "settings/theme")
	ok("settings/theme: focus on the selected theme button", fm.settings_panel.theme_buttons[fm.settings_panel.current_mode].has_focus())
	await esc()
	eq("settings closed again, focus back on the map", [fm.settings_panel.visible, focus_owner() == fm.view], [false, true])
	await not_found("layout/confirm without an apply confirmation", "layout/confirm", "NO_APPLY_CONFIRM")

	begin("H-anchor-filter")
	fm.information.show_page("devices")
	fm.information.type_filter.select(fm.cat.kind_order.find("C1") + 1)
	fm.information.invalidate()
	await still_frames(3)
	await not_found("device hidden by the type filter", "devices/F01/%d/select" % g, "DEVICE_FILTERED")
	await located("a device the filter shows", "devices/F01/%d/select" % c, "devices", "page/devices/F01/%d" % c)
	fm.information.clear_filters()
	await still_frames(2)
	await located("after 清除筛选 the device is found", "devices/F01/%d/select" % g, "devices", "page/devices/F01/%d" % g)
	fm.information.close()
	await still_frames(1)

	begin("H-anchor-layout")
	fm.view.grab_focus()
	await located("layout/save from the map", "layout/save", "layout", "layout/save")
	ok("layout/save: the click-only button focused while located", fm.layout_dlg.save_btn.has_focus() and fm.layout_dlg.save_btn.focus_mode == Control.FOCUS_ALL)
	await located("layout/apply", "layout/apply", "layout", "layout/apply")
	# R9b (R9d §1.3): the fixed save action is keyboard reachable (FOCUS_ALL) and stays so after the locate.
	eq("layout/save focus mode unchanged (keyboard reachable) after it lost the focus", fm.layout_dlg.save_btn.focus_mode, Control.FOCUS_ALL)
	eq("layout/apply: nothing applied, no confirmation opened", fm.layout_dlg.ask.visible, false)
	await not_found("layout/confirm with no apply confirmation open", "layout/confirm", "NO_APPLY_CONFIRM")
	# The apply confirmation itself (the real ask control; its text here is a fixture, nothing confirmed).
	fm.layout_dlg.ask.open("apply", "确认把草稿应用到游戏（场地 F01）", PackedStringArray(["H fixture"]), "确认应用")
	await still_frames(1)
	await located("layout/confirm with the apply confirmation open (safe default 返回)", "layout/confirm", "layout", "")
	ok("layout/confirm: focus on its 返回, nothing confirmed", fm.layout_dlg.ask.cancel_btn.has_focus() and fm.layout_dlg.ask.visible)
	fm.layout_dlg.ask.close()
	fm.layout_dlg.close_view()
	await still_frames(1)
	await unmount_fm()


func case_h_anchor_ui() -> void:
	begin("H-anchor-ui")
	await mount_boot("h-anchor-ui")
	fm.information_buttons["research"].grab_focus()
	var r0 := ro()
	await f1()
	hp().show_topic("H06")
	await still_frames(1)
	eq("H06 offers region.field/F01", hp().anchors_for("H06"), ["region.field/F01"])
	hp().anchor_buttons[0].pressed.emit()
	await still_frames(3)
	eq("定位 click: help closed, region page, F01 card focused", [hp().visible, fm.information.visible, fm.information.page, focus_key()], [false, true, "region", "page/region/F01"])
	eq("定位 click: read-only", ro(), r0)
	await esc()
	eq("closing the located page returns to the help source entry", [fm.information.visible, focus_owner() == fm.information_buttons["research"]], [false, true])
	# A NOT_FOUND through the UI: the reason in help, help stays.
	fm.h_select(dev("C1"))
	fm.view.grab_focus()
	await f1()
	hp().show_topic("H03")
	await still_frames(1)
	var rep: Button = null
	for b in hp().anchor_buttons:
		if b.get_meta("anchor").ends_with("/repair"):
			rep = b
	ok("H03 offers the repair anchor of the selected C1", rep != null)
	rep.pressed.emit()
	await still_frames(1)
	eq("NOT_FOUND in the UI: stated, help still open, focus in help", [hp().visible, hp().result.text.begins_with("未找到定位目标"), hp().is_ancestor_of(focus_owner())], [true, true, true])
	eq("NOT_FOUND in the UI: selection kept (no neighbour)", fm.selected, dev("C1"))
	await esc()
	await unmount_fm()


func case_h_deferred() -> void:
	begin("H-deferred")
	await mount_boot("h-deferred")
	fm.h_select(dev("G1"))
	fm._open_upgrade()
	await still_frames(1)
	var r0 := ro()
	await f1()
	var r := rq("region.field/F01")
	eq("定位 with a confirmation below: held, not run", [r["ok"], r["deferred"], hp().visible, fm.information.visible, fm.confirm.visible], [true, true, true, false, true])
	r = rq("research.node/T1-01")
	eq("a second 定位 replaces it (one at most)", [r["deferred"], fm._help_deferred["anchor"]], [true, "research.node/T1-01"])
	await esc()
	await still_frames(2)
	eq("help closed, the confirmation still open: still held", [fm.confirm.visible, fm.information.visible, fm._help_deferred.is_empty()], [true, false, false])
	await esc()
	await still_frames(2)
	eq("the confirmation closed (nothing confirmed): the held 定位 runs once, re-checked",
		[fm.confirm.visible, fm.information.visible, fm.information.page, focus_key(), fm._help_deferred.is_empty()], [false, true, "research", "page/research/T1-01", true])
	ok("held 定位 stated on the notice line", fm.notice_label.text.begins_with("帮助定位：已定位"), fm.notice_label.text)
	eq("held 定位: read-only (no upgrade)", ro(), r0)
	fm.information.close()
	await still_frames(1)
	# Held, then not found when re-checked (the device filter changed meanwhile): stated, nothing opened.
	fm._open_upgrade()
	await still_frames(1)
	await f1()
	r = rq("devices/F01/%d/select" % dev("C1"))
	eq("held device 定位", r["deferred"], true)
	await esc()
	fm.information.type_filter.select(fm.cat.kind_order.find("G1") + 1)
	await esc()
	await still_frames(2)
	eq("re-checked after the modal: NOT_FOUND (filtered), nothing opened", [fm.information.visible, fm.notice_label.text.begins_with("帮助定位：未找到定位目标")], [false, true])
	fm.information.clear_filters()
	await unmount_fm()


# ---------------------------------------------------------------- return


func case_h_return() -> void:
	begin("H-return-sold")
	await mount_boot("h-return")
	var c := dev("C1")
	fm._open_information("devices")
	await still_frames(2)
	fm.information.choose_device(c)
	fm.information._refresh()
	await still_frames(2)
	var row_btn: Button = fm.information.device_buttons[c]
	row_btn.grab_focus()
	var sel0: int = fm.selected
	await f1()
	help_is("F1 on the device row", "H02")
	# The source device is sold while help is open (a real single sale through the Session).
	var q: Dictionary = fm.session.sell_quote("F01", c)
	var n: Dictionary = fm.session.sell_issue_nonce("F01", c, q["quote"]["quote_key"])
	var r: Dictionary = fm.session.sell_apply("F01", c, n["nonce"], n["quote"]["quote_key"])
	ok("fixture: sold", r["ok"], r)
	fm.information._refresh()
	await still_frames(3)
	await esc()
	await still_frames(1)
	eq("source row gone: focus on the page title, not a neighbouring row", [focus_owner() == fm.information.nav["devices"], fm.information.visible], [true, true])
	ok("no neighbour selected (map selection unchanged or cleared, never another device)", fm.selected == sel0 or fm.selected == 0, fm.selected)
	ok("page device not moved to a neighbour", fm.information.device_id in [0, c], fm.information.device_id)
	eq("devices/F01/<sold>/select is NOT_FOUND now", nf_why(rq("devices/F01/%d/select" % c)), "DEVICE_GONE")
	fm.information.close()
	await still_frames(1)

	begin("H-return-map")
	fm.h_select(dev("G1"))
	fm.view.grab_focus()
	await f1()
	fm.h_select(0)
	await esc()
	eq("map source: back on the map view, the selection as it is", [focus_owner() == fm.view, fm.selected], [true, 0])
	fm.information_buttons["devices"].grab_focus()
	await f1()
	await esc()
	eq("page entry source: back on it", focus_owner() == fm.information_buttons["devices"], true)
	fm.information_buttons["devices"].grab_focus()
	await f1()
	fm.information_buttons["devices"].disabled = true
	await esc()
	eq("source disabled meanwhile: still returned to that control (visible, focusable) or the map, never elsewhere",
		focus_owner() in [fm.information_buttons["devices"], fm.view], true)
	fm.information_buttons["devices"].disabled = false
	await unmount_fm()


# ---------------------------------------------------------------- Esc / priority


func case_h_esc() -> void:
	begin("H-esc-recovery-over-help")
	await mount_boot("h-esc")
	fm.view.grab_focus()
	var r0 := ro()
	await f1()
	var hf := focus_owner()
	# The host's path: a recovery result (a fixture record) opened while help is open.
	fm.recovery_records = [REC]
	fm._open_recovery_results()
	await still_frames(1)
	eq("a recovery card opened over help: the card is the top, drawn above", [fm._top_modal() == fm.recovery_results, fm.recovery_results.get_index() > hp().get_index()], [true, true])
	await esc()
	eq("Esc 1: only the card closes; help stays, focus back in help", [fm.recovery_results.visible, hp().visible, focus_owner() == hf], [false, true, true])
	await esc()
	eq("Esc 2: help closes, focus on the map", [hp().visible, focus_owner() == fm.view, fm._top_modal()], [false, true, null])
	eq("card + help: read-only", ro(), r0)

	begin("H-esc-help-over-card")
	fm._open_recovery_results()
	await still_frames(1)
	var cf := focus_owner()
	await f1()
	eq("help opened over a recovery card: help on top, drawn above", [fm._top_modal() == hp(), hp().get_index() > fm.recovery_results.get_index(), hp().topic], [true, true, "H11"])
	await esc()
	eq("Esc 1: help only; the card stays, focus back on it", [hp().visible, fm.recovery_results.visible, focus_owner() == cf], [false, true, true])
	await esc()
	eq("Esc 2: the card", [fm.recovery_results.visible, focus_owner() == fm.view], [false, true])

	begin("H-esc-layers")
	fm._open_information("operations")
	await still_frames(2)
	await f1()
	await esc()
	eq("help over a page: one Esc closes help only", [hp().visible, fm.information.visible], [false, true])
	await esc()
	fm._open_layout()
	await still_frames(1)
	await f1()
	await esc()
	eq("help over the layout: one Esc closes help only, the layout stays", [hp().visible, fm.layout_dlg.visible], [false, true])
	fm.layout_dlg.close_view()
	await still_frames(1)
	fm.tutorial_btn.pressed.emit()
	await still_frames(1)
	await f1()
	await esc()
	eq("help over the tutorial panel: one Esc closes help only", [hp().visible, fm.tutorial_panel.visible], [false, true])
	await esc()
	eq("then the panel", fm.tutorial_panel.visible, false)
	await unmount_fm()

	begin("H-toast-behind-help")
	var d := seed_dir("h-toast", boot_world(A0))
	await mount_fm(d, Vector2i(1280, 720), 100)
	fm.view.grab_focus()
	await f1()
	var k := 0
	while not tdone(best(d), "TUT-01") and k < Session.SAVE_EVERY + 5:
		await tick_frames(1)
		k += 1
	await still_frames(2)
	eq("TUT-01 saved while help is open: no toast behind help, history has it", [hp().visible, fm.completion_bar.visible, fm.session.saved_history()["tutorials"]], [true, false, ["TUT-01"]])
	await esc()
	await still_frames(1)
	ok("help closed: the toast once", (not fm.completion_bar.visible and fm.unread_notice != "") and fm.completion_label.text.count("TUT-01 首次供电") == 1, fm.completion_label.text)
	await unmount_fm()


# ---------------------------------------------------------------- H-fix P1-①


## [confirm, help, recovery card, history] draw indexes (-1: hidden).
func idx() -> Array:
	return [fm.confirm, hp(), fm.recovery_results, fm.history].map(func(l): return l.get_index() if l.visible else -1)


func case_hfix_esc() -> void:
	begin("Hfix-esc-confirm-help-card")
	await mount_boot("hfix-esc3")
	fm.h_select(dev("G1"))
	fm._open_upgrade()
	await still_frames(1)
	var cf := focus_owner()
	ok("fixture: the upgrade confirmation is open, focus in it", fm.confirm.visible and fm.confirm_args.get("tag") == "upgrade" and fm.confirm.is_ancestor_of(cf))
	var r0 := ro()
	await f1()
	help_is("F1 over the upgrade confirmation", "H05")
	var hf := focus_owner()
	# The host's path: a recovery result arrives while help is open over the confirmation.
	fm.recovery_records = [REC]
	fm._open_recovery_results()
	await still_frames(1)
	var i := idx()
	eq("three layers: confirm < help < recovery card (drawn), history closed",
		[i[0] >= 0 and i[1] > i[0] and i[2] > i[1], i[3]], [true, -1])
	eq("the top is the card (drawn highest), not the confirmation below help; below help the fixed order is unchanged",
		[fm._top_modal() == fm.recovery_results, fm._top_below_help() == fm.confirm], [true, true])
	await press_key(KEY_TAB)
	ok("Tab stays in the card", fm.recovery_results.is_ancestor_of(focus_owner()), focus_owner())
	eq("three layers: read-only", ro(), r0)
	await esc()
	eq("Esc 1: only the card closes; help and the confirmation stay (nothing cancelled), help on top, focus back in help",
		[fm.recovery_results.visible, hp().visible, fm.confirm.visible, fm.confirm_args.get("tag"), fm._top_modal() == hp(), focus_owner() == hf],
		[false, true, true, "upgrade", true, true])
	eq("Esc 1: help still above the confirmation", [idx()[1] > idx()[0], idx()[2]], [true, -1])
	eq("Esc 1: read-only", ro(), r0)
	await esc()
	eq("Esc 2: help closes; the confirmation stays, the top, focus back in it",
		[hp().visible, fm.confirm.visible, fm.confirm_args.get("tag"), fm._top_modal() == fm.confirm, focus_owner() == cf], [false, true, "upgrade", true, true])
	eq("Esc 2: read-only", ro(), r0)
	await esc()
	eq("Esc 3: the confirmation closes (cancelled, not confirmed), focus on the map, nothing open",
		[fm.confirm.visible, fm._top_modal(), focus_owner() == fm.view], [false, null, true])
	eq("all three Esc: focus / selection / world / saved seq unchanged (nothing upgraded)", ro(), r0)
	await unmount_fm()

	begin("Hfix-esc-no-help-order")
	await mount_boot("hfix-esc-nohelp")
	fm.h_select(dev("G1"))
	fm._open_upgrade()
	await still_frames(1)
	r0 = ro()
	fm.recovery_records = [REC]
	fm._open_recovery_results()
	await still_frames(1)
	eq("no help: confirmation and card open, the confirmation is the top (existing order)",
		[fm.confirm.visible, fm.recovery_results.visible, hp().visible, fm._top_modal() == fm.confirm], [true, true, false, true])
	await esc()
	eq("no help: Esc closes the confirmation first, the card stays", [fm.confirm.visible, fm.recovery_results.visible], [false, true])
	await esc()
	eq("then the card", [fm.recovery_results.visible, fm._top_modal()], [false, null])
	eq("no help: read-only", ro(), r0)
	await unmount_fm()

	begin("Hfix-top-index")
	# Constructed draw orders (not all reachable by keys: a confirmation does not open while help is the top):
	# with help visible _top_modal is the highest-drawn of help / confirm / card; without help the fixed order.
	await mount_boot("hfix-index")
	fm.h_select(dev("G1"))
	fm._open_upgrade()
	await still_frames(1)
	await f1()
	fm.recovery_records = [REC]
	fm._open_recovery_results()
	await still_frames(1)
	var layers := {"confirm": fm.confirm, "help": hp(), "card": fm.recovery_results}
	var got := []
	for order in [["confirm", "help", "card"], ["confirm", "card", "help"], ["help", "confirm", "card"], ["help", "card", "confirm"],
			["card", "help", "confirm"], ["card", "confirm", "help"]]:
		for n in order:
			fm.move_child(layers[n], fm.get_child_count() - 1)
		var top = fm._top_modal()
		got.append([order, layers.keys().filter(func(k): return layers[k] == top)])
	eq("help visible: the top is the last drawn of the three",
		got, [[["confirm", "help", "card"], ["card"]], [["confirm", "card", "help"], ["help"]], [["help", "confirm", "card"], ["card"]],
		[["help", "card", "confirm"], ["confirm"]], [["card", "help", "confirm"], ["confirm"]], [["card", "confirm", "help"], ["help"]]])
	hp().close()
	await still_frames(1)
	got = []
	for order in [["confirm", "card"], ["card", "confirm"]]:
		for n in order:
			fm.move_child(layers[n], fm.get_child_count() - 1)
		got.append(fm._top_modal() == fm.confirm)
	eq("help hidden: the confirmation first whatever the draw order", got, [true, true])
	fm.confirm.close()
	fm.recovery_results.close()
	await still_frames(1)
	await unmount_fm()


# ---------------------------------------------------------------- seen_help


func case_h_seen() -> void:
	begin("H-seen-H03-H13")
	var d := await mount_boot("h-seen")
	fm.view.grab_focus()
	await f1()
	for hid in ["H03", "H07", "H14"]:
		hp().show_topic(hid)
		await still_frames(1)
	rq("region.field/F01")
	await still_frames(2)
	eq("open / browse / locate: no seen_help, no save", [tv(fm.session)["seen_help"], fm.session.store.seq_hw, best(d)["tutorial"]["seen_help"]], [[], best(d)["seq"], []])
	await esc()
	fm.information.close()
	fm.view.grab_focus()
	await f1()
	hp().show_topic("H03")
	await still_frames(1)
	ok("not confirmed yet", hp().seen_label.text.begins_with("未确认阅读"))
	await act("标记已阅读 H03 in help", hp().seen_btn, {"seen_help": ["H03"]}, "已记录 H03 已阅读（教程进度已保存）")
	eq("help shows the same result, 已确认, the button now NO_CHANGE", [hp().result.text, hp().seen_label.text.begins_with("已确认阅读"), hp().seen_btn.disabled, hp().seen_btn.tooltip_text],
		["已记录 H03 已阅读（教程进度已保存）", true, true, rtext("TUTORIAL_NO_CHANGE")])
	eq("disk = memory", best(d)["tutorial"]["seen_help"], ["H03"])
	var hw: int = fm.session.store.seq_hw
	hp().seen_btn.pressed.emit()
	await still_frames(1)
	eq("a second press (disabled, NO_CHANGE) saves nothing", [fm.session.store.seq_hw, tv(fm.session)["seen_help"]], [hw, ["H03"]])
	# FT-10 T2: H14 now completes TUT-08 (ft10_t2_runner TUT08-ui); this metadata-only case reads H13 instead.
	hp().show_topic("H13")
	await still_frames(1)
	await act("标记已阅读 H13 (fixed H order)", hp().seen_btn, {"seen_help": ["H03", "H13"]}, "已记录 H13 已阅读（教程进度已保存）")
	hp().show_topic("H14")
	await still_frames(1)
	ok("H14 progress line counts it", "已阅读帮助 2／14" in R3P.plain(hp().body.text), hp().body.text)
	ok("reading H03 / H13 completes no tutorial step", tv(fm.session)["completed"].is_empty())
	await esc()
	await unmount_fm()
	await mount_fm(d, Vector2i(1280, 720), 100)
	eq("new PID: the same seen_help", tv(fm.session)["seen_help"], ["H03", "H13"])
	await f1()
	hp().show_topic("H03")
	await still_frames(1)
	ok("new PID: help shows H03 confirmed", hp().seen_label.text.begins_with("已确认阅读") and hp().seen_btn.disabled)
	await esc()
	await unmount_fm()

	begin("H-seen-readonly-state")
	d = seed_dir("h-seen-ro", boot_world(A0))
	await mount_fm(d, Vector2i(1280, 720), 100)
	fm.session.store.fault = {"write": true}
	fm.tutorial_btn.pressed.emit()
	await still_frames(1)
	fm.tutorial_panel.rows["TUT-03"]["resume"].pressed.emit()
	await still_frames(1)
	eq("fixture: HALTED", fm.session.state, "halted")
	await f1()
	hp().show_topic("H01")
	await still_frames(1)
	eq("HALTED: 标记已阅读 blocked with the state reason; help still readable", [hp().seen_btn.disabled, hp().seen_btn.tooltip_text, hp().body.text.begins_with(HelpPanel.BODIES["H01"])],
		[true, rtext("HALTED"), true])
	await esc()
	fm.session.store.fault = {}
	await unmount_fm()


## FT-10 H-fix P2-1: the tutorial review's help rows confirm nothing themselves; the body comes first.
func case_hfix_seen() -> void:
	begin("Hfix-tutorial-no-direct-seen")
	var d := seed_dir("hfix-tut-seen", world_with({"completed": ["TUT-01"], "guided": true}))
	await mount_fm(d, Vector2i(1280, 720), 100)
	fm.session.take_completions()
	var p = fm.tutorial_panel
	var asked := []
	p.action_requested.connect(func(a, s): asked.append([a, s]))
	fm.tutorial_btn.pressed.emit()
	await still_frames(1)
	p.review("TUT-01")
	await still_frames(1)
	var hw: int = fm.session.store.seq_hw
	var direct := []
	for b in _buttons(p):
		if b.text.contains("已阅读") or b.name == "SeenHelp":
			direct.append(str(b.get_path()))
	eq("the tutorial panel has no 标记已阅读 / SeenHelp button anywhere", direct, [])
	for hid in ["H01", "H02"]:
		ok(hid + ": the row says the body comes first", p.help_rows[hid]["text"].text.contains("点“阅读…”看正文，读完在帮助里标记已阅读"), p.help_rows[hid]["text"].text)
	# Every enabled control of the review rows, pressed: only 阅读… (help opens), never a seen_help request.
	for hid in ["H01", "H02"]:
		for b in p.help_rows[hid]["row"].get_children().filter(func(c): return c is Button and not c.disabled):
			b.pressed.emit()
			await still_frames(1)
			if hp().visible:
				await esc()
	eq("pressing the rows asked nothing of the Session, saved nothing, recorded nothing",
		[asked, fm.session.store.seq_hw, tv(fm.session)["seen_help"], best(d)["tutorial"]["seen_help"]], [[], hw, [], []])
	await press_key(KEY_TAB)
	var ring := {}
	for k in 30:
		await press_key(KEY_TAB)
		ring[focus_owner()] = true
	ok("the keyboard ring of the panel has no 标记已阅读", ring.keys().all(func(c): return not (c is Button and c.text.contains("已阅读"))))
	eq("Tab / Enter-free walk saved nothing", fm.session.store.seq_hw, hw)

	begin("Hfix-tutorial-read-then-seen")
	var rd: Button = p.help_rows["H02"]["read"]
	rd.grab_focus()
	rd.pressed.emit()
	await still_frames(1)
	help_is("阅读… of H02 opens its body", "H02")
	eq("the body is shown, not yet confirmed, its 标记已阅读 open",
		[hp().body.text.begins_with(HelpPanel.BODIES["H02"]), hp().seen_label.text.begins_with("未确认阅读"), hp().seen_btn.disabled, fm.session.store.seq_hw],
		[true, true, false, hw])
	await act("标记已阅读 H02 in the body opened from the review", hp().seen_btn, {"seen_help": ["H02"], "completed": ["TUT-01"]}, "已记录 H02 已阅读（教程进度已保存）")
	eq("disk = memory; only the request from help (none from the panel)", [best(d)["tutorial"]["seen_help"], asked], [["H02"], []])
	await esc()
	eq("Esc: help closes, the review stays, focus back on 阅读…, the row says read",
		[hp().visible, p.visible, focus_owner() == rd, p.help_rows["H02"]["text"].text.begins_with("H02 占地与建造：已阅读")], [false, true, true, true])
	await unmount_fm()
	await mount_fm(d, Vector2i(1280, 720), 100)
	eq("new PID: the same seen_help", tv(fm.session)["seen_help"], ["H02"])
	await unmount_fm()


static func _buttons(n: Node) -> Array:
	var out := []
	if n is Button:
		out.append(n)
	for c in n.get_children():
		out.append_array(_buttons(c))
	return out


func case_h_seen_fault() -> void:
	begin("H-seen-fault")
	var d := seed_dir("h-seen-fault", boot_world(A0))
	await mount_fm(d, Vector2i(1280, 720), 100)
	fm.view.grab_focus()
	await f1()
	hp().show_topic("H04")
	await still_frames(1)
	var v0 := tv(fm.session)
	fm.session.store.fault = {"write": true}
	hp().seen_btn.pressed.emit()
	await still_frames(1)
	ok("failed save: help says not saved, retry", hp().result.text.begins_with("教程进度未保存，可重试") and fm.notice_label.text == hp().result.text, hp().result.text)
	var v := tv(fm.session)
	eq("HALTED, view pending, seen_help not shown as read", [fm.session.state, v["storage_state"], v["seen_help"], hp().seen_label.text.begins_with("未确认阅读")], ["halted", "pending", [], true])
	var same := true
	for i in 10:
		fm._on_retry()
		same = same and tv(fm.session)["seen_help"] == [] and fm.session.state == "halted"
	ok("10 failing retries: nothing switches", same)
	fm.session.store.fault = {}
	fm._on_retry()
	await still_frames(1)
	eq("retry succeeds once: H04 read, saved", [fm.session.state, tv(fm.session)["seen_help"], best(d)["tutorial"]["seen_help"], hp().seen_label.text.begins_with("已确认阅读")],
		["ready", ["H04"], ["H04"], true])
	await esc()
	await unmount_fm()
	d = seed_dir("h-seen-crash", boot_world(A0))
	await mount_fm(d, Vector2i(1280, 720), 100)
	await f1()
	hp().show_topic("H05")
	fm.session.store.fault = {"write": true}
	hp().seen_btn.pressed.emit()
	await still_frames(1)
	await unmount_fm()
	await mount_fm(d, Vector2i(1280, 720), 100)
	eq("failed, not retried, new PID: the last trusted state (not read)", tv(fm.session)["seen_help"], [])
	await unmount_fm()


# ---------------------------------------------------------------- T1b-fix P2-1


func case_h_skip() -> void:
	begin("H-skip-no-record")
	var d := fresh("h-skip")
	await mount_fm(d, Vector2i(1280, 720), 100)
	ok("new save: the card", fm.tutorial_card.visible)
	card_btn("TutorialStart").pressed.emit()
	await still_frames(1)
	eq("开始引导 saved: guided, no record", [tv(fm.session)["guided"], tv(fm.session)["completed"], tv(fm.session)["skipped"], tv(fm.session)["seen_help"]], [true, [], [], []])
	fm.tutorial_btn.pressed.emit()
	await still_frames(1)
	var hw: int = fm.session.store.seq_hw
	var i0 := iso_lite(fm.session)
	fm.tutorial_panel.skip_all_btn.pressed.emit()
	await still_frames(1)
	var want := "已关闭引导（教程进度已保存）；本次不再提示：目前还没有完成、跳过或已阅读的记录，下次启动若仍无教程记录会再提示，需要时可从“教程…”开始"
	eq("panel 跳过全部引导 with no record: one save, guided off, no record",
		[pick(tv(fm.session)), fm.session.store.seq_hw, best(d)["tutorial"]["guided"]], [[[], [], [], false, null, null], hw + 1, false])
	eq("panel 跳过全部引导 with no record: isolation", iso_lite(fm.session), i0)
	eq("panel 跳过全部引导 with no record: 本次 / 下次 wording (notice and panel)", [fm.notice_label.text, fm.tutorial_panel.result.text], [want, want])
	fm.tutorial_panel.close()
	await still_frames(1)
	ok("this session: the card stays closed", not fm.tutorial_card.visible)
	await unmount_fm()
	await mount_fm(d, Vector2i(1280, 720), 100)
	ok("new PID: the card comes back (as the text says)", fm.tutorial_card.visible)
	await unmount_fm()

	begin("H-skip-with-record")
	d = seed_dir("h-skip2", world_with({"seen_help": ["H01"], "guided": true}))
	await mount_fm(d, Vector2i(1280, 720), 100)
	fm.tutorial_btn.pressed.emit()
	await still_frames(1)
	await act("panel 跳过全部引导 with a record", fm.tutorial_panel.skip_all_btn, {"guided": false, "seen_help": ["H01"]},
		"已关闭引导（教程进度已保存；已完成、已跳过和已阅读的记录保留）")
	fm.tutorial_panel.close()
	await unmount_fm()
	await mount_fm(d, Vector2i(1280, 720), 100)
	ok("new PID with a record: no card", not fm.tutorial_card.visible)
	await unmount_fm()


# ---------------------------------------------------------------- keys


func case_h_keys() -> void:
	begin("H-keys")
	await mount_boot("h-keys")
	fm.view.grab_focus()
	for mod in ["ctrl", "alt", "meta", "shift"]:
		var e := InputEventKey.new()
		e.keycode = KEY_F1
		e.physical_keycode = KEY_F1
		e.pressed = true
		e.set(mod + "_pressed", true)
		vp.push_input(e, true)
		e = e.duplicate()
		e.pressed = false
		vp.push_input(e, true)
		await still_frames(1)
		ok(mod + "+F1 does not open help", not hp().visible)
	await f1()
	ok("F1 opens", hp().visible)
	var seen := {}
	var inside_all := true
	for i in 30:
		await press_key(KEY_TAB)
		var f := focus_owner()
		seen[f] = true
		inside_all = inside_all and f != null and hp().is_ancestor_of(f)
	ok("Tab x30 stays inside help", inside_all)
	ok("Tab reaches every topic, 标记已阅读 and 关闭", hp().topic_buttons.values().all(func(b): return seen.has(b)) and seen.has(hp().close_btn) and seen.has(hp().seen_btn))
	hp().topic_buttons["H08"].grab_focus()
	await press_key(KEY_ENTER)
	eq("Enter on a topic entry switches to it", hp().topic, "H08")
	var f := focus_owner()
	ok("focus owner visible inside the window", f != null and f.is_visible_in_tree() and inside(f))
	await f1()
	eq("F1 while help is open: still one help, same topic", [hp().visible, hp().topic], [true, "H08"])
	await press_key(KEY_T)
	ok("T under help does not open the tutorial panel", not fm.tutorial_panel.visible)
	var w0 := map_state()
	for k in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN, KEY_M, KEY_R]:
		await press_key(k)
	eq("map keys under help reach nothing", map_state(), w0)
	await esc()
	ok("Esc closes", not hp().visible)
	await unmount_fm()


# ---------------------------------------------------------------- geometry


func h_geom(tag: String, take: bool) -> void:
	var p = hp()
	var labels: Array = []
	var clipped: Array = []
	_labels(p, labels)
	for l in labels:
		if l.is_visible_in_tree() and not unclipped(l):
			clipped.append(str(l.get_path()))
	ok(tag + ": help box inside the window", inside(p.box), p.box.get_global_rect())
	eq(tag + ": no clipped help text", clipped, [])
	ok(tag + ": 标记已阅读 / 关闭 inside the window", inside(p.seen_btn) and inside(p.close_btn))
	ok(tag + ": the whole body in view (no scrolling needed)", p.body_scroll.get_global_rect().grow(0.5).encloses(p.body.get_global_rect()),
		[p.body_scroll.get_global_rect(), p.body.get_global_rect()])
	for b in p.anchor_buttons:
		ok(tag + ": anchor button inside " + b.text, inside(b))
	var f := focus_owner()
	ok(tag + ": focus owner visible inside the window", f != null and f.is_visible_in_tree() and Rect2(Vector2.ZERO, Vector2(vp.size)).has_point(center(f)))
	if take:
		var rec: Dictionary = await shot(tag)
		rec["topic"] = p.topic
		rec["body"] = p.body.text
		rec["box_rect"] = str(p.box.get_global_rect())


func case_h_geometry(take: bool) -> void:
	for cfg in [[Vector2i(1280, 720), 100], [Vector2i(1280, 720), 150], [Vector2i(1920, 1080), 150]]:
		var tag := "h-%dx%d-%d" % [cfg[0].x, cfg[0].y, cfg[1]]
		begin("H-geom-" + tag)
		await mount_boot(tag, cfg[0], cfg[1])
		fm.h_select(dev("G1"))
		fm.view.grab_focus()
		await f1()
		for hid in Progress.HELP_IDS:
			hp().show_topic(hid)
			await still_frames(2)
			if take and not hid in ["H03", "H13", "H14"]:
				continue
			await h_geom(tag + "-" + hid, take)
		await esc()
		fm._open_information("devices")
		await still_frames(2)
		await f1()
		await still_frames(2)
		await h_geom(tag + "-over-devices-H02", take)
		await esc()
		await unmount_fm()
