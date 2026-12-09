extends "res://src/formal/session/observations.gd"
## Actual captures are streamed; never hold a per-tick raw-report history in memory.
var rec_owner: WeakRef
var rec_stream: FileAccess
var rec_count := 0
var rec_accepts: Array = []
var rec_overflow := false
var rec_recording := true
var rec_copied: Array = []
var rec_unexpected_events: Array = []
var rec_lifecycle: Array = []


func _rec_boundary(stage: String,w: Dictionary) -> void:
	if not rec_recording: return
	if rec_lifecycle.size()>=32: rec_overflow=true; return
	var s=rec_owner.get_ref()
	rec_lifecycle.append({"stage":stage,"frame":Engine.get_process_frames(),"world_t":w["t"],"episode_count":episode_count,
		"in_recovery":in_recovery,"state":s.state,"resume_hint":s.resume_hint,"wall":s.wall_clock.call(),"mono":s.mono_clock.call(),
		"summary":null if recovery==null else {"episode_id":recovery["episode_id"],"ticks":recovery["simulated_ticks"],"begin":recovery["t_begin"],"end":recovery["t_end"]}})


func begin_recovery(w: Dictionary) -> void:
	_rec_boundary("begin_enter",w)
	super.begin_recovery(w)
	_rec_boundary("begin_exit",w)


func end_recovery(w: Dictionary) -> void:
	_rec_boundary("end_enter",w)
	super.end_recovery(w)
	_rec_boundary("end_exit",w)


func adopt(previous,owner_) -> bool:
	rec_owner=weakref(owner_)
	for row in previous.get_script().get_script_property_list():
		if int(row["usage"]) & PROPERTY_USAGE_CATEGORY: continue
		var key: String=row["name"]; var value=previous.get(key)
		set(key,value.duplicate(true) if value is Array or value is Dictionary else value)
		rec_copied.append(key)
	for key in rec_copied:
		if get(key)!=previous.get(key): return false
	return true


func capture_step(w: Dictionary,r: Dictionary,before: Dictionary,source_: String,seal := true) -> Dictionary:
	var packet: Dictionary=super.capture_step(w,r,before,source_,seal)
	_record_step(packet,w,r,source_,seal)
	return packet


func _record_step(packet:Dictionary,w:Dictionary,r:Dictionary,source_:String,seal:bool)->void:
	if rec_recording:
		rec_count+=1
		if (not r["auto_repairs"].is_empty() or not r["repaired"].is_empty() or r["first_aid"]!=0 or r["bankrupt"]!=0) and rec_unexpected_events.size()<8:
			rec_unexpected_events.append({"t":r["t"],"auto_repairs":r["auto_repairs"].duplicate(),"repaired":r["repaired"].duplicate(),"first_aid":r["first_aid"],"bankrupt":r["bankrupt"]})
		var nonzero: Array=[]
		for fid in packet["cash"]:
			for kind in packet["cash"][fid]:
				if packet["cash"][fid][kind]!="0": nonzero.append([fid,kind,packet["cash"][fid][kind]])
		var s=rec_owner.get_ref()
		rec_stream.store_line(JSON.stringify({"capture":rec_count,"serial":packet["serial"],"source":source_,"t":r["t"],
			"candidate_t":w["t"],"published_t":s.world["t"],"valid":packet["valid"],"field_ids":packet["fields"].keys(),
			"cash_nonzero":nonzero,"coins_uC":w["coins_uC"],"rp_uRP":w["rp_uRP"],"income_uC":str(r["income_uC"]),"rp_gain_uRP":str(r["rp_uRP"]),
			"auto_repairs":r["auto_repairs"],"first_aid":r["first_aid"],"bankrupt":r["bankrupt"],"expired":r["expired"],
			"repaired":r["repaired"],"phase":r["phase"],"seal":seal,"anchor":w["wall_consumed_ms"]},"",false))
		if rec_count%256==0: rec_stream.flush()


func _recovery_tick_captured(w:Dictionary,r:Dictionary,before:Dictionary,es:Array,compact:Dictionary,fields:Dictionary,valid:bool)->void:
	var packet:Dictionary=preload("res://tests/formal/recovery_tick_record.gd").packet(event_serial,w,r,before,es,compact,fields,valid)
	_record_step(packet,w,r,"recovery",false)


func accept(packet: Dictionary,w: Dictionary) -> void:
	var before := {"pub":publication_id,"segment":segment_id,"recovery":recovery.duplicate(true) if recovery!=null else null}
	super.accept(packet,w)
	if rec_recording:
		var s=rec_owner.get_ref()
		if rec_accepts.size()>=16: rec_overflow=true
		else: rec_accepts.append({"before":before,"packet":packet.duplicate(true),"after":s.observation_view("F01"),
			"frame":Engine.get_process_frames(),"world_t":s.world["t"],"capture_count":rec_count})
