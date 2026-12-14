extends SceneTree
## FT-04 R2 session runner (FT-02 §9.5, §9.7, §10.2–§10.4; U-06, U-13): the real Session on real
## save dirs with fake wall / monotonic clocks. Online ticks, catch-up batches and plain Tick.step
## must give the same world; save points, HALTED retry of the frozen candidate, crashes (lock dropped
## without an exit save), recovery triggers, research command, bankrupt load, read-only, and the
## new-save flow (8 early facilities -> income / RP -> research -> expansion -> quit -> reopen).
## Run: HOME=/tmp/godot-home Godot --headless --path <worktree> --script tests/formal/ft04_session_runner.gd \
##        ++ --scratch=<abs dir> --out=<abs json path>
## Writes only under --scratch and to --out. Exit code 0 only if every check passed.

const Catalog = preload("res://src/formal/content/catalog.gd")
const World = preload("res://src/formal/model/world.gd")
const Commands = preload("res://src/formal/model/commands.gd")
const Dec = preload("res://src/formal/model/dec.gd")
const Econ = preload("res://src/formal/model/econ.gd")
const Tick = preload("res://src/formal/model/tick.gd")
const Tech = preload("res://src/formal/model/tech.gd")
const Codec = preload("res://src/formal/save/codec.gd")
const WorldStore = preload("res://src/formal/save/world_store.gd")
const Session = preload("res://src/formal/session/session.gd")
const ProgressF4 = preload("res://src/formal/model/progress.gd")

const A0 := 1760000000000
const H_MS := 3600000
## Keys that only describe time bookkeeping or the generation; the rest is the economic state.
const META := ["seq", "wall_consumed_ms", "catchup", "last_report", "next_job"]

var cat
var eco
var results: Array = []
var cur := ""
var scratch := ""
## Fake clocks read by every session made here.
var wall := A0
var mono := 1000000


func _initialize() -> void:
	var out := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.substr(6)
		elif a.begins_with("--scratch="):
			scratch = a.substr(10)
	var t0 := Time.get_ticks_msec()
	cur = "S-00"
	if not scratch.is_absolute_path():
		ok("--scratch is an absolute path", false, scratch)
		_finish(out, t0)
		return
	cat = Catalog.load_dir()["catalog"]
	eco = Econ.load_dir()["eco"]
	case_online()
	case_catchup()
	case_crash()
	case_faults()
	case_events()
	case_report_notice()
	case_time_bound()
	case_triggers()
	case_bankrupt_readonly()
	case_new_save()
	_finish(out, t0)


func _finish(out: String, t0: int) -> void:
	var fails := results.filter(func(r): return not r["ok"])
	for r in fails:
		print("FAIL [%s] %s :: %s" % [r["case"], r["name"], r["detail"]])
	var summary := {"checks": results.size(), "failures": fails.size(), "elapsed_ms": Time.get_ticks_msec() - t0, "results": results}
	if out != "":
		var f := FileAccess.open(out, FileAccess.WRITE)
		f.store_string(JSON.stringify(summary, "  "))
		f.close()
	print("FT04_SESSION checks=%d failures=%d elapsed_ms=%d" % [results.size(), fails.size(), summary["elapsed_ms"]])
	quit(0 if fails.is_empty() and results.size() > 0 else 1)


func ok(name: String, cond: bool, detail = "") -> bool:
	results.append({"case": cur, "name": name, "ok": cond, "detail": str(detail) if not cond else ""})
	return cond


func eq(name: String, got, want) -> bool:
	return ok(name, got == want, "got %s want %s" % [str(got), str(want)])


# ---------------------------------------------------------------- helpers


func fresh(name: String) -> String:
	var d := scratch.path_join(name)
	if DirAccess.dir_exists_absolute(d):
		for sub in ["quarantine", "writer.lock"]:
			var sd := d.path_join(sub)
			if DirAccess.dir_exists_absolute(sd):
				for n in DirAccess.get_files_at(sd):
					DirAccess.remove_absolute(sd.path_join(n))
				DirAccess.remove_absolute(sd)
		for n in DirAccess.get_files_at(d):
			DirAccess.remove_absolute(d.path_join(n))
	DirAccess.make_dir_recursive_absolute(d)
	return d


## A session on dir with the fake clocks; budget large unless given.
func open(dir: String, budget: int = 1000000000):
	var s = Session.new()
	s.wall_clock = func(): return wall
	s.mono_clock = func(): return mono
	s.budget_us = budget
	s.start(PackedStringArray(["--verification-dir=" + dir]))
	return s


## Process killed: memory and candidates dropped, no exit save. Only the lock is released (the
## reopen in the same process stands for a restart after the player's takeover).
func crash(s) -> void:
	s.store.close()


## n frames, each advancing both clocks by dms ms (default one second).
func run(s, n: int, dms: int = 1000) -> void:
	for i in n:
		wall += dms
		mono += dms * 1000
		s.frame()


## Frames without clock change until the session leaves RECOVERING (or max frames).
func settle(s, max_frames: int = 1000000) -> int:
	var f := 0
	while s.state == "recovering" and f < max_frames:
		s.frame()
		f += 1
	return f


func gen_files(dir: String) -> Array:
	var out: Array = []
	for n in DirAccess.get_files_at(dir):
		if n.begins_with("world-") and n.ends_with(".json"):
			out.append(n)
	return out


## Highest generation on disk, decoded ({} when none is valid).
func disk(dir: String) -> Dictionary:
	var best := 0
	for n in gen_files(dir):
		best = maxi(best, WorldStore.name_seq(n))
	if best == 0:
		return {}
	var d := Codec.decode(cat, FileAccess.get_file_as_bytes(dir.path_join("world-%d.json" % best)))
	return d["world"] if d["kind"] == "valid" else {}


## Economic state only (META removed), as canonical text for comparisons.
func econ(w: Dictionary) -> String:
	var c: Dictionary = w.duplicate(true)
	for k in META:
		c.erase(k)
	return Codec.payload_text(c)


## n plain steps from a copy of w (the reference; Tick.step only, no session, no anchor).
## FT-06 K4a/K4b: each step also gets its one progress call with that step's report and the world as it
## was before the step (as the Session does once per real step), so the whole-world comparison also
## proves progress counted once per step.
func ref(w: Dictionary, n: int) -> Dictionary:
	var c: Dictionary = w.duplicate(true)
	for i in n:
		var before: Dictionary = c.duplicate(true)
		var r := Tick.step(cat, eco, c)
		if not r["ok"]:
			push_error("ref step failed at %d: %s" % [c["t"], str(r["errors"])])
			return {}
		if before["t"] + 1 != c["t"]:
			push_error("ref before is not the pre-step world at %d" % c["t"])
			return {}
		if not ProgressF4.advance_candidate(cat, before, c, {"kind": "tick", "report": r})["ok"]:
			push_error("ref progress failed at %d" % c["t"])
			return {}
	return c


## The F01 bootstrap built by Commands on a new world with anchor a (World.validate = []).
func boot_world(a: int) -> Dictionary:
	var w := World.new_world(cat, a)
	for b in bootstrap():
		w = Commands.build(cat, w, "F01", b[1], b[2], b[3], b[4])["world"]
	return w


## bootstrap_F01 as session build arguments [fid, kind, x, y, rot].
func bootstrap() -> Array:
	var rc = JSON.parse_string(FileAccess.get_file_as_string(Catalog.DEFAULT_DIR.path_join("reference-cases.json")))
	var out: Array = []
	for b in rc["bootstrap_F01"]:
		out.append(["F01", b["kind"], int(b["anchor"][0]), int(b["anchor"][1]), int(b["rotation"])])
	return out


## Writes w as generation 1 of a fresh dir (a closed, valid save).
func seed_dir(name: String, w: Dictionary) -> String:
	var d := fresh(name)
	var st := WorldStore.new(cat, d)
	st.open()
	var c: Dictionary = st.commit(w)
	if not c["ok"]:
		push_error("seed commit failed: " + c["error"])
	st.close()
	return d


func coins(w: Dictionary) -> int:
	return Dec.parse(w["coins_uC"])["v"]


func rp(w: Dictionary) -> int:
	return Dec.parse(w["rp_uRP"])["v"]


func begin(name: String) -> void:
	cur = name
	wall = A0
	mono = 1000000


# ---------------------------------------------------------------- cases


## S-01 online ticks = plain Tick.step; a save every 15 ticks; memory leads disk by <= 14; exit save.
func case_online() -> void:
	begin("S-01 online")
	var w0 := boot_world(A0)
	var d := seed_dir("s01", w0)
	var s = open(d)
	eq("opened online", s.state, "ready")
	var lead := 0
	var disk_ts: Array = []
	for i in 40:
		run(s, 1)
		var dt: int = disk(d)["t"]
		lead = maxi(lead, s.world["t"] - dt)
		if not disk_ts.has(dt):
			disk_ts.append(dt)
	eq("40 frames -> t 40", s.world["t"], 40)
	eq("online econ == 40 plain steps", econ(s.world), econ(ref(w0, 40)))
	eq("anchor += 1000 per tick", s.world["wall_consumed_ms"], A0 + 40000)
	eq("disk t values (save every 15)", disk_ts, [0, 15, 30])
	eq("memory leads disk by <= 14", lead, 14)
	eq("seq after 2 save points", s.last_saved_seq, 3)
	eq("no catch-up job online", s.world["next_job"], 1)
	s.shutdown()
	var dk := disk(d)
	eq("exit save t", dk["t"], 40)
	eq("exit save econ == memory", econ(dk), econ(s.world))
	eq("exit save anchor", dk["wall_consumed_ms"], A0 + 40000)


## S-02 catch-up on open: C0 + batches of 3600 = plain steps; report; rem_ms stays in now - anchor.
func case_catchup() -> void:
	begin("S-02 catch-up")
	var w0 := boot_world(A0)
	var d := seed_dir("s02", w0)
	wall = A0 + 7200500
	var s = open(d)
	eq("online after catch-up", s.state, "ready")
	eq("t 7200", s.world["t"], 7200)
	eq("catch-up econ == 7200 plain steps", econ(s.world), econ(ref(w0, 7200)))
	eq("anchor = A0 + 7200 s (500 ms left)", s.world["wall_consumed_ms"], A0 + 7200000)
	eq("job closed", s.world["catchup"], null)
	eq("next_job", s.world["next_job"], 2)
	eq("gens: seed, C0, 2 batches", s.last_saved_seq, 4)
	var lr: Dictionary = s.world["last_report"]
	eq("report job / ticks / credit / trunc", [lr["job"], lr["ticks"], lr["credit_ms"], lr["trunc_ms"]],
		[1, 7200, 7200500, 0])
	eq("report coins = net change", Dec.parse(lr["coins_uC"])["v"], coins(s.world) - coins(w0))
	eq("report rp = net change", Dec.parse(lr["rp_uRP"])["v"], rp(s.world) - rp(w0))
	ok("report flagged new", s.report_new)
	eq("disk == memory", econ(disk(d)), econ(s.world))
	var mid: Dictionary = Codec.decode(cat, FileAccess.get_file_as_bytes(d.path_join("world-3.json")))["world"]
	eq("batch 1 commit at t 3600 with open job", [mid["t"], mid["catchup"] != null], [3600, true])
	eq("batch 1 econ == 3600 plain steps", econ(mid), econ(ref(w0, 3600)))
	s.shutdown()
	# rem_ms: 1999 ms -> 1 tick, then +1 ms -> 1 more tick.
	begin("S-02 rem_ms")
	d = seed_dir("s02r", w0)
	wall = A0 + 1999
	s = open(d)
	eq("1999 ms -> 1 tick", s.world["t"], 1)
	eq("anchor + 1000 only", s.world["wall_consumed_ms"], A0 + 1000)
	s.shutdown()
	wall += 1
	s = open(d)
	eq("+1 ms -> 2 ticks total", s.world["t"], 2)
	eq("2 ticks econ", econ(s.world), econ(ref(w0, 2)))
	eq("two jobs", s.world["next_job"], 3)
	s.shutdown()
	# cap: 10 h away with the initial 8 h cap (empty world, cheap ticks).
	begin("S-02 cap")
	var e0 := World.new_world(cat, A0)
	d = seed_dir("s02c", e0)
	wall = A0 + 36000000
	s = open(d)
	var cap: int = World.cap_s(cat, e0["researched"])
	eq("cap is 8 h", cap, 28800)
	eq("t = cap", s.world["t"], cap)
	lr = s.world["last_report"]
	eq("report credit / trunc", [lr["credit_ms"], lr["trunc_ms"], lr["ticks"]], [28800000, 7200000, 28800])
	eq("anchor = now (trunc skipped)", s.world["wall_consumed_ms"], wall)
	eq("gens: seed, C0, 8 batches", s.last_saved_seq, 10)
	eq("cap econ == plain steps", econ(s.world), econ(ref(e0, cap)))
	s.shutdown()


## S-03 crashes: online kill at t 20 (disk 15) recomputes 5 ticks; a job sliced over frames refuses
## commands, changes memory only at batch commits, and after a crash mid-batch keeps its fixed target.
func case_crash() -> void:
	begin("S-03 online kill")
	var w0 := boot_world(A0)
	var d := seed_dir("s03", w0)
	var s = open(d)
	run(s, 20)
	eq("memory 20, disk 15", [s.world["t"], disk(d)["t"]], [20, 15])
	crash(s)
	s = open(d)
	eq("reopen recomputes to t 20", s.world["t"], 20)
	eq("kill econ == 20 plain steps", econ(s.world), econ(ref(w0, 20)))
	eq("by a 5-tick job", s.world["last_report"]["ticks"], 5)
	s.shutdown()
	begin("S-03 sliced job")
	d = seed_dir("s03j", w0)
	wall = A0 + 4000000
	s = open(d, 0)
	eq("recovering after C0", s.state, "recovering")
	eq("C0 on disk: job target 4000, t 0", [disk(d)["catchup"]["target_t"], disk(d)["t"]], [4000, 0])
	eq("progress after one frame", s.progress(), {"done": 0, "total": 4000, "running": 1})
	var r: Dictionary = s.submit("build", bootstrap()[0])
	eq("build refused while recovering", r["reasons"][0]["code"], "RECOVERING")
	r = s.submit("research", ["T1-01"])
	eq("research refused while recovering", r["reasons"][0]["code"], "RECOVERING")
	for i in 99:
		s.frame()
	eq("memory unchanged inside a batch", [s.world["t"], s.progress()["running"]], [0, 100])
	crash(s)
	wall += 3600000
	s = open(d, 0)
	var seen := {}
	while s.state == "recovering":
		s.frame()
		var lr = s.world["last_report"]
		if lr != null and not seen.has(lr["job"]):
			seen[lr["job"]] = [lr["ticks"], lr["credit_ms"], s.world["t"]]
	eq("job 1 kept its target after the crash", seen.get(1), [4000, 4000000, 4000])
	eq("job 2 for the later gap", seen.get(2), [3600, 3600000, 7600])
	eq("crash mid-job econ == 7600 plain steps", econ(s.world), econ(ref(w0, 7600)))
	s.shutdown()


## The decoded generation on disk with time t and no open job ({} if none).
func gen_at(dir: String, t: int) -> Dictionary:
	for n in gen_files(dir):
		var d := Codec.decode(cat, FileAccess.get_file_as_bytes(dir.path_join(n)))
		if d["kind"] == "valid" and d["world"]["t"] == t and d["world"]["catchup"] == null:
			return d["world"]
	return {}


## Payload without seq (the envelope part that a retry may change).
func noseq(w: Dictionary) -> String:
	var c: Dictionary = w.duplicate(true)
	c.erase("seq")
	return Codec.payload_text(c)


## S-04 save faults (FT-02 §10.4): memory keeps the published world, the candidate is frozen, every
## command is refused; retry commits that same payload (no tick re-run, no double income).
func case_faults() -> void:
	begin("S-04 online save point")
	var w0 := boot_world(A0)
	var d := seed_dir("s04", w0)
	var s = open(d)
	run(s, 14)
	s.store.fault = {"write": true}
	run(s, 1)
	eq("halted at the save point", s.state, "halted")
	eq("memory stays at t 14", s.world["t"], 14)
	eq("frozen candidate t 15", s.pending["t"], 15)
	var frozen: String = noseq(s.pending)
	eq("command refused", s.submit("build", bootstrap()[0])["reasons"][0]["code"], "HALTED")
	run(s, 10)
	eq("no ticks while halted", [s.world["t"], noseq(s.pending)], [14, frozen])
	s.store.fault = {}
	var r: Dictionary = s.retry()
	ok("retry ok", r["ok"], r)
	eq("retried payload unchanged", noseq(gen_at(d, 15)), frozen)
	eq("then 10 s caught up: t 25", [s.state, s.world["t"]], ["ready", 25])
	eq("no double income: econ == 25 plain steps", econ(s.world), econ(ref(w0, 25)))
	eq("retry again refused", s.retry()["reasons"][0]["code"], "NOTHING_TO_RETRY")
	s.shutdown()
	begin("S-04 batch")
	d = seed_dir("s04b", w0)
	wall = A0 + 100000
	s = open(d, 0)
	s.store.fault = {"write": true}
	settle(s)
	eq("halted at the batch commit", s.state, "halted")
	eq("memory at C0 (t 0, job open)", [s.world["t"], s.world["catchup"] != null], [0, true])
	eq("frozen batch t 100 with report", [s.pending["t"], s.pending["last_report"]["ticks"]], [100, 100])
	frozen = noseq(s.pending)
	s.store.fault = {}
	r = s.retry()
	ok("retry ok", r["ok"], r)
	eq("online at t 100", [s.state, s.world["t"]], ["ready", 100])
	eq("retried batch payload unchanged", noseq(gen_at(d, 100)), frozen)
	eq("no double income", econ(s.world), econ(ref(w0, 100)))
	eq("report ticks once", s.world["last_report"]["ticks"], 100)
	s.shutdown()
	begin("S-04 batch fault then crash")
	d = seed_dir("s04c", w0)
	wall = A0 + 100000
	s = open(d, 0)
	s.store.fault = {"write": true}
	settle(s)
	crash(s)
	s = open(d)
	eq("reopen finishes the job from C0", [s.state, s.world["t"]], ["ready", 100])
	eq("crash econ == 100 plain steps", econ(s.world), econ(ref(w0, 100)))
	s.shutdown()
	begin("S-04 command")
	d = seed_dir("s04k", World.new_world(cat, A0))
	s = open(d)
	run(s, 3)
	var c0 := coins(s.world)
	s.store.fault = {"write": true}
	var b: Array = bootstrap()[0]
	r = s.submit("build", b)
	eq("command save failure", [r["ok"], r["reasons"][0]["code"], s.state], [false, "SAVE_FAILED", "halted"])
	eq("memory without the device", [s.world["devices"].size(), coins(s.world), s.world["t"]], [0, c0, 3])
	eq("candidate has it", s.pending["devices"].size(), 1)
	s.store.fault = {}
	r = s.retry()
	eq("retry publishes the build once", [r["ok"], s.world["devices"].size()], [true, 1])
	eq("paid once", coins(s.world), coins(Commands.build(cat, ref(World.new_world(cat, A0), 3), b[0], b[1], b[2], b[3], b[4])["world"]))
	s.shutdown()


## The bootstrap G1 record of w (the only generator of bootstrap_F01).
func g1(w: Dictionary) -> Dictionary:
	for d in w["devices"]:
		if d["kind"] == "G1":
			return d
	return {}


## S-08 event save points (FT-02 §10.3 table, §10.4; U-13): a tick in which a repair finishes or a
## unit expires is a save point before the 15th tick, committed before it is published; on a failed
## commit memory keeps the tick before (no unsaved repair / expiry shown). The next periodic save
## counts 15 from the event save. (Bankruptcy is not produced by the FT-04 tick.)
func case_events() -> void:
	begin("S-08 expiry event")
	var we := boot_world(A0)
	g1(we)["life_ms"] = 3000
	eq("expiry world valid", World.validate(cat, we), [])
	var d := seed_dir("s08e", we)
	var s = open(d)
	run(s, 2)
	eq("t 2: G1 ok, life 1 s, nothing saved", [s.world["t"], g1(s.world)["status"], g1(s.world)["life_ms"], disk(d)["t"]], [2, "ok", 1000, 0])
	run(s, 1)
	eq("t 3: expired at k 2, saved at once", [g1(s.world)["status"], g1(s.world)["expired_t"], disk(d)["t"], s.last_saved_seq], ["normal_expired", 2, 3, 2])
	eq("saved econ, memory econ == 3 plain steps", [econ(disk(d)), econ(s.world)], [econ(ref(we, 3)), econ(ref(we, 3))])
	run(s, 14)
	eq("t 17: no save yet (15 counted from the event save)", disk(d)["t"], 3)
	run(s, 1)
	eq("t 18: periodic save", [disk(d)["t"], s.last_saved_seq], [18, 3])
	s.shutdown()
	begin("S-08 repair event")
	var wr := boot_world(A0)
	var g := g1(wr)
	g["status"] = "normal_expired"
	g["life_ms"] = 0
	g["expired_t"] = 0
	g["repair"] = {"kind": "normal", "end_t": 3, "paid_C": 45}
	eq("repair world valid", World.validate(cat, wr), [])
	d = seed_dir("s08r", wr)
	s = open(d)
	run(s, 3)
	eq("t 3: repair pending, nothing saved", [s.world["t"], g1(s.world)["status"], disk(d)["t"]], [3, "normal_expired", 0])
	run(s, 1)
	eq("t 4: repair finished at k 3, saved at once", [g1(s.world)["status"], g1(s.world)["repair"], disk(d)["t"], s.last_saved_seq], ["ok", null, 4, 2])
	eq("saved econ, memory econ == 4 plain steps", [econ(disk(d)), econ(s.world)], [econ(ref(wr, 4)), econ(ref(wr, 4))])
	s.shutdown()
	begin("S-08 repair event save fault")
	d = seed_dir("s08f", wr)
	s = open(d)
	run(s, 3)
	s.store.fault = {"write": true}
	run(s, 1)
	eq("halted at the event save point", s.state, "halted")
	eq("memory keeps t 3: repair not shown as finished", [s.world["t"], g1(s.world)["status"], g1(s.world)["repair"] != null], [3, "normal_expired", true])
	eq("frozen candidate t 4 with the repair finished", [s.pending["t"], g1(s.pending)["status"]], [4, "ok"])
	var frozen: String = noseq(s.pending)
	run(s, 5)
	eq("no ticks while halted", [s.world["t"], noseq(s.pending)], [3, frozen])
	s.store.fault = {}
	var r: Dictionary = s.retry()
	ok("retry ok", r["ok"], r)
	eq("retried payload unchanged", noseq(gen_at(d, 4)), frozen)
	eq("then 5 s caught up: t 9", [s.state, s.world["t"]], ["ready", 9])
	eq("repair finished once: econ == 9 plain steps", econ(s.world), econ(ref(wr, 9)))
	s.shutdown()
	begin("S-08 repair event save fault then crash")
	d = seed_dir("s08c", wr)
	s = open(d)
	run(s, 3)
	s.store.fault = {"write": true}
	run(s, 1)
	crash(s)
	s = open(d)
	eq("reopen catches up from the seed: t 4, repaired", [s.state, s.world["t"], g1(s.world)["status"]], ["ready", 4, "ok"])
	eq("crash econ == 4 plain steps", econ(s.world), econ(ref(wr, 4)))
	s.shutdown()


## Stand-in for formal_main._process: one frame, then the offline notice is taken if it was raised.
func ui_frame(s) -> bool:
	s.frame()
	if s.report_new:
		s.report_new = false
		return true
	return false


## n online seconds with the UI taking the notice after each frame; returns how often it was raised.
func ui_run(s, n: int) -> int:
	var raised := 0
	for i in n:
		run(s, 1)
		if s.report_new:
			s.report_new = false
			raised += 1
	return raised


## S-09 offline result notice (FT-02 §10.7; review F04-FULL-01): raised once, after the commit of the
## last batch, whether that commit succeeds at once or by retry() of the frozen payload; never for a
## batch that leaves the job open, never while HALTED (the uncommitted report is not shown), and not
## again by later online ticks or save points.
func case_report_notice() -> void:
	var w0 := World.new_world(cat, A0)
	begin("S-09 notice normal")
	var d := seed_dir("s09n", w0)
	wall = A0 + 100000
	var s = open(d, 0)
	eq("not raised at open (C0, job open)", [s.state, s.report_new], ["recovering", false])
	var seen: Array = []
	while s.state == "recovering":
		if ui_frame(s):
			seen.append([s.world["t"], s.world["catchup"], s.world["last_report"] == disk(d)["last_report"]])
	eq("raised once, with the committed last batch", seen, [[100, null, true]])
	eq("report of job 1: 100 ticks", [s.world["last_report"]["job"], s.world["last_report"]["ticks"]], [1, 100])
	eq("20 s online (save point at t 115): not raised again", [ui_run(s, 20), s.world["t"], disk(d)["t"]], [0, 120, 115])
	s.shutdown()
	begin("S-09 notice last batch fault, retry")
	d = seed_dir("s09r", w0)
	wall = A0 + 100000
	s = open(d, 0)
	s.store.fault = {"readback": true}
	seen = []
	while s.state == "recovering":
		if ui_frame(s):
			seen.append(s.world["t"])
	eq("halted at the last batch commit, not raised", [s.state, seen, s.report_new], ["halted", [], false])
	eq("memory at C0, no uncommitted report shown", [s.world["t"], s.world["catchup"] != null, s.world["last_report"]], [0, true, null])
	eq("frozen last batch: t 100, job closed, report 100 ticks", [s.pending["t"], s.pending["catchup"], s.pending["last_report"]["ticks"]], [100, null, 100])
	var frozen: String = noseq(s.pending)
	var halted_raised := 0
	for i in 5:
		if ui_frame(s):
			halted_raised += 1
	eq("not raised while halted", [halted_raised, s.state], [0, "halted"])
	s.store.fault = {}
	var r: Dictionary = s.retry()
	ok("retry ok", r["ok"], r)
	eq("retried payload unchanged", noseq(disk(d)), frozen)
	eq("ready at t 100 with the committed report", [s.state, s.world["t"], s.world["last_report"] == disk(d)["last_report"]], ["ready", 100, true])
	eq("raised by the retry commit", s.report_new, true)
	s.report_new = false
	eq("20 s online (save point at t 115): not raised again", [ui_run(s, 20), s.world["t"], disk(d)["t"]], [0, 120, 115])
	eq("retry again refused", s.retry()["reasons"][0]["code"], "NOTHING_TO_RETRY")
	eq("no double income: econ == 120 plain steps", econ(s.world), econ(ref(w0, 120)))
	s.shutdown()
	begin("S-09 notice first of two batches fails")
	d = seed_dir("s09b", w0)
	wall = A0 + 3700000
	s = open(d, 0)
	s.store.fault = {"write": true}
	seen = []
	while s.state == "recovering":
		if ui_frame(s):
			seen.append(s.world["t"])
	eq("halted at batch 1 (job open), not raised", [s.state, s.pending["t"], s.pending["catchup"] != null, seen, s.report_new], ["halted", 3600, true, [], false])
	s.store.fault = {}
	r = s.retry()
	ok("retry ok", r["ok"], r)
	eq("batch 1 committed, job still open: not raised", [s.world["t"], s.world["catchup"] != null, s.report_new], [3600, true, false])
	seen = []
	while s.state == "recovering":
		if ui_frame(s):
			seen.append([s.world["t"], s.world["catchup"], s.world["last_report"]["ticks"]])
	eq("raised once, with the committed last batch", seen, [[3700, null, 3700]])
	eq("no double income: econ == 3700 plain steps", econ(s.world), econ(ref(w0, 3700)))
	s.shutdown()


## S-10 time fields at 2^53 - 1 (FT-02 §10.1, §9.5; review F04-FULL-02): an online tick that would take
## the anchor (session) or t (Tick.step) past the bound is a failed assertion before it is published
## or saved: HALTED, memory and checkpoint unchanged, nothing to retry, no clamping. Exactly at the
## bound is still a normal tick, published or saved. (Normal online ticks: S-01.)
func case_time_bound() -> void:
	var m: int = Dec.MAX_JSON_INT
	begin("S-10 anchor reaches 2^53-1 at a published tick")
	wall = m - 1000
	var d := seed_dir("s10a", World.new_world(cat, wall))
	var s = open(d)
	eq("opened online at t 0", [s.state, s.world["t"]], ["ready", 0])
	run(s, 1)
	eq("t 1, anchor 2^53-1 published, valid", [s.state, s.world["t"], s.world["wall_consumed_ms"], World.validate(cat, s.world)], ["ready", 1, m, []])
	run(s, 1)
	eq("next tick halts", [s.state, s.message], ["halted", "内部校验失败：int wall_consumed_ms"])
	eq("memory unchanged: t 1, anchor 2^53-1", [s.world["t"], s.world["wall_consumed_ms"]], [1, m])
	eq("checkpoint unchanged: t 0, one generation", [s.ckpt_t, disk(d)["t"], gen_files(d).size()], [0, 0, 1])
	eq("nothing frozen, nothing to retry", [s.pending, s.retry()["reasons"][0]["code"]], [{}, "NOTHING_TO_RETRY"])
	run(s, 3)
	eq("no ticks while halted", [s.world["t"], s.world["wall_consumed_ms"]], [1, m])
	s.shutdown()
	eq("exit commits nothing", [disk(d)["t"], gen_files(d).size()], [0, 1])
	begin("S-10 anchor past 2^53-1 (review counterexample)")
	wall = m - 500
	d = seed_dir("s10b", World.new_world(cat, wall))
	s = open(d)
	eq("opened online at t 0", [s.state, s.world["t"]], ["ready", 0])
	run(s, 1)
	eq("halted, nothing published", [s.state, s.world["t"], s.world["wall_consumed_ms"], s.ckpt_t], ["halted", 0, m - 500, 0])
	eq("memory still valid, disk unchanged", [World.validate(cat, s.world), disk(d)["t"], gen_files(d).size()], [[], 0, 1])
	s.shutdown()
	begin("S-10 anchor reaches 2^53-1 at a save point")
	wall = m - 15000
	d = seed_dir("s10c", World.new_world(cat, wall))
	s = open(d)
	run(s, 15)
	eq("t 15 saved with anchor 2^53-1", [s.state, disk(d)["t"], disk(d)["wall_consumed_ms"], s.ckpt_t], ["ready", 15, m, 15])
	run(s, 1)
	eq("next tick halts; memory and checkpoint unchanged", [s.state, s.world["t"], s.ckpt_t, disk(d)["t"], s.pending], ["halted", 15, 15, 15, {}])
	s.shutdown()
	begin("S-10 t reaches 2^53-1")
	var wt := World.new_world(cat, A0)
	wt["t"] = m - 1
	eq("seed valid", World.validate(cat, wt), [])
	d = seed_dir("s10t", wt)
	s = open(d)
	run(s, 1)
	eq("t 2^53-1 published, valid", [s.state, s.world["t"], World.validate(cat, s.world)], ["ready", m, []])
	run(s, 1)
	eq("next tick halts (Tick.step guard), memory unchanged", [s.state, s.message, s.world["t"], s.world["wall_consumed_ms"], s.ckpt_t], ["halted", "内部校验失败：t + 1 above 2^53 - 1", m, A0 + 1000, m - 1])
	s.shutdown()


## S-05 recovery triggers (FT-02 §10.3): each drops acc and takes credit only from now - anchor.
func case_triggers() -> void:
	begin("S-05 triggers")
	var w0 := boot_world(A0)
	var d := seed_dir("s05", w0)
	var s = open(d)
	run(s, 3)
	# Long frame (>= 5 s): one frame of 5 s -> 5 ticks via a job, not online.
	run(s, 1, 5000)
	eq("long frame -> job of 5", [s.state, s.world["t"], s.world["last_report"]["ticks"]], ["ready", 8, 5])
	# Monotonic step back with 3 s of wall: job of 3.
	wall += 3000
	mono -= 500000
	s.frame()
	eq("mono back -> job of 3", [s.world["t"], s.world["last_report"]["job"], s.world["last_report"]["ticks"]], [11, 2, 3])
	# Skew: 10 s wall in 1 s mono -> 10 ticks from the anchor (online alone would give 1).
	wall += 10000
	mono += 1000000
	s.frame()
	eq("skew -> job of 10", [s.world["t"], s.world["last_report"]["job"], s.world["last_report"]["ticks"]], [21, 3, 10])
	# Wall rollback: skew trigger, gap 0 -> no credit, no job.
	wall -= 60000
	mono += 1000000
	s.frame()
	eq("rollback gives nothing", [s.state, s.world["t"], s.world["next_job"]], ["ready", 21, 4])
	run(s, 2)
	eq("online goes on by mono after rollback", s.world["t"], 23)
	wall += 60000
	s.frame()
	eq("wall back at the anchor: no credit", [s.world["t"], s.world["next_job"], s.world["wall_consumed_ms"] - wall], [23, 4, 0])
	# Resume hint drops acc: 600 ms acc, hint (gap 600 < 1 tick), then 600 ms more -> still no tick.
	run(s, 1, 600)
	s.resume_hint = true
	s.frame()
	eq("hint consumed, no job", [s.world["t"], s.world["next_job"], s.resume_hint], [23, 4, false])
	run(s, 1, 600)
	eq("acc restarted at 0 (600 ms, no tick)", s.world["t"], 23)
	run(s, 1, 400)
	eq("then 1000 ms of mono -> 1 online tick", [s.world["t"], s.world["next_job"]], [24, 4])
	# Resume hint alone (2 s wall, no mono, skew not over 2 s): job of 2; online would run nothing.
	wall += 2000
	s.resume_hint = true
	s.frame()
	eq("hint -> job of 2", [s.world["t"], s.world["next_job"], s.world["last_report"]["ticks"]], [26, 5, 2])
	eq("trigger path econ == 26 plain steps", econ(s.world), econ(ref(w0, 26)))
	s.shutdown()


## Every file of dir (and its subdirs, one level) with its bytes, to prove nothing was written.
func snapshot(dir: String) -> Dictionary:
	var out := {}
	for n in DirAccess.get_files_at(dir):
		out[n] = FileAccess.get_file_as_bytes(dir.path_join(n))
	for sd in DirAccess.get_directories_at(dir):
		for n in DirAccess.get_files_at(dir.path_join(sd)):
			out[sd + "/" + n] = FileAccess.get_file_as_bytes(dir.path_join(sd).path_join(n))
	return out


## S-06 a bankrupt save runs nothing and writes nothing; a read-only second window likewise.
func case_bankrupt_readonly() -> void:
	begin("S-06 bankrupt load")
	var w0 := boot_world(A0)
	var wb: Dictionary = w0.duplicate(true)
	wb["bankrupt"] = 1
	var d := seed_dir("s06", wb)
	var before := snapshot(d)
	wall = A0 + H_MS
	var s = open(d)
	eq("state bankrupt", s.state, "bankrupt")
	eq("no catch-up", [s.world["t"], s.world["catchup"], s.world["next_job"]], [0, null, 1])
	eq("command refused", s.submit("research", ["T1-01"])["reasons"][0]["code"], "BANKRUPT")
	run(s, 30)
	eq("frames run nothing", s.world["t"], 0)
	s.shutdown()
	eq("nothing written (lock released)", snapshot(d), before)
	begin("S-06 read-only")
	d = seed_dir("s06r", w0)
	var s1 = open(d)
	run(s1, 3)
	before = snapshot(d)
	wall += H_MS
	var s2 = open(d)
	eq("second window read-only", s2.state, "readonly")
	run(s2, 30)
	eq("read-only runs nothing", s2.world["t"], 0)
	eq("command refused", s2.submit("build", bootstrap()[0])["reasons"][0]["code"], "READ_ONLY")
	s2.shutdown()
	eq("read-only wrote nothing", snapshot(d), before)
	s1.shutdown()


## S-07 new save: 8 early facilities -> income / RP online -> research T1-01 -> buy F01-E1 -> quit
## -> reopen (same world) -> quit -> reopen 1 h later (catch-up). Each command is saved at once.
func case_new_save() -> void:
	begin("S-07 new save flow")
	var d := fresh("s07")
	var s = open(d)
	eq("new save online", [s.state, s.message, s.last_saved_seq], ["ready", "新档已创建", 1])
	ok("enable F01", s.submit("enable_field", ["F01"])["ok"], "")
	for b in bootstrap():
		var rb: Dictionary = s.submit("build", b)
		ok("build %s at (%d,%d)" % [b[1], b[2], b[3]], rb["ok"], rb)
	eq("8 facilities, 9 saves", [s.world["devices"].size(), s.last_saved_seq], [8, 10])
	eq("coins 2000 - 1020 C", coins(s.world), 980 * 1000000)
	var r: Dictionary = s.submit("research", ["T1-01"])
	eq("research without RP refused", r["reasons"], [{"code": "RP_SHORT", "arg": 120}])
	var rev: int = s.world["fields"][0]["field_rev"]
	r = s.submit("priority", ["F01", "research"])
	ok("F01 research priority", r["ok"], r)
	eq("priority saved, field_rev kept", [disk(d)["fields"][0]["priority"], disk(d)["fields"][0]["field_rev"]],
		["research", rev])
	eq("same priority refused", s.submit("priority", ["F01", "research"])["reasons"][0]["code"], "PRIORITY_SAME")
	run(s, 1)
	eq("bootstrap at research priority: +0.90 C +0.60 RP", [coins(s.world) - 980000000, rp(s.world)], [900000, 600000])
	var n := 1
	while rp(s.world) < 120 * 1000000 and n < 5000:
		run(s, 1)
		n += 1
	ok("120 RP earned online (%d ticks)" % n, n < 5000 and coins(s.world) > 980 * 1000000, n)
	r = s.submit("research", ["T1-01"])
	ok("research T1-01", r["ok"], r)
	eq("command saved at once", [disk(d)["t"], disk(d)["researched"].has("T1-01")], [n, true])
	r = s.submit("buy_expansion", ["F01", "F01-E1"])
	ok("buy F01-E1", r["ok"], r)
	var wb0: Dictionary = Commands.enable_field(cat, World.new_world(cat, A0, false), "F01")["world"]
	for b in bootstrap():
		wb0 = Commands.build(cat, wb0, b[0], b[1], b[2], b[3], b[4])["world"]
	var wr := ref(Commands.set_priority(wb0, "F01", "research")["world"], n)
	# FT-10 T2: each command candidate also gets its one progress call, as the Session does (buy_expansion now
	# records its TUT-04 land mark there).
	var wb: Dictionary = wr
	wr = Tech.research(cat, wr, "T1-01")["world"]
	ProgressF4.advance_candidate(cat, wb, wr, {"kind": "command", "cmd": "research"})
	wb = wr
	wr = Commands.buy_expansion(cat, wr, "F01", "F01-E1")["world"]
	ProgressF4.advance_candidate(cat, wb, wr, {"kind": "command", "cmd": "buy_expansion"})
	eq("flow econ == reference (steps + same commands)", econ(s.world), econ(wr))
	run(s, 10)
	var mem: Dictionary = s.world.duplicate(true)
	s.shutdown()
	eq("quit saved memory", econ(disk(d)), econ(mem))
	s = open(d)
	eq("reopen: loaded, same world", [s.state, s.message, econ(s.world)], ["ready", "已加载存档", econ(mem)])
	s.shutdown()
	wall += H_MS
	s = open(d)
	eq("reopen 1 h later: 3600 ticks", [s.state, s.world["t"] - mem["t"]], ["ready", 3600])
	eq("offline econ == 3600 plain steps", econ(s.world), econ(ref(mem, 3600)))
	ok("expansion and research kept", s.world["researched"].has("T1-01") and \
		World.field_rec(s.world, "F01")["expansions_bought"].has("F01-E1"))
	s.shutdown()

