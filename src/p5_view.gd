extends RefCounted
# P5 display helpers. Pure reads of the P4 game state; nothing here mutates the model,
# the save, or decides buildability (that is always the real model's answer).
const Base=preload("res://src/p1_model.gd")
const Recovery=preload("res://src/p2_model.gd")
const Growth=preload("res://src/p4_model.gd")
const NAMES:={"g1":"基础机组","g2":"高载机组","cooler":"散热单元","seller":"售电站","battery":"储能柜","lab":"研究室"}
# Overheat rule used by p1_model.step (b.heat>60000). tests/p5_ui_runner.gd probes the real
# model to confirm this display constant matches the rule.
const OVERHEAT:=60000
const COLS:="ABCDEF"
const CELL:=Vector2(96,72)

static func rows(fi:int)->int:return 4 if fi==0 else 6
static func coord(x:int,y:int)->String:return "%s%d"%[COLS[x],y+1]
static func field_name(fi:int)->String:return "场地A" if fi==0 else "场地B"
static func generator(b:Dictionary)->bool:return b.kind in ["g1","g2"]

static func money(v:int)->String:
	var cents:int=(absi(v)+5)/10
	var whole:=str(cents/100);var out:=""
	while whole.length()>3:
		out=","+whole.substr(whole.length()-3)+out;whole=whole.substr(0,whole.length()-3)
	return ("-" if v<0 else "")+whole+out+".%02d"%(cents%100)

static func building_at(g:Dictionary,fi:int,x:int,y:int)->Dictionary:
	for b in g.core.fields[fi].buildings:
		if int(b.x)==x and int(b.y)==y:return b
	return {}

static func find(g:Dictionary,fi:int,id:int)->Dictionary:
	if id<0:return {}
	return Recovery.find(g.core,fi,id)

# Static mask shown on the map. Only p1_model.valid_cell and the P2 expansion rule are
# used; terrain art never contributes.
static func mask(g:Dictionary,fi:int,x:int,y:int)->String:
	if not Base.valid_cell(fi,x,y):return "blocked"
	if fi==0 and not g.expanded and x>=4:return "locked"
	return "open"

static func status(g:Dictionary,fi:int,b:Dictionary)->Dictionary:
	var rep:Dictionary=g.repairs.get(str(int(b.id)),{})
	var gen:=generator(b)
	var hot:bool=gen and int(b.heat)>OVERHEAT
	var s:={"tl":"","label":"","tone":"ink","detail":"运行中","hot":hot,"auto":false,"repair":rep}
	if not gen:s.detail="自动运行"+flow_note(g.core.fields[fi],b.kind)
	if not rep.is_empty():s.tl="repairing";s.label="维修中";s.tone="accent";s.detail="维修中"
	elif b.damage=="heat_broken":s.tl="heat_broken";s.label="热损坏";s.tone="danger";s.detail="热损坏 · 须手动确认维修"
	elif b.damage=="normal_expired":s.tl="expired";s.label="已耗尽";s.detail="寿命耗尽 · 维修后恢复"
	elif b.paused:s.tl="paused";s.detail="发电暂停（残热与冷却照常）"
	if s.label=="":
		if hot:s.label="超温";s.tone="warning"
		elif b.paused:s.label="暂停"
	if hot and s.tl!="repairing" and b.damage=="none":s.detail="超温 · "+overheat_note(g,fi,b)
	# A spec §4: "维修中" must not hide residual-heat risk. p1_model.step takes 10 durability per
	# tick from any generator above the line; a repair only resets durability when it completes.
	s.risk=""
	if hot and b.damage!="none":s.risk="残热超温："+overheat_note(g,fi,b)
	elif hot and not rep.is_empty():s.risk="残热超温：耐久仍在下降，降到 0 会变为热损坏并中断本次维修"
	s.auto=b.damage=="normal_expired" and rep.is_empty() and bool(g.auto[fi])
	return s

# p1_model.step has no natural cooling: heat above the line only falls through an orthogonally
# adjacent cooler, and every tick above it costs 10 durability. Without one, a stopped generator
# keeps losing durability until it is heat-broken, so the copy says which case applies. The loss
# stops at OVERHEAT itself (the rule is heat>60000), hence "60 或以下".
static func overheat_note(g:Dictionary,fi:int,b:Dictionary)->String:
	var cooled:=not cooling_partners(g,fi,b).is_empty();var line:=OVERHEAT/1000
	if b.damage!="none":
		return "降到 %d 或以下前修好，耐久仍会下降"%line if cooled else "无相邻散热，修好后仍会损坏"
	if not b.paused and not g.core.fields[fi].paused:
		return "仍在发电并快速损耗；"+("暂停后由相邻散热降温" if cooled else "无相邻散热，暂停也不会降温")
	return "已暂停，相邻散热降温中，降到 %d 或以下前仍会损耗"%line if cooled else "已暂停但无相邻散热，温度不会下降，将损耗至热损坏"

# A3: what the field's last tick gave this kind of device, from p1_model.route_energy. flow is a
# whole-field total (not per device), so the copy says 本场地; a tick is 1 s and coins / research
# grow by flow.sold/10 and flow.researched/10 per tick (p1_model.step).
static func flow_note(f:Dictionary,kind:String)->String:
	var fl:Dictionary=f.flow
	if fl.is_empty():return ""
	if kind=="lab":
		if int(fl.researched)>0:return " · 本场地研究点 +%s/秒"%money(int(fl.researched)/10)
		return " · 本期未获电（电力优先用于售电）" if f.priority=="sale" and int(fl.sold)>0 else " · 本期无可用电力"
	if kind=="seller":
		if int(fl.sold)>0:return " · 本场地售电 +%s 金币/秒"%money(int(fl.sold)/10)
		return " · 本期未获电（电力优先用于科研）" if f.priority=="research" and int(fl.researched)>0 else " · 本期无可用电力"
	if kind=="battery":
		if int(fl.charged)>0:return " · 本期充电（本场地有余电）"
		return " · 本场地本期放电补足用电" if int(fl.discharged)>0 else " · 本场地本期未充放电"
	return ""

# A6 (PM 2026-10-13): which finished offline reports get the result card. A normal offline
# result under 60 s of report.elapsed_ms (not processed_seconds, which a bankruptcy can cut
# short) is not shown; cap reached, clock moved back, bankruptcy and any net loss always are.
const RESULT_MIN_MS:=60000
static func offline_result_wanted(r:Dictionary)->bool:
	if String(r.get("kind",""))!="offline":return false
	if bool(r.get("capped",false)) or bool(r.get("clock_backwards",false)) or bool(r.get("bankrupt",false)):return true
	if int(r.get("coins_delta",0))<0 or int(r.get("research_delta",0))<0:return true
	return int(r.get("elapsed_ms",0))>=RESULT_MIN_MS

# The card's lines, read only from the report p3_model.finish_settlement produced: processed
# seconds as processed (never accepted_ms or the cap), this report's own cap, and the net
# changes of coins and research (always shown, 0 included; "变化", not income).
static func offline_result(r:Dictionary)->Dictionary:
	var notes:=[]
	if bool(r.get("bankrupt",false)):notes.append("本轮已破产，需确认重开；未处理部分未继续模拟")
	if bool(r.get("clock_backwards",false)):notes.append("系统时间早于上次保存，本次未补算")
	if bool(r.get("capped",false)):notes.append("离线时长超过本次上限，超过上限部分不再结算")
	return {"main":"实际处理 %d 秒 · 本次上限 %s"%[int(r.get("processed_seconds",0)),span(int(r.get("cap",0)))],
		"coins":"金币变化 %s"%signed(int(r.get("coins_delta",0))),"research":"研究点变化 %s"%signed(int(r.get("research_delta",0))),
		"notes":notes,"danger":bool(r.get("bankrupt",false))}

static func signed(v:int)->String:return ("+" if v>0 else "")+money(v)

# Seconds as 小时 / 分 / 秒, dropping zero parts ("8 小时", "1 小时 30 分", "45 秒").
static func span(sec:int)->String:
	var parts:=[]
	if sec>=3600:parts.append("%d 小时"%(sec/3600))
	if sec%3600>=60:parts.append("%d 分"%(sec%3600/60))
	if sec%60>0 or parts.is_empty():parts.append("%d 秒"%(sec%60))
	return " ".join(parts)

# Facts for an in-progress repair, all read from the model: X = repairs[id].left (as stored),
# T = repair_total (the rule's own duration), cost = p2_model.repair_cost of the device (its
# damage does not change until completion, so this is what start_repair charged).
static func repair_info(g:Dictionary,fi:int,b:Dictionary)->Dictionary:
	var rep:Dictionary=g.repairs.get(str(int(b.id)),{})
	if rep.is_empty():return {}
	return {"left":int(rep.left),"total":repair_total(g,fi,int(b.id)),"cost":Recovery.repair_cost(b),"hot":bool(rep.hot),"paused_before":bool(rep.paused)}

# Orthogonally adjacent partners for the real cooling rule (|dx|+|dy|==1, same field).
static func cooling_partners(g:Dictionary,fi:int,b:Dictionary)->Array:
	var list:=[]
	var want:Array=["cooler"] if generator(b) else (["g1","g2"] if b.kind=="cooler" else [])
	if want.is_empty():return list
	for o in g.core.fields[fi].buildings:
		if o.kind in want and absi(int(o.x)-int(b.x))+absi(int(o.y)-int(b.y))==1:list.append(o)
	return list

static func side_name(b:Dictionary,o:Dictionary)->String:
	var d:=Vector2i(int(o.x)-int(b.x),int(o.y)-int(b.y))
	return {Vector2i(-1,0):"左侧",Vector2i(1,0):"右侧",Vector2i(0,-1):"上方",Vector2i(0,1):"下方"}.get(d,"相邻")

# U-07: who shares a cooler. Each adjacent cooler of a generator, with how many generators it
# serves (the same |dx|+|dy|==1 rule p1_model.step uses); its capacity is split in proportion
# to their heat (p1_model.cooling). A description only: no allocation is computed here.
static func cooling_text(g:Dictionary,fi:int,b:Dictionary)->String:
	var cap:=num(Base.quantity(g.core.fields[fi],"cooler",RATED.cooler[0]))
	var parts:=[];var shared:=false
	if generator(b):
		for o in cooling_partners(g,fi,b):
			var n:=cooling_partners(g,fi,o).size();shared=shared or n>1
			parts.append("%s（%s）"%[side_name(b,o),"独享 %s/秒"%cap if n==1 else "%d 台共享 %s/秒"%[n,cap]])
		if parts.is_empty():return "相邻散热：无（散热单元需上下左右相邻）"
		return "相邻散热："+"、".join(parts)+(" · 共享时按各机热量比例分配" if shared else "")
	for o in cooling_partners(g,fi,b):parts.append(side_name(b,o))
	if parts.is_empty():return "为相邻机组散热：无相邻发电机组"
	return "为相邻机组散热："+"、".join(parts)+("（%d 台共享本台）"%parts.size() if parts.size()>1 else "（独享本台）")

# U-04 / U-09 / U-10 (PM triage 2026-10-14 §3). Base per-device figures of p1_model.step, in
# 1/1000 game units per tick (1 tick = 1 s): g1/g2 [power, heat], cooler [cooling], seller and
# lab [power drawn], battery [capacity, charge = discharge rate]. The field's type level is
# applied by p1_model.quantity itself; coins and research grow by sold/10 and researched/10.
# tests/p5_info_runner.gd steps the real model to confirm these match the rule.
const RATED:={"g1":[10000,4000],"g2":[30000,14000],"cooler":[10000],"seller":[20000],"lab":[2000],"battery":[600000,10000]}
const PER_UNIT:=10
const EFFECT:={"g1":"发电和产热","g2":"发电和产热","cooler":"散热量","seller":"售电吞吐（电价不变）","battery":"容量和充放电速率","lab":"用电上限"}
# PM triage §3 U-09 short text, plus the table's "不产生额外电能".
const BATTERY_ROLE:="满足售电和科研后，余电自动存入；发电不足时自动放电，仍按本场地优先级分配，可缓冲停机维修。容量和充放速率有限，充满后的余电仍会浪费。储能本身不产生电能。"

# 1/1000 units as a short decimal: 10000 -> "10", 12500 -> "12.5", 2500 -> "2.5".
static func num(v:int)->String:
	return ("%d.%03d"%[v/1000,v%1000]).rstrip("0").rstrip(".")

static func level(f:Dictionary,kind:String)->int:return int(f.levels.get(kind,0))

static func spec_text(f:Dictionary,kind:String)->String:
	var r:Array=RATED[kind];var q:=func(i:int)->int:return Base.quantity(f,kind,int(r[i]))
	match kind:
		"g1","g2":return "额定（每台）：发电 %s/秒 · 产热 %s/秒"%[num(q.call(0)),num(q.call(1))]
		"cooler":return "额定散热 %s/秒（每台）：按相邻机组当前热量比例分配，用不完的再分给仍有热量的相邻机组；机组只靠相邻散热单元降温"%num(q.call(0))
		"seller":return "额定（每台）：有电时最多售电 %s/秒，每单位 %s 金币（最多 %s 金币/秒）"%[num(q.call(0)),money(1000/PER_UNIT),money(q.call(0)/PER_UNIT)]
		"lab":return "额定（每台）：有电时最多用电 %s/秒，每单位得 %s 研究点（最多 %s/秒）"%[num(q.call(0)),money(1000/PER_UNIT),money(q.call(0)/PER_UNIT)]
		"battery":return "本柜额定：容量 %s · 充电、放电各最多 %s/秒"%[num(q.call(0)),num(q.call(1))]
	return ""

# Scope of the type upgrade (p1_model.command "upgrade" writes fields[fi].levels[kind] only):
# every device of this kind on this field, later ones included; the other field keeps its own
# level; durability is not restored. The factor is read from quantity, not written here.
static func level_text(f:Dictionary,fi:int,kind:String)->String:
	var other:=field_name(1-fi)
	if level(f,kind)==1:return "同类等级 1：本场地全部%s（含以后新建）%s已提升 %d%%；%s不受影响"%[NAMES[kind],EFFECT[kind],upgrade_percent(kind),other]
	return "同类等级 0：升级作用于本场地全部%s（含以后新建），%s提升 %d%%；%s不变%s"%[NAMES[kind],EFFECT[kind],upgrade_percent(kind),other,"；不恢复耐久" if generator({"kind":kind}) else ""]

# What the type level adds, read from p1_model.quantity (base*5/4 at level 1 -> 25).
static func upgrade_percent(kind:String)->int:
	return (Base.quantity({"levels":{kind:1}},kind,1000)-1000)/10

# Build preview (U-04): this field's level of the kind, short; spec_text already applies it.
static func level_short(f:Dictionary,kind:String)->String:
	if level(f,kind)==1:return "本场地同类等级 1：数值已含 +%d%%，新建同类同样生效"%upgrade_percent(kind)
	return "本场地同类等级 0（未升级）"

# U-08: what each locked research item still needs, in the real rules' own conditions:
# 自动维护 only RP (p2_model); 高载/储能 the 自动维护 tech and RP (p4_model); 场地B expansion, both
# techs (p4_model) and RP (p2_model); the offline cap 场地B *active* and RP (p3_model). Costs are
# the model constants the buttons show; the offline cost (inline in p3_model) and the activation
# price come from the caller's probes of the rule. Items already done or currently allowed are
# not listed; offline_cost<=0 means the cap is full. Returns [key, text] pairs, text being
# "未研究 X、Y · 未完成 Z · 研究点 x/y · 下一步：one next step" (the first unmet part's step).
# A condition is [name, met, step, group]; unmet names are listed under their group.
static func tech_needs(g:Dictionary,offline_cost:int,activate_price:String)->Array:
	var rp:=int(g.core.research);var auto:bool=g.expired.has("auto_unlocked");var tech:Array=g.core.tech
	var out:=[]
	var add:=func(key:String,quals:Array,cost:int)->void:
		var groups:={};var step:=""
		for q in quals:
			if q[1]:continue
			if not groups.has(q[3]):groups[q[3]]=[]
			groups[q[3]].append(q[0])
			if step=="":step=q[2]
		var parts:=[]
		for k in groups:parts.append("%s %s"%[k,"、".join(groups[k])])
		if rp<cost:
			parts.append("研究点 %s/%s"%[num(rp),num(cost)])
			if step=="":step="还差 %s 研究点"%num(cost-rp)
		if not parts.is_empty():out.append([key,"%s · 下一步：%s"%[" · ".join(parts),step]])
	var need_auto:=["自动维护",auto,"先研究自动维护","未研究"]
	if not auto:add.call("auto",[],int(Recovery.TECH_COST.auto))
	if not "g2" in tech:add.call("g2",[need_auto],int(Growth.PRICES.g2))
	if not "battery" in tech:add.call("battery",[need_auto],int(Growth.PRICES.battery))
	if not g.eligible_b:
		add.call("field_b",[["扩建场地A",bool(g.expanded),"先扩建场地A","未完成"],["高载机组","g2" in tech,"先研究高载机组","未研究"],
			["储能柜","battery" in tech,"先研究储能柜","未研究"]],int(Recovery.TECH_COST.field_b))
	if offline_cost>0:
		var act:Array=["启用场地B",bool(g.active_b),"先研究并启用场地B","未完成"]
		if g.eligible_b and not g.active_b:act=["场地B（已研究）",false,"在区域选择启用场地B（%s 金币）"%activate_price,"未启用"]
		add.call("offline",[act],offline_cost)
	return out

const TECH_NAMES:={"auto":"自动维护","g2":"高载机组","battery":"储能柜","field_b":"场地B","offline":"离线上限"}

# U-09: f.stored and f.flow are whole-field totals (p1_model.route_energy); there is no
# per-battery store, so this line is about the field, next to the battery's own rating.
static func storage_text(f:Dictionary)->String:
	var n:=0
	for b in f.buildings:n+=1 if b.kind=="battery" else 0
	var cap:=Base.capacity(f);var fl:Dictionary=f.flow;var stored:=int(f.stored)
	var s:="本场地储能（%d 柜合计）：已存 %s / %s"%[n,num(stored),num(cap)]
	if fl.is_empty():return s+" · 尚未运行"
	var parts:=[]
	if int(fl.charged)>0:parts.append("充电 %s/秒"%num(int(fl.charged)))
	if int(fl.discharged)>0:parts.append("放电 %s/秒"%num(int(fl.discharged)))
	if parts.is_empty():parts.append("未充放电")
	if int(fl.wasted)>0:parts.append("余电浪费 %s/秒（%s）"%[num(int(fl.wasted)),"已充满" if stored>=cap else "超出充电速率"])
	elif stored==0:parts.append("储量已空")
	return s+" · 上一秒"+"、".join(parts)

# Total repair seconds T for this device, read from the real rule by running
# p2_model.start_repair on a discarded copy (never on the live state).
static func repair_total(g:Dictionary,fi:int,id:int)->int:
	var probe:Dictionary=g.duplicate(true);var key:=str(id)
	probe.repairs.erase(key)
	var b:=Recovery.find(probe.core,fi,id)
	if b.is_empty() or not generator(b):return 0
	if int(b.durability)==300:b.durability=299
	probe.core.coins=Base.LIMIT
	if not Recovery.start_repair(probe,fi,id):return 0
	return int(probe.repairs[key].left)

# Cross-field alert list, ordered per A spec §4: save barrier first, then bankruptcy /
# heat damage, then overheat / funding risk, then ordinary expiry.
static func alerts(g:Dictionary,halted:bool)->Array:
	var list:=[]
	if halted:list.append({"rank":0,"tone":"danger","title":"尚未保存","text":"经营已暂停。旧档保留，请重试保存或导出最后确认快照。","field":-1,"id":0})
	if g.bankrupt:list.append({"rank":1,"tone":"danger","title":"本轮破产","text":"等待你确认重开。本轮不会自动重新开始。","field":-1,"id":0})
	for fi in range(2):
		if fi==1 and not g.active_b:continue
		for b in g.core.fields[fi].buildings:
			if not generator(b):continue
			var at:="%s %s %s"%[field_name(fi),coord(int(b.x),int(b.y)),NAMES[b.kind]]
			var repairing:bool=g.repairs.has(str(int(b.id)))
			var spot:="%s %s"%[coord(int(b.x),int(b.y)),NAMES[b.kind]]
			if b.damage=="heat_broken" and not repairing:list.append({"rank":1,"tone":"danger","title":"热损坏","text":at+" 须手动确认维修。","short":spot+" · 须手动确认维修","field":fi,"id":int(b.id)})
			if int(b.heat)>OVERHEAT:list.append({"rank":2,"tone":"warning","title":"超温","text":at+" "+overheat_note(g,fi,b)+"。","short":spot+(" · 耐久快速下降" if b.damage=="none" else " · 残热超温"),"field":fi,"id":int(b.id)})
			if b.damage=="normal_expired" and not repairing:list.append({"rank":3,"tone":"info","title":"寿命耗尽","text":at+" 停止发电，维修后恢复。","short":spot+" · 维修后恢复","field":fi,"id":int(b.id)})
	if g.aid>0 and not g.bankrupt:list.append({"rank":2,"tone":"warning","title":"本轮救助已使用","text":"下一次符合条件的维护资金困境将导致破产。","field":-1,"id":0})
	list.sort_custom(func(a,b):return a.rank<b.rank if a.rank!=b.rank else (a.field<b.field if a.field!=b.field else a.id<b.id))
	return list
