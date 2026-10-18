extends SceneTree
## FT-07 S5 headless UI runner (kickoff checklist §6.2 D01/D02, §3.1, §8): the layout modal over the
## real formal main scene. D01: full-window modal, independent draft, the world keeps running, and a
## save fault (t unchanged), RECOVERING, READ_ONLY (second window) and BANKRUPT reach the modal at
## once and stop editing. D02: draft drag / R / build / remove, initial value = current layout, load
## never applies, overwrite asks first, save keeps the blueprint after cancel, a failed save keeps the
## draft, a plain cancel adds no blueprint. Plus modal fit at 1280x720 / 1920x1080 x 100/125/150 %.
## S5 issues no nonce and applies nothing (S6); every case checks the world and its files are untouched.
## Run: HOME=/tmp/godot-home Godot --headless --path <worktree> --script tests/formal/ft07_ui_runner.gd \
##        ++ --scratch=<abs dir outside default user dirs> --out=<abs json path>
## Writes only below --scratch (verification dirs) and to --out. Exit code 0 only if every check
## passed. The 350 ms hold uses an injected clock; session clocks are pinned. Synthetic events are not
## real mouse input (R-18).

const Catalog = preload("res://src/formal/content/catalog.gd")
const World = preload("res://src/formal/model/world.gd")
const Layout = preload("res://src/formal/model/layout.gd")
const WorldStore = preload("res://src/formal/save/world_store.gd")
const GridBasis = preload("res://src/formal/ui/grid_basis.gd")
const FormalMain = preload("res://src/formal/formal_main.gd")
const MakeSave = preload("res://tests/formal/ft03_make_save.gd")

const WINDOWS := [Vector2i(1280, 720), Vector2i(1920, 1080)]
const SCALES := [100, 125, 150]
## The bootstrap layout as a normalised draft (sorted by kind), slot i = virtual id i + 1.
const BOOT_ROWS := ["C1@3,3,0", "G1@2,2,0", "N1@4,2,0", "N2@6,2,0", "N3@7,2,0", "N4@4,5,0", "R1@7,5,0", "U1@6,5,0"]

var cat
var results: Array = []
var metrics := {}
var cur := ""
var done: Array = []  # phases that reached their last line
var scratch := ""
var now_ms := 1000000
var wall_ms := 0
var mono_us := 0
var sv: SubViewport = null
var m = null


func _initialize() -> void:
	var out := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--scratch="):
			scratch = a.substr(10).simplify_path()
		elif a.begins_with("--out="):
			out = a.substr(6)
	_main(out)


func _main(out: String) -> void:
	var t0 := Time.get_ticks_msec()
	cur = "setup"
	var lr: Dictionary = Catalog.load_dir()
	if not ok("catalog loads", lr["ok"], str(lr["error"])):
		_finish(out, t0)
		return
	cat = lr["catalog"]
	if not ok("scratch dir given (absolute)", scratch != "" and scratch.is_absolute_path(), scratch):
		_finish(out, t0)
		return
	DirAccess.make_dir_recursive_absolute(scratch)
	wall_ms = int(Time.get_unix_time_from_system() * 1000.0)
	await d01()
	await d01_readonly()
	await d01_bankrupt()
	await d02()
	await fit()
	await unmount()
	# A script error aborts its phase without a failed check; every phase must reach its end.
	cur = "runner"
	eq("every phase ran to its end", done, ["D01", "D01 READ_ONLY", "D01 BANKRUPT", "D02", "S5 fit"])
	_finish(out, t0)


func _finish(out: String, t0: int) -> void:
	var fails := 0
	for r in results:
		if not r["ok"]:
			fails += 1
			print("FAIL ", r["id"], " ", r["name"], " :: ", r["detail"])
	var summary := {"runner": "tests/formal/ft07_ui_runner.gd", "checks": results.size(), "failures": fails,
		"elapsed_ms": Time.get_ticks_msec() - t0, "engine": Engine.get_version_info()["string"],
		"input": "synthetic InputEvent via SubViewport.push_input; injected clock for the 350 ms hold; pinned session clocks (not real mouse, R-18)",
		"metrics": metrics, "results": results}
	if out != "":
		var f := FileAccess.open(out, FileAccess.WRITE)
		f.store_string(JSON.stringify(summary, " ", false))
		f.close()
	print("FT07_UI checks=%d failures=%d elapsed_ms=%d" % [results.size(), fails, summary["elapsed_ms"]])
	quit(0 if fails == 0 else 1)


func ok(name: String, cond: bool, detail = "") -> bool:
	results.append({"id": cur, "name": name, "ok": cond, "detail": str(detail)})
	return cond


func eq(name: String, got, want) -> bool:
	return ok(name, got == want, "got=%s want=%s" % [str(got), str(want)])


# ---------------------------------------------------------------- harness


func rm_tree(d: String) -> void:
	if not d.begins_with(scratch + "/") or not DirAccess.dir_exists_absolute(d):
		return
	for sub in DirAccess.get_directories_at(d):
		rm_tree(d.path_join(sub))
	for f in DirAccess.get_files_at(d):
		DirAccess.remove_absolute(d.path_join(f))
	DirAccess.remove_absolute(d)


func fresh(name: String) -> String:
	var d := scratch.path_join(name)
	rm_tree(d)
	return d


func frames(n: int) -> void:
	for i in n:
		await process_frame


func layout_save(name: String) -> String:
	var dir := fresh(name)
	var w: Dictionary = MakeSave.write(cat, PackedStringArray(["--verification-dir=" + dir]), "layout")
	ok("layout preset save written (%s)" % name, w["ok"], w.get("error", ""))
	# Re-pin the session wall clock to the new save's anchor (earlier phases advanced it): load gap ~0.
	wall_ms = WorldStore._now_ms()
	return dir


## Mount the real formal main scene in a window-sized SubViewport on a verification dir.
func mount(dir: String, wsize: Vector2i, pct: int) -> void:
	await unmount()
	sv = SubViewport.new()
	sv.size = wsize
	root.add_child(sv)
	m = _add_main(sv)
	m.boot(PackedStringArray(["--verification-dir=" + dir, "--ui-scale=%d" % pct]))
	await frames(3)


## A formal main scene under v (its MapInput exists after _ready), on the injected clocks.
func _add_main(v: SubViewport):
	var fm = FormalMain.new()
	fm.autostart = false
	v.add_child(fm)
	fm.input.clock = func(): return now_ms
	fm.session_hook = pin_clocks
	return fm


## Session clocks are pinned: wall_ms is taken before any save is written, so the load gap is 0 and
## no online tick or catch-up runs unless a test advances wall_ms / mono_us.
func pin_clocks(s) -> void:
	s.wall_clock = func(): return wall_ms
	s.mono_clock = func(): return mono_us


func unmount() -> void:
	if sv != null:
		root.remove_child(sv)  # FormalMain._exit_tree releases the writer lock
		sv.free()
		sv = null
		m = null
	await process_frame


## One online second: the next frame's _process runs exactly one tick (frames(2), see ft03 R2 UI).
func tick_once() -> void:
	wall_ms += 1000
	mono_us += 1000000
	await frames(2)


func dlg():
	return m.layout_dlg


func dst() -> String:
	return m.layout_dlg.dinput.state_name()


func rows(items: Array) -> Array:
	var out: Array = []
	for it in items:
		out.append("%s@%d,%d,%d" % [it["kind"], it["x"], it["y"], it["rot"]])
	return out


func seq() -> int:
	return m.session.world["seq"]


func snap() -> String:
	return JSON.stringify([m.session.world["seq"], m.session.world["t"], m.session.world["devices"], m.session.world["coins_uC"]])


## World generation files of a save dir (a draft action must never write one).
func world_files(dir: String) -> Array:
	var a: Array = []
	for n in DirAccess.get_files_at(dir):
		if n.begins_with("world-"):
			a.append(n)
	a.sort()
	return a


## Every file under blueprints/F01 (committed .json, delete marks and any .pending residue).
func bp_files(dir: String) -> Array:
	var d := dir.path_join("blueprints").path_join("F01")
	if not DirAccess.dir_exists_absolute(d):
		return []
	var a: Array = Array(DirAccess.get_files_at(d))
	a.sort()
	return a


## Committed blueprint generations only (no .pending residue).
func committed(files: Array) -> Array:
	return files.filter(func(n): return n.ends_with(".json"))


## Draft-view-local centre of cell c -> viewport position.
func dcpt(c: Vector2i) -> Vector2:
	var v = m.layout_dlg.dview
	var r: Rect2i = v.basis.cell_rect(c.x, c.y)
	var local := Vector2(r.position) + Vector2(r.size) * 0.5
	if v.hit_cell(local) != c:
		ok("test point for draft cell %s is on screen" % GridBasis.coord(c.x, c.y), false, "local=%s view=%s" % [str(local), str(v.size)])
	return v.get_global_rect().position + local


func cpt(c: Vector2i) -> Vector2:
	var r: Rect2i = m.view.basis.cell_rect(c.x, c.y)
	return m.view.get_global_rect().position + Vector2(r.position) + Vector2(r.size) * 0.5


func center_of(c: Control) -> Vector2:
	return c.get_global_rect().get_center()


func _mouse(e: InputEventMouse, p: Vector2, mask: int) -> void:
	e.position = p
	e.global_position = p
	e.button_mask = mask
	sv.push_input(e, true)


func btn(p: Vector2, b: int, pressed: bool, mask: int) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = b
	e.pressed = pressed
	e.factor = 1.0
	_mouse(e, p, mask)


func hover(p: Vector2) -> void:
	_mouse(InputEventMouseMotion.new(), p, 0)


func drag(p: Vector2, mask: int = MOUSE_BUTTON_MASK_LEFT) -> void:
	_mouse(InputEventMouseMotion.new(), p, mask)


func press(p: Vector2) -> void:
	hover(p)
	btn(p, MOUSE_BUTTON_LEFT, true, MOUSE_BUTTON_MASK_LEFT)


func release(p: Vector2) -> void:
	btn(p, MOUSE_BUTTON_LEFT, false, 0)


func click(p: Vector2) -> void:
	press(p)
	release(p)
	await process_frame


func key(code: Key, pressed: bool, echo: bool = false) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.physical_keycode = code
	e.pressed = pressed
	e.echo = echo
	sv.push_input(e, true)


func tap(code: Key) -> void:
	key(code, true)
	key(code, false)


## Press-hold-drag a draft device from cell a to cell b and release (the 350 ms hold on the clock).
func draft_drag(a: Vector2i, b: Vector2i) -> void:
	var p := dcpt(a)
	press(p)
	now_ms += 400
	drag(p + Vector2(8, 0))
	drag(dcpt(b))
	release(dcpt(b))
	await process_frame


func draft_build(kind: String, c: Vector2i) -> void:
	m.layout_dlg.dmenu.button(kind).pressed.emit()
	await click(dcpt(c))
	tap(KEY_ESCAPE)
	await process_frame


## The draft editing surface is closed outside READY: menu, save, name, remove, drag and build.
func locked_checks(tag: String, dir: String) -> void:
	var d = dlg()
	ok("%s: draft menu, save, save-as, name and remove disabled" % tag,
		d.dmenu.button("C1").disabled and d.save_btn.disabled and d.save_as_btn.disabled and not d.name_edit.editable and d.remove_btn.disabled,
		"menu=%s save=%s as=%s name=%s rm=%s" % [d.dmenu.button("C1").disabled, d.save_btn.disabled, d.save_as_btn.disabled, d.name_edit.editable, d.remove_btn.disabled])
	var before: Array = rows(d.items)
	var p := dcpt(Vector2i(2, 2))
	press(p)
	now_ms += 400
	drag(p + Vector2(10, 0))
	ok("%s: press-and-drag on a draft device does not enter the move" % tag, dst() != "MOVE_PREVIEW", dst())
	release(p + Vector2(10, 0))
	await process_frame
	d.dinput.begin_build("C1")
	ok("%s: draft build mode refused" % tag, dst() != "BUILD", dst())
	var files := bp_files(dir)
	d._on_save(true)
	d._on_save(false)
	eq("%s: save paths write no blueprint" % tag, bp_files(dir), files)
	eq("%s: draft kept unchanged" % tag, rows(d.items), before)
	tap(KEY_ESCAPE)
	await process_frame
	ok("%s: Esc does not close the modal" % tag, d.visible, "")


# ---------------------------------------------------------------- D01


func d01() -> void:
	cur = "D01"
	var dir := layout_save("s5-d01")
	await mount(dir, WINDOWS[0], 100)
	if not ok("layout save ready, clocks pinned (t=0)", m.session.state == "ready" and m.session.world["t"] == 0, m.session.message):
		return
	var d = dlg()
	var gens := world_files(dir)
	ok("layout button shown in READY", m.layout_btn.visible and not m.layout_btn.disabled, "")
	m.layout_btn.pressed.emit()
	await frames(2)
	ok("layout button opens the modal", d.visible, "")
	eq("modal covers the whole window", Rect2i(d.get_global_rect()), Rect2i(Vector2i.ZERO, WINDOWS[0]))
	var covered := true
	var detail := ""
	for c in [m.layout_btn, m.prio_btn, m.research_btn, m.menu.button("C1")]:
		hover(center_of(c))
		var hc = sv.gui_get_hovered_control()
		if hc == null or not d.is_ancestor_of(hc):
			covered = false
			detail += "%s->%s " % [c.name, hc.name if hc != null else "null"]
	hover(cpt(Vector2i(2, 2)))
	var hm = sv.gui_get_hovered_control()
	if hm == null or not d.is_ancestor_of(hm):
		covered = false
		detail += "map->%s" % (hm.name if hm != null else "null")
	ok("modal blocks the main scene: top bar, build menu and map are under the modal", covered, detail)
	ok("keyboard focus is on the draft view, not the main map", d.dview.has_focus() and not m.view.has_focus(), "")
	eq("main map input idle", m.input.state_name(), "IDLE")
	eq("draft initial value = current layout (normalised)", rows(d.items), BOOT_ROWS)
	var ids: Array = []
	for x in d.dw["devices"]:
		ids.append(x["id"])
	eq("draft devices are virtual slots 1..8 (not real ids)", ids, [1, 2, 3, 4, 5, 6, 7, 8])
	ok("draft opens clean, says initialised and not applied", not d.dirty and d.bp_id == null and d.notice.contains("初始化") and d.notice.contains("未应用"), d.notice)
	ok("title says draft preview, not applied", d.title.text.contains("草稿") and d.title.text.contains("未应用"), d.title.text)
	ok("READY status: game running, draft not applied", d.status_label.text.begins_with("游戏照常经营") and d.status_label.text.contains("未应用") and not d.retry_btn.visible, d.status_label.text)
	eq("close button: plain close when clean", d.close_btn.text, "关闭")
	eq("opening wrote no world generation", world_files(dir), gens)
	# The world keeps running under the modal; the draft does not follow it.
	for k in 3:
		await tick_once()
	ok("world keeps running under the modal (t=3), draft unchanged", m.session.world["t"] == 3 and rows(d.items) == BOOT_ROWS and not d.dirty and d.visible,
		"t=%d" % m.session.world["t"])
	# A draft build mode is open when the save fault hits.
	d.dmenu.button("C1").pressed.emit()
	eq("setup: draft build mode C1", dst(), "BUILD")
	m.session.store.fault = {"write": true}
	var t_before := -1
	var txt_before := ""
	for k in 20:
		t_before = m.session.world["t"]
		txt_before = d.status_label.text
		await tick_once()
		if m.session.state != "ready":
			break
	eq("save point under a write fault -> HALTED", m.session.state, "halted")
	eq("failed save: world t unchanged on that frame", m.session.world["t"], t_before)
	metrics["d01_fault_t"] = t_before
	ok("modal status changes on the same frame although t did not move", d.status_label.text != txt_before and d.status_label.text.contains("保存故障")
		and d.status_label.text.contains("请重试保存或关闭视图"), d.status_label.text)
	ok("HALTED: modal retry shown, main halt bar shown", d.retry_btn.visible and m.halt_bar.visible, "")
	ok("HALTED ends the draft build mode at once", dst() != "BUILD" and not d.dview.build_mode, dst())
	eq("HALTED: close button still a plain close (no pending layout txn)", d.close_btn.text, "关闭")
	await locked_checks("HALTED", dir)
	d.retry_btn.pressed.emit()
	ok("modal retry while the fault persists stays HALTED, notice in the status", m.session.state == "halted" and d.status_label.text.contains("经营提示：重试未成功"), d.status_label.text)
	m.session.store.fault = {}
	d.retry_btn.pressed.emit()
	for k in 20:
		if m.session.state != "recovering":
			break
		await process_frame
	ok("modal retry after the fault clears: READY, status back, notice shown", m.session.state == "ready" and d.status_label.text.begins_with("游戏照常经营")
		and d.status_label.text.contains("经营提示：重试成功") and not d.retry_btn.visible, d.status_label.text)
	ok("READY again: draft editable", not d.dmenu.button("C1").disabled and not d.save_btn.disabled and d.name_edit.editable, "")
	eq("draft survived the fault and retry", rows(d.items), BOOT_ROWS)
	# RECOVERING (catch-up after resume) shows in the modal with its progress.
	m.session.budget_us = 0
	wall_ms = int(m.session.world["wall_consumed_ms"]) + 200000
	m.session.resume_hint = true
	await frames(2)
	ok("RECOVERING shown in the modal with the catch-up progress", m.session.state == "recovering" and d.status_label.text.begins_with("正在补算离线时间")
		and d.status_label.text.contains("草稿暂不能修改"), "%s | %s" % [m.session.state, d.status_label.text])
	await locked_checks("RECOVERING", dir)
	m.session.budget_us = 1000000
	for k in 40:
		if m.session.state != "recovering":
			break
		await process_frame
	ok("catch-up done: READY, the offline result notice is readable in the modal", m.session.state == "ready"
		and d.status_label.text.contains("经营提示：离线经营结果已保存"), d.status_label.text)
	ok("offline results open above the modal, the modal stays", m.recovery_results.visible and d.visible, "")
	tap(KEY_ESCAPE)
	await process_frame
	ok("Esc closes the offline results only", not m.recovery_results.visible and d.visible, "")
	eq("draft survived the catch-up", rows(d.items), BOOT_ROWS)
	d.close_btn.pressed.emit()
	await process_frame
	ok("close: modal hidden, focus back on the main map", not d.visible and m.view.has_focus(), "")
	eq("D01 wrote no blueprint file", bp_files(dir), [])
	done.append(cur)


## A second window on the same dir is READ_ONLY: the modal opens on the current layout, read only.
func d01_readonly() -> void:
	cur = "D01 READ_ONLY"
	var dir: String = m.session.root
	var keep_sv := sv
	var keep_m = m
	sv = SubViewport.new()
	sv.size = WINDOWS[0]
	root.add_child(sv)
	m = _add_main(sv)
	m.boot(PackedStringArray(["--verification-dir=" + dir]))
	await frames(3)
	var base := snap()
	eq("second window on the same dir opens READ_ONLY", m.session.state, "readonly")
	m.layout_btn.pressed.emit()
	await frames(2)
	var d = dlg()
	ok("READ_ONLY: modal opens, status says read only", d.visible and d.status_label.text.begins_with("只读："), d.status_label.text)
	eq("READ_ONLY: draft initial value = current layout", rows(d.items), BOOT_ROWS)
	await locked_checks("READ_ONLY", dir)
	var r: Dictionary = d.bp.save("F01", null, "只读测试", d.items)
	ok("READ_ONLY: the blueprint store itself refuses to save (no writer lock)", not r["ok"] and r["error"] != "", r["error"])
	eq("READ_ONLY window wrote nothing", [snap(), bp_files(dir)], [base, []])
	root.remove_child(sv)
	sv.free()
	sv = keep_sv
	m = keep_m
	await process_frame
	eq("first window still the writer", m.session.state, "ready")
	done.append(cur)


func d01_bankrupt() -> void:
	cur = "D01 BANKRUPT"
	var dir := layout_save("s5-bankrupt")
	var ws = WorldStore.new(cat, dir)
	var o: Dictionary = ws.open()
	var c := {"ok": false, "error": "no world"}
	if o["world"] != null:
		var wb: Dictionary = o["world"].duplicate(true)
		wb["bankrupt"] = 1
		c = ws.commit(wb)
	ws.close()
	if not ok("setup: bankrupt world committed", c["ok"], c.get("error", "")):
		return
	await mount(dir, WINDOWS[0], 100)
	eq("bankrupt save opens BANKRUPT", m.session.state, "bankrupt")
	var gens := world_files(dir)
	m.layout_btn.pressed.emit()
	await frames(2)
	var d = dlg()
	ok("BANKRUPT: modal opens, status says bankrupt and frozen", d.visible and d.status_label.text.begins_with("已破产") and not d.retry_btn.visible, d.status_label.text)
	eq("BANKRUPT: draft initial value = current layout", rows(d.items), BOOT_ROWS)
	await locked_checks("BANKRUPT", dir)
	eq("BANKRUPT: nothing written", [world_files(dir), bp_files(dir)], [gens, []])
	d.close_btn.pressed.emit()
	await process_frame
	ok("BANKRUPT: modal closes", not d.visible, "")
	done.append(cur)


# ---------------------------------------------------------------- D02


func d02() -> void:
	cur = "D02"
	var dir := layout_save("s5-d02")
	await mount(dir, WINDOWS[0], 100)
	if not ok("layout save ready", m.session.state == "ready", m.session.message):
		return
	var d = dlg()
	var base := snap()
	var gens := world_files(dir)
	m.layout_btn.pressed.emit()
	await frames(2)
	eq("draft starts as the current layout", rows(d.items), BOOT_ROWS)
	# Drag G1 (draft slot 2) from C3 to C7.
	var p := dcpt(Vector2i(2, 2))
	press(p)
	now_ms += 400
	drag(p + Vector2(8, 0))
	eq("draft hold + drag enters MOVE_PREVIEW", dst(), "MOVE_PREVIEW")
	drag(dcpt(Vector2i(2, 6)))
	ok("draft move preview at C7 is legal", d.preview.get("x") == 2 and d.preview.get("y") == 6 and d.preview_reasons.is_empty() and d.info.text.contains("可以放下"), d.info.text)
	release(dcpt(Vector2i(2, 6)))
	await process_frame
	ok("drag moves G1 in the draft only", rows(d.items).has("G1@2,6,0") and not rows(d.items).has("G1@2,2,0") and d.dirty and d.notice.begins_with("草稿：已移动 G1"), str(rows(d.items)))
	ok("draft view shows G1 at C7, real map still at C3", d.dview.occ_at(Vector2i(2, 6)) == 2 and d.dview.occ_at(Vector2i(2, 2)) == 0 and m.view.occ_at(Vector2i(2, 2)) == 1, "")
	eq("world untouched by the draft move", snap(), base)
	eq("close button now discards the unsaved draft", d.close_btn.text, "取消并关闭（丢弃未保存的草稿）")
	# Illegal drop onto N1: back to the original slot with a reason.
	var before: Array = rows(d.items)
	await draft_drag(Vector2i(3, 3), Vector2i(4, 2))
	ok("illegal drop (onto N1): draft unchanged, reason shown", rows(d.items) == before and dst() == "IDLE" and d.notice.begins_with("草稿：未移动，留在原位"), d.notice)
	# R during the move rotates; release in place commits the rotation.
	p = dcpt(Vector2i(3, 3))
	press(p)
	now_ms += 400
	drag(p + Vector2(8, 0))
	tap(KEY_R)
	ok("R rotates the draft move preview", d.dinput.rot == 1 and d.preview.get("rot") == 1, str(d.preview))
	release(p + Vector2(8, 0))
	await process_frame
	ok("R then release: C1 rotated in the draft", rows(d.items).has("C1@3,3,1"), str(rows(d.items)))
	# Build from the draft menu.
	d.dmenu.button("C1").pressed.emit()
	eq("draft menu C1 enters draft BUILD", dst(), "BUILD")
	ok("main map input not involved", m.input.state_name() == "IDLE", m.input.state_name())
	await click(dcpt(Vector2i(9, 9)))
	ok("left click places C1 at J10 in the draft, mode stays", rows(d.items).size() == 9 and rows(d.items)[8] == "C1@9,9,0" and dst() == "BUILD" and d.notice.begins_with("草稿：已放置 C1"), str(rows(d.items)))
	await click(dcpt(Vector2i(9, 9)))
	ok("placing on an occupied cell is refused in the draft", rows(d.items).size() == 9 and d.notice.begins_with("草稿：不能放置"), d.notice)
	tap(KEY_ESCAPE)
	await process_frame
	ok("Esc ends the draft build mode, the modal stays", dst() == "IDLE" and d.visible, dst())
	# Remove with Delete.
	await click(dcpt(Vector2i(9, 9)))
	eq("click selects the new draft C1 (slot 9)", d.sel, 9)
	tap(KEY_DELETE)
	await process_frame
	ok("Delete removes it from the draft", rows(d.items).size() == 8 and not rows(d.items).has("C1@9,9,0") and d.sel == 0 and d.notice.begins_with("草稿：已移除 C1"), str(rows(d.items)))
	tap(KEY_ESCAPE)
	await process_frame
	ok("Esc in IDLE does not close the modal", d.visible, "")
	eq("world untouched by draft edits", [snap(), world_files(dir)], [base, gens])
	# Save as a new blueprint.
	var edited: Array = rows(d.items)
	d.name_edit.text = "S5 草稿一"
	# Esc that the draft view does not see (focus in the name field) still never closes the modal.
	d.name_edit.grab_focus()
	tap(KEY_ESCAPE)
	await process_frame
	ok("Esc with focus in the blueprint name field does not close the modal", d.visible and d.name_edit.text == "S5 草稿一", d.name_edit.text)
	# With no focused control the key is unhandled and the host routes it to the modal (key_input).
	d.name_edit.release_focus()
	tap(KEY_ESCAPE)
	await process_frame
	ok("Esc with no focused control (routed by the host) does not close the modal", d.visible, "")
	d.dview.grab_focus()
	d.save_btn.pressed.emit()
	ok("save: blueprint written, game not changed", d.bp_msg.text.begins_with("图纸已保存：“S5 草稿一”（第 1 代）") and d.bp_msg.text.contains("游戏未改变") and not d.dirty and d.bp_id != null, d.bp_msg.text)
	var bid: String = d.bp_id if d.bp_id != null else ""
	eq("one committed blueprint file", bp_files(dir), [bid + ".0000000000000001.json"])
	var rd: Dictionary = d.bp.read("F01", bid)
	eq("stored blueprint = the draft (normalised)", rows(rd["items"]), rows(Layout.normalize_intent(cat, "F01", d.items)["items"]))
	ok("list shows it, save now targets it", d.bp_list.item_count == 1 and d.save_btn.text == "保存到当前图纸" and d.close_btn.text == "关闭", d.save_btn.text)
	eq("saving a blueprint wrote no world generation", [snap(), world_files(dir)], [base, gens])
	# Unsaved edits + load: a confirmation first; Esc closes only it; confirm loads without applying.
	await draft_build("C1", Vector2i(9, 9))
	ok("setup: draft dirty again (C1 at J10)", d.dirty and rows(d.items).has("C1@9,9,0"), str(rows(d.items)))
	if d.bp_list.item_count > 0:  # an empty list fails the check below without an engine index error
		d.bp_list.select(0)
		d.bp_list.item_selected.emit(0)
	ok("blueprint picked: load enabled", not d.load_btn.disabled, "")
	d.load_btn.pressed.emit()
	ok("load over unsaved edits asks first", d.ask.visible and d.ask.title.text == "载入图纸会覆盖草稿" and d.ask.ok_btn.text == "覆盖草稿并载入" and rows(d.items).size() == 9, d.ask.title.text)
	tap(KEY_ESCAPE)
	await process_frame
	ok("Esc closes the confirmation only, draft kept", not d.ask.visible and d.visible and d.dirty and rows(d.items).size() == 9, "")
	d.load_btn.pressed.emit()
	d.ask.ok_btn.pressed.emit()
	await process_frame
	ok("confirm: blueprint loaded into the draft, not applied", not d.ask.visible and rows(d.items) == rows(rd["items"]) and not d.dirty and d.bp_msg.text.begins_with("已载入图纸“S5 草稿一”（第 1 代）到草稿；未应用"), d.bp_msg.text)
	eq("loading wrote nothing to the world", [snap(), world_files(dir)], [base, gens])
	ok("loaded draft equals the saved edits", rows(Layout.normalize_intent(cat, "F01", d.items)["items"]) == rows(Layout.normalize_intent(cat, "F01", _items(edited))["items"]), "")
	# Cancel after a save keeps the blueprint; reopening starts from the current layout again.
	d.close_btn.pressed.emit()
	await process_frame
	ok("close after save: modal hidden, blueprint kept", not d.visible and bp_files(dir) == [bid + ".0000000000000001.json"], str(bp_files(dir)))
	m.layout_btn.pressed.emit()
	await frames(2)
	ok("reopen: draft = current layout (not the blueprint), list keeps it", rows(d.items) == BOOT_ROWS and not d.dirty and d.bp_list.item_count == 1 and d.bp_id == null, str(rows(d.items)))
	# A failed save keeps the draft and its unsaved mark.
	await draft_build("C1", Vector2i(9, 9))
	var files := bp_files(dir)
	d.bp.fault = {"write": true}
	d.name_edit.text = "失败图纸"
	d.save_as_btn.pressed.emit()
	ok("failed save: message says not saved, draft kept", d.bp_msg.text.begins_with("图纸未保存") and d.bp_msg.text.ends_with("草稿保留") and d.dirty and rows(d.items).has("C1@9,9,0"), d.bp_msg.text)
	# S4 store contract (§7.2): a failed write leaves its .pending as is; a pending is never a blueprint.
	eq("failed save committed no blueprint file", committed(bp_files(dir)), files)
	eq("failed save: list still one blueprint", d.bp_list.item_count, 1)
	var after_fail := bp_files(dir)
	d.bp.fault = {}
	eq("close button names the discard", d.close_btn.text, "取消并关闭（丢弃未保存的草稿）")
	# A plain cancel adds no blueprint and leaves the game alone.
	d.close_btn.pressed.emit()
	await process_frame
	ok("plain cancel: modal hidden, blueprint files unchanged", not d.visible and bp_files(dir) == after_fail, str(bp_files(dir)))
	m.layout_btn.pressed.emit()
	await frames(2)
	ok("reopen after cancel: the unsaved draft is gone", rows(d.items) == BOOT_ROWS and not d.dirty, str(rows(d.items)))
	d.close_btn.pressed.emit()
	await process_frame
	eq("D02 wrote no world generation and left the world as it was", [snap(), world_files(dir)], [base, gens])
	done.append(cur)


func _items(r: Array) -> Array:
	var out: Array = []
	for s in r:
		var k: String = s.get_slice("@", 0)
		var n: PackedStringArray = s.get_slice("@", 1).split(",")
		out.append({"kind": k, "x": int(n[0]), "y": int(n[1]), "rot": int(n[2])})
	return out


# ---------------------------------------------------------------- fit


## The modal and every draft control stay inside the window at each size and UI scale.
func fit() -> void:
	cur = "S5 fit"
	var dir := layout_save("s5-fit")
	for ws in WINDOWS:
		for pct in SCALES:
			await mount(dir, ws, pct)
			m.layout_btn.pressed.emit()
			await frames(3)
			var d = dlg()
			var win := Rect2(Vector2.ZERO, Vector2(ws))
			var bad: Array = []
			for c in [d.box, d.close_btn, d.status_box, d.dmenu, d.dview, d.side, d.info, d.remove_btn, d.bp_list, d.name_edit,
					d.load_btn, d.save_btn, d.save_as_btn, d.delete_btn, d.notice_label]:
				if not win.encloses(c.get_global_rect()):
					bad.append("%s %s" % [c.name, str(c.get_global_rect())])
			var tag := "%dx%d@%d%%" % [ws.x, ws.y, pct]
			ok("%s: modal and draft controls inside the window" % tag, bad.is_empty(), str(bad))
			var vs: Vector2 = d.dview.size
			metrics["dview_" + tag] = [int(vs.x), int(vs.y)]
			# The initial view is centred on the starting land (100 %). Where the view is narrower than that
			# land (1280x720 at 125/150 %), the clipped device anchors are recorded and must come on screen
			# through the draft pan (the MapInput host call a middle-drag uses).
			var off: Array = []
			for it in d.items:
				var r: Rect2i = d.dview.basis.cell_rect(it["x"], it["y"])
				if d.dview.hit_cell(Vector2(r.position) + Vector2(r.size) * 0.5) != Vector2i(it["x"], it["y"]):
					off.append(GridBasis.coord(it["x"], it["y"]))
			metrics["draft_offscreen_at_open_" + tag] = off
			ok("%s: draft view usable (>= 200 px)" % tag, vs.x >= 200 and vs.y >= 200, str(vs))
			if ws == WINDOWS[1] or pct == 100:
				ok("%s: every draft device on screen at open" % tag, off.is_empty(), str(off))
			var unreachable: Array = []
			for it in d.items:
				var c := Vector2i(it["x"], it["y"])
				var r: Rect2i = d.dview.basis.cell_rect(c.x, c.y)
				d.h_pan(Vector2(d.dview.map_rect().get_center()) - (Vector2(r.position) + Vector2(r.size) * 0.5))
				r = d.dview.basis.cell_rect(c.x, c.y)
				if d.dview.hit_cell(Vector2(r.position) + Vector2(r.size) * 0.5) != c:
					unreachable.append(GridBasis.coord(c.x, c.y))
			ok("%s: every draft device reachable by panning the draft view" % tag, unreachable.is_empty(), str(unreachable))
			d.close_btn.pressed.emit()
			await process_frame
	done.append(cur)
