extends "res://src/p3_session.gd"
const Growth=preload("res://src/p4_model.gd")
func _init(location:String)->void:
	super(location)
	store.format_name="energy-factory-p4"
	store.schema_version=5
	store.rules_version="p4-growth-1"
func send(cmd:Dictionary,mono_ms:int)->bool:
	if not advance(mono_ms):return false
	var result:=Growth.command(state,cmd)
	if not result.ok:message=result.reason;return false
	state=result.state
	return checkpoint()
func retry(now_ms:int,mono_ms:int)->bool:
	if not checkpoint():return false
	return resume(now_ms,mono_ms,true)
func pump_settlement()->bool:
	if settlement.is_empty():return true
	# Wall time only schedules pure ticks, never changes simulation results.
	var deadline:=Time.get_ticks_usec()+4000
	while Time.get_ticks_usec()<deadline:
		if M.pump(settlement,1):
			var result:=M.finish_settlement(settlement)
			state=result.state;report=result.report;settlement={}
			checkpoint();return true
	return false
