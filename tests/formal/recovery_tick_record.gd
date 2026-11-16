extends RefCounted
## Test evidence only: re-express the actual sparse cells in the former full packet
## shape for unchanged oracle/log assertions. No validity recomputation or core call.
const O=preload("res://src/formal/session/observations.gd")
static func packet(serial:int,w:Dictionary,r:Dictionary,before:Dictionary,es:Array,compact:Dictionary,fields:Dictionary,valid:bool)->Dictionary:
	var cash:Dictionary=O.zeros()
	for key in compact.cells:
		cash[O.SCOPES[int(key)/O.KINDS.size()]][O.KINDS[int(key)%O.KINDS.size()]]=compact.cells[key]
	return {"source":"recovery","t_begin":r["t"],"t_end":r["t"]+1,"serial":serial,"cash":cash,
		"events":es,"opening":before.duplicate(),"closing":O.balance(w),"valid":valid,"fields":fields,"sealed":{},"config_fields":[],"research":false,"phase":r["phase"]}
