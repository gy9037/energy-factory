extends SceneTree
## FT-07 S4 blueprint store runner (kickoff checklist v0.2 @ b697872: §7.2, §8; §9 B01–B04; L-05, L-06).
## The real BlueprintStore on a real WorldStore (seeded with the F01 bootstrap world, layout_txn_log [])
## under --scratch, with a counter ID source (id_bytes) unless a case replaces it.
## B01  file name / payload / envelope binding; 256 KiB before parse (a valid file padded to 262144 bytes
##      loads, one byte more is unknown and not parsed); names of 1 / 40 / 41 code points, trim, controls;
##      extra economy fields, wrong types / rot, out of field / terrain / overlap refused (in memory and in a
##      file); unbought land and missing research are saved, apply refuses them.
## B02  new ID / next gen / save as; newest 3 healthy gens kept; 32 logical IDs (gens, pending residue and
##      delete marks not counted, read-only ones counted); delete frees a share; write / readback / rename
##      (absent, done, other) / clean faults; a corrupt newest gen falls back, is never overwritten or removed.
## B03  missing rules invalid; future / mismatch / unknown read-only, never skipped or written over; the
##      seeded [] world still opens unchanged; corrupt originals kept; gen / id / op / field binding;
##      existing target or pending refused; high-water over pending / damaged / directory names, gen
##      2^53 - 1, over-range names; random collisions, 16-try exhaustion, a failing random source.
## B04  delete faults; delete committed + clean failure + restart: never revived; a damaged or future delete
##      mark blocks (no fall-back); read-only and lost-lock writes refused; symlinked field dir, blueprints
##      dir, final name, pending and target; hard-linked pending / target / old gen (all inside --scratch).
## B05  static non-regular save guard (FT-07/FT-02): world target/pending FIFO and socket, a directory and a
##      regular file under the target, target links to FIFO/socket; blueprint target/pending FIFO, socket,
##      directory, regular file and link to FIFO/socket; member_kind on regular/dir/FIFO/socket/link/absent.
##      On a case-insensitive volume, World-2.JSON / World-2.JSON.pending and the uppercase blueprint names
##      (regular and FIFO) must be refused without replacing or truncating the alias either.
##      Each refusal leaves the node type/bytes and the store as they were; normal saves still succeed.
## Run: HOME=<scratch home> Godot --headless --path <worktree> --script tests/formal/ft07_store_runner.gd \
##        ++ --scratch=<abs dir> --out=<abs json path>
## Writes only under --scratch and to --out. Exit code 0 only if every check passed.

const Catalog = preload("res://src/formal/content/catalog.gd")
const World = preload("res://src/formal/model/world.gd")
const Commands = preload("res://src/formal/model/commands.gd")
const Dec = preload("res://src/formal/model/dec.gd")
const Econ = preload("res://src/formal/model/econ.gd")
const Codec = preload("res://src/formal/save/codec.gd")
const WorldStore = preload("res://src/formal/save/world_store.gd")
const BlueprintStore = preload("res://src/formal/save/blueprint_store.gd")
const Layout = preload("res://src/formal/model/layout.gd")

const A0 := 1760000000000
const DEL := "<erase>"
const MAXG := 9007199254740991

var cat
var eco
var results: Array = []
var cur := ""
var scratch := ""
## Counter ID source: draw k gives the 16 big-endian bytes of k (hex = hid(k)); draws counts calls.
var ctr := 0
var draws := 0
var boot: Dictionary = {}
## Bootstrap F01 rows as layout targets, and two shorter legal layouts.
var IT_A: Array = []
var IT_B: Array = []
var IT_C: Array = []
## root -> hash of the world committed by mkstore.
var seed_hash := {}


func _initialize() -> void:
	var out := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.substr(6)
		elif a.begins_with("--scratch="):
			scratch = a.substr(10)
	var t0 := Time.get_ticks_msec()
	cur = "B-00"
	if not scratch.is_absolute_path() or scratch.length() < 8:
		ok("--scratch is an absolute path", false, scratch)
		_finish(out, t0)
		return
	cat = Catalog.load_dir()["catalog"]
	eco = Econ.load_dir()["eco"]
	boot = boot_world(A0)
	IT_A = plan(boot)
	IT_B = IT_A.slice(0, 2)
	IT_C = IT_A.slice(1, 2)
	ok("fixture layouts are legal", norm_ok(IT_A) and norm_ok(IT_B) and norm_ok(IT_C) and IT_A.size() > 3, IT_A)
	case_b01()
	case_b02()
	case_b03()
	case_b04()
	case_b05()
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
	print("FT07_STORE checks=%d failures=%d elapsed_ms=%d" % [results.size(), fails.size(), summary["elapsed_ms"]])
	quit(0 if fails.is_empty() and results.size() > 0 else 1)


func ok(name: String, cond: bool, detail = "") -> bool:
	results.append({"case": cur, "name": safe(name), "ok": cond, "detail": safe(str(detail)) if not cond else ""})
	return cond


## s with every C0 / C1 control written as \uXXXX (JSON.stringify leaves some of them raw).
static func safe(s: String) -> String:
	var out := ""
	for i in s.length():
		var c := s.unicode_at(i)
		out += "\\u%04x" % c if c <= 0x1F or (c >= 0x7F and c <= 0x9F) else s[i]
	return out


func eq(name: String, got, want) -> bool:
	return ok(name, got == want, "got %s want %s" % [str(got), str(want)])


# ---------------------------------------------------------------- helpers


func begin(name: String) -> void:
	cur = name


## An empty dir scratch/name (removed first with everything in it; links are removed, never followed).
func fresh(name: String) -> String:
	var d := scratch.path_join(name)
	if DirAccess.dir_exists_absolute(d) or FileAccess.file_exists(d):
		OS.execute("/bin/rm", ["-rf", d])
	DirAccess.make_dir_recursive_absolute(d)
	return d


## A BlueprintStore on a new WorldStore over scratch/name holding the writer lock, the bootstrap world
## committed as world-1 unless seed is false.
func mkstore(name: String, seed := true):
	var d := fresh(name)
	return attach(d, seed)


func attach(d: String, seed := false):
	var ws = WorldStore.new(cat, d)
	ws.open()
	if seed:
		var c: Dictionary = ws.commit(boot)
		if not c["ok"]:
			push_error("seed commit failed: " + c["error"])
		else:
			seed_hash[d] = h(c["world"])
	var bs = BlueprintStore.new(cat, ws)
	bs.id_bytes = func(): return next_bytes()
	return bs


## The process ends (the lock released, as the S3 crash helper) and a new one opens the same root.
func restart(bs):
	var root: String = bs.ws.root
	bs.ws.close()
	return attach(root)


func next_bytes() -> PackedByteArray:
	ctr += 1
	draws += 1
	return nb(ctr)


## A source answering values in order, then counter draws; every call counts in draws.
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


static func hid(k: int) -> String:
	return String.num_int64(k, 16).lpad(32, "0")


static func fn(id: String, gen: int, op := "save") -> String:
	return BlueprintStore.file_name(id, gen, op)


static func bdir(bs, f := "F01") -> String:
	return String(bs.ws.root).path_join("blueprints").path_join(f)


static func tg(kind: String, x: int, y: int, rot := 0) -> Dictionary:
	return {"kind": kind, "x": x, "y": y, "rot": rot}


func boot_world(a: int) -> Dictionary:
	var w := World.new_world(cat, a)
	var rc = JSON.parse_string(FileAccess.get_file_as_string(Catalog.DEFAULT_DIR.path_join("reference-cases.json")))
	for b in rc["bootstrap_F01"]:
		w = Commands.build(cat, w, "F01", b["kind"], int(b["anchor"][0]), int(b["anchor"][1]), int(b["rotation"]))["world"]
	return w


func plan(w: Dictionary, fid := "F01") -> Array:
	var out: Array = []
	for d in w["devices"]:
		if d["field"] == fid:
			out.append(tg(d["kind"], d["x"], d["y"], d["rot"]))
	return out


func norm(items: Array, f := "F01") -> Array:
	return Layout.normalize_intent(cat, f, items)["items"]


func norm_ok(items: Array, f := "F01") -> bool:
	return Layout.normalize_intent(cat, f, items)["ok"]


## The first cell of field f where a C1 at rot 0 is a legal layout.
func free_cell(f: String) -> Array:
	for y in cat.fields[f]["h"]:
		for x in cat.fields[f]["w"]:
			if norm_ok([tg("C1", x, y)], f):
				return [tg("C1", x, y)]
	return []


static func has_reason(arr: Array, code: String, arg) -> bool:
	for r in arr:
		if r.get("code") == code and r.get("arg") == arg:
			return true
	return false


static func h(w: Dictionary) -> String:
	return Codec.payload_text(w).sha256_text()


## Sorted names (files and dirs) of d; [] when d does not exist.
static func files(d: String) -> Array:
	if not DirAccess.dir_exists_absolute(d):
		return []
	var out: Array = Array(DirAccess.get_files_at(d)) + Array(DirAccess.get_directories_at(d))
	out.sort()
	return out


## Every name of d with its bytes ("<dir>" for a directory): to prove nothing was written.
static func snap(d: String) -> Dictionary:
	var out := {}
	for n in files(d):
		var p := d.path_join(n)
		out[n] = FileAccess.get_file_as_bytes(p) if FileAccess.file_exists(p) else "<dir>"
	return out


## The world-* files of root with their bytes.
static func wfiles(root: String) -> Dictionary:
	var out := {}
	for n in DirAccess.get_files_at(root):
		if n.begins_with("world-"):
			out[n] = FileAccess.get_file_as_bytes(root.path_join(n))
	return out


## Gens of the names of ID id with op (save | delete | pending) in d, ascending.
static func gens(d: String, id: String, op := "save") -> Array:
	var out: Array = []
	for n in files(d):
		var pn := BlueprintStore.parse_name(n)
		if not pn.is_empty() and pn["id"] == id and pn["op"] == op:
			out.append(pn["gen"])
	out.sort()
	return out


static func rd(path: String) -> PackedByteArray:
	return FileAccess.get_file_as_bytes(path) if FileAccess.file_exists(path) else PackedByteArray()


static func write_raw(path: String, bytes: PackedByteArray) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_buffer(bytes)
	f.close()


## Plants bytes as name n in the field dir of bs (created when missing).
static func put(bs, n: String, bytes: PackedByteArray, f := "F01") -> void:
	DirAccess.make_dir_recursive_absolute(bdir(bs, f))
	write_raw(bdir(bs, f).path_join(n), bytes)


## Keeps the first half of a file: a truncated envelope.
static func trunc(path: String) -> void:
	var b := rd(path)
	write_raw(path, b.slice(0, b.size() / 2))


static func env(txt: String) -> PackedByteArray:
	return JSON.stringify({"payload": txt, "sha256": txt.sha256_text()}, "", true).to_utf8_buffer()


## A schema-1 payload of id / gen / op (as the store writes it) with over applied (DEL erases a key).
func pl(id: String, gen: int, op := "save", name := "x", items = null, over := {}, field := "F01") -> Dictionary:
	var p := {"blueprint_id": id, "content": Catalog.CONTENT_ID, "field": field,
		"format": BlueprintStore.FORMAT, "gen": gen, "items": norm(IT_C) if items == null else items,
		"name": name, "op": op, "rules": World.RULES, "schema": 1}
	for k in over:
		if typeof(over[k]) == TYPE_STRING and over[k] == DEL:
			p.erase(k)
		else:
			p[k] = over[k]
	return p


static func txt(p: Dictionary) -> String:
	return JSON.stringify(p, "", true)


func penv(p: Dictionary) -> PackedByteArray:
	return env(txt(p))


static func ln_s(src: String, dst: String) -> bool:
	return OS.execute("/bin/ln", ["-s", src, dst]) == 0 and is_link_at(dst)


static func ln_hard(src: String, dst: String) -> bool:
	return OS.execute("/bin/ln", [src, dst]) == 0 and FileAccess.file_exists(dst) and not is_link_at(dst)


static func is_link_at(p: String) -> bool:
	var da := DirAccess.open(p.get_base_dir())
	return da != null and da.is_link(p)


## true when root's volume treats names case-insensitively (4.7.2 needs an instance for the query).
static func case_insensitive(root: String) -> bool:
	var da := DirAccess.open(root)
	return da != null and not da.is_case_sensitive(root)


## Opens root with a new WorldStore (then closes it): {status, readonly, notes, world_hash, log}.
func world_open(root: String) -> Dictionary:
	var ws = WorldStore.new(cat, root)
	var o: Dictionary = ws.open()
	var out := {"status": o["status"], "readonly": o["readonly"], "notes": o["notes"],
		"world_hash": h(o["world"]) if o["world"] != null else "", "log": o["world"]["layout_txn_log"] if o["world"] != null else null}
	ws.close()
	return out


static func notes_have(notes: Array, s: String) -> bool:
	for n in notes:
		if String(n).find(s) >= 0:
			return true
	return false


## B03 old [] world: blueprint I/O never touched the world files; the seeded world still opens (loaded,
## same hash, empty layout_txn_log).
func world_kept(root: String, before: Dictionary) -> void:
	eq("world files untouched by blueprint I/O", wfiles(root), before)
	var o := world_open(root)
	ok("the seeded [] world still opens unchanged", o["status"] == "loaded" and o["world_hash"] == seed_hash.get(root, "?")
		and o["log"] == [], o)


## Plants bytes as the only committed name of the fresh ID k (op / gen) and returns read() of it.
func probe(bs, k: int, bytes: PackedByteArray, op := "save", gen := 1) -> Dictionary:
	put(bs, fn(hid(k), gen, op), bytes)
	return bs.read("F01", hid(k))


## read() of a planted single save file: invalid with the reason in its note (nothing to load).
func is_invalid(r: Dictionary, why: String) -> bool:
	return not r["ok"] and r["kind"] == "invalid" and r["notes"].size() == 1 and String(r["notes"][0]).find(why) >= 0 \
		and String(r["error"]).find("所有版本都已损坏") >= 0


# ---------------------------------------------------------------- B01


func case_b01() -> void:
	begin("B01-name")
	var bs = mkstore("b01")
	var root: String = bs.ws.root
	var w0 := wfiles(root)
	var d := bdir(bs)
	var r: Dictionary = bs.save("F01", null, "a", IT_A)
	ok("1 code point saved at gen 1", r["ok"] and r["committed"] and r["gen"] == 1 and r["name"] == "a"
		and r["cleanup_warning"] == "", r)
	eq("file name is <id>.<gen16>.json, never the player name", files(d), [r["id"] + ".0000000000000001.json"])
	var n40 := "图".repeat(40)
	r = bs.save("F01", null, n40, IT_A)
	ok("40 code points saved", r["ok"] and r["name"] == n40, r)
	var e40 := "😀".repeat(40)
	r = bs.save("F01", null, e40, IT_A)
	ok("40 astral code points saved", r["ok"] and r["name"] == e40 and bs.read("F01", r["id"])["name"] == e40, r)
	var before := snap(d)
	var c0 := ctr
	var bad := ["图".repeat(41), "😀".repeat(41), "a".repeat(41), "", "   ", char(0x3000) + char(0xA0),
		"a" + char(9) + "b", "名字" + char(10), "a" + char(13), char(0x1F) + "a", "a" + char(0x7F), "a" + char(0x80),
		"a" + char(0x85), "a" + char(0x9F), 7, null, ["a"]]
	for i in bad.size():
		r = bs.save("F01", null, bad[i], IT_A)
		ok("name refused #%d %s" % [i, JSON.stringify(bad[i])], not r["ok"] and not r["committed"] and r["error"] != "", r)
	eq("refused names wrote nothing", snap(d), before)
	eq("refused names drew no ID", ctr, c0)
	var padded := char(0x3000) + " " + n40 + char(0xA0) + char(0x2003) + char(0x205F)
	r = bs.save("F01", null, padded, IT_A)
	ok("Unicode spaces trimmed, then 40 code points", r["ok"] and r["name"] == n40, r)
	r = bs.save("F01", null, "  名字  ", IT_A)
	var g: Dictionary = bs.read("F01", r["id"])
	ok("stored and read back trimmed", r["ok"] and g["ok"] and g["name"] == "名字", [r, g])
	r = bs.save("F01", null, "a  b", IT_A)
	ok("inner spaces kept", r["ok"] and bs.read("F01", r["id"])["name"] == "a  b", r)
	r = bs.save("F01", null, "../../x/y", IT_A)
	ok("a path-like name is only a label", r["ok"] and FileAccess.file_exists(d.path_join(fn(r["id"], 1)))
		and bs.read("F01", r["id"])["name"] == "../../x/y" and files(root.path_join("blueprints")) == ["F01"], r)

	begin("B01-items")
	before = snap(d)
	var cases := {
		"extra economy key in an item": [[{"kind": "C1", "x": 3, "y": 3, "rot": 0, "paid_C": "5"}], "BAD_ITEM"],
		"item key missing": [[{"kind": "C1", "x": 3, "y": 3}], "BAD_ITEM"],
		"x fractional": [[{"kind": "C1", "x": 3.5, "y": 3, "rot": 0}], "BAD_ITEM"],
		"x integral float": [[{"kind": "C1", "x": 3.0, "y": 3, "rot": 0}], "BAD_ITEM"],
		"x text": [[{"kind": "C1", "x": "3", "y": 3, "rot": 0}], "BAD_ITEM"],
		"kind not text": [[{"kind": 1, "x": 3, "y": 3, "rot": 0}], "BAD_ITEM"],
		"item not an object": [["C1"], "BAD_ITEM"],
		"items not a list": [{"kind": "C1"}, "BAD_ITEM"],
		"rot 4": [[tg("C1", 3, 3, 4)], "BAD_ROTATION"],
		"rot -1": [[tg("C1", 3, 3, -1)], "BAD_ROTATION"],
		"unknown kind": [[tg("Z9", 3, 3)], "UNKNOWN_KIND"],
		"out of field": [[tg("C1", 16, 5)], "OUT_OF_FIELD"],
		"terrain": [[tg("C1", 5, 0)], "TERRAIN"],
		"overlap": [[tg("C1", 3, 3), tg("C1", 3, 3)], "OCCUPIED"],
	}
	for k in cases:
		r = bs.save("F01", null, "x", cases[k][0])
		ok("refused: " + k, not r["ok"] and not r["committed"] and String(r["error"]).begins_with("布局不合规：")
			and String(r["error"]).find(cases[k][1]) >= 0, r)
	r = bs.save("F99", null, "x", IT_A)
	ok("unknown field refused", not r["ok"] and r["error"] == "未知场地", r)
	ok("unknown field: list / read / delete refused", not bs.list("F99")["ok"] and not bs.read("F99", hid(1))["ok"]
		and not bs.delete("F99", hid(1))["ok"] and not bs.list(null)["ok"])
	eq("refused layouts wrote nothing", snap(d), before)

	begin("B01-plan")
	var pitems: Array = IT_A + [tg("C1", 12, 4), tg("G4", 5, 6)]
	ok("fixture plan is a legal layout", norm_ok(pitems), Layout.normalize_intent(cat, "F01", pitems)["reasons"])
	r = bs.save("F01", null, "规划", pitems)
	ok("unbought land / missing research saved", r["ok"] and r["committed"], r)
	g = bs.read("F01", r["id"])
	ok("read back the normalised items", g["ok"] and g["items"] == norm(pitems), g)
	var intent := {"field": "F01", "items": g["items"]}
	var q: Dictionary = Layout.quote(cat, eco, boot, intent)
	ok("quote marks UNPURCHASED F01-E2", q["ok"] and has_reason(q["issues"], "UNPURCHASED", "F01-E2"), q["issues"])
	ok("quote marks TECH_MISSING T2-00", has_reason(q["issues"], "TECH_MISSING", "T2-00"), q["issues"])
	var ap: Dictionary = Layout.apply(cat, eco, boot, intent, hid(0xa9), q["quote_key"])
	ok("apply refuses the plan with both reasons", not ap["ok"] and ap["receipt"] == null
		and has_reason(ap["reasons"], "UNPURCHASED", "F01-E2") and has_reason(ap["reasons"], "TECH_MISSING", "T2-00"), ap["reasons"])
	eq("apply left the world as it was", h(ap["world"]), h(boot))
	world_kept(root, w0)

	begin("B01-file")
	bs = mkstore("b01f")
	root = bs.ws.root
	w0 = wfiles(root)
	d = bdir(bs)
	g = probe(bs, 0x100, penv(pl(hid(0x100), 1, "save", "手写", norm(IT_A))))
	ok("a hand-made canonical envelope is valid", g["ok"] and g["kind"] == "valid" and g["gen"] == 1 and g["name"] == "手写"
		and g["items"] == norm(IT_A), g)
	var good := penv(pl(hid(0x101), 1))
	var t1 := txt(pl(hid(0x102), 1))
	ok("sha mismatch: invalid", is_invalid(probe(bs, 0x102, JSON.stringify({"payload": t1, "sha256": "0".repeat(64)}, "", true).to_utf8_buffer()), "哈希不符"))
	ok("truncated: invalid", is_invalid(probe(bs, 0x103, penv(pl(hid(0x103), 1)).slice(0, 60)), "无法解析"))
	var nu := penv(pl(hid(0x104), 1))
	nu[20] = 0xFF
	ok("not UTF-8: invalid", is_invalid(probe(bs, 0x104, nu), "UTF-8"))
	var ov := penv(pl(hid(0x105), 1))
	ov.insert(15, 0xAF)
	ov.insert(15, 0xC0)
	ok("overlong UTF-8: invalid", is_invalid(probe(bs, 0x105, ov), "UTF-8"))
	ok("payload not JSON: invalid", is_invalid(probe(bs, 0x106, env("{abc")), "payload 无法解析"))
	ok("payload a list: invalid", is_invalid(probe(bs, 0x107, env("[1]")), "payload 无法解析"))
	var three := JSON.stringify({"payload": t1, "sha256": t1.sha256_text(), "x": 1}, "", true).to_utf8_buffer()
	g = probe(bs, 0x108, three)
	ok("envelope with a third key: unknown (read-only)", not g["ok"] and g["kind"] == "unknown", g)
	g = probe(bs, 0x109, "[1,2]".to_utf8_buffer())
	ok("envelope a list: unknown", not g["ok"] and g["kind"] == "unknown", g)
	g = probe(bs, 0x10a, penv(pl(hid(0x10a), 1, "save", "w", null, {"format": "energy-factory-formal-f1"})))
	ok("other format (a world payload): unknown, label kept", not g["ok"] and g["kind"] == "unknown" and g["name"] == "w", g)
	for k in [[0x10b, {"schema": DEL}], [0x10c, {"schema": "1"}], [0x10d, {"schema": 0}], [0x10e, {"schema": 1.5}]]:
		g = probe(bs, k[0], penv(pl(hid(k[0]), 1, "save", "x", null, k[1])))
		ok("schema %s: unknown" % JSON.stringify(k[1]), not g["ok"] and g["kind"] == "unknown"
			and String(g["error"]).find("schema") >= 0, g)
	ok("extra economy key in the payload: invalid", is_invalid(probe(bs, 0x110,
		penv(pl(hid(0x110), 1, "save", "x", null, {"coins_uC": "5"}))), "字段集不符"))
	ok("name key missing: invalid", is_invalid(probe(bs, 0x111, penv(pl(hid(0x111), 1, "save", "x", null, {"name": DEL}))), "字段集不符"))
	ok("rules missing: invalid (B03)", is_invalid(probe(bs, 0x112, penv(pl(hid(0x112), 1, "save", "x", null, {"rules": DEL}))), "缺少 rules"))
	ok("rules a number: invalid", is_invalid(probe(bs, 0x113, penv(pl(hid(0x113), 1, "save", "x", null, {"rules": 1}))), "缺少 rules"))
	var ft := txt(pl(hid(0x114), 1, "save", "x", [tg("C1", 3, 3)]))
	ok("fixture text holds \"x\":3", ft.find("\"x\":3,") >= 0, ft)
	ok("x written 3.0: invalid", is_invalid(probe(bs, 0x114, env(ft.replace("\"x\":3,", "\"x\":3.0,"))), "3.0"))
	ft = txt(pl(hid(0x115), 1))
	ok("gen written 1.0: invalid", is_invalid(probe(bs, 0x115, env(ft.replace("\"gen\":1,", "\"gen\":1.0,"))), "1.0"))
	ft = txt(pl(hid(0x116), 1, "save", "x", [tg("C1", 3, 3)]))
	ok("x above 2^53 - 1: invalid", is_invalid(probe(bs, 0x116, env(ft.replace("\"x\":3,", "\"x\":9007199254740992,"))), "9007199254740992"))
	ok("rot 5 in a file: invalid", is_invalid(probe(bs, 0x117, penv(pl(hid(0x117), 1, "save", "x", [tg("C1", 3, 3, 5)]))), "BAD_ROTATION"))
	ok("overlap in a file: invalid", is_invalid(probe(bs, 0x118, penv(pl(hid(0x118), 1, "save", "x", [tg("C1", 3, 3), tg("C1", 3, 3)]))), "OCCUPIED"))
	ok("terrain in a file: invalid", is_invalid(probe(bs, 0x119, penv(pl(hid(0x119), 1, "save", "x", [tg("C1", 5, 0)]))), "TERRAIN"))
	ok("out of field in a file: invalid", is_invalid(probe(bs, 0x11a, penv(pl(hid(0x11a), 1, "save", "x", [tg("C1", 16, 5)]))), "OUT_OF_FIELD"))
	ok("economy key in a file item: invalid", is_invalid(probe(bs, 0x11b, penv(pl(hid(0x11b), 1, "save", "x",
		[{"kind": "C1", "x": 3, "y": 3, "rot": 0, "level": 2}]))), "BAD_ITEM"))
	for k in [[0x11c, " a"], [0x11d, "a".repeat(41)], [0x11e, ""], [0x11f, "a" + char(9)]]:
		ok("name %s in a file: invalid" % JSON.stringify(k[1]), is_invalid(probe(bs, k[0], penv(pl(hid(k[0]), 1, "save", k[1]))), "名称不合规"))
	ok("payload id differs from the file name: invalid", is_invalid(probe(bs, 0x120, penv(pl(hid(0x121), 1))), "不一致"))
	ok("payload gen differs: invalid", is_invalid(probe(bs, 0x122, penv(pl(hid(0x122), 2))), "不一致"))
	ok("payload op delete under a .json name: invalid", is_invalid(probe(bs, 0x123, penv(pl(hid(0x123), 1, "delete", "", []))), "不一致"))
	ok("payload field F02 under blueprints/F01: invalid", is_invalid(probe(bs, 0x124, penv(pl(hid(0x124), 1, "save", "x", free_cell("F02"), {}, "F02"))), "不一致"))
	ok("payload field unknown: invalid", is_invalid(probe(bs, 0x125, penv(pl(hid(0x125), 1, "save", "x", null, {}, "F99"))), "身份字段不符"))
	ok("payload id upper case: invalid", hid(0x12a).to_upper() != hid(0x12a)
		and is_invalid(probe(bs, 0x12a, penv(pl(hid(0x12a).to_upper(), 1))), "身份字段不符"))
	ok("payload gen 0 under a gen-0 name: invalid", is_invalid(probe(bs, 0x127, penv(pl(hid(0x127), 0)), "save", 0), "身份字段不符"))

	begin("B01-size")
	var base := penv(pl(hid(0x130), 1, "save", "大小"))
	var pad := PackedByteArray()
	pad.resize(BlueprintStore.MAX_BYTES - base.size())
	pad.fill(0x20)
	var at_max := base.slice(0, base.size() - 1) + pad + base.slice(base.size() - 1)
	eq("padded file is exactly 262144 bytes", at_max.size(), 262144)
	g = probe(bs, 0x130, at_max)
	ok("valid envelope of exactly 256 KiB loads", g["ok"] and g["kind"] == "valid" and g["name"] == "大小", g)
	var over := penv(pl(hid(0x131), 1, "save", "大小"))
	pad.resize(BlueprintStore.MAX_BYTES + 1 - over.size())
	pad.fill(0x20)
	over = over.slice(0, over.size() - 1) + pad + over.slice(over.size() - 1)
	eq("padded file is 262145 bytes", over.size(), 262145)
	g = probe(bs, 0x131, over)
	ok("one byte more: unknown (read-only), not parsed", not g["ok"] and g["kind"] == "unknown"
		and String(g["error"]).find("256 KiB") >= 0, g)
	var junk := PackedByteArray()
	junk.resize(BlueprintStore.MAX_BYTES + 1)
	junk.fill(0x78)
	g = probe(bs, 0x132, junk)
	ok("oversized garbage: unknown, not judged as damaged", not g["ok"] and g["kind"] == "unknown"
		and String(g["error"]).find("256 KiB") >= 0, g)
	var cl: Dictionary = BlueprintStore.classify(cat, over, "F01", {"id": hid(0x131), "gen": 1, "op": "save"})
	ok("classify: size judged first", cl["kind"] == "unknown" and cl["p"] == null, cl)

	begin("B01-names")
	var keep := snap(d)
	var strays := ["readme.txt", hid(0x14a).to_upper() + ".0000000000000001.json", hid(0x141) + ".1.json",
		hid(0x142) + ".0000000000000001.json.bak", hid(0x143) + ".0000000000000001.JSON", hid(0x144) + "0000000000000001.json"]
	for n in strays:
		put(bs, n, good)
	var l: Dictionary = bs.list("F01")
	var listed := {}
	for e in l["entries"]:
		listed[e["id"]] = e
	ok("names that are no blueprint names are ignored", l["ok"] and not listed.has(hid(0x14a)) and not listed.has(hid(0x141))
		and not listed.has(hid(0x142)) and not listed.has(hid(0x143)) and not listed.has(hid(0x144)), l)
	eq("list entries: one per planted ID", l["entries"].size(), keep.size())
	for n in strays:
		ok("stray name untouched: " + n, rd(d.path_join(n)) == good)
	world_kept(root, w0)


# ---------------------------------------------------------------- B02


func entry(l: Dictionary, id: String) -> Dictionary:
	for e in l["entries"]:
		if e["id"] == id:
			return e
	return {}


func case_b02() -> void:
	begin("B02-ids")
	var bs = mkstore("b02")
	var root: String = bs.ws.root
	var w0 := wfiles(root)
	var d := bdir(bs)
	var a: Dictionary = bs.save("F01", null, "甲", IT_A)
	ok("new ID: 32 hex from the random source, gen 1", a["ok"] and a["id"] == hid(ctr) and a["gen"] == 1, a)
	var a2: Dictionary = bs.save("F01", a["id"], "甲2", IT_B)
	ok("same ID: the next gen", a2["ok"] and a2["committed"] and a2["id"] == a["id"] and a2["gen"] == 2, a2)
	var g: Dictionary = bs.read("F01", a["id"])
	ok("read gives the newest gen", g["ok"] and g["kind"] == "valid" and g["gen"] == 2 and g["name"] == "甲2"
		and g["items"] == norm(IT_B), g)
	var b: Dictionary = bs.save("F01", null, "甲2", IT_B)
	ok("save as: a new ID at gen 1 (same name allowed)", b["ok"] and b["id"] != a["id"] and b["gen"] == 1, b)
	for i in 3:
		bs.save("F01", a["id"], "甲%d" % (i + 3), IT_A)
	eq("newest 3 healthy gens kept", gens(d, a["id"]), [3, 4, 5])
	var l: Dictionary = bs.list("F01")
	ok("2 logical IDs however many gens", l["ok"] and l["used"] == 2 and l["max"] == 32 and l["entries"].size() == 2, l)
	var e := entry(l, a["id"])
	ok("list entry: valid, gen 5, name, writable", e.get("kind") == "valid" and e.get("gen") == 5 and e.get("name") == "甲5"
		and e.get("readonly") == false, e)
	g = bs.read("F01", a["id"])
	g["items"][0]["x"] = 99
	eq("read returns a fresh copy", bs.read("F01", a["id"])["items"], norm(IT_A))
	world_kept(root, w0)

	begin("B02-quota")
	bs = mkstore("b02q")
	d = bdir(bs)
	var ids: Array = []
	var all_ok := true
	for i in 32:
		var rr: Dictionary = bs.save("F01", null, "q%d" % i, IT_C)
		all_ok = all_ok and rr["ok"]
		ids.append(rr["id"])
	ok("32 IDs saved", all_ok)
	eq("used 32", bs.list("F01")["used"], 32)
	var before := snap(d)
	var c0 := ctr
	var r: Dictionary = bs.save("F01", null, "q32", IT_C)
	ok("33rd ID refused", not r["ok"] and not r["committed"] and String(r["error"]).begins_with("本场地图纸已满 32 份"), r)
	eq("refused: nothing written", snap(d), before)
	eq("quota checked before an ID is drawn", ctr, c0)
	r = bs.save("F01", ids[0], "q0b", IT_C)
	ok("a new gen of an existing ID at the cap", r["ok"] and r["gen"] == 2, r)
	r = bs.delete("F01", ids[1])
	ok("delete at the cap", r["ok"] and r["committed"], r)
	l = bs.list("F01")
	ok("delete frees a share: used 31, the mark listed as deleted", l["used"] == 31 and l["entries"].size() == 32
		and entry(l, ids[1]).get("kind") == "deleted" and entry(l, ids[1]).get("readonly") == true, l)
	r = bs.save("F01", null, "q-new", IT_C)
	ok("a new ID fits again", r["ok"] and r["gen"] == 1, r)
	eq("used 32 again", bs.list("F01")["used"], 32)
	bs.delete("F01", ids[2])
	put(bs, fn(hid(0x200), 1, "pending"), penv(pl(hid(0x200), 1)))
	l = bs.list("F01")
	ok("a pending-only residue is not listed or counted", l["used"] == 31 and entry(l, hid(0x200)).is_empty(), l)
	put(bs, fn(hid(0x201), 1), penv(pl(hid(0x201), 1, "save", "未来", null, {"schema": 2})))
	l = bs.list("F01")
	ok("a read-only ID is listed and counted", l["used"] == 32 and entry(l, hid(0x201)).get("readonly") == true
		and entry(l, hid(0x201)).get("kind") == "future" and entry(l, hid(0x201)).get("name") == "未来", l)
	r = bs.save("F01", null, "q-over", IT_C)
	ok("full again with the read-only ID", not r["ok"] and String(r["error"]).begins_with("本场地图纸已满"), r)
	bs.delete("F01", ids[3])
	put(bs, fn(hid(0x202), 1), "garbage".to_utf8_buffer())
	l = bs.list("F01")
	ok("an all-damaged ID is listed (invalid, writable) and counted", l["used"] == 32
		and entry(l, hid(0x202)).get("kind") == "invalid" and entry(l, hid(0x202)).get("readonly") == false, l)
	var cell := free_cell("F02")
	r = bs.save("F02", null, "别的场", cell)
	ok("another field has its own 32", cell.size() == 1 and r["ok"] and bs.list("F02")["used"] == 1
		and FileAccess.file_exists(bdir(bs, "F02").path_join(fn(r["id"], 1))), r)

	begin("B02-faults")
	bs = mkstore("b02f")
	root = bs.ws.root
	w0 = wfiles(root)
	d = bdir(bs)
	var id: String = bs.save("F01", null, "f1", IT_A)["id"]
	bs.save("F01", id, "f2", IT_B)
	bs.save("F01", id, "f3", IT_C)
	var fin := {}
	for n in files(d):
		if not n.ends_with(".pending"):
			fin[n] = rd(d.path_join(n))
	var fstep := [["write", {"write": true}, 4], ["readback", {"readback": true}, 5], ["rename absent", {"rename": "absent"}, 6]]
	for s in fstep:
		bs.fault = s[1]
		r = bs.save("F01", id, "坏", IT_A)
		bs.fault = {}
		ok(s[0] + ": not committed, said so", not r["ok"] and not r["committed"] and r["gen"] == s[2]
			and String(r["error"]).begins_with("图纸未保存："), r)
		var now := {}
		for n in files(d):
			if not n.ends_with(".pending"):
				now[n] = rd(d.path_join(n))
		eq(s[0] + ": every committed file as it was", now, fin)
		g = bs.read("F01", id)
		ok(s[0] + ": the old newest gen still loads", g["ok"] and g["gen"] == 3 and g["name"] == "f3", g)
	var p4 := rd(d.path_join(fn(id, 4, "pending")))
	var p5 := rd(d.path_join(fn(id, 5, "pending")))
	ok("write fault left a half pending, readback fault a whole one", p5.size() > 0 and p4.size() == p5.size() / 2
		and BlueprintStore.classify(cat, p5, "F01", {"id": id, "gen": 5, "op": "save"})["kind"] == "valid", [p4.size(), p5.size()])
	ok("rename absent: error names the missing target", String(r["error"]).find("目标不存在") >= 0, r)
	var old3 := rd(d.path_join(fn(id, 3)))
	bs.fault = {"rename": "other", "other_bytes": old3}
	r = bs.save("F01", id, "坏", IT_A)
	bs.fault = {}
	ok("rename error + a valid older file under the name: not success", not r["ok"] and not r["committed"]
		and r["gen"] == 7 and String(r["error"]).find("目标内容不同") >= 0, r)
	g = bs.read("F01", id)
	ok("that file is judged damaged (identity) and skipped to gen 3", g["ok"] and g["gen"] == 3 and g["notes"].size() == 2
		and String(g["notes"][0]).find("不一致") >= 0 and String(g["notes"][1]).find("第 3 代") >= 0, g)
	bs.fault = {"rename": "done"}
	r = bs.save("F01", id, "f8", IT_B)
	bs.fault = {}
	ok("rename reported an error but the bytes are under the name: committed", r["ok"] and r["committed"] and r["gen"] == 8, r)
	g = bs.read("F01", id)
	ok("gen 8 loads", g["ok"] and g["gen"] == 8 and g["name"] == "f8", g)
	bs.fault = {"clean": true}
	r = bs.save("F01", id, "f9", IT_C)
	bs.fault = {}
	ok("clean fault: committed with the cleanup warning", r["ok"] and r["committed"] and r["gen"] == 9
		and r["cleanup_warning"] == "保存成功，旧版本清理未完成", r)
	eq("clean fault: 4 healthy gens + the damaged one left", gens(d, id), [2, 3, 7, 8, 9])
	r = bs.save("F01", id, "f10", IT_A)
	ok("next save cleans normally", r["ok"] and r["gen"] == 10 and r["cleanup_warning"] == "", r)
	eq("newest 3 healthy kept, the damaged gen 7 never removed", gens(d, id), [7, 8, 9, 10])
	eq("gen 7 bytes unchanged", rd(d.path_join(fn(id, 7))), old3)
	eq("pending files never loaded or removed", gens(d, id, "pending"), [4, 5, 6, 7])
	bs.fault = {"rename": "other", "other_bytes": "{}".to_utf8_buffer()}
	r = bs.save("F01", id, "坏", IT_A)
	bs.fault = {}
	ok("rename error + a foreign file under the name: not success", not r["ok"] and r["gen"] == 11, r)
	g = bs.read("F01", id)
	ok("the foreign file is an unknown barrier: read-only, no fall-back", not g["ok"] and g["kind"] == "unknown" and g["gen"] == 11, g)
	before = snap(d)
	r = bs.save("F01", id, "再写", IT_A)
	var dl: Dictionary = bs.delete("F01", id)
	ok("barrier: save and delete refused", not r["ok"] and String(r["error"]).begins_with("图纸只读") and not dl["ok"]
		and String(dl["error"]).begins_with("图纸只读"), [r, dl])
	eq("barrier: nothing written", snap(d), before)
	world_kept(root, w0)

	begin("B02-fallback")
	bs = mkstore("b02b")
	d = bdir(bs)
	id = bs.save("F01", null, "g1", IT_A)["id"]
	bs.save("F01", id, "g2", IT_B)
	bs.save("F01", id, "g3", IT_C)
	trunc(d.path_join(fn(id, 3)))
	var bad3 := rd(d.path_join(fn(id, 3)))
	g = bs.read("F01", id)
	ok("corrupt newest gen: falls back to gen 2 with notes", g["ok"] and g["kind"] == "valid" and g["gen"] == 2
		and g["name"] == "g2" and g["items"] == norm(IT_B) and g["notes"].size() == 2
		and String(g["notes"][0]).find("损坏") >= 0 and String(g["notes"][1]).find("第 2 代") >= 0, g)
	e = entry(bs.list("F01"), id)
	ok("list shows the fall-back gen and notes", e.get("kind") == "valid" and e.get("gen") == 2 and e.get("notes", []).size() == 2, e)
	r = bs.save("F01", id, "g4", IT_A)
	ok("next save goes above the corrupt gen (4), never over it", r["ok"] and r["gen"] == 4, r)
	eq("corrupt gen 3 kept byte for byte", rd(d.path_join(fn(id, 3))), bad3)
	bs.save("F01", id, "g5", IT_A)
	eq("cleanup keeps 3 healthy and the corrupt one", gens(d, id), [2, 3, 4, 5])
	for k in [2, 4, 5]:
		trunc(d.path_join(fn(id, k)))
	g = bs.read("F01", id)
	ok("all gens corrupt: invalid, nothing to load", not g["ok"] and g["kind"] == "invalid" and g["notes"].size() == 4
		and String(g["error"]).find("所有版本都已损坏") >= 0, g)
	e = entry(bs.list("F01"), id)
	ok("all corrupt: listed invalid and writable", e.get("kind") == "invalid" and e.get("readonly") == false, e)
	var keep := snap(d)
	r = bs.save("F01", id, "g6", IT_B)
	ok("all corrupt: a new gen above them", r["ok"] and r["gen"] == 6 and bs.read("F01", id)["gen"] == 6, r)
	for n in keep:
		ok("corrupt original kept: " + n, rd(d.path_join(n)) == keep[n])


# ---------------------------------------------------------------- B03


func case_b03() -> void:
	begin("B03-version")
	var bs = mkstore("b03")
	var root: String = bs.ws.root
	var w0 := wfiles(root)
	var d := bdir(bs)
	var vers := [
		["missing rules", {"rules": DEL}, "invalid"],
		["future schema 2 with an unknown items shape", {"schema": 2, "items": {"grid": "?"}, "extra": 1}, "future"],
		["other rules", {"rules": "formal-f1-rules-2"}, "mismatch"],
		["other content", {"content": "formal-f1-content-9.9.9"}, "mismatch"],
		["no schema", {"schema": DEL}, "unknown"],
		["other format", {"format": "energy-factory-formal-f1-blueprint-x"}, "unknown"],
	]
	for v in vers:
		var id: String = bs.save("F01", null, "v1", IT_A)["id"]
		bs.save("F01", id, "v2", IT_B)
		var planted := penv(pl(id, 3, "save", "新版", null, v[1]))
		put(bs, fn(id, 3), planted)
		var g: Dictionary = bs.read("F01", id)
		var e := entry(bs.list("F01"), id)
		var before := snap(d)
		var r: Dictionary = bs.save("F01", id, "覆盖", IT_C)
		if v[2] == "invalid":
			ok(v[0] + ": damaged, falls back to gen 2", g["ok"] and g["gen"] == 2 and g["notes"].size() == 2
				and String(g["notes"][0]).find("缺少 rules") >= 0, g)
			ok(v[0] + ": still writable, above it", r["ok"] and r["gen"] == 4, r)
		else:
			ok(v[0] + ": " + v[2] + " barrier, no fall-back, label shown", not g["ok"] and g["kind"] == v[2] and g["gen"] == 3
				and g["items"] == [] and g["name"] == "新版", g)
			ok(v[0] + ": listed read-only with the reason", e.get("kind") == v[2] and e.get("readonly") == true
				and String(e.get("error", "")).find(fn(id, 3)) >= 0, e)
			var dl: Dictionary = bs.delete("F01", id)
			ok(v[0] + ": save and delete refused", not r["ok"] and String(r["error"]).begins_with("图纸只读") and not dl["ok"]
				and String(dl["error"]).begins_with("图纸只读"), [r, dl])
			eq(v[0] + ": nothing written or removed", snap(d), before)
		eq(v[0] + ": planted file kept byte for byte", rd(d.path_join(fn(id, 3))), planted)

	begin("B03-binding")
	var bid: String = bs.save("F01", null, "b1", IT_A)["id"]
	bs.save("F01", bid, "b2", IT_B)
	var other: String = bs.save("F01", null, "别的", IT_C)["id"]
	var c2 := rd(d.path_join(fn(bid, 2)))
	var o1 := rd(d.path_join(fn(other, 1)))
	put(bs, fn(bid, 3), c2)
	put(bs, fn(bid, 4), o1)
	var g: Dictionary = bs.read("F01", bid)
	ok("gen 2 bytes under gen 3, another ID's under gen 4: damaged, back to gen 2", g["ok"] and g["gen"] == 2
		and g["notes"].size() == 3 and String(g["notes"][0]).find("不一致") >= 0 and String(g["notes"][1]).find("不一致") >= 0, g)
	var r: Dictionary = bs.save("F01", bid, "b5", IT_C)
	ok("next gen 5 above the mismatched names", r["ok"] and r["gen"] == 5, r)
	ok("mismatched copies kept", rd(d.path_join(fn(bid, 3))) == c2 and rd(d.path_join(fn(bid, 4))) == o1)

	begin("B03-target")
	var t9 := d.path_join(fn(bid, 9))
	var stub := "占位".to_utf8_buffer()
	write_raw(t9, stub)
	var c: String = bs._commit("F01", bid, 9, "save", "n", norm(IT_A))
	ok("existing final name: refused, not overwritten", c.find("已存在") >= 0 and rd(t9) == stub
		and not FileAccess.file_exists(d.path_join(fn(bid, 9, "pending"))), c)
	var p10 := d.path_join(fn(bid, 10, "pending"))
	write_raw(p10, stub)
	c = bs._commit("F01", bid, 10, "save", "n", norm(IT_A))
	ok("existing pending: refused, not overwritten", c.find("已存在") >= 0 and rd(p10) == stub
		and not FileAccess.file_exists(d.path_join(fn(bid, 10))), c)
	r = bs.save("F01", bid, "b11", IT_A)
	ok("high-water over the stray final and pending names: gen 11", r["ok"] and r["gen"] == 11, r)

	begin("B03-highwater")
	bs = mkstore("b03h")
	root = bs.ws.root
	var w1 := wfiles(root)
	d = bdir(bs)
	var hp: String = bs.save("F01", null, "h", IT_A)["id"]
	put(bs, fn(hp, 7, "pending"), "x".to_utf8_buffer())
	r = bs.save("F01", hp, "h8", IT_A)
	ok("a pending gen 7 counts: next gen 8", r["ok"] and r["gen"] == 8, r)
	DirAccess.make_dir_absolute(d.path_join(fn(hp, 12, "pending")))
	r = bs.save("F01", hp, "h13", IT_A)
	ok("a directory with a pending name counts: gen 13", r["ok"] and r["gen"] == 13, r)
	var hm: String = bs.save("F01", null, "m", IT_A)["id"]
	put(bs, fn(hm, MAXG - 1, "pending"), "x".to_utf8_buffer())
	r = bs.save("F01", hm, "m-max", IT_B)
	ok("the last gen 2^53 - 1 is written", r["ok"] and r["gen"] == MAXG
		and FileAccess.file_exists(d.path_join(hm + ".9007199254740991.json")), r)
	g = bs.read("F01", hm)
	ok("gen 2^53 - 1 loads", g["ok"] and g["gen"] == MAXG and g["name"] == "m-max", g)
	var before := snap(d)
	r = bs.save("F01", hm, "m+1", IT_B)
	var dl: Dictionary = bs.delete("F01", hm)
	ok("gens exhausted: save refused with the reason", not r["ok"] and r["error"] == "该图纸代号已用尽，请另存为新图纸", r)
	ok("gens exhausted: delete refused with the reason", not dl["ok"] and dl["error"] == "该图纸代号已用尽，无法写删除标记", dl)
	eq("exhausted: nothing written", snap(d), before)
	r = bs.save("F01", null, "m", IT_B)
	ok("save as a new ID still works", r["ok"] and r["id"] != hm and r["gen"] == 1, r)
	var ho: String = bs.save("F01", null, "o", IT_A)["id"]
	put(bs, fn(ho, 9999999999999999, "pending"), "x".to_utf8_buffer())
	r = bs.save("F01", ho, "o2", IT_A)
	ok("an over-range pending name: high-water at the bound, refused", not r["ok"] and r["error"] == "该图纸代号已用尽，请另存为新图纸", r)
	ok("the over-range ID still loads its gen 1", bs.read("F01", ho)["gen"] == 1)
	var hc: String = bs.save("F01", null, "c", IT_A)["id"]
	put(bs, fn(hc, 9999999999999999), penv(pl(hc, 1)))
	g = bs.read("F01", hc)
	ok("an over-range committed name: unknown barrier, not read", not g["ok"] and g["kind"] == "unknown"
		and String(g["error"]).find("代号超出上限") >= 0, g)
	r = bs.save("F01", hc, "c2", IT_A)
	ok("over-range barrier: save refused", not r["ok"] and String(r["error"]).begins_with("图纸只读"), r)
	var hd: String = bs.save("F01", null, "d", IT_A)["id"]
	DirAccess.make_dir_absolute(d.path_join(fn(hd, 2)))
	g = bs.read("F01", hd)
	r = bs.save("F01", hd, "d3", IT_A)
	ok("a directory under a final name: unknown barrier, save refused", not g["ok"] and g["kind"] == "unknown"
		and String(g["error"]).find("同名目录") >= 0 and not r["ok"], [g, r])
	world_kept(root, w1)

	begin("B03-collide")
	bs = mkstore("b03c")
	d = bdir(bs)
	var a: String = bs.save("F01", null, "a", IT_C)["id"]
	var dd: String = bs.save("F01", null, "d", IT_C)["id"]
	bs.delete("F01", dd)
	put(bs, hid(0x300) + ".junk", "x".to_utf8_buffer())
	put(bs, fn(hid(0x301), 5, "pending"), "x".to_utf8_buffer())
	eq("the deleted ID is only its mark now", files_of(d, dd), [fn(dd, 2, "delete")])
	draws = 0
	bs.id_bytes = queued([a.hex_decode(), dd.hex_decode(), nb(0x300), nb(0x301), nb(0x302)])
	r = bs.save("F01", null, "新", IT_C)
	ok("collisions with a live ID, a deleted ID, a stray name and a residue are drawn again", r["ok"]
		and r["id"] == hid(0x302) and draws == 5, [r, draws])
	before = snap(d)
	draws = 0
	bs.id_bytes = func():
		draws += 1
		return a.hex_decode()
	r = bs.save("F01", null, "撞", IT_C)
	ok("16 collisions: refused with the reason", not r["ok"] and String(r["error"]).find("16 次均与已有文件撞号") >= 0
		and draws == 16, [r, draws])
	eq("exhaustion wrote nothing", snap(d), before)
	for src in [PackedByteArray(), nb(1).slice(0, 15), null, "0123456789abcdef"]:
		bs.id_bytes = func(): return src
		r = bs.save("F01", null, "源", IT_C)
		ok("random source failure refused: %s" % str(src), not r["ok"] and String(r["error"]).find("随机源不可用") >= 0, r)
	eq("source failures wrote nothing", snap(d), before)
	world_kept(bs.ws.root, wfiles(bs.ws.root))
	world_kept(root, w0)


# ---------------------------------------------------------------- B04


static func files_of(d: String, id: String) -> Array:
	return files(d).filter(func(n): return n.begins_with(id))


## Committed names (.json / .deleted.json) of ID id in d with their bytes.
static func committed(d: String, id: String) -> Dictionary:
	var out := {}
	for n in files_of(d, id):
		if not n.ends_with(".pending"):
			out[n] = rd(d.path_join(n))
	return out


func case_b04() -> void:
	begin("B04-delete")
	var bs = mkstore("b04")
	var root: String = bs.ws.root
	var w0 := wfiles(root)
	var d := bdir(bs)
	var id: String = bs.save("F01", null, "删1", IT_A)["id"]
	bs.save("F01", id, "删2", IT_B)
	bs.save("F01", id, "删3", IT_C)
	var keep_id: String = bs.save("F01", null, "留", IT_A)["id"]
	var used0: int = bs.list("F01")["used"]
	var r: Dictionary = bs.delete("F01", id)
	ok("delete commits a mark one gen above", r["ok"] and r["committed"] and r["gen"] == 4 and r["cleanup_warning"] == "", r)
	eq("healthy saves removed, the mark kept", files_of(d, id), [fn(id, 4, "delete")])
	var mark: Dictionary = BlueprintStore.classify(cat, rd(d.path_join(fn(id, 4, "delete"))), "F01", {"id": id, "gen": 4, "op": "delete"})
	ok("the mark: op delete, name \"\", items []", mark["kind"] == "valid" and mark["p"]["op"] == "delete"
		and mark["p"]["name"] == "" and mark["p"]["items"] == [], mark)
	var g: Dictionary = bs.read("F01", id)
	ok("read: deleted, nothing loaded", not g["ok"] and g["kind"] == "deleted" and g["error"] == "图纸已删除" and g["items"] == [], g)
	var l: Dictionary = bs.list("F01")
	ok("listed deleted and read-only, its share freed", entry(l, id).get("kind") == "deleted"
		and entry(l, id).get("readonly") == true and l["used"] == used0 - 1, l)
	var before := snap(d)
	r = bs.save("F01", id, "复活", IT_A)
	var dl: Dictionary = bs.delete("F01", id)
	ok("no revival: save and delete refused", not r["ok"] and r["error"] == "图纸已删除，不能恢复；请另存为新图纸"
		and not dl["ok"] and dl["error"] == r["error"], [r, dl])
	eq("refused: nothing written", snap(d), before)
	bs = restart(bs)
	g = bs.read("F01", id)
	r = bs.save("F01", id, "复活", IT_A)
	ok("after a restart: still deleted, still refused", g["kind"] == "deleted" and not r["ok"], [g, r])
	ok("the other ID untouched", bs.read("F01", keep_id)["ok"])

	begin("B04-faults")
	var fid: String = bs.save("F01", null, "错", IT_A)["id"]
	bs.save("F01", fid, "错2", IT_B)
	var fin := committed(d, fid)
	var steps := [["write", {"write": true}, 3], ["readback", {"readback": true}, 4], ["rename absent", {"rename": "absent"}, 5]]
	for s in steps:
		bs.fault = s[1]
		r = bs.delete("F01", fid)
		bs.fault = {}
		ok(s[0] + ": not deleted, said so", not r["ok"] and not r["committed"] and r["gen"] == s[2]
			and String(r["error"]).begins_with("未删除："), r)
		eq(s[0] + ": committed files as they were", committed(d, fid), fin)
		g = bs.read("F01", fid)
		ok(s[0] + ": still loads", g["ok"] and g["gen"] == 2 and g["name"] == "错2", g)
	bs.fault = {"rename": "done"}
	r = bs.delete("F01", fid)
	bs.fault = {}
	ok("rename reported an error but the mark is under its name: deleted", r["ok"] and r["committed"] and r["gen"] == 6, r)
	ok("then read as deleted", bs.read("F01", fid)["kind"] == "deleted")
	var oid: String = bs.save("F01", null, "异", IT_A)["id"]
	bs.fault = {"rename": "other", "other_bytes": rd(d.path_join(fn(oid, 1)))}
	r = bs.delete("F01", oid)
	bs.fault = {}
	ok("rename error + a save file under the mark's name: not deleted", not r["ok"] and not r["committed"]
		and String(r["error"]).find("目标内容不同") >= 0, r)
	g = bs.read("F01", oid)
	ok("that unconfirmed mark blocks the ID (no fall-back to gen 1)", not g["ok"] and g["kind"] == "blocked"
		and String(g["error"]).find("删除标记") >= 0, g)

	begin("B04-clean")
	var cid: String = bs.save("F01", null, "清", IT_A)["id"]
	bs.save("F01", cid, "清2", IT_B)
	bs.fault = {"clean": true}
	r = bs.delete("F01", cid)
	bs.fault = {}
	ok("mark committed, clean failed: deleted with the warning", r["ok"] and r["committed"]
		and r["cleanup_warning"] == "已删除，清理待处理", r)
	var left := [fn(cid, 1), fn(cid, 2), fn(cid, 3, "delete")]
	eq("old saves left beside the mark", files_of(d, cid), left)
	g = bs.read("F01", cid)
	ok("not revived by the leftover saves", not g["ok"] and g["kind"] == "deleted", g)
	bs = restart(bs)
	g = bs.read("F01", cid)
	l = bs.list("F01")
	r = bs.save("F01", cid, "复活", IT_A)
	ok("restart: still deleted, save refused", g["kind"] == "deleted" and entry(l, cid).get("kind") == "deleted" and not r["ok"], [g, r])
	eq("no automatic cleanup on reopen", files_of(d, cid), left)

	begin("B04-blocked")
	var kid: String = bs.save("F01", null, "块", IT_A)["id"]
	bs.save("F01", kid, "块2", IT_B)
	bs.fault = {"clean": true}
	bs.delete("F01", kid)
	bs.fault = {}
	trunc(d.path_join(fn(kid, 3, "delete")))
	g = bs.read("F01", kid)
	ok("damaged newest mark: blocked, the healthy gen 2 not loaded", not g["ok"] and g["kind"] == "blocked" and g["gen"] == 3
		and g["items"] == [] and String(g["error"]).find("删除标记") >= 0, g)
	var e := entry(bs.list("F01"), kid)
	ok("listed blocked and read-only", e.get("kind") == "blocked" and e.get("readonly") == true, e)
	before = snap(d)
	r = bs.save("F01", kid, "x", IT_A)
	dl = bs.delete("F01", kid)
	ok("blocked: save and delete refused", not r["ok"] and String(r["error"]).begins_with("图纸只读") and not dl["ok"]
		and String(dl["error"]).begins_with("图纸只读"), [r, dl])
	eq("blocked: nothing written or removed", snap(d), before)
	var fu: String = bs.save("F01", null, "未来删", IT_A)["id"]
	put(bs, fn(fu, 2, "delete"), penv(pl(fu, 2, "delete", "", [], {"schema": 2})))
	g = bs.read("F01", fu)
	ok("a future-schema mark blocks too", not g["ok"] and g["kind"] == "blocked", g)
	world_kept(root, w0)

	begin("B04-readonly")
	bs = mkstore("b04r")
	root = bs.ws.root
	d = bdir(bs)
	var rid: String = bs.save("F01", null, "锁", IT_A)["id"]
	var bs2 = attach(root)
	ok("a second store opens read-only (lock held)", not bs2.ws.locked)
	var l2: Dictionary = bs2.list("F01")
	var g2: Dictionary = bs2.read("F01", rid)
	ok("the read-only store still lists and reads", l2["ok"] and l2["used"] == 1 and g2["ok"] and g2["name"] == "锁", [l2, g2])
	before = snap(d)
	r = bs2.save("F01", rid, "x", IT_A)
	var r2: Dictionary = bs2.save("F01", null, "x", IT_A)
	dl = bs2.delete("F01", rid)
	ok("read-only: save / save as / delete refused", not r["ok"] and not r2["ok"] and not dl["ok"]
		and String(r["error"]).find("只读") >= 0 and String(dl["error"]).find("只读") >= 0, [r, r2, dl])
	eq("read-only: nothing written", snap(d), before)
	ok("takeover by the second store", bs2.ws.takeover())
	bs2.ws.open()
	ok("the second store now holds the lock", bs2.ws.locked)
	r = bs.save("F01", rid, "x", IT_A)
	dl = bs.delete("F01", rid)
	ok("lost lock: save and delete refused", not r["ok"] and r["error"] == "写锁已不属于本进程" and not dl["ok"]
		and dl["error"] == "写锁已不属于本进程", [r, dl])
	eq("lost lock: nothing written", snap(d), before)
	r = bs2.save("F01", rid, "新主", IT_B)
	ok("the new holder writes", r["ok"] and r["gen"] == 2, r)
	bs2.ws.close()
	before = snap(d)
	r = bs.save("F01", rid, "x", IT_A)
	ok("lock released by its holder (no owner.json): the old store still refused", not r["ok"]
		and r["error"] == "写锁已不属于本进程" and not DirAccess.dir_exists_absolute(root.path_join(WorldStore.LOCK_DIR)), r)
	eq("no lock: nothing written", snap(d), before)
	bs.ws.close()

	link_matrix()
	link_race()
	hard_links()


## Every path under d (recursive, links never followed) with its bytes, "<dir>" or "<link>".
static func tree(d: String, pre := "") -> Dictionary:
	var out := {}
	for n in files(d):
		var p := d.path_join(n)
		if is_link_at(p):
			out[pre + n] = "<link>"
		elif DirAccess.dir_exists_absolute(p):
			out[pre + n] = "<dir>"
			out.merge(tree(p, pre + n + "/"))
		else:
			out[pre + n] = rd(p)
	return out


## Puts the symlink of kind into the store of bs (ID id at gens 1, 2), its target in out (scratch).
## Returns the link's path relative to the root.
func plant(bs, kind: String, id: String, out: String) -> String:
	var root: String = bs.ws.root
	var d := bdir(bs)
	var t := out.path_join("t.json")
	write_raw(t, "外部文件".to_utf8_buffer())
	match kind:
		"field dir":
			OS.execute("/bin/mv", [d, out.path_join("F01")])
			ln_s(out.path_join("F01"), d)
			return "blueprints/F01"
		"blueprints dir":
			OS.execute("/bin/mv", [root.path_join("blueprints"), out.path_join("blueprints")])
			ln_s(out.path_join("blueprints"), root.path_join("blueprints"))
			return "blueprints"
		"old final name", "newest final name":
			var g := 1 if kind == "old final name" else 2
			OS.execute("/bin/mv", [d.path_join(fn(id, g)), out.path_join("g%d.json" % g)])
			ln_s(out.path_join("g%d.json" % g), d.path_join(fn(id, g)))
			return "blueprints/F01/" + fn(id, g)
		"next final name to a file":
			ln_s(t, d.path_join(fn(id, 3)))
			return "blueprints/F01/" + fn(id, 3)
		"next final name to a dir":
			DirAccess.make_dir_absolute(out.path_join("tdir"))
			ln_s(out.path_join("tdir"), d.path_join(fn(id, 3)))
			return "blueprints/F01/" + fn(id, 3)
		"next final name dangling":
			ln_s(out.path_join("missing.json"), d.path_join(fn(id, 3)))
			return "blueprints/F01/" + fn(id, 3)
		"pending":
			ln_s(t, d.path_join(fn(id, 3, "pending")))
			return "blueprints/F01/" + fn(id, 3, "pending")
		"delete mark name":
			ln_s(t, d.path_join(fn(id, 3, "delete")))
			return "blueprints/F01/" + fn(id, 3, "delete")
	return ""


func first_op(bs, op: String, id: String) -> Dictionary:
	match op:
		"list":
			return bs.list("F01")
		"read":
			return bs.read("F01", id)
		"save":
			return bs.save("F01", id, "链", IT_C)
		"save as":
			return bs.save("F01", null, "链", IT_C)
		"delete":
			return bs.delete("F01", id)
	return {"ok": true, "error": "?"}


## B04 symlinks met by the scan: each kind, each operation first, on a fresh store.
func link_matrix() -> void:
	begin("B04-links")
	var kinds := ["field dir", "blueprints dir", "old final name", "newest final name", "next final name to a file",
		"next final name to a dir", "next final name dangling", "pending", "delete mark name"]
	var ops := ["list", "read", "save", "save as", "delete"]
	var n := 0
	for kind in kinds:
		for op in ops:
			n += 1
			var bs = mkstore("b04l%02d" % n)
			var root: String = bs.ws.root
			var id: String = bs.save("F01", null, "链1", IT_A)["id"]
			bs.save("F01", id, "链2", IT_B)
			var w0 := wfiles(root)
			var out := fresh("b04l%02d-out" % n)
			var rel := plant(bs, kind, id, out)
			var tag := "%s / %s" % [kind, op]
			if not ok(tag + ": symlink planted", rel != "" and is_link_at(root.path_join(rel)), rel):
				continue
			var outside := tree(out)
			var c0 := ctr
			var r: Dictionary = first_op(bs, op, id)
			ok(tag + ": refused naming the link", not r["ok"] and String(r["error"]).begins_with("存档目录内发现链接")
				and String(r["error"]).find(rel) >= 0, r)
			ok(tag + ": the writer lock released", not bs.ws.locked
				and not DirAccess.dir_exists_absolute(root.path_join(WorldStore.LOCK_DIR)))
			var r2: Dictionary = bs.save("F01", null, "再试", IT_C)
			ok(tag + ": then read-only, a save as refused", not r2["ok"] and String(r2["error"]).find("存档目录内发现链接") >= 0, r2)
			eq(tag + ": no ID drawn", ctr, c0)
			ok(tag + ": the link kept, not followed / moved / removed", is_link_at(root.path_join(rel)))
			eq(tag + ": link target untouched", tree(out), outside)
			eq(tag + ": world files untouched", wfiles(root), w0)
			var o := world_open(root)
			ok(tag + ": the world opens read-only naming the link", o["readonly"] and o["status"] == "loaded"
				and notes_have(o["notes"], "存档目录内发现链接") and notes_have(o["notes"], rel)
				and o["world_hash"] == seed_hash.get(root, "?"), o)


## save as a new ID whose random draw (after the scan, before the commit) plants a link named
## fn(hid(k), 1, op) to src: a symlink when sym, else a hard link. {r, planted, path}.
func race(bs, k: int, op: String, sym: bool, src: String) -> Dictionary:
	var path := bdir(bs).path_join(fn(hid(k), 1, op))
	var planted := [false]
	bs.id_bytes = func():
		planted[0] = ln_s(src, path) if sym else ln_hard(src, path)
		return nb(k)
	var r: Dictionary = bs.save("F01", null, "竞", IT_C)
	bs.id_bytes = func(): return next_bytes()
	return {"r": r, "planted": planted[0], "path": path}


## B04 a symlinked pending / target appearing between the scan and the commit.
func link_race() -> void:
	begin("B04-links-race")
	for v in [["pending", 0x460, "save"], ["save", 0x461, "pending"]]:
		var bs = mkstore("b04x-" + v[0])
		var root: String = bs.ws.root
		var d := bdir(bs)
		bs.save("F01", null, "前", IT_A)
		var w0 := wfiles(root)
		var out := fresh("b04x-%s-out" % v[0])
		var src := out.path_join("x.bin")
		write_raw(src, "外部文件".to_utf8_buffer())
		var outside := tree(out)
		var x := race(bs, v[1], v[0], true, src)
		var rel := "blueprints/F01/" + fn(hid(v[1]), 1, v[0])
		var r: Dictionary = x["r"]
		var tag := "symlinked %s at commit" % ("pending" if v[0] == "pending" else "target")
		ok(tag + ": planted by the draw", x["planted"], x)
		ok(tag + ": not saved, naming the link", not r["ok"] and not r["committed"] and String(r["error"]).begins_with("图纸未保存：")
			and String(r["error"]).find("存档目录内发现链接") >= 0 and String(r["error"]).find(rel) >= 0, r)
		ok(tag + ": the writer lock released", not bs.ws.locked)
		ok(tag + ": the other name never written", not FileAccess.file_exists(d.path_join(fn(hid(v[1]), 1, v[2]))))
		ok(tag + ": the link kept", is_link_at(x["path"]))
		eq(tag + ": link target untouched", tree(out), outside)
		eq(tag + ": world files untouched", wfiles(root), w0)
		var o := world_open(root)
		ok(tag + ": the world opens read-only naming the link", o["readonly"] and notes_have(o["notes"], rel), o)


## B04 hard links (no API tells one from a plain file): never written into or through; removal only
## unlinks the store's own name.
func hard_links() -> void:
	begin("B04-hardlinks")
	var bs = mkstore("b04h")
	var root: String = bs.ws.root
	var w0 := wfiles(root)
	var d := bdir(bs)
	var out := fresh("b04h-out")
	var id: String = bs.save("F01", null, "硬1", IT_A)["id"]
	bs.save("F01", id, "硬2", IT_B)
	var g2 := d.path_join(fn(id, 2))
	var o2 := out.path_join("old2.json")
	var b2 := rd(g2)
	OS.execute("/bin/mv", [g2, o2])
	ok("old gen 2 replaced by a hard link to a file outside", ln_hard(o2, g2) and rd(g2) == b2)
	write_raw(out.path_join("hp.bin"), "外部 pending".to_utf8_buffer())
	write_raw(out.path_join("ht.bin"), "外部目标".to_utf8_buffer())
	ok("hard-linked pending gen 3 and final gen 5 planted", ln_hard(out.path_join("hp.bin"), d.path_join(fn(id, 3, "pending")))
		and ln_hard(out.path_join("ht.bin"), d.path_join(fn(id, 5))))
	var outside := tree(out)
	var g: Dictionary = bs.read("F01", id)
	ok("read as plain names: gen 5 damaged, back to gen 2", g["ok"] and g["gen"] == 2 and g["name"] == "硬2"
		and g["notes"].size() == 2, g)
	var r: Dictionary = bs.save("F01", id, "硬6", IT_C)
	ok("next gen above every hard-linked name (6), still writable", r["ok"] and r["gen"] == 6 and bs.ws.locked, r)
	eq("nothing written through the hard links", tree(out), outside)
	bs.save("F01", id, "硬7", IT_A)
	r = bs.save("F01", id, "硬8", IT_B)
	ok("gens 7, 8 saved", r["ok"] and r["gen"] == 8, r)
	eq("cleanup unlinked gens 1, 2; the damaged gen 5 kept", gens(d, id), [5, 6, 7, 8])
	eq("the hard-linked pending kept", gens(d, id, "pending"), [3])
	eq("outside files keep their names and bytes", tree(out), outside)
	ok("the old gen's other name still holds its bytes", rd(o2) == b2)
	for v in [["pending", 0x470], ["save", 0x471]]:
		var src := out.path_join("n-%s.bin" % v[0])
		write_raw(src, ("外部 " + v[0]).to_utf8_buffer())
		var before := tree(out)
		var x := race(bs, v[1], v[0], false, src)
		var tag := "hard-linked %s at commit" % ("pending" if v[0] == "pending" else "target")
		ok(tag + ": planted by the draw", x["planted"], x)
		ok(tag + ": refused as an existing name", not x["r"]["ok"] and String(x["r"]["error"]).find("已存在") >= 0, x["r"])
		eq(tag + ": nothing written through it", tree(out), before)
		ok(tag + ": the store stays writable", bs.ws.locked and bs.save("F01", null, "后", IT_C)["ok"])
	world_kept(root, w0)


# ---------------------------------------------------------------- B05


## "Fifo File|1" / "Socket|1" / ... from the host stat; test-only (never a product dependency).
static func stat_type(p: String) -> String:
	var out: Array = []
	if OS.execute("/usr/bin/stat", ["-f", "%HT|%l", p], out, true) != 0:
		return ""
	return String(out[0]).strip_edges()


static func mk_fifo(p: String) -> bool:
	return OS.execute("/usr/bin/mkfifo", [p]) == 0 and stat_type(p).begins_with("Fifo")


static func mk_sock(p: String) -> bool:
	var py := ProjectSettings.globalize_path("res://tests/formal/ft07_guard_fixtures.py")
	var out: Array = []
	return OS.execute("/usr/bin/python3", ["-I", py, "socket", p], out, true) == 0 \
		and stat_type(p).begins_with("Socket")


static func has_name(d: String, n: String) -> bool:
	return files(d).has(n)


## Static non-regular node guard: a pre-existing directory member (FIFO, socket, directory, link,
## regular file) under a target/pending name is refused; the node and the store stay as they were.
## Every special-node case is expected to fail when the guard is removed (mutation negative control).
func case_b05() -> void:
	begin("B05-kind")
	var bs = mkstore("b05k")
	var root: String = bs.ws.root
	var fifo := root.path_join("fifo.bin")
	var sock := root.path_join("sock.bin")
	var lf := root.path_join("lf")
	var ls := root.path_join("ls")
	write_raw(root.path_join("regular.bin"), "普通".to_utf8_buffer())
	DirAccess.make_dir_absolute(root.path_join("adir"))
	ok("FIFO/socket fixtures created", mk_fifo(fifo) and mk_sock(sock), [stat_type(fifo), stat_type(sock)])
	ok("link to FIFO/socket fixtures created", ln_s(fifo, lf) and ln_s(sock, ls), [stat_type(lf), stat_type(ls)])
	eq("member_kind: regular", WorldStore.member_kind(root, "regular.bin"), "plain")
	eq("member_kind: directory", WorldStore.member_kind(root, "adir"), "nonregular")
	eq("member_kind: FIFO", WorldStore.member_kind(root, "fifo.bin"), "nonregular")
	eq("member_kind: socket", WorldStore.member_kind(root, "sock.bin"), "nonregular")
	eq("member_kind: link to FIFO", WorldStore.member_kind(root, "lf"), "nonregular")
	eq("member_kind: link to socket", WorldStore.member_kind(root, "ls"), "nonregular")
	eq("member_kind: absent", WorldStore.member_kind(root, "absent.bin"), "absent")
	eq("member_kind: missing/unopenable parent", WorldStore.member_kind(root.path_join("missing"), "x"), "unknown")

	begin("B05-case")
	var ci := case_insensitive(root)
	if ci:
		write_raw(root.path_join("World-2.JSON"), "别名".to_utf8_buffer())
		write_raw(root.path_join("World-2.JSON.pending"), "别名".to_utf8_buffer())
		ok("case alias fixtures keep their own spelling", has_name(root, "World-2.JSON")
			and has_name(root, "World-2.JSON.pending") and not has_name(root, "world-2.json"))
		eq("member_kind: case alias of a regular file", WorldStore.member_kind(root, "world-2.json"), "plain")
		eq("member_kind: case alias of a regular pending file", WorldStore.member_kind(root, "world-2.json.pending"), "plain")
	else:
		ok("case-sensitive volume: alias member_kind cases skipped", true)

	begin("B05-world")
	bs = mkstore("b05w")
	root = bs.ws.root
	var c: Dictionary = bs.ws.commit(boot)
	ok("normal world save still succeeds", c["ok"] and c["seq"] == 2
		and FileAccess.file_exists(root.path_join("world-2.json")) and not has_name(root, "world-2.json.pending"), c)
	var fifo_t := root.path_join("world-3.json")
	ok("world target FIFO fixture", mk_fifo(fifo_t))
	var before := wfiles(root)
	var c2: Dictionary = bs.ws.commit(boot)
	ok("world target FIFO: refused as non-regular", not c2["ok"] and c2["seq"] == 3
		and String(c2["error"]).find("非普通节点") >= 0, c2)
	ok("world target FIFO: node type unchanged", stat_type(fifo_t).begins_with("Fifo"))
	ok("world target FIFO: no pending", not has_name(root, "world-3.json.pending"))
	eq("world target FIFO: no overwrite/removal", wfiles(root), before)
	ok("world target FIFO: lock still held (failure, not link read-only)", bs.ws.locked)

	bs = mkstore("b05p")
	root = bs.ws.root
	var pf := root.path_join("world-2.json.pending")
	ok("world pending FIFO fixture", mk_fifo(pf))
	before = wfiles(root)
	c2 = bs.ws.commit(boot)
	ok("world pending FIFO: refused as non-regular", not c2["ok"] and String(c2["error"]).find("非普通节点") >= 0, c2)
	ok("world pending FIFO: node type unchanged", stat_type(pf).begins_with("Fifo"))
	ok("world pending FIFO: no target written", not has_name(root, "world-2.json"))
	eq("world pending FIFO: nothing changed", wfiles(root), before)

	bs = mkstore("b05s")
	root = bs.ws.root
	var st := root.path_join("world-2.json")
	ok("world target socket fixture", mk_sock(st))
	before = wfiles(root)
	c2 = bs.ws.commit(boot)
	ok("world target socket: refused as non-regular", not c2["ok"] and String(c2["error"]).find("非普通节点") >= 0, c2)
	ok("world target socket: type unchanged", stat_type(st).begins_with("Socket"))
	ok("world target socket: no pending", not has_name(root, "world-2.json.pending"))
	eq("world target socket: no overwrite/removal", wfiles(root), before)

	bs = mkstore("b05d")
	root = bs.ws.root
	ok("world target directory fixture", DirAccess.make_dir_absolute(root.path_join("world-2.json")) == OK)
	before = wfiles(root)
	c2 = bs.ws.commit(boot)
	ok("world target directory: refused as non-regular", not c2["ok"] and String(c2["error"]).find("非普通节点") >= 0, c2)
	ok("world target directory: still a directory", DirAccess.dir_exists_absolute(root.path_join("world-2.json")))
	ok("world target directory: no pending", not has_name(root, "world-2.json.pending"))
	eq("world target directory: nothing changed", wfiles(root), before)

	bs = mkstore("b05r")
	root = bs.ws.root
	var rt := root.path_join("world-2.json")
	write_raw(rt, "占位".to_utf8_buffer())
	var rt_b := rd(rt)
	c2 = bs.ws.commit(boot)
	ok("world target regular file: still refused", not c2["ok"] and String(c2["error"]).find("已存在") >= 0, c2)
	eq("world target regular file: bytes unchanged", rd(rt), rt_b)
	ok("world target regular file: no pending", not has_name(root, "world-2.json.pending"))

	bs = mkstore("b05lf")
	root = bs.ws.root
	var ext_f := fresh("b05lf-out").path_join("ext.fifo")
	ok("external FIFO fixture", mk_fifo(ext_f))
	var lf_t := root.path_join("world-2.json")
	ok("world target link to FIFO fixture", ln_s(ext_f, lf_t))
	var ext_f_type := stat_type(ext_f)
	c2 = bs.ws.commit(boot)
	ok("world target link to FIFO: refused naming the link", not c2["ok"]
		and String(c2["error"]).begins_with("存档目录内发现链接") and String(c2["error"]).find("world-2.json") >= 0, c2)
	ok("world target link to FIFO: link kept", is_link_at(lf_t))
	eq("world target link to FIFO: external node unchanged", stat_type(ext_f), ext_f_type)
	ok("world target link to FIFO: lock released (read-only)", not bs.ws.locked)
	ok("world target link to FIFO: no pending", not has_name(root, "world-2.json.pending"))

	bs = mkstore("b05ls")
	root = bs.ws.root
	var ext_s := fresh("b05ls-out").path_join("ext.sock")
	ok("external socket fixture", mk_sock(ext_s))
	var ls_t := root.path_join("world-2.json")
	ok("world target link to socket fixture", ln_s(ext_s, ls_t))
	var ext_s_type := stat_type(ext_s)
	c2 = bs.ws.commit(boot)
	ok("world target link to socket: refused naming the link", not c2["ok"]
		and String(c2["error"]).begins_with("存档目录内发现链接") and String(c2["error"]).find("world-2.json") >= 0, c2)
	ok("world target link to socket: link kept", is_link_at(ls_t))
	eq("world target link to socket: external node unchanged", stat_type(ext_s), ext_s_type)
	ok("world target link to socket: lock released (read-only)", not bs.ws.locked)
	ok("world target link to socket: no pending", not has_name(root, "world-2.json.pending"))

	if ci:
		bs = mkstore("b05cir")
		root = bs.ws.root
		var at := root.path_join("World-2.JSON")
		write_raw(at, "target alias".to_utf8_buffer())
		var at_b := rd(at)
		before = wfiles(root)
		c2 = bs.ws.commit(boot)
		ok("world target case alias regular file: refused as existing", not c2["ok"]
			and String(c2["error"]).find("已存在") >= 0, c2)
		eq("world target case alias regular file: bytes unchanged", rd(at), at_b)
		ok("world target case alias regular file: no lowercase target", not has_name(root, "world-2.json"))
		ok("world target case alias regular file: no pending", not has_name(root, "world-2.json.pending"))
		eq("world target case alias regular file: nothing changed", wfiles(root), before)
		ok("world target case alias regular file: lock still held", bs.ws.locked)

		bs = mkstore("b05cif")
		root = bs.ws.root
		var af := root.path_join("World-2.JSON")
		ok("world target case alias FIFO fixture", mk_fifo(af))
		before = wfiles(root)
		c2 = bs.ws.commit(boot)
		ok("world target case alias FIFO: refused as non-regular", not c2["ok"]
			and String(c2["error"]).find("非普通节点") >= 0, c2)
		ok("world target case alias FIFO: type unchanged", stat_type(af).begins_with("Fifo"))
		ok("world target case alias FIFO: no lowercase target", not has_name(root, "world-2.json"))
		ok("world target case alias FIFO: no pending", not has_name(root, "world-2.json.pending"))
		eq("world target case alias FIFO: nothing changed", wfiles(root), before)
		ok("world target case alias FIFO: lock still held", bs.ws.locked)

		bs = mkstore("b05cipr")
		root = bs.ws.root
		var ap := root.path_join("World-2.JSON.pending")
		write_raw(ap, "pending alias".to_utf8_buffer())
		var ap_b := rd(ap)
		before = wfiles(root)
		c2 = bs.ws.commit(boot)
		ok("world pending case alias regular file: refused as existing", not c2["ok"]
			and String(c2["error"]).find("已存在") >= 0, c2)
		eq("world pending case alias regular file: bytes unchanged", rd(ap), ap_b)
		ok("world pending case alias regular file: no target", not has_name(root, "world-2.json"))
		ok("world pending case alias regular file: no lowercase pending", not has_name(root, "world-2.json.pending"))
		eq("world pending case alias regular file: nothing changed", wfiles(root), before)

		bs = mkstore("b05cipf")
		root = bs.ws.root
		ap = root.path_join("World-2.JSON.pending")
		ok("world pending case alias FIFO fixture", mk_fifo(ap))
		before = wfiles(root)
		c2 = bs.ws.commit(boot)
		ok("world pending case alias FIFO: refused as non-regular", not c2["ok"]
			and String(c2["error"]).find("非普通节点") >= 0, c2)
		ok("world pending case alias FIFO: type unchanged", stat_type(ap).begins_with("Fifo"))
		ok("world pending case alias FIFO: no target", not has_name(root, "world-2.json"))
		ok("world pending case alias FIFO: no lowercase pending", not has_name(root, "world-2.json.pending"))
		eq("world pending case alias FIFO: nothing changed", wfiles(root), before)
	else:
		ok("case-sensitive volume: world alias cases skipped", true)

	begin("B05-blueprint")
	bs = mkstore("b05b")
	root = bs.ws.root
	var d := bdir(bs)
	var id: String = bs.save("F01", null, "基", IT_A)["id"]
	var g1 := rd(d.path_join(fn(id, 1)))
	var t2 := d.path_join(fn(id, 2))
	ok("blueprint target FIFO fixture", mk_fifo(t2))
	var before_bp := snap(d)
	var c3: String = bs._commit("F01", id, 2, "save", "覆盖", norm(IT_B))
	ok("blueprint target FIFO: _commit refused as non-regular", c3.find("非普通节点") >= 0, c3)
	ok("blueprint target FIFO: type unchanged", stat_type(t2).begins_with("Fifo"))
	ok("blueprint target FIFO: no pending", not has_name(d, fn(id, 2, "pending")))
	eq("blueprint target FIFO: gen 1 kept", rd(d.path_join(fn(id, 1))), g1)
	eq("blueprint target FIFO: nothing else written", snap(d), before_bp)
	ok("blueprint target FIFO: still locked and listable", bs.ws.locked and bs.list("F01")["ok"])
	var r: Dictionary = bs.save("F01", id, "覆盖", IT_B)
	ok("blueprint save with a special target: refused by the scan barrier", not r["ok"]
		and String(r["error"]).begins_with("图纸只读"), r)
	eq("blueprint save with a special target: still nothing written", snap(d), before_bp)

	bs = mkstore("b05bs")
	d = bdir(bs)
	id = bs.save("F01", null, "s", IT_A)["id"]
	var s2 := d.path_join(fn(id, 2))
	ok("blueprint target socket fixture", mk_sock(s2))
	before_bp = snap(d)
	c3 = bs._commit("F01", id, 2, "save", "覆盖", norm(IT_B))
	ok("blueprint target socket: _commit refused as non-regular", c3.find("非普通节点") >= 0, c3)
	ok("blueprint target socket: type unchanged", stat_type(s2).begins_with("Socket"))
	eq("blueprint target socket: nothing written", snap(d), before_bp)

	bs = mkstore("b05bp")
	d = bdir(bs)
	id = bs.save("F01", null, "p", IT_A)["id"]
	var p2 := d.path_join(fn(id, 2, "pending"))
	ok("blueprint pending FIFO fixture", mk_fifo(p2))
	before_bp = snap(d)
	c3 = bs._commit("F01", id, 2, "save", "覆盖", norm(IT_B))
	ok("blueprint pending FIFO: _commit refused as non-regular", c3.find("非普通节点") >= 0, c3)
	ok("blueprint pending FIFO: type unchanged", stat_type(p2).begins_with("Fifo"))
	ok("blueprint pending FIFO: no target written", not has_name(d, fn(id, 2)))
	eq("blueprint pending FIFO: nothing else written", snap(d), before_bp)

	bs = mkstore("b05bd")
	d = bdir(bs)
	id = bs.save("F01", null, "d", IT_A)["id"]
	ok("blueprint target directory fixture", DirAccess.make_dir_absolute(d.path_join(fn(id, 2))) == OK)
	before_bp = snap(d)
	c3 = bs._commit("F01", id, 2, "save", "覆盖", norm(IT_B))
	ok("blueprint target directory: _commit refused as non-regular", c3.find("非普通节点") >= 0, c3)
	ok("blueprint target directory: still a directory", DirAccess.dir_exists_absolute(d.path_join(fn(id, 2))))
	eq("blueprint target directory: nothing written", snap(d), before_bp)

	bs = mkstore("b05br")
	d = bdir(bs)
	id = bs.save("F01", null, "r", IT_A)["id"]
	var r2 := d.path_join(fn(id, 2))
	write_raw(r2, "占位".to_utf8_buffer())
	var r2_b := rd(r2)
	before_bp = snap(d)
	c3 = bs._commit("F01", id, 2, "save", "覆盖", norm(IT_B))
	ok("blueprint target regular file: _commit still refused", c3.find("已存在") >= 0, c3)
	eq("blueprint target regular file: bytes unchanged", rd(r2), r2_b)
	eq("blueprint target regular file: nothing written", snap(d), before_bp)

	bs = mkstore("b05blf")
	d = bdir(bs)
	id = bs.save("F01", null, "l", IT_A)["id"]
	var out := fresh("b05blf-out")
	var ext := out.path_join("ext.fifo")
	ok("blueprint link to FIFO external fixture", mk_fifo(ext))
	var l2 := d.path_join(fn(id, 2))
	ok("blueprint target link to FIFO fixture", ln_s(ext, l2))
	var ext_type := stat_type(ext)
	c3 = bs._commit("F01", id, 2, "save", "覆盖", norm(IT_B))
	ok("blueprint target link to FIFO: _commit refused naming the link", c3.begins_with("存档目录内发现链接")
		and c3.find("存档目录内发现链接") >= 0, c3)
	ok("blueprint target link to FIFO: link kept", is_link_at(l2))
	eq("blueprint target link to FIFO: external node unchanged", stat_type(ext), ext_type)
	ok("blueprint target link to FIFO: lock released (read-only)", not bs.ws.locked)

	bs = mkstore("b05bls")
	d = bdir(bs)
	id = bs.save("F01", null, "ls", IT_A)["id"]
	out = fresh("b05bls-out")
	ext = out.path_join("ext.sock")
	ok("blueprint link to socket external fixture", mk_sock(ext))
	l2 = d.path_join(fn(id, 2))
	ok("blueprint target link to socket fixture", ln_s(ext, l2))
	ext_type = stat_type(ext)
	c3 = bs._commit("F01", id, 2, "save", "覆盖", norm(IT_B))
	ok("blueprint target link to socket: _commit refused naming the link", c3.begins_with("存档目录内发现链接")
		and c3.find("存档目录内发现链接") >= 0, c3)
	ok("blueprint target link to socket: link kept", is_link_at(l2))
	eq("blueprint target link to socket: external node unchanged", stat_type(ext), ext_type)
	ok("blueprint target link to socket: lock released (read-only)", not bs.ws.locked)

	if ci:
		bs = mkstore("b05bcr")
		d = bdir(bs)
		id = bs.save("F01", null, "cr", IT_A)["id"]
		var bta := d.path_join(fn(id, 2).to_upper())
		write_raw(bta, "blueprint alias".to_utf8_buffer())
		var bta_b := rd(bta)
		before_bp = snap(d)
		c3 = bs._commit("F01", id, 2, "save", "覆盖", norm(IT_B))
		ok("blueprint target case alias regular file: _commit refused as existing", c3.find("已存在") >= 0, c3)
		eq("blueprint target case alias regular file: bytes unchanged", rd(bta), bta_b)
		ok("blueprint target case alias regular file: no lowercase target", not has_name(d, fn(id, 2)))
		ok("blueprint target case alias regular file: no pending", not has_name(d, fn(id, 2, "pending")))
		eq("blueprint target case alias regular file: nothing written", snap(d), before_bp)

		bs = mkstore("b05bcf")
		d = bdir(bs)
		id = bs.save("F01", null, "cf", IT_A)["id"]
		var bfa := d.path_join(fn(id, 2).to_upper())
		ok("blueprint target case alias FIFO fixture", mk_fifo(bfa))
		before_bp = snap(d)
		c3 = bs._commit("F01", id, 2, "save", "覆盖", norm(IT_B))
		ok("blueprint target case alias FIFO: _commit refused as non-regular", c3.find("非普通节点") >= 0, c3)
		ok("blueprint target case alias FIFO: type unchanged", stat_type(bfa).begins_with("Fifo"))
		ok("blueprint target case alias FIFO: no lowercase target", not has_name(d, fn(id, 2)))
		ok("blueprint target case alias FIFO: no pending", not has_name(d, fn(id, 2, "pending")))
		eq("blueprint target case alias FIFO: nothing written", snap(d), before_bp)

		bs = mkstore("b05bcpr")
		d = bdir(bs)
		id = bs.save("F01", null, "cpr", IT_A)["id"]
		var bpa := d.path_join(fn(id, 2, "pending").to_upper())
		write_raw(bpa, "blueprint pending alias".to_utf8_buffer())
		var bpa_b := rd(bpa)
		before_bp = snap(d)
		c3 = bs._commit("F01", id, 2, "save", "覆盖", norm(IT_B))
		ok("blueprint pending case alias regular file: _commit refused as existing", c3.find("已存在") >= 0, c3)
		eq("blueprint pending case alias regular file: bytes unchanged", rd(bpa), bpa_b)
		ok("blueprint pending case alias regular file: no target", not has_name(d, fn(id, 2)))
		ok("blueprint pending case alias regular file: no lowercase pending",
			not has_name(d, fn(id, 2, "pending")))
		eq("blueprint pending case alias regular file: nothing written", snap(d), before_bp)

		bs = mkstore("b05bcpf")
		d = bdir(bs)
		id = bs.save("F01", null, "cpf", IT_A)["id"]
		bpa = d.path_join(fn(id, 2, "pending").to_upper())
		ok("blueprint pending case alias FIFO fixture", mk_fifo(bpa))
		before_bp = snap(d)
		c3 = bs._commit("F01", id, 2, "save", "覆盖", norm(IT_B))
		ok("blueprint pending case alias FIFO: _commit refused as non-regular", c3.find("非普通节点") >= 0, c3)
		ok("blueprint pending case alias FIFO: type unchanged", stat_type(bpa).begins_with("Fifo"))
		ok("blueprint pending case alias FIFO: no target", not has_name(d, fn(id, 2)))
		ok("blueprint pending case alias FIFO: no lowercase pending", not has_name(d, fn(id, 2, "pending")))
		eq("blueprint pending case alias FIFO: nothing written", snap(d), before_bp)
	else:
		ok("case-sensitive volume: blueprint alias cases skipped", true)
