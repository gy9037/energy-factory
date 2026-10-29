extends SceneTree
const M=preload("res://src/p4_model.gd")
const S=preload("res://src/p4_session.gd")
func _init()->void:
	var state:=M.initial()
	assert(not M.command(state,{"action":"build","field":0,"kind":"lab","x":0,"y":0}).ok)
	state.game.core.research=100000
	assert(not M.command(state,{"action":"research","kind":"g2"}).ok)
	state.game.expired["auto_unlocked"]=0
	var upgraded:=M.command(state,{"action":"research","kind":"g2"})
	assert(upgraded.ok and upgraded.state.game.core.research==20000)
	assert(not M.command(state,{"action":"research","kind":"field_b"}).ok)
	var session=S.new(OS.get_environment("TMPDIR").path_join("p4-test-"+str(Time.get_ticks_usec())))
	assert(session.open(1000000,0))
	session.store.failure_stage="write";assert(not session.checkpoint())
	session.store.failure_stage=""
	assert(session.retry(87400000,86400000) and not session.settlement.is_empty())
	assert(not session.send({"action":"restart","confirmed":true},86400000))
	while not session.pump_settlement():pass
	assert(session.state.game.core.ticks==28800 and session.store.anchor==87400000)
	print("P4_TEST_RESULT failures=0");quit()
