extends RefCounted
## FT08: a single sealed source, selected-device projection and shared read-only metadata.
## No model stepping, I/O, world mutation or per-device history. Values follow adopted §13.4.
const World = preload("res://src/formal/model/world.gd")
const Big = preload("res://src/formal/session/view_numbers.gd")
const ALIASES := {"F01":"田野小镇","F02":"草原牧地","F03":"针叶林地","F04":"山城街区","F05":"滨海港湾","F06":"江边城区"}
var source: Dictionary = {}
var selected_cache: Dictionary = {}
## Test-only: force derived work to lag while core publication continues.
var hold_for_test := false
## Internal controlled failures only; no public/session/configuration entry point.
var fail_seal_for_test := false
var fail_project_for_test := false
var _seal_error := ""
var _published_boundary: Dictionary = {}


static func completeness(status: String,why: Array=[],trusted=null) -> Dictionary:
	return {"status":status,"reasons":why.duplicate(true),"last_trusted":trusted,
		"core_status":status,"device_projection_status":status,"page_projection_status":status}


static func current_device(d: Dictionary):
	if d.is_empty(): return null
	var out := {}
	for k in ["id","field","kind","level","x","y","rot","status","gen_on","stock_mE","heat_mH","life_ms","repair"]:
		out[k] = d.get(k)
	for k in ["stock_mE","heat_mH"]:
		if out[k]!=null: out[k]=str(out[k])
	return out.duplicate(true)


static func _result(ok_: bool,value=null,error: String="") -> Dictionary:
	return {"ok":ok_,"value":value,"error":error}


static func _array(value) -> bool:
	return typeof(value) in [TYPE_ARRAY,TYPE_PACKED_INT32_ARRAY,TYPE_PACKED_INT64_ARRAY,TYPE_PACKED_STRING_ARRAY]


static func _copy_arrays(to: Dictionary,from: Dictionary,keys: Array) -> bool:
	for key in keys:
		if not _array(from.get(key)): return false
		to[key]=from[key].duplicate(true) if from[key] is Array else from[key].duplicate()
	return true


func try_seal(w: Dictionary,r: Dictionary,configs: Dictionary,rates_version: int) -> Dictionary:
	# A failed capture must not affect the already published source/cache (save may still fail).
	if fail_seal_for_test: return _result(false,null,"SEAL_UNAVAILABLE")
	if typeof(r.get("t"))!=TYPE_INT or typeof(r.get("phase"))!=TYPE_INT or not r.get("fields") is Array:
		return _result(false,null,"SEAL_INPUT_INVALID")
	var out := {"t":r["t"],"phase":r["phase"],"configs":configs.duplicate(),"rates_version":rates_version,"meta":{},"fields":{}}
	for d in w["devices"]: out["meta"][d["id"]]=d["kind"]
	for f in r["fields"]:
		if not f is Dictionary or not f.get("in") is Dictionary or not f.get("out") is Dictionary or not f.get("heat") is Dictionary:
			return _result(false,null,"SEAL_INPUT_INVALID")
		var g: Dictionary=f["in"]
		var o: Dictionary=f["out"]
		var h: Dictionary=f["heat"]
		var small := {"g":{},"o":{},"h":{}}
		if typeof(g.get("field"))!=TYPE_STRING or not _copy_arrays(small["g"],g,["gas_ids","cu_ids","r_ids","s_ids","s_stock","s_cap","price_mC","net"]):
			return _result(false,null,"SEAL_INPUT_INVALID")
		if not _copy_arrays(small["o"],o,["gas_out","cu_sold","r_use","r_rp","s_ch","s_dis"]): return _result(false,null,"SEAL_INPUT_INVALID")
		for k in ["b0","gas","a"]:
			if typeof(o.get(k))!=TYPE_INT: return _result(false,null,"SEAL_INPUT_INVALID")
			small["o"][k]=o[k]
		if not _copy_arrays(small["h"],h,["ids","out","add_mH","cut_mH","wear_ms","cooled_mH","over_ms","heat_mH","life_ms","status","c_ids","c_cap","c_used","c_adj"]):
			return _result(false,null,"SEAL_INPUT_INVALID")
		out["fields"][g["field"]]=small
	return _result(true,out)


func publish(seal_result: Dictionary,origin: String,boundary: Dictionary) -> Dictionary:
	var sealed=seal_result.get("value")
	var error: String=seal_result.get("error","SEAL_INPUT_INVALID")
	if seal_result.get("ok",false):
		if not sealed is Dictionary or not sealed.get("fields") is Dictionary or not sealed.get("meta") is Dictionary or not sealed.get("configs") is Dictionary:
			error="SEAL_INPUT_INVALID"
		elif not origin in ["online","recovery"] or typeof(sealed.get("t"))!=TYPE_INT or sealed["t"]+1!=boundary["world_t"]:
			error="PUBLISH_ID_MISMATCH"
		else: error=""
	_published_boundary=boundary.duplicate()
	if not error.is_empty() or not seal_result.get("ok",false):
		_seal_error=error if not error.is_empty() else "SEAL_INPUT_INVALID"
		source={} # The product drops only the unavailable derived table, never the core ledger.
		return _result(false,null,_seal_error)
	sealed["source"]=origin
	sealed["publication_id"]=boundary["publication_id"]
	source=sealed
	_seal_error=""
	# Do not retain the previous global source/table; only a bounded last selected DTO can lag.
	if not hold_for_test: selected_cache={}
	return _result(true)


func cached_selected(w: Dictionary,fid: String,id: int,boundary: Dictionary):
	var d: Dictionary=World.device(w,id)
	var trusted: Dictionary=selected_cache.get("_trusted",{})
	if d.is_empty() or d["field"]!=fid or selected_cache.get("device_id")!=id or selected_cache.get("_field")!=fid or selected_cache.get("kind")!=d["kind"]: return null
	if trusted.get("epoch")!=boundary.get("epoch") or trusted.get("segment_id")!=boundary.get("segment_id"): return null
	var old: Dictionary=selected_cache.duplicate(true)
	old.erase("_field"); old.erase("_trusted")
	return old


static func _slots(data: Dictionary,keys: Array,i: int) -> bool:
	for key in keys:
		if not _array(data.get(key)) or i<0 or i>=data[key].size(): return false
	return true


func selected(cat,eco,w: Dictionary,fid: String,id: int,config: int,rates: int) -> Dictionary:
	if id==0: return _result(true)
	var d: Dictionary=World.device(w,id)
	if d.is_empty() or d["field"]!=fid: return _result(true)
	if not _seal_error.is_empty(): return _result(false,null,_seal_error)
	if fail_project_for_test: return _result(false,null,"PROJECT_UNAVAILABLE")
	if hold_for_test:
		var old=cached_selected(w,fid,id,_published_boundary)
		if old==null: return _result(true)
		old["completeness"]=completeness("stale")
		return _result(true,old)
	if source.is_empty() or not source["fields"].has(fid) or not source["meta"].has(id): return _result(true)
	if not source["fields"][fid] is Dictionary: return _result(false,null,"PROJECT_INPUT_INVALID")
	var f: Dictionary=source["fields"][fid]
	for key in ["g","o","h"]:
		if not f.get(key) is Dictionary: return _result(false,null,"PROJECT_INPUT_INVALID")
	var g: Dictionary=f["g"]; var o: Dictionary=f["o"]; var h: Dictionary=f["h"]
	var values := {}
	var kind: String=source["meta"][id]
	if not cat.kinds.has(kind) or kind!=d["kind"]: return _result(false,null,"PROJECT_INPUT_INVALID")
	var scope := "device"
	var i: int=-1
	match cat.kinds[kind]["role"]:
		"generator":
			if not _array(h.get("ids")): return _result(false,null,"PROJECT_INPUT_INVALID")
			i=h["ids"].find(id)
			if i<0: return _result(true)
			if not _slots(h,["out","add_mH","cut_mH","cooled_mH","heat_mH","wear_ms","over_ms","life_ms","status"],i): return _result(false,null,"PROJECT_INPUT_INVALID")
			values["out_mE"]=str(h["out"][i])
			for k in ["add_mH","cut_mH","cooled_mH","heat_mH"]: values[k]=str(h[k][i])
			for k in ["wear_ms","over_ms","life_ms","status"]: values[k]=h[k][i]
		"cooler":
			if not _array(h.get("c_ids")) or not _array(h.get("ids")): return _result(false,null,"PROJECT_INPUT_INVALID")
			i=h["c_ids"].find(id)
			if i<0: return _result(true)
			if not _slots(h,["c_cap","c_used","c_adj"],i) or not _array(h["c_adj"][i]): return _result(false,null,"PROJECT_INPUT_INVALID")
			var adj: Array=[]
			for gi in h["c_adj"][i]:
				if typeof(gi)!=TYPE_INT or gi<0 or gi>=h["ids"].size(): return _result(false,null,"PROJECT_INPUT_INVALID")
				adj.append(h["ids"][gi])
			values={"cap_mH":str(h["c_cap"][i]),"used_mH":str(h["c_used"][i]),"remaining_mH":str(h["c_cap"][i]-h["c_used"][i]),"adjacent_generator_ids":adj}
		"storage":
			if not _array(g.get("s_ids")): return _result(false,null,"PROJECT_INPUT_INVALID")
			i=g["s_ids"].find(id)
			if i<0: return _result(true)
			if not _slots(g,["s_stock","s_cap"],i) or not _slots(o,["s_ch","s_dis"],i): return _result(false,null,"PROJECT_INPUT_INVALID")
			values={"stock_before_mE":str(g["s_stock"][i]),"stock_after_mE":str(g["s_stock"][i]+o["s_ch"][i]-o["s_dis"][i]),"cap_mE":str(g["s_cap"][i]),"charge_mE":str(o["s_ch"][i]),"discharge_mE":str(o["s_dis"][i])}
		"customer":
			var c: int=eco.klass[kind]
			if not _slots(g,["cu_ids","price_mC"],c) or not _slots(o,["cu_sold"],c) or not _array(g["cu_ids"][c]) or not _array(o["cu_sold"][c]): return _result(false,null,"PROJECT_INPUT_INVALID")
			i=g["cu_ids"][c].find(id)
			if i<0: return _result(true)
			if i>=o["cu_sold"][c].size(): return _result(false,null,"PROJECT_INPUT_INVALID")
			values={"class":["resident","commercial","industrial"][c],"delivered_mE":str(o["cu_sold"][c][i]),"income_uC":str(o["cu_sold"][c][i]*g["price_mC"][c])}
		"research":
			if not _array(g.get("r_ids")): return _result(false,null,"PROJECT_INPUT_INVALID")
			i=g["r_ids"].find(id)
			if i<0: return _result(true)
			if not _slots(o,["r_use","r_rp"],i): return _result(false,null,"PROJECT_INPUT_INVALID")
			values={"used_mE":str(o["r_use"][i]),"rp_uRP":str(o["r_rp"][i])}
		"network":
			var stage: int=eco.stage[kind]
			if not _slots(g,["net"],stage): return _result(false,null,"PROJECT_INPUT_INVALID")
			for key in ["a","b0","gas"]:
				if typeof(o.get(key))!=TYPE_INT: return _result(false,null,"PROJECT_INPUT_INVALID")
			scope="field"
			values={"field_stage":["N1","N2","N3","N4"][stage],"field_capacity_mE":str(g["net"][stage]),"field_delivered_mE":str(o["a"] if stage==3 else o["b0"]+o["gas"])}
	var status := "valid" if source["configs"].get(fid,-1)==config and source["rates_version"]==rates else "stale"
	var result := {"device_id":id,"kind":kind,"sample_t":source["t"],"source":source["source"],"publication_id":source["publication_id"],"config_version":source["configs"].get(fid,0),"rates_version":source["rates_version"],"scope":scope,"values":values,"completeness":completeness(status)}
	selected_cache=result.duplicate(true)
	selected_cache["_field"]=fid
	selected_cache["_trusted"]=_published_boundary.duplicate()
	return _result(true,result)
