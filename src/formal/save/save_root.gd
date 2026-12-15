extends RefCounted
## The single save-root resolver (FT-02 §11, K-18). Every game file path is derived from the
## root returned here. This is the only file in src/formal/ that may name the user:// scheme
## or the legacy demo directory (grep gate, see tests/formal/ft03_gates.py).

const VERIFY_FLAG := "--verification-dir="
const LEGACY_DIR := "EnergyFactoryP4"
const MAX_LINK_HOPS := 40


## args: user args (after "++"). Returns {ok, root, mode, error}.
static func resolve(args: PackedStringArray) -> Dictionary:
	var given: Array = []
	for a in args:
		if a.begins_with(VERIFY_FLAG):
			given.append(a.substr(VERIFY_FLAG.length()))
	if given.size() > 1:
		return _fail("--verification-dir 给了多次")
	var user_root := ProjectSettings.globalize_path("user://").simplify_path()
	if _is_web() and not DirAccess.dir_exists_absolute(user_root):
		DirAccess.make_dir_recursive_absolute(user_root)
	if given.is_empty():
		return {"ok": true, "root": user_root, "mode": "user", "error": ""}
	var raw: String = given[0]
	if raw.is_empty() or not raw.is_absolute_path() or raw.begins_with("res://") or raw.begins_with("user://"):
		return _fail("验证目录必须是绝对路径：" + raw)
	var why := _reject_reason(raw, user_root)
	if why != "":
		return _fail(why)
	if not DirAccess.dir_exists_absolute(raw):
		var e := DirAccess.make_dir_recursive_absolute(raw)
		if e != OK:
			return _fail("无法创建验证目录（错误 %d）：%s" % [e, raw])
	# Re-check on the now-existing path (links may resolve differently once it exists).
	why = _reject_reason(raw, user_root)
	if why != "":
		return _fail(why)
	var c := canonical(raw)
	return {"ok": true, "root": c["path"], "mode": "verification", "error": ""}


static func _fail(msg: String) -> Dictionary:
	return {"ok": false, "root": "", "mode": "", "error": msg}


static func _reject_reason(raw: String, user_root: String) -> String:
	if raw.contains(LEGACY_DIR):
		return "验证目录不得包含旧 demo 目录名"
	var c := canonical(raw)
	if not c["ok"]:
		return "验证目录无法规范化（链接过多或无法读取）：" + raw
	var cp: String = c["path"]
	if cp.contains(LEGACY_DIR):
		return "验证目录的实际路径指向旧 demo 目录"
	var u := canonical(user_root)
	var legacy := canonical(user_root.get_base_dir().path_join(LEGACY_DIR))
	for other in [u, legacy]:
		if not other["ok"]:
			return "无法规范化默认目录，拒绝验证运行"
		var op: String = other["path"]
		if _same_or_inside(cp, op) or _same_or_inside(op, cp):
			return "验证目录与默认用户目录重叠：" + cp
	return ""


static func _is_windows() -> bool:
	return OS.get_name() == "Windows"


static func _is_web() -> bool:
	return OS.has_feature("web")


## true if a == b or a is a descendant of b (component-wise).
static func _same_or_inside(a: String, b: String) -> bool:
	var x := a
	var y := b
	if _is_windows():
		x = x.to_lower()
		y = y.to_lower()
	x = x.trim_suffix("/")
	y = y.trim_suffix("/")
	if y == "":
		return true
	return x == y or x.begins_with(y + "/")


## Canonical real path. Unix: walk from root, follow each link one level at a time (<= 40 hops),
## empty read_link => reject. Windows: read_link returns the final path for an existing dir
## (source reading only; not run on Windows yet).
static func canonical(p: String) -> Dictionary:
	if _is_windows():
		var w := p.replace("\\", "/")
		if not DirAccess.dir_exists_absolute(w):
			return {"ok": true, "path": w.simplify_path()}
		var dw := DirAccess.open(w)
		if dw == null:
			return {"ok": false, "path": ""}
		return {"ok": true, "path": dw.read_link(w).replace("\\", "/").simplify_path()}
	var d := DirAccess.open("/")
	if d == null:
		return {"ok": false, "path": ""}
	var todo: Array = Array(p.split("/", false))
	var cur := "/"
	var hops := 0
	while not todo.is_empty():
		var seg: String = todo.pop_front()
		if seg == "" or seg == ".":
			continue
		if seg == "..":
			cur = cur.get_base_dir() if cur != "/" else "/"
			continue
		var cand := cur.path_join(seg)
		if d.is_link(cand):
			hops += 1
			if hops > MAX_LINK_HOPS:
				return {"ok": false, "path": ""}
			var tgt := d.read_link(cand)
			if tgt == "":
				return {"ok": false, "path": ""}
			var rest: Array = Array(tgt.split("/", false))
			if tgt.begins_with("/"):
				cur = "/"
			rest.append_array(todo)
			todo = rest
			continue
		cur = cand
	return {"ok": true, "path": cur}


## FIRST-RUN-HOTFIX: the backup directory name of an archived save root:
## <root>-backup-<YYYYMMDD-HHMMSS>, with -1, -2 … on a name collision, never overwriting anything.
## On Web (/userfs is the IDBFS mount point), backups live inside <root>/backup-<YYYYMMDD-HHMMSS>.
static func backup_path_for(root: String) -> String:
	var t := Time.get_datetime_dict_from_system()
	var stamp := "%04d%02d%02d-%02d%02d%02d" % [t["year"], t["month"], t["day"], t["hour"], t["minute"], t["second"]]
	var prefix := root.path_join("backup-") if _is_web() else (root + "-backup-")
	var dst: String = prefix + stamp
	var k := 0
	while DirAccess.dir_exists_absolute(dst) or FileAccess.file_exists(dst):
		k += 1
		dst = prefix + stamp + "-" + str(k)
	return dst


## FIRST-RUN-HOTFIX: archive an incompatible save root for a new run: rename <root> to its backup
## name (every old file is moved as-is, nothing deleted), then recreate an empty <root>. The caller
## releases the writer lock before calling this, so the backup carries no stale lock. Returns
## {ok, backup, error}; on any failure the rename is rolled back and the old save stays in place.
static func archive_for_new_run(root: String) -> Dictionary:
	var dst := backup_path_for(root)
	if _is_web():
		return _archive_web_contents(root, dst)
	if DirAccess.rename_absolute(root, dst) != OK:
		return {"ok": false, "backup": dst, "error": "无法把存档目录改名为备份目录"}
	if DirAccess.make_dir_recursive_absolute(root) != OK:
		var back := DirAccess.rename_absolute(dst, root)
		return {"ok": false, "backup": dst,
			"error": "无法创建新存档目录" + ("" if back == OK else "，且旧档放回失败（旧档在 %s，未删除）" % dst)}
	return {"ok": true, "backup": dst, "error": ""}


## Web IDBFS mount (/userfs) cannot be renamed itself; move active save entries into <root>/backup-*.
static func _archive_web_contents(root: String, dst: String) -> Dictionary:
	var da := DirAccess.open(root)
	if da == null:
		return {"ok": false, "backup": dst, "error": "无法打开存档目录"}
	if DirAccess.make_dir_recursive_absolute(dst) != OK:
		return {"ok": false, "backup": dst, "error": "无法创建备份目录"}
	var moved: Array = []
	for name in Array(da.get_files()) + Array(da.get_directories()):
		if name.begins_with("backup-"):
			continue
		var src_path := root.path_join(name)
		var dst_path := dst.path_join(name)
		if DirAccess.rename_absolute(src_path, dst_path) != OK:
			for m in moved:
				DirAccess.rename_absolute(dst.path_join(m), root.path_join(m))
			DirAccess.remove_absolute(dst)
			return {"ok": false, "backup": dst, "error": "无法把存档目录改名为备份目录"}
		moved.append(name)
	return {"ok": true, "backup": dst, "error": ""}
## Thoroughly clear all save files and subdirectories inside <root> without deleting <root> itself
## (safe on both desktop filesystems and Web IDBFS /userfs mount). Caller must release writer.lock first.
static func reset_save_dir(root: String) -> Dictionary:
	if root.is_empty():
		return {"ok": false, "error": "存档目录路径为空"}
	if not DirAccess.dir_exists_absolute(root):
		var mk := DirAccess.make_dir_recursive_absolute(root)
		if mk != OK:
			return {"ok": false, "error": "无法创建存档目录（错误 %d）" % mk}
		return {"ok": true, "error": ""}
	var err := _clear_dir_contents(root)
	if err != "":
		return {"ok": false, "error": err}
	return {"ok": true, "error": ""}


static func _clear_dir_contents(dir_path: String) -> String:
	var da := DirAccess.open(dir_path)
	if da == null:
		return "无法打开存档目录：" + dir_path.get_file()
	for f in da.get_files():
		var fp := dir_path.path_join(f)
		var e := DirAccess.remove_absolute(fp)
		if e != OK:
			return "无法删除存档文件 %s（错误 %d）" % [f, e]
	for sub in da.get_directories():
		var sp := dir_path.path_join(sub)
		if not _is_web() and da.is_link(sp):
			var el := DirAccess.remove_absolute(sp)
			if el != OK:
				return "无法移除链接 %s（错误 %d）" % [sub, el]
			continue
		var sub_err := _clear_dir_contents(sp)
		if sub_err != "":
			return sub_err
		var ed := DirAccess.remove_absolute(sp)
		if ed != OK:
			return "无法删除子目录 %s（错误 %d）" % [sub, ed]
	return ""
