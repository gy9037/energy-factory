extends SceneTree
## FT-07 S3 session runner (kickoff checklist v0.2 @ b697872: §6.1, §6.2, §7.2, §8; §9 C). The real Session on
## real save dirs under --scratch, fake wall / monotonic clocks and a counter nonce source (nonce_bytes).
## L    strict layout_txn_log (§7.2): World.validate / Codec.decode accept [], 32 entries and every legal shape
##      and reject every bad element; the store recovers past a newest invalid generation (quarantined, kept)
##      and blocks when it is the only one (NO_TRUSTED_WORLD); a bad L is never committed.
## C01  issue, then the UI arrays mutated; replay with the same key, another key, another field; cancel / edit /
##      CONFIRM_OPEN / NEEDS_RECONFIRM; unknown and forged nonces; nonce source failures and L collisions;
##      FIFO 33 in process and across a restart; I bounded and cleared.
## C02  receipts in READY / RECOVERING / BANKRUPT / READ_ONLY / HALTED, across processes and right after a
##      successful retry: same intent -> the original receipt, other -> NONCE_CONFLICT; world hash, seq,
##      seq high-water and files unchanged; no new I or transaction outside READY; READ_ONLY clears I.
## C03  write / readback / rename faults on the layout commit: candidate, nonce and receipt frozen, cancel
##      refused; retry (also after a second failure) or reopen gives exactly one transaction, one settlement,
##      no half layout; COINS_SHORT keeps I; a new round (also via retry) and a takeover do not reuse I.
## C04  two channels, same seed / clocks / auto maintenance: one quotes / issues / cancels / is refused, the
##      other does nothing; worlds, logs, seqs and generation files equal after >= 45 ticks.
## S8   (§6.2 成功新轮, §12 S8, L-10) a new round, direct and by a retry after a failed save: every blueprint
##      file byte for byte (saves and delete marks), list and loads unchanged; L kept; the old nonce gives
##      its receipt as a replay, nothing applied; I empty. A03 only a pending mark: a blueprint save does not
##      set it, a buy-only layout does not, a rotation does; no award; the new round leaves the mark as is.
## Run: HOME=/tmp/godot-home Godot --headless --path <worktree> --script tests/formal/ft07_session_runner.gd \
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
const Reasons = preload("res://src/formal/ui/reasons.gd")
const Layout = preload("res://src/formal/model/layout.gd")
const BlueprintStore = preload("res://src/formal/save/blueprint_store.gd")
const ProgressS8 = preload("res://src/formal/model/progress.gd")

const A0 := 1760000000000
const U := Dec.UC_PER_C
const DEL := "<erase>"
const T2_01_PATH := ["T1-01", "T1-02", "T2-00", "T2-01"]

var cat
var eco
var results: Array = []
var cur := ""
var scratch := ""
var wall := A0
var mono := 1000000
## Counter nonce source: draw k gives the 16 big-endian bytes of k (hex = nonce(k)); draws counts calls.
var nonce_ctr := 0
var draws := 0
## The L-case base world: F01 bootstrap after 5 ticks (t = 5).
var lw: Dictionary = {}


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
	case_log()
	case_c01()
	case_c02()
	case_c03()
	case_c04()
	case_s8()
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
	print("FT07_SESSION checks=%d failures=%d elapsed_ms=%d" % [results.size(), fails.size(), summary["elapsed_ms"]])
	quit(0 if fails.is_empty() and results.size() > 0 else 1)


func ok(name: String, cond: bool, detail = "") -> bool:
	results.append({"case": cur, "name": name, "ok": cond, "detail": str(detail) if not cond else ""})
	return cond


func eq(name: String, got, want) -> bool:
	return ok(name, got == want, "got %s want %s" % [str(got), str(want)])


# ---------------------------------------------------------------- helpers


func begin(name: String) -> void:
	cur = name
	wall = A0
	mono = 1000000


## A new section of the same scenario: the clocks keep running (begin() resets them).
func part(name: String) -> void:
	cur = name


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


## A session on dir with the fake clocks and (unless inject is false) the counter nonce source.
func open(dir: String, budget: int = 1000000000, inject := true):
	var s = Session.new()
	s.wall_clock = func(): return wall
	s.mono_clock = func(): return mono
	if inject:
		s.nonce_bytes = func(): return next_bytes()
	s.budget_us = budget
	s.start(PackedStringArray(["--verification-dir=" + dir]))
	return s


func next_bytes() -> PackedByteArray:
	nonce_ctr += 1
	draws += 1
	return nb(nonce_ctr)


## A source that answers the given values in order, then counter draws; every call counts in draws.
func queued(values: Array) -> Callable:
	var q := values.duplicate()
	return func():
		if q.is_empty():
			return next_bytes()
		draws += 1
		return q.pop_front()


static func nb(k: int) -> PackedByteArray:
	var b := PackedByteArray()
	b.resize(16)
	b.fill(0)
	for i in 8:
		b[15 - i] = (k >> (8 * i)) & 0xff
	return b


static func nonce(k: int) -> String:
	return String.num_int64(k, 16).lpad(32, "0")


static func qkey(k: int) -> String:
	return String.num_int64(k, 16).lpad(64, "0")


## Process killed: memory, I and candidates dropped, no exit save; only the lock is released.
func crash(s) -> void:
	s.store.close()


func run(s, n: int, dms: int = 1000) -> void:
	for i in n:
		wall += dms
		mono += dms * 1000
		s.frame()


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
	out.sort()
	return out


## Highest valid generation on disk ({} when none).
func best(dir: String) -> Dictionary:
	var top := {}
	for n in gen_files(dir):
		var d := Codec.decode(cat, FileAccess.get_file_as_bytes(dir.path_join(n)))
		if d["kind"] == "valid" and (top.is_empty() or d["world"]["seq"] > top["seq"]):
			top = d["world"]
	return top


## Every file of dir and its subdirs (one level) with its bytes, to prove nothing was written.
func snapshot(dir: String) -> Dictionary:
	var out := {}
	for n in DirAccess.get_files_at(dir):
		out[n] = FileAccess.get_file_as_bytes(dir.path_join(n))
	for sd in DirAccess.get_directories_at(dir):
		for n in DirAccess.get_files_at(dir.path_join(sd)):
			out[sd + "/" + n] = FileAccess.get_file_as_bytes(dir.path_join(sd).path_join(n))
	return out


## Only the generation files (and pendings) with their bytes: the write trace without the lock token.
func gens_bytes(dir: String) -> Dictionary:
	var out := {}
	for n in DirAccess.get_files_at(dir):
		if n.begins_with("world-"):
			out[n] = FileAccess.get_file_as_bytes(dir.path_join(n))
	return out


func write_raw(dir: String, name: String, bytes: PackedByteArray) -> void:
	var f := FileAccess.open(dir.path_join(name), FileAccess.WRITE)
	f.store_buffer(bytes)
	f.close()


static func env(txt: String) -> PackedByteArray:
	return JSON.stringify({"payload": txt, "sha256": txt.sha256_text()}, "", true).to_utf8_buffer()


func seed_dir(name: String, w: Dictionary) -> String:
	var d := fresh(name)
	var st := WorldStore.new(cat, d)
	st.open()
	var c: Dictionary = st.commit(w)
	if not c["ok"]:
		push_error("seed commit failed: " + c["error"])
	st.close()
	return d


static func h(w: Dictionary) -> String:
	return Codec.payload_text(w).sha256_text()


func coins(w: Dictionary) -> int:
	return Dec.parse(w["coins_uC"])["v"]


func boot_world(a: int) -> Dictionary:
	var w := World.new_world(cat, a)
	var rc = JSON.parse_string(FileAccess.get_file_as_string(Catalog.DEFAULT_DIR.path_join("reference-cases.json")))
	for b in rc["bootstrap_F01"]:
		w = Commands.build(cat, w, "F01", b["kind"], int(b["anchor"][0]), int(b["anchor"][1]), int(b["rotation"]))["world"]
	return w


static func tg(kind: String, x: int, y: int, rot := 0) -> Dictionary:
	return {"kind": kind, "x": x, "y": y, "rot": rot}


## The rows of field fid as layout targets, without the ids in drop, moves[id] = [x, y, rot] applied, then add.
func plan(w: Dictionary, drop := [], add := [], moves := {}, fid := "F01") -> Array:
	var out: Array = []
	for d in w["devices"]:
		if d["field"] != fid or d["id"] in drop:
			continue
		var m: Array = moves.get(d["id"], [d["x"], d["y"], d["rot"]])
		out.append(tg(d["kind"], m[0], m[1], m[2]))
	out.append_array(add)
	return out


## Sell R1 #8, move G1 #1 / C1 #2, rotate U1 #7, buy two C1 (the A03 plan).
func mixed(w: Dictionary) -> Array:
	return plan(w, [8], [tg("C1", 9, 8), tg("C1", 9, 9)], {1: [2, 6, 0], 2: [3, 2, 0], 7: [6, 5, 1]})


## quote -> issue with the shown key -> apply. The apply result plus nonce, quote_key and the quote.
func txn(s, items: Array, fid := "F01") -> Dictionary:
	var q: Dictionary = s.layout_quote(fid, items)
	var iss: Dictionary = s.layout_issue_nonce(fid, items, q["quote_key"])
	if not iss["ok"]:
		return {"ok": false, "reasons": iss["reasons"], "receipt": null, "nonce": null, "quote_key": q["quote_key"], "q": q}
	var r: Dictionary = s.layout_apply(fid, iss["nonce"], q["quote_key"])
	r["nonce"] = iss["nonce"]
	r["quote_key"] = q["quote_key"]
	r["q"] = q
	return r


static func codes(a: Array) -> Array:
	var out: Array = []
	for x in a:
		out.append(x["code"])
	return out


static func nonces(w: Dictionary) -> Array:
	var out: Array = []
	for e in w["layout_txn_log"]:
		out.append(e["nonce"])
	return out


func dev_ids(w: Dictionary) -> Array:
	var out: Array = []
	for d in w["devices"]:
		out.append(d["id"])
	return out


# ---------------------------------------------------------------- L: strict layout_txn_log (§7.2)


func entry(k: int, t := 0) -> Dictionary:
	return {"v": "layout-txn-1", "nonce": nonce(k), "field": "F01", "quote_key": qkey(k), "t": t,
		"result": {"ok": true, "net_C": "86", "sold": [8], "moved": [1, 2, 7], "bought": [9, 10]}}


static func mut(e: Dictionary, k: String, v, in_result := false) -> Dictionary:
	var c: Dictionary = e.duplicate(true)
	var d: Dictionary = c["result"] if in_result else c
	if typeof(v) == TYPE_STRING and v == DEL:
		d.erase(k)
	else:
		d[k] = v
	return c


func many(n: int) -> Array:
	var out: Array = []
	for i in n:
		out.append(entry(100 + i, i % 6))
	return out


## [World.validate problems, codec kind, codec error, decoded log] of the L base world with log.
func verdict(log) -> Array:
	var w: Dictionary = lw.duplicate(true)
	w["layout_txn_log"] = log
	var d := Codec.decode(cat, Codec.envelope_bytes(w))
	return [World.validate(cat, w), d["kind"], d["error"], d["world"]["layout_txn_log"] if d["kind"] == "valid" else null]


func case_log() -> void:
	begin("L accept")
	lw = boot_world(A0)
	for i in 5:
		Tick.step(cat, eco, lw)
	var e0 := entry(1, 3)
	var e_int := mut(entry(2, 0), "result", {"ok": true, "net_C": "-86", "sold": [], "moved": [], "bought": []})
	var e_max := mut(entry(3, 5), "result", {"ok": true, "net_C": "9223372036854775807", "sold": [Dec.MAX_JSON_INT],
		"moved": [999], "bought": [8]})
	var e_zero := mut(mut(entry(4, 5), "net_C", "0", true), "field", "F02")
	var accepted := {
		"the old empty []": [],
		"one entry": [e0],
		"32 entries (the full window)": many(32),
		"negative net_C, no ids (identity layout), t = 0": [e_int],
		"net_C int64 max, id 2^53-1, ids not current devices, t = world t": [e_max],
		"net_C 0 on F02; the same ids in two entries (only per entry unique)": [e0, e_zero, mut(entry(5, 1), "field", "F02")],
	}
	for name in accepted:
		var log: Array = accepted[name]
		eq("accepted: %s -> validate [], codec valid, the log decoded as written" % name, verdict(log),
			[[], "valid", "", log])
	begin("L reject")
	var rejected := [
		["log is an object", {}, "txn_log type", "layout_txn_log 不是数组"],
		["log is null", null, "txn_log type", "layout_txn_log 不是数组"],
		["33 entries", many(33), "txn_log size 33 > 32", ""],
		["entry is a string", ["x"], "txn_log[0] keys", ""],
		["entry is an array", [[1]], "txn_log[0] keys", ""],
		["entry without t", [mut(e0, "t", DEL)], "txn_log[0] keys", ""],
		["entry with an extra key", [mut(e0, "extra", 1)], "txn_log[0] keys", ""],
		["unknown version layout-txn-2", [mut(e0, "v", "layout-txn-2")], "txn_log[0] v", ""],
		["version not a string", [mut(e0, "v", 1)], "txn_log[0] v", ""],
		["nonce upper case", [mut(e0, "nonce", nonce(10).to_upper())], "txn_log[0] nonce", ""],
		["nonce 31 hex", [mut(e0, "nonce", nonce(1).substr(1))], "txn_log[0] nonce", ""],
		["nonce 33 hex", [mut(e0, "nonce", "0" + nonce(1))], "txn_log[0] nonce", ""],
		["nonce not hex", [mut(e0, "nonce", nonce(1).substr(1) + "g")], "txn_log[0] nonce", ""],
		["nonce a number", [mut(e0, "nonce", 1)], "txn_log[0] nonce", ""],
		["nonce twice in the window", [e0, mut(entry(1, 0), "field", "F02")], "txn_log[1] nonce repeated", ""],
		["quote_key 63 hex", [mut(e0, "quote_key", qkey(1).substr(1))], "txn_log[0] quote_key", ""],
		["quote_key upper case", [mut(e0, "quote_key", qkey(10).to_upper())], "txn_log[0] quote_key", ""],
		["quote_key null", [mut(e0, "quote_key", null)], "txn_log[0] quote_key", ""],
		["unknown field F99", [mut(e0, "field", "F99")], "txn_log[0] field", ""],
		["field empty", [mut(e0, "field", "")], "txn_log[0] field", ""],
		["field a number", [mut(e0, "field", 1)], "txn_log[0] field", ""],
		["t -1", [mut(e0, "t", -1)], "txn_log[0] t", ""],
		["t = world t + 1", [mut(e0, "t", 6)], "txn_log[0] t", ""],
		["t a string", [mut(e0, "t", "3")], "txn_log[0] t", ""],
		["t 1.5", [mut(e0, "t", 1.5)], "txn_log[0] t", "数值"],
		["result an array", [mut(e0, "result", [])], "txn_log[0] result keys", ""],
		["result without bought", [mut(e0, "bought", DEL, true)], "txn_log[0] result keys", ""],
		["result with an extra key", [mut(e0, "x", 1, true)], "txn_log[0] result keys", ""],
		["ok false (only successes are logged)", [mut(e0, "ok", false, true)], "txn_log[0] result ok", ""],
		["ok 1", [mut(e0, "ok", 1, true)], "txn_log[0] result ok", ""],
		["ok \"true\"", [mut(e0, "ok", "true", true)], "txn_log[0] result ok", ""],
		["ok null", [mut(e0, "ok", null, true)], "txn_log[0] result ok", ""],
		["net_C +86", [mut(e0, "net_C", "+86", true)], "txn_log[0] net_C", ""],
		["net_C 086", [mut(e0, "net_C", "086", true)], "txn_log[0] net_C", ""],
		["net_C -0", [mut(e0, "net_C", "-0", true)], "txn_log[0] net_C", ""],
		["net_C 86.0", [mut(e0, "net_C", "86.0", true)], "txn_log[0] net_C", ""],
		["net_C empty", [mut(e0, "net_C", "", true)], "txn_log[0] net_C", ""],
		["net_C a number", [mut(e0, "net_C", 86, true)], "txn_log[0] net_C", ""],
		["sold not an array", [mut(e0, "sold", 8, true)], "txn_log[0] sold type", ""],
		["sold id 0", [mut(e0, "sold", [0], true)], "txn_log[0] sold id", ""],
		["moved id -1", [mut(e0, "moved", [-1], true)], "txn_log[0] moved id", ""],
		["bought id a string", [mut(e0, "bought", ["9"], true)], "txn_log[0] bought id", ""],
		["bought id 2^53", [mut(e0, "bought", [Dec.MAX_JSON_INT + 1], true)], "txn_log[0] bought id", "数值"],
		["sold id 1.5", [mut(e0, "sold", [1.5], true)], "txn_log[0] sold id", "数值"],
		["sold [8, 8]", [mut(e0, "sold", [8, 8], true)], "txn_log[0] sold id 8 repeated", ""],
		["id 8 sold and moved in one entry", [mut(e0, "moved", [8, 1], true)], "txn_log[0] moved id 8 repeated", ""],
	]
	for c in rejected:
		var v := verdict(c[1])
		var dec_ok: bool = v[2] == "不变量：" + c[2] if c[3] == "" else v[2].begins_with(c[3])
		ok("rejected: %s -> validate [%s], codec invalid (%s)" % [c[0], c[2], "不变量" if c[3] == "" else c[3]],
			v[0] == [c[2]] and v[1] == "invalid" and dec_ok, v.slice(0, 3))
	var nolog: Dictionary = lw.duplicate(true)
	nolog.erase("layout_txn_log")
	eq("a payload without layout_txn_log is invalid (field set), never read as []",
		Codec.decode(cat, env(Codec.payload_text(nolog)))["error"], "payload 字段集不符")
	begin("L store")
	var good: Dictionary = lw.duplicate(true)
	good["layout_txn_log"] = [e0]
	var bad: Dictionary = good.duplicate(true)
	bad["seq"] = 2
	bad["layout_txn_log"] = [mut(e0, "v", "layout-txn-2")]
	var d := seed_dir("l_rec", good)
	var bad_bytes := Codec.envelope_bytes(bad)
	write_raw(d, "world-2.json", bad_bytes)
	var s = open(d)
	eq("newest generation with an unknown log version: recovered from world-1 (ready, its log)",
		[s.state, s.world["seq"], s.world["layout_txn_log"]], ["ready", 1, [e0]])
	var qf: Array = DirAccess.get_files_at(d.path_join("quarantine")) if DirAccess.dir_exists_absolute(d.path_join("quarantine")) else []
	eq("the bad generation is quarantined byte for byte, not repaired or deleted",
		[gen_files(d).has("world-2.json"), qf.size(), FileAccess.get_file_as_bytes(d.path_join("quarantine").path_join(qf[0])) == bad_bytes if qf.size() == 1 else false],
		[false, 1, true])
	var r: Dictionary = s.layout_apply("F01", e0["nonce"], e0["quote_key"])
	eq("the loaded log is L: its entry answers as a receipt (replayed)", [r["ok"], r["replayed"], r["receipt"]], [true, true, e0])
	s.shutdown()
	d = fresh("l_blk")
	var b1: Dictionary = bad.duplicate(true)
	b1["seq"] = 1
	write_raw(d, "world-1.json", Codec.envelope_bytes(b1))
	var before := snapshot(d)
	s = open(d)
	eq("the only generation invalid: blocked", s.state, "blocked")
	eq("no trusted world: quote / issue / apply all NO_TRUSTED_WORLD (the file's entry is no receipt)",
		[codes(s.layout_quote("F01", [])["reasons"]), codes(s.layout_issue_nonce("F01", [], qkey(1))["reasons"]),
		codes(s.layout_apply("F01", e0["nonce"], e0["quote_key"])["reasons"])],
		[["NO_TRUSTED_WORLD"], ["NO_TRUSTED_WORLD"], ["NO_TRUSTED_WORLD"]])
	s.shutdown()
	eq("the invalid original is kept, nothing written or quarantined", snapshot(d), before)
	d = fresh("l_st")
	var st := WorldStore.new(cat, d)
	st.open()
	var c: Dictionary = st.commit(b1)
	st.close()
	ok("the store refuses to commit a bad log (read-back check), no generation file",
		not c["ok"] and str(c["error"]).begins_with("读回校验失败：不变量：txn_log[0] v") and gen_files(d).is_empty(), [c, gen_files(d)])
	d = seed_dir("l_mem", good)
	s = open(d)
	before = snapshot(d)
	s.world["layout_txn_log"].append(e0.duplicate(true))
	r = s.submit("priority", ["F01", "research"])
	eq("a bad L in memory is never committed: the next command is INVARIANT, model fault (HALTED, nothing to retry)",
		[codes(r["reasons"]), s.state, s.pending.is_empty()], [["INVARIANT"], "halted", true])
	eq("nothing written", snapshot(d), before)
	crash(s)
	begin("L texts")
	for code in ["BAD_NONCE", "BAD_QUOTE_KEY", "NONCE_CONFLICT", "NONCE_UNKNOWN", "NONCE_GENERATION_FAILED",
			"CONFIRM_OPEN", "PENDING_TXN", "NO_TRUSTED_WORLD", "NEEDS_RECONFIRM"]:
		var t := Reasons.text(cat, {"code": code, "arg": nonce(1)})
		ok("%s has its own Chinese text: %s" % [code, t], not t.begins_with(code) and t != "", t)
	eq("replayed receipt text", Reasons.replayed(e0), "此前已应用（t=3），本次没有重复执行")


# ---------------------------------------------------------------- C01: issue / replay / cancel / sources / FIFO


static func why(code: String, arg = null) -> Dictionary:
	return {"code": code, "arg": arg}


func case_c01() -> void:
	begin("C01 issue and apply")
	var d := seed_dir("c01", boot_world(A0))
	var s = open(d)
	eq("opened online", s.state, "ready")
	var w0: Dictionary = s.world.duplicate(true)
	var items := mixed(s.world)
	var q: Dictionary = s.layout_quote("F01", items)
	ok("setup: the mixed plan quotes with no issue and enough coins", q["ok"] and q["issues"].is_empty() and q["funding"]["ok"],
		[q["reasons"], q["issues"], q["funding"]])
	var qk: String = q["quote_key"] if q["ok"] else ""
	var qi: Array = q["items"].duplicate(true) if q["ok"] else []
	var snap := snapshot(d)
	var k0 := nonce_ctr
	var iss: Dictionary = s.layout_issue_nonce("F01", items, qk)
	var n: String = iss["nonce"] if iss["ok"] else ""
	eq("issued: the next counter nonce, one item in I holding the normalised intent",
		[iss["ok"], n, s.layout_issued.keys(), s.layout_issued.get(n, {}).get("intent", {}).get("items")],
		[true, nonce(k0 + 1), [n], qi])
	eq("issuing writes nothing and leaves memory as it was", [snapshot(d) == snap, h(s.world) == h(w0)], [true, true])
	items[0]["x"] = 0
	items[1]["kind"] = "R1"
	items.append(tg("C1", 1, 1))
	q["items"][0]["x"] = 0
	if iss["quote"] != null:
		iss["quote"]["items"].clear()
	eq("the UI's arrays changed after issue (items, shown quote, issue quote): I's intent copy unchanged",
		s.layout_issued.get(n, {}).get("intent", {}).get("items"), qi)
	var t0: int = s.world["t"]
	var r: Dictionary = s.layout_apply("F01", n, qk)
	var want := {"v": "layout-txn-1", "nonce": n, "field": "F01", "quote_key": qk, "t": t0,
		"result": {"ok": true, "net_C": Dec.fmt(q["net_C"]), "sold": [8], "moved": [1, 2, 7], "bought": [9, 10]}}
	eq("applied from the issued copy, not the mutated arrays: the §7.2 receipt, not replayed",
		[r["ok"], r["replayed"], r["receipt"]], [true, false, want])
	eq("published = committed generation 2; its log is the receipt; I and pending empty",
		[h(best(d)) == h(s.world), s.last_saved_seq, s.world["layout_txn_log"], s.layout_issued, s.layout_pending],
		[true, 2, [want], {}, {}])
	eq("one settlement (coins - net) and the planned rows (R1 #8 gone, C1 #9 / #10 new)",
		[coins(s.world), dev_ids(s.world)], [coins(w0) - q["net_C"] * U, [1, 2, 3, 4, 5, 6, 7, 9, 10]])
	if r["receipt"] != null:
		r["receipt"]["result"]["sold"].append(77)
	eq("the returned receipt shares no container with L", s.world["layout_txn_log"], [want])

	begin("C01 replay")
	snap = snapshot(d)
	var hw: int = s.store.seq_hw
	var hs := h(s.world)
	r = s.layout_apply("F01", n, qk)
	eq("same field and key again: the original receipt, replayed, nothing quoted",
		[r["ok"], r["replayed"], r["receipt"], r["quote"]], [true, true, want, null])
	eq("another valid key: NONCE_CONFLICT", s.layout_apply("F01", n, qkey(7))["reasons"], [why("NONCE_CONFLICT", n)])
	eq("another field F02: NONCE_CONFLICT", s.layout_apply("F02", n, qk)["reasons"], [why("NONCE_CONFLICT", n)])
	eq("an unknown field: UNKNOWN_FIELD (row 1, before L)", codes(s.layout_apply("F99", n, qk)["reasons"]), ["UNKNOWN_FIELD"])
	eq("replays and conflicts wrote nothing: files, seq high-water, memory", [snapshot(d) == snap, s.store.seq_hw, h(s.world)], [true, hw, hs])

	begin("C01 cancel and edit")
	var it2 := plan(s.world, [], [], {7: [6, 5, 0]})
	var q2: Dictionary = s.layout_quote("F01", it2)
	var it3 := plan(s.world, [9])
	var q3: Dictionary = s.layout_quote("F01", it3)
	ok("setup: two more plans quote ok with different keys", q2["ok"] and q3["ok"] and q2["quote_key"] != q3["quote_key"], [q2["reasons"], q3["reasons"]])
	var n2 = s.layout_issue_nonce("F01", it2, q2["quote_key"])["nonce"]
	eq("cancel: n leaves I", [s.layout_drop_nonce(n2)["ok"], s.layout_issued], [true, {}])
	eq("apply after cancel: NONCE_UNKNOWN, nothing written",
		[codes(s.layout_apply("F01", n2, q2["quote_key"])["reasons"]), snapshot(d) == snap], [["NONCE_UNKNOWN"], true])
	eq("cancel again: NONCE_UNKNOWN", codes(s.layout_drop_nonce(n2)["reasons"]), ["NONCE_UNKNOWN"])
	var n3 = s.layout_issue_nonce("F01", it2, q2["quote_key"])["nonce"]
	eq("a second confirmation while one is open: CONFIRM_OPEN, I keeps one item",
		[codes(s.layout_issue_nonce("F01", it3, q3["quote_key"])["reasons"]), s.layout_issued.keys()], [["CONFIRM_OPEN"], [n3]])
	eq("n3 with another plan's key: NONCE_CONFLICT, I kept",
		[s.layout_apply("F01", n3, q3["quote_key"])["reasons"], s.layout_issued.keys()], [[why("NONCE_CONFLICT", n3)], [n3]])
	eq("n3 on another field: NONCE_CONFLICT, I kept",
		[s.layout_apply("F02", n3, q2["quote_key"])["reasons"], s.layout_issued.keys()], [[why("NONCE_CONFLICT", n3)], [n3]])
	s.layout_drop_nonce(n3)
	var n4 = s.layout_issue_nonce("F01", it3, q3["quote_key"])["nonce"]
	eq("edited (old cancelled, new confirmed): the old one is unknown, only the new one in I",
		[codes(s.layout_apply("F01", n3, q2["quote_key"])["reasons"]), s.layout_issued.keys()], [["NONCE_UNKNOWN"], [n4]])
	eq("nothing written by cancel / edit / conflicts", snapshot(d) == snap, true)
	r = s.layout_apply("F01", n4, q3["quote_key"])
	eq("the edited plan applies: C1 #9 sold, I empty",
		[r["ok"], r["receipt"]["result"]["sold"] if r["ok"] else null, s.layout_issued], [true, [9], {}])

	begin("C01 reconfirm")
	var it5 := plan(s.world, [10])
	var q5: Dictionary = s.layout_quote("F01", it5)
	var ri: Dictionary = s.layout_issue_nonce("F01", it5, q2["quote_key"])
	eq("issue with a key that is not this plan's now: NEEDS_RECONFIRM with the new preview, nothing issued",
		[codes(ri["reasons"]), ri["nonce"], ri["quote"]["quote_key"] if ri["quote"] != null else null, s.layout_issued],
		[["NEEDS_RECONFIRM"], null, q5["quote_key"], {}])
	eq("issue with a malformed key: BAD_QUOTE_KEY",
		[codes(s.layout_issue_nonce("F01", it5, "abc")["reasons"]), codes(s.layout_issue_nonce("F01", it5, null)["reasons"])],
		[["BAD_QUOTE_KEY"], ["BAD_QUOTE_KEY"]])
	ri = s.layout_issue_nonce("F01", [tg("C1", 99, 99)], q5["quote_key"])
	ok("issue of an unplaceable plan: its own refusal, nothing issued",
		"OUT_OF_FIELD" in codes(ri["reasons"]) and ri["nonce"] == null and s.layout_issued.is_empty(), ri["reasons"])
	var n6 = s.layout_issue_nonce("F01", it5, q5["quote_key"])["nonce"]
	var rb: Dictionary = s.submit("build", ["F01", "C1", 9, 8, 0])
	eq("setup: a build changes F01 while n6 is open (I kept by the command's commit)", [rb["ok"], s.layout_issued.keys()], [true, [n6]])
	snap = snapshot(d)
	r = s.layout_apply("F01", n6, q5["quote_key"])
	eq("apply after the field changed: NEEDS_RECONFIRM with a new preview, I ended, nothing written",
		[codes(r["reasons"]), r["quote"] != null and r["quote"]["quote_key"] != q5["quote_key"], s.layout_issued, snapshot(d) == snap],
		[["NEEDS_RECONFIRM"], true, {}, true])
	eq("the ended confirmation is unknown afterwards", codes(s.layout_apply("F01", n6, q5["quote_key"])["reasons"]), ["NONCE_UNKNOWN"])

	begin("C01 unknown and forged")
	snap = snapshot(d)
	eq("a well-formed nonce never issued: NONCE_UNKNOWN", codes(s.layout_apply("F01", nonce(999999), q5["quote_key"])["reasons"]), ["NONCE_UNKNOWN"])
	for bad_n in ["XYZ", nonce(2748).to_upper(), nonce(1).substr(1), nonce(1) + "0", 5, null, ""]:
		eq("forged nonce %s: BAD_NONCE" % var_to_str(bad_n), s.layout_apply("F01", bad_n, q5["quote_key"])["reasons"], [why("BAD_NONCE")])
	eq("every row-1 error listed together", codes(s.layout_apply("F99", "x", "y")["reasons"]), ["UNKNOWN_FIELD", "BAD_NONCE", "BAD_QUOTE_KEY"])
	eq("cancel of a forged / unknown nonce: NONCE_UNKNOWN",
		[codes(s.layout_drop_nonce("x")["reasons"]), codes(s.layout_drop_nonce(nonce(999999))["reasons"])], [["NONCE_UNKNOWN"], ["NONCE_UNKNOWN"]])
	eq("nothing written, I empty", [snapshot(d) == snap, s.layout_issued], [true, {}])

	begin("C01 nonce source")
	var it7 := plan(s.world)
	var q7: Dictionary = s.layout_quote("F01", it7)
	var b17 := nb(1)
	b17.append(0)
	var a16: Array = []
	a16.resize(16)
	a16.fill(0)
	var bads := {"0 bytes": PackedByteArray(), "15 bytes": nb(1).slice(1), "17 bytes": b17, "a 32-hex String": nonce(77),
		"null": null, "an Array of 16 ints": a16}
	for name in bads:
		draws = 0
		s.nonce_bytes = queued([bads[name]])
		ri = s.layout_issue_nonce("F01", it7, q7["quote_key"])
		eq("source gives %s: NONCE_GENERATION_FAILED after that one draw, I empty (no fallback)" % name,
			[codes(ri["reasons"]), ri["nonce"], draws, s.layout_issued], [["NONCE_GENERATION_FAILED"], null, 1, {}])
	var lb := nb(k0 + 1)
	var col: Array = []
	for i in 15:
		col.append(lb)
	draws = 0
	s.nonce_bytes = queued(col)
	ri = s.layout_issue_nonce("F01", it7, q7["quote_key"])
	eq("15 draws colliding with L, the 16th fresh: issued with the 16th",
		[ri["ok"], ri["nonce"], draws], [true, nonce(nonce_ctr), 16])
	s.layout_drop_nonce(ri["nonce"])
	col.append(lb)
	draws = 0
	s.nonce_bytes = queued(col)
	ri = s.layout_issue_nonce("F01", it7, q7["quote_key"])
	eq("16 draws all colliding with L: NONCE_GENERATION_FAILED, no 17th draw, I empty",
		[codes(ri["reasons"]), draws, s.layout_issued], [["NONCE_GENERATION_FAILED"], 16, {}])
	eq("nothing written by any source failure", snapshot(d) == snap, true)
	s.shutdown()
	var dr := seed_dir("c01r", boot_world(A0))
	var sr = open(dr, 1000000000, false)
	var qr: Dictionary = sr.layout_quote("F01", plan(sr.world))
	var a1: Dictionary = sr.layout_issue_nonce("F01", plan(sr.world), qr["quote_key"])
	sr.layout_drop_nonce(a1["nonce"])
	var a2: Dictionary = sr.layout_issue_nonce("F01", plan(sr.world), qr["quote_key"])
	ok("the real source (Crypto, 16 bytes): 32 lowercase hex, two draws differ",
		a1["ok"] and a2["ok"] and World.is_hex(a1["nonce"], 32) and World.is_hex(a2["nonce"], 32) and a1["nonce"] != a2["nonce"], [a1["nonce"], a2["nonce"]])
	sr.shutdown()

	begin("C01 FIFO 33")
	d = seed_dir("c01f", boot_world(A0))
	s = open(d)
	var ns: Array = []
	var ks: Array = []
	var recs: Array = []
	var coins0 := coins(s.world)
	var rev0: int = World.field_rec(s.world, "F01")["field_rev"]
	for i in 33:
		r = txn(s, plan(s.world))
		if not r["ok"]:
			ok("identity transaction %d" % i, false, r["reasons"])
			break
		ns.append(r["nonce"])
		ks.append(r["quote_key"])
		recs.append(r["receipt"])
	eq("33 identity transactions: 33 generations, field_rev +33, coins unchanged (net 0), I empty",
		[ns.size(), s.last_saved_seq, World.field_rec(s.world, "F01")["field_rev"] - rev0, coins(s.world), s.layout_issued],
		[33, 34, 33, coins0, {}])
	if ns.size() != 33:
		s.shutdown()
		return
	eq("the log keeps the newest 32 in order; the first is out", nonces(s.world), ns.slice(1))
	snap = snapshot(d)
	eq("the evicted first nonce is outside the window: NONCE_UNKNOWN (no receipt, no new transaction)",
		codes(s.layout_apply("F01", ns[0], ks[0])["reasons"]), ["NONCE_UNKNOWN"])
	eq("the oldest kept (#2) and the newest (#33) answer their receipts",
		[s.layout_apply("F01", ns[1], ks[1])["receipt"], s.layout_apply("F01", ns[32], ks[32])["receipt"]], [recs[1], recs[32]])
	eq("nothing written by these answers", snapshot(d) == snap, true)
	var qo: Dictionary = s.layout_quote("F01", plan(s.world))
	var no = s.layout_issue_nonce("F01", plan(s.world), qo["quote_key"])["nonce"]
	crash(s)
	s = open(d)
	eq("restart: the same L from disk, I empty", [nonces(s.world), s.layout_issued], [ns.slice(1), {}])
	eq("after restart: evicted -> NONCE_UNKNOWN, #2 / #33 -> their receipts, the open confirmation -> NONCE_UNKNOWN",
		[codes(s.layout_apply("F01", ns[0], ks[0])["reasons"]), s.layout_apply("F01", ns[1], ks[1])["receipt"],
		s.layout_apply("F01", ns[32], ks[32])["receipt"], codes(s.layout_apply("F01", no, qo["quote_key"])["reasons"])],
		[["NONCE_UNKNOWN"], recs[1], recs[32], ["NONCE_UNKNOWN"]])
	s.shutdown()


# ---------------------------------------------------------------- C02: receipts in every state


## The receipt (n, qk) and new work in the current state of s: same intent -> rc replayed; another key /
## field -> NONCE_CONFLICT; a preview is answered; a new confirmation and a never-issued nonce get the state
## refusal ("" = READY: issued and cancelled, NONCE_UNKNOWN); files, seq high-water and memory unchanged.
func receipts_in(s, d: String, rc: Dictionary, n: String, qk: String, refusal: String) -> void:
	var st: String = s.state
	var snap := snapshot(d)
	var hw: int = s.store.seq_hw
	var hs := h(s.world)
	var r: Dictionary = s.layout_apply("F01", n, qk)
	eq("%s: same field and key -> the original receipt, replayed, nothing quoted" % st,
		[r["ok"], r["replayed"], r["receipt"], r["quote"]], [true, true, rc, null])
	eq("%s: another key / another field -> NONCE_CONFLICT" % st,
		[s.layout_apply("F01", n, qkey(5))["reasons"], s.layout_apply("F02", n, qk)["reasons"]],
		[[why("NONCE_CONFLICT", n)], [why("NONCE_CONFLICT", n)]])
	var items := plan(s.world)
	var q: Dictionary = s.layout_quote("F01", items)
	ok("%s: the read-only preview is answered" % st, q["ok"], q["reasons"])
	var qk2: String = q["quote_key"] if q["ok"] else qkey(1)
	var iss: Dictionary = s.layout_issue_nonce("F01", items, qk2)
	if refusal == "":
		eq("%s: a new confirmation is issued and can be cancelled" % st,
			[iss["ok"], s.layout_drop_nonce(iss["nonce"])["ok"], s.layout_issued], [true, true, {}])
	else:
		eq("%s: no new confirmation (%s), I empty" % [st, refusal],
			[codes(iss["reasons"]), iss["nonce"], s.layout_issued], [[refusal], null, {}])
	var unk := "NONCE_UNKNOWN" if refusal == "" else refusal
	eq("%s: a well-formed nonce never issued -> %s, no transaction" % [st, unk],
		codes(s.layout_apply("F01", nonce(888888), qk2)["reasons"]), [unk])
	eq("%s: files, seq high-water and memory unchanged" % st, [snapshot(d) == snap, s.store.seq_hw, h(s.world)], [true, hw, hs])


func case_c02() -> void:
	begin("C02 READY")
	var d := seed_dir("c02", boot_world(A0))
	var s = open(d)
	var r := txn(s, mixed(s.world))
	ok("setup: the mixed transaction applied", r["ok"], r["reasons"])
	if not r["ok"]:
		s.shutdown()
		return
	var n: String = r["nonce"]
	var qk: String = r["quote_key"]
	var rc: Dictionary = r["receipt"]
	receipts_in(s, d, rc, n, qk, "")

	part("C02 HALTED")
	s.store.fault = {"write": true}
	var rh: Dictionary = s.submit("priority", ["F01", "research"])
	eq("setup: a command's save fails -> HALTED", [codes(rh["reasons"]), s.state], [["SAVE_FAILED"], "halted"])
	receipts_in(s, d, rc, n, qk, "HALTED")
	s.store.fault = {}

	part("C02 RECOVERING after retry")
	wall += 100000
	s.budget_us = 0
	var rr: Dictionary = s.retry()
	eq("setup: retry commits, then RECOVERING (100 s to catch up, no budget)", [rr["ok"], s.state], [true, "recovering"])
	receipts_in(s, d, rc, n, qk, "RECOVERING")
	settle(s)
	eq("caught up: READY", s.state, "ready")
	s.shutdown()

	part("C02 RECOVERING on open")
	wall += 100000
	s = open(d, 0)
	eq("setup: another process opens 100 s later with no budget: RECOVERING", s.state, "recovering")
	receipts_in(s, d, rc, n, qk, "RECOVERING")
	settle(s)
	eq("caught up: READY, the receipt still answers", [s.state, s.layout_apply("F01", n, qk)["receipt"]], ["ready", rc])

	part("C02 READ_ONLY window")
	var s2 = open(d)
	eq("setup: a second window on the same dir is READ_ONLY", s2.state, "readonly")
	receipts_in(s2, d, rc, n, qk, "READ_ONLY")
	s2.shutdown()

	part("C02 READ_ONLY clears I")
	var it := plan(s.world)
	var q: Dictionary = s.layout_quote("F01", it)
	var no = s.layout_issue_nonce("F01", it, q["quote_key"])["nonce"]
	eq("setup: one open confirmation", s.layout_issued.keys(), [no])
	s.store.seq_hw = Dec.MAX_JSON_INT
	var rs: Dictionary = s.layout_apply("F01", no, q["quote_key"])
	eq("its commit finds the sequence exhausted: SAVE_FAILED, READ_ONLY; I, candidate and frozen transaction cleared; nothing published",
		[codes(rs["reasons"]), s.state, s.layout_issued, s.pending, s.layout_pending, nonces(s.world)],
		[["SAVE_FAILED"], "readonly", {}, {}, {}, [n]])
	eq("the cleared confirmation now answers READ_ONLY", codes(s.layout_apply("F01", no, q["quote_key"])["reasons"]), ["READ_ONLY"])
	receipts_in(s, d, rc, n, qk, "READ_ONLY")
	s.shutdown()

	part("C02 BANKRUPT")
	var wb: Dictionary = best(d)
	wb["bankrupt"] = 1
	var db := seed_dir("c02b", wb)
	s = open(db)
	eq("setup: a saved bankrupt world with the receipt in L opens BANKRUPT", [s.state, nonces(s.world).has(n)], ["bankrupt", true])
	receipts_in(s, db, rc, n, qk, "BANKRUPT")
	var rn: Dictionary = s.new_round()
	eq("new round from BANKRUPT: READY, the log kept, the receipt still answers",
		[rn["ok"], s.state, s.layout_apply("F01", n, qk)["receipt"]], [true, "ready", rc])
	s.shutdown()


# ---------------------------------------------------------------- C03: layout commit faults, pending retry


const FAULTS := [{"write": true}, {"readback": true}, {"rename": "absent"}, {"rename": "other"}]
const PLANNED_IDS := [1, 2, 3, 4, 5, 6, 7, 9, 10]


## A session on a fresh boot world in dir name with the mixed plan issued: [session, dir, w0, nonce, quote].
func issued_mixed(name: String) -> Array:
	var d := seed_dir(name, boot_world(A0))
	var s = open(d)
	var items := mixed(s.world)
	var q: Dictionary = s.layout_quote("F01", items)
	var iss: Dictionary = s.layout_issue_nonce("F01", items, q["quote_key"] if q["ok"] else qkey(1))
	ok("setup: the mixed plan issued", iss["ok"], iss["reasons"])
	return [s, d, s.world.duplicate(true), iss["nonce"] if iss["ok"] else nonce(1), q]


func receipt_of(w0: Dictionary, n: String, q: Dictionary) -> Dictionary:
	return {"v": "layout-txn-1", "nonce": n, "field": "F01", "quote_key": q["quote_key"], "t": w0["t"],
		"result": {"ok": true, "net_C": Dec.fmt(q["net_C"]), "sold": [8], "moved": [1, 2, 7], "bought": [9, 10]}}


func case_c03() -> void:
	for f in FAULTS:
		c03_fault(f)
	c03_more()


## One store fault on the layout commit: frozen, refused, retried (also after a second failure), reopened;
## then the same fault and a crash instead of a retry.
func c03_fault(f: Dictionary) -> void:
	var tag: String = JSON.stringify(f)
	begin("C03 %s retry" % tag)
	var a := issued_mixed("c03")
	var s = a[0]
	var d: String = a[1]
	var w0: Dictionary = a[2]
	var n: String = a[3]
	var q: Dictionary = a[4]
	var want := receipt_of(w0, n, q)
	var paid: int = coins(w0) - q["net_C"] * U
	s.store.fault = f
	var r: Dictionary = s.layout_apply("F01", n, q["quote_key"])
	eq("the commit fails: SAVE_FAILED, HALTED, nothing published (memory, L), no receipt",
		[codes(r["reasons"]), s.state, h(s.world) == h(w0), r["receipt"], r["replayed"]], [["SAVE_FAILED"], "halted", true, null, false])
	if s.pending.is_empty():
		ok("a candidate is frozen", false, s.message)
		crash(s)
		return
	eq("frozen together: the candidate (log = the receipt, one settlement, the planned rows), n and its receipt; n stays in I",
		[s.pending["layout_txn_log"], coins(s.pending), dev_ids(s.pending), s.layout_pending, s.layout_issued.keys()],
		[[want], paid, PLANNED_IDS, {"nonce": n, "field": "F01", "quote_key": q["quote_key"], "receipt": want}, [n]])
	var frozen := Codec.payload_text(s.pending)
	var hw: int = s.store.seq_hw
	eq("cancel of the frozen transaction: PENDING_TXN, still frozen",
		[codes(s.layout_drop_nonce(n)["reasons"]), s.layout_issued.keys(), s.layout_pending.get("nonce")], [["PENDING_TXN"], [n], n])
	eq("the same apply again and a new confirmation: HALTED; no second candidate, no commit attempt",
		[codes(s.layout_apply("F01", n, q["quote_key"])["reasons"]),
		codes(s.layout_issue_nonce("F01", plan(s.world), q["quote_key"])["reasons"]), Codec.payload_text(s.pending) == frozen, s.store.seq_hw],
		[["HALTED"], ["HALTED"], true, hw])
	var r2: Dictionary = s.retry()
	eq("retry with the fault still there: SAVE_FAILED; the same payload still frozen with n and its receipt",
		[codes(r2["reasons"]), s.state, Codec.payload_text(s.pending) == frozen, s.layout_pending.get("receipt"), h(s.world) == h(w0)],
		[["SAVE_FAILED"], "halted", true, want, true])
	s.store.fault = {}
	r2 = s.retry()
	eq("retry without the fault: committed and published; I, candidate and frozen transaction cleared; READY",
		[r2["ok"], s.state, s.layout_issued, s.layout_pending, s.pending], [true, "ready", {}, {}, {}])
	var b := best(d)
	eq("exactly one transaction on disk and in memory: log [receipt], coins - net once, the planned rows (no half layout)",
		[b["layout_txn_log"], coins(b), dev_ids(b), h(b) == h(s.world)], [[want], paid, PLANNED_IDS, true])
	eq("afterwards the same apply answers the receipt (replayed); retry has nothing left",
		[s.layout_apply("F01", n, q["quote_key"])["receipt"], codes(s.retry()["reasons"])], [want, ["NOTHING_TO_RETRY"]])
	s.shutdown()
	s = open(d)
	eq("reopen: the same single transaction; the receipt answers",
		[nonces(s.world), coins(s.world), s.layout_apply("F01", n, q["quote_key"])["receipt"]], [[n], paid, want])
	s.shutdown()

	begin("C03 %s crash" % tag)
	a = issued_mixed("c03c")
	s = a[0]
	d = a[1]
	w0 = a[2]
	n = a[3]
	q = a[4]
	s.store.fault = f
	r = s.layout_apply("F01", n, q["quote_key"])
	eq("setup: the commit fails (HALTED)", [codes(r["reasons"]), s.state], [["SAVE_FAILED"], "halted"])
	crash(s)
	s = open(d)
	eq("reopen after the crash: no transaction (old log, coins and rows), the nonce unknown, I empty",
		[s.state, nonces(s.world), coins(s.world), dev_ids(s.world), codes(s.layout_apply("F01", n, q["quote_key"])["reasons"]), s.layout_issued],
		["ready", [], coins(w0), dev_ids(w0), ["NONCE_UNKNOWN"], {}])
	var r3 := txn(s, mixed(s.world))
	eq("the plan confirmed again: one transaction with a new nonce, one settlement",
		[r3["ok"], r3["nonce"] != n, nonces(s.world), coins(s.world)], [true, true, [r3["nonce"]], paid])
	s.shutdown()


## rename done, COINS_SHORT, new round (also via retry) and takeover.
func c03_more() -> void:
	begin("C03 rename done")
	var a := issued_mixed("c03d")
	var s = a[0]
	var d: String = a[1]
	var want := receipt_of(a[2], a[3], a[4])
	s.store.fault = {"rename": "done"}
	var r: Dictionary = s.layout_apply("F01", a[3], a[4]["quote_key"])
	eq("rename reports an error but this candidate is under the final name: committed, the receipt, nothing frozen",
		[r["ok"], r["receipt"], s.state, s.layout_pending, s.layout_issued, nonces(best(d))], [true, want, "ready", {}, {}, [a[3]]])
	s.shutdown()

	begin("C03 COINS_SHORT keeps I")
	var wl := boot_world(A0)
	var buy := plan(wl, [], [tg("C1", 9, 8)])
	var ql: Dictionary = Layout.quote(cat, eco, wl, {"field": "F01", "items": buy})
	var need: int = ql["net_C"] * U if ql["ok"] else 0
	ok("setup: buying one C1 costs something", ql["ok"] and need > 0, ql["reasons"])
	wl["coins_uC"] = Dec.fmt(need - 2 * U)
	d = seed_dir("c03s", wl)
	s = open(d)
	var q: Dictionary = s.layout_quote("F01", buy)
	eq("setup: the preview shows the funding short (not an issue, not in the key)",
		[q["ok"], q["issues"], codes([q["funding"]["reason"]]) if q["ok"] and q["funding"]["reason"] != null else null, q["quote_key"]],
		[true, [], ["COINS_SHORT"], ql["quote_key"]])
	var iss: Dictionary = s.layout_issue_nonce("F01", buy, q["quote_key"])
	eq("the player may still confirm it", iss["ok"], true)
	var n: String = iss["nonce"] if iss["ok"] else nonce(1)
	var snap := snapshot(d)
	r = s.layout_apply("F01", n, q["quote_key"])
	eq("apply: COINS_SHORT; I kept, READY, nothing written",
		[codes(r["reasons"]), s.layout_issued.keys(), s.state, snapshot(d) == snap], [["COINS_SHORT"], [n], "ready", true])
	var k := 0
	while coins(s.world) < need and k < 60:
		run(s, 1)
		k += 1
	r = s.layout_apply("F01", n, q["quote_key"])
	eq("after %d online ticks of income the same confirmation applies: one transaction, I empty" % k,
		[r["ok"], nonces(s.world), s.layout_issued, k > 0 and k < 60], [true, [n], {}, true])
	s.shutdown()

	begin("C03 new round")
	d = seed_dir("c03n", boot_world(A0))
	s = open(d)
	var r0: int = s.world["round_index"]
	q = s.layout_quote("F01", plan(s.world))
	n = s.layout_issue_nonce("F01", plan(s.world), q["quote_key"])["nonce"]
	var rn: Dictionary = s.new_round()
	eq("a new round in READY: committed, I cleared; the old confirmation is unknown",
		[rn["ok"], s.world["round_index"], s.layout_issued, codes(s.layout_apply("F01", n, q["quote_key"])["reasons"])],
		[true, r0 + 1, {}, ["NONCE_UNKNOWN"]])
	var one := [tg("C1", 3, 3)]
	q = s.layout_quote("F01", one)
	n = s.layout_issue_nonce("F01", one, q["quote_key"])["nonce"]
	s.store.fault = {"write": true}
	rn = s.new_round()
	eq("a new round whose save fails: HALTED, memory the round before, I kept until a commit",
		[codes(rn["reasons"]), s.state, s.world["round_index"], s.layout_issued.keys()], [["SAVE_FAILED"], "halted", r0 + 1, [n]])
	s.store.fault = {}
	rn = s.retry()
	eq("retry commits the new round: I cleared; the old confirmation is unknown, not applied on the new round",
		[rn["ok"], s.state, s.world["round_index"], s.layout_issued, codes(s.layout_apply("F01", n, q["quote_key"])["reasons"]), s.world["layout_txn_log"]],
		[true, "ready", r0 + 2, {}, ["NONCE_UNKNOWN"], []])
	s.shutdown()

	begin("C03 takeover")
	d = seed_dir("c03t", boot_world(A0))
	var s1 = open(d)
	var it := mixed(s1.world)
	q = s1.layout_quote("F01", it)
	var n1 = s1.layout_issue_nonce("F01", it, q["quote_key"])["nonce"]
	var s2 = open(d)
	eq("setup: the second window READ_ONLY with a lock conflict, I empty", [s2.state, s2.lock_conflict, s2.layout_issued], ["readonly", true, {}])
	s2.takeover(PackedStringArray(["--verification-dir=" + d]))
	eq("after the takeover the second window writes; the first window's confirmation is not in its I (unknown)",
		[s2.state, s2.layout_issued, codes(s2.layout_apply("F01", n1, q["quote_key"])["reasons"])], ["ready", {}, ["NONCE_UNKNOWN"]])
	r = s1.layout_apply("F01", n1, q["quote_key"])
	eq("the first window's apply: its lock is gone, SAVE_FAILED, HALTED, nothing on disk",
		[codes(r["reasons"]), s1.state, nonces(best(d))], [["SAVE_FAILED"], "halted", []])
	var rt := txn(s2, mixed(s2.world))
	eq("the new writer confirms the plan itself: one transaction with its own nonce",
		[rt["ok"], rt["nonce"] != n1, nonces(best(d))], [true, true, [rt["nonce"]]])
	eq("the first window's retry still fails (no lock); the disk keeps one transaction",
		[codes(s1.retry()["reasons"]), nonces(best(d))], [["SAVE_FAILED"], [rt["nonce"]]])
	crash(s1)
	s2.shutdown()
	s = open(d)
	eq("reopen: one transaction; the first window's nonce unknown",
		[nonces(s.world), codes(s.layout_apply("F01", n1, q["quote_key"])["reasons"])], [[rt["nonce"]], ["NONCE_UNKNOWN"]])
	s.shutdown()


# ---------------------------------------------------------------- C04: layout dialog work has no side effect


## Boot world with T2-01 researched, F01 auto maintenance on and G1 #1 left with 20 s of life, so the run
## crosses an expiry, an automatic paid repair and periodic saves.
func maint_world() -> Dictionary:
	var w := boot_world(A0)
	w["rp_uRP"] = Dec.fmt(100000 * U)
	for id in T2_01_PATH:
		var r: Dictionary = Tech.research(cat, w, id)
		ok("setup: research %s" % id, r["ok"], r["reasons"])
		if r["ok"]:
			w = r["world"]
	var rs: Dictionary = Commands.field_switch(cat, w, "F01", "auto_maint", true)
	ok("setup: F01 auto maintenance on", rs["ok"], rs["reasons"])
	if rs["ok"]:
		w = rs["world"]
	World.device(w, 1)["life_ms"] = 20000
	return w


func case_c04() -> void:
	begin("C04 two channels")
	var w := maint_world()
	var da := seed_dir("c04a", w)
	var db := seed_dir("c04b", w)
	var sa = open(da)
	var sb = open(db)
	eq("setup: both online on the same world", [sa.state, sb.state, h(sa.world) == h(sb.world)], ["ready", "ready", true])
	var reps := [0, 0]
	var odd: Array = []
	var ops := 0
	var held := ""
	var hk := ""
	for i in 50:
		wall += 1000
		mono += 1000000
		sa.frame()
		sb.frame()
		for c in 2:
			var sx = sa if c == 0 else sb
			if not sx.last_step.get("auto_repairs", []).is_empty():
				reps[c] += 1
		var got: Array = []
		var wnt: Array = []
		match i % 5:
			0:
				var it := mixed(sa.world)
				var q: Dictionary = sa.layout_quote("F01", it)
				var iss: Dictionary = sa.layout_issue_nonce("F01", it, q["quote_key"] if q["ok"] else qkey(1))
				held = iss["nonce"] if iss["ok"] else ""
				hk = q["quote_key"] if q["ok"] else ""
				got = [iss["ok"]]
				wnt = [true]
			1:
				got = [codes(sa.layout_apply("F01", held, qkey(9))["reasons"]), codes(sa.layout_apply("F02", held, hk)["reasons"])]
				wnt = [["NONCE_CONFLICT"], ["NONCE_CONFLICT"]]
			2:
				got = [codes(sa.layout_issue_nonce("F01", plan(sa.world), hk)["reasons"]),
					codes(sa.layout_apply("F01", nonce(777000 + i), hk)["reasons"]), codes(sa.layout_apply("F01", "zz", hk)["reasons"])]
				wnt = [["CONFIRM_OPEN"], ["NONCE_UNKNOWN"], ["BAD_NONCE"]]
			3:
				got = [sa.layout_drop_nonce(held)["ok"], codes(sa.layout_issue_nonce("F01", plan(sa.world), qkey(3))["reasons"])]
				wnt = [true, ["NEEDS_RECONFIRM"]]
			4:
				got = [codes(sa.layout_drop_nonce(held)["reasons"]), codes(sa.layout_apply("F01", held, hk)["reasons"]),
					"OUT_OF_FIELD" in codes(sa.layout_quote("F01", [tg("C1", 99, 99)])["reasons"])]
				wnt = [["NONCE_UNKNOWN"], ["NONCE_UNKNOWN"], true]
		ops += 1
		if got != wnt:
			odd.append([i, got, wnt])
	eq("channel A: %d rounds of quote / issue / conflict / unknown / reconfirm / cancel, all answered as expected, none applied" % ops, odd, [])
	eq("both channels after 50 ticks: same world (hash), empty logs, same seq and high-water, same generation files byte for byte",
		[h(sa.world) == h(sb.world), sa.world["layout_txn_log"], sb.world["layout_txn_log"], sa.last_saved_seq == sb.last_saved_seq,
		sa.store.seq_hw == sb.store.seq_hw, gens_bytes(da) == gens_bytes(db)], [true, [], [], true, true, true])
	ok("the run crossed periodic saves and automatic maintenance on both sides alike",
		reps[0] > 0 and reps[0] == reps[1] and sa.last_saved_seq >= 4,
		[reps, sa.last_saved_seq, World.device(sa.world, 1)])
	sa.shutdown()
	sb.shutdown()
	eq("after both exits: the generation files still equal", gens_bytes(da) == gens_bytes(db), true)


# ---------------------------------------------------------------- S8 new round / A03 pending


## Every file under blueprints/<field>/ with its bytes (save generations, delete marks, any residue).
func bp_snap(dir: String) -> Dictionary:
	var out := {}
	var root := dir.path_join("blueprints")
	if not DirAccess.dir_exists_absolute(root):
		return out
	for f in DirAccess.get_directories_at(root):
		for n in DirAccess.get_files_at(root.path_join(f)):
			out[f + "/" + n] = FileAccess.get_file_as_bytes(root.path_join(f).path_join(n))
	return out


static func a03(w: Dictionary) -> bool:
	return World.field_rec(w, "F01")["ach"]["a03_pending"]


func case_s8() -> void:
	begin("S8 new round keeps blueprints")
	var d := seed_dir("s8nr", boot_world(A0))
	var s = open(d)
	var bs = BlueprintStore.new(cat, s.store)
	var g0 := gens_bytes(d)
	var ba: Dictionary = bs.save("F01", null, "S8 甲", plan(s.world))
	var bb: Dictionary = bs.save("F01", null, "S8 乙", mixed(s.world))
	var bc: Dictionary = bs.save("F01", null, "S8 丙", [tg("C1", 3, 3)])
	var dc: Dictionary = bs.delete("F01", bc["id"])
	eq("setup: three blueprints saved, one deleted; no world generation written, A03 not pending",
		[ba["ok"], bb["ok"], bc["ok"], dc["ok"], gens_bytes(d) == g0, a03(s.world)], [true, true, true, true, true, false])
	var r1: Dictionary = txn(s, mixed(s.world))
	eq("a transaction that really moves / rotates rows: committed, A03 pending, no achievement awarded (FT-06, L-10)",
		[r1["ok"], a03(s.world), s.world["achievements"]], [true, true, ProgressS8.default_achievements()])
	var bp0 := bp_snap(d)
	var list0: Dictionary = bs.list("F01")
	var ra: Dictionary = bs.read("F01", ba["id"])
	var rb: Dictionary = bs.read("F01", bb["id"])
	var l0: Array = s.world["layout_txn_log"].duplicate(true)
	eq("before the new round: 3 blueprint files (2 saves, 1 delete mark), list 3 IDs / 2 used, both loads ok, L one entry",
		[bp0.size(), list0["entries"].size(), list0["used"], ra["ok"], rb["ok"], l0.size()], [3, 3, 2, true, true, 1])
	var r0: int = s.world["round_index"]
	var one := [tg("C1", 3, 3)]
	var q1: Dictionary = s.layout_quote("F01", one)
	var n1: String = s.layout_issue_nonce("F01", one, q1["quote_key"])["nonce"]
	eq("a confirmation issued before the new round is held in I", [n1 != "", s.layout_issued.has(n1)], [true, true])
	var rn: Dictionary = s.new_round()
	eq("new round committed: round + 1, no device, I empty, the confirmation issued before it unknown",
		[rn["ok"], s.world["round_index"], dev_ids(s.world), s.layout_issued, codes(s.layout_apply("F01", n1, q1["quote_key"])["reasons"])],
		[true, r0 + 1, [], {}, ["NONCE_UNKNOWN"]])
	eq("blueprint files byte for byte as before (saves and the delete mark); list and loads unchanged; the deleted one stays deleted",
		[bp_snap(d) == bp0, bs.list("F01") == list0, bs.read("F01", ba["id"]) == ra, bs.read("F01", bb["id"]) == rb, bs.read("F01", bc["id"])["kind"]],
		[true, true, true, true, "deleted"])
	eq("the layout log (receipt window) is kept", s.world["layout_txn_log"], l0)
	eq("new round clears this round's field counters and keeps no award (FT-06 contract §4)",
		[World.field_rec(s.world, "F01")["ach"], s.world["achievements"]],
		[ProgressS8.default_field_ach(r0 + 1), ProgressS8.default_achievements()])
	var w1 := h(s.world)
	var g1 := gens_bytes(d)
	var rp: Dictionary = s.layout_apply("F01", r1["nonce"], r1["quote_key"])
	eq("the old nonce on the new round: its original receipt as a replay; nothing applied or written, still no device",
		[rp["ok"], rp["replayed"], rp["receipt"] == r1["receipt"], h(s.world) == w1, gens_bytes(d) == g1, dev_ids(s.world)],
		[true, true, true, true, true, []])
	part("S8 new round by retry keeps blueprints")
	var q: Dictionary = s.layout_quote("F01", one)
	var n: String = s.layout_issue_nonce("F01", one, q["quote_key"])["nonce"]
	s.store.fault = {"write": true}
	rn = s.new_round()
	eq("a new round whose save fails: HALTED, the round before, blueprint files untouched",
		[codes(rn["reasons"]), s.state, s.world["round_index"], bp_snap(d) == bp0], [["SAVE_FAILED"], "halted", r0 + 1, true])
	s.store.fault = {}
	rn = s.retry()
	eq("retry commits it: round + 2, I empty, the old confirmation unknown; blueprint files, list and loads unchanged; L kept",
		[rn["ok"], s.world["round_index"], s.layout_issued, codes(s.layout_apply("F01", n, q["quote_key"])["reasons"]),
			bp_snap(d) == bp0, bs.list("F01") == list0, bs.read("F01", ba["id"]) == ra, s.world["layout_txn_log"]],
		[true, r0 + 2, {}, ["NONCE_UNKNOWN"], true, true, true, l0])
	s.shutdown()

	begin("S8 A03 pending only")
	d = seed_dir("s8a3", boot_world(A0))
	s = open(d)
	bs = BlueprintStore.new(cat, s.store)
	g0 = gens_bytes(d)
	var w0 := h(s.world)
	var bm: Dictionary = bs.save("F01", null, "S8 移动", mixed(s.world))
	eq("saving a moving layout as a blueprint only: no world change or generation, A03 not pending",
		[bm["ok"], h(s.world) == w0, gens_bytes(d) == g0, a03(s.world)], [true, true, true, false])
	rn = s.new_round()
	var r2: Dictionary = txn(s, one)
	var bought: Array = r2["receipt"]["result"]["bought"] if r2["ok"] else []
	eq("on the new round a buy-only layout: committed, nothing moved, A03 not pending",
		[r2["ok"], rn["ok"], bought.size(), r2["receipt"]["result"]["moved"] if r2["ok"] else null, a03(s.world)], [true, true, 1, [], false])
	var r3: Dictionary = txn(s, [tg("C1", 3, 3, 1)])
	eq("rotating that device in place: A03 pending, the receipt lists it as moved; still no award",
		[r3["ok"], a03(s.world), r3["receipt"]["result"]["moved"] if r3["ok"] else null, s.world["achievements"]],
		[true, true, bought, ProgressS8.default_achievements()])
	s.shutdown()
