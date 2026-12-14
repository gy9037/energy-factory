extends RefCounted
## Issue #22: 5-step onboarding mainline + business/building goals with lightweight rewards.

const World = preload("res://src/formal/model/world.gd")
const Dec = preload("res://src/formal/model/dec.gd")

const MAIN_TASKS := [
	{
		"id": "STEP_1",
		"step": 1,
		"title": "开启首块场地",
		"guide": "点击左侧「区域」→ 免费解锁 F01 并点击「进入区域」，获得初始建设用地。",
		"desc": "免费解锁并进入首个经营场地 F01，开启电力建设。",
		"reward_C": 120,
		"reward_RP": 0,
	},
	{
		"id": "STEP_2",
		"step": 2,
		"title": "建造发电与散热",
		"guide": "点左侧「建造」→ 在绿标格放置风力发电机（G1），并在紧邻发电机的格子放置散热器（C1）防止过热停机。",
		"desc": "在场地内建成至少 1 台发电机与 1 台紧邻散热器，保证稳定运行。",
		"reward_C": 150,
		"reward_RP": 0,
	},
	{
		"id": "STEP_3",
		"step": 3,
		"title": "接通供电链",
		"guide": "依次补齐升压/输电/降压/配电/用户（N1→N2→N3→N4→U1），查看右侧「供电路径」缺口，直到产出第一笔金币。",
		"desc": "完成完整供电链路并成功产出首笔金币或研究点收益。",
		"reward_C": 200,
		"reward_RP": 5,
	},
	{
		"id": "STEP_4",
		"step": 4,
		"title": "完成首次研究",
		"guide": "左侧「研究」已开放！可建造研究站（R1）积累研究点，再点「研究」完成首个科技（推荐 T1-01）。",
		"desc": "积累研究点并在「研究」面板完成任意 1 项新科技。",
		"reward_C": 250,
		"reward_RP": 8,
	},
	{
		"id": "STEP_5",
		"step": 5,
		"title": "认识设备与拓展",
		"guide": "打开左侧「设备」查看运行与耐久状态，或在「区域」/「运营」开启第 2 场地与自动维护即可毕业。",
		"desc": "查看「设备」管理页，或开启第 2 块场地 / 自动维护。",
		"reward_C": 300,
		"reward_RP": 10,
	},
]

const GOAL_TASKS := [
	{
		"id": "GOAL_DEVICES_5",
		"title": "初具规模",
		"desc": "场上同时拥有至少 5 台设备。",
		"reward_C": 200,
		"reward_RP": 0,
	},
	{
		"id": "GOAL_TECH_2",
		"title": "科研起步",
		"desc": "累计研究至少 2 项新科技（不含初始科技 T1-00）。",
		"reward_C": 250,
		"reward_RP": 10,
	},
	{
		"id": "GOAL_COINS_3000",
		"title": "资金充裕",
		"desc": "当前持有金币达到 3,000。",
		"reward_C": 300,
		"reward_RP": 0,
	},
	{
		"id": "GOAL_FIELD_2",
		"title": "版图扩张",
		"desc": "解锁第 2 块经营场地。",
		"reward_C": 400,
		"reward_RP": 15,
	},
	{
		"id": "GOAL_AUTO_MAINT",
		"title": "自动运维",
		"desc": "研究自动维护科技并开启任意场地的自动维护。",
		"reward_C": 350,
		"reward_RP": 15,
	},
]


static func reward_text(t: Dictionary) -> String:
	var parts: PackedStringArray = []
	if int(t.get("reward_C", 0)) > 0:
		parts.append("+%d 金币" % int(t["reward_C"]))
	if int(t.get("reward_RP", 0)) > 0:
		parts.append("+%d 研究点" % int(t["reward_RP"]))
	return "、".join(parts) if not parts.is_empty() else "无"


static func evaluate(cat, w: Dictionary, nav_state: Dictionary) -> Dictionary:
	if w.is_empty() or cat == null:
		return {"main": [], "goals": [], "current_step": null, "incomplete_count": 0, "main_done": false}
	var f01 := World.field_rec(w, "F01")
	var f01_on: bool = f01.get("enabled", false)
	var has_gen := false
	var has_cooler := false
	var has_research_dev := false
	var missing_chain: Array = []
	var want_chain := ["N1", "N2", "N3", "N4", "U1"]
	var built_kinds := {}
	for d in w["devices"]:
		var k: String = d["kind"]
		built_kinds[k] = true
		var role: String = cat.kinds[k]["role"]
		if role == "generator":
			has_gen = true
		elif role == "cooler":
			has_cooler = true
		elif role == "research":
			has_research_dev = true
	for k in want_chain:
		if not built_kinds.has(k):
			missing_chain.append(k)

	var has_sold := false
	var enabled_fields := 0
	var any_auto_maint := false
	for f in w["fields"]:
		if f["enabled"]:
			enabled_fields += 1
		if f.get("auto_maint", false):
			any_auto_maint = true
		var ach: Dictionary = f.get("ach", {})
		if ach.get("a02_sold", false) or str(ach.get("sale_uC", "0")) != "0":
			has_sold = true
	if "TUT-01" in w["tutorial"].get("completed", []) or Dec.parse(w["rp_uRP"])["v"] > 0 or w["researched"].size() > 1:
		has_sold = true

	var step_done := {
		"STEP_1": f01_on,
		"STEP_2": f01_on and has_gen and has_cooler,
		"STEP_3": f01_on and has_sold,
		"STEP_4": f01_on and w["researched"].size() > 1,
		"STEP_5": f01_on and (nav_state.get("devices_visited", false) or enabled_fields >= 2 or any_auto_maint),
	}

	var main_rows: Array = []
	var current_step = null
	var incomplete := 0
	for t in MAIN_TASKS:
		var done: bool = step_done[t["id"]]
		var row: Dictionary = t.duplicate(true)
		row["done"] = done
		row["claimed"] = nav_state.get("claimed", {}).has(t["id"])
		if not done:
			incomplete += 1
			if current_step == null:
				current_step = row
		main_rows.append(row)

	var coins_c: int = World.coins_uC(w) / Dec.UC_PER_C
	var goal_done := {
		"GOAL_DEVICES_5": w["devices"].size() >= 5,
		"GOAL_TECH_2": w["researched"].size() >= 3,
		"GOAL_COINS_3000": coins_c >= 3000,
		"GOAL_FIELD_2": enabled_fields >= 2,
		"GOAL_AUTO_MAINT": any_auto_maint,
	}
	var goal_rows: Array = []
	for g in GOAL_TASKS:
		var done: bool = goal_done[g["id"]]
		var row: Dictionary = g.duplicate(true)
		row["done"] = done
		row["claimed"] = nav_state.get("claimed", {}).has(g["id"])
		if not done:
			incomplete += 1
		goal_rows.append(row)

	return {
		"main": main_rows,
		"goals": goal_rows,
		"current_step": current_step,
		"incomplete_count": incomplete,
		"main_done": current_step == null,
		"has_gen": has_gen,
		"has_cooler": has_cooler,
		"has_research_dev": has_research_dev,
		"missing_chain": missing_chain,
	}
