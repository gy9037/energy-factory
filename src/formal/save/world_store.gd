extends RefCounted
## Generational world store (FT-02 §9.2–§9.5, K-14, K-15, U-19). Files under the save root:
##   world-<seq>.json          committed generations (newest 3 kept)
##   world-<seq>.json.pending  being written; never loaded
##   writer.lock/owner.json    single-writer lock (make_dir is the atomic claim)
##   quarantine/               invalid originals, never deleted automatically
##   blueprints/<field>/       blueprint files (blueprint_store.gd: same lock, same link rules)
## Without the lock the store is read-only: it loads, but never writes, renames or quarantines.
## Game paths inside the root must be plain files/dirs (FT-02 §11, K-18): every open, write, rename
## and delete first checks the target and its in-root parent with is_link. A link is never followed,
## moved or deleted; the root becomes read-only for this open (ro_reason).

const Codec = preload("res://src/formal/save/codec.gd")
const SaveRoot = preload("res://src/formal/save/save_root.gd")
const Dec = preload("res://src/formal/model/dec.gd")

const KEEP := 3
const LOCK_DIR := "writer.lock"
const QUAR_DIR := "quarantine"
## Blueprint files (FT-07 §7.2), written by blueprint_store.gd under this store's writer.lock.
const BP_DIR := "blueprints"
const OWNER := "owner.json"
## Decimal form of the seq upper bound (shared with the codec, Dec.MAX_JSON_INT = 2^53 - 1).
const MAX_SEQ_DIGITS := "9007199254740991"

var cat
var root := ""
var seq_hw := 0
var locked := false
var token := ""
## Non-empty when the store is read-only for a reason other than another writer's lock:
## a link among the game paths, or the seq bound reached. takeover() does not apply then.
var ro_reason := ""
var _da: DirAccess = null
## Seqs of root files known valid (verified at open or committed here). Only these are ever
## removed by routine cleanup, so unverified/abnormal originals are never deleted (U-19).
var good_seqs := {}
## Test-only logical fault injection (FT-02 §9.2 matrix). Never set by the game.
## keys: write, readback (bool); rename: "absent" | "done" | "other"
var fault := {}


func _init(catalog, save_root: String) -> void:
	cat = catalog
	root = save_root


static func _now_ms() -> int:
	return int(Time.get_unix_time_from_system() * 1000.0)


func _p(name: String) -> String:
	return root.path_join(name)


## Kind of the directory member name in dir_path: "absent" | "plain" | "nonregular" | "unknown".
## The parent is listed because FileAccess.file_exists() does not see FIFO/socket entries, and a
## pre-existing directory is not a save target either. Links are normally rejected by _guard before
## this; an entry that is not a plain file (or an unreadable directory) is "nonregular"/"unknown",
## so callers fail closed and never write over, remove or rename it.
## The exact-name scan is not enough on a case-insensitive volume: with World-2.JSON on disk, the
## member world-2.json is not enumerated under that spelling, but the OS resolves its path anyway,
## so every existence test below is also asked through the path before "absent" is returned.
static func member_kind(dir_path: String, name: String) -> String:
	var da := DirAccess.open(dir_path)
	if da == null or da.list_dir_begin() != OK:
		return "unknown"
	var found := false
	while true:
		var n := da.get_next()
		if n == "":
			break
		if n == name:
			found = true
			break
	da.list_dir_end()
	var full := dir_path.path_join(name)
	var link := da.is_link(full)
	var dir := DirAccess.dir_exists_absolute(full)
	var special := da.file_exists(full)
	var plain := FileAccess.file_exists(full)
	if link or dir or special or plain:
		if link or dir:
			return "nonregular"
		return "plain" if plain else "nonregular"
	if not found:
		return "absent"
	return "nonregular"


## "" when name is absent; else why a save must not use it.
static func _exists_error(dir_path: String, name: String) -> String:
	match member_kind(dir_path, name):
		"absent":
			return ""
		"plain":
			return "已存在，不覆盖"
		"unknown":
			return "无法确认（目录不可读），不覆盖"
		_:
			return "已存在（非普通节点：FIFO/socket/目录/链接等），不覆盖"


## Seq digits of a generation-like name "world-<digits>.json[...]" (canonical decimal: digits only,
## no leading zero), or "" for any other name. The value may exceed the seq bound.
static func _seq_digits(name: String) -> String:
	if not name.begins_with("world-"):
		return ""
	var rest := name.substr(6)
	var dot := rest.find(".json")
	if dot <= 0:
		return ""
	var digits := rest.substr(0, dot)
	if digits.begins_with("0"):
		return ""
	for ch in digits:
		if ch < "0" or ch > "9":
			return ""
	return digits


static func _over_bound(digits: String) -> bool:
	return digits.length() > MAX_SEQ_DIGITS.length() \
		or (digits.length() == MAX_SEQ_DIGITS.length() and digits > MAX_SEQ_DIGITS)


## Seq in a file name "world-<n>.json[...]" with 1 <= n <= 2^53 - 1 (the codec's seq range), or -1.
static func name_seq(name: String) -> int:
	var digits := _seq_digits(name)
	if digits == "" or _over_bound(digits):
		return -1
	return digits.to_int()


## true if path is a link (file, dir or dangling). Fails closed when the root cannot be opened.
func _link(path: String) -> bool:
	if _da == null:
		_da = DirAccess.open(root)
	return _da == null or _da.is_link(path)


## Checks every path; on the first link the root becomes read-only. Returns true if none is a link.
func _guard(paths: Array) -> bool:
	for p in paths:
		if _link(p):
			_link_found([String(p).trim_prefix(root).trim_prefix("/")])
			return false
	return true


func _link_found(names: Array) -> void:
	if ro_reason == "" or not ro_reason.begins_with("存档目录内发现链接"):
		ro_reason = "存档目录内发现链接（%s），不跟随、不移动、不删除，本次只读" % "、".join(PackedStringArray(names))
	_release_lock()


## Game paths in the root that are links: world-* entries, quarantine/, writer.lock/ and blueprints/
## themselves and their entries, and every entry of each plain blueprints/<field>/ (FT-07 §8). Only
## names are listed; nothing is opened through a link.
func _scan_links() -> Array:
	var out: Array = []
	for n in Array(_da.get_files()) + Array(_da.get_directories()):
		if (n.begins_with("world-") or n in [QUAR_DIR, LOCK_DIR, BP_DIR]) and _link(_p(n)):
			out.append(n)
	for sub in [QUAR_DIR, LOCK_DIR, BP_DIR]:
		out.append_array(_links_in(sub, out))
	if not out.has(BP_DIR) and DirAccess.dir_exists_absolute(_p(BP_DIR)):
		var bd := DirAccess.open(_p(BP_DIR))
		if bd != null:
			for f in bd.get_directories():
				out.append_array(_links_in(BP_DIR + "/" + f, out))
	return out


## Entries of the in-root dir sub that are links ("sub/name"); none when sub itself is listed in out.
func _links_in(sub: String, out: Array) -> Array:
	var found: Array = []
	if out.has(sub) or not DirAccess.dir_exists_absolute(_p(sub)):
		return found
	var sd := DirAccess.open(_p(sub))
	if sd == null:
		return found
	for n in Array(sd.get_files()) + Array(sd.get_directories()):
		if _link(_p(sub).path_join(n)):
			found.append(sub + "/" + n)
	return found


static func _is_web() -> bool:
	return OS.has_feature("web")


func _claim_lock() -> bool:
	var lock := _p(LOCK_DIR)
	if not _guard([lock]):
		return false
	var e := DirAccess.make_dir_absolute(lock)
	if e != OK and _is_web() and DirAccess.dir_exists_absolute(lock):
		# Browser tab close/refresh skips shutdown(), leaving writer.lock persisted in IndexedDB.
		var owner := lock.path_join(OWNER)
		if not _guard([lock, owner]):
			return false
		DirAccess.remove_absolute(owner)
		DirAccess.remove_absolute(lock)
		e = DirAccess.make_dir_absolute(lock)
	if e != OK:
		return false
	if not _guard([lock, lock.path_join(OWNER)]):
		return false
	token = Crypto.new().generate_random_bytes(16).hex_encode()
	var f := FileAccess.open(lock.path_join(OWNER), FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify({"pid": OS.get_process_id(), "wall_ms": _now_ms(), "token": token}, "", true))
	f.close()
	return true


func _lock_is_mine() -> bool:
	if not locked:
		return false
	var owner := _p(LOCK_DIR).path_join(OWNER)
	if _link(_p(LOCK_DIR)) or _link(owner) or not FileAccess.file_exists(owner):
		return false
	var j := JSON.new()  # quiet: a missing / damaged owner.json (lock taken over) logs nothing
	if j.parse(FileAccess.get_file_as_string(owner)) != OK:
		return false
	return typeof(j.data) == TYPE_DICTIONARY and j.data.get("token") == token


## Removes our own lock (only if writer.lock and owner.json are plain and carry our token).
func _release_lock() -> void:
	if _lock_is_mine():
		DirAccess.remove_absolute(_p(LOCK_DIR).path_join(OWNER))
		DirAccess.remove_absolute(_p(LOCK_DIR))
	locked = false


## Opens the root. Returns {status, world, notes[], readonly}.
## status: new | loaded | recovered | blocked_future | blocked_mismatch | blocked_invalid
func open() -> Dictionary:
	var notes: Array = []
	ro_reason = ""
	locked = false
	seq_hw = 0
	good_seqs = {}
	_da = DirAccess.open(root)
	if _da == null:
		return {"status": "blocked_invalid", "world": null, "notes": ["无法打开存档目录"], "readonly": true}
	var links := _scan_links()
	if not links.is_empty():
		_link_found(links)
		notes.append(ro_reason)
	else:
		locked = _claim_lock()
		if ro_reason != "":
			notes.append(ro_reason)
		elif not locked:
			notes.append("另一个窗口可能正在使用此存档（写锁已存在），本次只读")
	var gens: Array = []  # [{seq, name}]
	var over: Array = []
	for n in _da.get_files():
		if links.has(n):
			seq_hw = maxi(seq_hw, name_seq(n))
			continue
		var s := name_seq(n)
		if s < 0:
			if _seq_digits(n) != "":
				over.append(n)
			continue
		seq_hw = maxi(seq_hw, s)
		if n == "world-%d.json" % s:
			gens.append({"seq": s, "name": n})
	if not links.has(QUAR_DIR) and DirAccess.dir_exists_absolute(_p(QUAR_DIR)):
		var qd := DirAccess.open(_p(QUAR_DIR))
		if qd != null:
			for n in qd.get_files():
				if _seq_digits(n) != "" and name_seq(n) < 0:
					over.append(QUAR_DIR + "/" + n)
				seq_hw = maxi(seq_hw, maxi(name_seq(n), 0))
	for n in over:
		notes.append("%s：编号超出上限（2^53-1），未读取，原文件保留" % n)
	if not over.is_empty():
		seq_hw = Dec.MAX_JSON_INT
	if seq_hw >= Dec.MAX_JSON_INT:
		_exhausted()
		notes.append(ro_reason)
	gens.sort_custom(func(a, b): return a["seq"] > b["seq"])
	var chosen = null
	var invalid: Array = []
	var future := false
	var mismatch := false
	for g in gens:
		var r := _read(g["name"])
		match r["kind"]:
			"link":
				notes.append(ro_reason)
			"valid":
				if r["world"]["seq"] != g["seq"]:
					invalid.append(g)
					notes.append("%s：文件名与 payload seq 不一致" % g["name"])
				else:
					good_seqs[g["seq"]] = true
					if chosen == null:
						chosen = {"seq": g["seq"], "world": r["world"], "name": g["name"]}
			"demo":
				notes.append("%s 是旧 demo 存档，正式测试版不读取（未改动）" % g["name"])
			"future":
				future = true
				notes.append("%s：%s，原文件已保留" % [g["name"], r["error"]])
			"mismatch":
				mismatch = true
				notes.append("%s：%s，原文件已保留" % [g["name"], r["error"]])
			_:
				invalid.append(g)
				notes.append("%s 无效：%s" % [g["name"], r["error"]])
	if future:
		return {"status": "blocked_future", "world": null, "notes": notes, "readonly": true}
	if mismatch:
		return {"status": "blocked_mismatch", "world": null, "notes": notes, "readonly": true}
	if chosen == null:
		if invalid.is_empty():
			return {"status": "new", "world": null, "notes": notes, "readonly": not locked}
		return {"status": "blocked_invalid", "world": null, "notes": notes + ["存档全部无效，原文件全部保留"], "readonly": true}
	seq_hw = maxi(seq_hw, chosen["seq"])
	var status := "loaded"
	for g in invalid:
		if g["seq"] > chosen["seq"]:
			status = "recovered"
	if status == "recovered":
		notes.append("已从上一份存档恢复（world-%d）" % chosen["seq"])
	for g in invalid:
		if not locked:
			break
		var q := _quarantine(g["name"])
		if q != "":
			notes.append("已隔离 %s → %s" % [g["name"], q])
		elif ro_reason != "":
			notes.append("%s 未隔离，原文件未动：%s" % [g["name"], ro_reason])
		else:
			notes.append("隔离 %s 失败，原文件未动" % g["name"])
	return {"status": status, "world": chosen["world"], "notes": notes, "readonly": not locked}


func _exhausted() -> void:
	ro_reason = "存档编号已达上限（%d），不能再保存，本次只读" % Dec.MAX_JSON_INT
	_release_lock()


func _read(name: String) -> Dictionary:
	if not _guard([_p(name)]):
		return {"kind": "link", "world": null, "error": ro_reason}
	var f := FileAccess.open(_p(name), FileAccess.READ)
	if f == null:
		return {"kind": "invalid", "world": null, "error": "无法读取"}
	if f.get_length() > Codec.MAX_BYTES:
		f.close()
		return {"kind": "invalid", "world": null, "error": "超过 1 MiB 上限"}
	var b := f.get_buffer(f.get_length())
	f.close()
	return Codec.decode(cat, b)


## Moves root/<name> to quarantine/<name>.q-<wall_ms>-<k>, never overwriting. Returns new path or "".
func _quarantine(name: String) -> String:
	var qdir := _p(QUAR_DIR)
	if not _guard([_p(name), qdir]):
		return ""
	if not DirAccess.dir_exists_absolute(qdir) and DirAccess.make_dir_absolute(qdir) != OK:
		return ""
	var base := "%s.q-%d" % [name, _now_ms()]
	var k := 0
	var dst := qdir.path_join("%s-%d" % [base, k])
	while FileAccess.file_exists(dst) or DirAccess.dir_exists_absolute(dst) or _link(dst):
		k += 1
		dst = qdir.path_join("%s-%d" % [base, k])
	if not _guard([_p(name), qdir]) or DirAccess.rename_absolute(_p(name), dst) != OK:
		return ""
	return dst


static func _sha(b: PackedByteArray) -> String:
	var h := HashingContext.new()
	h.start(HashingContext.HASH_SHA256)
	h.update(b)
	return h.finish().hex_encode()


## Commits world as generation seq_hw+1. Returns {ok, seq, world, error}. The input is not modified;
## on success "world" is the committed copy (with its seq). On failure nothing is swapped in.
func commit(w: Dictionary) -> Dictionary:
	if not locked:
		return _cf(0, ro_reason if ro_reason != "" else "只读：未持有写锁")
	if not _guard([_p(LOCK_DIR), _p(LOCK_DIR).path_join(OWNER)]):
		return _cf(0, ro_reason)
	if not _lock_is_mine():
		return _cf(0, "写锁已不属于本进程")
	if seq_hw >= Dec.MAX_JSON_INT:
		_exhausted()
		return _cf(0, ro_reason)
	var n := seq_hw + 1
	seq_hw = n
	var cand: Dictionary = w.duplicate(true)
	cand["seq"] = n
	var bytes := Codec.envelope_bytes(cand)
	if bytes.size() > Codec.MAX_BYTES:
		return _cf(n, "存档超过 1 MiB 上限")
	var cand_sha := _sha(bytes)
	var tname := "world-%d.json" % n
	var target := _p(tname)
	var pending := target + ".pending"
	if not _guard([target, pending]):
		return _cf(n, ro_reason)
	var why := _exists_error(root, tname)
	if why == "":
		why = _exists_error(root, tname + ".pending")
	if why != "":
		return _cf(n, "目标或 pending " + why)
	var f := FileAccess.open(pending, FileAccess.WRITE)
	if f == null:
		return _cf(n, "无法写入 pending（%d）" % FileAccess.get_open_error())
	if fault.get("write", false):
		f.store_buffer(bytes.slice(0, bytes.size() / 2))
		f.close()
		return _cf(n, "写入失败（注入）")
	f.store_buffer(bytes)
	f.flush()
	var werr := f.get_error()
	f.close()
	if werr != OK:
		return _cf(n, "写入失败（%d）" % werr)
	if not _guard([target, pending]):
		return _cf(n, ro_reason)
	if member_kind(root, tname + ".pending") != "plain":
		return _cf(n, "pending 已不是普通文件：未提交（pending 保留）")
	var back := FileAccess.get_file_as_bytes(pending)
	if fault.get("readback", false) and back.size() > 0:
		back[back.size() / 2] = back[back.size() / 2] ^ 1
	if back != bytes or _sha(back) != cand_sha:
		return _cf(n, "读回字节不符")
	var chk := Codec.decode(cat, back)
	if chk["kind"] != "valid" or chk["world"]["seq"] != n:
		return _cf(n, "读回校验失败：" + str(chk["error"]))
	var exists := _exists_error(root, tname)
	if exists != "":
		return _cf(n, "目标" + exists + "（pending 保留）")
	var rerr := OK
	match fault.get("rename", ""):
		"absent":
			rerr = ERR_CANT_CREATE
		"done":
			rerr = DirAccess.rename_absolute(pending, target)
			rerr = ERR_CANT_CREATE if rerr == OK else rerr
		"other":
			var o := FileAccess.open(target, FileAccess.WRITE)
			o.store_string("{}")
			o.close()
			rerr = ERR_CANT_CREATE
		_:
			rerr = DirAccess.rename_absolute(pending, target)
	if rerr != OK:
		if not _guard([target]):
			return _cf(n, ro_reason)
		if not FileAccess.file_exists(target):
			return _cf(n, "改名失败，目标不存在：未提交（pending 保留）")
		if _sha(FileAccess.get_file_as_bytes(target)) != cand_sha:
			return _cf(n, "改名报错且目标内容不同：未提交")
	# Commit point passed. Best-effort removal of known-good generations older than the newest 3;
	# a link is never removed (the root turns read-only, the commit itself stands).
	good_seqs[n] = true
	for s in good_seqs.keys():
		if s <= n - KEEP and locked:
			var old := _p("world-%d.json" % s)
			if _guard([old]) and DirAccess.remove_absolute(old) == OK:
				good_seqs.erase(s)
	if n >= Dec.MAX_JSON_INT:
		_exhausted()
	SaveRoot.mark_web_world_written(n, target, tname, bytes.size(), cand_sha)
	return {"ok": true, "seq": n, "world": cand, "error": ""}


func _cf(n: int, msg: String) -> Dictionary:
	return {"ok": false, "seq": n, "world": null, "error": msg}


## Explicit player takeover of a stale lock. Caller must open() again afterwards.
## Refused (nothing removed) when writer.lock or owner.json is a link.
func takeover() -> bool:
	var lock := _p(LOCK_DIR)
	if not _guard([lock, lock.path_join(OWNER)]):
		return false
	DirAccess.remove_absolute(lock.path_join(OWNER))
	DirAccess.remove_absolute(lock)
	return not DirAccess.dir_exists_absolute(lock)


func close() -> void:
	_release_lock()
