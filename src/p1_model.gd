class_name EnergyModel
extends RefCounted

const SCALE := 1000
const LIMIT := 1000000000000
const TYPES := ["g1", "g2", "cooler", "seller", "battery", "lab"]
const COST := {"g1":100000,"g2":350000,"cooler":80000,"seller":100000,"battery":150000,"lab":150000}
const TECH := {"g2":20000,"battery":10000}

static func initial() -> Dictionary:
	var fields: Array = []
	for name in ["A", "B"]:
		fields.append({"id":name,"priority":"sale","paused":false,"stored":0,"levels":{},"buildings":[],"flow":{}})
	return {"ticks":0,"coins":500000,"research":0,"tech":[],"next_id":1,"fields":fields}

static func integer(v: Variant, maximum: int = LIMIT) -> bool:
	return (v is int or v is float) and is_finite(float(v)) and float(v) == floor(float(v)) and v >= 0 and v <= maximum

static func valid_cell(field: int, x: int, y: int) -> bool:
	return x >= 0 and x < 6 and y >= 0 and y < (4 if field == 0 else 6) and not (field == 1 and x in [2,3] and y in [2,3])

static func valid(s: Variant) -> bool:
	if not s is Dictionary or s.size() != 6: return false
	for k in ["ticks","coins","research","next_id"]:
		if not integer(s.get(k)): return false
	if s.next_id < 1 or not s.get("tech") is Array or not s.get("fields") is Array or s.fields.size() != 2: return false
	var tech_seen: Array = []
	for t in s.tech:
		if t not in TECH or t in tech_seen: return false
		tech_seen.append(t)
	var ids: Array = []
	for fi in range(2):
		var f: Variant = s.fields[fi]
		if not f is Dictionary or f.get("id") != ["A","B"][fi] or f.get("priority") not in ["sale","research"] or not f.get("paused") is bool: return false
		if not integer(f.get("stored")) or not f.get("levels") is Dictionary or not f.get("buildings") is Array or not f.get("flow") is Dictionary: return false
		if not f.flow.is_empty():
			if f.flow.size()!=7:return false
			for key in ["produced","discharged","sold","researched","charged","wasted","stored"]:
				if not integer(f.flow.get(key)):return false
		for kind in f.levels:
			if kind not in TYPES or not integer(f.levels[kind],1): return false
		if f.buildings.size() > 36: return false
		var cells: Array = []
		for b in f.buildings:
			if not b is Dictionary or b.size() != 8: return false
			if not integer(b.get("id")) or b.id < 1 or b.id >= s.next_id or b.id in ids or b.get("kind") not in TYPES: return false
			if not integer(b.get("x"),5) or not integer(b.get("y"),5) or not valid_cell(fi,int(b.x),int(b.y)): return false
			var cell := int(b.y)*6+int(b.x)
			if cell in cells or not integer(b.get("heat")) or not integer(b.get("durability"),300) or not b.get("paused") is bool: return false
			if b.get("damage") not in ["none","normal_expired","heat_broken"]: return false
			if (b.durability == 0) != (b.damage != "none"): return false
			if b.kind not in ["g1","g2"] and (b.heat != 0 or b.durability != 300 or b.damage != "none"): return false
			if b.kind in TECH and b.kind not in s.tech: return false
			cells.append(cell); ids.append(b.id)
		if f.stored > capacity(f): return false
	return true

static func quantity(f: Dictionary, kind: String, base: int) -> int:
	return base * (5 if int(f.levels.get(kind,0)) == 1 else 4) / 4

static func capacity(f: Dictionary) -> int:
	var total := 0
	for b in f.buildings:
		if b.kind == "battery": total += quantity(f,"battery",600000)
	return total

static func command(state: Dictionary, cmd: Dictionary) -> Dictionary:
	var s: Dictionary = state.duplicate(true)
	var action: String = cmd.get("action","")
	if action == "research":
		var kind: String = cmd.get("kind","")
		if kind not in TECH or kind in s.tech or s.research < TECH[kind]: return {"ok":false,"state":state,"reason":"科研点不足或已解锁"}
		s.research -= TECH[kind];s.tech.append(kind);return {"ok":true,"state":s}
	var fi: Variant = cmd.get("field",-1)
	if not integer(fi,1): return {"ok":false,"state":state,"reason":"未知场地"}
	var f: Dictionary = s.fields[int(fi)]
	if action == "priority":
		if cmd.get("value") not in ["sale","research"]: return {"ok":false,"state":state,"reason":"未知优先级"}
		f.priority=cmd.value
	elif action == "field_pause": f.paused=not f.paused
	elif action == "upgrade":
		var kind: String = cmd.get("kind","")
		if kind not in TYPES or int(f.levels.get(kind,0)) != 0 or s.coins < COST[kind]*2: return {"ok":false,"state":state,"reason":"金币不足或已升级"}
		if kind in TECH and kind not in s.tech: return {"ok":false,"state":state,"reason":"科技未解锁"}
		s.coins-=COST[kind]*2;f.levels[kind]=1
	elif action == "build" or action == "move":
		var x: Variant = cmd.get("x",-1);var y: Variant = cmd.get("y",-1)
		if not integer(x,5) or not integer(y,5) or not valid_cell(int(fi),int(x),int(y)): return {"ok":false,"state":state,"reason":"不可建格"}
		for b in f.buildings:
			if b.x==x and b.y==y:return {"ok":false,"state":state,"reason":"格位占用"}
		if action == "build":
			var kind: String = cmd.get("kind","")
			if kind not in TYPES or s.coins<COST[kind] or s.next_id>=LIMIT:return {"ok":false,"state":state,"reason":"金币不足或类型无效"}
			if kind in TECH and kind not in s.tech:return {"ok":false,"state":state,"reason":"科技未解锁"}
			f.buildings.append({"id":s.next_id,"kind":kind,"x":int(x),"y":int(y),"heat":0,"durability":300,"paused":false,"damage":"none"})
			s.next_id+=1;s.coins-=COST[kind]
		else:
			var found := false
			for b in f.buildings:
				if b.id==cmd.get("id"):
					b.x=int(x);b.y=int(y);found=true
			if not found:return {"ok":false,"state":state,"reason":"设备不存在"}
	elif action == "device_pause" or action == "remove":
		var found := false
		for b in f.buildings.duplicate():
			if b.id==cmd.get("id"):
				if action=="device_pause":
					if b.kind not in ["g1","g2"]:return {"ok":false,"state":state,"reason":"仅发电设备可暂停"}
					b.paused=not b.paused
				else:f.buildings.erase(b)
				found=true
		if not found:return {"ok":false,"state":state,"reason":"设备不存在"}
		f.stored=mini(int(f.stored),capacity(f))
	else:return {"ok":false,"state":state,"reason":"未知操作"}
	return {"ok":true,"state":s}

static func apportion(amount: int, weights: Dictionary) -> Dictionary:
	var keys: Array = weights.keys();keys.sort()
	var sum := 0
	for k in keys:sum+=int(weights[k])
	var result: Dictionary={};var remainders: Array=[];var used:=0
	for k in keys:
		var part: int = 0 if sum==0 else amount*int(weights[k])/sum
		result[k]=part;used+=part
		remainders.append({"id":k,"r":0 if sum==0 else amount*int(weights[k])%sum})
	remainders.sort_custom(func(a,b): return a.r>b.r if a.r!=b.r else a.id<b.id)
	for i in range(amount-used):result[remainders[i].id]+=1
	return result

static func cooling(demand: Dictionary, coolers: Array) -> Dictionary:
	var remaining: Dictionary=demand.duplicate(true);var caps: Dictionary={};var links: Dictionary={};var removed: Dictionary={}
	for k in demand:removed[k]=0
	for c in coolers:caps[c.id]=int(c.capacity);links[c.id]=c.targets
	var ids: Array=caps.keys();ids.sort()
	while true:
		var proposals: Dictionary={};var changed:=0
		for cid in ids:
			var weights: Dictionary={};var total:=0
			for target in links[cid]:
				if remaining.get(target,0)>0:weights[target]=remaining[target];total+=int(remaining[target])
			if total>0 and caps[cid]>0:
				var share:=apportion(mini(int(caps[cid]),total),weights)
				for target in share:
					if not proposals.has(target):proposals[target]={}
					proposals[target][cid]=share[target]
		for target in proposals:
			var total:=0
			for cid in proposals[target]:total+=int(proposals[target][cid])
			var accepted:=apportion(mini(total,int(remaining[target])),proposals[target])
			for cid in accepted:
				var n:int=accepted[cid];caps[cid]-=n;remaining[target]-=n;removed[target]+=n;changed+=n
		if changed==0:break
	return removed

static func route_energy(produced:int, stored:int, cap:int, charge:int, discharge:int, sale:int, research:int, priority:String) -> Dictionary:
	var drawn:=mini(stored,mini(discharge,maxi(0,sale+research-produced)))
	var available:=produced+drawn
	var sold:=0;var studied:=0
	if priority=="sale":sold=mini(sale,available);studied=mini(research,available-sold)
	else:studied=mini(research,available);sold=mini(sale,available-studied)
	var surplus:=available-sold-studied
	var charged:=mini(surplus,mini(charge,cap-stored+drawn))
	return {"produced":produced,"discharged":drawn,"sold":sold,"researched":studied,"charged":charged,"wasted":surplus-charged,"stored":stored-drawn+charged}

static func step(state: Dictionary) -> Dictionary:
	var s: Dictionary=state.duplicate(true)
	s.ticks+=1
	for f in s.fields:
		var produced:=0;var sale:=0;var research:=0;var charge:=0;var discharge:=0
		var demand: Dictionary={};var coolers:Array=[]
		for b in f.buildings:
			if b.kind in ["g1","g2"]:
				if b.damage=="none" and not b.paused and not f.paused:
					produced+=quantity(f,b.kind,10000 if b.kind=="g1" else 30000)
					b.heat=mini(LIMIT,int(b.heat)+quantity(f,b.kind,4000 if b.kind=="g1" else 14000))
					b.durability=maxi(0,int(b.durability)-1)
				demand[int(b.id)]=int(b.heat)
			elif b.kind=="seller":sale+=quantity(f,"seller",20000)
			elif b.kind=="lab":research+=quantity(f,"lab",2000)
			elif b.kind=="battery":charge+=quantity(f,"battery",10000);discharge+=quantity(f,"battery",10000)
		for c in f.buildings:
			if c.kind=="cooler":
				var targets:Array=[]
				for b in f.buildings:
					if b.kind in ["g1","g2"] and abs(int(b.x)-int(c.x))+abs(int(b.y)-int(c.y))==1:targets.append(int(b.id))
				coolers.append({"id":int(c.id),"capacity":quantity(f,"cooler",10000),"targets":targets})
		var removed:=cooling(demand,coolers)
		for b in f.buildings:
			if b.kind in ["g1","g2"]:
				b.heat-=removed[int(b.id)]
				var overheated:bool=b.heat>60000
				if overheated:b.durability=maxi(0,int(b.durability)-10)
				if b.durability==0 and b.damage=="none":b.damage="heat_broken" if overheated else "normal_expired"
		f.flow=route_energy(produced,int(f.stored),capacity(f),charge,discharge,sale,research,f.priority)
		f.stored=f.flow.stored
		s.coins=mini(LIMIT,int(s.coins)+int(f.flow.sold)/10)
		s.research=mini(LIMIT,int(s.research)+int(f.flow.researched)/10)
	return s
