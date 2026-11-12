extends "res://src/formal/session/observations.gd"
## Original query methods, once-super, original arguments/return; markers stay in RAM.
var io_markers
var io_calls := 0

func adopt(previous,log_) -> bool:
	io_markers=log_
	var copied: Array=[]
	for row in previous.get_script().get_script_property_list():
		if int(row["usage"]) & PROPERTY_USAGE_CATEGORY: continue
		var key: String=row["name"]; var value=previous.get(key)
		set(key,value.duplicate(true) if value is Dictionary or value is Array else value)
		copied.append(key)
	for key in copied:
		if get(key)!=previous.get(key): return false
	return true

func view(cat,eco,w: Dictionary,state_: String,checkpoint: int,fid,selected_id) -> Dictionary:
	var n: int=io_markers.enter("query","observation_view",{"field":fid,"device_id":selected_id})
	var result: Dictionary=super.view(cat,eco,w,state_,checkpoint,fid,selected_id)
	io_calls+=1
	io_markers.leave("query","observation_view",n)
	return result

func cash_events(cursor=null,limit=32) -> Dictionary:
	var n: int=io_markers.enter("query","cash_events",{"limit":limit,"has_cursor":cursor!=null})
	var result: Dictionary=super.cash_events(cursor,limit)
	io_calls+=1
	io_markers.leave("query","cash_events",n)
	return result
