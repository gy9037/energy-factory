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


## Serialized, coalescing Web IDBFS flush (Emscripten FS.syncfs(false) is non-reentrant).
## Tracks inFlight / dirty / failed / lastError so the UI never claims "已保存" before a real
## IndexedDB flush succeeds (or while an error occurred). Also installs a one-time pagehide flush.
static func sync_web_fs() -> bool:
	if not _is_web():
		return false
	var js := "(function(){var w=typeof window!=='undefined'?window:(typeof globalThis!=='undefined'?globalThis:{});var fs=(typeof FS!=='undefined'&&FS&&typeof FS.syncfs==='function')?FS:((w.FS&&typeof w.FS.syncfs==='function')?w.FS:((typeof Module!=='undefined'&&Module&&Module.FS&&typeof Module.FS.syncfs==='function')?Module.FS:((w.Module&&w.Module.FS&&typeof w.Module.FS.syncfs==='function')?w.Module.FS:null)));var st=w.__efWebFsSync||(w.__efWebFsSync={inFlight:false,dirty:false,seq:0,failed:false,lastError:'',available:false,hooked:false});if(!fs){st.available=false;return false;}st.available=true;st.dirty=true;var pump=function(){if(!st.dirty){st.inFlight=false;return;}st.dirty=false;st.inFlight=true;try{fs.syncfs(false,function(err){if(err){st.failed=true;st.lastError=String(err);st.inFlight=false;}else{st.failed=false;st.lastError='';st.seq+=1;if(st.dirty){pump();}else{st.inFlight=false;}}});}catch(e){st.failed=true;st.lastError=String(e);st.inFlight=false;}};if(!st.hooked&&typeof w.addEventListener==='function'){st.hooked=true;w.addEventListener('pagehide',function(){if(st.dirty&&!st.inFlight){pump();}});}if(st.inFlight)return true;pump();return true;})()"
	return bool(JavaScriptBridge.eval(js, true))


## Returns true on Web while an IDBFS persistence flush is still queued or in flight.
static func web_fs_syncing() -> bool:
	if not _is_web():
		return false
	var js := "(function(){var w=typeof window!=='undefined'?window:(typeof globalThis!=='undefined'?globalThis:{});var st=w.__efWebFsSync;return !!(st&&(st.inFlight||st.dirty));})()"
	return bool(JavaScriptBridge.eval(js, true))


## Returns true on Web when the last IDBFS persistence flush returned an error or threw.
static func web_fs_sync_failed() -> bool:
	if not _is_web():
		return false
	var js := "(function(){var w=typeof window!=='undefined'?window:(typeof globalThis!=='undefined'?globalThis:{});var st=w.__efWebFsSync;return !!(st&&st.failed);})()"
	return bool(JavaScriptBridge.eval(js, true))


## Returns the last Web IDBFS flush error message, or empty string.
static func web_fs_last_error() -> String:
	if not _is_web():
		return ""
	var js := "(function(){var w=typeof window!=='undefined'?window:(typeof globalThis!=='undefined'?globalThis:{});var st=w.__efWebFsSync;return (st&&st.lastError)?String(st.lastError):'';})()"
	return str(JavaScriptBridge.eval(js, true))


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
## Whitelist of game-owned top-level entries inside <root> that a full save reset may remove.
## Strictly validates BOTH exact game-generated name format AND entry type (file vs directory).
## writer.lock is NEVER included here (it must stay held by the resetting writer throughout).
static func _is_digits(s: String) -> bool:
	if s.is_empty():
		return false
	for ch in s:
		if ch < "0" or ch > "9":
			return false
	return true


static func _is_world_save_filename(name: String) -> bool:
	if not name.begins_with("world-"):
		return false
	var stem := ""
	if name.ends_with(".json"):
		stem = name.substr(6, name.length() - 11)
	elif name.ends_with(".json.pending"):
		stem = name.substr(6, name.length() - 19)
	else:
		return false
	return _is_digits(stem) and not stem.begins_with("0")


static func _is_game_backup_dirname(name: String) -> bool:
	if not name.begins_with("backup-"):
		return false
	var parts := name.substr(7).split("-", true)
	if parts.size() != 2 and parts.size() != 3:
		return false
	if parts[0].length() != 8 or not _is_digits(parts[0]):
		return false
	if parts[1].length() != 6 or not _is_digits(parts[1]):
		return false
	if parts.size() == 3 and (not _is_digits(parts[2]) or parts[2].begins_with("0")):
		return false
	return true


static func _is_reset_staging_dirname(name: String) -> bool:
	if not name.begins_with(".reset-staging-"):
		return false
	var parts := name.substr(15).split("-", true)
	if parts.size() != 2 and parts.size() != 3:
		return false
	if parts[0].length() < 8:
		return false
	for ch in parts[0]:
		if not ((ch >= "0" and ch <= "9") or (ch >= "a" and ch <= "f")):
			return false
	if not _is_digits(parts[1]):
		return false
	if parts.size() == 3 and not _is_digits(parts[2]):
		return false
	return true


static func is_game_reset_entry(name: String, is_dir: bool) -> bool:
	if name == "writer.lock" or name == "" or name == "." or name == "..":
		return false
	if is_dir:
		return name in ["quarantine", "blueprints"] or _is_game_backup_dirname(name) or _is_reset_staging_dirname(name)
	return name in ["navigation-progress.txt", "navigation-progress.txt.pending"] or _is_world_save_filename(name)


## Phase 1 of atomic save reset: move only whitelisted game-owned entries into <root>/<stage_name>/
## while continuously verifying lock ownership via check_lock. Never touches writer.lock or non-game
## files/directories (including lookalike names like world-notes.json or backup-personal/).
## If lock ownership is lost mid-staging, IMMEDIATELY aborts WITHOUT rolling back so we never
## overwrite or delete data written by the new lock holder.
static func stage_reset_entries(root: String, stage_name: String, check_lock: Callable = Callable(), fault_hook: Callable = Callable()) -> Dictionary:
	if root.is_empty():
		return {"ok": false, "lock_lost": false, "stage_name": "", "moved": [], "error": "存档目录路径为空"}
	if not _is_reset_staging_dirname(stage_name):
		return {"ok": false, "lock_lost": false, "stage_name": "", "moved": [], "error": "暂存目录名无效"}
	if check_lock.is_valid() and not check_lock.call():
		return {"ok": false, "lock_lost": true, "stage_name": "", "moved": [], "error": "写锁已不属于当前窗口，已中止重置"}
	if not DirAccess.dir_exists_absolute(root):
		var mk := DirAccess.make_dir_recursive_absolute(root)
		if mk != OK:
			return {"ok": false, "lock_lost": false, "stage_name": "", "moved": [], "error": "无法创建存档目录（错误 %d）" % mk}
		return {"ok": true, "lock_lost": false, "stage_name": "", "moved": [], "error": ""}
	var da := DirAccess.open(root)
	if da == null:
		return {"ok": false, "lock_lost": false, "stage_name": "", "moved": [], "error": "无法打开存档目录"}
	da.include_hidden = true
	var targets: Array = []
	for name in Array(da.get_files()):
		if is_game_reset_entry(name, false):
			targets.append(name)
	for name in Array(da.get_directories()):
		if name == stage_name:
			continue
		if is_game_reset_entry(name, true):
			targets.append(name)
	targets.sort()
	if not _is_web():
		for name in targets:
			if da.is_link(root.path_join(name)):
				return {"ok": false, "lock_lost": false, "stage_name": "", "moved": [], "error": "存档目录内发现链接（%s），拒绝移动或删除" % name}
	if targets.is_empty():
		return {"ok": true, "lock_lost": false, "stage_name": "", "moved": [], "error": ""}
	if check_lock.is_valid() and not check_lock.call():
		return {"ok": false, "lock_lost": true, "stage_name": "", "moved": [], "error": "写锁已不属于当前窗口，已中止重置"}
	var stage_dir := root.path_join(stage_name)
	if DirAccess.make_dir_absolute(stage_dir) != OK:
		return {"ok": false, "lock_lost": false, "stage_name": "", "moved": [], "error": "无法创建重置暂存目录"}
	var moved: Array = []
	for name in targets:
		if check_lock.is_valid() and not check_lock.call():
			return {"ok": false, "lock_lost": true, "stage_name": stage_name, "moved": moved, "error": "写锁已被其他窗口接管，已立即中止重置与回滚（已暂存数据保留在 %s）" % stage_name}
		if fault_hook.is_valid() and fault_hook.call(name):
			var rb := rollback_reset_stage(root, stage_name, moved, check_lock)
			if rb.get("lock_lost", false):
				return {"ok": false, "lock_lost": true, "stage_name": stage_name, "moved": moved, "error": "写锁已被其他窗口接管，已立即中止回滚（已暂存数据保留在 %s）" % stage_name}
			return {"ok": false, "lock_lost": false, "stage_name": "", "moved": [], "error": "暂存旧存档条目 %s 失败（故障注入），已回滚保留原存档" % name}
		var err := DirAccess.rename_absolute(root.path_join(name), stage_dir.path_join(name))
		if err != OK:
			var rb2 := rollback_reset_stage(root, stage_name, moved, check_lock)
			if rb2.get("lock_lost", false):
				return {"ok": false, "lock_lost": true, "stage_name": stage_name, "moved": moved, "error": "写锁已被其他窗口接管，已立即中止回滚（已暂存数据保留在 %s）" % stage_name}
			return {"ok": false, "lock_lost": false, "stage_name": "", "moved": [], "error": "无法暂存旧存档条目 %s（错误 %d），已回滚保留原存档" % [name, err]}
		moved.append(name)
	return {"ok": true, "lock_lost": false, "stage_name": stage_name, "moved": moved, "error": ""}


## Rollback helper: before EVERY rename or directory removal, re-verify lock ownership via check_lock.
## If lock ownership is lost at any point, immediately abort so the new lock holder's files are untouched.
static func rollback_reset_stage(root: String, stage_name: String, moved: Array, check_lock: Callable = Callable()) -> Dictionary:
	if stage_name.is_empty():
		return {"ok": true, "lock_lost": false, "failed": []}
	var stage_dir := root.path_join(stage_name)
	var failed: Array = []
	for i in range(moved.size() - 1, -1, -1):
		if check_lock.is_valid() and not check_lock.call():
			return {"ok": false, "lock_lost": true, "failed": moved.slice(0, i + 1)}
		var name: String = moved[i]
		var src := stage_dir.path_join(name)
		var dst := root.path_join(name)
		if not FileAccess.file_exists(src) and not DirAccess.dir_exists_absolute(src):
			continue
		if DirAccess.rename_absolute(src, dst) != OK:
			failed.append(name)
	if failed.is_empty() and DirAccess.dir_exists_absolute(stage_dir):
		if check_lock.is_valid() and not check_lock.call():
			return {"ok": false, "lock_lost": true, "failed": []}
		DirAccess.remove_absolute(stage_dir)
	return {"ok": failed.is_empty(), "lock_lost": false, "failed": failed}


## Phase 2 cleanup (called ONLY after fresh world-1.json is durably committed): recursively remove
## <root>/<stage_name> (including hidden dotfiles/subdirs) and verify no residue remains on disk.
static func purge_reset_stage(root: String, stage_name: String, check_lock: Callable = Callable(), purge_fault_hook: Callable = Callable()) -> Dictionary:
	if stage_name.is_empty():
		return {"ok": true, "error": ""}
	if not _is_reset_staging_dirname(stage_name):
		return {"ok": false, "error": "非法暂存目录名"}
	if check_lock.is_valid() and not check_lock.call():
		return {"ok": false, "error": "写锁已被其他窗口接管，已中止清理暂存目录"}
	var stage_dir := root.path_join(stage_name)
	if not DirAccess.dir_exists_absolute(stage_dir):
		return {"ok": true, "error": ""}
	var err := _clear_dir_contents(stage_dir, check_lock, purge_fault_hook)
	if err != "":
		return {"ok": false, "error": err}
	if check_lock.is_valid() and not check_lock.call():
		return {"ok": false, "error": "写锁已被其他窗口接管，已中止删除暂存目录"}
	var ed := DirAccess.remove_absolute(stage_dir)
	if ed != OK or DirAccess.dir_exists_absolute(stage_dir):
		return {"ok": false, "error": "无法删除暂存目录 %s（错误 %d，仍有残留）" % [stage_name, ed]}
	return {"ok": true, "error": ""}


static func _clear_dir_contents(dir_path: String, check_lock: Callable = Callable(), purge_fault_hook: Callable = Callable()) -> String:
	if check_lock.is_valid() and not check_lock.call():
		return "写锁已被其他窗口接管，已中止清理"
	var da := DirAccess.open(dir_path)
	if da == null:
		return "无法打开存档目录：" + dir_path.get_file()
	da.include_hidden = true
	for f in da.get_files():
		if check_lock.is_valid() and not check_lock.call():
			return "写锁已被其他窗口接管，已中止清理"
		if purge_fault_hook.is_valid() and purge_fault_hook.call(dir_path.path_join(f)):
			return "删除旧文件 %s 失败（故障注入）" % f
		var fp := dir_path.path_join(f)
		var e := DirAccess.remove_absolute(fp)
		if e != OK:
			return "无法删除存档文件 %s（错误 %d）" % [f, e]
	for sub in da.get_directories():
		if check_lock.is_valid() and not check_lock.call():
			return "写锁已被其他窗口接管，已中止清理"
		var sp := dir_path.path_join(sub)
		if purge_fault_hook.is_valid() and purge_fault_hook.call(sp):
			return "删除子目录 %s 失败（故障注入）" % sub
		if not _is_web() and da.is_link(sp):
			var el := DirAccess.remove_absolute(sp)
			if el != OK:
				return "无法移除链接 %s（错误 %d）" % [sub, el]
			continue
		var sub_err := _clear_dir_contents(sp, check_lock, purge_fault_hook)
		if sub_err != "":
			return sub_err
		if check_lock.is_valid() and not check_lock.call():
			return "写锁已被其他窗口接管，已中止清理"
		var ed := DirAccess.remove_absolute(sp)
		if ed != OK or DirAccess.dir_exists_absolute(sp):
			return "无法删除子目录 %s（错误 %d）" % [sub, ed]
	return ""
