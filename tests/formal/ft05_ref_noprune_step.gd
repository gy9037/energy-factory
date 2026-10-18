extends RefCounted
## FT05 V05 test-only reference (never loaded by the game): the same core Tick and the same
## automatic normal maintenance as OperatingStep, without any of its shortcuts: no forecast cache, no
## energy-source predicate, no "every candidate affordable" early exit. Every candidate is probed in
## fee/field/id order and the future projection always steps until the first positive income or the
## end of the window, so a pruned/cached answer is compared with an unpruned one (design v2 R2).
## Exposes per-probe detail and the 1-based tick of the first future sale for boundary checks.
const Tick = preload("res://src/formal/model/tick.gd")
const World = preload("res://src/formal/model/world.gd")
const Commands = preload("res://src/formal/model/commands.gd")
const Dec = preload("res://src/formal/model/dec.gd")
const Flow = preload("res://src/formal/model/flow.gd")
const Step = preload("res://src/formal/model/operating_step.gd")

## Session duck typing only (new_round()/retry() clear it); the reference never stores anything.
var forecast_cache := {}
var probe_ticks := 6
var window := 0 # 0: eco.cycle_s
var forecast_ticks := 0
var candidate_ticks := 0
var last_probes: Array = []
var last_first_sale := 0
## Session job duck typing (FT05-IR-02 S1): advance() runs the whole tick at once, never split.
var _job := {}

func running() -> bool:
	return not _job.is_empty()

func discard() -> void:
	_job = {}

func begin(cat, eco, w: Dictionary) -> void:
	_job = {"cat":cat,"eco":eco,"w":w}

func job_progress() -> Dictionary:
	return {}

func advance(_deadline_us: int) -> Dictionary:
	var j := _job
	_job = {}
	return step(j["cat"],j["eco"],j["w"])

func step(cat, eco, w: Dictionary) -> Dictionary:
	if w["bankrupt"] == 1:
		return {"ok":false,"errors":["bankrupt world cannot advance"],"t":w["t"]}
	var r := Tick.step(cat,eco,w)
	r["auto_repairs"] = []
	r["first_aid"] = 0
	r["aid_grant_uC"] = 0
	r["aid_device"] = 0
	r["bankrupt"] = 0
	r["recovery_reason"] = ""
	if not r["ok"]: return r
	r["auto_repairs"] = Step.automatic(cat,w)
	var a := assess(cat,eco,w,r["income_uC"])
	if not a["ok"]:
		r["ok"] = false
		r["errors"].append(a["error"])
		return r
	r["recovery_reason"] = a["reason"]
	if a["id"] != 0:
		if w["first_aid_used"] == 0:
			var d := World.device(w,a["id"])
			var fee: int = Commands.repair_quote(cat,d)["fee_C"]
			r["aid_grant_uC"] = fee*Dec.UC_PER_C-World.coins_uC(w)
			r["aid_device"] = d["id"]
			w["coins_uC"] = "0"
			w["first_aid_used"] = 1
			d["repair"] = {"kind":"normal","end_t":w["t"]+5,"paid_C":fee}
			r["first_aid"] = 1
		else:
			w["bankrupt"] = 1
			r["bankrupt"] = 1
	return r


func assess(cat, eco, w: Dictionary, income: int) -> Dictionary:
	last_probes = []
	last_first_sale = 0
	var none := {"ok":true,"id":0,"reason":""}
	if income > 0:
		none["reason"] = "selling"
		return none
	var rates: Dictionary = eco.rates(w["researched"])
	var ds: Array = []
	for d in w["devices"]:
		if cat.kinds[d["kind"]]["role"] != "generator" or d["status"] != "normal_expired" or d["repair"] != null or not d["gen_on"]: continue
		var f := World.field_rec(w,d["field"])
		if not f["enabled"] or f["paused"]: continue
		var devs: Array = w["devices"].filter(func(x):return x["field"] == f["id"])
		var o := Flow.route(Flow.gather(eco,rates,f,devs,eco.phase_index(w["t"])))
		if o["connected"] and o["sale_req"] > 0: ds.append(d)
	if ds.is_empty():
		none["reason"] = "no_normal_sale_candidate"
		return none
	ds.sort_custom(func(a,b):
		var ca: int = Commands.repair_quote(cat,a)["fee_C"]
		var cb: int = Commands.repair_quote(cat,b)["fee_C"]
		if ca != cb: return ca < cb
		if a["field"] != b["field"]: return a["field"] < b["field"]
		return a["id"] < b["id"])
	var qualified := {}
	for d in ds:
		var p := repair_probe(cat,eco,w,d["id"])
		if not p["ok"]: return p
		last_probes.append(p)
		if p["eligible"] and qualified.is_empty(): qualified = d
	if qualified.is_empty():
		none["reason"] = "repair_cannot_restore_safe_sale"
		return none
	if World.coins_uC(w) >= Commands.repair_quote(cat,qualified)["fee_C"]*Dec.UC_PER_C:
		none["reason"] = "can_afford"
		return none
	var future := future_sale(cat,eco,w)
	if not future["ok"]: return future
	if future["sale"]:
		none["reason"] = "waiting_for_existing_capacity"
		return none
	return {"ok":true,"id":qualified["id"],"reason":"normal_expiry_no_funds"}


## Normal repair paid from the hypothetical grant at s, end_t = s+5; probe_ticks ticks s, s+1, ...
## Eligible: positive target-field income in the LAST probed tick and target heat <= 100000 mH
## after that tick's cooling (design v2 R2: exactly 100000 allowed, 100001 refused).
func repair_probe(cat, eco, w: Dictionary, id: int) -> Dictionary:
	var c: Dictionary = w.duplicate(true)
	var d := World.device(c,id)
	var fee: int = Commands.repair_quote(cat,d)["fee_C"]
	c["coins_uC"] = Dec.fmt(maxi(0,World.coins_uC(c)-fee*Dec.UC_PER_C))
	d["repair"] = {"kind":"normal","end_t":c["t"]+5,"paid_C":fee}
	var sales: Array = []
	for i in probe_ticks:
		var r := Tick.step(cat,eco,c)
		candidate_ticks += 1
		if not r["ok"]: return {"ok":false,"error":"reference repair projection: "+str(r["errors"])}
		Step.automatic(cat,c)
		var sale := 0
		for f in r["fields"]:
			if f["in"]["field"] == d["field"]: sale = f["out"]["income_uC"]
		sales.append(sale)
	return {"ok":true,"id":id,"fee_C":fee,"eligible":sales.back() > 0 and d["heat_mH"] <= 100000,
		"sale_uC_per_tick":sales,"heat_mH":d["heat_mH"],"status":d["status"]}


## Steps the whole window (cycle_s unless window > 0) from w, no source predicate, no cache.
func future_sale(cat, eco, w: Dictionary) -> Dictionary:
	last_first_sale = 0
	var n: int = window if window > 0 else eco.cycle_s
	var c: Dictionary = w.duplicate(true)
	for i in n:
		var r := Tick.step(cat,eco,c)
		forecast_ticks += 1
		if not r["ok"]: return {"ok":false,"error":"reference future projection: "+str(r["errors"])}
		Step.automatic(cat,c)
		if r["income_uC"] > 0:
			last_first_sale = i+1
			return {"ok":true,"sale":true}
	return {"ok":true,"sale":false}
