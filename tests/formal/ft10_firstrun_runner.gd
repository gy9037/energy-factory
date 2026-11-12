extends "res://tests/formal/ft10_t1b_runner.gd"
## FIRST-RUN-HOTFIX (2026-10-29): real FormalMain harness tests for the blocked-screen "新开一局（保留
## 旧档）" entry, the effect-image style 新手引导 · 1/5 entry card, and the lightened expansion fog.
## BLOCKED  a 1.0.0-content world file blocks the boot (mismatch, files kept); the blocked screen shows
##         "新开一局（保留旧档）"; confirming renames the whole save dir to <dir>-backup-<timestamp>
##         (nothing deleted, every byte preserved, no stale lock left in the backup), recreates the dir
##         and starts a fresh world-1 of the current content version (ready, enterable). Old bytes are
##         compared file by file.
## CARD     a fresh save shows the short card: title "新手引导 · 1/5", one-line body, 开始引导 / 跳过;
##         the card sits above the goal card in the docked stack (never covered); 开始引导 saves
##         resume_step(TUT-01) once and then really opens the tutorial panel on TUT-01; 跳过 closes it
##         for the session; building is never locked by any of it.
## FOG      the hotfix constants are light (low alpha, neutral warm-gray-blue); the fog still covers
##         exactly the unpurchased zone cells — never the owned 8×8 initial land / central mask / terrain.
## SHOTS    --job=shots (windowed): 1280x720 / 1920x1080 @100 PNGs of a fresh save (fog + entry card),
##         the tutorial panel, and the reference demo layout (G1 1×1 + C1 + N1–N4 + U1 + R1).
## Run: Godot --headless --path <worktree> --script tests/formal/ft10_firstrun_runner.gd ++ \
##        --scratch=<abs> --out=<abs> [--job=shots --screens=<abs inside out dir>]

const FieldViewF = preload("res://src/formal/ui/field_view.gd")

## The reference demo layout of the effect image / release README (same placements as m1_package_probe).
const DEMO_LAYOUT := [["G1", 2, 2, 0], ["C1", 3, 2, 0], ["N1", 4, 2, 0], ["N2", 6, 2, 0], ["N3", 7, 2, 0],
	["N4", 4, 5, 0], ["U1", 6, 5, 0], ["R1", 7, 5, 0]]


func _initialize() -> void:
	var out := ""
	var job_ := "all"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
		elif a.begins_with("--scratch="): scratch = a.substr(10)
		elif a.begins_with("--screens="): screens = a.substr(10)
		elif a.begins_with("--job="): job_ = a.substr(6)
	var t0 := Time.get_ticks_msec()
	cur = "FR-00"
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
		await case_blocked_new_run()
		await case_tutorial_card()
		await case_fog_light()
		await case_r9g14b9_r2_firstrun()
	await unmount_fm()
	_finish(out, t0)


## A save dir holding a 1.0.0-content world (the real first-run blocker) plus an unrelated file that must
## survive the archive byte-for-byte.
func seed_mismatch_dir(name: String) -> String:
	var d := fresh(name)
	var w := World.new_world(cat, A0)
	var txt: String = Codec.payload_text(w).replace(Catalog.CONTENT_ID, "formal-f1-content-1.0.0")
	write_raw(d, "world-1.json", env(txt))
	write_raw(d, "keep-me.txt", "old player note".to_utf8_buffer())
	return d


## The backup dirs of dir (children of its parent named <dir>-backup-…).
func backup_dirs(dir: String) -> Array:
	var out: Array = []
	for n in DirAccess.get_directories_at(dir.get_base_dir()):
		if n.begins_with(dir.get_file() + "-backup-"):
			out.append(dir.get_base_dir().path_join(n))
	out.sort()
	return out


func case_blocked_new_run() -> void:
	begin("FR-blocked-new-run")
	var d := seed_mismatch_dir("fr-blocked")
	await mount_fm(d, Vector2i(1280, 720), 100)
	fm.set_process(false)
	await still_frames(3)
	eq("1.0.0-content world blocks the boot (mismatch, files kept)", fm.session.state, "blocked")
	ok("blocked screen shown with the mismatch message", fm.blocked_box.visible and fm.blocked_label.text.contains("规则或内容版本不符"), fm.blocked_label.text)
	eq("blocked screen: retry is for save faults only, the new-run entry is offered",
		[fm.blocked_retry.visible, fm.blocked_new_run.visible], [false, true])
	ok("blocked screen: no map, no world", not fm.map_area.visible and fm.session.world.is_empty())
	var before := snapshot(d)
	eq("old save on disk before the action is the 1.0.0 mismatch",
		Codec.decode(cat, FileAccess.get_file_as_bytes(d.path_join("world-1.json")))["kind"], "mismatch")
	fm.blocked_new_run.pressed.emit()
	await still_frames(2)
	ok("a confirmation asks first (secondary confirmation)", fm.confirm.visible and fm.confirm.title.text == "旧档 · 保留备份开新局", fm.confirm.title.text)  # UI-IMPL-R3 S2 ledger #25 (T-06; was 新开一局（保留旧档）)
	ok("the confirmation names the backup folder (not the full personal path) and that nothing is deleted",
		fm.confirm.info.text.contains("-backup-") and fm.confirm.info.text.contains("不删除") and not fm.confirm.info.text.contains(d), fm.confirm.info.text)
	# Cancel first: nothing changes, still blocked.
	fm.confirm.cancel_btn.pressed.emit()
	await still_frames(2)
	eq("cancel leaves everything alone", [fm.session.state, snapshot(d) == before], ["blocked", true])
	fm.blocked_new_run.pressed.emit()
	await still_frames(1)
	var backs_before: int = backup_dirs(d).size()
	fm.confirm.ok_btn.pressed.emit()
	await still_frames(2)
	var n := 0
	while fm.session.state == "recovering" and n < 600:
		await still_frames(1)
		n += 1
	eq("after the archive the game enters a fresh world", fm.session.state, "ready")
	ok("the notice states the backup path and that nothing was deleted", fm.notice_label.text.contains("完整备份到") and fm.notice_label.text.contains("未删除"), fm.notice_label.text)
	var backs: Array = backup_dirs(d)
	eq("exactly one new backup directory was created", backs.size(), backs_before + 1)
	if backs.size() < backs_before + 1:
		await unmount_fm()
		return
	var bdir: String = backs[backs.size() - 1]  # sorted: the newest timestamp (with -N suffix) is last
	ok("backup keeps the old world file byte-for-byte", FileAccess.file_exists(bdir.path_join("world-1.json"))
		and FileAccess.get_file_as_bytes(bdir.path_join("world-1.json")) == before["world-1.json"])
	ok("backup keeps the unrelated file byte-for-byte", FileAccess.file_exists(bdir.path_join("keep-me.txt"))
		and FileAccess.get_file_as_bytes(bdir.path_join("keep-me.txt")) == before["keep-me.txt"])
	ok("backup carries no stale writer lock (it was released before the rename)",
		not DirAccess.dir_exists_absolute(bdir.path_join("writer.lock")))
	eq("the original save directory was recreated with a new generation", gen_files(d), ["world-1.json"])
	eq("the new world is the current content version and enterable",
		[best(d)["content"], best(d)["seq"], fm.session.world["seq"]], [Catalog.CONTENT_ID, 1, 1])
	ok("a fresh world: no devices, new round", fm.session.world["devices"].is_empty() and fm.session.world["round_index"] == 1)
	ok("the map is back (blocked screen gone)", fm.map_area.visible and not fm.blocked_box.visible)
	await unmount_fm()


## R9g14b9 cont1 (R2, C2-R9g14B8-FIRSTRUN-TUT-TITLE-SLIVER) headless, in the real first-run state: the entry strip is
## docked under the map (map area 456 px tall at 1280@100), the tutorial is opened from 查看入门教程. 6 window / scale:
## the map title / tool row wholly visible or wholly covered (1280@125 title known, D8 §6-3), the box in the window and
## clear of the right column where it fits between the rail and the column (B2b kept). The f3879bf8 demo-state check
## (case_r9g14b9) passed while the first-run GUI shot still showed the sliver — this is the state of that shot.
func case_r9g14b9_r2_firstrun() -> void:
	begin("FR-r9g14b9-R2")
	var bad: Array = []
	var seen: Array = []
	for win in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
		for pct in [100, 125, 150]:
			var d := fresh("fr-r2-%dx%d-%d" % [win.x, win.y, pct])
			await mount_fm(d, win, pct)
			fm.set_process(false)
			await still_frames(3)
			var strip: bool = fm.tutorial_card.is_visible_in_tree()
			await click_at(center(card_btn("TutorialStart")))
			await still_frames(2)
			var vt := "%dx%d@%d" % [win.x, win.y, pct]
			if not fm.tutorial_panel.is_visible_in_tree():
				bad.append([vt, "panel not open"])
				continue
			var tb := b9_tool_row_bad()
			var box: Rect2 = fm.tutorial_panel.box.get_global_rect()
			var lo: float = fm.nav_rail.get_global_rect().end.x
			var hi: float = fm.inspector.get_global_rect().position.x
			var clear: bool = box.size.x > hi - lo or (box.position.x >= lo - 0.5 and box.end.x <= hi + 0.5)
			var cover := b9_tool_row_cover()
			seen.append([vt, strip, fm.map_area.get_global_rect().size.y, cover.any(func(r): return r[0] == "FieldTitle")])
			if not tb[0].is_empty() or not Rect2(Vector2.ZERO, fm.get_viewport_rect().size).grow(0.5).encloses(box) or not clear \
					or not cover.any(func(r): return r[0] == "FieldTitle"):
				bad.append([vt, tb[0], box, lo, hi])
	ok("R9g14b9 R2 first-run state: entry strip docked and the tool row checked at every window / scale", seen.size() == 6
		and seen.all(func(r): return r[1] and r[3]), seen)
	eq("R9g14b9 R2 first-run tutorial box: map title / tool row wholly visible or covered (1280@125 title known), in the window, clear of the right column where it fits", bad, [])
	await unmount_fm()


func case_tutorial_card() -> void:
	begin("FR-tutorial-card")
	var d := fresh("fr-tutcard")
	await mount_fm(d, Vector2i(1280, 720), 100)
	fm.set_process(false)
	await still_frames(3)
	ok("first save: the entry card is shown on the first screen", fm.tutorial_card.visible)
	eq("card title 新手教程 (R9c / R9d3 §2)", fm.tutorial_card_title.text, "新手教程")
	ok("card body is the one-line goal, not the old long prompt",
		fm.tutorial_card_label.text.contains("先建造风力发电机，再补齐供电路径") and fm.tutorial_card_label.text.length() < 60, fm.tutorial_card_label.text)
	# UI-IMPL-R3 S1c ledger #20: 查看入门教程 + what it opens (was 开始引导; GUIDE highlight not implemented).
	eq("card buttons are 查看入门教程 / 跳过, with the note", [card_btn("TutorialStart").text, card_btn("TutorialSkip").text, fm.tutorial_card_note.text],
		["查看入门教程", "跳过", "打开入门教程，了解建造与供电步骤。"])
	ok("card and its buttons inside the window, texts not clipped", inside(fm.tutorial_card)
		and inside(fm.tutorial_card_title) and inside(card_btn("TutorialStart")) and inside(card_btn("TutorialSkip"))
		and unclipped(fm.tutorial_card_title) and unclipped(fm.tutorial_card_label))
	# UI-IMPL-R3 S1b ledger #10: a strip docked under the map in the map column (was: above the goal card).
	eq("the card is a strip docked under the map; no goal card on the main screen",
		[fm.tutorial_card.get_parent() == fm.map_stack, fm.tutorial_card.get_index() == fm.map_area.get_index() + 1, fm.goal_card.is_visible_in_tree()], [true, true, false])
	var seq0: int = fm.session.store.seq_hw
	await click_at(center(card_btn("TutorialStart")))
	await still_frames(2)
	eq("开始引导: resume_step(TUT-01) saved once", [tv(fm.session)["guided"], tv(fm.session)["resume_id"], fm.session.store.seq_hw],
		[true, "TUT-01", seq0 + 1])
	ok("开始引导 actually opens the tutorial panel (进入 TUT-01)", fm.tutorial_panel.visible)
	eq("the panel shows TUT-01 as the current recommendation", fm.tutorial_panel.step_state("TUT-01"), "当前推荐")
	ok("panel status says guided", fm.tutorial_panel.status.text.contains("引导：开启"), fm.tutorial_panel.status.text)
	ok("card closed after starting", not fm.tutorial_card.visible)
	ok("building is not locked while guided (session accepts builds)", fm.session.submit("build", ["F01", "G1", 2, 2, 0])["ok"], fm.notice)
	fm.tutorial_panel.close_btn.pressed.emit()
	await still_frames(2)
	eq("after closing the panel the built device is there", fm.session.world["devices"].size(), 1)
	await unmount_fm()

	begin("FR-tutorial-skip")
	d = fresh("fr-tutskip")
	await mount_fm(d, Vector2i(1280, 720), 100)
	fm.set_process(false)
	await still_frames(3)
	seq0 = fm.session.store.seq_hw
	await click_at(center(card_btn("TutorialSkip")))
	await still_frames(2)
	eq("跳过: closed for the session, nothing saved, no lock on building",
		[fm.tutorial_card.visible, tv(fm.session)["guided"], fm.session.store.seq_hw, fm.session.state], [false, false, seq0, "ready"])
	ok("skip states 本次不再提示", fm.notice_label.text.begins_with("本次不再提示"), fm.notice_label.text)
	ok("building still works after skipping", fm.session.submit("build", ["F01", "G1", 2, 2, 0])["ok"])
	await unmount_fm()


func case_fog_light() -> void:
	begin("FR-fog-light")
	ok("fog alpha is light now (was 0.85)", FieldViewF.FOG_ALPHA < 0.6 and FieldViewF.FOG_ALPHA >= 0.35, FieldViewF.FOG_ALPHA)
	ok("fog colour is a light neutral (warm gray-blue), never a saturated blue",
		FieldViewF.C_FOG.r >= 0.7 and FieldViewF.C_FOG.g >= 0.7 and FieldViewF.C_FOG.b >= 0.7
		and FieldViewF.C_FOG.b - FieldViewF.C_FOG.r <= 0.12, FieldViewF.C_FOG)
	ok("per-cell peak layer alpha stays a light veil", FieldViewF.FOG_LAYERS[0] * FieldViewF.FOG_ALPHA < 0.25,
		FieldViewF.FOG_LAYERS[0] * FieldViewF.FOG_ALPHA)
	var d := fresh("fr-fog")
	await mount_fm(d, Vector2i(1280, 720), 100)
	fm.set_process(false)
	await still_frames(3)
	var f: Dictionary = cat.fields["F01"]
	var fog_cells := {}
	for e in fm.view.fog_model.get("fogged", []):
		for c in e["cells"]:
			fog_cells[c] = e["eid"]
	var unp := {}
	var owned := {}
	for y in f["h"]:
		for x in f["w"]:
			var l := World.land(cat, fm.session.world, "F01", x, y)
			if l["state"] == "unpurchased":
				unp[Vector2i(x, y)] = l["eid"]
			elif l["state"] == "buildable":
				owned[Vector2i(x, y)] = true
	eq("fog covers exactly the unpurchased cells", fog_cells, unp)
	ok("no fog on any owned / initial-land cell", owned.keys().all(func(c): return not fog_cells.has(c)), fog_cells.keys().filter(func(c): return owned.has(c)))
	var init_cells: Array = []
	var init_lo := Vector2i(9999, 9999)
	var init_hi := Vector2i(-1, -1)
	for y in f["h"]:
		for x in f["w"]:
			if cat.zone("F01", x, y) == "0":
				init_cells.append(Vector2i(x, y))
				init_lo = Vector2i(mini(init_lo.x, x), mini(init_lo.y, y))
				init_hi = Vector2i(maxi(init_hi.x, x), maxi(init_hi.y, y))
	eq("F01 initial land is the 8×8 central mask", [init_hi.x - init_lo.x + 1, init_hi.y - init_lo.y + 1, init_cells.size()], [8, 8, 64])
	ok("initial 8×8: zero fogged cells", init_cells.all(func(c): return not fog_cells.has(c)), init_cells.filter(func(c): return fog_cells.has(c)))
	ok("both expansions still fogged", (fm.view.fog_model["fogged"] as Array).any(func(e): return e["eid"] == "F01-E1")
		and (fm.view.fog_model["fogged"] as Array).any(func(e): return e["eid"] == "F01-E2"), fm.view.fog_model)
	await unmount_fm()


## A fresh save built into the reference demo layout (the probe's placements).
func demo_world() -> Dictionary:
	var w := World.new_world(cat, A0)
	for b in DEMO_LAYOUT:
		var r: Dictionary = Commands.build(cat, w, "F01", b[0], b[1], b[2], b[3])
		ok("demo layout build " + str(b), r["ok"], r.get("reasons"))
		w = r["world"]
	ok("demo layout valid", World.validate(cat, w).is_empty())
	return w


## mount_fm with extra CLI args (this chain has no ft10_s_runner mount_args).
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


## Sample the screenshot pixels at the given cell centre (window px): evidence for the fog lightness.
func _cell_px(img: Image, cell: Vector2i) -> Color:
	var p: Vector2 = fm.view.get_global_position() + Vector2(fm.view.basis.cell_rect(cell.x, cell.y).get_center())
	return img.get_pixelv(Vector2i(roundi(p.x), roundi(p.y)))


## The first unpurchased E1 / E2 cell (y then x) of the current field whose centre is on the visible
## map (UI-IMPL-R3 S1b ledger #13: the docked tutorial strip now takes the bottom of the map column, so
## the first cell may sit under it; was: the first cell, visible or not).
func _fog_cell(eid: String) -> Vector2i:
	var f: Dictionary = cat.fields["F01"]
	# Visible map = the map area below / right of the coordinate header strips.
	var ma: Rect2 = fm.map_area.get_global_rect()
	var vis := Rect2(ma.position + Vector2(fm.view.hdr_w, fm.view.hdr_h), ma.size - Vector2(fm.view.hdr_w, fm.view.hdr_h)).grow(-8.0)
	for y in f["h"]:
		for x in f["w"]:
			if World.land(cat, fm.session.world, "F01", x, y).get("eid", "") == eid:
				var p: Vector2 = fm.view.get_global_position() + Vector2(fm.view.basis.cell_rect(x, y).get_center())
				if vis.has_point(p):
					return Vector2i(x, y)
	return Vector2i(-1, -1)


func case_shots() -> void:
	for win in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
		begin("FR-shots-%dx%d" % [win.x, win.y])
		var d := fresh("fr-shots-%dx%d" % [win.x, win.y])
		await mount_args(d, win, 100, ["--theme=day"])
		fm.set_process(false)
		await still_frames(3)
		await shot("firstrun-%dx%d-default" % [win.x, win.y])
		# Pixel evidence: a central 8×8 cell vs fogged E1 / E2 cells, from the same captured frame.
		var img := vp.get_texture().get_image()
		# R3 S1b ledger #13: with the docked tutorial strip the default 1280x720 view may not show an E2
		# cell; then all three samples come from one 场地总览 (fit) frame instead.
		if _fog_cell("F01-E1") == Vector2i(-1, -1) or _fog_cell("F01-E2") == Vector2i(-1, -1):
			fm.fit_btn.pressed.emit()
			await still_frames(3)
			RenderingServer.force_draw()
			await still_frames(1)
			img = vp.get_texture().get_image()
		var c0: Color = _cell_px(img, Vector2i(2, 2))
		var e1: Color = _cell_px(img, _fog_cell("F01-E1"))
		var e2: Color = _cell_px(img, _fog_cell("F01-E2"))
		# R7 (AC-R3-01, D12; TERRAIN-FOG not adopted): F01 draws the terrain obstacle layer (v3 from R9a) of each unbought
		# pack instead of the A3 fog veil; the old light-veil colour check no longer applies.
		ok("unbought packs show their terrain obstacle layer (v3 from R9a) (no fog veil)",
			not fm.view._terr.is_empty() and fm.view.fog_model["fogged"].all(func(x): return x["render"] == "obstacle-layer")
			and fm.view.obstacle_alphas() == {"F01-E1": 1.0, "F01-E2": 1.0}, [fm.view.obstacle_alphas(), {"central": str(c0), "E1": str(e1), "E2": str(e2)}])
		# R9a (terrain v3): |b - r| also flagged plain yellow-green meadow; the intent is "no blue veil", i.e. blue
		# must not dominate. The old "central brighter than the unbought zones" assumed dark v2 obstacle blocks; v3
		# groups have natural gaps (a cell-centre sample may be meadow; grass never implies buildable land), so the
		# contract checked instead is the obstacle layer drawn at full alpha over every unbought pack (above).
		ok("pixels: no blue veil on the unbought packs (blue never dominates)",
			e1.b - maxf(e1.r, e1.g) < 0.1 and e2.b - maxf(e2.r, e2.g) < 0.1, {"central": str(c0), "E1": str(e1), "E2": str(e2)})
		ok("unbought packs drawn with their obstacle layer at full alpha (no fade, no fog)",
			fm.view._terr.has("F01-E1") and fm.view._terr.has("F01-E2") and fm.view.obstacle_alphas().values().all(func(a): return a == 1.0), fm.view.obstacle_alphas())
		await click_at(center(card_btn("TutorialStart")))
		await still_frames(2)
		await shot("firstrun-%dx%d-tutorial" % [win.x, win.y])
		# R9g14b9 (R2): at the screenshot moment (no frame since the capture), the map title and the tool row are either
		# wholly on screen or wholly under the tutorial box — no sliver above the box edge.
		var cover := b9_tool_row_cover()
		eq("firstrun-%dx%d-tutorial: R9g14b9 R2 map title / tool row wholly visible or wholly covered by the tutorial box (no sliver)" % [win.x, win.y],
			[cover.any(func(r): return r[0] == "FieldTitle"), b9_tool_row_bad()[0]], [true, []])
		if not shots.is_empty() and typeof(shots[-1]) == TYPE_DICTIONARY:
			shots[-1]["b9_tool_row"] = cover
		fm.tutorial_panel.close_btn.pressed.emit()
		await still_frames(2)
		await unmount_fm()
		var dd := seed_dir("fr-shots-demo-%dx%d" % [win.x, win.y], demo_world())
		await mount_args(dd, win, 100, ["--theme=day"])
		fm.set_process(false)
		await still_frames(3)
		await shot("firstrun-%dx%d-demo-layout" % [win.x, win.y])
		await unmount_fm()
