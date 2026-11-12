extends SceneTree
const UI=preload("res://src/p3_main.gd")
var failures:=0
func check(ok:bool,label:String)->void:
	print("PASS " if ok else "FAIL ",label)
	if not ok:failures+=1
func _init()->void:call_deferred("run")
func run()->void:
	var ui:=UI.new();root.add_child(ui)
	await process_frame
	ui.set_process(false)
	check(not ui.session.halted,"ui_ready")
	ui.send({"action":"build","kind":"g1","x":0,"y":0})
	check(ui.session.state.game.core.coins==400000,"ui_build_saved")
	var round_id:int=ui.session.state.game.round
	ui.ask({"action":"restart","confirmed":true},"test")
	ui.confirmation.canceled.emit()
	check(ui.pending.is_empty() and ui.session.state.game.round==round_id,"ui_restart_cancel")
	ui.ask({"action":"restart","confirmed":true},"test")
	ui.confirmation.confirmed.emit()
	check(ui.session.state.game.round==round_id+1,"ui_restart_confirm")
	ui.session.store.failure_stage="write"
	ui.send({"action":"build","kind":"g1","x":0,"y":0})
	check(ui.session.halted and ui.notice.text.contains("尚未保存"),"ui_failure_visible")
	var money:int=ui.session.state.game.core.coins
	ui.send({"action":"build","kind":"seller","x":1,"y":0})
	check(ui.session.state.game.core.coins==money,"ui_blocked_command")
	ui.session.store.failure_stage="";ui.save_now()
	check(not ui.session.halted and ui.session.state.game.core.coins==money,"ui_retry_no_double_debit")
	var bytes:PackedByteArray=ui.session.store.export_bytes()
	ui.send({"action":"build","kind":"seller","x":1,"y":0})
	var changed:int=ui.session.state.game.core.coins
	ui.import_data=bytes;ui.ask({"action":"import"},"test import")
	ui.confirmation.canceled.emit()
	check(ui.session.state.game.core.coins==changed,"ui_import_cancel")
	ui.import_data=bytes;ui.ask({"action":"import"},"test import")
	ui.confirmation.confirmed.emit()
	check(ui.session.state.game.core.coins==money,"ui_import_confirm")
	ui.session.store.failure_stage="verify"
	ui.import_data=bytes;ui.ask({"action":"import"},"test failed import")
	ui.confirmation.confirmed.emit()
	check(ui.session.halted,"ui_import_failure_barrier")
	ui.session.store.failure_stage="";ui.save_now()
	check(not ui.session.halted and ui.session.state.game.core.coins==money,"ui_import_retry")
	# Synthetic boundary fixture, separate from natural-growth evidence.
	var machine:Dictionary=ui.session.state.game.core.fields[0].buildings[0]
	machine.durability=0;machine.damage="heat_broken";ui.selected=int(machine.id)
	ui.session.checkpoint()
	ui.ask({"action":"repair","id":ui.selected,"confirmed":true},"热修确认")
	ui.confirmation.canceled.emit()
	check(ui.session.state.game.repairs.is_empty(),"ui_heat_repair_cancel")
	ui.ask({"action":"repair","id":ui.selected,"confirmed":true},"热修确认")
	ui.confirmation.confirmed.emit()
	check(ui.session.state.game.repairs.has(str(ui.selected)) and ui.session.state.game.core.coins==money-50000,"ui_heat_repair_paid_once")
	ui.refresh()
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		check(ui.get_viewport().get_texture().get_image().save_png(ui.session.store.path_for("ui-events.png"))==OK,"ui_event_screenshot")
	ui.queue_free();await process_frame
	print("P3_UI_RESULT failures=",failures);quit(1 if failures else 0)
