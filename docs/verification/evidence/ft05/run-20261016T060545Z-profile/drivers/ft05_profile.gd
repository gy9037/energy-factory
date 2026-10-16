extends SceneTree
## FT05 profiling driver (no product/semantic change): fixed source snapshot, explicit legal
## all-tech data fixtures (not natural progression). Records per-candidate probe timing, forecast
## timing, micro-cost attribution and the regular-tick impact of OperatingStep vs plain Tick.step.
const CatalogS = preload("res://src/formal/content/catalog.gd")
const EconS = preload("res://src/formal/model/econ.gd")
const WorldS = preload("res://src/formal/model/world.gd")
const CoreS = preload("res://src/formal/model/tick.gd")
const StepS = preload("res://src/formal/model/operating_step.gd")
const CodecS = preload("res://src/formal/save/codec.gd")

## Same OperatingStep; only wraps repair_probe/future_sale with timers (super() does the work).
class ProfStep extends "res://src/formal/model/operating_step.gd":
	const PW = preload("res://src/formal/model/world.gd")
	const PC = preload("res://src/formal/model/commands.gd")
	var probes: Array = []
	var forecasts: Array = []
	var sink: Callable
	## Time spent in this wrapper's own bookkeeping/progress saves (inside the timed assess call).
	var overhead_us := 0

	func repair_probe(cat, eco, w: Dictionary, id: int) -> Dictionary:
		var b := Time.get_ticks_usec()
		var r: Dictionary = super.repair_probe(cat, eco, w, id)
		var e := Time.get_ticks_usec()
		var d := PW.device(w, id)
		probes.append({"n": probes.size() + 1, "id": id, "field": d["field"], "kind": d["kind"], "level": d["level"],
			"fee_C": PC.repair_quote(cat, d)["fee_C"], "us": e - b, "eligible": r.get("eligible", false)})
		if probes.size() % 25 == 0:
			print("PROBE n=%d last_us=%d" % [probes.size(), e - b])
			if sink.is_valid(): sink.call()
		overhead_us += Time.get_ticks_usec() - e
		return r

	func future_sale(cat, eco, w: Dictionary) -> Dictionary:
		print("FORECAST start")
		var b := Time.get_ticks_usec()
		var ft: int = forecast_ticks
		var hits: int = cache_hits
		var r: Dictionary = super.future_sale(cat, eco, w)
		var e := Time.get_ticks_usec()
		forecasts.append({"us": e - b, "ticks": forecast_ticks - ft, "hits": cache_hits - hits,
			"sale": r.get("sale", null), "ok": r["ok"]})
		print("FORECAST end ", forecasts.back())
		if sink.is_valid(): sink.call()
		overhead_us += Time.get_ticks_usec() - e
		return r

var cat
var eco
var out := ""
var scenario := ""
var record := {}
var rows: Array = []

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
		if a.begins_with("--scenario="): scenario = a.substr(11)
	call_deferred("run")

func save() -> void:
	record["samples"] = rows
	var f := FileAccess.open(out, FileAccess.WRITE)
	f.store_string(JSON.stringify(record, "  "))
	f.close()

func add(w: Dictionary, used: Dictionary, fid: String, kind: String, level: int, broken: bool, heat: int) -> int:
	var f: Dictionary = cat.fields[fid]
	for y in f["h"]:
		for x in f["w"]:
			var cells := WorldS.placed_cells(cat, kind, x, y, 0)
			var fits := true
			for c in cells:
				if used.has(c) or WorldS.land(cat, w, fid, c.x, c.y)["state"] != "buildable":
					fits = false
					break
			if not fits: continue
			for c in cells: used[c] = true
			var id: int = w["next_device_id"]
			w["next_device_id"] += 1
			var d := WorldS.new_device(cat, id, kind, fid, x, y, 0)
			d["level"] = level
			if broken:
				d["status"] = "normal_expired"
				d["life_ms"] = 0
				d["expired_t"] = 0
				d["heat_mH"] = heat
			w["devices"].append(d)
			return id
	return 0

func open_field(w: Dictionary, fi: int, prio: String) -> String:
	var fid: String = cat.field_order[fi]
	var fr := WorldS.field_rec(w, fid)
	fr["enabled"] = true
	fr["expansions_bought"] = cat.fields[fid]["expansions"].duplicate()
	fr["priority"] = prio
	return fid

## replica = the 3dc7983 ft05_cost.gd "densefull" fixture rebuilt with the same order and values.
## a = all candidates fail the probe (research absorbs, heat 100000); bmid/blate = one sale field
## (F03/F06) whose candidates pass, no future source (pruned); c = as blate plus a healthy solar in a
## research field (full 1440-tick window, no sale); d = as blate with the healthy solar in the sale
## field (first future sale at the 361st tick, cached suffix).
func build() -> Dictionary:
	var w := WorldS.new_world(cat, 1792100000000)
	w["researched"] = cat.node_order.duplicate()
	w["coins_uC"] = "0"
	w["t"] = 1080
	if scenario.begins_with("regular"):
		w["coins_uC"] = "1000000000"
		w["t"] = 360 if scenario == "regular" else 1080
		for fi in 6:
			var fid := open_field(w, fi, "sale")
			var used := {}
			for kind in ["N1", "N2", "N3", "N4", "U1"]: add(w, used, fid, kind, 2, false, 0)
			if scenario == "regular":
				for i in 4: add(w, used, fid, "G1", 0, false, 0)
				for i in 4: add(w, used, fid, "C1", 0, false, 0)
			else:
				add(w, used, fid, "G2", 0, false, 0)
			while add(w, used, fid, "U1", 2, false, 0) != 0: pass
		return w
	var sale_fi := -1
	match scenario:
		"bmid": sale_fi = 2
		"blate", "c", "d": sale_fi = 5
	for fi in 6:
		var sale := fi == sale_fi
		var fid := open_field(w, fi, "sale" if sale else "research")
		var used := {}
		for kind in ["N1", "N2", "N3", "N4", "U1"]: add(w, used, fid, kind, 2, false, 0)
		for i in 8: add(w, used, fid, "R1", 2, false, 0)
		if fi == 0 and scenario == "replica":
			add(w, used, fid, "G6", 0, true, 0)
			add(w, used, fid, "G2", 0, false, 0)
		if fi == 0 and scenario in ["a", "c"]:
			add(w, used, fid, "G2", 0, false, 0)
		if sale and scenario == "d":
			add(w, used, fid, "G2", 0, false, 0)
		while add(w, used, fid, "G1", 0, true, 0 if sale else 100000) != 0: pass
		while add(w, used, fid, "U1", 2, false, 0) != 0: pass
	return w

func med(a: Array) -> int:
	var s := a.duplicate()
	s.sort()
	return s[s.size() / 2]

## Unit costs on this fixture, for attributing assess time: deep copy, forecast key, save text,
## validation, then six chained core ticks and automatic maintenance passes on a private copy.
func micro(w: Dictionary) -> Dictionary:
	var m := {"dup_us": [], "key_us": [], "payload_us": [], "validate_us": [], "tick_us": [], "auto_us": []}
	for i in 5:
		var b := Time.get_ticks_usec()
		var _c: Dictionary = w.duplicate(true)
		m["dup_us"].append(Time.get_ticks_usec() - b)
		b = Time.get_ticks_usec()
		StepS.forecast_key(w)
		m["key_us"].append(Time.get_ticks_usec() - b)
	for i in 3:
		var b := Time.get_ticks_usec()
		CodecS.payload_text(w)
		m["payload_us"].append(Time.get_ticks_usec() - b)
		b = Time.get_ticks_usec()
		WorldS.validate(cat, w)
		m["validate_us"].append(Time.get_ticks_usec() - b)
	var c: Dictionary = w.duplicate(true)
	for i in 6:
		var b := Time.get_ticks_usec()
		CoreS.step(cat, eco, c)
		m["tick_us"].append(Time.get_ticks_usec() - b)
		b = Time.get_ticks_usec()
		StepS.automatic(cat, c)
		m["auto_us"].append(Time.get_ticks_usec() - b)
	var res := {}
	for k in m:
		res[k] = m[k]
		res[k + "_median"] = med(m[k])
	return res

func sample(w: Dictionary, engine, label_: String) -> bool:
	var before: String = CodecS.payload_text(w)
	var ct: int = engine.candidate_ticks
	var ft: int = engine.forecast_ticks
	var hits: int = engine.cache_hits
	record["in_progress"] = label_
	save()
	print("SAMPLE start ", label_)
	var begin := Time.get_ticks_usec()
	var answer: Dictionary = engine.assess(cat, eco, w, 0)
	var took := Time.get_ticks_usec() - begin
	var after: String = CodecS.payload_text(w)
	var row := {"label": label_, "kind": "assess", "elapsed_us": took, "candidate_ticks": engine.candidate_ticks - ct,
		"actual_q": (engine.candidate_ticks - ct) / 6, "forecast_ticks": engine.forecast_ticks - ft,
		"cache_hits": engine.cache_hits - hits, "cache_entries": engine.forecast_cache.size(),
		"world_unchanged": before == after, "answer": answer}
	rows.append(row)
	record["in_progress"] = ""
	save()
	print("SAMPLE ", row)
	return answer["ok"] and before == after

## One full OperatingStep.step (core tick + automatic + assess) on a chained private copy.
func step_sample(chain: Dictionary, engine, label_: String) -> bool:
	var ct: int = engine.candidate_ticks
	var ft: int = engine.forecast_ticks
	var hits: int = engine.cache_hits
	record["in_progress"] = label_
	save()
	print("STEP start ", label_)
	var begin := Time.get_ticks_usec()
	var r: Dictionary = engine.step(cat, eco, chain)
	var took := Time.get_ticks_usec() - begin
	var row := {"label": label_, "kind": "step", "elapsed_us": took, "t_after": chain["t"], "ok": r["ok"],
		"income_uC": r.get("income_uC", 0), "reason": r.get("recovery_reason", ""), "first_aid": r.get("first_aid", 0),
		"bankrupt": r.get("bankrupt", 0), "candidate_ticks": engine.candidate_ticks - ct,
		"actual_q": (engine.candidate_ticks - ct) / 6, "forecast_ticks": engine.forecast_ticks - ft,
		"cache_hits": engine.cache_hits - hits}
	rows.append(row)
	record["in_progress"] = ""
	save()
	print("STEP ", row)
	return r["ok"]

func assess_plan(w: Dictionary) -> bool:
	var prof := ProfStep.new()
	prof.sink = func():
		record["probe_log"] = prof.probes
		record["forecast_log"] = prof.forecasts
		save()
	var good := sample(w, prof, "cold-profiled")
	prof.sink = Callable() # v2: break prof -> lambda -> prof cycle (v1 leaked it at exit)
	rows[0]["instrumentation_overhead_us"] = prof.overhead_us
	record["probe_log"] = prof.probes
	record["forecast_log"] = prof.forecasts
	var first_ok := -1
	for p in prof.probes:
		if p["eligible"]:
			first_ok = p["n"]
			break
	var us: Array = prof.probes.map(func(p): return p["us"])
	record["probe_summary"] = {"probes": prof.probes.size(), "first_eligible_position": first_ok,
		"probe_us_median": med(us) if not us.is_empty() else 0, "probe_us_max": us.max() if not us.is_empty() else 0,
		"probe_us_sum": us.reduce(func(a, b): return a + b, 0)}
	save()
	if not good: return false
	var plain = StepS.new()
	good = sample(w, plain, "cold-plain-0") and good
	var same: bool = rows[0]["answer"] == rows[1]["answer"]
	if scenario == "d":
		for i in 10:
			good = sample(w, plain, "hot-%d" % i) and good
		var chain: Dictionary = w.duplicate(true)
		for i in 3:
			good = step_sample(chain, plain, "next-tick-%d" % i) and good
	good = sample(w, StepS.new(), "cold-plain-1") and good
	if scenario == "a" or scenario == "replica":
		var chain: Dictionary = w.duplicate(true)
		var eng = StepS.new()
		for i in 2:
			good = step_sample(chain, eng, "stuck-tick-%d" % i) and good
	for r in rows:
		if r["kind"] == "assess" and r["answer"] != rows[0]["answer"]: same = false
	record["decisions_identical_across_assess_samples"] = same
	return good and same

## Regular tick: plain core tick (pre-FT05 path) vs OperatingStep.step on the same input, chained.
func regular_plan(w: Dictionary) -> bool:
	var engine = StepS.new()
	var good := true
	for i in 20:
		var b := Time.get_ticks_usec()
		var c1: Dictionary = w.duplicate(true)
		var dup_us := Time.get_ticks_usec() - b
		var r1 := CoreS.step(cat, eco, c1)
		var old_us := Time.get_ticks_usec() - b
		b = Time.get_ticks_usec()
		var c2: Dictionary = w.duplicate(true)
		var r2: Dictionary = engine.step(cat, eco, c2)
		var new_us := Time.get_ticks_usec() - b
		b = Time.get_ticks_usec()
		var bad := WorldS.validate(cat, c2)
		var val_us := Time.get_ticks_usec() - b
		b = Time.get_ticks_usec()
		var text: String = CodecS.payload_text(c2)
		var pay_us := Time.get_ticks_usec() - b
		var same: bool = CodecS.payload_text(c1) == text
		rows.append({"label": "regular-%d" % i, "kind": "regular", "t": w["t"], "income_uC": r1["income_uC"],
			"session_dup_us": dup_us, "old_dup_plus_tick_us": old_us, "new_dup_plus_operating_step_us": new_us,
			"validate_us": val_us, "payload_text_us": pay_us, "reason": r2.get("recovery_reason", ""),
			"same_world_as_plain_tick": same, "valid": bad.is_empty()})
		good = good and r1["ok"] and r2["ok"] and same and bad.is_empty()
		w = c2
	save()
	var o: Array = rows.map(func(r): return r["old_dup_plus_tick_us"])
	var n: Array = rows.map(func(r): return r["new_dup_plus_operating_step_us"])
	record["regular_summary"] = {"old_median_us": med(o), "old_max_us": o.max(), "new_median_us": med(n), "new_max_us": n.max(),
		"validate_median_us": med(rows.map(func(r): return r["validate_us"])),
		"payload_median_us": med(rows.map(func(r): return r["payload_text_us"]))}
	return good

func run() -> void:
	cat = CatalogS.load_dir()["catalog"]
	eco = EconS.load_dir()["eco"]
	var t0 := Time.get_ticks_usec()
	var w := build()
	var bad := WorldS.validate(cat, w)
	var fields: Array = []
	var candidates := 0
	for fr in w["fields"]:
		if not fr["enabled"]: continue
		var counts := {}
		for d in w["devices"]:
			if d["field"] != fr["id"]: continue
			counts[d["kind"]] = counts.get(d["kind"], 0) + 1
			if d["status"] == "normal_expired": candidates += 1
		fields.append({"id": fr["id"], "priority": fr["priority"], "kinds": counts})
	record = {"scenario": scenario, "engine": Engine.get_version_info(),
		"fixture": "explicit all-tech, paid-land data fixture; not natural progression",
		"validation_errors": bad, "fixture_build_and_validation_us": Time.get_ticks_usec() - t0,
		"world_hash": CodecS.payload_text(w).sha256_text(), "devices": w["devices"].size(), "t": w["t"],
		"enabled_fields": fields.size(), "normal_expired_units": candidates, "fields": fields,
		"measurement_scope": "assess/step/regular core path in-process; no Store I/O, no UI pump", "complete": false}
	save()
	if not bad.is_empty():
		print("FAIL invalid fixture ", bad)
		quit(1)
		return
	record["micro"] = micro(w)
	save()
	print("MICRO ", record["micro"])
	var good := regular_plan(w) if scenario.begins_with("regular") else assess_plan(w)
	record["complete"] = true
	record["all_ok"] = good
	save()
	print("DONE ", scenario, " ok=", good)
	quit(0 if good else 1)
