extends SceneTree
## FT05 B-layer equivalence (evidence driver, not a product test). Lanes:
##   ref         = 3dc7983 operating_step.gd with use_cache=false: the no-cache reference
##                 (deep copy + merge step, keys built but never consulted)
##   new_cache   = working-tree OperatingStep: in-place step, forecast cache consulted at entry only
##   new_nocache = working-tree OperatingStep with use_cache=false (no keys built)
##   ref_cache   = 3dc7983 with its per-tick cache; informational only (small scenario)
## Every lane steps a private deep copy and publishes it only when ok, as Session does. At every step
## the sorted-key report JSON sha and the canonical payload sha must equal the ref lane's; uncached
## lanes must also run the same number of forecast ticks per step.
const Catalog = preload("res://src/formal/content/catalog.gd")
const Econ = preload("res://src/formal/model/econ.gd")
const World = preload("res://src/formal/model/world.gd")
const Commands = preload("res://src/formal/model/commands.gd")
const Step = preload("res://src/formal/model/operating_step.gd")
const Ref = preload("res://tests/formal/ft05_ref_operating_step.gd")
const Dec = preload("res://src/formal/model/dec.gd")
const Codec = preload("res://src/formal/save/codec.gd")
const Store = preload("res://src/formal/save/world_store.gd")
const Session = preload("res://src/formal/session/session.gd")
var cat
var eco
var scratch := ""
var out := ""
var scenario := "small"
var results: Array = []
var cases: Array = []
var info: Array = []
var contract := {}
var timing := {}
var wall := 1792100000000
var mono := 1000000

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--scratch="): scratch = a.substr(10)
		if a.begins_with("--out="): out = a.substr(6)
		if a.begins_with("--scenario="): scenario = a.substr(11)
	call_deferred("run")

func ok(label: String, pass_: bool, detail = "") -> void:
	results.append({"name":label,"ok":pass_,"detail":"" if pass_ else str(detail)})
	if not pass_: print("FAIL ",label," :: ",detail)

func sha(w: Dictionary) -> String: return Codec.payload_text(w).sha256_text()
func asum(a: Array) -> int: return a.reduce(func(s,x):return s+x,0)
func amax(a: Array) -> int: return a.reduce(func(s,x):return maxi(s,x),0)

# ---- fixtures (same constructions as tests/formal/ft05_runner.gd) ----
func place(w: Dictionary, kind: String, fid := "F01") -> int:
	var f: Dictionary = cat.fields[fid]
	for y in f["h"]:
		for x in f["w"]:
			if Commands.placement_reasons(cat,w,fid,kind,x,y,0).is_empty():
				var id: int = w["next_device_id"]
				w["next_device_id"] += 1
				w["devices"].append(World.new_device(cat,id,kind,fid,x,y,0))
				return id
	return 0

func base() -> Dictionary:
	var w := World.new_world(cat,wall)
	for b in [["G1",2,2],["C1",3,3],["N1",4,2],["N2",6,2],["N3",7,2],["N4",4,5],["U1",6,5],["R1",7,5]]:
		w = Commands.build(cat,w,"F01",b[0],b[1],b[2],0)["world"]
	return w

func expired(money := "10000000") -> Dictionary:
	var w := base()
	w["coins_uC"] = money
	w["devices"][0]["status"] = "normal_expired"
	w["devices"][0]["life_ms"] = 0
	w["devices"][0]["expired_t"] = 0
	return w

func night_solar(t: int) -> Dictionary:
	var w := expired()
	w["t"] = t
	ok("night solar G2 placed t="+str(t),place(w,"G2") != 0)
	return w

## F01 expired G1 that a repair would make sell; F02 research field whose healthy G1 is fully absorbed
## by two L2 R1: a future source exists but nothing sells, so the reference runs the full window.
func full_window() -> Dictionary:
	var w := expired()
	w["fields"][1]["enabled"] = true
	w["fields"][1]["priority"] = "research"
	for kind in ["G1","N1","N2","N3","N4","U1","R1","R1"]:
		var id := place(w,kind,"F02")
		ok("full-window F02 placed "+kind,id != 0)
		if kind == "R1" and id != 0: World.device(w,id)["level"] = 2
	return w

func tlimit() -> Dictionary:
	var w := expired()
	w["t"] = Dec.MAX_JSON_INT-3 # main tick ok; the 6-tick repair probe reaches t = 2^53-1
	return w

func rp_overflow() -> Dictionary:
	var w := expired()
	w["rp_uRP"] = str(Dec.INT64_MAX) # no RP in the real tick; the probe's repaired G1 feeds R1
	w["fields"][0]["priority"] = "research"
	return w

# ---- large fixtures (rebuilt from run-20261016T060545Z-profile/drivers/ft05_profile.gd build()) ----
func add(w: Dictionary, used: Dictionary, fid: String, kind: String, level: int, broken: bool, heat: int) -> int:
	var f: Dictionary = cat.fields[fid]
	for y in f["h"]:
		for x in f["w"]:
			var cells := World.placed_cells(cat, kind, x, y, 0)
			var fits := true
			for c in cells:
				if used.has(c) or World.land(cat, w, fid, c.x, c.y)["state"] != "buildable":
					fits = false
					break
			if not fits: continue
			for c in cells: used[c] = true
			var id: int = w["next_device_id"]
			w["next_device_id"] += 1
			var d := World.new_device(cat, id, kind, fid, x, y, 0)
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
	var fr := World.field_rec(w, fid)
	fr["enabled"] = true
	fr["expansions_bought"] = cat.fields[fid]["expansions"].duplicate()
	fr["priority"] = prio
	return fid

## bmid = sale field F03 whose candidates pass, no future source; c = sale field F06 plus a healthy
## solar in research field F01 (full 1440-tick window, no sale); d = healthy solar in sale field F06
## (first future sale at the 361st tick, cached suffix on the next step).
func large(kind: String) -> Dictionary:
	var w := World.new_world(cat, 1792100000000)
	w["researched"] = cat.node_order.duplicate()
	w["coins_uC"] = "0"
	w["t"] = 1080
	var sale_fi := 2 if kind == "bmid" else 5
	for fi in 6:
		var sale := fi == sale_fi
		var fid := open_field(w, fi, "sale" if sale else "research")
		var used := {}
		for k in ["N1", "N2", "N3", "N4", "U1"]: add(w, used, fid, k, 2, false, 0)
		for i in 8: add(w, used, fid, "R1", 2, false, 0)
		if fi == 0 and kind == "c": add(w, used, fid, "G2", 0, false, 0)
		if sale and kind == "d": add(w, used, fid, "G2", 0, false, 0)
		while add(w, used, fid, "G1", 0, true, 0 if sale else 100000) != 0: pass
		while add(w, used, fid, "U1", 2, false, 0) != 0: pass
	return w

# ---- lanes ----
## cmds: step index -> Array of Callable(w) -> Commands result, applied to every lane before that step.
## want: coverage the case must reach in the ref lane (otherwise the comparison proves little).
func drive(name_: String, w0: Dictionary, steps: int, cmds := {}, want := {}) -> void:
	var e_ref = Ref.new()
	e_ref.use_cache = false
	var e_nc = Step.new()
	e_nc.use_cache = false
	var ls: Array = [{"n":"ref","e":e_ref},{"n":"new_cache","e":Step.new()},{"n":"new_nocache","e":e_nc}]
	if not scenario.begins_with("large"): ls.append({"n":"ref_cache","e":Ref.new()})
	for l in ls:
		l["w"] = w0.duplicate(true)
		l["us"] = []
		l["diff"] = []
		l["ft"] = []
	var trace: Array = []
	var cmd_log: Array = []
	var w0_sha := sha(w0)
	for i in steps:
		for f in cmds.get(i,[]):
			for l in ls:
				var cr: Dictionary = f.call(l["w"])
				if cr["ok"]: l["w"] = cr["world"]
				if l["n"] == "ref": cmd_log.append([i,cr["ok"],cr["reasons"]])
		var rs := ""
		var ws := ""
		for l in ls:
			var c: Dictionary = l["w"].duplicate(true)
			var e = l["e"]
			var f0: int = e.forecast_ticks
			var t0 := Time.get_ticks_usec()
			var r: Dictionary = e.step(cat,eco,c)
			l["us"].append(Time.get_ticks_usec()-t0)
			l["ft"].append(e.forecast_ticks-f0)
			if r["ok"]: l["w"] = c
			var a := JSON.stringify(r,"",true).sha256_text()
			var b := sha(l["w"])
			if l["n"] == "ref":
				rs = a
				ws = b
				trace.append([l["w"]["t"],r["ok"],r.get("recovery_reason",""),r.get("first_aid",0),r.get("aid_device",0),
					r.get("auto_repairs",[]),r.get("bankrupt",0),r.get("income_uC",0),r.get("errors",[]).size()])
			elif a != rs or b != ws:
				l["diff"].append([i,a == rs,b == ws])
	var ref: Dictionary = ls[0]
	var row := {"case":name_,"steps":steps,"start_sha":w0_sha,"final_sha":sha(ref["w"]),"commands":cmd_log,
		"trace_cols":["t_after","ok","recovery_reason","first_aid","aid_device","auto_repairs","bankrupt","income_uC","n_errors"],
		"trace":trace,"ref_forecast_ticks_per_step":ref["ft"],"engines":{}}
	for l in ls:
		row["engines"][l["n"]] = {"final_sha":sha(l["w"]),"diff_steps":l["diff"].size(),"first_diffs":l["diff"].slice(0,3),
			"forecast_ticks":asum(l["ft"]),"max_window":amax(l["ft"]),"cache_hits":l["e"].cache_hits,
			"candidate_ticks":l["e"].candidate_ticks,"cache_entries":l["e"].forecast_cache.size()}
		timing[name_+"/"+l["n"]] = {"total_ms":asum(l["us"])/1000.0,"max_step_ms":amax(l["us"])/1000.0,
			"steps_ms":l["us"].map(func(x):return x/1000.0) if steps <= 3 else []}
		if l["n"] == "new_cache" or l["n"] == "new_nocache":
			ok(name_+" "+l["n"]+" == ref every step (report+world, "+str(steps)+")",l["diff"].is_empty(),l["diff"].slice(0,3))
		if l["n"] == "ref_cache":
			info.append({"case":name_,"ref_cache_diff_steps":l["diff"].size(),"first_diffs":l["diff"].slice(0,3)})
	ok(name_+" new_nocache forecast ticks per step == ref",ls[2]["ft"] == ref["ft"],[asum(ls[2]["ft"]),asum(ref["ft"])])
	ok(name_+" new_cache forecast ticks <= ref",asum(ls[1]["ft"]) <= asum(ref["ft"]),[asum(ls[1]["ft"]),asum(ref["ft"])])
	var reasons := {}
	for tr in trace: reasons[tr[2]] = true
	for k in want.get("reasons",[]): ok(name_+" covers reason "+k,reasons.has(k),reasons.keys())
	if want.has("window"): ok(name_+" ref max forecast window "+str(want["window"]),amax(ref["ft"]) == want["window"],amax(ref["ft"]))
	if want.get("hits",false): ok(name_+" new_cache entry hit used",ls[1]["e"].cache_hits > 0,ls[1]["e"].cache_hits)
	if want.get("aid",false): ok(name_+" covers first aid",trace.any(func(x):return x[3] == 1))
	if want.get("bankrupt",false): ok(name_+" covers bankrupt",trace.any(func(x):return x[6] == 1))
	if want.get("auto",false): ok(name_+" covers automatic repair",trace.any(func(x):return not x[5].is_empty()))
	if want.get("fail",false):
		ok(name_+" every step fails",trace.all(func(x):return not x[1] and x[8] > 0),trace.slice(0,2))
		for l in ls: ok(name_+" "+l["n"]+" failed steps publish nothing",sha(l["w"]) == w0_sha)
	cases.append(row)

## In-place contract: the product step advances the caller's dictionary even when it then fails
## (the caller must discard it); the reference leaves it untouched. Session always passes a copy.
func in_place(name_: String, w0: Dictionary) -> void:
	var p: Dictionary = w0.duplicate(true)
	var r: Dictionary = Step.new().step(cat,eco,p)
	var q: Dictionary = w0.duplicate(true)
	var rr: Dictionary = Ref.new().step(cat,eco,q)
	contract[name_] = {"new_ok":r["ok"],"new_errors":r.get("errors",[]),"t_before":w0["t"],"new_t_after":p["t"],
		"new_caller_dict_unchanged":sha(p) == sha(w0),"ref_ok":rr["ok"],"ref_caller_dict_unchanged":sha(q) == sha(w0)}
	ok(name_+" new step fails and leaves caller copy partly advanced",not r["ok"] and p["t"] == w0["t"]+1,contract[name_])
	ok(name_+" ref step fails and leaves caller dict unchanged",not rr["ok"] and sha(q) == sha(w0),contract[name_])
	ok(name_+" same failure report",JSON.stringify(r,"",true) == JSON.stringify(rr,"",true),[r.get("errors"),rr.get("errors")])

func new_session(w: Dictionary, name_: String, gap := 0):
	var dir := scratch.path_join(name_)
	DirAccess.make_dir_recursive_absolute(dir)
	var store = Store.new(cat,dir)
	store.open()
	ok("legal fixture "+name_,World.validate(cat,w).is_empty(),World.validate(cat,w))
	ok("commit fixture "+name_,store.commit(w)["ok"])
	store.close()
	wall = w["wall_consumed_ms"]+gap
	mono = 1000000
	var ns = Session.new()
	ns.wall_clock = func():return wall
	ns.mono_clock = func():return mono
	ns.start(PackedStringArray(["--verification-dir="+dir]))
	while ns.state == "recovering": ns.frame()
	return ns

func game(w: Dictionary) -> Array:
	return [w["t"],w["coins_uC"],w["rp_uRP"],w["devices"],w["fields"],w["first_aid_used"],w["bankrupt"]]

## Session discards a failed candidate: online the copy is dropped, offline _fault clears _batch.
func sessions() -> void:
	for spec in [["tlimit-online",tlimit()],["rpov-online",rp_overflow()]]:
		var s = new_session(spec[1],spec[0])
		var st0: String = s.state
		var before := sha(s.world)
		var seq: int = s.last_saved_seq
		wall += 1000
		mono += 1000000
		s.frame()
		contract[spec[0]] = {"state_before":st0,"state_after":s.state,"message":s.message,"seq_before":seq,"seq_after":s.last_saved_seq}
		ok(spec[0]+" ready before tick",st0 == "ready",st0)
		ok(spec[0]+" halted on failed step",s.state == "halted",s.state)
		ok(spec[0]+" world unpublished",sha(s.world) == before)
		ok(spec[0]+" no save",s.last_saved_seq == seq,[seq,s.last_saved_seq])
		s.shutdown()
	var w := rp_overflow()
	var s = new_session(w,"rpov-offline",61000)
	contract["rpov-offline"] = {"state":s.state,"message":s.message,"batch_empty":s._batch.is_empty(),"t":s.world["t"]}
	ok("rpov-offline halted on failed batch step",s.state == "halted",s.state)
	ok("rpov-offline batch candidate cleared",s._batch.is_empty())
	ok("rpov-offline gameplay state unpublished",game(s.world) == game(w))
	s.shutdown()

func small() -> void:
	drive("aid",expired("10123456"),30,{},{"aid":true,"reasons":["normal_expiry_no_funds","selling"]})
	var w := expired()
	w["first_aid_used"] = 1
	drive("bankrupt",w,4,{},{"bankrupt":true})
	for label_ in ["missing","pause-unit","pause-field","heat","research","funds","repair-wait"]:
		w = expired()
		var want := ["no_normal_sale_candidate"]
		match label_:
			"missing": w["devices"].remove_at(3)
			"pause-unit": w["devices"][0]["gen_on"] = false
			"pause-field": w["fields"][0]["paused"] = true
			"heat": w["devices"][0]["status"] = "heat_broken"
			"research":
				w["fields"][0]["priority"] = "research"
				w["devices"][7]["level"] = 2
				place(w,"R1")
				w["devices"].back()["level"] = 2
				want = ["repair_cannot_restore_safe_sale"]
			"funds":
				w["coins_uC"] = "45000000"
				want = ["can_afford"]
			"repair-wait": w["devices"][0]["repair"] = {"kind":"normal","end_t":5,"paid_C":45}
		drive("exclusion-"+label_,w,8,{},{"reasons":want})
	w = expired()
	w["devices"].remove_at(1)
	w["devices"][0]["heat_mH"] = 100000
	drive("overheat-probe",w,8)
	w = expired("45000000")
	w["researched"].append("T2-01")
	w["fields"][0]["auto_maint"] = true
	place(w,"G1")
	var second: Dictionary = w["devices"].back()
	second["status"] = "normal_expired"
	second["life_ms"] = 0
	second["expired_t"] = 0
	w["devices"][0]["expired_t"] = 1
	w["t"] = 2
	drive("t2-order",w,30,{},{"auto":true})
	w = expired("43800000")
	w["researched"].append("T2-01")
	w["fields"][0]["auto_maint"] = true
	place(w,"G1")
	drive("t2-current-income",w,30,{},{"auto":true})
	w = expired("30000000")
	w["researched"].append("T2-01")
	w["fields"][0]["auto_maint"] = true
	var g := place(w,"G1")
	drive("t2-commands",w,80,{
		3:[func(x):return Commands.field_switch(cat,x,"F01","paused",true)],
		6:[func(x):return Commands.field_switch(cat,x,"F01","paused",false)],
		9:[func(x):return Commands.field_switch(cat,x,"F01","auto_maint",false)],
		12:[func(x):return Commands.field_switch(cat,x,"F01","auto_maint",true)],
		20:[func(x):return Commands.set_gen_on(cat,x,g,false)],
		24:[func(x):return Commands.set_gen_on(cat,x,g,true)],
		40:[func(x):return Commands.repair(cat,x,1,"normal_expired")],
		41:[func(x):return Commands.cancel_repair(cat,x,1)]},{"auto":true})
	w = World.new_world(cat,wall)
	w["coins_uC"] = "1000000000000"
	w["researched"] = cat.node_order.duplicate()
	w["fields"][1]["enabled"] = true
	for fid in ["F01","F02"]:
		for kind in ["G1","N1","N2","N3","N4","U1"]:
			var id := place(w,kind,fid)
			if kind == "G1":
				var d := World.device(w,id)
				d["status"] = "normal_expired"
				d["expired_t"] = 0
				d["life_ms"] = 0
				if fid == "F01": d["level"] = 1
	w["coins_uC"] = "0"
	drive("two-field-fee-order",w,12,{},{"aid":true})
	# Night solar: repeated waits with deterministic suffixes; commands that restore an identical state
	# (off+on in one step) and that change the key (priority) are interleaved.
	w = night_solar(1080)
	var g2: int = w["devices"].back()["id"]
	drive("night-solar-420",w,420,{
		60:[func(x):return Commands.set_gen_on(cat,x,g2,false),func(x):return Commands.set_gen_on(cat,x,g2,true)],
		200:[func(x):return Commands.set_priority(x,"F01","research")],
		210:[func(x):return Commands.set_priority(x,"F01","sale")]},
		{"hits":true,"reasons":["waiting_for_existing_capacity","selling"]})
	for t0 in [700,719,720,721,760,900,1080,1300,1438,1439]:
		drive("solar-sweep-t"+str(t0),night_solar(t0),3)
	drive("full-window",full_window(),12,{},{"window":eco.cycle_s,"aid":true})
	drive("fail-tlimit",tlimit(),3,{},{"fail":true})
	drive("fail-rp-overflow",rp_overflow(),3,{},{"fail":true})
	in_place("fail-tlimit",tlimit())
	in_place("fail-rp-overflow",rp_overflow())
	sessions()

func run() -> void:
	cat = Catalog.load_dir()["catalog"]
	eco = Econ.load_dir()["eco"]
	DirAccess.make_dir_recursive_absolute(scratch)
	match scenario:
		"small": small()
		"large-bmid": drive("large-bmid",large("bmid"),2,{},{"reasons":["normal_expiry_no_funds"]})
		"large-c": drive("large-c",large("c"),1,{},{"window":eco.cycle_s,"aid":true})
		"large-d": drive("large-d",large("d"),2,{},{"hits":true,"reasons":["waiting_for_existing_capacity"]})
		_: ok("known scenario",false,scenario)
	var fails := results.filter(func(r):return not r["ok"]).size()
	var f := FileAccess.open(out,FileAccess.WRITE)
	f.store_string(JSON.stringify({"runner":"ft05_equiv.gd","scenario":scenario,"engine":Engine.get_version_info(),
		"checks":results.size(),"failures":fails,"cases":cases,"ref_cache_info":info,"contract":contract,
		"results":results,"timing":timing},"  "))
	f.close()
	print("FT05-EQUIV scenario=%s checks=%d failures=%d" % [scenario,results.size(),fails])
	quit(0 if fails == 0 else 1)
