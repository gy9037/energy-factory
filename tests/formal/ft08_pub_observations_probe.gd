extends "res://src/formal/session/observations.gd"
## Test-only logging of real captures/accepts; exactly one super call, unchanged packets.
var pub_log: Array = []
var pub_overflow := false
var pub_owner: WeakRef
var copied_properties: Array = []


func adopt(previous, session_) -> bool:
	pub_owner=weakref(session_)
	for row in previous.get_script().get_script_property_list():
		if int(row["usage"]) & PROPERTY_USAGE_CATEGORY: continue # editor metadata, not state
		var key: String=row["name"]
		var value=previous.get(key)
		set(key,value.duplicate(true) if value is Dictionary or value is Array else value)
		copied_properties.append(key)
	for key in copied_properties:
		if get(key)!=previous.get(key): return false
	return true


func pub_core() -> Dictionary:
	return {"epoch":epoch,"segment_id":segment_id,"publication_id":publication_id,
		"event_serial":event_serial,"n":counts.duplicate(),"window_cash":window_cash.duplicate(true),
		"open_cash":open_cash.duplicate(true),"opening":opening.duplicate(),"open_opening":open_opening.duplicate(),
		"latest":latest.duplicate(true),"gap":gap.duplicate(true)}


func pub_record(stage: String, packet: Dictionary) -> void:
	if pub_log.size()>=128: pub_overflow=true; return
	var s=pub_owner.get_ref()
	pub_log.append({"stage":stage,"frame_id":Engine.get_process_frames(),"core":pub_core(),
		"world_t":s.world.get("t"),"raw_step_t":s.last_step.get("t"),"packet":packet.duplicate(true)})


func capture_step(w: Dictionary,r: Dictionary,before: Dictionary,source_: String,seal := true) -> Dictionary:
	pub_record("capture_step_enter",{"incoming_t":w["t"],"report_t":r["t"],"source":source_})
	var packet: Dictionary=super.capture_step(w,r,before,source_,seal)
	pub_record("capture_step_exit",packet)
	return packet


func capture_command(cat,w: Dictionary,candidate: Dictionary,cmd: String,a: Array) -> Dictionary:
	pub_record("capture_command_enter",{"cmd":cmd,"args":a,"incoming_t":candidate["t"]})
	var packet: Dictionary=super.capture_command(cat,w,candidate,cmd,a)
	pub_record("capture_command_exit",packet)
	return packet


func accept(packet: Dictionary,w: Dictionary) -> void:
	pub_record("accept_enter",packet)
	super.accept(packet,w)
	pub_record("accept_exit",packet)


func capture_recovery(batch:Dictionary,w:Dictionary,r:Dictionary,before:Dictionary)->Dictionary:
	pub_record("capture_step_enter",{"incoming_t":w["t"],"report_t":r["t"],"source":"recovery"})
	return super.capture_recovery(batch,w,r,before)


func _recovery_tick_captured(w:Dictionary,r:Dictionary,before:Dictionary,es:Array,compact:Dictionary,fields:Dictionary,valid:bool)->void:
	var packet:Dictionary=preload("res://tests/formal/recovery_tick_record.gd").packet(event_serial,w,r,before,es,compact,fields,valid)
	pub_record("capture_step_exit",packet)
