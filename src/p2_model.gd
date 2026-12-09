class_name RecoveryModel
extends RefCounted
const Base=preload("res://src/p1_model.gd")
const TECH_COST={"auto":60000,"field_b":240000}

static func initial()->Dictionary:
	return {"core":Base.initial(),"round":1,"aid":0,"bankrupt":false,"eligible_b":false,"active_b":false,"expanded":false,"auto":[false,false],"repairs":{},"expired":{},"events":[]}

static func valid(s:Variant)->bool:
	if not s is Dictionary or s.size()!=11 or not Base.valid(s.get("core")):return false
	if not Base.integer(s.get("round")) or s.round<1 or not Base.integer(s.get("aid"),1):return false
	for k in ["bankrupt","eligible_b","active_b","expanded"]:
		if not s.get(k) is bool:return false
	if s.active_b and not s.eligible_b:return false
	if not s.active_b and (not s.core.fields[1].buildings.is_empty() or s.core.fields[1].stored!=0):return false
	if not s.get("auto") is Array or s.auto.size()!=2 or not s.auto[0] is bool or not s.auto[1] is bool:return false
	if not s.get("repairs") is Dictionary or not s.get("expired") is Dictionary or not s.get("events") is Array:return false
	var generator_ids:Dictionary={}
	for fi in range(2):
		for b in s.core.fields[fi].buildings:
			if fi==0 and not s.expanded and b.x>=4:return false
			if b.kind in ["g1","g2"]:generator_ids[str(int(b.id))]=b
	for key in s.repairs:
		if not key is String or not generator_ids.has(key):return false
		var r:Variant=s.repairs[key]
		if not r is Dictionary or r.size()!=4 or not Base.integer(r.get("field"),1) or not Base.integer(r.get("left"),10) or r.left<1 or not r.get("hot") is bool or not r.get("paused") is bool:return false
		var b:=find(s.core,int(r.field),int(key))
		if b.is_empty() or b.kind not in ["g1","g2"] or not b.paused:return false
		if r.hot and b.damage!="heat_broken":return false
		if not r.hot and (b.damage=="heat_broken" or r.left>5):return false
	for key in s.expired:
		if not (key is String or key is StringName) or not Base.integer(s.expired[key]):return false
		if key=="auto_unlocked":
			if s.expired[key]!=0:return false
		elif not generator_ids.has(key) or generator_ids[key].damage!="normal_expired" or s.expired[key]>s.core.ticks:return false
	if not s.expired.has("auto_unlocked") and (s.auto[0] or s.auto[1]):return false
	for event in s.events:
		if not event is String or event.length()>200:return false
	return s.events.size()<=20

static func find(core:Dictionary,fi:int,id:int)->Dictionary:
	for b in core.fields[fi].buildings:
		if int(b.id)==id:return b
	return {}

static func repair_cost(b:Dictionary)->int:
	return (50000 if b.kind=="g1" else 175000) if b.damage=="heat_broken" else (20000 if b.kind=="g1" else 60000)

static func start_repair(s:Dictionary,fi:int,id:int)->bool:
	var b:=find(s.core,fi,id);var key:=str(id)
	if b.is_empty() or b.kind not in ["g1","g2"] or s.repairs.has(key) or b.durability==300:return false
	var price:=repair_cost(b)
	if s.core.coins<price:return false
	s.core.coins-=price
	s.repairs[key]={"field":fi,"left":10 if b.damage=="heat_broken" else 5,"hot":b.damage=="heat_broken","paused":b.paused}
	b.paused=true
	return true

static func command(state:Dictionary,cmd:Dictionary)->Dictionary:
	var s:Dictionary=state.duplicate(true);var action:String=cmd.get("action","")
	if action=="restart":
		if cmd.get("confirmed")!=true:return {"ok":false,"state":state,"reason":"重开需确认"}
		var fresh:=initial();fresh.core.tech=s.core.tech.duplicate();fresh.core.research=s.core.research;fresh.eligible_b=s.eligible_b;fresh.round=s.round+1
		# Extra P2 tech is stored separately from P1 validator's technology array.
		fresh.events=["新一轮：场地启用与扩建需重新投资"]
		fresh.auto=[false,false];fresh.core["tech"]=s.core.tech.duplicate()
		if s.expired.has("auto_unlocked"):fresh.expired.auto_unlocked=0
		return {"ok":true,"state":fresh}
	if s.bankrupt:return {"ok":false,"state":state,"reason":"本轮已破产，请确认重开"}
	if action=="research" and cmd.get("kind") in TECH_COST:
		var k:String=cmd.kind
		if (k=="auto" and s.expired.has("auto_unlocked")) or (k=="field_b" and s.eligible_b) or s.core.research<TECH_COST[k]:return {"ok":false,"state":state,"reason":"科研不足或已解锁"}
		s.core.research-=TECH_COST[k]
		if k=="auto":s.expired.auto_unlocked=0
		else:s.eligible_b=true
		return {"ok":true,"state":s}
	var fi:Variant=cmd.get("field",0)
	if not Base.integer(fi,1):return {"ok":false,"state":state,"reason":"场地无效"}
	if action=="activate":
		if not s.eligible_b or s.active_b or s.core.coins<600000:return {"ok":false,"state":state,"reason":"场地启用条件不足"}
		s.core.coins-=600000;s.active_b=true;return {"ok":true,"state":s}
	if action=="expand":
		if s.expanded or s.core.coins<300000:return {"ok":false,"state":state,"reason":"扩建条件不足"}
		s.core.coins-=300000;s.expanded=true;return {"ok":true,"state":s}
	if int(fi)==1 and not s.active_b:return {"ok":false,"state":state,"reason":"场地B未启用"}
	if action=="auto":
		if not s.expired.has("auto_unlocked"):return {"ok":false,"state":state,"reason":"自动维护科技未解锁"}
		s.auto[int(fi)]=not s.auto[int(fi)];return {"ok":true,"state":s}
	var id:int=int(cmd.get("id",-1));var b:=find(s.core,int(fi),id)
	if action=="repair":
		if b.is_empty() or (b.damage=="heat_broken" and cmd.get("confirmed")!=true):return {"ok":false,"state":state,"reason":"热损坏维修需手动确认"}
		if not start_repair(s,int(fi),id):return {"ok":false,"state":state,"reason":"不可维修、已维修或金币不足"}
		return {"ok":true,"state":s}
	if action=="device_pause" and s.repairs.has(str(id)):return {"ok":false,"state":state,"reason":"维修中不能切换运行"}
	if action=="build" and int(fi)==0 and not s.expanded and int(cmd.get("x",0))>=4:return {"ok":false,"state":state,"reason":"右侧两列需扩建"}
	if action=="move" and int(fi)==0 and not s.expanded and int(cmd.get("x",0))>=4:return {"ok":false,"state":state,"reason":"未扩建格"}
	var refund:=0
	if action=="remove" and not b.is_empty():refund=int(Base.COST[b.kind])*int(b.durability)/3000
	var result:=Base.command(s.core,cmd)
	if not result.ok:return {"ok":false,"state":state,"reason":result.reason}
	s.core=result.state
	if action=="remove":s.core.coins+=refund;s.repairs.erase(str(id));s.expired.erase(str(id))
	return {"ok":true,"state":s}

static func candidates(s:Dictionary)->Array:
	var list:Array=[]
	for fi in range(2):
		if fi==1 and not s.active_b:continue
		var f:Dictionary=s.core.fields[fi]
		for b in f.buildings:
			if b.damage=="normal_expired" and not s.repairs.has(str(int(b.id))):
				list.append({"field":fi,"id":int(b.id),"when":int(s.expired.get(str(int(b.id)),s.core.ticks)),"cost":repair_cost(b)})
	list.sort_custom(func(a,b):return a.when<b.when if a.when!=b.when else (a.field<b.field if a.field!=b.field else a.id<b.id))
	return list

static func sale_restored(s:Dictionary,c:Dictionary)->bool:
	var f:Dictionary=s.core.fields[c.field];var b:=find(s.core,c.field,c.id)
	if f.paused or b.paused or b.heat>60000:return false
	var sell:=0;var research:=0
	for x in f.buildings:
		if x.kind=="seller":sell+=Base.quantity(f,"seller",20000)
		if x.kind=="lab":research+=Base.quantity(f,"lab",2000)
	var power:=Base.quantity(f,b.kind,10000 if b.kind=="g1" else 30000)
	return sell>0 and (f.priority=="sale" or power>research)

static func step(state:Dictionary)->Dictionary:
	if state.bankrupt:return state.duplicate(true)
	var s:Dictionary=state.duplicate(true)
	var previous:Dictionary=s.core.duplicate(true)
	s.core=Base.step(s.core)
	for fi in range(2):
		for b in s.core.fields[fi].buildings:
			var key:=str(int(b.id));var old:=find(previous,fi,int(b.id))
			if b.damage=="normal_expired" and old.damage=="none":s.expired[key]=s.core.ticks
	var repair_keys:Array=s.repairs.keys();repair_keys.sort()
	for key in repair_keys:
		var repair:Dictionary=s.repairs[key]
		var current:=find(s.core,int(repair.field),int(key))
		# Residual heat can destroy an in-progress normal repair. Never silently
		# convert that manual-only damage into an automatic normal repair completion.
		if current.is_empty() or (not repair.hot and current.damage=="heat_broken"):
			s.repairs.erase(key);s.expired.erase(key)
			continue
		repair.left-=1
		if repair.left<=0:
			var b:=find(s.core,int(repair.field),int(key))
			if not b.is_empty():
				b.durability=300;b.damage="none";b.paused=true if repair.hot else repair.paused
			s.repairs.erase(key);s.expired.erase(key)
	if s.expired.has("auto_unlocked"):
		for c in candidates(s):
			if s.auto[c.field]:start_repair(s,c.field,c.id)
	var income:=0
	for f in s.core.fields:income+=int(f.flow.get("sold",0))
	if income>0 or not s.repairs.is_empty():return s
	# Any operable generator means zero income is not solely normal expiry.
	for f in s.core.fields:
		for b in f.buildings:
			if b.kind in ["g1","g2"] and b.damage=="none":return s
	var eligible:Array=[]
	for c in candidates(s):
		if sale_restored(s,c):eligible.append(c)
	eligible.sort_custom(func(a,b):return a.cost<b.cost if a.cost!=b.cost else (a.field<b.field if a.field!=b.field else a.id<b.id))
	if eligible.is_empty() or s.core.coins>=eligible[0].cost:return s
	if s.aid==1:s.bankrupt=true;s.events.append("第二次正常维护资金困境：本轮破产，等待手动确认重开")
	else:
		var c:Dictionary=eligible[0];var grant:int=c.cost-int(s.core.coins);s.core.coins+=grant;s.aid=1;start_repair(s,c.field,c.id);s.events.append("救助补差额 %d，修理正常耗尽机组 #%d"%[grant,c.id])
	while s.events.size()>20:s.events.pop_front()
	return s
