extends "res://src/formal/save/world_store.gd"
## Test controller and transparent recorder. One real super.commit, never supplies a world.
var life_owner: WeakRef
var life_log: Array = []
var life_target := -1
var life_fail := false
var life_overflow := false
var life_recording := true


func adopt(previous,owner_) -> bool:
	life_owner=weakref(owner_)
	var keys: Array=[]
	for row in previous.get_script().get_script_property_list():
		if int(row["usage"]) & PROPERTY_USAGE_CATEGORY: continue
		var key: String=row["name"]; var value=previous.get(key)
		set(key,value.duplicate(true) if value is Array or value is Dictionary else value)
		keys.append(key)
	for key in keys:
		if get(key)!=previous.get(key): return false
	return true


func commit(w: Dictionary) -> Dictionary:
	var row := {}
	if life_recording:
		var s=life_owner.get_ref()
		var target: bool=w["t"]==life_target and w["catchup"]==null and w["last_report"]!=null
		fault={"write":true} if life_fail and target else {}
		row={"candidate":w.duplicate(true),"target":target,"fault":fault.duplicate(),"locked":locked,
			"token_sha256":token.sha256_text(),"seq_before":seq_hw,"world_before":s.world.duplicate(true),
			"packet_before":s._obs_pending.duplicate(true),"view_before":s.observation_view("F01"),
			"wall":s.wall_clock.call(),"mono":s.mono_clock.call(),"frame":Engine.get_process_frames()}
	var result: Dictionary=super.commit(w)
	if life_recording:
		row["result"]=result.duplicate(true); row["seq_after"]=seq_hw
		if life_log.size()>=24: life_overflow=true
		else: life_log.append(row)
	return result
