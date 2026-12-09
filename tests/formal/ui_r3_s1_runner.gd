extends "res://tests/formal/ft10_layout_a1_runner.gd"
## UI-IMPL-R3 Slice 1 (2026-10-31; R/tasks/UI-IMPL-R3-20261031.md; design R3-income1 HANDOFF §5).
## The real formal main in a SubViewport on pinned clocks (no mockup values; every expected value is
## read back from the published DTO / world it is shown from).
## spec job (headless):
##   INCOME  IncomeSummary contract on synthetic DTOs (unavailable / waiting / empty / earning / zero /
##           disconnected keeping the 60 s window / ≥60 s / formatting) and live: A-INCOME-PENDING (t=0,
##           full chain: current "—", total 0.00), A-01 (10 online seconds: current == latest_step
##           metrics.income_uC, total == window60.totals.income_uC, n=10), A-06 (no 输电: 0 / 0 red), A-05
##           (empty field: structural 0), paused generation keeps the window total.
##   THEME   auto follows the OPERATING clock (t=0 06:00 day regardless of the computer hour; 18:00 night
##           after 720 online seconds), unreadable -> day, manual day / night win, boundaries 05/06/17/18.
##   SELECT  selected building highlighted (gold footprint frame, G1 = its 1x1 base cell, tag "G1 底座 · 1×1"),
##           every other building faded; none while building; panel 底座占地 1×1 + 供电路径.
##   MONEY   coin icon + grouped number, no "C" suffix in the top bar / income card / overview.
##   PATH    six Chinese nodes, missing = red "! 缺少", halted generation = red "! 停机", overheat = orange.
##   STATES  halted / readonly / bankrupt / blocked shells (bars, inspector, footer).
## shots job (windowed): every S1 page x 1280x720 / 1920x1080 x 100/125/150 % x day / night with layout
##   checks (inside window, text fits, no overlap of the R3 cards / path nodes) and a record per PNG
##   (page, window, scale, theme + mode, fixture, world t, save seq, sha256).

const IncomeSummary = preload("res://src/formal/ui/income_summary.gd")
const SupplyPathS = preload("res://src/formal/ui/supply_path.gd")
const R3S = preload("res://src/formal/ui/r3_style.gd")
const MakeSaveS = preload("res://tests/formal/ft03_make_save.gd")
const InfoTextS = preload("res://src/formal/ui/information_text.gd")
const SessionS = preload("res://src/formal/session/session.gd")
const FeedbackS = preload("res://src/formal/ui/operating_feedback.gd")
const BigS = preload("res://src/formal/session/view_numbers.gd")
const ThermalS = preload("res://src/formal/model/thermal.gd")
const GridBasis = preload("res://src/formal/ui/grid_basis.gd")
const MapOverlay = preload("res://src/formal/ui/map_overlay.gd")
const TerrainS = preload("res://src/formal/ui/terrain_v3.gd")  # R9a: v3 is the drawn table
const MoneyLabelS = preload("res://src/formal/ui/money_label.gd")  # R9g14b2
const ReasonsB2 = preload("res://src/formal/ui/reasons.gd")  # R9g14b2
const DEMO := [["G1", 2, 2, 0], ["C1", 3, 2, 0], ["N1", 4, 2, 0], ["N2", 6, 2, 0], ["N3", 7, 2, 0],
	["N4", 4, 5, 0], ["U1", 6, 5, 0], ["R1", 7, 5, 0]]
const PAGES := ["A-01", "A-INCOME-PENDING", "A-02", "A-03", "A-04", "A-05", "A-06", "A-07", "A-08", "A-09",
	"A-10", "A-11", "SET-AUTO", "SET-DAY", "SET-NIGHT",
	# S2 (T-02, STATE-ERROR and GUIDE-1..5 are blocked: design / contract not complete, not shot).
	"T-01", "T-06", "T-07", "T-08", "STATE-BLOCKED", "STATE-READONLY", "STATE-HALT", "STATE-BANKRUPT",
	"STATE-OFFLINE", "STATE-EMPTY", "STATE-STALE-LOCK",
	# S3 (TERRAIN-F01..F06 / FOG / CLEAR and BUILD-ALL / GENERATOR / COOLER / STORAGE / CONSUMER /
	# RESEARCH / NETWORK are blocked: no production terrain layers; catalog page classification pending).
	"EXP-01", "EXP-02", "EXP-03", "EXP-04", "BUILD-PLACE", "BUILD-INVALID", "BUILD-MOVE", "BUILD-HOVER",
	"BUILD-REMOTE", "BUILD-LOCKED"]
## S4 pages: their own shot job (--pageset=s4, suite job r3s4-shot) so each job stays within the
## runner's 600 s per-job limit.
const PAGES_S4 := [
	# S4 information pages (REG-EMPTY / OPS-EMPTY / RES-EMPTY are blocked: the filter they clear is not in
	# the list designs, or the page has no filter; REG-ALERT is a proposal).
	"REG-LIST", "REG-DETAIL", "REG-LOCKED", "OPS-LIST", "OPS-DETAIL", "OPS-LOCKED", "OPS-ALERT",
	"RES-LIST", "RES-DETAIL", "RES-LOCKED", "RES-ALERT", "DEV-LIST", "DEV-DETAIL", "DEV-LOCKED", "DEV-ALERT",
	"DEV-EMPTY",
	# S4 help, progress, flows and the layout draft (SYS-NOTICE / SYS-NOTICE-EMPTY, FLOW-SAVE / SAVE-FAIL /
	# RECOVERING, LAY-03 / 05 / 06 / 09 / 10 / 11 / BROKEN: blocked or inline states; see the report §13).
	"H01", "H02", "H03", "H04", "H05", "H06", "H07", "H08", "H09", "H10", "H11", "H12", "H13", "H14",
	"SYS-PROGRESS", "SYS-PROGRESS-DONE", "FLOW-RECOVERY", "FLOW-END", "FLOW-UPGRADE", "FLOW-REPAIR",
	# R9g14b4: FLOW-REPAIR-DISABLED = the heat repair confirmation with its gold price button shown disabled
	# (presentation set by the test: no product state disables a priced gold button; see the batch 4 report).
	"FLOW-REPAIR-DISABLED",
	"FLOW-CANCEL-REPAIR", "FLOW-SELL", "FLOW-ACTIVATE", "LAY-01", "LAY-02", "LAY-04", "LAY-07", "LAY-08"]
## S2 pages that are the same product state as an S1 page (same fixture).
const S2_ALIAS := {"T-01": "A-05", "STATE-EMPTY": "A-05", "STATE-BLOCKED": "A-09", "STATE-READONLY": "A-08",
	"STATE-STALE-LOCK": "A-08", "STATE-HALT": "A-10", "BUILD-PLACE": "A-02",
	# S4: OPS-LOCKED is the operations page while T2-01 is not researched (自动维护（不可用）), DEV-LOCKED the
	# device detail while T1-01 is not researched (逐座升级（不可用）): the same product states.
	"OPS-LOCKED": "OPS-LIST", "DEV-LOCKED": "DEV-DETAIL"}
const INFO_PAGES := {"REG-LIST": "region", "REG-DETAIL": "region", "REG-LOCKED": "region", "OPS-LIST": "operations",
	"OPS-DETAIL": "operations", "OPS-ALERT": "operations", "RES-LIST": "research", "RES-DETAIL": "research",
	"RES-LOCKED": "research", "RES-ALERT": "research", "DEV-LIST": "devices", "DEV-DETAIL": "devices",
	"DEV-ALERT": "devices", "DEV-EMPTY": "devices"}
var r3_records: Array = []
## Local iteration only (the suite passes neither): a page subset / 1280x720 + 1920x1080 at 100 % by day.
var only_pages: PackedStringArray = []
var quick := false
## R9g-2 (iteration filters, shots job only): --scales=125,150 --wins=1280 --themes=day.
var only_scales: Array = []
var only_wins: Array = []
var only_themes: Array = []
var pageset := "base"
var only_case := ""
var _holder = null


func _initialize() -> void:
	var out := ""
	var job_ := "spec"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
		elif a.begins_with("--scratch="): scratch = a.substr(10)
		elif a.begins_with("--screens="): screens = a.substr(10)
		elif a.begins_with("--job="): job_ = a.substr(6)
		elif a.begins_with("--pages="): only_pages = a.substr(8).split(",")
		elif a == "--quick": quick = true
		elif a.begins_with("--scales="): only_scales = Array(a.substr(9).split(",")).map(func(x): return int(x))
		elif a.begins_with("--wins="): only_wins = Array(a.substr(7).split(",")).map(func(x): return int(x))
		elif a.begins_with("--themes="): only_themes = Array(a.substr(9).split(","))
		elif a == "--pageset=s4": pageset = "s4"
		elif a.begins_with("--case="): only_case = a.substr(7)
	var t0 := Time.get_ticks_msec()
	cur = "R3S1-00"
	if not ok("absolute scratch", scratch.is_absolute_path(), scratch) or not ok("bounded job", job_ in ["spec", "shots", "zh", "terrain"], job_):
		_finish(out, t0)
		return
	cat = Catalog.load_dir()["catalog"]
	eco = Econ.load_dir()["eco"]
	await process_frame
	if job_ == "shots" or job_ == "zh" or job_ == "terrain":
		ok("screens inside output", screens.is_absolute_path() and screens.begins_with(out.get_base_dir() + "/"), screens)
		DirAccess.make_dir_recursive_absolute(screens)
		if not await _capture_window_ready():
			_finish(out, t0)
			return
		if job_ == "zh":
			await case_zh()
		elif job_ == "terrain":
			await case_terrain()
		else:
			await case_shots()
	elif only_case == "r9g14":
		await case_r9g14()
		await case_r9g14b2()
		await case_r9g14b3()
		await case_r9g14b4()
		await case_r9g14b5()
		await case_r9g14b6()
		await case_r9g14b7()
		await case_r9g14b8()
		await case_r9g14b9()
		await case_r9g14b10()
	elif only_case == "r9g14b2":
		await case_r9g14b2()
	elif only_case == "r9g14b3":
		await case_r9g14b3()
	elif only_case == "r9g14b4":
		await case_r9g14b4()
	elif only_case == "r9g14b5":
		await case_r9g14b5()
	elif only_case == "r9g14b6":
		await case_r9g14b6()
	elif only_case == "r9g14b7":
		await case_r9g14b7()
	elif only_case == "r9g14b8":
		await case_r9g14b8()
	elif only_case == "r9g14b9":
		await case_r9g14b9()
	elif only_case == "r9g14b10":
		await case_r9g14b10()
	else:
		case_income_pure()
		await case_income_live()
		await case_theme()
		await case_selection()
		await case_money_and_path()
		await case_states()
		await case_s1b()
		await case_s1c()
		await case_s1d()
		await case_s2_fixes()
		await case_s2_pages()
		await case_s3()
		await case_r2()
		await case_r9g14()
		await case_r9g14b2()
		await case_r9g14b3()
		await case_r9g14b4()
		await case_r9g14b5()
		await case_r9g14b6()
		await case_r9g14b7()
		await case_r9g14b8()
		await case_r9g14b9()
		await case_r9g14b10()
	var f := FileAccess.open(out.get_base_dir().path_join("r3s1.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify({"records": r3_records, "shots": shots}, "  "))
	f.close()
	await unmount_fm()
	_release_holder()
	_finish(out, t0)


## A screenshot fixture starts only after the real OS window has settled, before any Session exists.
## Otherwise a delayed startup FOCUS_IN can turn a declared online second into genuine recovery.
## Read-only precondition: do not synthesize focus, clear hints, or change the product recovery path.
func _capture_window_ready() -> bool:
	var started := Time.get_ticks_msec()
	var stable := 0
	while stable < 12 and Time.get_ticks_msec() - started < 10000:
		await process_frame
		stable = stable + 1 if root.has_focus() else 0
	var ready_: bool = stable == 12
	r3_records.append({"capture_window_precondition": ready_, "stable_frames": stable,
		"elapsed_ms": Time.get_ticks_msec() - started, "process_frame": Engine.get_process_frames(),
		"has_focus": root.has_focus(), "session_exists": fm != null})
	return ok("capture starts with stable real window focus before any Session", ready_ and fm == null,
		[stable, root.has_focus(), fm != null])


# ---------------------------------------------------------------- fixtures


func demo_world(skip: Array = []) -> Dictionary:
	var w := World.new_world(cat, A0)
	for b in DEMO:
		if b[0] in skip:
			continue
		var r: Dictionary = Commands.build(cat, w, "F01", b[0], b[1], b[2], b[3])
		ok("fixture build %s" % [b], r["ok"], r.get("reasons"))
		w = r["world"]
	ok("fixture valid", World.validate(cat, w).is_empty())
	return w


## The world is anchored at the pinned wall clock so a mount never starts with an offline catch-up
## (the clocks keep advancing across cases).
func mount_world(name_: String, w: Dictionary, win := Vector2i(1280, 720), pct := 100, extra: Array = []) -> String:
	w["wall_consumed_ms"] = wall
	var d := seed_dir(name_, w)
	await mount_args(d, win, pct, extra)
	await still_frames(2)
	return d


## Frames without advancing the clocks until the world reaches t (a busy machine may spread the
## catch-up of already-credited seconds over several frames). Bounded.
func settle_t(t: int) -> void:
	var n := 0
	while (fm.session.world["t"] < t or fm.session.state != "ready" or not fm.session.tick_job().is_empty()
			or fm.session.queued() > 0) and n < 5000:
		await process_frame
		n += 1


## n pinned-clock seconds, then wait until the world really advanced n seconds and the session is idle.
func ticks(n: int) -> void:
	var t0: int = fm.session.world["t"]
	await tick_frames(n)
	await settle_t(t0 + n)


func view_now() -> Dictionary:
	return fm.session.observation_view(fm.fid, 0)


func dev_id(kind: String) -> int:
	for d in fm.session.world["devices"]:
		if d["kind"] == kind and d["field"] == fm.fid:
			return d["id"]
	return 0


func _release_holder() -> void:
	if _holder != null:
		_holder.shutdown()
		_holder = null


# ---------------------------------------------------------------- INCOME (pure)


func case_income_pure() -> void:
	begin("R3S1-income-pure")
	eq("format: µC -> 2 decimals, truncated", [IncomeSummary.coins2("1200000"), IncomeSummary.coins2("12000000"),
		IncomeSummary.coins2("0"), IncomeSummary.coins2("9999"), IncomeSummary.coins2("12345670000"), IncomeSummary.coins2("-1500000")],
		["1.20", "12.00", "0.00", "0.00", "12,345.67", "-1.50"])
	eq("format: coins grouped, energy", [IncomeSummary.coins_int(2000), IncomeSummary.coins_int(980), IncomeSummary.coins_int(1234567),
		IncomeSummary.energy("24000"), IncomeSummary.energy("1500")], ["2,000", "980", "1,234,567", "24", "1.5"])
	var u := IncomeSummary.summarize({}, 8, [])
	eq("no trusted view: unknown is not 0", [u["kind"], u["current"], u["total"]], ["unavailable", "—", "—"])
	u = IncomeSummary.summarize({"ok": false, "window60": null}, 8, [])
	eq("view not ok: unavailable", [u["kind"], u["current"], u["total"]], ["unavailable", "—", "—"])
	var wait := {"ok": true, "window60": {"n": 0, "totals": {}}, "latest_step": null, "completeness": {"status": "waiting"}}
	u = IncomeSummary.summarize(wait, 8, [])
	eq("waiting for the first settled second: current —, total 0.00", [u["kind"], u["current"], u["total"], u["message"]],
		["waiting", "—", "0.00", "等待首次结算 · 尚无收入记录"])
	u = IncomeSummary.summarize(wait, 0, ["发电", "升压", "输电", "降压", "配电", "用户"])
	eq("empty field: structural 0", [u["kind"], u["current"], u["total"], u["message"]], ["empty", "0.00", "0.00", "尚未产生收入 · 建造并接通供电路径"])
	var earn := {"ok": true, "window60": {"n": 10, "totals": {"income_uC": "12000000"}},
		"latest_step": {"metrics": {"income_uC": "1200000", "sold": "24000", "connected": true}}, "completeness": {"status": "valid"}}
	u = IncomeSummary.summarize(earn, 8, [])
	eq("earning: current = latest second, total = window", [u["kind"], u["current"], u["total"], u["n"], u["message"], u["tone"]],
		["earning", "1.20", "12.00", 10, "已记录 10 秒 · 售电 24 电量/秒", "ok"])
	var broken := earn.duplicate(true)
	broken["latest_step"]["metrics"] = {"income_uC": "0", "sold": "0", "connected": false}
	u = IncomeSummary.summarize(broken, 7, ["输电"])
	eq("broken chain keeps the window total, current 0, red", [u["kind"], u["current"], u["total"], u["message"], u["tone"]],
		["disconnected", "0.00", "12.00", "输电缺失 · 当前售电为 0", "bad"])
	var zero := earn.duplicate(true)
	zero["latest_step"]["metrics"] = {"income_uC": "0", "sold": "0", "connected": true}
	u = IncomeSummary.summarize(zero, 8, [])
	eq("connected, nothing sold: zero (not waiting)", [u["kind"], u["current"], u["total"], u["tone"]], ["zero", "0.00", "12.00", "warn"])
	var full := earn.duplicate(true)
	full["window60"]["n"] = 60
	eq("60 recorded seconds: 近 60 秒", IncomeSummary.summarize(full, 8, [])["message"], "近 60 秒 · 售电 24 电量/秒")
	var stale := earn.duplicate(true)
	stale["completeness"] = {"status": "stale"}
	ok("stale publication is said", IncomeSummary.summarize(stale, 8, [])["message"].ends_with("实绩早于当前配置，下一经营秒更新"))


# ---------------------------------------------------------------- INCOME (live)


func income_matches(tag: String, v: Dictionary) -> void:
	var o = fm.overview
	var ls = v["latest_step"]
	var cur_want: String = IncomeSummary.coins2(str(ls["metrics"]["income_uC"])) if ls != null else "—"
	var tot_want: String = IncomeSummary.coins2(str(v["window60"]["totals"].get("income_uC", "0"))) if v["window60"]["n"] > 0 else "0.00"
	eq(tag + ": card current / total are the published DTO values", [o.income_value.text, o.total_value.text], [cur_want, tot_want])
	eq(tag + ": total labelled 累计收入 · 近60秒", o.total_caption.text, "累计收入 · 近60秒")


func case_income_live() -> void:
	begin("R3S1-income-live")
	var w := demo_world()
	await mount_world("r3-income", w)
	eq("boot ready at t=0", [fm.session.state, fm.session.world["t"]], ["ready", 0])
	var v := view_now()
	eq("A-INCOME-PENDING: no settled second yet", [v["window60"]["n"], v["latest_step"]], [0, null])
	eq("A-INCOME-PENDING: current —, total 0.00, waiting", [fm.overview.income_value.text, fm.overview.total_value.text,
		fm.overview.data["income"]["kind"], fm.overview.income_message.text], ["—", "0.00", "waiting", "等待首次结算 · 尚无收入记录"])
	ok("A-INCOME-PENDING: no coin icon on an unknown current value", not fm.overview.income_icon.visible)
	r3_records.append({"case": "pending", "income": fm.overview.data["income"]})
	await ticks(10)
	v = view_now()
	eq("A-01: 10 settled seconds", [fm.session.world["t"], v["window60"]["n"]], [10, 10])
	income_matches("A-01", v)
	var inc: Dictionary = fm.overview.data["income"]
	ok("A-01: really earning (sold > 0, income > 0)", inc["kind"] == "earning" and inc["current_uC"] != "0" and inc["sold_mE"] != "0", inc)
	eq("A-01: card current = the model's last settled second of F01",
		inc["current_uC"], str(FeedbackS.field(fm.session.last_step, "F01")["out"]["income_uC"]))
	ok("A-01: message names the recorded seconds and the sale (b7: on R3.plain, the label carries cjk joins)", R3S.plain(fm.overview.income_message.text).begins_with("已记录 10 秒 · 售电 "),
		fm.overview.income_message.text)
	r3_records.append({"case": "earning-10s", "income": inc, "window_total_uC": v["window60"]["totals"].get("income_uC"),
		"latest_income_uC": v["latest_step"]["metrics"]["income_uC"], "note": "values read back, not asserted against the mockup"})
	# Pausing generation: the current second sells nothing, the window keeps what it recorded.
	var total_before: String = inc["total_uC"]
	fm.field_gen_btn.pressed.emit()
	await job_idle()
	await ticks(3)
	v = view_now()
	income_matches("paused", v)
	var p: Dictionary = fm.overview.data["income"]
	ok("paused generation: current 0, window total kept (not wiped)", p["current_uC"] == "0" and p["total_uC"] != "0"
		and BigS.add(p["total_uC"], BigS.neg(total_before)).begins_with("-") == false, [p, total_before])
	eq("paused generation: path 发电 halted (red, 停机)", [fm.overview.data["path"][0]["state"], fm.overview.data["path"][0]["reason"],
		fm.overview.path.node_states[0].text], ["bad", "halt", "! 停机"])
	await unmount_fm()
	# A-06: no 输电 from the start.
	await mount_world("r3-broken", demo_world(["N2"]))
	await ticks(10)
	v = view_now()
	income_matches("A-06", v)
	eq("A-06: disconnected, 0 / 0, red, names 输电", [fm.overview.data["income"]["kind"], fm.overview.income_value.text,
		fm.overview.total_value.text, fm.overview.data["income"]["tone"]], ["disconnected", "0.00", "0.00", "bad"])
	ok("A-06: message", fm.overview.income_message.text.begins_with("输电缺失"), fm.overview.income_message.text)
	eq("A-06: 输电 node missing, status bar names the tower", [fm.overview.data["path"][2]["reason"], fm.chain_status.text],
		["missing", "缺少输电塔"])
	await unmount_fm()
	# A-05: new save, empty field.
	await mount_world("r3-empty", World.new_world(cat, A0))
	eq("A-05: empty field, structural 0", [fm.overview.data["income"]["kind"], fm.overview.income_value.text, fm.overview.total_value.text],
		["empty", "0.00", "0.00"])
	eq("A-05: top bar coins grouped, no C", fm.top_coins.text, IncomeSummary.coins_int(cat.initial_coins_C))
	eq("A-05: every path node missing", fm.overview.data["path"].map(func(e): return e["reason"]), ["missing", "missing", "missing", "missing", "missing", "missing"])
	eq("A-05: status bar 等待建造", fm.chain_status.text, "等待建造")
	await unmount_fm()


# ---------------------------------------------------------------- THEME


func case_theme() -> void:
	begin("R3S1-theme")
	eq("unreadable operating clock -> day", [R3S.theme_for_operating(null, 5), R3S.theme_for_operating(eco, -1), R3S.theme_for_operating(eco, null)],
		["day", "day", "day"])
	var at := func(h: int) -> String: return R3S.theme_for_operating(eco, ((h * 60 - eco.offset_s) % eco.cycle_s + eco.cycle_s) % eco.cycle_s)
	eq("operating boundaries 05 night / 06 day / 17 day / 18 night", [at.call(5), at.call(6), at.call(17), at.call(18)], ["night", "day", "day", "night"])
	await mount_world("r3-theme", demo_world())
	var pc_hour: int = Time.get_datetime_dict_from_system()["hour"]
	eq("new save at 06:00: auto = day whatever the computer hour", [fm._theme_mode_now(), fm.view.art_theme, fm.settings_theme_source],
		["auto", "day", "自动（经营时间）"])
	r3_records.append({"case": "theme-boot", "computer_hour": pc_hour, "operating_hour": R3S.operating_hour(eco, 0), "theme": fm.view.art_theme})
	ok("status bar names the theme and its source", fm.theme_status.text == "主题：白天 · 自动跟经营时间", fm.theme_status.text)
	ok("top clock shows the operating day and time", fm.operating_time.text.begins_with("第 1 天 · 06:00 "), fm.operating_time.text)
	await unmount_fm()
	# Start a world at 17:59 operating time (t = 719) instead of ticking 719 frames (a busy machine can
	# make that long pinned-clock run drop seconds — harness pacing, not the theme rule).
	var w719 := demo_world()
	w719["t"] = 719
	ok("fixture at t=719 valid", World.validate(cat, w719).is_empty(), World.validate(cat, w719))
	await mount_world("r3-theme-719", w719)
	eq("17:59 still day", [R3S.operating_hour(eco, fm.session.world["t"]), fm.view.art_theme], [17, "day"])
	await ticks(1)
	await settle_t(720)
	eq("18:00 operating: auto turns night", [R3S.operating_hour(eco, fm.session.world["t"]), fm.view.art_theme, fm.theme_status.text],
		[18, "night", "主题：夜晚 · 自动跟经营时间"])
	fm._on_settings_theme("day")
	await still_frames(1)
	eq("manual day wins at night", [fm.view.art_theme, fm.theme_status.text], ["day", "主题：白天 · 手动"])
	fm._on_settings_theme("night")
	await still_frames(1)
	eq("manual night", fm.view.art_theme, "night")
	fm._on_settings_theme("auto")
	await still_frames(1)
	eq("back to auto follows the operating clock", fm.view.art_theme, "night")
	await unmount_fm()
	await mount_world("r3-theme-cli", demo_world(), Vector2i(1280, 720), 100, ["--theme=night"])
	eq("--theme=night (startup) wins over the 06:00 clock", [fm.view.art_theme, fm.theme_status.text], ["night", "主题：夜晚 · 启动参数"])
	await unmount_fm()


# ---------------------------------------------------------------- SELECT


func case_selection() -> void:
	begin("R3S1-select")
	for win in A1_WINDOWS:
		for pct in A1_SCALES:
			var tag := "%dx%d@%d" % [win.x, win.y, pct]
			await mount_world("r3-sel-" + tag, demo_world(), win, pct)
			var g1 := dev_id("G1")
			fm.h_select(g1)
			await still_frames(2)
			var m: Dictionary = fm.view.selection_model
			var others: Array = fm.session.world["devices"].map(func(d): return d["id"]).filter(func(i): return i != g1)
			eq(tag + ": G1 selected: frame on its 1x1 base cell, tag", [m.get("id"), m.get("cells"), m.get("tag")], [g1, [Vector2i(2, 2)], "风机底座 · 1×1"])
			var cr: Rect2 = Rect2(fm.view.basis.cell_rect(2, 2))
			ok(tag + ": frame = the base cell (not the rotor art)", m["box"].grow(1.0).is_equal_approx(cr), [m["box"], cr])
			var dm: Array = m["dimmed"].duplicate()
			dm.sort()
			others.sort()
			eq(tag + ": every other building faded", dm, others)
			ok(tag + ": footprint tag inside the map", Rect2(fm.view.map_rect()).encloses(m["tag_box"]), m["tag_box"])
			eq(tag + ": panel 底座占地 1×1 + 供电路径", [fm.panel.foot_card.visible, fm.panel.foot_chip.text, fm.panel.path.visible],
				[true, "1×1", true])
			ok(tag + ": panel cards inside the inspector", fm.inspector.get_global_rect().grow(0.5).encloses(fm.panel.foot_card.get_global_rect()))
			var n3 := dev_id("N3")
			fm.h_select(n3)
			await still_frames(2)
			var sz: Vector2i = cat.size("N3", 0)
			eq(tag + ": N3 frame covers its whole footprint", [fm.view.selection_model["cells"].size(), fm.view.selection_model["tag"]],
				[World.placed_cells(cat, "N3", 7, 2, 0).size(), "%s底座 · %d×%d" % [cat.kinds["N3"]["name"], sz.x, sz.y]])
			fm.h_select(0)
			await still_frames(2)
			eq(tag + ": nothing selected: no frame, nothing faded", fm.view.selection_model, {})
			if pct == 100:
				fm.nav_build_btn.pressed.emit()
				fm.menu.button("C1").pressed.emit()
				await still_frames(2)
				eq(tag + ": building: nothing faded", fm.view.selection_model, {})
				fm.input.end_build()
				await still_frames(1)
			await unmount_fm()


# ---------------------------------------------------------------- MONEY / PATH


func case_money_and_path() -> void:
	begin("R3S1-money-path")
	var w := demo_world()
	w["coins_uC"] = str(1234567 * 1000000)
	await mount_world("r3-money", w)
	eq("top coins: grouped number, no C", fm.top_coins.text, "1,234,567")
	eq("top coins: coin icon", fm.top_coins.get_meta("ui_icon", ""), "coins")
	ok("income card: coin icons", fm.overview.total_icon.texture != null and fm.overview.income_icon.texture != null)
	var texts: Array = []
	for l in [fm.top_coins, fm.top_rp, fm.overview.income_value, fm.overview.total_value, fm.overview.income_message] + fm.overview.summary_rows.values():
		texts.append(l.text)
	ok("no C / RP suffix in the top bar, income card or overview", texts.all(func(t): return not t.ends_with(" C") and not t.ends_with("C") and not t.contains(" RP")), texts)
	eq("path: six Chinese nodes in chain order", fm.overview.path.node_names.map(func(l): return l.text), ["发电", "升压", "输电", "降压", "配电", "接入"])
	eq("path: all present and normal", fm.overview.data["path"].map(func(e): return e["text"]), ["✓ 正常", "✓ 正常", "✓ 正常", "✓ 正常", "✓ 正常", "✓ 正常"])
	ok("path: every node has a hover text", fm.overview.path.nodes.all(func(n): return n.tooltip_text != ""))
	eq("status bar: chain complete (green)", [fm.chain_status.text, fm.chain_status.get_theme_color("font_color")], ["供电链完整", R3S.TONE_TEXT["ok"]])
	# Snake: row 0 left->right 发电 升压 输电, row 1 right->left 降压 配电 接入; nodes never overlap.
	var r: Array = fm.overview.path.nodes.map(func(n): return n.get_global_rect())
	ok("path: snake order", r[0].position.x < r[1].position.x and r[1].position.x < r[2].position.x and r[3].position.y > r[2].position.y
		and absf(r[3].position.x - r[2].position.x) < 1 and r[4].position.x < r[3].position.x and r[5].position.x < r[4].position.x, r)
	ok("path: nodes do not overlap", _disjoint(r), r)
	# Overheat risk on the generator: orange.
	var wh := demo_world()
	for d in wh["devices"]:
		if d["kind"] == "G1": d["heat_mH"] = ThermalS.OVERHEAT_MH + 1000
	var m := SupplyPathS.states(cat, eco, wh, "F01")
	eq("overheated running generator: 发电 risk (orange)", [m[0]["state"], m[0]["reason"], m[0]["text"]], ["warn", "risk", "! 风险"])
	eq("summary of a risk", SupplyPathS.summary(m), {"text": "发电有风险", "tone": "warn"})
	await unmount_fm()


static func _disjoint(rs: Array) -> bool:
	for i in rs.size():
		for j in range(i + 1, rs.size()):
			if rs[i].intersects(rs[j]):
				return false
	return true


# ---------------------------------------------------------------- STATES


func case_states() -> void:
	begin("R3S1-states")
	# Halted (A-10): a failed save stops the session; the shell keeps the income card.
	await mount_world("r3-halt", demo_world())
	await ticks(3)
	fm.session.store.fault = {"write": true}
	fm.prio_btn.pressed.emit()
	await still_frames(2)
	eq("A-10: halted, bar shown, inspector kept", [fm.session.state, fm.halt_bar.visible, fm.overview.visible], ["halted", true, true])
	income_matches("A-10", view_now())
	ok("A-10: expansion entry disabled while halted", fm.footer_right_btn.disabled)
	await unmount_fm()
	# Read-only (A-08): another window holds the save.
	var w8 := demo_world()
	w8["wall_consumed_ms"] = wall
	var d := seed_dir("r3-ro", w8)
	_holder = SessionS.new()
	_holder.wall_clock = func(): return wall
	_holder.mono_clock = func(): return mono
	_holder.nonce_bytes = func(): return next_bytes()
	_holder.start(PackedStringArray(["--verification-dir=" + d]))
	await mount_args(d, Vector2i(1280, 720), 100, [])
	await still_frames(2)
	eq("A-08: read-only bar, overview kept", [fm.session.state, fm.ro_bar.visible, fm.overview.visible], ["readonly", true, true])
	await unmount_fm()
	_release_holder()
	# Bankrupt (A-11).
	var wb := demo_world()
	wb["bankrupt"] = 1
	await mount_world("r3-bankrupt", wb)
	eq("A-11: bankrupt shell", [fm.session.state, fm.bankrupt_bar.visible, fm.overview.title.text, fm.overview.end_card.visible,
		fm.footer_left_btn.text, fm.footer_right_btn.text, fm.footer_right_btn.disabled],
		["bankrupt", true, "本轮已结束", true, "查看帮助", "开始新一轮…", false])
	await unmount_fm()
	# Blocked (A-09): no world -> no inspector / rail / footer; new-run entry kept.
	var bd := fresh("r3-blocked")
	var txt: String = Codec.payload_text(World.new_world(cat, A0)).replace(Catalog.CONTENT_ID, "formal-f1-content-1.0.0")
	write_raw(bd, "world-1.json", env(txt))
	await mount_args(bd, Vector2i(1280, 720), 100, [])
	await still_frames(2)
	eq("A-09: blocked shell", [fm.session.state, fm.blocked_box.visible, fm.inspector.visible, fm.nav_rail.visible, fm.blocked_new_run.visible],
		["blocked", true, false, false, true])
	await unmount_fm()


# ---------------------------------------------------------------- SHOTS


## Puts the mounted main into the state of page pid. Returns the fixture name.
func stage_page(pid: String, win: Vector2i, pct: int, theme_: String) -> String:
	var extra: Array = [] if theme_ == "day" or pid.begins_with("SET-") else ["--theme=night"]
	if S2_ALIAS.has(pid):
		return await stage_page(S2_ALIAS[pid], win, pct, theme_) + " (= %s)" % S2_ALIAS[pid]
	var tag := "%s-%dx%d-%d-%s" % [pid, win.x, win.y, pct, theme_]
	match pid:
		"A-01", "A-03", "A-02", "A-04", "SET-AUTO", "SET-DAY", "SET-NIGHT":
			await mount_world("s-" + tag, demo_world(), win, pct, extra)
			await ticks(10)
			match pid:
				"A-02":
					fm.nav_build_btn.pressed.emit()
					fm.menu.button("G1").pressed.emit()
					await still_frames(2)
					var c := Vector2(fm.view.basis.cell_rect(2, 5).get_center())
					fm.view._set_hover(Vector2i(2, 5))
					fm.input.motion(c)
					await still_frames(1)
				"A-03":
					fm.h_select(dev_id("G1"))
				"A-04":
					fm.fit_btn.pressed.emit()
				"SET-AUTO", "SET-DAY", "SET-NIGHT":
					await settings_open()
					var mode: String = {"SET-AUTO": "auto", "SET-DAY": "day", "SET-NIGHT": "night"}[pid]
					sp().theme_buttons[mode].pressed.emit()
			return "demo-8 · 10 s online"
		"A-INCOME-PENDING":
			await mount_world("s-" + tag, demo_world(), win, pct, extra)
			return "demo-8 · t=0"
		"A-05":
			await mount_world("s-" + tag, World.new_world(cat, A0), win, pct, extra)
			return "new save · empty"
		"A-06":
			await mount_world("s-" + tag, demo_world(["N2"]), win, pct, extra)
			await ticks(10)
			return "demo-7 without N2 · 10 s online"
		"T-07", "STATE-OFFLINE":
			# 30 s away: below the 60 s auto-open, so the non-modal summary shows (T-07 with the new-player
			# strip, STATE-OFFLINE with the tutorial already under way).
			# T-07: a player still before the first sale (G1 + C1 only), so the new-player strip stays.
			var wo := demo_world() if pid == "STATE-OFFLINE" else demo_world(["N1", "N2", "N3", "N4", "U1", "R1"])
			if pid == "STATE-OFFLINE":
				wo["tutorial"]["guided"] = true
			wo["wall_consumed_ms"] = wall
			var dd := seed_dir("s-" + tag, wo)
			wall += 30 * 1000
			mono += 30 * 1000000
			await mount_args(dd, win, pct, extra)
			var n2 := 0
			while (fm.session.state != "ready" or fm._offline_toast_text == "") and n2 < 600:
				await process_frame
				n2 += 1
			await still_frames(2)
			return "demo-8 · 30 s offline · tutorial guided" if pid == "STATE-OFFLINE" else "new save G1 + C1 (no sale yet) · 30 s offline"
		"T-06":
			await stage_page("A-09", win, pct, theme_)
			fm.blocked_new_run.pressed.emit()
			await still_frames(2)
			return "content 1.0.0 save (mismatch) · 新开一局 confirmation"
		"T-08":
			await stage_page("A-08", win, pct, theme_)
			fm.takeover_btn.pressed.emit()
			await still_frames(2)
			return "demo-8 · other window holds the lock · takeover confirmation"
		"EXP-01", "EXP-02", "EXP-04", "EXP-03":
			var we := exp_world(pid)
			await mount_world("s-" + tag, we, win, pct, extra)
			if pid == "EXP-03":
				fm._open_expansion("F01-E1")
				await still_frames(1)
				fm.dialog.ok_btn.pressed.emit()
				await job_idle()
				await ticks(1)
			else:
				fm._open_expansion("F01-E1")
			await still_frames(2)
			return {"EXP-01": "demo-8 · T1-01 not researched", "EXP-02": "demo-8 · T1-01 researched", "EXP-03": "demo-8 · E1 bought",
				"EXP-04": "demo-8 · T1-01 researched · 400 金币"}[pid]
		"BUILD-INVALID":
			await mount_world("s-" + tag, demo_world(), win, pct, extra)
			fm.nav_build_btn.pressed.emit()
			fm.menu.button("G1").pressed.emit()
			await still_frames(1)
			fm.view._set_hover(Vector2i(3, 2))
			fm.input.motion(Vector2(fm.view.basis.cell_rect(3, 2).get_center()))
			await still_frames(2)
			return "demo-8 · building G1 over C1 (occupied)"
		"BUILD-MOVE":
			await mount_world("s-" + tag, demo_world(), win, pct, extra)
			fm.h_select(dev_id("G1"))
			await still_frames(1)
			fm.view.grab_focus()
			fm._on_move_btn()
			await still_frames(1)
			for i in 3:
				fm.input.key(KEY_DOWN, true)
				await still_frames(1)
			await still_frames(1)
			return "demo-8 · G1 keyboard move preview (3 cells down)"
		"BUILD-HOVER":
			await mount_world("s-" + tag, demo_world(), win, pct, extra)
			fm.view._set_hover(Vector2i(2, 2))
			fm._refresh_status()
			await still_frames(2)
			return "demo-8 · hover G1"
		"BUILD-REMOTE":
			await mount_world("s-" + tag, demo_world(), win, pct, extra)
			fm.view.basis.zi = -1
			fm.view.basis.fit = 30
			fm.view.basis.clamp_to(fm.view.map_rect())
			fm.view.queue_redraw()
			await still_frames(2)
			return "demo-8 · far view (30 %)"
		"BUILD-LOCKED":
			await mount_world("s-" + tag, demo_world(), win, pct, extra)
			fm.set_build_open(true)
			await still_frames(1)
			fm.menu.locked_chosen.emit("S1")
			await still_frames(2)
			return "demo-8 · locked S1 opened"
		"STATE-BANKRUPT":
			var wbk := demo_world()
			wbk["bankrupt"] = 1
			wbk["first_aid_used"] = 1
			await mount_world("s-" + tag, wbk, win, pct, extra)
			return "demo-8 · bankrupt round · aid used"
		"A-07":
			var w7 := demo_world()
			w7["wall_consumed_ms"] = wall
			var d := seed_dir("s-" + tag, w7)
			wall += 600 * 1000
			mono += 600 * 1000000
			await mount_args(d, win, pct, extra)
			var n := 0
			while fm.session.state != "ready" and n < 600:
				await process_frame
				n += 1
			await still_frames(2)
			return "demo-8 · 600 s offline"
		"A-08":
			var w8 := demo_world()
			w8["wall_consumed_ms"] = wall
			var d := seed_dir("s-" + tag, w8)
			_holder = SessionS.new()
			_holder.wall_clock = func(): return wall
			_holder.mono_clock = func(): return mono
			_holder.nonce_bytes = func(): return next_bytes()
			_holder.start(PackedStringArray(["--verification-dir=" + d]))
			await mount_args(d, win, pct, extra)
			return "demo-8 · other window holds the lock"
		"A-09":
			var bd := fresh("s-" + tag)
			write_raw(bd, "world-1.json", env(Codec.payload_text(World.new_world(cat, A0)).replace(Catalog.CONTENT_ID, "formal-f1-content-1.0.0")))
			await mount_args(bd, win, pct, extra)
			return "content 1.0.0 save (mismatch)"
		"A-10":
			await mount_world("s-" + tag, demo_world(), win, pct, extra)
			await ticks(10)
			fm.session.store.fault = {"write": true}
			fm.prio_btn.pressed.emit()
			fm.prio_btn.pressed.emit()
			return "demo-8 · 10 s online · save fault"
		"H01", "H02", "H03", "H04", "H05", "H06", "H07", "H08", "H09", "H10", "H11", "H12", "H13", "H14":
			await mount_world("s-" + tag, demo_world(), win, pct, extra)
			await ticks(3)
			fm.open_help(pid)
			await still_frames(2)
			return "demo-8 · help " + pid
		"SYS-PROGRESS", "SYS-PROGRESS-DONE", "FLOW-END", "FLOW-UPGRADE", "FLOW-REPAIR", "FLOW-CANCEL-REPAIR",\
				"FLOW-REPAIR-DISABLED", "FLOW-SELL", "FLOW-ACTIVATE", "FLOW-RECOVERY", "LAY-01", "LAY-02", "LAY-04", "LAY-07", "LAY-08":
			return await stage_flow(pid, tag, win, pct, extra)
		"REG-LIST", "REG-DETAIL", "REG-LOCKED", "OPS-LIST", "OPS-DETAIL", "OPS-ALERT", "RES-LIST", "RES-DETAIL",\
				"RES-LOCKED", "RES-ALERT", "DEV-LIST", "DEV-DETAIL", "DEV-ALERT", "DEV-EMPTY":
			return await stage_info(pid, tag, win, pct, extra)
		"A-11":
			var wb := demo_world()
			wb["bankrupt"] = 1
			await mount_world("s-" + tag, wb, win, pct, extra)
			return "demo-8 · bankrupt round"
	return ""


## S4 information pages on the demo-8 world (DEV-EMPTY: a new save; *-ALERT: a heat-broken G1 / a save
## fault). The page is opened through the rail entry the player uses.
func stage_info(pid: String, tag: String, win: Vector2i, pct: int, extra: Array) -> String:
	var fixture := "demo-8 · 10 s online"
	var w := demo_world()
	if pid == "DEV-EMPTY":
		w = World.new_world(cat, A0)
		fixture = "new save · empty"
	if pid in ["OPS-ALERT", "DEV-ALERT"]:
		for d in w["devices"]:
			if d["kind"] == "G1":
				d["status"] = "heat_broken"; d["life_ms"] = 0; d["heat_mH"] = 150000; d["gen_on"] = false
		ok(tag + ": heat-broken fixture valid", World.validate(cat, w).is_empty(), World.validate(cat, w))
		fixture = "demo-8 · G1 heat-broken"
	await mount_world("s-" + tag, w, win, pct, extra)
	if pid != "DEV-EMPTY":
		await ticks(10)
	if pid == "RES-ALERT":
		fm.session.store.fault = {"write": true}
		fm.prio_btn.pressed.emit()
		await still_frames(2)
		fixture = "demo-8 · 10 s online · save fault (halted)"
	fm.information_buttons[INFO_PAGES[pid]].pressed.emit()
	await still_frames(1)
	var p = fm.information
	match pid:
		"REG-DETAIL": p.show_region("F01")
		"REG-LOCKED": p.show_region("F02")
		"RES-DETAIL": p.show_tech("T1-01")
		"RES-LOCKED": p.show_tech("T2-00")
		"DEV-DETAIL", "DEV-ALERT": p.choose_device(dev_id("G1"))
	p._refresh(); p._dirty = false
	if pid == "OPS-DETAIL":
		# R9g14b2: the player's way into 运营 · 详情 (scrolls the 经营明细 into view, as before).
		p.show_ops_detail()
		fixture += " · 经营明细 in view"
	await still_frames(3)
	return fixture


## S4 flows: the existing confirmations / cards / the layout draft in the state of the design page.
func stage_flow(pid: String, tag: String, win: Vector2i, pct: int, extra: Array) -> String:
	var w := demo_world()
	var fixture := "demo-8 · 10 s online"
	if pid in ["FLOW-REPAIR", "FLOW-CANCEL-REPAIR", "FLOW-REPAIR-DISABLED"]:
		for d in w["devices"]:
			if d["kind"] == "G1":
				d["status"] = "heat_broken"; d["life_ms"] = 0; d["heat_mH"] = 150000; d["gen_on"] = false
		fixture = "demo-8 · G1 heat-broken"
	if pid == "FLOW-REPAIR-DISABLED":
		# R9g14b4 presentation: 50 coins, short of the 120 fee (the body says 不足), see the match below.
		w["coins_uC"] = "50000000"
		fixture += " · 50 金币"
	if pid == "FLOW-ACTIVATE":
		w["researched"] = MakeSaveS.closure(cat, ["T2-00"])
		w["coins_uC"] = "5000000000"
		fixture = "demo-8 · T2-00 researched · 5000 金币"
	if pid == "FLOW-RECOVERY":
		w["wall_consumed_ms"] = wall
		var dd := seed_dir("s-" + tag, w)
		wall += 120 * 1000
		mono += 120 * 1000000
		await mount_args(dd, win, pct, extra)
		var n := 0
		while (fm.session.state != "ready" or not fm.recovery_results.visible) and n < 900:
			await process_frame
			n += 1
		await still_frames(2)
		return "demo-8 · 120 s offline · result card"
	await mount_world("s-" + tag, w, win, pct, extra)
	await ticks(10)
	match pid:
		"SYS-PROGRESS":
			fm._open_history()
			fixture += " · 通知历史 (saved completions)"
		"SYS-PROGRESS-DONE":
			# Presentation of a saved completion (the card lists ids the host was told were saved).
			fm.completion_shown = {"achievements": ["A01"], "tutorials": []}
			fm._refresh_completions()
			fixture += " · completion card A01 (presentation)"
		"FLOW-END":
			fm._open_new_round()
		"FLOW-UPGRADE":
			fm.h_select(dev_id("G1"))
			fm._open_upgrade()
		"FLOW-REPAIR-DISABLED":
			# R9g14b4: the gold 确认热修 · [coin] 120 button shown disabled by the test. The product itself does not
			# disable it (submitting reports the shortage); this only puts the disabled look on screen.
			fm.h_select(dev_id("G1"))
			fm._on_repair()
			await still_frames(1)
			fm.confirm.ok_btn.disabled = true
			fixture += " · confirm button disabled (presentation)"
		"FLOW-REPAIR", "FLOW-CANCEL-REPAIR":
			fm.h_select(dev_id("G1"))
			fm._on_repair()
			if pid == "FLOW-CANCEL-REPAIR":
				await still_frames(1)
				fm._on_confirm("heat_repair")
				await job_idle()
				await still_frames(1)
				fm._open_cancel_repair()
				fixture += " · heat repair running"
		"FLOW-SELL":
			fm.information_buttons["devices"].pressed.emit()
			await still_frames(1)
			fm.information.choose_device(dev_id("G1"))
			fm.information._refresh()
			fm.information.open_sale()
		"FLOW-ACTIVATE":
			fm.information_buttons["region"].pressed.emit()
			await still_frames(1)
			fm.information.show_region("F02")
			fm.information.activate_card("F02")
		"LAY-01", "LAY-02", "LAY-04", "LAY-07", "LAY-08":
			fm._open_layout()
			await still_frames(2)
			var d = fm.layout_dlg
			if pid == "LAY-01":
				# R5: the design state — 风力发电机 chosen in the draft, its legal anchors marked.
				d.dmenu.button("G1").pressed.emit()
				await still_frames(2)
				fixture += " · draft placing G1"
			if pid in ["LAY-04", "LAY-07", "LAY-08"]:
				d.name_edit.text = "演示布局"
				d._on_save(false)
				fixture += " · blueprint saved"
				if pid == "LAY-08":
					d.bp_list.select(0); d._on_pick(0)
					d._on_delete()
			if pid in ["LAY-02", "LAY-07"]:
				# A draft edit: remove C1 from the draft (a sale line in the quote).
				for i in d.items.size():
					if d.items[i]["kind"] == "C1":
						d.sel = i + 1
				d._remove_selected()
				fixture += " · draft without C1"
				if pid == "LAY-02":
					d._on_apply()
				else:
					d.bp_list.select(0); d._on_pick(0)
					d._on_load()
	await still_frames(3)
	return fixture


## SET-AUTO / SET-DAY show day (auto at 06:10 operating time / manual day) and SET-NIGHT night by
## definition; every A page is taken by day (auto) and by night (manual --theme=night).
func page_themes(pid: String) -> Array:
	match pid:
		"SET-AUTO", "SET-DAY": return ["day"]
		"SET-NIGHT": return ["night"]
	return ["day", "night"]


func case_shots() -> void:
	begin("R3S1-shots")
	var list: Array = (PAGES + PAGES_S4) if not only_pages.is_empty() else (PAGES_S4 if pageset == "s4" else PAGES)
	for pid in list:
		if not only_pages.is_empty() and not pid in only_pages:
			continue
		for win in A1_WINDOWS:
			if not only_wins.is_empty() and not win.x in only_wins:
				continue
			for pct in ([100] if quick else A1_SCALES):
				if not only_scales.is_empty() and not pct in only_scales:
					continue
				for theme_ in (["day"] if quick else page_themes(pid)):
					if not only_themes.is_empty() and not theme_ in only_themes:
						continue
					var fixture: String = await stage_page(pid, win, pct, theme_)
					await still_frames(3)
					var tag := "%s-%dx%d-%d-%s" % [pid, win.x, win.y, pct, theme_]
					shot_checks(tag, pid)
					_r9g4_measure(tag, pid)
					await _r9g5_measure(tag, pid)
					# R9g-2 (R9d4 §1.3): high-zoom build cards keep their 80 / 88 band (a wrapping label once made them 200+).
					if fm._hz_applied > 0 and fm.menu.visible and not fm.menu._buttons.is_empty():
						var fc: Control = fm.menu._buttons[fm.cat.kind_order[0]]
						ok(tag + ": high-zoom build card height 80 / 88 (no runaway wrap)", fc.size.y <= (88 if fm._hz_applied == 150 else 80) + 8.0, fc.size)
					var rec: Dictionary = await shot(tag)
					_r9g14b4_after_shot(tag, pid, rec)
					_r9g14b5_after_shot(tag, pid, rec)
					if pid == "A-01":
						eq(tag + ": declared ten online seconds", fm.session.world["t"], 10)
						eq(tag + ": declared online fixture has no offline report", fm.session.world.get("last_report"), null)
						eq(tag + ": declared ten-second income window", fm.overview.data["income"]["n"], 10)
						eq(tag + ": declared ten-second income total", fm.overview.data["income"]["total_uC"], "12000000")
					eq(tag + ": actual UI setting matches requested", rec["actual_ui_percent"], pct)
					rec.merge({"page": pid, "window": [win.x, win.y], "ui_percent": pct, "theme": fm.view.art_theme,
						"theme_mode": fm._theme_mode_now(), "theme_source": fm.settings_theme_source, "fixture": fixture,
						"state": fm.session.state, "world_t": fm.session.world.get("t"), "save_seq": fm.session.last_saved_seq,
						"income": fm.overview.data.get("income", {}).duplicate() if not fm.session.world.is_empty() else {},
						"chain": fm.chain_status.text, "camera": fm.view.camera_model.duplicate() if fm.view != null else {},
						"rects": _shell_rects(),
						"draft_camera": fm.layout_dlg.dview.camera_model.duplicate() if fm.layout_dlg != null and fm.layout_dlg.visible else {}}, true)
					eq(tag + ": theme as requested", fm.view.art_theme, theme_)
					await unmount_fm()
					_release_holder()


## Layout checks of the R3 shell in the current state: bars / columns inside the window, R3 cards inside
## the inspector and not overlapping, every visible text of the top bar / status bar / inspector fits.
func shot_checks(tag: String, pid: String) -> void:
	var win := Rect2(Vector2.ZERO, Vector2(vp.size)).grow(0.5)
	for n in ["Root/TopBar", "Root/StatusBar"]:
		ok(tag + ": " + n + " inside the window", win.encloses(fm.get_node(n).get_global_rect()), fm.get_node(n).get_global_rect())
	var roots: Array = [["topbar", fm.get_node("Root/TopBar")], ["status", fm.get_node("Root/StatusBar")]]
	if fm.inspector.visible:
		ok(tag + ": inspector inside the window", win.encloses(fm.inspector.get_global_rect()), fm.inspector.get_global_rect())
		roots.append(["inspector-footer", fm.inspector_footer])
		if fm.overview.visible:
			var cards: Array = [fm.overview.end_card, fm.overview.round_card, fm.overview.next_card, fm.overview.income_card,
				fm.overview.path, fm.overview.summary_card].filter(func(c): return c.visible)
			# Cards inside the overview viewport while unscrolled (the first three are the A-01 screen).
			var ov: Rect2 = fm.overview.get_global_rect().grow(0.5)
			var first: Control = cards[0]
			ok(tag + ": first card fully visible", ov.encloses(first.get_global_rect()), [first.name, first.get_global_rect(), ov])
			ok(tag + ": R3 cards do not overlap", _disjoint(cards.map(func(c): return c.get_global_rect())))
			if fm.overview.path.visible: ok(tag + ": path nodes do not overlap", _disjoint(fm.overview.path.nodes.map(func(n): return n.get_global_rect())))
			if fm.overview.path.visible: ok(tag + ": path nodes inside the path card", fm.overview.path.nodes.all(func(n): return fm.overview.path.get_global_rect().grow(0.5).encloses(n.get_global_rect())))
			for l in [fm.overview.income_value, fm.overview.total_value, fm.overview.income_caption, fm.overview.total_caption, fm.overview.title]:
				ok(tag + ": %s unclipped" % l.name, unclipped(l), [l.text, l.size, l.get_combined_minimum_size()])
		if fm.panel.visible and fm.panel.foot_card.visible:
			ok(tag + ": 底座占地 card inside the inspector", fm.inspector.get_global_rect().grow(0.5).encloses(fm.panel.foot_card.get_global_rect()))
	if fm.information.visible:
		info_checks(tag, pid)
		roots.append(["page", fm.information])
	# S4 dialogs / overlays: the box inside the window and its texts fitting.
	for pair in [["confirm", fm.confirm], ["history", fm.history], ["help", fm.help_panel], ["layout", fm.layout_dlg],
			["layout-ask", fm.layout_dlg.ask], ["page-confirm", fm.information.confirmation], ["results", fm.recovery_results]]:
		var o = pair[1]
		if o != null and o.is_visible_in_tree() and o.get("box") != null:
			ok(tag + ": %s box inside the window" % pair[0], win.encloses(o.box.get_global_rect()), o.box.get_global_rect())
			# Buttons outside scroll areas (scrolled lists are checked by their own runners, e.g. ft07ui D05).
			for b in o.box.find_children("*", "Button", true, false):
				if b.is_visible_in_tree() and not _in_scroll(b, o.box):
					ok(tag + ": %s %s inside the box" % [pair[0], b.name], o.box.get_global_rect().grow(0.5).encloses(b.get_global_rect()), b.get_global_rect())
			# The draft modal (its one-line draft menu and side list) has the ft07ui D05 fit checks.
			if not pair[0] in ["page-confirm", "layout"]:
				roots.append([pair[0], o.box])
	flow_checks(tag, pid)
	text_audit(tag, roots)
	if pid.begins_with("SET-"):
		ok(tag + ": settings box inside the window", win.encloses(sp().box.get_global_rect()), sp().box.get_global_rect())
		for b in sp().scale_buttons.values() + sp().theme_buttons.values() + [sp().defaults_btn, sp().close_btn]:
			ok(tag + ": settings %s inside the window" % b.name, win.encloses(b.get_global_rect()), b.get_global_rect())
	# No debug text in the shell: the hover / notice lines carry no script or engine noise.
	for l in [fm.notice_label, fm.hover_label]:
		ok(tag + ": no debug text in %s" % l.name, not l.text.contains("ERROR") and not l.text.contains("res://"), l.text)


static func _in_scroll(n: Node, stop: Node) -> bool:
	var p := n.get_parent()
	while p != null and p != stop:
		if p is ScrollContainer: return true
		p = p.get_parent()
	return false


## S4 help / progress / flow / layout pages: the design state is the one shown.
func flow_checks(tag: String, pid: String) -> void:
	_r9g14b3_shot_checks(tag, pid)
	_r9g14b4_shot_checks(tag, pid)
	_r9g14b5_shot_checks(tag, pid)
	_r9g14b6_shot_checks(tag, pid)
	_r9g14b7_shot_checks(tag, pid)
	if pid.begins_with("H") and pid.length() == 3 and fm.ui_scale == 1.0:
		# R4 (P3): the topic list fits beside the footer at 100 % (no scroll bar), however many anchors.
		ok(tag + ": help topic list without a scroll bar at 100 %", not fm.help_panel.list_scroll.get_v_scroll_bar().visible)
	if pid.begins_with("H") and pid.length() == 3:
		eq(tag + ": help topic and R3 footer", [fm.help_panel.visible, fm.help_panel.topic, fm.help_panel.close_btn.text, fm.help_panel.seen_btn.text], [true, pid, "返回来源页面", "标记已阅读"])
		return
	match pid:
		"SYS-PROGRESS":
			ok(tag + ": progress cards + saved list", fm.history.visible and fm.history.stats_box.visible and fm.history.stats_box.get_child_count() == 2 and fm.history.info.text.contains("成就（已保存"), fm.history.info.text)
		"SYS-PROGRESS-DONE":
			# R9g-2 (R9d4 §1.3): no completion card on the map; it waits behind the 通知 entry (unread dot + tooltip).
			ok(tag + ": completion waiting behind 通知 (no map card)", not fm.completion_bar.is_visible_in_tree() and fm.completion_label.text.contains("A01")
				and fm.top_notify_btn.get_node("UnreadDot").visible and fm.unread_notice.contains("A01"), fm.completion_label.text)
		"FLOW-END":
			eq(tag + ": end-round confirmation", [fm.confirm.visible, fm.confirm.title.text, fm.confirm.cancel_btn.text, fm.confirm.ok_btn.text], [true, "结束本轮 · 明确清除与保留", "返回", "确认结束本轮"])
		"FLOW-UPGRADE":
			eq(tag + ": upgrade confirmation, unavailable before T1-01", [fm.confirm.visible, fm.confirm.title.text, fm.confirm.ok_btn.disabled], [true, "G1 · 单座升级确认", true])
		"FLOW-REPAIR", "FLOW-ACTIVATE":
			# R9g14 (C2-FLOW-REPAIR-MONEY): the confirm button draws prefix + coin icon + amount (text kept).
			var cb = fm.confirm.ok_btn if pid == "FLOW-REPAIR" else fm.information.confirmation.ok_btn
			ok(tag + ": R9g14 confirm button coin + amount", cb.get("amount") != "" and cb.text.ends_with(cb.get("amount") + " 金币") and cb.get_theme_color("font_color").a == 0.0, [cb.text, cb.get("prefix"), cb.get("amount")])
	match pid:
		"FLOW-REPAIR":
			ok(tag + ": heat repair confirmation with its price", fm.confirm.visible and fm.confirm.title.text.begins_with("热损坏 · 热修确认") and fm.confirm.ok_btn.text.begins_with("确认热修 · "), fm.confirm.title.text)
		"FLOW-CANCEL-REPAIR":
			ok(tag + ": cancel repair confirmation (继续维修 / 确认取消维修)", fm.confirm.visible and fm.confirm.title.text.begins_with("取消维修确认") and fm.confirm.cancel_btn.text == "继续维修", [fm.confirm.title.text, fm.confirm.cancel_btn.text])
		"FLOW-SELL":
			ok(tag + ": sale confirmation", fm.information.confirmation.visible and fm.information.confirmation.title.text.begins_with("出售设备确认"), fm.information.confirmation.title.text)
		"FLOW-ACTIVATE":
			ok(tag + ": enable confirmation", fm.information.confirmation.visible and fm.information.confirmation.title.text == "场地启用确认 · F02 河湾工厂", fm.information.confirmation.title.text)
		"FLOW-RECOVERY":
			ok(tag + ": offline result card", fm.recovery_results.visible, fm.session.state)
		"LAY-01":
			var d = fm.layout_dlg
			ok(tag + ": draft modal with the draft path", d.visible and d.draft_path.model.size() == 6 and d.subtitle.text.contains("未应用"))
			# R5 (AC-R3-02): two-line cards, resident legal ✓ by the draft rule, purchase / balance, forecast.
			var m1: Dictionary = d.dmenu.card_model("G1")
			ok(tag + ": draft menu = R3 two-line cards in draft mode", d.dmenu.r3 and d.dmenu.draft and m1.get("state") == "可规划" and m1.get("selected", false), m1)
			var marks: Array = d.dview.build_marks
			var all_legal := not marks.is_empty()
			for c in marks:
				all_legal = all_legal and d._reasons(-1, {"kind": "G1", "x": c.x, "y": c.y, "rot": d.dinput.rot}).is_empty()
			ok(tag + ": resident ✓ only on draft-legal anchors", all_legal, marks.size())
			var f: Dictionary = d.forecast
			ok(tag + ": forecast of the draft (demo-8: 24 E/s generated and sold, 1.20 金币/s)", f.get("gen_mE") == 24000 and f.get("sold_mE") == 24000 and f.get("income_uC") == 1200000, f)
			ok(tag + ": forecast is labelled as not settled", d.fc_note.text.contains("预测不等于结算"), d.fc_note.text)
			eq(tag + ": purchase / balance rows", [d.buy_rows["counts"]["value"].text, d.buy_rows["spend"]["value"].text, d.buy_rows["refund"]["value"].text], ["保留 8 · 新增 0 · 出售 0", "0", "0"])
			lay01_checks(tag, d)
		"LAY-02":
			ok(tag + ": apply quote confirmation", fm.layout_dlg.ask.visible and fm.layout_dlg.ask.title.text.begins_with("布局报价 · 二次确认") and fm.layout_dlg.ask.cancel_btn.text == "返回草稿", fm.layout_dlg.ask.title.text)
		"LAY-04":
			ok(tag + ": blueprint saved, game unchanged", fm.layout_dlg.bp_msg.text.begins_with("图纸已保存") and fm.layout_dlg.bp_msg.text.contains("游戏未改变"), fm.layout_dlg.bp_msg.text)
		"LAY-07":
			ok(tag + ": load over the edited draft asks first", fm.layout_dlg.ask.visible and fm.layout_dlg.ask.title.text == "载入图纸到草稿", fm.layout_dlg.ask.title.text)
		"LAY-08":
			eq(tag + ": delete confirmation", [fm.layout_dlg.ask.visible, fm.layout_dlg.ask.title.text, fm.layout_dlg.ask.cancel_btn.text, fm.layout_dlg.ask.ok_btn.text], [true, "删除图纸确认", "保留图纸", "确认删除图纸"])


## R9g14: page titles (AUTHORING 页名), T1-00 初始科技 and the coin-drawn money rows, every captured variant.
func _r9g14_info_checks(tag: String, pid0: String) -> void:
	var p = fm.information
	var want := {"RES-LIST": "研究 · 列表", "RES-DETAIL": "研究 · 详情", "RES-LOCKED": "研究 · 锁定", "RES-ALERT": "研究 · 告警", "DEV-LIST": "设备 · 列表",
		"DEV-EMPTY": "设备 · 空态", "OPS-LIST": "运营 · 列表", "OPS-DETAIL": "运营 · 详情", "OPS-ALERT": "运营 · 告警"}
	if want.has(pid0):
		eq(tag + ": R9g14 page title", p.page_title.text, want[pid0])
	_r9g14b2_info_checks(tag, pid0)
	_r9g14b3_info_checks(tag, pid0)
	_r9g14b4_info_checks(tag, pid0)
	if pid0 in ["RES-LIST", "RES-ALERT"]:
		ok(tag + ": R9g14 T1-00 card 初始科技", p.research_cards["T1-00"]["info"].text.ends_with(" · 初始科技"), p.research_cards["T1-00"]["info"].text)
	var money: Array = []
	if pid0 == "REG-DETAIL": money = [p.rd_rows["c"]]
	if pid0 == "REG-LOCKED": money = [p.rd_rows["b"], p.rd_rows["c"], p.rd_sub]
	if pid0.begins_with("OPS-"): money = [p.cash_rows["coins"], p.ops_rows["p0"]]
	for l in money:
		var m := _coin_drawn(l)
		ok(tag + ": R9g14 coin icon + value " + l.name, m["money_label"] and m["plain_hidden"] and m["text"].contains(" 金币") and not m["drawn"].contains("金币"), m)


## S4 information page: inside the chrome (below the top bar, right of the rail, above the status bar),
## header / tabs / Back inside it, and the page-specific content of the design state.
func info_checks(tag: String, pid: String) -> void:
	var p = fm.information
	var r: Rect2 = p.get_global_rect()
	var pid0: String = S2_ALIAS.get(pid, pid)
	ok(tag + ": page below the top bar / above the status bar / right of the rail",
		absf(r.position.y - fm.get_node("Root/TopBar").get_global_rect().end.y) < 1 and absf(r.end.y - fm.get_node("Root/StatusBar").get_global_rect().position.y) < 1
		and absf(r.position.x - fm.nav_rail.get_global_rect().end.x) < 1, [r, fm.nav_rail.get_global_rect()])
	for c in [p.back, p.page_title, p.nav[p.page]]:
		ok(tag + ": %s inside the page" % c.name, r.grow(0.5).encloses(c.get_global_rect()), c.get_global_rect())
	eq(tag + ": page", p.page, INFO_PAGES.get(pid0, p.page))
	_r9g14_info_checks(tag, pid0)
	match pid0:
		"REG-LIST":
			ok(tag + ": six map cards, grid shown", p.region_grid.visible and p.region_cards.size() == 6 and not p.region_view.visible)
			eq(tag + ": card actions (enabled → 进入区域, else 查看条件)", [p.region_cards["F01"]["button"].text, p.region_cards["F02"]["button"].text], ["进入区域", "查看条件"])
		"REG-DETAIL":
			ok(tag + ": detail with next expansion", p.region_view.visible and p.page_title.text.ends_with("区域详情") and p.rd_expand.visible and not p.rd_expand.disabled, p.rd_rows["b"].text)
		"REG-LOCKED":
			ok(tag + ": 启用条件 with every reason and the shortfall", p.page_title.text.ends_with("启用条件") and p.rd_enable.disabled and p.rd_reasons.visible and p.rd_rows["c"].text.contains("缺"), [p.rd_reasons.text, p.rd_rows["c"].text])
		"OPS-LIST", "OPS-DETAIL", "OPS-ALERT":
			eq(tag + ": six flow nodes", p.ops_path.model.size(), 6)
			eq(tag + ": auto maintenance unavailable before T2-01", [p.operation_buttons["auto_maint"].text, p.operation_buttons["auto_maint"].disabled], ["自动维护（不可用）", true])
			ok(tag + ": risk alert only with a risk device", p.alert_box.visible == (pid0 == "OPS-ALERT"), p.alert_title.text)
		"RES-LIST":
			ok(tag + ": 16 tech cards", p.research_grid.visible and p.research_cards.size() == 16)
		"RES-DETAIL", "RES-LOCKED":
			ok(tag + ": detail, research unavailable with reasons", p.research_view.visible and p.research_go.disabled and p.rs_reasons.visible, p.rs_reasons.text)
		"RES-ALERT":
			ok(tag + ": save fault alert", p.alert_box.visible and p.alert_title.text == "研究结果尚未保存" and fm.session.state == "halted", p.alert_title.text)
		"DEV-LIST":
			ok(tag + ": eight rows, no detail card", p.device_buttons.size() == 8 and not p.dev_card.visible)
		"DEV-DETAIL":
			ok(tag + ": detail card, upgrade unavailable before T1-01", p.dev_card.visible and p.device_actions["upgrade"].text == "逐座升级（不可用）", p.dev_rows["upgrade"].text)
		"DEV-ALERT":
			ok(tag + ": heat-broken alert, 热修… action", p.alert_box.visible and p.alert_title.text.begins_with("热损坏") and p.device_actions["repair"].text == "热修…", p.alert_title.text)
		"DEV-EMPTY":
			ok(tag + ": empty state with 去建造", p.dev_empty.visible and p.dev_empty_title.text == "本场还没有设备" and p.dev_empty_btn.text == "去建造", p.dev_empty_body.text)


# ---------------------------------------------------------------- R2 (release-quality fixes)


## R2 fixes: C-01 archive failure notice by the real result, C-02 no extra ring on a merged badge, N-01 the
## device-page empty detail uses only glyphs the UI font has, T-08 neutral title (asserted in case_s2_pages).
func case_r2() -> void:
	begin("R3R2-fixes")
	var src := "/x/EnergyFactoryFormalF1"
	var bk := src + "-backup-20261101-120000"
	var n1: String = FormalMain.archive_failure_notice({"ok": false, "backup": bk, "error": "无法把存档目录改名为备份目录"}, src, false, true)
	ok("C-01 rename failed: old save still in place, folder names only", n1.contains("旧档仍在原位置 EnergyFactoryFormalF1") and not n1.contains("/x/"), n1)
	var n2: String = FormalMain.archive_failure_notice({"ok": false, "backup": bk, "error": "无法创建新存档目录"}, src, false, true)
	ok("C-01 new dir failed, rolled back: old save in place", n2.contains("旧档仍在原位置") and not n2.contains("备份目录 "), n2)
	var n3: String = FormalMain.archive_failure_notice({"ok": false, "backup": bk, "error": "无法创建新存档目录，且旧档放回失败（旧档在 %s，未删除）" % bk}, src, true, false)
	ok("C-01 roll-back failed: says the old save is in the backup folder, never 'untouched'", n3.contains("旧档在备份目录 EnergyFactoryFormalF1-backup-20261101-120000")
		and not n3.contains("未改动") and not n3.contains("/x/"), n3)
	var t_: String = InfoTextS.device(cat, eco, {}, {}, {})[0]
	ok("N-01 empty device detail text has no 稳 (missing in the UI font)", not t_.contains("稳"), t_)
	# C-02: two heat-broken G1 merged in the far view, one selected: the frame only.
	var w := demo_world()
	w = Commands.build(cat, w, "F01", "G1", 2, 4, 0)["world"]
	for d in w["devices"]:
		if d["kind"] == "G1":
			d["status"] = "heat_broken"; d["life_ms"] = 0; d["heat_mH"] = 150000; d["gen_on"] = false
	await mount_world("r2-agg", w)
	fm.h_select(dev_id("G1"))
	fm.view.basis.zi = -1
	fm.view.basis.fit = 30
	fm.view.basis.clamp_to(fm.view.map_rect())
	fm.view.queue_redraw()
	await still_frames(2)
	var merged := false
	for g in fm.view.status_groups():
		if g["ids"].size() > 1 and fm.selected in g["ids"]: merged = true
	ok("C-02 fixture: the selected device is in a merged badge", merged)
	ok("C-02 the selection frame is still drawn", not fm.view.selection_model.is_empty())
	# R4 (P3): selection-panel notices keep their text clear of the accent bar of the notice art.
	# R9c (R9d3 §2.3): the warning sits in its own padded box inside the params card.
	ok("R4 warning / problem notices have a left text margin", fm.panel.warn_box.get_theme_stylebox("panel").content_margin_left >= 8 * fm.ui_scale
		and fm.panel.problems.get_theme_stylebox("normal").content_margin_left >= 12 * fm.ui_scale)
	# A result line of an earlier page visit is not shown when a page is opened again.
	fm.information_buttons["operations"].pressed.emit()
	await still_frames(1)
	fm.information.message.text = "本场设置已保存"
	fm.information.close()
	fm.information_buttons["research"].pressed.emit()
	await still_frames(1)
	ok("R2 reopening a page clears the old result line", fm.information.message.text == "" and not fm.information.message.visible, fm.information.message.text)
	fm.information.close()
	ok("C-02 FieldView has no selection-ring drawing on badges", not FileAccess.get_file_as_string("res://src/formal/ui/field_view.gd").contains("selected in g[\"ids\"]"))
	await unmount_fm()


# ---------------------------------------------------------------- S5a (Chinese acceptance probes)


## S5a: verification probes for the open items of design-chinese-s1-s3.md (ZH-05/06 G1 four rotations and
## occlusion, ZH-07 / C-02 aggregated badge ring, ZH-10 / C-05 T-06 short / long text, C-03 initial G1
## clip). Known open items are RECORDED (r3_records "zh"), not asserted; only invariants that must hold
## (actions inside the window, last line reachable) are checks. Nothing in the product changes.
const ZH_COMBOS := [[Vector2i(1280, 720), 100], [Vector2i(1280, 720), 150], [Vector2i(1920, 1080), 100]]


func case_zh() -> void:
	begin("R3S5a-ZH")
	# ZH-05 / ZH-06: two G1 one row apart at the same rotation; the back one selected.
	for rot in 4:
		for combo in ZH_COMBOS:
			for theme_ in ["day", "night"]:
				var w := demo_world()
				for y in [4, 5]:
					var r: Dictionary = Commands.build(cat, w, "F01", "G1", 2, y, rot)
					ok("fixture G1 (2,%d) r%d" % [y, rot], r["ok"], r.get("reasons"))
					w = r["world"]
				var tag := "ZH-G1-R%d-%dx%d-%d-%s" % [rot, combo[0].x, combo[0].y, combo[1], theme_]
				await mount_world("zh-" + tag, w, combo[0], combo[1], [] if theme_ == "day" else ["--theme=night"])
				var back_id := 0
				var front_id := 0
				for d in fm.session.world["devices"]:
					if d["kind"] == "G1" and d["x"] == 2 and d["y"] == 4: back_id = d["id"]
					if d["kind"] == "G1" and d["x"] == 2 and d["y"] == 5: front_id = d["id"]
				fm.h_select(back_id)
				await still_frames(3)
				var om := {}
				for e in fm.view.occlusion_model:
					om[e["id"]] = e
				var cell := Rect2(fm.view.basis.cell_rect(2, 4))
				eq(tag + ": selection frame is the 1x1 cell of the selected G1", fm.view.selection_model.get("cells", []), [Vector2i(2, 4)])
				ok(tag + ": selected G1 drawn whole", om.get(back_id, {}).get("base_alpha", 0.0) == 1.0 and om.get(back_id, {}).get("upper_alpha", 0.0) == 1.0, om.get(back_id))
				var spr: Rect2 = fm.view.sprite_rect("G1", 2, 4, rot)
				r3_records.append({"zh": "G1-rotation", "tag": tag, "rot": rot, "front": om.get(front_id, {}), "back": om.get(back_id, {}),
					"frame": [fm.view.selection_model["box"].position, fm.view.selection_model["box"].size], "cell": [cell.position, cell.size],
					"sprite": [spr.position, spr.size], "map": [Vector2(fm.view.map_rect().position), Vector2(fm.view.map_rect().size)]})
				var metadata: Dictionary = await shot(tag)
				eq(tag+": ZH UI metadata distinguishes setting from type scale",[metadata["requested_ui_percent"],metadata["actual_ui_percent"],metadata["ui_percent"]],[combo[1],combo[1],combo[1]])
				eq(tag+": ZH typography ratio",metadata["typography_scale"],{100:1.0,150:9.0/7.0}[combo[1]])
				eq(tag+": ZH map zoom is actual camera",metadata["map_zoom_percent"],fm.view.basis.zoom_pct())
				await unmount_fm()
	# ZH-07 / C-02: two heat-broken generators whose badges merge in the far view; one of them selected.
	for theme_ in ["day", "night"]:
		var w2 := demo_world()
		var r2: Dictionary = Commands.build(cat, w2, "F01", "G1", 2, 4, 0)
		w2 = r2["world"]
		for d in w2["devices"]:
			if d["kind"] == "G1":
				d["status"] = "heat_broken"; d["life_ms"] = 0; d["heat_mH"] = 150000; d["gen_on"] = false
		var tag2: String = "ZH-AGG-1280x720-100-" + theme_
		await mount_world("zh-" + tag2, w2, Vector2i(1280, 720), 100, [] if theme_ == "day" else ["--theme=night"])
		fm.h_select(dev_id("G1"))
		fm.view.basis.zi = -1
		fm.view.basis.fit = 30
		fm.view.basis.clamp_to(fm.view.map_rect())
		fm.view.queue_redraw()
		await still_frames(3)
		var ring := false
		var groups: Array = fm.view.status_groups()
		for g in groups:
			if g["ids"].size() > 1 and fm.selected in g["ids"]:
				ring = true
		r3_records.append({"zh": "C-02 aggregated badge ring", "tag": tag2, "groups": groups.map(func(g): return g["ids"]),
			"selected": fm.selected, "selected_in_merged_badge": ring,
			"extra_ring_drawn": ring and FileAccess.get_file_as_string("res://src/formal/ui/field_view.gd").contains("selected in g[\"ids\"]"),
			"frame_drawn": not fm.view.selection_model.is_empty()})
		await shot(tag2)
		await unmount_fm()
	# R9b (R9d §2): G1 badge / +N docked beside the logical base cell — asserted. Cases: normal single state
	# and overheat +N in all four rotations x day / night; three-G1 aggregation, map edges (right / left / bottom)
	# and the selected G1's label T at r0 in both themes.
	for rot in 4:
		for theme_ in ["day", "night"]:
			for kase in ["single", "normal", "overheat"]:
				await _badge_case("ZH-G1BADGE-%s-R%d-1280x720-100-%s" % [kase.to_upper(), rot, theme_], rot, theme_, kase, "")
	for theme_ in ["day", "night"]:
		for kase in ["agg3", "edge-right", "edge-left", "edge-bottom", "selected"]:
			await _badge_case("ZH-G1BADGE-%s-R0-1280x720-100-%s" % [kase.to_upper(), theme_], 0, theme_, kase if kase in ["agg3", "selected"] else "normal", kase)
	# A3b missing wide-night rotations: actual heat-broken badge fixture, not normal selection.
	for rot in [1, 2, 3]:
		await _badge_case("ZH-G1BADGE-R%d-1920x1080-100-night" % rot, rot, "night", "normal", "", Vector2i(1920, 1080))
	# ZH-10 / C-05: T-06 short text, a long text (harness: the same dialog with long reason lines), short again.
	for combo in A1_WINDOWS.map(func(v): return v):
		for pct in A1_SCALES:
			var tag3 := "ZH-T06-%dx%d-%d" % [combo.x, combo.y, pct]
			await stage_page("A-09", combo, pct, "day")
			fm.blocked_new_run.pressed.emit()
			await still_frames(3)
			var c = fm.confirm
			var short_bar: bool = c._scroll.get_v_scroll_bar().visible
			var short_lines: Array = Array(c.info.text.split("\n"))
			await shot(tag3 + "-short")
			var long_lines := PackedStringArray(short_lines)
			for i in 40:
				long_lines.append("（验收探针：超长原因/目录名换行）%s" % "存档目录-备份-20261101-120000-".repeat(4))
			c.open(c.tag, c.title.text, long_lines, c.ok_btn.text)
			await still_frames(3)
			var bar = c._scroll.get_v_scroll_bar()
			c._scroll.scroll_vertical = int(bar.max_value)
			await still_frames(2)
			var sr: Rect2 = c._scroll.get_global_rect()
			var last_ok: bool = c.info.get_global_rect().end.y <= sr.end.y + 1.0 or bar.visible
			var win := Rect2(Vector2.ZERO, Vector2(vp.size)).grow(0.5)
			ok(tag3 + ": long text: title, 返回 and confirm inside the window", win.encloses(c.title.get_global_rect()) and win.encloses(c.cancel_btn.get_global_rect()) and win.encloses(c.ok_btn.get_global_rect()), [c.cancel_btn.get_global_rect(), c.ok_btn.get_global_rect()])
			ok(tag3 + ": long text: last line reachable (scrolled to the end or fits)", last_ok and (not bar.visible or c._scroll.scroll_vertical >= int(bar.max_value - bar.page) - 1), [c._scroll.scroll_vertical, bar.max_value, bar.page])
			var long_bar: bool = bar.visible
			var long_max: float = bar.max_value
			var long_page: float = bar.page
			var long_at: int = c._scroll.scroll_vertical
			await shot(tag3 + "-long")
			c.open(c.tag, c.title.text, PackedStringArray(short_lines), c.ok_btn.text)
			await still_frames(3)
			var short_again: bool = c._scroll.get_v_scroll_bar().visible
			eq(tag3 + ": default focus stays on 返回", fm.get_viewport().gui_get_focus_owner(), c.cancel_btn)
			r3_records.append({"zh": "C-05 T-06", "tag": tag3, "short_scrollbar": short_bar, "long_scrollbar": long_bar,
				"short_again_scrollbar": short_again, "long_max": long_max, "long_page": long_page, "long_scrolled_to": long_at})
			await unmount_fm()
			_release_holder()
	# C-03: the initial view of the demo field, G1 sprite top vs the map top.
	for combo in A1_WINDOWS:
		for pct in A1_SCALES:
			await mount_world("zh-c03-%d-%d" % [combo.x, pct], demo_world(), combo, pct, [])
			await still_frames(2)
			var g1: Dictionary = {}
			for d in fm.session.world["devices"]:
				if d["kind"] == "G1": g1 = d
			var spr2: Rect2 = fm.view.sprite_rect("G1", g1["x"], g1["y"], g1["rot"])
			var top: float = float(fm.view.map_rect().position.y)
			# R7a: the VISIBLE top (manifest visible upper bounds over all rotor frames), not the canvas top.
			var vis: Rect2 = fm.view.g1_upper_rect(g1["rot"], spr2)
			r3_records.append({"zh": "C-03 initial G1 clip", "window": [combo.x, combo.y], "ui_percent": pct,
				"sprite_top": spr2.position.y, "map_top": top, "canvas_clipped_px": maxf(0.0, top - spr2.position.y),
				"visible_top": vis.position.y, "visible_clearance_px": vis.position.y - top,
				"clipped_px": maxf(0.0, top - vis.position.y), "sprite_height": spr2.size.y,
				# R9b (R9d §5): the composition measurement — before the first sale the docked new-player strip
				# shortens the net map; B-CAMERA-FIT is reported there (not signed off).
				"camera_fits": fm.view.camera_model.get("fits"), "camera_blocked": fm.view.camera_model.get("blocked", ""),
				"V": fm.view.camera_model.get("V"), "tutorial_card_visible": fm.tutorial_card.is_visible_in_tree()})
			await unmount_fm()


# ---------------------------------------------------------------- S1b (design self-check fixes)


func case_s1b() -> void:
	begin("R3S1b")
	# Right column: title + field name + three cards; the old sections are offstage; footer two keys.
	await mount_world("r3b-col", demo_world())
	await ticks(3)
	var o = fm.overview
	var shown: Array = o.get_node("V").get_children().filter(func(c): return c.visible).map(func(c): return str(c.name))
	eq("right column: header + income / path / summary only", shown.slice(1), ["IncomeCard", "SupplyPath", "SummaryCard"])
	ok("old sections not in the visible right column", not o.offstage.visible and not fm.prio_btn.is_visible_in_tree()
		and not fm.round_btn.is_visible_in_tree() and not fm.operating_feedback.is_visible_in_tree())
	eq("footer two keys", [fm.footer_left_btn.text, fm.footer_right_btn.text, fm.inspector_footer.is_visible_in_tree()], ["查看运营", "扩建土地", true])
	eq("field subtitle: name only (cells in the tooltip)", [o.field_line.text, o.field_line.tooltip_text.contains("可建")], ["平原试验站", true])
	ok("no 本场目标 card on the main screen", not fm.goal_card.is_visible_in_tree())
	# Status bar: flat links without ellipsis; 离线结果 hidden without records; no empty notice box.
	eq("status links", [fm.tutorial_btn.text, fm.help_btn.text, fm.history_btn.text, fm.tutorial_btn.flat], ["教程", "帮助", "通知历史", true])
	eq("离线结果 hidden without records", [fm.recovery_records.is_empty(), fm.recovery_btn.visible], [true, false])
	fm.notice = ""
	fm._refresh_status()
	eq("empty notice: no capsule, key hint shown", [fm.notice_label.visible, fm.key_hint.is_visible_in_tree(), fm.key_hint.text],
		[false, true, "鼠标悬停查看 · M 移动 · R 旋转 · Esc 返回"])
	eq("top bar save: 已保存, generation in the tooltip", [fm.top_save.text, fm.top_save.tooltip_text.contains("第 %d 代" % fm.session.last_saved_seq)], ["已保存", true])
	# 运营 page: the round entry at the bottom (opens the existing confirmation).
	fm._open_information("operations")
	await still_frames(2)
	var rb: Button = fm.information.round_button
	eq("运营 page: 结束本轮… at the bottom", [rb.is_visible_in_tree(), rb.text, rb.disabled], [true, "结束本轮…", false])
	rb.pressed.emit()
	await still_frames(2)
	eq("结束本轮… closes the page and opens the confirmation (two steps)", [fm.information.visible, fm.confirm.visible, fm.confirm_args.get("tag")], [false, true, "new_round"])
	fm.confirm.close()
	await still_frames(1)
	eq("cancel keeps the round", fm.session.world["round_index"], 1)
	# Build: ✓ only on legal anchors (== Commands.placement_reasons empty), no links / name tags.
	fm.nav_build_btn.pressed.emit()
	fm.menu.button("C1").pressed.emit()
	await still_frames(2)
	var marks: Array = fm.view.build_marks.duplicate()
	var bad: Array = []
	for c in marks:
		if not Commands.placement_reasons(cat, fm.session.world, "F01", "C1", c.x, c.y, 0).is_empty():
			bad.append(c)
	var vr: Rect2i = fm.view._visible_range()
	var missed: Array = []
	for y in range(vr.position.y, vr.end.y):
		for x in range(vr.position.x, vr.end.x):
			if Commands.placement_reasons(cat, fm.session.world, "F01", "C1", x, y, 0).is_empty() and not Vector2i(x, y) in marks:
				missed.append(Vector2i(x, y))
	ok("build marks: some legal anchors", not marks.is_empty(), marks.size())
	eq("build marks: every ✓ is a legal anchor, every visible legal anchor has one", [bad, missed], [[], []])
	eq("build: no power links, no overlay tags", [fm.overlay.model.get("links_drawn", true), fm.overlay.model.get("tags", []).size()], [false, 0])
	eq("build footer 取消 / 确认放置; 确认 enabled iff a legal preview exists", [fm.panel.cancel_build_btn.is_visible_in_tree(), fm.panel.confirm_build_btn.is_visible_in_tree(),
		fm.panel.confirm_build_btn.disabled], [true, true, fm.preview.is_empty() or not fm.preview_reasons.is_empty()])
	var a: Vector2i = marks[0]
	fm.view._set_hover(a)
	fm.input.motion(Vector2(fm.view.basis.cell_rect(a.x, a.y).get_center()))
	await still_frames(1)
	ok("legal preview enables 确认放置", not fm.panel.confirm_build_btn.disabled, [fm.preview, fm.preview_reasons])
	var n0: int = fm.session.world["devices"].size()
	fm.panel.confirm_build_btn.pressed.emit()
	await job_idle()
	await still_frames(1)
	var built: Array = fm.session.world["devices"].filter(func(d): return d["kind"] == "C1" and d["x"] == a.x and d["y"] == a.y)
	eq("确认放置 = the same build command at the previewed anchor", [fm.session.world["devices"].size(), built.size()], [n0 + 1, 1])
	fm.panel.cancel_build_btn.pressed.emit()
	await still_frames(1)
	eq("取消 ends building", fm.building_kind(), "")
	# Selection: no overlay node / tag / links; building names hidden by default; footer 移动 / 暂停 / 升级.
	fm.view._set_hover(Vector2i(-1, -1))
	fm.h_select(dev_id("G1"))
	await still_frames(2)
	eq("selected: overlay quiet", [fm.overlay.model.get("nodes_drawn", []), fm.overlay.model.get("tags", []).size(), fm.overlay.model.get("links_drawn", true)], [[], 0, false])
	eq("names hidden by default", fm.view.name_tags, "hover")
	eq("selected footer", [fm.panel.move_btn.text, fm.panel.gen_btn.text, fm.panel.upgrade_btn.is_visible_in_tree(), fm.panel.repair_btn.visible], ["移动", "暂停发电", true, false])
	ok("upgrade: no C on the button, cost in the tooltip", not fm.panel.upgrade_btn.text.contains(" C") and fm.panel.upgrade_btn.tooltip_text.contains("金币"), [fm.panel.upgrade_btn.text, fm.panel.upgrade_btn.tooltip_text])
	await unmount_fm()
	# Tutorial strip on a new save: docked under the map, full width, real copy.
	await mount_world("r3b-tut", World.new_world(cat, A0))
	var tr: Rect2 = fm.tutorial_card.get_global_rect()
	var mr: Rect2 = fm.map_area.get_global_rect()
	ok("tutorial strip under the map, full width", fm.tutorial_card.visible and tr.position.y >= mr.end.y - 0.5 and absf(tr.size.x - mr.size.x) < 1, [tr, mr])
	eq("tutorial strip copy (no GUIDE promise)", [fm.tutorial_card_title.text, fm.tutorial_card.find_child("TutorialStart", true, false).text, fm.tutorial_card.find_child("TutorialSkip", true, false).text],
		["新手教程", "查看入门教程", "跳过"])
	eq("empty field: 等待建造 (neutral)", [fm.chain_status.text, fm.overview.data["path_summary"]["tone"]], ["等待建造", "idle"])
	await unmount_fm()
	# A-11: 本轮状态 / 新一轮 cards from real fields; income "—" (no fake 0).
	var wb := demo_world()
	wb["bankrupt"] = 1
	wb["first_aid_used"] = 1
	await mount_world("r3b-bankrupt", wb)
	var rr: Dictionary = fm.overview.round_rows
	eq("A-11 本轮状态", [rr["coins"].text, rr["income"].text, rr["generator"].text, rr["aid"].text],
		[IncomeSummary.coins_int(Dec.coins_floor_C(World.coins_uC(fm.session.world))), "— /秒", "本轮已停止", "已使用"])
	# R9b (A1-P2-01): a stopped round never asserts a current 运行中 anywhere a generator status is shown.
	var g1b := dev_id("G1")
	eq("A1-P2-01 bankrupt: map tag / device sub / overview list / device table say 本轮已停止",
		[MapOverlay.status_text(World.device(fm.session.world, g1b), World.field_rec(fm.session.world, "F01"), MapOverlay.round_stopped(fm.session.world))[0],
			fm.selected_detail(World.device(fm.session.world, g1b)).get("sub", "本轮已停止").contains("运行中")],
		["本轮已停止", false])
	ok("A1-P2-01 bankrupt: the overview device list has no 运行中", fm.overview.device_list.get_children().all(func(l): return not String(l.get("text")).contains("运行中")),
		fm.overview.device_list.get_children().map(func(l): return l.get("text")))
	await unmount_fm()
	# Bankrupt with a heat-broken generator: the recorded condition is shown as 最后记录, never as current running.
	var wbh := demo_world()
	wbh["bankrupt"] = 1
	for d in wbh["devices"]:
		if d["kind"] == "G1":
			d["status"] = "heat_broken"; d["life_ms"] = 0; d["heat_mH"] = 150000; d["gen_on"] = false
	await mount_world("r9b-bankrupt-heat", wbh)
	eq("A1-P2-01 bankrupt + heat-broken: 本轮已停止 · 最后记录：热损坏", fm.overview.round_rows["generator"].text, "本轮已停止 · 最后记录：热损坏")
	eq("A-11 cards", [fm.overview.round_card.visible, fm.overview.next_card.visible, fm.overview.income_card.visible, fm.overview.next_body.text],
		[true, true, false, "设备与土地将重置；科技、研究点、成就与图纸保留。"])
	await unmount_fm()


# ---------------------------------------------------------------- S1c (build column + G1 projection)


func case_s1c() -> void:
	begin("R3S1c")
	await mount_world("r3c-menu", demo_world())
	var m = fm.menu
	fm.set_build_open(true)
	await still_frames(2)
	eq("heading: 建造 + total count (D3)", m._count.text, "%d 类" % cat.kind_order.size())
	eq("filters 全部 / 发电 / 散热 / 电网 (D1)", m._filter_btns.keys().map(func(f): return m._filter_btns[f].text), ["全部", "发电", "散热", "电网"])
	var roles := {"all": [], "gen": ["generator"], "cool": ["cooler"], "net": ["network"]}
	for f in roles:
		m.set_filter(f)
		await still_frames(1)
		var want: Array = cat.kind_order.filter(func(k): return roles[f].is_empty() or cat.kinds[k]["role"] in roles[f])
		var shown: Array = cat.kind_order.filter(func(k): return m.button(k).visible or m.locked_card(k).visible)
		eq("filter %s = content roles %s" % [f, roles[f]], shown, want)
		eq("count stays the total under %s (D3)" % f, m._count.text, "%d 类" % cat.kind_order.size())
	m.set_filter("all")
	# D2 / D6: second line and tooltip.
	eq("G4 locked: 2×2 · 3格 · 需 T2-00 (D2)", m.card_model("G4").get("line2"), "1,400 · 2×2 · 3格 · 需 T2-00")
	ok("unlocked tooltip says the map ✓ decides the spot (D6)", m.button("G1").tooltip_text.contains("落点以地图上的 ✓ 为准"), m.button("G1").tooltip_text)
	eq("no design annotation in the column (D5)", m.find_children("*", "Label", true, false).filter(func(l): return l.text.contains("两行卡片")).size(), 0)
	# D4: the building kind hidden by the filter keeps building and is named.
	m.button("G1").pressed.emit()
	await still_frames(1)
	m.set_filter("net")
	await still_frames(1)
	eq("D4: still building G1 under 电网, named", [fm.building_kind(), m._hidden_note.visible, m._hidden_note.text], ["G1", true, "正在建造：风力发电机（不在当前分类）"])
	m.set_filter("all")
	await still_frames(1)
	ok("D4: note gone when shown again", not m._hidden_note.visible)
	# Scroll reaches the last card.
	var last: Button = m.locked_card(cat.kind_order.back()) if m.locked_card(cat.kind_order.back()).visible else m.button(cat.kind_order.back())
	m._scroll.ensure_control_visible(last)
	await still_frames(2)
	ok("list scrolls to the last card", m._scroll.get_global_rect().grow(0.5).encloses(last.get_global_rect()), [last.get_global_rect(), m._scroll.get_global_rect()])
	# 结束建造（Esc）: always shown; ends building, then collapses the column.
	ok("结束建造 shown while building", m._end.is_visible_in_tree())
	m._end.pressed.emit()
	await still_frames(1)
	eq("结束建造: building ended and the column collapsed", [fm.building_kind(), fm.menu.visible], ["", false])
	fm.set_build_open(true)
	await still_frames(1)
	ok("结束建造 shown with the column open and nothing built", m._end.is_visible_in_tree())
	m._end.pressed.emit()
	await still_frames(1)
	eq("结束建造 without building collapses the column", fm.menu.visible, false)
	# G1 projection: the drawn base centre sits on the logical cell centre (all rotations); the preview
	# and the selection frame are that cell. Footprint unchanged (1x1).
	var v = fm.view
	var bad: Array = []
	for rot in 4:
		var r: Rect2 = v.sprite_rect("G1", 2, 2, rot)
		var base: Vector2 = r.position + v.G1_BASE[rot % 2] * v.art_scale()
		var cc: Vector2 = Rect2(v.basis.cell_rect(2, 2)).get_center()
		if base.distance_to(cc) > 1.5:
			bad.append([rot, base, cc])
	eq("G1 base on the logical cell centre, r0..r270", bad, [])
	eq("G1 footprint still 1x1", World.placed_cells(cat, "G1", 2, 2, 0), [Vector2i(2, 2)])
	fm.h_select(dev_id("G1"))
	await still_frames(2)
	var sel: Dictionary = v.selection_model
	var base0: Vector2 = v.sprite_rect("G1", 2, 2, 0).position + v.G1_BASE[0] * v.art_scale()
	ok("selection frame contains the drawn base", sel["box"].grow(1.0).has_point(base0), [sel["box"], base0])
	# R9a (R9d §3): the one drawn G1 frame is the base frame S; the label T sits 4 px under S (first rule).
	ok("footprint tag under the base frame S", sel["tag_box"].position.y >= sel["frame"].end.y + 3.5, [sel["tag_box"], sel["frame"]])
	for zi in GridBasis.ZOOMS.size():
		v.basis.zi = zi
		v.queue_redraw()
		await still_frames(2)
		var L := Rect2(v.basis.cell_rect(2, 2))
		var want := Rect2(L.position + Vector2(0.26 * L.size.x, 0.38 * L.size.y), Vector2(0.55 * L.size.x, 0.20 * L.size.y))
		var S: Rect2 = v.selection_model["frame"]
		var zp: int = GridBasis.ZOOMS[zi]
		ok("R9a §3 S = L + (0.26, 0.38) x (0.55, 0.20) within 1 px @%d%%" % zp, S.position.distance_to(want.position) <= 1.0 and S.size.distance_to(want.size) <= 1.0, [S, want])
		eq("R9a §3 logical footprint unchanged @%d%%" % zp, [v.selection_model["cells"], v.selection_model["box"]], [[Vector2i(2, 2)], L.grow(-1.0)])
		var U: Rect2 = v.g1_upper_rect(0, v.sprite_rect("G1", 2, 2, 0))
		var T: Rect2 = v.selection_model["tag_box"]
		ok("R9a §3 label clear of S and of the visible tower (4 px) @%d%%" % zp, T.size == Vector2.ZERO or (not T.intersects(S.grow(3.9)) and not T.intersects(U.grow(3.9))), [T, S, U])
		eq("R9a §3 stroke round(2 x UI scale)", v.g1_frame_width(), float(roundi(2.0 * v.ui_scale)))
	v.basis.zi = 0
	v.queue_redraw()
	await still_frames(1)
	await unmount_fm()


# ---------------------------------------------------------------- S1d (P2 look)


func case_s1d() -> void:
	begin("R3S1d")
	for rot in 4:
		eq("R9d5 rotation display %d" % rot, preload("res://src/formal/ui/layout_dialog.gd")._at({"x": 2, "y": 2, "rot": rot}), "C3 · 朝向 %d°" % (rot * 90))
	await mount_world("r9d5-six-tab-rescale", terrain_world())
	var before_scale: Dictionary = fm.session.world.duplicate(true)
	for pct in [150, 100, 125, 150, 100]:
		fm.set_ui_scale(pct / 100.0)
		await still_frames(5)
		eq("six tabs: toolbar remains52 at %d" % pct, fm.map_tools.size.y, 52.0)
		eq("six tabs: tutorial remains116 at %d" % pct, fm.tutorial_card.size.y, 116.0)
		eq("six tabs: no hidden field at %d" % pct, fm.field_tabs.get_children().filter(func(c): return c is Button and c.is_visible_in_tree()).size(), 6)
		for b in fm.field_tabs.get_children():
			ok("six tabs: %s fully visible at %d" % [b.name,pct], fm.field_tabs_box.get_global_rect().encloses(b.get_global_rect()), b.get_global_rect())
		_camera_checks("rescale %d" % pct, "F01", fm.view)
		eq("UI scale does not mutate world", fm.session.world, before_scale)
	await unmount_fm()
	for win in A1_WINDOWS:
		await mount_world("r3d-%d" % win.x, demo_world(), win, 100)
		var want: int = 330 if win.x < 1600 else 370
		eq("%d: inspector width from the R3 mockups" % win.x, fm.inspector.size.x, float(want))
		await unmount_fm()
	await mount_world("r3d-shell", demo_world())
	var single_before: Dictionary = fm.session.world.duplicate(true)
	for pct in [150, 100, 125, 150, 100]:
		fm.set_ui_scale(pct / 100.0)
		await still_frames(5)
		eq("single field rescale %d: glyph size preserved" % pct,fm.field_title.get_theme_font_size("font_size"),{100:14,125:16,150:18}[pct])
		eq("single field rescale %d: toolbar52" % pct,fm.map_tools.size.y,52.0)
		if pct>100:
			eq("single field rescale %d: row24" % pct,fm.tool_info_row.size.y,24.0)
			eq("single field rescale %d: info44" % pct,fm.tool_info.size.y,44.0)
			eq("single field rescale %d: top4" % pct,fm.tool_info.global_position.y-fm.map_tools.global_position.y,4.0)
		else:
			# R9g14b6: was == get_theme_default_font() (R3.bold returned it); the title is the 600 role = R3.bold (Medium).
			eq("single field rescale100: restore normal font",fm.field_title.get_theme_font("font"),R3S.bold(fm.get_theme_default_font()))
		ok("single field rescale %d: full title frame" % pct,fm.field_tabs_box.get_global_rect().encloses(fm.field_title.get_global_rect()),fm.field_title.get_global_rect())
		eq("single field rescale %d: unchanged world" % pct,fm.session.world,single_before)
	eq("brand: icon + two lines", [fm.brand_box.visible, fm.brand_icon.texture != null, fm.top_title.get_parent() == fm.top_sub.get_parent()], [true, true, true])
	ok("chips: thin-bordered R3 boxes, icon kept", fm.top_coins.get_theme_stylebox("normal") is StyleBoxFlat and fm.top_coins.get_meta("ui_icon", "") == "coins")
	ok("save state: plain text (no box), details in the tooltip", fm.top_save.get_theme_stylebox("normal") is StyleBoxEmpty and fm.top_save.tooltip_text.contains("第"))
	eq("single field: plain title, no tab button", [fm.field_title != null and fm.field_title.text == "F01 平原试验站", fm.field_tabs.get_children().filter(func(c): return c is Button).size()], [true, 0])
	# R9c (R9d3 §1.3): the real percent is shown once at the left of the tool bar (not on the buttons).
	ok("zoom percent shown once at the bar's left, still on the tooltip", fm.zoom_label.visible and fm.zoom_label.get_index() < fm.zoom_out_btn.get_index() and fm.zoom_out_btn.text == "−" and fm.zoom_in_btn.tooltip_text.contains("当前 %d%%" % fm.view.basis.zoom_pct()), [fm.zoom_label.text, fm.zoom_in_btn.tooltip_text])
	# R9c (R9d3 §2.4): no coordinate ruler on the production map, also while building.
	eq("coordinate strips never on the main map", [fm.view.coords, fm.view.hdr_w, fm.view.hdr_h], ["never", 0, 0])
	fm.nav_build_btn.pressed.emit()
	await still_frames(2)
	eq("build column open, not building yet: strips still hidden", fm.view.hdr_w, 0)
	var o0: Vector2i = fm.view.basis.origin
	fm.menu.button("C1").pressed.emit()
	await still_frames(2)
	ok("building: no coordinate strips (R9d3 §2.4), map not moved", fm.view.hdr_w == 0 and fm.view.hdr_h == 0 and fm.view.basis.origin == o0, [fm.view.hdr_w, fm.view.basis.origin, o0])
	fm.input.end_build()
	await still_frames(2)
	eq("after building: hidden again", [fm.view.hdr_w, fm.view.hdr_h], [0, 0])
	ok("inspector footer separated", fm.footer_sep.is_visible_in_tree())
	eq("rail: only the active item framed", [fm.nav_build_btn.get_theme_stylebox("normal").border_color.a, fm.nav_build_btn.get_theme_stylebox("pressed").border_color], [0.0, Color("#E5B16D")])
	await unmount_fm()
	var wb := demo_world()
	wb["bankrupt"] = 1
	await mount_world("r3d-bankrupt", wb)
	ok("A-11 金币 row: coin icon", fm.overview.round_coin.texture != null and fm.overview.round_coin.is_visible_in_tree())
	await unmount_fm()


# ---------------------------------------------------------------- S2: review S1c fixes


func case_s2_fixes() -> void:
	begin("R3S2-fixes")
	# P1 occlusion: a second G1 one row below stands with its tower over the first G1's cell.
	var w := demo_world()
	var r: Dictionary = Commands.build(cat, w, "F01", "G1", 2, 3, 0)
	ok("fixture: G1 at C4 (row below the first)", r["ok"], r.get("reasons"))
	w = r["world"]
	await mount_world("r3s2-occ", w)
	var front: int = fm.session.world["devices"].back()["id"]
	fm.h_select(dev_id("G1"))
	await still_frames(2)
	var om := {}
	for e in fm.view.occlusion_model:
		om[e["id"]] = e
	var sel_e: Dictionary = om.get(fm.selected, {})
	var front_e: Dictionary = om.get(front, {})
	eq("selected G1 drawn whole (not faded as a whole)", [sel_e.get("base_alpha"), sel_e.get("upper_alpha"), sel_e.get("occluding")], [1.0, 1.0, false])
	ok("front G1 over the selected base: only its upper part faded further", front_e.get("occluding", false)
		and front_e.get("upper_alpha", 1.0) < front_e.get("base_alpha", 0.0), front_e)
	var up: Rect2 = fm.view.g1_upper_rect(0, fm.view.sprite_rect("G1", 2, 3, 0))
	ok("the faded part is the tower / rotor over the selected cell, not the base", up.intersects(fm.view.selection_model["box"])
		and not up.has_point(Rect2(fm.view.basis.cell_rect(2, 3)).get_center() + Vector2(0, 8)), [up, fm.view.selection_model["box"]])
	# Preview: building over the same cell, nothing selected: the front tower fades over the preview.
	fm.h_select(0)
	fm.nav_build_btn.pressed.emit()
	fm.menu.button("C1").pressed.emit()
	await still_frames(1)
	fm.view._set_hover(Vector2i(2, 2))
	fm.input.motion(Vector2(fm.view.basis.cell_rect(2, 2).get_center()))
	await still_frames(2)
	om = {}
	for e in fm.view.occlusion_model:
		om[e["id"]] = e
	ok("preview: the front G1 tower fades over the previewed base, its base stays", om.get(front, {}).get("occluding", false)
		and om[front]["base_alpha"] == 1.0 and om[front]["upper_alpha"] < 1.0, om.get(front))
	fm.input.end_build()
	await still_frames(1)
	# P2 far view: no second selection ring.
	fm.h_select(dev_id("G1"))
	fm.view.basis.zi = -1
	fm.view.basis.fit = 30
	fm.view.basis.clamp_to(fm.view.map_rect())
	fm.view.queue_redraw()
	await still_frames(2)
	eq("far view: status dots kept, no extra selection ring", [fm.overlay.model.get("dots", []).size() > 0, fm.overlay.model.get("far_selected_ring", true)], [true, false])
	ok("far view: the footprint frame is still the selection mark", not fm.view.selection_model.is_empty())
	await unmount_fm()
	# P2 notice: Chinese name / 金币, no internal code or C.
	await mount_world("r3s2-notice", World.new_world(cat, A0))
	fm.nav_build_btn.pressed.emit()
	fm.menu.button("C1").pressed.emit()
	await still_frames(1)
	fm.h_build("C1", Vector2i(4, 4), 0)
	await job_idle()
	await still_frames(1)
	ok("build notice: name, cell, direction, 金币; no code / C", fm.notice.begins_with("已建造散热风扇（E5，朝向 0°），花费 50 金币") and not fm.notice.contains(" C") and not fm.notice.contains("C1"), fm.notice)
	await unmount_fm()


# ---------------------------------------------------------------- S2 pages


func case_s2_pages() -> void:
	begin("R3S2-pages")
	# STATE-BLOCKED (mismatch) + T-06.
	var bd := fresh("r3s2-blocked")
	write_raw(bd, "world-1.json", env(Codec.payload_text(World.new_world(cat, A0)).replace(Catalog.CONTENT_ID, "formal-f1-content-1.0.0")))
	await mount_args(bd, Vector2i(1280, 720), 100, [])
	await still_frames(2)
	eq("STATE-BLOCKED mismatch: kicker / title / design copy", [fm.blocked_kicker.visible, fm.blocked_title.text, fm.blocked_body.visible,
		fm.blocked_body.text.begins_with("当前存档的内容或规则版本与本版本不一致")], [true, "暂时无法进入这份存档", true, true])
	ok("STATE-BLOCKED: the real reason stays readable", fm.blocked_label.text.begins_with("无法进入游戏：存档的规则或内容版本不符"), fm.blocked_label.text)
	fm.blocked_new_run.pressed.emit()
	await still_frames(2)
	eq("T-06 confirmation", [fm.confirm.visible, fm.confirm.title.text, fm.confirm.cancel_btn.text, fm.confirm.ok_btn.text], [true, "旧档 · 保留备份开新局", "返回", "备份旧档并开新局"])
	ok("T-06: content version, nothing deleted, backup folder only (no personal path)", fm.confirm.info.text.contains("内容 1.0.1")
		and fm.confirm.info.text.contains("不删除旧文件") and fm.confirm.info.text.contains("-backup-") and not fm.confirm.info.text.contains(bd), fm.confirm.info.text)
	ok("T-06: cancel first, gold confirm last", fm.confirm.cancel_btn.get_index() < fm.confirm.ok_btn.get_index())
	fm.confirm.cancel_btn.pressed.emit()
	await still_frames(1)
	eq("T-06 返回 keeps everything", [fm.session.state, fm.confirm.visible], ["blocked", false])
	await unmount_fm()
	# (An all-invalid save is not mounted here: its decoder error log would trip the suite's error gate.
	# The design copy is keyed on the exact mismatch message, so other blocked reasons keep their text.)
	eq("blocked design copy only for the mismatch message", FormalMain.BLOCKED_MISMATCH, "存档的规则或内容版本不符，原文件已保留")
	# STATE-READONLY / STALE-LOCK + T-08.
	var w8 := demo_world()
	w8["wall_consumed_ms"] = wall
	var d8 := seed_dir("r3s2-ro", w8)
	_holder = SessionS.new()
	_holder.wall_clock = func(): return wall
	_holder.mono_clock = func(): return mono
	_holder.nonce_bytes = func(): return next_bytes()
	_holder.start(PackedStringArray(["--verification-dir=" + d8]))
	await mount_args(d8, Vector2i(1280, 720), 100, [])
	await still_frames(2)
	eq("STATE-READONLY: title / text / tooltip / top", [fm.session.state, fm.ro_title.text, fm.ro_label.text, fm.ro_label.tooltip_text == fm.session.message, fm.top_save.text],
		["readonly", fm.RO_LOCK_TITLE, fm.RO_LOCK_TEXT, true, "只读"])
	fm.takeover_btn.pressed.emit()
	await still_frames(2)
	eq("T-08: takeover asks first", [fm.confirm.visible, fm.confirm.title.text, fm.confirm.cancel_btn.text, fm.confirm.ok_btn.text, fm.session.state],
		[true, "存档占用 · 接管确认", "保持只读", "已关闭其他窗口，接管", "readonly"])
	fm.confirm.cancel_btn.pressed.emit()
	await still_frames(1)
	eq("T-08 保持只读 keeps read-only", fm.session.state, "readonly")
	_release_holder()
	fm.takeover_btn.pressed.emit()
	await still_frames(1)
	fm.confirm.ok_btn.pressed.emit()
	await still_frames(2)
	eq("T-08 confirmed: takeover, writable again", [fm.session.state, fm.ro_bar.visible], ["ready", false])
	ok("other confirmations get 返回 back", true)
	await unmount_fm()
	# STATE-HALT.
	await mount_world("r3s2-halt", demo_world())
	await ticks(2)
	fm.session.store.fault = {"write": true}
	fm.prio_btn.pressed.emit()
	await still_frames(2)
	eq("STATE-HALT: title + real fault text + top", [fm.halt_bar.visible, fm.halt_title.text, fm.halt_label.text.contains("保存故障"), fm.top_save.text],
		[true, "保存失败，经营已暂停", true, "保存失败"])
	await unmount_fm()
	# STATE-BANKRUPT.
	var wb := demo_world()
	wb["bankrupt"] = 1
	await mount_world("r3s2-bk", wb)
	eq("STATE-BANKRUPT: field · round subtitle, top", [fm.overview.field_line.text, fm.top_save.text], ["F01 · 第 1 轮", "本轮结束"])
	await unmount_fm()
	# T-07 / STATE-OFFLINE: 30 s away -> non-modal summary (auto-open stays at >= 60 s, unchanged).
	var wo := demo_world(["N1", "N2", "N3", "N4", "U1", "R1"])
	wo["wall_consumed_ms"] = wall
	var dofl := seed_dir("r3s2-off", wo)
	wall += 30 * 1000
	mono += 30 * 1000000
	await mount_args(dofl, Vector2i(1280, 720), 100, [])
	var n := 0
	while (fm.session.state != "ready" or fm._offline_toast_text == "") and n < 600:
		await process_frame
		n += 1
	await still_frames(2)
	# R9g-2 (R9d4 §1.3): the offline summary is not a card over the map; it waits behind 通知 (unread) and the
	# status-bar 离线结果 entry; its texts are kept.
	eq("offline summary: title / real text / note / button, no modal", [fm.offline_toast.visible, fm.offline_toast_title.text,
		fm.offline_toast_label.text.begins_with("离线经营 "), fm.offline_toast_note.text, fm.offline_toast.find_child("OfflineToastOpen", true, false).text, fm.recovery_results.visible,
		fm.unread_notice.contains("离线报告可查看：离线经营 ")],
		[false, "离线报告可查看", true, "结果已计入存档，无需领取。", "查看离线报告", false, true])
	ok("T-07: the tutorial strip stays; no notice card covers the map", fm.tutorial_card.visible and not fm.offline_toast.is_visible_in_tree())
	await unmount_fm()


# ---------------------------------------------------------------- S3 (EXP / BUILD)


## EXP fixtures: demo world with / without T1-01, and with 400 金币 for EXP-04.
func exp_world(pid: String) -> Dictionary:
	var w := demo_world()
	if pid != "EXP-01":
		w["researched"].append("T1-01")
	if pid == "EXP-04":
		w["coins_uC"] = str(400 * 1000000)
	ok("exp fixture valid", World.validate(cat, w).is_empty(), World.validate(cat, w))
	return w


func case_s3() -> void:
	begin("R3S3")
	# R9g-2 (R9d4 §5): the button text stays 确认购买 (no （不可用） in `text`); R9g14b5: while disabled the price button
	# draws a （不可用） note after it (price_button.gd disabled_note / visible_text(), EXP-04 shows 确认购买（不可用）).
	# EXP-01 (only the technology) has no third (disabled) buy button.
	var titles := {"EXP-01": ["扩建 E1 · 科技锁定", "tech", "返回", true, "确认购买"],
		"EXP-02": ["扩建 E1 · 购买确认", "ready", "取消", false, "确认购买 · 492"],
		"EXP-04": ["扩建 E1 · 资金不足", "coins", "返回", false, "确认购买"]}
	for pid in titles:
		await mount_world("r3s3-" + pid, exp_world(pid))
		eq(pid + ": land chip before buying (R9d3 §1.4)", fm.land_chip.text, "已购 8×8 · 64 格 · 外围为永久地貌")
		fm._open_expansion("F01-E1")
		await still_frames(2)
		var t: Array = titles[pid]
		var d = fm.dialog
		eq(pid + ": title / state / cancel / research / ok", [d.title.text, d.state, d.cancel_btn.text, d.research_btn.visible, d.ok_btn.text, d.ok_btn.disabled],
			[t[0], t[1], t[2], t[3], t[4], pid != "EXP-02"])
		var lines: PackedStringArray = d.items
		eq(pid + ": FT-03 §4.2 five items kept", lines.size(), 5)
		ok(pid + ": the five items are shown (caption outline, cost and coins lines, table cells, status)", d.caption.text.contains(lines[0])
			and d.info.text.contains(lines[2]) and d.info.text.contains(lines[4]) and d.rows["cells"][1].text != "" and d.status_line.text != "", [d.caption.text, d.info.text])
		eq(pid + ": buy button shown except tech-only EXP-01 (R9d4 §5)", d.ok_btn.visible, pid != "EXP-01")
		ok(pid + ": no C, 金币 / table rows", not d.info.text.contains(" C") and d.rows["cost"][1].text == "492" and d.rows["cells"][1].text == "41 格", d.info.text)
		if pid == "EXP-01":
			d.research_btn.pressed.emit()
			await still_frames(2)
			eq("EXP-01 前往研究: dialog closed, 研究 page open", [d.visible, fm.information.visible, fm.information.page], [false, true, "research"])
			fm.information.close()
		if pid == "EXP-04":
			var before: Dictionary = fm.session.world.duplicate(true)
			await click_at(d.ok_btn.get_global_rect().get_center())
			await still_frames(2)
			ok("EXP-04 disabled native click leaves dialog open", d.visible)
			eq("EXP-04 disabled native click cannot buy", fm.session.world, before)
		if pid == "EXP-02":
			d.ok_btn.grab_focus()
			ok("EXP-02 native price button takes focus", d.ok_btn.has_focus())
			await click_at(d.ok_btn.get_global_rect().get_center())
			await job_idle()
			await ticks(1)
			eq("EXP-03: bought, land chip, fog fading", [World.land_cells(cat, fm.session.world, "F01"), fm.land_chip.text], [105, "已购 105 格 · 外围为永久地貌"])
		await unmount_fm()
	# BUILD-INVALID / PLACE.
	await mount_world("r3s3-build", demo_world())
	fm.nav_build_btn.pressed.emit()
	fm.menu.button("G1").pressed.emit()
	await still_frames(1)
	fm.view._set_hover(Vector2i(3, 2))
	fm.input.motion(Vector2(fm.view.basis.cell_rect(3, 2).get_center()))
	await still_frames(2)
	eq("BUILD-INVALID: tag names the reason, confirm unavailable", [fm.view.preview_tag, fm.panel.confirm_build_btn.disabled, fm.panel.confirm_build_btn.text],
		["风机底座 · 1×1 该格已占用", true, "确认放置（不可用）"])
	fm.view._set_hover(Vector2i(2, 5))
	fm.input.motion(Vector2(fm.view.basis.cell_rect(2, 5).get_center()))
	await still_frames(2)
	eq("BUILD-PLACE: tag, confirm", [fm.view.preview_tag, fm.panel.confirm_build_btn.disabled, fm.panel.confirm_build_btn.text], ["风机底座 · 1×1", false, "确认放置"])
	fm.input.end_build()
	await still_frames(1)
	# BUILD-LOCKED.
	fm.set_build_open(true)
	await still_frames(1)
	fm.menu.locked_chosen.emit("S1")
	await still_frames(2)
	eq("BUILD-LOCKED: panel", [fm.panel.title.text, fm.panel.lock_card.visible, fm.panel.lock_title.text.begins_with("需要研究 T2-00"), fm.panel.conds_card.visible,
		fm.panel.cond_rows["price"][2].text, fm.panel.research_btn.visible, fm.panel.place_btn.disabled, fm.building_kind()],
		["未解锁设施", true, true, true, "300", true, true, ""])
	var nd0: int = fm.session.world["devices"].size()
	fm.panel.research_btn.pressed.emit()
	await still_frames(2)
	eq("BUILD-LOCKED 前往研究: research page, nothing built", [fm.information.visible, fm.information.page, fm.locked_kind, fm.session.world["devices"].size()], [true, "research", "", nd0])
	fm.information.close()
	await still_frames(1)
	# BUILD-HOVER.
	fm.set_build_open(false)
	fm.view._set_hover(Vector2i(2, 2))
	fm._refresh_status()
	await still_frames(2)
	ok("BUILD-HOVER: one name tip, no overlay node / tag", fm.view.hover_tag.begins_with("风力发电机 · ") and fm.overlay.model.get("nodes_drawn", []).is_empty()
		and fm.overlay.model.get("tags", []).is_empty(), fm.view.hover_tag)
	fm.view._set_hover(Vector2i(-1, -1))
	# BUILD-MOVE: marks for the moved kind with the device itself excluded.
	var g1 := dev_id("G1")
	fm.h_select(g1)
	await still_frames(1)
	fm.view.grab_focus()
	fm._on_move_btn()
	await still_frames(1)
	fm.input.key(KEY_DOWN, true)
	await still_frames(2)
	var bad: Array = []
	for c in fm.view.build_marks:
		if not Commands.placement_reasons(cat, fm.session.world, "F01", "G1", c.x, c.y, 0, g1).is_empty():
			bad.append(c)
	ok("BUILD-MOVE: legal anchors marked (self excluded)", not fm.view.build_marks.is_empty() and bad.is_empty() and Vector2i(2, 2) in fm.view.build_marks, [fm.view.build_marks.size(), bad])
	ok("BUILD-MOVE: tag", fm.view.preview_tag.begins_with("风机底座 · 1×1 移动预览"), fm.view.preview_tag)
	eq("BUILD-MOVE: one frame (no old selection frame), R3 panel + 取消 / 放下", [fm.view.selection_model, fm.panel.title.text,
		fm.panel.foot_card.visible, fm.panel.cancel_build_btn.text, fm.panel.confirm_build_btn.text, fm.panel.confirm_build_btn.disabled],
		[{}, "移动 · 风力发电机（#%d）" % g1, true, "取消", "放下", false])
	fm.panel.confirm_build_btn.pressed.emit()
	await job_idle()
	await still_frames(2)
	eq("BUILD-MOVE 放下 = Enter: moved one cell down", [World.device(fm.session.world, g1)["y"], fm.input.st == fm.input.IDLE], [3, true])
	# BUILD-REMOTE.
	fm.h_select(0)
	fm.view.basis.zi = -1
	fm.view.basis.fit = 30
	fm.view.basis.clamp_to(fm.view.map_rect())
	fm.view.queue_redraw()
	await still_frames(2)
	eq("BUILD-REMOTE: far summary", [fm.remote_chip.visible, fm.remote_chip.text], [true, "8 台设备 · 1 发电 · 4 电网 · 全链已接通"])
	await unmount_fm()


# ---------------------------------------------------------------- R7 terrain-production-v2

## R7 (AC-R3-01, D12): a world with every field enabled (all field / expansion techs, coins for one
## purchase each); `bought` lists expansion ids already owned. Fixture only (real Commands).
func terrain_world(bought: Array = [], coins_C := 100000) -> Dictionary:
	var w := demo_world()
	var need: Array = []
	for f in cat.field_order:
		need.append(cat.fields[f]["unlock"])
		for e in cat.fields[f]["expansions"]:
			need.append(cat.expansions[e]["tech"])
	w["researched"] = MakeSaveS.closure(cat, need)
	w["coins_uC"] = "1000000000000000"  # enough for every activation / purchase; reset below
	for f in cat.field_order:
		if f != "F01":
			var r: Dictionary = Commands.enable_field(cat, w, f)
			ok("fixture enable " + f, r["ok"], r.get("reasons"))
			w = r["world"]
	for e in bought:
		var r2: Dictionary = Commands.buy_expansion(cat, w, cat.expansions[e]["field"], e)
		ok("fixture buy " + e, r2["ok"], r2.get("reasons"))
		w = r2["world"]
	w["coins_uC"] = str(coins_C * 1000000)
	ok("terrain fixture valid", World.validate(cat, w).is_empty(), World.validate(cat, w))
	return w


func _path(t) -> String:
	return t.resource_path if t != null else ""


## Unpainted map-rect area (px) the terrain canvas does not cover, i.e. the plain background showing.
func terrain_exposed(v) -> Dictionary:
	var mr := Rect2(v.map_rect())
	var tr: Rect2 = v.terrain_rect()
	var inter := mr.intersection(tr) if mr.intersects(tr) else Rect2()
	return {"map": [mr.position, mr.size], "terrain": [tr.position, tr.size],
		"exposed_px": roundi(mr.get_area() - inter.get_area()),
		"exposed_sides": {"left": maxf(0.0, tr.position.x - mr.position.x), "top": maxf(0.0, tr.position.y - mr.position.y),
			"right": maxf(0.0, mr.end.x - tr.end.x), "bottom": maxf(0.0, mr.end.y - tr.end.y)}}


func case_terrain() -> void:
	cur = "R7-TERRAIN"
	# 1) Table / layers: every field has v2 layers for both themes, one obstacle per content expansion.
	for f in cat.field_order:
		ok(f + ": terrain (v3) entry", TerrainS.FIELDS.has(f), f)
		ok(f + ": R9a draws terrain-production-v3 (not the v2 history table)", TerrainS.VERSION == "terrain-production-v3"
			and ["day", "night"].all(func(t): return TerrainS.FIELDS[f][t].values().all(func(x): return String(x).begins_with("res://assets/formal/terrain-v3/"))), f)
		eq(f + ": obstacle ids = content expansions", Array(TerrainS.FIELDS[f]["expansions"]), Array(cat.fields[f]["expansions"]))
		var terrain: Dictionary = TerrainS.FIELDS[f]
		var legacy_canvas := [(cat.fields[f]["w"] + 4) * 100, (cat.fields[f]["h"] + 4) * 75]
		if f == "F01" and terrain["canvas"] == [2060, 1566]:
			eq("F01 enlarged canvas keeps the map centered", terrain["origin"], [230, 333])
		else:
			eq(f + ": two-cell art margin", terrain["canvas"], legacy_canvas)
			eq(f + ": legacy map origin", terrain["origin"], [200, 150])
	# 2) Every field, both themes, every viewport: geometry, layers, buildability untouched, edge exposure.
	var w_all := terrain_world()
	for f in cat.field_order:
		for win in A1_WINDOWS:
			for pct in A1_SCALES:
				for theme_ in ["day", "night"]:
					var tag := "TERRAIN-%s-%dx%d-%d-%s" % [f, win.x, win.y, pct, theme_]
					await mount_world("t-" + tag, w_all.duplicate(true), win, pct, [] if theme_ == "day" else ["--theme=night"])
					var load_ms := -1.0
					if f != "F01":
						var t_sw := Time.get_ticks_usec()
						fm._switch_field(f)
						load_ms = (Time.get_ticks_usec() - t_sw) / 1000.0
						await still_frames(3)
					await _r9g5_measure(tag, "TERRAIN-" + f)
					var tex_mb: float = Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0
					var v = fm.view
					eq(tag + ": field shown", v.fid, f)
					eq(tag + ": theme", v.art_theme, theme_)
					var e: Dictionary = TerrainS.FIELDS[f][theme_]
					eq(tag + ": ground (pre-composited base + outer + inner) of this field and theme", _path(v._terr.get("ground")), e["ground"])
					ok(tag + ": no whole composite drawn", v._whole == null, v._whole)
					# R9a: the ground composite (base RGBA + permanent outer + inner, gated opaque by the importer) is always
					# drawn under the obstacles; the separate RGBA layers are not drawn (filtered seam).
					eq(tag + ": loaded layers = ground + one obstacle per expansion", v._terr.keys(), ["ground"] + Array(cat.fields[f]["expansions"]))
					var gimg: Image = v._terr["ground"].get_image()
					ok(tag + ": ground composite opaque (sampled)", gimg != null and [Vector2i(0, 0), Vector2i(gimg.get_width() - 1, gimg.get_height() - 1), gimg.get_size() / 2].all(func(q): return gimg.get_pixelv(q).a > 0.999), gimg.get_format() if gimg != null else null)
					var k := Vector2(v.basis.cell_size()) / Vector2(100, 75)
					var tr: Rect2 = v.terrain_rect()
					var origin: Array = TerrainS.FIELDS[f]["origin"]
					ok(tag + ": cell (0,0) aligns to field art origin", tr.position.distance_to(Vector2(v.basis.cell_pos(0, 0)) - Vector2(origin[0], origin[1]) * k) < 0.01, [tr, v.basis.cell_pos(0, 0), k])
					var oa: Dictionary = v.obstacle_alphas()
					eq(tag + ": every unbought expansion shows its obstacle", oa.values(), Array(cat.fields[f]["expansions"]).map(func(_x): return 1.0))
					ok(tag + ": no A3 fog drawn (obstacle layers instead)", v.fog_model["fogged"].all(func(x): return x["render"] == "obstacle-layer"), v.fog_model["fogged"].map(func(x): return x["render"]))
					# Buildability / hits come from World.land: legal cells unchanged by the art.
					eq(tag + ": buildable cells = initial land (no expansion bought)", World.land_cells(cat, fm.session.world, f), _zone0_cells(f))
					var ex := terrain_exposed(v)
					var fit_ex := {}
					if theme_ == "day":
						# Whole-field fit and the four max-pan corners at 150 % (the most the clamp allows).
						v.basis.fit = 100
						v._refit()
						v.queue_redraw()
						fit_ex = terrain_exposed(v)
						var corners: Array = []
						v.basis.zi = 3
						for o in [Vector2i(100000, 100000), Vector2i(-100000, 100000), Vector2i(100000, -100000), Vector2i(-100000, -100000)]:
							v.basis.origin = o
							v.basis.clamp_to(v.map_rect())
							corners.append(terrain_exposed(v)["exposed_px"])
						v._user_view = false
						v._placed = false
						v._place_initial()
						v.queue_redraw()
						fit_ex["pan150_corner_exposed_px"] = corners
						await still_frames(2)
					# R9b (A2-P1-01): with six field tabs nothing is pushed out of the window (right panel, path, buttons).
					shot_checks(tag, "A-01")
					ok(tag + ": A2-P1-01 tab strip never widens the map column", fm.field_tabs_box.get_combined_minimum_size().x <= 1.0 and fm.inspector.get_global_rect().end.x <= vp.size.x + 0.5,
						[fm.field_tabs_box.get_combined_minimum_size(), fm.inspector.get_global_rect(), fm.field_tab_level])
					# R9b (R9d §5 + user decision 2026-11-02): main-map initial composition of this field.
					_camera_checks(tag + " main", f, v)
					if f in ["F01", "F02"]:
						var initial_pct: int = v.basis.zoom_pct()
						v.pan_by(Vector2(12, 8))
						eq(tag + ": manual pan clears auto label", v.initial_fit_note, "")
						fm._refresh_zoom()
						eq(tag + ": manual pan displays real percent", fm.zoom_label.text, "%d%%" % v.basis.zoom_pct())
						v.zoom_step(Vector2(v.map_rect().get_center()), 1)
						eq(tag + ": manual zoom clears auto label", v.initial_fit_note, "")
						v._user_view = false
						v._placed = false
						v._place_initial()
						eq(tag + ": reset restores initial percent", v.basis.zoom_pct(), initial_pct)
						_camera_checks(tag + " reset", f, v)
						await still_frames(2)
					var cam_main: Dictionary = v.camera_model.duplicate()
					r3_records.append({"terrain": "view", "tag": tag, "field": f, "default": ex, "fit": fit_ex, "zoom_pct": v.basis.zoom_pct(), "tab_level": fm.field_tab_level, "camera_main": cam_main,
						"switch_ms": load_ms, "texture_mem_mb": snappedf(tex_mb, 0.1)})
					await shot(tag)
					# The LAY-01 draft of the same field: §1 first screen + its initial composition.
					fm._open_layout()
					await still_frames(3)
					var dd = fm.layout_dlg
					_camera_checks(tag + " draft", f, dd.dview)
					eq(tag + " draft: the tool bar names the adapted zoom exactly when adapted", dd.center_meta.text.contains("适配初始地块 · "), dd.dview.initial_fit_note != "")
					lay01_checks(tag.replace("TERRAIN-", "TERRAIN-LAY-"), dd)
					await shot(tag.replace("TERRAIN-", "TERRAIN-LAY-"))
					dd.close_view()
					await still_frames(1)
					await unmount_fm()
	# 3) F01 / F02 purchase: success clears only that pack (fade), failure clears nothing, re-entry rebuilds.
	for f in ["F01", "F02"]:
		var eid: String = cat.fields[f]["expansions"][0]
		var tagp := "TERRAIN-BUY-%s-1280x720-100-day" % f
		await mount_world("t-" + tagp, terrain_world(), Vector2i(1280, 720), 100)
		if f != "F01":
			fm._switch_field(f)
			await still_frames(3)
		var v = fm.view
		# Whole-field fit so the pack being bought is on screen (a user view: kept across redraws).
		v._user_view = true
		v._refit()
		v.queue_redraw()
		await still_frames(2)
		await shot(tagp + "-0-before")
		# R9b (A2-P2-01): through the real purchase handler (dialog confirm path) so the feedback is checked too.
		fm._on_buy(eid)
		await still_frames(3)
		eq(tagp + ": A2-P2-01 feedback while the obstacles fade", fm.notice.ends_with(fm.EXP_CLEARING), true)
		ok(tagp + ": bought fact published", eid in World.field_rec(fm.session.world, f)["expansions_bought"])
		var a0: float = v.obstacle_alphas()[eid]
		ok(tagp + ": the bought pack fades (ghost) instead of vanishing", a0 > 0.0 and a0 <= 1.0, a0)
		v.fog_fade_tick(v.FOG_FADE_S * 0.5)
		var a1: float = v.obstacle_alphas()[eid]
		ok(tagp + ": fading", a1 < a0 and a1 > 0.0, [a0, a1])
		var fading_shot: Dictionary = await shot(tagp + "-1-fading")
		v.fog_fade_tick(v.FOG_FADE_S)
		eq(tagp + ": cleared", v.obstacle_alphas()[eid], 0.0)
		eq(tagp + ": A2-P2-01 completed sentence only after the fade ends", [fm.notice.ends_with(fm.EXP_CLEARED), fm.notice.contains("迷雾")], [true, false])
		var others: Array = Array(cat.fields[f]["expansions"]).filter(func(x): return x != eid)
		eq(tagp + ": other packs untouched", others.map(func(x): return v.obstacle_alphas()[x]), others.map(func(_x): return 1.0))
		var cleared_shot: Dictionary = await shot(tagp + "-2-cleared")
		ok(tagp + ": completed visual differs from transition",cleared_shot.get("sha256") != fading_shot.get("sha256"),[fading_shot,cleared_shot])
		ok(tagp + ": captured notice names completed clearing",String(cleared_shot.get("notice", "")).ends_with(fm.EXP_CLEARED),cleared_shot)
		r3_records.append({"terrain_transition":tagp,"fading":fading_shot,"cleared":cleared_shot,"cleared_alphas":v.obstacle_alphas(),"world_t":fm.session.world["t"]})
		# A purchase that fails (prerequisite missing / coins short) changes nothing.
		if others.size() > 0:
			var o2: String = others[-1]
			var before: Dictionary = v.obstacle_alphas()
			var rf: Dictionary = fm.session.submit("buy_expansion", [f, o2]) if not Commands.expansion_reasons(cat, fm.session.world, f, o2).is_empty() else {"ok": true, "skipped": true}
			await still_frames(2)
			if not rf.get("skipped", false):
				ok(tagp + ": refused purchase not committed", not rf.get("ok", true), rf)
				eq(tagp + ": refused purchase clears nothing", v.obstacle_alphas(), before)
		var saved: Dictionary = fm.session.world.duplicate(true)
		await unmount_fm()
		# Re-entry from the bought facts: no ghost, the pack stays cleared, no second charge.
		await mount_world("t-" + tagp + "-reenter", saved, Vector2i(1280, 720), 100)
		if f != "F01":
			fm._switch_field(f)
			await still_frames(3)
		eq(tagp + ": re-entry: pack cleared without a fade", [fm.view.obstacle_alphas()[eid], fm.view._fog_ghost.size()], [0.0, 0])
		eq(tagp + ": re-entry: coins unchanged", fm.session.world["coins_uC"], saved["coins_uC"])
		await shot(tagp + "-3-reentered")
		await unmount_fm()
	# Coins short: nothing clears.
	var wpoor := terrain_world([], 1)
	await mount_world("t-TERRAIN-POOR", wpoor, Vector2i(1280, 720), 100)
	fm._on_buy("F01-E1")
	await still_frames(2)
	ok("coins short: refused (nothing bought)", not "F01-E1" in World.field_rec(fm.session.world, "F01")["expansions_bought"])
	eq("coins short: obstacle stays", fm.view.obstacle_alphas()["F01-E1"], 1.0)
	ok("A2-P2-01 refusal: 未生效 sentence, no fog wording", fm.notice.ends_with(fm.EXP_NOT_APPLIED) and not fm.notice.contains("迷雾"), fm.notice)
	fm.view.expansion_clicked.emit("F01-E1")
	await still_frames(2)
	eq("A2-P2-01 pre-purchase note (EXP-01/02/04)", [fm.dialog.visible, fm.dialog.note.text], [true, "购买并保存成功后，仅清除本次扩建范围内的可移除障碍，永久地形保留。"])
	await unmount_fm()
	# 4) Region thumbnails: the v2 initial-state thumbnails.
	await mount_world("t-TERRAIN-REG", w_all.duplicate(true), Vector2i(1920, 1080), 100)
	fm.information_buttons["region"].pressed.emit()
	await still_frames(3)
	var th: Array = []
	for n in _all_nodes(fm.information):
		if n.get_script() != null and n.get_script().resource_path.ends_with("field_thumbnail.gd") and n.fid != "":
			th.append([n.fid, _path(n.whole)])
	ok("REG thumbnails present", th.size() >= 1, th)
	ok("REG thumbnails are terrain (v3)", th.all(func(x): return x[1] == TerrainS.FIELDS[x[0]][fm.view.art_theme]["thumb"]), th)
	await shot("TERRAIN-REG-LIST-1920x1080-100-day")
	await unmount_fm()


func _all_nodes(n: Node) -> Array:
	var out: Array = [n]
	for c in n.get_children():
		out.append_array(_all_nodes(c))
	return out


func _zone0_cells(f: String) -> int:
	var n := 0
	for y in cat.fields[f]["h"]:
		for x in cat.fields[f]["w"]:
			if cat.zone(f, x, y) == "0": n += 1
	return n


## R9b (R9d §2) one badge case: fixture, mount, optional camera / selection, then the §2 assertions + a shot.
func _badge_case(tag: String, rot: int, theme_: String, kase: String, extra: String, win := Vector2i(1280, 720)) -> void:
	var w := demo_world()
	if kase == "agg3":
		w["coins_uC"] = "100000000000"
		for c in [Vector2i(2, 4), Vector2i(3, 4), Vector2i(2, 5)]:
			var r: Dictionary = Commands.build(cat, w, "F01", "G1", c.x, c.y, rot)
			ok(tag + ": fixture G1 %s" % c, r["ok"], r.get("reasons"))
			w = r["world"]
	for d in w["devices"]:
		if d["kind"] == "G1":
			d["rot"] = rot
			if kase == "single":
				# one condition only (expired, cool, switched on): the badge without a "+N" chip.
				d["status"] = "normal_expired"; d["life_ms"] = 0; d["heat_mH"] = 0; d["gen_on"] = true
			elif kase == "overheat":
				# three conditions on one G1: expired, overheated, paused -> the main badge plus "+2".
				d["status"] = "normal_expired"; d["life_ms"] = 0; d["heat_mH"] = ThermalS.OVERHEAT_MH + 5000; d["gen_on"] = false
			else:
				d["status"] = "heat_broken"; d["life_ms"] = 0; d["heat_mH"] = 150000; d["gen_on"] = false
	await mount_world("zh-" + tag, w, win, 100, [] if theme_ == "day" else ["--theme=night"])
	await still_frames(2)
	var v = fm.view
	var g1 := dev_id("G1")
	var d1 := World.device(fm.session.world, g1)
	var mr := Rect2(v.map_rect())
	var L := Rect2(v.basis.cell_rect(d1["x"], d1["y"]))
	if extra.begins_with("edge-"):
		# Put the G1's cell 6 px inside the map edge so the preferred side has no room.
		var o: Vector2 = Vector2(v.basis.origin)
		match extra:
			"edge-right": o.x += (mr.end.x - 6) - L.end.x
			"edge-left": o.x += (mr.position.x + 6) - L.position.x
			"edge-bottom": o.y += (mr.end.y - 6) - L.end.y
		v.basis.origin = Vector2i(o.round())
		v._user_view = true
		v.queue_redraw()
	if extra == "selected":
		fm.h_select(g1)
	if kase == "agg3":
		# Far view (as C-02): the bucketed aggregation of the four G1 keeps every member and the priority.
		v.basis.zi = -1
		v.basis.fit = 30
		v.basis.clamp_to(v.map_rect())
		v._user_view = true
		v.queue_redraw()
	await still_frames(2)
	L = Rect2(v.basis.cell_rect(d1["x"], d1["y"]))
	var B: Vector2 = v.sprite_rect("G1", d1["x"], d1["y"], rot).position + v.G1_BASE[rot % 2] * v.art_scale()
	ok(tag + ": base B on the logical cell centre (<= 1 px)", B.distance_to(L.get_center()) <= 1.0 or kase == "agg3", [B, L.get_center()])
	var mine: Dictionary = {}
	for g in v.status_groups():
		if g1 in g["ids"]: mine = g
	ok(tag + ": the G1 has a badge group", not mine.is_empty(), v.status_groups())
	if mine.is_empty():
		await unmount_fm()
		return
	var cmb: Rect2 = mine.get("combo", Rect2())
	ok(tag + ": combo fully inside map_rect shrunk by 4", mr.grow(-4).encloses(cmb), [cmb, mr])
	var keep: Array = v.badge_keepout()
	var clash: Array = keep.filter(func(k): return k.grow(3.9).intersects(cmb))
	eq(tag + ": 0 px² with U / S / T and >= 4 px clear", clash, [])
	if kase == "single":
		eq(tag + ": single state: badge only, no chip", [mine["text"], mine["chip"].has_area()], ["", false])
	if kase == "overheat":
		ok(tag + ": +N kept (real condition count, not devices)", String(mine["text"]).contains("+2"), mine["text"])
	if kase == "agg3":
		ok(tag + ": aggregation keeps the members (several G1 in one group, 'N座')", mine["ids"].size() >= 2 and String(mine["text"]).ends_with("座"), [mine["ids"], mine["text"]])
	if extra == "edge-right":
		ok(tag + ": right edge -> not on the right side", mine.get("side", "") != "right", mine.get("side"))
	r3_records.append({"zh": "R9b G1 badge", "tag": tag, "rot": rot, "case": kase + (" " + extra if extra != "" else ""), "side": mine.get("side", ""),
		"window": [win.x,win.y], "theme":theme_, "device":d1.duplicate(true), "fixture":"demo-8 with explicit G1 abnormal state",
		"U":v.g1_upper_rect(rot,v.sprite_rect("G1",d1["x"],d1["y"],rot)), "S":v.g1_frame_rect(d1["x"],d1["y"],rot),
		"T":v.selection_model.get("tag_box",Rect2()), "selected":v.selected,
		"combo": [cmb.position, cmb.size], "text": mine["text"], "ids": mine["ids"], "B": B, "L": [L.position, L.size],
		"keepout": keep.map(func(k): return [k.position, k.size])})
	await shot(tag)
	await unmount_fm()


## R9b (R9d §1.3): LAY-01 first screen — every required part visible inside the modal, unclipped; columns per
## the §1 table; the fixed actions outside every scroll container; the initial land whole at the recorded zoom.
func lay01_checks(tag: String, d) -> void:
	var win := Rect2(Vector2.ZERO, Vector2(vp.size)).grow(0.5)
	var bx: Rect2 = d.box.get_global_rect()
	ok(tag + ": §1 modal inside the window (no page scroll)", win.encloses(bx), bx)
	var need := {"close": d.close_btn, "path": d.draft_path, "forecast": d.fc_card, "not-settled": d.fc_tag, "purchase": d.buy_card,
		"undo-new": d.undo_new_btn, "tabs": d.lay_tabs, "name": d.name_edit, "save": d.save_btn, "save-as": d.save_as_btn,
		"apply": d.apply_btn, "end-build": d.dmenu._end, "map": d.dview}
	var bad: Array = []
	for k in need:
		var c: Control = need[k]
		var r: Rect2 = c.get_global_rect()
		if not c.is_visible_in_tree() or not bx.grow(0.5).encloses(r) or r.size.x < 1 or r.size.y < 1:
			bad.append([k, r])
	eq(tag + ": §1 first screen: every core part visible inside the modal", bad, [])
	for c in [d.save_btn, d.save_as_btn, d.apply_btn, d.name_edit]:
		var p: Node = c.get_parent()
		var scrolled := false
		while p != null and p != d:
			if p is ScrollContainer: scrolled = true
			p = p.get_parent()
		ok(tag + ": §1 %s outside every scroll container" % c.name, not scrolled)
	var pct := 150 if d._ui_s >= 1.4 else (125 if d._ui_s >= 1.2 else 100)
	var cols: Array = d.LAY01_COLS[d.lay_cls][pct]
	ok(tag + ": §1 column widths (left %d / right %d)" % cols, absf(d.left_col.size.x - cols[0]) <= 1.0 and absf(d.side_col.size.x - cols[1]) <= 1.0, [d.left_col.size, d.side_col.size])
	var cm: Dictionary = d.dview.camera_model
	ok(tag + ": §1 initial land (and its G1 tops) whole in the draft map", cm.get("fits", false), cm)
	var cards := 0
	for b in d.dmenu.get("_cards").values() if d.dmenu.get("_cards") != null else []:
		var bb: Control = b.get("button") if b is Dictionary else b
		if bb != null and bb.is_visible_in_tree() and d.dmenu.get_global_rect().encloses(bb.get_global_rect()):
			cards += 1
	r3_records.append({"lay01": tag, "box": [bx.position, bx.size], "left": d.left_col.size, "center": d.center.size, "right": d.side_col.size,
		"path_h": d.draft_path.size.y, "forecast_h": d.fc_card.size.y, "purchase_h": d.buy_card.size.y, "tabs_h": d.lay_tabs.size.y,
		"actions_h": d.actions.size.y, "map": [d.dview.map_rect().position, d.dview.map_rect().size], "zoom_pct": d.dview.basis.zoom_pct(),
		"fit_note": d.dview.initial_fit_note, "camera": cm, "cards_visible": cards,
		"detail": {"path_title": d.draft_path.title.size.y, "path_grid": d.draft_path.grid.size.y, "path_node": d.draft_path.nodes[0].size,
			"fc_rows": d.fc_card.get_child(0).get_children().map(func(c): return [String(c.name), c.size.y]),
			"buy_rows": d.buy_card.get_child(0).get_children().map(func(c): return [String(c.name), c.size.y]),
			"actions_rows": d.actions.get_children().map(func(c): return [String(c.name), c.size.y]),
			"status_box": d.status_box.size, "path_panel": d.draft_path.get_theme_stylebox("panel").get_minimum_size(),
			"feedback_visible": _all_nodes(d.actions).filter(func(n): return n is Label and n.is_visible_in_tree() and n.text != "").map(func(n): return [String(n.name), n.text, n.get_global_rect()])}})
	ok(tag + ": §1 at least two complete building cards visible", cards >= 2, cards)
	# §1.3 keyboard: the fixed actions take focus; typing R in the name field edits the name, not the map.
	eq(tag + ": §1.3 fixed actions focusable", [d.name_edit.focus_mode, d.save_btn.focus_mode, d.save_as_btn.focus_mode, d.apply_btn.focus_mode, d.close_btn.focus_mode],
		[Control.FOCUS_ALL, Control.FOCUS_ALL, Control.FOCUS_ALL, Control.FOCUS_ALL, Control.FOCUS_ALL])
	var rot0: int = d.dinput.rot
	d.name_edit.grab_focus()
	var ev := InputEventKey.new()
	ev.keycode = KEY_R
	ev.pressed = true
	eq(tag + ": §1.3 R in the name field does not reach the map", [d.key_input(ev), d.dinput.rot], [false, rot0])
	d.name_edit.release_focus()
	eq(tag + ": §1.3 save / apply keep their focus anchors", [d.save_btn.get_meta("focus_key", ""), d.apply_btn.get_meta("focus_key", "")], ["layout/save", "layout/apply"])


## R9b (R9d §5, user decision 2026-11-02): the initial composition fits (E inside the map less 8 px) at the
## default 75 %; only F05 / F06 may instead open at a labelled adapted zoom with the real percent; never a silent
## fit, never a blocked combination signed off.
func _camera_checks(tag: String, f: String, view) -> void:
	var cm: Dictionary = view.camera_model
	if f == "F01" and view == fm.view and vp.size == Vector2i(1280, 720):
		ok(tag + ": R9d5 E8 resolved at unchanged 75%", not cm.has("blocked") and cm["V"].grow(-8).encloses(cm["E"]), cm)
	if cm.has("blocked"):
		# B-CAMERA-FIT (R9d §5): no pan can bring E into this net map; the product must detect and report it, and
		# the combination is NOT signed off — measured V / I / U and the space-taking controls go to design / PM.
		ok(tag + ": B-CAMERA-FIT detected (measured, not signed off)", not cm.get("fits", true) and String(cm["blocked"]).begins_with("B-CAMERA-FIT"), cm)
		var ctl := {}
		for n in ["Root/TopBar", "Root/StatusBar"]:
			ctl[n] = fm.get_node(n).get_global_rect()
		ctl["map_tools"] = fm.map_tools.get_global_rect()
		ctl["tutorial_card"] = fm.tutorial_card.get_global_rect() if fm.tutorial_card.is_visible_in_tree() else Rect2()
		ctl["view"] = view.get_global_rect()
		r3_records.append({"camera_blocked": tag, "field": f, "V": cm["V"], "I": cm["I"], "E": cm["E"], "U": cm["U"], "zoom_pct": view.basis.zoom_pct(),
			"need": Vector2(cm["E"].size.x + 16, cm["E"].size.y + 16), "controls": ctl})
		return
	ok(tag + ": §5 E inside the map less 8 px", cm.get("fits", false), cm)
	ok(tag + ": measured E really has all four 8px margins", cm["V"].grow(-8).encloses(cm["E"]), cm)
	# R9g-3 (user decision 2026-11-03, COVER-1920): on the main map T always covers V.grow(2) at the initial / reset
	# view (no gray edge), or the combination is reported blocked with V / T / E.
	if view.cover_fit_allowed():
		var T: Rect2 = view.terrain_rect()
		var V: Rect2 = Rect2(view.map_rect())
		ok(tag + ": COVER — production terrain covers the map (+2 px) at the initial view", cm.get("cover", "") in ["covered", "viewport-fit"]
			and T.encloses(V.grow(2.0)), [cm.get("cover", ""), V, T])
		r3_records.append({"cover": tag, "field": f, "V": V, "T": T, "E": cm.get("E"), "I": cm.get("I"), "zoom_pct": view.basis.zoom_pct(),
			"mode": cm.get("cover", ""), "note": view.initial_fit_note})
	if cm.get("cover", "") == "viewport-fit":
		ok(tag + ": viewport fit only where 75 % could not cover (zoom raised from the composed one)", view.basis.zoom_pct() > int(cm.get("from_pct", 75)), cm)
		eq(tag + ": label = 适配视口 · real percent", view.initial_fit_note, "适配视口 · %d%%" % view.basis.zoom_pct())
		var saved_origin: Vector2i = view.basis.origin
		var saved_fit: int = view.basis.fit
		var saved_zi: int = view.basis.zi
		for lower in range(75, view.basis.zoom_pct()):
			view.basis.zi = -1
			view.basis.fit = lower
			var tr: Rect2 = view.terrain_rect()
			var needed := Rect2(view.map_rect()).grow(2)
			ok(tag + ": lower supported percent cannot cover %d" % lower, tr.size.x < needed.size.x or tr.size.y < needed.size.y, [tr.size, needed.size])
		view.basis.zi = saved_zi
		view.basis.fit = saved_fit
		view.basis.origin = saved_origin

	elif cm.get("adapted", false):
		ok(tag + ": adapted zoom only for F05 / F06 (user decision)", f in ["F05", "F06"], f)
		eq(tag + ": label = 适配初始地块 · real percent", view.initial_fit_note, "适配初始地块 · %d%%" % view.basis.zoom_pct())
	else:
		eq(tag + ": default zoom 75 %", view.basis.zoom_pct(), 75)
		# R9g (A3a terrain T-P2-01): F05 / F06 at 1280 always name the initial-land composition with the real
		# percent, also when the default 75 % fits; other fields / 1920 carry no label.
		var narrow_adapt: bool = f in ["F05", "F06"] and view.get_viewport_rect().size.x < 1600.0
		eq(tag + ": adapted label only for F05 / F06 at 1280 (real percent)", view.initial_fit_note, ("适配初始地块 · %d%%" % view.basis.zoom_pct()) if narrow_adapt else "")


## R9c: real global rects of the shell parts R9d3 §1 gives exact values for (evidence for A3; not asserted here).
func _shell_rects() -> Dictionary:
	var out := {}
	var parts := {"brand": fm.brand_box, "time": fm.operating_time, "coins": fm.top_coins, "rp": fm.top_rp, "map_tools": fm.map_tools,
		"zoom_out": fm.zoom_out_btn, "fit": fm.fit_btn, "zoom_in": fm.zoom_in_btn, "layout": fm.layout_btn, "inspector": fm.inspector,
		"income": fm.overview.income_card, "path": fm.overview.path, "summary": fm.overview.summary_card, "footer_left": fm.footer_left_btn,
		"footer_right": fm.footer_right_btn, "land_chip": fm.land_chip, "tutorial": fm.tutorial_card, "menu": fm.menu, "nav_build": fm.nav_build_btn,
		"sel_foot": fm.panel.foot_card, "sel_params": fm.panel.params_card, "sel_path": fm.panel.path, "sel_warn": fm.panel.warn_box,
		"sel_move": fm.panel.move_btn, "sel_gen": fm.panel.gen_btn, "sel_upgrade": fm.panel.upgrade_btn, "sel_cancel": fm.panel.cancel_build_btn,
		"sel_confirm": fm.panel.confirm_build_btn}
	if fm.menu != null and fm.menu.visible and fm.menu._end != null and not fm.menu._buttons.is_empty():
		parts["menu_first"] = fm.menu._buttons[fm.cat.kind_order[0]]; parts["menu_end"] = fm.menu._end
	parts["sel_detail"] = fm.panel.detail_btn
	parts["end_card"] = fm.overview.end_card; parts["round_card"] = fm.overview.round_card; parts["next_card"] = fm.overview.next_card
	parts["bankrupt_bar"] = fm.bankrupt_bar; parts["land_line"] = fm.land_line; parts["ov_title"] = fm.overview.title
	if fm.dialog.visible:
		parts["exp_box"] = fm.dialog.box; parts["exp_preview"] = fm.dialog.preview_box; parts["exp_ok"] = fm.dialog.ok_btn; parts["exp_cancel"] = fm.dialog.cancel_btn
	var inf = fm.information
	if inf != null and inf.visible and inf.region_grid != null:
		parts["reg_title"] = inf.page_title; parts["reg_back"] = inf.back; parts["reg_grid"] = inf.region_grid; parts["reg_tab"] = inf.nav["region"]; parts["reg_line"] = inf.get_node("Margins/Root/Line"); parts["reg_scroll"] = inf.scroll
		for f in ["F01", "F04"]:
			if inf.region_cards.has(f):
				var rc: Dictionary = inf.region_cards[f]
				parts["reg_card_" + f] = rc["cover"].get_parent().get_parent(); parts["reg_cover_" + f] = rc["cover"]
				parts["reg_foot_" + f] = rc["foot"]; parts["reg_btn_" + f] = rc["button"]; parts["reg_cap_" + f] = rc["caption"]
	for k in parts:
		var c: Control = parts[k]
		if c != null and c.is_visible_in_tree():
			var r: Rect2 = c.get_global_rect()
			out[k] = [roundi(r.position.x), roundi(r.position.y), roundi(r.size.x), roundi(r.size.y)]
	return out



## R9g-4: actual control rectangles and production V/T/E, including unapproved gray-band combos.
## Read-only measurement; does not alter camera rules or turn uncovered combos into passes.
static func _g4_rect(c: Control) -> Array:
	var r := c.get_global_rect()
	return [r.position.x, r.position.y, r.size.x, r.size.y]

func _r9g4_measure(tag: String, pid: String) -> void:
	if not pid in ["A-01", "A-02", "A-03", "A-05", "A-11", "STATE-BANKRUPT", "EXP-01", "EXP-02", "EXP-04", "LAY-01", "LAY-02", "REG-LIST"]: return
	var r := {"r9g4": tag, "page": pid, "rects": _shell_rects(), "font_weight": "600 legal fallback unchanged", "overview_viewport": _g4_rect(fm.overview), "footer_separator": _g4_rect(fm.footer_sep)}
	var v = fm.view
	var V := Rect2(v.map_rect())
	var T: Rect2 = v.terrain_rect()
	var E: Rect2 = v.camera_model.get("E", Rect2())
	var ix := V.intersection(T)
	r["VTE"] = {"V": [V.position.x,V.position.y,V.size.x,V.size.y], "T": [T.position.x,T.position.y,T.size.x,T.size.y],
		"E": [E.position.x,E.position.y,E.size.x,E.size.y], "uncovered_px": V.get_area()-ix.get_area(),
		"covers_2px": T.encloses(V.grow(2)), "zoom_pct": v.basis.zoom_pct(), "note": v.initial_fit_note,
		"coverage_dx": [V.end.x+2-T.end.x,V.position.x-2-T.position.x], "coverage_dy": [V.end.y+2-T.end.y,V.position.y-2-T.position.y],
		"content_dx": [V.position.x+8-E.position.x,V.end.x-8-E.end.x], "content_dy": [V.position.y+8-E.position.y,V.end.y-8-E.end.y]}
	if fm.overview.visible:
		r["overview_fonts"] = [fm.overview.summary_title.get_theme_font_size("font_size"),fm.overview.summary_rows["devices"].get_theme_font_size("font_size")]
		if fm._hz_applied > 0:
			for c in [fm.overview.income_card, fm.overview.path, fm.overview.summary_card, fm.overview.end_card, fm.overview.round_card, fm.overview.next_card]:
				if c.visible: ok(tag+": G2 core card fully inside unscrolled overview", fm.overview.get_global_rect().grow(0.5).encloses(c.get_global_rect()), _g4_rect(c))
	if fm.panel.is_visible_in_tree() and fm.panel.path.is_visible_in_tree() and fm._hz_applied > 0:
		ok(tag+": G2 selection path fully inside unscrolled details", fm.panel.details_scroll.get_global_rect().grow(0.5).encloses(fm.panel.path.get_global_rect()), [_g4_rect(fm.panel.details_scroll),_g4_rect(fm.panel.path)])
	if fm.bankrupt_bar.is_visible_in_tree():
		r["restart"] = _g4_rect(fm.bankrupt_round_btn)
		eq(tag+": G2 end strip 60", fm.bankrupt_bar.size.y, 60.0)
		eq(tag+": G2 restart button height", fm.bankrupt_round_btn.size.y, 36.0 if fm.ui_pct > 100 else 32.0)
		ok(tag+": G2 restart x mapLeft+404", absf(fm.bankrupt_round_btn.global_position.x-fm.bankrupt_bar.global_position.x-404)<0.5, r["restart"])
	if fm.tutorial_card.is_visible_in_tree(): r["tutorial_buttons"] = fm.tutorial_btns.get_children().map(func(c): return _g4_rect(c))
	if fm.menu.visible and fm.menu.list_note != null: r["build_note"] = _g4_rect(fm.menu.list_note)
	if fm.dialog.visible:
		var d = fm.dialog
		r["exp"] = {"research":_g4_rect(d.research_btn), "preview":_g4_rect(d.preview_box), "terrain": d.preview.terrain_rect(),
			"drawn_canvas": _g4_rect(d.preview), "body_font":d.info.get_theme_font_size("font_size"), "shadow":d.box.get_theme_stylebox("panel").get("modal_shadow"),
			"money_images": d.info.rich.get_parsed_text()}
		ok(tag+": G2 proportional production preview covers its box", d.preview.get_global_rect().grow(0.01).encloses(d.preview_box.get_global_rect()), r["exp"])
		if pid == "EXP-01": eq(tag+": G2 sole research primary width", d.research_btn.size.x, float([240,264,288][[100,125,150].find(fm.ui_pct)]))
	if fm.layout_dlg.visible:
		var d = fm.layout_dlg
		r["layout"] = {"tabs":_g4_rect(d.lay_tabs), "tab_header":_g4_rect(d.lay_tabs.get_tab_bar()), "tab_list":_g4_rect(d.lay_tabs.get_current_tab_control()), "ops":_g4_rect(d.tab_ops), "actions":_g4_rect(d.actions), "path":_g4_rect(d.draft_path),
			"forecast":_g4_rect(d.fc_card), "purchase":_g4_rect(d.buy_card), "path_names":d.draft_path.node_names.map(func(c): return _g4_rect(c)),
			"path_states":d.draft_path.node_states.map(func(c): return _g4_rect(c)), "purchase_rows":d.buy_card.get_child(0).get_children().map(func(c): return [String(c.name),_g4_rect(c)]),
			"confirm_text":d.ask.info.text if d.ask.visible else ""}
		if pid == "LAY-01":
			eq(tag+": G2 fixed core card heights", [d.draft_path.size.y,d.fc_card.size.y,d.buy_card.size.y], [152.0,160.0,200.0])
			eq(tag+": G2 fixed 88px footer", d.actions.size.y, 88.0)
			eq(tag+": G2 fixed tab operations", d.tab_ops.size.y, 32.0)
			eq(tag+": G2 fixed tab header", d.lay_tabs.get_tab_bar().size.y, 32.0)
			eq(tag+": G2 fixed tab list", d.lay_tabs.get_current_tab_control().size.y, 160.0 if vp.size.x >= 1600 else 64.0)
			ok(tag+": G2 footer ends 12px above window bottom", absf(d.actions.get_global_rect().end.y-vp.size.y+12)<0.5, _g4_rect(d.actions))
	r3_records.append(r)


func _r9g5_measure(tag: String, pid: String) -> void:
	await _r9g6_measure(tag, pid)
	var r := {"r9g5":tag, "page":pid, "tool_info":_g4_rect(fm.tool_info), "land_line":_g4_rect(fm.land_line)}
	if not fm.information.visible and not fm.dialog.visible and not fm.layout_dlg.visible and fm.map_tools.is_visible_in_tree():
		eq(tag+": G4 tool left padding12", fm.tool_info.global_position.x-fm.map_tools.global_position.x, 12.0)
		var buttons := [fm.zoom_out_btn,fm.fit_btn,fm.zoom_in_btn,fm.layout_btn]
		for i in 3:
			eq(tag+": G4 tool button gap8", buttons[i+1].global_position.x-buttons[i].get_global_rect().end.x,8.0)
		if fm.land_chip.is_visible_in_tree():
			eq(tag+": G4 chip left14",fm.land_chip.global_position.x-fm.map_area.global_position.x,14.0)
			eq(tag+": G4 chip bottom12",fm.map_area.get_global_rect().end.y-fm.land_chip.get_global_rect().end.y,12.0)
		if fm._hz_applied>0 and fm.tutorial_card.is_visible_in_tree():
			for b in fm.tutorial_btns.get_children(): eq(tag+": G4 guide button y68",b.global_position.y-fm.tutorial_card.global_position.y,68.0)
			eq(tag+": G4 guide text left12",fm.tutorial_card_title.global_position.x-fm.tutorial_card.global_position.x,12.0)
	if pid=="A-02" and fm._hz_applied>0:
		var p = fm.panel
		r["risk"]={"summary":p.warn.text,"full":p.warn_full,"box":_g4_rect(p.warn_box),"label":_g4_rect(p.warn),"link":_g4_rect(p.warn_link)}
		eq(tag+": G4 risk box80",p.warn_box.size.y,80.0)
		eq(tag+": G4 risk summary two24 frames",p.warn.size.y,48.0)
		eq(tag+": G4 actual shaped risk line step24",maxi(p.warn.get_line_height(0),p.warn.get_line_height(1))+p.warn.get_theme_constant("line_spacing"),24)
		eq(tag+": G4 risk detail row y52",p.warn_link.global_position.y-p.warn_box.global_position.y,52.0)
		eq(tag+": G4 risk detail row24",p.warn_link.size.y,24.0)
		ok(tag+": G4 risk summary includes condition and direct consequence",p.warn.text.contains("无相邻散热") and p.warn.text.contains("寿命损失") and p.warn.text.contains("热损坏"),p.warn.text)
		var world_before: Dictionary=fm.session.world.duplicate(true)
		var path_before: Rect2=p.path.get_global_rect()
		p.warn_link.grab_focus()
		p.warn_link.pressed.emit()
		await still_frames(3)
		ok(tag+": G4 full risk detail visible and unchanged",fm.confirm.visible and fm.confirm.info.text==p.warn_full,fm.confirm.info.text)
		# R9g14b8 (W2): the no-cooler copy says "热量超过 100 后" (was "超过 100 热量后"); the threshold is still there.
		ok(tag+": G4 detail retains threshold and loss",(fm.confirm.info.text.contains("100 热量") or R3S.plain(fm.confirm.info.text).contains("热量超过 100")) and fm.confirm.info.text.contains("10 秒寿命") and fm.confirm.info.text.contains("修后暂停"),fm.confirm.info.text)
		fm.confirm.confirmed.emit("risk_details")
		await still_frames(2)
		ok(tag+": G4 read-only detail closes",not fm.confirm.visible)
		eq(tag+": G4 detail does not mutate world",fm.session.world,world_before)
		eq(tag+": G4 detail keeps core path placement",p.path.get_global_rect(),path_before)
		ok(tag+": G4 detail returns focus to its entry",p.warn_link.has_focus())
		p.warn_link.pressed.emit()
		await still_frames(2)
		var esc := InputEventKey.new()
		esc.keycode=KEY_ESCAPE
		esc.pressed=true
		fm._unhandled_key_input(esc)
		await still_frames(2)
		ok(tag+": G4 Esc closes detail and restores focus",not fm.confirm.visible and p.warn_link.has_focus())
		eq(tag+": G4 Esc remains read-only",fm.session.world,world_before)
	if fm.dialog.visible:
		var d=fm.dialog
		var line_h: int=[24,26,28][[100,125,150].find(fm.ui_pct)]
		var fs: int=d.caption.get_theme_font_size("font_size")
		var step: int=maxi(d.caption.get_line_height(0),d.caption.get_line_height(1))+d.caption.get_theme_constant("line_spacing")
		r["caption"]={"rect":_g4_rect(d.caption),"text":d.caption.text,"row_step":step,"font":fs}
		eq(tag+": G4 caption two lines",d.caption.get_line_count(),2)
		eq(tag+": G4 caption row step",step,line_h)
		eq(tag+": G4 caption frame height",d.caption.size.y,float(2*line_h))
		if pid=="EXP-02":
			var q: Dictionary=d.ok_btn.price_rects()
			r["price_button"]={"rect":_g4_rect(d.ok_btn),"text":d.ok_btn.text,"amount":d.ok_btn.amount,"parts":q}
			eq(tag+": G4 coin-number gap4",q["amount"].position.x-q["coin"].end.x,4.0)
			ok(tag+": G4 full price group centred",absf(q["prefix"].position.x-(d.ok_btn.size.x-q["amount"].end.x))<0.01,q)
			ok(tag+": G4 full price fits native button",q["width"]<=d.ok_btn.size.x-24 and d.ok_btn.amount!="" and not d.ok_btn.disabled,q)
	if pid=="EXP-04":
		ok(tag+": G4 unavailable purchase remains disabled",fm.dialog.ok_btn.disabled)
	if pid=="REG-LIST":
		var d=fm.information
		var px: int=[16,18,20][[100,125,150].find(fm.ui_pct)]
		for f in d.region_cards:
			var ic: TextureRect=d.region_cards[f]["fee_coin"]
			if ic.visible: eq(tag+": G4 fee coin size "+f,ic.size,Vector2(px,px))
		if vp.size.x==1920 and fm.ui_pct==100:
			# R9g14b6: was 222 / 566. The page head / state lines above the grid are 3 px taller in Source Han Sans
			# (line box +1–2 px per line); the cards themselves keep their height (row step 344 unchanged).
			eq(tag+": G4 region first row222 (b6: 225)",d.region_grid.get_child(0).global_position.y,225.0)
			eq(tag+": G4 region second row566 (b6: 569)",d.region_grid.get_child(3).global_position.y,569.0)
	if pid=="LAY-01":
		var sb=fm.layout_dlg.buy_card.get_theme_stylebox("panel")
		eq(tag+": G4 purchase card gradient top",sb.bg_color,Color("#1A2A32"))
		eq(tag+": G4 purchase card gradient bottom",sb.bg_bottom,Color("#13222A"))
		eq(tag+": G4 purchase card border",sb.border_color,Color("#344C56"))
		eq(tag+": G4 purchase card radius",sb.radius,9.0)
	if pid=="LAY-02":
		ok(tag+": G4 quote modal casts native shadow",fm.layout_dlg.ask.box.get_theme_stylebox("panel").modal_shadow)
	r3_records.append(r)


## A3 R9g5d: assert the exposed consumer, including the previously missed single-field branch.
func _r9g6_measure(tag: String, pid: String) -> void:
	if fm.information.visible or fm.dialog.visible or fm.layout_dlg.visible or not fm.map_tools.is_visible_in_tree():
		return
	# Only pages with an unobscured toolbar; modal dimming is not a toolbar colour failure.
	if pid not in ["A-01", "A-INCOME-PENDING", "A-02", "A-03", "A-05", "A-11", "STATE-BANKRUPT"]:
		return
	await RenderingServer.frame_post_draw
	var img: Image = vp.get_texture().get_image()
	var bar: Rect2 = fm.map_tools.get_global_rect()
	var sample := Vector2i(bar.position + Vector2(1, bar.size.y / 2))
	var rgb: String = img.get_pixelv(sample).to_html(false)
	eq(tag+": G5 toolbar actual exposed pixel #17272D", rgb, "17272d")
	var record := {"r9g6":tag, "page":pid, "toolbar":_g4_rect(fm.map_tools), "sample":[sample.x,sample.y], "rgb":rgb,
		"info":_g4_rect(fm.tool_info), "row":_g4_rect(fm.tool_info_row), "land":_g4_rect(fm.land_line)}
	if fm.ui_pct == 100 and fm.tutorial_card.is_visible_in_tree():
		var top: float = fm.tutorial_card.global_position.y
		eq(tag+": G5 tutorial height116",fm.tutorial_card.size.y,116.0)
		eq(tag+": G5 tutorial title font14",fm.tutorial_card_title.get_theme_font_size("font_size"),14)
		var nodes := [fm.tutorial_card_title,fm.tutorial_card_label,fm.tutorial_card_note,fm.tutorial_btns]
		var ys := [10.0,35.0,56.0,79.0]
		var hs := [21.0,18.0,18.0,28.0]
		var boxes: Array = []
		for i in nodes.size():
			boxes.append(_g4_rect(nodes[i]))
			ok(tag+": G5 guide row%d y tolerance1"%i,absf(nodes[i].global_position.y-top-ys[i])<=1.0,boxes[-1])
			eq(tag+": G5 guide row%d height"%i,nodes[i].size.y,hs[i])
		record["guide"] = boxes
	if fm._hz_applied > 0 and fm.field_tabs.get_child_count()==1 and fm.field_tabs.get_child(0) is Label:
		eq(tag+": G5 single-field row24",fm.tool_info_row.size.y,24.0)
		eq(tag+": G5 single-field info44",fm.tool_info.size.y,44.0)
		eq(tag+": G5 single-field top4",fm.tool_info.global_position.y-bar.position.y,4.0)
		eq(tag+": G5 single-field land y28",fm.land_line.global_position.y-bar.position.y,28.0)
		eq(tag+": G5 single-field land20",fm.land_line.size.y,20.0)
		eq(tag+": G5 single-field unchanged glyph size",fm.field_title.get_theme_font_size("font_size"),roundi(14*fm.ui_scale))
		eq(tag+": G5 toolbar remains52",bar.size.y,52.0)
	r3_records.append(record)


# ---------------------------------------------------------------- R9g14 (locked copy / titles / coin icons / 125 top bar)


## Visible texts (Label / Button, in the tree) under n.
func _visible_texts(n: Node) -> Array:
	var out: Array = []
	for c in _all_nodes(n):
		if (c is Label or c is Button) and (c as Control).is_visible_in_tree() and String(c.text) != "":
			out.append(c.text)
	return out


## A MoneyLabel / price button really draws coin icon + value: the plain text is transparent and the drawn
## text has no word 金币 (the icon stands for it).
func _coin_drawn(l: Label) -> Dictionary:
	var rich: RichTextLabel = l.get("rich")
	return {"money_label": rich != null, "follow": l.get("follow_label"), "plain_hidden": l.get_theme_color("font_color").a == 0.0,
		"drawn": rich.get_parsed_text() if rich != null else "", "text": l.text}


## tasks/UI-IMPL-R3-R9g14-CLAUDE-DEV-BATCH1.md: every item asserted on the real visible consumer.
func case_r9g14() -> void:
	begin("R9g14")
	var lv := RegEx.new()
	lv.compile("(^|[^A-Za-z0-9-])L[0-9]")
	# C2-A03-LEVEL-TEXT (r9-design-a3-response §7): L{n} -> 等级 {n}, the real level (no +1).
	var w := demo_world()
	w["researched"] = MakeSaveS.closure(cat, ["T1-01"])
	w["coins_uC"] = "5000000000"
	await mount_world("s-r9g14-level", w)
	await ticks(2)
	var g1 := dev_id("G1")
	var c1 := dev_id("C1")
	fm.h_select(g1)
	await still_frames(2)
	eq("R9g14 level: G1 at level 0", World.device(fm.session.world, g1)["level"], 0)
	# R9g14b2 (A-03 decision 7): the subtitle is 已建设 · <status>, no level; the level stays in the body.
	ok("R9g14 level: selected sub 已建设 · status (b2: no level)", fm.panel.hero_sub.is_visible_in_tree() and fm.panel.hero_sub.text.begins_with("已建设 · ") and not fm.panel.hero_sub.text.contains("等级"), fm.panel.hero_sub.text)
	ok("R9g14 level: detail body 等级 0 · 已付", fm.panel.body.text.contains("等级 0 · 已付 "), fm.panel.body.text)
	ok("R9g14 level: upgrade tooltip 升级到 等级 1", fm.panel.upgrade_btn.tooltip_text.begins_with("升级到 等级 1 · 费用 "), fm.panel.upgrade_btn.tooltip_text)
	var vis := _visible_texts(fm)
	ok("R9g14 level: no visible L{n} on the map (G1 selected, level 0)", not vis.any(func(t): return lv.search(t) != null), vis)
	ok("R9g14 level: real upgrade G1 level 0 -> 1", fm.session.submit("upgrade", [g1, 0])["ok"])
	await job_idle()
	fm.h_select(0)
	fm.h_select(g1)
	await still_frames(2)
	eq("R9g14 level: G1 at level 1", World.device(fm.session.world, g1)["level"], 1)
	ok("R9g14 level: selected sub 已建设 · status after the upgrade (b2: no level; real level 1 in the body)", fm.panel.hero_sub.text.begins_with("已建设 · ") and not fm.panel.hero_sub.text.contains("等级"), fm.panel.hero_sub.text)
	ok("R9g14 level: detail body 等级 1 · 已付", fm.panel.body.text.contains("等级 1 · 已付 "), fm.panel.body.text)
	vis = _visible_texts(fm)
	ok("R9g14 level: no visible L{n} on the map (G1 selected, level 1)", not vis.any(func(t): return lv.search(t) != null), vis)
	fm.h_select(c1)
	await still_frames(2)
	ok("R9g14 level: C1 params row 等级 / 0 (label 等级, value the real level)", fm.panel.detail.get("params", []).has(["等级", "0"]), fm.panel.detail.get("params"))
	ok("R9g14 level: C1 sub 已建设 · status (b2: no level)", fm.panel.hero_sub.text.begins_with("已建设 · ") and not fm.panel.hero_sub.text.contains("等级"), fm.panel.hero_sub.text)
	fm.h_select(0)
	# 设备 page: rows, the detail value and the titles (C2-DEV-LIST-TITLE).
	fm.information_buttons["devices"].pressed.emit()
	await still_frames(1)
	var p = fm.information
	p.device_id = 0
	p._refresh()
	await still_frames(1)
	eq("R9g14 title: DEV-LIST 设备 · 列表", p.page_title.text, "设备 · 列表")
	var row_names: PackedStringArray = []
	for id in p.device_buttons:
		row_names.append((p.device_buttons[id].get_parent().get_child(0).get_node("Name") as Label).text)
	# R9g14b2 (DEV-LIST decision 8): rows are #id name, no level suffix; the level stays on DEV-DETAIL (below).
	ok("R9g14 level: device rows #id name (b2: no · 等级 n)", row_names.size() == 8 and Array(row_names).all(func(t): return not t.contains("等级")), row_names)
	ok("R9g14 level: G1 row #id 风力发电机 (b2)", Array(row_names).has("#%d %s" % [g1, cat.kinds["G1"]["name"]]), row_names)
	p.choose_device(g1)
	p._refresh()
	await still_frames(1)
	eq("R9g14 level: DEV-DETAIL 等级 row value = real level", [p.dev_rows["level"].get_meta("row").get_child(0).get_node("Key").text, p.dev_rows["level"].text], ["等级", "1"])
	eq("R9g14 title: DEV-DETAIL unchanged", p.page_title.text, "设备 · 详情")
	vis = _visible_texts(p)
	ok("R9g14 level: no visible L{n} on the 设备 page", not vis.any(func(t): return lv.search(t) != null), vis)
	# 研究 page: titles (C2-RES-PAGE-TITLE / C2-CL-RES-LIST-TITLE / C2-CL-RES-LOCKED-TITLE), 初始科技 (C2-CL-RES-CARD-STATUS-TEXT).
	fm.information_buttons["research"].pressed.emit()
	await still_frames(1)
	p.tech_detail = ""
	p._refresh()
	eq("R9g14 title: RES-LIST 研究 · 列表", p.page_title.text, "研究 · 列表")
	ok("R9g14 status: T1-00 card ends 初始科技", p.research_cards["T1-00"]["info"].text.ends_with(" · 初始科技"), p.research_cards["T1-00"]["info"].text)
	ok("R9g14 status: researched T1-01 keeps 已生效", p.research_cards["T1-01"]["info"].text.ends_with(" · 已生效"), p.research_cards["T1-01"]["info"].text)
	var rw: Dictionary = fm.session.world
	var open_nid := ""
	var locked_nid := ""
	for nid in cat.node_order:
		if nid in rw["researched"]: continue
		var all_pre: bool = cat.nodes[nid]["prereqs"].all(func(x): return x in rw["researched"])
		if all_pre and open_nid == "": open_nid = nid
		if not all_pre and locked_nid == "": locked_nid = nid
		var info: String = p.research_cards[nid]["info"].text
		ok("R9g14 status: unresearched %s not 初始科技 / 已生效" % nid, not info.ends_with("初始科技") and not info.ends_with("已生效"), info)
	p.show_tech(open_nid)
	p._refresh()
	eq("R9g14 title: RES-DETAIL (%s, prerequisites done) 研究 · 详情" % open_nid, p.page_title.text, "研究 · 详情")
	p.show_tech(locked_nid)
	p._refresh()
	eq("R9g14 title: RES-LOCKED (%s, prerequisite missing) 研究 · 锁定" % locked_nid, p.page_title.text, "研究 · 锁定")
	p.show_tech("T1-00")
	p._refresh()
	eq("R9g14 title: researched T1-00 detail 研究 · 详情", p.page_title.text, "研究 · 详情")
	# 运营 page money (C2-OPS-MONEY-VISIBILITY icon part).
	fm.information_buttons["operations"].pressed.emit()
	await still_frames(2)
	p._refresh()
	await still_frames(2)
	for k in [["coins", p.cash_rows["coins"]], ["p0", p.ops_rows["p0"]]]:
		var m := _coin_drawn(k[1])
		ok("R9g14 money: OPS %s drawn as coin icon + value" % k[0], m["money_label"] and m["follow"] and m["plain_hidden"] and m["text"].contains(" 金币") and not m["drawn"].contains("金币") and m["drawn"].strip_edges() != "", m)
	ok("R9g14 money: OPS price drawn [icon] n/电量", _coin_drawn(p.ops_rows["p0"])["drawn"].ends_with("/电量"), _coin_drawn(p.ops_rows["p0"]))
	eq("R9g14 money: OPS value right aligned", p.cash_rows["coins"].horizontal_alignment, HORIZONTAL_ALIGNMENT_RIGHT)
	r3_records.append({"r9g14": "ops money", "coins": _coin_drawn(p.cash_rows["coins"]), "p0": _coin_drawn(p.ops_rows["p0"])})
	# 区域 REG-DETAIL / REG-LOCKED money (C2-REG-DETAIL-MONEY).
	fm.information_buttons["region"].pressed.emit()
	await still_frames(1)
	p.show_region("F01")
	p._refresh()
	await still_frames(2)
	var rc := _coin_drawn(p.rd_rows["c"])
	ok("R9g14 money: REG-DETAIL 扩建费用 coin icon + value", rc["money_label"] and rc["plain_hidden"] and rc["text"].contains(" 金币") and not rc["drawn"].contains("金币"), rc)
	p.show_region("F02")
	p._refresh()
	await still_frames(2)
	for k in ["b", "c"]:
		var m := _coin_drawn(p.rd_rows[k])
		ok("R9g14 money: REG-LOCKED row %s coin icon + value" % k, m["money_label"] and m["plain_hidden"] and m["text"].contains(" 金币") and not m["drawn"].contains("金币"), m)
	var sub := _coin_drawn(p.rd_sub)
	# R9g14b2 (REG-LOCKED decision 9): the card line ends [coin] 2000 — no 启用费, no grouping.
	ok("R9g14 money: REG-LOCKED card line coin icon + value (b2: no 启用费, no grouping)", sub["money_label"] and sub["plain_hidden"] and sub["text"] == "待启用 · 初始 %d 格 · %d 金币" % [fm.session.field_enable_quote("F02")["initial_cell_count"], cat.fields["F02"]["activation_C"]] and not sub["drawn"].contains("金币") and not sub["drawn"].contains("启用费") and not sub["drawn"].contains(","), sub)
	r3_records.append({"r9g14": "reg money", "detail_c": rc, "locked_b": _coin_drawn(p.rd_rows["b"]), "locked_c": _coin_drawn(p.rd_rows["c"]), "sub": sub})
	await unmount_fm()
	_release_holder()
	# FLOW-ACTIVATE / FLOW-REPAIR buttons (C2-FLOW-REPAIR-MONEY): prefix + coin + amount, text kept.
	for pid in ["FLOW-ACTIVATE", "FLOW-REPAIR"]:
		await stage_flow(pid, "r9g14-" + pid, Vector2i(1280, 720), 100, [])
		var dlg = fm.information.confirmation if pid == "FLOW-ACTIVATE" else fm.confirm
		var b = dlg.ok_btn
		var want_prefix := "确认启用 · " if pid == "FLOW-ACTIVATE" else "确认热修 · "
		var m := RegEx.create_from_string("([0-9][0-9,.]*) 金币$").search(b.text)
		ok("R9g14 money: %s button text kept (prefix + amount 金币)" % pid, dlg.visible and b.text.begins_with(want_prefix) and m != null, b.text)
		eq("R9g14 money: %s button draws prefix / coin / amount" % pid, [b.get("prefix"), b.get("amount"), b.get_theme_color("font_color").a], [want_prefix, m.get_string(1) if m != null else "", 0.0])
		var pr: Dictionary = b.price_rects()
		ok("R9g14 money: %s coin inside the button" % pid, Rect2(Vector2.ZERO, b.size).encloses(pr["coin"]) and pr["width"] <= b.size.x, [pr, b.size])
		r3_records.append({"r9g14": pid, "text": b.text, "prefix": b.get("prefix"), "amount": b.get("amount"), "rect": _g4_rect(b), "price_rects": str(pr)})
		await unmount_fm()
		_release_holder()
	# Other confirm dialogs keep their plain text (no amount parsed).
	await stage_flow("FLOW-END", "r9g14-FLOW-END", Vector2i(1280, 720), 100, [])
	eq("R9g14 money: FLOW-END button without amount unchanged", [fm.confirm.ok_btn.text, fm.confirm.ok_btn.get("amount")], ["确认结束本轮", ""])
	await unmount_fm()
	_release_holder()
	# C2-SHELL-125-Y (R9d4 §1.1): 1280 @ 125 / 150 top bar time / coins / research blocks y8, h40.
	for pct in [125, 150]:
		await mount_world("s-r9g14-top-%d" % pct, demo_world(), Vector2i(1280, 720), pct)
		await ticks(1)
		await still_frames(2)
		var rects := _shell_rects()
		for k in ["time", "coins", "rp"]:
			eq("R9g14 shell: 1280@%d %s y8 / h40" % [pct, k], [rects.get(k, [0, -1, 0, -1])[1], rects.get(k, [0, -1, 0, -1])[3]], [8, 40])
		r3_records.append({"r9g14": "top bar 1280@%d" % pct, "rects": {"time": rects.get("time"), "coins": rects.get("coins"), "rp": rects.get("rp"), "brand": rects.get("brand")},
			"top_row": _g4_rect(fm.get_node("Root/TopBar/TopRow")), "top_bar": _g4_rect(fm.get_node("Root/TopBar"))})
		await unmount_fm()
		_release_holder()
	# RES-ALERT title (save fault, halted): 研究 · 告警.
	await mount_world("s-r9g14-alert", demo_world())
	await ticks(2)
	fm.session.store.fault = {"write": true}
	fm.prio_btn.pressed.emit()
	await still_frames(2)
	fm.information_buttons["research"].pressed.emit()
	await still_frames(1)
	fm.information._refresh()
	eq("R9g14 title: RES-ALERT 研究 · 告警 (halted)", [fm.session.state, fm.information.page_title.text], ["halted", "研究 · 告警"])
	ok("R9g14 status: T1-00 初始科技 under the alert", fm.information.research_cards["T1-00"]["info"].text.ends_with(" · 初始科技"), fm.information.research_cards["T1-00"]["info"].text)
	await unmount_fm()
	_release_holder()


## R9g14b2 screenshot-variant checks (tasks/UI-IMPL-R3-R9g14-CLAUDE-DEV-BATCH2.md items 1 / 5 / 8 / 9 / 10).
func _r9g14b2_info_checks(tag: String, pid0: String) -> void:
	var p = fm.information
	if pid0.begins_with("OPS-"):
		eq(tag + ": R9g14b2 right column title", p.cash_title.text, "现金与研究点明细" if pid0 == "OPS-DETAIL" else "当前经营结果")
		var ev := _coin_drawn(p.event_text)
		ok(tag + ": R9g14b2 明细 rows coin icon + value", ev["money_label"] and ev["plain_hidden"] and not ev["drawn"].contains("金币"), ev)
	if pid0 == "RES-DETAIL":
		eq(tag + ": R9g14b2 level tech text + gray note (b7: R3.plain)", [R3S.plain(p.rs_effects.text), R3S.plain(p.rs_note.text), p.rs_note.is_visible_in_tree()], [p.LEVEL_TECH_TEXT, p.LEVEL_TECH_NOTE, true])
	if pid0 == "DEV-LIST":
		var names: Array = []
		for id in p.device_buttons: names.append((p.device_buttons[id].get_parent().get_child(0).get_node("Name") as Label).text)
		ok(tag + ": R9g14b2 rows without · 等级 n", not names.is_empty() and names.all(func(t): return not t.contains("等级")), names)
	if pid0 == "REG-LOCKED":
		ok(tag + ": R9g14b2 card line without 启用费 / grouping", not p.rd_sub.text.contains("启用费") and not p.rd_sub.text.contains(","), p.rd_sub.text)
		var rr := _coin_drawn(p.rd_reasons)
		ok(tag + ": R9g14b2 reason 还差 N 金币 drawn coin + N", rr["money_label"] and rr["plain_hidden"] and RegEx.create_from_string("[0-9] 金币").search(rr["drawn"]) == null, rr)


## tasks/UI-IMPL-R3-R9g14-CLAUDE-DEV-BATCH2.md: every item asserted on the real visible consumer.
func case_r9g14b2() -> void:
	begin("R9g14b2")
	var lv := RegEx.new()
	lv.compile("(^|[^A-Za-z0-9-])L[0-9]")
	var w := demo_world()
	await mount_world("s-r9g14b2", w)
	await ticks(10)
	var p = fm.information
	var g1 := dev_id("G1")
	# 7 A-03: 已建设 · <真实状态>, muted grey; the build subtitle keeps the gold price.
	fm.h_select(g1)
	await still_frames(2)
	var st: String = MapOverlay.status_text(World.device(fm.session.world, g1), World.field_rec(fm.session.world, "F01"), MapOverlay.round_stopped(fm.session.world))[0]
	eq("R9g14b2 A-03: subtitle 已建设 · <status>", fm.panel.hero_sub.text, "已建设 · " + st)
	eq("R9g14b2 A-03: subtitle colour muted (design grey)", fm.panel.hero_sub.get_theme_color("font_color"), R3S.C_MUTED)
	var bm := _coin_drawn(fm.panel.body)
	ok("R9g14b2 money: panel body 已付 N 金币 drawn coin + N", bm["money_label"] and bm["text"].contains(" 金币") and not bm["drawn"].contains("金币"), bm)
	fm.h_select(0)
	# 6 L residual: build detail without a preview, help H02 / H05, tutorial TUT-03, MAX_LEVEL reason.
	var bd: Dictionary = fm.build_detail("G1", 0, [], false)
	ok("R9g14b2 level: build detail sub without L0", lv.search(String(bd.get("sub", ""))) == null, bd.get("sub"))
	var HelpS = load("res://src/formal/ui/help_panel.gd")
	var TutS = load("res://src/formal/ui/tutorial_panel.gd")
	for k in ["H02", "H05"]:
		# R9g14b3: 等级 is written 等\u2060级 (no break inside) in the help bodies.
		ok("R9g14b2 level: help %s without L{n}" % k, lv.search(HelpS.BODIES[k]) == null and HelpS.BODIES[k].contains("等\u2060级"), HelpS.BODIES[k])
	ok("R9g14b2 level: help H05 等级 0→等级 1→等级 2 (b3: no-break 等\u2060级\u00a0n; b5: \u200b break point before →; b7: no break before → (WJ), A4)", HelpS.BODIES["H05"].contains("等\u2060级\u00a00\u2060→等\u2060级\u00a01\u2060→等\u2060级\u00a02"), HelpS.BODIES["H05"])
	ok("R9g14b2 level: tutorial TUT-03 等级 1", lv.search(TutS.GOALS["TUT-03"]) == null and TutS.GOALS["TUT-03"].contains("等级 1"), TutS.GOALS["TUT-03"])
	eq("R9g14b2 level: MAX_LEVEL reason", ReasonsB2.text(cat, {"code": "MAX_LEVEL", "arg": null}), "已达本轮最高等级（等级 2）")
	# 1 RES-DETAIL level tech copy + gray note; other techs keep their effect lines and the full note.
	fm.information_buttons["research"].pressed.emit()
	await still_frames(1)
	p.show_tech("T1-01")
	p._refresh()
	await still_frames(1)
	eq("R9g14b2 RES-DETAIL: level tech text (design) (b7: R3.plain)", R3S.plain(p.rs_effects.text), "等级科技只取得逐座升级资格，不批量升级，不改变占地。满足条件后一次扣 研究点 并立即生效，没有倒计时。")
	eq("R9g14b2 RES-DETAIL: gray note (b7: R3.plain)", [R3S.plain(p.rs_note.text), p.rs_note.is_visible_in_tree(), p.rs_note.get_theme_color("font_color")], ["研究成功后必须保存成功，再显示完成。", true, R3S.C_MUTED])
	ok("R9g14b2 RES-DETAIL: no L{n}", lv.search(p.rs_effects.text) == null, p.rs_effects.text)
	var unlock_nid := ""
	for nid in cat.node_order:
		if not cat.nodes[nid]["unlock_buildings"].is_empty(): unlock_nid = nid; break
	p.show_tech(unlock_nid)
	p._refresh()
	ok("R9g14b2 RES-DETAIL: %s keeps 解锁 lines and the full note (b7: note on R3.plain)" % unlock_nid, p.rs_effects.text.begins_with("解锁 ") and R3S.plain(p.rs_note.text) == p.NOTE_FULL, [p.rs_effects.text, p.rs_note.text])
	# 10 OPS: 运营 · 列表 + 当前经营结果 by default; 详情 + 现金与研究点明细 once the detail is opened.
	fm.information_buttons["operations"].pressed.emit()
	await still_frames(2)
	p._refresh()
	eq("R9g14b2 OPS-LIST: titles", [p.page_title.text, p.cash_title.text], ["运营 · 列表", "当前经营结果"])
	var ev := _coin_drawn(p.event_text)
	ok("R9g14b2 money: OPS 明细 售电收入 N 金币 drawn coin + N", ev["money_label"] and ev["plain_hidden"] and ev["text"].contains(" 金币") and not ev["drawn"].contains("金币"), ev)
	var ot := _coin_drawn(p.operations_text)
	ok("R9g14b2 money: 经营明细 text drawn without the word 金币", ot["money_label"] and ot["text"].contains(" 金币") and not ot["drawn"].contains("金币"), ot["drawn"].substr(0, 400))
	p.events_latest()
	p._refresh()
	eq("R9g14b2 OPS-DETAIL: 最新明细 opens the detail titles", [p.page_title.text, p.cash_title.text], ["运营 · 详情", "现金与研究点明细"])
	p.show_page("operations")
	p._refresh()
	eq("R9g14b2 OPS-LIST: reopening the page is 列表 again", p.page_title.text, "运营 · 列表")
	p.show_ops_detail()
	p._refresh()
	eq("R9g14b2 OPS-DETAIL: show_ops_detail", [p.page_title.text, p.cash_title.text], ["运营 · 详情", "现金与研究点明细"])
	# 5 / 9 REG: card line [coin] 2000, reason line 还差 N 金币 as coin + N, region stats income.
	fm.information_buttons["region"].pressed.emit()
	await still_frames(1)
	p.show_region("F02")
	p._refresh()
	await still_frames(2)
	var fee: int = cat.fields["F02"]["activation_C"]
	ok("R9g14b2 REG-LOCKED: card line ends %d 金币 (no 启用费, no grouping)" % fee, p.rd_sub.text.ends_with(" · %d 金币" % fee) and not p.rd_sub.text.contains("启用费"), p.rd_sub.text)
	var rr := _coin_drawn(p.rd_reasons)
	ok("R9g14b2 money: REG-LOCKED reason 还差 N 金币 drawn coin + N", rr["money_label"] and rr["plain_hidden"] and rr["text"].contains("还差 ") and RegEx.create_from_string("[0-9] 金币").search(rr["drawn"]) == null and not rr["drawn"].contains("金币 金币"), rr)
	var ff: Dictionary = fm.session.field_enable_quote("F02")
	ok("R9g14b2 REG-LIST: grid card keeps its own 启用费 line (decision 9 is the REG-LOCKED card only)", String(p.region_cards["F02"]["details"].get_meta("full", "")).contains("启用费"), p.region_cards["F02"]["details"].get_meta("full", ""))
	p.show_region("F01")
	p._refresh()
	for i in 20: await process_frame
	var rs := _coin_drawn(p.rd_stats)
	ok("R9g14b2 money: REG-DETAIL 实绩 收入 drawn coin + N", rs["money_label"] and (not rs["text"].contains("金币") or not rs["drawn"].contains("金币")), rs)
	# 3 DEV-EMPTY / 8 DEV-LIST via the real pages.
	fm.information_buttons["devices"].pressed.emit()
	await still_frames(1)
	p.device_id = 0
	p._refresh()
	eq("R9g14b2 DEV-LIST title", p.page_title.text, "设备 · 列表")
	await unmount_fm()
	_release_holder()
	await mount_world("s-r9g14b2-empty", World.new_world(cat, A0))
	fm.information_buttons["devices"].pressed.emit()
	await still_frames(2)
	p = fm.information
	p._refresh()
	eq("R9g14b2 DEV-EMPTY title 设备 · 空态", [p.dev_empty.visible, p.page_title.text], [true, "设备 · 空态"])
	await unmount_fm()
	_release_holder()
	# 5 selection 热修…（N 金币 · S 秒）: PriceButton prefix / coin / amount / suffix in the dark button colour.
	var wh := demo_world()
	for d in wh["devices"]:
		if d["kind"] == "G1":
			d["status"] = "heat_broken"; d["life_ms"] = 0; d["heat_mH"] = 150000; d["gen_on"] = false
	wh["coins_uC"] = "5000000000"
	await mount_world("s-r9g14b2-repair", wh)
	await ticks(1)
	fm.h_select(dev_id("G1"))
	await still_frames(2)
	var rb = fm.panel.repair_btn
	var mm := RegEx.create_from_string("^(.*?)([0-9][0-9,.]*) 金币(.*)$").search(rb.text)
	ok("R9g14b2 money: 热修 button visible, text kept", rb.is_visible_in_tree() and rb.text.begins_with("热修…（") and mm != null, rb.text)
	eq("R9g14b2 money: 热修 button prefix / amount / suffix, native text hidden", [rb.get("prefix"), rb.get("amount"), rb.get("suffix"), rb.get_theme_color("font_color").a],
		["热修…（", mm.get_string(2) if mm != null else "", mm.get_string(3) if mm != null else "", 0.0])
	var rp: Dictionary = rb.price_rects()
	ok("R9g14b2 money: 热修 coin + amount + suffix inside the button", Rect2(Vector2.ZERO, rb.size).encloses(rp["coin"]) and rp["width"] <= rb.size.x, [rp, rb.size])
	eq("R9g14b2 money: 热修 coin size = body coin size, drawn in the dark-button text colour", [rb.coin_size, rb.fg_color], [MoneyLabelS.coin_px(rb.get_theme_font_size("font_size")), R3S.C_BTN[2]])
	r3_records.append({"r9g14b2": "repair button", "text": rb.text, "prefix": rb.get("prefix"), "amount": rb.get("amount"), "suffix": rb.get("suffix"), "rect": _g4_rect(rb), "price_rects": str(rp)})
	await unmount_fm()
	_release_holder()
	# 11 FLOW-ACTIVATE button coin: same icon-coins asset at the body coin scale, on the dark body disc, untinted.
	for pct in [100, 150]:
		await stage_flow("FLOW-ACTIVATE", "r9g14b2-act-%d" % pct, Vector2i(1920, 1080), pct, [])
		var dlg = fm.information.confirmation
		var b = dlg.ok_btn
		var pr: Dictionary = b.price_rects()
		# R9g14b3 (ACTIVATE-BTN-ICON-HALO): no dark disc; only a shadow no wider than the drawn coin.
		var sh0: Dictionary = b.coin_shadow()
		ok("R9g14b2 button coin %d: (b3) no dark disc, shadow within the coin, coin inside" % pct, sh0["radius"] * 2.0 <= b.coin_size * 0.75 + 0.01 and sh0["color"].a < 0.6 and Rect2(Vector2.ZERO, b.size).encloses(pr["coin"]), [sh0, pr, b.size])
		eq("R9g14b2 button coin %d: enabled = untinted, text colour unchanged" % pct, [b.disabled, b.fg_color], [false, R3S.C_PRIMARY[2]])
		r3_records.append({"r9g14b2": "activate coin %d" % pct, "coin_size": b.coin_size, "rect": _g4_rect(b), "price_rects": str(pr)})
		await unmount_fm()
		_release_holder()



## R9g14b3: line breaks a label really gets (same TextServer call as Label: its font / size / width and
## autowrap flags); returns the break offsets that are not at a hard newline.
func _soft_breaks(text_: String, font: Font, fs: int, width: float, mode: int) -> Array:
	var ts := TextServerManager.get_primary_interface()
	var flags := TextServer.BREAK_MANDATORY
	match mode:
		TextServer.AUTOWRAP_ARBITRARY: flags |= TextServer.BREAK_GRAPHEME_BOUND
		TextServer.AUTOWRAP_WORD: flags |= TextServer.BREAK_WORD_BOUND
		TextServer.AUTOWRAP_WORD_SMART: flags |= TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
	var out: Array = []
	var base := 0
	for para in text_.split("\n"):
		var rid := ts.create_shaped_text()
		ts.shaped_text_add_string(rid, para, font.get_rids(), fs, font.get_opentype_features())
		var br := ts.shaped_text_get_line_breaks(rid, width, 0, flags)
		for i in range(0, br.size() - 2, 2):
			out.append(base + br[i + 1])
		ts.free_rid(rid)
		base += para.length() + 1
	return out


## R9g14b3 (C2-R9g14B2-H05-150-LEVEL-WRAP): soft breaks that fall inside 等级 or between 等级 and its number.
func _level_splits(text_: String, breaks: Array) -> Array:
	var rx := RegEx.create_from_string("等⁠?级(?:[  ][0-9])?")
	var bad: Array = []
	for m in rx.search_all(text_):
		for pos in breaks:
			if pos > m.get_start() and pos < m.get_end():
				bad.append([pos, m.get_string()])
	return bad


## R9g14b3: the R3 device 完整详情 must not show internal codes / debug fields.
func _detail_internal(text_: String, d: Dictionary) -> Array:
	var found: Array = []
	for k in cat.kind_order:
		if RegEx.create_from_string("(^|[^A-Za-z0-9-])" + k + "([^0-9A-Za-z-]|$)").search(text_) != null: found.append(k)
	var coord: String = GridBasis.coord(d["x"], d["y"])
	if RegEx.create_from_string("(^|[^A-Za-z0-9-])" + coord + "([^0-9A-Za-z-]|$)").search(text_) != null: found.append(coord)
	for w in ["旋转", "t=", "几何", "相邻C", "["]:
		if text_.contains(w): found.append(w)
	return found


## R9g14b3 screenshot-variant checks: help 等级 n unbroken at the real body width; gold price buttons
## without the dark coin disc (FLOW-REPAIR 确认热修 / FLOW-ACTIVATE 确认启用).
func _r9g14b3_shot_checks(tag: String, pid: String) -> void:
	if pid in ["H02", "H05"] and fm.help_panel.visible:
		var bl: Label = fm.help_panel.body
		var sb: StyleBox = bl.get_theme_stylebox("normal")
		var wdt: float = bl.size.x - (sb.get_minimum_size().x if sb != null else 0.0)
		var brs := _soft_breaks(bl.text, bl.get_theme_font("font"), bl.get_theme_font_size("font_size"), wdt, bl.autowrap_mode)
		ok(tag + ": R9g14b3 help body wraps by words", bl.autowrap_mode == TextServer.AUTOWRAP_WORD_SMART, bl.autowrap_mode)
		eq(tag + ": R9g14b3 help 等级 / 等级 n never split across lines", _level_splits(bl.text, brs), [])
		r3_records.append({"r9g14b3": tag + " help breaks", "width": wdt, "font_size": bl.get_theme_font_size("font_size"), "breaks": brs})
	if pid in ["FLOW-REPAIR", "FLOW-ACTIVATE"]:
		var cb = fm.confirm.ok_btn if pid == "FLOW-REPAIR" else fm.information.confirmation.ok_btn
		var sh: Dictionary = cb.coin_shadow()
		ok(tag + ": R9g14b3 confirm coin without the dark disc (shadow ≤ drawn coin, light)", sh["radius"] * 2.0 <= cb.coin_size * 0.75 + 0.01 and sh["color"].a < 0.6, [sh, cb.coin_size])


## R9g14b3 information-page variant checks: DEV-EMPTY body money, RES-DETAIL note size, DEV-DETAIL / ALERT details.
func _r9g14b3_info_checks(tag: String, pid0: String) -> void:
	var p = fm.information
	if pid0 == "DEV-EMPTY":
		var eb := _coin_drawn(p.dev_empty_body)
		ok(tag + ": R9g14b3 DEV-EMPTY body （N 金币） drawn coin + N", eb["money_label"] and eb["plain_hidden"] and eb["text"].contains(" 金币，") and not eb["drawn"].contains("金币"), eb)
	if pid0 == "RES-DETAIL":
		eq(tag + ": R9g14b3 gray note = body size, muted colour", [p.rs_note.get_theme_font_size("font_size"), p.rs_note.get_theme_color("font_color")],
			[p.rs_effects.get_theme_font_size("font_size"), R3S.C_MUTED])
	if pid0 in ["DEV-DETAIL", "DEV-ALERT"] and p.device_id != 0:
		var d: Dictionary = World.device(fm.session.world, p.device_id)
		eq(tag + ": R9g14b3 完整详情 without internal codes", _detail_internal(p.device_detail.text, d), [])


## tasks/UI-IMPL-R3-R9g14-CLAUDE-DEV-BATCH3.md: every item asserted on the real visible consumer.
func case_r9g14b3() -> void:
	begin("R9g14b3")
	# 1 DEV-EMPTY body: "可去建造 风力发电机（360 金币，1×1）" draws the coin icon + 360.
	await mount_world("s-r9g14b3-empty", World.new_world(cat, A0))
	fm.information_buttons["devices"].pressed.emit()
	await still_frames(2)
	var p = fm.information
	p._refresh()
	await still_frames(1)
	var k1: String = cat.kind_order[0]
	for k in cat.kind_order:
		if cat.kinds[k]["role"] == "generator": k1 = k; break
	var price: int = cat.kinds[k1]["purchase_C"]
	var eb := _coin_drawn(p.dev_empty_body)
	ok("R9g14b3 DEV-EMPTY: body is a MoneyLabel, plain text hidden", p.dev_empty_body.is_visible_in_tree() and eb["money_label"] and eb["plain_hidden"], eb)
	ok("R9g14b3 DEV-EMPTY: text keeps （%d 金币， drawn without 金币" % price, eb["text"].contains("（%d 金币，" % price) and eb["drawn"].contains(str(price)) and not eb["drawn"].contains("金币"), eb)
	eq("R9g14b3 DEV-EMPTY: body keeps the muted empty-body colour", p.dev_empty_body.get("rich").get_theme_color("default_color") if p.dev_empty_body.get("rich") != null else null, R3S.C_MUTED)
	await unmount_fm()
	_release_holder()
	var w := demo_world()
	await mount_world("s-r9g14b3", w)
	await ticks(10)
	p = fm.information
	# 2 help 等级 n: word wrap with 等⁠级 n, no split at any width (and the old arbitrary wrap did split).
	var HelpS = load("res://src/formal/ui/help_panel.gd")
	fm.open_help("H05")
	await still_frames(2)
	var bl: Label = fm.help_panel.body
	eq("R9g14b3 help: body wraps by words", bl.autowrap_mode, TextServer.AUTOWRAP_WORD_SMART)
	ok("R9g14b3 help: body shows H05 with no-break 等级 n", bl.text.begins_with(HelpS.BODIES["H05"]) and bl.text.contains("等⁠级 0"), bl.text.substr(0, 80))
	var font: Font = bl.get_theme_font("font")
	var bad: Array = []
	var old_split := 0
	for hid in ["H02", "H05", "H09"]:
		var t: String = HelpS.BODIES[hid]
		var plain := t.replace("⁠", "").replace(" ", " ")
		for fs in [14, 18, 21]:
			for wdt in range(160, 900, 5):
				for b in _level_splits(t, _soft_breaks(t, font, fs, wdt, TextServer.AUTOWRAP_WORD_SMART)): bad.append([hid, fs, wdt, b])
				old_split += _level_splits(plain, _soft_breaks(plain, font, fs, wdt, TextServer.AUTOWRAP_ARBITRARY)).size()
	eq("R9g14b3 help: H02 / H05 / H09 等级 / 等级 n never split (fs 14 / 18 / 21, width 160–900)", bad.slice(0, 5), [])
	ok("R9g14b3 help: control — the old arbitrary wrap of the plain text did split 等级 n", old_split > 0, old_split)
	fm.help_panel.close_btn.pressed.emit()
	await still_frames(1)
	# 3 RES-DETAIL gray note: body size, only the colour muted; the effects text stays body colour.
	fm.information_buttons["research"].pressed.emit()
	await still_frames(1)
	p.show_tech("T1-01")
	p._refresh()
	await still_frames(1)
	eq("R9g14b3 RES-DETAIL: note size = body size", p.rs_note.get_theme_font_size("font_size"), p.rs_effects.get_theme_font_size("font_size"))
	eq("R9g14b3 RES-DETAIL: note muted, effects body colour", [p.rs_note.get_theme_color("font_color"), p.rs_effects.get_theme_color("font_color")], [R3S.C_MUTED, R3S.C_TEXT])
	eq("R9g14b3 RES-DETAIL: other muted text keeps its smaller size (rd_reasons role muted 13)", p.rd_reasons.get_theme_font_size("font_size"), roundi(13 * fm.ui_scale))
	# 5 DEV-DETAIL 完整详情: player words only (generator and cooler).
	fm.information_buttons["devices"].pressed.emit()
	await still_frames(1)
	for kind in ["G1", "C1"]:
		var id := dev_id(kind)
		p.device_id = id
		p._refresh()
		await still_frames(1)
		var d: Dictionary = World.device(fm.session.world, id)
		var kd: Dictionary = cat.kinds[kind]
		var txt: String = p.device_detail.text
		ok("R9g14b3 DEV-DETAIL %s: 完整详情 visible" % kind, p.device_detail.is_visible_in_tree() and not txt.is_empty(), txt.substr(0, 120))
		eq("R9g14b3 DEV-DETAIL %s: first line in player words" % kind, txt.split("\n")[0], "#%d %s · 等级 %d · %s %s · 占地 %d 格" % [id, kd["name"], d["level"], d["field"], cat.fields[d["field"]]["name"], kd["cells"][d["rot"]].size()])
		eq("R9g14b3 DEV-DETAIL %s: no kind code / grid / 旋转 / t= / 几何 / 相邻C / array" % kind, _detail_internal(txt, d), [])
		ok("R9g14b3 DEV-DETAIL %s: neighbours as #id" % kind, txt.contains("相邻散热设施：") if kind == "G1" else txt.contains("相邻发电设备：#"), txt)
		r3_records.append({"r9g14b3": "device detail " + kind, "text": txt})
	eq("R9g14b3 DEV-DETAIL: upgrade cost line still drawn as coin + N", _coin_drawn(p.device_detail)["drawn"].contains("金币"), false)
	# 5 the repair line in player words (预计第 n 秒完成).
	var rep: Dictionary = {"repair": {"paid_C": 120, "end_t": 42}}
	var d0: Dictionary = World.device(fm.session.world, dev_id("G1")).duplicate(true)
	d0.merge(rep, true)
	var lines: PackedStringArray = InfoTextS.device(cat, fm.session.eco, fm.session.world, d0, fm.session.observation_view("F01", d0["id"]))
	ok("R9g14b3 DEV-DETAIL: repair line 预计第 n 秒完成 (no t=)", "\n".join(lines).contains("预计第 42 秒完成") and _detail_internal("\n".join(lines), d0).is_empty(), lines)
	await unmount_fm()
	_release_holder()
	# 4 gold price buttons: no dark disc; shadow ≤ drawn coin; disabled keeps COIN_DISABLED.
	for pct in [100, 150]:
		await stage_flow("FLOW-ACTIVATE", "r9g14b3-act-%d" % pct, Vector2i(1280, 720), pct, [])
		var b = fm.information.confirmation.ok_btn
		var sh: Dictionary = b.coin_shadow()
		var pr: Dictionary = b.price_rects()
		ok("R9g14b3 FLOW-ACTIVATE %d: shadow diameter ≤ drawn coin (24/32 of coin_size)" % pct, sh["radius"] * 2.0 <= b.coin_size * 0.75 + 0.01, [sh, b.coin_size])
		ok("R9g14b3 FLOW-ACTIVATE %d: shadow centred on the coin, nudged down ≤ 2 px" % pct, absf(sh["center"].x - pr["coin"].get_center().x) < 0.01 and sh["center"].y - pr["coin"].get_center().y > 0.0 and sh["center"].y - pr["coin"].get_center().y <= 2.0, [sh, pr["coin"]])
		ok("R9g14b3 FLOW-ACTIVATE %d: light shadow, not the old #172630 disc" % pct, sh["color"].a < 0.6 and b.coin_backing != Color("#172630"), sh)
		eq("R9g14b3 FLOW-ACTIVATE %d: disabled coin modulate (b5: alpha 0.62 → 0.9)" % pct, b.get_script().COIN_DISABLED, Color(0.78, 0.78, 0.78, 0.9))
		b.disabled = true
		ok("R9g14b3 FLOW-ACTIVATE %d: disabled dims the shadow too" % pct, b.coin_shadow()["color"].a < sh["color"].a, b.coin_shadow())
		b.disabled = false
		await unmount_fm()
		_release_holder()
	await stage_flow("FLOW-REPAIR", "r9g14b3-repair", Vector2i(1280, 720), 150, [])
	var rb = fm.confirm.ok_btn
	var rsh: Dictionary = rb.coin_shadow()
	ok("R9g14b3 FLOW-REPAIR: 确认热修 coin without the dark disc", rb.get("amount") != "" and rsh["radius"] * 2.0 <= rb.coin_size * 0.75 + 0.01 and rsh["color"].a < 0.6, [rb.text, rsh])
	var sel = fm.panel.repair_btn
	eq("R9g14b3 FLOW-REPAIR: selection 热修 dark button keeps no shadow", sel.coin_backing.a, 0.0)
	await unmount_fm()
	_release_holder()


## R9g14b4 (item 4): kind codes (G1 / C2 / S1 …) that appear as words in a player-visible text.
func _kind_codes(text_: String) -> Array:
	var found: Array = []
	for k in cat.kind_order:
		if RegEx.create_from_string("(^|[^A-Za-z0-9-])" + k + "([^0-9A-Za-z-]|$)").search(text_) != null: found.append(k)
	return found


## R9g14b4 (item 1): a MoneyLabel's drawn face — body prose = the regular system face, values = the theme font.
func _money_face(l: Label) -> Dictionary:
	var tf: Font = l.get_theme_font("font")
	var df: Font = l.draw_font() if l.has_method("draw_font") else tf
	var rich = l.get("rich")
	var nf = rich.get_theme_font("normal_font") if rich != null else null
	return {"body_text": l.get("body_text"), "follow": l.get("follow_label"), "drawn_is_theme": df == tf, "rich_uses_drawn": nf == df,
		"drawn_name": df.get_font_name(), "drawn_weight": df.get_font_weight(), "theme_name": tf.get_font_name(), "theme_weight": tf.get_font_weight(),
		"drawn_path": df.resource_path, "theme_path": tf.resource_path}


## R9g14b6: was "drawn face != theme font and weight ≤ 500" (theme = Open Sans SemiBold, body = system PingFang). The
## theme default is now the bundled Regular itself, so a prose label draws exactly the bundled Regular (400).
func _regular_body(l: Label) -> bool:
	var f := _money_face(l)
	return f["body_text"] == true and f["follow"] == true and f["rich_uses_drawn"] and f["drawn_path"] == R3S.FONT_REGULAR and f["drawn_weight"] == 400


func _theme_value(l: Label) -> bool:
	var f := _money_face(l)
	return f["body_text"] == false and f["drawn_is_theme"] and f["rich_uses_drawn"]


## R9g14b4 (item 2): ring / shadow geometry of a gold price button (outer ≤ drawn coin + 2 px at 100 %, scaled).
func _ring_ok(b) -> Dictionary:
	var ring: Dictionary = b.coin_ring()
	var sh: Dictionary = b.coin_shadow()
	var cr: Rect2 = b.price_rects()["coin"]
	var coin_r: float = cr.size.x * b.COIN_ART_RATIO * 0.5
	var unit: float = cr.size.x / 16.0
	var shadow_reach: float = sh["radius"] + (sh["center"] - cr.get_center()).length()
	var c: Color = ring["color"]
	return {"ok": ring["outer"] <= coin_r + unit + 0.01 and ring["radius"] - ring["width"] * 0.5 >= coin_r - 0.01
			and shadow_reach <= coin_r + unit + 0.01 and sh["radius"] <= coin_r + 0.01 and (c.get_luminance() > 0.5 if b.disabled else c.get_luminance() < 0.2),
		"coin_r": coin_r, "ring": ring, "shadow_reach": shadow_reach, "unit": unit, "ring_color": c, "disabled": b.disabled}


## R9g14b4 (item 2): measured on the saved screenshot — per direction the darkest pixel across the ring band vs
## the gold face above the coin (luminance).
func _ring_pixels(b, path: String) -> Dictionary:
	var img := Image.load_from_file(path)
	if img == null: return {"ok": false, "why": "no image"}
	var xf: Transform2D = b.get_global_transform()
	var ring: Dictionary = b.coin_ring()
	var cr: Rect2 = b.price_rects()["coin"]
	var coin_r: float = cr.size.x * b.COIN_ART_RATIO * 0.5
	var c: Vector2 = xf * ring["center"]
	var sc: float = xf.get_scale().x
	var mins: Array = []
	for a in 16:
		var dir := Vector2.from_angle(TAU * a / 16.0)
		var m := 1.0
		for f in [0.25, 0.5, 0.75, 1.0]:
			var p: Vector2 = c + dir * (coin_r + ring["width"] * f) * sc
			m = minf(m, img.get_pixelv(Vector2i(p.round())).get_luminance())
		mins.append(m)
	mins.sort()
	var face_p: Vector2 = c - Vector2(0, (ring["outer"] + 3.0 * cr.size.x / 16.0) * sc)
	var face: float = img.get_pixelv(Vector2i(face_p.round())).get_luminance()
	var med: float = mins[mins.size() / 2]
	return {"ok": face - med >= 0.2, "face_l": snappedf(face, 0.001), "ring_median_l": snappedf(med, 0.001), "ring_max_l": snappedf(mins[-1], 0.001), "center": c}


## R9g14b4 per-variant checks on the screenshot matrix (help / confirmations / selection panel).
func _r9g14b4_shot_checks(tag: String, pid: String) -> void:
	if pid in ["H02", "H05"] and fm.help_panel.visible:
		var bl: Label = fm.help_panel.body
		var sb: StyleBox = bl.get_theme_stylebox("normal")
		var wdt: float = bl.size.x - (sb.get_minimum_size().x if sb != null else 0.0)
		var font: Font = bl.get_theme_font("font")
		var fs: int = bl.get_theme_font_size("font_size")
		var brs := _soft_breaks(bl.text, font, fs, wdt, bl.autowrap_mode)
		eq(tag + ": R9g14b4 help body alignment (b5: left, not fill-justified)", bl.horizontal_alignment, HORIZONTAL_ALIGNMENT_LEFT)
		eq(tag + ": R9g14b4 help 从 1 起 never split", _unit_splits(bl.text, brs, "从[  ]1[  ]起"), [])
		eq(tag + ": R9g14b4 help 等级 / 等级 n never split", _level_splits(bl.text, brs), [])
		var fill := _first_line_tail(bl.text, font, fs, wdt, brs)
		ok(tag + ": R9g14b4 help first line without a ragged tail (b5: left-aligned; b6: tail ≤ 2.5 em)", fill["ok"], fill)
		r3_records.append({"r9g14b4": tag + " help", "width": wdt, "font_size": fs, "breaks": brs, "first_line": fill})
	if pid in ["FLOW-REPAIR", "FLOW-ACTIVATE", "FLOW-REPAIR-DISABLED"]:
		var cb = fm.information.confirmation.ok_btn if pid == "FLOW-ACTIVATE" else fm.confirm.ok_btn
		var g := _ring_ok(cb)
		ok(tag + ": R9g14b4 coin outline ring + shadow within drawn coin + 2 px (scaled), dark, not a disc", g["ok"], g)
	if pid in ["FLOW-REPAIR", "FLOW-REPAIR-DISABLED"]:
		var info: String = fm.confirm.info.text
		eq(tag + ": R9g14b4 heat repair body without kind codes", _kind_codes(info), [])
		ok(tag + ": R9g14b4 heat repair body says 热量 (no ' H；')", not info.contains(" H；") and info.contains(" 热量；"), info)
	if pid == "FLOW-REPAIR-DISABLED":
		var db = fm.confirm.ok_btn
		ok(tag + ": R9g14b4 disabled gold button keeps its coin + amount", fm.confirm.visible and db.disabled and db.get("amount") == "120" and db.text.ends_with("120 金币"), [db.disabled, db.text])
		ok(tag + ": R9g14b4 disabled coin = COIN_DISABLED (b5: alpha 0.9), pale ring, no shadow", db.get_script().COIN_DISABLED == Color(0.78, 0.78, 0.78, 0.9)
			and db.coin_ring()["color"] == db.coin_outline_disabled and db.coin_shadow()["color"].a == 0.0, [db.coin_ring(), db.coin_shadow()])
		ok(tag + ": R9g14b4 presentation fixture: coins short of the fee", fm.confirm.info.text.contains("不足（还差 70 金币）"), fm.confirm.info.text)
	if pid == "A-03" and fm.panel.visible:
		ok(tag + ": R9g14b4 A-03 stat tile values keep the theme (bold) face", fm.panel.stat_vals.all(func(v): return _theme_value(v)), fm.panel.stat_vals.map(func(v): return _money_face(v)))
		ok(tag + ": R9g14b4 A-03 panel prose in the regular body face", _regular_body(fm.panel.body) and _regular_body(fm.panel.problems), [_money_face(fm.panel.body), _money_face(fm.panel.problems)])


## After the screenshot is saved: the coin ring is really darker than the gold face (enabled gold buttons).
func _r9g14b4_after_shot(tag: String, pid: String, rec: Dictionary) -> void:
	if not pid in ["FLOW-REPAIR", "FLOW-ACTIVATE", "FLOW-REPAIR-DISABLED"] or rec.get("path", "") == "": return
	var cb = fm.information.confirmation.ok_btn if pid == "FLOW-ACTIVATE" else fm.confirm.ok_btn
	var px := _ring_pixels(cb, rec["path"])
	r3_records.append({"r9g14b4": tag + " coin ring pixels", "pixels": str(px), "disabled": cb.disabled})
	if pid == "FLOW-REPAIR-DISABLED":
		ok(tag + ": R9g14b4 still disabled after the capture", cb.disabled, cb.disabled)
	else:
		ok(tag + ": R9g14b4 coin ring darker than the gold face on the screenshot (Δluminance ≥ 0.2)", px["ok"], px)


## R9g14b4 information-page variant checks: body prose face, value rows, kind codes in the research effects.
func _r9g14b4_info_checks(tag: String, pid0: String) -> void:
	var p = fm.information
	if pid0 == "DEV-EMPTY":
		ok(tag + ": R9g14b4 DEV-EMPTY body in the regular body face (b6: bundled Regular 400; theme font = bundled Regular)", _regular_body(p.dev_empty_body) and _money_face(p.dev_empty_body)["theme_path"] == R3S.FONT_REGULAR, _money_face(p.dev_empty_body))
	if pid0 in ["DEV-DETAIL", "DEV-ALERT"] and p.device_detail.is_visible_in_tree():
		ok(tag + ": R9g14b4 完整详情 prose in the regular body face", _regular_body(p.device_detail), _money_face(p.device_detail))
	if pid0 in ["RES-LOCKED", "RES-DETAIL"]:
		eq(tag + ": R9g14b4 research effects without kind codes", _kind_codes(p.rs_effects.text), [])
		var nid: String = p.tech_detail
		if nid != "" and cat.nodes.has(nid):
			for k in cat.nodes[nid]["unlock_buildings"]:
				ok(tag + ": R9g14b4 research effects 解锁 %s (name only)" % cat.kinds[k]["name"], R3S.plain(p.rs_effects.text).contains("解锁 " + cat.kinds[k]["name"]), p.rs_effects.text)


## Soft breaks inside a no-break unit matched by a regex (R9g14b4: 从 1 起).
func _unit_splits(text_: String, breaks: Array, pattern: String) -> Array:
	var bad: Array = []
	for m in RegEx.create_from_string(pattern).search_all(text_):
		for pos in breaks:
			if pos > m.get_start() and pos < m.get_end(): bad.append([pos, m.get_string()])
	return bad


## R9g14b4: the first line of the first paragraph (when it is not that paragraph's last line) justified to the
## width by the same TextServer call the Label uses (fill alignment, word-bound justification).
func _first_line_fill(text_: String, font: Font, fs: int, width: float, breaks: Array) -> Dictionary:
	var para_end := text_.find("\n")
	if para_end < 0: para_end = text_.length()
	if breaks.is_empty() or breaks[0] >= para_end: return {"ok": true, "single_line": true}
	var line := text_.substr(0, breaks[0]).strip_edges(false, true)
	var ts := TextServerManager.get_primary_interface()
	var rid := ts.create_shaped_text()
	ts.shaped_text_add_string(rid, line, font.get_rids(), fs, font.get_opentype_features())
	var natural := ts.shaped_text_get_width(rid)
	var filled := ts.shaped_text_fit_to_width(rid, width, TextServer.JUSTIFICATION_WORD_BOUND | TextServer.JUSTIFICATION_KASHIDA)
	ts.free_rid(rid)
	return {"ok": filled >= width - 1.0, "natural_gap": snappedf(width - natural, 0.1), "filled": snappedf(filled, 0.1), "width": snappedf(width, 0.1), "line": line}


## tasks/UI-IMPL-R3-R9g14-CLAUDE-DEV-BATCH4.md: every item asserted on the real visible consumer.
func case_r9g14b4() -> void:
	begin("R9g14b4")
	# 1 DEV-EMPTY body: amount / 1×1 in the regular body face; value rows keep the theme face.
	await mount_world("s-r9g14b4-empty", World.new_world(cat, A0))
	fm.information_buttons["devices"].pressed.emit()
	await still_frames(2)
	var p = fm.information
	p._refresh()
	await still_frames(1)
	var f0 := _money_face(p.dev_empty_body)
	ok("R9g14b4 DEV-EMPTY: body drawn in a regular face, not the theme font", _regular_body(p.dev_empty_body), f0)
	ok("R9g14b4 DEV-EMPTY: cause removed (b6) — theme face is the bundled Regular 400, no SemiBold Latin", f0["theme_weight"] == 400 and f0["theme_path"] == R3S.FONT_REGULAR, f0)
	var eb := _coin_drawn(p.dev_empty_body)
	ok("R9g14b4 DEV-EMPTY: still coin + N, text unchanged", eb["money_label"] and eb["plain_hidden"] and eb["text"].contains(" 金币，") and not eb["drawn"].contains("金币"), eb)
	ok("R9g14b4 DEV-EMPTY: rich text draws with the face display_width() measures with", p.dev_empty_body.draw_font() == p.dev_empty_body.get("rich").get_theme_font("normal_font"), f0)
	r3_records.append({"r9g14b4": "DEV-EMPTY face", "face": f0})
	await unmount_fm()
	_release_holder()
	var w := demo_world()
	await mount_world("s-r9g14b4", w)
	await ticks(10)
	p = fm.information
	# 1 every follow-label MoneyLabel: prose = regular body face; value rows / stat tiles = theme face.
	for pg in ["region", "operations", "research", "devices"]:
		fm.information_buttons[pg].pressed.emit()
		await still_frames(1)
	p.choose_device(dev_id("G1"))
	p._refresh()
	await still_frames(1)
	var prose: Array = []
	var values: Array = []
	for l in p.find_children("*", "Label", true, false) + fm.panel.find_children("*", "Label", true, false):
		if l.get_script() != MoneyLabelS or not l.get("follow_label"): continue
		if l.get_meta("r3", "") == "val" or l in fm.panel.stat_vals: values.append(l)
		else: prose.append(l)
	ok("R9g14b4 follow labels: prose ones all in the regular body face (%d)" % prose.size(), prose.size() >= 8 and prose.all(func(l): return _regular_body(l)), prose.map(func(l): return [l.name, l.get_meta("r3", ""), _money_face(l)]))
	ok("R9g14b4 follow labels: value rows / stat tiles keep the theme face (%d)" % values.size(), values.size() >= 3 and values.all(func(l): return _theme_value(l)), values.map(func(l): return [l.name, l.get_meta("r3", "")]))
	ok("R9g14b4 alert body (not a follow label) unchanged", p.alert_body.get("body_text") == false and p.alert_body.draw_font() == p.alert_body.get_theme_font("font"))
	r3_records.append({"r9g14b4": "follow labels", "prose": prose.map(func(l): return [str(l.get_path()), l.get_meta("r3", "")]), "values": values.map(func(l): return [str(l.get_path()), l.get_meta("r3", "")])})
	# 3 help: justified body; break after → allowed; 从 1 起 / 等级 n never split; a first line can be filled.
	var HelpS = load("res://src/formal/ui/help_panel.gd")
	fm.open_help("H05")
	await still_frames(2)
	var bl: Label = fm.help_panel.body
	eq("R9g14b4 help: body alignment / wrap (b5: left-aligned, not fill-justified)", [bl.horizontal_alignment, bl.autowrap_mode], [HORIZONTAL_ALIGNMENT_LEFT, TextServer.AUTOWRAP_WORD_SMART])
	var font: Font = bl.get_theme_font("font")
	var h05: String = HelpS.BODIES["H05"]
	var opp := _soft_breaks(h05, font, 14, 1.0, TextServer.AUTOWRAP_WORD_SMART)
	var arrows: Array = []
	var after_arrow: Array = []
	var i := h05.find("→")
	while i >= 0:
		arrows.append(i + 1)
		if (i + 1) in opp: after_arrow.append(i + 1)
		i = h05.find("→", i + 1)
	ok("R9g14b4 help: H05 may break after every → (%d)" % arrows.size(), arrows.size() >= 2 and after_arrow == arrows, [arrows, after_arrow])
	ok("R9g14b4 help: H02 keeps 从 1 起 as one unit (no-break spaces; b5: 行\u2060从 too)", HelpS.BODIES["H02"].contains("行\u2060从\u00a01\u00a0起。"), HelpS.BODIES["H02"].right(20).c_escape())
	var bad: Array = []
	var unfilled: Array = []
	for hid in ["H02", "H05", "H09"]:
		var t: String = HelpS.BODIES[hid]
		for fs in [14, 16, 18, 21]:
			for wdt in range(300, 900, 10):
				var brs := _soft_breaks(t, font, fs, wdt, TextServer.AUTOWRAP_WORD_SMART)
				for b in _level_splits(t, brs) + _unit_splits(t, brs, "从[  ]1[  ]起"): bad.append([hid, fs, wdt, b])
				var fill := _first_line_tail(t, font, fs, wdt, brs)
				# R9g14b7 (A4): "→" may no longer start a line, so 等级 n→ is one unit; a line may end before it, but never
				# before a lone "→" (the old b5 \u200b point).
				if RegEx.create_from_string("^[\u2060\u200b]?→").search(fill["next_unit"]) != null: unfilled.append([hid, fs, wdt, fill])
	eq("R9g14b4 help: 等级 n / 从 1 起 never split (H02 / H05 / H09, fs 14–21, width 300–890)", bad.slice(0, 5), [])
	eq("R9g14b4 help: a first line never ends before a lone → (b5: was 'every justified first line fills its width'; b7: was 'never ends before a whole 等级 n→ unit')", unfilled.slice(0, 3), [])
	fm.help_panel.close_btn.pressed.emit()
	await still_frames(1)
	# 4a RES-LOCKED / RES-DETAIL: unlock list by building name only.
	fm.information_buttons["research"].pressed.emit()
	await still_frames(1)
	for nid in ["T2-00", "T1-01"]:
		p.show_tech(nid)
		p._refresh()
		await still_frames(1)
		eq("R9g14b4 research %s effects: no kind code" % nid, _kind_codes(p.rs_effects.text), [])
		for k in cat.nodes[nid]["unlock_buildings"]:
			ok("R9g14b4 research %s effects: 解锁 %s" % [nid, cat.kinds[k]["name"]], R3S.plain(p.rs_effects.text).contains("解锁 " + cat.kinds[k]["name"]), p.rs_effects.text)
		r3_records.append({"r9g14b4": "research effects " + nid, "text": p.rs_effects.text})
	await unmount_fm()
	_release_holder()
	# 2 / 4b gold buttons at 100 / 125 / 150: outline ring + shadow within coin + 2 px; heat repair body in player words.
	for pct in [100, 125, 150]:
		for pid in ["FLOW-ACTIVATE", "FLOW-REPAIR"]:
			await stage_flow(pid, "r9g14b4-%s-%d" % [pid, pct], Vector2i(1280, 720), pct, [])
			var b = fm.information.confirmation.ok_btn if pid == "FLOW-ACTIVATE" else fm.confirm.ok_btn
			var g := _ring_ok(b)
			ok("R9g14b4 %s %d: ring + shadow ≤ drawn coin + 2 px (scaled), dark ring outside the rim" % [pid, pct], g["ok"] and not b.disabled, g)
			eq("R9g14b4 %s %d: ring width = 1 px at the 16 px coin (scaled)" % [pid, pct], snappedf(g["ring"]["width"], 0.001), snappedf(b.coin_size / 16.0, 0.001))
			if pid == "FLOW-REPAIR":
				var info: String = fm.confirm.info.text
				eq("R9g14b4 FLOW-REPAIR %d: body without kind codes" % pct, _kind_codes(info), [])
				ok("R9g14b4 FLOW-REPAIR %d: 设备：#id 名称（等级 n）; 当前温度 N 热量" % pct, info.contains("设备：#%d %s（等级 0）" % [dev_id("G1"), cat.kinds["G1"]["name"]]) and RegEx.create_from_string("当前温度 [0-9.]+ 热量；").search(info) != null and not info.contains(" H；"), info)
				eq("R9g14b4 FLOW-REPAIR %d: selection 热修 dark button: no ring" % pct, fm.panel.repair_btn.coin_outline.a, 0.0)
			b.disabled = true
			ok("R9g14b4 %s %d: disabled ring (b5: the pale coin_outline_disabled, not the dark ring)" % [pid, pct], b.coin_ring()["color"] == b.coin_outline_disabled and b.coin_ring()["color"].get_luminance() > 0.5, b.coin_ring())
			b.disabled = false
			await unmount_fm()
			_release_holder()
	# 5 the disabled gold button presentation (FLOW-REPAIR-DISABLED): coin kept, COIN_DISABLED, no disc.
	await stage_flow("FLOW-REPAIR-DISABLED", "r9g14b4-disabled", Vector2i(1280, 720), 100, [])
	var db = fm.confirm.ok_btn
	ok("R9g14b4 FLOW-REPAIR-DISABLED: gold button disabled with coin + 120", db.disabled and db.get("amount") == "120" and fm.confirm.info.text.contains("不足（还差 70 金币）"), [db.disabled, db.text, fm.confirm.info.text])
	var gd := _ring_ok(db)
	ok("R9g14b4 FLOW-REPAIR-DISABLED: no dark disc (ring / shadow within coin + 2 px; b5: pale ring, no shadow, COIN_DISABLED alpha 0.9)", gd["ok"] and gd["ring"]["color"] == db.coin_outline_disabled and db.coin_shadow()["color"].a == 0.0 and db.get_script().COIN_DISABLED == Color(0.78, 0.78, 0.78, 0.9), gd)
	await unmount_fm()
	_release_holder()


## R9g14b5: the first line of the first paragraph, left-aligned — its natural tail, the next unbreakable unit
## (from the break opportunities) and whether the line is greedy (tail < that unit's width). ok = tail ≤ 2.5 em
## (R9g14b6: was 2 em; with Source Han Sans the unbreakable "等级 0" is 42 px at 15 px, so the greedy H05 tail is
## 34 px = 2.27 em at 788/15 and 35 px = 2.06 em at 889/17 — still short of the next unit).
func _first_line_tail(text_: String, font: Font, fs: int, width: float, breaks: Array) -> Dictionary:
	var para_end := text_.find("\n")
	if para_end < 0: para_end = text_.length()
	if breaks.is_empty() or breaks[0] >= para_end: return {"ok": true, "greedy": true, "single_line": true, "next_unit": ""}
	var ts := TextServerManager.get_primary_interface()
	var opp := _break_opportunities(text_.substr(0, para_end), font, fs)
	var nxt := para_end
	for o in opp:
		if o > breaks[0]: nxt = o; break
	var unit := text_.substr(breaks[0], nxt - breaks[0]).strip_edges(false, true)
	var widths := []
	for t in [text_.substr(0, breaks[0]).strip_edges(false, true), unit]:
		var rid := ts.create_shaped_text()
		ts.shaped_text_add_string(rid, t, font.get_rids(), fs, font.get_opentype_features())
		widths.append(ts.shaped_text_get_width(rid))
		ts.free_rid(rid)
	var tail: float = width - widths[0]
	return {"ok": tail <= 2.5 * fs + 0.5, "greedy": tail < widths[1] + 0.5, "tail": snappedf(tail, 0.1), "next_unit": unit,
		"next_unit_w": snappedf(widths[1], 0.1), "font_size": fs, "width": snappedf(width, 0.1)}


## R9g14b5: every line-break opportunity (word bound, no adaptive per-glyph fallback, so a width of 1 px does not
## invent breaks inside a unit).
func _break_opportunities(text_: String, font: Font, fs: int) -> Array:
	var ts := TextServerManager.get_primary_interface()
	var rid := ts.create_shaped_text()
	ts.shaped_text_add_string(rid, text_, font.get_rids(), fs, font.get_opentype_features())
	var br := ts.shaped_text_get_line_breaks(rid, 1.0, 0, TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND)
	ts.free_rid(rid)
	var out: Array = []
	for k in range(0, br.size() - 2, 2): out.append(br[k + 1])
	return out


## R9g14b5: words / phrases kept on one line (⁠ /  ) — H02 购买 / 行从 1 起, H03 按钮, any 等级 n.
const B5_UNITS := ["购⁠?买", "行⁠?从[  ]1[  ]起", "从[  ]1[  ]起", "按⁠?钮"]


## R9g14b5: per paragraph, a last line (of a wrapped paragraph) with at most one character besides punctuation.
func _orphan_lines(text_: String, font: Font, fs: int, width: float) -> Array:
	var bad: Array = []
	var ts := TextServerManager.get_primary_interface()
	var punct := RegEx.create_from_string("[\\s⁠​ ，。；：、（）“”…]")
	for para in text_.split("\n"):
		var rid := ts.create_shaped_text()
		ts.shaped_text_add_string(rid, para, font.get_rids(), fs, font.get_opentype_features())
		var br := ts.shaped_text_get_line_breaks(rid, width, 0, TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE)
		ts.free_rid(rid)
		if br.size() < 4: continue
		var last := para.substr(br[br.size() - 2], br[br.size() - 1] - br[br.size() - 2])
		if punct.sub(last, "", true).length() <= 1: bad.append(last)
	return bad


## R9g14b5: every protected unit unsplit at these breaks.
func _b5_unit_splits(text_: String, brs: Array) -> Array:
	var bad: Array = []
	for pat in B5_UNITS: bad += _unit_splits(text_, brs, pat)
	return bad + _level_splits(text_, brs)


## R9g14b5 per-variant checks: help bodies (H01–H14) and the gold price buttons' "（不可用）".
func _r9g14b5_shot_checks(tag: String, pid: String) -> void:
	if pid.begins_with("H") and pid.length() == 3 and fm.help_panel.visible:
		var bl: Label = fm.help_panel.body
		var sb: StyleBox = bl.get_theme_stylebox("normal")
		var wdt: float = bl.size.x - (sb.get_minimum_size().x if sb != null else 0.0)
		var font: Font = bl.get_theme_font("font")
		var fs: int = bl.get_theme_font_size("font_size")
		var brs := _soft_breaks(bl.text, font, fs, wdt, bl.autowrap_mode)
		eq(tag + ": R9g14b5 help body left-aligned, not fill-justified", [bl.horizontal_alignment == HORIZONTAL_ALIGNMENT_FILL, bl.horizontal_alignment], [false, HORIZONTAL_ALIGNMENT_LEFT])
		eq(tag + ": R9g14b5 help 购买 / 行从 1 起 / 按钮 / 等级 n not split", _b5_unit_splits(bl.text, brs), [])
		# R9g14b8 (W3, §12.2): was "no single-character last line"; the design-wording paragraph ends H04 "赚。" and
		# H05 "整。" are allowed (not one of the four rules); any other one-character line still fails.
		eq(tag + ": R9g14b5/b8 help no single-character last line (except the design-wording ends H04 赚。 / H05 整。)", _orphan_lines(bl.text, font, fs, wdt).filter(func(o): return not ((pid == "H04" and str(o) == "赚。") or (pid == "H05" and str(o) == "整。"))), [])
		if pid == "H05":
			var ft := _first_line_tail(bl.text, font, fs, wdt, brs)
			ok(tag + ": R9g14b5 H05 first line not ended before the whole 等级 0→ chain (b6: tail ≤ 2.5 em, greedy)", ft["ok"] and ft["greedy"] and not ft["next_unit"].contains("等⁠级 0​→"), ft)
		r3_records.append({"r9g14b5": tag + " help", "width": wdt, "font_size": fs, "breaks": brs, "first_line": _first_line_tail(bl.text, font, fs, wdt, brs)})
	var btns: Array = []
	if pid in ["FLOW-REPAIR", "FLOW-REPAIR-DISABLED"] and fm.confirm.visible: btns.append(fm.confirm.ok_btn)
	if pid == "FLOW-ACTIVATE" and fm.information.confirmation.visible: btns.append(fm.information.confirmation.ok_btn)
	if pid in ["EXP-01", "EXP-02", "EXP-04"] and fm.dialog.visible and fm.dialog.ok_btn.visible: btns.append(fm.dialog.ok_btn)
	for b in btns:
		var vt: String = b.visible_text()
		if b.disabled:
			ok(tag + ": R9g14b5 disabled gold button says （不可用） at the end", vt.ends_with("（不可用）"), vt)
		else:
			ok(tag + ": R9g14b5 enabled gold button without （不可用）", not vt.contains("不可用"), vt)
		var pad: float = b.get_theme_stylebox("disabled" if b.disabled else "normal").get_minimum_size().x
		ok(tag + ": R9g14b5 drawn label fits the button", b.price_rects()["width"] + pad <= b.size.x + 0.5, [b.price_rects()["width"], pad, b.size])
		r3_records.append({"r9g14b5": tag + " gold button", "visible_text": vt, "disabled": b.disabled, "rect": _g4_rect(b)})
	if pid == "FLOW-REPAIR-DISABLED":
		eq(tag + ": R9g14b5 disabled heat repair button text", fm.confirm.ok_btn.visible_text(), "确认热修 · [金币]120（不可用）")
	if pid == "EXP-04":
		eq(tag + ": R9g14b5 EXP-04 disabled purchase button text (as the design)", fm.dialog.ok_btn.visible_text(), "确认购买（不可用）")


## R9g14b5: on the saved screenshot the disabled coin reads — per direction the brightest pixel across the pale ring
## band and the coin's own bright rim vs the dark disabled face (luminance), the opposite polarity of enabled.
func _note_coin_pixels(b, path: String) -> Dictionary:
	var img := Image.load_from_file(path)
	if img == null: return {"ok": false, "why": "no image"}
	var xf: Transform2D = b.get_global_transform()
	var ring: Dictionary = b.coin_ring()
	var cr: Rect2 = b.price_rects()["coin"]
	var coin_r: float = cr.size.x * b.COIN_ART_RATIO * 0.5
	var c: Vector2 = xf * ring["center"]
	var sc: float = xf.get_scale().x
	var maxs: Array = []
	var rims: Array = []
	for a in 16:
		var dir := Vector2.from_angle(TAU * a / 16.0)
		var m := 0.0
		for f in [0.25, 0.5, 0.75, 1.0]:
			m = maxf(m, img.get_pixelv(Vector2i((c + dir * (coin_r + ring["width"] * f) * sc).round())).get_luminance())
		maxs.append(m)
		var r := 0.0
		for f in [0.75, 0.85, 0.95]:
			r = maxf(r, img.get_pixelv(Vector2i((c + dir * coin_r * f * sc).round())).get_luminance())
		rims.append(r)
	maxs.sort()
	rims.sort()
	var face_p: Vector2 = c - Vector2(0, (ring["outer"] + 3.0 * cr.size.x / 16.0) * sc)
	var face: float = img.get_pixelv(Vector2i(face_p.round())).get_luminance()
	var ring_l: float = maxs[maxs.size() / 2]
	var rim_l: float = rims[rims.size() / 2]
	return {"ok": ring_l - face >= 0.2 and rim_l - face >= 0.15 and face <= 0.45, "face_l": snappedf(face, 0.001),
		"ring_median_l": snappedf(ring_l, 0.001), "rim_median_l": snappedf(rim_l, 0.001), "center": c}


func _r9g14b5_after_shot(tag: String, pid: String, rec: Dictionary) -> void:
	if pid != "FLOW-REPAIR-DISABLED" or rec.get("path", "") == "": return
	var px := _note_coin_pixels(fm.confirm.ok_btn, rec["path"])
	r3_records.append({"r9g14b5": tag + " disabled coin pixels", "pixels": str(px)})
	ok(tag + ": R9g14b5 disabled coin readable on the screenshot (pale ring / rim ≥ face + 0.2 / 0.15, dark face ≤ 0.45)", px["ok"], px)


## tasks/UI-IMPL-R3-R9g14-CLAUDE-DEV-BATCH5.md: every item asserted on the real visible text / drawing.
func case_r9g14b5() -> void:
	begin("R9g14b5")
	var HelpS = load("res://src/formal/ui/help_panel.gd")
	var w := demo_world()
	await mount_world("s-r9g14b5", w)
	await ticks(5)
	# 1 help body left-aligned (not FILL), H05 first line not ended before a whole 等级 0→ chain.
	fm.open_help("H05")
	await still_frames(2)
	var bl: Label = fm.help_panel.body
	ok("R9g14b5 help: body not fill-justified (left)", bl.horizontal_alignment != HORIZONTAL_ALIGNMENT_FILL and bl.horizontal_alignment == HORIZONTAL_ALIGNMENT_LEFT, bl.horizontal_alignment)
	var font: Font = bl.get_theme_font("font")
	var h05: String = HelpS.BODIES["H05"]
	var opp := _break_opportunities(h05, font, 14)
	var before_after: Array = []
	var i := h05.find("→")
	while i >= 0:
		before_after.append([i in opp, (i + 1) in opp])
		i = h05.find("→", i + 1)
	ok("R9g14b5 help: H05 may break after every → of the 等级 chain (b7: and never before it — was 'before (\\u200b) and after')", before_after.size() >= 2 and before_after.all(func(p): return p == [false, true]), before_after)
	eq("R9g14b5 help: H05 no break inside 等级 n (word-bound opportunities)", _level_splits(h05, opp), [])
	fm.help_panel.close_btn.pressed.emit()
	await still_frames(1)
	# 2 at the real body widths / sizes of 1280 / 1920 × 100 / 125 / 150 (r3s4 shots): no single-character last line,
	# 购买 / 行从 1 起 / 从 1 起 / 按钮 / 等级 n never split, in every help topic; H05 first line ≤ 2.5 em short (b6).
	var combos := [[788, 15], [897, 16], [920, 18], [889, 17], [1041, 20]]
	var orphans: Array = []
	var splits: Array = []
	var tails: Array = []
	for hid in HelpS.BODIES:
		var t: String = HelpS.BODIES[hid]
		for c in combos:
			for o in _orphan_lines(t, font, c[1], c[0]): orphans.append([hid, c, o])
			var brs := _soft_breaks(t, font, c[1], c[0], TextServer.AUTOWRAP_WORD_SMART)
			for b in _b5_unit_splits(t, brs): splits.append([hid, c, b])
			if hid == "H05":
				var ft := _first_line_tail(t, font, c[1], c[0], brs)
				tails.append([c, ft["tail"]])
				if not (ft["ok"] and ft["greedy"]): orphans.append([hid, c, ft])
	# R9g14b8 (W3, §12.2): a one-character paragraph end is not one of the four rules; H04 "少赚。" and H05 "（向上取整）"
	# went back to the design wording, which ends 赚。 / 整。 alone at 920 / 18 (no line-start mark, no ≥ 2 em tail).
	# Was: no single-character last line at all; now: exactly these two, any other still fails.
	eq("R9g14b5/b8 help: single-character last lines in H01–H14 at the six real widths = only the two design-wording ends (H04 赚。, H05 整。 at 920/18)", orphans.slice(0, 5).map(func(o): return [o[0], o[1], str(o[2])]), [["H04", [920, 18], "赚。"], ["H05", [920, 18], "整。"]])
	eq("R9g14b5 help: 购买 / 行从 1 起 / 按钮 / 等级 n not split in H01–H14 at the six real widths", splits.slice(0, 5), [])
	r3_records.append({"r9g14b5": "help H05 first-line tails", "tails": tails})
	ok("R9g14b5 help: H02 购买 / 行从 1 起 and H03 按钮 are word-joined", HelpS.BODIES["H02"].contains("购⁠买（") and HelpS.BODIES["H02"].contains("行⁠从 1 起。") and HelpS.BODIES["H03"].contains("按⁠钮。"))
	# control: the batch-4 text (without the joins) did leave 行 / split 购买 at 1920@150 (1041 px, 20 px).
	# R9g14b6: with Source Han Sans the batch-4 text no longer splits them at exactly 1041 / 20, so the control
	# searches body widths 700–1100 (step 1) at 15–21 px for a width where the batch-4 text splits 购买 and one
	# where it splits 行从, and the current text must keep both units whole at those same widths.
	var old_h02: String = HelpS.BODIES["H02"].replace("购⁠买", "购买").replace("行⁠从", "行从")
	var ctl := {"购买": [], "行从": []}
	for cfs in range(15, 22):
		for cw in range(700, 1101):
			if not ctl["购买"].is_empty() and not ctl["行从"].is_empty(): break
			var obrs := _soft_breaks(old_h02, font, cfs, cw, TextServer.AUTOWRAP_WORD_SMART)
			for u in ctl:
				if ctl[u].is_empty() and _unit_splits(old_h02, obrs, u).size() == 1: ctl[u] = [cfs, cw]
	var ctl_new: Array = []
	for u in ctl:
		if ctl[u].is_empty(): continue
		var nbrs := _soft_breaks(HelpS.BODIES["H02"], font, ctl[u][0], ctl[u][1], TextServer.AUTOWRAP_WORD_SMART)
		ctl_new.append([u, ctl[u], _b5_unit_splits(HelpS.BODIES["H02"], nbrs)])
	ok("R9g14b5 help: control — the batch-4 H02 text split 购买 and 行从 at some body width (b6: searched)", not ctl["购买"].is_empty() and not ctl["行从"].is_empty(), ctl)
	ok("R9g14b6 help: control — the current H02 keeps 购买 / 行从 1 起 whole at those widths", ctl_new.size() == 2 and ctl_new.all(func(x): return x[2].is_empty()), ctl_new)
	# 3 "（不可用）" only while disabled; drawn, the button text itself unchanged.
	var pb = load("res://src/formal/ui/price_button.gd").new()
	pb.text = "确认购买"
	fm.add_child(pb)
	await still_frames(1)
	eq("R9g14b5 price button enabled: no （不可用）", pb.visible_text(), "确认购买")
	pb.disabled = true
	await still_frames(1)
	eq("R9g14b5 price button disabled: 确认购买（不可用） (EXP-04 / FLOW-ACTIVATE wording)", [pb.visible_text(), pb.text], ["确认购买（不可用）", "确认购买"])
	ok("R9g14b5 price button disabled: wide enough for the note", pb.get_combined_minimum_size().x >= pb.price_rects()["width"], [pb.get_combined_minimum_size(), pb.price_rects()["width"]])
	pb.disabled = false
	await still_frames(1)
	eq("R9g14b5 price button enabled again: note gone, own minimum width back", [pb.visible_text(), pb.custom_minimum_size.x], ["确认购买", 0.0])
	pb.queue_free()
	eq("R9g14b5 selection 热修 dark button: no （不可用） note", fm.panel.repair_btn.disabled_note, "")
	await unmount_fm()
	_release_holder()
	for pct in [100, 125, 150]:
		for pid in ["FLOW-REPAIR", "FLOW-REPAIR-DISABLED", "FLOW-ACTIVATE"]:
			await stage_flow(pid, "r9g14b5-%s-%d" % [pid, pct], Vector2i(1920, 1080), pct, [])
			await still_frames(2)
			var b = fm.information.confirmation.ok_btn if pid == "FLOW-ACTIVATE" else fm.confirm.ok_btn
			var vt: String = b.visible_text()
			if pid == "FLOW-REPAIR-DISABLED":
				eq("R9g14b5 %s %d: disabled 确认热修 · [金币]120（不可用）" % [pid, pct], [b.disabled, vt, b.text.ends_with("120 金币")], [true, "确认热修 · [金币]120（不可用）", true])
				var pad: float = b.get_theme_stylebox("disabled").get_minimum_size().x
				ok("R9g14b5 %s %d: the note fits inside the button" % [pid, pct], b.price_rects()["note"].end.x <= b.size.x - pad * 0.5 + 0.5 and b.price_rects()["prefix"].position.x >= pad * 0.5 - 0.5, [b.price_rects(), b.size, pad])
				# 4 disabled coin: brighter (alpha 0.9), pale ring, no shadow; still within the coin + 2 px.
				var g := _ring_ok(b)
				ok("R9g14b5 %s %d: disabled coin alpha 0.9, pale ring, no shadow, no disc" % [pid, pct], g["ok"] and b.COIN_DISABLED.a >= 0.85 and b.coin_ring()["color"] == b.coin_outline_disabled and b.coin_shadow()["color"].a == 0.0, g)
				ok("R9g14b5 %s %d: disabled ring the opposite of the enabled one (pale vs dark)" % [pid, pct], b.coin_outline_disabled.get_luminance() > 0.5 and b.coin_outline.get_luminance() < 0.2, [b.coin_outline_disabled, b.coin_outline])
			else:
				ok("R9g14b5 %s %d: enabled gold button without （不可用）" % [pid, pct], not b.disabled and not vt.contains("不可用"), vt)
			await unmount_fm()
			_release_holder()


# ---------------------------------------------------------------- R9g14b6 (font: Source Han Sans CN)

## R9g14b6: the bundled files (byte-identical to research/2026-11-09-font-lock-source-han-sans/fonts-manifest.json).
const B6_FONT_SHA := {
	"res://assets/formal/fonts/SourceHanSansCN-Regular.otf": "e2bc8a2e7f37474b774fff8db758681ece40bb6947a90d571bce9dd60671a8e4",
	"res://assets/formal/fonts/SourceHanSansCN-Medium.otf": "a94e558a2fe972bee4f46bce0843abff37063fd68c33f1e7d9058f6f09432b01",
}
const B6_LICENSE_SHA := "fcac737e761ec63dbfbdce11030a1780161920d80315edba9c8beff1c2bac5a2"


## R9g14b6: every character inside GDScript string literals (\uXXXX decoded, comments skipped) of src/formal and
## inside JSON string values of content/. Returns {char: "file:line"}.
func _b6_literal_chars() -> Dictionary:
	var out := {}
	var tok := RegEx.create_from_string("\"((?:[^\"\\\\]|\\\\.)*)\"|'((?:[^'\\\\]|\\\\.)*)'|#")
	var esc := RegEx.create_from_string("\\\\u([0-9a-fA-F]{4})")
	var files: Array = []
	_b6_walk("res://src/formal", ".gd", files)
	_b6_walk("res://content", ".json", files)
	for p in files:
		var text := FileAccess.get_file_as_string(p)
		if p.ends_with(".json"):
			var acc: Array = []
			_b6_json_strings(JSON.parse_string(text), acc)
			for s in acc:
				for ch in s:
					if ch.unicode_at(0) >= 0x20 and not out.has(ch): out[ch] = p
			continue
		var ln := 0
		for line in text.split("\n"):
			ln += 1
			for m in tok.search_all(line):
				if m.get_string() == "#": break
				var lit: String = m.get_string(1) if m.get_start(1) >= 0 else m.get_string(2)
				for e in esc.search_all(lit):
					lit = lit.replace(e.get_string(), char(e.get_string(1).hex_to_int()))
				for ch in lit:
					if ch.unicode_at(0) >= 0x20 and not out.has(ch): out[ch] = "%s:%d" % [p, ln]
	return out


func _b6_walk(dir: String, ext: String, acc: Array) -> void:
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(ext): acc.append(dir.path_join(f))
	for d in DirAccess.get_directories_at(dir):
		_b6_walk(dir.path_join(d), ext, acc)


func _b6_json_strings(o, acc: Array) -> void:
	if o is String: acc.append(o)
	elif o is Array:
		for x in o: _b6_json_strings(x, acc)
	elif o is Dictionary:
		for k in o:
			acc.append(str(k)); _b6_json_strings(o[k], acc)


## R9g14b6: export_presets.cfg is not part of the isolated suite runtime (ui_layout_run.py copies src / tests /
## content / assets / project.godot only), so look in res:// first, then in the parent directories.
func _b6_export_presets() -> String:
	var d := ProjectSettings.globalize_path("res://").trim_suffix("/")
	for _i in 8:
		if FileAccess.file_exists(d.path_join("export_presets.cfg")) and FileAccess.file_exists(d.path_join("project.godot")):
			return d.path_join("export_presets.cfg")
		d = d.get_base_dir()
	return ""


## R9g14b6 per-variant: the real faces in the shot matrix (default = bundled Regular, 600 role = bundled Medium).
func _r9g14b6_shot_checks(tag: String, _pid: String) -> void:
	var df: Font = fm.get_theme_default_font()
	var tf: Font = fm.top_coins.get_theme_font("font")
	eq(tag + ": R9g14b6 default face = Source Han Sans CN Regular, coins (600 role) = Medium",
		[df.resource_path, df.get_font_weight(), tf.resource_path, tf.get_font_weight()],
		[R3S.FONT_REGULAR, 400, R3S.FONT_MEDIUM, 500])


func case_r9g14b6() -> void:
	begin("R9g14b6")
	# 1 files: bundled bytes = the locked manifest; licence beside the product (not in the runtime copy).
	for p in B6_FONT_SHA:
		eq("R9g14b6 font file sha256 = font-lock manifest: " + p.get_file(), FileAccess.get_sha256(p), B6_FONT_SHA[p])
	ok("R9g14b6 no Bold face bundled", not FileAccess.file_exists("res://assets/formal/fonts/SourceHanSansCN-Bold.otf"))
	# 3 project default font and the faces really used at runtime.
	eq("R9g14b6 no project gui/theme/custom_font (fresh-import error); fonts installed at runtime", ProjectSettings.get_setting("gui/theme/custom_font", ""), "")
	var w := demo_world()
	await mount_world("s-r9g14b6", w)
	await ticks(3)
	var df: Font = fm.get_theme_default_font()
	eq("R9g14b6 runtime default font: Source Han Sans CN Regular 400 (file path)", [df.resource_path, df.get_font_name(), df.get_font_style_name(), df.get_font_weight(), df is FontFile], [R3S.FONT_REGULAR, "Source Han Sans CN", "Regular", 400, true])
	eq("R9g14b6 ThemeDB fallback font = the same Regular", ThemeDB.fallback_font.resource_path, R3S.FONT_REGULAR)
	var dth := ThemeDB.get_default_theme()
	eq("R9g14b6 default theme: default font Regular; RichTextLabel bold Medium, italics / mono Regular",
		[dth.default_font.resource_path, dth.get_font("bold_font", "RichTextLabel").resource_path, dth.get_font("bold_italics_font", "RichTextLabel").resource_path, dth.get_font("italics_font", "RichTextLabel").resource_path, dth.get_font("mono_font", "RichTextLabel").resource_path],
		[R3S.FONT_REGULAR, R3S.FONT_MEDIUM, R3S.FONT_MEDIUM, R3S.FONT_REGULAR, R3S.FONT_REGULAR])
	var probe_l := Label.new()
	fm.add_child(probe_l)
	await still_frames(1)
	eq("R9g14b6 a plain new Label (no overrides) draws Regular", probe_l.get_theme_font("font").resource_path, R3S.FONT_REGULAR)
	probe_l.queue_free()
	ok("R9g14b6 Regular keeps the engine's system fallback only for glyphs it lacks (allow_system_fallback)", (df as FontFile).allow_system_fallback, (df as FontFile).allow_system_fallback)
	# 4 the 600 role: a real Medium face, no synthetic embolden / FontVariation.
	var bf: Font = R3S.bold(df)
	eq("R9g14b6 R3.bold = Source Han Sans CN Medium 500 (file path, FontFile)", [bf.resource_path, bf.get_font_weight(), bf is FontFile, bf != df], [R3S.FONT_MEDIUM, 500, true, true])
	eq("R9g14b6 R3.bold ignores its argument (same Medium for any base)", R3S.bold(ThemeDB.fallback_font), bf)
	eq("R9g14b6 600-role labels draw Medium (coins, field title)", [fm.top_coins.get_theme_font("font").resource_path, fm.field_title.get_theme_font("font").resource_path if is_instance_valid(fm.field_title) else R3S.FONT_MEDIUM], [R3S.FONT_MEDIUM, R3S.FONT_MEDIUM])
	var ML = load("res://src/formal/ui/money_label.gd")
	eq("R9g14b6 MoneyLabel.body_font = bundled Regular (no SystemFont)", [ML.body_font(bf).resource_path, ML.body_font(df) == df], [R3S.FONT_REGULAR, true])
	var sys_users: Array = []
	var files: Array = []
	_b6_walk("res://src/formal", ".gd", files)
	for p in files:
		var t := FileAccess.get_file_as_string(p)
		for ln in t.split("\n"):
			var code := ln.get_slice("#", 0)
			if code.contains("SystemFont") or code.contains("BODY_FACES"): sys_users.append(p)
	eq("R9g14b6 no SystemFont lookup / BODY_FACES left in src/formal", sys_users, [])
	# 5 glyph coverage: no ✗, every literal character in both faces (format chars U+200B / U+2060 zero-width).
	var chars := _b6_literal_chars()
	ok("R9g14b6 literal character scan found the product strings", chars.size() >= 850, chars.size())
	eq("R9g14b6 no ✗ U+2717 in any product string", chars.get("✗", ""), "")
	var missing: Array = []
	for ch in chars:
		var cp: int = ch.unicode_at(0)
		if cp in [0x200B, 0x2060]: continue
		if not df.has_char(cp) or not bf.has_char(cp): missing.append([ch, "U+%04X" % cp, chars[ch]])
	eq("R9g14b6 every product string character is in Regular and Medium", missing, [])
	eq("R9g14b6 U+2060 / U+200B render zero-width (no tofu)", [df.get_string_size("等⁠级", 0, -1, 16).x, df.get_string_size("0​→", 0, -1, 16).x],
		[df.get_string_size("等级", 0, -1, 16).x, df.get_string_size("0→", 0, -1, 16).x])
	ok("R9g14b6 build preview rule prefix is × (formal_main)", FileAccess.get_file_as_string("res://src/formal/formal_main.gd").contains("(\"× \" if broken"))
	# 6 export filter: fonts and licence in every preset.
	var ep := _b6_export_presets()
	var filters: Array = []
	if ep != "":
		for ln in FileAccess.get_file_as_string(ep).split("\n"):
			if ln.begins_with("include_filter="): filters.append(ln)
	ok("R9g14b6 export_presets.cfg found", ep != "", ep)
	ok("R9g14b6 export include_filter has assets/formal/fonts/*.otf and the licence (both presets)", filters.size() == 2 and filters.all(func(f): return f.contains("assets/formal/fonts/*.otf") and f.contains("licenses/SourceHanSans/LICENSE.txt")), filters)
	var lic := ep.get_base_dir().path_join("licenses/SourceHanSans/LICENSE.txt") if ep != "" else ""
	eq("R9g14b6 licence file sha256 = font-lock manifest", FileAccess.get_sha256(lic) if lic != "" else "", B6_LICENSE_SHA)
	r3_records.append({"r9g14b6": "export", "presets": ep, "presets_sha256": FileAccess.get_sha256(ep) if ep != "" else "", "filters": filters})
	# 7 width fixes: build card second line (half-width "·") inside its card at 1280 @ 100.
	fm.set_build_open(true)
	await still_frames(3)
	var out_cards: Array = []
	for k in cat.kind_order:
		var b: Button = fm.menu.button(k) if cat.kinds[k]["unlock"] in fm.session.world["researched"] else fm.menu.locked_card(k)
		var c: Dictionary = fm.menu._cards[b.name]
		if c["line"].get_theme_font("font") != R3S.half_dot() or not b.get_global_rect().grow(0.5).encloses(c["line"].get_global_rect()):
			out_cards.append([k, c["line"].text, c["line"].get_global_rect(), b.get_global_rect()])
	eq("R9g14b6 1280@100 build cards: second line in the half-dot face and inside the card", out_cards, [])
	eq("R9g14b6 half-dot face = bundled Regular + halt, full-width · halved", [(R3S.half_dot() as FontVariation).base_font.resource_path, roundi(R3S.half_dot().get_string_size("·", 0, -1, 20).x), roundi(df.get_string_size("·", 0, -1, 20).x)], [R3S.FONT_REGULAR, 10, 20])
	fm.set_build_open(false)
	await unmount_fm()
	# 7 rail at 1280 x 150: the tighter rail caption keeps the shell inside the window; removed again at 100 %.
	await mount_world("s-r9g14b6-150", demo_world(), Vector2i(1280, 720), 150)
	await still_frames(3)
	var rf: Font = fm.nav_build_btn.get_theme_font("font")
	eq("R9g14b6 1280@150 rail caption: Regular, line box −1 above", [rf is FontVariation, (rf as FontVariation).base_font.resource_path if rf is FontVariation else "", (rf as FontVariation).spacing_top if rf is FontVariation else 0], [true, R3S.FONT_REGULAR, -1])
	var need: Vector2 = fm.get_node("Root").get_combined_minimum_size()
	ok("R9g14b6 1280@150 shell minimum height fits 720 (was 724 before the rail fix)", need.y <= 720.0, need)
	ok("R9g14b6 1280@150 status bar inside the window", fm.get_node("Root/StatusBar").get_global_rect().end.y <= 720.5, fm.get_node("Root/StatusBar").get_global_rect())
	fm.set_ui_scale(1.0)
	await still_frames(5)
	eq("R9g14b6 back at 100 %: rail caption override removed", fm.nav_build_btn.has_theme_font_override("font"), false)
	var tt: Font = fm.tutorial_card_title.get_theme_font("font")
	eq("R9g14b6 100 % tutorial title: Medium, line box −1 below (21 px frame)", [tt is FontVariation, (tt as FontVariation).base_font.resource_path if tt is FontVariation else "", (tt as FontVariation).spacing_bottom if tt is FontVariation else 0], [true, R3S.FONT_MEDIUM, -1])
	fm.open_help("H09")
	await still_frames(2)
	var tb: Button = fm.help_panel.topic_buttons.values()[0]
	var tf: Font = tb.get_theme_font("font")
	eq("R9g14b6 help topic rows: Regular, line box −1 above / below", [tf is FontVariation, (tf as FontVariation).base_font.resource_path if tf is FontVariation else "", (tf as FontVariation).spacing_top if tf is FontVariation else 0, (tf as FontVariation).spacing_bottom if tf is FontVariation else 0], [true, R3S.FONT_REGULAR, -1, -1])
	fm.help_panel.close_btn.pressed.emit()
	await still_frames(1)
	await unmount_fm()
	_release_holder()



# ---------------------------------------------------------------- R9g14b7 (help pages + line breaks after the font)

## tasks/UI-IMPL-R3-R9g14-CLAUDE-DEV-BATCH7-HELP.md: the six real help body widths / sizes (r3s4 shots, b6 records).
const B7_COMBOS := [[788, 15], [897, 16], [920, 18], [889, 17], [1041, 20]]
const B7_BAD_START := "^[×→，。；：、）》」』”’！？%…–]"
const B7_H11_P3 := "首次指导尚未结束时，离线摘要先以非模态提示显示；可手动打开完整结果，引导卡保持可见。"


## R9g14b7: every wrapped line of `text_` (WORD_SMART like the labels) at width / size: [start, end] pairs per line.
func _b7_lines(text_: String, font: Font, fs: int, width: float) -> Array:
	var ts := TextServerManager.get_primary_interface()
	var out: Array = []
	var base := 0
	for para in text_.split("\n"):
		var rid := ts.create_shaped_text()
		ts.shaped_text_add_string(rid, para, font.get_rids(), fs, font.get_opentype_features())
		var br := ts.shaped_text_get_line_breaks(rid, width, 0, TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE)
		ts.free_rid(rid)
		for k in range(0, br.size(), 2):
			out.append([base + br[k], base + br[k + 1], k + 2 >= br.size()])
		base += para.length() + 1
	return out


## R9g14b7 / R9g14b8: line-break problems of a text at one width, to the §12.2 standard (b8; decisions/2026-11-08-
## r9g14-followups-offscreen-render.md): (2) a number + unit split (R3.unit_pattern), (3) a Latin word / digit
## string split ("Enter", "T2-00", "F01–F06", "06:00–18:00", "1,400"), (1) a line starting with a closing / middle
## mark, "×" or "→", and (4, tails = true) a non-last line of a paragraph ending ≥ 2 em short. A break between two
## ideographs is allowed (b7's protected-word list and its "word" problem are gone). b7's one-character paragraph
## end ("orphan") is not one of the four rules: it is returned only with orphans = true (help bodies, recorded).
func _b7_break_problems(text_: String, font: Font, fs: int, width: float, tails := false, orphans := false) -> Array:
	var bad: Array = []
	var lines := _b7_lines(text_, font, fs, width)
	var starts: Array = []
	for ln in lines:
		if ln[0] > 0 and text_[ln[0] - 1] != "\n": starts.append(ln[0])
	for m in RegEx.create_from_string(R3S.unit_pattern()).search_all(text_):
		for st in starts:
			if st > m.get_start() and st < m.get_end(): bad.append(["number+unit", R3S.plain(m.get_string()), st])
	for m in RegEx.create_from_string(B8_RUN).search_all(text_):
		for st in starts:
			if st > m.get_start() and st < m.get_end(): bad.append(["latin/digit", R3S.plain(m.get_string()), st])
	var rx := RegEx.create_from_string(B7_BAD_START)
	for st in starts:
		var rest: String = text_.substr(st, 3).replace(R3S.WJ, "").replace(R3S.ZWSP, "").strip_edges()
		if rx.search(rest) != null: bad.append(["line start", R3S.plain(text_.substr(st, 6))])
	for ln in lines:
		var seg: String = text_.substr(ln[0], ln[1] - ln[0])
		if not ln[2]:
			if tails:
				var tail: float = (width - font.get_string_size(seg.strip_edges(false, true), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x) / fs
				if tail >= 2.0: bad.append(["tail %.2f em" % tail, R3S.plain(seg.right(8))])
		elif orphans and ln[0] > 0 and text_[ln[0] - 1] != "\n" and RegEx.create_from_string("[\\s⁠ ​，。；：、（）“”…]").sub(seg, "", true).length() <= 1:
			bad.append(["orphan", R3S.plain(seg)])
	return bad


## R9g14b8: a Latin word / digit string (rule 3), joined pieces included.
const B8_RUN := "[A-Za-z0-9](?:[A-Za-z0-9:.,%\\-–⁠]*[A-Za-z0-9%])?"


## R9g14b7 B2 (b8: the visible rect of the screenshot, see ft10_12slot_runner b8_visible_rect — b7 measured the
## viewport as "size − panel margins" and passed while the cut line drew in the margin strip): text lines / buttons of
## a scroll area cut by its visible edge — the bottom at scroll 0, the top at the end of the range ([top, bottom, edge]).
func _b7_cut_lines(sc: ScrollContainer) -> Array:
	return b8_cut_lines(sc)[2].map(func(c): return [c[1], c[2], c[3]])


## R9g14b7 per-variant (every shot page): help footer / topic list / body, B1 labels on screen, B2 scroll areas.
func _r9g14b7_shot_checks(tag: String, pid: String) -> void:
	if pid.begins_with("H") and pid.length() == 3 and fm.help_panel.visible:
		var hp = fm.help_panel
		var row: Array = [hp.close_btn] + hp.anchor_buttons + [hp.seen_btn]
		var ys: Array = row.map(func(b): return snappedf(b.get_global_rect().position.y, 0.5))
		var hs: Array = row.map(func(b): return snappedf(b.size.y, 0.5))
		ok(tag + ": R9g14b7 help footer buttons on one row, equal height", ys.all(func(y): return y == ys[0]) and hs.all(func(h): return h == hs[0]), [ys, hs, hp.anchor_fit])
		var foot_in: Rect2 = hp._foot.get_global_rect()
		ok(tag + ": R9g14b7 help footer row inside the footer", row.all(func(b): return foot_in.grow(0.5).encloses(b.get_global_rect())), [foot_in, row.map(func(b): return b.get_global_rect())])
		var vis := R3S.plain(hp.body.text + hp.topic_title.text + hp.anchor_note.text + hp.seen_label.text + "".join(row.map(func(b): return b.text + b.tooltip_text)))
		ok(tag + ": R9g14b7 help: no player-visible RP", RegEx.create_from_string("\\bRP\\b").search(vis) == null, vis.left(60))
		var lr: Rect2 = hp.list_scroll.get_global_rect()
		var tb: Rect2 = hp.topic_buttons[pid].get_global_rect()
		ok(tag + ": R9g14b7 help: the selected topic row is fully visible in the list", lr.grow(0.5).encloses(tb), [lr, tb])
		eq(tag + ": R9g14b7 help: no topic row cut by the list viewport", _b7_cut_lines(hp.list_scroll), [])
		var bl: Label = hp.body
		var sb: StyleBox = bl.get_theme_stylebox("normal")
		var wdt: float = bl.size.x - (sb.get_minimum_size().x if sb != null else 0.0)
		eq(tag + ": R9g14b7/b8 help body (§12.2): no number + unit / Latin-digit split, no line-start mark, no ≥ 2 em tail", _b7_break_problems(bl.text, bl.get_theme_font("font"), bl.get_theme_font_size("font_size"), wdt, true), [])
		r3_records.append({"r9g14b8": tag + " help body orphans (info, not a §12.2 rule)", "orphans": _b7_break_problems(bl.text, bl.get_theme_font("font"), bl.get_theme_font_size("font_size"), wdt, false, true).filter(func(b): return b[0] == "orphan")})
		r3_records.append({"r9g14b7": tag + " help footer", "anchor_fit": hp.anchor_fit, "row_y": ys, "row_h": hs, "foot": _g4_rect(hp._foot), "list": _g4_rect(hp.list_scroll), "topic": _g4_rect(hp.topic_buttons[pid])})
	# B1 labels on screen: protected words / units / line starts at their real width and size.
	var labels: Array = []
	if fm.overview.is_visible_in_tree(): labels += [fm.overview.income_message, fm.overview.end_body]
	if fm.panel.warn.is_visible_in_tree(): labels.append(fm.panel.warn)
	var info = fm.information
	if info != null and info.is_visible_in_tree():
		for n in ["rs_note", "rs_effects", "rd_terrain", "rd_ops"]:
			var l = info.get(n)
			if l is Label and l.is_visible_in_tree(): labels.append(l)
	if sp().is_visible_in_tree(): labels += sp().find_children("*", "Label", true, false).filter(func(l): return l.autowrap_mode != TextServer.AUTOWRAP_OFF and l.is_visible_in_tree())
	if fm.layout_dlg != null and fm.layout_dlg.is_visible_in_tree() and fm.layout_dlg.info.is_visible_in_tree(): labels.append(fm.layout_dlg.info)  # b8
	for l in labels:
		if not l.is_visible_in_tree() or l.text == "": continue
		var sb2: StyleBox = l.get_theme_stylebox("normal")
		var w2: float = l.size.x - (sb2.get_minimum_size().x if sb2 != null else 0.0)
		# b8 (W2): §12.2 incl. rule 4 — no ≥ 2 em ragged end on a non-last line at its real width / size.
		eq(tag + ": R9g14b7/b8 %s word-bound wrap, §12.2: no number + unit / Latin-digit split, no line-start mark, no ≥ 2 em tail" % l.name, [l.autowrap_mode, _b7_break_problems(l.text, l.get_theme_font("font"), l.get_theme_font_size("font_size"), w2, true)], [TextServer.AUTOWRAP_WORD_SMART, []])
	# B2: every whole-line scroll area on screen ends its first screen on a whole line.
	for sc in fm.find_children("*", "ScrollContainer", true, false):
		if sc.has_meta("whole_lines") and sc.is_visible_in_tree() and sc.scroll_vertical == 0:
			eq(tag + ": R9g14b7/b8 %s first screen: last line whole or hidden (visible rect = clip rect − overlays)" % sc.get_parent().name, _b7_cut_lines(sc).filter(func(c): return c[2] > 0.0), [])


func case_r9g14b7() -> void:
	begin("R9g14b7")
	var HelpS = load("res://src/formal/ui/help_panel.gd")
	var font: Font = R3S.regular()
	# A1 no player-visible RP: help copy, and every string literal in src/formal (comments skipped) — the only RP left
	# is the model's internal invariant message (flow.gd, never shown).
	var rp_help: Array = []
	for hid in HelpS.BODIES:
		if RegEx.create_from_string("\\bRP\\b").search(R3S.plain(HelpS.BODIES[hid])) != null: rp_help.append(hid)
	eq("R9g14b7 A1 help bodies H01–H14: no RP", rp_help, [])
	var rp_src: Array = []
	var files: Array = []
	_b6_walk("res://src/formal", ".gd", files)
	var lit := RegEx.create_from_string("\"((?:[^\"\\\\]|\\\\.)*)\"")
	for p in files:
		for ln in FileAccess.get_file_as_string(p).split("\n"):
			var code := ln.get_slice("#", 0)
			for m in lit.search_all(code):
				if RegEx.create_from_string("\\bRP\\b").search(m.get_string(1)) != null: rp_src.append([p.get_file(), m.get_string(1)])
	eq("R9g14b7 A1 src/formal string literals: RP only as a node name and in model invariant messages (never shown)", rp_src, [["formal_main.gd", "RP"], ["flow.gd", " RP != Σ device energy × own efficiency"], ["tick.gd", "coins_uC / rp_uRP not canonical int64 (RP >= 0) at tick start"]])
	ok("R9g14b7 A1 H04 / H11 say 研究点", R3S.plain(HelpS.BODIES["H04"]).contains("需要 120 研究点") and R3S.plain(HelpS.BODIES["H04"]).contains("还差 119 研究点") and R3S.plain(HelpS.BODIES["H11"]).contains("金币和研究点变化"))
	# A2 H11 third paragraph (design text).
	eq("R9g14b7 A2 H11 third paragraph = design", R3S.plain(HelpS.BODIES["H11"]).split("\n")[2] if R3S.plain(HelpS.BODIES["H11"]).split("\n").size() > 2 else "", B7_H11_P3)
	# A5 H03 / H12 copy.
	ok("R9g14b7 A5 H03: 100 热量 (no 100 H)", R3S.plain(HelpS.BODIES["H03"]).contains("热量高于 100 热量为超温") and not R3S.plain(HelpS.BODIES["H03"]).contains("100 H"))
	var h12: String = R3S.plain(HelpS.BODIES["H12"])
	eq("R9g14b7 A5 H12 design copy: no 持久化尚未接入 / 当前时段在运营页查看", [h12.contains("持久化尚未接入"), h12.contains("当前时段在运营页查看"), h12.contains("可在设置手动选择白天或夜晚。主题仅影响画面，不改变经营规则。本版本设置仅本次会话生效。")], [false, false, true])
	# A4 / B1 help bodies at the six real widths: no → / × / closing mark at a line start, no ≥ 2 em tail, no orphan,
	# no split protected word / number + unit / range.
	var probs: Array = []
	for hid in HelpS.BODIES:
		for c in B7_COMBOS:
			for b in _b7_break_problems(HelpS.BODIES[hid], font, c[1], c[0], true): probs.append([hid, c, b])
	eq("R9g14b7/b8 A4/W3 help H01–H14 at the six real widths (§12.2): clean line breaks, no ≥ 2 em tail", probs.slice(0, 6), [])
	var arrow_starts: Array = []
	for fs in [14, 16, 18, 21]:
		for wdt in range(300, 1100, 7):
			for ln in _b7_lines(HelpS.BODIES["H05"], font, fs, wdt):
				if ln[0] > 0 and HelpS.BODIES["H05"].substr(ln[0], 2).replace(R3S.WJ, "").begins_with("→"): arrow_starts.append([fs, wdt])
	eq("R9g14b7 A4 H05 never starts a line with → (fs 14–21, width 300–1100)", arrow_starts.slice(0, 3), [])
	# B1 the cjk() rules themselves.
	# b8 (W1): no word joins (倒计时 / 寿命 free), units joined inside, a break allowed after "×" before a digit.
	eq("R9g14b7/b8 B1 R3.cjk: number + unit (unit joined inside), ×/→, ranges joined; no word list; idempotent; plain() gives the copy back",
		[R3S.cjk("没有倒计时，10 秒寿命，120 研究点，价×10%×剩余，0→1，A–Z，1440 经营秒，10 寿命秒"), R3S.cjk(R3S.cjk("当前售电为 0 电量/秒，价×10%")) == R3S.cjk("当前售电为 0 电量/秒，价×10%"), R3S.plain(R3S.cjk("客户接入站（U），经营时间 06:00 开始，价×10%"))],
		["没有倒计时，10\u00a0秒寿命，120\u00a0研\u2060究\u2060点，价\u2060×\u200b10%\u2060×剩余，0\u2060→1，A–\u2060Z，1440\u00a0经\u2060营\u2060秒，10\u00a0寿\u2060命\u2060秒", true, "客户接入站（U），经营时间 06:00 开始，价×10%"])
	ok("R9g14b8 W1 the b7 word list (CJK_WORDS) is gone", not (load("res://src/formal/ui/r3_style.gd") as Script).get_script_constant_map().has("CJK_WORDS"))
	# B1 sites: the reported texts never split a protected word / unit or start a line with a mark, at any width
	# 9–40 em and the sizes used (12–21 px).
	var FM = load("res://src/formal/formal_main.gd")
	var IS = load("res://src/formal/ui/information_shell.gd")
	var SP = load("res://src/formal/ui/settings_panel.gd")
	var sites := {"T-07 income": "供电未接通 · 当前售电为 0 电量/秒", "T-07 income2": "降压站、配电站缺失 · 当前售电为 0 电量/秒",
		"FLOW-REPAIR warn": FM.OVERHEAT_WARN, "no-cooler warn": FM.NO_COOLER_WARN, "RES note": IS.NOTE_FULL, "RES level": IS.LEVEL_TECH_TEXT,
		"RES level note": IS.LEVEL_TECH_NOTE, "REG ops": "进入独立新场地，只获得初始地块；需在当地建设供电链。不赠送设备，也不会把其他场地的设备搬过来。",
		"REG terrain": "平原与河湾。初始可建 110 格；扩建分 3 段，按顺序逐块开放。12 格永久地形不可建造，扩建也不会收费买它们。",
		"STATE-BANKRUPT": "本轮已破产，经营停止，本轮救助已使用；设备与场地保持可查看。",
		"SET status": "当前界面：100%（来源：默认）· 当前主题：自动 · 跟经营时间（生效：白天；来源：自动（经营时间））· 默认：界面 100%、主题自动（经营时间）",  # b8: no final 。 (W2)
		"12SLOT-draft info": "单击草稿中的设备选中，也可用方向键移动格光标、Enter 选中；左侧选种类放置；中键或 Space+左键平移，滚轮缩放"}
	var site_bad: Array = []
	for k in sites:
		var t: String = R3S.cjk(sites[k])
		for fs in [12, 14, 16, 18, 21]:
			for em in range(9, 41):
				for b in _b7_break_problems(t, font, fs, em * fs + 0.5): site_bad.append([k, fs, em, b])
	eq("R9g14b7 B1 reported sites (cjk text, 12–21 px, 9–40 em): no split word / unit, no line-start mark", site_bad.slice(0, 6), [])
	# b8 control (was: without the word joins T-07 splits 当前 / 售电 — no longer a problem under §12.2): without
	# cjk() the same texts do split a number from its unit at some width, so the sweep above can see one.
	var ctl: Array = []
	for k in sites:
		for fs in [12, 14, 16, 18, 21]:
			for em in range(9, 41):
				for b in _b7_break_problems(sites[k], font, fs, em * fs + 0.5):
					if b[0] == "number+unit": ctl.append([k, fs, em])
	ok("R9g14b7/b8 B1 control: without R3.cjk the sites do split a number + unit at some width", ctl.size() > 0, ctl.slice(0, 3))
	# Mounted: the B1 labels wrap by words and carry the cjk text.
	await mount_world("s-r9g14b7", demo_world())
	await ticks(3)
	fm.information_buttons["research"].pressed.emit()
	await still_frames(2)
	var cand := {"income_message": fm.overview.income_message, "end_body": fm.overview.end_body, "warn": fm.panel.warn,
		"rs_note": fm.information.rs_note, "rs_effects": fm.information.rs_effects, "rd_terrain": fm.information.rd_terrain,
		"rd_ops": fm.information.rd_ops, "settings status": sp().status if sp() != null else null,
		"draft info": fm.layout_dlg.info if fm.layout_dlg != null else null, "help body": fm.help_panel.body}
	var built: Array = cand.keys().filter(func(k): return cand[k] is Label)
	ok("R9g14b7 B1 labels built for the check (≥ 7 of 10)", built.size() >= 7, built)
	eq("R9g14b7 B1 labels wrap by words (AUTOWRAP_WORD_SMART)", built.filter(func(k): return cand[k].autowrap_mode != TextServer.AUTOWRAP_WORD_SMART), [])
	r3_records.append({"r9g14b7": "B1 labels checked", "labels": built})
	ok("R9g14b7 B1 income message carries the joins", fm.overview.income_message.text == R3S.cjk(R3S.plain(fm.overview.income_message.text)), fm.overview.income_message.text.c_escape())
	# B2 whole-line scroll areas registered (help list, selection details, layout diff table).
	ok("R9g14b7 B2 help topic list / selection details use the whole-line rule", fm.help_panel.list_scroll.has_meta("whole_lines") and fm.panel.find_children("*", "ScrollContainer", true, false).any(func(c): return c.has_meta("whole_lines")))
	# B2 the rule on a synthetic scroll area: 8 wrapped lines in a 100 px viewport end on a whole line; a control
	# without the rule cuts one.
	# b8: in a 100 px box; measured on the visible rect (the ScrollContainer's own clip rect), not "size − margin".
	var holder := VBoxContainer.new()
	holder.position = Vector2(10, 10)
	holder.size = Vector2(200, 100)
	fm.add_child(holder)
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	holder.add_child(sc)
	var sl := Label.new()
	sl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sl.custom_minimum_size.x = 180
	sl.text = "一二三四五六七八九十".repeat(8)
	sc.add_child(sl)
	await still_frames(2)
	var before := _b7_cut_lines(sc).filter(func(c): return c[2] > 0.0)
	R3S.whole_lines(sc)
	await still_frames(3)
	var m: float = sc.get_meta("whole_lines", 0.0)
	ok("R9g14b7/b8 B2 whole-line rule: control cut a line; after the rule the ScrollContainer's own rect (its clip edge) ends on a whole line (margin %d px)" % m, not before.is_empty() and _b7_cut_lines(sc).filter(func(c): return c[2] > 0.0).is_empty() and m > 0 and sc.get_parent() is MarginContainer and absf(sc.get_parent().size.y - 100.0) < 0.5 and absf(sc.size.y - (100.0 - m)) < 0.5, [before, m, sc.size])
	sc.scroll_vertical = int(sc.get_v_scroll_bar().max_value)
	await still_frames(2)
	ok("R9g14b7/b8 B2 the area still scrolls to its end; the end of the range starts on a whole line", b8_cut_lines(sc)[2].is_empty() and sc.scroll_vertical > 0 and sc.scroll_vertical + sc.size.y >= sl.size.y - 0.5, [b8_cut_lines(sc), sc.scroll_vertical, sc.size.y, sl.size.y, sc.get_meta("whole_lines_pad", 0.0)])
	holder.queue_free()
	# B3 the footprint tag's right inner space.
	var fv = fm.view
	var vf: Font = fv.get_theme_default_font()
	eq("R9g14b7 B3 tag width: text + 8 (CJK end) / text + 10 (digit end, e.g. 风机底座 · 1×1)",
		[fv._tag_size(vf, "风机底座 · 1×1").x - vf.get_string_size("风机底座 · 1×1", HORIZONTAL_ALIGNMENT_LEFT, -1, fv.LABEL_FS).x, fv._tag_size(vf, "风力发电机 · 正常").x - vf.get_string_size("风力发电机 · 正常", HORIZONTAL_ALIGNMENT_LEFT, -1, fv.LABEL_FS).x], [10.0, 8.0])
	await unmount_fm()
	_release_holder()
	# A3 / C1 per window and scale: footer one row, selected topic visible, 经营概况 values Medium.
	for cfg in [[Vector2i(1280, 720), 100], [Vector2i(1280, 720), 125], [Vector2i(1280, 720), 150], [Vector2i(1920, 1080), 100], [Vector2i(1920, 1080), 150]]:
		var vt := "%dx%d@%d" % [cfg[0].x, cfg[0].y, cfg[1]]
		await mount_world("s-r9g14b7-%d-%d" % [cfg[0].x, cfg[1]], demo_world(), cfg[0], cfg[1])
		await still_frames(3)
		var sv: Array = fm.overview.summary_rows.values().map(func(l): return l.get_theme_font("font").resource_path)
		eq("R9g14b7 C1 %s 经营概况 values: Medium (600 role)" % vt, sv.filter(func(p): return p != R3S.FONT_MEDIUM), [])
		r3_records.append({"r9g14b7": "C1 " + vt, "summary_values": sv, "top_coins": fm.top_coins.get_theme_font("font").resource_path, "top_title": fm.top_title.get_theme_font("font").resource_path})
		var stacked: Array = []
		var hidden: Array = []
		for hid in HelpS.BODY_COPY:
			fm.open_help(hid)
			await still_frames(2)
			var hp = fm.help_panel
			var row: Array = [hp.close_btn] + hp.anchor_buttons + [hp.seen_btn]
			var y0: float = row[0].get_global_rect().position.y
			if not row.all(func(b): return absf(b.get_global_rect().position.y - y0) < 0.5 and absf(b.size.y - row[0].size.y) < 0.5): stacked.append([hid, row.map(func(b): return b.get_global_rect())])
			if not hp.list_scroll.get_global_rect().grow(0.5).encloses(hp.topic_buttons[hid].get_global_rect()): hidden.append(hid)
			hp.close_btn.pressed.emit()
			await still_frames(1)
		eq("R9g14b7 A3 %s help footer: one row of equal-height buttons (H01–H14)" % vt, stacked.slice(0, 2), [])
		eq("R9g14b7 A3 %s help: the selected topic row visible (H01–H14)" % vt, hidden, [])
		await unmount_fm()
		_release_holder()



# ---------------------------------------------------------------- R9g14b8 (line breaks to §12.2, whole-line scroll areas)

## tasks/UI-IMPL-R3-R9g14-CLAUDE-DEV-BATCH8-WRAP.md: W1 / W2 / W3 / B2 / B2b (headless; the screenshot-moment checks are
## ft10_12slot_runner shot() + _r9g14b7_shot_checks).
func case_r9g14b8() -> void:
	begin("R9g14b8")
	var HelpS = load("res://src/formal/ui/help_panel.gd")
	# W1: units are real units only (no 经营 / 寿命 on their own), the unit joins hold inside the unit.
	eq("R9g14b8 W1 CJK_UNITS: no 经营 / 寿命 alone; 经营秒 / 寿命秒 / 研究点 / 金币 / 热量 present",
		[R3S.CJK_UNITS.has("经营"), R3S.CJK_UNITS.has("寿命"), ["经营秒", "寿命秒", "研究点", "金币", "热量"].all(func(u): return R3S.CJK_UNITS.has(u))], [false, false, true])
	var font: Font = R3S.regular()
	var unit_split: Array = []
	for t in ["需要 120 研究点才能研究", "启用费 2000 金币", "每秒另扣 10 寿命秒；", "一个经营日为 1440 经营秒。", "当前售电为 0 电量/秒", "热量高于 100 热量为超温"]:
		var ct: String = R3S.cjk(t)
		for fs in [12, 14, 16, 18, 21]:
			for wdt in range(fs * 8, fs * 16, 3):  # from 8 em: the widest unit (120 研究点) fits a line
				for b in _b7_break_problems(ct, font, fs, wdt):
					if b[0] == "number+unit": unit_split.append([t, fs, wdt, b])
	eq("R9g14b8 W1 number + unit never split (8–16 em, 12–21 px)", unit_split.slice(0, 4), [])
	# W1: a break between two ideographs is allowed — 倒计时 / 当前售电 are not joined any more.
	ok("R9g14b8 W1 no word joins inside 倒计时 / 当前售电 / 接入站", not R3S.cjk("没有倒计时，当前售电，客户接入站").contains(R3S.WJ))
	# W3: six batch-7 copy edits back to the design wording; the others kept (see help_panel.gd BODY_COPY note).
	var bc: Dictionary = HelpS.BODY_COPY
	eq("R9g14b8 W3 design wording restored (H01 再由 / H03 钱不够就 / H04 不降低收益 / H05 需要两次 / H10 列出 / H13 R 旋转)",
		[bc["H01"].contains("，再由客户接入站"), bc["H03"].contains("钱不够就跳过"), bc["H04"].contains("科研不降低收益"), bc["H05"].contains("需要两次、"), bc["H10"].contains("现金明细列出"), bc["H13"].contains("逐格移动，R 旋转")],
		[true, true, true, true, true, true])
	eq("R9g14b8 W3 kept edits (design wording gives a ≥ 2 em line end at a real width)",
		[bc["H02"].contains("列依次是 A–Z、AA–AJ"), bc["H04"].contains("只表示已开始产点：有 1 研究点时"), bc["H05"].contains("需单独付费升级"), bc["H05"].contains("，均向上取整。"), bc["H09"].contains("不保存金币"), bc["H10"].contains("按该台实际建造价"), bc["H12"].contains("从经营时间 06:00"), bc["H14"].contains("明确的阅读确认"), bc["H14"].contains("只表示导览已阅，")],
		[true, true, true, true, true, true, true, true, true])
	# W2 the settings status line at the real window / scale widths, every theme mode: no ≥ 2 em tail (s02 / s03 /
	# g02 / g07 / g09: 4–7 character ends after 主题自动), no number + unit / Latin split, no line-start mark.
	var set_bad: Array = []
	var tut_bad: Array = []
	for cfg in [[Vector2i(1280, 720), 100], [Vector2i(1280, 720), 125], [Vector2i(1280, 720), 150], [Vector2i(1920, 1080), 100], [Vector2i(1920, 1080), 125], [Vector2i(1920, 1080), 150]]:
		var vt := "%dx%d@%d" % [cfg[0].x, cfg[0].y, cfg[1]]
		await mount_world("s-r9g14b8-%d-%d" % [cfg[0].x, cfg[1]], demo_world(), cfg[0], cfg[1])
		await ticks(3)
		await settings_open()
		for mode in ["auto", "day", "night"]:
			sp().theme_buttons[mode].pressed.emit()
			await still_frames(2)
			var l: Label = sp().status
			var sb: StyleBox = l.get_theme_stylebox("normal")
			var w: float = l.size.x - (sb.get_minimum_size().x if sb != null else 0.0)
			for b in _b7_break_problems(l.text, l.get_theme_font("font"), l.get_theme_font_size("font_size"), w, true): set_bad.append([vt, mode, b])
			r3_records.append({"r9g14b8": "W2 settings status " + vt + " " + mode, "width": w, "fs": l.get_theme_font_size("font_size"), "lines": l.get_line_count(), "text": R3S.plain(l.text)})
		if sp().get("close_btn") != null: sp().close_btn.pressed.emit()
		await still_frames(1)
		await unmount_fm()
		_release_holder()
	eq("R9g14b8 W2 settings status line, 6 window / scale × 3 modes: §12.2 incl. no ≥ 2 em tail", set_bad.slice(0, 4), [])
	# B2 registrations: every whole-line scroll area sits in its clip (MarginContainer; the 差额 tab keeps its title).
	await mount_world("s-r9g14b8-reg", demo_world())
	await ticks(3)
	if fm.get("nav_build_btn") != null: fm.nav_build_btn.pressed.emit()
	await still_frames(1)
	var areas: Array = fm.find_children("*", "ScrollContainer", true, false).filter(func(c): return c.has_meta("whole_lines"))
	ok("R9g14b8 B2 whole-line areas: help list, selection details, tutorial review (+ draft diff when built)", areas.size() >= 3 and fm.help_panel.list_scroll.has_meta("whole_lines") and fm.tutorial_panel.scroll.has_meta("whole_lines") and fm.panel.details_scroll.has_meta("whole_lines"), areas.map(func(c): return str(c.get_parent().name)))
	eq("R9g14b8 B2 each whole-line area is inside its clip MarginContainer (named as the area when the area has a set name)", areas.filter(func(c): return not (c.get_parent() is MarginContainer and c.get_parent().has_meta("whole_lines_clip") and (c.get_parent().name == c.name or str(c.name).begins_with("@")))).map(func(c): return str(c.get_path())), [])
	await unmount_fm()
	_release_holder()
	# B2b the tutorial review (12SLOT-tutorial / -locate): first screen and scroll end start / end on whole lines; the
	# box is inside the window and, where it fits between the rail and the right column, does not cover the column.
	for cfg in [[Vector2i(1280, 720), 100], [Vector2i(1280, 720), 125], [Vector2i(1280, 720), 150], [Vector2i(1920, 1080), 100], [Vector2i(1920, 1080), 125], [Vector2i(1920, 1080), 150]]:
		var vt := "%dx%d@%d" % [cfg[0].x, cfg[0].y, cfg[1]]
		var w0 := world_with({"completed": ["TUT-01", "TUT-08"], "seen_help": ["H14"], "guided": true})
		await mount_args(seed_dir("b8-tour-%d-%d" % [cfg[0].x, cfg[1]], w0), cfg[0], 100, [])
		fm.session.take_completions()
		await apply_settings("b8 " + vt, cfg[1], "day", false, false)
		fm.tutorial_btn.pressed.emit()
		await still_frames(1)
		var p = fm.tutorial_panel
		p.rows["TUT-08"]["review"].pressed.emit()
		await still_frames(2)
		var sc: ScrollContainer = p.scroll
		for st in ["top", "end"]:
			sc.scroll_vertical = 0 if st == "top" else int(sc.get_v_scroll_bar().max_value)
			await still_frames(2)
			var res := b8_cut_lines(sc)
			if not res[2].is_empty() or res[1].is_empty(): tut_bad.append([vt, st, res[1], res[2]])
		var box: Rect2 = p.box.get_global_rect()
		var lo: float = fm.nav_rail.get_global_rect().end.x
		var hi: float = fm.inspector.get_global_rect().position.x
		var fits: bool = box.size.x <= hi - lo
		var clear: bool = box.position.x >= lo - 0.5 and box.end.x <= hi + 0.5
		ok("R9g14b8 B2b %s tutorial box inside the window; clear of the right column when it fits there (%s)" % [vt, fits], Rect2(Vector2.ZERO, Vector2(vp.size)).grow(0.5).encloses(box) and (clear or not fits), [box, lo, hi])
		r3_records.append({"r9g14b8": "B2b tutorial " + vt, "box": _g4_rect(p.box), "rail_right": lo, "inspector_left": hi, "fits": fits, "clear": clear, "margin": sc.get_meta("whole_lines", 0.0), "pad": sc.get_meta("whole_lines_pad", 0.0)})
		await unmount_fm()
	eq("R9g14b8 B2b tutorial review: no line cut at scroll 0 (bottom) or at the scroll end (top), 6 window / scale", tut_bad, [])


## tasks/UI-IMPL-R3-R9g14-CLAUDE-DEV-BATCH9-EXP04.md: EXP-04 (decisions/2026-11-08 §13: d2 / k / j; b2 / g2 / m unchanged) and
## the two batch-8 regressions (R1 FLOW-CANCEL-REPAIR 1280@150 维修进度 hidden, R2 FIRSTRUN tutorial box over the map title).
func case_r9g14b9() -> void:
	begin("R9g14b9")
	var combos := [[Vector2i(1280, 720), 100], [Vector2i(1280, 720), 125], [Vector2i(1280, 720), 150],
		[Vector2i(1920, 1080), 100], [Vector2i(1920, 1080), 125], [Vector2i(1920, 1080), 150]]
	var ExpD = load("res://src/formal/ui/expansion_dialog.gd")
	# X5: Reasons.text (shared by formal_main / layout_dialog / this dialog) is unchanged.
	eq("R9g14b9 X5 Reasons.text COINS_SHORT unchanged (formal_main / layout_dialog callers see the same text)",
		[ReasonsB2.text(cat, {"code": "COINS_SHORT", "arg": 92}), ReasonsB2.join(cat, [{"code": "COINS_SHORT", "arg": 92}])], ["金币不足，还差 92 金币", "金币不足，还差 92 金币"])
	var amount := RegEx.new()
	amount.compile(load("res://src/formal/ui/money_label.gd").AMOUNT)
	for cfg in combos:
		var vt := "%dx%d@%d" % [cfg[0].x, cfg[0].y, cfg[1]]
		var i: int = [100, 125, 150].find(cfg[1])
		var cls := "1920" if cfg[0].x == 1920 else "1280"
		for pid in ["EXP-01", "EXP-02", "EXP-04"]:
			await mount_world("r9g14b9-%s-%d-%d" % [pid, cfg[0].x, cfg[1]], exp_world(pid), cfg[0], cfg[1])
			fm._open_expansion("F01-E1")
			await still_frames(2)
			var d = fm.dialog
			var tag := "R9g14b9 %s %s" % [pid, vt]
			# X2 (EXP-d2): the three secondary texts 14 / 16 / 18 at 1920, 12 / 14 / 16 at 1280; the body size unchanged.
			var small: int = ([14, 16, 18] if cls == "1920" else [12, 14, 16])[i]
			var body: int = ([16, 18, 20] if cls == "1920" else [14, 16, 18])[i]
			eq(tag + ": X2 Esc 返回 / caption / footnote size (EXP-d2) and body size", [d.esc_hint.get_theme_font_size("font_size"),
				d.caption.get_theme_font_size("font_size"), d.note.get_theme_font_size("font_size"), d.info.get_theme_font_size("font_size")], [small, small, small, body])
			eq(tag + ": X2 caption still two framed lines, footnote one line", [d.caption.get_line_count(), d.note.get_line_count()], [2, 1])
			ok(tag + ": X2 the texts fit (unclipped)", unclipped(d.esc_hint) and unclipped(d.caption) and unclipped(d.note), [d.caption.size, d.caption.get_combined_minimum_size(), d.note.size])
			# X6 (EXP-j): labels body colour #deeaed in the regular 400 face; values C_TEXT in the Medium 600 role.
			var caps: Array = []
			var vals: Array = []
			for k in d.rows:
				caps.append([d.rows[k][0].get_theme_color("font_color").to_html(false), d.rows[k][0].get_theme_font("font") == R3S.regular()])
				vals.append([d.rows[k][1].get_theme_color("font_color") == R3S.C_TEXT, d.rows[k][1].get_theme_font("font") == R3S.bold(null)])
			eq(tag + ": X6 table labels #deeaed, Regular 400", caps, [["deeaed", true], ["deeaed", true], ["deeaed", true], ["deeaed", true]])
			eq(tag + ": X6 table values C_TEXT, Medium", vals, [[true, true], [true, true], [true, true], [true, true]])
			# X5 (EXP-k): the red reason block draws 还差 [coin] 92 (text unchanged); EXP-01 has no amount; X1 the block stays.
			var cd := _coin_drawn(d.problems)
			if pid == "EXP-04":
				eq(tag + ": X1 / X5 reason block kept, text unchanged", [d.problems.visible, d.problems.text], [true, "无法购买：\n· 金币不足，还差 92 金币"])
				eq(tag + ": X5 drawn as coin icon + 92 (one icon, no word 金币 after the amount), plain text hidden", [cd["money_label"], cd["follow"], cd["plain_hidden"],
					amount.search_all(d.problems.call("_display_text")).size(), cd["drawn"].contains("92 金币"), cd["drawn"].contains("还差 ") and cd["drawn"].contains(" 92")],
					[true, true, true, 1, false, true])
				eq(tag + ": X5 reason colour kept #ff8a7a, regular body face", [d.problems.get("_skin_color").to_html(false), _regular_body(d.problems)], ["ff8a7a", true])
				eq(tag + ": X4 status line unchanged (body + 2, Medium)", [d.status_line.text, d.status_line.get_theme_font_size("font_size"), d.status_line.get_theme_font("font") == R3S.bold(null)],
					["金币不足，暂不能购买", body + 2, true])
				eq(tag + ": X3 modal size = R9d4 §5 value (EXP_SIZES, not content height)", [d.box.size.x, d.box.size.y], [float(ExpD.EXP_SIZES[cls][cfg[1]][2]), float(ExpD.EXP_SIZES[cls][cfg[1]][3])])
				r3_records.append({"r9g14b9": "EXP-04 " + vt, "problems": cd, "small_fs": small, "caps": caps, "box": _g4_rect(d.box), "problems_rect": _g4_rect(d.problems)})
			elif pid == "EXP-01":
				eq(tag + ": X5 tech-only reason drawn as its text (no amount, no icon)", [d.problems.visible, amount.search_all(d.problems.call("_display_text")).size()], [true, 0])
			await unmount_fm()
	_release_holder()
	# R1: FLOW-CANCEL-REPAIR right column, day / night × 6: the 维修进度 line whole on screen and no line cut.
	var r1_bad: Array = []
	for cfg in combos:
		for th in ["day", "night"]:
			await stage_page("FLOW-CANCEL-REPAIR", cfg[0], cfg[1], th)
			await still_frames(3)
			var vt := "%dx%d@%d %s" % [cfg[0].x, cfg[0].y, cfg[1], th]
			var prog := b9_progress_line(null)
			var cut: Array = []
			for sc in fm.panel.find_children("*", "ScrollContainer", true, false):
				if sc.has_meta("whole_lines") and sc.is_visible_in_tree():
					cut.append_array(b8_cut_lines(sc)[2])
			if not prog.get("inside", false) or not cut.is_empty(): r1_bad.append([vt, prog, cut])
			r3_records.append({"r9g14b9": "R1 FLOW-CANCEL-REPAIR " + vt, "progress": prog, "cut": cut})
			await unmount_fm()
			_release_holder()
	eq("R9g14b9 R1 FLOW-CANCEL-REPAIR: 维修进度 line whole on screen, no cut line, 6 window / scale × day / night", r1_bad, [])
	# R1 control: the line box (b8 unit) of 维修进度 1280@150 runs past the clip edge, its glyph band does not.
	await stage_page("FLOW-CANCEL-REPAIR", Vector2i(1280, 720), 150, "day")
	await still_frames(3)
	var p150 := b9_progress_line(null)
	var lh: float = 0.0
	for l in fm.panel.find_children("*", "Label", true, false):
		if l.is_visible_in_tree() and l.text.begins_with("维修进度"): lh = l.get_line_height()
	ok("R9g14b9 R1 1280@150: ink band shorter than the line box (the b8 unit) and inside the visible rect", p150.get("inside", false) and p150["ink"][1] - p150["ink"][0] < lh, [p150, lh])
	await unmount_fm()
	_release_holder()
	# R2: the tutorial box over the map (FIRSTRUN-tutorial), 6 window / scale: tool row whole or covered; box in the window,
	# clear of the right column where it fits between the rail and the column (B2b kept).
	var r2_bad: Array = []
	for cfg in combos:
		var vt := "%dx%d@%d" % [cfg[0].x, cfg[0].y, cfg[1]]
		await mount_world("r9g14b9-r2-%d-%d" % [cfg[0].x, cfg[1]], demo_world(), cfg[0], cfg[1])
		await ticks(2)
		fm._open_tutorial()
		await still_frames(3)
		var tb := b9_tool_row_bad()
		var box: Rect2 = fm.tutorial_panel.box.get_global_rect()
		var lo: float = fm.nav_rail.get_global_rect().end.x
		var hi: float = fm.inspector.get_global_rect().position.x
		var clear: bool = box.size.x > hi - lo or (box.position.x >= lo - 0.5 and box.end.x <= hi + 0.5)
		if not tb[0].is_empty() or not Rect2(Vector2.ZERO, fm.get_viewport_rect().size).grow(0.5).encloses(box) or not clear:
			r2_bad.append([vt, tb[0], box, lo, hi])
		r3_records.append({"r9g14b9": "R2 tutorial " + vt, "box": _g4_rect(fm.tutorial_panel.box), "tool_row": b9_tool_row_cover(), "known": tb[1]})
		await unmount_fm()
		_release_holder()
	eq("R9g14b9 R2 tutorial box: map title / tool row wholly visible or covered (1280@125 title known, D8 §6-3), in the window, clear of the right column where it fits", r2_bad, [])


## R9g14b10 (batch-12 a–e as decided in decisions/…-offscreen-render.md §16; task UI-IMPL-R3-R9g14-CLAUDE-DEV-BATCH10-
## DESIGN): A1 difference list on the LAY line box without the title sentence; B1 card head / arrow / open card bottom;
## C1 tutorial box in the map column at 1280@125 / 150; D2 H02 copy at the five W3 widths; E2 pure formatter remains independent of measured consumer layout.
func case_r9g14b10() -> void:
	begin("R9g14b10")
	var combos := [[Vector2i(1280, 720), 100], [Vector2i(1280, 720), 125], [Vector2i(1280, 720), 150],
		[Vector2i(1920, 1080), 100], [Vector2i(1920, 1080), 125], [Vector2i(1920, 1080), 150]]
	# A1: LAY-04 / LAY-01 difference list, 6 window / scale: no title sentence in the list, rows on the LAY line box
	# (24 / 26 / 28), no line cut by the visible edge; 1280@150 shows exactly 2 whole lines.
	var a1_bad: Array = []
	for pid in ["LAY-04", "LAY-01"]:
		for cfg in combos:
			await stage_page(pid, cfg[0], cfg[1], "day")
			await still_frames(3)
			var vt := "%s %dx%d@%d" % [pid, cfg[0].x, cfg[0].y, cfg[1]]
			var sc: ScrollContainer = null
			for s in fm.layout_dlg.find_children("*", "ScrollContainer", true, false):
				if s.has_meta("whole_lines") and str(s.get_parent().name) == "差额":
					sc = s
			if sc == null or not sc.is_visible_in_tree():
				a1_bad.append([vt, "no 差额 list on screen"])
				await unmount_fm()
				_release_holder()
				continue
			var res := b8_cut_lines(sc)
			var r: Rect2 = res[0]
			var titled := false
			var whole := 0
			var steps: Array = []
			for l in sc.get_child(0).find_children("*", "Label", true, false):
				if l.is_visible_in_tree() and R3S.plain(l.text).begins_with("差额表"):
					titled = true
				if l.is_visible_in_tree() and l.text != "":
					steps.append(l.get_line_height() + l.get_theme_constant("line_spacing"))
					for b in R3S.label_line_boxes(l):
						if b[0] >= r.position.y - 0.5 and b[1] <= r.end.y + 0.5:
							whole += 1
			var box := 28 if cfg[1] == 150 else (26 if cfg[1] == 125 else 24)
			var want_lines := 2 if cfg[0].x == 1280 and cfg[1] == 150 else -1
			if titled or not res[2].is_empty() or steps.any(func(s): return absf(s - box) > 0.5) or whole < 2 or (want_lines > 0 and whole != want_lines):
				a1_bad.append([vt, titled, res[2], steps, whole])
			r3_records.append({"r9g14b10": "A1 " + vt, "visible": [r.position.y, r.end.y], "whole_lines": whole, "steps": steps, "cut": res[2]})
			await unmount_fm()
			_release_holder()
	eq("R9g14b10 A1 difference list: no 差额表 title sentence, LAY line box 24/26/28, no cut line, ≥ 2 whole lines (1280@150 exactly 2), LAY-04 / LAY-01 × 6", a1_bad, [])
	# B1: FLOW-CANCEL-REPAIR right column day / night × 6 (and the layout draft lists above): card head whole or card
	# hidden, the ↓ arrow only with its row, a cut card open at its last unit.
	var b1_bad: Array = []
	var b1_seen := {}
	for cfg in combos:
		for th in ["day", "night"]:
			await stage_page("FLOW-CANCEL-REPAIR", cfg[0], cfg[1], th)
			await still_frames(3)
			var vt := "%dx%d@%d %s" % [cfg[0].x, cfg[0].y, cfg[1], th]
			for sc in fm.find_children("*", "ScrollContainer", true, false):
				if sc.has_meta("whole_lines") and sc.is_visible_in_tree():
					var cb := b10_card_bad(sc)
					if not cb[0].is_empty(): b1_bad.append([vt, cb[0]])
					for rec in cb[1]:
						if rec["card"] == "SupplyPath": b1_seen[vt] = rec
			await unmount_fm()
			_release_holder()
	eq("R9g14b10 B1 FLOW-CANCEL-REPAIR 6 × day / night: card head whole or card hidden, arrow with its row, cut card open", b1_bad, [])
	# The three listed variants behave as probed: 1280@100 / 125 the 供电路径 card wholly hidden (no peeking top edge),
	# 1920@150 its first row shown and the card open at that row's bottom (second row and ↓ arrow hidden).
	var sp := func(k): return b1_seen.get(k, {})
	eq("R9g14b10 B1 1280@100 / 125 供电路径 card off screen, 1920@150 cut at its first row", [sp.call("1280x720@100 day").get("on", true), sp.call("1280x720@125 day").get("on", true),
		sp.call("1920x1080@150 day").get("on", false), sp.call("1920x1080@150 day").has("last_unit_bottom")], [false, false, true, true])
	r3_records.append({"r9g14b10": "B1 SupplyPath", "seen": b1_seen})
	# B1 rule 3 control: the second node row's unit starts at the first row's bottom (the ↓ arrow slot belongs to it).
	await stage_page("FLOW-CANCEL-REPAIR", Vector2i(1920, 1080), 150, "day")
	await still_frames(3)
	var spn = fm.find_children("SupplyPath", "", true, false)
	var su: Array = spn[0].whole_line_units() if not spn.is_empty() else []
	ok("R9g14b10 B1 SupplyPath unit = first row bottom .. second row bottom", su.size() == 1 and absf(su[0][0] - spn[0].nodes[0].get_global_rect().end.y) < 0.5 \
		and absf(su[0][1] - spn[0].nodes[3].get_global_rect().end.y) < 0.5, su)
	await unmount_fm()
	_release_holder()
	# C1: the tutorial box, 6 window / scale: 1280@125 / 150 inside the map-column free area (rail +8 … right column −8,
	# tool row +8 … status bar −8), so clear of the right column / tool row / top bar / status bar, no cut line in its
	# body; 1280@100 and 1920 keep the batch-9 box.
	var c1_bad: Array = []
	var b9_box := {"1280@100": [77.0, 114.0, 937.0, 674.0], "1920@100": [530.0, 260.0, 1390.0, 820.0], "1920@125": [476.0, 225.0, 1443.5, 855.0], "1920@150": [227.0, 172.0, 1355.8, 907.0]}
	for cfg in combos:
		var vt := "%d@%d" % [cfg[0].x, cfg[1]]
		await mount_world("r9g14b10-c1-%d-%d" % [cfg[0].x, cfg[1]], demo_world(), cfg[0], cfg[1])
		await ticks(2)
		fm._open_tutorial()
		await still_frames(3)
		var tp = fm.tutorial_panel
		var box: Rect2 = tp.box.get_global_rect()
		var cut: Array = b8_cut_lines(tp.scroll)[2]
		var bx := [snappedf(box.position.x, 0.1), snappedf(box.position.y, 0.1), snappedf(box.end.x, 0.1), snappedf(box.end.y, 0.1)]
		if cfg[0].x == 1280 and cfg[1] > 100:
			var area: Rect2 = tp.c1_area()
			var rc: Rect2 = fm.inspector.get_global_rect()
			var tools: Rect2 = fm.map_tools.get_global_rect()
			var status: Rect2 = fm.get_node("Root/StatusBar").get_global_rect()
			var over := [box.intersects(rc), box.intersects(tools), box.position.y < tools.position.y, box.intersects(status)]
			if not tp.c1_placed or not area.grow(0.5).encloses(box) or over.has(true) or not cut.is_empty():
				c1_bad.append([vt, tp.c1_placed, bx, area, over, cut])
		elif b9_box.has(vt):
			var want: Array = b9_box[vt]
			if tp.c1_placed or range(4).any(func(i): return absf(bx[i] - want[i]) > 0.6) or not cut.is_empty():
				c1_bad.append([vt, tp.c1_placed, bx, want, cut])
		r3_records.append({"r9g14b10": "C1 tutorial " + vt, "box": bx, "c1": tp.c1_placed, "cut": cut})
		await unmount_fm()
		_release_holder()
	eq("R9g14b10 C1 tutorial box: 1280@125/150 in the map-column free area (no right column / tool row / top bar / status bar), no cut line; 1280@100 / 1920 batch-9 box", c1_bad, [])
	# D2: H02 copy and its five W3 widths (§12.2 four rules + no one-character last line).
	var HP = load("res://src/formal/ui/help_panel.gd")
	ok("R9g14b10 D2 H02 列依次是 A–Z、AA–AJ (and not the old 列是 A–Z 和 AA–AJ)", HP.BODY_COPY["H02"].contains("列依次是 A–Z、AA–AJ") and not HP.BODY_COPY["H02"].contains("A–Z 和 AA–AJ"))
	var d2: Array = []
	var d2_rec: Array = []
	for c in B7_COMBOS:
		var pr := _b7_break_problems(R3S.cjk(HP.BODY_COPY["H02"]), R3S.regular(), c[1], c[0], true, true)
		d2_rec.append([c, pr])
		if not pr.is_empty(): d2.append([c, pr])
	r3_records.append({"r9g14b10": "D2 H02 five widths", "problems": d2_rec})
	eq("R9g14b10 D2 H02 at the five W3 widths: no ≥ 2 em tail, no line-start mark, no number / Latin split, no one-character last line", d2, [])
	# E2: global blind joining remains absent from the pure formatter. The local CjkLayout consumer
	# now protects paragraph tails only with bounded real-font measurements (acceptance checkpoint 5).
	eq("R9g14b10 E2 pure formatter leaves tails for the measured consumer", [R3S.cjk("科研不会让你少赚。"), R3S.cjk("向上取整。")], ["科研不会让你少赚。", "向上取整。"])
