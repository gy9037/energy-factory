extends SceneTree
## FT05 targeted model/session/UI: explicit legal fixtures, controlled clocks; renderer captures
## are not native mouse/Cmd+Q or natural unlock-route evidence. V01 upgrade/CAS, V02 upgraded-level
## settlement and V04 maintenance/pause/T2 matrices write their observed rows to "records".
const Catalog = preload("res://src/formal/content/catalog.gd")
const Econ = preload("res://src/formal/model/econ.gd")
const World = preload("res://src/formal/model/world.gd")
const Commands = preload("res://src/formal/model/commands.gd")
const Core = preload("res://src/formal/model/tick.gd")
const Step = preload("res://src/formal/model/operating_step.gd")
const Thermal = preload("res://src/formal/model/thermal.gd")
const Dec = preload("res://src/formal/model/dec.gd")
const Codec = preload("res://src/formal/save/codec.gd")
const Store = preload("res://src/formal/save/world_store.gd")
const Session = preload("res://src/formal/session/session.gd")
const ProgressF5 = preload("res://src/formal/model/progress.gd")
const Main = preload("res://src/formal/formal_main.gd")
const Feedback = preload("res://src/formal/ui/operating_feedback.gd")
const Ref = preload("res://tests/formal/ft05_ref_noprune_step.gd")
var cat
var eco
var scratch := ""
var out := ""
var screens := ""
var results: Array = []
var measures := {}
var records := {}
var wall := 1792100000000
var mono := 1000000
var s

class CountedStore extends Store:
	var writes := 0
	func commit(w: Dictionary) -> Dictionary:
		writes += 1
		return super.commit(w)

## V05: start() creates a fresh OperatingStep and runs the first recovery batch synchronously in
## _resume(), so a lane's step object is put in place there, before any tick.
class LaneSession extends Session:
	var lane_op = null
	func _resume(msg: String) -> void:
		operating = lane_op
		super._resume(msg)

## V06/V07: arms store.fault for exactly the arm["at"]-th commit this session makes (C0, batch,
## tick save, command, round), so a fault can land inside a synchronous recovery inside start().
class FaultSession extends Session:
	var arm := {}
	var commits := 0
	func _save(w: Dictionary) -> Dictionary:
		commits += 1
		store.fault = arm["fault"] if commits == arm.get("at",-1) else {}
		var c := super._save(w)
		store.fault = {}
		return c

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--scratch="): scratch = a.substr(10)
		if a.begins_with("--out="): out = a.substr(6)
		if a.begins_with("--screens="): screens = a.substr(10)
	call_deferred("run")

func ok(label: String, pass_: bool, detail = "") -> void:
	results.append({"name":label,"ok":pass_,"detail":str(detail) if not pass_ else ""})
	if not pass_: print("FAIL ",label," :: ",detail)

func eq(label: String, a, b) -> void: ok(label,a == b,[a,b])
func rr(code: String, arg = null) -> Dictionary: return {"code":code,"arg":arg}
func gate(sec: String, label: String, got: Array, want: Array) -> void:
	eq(label,got,want)
	records[sec].append({"case":label,"reasons":got})
func hash_(w: Dictionary) -> String:
	return (Codec.payload_text(w) if w.has("devices") else JSON.stringify(w,"",true)).sha256_text()

func rich() -> Dictionary:
	var w := World.new_world(cat,wall)
	w["coins_uC"] = "1000000000000"
	w["researched"] = cat.node_order.duplicate()
	return w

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
	for b in [["G1",2,2],["C1",3,2],["N1",4,2],["N2",6,2],["N3",7,2],["N4",4,5],["U1",6,5],["R1",7,5]]:
		w = Commands.build(cat,w,"F01",b[0],b[1],b[2],0)["world"]
	return w

func expired(money := "10000000") -> Dictionary:
	var w := base()
	w["coins_uC"] = money
	w["devices"][0]["status"] = "normal_expired"
	w["devices"][0]["life_ms"] = 0
	w["devices"][0]["expired_t"] = 0
	return w

func new_session(w: Dictionary, name_: String, gap := 0, op = null, arm := {}):
	var dir := scratch.path_join(name_)
	DirAccess.make_dir_recursive_absolute(dir)
	var store = CountedStore.new(cat,dir)
	store.open()
	ok("legal fixture "+name_,World.validate(cat,w).is_empty(),World.validate(cat,w))
	ok("commit fixture "+name_,store.commit(w)["ok"])
	store.close()
	wall = w["wall_consumed_ms"]+gap
	mono = 1000000
	var ns = Session.new() if op == null else LaneSession.new()
	if op != null: ns.lane_op = op
	if not arm.is_empty():
		ns = FaultSession.new()
		ns.arm = arm
	ns.wall_clock = func():return wall
	ns.mono_clock = func():return mono
	ns.start(PackedStringArray(["--verification-dir="+dir]))
	while ns.state == "recovering": ns.frame()
	return ns

func reopen(ns):
	ns.shutdown()
	return open_dir(ns.root)

## Process end without the exit save (FT04 crash()): lock released, unsaved memory lost.
func crash_reopen(ns):
	ns.store.close()
	return open_dir(ns.root)

func open_dir(dir: String):
	var loaded = Session.new()
	loaded.wall_clock = func():return wall
	loaded.mono_clock = func():return mono
	loaded.start(PackedStringArray(["--verification-dir="+dir]))
	while loaded.state == "recovering": loaded.frame()
	return loaded

func upgrades() -> void:
	records["V01"] = []
	records["V01_reasons"] = []
	for kind in cat.kind_order:
		var w := rich()
		var id := place(w,kind)
		var neighbor := place(w,kind)
		ok(kind+" two placements",id > 0 and neighbor > 0)
		var d := World.device(w,id)
		if cat.kinds[kind]["role"] == "generator":
			d["heat_mH"] = 73000
			d["life_ms"] -= 123000
			if kind == "G6":
				d["carry_heat"] = 12345
				d["carry_life"] = 67890
		if cat.kinds[kind]["role"] == "storage": d["stock_mE"] = 123000
		eq(kind+" no skip L0 to L2",Commands.upgrade(cat,w,id,1)["reasons"],[rr("LEVEL_CHANGED",id)])
		for lv in 2:
			var before: Dictionary = d.duplicate(true)
			var other := hash_(World.device(w,neighbor))
			var money := World.coins_uC(w)
			var rev: int = w["fields"][0]["field_rev"]
			var r := Commands.upgrade(cat,w,id,lv)
			ok(kind+" upgrade"+str(lv),r["ok"],r["reasons"])
			w = r["world"]
			d = World.device(w,id)
			var fee: int = cat.kinds[kind]["upgrade_C"][lv]
			eq(kind+" price"+str(lv),money-World.coins_uC(w),fee*Dec.UC_PER_C)
			eq(kind+" only level changes"+str(lv),d.merged({"level":lv},true),before)
			eq(kind+" neighbor unchanged"+str(lv),hash_(World.device(w,neighbor)),other)
			eq(kind+" field revision"+str(lv),w["fields"][0]["field_rev"],rev+1)
			var saved := hash_(w)
			var again := Commands.upgrade(cat,w,id,lv)
			eq(kind+" same-level second confirm rejected"+str(lv),[again["ok"],again["reasons"]],[false,[rr("LEVEL_CHANGED",id)]])
			eq(kind+" second confirm no charge"+str(lv),hash_(w),saved)
			ok(kind+" legal upgraded world"+str(lv),World.validate(cat,w).is_empty(),World.validate(cat,w))
			records["V01"].append({"kind":kind,"from":lv,"to":d["level"],"fee_C":fee,
				"coins_before_uC":money,"coins_after_uC":World.coins_uC(w),
				"field_rev_before":rev,"field_rev_after":w["fields"][0]["field_rev"],
				"device_before":before,"device_after":d.duplicate(true),
				"neighbor_unchanged":hash_(World.device(w,neighbor)) == other,"second_confirm":again["reasons"]})
		eq(kind+" level cap",Commands.upgrade(cat,w,id,2)["reasons"],[rr("MAX_LEVEL")])
		eq(kind+" stale L1 confirm at L2",Commands.upgrade(cat,w,id,1)["reasons"],[rr("LEVEL_CHANGED",id)])
		var fresh := place(w,kind)
		eq(kind+" new unit L0",World.device(w,fresh)["level"],0)
	var w := base()
	# Cross-field same-kind isolation, explicit enabled F02 fixture (not a natural activation).
	w["coins_uC"] = "1000000000000"
	w["researched"] = cat.node_order.duplicate()
	w["fields"][1]["enabled"] = true
	var foreign := place(w,"G1","F02")
	var foreign_before := hash_(World.device(w,foreign))
	w = Commands.upgrade(cat,w,1,0)["world"]
	eq("cross-field same kind unchanged",hash_(World.device(w,foreign)),foreign_before)
	var rmove := Commands.move(cat,w,1,2,2,0,2,9,1)
	ok("upgraded move legal",rmove["ok"])
	eq("upgraded move keeps level",World.device(rmove["world"],1)["level"],1)
	w = base()
	gate("V01_reasons","L1 tech gate",Commands.upgrade(cat,w,1,0)["reasons"],[rr("TECH_MISSING","T1-01")])
	w["researched"].append("T1-01")
	w = Commands.upgrade(cat,w,1,0)["world"]
	gate("V01_reasons","L2 tech gate",Commands.upgrade(cat,w,1,1)["reasons"],[rr("TECH_MISSING","T4-01")])
	var n1_fee: int = cat.kinds["N1"]["upgrade_C"][0]
	w["coins_uC"] = "0"
	gate("V01_reasons","money gate",Commands.upgrade(cat,w,3,0)["reasons"],[rr("COINS_SHORT",n1_fee)])
	w["coins_uC"] = Dec.fmt(n1_fee*Dec.UC_PER_C-1)
	gate("V01_reasons","money gate 1 uC short rounds up to 1 C",Commands.upgrade(cat,w,3,0)["reasons"],[rr("COINS_SHORT",1)])
	w["coins_uC"] = Dec.fmt(n1_fee*Dec.UC_PER_C)
	var exact := Commands.upgrade(cat,w,3,0)
	eq("exact fee accepted to zero",[exact["ok"],exact["world"]["coins_uC"]],[true,"0"])
	gate("V01_reasons","unknown device",Commands.upgrade(cat,w,999,0)["reasons"],[rr("NOT_FOUND",999)])
	w = expired("1000000000")
	w["researched"].append("T1-01")
	gate("V01_reasons","damaged gen upgrade rejected",Commands.upgrade(cat,w,1,0)["reasons"],[rr("REPAIR_BEFORE_UPGRADE")])
	w = Commands.repair(cat,w,1,"normal_expired")["world"]
	gate("V01_reasons","repairing gen upgrade rejected",Commands.upgrade(cat,w,1,0)["reasons"],[rr("REPAIR_BEFORE_UPGRADE")])
	for i in 6: Core.step(cat,eco,w)
	eq("repair finished before upgrade",[w["devices"][0]["status"],w["devices"][0]["repair"]],["ok",null])
	ok("repaired gen upgrade allowed",Commands.upgrade(cat,w,1,0)["ok"])
	w = expired("0")
	w["devices"][0]["status"] = "heat_broken"
	gate("V01_reasons","all upgrade reasons listed",Commands.upgrade(cat,w,1,0)["reasons"],
		[rr("TECH_MISSING","T1-01"),rr("REPAIR_BEFORE_UPGRADE"),rr("COINS_SHORT",cat.kinds["G1"]["upgrade_C"][0])])
	gate("V01_reasons","non-generator has no repair gate",Commands.upgrade(cat,w,2,0)["reasons"],
		[rr("TECH_MISSING","T1-01"),rr("COINS_SHORT",cat.kinds["C1"]["upgrade_C"][0])])
	w = base()
	w["researched"].append("T1-01")
	w = Commands.upgrade(cat,w,1,0)["world"]
	var r := Core.step(cat,eco,w)
	eq("upgraded G1 output",r["fields"][0]["out"]["p0"],31200)
	eq("upgraded G1 heat",r["fields"][0]["heat"]["add_mH"][0],1250)

func recovery() -> void:
	var engine = Step.new()
	var w := expired("10123456")
	var r := engine.step(cat,eco,w)
	ok("aid step legal",r["ok"],r)
	eq("exact aid balance",w["coins_uC"],"0")
	eq("exact fractional missing amount",r["aid_grant_uC"],34876544)
	eq("aid once",[w["first_aid_used"],r["first_aid"]],[1,1])
	eq("aid paid fee and timer",w["devices"][0]["repair"],{"kind":"normal","end_t":6,"paid_C":45})
	for i in 5:
		r = engine.step(cat,eco,w)
		eq("repair no premature income "+str(i),r["income_uC"],0)
	r = engine.step(cat,eco,w)
	eq("first restored income",r["income_uC"],1200000)
	eq("restored life",w["devices"][0]["life_ms"],599000)
	w = expired()
	w["first_aid_used"] = 1
	r = engine.step(cat,eco,w)
	eq("second condition bankrupt",[w["bankrupt"],r["bankrupt"]],[1,1])
	var stopped := hash_(w)
	ok("bankrupt pure step refuses",not engine.step(cat,eco,w)["ok"])
	eq("bankrupt pure world frozen",hash_(w),stopped)
	for label_ in ["missing","pause-unit","pause-field","heat","research","funds","repair-wait"]:
		w = expired()
		match label_:
			"missing": w["devices"].remove_at(3)
			"pause-unit": w["devices"][0]["gen_on"] = false
			"pause-field": w["fields"][0]["paused"] = true
			"heat": w["devices"][0]["status"] = "heat_broken"
			"research":
				w["fields"][0]["priority"] = "research"
				w["devices"][7]["level"] = 2
				place(w,"R1") # >24E research load, no sale after repairing one G1
				w["devices"].back()["level"] = 2
			"funds": w["coins_uC"] = "45000000"
			"repair-wait":
				w["devices"][0]["repair"] = {"kind":"normal","end_t":5,"paid_C":45}
		r = engine.step(cat,eco,w)
		eq("aid exclusion "+label_,[w["first_aid_used"],w["bankrupt"]],[0,0])
	w = expired()
	w["devices"].remove_at(1)
	w["devices"][0]["heat_mH"] = 100000
	r = engine.step(cat,eco,w)
	eq("repair would still overheat excluded",w["first_aid_used"],0)
	w = expired("45000000")
	w["researched"].append("T2-01")
	w["fields"][0]["auto_maint"] = true
	place(w,"G1")
	var second: Dictionary = w["devices"].back()
	second["status"] = "normal_expired"
	second["life_ms"] = 0
	second["expired_t"] = 0
	w["devices"][0]["expired_t"] = 1 # sorting takes earlier expired even higher id
	w["t"] = 2
	r = engine.step(cat,eco,w)
	eq("automatic stable expiry order",r["auto_repairs"],[second["id"]])
	eq("automatic no overdraft",w["coins_uC"],"0")
	eq("other expired unit waits",w["devices"][0]["repair"],null)
	w = expired("43800000")
	w["researched"].append("T2-01")
	w["fields"][0]["auto_maint"] = true
	place(w,"G1")
	r = engine.step(cat,eco,w)
	eq("auto uses current tick income",r["auto_repairs"],[1])
	eq("income then fee",w["coins_uC"],"0")
	for mode in ["off","hot","paused-unit","paused-field","cancelled"]:
		w = expired("100000000")
		w["researched"].append("T2-01")
		w["fields"][0]["auto_maint"] = mode != "off"
		if mode == "hot": w["devices"][0]["status"] = "heat_broken"
		if mode == "paused-unit": w["devices"][0]["gen_on"] = false
		if mode == "paused-field": w["fields"][0]["paused"] = true
		if mode == "cancelled":
			w = Commands.repair(cat,w,1,"normal_expired")["world"]
			w = Commands.cancel_repair(cat,w,1)["world"]
		r = engine.step(cat,eco,w)
		eq("automatic excludes "+mode,r["auto_repairs"],[])
	w = rich()
	w["fields"][1]["enabled"] = true
	var foreign := 0
	for fid in ["F01","F02"]:
		for kind in ["G1","N1","N2","N3","N4","U1"]:
			var id := place(w,kind,fid)
			if kind == "G1":
				var d := World.device(w,id)
				d["status"] = "normal_expired"
				d["expired_t"] = 0
				d["life_ms"] = 0
				if fid == "F01": d["level"] = 1
				else: foreign = id
	w["coins_uC"] = "0"
	var choice := engine.assess(cat,eco,w,0)
	eq("aid chooses lowest level-adjusted fee across fields",choice["id"],foreign)
	w = base()
	ok("auto tech required",not Commands.field_switch(cat,w,"F01","auto_maint",true)["ok"])
	w["researched"].append("T2-01")
	w = Commands.field_switch(cat,w,"F01","auto_maint",true)["world"]
	ok("auto on stored",w["fields"][0]["auto_maint"])
	ok("auto repeat rejected",not Commands.field_switch(cat,w,"F01","auto_maint",true)["ok"])
	# Same-rule projections: real state hash and a live counted store remain untouched.
	w = expired()
	var dir := scratch.path_join("projection-io")
	DirAccess.make_dir_recursive_absolute(dir)
	var spy = CountedStore.new(cat,dir)
	spy.open()
	spy.commit(w)
	var before := hash_(w)
	var writes: int = spy.writes
	var seq: int = spy.seq_hw
	engine.assess(cat,eco,w,0)
	eq("dryrun canonical state unchanged",hash_(w),before)
	eq("dryrun store writes zero",spy.writes-writes,0)
	eq("dryrun store seq unchanged",spy.seq_hw,seq)
	spy.close()
	# Night solar: wait safely for next daylight rather than granting a repair.
	w = expired()
	w["t"] = 1080 # midnight, 360 ticks until 06:00
	place(w,"G2")
	var before_ticks: int = engine.forecast_ticks
	var began := Time.get_ticks_usec()
	var a := engine.assess(cat,eco,w,0)
	measures["night_solar_first_us"] = Time.get_ticks_usec()-began
	measures["night_solar_forecast_ticks"] = engine.forecast_ticks-before_ticks
	eq("night solar no aid",a["id"],0)
	eq("night solar reason",a["reason"],"waiting_for_existing_capacity")
	Core.step(cat,eco,w)
	var hits: int = engine.cache_hits
	a = engine.assess(cat,eco,w,0)
	ok("deterministic suffix cache hit",engine.cache_hits > hits)
	var uncached = Step.new()
	uncached.use_cache = false
	eq("cached vs uncached decision",a,uncached.assess(cat,eco,w,0))
	w["devices"].back()["heat_mH"] = 150000
	w["devices"].back()["life_ms"] = 1000
	a = engine.assess(cat,eco,w,0)
	eq("solar dies before daylight not excluded",a["id"],1)
	# Full day of solar durability and future sale is evaluated, never from kind alone.
	measures["projection_cache_entries"] = engine.forecast_cache.size()

## V02 fixture: base F01 chain with every node researched (explicit data, not a natural route);
## expectations always come from eco.rates(researched) at the device's new level.
func v02w() -> Dictionary:
	var w := base()
	w["coins_uC"] = "1000000000000"
	w["researched"] = cat.node_order.duplicate()
	return w

func lift(w: Dictionary, id: int, to: int) -> Dictionary:
	for lv in range(World.device(w,id)["level"],to):
		var u := Commands.upgrade(cat,w,id,lv)
		ok("fixture upgrade %d L%d" % [id,lv+1],u["ok"],u["reasons"])
		w = u["world"]
	return w

## L0, then each level through Commands.upgrade (the entry Session.submit uses), one real Tick on a
## copy per level; advance=true keeps the ticked world so G6 remainders carry over the level change.
func ladder(label: String, w: Dictionary, id: int, probe: Callable, advance := false) -> Dictionary:
	var rows: Array = []
	for lv in 3:
		if lv > 0:
			var keep: Dictionary = World.device(w,id).duplicate(true)
			var u := Commands.upgrade(cat,w,id,lv-1)
			ok(label+" upgrade entry L"+str(lv),u["ok"],u["reasons"])
			w = u["world"]
			eq(label+" upgrade keeps state L"+str(lv),World.device(w,id).merged({"level":keep["level"]},true),keep)
		ok(label+" legal L"+str(lv),World.validate(cat,w).is_empty(),World.validate(cat,w))
		var rate: Dictionary = eco.rates(w["researched"])["kind"][World.device(w,id)["kind"]][lv]
		var c: Dictionary = w.duplicate(true)
		var r := Core.step(cat,eco,c)
		ok(label+" tick L"+str(lv),r["ok"],r["errors"])
		var p: Dictionary = probe.call(w,c,r["fields"][0],rate)
		eq(label+" L"+str(lv),p["got"],p["want"])
		rows.append({"level":lv,"t":r["t"],"rate":str(rate),"got":p["got"],"want":p["want"]})
		if advance: w = c
	records["V02"].append({"case":label,"device":id,"rows":rows})
	return w

func effects() -> void:
	records["V02"] = []
	var w := v02w()
	var ph: int = eco.phase_index(w["t"])
	var kr: Dictionary = eco.rates(w["researched"])["kind"]
	# G1: rated output, heat and wear of the running unit; all of it is sold (below sale request).
	var gen := func(w0: Dictionary, c: Dictionary, f: Dictionary, rate: Dictionary) -> Dictionary:
		var th: Dictionary = f["heat"]
		var i: int = th["ids"].find(1)
		return {"got":[f["out"]["gen_out"][0],th["add_mH"][i],th["wear_ms"][i],f["out"]["sold"]],
			"want":[rate["power"][ph],rate["heat"],Thermal.WEAR_MS,mini(rate["power"][ph],f["out"]["sale_req"])]}
	ladder("V02 G1 output/heat/sold",w,1,gen)
	# C1: hot neighbour (51 H demand) so the cooler's own capacity is what is removed.
	w = v02w()
	World.device(w,1)["heat_mH"] = 50000
	var g1_heat: int = kr["G1"][0]["heat"]
	var cool := func(w0: Dictionary, c: Dictionary, f: Dictionary, rate: Dictionary) -> Dictionary:
		var th: Dictionary = f["heat"]
		var i: int = th["ids"].find(1)
		return {"got":[th["c_cap"][0],th["c_used"][0],th["cooled_mH"][i],World.device(c,1)["heat_mH"]],
			"want":[rate["cool"],rate["cool"],rate["cool"],50000+g1_heat-rate["cool"]]}
	ladder("V02 C1 cooling",w,2,cool)
	# S1 charge: no customer/research load, surplus above the charge rate; stock is never refilled.
	w = v02w()
	w["devices"] = w["devices"].filter(func(d): return not (d["kind"] in ["U1","R1"]))
	var s_a := place(w,"S1")
	World.device(w,s_a)["stock_mE"] = 123000
	var chg := func(w0: Dictionary, c: Dictionary, f: Dictionary, rate: Dictionary) -> Dictionary:
		return {"got":[World.device(w0,s_a)["stock_mE"],f["out"]["s_ch"][0],World.device(c,s_a)["stock_mE"],f["in"]["s_cap"][0]],
			"want":[123000,rate["chg"],123000+rate["chg"],rate["cap"]]}
	ladder("V02 S1 charge rate",w,s_a,chg)
	# S1 capacity: full at L0 capacity, so only the larger upgraded capacity admits a charge.
	w = v02w()
	w["devices"] = w["devices"].filter(func(d): return not (d["kind"] in ["U1","R1"]))
	var s_b := place(w,"S1")
	var cap0: int = kr["S1"][0]["cap"]
	World.device(w,s_b)["stock_mE"] = cap0
	var full := func(w0: Dictionary, c: Dictionary, f: Dictionary, rate: Dictionary) -> Dictionary:
		var add: int = mini(rate["cap"]-cap0,rate["chg"])
		return {"got":[World.device(w0,s_b)["stock_mE"],f["out"]["s_ch"][0],World.device(c,s_b)["stock_mE"]],
			"want":[cap0,add,cap0+add]}
	ladder("V02 S1 capacity no refill",w,s_b,full)
	# S1 discharge: generator switched off, the battery alone serves the customer.
	w = v02w()
	World.device(w,1)["gen_on"] = false
	var s_c := place(w,"S1")
	World.device(w,s_c)["stock_mE"] = cap0
	var dis := func(w0: Dictionary, c: Dictionary, f: Dictionary, rate: Dictionary) -> Dictionary:
		var o: Dictionary = f["out"]
		return {"got":[o["p0"],o["s_dis"][0],o["sold"]+o["research"],World.device(c,s_c)["stock_mE"]],
			"want":[0,rate["dis"],rate["dis"],cap0-rate["dis"]]}
	ladder("V02 S1 discharge",w,s_c,dis)
	# U1: three G1 supply; class request = min(service, market demand), then the per-device split.
	var dem: Array = Array(eco.demand_mE["F01"][ph])
	w = v02w()
	place(w,"G1")
	place(w,"G1")
	var u_one := func(w0: Dictionary, c: Dictionary, f: Dictionary, rate: Dictionary) -> Dictionary:
		var o: Dictionary = f["out"]
		var q: int = mini(rate["svc"],dem[0])
		return {"got":[o["class_req"][0],o["class_sold"][0],o["cu_sold"][0]],"want":[q,q,[q]]}
	ladder("V02 U1 service vs market",w,7,u_one)
	w = v02w()
	place(w,"G1")
	place(w,"G1")
	place(w,"U1")
	var svc0: int = kr["U1"][0]["svc"]
	var u_two := func(w0: Dictionary, c: Dictionary, f: Dictionary, rate: Dictionary) -> Dictionary:
		var o: Dictionary = f["out"]
		var q: int = mini(rate["svc"]+svc0,dem[0])
		var mine: int = q*rate["svc"]/(rate["svc"]+svc0)
		return {"got":[o["class_req"][0],o["cu_sold"][0]],"want":[q,[mine,q-mine]]}
	ladder("V02 U1 split by service",w,7,u_two)
	# R1: research priority, energy above the research load; RP = energy x own efficiency.
	w = v02w()
	w["fields"][0]["priority"] = "research"
	var rp := func(w0: Dictionary, c: Dictionary, f: Dictionary, rate: Dictionary) -> Dictionary:
		var o: Dictionary = f["out"]
		var gain: int = Dec.parse(c["rp_uRP"])["v"]-Dec.parse(w0["rp_uRP"])["v"]
		return {"got":[o["r_use"][0],o["r_rp"][0],gain],"want":[rate["load"],rate["load"]*rate["eff"],rate["load"]*rate["eff"]]}
	w = ladder("V02 R1 load/RP",w,8,rp)
	World.device(w,1)["gen_on"] = false
	var c0: Dictionary = w.duplicate(true)
	var rn := Core.step(cat,eco,c0)
	eq("V02 R1 L2 without energy no RP",[rn["fields"][0]["out"]["r_use"],rn["rp_uRP"],c0["rp_uRP"]],[[0],0,w["rp_uRP"]])
	records["V02"].append({"case":"V02 R1 L2 without energy","r_use":rn["fields"][0]["out"]["r_use"],"rp_uRP":rn["rp_uRP"]})
	# N: G5+G1 above every throughput, U3 industrial load above it; N1/N3 at L2 so N2 is the
	# upstream minimum, then N4 alone bounds the delivered load.
	w = v02w()
	place(w,"G5")
	place(w,"U3")
	w = lift(w,3,2)
	w = lift(w,5,2)
	var upn := func(w0: Dictionary, c: Dictionary, f: Dictionary, rate: Dictionary) -> Dictionary:
		var o: Dictionary = f["out"]
		return {"got":[o["c_up"],o["b0"],o["waste_up"],o["p0"] > rate["thr"]],"want":[rate["thr"],rate["thr"],o["p0"]-rate["thr"],true]}
	w = ladder("V02 N2 upstream throughput",w,4,upn)
	var dn := func(w0: Dictionary, c: Dictionary, f: Dictionary, rate: Dictionary) -> Dictionary:
		var o: Dictionary = f["out"]
		return {"got":[o["c_dist"],o["load"],o["a"],o["sold"],o["sale_req"] > rate["thr"]],"want":[rate["thr"],rate["thr"],rate["thr"],rate["thr"],true]}
	ladder("V02 N4 distribution throughput",w,6,dn)
	# G6: partial residual dispatch; each real tick continues from the stored remainders over the
	# fixed D, including the ticks right after each level change.
	w = v02w()
	var g6 := place(w,"G6")
	World.device(w,g6)["carry_heat"] = 12345
	World.device(w,g6)["carry_life"] = 67890
	var gas := func(w0: Dictionary, c: Dictionary, f: Dictionary, rate: Dictionary) -> Dictionary:
		var o: Dictionary = f["out"]
		var th: Dictionary = f["heat"]
		var d0 := World.device(w0,g6)
		var d1 := World.device(c,g6)
		var rated: int = rate["power"][ph]
		var po: int = mini(rated,mini(o["c_up"]-o["b0"],o["load"]-o["b0"]-o["dis"]))
		var k_: int = po*(World.G6_D/rated)
		var nh: int = rate["heat"]*k_+d0["carry_heat"]
		var nl: int = Thermal.WEAR_MS*k_+d0["carry_life"]
		var i: int = th["ids"].find(g6)
		return {"got":[o["gas_out"][0],th["add_mH"][i],th["wear_ms"][i],d1["carry_heat"],d1["carry_life"],po > 0 and po < rated],
			"want":[po,nh/World.G6_D,nl/World.G6_D,nh%World.G6_D,nl%World.G6_D,true]}
	ladder("V02 G6 carry across levels",w,g6,gas,true)
	# Session entry: the upgrade is saved, read back with the old stock, then the online tick charges.
	w = v02w()
	w["devices"] = w["devices"].filter(func(d): return not (d["kind"] in ["U1","R1"]))
	var s_d := place(w,"S1")
	World.device(w,s_d)["stock_mE"] = cap0
	s = new_session(w,"v02-storage")
	var seq0: int = s.store.seq_hw
	ok("V02 session S1 upgrade",s.submit("upgrade",[s_d,0])["ok"])
	eq("V02 session S1 upgrade saved once",s.store.seq_hw-seq0,1)
	s = reopen(s)
	var sd := World.device(s.world,s_d)
	eq("V02 session S1 readback keeps stock",[sd["level"],sd["stock_mE"]],[1,cap0])
	s._online_tick()
	var r1: Dictionary = kr["S1"][1]
	var after: int = World.device(s.world,s_d)["stock_mE"]
	eq("V02 session S1 charges into new capacity",after,cap0+mini(r1["cap"]-cap0,r1["chg"]))
	records["V02"].append({"case":"V02 session S1 upgrade","seq_delta":1,"readback_level":sd["level"],
		"readback_stock_mE":sd["stock_mE"],"stock_after_online_tick_mE":after})
	s.shutdown()

## One generator's observed tick: report values plus the committed row.
func row(w: Dictionary, r: Dictionary, id: int) -> Dictionary:
	var d := World.device(w,id)
	var th: Dictionary = {}
	for f in r["fields"]:
		if f["in"]["field"] == d["field"]: th = f["heat"]
	var i: int = th["ids"].find(id)
	return {"t":r["t"],"out":th["out"][i],"add_mH":th["add_mH"][i],"cooled_mH":th["cooled_mH"][i],"over_ms":th["over_ms"][i],
		"gen_on":d["gen_on"],"status":d["status"],"life_ms":d["life_ms"],"heat_mH":d["heat_mH"],
		"repair":d["repair"],"repaired":r["repaired"].duplicate(true),"income_uC":r["income_uC"]}

## Starts the repair of device 1 at the committed t, applies acts[i] (gen_on / move / cancel /
## pause) before tick i, and ticks to end_t. Each command must change only its own columns.
func repair_run(label: String, w: Dictionary, acts: Dictionary) -> Dictionary:
	var d := World.device(w,1)
	var st: String = d["status"]
	var q := Commands.repair_quote(cat,d)
	var money := World.coins_uC(w)
	var rq := Commands.repair(cat,w,1,st)
	ok(label+" repair start",rq["ok"],rq["reasons"])
	w = rq["world"]
	d = World.device(w,1)
	var end_t: int = w["t"]+q["dur_s"]
	eq(label+" start keeps gen_on/status, pays once",[d["gen_on"],d["status"],d["repair"],money-World.coins_uC(w)],
		[true,st,{"kind":q["kind"],"end_t":end_t,"paid_C":q["fee_C"]},q["fee_C"]*Dec.UC_PER_C])
	var rows: Array = []
	var cmds: Array = []
	for i in q["dur_s"]+1:
		if acts.has(i):
			var a: Array = acts[i]
			var before: Dictionary = World.device(w,1).duplicate(true)
			var rev: int = w["fields"][0]["field_rev"]
			var money0 := World.coins_uC(w)
			var res: Dictionary = {}
			var want: Dictionary = before
			match a[0]:
				"gen_on":
					res = Commands.set_gen_on(cat,w,1,a[1])
					want = before.merged({"gen_on":a[1]},true)
				"move":
					res = Commands.move(cat,w,1,a[1],a[2],a[3],a[4],a[5],a[6])
					want = before.merged({"x":a[4],"y":a[5],"rot":a[6]},true)
				"cancel":
					res = Commands.cancel_repair(cat,w,1)
					want = before.merged({"repair":null,"gen_on":false},true)
				"pause":
					res = Commands.field_switch(cat,w,"F01","paused",a[1])
			ok(label+" "+a[0]+" accepted before tick "+str(i),res["ok"],res["reasons"])
			w = res["world"]
			eq(label+" "+a[0]+" changes only its columns",World.device(w,1),want)
			eq(label+" "+a[0]+" no charge or refund",World.coins_uC(w),money0)
			eq(label+" "+a[0]+" field_rev",w["fields"][0]["field_rev"],rev+(1 if a[0] == "move" else 0))
			cmds.append({"before_tick":i,"cmd":str(a),"device_after":World.device(w,1).duplicate(true)})
		var r := Core.step(cat,eco,w)
		ok(label+" tick "+str(i),r["ok"],r["errors"])
		rows.append(row(w,r,1))
	return {"w":w,"rows":rows,"cmds":cmds,"quote":q,"end_t":end_t,"coins_before_uC":money}

func maintenance() -> void:
	records["V04"] = []
	var full: int = eco.life_ms["G1"]
	var rated: int = eco.rates(["T1-00"])["kind"]["G1"][0]["power"][eco.phase_index(0)]
	# [label, broken status, commands before tick i, gen_on at end, output at end_t, paused]
	var cases := [
		["normal end","normal_expired",{},true,rated],
		["normal toggle once","normal_expired",{2:["gen_on",false]},false,0],
		["normal toggle twice","normal_expired",{2:["gen_on",false],3:["gen_on",true]},true,rated],
		["normal move","normal_expired",{2:["move",2,2,0,3,3,0]},true,rated],
		["normal paused field","normal_expired",{1:["pause",true]},true,0],
		["thermal end","heat_broken",{},false,0],
		["thermal toggle once","heat_broken",{4:["gen_on",false]},false,0],
		["thermal toggle twice","heat_broken",{4:["gen_on",false],6:["gen_on",true]},false,0],
		["thermal move","heat_broken",{3:["move",2,2,0,3,3,0]},false,0],
	]
	# G1-FOOTPRINT-1X1: moves go to (3,3), still orthogonally next to C1 at (3,2), so cooling is comparable.
	for cs in cases:
		var label: String = "V04 "+cs[0]
		var w := expired("1000000000")
		World.device(w,1)["status"] = cs[1]
		World.device(w,1)["heat_mH"] = 120000 if cs[1] == "heat_broken" else 30000
		var res := repair_run(label,w,cs[2])
		var rows: Array = res["rows"]
		var q: Dictionary = res["quote"]
		var last: Dictionary = rows.back()
		var during := rows.slice(0,rows.size()-1)
		ok(label+" no output or finish before end_t",during.all(func(x): return x["out"] == 0 and x["status"] == cs[1] and x["repair"] != null and x["repaired"].is_empty()),during)
		eq(label+" finishes at end_t",[last["t"],last["repaired"],last["status"],last["repair"],last["over_ms"]],
			[res["end_t"],[{"id":1,"kind":q["kind"]}],"ok",null,0])
		eq(label+" gen_on/output at end_t",[last["gen_on"],last["out"]],[cs[3],cs[4]])
		eq(label+" life restored at end_t",last["life_ms"],full-(Thermal.WEAR_MS if cs[4] > 0 else 0))
		ok(label+" cooling continues during repair",rows.all(func(x): return x["cooled_mH"] == 3000),rows)
		var w2: Dictionary = res["w"]
		if cs[4] == 0:
			if w2["fields"][0]["paused"]: w2 = Commands.field_switch(cat,w2,"F01","paused",false)["world"]
			if not w2["devices"][0]["gen_on"]: w2 = Commands.set_gen_on(cat,w2,1,true)["world"]
			var r2 := Core.step(cat,eco,w2)
			eq(label+" switched back on produces next tick",row(w2,r2,1)["out"],rated)
		records["V04"].append({"case":label,"quote":q,"end_t":res["end_t"],"commands":res["cmds"],"ticks":rows})
	for cs in [["normal cancel","normal_expired"],["thermal cancel","heat_broken"]]:
		var label: String = "V04 "+cs[0]
		var w := expired("1000000000")
		World.device(w,1)["status"] = cs[1]
		World.device(w,1)["heat_mH"] = 30000
		var res := repair_run(label,w,{2:["cancel"]})
		var rows: Array = res["rows"]
		ok(label+" never finishes or produces",rows.all(func(x): return x["repaired"].is_empty() and x["out"] == 0 and x["status"] == cs[1] and x["life_ms"] == 0),rows)
		var w2: Dictionary = res["w"]
		var fee: int = res["quote"]["fee_C"]*Dec.UC_PER_C
		eq(label+" fee kept, no refund",World.coins_uC(w2),res["coins_before_uC"]-fee)
		eq(label+" second cancel",Commands.cancel_repair(cat,w2,1)["reasons"],[rr("NOT_REPAIRING",1)])
		var again := Commands.repair(cat,w2,1,cs[1])
		eq(label+" new repair charges again, gen_on stays off",[again["ok"],World.coins_uC(w2)-World.coins_uC(again["world"]),World.device(again["world"],1)["gen_on"]],[true,fee,false])
		records["V04"].append({"case":label,"quote":res["quote"],"commands":res["cmds"],"ticks":rows,
			"coins_before_uC":res["coins_before_uC"],"coins_after_uC":World.coins_uC(w2)})
	var wr := expired("1000000000")
	wr = Commands.repair(cat,wr,1,"normal_expired")["world"]
	var hold := hash_(wr)
	eq("V04 repair twice rejected",Commands.repair(cat,wr,1,"normal_expired")["reasons"],[rr("ALREADY_REPAIRING",1)])
	eq("V04 same switch during repair rejected",Commands.set_gen_on(cat,wr,1,true)["reasons"],[rr("GEN_SAME",true)])
	eq("V04 rejected commands leave world",hash_(wr),hold)
	pausing()
	automatic_cases()
	maintenance_session()

## Field generation pause: generators stop; stock delivery, cooling, residual heat wear and G6
## state rules continue. The switch is not a layout change.
func pausing() -> void:
	var w := base()
	w["researched"].append("T2-00")
	var sid := place(w,"S1")
	var cap0: int = eco.rates(w["researched"])["kind"]["S1"][0]["cap"]
	var dis0: int = eco.rates(w["researched"])["kind"]["S1"][0]["dis"]
	World.device(w,sid)["stock_mE"] = cap0
	var rev: int = w["fields"][0]["field_rev"]
	var devs := hash_({"d":w["devices"]})
	var p := Commands.field_switch(cat,w,"F01","paused",true)
	ok("V04 pause accepted",p["ok"],p["reasons"])
	w = p["world"]
	eq("V04 pause keeps layout and devices",[w["fields"][0]["field_rev"],hash_({"d":w["devices"]})],[rev,devs])
	eq("V04 pause repeat rejected",Commands.field_switch(cat,w,"F01","paused",true)["reasons"],[rr("SWITCH_SAME")])
	var r := Core.step(cat,eco,w)
	var o: Dictionary = r["fields"][0]["out"]
	var price: int = r["fields"][0]["in"]["price_mC"][0]
	eq("V04 paused field: stock still delivered",[o["p0"],o["s_dis"][0],o["sold"],r["income_uC"],World.device(w,sid)["stock_mE"]],
		[0,dis0,dis0,dis0*price,cap0-dis0])
	records["V04"].append({"case":"V04 paused stock delivery","p0":o["p0"],"s_dis":o["s_dis"],"sold":o["sold"],"income_uC":r["income_uC"]})
	# Residual heat under pause: cooled by the neighbour, overheat wear continues to heat_broken.
	w = base()
	World.device(w,1)["heat_mH"] = 150000
	World.device(w,1)["life_ms"] = 10000
	w = Commands.field_switch(cat,w,"F01","paused",true)["world"]
	r = Core.step(cat,eco,w)
	var hot := row(w,r,1)
	eq("V04 paused residual heat cooled and wears",[hot["out"],hot["add_mH"],hot["cooled_mH"],hot["heat_mH"],hot["over_ms"],hot["life_ms"],hot["status"]],
		[0,0,3000,147000,10000,0,"heat_broken"])
	eq("V04 paused residual heat expiry recorded",[r["expired"],World.device(w,1)["expired_t"]],[[{"id":1,"status":"heat_broken"}],0])
	records["V04"].append({"case":"V04 paused residual heat","tick":hot})
	w = base()
	World.device(w,1)["heat_mH"] = 30000
	w = Commands.field_switch(cat,w,"F01","paused",true)["world"]
	r = Core.step(cat,eco,w)
	var warm := row(w,r,1)
	eq("V04 paused below threshold: cooled, no wear",[warm["cooled_mH"],warm["heat_mH"],warm["life_ms"]],[3000,27000,full_life("G1")])
	records["V04"].append({"case":"V04 paused cooling","tick":warm})
	# G6 under pause: no dispatch, remainders untouched, heat still cooled if adjacent.
	w = base()
	w["researched"].append("T5-00")
	w["coins_uC"] = "1000000000"
	var g6 := place(w,"G6")
	World.device(w,g6)["carry_heat"] = 12345
	World.device(w,g6)["carry_life"] = 67890
	World.device(w,g6)["heat_mH"] = 5000
	w = Commands.field_switch(cat,w,"F01","paused",true)["world"]
	r = Core.step(cat,eco,w)
	var gr := row(w,r,g6)
	var gd := World.device(w,g6)
	eq("V04 paused G6 no dispatch, carry kept",[r["fields"][0]["in"]["gas_ids"],gr["out"],gr["add_mH"],gd["carry_heat"],gd["carry_life"],gd["life_ms"]],
		[[],0,0,12345,67890,full_life("G6")])
	records["V04"].append({"case":"V04 paused G6","tick":gr,"carry":[gd["carry_heat"],gd["carry_life"]]})

func full_life(kind: String) -> int:
	return eco.life_ms[kind]

## Marks a G1 row normal_expired at expired_t (life 0, gen_on kept).
func broke(w: Dictionary, id: int, at: int, status := "normal_expired") -> void:
	var d := World.device(w,id)
	d["status"] = status
	d["life_ms"] = 0
	d["expired_t"] = at

## T2 automatic normal maintenance (OperatingStep.automatic after the core tick): switch gate,
## order expired_t → field → id, pays only from money held after this tick, skips what it cannot pay.
func automatic_cases() -> void:
	var w := base()
	var rev: int = w["fields"][0]["field_rev"]
	eq("V04 auto switch needs T2-01",Commands.field_switch(cat,w,"F01","auto_maint",true)["reasons"],[rr("TECH_MISSING","T2-01")])
	w["researched"].append_array(["T2-00","T2-01"])
	var sw := Commands.field_switch(cat,w,"F01","auto_maint",true)
	ok("V04 auto switch on",sw["ok"],sw["reasons"])
	w = sw["world"]
	eq("V04 auto switch keeps layout",w["fields"][0]["field_rev"],rev)
	eq("V04 auto switch repeat rejected",Commands.field_switch(cat,w,"F01","auto_maint",true)["reasons"],[rr("SWITCH_SAME")])
	World.field_rec(w,"F02")["enabled"] = true
	w = Commands.field_switch(cat,w,"F02","auto_maint",true)["world"]
	w["t"] = 10
	# a (F02, t3) has the lowest id; c (F01, t3) still goes first; b before d by id.
	var a := place(w,"G1","F02")
	var b := place(w,"G1")
	var c := place(w,"G1")
	var d := place(w,"G1")
	ok("V04 auto order fixture placed",0 not in [a,b,c,d],[a,b,c,d])
	for p in [[a,3],[b,5],[c,3],[d,5]]: broke(w,p[0],p[1])
	ok("V04 auto order fixture legal",World.validate(cat,w).is_empty(),World.validate(cat,w))
	var q := Commands.repair_quote(cat,World.device(w,a))
	var fee: int = q["fee_C"]*Dec.UC_PER_C
	w["coins_uC"] = Dec.fmt(4*fee-1)
	var started := Step.automatic(cat,w)
	eq("V04 auto order expired_t, field, id; unaffordable skipped",started,[c,a,b])
	eq("V04 auto pays each fee once, skipped one untouched",[World.coins_uC(w),World.device(w,d)["repair"],World.device(w,d)["gen_on"]],[fee-1,null,true])
	eq("V04 auto repair record",World.device(w,c)["repair"],{"kind":"normal","end_t":w["t"]+q["dur_s"],"paid_C":q["fee_C"]})
	eq("V04 auto second pass starts nothing",[Step.automatic(cat,w),World.coins_uC(w)],[[],fee-1])
	records["V04"].append({"case":"V04 auto order","ids":{"a_F02_t3":a,"b_F01_t5":b,"c_F01_t3":c,"d_F01_t5":d},
		"coins_before_uC":4*fee-1,"started":started,"coins_after_uC":World.coins_uC(w)})
	# Not candidates: heat_broken, switched off, already repairing, paused field, auto off, no T2-01.
	w = base()
	w["researched"].append_array(["T2-00","T2-01"])
	w["coins_uC"] = "1000000000"
	World.field_rec(w,"F02")["enabled"] = true
	for fid in ["F01","F02"]: w = Commands.field_switch(cat,w,fid,"auto_maint",true)["world"]
	w = Commands.field_switch(cat,w,"F02","paused",true)["world"]
	var hb := place(w,"G1")
	var off := place(w,"G1")
	var rp := place(w,"G1")
	var pz := place(w,"G1","F02")
	broke(w,1,0)
	broke(w,hb,0,"heat_broken")
	broke(w,off,0)
	broke(w,rp,0)
	broke(w,pz,0)
	w = Commands.set_gen_on(cat,w,off,false)["world"]
	w = Commands.repair(cat,w,rp,"normal_expired")["world"]
	w = Commands.field_switch(cat,w,"F01","auto_maint",false)["world"]
	var money := World.coins_uC(w)
	var hold := hash_(w)
	eq("V04 auto skips heat_broken/off/repairing/paused/auto-off",[Step.automatic(cat,w),hash_(w)],[[],hold])
	var nt: Dictionary = w.duplicate(true)
	nt["researched"].erase("T2-01")
	nt = Commands.field_switch(cat,nt,"F02","paused",false)["world"]
	eq("V04 auto needs T2-01 even with switch on",Step.automatic(cat,nt),[])
	w = Commands.field_switch(cat,w,"F02","paused",false)["world"]
	eq("V04 auto resumes when field unpaused",Step.automatic(cat,w),[pz])
	w = Commands.field_switch(cat,w,"F01","auto_maint",true)["world"]
	eq("V04 auto resumes when switch on",Step.automatic(cat,w),[1])
	eq("V04 auto charged two fees",money-World.coins_uC(w),2*fee)
	records["V04"].append({"case":"V04 auto exclusions","ids":{"heat_broken":hb,"gen_off":off,"repairing":rp,"paused_F02":pz,"auto_off_F01":1}})
	# This tick's income counts: short before the tick, enough after it. One µC less: skipped.
	w = base()
	w["researched"].append_array(["T2-00","T2-01"])
	w = Commands.field_switch(cat,w,"F01","auto_maint",true)["world"]
	var sid := place(w,"S1")
	World.device(w,sid)["stock_mE"] = eco.rates(w["researched"])["kind"]["S1"][0]["cap"]
	broke(w,1,0)
	var probe: Dictionary = w.duplicate(true)
	var inc: int = Core.step(cat,eco,probe)["income_uC"]
	ok("V04 auto income fixture sells, less than one fee",inc > 0 and inc < fee,inc)
	for extra in [0,-1]:
		var wi: Dictionary = w.duplicate(true)
		wi["coins_uC"] = Dec.fmt(fee-inc+extra)
		var r: Dictionary = Step.new().step(cat,eco,wi)
		ok("V04 auto income tick "+str(extra),r["ok"],r["errors"])
		var dv := World.device(wi,1)
		var want: Array = [[1],0,{"kind":"normal","end_t":wi["t"]+q["dur_s"],"paid_C":q["fee_C"]}] if extra == 0 else [[],fee-1,null]
		eq("V04 auto pays from this tick's income "+str(extra),[r["auto_repairs"],World.coins_uC(wi),dv["repair"]],want)
		eq("V04 auto income tick no aid "+str(extra),[r["first_aid"],r["recovery_reason"]],[0,"selling"])
		records["V04"].append({"case":"V04 auto same-tick income "+str(extra),"income_uC":inc,"coins_before_uC":fee-inc+extra,
			"auto_repairs":r["auto_repairs"],"coins_after_uC":World.coins_uC(wi)})
	# Expires this tick and is repaired in the same tick; the repair then finishes normally.
	w = base()
	w["researched"].append_array(["T2-00","T2-01"])
	w["coins_uC"] = "1000000000"
	w = Commands.field_switch(cat,w,"F01","auto_maint",true)["world"]
	World.device(w,1)["life_ms"] = Thermal.WEAR_MS
	var op := Step.new()
	var r0: Dictionary = op.step(cat,eco,w)
	eq("V04 auto same-tick expiry",[r0["expired"],r0["auto_repairs"],World.device(w,1)["expired_t"],World.device(w,1)["repair"]],
		[[{"id":1,"status":"normal_expired"}],[1],r0["t"],{"kind":"normal","end_t":r0["t"]+1+q["dur_s"],"paid_C":q["fee_C"]}])
	# Started after tick k, so end_t = k+1+dur and it finishes in tick end_t (dur+1 more ticks).
	var fin: Array = []
	for i in q["dur_s"]+1:
		var ri: Dictionary = op.step(cat,eco,w)
		fin.append([ri["t"],ri["repaired"],ri["auto_repairs"]])
	eq("V04 auto repair finishes at end_t, not restarted",[fin.back()[1],World.device(w,1)["status"],World.device(w,1)["gen_on"],fin.all(func(x): return x[2].is_empty())],
		[[{"id":1,"kind":"normal"}],"ok",true,true])
	records["V04"].append({"case":"V04 auto same-tick expiry","first":{"t":r0["t"],"expired":r0["expired"],"auto_repairs":r0["auto_repairs"]},"after":fin})

## Session: each accepted maintenance command saves exactly once and reads back after reopen;
## the identical repeat is refused and saves nothing.
func maintenance_session() -> void:
	var w := expired("1000000000")
	w["researched"].append_array(["T2-00","T2-01"])
	s = new_session(w,"maintenance-commands")
	var steps := [
		["paused",["F01",true],"SWITCH_SAME",null],
		["paused",["F01",false],"SWITCH_SAME",null],
		["auto_maint",["F01",true],"SWITCH_SAME",null],
		["gen_on",[1,false],"GEN_SAME",false],
		["repair",[1,"normal_expired"],"ALREADY_REPAIRING",1],
		["cancel_repair",[1],"NOT_REPAIRING",1],
		["gen_on",[1,true],"GEN_SAME",true],
		["auto_maint",["F01",false],"SWITCH_SAME",null],
	]
	for c in steps:
		var label: String = "V04 session "+c[0]+" "+str(c[1])
		var seq0: int = s.store.seq_hw
		var res: Dictionary = s.submit(c[0],c[1])
		ok(label+" accepted",res["ok"],res["reasons"])
		var seq1: int = s.store.seq_hw
		var again: Dictionary = s.submit(c[0],c[1])
		eq(label+" repeat refused, one save",[again["ok"],again["reasons"],seq1-seq0,s.store.seq_hw-seq1],[false,[rr(c[2],c[3])],1,0])
		var held := {"coins_uC":s.world["coins_uC"],"devices":s.world["devices"].duplicate(true),"fields":s.world["fields"].duplicate(true)}
		s = reopen(s)
		eq(label+" readback",{"coins_uC":s.world["coins_uC"],"devices":s.world["devices"],"fields":s.world["fields"]},held)
		records["V04"].append({"case":label,"seq_before":seq0,"seq_after":seq1,"repeat_reasons":again["reasons"],
			"device1":held["devices"][0],"F01":held["fields"][0]})
	eq("V04 session repair fee charged once, cancel keeps it",s.world["coins_uC"],Dec.fmt(1000000000-Commands.repair_quote(cat,World.device(s.world,1))["fee_C"]*Dec.UC_PER_C))
	s.shutdown()

func sessions() -> void:
	var w := base()
	w["researched"].append("T1-01")
	s = new_session(w,"upgrade-failure")
	var before := hash_(s.world)
	s.store.fault = {"write":true}
	ok("upgrade save fails",not s.submit("upgrade",[1,0])["ok"])
	eq("upgrade failure world frozen",hash_(s.world),before)
	eq("upgrade pending level",s.pending["devices"][0]["level"],1)
	s.store.fault = {}
	ok("upgrade retry",s.retry()["ok"])
	eq("retry single fee",[s.world["devices"][0]["level"],s.world["coins_uC"]],[1,"692000000"])
	s = reopen(s)
	eq("upgraded save readback",[s.world["devices"][0]["level"],s.world["coins_uC"]],[1,"692000000"])
	s.shutdown()
	# V01: the same L0 confirmation submitted twice saves once and charges once.
	s = new_session(w,"upgrade-double")
	var seq0: int = s.store.seq_hw
	ok("session first confirm",s.submit("upgrade",[1,0])["ok"])
	var seq1: int = s.store.seq_hw
	var second: Dictionary = s.submit("upgrade",[1,0])
	eq("session second confirm rejected",[second["ok"],second["reasons"]],[false,[rr("LEVEL_CHANGED",1)]])
	eq("session single fee",[s.world["devices"][0]["level"],s.world["coins_uC"]],[1,"692000000"])
	eq("session saves once for two confirms",[seq1-seq0,s.store.seq_hw-seq1],[1,0])
	s = reopen(s)
	eq("session double confirm readback",[s.world["devices"][0]["level"],s.world["coins_uC"]],[1,"692000000"])
	records["V01_session"] = {"seq_before":seq0,"seq_after_first":seq1,"seq_after_second":seq1,
		"second_reasons":second["reasons"],"readback_level":s.world["devices"][0]["level"],"readback_coins_uC":s.world["coins_uC"]}
	s.shutdown()
	s = new_session(expired(),"aid-failure")
	before = hash_(s.world)
	s.store.fault = {"write":true}
	s._online_tick()
	eq("aid event save halts",s.state,"halted")
	eq("aid failure unpublished",hash_(s.world),before)
	s.store.fault = {}
	ok("aid frozen candidate retry",s.retry()["ok"])
	eq("aid once after retry",s.world["first_aid_used"],1)
	s = reopen(s)
	eq("aid/repair readback does not refresh",[s.world["first_aid_used"],s.world["devices"][0]["repair"]["paid_C"]],[1,45])
	s.shutdown()
	w = expired()
	w["first_aid_used"] = 1
	s = new_session(w,"bankrupt-failure")
	before = hash_(s.world)
	s.store.fault = {"readback":true}
	s._online_tick()
	eq("bankrupt save failure halts",s.state,"halted")
	eq("bankrupt failure unpublished",hash_(s.world),before)
	s.store.fault = {}
	ok("bankrupt retry",s.retry()["ok"])
	eq("bankrupt state after retry",s.state,"bankrupt")
	s = reopen(s)
	eq("bankrupt save readback",s.state,"bankrupt")
	var t: int = s.world["t"]
	wall += 3600000
	s.frame()
	eq("bankrupt clock stops",s.world["t"],t)
	s.store.fault = {"write":true}
	ok("bankrupt new round failure",not s.new_round()["ok"])
	wall += 1000
	s.store.fault = {}
	ok("bankrupt new round retry",s.retry()["ok"])
	eq("new round reset aid and level",[s.world["first_aid_used"],s.world["bankrupt"],s.world["devices"].size()],[0,0,0])
	eq("new round retry anchor",s.world["wall_consumed_ms"],wall)
	s.shutdown()
	s = new_session(w,"bankrupt-offline",61000)
	eq("offline bankrupt first tick",[s.state,s.world["t"]],["bankrupt",1])
	eq("offline bankrupt report",[s.world["last_report"]["bankrupt"],s.world["last_report"]["dropped_ticks"]],[1,60])
	ok("offline bankrupt notification",not s.take_recoveries().is_empty())
	s.shutdown()
	s = new_session(expired(),"aid-offline",61000)
	eq("offline aid report",s.world["last_report"]["first_aid"],1)
	eq("offline aid exact net",s.world["coins_uC"],"66000000") # t6..60, 55 production ticks
	var off: Dictionary = s.world.duplicate(true)
	s.shutdown()
	s = new_session(expired(),"aid-online")
	for i in 61:
		wall += 1000
		mono += 1000000
		s.frame()
	for key in ["t","coins_uC","rp_uRP","devices","fields","first_aid_used","bankrupt"]:
		eq("online/offline aid equivalence "+key,s.world[key],off[key])
	s.shutdown()

## ---- V06 (design R3): event commits under write / readback / rename faults ----
const META := ["seq","wall_consumed_ms","catchup","last_report","next_job"]
const V06_FAULTS := [[{"write":true},"写入失败"],[{"readback":true},"读回字节不符"],
	[{"rename":"absent"},"目标不存在"],[{"rename":"other"},"目标内容不同"]]

## Economic state only (META removed), canonical text (FT04 econ()).
func econ(w: Dictionary) -> String:
	var c: Dictionary = w.duplicate(true)
	for k in META: c.erase(k)
	return Codec.payload_text(c)

## n OperatingStep ticks on a copy: no session, store or anchor; stops at bankruptcy.
## FT-06 K4a/K4b: each step also gets its one progress call with that step's report and the world as it
## was before the step, as the Session does.
func mref(w: Dictionary, n: int) -> Dictionary:
	var c: Dictionary = w.duplicate(true)
	var op = Step.new()
	for i in n:
		if c["bankrupt"] == 1: break
		var before: Dictionary = c.duplicate(true)
		var r: Dictionary = op.step(cat,eco,c)
		if not r["ok"]:
			ok("model reference tick",false,r["errors"])
			break
		if before["t"]+1 != c["t"]:
			ok("model reference before is the pre-step world",false,[before["t"],c["t"]])
			break
		if not ProgressF5.advance_candidate(cat,before,c,{"kind":"tick","report":r})["ok"]:
			ok("model reference progress",false,c["t"])
			break
	return c

func idle(ns, secs: int) -> void:
	for i in secs:
		wall += 1000
		mono += 1000000
		ns.frame()

func v06_fixture(ev: String) -> Dictionary:
	var w := base()
	match ev:
		"upgrade":
			w["researched"].append("T1-01")
		"auto_repair":
			w["researched"].append_array(["T2-00","T2-01"])
			w["coins_uC"] = "1000000000"
			w = Commands.field_switch(cat,w,"F01","auto_maint",true)["world"]
			broke(w,1,0)
		"aid":
			w = expired()
		"bankrupt":
			w = expired()
			w["first_aid_used"] = 1
	return w

## The event: the L0 upgrade command, or one online second whose tick is a save point.
func v06_act(ns, ev: String) -> bool:
	if ev == "upgrade": return ns.submit("upgrade",[1,0])["ok"]
	idle(ns,1)
	return ns.state != "halted"

## What the event writes: level, auto repair record, aid + its repair, bankrupt flag.
func v06_mark(w: Dictionary, ev: String):
	var d := World.device(w,1)
	match ev:
		"upgrade": return d["level"]
		"auto_repair": return d["repair"]
		"aid": return [w["first_aid_used"],d["repair"]]
	return w["bankrupt"]

## Per event x fault: a refused commit publishes nothing (world, last_step, checkpoint seq), freezes
## the event as pending, refuses commands and stops the clock; retry() commits the frozen event once
## and recomputes the halted seconds from its anchor; a crash recomputes the uncommitted event from
## the checkpoint (a refused command is lost, uncharged, and charges once when confirmed again).
## Every outcome equals the uninterrupted online lane and the plain model. A "rename done" fault
## (rename reports an error but the target holds the candidate) is a commit.
func transactions_v06() -> void:
	records["V06"] = []
	for ev in ["upgrade","auto_repair","aid","bankrupt"]:
		var w := v06_fixture(ev)
		var a = new_session(w,"v06-%s-ref" % ev)
		var seq0: int = a.store.seq_hw
		ok("V06 %s ref event" % ev,v06_act(a,ev))
		var mark = v06_mark(a.world,ev)
		var e0 := econ(a.world)
		var want: String = "bankrupt" if ev == "bankrupt" else "ready"
		eq("V06 %s ref event saved once" % ev,[a.state,a.store.seq_hw-seq0],[want,1])
		idle(a,2)
		var e2 := econ(a.world)
		var t2: int = a.world["t"]
		var anchor2: int = a.world["wall_consumed_ms"]
		var up: Dictionary = w
		if ev == "upgrade":
			var ucmd := Commands.upgrade(cat,w,1,0)
			up = ucmd["world"]
			ok("V06 %s model upgrade progress" % ev,ProgressF5.advance_candidate(cat,w,up,{"kind":"command","cmd":"upgrade"})["ok"])
		eq("V06 %s online == model" % ev,e2,econ(mref(up,t2)))
		records["V06"].append({"case":"V06 %s reference" % ev,"mark":mark,"t":t2,"anchor_ms":anchor2,"coins_uC":a.world["coins_uC"],"econ_sha":e2.sha256_text()})
		a.shutdown()
		for fi in V06_FAULTS.size():
			var fault: Dictionary = V06_FAULTS[fi][0]
			for lane in ["retry","crash"]:
				var label := "V06 %s %s %s" % [ev,JSON.stringify(fault),lane]
				var b = new_session(w,"v06-%s-f%d-%s" % [ev,fi,lane])
				var held := hash_(b.world)
				var step_held := hash_(b.last_step)
				var seq_b: int = b.store.seq_hw
				b.store.fault = fault
				ok(label+" event refused",not v06_act(b,ev))
				b.store.fault = {}
				var msg: String = b.message
				ok(label+" fault path "+V06_FAULTS[fi][1],msg.contains(V06_FAULTS[fi][1]),msg)
				eq(label+" halted, unpublished, checkpoint kept",
					[b.state,hash_(b.world),hash_(b.last_step),b.last_saved_seq,b.store.seq_hw-seq_b],["halted",held,step_held,seq_b,1])
				eq(label+" pending holds the event",v06_mark(b.pending,ev),mark)
				eq(label+" commands refused",[b.submit("gen_on",[1,false])["reasons"],b.new_round()["reasons"]],[[rr("HALTED")],[rr("HALTED")]])
				idle(b,2)
				eq(label+" halted clock stops",[b.state,hash_(b.world)],["halted",held])
				var rec := {"case":label,"message":msg,"seq_before":seq_b}
				if lane == "retry":
					ok(label+" retry",b.retry()["ok"])
					# Same fixed clock: finish the recomputed seconds over frames as open_dir does, so
					# the result does not depend on whether C0's fsync fit in one 8 ms budget.
					while b.state == "recovering": b.frame()
					eq(label+" retry == uninterrupted",[b.state,econ(b.world),b.world["t"],b.world["wall_consumed_ms"]],[want,e2,t2,anchor2])
					eq(label+" event once",v06_mark(b.world,ev),mark)
					eq(label+" nothing left to retry",b.retry()["reasons"],[rr("NOTHING_TO_RETRY")])
					rec["coins_after_uC"] = b.world["coins_uC"]
					b = reopen(b)
					eq(label+" readback",[b.state,econ(b.world)],[want,e2])
				else:
					b = crash_reopen(b)
					rec["open_notes"] = b.notes.duplicate()
					if ev == "upgrade":
						eq(label+" crash: command lost, time recomputed",[b.state,econ(b.world),World.device(b.world,1)["level"]],["ready",econ(mref(w,2)),0])
						var money := World.coins_uC(b.world)
						ok(label+" crash: confirm again",b.submit("upgrade",[1,0])["ok"])
						eq(label+" crash: single fee",money-World.coins_uC(b.world),cat.kinds["G1"]["upgrade_C"][0]*Dec.UC_PER_C)
					else:
						eq(label+" crash: event recomputed from checkpoint",[b.state,econ(b.world),b.world["t"],b.world["wall_consumed_ms"]],[want,e2,t2,anchor2])
						eq(label+" crash: event once",v06_mark(b.world,ev),mark)
						eq(label+" crash: offline report",[b.world["last_report"]["bankrupt"],b.world["last_report"]["dropped_ticks"]],
							[1,2] if ev == "bankrupt" else [0,0])
					rec["coins_after_uC"] = b.world["coins_uC"]
				records["V06"].append(rec)
				b.shutdown()
		var c = new_session(w,"v06-%s-rename-done" % ev)
		c.store.fault = {"rename":"done"}
		ok("V06 %s rename done is a commit" % ev,v06_act(c,ev))
		c.store.fault = {}
		eq("V06 %s rename done published" % ev,[c.state,econ(c.world),c.pending.is_empty()],[want,e0,true])
		c = reopen(c)
		eq("V06 %s rename done readback" % ev,[c.state,econ(c.world)],[want,e0])
		c.shutdown()

## New round from ONLINE (3 unsaved ticks) and from BANKRUPT, with FT05 state (upgraded N1, auto
## maintenance on, F02 enabled, aid used), after a refused commit (rename absent): memory keeps the
## old round; retry() rebuilds from memory (unsaved ticks kept) with the retry-time anchor; a crash
## reopens the old round recomputed from its checkpoint, and a later round starts from there.
## Complements R-L1 (cache_lifecycle) and M1 t_round (write then rename-absent, crash replay).
func rounds_v06() -> void:
	var initial := Dec.fmt(cat.initial_coins_C*Dec.UC_PER_C)
	for origin in ["ready","bankrupt"]:
		var w := base()
		w["researched"].append_array(["T1-01","T2-00","T2-01"])
		w["coins_uC"] = "1000000000"
		var up := Commands.upgrade(cat,w,3,0)
		ok("V06 round %s N1 upgrade fixture" % origin,up["ok"],up["reasons"])
		w = Commands.field_switch(cat,up["world"],"F01","auto_maint",true)["world"]
		World.field_rec(w,"F02")["enabled"] = true
		w["first_aid_used"] = 1
		if origin == "bankrupt":
			w["coins_uC"] = "10000000"
			broke(w,1,0)
		var fresh_fields: Array = w["fields"].map(func(f):return [f["id"] == "F01",false,false])
		for lane in ["retry","crash"]:
			var label := "V06 round %s %s" % [origin,lane]
			s = new_session(w,"v06-round-%s-%s" % [origin,lane])
			idle(s,3)
			var t_mem: int = 3 if origin == "ready" else 1
			eq(label+" origin",[s.state,s.world["t"],s.world["round_index"],s.ckpt_t],[origin,t_mem,1,0 if origin == "ready" else 1])
			var held := hash_(s.world)
			var seq0: int = s.store.seq_hw
			s.store.fault = {"rename":"absent"}
			ok(label+" round refused",not s.new_round()["ok"])
			s.store.fault = {}
			eq(label+" old round kept",[s.state,hash_(s.world),s.pending_new_round,s.world["round_index"],s.last_saved_seq,s.store.seq_hw],
				["halted",held,true,1,seq0,seq0+1])
			wall += 5000
			mono += 5000000
			var rec := {"case":label,"t_memory":t_mem,"seq_before":seq0,"wall_at_resolution":wall}
			if lane == "retry":
				ok(label+" retry",s.retry()["ok"])
				eq(label+" published with retry-time anchor, unsaved ticks kept",
					[s.state,s.world["round_index"],s.world["coins_uC"],s.world["devices"],s.world["first_aid_used"],s.world["bankrupt"],
						s.world["wall_consumed_ms"],s.world["t"],s.world["researched"],s.world["fields"].map(func(f):return [f["enabled"],f["auto_maint"],f["paused"]])],
					["ready",2,initial,[],0,0,wall,t_mem,w["researched"],fresh_fields])
				s = reopen(s)
				eq(label+" readback",[s.world["round_index"],s.world["wall_consumed_ms"],s.world["t"],s.world["devices"]],[2,wall,t_mem,[]])
			else:
				s = crash_reopen(s)
				eq(label+" crash: old round recomputed from checkpoint",[s.state,s.world["round_index"],econ(s.world)],
					[origin,1,econ(mref(w,8))])
				ok(label+" crash: new round",s.new_round()["ok"])
				eq(label+" crash: round from reopened memory",[s.state,s.world["round_index"],s.world["wall_consumed_ms"],s.world["devices"],s.world["first_aid_used"]],
					["ready",2,wall,[],0])
			rec["round_index"] = s.world["round_index"]
			rec["anchor_after"] = s.world["wall_consumed_ms"]
			records["V06"].append(rec)
			s.shutdown()

## ---- V07 (design R3): online / offline / report reconciliation ----
## Explicit legal fixture (F02 enabled directly, not a natural activation): F01 base layout with G1
## at L1 under a paid manual normal repair and a half-full S1; F02 bootstrap layout (content
## reference-cases.json) with auto maintenance on and its G1 12 s before normal expiry; t starts
## 20 s before the first phase boundary.
func v07_world() -> Dictionary:
	var w := base()
	w["researched"].append_array(["T1-01","T2-00","T2-01"])
	w["coins_uC"] = "1000000000000"
	World.field_rec(w,"F02")["enabled"] = true
	var boot: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(Catalog.DEFAULT_DIR.path_join("reference-cases.json")))["bootstrap_other_fields"]
	var g2 := 0
	for b in boot["F02"]:
		var id: int = w["next_device_id"]
		var r := Commands.build(cat,w,"F02",b["kind"],int(b["anchor"][0]),int(b["anchor"][1]),int(b["rotation"]))
		ok("V07 F02 build "+b["kind"],r["ok"],r["reasons"])
		w = r["world"]
		if b["kind"] == "G1": g2 = id
	w = Commands.upgrade(cat,w,1,0)["world"]
	var sid := place(w,"S1")
	World.device(w,sid)["stock_mE"] = eco.rates(w["researched"])["kind"]["S1"][0]["cap"] / 2
	w = Commands.field_switch(cat,w,"F02","auto_maint",true)["world"]
	for t in range(1,eco.cycle_s):
		if eco.phase_index(t) != eco.phase_index(t-1):
			w["t"] = maxi(0,t-20)
			break
	World.device(w,g2)["life_ms"] = 12*Thermal.WEAR_MS
	broke(w,1,w["t"])
	var rp := Commands.repair(cat,w,1,"normal_expired")
	ok("V07 manual normal repair fixture",rp["ok"],rp["reasons"])
	w = rp["world"]
	w["coins_uC"] = "1000000000"
	return w

## Plain model run with what it went through: phases, selling fields, repairs, auto starts, aid,
## heat breaks, S1 stock and coins after every tick.
## FT-06 (FT-04/05 reference migration): each step also gets its one progress call with that step's report
## and the world as it was before the step, as mref() and the Session do.
func v07_trace(w: Dictionary, n: int) -> Dictionary:
	var c: Dictionary = w.duplicate(true)
	var op = Step.new()
	var sid := 0
	for d in c["devices"]:
		if d["kind"] == "S1": sid = d["id"]
	var tr := {"repairs":0,"auto":0,"aid":0,"heat_broken":0,"phases":[],"sale_fields":[],"stock":[],"coins":[]}
	for i in n:
		if c["bankrupt"] == 1: break
		var ph: int = eco.phase_index(c["t"])
		if ph not in tr["phases"]: tr["phases"].append(ph)
		var before: Dictionary = c.duplicate(true)
		var r: Dictionary = op.step(cat,eco,c)
		if not r["ok"]:
			ok("V07 model tick",false,r["errors"])
			break
		if before["t"]+1 != c["t"]:
			ok("V07 model reference before is the pre-step world",false,[before["t"],c["t"]])
			break
		if not ProgressF5.advance_candidate(cat,before,c,{"kind":"tick","report":r})["ok"]:
			ok("V07 model reference progress",false,c["t"])
			break
		tr["repairs"] += r["repaired"].size()
		tr["auto"] += r["auto_repairs"].size()
		tr["aid"] += r["first_aid"]
		for e in r["expired"]:
			if e["status"] == "heat_broken": tr["heat_broken"] += 1
		for f in r["fields"]:
			if f["out"]["income_uC"] > 0 and f["in"]["field"] not in tr["sale_fields"]: tr["sale_fields"].append(f["in"]["field"])
		if sid != 0: tr["stock"].append(World.device(c,sid)["stock_mE"])
		tr["coins"].append(World.coins_uC(c))
	tr["sale_fields"].sort()
	tr["world"] = c
	return tr

func v07_capture(ns) -> Dictionary:
	return {"state":ns.state,"econ":econ(ns.world),"t":ns.world["t"],"anchor":ns.world["wall_consumed_ms"],
		"report":ns.world["last_report"],"notices":ns.take_recoveries()}

func v07_report(tr: Dictionary, w: Dictionary, from: int, ticks: int, dropped: int) -> Array:
	var before: int = World.coins_uC(w) if from == 0 else tr["coins"][from-1]
	return [ticks,dropped,tr["world"]["bankrupt"] if dropped > 0 else 0,Dec.fmt(tr["coins"][from+ticks-1]-before)]

func v07_rep_cols(rep) -> Array:
	return [rep["ticks"],rep["dropped_ticks"],rep["bankrupt"],rep["coins_uC"]] if rep is Dictionary else [rep]

## Same fixture and inputs through four time paths (online 61 s; offline 61 s; online 20 s then a
## 41 s in-session sleep; online 30 s, exit, reopen 31 s later), each == the plain model; reports
## carry the offline part only. A refused C0 / last-batch commit leaves the report, t and notices
## unadvanced, and retry or crash both end equal to the clean offline lane with one notice. A
## two-batch job (3700 s) refused at its last batch keeps the first batch's sums without a report.
## A bankruptcy inside catch-up stops at its event tick with dropped = target - t; reopen stays
## stopped and writes nothing, starts no round.
func reconcile_v07() -> void:
	records["V07"] = []
	var w := v07_world()
	ok("V07 fixture legal",World.validate(cat,w).is_empty(),World.validate(cat,w))
	var n := 61
	var tr := v07_trace(w,n)
	var t0: int = w["t"]
	var a0: int = w["wall_consumed_ms"]
	var stock: Array = tr["stock"]
	ok("V07 fixture crosses a period",tr["phases"].size() >= 2,tr["phases"])
	eq("V07 fixture sells in both fields",tr["sale_fields"],["F01","F02"])
	ok("V07 fixture normal + auto maintenance",tr["auto"] >= 1 and tr["repairs"] >= 2,[tr["auto"],tr["repairs"]])
	ok("V07 fixture storage moves",stock.min() != stock.max(),[stock.min(),stock.max()])
	var want := econ(tr["world"])
	records["V07"].append({"case":"V07 fixture","t0":t0,"phases":tr["phases"],"sale_fields":tr["sale_fields"],"repairs":tr["repairs"],
		"auto_starts":tr["auto"],"stock_mE":stock,"coins_uC":tr["coins"],"model_econ_sha":want.sha256_text()})
	var paths := {}
	s = new_session(w,"v07-online")
	idle(s,n)
	paths["online"] = v07_capture(s)
	s.shutdown()
	s = new_session(w,"v07-offline",n*1000)
	paths["offline"] = v07_capture(s)
	s.shutdown()
	s = new_session(w,"v07-sleep")
	idle(s,20)
	wall += 41000
	mono += 41000000
	s.frame()
	while s.state == "recovering": s.frame()
	paths["sleep"] = v07_capture(s)
	s.shutdown()
	s = new_session(w,"v07-reopen")
	idle(s,30)
	wall += 31000
	s = reopen(s)
	paths["reopen"] = v07_capture(s)
	s.shutdown()
	var segs := {"online":[0,0],"offline":[0,n],"sleep":[20,41],"reopen":[30,31]}
	for p in paths:
		var g: Dictionary = paths[p]
		eq("V07 %s == model" % p,[g["state"],g["econ"],g["t"],g["anchor"]],["ready",want,t0+n,a0+n*1000])
		if p != "online":
			eq("V07 %s report covers the offline part" % p,v07_rep_cols(g["report"]),v07_report(tr,w,segs[p][0],segs[p][1],0))
			eq("V07 %s one notice" % p,g["notices"],[[g["report"]]])
		records["V07"].append({"case":"V07 path "+p,"t":g["t"],"anchor_ms":g["anchor"],"report":g["report"],"notices":g["notices"].size()})
	var off: Dictionary = paths["offline"]
	var rep: Dictionary = off["report"]
	var rp0: int = Dec.parse(w["rp_uRP"])["v"]
	eq("V07 offline report sums",[rep["credit_ms"],rep["trunc_ms"],rep["repairs"],rep["first_aid"],rep["heat_broken"],rep["rp_uRP"]],
		[n*1000,0,tr["repairs"],tr["aid"],tr["heat_broken"],Dec.fmt(Dec.parse(tr["world"]["rp_uRP"])["v"]-rp0)])
	for at in [1,2]:
		for lane in ["retry","crash"]:
			var label := "V07 report fault %s %s" % ["C0" if at == 1 else "last batch",lane]
			s = new_session(w,"v07-rfault-%d-%s" % [at,lane],n*1000,null,{"at":at,"fault":{"write":true}})
			eq(label+" halted, report/t/notices not advanced",[s.state,s.world["last_report"],s.world["t"],s.take_recoveries(),s.report_new],
				["halted",w["last_report"],t0,[],false])
			if at == 1:
				eq(label+" C0 pending",[s.world["catchup"],s.pending["catchup"] != null],[null,true])
			else:
				eq(label+" job saved, last batch pending",[s.world["catchup"] != null,s.pending["catchup"],v07_rep_cols(s.pending["last_report"])],
					[true,null,v07_rep_cols(rep)])
			if lane == "retry":
				ok(label+" retry",s.retry()["ok"])
				# a retried C0 resumes the catch-up job; drive it like start() does
				while s.state == "recovering": s.frame()
			else: s = crash_reopen(s)
			var g := v07_capture(s)
			eq(label+" == clean offline",[g["state"],g["econ"],g["t"],g["anchor"],g["report"],g["notices"]],
				[off["state"],off["econ"],off["t"],off["anchor"],off["report"],off["notices"]])
			records["V07"].append({"case":label,"report":g["report"],"notices":g["notices"].size()})
			s.shutdown()
	var big := 3700
	var tb_ := v07_trace(w,big)
	s = new_session(w,"v07-two-batch",big*1000)
	var two := v07_capture(s)
	s.shutdown()
	eq("V07 two batches == model",[two["state"],two["econ"],two["t"],v07_rep_cols(two["report"])],
		["ready",econ(tb_["world"]),t0+big,v07_report(tb_,w,0,big,0)])
	for lane in ["retry","crash"]:
		var label: String = "V07 two-batch last batch refused "+lane
		s = new_session(w,"v07-two-batch-"+lane,big*1000,null,{"at":3,"fault":{"write":true}})
		eq(label+" first batch saved, no report",[s.state,s.world["t"],s.world["catchup"]["rep_ticks"],s.world["last_report"],s.take_recoveries()],
			["halted",t0+Session.BATCH,Session.BATCH,w["last_report"],[]])
		if lane == "retry": ok(label+" retry",s.retry()["ok"])
		else: s = crash_reopen(s)
		var g := v07_capture(s)
		eq(label+" == clean two-batch",[g["state"],g["econ"],g["t"],g["report"],g["notices"]],[two["state"],two["econ"],two["t"],two["report"],two["notices"]])
		records["V07"].append({"case":label,"report":g["report"]})
		s.shutdown()
	bankrupt_v07(n)

## Aid already used, no money, G1 10 s before normal expiry, nothing else to sell: bankrupt at a
## tick tb inside the window. Online and offline stop at tb (anchor a0 + tb s); the offline report
## has ticks = tb - t0, dropped = target - tb. Reopen, later frames and an hour of wall time change
## nothing: state, t, round, seq, report; no notice and no new round.
func bankrupt_v07(n: int) -> void:
	var w := base()
	w["coins_uC"] = "0"
	w["first_aid_used"] = 1
	World.device(w,1)["life_ms"] = 10*Thermal.WEAR_MS
	var tr := v07_trace(w,n)
	var tb: int = tr["world"]["t"]
	ok("V07 bankrupt fixture stops inside the window",tr["world"]["bankrupt"] == 1 and tb > 1 and tb < n,tb)
	var a0: int = w["wall_consumed_ms"]
	s = new_session(w,"v07-bankrupt-online")
	idle(s,n)
	var on := v07_capture(s)
	s.shutdown()
	s = new_session(w,"v07-bankrupt-offline",n*1000)
	var off := v07_capture(s)
	for p in [["online",on],["offline",off]]:
		var g: Dictionary = p[1]
		eq("V07 bankrupt %s stops at the event tick" % p[0],[g["state"],g["econ"],g["t"],g["anchor"]],
			["bankrupt",econ(tr["world"]),tb,a0+tb*1000])
	eq("V07 bankrupt offline report",v07_rep_cols(off["report"]),v07_report(tr,w,0,tb,n-tb))
	eq("V07 bankrupt offline one notice",off["notices"],[[off["report"]]])
	var seq0: int = s.store.seq_hw
	wall += 3600000
	s = reopen(s)
	idle(s,5)
	eq("V07 bankrupt reopen stays stopped, writes nothing",
		[s.state,s.world["t"],s.world["round_index"],s.store.seq_hw,s.world["last_report"],s.take_recoveries(),s.world["wall_consumed_ms"]],
		["bankrupt",tb,1,seq0,off["report"],[],a0+tb*1000])
	records["V07"].append({"case":"V07 bankrupt inside catch-up","t_bankrupt":tb,"window":n,"online_t":on["t"],"report":off["report"],
		"reopen_seq":s.store.seq_hw})
	s.shutdown()

## One second for every lane, then (FT05-IR-02 S1) frames with no time passing until the lane's tick
## job has ended, so the lanes are compared tick for tick whatever their frame budget.
func tick_both(lanes: Array) -> void:
	wall += 1000
	mono += 1000000
	for x in lanes:
		x.frame()
		while not x.tick_job().is_empty():
			x.frame()
			measures["tick_both_job_frames"] = measures.get("tick_both_job_frames",0)+1

func same(label: String, a, b) -> void:
	eq(label+" cached == reference",
		[a.state,hash_(a.world),a.last_saved_seq,a.store.seq_hw,a.last_step.get("recovery_reason")],
		[b.state,hash_(b.world),b.last_saved_seq,b.store.seq_hw,b.last_step.get("recovery_reason")])

## R-L1 (design v2 R2 cache lifecycle): a new round published from ONLINE or BANKRUPT, at once or by
## retry() after a failed commit, leaves an empty forecast cache; the failed commit publishes nothing.
## Each case runs a cached session and a use_cache=false reference on the same fixture, clocks and
## commands, and compares state/world/seq/decision after every action.
func cache_lifecycle() -> void:
	records["V05_cache_lifecycle"] = []
	var initial := Dec.fmt(cat.initial_coins_C*Dec.UC_PER_C)
	for origin in ["ready","bankrupt"]:
		for retried in [false,true]:
			var label := "R-L1 %s %s" % [origin,"retry" if retried else "direct"]
			var w := expired()
			w["t"] = 1080 # midnight: the expired G1 waits for the G2 at 06:00, a positive forecast
			w["first_aid_used"] = 1 if origin == "bankrupt" else 0
			var solar := place(w,"G2")
			var a = new_session(w,label.replace(" ","-"))
			var b = new_session(w,label.replace(" ","-")+"-ref")
			b.operating.use_cache = false
			var lanes := [a,b]
			tick_both(lanes)
			eq(label+" first tick waits",a.last_step.get("recovery_reason"),"waiting_for_existing_capacity")
			same(label+" tick 1",a,b)
			tick_both(lanes)
			same(label+" tick 2",a,b)
			ok(label+" cache entry hit before round",a.operating.cache_hits > 0,a.operating.cache_hits)
			if origin == "bankrupt":
				for x in lanes: ok(label+" solar off",x.submit("gen_on",[solar,false])["ok"])
				tick_both(lanes)
				eq(label+" second condition bankrupt",[a.state,a.world["bankrupt"]],["bankrupt",1])
				same(label+" bankrupt tick",a,b)
			var filled: int = a.operating.forecast_cache.size()
			ok(label+" cache filled before round",filled > 0,filled)
			var seq0: int = a.store.seq_hw
			var held := hash_(a.world)
			var rec := {"case":label,"cache_before":filled,"hits_before":a.operating.cache_hits,"seq_before":seq0,
				"state_before":a.state,"anchor_before":a.world["wall_consumed_ms"]}
			if retried:
				for x in lanes:
					x.store.fault = {"write":true}
					ok(label+" failed commit refused",not x.new_round()["ok"])
				eq(label+" failure halts unpublished",[a.state,hash_(a.world),a.pending_new_round,a.world["round_index"]],
					["halted",held,true,1])
				same(label+" after failure",a,b)
				rec["cache_after_failure"] = a.operating.forecast_cache.size()
				rec["seq_after_failure"] = a.store.seq_hw
				wall += 5000
				mono += 5000000
				for x in lanes:
					x.store.fault = {}
					ok(label+" retry",x.retry()["ok"])
			else:
				for x in lanes: ok(label+" new round",x.new_round()["ok"])
			eq(label+" cache cleared on published round",a.operating.forecast_cache.size(),0)
			var seq1 := seq0+(2 if retried else 1)
			eq(label+" published round",
				[a.state,a.world["round_index"],a.world["coins_uC"],a.world["devices"].size(),a.world["first_aid_used"],
					a.world["bankrupt"],a.world["wall_consumed_ms"],a.last_saved_seq,a.store.seq_hw,a.pending.is_empty()],
				["ready",2,initial,0,0,0,wall,seq1,seq1,true])
			same(label+" after round",a,b)
			rec["cache_after"] = a.operating.forecast_cache.size()
			rec["seq_after"] = a.store.seq_hw
			rec["anchor_after"] = a.world["wall_consumed_ms"]
			rec["wall_at_commit"] = wall
			for i in 3:
				tick_both(lanes)
				same(label+" new round tick "+str(i+1),a,b)
			rec["world_sha"] = hash_(a.world)
			rec["reference_world_sha"] = hash_(b.world)
			var ra = reopen(a)
			var rb = reopen(b)
			eq(label+" readback cached == reference",hash_(ra.world),hash_(rb.world))
			eq(label+" readback round/anchor",[ra.world["round_index"],ra.world["wall_consumed_ms"],ra.world["coins_uC"]],[2,wall,initial])
			records["V05_cache_lifecycle"].append(rec)
			ra.shutdown()
			rb.shutdown()

## ---- V05 (design v2 R2): cached Step, Step use_cache=false, no-cache/no-prune reference ----
var v5c = null
var v5u = null
var v5r = null

func v5_lanes() -> void:
	v5c = Step.new()
	v5u = Step.new()
	v5u.use_cache = false
	v5r = Ref.new()

## The candidate exactly as step() hands it to assess: core Tick + automatic maintenance, no aid.
func v5_post(w: Dictionary) -> Dictionary:
	var x: Dictionary = w.duplicate(true)
	Core.step(cat,eco,x)
	Step.automatic(cat,x)
	return x

## One real step of the same pre-tick world in the three lanes. Cache on/off must agree on the whole
## report and world; the reference on the whole report except recovery_reason, and the world. The one
## allowed reason difference is the Step's can_afford early exit (every candidate fee affordable, no
## probe run) where the reference, probing everything, finds none eligible: no aid either way.
func tri(label: String, w: Dictionary) -> Dictionary:
	ok(label+" legal",World.validate(cat,w).is_empty(),World.validate(cat,w))
	var key := Step.forecast_key(v5_post(w))
	var cached: bool = v5c.forecast_cache.has(key)
	var n0 := [v5c.cache_hits,v5c.forecast_ticks,v5c.candidate_ticks,v5u.forecast_ticks,v5u.candidate_ticks,v5r.forecast_ticks,v5r.candidate_ticks]
	var a: Dictionary = w.duplicate(true)
	var b: Dictionary = w.duplicate(true)
	var c: Dictionary = w.duplicate(true)
	var ra: Dictionary = v5c.step(cat,eco,a)
	var rb: Dictionary = v5u.step(cat,eco,b)
	var rc: Dictionary = v5r.step(cat,eco,c)
	var d := [v5c.cache_hits-n0[0],v5c.forecast_ticks-n0[1],v5c.candidate_ticks-n0[2],v5u.forecast_ticks-n0[3],
		v5u.candidate_ticks-n0[4],v5r.forecast_ticks-n0[5],v5r.candidate_ticks-n0[6]]
	ok(label+" steps ok",ra["ok"] and rb["ok"] and rc["ok"],[ra.get("errors"),rb.get("errors"),rc.get("errors")])
	eq(label+" cache on == off report",ra,rb)
	eq(label+" cache on == off world",hash_(a),hash_(b))
	var xa: Dictionary = ra.duplicate(true)
	var xc: Dictionary = rc.duplicate(true)
	xa.erase("recovery_reason")
	xc.erase("recovery_reason")
	eq(label+" step == reference report",xa,xc)
	eq(label+" step == reference world",hash_(a),hash_(c))
	var early: bool = ra["recovery_reason"] == "can_afford" and d[2] == 0 and rc["recovery_reason"] == "repair_cannot_restore_safe_sale"
	ok(label+" reason == reference (or documented early exit)",ra["recovery_reason"] == rc["recovery_reason"] or early,
		[ra["recovery_reason"],rc["recovery_reason"]])
	ok(label+" hit only on an exact cached entry",d[0] == 0 or cached,[d[0],cached])
	var row := {"case":label,"t":ra["t"],"reason":[ra["recovery_reason"],rb["recovery_reason"],rc["recovery_reason"]],
		"reason_early_exit":early,"aid_device":ra["aid_device"],"aid_grant_uC":ra["aid_grant_uC"],"bankrupt":ra["bankrupt"],
		"auto_repairs":ra["auto_repairs"],"income_uC":ra["income_uC"],"entry_key":key,"entry_key_cached":cached,
		"cache_hits":d[0],"forecast_ticks":[d[1],d[3],d[5]],"candidate_ticks":[d[2],d[4],d[6]],
		"ref_first_sale":v5r.last_first_sale,"ref_probes":v5r.last_probes.duplicate(true),"world_sha":hash_(a)}
	records["V05"].append(row)
	return {"row":row,"w":a,"r":ra}

## Night solar (pre-tick t=1079, assess at 00:00): expired G1 #1 is the only candidate, 10 C < 45 C;
## the G2 first sells at t=1440 (06:00), projection tick 361. dies: its heat/life end it before dawn.
func v5_solar(dies := false) -> Dictionary:
	var w := expired()
	w["researched"].append("T3-00")
	w["t"] = 1079
	var g := place(w,"G2")
	ok("V05 solar fixture placed",g > 0)
	if dies:
		World.device(w,g)["heat_mH"] = 150000
		World.device(w,g)["life_ms"] = 1000
	return w

## Matrix base: the night solar plus an empty S1 and a switched-off G6 with remainders, so every
## causal column of the key exists in the fixture. Ids in v5ids.
var v5ids := {}
func v5_night() -> Dictionary:
	var w := v5_solar()
	w["researched"].append_array(["T2-00","T5-00"])
	v5ids = {"g2":w["devices"].back()["id"],"s1":place(w,"S1"),"g6":place(w,"G6")}
	ok("V05 matrix fixture placed",0 not in v5ids.values(),v5ids)
	var g6 := World.device(w,v5ids["g6"])
	g6["gen_on"] = false
	g6["carry_heat"] = 12345
	g6["carry_life"] = 67890
	return w

## Natural repair base: G1 #1 in a normal repair paid at t=200 (end 205, coins 0), G1 #9 expired is
## the candidate; the running repair is existing capacity (projection tick 5).
func v5_repairing() -> Dictionary:
	var w := expired("45000000")
	w["t"] = 200
	var g := place(w,"G1")
	broke(w,g,0)
	var r := Commands.repair(cat,w,1,"normal_expired")
	ok("V05 repairing fixture",r["ok"] and r["world"]["coins_uC"] == "0",r["reasons"])
	return r["world"]

## A fresh cached lane whose cache holds the positive suffix of base (asserted), then the mutated
## world: causal columns must reach the entry with a new key and miss; ignored ones hit.
func v5_mutation(base_w: Dictionary, name_: String, f: Callable, causal: bool) -> void:
	var label := "V05 %s %s" % ["causal" if causal else "ignored",name_]
	v5c = Step.new()
	var r: Dictionary = v5c.step(cat,eco,base_w.duplicate(true))
	eq(label+" primed base waits",r["recovery_reason"],"waiting_for_existing_capacity")
	var k0 := Step.forecast_key(v5_post(base_w))
	ok(label+" primed base cached",v5c.forecast_cache.has(k0))
	var w: Dictionary = base_w.duplicate(true)
	f.call(w)
	var t := tri(label,w)
	var row: Dictionary = t["row"]
	row["mutation"] = name_
	row["causal"] = causal
	if causal:
		ok(label+" key changed at entry",row["entry_key"] != k0)
		eq(label+" old positive not used",[row["entry_key_cached"],row["cache_hits"]],[false,0])
	else:
		eq(label+" same key, hit, no projection",[row["entry_key"] == k0,row["cache_hits"],row["forecast_ticks"][0]],[true,1,0])
		eq(label+" same decision as base",row["reason"][0],"waiting_for_existing_capacity")

func v5_next_round_metadata(w: Dictionary) -> void:
	w["round_index"] += 1
	for f in w["fields"]: f["ach"]["round_index"] = w["round_index"]
	for flow in w["tutorial"]["facts"]["layout_flow"]: flow["round_index"] = w["round_index"]

func v05_matrix() -> void:
	var nb := v5_night()
	v5_lanes()
	var cold := tri("V05 night base cold",nb)
	eq("V05 night base waits, full forecast to dawn",[cold["row"]["reason"],cold["row"]["forecast_ticks"],cold["row"]["ref_first_sale"]],
		[["waiting_for_existing_capacity","waiting_for_existing_capacity","waiting_for_existing_capacity"],[361,361,361],361])
	var hot := tri("V05 night base hot",nb)
	eq("V05 night base hot entry hit",[hot["row"]["cache_hits"],hot["row"]["forecast_ticks"][0]],[1,0])
	var g2: int = v5ids["g2"]
	var s1: int = v5ids["s1"]
	var g6: int = v5ids["g6"]
	var causal := [
		["t 1078 (one tick earlier, same night)",func(w): w["t"] = 1078],
		["t 720 (evening, 720 ticks to dawn)",func(w): w["t"] = 720],
		["t 1500 (daylight)",func(w): w["t"] = 1500],
		["coins +1 uC",func(w): w["coins_uC"] = "10000001"],
		["rp +1 uRP",func(w): w["rp_uRP"] = "1"],
		["researched +T1-01",func(w): w["researched"].append("T1-01")],
		["F01 priority research",func(w): w["fields"][0]["priority"] = "research"],
		["F01 paused",func(w): w["fields"][0]["paused"] = true],
		["G2 gen_on off",func(w): World.device(w,g2)["gen_on"] = false],
		["G2 level 1",func(w): World.device(w,g2)["level"] = 1],
		["S1 stock 1 mE",func(w): World.device(w,s1)["stock_mE"] = 1],
		["G2 heat +5000 mH",func(w): World.device(w,g2)["heat_mH"] += 5000],
		["G2 life -1000 ms",func(w): World.device(w,g2)["life_ms"] -= 1000],
		["G2 status heat_broken",func(w): broke(w,g2,1000,"heat_broken")],
		["G1#1 expired_t 1",func(w): World.device(w,1)["expired_t"] = 1],
		["G1#1 heat +5000 mH",func(w): World.device(w,1)["heat_mH"] += 5000],
		["G6 carry_heat +1",func(w): World.device(w,g6)["carry_heat"] += 1],
		["G6 carry_life +1",func(w): World.device(w,g6)["carry_life"] += 1],
		["first_aid_used 1",func(w): w["first_aid_used"] = 1],
	]
	for m in causal: v5_mutation(nb,m[0],m[1],true)
	var ignored := [
		["seq +1",func(w): w["seq"] += 1],
		["wall_consumed_ms +5000",func(w): w["wall_consumed_ms"] += 5000],
		["round_index +1",v5_next_round_metadata],
		["ach sale_uC only",func(w): w["fields"][0]["ach"]["sale_uC"] = "1"],
		["next_device_id +7",func(w): w["next_device_id"] += 7],
		["next_job +1",func(w): w["next_job"] += 1],
	]
	for m in ignored: v5_mutation(nb,m[0],m[1],false)
	var rb := v5_repairing()
	var rep := [
		["repair end_t +1",func(w): World.device(w,1)["repair"]["end_t"] += 1],
		["repair end_t -1",func(w): World.device(w,1)["repair"]["end_t"] -= 1],
		["repair paid_C +1",func(w): World.device(w,1)["repair"]["paid_C"] += 1],
	]
	for m in rep: v5_mutation(rb,m[0],m[1],true)

## Two enabled fields, each a full chain with an expired G1: F01's is L1 (dearer), F02's L0 is at
## 150000 mH with no cooler (fails the 6th-tick heat). f01_hot: F01's fails the same way.
func v5_fields(f01_hot: bool, coins: String) -> Dictionary:
	var w := rich()
	w["fields"][1]["enabled"] = true
	var ids := {}
	for fid in ["F01","F02"]:
		for kind in ["G1","N1","N2","N3","N4","U1"]:
			var id := place(w,kind,fid)
			ok("V05 fields fixture "+fid+" "+kind,id > 0)
			if kind == "G1":
				broke(w,id,0)
				ids[fid] = id
	World.device(w,ids["F01"])["level"] = 1
	World.device(w,ids["F02"])["heat_mH"] = 150000
	if f01_hot: World.device(w,ids["F01"])["heat_mH"] = 150000
	w["coins_uC"] = coins
	v5ids = ids
	return w

func v5_pick(row: Dictionary, keys: Array) -> Array:
	var got: Array = []
	for k in keys: got.append(row[k] if k != "reason" else row["reason"][0])
	return got

func v05_scenarios() -> void:
	v5_lanes()
	var t := tri("V05 solar dies before dawn",v5_solar(true))
	eq("V05 solar dies before dawn: aid",v5_pick(t["row"],["aid_device","reason"]),[1,"normal_expiry_no_funds"])
	# Stock only: the S1 sells for three ticks; the first zero-income tick is judged with no source left.
	v5_lanes()
	var w := expired()
	w["researched"].append("T2-00")
	var sid := place(w,"S1")
	var dis: int = eco.rates(w["researched"])["kind"]["S1"][0]["dis"]
	World.device(w,sid)["stock_mE"] = 2*dis+dis/2
	var seq: Array = []
	for i in 5:
		t = tri("V05 stock-only sale step "+str(i+1),w)
		w = t["w"]
		seq.append([t["row"]["income_uC"] > 0,t["row"]["reason"][0],t["row"]["aid_device"]])
	eq("V05 stock-only: sells while stock lasts, aid at the first zero-income tick",seq,
		[[true,"selling",0],[true,"selling",0],[true,"selling",0],[false,"normal_expiry_no_funds",1],[false,"no_normal_sale_candidate",0]])
	# Full research, research priority: R1 load >= S1 discharge, so the stock is a source (no prune)
	# but never sells; the repaired G1 would. The whole window runs and the aid is granted.
	v5_lanes()
	w = expired()
	w["researched"] = cat.node_order.duplicate()
	w["fields"][0]["priority"] = "research"
	sid = place(w,"S1")
	var kr: Dictionary = eco.rates(w["researched"])["kind"]
	World.device(w,sid)["stock_mE"] = kr["S1"][0]["cap"]
	var load: int = kr["R1"][0]["load"]
	while load < kr["S1"][0]["dis"]:
		if place(w,"R1") == 0: break
		load += kr["R1"][0]["load"]
	ok("V05 full research fixture: load >= discharge, below G1 output",load >= kr["S1"][0]["dis"] and load < kr["G1"][0]["power"][eco.phase_index(1)],
		[load,kr["S1"][0]["dis"],kr["G1"][0]["power"][eco.phase_index(1)]])
	t = tri("V05 full research: research takes the stock",w)
	eq("V05 full research: full window, aid",v5_pick(t["row"],["reason","aid_device","forecast_ticks"]),["normal_expiry_no_funds",1,[1440,1440,1440]])
	# Mixed: the heat_broken unit is never a candidate; the normally expired one is.
	v5_lanes()
	w = expired()
	broke(w,1,0,"heat_broken")
	var g := place(w,"G1")
	broke(w,g,0)
	t = tri("V05 mixed heat_broken + normal expiry",w)
	eq("V05 mixed: only the normal expiry probed and aided",[t["row"]["aid_device"],t["row"]["ref_probes"].map(func(p): return p["id"])],[g,[g]])
	# Several fields, different fees: price order, the cheaper one fails, the dearer one qualifies.
	v5_lanes()
	w = v5_fields(false,"0")
	var ids := v5ids.duplicate()
	var hi: int = Commands.repair_quote(cat,World.device(w,ids["F01"]))["fee_C"]
	var lo: int = Commands.repair_quote(cat,World.device(w,ids["F02"]))["fee_C"]
	ok("V05 fields: F02 L0 fee below F01 L1",lo < hi,[lo,hi])
	t = tri("V05 fields: cheaper F02 overheats, F01 L1 qualifies",w)
	var pr: Array = t["row"]["ref_probes"]
	eq("V05 fields: probe order and aid",[t["row"]["aid_device"],t["row"]["reason"][0],t["row"]["candidate_ticks"],
		pr.map(func(p): return p["id"]),pr.map(func(p): return p["eligible"])],
		[ids["F01"],"normal_expiry_no_funds",[12,12,12],[ids["F02"],ids["F01"]],[false,true]])
	t = tri("V05 fields: no candidate qualifies",v5_fields(true,"0"))
	eq("V05 fields: none qualifies",v5_pick(t["row"],["aid_device","reason","candidate_ticks"]),[0,"repair_cannot_restore_safe_sale",[12,12,12]])
	var all_fees := Dec.fmt(hi*Dec.UC_PER_C)
	t = tri("V05 fields: every fee affordable, none qualifies",v5_fields(true,all_fees))
	eq("V05 fields: documented early exit (no aid either way)",[t["row"]["reason"],t["row"]["reason_early_exit"],t["row"]["candidate_ticks"],t["row"]["aid_device"]],
		[["can_afford","can_afford","repair_cannot_restore_safe_sale"],true,[0,0,12],0])
	t = tri("V05 fields: every fee affordable, F01 qualifies",v5_fields(false,all_fees))
	eq("V05 fields: affordable, same reason",[t["row"]["reason"],t["row"]["candidate_ticks"]],[["can_afford","can_afford","can_afford"],[0,0,12]])
	# Same-tick automatic repair (T2-01): G1 #1 is paid this tick and is existing capacity for #g.
	v5_lanes()
	w = expired("45000000")
	w["researched"].append_array(["T2-00","T2-01"])
	w["fields"][0]["auto_maint"] = true
	g = place(w,"G1")
	broke(w,g,0)
	t = tri("V05 same-tick auto repair is existing capacity",w)
	eq("V05 same-tick auto: waits for the auto repair",v5_pick(t["row"],["auto_repairs","reason","aid_device","ref_first_sale"]),
		[[1],"waiting_for_existing_capacity",0,6])
	# G6 residual dispatch with remainders: three steps, the remainders evolve identically.
	v5_lanes()
	w = base()
	w["researched"].append("T5-00")
	w["coins_uC"] = "10000000"
	g = place(w,"G6")
	World.device(w,g)["carry_heat"] = 12345
	World.device(w,g)["carry_life"] = 67890
	broke(w,1,0)
	var carries: Array = []
	for i in 3:
		t = tri("V05 G6 carry step "+str(i+1),w)
		w = t["w"]
		carries.append([t["row"]["reason"][0],World.device(w,g)["carry_heat"],World.device(w,g)["carry_life"]])
	ok("V05 G6 sells and its remainders move",carries.all(func(x): return x[0] == "selling") and carries[0].slice(1) != [12345,67890],carries)
	records["V05_g6_carries"] = carries

## No side effects: assess (probes + projection) on the frozen candidate leaves it identical, all lanes.
func v5_pure(label: String, w: Dictionary) -> void:
	var p := v5_post(w)
	var h := hash_(p)
	var u = Step.new()
	u.use_cache = false
	for lane in [Step.new(),u,Ref.new()]:
		var a: Dictionary = lane.assess(cat,eco,p,0)
		ok(label+" assess ok",a["ok"],a)
	eq(label+" assess leaves the candidate unchanged (3 lanes)",hash_(p),h)

## Only G2 #g (normally expired) can sell; pre-tick t, assess at s = pre_t+1, probe ticks s..s+5.
func v5_sunrise(pre_t: int) -> Dictionary:
	var w := base()
	w["researched"].append("T3-00")
	w["coins_uC"] = "10000000"
	w["devices"].remove_at(0)
	var g := place(w,"G2")
	broke(w,g,0)
	w["t"] = pre_t
	v5ids = {"g2":g}
	return w

func v05_boundaries() -> void:
	var rec := {}
	# 6th probe tick heat: the expired G1 next to C1 ends the probe at h + delta (constant cooling).
	var cal = Ref.new()
	var hw := expired()
	World.device(hw,1)["heat_mH"] = 150000
	cal.step(cat,eco,hw)
	var delta: int = cal.last_probes[0]["heat_mH"]-150000
	var h_eq := 100000-delta
	rec["heat"] = {"delta_mH":delta,"pre_tick_heat_for_100000":h_eq,"rows":[]}
	for h in [h_eq,h_eq+1]:
		v5_lanes()
		var w := expired()
		World.device(w,1)["heat_mH"] = h
		var t := tri("V05 6th probe tick heat from %d" % h,w)
		var p: Dictionary = t["row"]["ref_probes"][0]
		var at: bool = h == h_eq
		eq("V05 6th tick heat %s" % ("100000 allowed" if at else "100001 refused"),[p["heat_mH"],p["eligible"],t["row"]["aid_device"],t["row"]["reason"][0]],
			[100000 if at else 100001,at,1 if at else 0,"normal_expiry_no_funds" if at else "repair_cannot_restore_safe_sale"])
		rec["heat"]["rows"].append({"pre_tick_heat":h,"probe":p,"reason":t["row"]["reason"],"aid_device":t["row"]["aid_device"]})
		v5_pure("V05 heat %d" % h,w)
	# 6th vs 7th probe tick: dawn (first sun tick t=1440) on the 7th tick is not counted.
	var gp: Array = eco.rates(["T1-00","T3-00"])["kind"]["G2"][0]["power"]
	eq("V05 sun: t=1439 dark, t=1440 first daylight",[gp[eco.phase_index(1439)],gp[eco.phase_index(1440)] > 0],[0,true])
	rec["dawn"] = []
	for pre in [1433,1434]:
		v5_lanes()
		var w := v5_sunrise(pre)
		var g: int = v5ids["g2"]
		var t := tri("V05 probe dawn on tick %d" % (1440-pre),w)
		var s6: Array = t["row"]["ref_probes"][0]["sale_uC_per_tick"]
		var r7 = Ref.new()
		r7.probe_ticks = 7
		var x7: Dictionary = r7.step(cat,eco,w.duplicate(true))
		var s7: Array = r7.last_probes[0]["sale_uC_per_tick"]
		if pre == 1433:
			eq("V05 7th-tick sale not backfilled",[s6.size(),s6.back(),t["row"]["aid_device"],t["row"]["reason"][0]],[6,0,0,"repair_cannot_restore_safe_sale"])
			eq("V05 a 7-tick probe would qualify (the boundary decides)",[s7[6] > 0,x7["aid_device"]],[true,g])
		else:
			eq("V05 6th-tick dawn sale qualifies",[s6.back() > 0,t["row"]["aid_device"],t["row"]["reason"][0]],[true,g,"normal_expiry_no_funds"])
		rec["dawn"].append({"pre_tick_t":pre,"sales_6":s6,"sales_7":s7,"reason":t["row"]["reason"],"aid_device":t["row"]["aid_device"],"aid_device_7":x7["aid_device"]})
	# 1440 vs 1441: counting fixture (validate-legal, not reachable by commands, normal repairs take
	# 5 s): G1 #g's repair ends at end_t, assess at s=1, window ticks t=1..1440.
	rec["window"] = []
	for end_t in [1440,1441]:
		v5_lanes()
		var w := expired()
		var g := place(w,"G1")
		broke(w,g,0)
		World.device(w,g)["repair"] = {"kind":"normal","end_t":end_t,"paid_C":45}
		var t := tri("V05 window: existing repair ends at t=%d" % end_t,w)
		var wide = Ref.new()
		wide.window = 1441
		var xw: Dictionary = wide.step(cat,eco,w.duplicate(true))
		if end_t == 1440:
			eq("V05 sale on window tick 1440 counts",v5_pick(t["row"],["reason","ref_first_sale","forecast_ticks","aid_device"]),
				["waiting_for_existing_capacity",1440,[1440,1440,1440],0])
		else:
			eq("V05 sale on tick 1441 not counted",v5_pick(t["row"],["reason","ref_first_sale","forecast_ticks","aid_device"]),
				["normal_expiry_no_funds",0,[1440,1440,1440],1])
			eq("V05 a 1441 window would see it (the boundary decides)",[wide.last_first_sale,xw["aid_device"]],[1441,0])
		rec["window"].append({"end_t":end_t,"reason":t["row"]["reason"],"forecast_ticks":t["row"]["forecast_ticks"],
			"ref_first_sale":t["row"]["ref_first_sale"],"wide_first_sale":wide.last_first_sale,"aid_device":t["row"]["aid_device"]})
		v5_pure("V05 window %d" % end_t,w)
	# Mid-window entry: the state 100 ticks in is cached, the query from the start still runs to dawn.
	v5_lanes()
	var wn := v5_solar()
	var x: Dictionary = wn.duplicate(true)
	for i in 100:
		Core.step(cat,eco,x)
		Step.automatic(cat,x)
	eq("V05 mid-window: later entry primed",v5c.step(cat,eco,x)["recovery_reason"],"waiting_for_existing_capacity")
	var mid := v5_post(wn)
	for i in 100:
		Core.step(cat,eco,mid)
		Step.automatic(cat,mid)
	ok("V05 mid-window: the state 100 ticks in is cached",v5c.forecast_cache.has(Step.forecast_key(mid)))
	var tm := tri("V05 mid-window cached entry not consulted",wn)
	eq("V05 mid-window: full projection to dawn",v5_pick(tm["row"],["entry_key_cached","cache_hits","forecast_ticks","ref_first_sale","reason"]),
		[false,0,[361,361,361],361,"waiting_for_existing_capacity"])
	v5_pure("V05 night base",v5_night())
	records["V05_boundaries"] = rec

func same3(label: String, a, b, c) -> void:
	same(label+" no-cache",a,b)
	same(label+" no-prune",a,c)

## Session level: one plain Session (its own cached OperatingStep), one with Step use_cache=false and
## one with the reference, same fixture/gap/clocks; offline catch-up, online ticks and readback.
func v05_sessions() -> void:
	records["V05_session"] = []
	var bk := v5_solar(true)
	bk["first_aid_used"] = 1
	var st := expired()
	st["researched"].append("T2-00")
	var sid := place(st,"S1")
	World.device(st,sid)["stock_mE"] = 30000
	var wd := expired()
	var gw := place(wd,"G1")
	broke(wd,gw,0)
	World.device(wd,gw)["repair"] = {"kind":"normal","end_t":1440,"paid_C":45}
	var au := expired("45000000")
	au["researched"].append_array(["T2-00","T2-01"])
	au["fields"][0]["auto_maint"] = true
	broke(au,place(au,"G1"),0)
	var cases := [["night-dawn",v5_night(),400000,3],["solar-dies",v5_solar(true),61000,3],["solar-dies-bankrupt",bk,61000,2],
		["stock-only",st,61000,3],["window-1440",wd,61000,3],["fields",v5_fields(false,"0"),61000,3],["same-tick-auto",au,61000,3]]
	for cs in cases:
		var label: String = "V05 session "+cs[0]
		var u = Step.new()
		u.use_cache = false
		var rf = Ref.new()
		var a = new_session(cs[1],"v05-"+cs[0],cs[2])
		var b = new_session(cs[1],"v05-"+cs[0]+"-nocache",cs[2],u)
		var c = new_session(cs[1],"v05-"+cs[0]+"-ref",cs[2],rf)
		ok(label+" lanes in place",b.operating == u and c.operating == rf and a.operating.use_cache)
		same3(label+" recovered",a,b,c)
		var rec := {"case":label,"gap_ms":cs[2],"state":a.state,"t":a.world["t"],"last_report":a.world["last_report"],
			"first_aid_used":a.world["first_aid_used"],"bankrupt":a.world["bankrupt"],"seq":a.store.seq_hw,"cache_hits":a.operating.cache_hits,
			"forecast_ticks":[a.operating.forecast_ticks,u.forecast_ticks,rf.forecast_ticks],"candidate_ticks":[a.operating.candidate_ticks,u.candidate_ticks,rf.candidate_ticks]}
		for i in cs[3]:
			tick_both([a,b,c])
			same3(label+" online tick "+str(i+1),a,b,c)
		rec["world_sha"] = hash_(a.world)
		rec["reasons"] = [a.last_step.get("recovery_reason"),b.last_step.get("recovery_reason"),c.last_step.get("recovery_reason")]
		var back: Array = []
		for x in [a,b,c]:
			var y = reopen(x)
			back.append(hash_(y.world))
			y.shutdown()
		# shutdown/reopen publishes its own checkpoint, so the readback is compared across the lanes
		eq(label+" readback identical (3 lanes)",back,[back[0],back[0],back[0]])
		rec["readback_sha"] = back
		records["V05_session"].append(rec)
	var by := {}
	for r in records["V05_session"]: by[r["case"]] = r
	eq("V05 session bankrupt at the event tick",[by["V05 session solar-dies-bankrupt"]["state"],by["V05 session solar-dies-bankrupt"]["last_report"]["dropped_ticks"]],["bankrupt",60])
	eq("V05 session solar dies: offline aid",by["V05 session solar-dies"]["first_aid_used"],1)

func forecast_equivalence() -> void:
	records["V05"] = []
	eq("V05 window is one operating day",eco.cycle_s,1440)
	for part in [["matrix",v05_matrix],["scenarios",v05_scenarios],["boundaries",v05_boundaries],["sessions",v05_sessions]]:
		var t0 := Time.get_ticks_usec()
		part[1].call()
		measures["v05_"+part[0]+"_us"] = Time.get_ticks_usec()-t0

func capture(sv: SubViewport, name_: String) -> void:
	if DisplayServer.get_name() == "headless": return
	for i in 4: await process_frame
	await RenderingServer.frame_post_draw
	sv.get_texture().get_image().save_png(screens.path_join(name_+".png"))

func ui() -> void:
	var w := base()
	w["researched"].append("T1-01")
	s = new_session(w,"ui")
	var dir: String = s.root
	s.shutdown()
	var sv := SubViewport.new()
	sv.size = Vector2i(1280,720)
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(sv)
	var m = Main.new()
	m.autostart = false
	sv.add_child(m)
	m.set_process(false)
	m.session_hook = func(ns):
		ns.wall_clock = func():return wall
		ns.mono_clock = func():return mono
	m.boot(PackedStringArray(["--verification-dir="+dir,"--theme=day"]))
	m._process(0)
	m.h_select(1)
	ok("upgrade button enabled",m.panel.upgrade_btn.visible and not m.panel.upgrade_btn.disabled)
	var before := hash_(m.session.world)
	m.panel.upgrade_btn.pressed.emit()
	ok("upgrade confirmation",m.confirm.visible and m.confirm.info.text.contains("仅升级 #1"))
	m.confirm.close()
	eq("upgrade cancel no transaction",hash_(m.session.world),before)
	m.panel.upgrade_btn.pressed.emit()
	await capture(sv,"01-upgrade-confirm")
	m.confirm.ok_btn.pressed.emit()
	eq("upgrade UI saved",m.session.world["devices"][0]["level"],1)
	ok("confirm closed after first confirm",not m.confirm.visible)
	eq("upgrade UI notice",m.notice,"本座升级已保存")
	var ui_coins: String = m.session.world["coins_uC"]
	var ui_seq: int = m.session.store.seq_hw
	var stale: Dictionary = m.session.submit("upgrade",[1,0])
	eq("UI stale L0 resubmit rejected",[stale["ok"],stale["reasons"]],[false,[rr("LEVEL_CHANGED",1)]])
	eq("UI stale resubmit no charge no save",[m.session.world["coins_uC"],m.session.store.seq_hw],[ui_coins,ui_seq])
	records["V01_ui"] = {"notice":str(m.notice),"confirm_visible_after":m.confirm.visible,
		"coins_after_first_uC":ui_coins,"stale_reasons":stale["reasons"],"seq_unchanged":m.session.store.seq_hw == ui_seq}
	await capture(sv,"02-upgraded-unit")
	m.h_select(3)
	await capture(sv,"03-normal-no-marks")
	ok("idle availability hidden",not m.view.build_mode and not m._hover_text(Vector2i(9,9)).contains("可建"))
	m.input.begin_build("C1")
	ok("build availability shown",m.view.build_mode and m._hover_text(Vector2i(9,9)).contains("可建"))
	await capture(sv,"04-build-marks")
	m.input.end_build()
	ok("exit build availability hidden",not m.view.build_mode)
	m.h_select(3)
	m.input.begin_key_move()
	ok("move not building availability",not m.view.build_mode)
	await capture(sv,"05-move-no-marks")
	m.input.cancel()
	m.set_ui_scale(1.5)
	m._refresh()
	for i in 4: await process_frame
	ok("150 percent upgrade button fits",Rect2(0,0,1280,720).encloses(m.panel.upgrade_btn.get_global_rect()))
	await capture(sv,"06-upgrade-150")
	sv.free()
	for event in ["aid","bankrupt"]:
		var initial := expired()
		if event == "bankrupt": initial["first_aid_used"] = 1
		var event_dir := scratch.path_join("ui-"+event)
		DirAccess.make_dir_recursive_absolute(event_dir)
		var store = Store.new(cat,event_dir)
		store.open()
		store.commit(initial)
		store.close()
		wall = initial["wall_consumed_ms"]+61000
		sv = SubViewport.new()
		sv.size = Vector2i(1280,720)
		sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		root.add_child(sv)
		m = Main.new()
		m.autostart = false
		sv.add_child(m)
		m.set_process(false)
		m.session_hook = func(ns):
			ns.wall_clock = func():return wall
			ns.mono_clock = func():return mono
		m.boot(PackedStringArray(["--verification-dir="+event_dir,"--theme=day"]))
		while m.session.state == "recovering": m._process(0)
		m._process(0)
		if event == "aid":
			ok("offline aid card",m.recovery_results.visible and m.recovery_results.info.text.contains("救助 1 次"))
			await capture(sv,"07-aid-offline")
		else:
			eq("UI bankrupt state",m.session.state,"bankrupt")
			ok("bankrupt report view enabled",not m.recovery_btn.disabled)
			m.recovery_btn.pressed.emit()
			ok("bankrupt dropped result visible",m.recovery_results.info.text.contains("破产 是") and m.recovery_results.info.text.contains("未计入 60 秒"))
			await capture(sv,"08-bankrupt-result")
			m.recovery_results.close()
			m._open_new_round()
			ok("bankrupt new round confirmation",m.confirm.visible and m.confirm.info.text.contains("本轮已破产"))
			await capture(sv,"09-bankrupt-new-round")
		sv.free()

func short_arg(reasons: Array) -> Variant:
	for x in reasons:
		if x["code"] == "COINS_SHORT": return x["arg"]
	return null

## FT05-IR-01: every int64 balance World.validate accepts (no new load bound). Expected values are
## hand-computed literals, not Dec output: grant = 45000000 - coins; ceil_c = ceil(-coins / 10^6).
## grant "" = not representable in int64, so the aid step must fail (§9.5) and nothing is published.
## -9223372036809775809 = -2^63 + fee - 1: the old projection's coins - fee wrapped to INT64_MAX.
## Offline column: the catch-up report carries the batch's net coin change (here exactly -coins)
## under the existing bound |v| <= World.MONEY_ABS = 2^62 (FT02 report money "绝对值有界"). A
## representable grant whose net change is past 2^62 is likewise refused before the batch commit
## ("report"); -2^62 / -2^62-1 pin that edge. "grant" = refused in the step itself.
func money_bounds() -> void:
	records["IR01"] = []
	var lo: int = -Dec.INT64_MAX - 1
	for row in [[0,0],[999999,0],[1000000,1],[-1,-1],[-1000000,-1],[-1000001,-2],[Dec.INT64_MAX,9223372036854],[lo,-9223372036855]]:
		eq("IR01 coins_floor_C "+str(row[0]),Dec.coins_floor_C(row[0]),row[1])
	for row in [[45000000,1,45],[45000000,44000001,1],[45000000,-1,46],[1,0,1],[0,lo,9223372036855],[Dec.INT64_MAX,lo,18446744073710],[45000000,45000000,0]]:
		eq("IR01 short_C %d %d" % [row[0],row[1]],Dec.short_C(row[0],row[1]),row[2])
	var fee_uC: int = Commands.repair_quote(cat,expired()["devices"][0])["fee_C"]*Dec.UC_PER_C
	eq("IR01 fixture fee is the literal 45 C",fee_uC,45000000)
	var cases := [
		["0","45000000","45",0,"ready"],
		["-1","45000001","45.000001",1,"ready"],
		["-4611686018427387904","4611686018472387904","4611686018472.387904",4611686018428,"ready"],
		["-4611686018427387905","4611686018472387905","4611686018472.387905",4611686018428,"report"],
		["-9223372036000000000","9223372036045000000","9223372036045",9223372036000,"report"],
		["-9223372036809775807","9223372036854775807","9223372036854.775807",9223372036810,"report"],
		["-9223372036809775808","","",9223372036810,"grant"],
		["-9223372036809775809","","",9223372036810,"grant"],
		["-9223372036854775808","","",9223372036855,"grant"]]
	var engine = Step.new()
	var i := 0
	for cs in cases:
		var money: String = cs[0]
		var w := expired(money)
		var rec := {"coins_uC":money,"expect_grant":cs[1]}
		ok("IR01 input legal "+money,World.validate(cat,w).is_empty(),World.validate(cat,w))
		eq("IR01 codec valid "+money,Codec.decode(cat,Codec.envelope_bytes(w))["kind"],"valid")
		# Projection: after the hypothetical grant the money is 0 for every input <= 0.
		var h := hash_(w)
		var probe: Dictionary = engine.repair_probe(cat,eco,w,1)
		eq("IR01 projection same as zero money "+money,probe,{"ok":true,"eligible":true})
		eq("IR01 projection pure "+money,hash_(w),h)
		rec["projection"] = probe
		# Shortfalls: every COINS_SHORT expression, exact and nonnegative.
		var healthy := base()
		healthy["coins_uC"] = money
		healthy["researched"].append("T1-01")
		var up_C: int = cat.kinds["G1"]["upgrade_C"][0]
		var eid: String = cat.fields["F01"]["expansions"][0]
		var shorts := {
			"upgrade":[short_arg(Commands.upgrade_reasons(cat,healthy,1,0)),up_C+cs[3]],
			"build":[short_arg(Commands.build(cat,healthy,"F01","G1",0,0,0)["reasons"]),cat.kinds["G1"]["purchase_C"]+cs[3]],
			"expansion":[short_arg(Commands.expansion_reasons(cat,healthy,"F01",eid)),cat.expansions[eid]["cost_C"]+cs[3]],
			"repair":[short_arg(Commands.repair_reasons(cat,w,1,"normal_expired")),45+cs[3]]}
		for k in shorts:
			eq("IR01 %s COINS_SHORT %s" % [k,money],shorts[k][0],shorts[k][1])
		eq("IR01 dialog have/fee text agrees "+money,45-Dec.coins_floor_C(World.coins_uC(w)),shorts["repair"][1])
		rec["shortfalls"] = shorts
		# Pure aid step on a private candidate.
		var c := w.duplicate(true)
		var r: Dictionary = engine.step(cat,eco,c)
		rec["step_ok"] = r["ok"]
		rec["step_errors"] = r["errors"]
		if cs[1] != "":
			ok("IR01 aid step ok "+money,r["ok"],r["errors"])
			eq("IR01 exact grant "+money,str(r["aid_grant_uC"]),cs[1])
			ok("IR01 grant positive "+money,r["aid_grant_uC"] > 0)
			eq("IR01 aid paid, balance 0 "+money,[c["coins_uC"],c["first_aid_used"],r["first_aid"]],["0",1,1])
			eq("IR01 aid output legal "+money,World.validate(cat,c),[])
			eq("IR01 grant display "+money,Feedback.amount(r["aid_grant_uC"],6),cs[2])
			rec["grant_uC"] = str(r["aid_grant_uC"])
		else:
			ok("IR01 aid refused, no wrap "+money,not r["ok"] and r["errors"].size() == 1 and str(r["errors"][0]).begins_with("aid grant "),r["errors"])
		# Real Store/Session, online tick: a refused grant halts with memory and disk unchanged.
		var ns = new_session(w,"ir01-online-%d" % i)
		var seq0: int = ns.last_saved_seq
		var h0 := hash_(ns.world)
		wall += 1000
		mono += 1000000
		ns.frame()
		var srow := {"state":ns.state,"message":ns.message,"coins_uC":ns.world["coins_uC"],"first_aid_used":ns.world["first_aid_used"],"seq":ns.last_saved_seq}
		if cs[1] != "":
			eq("IR01 online aid committed "+money,[ns.state,ns.world["coins_uC"],ns.world["first_aid_used"],ns.last_saved_seq],["ready","0",1,seq0+1])
			eq("IR01 online grant "+money,str(ns.last_step.get("aid_grant_uC")),cs[1])
			ns.shutdown()
		else:
			eq("IR01 online halted, not published "+money,[ns.state,hash_(ns.world),ns.last_saved_seq],["halted",h0,seq0])
			ok("IR01 online halt reason "+money,ns.message.contains("aid grant"),ns.message)
			eq("IR01 nothing to retry "+money,ns.retry()["reasons"],[rr("NOTHING_TO_RETRY")])
			ns.shutdown()
			wall = w["wall_consumed_ms"]
			mono = 1000000
			var back = open_dir(ns.root)
			eq("IR01 reopen keeps original generation "+money,[back.state,hash_(back.world),back.last_saved_seq],["ready",h0,seq0])
			srow["reopen"] = {"state":back.state,"coins_uC":back.world["coins_uC"],"seq":back.last_saved_seq}
			back.shutdown()
		rec["online"] = srow
		# Offline batch (3 s): C0 is committed first, then the same step runs in the batch.
		var nb = new_session(w,"ir01-offline-%d" % i,3000)
		var orow := {"expect":cs[4],"state":nb.state,"message":nb.message,"coins_uC":nb.world["coins_uC"],"first_aid_used":nb.world["first_aid_used"],"seq":nb.last_saved_seq}
		if cs[4] == "ready":
			eq("IR01 offline aid "+money,[nb.state,nb.world["coins_uC"],nb.world["first_aid_used"],nb.world["catchup"]],["ready","0",1,null])
			# net change = 0 - coins: the literal input without its sign
			eq("IR01 offline report net coins "+money,nb.world["last_report"]["coins_uC"],money.trim_prefix("-"))
			orow["report_coins_uC"] = nb.world["last_report"]["coins_uC"]
			nb.shutdown()
		else:
			var seq1: int = nb.last_saved_seq
			eq("IR01 offline halted before batch commit "+money,[nb.state,nb.world["coins_uC"],nb.world["first_aid_used"],nb.world["catchup"] != null],["halted",money,0,true])
			var why: String = "aid grant" if cs[4] == "grant" else "coins_uC"
			ok("IR01 offline halt reason %s %s" % [cs[4],money],nb.message.contains(why) and (cs[4] == "grant" or nb.message.contains("range")),nb.message)
			nb.shutdown()
			var again = open_dir(nb.root)
			eq("IR01 offline reopen same refusal, no new generation "+money,[again.state,again.last_saved_seq,again.world["coins_uC"]],["halted",seq1,money])
			again.shutdown()
		rec["offline"] = orow
		records["IR01"].append(rec)
		i += 1

func run() -> void:
	cat = Catalog.load_dir()["catalog"]
	eco = Econ.load_dir()["eco"]
	DirAccess.make_dir_recursive_absolute(scratch)
	DirAccess.make_dir_recursive_absolute(screens)
	upgrades()
	effects()
	maintenance()
	recovery()
	money_bounds()
	sessions()
	transactions_v06()
	rounds_v06()
	reconcile_v07()
	cache_lifecycle()
	forecast_equivalence()
	await ui()
	var fails := results.filter(func(r):return not r["ok"]).size()
	var f := FileAccess.open(out,FileAccess.WRITE)
	f.store_string(JSON.stringify({"runner":"ft05_runner.gd","checks":results.size(),"failures":fails,"measurements":measures,"records":records,"results":results},"  "))
	f.close()
	print("FT05 checks=%d failures=%d measures=%s" % [results.size(),fails,str(measures)])
	quit(0 if fails == 0 else 1)
