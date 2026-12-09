extends "res://tests/formal/ft10_t1a_runner.gd"
## FT-10 T1b tutorial UI (contract v0.2.1 §5.1, §6, §8.2 V10-02 / V10-08; G0 confirmation Q1 / Q7). The real
## formal main in a SubViewport on pinned clocks, keys through SubViewport.push_input, real Session /
## WorldStore on verified dirs under --scratch.
## ESC    Esc closes only the top modal layer (dialog / history / confirmation / layout under a recovery
##        card; each alone): the layer below stays open and gets the focus back, the last one returns it to
##        the map; the selection, the world and the map are untouched (no neighbour selected, nothing passes
##        through). A recovery card opened over the history is drawn above it.
## ENTRY  the entry card (G0 Q1): a new save shows it on F01 and writes nothing; 开始引导 = one real
##        resume_step(TUT-01) save (only seq / tutorial change); 跳过 = skip_all (NO_CHANGE on a new save:
##        nothing saved, closed with a stated result, back on the next start); a natural first sale (TUT-01)
##        closes it without writing guided / resume / skipped; never shown while recovering; under a
##        dialog / result card / confirmation / layout a click on it does nothing (control: without a modal
##        the same click starts).
## PANEL  the panel shows tutorial_view (equal to the Session's), the R1–R4 recommendation and every step;
##        buttons disabled with the T1a reasons of the contract action table; review (复看) is read-only
##        (world bytes / seq / view unchanged; goals only for reached steps); the four actions through the
##        buttons, each one real save with only seq / tutorial changed (ISO: t / anchor / coins / RP /
##        field_rev / devices / fields / layout qk / forecast_key / observations / cash events), no toast;
##        a new PID reads the same.
## KEYS   Tab / Shift+Tab stay inside the panel, Enter on a focused step button submits it, arrows leave
##        the map alone, Esc closes and the focus returns to its source (map or a page entry); the focus
##        owner is visible inside the window; a recovery card over the panel closes first.
## QUEUE  during a tick job: queued (not success), no resubmit, buttons blocked, then run once with the
##        tutorial wording (P2-③); a tutorial action held by another caller says 教程进度已保存.
## FAULT  a failed tutorial save: 教程进度未保存，可重试, view pending, every action blocked with the
##        HALTED reason while review still works; failing retries change nothing, a success switches once.
## WORDS  NO_TRUSTED_WORLD in tutorial words (P2-④); an unavailable view disables every action.
## TOAST  a step met in unsaved memory shows 已完成（待保存） and raises no toast; the save raises it once
##        (K4f); panel actions neither overwrite nor repeat it; history lists it, no replay.
## T1b-fix (PM / coordinator P2 / P3 follow-ups):
## ESC-IDX  the confirmation is drawn above every other layer (_open_confirm's move_child), the recovery card
##          above the history and the tutorial panel: draw order = the _top_modal key order.
## SKIP     the card's skip says 本次不再提示 (button and result), not "never again" (nothing is persisted).
## WIRED    (T2) no step says 未接入 any more: rows, 从这里开始 tooltips, the start result and the review
##          (T1b-fix had TUT-03..06 / 08 say 本版本未接入完成判定 there).
## KEYIN    T opens the panel from the map or a page entry (idle map only, no modifier, not under a modal);
##          Esc / 关闭 return the focus there; the map Tab ring (ft07ui / ft08) is unchanged.
## COND     the card only on F01 and never for a legacy save (latched for the session, also after its first
##          tick turns it v1 in memory).
## DEFER    a completion saved while the tutorial panel or the history is open is not raised behind it; it
##          is raised once when that closes (K4f queue / truth unchanged).
## GEOM   1280x720 @100 / @150, 1920x1080 @150 (offscreen SubViewport): panel and card inside the window,
##        labels not clipped, actions reachable. SHOTS (--job=shots, windowed) the same as PNG.
## Run: Godot --headless --path <worktree> --script tests/formal/ft10_t1b_runner.gd ++ --scratch=<abs> --out=<abs>

const Codec2 = preload("res://src/formal/save/codec.gd")


func _initialize() -> void:
	_run_t1b()


func _run_t1b() -> void:
	var out := ""
	var job_ := "all"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
		if a.begins_with("--scratch="): scratch = a.substr(10)
		if a.begins_with("--screens="): screens = a.substr(10)
		if a.begins_with("--job="): job_ = a.substr(6)
	var t0 := Time.get_ticks_msec()
	cur = "T1b-00"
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
			await case_geometry(true)
			var f := FileAccess.open(out.get_base_dir().path_join("shots.json"), FileAccess.WRITE)
			f.store_string(JSON.stringify(shots, "  "))
			f.close()
	else:
		await case_esc()
		await case_esc_index()
		await case_entry()
		await case_entry_cond()
		await case_panel()
		await case_keys()
		await case_key_entry()
		await case_queue_ui()
		await case_fault_ui()
		case_words()
		await case_toast()
		await case_toast_history()
		await case_geometry(false)
	await unmount_fm()
	_finish(out, t0)


# ---------------------------------------------------------------- helpers


## One key press and release through the SubViewport (the real _input / GUI / _unhandled route).
func press_key(code: Key, shift := false) -> void:
	for p in [true, false]:
		var e := InputEventKey.new()
		e.keycode = code
		e.physical_keycode = code
		e.pressed = p
		e.shift_pressed = shift
		vp.push_input(e, true)
	await still_frames(1)


func focus_owner() -> Control:
	return vp.gui_get_focus_owner()


## The map-facing state an Esc must not touch: world bytes, selection, map input state, the device list.
func map_state() -> Array:
	return [Codec2.payload_text(fm.session.world), fm.selected, fm.input.st, fm.session.last_saved_seq]


# ---------------------------------------------------------------- Esc (independent group)


func case_esc() -> void:
	begin("T1b-esc-dialog-recovery")
	var d := seed_dir("t1b-esc1", boot_world(A0))
	await mount_fm(d, Vector2i(1280, 720), 100)
	var id := u1(fm.session.world, "F01")
	fm.h_select(id)
	fm.view.grab_focus()
	var m0 := map_state()
	var eid: String = fm.cat.fields["F01"]["expansions"][0]
	fm._open_expansion(eid)
	await still_frames(1)
	fm.dialog.cancel_btn.grab_focus()
	fm.recovery_results.show_report(PackedStringArray(["T1b 卡片"]))
	await still_frames(1)
	eq("two layers: the recovery card on top", [fm.dialog.visible, fm.recovery_results.visible, fm._top_modal() == fm.recovery_results], [true, true, true])
	await press_key(KEY_ESCAPE)
	eq("Esc 1: only the card closes, the dialog stays", [fm.recovery_results.visible, fm.dialog.visible], [false, true])
	eq("Esc 1: focus back on the dialog control it covered", focus_owner() == fm.dialog.cancel_btn, true)
	eq("Esc 1: world / selection / map input / save unchanged", map_state(), m0)
	await press_key(KEY_ESCAPE)
	eq("Esc 2: the dialog closes", fm.dialog.visible, false)
	eq("Esc 2: focus back on the map", focus_owner() == fm.view, true)
	eq("Esc 2: selection kept (no neighbour), world unchanged", map_state(), m0)
	await unmount_fm()

	begin("T1b-esc-history-recovery")
	d = seed_dir("t1b-esc2", boot_world(A0))
	await mount_fm(d, Vector2i(1280, 720), 100)
	fm.h_select(u1(fm.session.world, "F01"))
	fm.view.grab_focus()
	m0 = map_state()
	fm._open_history()
	await still_frames(1)
	fm.history.ok_btn.grab_focus()
	fm.recovery_results.show_report(PackedStringArray(["T1b 卡片"]))
	await still_frames(1)
	ok("the card opened over the history is drawn above it", fm.recovery_results.get_index() > fm.history.get_index(),
		[fm.recovery_results.get_index(), fm.history.get_index()])
	await press_key(KEY_ESCAPE)
	eq("Esc 1: only the card closes", [fm.recovery_results.visible, fm.history.visible], [false, true])
	eq("Esc 1: focus back in the history", focus_owner() == fm.history.ok_btn, true)
	await press_key(KEY_ESCAPE)
	eq("Esc 2: the history closes, focus on the map", [fm.history.visible, focus_owner() == fm.view], [false, true])
	eq("history + card: world / selection unchanged", map_state(), m0)
	await unmount_fm()

	begin("T1b-esc-confirm-recovery")
	d = seed_dir("t1b-esc3", boot_world(A0))
	await mount_fm(d, Vector2i(1280, 720), 100)
	fm.view.grab_focus()
	m0 = map_state()
	var round0: int = fm.session.world["round_index"]
	fm._open_new_round()
	await still_frames(1)
	fm.recovery_results.show_report(PackedStringArray(["T1b 卡片"]))
	await still_frames(1)
	eq("confirmation over a card: the confirmation is the top", [fm.confirm.visible, fm.recovery_results.visible, fm._top_modal() == fm.confirm], [true, true, true])
	await press_key(KEY_ESCAPE)
	eq("Esc 1: only the confirmation closes (nothing confirmed)", [fm.confirm.visible, fm.recovery_results.visible, fm.session.world["round_index"]], [false, true, round0])
	eq("Esc 1: focus on the card", focus_owner() == fm.recovery_results.ok_btn, true)
	await press_key(KEY_ESCAPE)
	eq("Esc 2: the card closes, focus on the map", [fm.recovery_results.visible, focus_owner() == fm.view], [false, true])
	eq("confirmation + card: world unchanged", map_state(), m0)
	await unmount_fm()

	begin("T1b-esc-layout-recovery")
	d = seed_dir("t1b-esc4", boot_world(A0))
	await mount_fm(d, Vector2i(1280, 720), 100)
	m0 = map_state()
	fm._open_layout()
	await still_frames(1)
	fm.recovery_results.show_report(PackedStringArray(["T1b 卡片"]))
	await still_frames(1)
	await press_key(KEY_ESCAPE)
	eq("layout + card, Esc: only the card closes, the layout stays", [fm.recovery_results.visible, fm.layout_dlg.visible], [false, true])
	eq("focus back on the layout draft map (unchanged target)", focus_owner() == fm.layout_dlg.dview, true)
	eq("layout + card: world unchanged", map_state(), m0)
	await unmount_fm()

	begin("T1b-esc-single")
	d = seed_dir("t1b-esc5", boot_world(A0))
	await mount_fm(d, Vector2i(1280, 720), 100)
	id = u1(fm.session.world, "F01")
	fm.h_select(id)
	m0 = map_state()
	var opens := {"dialog": func(): fm._open_expansion(eid), "history": func(): fm._open_history(),
		"confirm": func(): fm._open_new_round(), "recovery": func(): fm.recovery_results.show_report(PackedStringArray(["T1b"]))}
	var layers := {"dialog": fm.dialog, "history": fm.history, "confirm": fm.confirm, "recovery": fm.recovery_results}
	for k in opens:
		fm.view.grab_focus()
		opens[k].call()
		await still_frames(1)
		var was: bool = layers[k].visible
		await press_key(KEY_ESCAPE)
		eq("single %s: open, one Esc closes it, focus on the map" % k, [was, layers[k].visible, focus_owner() == fm.view, fm._top_modal()], [true, false, true, null])
		eq("single %s: selection / world / map input unchanged" % k, map_state(), m0)
	await unmount_fm()


# ---------------------------------------------------------------- T1b helpers


func card_btn(n: String) -> Button:
	return fm.tutorial_card.find_child(n, true, false)


func row(id: String) -> Dictionary:
	return fm.tutorial_panel.rows[id]


## A left click at p (viewport coordinates) through the SubViewport.
func click_at(p: Vector2) -> void:
	for pressed in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = pressed
		e.position = p
		e.global_position = p
		vp.push_input(e, true)
	await still_frames(1)


func center(c: Control) -> Vector2:
	return c.get_global_rect().get_center()


## Isolation without a U1 (a new save has no devices): world without seq / tutorial, the published
## observation id, the forecast key and the cash events.
func iso_lite(s) -> Array:
	var w: Dictionary = s.world.duplicate(true)
	w.erase("seq")
	w.erase("tutorial")
	return [w, s.observations.publication_id, OperatingStep.forecast_key(s.world), s.cash_events()]


## One panel / card button: exactly one generation, only seq / tutorial changed (iso), no toast, the
## result text in the notice line and the panel. want: view keys -> values.
func act(label: String, b: Button, want: Dictionary, text: String) -> void:
	var bi := iso(fm.session)
	var hw: int = fm.session.store.seq_hw
	ok(label + ": button enabled", not b.disabled, b.tooltip_text)
	b.pressed.emit()
	await still_frames(1)
	var ai := iso(fm.session)
	var v := tv(fm.session)
	var got := {}
	for k in want:
		got[k] = v[k]
	eq(label + ": view", got, want)
	eq(label + ": one save, memory = disk", [fm.session.state, fm.session.store.seq_hw, fm.session.world["seq"]], ["ready", hw + 1, hw + 1])
	eq(label + ": isolation (only seq / tutorial)", diff_keys(bi["rest"], ai["rest"]), [])
	eq(label + ": t / anchor / coins / RP / field_rev / devices / fields / qk / forecast_key / observations / cash",
		[ai["t"], ai["anchor"], ai["coins"], ai["rp"], ai["field_rev"], ai["devices"] == bi["devices"], ai["fields"] == bi["fields"],
		ai["qk"], ai["fk"], ai["pub"], ai["cash"] == bi["cash"]],
		[bi["t"], bi["anchor"], bi["coins"], bi["rp"], bi["field_rev"], true, true, bi["qk"], bi["fk"], bi["pub"], true])
	eq(label + ": result text (notice and panel)", [fm.notice_label.text, fm.tutorial_panel.result.text if fm.tutorial_panel.visible else text], [text, text])
	eq(label + ": no toast, nothing raised", [fm.completion_bar.visible, fm.session._tutorials], [false, []])
	eq(label + ": the panel shows the Session's view", fm.tutorial_panel.view if fm.tutorial_panel.visible else v, v)


func rtext(code: String, arg = null) -> String:
	return Reasons.text(cat, {"code": code, "arg": arg})


func world_with(tut: Dictionary) -> Dictionary:
	var w := boot_world(A0)
	w["tutorial"].merge(tut.duplicate(true), true)
	ok("fixture valid", World.validate(cat, w).is_empty())
	return w


# ---------------------------------------------------------------- entry card


func case_entry() -> void:
	begin("T1b-entry-new")
	var d := fresh("t1b-entry-new")
	await mount_fm(d, Vector2i(1280, 720), 100)
	var v := tv(fm.session)
	eq("new save: ready, guided off, nothing completed, no recommendation (R2)",
		[fm.session.state, v["guided"], v["resume_id"], v["completed"], v["skipped"], v["recommended"]], ["ready", false, null, [], [], null])
	ok("the entry card is shown on F01 with 开始引导 / 跳过", fm.fid == "F01" and fm.tutorial_card.visible and card_btn("TutorialStart").is_visible_in_tree() and card_btn("TutorialSkip").is_visible_in_tree())
	ok("card inside the window, text not clipped", inside(fm.tutorial_card) and unclipped(fm.tutorial_card_label))
	eq("card buttons take no focus (map / modal keys stay theirs)", [card_btn("TutorialStart").focus_mode, card_btn("TutorialSkip").focus_mode], [Control.FOCUS_NONE, Control.FOCUS_NONE])
	eq("status-bar entry (R3 S1b: flat link 教程, was 教程…)", [fm.tutorial_btn.text, fm.tutorial_btn.flat], ["教程", true])
	var seq0: int = fm.session.store.seq_hw
	var g0 := gens_bytes(d)
	await still_frames(3)
	eq("showing the card writes nothing: guided off in memory and on disk, no generation",
		[tv(fm.session)["guided"], best(d)["tutorial"]["guided"], fm.session.store.seq_hw, gens_bytes(d) == g0], [false, false, seq0, true])
	var i0 := iso_lite(fm.session)
	card_btn("TutorialStart").pressed.emit()
	await still_frames(1)
	v = tv(fm.session)
	eq("开始引导: resume_step(TUT-01) saved once (memory = disk)",
		[v["guided"], v["resume_id"], v["recommended"], v["storage_state"], best(d)["tutorial"]["guided"], best(d)["tutorial"]["resume_id"], fm.session.store.seq_hw],
		[true, "TUT-01", "TUT-01", "saved", true, "TUT-01", seq0 + 1])
	eq("开始引导: isolation (world without seq / tutorial, observations, forecast key, cash)", iso_lite(fm.session), i0)
	eq("开始引导: card closed, entry names the step, stated result, no toast",
		[fm.tutorial_card.visible, fm.tutorial_btn.tooltip_text, fm.notice_label.text, fm.completion_bar.visible],
		[false, "推荐：TUT-01 首次供电（快捷键 T）", "已从 TUT-01 首次供电 开始引导（教程进度已保存）", false])  # R3 S1b: recommendation moved to the tooltip
	# FIRST-RUN-HOTFIX: 开始引导 now also opens the tutorial panel (进入 TUT-01), not only the save.
	ok("开始引导: the tutorial panel opens on TUT-01", fm.tutorial_panel.visible
		and fm.tutorial_panel.step_state("TUT-01") == "当前推荐" and fm.tutorial_panel.status.text.contains("引导：开启"))
	fm.tutorial_panel.close_btn.pressed.emit()
	await still_frames(1)
	await unmount_fm()
	await mount_fm(d, Vector2i(1280, 720), 100)
	eq("new PID: the same choice, no card", [tv(fm.session)["resume_id"], tv(fm.session)["recommended"], fm.tutorial_card.visible], ["TUT-01", "TUT-01", false])
	await unmount_fm()

	begin("T1b-entry-skip")
	d = fresh("t1b-entry-skip")
	await mount_fm(d, Vector2i(1280, 720), 100)
	seq0 = fm.session.store.seq_hw
	g0 = gens_bytes(d)
	# FIRST-RUN-HOTFIX: the card is the short effect-image style (title 新手引导 · 1/5, one-line goal,
	# buttons 开始引导 / 跳过); the T shortcut / never-again wording moved out of the card.
	eq("the card is the short effect-image style",
		[card_btn("TutorialSkip").text, fm.tutorial_card_title.text, "先建造风力发电机，再补齐供电路径" in fm.tutorial_card_label.text],
		["跳过", "新手教程", true])
	card_btn("TutorialSkip").pressed.emit()
	await still_frames(1)
	eq("跳过: skip_all on a new save is NO_CHANGE: nothing saved, guided stays off",
		[tv(fm.session)["guided"], tv(fm.session)["recommended"], fm.session.store.seq_hw, gens_bytes(d) == g0, fm.session.state], [false, null, seq0, true, "ready"])
	eq("跳过: card closed with a stated result (T1b-fix: 本次不再提示, not never again)", [fm.tutorial_card.visible, fm.notice_label.text],
		[false, "本次不再提示：引导本来就未开启，无需保存；下次启动若仍无教程记录会再提示，需要时可从“教程…”开始"])
	await still_frames(2)
	ok("跳过: stays closed this session", not fm.tutorial_card.visible)
	await unmount_fm()
	await mount_fm(d, Vector2i(1280, 720), 100)
	ok("跳过 is not persisted (no field for it): the next start offers the card again", fm.tutorial_card.visible)
	await unmount_fm()

	begin("T1b-entry-natural")
	d = seed_dir("t1b-entry-nat", boot_world(A0))
	await mount_fm(d, Vector2i(1280, 720), 100)
	ok("bootstrap built, nothing sold yet: card shown", fm.tutorial_card.visible)
	await tick_frames(1)
	v = tv(fm.session)
	eq("first real sale: TUT-01 completed by its truth, card closed, nothing else written",
		[v["completed"], v["guided"], v["resume_id"], v["skipped"], fm.tutorial_card.visible], [["TUT-01"], false, null, [], false])
	var n := 0
	while not tdone(best(d), "TUT-01") and n < Session.SAVE_EVERY + 5:
		await tick_frames(1)
		n += 1
	eq("saved: guided / resume / skipped as before (no history written by the card)",
		[best(d)["tutorial"]["completed"], best(d)["tutorial"]["guided"], best(d)["tutorial"]["resume_id"], best(d)["tutorial"]["skipped"], fm.tutorial_card.visible],
		[["TUT-01"], false, null, [], false])
	await unmount_fm()

	begin("T1b-entry-recovering")
	d = seed_dir("t1b-entry-rec", World.new_world(cat, A0))
	wall += 3700 * 1000
	mono += 3700 * 1000000
	await mount_fm(d, Vector2i(1280, 720), 100)
	var early := false
	n = 0
	while fm.session.state == "recovering" and n < 4000:
		early = early or fm.tutorial_card.visible
		await process_frame
		n += 1
	await still_frames(2)
	ok("never shown while recovering", not early)
	eq("ready with the result card on top", [fm.session.state, fm.recovery_results.visible, fm._top_modal() == fm.recovery_results], ["ready", true, true])
	var seqr: int = fm.session.store.seq_hw
	await click_at(center(card_btn("TutorialStart")))
	eq("a click on the card under the result card does nothing", [tv(fm.session)["guided"], fm.session.store.seq_hw, fm.recovery_results.visible], [false, seqr, true])
	await press_key(KEY_ESCAPE)
	ok("after the result card: the card is there", fm.tutorial_card.visible and not fm.recovery_results.visible)
	await unmount_fm()

	begin("T1b-entry-modal")
	d = fresh("t1b-entry-modal")
	await mount_fm(d, Vector2i(1280, 720), 100)
	var eid: String = fm.cat.fields["F01"]["expansions"][0]
	var opens := {"dialog": func(): fm._open_expansion(eid), "recovery": func(): fm.recovery_results.show_report(PackedStringArray(["T1b"])),
		"confirm": func(): fm._open_new_round(), "layout": func(): fm._open_layout()}
	seq0 = fm.session.store.seq_hw
	for k in opens:
		var p := center(card_btn("TutorialStart"))
		opens[k].call()
		await still_frames(1)
		await click_at(p)
		eq("under %s: a click on 开始引导 does nothing" % k, [tv(fm.session)["guided"], fm.session.store.seq_hw, fm._top_modal() != null], [false, seq0, true])
		if k == "layout":
			fm.layout_dlg.close_view()
		else:
			await press_key(KEY_ESCAPE)
		await still_frames(1)
		eq("after %s: card still offered, map not moved by it" % k, [fm.tutorial_card.visible, fm._top_modal()], [true, null])
	await click_at(center(card_btn("TutorialStart")))
	eq("control: the same click without a modal starts the guide", [tv(fm.session)["guided"], tv(fm.session)["resume_id"], fm.session.store.seq_hw], [true, "TUT-01", seq0 + 1])
	await unmount_fm()


# ---------------------------------------------------------------- panel


func case_panel() -> void:
	begin("T1b-panel-view")
	var d := seed_dir("t1b-panel", world_with({"completed": ["TUT-01"], "skipped": ["TUT-04"], "seen_help": ["H01"], "guided": true}))
	await mount_fm(d, Vector2i(1280, 720), 100)
	fm.session.take_completions()
	fm.view.grab_focus()
	var w0 := Codec2.payload_text(fm.session.world)
	var hw: int = fm.session.store.seq_hw
	fm.tutorial_btn.pressed.emit()
	await still_frames(1)
	var p = fm.tutorial_panel
	eq("open: visible, the top layer, focus on 关闭", [p.visible, fm._top_modal() == p, focus_owner() == p.close_btn], [true, true, true])
	eq("the panel shows tutorial_view exactly", p.view, tv(fm.session))
	for want in ["引导：开启", "当前推荐：TUT-02 热与维护", "已完成 1／8 · 已跳过 1 · 已阅读帮助 1／14", "教程进度已保存"]:
		ok("status shows " + want, want in p.status.text, p.status.text)
	eq("rows: completed / recommended (R4) / not done / skipped",
		[row("TUT-01")["text"].text, row("TUT-02")["text"].text, row("TUT-03")["text"].text, row("TUT-04")["text"].text],
		["TUT-01 首次供电：已完成", "TUT-02 热与维护：当前推荐", "TUT-03 科研／逐座升级：未完成", "TUT-04 扩建与落位：已跳过"])
	eq("gates = the contract action table, T1a reasons",
		[[row("TUT-01")["resume"].disabled, row("TUT-01")["resume"].tooltip_text], [row("TUT-01")["skip"].disabled, row("TUT-01")["skip"].tooltip_text],
		[row("TUT-04")["skip"].disabled, row("TUT-04")["skip"].tooltip_text], [row("TUT-04")["resume"].disabled, row("TUT-04")["resume"].tooltip_text],
		[row("TUT-02")["resume"].disabled, row("TUT-02")["skip"].disabled], [p.skip_all_btn.disabled, p.skip_all_btn.tooltip_text]],
		[[true, rtext("TUTORIAL_ALREADY_COMPLETE", "TUT-01")], [true, rtext("TUTORIAL_NO_CHANGE")], [true, rtext("TUTORIAL_NO_CHANGE")], [false, ""],
		[false, false], [false, ""]])
	eq("entry names the recommendation, no card (guided)", [fm.tutorial_btn.tooltip_text, fm.tutorial_card.visible], ["推荐：TUT-02 热与维护（快捷键 T）", false])  # R3 S1b: was the button text
	eq("opening wrote nothing", [Codec2.payload_text(fm.session.world) == w0, fm.session.store.seq_hw], [true, hw])

	# FT-10 T2: every step is wired; the T1b-fix not-wired note is gone from rows and 从这里开始 tooltips.
	begin("T1b-fix-not-wired")
	var wired := []
	for id in p.rows:
		wired.append([id, "未接入" in row(id)["text"].text, row(id)["resume"].tooltip_text if not row(id)["resume"].disabled else null])
	eq("T2: no row or enabled 从这里开始 tooltip says not wired (TUT-01..08)",
		wired, [["TUT-01", false, null], ["TUT-02", false, ""], ["TUT-03", false, ""], ["TUT-04", false, ""], ["TUT-05", false, ""],
		["TUT-06", false, ""], ["TUT-07", false, ""], ["TUT-08", false, ""]])
	ok("said without opening the review", not p.review_title.get_parent().visible)
	begin("T1b-panel-review")
	var snap := [Codec2.payload_text(fm.session.world), fm.session.store.seq_hw, pick(tv(fm.session))]
	row("TUT-01")["review"].pressed.emit()
	await still_frames(1)
	var shown: Array = []
	for hid in p.help_rows:
		if p.help_rows[hid]["row"].visible:
			shown.append(hid)
	eq("review TUT-01: its goal and help titles (H01 read, H02 not)",
		[p.review_title.get_parent().visible, p.review_title.text, p.review_text.text, shown],
		[true, "复看 TUT-01 首次供电（已完成）", p.GOALS["TUT-01"], ["H01", "H02"]])
	ok("help titles shown with their state", "H01 供电链：已阅读" in p.help_rows["H01"]["text"].text and "H02 占地与建造：未确认" in p.help_rows["H02"]["text"].text)
	# FT-10 H-fix P2-1 (migrated): the row has no 标记已阅读 of its own; the gate (H01 NO_CHANGE, H02 open) is on
	# the help panel's 标记已阅读 next to the body, reached by 阅读….
	eq("help rows: only the title and 阅读… (no direct 标记已阅读)",
		[p.help_rows["H01"].keys(), p.help_rows["H01"]["row"].get_children().filter(func(c): return c is Button).map(func(c): return c.text),
		p.help_rows["H02"]["row"].get_children().filter(func(c): return c is Button).map(func(c): return c.text)],
		[["row", "text", "read"], ["阅读…"], ["阅读…"]])
	var gates := []
	for hid in ["H01", "H02"]:
		p.help_rows[hid]["read"].pressed.emit()
		await still_frames(1)
		gates.append([fm.help_panel.visible, fm.help_panel.topic, fm.help_panel.seen_btn.disabled, fm.help_panel.seen_btn.tooltip_text])
		await press_key(KEY_ESCAPE)
	eq("阅读… opens the body; its 标记已阅读: H01 NO_CHANGE (read), H02 open",
		gates, [[true, "H01", true, rtext("TUTORIAL_NO_CHANGE")], [true, "H02", false, ""]])
	eq("Esc closed only help (the review stays)", [fm.help_panel.visible, p.visible, p.review_title.get_parent().visible], [false, true, true])
	row("TUT-05")["review"].pressed.emit()
	await still_frames(1)
	shown = []
	for hid in p.help_rows:
		if p.help_rows[hid]["row"].visible:
			shown.append(hid)
	eq("review TUT-05 (not reached): no goal, no help", [p.review_text.text.contains(p.GOALS["TUT-05"]), p.review_text.text.begins_with("尚未到达"), shown], [false, true, []])
	row("TUT-04")["review"].pressed.emit()
	await still_frames(1)
	eq("review TUT-04 (skipped, reached): its goal only (T2: no not-wired note)", p.review_text.text, p.GOALS["TUT-04"])
	p.end_review()
	await still_frames(1)
	eq("end review: closed, focus 关闭", [p.review_title.get_parent().visible, focus_owner() == p.close_btn], [false, true])
	eq("review is read-only: world bytes / seq / choice unchanged", [Codec2.payload_text(fm.session.world), fm.session.store.seq_hw, pick(tv(fm.session))], snap)

	begin("T1b-panel-actions")
	await act("resume_step(TUT-05) (a later step)", row("TUT-05")["resume"], {"guided": true, "resume_id": "TUT-05", "recommended": "TUT-05"},
		"已从 TUT-05 自动维护／储能 开始引导（教程进度已保存）")
	eq("disk = memory", best(d)["tutorial"]["resume_id"], "TUT-05")
	eq("row shows it current, its resume now NO_CHANGE", [row("TUT-05")["text"].text, row("TUT-05")["resume"].disabled, row("TUT-05")["resume"].tooltip_text],
		["TUT-05 自动维护／储能：当前推荐", true, rtext("TUTORIAL_NO_CHANGE")])
	await act("skip_step(TUT-05) (the current one)", row("TUT-05")["skip"], {"skipped": ["TUT-04", "TUT-05"], "resume_id": null, "recommended": "TUT-02", "guided": true},
		"已跳过 TUT-05 自动维护／储能（教程进度已保存；可随时从这一步重新开始）")
	p.review("TUT-01")
	await still_frames(1)
	# FT-10 H-fix P2-1 (migrated): from the review via 阅读… -> the body -> the help panel's 标记已阅读.
	p.help_rows["H02"]["read"].pressed.emit()
	await still_frames(1)
	eq("阅读… of H02: the body is open over the panel", [fm.help_panel.visible, fm.help_panel.topic, fm.help_panel.body.text.begins_with(fm.help_panel.BODIES["H02"])], [true, "H02", true])
	await act("seen_help(H02) from the review (in the help body)", fm.help_panel.seen_btn, {"seen_help": ["H01", "H02"], "completed": ["TUT-01"]},
		"已记录 H02 已阅读（教程进度已保存）")
	await press_key(KEY_ESCAPE)
	eq("Esc closes help; the panel shows H02 read", [fm.help_panel.visible, p.visible, "H02 占地与建造：已阅读" in p.help_rows["H02"]["text"].text], [false, true, true])
	await act("skip_all", p.skip_all_btn, {"guided": false, "resume_id": null, "recommended": null, "completed": ["TUT-01"], "skipped": ["TUT-04", "TUT-05"], "seen_help": ["H01", "H02"]},
		"已关闭引导（教程进度已保存；已完成、已跳过和已阅读的记录保留）")
	eq("after skip_all: skip_all NO_CHANGE, no card (history kept)", [p.skip_all_btn.disabled, p.skip_all_btn.tooltip_text, fm.tutorial_card.visible], [true, rtext("TUTORIAL_NO_CHANGE"), false])
	p.review("TUT-01")
	await still_frames(1)
	eq("review after skip_all does not restart the guide", [tv(fm.session)["guided"], fm.session.store.seq_hw], [false, best(d)["seq"]])
	await act("resume_step(TUT-02) turns it on again (explicit)", row("TUT-02")["resume"], {"guided": true, "resume_id": "TUT-02", "recommended": "TUT-02"},
		"已从 TUT-02 热与维护 开始引导（教程进度已保存）")
	var last := pick(tv(fm.session))
	await unmount_fm()
	await mount_fm(d, Vector2i(1280, 720), 100)
	eq("new PID: the same choice", pick(tv(fm.session)), last)
	await unmount_fm()


# ---------------------------------------------------------------- keys


func case_keys() -> void:
	begin("T1b-keys")
	var d := seed_dir("t1b-keys", boot_world(A0))
	await mount_fm(d, Vector2i(1280, 720), 150)
	var p = fm.tutorial_panel
	fm.view.grab_focus()
	var m0 := _map_id()
	fm.tutorial_btn.pressed.emit()
	await still_frames(1)
	var seen := {}
	var outside := 0
	for i in 40:
		await press_key(KEY_TAB)
		var f := focus_owner()
		if f == null or not p.is_ancestor_of(f):
			outside += 1
		else:
			seen[f] = true
	eq("Tab ×40 stays inside the panel", outside, 0)
	ok("Tab reaches 关闭, review and step buttons", seen.has(p.close_btn) and seen.has(row("TUT-01")["review"]) and seen.has(row("TUT-03")["resume"]), seen.size())
	ok("disabled 跳过全部引导 (guided off) is not in the ring", not seen.has(p.skip_all_btn))
	for i in 5:
		await press_key(KEY_TAB, true)
		ok("Shift+Tab stays inside", p.is_ancestor_of(focus_owner()))
	var f := focus_owner()
	ok("focus visible: owner shown inside the window", f.is_visible_in_tree() and Rect2(Vector2.ZERO, Vector2(vp.size)).has_point(center(f)))
	for code in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN, KEY_M, KEY_R]:
		await press_key(code)
	eq("arrows / M / R inside the panel leave the map alone", _map_id(), m0)
	var n := 0
	while focus_owner() != row("TUT-03")["resume"] and n < 60:
		await press_key(KEY_TAB)
		n += 1
	var hw: int = fm.session.store.seq_hw
	await press_key(KEY_ENTER)
	eq("Enter on 从这里开始 (TUT-03): submitted once and saved", [tv(fm.session)["resume_id"], tv(fm.session)["guided"], fm.session.store.seq_hw], ["TUT-03", true, hw + 1])
	# The entry card (shown before: guided off, nothing sold) collapses with this start, so the map area grows
	# and the view re-centres once (origin); selection / input / cursor / zoom stay.
	var mm := _map_id()
	eq("the submit moved no map state (selection / input / cursor / zoom); the card collapsed",
		[mm[0], mm[1], mm[2], mm[4], fm.tutorial_card.visible], [m0[0], m0[1], m0[2], m0[4], false])
	var m1 := _map_id()
	await press_key(KEY_ESCAPE)
	eq("Esc closes, focus back on the map, map / world untouched", [p.visible, focus_owner() == fm.view, _map_id()], [false, true, m1])
	var src: Control = fm.information_buttons["region"]
	src.grab_focus()
	fm.tutorial_btn.pressed.emit()
	await still_frames(1)
	p.close_btn.pressed.emit()
	await still_frames(1)
	ok("关闭 returns the focus to the source page entry", focus_owner() == src)
	await unmount_fm()

	begin("T1b-esc-tutorial-recovery")
	d = seed_dir("t1b-keys2", boot_world(A0))
	await mount_fm(d, Vector2i(1280, 720), 100)
	p = fm.tutorial_panel
	fm.view.grab_focus()
	fm.tutorial_btn.pressed.emit()
	await still_frames(1)
	row("TUT-02")["review"].grab_focus()
	fm.recovery_results.show_report(PackedStringArray(["T1b 卡片"]))
	await still_frames(1)
	eq("a card over the panel: drawn above, the top layer", [fm.recovery_results.get_index() > p.get_index(), fm._top_modal() == fm.recovery_results], [true, true])
	await press_key(KEY_ESCAPE)
	eq("Esc 1: only the card closes; focus back on the panel control", [fm.recovery_results.visible, p.visible, focus_owner() == row("TUT-02")["review"]], [false, true, true])
	await press_key(KEY_ESCAPE)
	eq("Esc 2: the panel closes, focus on the map", [p.visible, focus_owner() == fm.view], [false, true])
	await unmount_fm()


func _map_id() -> Array:
	return [fm.selected, fm.input.st, fm.input.cursor, fm.view.basis.origin, fm.view.basis.zoom_pct(), Codec2.payload_text(fm.session.world)]


# ---------------------------------------------------------------- queue / fault / words


func case_queue_ui() -> void:
	begin("T1b-queue")
	var d := seed_dir("t1b-queue", World.new_world(cat, A0))
	await mount_fm(d, Vector2i(1280, 720), 100)
	var hw: int = fm.session.store.seq_hw
	# Checked synchronously: a one-tick job ends within the next frame.
	fm.session._begin_online()
	card_btn("TutorialStart").pressed.emit()
	eq("during a tick job: queued, not saved, card closed while it waits", [fm.session.queued(), fm._tut_pending, tv(fm.session)["guided"], fm.session.store.seq_hw, fm.tutorial_card.visible], [1, true, false, hw, false])
	ok("queued notice in tutorial words", fm.notice_label.text.begins_with("已排队（第 ") and "教程：从 TUT-01 首次供电 开始引导" in fm.notice_label.text, fm.notice_label.text)
	fm._tutorial_action("resume_step", "TUT-01")
	eq("no resubmit while it waits", fm.session.queued(), 1)
	fm.tutorial_btn.pressed.emit()
	eq("panel: actions blocked while it waits", [row("TUT-02")["resume"].disabled, row("TUT-02")["resume"].tooltip_text], [true, "上一个教程操作已排队，结果出来前不重复提交"])
	await job_idle()
	await still_frames(2)
	ok("after the job: run once, tutorial wording (P2-③)", fm.notice_label.text.ends_with("已从 TUT-01 首次供电 开始引导（教程进度已保存）") and fm.notice_label.text.begins_with("（排队第 "), fm.notice_label.text)
	eq("saved once; actions free again", [tv(fm.session)["resume_id"], best(d)["tutorial"]["resume_id"], best(d)["seq"], fm._tut_pending, row("TUT-02")["resume"].disabled],
		["TUT-01", "TUT-01", hw + 1, false, false])
	fm.tutorial_panel.close()
	fm.session._begin_online()
	var r: Dictionary = fm.session.submit("tutorial", ["skip_step", "TUT-05"])
	ok("held from another caller", r.has("queued"), r)
	await job_idle()
	await still_frames(2)
	eq("its result in tutorial words", fm.notice_label.text, "（排队第 %d 号）教程进度已保存" % r["queued"])
	await unmount_fm()


func case_fault_ui() -> void:
	begin("T1b-fault")
	var d := seed_dir("t1b-fault", boot_world(A0))
	await mount_fm(d, Vector2i(1280, 720), 100)
	var p = fm.tutorial_panel
	fm.tutorial_btn.pressed.emit()
	await still_frames(1)
	var v0 := tv(fm.session)
	fm.session.store.fault = {"write": true}
	row("TUT-03")["resume"].pressed.emit()
	await still_frames(1)
	ok("failed save: stated as not saved, retry", p.result.text.begins_with("教程进度未保存，可重试") and fm.notice_label.text == p.result.text, p.result.text)
	var v := tv(fm.session)
	eq("HALTED, view pending, old choice shown", [fm.session.state, v["storage_state"], pick(v)], ["halted", "pending", pick(v0)])
	ok("panel says pending", p.STORAGE_TEXT["pending"] in p.status.text, p.status.text)
	var all_blocked := true
	for id in p.rows:
		all_blocked = all_blocked and p.rows[id]["resume"].disabled and p.rows[id]["skip"].disabled and p.rows[id]["resume"].tooltip_text == rtext("HALTED")
	ok("every action blocked with the HALTED reason", all_blocked)
	row("TUT-01")["review"].pressed.emit()
	await still_frames(1)
	ok("review still works while HALTED", p.review_title.get_parent().visible)
	ok("no card while HALTED", not fm.tutorial_card.visible)
	var same := true
	for i in 10:
		fm._on_retry()
		same = same and pick(tv(fm.session)) == pick(v0) and fm.session.state == "halted"
	ok("10 failing retries: nothing switches", same)
	fm.session.store.fault = {}
	fm._on_retry()
	await still_frames(1)
	eq("retry succeeds once: switched, saved, actions free", [fm.session.state, tv(fm.session)["resume_id"], best(d)["tutorial"]["resume_id"], row("TUT-02")["resume"].disabled],
		["ready", "TUT-03", "TUT-03", false])
	await unmount_fm()


func case_words() -> void:
	begin("T1b-words")
	eq("NO_TRUSTED_WORLD in tutorial words (P2-④); others as before",
		[Reasons.tutorial_join(cat, [{"code": "NO_TRUSTED_WORLD", "arg": null}]), Reasons.tutorial_join(cat, [{"code": "HALTED", "arg": null}])],
		["没有成功加载的可信存档，不能查看或修改教程进度", rtext("HALTED")])
	var P := load("res://src/formal/ui/tutorial_panel.gd")
	var p = P.new()
	root.add_child(p)
	p.setup(cat, {})
	p.refresh({"ok": false, "reasons": [{"code": "NO_TRUSTED_WORLD", "arg": null}], "completed": null, "saved_completed": null, "skipped": null,
		"seen_help": null, "guided": null, "resume_id": null, "recommended": null, "storage_state": "unavailable"}, "")
	ok("unavailable view: status in tutorial words", p.status.text == "教程进度不可用：没有成功加载的可信存档，不能查看或修改教程进度", p.status.text)
	var all_off: bool = p.skip_all_btn.disabled
	for id in p.rows:
		all_off = all_off and p.rows[id]["resume"].disabled and p.rows[id]["skip"].disabled and p.rows[id]["review"].disabled
	ok("unavailable view: every action and review disabled", all_off)
	root.remove_child(p)
	p.free()


# ---------------------------------------------------------------- toast


func case_toast() -> void:
	begin("T1b-toast")
	var d := seed_dir("t1b-toast", boot_world(A0))
	await mount_fm(d, Vector2i(1280, 720), 100)
	fm.tutorial_btn.pressed.emit()
	await still_frames(1)
	await tick_frames(1)
	eq("unsaved memory: row 已完成（待保存）, storage unsaved, no toast, not in history",
		[row("TUT-01")["text"].text, tv(fm.session)["storage_state"], fm.completion_label.text, fm.session.saved_history()["tutorials"]],
		["TUT-01 首次供电：已完成（待保存）", "unsaved", "", []])
	var n := 0
	while not tdone(best(d), "TUT-01") and n < Session.SAVE_EVERY + 5:
		await tick_frames(1)
		n += 1
	await still_frames(2)
	eq("saved while the panel is open (T1b-fix): row 已完成, history has it, no toast behind the panel",
		[row("TUT-01")["text"].text, fm.session.saved_history()["tutorials"], fm.completion_bar.visible, fm.completion_label.text, fm.tutorial_panel.visible],
		["TUT-01 首次供电：已完成", ["TUT-01"], false, "", true])
	fm.tutorial_panel.close()
	await still_frames(1)
	ok("panel closed: the K4f toast names TUT-01 once", (not fm.completion_bar.visible and fm.unread_notice != "") and fm.completion_label.text.count("TUT-01 首次供电") == 1, fm.completion_label.text)
	var t1: String = fm.completion_label.text
	await job_idle()
	fm.tutorial_btn.pressed.emit()
	await still_frames(1)
	row("TUT-03")["resume"].pressed.emit()
	await still_frames(1)
	eq("a panel action: toast neither overwritten nor repeated; its result on the notice line",
		[fm.completion_label.text, fm.notice_label.text], [t1, "已从 TUT-03 科研／逐座升级 开始引导（教程进度已保存）"])
	await tick_frames(Session.SAVE_EVERY + 1)
	await still_frames(2)
	eq("later saves: no repeat", fm.completion_label.text, t1)
	fm.tutorial_panel.close()
	fm._open_history()
	# R9g-2: opening 通知历史 reads the waiting completions (as 知道了 did); nothing is replayed.
	ok("history lists TUT-01 once, no toast replay", fm.history.info.text.count("TUT-01 首次供电") == 1 and fm.completion_label.text == "" and fm.unread_notice == "")
	await press_key(KEY_ESCAPE)
	await unmount_fm()


# ---------------------------------------------------------------- T1b-fix


## Draw order = key order: _open_confirm lifts the confirmation over every other layer (move_child), the
## recovery card is added after the history and the tutorial panel. Checked by index, not only by _top_modal.
func case_esc_index() -> void:
	begin("T1b-fix-esc-index")
	var d := seed_dir("t1bfix-idx", boot_world(A0))
	await mount_fm(d, Vector2i(1280, 720), 100)
	fm._open_history()
	await still_frames(1)
	fm.recovery_results.show_report(PackedStringArray(["T1b 卡片"]))
	await still_frames(1)
	ok("recovery card drawn above the history and the tutorial panel",
		fm.recovery_results.get_index() > fm.history.get_index() and fm.recovery_results.get_index() > fm.tutorial_panel.get_index(),
		[fm.recovery_results.get_index(), fm.history.get_index(), fm.tutorial_panel.get_index()])
	await press_key(KEY_ESCAPE)
	await press_key(KEY_ESCAPE)
	fm.recovery_results.show_report(PackedStringArray(["T1b 卡片"]))
	await still_frames(1)
	fm._open_new_round()
	await still_frames(1)
	var ci: int = fm.confirm.get_index()
	var below := {}
	for n in ["recovery_results", "history", "tutorial_panel", "dialog", "layout_dlg", "information"]:
		below[n] = fm.get(n).get_index()
	eq("confirmation over a card: the confirmation is the top layer and the last child", [fm._top_modal() == fm.confirm, ci, fm.recovery_results.visible],
		[true, fm.get_child_count() - 1, true])
	var over := {}
	for n in below:
		over[n] = ci > below[n]
	eq("confirmation index above recovery / history / tutorial / dialog / layout / information", over,
		{"recovery_results": true, "history": true, "tutorial_panel": true, "dialog": true, "layout_dlg": true, "information": true})
	await press_key(KEY_ESCAPE)
	eq("Esc closes the drawn top (the confirmation), the card stays", [fm.confirm.visible, fm.recovery_results.visible], [false, true])
	await press_key(KEY_ESCAPE)
	await unmount_fm()


## The card's conditions: F01 only; never for a legacy save, also after its first tick turns it v1 in memory.
func case_entry_cond() -> void:
	begin("T1b-fix-entry-f01")
	var d := fresh("t1bfix-f01")
	await mount_fm(d, Vector2i(1280, 720), 100)
	ok("new save on F01: card shown", fm.fid == "F01" and fm.tutorial_card.visible)
	var seq0: int = fm.session.store.seq_hw
	fm.fid = "F02"
	fm._refresh_tutorial()
	ok("another field (F02): no card", not fm.tutorial_card.visible)
	fm.fid = "F01"
	fm._refresh_tutorial()
	eq("back on F01: shown again, nothing written", [fm.tutorial_card.visible, fm.session.store.seq_hw], [true, seq0])
	await unmount_fm()

	begin("T1b-fix-entry-legacy")
	d = seed_dir("t1bfix-legacy", legacy(World.new_world(cat, A0)))
	var g0 := gens_bytes(d)
	await mount_fm(d, Vector2i(1280, 720), 100)
	var v := tv(fm.session)
	eq("legacy save: view legacy, nothing recorded, no card (an old save is not a new player)",
		[v["ok"], v["legacy"], v["guided"], v["completed"], v["skipped"], v["seen_help"], fm.tutorial_card.visible], [true, true, false, [], [], [], false])
	fm.tutorial_btn.pressed.emit()
	await still_frames(1)
	ok("the panel says it is an old save", "旧版存档" in fm.tutorial_panel.status.text, fm.tutorial_panel.status.text)
	fm.tutorial_panel.close()
	await still_frames(1)
	eq("showing nothing wrote nothing", gens_bytes(d) == g0, true)
	await tick_frames(1)
	await still_frames(1)
	eq("after a tick: v1 in memory (legacy false), the card still off this session",
		[Progress.is_legacy(fm.session.world), tv(fm.session)["legacy"], fm.tutorial_card.visible], [false, false, false])
	var n := 0
	while Progress.is_legacy(best(d)) and n < Session.SAVE_EVERY + 5:
		await tick_frames(1)
		n += 1
	ok("still off after the save converts it", not fm.tutorial_card.visible)
	await unmount_fm()
	await mount_fm(d, Vector2i(1280, 720), 100)
	# Recorded limitation (no entry-state field, schema unchanged): once saved as v1 with an empty tutorial, a
	# later start cannot tell an old save from a new one.
	eq("recorded: a new PID on the converted save reads it as untouched v1 (card shown)", [tv(fm.session)["legacy"], fm.tutorial_card.visible], [false, true])
	await unmount_fm()


## The keyboard way in: T on the idle map or a page entry; nothing else moves.
func case_key_entry() -> void:
	begin("T1b-fix-key-entry")
	var d := seed_dir("t1bfix-key", boot_world(A0))
	await mount_fm(d, Vector2i(1280, 720), 150)
	var p = fm.tutorial_panel
	eq("the map Tab ring is unchanged (ft07ui / ft08): five nodes, the status-bar entry not in it",
		[fm._map_focus_ring().size(), fm.tutorial_btn in fm._map_focus_ring(), fm.tutorial_btn.focus_mode], [5, false, Control.FOCUS_NONE])
	eq("the entry tells the shortcut", fm.tutorial_btn.tooltip_text, "打开教程（快捷键 T）")
	fm.h_select(u1(fm.session.world, "F01"))
	fm.view.grab_focus()
	# UI-LAYOUT-A: selecting widens the inspector (insp_sel), which re-centres the map once; let it settle.
	await still_frames(2)
	var m0 := _map_id()
	await press_key(KEY_T)
	eq("T on the map: the panel opens on top, focus on 关闭", [p.visible, fm._top_modal() == p, focus_owner() == p.close_btn], [true, true, true])
	eq("T: the selection / input / cursor / zoom / world unchanged", _map_id(), m0)
	await press_key(KEY_T)
	eq("T inside the panel: nothing more (still open, focus kept)", [p.visible, focus_owner() == p.close_btn], [true, true])
	await press_key(KEY_ESCAPE)
	eq("Esc: closed, focus back on the map, map unchanged", [p.visible, focus_owner() == fm.view, _map_id()], [false, true, m0])
	var src: Control = fm.information_buttons["region"]
	src.grab_focus()
	await press_key(KEY_T)
	ok("T on a page entry opens the panel", p.visible and focus_owner() == p.close_btn)
	await press_key(KEY_ESCAPE)
	ok("Esc returns the focus to that page entry", not p.visible and focus_owner() == src)
	fm.view.grab_focus()
	for mod in ["ctrl", "alt", "meta", "shift"]:
		var e := InputEventKey.new()
		e.keycode = KEY_T
		e.physical_keycode = KEY_T
		e.pressed = true
		e.set(mod + "_pressed", true)
		vp.push_input(e, true)
		e = e.duplicate()
		e.pressed = false
		vp.push_input(e, true)
		await still_frames(1)
		ok("%s+T: no panel" % mod, not p.visible)
	var eid: String = fm.cat.fields["F01"]["expansions"][0]
	fm._open_expansion(eid)
	await still_frames(1)
	await press_key(KEY_T)
	eq("T under the expansion dialog: no panel, the dialog stays the top", [p.visible, fm._top_modal() == fm.dialog], [false, true])
	await press_key(KEY_ESCAPE)
	fm.view.grab_focus()
	fm.menu.kind_chosen.emit(fm.cat.kinds.keys()[0])
	await still_frames(1)
	var st: int = fm.input.st
	await press_key(KEY_T)
	eq("T while building: no panel, build mode kept", [p.visible, fm.input.st, st == fm.input.BUILD], [false, st, true])
	fm.input.end_build()
	await still_frames(1)
	eq("after all: world unchanged, no save (building drops the selection by itself)", Codec2.payload_text(fm.session.world) == m0[5], true)
	await unmount_fm()


## A completion saved while the history is open is raised once when it closes, not behind it.
func case_toast_history() -> void:
	begin("T1b-fix-toast-history")
	var d := seed_dir("t1bfix-toast-h", boot_world(A0))
	await mount_fm(d, Vector2i(1280, 720), 100)
	fm._open_history()
	await still_frames(1)
	var n := 0
	while not tdone(best(d), "TUT-01") and n < Session.SAVE_EVERY + 5:
		await tick_frames(1)
		n += 1
	await still_frames(2)
	eq("saved while the history is open: no toast behind it", [tdone(best(d), "TUT-01"), fm.history.visible, fm.completion_bar.visible, fm.completion_label.text],
		[true, true, false, ""])
	await press_key(KEY_ESCAPE)
	await still_frames(1)
	ok("history closed: the toast names TUT-01 once", (not fm.completion_bar.visible and fm.unread_notice != "") and fm.completion_label.text.count("TUT-01 首次供电") == 1, fm.completion_label.text)
	var t1: String = fm.completion_label.text
	await tick_frames(Session.SAVE_EVERY + 1)
	await still_frames(2)
	eq("later saves: no repeat", fm.completion_label.text, t1)
	await unmount_fm()


# ---------------------------------------------------------------- geometry / shots


func geom(tag: String, take: bool) -> void:
	var p = fm.tutorial_panel
	var labels: Array = []
	var clipped: Array = []
	_labels(p, labels)
	for l in labels:
		if l.is_visible_in_tree() and not unclipped(l):
			clipped.append(str(l.get_path()))
	ok(tag + ": panel box inside the window", inside(p.box), p.box.get_global_rect())
	eq(tag + ": no clipped panel text", clipped, [])
	ok(tag + ": 跳过全部引导 / 关闭 inside the window", inside(p.skip_all_btn) and inside(p.close_btn))
	ok(tag + ": the review is in view inside the panel", p.review_title.is_visible_in_tree() and p.scroll.get_global_rect().encloses(p.review_text.get_global_rect()),
		[p.scroll.get_global_rect(), p.review_text.get_global_rect()])
	var f := focus_owner()
	ok(tag + ": focus owner visible inside the window", f != null and f.is_visible_in_tree() and Rect2(Vector2.ZERO, Vector2(vp.size)).has_point(center(f)))
	if take:
		var rec: Dictionary = await shot(tag)
		rec["panel_status"] = p.status.text
		rec["review"] = p.review_text.text
		rec["box_rect"] = str(p.box.get_global_rect())


static func _labels(n: Node, out: Array) -> void:
	if n is Label:
		out.append(n)
	for c in n.get_children():
		_labels(c, out)


func case_geometry(take: bool) -> void:
	for cfg in [[Vector2i(1280, 720), 100], [Vector2i(1280, 720), 150], [Vector2i(1920, 1080), 150]]:
		var tag := "t1b-%dx%d-%d" % [cfg[0].x, cfg[0].y, cfg[1]]
		begin("T1b-geom-" + tag)
		var d := fresh(tag + "-card")
		await mount_fm(d, cfg[0], cfg[1])
		await still_frames(2)
		ok(tag + ": entry card inside the window, text not clipped, both buttons inside",
			inside(fm.tutorial_card) and unclipped(fm.tutorial_card_label) and inside(card_btn("TutorialStart")) and inside(card_btn("TutorialSkip")))
		if take:
			var rec: Dictionary = await shot(tag + "-card")
			rec["card_visible"] = fm.tutorial_card.visible
		await unmount_fm()
		d = seed_dir(tag + "-panel", world_with({"completed": ["TUT-01"], "skipped": ["TUT-04"], "seen_help": ["H01"], "guided": true}))
		await mount_fm(d, cfg[0], cfg[1])
		fm.tutorial_btn.pressed.emit()
		await still_frames(1)
		fm.tutorial_panel.review("TUT-01")
		await still_frames(2)
		await geom(tag + "-panel-review", take)
		await unmount_fm()


## R9g14b9 (R2, C2-R9g14B8-FIRSTRUN-TUT-TITLE-SLIVER): each visible control of the map tool row (map title, zoom
## percent, − / 场地总览 / + / 布局…) against the open tutorial box: "covered" (inside the box), "clear" (no overlap) or
## "partial" (a sliver shows past the box edge). [[name, state, control rect, box rect]]; [] when the panel is closed.
func b9_tool_row_cover() -> Array:
	var out: Array = []
	if fm == null or fm.tutorial_panel == null or not fm.tutorial_panel.is_visible_in_tree():
		return out
	var box: Rect2 = fm.tutorial_panel.box.get_global_rect()
	for c in [fm.field_title, fm.zoom_label, fm.zoom_out_btn, fm.fit_btn, fm.zoom_in_btn, fm.layout_btn]:
		if c == null or not c.is_visible_in_tree():
			continue
		var r: Rect2 = c.get_global_rect()
		var st := "covered" if box.grow(0.5).encloses(r) else ("clear" if not box.intersects(r) else "partial")
		out.append([str(c.name), st, [r.position.x, r.position.y, r.end.x, r.end.y], [box.position.x, box.position.y, box.end.x, box.end.y]])
	return out


## R9g14b9 (R2): the partial tool-row controls, less the known 1280@125 map-title case (the box is window-centred there and
## covers the title's right part; that position is a design decision, batch-8 report §6-3 / D8 §6) — returned apart.
func b9_tool_row_bad() -> Array:
	var bad: Array = []
	var known: Array = []
	var w: Vector2 = fm.get_viewport_rect().size
	var pct: int = load("res://src/formal/ui/layout_spec.gd").pct_of(fm.ui_scale)
	for row in b9_tool_row_cover():
		if row[1] != "partial":
			continue
		if row[0] == "FieldTitle" and roundi(w.x) == 1280 and pct == 125:
			known.append(row)
		else:
			bad.append(row)
	return [bad, known]
