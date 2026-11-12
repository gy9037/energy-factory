extends "res://tests/formal/ft05_s1_session_runner.gd"
## FT05-IR-02 S1 (#116-3) UI of the tick job (P-3) and of held commands (P-2 b): the formal main scene,
## headless, on the real Session and real save dirs under --scratch, fake wall / monotonic clocks,
## budget_us = 0 (one Tick.step per frame inside a job). Texts only (no renderer captures); every text
## shown is written to records for the copy review.
## U1 P-3: while an ONLINE tick job runs, the top bar reads 正在评估恢复 with the probe / forecast progress
##    of tick_job() and that operations will queue, the layout view's status bar shows the same; back to
##    已保存 when the job has ended.
## U2 held handlers: priority / build / move / pause generation during the job get
##    已排队（第 N 号）：<what>, the move keeps that notice (h_rejected skips QUEUED), memory is unchanged;
##    after the job the top bar counts what is left, one runs per frame and its notice is the handler's own
##    text for the result the model gives on the world at its turn, marked （排队第 N 号）.
## U3 QUEUE_FULL: the 17th is refused at once with the handler's failure text; the 16 then run in order.
## U4 a layout apply confirmed during the job is held: the view keeps it (not cancellable, draft locked,
##    apply disabled, close keeps it), then applies with the receipt in the view and in the notice; the
##    same with the view closed while it waits.
## U5 a recovery trigger during the job refuses the held command and the held apply (RECOVERING): both
##    notices say so, the apply's nonce leaves I, the view shows the refusal and unlocks after catch-up.
const RS = preload("res://src/formal/ui/reasons.gd")
const GB = preload("res://src/formal/ui/grid_basis.gd")
const TAIL := "。正在评估恢复，结束后按顺序重新检查并执行，结果会显示在这里"

var m
var sv: SubViewport
var ss  # m.session


func mount_main(w: Dictionary, name_: String) -> void:
	var dir := scratch.path_join(name_)
	DirAccess.make_dir_recursive_absolute(dir)
	var st = Store.new(cat, dir)
	st.open()
	ok("legal fixture " + name_, World.validate(cat, w).is_empty(), World.validate(cat, w))
	ok("commit fixture " + name_, st.commit(w)["ok"])
	st.close()
	wall = w["wall_consumed_ms"]
	mono = 1000000
	sv = SubViewport.new()
	sv.size = Vector2i(1280, 720)
	root.add_child(sv)
	m = Main.new()
	m.autostart = false
	sv.add_child(m)
	m.set_process(false)
	m.session_hook = func(ns):
		ns.wall_clock = func(): return wall
		ns.mono_clock = func(): return mono
		ns.budget_us = 0
	m.boot(PackedStringArray(["--verification-dir=" + dir, "--theme=day"]))
	ss = m.session
	m._process(0)


func unmount_main() -> void:
	root.remove_child(sv)
	sv.free()
	sv = null
	m = null


## A zero-time frame of the main scene (the job advances, held commands run; no tick becomes due).
func zf() -> void:
	m._process(0)


## One online second: the next tick becomes due and starts as a job.
func sf() -> void:
	wall += 1000
	mono += 1000000
	m._process(0)


func ui_finish_job(cap := 200000) -> int:
	var n := 0
	while not ss.tick_job().is_empty() and n < cap:
		zf()
		n += 1
	return n


func saved_text() -> String:
	return "已保存"  # UI-IMPL-R3 S1b: generation / verification dir moved to the tooltip (was "已保存 · 第 N 代（验证目录）")


## The P-3 text for job j, written out here from the ruling (not via the scene's helper).
func p3(j: Dictionary) -> String:
	match j["phase"]:
		"probe":
			return "正在评估恢复：试修候选 %d / %d，已推演 %d / 6 秒" % [j["probe"] + 1, j["probes"], j["probe_tick"]]
		"forecast":
			return "正在评估恢复：预测售电，已推演 %d / %d 秒" % [j["forecast_tick"], j["window"]]
	return "正在评估恢复"


func queued_notice(id: int, what: String) -> String:
	return "已排队（第 %d 号）：%s%s" % [id, what, TAIL]


func pr_name(to: String) -> String:
	return "科研" if to == "research" else "售电"


## The handler's text for the result the model gives on w (the world at the command's turn).
func expect(w: Dictionary, p: Array) -> String:
	var a: Array = p[2]
	match p[1]:
		"priority":
			var r: Dictionary = Commands.set_priority(w, "F01", a[0])
			var nm := pr_name(a[0])
			return ("已改为%s优先" % nm) if r["ok"] else ("未改为%s优先：%s" % [nm, RS.join(cat, r["reasons"])])
		"build":
			var c: Vector2i = a[1]
			var r: Dictionary = Commands.build(cat, w, "F01", a[0], c.x, c.y, 0)
			if r["ok"]:
				return "已建造%s（%s，朝向 ↑），花费 %d 金币" % [cat.kinds[a[0]]["name"], GB.coord(c.x, c.y), cat.kinds[a[0]]["purchase_C"]]  # UI-IMPL-R3 S2 ledger #23
			return "未建造 %s：%s" % [a[0], RS.join(cat, r["reasons"])]
		"move":
			var d: Dictionary = a[0]
			var c: Vector2i = a[1]
			var r: Dictionary = Commands.move(cat, w, d["id"], d["x"], d["y"], d["rot"], c.x, c.y, a[2])
			if r["ok"]:
				return "已移动 #%d %s 到 %s r%d" % [d["id"], d["kind"], GB.coord(c.x, c.y), a[2]]
			return "未移动，设备留在原位：" + RS.join(cat, r["reasons"])
		"gen_on":
			var r: Dictionary = Commands.set_gen_on(cat, w, a[0], a[1])
			var what: String = "恢复发电" if a[1] else "暂停发电"
			return ("#%d 已%s" % [a[0], what]) if r["ok"] else ("#%d 未%s：%s" % [a[0], what, RS.join(cat, r["reasons"])])
	return "?"


func free_cell(kind: String) -> Vector2i:
	var f: Dictionary = cat.fields["F01"]
	for y in f["h"]:
		for x in f["w"]:
			if Commands.placement_reasons(cat, ss.world, "F01", kind, x, y, 0).is_empty():
				return Vector2i(x, y)
	return Vector2i(-1, -1)


func dev_of(kind: String) -> Dictionary:
	for d in ss.world["devices"]:
		if d["kind"] == kind:
			return d.duplicate(true)
	return {}


## Opens the layout view with a draft that sells device id, and confirms its summary.
func confirm_sale(id: int) -> void:
	m.layout_btn.pressed.emit()
	var d = m.layout_dlg
	d.items = Layout.normalize_intent(cat, "F01", sell_plan(ss.world, id))["items"]
	d.dirty = true
	d._rebuild()
	d.apply_btn.pressed.emit()
	ok("confirmation open for selling #%d" % id, d.ask.visible, d.apply_msg.text)
	d.ask.ok_btn.pressed.emit()


func receipt_of(n: String) -> Dictionary:
	for e in ss.world["layout_txn_log"]:
		if e["nonce"] == n:
			return e
	return {}


# ---------------------------------------------------------------- U1


func u1_progress() -> void:
	records["U1"] = {}
	mount_main(v5_solar(), "u1")
	eq("U1 boot: ONLINE, no job, saved", [ss.state, ss.tick_job(), m.top_save.text], ["ready", {}, saved_text()])
	sf()
	ok("U1 the tick runs as a job across frames", not ss.tick_job().is_empty())
	m.layout_btn.pressed.emit()
	var d = m.layout_dlg
	ok("U1 layout view opens during the job", d.visible)
	var bad: Array = []
	var seen: Array = []
	var phases := {}
	var frames := 0
	while not ss.tick_job().is_empty() and frames < 200000:
		var j: Dictionary = ss.tick_job()
		phases[j["phase"]] = phases.get(j["phase"], 0) + 1
		# UI-IMPL-R3 S1b: the verification-dir tag moved from the bar text to its tooltip.
		var want := "%s · 操作将排队" % p3(j)
		if m.top_save.text != want or not m.top_save.tooltip_text.contains(m._root_tag()):
			bad.append(["top", frames, m.top_save.text, want, m.top_save.tooltip_text])
		elif not d.status_label.text.contains("（%s）" % want):
			bad.append(["view", frames, d.status_label.text])
		if seen.size() < 4 or phases[j["phase"]] == 1:
			seen.append(m.top_save.text)
		zf()
		frames += 1
	eq("U1 every job frame: top bar and view status = P-3 progress + 操作将排队", bad, [])
	ok("U1 the job yielded in probe or forecast", phases.has("probe") or phases.has("forecast"), phases)
	eq("U1 job ended: back to saved", [m.top_save.text, d.status_label.text.contains("（%s）" % saved_text())], [saved_text(), true])
	d.close_view()
	records["U1"] = {"frames": frames, "phases": phases, "texts": seen, "after": m.top_save.text}


# ---------------------------------------------------------------- U2


func u2_handlers() -> void:
	sf()
	ok("U2 job running", not ss.tick_job().is_empty())
	var h0 := hash_(ss.world)
	var plan: Array = []
	var notices: Array = []
	var to := other_priority(ss.world)
	var id0: int = ss._queue_id
	m._on_priority()
	plan.append([id0 + 1, "priority", [to]])
	eq("U2 priority: queued notice", m.notice, queued_notice(id0 + 1, "改为%s优先" % pr_name(to)))
	notices.append(m.notice)
	var c := free_cell("C1")
	ok("U2 a free C1 cell", c.x >= 0)
	m.h_build("C1", c, 0)
	plan.append([id0 + 2, "build", ["C1", c]])
	eq("U2 build: queued notice", m.notice, queued_notice(id0 + 2, "建造 C1 于 %s r0" % GB.coord(c.x, c.y)))
	notices.append(m.notice)
	var dv := dev_of("C1")
	var r: Dictionary = m.h_move(dv, Vector2i(dv["x"], dv["y"]), (dv["rot"] + 1) % 4)
	if not r["ok"]:
		m.h_rejected(r["reasons"])  # what MapInput does with a refusal
	plan.append([id0 + 3, "move", [dv, Vector2i(dv["x"], dv["y"]), (dv["rot"] + 1) % 4]])
	eq("U2 move: QUEUED, the notice kept after h_rejected", [r.get("queued"), m.notice],
		[id0 + 3, queued_notice(id0 + 3, "移动 #%d %s 到 %s r%d" % [dv["id"], dv["kind"], GB.coord(dv["x"], dv["y"]), (dv["rot"] + 1) % 4])])
	notices.append(m.notice)
	var g := dev_of("G2")
	m.h_select(g["id"])
	m._on_gen_toggle()
	plan.append([id0 + 4, "gen_on", [g["id"], false]])
	eq("U2 pause generation: queued notice", m.notice, queued_notice(id0 + 4, "#%d 暂停发电" % g["id"]))
	notices.append(m.notice)
	eq("U2 nothing ran: memory unchanged, 4 held", [hash_(ss.world), ss.queued(), m._held.size()], [h0, 4, 4])
	ok("U2 top bar counts the held commands", m.top_save.text.ends_with("· 操作将排队（已排队 4 个）"), m.top_save.text)
	ui_finish_job()
	eq("U2 job ended: top bar shows what is left", m.top_save.text, saved_text() + " · 正在执行排队的操作（剩 4 个）")
	notices.append(m.top_save.text)
	var got: Array = []
	var want: Array = []
	for p in plan:
		want.append("（排队第 %d 号）%s" % [p[0], expect(ss.world, p)])
		zf()
		got.append(m.notice)
	eq("U2 one per frame, each the handler's text for the model result at its turn", got, want)
	notices.append_array(got)
	eq("U2 drained: nothing held, top bar saved", [ss.queued(), m._held.size(), m.top_save.text], [0, 0, saved_text()])
	records["U2"] = notices
	# Back to the fixture's operation (sale, G2 on) so the next ticks still yield in the forecast.
	if World.field_rec(ss.world, "F01")["priority"] != "sale":
		ss.submit("priority", ["F01", "sale"])
	ss.submit("gen_on", [g["id"], true])


# ---------------------------------------------------------------- U3


func u3_full() -> void:
	sf()
	ok("U3 job running", not ss.tick_job().is_empty())
	var to := other_priority(ss.world)
	var id0: int = ss._queue_id
	for i in 16:
		m._on_priority()
	eq("U3 16 held", [ss.queued(), m.notice], [16, queued_notice(id0 + 16, "改为%s优先" % pr_name(to))])
	m._on_priority()
	var full: String = m.notice
	eq("U3 17th: refused at once with the handler's text", full, "未改为%s优先：排队的操作已满，请等评估结束后再试" % pr_name(to))
	eq("U3 still 16 held", [ss.queued(), m._held.size()], [16, 16])
	ui_finish_job()
	var got: Array = []
	var want: Array = []
	for i in 16:
		want.append("（排队第 %d 号）%s" % [id0 + 1 + i, expect(ss.world, [0, "priority", [to]])])
		zf()
		got.append(m.notice)
	eq("U3 the 16 run in order with their own texts", got, want)
	eq("U3 drained", [ss.queued(), m._held.size()], [0, 0])
	records["U3"] = {"full": full, "first": got[0], "last": got[15]}
	if World.field_rec(ss.world, "F01")["priority"] != "sale":
		ss.submit("priority", ["F01", "sale"])


# ---------------------------------------------------------------- U4


func u4_layout() -> void:
	records["U4"] = []
	for shut in [false, true]:
		var tag := "U4 view closed" if shut else "U4 view open"
		sf()
		ok(tag + ": job running", not ss.tick_job().is_empty())
		var d = m.layout_dlg
		var id0: int = ss._queue_id
		confirm_sale(8 if not shut else 7)
		var qa: Dictionary = d.queued_apply
		ok(tag + ": apply held", not qa.is_empty() and qa["id"] == id0 + 1, qa)
		if qa.is_empty():
			return
		var n: String = qa["nonce"]
		var held_msg: String = d.apply_msg.text
		eq(tag + ": view says confirmed and queued, cannot cancel", held_msg,
			"已确认并排队（第 %d 号）：正在评估恢复，结束后在最新的游戏状态上重新检查并执行；这次确认不能取消，结果会显示在这里" % (id0 + 1))
		eq(tag + ": draft locked, apply disabled, close keeps it", [d.can_edit(), d.apply_btn.disabled, d.close_btn.text],
			[false, true, "关闭视图（已排队的交易仍会执行）"])
		ok(tag + ": status bar names the queue number", d.status_label.text.contains("已确认的布局交易排队第 %d 号，评估结束后执行；草稿暂不能修改" % (id0 + 1)), d.status_label.text)
		var view_status: String = d.status_label.text
		eq(tag + ": the Session keeps the nonce (drop refused QUEUED)", [ss.layout_drop_nonce(n)["reasons"], ss.layout_issued.has(n)],
			[[rr("QUEUED", id0 + 1)], true])
		if shut:
			d.close_view()
			eq(tag + ": closing kept the held apply", [d.visible, ss.layout_issued.has(n), ss.queued(), d.queued_apply.get("id")],
				[false, true, 1, id0 + 1])
		ui_finish_job()
		var at_turn: Dictionary = Layout.apply(cat, eco, ss.world, ss.layout_issued[n]["intent"], n, qa["qk"])
		ok(tag + ": the sale is valid on the world at its turn", at_turn["ok"], at_turn["reasons"])
		zf()
		var e := receipt_of(n)
		ok(tag + ": applied, in L", not e.is_empty())
		if e.is_empty():
			return
		eq(tag + ": main notice = receipt", m.notice, "（排队第 %d 号）布局已应用到游戏并保存：%s" % [id0 + 1, d._receipt_text(e)])
		eq(tag + ": view released", [d.queued_apply, ss.layout_issued.has(n)], [{}, false])
		if not shut:
			eq(tag + ": view shows the applied receipt, draft = new layout", [d.apply_msg.text, d.result_lines, d.can_edit(), d.dirty],
				["已应用到游戏并保存（第 %d 代）；回执见差额表上方" % ss.last_saved_seq, PackedStringArray([d._receipt_text(e)]), true, false])
			d.close_view()
		else:
			m.layout_btn.pressed.emit()
			eq(tag + ": reopened clean and editable", [d.apply_msg.text, d.can_edit()], ["", true])
			d.close_view()
		records["U4"].append({"case": tag, "held": held_msg, "status": view_status, "notice": m.notice})


# ---------------------------------------------------------------- U5


func u5_refused() -> void:
	# A fresh scene: U4 sold the research and customer devices, so ticks no longer forecast sales.
	unmount_main()
	mount_main(v5_solar(), "u5")
	sf()
	ok("U5 job running", not ss.tick_job().is_empty())
	var to := other_priority(ss.world)
	var id0: int = ss._queue_id
	m._on_priority()
	confirm_sale(6)
	var d = m.layout_dlg
	var n: String = d.queued_apply.get("nonce", "")
	eq("U5 two held", [ss.queued(), d.queued_apply.get("id")], [2, id0 + 2])
	ss.resume_hint = true
	zf()
	var refusal := RS.text(cat, rr("RECOVERING"))
	eq("U5 both refused RECOVERING, one notice", m.notice,
		"（排队第 %d 号）未改为%s优先：%s；（排队第 %d 号）布局未应用：%s" % [id0 + 1, pr_name(to), refusal, id0 + 2, refusal])
	eq("U5 the nonce left I, the view released and shows the refusal",
		[ss.state, ss.layout_issued.has(n), d.queued_apply, d.apply_msg.text, m._held.size()],
		["recovering", false, {}, "未执行：" + refusal, 0])
	var notice: String = m.notice
	var frames := 0
	while ss.state == "recovering" and frames < 200000:
		zf()
		frames += 1
	eq("U5 after catch-up: ONLINE, view editable", [ss.state, d.can_edit()], ["ready", true])
	d.close_view()
	records["U5"] = {"notice": notice, "view": "未执行：" + refusal}


func run() -> void:
	cat = Catalog.load_dir()["catalog"]
	eco = Econ.load_dir()["eco"]
	DirAccess.make_dir_recursive_absolute(scratch)
	var t0 := Time.get_ticks_usec()
	for part in [["U1", u1_progress], ["U2", u2_handlers], ["U3", u3_full], ["U4", u4_layout], ["U5", u5_refused]]:
		var t1 := Time.get_ticks_usec()
		part[1].call()
		measures[part[0] + "_us"] = Time.get_ticks_usec() - t1
	unmount_main()
	measures["run_us"] = Time.get_ticks_usec() - t0
	var fails := results.filter(func(r): return not r["ok"]).size()
	var f := FileAccess.open(out, FileAccess.WRITE)
	f.store_string(JSON.stringify({"runner": "ft05_s1_ui_runner.gd", "args": OS.get_cmdline_user_args(),
		"engine": Engine.get_version_info(), "pid": OS.get_process_id(), "checks": results.size(), "failures": fails,
		"measurements": measures, "records": records, "results": results}, "  "))
	f.close()
	print("S1 UI checks=%d failures=%d" % [results.size(), fails])
	quit(0 if fails == 0 else 1)
