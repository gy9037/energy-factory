extends SceneTree
## FT-04 headless model runner: economy compile, phase clock, tech factors, apportion (K-05),
## per-field routing (EV01–EV08, storage feasibility), the one-second step on real worlds
## (bootstrap, bottlenecks, market cap and price per phase, multi-U/R split, storage, gas), heat,
## cooling share, wear, overheat, expiry class, repair completion and the G6 carry (M-18..M-21),
## random worlds against independent flow (M-14) and heat (M-18) oracles, determinism, fault barrier,
## research command. Auto-maintenance / first aid (FT-05) are not in the step.
## Run: HOME=/tmp/godot-home Godot --headless --path <worktree> --script tests/formal/ft04_model_runner.gd \
##        ++ --out=<abs json path>
## Writes only to --out. Exit code 0 only if every check passed.

const Catalog = preload("res://src/formal/content/catalog.gd")
const World = preload("res://src/formal/model/world.gd")
const Commands = preload("res://src/formal/model/commands.gd")
const Dec = preload("res://src/formal/model/dec.gd")
const Econ = preload("res://src/formal/model/econ.gd")
const Flow = preload("res://src/formal/model/flow.gd")
const Tick = preload("res://src/formal/model/tick.gd")
const Tech = preload("res://src/formal/model/tech.gd")
const Thermal = preload("res://src/formal/model/thermal.gd")

## FT-01 content values restated for the heat checks (not read from the compiled rates):
## heat per running tick by level (1 / 1.25 / 1.60), life, cooling by level (1 / 1.40 / 2.00),
## G6 rated output by level without T5-01 (T5-01 × 1.10).
const HEAT := {"G1": [1000, 1250, 1600], "G2": [0, 0, 0], "G3": [0, 0, 0], "G4": [8000, 10000, 12800],
	"G5": [28000, 35000, 44800], "G6": [6000, 7500, 9600]}
const LIFE := {"G1": 600000, "G2": 1800000, "G3": 2400000, "G4": 900000, "G5": 1200000, "G6": 600000}
const COOL := {"C1": [3000, 4200, 6000], "C2": [12000, 16800, 24000], "C3": [40000, 56000, 80000]}
const G6_RATED := [140000, 182000, 238000]
const HV := ["out", "add_mH", "cut_mH", "wear_ms", "cooled_mH", "over_ms", "heat_mH", "life_ms", "status"]

const PH_NIGHT := 0
const PH_MORNING := 1
const PH_FORENOON := 2
const PH_NOON := 3
const PH_AFTERNOON := 4
const PH_EVENING := 5

var cat
var eco
var results: Array = []
var cur := ""
var timing := {}


func _initialize() -> void:
	var out := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.substr(6)
	var t0 := Time.get_ticks_msec()
	cur = "M-00"
	var lr: Dictionary = Catalog.load_dir()
	ok("catalog loads", lr["ok"], str(lr["error_file"]) + " " + str(lr["error"]))
	var er: Dictionary = Econ.load_dir()
	ok("economy compiles from the same content dir", er["ok"], er["error"])
	if not lr["ok"] or not er["ok"]:
		_finish(out, t0)
		return
	cat = lr["catalog"]
	eco = er["eco"]
	m01_compile()
	m02_phase()
	m03_factors()
	m04_apportion()
	m05_vectors()
	m06_storage_feasibility()
	m07_bootstrap()
	m08_grid()
	m09_market()
	m10_research_split()
	m11_storage_gas()
	m12_generator_states()
	m13_research_command()
	m18_cooling()
	m19_overheat()
	m20_repair()
	m21_g6_carry()
	m14_random_oracle()
	m15_determinism()
	m16_fault_barrier()
	m17_timing()
	_finish(out, t0)


func _finish(out: String, t0: int) -> void:
	var fails := 0
	for r in results:
		if not r["ok"]:
			fails += 1
			print("FAIL ", r["id"], " ", r["name"], " :: ", r["detail"])
	var summary := {"runner": "tests/formal/ft04_model_runner.gd", "checks": results.size(), "failures": fails,
		"elapsed_ms": Time.get_ticks_msec() - t0, "engine": Engine.get_version_info()["string"],
		"timing": timing, "results": results}
	if out != "":
		var f := FileAccess.open(out, FileAccess.WRITE)
		f.store_string(JSON.stringify(summary, " ", false))
		f.close()
	print("FT04_MODEL checks=%d failures=%d elapsed_ms=%d" % [results.size(), fails, summary["elapsed_ms"]])
	quit(0 if fails == 0 else 1)


func ok(name: String, cond: bool, detail = "") -> bool:
	results.append({"id": cur, "name": name, "ok": cond, "detail": str(detail)})
	return cond


func eq(name: String, got, want) -> bool:
	return ok(name, got == want, "got=%s want=%s" % [str(got), str(want)])


static func codes(reasons: Array) -> Array:
	var out: Array = []
	for r in reasons:
		out.append(r["code"] + ("" if r["arg"] == null else ":" + str(r["arg"])))
	out.sort()
	return out


func ref_cases() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(Catalog.DEFAULT_DIR.path_join("reference-cases.json")))


func content_data() -> Dictionary:
	var data := {}
	for n in Econ.FILES:
		data[n] = JSON.parse_string(FileAccess.get_file_as_string(Catalog.DEFAULT_DIR.path_join(n)))
	return data


func bootstrap() -> Dictionary:
	var w := World.new_world(cat, 0)
	for b in ref_cases()["bootstrap_F01"]:
		var r := Commands.build(cat, w, "F01", b["kind"], int(b["anchor"][0]), int(b["anchor"][1]), int(b["rotation"]))
		if not r["ok"]:
			push_error("bootstrap build failed " + str(r["reasons"]))
			return {}
		w = r["world"]
	return w


## Legal F01 world (World.validate = []): Commands bootstrap; RP injected and T1-01, T1-02, T2-00
## bought with the research command; coins injected and 3 more G1 + 1 S1 placed with Commands.build
## at the first free anchor (row-major scan, rotation 0); then coins / RP set to 0. At t=0 one tick
## sells, researches and charges the battery.
func legal_storage_world() -> Dictionary:
	var w := bootstrap()
	w["rp_uRP"] = Dec.fmt(660 * Tech.URP_PER_RP)
	for n in ["T1-01", "T1-02", "T2-00"]:
		var r := Tech.research(cat, w, n)
		if not r["ok"]:
			push_error("legal_storage_world research %s failed %s" % [n, str(r["reasons"])])
			return {}
		w = r["world"]
	w["coins_uC"] = Dec.fmt(10000 * Dec.UC_PER_C)
	for kind in ["G1", "G1", "G1", "S1"]:
		var placed := false
		for y in 32:
			for x in 32:
				if not placed:
					var r := Commands.build(cat, w, "F01", kind, x, y, 0)
					if r["ok"]:
						w = r["world"]
						placed = true
		if not placed:
			push_error("legal_storage_world: no free anchor for " + kind)
			return {}
	w["coins_uC"] = "0"
	w["rp_uRP"] = "0"
	return w


## Device row appended without placement rules. The flow reads kind/level/field only; cooling
## also reads the placement of G and C rows, so (x, y, rot) may be given (default (0,0) r0).
func add(w: Dictionary, fid: String, kind: String, level := 0, x := 0, y := 0, rot := 0) -> Dictionary:
	var d := World.new_device(cat, w["next_device_id"], kind, fid, x, y, rot)
	d["level"] = level
	w["next_device_id"] += 1
	w["devices"].append(d)
	return d


## Empty world with only field fid enabled and the four network stages (one each, L0).
func grid_world(fid := "F01", t := 0) -> Dictionary:
	var w := World.new_world(cat, 0)
	w["t"] = t
	for fr in w["fields"]:
		fr["enabled"] = fr["id"] == fid
	for k in ["N1", "N2", "N3", "N4"]:
		add(w, fid, k)
	return w


func uc(w: Dictionary) -> int:
	return World.coins_uC(w)


func urp(w: Dictionary) -> int:
	return Dec.parse(w["rp_uRP"])["v"]


## First (only) field report of a step.
static func fo(rep: Dictionary) -> Dictionary:
	return rep["fields"][0]["out"] if rep["fields"].size() > 0 else {}


## Heat record of generator id in a step report: [out, add, cut, wear, cooled, over, heat, life, status].
static func hv(rep: Dictionary, id: int) -> Array:
	for f in rep["fields"]:
		var th: Dictionary = f["heat"]
		var i: int = th["ids"].find(id)
		if i >= 0:
			return HV.map(func(k): return th[k][i])
	return []


## Cooler part of the first field's heat report: [c_adj, c_cap, c_used, rounds].
static func hc(rep: Dictionary) -> Array:
	var th: Dictionary = rep["fields"][0]["heat"]
	return [th["c_adj"], th["c_cap"], th["c_used"], th["rounds"]]


## Commands bootstrap with C1 (id 2) moved by Commands.move from (3,2) to (tx, ty).
func bootstrap_c1_at(tx: int, ty: int) -> Dictionary:
	var r := Commands.move(cat, bootstrap(), 2, 3, 2, 0, tx, ty, 0)
	if not r["ok"]:
		push_error("move C1 failed " + str(r["reasons"]))
		return {}
	return r["world"]


const T2_PATH := ["T1-01", "T1-02", "T2-00"]
const T5_PATH := ["T1-01", "T1-02", "T2-00", "T3-00", "T4-00", "T5-00"]


## Legal F01 world for the heat checks: Commands bootstrap (ids 1..8; C1 = id 2 at (3,2), optionally
## moved by bootstrap_c1_at).
## moved by Commands.move to c1); `nodes` bought with the research command (RP injected); each
## [kind, x, y, rot] of `builds` placed with Commands.build (coins injected), ids 9, 10, ... in order;
## then coins back to the pre-build balance and RP 0. World.validate is asserted by the callers.
func heat_world(nodes: Array, builds: Array, c1 := Vector2i(3, 2)) -> Dictionary:
	var w := bootstrap() if c1 == Vector2i(3, 2) else bootstrap_c1_at(c1.x, c1.y)
	var coins: String = w["coins_uC"]
	w["rp_uRP"] = Dec.fmt(100000 * Tech.URP_PER_RP)
	for n in nodes:
		var r := Tech.research(cat, w, n)
		if not r["ok"]:
			push_error("heat_world research %s %s" % [n, str(r["reasons"])])
			return {}
		w = r["world"]
	w["coins_uC"] = Dec.fmt(100000 * Dec.UC_PER_C)
	for b in builds:
		var r := Commands.build(cat, w, "F01", b[0], b[1], b[2], b[3])
		if not r["ok"]:
			push_error("heat_world build %s %s" % [str(b), str(r["reasons"])])
			return {}
		w = r["world"]
	w["coins_uC"] = coins
	w["rp_uRP"] = "0"
	return w


## Research one more node on w (RP injected for it, balance restored). Returns the new world.
func research_now(w: Dictionary, nid: String) -> Dictionary:
	var rp: String = w["rp_uRP"]
	w["rp_uRP"] = Dec.fmt(urp(w) + 100000 * Tech.URP_PER_RP)
	var r := Tech.research(cat, w, nid)
	if not r["ok"]:
		push_error("research_now %s %s" % [nid, str(r["reasons"])])
		w["rp_uRP"] = rp
		return w
	r["world"]["rp_uRP"] = rp
	return r["world"]


# ---------------------------------------------------------------- M-01 economy compile
func m01_compile() -> void:
	cur = "M-01"
	eq("exactness checks done by the compile", eco.checks, 486)
	eq("6 phases, cycle 1440 s, offset 360 s", [eco.phases.size(), eco.cycle_s, eco.offset_s], [6, 1440, 360])
	eq("phase price table mC/E (resident) per phase", eco.phases.map(func(p): return p["price_mC"][0]), [35, 50, 40, 30, 55, 65])
	eq("早高峰 prices r/c/i", eco.phases[PH_MORNING]["price_mC"], [50, 60, 35])
	eq("F01 resident demand mE per phase", eco.demand_mE["F01"].map(func(p): return p[0]), [45000, 66000, 54000, 51000, 66000, 78000])
	eq("F06 industrial demand at night (2400 × .90)", eco.demand_mE["F06"][PH_NIGHT][2], 2160000)
	var r0: Dictionary = eco.rates(["T1-00"])["kind"]
	eq("G1 L0 power per phase (constant)", Array(r0["G1"][0]["power"]), [24000, 24000, 24000, 24000, 24000, 24000])
	eq("G2 L0 power per phase (84 × sun)", Array(r0["G2"][0]["power"]), [0, 33600, 75600, 84000, 42000, 0])
	eq("G2 L1 at 上午 (84 × 1.30 × .90)", r0["G2"][1]["power"][PH_FORENOON], 98280)
	eq("G6 L0/L1/L2 rated", [r0["G6"][0]["power"][0], r0["G6"][1]["power"][0], r0["G6"][2]["power"][0]], [140000, 182000, 238000])
	eq("S2 L0 cap/chg/dis", [r0["S2"][0]["cap"], r0["S2"][0]["chg"], r0["S2"][0]["dis"]], [12000000, 40000, 30000])
	eq("S1 L2 cap/chg (600 × 2, 12 × 1.5)", [r0["S1"][2]["cap"], r0["S1"][2]["chg"]], [1200000, 18000])
	eq("U1/U2/U3 L0 svc", [r0["U1"][0]["svc"], r0["U2"][0]["svc"], r0["U3"][0]["svc"]], [60000, 240000, 800000])
	eq("R1/R2/R3 L0 load and eff (mRP/E)", [r0["R1"][0]["load"], r0["R1"][0]["eff"], r0["R2"][0]["eff"], r0["R3"][0]["eff"]], [6000, 100, 150, 200])
	eq("R1 L2 load (6 × 2) eff unchanged", [r0["R1"][2]["load"], r0["R1"][2]["eff"]], [12000, 100])
	eq("N1 L1 thr (80 × 1.40)", r0["N1"][1]["thr"], 112000)
	eq("C1 L0 cool mH / G1 L2 heat mH", [r0["C1"][0]["cool"], r0["G1"][2]["heat"]], [3000, 1600])
	var cases := [
		["buildings.json", "G1 power not a 1/1000 multiple", func(d): d["buildings.json"]["buildings"][0]["parameters_L0"]["power_E_s"] = "24.0005", "G1"],
		["economy-time.json", "price not a 1/1000 multiple", func(d): d["economy-time.json"]["phases"][1]["price_C_E"]["resident"] = ".0505", "价格"],
		["economy-time.json", "malformed sun factor", func(d): d["economy-time.json"]["phases"][0]["sun_factor"] = "1e0", "夜间"],
		["economy-time.json", "malformed demand factor", func(d): d["economy-time.json"]["phases"][3]["demand_factor"]["commercial"] = "1,0", "正午"],
		["buildings.json", "G6 rated does not divide the carry denominator", func(d): d["buildings.json"]["buildings"][5]["parameters_L0"]["power_E_s"] = "150", "G6"],
		["technology.json", "unknown factor name", func(d): d["technology.json"]["nodes"][2]["effects"]["nonsense_factor"] = "1.1", "nonsense_factor"],
		["economy-time.json", "phases not contiguous", func(d): d["economy-time.json"]["phases"][2]["start_hour"] = 10, "时段"],
		["fields.json", "demand inexact (base × factor)", func(d): d["fields.json"]["fields"][0]["market_base_E_s"]["resident"] = "0.001", "F01"],
	]
	for c in cases:
		var d := content_data()
		c[2].call(d)
		var r := Econ.compile(d)
		ok("fail closed: " + c[1], not r["ok"] and r["eco"] == null and r["error"].begins_with(c[0]) and c[3] in r["error"], r["error"])
	var bad := Econ.load_dir("res://does-not-exist")
	ok("fail closed: missing content dir", not bad["ok"] and "buildings.json" in bad["error"], bad["error"])
	eq("rat parses exact decimals", [Econ.rat(".75"), Econ.rat("1.30"), Econ.rat("0"), Econ.rat(12.0)], [[75, 100], [130, 100], [0, 1], [12, 1]])
	eq("rat rejects malformed", [Econ.rat(""), Econ.rat("."), Econ.rat("1.2.3"), Econ.rat("-1"), Econ.rat("1e3"), Econ.rat(1.5)], [[], [], [], [], [], []])
	eq("scaled exact / inexact", [Econ.scaled(["84", "1.30", ".90"], 1000)["v"], Econ.scaled(["0.0001"], 1000)["ok"]], [98280, false])


# ---------------------------------------------------------------- M-02 phase clock
func m02_phase() -> void:
	cur = "M-02"
	var want := {0: PH_MORNING, 179: PH_MORNING, 180: PH_FORENOON, 359: PH_FORENOON, 360: PH_NOON,
		539: PH_NOON, 540: PH_AFTERNOON, 719: PH_AFTERNOON, 720: PH_EVENING, 1079: PH_EVENING,
		1080: PH_NIGHT, 1439: PH_NIGHT, 1440: PH_MORNING, 2519: PH_EVENING, 2520: PH_NIGHT, 86400 * 30 + 1080: PH_NIGHT}
	var got := {}
	for t in want:
		got[t] = eco.phase_index(t)
	eq("phase at t (phase=(360+t)%1440, [start,end))", got, want)
	var counts := [0, 0, 0, 0, 0, 0]
	for t in 1440:
		counts[eco.phase_index(t)] += 1
	eq("seconds per phase over one cycle", counts, [360, 180, 180, 180, 180, 360])


# ---------------------------------------------------------------- M-03 tech factors
func m03_factors() -> void:
	cur = "M-03"
	eq("no factor node researched", eco.tech_factors(["T1-00"])["network_factor"], "1")
	eq("T1-02 only", eco.tech_factors(["T1-00", "T1-02"])["network_factor"], "1.10")
	eq("T1-02 + T5-03 takes the max, not the product", eco.tech_factors(["T1-02", "T5-03"])["network_factor"], "1.25")
	eq("T5-03 alone", eco.tech_factors(["T5-03"])["network_factor"], "1.25")
	var d := content_data()
	for n in d["technology.json"]["nodes"]:
		if n["id"] == "T1-02":
			n["effects"]["network_factor"] = "1.25"
		elif n["id"] == "T5-03":
			n["effects"]["network_factor"] = "1.10"
	var sw := Econ.compile(d)
	eq("values swapped between nodes: still the max (independent of node order)",
		[sw["ok"], sw["eco"].tech_factors(["T1-02", "T5-03"])["network_factor"], sw["eco"].tech_factors(["T5-03"])["network_factor"]], [true, "1.25", "1.10"])
	var all: Dictionary = eco.rates(cat.node_order)["kind"]
	eq("N1 L0 / L2 thr with 1.25", [all["N1"][0]["thr"], all["N1"][2]["thr"]], [100000, 200000])
	eq("N4 L1 thr with 1.10 only (80 × 1.40 × 1.10)", eco.rates(["T1-02"])["kind"]["N4"][1]["thr"], 123200)
	eq("G1 L0 with T5-01 (24 × 1.10)", all["G1"][0]["power"][0], 26400)
	eq("G2 L1 上午 with T5-01 (84 × 1.30 × 1.10 × .90)", all["G2"][1]["power"][PH_FORENOON], 108108)
	eq("G6 L0/L1/L2 with T5-01", [all["G6"][0]["power"][0], all["G6"][1]["power"][0], all["G6"][2]["power"][0]], [154000, 200200, 261800])
	eq("R1 eff with T4-02 (0.10 × 1.10)", all["R1"][0]["eff"], 110)
	eq("S1 L0 cap with T3-01 (600 × 1.10), rates unchanged", [all["S1"][0]["cap"], all["S1"][0]["chg"]], [660000, 12000])
	eq("C1 L0 cool with T2-02 (3 × 1.10)", all["C1"][0]["cool"], 3300)
	eq("U1 svc and R1 load have no tech factor", [all["U1"][0]["svc"], all["R1"][0]["load"]], [60000, 6000])
	ok("rates cached per factor signature", eco.rates(cat.node_order) == eco.rates(cat.node_order.duplicate()), "")


# ---------------------------------------------------------------- M-04 apportion (K-05)
func m04_apportion() -> void:
	cur = "M-04"
	eq("10 over three equal weights: tie to lowest key", Flow.apportion(10, [1, 2, 3], [1, 1, 1]), [4, 3, 3])
	eq("tie goes to the lowest key, not the first index", Flow.apportion(10, [5, 2, 9], [1, 1, 1]), [3, 4, 3])
	eq("class tie resident < commercial < industrial", Flow.apportion(1, [0, 1, 2], [5, 5, 5]), [1, 0, 0])
	eq("zero weight gets nothing", Flow.apportion(2, [1, 2, 3], [0, 3, 3]), [0, 1, 1])
	eq("largest remainder first", Flow.apportion(80000, [0, 1, 2], [66000, 84000, 0]), [35200, 44800, 0])
	eq("remainders 90000/100000/70000 → R2, R1", Flow.apportion(24000, [1, 2, 3], [6000, 24000, 100000]), [1108, 4431, 18461])
	eq("amount 0 / all weights 0", [Flow.apportion(0, [1], [5]), Flow.apportion(5, [1, 2], [0, 0])], [[0], [0, 0]])
	var rng := RandomNumberGenerator.new()
	rng.seed = 4040
	var bad := ""
	for n in 3000:
		var k := rng.randi_range(1, 7)
		var keys: Array = []
		var ws: Array = []
		var total := 0
		for i in k:
			keys.append(i * 3 + rng.randi_range(0, 2))
			var wv := 0 if rng.randf() < 0.2 else rng.randi_range(1, 200000)
			ws.append(wv)
			total += wv
		keys.shuffle()
		var amount := rng.randi_range(0, total)
		var out := Flow.apportion(amount, keys, ws)
		var s := 0
		for i in k:
			s += out[i]
			var fl: int = 0 if total == 0 else amount * ws[i] / total
			if out[i] > ws[i] or out[i] < fl or out[i] > fl + 1 or (ws[i] == 0 and out[i] != 0):
				bad = "case %d part %d: %s" % [n, i, str([amount, keys, ws, out])]
		if s != (amount if total > 0 else 0):
			bad = "case %d sum %d != %d" % [n, s, amount]
		if bad != "":
			break
	ok("3000 random cases: sum exact, floor ≤ part ≤ floor+1, part ≤ weight, zero weight 0", bad == "", bad)


# ---------------------------------------------------------------- M-05 energy vectors EV01–EV08
static func mE(v) -> int:
	return Econ.scaled([v], 1000)["v"]


## One aggregate request record per vector: one generator, one U (resident), one R, one store.
static func ev_record(ev: Dictionary) -> Dictionary:
	var sreq := mE(ev["sale_request_E"])
	var rreq := mE(ev["research_request_E"])
	var g := Flow.blank(ev["id"], 0, ev["priority"], [50, 60, 35], [sreq, 0, 0])
	if ev.get("grid_connected", true):
		var cup := mE(ev["upstream_cap_E"])
		g["net"] = [cup, cup, cup, mE(ev["distribution_cap_E"])]
		g["net_n"] = [1, 1, 1, 1]
	else:
		g["net_n"] = [1, 1, 1, 0]
	g["gen_ids"] = [1]
	g["gen_out"] = [mE(ev["fixed_production_E"])]
	g["cu_ids"][0] = [2]
	g["cu_w"][0] = [sreq]
	g["r_ids"] = [3]
	g["r_load"] = [rreq]
	g["r_eff"] = [100]
	var st := mE(ev["stored_E"])
	var cap := mE(ev["store_cap_E"])
	g["s_ids"] = [4]
	g["s_stock"] = [st]
	g["s_cap"] = [cap]
	g["s_d"] = [mini(st, mE(ev["discharge_cap_E"]))]
	g["s_c"] = [mini(cap - st, mE(ev["charge_cap_E"]))]
	var gas := mE(ev["gas_cap_E"])
	if gas > 0:
		g["gas_ids"] = [5]
		g["gas_rated"] = [gas]
	return g


func m05_vectors() -> void:
	cur = "M-05"
	var evs: Array = ref_cases()["energy_vectors"]
	eq("8 vectors in reference-cases.json", evs.size(), 8)
	for ev in evs:
		var g := ev_record(ev)
		var o := Flow.route(g)
		var got := {"sold": o["sold"], "researched": o["research"], "charged": o["ch"], "discharged": o["dis"],
			"gas": o["gas"], "wasted": o["waste"], "stored": g["s_stock"][0] - o["s_dis"][0] + o["s_ch"][0]}
		var want := {}
		for k in ev["expected"]:
			want[k] = mE(ev["expected"][k])
		eq("%s %s" % [ev["id"], ev["note"]], got, want)
		eq("%s every §5.2 assertion holds" % ev["id"], Flow.check(g, o), [])
	var ev7: Dictionary = evs[6]
	var o7 := Flow.route(ev_record(ev7))
	eq("EV07 no grid: connected=false, nothing delivered, P0 all waste", [o7["connected"], o7["a"], o7["load"], o7["waste"]], [false, 0, 0, 24000])


# ---------------------------------------------------------------- M-06 storage feasibility (real rows)
func m06_storage_feasibility() -> void:
	cur = "M-06"
	var sf: Dictionary = ref_cases()["storage_feasibility_case"]
	var w := grid_world()
	var s2 := add(w, "F01", "S2")
	var s3 := add(w, "F01", "S3")
	s2["stock_mE"] = mE(sf["stores"][0]["stock_E"])
	s3["stock_mE"] = mE(sf["stores"][1]["stock_E"])
	var g := Flow.gather(eco, eco.rates(w["researched"]), World.field_rec(w, "F01"), w["devices"], 0)
	eq("S2 full / S3 empty: d_i and c_i per battery", [g["s_d"], g["s_c"]], [[30000, 0], [0, 120000]])
	var o := Flow.route(g)
	eq("Σd_i / Σc_i equal the contract's feasible rates", [o["d_sum"], o["c_sum"]], [mE(sf["feasible_discharge_E_s"]), mE(sf["feasible_charge_E_s"])])
	eq("contract capacities match compiled S2/S3 caps", [g["s_cap"][0], g["s_cap"][1]], [mE(sf["stores"][0]["capacity_E"]), mE(sf["stores"][1]["capacity_E"])])


# ---------------------------------------------------------------- M-07 bootstrap world
func m07_bootstrap() -> void:
	cur = "M-07"
	var be: Dictionary = ref_cases()["bootstrap_expected"]
	var x: Dictionary = be["at_initial_phase_research_priority"]
	var w := bootstrap()
	eq("bootstrap built, coins after purchase (µC)", uc(w), int(be["remaining_C"]) * Dec.UC_PER_C)
	World.field_rec(w, "F01")["priority"] = "research"
	var rep := Tick.step(cat, eco, w)
	var o := fo(rep)
	ok("step ok", rep["ok"], rep["errors"])
	eq("t=0 phase 早高峰", rep["phase"], PH_MORNING)
	eq("research priority: produced/sold/research/waste (mE)", [o["p0"], o["sold"], o["research"], o["waste"]],
		[mE(x["produced_E"]), mE(x["sold_E"]), mE(x["research_E"]), 0])
	eq("income µC / RP µRP = contract .90 C / .60 RP", [rep["income_uC"], rep["rp_uRP"]],
		[Econ.scaled([x["income_C"]], Dec.UC_PER_C)["v"], Econ.scaled([x["research_RP"]], 1000000)["v"]])
	eq("committed coins / RP / t", [uc(w), urp(w), w["t"]], [980900000, 600000, 1])
	eq("world still valid after the step", World.validate(cat, w), [])
	var w2 := bootstrap()
	var rep2 := Tick.step(cat, eco, w2)
	eq("sale priority (initial): sold 24, research 0, income 1.20 C", [fo(rep2)["sold"], fo(rep2)["research"], rep2["income_uC"]], [24000, 0, 1200000])
	# one full cycle, sale priority, no maintenance: G1 (600 s life) runs ticks 0..599 next to C1, so
	# its heat stays 0; it expires normal at k=599 and sells nothing for the rest of the cycle.
	var w3 := bootstrap()
	var g1: Dictionary = w3["devices"][0]
	var total := 0
	var bad := ""
	var hot := 0
	var exp_rep: Array = []
	for i in 1440:
		var r := Tick.step(cat, eco, w3)
		var ph: int = r["phase"]
		var want_s := 24000 if i < 600 else 0
		var want_i: int = want_s * eco.phases[ph]["price_mC"][0]
		if not r["ok"] or ph != eco.phase_index(i) or r["income_uC"] != want_i or fo(r)["sold"] != want_s:
			bad = "tick %d: %s" % [i, str([r["ok"], ph, r["income_uC"], want_i, r["errors"]])]
			break
		var want_life := maxi(0, 600000 - 1000 * (i + 1))
		if g1["life_ms"] != want_life or g1["heat_mH"] != 0:
			bad = "tick %d: G1 life %d heat %d, want %d / 0" % [i, g1["life_ms"], g1["heat_mH"], want_life]
			break
		hot = maxi(hot, r["fields"][0]["heat"]["c_used"][0])
		exp_rep.append_array(r["expired"].map(func(e): return [i, e["id"], e["status"]]))
		total += r["income_uC"]
	ok("1440 ticks: sells 24 E × phase price while G1 lives (ticks 0..599), 0 after; life −1 s per running tick, heat 0 with C1", bad == "", bad)
	eq("C1 takes the full 1 H/tick of G1 (cooler use per tick)", hot, 1000)
	eq("G1 expires once, normal, at k=599 (600 running seconds)", [exp_rep, g1["status"], g1["expired_t"], g1["life_ms"]],
		[[[599, g1["id"], "normal_expired"]], "normal_expired", 599, 0])
	eq("income over the cycle = 24 E × (180·.050 + 180·.040 + 180·.030 + 60·.055) = 597.6 C", total, 597600000)
	eq("coins after one cycle", uc(w3), 980000000 + 597600000)
	eq("world still valid after the cycle", World.validate(cat, w3), [])


# ---------------------------------------------------------------- M-08 grid
func m08_grid() -> void:
	cur = "M-08"
	for k in ["N4", "N1", "N2", "N3"]:
		var w := bootstrap()
		World.field_rec(w, "F01")["priority"] = "research"
		var s1 := add(w, "F01", "S1")
		s1["stock_mE"] = 100000
		w["devices"] = w["devices"].filter(func(d): return d["kind"] != k)
		var c0 := uc(w)
		var rep := Tick.step(cat, eco, w)
		var o := fo(rep)
		ok("no %s: step ok" % k, rep["ok"], rep["errors"])
		eq("no %s: connected=false, a/dis/ch/gas 0, P0 all waste" % k, [o["connected"], o["a"], o["dis"], o["ch"], o["gas"], o["waste"]], [false, 0, 0, 0, 0, 24000])
		eq("no %s: no income, no RP, battery untouched" % k, [uc(w) - c0, urp(w), s1["stock_mE"]], [0, 0, 100000])
	var wn := grid_world()
	add(wn, "F01", "N1", 1)
	add(wn, "F01", "N4")
	var g := Flow.gather(eco, eco.rates(wn["researched"]), World.field_rec(wn, "F01"), wn["devices"], 0)
	eq("stage sums: N1 L0+L1, N4 ×2", [g["net"], g["net_n"]], [[192000, 80000, 80000, 160000], [2, 1, 1, 2]])
	var on := Flow.route(g)
	eq("C_up = min(N1,N2,N3) / C_dist = N4", [on["c_up"], on["c_dist"]], [80000, 160000])
	# upstream bottleneck: 4 × G1 = 96 E into C_up 80
	var wu := grid_world()
	for i in 4:
		add(wu, "F01", "G1")
	add(wu, "F01", "U1")
	add(wu, "F01", "R1")
	var ou := fo(Tick.step(cat, eco, wu))
	eq("upstream bottleneck: p0/b0/load/a/sold/research/waste_up/waste", [ou["p0"], ou["b0"], ou["load"], ou["a"], ou["sold"], ou["research"], ou["waste_up"], ou["waste"]],
		[96000, 80000, 66000, 66000, 60000, 6000, 16000, 30000])
	# distribution bottleneck: requests 66 + 84 + 6 into C_dist 80
	for prio in ["sale", "research"]:
		var wd := grid_world()
		World.field_rec(wd, "F01")["priority"] = prio
		for i in 4:
			add(wd, "F01", "G1")
		add(wd, "F01", "U1")
		add(wd, "F01", "U1")
		add(wd, "F01", "U2")
		add(wd, "F01", "R1")
		var rd := Tick.step(cat, eco, wd)
		var od := fo(rd)
		eq("%s: class requests / sale_req / research_req / load" % prio, [od["class_req"], od["sale_req"], od["research_req"], od["load"]], [[66000, 84000, 0], 150000, 6000, 80000])
		if prio == "sale":
			eq("sale: class split / per-U split / income", [od["class_sold"], od["cu_sold"][0], rd["income_uC"], od["research"]], [[35200, 44800, 0], [17600, 17600], 4448000, 0])
		else:
			eq("research: research first, class split / income / RP", [od["research"], od["class_sold"], rd["income_uC"], rd["rp_uRP"]], [6000, [32560, 41440, 0], 4114400, 600000])
		eq("%s: waste = P0 − delivered" % prio, od["waste"], 16000)
	# research T5-03 (network 1.25) lifts C_up to 100 E on the next step
	var wt := grid_world()
	for i in 4:
		add(wt, "F01", "G1")
	add(wt, "F01", "U1")
	add(wt, "F01", "U2")
	wt["researched"].append("T5-03")
	var ot := fo(Tick.step(cat, eco, wt))
	eq("with T5-03: C_up/C_dist 100 E, all 96 E delivered", [ot["c_up"], ot["c_dist"], ot["b0"], ot["a"], ot["waste"]], [100000, 100000, 96000, 96000, 0])


# ---------------------------------------------------------------- M-09 market cap and price per phase
func m09_market() -> void:
	cur = "M-09"
	var cases := [[1080, PH_NIGHT, 45000, 1575000], [0, PH_MORNING, 66000, 3300000], [180, PH_FORENOON, 54000, 2160000],
		[360, PH_NOON, 51000, 1530000], [540, PH_AFTERNOON, 66000, 3630000], [720, PH_EVENING, 78000, 5070000]]
	for c in cases:
		var w := grid_world("F01", c[0])
		for i in 4:
			add(w, "F01", "G1")
		add(w, "F01", "U1")
		add(w, "F01", "U1")
		var rep := Tick.step(cat, eco, w)
		var o := fo(rep)
		eq("%s: resident request capped by market (60 × factor), sold, income at phase price" % eco.phases[c[1]]["name"],
			[rep["phase"], o["class_req"][0], o["sold"], rep["income_uC"]], [c[1], c[2], c[2], c[3]])
	var wu := grid_world("F01", 720)
	for i in 4:
		add(wu, "F01", "G1")
	add(wu, "F01", "U1")
	var ou := fo(Tick.step(cat, eco, wu))
	eq("晚高峰 one U1: request capped by U throughput 60 < market 78", [ou["class_req"][0], ou["sold"]], [60000, 60000])
	# three classes at 上午 on an L2 grid: requests 54/132/300, 160 E delivered
	var w3 := World.new_world(cat, 0)
	w3["t"] = 180
	for k in ["N1", "N2", "N3", "N4"]:
		add(w3, "F01", k, 2)
	add(w3, "F01", "G4")
	add(w3, "F01", "G4")
	add(w3, "F01", "U1")
	add(w3, "F01", "U2")
	add(w3, "F01", "U3")
	var r3 := Tick.step(cat, eco, w3)
	var o3 := fo(r3)
	eq("3 classes: requests / load", [o3["class_req"], o3["load"], o3["b0"]], [[54000, 132000, 300000], 160000, 160000])
	eq("3 classes: largest-remainder split 17778/43457/98765", o3["class_sold"], [17778, 43457, 98765])
	eq("3 classes: income = Σ class × price (40/75/35 mC/E)", r3["income_uC"], 7427170)
	eq("3 classes: waste = 192 − 160 E", [o3["waste_up"], o3["waste"]], [32000, 32000])
	# no customer and no R: nothing is delivered even with a grid
	var w0 := grid_world()
	add(w0, "F01", "G1")
	var o0 := fo(Tick.step(cat, eco, w0))
	eq("no U, no R: load 0, all waste", [o0["load"], o0["a"], o0["waste"]], [0, 0, 24000])


# ---------------------------------------------------------------- M-10 research split and efficiency
func m10_research_split() -> void:
	cur = "M-10"
	for tech in [false, true]:
		var w := grid_world()
		World.field_rec(w, "F01")["priority"] = "research"
		if tech:
			w["researched"].append("T4-02")
		add(w, "F01", "G1")
		add(w, "F01", "R1")
		add(w, "F01", "R2")
		add(w, "F01", "R3")
		var rep := Tick.step(cat, eco, w)
		var o := fo(rep)
		var tag := "with T4-02" if tech else "no tech"
		eq("%s: research energy split by load 6/24/100" % tag, o["r_use"], [1108, 4431, 18461])
		if tech:
			eq("with T4-02: per-device RP at own eff 110/165/220", [o["r_rp"], rep["rp_uRP"]], [[121880, 731115, 4061420], 4914415])
		else:
			eq("no tech: per-device RP at own eff 100/150/200", [o["r_rp"], rep["rp_uRP"]], [[110800, 664650, 3692200], 4467650])
		eq("%s: committed RP" % tag, urp(w), rep["rp_uRP"])
	var ws := grid_world()
	for i in 4:
		add(ws, "F01", "G1")
	add(ws, "F01", "R1")
	add(ws, "F01", "R2")
	add(ws, "F01", "R3")
	var os := fo(Tick.step(cat, eco, ws))
	eq("sale priority without U: R takes the rest, load capped by C_dist", [os["sold"], os["research_req"], os["load"], os["research"], os["r_use"]],
		[0, 130000, 80000, 80000, [3692, 14769, 61539]])
	var wl := grid_world()
	add(wl, "F01", "G1")
	add(wl, "F01", "R1", 2)
	var ol := fo(Tick.step(cat, eco, wl))
	eq("R1 L2: load 12 E, eff unchanged", [ol["research_req"], ol["research"], ol["rp_uRP"]], [12000, 12000, 1200000])


# ---------------------------------------------------------------- M-11 storage and gas on real worlds
func m11_storage_gas() -> void:
	cur = "M-11"
	# EV08 on real rows: G6 + S2 full + S3 empty, industrial demand 300 E into an 80 E grid
	var w := grid_world()
	var g6 := add(w, "F01", "G6")
	var s2 := add(w, "F01", "S2")
	var s3 := add(w, "F01", "S3")
	add(w, "F01", "U3")
	s2["stock_mE"] = 12000000
	var rep := Tick.step(cat, eco, w)
	var o := fo(rep)
	eq("gas after storage: dis/gas/sold/ch/waste", [o["dis"], o["gas"], o["sold"], o["ch"], o["waste"]], [30000, 50000, 80000, 0, 0])
	eq("per-battery discharge / G6 out / income (industrial .035)", [o["s_dis"], o["gas_out"], rep["income_uC"]], [[30000, 0], [50000], 2800000])
	eq("stocks after", [s2["stock_mE"], s3["stock_mE"]], [11970000, 0])
	# G6 out 50 of rated 140 E: k = D/140000 = 2431; heat 6000·50000·2431 = 729 300 000 000 = 2142·D + 291 720 000,
	# life 1000·50000·2431 = 121 550 000 000 = 357·D + 48 620 000 (no cooler, 2.142 H ≤ 100 H)
	eq("G6 proportional heat/wear and carries (out 50/140): add/wear/heat/life/carry_heat/carry_life",
		[hv(rep, g6["id"])[1], hv(rep, g6["id"])[3], g6["heat_mH"], g6["life_ms"], g6["carry_heat"], g6["carry_life"]],
		[2142, 357, 2142, 599643, 291720000, 48620000])
	# gas never charges storage
	var wg := grid_world("F01", 1080)
	add(wg, "F01", "G6")
	var sg := add(wg, "F01", "S1")
	add(wg, "F01", "U1")
	var og := fo(Tick.step(cat, eco, wg))
	eq("empty battery + G6, night demand 45 E: gas 45, charge 0", [og["gas"], og["ch"], og["sold"], sg["stock_mE"]], [45000, 0, 45000, 0])
	# surplus fixed output charges up to the rate, then fills, then the battery bridges an outage
	var wc := grid_world("F01", 1080)
	for i in 4:
		add(wc, "F01", "G1")
	var sc := add(wc, "F01", "S1")
	add(wc, "F01", "U1")
	var first := fo(Tick.step(cat, eco, wc))
	eq("charge from B0 surplus at the rate: b0/a/ch/waste", [first["b0"], first["a"], first["ch"], first["waste"]], [80000, 45000, 12000, 39000])
	for i in 49:
		Tick.step(cat, eco, wc)
	eq("full after 50 ticks", sc["stock_mE"], 600000)
	var full := fo(Tick.step(cat, eco, wc))
	eq("full battery charges 0, surplus wasted", [full["ch"], full["waste"]], [0, 51000])
	for d in wc["devices"]:
		if d["kind"] == "G1":
			d["gen_on"] = false
	var c0 := uc(wc)
	var dis := fo(Tick.step(cat, eco, wc))
	eq("generators off: discharge 12 E at the rate, sold 12, income at night price", [dis["p0"], dis["dis"], dis["sold"], uc(wc) - c0, sc["stock_mE"]], [0, 12000, 12000, 420000, 588000])
	for i in 49:
		Tick.step(cat, eco, wc)
	var empty := fo(Tick.step(cat, eco, wc))
	eq("drained after 50 discharge ticks, then nothing to sell", [sc["stock_mE"], empty["dis"], empty["sold"]], [0, 0, 0])
	# two batteries: discharge and charge split by d_i / c_i
	var w2 := grid_world("F01", 1080)
	var a1 := add(w2, "F01", "S1")
	var a2 := add(w2, "F01", "S1")
	add(w2, "F01", "U1")
	a1["stock_mE"] = 600000
	a2["stock_mE"] = 5000
	var o2 := fo(Tick.step(cat, eco, w2))
	eq("two batteries discharge 12 + 5 E", [o2["d_sum"], o2["s_dis"], a1["stock_mE"], a2["stock_mE"]], [17000, [12000, 5000], 588000, 0])
	var w4 := grid_world("F01", 1080)
	for i in 4:
		add(w4, "F01", "G1")
	var b1 := add(w4, "F01", "S1")
	var b2 := add(w4, "F01", "S1", 2)
	add(w4, "F01", "U1")
	var o4 := fo(Tick.step(cat, eco, w4))
	eq("two batteries charge: c_i 12/18 E, surplus 35 E → 12 + 18", [o4["c_sum"], o4["s_ch"], b1["stock_mE"], b2["stock_mE"]], [30000, [12000, 18000], 12000, 18000])
	# T3-01 raises capacity; a stock above the old cap stays valid
	var wt := grid_world()
	wt["researched"].append("T3-01")
	var st := add(wt, "F01", "S1")
	st["stock_mE"] = 650000
	var rt := Tick.step(cat, eco, wt)
	ok("with T3-01: stock 650 E within cap 660 E, step ok", rt["ok"] and fo(rt)["c_sum"] == 10000, rt["errors"])


# ---------------------------------------------------------------- M-12 generator states and fields
func m12_generator_states() -> void:
	cur = "M-12"
	var setups := {
		"gen_on false": func(w, g): g["gen_on"] = false,
		"normal_expired": func(w, g): g["status"] = "normal_expired",
		"heat_broken": func(w, g): g["status"] = "heat_broken",
		"under repair": func(w, g): g["repair"] = {"kind": "normal", "end_t": 1000000, "paid_C": 45},
		"field paused": func(w, g): World.field_rec(w, "F01")["paused"] = true,
	}
	for name in setups:
		var w := bootstrap()
		var g: Dictionary = w["devices"][0]
		setups[name].call(w, g)
		var rep := Tick.step(cat, eco, w)
		eq("%s: P0 0, nothing delivered" % name, [rep["ok"], fo(rep)["p0"], fo(rep)["a"], rep["income_uC"]], [true, 0, 0, 0])
	var wp := grid_world("F01", 1080)
	add(wp, "F01", "G6")
	add(wp, "F01", "U1")
	World.field_rec(wp, "F01")["paused"] = true
	eq("paused field: G6 not dispatched", fo(Tick.step(cat, eco, wp))["gas"], 0)
	# paused field with a stocked battery: no generation, storage still serves sales/research (FT-01 contract line 30)
	for c in [["sale", 12000, 0, 420000, 0], ["research", 6000, 6000, 210000, 600000]]:
		var wb := grid_world("F01", 1080)
		World.field_rec(wb, "F01")["priority"] = c[0]
		add(wb, "F01", "G1")
		var sb := add(wb, "F01", "S1")
		add(wb, "F01", "U1")
		add(wb, "F01", "R1")
		sb["stock_mE"] = 600000
		World.field_rec(wb, "F01")["paused"] = true
		var c0 := uc(wb)
		var r0 := urp(wb)
		var rb := Tick.step(cat, eco, wb)
		var ob := fo(rb)
		eq("paused + battery (%s): p0/ch/gas 0, dis 12 E at the rate" % c[0], [rb["ok"], ob["p0"], ob["ch"], ob["gas"], ob["dis"]], [true, 0, 0, 0, 12000])
		eq("paused + battery (%s): sold/research/income/RP" % c[0], [ob["sold"], ob["research"], rb["income_uC"], rb["rp_uRP"]], [c[1], c[2], c[3], c[4]])
		eq("paused + battery (%s): coins/RP/stock deltas match the report, dis = sold + research" % c[0],
			[uc(wb) - c0, urp(wb) - r0, 600000 - sb["stock_mE"], ob["sold"] + ob["research"]], [rb["income_uC"], rb["rp_uRP"], ob["dis"], ob["dis"]])
	for c in [[1080, 0], [360, 84000], [0, 33600]]:
		var ws := grid_world("F01", c[0])
		add(ws, "F01", "G2")
		eq("G2 at t=%d: output = 84 E × sun" % c[0], fo(Tick.step(cat, eco, ws))["p0"], c[1])
	var wd := bootstrap()
	for b in ref_cases()["bootstrap_other_fields"]["F02"]:
		add(wd, "F02", b["kind"])
	var rd := Tick.step(cat, eco, wd)
	eq("disabled F02 with devices: one field report, F01 income only", [rd["fields"].size(), rd["income_uC"]], [1, 1200000])
	World.field_rec(wd, "F02")["enabled"] = true
	var re := Tick.step(cat, eco, wd)
	eq("F02 enabled: two reports F01→F02, incomes summed", [re["fields"].size(), re["fields"][0]["in"]["field"], re["fields"][1]["in"]["field"], re["income_uC"]],
		[2, "F01", "F02", 2400000])


# ---------------------------------------------------------------- M-13 research command
func m13_research_command() -> void:
	cur = "M-13"
	var w := World.new_world(cat, 0)
	eq("no RP: T1-01 short by 120", codes(Tech.research(cat, w, "T1-01")["reasons"]), ["RP_SHORT:120"])
	eq("unknown node", codes(Tech.research_reasons(cat, w, "T9-99")), ["UNKNOWN_NODE:T9-99"])
	eq("already researched", codes(Tech.research_reasons(cat, w, "T1-00")), ["ALREADY_RESEARCHED:T1-00"])
	eq("all failing reasons listed", codes(Tech.research_reasons(cat, w, "T5-03")), ["PREREQ_MISSING:T1-02", "PREREQ_MISSING:T5-00", "RP_SHORT:9000"])
	w["rp_uRP"] = Dec.fmt(119400000)
	eq("119.4 RP: short by 1 (rounded up)", codes(Tech.research_reasons(cat, w, "T1-01")), ["RP_SHORT:1"])
	w["rp_uRP"] = Dec.fmt(1000000000)
	eq("prereq missing with enough RP", codes(Tech.research_reasons(cat, w, "T1-02")), ["PREREQ_MISSING:T1-01"])
	var before := JSON.stringify(w)
	var r := Tech.research(cat, w, "T1-01")
	ok("research T1-01 ok", r["ok"], r["reasons"])
	eq("RP deducted, node added, input world untouched", [urp(r["world"]), r["world"]["researched"], JSON.stringify(w) == before], [880000000, ["T1-00", "T1-01"], true])
	var r2 := Tech.research(cat, r["world"], "T1-02")
	ok("then T1-02 ok", r2["ok"], r2["reasons"])
	var wb := bootstrap()
	World.field_rec(wb, "F01")["priority"] = "research"
	for i in 199:
		Tick.step(cat, eco, wb)
	eq("199 research ticks: 119.4 RP, T1-01 short by 1", [urp(wb), codes(Tech.research_reasons(cat, wb, "T1-01"))], [119400000, ["RP_SHORT:1"]])
	Tick.step(cat, eco, wb)
	var rb := Tech.research(cat, wb, "T1-01")
	eq("200 ticks: 120 RP, T1-01 researched, RP 0", [rb["ok"], urp(rb["world"])], [true, 0])
	var wf: Dictionary = rb["world"]
	wf["rp_uRP"] = Dec.fmt(180000000)
	wf = Tech.research(cat, wf, "T1-02")["world"]
	var of := fo(Tick.step(cat, eco, wf))
	eq("T1-02 takes effect on the next step: C_up 88 E", [of["c_up"], of["c_dist"]], [88000, 88000])


# ---------------------------------------------------------------- M-14 random worlds vs an independent oracle
static func asum(a: Array) -> int:
	var s := 0
	for v in a:
		s += v
	return s


## FT-01 §3.3 steps 3–6 restated from the request lists alone (not using route()).
static func oracle(g: Dictionary) -> Dictionary:
	var p0 := asum(g["gen_out"])
	var conn: bool = not (0 in g["net_n"])
	if not conn:
		return {"sold": 0, "research": 0, "ch": 0, "dis": 0, "gas": 0, "waste": p0}
	var cup: int = mini(g["net"][0], mini(g["net"][1], g["net"][2]))
	var sreq := 0
	for c in 3:
		sreq += mini(asum(g["cu_w"][c]), g["demand"][c])
	var rreq := asum(g["r_load"])
	var b0 := mini(p0, cup)
	var load := mini(sreq + rreq, g["net"][3])
	var dis := mini(asum(g["s_d"]), maxi(0, load - b0))
	var pg := mini(asum(g["gas_rated"]), mini(maxi(0, cup - b0), maxi(0, load - b0 - dis)))
	var a := mini(b0 + dis + pg, load)
	var s := 0
	var r := 0
	if g["priority"] == "research":
		r = mini(a, rreq)
		s = a - r
	else:
		s = mini(a, sreq)
		r = a - s
	var ch := 0 if dis > 0 else mini(maxi(0, b0 - a), asum(g["s_c"]))
	return {"sold": s, "research": r, "ch": ch, "dis": dis, "gas": pg, "waste": p0 + pg + dis - a - ch}


func random_world(rng: RandomNumberGenerator) -> Dictionary:
	var w := World.new_world(cat, 0)
	w["t"] = rng.randi_range(0, 2879)
	var res: Array = ["T1-00"]
	for nid in cat.node_order:
		if nid != "T1-00" and rng.randf() < 0.3:
			res.append(nid)
	w["researched"] = res
	var kr: Dictionary = eco.rates(res)["kind"]
	var nf := rng.randi_range(1, 6)
	for i in w["fields"].size():
		var fr: Dictionary = w["fields"][i]
		fr["enabled"] = i < nf
		fr["priority"] = "research" if rng.randf() < 0.5 else "sale"
		fr["paused"] = rng.randf() < 0.1
		if not fr["enabled"] and rng.randf() < 0.7:
			continue
		var fid: String = fr["id"]
		if rng.randf() < 0.8:
			for k in ["N1", "N2", "N3", "N4"]:
				for j in rng.randi_range(1, 2):
					add(w, fid, k, rng.randi_range(0, 2))
		for j in rng.randi_range(0, 14):
			var kind: String = cat.kind_order[rng.randi_range(0, cat.kind_order.size() - 1)]
			var d := add(w, fid, kind, rng.randi_range(0, 2))
			match eco.role[kind]:
				"generator":
					d["gen_on"] = rng.randf() < 0.85
					var u := rng.randf()
					d["status"] = "normal_expired" if u < 0.1 else ("heat_broken" if u < 0.15 else "ok")
					if rng.randf() < 0.05:
						d["repair"] = {"kind": "normal", "end_t": 1000000000, "paid_C": 0}
				"storage":
					var cap: int = kr[kind][d["level"]]["cap"]
					d["stock_mE"] = [0, cap, rng.randi_range(0, cap)][rng.randi_range(0, 2)]
	return w


func m14_random_oracle() -> void:
	cur = "M-14"
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261015
	var worlds := 300
	var ticks := 40
	var n_ticks := 0
	var n_fields := 0
	var n_unconnected := 0
	var n_gas := 0
	var n_dis := 0
	var n_ch := 0
	var bad := ""
	for wi in worlds:
		var w := random_world(rng)
		for k in ticks:
			var t0: int = w["t"]
			var c0 := uc(w)
			var r0 := urp(w)
			var st0 := {}
			for d in w["devices"]:
				if d["stock_mE"] != null:
					st0[d["id"]] = d["stock_mE"]
			var rep := Tick.step(cat, eco, w)
			n_ticks += 1
			if not rep["ok"]:
				bad = "world %d tick %d errors %s" % [wi, k, str(rep["errors"])]
				break
			var inc := 0
			var rp := 0
			var enabled := 0
			for fr in w["fields"]:
				if fr["enabled"]:
					enabled += 1
			if rep["fields"].size() != enabled:
				bad = "world %d tick %d: %d reports for %d enabled fields" % [wi, k, rep["fields"].size(), enabled]
			for f in rep["fields"]:
				var g: Dictionary = f["in"]
				var o: Dictionary = f["out"]
				n_fields += 1
				n_unconnected += 0 if o["connected"] else 1
				n_gas += 1 if o["gas"] > 0 else 0
				n_dis += 1 if o["dis"] > 0 else 0
				n_ch += 1 if o["ch"] > 0 else 0
				var want := oracle(g)
				var got := {"sold": o["sold"], "research": o["research"], "ch": o["ch"], "dis": o["dis"], "gas": o["gas"], "waste": o["waste"]}
				if got != want:
					bad = "world %d tick %d %s: got %s want %s" % [wi, k, g["field"], str(got), str(want)]
				if o["p0"] + o["gas"] + o["dis"] != o["sold"] + o["research"] + o["ch"] + o["waste"]:
					bad = "world %d tick %d %s: conservation" % [wi, k, g["field"]]
				var delta := 0
				for i in g["s_ids"].size():
					var nd: Dictionary = World.device(w, g["s_ids"][i])
					delta += nd["stock_mE"] - st0[nd["id"]]
					if nd["stock_mE"] < 0 or nd["stock_mE"] > g["s_cap"][i]:
						bad = "world %d tick %d device %d stock out of range" % [wi, k, nd["id"]]
				if delta != o["ch"] - o["dis"]:
					bad = "world %d tick %d %s: Σ stock change %d != Ch−D %d" % [wi, k, g["field"], delta, o["ch"] - o["dis"]]
				var fi := 0
				for c in 3:
					fi += o["class_sold"][c] * g["price_mC"][c]
				if fi != o["income_uC"]:
					bad = "world %d tick %d %s: income" % [wi, k, g["field"]]
				inc += o["income_uC"]
				rp += o["rp_uRP"]
			if uc(w) - c0 != inc or urp(w) - r0 != rp or w["t"] != t0 + 1:
				bad = "world %d tick %d: committed coins/RP/t do not match the reports" % [wi, k]
			for d in w["devices"]:
				if d["stock_mE"] != null and not st0.has(d["id"]):
					bad = "stock appeared on device %d" % d["id"]
				if d["stock_mE"] != null and not World.field_rec(w, d["field"])["enabled"] and d["stock_mE"] != st0[d["id"]]:
					bad = "world %d tick %d: battery %d in a disabled field changed" % [wi, k, d["id"]]
			if bad != "":
				break
		if bad != "":
			break
	ok("%d worlds × %d ticks: flows = oracle, conservation, Σ stock = Ch−D, income/RP/t committed" % [worlds, ticks], bad == "", bad)
	timing["random"] = {"ticks": n_ticks, "field_ticks": n_fields, "unconnected": n_unconnected, "gas": n_gas, "discharge": n_dis, "charge": n_ch}
	ok("random runs cover unconnected / gas / discharge / charge field ticks", n_unconnected > 0 and n_gas > 0 and n_dis > 0 and n_ch > 0, timing["random"])


# ---------------------------------------------------------------- M-15 determinism
func m15_determinism() -> void:
	cur = "M-15"
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var base := random_world(rng)
	for fr in base["fields"]:
		fr["enabled"] = true
	var hashes := {}
	for run in 100:
		var w: Dictionary = base.duplicate(true)
		var trail := ""
		for k in 100:
			var rep := Tick.step(cat, eco, w)
			trail += JSON.stringify([rep["ok"], rep["income_uC"], rep["rp_uRP"], rep["fields"].map(func(f): return f["out"])])
		hashes[(JSON.stringify(w) + trail).sha256_text()] = true
	eq("100 runs × 100 ticks from the same world: one hash", hashes.size(), 1)
	var e2: Dictionary = Econ.load_dir()
	ok("a second compile gives the same rates", e2["ok"] and JSON.stringify(e2["eco"].rates(cat.node_order)) == JSON.stringify(eco.rates(cat.node_order)), "")


# ---------------------------------------------------------------- M-16 fault barrier
func m16_fault_barrier() -> void:
	cur = "M-16"
	var muts := {"battery stock above cap": 600001, "battery stock negative": -1, "no phase for t (negative)": null}
	for name in muts:
		var w := bootstrap()
		if muts[name] == null:
			w["t"] = -400
		else:
			var s := add(w, "F01", "S1")
			s["stock_mE"] = muts[name]
		var before := JSON.stringify(w)
		var rep := Tick.step(cat, eco, w)
		ok("%s: ok=false, errors listed, world untouched" % name, not rep["ok"] and rep["errors"].size() > 0 and JSON.stringify(w) == before, rep["errors"])
	var g := Flow.gather(eco, eco.rates(["T1-00"]), World.field_rec(bootstrap(), "F01"), bootstrap()["devices"], PH_MORNING)
	var o := Flow.route(g)
	o["waste"] += 1
	ok("check() reports a broken conservation", Flow.check(g, o).size() > 0, "")
	o = Flow.route(g)
	o["class_sold"] = [o["class_sold"][0] - 1, o["class_sold"][1] + 1, o["class_sold"][2]]
	ok("check() reports a split part above its class request", Flow.check(g, o).size() > 0, "")
	# FT-04 review P2: coins + income and RP + gain are checked against int64 before anything is
	# written; one above fails the tick with the world byte-identical (no wrap).
	var wr := bootstrap()
	World.field_rec(wr, "F01")["priority"] = "research"
	wr["coins_uC"] = Dec.fmt(Dec.INT64_MAX)
	wr["rp_uRP"] = Dec.fmt(Dec.INT64_MAX)
	var vr := World.validate(cat, wr)
	var br := JSON.stringify(wr)
	var rr := Tick.step(cat, eco, wr)
	ok("review probe: Commands bootstrap, research priority, both balances 2^63-1 (validate=[]): ok=false, 2 errors, world untouched",
		vr.is_empty() and not rr["ok"] and rr["errors"].size() == 2 and JSON.stringify(wr) == br, [vr, rr["errors"]])
	m16_balance_bound()
	for c in [["coins_uC", "12a"], ["coins_uC", "-0"], ["rp_uRP", "-1"]]:
		var wi := bootstrap()
		wi[c[0]] = c[1]
		var bi := JSON.stringify(wi)
		var ri := Tick.step(cat, eco, wi)
		ok("%s = \"%s\" at tick start: ok=false, world untouched" % c, not ri["ok"] and JSON.stringify(wi) == bi, ri["errors"])
	for c in [[Dec.MAX_JSON_INT - 1, true], [Dec.MAX_JSON_INT, false]]:
		var wt := bootstrap()
		wt["t"] = c[0]
		var bt := JSON.stringify(wt)
		var rt := Tick.step(cat, eco, wt)
		if c[1]:
			eq("t = 2^53-2: ok, t becomes 2^53-1", [rt["ok"], wt["t"]], [true, Dec.MAX_JSON_INT])
		else:
			ok("t = 2^53-1: ok=false (t+1 would leave the saved range), world untouched", not rt["ok"] and JSON.stringify(wt) == bt, rt["errors"])


## Coins and RP each exactly at the int64 bound (success) and one above (rejected) in a legal world
## whose tick also charges a battery.
func m16_balance_bound() -> void:
	var bw := legal_storage_world()
	var bs := -1
	for dv in bw.get("devices", []):
		if dv["kind"] == "S1":
			bs = dv["id"]
	if not eq("boundary world legal (Commands bootstrap + research command + Commands.build 3 G1 / S1): World.validate",
			World.validate(cat, bw) if bs >= 0 else ["not built"], []):
		return
	var dry: Dictionary = bw.duplicate(true)
	var rd := Tick.step(cat, eco, dry)
	var inc := {"coins_uC": rd["income_uC"], "rp_uRP": rd["rp_uRP"]}
	var st1: int = World.device(dry, bs)["stock_mE"]
	ok("boundary world: one tick earns coins and RP and charges the battery", rd["ok"] and inc["coins_uC"] > 0 and inc["rp_uRP"] > 0 and st1 > 0,
		[rd["errors"], inc, st1])
	for key in ["coins_uC", "rp_uRP"]:
		for over in [0, 1]:
			var wb: Dictionary = bw.duplicate(true)
			wb[key] = Dec.fmt(Dec.INT64_MAX - inc[key] + over)
			var vb := World.validate(cat, wb)
			var bb := JSON.stringify(wb)
			var rb := Tick.step(cat, eco, wb)
			if over == 0:
				eq("%s = 2^63-1 - %d (valid world): ok, lands exactly on 2^63-1, battery charged, t+1, still valid" % [key, inc[key]],
					[vb, rb["ok"], wb[key], World.device(wb, bs)["stock_mE"], wb["t"], World.validate(cat, wb)],
					[[], true, "9223372036854775807", st1, bw["t"] + 1, []])
			else:
				ok("%s = 2^63-1 - %d + 1 (valid world): ok=false, one error, battery/t/balances untouched" % [key, inc[key]],
					vb.is_empty() and not rb["ok"] and rb["errors"].size() == 1 and JSON.stringify(wb) == bb, [vb, rb["errors"]])


# ---------------------------------------------------------------- M-18..M-21 heat oracles restated (no Thermal / Flow)
## Largest remainder: floors of amount·w/Σw, then one unit each to the largest remainders (ties to
## the lower key), picked one at a time without sorting.
static func osplit(amount: int, keys: Array, ws: Array) -> Array:
	var tot := asum(ws)
	var out: Array = []
	var rem: Array = []
	for i in ws.size():
		out.append(0 if tot == 0 else amount * ws[i] / tot)
		rem.append(0 if tot == 0 else amount * ws[i] % tot)
	var left := amount - asum(out)
	while left > 0 and tot > 0:
		var best := -1
		for i in ws.size():
			if rem[i] > 0 and (best < 0 or rem[i] > rem[best] or (rem[i] == rem[best] and keys[i] < keys[best])):
				best = i
		out[best] += 1
		rem[best] = 0
		left -= 1
	return out


## FT-02 §5.5 rounds restated: returns [cooled per G, used per C, rounds].
static func oshare(cap: Array, dem: Array, adj: Array, c_ids: Array, g_ids: Array) -> Array:
	var cl: Array = cap.duplicate()
	var dl: Array = dem.duplicate()
	var rounds := 0
	while true:
		var got: Array = []
		for gi in dl.size():
			got.append([])
		var any := false
		for ci in cl.size():
			var who: Array = adj[ci].filter(func(gi): return dl[gi] > 0)
			if cl[ci] <= 0 or who.is_empty():
				continue
			var ws: Array = who.map(func(gi): return dl[gi])
			var parts := osplit(mini(cl[ci], asum(ws)), who.map(func(gi): return g_ids[gi]), ws)
			for j in who.size():
				if parts[j] > 0:
					got[who[j]].append([ci, parts[j]])
					any = true
		if not any:
			break
		rounds += 1
		for gi in dl.size():
			if got[gi].is_empty():
				continue
			var ps: Array = got[gi].map(func(p): return p[1])
			var take := mini(asum(ps), dl[gi])
			var parts := osplit(take, got[gi].map(func(p): return c_ids[p[0]]), ps)
			for j in parts.size():
				cl[got[gi][j][0]] -= parts[j]
			dl[gi] -= take
	var cooled: Array = []
	for gi in dem.size():
		cooled.append(dem[gi] - dl[gi])
	var used: Array = []
	for ci in cap.size():
		used.append(cap[ci] - cl[ci])
	return [cooled, used, rounds]


## Orthogonal real-cell contact by brute force: per cooler, ascending indices of the generators with
## a cell pair at Manhattan distance 1.
func ocontact(gens: Array, cools: Array) -> Array:
	var out: Array = []
	for c in cools:
		var cc: Array = World.placed_cells(cat, c["kind"], c["x"], c["y"], c["rot"])
		var lst: Array = []
		for gi in gens.size():
			var g: Dictionary = gens[gi]
			var hit := false
			for a in World.placed_cells(cat, g["kind"], g["x"], g["y"], g["rot"]):
				for b in cc:
					if absi(a.x - b.x) + absi(a.y - b.y) == 1:
						hit = true
			if hit:
				lst.append(gi)
		out.append(lst)
	return out


## G6 step restated (FT-02 §5.4): [add, wear, carry_heat, carry_life] by divmod over D.
static func og6(out: int, rated: int, heat: int, ch: int, cl: int) -> Array:
	var k := World.G6_D / rated
	var nh := heat * out * k + ch
	var nl := 1000 * out * k + cl
	return [nh / World.G6_D, nl / World.G6_D, nh % World.G6_D, nl % World.G6_D]


## Rows of field fid with the given role, in device order.
func rows(w: Dictionary, fid: String, role: String) -> Array:
	return w["devices"].filter(func(d): return d["field"] == fid and eco.role[d["kind"]] == role)


# ---------------------------------------------------------------- M-18 cooling share on legal worlds
func m18_cooling() -> void:
	cur = "M-18"
	# G1-FOOTPRINT-1X1: bootstrap C1 (3,2) touches the single-cell G1 (2,2); its 1 H is cooled in one round
	var w := bootstrap()
	eq("bootstrap valid", World.validate(cat, w), [])
	var rep := Tick.step(cat, eco, w)
	eq("bootstrap tick G1: add/cut/wear/cooled/over/heat/life/status", hv(rep, 1).slice(1),
		[HEAT["G1"][0], 0, 1000, 1000, 0, 0, LIFE["G1"] - 1000, "ok"])
	eq("bootstrap tick C1: c_adj/c_cap/c_used/rounds", hc(rep), [[[0]], [COOL["C1"][0]], [1000], 1])
	# C1 moved by Commands.move: contact only through an orthogonal edge of real cells.
	# G1-FOOTPRINT-1X1: G1 is the single cell (2,2), so only (2,3) contacts (its default (3,2) is the
	# bootstrap contact covered above).
	for c in [[Vector2i(3, 6), []], [Vector2i(3, 5), []], [Vector2i(3, 4), []], [Vector2i(2, 3), [0]]]:
		var wm := bootstrap_c1_at(c[0].x, c[0].y)
		var v := World.validate(cat, wm)
		var rm := Tick.step(cat, eco, wm)
		var heat := 0 if c[1].size() > 0 else 1000
		eq("C1 at %s: valid, c_adj, G1 heat after one tick" % str(c[0]), [v, hc(rm)[0], wm["devices"][0]["heat_mH"]], [[], [c[1]], heat])
	var wa := bootstrap_c1_at(3, 6)
	for i in 3:
		Tick.step(cat, eco, wa)
	eq("no contact: heat accumulates 1 H per tick (3 ticks), C1 unused, 0 rounds", [wa["devices"][0]["heat_mH"], hc(Tick.step(cat, eco, wa)).slice(2)],
		[3000, [[0], 0]])
	# C2 (3,2)-(3,4) next to the single-cell G1: its (3,2) cell is the one contact, cooling once
	var w2 := heat_world(T2_PATH, [["C2", 3, 2, 0]], Vector2i(3, 6))
	var v2 := World.validate(cat, w2)
	eq("C2 along three edges: valid, c_adj/c_cap/c_used/rounds", [v2, hc(Tick.step(cat, eco, w2))],
		[[], [[[], [0]], [COOL["C1"][0], COOL["C2"][0]], [0, 1000], 1]])
	# one C1 between two G1 (ids 1 and 9): 3000 split 6000:1000 → 2571 / 429 (remainders 3000 < 4000)
	# G1-FOOTPRINT-1X1: bootstrap C1 (3,2) between G1#1 (2,2) and G1#9 (3,3), same topology.
	var ws := heat_world([], [["G1", 3, 3, 0]])
	ws["devices"][0]["heat_mH"] = 5000
	var vs := World.validate(cat, ws)
	var rs := Tick.step(cat, eco, ws)
	eq("C1 shared by two G1: valid, c_adj/used/rounds, cooled, heats", [vs, hc(rs)[0], hc(rs)[2], hc(rs)[3], hv(rs, 1)[4], hv(rs, 9)[4], hv(rs, 1)[6], hv(rs, 9)[6]],
		[[], [[0, 1]], [3000], 1, 2571, 429, 3429, 571])
	# two rounds: G1-FOOTPRINT-1X1 single-cell topology — G1#9 at (2,4); C1#2 (3,2) touches G1#1 only,
	# C1#10 (2,3) touches G1#1 and G1#9.
	# r1: #2 → 2000 to #1; #10 → 500 / 2500; #1 takes 2000 split 1600 / 400; #9 takes 2500.
	# r2: #10 has 100 left → #9. Heats 0 / 7400, used 1600 / 3000, #2 keeps 1400 next to a cooled G.
	var wr := heat_world([], [["G1", 2, 4, 0], ["C1", 2, 3, 0]])
	wr["devices"][0]["heat_mH"] = 1000
	wr["devices"][8]["heat_mH"] = 9000
	var vr := World.validate(cat, wr)
	var rr := Tick.step(cat, eco, wr)
	eq("two rounds: valid, c_adj/c_cap/c_used/rounds, heats", [vr, hc(rr), wr["devices"][0]["heat_mH"], wr["devices"][8]["heat_mH"]],
		[[], [[[0], [0, 1]], [3000, 3000], [1600, 3000], 2], 0, 7400])
	# generators that do not run are still cooled (FT-02 §5.3)
	for name in ["gen_on false", "normal_expired", "heat_broken", "under repair", "field paused"]:
		var wn := bootstrap()
		var g: Dictionary = wn["devices"][0]
		g["heat_mH"] = 5000
		match name:
			"gen_on false":
				g["gen_on"] = false
			"under repair":
				g["repair"] = {"kind": "normal", "end_t": 1000000, "paid_C": 45}
			"field paused":
				World.field_rec(wn, "F01")["paused"] = true
			_:
				g["status"] = name
				g["life_ms"] = 0
				g["expired_t"] = 0
		var life0: int = g["life_ms"]
		var vn := World.validate(cat, wn)
		var rn := Tick.step(cat, eco, wn)
		eq("%s: valid, add/wear/cooled/heat/life" % name, [vn, hv(rn, 1)[1], hv(rn, 1)[3], hv(rn, 1)[4], g["heat_mH"], g["life_ms"]], [[], 0, 0, 3000, 2000, life0])
	m18_random()


## Random legal F01 worlds (T2 path, T2-02 in half of them): G1/G4/C1/C2 placed with Commands.build
## at random anchors and rotations, random levels 0/1 and start heat; contact, clamp, share,
## overheat and life checked against the restated oracles and the content constants above.
func m18_random() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 18
	var bad: Array = []
	var st := {"worlds": 0, "shared": 0, "multi_round": 0, "clamped": 0, "over": 0}
	for it in 40:
		var t202 := rng.randi_range(0, 1) == 1
		var w := heat_world(T2_PATH + (["T2-02"] if t202 else []), [])
		var coins: String = w["coins_uC"]
		w["coins_uC"] = Dec.fmt(100000 * Dec.UC_PER_C)
		for j in 20:
			var kind: String = ["G1", "G4", "C1", "C2"][rng.randi_range(0, 3)]
			var r := Commands.build(cat, w, "F01", kind, rng.randi_range(2, 9), rng.randi_range(2, 9), rng.randi_range(0, 3))
			if r["ok"]:
				w = r["world"]
		w["coins_uC"] = coins
		var gens := rows(w, "F01", "generator")
		var cools := rows(w, "F01", "cooler")
		for d in gens + cools:
			d["level"] = rng.randi_range(0, 1)
		for d in gens:
			d["heat_mH"] = [0, rng.randi_range(0, 3000), rng.randi_range(0, 20000), rng.randi_range(0, 120000),
				rng.randi_range(990000, 1000000)][rng.randi_range(0, 4)]
		var v := World.validate(cat, w)
		var lives: Array = gens.map(func(d): return d["life_ms"])
		var h0: Array = gens.map(func(d): return d["heat_mH"])
		var rep := Tick.step(cat, eco, w)
		if not v.is_empty() or not rep["ok"]:
			bad.append([it, v, rep["errors"]])
			continue
		var th: Dictionary = rep["fields"][0]["heat"]
		var adj := ocontact(gens, cools)
		var dem: Array = []
		var cut: Array = []
		for i in gens.size():
			var add: int = HEAT[gens[i]["kind"]][gens[i]["level"]] if th["out"][i] > 0 else 0
			dem.append(mini(h0[i] + add, World.HEAT_MAX_MH))
			cut.append(maxi(0, h0[i] + add - World.HEAT_MAX_MH))
		var cap: Array = cools.map(func(d): return COOL[d["kind"]][d["level"]] * (11 if t202 else 10) / 10)
		var sh := oshare(cap, dem, adj, cools.map(func(d): return d["id"]), gens.map(func(d): return d["id"]))
		var heat: Array = []
		var over: Array = []
		var life: Array = []
		for i in gens.size():
			heat.append(dem[i] - sh[0][i])
			var l: int = lives[i] - (1000 if th["out"][i] > 0 else 0)
			over.append(mini(10000, l) if heat[i] > 100000 else 0)
			life.append(l - over[i])
		var got := [th["c_adj"], th["c_cap"], th["c_used"], th["rounds"], th["cut_mH"], th["cooled_mH"], th["heat_mH"], th["over_ms"], th["life_ms"],
			gens.map(func(d): return d["heat_mH"]), gens.map(func(d): return d["life_ms"])]
		var want := [adj, cap, sh[1], sh[2], cut, sh[0], heat, over, life, heat, life]
		if got != want:
			bad.append([it, got, want])
		st["worlds"] += 1
		var seen := {}
		for a in adj:
			for gi in a:
				if seen.has(gi):
					st["shared"] += 1
				seen[gi] = true
		st["multi_round"] += 1 if sh[2] >= 2 else 0
		st["clamped"] += 1 if asum(cut) > 0 else 0
		st["over"] += 1 if asum(over) > 0 else 0
	eq("40 random legal worlds: valid, ok, c_adj/c_cap/c_used/rounds/cut/cooled/heat/over/life = oracle", bad.slice(0, 2), [])
	# the free F01 land is small, so random worlds rarely need a second round (multi_round is reported,
	# not required); two rounds on a legal world are the hand case above, three on the graphs below.
	ok("random worlds cover generators shared by coolers, clamp and overheat", st["worlds"] == 40 and st["shared"] > 0
		and st["clamped"] > 0 and st["over"] > 0, st)
	# three rounds by hand: C#1 158 {g2,g3}, C#2 263 {g3}, C#3 198 {g1,g2,g3}; demands 92 / 89 / 371.
	# r1: C#1 → 31 / 127, C#2 → 263, C#3 → 33 / 32 / 133; g3 takes 371 as 90 / 187 / 94; left C 37 / 76 / 39.
	# r2: C#1 → g2 26, C#3 → 27 / 12; g2 takes 26 as 18 / 8. r3: C#3 → g1 4. Cooled 64 / 89 / 371.
	var h3 := Thermal.share([158, 263, 198], [92, 89, 371], [[1, 2], [2], [0, 1, 2]], [1, 2, 3], [1, 2, 3])
	eq("three-round share by hand: cooled/used/rounds/errors; oracle agrees", [h3["cooled"], h3["used"], h3["rounds"], h3["errors"],
		oshare([158, 263, 198], [92, 89, 371], [[1, 2], [2], [0, 1, 2]], [1, 2, 3], [1, 2, 3])],
		[[64, 89, 371], [139, 187, 198], 3, [], [[64, 89, 371], [139, 187, 198], 3]])
	# the share alone on random contact graphs (caps and demands on one scale; tiny demands force remainder ties)
	var bad2: Array = []
	var maxr := 0
	for it in 1500:
		var nc := rng.randi_range(1, 5)
		var ng := rng.randi_range(1, 6)
		var cap: Array = []
		var adj: Array = []
		var c_ids: Array = []
		for ci in nc:
			cap.append(rng.randi_range(0, 400))
			c_ids.append(ci * 3 + rng.randi_range(1, 3))
			var a: Array = []
			for gi in ng:
				if rng.randi_range(0, 2) > 0:
					a.append(gi)
			adj.append(a)
		var dem: Array = []
		var g_ids: Array = []
		for gi in ng:
			dem.append([0, rng.randi_range(1, 400), rng.randi_range(1, 400), rng.randi_range(1, 7)][rng.randi_range(0, 3)])
			g_ids.append(gi * 3 + rng.randi_range(1, 3))
		var s := Thermal.share(cap, dem, adj, c_ids, g_ids)
		var o := oshare(cap, dem, adj, c_ids, g_ids)
		var left_next := false
		for ci in nc:
			for gi in adj[ci]:
				if cap[ci] - o[1][ci] > 0 and dem[gi] - o[0][gi] > 0:
					left_next = true
		if [s["cooled"], s["used"], s["rounds"]] != o or not s["errors"].is_empty() or o[2] > nc + ng or left_next or asum(o[0]) != asum(o[1]):
			bad2.append([cap, dem, adj, s, o])
		maxr = maxi(maxr, o[2])
	eq("1500 random contact graphs: share = restated rounds, rounds ≤ |C|+|G|, no cooler with capacity next to heat left, Σcooled = Σused",
		bad2.slice(0, 2), [])
	ok("random graphs reach ≥ 3 rounds", maxr >= 3, maxr)


# ---------------------------------------------------------------- M-19 clamp, overheat wear, expiry class
func m19_overheat() -> void:
	cur = "M-19"
	# bootstrap G1 (id 1) at t = 37, C1 touching (3,2) or moved away (3,6).
	# [name, start heat, start life, cooled?, add/cut/wear/cooled/over/heat/life/status, expired_t]
	var cases := [
		["exactly 100 H after cooling (102 + 1 − 3)", 102000, 600000, true, [1000, 0, 1000, 3000, 0, 100000, 599000, "ok"], null],
		["100.001 H after cooling", 102001, 600000, true, [1000, 0, 1000, 3000, 10000, 100001, 589000, "ok"], null],
		["exactly 100 H, no cooler", 99000, 600000, false, [1000, 0, 1000, 0, 0, 100000, 599000, "ok"], null],
		["100.001 H, no cooler", 99001, 600000, false, [1000, 0, 1000, 0, 10000, 100001, 589000, "ok"], null],
		["clamp 999.5 + 1 H to 1000 H, then cooled", 999500, 600000, true, [1000, 500, 1000, 3000, 10000, 997000, 589000, "ok"], null],
		["clamp, no cooler", 999999, 600000, false, [1000, 999, 1000, 0, 10000, 1000000, 589000, "ok"], null],
		["life 1 s, cooled → normal_expired", 0, 1000, true, [1000, 0, 1000, 1000, 0, 0, 0, "normal_expired"], 37],
		["life 1 s, exactly 100 H → normal_expired", 99000, 1000, false, [1000, 0, 1000, 0, 0, 100000, 0, "normal_expired"], 37],
		["life 1 s, 100.001 H → heat_broken (normal wear empties it)", 99001, 1000, false, [1000, 0, 1000, 0, 0, 100001, 0, "heat_broken"], 37],
		["life 5 s, 201 H → overheat wear capped at 4 s → heat_broken", 200000, 5000, false, [1000, 0, 1000, 0, 4000, 201000, 0, "heat_broken"], 37],
		["life 11 s, 201 H → 1 + 10 s → heat_broken", 200000, 11000, false, [1000, 0, 1000, 0, 10000, 201000, 0, "heat_broken"], 37],
		["life 12 s, 201 H → 1 s left, ok", 200000, 12000, false, [1000, 0, 1000, 0, 10000, 201000, 1000, "ok"], null],
	]
	for c in cases:
		var w := bootstrap() if c[3] else bootstrap_c1_at(3, 6)
		w["t"] = 37
		var g: Dictionary = w["devices"][0]
		g["heat_mH"] = c[1]
		g["life_ms"] = c[2]
		var v := World.validate(cat, w)
		var rep := Tick.step(cat, eco, w)
		var listed: Array = [] if c[5] == null else [{"id": 1, "status": c[4][7]}]
		eq(c[0] + ": valid, ok, add/cut/wear/cooled/over/heat/life/status, row, expired_t, expired list",
			[v, rep["ok"], hv(rep, 1).slice(1), [g["heat_mH"], g["life_ms"], g["status"]], g["expired_t"], rep["expired"]],
			[[], true, c[4], [c[4][5], c[4][6], c[4][7]], c[5], listed])
	# an already broken unit keeps its class and expired_t (no output, no wear; overheat wear stops at 0)
	for c in [["heat_broken", 0, true, 0], ["normal_expired", 200000, false, 200000]]:
		var w := bootstrap() if c[2] else bootstrap_c1_at(3, 6)
		w["t"] = 37
		var g: Dictionary = w["devices"][0]
		g["status"] = c[0]
		g["life_ms"] = 0
		g["expired_t"] = 3
		g["heat_mH"] = c[1]
		var v := World.validate(cat, w)
		var rep := Tick.step(cat, eco, w)
		eq("already %s at %d mH: keeps class, expired_t 3, life 0, heat %d, nothing listed" % [c[0], c[1], c[3]],
			[v, rep["ok"], g["status"], g["expired_t"], g["life_ms"], g["heat_mH"], hv(rep, 1)[5], rep["expired"]], [[], true, c[0], 3, 0, c[3], 0, []])
	# G4 (5,6) r0 + C2 (7,6) r0 on the T2 path: 10 + 8 H, C2 12 H (13.2 H with T2-02 cooling ×1.10)
	for t202 in [false, true]:
		var w := heat_world(T2_PATH + (["T2-02"] if t202 else []), [["G4", 5, 6, 0], ["C2", 7, 6, 0]])
		w["devices"][8]["heat_mH"] = 10000
		var v := World.validate(cat, w)
		var rep := Tick.step(cat, eco, w)
		var cap: int = 13200 if t202 else 12000
		eq("G4 + C2 (T2-02 %s): valid, G4 runs, add, c_adj/c_cap/c_used/rounds, G4 heat/life" % str(t202),
			[v, hv(rep, 9)[0] > 0, hv(rep, 9)[1], hc(rep), w["devices"][8]["heat_mH"], w["devices"][8]["life_ms"]],
			[[], true, HEAT["G4"][0], [[[0], [1]], [3300 if t202 else 3000, cap], [1000, cap], 1], 18000 - cap, LIFE["G4"] - 1000])
	# G5 (5,8) rect 3×2 on the T5 path: with C3 (5,6) T4 touching it, and alone (overheat on the 4th tick)
	var w5 := heat_world(T5_PATH, [["G5", 5, 8, 0], ["C3", 5, 6, 0]])
	w5["devices"][8]["heat_mH"] = 100000
	var v5 := World.validate(cat, w5)
	var r5 := Tick.step(cat, eco, w5)
	eq("G5 + C3: valid, c_adj/c_cap/c_used, G5 add/cooled/heat/over", [v5, hc(r5).slice(0, 3), hv(r5, 9)[1], hv(r5, 9)[4], hv(r5, 9)[6], hv(r5, 9)[5]],
		[[], [[[0], [1]], [3000, COOL["C3"][0]], [1000, COOL["C3"][0]]], HEAT["G5"][0], COOL["C3"][0], 100000 + HEAT["G5"][0] - COOL["C3"][0], 0])
	var w6 := heat_world(T5_PATH, [["G5", 5, 8, 0]])
	var hs: Array = []
	for i in 4:
		Tick.step(cat, eco, w6)
		hs.append([w6["devices"][8]["heat_mH"], w6["devices"][8]["life_ms"]])
	eq("G5 alone: 28 / 56 / 84 / 112 H, overheat wear only on the 4th tick", [World.validate(cat, w6), hs],
		[[], [[28000, LIFE["G5"] - 1000], [56000, LIFE["G5"] - 2000], [84000, LIFE["G5"] - 3000], [112000, LIFE["G5"] - 14000]]])


# ---------------------------------------------------------------- M-20 repair completion at tick start
func m20_repair() -> void:
	cur = "M-20"
	# bootstrap G1 at k = 10, C1 touching (3 H).
	# [name, status, life, heat, repair, gen_on, want status/life/expired_t/repair/gen_on/heat, runs, repaired]
	var rn := {"kind": "normal", "end_t": 10, "paid_C": 45}
	var rn11 := {"kind": "normal", "end_t": 11, "paid_C": 45}
	var rt := {"kind": "thermal", "end_t": 10, "paid_C": 90}
	var rp := {"kind": "normal", "end_t": 100, "paid_C": 45}
	var cases := [
		["normal repair due (end_t = k): finished first, runs this tick", "normal_expired", 0, 3000, rn, true,
			["ok", LIFE["G1"] - 1000, null, null, true, 1000], true, [{"id": 1, "kind": "normal"}]],
		["normal repair end_t = k + 1: not yet, no output, still cooled", "normal_expired", 0, 3000, rn11, true,
			["normal_expired", 0, 5, rn11, true, 0], false, []],
		["thermal repair due: switched off, life max, heat kept, then overheat wear", "heat_broken", 0, 150000, rt, true,
			["ok", LIFE["G1"] - 10000, null, null, false, 147000], false, [{"id": 1, "kind": "thermal"}]],
		["normal repair overdue (end_t < k), unit off: finished, gen_on kept false", "normal_expired", 0, 0, {"kind": "normal", "end_t": 4, "paid_C": 45}, false,
			["ok", LIFE["G1"], null, null, false, 0], false, [{"id": 1, "kind": "normal"}]],
		["repair in progress on an overheated ok unit: no output, overheat wear", "ok", 300000, 150000, rp, true,
			["ok", 290000, null, rp, true, 147000], false, []],
		["repair in progress, life 5 s, overheated: life 0 → heat_broken at k", "ok", 5000, 150000, rp, true,
			["heat_broken", 0, 10, rp, true, 147000], false, []],
	]
	for c in cases:
		var w := bootstrap()
		w["t"] = 10
		var g: Dictionary = w["devices"][0]
		g["status"] = c[1]
		g["life_ms"] = c[2]
		g["expired_t"] = null if c[1] == "ok" else 5
		g["heat_mH"] = c[3]
		g["repair"] = c[4].duplicate()
		g["gen_on"] = c[5]
		var v := World.validate(cat, w)
		var rep := Tick.step(cat, eco, w)
		eq(c[0] + ": valid, ok, status/life/expired_t/repair/gen_on/heat, runs, repaired",
			[v, rep["ok"], [g["status"], g["life_ms"], g["expired_t"], g["repair"], g["gen_on"], g["heat_mH"]], hv(rep, 1)[0] > 0, rep["repaired"]],
			[[], true, c[6], c[7], c[8]])
	# G6 (5,8) on the T5 path with G1 off: the repair resets carry_life to 0 and keeps carry_heat
	for kind in ["thermal", "normal"]:
		var w := heat_world(T5_PATH, [["G6", 5, 8, 0]])
		w["t"] = 10
		w["devices"][0]["gen_on"] = false
		var g6: Dictionary = w["devices"][8]
		g6["status"] = "heat_broken" if kind == "thermal" else "normal_expired"
		g6["life_ms"] = 0
		g6["expired_t"] = 5
		g6["heat_mH"] = 50000
		g6["carry_heat"] = 12345
		g6["carry_life"] = 67890
		g6["repair"] = {"kind": kind, "end_t": 10, "paid_C": 600}
		var v := World.validate(cat, w)
		var rep := Tick.step(cat, eco, w)
		var o: int = hv(rep, 9)[0]
		var s := og6(o, G6_RATED[0], HEAT["G6"][0], 12345, 0)
		eq("G6 %s repair due: valid, ok, status, gen_on, out > 0, add/wear/carry_heat/carry_life = G6 step from (12345, 0), heat, life" % kind,
			[v, rep["ok"], g6["status"], g6["gen_on"], o > 0, [hv(rep, 9)[1], hv(rep, 9)[3], g6["carry_heat"], g6["carry_life"]], g6["heat_mH"], g6["life_ms"]],
			[[], true, "ok", kind == "normal", kind == "normal", s, 50000 + s[0], LIFE["G6"] - s[1]])


# ---------------------------------------------------------------- M-21 G6 fixed-denominator carry
func m21_g6_carry() -> void:
	cur = "M-21"
	# hand values, D = 340 340 000: [out, rated, heat rate, carry_heat, carry_life] → [add, wear, carry_heat, carry_life]
	var hand := [
		[[50000, 140000, 6000, 0, 0], [2142, 357, 291720000, 48620000]],          # L0, k 2431
		[[50000, 182000, 7500, 0, 0], [2060, 274, 149600000, 246840000]],         # L1, k 1870
		[[50000, 154000, 6000, 0, 0], [1948, 324, 17680000, 229840000]],          # L0 + T5-01, k 2210
		[[50000, 140000, 6000, 340339999, 0], [2143, 357, 291719999, 48620000]],  # carry rolls over
		[[140000, 140000, 6000, 777, 888], [6000, 1000, 777, 888]],               # full output
		[[0, 182000, 7500, 777, 888], [0, 0, 777, 888]],                          # out 0 changes nothing
	]
	for h in hand:
		var a: Array = h[0]
		var r := Thermal.g6(a[0], a[1], a[2], a[3], a[4])
		eq("G6 step %s: Thermal = oracle = hand" % str(a), [[r["add_mH"], r["wear_ms"], r["carry_heat"], r["carry_life"]], og6(a[0], a[1], a[2], a[3], a[4]), r["errors"]],
			[h[1], h[1], []])
	for a in [[140001, 140000, 6000, 0, 0], [1, 140000, 6000, World.G6_D, 0], [1, 150000, 6000, 0, 0], [-1, 140000, 6000, 0, 0]]:
		ok("G6 step input %s rejected" % str(a), not Thermal.g6(a[0], a[1], a[2], a[3], a[4])["errors"].is_empty())
	# legal T5 world, G6 (5,8), G1 off: segments L0 → L1 → L1 + T5-01 → off → L0 + T5-01, 7 ticks each,
	# t moved to another phase at each segment start; heat reset before each tick (carry does not read heat).
	var w := heat_world(T5_PATH, [["G6", 5, 8, 0]])
	w["devices"][0]["gen_on"] = false
	var bad: Array = []
	var segs: Array = []
	var kept: Array = []
	var t0 := [0, 500, 1000, 1500, 2000]
	var parts := ["L0", "L1", "L1 + T5-01", "off", "L0 + T5-01"]
	for p in parts.size():
		var before: Array = [w["devices"][8]["carry_heat"], w["devices"][8]["carry_life"]]
		match parts[p]:
			"L1":
				w["devices"][8]["level"] = 1
			"L1 + T5-01":
				w = research_now(w, "T5-01")
			"off":
				w["devices"][8]["gen_on"] = false
			"L0 + T5-01":
				w["devices"][8]["gen_on"] = true
				w["devices"][8]["level"] = 0
		var g6: Dictionary = w["devices"][8]
		kept.append([g6["carry_heat"], g6["carry_life"]] == before)
		w["t"] = t0[p]
		var lv: int = g6["level"]
		var rated: int = G6_RATED[lv] * (11 if "T5-01" in parts[p] else 10) / 10
		var hr: int = HEAT["G6"][lv]
		var c0: Array = [g6["carry_heat"], g6["carry_life"]]
		var sums := [0, 0, 0]
		for i in 7:
			g6["heat_mH"] = 0
			var ch: int = g6["carry_heat"]
			var cl: int = g6["carry_life"]
			var life: int = g6["life_ms"]
			var rep := Tick.step(cat, eco, w)
			var o: int = hv(rep, 9)[0]
			var want := og6(o, rated, hr, ch, cl)
			var got := [hv(rep, 9)[1], hv(rep, 9)[3], g6["carry_heat"], g6["carry_life"]]
			if not rep["ok"] or got != want or o > rated or g6["heat_mH"] != want[0] or g6["life_ms"] != life - want[1]:
				bad.append([parts[p], i, o, rated, got, want, rep["errors"]])
			sums[0] += o
			sums[1] += got[0]
			sums[2] += got[1]
		var k := World.G6_D / rated
		segs.append([parts[p], sums[0] > 0 or parts[p] == "off", sums[1] * World.G6_D + g6["carry_heat"] - c0[0] == hr * k * sums[0],
			sums[2] * World.G6_D + g6["carry_life"] - c0[1] == 1000 * k * sums[0], World.validate(cat, w)])
	eq("35 ticks: per tick add/wear/carries = G6 step from the previous carry (fixed D), out ≤ rated, heat/life follow", bad.slice(0, 2), [])
	eq("carry unchanged by the level change, T5-01 research, switching off and back", kept, [true, true, true, true, true])
	eq("per segment: produced (or off), Σadd·D + Δcarry_heat = heat·(D/rated)·Σout, same for life, world valid", segs,
		parts.map(func(n): return [n, true, true, true, []]))


# ---------------------------------------------------------------- M-17 timing (economy step only)
func m17_timing() -> void:
	cur = "M-17"
	var wb := bootstrap()
	var t0 := Time.get_ticks_usec()
	for i in 1000:
		Tick.step(cat, eco, wb)
	var boot_us := (Time.get_ticks_usec() - t0) / 1000.0
	var w := World.new_world(cat, 0)
	w["researched"] = cat.node_order.duplicate()
	for fr in w["fields"]:
		fr["enabled"] = true
		var fid: String = fr["id"]
		for k in ["N1", "N2", "N3", "N4"]:
			add(w, fid, k, 2)
			add(w, fid, k, 2)
		for k in ["G1", "G2", "G3", "G4", "G5", "G6", "G6", "C1", "C2", "C3", "S1", "S2", "S3", "U1", "U1", "U2", "U2", "U3", "R1", "R2", "R3"]:
			add(w, fid, k, 1)
	var t1 := Time.get_ticks_usec()
	var okc := true
	for i in 500:
		okc = Tick.step(cat, eco, w)["ok"] and okc
	var dense_us := (Time.get_ticks_usec() - t1) / 500.0
	timing["step_us_bootstrap"] = boot_us
	timing["step_us_dense"] = dense_us
	timing["dense_devices"] = w["devices"].size()
	ok("dense world (6 fields, %d devices) 500 steps ok" % w["devices"].size(), okc, "")
	ok("dense world mean step ≤ 4 ms (FT-02 §12.2 candidate; economy part only)", dense_us <= 4000.0, "%.1f µs/step, bootstrap %.1f µs/step" % [dense_us, boot_us])
