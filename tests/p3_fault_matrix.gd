extends SceneTree
const Session=preload("res://src/p3_session.gd")
const Model=preload("res://src/p3_model.gd")
const Store=preload("res://src/p3_store.gd")
class FaultStore extends Store:
	var calls:=0
	var fail_call:=0
	var injected_error:=""
	func commit(state:Dictionary,boundary:int)->Dictionary:
		calls+=1
		if calls==fail_call:
			if injected_error in ["EROFS","ENOSPC","backup-copy"]:
				return {"ok":false,"message":"Injected "+injected_error+" (not an OS fault)"}
			failure_stage=injected_error
		else:failure_stage=""
		return super.commit(state,boundary)
var failures:=0
func check(ok:bool,label:String)->void:
	print("PASS " if ok else "FAIL ",label)
	if not ok:failures+=1
func fresh():
	var s=Session.new(OS.get_environment("TMPDIR").path_join("p3-matrix-"+str(Time.get_ticks_usec())))
	s.store=FaultStore.new(s.store.directory);s.store.state_validator=Model.valid
	s.store.format_name="energy-factory-p3";s.store.schema_version=4;s.store.rules_version=Model.RULES
	s.open(1000000,0)
	return s
func _init()->void:
	var source=fresh();source.state.game.core.coins=123000;source.checkpoint()
	var bytes:PackedByteArray=source.store.export_bytes()
	for stage in ["EROFS","ENOSPC","backup-copy","write","verify","replace","postrename_readback"]:
		var s=fresh();s.store.injected_error=stage
		# Import first checkpoints the current world, then replaces it. Inject
		# exactly at the second commit, not at the preceding backup checkpoint.
		s.store.fail_call=s.store.calls+2
		check(not s.import_save(bytes,true,1000000,0) and s.halted,"import_second_commit_"+stage)
		check(s.state.game.core.coins==123000,"pending_import_preserved_"+stage)
		var disk:Dictionary=s.store.decode_file(s.store.path_for("save.json"))
		check(disk.status=="valid" and disk.payload.state.game.core.coins==(123000 if stage=="postrename_readback" else 500000),"complete_disk_revision_"+stage)
		if stage=="postrename_readback":
			check(not s.retry(1000000,0),"uncertain_requires_restart")
			var restart=Session.new(s.store.directory)
			check(restart.open(1000000,0) and restart.state.game.core.coins==123000,"uncertain_restart_import")
		else:
			check(s.retry(1000000,0) and s.state.game.core.coins==123000,"retry_exact_import_"+stage)
		var backup:Dictionary=s.store.decode_file(s.store.path_for("backup.json"))
		check(backup.status=="valid","backup_remains_valid_"+stage)
	var s=fresh();var original:PackedByteArray=s.store.export_bytes()
	var outer:Dictionary=JSON.parse_string(original.get_string_from_utf8());var payload:Dictionary=JSON.parse_string(outer.payload)
	for variant in ["unknown-rules","invalid-layout","duplicate-id"]:
		var bad:Dictionary=payload.duplicate(true)
		if variant=="unknown-rules":bad.rules="future"
		else:
			var built:Dictionary=Model.command(bad.state,{"action":"build","field":0,"kind":"g1","x":0,"y":0}).state
			bad.state=built
			if variant=="invalid-layout":bad.state.game.core.fields[0].buildings[0].x=99
			else:bad.state.game.core.fields[0].buildings.append(bad.state.game.core.fields[0].buildings[0].duplicate(true))
		var text:=JSON.stringify(bad);var encoded:=JSON.stringify({"payload":text,"checksum":text.sha256_text()}).to_utf8_buffer()
		check(not s.import_save(encoded,true,1000000,0) and s.store.export_bytes()==original,"invalid_import_keeps_bytes_"+variant)
	print("P3_FAULT_MATRIX failures=",failures);quit(1 if failures else 0)
