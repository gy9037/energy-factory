extends RefCounted
## Blueprint store (FT-07 kickoff checklist v0.2 §7.2, §8; L-05, L-06). Files under the world's save root:
##   blueprints/<field>/<id>.<gen16>.json          committed save generation
##   blueprints/<field>/<id>.<gen16>.deleted.json  committed delete mark (kept: the ID never comes back)
##   blueprints/<field>/<id>.<gen16>.pending       being written; never loaded
## id: 32 lowercase hex, random (never the player's name); gen: 1 .. 2^53 - 1 as 16 zero-padded digits.
## Envelope {"payload": <canonical JSON text>, "sha256": <SHA-256 of its UTF-8, lowercase hex>}, at most
## 256 KiB, the size checked before any read or parse. The file name and the payload's field / id / gen /
## op must agree.
## Writes go only through the world store's single writer.lock (same root, same token): without it every
## write is refused and reads still work. Before every open, write, rename and remove, blueprints/,
## blueprints/<field>/ and the file are checked with the world store's link guard; a link turns the whole
## root read-only and is never followed, moved or removed. Nothing is ever written into an existing name
## (a pre-existing pending / final name, also a hard link, is refused). Reads never touch the world.
## One file is
##   valid     schema 1, our rules and content, strict fields, identity equal to its name
##   invalid   damaged / truncated envelope or a wrong schema-1 shape: skipped (with a note) towards an
##             older valid generation of the ID; never removed
##   future    a newer schema            | read-only barrier for the ID: never skipped, overwritten or
##   mismatch  other rules or content    | removed; no new generation and no delete on it
##   unknown   no blueprint identity (other format, no schema, over 256 KiB, unreadable): same barrier
## An ID is decided by its highest committed name: a valid .deleted.json -> deleted; any other
## .deleted.json -> blocked (read-only, no fall-back); a .json: valid -> valid, invalid -> the next older
## one, anything else -> that barrier. An ID whose committed names are all invalid is "invalid": nothing
## to load, but still writable. An ID with only a pending file is no blueprint (not listed or counted).
## Interface (§8): list(field), read(field, id) (§8 "load"; load is a GDScript global), save(field,
## id_or_null, name, items), delete(field, id).

const World = preload("res://src/formal/model/world.gd")
const Dec = preload("res://src/formal/model/dec.gd")
const Catalog = preload("res://src/formal/content/catalog.gd")
const Codec = preload("res://src/formal/save/codec.gd")
const WorldStore = preload("res://src/formal/save/world_store.gd")
const Layout = preload("res://src/formal/model/layout.gd")

const FORMAT := "energy-factory-formal-f1-blueprint"
const SCHEMA := 1
const MAX_BYTES := 262144  # 256 KiB, whole envelope
const MAX_IDS := 32
const KEEP := 3
const NAME_MAX := 40
const ID_TRIES := 16
const KEYS := ["blueprint_id", "content", "field", "format", "gen", "items", "name", "op", "rules", "schema"]
const SUFFIX := {"save": ".json", "delete": ".deleted.json", "pending": ".pending"}
## Unicode White_Space without the controls (a name may hold no control at all): trimmed at both ends.
const SPACES := [0x20, 0xA0, 0x1680, 0x2000, 0x2001, 0x2002, 0x2003, 0x2004, 0x2005, 0x2006, 0x2007,
	0x2008, 0x2009, 0x200A, 0x2028, 0x2029, 0x202F, 0x205F, 0x3000]

var cat
var ws
## Test-only logical faults, never set by the game: write, readback, clean (bool);
## rename "absent" | "done" | "other" (other_bytes: what "other" leaves under the final name).
var fault := {}
## sha256 of the payload text of the last generation _commit verified and committed (FT-06 K4e save_ref).
var _committed_sha := ""
## Source of the 16 random bytes of a new ID (replaced in tests).
var id_bytes: Callable = func(): return Crypto.new().generate_random_bytes(16)


func _init(catalog, world_store) -> void:
	cat = catalog
	ws = world_store


static func file_name(id: String, gen: int, op: String) -> String:
	return "%s.%s%s" % [id, String.num_int64(gen).lpad(16, "0"), SUFFIX[op]]


## {id, gen, op} of "<32 hex>.<16 digits><suffix>" with op save | delete | pending; gen is 0 for
## "0000000000000000" and -1 above 2^53 - 1. {} for any other name.
static func parse_name(n: String) -> Dictionary:
	if n.length() < 54 or n[32] != "." or not World.is_hex(n.substr(0, 32), 32):
		return {}
	var digits := n.substr(33, 16)
	for ch in digits:
		if ch < "0" or ch > "9":
			return {}
	var rest := n.substr(49)
	for op in SUFFIX:
		if rest == SUFFIX[op]:
			var gen := -1 if digits > WorldStore.MAX_SEQ_DIGITS else digits.to_int()
			return {"id": n.substr(0, 32), "gen": gen, "op": op}
	return {}


## The stored form of a player name: {ok, name, error}. No C0 / C1 control anywhere (U+0000–001F,
## U+007F–009F); Unicode spaces trimmed at both ends; then 1..40 code points.
static func check_name(v) -> Dictionary:
	if typeof(v) != TYPE_STRING:
		return {"ok": false, "name": "", "error": "名称不是文本"}
	var s: String = v
	for i in s.length():
		var c := s.unicode_at(i)
		if c <= 0x1F or (c >= 0x7F and c <= 0x9F):
			return {"ok": false, "name": "", "error": "名称含控制字符"}
	var a := 0
	var b := s.length()
	while a < b and s.unicode_at(a) in SPACES:
		a += 1
	while b > a and s.unicode_at(b - 1) in SPACES:
		b -= 1
	var t := s.substr(a, b - a)
	if t.length() < 1 or t.length() > NAME_MAX:
		return {"ok": false, "name": "", "error": "名称须为 1–40 个字（去掉首尾空格后）"}
	return {"ok": true, "name": t, "error": ""}


## Strict UTF-8 (no overlong form, surrogate or value above U+10FFFF), checked quietly: the engine's
## decoder would log an error line for a damaged file.
static func _utf8_ok(b: PackedByteArray) -> bool:
	var i := 0
	var n := b.size()
	while i < n:
		var c := b[i]
		if c < 0x80:
			i += 1
			continue
		var k := 0
		var lo := 0x80
		var hi := 0xBF
		if c >= 0xC2 and c <= 0xDF:
			k = 1
		elif c >= 0xE0 and c <= 0xEF:
			k = 2
			if c == 0xE0:
				lo = 0xA0
			elif c == 0xED:
				hi = 0x9F
		elif c >= 0xF0 and c <= 0xF4:
			k = 3
			if c == 0xF0:
				lo = 0x90
			elif c == 0xF4:
				hi = 0x8F
		else:
			return false
		if i + k >= n:
			return false
		for j in range(1, k + 1):
			var d := b[i + j]
			if (j == 1 and (d < lo or d > hi)) or d < 0x80 or d > 0xBF:
				return false
		i += k + 1
	return true


static func _k(kind: String, err: String, label: String = "") -> Dictionary:
	return {"kind": kind, "p": null, "name": label, "error": err}


## Classifies the bytes of the file of field whose name gave want {id, gen, op}. Returns {kind, p, name,
## error}: kind valid | invalid | future | mismatch | unknown. p (items normalised) only when valid; name is
## the payload's name when it is a well-formed one (the label of a read-only entry), else "".
## Minimal identity (format, schema, rules, content) is judged before any schema-1 rule.
static func classify(cat, bytes: PackedByteArray, field: String, want: Dictionary) -> Dictionary:
	if bytes.size() > MAX_BYTES:
		return _k("unknown", "超过 256 KiB 上限，未解析")
	if not _utf8_ok(bytes):
		return _k("invalid", "不是有效 UTF-8（损坏）")
	var je := JSON.new()
	if je.parse(bytes.get_string_from_utf8()) != OK:
		return _k("invalid", "信封无法解析（损坏或截断）")
	var env = je.data
	if typeof(env) != TYPE_DICTIONARY or env.size() != 2 or typeof(env.get("payload")) != TYPE_STRING \
			or typeof(env.get("sha256")) != TYPE_STRING:
		return _k("unknown", "不是图纸信封（未知格式）")
	var txt: String = env["payload"]
	if txt.sha256_text() != env["sha256"]:
		return _k("invalid", "信封哈希不符（损坏）")
	var jp := JSON.new()
	if jp.parse(txt) != OK or typeof(jp.data) != TYPE_DICTIONARY:
		return _k("invalid", "payload 无法解析")
	var raw: Dictionary = jp.data
	var label: String = check_name(raw.get("name"))["name"]
	if typeof(raw.get("format")) != TYPE_STRING or raw["format"] != FORMAT:
		return _k("unknown", "未知格式", label)
	var sch := Dec.json_int(raw.get("schema"))
	if not sch["ok"] or sch["v"] < 1:
		return _k("unknown", "schema 无法识别", label)
	if sch["v"] > SCHEMA:
		return _k("future", "图纸来自更新版本（schema %d）" % sch["v"], label)
	for k in ["rules", "content"]:
		if typeof(raw.get(k)) != TYPE_STRING:
			return _k("invalid", "缺少 %s 或类型不符" % k, label)
	if raw["rules"] != World.RULES or raw["content"] != Catalog.CONTENT_ID:
		return _k("mismatch", "规则或内容版本不符", label)
	var lit := Codec._bad_number_literal(txt)
	if lit != "":
		return _k("invalid", "数值不是范围内的整数：" + lit, label)
	var conv := Codec._ints(raw)
	if not conv["ok"]:
		return _k("invalid", "数值不是整数：" + conv["at"], label)
	var p: Dictionary = conv["v"]
	var keys: Array = p.keys()
	keys.sort()
	if keys != KEYS:
		return _k("invalid", "payload 字段集不符", label)
	if not World.is_hex(p["blueprint_id"], 32) or typeof(p["field"]) != TYPE_STRING \
			or not cat.fields.has(p["field"]) or typeof(p["gen"]) != TYPE_INT or p["gen"] < 1 \
			or typeof(p["op"]) != TYPE_STRING or not (p["op"] in ["save", "delete"]):
		return _k("invalid", "身份字段不符", label)
	if p["blueprint_id"] != want["id"] or p["gen"] != want["gen"] or p["op"] != want["op"] \
			or p["field"] != field:
		return _k("invalid", "文件名与 payload 的场地/ID/代号/操作不一致", label)
	if p["op"] == "delete":
		if typeof(p["name"]) != TYPE_STRING or p["name"] != "" or typeof(p["items"]) != TYPE_ARRAY \
				or not p["items"].is_empty():
			return _k("invalid", "删除标记须 name 为空、items 为空", label)
		return {"kind": "valid", "p": p, "name": "", "error": ""}
	var nm := check_name(p["name"])
	if not nm["ok"] or nm["name"] != p["name"]:
		return _k("invalid", "名称不合规", label)
	var ni := Layout.normalize_intent(cat, p["field"], p["items"])
	if not ni["ok"]:
		return _k("invalid", "items 不合规：" + str(ni["reasons"][0]["code"]), label)
	p["items"] = ni["items"]
	return {"kind": "valid", "p": p, "name": p["name"], "error": ""}


func _bp() -> String:
	return ws._p(WorldStore.BP_DIR)


func _dir(field: String) -> String:
	return _bp().path_join(field)


## World store link guard over blueprints/, blueprints/<field>/ and paths, in that order.
func _guard(field: String, paths: Array = []) -> bool:
	return ws._guard([_bp(), _dir(field)] + paths)


## "" when path is absent; else why a save must not use it. Lists the parent directory through the
## world store's member_kind, so FIFO/socket entries (which FileAccess.file_exists does not see) and
## directories are refused as well; an unreadable directory fails closed.
static func _exists_error(path: String) -> String:
	return WorldStore._exists_error(path.get_base_dir(), path.get_file())


func _field_ok(field) -> bool:
	return typeof(field) == TYPE_STRING and cat.fields.has(field)


## "" when this process holds the world store's writer.lock (owner.json on disk carries our token, both
## paths link-guarded), else the reason writes are refused.
func _writer() -> String:
	if not ws.locked:
		return ws.ro_reason if ws.ro_reason != "" else "只读：未持有写锁"
	var lock: String = ws._p(WorldStore.LOCK_DIR)
	if not ws._guard([lock, lock.path_join(WorldStore.OWNER)]):
		return ws.ro_reason
	if not ws._lock_is_mine():
		return "写锁已不属于本进程"
	return ""


## Reads and classifies committed name c {id, n, gen, op, dir} of field: never through a link, never a
## directory or an out-of-range gen, never more than MAX_BYTES. kind "link" when the guard tripped.
func _read_file(field: String, c: Dictionary) -> Dictionary:
	var path := _dir(field).path_join(c["n"])
	if not _guard(field, [path]):
		return _k("link", ws.ro_reason)
	if c["dir"]:
		return _k("unknown", "同名目录，不是图纸文件")
	if c["gen"] < 0:
		return _k("unknown", "代号超出上限（2^53-1），未读取")
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return _k("unknown", "无法读取")
	var size := f.get_length()
	if size > MAX_BYTES:
		f.close()
		return _k("unknown", "超过 256 KiB 上限，未解析")
	var b := f.get_buffer(size)
	f.close()
	return classify(cat, b, field, {"id": c["id"], "gen": c["gen"], "op": c["op"]})


## All blueprint names of field, grouped by ID, every committed file classified and each ID decided. Every
## entry of the field dir is link-guarded first (a link anywhere there, a pending too, refuses the scan).
## {ok, error, ids, taken}: ids id -> {id, hw, state, gen, name, error, p, notes, names (committed,
## newest first, delete before save on a tie, each with kind / error)}; hw is the highest gen of any
## recognisable name (pending, damaged and over-range ones too; over-range -> 2^53 - 1). state: valid |
## invalid | future | mismatch | unknown | blocked | deleted | residue (pending only). taken: every
## 32-hex prefix "<hex>." among the entries, recognisable or not (new IDs avoid them all).
func _scan(field: String) -> Dictionary:
	var out := {"ok": true, "error": "", "ids": {}, "taken": {}}
	if not _guard(field):
		return {"ok": false, "error": ws.ro_reason, "ids": {}, "taken": {}}
	if not DirAccess.dir_exists_absolute(_dir(field)):
		return out
	var da := DirAccess.open(_dir(field))
	if da == null:
		return {"ok": false, "error": "无法打开图纸目录", "ids": {}, "taken": {}}
	var dirs := Array(da.get_directories())
	var ids: Dictionary = out["ids"]
	for n in Array(da.get_files()) + dirs:
		if not _guard(field, [_dir(field).path_join(n)]):
			return {"ok": false, "error": ws.ro_reason, "ids": {}, "taken": {}}
		if n.length() > 32 and n[32] == "." and World.is_hex(n.substr(0, 32), 32):
			out["taken"][n.substr(0, 32)] = true
		var pn := parse_name(n)
		if pn.is_empty():
			continue
		var id: String = pn["id"]
		if not ids.has(id):
			ids[id] = {"id": id, "hw": 0, "state": "residue", "gen": 0, "name": "", "error": "", "p": null,
				"notes": [], "names": []}
		var e: Dictionary = ids[id]
		var g: int = pn["gen"]
		e["hw"] = Dec.MAX_JSON_INT if g < 0 else maxi(e["hw"], g)
		if pn["op"] != "pending":
			e["names"].append({"id": id, "n": n, "gen": g, "op": pn["op"], "dir": dirs.has(n),
				"key": Dec.MAX_JSON_INT + 1 if g < 0 else g, "kind": "", "error": ""})
	for id in ids:
		if not _decide(field, ids[id]):
			return {"ok": false, "error": ws.ro_reason, "ids": {}, "taken": {}}
	return out


## Classifies every committed name of ID entry e and decides its state (see the header). false when a
## link was met (the root is read-only then).
func _decide(field: String, e: Dictionary) -> bool:
	var names: Array = e["names"]
	names.sort_custom(func(a, b): return a["key"] > b["key"] \
		or (a["key"] == b["key"] and a["op"] == "delete" and b["op"] != "delete"))
	var found := {}
	for c in names:
		var r := _read_file(field, c)
		if r["kind"] == "link":
			return false
		c["kind"] = r["kind"]
		c["error"] = r["error"]
		found[c["n"]] = r
	for c in names:
		var r: Dictionary = found[c["n"]]
		if c["op"] == "delete":
			e["gen"] = c["gen"]
			if c["kind"] == "valid":
				e["state"] = "deleted"
			else:
				e["state"] = "blocked"
				e["error"] = "删除标记 %s 无法确认（%s）：只读，不回退旧版本" % [c["n"], c["error"]]
			return true
		if c["kind"] == "invalid":
			e["state"] = "invalid"
			e["notes"].append("%s 损坏：%s（原文件保留）" % [c["n"], c["error"]])
			continue
		e["gen"] = c["gen"]
		e["name"] = r["name"]
		if c["kind"] == "valid":
			if e["state"] == "invalid":
				e["notes"].append("已回退到第 %d 代" % c["gen"])
			e["state"] = "valid"
			e["p"] = r["p"]
		else:
			e["state"] = c["kind"]
			e["error"] = "%s：%s（只读，原文件保留）" % [c["n"], c["error"]]
		return true
	if e["state"] == "invalid":
		e["error"] = "所有版本都已损坏，无可载入内容（原文件保留）"
	return true


static func _readonly(state: String) -> bool:
	return state in ["future", "mismatch", "unknown", "blocked", "deleted"]


## IDs that take a share of the MAX_IDS quota: every listed one that is not deleted.
static func _used(ids: Dictionary) -> int:
	var k := 0
	for id in ids:
		if not (ids[id]["state"] in ["residue", "deleted"]):
			k += 1
	return k


static func _codes(reasons: Array) -> String:
	var out := PackedStringArray()
	for r in reasons:
		out.append(str(r["code"]))
	return "、".join(out)


static func _fail(r: Dictionary, msg: String) -> Dictionary:
	r["error"] = msg
	return r


## At most MAX_BYTES + 1 bytes of path, quietly ("" bytes when it cannot be opened).
static func _bytes(path: String) -> PackedByteArray:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return PackedByteArray()
	var b := f.get_buffer(mini(f.get_length(), MAX_BYTES + 1))
	f.close()
	return b


## Every blueprint ID of field: {ok, error, entries, used, max}. entries (sorted by id): {id, kind, gen,
## name, readonly, error, notes}; kind is the ID state (valid | invalid | future | mismatch | unknown |
## blocked | deleted). used counts every listed ID that is not deleted, read-only ones included.
## Never writes a blueprint file.
func list(field) -> Dictionary:
	if not _field_ok(field):
		return {"ok": false, "error": "未知场地", "entries": [], "used": 0, "max": MAX_IDS}
	var s := _scan(field)
	if not s["ok"]:
		return {"ok": false, "error": s["error"], "entries": [], "used": 0, "max": MAX_IDS}
	var keys: Array = s["ids"].keys()
	keys.sort()
	var entries: Array = []
	for id in keys:
		var e: Dictionary = s["ids"][id]
		if e["state"] != "residue":
			entries.append({"id": id, "kind": e["state"], "gen": e["gen"], "name": e["name"],
				"readonly": _readonly(e["state"]), "error": e["error"], "notes": e["notes"].duplicate()})
	return {"ok": true, "error": "", "entries": entries, "used": _used(s["ids"]), "max": MAX_IDS}


## §8 load: {ok, kind, id, gen, name, items, error, notes}; ok only for a valid ID (its newest valid
## generation), items a fresh normalised copy. Pending files are never read.
func read(field, id) -> Dictionary:
	var out := {"ok": false, "kind": "", "id": id, "gen": 0, "name": "", "items": [], "error": "", "notes": []}
	if not _field_ok(field):
		return _fail(out, "未知场地")
	if not World.is_hex(id, 32):
		return _fail(out, "图纸 ID 不合规")
	var s := _scan(field)
	if not s["ok"]:
		return _fail(out, s["error"])
	var e = s["ids"].get(id)
	if e == null or e["state"] == "residue":
		return _fail(out, "图纸不存在")
	out["kind"] = e["state"]
	out["gen"] = e["gen"]
	out["name"] = e["name"]
	out["notes"] = e["notes"].duplicate()
	if e["state"] == "valid":
		out["ok"] = true
		out["items"] = e["p"]["items"].duplicate(true)
	elif e["state"] == "deleted":
		out["error"] = "图纸已删除"
	else:
		out["error"] = e["error"]
	return out


## §7.2 save. id null: a new random ID at gen 1 (quota checked first). Else the next generation, one
## above every recognisable name of that ID, of an existing ID in state valid or invalid. name is stored
## trimmed; items must pass normalize_intent (unbought land and missing research may be planned: apply
## refuses them). {ok, committed, id, gen, name, sha256, cleanup_warning, error}: ok == committed, true only when
## this gen's bytes are under the final name; cleanup_warning when old generations could not all be
## removed (the save stands: do not save again). A failure leaves every older generation as it was.
## sha256 (FT-06 K4e): the payload text hash of the committed, read-back-verified generation, else "".
func save(field, id, name, items) -> Dictionary:
	var r := {"ok": false, "committed": false, "id": id, "gen": 0, "name": "", "sha256": "", "cleanup_warning": "",
		"error": ""}
	if not _field_ok(field):
		return _fail(r, "未知场地")
	var nm := check_name(name)
	if not nm["ok"]:
		return _fail(r, nm["error"])
	r["name"] = nm["name"]
	var ni := Layout.normalize_intent(cat, field, items)
	if not ni["ok"]:
		return _fail(r, "布局不合规：" + _codes(ni["reasons"]))
	var lw := _writer()
	if lw != "":
		return _fail(r, lw)
	var s := _scan(field)
	if not s["ok"]:
		return _fail(r, s["error"])
	var e = null
	if id == null:
		if _used(s["ids"]) >= MAX_IDS:
			return _fail(r, "本场地图纸已满 %d 份，请先删除不用的图纸" % MAX_IDS)
		var made := _new_id(s["taken"])
		if made["id"] == "":
			return _fail(r, made["error"])
		r["id"] = made["id"]
		r["gen"] = 1
	else:
		var why := _writable_id(s["ids"], id)
		if why != "":
			return _fail(r, why)
		e = s["ids"][id]
		if e["hw"] >= Dec.MAX_JSON_INT:
			return _fail(r, "该图纸代号已用尽，请另存为新图纸")
		r["gen"] = e["hw"] + 1
	var c := _commit(field, r["id"], r["gen"], "save", r["name"], ni["items"])
	if c != "":
		return _fail(r, "图纸未保存：" + c)
	r["ok"] = true
	r["committed"] = true
	r["sha256"] = _committed_sha
	if not _clean(field, e, KEEP - 1):
		r["cleanup_warning"] = "保存成功，旧版本清理未完成"
	return r


## §7.2 delete: commits a delete mark one gen above every recognisable name of the ID (state valid or
## invalid only), then removes the ID's healthy save generations; damaged / unknown originals stay.
## The ID never comes back. {ok, committed, id, gen, cleanup_warning, error}; a failure before the
## commit point deletes nothing.
func delete(field, id) -> Dictionary:
	var r := {"ok": false, "committed": false, "id": id, "gen": 0, "cleanup_warning": "", "error": ""}
	if not _field_ok(field):
		return _fail(r, "未知场地")
	var lw := _writer()
	if lw != "":
		return _fail(r, lw)
	var s := _scan(field)
	if not s["ok"]:
		return _fail(r, s["error"])
	var why := _writable_id(s["ids"], id)
	if why != "":
		return _fail(r, why)
	var e: Dictionary = s["ids"][id]
	if e["hw"] >= Dec.MAX_JSON_INT:
		return _fail(r, "该图纸代号已用尽，无法写删除标记")
	r["gen"] = e["hw"] + 1
	var c := _commit(field, id, r["gen"], "delete", "", [])
	if c != "":
		return _fail(r, "未删除：" + c)
	r["ok"] = true
	r["committed"] = true
	if not _clean(field, e, 0):
		r["cleanup_warning"] = "已删除，清理待处理"
	return r


## "" when ID id of ids may get a new generation or a delete mark, else why not.
static func _writable_id(ids: Dictionary, id) -> String:
	if not World.is_hex(id, 32):
		return "图纸 ID 不合规"
	var e = ids.get(id)
	if e == null or e["state"] == "residue":
		return "图纸不存在"
	if e["state"] == "deleted":
		return "图纸已删除，不能恢复；请另存为新图纸"
	if _readonly(e["state"]):
		return "图纸只读，不能覆盖或删除：" + e["error"]
	return ""


## {id, error}: a random 32-hex ID none of whose names exist (taken), retried up to ID_TRIES times.
func _new_id(taken: Dictionary) -> Dictionary:
	for i in ID_TRIES:
		var b = id_bytes.call()
		if typeof(b) != TYPE_PACKED_BYTE_ARRAY or b.size() != 16:
			return {"id": "", "error": "图纸 ID 生成失败（随机源不可用）"}
		var h: String = b.hex_encode()
		if not taken.has(h):
			return {"id": h, "error": ""}
	return {"id": "", "error": "图纸 ID 生成失败（%d 次均与已有文件撞号）" % ID_TRIES}


## Writes one generation in the §7.2 order: pending (never over an existing name) -> flush -> read back
## (bytes, SHA-256, classified valid with this identity) -> rename to a final name that did not exist ->
## committed only when the final name holds exactly these bytes, also when the rename reported an error.
## Lock and links are checked again before the write, the rename and the final check. "" when committed,
## else why not (a pending file is left as it is).
func _commit(field: String, id: String, gen: int, op: String, name: String, items: Array) -> String:
	_committed_sha = ""
	var txt := JSON.stringify({"blueprint_id": id, "content": Catalog.CONTENT_ID, "field": field,
		"format": FORMAT, "gen": gen, "items": items, "name": name, "op": op, "rules": World.RULES,
		"schema": SCHEMA}, "", true)
	var bytes := JSON.stringify({"payload": txt, "sha256": txt.sha256_text()}, "", true).to_utf8_buffer()
	if bytes.size() > MAX_BYTES:
		return "超过 256 KiB 上限"
	var sha := WorldStore._sha(bytes)
	var target := _dir(field).path_join(file_name(id, gen, op))
	var pending := _dir(field).path_join(file_name(id, gen, "pending"))
	if not _guard(field):
		return ws.ro_reason
	for p in [_bp(), _dir(field)]:
		if not DirAccess.dir_exists_absolute(p) and DirAccess.make_dir_absolute(p) != OK:
			return "无法创建图纸目录"
	if not _guard(field, [target, pending]):
		return ws.ro_reason
	var why := _exists_error(target)
	if why == "":
		why = _exists_error(pending)
	if why != "":
		return "目标或 pending " + why
	var lw := _writer()
	if lw != "":
		return lw
	var f := FileAccess.open(pending, FileAccess.WRITE)
	if f == null:
		return "无法写入 pending（%d）" % FileAccess.get_open_error()
	if fault.get("write", false):
		f.store_buffer(bytes.slice(0, bytes.size() / 2))
		f.close()
		return "写入失败（注入）"
	f.store_buffer(bytes)
	f.flush()
	var werr := f.get_error()
	f.close()
	if werr != OK:
		return "写入失败（%d）" % werr
	if not _guard(field, [target, pending]):
		return ws.ro_reason
	if WorldStore.member_kind(_dir(field), file_name(id, gen, "pending")) != "plain":
		return "pending 已不是普通文件：未提交"
	var back := _bytes(pending)
	if fault.get("readback", false) and back.size() > 0:
		back[back.size() / 2] = back[back.size() / 2] ^ 1
	if back != bytes or WorldStore._sha(back) != sha:
		return "读回字节不符"
	var chk := classify(cat, back, field, {"id": id, "gen": gen, "op": op})
	if chk["kind"] != "valid":
		return "读回校验失败：" + str(chk["error"])
	lw = _writer()
	if lw != "":
		return lw
	if not _guard(field, [target, pending]):
		return ws.ro_reason
	var exists := _exists_error(target)
	if exists != "":
		return "目标" + exists
	var rerr := OK
	match fault.get("rename", ""):
		"absent":
			rerr = ERR_CANT_CREATE
		"done":
			rerr = DirAccess.rename_absolute(pending, target)
			rerr = ERR_CANT_CREATE if rerr == OK else rerr
		"other":
			var o := FileAccess.open(target, FileAccess.WRITE)
			o.store_buffer(fault.get("other_bytes", "{}".to_utf8_buffer()))
			o.close()
			rerr = ERR_CANT_CREATE
		_:
			rerr = DirAccess.rename_absolute(pending, target)
	if not _guard(field, [target]):
		return "未确认提交：" + ws.ro_reason
	if not FileAccess.file_exists(target):
		return "改名失败，目标不存在：未提交（pending 保留）"
	if WorldStore._sha(_bytes(target)) != sha:
		return "改名报错且目标内容不同：未提交" if rerr != OK else "改名后目标内容不同：未提交"
	_committed_sha = txt.sha256_text()
	return ""


## After a commit: removes the healthy (valid) save generations of ID entry e beyond its newest keep_old,
## each re-guarded and re-classified just before removal. Damaged, unknown, other-version and pending
## files are never removed. false when anything due was left (the lock lost, a link, an error).
func _clean(field: String, e, keep_old: int) -> bool:
	if e == null:
		return true
	var old: Array = []
	for c in e["names"]:
		if c["op"] == "save" and c["kind"] == "valid":
			old.append(c)
	var ok := true
	for i in range(keep_old, old.size()):
		if fault.get("clean", false) or _writer() != "":
			return false
		var c: Dictionary = old[i]
		var path := _dir(field).path_join(c["n"])
		if _read_file(field, c)["kind"] != "valid" or not _guard(field, [path]) \
				or DirAccess.remove_absolute(path) != OK:
			ok = false
	return ok
