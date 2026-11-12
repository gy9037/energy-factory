extends "res://src/formal/model/operating_step.gd"
## Transparent test observer, one super call, no artificial job/cache/model result.
var read_calls: Dictionary={}
var read_copied: Array=[]

func adopt(previous) -> bool:
	for row in previous.get_script().get_script_property_list():
		if int(row["usage"]) & PROPERTY_USAGE_CATEGORY: continue
		var key: String=row["name"]; var v=previous.get(key)
		set(key,v.duplicate(true) if v is Dictionary or v is Array else v); read_copied.append(key)
	for key in read_copied:
		if get(key)!=previous.get(key): return false
	return true

func mark(name_: String) -> void:
	read_calls[name_]=read_calls.get(name_,0)+1

func step(cat,eco,w: Dictionary) -> Dictionary:
	mark("step"); return super.step(cat,eco,w)

func begin(cat,eco,w: Dictionary) -> void:
	mark("begin"); super.begin(cat,eco,w)

func advance(deadline_us: int) -> Dictionary:
	mark("advance"); return super.advance(deadline_us)

func assess(cat,eco,w: Dictionary,income: int) -> Dictionary:
	mark("assess"); return super.assess(cat,eco,w,income)

func repair_probe(cat,eco,w: Dictionary,id: int) -> Dictionary:
	mark("repair_probe"); return super.repair_probe(cat,eco,w,id)

func future_sale(cat,eco,w: Dictionary) -> Dictionary:
	mark("future_sale"); return super.future_sale(cat,eco,w)

func discard() -> void:
	mark("discard"); super.discard()

func _collect(j: Dictionary) -> void:
	mark("_collect"); super._collect(j)

func _post(j: Dictionary) -> void:
	mark("_post"); super._post(j)

func _decide(j: Dictionary,sale: bool) -> void:
	mark("_decide"); super._decide(j,sale)

func _aid(j: Dictionary) -> Dictionary:
	mark("_aid"); return super._aid(j)
