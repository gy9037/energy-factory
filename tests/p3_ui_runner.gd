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
	ui.queue_free();await process_frame
	print("P3_UI_RESULT failures=",failures);quit(1 if failures else 0)
