extends "res://tests/formal/ft06_k4e_runner.gd"
## FT-06 K4f formal completion notifications (contract v0.2.1 §3.2 成功保存／通知 and 失败／retry／重开进程,
## §5.2 图纸来源桥 UI serial gate, §6 toast last and closable; FT-01 §7 names). Real Catalog, BlueprintStore,
## Layout, WorldStore and Session on verified dirs under --scratch, and the real formal main scene (and its
## layout dialog) in a SubViewport on pinned clocks.
## NAMES  ID -> short name for A01..A06 / TUT-01..08, unknown id shown alone; toast text order; bounded merge.
## QUEUE  Session.take_completions: nothing for unsaved memory; the saved TUT-07 / achievement delta once;
##        untaken repeated saves once; stable order; ≤ 6 / ≤ 8; saved_history only from the saved world.
## FAULT  E save fault: nothing while frozen / failing retries; the successful retry raises TUT-07 once; a
##        bridge record's failed save raises nothing, its retry records it (bridge saved), no completion.
## RELOAD reopen: no toast replay; history readable from the saved world; unsaved memory is not history.
## RECOV  a recovery batch completing TUT-07 raises it once; the toast waits for ready and for the result card.
## UI     real FormalMain: the toast row and a command notice visible together, neither overwrites the other;
##        closing the toast; no repeat; history panel open / Esc close, world unchanged, no toast replay.
## GATE   layout dialog: bridge queued / pending blocks the guided apply (button and a direct confirm), the
##        result clears it; unrecorded says so and does not block; other fields and plain applies not gated.
## SHOTS  (--job=shots, windowed) 1280x720 @100% toast + notice; 1920x1080 @150% history panel; geometry.
## Run: Godot --headless --path <worktree> --script tests/formal/ft06_k4f_runner.gd ++ --scratch=<abs> --out=<abs>

const FormalMain = preload("res://src/formal/formal_main.gd")

var screens := ""
var shots: Array = []
var fm = null
## Boot request is distinct from the live UI setting, typography ratio and map camera zoom.
var shot_requested_ui_percent := 0
var vp: SubViewport = null


func _initialize() -> void:
	_run_k4f()


func _run_k4f() -> void:
	var out := ""
	var job_ := "all"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
		if a.begins_with("--scratch="): scratch = a.substr(10)
		if a.begins_with("--screens="): screens = a.substr(10)
		if a.begins_with("--job="): job_ = a.substr(6)
	var t0 := Time.get_ticks_msec()
	cur = "K4f-00"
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
			await case_shots()
			var f := FileAccess.open(out.get_base_dir().path_join("shots.json"), FileAccess.WRITE)
			f.store_string(JSON.stringify(shots, "  "))
			f.close()
	else:
		case_names()
		case_queue()
		case_faults()
		case_reload()
		case_recovery()
		await case_ui()
		await case_gate()
	await unmount_fm()
	_finish(out, t0)


# ---------------------------------------------------------------- helpers


func bst(s) -> String:
	return s.tutorial_bridge("F01").get("status", "none")


func tuts(s) -> Array:
	return s.take_completions()["tutorials"]


## S -> A -> E on F01 (E unsaved in memory); returns the S result.
func chain(s) -> Dictionary:
	var r := S(s)
	ok("S recorded", r["tutorial"] == "saved", r.get("tutorial"))
	ok("A applied", A(s)["ok"])
	run(s, 1)
	ok("E: TUT-07 complete in memory", done(s.world))
	return r


func mount_fm(dir: String, size_: Vector2i, pct: int) -> void:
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
	fm.boot(PackedStringArray(["--verification-dir=" + dir, "--ui-scale=%d" % pct]))
	await process_frame
	await process_frame


func unmount_fm() -> void:
	if vp != null:
		root.remove_child(vp)  # FormalMain._exit_tree releases the writer lock
		vp.free()
		vp = null
		fm = null
		await process_frame


## n frames of the formal main with the clocks advanced by 1 s each (one online tick per frame).
func tick_frames(n: int) -> void:
	for i in n:
		wall += 1000
		mono += 1000000
		await process_frame


func still_frames(n: int) -> void:
	for i in n:
		await process_frame


## Frames without time until no tick job or held command is left (a command then runs at once).
func job_idle() -> void:
	var n := 0
	while (not fm.session.tick_job().is_empty() or fm.session.queued() > 0) and n < 600:
		await process_frame
		n += 1


func inside(c: Control) -> bool:
	return c.is_visible_in_tree() and Rect2(Vector2.ZERO, Vector2(vp.size)).encloses(c.get_global_rect())


## A label shows all its text: its rect holds its minimum size (no clipping by its parent).
func unclipped(l: Label) -> bool:
	var need := l.get_combined_minimum_size()
	return l.size.x + 0.5 >= need.x and l.size.y + 0.5 >= need.y


func shot(tag: String) -> Dictionary:
	# R9g11: queued Label/CanvasItem changes must traverse an idle frame before force_draw.
	# A post-draw alone can otherwise certify the previous frame (fading == cleared PNG).
	var requested_frame := Engine.get_process_frames()
	await process_frame
	await process_frame
	# The callback must update shared state (a captured scalar stays false). Force one draw, wait at most
	# 30 process frames for its post-draw signal, and FAIL the job when it does not arrive: a fallback
	# image must never be recorded as a synchronised screenshot.
	var state := {"drawn": false}
	var cb := func(): state["drawn"] = true
	RenderingServer.frame_post_draw.connect(cb, CONNECT_ONE_SHOT)
	RenderingServer.force_draw()
	var waited := 0
	while not state["drawn"] and waited < 30:
		await process_frame
		waited += 1
	if RenderingServer.frame_post_draw.is_connected(cb):
		RenderingServer.frame_post_draw.disconnect(cb)
	ok("frame_post_draw " + tag, state["drawn"], "waited=%d" % waited)
	if not state["drawn"]:
		var bad := {"tag": tag, "path": "", "synced": false, "frame_post_draw_waited": waited,
			"frame_post_draw_arrived": false}
		shots.append(bad)
		return bad
	var image: Image = vp.get_texture().get_image()
	var path := screens.path_join(tag + ".png")
	eq("PNG " + tag, image.save_png(path) if image != null else ERR_UNAVAILABLE, OK)
	var rec := {"tag": tag, "path": path, "sha256": FileAccess.get_sha256(path), "size": [vp.size.x, vp.size.y],
		"ui_percent": fm.ui_pct, "actual_ui_percent": fm.ui_pct,
		"requested_ui_percent": shot_requested_ui_percent if shot_requested_ui_percent > 0 else null,
		"requested_ui_source": "boot --ui-scale" if shot_requested_ui_percent > 0 else "boot default",
		"typography_scale": fm.ui_scale,
		"map_zoom_percent": fm.view.basis.zoom_pct() if fm.view.basis != null else null,
		"toast": fm.completion_label.text, "notice": fm.notice_label.text,
		"history_open": fm.history.visible, "history_text": fm.history.info.text if fm.history.visible else "",
		"frame_post_draw_waited": waited, "frame_post_draw_arrived": true, "synced": true,
		"requested_process_frame": requested_frame, "captured_process_frame": Engine.get_process_frames(), "queued_update_frames": 2}
	shots.append(rec)
	return rec


# ---------------------------------------------------------------- names


func case_names() -> void:
	begin("K4f-names")
	eq("A01 name (FT-01 §7)", FormalMain.completion_name("A01"), "A01 接通第一条供电链")
	eq("A06 name", FormalMain.completion_name("A06"), "A06 完成首次维护")
	eq("TUT-07 name (§5.2)", FormalMain.completion_name("TUT-07"), "TUT-07 双场／布局")
	eq("unknown id shown alone", [FormalMain.completion_name("A07"), FormalMain.completion_name("TUT-99")], ["A07", "TUT-99"])
	var all_named := true
	for id in Progress.ACH_IDS + Progress.TUT_IDS:
		all_named = all_named and FormalMain.COMPLETION_NAMES.get(id, "") != ""
	ok("every A01..A06 / TUT-01..08 has a name", all_named)
	eq("the table holds only those ids", FormalMain.COMPLETION_NAMES.size(), 14)
	eq("toast: achievements first, tutorial last", FormalMain.completion_text({"achievements": ["A01", "A03"], "tutorials": ["TUT-07"]}),
		"成就已达成并保存：A01 接通第一条供电链、A03 新布局已投产\n教程完成并保存：TUT-07 双场／布局")
	eq("toast: empty", FormalMain.completion_text({"achievements": [], "tutorials": []}), "")
	eq("merge: union, stable order", FormalMain._merge_ids(["A03"], ["A01", "A03"], Progress.ACH_IDS), ["A01", "A03"])
	var rev: Array = Progress.TUT_IDS.duplicate()
	rev.reverse()
	eq("merge bounded at 8, TUT order", FormalMain._merge_ids(rev, rev, Progress.TUT_IDS), Progress.TUT_IDS)
	eq("completed_delta: TUT order, only new", Progress.completed_delta(["TUT-07"], rev), ["TUT-01", "TUT-02", "TUT-03", "TUT-04", "TUT-05", "TUT-06", "TUT-08"])
	eq("completed_of legacy / missing", [Progress.completed_of({}), Progress.completed_of({"tutorial": {}})], [[], []])
	var h := FormalMain.history_lines({"achievements": ["A01"], "tutorials": ["TUT-07"]})
	ok("history lines: counts and names", "成就（已保存 1／6）：" in h and "· A01 接通第一条供电链" in h and "教程（已保存完成 1／8）：" in h and "· TUT-07 双场／布局" in h, h)
	ok("history lines: empty sets say so", FormalMain.history_lines({"achievements": [], "tutorials": []}).count("· 暂无") == 2)


# ---------------------------------------------------------------- queue


func case_queue() -> void:
	begin("K4f-queue")
	var ds: Array = open_dual("k4f-q")
	var d: String = ds[0]
	var s = ds[1]
	s.take_completions()
	chain(s)
	# FT-10 T1a: the dual fixture's first sale completes TUT-01; the S bridge commit saves it (raised here).
	eq("unsaved TUT-07 in memory: not queued (only the saved TUT-01, FT-10 T1a)", tuts(s), ["TUT-01"])
	ok("history: only the saved world", not "TUT-07" in s.saved_history()["tutorials"])
	run_until(s, func(): return done(best(d)), Session.SAVE_EVERY + 5)
	ok("saved", done(best(d)))
	var got: Dictionary = s.take_completions()
	eq("after the save: TUT-07 once", got["tutorials"], ["TUT-07"])
	ok("achievements of the same saves (A03) in ACH order", got["achievements"].has("A03") and got["achievements"] == Progress.earned_delta([], got["achievements"]), got)
	eq("history now has TUT-07 (and TUT-01)", s.saved_history()["tutorials"], ["TUT-01", "TUT-07"])
	eq("taken: empty", s.take_completions(), {"achievements": [], "tutorials": []})
	run(s, Session.SAVE_EVERY * 2 + 1)
	eq("later saves: no repeat", tuts(s), [])
	crash(s)
	begin("K4f-queue-untaken")
	ds = open_dual("k4f-q2")
	d = ds[0]
	s = ds[1]
	chain(s)
	run(s, Session.SAVE_EVERY * 3 + 1)
	ok("several saves, not taken", done(best(d)))
	eq("one queued TUT-07 (with the saved TUT-01, FT-10 T1a)", s._tutorials, ["TUT-01", "TUT-07"])
	ok("queue bounded", s._tutorials.size() <= 8 and s._achievements.size() <= 6, [s._tutorials, s._achievements])
	eq("taken once", tuts(s), ["TUT-01", "TUT-07"])
	eq("history is a copy", [s.saved_history()["tutorials"].size(), s._saved_completed], [2, ["TUT-01", "TUT-07"]])
	crash(s)


# ---------------------------------------------------------------- faults


func case_faults() -> void:
	begin("K4f-fault-E")
	var ds: Array = open_dual("k4f-fe")
	var d: String = ds[0]
	var s = ds[1]
	S(s)
	ok("A", A(s)["ok"])
	s.take_completions()
	s.store.fault = {"write": true}
	run_until(s, func(): return s.state == "halted", Session.SAVE_EVERY + 5)
	eq("E save fault: HALTED, frozen complete, disk not", [s.state, done(s.pending), done(best(d))], ["halted", true, false])
	eq("nothing raised while frozen", tuts(s), [])
	for i in 5:
		s.retry()
	eq("5 failing retries: nothing raised", [tuts(s), done(best(d))], [[], false])
	s.store.fault = {}
	ok("retry ok", s.retry()["ok"])
	eq("successful retry: TUT-07 once", tuts(s), ["TUT-07"])
	settle(s)
	run(s, Session.SAVE_EVERY + 1)
	eq("then nothing", tuts(s), [])
	crash(s)
	begin("K4f-fault-bridge")
	ds = open_dual("k4f-fb")
	d = ds[0]
	s = ds[1]
	run(s, Session.SAVE_EVERY + 1)
	s.take_completions()
	s.store.fault = {"write": true}
	var r := S(s)
	eq("bridge record save failed: pending", [r["tutorial"], bst(s), s.state], ["pending", "pending", "halted"])
	eq("bridge receipt is the real save", s.tutorial_bridge()["receipt"], {"field": "F01", "id": r["id"], "gen": r["gen"], "sha256": r["sha256"]})
	eq("other field: no bridge", s.tutorial_bridge("F02"), {})
	s.retry()
	eq("failing retry: still pending, nothing raised", [bst(s), tuts(s)], ["pending", []])
	s.store.fault = {}
	ok("retry ok", s.retry()["ok"])
	eq("retry recorded it: bridge saved, saved stage, no completion", [bst(s), stage(best(d)), tuts(s)], ["saved", "saved", []])
	crash(s)
	begin("K4f-fault-bridge-dropped")
	ds = open_dual("k4f-fd")
	s = ds[1]
	run(s, Session.SAVE_EVERY + 1)
	s.store.fault = {"write": true}
	S(s)
	s.store.fault = {}
	s._fault("K4f model fault")
	eq("frozen record dropped by a model fault: unrecorded", bst(s), "unrecorded")
	crash(s)
	begin("K4f-bridge-queue-refused")
	ds = open_dual("k4f-fr")
	s = ds[1]
	s._begin_online()
	eq("held during a tick job: queued", [S(s)["tutorial"], bst(s)], ["queued", "queued"])
	s.resume_hint = true
	run(s, 1)
	eq("recovery trigger refused the held record: unrecorded", bst(s), "unrecorded")
	eq("its refusal is a command result", s.take_command_results().map(func(e): return e["kind"]), ["tutorial_save"])
	crash(s)


# ---------------------------------------------------------------- reload


func case_reload() -> void:
	begin("K4f-reload")
	var ds: Array = open_dual("k4f-rl")
	var d: String = ds[0]
	var s = ds[1]
	chain(s)
	run_until(s, func(): return done(best(d)), Session.SAVE_EVERY + 5)
	eq("taken in the first process (with TUT-01, FT-10 T1a)", tuts(s), ["TUT-01", "TUT-07"])
	var saved_earned := earned(best(d))
	crash(s)
	s = open(d)
	settle(s)
	eq("new process: no toast replay", s.take_completions(), {"achievements": [], "tutorials": []})
	eq("history from the saved world", s.saved_history(), {"achievements": saved_earned, "tutorials": ["TUT-01", "TUT-07"]})
	run(s, Session.SAVE_EVERY + 1)
	eq("later saves: still nothing", s.take_completions(), {"achievements": [], "tutorials": []})
	crash(s)
	begin("K4f-reload-unsaved")
	var w0 := boot_world(A0)
	d = seed_dir("k4f-rl2", w0)
	s = open(d)
	run(s, 3)
	ok("A01 in memory only", earned(s.world).has("A01") and not earned(best(d)).has("A01"), earned(s.world))
	eq("history: unsaved memory not listed", s.saved_history()["achievements"], [])
	crash(s)


# ---------------------------------------------------------------- recovery


func case_recovery() -> void:
	begin("K4f-recovery")
	var ds: Array = open_dual("k4f-rc")
	var d: String = ds[0]
	var s = ds[1]
	S(s)
	ok("A", A(s)["ok"])
	eq("applied saved", stage(best(d)), "applied")
	crash(s)
	wall += 3700 * 1000
	mono += 3700 * 1000000
	s = open(d, 2000)
	eq("reopened recovering", s.state, "recovering")
	settle(s)
	eq("ready after the batches; saved complete", [s.state, done(best(d))], ["ready", true])
	eq("recovery batch: TUT-07 once", tuts(s), ["TUT-07"])
	eq("then nothing", tuts(s), [])
	crash(s)


# ---------------------------------------------------------------- UI


## A dual-field dir with F01 at applied (S and A saved) and the main scene mounted on it.
func mount_applied(name: String, size_: Vector2i, pct: int) -> String:
	var ds: Array = open_dual(name)
	var d: String = ds[0]
	var s = ds[1]
	S(s)
	ok(name + ": A", A(s)["ok"])
	s.take_completions()
	crash(s)
	await mount_fm(d, size_, pct)
	eq(name + ": booted ready", fm.session.state, "ready")
	return d


func case_ui() -> void:
	begin("K4f-ui")
	var d := await mount_applied("k4f-ui", Vector2i(1280, 720), 100)
	fm.notice = "（测试前）"
	await tick_frames(1)
	ok("E in memory: TUT-07 complete, unsaved", done(fm.session.world) and not done(best(d)))
	ok("no toast before the save", not fm.completion_bar.visible and fm.completion_label.text == "")
	# a real command commit saves the completion; its notice and the toast are shown together
	await job_idle()
	fm._on_priority()
	await still_frames(2)
	ok("saved by the command", done(best(d)))
	eq("command notice kept", fm.notice_label.text, "已改为科研优先")
	ok("toast: tutorial line", fm.completion_label.text.contains("教程完成并保存：TUT-07 双场／布局"), fm.completion_label.text)
	ok("toast: A03 by name", fm.completion_label.text.contains("A03 新布局已投产"), fm.completion_label.text)
	ok("toast: tutorial line last", fm.completion_label.text.split("\n")[-1].begins_with("教程完成并保存："), fm.completion_label.text)
	# R9g-2 (R9d4 §1.3): no card over the map; the saved completions wait behind the 通知 entry (unread dot + tooltip).
	ok("toast waiting behind 通知 (no map card), full text kept", (not fm.completion_bar.visible and fm.unread_notice != "") and fm.unread_notice.contains(fm.completion_label.text) and fm.top_notify_btn.get_node("UnreadDot").visible)
	var sb: Control = fm.get_node("Root/StatusBar")
	ok("toast above the status bar, no overlap", fm.completion_bar.get_global_rect().end.y <= sb.get_global_rect().position.y + 0.5)
	eq("queue taken by the one consumer", fm.session.take_completions(), {"achievements": [], "tutorials": []})
	# a later command notice does not swallow the toast
	await job_idle()
	fm._on_priority()
	await still_frames(2)
	eq("next command notice", fm.notice_label.text, "已改为售电优先")
	ok("toast still shown", fm.completion_label.text.contains("TUT-07"))
	var shown_before: String = fm.completion_label.text
	await tick_frames(Session.SAVE_EVERY + 2)
	eq("later saves: toast unchanged, no repeat", fm.completion_label.text, shown_before)
	fm.completion_close.pressed.emit()
	ok("closed", not fm.completion_bar.visible and fm.completion_label.text == "")
	eq("closing kept the notice", fm.notice_label.text, "已改为售电优先")
	await tick_frames(Session.SAVE_EVERY + 2)
	ok("after closing: no repeat", not fm.completion_bar.visible)
	# history: saved completions, read-only, no replay
	var w_before: Dictionary = fm.session.world.duplicate(true)
	var seq0: int = fm.session.last_saved_seq
	fm.history_btn.pressed.emit()
	ok("history open", fm.history.visible)
	ok("history lists TUT-07 and A03 by name", fm.history.info.text.contains("· TUT-07 双场／布局") and fm.history.info.text.contains("· A03 新布局已投产"), fm.history.info.text)
	eq("history: world / save unchanged", [fm.session.world == w_before, fm.session.last_saved_seq], [true, seq0])
	ok("history: no toast replay", not fm.completion_bar.visible)
	var esc := InputEventKey.new()
	esc.keycode = KEY_ESCAPE
	esc.pressed = true
	fm._unhandled_key_input(esc)
	ok("Esc closes history", not fm.history.visible)
	# a card / modal defers the toast: taken only once it is closed
	await unmount_fm()
	begin("K4f-ui-deferred")
	d = await mount_applied("k4f-ui2", Vector2i(1280, 720), 100)
	await tick_frames(1)
	fm.recovery_results.show_report(PackedStringArray(["K4f 卡片"]))
	await job_idle()
	fm._on_priority()
	await still_frames(2)
	ok("saved while a result card is open", done(best(d)))
	ok("toast waits for the card", not fm.completion_bar.visible and fm.session._tutorials == ["TUT-07"])
	fm.recovery_results.close()
	await still_frames(2)
	ok("after the card: toast once", (not fm.completion_bar.visible and fm.unread_notice != "") and fm.completion_label.text.contains("TUT-07"), fm.completion_label.text)
	await unmount_fm()
	# recovery: toast waits for ready and for the recovery result card
	begin("K4f-ui-recovery")
	var ds: Array = open_dual("k4f-ui3")
	d = ds[0]
	var s = ds[1]
	S(s)
	A(s)
	crash(s)
	wall += 3700 * 1000
	mono += 3700 * 1000000
	await mount_fm(d, Vector2i(1280, 720), 100)
	var n := 0
	var early := false
	while fm.session.state == "recovering" and n < 2000:
		early = early or fm.completion_bar.visible
		await process_frame
		n += 1
	await still_frames(2)
	ok("never shown while recovering", not early)
	eq("ready", fm.session.state, "ready")
	ok("recovery card open (≥ 60 s)", fm.recovery_results.visible)
	ok("toast waits for the card", not fm.completion_bar.visible)
	fm.recovery_results.close()
	await still_frames(2)
	ok("then the toast: TUT-07", (not fm.completion_bar.visible and fm.unread_notice != "") and fm.completion_label.text.contains("TUT-07"), fm.completion_label.text)
	ok("recovery notice kept", fm.notice_label.text.begins_with("离线经营结果已保存"), fm.notice_label.text)
	await unmount_fm()


# ---------------------------------------------------------------- gate


## The layout dialog open on F01 with U1 rotated in its draft (a real moving A).
func open_draft() -> Object:
	fm._open_layout()
	var dlg = fm.layout_dlg
	var u: int = u1(fm.session.world, "F01")
	var dv := World.device(fm.session.world, u)
	for it in dlg.items:
		if it["kind"] == "U1" and it["x"] == dv["x"] and it["y"] == dv["y"]:
			it["rot"] = (int(it["rot"]) + 1) % 4
	dlg._edited()
	dlg._rebuild()
	dlg.name_edit.text = "K4f 引导"
	return dlg


func case_gate() -> void:
	begin("K4f-gate-queued")
	var ds: Array = open_dual("k4f-g1")
	var d: String = ds[0]
	crash(ds[1])
	await mount_fm(d, Vector2i(1280, 720), 100)
	var s = fm.session
	var dlg = open_draft()
	dlg._quote_now()
	eq("before any save: apply not gated", dlg._apply_block(), "")
	s._begin_online()
	dlg._on_save(true)
	ok("dialog saved the blueprint", dlg.bp_msg.text.begins_with("图纸已保存"), [dlg.bp_msg.text, s.state, dlg.can_edit()])
	eq("held during a tick job: bridge queued", bst(s), "queued")
	ok("dialog waits", dlg.bridge_waiting())
	dlg._refresh_side()
	eq("apply gated with the wait text", [dlg._apply_block(), dlg.apply_btn.disabled], [dlg.BRIDGE_WAIT, true])
	ok("save message: recording in progress", dlg.bp_msg.text.contains("教学记录处理中"), dlg.bp_msg.text)
	# a direct confirm (bypassing the button) is refused too: nothing issued, nothing applied
	var issued0: int = s.layout_issued.size()
	dlg._confirm_apply(dlg.quote.duplicate(true))
	eq("direct confirm refused: no nonce, still idle, wait text", [s.layout_issued.size(), stage(s.world), dlg.apply_msg.text], [issued0, "idle", dlg.BRIDGE_WAIT])
	# the job ends, the held record runs: the gate opens
	await still_frames(4)
	eq("recorded: bridge saved", bst(s), "saved")
	ok("gate open", not dlg.bridge_waiting() and dlg._apply_block() == "")
	ok("save message follows: recorded", dlg.bp_msg.text.contains("布局教学已记录") and not dlg.bp_msg.text.contains("处理中"), dlg.bp_msg.text)
	dlg._on_apply()
	dlg._on_ask("apply")
	await still_frames(2)
	eq("guided apply then applies: flow applied", stage(s.world), "applied")
	await unmount_fm()
	begin("K4f-gate-pending")
	ds = open_dual("k4f-g2")
	d = ds[0]
	crash(ds[1])
	await mount_fm(d, Vector2i(1280, 720), 100)
	s = fm.session
	dlg = open_draft()
	s.store.fault = {"write": true}
	dlg._on_save(true)
	await still_frames(1)
	eq("record save failed: pending, HALTED", [bst(s), s.state], ["pending", "halted"])
	eq("gate text before the state reason", dlg._apply_block(), dlg.BRIDGE_WAIT)
	ok("save message: pending, retry", dlg.bp_msg.text.contains("教学记录处理中") and dlg.bp_msg.text.contains("重试"), dlg.bp_msg.text)
	fm._on_retry()
	await still_frames(1)
	eq("failing retry: still pending", bst(s), "pending")
	s.store.fault = {}
	fm._on_retry()
	await still_frames(3)
	eq("retry ok: bridge saved", [bst(s), s.state, stage(best(d))], ["saved", "ready", "saved"])
	ok("gate open after the result", not dlg.bridge_waiting())
	ok("save message follows: recorded", dlg.bp_msg.text.contains("布局教学已记录"), dlg.bp_msg.text)
	await unmount_fm()
	begin("K4f-gate-unrecorded")
	ds = open_dual("k4f-g3")
	d = ds[0]
	crash(ds[1])
	await mount_fm(d, Vector2i(1280, 720), 100)
	s = fm.session
	dlg = open_draft()
	s._begin_online()
	dlg._on_save(true)
	s.resume_hint = true
	await tick_frames(1)
	await still_frames(3)
	eq("held record refused: unrecorded", bst(s), "unrecorded")
	dlg.refresh_status()
	ok("save message: not recorded, will not count", dlg.bp_msg.text.contains("教学记录未保存／未记录") and dlg.bp_msg.text.contains("不会计入"), dlg.bp_msg.text)
	ok("unrecorded does not block the apply", not dlg.bridge_waiting() and dlg._apply_block() != dlg.BRIDGE_WAIT)
	eq("flow still idle", stage(s.world), "idle")
	await unmount_fm()


# ---------------------------------------------------------------- shots (windowed)


func case_shots() -> void:
	begin("K4f-shot-toast")
	var d := await mount_applied("k4f-s1", Vector2i(1280, 720), 100)
	await tick_frames(1)
	await job_idle()
	fm._on_priority()
	await still_frames(3)
	ok("toast and command notice together", fm.completion_bar.visible and fm.notice_label.text == "已改为科研优先", [fm.completion_label.text, fm.notice_label.text])
	ok("toast inside, not clipped", inside(fm.completion_bar) and unclipped(fm.completion_label) and inside(fm.notice_label) and unclipped(fm.notice_label))
	var sb: Control = fm.get_node("Root/StatusBar")
	ok("toast above the status bar", fm.completion_bar.get_global_rect().end.y <= sb.get_global_rect().position.y + 0.5)
	await shot("k4f-toast-notice-1280x720-100")
	begin("K4f-shot-history")
	await mount_fm(d, Vector2i(1920, 1080), 150)
	eq("reopened ready", fm.session.state, "ready")
	ok("reopen: no toast replay", not fm.completion_bar.visible)
	fm.history_btn.pressed.emit()
	await still_frames(3)
	ok("history open with TUT-07", fm.history.visible and fm.history.info.text.contains("· TUT-07 双场／布局"), fm.history.info.text)
	ok("history box inside the window", inside(fm.history.box))
	ok("history text not clipped", unclipped(fm.history.info) and inside(fm.history.info))
	ok("close button visible", inside(fm.history.ok_btn))
	ok("history button inside the status bar", inside(fm.history_btn))
	await shot("k4f-history-1920x1080-150")
	fm.history.close()
	begin("K4f-shot-toast-150")
	d = await mount_applied("k4f-s2", Vector2i(1280, 720), 150)
	await tick_frames(1)
	await job_idle()
	fm._on_priority()
	await still_frames(3)
	ok("1280x720 @150%: toast and notice inside, not clipped", fm.completion_bar.visible and inside(fm.completion_bar) and unclipped(fm.completion_label) and inside(fm.notice_label))
	await shot("k4f-toast-notice-1280x720-150")
