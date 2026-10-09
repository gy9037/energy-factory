extends RefCounted
const M=preload("res://src/p3_model.gd")
const Store=preload("res://src/p3_store.gd")
var store:OfflineSaveStore
var state:Dictionary=M.initial()
var boundary_ms:=0
var last_mono:=0
var unsaved_ms:=0
var halted:=false
var message:=""
var report:Dictionary={}
var settlement:Dictionary={}

func _init(location:String)->void:
	store=Store.new(location);store.state_validator=M.valid
	store.format_name="energy-factory-p3";store.schema_version=4;store.rules_version=M.RULES

func configure_failure(stage:String)->void:
	store.failure_stage=stage

func open(now_ms:int,mono_ms:int,batched:bool=false)->bool:
	var loaded:=store.load_state()
	last_mono=mono_ms
	if loaded.status=="blocked":halted=true;message=loaded.message;return false
	if loaded.status=="loaded":
		state=loaded.state
		if batched:
			settlement=M.begin_settlement(state,now_ms-store.anchor)
			boundary_ms=maxi(now_ms,store.anchor)
			return true
		var settled:=M.settle(state,now_ms-store.anchor)
		state=settled.state;report=settled.report;boundary_ms=maxi(now_ms,store.anchor)
	else:boundary_ms=now_ms
	return checkpoint()

func checkpoint()->bool:
	if not settlement.is_empty():return false
	store.report=report.duplicate(true)
	var result:=store.commit(state,boundary_ms)
	halted=not result.ok
	message="已保存 revision %d"%store.revision if result.ok else "尚未保存："+result.message
	if result.ok:unsaved_ms=0
	return result.ok

func advance(mono_ms:int)->bool:
	if halted or not settlement.is_empty():return false
	var delta:=maxi(0,mono_ms-last_mono)
	last_mono=mono_ms
	while delta>0:
		var portion:=mini(delta,1000-int(state.remainder_ms))
		boundary_ms+=portion;unsaved_ms+=portion;state.remainder_ms+=portion;delta-=portion
		var event:int=state.event_id
		if state.remainder_ms==1000:
			state.remainder_ms=0;state=M.step(state)
		if state.event_id!=event or unsaved_ms>=15000:
			if not checkpoint():
				# Unprocessed monotonic interval remains available after retry.
				last_mono-=delta
				return false
	return true

func send(cmd:Dictionary,mono_ms:int)->bool:
	if not advance(mono_ms):return false
	var result:=M.command(state,cmd)
	if not result.ok:message=result.reason;return false
	state=result.state
	return checkpoint()

func resume(now_ms:int,mono_ms:int,batched:bool=false)->bool:
	if halted or not settlement.is_empty():return false
	if batched:
		settlement=M.begin_settlement(state,now_ms-boundary_ms)
		boundary_ms=maxi(now_ms,boundary_ms);last_mono=mono_ms
		return true
	var settled:=M.settle(state,now_ms-boundary_ms)
	state=settled.state;report=settled.report;boundary_ms=maxi(now_ms,boundary_ms);last_mono=mono_ms
	return checkpoint()

func pump_settlement()->bool:
	if settlement.is_empty():return true
	# Rendering gets control after a bounded batch; model remains clock-free.
	if not M.pump(settlement,64):return false
	var result:=M.finish_settlement(settlement)
	state=result.state;report=result.report;settlement={}
	checkpoint()
	return true

func retry(now_ms:int,mono_ms:int)->bool:
	# Commit pending state exactly once before settling the protected interval.
	if not checkpoint():return false
	return resume(now_ms,mono_ms)

func import_save(bytes:PackedByteArray,confirmed:bool,now_ms:int,mono_ms:int)->bool:
	if not confirmed or halted or not settlement.is_empty():return false
	var checked:=store.validate_import_bytes(bytes)
	if not checked.ok:message=checked.message;return false
	# Backup the latest acknowledged current state, not just an older periodic one.
	if not advance(mono_ms) or not checkpoint():return false
	var target:=maxi(now_ms,boundary_ms)
	state=checked.payload.state.duplicate(true);boundary_ms=target;last_mono=mono_ms
	report={"kind":"import","processed_seconds":0,"message":"导入不补算文件年代"}
	# A failed replacement retains this exact pending import for retry, rather
	# than accidentally checkpointing the previous world on top of the import.
	return checkpoint()
