extends RefCounted
## Chinese text for command reason codes (FT-03 checklist §8). Every reason is shown, not only the first.

static func text(cat, r: Dictionary) -> String:
	var a = r.get("arg")
	match r["code"]:
		"OUT_OF_FIELD":
			return "超出场地边界"
		"TERRAIN":
			return "压到岩石等地形（永久不可建）"
		"UNPURCHASED":
			return "压到未购土地 %s，需先购买该扩建段" % a
		"OCCUPIED":
			return "与已有设备 #%d 重叠" % a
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
		_:
			return "%s %s" % [r["code"], "" if a == null else str(a)]


static func join(cat, reasons: Array, sep: String = "；") -> String:
	var parts: PackedStringArray = []
	for r in reasons:
		parts.append(text(cat, r))
	return sep.join(parts)
