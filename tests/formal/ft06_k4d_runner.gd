extends "res://tests/formal/ft06_k4c_runner.gd"
## FT-06 K4d notification delta + A04–A06 save fault / retry (contract v0.2.1 §3.2 成功保存／通知 and
## 失败／retry／重开进程 rows, §3.3, §4). Real Session on verified dirs under --scratch, and the real formal
## main scene in a SubViewport for the notice line (pinned clocks, headless).
## DELTA  Progress.earned_delta order / empty; Session take_achievements(): nothing for unsaved earned,
##        the saved delta once after a successful save, nothing on later saves, on reopen (no replay), on a
##        new round, empty saves; several ids of one save in A01..A06 order; a recovery batch's delta once.
## FAULT  save fault on the step that earns A01 / A04 / A05 / A06: frozen pending carries earned, streaks
##        and A06 rows; failing retries change nothing and raise nothing; the successful retry publishes
##        the frozen progress once and raises its delta once. A manual repair command's failed save keeps
##        no row in memory; its retry saves the row once.
## UI     formal_main shows "成就已达成并保存：A01" in the notice line only after the save, once.
## Run: Godot --headless --path <worktree> --script tests/formal/ft06_k4d_runner.gd ++ --scratch=<abs> --out=<abs>

const FormalMain = preload("res://src/formal/formal_main.gd")


func _initialize() -> void:
	_run()


func _run() -> void:
	var out := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
		if a.begins_with("--scratch="): scratch = a.substr(10)
	var t0 := Time.get_ticks_msec()
	cur = "K4d-00"
	if not scratch.is_absolute_path():
		ok("absolute scratch", false, scratch)
		_finish(out, t0)
		return
	cat = Catalog.load_dir()["catalog"]
	eco = Econ.load_dir()["eco"]
	case_delta_unit()
	case_delta_session()
	case_delta_order()
	case_delta_recovery()
	case_fault_streaks()
	case_fault_a06()
	await case_ui()
	_finish(out, t0)


# ---------------------------------------------------------------- delta


func case_delta_unit() -> void:
	begin("K4d-delta-unit")
	eq("empty", Progress.earned_delta([], []), [])
	eq("nothing new", Progress.earned_delta(["A01", "A03"], ["A01", "A03"]), [])
	eq("A01..A06 order whatever the input order", Progress.earned_delta(["A01"], ["A03", "A02", "A01", "A06"]), ["A02", "A03", "A06"])
	eq("earned_of legacy", Progress.earned_of(legacy(boot_world(A0))), [])
	var w := boot_world(A0)
	var e := Progress.earned_of(w)
	e.append("A01")
	eq("earned_of is a copy", earned(w), [])


func case_delta_session() -> void:
	begin("K4d-delta-session")
	var w0 := boot_world(A0)
	var d := seed_dir("k4d-delta", w0)
	var s = open(d)
	eq("open: nothing", s.take_achievements(), [])
	run(s, 2)
	ok("A01 earned in memory, unsaved", earned(s.world).has("A01") and not earned(best(d)).has("A01"), [earned(s.world), earned(best(d))])
	eq("unsaved earned: no notification", s.take_achievements(), [])
	run(s, Session.SAVE_EVERY)
	ok("saved", earned(best(d)).has("A01"), earned(best(d)))
	eq("after the successful save: A01 once", s.take_achievements(), ["A01"])
	eq("taken: empty", s.take_achievements(), [])
	run(s, Session.SAVE_EVERY * 2 + 1)
	ok("two more saves", s.last_saved_seq >= 4, s.last_saved_seq)
	eq("later saves with nothing new: empty", s.take_achievements(), [])
	ok("pause command (saved at once)", s.submit("paused", ["F01", true])["ok"])
	eq("empty command save: empty", s.take_achievements(), [])
	crash(s)
	s = open(d)
	eq("reopen: saved earned not replayed", s.take_achievements(), [])
	ok("new round", s.new_round()["ok"])
	eq("new round keeps earned, raises nothing", [earned(s.world).has("A01"), s.take_achievements()], [true, []])
	crash(s)
	# not taken before the next save: one queue entry, not two
	begin("K4d-delta-untaken")
	d = seed_dir("k4d-untaken", w0)
	s = open(d)
	run(s, Session.SAVE_EVERY * 3 + 1)
	eq("several saves before any take: A01 once", s.take_achievements(), ["A01"])
	crash(s)
	# two saves persisting A04 then A03 before any take: still A03, A04 (id order), each once
	begin("K4d-delta-untaken-order")
	var wo := research_world()
	wo["achievements"]["earned"] = ["A01"]
	ach(wo)["sale_uC"] = "1000000"
	ach(wo)["a04_streak"] = 299
	d = seed_dir("k4d-untaken-order", wo)
	s = open(d)
	run(s, Session.SAVE_EVERY + 1)
	ok("first save persisted A04", earned(best(d)).has("A04") and not earned(best(d)).has("A03"), earned(best(d)))
	var x := txn(s, rot_u1(s.world))
	ok("rotate U1 (saved)", x["ok"], x.get("reasons"))
	run(s, Session.SAVE_EVERY + 1)
	ok("second save persisted A03", earned(best(d)).has("A03"), earned(best(d)))
	eq("queue in id order, each once", s.take_achievements(), ["A03", "A04"])
	crash(s)


func case_delta_order() -> void:
	# One save that persists A01 A02 A03 A04 A05 together (F02 enabled with its chain, research priority,
	# A03 pending on F01, streaks 299 / 59): the queue is in id order, each once.
	begin("K4d-delta-order")
	var w := unlocked()
	w = Commands.enable_field(cat, w, "F02")["world"]
	var rc = JSON.parse_string(FileAccess.get_file_as_string(Catalog.DEFAULT_DIR.path_join("reference-cases.json")))
	for b in rc["bootstrap_other_fields"]["F02"]:
		w = Commands.build(cat, w, "F02", b["kind"], int(b["anchor"][0]), int(b["anchor"][1]), int(b["rotation"]))["world"]
	w = Commands.set_priority(w, "F01", "research")["world"]
	ach(w)["a03_pending"] = true
	ach(w)["a03_t"] = w["t"]
	ach(w)["a04_streak"] = 299
	ach(w)["a05_streak"] = 59
	ok("order fixture valid", World.validate(cat, w).is_empty(), World.validate(cat, w))
	var d := seed_dir("k4d-order", w)
	var s = open(d)
	run(s, Session.SAVE_EVERY + 1)
	var got: Array = s.take_achievements()
	eq("one save, several ids: A01..A05 order, each once", got, Progress.earned_delta([], earned(best(d))))
	ok("at least A01 A02 A03 A04 A05 in it", ["A01", "A02", "A03", "A04", "A05"].all(func(x): return x in got), got)
	crash(s)


func case_delta_recovery() -> void:
	# a recovery commits several batches; the one that persists A01 raises it, later ones nothing
	begin("K4d-delta-recovery")
	var w0 := boot_world(A0)
	var d := seed_dir("k4d-recovery", w0)
	wall = A0 + 3700 * 1000
	var s = open(d, 0)
	settle(s)
	ok("recovery committed several batches", s.last_saved_seq >= 4, s.last_saved_seq)
	var got: Array = s.take_achievements()
	eq("recovery: the saved earned set once, in order (3700 real ticks also reach A04 300)", got, Progress.earned_delta([], earned(best(d))))
	ok("A01 in it", "A01" in got, got)
	eq("then empty", s.take_achievements(), [])
	crash(s)


# ---------------------------------------------------------------- A04–A06 save fault / retry


func case_fault_streaks() -> void:
	begin("K4d-fault-A04-A05")
	var w0 := research_world()
	ach(w0)["a04_streak"] = 297
	ach(w0)["a05_streak"] = 57
	var d := seed_dir("k4d-fault-streak", w0)
	var s = open(d)
	s.store.fault = {"write": true}
	run_until(s, func(): return s.state == "halted", Session.SAVE_EVERY + 5)
	eq("save point fault: HALTED", s.state, "halted")
	var frozen: Dictionary = s.pending.duplicate(true)
	eq("frozen: A04 A05 earned, streaks saturated", [earned(frozen).has("A04"), earned(frozen).has("A05"), streak(frozen)], [true, true, [300, 60]])
	eq("disk: neither", [earned(best(d)).has("A04"), earned(best(d)).has("A05"), streak(best(d))], [false, false, [297, 57]])
	eq("failed save: no notification", s.take_achievements(), [])
	for i in 5:
		s.retry()
	eq("5 failing retries: pending identical, no notification", [s.pending == frozen, s.take_achievements()], [true, []])
	s.store.fault = {}
	ok("retry ok", s.retry()["ok"])
	eq("retry publishes the frozen progress once (streaks not recounted)", [prog(best(d)), streak(best(d))], [prog(frozen), [300, 60]])
	var got: Array = s.take_achievements()
	eq("retry raises the frozen delta once, in order", got, Progress.earned_delta([], earned(frozen)))
	ok("A04 and A05 in it", "A04" in got and "A05" in got, got)
	run(s, Session.SAVE_EVERY + 1)
	eq("next save: nothing again", s.take_achievements(), [])
	crash(s)


func case_fault_a06() -> void:
	var dur: int = cat.repair_duration_s("G1", false)
	begin("K4d-fault-A06")
	var w0 := expired_world()
	var d := seed_dir("k4d-fault-a06", w0)
	var s = open(d)
	s.store.fault = {"write": true}
	var r: Dictionary = s.submit("repair", [1, "normal_expired"])
	eq("repair command save fault: refused, HALTED, memory no repair / row", [r["ok"], s.state, g1(s.world)["repair"], rows(s.world)],
		[false, "halted", null, []])
	eq("frozen command candidate carries the manual row", rows(s.pending).map(func(x): return [x[0], x[3], x[4]]), [[1, "manual", "repairing"]])
	s.retry()
	s.retry()
	s.store.fault = {}
	ok("retry ok", s.retry()["ok"])
	eq("retry saved the row once", [rows(best(d)).size(), rows(best(d))[0][3] if rows(best(d)).size() == 1 else null], [1, "manual"])
	eq("no achievement yet", s.take_achievements(), [])
	# the repair finishes (a save point: repaired) and G1 produces in that step -> A06; that save fails
	s.store.fault = {"write": true}
	run_until(s, func(): return s.state == "halted", dur + 5)
	eq("A06 step save fault: HALTED", s.state, "halted")
	var frozen: Dictionary = s.pending.duplicate(true)
	eq("frozen: A06 earned, row removed; disk: row still there, no A06",
		[earned(frozen).has("A06"), rows(frozen), earned(best(d)).has("A06"), rows(best(d)).size()], [true, [], false, 1])
	eq("no notification while frozen", s.take_achievements(), [])
	s.retry()
	s.store.fault = {}
	ok("retry ok", s.retry()["ok"])
	eq("retry publishes frozen progress once", prog(best(d)), prog(frozen))
	ok("retry raises A06 once", s.take_achievements().has("A06"))
	eq("then nothing", s.take_achievements(), [])
	crash(s)


# ---------------------------------------------------------------- UI


func case_ui() -> void:
	begin("K4d-ui-notice")
	# the SceneTree's first frames must have run before a scene can be mounted (as ft07_ui_runner)
	await process_frame
	await process_frame
	var w0 := boot_world(A0)
	var d := seed_dir("k4d-ui", w0)
	wall = w0["wall_consumed_ms"]
	var sv := SubViewport.new()
	sv.size = Vector2i(1280, 800)
	root.add_child(sv)
	var fm = FormalMain.new()
	fm.autostart = false
	sv.add_child(fm)
	fm.session_hook = func(s):
		s.wall_clock = func(): return wall
		s.mono_clock = func(): return mono
	fm.boot(PackedStringArray(["--verification-dir=" + d]))
	await process_frame
	await process_frame
	eq("booted ready", fm.session.state, "ready")
	for i in 3:
		wall += 1000
		mono += 1000000
		await process_frame
	ok("A01 in memory, unsaved", earned(fm.session.world).has("A01") and not earned(best(d)).has("A01"), [earned(fm.session.world)])
	# K4f: achievements are shown in the completion toast row, never written over the notice line.
	ok("notice: no achievement before the save", not fm.completion_label.text.contains("成就") and not fm.notice_label.text.contains("成就"), fm.completion_label.text)
	var n := 0
	while not earned(best(d)).has("A01") and n < Session.SAVE_EVERY + 5:
		wall += 1000
		mono += 1000000
		await process_frame
		n += 1
	await process_frame
	ok("saved", earned(best(d)).has("A01"), n)
	ok("notice after the save: 成就已达成并保存：A01", fm.completion_label.text.contains("成就已达成并保存：A01"), fm.completion_label.text)
	eq("queue taken by the one consumer", fm.session.take_achievements(), [])
	fm._close_completions()
	for i in Session.SAVE_EVERY + 2:
		wall += 1000
		mono += 1000000
		await process_frame
	ok("later save: no repeat", not fm.completion_label.text.contains("成就") and not fm.notice_label.text.contains("成就"), fm.completion_label.text)
	root.remove_child(sv)
	sv.free()
	await process_frame
