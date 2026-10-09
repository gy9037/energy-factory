extends "res://src/p3_main.gd"
const GrowthSession=preload("res://src/p4_session.gd")
const NAMES={"g1":"基础机组","g2":"高载机组","cooler":"散热单元","seller":"售电站","battery":"储能柜","lab":"研究室"}
func create_session(location:String):return GrowthSession.new(location)
func _ready()->void:
	super._ready()
	translate_buttons(self)
	confirmation.get_ok_button().text="确认"
	confirmation.get_cancel_button().text="取消"
func translate_buttons(node:Node)->void:
	if node is Button:
		if node.text in NAMES:node.text=NAMES[node.text]
		elif node.text.begins_with("研究"):
			var key:String=node.text.trim_prefix("研究")
			if key in NAMES:node.text="研究"+NAMES[key]
			elif key=="auto":node.text="自动维护科技 60RP"
			elif key=="field_b":node.text="场地B科技 240RP"
	for child in node.get_children():translate_buttons(child)
func refresh()->void:
	if session==null or info==null:return
	super.refresh()
	var g:Dictionary=session.state.game
	var goal:="扩建场地A（300金币），然后建研究室"
	if g.expanded:goal="科研优先 → 自动维护60RP → 高载80RP → 储能40RP → 场地B240RP"
	if g.eligible_b:goal="启用场地B需600金币；场地A会继续运行"
	if g.active_b:goal="双场地并行经营：分别布局、维护，共享研究与金币"
	var offline:="本次无离线结算"
	if session.report.has("processed_seconds"):
		offline="离线处理%d秒，金币变化%.2f；超上限部分不再结算"%[session.report.processed_seconds,session.report.get("coins_delta",0)/1000.0]
	info.text="能源工厂 | 第%d轮 | 金币%.2f  研究%.2f | 场地%s | tick%d\n目标：%s\n%s"%[g.round,g.core.coins/1000.0,g.core.research/1000.0,"A" if field==0 else "B",g.core.ticks,goal,offline]
	var hot:=0
	for y in range(6):
		for x in range(6):
			var tile:Button=grid.get_child(y*6+x)
			tile.modulate=Color.WHITE
			for b in g.core.fields[field].buildings:
				if b.x!=x or b.y!=y:continue
				var condition:="运行" if not b.paused else "暂停"
				if b.damage=="normal_expired":condition="寿命耗尽：请维修"
				if b.damage=="heat_broken":condition="热损坏：须手动维修"
				var repair:Dictionary=g.repairs.get(str(int(b.id)),{})
				if not repair.is_empty():condition="维修剩余%d秒"%repair.left
				if b.heat>60000:hot+=1;tile.modulate=Color(1,.45,.3)
				tile.text="%s #%d\n耐久%d 温度%.1f\n%s"%[NAMES[b.kind],b.id,b.durability,b.heat/1000.0,condition]
	if hot>0:notice.text+="\n警告：超温仍发电并快速损耗；暂停后残热仍可能损坏！"
	if g.bankrupt:notice.text+="\n本轮破产：等待确认重开；科技与研究保留。"
	if g.aid>0:notice.text+="\n本轮救助已使用，下一次合格资金困境将破产。"
	if not session.settlement.is_empty():notice.text="正在逐秒结算离线：%d/%d；操作等待提交"%[session.settlement.processed,session.settlement.steps]
