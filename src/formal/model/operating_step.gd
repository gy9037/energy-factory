extends RefCounted
## FT05: same core Tick online/offline/projection, then automatic normal maintenance and aid.
## Pure data only: no Store, UI, event handles, clock overrides or I/O. Projection never calls aid.
const Tick = preload("res://src/formal/model/tick.gd")
const World = preload("res://src/formal/model/world.gd")
const Commands = preload("res://src/formal/model/commands.gd")
const Dec = preload("res://src/formal/model/dec.gd")
const Flow = preload("res://src/formal/model/flow.gd")
const ProbeJob = preload("res://src/formal/model/repair_probe_job.gd")

var forecast_cache := {}
var use_cache := true
var forecast_ticks := 0
var candidate_ticks := 0
var cache_hits := 0
## S2 diagnostics count actual work, not the original six-whole-world-ticks per candidate estimate.
var use_probe_fast := true
var use_probe_classes := true
var probe_candidates := 0
var baseline_ticks := 0
var fast_probes := 0
var fallback_probes := 0
var classes := 0
var class_hits := 0
var probe_log: Array = []

## Advances w IN PLACE. w must be the caller's private candidate (Session passes a deep copy and
## publishes it only on success); on ok=false it may be partly advanced and must be discarded.
func step(cat, eco, w: Dictionary) -> Dictionary:
	if w["bankrupt"] == 1:
		return {"ok":false,"errors":["bankrupt world cannot advance"],"t":w["t"]}
	var c: Dictionary = w
	var r := Tick.step(cat,eco,c)
	r["auto_repairs"] = []
	r["first_aid"] = 0
	r["aid_grant_uC"] = 0
	r["aid_device"] = 0
	r["bankrupt"] = 0
	r["recovery_reason"] = ""
	if not r["ok"]: return r
	r["auto_repairs"] = automatic(cat,c)
	var a := assess(cat,eco,c,r["income_uC"])
	if not a["ok"]:
		r["ok"] = false
		r["errors"].append(a["error"])
		return r
	r["recovery_reason"] = a["reason"]
	if a.get("id",0) != 0:
		if c["first_aid_used"] == 0:
			var d := World.device(c,a["id"])
			var fee: int = Commands.repair_quote(cat,d)["fee_C"]
			var have := World.coins_uC(c)
			# FT02 §6: grant = fee×10^6 − coins exactly. Past int64 (coins near -2^63) that is a failed
			# assertion (§9.5): ok=false, so the candidate is discarded before any publish or save.
			if have < 0 and fee*Dec.UC_PER_C > Dec.INT64_MAX + have:
				r["ok"] = false
				r["errors"].append("aid grant %d - (%d) above int64" % [fee*Dec.UC_PER_C,have])
				return r
			r["aid_grant_uC"] = fee*Dec.UC_PER_C-have
			r["aid_device"] = d["id"]
			# Exactly the missing µC, immediately paid: no rounded grant, no spare money.
			c["coins_uC"] = "0"
			c["first_aid_used"] = 1
			d["repair"] = {"kind":"normal","end_t":c["t"]+5,"paid_C":fee}
			r["first_aid"] = 1
		else:
			c["bankrupt"] = 1
			r["bankrupt"] = 1
	return r


static func automatic(cat, w: Dictionary) -> Array:
	var started: Array = []
	if not ("T2-01" in w["researched"]): return started
	var ds: Array = []
	for d in w["devices"]:
		if cat.kinds[d["kind"]]["role"] != "generator": continue
		var f := World.field_rec(w,d["field"])
		if f["enabled"] and f["auto_maint"] and not f["paused"] and d["gen_on"] and d["status"] == "normal_expired" and d["repair"] == null: ds.append(d)
	ds.sort_custom(func(a,b):
		if a["expired_t"] != b["expired_t"]: return a["expired_t"] < b["expired_t"]
		if a["field"] != b["field"]: return a["field"] < b["field"]
		return a["id"] < b["id"])
	for d in ds:
		var q := Commands.repair_quote(cat,d)
		var fee: int = q["fee_C"]*Dec.UC_PER_C
		if World.coins_uC(w) >= fee:
			w["coins_uC"] = Dec.fmt(World.coins_uC(w)-fee)
			d["repair"] = {"kind":"normal","end_t":w["t"]+q["dur_s"],"paid_C":q["fee_C"]}
			started.append(d["id"])
	return started


## Independent predicates: zero actual income, viable chain/customer, unpaused normal expiry,
## insufficient money, then same-rule future-sale and repair-safety projections (FT02 §6).
func assess(cat, eco, w: Dictionary, income: int) -> Dictionary:
	var none := {"ok":true,"id":0,"reason":""}
	if income > 0:
		none["reason"] = "selling"
		return none
	var ds: Array = []
	var fields := {}
	var rates: Dictionary = eco.rates(w["researched"])
	for d in w["devices"]:
		if cat.kinds[d["kind"]]["role"] != "generator" or d["status"] != "normal_expired" or d["repair"] != null or not d["gen_on"]: continue
		var f := World.field_rec(w,d["field"])
		if not f["enabled"] or f["paused"]: continue
		if not fields.has(f["id"]):
			var devs: Array = w["devices"].filter(func(x):return x["field"] == f["id"])
			var g := Flow.gather(eco,rates,f,devs,eco.phase_index(w["t"]))
			fields[f["id"]] = Flow.route(g)
		var o: Dictionary = fields[f["id"]]
		if not o["connected"] or o["sale_req"] == 0: continue
		ds.append(d)
	if ds.is_empty():
		none["reason"] = "no_normal_sale_candidate"
		return none
	ds.sort_custom(func(a,b):
		var ca: int = Commands.repair_quote(cat,a)["fee_C"]
		var cb: int = Commands.repair_quote(cat,b)["fee_C"]
		if ca != cb: return ca < cb
		if a["field"] != b["field"]: return a["field"] < b["field"]
		return a["id"] < b["id"])
	# No grant is needed if every candidate's fee is affordable; otherwise test in price order.
	if World.coins_uC(w) >= Commands.repair_quote(cat,ds.back())["fee_C"]*Dec.UC_PER_C:
		none["reason"] = "can_afford"
		return none
	var qualified := {}
	for d in ds:
		var test := repair_probe(cat,eco,w,d["id"])
		if not test["ok"]: return test
		if test["eligible"]:
			qualified = d
			break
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


func repair_probe(cat, eco, w: Dictionary, id: int) -> Dictionary:
	var c: Dictionary = w.duplicate(true)
	var d := World.device(c,id)
	var fee: int = Commands.repair_quote(cat,d)["fee_C"]
	# Hypothetical grant is spent immediately. All other money/priority/states remain identical.
	# max(0, coins - fee) by comparison first: coins - fee wraps when coins is near -2^63.
	var have := World.coins_uC(c)
	c["coins_uC"] = Dec.fmt(have-fee*Dec.UC_PER_C) if have > fee*Dec.UC_PER_C else "0"
	d["repair"] = {"kind":"normal","end_t":c["t"]+5,"paid_C":fee}
	var r := {}
	for i in 6:
		r = Tick.step(cat,eco,c)
		candidate_ticks += 1
		if not r["ok"]: return {"ok":false,"error":"aid repair projection: "+str(r["errors"])}
		automatic(cat,c)
	var sale := 0
	for f in r["fields"]:
		if f["in"]["field"] == d["field"]: sale = f["out"]["income_uC"]
	return {"ok":true,"eligible":sale > 0 and d["heat_mH"] <= 100000}


## Cache ONLY positive deterministic suffixes. Any gameplay input change misses this key.
static func forecast_key(w: Dictionary) -> String:
	# Progress is not an economic input. Copy before erasing so key construction is read-only.
	var fields: Array = w["fields"].duplicate(true)
	for f in fields: f.erase("ach")
	return JSON.stringify([w["t"],w["coins_uC"],w["rp_uRP"],w["researched"],fields,w["devices"],w["first_aid_used"]]).sha256_text()


func future_sale(cat, eco, w: Dictionary) -> Dictionary:
	# Necessary energy-source predicate: before the first future income no money can increase.
	# With no usable generator, normal repair/affordable auto-repair or stored energy, a sale is
	# impossible in any phase. This avoids 1440 empty steps on the ordinary exhausted-wind path.
	var source := false
	var connected := {}
	for f in w["fields"]:
		var net := [false,false,false,false]
		var customer := false
		for d in w["devices"]:
			if d["field"] != f["id"]: continue
			if eco.role[d["kind"]] == "network": net[eco.stage[d["kind"]]] = true
			if eco.role[d["kind"]] == "customer": customer = true
		connected[f["id"]] = customer and not (false in net)
	for d in w["devices"]:
		var f := World.field_rec(w,d["field"])
		if not f["enabled"] or not connected[f["id"]]: continue
		var role: String = cat.kinds[d["kind"]]["role"]
		if role == "storage" and d["stock_mE"] > 0: source = true
		if role != "generator" or f["paused"] or not d["gen_on"]: continue
		if d["status"] == "ok" or (d["repair"] != null and d["repair"]["kind"] == "normal"): source = true
		if d["status"] == "normal_expired" and f["auto_maint"] and "T2-01" in w["researched"] and World.coins_uC(w) >= Commands.repair_quote(cat,d)["fee_C"]*Dec.UC_PER_C: source = true
	if not source: return {"ok":true,"sale":false}
	# Design v2 R2: the cache is consulted ONLY at this entry. A miss runs the full window; a hit
	# in mid-window could extend it past cycle_s (stored suffix distance is not kept). Path keys
	# are built only to store the positive suffix, and not at all without the cache.
	var path: Array = []
	if use_cache:
		var k0 := forecast_key(w)
		if forecast_cache.has(k0):
			cache_hits += 1
			return {"ok":true,"sale":true}
		path.append(k0)
	var c: Dictionary = w.duplicate(true)
	for i in eco.cycle_s:
		var r := Tick.step(cat,eco,c)
		forecast_ticks += 1
		if not r["ok"]: return {"ok":false,"error":"aid future projection: "+str(r["errors"])}
		automatic(cat,c)
		if r["income_uC"] > 0:
			if use_cache:
				if forecast_cache.size()+path.size() > eco.cycle_s: forecast_cache.clear()
				for k in path: forecast_cache[k] = true
			return {"ok":true,"sale":true}
		if use_cache and i+1 < eco.cycle_s: path.append(forecast_key(c))
	return {"ok":true,"sale":false}


## ---- FT05-IR-02 S1: step() as a resumable job; step() above stays the synchronous reference ----
## begin() takes the caller's private candidate w, advanced IN PLACE as by step(). Each advance() runs
## at least one Tick.step and stops before the next one once Time.get_ticks_usec() >= deadline_us.
## The work, its order, the counters and the cache writes are step()'s: the report advance() returns
## at the end equals step()'s, and w then equals step()'s world. advance() returns {} while unfinished.
## Phases: main (core Tick + automatic) -> collect (assess up to the probes) -> probe (candidate i,
## tick k of 6) -> post (affordability, source predicate, cache entry) -> forecast (tick j) -> aid.
## At most one job per OperatingStep; begin() replaces it, discard() drops it.
var _job: Dictionary = {}

func running() -> bool:
	return not _job.is_empty()

func discard() -> void:
	_job = {}

func begin(cat, eco, w: Dictionary) -> void:
	probe_log = []
	_job = {"cat":cat,"eco":eco,"c":w,"ph":"main","r":{},"a":{},"ds":[],"i":0,"k":0,"pc":{},"pd":{},
		"q":{},"path":[],"j":0,"fc":{},"probe_ctx":null,"probe_started":false,"work":0}

## Display only: the phase and its position ({} without a job).
func job_progress() -> Dictionary:
	if _job.is_empty(): return {}
	return {"phase":("probe" if _job["ph"] == "fast" else _job["ph"]),"probe":_job["i"],"probes":_job["ds"].size(),"probe_tick":_job["k"],"work":_job["work"],
		"forecast_tick":_job["j"],"window":_job["eco"].cycle_s}

func advance(deadline_us: int) -> Dictionary:
	var j: Dictionary = _job
	var cat = j["cat"]
	var eco = j["eco"]
	var c: Dictionary = j["c"]
	var ticked := false
	while true:
		if ticked and j["ph"] in ["probe","fast","forecast"] and Time.get_ticks_usec() >= deadline_us:
			return {}
		match j["ph"]:
			"main":
				if c["bankrupt"] == 1:
					return _done({"ok":false,"errors":["bankrupt world cannot advance"],"t":c["t"]})
				var r := Tick.step(cat,eco,c)
				ticked = true
				r["auto_repairs"] = []
				r["first_aid"] = 0
				r["aid_grant_uC"] = 0
				r["aid_device"] = 0
				r["bankrupt"] = 0
				r["recovery_reason"] = ""
				if not r["ok"]: return _done(r)
				r["auto_repairs"] = automatic(cat,c)
				j["r"] = r
				j["ph"] = "collect"
			"collect":
				_collect(j)
			"fast":
				var ctx = j["probe_ctx"]
				if not j["probe_started"]:
					ctx.begin_candidate(j["ds"][j["i"]]["id"])
					probe_candidates += 1
					j["probe_started"] = true
				var counts := [ctx.baseline_ticks,ctx.tail_ticks,ctx.classes,ctx.class_hits]
				var answer: Dictionary = ctx.advance()
				j["work"] += 1
				baseline_ticks += ctx.baseline_ticks-counts[0]
				fast_probes += ctx.tail_ticks-counts[1]
				classes += ctx.classes-counts[2]
				class_hits += ctx.class_hits-counts[3]
				ticked = true
				if answer.is_empty(): continue
				if answer.get("fallback",false):
					fallback_probes += 1
					j["ph"] = "probe"
				else:
					probe_log.append(answer.duplicate(true))
					_probe_finish(j,answer["eligible"])
			"probe":
				# repair_probe(): copy and hypothetical repair before tick 1, the verdict after tick 6.
				if j["k"] == 0:
					var pc: Dictionary = c.duplicate(true)
					var nd := World.device(pc,j["ds"][j["i"]]["id"])
					var fee: int = Commands.repair_quote(cat,nd)["fee_C"]
					var have := World.coins_uC(pc)
					pc["coins_uC"] = Dec.fmt(have-fee*Dec.UC_PER_C) if have > fee*Dec.UC_PER_C else "0"
					nd["repair"] = {"kind":"normal","end_t":pc["t"]+5,"paid_C":fee}
					j["pc"] = pc
					j["pd"] = nd
				var pr := Tick.step(cat,eco,j["pc"])
				ticked = true
				candidate_ticks += 1
				if not pr["ok"]: return _fail(j,"aid repair projection: "+str(pr["errors"]))
				automatic(cat,j["pc"])
				j["k"] += 1
				if j["k"] == 6:
					var pd: Dictionary = j["pd"]
					var sale := 0
					for f in pr["fields"]:
						if f["in"]["field"] == pd["field"]: sale = f["out"]["income_uC"]
					j["pc"] = {}
					j["pd"] = {}
					j["k"] = 0
					_probe_finish(j,sale > 0 and pd["heat_mH"] <= 100000)
			"post":
				_post(j)
			"forecast":
				# future_sale()'s loop, one projection tick per pass.
				if j["j"] == 0: j["fc"] = c.duplicate(true)
				var fr := Tick.step(cat,eco,j["fc"])
				ticked = true
				forecast_ticks += 1
				if not fr["ok"]: return _fail(j,"aid future projection: "+str(fr["errors"]))
				automatic(cat,j["fc"])
				var i: int = j["j"]
				if fr["income_uC"] > 0:
					if use_cache:
						if forecast_cache.size()+j["path"].size() > eco.cycle_s: forecast_cache.clear()
						for key in j["path"]: forecast_cache[key] = true
					_decide(j,true)
				else:
					if use_cache and i+1 < eco.cycle_s: j["path"].append(forecast_key(j["fc"]))
					j["j"] = i+1
					if j["j"] == eco.cycle_s: _decide(j,false)
			"aid":
				return _done(_aid(j))
	return {}

func _done(r: Dictionary) -> Dictionary:
	_job = {}
	return r

## assess()'s error return as step() reports it.
func _fail(j: Dictionary, error: String) -> Dictionary:
	var r: Dictionary = j["r"]
	r["ok"] = false
	r["errors"].append(error)
	return _done(r)

func _none(j: Dictionary, reason: String) -> void:
	j["a"] = {"ok":true,"id":0,"reason":reason}
	j["ph"] = "aid"

func _probe_finish(j: Dictionary, eligible: bool) -> void:
	j["probe_started"] = false
	if eligible:
		j["q"] = j["ds"][j["i"]]
		j["ph"] = "post"
	else:
		j["i"] += 1
		j["ph"] = "post" if j["i"] == j["ds"].size() else ("fast" if use_probe_fast else "probe")

## Only the two pure routing inputs consumed by _collect after a successful Tick.
## Match gather/route's network COUNT and customer summation order, including zero-throughput
## stages and zero demand. The synchronous assess() remains the full-routing reference.
## Tick still gathers/routes/checks the complete field before this assessment; this does not
## replace validation or cache any mutable world/device state.
static func _sale_context(eco, rates: Dictionary, fid: String, devs: Array, ph: int) -> Dictionary:
	var net_n := [0, 0, 0, 0]
	var class_sum := [0, 0, 0]
	var kr: Dictionary = rates["kind"]
	for d in devs:
		var k: String = d["kind"]
		match eco.role[k]:
			"network":
				net_n[eco.stage[k]] += 1
			"customer":
				class_sum[eco.klass[k]] += kr[k][d["level"]]["svc"]
	var sale_req := 0
	for c in 3:
		sale_req += mini(class_sum[c], eco.demand_mE[fid][ph][c])
	return {"connected":net_n[0] > 0 and net_n[1] > 0 and net_n[2] > 0 and net_n[3] > 0,
		"sale_req":sale_req}

## assess() up to its probe loop.
func _collect(j: Dictionary) -> void:
	var cat = j["cat"]
	var eco = j["eco"]
	var w: Dictionary = j["c"]
	if j["r"]["income_uC"] > 0:
		_none(j,"selling")
		return
	var ds: Array = []
	var fields := {}
	var rates: Dictionary = eco.rates(w["researched"])
	for d in w["devices"]:
		if cat.kinds[d["kind"]]["role"] != "generator" or d["status"] != "normal_expired" or d["repair"] != null or not d["gen_on"]: continue
		var f := World.field_rec(w,d["field"])
		if not f["enabled"] or f["paused"]: continue
		if not fields.has(f["id"]):
			var devs: Array = w["devices"].filter(func(x):return x["field"] == f["id"])
			fields[f["id"]] = _sale_context(eco,rates,f["id"],devs,eco.phase_index(w["t"]))
		var o: Dictionary = fields[f["id"]]
		if not o["connected"] or o["sale_req"] == 0: continue
		ds.append(d)
	if ds.is_empty():
		_none(j,"no_normal_sale_candidate")
		return
	ds.sort_custom(func(a,b):
		var ca: int = Commands.repair_quote(cat,a)["fee_C"]
		var cb: int = Commands.repair_quote(cat,b)["fee_C"]
		if ca != cb: return ca < cb
		if a["field"] != b["field"]: return a["field"] < b["field"]
		return a["id"] < b["id"])
	if World.coins_uC(w) >= Commands.repair_quote(cat,ds.back())["fee_C"]*Dec.UC_PER_C:
		_none(j,"can_afford")
		return
	j["ds"] = ds
	if use_probe_fast: j["probe_ctx"] = ProbeJob.new(cat,eco,w,use_probe_classes)
	j["ph"] = "fast" if use_probe_fast else "probe"

## assess() after its probe loop, up to future_sale()'s projection.
func _post(j: Dictionary) -> void:
	var cat = j["cat"]
	var eco = j["eco"]
	var w: Dictionary = j["c"]
	if j["q"].is_empty():
		_none(j,"repair_cannot_restore_safe_sale")
		return
	if World.coins_uC(w) >= Commands.repair_quote(cat,j["q"])["fee_C"]*Dec.UC_PER_C:
		_none(j,"can_afford")
		return
	var source := false
	var connected := {}
	for f in w["fields"]:
		var net := [false,false,false,false]
		var customer := false
		for d in w["devices"]:
			if d["field"] != f["id"]: continue
			if eco.role[d["kind"]] == "network": net[eco.stage[d["kind"]]] = true
			if eco.role[d["kind"]] == "customer": customer = true
		connected[f["id"]] = customer and not (false in net)
	for d in w["devices"]:
		var f := World.field_rec(w,d["field"])
		if not f["enabled"] or not connected[f["id"]]: continue
		var role: String = cat.kinds[d["kind"]]["role"]
		if role == "storage" and d["stock_mE"] > 0: source = true
		if role != "generator" or f["paused"] or not d["gen_on"]: continue
		if d["status"] == "ok" or (d["repair"] != null and d["repair"]["kind"] == "normal"): source = true
		if d["status"] == "normal_expired" and f["auto_maint"] and "T2-01" in w["researched"] and World.coins_uC(w) >= Commands.repair_quote(cat,d)["fee_C"]*Dec.UC_PER_C: source = true
	if not source:
		_decide(j,false)
		return
	var path: Array = []
	if use_cache:
		var k0 := forecast_key(w)
		if forecast_cache.has(k0):
			cache_hits += 1
			_decide(j,true)
			return
		path.append(k0)
	j["path"] = path
	if eco.cycle_s <= 0:
		_decide(j,false)
		return
	j["ph"] = "forecast"

## assess()'s last lines, from the future_sale() result.
func _decide(j: Dictionary, sale: bool) -> void:
	j["fc"] = {}
	if sale:
		_none(j,"waiting_for_existing_capacity")
		return
	j["a"] = {"ok":true,"id":j["q"]["id"],"reason":"normal_expiry_no_funds"}
	j["ph"] = "aid"

## step() after assess().
func _aid(j: Dictionary) -> Dictionary:
	var cat = j["cat"]
	var c: Dictionary = j["c"]
	var r: Dictionary = j["r"]
	var a: Dictionary = j["a"]
	r["recovery_reason"] = a["reason"]
	if a.get("id",0) != 0:
		if c["first_aid_used"] == 0:
			var d := World.device(c,a["id"])
			var fee: int = Commands.repair_quote(cat,d)["fee_C"]
			var have := World.coins_uC(c)
			if have < 0 and fee*Dec.UC_PER_C > Dec.INT64_MAX + have:
				r["ok"] = false
				r["errors"].append("aid grant %d - (%d) above int64" % [fee*Dec.UC_PER_C,have])
				return r
			r["aid_grant_uC"] = fee*Dec.UC_PER_C-have
			r["aid_device"] = d["id"]
			c["coins_uC"] = "0"
			c["first_aid_used"] = 1
			d["repair"] = {"kind":"normal","end_t":c["t"]+5,"paid_C":fee}
			r["first_aid"] = 1
		else:
			c["bankrupt"] = 1
			r["bankrupt"] = 1
	return r
