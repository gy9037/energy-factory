extends RefCounted
## M1's small read-only view of published Tick results and committed recovery reports.
## No re-simulation, money writes or saved schema changes.
const NET := ["升压 N1", "输电 N2", "降压 N3", "配电 N4"]

static func amount(v: int, decimals := 3) -> String:
	return fixed(str(v), decimals)

## Exact fixed-point text, including negative int64 minimum and aggregated report amounts.
static func fixed(s: String, decimals: int, signed_ := false) -> String:
	var neg := s.begins_with("-")
	var raw := s.substr(1) if neg else s
	raw = raw.lpad(decimals + 1, "0")
	var whole := raw.left(raw.length() - decimals)
	var fraction := raw.right(decimals).rstrip("0")
	var value := whole + ("." + fraction if fraction != "" else "")
	return ("-" if neg and value != "0" else ("+" if signed_ and value != "0" else "")) + value

static func clock(t: int, eco) -> String:
	var minute: int = (eco.offset_s + t) % eco.cycle_s
	return "经营第 %d 天 %02d:%02d · %s" % [(eco.offset_s + t) / eco.cycle_s + 1,
		minute / 60, minute % 60, eco.phases[eco.phase_index(t)]["name"]]

static func field(step: Dictionary, fid: String) -> Dictionary:
	for f in step.get("fields", []):
		if f["in"]["field"] == fid: return f
	return {}

static func smallest(g: Dictionary) -> String:
	var cap: int = mini(g["net"][0], mini(g["net"][1], g["net"][2]))
	var at: PackedStringArray = []
	for i in 3:
		if g["net"][i] == cap: at.append(NET[i])
	return "、".join(at)

static func reasons(f: Dictionary) -> String:
	var g: Dictionary = f["in"]
	var o: Dictionary = f["out"]
	var missing: PackedStringArray = []
	for i in 4:
		if g["net_n"][i] == 0: missing.append(NET[i])
	if not missing.is_empty(): return "缺段：" + "、".join(missing) + "；全链未接通，不能交付/科研/充放电"
	var why: PackedStringArray = []
	if o["p0"] > o["c_up"]: why.append("上游容量限制：" + smallest(g))
	if o["sale_req"] + o["research_req"] > o["c_dist"]:
		why.append("配电容量小于负荷请求")
	if o["b0"] + o["gas"] + o["dis"] < o["load"]:
		why.append("发电/放电供给不足")
	if o["research"] < o["research_req"] and g["priority"] == "sale":
		why.append("售电优先，科研分配不足")
	if o["sold"] < o["sale_req"] and g["priority"] == "research" and o["research"] > 0:
		why.append("科研优先占用电力，减少售电")
	if o["sale_req"] == 0: why.append("没有可接入的客户需求")
	if o["waste"] > 0 and o["p0"] <= o["c_up"]:
		why.append("需求/配电/储能接纳不足，余电弃置")
	if not g["s_ids"].is_empty() and o["c_sum"] == 0: why.append("储能已满或无充电余量")
	return "四网段接通；" + ("；".join(why) if not why.is_empty() else "本秒无额外限流")

static func summary(f: Dictionary, t: int) -> String:
	var g: Dictionary = f["in"]
	var o: Dictionary = f["out"]
	var stock := 0
	for i in g["s_stock"].size(): stock += g["s_stock"][i] + o["s_ch"][i] - o["s_dis"][i]
	return "本场实绩 · 第 %d 秒：发电 %s 电量/秒 · 售电 %s 电量/秒 · 科研 %s 电量/秒 · 弃电 %s 电量/秒\n收入 %s 金币/秒 · 研究点 %s/秒 · 库存 %s 电量 · 充 %s / 放 %s 电量/秒。%s" % [
		t+1, amount(o["p0"]+o["gas"]),amount(o["sold"]),amount(o["research"]),amount(o["waste"]),
		amount(o["income_uC"],6),amount(o["rp_uRP"],6),amount(stock),amount(o["ch"]),amount(o["dis"]),reasons(f)]

static func network(f: Dictionary, stage: int, single_cap: int, t: int) -> PackedStringArray:
	var g: Dictionary = f["in"]
	var o: Dictionary = f["out"]
	# The model routes one common upstream flow through the complete automatic chain; it does not
	# send unusable intermediate energy into later bottlenecks. These are FIELD-STAGE totals.
	var actual: int = o["a"] if stage == 3 else o["b0"] + o["gas"]
	var lines: PackedStringArray = ["单座额定容量 %s 电量/秒" % amount(single_cap),
		"本场%s合计：有效容量 %s 电量/秒" % [NET[stage],amount(g["net"][stage])],
		"本场网段实绩（第 %d 秒）：实际输入 %s 电量/秒 · 实际通过 %s 电量/秒" % [t+1,amount(actual),amount(actual)]]
	if stage == 3:
		lines.append("配电分配：售电 %s 电量/秒 · 科研 %s 电量/秒" % [amount(o["sold"]),amount(o["research"])])
		lines.append("母线可供 %s 电量/秒；负荷请求 %s 电量/秒" % [amount(o["b0"]+o["gas"]+o["dis"]),amount(o["sale_req"]+o["research_req"])])
	else:
		lines.append("发电可供 %s 电量/秒；上游最小总容量 %s 电量/秒（%s）" % [amount(o["p0"]+o["gas"]),amount(o["c_up"]),smallest(g)])
	lines.append(reasons(f))
	return lines

## Signed decimal addition solely for presentation; aggregate net values need not fit one int64.
static func add(a: String, b: String) -> String:
	var na := a.begins_with("-")
	var nb := b.begins_with("-")
	var x := a.substr(1) if na else a
	var y := b.substr(1) if nb else b
	if na == nb: return ("-" if na else "") + digits(x,y,false)
	if x == y: return "0"
	var first := x.length() > y.length() or (x.length() == y.length() and x > y)
	return ("-" if (na if first else nb) else "") + digits(x if first else y,y if first else x,true)

static func digits(a: String, b: String, subtract: bool) -> String:
	var i := a.length()-1
	var j := b.length()-1
	var carry := 0
	var s := ""
	while i >= 0 or j >= 0 or carry > 0:
		var x: int = a.unicode_at(i)-48 if i >= 0 else 0
		var y: int = b.unicode_at(j)-48 if j >= 0 else 0
		var v := x-y-carry if subtract else x+y+carry
		carry = (1 if v < 0 else 0) if subtract else v/10
		s = str((v+10)%10) + s
		i -= 1
		j -= 1
	var trimmed := s.lstrip("0")
	return "0" if trimmed == "" else trimmed

static func totals(records: Array) -> Dictionary:
	var out := {"ticks":0,"trunc_ms":0,"dropped_ticks":0,"repairs":0,"first_aid":0,"heat_broken":0,"bankrupt":0,"coins_uC":"0","rp_uRP":"0"}
	for r in records:
		for k in ["ticks","trunc_ms","dropped_ticks","repairs","first_aid","heat_broken"]: out[k] += r[k]
		out["bankrupt"] = maxi(out["bankrupt"],r["bankrupt"])
		for k in ["coins_uC","rp_uRP"]: out[k] = add(out[k],r[k])
	return out

static func _human_duration(sec: int) -> String:
	if sec < 60:
		return "%d 秒" % sec
	var h := sec / 3600
	var m := (sec % 3600) / 60
	var s := sec % 60
	if h > 0:
		return "%d 小时 %d 分" % [h, m] + ((" %d 秒" % s) if s > 0 else "")
	return "%d 分" % m + ((" %d 秒" % s) if s > 0 else "")

static func report_lines(records: Array, save_state: String = "saved", seq: int = -1, err: String = "", prev_saved_seq: int = -1) -> PackedStringArray:
	var r := totals(records)
	var dur_note := ("（%s）" % _human_duration(r["ticks"])) if r["ticks"] >= 60 else ""
	var anom: PackedStringArray = []
	if r["repairs"] > 0: anom.append("维修完成 %d 次（请核对复机）" % r["repairs"])
	if r["heat_broken"] > 0: anom.append("热坏 %d 台（需维修）" % r["heat_broken"])
	if r["first_aid"] > 0: anom.append("救助 %d 次" % r["first_aid"])
	if r["bankrupt"] > 0: anom.append("已破产")
	var anom_line := "待处理异常：" + ("；".join(anom) if not anom.is_empty() else "无新增异常")
	var lines: PackedStringArray = [
		"重点摘要：有效补算 %d 秒%s" % [r["ticks"], dur_note],
		"收益变化：金币净变 %s 金币；研究点净变 %s 研究点" % [fixed(r["coins_uC"],6,true),fixed(r["rp_uRP"],6,true)],
		anom_line,
	]
	if r["heat_broken"] > 0 or r["repairs"] > 0:
		lines.append("处理提示：热修仍有过热风险，修复完工后请手动确认复机（或点选异常设备就地处理）。")
	lines.append("—— 明细 ——")
	lines.append("超出离线上限未计入 %s 秒；破产终止未计入 %d 秒" % [amount(r["trunc_ms"]),r["dropped_ticks"]])
	lines.append("维修完成 %d 次；热坏 %d 台；救助 %d 次；破产 %s" % [r["repairs"],r["heat_broken"],r["first_aid"],"是" if r["bankrupt"] else "否"])
	var seq_tag := ("第 %d 代" % seq) if seq >= 0 else "当前存档"
	var has_prev := prev_saved_seq >= 0 and seq > prev_saved_seq
	if save_state == "syncing":
		if has_prev:
			lines.append("上一笔离线结果（第 %d 代）已保存，最新进度（第 %d 代）正在同步至持久库，请稍候…；确认完成前请勿关闭页面。“知道了”只关闭结果窗口。" % [prev_saved_seq, seq])
		else:
			lines.append("以上结果正在同步至持久库（%s，请稍候…）；确认完成前请勿关闭页面。“知道了”只关闭结果窗口。" % seq_tag)
	elif save_state == "failed":
		var err_sfx := ("：" + err) if not err.is_empty() else ""
		if has_prev:
			lines.append("上一笔离线结果（第 %d 代）已保存，最新进度（第 %d 代）同步失败%s，请点击「重试保存」确认落盘后再关闭。“知道了”只关闭结果窗口。" % [prev_saved_seq, seq, err_sfx])
		else:
			lines.append("保存同步失败（%s%s），请点击「重试保存」确认落盘后再关闭。“知道了”只关闭结果窗口。" % [seq_tag, err_sfx])
	else:
		lines.append("以上结果已经结算并保存%s，无需领取。“知道了”只关闭结果窗口。" % (("（%s）" % seq_tag) if seq >= 0 else ""))
	return lines
