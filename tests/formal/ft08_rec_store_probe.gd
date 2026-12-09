extends "res://src/formal/save/world_store.gd"
## Transparent inherited Store: same writer lock/state, one super commit, original return.
var rec_owner: WeakRef
var rec_log: Array = []
var rec_overflow := false
var rec_recording := true
var rec_fault_kind := ""
var rec_clear := false
var rec_calls := 0
var rec_copied: Array = []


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


func commit(w: Dictionary) -> Dictionary:
	var record := {}
	if rec_recording:
		rec_calls+=1
		var s=rec_owner.get_ref()
		var target: bool=w["t"]==7201 and w["catchup"]==null and w["last_report"]!=null
		fault={}
		if target and not rec_clear:
			match rec_fault_kind:
				"write": fault={"write":true}
				"readback": fault={"readback":true}
				"absent": fault={"rename":"absent"}
		record={"call":rec_calls,"target":target,"fault":fault.duplicate(),"candidate":w.duplicate(true),
			"candidate_hash":JSON.stringify(w,"",true).sha256_text(),"seq_hw_before":seq_hw,"locked":locked,"token_sha256":token.sha256_text(),
			"published_before":s.world.duplicate(true),"view_before":s.observation_view("F01"),
			"obs_pending_before":s._obs_pending.duplicate(true),"clocks":{"wall":s.wall_clock.call(),"mono":s.mono_clock.call()}}
	var result: Dictionary=super.commit(w)
	if rec_recording:
		record["result"]=result.duplicate(true); record["seq_hw_after"]=seq_hw
		if rec_log.size()>=32: rec_overflow=true
		else: rec_log.append(record)
	return result
