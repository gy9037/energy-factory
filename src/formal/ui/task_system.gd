extends RefCounted
## Issue #22: 4-act onboarding mainline + long-term business/building goals with lightweight rewards.

const World = preload("res://src/formal/model/world.gd")
const Dec = preload("res://src/formal/model/dec.gd")
const Codec = preload("res://src/formal/save/codec.gd")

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


static func handoff_action_signature(w: Dictionary) -> String:
	if w.is_empty():
		return ""
	var devs: Array = w.get("devices", [])
	var max_did := 0
	var lvl_sum := 0
	for d in devs:
		max_did = maxi(max_did, int(d.get("id", 0)))
		lvl_sum += int(d.get("level", 0))
	var fields_on := 0
	var auto_cnt := 0
	for f in w.get("fields", []):
		if f.get("enabled", false):
			fields_on += 1
		if f.get("auto_maint", false):
			auto_cnt += 1
	return "%d:%d:%d:%d:%d:%d" % [devs.size(), max_did, w.get("researched", []).size(), lvl_sum, fields_on, auto_cnt]


static func handoff_action_advanced(base_sig: String, cur_sig: String) -> bool:
	if base_sig.is_empty() or cur_sig.is_empty():
		return false
	var b := base_sig.split(":")
	var c := cur_sig.split(":")
	if b.size() != 6 or c.size() != 6:
		return false
	for i in range(6):
		if int(c[i]) > int(b[i]):
			return true
	return false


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
	# Never infer electricity sale from rp_uRP > 0 alone: legacy STEP_5 (opening Devices page)
	# granted 10 RP without any power sale. Only real sale indicators or completed research count.
	if "TUT-01" in w["tutorial"].get("completed", []) or has_researched:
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
	var dev_cnt: int = w["devices"].size()
	var new_tech_cnt: int = maxi(0, w["researched"].size() - 1)
	var has_t201: bool = "T2-01" in w["researched"]
	var goal_done := {
		"GOAL_DEVICES_5": dev_cnt >= 5,
		"GOAL_TECH_2": w["researched"].size() >= 3,
		"GOAL_COINS_3000": coins_c >= 3000,
		"GOAL_FIELD_2": enabled_fields >= 2,
		"GOAL_AUTO_MAINT": any_auto_maint,
	}
	var goal_progress := {
		"GOAL_DEVICES_5": {
			"cur": dev_cnt, "target": 5, "gap": maxi(0, 5 - dev_cnt),
			"text": "进度：%d / 5 台（已达标）" % dev_cnt if dev_cnt >= 5 else "进度：%d / 5 台（还差 %d 台）" % [dev_cnt, maxi(0, 5 - dev_cnt)],
		},
		"GOAL_TECH_2": {
			"cur": new_tech_cnt, "target": 2, "gap": maxi(0, 2 - new_tech_cnt),
			"text": "进度：%d / 2 项新科技（已达标）" % new_tech_cnt if new_tech_cnt >= 2 else "进度：%d / 2 项新科技（还差 %d 项）" % [new_tech_cnt, maxi(0, 2 - new_tech_cnt)],
		},
		"GOAL_COINS_3000": {
			"cur": coins_c, "target": 3000, "gap": maxi(0, 3000 - coins_c),
			"text": "进度：%d / 3000 金币（已达标）" % coins_c if coins_c >= 3000 else "进度：%d / 3000 金币（还差 %d 金币）" % [coins_c, maxi(0, 3000 - coins_c)],
		},
		"GOAL_FIELD_2": {
			"cur": enabled_fields, "target": 2, "gap": maxi(0, 2 - enabled_fields),
			"text": "进度：%d / 2 块场地（已达标）" % enabled_fields if enabled_fields >= 2 else "进度：%d / 2 块场地（还差 %d 块）" % [enabled_fields, maxi(0, 2 - enabled_fields)],
		},
		"GOAL_AUTO_MAINT": {
			"cur": 1 if any_auto_maint else 0, "target": 1, "gap": 0 if any_auto_maint else 1,
			"text": "进度：已开启自动维护（已达标）" if any_auto_maint else ("进度：已研究 T2-01（还差开启任意场地自动维护）" if has_t201 else "进度：0 / 1（还差研究 T2-01 并开启任意场地自动维护）"),
		},
	}
	var tracked_id := str(nav_state.get("tracked_goal", ""))
	var goal_rows: Array = []
	for g in GOAL_TASKS:
		var gid: String = g["id"]
		var done: bool = goal_done[gid]
		var gp: Dictionary = goal_progress[gid]
		var row: Dictionary = g.duplicate(true)
		row["done"] = done
		row["claimed"] = claimed_map.has(gid)
		row["cur"] = gp["cur"]
		row["target"] = gp["target"]
		row["gap"] = gp["gap"]
		row["progress_text"] = gp["text"]
		row["tracked"] = (not done) and (tracked_id == gid)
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


const SALE_CAP_UC := 1000000
const MIN_RESIDENT_PRICE_UC_PER_E := 30000  # 0.030 C/E min resident phase price (noon)
const MAX_RESIDENT_PRICE_UC_PER_E := 65000  # 0.065 C/E max resident phase price (evening peak)
const MAX_ANY_PRICE_UC_PER_E := 80000       # 0.080 C/E max price across all customer classes
const G1_MIN_BREAK_S := 146                 # 100s normal heat + ceil(500 / 11)s overheated life loss
const LEGACY_EXTRA_REWARD_C := {
	"STEP_5": 300,
}
const GEN_POWER_L0_E_S := {
	"G1": 24,
	"G2": 84,
	"G3": 300,
	"G4": 96,
	"G5": 360,
	"G6": 140,
}


## Exact physical minimum refund for a generator after up to elapsed_s seconds (including overheat wear).
static func _min_gen_refund_c(kind_id: String, price_c: int, life_s: int, elapsed_s: int) -> int:
	if life_s <= 0 or elapsed_s <= 0:
		return price_c / 10
	var el: int = maxi(0, elapsed_s)
	var max_used_s: int
	if kind_id == "G1":
		# G1 heats at 1 H/s: 0 overheat wear during first 100s (heat <= 100 H), then +10s/s overheat wear.
		max_used_s = el + 10 * maxi(0, el - 100)
	else:
		# Conservative upper bound for higher-tier generators: up to 11s life loss per second.
		max_used_s = el * 11
	var min_rem_s: int = maxi(0, life_s - max_used_s)
	return (price_c * min_rem_s) / (10 * life_s)


## Analyze a pure single-building sale refund R = -net_C against all unlocked L0 catalog kinds.
## Returns {losses: Array[int], prices: Array[int], may_be_gen, only_cooler, only_gen, may_be_research, may_be_storage}.
static func _refund_analysis(cat, researched: Array, refund_c: int, elapsed_s: int) -> Dictionary:
	var losses := {}
	var prices := {}
	var may_be_gen := false
	var may_be_cooler := false
	var may_be_other := false
	var may_be_research := false
	var may_be_storage := false
	for k in cat.kinds:
		var kd: Dictionary = cat.kinds[k]
		if not (kd.get("unlock", "T1-00") in researched):
			continue
		var price_c: int = int(kd.get("purchase_C", 0))
		var max_ref: int = price_c / 10
		var role: String = kd.get("role", "")
		if role == "generator":
			var life_s: int = int(kd.get("life_running_s", 0))
			var min_ref: int = _min_gen_refund_c(str(k), price_c, life_s, elapsed_s)
			if refund_c >= min_ref and refund_c <= max_ref:
				losses[price_c - refund_c] = true
				prices[price_c] = true
				may_be_gen = true
		else:
			if refund_c == max_ref:
				losses[price_c - refund_c] = true
				prices[price_c] = true
				if role == "cooler":
					may_be_cooler = true
				else:
					may_be_other = true
					if role == "research":
						may_be_research = true
					elif role == "storage":
						may_be_storage = true
	var out: Array = losses.keys()
	out.sort()
	var pout: Array = prices.keys()
	pout.sort()
	return {
		"losses": out,
		"prices": pout,
		"may_be_gen": may_be_gen,
		"only_cooler": may_be_cooler and not may_be_gen and not may_be_other,
		"only_gen": may_be_gen and not may_be_cooler and not may_be_other,
		"may_be_research": may_be_research,
		"may_be_storage": may_be_storage,
	}


## Analyze a multi-device sale (count >= 1) with total refund R = refund_c.
## Supports arbitrary merged batch counts (up to 64 devices) via deduplicated options + reachability pruning.
static func _multi_refund_analysis(cat, researched: Array, refund_c: int, elapsed_s: int, count: int) -> Dictionary:
	if count == 1:
		return _refund_analysis(cat, researched, refund_c, elapsed_s)
	if count <= 0 or count > 64 or refund_c < 0:
		return {"losses": [], "unit_prices": [], "may_be_gen": false, "only_cooler": false, "only_gen": false, "may_be_research": false, "may_be_storage": false}
	var opt_map := {}
	var min_r := 1000000000
	var max_r := 0
	for k in cat.kinds:
		var kd: Dictionary = cat.kinds[k]
		if not (kd.get("unlock", "T1-00") in researched):
			continue
		var price_c: int = int(kd.get("purchase_C", 0))
		var max_ref: int = price_c / 10
		var role: String = kd.get("role", "")
		if role == "generator":
			var life_s: int = int(kd.get("life_running_s", 0))
			var min_ref: int = _min_gen_refund_c(str(k), price_c, life_s, elapsed_s)
			var hi_r: int = mini(max_ref, refund_c)
			for r in range(min_ref, hi_r + 1):
				var l: int = price_c - r
				var key := "%d:%d" % [r, l]
				if not opt_map.has(key):
					opt_map[key] = {"r": r, "l": l, "may_gen": false, "may_res": false, "may_sto": false, "may_non_cooler": false, "may_non_gen": false}
				opt_map[key]["may_gen"] = true
				opt_map[key]["may_non_cooler"] = true
				if r < min_r:
					min_r = r
				if r > max_r:
					max_r = r
		else:
			if max_ref <= refund_c:
				var l: int = price_c - max_ref
				var key := "%d:%d" % [max_ref, l]
				if not opt_map.has(key):
					opt_map[key] = {"r": max_ref, "l": l, "may_gen": false, "may_res": false, "may_sto": false, "may_non_cooler": false, "may_non_gen": false}
				if role == "research":
					opt_map[key]["may_res"] = true
				elif role == "storage":
					opt_map[key]["may_sto"] = true
				if role != "cooler":
					opt_map[key]["may_non_cooler"] = true
				opt_map[key]["may_non_gen"] = true
				if max_ref < min_r:
					min_r = max_ref
				if max_ref > max_r:
					max_r = max_ref
	var unit_opts: Array = opt_map.values()
	if unit_opts.is_empty() or count * min_r > refund_c or count * max_r < refund_c:
		return {"losses": [], "unit_prices": [], "may_be_gen": false, "only_cooler": false, "only_gen": false, "may_be_research": false, "may_be_storage": false}
	# DP state: r_sum -> {losses: {l: true}, may_gen, may_res, may_sto, may_non_cooler, may_non_gen}
	var dp := {0: {"losses": {0: true}, "may_gen": false, "may_res": false, "may_sto": false, "may_non_cooler": false, "may_non_gen": false}}
	for step in range(count):
		var rem: int = count - 1 - step
		var rem_min: int = rem * min_r
		var rem_max: int = rem * max_r
		var nxt := {}
		for r_prev in dp:
			var st: Dictionary = dp[r_prev]
			for opt in unit_opts:
				var nr: int = int(r_prev) + int(opt["r"])
				if nr > refund_c or nr + rem_min > refund_c or nr + rem_max < refund_c:
					continue
				if not nxt.has(nr):
					nxt[nr] = {"losses": {}, "may_gen": false, "may_res": false, "may_sto": false, "may_non_cooler": false, "may_non_gen": false}
				var dst: Dictionary = nxt[nr]
				for lp in st["losses"]:
					dst["losses"][int(lp) + int(opt["l"])] = true
				if st["may_gen"] or bool(opt["may_gen"]):
					dst["may_gen"] = true
				if st["may_res"] or bool(opt["may_res"]):
					dst["may_res"] = true
				if st["may_sto"] or bool(opt["may_sto"]):
					dst["may_sto"] = true
				if st["may_non_cooler"] or bool(opt["may_non_cooler"]):
					dst["may_non_cooler"] = true
				if st["may_non_gen"] or bool(opt["may_non_gen"]):
					dst["may_non_gen"] = true
		dp = nxt
		if dp.is_empty():
			break
	if not dp.has(refund_c):
		return {"losses": [], "unit_prices": [], "may_be_gen": false, "only_cooler": false, "only_gen": false, "may_be_research": false, "may_be_storage": false}
	var fin: Dictionary = dp[refund_c]
	var out: Array = fin["losses"].keys()
	out.sort()
	var max_single_r: int = refund_c - (count - 1) * min_r
	var up_set := {}
	for opt in unit_opts:
		if int(opt["r"]) <= max_single_r:
			up_set[int(opt["r"]) + int(opt["l"])] = true
	var up_out: Array = up_set.keys()
	up_out.sort()
	return {
		"losses": out,
		"unit_prices": up_out,
		"may_be_gen": bool(fin["may_gen"]),
		"only_cooler": not bool(fin["may_non_cooler"]),
		"only_gen": not bool(fin["may_non_gen"]),
		"may_be_research": bool(fin["may_res"]),
		"may_be_storage": bool(fin["may_sto"]),
	}


static func _single_cooler_sale_quote_key(cat, w: Dictionary, fid: String, kept_devs: Array, sid: int, kind_id: String, paid_c: int, refund_c: int) -> String:
	var sorted_kept: Array = kept_devs.duplicate()
	sorted_kept.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var ka: String = str(a.get("kind", ""))
		var kb: String = str(b.get("kind", ""))
		if ka != kb:
			return ka < kb
		var ya: int = int(a.get("y", 0))
		var yb: int = int(b.get("y", 0))
		if ya != yb:
			return ya < yb
		var xa: int = int(a.get("x", 0))
		var xb: int = int(b.get("x", 0))
		if xa != xb:
			return xa < xb
		return int(a.get("rot", 0)) < int(b.get("rot", 0))
	)
	var items: Array = []
	var matched: Array = []
	for d in sorted_kept:
		var pos := {"x": int(d["x"]), "y": int(d["y"]), "rot": int(d["rot"])}
		items.append({"kind": str(d["kind"]), "x": pos["x"], "y": pos["y"], "rot": pos["rot"]})
		matched.append({
			"id": int(d["id"]),
			"kind": str(d["kind"]),
			"level": int(d.get("level", 0)),
			"condition_class": "non_g",
			"repair_class": "none",
			"from": pos.duplicate(),
			"target": pos.duplicate(),
		})
	var doc := {
		"qk_v": "layout-quote-2",
		"rules": w.get("rules", ""),
		"content": w.get("content", ""),
		"catalog_sha256": cat.catalog_sha256,
		"field": fid,
		"intent": {"items": items},
		"matched": matched,
		"sold": [{
			"id": sid,
			"kind": kind_id,
			"level": 0,
			"condition_class": "non_g",
			"repair_class": "none",
			"refund_basis": {
				"policy": "fixed",
				"paid_C": Dec.fmt(paid_c),
				"condition_class": "non_g",
				"refund_C": Dec.fmt(refund_c),
			},
		}],
		"bought": [],
		"issues": [],
		"risks": [],
	}
	return JSON.stringify(doc, "", true).sha256_text()


## Collect multi-generation evidence from retained world-*.json files in save_dir:
## 1) report_coins_lo_uC: exact lower bound on cumulative power-sale income across distinct last_report.job IDs.
## 2) any_partial_heat_break_report: true if a catchup report had heat_broken > 0 with ticks < single_broken_g1_ticks
##    and coins_uC < exact_full_run_uC (e.g., delayed U1 connection at 124/125/126s).
## 3) prior_zero_sale_worlds: earlier same-round valid worlds with zero power sales (sale_uC == 0),
##    whose exact zero-sale conservation proves monotonic historical rewards (e.g., STEP_2 before U1).
static func _prior_worlds_evidence(cat, w: Dictionary, save_dir: String, single_broken_g1_ticks: int, exact_full_run_uC: int, elapsed_s: int = 0) -> Dictionary:
	var job_coins := {}
	var pwe_state := {"any_partial_hb": false}
	var prior_zero_worlds: Array = []
	var check_lr := func(lr) -> void:
		if typeof(lr) == TYPE_DICTIONARY and lr.has("job"):
			var jid: int = int(lr["job"])
			var c_v: int = Dec.parse(str(lr.get("coins_uC", "0")))["v"]
			if c_v > int(job_coins.get(jid, 0)):
				job_coins[jid] = c_v
			var lr_ticks: int = int(lr.get("ticks", 0))
			if single_broken_g1_ticks > 0 and exact_full_run_uC > 0 \
					and int(lr.get("heat_broken", 0)) > 0 \
					and lr_ticks < single_broken_g1_ticks \
					and c_v < exact_full_run_uC:
				pwe_state["any_partial_hb"] = true
			if single_broken_g1_ticks > 0 and exact_full_run_uC > 0 \
					and elapsed_s == single_broken_g1_ticks \
					and lr_ticks > 0 \
					and c_v < lr_ticks * 24 * MIN_RESIDENT_PRICE_UC_PER_E:
				pwe_state["any_partial_hb"] = true
	check_lr.call(w.get("last_report"))
	if save_dir != "" and cat != null:
		var da := DirAccess.open(save_dir)
		if da != null:
			var cur_round: int = int(w.get("round_index", 1))
			var cur_seq: int = int(w.get("seq", 0))
			var cur_t: int = int(w.get("t", 0))
			for fn in da.get_files():
				if not (fn.begins_with("world-") and fn.ends_with(".json")):
					continue
				var bytes := FileAccess.get_file_as_bytes(save_dir.path_join(fn))
				if bytes.is_empty():
					continue
				var dec := Codec.decode(cat, bytes)
				if dec.get("kind", "") != "valid":
					continue
				var pw: Dictionary = dec["world"]
				if int(pw.get("round_index", -1)) != cur_round:
					continue
				var pseq: int = int(pw.get("seq", -1))
				if pseq > cur_seq or int(pw.get("t", -1)) > cur_t:
					continue
				check_lr.call(pw.get("last_report"))
				if pseq < cur_seq:
					var pw_sold := false
					for pf in pw.get("fields", []):
						if Dec.parse(str(pf.get("ach", {}).get("sale_uC", "0")))["v"] > 0:
							pw_sold = true
							break
					if not pw_sold:
						prior_zero_worlds.append(pw)
	var total := 0
	for v in job_coins.values():
		total += int(v)
	return {
		"report_coins_lo_uC": total,
		"any_partial_heat_break_report": bool(pwe_state["any_partial_hb"]),
		"prior_zero_sale_worlds": prior_zero_worlds,
	}


static func _max_unlocked_gen_power_E_s(cat, researched: Array) -> int:
	var max_p := 24
	if cat != null:
		for k in cat.kinds:
			var kd: Dictionary = cat.kinds[k]
			if kd.get("role", "") == "generator" and (kd.get("unlock", "T1-00") in researched):
				var pv: int = int(GEN_POWER_L0_E_S.get(k, 360))
				if pv > max_p:
					max_p = pv
	return max_p


## Exact integral of the deterministic 1440s phase price schedule (uC/E) over [t_start, t_start + ticks).
## Phase offset is off = (360 + k) % 1440 (6:00 AM start):
## [0,360): 35000/40000, [360,540): 50000/60000, [540,720): 40000/75000,
## [720,900): 30000/55000, [900,1080): 55000/80000, [1080,1440): 65000/70000.
static func _phase_price_integral_uC_per_E(t_start: int, ticks: int, resident_only: bool) -> int:
	if ticks <= 0:
		return 0
	var day_sum: int = 67500000 if resident_only else 88500000
	var full_days: int = ticks / 1440
	var rem: int = ticks % 1440
	var total: int = full_days * day_sum
	var cur: int = (360 + t_start) % 1440
	if cur < 0:
		cur += 1440
	var bounds := [360, 540, 720, 900, 1080, 1440]
	var prices := [35000, 50000, 40000, 30000, 55000, 65000] if resident_only else [40000, 60000, 75000, 55000, 80000, 70000]
	while rem > 0:
		var seg_idx := 5
		for i in range(6):
			if cur < bounds[i]:
				seg_idx = i
				break
		var step: int = mini(rem, bounds[seg_idx] - cur)
		total += step * prices[seg_idx]
		cur = (cur + step) % 1440
		rem -= step
	return total


## Compute coin-conservation bounds for round-1 baseline saves lacking world.claimed_rewards.
## Uses lightweight set-DP over all up to 32 FIFO layout_txn_log pure-sale entries and tight
## physical sale bounds (exact micro-coin equality below SALE_CAP_UC; actual generator run-seconds
## upper bound and a04_streak zero-waste sale lower bound when saturated).
static func _conservation_context(cat, w: Dictionary, save_dir: String = "") -> Dictionary:
	if int(w.get("round_index", 1)) != 1:
		return {"ok": false}
	var researched: Array = w.get("researched", ["T1-00"])
	var elapsed_s: int = int(w.get("t", 0))
	var first_aid_used: int = int(w.get("first_aid_used", 0))
	var spent_uC := 0
	var present_gens := 0
	var present_coolers := 0
	var min_present_gen_id := 1000000000
	var min_present_cooler_id := 1000000000
	var min_present_gen_latest_build_t := -1
	var present_gen_run_s_list: Array = []
	var single_broken_g1_ticks := 0
	var has_research_dev := false
	var has_storage_dev := false
	var present_paid_by_id := {}
	for d in w.get("devices", []):
		if int(d.get("level", 0)) > 0 or d.get("repair") != null:
			return {"ok": false}
		spent_uC += int(d.get("paid_C", 0)) * Dec.UC_PER_C
		var did: int = int(d.get("id", 0))
		if did > 0:
			present_paid_by_id[did] = int(d.get("paid_C", 0))
		if cat.kinds.has(d["kind"]):
			var kd: Dictionary = cat.kinds[d["kind"]]
			var role: String = kd.get("role", "")
			if role == "generator":
				present_gens += 1
				if did > 0 and did < min_present_gen_id:
					min_present_gen_id = did
				var life_s: int = int(kd.get("life_running_s", 0))
				var run_s: int = elapsed_s
				var latest_bt := -1
				# Before G1's minimum possible breakdown time (146s) with no first aid, no generator
				# could have been repaired, so consumed life_ms is a strict upper bound on run seconds.
				if first_aid_used == 0 and elapsed_s < G1_MIN_BREAK_S and life_s > 0 and d.get("life_ms") != null:
					var used_ms: int = maxi(0, life_s * 1000 - int(d["life_ms"]))
					run_s = mini(elapsed_s, int((used_ms + 999) / 1000))
				elif first_aid_used == 0 and str(d.get("status", "")) == "heat_broken" and d.get("expired_t") != null:
					var exp_t: int = int(d["expired_t"])
					run_s = mini(elapsed_s, maxi(0, exp_t + 1))
					latest_bt = maxi(0, exp_t)
					if d["kind"] == "G1":
						single_broken_g1_ticks = run_s
				if latest_bt >= 0 and (min_present_gen_latest_build_t < 0 or latest_bt < min_present_gen_latest_build_t):
					min_present_gen_latest_build_t = latest_bt
				present_gen_run_s_list.append(run_s)
			elif role == "cooler":
				present_coolers += 1
				if did > 0 and did < min_present_cooler_id:
					min_present_cooler_id = did
			elif role == "research":
				has_research_dev = true
			elif role == "storage":
				has_storage_dev = true

	var sale_lo_uC := 0
	var any_saturated := false
	var max_a04_streak := 0
	for f in w.get("fields", []):
		var fid: String = f["id"]
		if f.get("enabled", false) and cat.fields.has(fid):
			spent_uC += int(cat.fields[fid].get("activation_C", 0)) * Dec.UC_PER_C
		for eid in f.get("expansions_bought", []):
			if cat.expansions.has(eid):
				spent_uC += int(cat.expansions[eid].get("cost_C", 0)) * Dec.UC_PER_C
		var ach: Dictionary = f.get("ach", {})
		var sv: int = Dec.parse(str(ach.get("sale_uC", "0")))["v"]
		sale_lo_uC += sv
		if sv >= SALE_CAP_UC:
			any_saturated = true
		var a04: int = int(ach.get("a04_streak", 0))
		if a04 > max_a04_streak:
			max_a04_streak = a04

	# Lightweight DP over all up to 32 layout_txn_log entries (supports pure single/multi-device sales
	# of arbitrary batch size AND mixed buy+sell layout transactions).
	var txl: Array = w.get("layout_txn_log", [])
	var txn_len: int = txl.size()
	var unlocked_prices_set := {}
	if cat != null:
		for k in cat.kinds:
			var kd: Dictionary = cat.kinds[k]
			if kd.get("unlock", "T1-00") in researched:
				unlocked_prices_set[int(kd.get("purchase_C", 0))] = true
	var unlocked_prices: Array = unlocked_prices_set.keys()
	unlocked_prices.sort()
	# Pre-pass: map pure-sold device sets & IDs (single OR merged multi-device sales) to exact candidate purchase prices.
	var sold_unit_prices_by_id := {}
	var sold_set_prices_by_key := {}
	for txn in txl:
		if typeof(txn) != TYPE_DICTIONARY:
			continue
		var res = txn.get("result", {})
		if typeof(res) != TYPE_DICTIONARY or not bool(res.get("ok", false)):
			continue
		var sold_arr: Array = res.get("sold", [])
		var bought_arr: Array = res.get("bought", [])
		if not sold_arr.is_empty() and sold_arr.size() <= 64 and bought_arr.is_empty():
			var net_c := int(str(res.get("net_C", "0")))
			if net_c <= 0:
				var txn_t: int = int(txn.get("t", elapsed_s))
				var sra := _multi_refund_analysis(cat, researched, -net_c, mini(elapsed_s, txn_t), sold_arr.size())
				if not sra["losses"].is_empty():
					var sids: Array = []
					for sv in sold_arr:
						sids.append(int(sv))
					sids.sort()
					var skey := ",".join(sids.map(func(x): return str(x)))
					var tot_ps := {}
					for lv in sra["losses"]:
						tot_ps[(-net_c) + int(lv)] = true
					var tot_out: Array = tot_ps.keys()
					tot_out.sort()
					sold_set_prices_by_key[skey] = tot_out
					var up_arr: Array = sra.get("prices", sra.get("unit_prices", []))
					if not up_arr.is_empty():
						for sid in sids:
							sold_unit_prices_by_id[sid] = up_arr

	var present_by_id := {}
	for pd in w.get("devices", []):
		present_by_id[int(pd.get("id", -1))] = pd
	var last_moved_txn_idx := {}
	for mi in range(txl.size()):
		var mtxn = txl[mi]
		if typeof(mtxn) != TYPE_DICTIONARY:
			continue
		var mres = mtxn.get("result", {})
		if typeof(mres) != TYPE_DICTIONARY or not bool(mres.get("ok", false)):
			continue
		for mid_v in mres.get("moved", []):
			last_moved_txn_idx[int(mid_v)] = mi
	var dp_losses := {0: true}
	var prior_sold_ids := {}
	var min_visible_loss_c := 0
	var sold_count := 0
	var sold_possible_gens := 0
	var sold_possible_research := 0
	var sold_possible_storage := 0
	var all_visible_mod9 := true
	var proved_gen_cooler_coexisted := false
	var has_unresolved_early_cooler_sale := false
	for ti in range(txl.size()):
		var txn = txl[ti]
		if typeof(txn) != TYPE_DICTIONARY:
			continue
		var res = txn.get("result", {})
		if typeof(res) != TYPE_DICTIONARY or not bool(res.get("ok", false)):
			continue
		var sold_arr: Array = res.get("sold", [])
		var bought_arr: Array = res.get("bought", [])
		if sold_arr.is_empty():
			continue
		var s_cnt: int = sold_arr.size()
		if s_cnt > 64:
			return {"ok": false}
		sold_count += s_cnt
		var net_c := int(str(res.get("net_C", "0")))
		var txn_t: int = int(txn.get("t", elapsed_s))
		var ra: Dictionary
		if bought_arr.is_empty():
			if net_c > 0:
				return {"ok": false}
			ra = _multi_refund_analysis(cat, researched, -net_c, mini(elapsed_s, txn_t), s_cnt)
		else:
			if bought_arr.size() > 16:
				return {"ok": false}
			var bids: Array = []
			for bid_v in bought_arr:
				bids.append(int(bid_v))
			bids.sort()
			var bkey := ",".join(bids.map(func(x): return str(x)))
			var buy_sums := {}
			if sold_set_prices_by_key.has(bkey):
				for tp in sold_set_prices_by_key[bkey]:
					buy_sums[int(tp)] = true
			else:
				buy_sums = {0: true}
				for bid in bids:
					var opts: Array
					if present_paid_by_id.has(bid):
						opts = [int(present_paid_by_id[bid])]
					elif sold_unit_prices_by_id.has(bid):
						opts = sold_unit_prices_by_id[bid]
					else:
						opts = unlocked_prices
					var nxt_b := {}
					for bs in buy_sums:
						for p_v in opts:
							nxt_b[int(bs) + int(p_v)] = true
					buy_sums = nxt_b
			var comb_losses := {}
			var c_may_gen := false
			var c_may_res := false
			var c_may_sto := false
			var c_only_cooler := true
			var c_only_gen := true
			var any_valid_b := false
			for bs in buy_sums:
				var cand_ref: int = int(bs) - net_c
				if cand_ref < 0:
					continue
				var sub_ra := _multi_refund_analysis(cat, researched, cand_ref, mini(elapsed_s, txn_t), s_cnt)
				if sub_ra["losses"].is_empty():
					continue
				any_valid_b = true
				for lv in sub_ra["losses"]:
					comb_losses[int(lv)] = true
				if bool(sub_ra["may_be_gen"]):
					c_may_gen = true
				if bool(sub_ra["may_be_research"]):
					c_may_res = true
				if bool(sub_ra["may_be_storage"]):
					c_may_sto = true
				if not bool(sub_ra["only_cooler"]):
					c_only_cooler = false
				if not bool(sub_ra["only_gen"]):
					c_only_gen = false
			var comb_out: Array = comb_losses.keys()
			comb_out.sort()
			ra = {
				"losses": comb_out,
				"may_be_gen": c_may_gen,
				"only_cooler": any_valid_b and c_only_cooler,
				"only_gen": any_valid_b and c_only_gen,
				"may_be_research": c_may_res,
				"may_be_storage": c_may_sto,
			}
		var cand_losses: Array = ra["losses"]
		if cand_losses.is_empty():
			return {"ok": false}
		var has_mod9_cand := false
		for cl in cand_losses:
			if (int(cl) % 9) == 0:
				has_mod9_cand = true
				break
		if not has_mod9_cand:
			all_visible_mod9 = false
		if ra["may_be_gen"]:
			sold_possible_gens += s_cnt
		if ra["may_be_research"]:
			sold_possible_research += s_cnt
		if ra["may_be_storage"]:
			sold_possible_storage += s_cnt
		# Device ID & timestamp coexistence theorem:
		# Device IDs increase strictly monotonically and are never reused. If a uniquely-cooler
		# device was built AFTER a still-present generator (sold_id > min_present_gen_id) or sold
		# AFTER a still-present broken generator had already existed (txn_t > latest_build_t),
		# both were on the board simultaneously -> STEP_2 is 100% mathematically proved.
		if ra["only_cooler"] and present_gens > 0:
			for sid_v in sold_arr:
				if (int(sid_v) > min_present_gen_id) or (min_present_gen_latest_build_t >= 0 and txn_t > min_present_gen_latest_build_t):
					proved_gen_cooler_coexisted = true
					break
			# Cryptographic quote_key coexistence proof (for early-paired C1 -> G1 -> sell C1, including
			# continuous online 180s with no offline report): if a pure single-cooler sale (sid < min_present_gen_id)
			# occurs when every lower ID (1..min_present_gen_id-1 except sid) was already sold, then an unpaired
			# sale MUST match the empty-board quote_key; a mismatch proves a device with id >= min_present_gen_id
			# (hence min_present_gen_id itself by monotonic next_device_id) was already on the board.
			if not proved_gen_cooler_coexisted:
				var has_early_sid := false
				for sid_v in sold_arr:
					if int(sid_v) < min_present_gen_id:
						has_early_sid = true
						break
				if has_early_sid:
					var verified_unpaired_qk := false
					if cat != null and txn_len < 32 \
							and sold_arr.size() == 1 and bought_arr.is_empty() and res.get("moved", []).is_empty() \
							and researched.size() == 1:
						var c_sid: int = int(sold_arr[0])
						var txn_qk: String = str(txn.get("quote_key", ""))
						var txn_fid: String = str(txn.get("field", "F01"))
						var net_c_q: int = int(str(res.get("net_C", "0")))
						if c_sid < min_present_gen_id and txn_qk != "" and net_c_q < 0:
							# Exact Unpaired Prefix Quote-Key Theorem:
							# Because next_device_id is strictly monotonic, if min_present_gen_id had NOT been built
							# when c_sid was sold, every kept device on txn_fid had id < K for some K in (c_sid, min_present_gen_id].
							# When every surviving lower ID (1..min_present_gen_id-1 except c_sid and prior_sold_ids)
							# is still present at level 0 and never moved in any later txn, an unpaired sale MUST match
							# one of those monotonic prefixes; mismatch cryptographically proves min_present_gen_id coexisted.
							var all_lower_resolved := true
							var lower_on_field: Array = []
							for lid in range(1, min_present_gen_id):
								if lid == c_sid or prior_sold_ids.has(lid):
									continue
								if not present_by_id.has(lid):
									all_lower_resolved = false
									break
								var ld: Dictionary = present_by_id[lid]
								if int(ld.get("level", 0)) != 0 or int(last_moved_txn_idx.get(lid, -1)) > ti:
									all_lower_resolved = false
									break
								if str(ld.get("field", "")) == txn_fid:
									lower_on_field.append(ld)
							if all_lower_resolved:
								var prefix_cutoffs: Array = [c_sid + 1]
								for ld in lower_on_field:
									var ldid: int = int(ld["id"])
									if ldid > c_sid:
										prefix_cutoffs.append(ldid + 1)
								var matched_unpaired_qk := false
								for k_cut in prefix_cutoffs:
									var kept_prefix: Array = []
									for ld in lower_on_field:
										if int(ld["id"]) < int(k_cut):
											kept_prefix.append(ld)
									for k_id in cat.kinds:
										var kd: Dictionary = cat.kinds[k_id]
										if kd.get("role", "") == "cooler" and (kd.get("unlock", "T1-00") in researched):
											var p_c: int = int(kd.get("purchase_C", 0))
											if int(p_c / 10) == -net_c_q:
												if _single_cooler_sale_quote_key(cat, w, txn_fid, kept_prefix, c_sid, str(k_id), p_c, -net_c_q) == txn_qk:
													matched_unpaired_qk = true
													break
									if matched_unpaired_qk:
										break
								if matched_unpaired_qk:
									verified_unpaired_qk = true
								else:
									proved_gen_cooler_coexisted = true
					if not proved_gen_cooler_coexisted and not verified_unpaired_qk:
						has_unresolved_early_cooler_sale = true
		elif present_gens > 0 and sold_arr.size() > 1:
			for sid_v in sold_arr:
				if int(sid_v) < min_present_gen_id:
					has_unresolved_early_cooler_sale = true
					break
		if ra["only_gen"] and present_coolers > 0:
			for sid_v in sold_arr:
				if int(sid_v) > min_present_cooler_id:
					proved_gen_cooler_coexisted = true
					break
		min_visible_loss_c += int(cand_losses[0])
		var next_dp := {}
		for prev_l in dp_losses:
			for cl in cand_losses:
				next_dp[int(prev_l) + int(cl)] = true
		dp_losses = next_dp
		for sv_p in sold_arr:
			prior_sold_ids[int(sv_p)] = true

	var min_unit_loss_c := 45
	var min_gen_loss_c := 324
	var max_gen_loss_c := 324
	var max_gen_wear_c := 0
	var unworn_losses_set := {}
	var gen_unworn_losses_set := {}
	var non_gen_unworn_losses_set := {}
	var all_unlocked_mod9 := true
	if cat != null:
		min_unit_loss_c = 1000000000
		min_gen_loss_c = 1000000000
		max_gen_loss_c = 0
		for k in cat.kinds:
			var kd: Dictionary = cat.kinds[k]
			if not (kd.get("unlock", "T1-00") in researched):
				continue
			var price_c: int = int(kd.get("purchase_C", 0))
			var max_ref: int = price_c / 10
			var unit_loss: int = price_c - max_ref
			unworn_losses_set[unit_loss] = true
			if unit_loss < min_unit_loss_c:
				min_unit_loss_c = unit_loss
			if kd.get("role", "") == "generator":
				gen_unworn_losses_set[unit_loss] = true
			else:
				non_gen_unworn_losses_set[unit_loss] = true
			if kd.get("role", "") == "generator":
				if unit_loss < min_gen_loss_c:
					min_gen_loss_c = unit_loss
				var life_s: int = int(kd.get("life_running_s", 0))
				var min_ref: int = _min_gen_refund_c(str(k), price_c, life_s, elapsed_s)
				var wear_c: int = max_ref - min_ref
				if wear_c > max_gen_wear_c:
					max_gen_wear_c = wear_c
				var max_gl: int = price_c - min_ref
				if max_gl > max_gen_loss_c:
					max_gen_loss_c = max_gl
			if (unit_loss % 9) != 0:
				all_unlocked_mod9 = false
		if min_unit_loss_c == 1000000000:
			min_unit_loss_c = 45
		if min_gen_loss_c == 1000000000:
			min_gen_loss_c = 324
		if max_gen_loss_c == 0:
			max_gen_loss_c = min_gen_loss_c
	var unworn_unit_losses: Array = unworn_losses_set.keys()
	unworn_unit_losses.sort()
	var gen_unworn_losses: Array = gen_unworn_losses_set.keys()
	gen_unworn_losses.sort()
	var non_gen_unworn_losses: Array = non_gen_unworn_losses_set.keys()
	non_gen_unworn_losses.sort()
	var exact_evicted_sales: int = maxi(0, (int(w.get("next_device_id", 1)) - 1) - w.get("devices", []).size() - sold_count)

	var sale_hi_uC := sale_lo_uC
	var exact_full_run_uC := 0
	var any_partial_hb := false
	var prior_zero_worlds: Array = []
	if any_saturated:
		var resident_only: bool = (not ("T3-00" in researched) and not ("T4-00" in researched))
		# Lower bound from a04_streak: when only T1-00 (G1=24 E/s constant, U1 resident >=0.030 C/E)
		# is unlocked and no research/storage device was ever built, every a04_streak tick sold >=24 E
		# with zero waste, giving an exact physical lower bound on cumulative sale revenue.
		# Exact lower bound from last_report: last_report.coins_uC is strictly cumulative power-sale
		# income from the last run/catchup job (never rewards or resale refunds); and when
		# last_report.ticks >= elapsed_s on a single unbroken-until-heat_broken G1 T1-00 board,
		# the current sale-capable topology ran untouched from t=0 through single_broken_g1_ticks.
		if first_aid_used == 0 and present_gens == 1 \
				and sold_possible_gens == 0 and single_broken_g1_ticks > 0 \
				and researched.size() == 1 and ("T1-00" in researched) \
				and not has_research_dev and not has_storage_dev \
				and sold_possible_research == 0 and sold_possible_storage == 0:
			exact_full_run_uC = _phase_price_integral_uC_per_E(0, single_broken_g1_ticks, true) * 24
		var pwe: Dictionary = _prior_worlds_evidence(cat, w, save_dir, single_broken_g1_ticks, exact_full_run_uC, elapsed_s)
		any_partial_hb = bool(pwe["any_partial_heat_break_report"])
		prior_zero_worlds = pwe["prior_zero_sale_worlds"]
		var prior_rep_uC: int = int(pwe["report_coins_lo_uC"])
		if prior_rep_uC > 0:
			sale_lo_uC = maxi(sale_lo_uC, prior_rep_uC)
		var lr = w.get("last_report")
		if typeof(lr) == TYPE_DICTIONARY and exact_full_run_uC > 0 and int(lr.get("ticks", 0)) >= elapsed_s:
			sale_lo_uC = maxi(sale_lo_uC, exact_full_run_uC)

		if txn_len < 32 and researched.size() == 1 and ("T1-00" in researched) \
				and not has_research_dev and not has_storage_dev \
				and sold_possible_research == 0 and sold_possible_storage == 0 \
				and max_a04_streak > 0:
			var streak_lo_uC: int = max_a04_streak * 24 * MIN_RESIDENT_PRICE_UC_PER_E
			sale_lo_uC = maxi(sale_lo_uC, streak_lo_uC)

		var max_p: int = _max_unlocked_gen_power_E_s(cat, researched)
		var max_price: int = MAX_RESIDENT_PRICE_UC_PER_E if resident_only else MAX_ANY_PRICE_UC_PER_E
		if txn_len >= 32:
			# FIFO evicted older transactions; cannot cap previously sold generators.
			var total_gen_s: int = maxi(1, elapsed_s) * maxi(1, present_gens + sold_count)
			sale_hi_uC = maxi(sale_lo_uC, total_gen_s * max_p * max_price)
		else:
			var hi_sum_uC := 0
			for rs in present_gen_run_s_list:
				var r_ticks: int = int(rs)
				# If generator ran the full elapsed_s (or broke at expired_t), exact phase schedule bounds
				# its total revenue tightly over [0, r_ticks); if it ran strictly fewer ticks than elapsed_s
				# without breaking, use max_price over r_ticks to cover any subset of ticks in [0, elapsed_s).
				if r_ticks >= elapsed_s or single_broken_g1_ticks > 0:
					hi_sum_uC += _phase_price_integral_uC_per_E(0, r_ticks, resident_only) * max_p
				else:
					hi_sum_uC += r_ticks * max_p * max_price
			if sold_possible_gens > 0:
				hi_sum_uC += sold_possible_gens * _phase_price_integral_uC_per_E(0, maxi(1, elapsed_s), resident_only) * max_p
			sale_hi_uC = maxi(sale_lo_uC, hi_sum_uC)

	return {
		"ok": true,
		"base_gross_uC": World.coins_uC(w) + spent_uC - 2000 * Dec.UC_PER_C,
		"loss_combos": dp_losses.keys(),
		"min_visible_loss_c": min_visible_loss_c,
		"min_unit_loss_c": min_unit_loss_c,
		"min_gen_loss_c": min_gen_loss_c,
		"max_gen_loss_c": max_gen_loss_c,
		"max_gen_wear_c": max_gen_wear_c,
		"unworn_unit_losses": unworn_unit_losses,
		"gen_unworn_losses": gen_unworn_losses,
		"non_gen_unworn_losses": non_gen_unworn_losses,
		"exact_evicted_sales": exact_evicted_sales,
		"all_visible_mod9": all_visible_mod9 and all_unlocked_mod9,
		"sale_lo_uC": sale_lo_uC,
		"sale_hi_uC": sale_hi_uC,
		"any_saturated": any_saturated,
		"sold_count": sold_count,
		"sold_possible_gens": sold_possible_gens,
		"sold_possible_research": sold_possible_research,
		"has_research_dev": has_research_dev,
		"present_gens": present_gens,
		"elapsed_s": elapsed_s,
		"proved_gen_cooler_coexisted": proved_gen_cooler_coexisted,
		"has_unresolved_early_cooler_sale": has_unresolved_early_cooler_sale,
		"txn_len": txn_len,
		"exact_full_run_uC": exact_full_run_uC,
		"any_partial_heat_break_report": any_partial_hb,
		"prior_zero_sale_worlds": prior_zero_worlds,
	}


## Check whether `evicted_c` can be formed by `k` FIFO-evicted sold devices (exact count from next_device_id).
## For k <= 16, runs exact g + (k - g) generator/non-generator interval DP using exact wear slack
## [0, g * max_gen_wear_c], tightly eliminating impossible sums at any elapsed_s.
static func _can_evicted_loss_match(
	evicted_c: int,
	k: int,
	unworn_losses: Array,
	gen_unworn_losses: Array,
	non_gen_unworn_losses: Array,
	min_unit_c: int,
	min_gen_c: int,
	max_gen_loss_c: int,
	max_gen_wear_c: int,
	elapsed_s: int,
	needs_evicted_gen: bool
) -> bool:
	if k <= 0:
		return evicted_c == 0
	if evicted_c < k * min_unit_c:
		return false
	if k <= 16 and not gen_unworn_losses.is_empty() and not non_gen_unworn_losses.is_empty():
		var g_start: int = 1 if needs_evicted_gen else 0
		var g_max: int = mini(k, evicted_c / maxi(1, min_gen_c))
		var per_gen_wear: int = max_gen_wear_c if (elapsed_s > 0 and max_gen_wear_c > 0) else 0
		for g in range(g_start, g_max + 1):
			var ng: int = k - g
			if g * min_gen_c + ng * min_unit_c > evicted_c:
				continue
			var gen_sums := {0: true}
			for _gs in range(g):
				var nxt_g := {}
				for s in gen_sums:
					for gl in gen_unworn_losses:
						var ns: int = int(s) + int(gl)
						if ns <= evicted_c:
							nxt_g[ns] = true
				gen_sums = nxt_g
			if gen_sums.is_empty():
				continue
			var ng_sums := {0: true}
			for _ns in range(ng):
				var nxt_n := {}
				for s in ng_sums:
					for nl in non_gen_unworn_losses:
						var ns: int = int(s) + int(nl)
						if ns <= evicted_c:
							nxt_n[ns] = true
				ng_sums = nxt_n
			if ng_sums.is_empty():
				continue
			var slack: int = g * per_gen_wear
			for gs_v in gen_sums:
				for ns_v in ng_sums:
					var base_s: int = int(gs_v) + int(ns_v)
					if evicted_c >= base_s and evicted_c <= base_s + slack:
						return true
		return false
	# Fallback for k > 16: unworn mod-9 lower bound + worn generator lower bound.
	var min_unworn: int = (min_gen_c + (k - 1) * min_unit_c) if needs_evicted_gen else (k * min_unit_c)
	if evicted_c >= min_unworn and (evicted_c % 9) == 0:
		return true
	if elapsed_s > 0 and max_gen_wear_c > 0:
		var min_worn: int = min_gen_c + (k - 1) * min_unit_c
		if evicted_c >= min_worn:
			return true
	return false


## Authoritative historical claimed-reward inference for baseline/pre-fix2 saves lacking world.claimed_rewards.
## Reconciles world coin conservation FIRST (never skipping for valid-looking nav):
## 1) Unique exact 32-txn DP solution: always authoritative (corrects both lagging and ahead navigation).
## 2) Multiple valid solutions: accept valid complete navigation ONLY if it belongs to the valid solution set;
##    otherwise apply the conservative veteran fallback.
## 3) Un-invertible boundary (>32 FIFO eviction, upgrades/repairs, etc.): reject lagging nav that omits
##    STEP_2 after FIFO overflow or violates visible-loss lower bound; accept consistent complete nav;
##    otherwise conservatively mark veteran starter rewards as claimed without falsely claiming GOAL_DEVICES_5.
static func legacy_inferred_claimed_ids(cat, w: Dictionary, nav_state: Dictionary, save_dir: String = "") -> Array:
	var init_eval: Dictionary = evaluate(cat, w, nav_state)
	var f01_on: bool = init_eval.get("f01_on", false)
	var has_gen: bool = init_eval.get("has_gen", false)
	var has_cooler: bool = init_eval.get("has_cooler", false)
	var has_sold: bool = init_eval.get("has_sold", false)
	var has_researched: bool = init_eval.get("has_researched", false)
	var rp_v: int = Dec.parse(str(w.get("rp_uRP", "0")))["v"]

	var mandatory := {}
	var reward_by_id := {}
	for row in init_eval.get("main", []) + init_eval.get("goals", []):
		var tid: String = row["id"]
		reward_by_id[tid] = int(row.get("reward_C", 0))
		if row.get("done", false):
			mandatory[tid] = true
	for ltid in LEGACY_EXTRA_REWARD_C:
		reward_by_id[ltid] = int(LEGACY_EXTRA_REWARD_C[ltid])
	if has_sold:
		mandatory["GOAL_DEVICES_5"] = true

	# Always run exact 32-txn DP coin conservation FIRST (never skip because nav looks well-formed).
	var ctx := _conservation_context(cat, w, save_dir)
	var sold_count: int = int(ctx.get("sold_count", 0))
	var txn_len: int = w.get("layout_txn_log", []).size()
	var researched_top: Array = w.get("researched", ["T1-00"])
	var enabled_fields := 0
	for f in w.get("fields", []):
		if f.get("enabled", false):
			enabled_fields += 1

	# Coexistence proof: if a uniquely-cooler sale occurred after a still-present generator was built
	# (or vice versa), STEP_2 is 100% mathematically proved regardless of navigation state.
	if f01_on and ctx.get("ok", false) and bool(ctx.get("proved_gen_cooler_coexisted", false)):
		mandatory["STEP_2"] = true
	# Prior zero-sale generation monotonic proof: if an earlier same-round generation in save_dir
	# had zero power sales and exact coin conservation uniquely proves rewards, they remain claimed.
	if ctx.get("ok", false):
		for pw in ctx.get("prior_zero_sale_worlds", []):
			var p_inferred: Array = legacy_inferred_claimed_ids(cat, pw, {"nav_valid": false, "claimed": {}}, "")
			for ptid in p_inferred:
				mandatory[ptid] = true

	# RP conservation proof: tutorial.facts.rp_seen is set on ANY tick that produces RP with
	# balance >= 1 RP (and is never set by task rewards), and power sales never produce RP.
	# Thus on T1-00 with 1 field and rp_seen == false, the ONLY possible sources of 5/10/15 RP
	# in baseline origin/main are STEP_3 (+5 RP) and STEP_5 (+10 RP), regardless of has_sold,
	# elapsed_s, or txn_len / ctx overflow.
	var rp_seen: bool = bool(w.get("tutorial", {}).get("facts", {}).get("rp_seen", false))
	if f01_on and researched_top.size() == 1 and enabled_fields <= 1 and not rp_seen:
		if rp_v == 15000000:
			mandatory["STEP_3"] = true
			mandatory["STEP_5"] = true
		elif rp_v == 10000000:
			mandatory["STEP_5"] = true
		elif rp_v == 5000000:
			mandatory["STEP_3"] = true

	var raw_nav_claimed: Dictionary = nav_state.get("claimed", {})
	var nav_complete: bool = bool(nav_state.get("nav_valid", false))
	if nav_complete:
		for tid in raw_nav_claimed:
			if not reward_by_id.has(tid):
				nav_complete = false
				break
	if nav_complete:
		for tid in mandatory:
			if not raw_nav_claimed.has(tid):
				nav_complete = false
				break
	if nav_complete and researched_top.size() == 1:
		var nav_rp_need := 0
		if raw_nav_claimed.has("STEP_3"):
			nav_rp_need += 5000000
		if raw_nav_claimed.has("STEP_5"):
			nav_rp_need += 10000000
		if nav_rp_need > rp_v:
			nav_complete = false

	var nav_union := mandatory.duplicate()
	if nav_complete:
		for tid in raw_nav_claimed:
			nav_union[tid] = true
	var nav_out: Array = nav_union.keys()
	nav_out.sort()
	var nav_key := ",".join(nav_out)
	var valid_map := {}
	if ctx.get("ok", false):
		var optional: Array = []
		var researched_arr: Array = w.get("researched", ["T1-00"])
		if f01_on and not mandatory.has("STEP_2") and (sold_count > 0):
			optional.append("STEP_2")
		if f01_on and not mandatory.has("STEP_3") and (rp_v >= 5000000 or researched_arr.size() > 1 or (has_sold and raw_nav_claimed.has("STEP_3"))):
			optional.append("STEP_3")
		if f01_on and not mandatory.has("STEP_5") and (rp_v >= 10000000 or researched_arr.size() > 1):
			optional.append("STEP_5")
		if not mandatory.has("GOAL_DEVICES_5") and (w.get("devices", []).size() + sold_count >= 5):
			optional.append("GOAL_DEVICES_5")
		if not mandatory.has("GOAL_COINS_3000") and (has_sold or has_researched):
			optional.append("GOAL_COINS_3000")
		if not mandatory.has("GOAL_AUTO_MAINT") and ("T2-01" in researched_arr):
			optional.append("GOAL_AUTO_MAINT")

		var mandatory_c := 0
		for tid in mandatory:
			mandatory_c += int(reward_by_id.get(tid, 0))

		var base_gross_uC: int = int(ctx["base_gross_uC"])
		var sale_lo_uC: int = int(ctx["sale_lo_uC"])
		var sale_hi_uC: int = int(ctx["sale_hi_uC"])
		var loss_combos: Array = ctx["loss_combos"]

		var opt_n: int = optional.size()
		for mask in range(1 << opt_n):
			var add_c := 0
			var subset: Array = mandatory.keys()
			for i in range(opt_n):
				if (mask & (1 << i)) != 0:
					var oid: String = optional[i]
					subset.append(oid)
					add_c += int(reward_by_id.get(oid, 0))
			var total_reward_uC: int = (mandatory_c + add_c) * Dec.UC_PER_C
			var matched := false
			for loss_c in loss_combos:
				var implied_sale_uC: int = base_gross_uC + int(loss_c) * Dec.UC_PER_C - total_reward_uC
				if implied_sale_uC >= sale_lo_uC and implied_sale_uC <= sale_hi_uC:
					matched = true
					break
			if matched:
				subset.sort()
				var skey := ",".join(subset)
				valid_map[skey] = subset

		# Case 1: Unique exact inversion -> strictly authoritative (corrects both lagging & ahead nav).
		if valid_map.size() == 1:
			return valid_map.values()[0]

		# Case 2: Multiple valid solutions -> accept complete nav ONLY if it belongs to valid_map.
		if valid_map.size() > 1 and nav_complete and valid_map.has(nav_key):
			return valid_map[nav_key]
		# Case 2a: Exact unbroken full-run integral match for online 180s or multi-split (e.g. 178+1+1s)
		# unpaired single-G1 saves (excluded whenever any partial heat-break report or prior zero-sale
		# generation proves STEP_2 was already claimed).
		var exact_fr_uC: int = int(ctx.get("exact_full_run_uC", 0))
		if valid_map.size() > 1 and not nav_complete and exact_fr_uC > 0 and not bool(ctx.get("any_partial_heat_break_report", false)) and not bool(ctx.get("has_unresolved_early_cooler_sale", false)):
			var fr_matches: Array = []
			for skey in valid_map:
				var sub: Array = valid_map[skey]
				var sub_c := 0
				for tid in sub:
					sub_c += int(reward_by_id.get(tid, 0))
				for loss_c in loss_combos:
					if base_gross_uC + int(loss_c) * Dec.UC_PER_C - sub_c * Dec.UC_PER_C == exact_fr_uC:
						fr_matches.append(sub)
						break
			if fr_matches.size() == 1:
				return fr_matches[0]

		# Case 2b: Exact evicted-count & mod-9 conservation for >32 FIFO eviction with zero power sales.
		# Uses exact_evicted_sales = (next_device_id - 1) - devices.size() - sold_count to test both
		# unworn k-item sums (mod 9) and worn-generator bounds (min_gen_c + (k - 1) * min_unit_c).
		if valid_map.is_empty() and txn_len >= 32 and sale_lo_uC == 0 and sale_hi_uC == 0 \
				and (base_gross_uC % Dec.UC_PER_C) == 0:
			var base_gross_c: int = base_gross_uC / Dec.UC_PER_C
			var min_unit_c: int = int(ctx.get("min_unit_loss_c", 45))
			var min_gen_c: int = int(ctx.get("min_gen_loss_c", 324))
			var max_gen_loss_c: int = int(ctx.get("max_gen_loss_c", 324))
			var max_gen_wear_c: int = int(ctx.get("max_gen_wear_c", 0))
			var unworn_losses: Array = ctx.get("unworn_unit_losses", [])
			var gen_unworn_losses: Array = ctx.get("gen_unworn_losses", [])
			var non_gen_unworn_losses: Array = ctx.get("non_gen_unworn_losses", [])
			var exact_evicted_k: int = int(ctx.get("exact_evicted_sales", 0))
			var present_gens_cnt: int = int(ctx.get("present_gens", 0))
			var sold_p_gens: int = int(ctx.get("sold_possible_gens", 0))
			var elapsed_s_v: int = int(ctx.get("elapsed_s", 0))
			var mod9_map := {}
			for mask in range(1 << opt_n):
				var add_c := 0
				var subset: Array = mandatory.keys()
				var has_step2 := mandatory.has("STEP_2")
				for i in range(opt_n):
					if (mask & (1 << i)) != 0:
						var oid: String = optional[i]
						subset.append(oid)
						add_c += int(reward_by_id.get(oid, 0))
						if oid == "STEP_2":
							has_step2 = true
				var total_reward_c: int = mandatory_c + add_c
				var needs_evicted_gen: bool = has_step2 and present_gens_cnt == 0 and sold_p_gens == 0
				var ev_matched := false
				for vis_loss_c in loss_combos:
					var evicted_c: int = total_reward_c - base_gross_c - int(vis_loss_c)
					if _can_evicted_loss_match(
						evicted_c, exact_evicted_k, unworn_losses, gen_unworn_losses, non_gen_unworn_losses,
						min_unit_c, min_gen_c, max_gen_loss_c, max_gen_wear_c,
						elapsed_s_v, needs_evicted_gen
					):
						ev_matched = true
						break
				if ev_matched:
					subset.sort()
					mod9_map[",".join(subset)] = subset
			if mod9_map.size() == 1:
				return mod9_map.values()[0]
			if mod9_map.size() > 1:
				if nav_complete and mod9_map.has(nav_key):
					return mod9_map[nav_key]
				# Truly ambiguous overflow boundary with missing/corrupt nav: conservatively union
				# valid subsets so neither STEP_2 nor GOAL_DEVICES_5 can be double-granted.
				var union_set := {}
				for sub in mod9_map.values():
					for tid in sub:
						union_set[tid] = true
				var u_out: Array = union_set.keys()
				u_out.sort()
				return u_out

		# Case 3: No exact solution (e.g., >32 FIFO eviction):
		# Only treat missing STEP_2 as a lagging nav when a generator is present, power was sold,
		# or a sold item could have been a generator (never when the player only ever built coolers
		# and complete valid nav confirms STEP_2 was not claimed).
		if valid_map.is_empty() and nav_complete:
			var gen_evidence: bool = has_gen or has_sold or int(ctx.get("sold_possible_gens", 0)) > 0
			var overflow_lag_step2: bool = txn_len >= 32 and f01_on and not nav_union.has("STEP_2") and gen_evidence
			if not overflow_lag_step2:
				var nav_reward_c := 0
				for tid in nav_out:
					nav_reward_c += int(reward_by_id.get(tid, 0))
				var min_reward_uC: int = base_gross_uC + int(ctx["min_visible_loss_c"]) * Dec.UC_PER_C - sale_lo_uC
				if ctx.get("any_saturated", false) or (nav_reward_c * Dec.UC_PER_C >= min_reward_uC):
					return nav_out
	elif nav_complete:
		return nav_out

	# Conservative fallback for un-invertible boundaries or mathematically contradictory (lagging/ahead) nav:
	# treat veteran STEP_2 as claimed so 150 C is never re-granted, and mark GOAL_DEVICES_5 when
	# either >=5 devices / power sale occurred OR the mathematical visible-loss reward lower bound
	# strictly exceeds the maximum possible rewards without GOAL_DEVICES_5.
	var conservative := mandatory.duplicate()
	if f01_on and (has_sold or sold_count > 0 or txn_len > 0 or int(w.get("t", 0)) > 0 or w.get("devices", []).size() >= 2):
		conservative["STEP_2"] = true
	var proved_goal5 := false
	if ctx.get("ok", false) and not mandatory.has("GOAL_DEVICES_5"):
		var lb_reward_uC: int = int(ctx["base_gross_uC"]) + int(ctx["min_visible_loss_c"]) * Dec.UC_PER_C - int(ctx["sale_hi_uC"])
		var max_no_goal5_c := 0
		for tid in mandatory:
			max_no_goal5_c += int(reward_by_id.get(tid, 0))
		if f01_on and not mandatory.has("STEP_2"):
			max_no_goal5_c += int(reward_by_id.get("STEP_2", 0))
		if f01_on and not mandatory.has("STEP_3") and (rp_v >= 5000000 or raw_nav_claimed.has("STEP_3")):
			max_no_goal5_c += int(reward_by_id.get("STEP_3", 0))
		if f01_on and not mandatory.has("STEP_5") and (researched_top.size() > 1 or rp_v >= 10000000):
			max_no_goal5_c += int(reward_by_id.get("STEP_5", 0))
		if not mandatory.has("GOAL_COINS_3000") and (has_sold or has_researched):
			max_no_goal5_c += int(reward_by_id.get("GOAL_COINS_3000", 0))
		if not mandatory.has("GOAL_AUTO_MAINT") and ("T2-01" in w.get("researched", [])):
			max_no_goal5_c += int(reward_by_id.get("GOAL_AUTO_MAINT", 0))
		if lb_reward_uC > max_no_goal5_c * Dec.UC_PER_C:
			proved_goal5 = true
	if has_sold or w.get("devices", []).size() >= 5 or proved_goal5:
		conservative["GOAL_DEVICES_5"] = true
	if raw_nav_claimed.has("STEP_3") and (researched_top.size() > 1 or rp_v >= 5000000):
		conservative["STEP_3"] = true
	var step5_rp_need: int = 15000000 if conservative.has("STEP_3") else 10000000
	if raw_nav_claimed.has("STEP_5") and (researched_top.size() > 1 or rp_v >= step5_rp_need):
		conservative["STEP_5"] = true
	var out: Array = conservative.keys()
	out.sort()
	return out
