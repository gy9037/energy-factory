extends RefCounted
## Test-only memory log. No file, stdout, network or OS process calls here.
const LIMIT := 8192
var rows: Array=[]
var overflow := false
var serial := 0
var phase := "OUTSIDE"

func stamp() -> Dictionary:
	var lo := int(Time.get_unix_time_from_system()*1000000.0)
	var mono := Time.get_ticks_usec()
	var hi := int(Time.get_unix_time_from_system()*1000000.0)
	return {"lo_us":lo,"hi_us":hi,"mono_us":mono}

func enter(kind: String,label: String,detail: Dictionary={}) -> int:
	serial+=1
	append({"edge":"enter","kind":kind,"label":label,"id":serial,"parent_phase":phase,"clock":stamp(),"detail":detail})
	return serial

func leave(kind: String,label: String,id: int,detail: Dictionary={}) -> void:
	append({"edge":"exit","kind":kind,"label":label,"id":id,"parent_phase":phase,"clock":stamp(),"detail":detail})

func append(row: Dictionary) -> void:
	if rows.size()>=LIMIT: overflow=true
	else: rows.append(row)

func begin_phase(label: String) -> int:
	phase=label
	return enter("phase",label)

func end_phase(label: String,id: int,detail: Dictionary={}) -> void:
	leave("phase",label,id,detail)
	phase="OUTSIDE"
