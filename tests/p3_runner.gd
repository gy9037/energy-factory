extends SceneTree
const S=preload("res://src/p3_session.gd")
const M=preload("res://src/p3_model.gd")
var failures:=0
func check(ok:bool,label:String)->void:
	print("PASS " if ok else "FAIL ",label)
	if not ok:failures+=1
func fresh():
	return S.new(OS.get_environment("TMPDIR").path_join("p3-test-"+str(Time.get_ticks_usec())))
func _init()->void:
	var s=fresh();check(s.open(1000000,0),"new_checkpoint");print("INITIAL_DIAGNOSTIC valid=",M.valid(s.state)," message=",s.message)
	check(s.advance(600000) and s.checkpoint(),"online600")
	var reopened=S.new(s.store.directory);check(reopened.open(1660000,0),"reopen")
	check(reopened.state.game.core.ticks==660 and reopened.report.processed_seconds==60,"only60")
	var again=S.new(s.store.directory);again.open(1660000,0)
	check(again.state.game.core.ticks==660,"no_duplicate")
	for stage in ["write","verify","replace","postrename_readback"]:
		var x=fresh();x.open(1000000,0);x.advance(585000);x.store.failure_stage=stage
		check(not x.advance(600000) and x.halted and x.store.anchor==1585000,"failure_"+stage)
		var y=S.new(x.store.directory);check(y.open(1660000,0) and y.state.game.core.ticks==660,"recover_"+stage)
	var sample:=M.initial();sample.game.core.coins=10000000
	for c in [{"action":"build","field":0,"kind":"g1","x":0,"y":0},{"action":"build","field":0,"kind":"cooler","x":1,"y":0},{"action":"build","field":0,"kind":"seller","x":2,"y":0}]:sample=M.command(sample,c).state
	sample.game.expired["auto_unlocked"]=0;sample.game.auto[0]=true
	for cap in [28800,86400]:
		sample.cap=cap
		var settled:=M.settle(sample,cap*1000+1000)
		var ref:=sample.duplicate(true)
		for i in range(cap):ref=M.step(ref)
		check(settled.state==ref and settled.report.capped,"cap_equivalence_"+str(cap))
	var bytes=s.store.export_bytes();var before:Dictionary=s.state.duplicate(true)
	check(not s.import_save(bytes,false,1700000,600000) and s.state==before,"import_cancel")
	check(s.import_save(bytes,true,1700000,600000) and s.store.anchor==1700000,"import_no_age")
	check(s.import_save(bytes,true,1700000,600000),"repeat_import_no_age")
	check(not s.store.validate_import_bytes("bad".to_utf8_buffer()).ok,"invalid_import")
	var neg:=M.settle(sample,-1000);check(neg.state==sample and neg.report.clock_backwards,"negative_time")
	var partial=fresh();partial.open(1000000,0);partial.advance(1500);partial.checkpoint()
	var pr=S.new(partial.store.directory);pr.open(1002000,0)
	check(pr.state.game.core.ticks==2 and pr.state.remainder_ms==0,"fractional_boundary")
	var key=fresh();key.open(1000000,0)
	check(key.send({"action":"build","field":0,"kind":"g1","x":0,"y":0},0),"command_checkpoint")
	var kr=S.new(key.store.directory);kr.open(1000000,0)
	check(kr.state.game.core.coins==400000 and kr.state.event_id==1,"command_restores_once")
	key.store.failure_stage="write"
	check(not key.send({"action":"build","field":0,"kind":"seller","x":1,"y":0},0),"command_failure_barrier")
	var frozen:Dictionary=key.state.duplicate(true)
	check(not key.advance(60000) and key.state==frozen,"barrier_no_advance")
	key.store.failure_stage=""
	check(key.retry(1000000,0) and key.state.game.core.coins==300000,"retry_no_double_debit")
	var encoded:Dictionary=JSON.parse_string(key.store.export_bytes().get_string_from_utf8())
	var payload:Dictionary=JSON.parse_string(encoded.payload)
	payload.schema=99
	var text:=JSON.stringify(payload);var future:=JSON.stringify({"payload":text,"checksum":text.sha256_text()}).to_utf8_buffer()
	check(not key.store.validate_import_bytes(future).ok,"future_import_refused")
	var file:=FileAccess.open(key.store.path_for("save.json"),FileAccess.WRITE);file.store_buffer(future);file.close()
	var blocked=S.new(key.store.directory)
	check(not blocked.open(1000000,0) and blocked.halted,"future_primary_not_replaced_by_backup")
	var backup=fresh();backup.open(1000000,0);backup.advance(15000);backup.checkpoint()
	file=FileAccess.open(backup.store.path_for("save.json"),FileAccess.WRITE);file.store_string("broken");file.close()
	var recovered=S.new(backup.store.directory)
	check(recovered.open(1030000,0) and recovered.state.game.core.ticks==30,"corrupt_primary_backup_pair")
	var cap_session=fresh();cap_session.open(1000000,0)
	check(cap_session.resume(1000000+90000000,0) and cap_session.state.game.core.ticks==28800,"cap_return_anchor")
	var cap_reopen=S.new(cap_session.store.directory);cap_reopen.open(91000000,0)
	check(cap_reopen.state.game.core.ticks==28800,"excess_discard_not_replayed")
	var aid:=M.initial();aid.game.core.coins=1000000
	for c in [{"action":"build","field":0,"kind":"g1","x":0,"y":0},{"action":"build","field":0,"kind":"seller","x":1,"y":0}]:aid=M.command(aid,c).state
	aid.game.core.coins=5000;aid.game.core.fields[0].buildings[0].durability=0;aid.game.core.fields[0].buildings[0].damage="normal_expired"
	var rescued:=M.settle(aid,1000)
	check(rescued.state.game.aid==1 and rescued.state.game.repairs.has("1") and rescued.state.game.core.coins==0,"offline_aid_difference")
	var aid_session=fresh();aid_session.open(1000000,0);aid_session.state=rescued.state;aid_session.checkpoint()
	var aid_reopen=S.new(aid_session.store.directory);aid_reopen.open(1000000,0)
	check(aid_reopen.state.game.aid==1 and aid_reopen.state.game.core.coins==0,"aid_reopen_no_duplicate")
	var broken:=aid.duplicate(true);broken.game.core.fields[0].buildings[0].damage="heat_broken"
	var thermal:=M.settle(broken,10000)
	check(thermal.state.game.repairs.is_empty() and thermal.state.game.aid==0 and not thermal.state.game.bankrupt,"offline_heat_manual_only")
	broken=aid.duplicate(true);broken.game.aid=1
	var bankrupt:=M.settle(broken,10000)
	check(bankrupt.state.game.bankrupt and bankrupt.report.processed_seconds==1 and bankrupt.state.game.round==1,"offline_bankruptcy_stops_round")
	var suspended=fresh();suspended.open(1000000,0);suspended.advance(1000);suspended.resume(1061000,61000);suspended.advance(62000)
	check(suspended.state.game.core.ticks==62,"suspend_single_owner")
	var pending=fresh();pending.open(1000000,0);pending.advance(1000)
	var replacement:=M.initial();replacement.game.core.coins=123000
	# Import must commit current backup first, then fault only at replacement.
	var source=fresh();source.open(1000000,0);source.state=replacement;source.checkpoint()
	check(pending.import_save(source.store.export_bytes(),true,1001000,1000) and pending.state.game.core.coins==123000,"import_replaces_state")
	var old:Dictionary=pending.store.decode_file(pending.store.path_for("backup.json"))
	check(old.status=="valid" and old.payload.state.game.core.coins==500000,"import_keeps_previous_backup")
	var malformed:Dictionary=JSON.parse_string(source.store.export_bytes().get_string_from_utf8());var inner:Dictionary=JSON.parse_string(malformed.payload)
	inner.utc_anchor=-1;text=JSON.stringify(inner);malformed={"payload":text,"checksum":text.sha256_text()}
	check(not source.store.validate_import_bytes(JSON.stringify(malformed).to_utf8_buffer()).ok,"negative_import_anchor")
	var job:=M.begin_settlement(sample,86400000)
	var start:=Time.get_ticks_usec()
	while not M.pump(job,64):pass
	var batched:=M.finish_settlement(job)
	print("BATCHED_24H_SECONDS=",(Time.get_ticks_usec()-start)/1000000.0)
	check(batched==M.settle(sample,86400000),"batched_exact_equivalence")
	var async_session=fresh();async_session.open(1000000,0);async_session.checkpoint()
	var async_open=S.new(async_session.store.directory);async_open.open(1600000,0,true)
	check(not async_open.send({"action":"restart","confirmed":true},0) and not async_open.checkpoint(),"batch_operations_blocked")
	while not async_open.pump_settlement():pass
	check(async_open.store.anchor==1600000 and async_open.state.game.core.ticks==600,"batch_atomic_result")
	print("P3_TEST_RESULT failures=",failures);quit(1 if failures else 0)
