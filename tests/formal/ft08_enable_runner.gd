extends "res://tests/formal/ft07_session_runner.gd"
## FT08 adopted §3/13. Real Commands/Session/store, verified dirs only; later FT06 natural-route
## integration is separate from these explicitly constructed late-tech fixtures.
const Seed = preload("res://tests/formal/ft03_make_save.gd")


func _initialize() -> void:
	var out := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
		if a.begins_with("--scratch="): scratch = a.substr(10)
	var t0 := Time.get_ticks_msec()
	if not scratch.is_absolute_path():
		ok("absolute scratch", false)
		_finish(out, t0)
		return
	cat = Catalog.load_dir()["catalog"]
	eco = Econ.load_dir()["eco"]
	activation_model()
	activation_session()
	activation_faults()
	activation_queue()
	_finish(out, t0)


func activation_world() -> Dictionary:
	var w: Dictionary = Seed.build_world(cat, "layout", A0)
	w["researched"] = Seed.closure(cat, ["T2-00"])
	w["coins_uC"] = "5000000000"
	return w


func activation_model() -> void:
	begin("enable-model")
	var w := World.new_world(cat, A0)
	w["coins_uC"] = "0"
	var before: Dictionary = w.duplicate(true)
	eq("missing tech and funding together", codes(Commands.field_enable_reasons(cat,w,"F02")), ["TECH_MISSING","COINS_SHORT"])
	var refused: Dictionary = Commands.enable_field(cat,w,"F02")
	eq("refused returns original world", refused["world"], before)
	eq("caller unchanged", w, before)
	eq("unknown field only", codes(Commands.field_enable_reasons(cat,w,"F99")), ["UNKNOWN_FIELD"])
	eq("no numeric field coercion", codes(Commands.field_enable_reasons(cat,w,2)), ["UNKNOWN_FIELD"])
	for fid in cat.field_order.slice(1):
		w = activation_world()
		w["researched"] = Seed.closure(cat,[cat.fields[fid]["unlock"]])
		w["coins_uC"] = "1000000000000"
		before = w.duplicate(true)
		var r: Dictionary = Commands.enable_field(cat,w,fid)
		ok(fid+" enables",r["ok"],r["reasons"])
		var expected: Dictionary = before.duplicate(true)
		expected["coins_uC"] = str(World.coins_uC(before)-cat.fields[fid]["activation_C"]*U)
		World.field_rec(expected,fid)["enabled"] = true
		World.field_rec(expected,fid)["field_rev"] += 1
		eq(fid+" only specified fields change",r["world"],expected)
		eq(fid+" original retained",w,before)
		eq(fid+" validates",World.validate(cat,r["world"]),[])
		eq(fid+" repeat does not charge",codes(Commands.enable_field(cat,r["world"],fid)["reasons"]),["ALREADY_ENABLED"])
	w = activation_world()
	World.field_rec(w,"F02")["field_rev"] = Dec.MAX_JSON_INT
	eq("revision boundary refused",codes(Commands.enable_field(cat,w,"F02")["reasons"]),["REV_EXHAUSTED"])


func activation_session() -> void:
	begin("enable-session")
	var untrusted = Session.new()
	var empty: Dictionary = untrusted.field_enable_quote("F02")
	eq("no trusted source",codes(empty["reasons"]),["NO_TRUSTED_WORLD"])
	eq("unknown balance is null",empty["coins_uC"],null)
	var d := seed_dir("enable-main",activation_world())
	var s = open(d)
	var disk := gens_bytes(d)
	var w0: Dictionary = s.world.duplicate(true)
	var q: Dictionary = s.field_enable_quote("F02")
	ok("eligible quote",q["ok"],q["reasons"])
	var keyset: Array = q.keys(); keyset.sort()
	var want := ["ok","reasons","fid","enabled","fee_C","initial_cells","initial_cell_count","required_tech","missing_tech","coins_uC","catalog_identity"]; want.sort()
	eq("exact quote keys",keyset,want)
	eq("F02 original fee",q["fee_C"],2000)
	eq("F02 exact initial cell count",q["initial_cell_count"],64)
	eq("F02 first cell",q["initial_cells"][0],{"x":1,"y":4})
	var cells: Array = []
	for y in cat.fields["F02"]["h"]:
		for x in cat.fields["F02"]["w"]:
			if String(cat.fields["F02"]["rows"][y]).substr(x,1)=="0": cells.append({"x":x,"y":y})
	eq("cells exact and y/x ordered",q["initial_cells"],cells)
	eq("catalog identity",q["catalog_identity"],{"contract_version":Catalog.CONTENT_ID,"sha256":Catalog.FILE_SHA})
	q["initial_cells"][0]["x"] = 999
	q["catalog_identity"]["sha256"]["fields.json"] = "bad"
	eq("returned cells cannot mutate next quote",s.field_enable_quote("F02")["initial_cells"],cells)
	eq("returned identity cannot mutate cache",s.field_enable_quote("F02")["catalog_identity"]["sha256"],Catalog.FILE_SHA)
	eq("queries no world change",s.world,w0)
	eq("queries no disk change",gens_bytes(d),disk)
	var bad: Dictionary = s.field_enable_quote("F99")
	eq("unknown quote reasons",codes(bad["reasons"]),["UNKNOWN_FIELD"])
	eq("unknown quote data",[bad["fid"],bad["fee_C"],bad["initial_cells"],bad["initial_cell_count"]],[null,null,[],0])
	ok("real activation",s.submit("enable_field",["F02"])["ok"])
	eq("actual cost and no tick",[s.world["coins_uC"],s.world["t"]],["3000000000",0])
	eq("repeat rejected",codes(s.submit("enable_field",["F02"])["reasons"]),["ALREADY_ENABLED"])
	crash(s)
	s = open(d)
	eq("reopened enabled and paid once",[World.field_rec(s.world,"F02")["enabled"],s.world["coins_uC"]],[true,"3000000000"])
	for state_ in ["recovering","halted","readonly","bankrupt"]:
		s._to(state_,"fixture gate")
		eq(state_+" rejects submit",codes(s.submit("enable_field",["F03"])["reasons"]),["READ_ONLY" if state_=="readonly" else state_.to_upper()])
		ok(state_+" quote explains refusal",not s.field_enable_quote("F03")["ok"])
	crash(s)


func activation_faults() -> void:
	for f in [{"write":true},{"readback":true},{"rename":"absent"}]:
		begin("enable-fault-"+str(f))
		var d := seed_dir("enable-fault-"+str(results.size()),activation_world())
		var s = open(d)
		var before: Dictionary = s.world.duplicate(true)
		s.store.fault = f
		eq("failed activation",codes(s.submit("enable_field",["F02"])["reasons"]),["SAVE_FAILED"])
		eq("no published half enable",s.world,before)
		var candidate: Dictionary = s.pending.duplicate(true)
		ok("pending has one activation",World.field_rec(candidate,"F02")["enabled"])
		ok("still fails retry",not s.retry()["ok"])
		eq("same candidate preserved",s.pending,candidate)
		s.store.fault = {}
		ok("retry commits",s.retry()["ok"])
		eq("retry paid once",s.world["coins_uC"],"3000000000")
		crash(s)
		s = open(d)
		eq("reopen after retry",[World.field_rec(s.world,"F02")["enabled"],s.world["coins_uC"]],[true,"3000000000"])
		crash(s)


func activation_queue() -> void:
	begin("enable-fifo")
	var d := seed_dir("enable-queue",activation_world())
	var s = open(d)
	s._begin_online()
	for i in 16:
		var r: Dictionary = s.submit("enable_field",["F02"])
		eq("integer queue identity "+str(i),r.get("queued"),i+1)
	eq("full queue",codes(s.submit("enable_field",["F02"])["reasons"]),["QUEUE_FULL"])
	s._online_done(s.operating.advance(Session.FAR_US))
	var have: int = World.coins_uC(s.world)
	for i in 16: s.frame()
	var rs: Array = s.take_command_results()
	eq("all queued results delivered",rs.size(),16)
	for i in rs.size():
		eq("FIFO id "+str(i),rs[i]["id"],i+1)
		if i==0: ok("first enables",rs[i]["result"]["ok"])
		else: eq("duplicate rejected "+str(i),codes(rs[i]["result"]["reasons"]),["ALREADY_ENABLED"])
	eq("only one queue charge",World.coins_uC(s.world),have-2000*U)
	crash(s)
