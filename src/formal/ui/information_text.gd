extends RefCounted
## Pure, exact formatting of the adopted DTO; no reconstructed flow or counterfactual revenue.
const Big = preload("res://src/formal/session/view_numbers.gd")
const Grid = preload("res://src/formal/ui/grid_basis.gd")
const Reasons = preload("res://src/formal/ui/reasons.gd")
const World = preload("res://src/formal/model/world.gd")
const Commands = preload("res://src/formal/model/commands.gd")
const KINDS := {"sale_income":"售电收入","repair_normal":"普通维修","repair_thermal":"热修","aid_grant":"救助补差","aid_repair":"救助即时维修","build":"购置","upgrade":"逐座升级","land":"土地","field_enable":"场地启用","layout_buy":"布局购买","layout_refund":"布局退款","single_sale_refund":"单座出售退款","research_gain":"科研产出","research_spend":"研究支出"}
const STATES := {"ready":"在线","recovering":"恢复计算中","halted":"保存故障","readonly":"只读","bankrupt":"本轮破产","boot":"加载中"}
const COMPLETE := {"valid":"有效","waiting":"待统计","stale":"实绩早于当前配置／计算中","gap":"统计断档，已重建基线","unavailable":"不可用"}
## R9b (A2-P2-02): player-facing words for the internal device status / repair kind values (display only).
const STATUS_WORD := {"ok":"正常","normal_expired":"寿命耗尽","heat_broken":"热损坏"}
const REPAIR_WORD := {"none":"无","normal":"普通维修","thermal":"热修"}
const SOURCE := {"online":"在线","recovery":"离线恢复","command":"即时操作"}


static func fmt(value,places: int) -> String:
	return "不适用" if value==null else Big.fixed(str(value),places)


static func average(value: String,n: int,places: int) -> String:
	if n==0: return "待统计"
	var q: String=Big.divide(value,n)
	if q=="0" and value!="0": return "<"+Big.fixed("1",places)
	return Big.fixed(q,places)


static func net(c: Dictionary) -> String:
	var n := "0"
	for k in ["sale_income","repair_normal","repair_thermal","aid_repair"]: n=Big.add(n,c[k])
	return n


static func cash(c: Dictionary) -> String:
	var lines: PackedStringArray=[]
	for k in KINDS:
		if c[k]!="0": lines.append(KINDS[k]+" "+Big.fixed(c[k],6)+(" 研究点" if k.begins_with("research_") else " 金币"))
	return "暂无事件" if lines.is_empty() else "；".join(lines)


## A single published-T market snapshot, distinct from latest_step history.
## The compiled table retains the original fixed JSON sun-factor strings.
static func market(v: Dictionary,eco) -> PackedStringArray:
	if v.get("current_config")==null or typeof(v.get("world_t"))!=TYPE_INT:
		return PackedStringArray(["固定市场：没有可信的已发布经营时点"])
	var t: int=v["world_t"]
	if v["current_config"].get("world_t")!=t:
		return PackedStringArray(["固定市场：配置时点不一致，暂不可用"])
	var index: int=eco.phase_index(t)
	if index<0: return PackedStringArray(["固定市场：时段不可用"])
	var current: Dictionary=eco.phases[index]
	var following: Dictionary=eco.phases[(index+1)%eco.phases.size()]
	var remaining: int=current["end_s"]-(eco.offset_s+t)%eco.cycle_s
	var lines: PackedStringArray=["固定市场快照 · 已发布配置 t=%d · %s（刷新前保留此时点；不含候选）" % [t,STATES.get(v["state"],v["state"])]]
	lines.append("当前时段：%s；下一确定时段：%s。" % [current["name"],following["name"]])
	for pair in [["当前固定价",current],["下一固定价",following]]:
		var prices: PackedStringArray=[]
		for i in 3:
			var digits: String=str(pair[1]["price_mC"][i]).pad_zeros(4)
			prices.append("%s %s.%s 金币/电量" % [["居民","商业","工业"][i],digits.substr(0,digits.length()-3),digits.substr(digits.length()-3)])
		lines.append(pair[0]+"："+ "；".join(prices)+"。")
	var sun: String=str(current["sun_factor"])
	var next_sun: String=str(following["sun_factor"])
	if sun.begins_with("."): sun="0"+sun
	if next_sun.begins_with("."): next_sun="0"+next_sun
	lines.append("日照系数：当前 %s；下一 %s（不是昼夜主题或设备实际出力）。" % [sun,next_sun])
	lines.append("距下一时段还有 %d 经营秒（按已发布经营时钟，非现实倒计时）。" % remaining)
	return lines


static func operations(v: Dictionary,eco) -> PackedStringArray:
	var out: PackedStringArray=[]
	if v["current_config"]==null: return PackedStringArray(["没有可信数据"])
	var f: String=v["current_config"]["field"]
	out.append("本场 "+f+" · 统计 "+COMPLETE[v["completeness"]["status"]])
	out.append("发电 → 升压 → 输电 → 降压 → 配电 → 客户；科研／储能为支路，散热是设备依赖。")
	out.append("固定分时价；价格不是效率，也不决定优先顺序。")
	var s = v["latest_step"]
	if s==null: out.append("最近一经营秒：待统计（尚无真实样本）")
	else:
		var m: Dictionary=s["metrics"]
		out.append("最近一经营秒 [%d,%d) · %s · %s · %s" % [s["t_begin"],s["t_end"],SOURCE[s["source"]],eco.phases[s["phase"]]["name"],COMPLETE[s["completeness"]["status"]]+"（历史实绩，非当前市场）"])
		out.append("发电 %s 电量 ＋ 燃气 %s 电量 ＋ 放电 %s 电量 → 售电 %s 电量／科研 %s 电量／充电 %s 电量／弃电 %s 电量（上游弃电 %s 电量）" % [fmt(m["p0"],3),fmt(m["gas"],3),fmt(m["dis"],3),fmt(m["sold"],3),fmt(m["research"],3),fmt(m["ch"],3),fmt(m["waste"],3),fmt(m["waste_up"],3)])
		var caps: Array=[]
		for i in 4: caps.append("N%d %s 电量/秒" % [i+1,fmt(m["net_capacity_mE"][i],3)])
		out.append("四网段本场总能力："+"／".join(caps)+"；上游 %s、配电 %s 电量/秒；%s" % [fmt(m["c_up"],3),fmt(m["c_dist"],3),"链完整" if m["connected"] else "缺少网络段，无法交付"])
		out.append("能力／请求比较可同时成立，不据最小值宣称唯一瓶颈。售电请求 %s 电量，未满足 %s 电量；科研请求 %s 电量，未满足 %s 电量。" % [fmt(m["sale_req"],3),fmt(Big.add(m["sale_req"],Big.neg(m["sold"])),3),fmt(m["research_req"],3),fmt(Big.add(m["research_req"],Big.neg(m["research"])),3)])
		for i in 3:
			out.append("%s：需求 %s 电量／接入 %s 电量／请求 %s 电量／交付 %s 电量；历史固定价 %s 金币/电量；收入 %s 金币" % [["居民","商业","工业"][i],fmt(m["demand_mE"][i],3),fmt(m["service_mE"][i],3),fmt(m["class_req"][i],3),fmt(m["class_sold"][i],3),fmt(m["price_mC"][i],3),fmt(m["class_income_uC"][i],6)])
		out.append("科研实绩 %s 研究点；储能 %s→%s / %s 电量（单座库存仍以精确mE显示）。" % [fmt(m["rp_uRP"],6),fmt(m["stock_before_mE"],3),fmt(m["stock_after_mE"],3),fmt(m["stock_capacity_mE"],3)])
	var win: Dictionary=v["window60"]
	out.append("在线近 %d 有效秒（全局 %d 桶，区间 %s→%s）；未启用期间不补零，恢复另列。" % [win["n"],win["global_n"],str(win["t_begin"]),str(win["t_end"])])
	if win["n"]>0:
		var t: Dictionary=win["totals"]
		out.append("本场累计：售电 %s 电量／收入 %s 金币／科研 %s 研究点；均售电 %s 电量/秒，均收入 %s 金币/秒，均科研 %s 研究点/秒。" % [fmt(t["sold"],3),fmt(t["income_uC"],6),fmt(t["rp_uRP"],6),average(t["sold"],win["n"],3),average(t["income_uC"],win["n"],6),average(t["rp_uRP"],win["n"],6)])
	else: out.append("本场均速：待统计")
	out.append("本场闭合秒分类："+cash(win["by_scope"][f])+"；维护后净现金 "+fmt(net(win["by_scope"][f]),6)+" 金币（有符号收入与费用相加）。")
	out.append("全局区间账户（全部场＋全局分类）：%s 金币→%s 金币；%s→%s 研究点。" % [fmt(win["opening"]["coins_uC"],6),fmt(win["closing"]["coins_uC"],6),fmt(win["opening"]["rp_uRP"],6),fmt(win["closing"]["rp_uRP"],6)])
	var oc: Dictionary=v["open_cash"]
	out.append("当前秒 t=%d 即时操作（不进均速）：%s" % [oc["t"],cash(oc["by_scope"][f])])
	out.append("当前全局账户：%s 金币／%s 研究点；当前秒起点：%s 金币／%s 研究点。" % [fmt(oc["current"]["coins_uC"],6),fmt(oc["current"]["rp_uRP"],6),fmt(oc["opening"]["coins_uC"],6),fmt(oc["opening"]["rp_uRP"],6)])
	var r=v["recovery_summary"]
	if r!=null:
		out.append("最近恢复 [%d,%d) 实际%d秒／本场%d秒；已提交至t=%d；%s。" % [r["t_begin"],r["t_end"],r["simulated_ticks"],r["field_ticks"][f],r["committed_t"],"完整" if r["complete"] else "统计不完整，不能据余额差补收入"])
		out.append("恢复本场分类："+cash(r["by_scope"][f]))
		out.append("恢复全局账户：%s 金币→%s 金币；%s→%s 研究点（不混入在线均速）。" % [fmt(r["opening"]["coins_uC"],6),fmt(r["closing"]["coins_uC"],6),fmt(r["opening"]["rp_uRP"],6),fmt(r["closing"]["rp_uRP"],6)])
	return out


static func rated(cat,eco,w: Dictionary,kind: String,level: int) -> String:
	var r: Dictionary=eco.rates(w["researched"])["kind"][kind][level]
	var parts: Array=[]
	match cat.kinds[kind]["role"]:
		"generator":
			parts.append("本时段额定 %s 电量/秒；产热 %s 热量/秒；基础运行寿命 %s 秒" % [fmt(r["power"][eco.phase_index(w["t"])],3),fmt(r["heat"],3),fmt(eco.life_ms[kind],3)])
			if eco.dispatch[kind]=="sun": parts.append("无日照时额定为0，与手动停机／本场暂停分别生效")
			if eco.dispatch[kind]=="residual_after_storage": parts.append("储能后残余调度，可能自动待机；不是手动关闭")
		"cooler": parts.append("本座散热能力 %s 热量/秒；不提供散热设施到各发电机的逐条分配" % fmt(r["cool"],3))
		"storage": parts.append("容量 %s 电量；充／放 %s／%s 电量/秒" % [fmt(r["cap"],3),fmt(r["chg"],3),fmt(r["dis"],3)])
		"customer": parts.append("接入吞吐 %s 电量/秒；实际交付还受需求／分配限制" % fmt(r["svc"],3))
		"research": parts.append("耗电上限 %s 电量/秒；效率 %s 研究点/电量" % [fmt(r["load"],3),fmt(r["eff"],3)])
		"network": parts.append("本座额定能力 %s 电量/秒；实绩仅显示本场网段合计" % fmt(r["thr"],3))
	return "；".join(parts)


static func device(cat,eco,w: Dictionary,d: Dictionary,v: Dictionary) -> PackedStringArray:
	if d.is_empty(): return PackedStringArray(["未选择设备：在左侧列表选一台查看详情（按设备编号对应，删除后不会自动选下一台）。"])
	var k: Dictionary=cat.kinds[d["kind"]]
	# R9g14b3 (C2-R9g14B2-DEV-DETAIL-PANEL-CONTENT): player words only — no kind code, grid coordinate,
	# rotation, t= or geometry notes; the data and the calculations are unchanged.
	var out: PackedStringArray=["#%d %s · 等级 %d · %s %s · 占地 %d 格" % [d["id"],k["name"],d["level"],d["field"],String(cat.fields[d["field"]].get("name","")) if cat.fields.has(d["field"]) else "",k["cells"][d["rot"]].size()]]
	out.append("当前额定：%s" % rated(cat,eco,w,d["kind"],d["level"]))
	var a = null if v["latest_step"]==null else v["latest_step"]["selected_actual"]
	if a==null:
		out.append("逐座实绩暂不可用；核心账仍按已发布数据展示" if v["completeness"]["device_projection_status"]=="unavailable" else "逐座实绩：待统计／没有该ID的分配记录")
	else:
		out.append("逐座实绩 第 %d 秒 · %s · %s%s" % [a["sample_t"],SOURCE[a["source"]],COMPLETE[a["completeness"]["status"]],"（本场合计，不是该座分配）" if a["scope"]=="field" else ""])
		if a["completeness"]["status"]=="stale" and a["completeness"]["last_trusted"]!=null:
			out.append("派生暂不可用，保留上述旧实绩")
		var x: Dictionary=a["values"]
		match k["role"]:
			"generator": out.append("出力 %s 电量／产热 %s 热量／总受冷 %s 热量／残热 %s 热量；寿命损耗 %s秒，超温额外 %s秒（来自全部相邻散热设施的总量）" % [fmt(x["out_mE"],3),fmt(x["add_mH"],3),fmt(x["cooled_mH"],3),fmt(x["heat_mH"],3),fmt(x["wear_ms"],3),fmt(x["over_ms"],3)])
			"cooler": out.append("本散热设施总能力 %s 热量／已分 %s 热量／剩余 %s 热量；相邻发电设备：%s。关系不代表逐边冷量。" % [fmt(x["cap_mH"],3),fmt(x["used_mH"],3),fmt(x["remaining_mH"],3),ids(x["adjacent_generator_ids"])])
			"storage": out.append("库存 %s→%s mE；充电 %s mE／放电 %s mE；容量 %s mE" % [x["stock_before_mE"],x["stock_after_mE"],x["charge_mE"],x["discharge_mE"],x["cap_mE"]])
			"customer": out.append("本座交付 %s 电量；收入 %s 金币" % [fmt(x["delivered_mE"],3),fmt(x["income_uC"],6)])
			"research": out.append("本座实耗 %s 电量；产出 %s 研究点" % [fmt(x["used_mE"],3),fmt(x["rp_uRP"],6)])
			"network": out.append("%s 本场能力 %s 电量；本场实际通过 %s 电量（不是逐座分摊）" % [x["field_stage"],fmt(x["field_capacity_mE"],3),fmt(x["field_delivered_mE"],3)])
	if k["role"]=="generator":
		out.append("当前 %s · %s；热量 %s；剩余寿命 %s 秒。暂停没有自然冷却；残热超过 100 热量仍损耗寿命。" % [STATUS_WORD.get(str(d["status"]),str(d["status"])),"发电开关开" if d["gen_on"] else "手动暂停",fmt(d["heat_mH"],3),fmt(d["life_ms"],3)])
		var adj := Commands.adjacent_coolers(cat,w,d["field"],d["kind"],d["x"],d["y"],d["rot"])
		out.append("相邻散热设施：%s。" % ids(adj))
		if d["repair"]!=null: out.append("已付维修 %d 金币；预计第 %d 秒完成；取消不退款，热修后仍暂停。" % [d["repair"]["paid_C"],d["repair"]["end_t"]])
		var repair_why: Array = Commands.repair_reasons(cat,w,d["id"],d["status"])
		out.append("维修条件："+("满足条件，可维修" if repair_why.is_empty() else Reasons.join(cat,repair_why)))
	if k["role"]=="storage": out.append("当前实际库存 %s mE；出售时丢弃执行边界实际库存，不按此刻预览冻结。" % str(d["stock_mE"]))
	out.append("新建价 %d 金币；升级费用 %d 金币／%d 金币；资格 %s／%s。" % [k["purchase_C"],k["upgrade_C"][0],k["upgrade_C"][1],k["upgrade_tech"][0],k["upgrade_tech"][1]])
	out.append("升级条件："+Reasons.join(cat,Commands.upgrade_reasons(cat,w,d["id"],d["level"])))
	return out


## R9g14b3: device ids as players see them ("#2、#5"; none = 无), not an array literal.
static func ids(a) -> String:
	var out: PackedStringArray=[]
	for x in a: out.append("#%d" % int(x))
	return "无" if out.is_empty() else "、".join(out)


static func sale_summary(s: Dictionary) -> PackedStringArray:
	var out: PackedStringArray=["冻结确认快照 t=%d：#%d %s %s 等级 %d · %s 旋转%d，占地%d格" % [s["snapshot_t"],s["device_id"],s["kind"],s["display_name"],s["level"],Grid.coord(s["anchor"]["x"],s["anchor"]["y"]),s["rot"],s["cells"].size()],"预计退款／快照 %d 金币；实际按执行时寿命结算，升级费和已付维修费不退。" % s["refund_C"]]
	if s["stock_snapshot_mE"]!=null: out.append("冻结库存快照 %s mE；执行时实际库存将被丢弃。" % s["stock_snapshot_mE"])
	if s["status"]!=null: out.append("冻结损坏／维修状态 %s／%s；已付维修费 %s 金币，寿命 %s秒／热量 %s。" % [STATUS_WORD.get(str(s["status"]),str(s["status"])),REPAIR_WORD.get(str(s["repair_kind"]),str(s["repair_kind"])),str(s["repair_paid_C"]),fmt(s["life_ms"],3),fmt(s["heat_mH"],3)])
	for risk in s["risks"]: out.append("风险："+Reasons.risk(risk))
	out.append("只卖此台，其余设备逐列保持；可能破坏网络或散热关系。")
	return out
