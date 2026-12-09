extends SceneTree
## FT05 V03: the archived M1 verification generations (evidence/m1/run-20261015T093548Z/package/
## real-recovery/save, committed in 4ea6900, hashes in that run's SHA256SUMS) are copied read-only by
## the driver into <run>/inputs and hash-checked; this runner only ever works on further copies.
## One mode per process:
##   load   - decode identity of world-3/4/5; resume of the persisted M1 job 2; real-clock capped
##            catch-up; on the M1 world through the main scene: research, upgrade (panel button),
##            run to expiry, repair (panel button), pause, auto-maintenance gate; unsaved tail; full
##            exit (Main._exit_tree -> Session.shutdown).
##   reopen - a different process reopens the exited directory (controlled 30.5 s gap).
##   reject - future / rules / content / catalog variants derived from the M1 world-5 bytes, above
##            the M1 generations and alone; nothing is migrated, quarantined, rewritten or cleared.
##            Contrast: the real p4 payload re-wrapped in the two shapes the codec treats as demo.
##   demo   - the real archived p3/p4 demo saves, bytes unchanged, against FT-02 §1.2 (observed
##            behaviour recorded beside each check).
## Clocks are controlled except in the real-clock catch-up. Actions use Session.submit and the panel
## buttons' pressed signals: no native mouse/keyboard (V08), no rich new save in place of the M1 one.
const Catalog = preload("res://src/formal/content/catalog.gd")
const Econ = preload("res://src/formal/model/econ.gd")
const World = preload("res://src/formal/model/world.gd")
const Commands = preload("res://src/formal/model/commands.gd")
const Tech = preload("res://src/formal/model/tech.gd")
const Step = preload("res://src/formal/model/operating_step.gd")
const ProgressV03 = preload("res://src/formal/model/progress.gd")
const Dec = preload("res://src/formal/model/dec.gd")
const Codec = preload("res://src/formal/save/codec.gd")
const Store = preload("res://src/formal/save/world_store.gd")
const Session = preload("res://src/formal/session/session.gd")
const Main = preload("res://src/formal/formal_main.gd")
const M1_SHA := {"world-3.json":"596cefbc200c995075aa74dcfe959df9be492b459085ee2650fa1c967cee7255",
	"world-4.json":"4c12b8722f50b1691f9c5cb71f97ef2359aa9dc72acc2bab1c427bc5a5193668",
	"world-5.json":"b9e0847931e1ca659e8d52ed186fc455301f8eb53002f9bb3b8f6526290e3476"}
const M1_ALL := ["world-3.json","world-4.json","world-5.json"]
const META := ["seq","wall_consumed_ms","catchup","last_report","next_job"]
const URP := 1000000
var cat
var eco
var mode := ""
var inputs := ""
var prev := ""
var scratch := ""
var out := ""
var screens := ""
var results: Array = []
var records := {}
var wall := 0
var mono := 1000000
var sv: SubViewport = null
var m = null

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--scratch="): scratch = a.substr(10)
		if a.begins_with("--out="): out = a.substr(6)
		if a.begins_with("--screens="): screens = a.substr(10)
		if a.begins_with("--v03-mode="): mode = a.substr(11)
		if a.begins_with("--inputs="): inputs = a.substr(9)
		if a.begins_with("--prev="): prev = a.substr(7)
	call_deferred("run")

func ok(label: String, pass_: bool, detail = "") -> void:
	results.append({"name":label,"ok":pass_,"detail":str(detail) if not pass_ else ""})
	if not pass_: print("FAIL ",label," :: ",detail)

func eq(label: String, a, b) -> void: ok(label,a == b,[a,b])
func rr(code: String, arg = null) -> Dictionary: return {"code":code,"arg":arg}

func econ(w: Dictionary) -> String:
	var c: Dictionary = w.duplicate(true)
	for k in META: c.erase(k)
	return Codec.payload_text(c)

## n OperatingStep ticks on a copy: no session, store or anchor; stops at bankruptcy.
## FT-06 (FT-04/05 reference migration): each step also gets its one progress call with that step's report
## and the world as it was before the step, as the Session does (ft05_runner.gd mref()).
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
		if not ProgressV03.advance_candidate(cat,before,c,{"kind":"tick","report":r})["ok"]:
			ok("model reference progress",false,c["t"])
			break
	return c

## rel path -> sha256 of every file below dir (sub-directories included).
func tree(dir: String, rel := "") -> Dictionary:
	var here := dir if rel == "" else dir.path_join(rel)
	var res := {}
	var d := DirAccess.open(here)
	if d == null: return res
	for f in d.get_files(): res[f if rel == "" else rel.path_join(f)] = FileAccess.get_sha256(here.path_join(f))
	for sd in d.get_directories(): res.merge(tree(dir,sd if rel == "" else rel.path_join(sd)))
	return res

func names(t: Dictionary) -> Array:
	var k := t.keys()
	k.sort()
	return k

func without_lock(t: Dictionary) -> Dictionary:
	var c := {}
	for k in t:
		if not str(k).begins_with("writer.lock/"): c[k] = t[k]
	return c

func put(path: String, b: PackedByteArray) -> void:
	var f := FileAccess.open(path,FileAccess.WRITE)
	f.store_buffer(b)
	f.close()

func m1_path(n: String) -> String: return inputs.path_join("m1").path_join(n)

## Copies archived M1 generations into a fresh scratch directory, each copy hash-checked.
func seed_dir(name_: String, files: Array) -> String:
	var d := scratch.path_join(name_)
	DirAccess.make_dir_recursive_absolute(d)
	for n in files:
		put(d.path_join(n),FileAccess.get_file_as_bytes(m1_path(n)))
		eq("V03 %s: copy of %s byte-identical to the M1 archive" % [name_,n],FileAccess.get_sha256(d.path_join(n)),M1_SHA[n])
	return d

func archived(n: String) -> Dictionary:
	var b := FileAccess.get_file_as_bytes(m1_path(n))
	var env = JSON.parse_string(b.get_string_from_utf8())
	return {"bytes":b,"payload":env["payload"],"dec":Codec.decode(cat,b)}

func newest(d: String) -> String:
	var best := -1
	for n in DirAccess.get_files_at(d):
		var s := Store.name_seq(n)
		if n == "world-%d.json" % s and Codec.decode(cat,FileAccess.get_file_as_bytes(d.path_join(n)))["kind"] == "valid":
			best = maxi(best,s)
	return "world-%d.json" % best

func owner_pid(d: String) -> int:
	var o = JSON.parse_string(FileAccess.get_file_as_string(d.path_join("writer.lock/owner.json")))
	return int(o["pid"]) if typeof(o) == TYPE_DICTIONARY else -1

func session_at(d: String):
	var s = Session.new()
	s.wall_clock = func():return wall
	s.mono_clock = func():return mono
	s.start(PackedStringArray(["--verification-dir="+d]))
	while s.state == "recovering": s.frame()
	return s

## The real formal main scene in a window-sized SubViewport, session clocks pinned.
func mount(d: String) -> void:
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
	m.boot(PackedStringArray(["--verification-dir="+d,"--theme=day"]))
	while m.session.state == "recovering": m._process(0)
	m._process(0)

## Full exit: freeing the viewport runs Main._exit_tree -> Session.shutdown (exit commit, lock release).
func unmount() -> void:
	sv.free()
	sv = null
	m = null

func tick(n: int) -> void:
	for i in n:
		wall += 1000
		mono += 1000000
		m._process(0)

func inputs_intact(tag: String) -> void:
	for n in M1_ALL:
		eq("V03 %s: input %s still equals the M1 archive hash" % [tag,n],FileAccess.get_sha256(m1_path(n)),M1_SHA[n])

## FT-06 approved migration: compare every payload column except the three progress containers.
## Unlike econ(), this preserves seq, anchor, job and reports as well as all economic state.
func economic_payload(w: Dictionary) -> String:
	var c: Dictionary = w.duplicate(true)
	c.erase("achievements")
	c.erase("tutorial")
	for f in c["fields"]: f.erase("ach")
	return Codec.payload_text(c)

func resume_progress(w: Dictionary, label: String) -> void:
	eq(label+" progress v1",ProgressV03.classify(cat,w),"v1")
	eq(label+" world valid",World.validate(cat,w),[])
	eq(label+" A01 only",w["achievements"],{"v":1,"earned":["A01"]})
	# Archived job 2 runs 17 selling ticks (20,400,000 uC); sale saturates at 1,000,000.
	# No F02 sale, layout event or repair is present in this interval. G1 surplus is wasted.
	# F01 generates and sells (connected, no waste) every one of those 17 ticks, so
	# progress.gd:_count_streaks increments a04_streak by 1 per tick -> 17 (FT-06 2026-10-27 V03
	# model-reference parity fix, authorized incremental r4; no other field ran a tick).
	for f in w["fields"]:
		var expected := ProgressV03.default_field_ach(1)
		if f["id"] == "F01":
			expected["sale_uC"] = "1000000"
			expected["a02_sold"] = true
			expected["a04_streak"] = 17
		eq(label+" "+f["id"]+" exact ach",f["ach"],expected)

# ------------------------------------------------------------------ load (process A)

func load_mode() -> void:
	records["decode"] = []
	for n in M1_ALL:
		var a := archived(n)
		eq("V03 input %s equals M1 SHA256SUMS" % n,FileAccess.get_sha256(m1_path(n)),M1_SHA[n])
		eq("V03 %s decodes valid under the FT05 build" % n,a["dec"]["kind"],"valid")
		if a["dec"]["kind"] != "valid": continue
		var w: Dictionary = a["dec"]["world"]
		eq("V03 %s identity is the current schema/rules/content/catalog" % n,
			[w["format"],w["schema"],w["rules"],w["content"],w["catalog_sha256"]],
			[World.FORMAT,World.SCHEMA,World.RULES,Catalog.CONTENT_ID,cat.catalog_sha256])
		eq("V03 %s payload re-encodes byte-identical" % n,Codec.payload_text(w),a["payload"])
		eq("V03 %s envelope re-encodes byte-identical" % n,Codec.envelope_bytes(w),a["bytes"])
		ok("V03 %s legal under FT05 validate" % n,World.validate(cat,w).is_empty(),World.validate(cat,w))
		records["decode"].append({"file":n,"sha256":M1_SHA[n],"seq":w["seq"],"t":w["t"],"catchup":w["catchup"],
			"coins_uC":w["coins_uC"],"researched":w["researched"],"anchor_ms":w["wall_consumed_ms"]})
	var w5: Dictionary = archived("world-5.json")["dec"]["world"]
	var p5: String = archived("world-5.json")["payload"]
	var a5: int = w5["wall_consumed_ms"]

	# M1 crashed before world-5: the FT05 build finishes the persisted job 2 of world-4.
	var d := seed_dir("resume-job2",["world-3.json","world-4.json"])
	wall = a5
	mono = 1000000
	var s = session_at(d)
	eq("V03 resume job 2: loaded, ready, no notes",[s.state,s.message,s.notes],["ready","已加载存档",[]])
	var saved := Codec.decode(cat,FileAccess.get_file_as_bytes(d.path_join("world-5.json")))
	eq("V03 resume job 2: committed world-5 decodes",saved["kind"],"valid")
	if saved["kind"] == "valid":
		eq("V03 resume job 2: committed economic payload equals M1 world-5",economic_payload(saved["world"]),economic_payload(w5))
		eq("V03 resume job 2: committed full payload equals memory",Codec.payload_text(saved["world"]),Codec.payload_text(s.world))
		resume_progress(saved["world"],"V03 resume job 2 saved")
	eq("V03 resume job 2: memory economic payload equals M1 world-5",economic_payload(s.world),economic_payload(w5))
	resume_progress(s.world,"V03 resume job 2 memory")
	s.shutdown()
	eq("V03 resume job 2: files after exit",names(tree(d)),M1_ALL)
	records["resume_job2"] = {"files":tree(d),"report":s.world["last_report"]}

	# Real wall clock: the archived anchor is far behind now, so C0 credits the 8 h cap and truncates.
	d = seed_dir("real-clock",M1_ALL)
	var t0 := Store._now_ms()
	var rs = Session.new()
	rs.start(PackedStringArray(["--verification-dir="+d]))
	while rs.state == "recovering": rs.frame()
	var t1 := Store._now_ms()
	var reps: Array = []
	for ep in rs.take_recoveries(): reps.append_array(ep)
	var cap := World.cap_s(cat,w5["researched"])*1000
	var ticks := 0
	var trunc := 0
	for r in reps:
		ticks += r["ticks"]
		trunc += r["trunc_ms"]
	ok("V03 real clock: at least one committed job",not reps.is_empty(),reps)
	if not reps.is_empty():
		var r0: Dictionary = reps[0]
		eq("V03 real clock: first job is job 3, credited the 8 h cap, nothing dropped",
			[r0["job"],r0["credit_ms"],r0["ticks"],r0["dropped_ticks"]],[3,cap,cap/1000,0])
		ok("V03 real clock: truncation = gap at C0 - cap",r0["trunc_ms"] >= t0-a5-cap and r0["trunc_ms"] <= t1-a5-cap,[r0["trunc_ms"],t0-a5-cap,t1-a5-cap])
	eq("V03 real clock: state after catch-up",rs.state,"ready")
	eq("V03 real clock: economy equals the pure model over every credited tick",econ(rs.world),econ(mref(w5,ticks)))
	eq("V03 real clock: t and anchor",[rs.world["t"],rs.world["wall_consumed_ms"]],[w5["t"]+ticks,a5+trunc+ticks*1000])
	ok("V03 real clock: anchor not ahead of now",rs.world["wall_consumed_ms"] <= t1,[rs.world["wall_consumed_ms"],t1])
	records["real_clock"] = {"open_wall_ms":t0,"ready_wall_ms":t1,"archived_anchor_ms":a5,"cap_ms":cap,
		"reports":reps,"t":rs.world["t"],"anchor_ms":rs.world["wall_consumed_ms"],"g1":World.device(rs.world,1)}
	rs.shutdown()

	# The M1 world in the main scene: research, upgrade, run to expiry, repair, pause, gate, exit.
	d = seed_dir("m1-play",M1_ALL)
	wall = a5
	mono = 1000000
	mount(d)
	s = m.session
	eq("V03 play: loaded, ready, no notes",[s.state,s.message,s.notes],["ready","已加载存档",[]])
	eq("V03 play: memory equals the archived world-5 payload",Codec.payload_text(s.world),p5)
	eq("V03 play: open wrote nothing",names(tree(d)),M1_ALL+["writer.lock/owner.json"])
	eq("V03 play: lock owned by this process",owner_pid(d),OS.get_process_id())
	var sh: Dictionary = w5.duplicate(true)
	var steps: Array = []
	var r: Dictionary = s.submit("priority",["F01","research"])
	ok("V03 play: research priority accepted",r["ok"],r)
	var sh_pre_prio1: Dictionary = sh
	sh = Commands.set_priority(sh,"F01","research")["world"]
	ok("V03 play: model research-priority progress",ProgressV03.advance_candidate(cat,sh_pre_prio1,sh,{"kind":"command","cmd":"priority"})["ok"])
	var n := 0
	while Dec.parse(sh["rp_uRP"])["v"] < 120*URP and n < 2000:
		sh = mref(sh,1)
		n += 1
	tick(n)
	eq("V03 play: %d research-priority ticks equal the model" % n,econ(s.world),econ(sh))
	steps.append({"step":"research priority","ticks":n,"t":s.world["t"],"rp_uRP":s.world["rp_uRP"],"coins_uC":s.world["coins_uC"]})
	r = s.submit("research",["T1-01"])
	ok("V03 play: T1-01 researched",r["ok"],r)
	var sh_pre_research: Dictionary = sh
	sh = Tech.research(cat,sh,"T1-01")["world"]
	ok("V03 play: model research progress",ProgressV03.advance_candidate(cat,sh_pre_research,sh,{"kind":"command","cmd":"research"})["ok"])
	eq("V03 play: research equals the model",econ(s.world),econ(sh))
	m.h_select(1)
	ok("V03 play: upgrade button enabled on the M1 G1",m.panel.upgrade_btn.visible and not m.panel.upgrade_btn.disabled)
	var coins := World.coins_uC(s.world)
	var rev: int = s.world["fields"][0]["field_rev"]
	var seq0: int = s.store.seq_hw
	m.panel.upgrade_btn.pressed.emit()
	ok("V03 play: upgrade confirmation shown",m.confirm.visible)
	m.confirm.ok_btn.pressed.emit()
	var g: Dictionary = World.device(s.world,1)
	eq("V03 play: upgrade saved once, 288 C, field_rev +1",[g["level"],coins-World.coins_uC(s.world),s.world["fields"][0]["field_rev"],s.store.seq_hw,m.notice],
		[1,cat.kinds["G1"]["upgrade_C"][0]*Dec.UC_PER_C,rev+1,seq0+1,"本座升级已保存"])
	var sh_pre_upgrade: Dictionary = sh
	sh = Commands.upgrade(cat,sh,1,0)["world"]
	# FT-06 (decision 2026-10-21 Q1/Q2) model-reference parity: the model world also takes the one
	# command progress call Session._progress makes after every successful command (session.gd:306),
	# so tutorial.facts.upgrade_seen (and any other command-truth fact) is set on both sides alike.
	ok("V03 play: model upgrade progress",ProgressV03.advance_candidate(cat,sh_pre_upgrade,sh,{"kind":"command","cmd":"upgrade"})["ok"])
	eq("V03 play: upgrade equals the model",econ(s.world),econ(sh))
	steps.append({"step":"upgrade G1 0->1","t":s.world["t"],"coins_before_uC":coins,"coins_after_uC":s.world["coins_uC"],"seq":s.store.seq_hw})
	seq0 = s.store.seq_hw
	r = s.submit("upgrade",[1,0])
	eq("V03 play: stale L0 confirm rejected, no charge, no save",[r["reasons"],s.store.seq_hw],[[rr("LEVEL_CHANGED",1)],seq0])
	r = s.submit("upgrade",[1,1])
	ok("V03 play: L2 needs T4-01",not r["ok"] and r["reasons"].has(rr("TECH_MISSING","T4-01")),r)
	eq("V03 play: L2 refusal no save",s.store.seq_hw,seq0)
	r = s.submit("priority",["F01","sale"])
	ok("V03 play: sale priority accepted",r["ok"],r)
	var sh_pre_prio2: Dictionary = sh
	sh = Commands.set_priority(sh,"F01","sale")["world"]
	ok("V03 play: model sale-priority progress",ProgressV03.advance_candidate(cat,sh_pre_prio2,sh,{"kind":"command","cmd":"priority"})["ok"])
	n = 0
	while World.device(sh,1)["status"] == "ok" and n < 2000:
		sh = mref(sh,1)
		n += 1
	tick(n)
	eq("V03 play: run to expiry equals the model (%d ticks)" % n,econ(s.world),econ(sh))
	eq("V03 play: upgraded M1 G1 expired normally",[World.device(s.world,1)["status"],World.device(s.world,1)["level"]],["normal_expired",1])
	steps.append({"step":"run to normal expiry","ticks":n,"t":s.world["t"],"coins_uC":s.world["coins_uC"]})
	m.h_select(1)
	ok("V03 play: repair button enabled",m.panel.repair_btn.visible and not m.panel.repair_btn.disabled)
	coins = World.coins_uC(s.world)
	var t_rep: int = s.world["t"]
	m.panel.repair_btn.pressed.emit()
	g = World.device(s.world,1)
	var fee: int = cat.repair_fee_C("G1",1,false)
	eq("V03 play: L1 normal repair paid once",[g["repair"],coins-World.coins_uC(s.world)],
		[{"kind":"normal","end_t":t_rep+cat.repair_duration_s("G1",false),"paid_C":fee},fee*Dec.UC_PER_C])
	var sh_pre_repair: Dictionary = sh
	sh = Commands.repair(cat,sh,1,"normal_expired")["world"]
	ok("V03 play: model repair progress",ProgressV03.advance_candidate(cat,sh_pre_repair,sh,{"kind":"command","cmd":"repair"})["ok"])
	eq("V03 play: repair equals the model",econ(s.world),econ(sh))
	tick(cat.repair_duration_s("G1",false)+1)
	sh = mref(sh,cat.repair_duration_s("G1",false)+1)
	g = World.device(s.world,1)
	eq("V03 play: repaired, level kept",[g["status"],g["repair"],g["level"]],["ok",null,1])
	eq("V03 play: after repair equals the model",econ(s.world),econ(sh))
	steps.append({"step":"repair L1 normal","fee_C":fee,"t_start":t_rep,"t":s.world["t"],"device":g.duplicate(true)})
	r = s.submit("paused",["F01",true])
	ok("V03 play: pause F01",r["ok"],r)
	var sh_pre_pause: Dictionary = sh
	sh = Commands.field_switch(cat,sh,"F01","paused",true)["world"]
	ok("V03 play: model pause progress",ProgressV03.advance_candidate(cat,sh_pre_pause,sh,{"kind":"command","cmd":"paused"})["ok"])
	tick(3)
	sh = mref(sh,3)
	r = s.submit("paused",["F01",false])
	ok("V03 play: resume F01",r["ok"],r)
	var sh_pre_resume: Dictionary = sh
	sh = Commands.field_switch(cat,sh,"F01","paused",false)["world"]
	ok("V03 play: model resume progress",ProgressV03.advance_candidate(cat,sh_pre_resume,sh,{"kind":"command","cmd":"paused"})["ok"])
	eq("V03 play: pause 3 s equals the model",econ(s.world),econ(sh))
	seq0 = s.store.seq_hw
	r = s.submit("auto_maint",["F01",true])
	eq("V03 play: auto maintenance needs T2-01, no save",[r["reasons"],s.store.seq_hw],[[rr("TECH_MISSING","T2-01")],seq0])
	tick(7)
	sh = mref(sh,7)
	eq("V03 play: unsaved tail equals the model",econ(s.world),econ(sh))
	ok("V03 play: memory leads the checkpoint before exit",s.world["t"] > s.ckpt_t,[s.world["t"],s.ckpt_t])
	steps.append({"step":"pause 3 s, gate, 7 s unsaved","t":s.world["t"],"ckpt_t":s.ckpt_t,"seq":s.store.seq_hw})
	var expect: Dictionary = s.world.duplicate(true)
	var exit_seq: int = s.store.seq_hw+1
	unmount()
	var nb := newest(d)
	var dec := Codec.decode(cat,FileAccess.get_file_as_bytes(d.path_join(nb)))
	expect["seq"] = exit_seq
	eq("V03 exit: newest generation is the exit commit",nb,"world-%d.json" % exit_seq)
	eq("V03 exit: exit commit equals the pre-exit memory (seq aside)",Codec.payload_text(dec["world"]) if dec["kind"] == "valid" else dec,Codec.payload_text(expect))
	ok("V03 exit: lock released",not DirAccess.dir_exists_absolute(d.path_join("writer.lock")))
	ok("V03 exit: no quarantine, no pending",not DirAccess.dir_exists_absolute(d.path_join("quarantine")) and not names(tree(d)).any(func(x):return x.ends_with(".pending")))
	records["play"] = {"steps":steps,"files_after_exit":tree(d)}
	records["final"] = {"dir":d,"pid":OS.get_process_id(),"newest":nb,"newest_sha256":FileAccess.get_sha256(d.path_join(nb)),
		"payload":Codec.payload_text(dec["world"]) if dec["kind"] == "valid" else "","t":expect["t"],"seq":exit_seq,
		"anchor_ms":expect["wall_consumed_ms"],"exit_wall_ms":Store._now_ms()}
	inputs_intact("load")

# ------------------------------------------------------------------ reopen (process B)

func reopen_mode() -> void:
	var p = JSON.parse_string(FileAccess.get_file_as_string(prev))
	ok("V03 reopen: previous process result readable",typeof(p) == TYPE_DICTIONARY)
	if typeof(p) != TYPE_DICTIONARY: return
	eq("V03 reopen: previous load process had no failures",[p["mode"],int(p["failures"])],["load",0])
	var f: Dictionary = p["records"]["final"]
	var d: String = f["dir"]
	ok("V03 reopen: different PID",OS.get_process_id() != int(f["pid"]),[OS.get_process_id(),f["pid"]])
	ok("V03 reopen: no lock left by the exited process",not DirAccess.dir_exists_absolute(d.path_join("writer.lock")))
	eq("V03 reopen: newest generation untouched since exit",[newest(d),FileAccess.get_sha256(d.path_join(newest(d)))],[f["newest"],f["newest_sha256"]])
	var w0: Dictionary = Codec.decode(cat,FileAccess.get_file_as_bytes(d.path_join(f["newest"])))["world"]
	eq("V03 reopen: payload equals the exit commit",Codec.payload_text(w0),f["payload"])
	var before := tree(d)
	wall = int(w0["wall_consumed_ms"])+30500
	mono = 1000000
	mount(d)
	var s = m.session
	eq("V03 reopen: ready after a 30.5 s controlled gap",s.state,"ready")
	eq("V03 reopen: lock owned by this process",owner_pid(d),OS.get_process_id())
	var lr: Dictionary = s.world["last_report"]
	eq("V03 reopen: report",[lr["job"],lr["credit_ms"],lr["trunc_ms"],lr["ticks"],lr["dropped_ticks"],lr["bankrupt"]],[w0["next_job"],30500,0,30,0,0])
	eq("V03 reopen: economy equals the pure model 30 s",econ(s.world),econ(mref(w0,30)))
	eq("V03 reopen: t and anchor (rem 500 ms kept)",[s.world["t"],s.world["wall_consumed_ms"]],[w0["t"]+30,w0["wall_consumed_ms"]+30000])
	ok("V03 reopen: short result not auto-opened, manually available",not m.recovery_results.visible and not m.recovery_btn.disabled)
	var g: Dictionary = World.device(s.world,1)
	eq("V03 reopen: upgrade and tech persisted",[g["level"],"T1-01" in s.world["researched"],s.world["fields"][0]["priority"],s.world["fields"][0]["paused"]],[1,true,"sale",false])
	var seq0: int = s.store.seq_hw
	var r: Dictionary = s.submit("upgrade",[1,0])
	eq("V03 reopen: stale L0 confirm rejected, no save",[r["reasons"],s.store.seq_hw],[[rr("LEVEL_CHANGED",1)],seq0])
	tick(3)
	var expect: Dictionary = s.world.duplicate(true)
	var exit_seq: int = s.store.seq_hw+1
	unmount()
	expect["seq"] = exit_seq
	var nb := newest(d)
	eq("V03 reopen exit: exit commit equals memory",
		[nb,Codec.payload_text(Codec.decode(cat,FileAccess.get_file_as_bytes(d.path_join(nb)))["world"])],["world-%d.json" % exit_seq,Codec.payload_text(expect)])
	ok("V03 reopen exit: lock released, no quarantine",not DirAccess.dir_exists_absolute(d.path_join("writer.lock")) and not DirAccess.dir_exists_absolute(d.path_join("quarantine")))
	records["reopen"] = {"prev_pid":f["pid"],"pid":OS.get_process_id(),"dir":d,"files_before":before,"files_after":tree(d),
		"report":lr,"t":expect["t"],"seq":exit_seq}
	inputs_intact("reopen")

# ------------------------------------------------------------------ reject (process C)

## Edits the archived world-5 payload text in place (each needle exactly once) and signs it again.
func variant(tag: String, subs: Array) -> PackedByteArray:
	var txt: String = archived("world-5.json")["payload"]
	for pr in subs:
		eq("V03 variant %s: '%s' occurs once" % [tag,pr[0]],txt.count(pr[0]),1)
		txt = txt.replace(pr[0],pr[1])
	return JSON.stringify({"payload":txt,"sha256":txt.sha256_text()},"",true).to_utf8_buffer()

func demo_input(k: String) -> PackedByteArray:
	var man = JSON.parse_string(FileAccess.get_file_as_string(inputs.path_join("manifest.json")))
	var path := inputs.path_join("demo").path_join(k+"-save.json")
	eq("V03 demo input %s hash equals the manifest" % k,FileAccess.get_sha256(path),man["demo"][k]["sha256"])
	return FileAccess.get_file_as_bytes(path)

func reject_mode() -> void:
	# Contrast only (the real demo bytes, envelope {checksum, payload}, are demo_mode): the real p4 payload
	# text re-wrapped in the two other shapes Codec.decode recognises as demo - formal envelope
	# {payload, sha256}, and a top-level format.
	var p4 := demo_input("p4")
	var p4env: Dictionary = JSON.parse_string(p4.get_string_from_utf8())
	var p4txt: String = p4env["payload"]
	var rewrap := JSON.stringify({"payload":p4txt,"sha256":p4txt.sha256_text()},"",true).to_utf8_buffer()
	var topfmt: Dictionary = p4env.duplicate()
	topfmt["format"] = "energy-factory-p4"
	var topped := JSON.stringify(topfmt,"",true).to_utf8_buffer()
	var demo := {"rewrap":rewrap,"top":topped}
	for k in demo: eq("V03 contrast %s classified demo" % k,Codec.decode(cat,demo[k])["kind"],"demo")
	var seq6 := ["\"seq\":5,","\"seq\":6,"]
	var future := variant("future",[seq6,["\"schema\":1,","\"schema\":2,"]])
	var rules := variant("rules",[seq6,["\"rules\":\"formal-f1-rules-1\"","\"rules\":\"formal-f1-rules-2\""]])
	var content := variant("content",[seq6,["\"content\":\"formal-f1-content-1.0.0\"","\"content\":\"formal-f1-content-9.9.9\""]])
	var catalog := variant("catalog",[seq6,["\"catalog_sha256\":\"%s\"" % cat.catalog_sha256,"\"catalog_sha256\":\"%s\"" % "0".repeat(64)]])
	for v in [["future",future,"future"],["rules",rules,"mismatch"],["content",content,"mismatch"],["catalog",catalog,"mismatch"]]:
		eq("V03 variant %s classified %s" % [v[0],v[2]],Codec.decode(cat,v[1])["kind"],v[2])
	var p5: String = archived("world-5.json")["payload"]
	var a5: int = archived("world-5.json")["dec"]["world"]["wall_consumed_ms"]
	var demo_note := "是旧 demo 存档，正式测试版不读取（未改动）"
	var future_msg := "存档来自更新版本，原文件已保留"
	var mis_msg := "存档的规则或内容版本不符，原文件已保留"
	# [case, m1 below?, {name: bytes}, expected state, expected message ("" = any), note needle ("" = no notes)]
	var cases := [
		["contrast: p4 payload in a formal envelope as world-6.json above M1",true,{"world-6.json":demo["rewrap"]},"ready","已加载存档",demo_note],
		["contrast: p4 envelope plus top-level format as world-1.json",false,{"world-1.json":demo["top"]},"ready","新档已创建",demo_note],
		["future schema 2 as world-6.json above M1",true,{"world-6.json":future},"blocked",future_msg,"存档来自更新版本（schema 2），原文件已保留"],
		["future schema 2 alone",false,{"world-6.json":future},"blocked",future_msg,"存档来自更新版本（schema 2），原文件已保留"],
		["rules formal-f1-rules-2 as world-6.json above M1",true,{"world-6.json":rules},"blocked",mis_msg,"规则或内容版本不符，原文件已保留"],
		["content formal-f1-content-9.9.9 as world-6.json above M1",true,{"world-6.json":content},"blocked",mis_msg,"规则或内容版本不符，原文件已保留"],
		["catalog_sha256 zeros as world-6.json above M1",true,{"world-6.json":catalog},"blocked",mis_msg,"规则或内容版本不符，原文件已保留"],
		["rules formal-f1-rules-2 alone",false,{"world-6.json":rules},"blocked",mis_msg,"规则或内容版本不符，原文件已保留"],
	]
	records["reject"] = []
	var i := 0
	for c in cases:
		i += 1
		var tag: String = c[0]
		var d := seed_dir("reject-%02d" % i,M1_ALL if c[1] else [])
		for nm in c[2]: put(d.path_join(nm),c[2][nm])
		var before := tree(d)
		var row := {"case":tag,"files_before":before}
		for attempt in 2:
			wall = a5
			mono = 1000000
			mount(d)
			var s = m.session
			var lab := "V03 reject %s (open %d)" % [tag,attempt+1]
			eq(lab+": state",s.state,c[3])
			# the second open of a demo-only directory loads the formal save the first open created
			eq(lab+": message",s.message,"已加载存档" if attempt == 1 and c[3] == "ready" and not c[1] else c[4])
			if c[5] == "": eq(lab+": no notes",s.notes,[])
			else: ok(lab+": note names the file and the reason",s.notes.size() == 1 and str(s.notes[0]).begins_with(c[2].keys()[0]) and str(s.notes[0]).contains(c[5]),s.notes)
			if c[5] != "": ok(lab+": note shown in the main scene",m.notice.contains(c[5]),m.notice)
			row["open%d" % (attempt+1)] = {"state":s.state,"message":s.message,"notes":s.notes.duplicate(),"notice":m.notice}
			if c[3] == "blocked":
				ok(lab+": blocked view shows the reason",m.blocked_label.text.begins_with("无法进入游戏："+c[4]) and m.blocked_label.text.contains(c[5]),m.blocked_label.text)
				var rb: Dictionary = s.submit("build",["F01","C1",3,6,0])
				var rn: Dictionary = s.new_round()
				var rt: Dictionary = s.retry()
				eq(lab+": build / new round / retry refused",[rb["reasons"],rn["reasons"],rt["reasons"]],[[rr("READ_ONLY")],[rr("READ_ONLY")],[rr("NOTHING_TO_RETRY")]])
				tick(5)
				eq(lab+": time does not run, memory empty",[s.state,s.world],[c[3],{}])
				eq(lab+": nothing written while open (lock aside)",without_lock(tree(d)),before)
				row["open%d" % (attempt+1)]["refusals"] = [rb["reasons"],rn["reasons"],rt["reasons"]]
				unmount()
				eq(lab+": after exit every file byte-identical, no quarantine, no new generation, no lock",tree(d),before)
			elif c[1]:
				eq(lab+": the M1 world-5 is loaded unchanged",Codec.payload_text(s.world) if attempt == 0 else s.world["seq"],p5 if attempt == 0 else 7)
				if attempt == 0:
					var r: Dictionary = s.submit("priority",["F01","research"])
					ok(lab+": a command above the demo commits",r["ok"] and s.world["seq"] == 7,[r,s.world["seq"]])
				unmount()
				var t := tree(d)
				eq(lab+": generations after exit (seq window keeps 5 and 7)",names(t),["world-5.json","world-6.json","world-7.json"])
				eq(lab+": demo bytes and M1 world-5 unchanged",[t.get("world-6.json"),t.get("world-5.json")],[before["world-6.json"],before["world-5.json"]])
				row["open%d" % (attempt+1)]["files_after"] = t
			else:
				var created := "world-1.json" if not c[2].has("world-1.json") else "world-2.json"
				eq(lab+": new formal save beside the untouched demo",[s.world["seq"],s.world["t"],s.world["round_index"]],[1 if created == "world-1.json" else 2,0,1])
				unmount()
				var t := tree(d)
				for nm in c[2]: eq(lab+": %s unchanged" % nm,t.get(nm),before[nm])
				eq(lab+": files after exit",names(t),names(before) if attempt == 1 else (names(before)+[created]).duplicate())
				ok(lab+": no quarantine",not DirAccess.dir_exists_absolute(d.path_join("quarantine")))
				row["open%d" % (attempt+1)]["files_after"] = t
				if attempt == 0: before = t
		records["reject"].append(row)
	inputs_intact("reject")

# ------------------------------------------------------------------ demo (process D)

## The real p3/p4 demo saves, bytes as archived, against FT-02 §1.2: a demo-format file is named as
## an old demo save, never read, never changed, moved or quarantined, and not treated as damaged.
## What the build actually did is recorded per case (observed) beside the checks.
func demo_mode() -> void:
	var demo := {}
	records["classify"] = {}
	for k in ["p4","p3"]:
		demo[k] = demo_input(k)
		var env = JSON.parse_string(demo[k].get_string_from_utf8())
		var inner = JSON.parse_string(env["payload"]) if typeof(env) == TYPE_DICTIONARY and typeof(env.get("payload")) == TYPE_STRING else null
		var fmt = inner.get("format") if typeof(inner) == TYPE_DICTIONARY else null
		eq("V03 real demo %s: archived shape is the demo save_store envelope {checksum, payload}, payload format energy-factory-%s" % [k,k],
			[names(env) if typeof(env) == TYPE_DICTIONARY else env,fmt],[["checksum","payload"],"energy-factory-"+k])
		var dec := Codec.decode(cat,demo[k])
		records["classify"][k] = {"envelope_keys":names(env) if typeof(env) == TYPE_DICTIONARY else [],"payload_format":fmt,
			"payload_schema":inner.get("schema") if typeof(inner) == TYPE_DICTIONARY else null,"decode_kind":dec["kind"],"decode_error":dec["error"]}
		eq("V03 real demo %s: FT-02 §1.2 classifies it demo" % k,[dec["kind"],dec["error"]],["demo","旧 demo 存档"])
	var p5: String = archived("world-5.json")["payload"]
	var a5: int = archived("world-5.json")["dec"]["world"]["wall_consumed_ms"]
	var note := "是旧 demo 存档，正式测试版不读取（未改动）"
	# [case, M1 below?, file name, input]
	var cases := [
		["p4 under its own name save.json, empty root",false,"save.json","p4"],
		["p4 as world-1.json, empty root",false,"world-1.json","p4"],
		["p3 as world-1.json, empty root",false,"world-1.json","p3"],
		["p4 as world-6.json above the M1 generations",true,"world-6.json","p4"],
		["p3 as world-6.json above the M1 generations",true,"world-6.json","p3"],
	]
	records["cases"] = []
	var i := 0
	for c in cases:
		i += 1
		var tag: String = c[0]
		var fname: String = c[2]
		var listed := fname.begins_with("world-")
		var d := seed_dir("demo-%02d" % i,M1_ALL if c[1] else [])
		put(d.path_join(fname),demo[c[3]])
		var before := tree(d)
		wall = a5
		mono = 1000000
		mount(d)
		var s = m.session
		var lab := "V03 real demo %s" % tag
		var obs := {"case":tag,"files_before":before,"observed":{"state":s.state,"message":s.message,"notes":s.notes.duplicate(),
			"notice":m.notice,"blocked_text":m.blocked_label.text if s.state == "blocked" else "","world_seq":s.world.get("seq")}}
		eq(lab+": state and message",[s.state,s.message],["ready","已加载存档" if c[1] else "新档已创建"])
		if listed: eq(lab+": one explicit demo note naming the file",s.notes,[fname+" "+note])
		else: eq(lab+": a name other than world-<seq>.json is never read: no note",s.notes,[])
		if c[1]: eq(lab+": the M1 world-5 is the one loaded, unchanged",Codec.payload_text(s.world) if s.state == "ready" else s.state,p5)
		else: eq(lab+": a new formal save beside it",[s.world.get("seq"),s.world.get("t"),s.world.get("round_index")],[2 if listed else 1,0,1])
		unmount()
		var t := tree(d)
		obs["observed"]["files_after"] = t
		eq(lab+": the demo file is still in place, byte-identical",t.get(fname),before[fname])
		ok(lab+": nothing quarantined",not DirAccess.dir_exists_absolute(d.path_join("quarantine")),names(t))
		var want: Array = names(before) if c[1] else (names(before)+["world-%d.json" % (2 if listed else 1)])
		want.sort()
		eq(lab+": files after exit",names(t),want)
		records["cases"].append(obs)
	inputs_intact("demo")

func run() -> void:
	cat = Catalog.load_dir()["catalog"]
	eco = Econ.load_dir()["eco"]
	DirAccess.make_dir_recursive_absolute(scratch)
	var t0 := Time.get_ticks_usec()
	match mode:
		"load": load_mode()
		"reopen": reopen_mode()
		"reject": reject_mode()
		"demo": demo_mode()
		_: ok("known mode",false,mode)
	var fails := results.filter(func(r):return not r["ok"]).size()
	var f := FileAccess.open(out,FileAccess.WRITE)
	f.store_string(JSON.stringify({"runner":"ft05_v03_runner.gd","mode":mode,"pid":OS.get_process_id(),
		"checks":results.size(),"failures":fails,"timing":{"elapsed_us":Time.get_ticks_usec()-t0},
		"records":records,"results":results},"  "))
	f.close()
	print("FT05_V03 mode=%s pid=%d checks=%d failures=%d" % [mode,OS.get_process_id(),results.size(),fails])
	quit(0 if fails == 0 else 1)
