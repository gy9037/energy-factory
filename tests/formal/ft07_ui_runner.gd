extends SceneTree
# Visible copy stays identical when wrapping uses NBSP / zero-width joiners.
const DisplayCopy = preload("res://src/formal/ui/r3_style.gd")
## FT-07 S5–S8 headless UI runner (kickoff checklist §6.2 D01–D05, E01/E02, §3.1, §7.1, §8): the layout modal
## over the real formal main scene. D01: full-window modal, independent draft, the world keeps running,
## and a save fault (t unchanged), RECOVERING, READ_ONLY (second window) and BANKRUPT reach the modal
## at once, stop editing and close apply with the next step. D02: draft drag / R / build / remove,
## initial value = current layout, load never applies, overwrite asks first, save keeps the blueprint
## after cancel, a failed save keeps the draft, a plain cancel adds no blueprint (no world change).
## D03: difference table (B / R / net incl. negative net, balance → estimate, dynamic-refund note,
## lines, risks), quoted again only on a world or draft change; apply needs Confirm of a frozen
## summary; a change before Confirm is NEEDS_RECONFIRM and the old click never applies; a double
## Confirm applies once; COINS_SHORT keeps the confirmation, nothing applies by itself, and close /
## Back / an edit end it; game and blueprint save failures are reported apart. D04: a failed game save
## leaves the transaction pending (HALTED): close warns and keeps it, editing is locked, Esc and close
## never revoke it, the retry's receipt is shown and stays through the catch-up. E01 (main view drag):
## release before 350 ms only selects; 350 ms and 6 px in either order (349 ms / 5.9 px stay a press,
## also at 125 % map zoom); pressed-cell offset; R about the fixed anchor; arrows / Tab / wheel / middle
## button mid-drag change nothing; illegal drop, right click, Esc, focus loss and a release off the map
## cancel; a hold completing off the map previews in place. E02 (keyboard): the grid cursor appears only
## with map focus (first arrow = view centre), stays on the field, the view follows it to both corners;
## Enter on any cell of a machine selects it; M / arrows / R / Enter (cursor rides) and Esc (cursor
## restored); a mouse press hides it; Tab / Shift-Tab only move focus and stay inside the layout modal
## and a confirm (whose arrows never reach the map). D05 (fit): 1280x720 /
## 1920x1080 x UI 100/125/150 % x map zoom 75/100/125/150 (all 24 combinations, none sampled) with the
## longest texts (risks, apply confirmation, HALTED with a pending transaction). S8 (§6.2 成功新轮): after
## an applied move and a saved blueprint, the end-of-round confirm lists what is kept (blueprints too);
## the new round keeps the blueprint files and L and says so; the reopened modal starts from the new
## round's layout with no old receipt or confirmation, lists the blueprint, and loading it applies nothing.
## Run: HOME=/tmp/godot-home Godot --headless --path <worktree> --script tests/formal/ft07_ui_runner.gd \
##        ++ --scratch=<abs dir outside default user dirs> --out=<abs json path>
## Writes only below --scratch (verification dirs) and to --out. Exit code 0 only if every check
## passed. The 350 ms hold uses an injected clock; session clocks are pinned. Synthetic events are not
## real mouse input (R-18).

const Catalog = preload("res://src/formal/content/catalog.gd")
const World = preload("res://src/formal/model/world.gd")
const Layout = preload("res://src/formal/model/layout.gd")
const Dec = preload("res://src/formal/model/dec.gd")
const WorldStore = preload("res://src/formal/save/world_store.gd")
const GridBasis = preload("res://src/formal/ui/grid_basis.gd")
const FormalMain = preload("res://src/formal/formal_main.gd")
const MakeSave = preload("res://tests/formal/ft03_make_save.gd")
const RealSession = preload("res://src/formal/session/session.gd")
const RecordingSession = preload("res://tests/formal/ft07_recording_session.gd")
const NAV_PAGES := ["region", "operations", "research", "devices"]
const NAV_KEYS := [KEY_M, KEY_R, KEY_ESCAPE, KEY_ENTER, KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]

const WINDOWS := [Vector2i(1280, 720), Vector2i(1920, 1080)]
const SCALES := [100, 125, 150]
## The bootstrap layout as a normalised draft (sorted by kind), slot i = virtual id i + 1.
const BOOT_ROWS := ["C1@3,2,0", "G1@2,2,0", "N1@4,2,0", "N2@6,2,0", "N3@7,2,0", "N4@4,5,0", "R1@7,5,0", "U1@6,5,0"]
## Apply closed outside READY: the reason shown must name the next step (D04).
const NEXT := {"HALTED": "保存故障中，请先重试保存", "RECOVERING": "正在补算，完成后可以应用",
	"READ_ONLY": "只读，关闭视图后可在主界面接管", "BANKRUPT": "已破产，关闭视图后可确认开始新一轮",
	"HALTED pending": "交易待重试保存"}
## Three new G1 (3 x 360 C) cost more than the layout save's balance.
const G_CELLS := [Vector2i(2, 6), Vector2i(3, 6), Vector2i(5, 6)]
const NOTE_DYN := "退款按执行时寿命结算；当前预览，实际经营继续"
## Real ids in the layout save.
const ID_C1 := 2
const ID_R1 := 8
const ZOOM_PCTS := [75, 100, 125, 150]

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
var job := "all"  # --job=legacy | e02; C1 uses --check-only, never either runtime job
var nav_events: Array = []
var nav_baselines: Array = []
var observer_runs: Array = []
var request_calibrations: Array = []
var nav_case := ""
var nav_event_serial := 0
var nav_writer = null
var observer_mounts: Array = []  # weak live references; never written to JSON


func _initialize() -> void:
	var out := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--scratch="):
			scratch = a.substr(10).simplify_path()
		elif a.begins_with("--out="):
			out = a.substr(6)
		elif a.begins_with("--job="):
			job = a.substr(6)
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
	if not ok("known runtime job", job in ["all", "legacy", "e02"], job): _finish(out, t0); return
	var expected: Array = []
	if job in ["all", "legacy"]:
		await d01()
		await d01_readonly()
		await d01_bankrupt()
		await d02()
		await d03()
		await d03_coins()
		await d04()
		await e01()
		await e02()
		await s8_new_round()
		await fit()
		expected.append_array(["D01", "D01 READ_ONLY", "D01 BANKRUPT", "D02", "D03", "D03 COINS_SHORT", "D04", "E01", "E02", "S8 NEW ROUND", "D05 fit"])
	if job in ["all", "e02"]:
		await e02_calibrations()
		await e02_navigation()
		await e02_nav_matrix()
		await e02_guards()
		expected.append_array(["E02 calibration", "E02 K", "E02 NAV-05", "E02 GUARD"])
	await unmount()
	if nav_writer != null: nav_writer.shutdown(); nav_writer = null
	# A script error aborts its phase without a failed check; every phase must reach its end.
	cur = "runner"
	eq("every phase ran to its end", done, expected)
	_finish(out, t0)


func _finish(out: String, t0: int) -> void:
	# Include unfinished/live mounts as well as the ones normally archived by unmount().
	for entry in observer_mounts:
		if entry["archived"]: continue
		var owner_ = entry["owner"].get_ref()
		if owner_ != null: _archive_observer_mount(owner_)
	var gate := _observer_final_gate()
	cur = "observer final gate"
	ok("all mounts bound, complete and healthy",gate["ok"],gate)
	var fails := 0
	for r in results:
		if not r["ok"]:
			fails += 1
			print("FAIL ", r["id"], " ", r["name"], " :: ", r["detail"])
	var summary := {"runner": "tests/formal/ft07_ui_runner.gd", "checks": results.size(), "failures": fails,
		"elapsed_ms": Time.get_ticks_msec() - t0, "engine": Engine.get_version_info()["string"],
		"input": "synthetic InputEvent via SubViewport.push_input; injected clock for the 350 ms hold; pinned session clocks (not real mouse, R-18)",
		"metrics": metrics, "results": results, "observer_final_gate":gate}
	if out != "":
		for pair in [["nav-key-events.json",nav_events], ["nav-request-baselines.json",nav_baselines], ["request-calibrations.json",request_calibrations], ["observer-runs.json",observer_runs]]:
			var data_file := FileAccess.open(out.get_base_dir().path_join(pair[0]),FileAccess.WRITE)
			data_file.store_string(JSON.stringify(pair[1]," ",false)); data_file.close()
		var trace_file := FileAccess.open(out.get_base_dir().path_join("request-trace.jsonl"),FileAccess.WRITE)
		for run in observer_runs:
			for row in run["trace"]: trace_file.store_line(JSON.stringify({"mount":run["mount"],"record":row},"",false))
		trace_file.close()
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
func mount(dir: String, wsize: Vector2i, pct: int, recording: bool = true, theme_: String = "") -> void:
	await unmount()
	sv = SubViewport.new()
	sv.size = wsize
	root.add_child(sv)
	m = _add_main(sv, recording)
	var boot_args := PackedStringArray(["--verification-dir=" + dir, "--ui-scale=%d" % pct])
	if theme_!="": boot_args.append("--theme="+theme_)
	m.boot(boot_args)
	await frames(3)


## A formal main scene under v (its MapInput exists after _ready), on the injected clocks.
func _add_main(v: SubViewport, recording: bool = true):
	var fm = FormalMain.new()
	fm.autostart = false
	_register_observer_mount(fm,recording)
	if recording: fm.session_factory = func(): return RecordingSession.new()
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
		_archive_observer_mount(m)
		root.remove_child(sv)  # FormalMain._exit_tree releases the writer lock
		sv.free()
		sv = null
		m = null
	await process_frame


func _register_observer_mount(owner_, required: bool) -> void:
	owner_.set_meta("observer_mount",observer_mounts.size())
	observer_mounts.append({"owner":weakref(owner_),"required":required,"archived":false})


func _archive_observer_mount(owner_) -> void:
	var index: int=owner_.get_meta("observer_mount",-1)
	if index<0 or index>=observer_mounts.size(): return
	var entry: Dictionary=observer_mounts[index]
	if entry["archived"]: return
	var s=owner_.session
	var script_ = s.get_script() if s!=null else null
	var bound: bool=script_==RecordingSession
	var base_bound: bool=bound and script_.get_base_script()==RealSession
	var health: Dictionary=s.observer_health() if bound else {"ok":not entry["required"] and script_==RealSession,"errors":[] if not entry["required"] and script_==RealSession else ["required observer not bound"]}
	observer_runs.append({"mount":index,"case":nav_case,"required":entry["required"],"bound":bound,
		"base_bound":base_bound,"explicit_default":not entry["required"] and script_==RealSession,
		"observer_sha256":FileAccess.get_sha256("res://tests/formal/ft07_recording_session.gd") if bound else null,
		"session_sha256":FileAccess.get_sha256("res://src/formal/session/session.gd"),
		"health":health,"trace":s.request_trace.duplicate(true) if bound else []})
	entry["archived"]=true


func _observer_final_gate() -> Dictionary:
	var failures: Array=[]
	var required := 0
	for entry in observer_mounts:
		if entry["required"]: required+=1
		if not entry["archived"]: failures.append("registered mount missing final health/trace")
	for run in observer_runs:
		if not run["health"].get("ok",false): failures.append("mount %d health=false" % run["mount"])
		if run["required"] and not (run["bound"] and run["base_bound"]): failures.append("mount %d observer/base unbound" % run["mount"])
		if not run["required"] and not run["explicit_default"]: failures.append("unapproved default/observer exemption")
	if required==0: failures.append("no required observer mount")
	if observer_runs.size()!=observer_mounts.size(): failures.append("mount/trace archive coverage mismatch")
	return {"ok":failures.is_empty(),"required_mounts":required,"registered":observer_mounts.size(),"archived":observer_runs.size(),"failures":failures}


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


## The game itself without the generation number (FT-06 K4e: a blueprint save adds a TUT-07 record generation).
func game() -> String:
	return JSON.stringify([m.session.world["t"], m.session.world["devices"], m.session.world["coins_uC"]])


func coins_C() -> int:
	return Dec.coins_floor_C(World.coins_uC(m.session.world))


func log_size() -> int:
	return m.session.world["layout_txn_log"].size()


func log_entry(n: String) -> Dictionary:
	for e in m.session.world["layout_txn_log"]:
		if e["nonce"] == n:
			return e
	return {}


## The current layout of F01 in the world, normalised like a draft.
func world_rows() -> Array:
	var raw: Array = []
	for x in m.session.world["devices"]:
		if x["field"] == "F01":
			raw.append({"kind": x["kind"], "x": x["x"], "y": x["y"], "rot": x["rot"]})
	return rows(Layout.normalize_intent(cat, "F01", raw)["items"])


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
	ok("%s: apply closed, the reason names the next step" % tag, d.apply_btn.disabled and DisplayCopy.plain(d.totals.text).contains("不能应用：" + NEXT[tag]), d.totals.text)
	var issued: Array = m.session.layout_issued.keys()
	d._on_apply()
	ok("%s: the apply entry opens no confirmation and issues nothing" % tag, not d.ask.visible and m.session.layout_issued.keys() == issued, "")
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
	ok("title says draft preview, not applied", d.title.text.contains("草稿") and d.subtitle.text.contains("未应用"), d.title.text + " / " + d.subtitle.text)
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
	_archive_observer_mount(m)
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
	ok("BANKRUPT: status says the saved blueprints are kept by the new round (S8)", d.status_label.text.contains("关闭视图后可确认开始新一轮（已存图纸保留）"), d.status_label.text)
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
	var base_game := game()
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
	ok("drag moves G1 in the draft only", rows(d.items).has("G1@2,6,0") and not rows(d.items).has("G1@2,2,0") and d.dirty and d.notice.begins_with("草稿：已移动 风力发电机"), str(rows(d.items)))
	ok("draft view shows G1 at C7, real map still at C3", d.dview.occ_at(Vector2i(2, 6)) == 2 and d.dview.occ_at(Vector2i(2, 2)) == 0 and m.view.occ_at(Vector2i(2, 2)) == 1, "")
	eq("world untouched by the draft move", snap(), base)
	eq("close button now discards the unsaved draft", d.close_btn.text, "取消并关闭（丢弃未保存的草稿）")
	# Illegal drop onto N1: back to the original slot with a reason.
	var before: Array = rows(d.items)
	await draft_drag(Vector2i(3, 2), Vector2i(4, 2))
	ok("illegal drop (onto N1): draft unchanged, reason shown", rows(d.items) == before and dst() == "IDLE" and d.notice.begins_with("草稿：未移动，留在原位"), d.notice)
	# R during the move rotates; release in place commits the rotation.
	p = dcpt(Vector2i(3, 2))
	press(p)
	now_ms += 400
	drag(p + Vector2(8, 0))
	tap(KEY_R)
	ok("R rotates the draft move preview", d.dinput.rot == 1 and d.preview.get("rot") == 1, str(d.preview))
	release(p + Vector2(8, 0))
	await process_frame
	ok("R then release: C1 rotated in the draft", rows(d.items).has("C1@3,2,1"), str(rows(d.items)))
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
	ok("Delete removes it from the draft", rows(d.items).size() == 8 and not rows(d.items).has("C1@9,9,0") and d.sel == 0 and d.notice.begins_with("草稿：已移除 散热风扇"), str(rows(d.items)))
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
	# FT-06 K4e (contract v0.2.1 §5.2 图纸来源桥): the save also commits one TUT-07 record generation; the
	# game itself is unchanged. Later checks are against the world after that record.
	eq("saving a blueprint changed no game state and wrote one TUT-07 record generation",
		[game(), world_files(dir).size(), m.session.world["tutorial"]["facts"]["layout_flow"][0]["stage"]], [base_game, gens.size() + 1, "saved"])
	base = snap()
	gens = world_files(dir)
	# Unsaved edits + load: a confirmation first; Esc closes only it; confirm loads without applying.
	await draft_build("C1", Vector2i(9, 9))
	ok("setup: draft dirty again (C1 at J10)", d.dirty and rows(d.items).has("C1@9,9,0"), str(rows(d.items)))
	if d.bp_list.item_count > 0:  # an empty list fails the check below without an engine index error
		d.bp_list.select(0)
		d.bp_list.item_selected.emit(0)
	ok("blueprint picked: load enabled", not d.load_btn.disabled, "")
	d.load_btn.pressed.emit()
	ok("load over unsaved edits asks first", d.ask.visible and d.ask.title.text == "载入图纸到草稿" and d.ask.ok_btn.text == "覆盖草稿并载入" and rows(d.items).size() == 9, d.ask.title.text)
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


# ---------------------------------------------------------------- D03


## Difference table, frozen confirmation, NEEDS_RECONFIRM, double Confirm.
func d03() -> void:
	cur = "D03"
	var dir := layout_save("s6-d03")
	await mount(dir, WINDOWS[0], 100)
	if not ok("layout save ready", m.session.state == "ready", m.session.message):
		return
	var d = dlg()
	m.layout_btn.pressed.emit()
	await frames(2)
	ok("clean draft: table all keep, apply closed with the reason", d.apply_btn.disabled and DisplayCopy.plain(d.diff.text).begins_with("合计：出售 0 · 移动 0 · 购买 0 · 保留 8")
		and DisplayCopy.plain(d.totals.text).contains("不能应用：草稿与当前布局相同，无需应用"), d.totals.text + " | " + d.diff.text.get_slice("\n", 0))
	ok("totals: B / R / net, balance -> estimate and the dynamic-refund note", DisplayCopy.plain(d.totals.text).begins_with("采购支出 0 金币 · 出售回收 0 金币\n净支出 0 金币\n余额 980 金币 → 预计 980 金币\n" + NOTE_DYN), d.totals.text)
	ok("no apply message yet: its line is hidden (no empty line in the fixed column)", d.apply_msg.text == "" and not d.apply_msg.visible, str(d.apply_msg.visible))
	# Quoted again only on a world or draft change, never per refresh or frame.
	var q0: int = d.quotes_made
	for k in 3:
		d.refresh_status()
		await process_frame
	eq("refreshes and frames without a change make no new quote", d.quotes_made, q0)
	await tick_once()
	eq("one online tick (a new published world) makes exactly one new quote", d.quotes_made, q0 + 1)
	await click(dcpt(Vector2i(7, 5)))
	eq("click selects draft R1 (slot 7); selecting makes no quote", [d.sel, d.quotes_made], [7, q0 + 1])
	tap(KEY_DELETE)
	await process_frame
	eq("a draft edit makes exactly one new quote", d.quotes_made, q0 + 2)
	var q: Dictionary = d.quote
	var refund: int = q.get("refund_C", 0)
	var have := coins_C()
	ok("selling R1: R > 0, B = 0, negative net", q["ok"] and q["buy_C"] == 0 and refund > 0 and q["net_C"] == -refund, str([q.get("buy_C"), refund, q.get("net_C")]))
	metrics["d03_refund_R1_C"] = refund
	ok("totals: negative net as net income, balance -> estimate, the note", DisplayCopy.plain(d.totals.text).begins_with("采购支出 0 金币 · 出售回收 %d 金币\n净收入 %d 金币\n余额 %d 金币 → 预计 %d 金币\n%s"
		% [refund, refund, have, have + refund, NOTE_DYN]), d.totals.text)
	ok("table: counts, the sell line (real id, anchor, refund) and the research-stop risk", DisplayCopy.plain(d.diff.text).begins_with("合计：出售 1 · 移动 0 · 购买 0 · 保留 7")
		and DisplayCopy.plain(d.diff.text).contains("出售 · 设备编号 8 · 研究室 · 等级 ") and DisplayCopy.plain(d.diff.text).contains("位置 H6 · 朝向 0° · 出售回收 %d 金币" % refund) and DisplayCopy.plain(d.diff.text).contains("风险：科研停止：研究设备 设备编号 8 全部移除"), d.diff.text)
	ok("apply open for a real change in READY", not d.apply_btn.disabled and d.apply_btn.text == "检查并应用…" and not DisplayCopy.plain(d.totals.text).contains("不能应用"), d.totals.text)
	# Step 1 freezes the summary; nothing is issued before Confirm.
	d.apply_btn.pressed.emit()
	ok("apply opens the confirmation; nothing issued yet", d.ask.visible and d.ask.title.text == "布局报价 · 二次确认（场地 F01）" and d.ask.ok_btn.text == "确认应用"
		and m.session.layout_issued.is_empty(), d.ask.title.text)
	var summary: String = d.ask.info.text
	ok("the summary: frozen-snapshot label, confirm-first line, money lines, settlement note, counts, sell line and risk", summary.begins_with("本次报价（打开确认时冻结；实际经营继续）：\n本次确认保留打开时的报价；确认前会重新核对，变化需要重新确认，不会自动应用。")
		and summary.contains("净收入 %d 金币" % refund) and summary.contains("退款按执行时寿命结算；出售储能时丢弃执行时实际库存。") and summary.contains("本次报价计划：保留 7 · 新增 0 · 出售 1")
		and summary.contains("报价时余额 ") and summary.contains("→ 应用后预计余额 ")
		and summary.contains("出售 · 设备编号 8 · 研究室") and summary.contains("风险：科研停止"), summary)
	# R9b (A2-P2-03): the background card reads the same (latest) quote as the confirmation — not one refresh behind.
	var est_line: String = Array(summary.split("\n")).filter(func(l): return l.begins_with("报价时余额"))[0]
	eq("A2-P2-03 background card = the same quote (title, 计划保留, sell row, 应用后预计余额)",
		[d.buy_title.text, d.buy_rows["counts"]["value"].text, est_line.ends_with(d.buy_rows["balance"]["value"].text + " 金币")],
		["草稿最新预览 · 未应用", "保留 7 · 新增 0 · 出售 1", true])
	var qk_shown: String = d._shown.get("quote_key", "")
	await tick_once()
	ok("a tick leaves the open summary as it was (frozen)", d.ask.visible and d.ask.info.text == summary, "")
	# The world changes while the confirmation is open: C1 #2 moves from D3 to J10 (a real command).
	var mv: Dictionary = m.session.submit("move", [ID_C1, 3, 2, 0, 9, 9, 0])
	await process_frame
	ok("setup: C1 #2 moved in the world while the confirmation is open", mv["ok"] and World.device(m.session.world, ID_C1).get("x") == 9, str(mv["reasons"]))
	ok("the table behind is quoted again with a new key; the summary is not", d.quote.get("quote_key", "") != qk_shown and d.ask.visible and d.ask.info.text == summary, "")
	var after_move := snap()
	d.ask.ok_btn.pressed.emit()
	await process_frame
	ok("Confirm of the old summary: NEEDS_RECONFIRM, nothing applied or issued", not d.ask.visible and log_size() == 0 and snap() == after_move
		and m.session.layout_issued.is_empty() and m.session.state == "ready", "log=%d" % log_size())
	ok("the reason is shown with what changed, above the table", d.apply_msg.text.begins_with("布局、价格或风险已变化，未执行；请查看新报价后重新确认")
		and DisplayCopy.plain(d.diff.text).begins_with("与你确认的报价相比：") and DisplayCopy.plain(d.diff.text).contains("现在：移动 · 设备编号 2 · 散热风扇") and DisplayCopy.plain(d.diff.text).contains("原来：保留 · 设备编号 2 · 散热风扇"), d.apply_msg.text + " | " + d.diff.text)
	ok("R1 still in the world; the draft is kept for a new confirmation", World.device(m.session.world, ID_R1).get("kind", "") == "R1" and d.dirty
		and not rows(d.items).has("R1@7,5,0") and not d.apply_btn.disabled, "")
	# A new confirmation carries the new key; a double Confirm applies once.
	d.apply_btn.pressed.emit()
	var qk2: String = d._shown.get("quote_key", "")
	ok("new confirmation carries the new key and lists the move back", d.ask.visible and qk2 == d.quote.get("quote_key", "") and qk2 != qk_shown
		and d.ask.info.text.contains("移动 · 设备编号 2 · 散热风扇") and d.ask.info.text.contains("J10 · 朝向 0° → D3 · 朝向 0°"), d.ask.info.text)
	d.ask.ok_btn.pressed.emit()
	d.ask.ok_btn.pressed.emit()
	await process_frame
	eq("double Confirm: applied once (one log entry)", log_size(), 1)
	var e: Dictionary = m.session.world["layout_txn_log"][0] if log_size() > 0 else {"t": -1, "quote_key": ""}
	ok("applied the confirmed key: R1 #8 sold, C1 #2 back at D3, saved", e["quote_key"] == qk2 and World.device(m.session.world, ID_R1).is_empty()
		and World.device(m.session.world, ID_C1).get("x") == 3 and m.session.state == "ready" and m.session.message.begins_with("布局已应用，已保存"), m.session.message)
	ok("apply message with the generation; the receipt above the table", d.apply_msg.text == "已应用到游戏并保存（第 %d 代）；回执见差额表上方" % m.session.last_saved_seq
		and DisplayCopy.plain(d.diff.text).begins_with("回执（t=%d，场地 F01）：出售 #8；移动 #2；净收入 %d 金币" % [e["t"], refund]), d.apply_msg.text + " | " + d.diff.text)
	ok("draft re-initialised to the new layout, nothing left to apply", rows(d.items) == world_rows() and not d.dirty and d.apply_btn.disabled
		and DisplayCopy.plain(d.totals.text).contains("无需应用") and d.notice.begins_with("布局已应用到游戏"), str(rows(d.items)))
	eq("no confirmation left issued", m.session.layout_issued.size(), 0)
	d.close_btn.pressed.emit()
	await process_frame
	ok("close: modal hidden, the receipt stays in the world log", not d.visible and log_size() == 1, "")
	done.append(cur)


## Apply + Confirm of a draft the balance cannot pay: COINS_SHORT keeps the confirmation; its nonce.
func short_confirm(d) -> String:
	d.apply_btn.pressed.emit()
	d.ask.ok_btn.pressed.emit()
	await process_frame
	return d.held.get("nonce", "")


func d03_coins() -> void:
	cur = "D03 COINS_SHORT"
	var dir := layout_save("s6-coins")
	await mount(dir, WINDOWS[0], 100)
	if not ok("layout save ready", m.session.state == "ready", m.session.message):
		return
	var d = dlg()
	m.layout_btn.pressed.emit()
	await frames(2)
	for c in G_CELLS:
		await draft_build("G1", c)
	var have := coins_C()
	var short: int = 3 * 360 - have
	ok("setup: three new G1 in the draft cost more than the balance", rows(d.items).size() == 11 and short > 0 and d.quote["funding"].get("short_C") == short, str(d.quote.get("funding")))
	ok("totals: B, positive net, the shortfall; apply stays open", DisplayCopy.plain(d.totals.text).begins_with("采购支出 1080 金币 · 出售回收 0 金币\n净支出 1080 金币\n余额 %d 金币：金币不足，还差 %d 金币\n%s" % [have, short, NOTE_DYN])
		and not d.apply_btn.disabled, d.totals.text)
	d.apply_btn.pressed.emit()
	ok("the confirmation says it will not execute, will be kept and never runs by itself", d.ask.visible
		and d.ask.info.text.contains("当前金币不足，还差 %d 金币：确认后不会执行，这次确认会保留；收入到账后可再次确认，不会自动执行。" % short), d.ask.info.text)
	d.ask.ok_btn.pressed.emit()
	await process_frame
	var n1: String = d.held.get("nonce", "")
	ok("Confirm: COINS_SHORT, nothing applied, the confirmation kept (I)", log_size() == 0 and n1 != "" and m.session.layout_issued.keys() == [n1]
		and d.apply_btn.text == "再次确认应用…" and not d.apply_btn.disabled, d.apply_btn.text)
	eq("message: not executed, kept, runs only on a re-confirmation", d.apply_msg.text, "未执行：金币不足，还差 %d 金币。已保留这次确认：收入到账后点“再次确认应用…”执行；不会自动执行" % short)
	# Back from the re-confirmation ends the kept confirmation.
	d.apply_btn.pressed.emit()
	ok("re-confirmation opens", d.ask.visible, "")
	d.ask.cancel_btn.pressed.emit()
	await process_frame
	ok("Back: the kept confirmation is cancelled (I empty)", d.held.is_empty() and m.session.layout_issued.is_empty() and d.apply_btn.text == "检查并应用…", "")
	eq("Back: message", d.apply_msg.text, "已返回，未执行；保留的确认已取消")
	# Esc on the re-confirmation likewise; the modal stays.
	var n2: String = await short_confirm(d)
	d.apply_btn.pressed.emit()
	tap(KEY_ESCAPE)
	await process_frame
	ok("Esc on the re-confirmation: only it closes, the kept confirmation is cancelled", n2 != "" and n2 != n1 and not d.ask.visible and d.visible
		and d.held.is_empty() and m.session.layout_issued.is_empty(), d.apply_msg.text)
	# A draft edit ends it.
	var n3: String = await short_confirm(d)
	await draft_build("C1", Vector2i(9, 9))
	ok("a draft edit cancels the kept confirmation", n3 != "" and d.held.is_empty() and m.session.layout_issued.is_empty() and rows(d.items).has("C1@9,9,0"), "")
	eq("edit: message", d.apply_msg.text, "草稿已修改：保留的确认已取消")
	await click(dcpt(Vector2i(9, 9)))
	tap(KEY_DELETE)
	await process_frame
	# Closing the view ends it.
	var n4: String = await short_confirm(d)
	d.close_btn.pressed.emit()
	await process_frame
	ok("close cancels the kept confirmation", n4 != "" and not d.visible and d.held.is_empty() and m.session.layout_issued.is_empty(), "")
	# Kept, re-confirmed while short (same nonce), then income arrives: nothing runs by itself.
	m.layout_btn.pressed.emit()
	await frames(2)
	for c in G_CELLS:
		await draft_build("G1", c)
	var n5: String = await short_confirm(d)
	d.apply_btn.pressed.emit()
	d.ask.ok_btn.pressed.emit()
	await process_frame
	ok("re-confirmation while still short: the same confirmation is used and kept, no second nonce", n5 != "" and d.held.get("nonce", "") == n5
		and m.session.layout_issued.keys() == [n5] and log_size() == 0, str(m.session.layout_issued.keys()))
	var ticks := 0
	var ran := false
	while ticks < 200 and not d.quote["funding"]["ok"]:
		await tick_once()
		ticks += 1
		ran = ran or log_size() != 0 or d.held.get("nonce", "") != n5
	metrics["coins_short_ticks_to_funded"] = ticks
	for k in 10:
		await tick_once()
		ran = ran or log_size() != 0 or d.held.get("nonce", "") != n5
	ok("online income covers the shortfall (%d ticks)" % ticks, d.quote["funding"]["ok"] and m.session.state == "ready", str(d.quote["funding"]))
	ok("funds arrived and 10 more ticks ran: nothing applied by itself, the confirmation still kept", not ran and log_size() == 0
		and m.session.layout_issued.keys() == [n5] and d.apply_btn.text == "再次确认应用…", "")
	ok("totals now show balance -> estimate", DisplayCopy.plain(d.totals.text).contains("余额 %d 金币 → 预计 %d 金币" % [coins_C(), coins_C() - 1080]), d.totals.text)
	d.apply_btn.pressed.emit()
	ok("the re-confirmation summary has the estimate and no shortfall warning", d.ask.visible and d.ask.info.text.contains("→ 应用后预计余额") and not d.ask.info.text.contains("金币不足"), d.ask.info.text)
	d.ask.ok_btn.pressed.emit()
	await process_frame
	ok("explicit re-confirmation applies with the kept confirmation's nonce", log_size() == 1 and not log_entry(n5).is_empty() and d.held.is_empty()
		and m.session.layout_issued.is_empty(), "log=%d" % log_size())
	ok("three G1 built; the receipt is shown", DisplayCopy.plain(d.diff.text).begins_with("回执（t=") and DisplayCopy.plain(d.diff.text).contains("新建 #9、#10、#11") and d.apply_btn.text == "检查并应用…", d.diff.text.get_slice("\n", 0))
	d.close_btn.pressed.emit()
	await process_frame
	done.append(cur)


# ---------------------------------------------------------------- D04


## A failed game save leaves the layout transaction pending (HALTED) until a retry commits it.
func d04() -> void:
	cur = "D04"
	var dir := layout_save("s6-d04")
	await mount(dir, WINDOWS[0], 100)
	if not ok("layout save ready", m.session.state == "ready", m.session.message):
		return
	var d = dlg()
	m.layout_btn.pressed.emit()
	await frames(2)
	await click(dcpt(Vector2i(7, 5)))
	tap(KEY_DELETE)
	await process_frame
	ok("setup: R1 removed in the draft, apply open", not rows(d.items).has("R1@7,5,0") and not d.apply_btn.disabled, str(rows(d.items)))
	# A blueprint save failure is reported in the blueprint area only; the game is not affected.
	d.bp.fault = {"write": true}
	d.name_edit.text = "D04 图纸"
	d.save_as_btn.pressed.emit()
	ok("blueprint save failure: blueprint message only, game running, apply still open", d.bp_msg.text.begins_with("图纸未保存") and d.bp_msg.text.ends_with("草稿保留")
		and d.apply_msg.text == "" and m.session.state == "ready" and d.status_label.text.begins_with("游戏照常经营") and not d.apply_btn.disabled, d.bp_msg.text)
	d.bp.fault = {}
	var bp_text: String = d.bp_msg.text
	var base := snap()
	var gens := world_files(dir)
	m.session.store.fault = {"write": true}
	d.apply_btn.pressed.emit()
	d.ask.ok_btn.pressed.emit()
	await process_frame
	var n: String = m.session.layout_pending.get("nonce", "")
	ok("game save failure on apply: HALTED with the transaction pending", m.session.state == "halted" and n != "" and d.pending_nonce == n, m.session.state)
	ok("the game failure is reported in the apply area; the blueprint message is untouched", d.apply_msg.text == "游戏未保存：布局交易未应用；重试保存会保存本次交易，关闭视图不会撤销它"
		and d.feedback.is_visible_in_tree() and d.feedback.text != "" and d.bp_msg.text == bp_text, d.apply_msg.text)  # R9b: the bottom feedback line (full text in 查看完整原因)
	# The failed write may leave a world-N.json.pending residue (store behaviour); no generation is committed.
	var committed := world_files(dir).filter(func(f): return not f.ends_with(".pending"))
	metrics["d04_world_files_after_failed_save"] = world_files(dir)
	eq("nothing committed: world, committed generations and log as before", [snap(), committed, log_size()], [base, gens, 0])
	ok("status: not applied, the store's reason, the retry saves this transaction, closing keeps it", d.status_label.text.begins_with("未应用：保存失败；重试将保存本次交易。")
		and d.status_label.text.contains(m.session.message) and m.session.message.contains("写入失败")
		and d.status_label.text.contains("关闭视图（待保存交易仍保留，不会撤销）"), d.status_label.text)
	ok("close button warns the transaction stays; retry shown", d.close_btn.text == "关闭视图（待保存交易仍保留）" and d.retry_btn.visible, d.close_btn.text)
	await locked_checks("HALTED pending", dir)
	eq("Esc and the locked paths kept the pending transaction", m.session.layout_pending.get("nonce", ""), n)
	eq("the Session refuses to cancel it", m.session.layout_drop_nonce(n)["reasons"].map(func(x): return x["code"]), ["PENDING_TXN"])
	d.close_btn.pressed.emit()
	await process_frame
	ok("close the view: modal hidden, the transaction still pending", not d.visible and m.session.layout_pending.get("nonce", "") == n and m.session.state == "halted", "")
	m.layout_btn.pressed.emit()
	await frames(2)
	ok("reopen: says the transaction waits for a retry, editing and apply locked", d.visible and d.apply_msg.text == "游戏未保存：上次的布局交易等待重试保存；关闭视图不会撤销它"
		and d.apply_btn.disabled and DisplayCopy.plain(d.totals.text).contains("不能应用：" + NEXT["HALTED pending"]) and d.close_btn.text == "关闭视图（待保存交易仍保留）"
		and d.dmenu.button("C1").disabled, d.apply_msg.text)
	d.retry_btn.pressed.emit()
	await process_frame
	ok("retry while the fault persists: still HALTED and pending, nothing committed", m.session.state == "halted" and m.session.layout_pending.get("nonce", "") == n
		and log_size() == 0 and d.pending_nonce == n, m.session.state)
	# The fault clears; the retry commits the transaction and a catch-up follows.
	m.session.store.fault = {}
	m.session.budget_us = 0
	wall_ms = int(m.session.world["wall_consumed_ms"]) + 200000
	d.retry_btn.pressed.emit()
	await process_frame
	var e := log_entry(n)
	ok("retry commits the pending transaction (its nonce in the log, R1 sold)", not e.is_empty() and m.session.layout_pending.is_empty()
		and World.device(m.session.world, ID_R1).is_empty(), str(m.session.layout_pending.keys()))
	eq("a catch-up runs after the retry", m.session.state, "recovering")
	var receipt := "回执（t=%d，场地 F01）：出售 #8" % e.get("t", -1)
	ok("the receipt is shown during the catch-up", d.apply_msg.text == "重试成功：布局交易已应用并保存；回执见差额表上方" and DisplayCopy.plain(d.diff.text).begins_with(receipt), d.apply_msg.text + " | " + d.diff.text.get_slice("\n", 0))
	ok("draft re-initialised to the new layout", rows(d.items) == world_rows() and not rows(d.items).has("R1@7,5,0") and not d.dirty and d.pending_nonce == "", str(rows(d.items)))
	m.session.budget_us = 1000000
	for k in 60:
		if m.session.state != "recovering":
			break
		await process_frame
	ok("after the catch-up: READY, the receipt still shown, nothing pending", m.session.state == "ready" and d.visible
		and d.apply_msg.text == "重试成功：布局交易已应用并保存；回执见差额表上方" and DisplayCopy.plain(d.diff.text).begins_with(receipt) and d.close_btn.text == "关闭", "%s | %s" % [m.session.state, d.apply_msg.text])
	eq("one transaction in the log", log_size(), 1)
	if m.recovery_results.visible:
		tap(KEY_ESCAPE)
		await process_frame
	d.close_btn.pressed.emit()
	await process_frame
	done.append(cur)


# ---------------------------------------------------------------- E01 drag hardening (main view)


func dev_at(id: int) -> Vector2i:
	var d: Dictionary = World.device(m.session.world, id)
	return Vector2i(d["x"], d["y"])


func ist() -> String:
	return m.input.state_name()


## A point on the column header strip above map column x (off the map: hit_cell is NONE there).
func hdr_pt(x: int) -> Vector2:
	return Vector2(cpt(Vector2i(x, 3)).x, m.view.get_global_rect().position.y + m.view.hdr_h * 0.5)


func wheel_at(p: Vector2, dir: int, mask: int) -> void:
	var b := MOUSE_BUTTON_WHEEL_UP if dir > 0 else MOUSE_BUTTON_WHEEL_DOWN
	btn(p, b, true, mask)
	btn(p, b, false, mask)


## Press cell c of a device and hold 400 ms with a 10 px move: the move preview.
func grab(c: Vector2i) -> void:
	var p := cpt(c)
	press(p)
	now_ms += 400
	drag(p + Vector2(10, 0))
	await process_frame


## Layout preset: G1-FOOTPRINT-1X1 — G1 (#1) is the single cell C3 (2,2); N1 (#3, square4) covers
## E3..F4 = cells (4,2)..(5,3), so presses on its lower-left cell (4,3) keep the pressed-cell offset case.
func e01() -> void:
	cur = "E01"
	await mount(layout_save("e01"), Vector2i(1280, 720), 100)
	var s0 := snap()
	var p := cpt(Vector2i(4, 3))
	eq("G1 #1 at C3 before any drag", dev_at(1), Vector2i(2, 2))
	# Released before 350 ms: selection only, however far it moved.
	press(p)
	eq("press on a device: PRESS_DEVICE", ist(), "PRESS_DEVICE")
	drag(p + Vector2(40, 0))
	now_ms += 349
	await frames(2)
	eq("40 px + 349 ms: still a press", ist(), "PRESS_DEVICE")
	release(p + Vector2(40, 0))
	await process_frame
	ok("released before 350 ms: selection only", ist() == "IDLE" and m.selected == 3 and snap() == s0, "%s sel=%d" % [ist(), m.selected])
	# Move first, then hold still until 350 ms (the per-frame tick enters the preview).
	press(p)
	drag(p + Vector2(6, 0))
	now_ms += 349
	await frames(2)
	eq("6 px then 349 ms: still a press", ist(), "PRESS_DEVICE")
	now_ms += 1
	await frames(2)
	eq("6 px then 350 ms held still: preview (move first)", ist(), "MOVE_PREVIEW")
	tap(KEY_ESCAPE)
	release(p + Vector2(6, 0))
	await process_frame
	ok("Esc cancels the preview; nothing moved", ist() == "IDLE" and snap() == s0 and m.notice == "已取消移动，设备留在原位", "%s | %s" % [ist(), m.notice])
	# Hold first, then move: 5.9 px is not enough, 6 px is.
	press(p)
	now_ms += 400
	await frames(2)
	eq("400 ms held still: still a press", ist(), "PRESS_DEVICE")
	drag(p + Vector2(0, 5.9))
	await process_frame
	eq("400 ms then 5.9 px: still a press", ist(), "PRESS_DEVICE")
	drag(p + Vector2(0, 6))
	eq("400 ms then 6 px: preview (hold first)", ist(), "MOVE_PREVIEW")
	btn(p + Vector2(0, 6), MOUSE_BUTTON_RIGHT, true, MOUSE_BUTTON_MASK_LEFT | MOUSE_BUTTON_MASK_RIGHT)
	btn(p + Vector2(0, 6), MOUSE_BUTTON_RIGHT, false, MOUSE_BUTTON_MASK_LEFT)
	release(p + Vector2(0, 6))
	await process_frame
	ok("right click cancels the preview; nothing moved", ist() == "IDLE" and snap() == s0, ist())
	await e01_place()
	done.append(cur)


## Offset, fixed-anchor rotation, keys / wheel / middle button mid-drag, then the drops.
func e01_place() -> void:
	var v = m.view
	# Pressed cell (4,3) has offset (0,1): dragged onto (5,7) the anchor is (5,6).
	await grab(Vector2i(4, 3))
	var q := cpt(Vector2i(5, 7))
	drag(q)
	ok("preview keeps the pressed-cell offset", ist() == "MOVE_PREVIEW" and m.input.anchor == Vector2i(5, 6), "%s %s" % [ist(), str(m.input.anchor)])
	tap(KEY_R)
	ok("R rotates about the fixed anchor cell", m.input.anchor == Vector2i(5, 6) and m.preview.get("rot") == 1 and m.preview.get("x") == 5 and m.preview.get("y") == 6, str(m.preview))
	for i in 3:
		tap(KEY_R)
	eq("four R presses: back to r0", m.input.rot, 0)
	var zi: int = v.basis.zi
	var org: Vector2i = v.basis.origin
	for k in [KEY_LEFT, KEY_DOWN, KEY_TAB]:
		tap(k)
	wheel_at(q, 1, MOUSE_BUTTON_MASK_LEFT)
	btn(q, MOUSE_BUTTON_MIDDLE, true, MOUSE_BUTTON_MASK_LEFT | MOUSE_BUTTON_MASK_MIDDLE)
	drag(q + Vector2(20, 0), MOUSE_BUTTON_MASK_LEFT | MOUSE_BUTTON_MASK_MIDDLE)
	btn(q + Vector2(20, 0), MOUSE_BUTTON_MIDDLE, false, MOUSE_BUTTON_MASK_LEFT)
	await process_frame
	ok("mid-drag arrows / Tab / wheel / middle button: preview kept, no zoom, no pan, focus kept",
		ist() == "MOVE_PREVIEW" and m.input.anchor == Vector2i(5, 6) and v.basis.zi == zi and v.basis.origin == org and v.has_focus(),
		"%s %s zi=%d org=%s focus=%s" % [ist(), str(m.input.anchor), v.basis.zi, str(v.basis.origin), str(v.has_focus())])
	release(q)
	await process_frame
	ok("legal release moves N1 to the previewed anchor", dev_at(3) == Vector2i(5, 6) and ist() == "IDLE" and m.notice.begins_with("已移动 #3 N1 到 F7"), "%s | %s" % [str(dev_at(3)), m.notice])
	var s1 := snap()
	# Illegal drop (onto C1 at D3): back in place with the reason, no command.
	await grab(Vector2i(5, 7))
	drag(cpt(Vector2i(3, 3)))
	release(cpt(Vector2i(3, 3)))
	await process_frame
	ok("illegal release: N1 stays, reason shown", dev_at(3) == Vector2i(5, 6) and snap() == s1 and m.notice.begins_with("未移动，设备留在原位："), m.notice)
	await e01_cancels(s1)


## Focus loss, release off the map, hold completing off the map, and the 6 px threshold at 125 % map zoom.
func e01_cancels(s1: String) -> void:
	# UI-IMPL-R3 S1d ledger #22: the main map hides the coordinate strips unless placing; these cases
	# drag over the header strip itself, so keep the strips on for this block.
	m.view.coords = "always"
	m.view.queue_redraw()
	var v = m.view
	await grab(Vector2i(5, 7))
	drag(cpt(Vector2i(6, 8)))
	v.release_focus()
	await process_frame
	ok("focus loss cancels the preview", ist() == "IDLE" and snap() == s1 and m.notice == "已取消移动，设备留在原位", "%s | %s" % [ist(), m.notice])
	release(cpt(Vector2i(6, 8)))
	await process_frame
	eq("release after the cancel does nothing", snap(), s1)
	await grab(Vector2i(5, 7))
	drag(hdr_pt(5))
	eq("dragged over the column header: preview stays at its last anchor", m.input.anchor, Vector2i(5, 6))
	release(hdr_pt(5))
	await process_frame
	ok("release off the map cancels", ist() == "IDLE" and snap() == s1 and m.notice == "在地图外松开，已取消移动，设备留在原位", "%s | %s" % [ist(), m.notice])
	press(cpt(Vector2i(5, 7)))
	drag(hdr_pt(5))
	now_ms += 400
	await frames(2)
	ok("hold completing off the map: preview at the device's own place", ist() == "MOVE_PREVIEW" and m.input.anchor == Vector2i(5, 6), "%s %s" % [ist(), str(m.input.anchor)])
	tap(KEY_ESCAPE)
	release(hdr_pt(5))
	await process_frame
	# The threshold is viewport px, the same at another map zoom.
	# UI-LAYOUT-A D7: the main map opens at 75 %, so two wheel steps (75 -> 100 -> 125) reach 125 %.
	wheel_at(cpt(Vector2i(5, 7)), 1, 0)
	await process_frame
	eq("wheel up while idle: map zoom 100 % (from the 75 % start)", v.basis.zi, 1)
	wheel_at(cpt(Vector2i(5, 7)), 1, 0)
	await process_frame
	eq("wheel up while idle: map zoom 125 %", v.basis.zi, 2)
	var p := cpt(Vector2i(5, 7))
	press(p)
	now_ms += 400
	drag(p + Vector2(5.9, 0))
	await frames(2)
	eq("125 %: 400 ms then 5.9 px: still a press", ist(), "PRESS_DEVICE")
	drag(p + Vector2(6, 0))
	eq("125 %: 400 ms then 6 px: preview", ist(), "MOVE_PREVIEW")
	tap(KEY_ESCAPE)
	release(p + Vector2(6, 0))
	await process_frame
	ok("nothing moved by the cancelled drags", ist() == "IDLE" and snap() == s1, ist())


# ---------------------------------------------------------------- E02 grid cursor, keyboard, Tab


## Walk the (placed) keyboard cursor of input inp to cell c with arrow keys.
	m.view.coords = "auto"


func cursor_to(inp, c: Vector2i) -> void:
	for i in 40:
		var d: Vector2i = c - inp.cursor
		if d == Vector2i.ZERO:
			return
		tap(KEY_RIGHT if d.x > 0 else KEY_LEFT if d.x < 0 else KEY_DOWN if d.y > 0 else KEY_UP)
	ok("cursor reaches %s" % GridBasis.coord(c.x, c.y), false, str(inp.cursor))


## Cell c is drawn fully inside the map rect of view v.
func on_screen(v, c: Vector2i) -> bool:
	return Rect2(v.map_rect()).encloses(v._rect(c))


func tab(shift := false) -> void:
	for pressed in [true, false]:
		var e := InputEventKey.new()
		e.keycode = KEY_TAB
		e.physical_keycode = KEY_TAB
		e.shift_pressed = shift
		e.pressed = pressed
		sv.push_input(e, true)


## The focus owner is c or inside c.
func focus_in(c: Control) -> bool:
	var f := sv.gui_get_focus_owner()
	return f != null and (f == c or c.is_ancestor_of(f))


func e02() -> void:
	cur = "E02"
	await mount(layout_save("e02"), Vector2i(1280, 720), 100)
	var v = m.view
	var inp = m.input
	var s0 := snap()
	v.release_focus()
	tap(KEY_RIGHT)
	ok("arrow without map focus: no cursor", inp.cursor == GridBasis.NONE and v.kbd_cursor() == GridBasis.NONE, str(inp.cursor))
	v.grab_focus()
	tap(KEY_RIGHT)
	var mid: Vector2i = v.cursor_clamp(GridBasis.NONE)
	ok("first arrow with focus: cursor at the view centre, drawn", inp.cursor == mid and v.kbd_cursor() == mid and on_screen(v, mid), "%s mid=%s" % [str(inp.cursor), str(mid)])
	ok("status line names the cursor cell", m.hover_label.text.begins_with("光标 " + GridBasis.coord(mid.x, mid.y) + " · "), m.hover_label.text)
	tap(KEY_RIGHT)
	eq("next arrow: one cell", inp.cursor, mid + Vector2i.RIGHT)
	for i in 20:
		tap(KEY_LEFT)
		tap(KEY_UP)
	ok("cursor stops at A1 and the view follows it", inp.cursor == Vector2i.ZERO and on_screen(v, inp.cursor), "%s org=%s" % [str(inp.cursor), str(v.basis.origin)])
	for i in 20:
		tap(KEY_RIGHT)
		tap(KEY_DOWN)
	var far := Vector2i(v.basis.w - 1, v.basis.h - 1)
	ok("cursor stops at the far corner and the view follows it", inp.cursor == far and on_screen(v, far), "%s org=%s" % [str(inp.cursor), str(v.basis.origin)])
	for c in [Vector2i(4, 2), Vector2i(4, 3), Vector2i(5, 3)]:
		cursor_to(inp, c)
		tap(KEY_ENTER)
		ok("Enter on %s (any cell of N1 square4) selects #3" % GridBasis.coord(c.x, c.y), m.selected == 3 and v.selected == 3, str(m.selected))
		tap(KEY_ESCAPE)
		eq("Esc clears the selection", m.selected, 0)
	tap(KEY_ENTER)
	cursor_to(inp, Vector2i(5, 8))
	tap(KEY_ENTER)
	ok("Enter on empty ground clears the selection", m.selected == 0 and snap() == s0 and ist() == "IDLE", str(m.selected))
	await e02_move()
	done.append(cur)


## Keyboard move: M / arrows / R / Enter commits with the cursor riding along; Esc restores it.
func e02_move() -> void:
	var v = m.view
	var inp = m.input
	cursor_to(inp, Vector2i(2, 2))
	tap(KEY_ENTER)
	tap(KEY_M)
	eq("M on the selection: KEY_MOVE", ist(), "KEY_MOVE")
	tap(KEY_DOWN)
	ok("arrow moves the anchor and the cursor rides along", inp.anchor == Vector2i(2, 3) and inp.cursor == Vector2i(2, 3), "%s %s" % [str(inp.anchor), str(inp.cursor)])
	tap(KEY_ENTER)
	ok("Enter commits the key move", dev_at(1) == Vector2i(2, 3) and ist() == "IDLE" and inp.cursor == Vector2i(2, 3) and m.notice.begins_with("已移动 #1 G1 到 C4"), "%s %s | %s" % [str(dev_at(1)), str(inp.cursor), m.notice])
	var s1 := snap()
	tap(KEY_M)
	tap(KEY_RIGHT)
	tap(KEY_RIGHT)
	tap(KEY_R)
	ok("key move preview: anchor E4 r1, cursor rides to E4", inp.anchor == Vector2i(4, 3) and inp.rot == 1 and inp.cursor == Vector2i(4, 3), "%s r%d %s" % [str(inp.anchor), inp.rot, str(inp.cursor)])
	tap(KEY_ESCAPE)
	ok("Esc: no move, cursor back where it was", ist() == "IDLE" and snap() == s1 and inp.cursor == Vector2i(2, 3) and m.notice == "已取消移动，设备留在原位", "%s %s | %s" % [ist(), str(inp.cursor), m.notice])
	tap(KEY_M)
	for i in 20:
		tap(KEY_RIGHT)
	ok("key move anchor stays on the field; its single-cell footprint is kept on screen", inp.anchor == Vector2i(v.basis.w - 1, 3) and on_screen(v, inp.anchor),
		"%s org=%s" % [str(inp.anchor), str(v.basis.origin)])
	tap(KEY_ESCAPE)
	eq("Esc after the far key move: nothing moved", snap(), s1)
	# A mouse press hides the cursor; the next arrow shows it again from the pressed cell.
	cursor_to(inp, Vector2i(5, 8))  # the view follows back from the far edge
	ok("cursor at F9 drawn, status line names it", v.kbd_cursor() == Vector2i(5, 8) and m.hover_label.text.begins_with("光标 F9 · "), m.hover_label.text)
	# The pointer already rests on F9 (no hover change): the press alone must hand the status line back.
	v.hover = Vector2i(5, 8)
	btn(cpt(Vector2i(5, 8)), MOUSE_BUTTON_LEFT, true, MOUSE_BUTTON_MASK_LEFT)
	ok("mouse press hides the cursor and the status line follows the pointer", v.kbd_cursor() == GridBasis.NONE and m.hover_label.text.begins_with("F9 · "), m.hover_label.text)
	release(cpt(Vector2i(5, 8)))
	await process_frame
	tap(KEY_DOWN)
	eq("next arrow continues from the pressed cell", v.kbd_cursor(), Vector2i(5, 9))
	await e02_tab(s1)


## Tab only moves focus: never a command, never out of an open modal / confirm, arrows stay there.
func e02_tab(s1: String) -> void:
	var v = m.view
	var inp = m.input
	var c0: Vector2i = inp.cursor
	var stay := true
	for i in 16:
		tab(i >= 12)
		var index: int = posmod(i+1 if i<12 else 12-(i-11),5)
		var expected_focus = v if index==0 else m.information_buttons[NAV_PAGES[index-1]]
		stay = stay and sv.gui_get_focus_owner() == expected_focus
	ok("main scene: Tab / Shift-Tab follow the adopted five-node ring",stay,str(sv.gui_get_focus_owner()))
	eq("main scene Tab: original snap unchanged",snap(),s1)
	eq("main scene Tab: original IDLE kept",ist(),"IDLE")
	eq("main scene Tab: original selection kept",m.selected,0)
	eq("main scene Tab: underlying cursor kept",inp.cursor,c0)
	m.layout_btn.pressed.emit()
	await frames(2)
	var d = dlg()
	ok("layout modal opens with the draft view focused", d.visible and sv.gui_get_focus_owner() == d.dview, str(sv.gui_get_focus_owner()))
	stay = true
	for i in 16:
		tab(i >= 12)
		stay = stay and focus_in(d)
	ok("layout modal: Tab / Shift-Tab stay inside it, no command", stay and d.visible and snap() == s1, str(sv.gui_get_focus_owner()))
	d.dview.grab_focus()
	tap(KEY_RIGHT)
	var dmid: Vector2i = d.dview.cursor_clamp(GridBasis.NONE)
	ok("draft view: first arrow places its own cursor at its centre", d.dinput.cursor == dmid and d.dview.kbd_cursor() == dmid and inp.cursor == c0, "%s %s" % [str(d.dinput.cursor), str(dmid)])
	cursor_to(d.dinput, Vector2i(4, 3))
	tap(KEY_ENTER)
	ok("draft view: Enter selects the draft machine under the cursor", d.sel != 0 and d.sel == d.h_occupant(Vector2i(4, 3)) and snap() == s1, str(d.sel))
	# A draft drag: arrows are swallowed, so focus cannot move to the modal's other controls (that would cancel it).
	var dp := dcpt(Vector2i(4, 3))
	press(dp)
	now_ms += 400
	drag(dp + Vector2(10, 0))
	await process_frame
	for k in [KEY_DOWN, KEY_UP, KEY_LEFT, KEY_RIGHT]:
		tap(k)
	ok("draft drag: arrows swallowed, focus and the move preview kept", d.dinput.st == d.dinput.MOVE_PREVIEW and sv.gui_get_focus_owner() == d.dview, "%s %s" % [d.dinput.state_name(), str(sv.gui_get_focus_owner())])
	tap(KEY_ESCAPE)
	release(dp + Vector2(10, 0))
	await process_frame
	ok("Esc cancels the draft drag, draft unchanged", d.dinput.st == d.dinput.IDLE and not d.dirty and d.visible, d.dinput.state_name())
	d.close_btn.pressed.emit()
	await process_frame
	m.layout_btn.pressed.emit()
	await frames(2)
	ok("reopened modal: no draft cursor until the first arrow", d.visible and d.dinput.cursor == GridBasis.NONE and d.dview.kbd_cursor() == GridBasis.NONE, str(d.dinput.cursor))
	d.close_btn.pressed.emit()
	await process_frame
	v.grab_focus()
	m._open_confirm({"tag": "new_round"})
	await process_frame
	ok("confirm opens with focus on its buttons", m.confirm.visible and focus_in(m.confirm), str(sv.gui_get_focus_owner()))
	stay = true
	for i in 8:
		tab(i >= 6)
		stay = stay and focus_in(m.confirm)
	for k in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]:
		tap(k)
		stay = stay and focus_in(m.confirm)
	ok("confirm: Tab and arrows stay inside it; the map cursor does not move; no command",
		stay and inp.cursor == c0 and snap() == s1 and ist() == "IDLE", "%s %s" % [str(sv.gui_get_focus_owner()), str(inp.cursor)])
	tap(KEY_ESCAPE)
	await process_frame
	ok("Esc closes the confirm and the map gets focus back", not m.confirm.visible and v.has_focus() and snap() == s1, str(sv.gui_get_focus_owner()))


# ---------------------------------------------------------------- E02 v0.2.1 (C2 runtime; C1 compiles only)


func _nav_save(name_: String, empty: bool = false, seed: Dictionary = {}) -> String:
	var dir := fresh(name_)
	DirAccess.make_dir_recursive_absolute(dir)
	var w: Dictionary = seed.duplicate(true) if not seed.is_empty() else (World.new_world(cat,wall_ms) if empty else MakeSave.build_world(cat,"layout",wall_ms))
	if seed.is_empty(): w["rp_uRP"] = "1000000000000"  # declared legal research-positive fixture
	var bad: Array = World.validate(cat,w)
	if not ok(name_+": legal fixture",bad.is_empty(),bad): return dir
	var store_ = WorldStore.new(cat,dir)
	store_.open()
	ok(name_+": real fixture commit",store_.commit(w)["ok"])
	store_.close()
	return dir


func _nav_mount(name_: String, context: String, pct: int, wsize: Vector2i = Vector2i(1280,720), theme_: String = "") -> void:
	await unmount()
	if nav_writer != null: nav_writer.shutdown(); nav_writer = null
	nav_case = name_
	var dir := _nav_save(name_,context=="empty")
	if context=="readonly":
		nav_writer=RealSession.new(); pin_clocks(nav_writer)
		nav_writer.start(PackedStringArray(["--verification-dir="+dir]))
		eq(name_+": separate real writer",nav_writer.state,"ready")
	await mount(dir,wsize,pct,true,theme_)
	eq(name_+": actual observer bound",m.session.get_script(),RecordingSession)
	eq(name_+": observer extends fixed real Session",m.session.get_script().get_base_script(),RealSession)
	eq(name_+": map stays FOCUS_CLICK",m.view.focus_mode,Control.FOCUS_CLICK)
	ok(name_+": boot provides initial map focus",m.view.has_focus())
	eq(name_+": five real nodes",m._map_focus_ring().size(),5)
	eq(name_+": initial state",m.session.state,"readonly" if context=="readonly" else "ready")
	if context=="selected":
		await _nav_cursor_to(Vector2i(2,2))
		await _nav_step(KEY_ENTER)
		eq(name_+": selected real #1",[m.selected,m.view.selected],[1,1])


func _nav_business() -> Dictionary:
	return {"world":JSON.stringify(m.session.world),"I":m.session.layout_issued.duplicate(true),
		"pending":m.session.pending.duplicate(true),"layout_pending":m.session.layout_pending.duplicate(true),
		"queue":m.session._queue.duplicate(true),"queue_id":m.session._queue_id,"cash":m.session.cash_events()}


func _nav_map_identity() -> Dictionary:
	return {"field":m.fid,"selected":m.selected,"view_selected":m.view.selected,"state":m.input.st,
		"cursor":m.input.cursor,"anchor":m.input.anchor,"rot":m.input.rot,"space":m.input.space,
		"preview":m.preview.duplicate(true),"origin":m.view.basis.origin,"zoom_pct":m.view.basis.zoom_pct()}


func _nav_snapshot() -> Dictionary:
	var focus = sv.gui_get_focus_owner()
	return {"focus":_nav_focus_key(focus),"map_focus":m.view.has_focus(),"page":m.information.page,
		"page_visible":m.information.visible,"page_confirm":m.information.confirmation.visible,
		"main_confirm":m.confirm.visible,"map":_nav_map_identity(),"cursor_shown":m.input.cursor_shown,
		"world_hash":JSON.stringify(m.session.world).sha256_text(),"queue_id":m.session._queue_id}


func _nav_focus_key(control) -> String:
	if control==null: return "none"
	if control==m.view: return "map/field"
	return str(control.get_meta("focus_key",control.get_path()))


func _nav_baseline() -> Dictionary:
	var s = m.session
	var clean: bool = s._queue.is_empty() and s.pending.is_empty() and s.layout_pending.is_empty() and s._job_kind=="" and s._batch.is_empty() and s.state in ["ready","readonly"]
	var baseline := {"case_id":nav_case,"clean":clean,"state":s.state,"queue":s._queue.duplicate(true),
		"queue_id":s._queue_id,"pending":s.pending.duplicate(true),"layout_pending":s.layout_pending.duplicate(true),
		"job_kind":s._job_kind,"batch_empty":s._batch.is_empty(),"wall_ms":wall_ms,"mono_us":mono_us,
		"world_hash":JSON.stringify(s.world).sha256_text(),"trace_offset":s.request_trace.size()}
	nav_baselines.append(baseline)
	ok(nav_case+": NAV baseline has no pre-existing job/queue/pending",clean)
	return baseline


func _nav_roots(offset: int, origin: String = "ui") -> Array:
	var roots: Array = []
	for row in m.session.request_trace.slice(offset):
		if row["phase"]=="entry" and row["depth"]==0 and row["origin"]==origin: roots.append(row["method"])
	return roots


## Complete down/up + settling frames, one event id spanning the whole observation window.
func _nav_step(code: Key, shift: bool = false, allowed_roots: Array = [], echo: bool = false) -> Dictionary:
	nav_event_serial+=1
	var event_id := "%s/key-%d" % [nav_case,nav_event_serial]
	m.session.observe_event(nav_case,event_id)
	var baseline := _nav_baseline()
	var before := _nav_snapshot()
	var business := _nav_business()
	var offset: int = baseline["trace_offset"]
	for pressed in [true,false]:
		var ev := InputEventKey.new()
		ev.keycode=code; ev.physical_keycode=code; ev.pressed=pressed; ev.shift_pressed=shift; ev.echo=echo and pressed
		sv.push_input(ev,true)
		await frames(1 if pressed else 2)
	var after := _nav_snapshot()
	var end: int = m.session.request_trace.size()
	var roots := _nav_roots(offset)
	eq(event_id+": allowed UI roots (rejected attempts included)",roots,allowed_roots)
	if allowed_roots.is_empty():
		eq(event_id+": entire neutral request interval empty",end,offset)
		eq(event_id+": full business state unchanged",_nav_business(),business)
	ok(event_id+": trace healthy",m.session.observer_health()["ok"],m.session.observer_errors)
	var record := {"case_id":nav_case,"event_id":event_id,"keycode":code,"shift":shift,"echo":echo,
		"input":[{"pressed":true},{"pressed":false}],"before":before,"after":after,"trace_start":offset,"trace_end":end,"allowed_roots":allowed_roots,"actual_roots":roots}
	nav_events.append(record)
	return record


func _nav_cursor_to(target: Vector2i) -> void:
	if m.input.cursor==GridBasis.NONE: await _nav_step(KEY_RIGHT)
	for i in 80:
		var current: Vector2i=m.input.cursor
		if current==target: break
		var code: Key=KEY_RIGHT if current.x<target.x else (KEY_LEFT if current.x>target.x else (KEY_DOWN if current.y<target.y else KEY_UP))
		await _nav_step(code)
	eq(nav_case+": cursor reached by actual arrows",m.input.cursor,target)


func _nav_to_control(target: Control) -> void:
	for i in 256:
		if sv.gui_get_focus_owner()==target: break
		await _nav_step(KEY_TAB)
	ok(nav_case+": target reachable by actual Tab",sv.gui_get_focus_owner()==target,_nav_focus_key(target))


func _nav_open_page(index: int) -> void:
	ok(nav_case+": page sequence starts at boot/returned M",m.view.has_focus())
	for i in index+1: await _nav_step(KEY_TAB)
	eq(nav_case+": correct entry before Enter",sv.gui_get_focus_owner(),m.information_buttons[NAV_PAGES[index]])
	await _nav_step(KEY_ENTER)
	ok(nav_case+": Enter opened correct page",m.information.visible and m.information.page==NAV_PAGES[index])


func e02_calibrations() -> void:
	cur="E02 calibration"
	await unmount()
	nav_case="calibration"
	var seed: Dictionary=MakeSave.build_world(cat,"layout",wall_ms)
	var default_dir := _nav_save("calibration-default",false,seed)
	var observed_dir := _nav_save("calibration-observed",false,seed)
	await mount(default_dir,WINDOWS[0],100,false)
	eq("default factory still real Session",m.session.get_script(),RealSession)
	var pr: String=World.field_rec(m.session.world,"F01")["priority"]
	var target := "research" if pr=="sale" else "sale"
	var default_result: Dictionary=m.session.submit("priority",["F01",target])
	var default_world := JSON.stringify(m.session.world)
	await mount(observed_dir,WINDOWS[0],100)
	eq("recording factory bound before start",m.session.get_script(),RecordingSession)
	eq("recording superclass is actual Session",m.session.get_script().get_base_script(),RealSession)
	m.session.observe_event(nav_case,"priority-refusal","calibration")
	var before := _nav_business()
	var offset: int=m.session.request_trace.size()
	var rejected: Dictionary=m.session.submit("priority",["F01",pr])
	ok("real PRIORITY_SAME refusal observed",not rejected["ok"] and rejected["reasons"][0]["code"]=="PRIORITY_SAME")
	eq("rejected root retained",_nav_roots(offset,"calibration"),["submit"])
	eq("rejected attempt leaves full business unchanged",_nav_business(),before)
	request_calibrations.append({"case":"priority-refusal","offset":offset,"end":m.session.request_trace.size(),"result":rejected})
	m.session.observe_event(nav_case,"priority-success","calibration")
	var changed: Dictionary=m.session.submit("priority",["F01",target])
	eq("transparent real return matches default",changed,default_result)
	ok("success actually committed",changed["ok"] and World.field_rec(m.session.world,"F01")["priority"]==target)
	eq("transparent world matches default",JSON.stringify(m.session.world),default_world)
	var q: Dictionary=m.session.sell_quote("F01",1)
	m.session.observe_event(nav_case,"sell-issue","calibration")
	offset=m.session.request_trace.size()
	var issued: Dictionary=m.session.sell_issue_nonce("F01",1,q["quote"]["quote_key"])
	ok("nested calibration real nonce",issued["ok"])
	var entries: Array=[]
	for row in m.session.request_trace.slice(offset):
		if row["phase"]=="entry": entries.append(row)
	ok("sell issue root plus real layout child",entries.size()==2 and entries[0]["method"]=="sell_issue_nonce" and entries[1]["method"]=="layout_issue_nonce" and entries[0]["root_id"]==entries[1]["root_id"] and entries[1]["depth"]==1,entries)
	m.session.observe_event(nav_case,"sell-cancel","calibration")
	var dropped: Dictionary=m.session.sell_drop_nonce(issued["nonce"])
	ok("real cancellation releases I",dropped["ok"] and m.session.layout_issued.is_empty())
	request_calibrations.append({"case":"priority-success-and-sell-nesting","default_result":default_result,"recorded_result":changed,"world_equal":JSON.stringify(m.session.world)==default_world,"issue":issued["ok"],"drop":dropped["ok"]})
	ok("calibration observer healthy",m.session.observer_health()["ok"],m.session.observer_errors)
	done.append(cur)


func e02_navigation() -> void:
	cur="E02 K"
	for pct in [100,150]:
		for context in ["empty","unselected","selected","readonly"]:
			await _nav_mount("K-%s-%d" % [context,pct],context,pct)
			var original := _nav_map_identity()
			# K-F and K-B: uninterrupted paths from product boot's M, no injected focus.
			for direction in [1,-1]:
				for step in 5:
					await _nav_step(KEY_TAB,direction<0)
					var index: int=posmod((step+1)*direction,5)
					var expected = m.view if index==0 else m.information_buttons[NAV_PAGES[index-1]]
					eq("K-F/B exact next node",sv.gui_get_focus_owner(),expected)
				eq("K-F/B map state preserved",_nav_map_identity(),original)
			# K-PAIR at every node, staying on the same actual continuous ring.
			for node in 5:
				var start_focus = sv.gui_get_focus_owner()
				for backwards in [false,true]:
					await _nav_step(KEY_TAB,backwards)
					await _nav_step(KEY_TAB,not backwards)
					eq("K-PAIR reverses at every node",sv.gui_get_focus_owner(),start_focus)
				await _nav_step(KEY_TAB)
			for index in 4:
				await _nav_open_page(index)
				await _nav_step(KEY_ESCAPE)
				eq("K-page Esc restores actual source",sv.gui_get_focus_owner(),m.information_buttons[NAV_PAGES[index]])
				for step in 4-index: await _nav_step(KEY_TAB)
				ok("K-page actual forward return to M",m.view.has_focus())
				eq("K-page map identity preserved",_nav_map_identity(),original)
			await _nav_open_page(0)
			await _nav_to_control(m.information.nav["devices"])
			await _nav_step(KEY_ENTER)
			eq("K-SOURCE internal switch real devices",m.information.page,"devices")
			await _nav_step(KEY_ESCAPE)
			eq("K-SOURCE still returns A",sv.gui_get_focus_owner(),m.information_buttons["region"])
			await _nav_step(KEY_TAB,true)
			ok("K-SOURCE reverse returns to M",m.view.has_focus())
			var cursor: Vector2i=m.input.cursor
			await _nav_step(KEY_RIGHT)
			eq("K-RESUME first/next original arrow",m.input.cursor,m.view.cursor_clamp(GridBasis.NONE if cursor==GridBasis.NONE else cursor+Vector2i.RIGHT))
			if context!="empty":
				for cell in [Vector2i(4,2),Vector2i(4,3),Vector2i(5,3)]:
					await _nav_cursor_to(cell); await _nav_step(KEY_ENTER)
					eq("K-RESUME any occupied N1 cell selects whole #3",[m.selected,m.view.selected],[3,3])
	done.append(cur)


func e02_nav_matrix() -> void:
	cur="E02 NAV-05"
	for pct in [100,150]:
		for page_index in 4:
			for code in NAV_KEYS:
				await _nav_mount("NAV-entry-%d-%d-%d" % [pct,page_index,code],"selected",pct)
				for step in page_index+1: await _nav_step(KEY_TAB)
				var before := _nav_map_identity()
				var focus = sv.gui_get_focus_owner()
				await _nav_step(code)
				eq("NAV entry map identity preserved",_nav_map_identity(),before)
				if code==KEY_ENTER:
					ok("NAV entry Enter opens only its page",m.information.visible and m.information.page==NAV_PAGES[page_index])
				else: eq("NAV entry neutral key keeps source focus",sv.gui_get_focus_owner(),focus)
				await _nav_mount("NAV-page-%d-%d-%d" % [pct,page_index,code],"selected",pct)
				await _nav_open_page(page_index)
				before=_nav_map_identity()
				await _nav_step(code)
				eq("NAV page map identity preserved",_nav_map_identity(),before)
				if code==KEY_ESCAPE:
					ok("NAV page Esc only returns to source",not m.information.visible and sv.gui_get_focus_owner()==m.information_buttons[NAV_PAGES[page_index]])
				else: ok("NAV page neutral navigation stays on page",m.information.visible and m.information.page==NAV_PAGES[page_index])
		# Each confirmation key starts from a separate legal selected #1 fixture.
		for kind in ["research","sale"]:
			for code in NAV_KEYS:
				await _nav_mount("NAV-confirm-%s-%d-%d" % [kind,pct,code],"selected",pct)
				await _nav_prepare_confirm(kind)
				var before := _nav_map_identity()
				var world_before := JSON.stringify(m.session.world)
				var allowed: Array=["sell_drop_nonce"] if kind=="sale" and code in [KEY_ESCAPE,KEY_ENTER] else []
				await _nav_step(code,false,allowed)
				eq("NAV confirmation preserves world",JSON.stringify(m.session.world),world_before)
				eq("NAV confirmation preserves map identity",_nav_map_identity(),before)
				ok("NAV confirm cancel closes only confirmation" if code in [KEY_ESCAPE,KEY_ENTER] else "NAV neutral stays inside confirmation",m.information.visible and m.information.confirmation.visible==(not code in [KEY_ESCAPE,KEY_ENTER]))
			await _nav_mount("NAV-confirm-positive-%s-%d" % [kind,pct],"selected",pct)
			await _nav_prepare_confirm(kind)
			await _nav_to_control(m.information.confirmation.ok_btn)
			var expected: Array=["submit"] if kind=="research" else ["sell_apply"]
			await _nav_step(KEY_ENTER,false,expected)
			ok("NAV positive uses real confirmed operation",("T1-01" in m.session.world["researched"]) if kind=="research" else World.device(m.session.world,1).is_empty())
	done.append(cur)


func _nav_prepare_confirm(kind: String) -> void:
	await _nav_open_page(2 if kind=="research" else 3)
	var target = m.information.research_cards["T1-01"]["button"] if kind=="research" else m.information.device_actions["sell"]
	await _nav_to_control(target)
	await _nav_step(KEY_ENTER,false,[] if kind=="research" else ["sell_issue_nonce"])
	if kind=="research":
		# UI-IMPL-R3 S4: the card opens RES-DETAIL; its 研究… button opens the real confirmation.
		ok("research card opens the detail",m.information.tech_detail=="T1-01" and m.information.research_view.visible)
		await _nav_to_control(m.information.research_go)
		await _nav_step(KEY_ENTER,false,[])
	ok("real confirmation opens on cancel",m.information.confirmation.visible and sv.gui_get_focus_owner()==m.information.confirmation.cancel_btn)


func e02_guards() -> void:
	cur="E02 GUARD"
	await _nav_mount("GUARD-01","selected",100)
	var p := cpt(Vector2i(2,2))
	press(p)
	eq("GUARD press entered real PRESS_DEVICE",ist(),"PRESS_DEVICE")
	await _nav_step(KEY_TAB)
	eq("GUARD PRESS_DEVICE Tab does not steal focus",ist(),"PRESS_DEVICE")
	release(p); await frames(2)
	press(p); now_ms+=400; drag(p+Vector2(10,0)); await process_frame
	eq("GUARD real drag entered MOVE_PREVIEW",ist(),"MOVE_PREVIEW")
	await _nav_step(KEY_TAB,true)
	eq("GUARD MOVE_PREVIEW Tab keeps drag",ist(),"MOVE_PREVIEW")
	await _nav_step(KEY_ESCAPE); release(p+Vector2(10,0)); await frames(2)
	await _nav_step(KEY_M)
	eq("GUARD real M entered KEY_MOVE",ist(),"KEY_MOVE")
	await _nav_step(KEY_TAB)
	eq("GUARD KEY_MOVE Tab preserves preview",ist(),"KEY_MOVE")
	await _nav_step(KEY_ESCAPE)
	key(KEY_SPACE,true); press(p); drag(p+Vector2(10,0)); await process_frame
	eq("GUARD actual Space/press entered PAN",ist(),"PAN")
	await _nav_step(KEY_TAB)
	eq("GUARD PAN Tab keeps pan",ist(),"PAN")
	key(KEY_SPACE,false); release(p+Vector2(10,0)); await frames(2)
	ok("GUARD pan releases do not latch Space",ist()=="IDLE" and not m.input.space)
	# This is Control focus-exit coverage, explicitly not a native window-focus claim.
	await _nav_mount("GUARD-02-Control-focus-exit","selected",100)
	await _nav_step(KEY_M)
	m.view.release_focus()
	ok("GUARD synthetic Control focus exit cancels old key move",ist()=="IDLE" and not m.input.space)
	var before := _nav_map_identity()
	for code in [KEY_M,KEY_R,KEY_ESCAPE,KEY_ENTER]: await _nav_step(code)
	eq("GUARD unfocused IDLE fallback cannot restart or clear",_nav_map_identity(),before)
	await _nav_step(KEY_TAB)
	ok("GUARD no-focus first Tab returns M",m.view.has_focus())
	await _nav_step(KEY_TAB,false,[],true)
	ok("GUARD echo Tab is swallowed without a second move",m.view.has_focus())
	await _nav_step(KEY_TAB)
	await _nav_step(KEY_SPACE)
	ok("GUARD entry Space down/up is neutral and unlatched",not m.input.space and sv.gui_get_focus_owner()==m.information_buttons["region"])
	metrics["GUARD-02-native-window"]="NOT RUN: Control focus exit only; OS/window loss remains C2/explicit channel evidence"
	done.append(cur)


# ---------------------------------------------------------------- S8 new round


func s8_new_round() -> void:
	cur = "S8 NEW ROUND"
	var dir := layout_save("s8-new-round")
	await mount(dir, WINDOWS[0], 100)
	if not ok("layout save ready", m.session.state == "ready", m.session.message):
		return
	var d = dlg()
	m.layout_btn.pressed.emit()
	await frames(2)
	await draft_drag(Vector2i(2, 2), Vector2i(2, 6))
	ok("setup: G1 moved to C7 in the draft", rows(d.items).has("G1@2,6,0"), str(rows(d.items)))
	d.name_edit.text = "S8 图纸"
	d.save_btn.pressed.emit()
	var bid: String = d.bp_id if d.bp_id != null else ""
	var saved: Array = rows(d.bp.read("F01", bid)["items"]) if bid != "" else []
	ok("setup: blueprint saved", d.bp_msg.text.begins_with("图纸已保存：“S8 图纸”") and bid != "", d.bp_msg.text)
	d.apply_btn.pressed.emit()
	d.ask.ok_btn.pressed.emit()
	await process_frame
	ok("setup: the move applied (one transaction), A03 pending, no achievement awarded",
		log_size() == 1 and World.field_rec(m.session.world, "F01")["ach"]["a03_pending"] and m.session.world["achievements"] == {"v": 1, "earned": []}
		and d.apply_msg.text.begins_with("已应用到游戏并保存"), d.apply_msg.text)
	d.close_btn.pressed.emit()
	await process_frame
	var files := bp_files(dir)
	var log0: Array = m.session.world["layout_txn_log"].duplicate(true)
	var r0: int = m.session.world["round_index"]
	m._open_confirm({"tag": "new_round"})
	await process_frame
	ok("end-of-round confirm: what is cleared, what is kept (blueprints included), not undoable",
		m.confirm.visible and m.confirm.info.text.contains("保留：科技（已研究") and m.confirm.info.text.contains("成就、图纸")
		and m.confirm.info.text.contains("此操作不可撤销"), m.confirm.info.text)
	m.confirm.ok_btn.pressed.emit()
	await frames(2)
	ok("new round committed; the notice says what was kept and that a blueprint is loaded and applied separately",
		m.session.world["round_index"] == r0 + 1 and m.notice.begins_with("新一轮已开始（第 %d 轮）" % (r0 + 1))
		and m.notice.ends_with(FormalMain.NEW_ROUND_KEPT), m.notice)
	eq("blueprint files, the layout log (receipt window) and I after the new round",
		[bp_files(dir), m.session.world["layout_txn_log"], m.session.layout_issued], [files, log0, {}])
	var base := snap()
	var gens := world_files(dir)
	m.layout_btn.pressed.emit()
	await frames(2)
	ok("reopened modal: draft = the new round's layout; no old receipt, result or confirmation shown",
		d.visible and rows(d.items) == world_rows() and not d.dirty and d.notice == "草稿已按当前场地布局初始化（预览，未应用）"
		and d.result_lines.is_empty() and d.apply_msg.text == "" and d.held.is_empty() and not DisplayCopy.plain(d.diff.text).contains("回执"),
		"%s | %s" % [str(rows(d.items)), d.diff.text.get_slice("\n", 0)])
	ok("the blueprint is still listed", d.bp_list.item_count == 1, str(d.bp_list.item_count))
	if d.bp_list.item_count > 0:  # an empty list fails the check above without an engine index error
		d.bp_list.select(0)
		d.bp_list.item_selected.emit(0)
	d.load_btn.pressed.emit()
	await process_frame
	ok("loading it fills the draft only (not applied)", rows(d.items) == saved and d.bp_msg.text.begins_with("已载入图纸“S8 图纸”")
		and d.bp_msg.text.contains("未应用"), d.bp_msg.text)
	eq("the modal and the load wrote nothing to the world", [snap(), world_files(dir), log_size()], [base, gens, 1])
	d.close_btn.pressed.emit()
	await process_frame
	done.append(cur)


# ---------------------------------------------------------------- D05 fit


## Window edges, the fixed parts and every scrolled control brought into view. R9b (R9d §1): the fixed parts are
## the header, the build column, the map, the three right core cards and the bottom action area; the 差额 tab
## (totals + table) and the right column's leftover device notes scroll; the 图纸 tab holds the list and its actions.
func fit_check(d, ws: Vector2i, tag: String) -> void:
	var win := Rect2(Vector2.ZERO, Vector2(ws))
	var bad: Array = []
	for c in [d.box, d.title, d.close_btn, d.status_box, d.retry_btn, d.dmenu, d.dview, d.side_col, d.draft_path, d.fc_card, d.buy_card,
			d.remove_btn, d.name_edit, d.save_btn, d.save_as_btn, d.apply_btn, d.apply_msg, d.bp_msg, d.notice_label, d.lay_tabs]:
		if c.is_visible_in_tree() and not win.encloses(c.get_global_rect()):
			bad.append("%s %s" % [c.name, str(c.get_global_rect())])
	ok("%s: modal, header, core cards, tabs and the fixed actions inside the window" % tag, bad.is_empty(), str(bad))
	var heights := {"tabs": int(d.lay_tabs.size.y), "path": int(d.draft_path.size.y), "forecast": int(d.fc_card.size.y), "purchase": int(d.buy_card.size.y),
		"actions": int(d.actions.size.y), "notes": int(d.side_scroll.size.y), "col": int(d.side_col.size.y)}
	metrics["side_heights_" + tag] = heights
	var hidden: Array = []
	d.lay_tabs.current_tab = 0
	await process_frame
	# R9g14b8 (B2): the 差额 tab is the whole-line clip (MarginContainer) holding the ScrollContainer.
	var ds: ScrollContainer = d.lay_tabs.get_child(0).find_children("*", "ScrollContainer", false, false)[0] if not d.lay_tabs.get_child(0) is ScrollContainer else d.lay_tabs.get_child(0)
	var dr: Rect2 = ds.get_global_rect()
	# R9g14b8: measured on the tab's area (the clip that holds the ScrollContainer; before b8 the ScrollContainer was
	# the tab child and filled it). The ScrollContainer itself now ends on the last whole first-screen line
	# (1280@150: 35 of 64 px = one 32 px line); its height is recorded with the check.
	var tab_r: Rect2 = (d.lay_tabs.get_child(0) as Control).get_global_rect()
	ok("%s: the 差额 tab list is usable (>= 40 px)" % tag, tab_r.size.y >= 40, str(heights) + " visible text area %d px" % int(dr.size.y))
	for c in [d.totals, d.diff]:
		ds.ensure_control_visible(c)
		await process_frame
		var r: Rect2 = c.get_global_rect()
		var in_x: bool = r.position.x >= dr.position.x - 0.5 and r.end.x <= dr.end.x + 0.5
		var in_y: bool = r.position.y < dr.end.y and r.end.y > dr.position.y
		if not (in_x and in_y):
			hidden.append("%s %s in %s" % [c.name, str(r), str(dr)])
	ds.scroll_vertical = 0
	d.lay_tabs.current_tab = 1
	await process_frame
	# R9g (R9d4 §3): 详情 / 载入 / 删除 sit in the fixed row under the tabs (one 128 / 224 block).
	var tr: Rect2 = d.tab_area.get_global_rect().grow(0.5)
	for c in [d.bp_list, d.load_btn, d.delete_btn, d.tab_detail_btn]:
		if not tr.encloses(c.get_global_rect()):
			hidden.append("%s %s in %s" % [c.name, str(c.get_global_rect()), str(tr)])
	d.lay_tabs.current_tab = 0
	await process_frame
	if d.side_scroll.size.y >= 1.0:
		var sr: Rect2 = d.side_scroll.get_global_rect()
		d.side_scroll.ensure_control_visible(d.info)
		await process_frame
		var ir: Rect2 = d.info.get_global_rect()
		if ir.position.x < sr.position.x - 0.5 or ir.end.x > sr.end.x + 0.5:
			hidden.append("%s %s in %s" % [d.info.name, str(ir), str(sr)])
	ok("%s: every scrolled / tabbed control comes into view, none clipped sideways" % tag, hidden.is_empty(), str(hidden))


## D05: 1280x720 / 1920x1080 x UI 100/125/150 % x map zoom 75/100/125/150 (24 combinations), with the
## longest texts: three sold devices (risks), the apply confirmation, HALTED with a pending transaction.
func fit() -> void:
	cur = "D05 fit"
	var dir := layout_save("s6-fit")
	for ws in WINDOWS:
		for pct in SCALES:
			await mount(dir, ws, pct)
			var tag := "%dx%d@%d%%" % [ws.x, ws.y, pct]
			if not ok("%s: save ready" % tag, m.session.state == "ready", m.session.message):
				continue
			m.layout_btn.pressed.emit()
			await frames(3)
			var d = dlg()
			var vs: Vector2 = d.dview.size
			metrics["dview_" + tag] = [int(vs.x), int(vs.y)]
			ok("%s: draft view usable (>= 200 px)" % tag, vs.x >= 200 and vs.y >= 200, str(vs))
			# The initial view is centred on the starting land (100 %). Where the view is narrower than that
			# land (1280x720 at 125/150 %), the clipped device anchors are recorded; they must come on screen
			# through the draft pan (checked at every zoom below).
			var off: Array = []
			for it in d.items:
				var r: Rect2i = d.dview.basis.cell_rect(it["x"], it["y"])
				if d.dview.hit_cell(Vector2(r.position) + Vector2(r.size) * 0.5) != Vector2i(it["x"], it["y"]):
					off.append(GridBasis.coord(it["x"], it["y"]))
			metrics["draft_offscreen_at_open_" + tag] = off
			if ws == WINDOWS[1] or pct == 100:
				ok("%s: every draft device on screen at open" % tag, off.is_empty(), str(off))
			await fit_check(d, ws, tag + " READY clean")
			# Longest table: sell R1 (slot 7), N1 (slot 3) and C1 (slot 1).
			for slot in [7, 3, 1]:
				d.h_select(slot)
				d._remove_selected()
			await frames(2)
			ok("%s: setup: three sales with risks in the table" % tag, d.items.size() == 5 and DisplayCopy.plain(d.diff.text).contains("风险：") and not d.apply_btn.disabled, d.diff.text)
			metrics["text_len_" + tag] = {"totals": d.totals.text.length(), "diff": d.diff.text.length()}
			await fit_check(d, ws, tag + " READY three sales")
			d.apply_btn.pressed.emit()
			await frames(2)
			var abad: Array = []
			for c in [d.ask.box, d.ask.title, d.ask.ok_btn, d.ask.cancel_btn]:
				if not ok_rect(Rect2(Vector2.ZERO, Vector2(ws)), c):
					abad.append("%s %s" % [c.name, str(c.get_global_rect())])
			ok("%s: apply confirmation (three sales) with its buttons inside the window" % tag, d.ask.visible and abad.is_empty(), str(abad))
			metrics["text_len_" + tag]["confirm"] = d.ask.info.text.length()
			d.ask.cancel_btn.pressed.emit()
			await process_frame
			m.session.store.fault = {"write": true}
			d.apply_btn.pressed.emit()
			d.ask.ok_btn.pressed.emit()
			await frames(2)
			ok("%s: setup: HALTED with a pending transaction" % tag, m.session.state == "halted" and not m.session.layout_pending.is_empty()
				and d.close_btn.text == "关闭视图（待保存交易仍保留）", m.session.state)
			for zi in ZOOM_PCTS.size():
				var c0 := Vector2(d.dview.map_rect().get_center())
				while d.dview.basis.zi > zi and d.dview.zoom_step(c0, -1):
					pass
				while d.dview.basis.zi < zi and d.dview.zoom_step(c0, 1):
					pass
				await process_frame
				var ztag := "%s zoom %d%%" % [tag, ZOOM_PCTS[zi]]
				eq("%s: draft map zoom set" % ztag, d.dview.basis.zoom_pct(), ZOOM_PCTS[zi])
				await fit_check(d, ws, ztag + " HALTED pending")
				var unreachable: Array = []
				for it in d.items:
					var c := Vector2i(it["x"], it["y"])
					var r: Rect2i = d.dview.basis.cell_rect(c.x, c.y)
					d.h_pan(Vector2(d.dview.map_rect().get_center()) - (Vector2(r.position) + Vector2(r.size) * 0.5))
					r = d.dview.basis.cell_rect(c.x, c.y)
					if d.dview.hit_cell(Vector2(r.position) + Vector2(r.size) * 0.5) != c:
						unreachable.append(GridBasis.coord(c.x, c.y))
				ok("%s: every draft device reachable by panning the draft view" % ztag, unreachable.is_empty(), str(unreachable))
			d.close_btn.pressed.emit()
			await process_frame
	done.append(cur)


func ok_rect(win: Rect2, c: Control) -> bool:
	return win.encloses(c.get_global_rect())
