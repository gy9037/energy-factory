extends RefCounted
## Generational world store (FT-02 §9.2–§9.5, K-14, K-15, U-19). Files under the save root:
##   world-<seq>.json          committed generations (newest 3 kept)
##   world-<seq>.json.pending  being written; never loaded
##   writer.lock/owner.json    single-writer lock (make_dir is the atomic claim)
##   quarantine/               invalid originals, never deleted automatically
## Without the lock the store is read-only: it loads, but never writes, renames or quarantines.

const Codec = preload("res://src/formal/save/codec.gd")

const KEEP := 3
const LOCK_DIR := "writer.lock"
const QUAR_DIR := "quarantine"

var cat
var root := ""
var seq_hw := 0
var locked := false
var token := ""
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


## Seq in a file name "world-<n>.json[...]", or -1. Only canonical decimal digits count.
static func name_seq(name: String) -> int:
	if not name.begins_with("world-"):
		return -1
	var rest := name.substr(6)
	var dot := rest.find(".json")
	if dot <= 0:
		return -1
	var digits := rest.substr(0, dot)
	if digits.length() > 15 or not digits.is_valid_int() or str(digits.to_int()) != digits or digits.to_int() < 1:
		return -1
	return digits.to_int()


func _claim_lock() -> bool:
	var e := DirAccess.make_dir_absolute(_p(LOCK_DIR))
	if e != OK:
		return false
	token = Crypto.new().generate_random_bytes(16).hex_encode()
	var f := FileAccess.open(_p(LOCK_DIR).path_join("owner.json"), FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify({"pid": OS.get_process_id(), "wall_ms": _now_ms(), "token": token}, "", true))
	f.close()
	return true


func _lock_is_mine() -> bool:
	if not locked:
		return false
	var txt := FileAccess.get_file_as_string(_p(LOCK_DIR).path_join("owner.json"))
	var o = JSON.parse_string(txt)
	return typeof(o) == TYPE_DICTIONARY and o.get("token") == token


## Opens the root. Returns {status, world, notes[], readonly}.
## status: new | loaded | recovered | blocked_future | blocked_mismatch | blocked_invalid
func open() -> Dictionary:
	var notes: Array = []
	locked = _claim_lock()
	if not locked:
		notes.append("另一个窗口可能正在使用此存档（写锁已存在），本次只读")
	var gens: Array = []  # [{seq, name}]
	seq_hw = 0
	good_seqs = {}
	var d := DirAccess.open(root)
	if d == null:
		return {"status": "blocked_invalid", "world": null, "notes": ["无法打开存档目录"], "readonly": true}
	for n in d.get_files():
		var s := name_seq(n)
		if s < 0:
			continue
		seq_hw = maxi(seq_hw, s)
		if n == "world-%d.json" % s:
			gens.append({"seq": s, "name": n})
	var qd := DirAccess.open(_p(QUAR_DIR))
	if qd != null:
		for n in qd.get_files():
			seq_hw = maxi(seq_hw, maxi(name_seq(n), 0))
	gens.sort_custom(func(a, b): return a["seq"] > b["seq"])
	var chosen = null
	var invalid: Array = []
	var future := false
	var mismatch := false
	for g in gens:
		var r := _read(g["name"])
		match r["kind"]:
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
	if locked:
		for g in invalid:
			var q := _quarantine(g["name"])
			notes.append("已隔离 %s → %s" % [g["name"], q] if q != "" else "隔离 %s 失败，原文件未动" % g["name"])
	return {"status": status, "world": chosen["world"], "notes": notes, "readonly": not locked}


func _read(name: String) -> Dictionary:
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
	if not DirAccess.dir_exists_absolute(qdir) and DirAccess.make_dir_absolute(qdir) != OK:
		return ""
	var base := "%s.q-%d" % [name, _now_ms()]
	var k := 0
	var dst := qdir.path_join("%s-%d" % [base, k])
	while FileAccess.file_exists(dst) or DirAccess.dir_exists_absolute(dst):
		k += 1
		dst = qdir.path_join("%s-%d" % [base, k])
	if DirAccess.rename_absolute(_p(name), dst) != OK:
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
		return _cf(0, "只读：未持有写锁")
	if not _lock_is_mine():
		return _cf(0, "写锁已不属于本进程")
	var n := seq_hw + 1
	seq_hw = n
	var cand: Dictionary = w.duplicate(true)
	cand["seq"] = n
	var bytes := Codec.envelope_bytes(cand)
	if bytes.size() > Codec.MAX_BYTES:
		return _cf(n, "存档超过 1 MiB 上限")
	var cand_sha := _sha(bytes)
	var target := _p("world-%d.json" % n)
	var pending := target + ".pending"
	if FileAccess.file_exists(target) or FileAccess.file_exists(pending):
		return _cf(n, "目标或 pending 已存在，不覆盖")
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
	var back := FileAccess.get_file_as_bytes(pending)
	if fault.get("readback", false) and back.size() > 0:
		back[back.size() / 2] = back[back.size() / 2] ^ 1
	if back != bytes or _sha(back) != cand_sha:
		return _cf(n, "读回字节不符")
	var chk := Codec.decode(cat, back)
	if chk["kind"] != "valid" or chk["world"]["seq"] != n:
		return _cf(n, "读回校验失败：" + str(chk["error"]))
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
		if not FileAccess.file_exists(target):
			return _cf(n, "改名失败，目标不存在：未提交（pending 保留）")
		if _sha(FileAccess.get_file_as_bytes(target)) != cand_sha:
			return _cf(n, "改名报错且目标内容不同：未提交")
	# Commit point passed. Best-effort removal of known-good generations older than the newest 3.
	good_seqs[n] = true
	for s in good_seqs.keys():
		if s <= n - KEEP:
			if DirAccess.remove_absolute(_p("world-%d.json" % s)) == OK:
				good_seqs.erase(s)
	return {"ok": true, "seq": n, "world": cand, "error": ""}


func _cf(n: int, msg: String) -> Dictionary:
	return {"ok": false, "seq": n, "world": null, "error": msg}


## Explicit player takeover of a stale lock. Caller must open() again afterwards.
func takeover() -> bool:
	var lock := _p(LOCK_DIR)
	DirAccess.remove_absolute(lock.path_join("owner.json"))
	DirAccess.remove_absolute(lock)
	return not DirAccess.dir_exists_absolute(lock)


func close() -> void:
	if locked and _lock_is_mine():
		DirAccess.remove_absolute(_p(LOCK_DIR).path_join("owner.json"))
		DirAccess.remove_absolute(_p(LOCK_DIR))
	locked = false
