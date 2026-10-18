extends RefCounted
## Chinese text for command reason codes (FT-03 checklist §8). Every reason is shown, not only the first.
## Layout targets (FT-07 §5.1): OUT_OF_FIELD / TERRAIN may carry the target {kind,x,y,rot}, OCCUPIED the
## two overlapping targets {a, b}; neither out-of-field nor terrain is ever offered as "buy land".

static func text(cat, r: Dictionary) -> String:
	var a = r.get("arg")
	match r["code"]:
		"OUT_OF_FIELD":
			if typeof(a) == TYPE_DICTIONARY:
				return "%s 超出场地边界" % target(cat, a)
			return "超出场地边界"
		"TERRAIN":
			if typeof(a) == TYPE_DICTIONARY:
				return "%s 压到岩石等地形（永久不可建）" % target(cat, a)
			return "压到岩石等地形（永久不可建）"
		"UNPURCHASED":
			return "压到未购土地 %s，需先购买该扩建段" % a
		"OCCUPIED":
			if typeof(a) == TYPE_DICTIONARY:
				return "%s 与 %s 重叠" % [target(cat, a["a"]), target(cat, a["b"])]
			return "与已有设备 #%d 重叠" % a
		"UNKNOWN_FIELD":
			return "未知场地 %s" % str(a)
		"UNKNOWN_KIND":
			return "未知设备类型 %s" % str(a)
		"BAD_ROTATION":
			return "朝向 %s 无效，只能是 0–3" % str(a)
		"BAD_ITEM":
			if a == null:
				return "布局目标格式错误：应为设备列表"
			return "第 %d 项格式错误：需且只需 kind、x、y、rot，坐标和朝向为整数" % (int(a) + 1)
		"TECH_MISSING":
			var nm: String = cat.nodes[a]["name"] if cat.nodes.has(a) else ""
			return "科技未解锁：%s %s" % [a, nm]
		"FIELD_DISABLED":
			return "场地未启用"
		"COINS_SHORT":
			return "金币不足，还差 %d C" % a
		"AMOUNT_RANGE":
			return "交易后的金币余额超出可保存范围，未执行"
		"STALE":
			return "设备位置已变化，操作未执行，请重试"
		"NOT_FOUND":
			return "设备已不存在"
		"NO_CHANGE":
			return "位置和朝向都没有变化"
		"PREREQ_MISSING":
			return ("需先研究 %s" if cat.nodes.has(a) else "需先购买 %s") % a
		"RP_SHORT":
			return "科研点不足，还差 %d RP" % a
		"ALREADY_RESEARCHED":
			return "%s 已研究" % a
		"PRIORITY_SAME":
			return "已经是%s优先" % ("科研" if a == "research" else "售电")
		"RECOVERING":
			return "正在补算离线时间，完成后才能操作"
		"BANKRUPT":
			return "已破产，本轮不能再操作"
		"NOTHING_TO_RETRY":
			return "没有待重试的保存"
		"ALREADY_BOUGHT":
			return "%s 已购买" % a
		"SAVE_FAILED":
			return "保存失败：%s" % a
		"HALTED":
			return "保存故障中，所有操作已暂停，请先重试保存"
		"READ_ONLY":
			return "当前只读，不能修改"
		"INVARIANT":
			return "内部校验失败：%s" % a
		"ID_EXHAUSTED":
			return "设备编号已用尽，不能再新建设备"
		"NEEDS_RECONFIRM":
			return "布局、价格或风险已变化，未执行；请查看新报价后重新确认"
		"REV_EXHAUSTED":
			return "场地 %s 的布局版本号已用尽，不能再改布局" % str(a)
		"BAD_NONCE":
			return "布局交易编号格式错误，未执行"
		"BAD_QUOTE_KEY":
			return "报价确认码格式错误，未执行"
		"NONCE_CONFLICT":
			return "该布局交易编号属于另一次确认（场地或报价不同），未执行"
		"NONCE_UNKNOWN":
			return "这次确认已失效或不存在，未执行；请重新查看摘要并确认"
		"NONCE_GENERATION_FAILED":
			return "无法生成布局交易编号，未签发确认，请重试"
		"CONFIRM_OPEN":
			return "已有一份未完成的布局确认，请先取消或完成它"
		"PENDING_TXN":
			return "这笔布局交易保存失败、等待重试，不能取消；请重试保存"
		"NO_TRUSTED_WORLD":
			return "没有成功加载的可信存档，不能查询或执行布局交易"
		"NOT_GENERATOR":
			return "只有发电设备需要维修或暂停发电"
		"NOT_BROKEN":
			return "设备完好，寿命耗尽或热损坏后才能维修"
		"ALREADY_REPAIRING":
			return "已在维修中，不会重复收费"
		"STATUS_CHANGED":
			return "设备状态已变化，操作未执行，请重新查看"
		"NOT_REPAIRING":
			return "设备不在维修中"
		"GEN_SAME":
			return "发电已经是%s状态" % ("开启" if a else "暂停")
		"LEVEL_CHANGED":
			return "单座等级已变化，请重新选择升级；不会重复扣费"
		"MAX_LEVEL":
			return "已达本轮最高等级 L2"
		"REPAIR_BEFORE_UPGRADE":
			return "发电设备受损或正在维修，修好后才能升级"
		"SWITCH_SAME":
			return "开关状态已相同"
		"QUEUED":
			return "正在评估恢复，已排队（第 %d 号）；评估结束后按顺序重新检查并执行" % a
		"QUEUE_FULL":
			return "排队的操作已满，请等评估结束后再试"
		_:
			return "%s %s" % [r["code"], "" if a == null else str(a)]


## FT-07 §6.1 row 2a: a receipt answered again is an earlier success, not a new one.
static func replayed(receipt: Dictionary) -> String:
	return "此前已应用（t=%d），本次没有重复执行" % receipt["t"]


const CHAIN_TEXT := {"step_up": "升压", "transmission": "输电", "step_down": "降压", "distribution": "配电",
	"customer": "售电客户"}
const REPAIR_TEXT := {"normal": "普通维修", "thermal": "热修"}


## FT-07 §5.2 risk object {code, ids, ...} of a layout quote, with its affected ids.
static func risk(r: Dictionary) -> String:
	var ids := ids_text(r["ids"])
	match r["code"]:
		"STOCK_LOSS":
			if r["stock"] == "nonzero":
				return "出售储能 %s：现有库存会随出售清空（数量以执行时为准）" % ids
			return "出售储能 %s：当前库存为零" % ids
		"UPGRADE_LOSS":
			return "出售已升级设备 %s（L%d）：升级费用不退" % [ids, r["level"]]
		"REPAIR_LOSS":
			return "出售正在%s的发电机 %s：已付维修费不退" % [REPAIR_TEXT.get(r["repair_class"], r["repair_class"]), ids]
		"CHAIN_BREAK":
			var lost: PackedStringArray = []
			for c in r["before"]:
				if not (c in r["after"]):
					lost.append(CHAIN_TEXT.get(c, c))
			return "售电链断开：之后缺少%s（出售 %s），售电收入会停止" % ["、".join(lost), ids]
		"RESEARCH_STOP":
			return "科研停止：研究设备 %s 全部移除" % ids
		"COOLING_CHANGE":
			var t := "发电机 %s 的相邻散热改变：之前 %s，之后 %s" % [ids, ids_text(r["before"]), ids_text(r["after"])]
			if not r["after_new"].is_empty():
				t += "，另有新建散热 %d 台" % r["after_new"].size()
			return t
	return "%s %s" % [r["code"], ids]


static func ids_text(ids: Array) -> String:
	if ids.is_empty():
		return "无"
	var parts: PackedStringArray = []
	for i in ids:
		parts.append("#%d" % i)
	return "、".join(parts)


## One layout target: kind, name, anchor and rotation.
static func target(cat, it: Dictionary) -> String:
	var nm: String = cat.kinds[it["kind"]]["name"] if cat.kinds.has(it["kind"]) else ""
	return "%s %s（%d,%d）朝向 %d" % [it["kind"], nm, it["x"], it["y"], it["rot"]]


static func join(cat, reasons: Array, sep: String = "；") -> String:
	var parts: PackedStringArray = []
	for r in reasons:
		parts.append(text(cat, r))
	return sep.join(parts)
