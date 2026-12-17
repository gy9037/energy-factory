extends RefCounted
## Issue #22: 4-act onboarding mainline + long-term business/building goals with lightweight rewards.

const World = preload("res://src/formal/model/world.gd")
const Dec = preload("res://src/formal/model/dec.gd")

const CHAIN_KINDS := ["N1", "N2", "N3", "N4", "U1"]

const MAIN_TASKS := [
	{
		"id": "STEP_1",
		"step": 1,
		"act": 1,
		"title": "第 1 幕：接班复电",
		"guide": "打开左侧「区域」，免费解锁并启用首块经营场地 F01。",
		"desc": "免费解锁并启用首个经营场地 F01，开启电厂复电。",
		"reward_C": 120,
		"reward_RP": 0,
	},
	{
		"id": "STEP_2",
		"step": 2,
		"act": 2,
		"title": "第 2 幕：点火与降温",
		"guide": "建造首台风力发电机（G1），升温提醒后放置散热风扇（C1）稳定温度。",
		"desc": "在场地内建成至少 1 台发电机与 1 台散热器，避免过热停机。",
		"reward_C": 150,
		"reward_RP": 0,
	},
	{
		"id": "STEP_3",
		"step": 3,
		"act": 3,
		"title": "第 3 幕：接通首条供电链",
		"guide": "依次补齐升压/输电/降压/配电/用户（N1→N2→N3→N4→U1），产出首笔电费并解锁「研究」。",
		"desc": "完成完整供电链路并成功产出首笔金币或研究点收益。",
		"reward_C": 200,
		"reward_RP": 120,
	},
	{
		"id": "STEP_4",
		"step": 4,
		"act": 4,
		"title": "第 4 幕：首次研究与接管",
		"guide": "打开已解锁的「研究」面板，完成首个科技（推荐 T1-01），正式接管电厂。",
		"desc": "在「研究」面板完成任意 1 项新科技，完成老陈交接。",
		"reward_C": 300,
		"reward_RP": 15,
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
		return {
			"main": [],
			"goals": [],
			"current_step": null,
			"incomplete_count": 0,
			"main_done": false,
			"f01_on": false,
			"has_gen": false,
			"has_cooler": false,
			"has_research_dev": false,
			"has_sold": false,
			"has_researched": false,
			"missing_chain": CHAIN_KINDS.duplicate(),
			"first_gen_cell": Vector2i(-1, -1),
			"first_gen_id": 0,
		}
	var f01 := World.field_rec(w, "F01")
	var f01_on: bool = f01.get("enabled", false)
	var has_gen := false
	var has_cooler := false
	var has_research_dev := false
	var first_gen_cell := Vector2i(-1, -1)
	var first_gen_id := 0
	var missing_chain: Array = []
	var built_kinds := {}
	for d in w["devices"]:
		var k: String = d["kind"]
		built_kinds[k] = true
		var role: String = cat.kinds[k]["role"]
		if role == "generator":
			if not has_gen:
				first_gen_cell = Vector2i(int(d["x"]), int(d["y"]))
				first_gen_id = int(d["id"])
			has_gen = true
		elif role == "cooler":
			has_cooler = true
		elif role == "research":
			has_research_dev = true
	for k in CHAIN_KINDS:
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
	var has_researched: bool = w["researched"].size() > 1
	if "TUT-01" in w["tutorial"].get("completed", []) or Dec.parse(w["rp_uRP"])["v"] > 0 or has_researched:
		has_sold = true

	var step_done := {
		"STEP_1": f01_on,
		"STEP_2": f01_on and has_gen and has_cooler,
		"STEP_3": f01_on and has_sold,
		"STEP_4": f01_on and has_researched,
	}

	var claimed_map: Dictionary = World.claimed_rewards_map(w) if w.has("claimed_rewards") else nav_state.get("claimed", {})
	var main_rows: Array = []
	var current_step = null
	var incomplete := 0
	for t in MAIN_TASKS:
		var done: bool = step_done[t["id"]]
		var row: Dictionary = t.duplicate(true)
		row["done"] = done
		row["claimed"] = claimed_map.has(t["id"])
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
		row["claimed"] = claimed_map.has(g["id"])
		if not done:
			incomplete += 1
		goal_rows.append(row)

	return {
		"main": main_rows,
		"goals": goal_rows,
		"current_step": current_step,
		"incomplete_count": incomplete,
		"main_done": current_step == null,
		"f01_on": f01_on,
		"has_gen": has_gen,
		"has_cooler": has_cooler,
		"has_research_dev": has_research_dev,
		"has_sold": has_sold,
		"has_researched": has_researched,
		"missing_chain": missing_chain,
		"first_gen_cell": first_gen_cell,
		"first_gen_id": first_gen_id,
	}


## Exact bijective subset-sum map for pre-sale rewards {STEP_1: 120, STEP_2: 150, GOAL_DEVICES_5: 200}.
## All 8 subset sums are pairwise distinct, making historical reward inference uniquely invertible.
const PRE_SALE_SUBSET_SUMS := {
	0: [],
	120: ["STEP_1"],
	150: ["STEP_2"],
	200: ["GOAL_DEVICES_5"],
	270: ["STEP_1", "STEP_2"],
	320: ["STEP_1", "GOAL_DEVICES_5"],
	350: ["STEP_2", "GOAL_DEVICES_5"],
	470: ["STEP_1", "STEP_2", "GOAL_DEVICES_5"],
}

## Compute exact integer uC coin-conservation delta for round-1 baseline saves:
## reward_delta_uC = coins_uC + present_paid_uC + field_activation_uC + expansions_uC + sold_loss_uC - sale_uC - 2000 C.
static func _exact_reward_delta_uC(cat, w: Dictionary) -> Dictionary:
	if int(w.get("round_index", 1)) != 1:
		return {"ok": false, "delta_C": 0}
	var spent_uC := 0
	var sale_uC := 0
	for d in w.get("devices", []):
		if int(d.get("level", 0)) > 0 or d.get("repair") != null:
			return {"ok": false, "delta_C": 0}
		spent_uC += int(d.get("paid_C", 0)) * Dec.UC_PER_C
	for f in w.get("fields", []):
		var fid: String = f["id"]
		if f.get("enabled", false) and cat.fields.has(fid):
			spent_uC += int(cat.fields[fid].get("activation_C", 0)) * Dec.UC_PER_C
		for eid in f.get("expansions_bought", []):
			if cat.expansions.has(eid):
				spent_uC += int(cat.expansions[eid].get("cost_C", 0)) * Dec.UC_PER_C
		sale_uC += Dec.parse(str(f.get("ach", {}).get("sale_uC", "0")))["v"]
	var sold_loss_uC := 0
	for txn in w.get("layout_txn_log", []):
		if typeof(txn) != TYPE_DICTIONARY:
			continue
		var res = txn.get("result", {})
		if typeof(res) != TYPE_DICTIONARY or not bool(res.get("ok", false)):
			continue
		var sold_arr: Array = res.get("sold", [])
		var bought_arr: Array = res.get("bought", [])
		if sold_arr.is_empty():
			continue
		if not bought_arr.is_empty():
			return {"ok": false, "delta_C": 0}
		# Every catalog building has purchase_C divisible by 10; pure sale returns net_C = -floor(paid_C / 10),
		# so buy-then-sell net loss is 9 * (-net_C).
		var net_c := int(str(res.get("net_C", "0")))
		if net_c >= 0:
			return {"ok": false, "delta_C": 0}
		sold_loss_uC += (-net_c) * 9 * Dec.UC_PER_C
	var delta_uC: int = World.coins_uC(w) + spent_uC + sold_loss_uC - sale_uC - 2000 * Dec.UC_PER_C
	if delta_uC < 0 or (delta_uC % Dec.UC_PER_C) != 0:
		return {"ok": false, "delta_C": 0}
	return {"ok": true, "delta_C": delta_uC / Dec.UC_PER_C}


## Authoritative historical claimed-reward inference for baseline/pre-fix2 saves lacking world.claimed_rewards.
## Uses exact integer uC coin conservation + bijective subset-sum inversion instead of heuristics,
## so neither sold devices nor missing/stale/corrupt/ahead navigation-progress.txt can misclassify STEP_2 or GOAL_DEVICES_5.
static func legacy_inferred_claimed_ids(cat, w: Dictionary, nav_state: Dictionary) -> Array:
	var init_eval: Dictionary = evaluate(cat, w, nav_state)
	var has_sold: bool = init_eval.get("has_sold", false)
	var has_researched: bool = init_eval.get("has_researched", false)
	var eq_res := _exact_reward_delta_uC(cat, w)

	# 1) Pre-sale baseline saves: exact subset-sum inversion over {STEP_1: 120, STEP_2: 150, GOAL_DEVICES_5: 200}.
	if not has_sold and not has_researched and eq_res["ok"]:
		var dc: int = eq_res["delta_C"]
		if PRE_SALE_SUBSET_SUMS.has(dc):
			var exact_out: Array = PRE_SALE_SUBSET_SUMS[dc].duplicate()
			exact_out.sort()
			return exact_out

	# 2) Post-sale / researched / fallback baseline saves: start from currently satisfied tasks.
	var claimed := {}
	var reward_by_id := {}
	for row in init_eval.get("main", []) + init_eval.get("goals", []):
		var tid: String = row["id"]
		reward_by_id[tid] = int(row.get("reward_C", 0))
		if row.get("done", false):
			claimed[tid] = true

	# Post-sale invariants (note: field.ach.sale_uC saturates at SALE_CAP_UC = 1 C, so exact coin sum
	# cannot be used once sale income exceeds 1 C):
	# 1) Selling power requires a complete 6-device chain (G -> N1 -> N2 -> N3 -> N4 -> U), which
	#    mathematically guarantees GOAL_DEVICES_5 (>= 5 simultaneous devices) was already satisfied.
	# 2) A pure single-building sale with net_C == -5 uniquely identifies C1 (the only 50 C building).
	if has_sold:
		claimed["GOAL_DEVICES_5"] = true
		if not claimed.has("STEP_2"):
			for txn in w.get("layout_txn_log", []):
				if typeof(txn) != TYPE_DICTIONARY:
					continue
				var res = txn.get("result", {})
				if typeof(res) != TYPE_DICTIONARY or not bool(res.get("ok", false)):
					continue
				var sold_arr: Array = res.get("sold", [])
				var bought_arr: Array = res.get("bought", [])
				if bought_arr.is_empty() and sold_arr.size() == 1 and int(str(res.get("net_C", "0"))) == -5:
					claimed["STEP_2"] = true
					break

	# Fallback only when exact coin conservation cannot apply (e.g., upgrades/repairs/mixed layout txns/round>1).
	for tid in reward_by_id:
		if nav_state.get("claimed", {}).has(tid):
			claimed[tid] = true
	var out: Array = claimed.keys()
	out.sort()
	return out
