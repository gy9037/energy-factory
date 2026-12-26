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


## Direct browser IndexedDB durable persistence verification for Godot 4.7.2 Web exports.
## Godot 4.7.2 Web templates keep Emscripten FS inside the Engine closure, so window.FS /
## Module.FS are unavailable (available=false). Instead of trusting an invisible FS.syncfs,
## every world-*.json commit and navigation-progress.txt write registers its expected path,
## byteLength, and SHA-256 checksum here. A read-only IndexedDB verifier reads back /userfs
## FILE_DATA and ONLY marks the write verified (allowing the UI to show "已保存") when the
## exact bytes + SHA-256 are confirmed durable in IndexedDB. If FS.syncfs happens to be
## exposed (e.g. via a custom Web shell bridge), we also kick it opportunistically.
static func _web_persist_bootstrap_js() -> String:
	return """(function(){
  var w = typeof window !== 'undefined' ? window : (typeof globalThis !== 'undefined' ? globalThis : {});
  if (w.__efWebPersist && w.__efWebPersist._v === 10) return w.__efWebPersist;
  var st = {
    _v: 10,
    fsAvailable: false,
    fsInFlight: false,
    fsDirty: false,
    idbAvailable: typeof indexedDB !== 'undefined' && !!indexedDB && typeof indexedDB.open === 'function',
    worldTarget: null,
    worldVerifiedSeq: 0,
    navTarget: null,
    navSeq: 0,
    navVerifiedSeq: 0,
    verifying: false,
    timerId: null,
    failed: false,
    lastError: '',
    hooked: false,
    verifyCount: 0,
    timeoutMs: 30000
  };
  function findFs() {
    if (typeof FS !== 'undefined' && FS && typeof FS.syncfs === 'function') return FS;
    if (w.FS && typeof w.FS.syncfs === 'function') return w.FS;
    if (typeof Module !== 'undefined' && Module && Module.FS && typeof Module.FS.syncfs === 'function') return Module.FS;
    if (w.Module && w.Module.FS && typeof w.Module.FS.syncfs === 'function') return w.Module.FS;
    return null;
  }
  function kickFs() {
    var fs = findFs();
    st.fsAvailable = !!fs;
    if (!fs) return false;
    st.fsDirty = true;
    if (st.fsInFlight) return true;
    var pumpFs = function() {
      if (!st.fsDirty) { st.fsInFlight = false; return; }
      st.fsDirty = false;
      st.fsInFlight = true;
      try {
        fs.syncfs(false, function(err) {
          if (err) { st.lastError = 'syncfs:' + String(err); }
          if (st.fsDirty) { pumpFs(); } else { st.fsInFlight = false; kickVerify(0); }
        });
      } catch (e) {
        st.lastError = 'syncfs_throw:' + String(e);
        st.fsInFlight = false;
      }
    };
    pumpFs();
    return true;
  }
  function bytesToHex(buf) {
    var u = buf instanceof Uint8Array ? buf : new Uint8Array(buf);
    var out = '';
    for (var i = 0; i < u.length; i++) {
      var h = u[i].toString(16);
      out += h.length === 1 ? '0' + h : h;
    }
    return out;
  }
  function verifyRecordMatches(rec, target, done) {
    if (!rec || !rec.contents) return done(false, 'missing');
    var u = rec.contents instanceof Uint8Array ? rec.contents : new Uint8Array(rec.contents);
    if (target.byteLength >= 0 && u.byteLength !== target.byteLength) return done(false, 'len_mismatch:' + u.byteLength + '!=' + target.byteLength);
    if (target.sha256 && w.crypto && w.crypto.subtle && typeof w.crypto.subtle.digest === 'function') {
      try {
        w.crypto.subtle.digest('SHA-256', u).then(function(digest) {
          var got = bytesToHex(digest);
          if (got === target.sha256) done(true, '');
          else done(false, 'sha_mismatch');
        }, function(err) {
          done(false, 'digest_err:' + String(err || ''));
        });
        return;
      } catch (e) {
        return done(false, 'digest_throw:' + String(e));
      }
    }
    done(true, '');
  }
  function lookupAndVerify(store, target, done) {
    if (!target || target.verified) return done(true, '');
    var tries = [];
    if (target.path) tries.push(target.path);
    if (target.file && tries.indexOf('/userfs/' + target.file) === -1) tries.push('/userfs/' + target.file);
    var idx = 0;
    function nextExact() {
      if (idx < tries.length) {
        var req = store.get(tries[idx++]);
        req.onsuccess = function() {
          if (req.result && req.result.contents) {
            verifyRecordMatches(req.result, target, function(ok, why) {
              if (ok) done(true, '');
              else nextExact();
            });
          } else {
            nextExact();
          }
        };
        req.onerror = function() { nextExact(); };
        return;
      }
      var suf = target.file ? ('/' + target.file) : '';
      var targetDir = '';
      if (target.path) {
        var sl = target.path.lastIndexOf('/');
        if (sl >= 0) targetDir = target.path.slice(0, sl + 1);
      }
      if (!suf || typeof store.openCursor !== 'function') return done(false, 'not_found');
      var creq = store.openCursor();
      creq.onsuccess = function() {
        var cursor = creq.result;
        if (!cursor) return done(false, 'not_found');
        var k = String(cursor.key || '');
        var sameParent = false;
        if (targetDir) {
          sameParent = (k === target.path) || (k.indexOf(targetDir) === 0 && k.slice(targetDir.length) === target.file);
        } else {
          sameParent = (k === target.file) || (k === ('/userfs/' + target.file));
        }
        if (sameParent) {
          verifyRecordMatches(cursor.value, target, function(ok, why) {
            if (ok) done(true, '');
            else cursor.continue();
          });
        } else {
          cursor.continue();
        }
      };
      creq.onerror = function() { done(false, 'cursor_err'); };
    }
    nextExact();
  }
  function scheduleRetry(delayMs) {
    if (st.timerId !== null) return;
    st.timerId = setTimeout(function() {
      st.timerId = null;
      verifyOnce();
    }, delayMs);
  }
  function verifyOnce() {
    var wt = st.worldTarget;
    var nt = st.navTarget;
    var needW = wt && !wt.verified;
    var needN = nt && !nt.verified;
    if (!needW && !needN) { st.verifying = false; return; }
    if (!st.idbAvailable) {
      st.failed = true;
      st.lastError = 'indexeddb_unavailable';
      st.verifying = false;
      return;
    }
    if (st.verifying) return;
    st.verifying = true;
    st.verifyCount += 1;
    var openReq;
    try {
      openReq = indexedDB.open('/userfs');
    } catch (e) {
      st.verifying = false;
      st.failed = true;
      st.lastError = 'idb_open_throw:' + String(e);
      return;
    }
    openReq.onerror = function() {
      st.verifying = false;
      st.failed = true;
      st.lastError = 'idb_open_err:' + String(openReq.error || '');
      scheduleRetry(500);
    };
    openReq.onsuccess = function() {
      var db = openReq.result;
      if (!db || !db.objectStoreNames || !db.objectStoreNames.contains('FILE_DATA')) {
        try { if (db) db.close(); } catch (_e) {}
        st.verifying = false;
        var elapsed0 = Date.now() - Math.min(needW ? wt.writtenAt : Date.now(), needN ? nt.writtenAt : Date.now());
        if (elapsed0 >= st.timeoutMs) { st.failed = true; st.lastError = 'file_data_missing'; }
        scheduleRetry(250);
        return;
      }
      var tx;
      try {
        tx = db.transaction('FILE_DATA', 'readonly');
      } catch (e) {
        try { db.close(); } catch (_e) {}
        st.verifying = false;
        st.failed = true;
        st.lastError = 'idb_tx_throw:' + String(e);
        scheduleRetry(400);
        return;
      }
      var store = tx.objectStore('FILE_DATA');
      var wDone = !needW, nDone = !needN;
      var wOk = !needW, nOk = !needN;
      var whyW = '', whyN = '';
      function finish() {
        if (!wDone || !nDone) return;
        try { db.close(); } catch (_e) {}
        st.verifying = false;
        if (needW && wOk && st.worldTarget === wt) {
          wt.verified = true;
          if (wt.seq > st.worldVerifiedSeq) st.worldVerifiedSeq = wt.seq;
        }
        if (needN && nOk && st.navTarget === nt) {
          nt.verified = true;
          if (nt.seq > st.navVerifiedSeq) st.navVerifiedSeq = nt.seq;
        }
        var stillW = st.worldTarget && !st.worldTarget.verified;
        var stillN = st.navTarget && !st.navTarget.verified;
        if (!stillW && !stillN) {
          st.failed = false;
          st.lastError = '';
        } else {
          var oldest = Math.min(stillW ? st.worldTarget.writtenAt : Date.now(), stillN ? st.navTarget.writtenAt : Date.now());
          var elapsed = Date.now() - oldest;
          if (elapsed >= st.timeoutMs) {
            st.failed = true;
            st.lastError = 'idb_verify_timeout:' + (whyW || whyN || 'unflushed');
          }
          var delay = elapsed < 500 ? 60 : (elapsed < 2000 ? 120 : 300);
          scheduleRetry(delay);
        }
      }
      if (needW) {
        lookupAndVerify(store, wt, function(ok, why) { wOk = ok; whyW = why; wDone = true; finish(); });
      }
      if (needN) {
        lookupAndVerify(store, nt, function(ok, why) { nOk = ok; whyN = why; nDone = true; finish(); });
      }
    };
  }
  function kickVerify(delayMs) {
    if (delayMs > 0) scheduleRetry(delayMs);
    else verifyOnce();
  }
  st.markWorld = function(seq, path, file, byteLength, sha256) {
    st.worldTarget = { seq: seq, path: path, file: file, byteLength: byteLength, sha256: sha256, writtenAt: Date.now(), verified: false };
    st.failed = false;
    kickFs();
    kickVerify(0);
    return true;
  };
  st.markNav = function(path, file, byteLength, sha256) {
    st.navSeq += 1;
    st.navTarget = { seq: st.navSeq, path: path, file: file, byteLength: byteLength, sha256: sha256, writtenAt: Date.now(), verified: false };
    st.failed = false;
    kickFs();
    kickVerify(0);
    return true;
  };
  st.kick = function() {
    kickFs();
    kickVerify(0);
    return true;
  };
  st.retry = function() {
    var now = Date.now();
    st.failed = false;
    st.lastError = '';
    if (st.worldTarget && !st.worldTarget.verified) st.worldTarget.writtenAt = now;
    if (st.navTarget && !st.navTarget.verified) st.navTarget.writtenAt = now;
    if (st.timerId !== null) {
      clearTimeout(st.timerId);
      st.timerId = null;
    }
    kickFs();
    kickVerify(0);
    return true;
  };
  st.isSyncing = function() {
    if (st.fsInFlight || st.fsDirty) return true;
    if (st.worldTarget && !st.worldTarget.verified) return true;
    if (st.navTarget && !st.navTarget.verified) return true;
    return false;
  };
  if (!st.hooked && typeof w.addEventListener === 'function') {
    st.hooked = true;
    w.addEventListener('pagehide', function() { st.kick(); });
    w.addEventListener('visibilitychange', function() { st.kick(); });
  }
  w.__efWebPersist = st;
  return st;
})()"""


static func _web_eval(call_expr: String):
	return JavaScriptBridge.eval("var _efp = " + _web_persist_bootstrap_js() + "; " + call_expr, true)


## Records a committed world-<seq>.json generation for durable IndexedDB readback verification on Web.
static func mark_web_world_written(seq: int, target_path: String, file_name: String, byte_length: int, sha256_hex: String) -> bool:
	if not _is_web():
		return false
	var js := "_efp.markWorld(%d, %s, %s, %d, %s)" % [seq, JSON.stringify(target_path), JSON.stringify(file_name), byte_length, JSON.stringify(sha256_hex)]
	return bool(_web_eval(js))


## Records a written navigation-progress.txt payload for durable IndexedDB readback verification on Web.
static func mark_web_nav_written(target_path: String, file_name: String, byte_length: int, sha256_hex: String) -> bool:
	if not _is_web():
		return false
	var js := "_efp.markNav(%s, %s, %d, %s)" % [JSON.stringify(target_path), JSON.stringify(file_name), byte_length, JSON.stringify(sha256_hex)]
	return bool(_web_eval(js))


## Opportunistic FS.syncfs kick + IndexedDB verification re-check. No-op on desktop/native platforms.
static func sync_web_fs() -> bool:
	if not _is_web():
		return false
	return bool(_web_eval("_efp.kick()"))


## Retries a failed or timed-out IndexedDB readback verification without re-writing or re-simulating.
static func retry_web_fs() -> bool:
	if not _is_web():
		return false
	return bool(_web_eval("_efp.retry()"))


## Returns true on Web while ANY world-*.json or navigation-progress.txt write has NOT yet been
## confirmed durable in browser IndexedDB (or FS.syncfs is still queued/in-flight).
static func web_fs_syncing() -> bool:
	if not _is_web():
		return false
	return bool(_web_eval("_efp.isSyncing()"))


## Returns true on Web when IndexedDB verification or FS.syncfs errored or timed out.
static func web_fs_sync_failed() -> bool:
	if not _is_web():
		return false
	return bool(_web_eval("!!_efp.failed"))


## Returns the last Web persistence error message, or empty string.
static func web_fs_last_error() -> String:
	if not _is_web():
		return ""
	return str(_web_eval("_efp.lastError || ''"))


## Returns the highest world generation confirmed durable in browser IndexedDB (-1 on native desktop).
static func web_fs_verified_seq() -> int:
	if not _is_web():
		return -1
	return int(_web_eval("_efp.worldVerifiedSeq || 0"))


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
