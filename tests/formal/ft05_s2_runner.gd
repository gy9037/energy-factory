extends "res://tests/formal/ft05_s1_job_runner.gd"
## S2: unchanged whole-world P(X), synchronous step and independent no-cache/no-prune reference.
const Probe = preload("res://src/formal/model/repair_probe_job.gd")
var member_rows: Array = []

class UnsafeProbe extends "res://src/formal/model/repair_probe_job.gd":
	var omit_heat := false
	func class_key(d: Dictionary) -> String:
		var row: Dictionary = World.device(_entries[d["field"]]["s5"],d["id"])
		var a: Array = [d["field"],d["kind"],d["level"]]
		for col in Tick.GEN_COLS:
			if col != "expired_t" and not (omit_heat and col == "heat_mH"): a.append(row[col])
		return JSON.stringify(a)

class UnsafeDuration extends "res://src/formal/model/repair_probe_job.gd":
	func _prepare() -> void:
		var previous: int = cat.kinds["G1"]["normal_duration_s"]
		cat.kinds["G1"]["normal_duration_s"] = 5
		super._prepare() # deliberately bypass only the duration precondition, no product mutation.
		cat.kinds["G1"]["normal_duration_s"] = previous

func finish_probe(p, id: int) -> Dictionary:
	p.begin_candidate(id)
	var r := {}
	var calls := 0
	while r.is_empty() and calls < 1000:
		r = p.advance()
		calls += 1
	if r.is_empty():
		ok("probe must terminate within baseline plus one tail",false,id)
		return {"fallback":true,"probe_loop_limit":true}
	return r

func tri(label: String, w: Dictionary) -> Dictionary:
	var c: Dictionary = w.duplicate(true)
	var r := Core.step(cat,eco,c)
	if r["ok"]:
		Step.automatic(cat,c)
		members(c,label)
	return super.tri(label,w)

## Called by inherited V05 tri() and V09 trajectories, including cache-on/off.
func cmp(label: String, w: Dictionary, cache_in: Dictionary, cached := true) -> Dictionary:
	var frozen := hash_(w)
	var old = Step.new()
	old.use_cache = cached
	old.forecast_cache = cache_in.duplicate() if cached else {}
	var a: Dictionary = w.duplicate(true)
	var r0: Dictionary = old.step(cat,eco,a)
	var ref = Ref.new()
	var nr: Dictionary = w.duplicate(true)
	var nrep: Dictionary = ref.step(cat,eco,nr)
	var xrep: Dictionary = r0.duplicate(true)
	var yrep: Dictionary = nrep.duplicate(true)
	xrep.erase("recovery_reason")
	yrep.erase("recovery_reason")
	eq(label+" synchronous result == independent no-cache/no-prune world",hash_(a),hash_(nr))
	eq(label+" report except documented early reason == independent reference",xrep,yrep)
	var row := {"case":label,"lanes":{},"world_sha":hash_(a),"reason":r0.get("recovery_reason","")}
	for memo in [false,true]:
		for lane in ["min","normal","max"]:
			var eng = Step.new()
			eng.use_probe_classes = memo
			eng.use_cache = cached
			eng.forecast_cache = cache_in.duplicate() if cached else {}
			var x: Dictionary = w.duplicate(true)
			eng.begin(cat,eco,x)
			var calls := 0
			var r := {}
			var max_us := 0
			var began := Time.get_ticks_usec()
			while r.is_empty():
				var b := Time.get_ticks_usec()
				r = eng.advance(0 if lane == "min" else (b+8000 if lane == "normal" else FAR))
				max_us = maxi(max_us,Time.get_ticks_usec()-b)
				calls += 1
			var tag: String = label+" memo="+str(memo)+" "+lane
			eq(tag+" exact report == original synchronous",r,r0)
			eq(tag+" exact world == original synchronous",hash_(x),hash_(a))
			eq(tag+" positive cache == original synchronous",eng.forecast_cache,old.forecast_cache)
			ok(tag+" original frozen input untouched",hash_(w) == frozen)
			row["lanes"][str(memo)+lane] = {"advance_calls":calls,"candidates":eng.probe_candidates,
				"baseline_ticks":eng.baseline_ticks,"tail_ticks":eng.fast_probes,"classes":eng.classes,"class_hits":eng.class_hits,
				"fallback_probes":eng.fallback_probes,"candidate_ticks":eng.candidate_ticks,"forecast_ticks":eng.forecast_ticks,
				"timing":{"total_us":Time.get_ticks_usec()-began,"max_advance_us":max_us}}
	cases.append(row)
	return {"r":r0,"w":a,"cache":old.forecast_cache}

## ALL normal candidates, including those after the first eligible one, each against original P(X).
func members(w: Dictionary, label: String) -> void:
	var h := hash_(w)
	var memo = Probe.new(cat,eco,w,true)
	var plain = Probe.new(cat,eco,w,false)
	var original = Step.new()
	var ref = Ref.new()
	for d in w["devices"]:
		if eco.role[d["kind"]] != "generator" or d["status"] != "normal_expired" or d["repair"] != null: continue
		var a := finish_probe(memo,d["id"])
		var b := finish_probe(plain,d["id"])
		var p: Dictionary = original.repair_probe(cat,eco,w,d["id"])
		var expected: Dictionary = ref.repair_probe(cat,eco,w,d["id"])
		eq(label+" member "+str(d["id"])+" memo == no memo",a,b)
		if a.get("fallback",false):
			ok(label+" member fallback preserves original error source",not p.is_empty())
		else:
			eq(label+" member "+str(d["id"])+" verdict == P(X)",[a["ok"],a["eligible"]],[p["ok"],p["eligible"]])
			eq(label+" member "+str(d["id"])+" full reconstructed trace == independent reference",a,expected)
		member_rows.append({"case":label,"id":d["id"],"class_key":memo.class_key(d),"fast":a,"original":p})
	ok(label+" no state writes",hash_(w) == h)
	records[label] = {"members":memo.candidates,"classes":memo.classes,"hits":memo.class_hits,
		"baseline_ticks":memo.baseline_ticks,"tail_ticks":memo.tail_ticks}

func fallback(w: Dictionary, id: int, label: String) -> void:
	var p = Probe.new(cat,eco,w,true)
	var r := finish_probe(p,id)
	eq(label+" fast returns fallback",r,{"fallback":true})
	var eng = Step.new()
	var original: Dictionary = eng.repair_probe(cat,eco,w,id)
	records[label] = {"fallback":r,"P(X)":original}

func guards() -> void:
	var w := expired("0")
	cat.kinds["G1"]["normal_duration_s"] = 4
	fallback(w,1,"dur=4")
	cat.kinds["G1"]["normal_duration_s"] = 5
	var near: Dictionary = w.duplicate(true)
	near["t"] = Dec.MAX_JSON_INT-3
	fallback(near,1,"G-t")
	near = w.duplicate(true)
	near["rp_uRP"] = str(Dec.INT64_MAX)
	near["fields"][0]["priority"] = "research"
	fallback(near,1,"G-R")
	for fid in ["F01","F02"]:
		near = v5_fields(false,"0")
		for d in near["devices"]:
			if d["field"] == fid and eco.role[d["kind"]] == "generator":
				d["heat_mH"] = -1
				break
		fallback(near,1,"fault barrier "+fid)
	eq("G-c checked addition permits exact boundary",Probe.can_add(Dec.INT64_MAX-5,5),true)
	eq("G-c checked addition rejects overflow before adding",Probe.can_add(Dec.INT64_MAX-5,6),false)
	eq("G-c checked addition rejects negative gain",Probe.can_add(0,-1),false)
	# Same operator across ticks / discarded job: no class memo survives a new begin().
	var eng = Step.new()
	for heat in [0,100000]:
		near = expired("0")
		World.device(near,1)["heat_mH"] = heat
		var x: Dictionary = near.duplicate(true)
		var n0: int = eng.classes
		eng.begin(cat,eco,x)
		var r := {}
		while r.is_empty(): r = eng.advance(0)
		ok("TB6 new assess computes a fresh class "+str(heat),eng.classes > n0)
		var ref = Step.new()
		var target: Dictionary = near.duplicate(true)
		eq("TB6 exact result "+str(heat),r,ref.step(cat,eco,target))
		eq("TB6 exact world "+str(heat),hash_(x),hash_(target))
	near = expired("0")
	eng.begin(cat,eco,near.duplicate(true))
	eng.advance(0)
	eng.advance(0)
	eng.discard()
	eq("discard drops baseline and memo with job",eng.job_progress(),{})
	class_boundaries()
	duration_counterexample()
	naive_counterexamples()

func duration_counterexample() -> void:
	var w := rich()
	w["coins_uC"] = "0"
	w["fields"][0]["expansions_bought"] = cat.fields["F01"]["expansions"].duplicate()
	w["fields"][0]["auto_maint"] = true
	var x := put_at(w,"G1","F01",2,2)
	var y := put_at(w,"G1","F01",4,2)
	put_at(w,"C1","F01",3,3)
	break_hot(w,x,100000)
	break_hot(w,y,0)
	for k in ["N1","N2","N3","N4","U1"]: place(w,k)
	# Prepaid other-field repairs complete on the FIRST hypothetical tick. Thus W had zero income
	# before this window, but income now funds Y. No illicit starting wallet bypasses real automatic.
	for fi in range(1,6):
		var fid: String = cat.field_order[fi]
		var fr := World.field_rec(w,fid)
		fr["enabled"] = true
		fr["expansions_bought"] = cat.fields[fid]["expansions"].duplicate()
		for i in 2:
			var g := place(w,"G5",fid)
			broke(w,g,0)
			World.device(w,g)["repair"] = {"kind":"normal","end_t":w["t"],"paid_C":360}
		for k in ["N1","N2","N3","N4","U1","U2","U3"]:
			for i in (4 if k.begins_with("N") else 1):
				var id := place(w,k,fid)
				World.device(w,id)["level"] = 2
	ok("K1 coupled fixture valid",World.validate(cat,w).is_empty(),World.validate(cat,w))
	var first: Dictionary = w.duplicate(true)
	var tick := Core.step(cat,eco,first)
	ok("K1 first other-field income funds Y",tick["ok"] and tick["income_uC"] >= 45000000,tick["income_uC"])
	cat.kinds["G1"]["normal_duration_s"] = 4
	for i in 3:
		var unsafe = UnsafeDuration.new(cat,eco,w,false)
		var r := finish_probe(unsafe,x)
		World.device(w,x)["heat_mH"] += 100000-r["heat_mH"]
	var p = Step.new()
	var original: Dictionary = p.repair_probe(cat,eco,w,x)
	var unsafe = UnsafeDuration.new(cat,eco,w,false)
	var bad := finish_probe(unsafe,x)
	eq("K1 dur guard forces original fallback",finish_probe(Probe.new(cat,eco,w,true),x),{"fallback":true})
	ok("K1 omitting duration guard changes verdict",bad["eligible"] != original["eligible"],[bad,original])
	records["K1 duration=4 mutant"] = {"unsafe":bad,"P(X)":original,"first_income_uC":tick["income_uC"]}
	cat.kinds["G1"]["normal_duration_s"] = 5

func naive_local(w: Dictionary, id: int) -> Dictionary:
	var d := World.device(w,id)
	var c := {"t":w["t"],"coins_uC":"0","rp_uRP":"0","researched":w["researched"],
		"fields":[World.field_rec(w,d["field"]).duplicate(true)],"devices":[]}
	for row in w["devices"]:
		if row["field"] == d["field"]: c["devices"].append(row.duplicate(true))
	World.device(c,id)["repair"] = {"kind":"normal","end_t":w["t"]+5,"paid_C":45}
	var r := {}
	for i in 6:
		r = Core.step(cat,eco,c)
		if not r["ok"]: return r
	return r

func naive_counterexamples() -> void:
	var w := v5_fields(false,"0")
	var other: int = v5ids["F02"]
	World.device(w,other)["heat_mH"] = -1
	var p = Step.new()
	ok("K2 omitting global baseline loses other-field fault",naive_local(w,1)["ok"] and not p.repair_probe(cat,eco,w,1)["ok"])
	w = expired("0")
	w["fields"][0]["priority"] = "research"
	w["rp_uRP"] = str(Dec.INT64_MAX)
	ok("K3 omitting global RP guard loses overflow",naive_local(w,1)["ok"] and not p.repair_probe(cat,eco,w,1)["ok"])

func mutated_pair(w: Dictionary, ids: Array, omit_heat: bool, label: String) -> void:
	var safe = Probe.new(cat,eco,w,true)
	var bad = UnsafeProbe.new(cat,eco,w,true)
	bad.omit_heat = omit_heat
	var orig = Step.new()
	var mismatch := 0
	var rows: Array = []
	for id in ids:
		var a := finish_probe(safe,id)
		var b := finish_probe(bad,id)
		var p: Dictionary = orig.repair_probe(cat,eco,w,id)
		ok(label+" safe fast available "+str(id),not a.get("fallback",false))
		eq(label+" safe verdict == original "+str(id),a.get("eligible"),p.get("eligible"))
		if b.get("eligible") != p.get("eligible"): mismatch += 1
		rows.append({"id":id,"safe":a,"unsafe":b,"P(X)":p,"safe_key":safe.class_key(World.device(w,id))})
	ok(label+" removing restriction is detected",mismatch > 0,rows)
	records[label] = rows

func break_hot(w: Dictionary, id: int, heat: int) -> void:
	broke(w,id,0)
	World.device(w,id)["heat_mH"] = heat

func class_boundaries() -> void:
	# K8: same field/kind/level, different S5 heat; omitting heat aliases opposite verdicts.
	var w := expired("0")
	w["devices"] = w["devices"].filter(func(d):return eco.role[d["kind"]] != "cooler")
	var g := place(w,"G1")
	break_hot(w,g,100000)
	World.device(w,1)["heat_mH"] = 0
	mutated_pair(w,[1,g],true,"K8 heat in key")
	# K6(i): calibrate the cooled candidate's initial heat so S5 heat is exactly the uncooled
	# candidate's 100000. This prevents heat alone from accidentally catching a missing contact guard.
	w = expired("0")
	g = place(w,"G1")
	break_hot(w,g,100000)
	for i in 3:
		var probe = Probe.new(cat,eco,w,false)
		finish_probe(probe,1)
		var s5: Dictionary = probe._entries["F01"]["s5"]
		World.device(w,1)["heat_mH"] += 100000-World.device(s5,1)["heat_mH"]
	mutated_pair(w,[1,g],false,"K6 contact excluded")
	# TB4: expired_t affects auto-maintenance ordering but not six-tick physical results.
	w = expired("0")
	w["devices"] = w["devices"].filter(func(d):return eco.role[d["kind"]] != "cooler")
	g = place(w,"G1")
	broke(w,g,0)
	World.device(w,g)["expired_t"] = 1
	w["researched"].append_array(["T2-00","T2-01"])
	w["t"] = 10
	w["fields"][0]["auto_maint"] = true
	var pair = Probe.new(cat,eco,w,true)
	var a := finish_probe(pair,1)
	var b := finish_probe(pair,g)
	eq("TB4 expired_t shares a class",pair.class_hits,1)
	eq("TB4 both members remain equivalent",a["eligible"],b["eligible"])
	members(w,"TB4 automatic ordering")
	# K7: actual 3 mE gas demand; low-ID candidate gets 2 and high-ID candidate 1, across a running G6.
	w = rich()
	w["fields"][0]["expansions_bought"] = cat.fields["F01"]["expansions"].duplicate()
	for k in ["N1","N2","N3","N4","U1"]: place(w,k)
	var x := place(w,"G6")
	place(w,"G6")
	var z := place(w,"G6")
	break_hot(w,x,100000)
	break_hot(w,z,100000)
	w["coins_uC"] = "0"
	var demand: Array = eco.demand_mE["F01"].duplicate()
	for i in eco.demand_mE["F01"].size(): eco.demand_mE["F01"][i] = [3,0,0]
	var rates: Dictionary = eco.rates(w["researched"])["kind"]["G6"][0]
	var rated: int = rates["power"][eco.phase_index(w["t"])]
	var carry: int = World.G6_D-2*rates["heat"]*(World.G6_D/rated)
	World.device(w,x)["carry_heat"] = carry
	World.device(w,z)["carry_heat"] = carry
	mutated_pair(w,[x,z],false,"K7 G6 ID tie excluded")
	eco.demand_mE["F01"] = demand
	mixed_swap()
	cooling_tie_tail()

func no_contact_generator(w: Dictionary) -> int:
	var f: Dictionary = cat.fields["F01"]
	for y in f["h"]:
		for x in f["w"]:
			if not Commands.placement_reasons(cat,w,"F01","G1",x,y,0).is_empty(): continue
			var id: int = w["next_device_id"]
			var row := World.new_device(cat,id,"G1","F01",x,y,0)
			w["devices"].append(row)
			var gs: Array = w["devices"].filter(func(d):return eco.role[d["kind"]] == "generator")
			var cs: Array = w["devices"].filter(func(d):return eco.role[d["kind"]] == "cooler")
			var contact := false
			for adj in Thermal.adjacency(cat,gs,cs):
				if gs.size()-1 in adj: contact = true
			if contact:
				w["devices"].pop_back()
				continue
			w["next_device_id"] += 1
			break_hot(w,id,50000)
			return id
	return 0

func mixed_swap() -> void:
	var w := base()
	w["researched"] = cat.node_order.duplicate()
	w["fields"][0]["expansions_bought"] = cat.fields["F01"]["expansions"].duplicate()
	w["coins_uC"] = "0"
	break_hot(w,1,150000) # cooled third generator; never joins either candidate's class.
	var x := no_contact_generator(w)
	var z := no_contact_generator(w)
	for i in 2:
		var g := place(w,"G6")
		broke(w,g,0)
		World.device(w,g)["repair"] = {"kind":"normal","end_t":w["t"]+5,"paid_C":240}
	var sid := place(w,"S1")
	World.device(w,sid)["stock_mE"] = 12345
	ok("TB2 mixed fixture valid",World.validate(cat,w).is_empty(),World.validate(cat,w))
	var p = Probe.new(cat,eco,w,true)
	var a := finish_probe(p,x)
	var b := finish_probe(p,z)
	eq("TB2 mixed G6/cooler/storage: two candidates share class",p.class_hits,1)
	var v := b.duplicate(true)
	v["id"] = x
	eq("TB2 mixed full trace invariant under candidate identity",a,v)
	var swapped: Dictionary = w.duplicate(true)
	World.device(swapped,x)["id"] = z
	# Find the original high-ID row by position, since lookup(z) is now temporarily ambiguous.
	for row in swapped["devices"]:
		if row["id"] == z and row["x"] == World.device(w,z)["x"] and row["y"] == World.device(w,z)["y"]:
			row["id"] = x
			break
	swapped["devices"].sort_custom(func(d,e):return d["id"] < e["id"])
	ok("TB2 swapped fixture valid",World.validate(cat,swapped).is_empty(),World.validate(cat,swapped))
	members(swapped,"TB2 swapped mixed")

func put_at(w: Dictionary, kind: String, fid: String, x: int, y: int) -> int:
	var id: int = w["next_device_id"]
	w["next_device_id"] += 1
	w["devices"].append(World.new_device(cat,id,kind,fid,x,y,0))
	return id

## Greedy clusters are sufficient here; a failed placement is rolled back before trying another.
func cooling_cluster(w: Dictionary, lo: int, hi: int) -> Array:
	var f: Dictionary = cat.fields["F06"]
	for y in f["h"]:
		for x in range(lo,hi):
			if not Commands.placement_reasons(cat,w,"F06","C3",x,y,0).is_empty(): continue
			var n: int = w["devices"].size()
			var saved: int = w["next_device_id"]
			var cid := put_at(w,"C3","F06",x,y)
			var ids: Array = []
			for gy in f["h"]:
				for gx in range(lo,hi):
					if ids.size() == 3: break
					if not Commands.placement_reasons(cat,w,"F06","G1",gx,gy,0).is_empty(): continue
					var d := World.new_device(cat,w["next_device_id"],"G1","F06",gx,gy,0)
					if Thermal.adjacency(cat,[d],[World.device(w,cid)])[0].is_empty(): continue
					ids.append(put_at(w,"G1","F06",gx,gy))
			if ids.size() == 3: return ids
			w["devices"].resize(n)
			w["next_device_id"] = saved
	return []

## K6(ii) isolates the accepted B1 exclusion at a LEGAL S5 tail snapshot, not a natural trajectory
## or a full six-tick performance fixture. Independent Core.step is the tail oracle.
func cooling_tie_tail() -> void:
	var s5 := World.new_world(cat,wall)
	s5["researched"].append("T4-00")
	s5["coins_uC"] = "0"
	s5["t"] = 10
	var fr := World.field_rec(s5,"F06")
	fr["enabled"] = true
	fr["expansions_bought"] = cat.fields["F06"]["expansions"].duplicate()
	var width: int = cat.fields["F06"]["w"]
	var left := cooling_cluster(s5,0,width/2-2)
	var right := cooling_cluster(s5,width/2+2,width-2)
	ok("K6(ii) two isolated 3-generator cooler clusters placed",left.size() == 3 and right.size() == 3,[left,right])
	if left.size() != 3 or right.size() != 3: return
	for k in ["N1","N2","N3","N4","U1"]: place(s5,k,"F06")
	var rates: Dictionary = eco.rates(s5["researched"])["kind"]
	var cap: int = rates["C3"][0]["cool"]
	var h: int = 100000+(cap+2)/3-rates["G1"][0]["heat"]
	for id in left+right: World.device(s5,id)["heat_mH"] = h
	var ids: Array = [left[0],right[2]]
	for id in ids: break_hot(s5,id,h)
	ok("K6(ii) S5 snapshot validates",World.validate(cat,s5).is_empty(),World.validate(cat,s5))
	var origin: Dictionary = s5.duplicate(true)
	origin["t"] = 5
	var safe = Probe.new(cat,eco,origin,true)
	var bad = UnsafeProbe.new(cat,eco,origin,true)
	for ctx in [safe,bad]:
		ctx._built = true
		ctx._safe = true
		ctx._fields = ["F06"]
		ctx._fi = 1
		ctx._entries = {"F06":{"s5":s5.duplicate(true),"income":[0,0,0,0,0,0],"rp":[0,0,0,0,0,0],
			"error_tick":-1,"contact_ready":false,"contact":{},"rows":{}}}
	var rows: Array = []
	var mutation_seen := false
	for id in ids:
		var v: Dictionary = s5.duplicate(true)
		World.device(v,id)["repair"] = {"kind":"normal","end_t":v["t"],"paid_C":45}
		var r := Core.step(cat,eco,v)
		var expected: bool = r["income_uC"] > 0 and World.device(v,id)["heat_mH"] <= 100000
		var a := finish_probe(safe,id)
		var b := finish_probe(bad,id)
		eq("K6(ii) safe excludes integer cooling ties "+str(id),a.get("eligible"),expected)
		mutation_seen = mutation_seen or b.get("eligible") != expected
		rows.append({"id":id,"tail_heat_mH":World.device(v,id)["heat_mH"],"safe":a,"unsafe":b,"tail_ok":r["ok"]})
	ok("K6(ii) removing contact exclusion changes threshold verdict",mutation_seen,rows)
	eq("K6(ii) exact one-mH boundary",rows.map(func(r):return r["tail_heat_mH"]),[100000,100001])
	records["K6(ii) S5 tail-only"] = rows

func run() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--mode="): mode = a.substr(7)
		elif a.begins_with("--fixture="): fixture = a.substr(10)
	cat = Catalog.load_dir()["catalog"]
	eco = Econ.load_dir()["eco"]
	DirAccess.make_dir_recursive_absolute(scratch)
	match mode:
		"v09":
			v09()
			var w := v9_build_input()
			var main := Core.step(cat,eco,w)
			ok("main tick for member differential",main["ok"])
			Step.automatic(cat,w)
			members(w,"V09 "+fixture)
		"v05":
			records["V05"] = []
			v05_matrix()
			v05_scenarios()
			v05_boundaries()
		"guards": guards()
		_: ok("known S2 mode",false,mode)
	var failures: int = results.filter(func(r):return not r["ok"]).size()
	var f := FileAccess.open(out,FileAccess.WRITE)
	f.store_string(JSON.stringify({"runner":"ft05_s2_runner.gd","mode":mode,"fixture":fixture,"checks":results.size(),
		"failures":failures,"results":results,"cases":cases,"members":member_rows,"records":records},"  "))
	f.close()
	print("S2 ",mode," ",fixture," checks=",results.size()," failures=",failures)
	quit(0 if failures == 0 else 1)
