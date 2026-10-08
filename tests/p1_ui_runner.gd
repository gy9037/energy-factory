extends SceneTree
const Model=preload("res://src/p1_model.gd")
var failures:=0
func check(ok:bool,label:String)->void:
	if ok:print("PASS "+label)
	else:failures+=1;push_error(label)
func _init()->void:call_deferred("run")
func run()->void:
	var ui=load("res://p1.tscn").instantiate();root.add_child(ui)
	await process_frame
	ui.store=load("res://src/save_store.gd").new(OS.get_environment("TMPDIR").path_join("p1-ui-"+str(Time.get_ticks_usec())))
	ui.store.state_validator=Model.valid;ui.store.format_name="energy-factory-p1";ui.store.schema_version=2
	ui.state=Model.initial();ui.state.coins=5000000
	ui.kind="g1";ui.cells[0].pressed.emit()
	check(ui.state.fields[0].buildings.size()==1 and ui.state.coins==4900000,"grid_button_build_command")
	ui.cells[0].pressed.emit();ui.moving=true;ui.cells[6].pressed.emit()
	check(ui.state.fields[0].buildings[0].y==1 and ui.state.fields[0].buildings[0].durability==300,"grid_move_keeps_durability")
	ui.field=1;ui.kind="g1";ui.cells[0].pressed.emit()
	ui.field=0;ui.send({"action":"field_pause"})
	var a_ticks:int=ui.state.ticks
	await create_timer(1.2).timeout
	check(ui.state.ticks>a_ticks and ui.state.fields[0].flow.produced==0 and ui.state.fields[1].flow.produced==10000,"UI_field_pause_preserves_B_running")
	ui.store.failure_stage="write";ui.save_checkpoint()
	var frozen:int=ui.state.ticks
	await create_timer(1.2).timeout
	check(ui.halted and ui.state.ticks==frozen,"P1_save_failure_halts")
	ui.store.failure_stage="";ui.save_checkpoint()
	check(not ui.halted,"P1_retry_unhalts")
	await create_timer(1.2).timeout
	check(ui.state.ticks==frozen+1,"P1_retry_no_failure_catchup")
	ui.queue_free();await process_frame
	print("P1_UI_RESULT failures=%d"%failures);quit(1 if failures else 0)
