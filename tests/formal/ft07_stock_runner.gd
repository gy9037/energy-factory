extends "res://tests/formal/ft07_ui_runner.gd"
## B1 / FT07-R03. Reuse the real Session/SubViewport harness, not its legacy test phases.
## Constructed quantity/funding boundary updates are published as fresh dictionaries; a separate
## natural online tick proves normal operating refresh. No native/OS input is sent.
const Cmd = preload("res://src/formal/model/commands.gd")
const LONG_STOCK := 9223372036854775807
const S1_NAME := "储能电池柜"  # R9g (R9d4 §7): player name of kind S1 in the storage sell line
var sids: Array = []
var screenshots: Array = []
var fit_only := false


func _initialize() -> void:
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	fit_only = "--fit-only" in OS.get_cmdline_user_args()
	super._initialize()


func _main(out: String) -> void:
	var t0 := Time.get_ticks_msec()
	var lr: Dictionary = Catalog.load_dir()
	if not ok("catalog loads", lr["ok"], lr["error"]):
		_finish(out, t0)
		return
	cat = lr["catalog"]
	if not ok("absolute scratch directory", scratch.is_absolute_path(), scratch):
		_finish(out, t0)
		return
	DirAccess.make_dir_recursive_absolute(scratch)
	wall_ms = WorldStore._now_ms()
	if not fit_only:
		await zero_and_reconfirm()
		await nonzero_operating_and_discard()
		await changed_to_zero()
		await current_funding()
	await stock_fit()
	await unmount()
	eq("every requested phase completed", done, ["fit100", "fit125"] if fit_only else ["zero", "operating", "to-zero", "funding", "fit100", "fit125"])
	_finish(out, t0)


func _finish(out: String, t0: int) -> void:
	var failed: Array = results.filter(func(r): return not r["ok"])
	var record := {"runner": "tests/formal/ft07_stock_runner.gd", "checks": results.size(), "failures": failed.size(),
		"elapsed_ms": Time.get_ticks_msec() - t0, "results": results, "metrics": metrics, "screenshots": screenshots,
		"engine": Engine.get_version_info()["string"], "renderer": DisplayServer.get_name(), "fit_only": fit_only,
		"input": "UI signals and pinned Session clocks; rendered SubViewport captures, no native/OS input",
		"long_number_boundary": "INT64_MAX display-only constructed world; never persisted or simulated. Ordinary fixtures use real Commands.build and legal saves."}
	if out != "":
		var f := FileAccess.open(out, FileAccess.WRITE)
		f.store_string(JSON.stringify(record, " ", false))
		f.close()
	for r in failed:
		print("FAIL ", r["id"], " ", r["name"], " :: ", r["detail"])
	print("FT07_STOCK checks=%d failures=%d" % [results.size(), failed.size()])
	quit(0 if failed.is_empty() else 1)


func ok(name_: String, condition: bool, detail = "") -> bool:
	var passed := super.ok(name_, condition, detail)
	if not passed:
		print("CHECK_FAILED ", cur, " ", name_, " ", str(detail))
	if scratch != "" and DirAccess.dir_exists_absolute(scratch):
		var file := FileAccess.open(scratch.path_join("progress.json"), FileAccess.WRITE)
		file.store_string(JSON.stringify({"phase": cur, "results": results}, " ", false))
		file.close()
	return passed


func place(w: Dictionary, kind: String) -> Dictionary:
	for y in 16:
		for x in 16:
			var r: Dictionary = Cmd.build(cat, w, "F01", kind, x, y, 0)
			if r["ok"]:
				return r["world"]
	ok("fixture can place " + kind, false)
	return w


func stock_save(name_: String, amounts: Array) -> String:
	var dir := fresh("r03-" + name_)
	DirAccess.make_dir_recursive_absolute(dir)
	var w: Dictionary = MakeSave.build_world(cat, "layout", WorldStore._now_ms())
	w["researched"] = MakeSave.closure(cat, [cat.kinds["S1"]["unlock"]])
	w["coins_uC"] = "100000000000"
	for kind in ["G1", "G1", "G1", "S1", "S1"]:
		w = place(w, kind)
	sids = []
	for row in w["devices"]:
		if row["kind"] == "S1":
			row["stock_mE"] = amounts[sids.size()]
			sids.append(row["id"])
	eq("two real storage rows", sids.size(), 2)
	eq("fixture world validates", World.validate(cat, w), [])
	var store = WorldStore.new(cat, dir)
	store.open()
	ok("fixture saved in verification dir", store.commit(w)["ok"])
	store.close()
	wall_ms = w["wall_consumed_ms"]
	return dir


func open_sales(dir: String, pct := 100) -> void:
	await mount(dir, Vector2i(1280, 720), pct)
	ok("real Session ready", m.session.state == "ready", m.session.message)
	m.layout_btn.pressed.emit()
	var d = dlg()
	for i in range(d.items.size() - 1, -1, -1):
		if d.items[i]["kind"] == "S1":
			d.h_select(i + 1)
			d._remove_selected()
	await frames(3)
	eq("quote sells each real storage id", d.quote["lines"].filter(func(l): return l["op"] == "sell").map(func(l): return l["id"]), sids)
	ok("sale is applicable", not d.apply_btn.disabled, d.totals.text)


func qty(id: int) -> int:
	return World.device(m.session.world, id)["stock_mE"]


func stock_text(id: int, value: int, scope: String) -> String:
	return "出售储能 · 设备编号 %d · %s：库存 %d 千分之一电量（%s）" % [id, S1_NAME, value, scope]


func classes() -> Array:
	return dlg().quote["risks"].filter(func(r): return r["code"] == "STOCK_LOSS").map(func(r): return r["stock"])


## Test-only boundary publication, not a new product command or transaction path.
func publish(amounts: Array, coins = null) -> void:
	var w: Dictionary = m.session.world.duplicate(true)
	for i in sids.size():
		World.device(w, sids[i])["stock_mE"] = amounts[i]
	if coins != null:
		w["coins_uC"] = str(coins)
	m.session.world = w
	m.session.changed.emit()


func zero_and_reconfirm() -> void:
	cur = "zero"
	await open_sales(stock_save(cur, [0, 0]))
	var d = dlg()
	eq("zero risks unchanged", classes(), ["zero", "zero"])
	for id in sids:
		ok("zero exact quantity and unit #" + str(id), DisplayCopy.plain(d.diff.text).contains(stock_text(id, 0, "当前值")), d.diff.text)
	d.apply_btn.pressed.emit()
	var key: String = d._shown["quote_key"]
	ok("zero snapshot and execution-time semantics", d.ask.info.text.contains(stock_text(sids[0], 0, "本次报价快照"))
		and d.ask.info.text.contains("出售时丢弃执行时实际库存"), d.ask.info.text)
	publish([1, 0])
	eq("zero to nonzero changes the existing qk", d.quote["quote_key"] != key, true)
	ok("1 mE stays exact without rounding", d.ask.info.text.contains(stock_text(sids[0], 1, "当前值")), d.ask.info.text)
	var before := snap()
	d.ask.ok_btn.pressed.emit()
	eq("old zero confirmation cannot execute", [snap(), log_size(), m.session.layout_issued.size()], [before, 0, 0])
	ok("explicit reconfirm required", d.apply_msg.text.contains("重新确认"), d.apply_msg.text)
	done.append(cur)


func nonzero_operating_and_discard() -> void:
	cur = "operating"
	await open_sales(stock_save(cur, [1500, 2500]))
	var d = dlg()
	eq("nonzero risks unchanged", classes(), ["nonzero", "nonzero"])
	d.apply_btn.pressed.emit()
	var key: String = d._shown["quote_key"]
	var frozen: String = "\n".join(d._shown_lines)
	var shown := var_to_str(d._shown)
	var old_t: int = m.session.world["t"]
	await tick_once()
	ok("natural operating tick published while confirmation stays open", m.session.world["t"] == old_t + 1 and d.ask.visible)
	ok("natural tick changed positive storage", qty(sids[0]) > 0 and qty(sids[0]) != 1500, str([qty(sids[0]), qty(sids[1])]))
	metrics["operating_stock_after_tick"] = [qty(sids[0]), qty(sids[1])]
	eq("nonzero operating amount change does not change qk", [d.quote["quote_key"], var_to_str(d._shown)], [key, shown])
	ok("snapshot string remains frozen", "\n".join(d._shown_lines) == frozen and d.ask.info.text.begins_with(frozen), d.ask.info.text)
	for id in sids:
		ok("live preview and live confirmation use published quantity #" + str(id), DisplayCopy.plain(d.diff.text).contains(stock_text(id, qty(id), "当前值"))
			and d.ask.info.text.contains(stock_text(id, qty(id), "当前值")), d.ask.info.text)
	publish([3344, 5566])
	eq("another positive quantity change needs no reconfirm", d.quote["quote_key"], key)
	var coins_before := World.coins_uC(m.session.world)
	var refund: int = d.quote["refund_C"]
	metrics["discard_execution_stock_mE"] = [qty(sids[0]), qty(sids[1])]
	d.ask.ok_btn.pressed.emit()
	d.ask.ok_btn.pressed.emit()
	eq("one execution and same confirmed qk", [log_size(), m.session.world["layout_txn_log"][0]["quote_key"]], [1, key])
	for id in sids:
		ok("sold storage removed with execution-time stock #" + str(id), World.device(m.session.world, id).is_empty())
	eq("inventory discarded, not converted to additional money", World.coins_uC(m.session.world), coins_before + refund * 1000000)
	eq("receipt sells both ids once", m.session.world["layout_txn_log"][0]["result"]["sold"], sids)
	ok("saved transaction leaves Session ready", m.session.state == "ready", m.session.message)
	done.append(cur)


func changed_to_zero() -> void:
	cur = "to-zero"
	await open_sales(stock_save(cur, [1500, 2500]))
	var d = dlg()
	d.apply_btn.pressed.emit()
	var key: String = d._shown["quote_key"]
	var frozen: String = "\n".join(d._shown_lines)
	publish([0, 2500])
	eq("nonzero to zero changes qk and zero class only", [d.quote["quote_key"] != key, classes()], [true, ["zero", "nonzero"]])
	ok("old positive snapshot and current zero are labelled separately", d.ask.info.text.begins_with(frozen)
		and d.ask.info.text.contains(stock_text(sids[0], 1500, "本次报价快照")) and d.ask.info.text.contains(stock_text(sids[0], 0, "当前值")), d.ask.info.text)
	var before := snap()
	d.ask.ok_btn.pressed.emit()
	eq("old positive confirmation writes no transaction", [snap(), log_size(), m.session.layout_issued.size()], [before, 0, 0])
	ok("zero crossing requires explicit reconfirm", d.apply_msg.text.contains("重新确认"), d.apply_msg.text)
	d.apply_btn.pressed.emit()
	ok("new snapshot uses current zero and current key", d._shown["quote_key"] == d.quote["quote_key"] and d._shown["quote_key"] != key
		and d.ask.info.text.contains(stock_text(sids[0], 0, "本次报价快照")), d.ask.info.text)
	d.ask.ok_btn.pressed.emit()
	eq("new zero-class confirmation executes once", log_size(), 1)
	done.append(cur)


func current_funding() -> void:
	cur = "funding"
	await open_sales(stock_save(cur, [1500, 2500]))
	var d = dlg()
	# Add one real draft purchase at the first legal free cell.
	var placed := false
	for y in 16:
		for x in 16:
			if not placed and Cmd.build(cat, m.session.world, "F01", "G1", x, y, 0)["ok"] \
				and d._reasons(-1, {"kind": "G1", "x": x, "y": y, "rot": 0}).is_empty():
				d.h_build("G1", Vector2i(x, y), 0)
				placed = true
	ok("purchase draft has positive net cost", placed and d.quote["net_C"] > 0, d.totals.text)
	d.apply_btn.pressed.emit()
	if not ok("funding confirmation opened", d.ask.visible and d._shown.has("quote_key"),
		str({"block": d._apply_block(), "quote": d.quote, "message": d.apply_msg.text})):
		done.append(cur)
		return
	var key: String = d._shown["quote_key"]
	var frozen: String = "\n".join(d._shown_lines)
	publish([3344, 5566], 0)
	eq("funding and positive stock do not replace confirmed qk", d.quote["quote_key"], key)
	ok("balance snapshot remains frozen while current stock updates", d.ask.info.text.begins_with(frozen)
		and d.ask.info.text.contains(stock_text(sids[0], 3344, "当前值")), d.ask.info.text)
	d.ask.ok_btn.pressed.emit()
	ok("execution uses current funds and refuses COINS_SHORT", log_size() == 0 and not d.held.is_empty()
		and d.apply_msg.text.contains("金币不足") and not World.device(m.session.world, sids[0]).is_empty(), d.apply_msg.text)
	publish([4444, 6666], 100000000000)
	eq("income does not execute automatically", log_size(), 0)
	d.apply_btn.pressed.emit()
	ok("new display shows latest execution quantities", d.ask.info.text.contains(stock_text(sids[0], 4444, "当前值")), d.ask.info.text)
	d.ask.ok_btn.pressed.emit()
	eq("explicit repeat confirmation executes once", log_size(), 1)
	done.append(cur)


func capture(name_: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	await frames(3)
	await RenderingServer.frame_post_draw
	var dir := scratch.get_base_dir().path_join("screens")
	DirAccess.make_dir_recursive_absolute(dir)
	var image := sv.get_texture().get_image()
	var path := dir.path_join(name_ + ".png")
	eq("rendered PNG saved " + name_, image.save_png(path), OK)
	screenshots.append(path)


## Measure wrapped prefix using the actual font/width so the snapshot stock rows are in view.
func scroll_to_text(d, marker: String) -> void:
	var label := Label.new()
	label.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	label.text = d.ask.info.text.get_slice(marker, 0)
	label.add_theme_font_override("font", d.ask.info.get_theme_font("font"))
	label.add_theme_font_size_override("font_size", d.ask.info.get_theme_font_size("font_size"))
	label.size.x = d.ask.info.size.x
	label.position = Vector2(-10000, -10000)
	d.ask.add_child(label)
	await frames(3)
	var height := label.get_minimum_size().y
	label.free()
	d.ask.info.get_parent().scroll_vertical = maxi(0, int(height) - 24)
	await frames(3)


func stock_fit() -> void:
	for pct in [100, 125]:
		cur = "fit" + str(pct)
		await open_sales(stock_save(cur, [1500, 2500]), pct)
		# Deliberately display-only int64 boundary; do not save/simulate this constructed amount.
		publish([LONG_STOCK, Dec.MAX_JSON_INT])
		var d = dlg()
		await frames(3)
		await fit_check(d, Vector2i(1280, 720), cur)
		for i in sids.size():
			var amount: int = LONG_STOCK if i == 0 else Dec.MAX_JSON_INT
			ok("long integer preview exact and mE only #" + str(sids[i]), DisplayCopy.plain(d.diff.text).contains(stock_text(sids[i], amount, "当前值")), d.diff.text)
		ok("preview wraps without text clipping", not d.diff.clip_text and d.diff.get_global_rect().end.x <= d.side_scroll.get_global_rect().end.x + 1)
		d.side_scroll.scroll_vertical = maxi(0, int(d.diff.position.y) - 40)
		await capture(cur + "-preview")
		d.apply_btn.pressed.emit()
		await frames(3)
		var win := Rect2(Vector2.ZERO, Vector2(1280, 720))
		for c in [d.ask.box, d.ask.title, d.ask.ok_btn, d.ask.cancel_btn]:
			ok("confirmation control inside window " + str(c.name), ok_rect(win, c), c.get_global_rect())
		ok("snapshot long integer retained", d.ask.info.text.contains(stock_text(sids[0], LONG_STOCK, "本次报价快照")), d.ask.info.text)
		ok("live long integer retained", d.ask.info.text.contains(stock_text(sids[0], LONG_STOCK, "当前值")), d.ask.info.text)
		var scroll = d.ask.info.get_parent()
		ok("confirmation wraps inside horizontal bounds and scrolls vertically", not d.ask.info.clip_text
			and d.ask.info.size.x <= scroll.size.x and scroll.get_v_scroll_bar().max_value >= d.ask.info.size.y)
		metrics[cur + "_geometry"] = {"preview": str(d.diff.get_global_rect()), "confirm": str(d.ask.box.get_global_rect()),
			"confirm_info": str(d.ask.info.get_global_rect()), "scroll_max": scroll.get_v_scroll_bar().max_value,
			"snapshot": "\n".join(d._shown_lines), "live": d.ask.info.text}
		await capture(cur + "-confirm-top")
		await scroll_to_text(d, "出售储能 #")
		await capture(cur + "-confirm-snapshot")
		scroll.scroll_vertical = int(scroll.get_v_scroll_bar().max_value)
		await capture(cur + "-confirm-live")
		d.ask.cancel_btn.pressed.emit()
		done.append(cur)
