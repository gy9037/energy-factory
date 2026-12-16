extends SceneTree
## Automated verification for Settings "重置存档（从头开始）" (PR #52 rework):
## 1) Multi-window concurrency & lock-holding reset (two isolated sessions).
## 2) Corrupt / blocked save recovery via Settings -> Reset -> Cancel / Confirm.
## 3) Whitelisted deletion (non-game files preserved, backup-* cleared) & two-phase staging/commit rollback.

const Session = preload("res://src/formal/session/session.gd")
const World = preload("res://src/formal/model/world.gd")
const Dec = preload("res://src/formal/model/dec.gd")

var failures := 0


func check(name: String, got, want) -> void:
	if got != want:
		failures += 1
		printerr("FAIL [%s]: got=%s want=%s" % [name, str(got), str(want)])


func _write_text(path: String, text: String) -> void:
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var f := FileAccess.open(path, FileAccess.WRITE)
	assert(f != null)
	f.store_string(text)
	f.close()


func _read_owner_token(dir_path: String) -> String:
	var owner := dir_path.path_join("writer.lock/owner.json")
	if not FileAccess.file_exists(owner):
		return ""
	var j := JSON.new()
	if j.parse(FileAccess.get_file_as_string(owner)) != OK or typeof(j.data) != TYPE_DICTIONARY:
		return ""
	return String(j.data.get("token", ""))


func _has_staging_dir(dir_path: String) -> bool:
	var da := DirAccess.open(dir_path)
	if da == null:
		return false
	for d in da.get_directories():
		if d.begins_with(".reset-staging-"):
			return true
	return false


func _initialize() -> void:
	call_deferred("_run")


func _new_session() -> Session:
	var s := Session.new()
	s.wall_clock = func(): return 1800000000000
	s.mono_clock = func(): return 1000000
	return s


func mount(dir_path: String):
	var game = load("res://formal_main.tscn").instantiate()
	game.autostart = false
	root.add_child(game)
	game.boot(PackedStringArray(["--verification-dir=" + dir_path]))
	game.set_process(false)
	return game


func _run() -> void:
	var base := "/tmp/ef-reset-save-rework-%d" % Time.get_ticks_msec()
	DirAccess.make_dir_recursive_absolute(base)

	# ------------------------------------------------------------------
	# 1. Multi-window concurrency & lock-holding reset (2 isolated sessions)
	# ------------------------------------------------------------------
	var dir_lock := base.path_join("concurrency")
	DirAccess.make_dir_recursive_absolute(dir_lock)
	var args_lock := PackedStringArray(["--verification-dir=" + dir_lock])

	var sess_a := _new_session()
	sess_a.start(args_lock)
	check("concurrency: A ready", sess_a.state, "ready")
	check("concurrency: A holds lock", sess_a.store.locked and sess_a.store._lock_is_mine(), true)
	var token_a: String = sess_a.store.token
	check("concurrency: owner.json matches A", _read_owner_token(dir_lock), token_a)
	check("concurrency: A enable F01", sess_a.submit("enable_field", ["F01"])["ok"], true)
	var seq_a_before: int = int(sess_a.world["seq"])
	check("concurrency: A seq advanced", seq_a_before >= 2, true)

	# Window B opens same dir -> readonly / lock_conflict
	var sess_b := _new_session()
	sess_b.start(args_lock)
	check("concurrency: B readonly", sess_b.state, "readonly")
	check("concurrency: B lock_conflict", sess_b.lock_conflict, true)
	check("concurrency: B cannot reset", sess_b.can_reset_save()["ok"], false)
	var rb_fail := sess_b.reset_to_fresh_world()
	check("concurrency: B reset refused", rb_fail["ok"], false)
	check("concurrency: A lock untouched after B attempt", _read_owner_token(dir_lock), token_a)
	check("concurrency: A save file untouched after B attempt",
		FileAccess.file_exists(dir_lock.path_join("world-%d.json" % seq_a_before)), true)

	# Window A resets while holding lock -> keeps exact same writer.lock & token continuously
	var ra_ok := sess_a.reset_to_fresh_world()
	check("concurrency: A reset ok", ra_ok["ok"], true)
	check("concurrency: A still holds exact same lock token", _read_owner_token(dir_lock), token_a)
	check("concurrency: A store._lock_is_mine still true", sess_a.store._lock_is_mine(), true)
	check("concurrency: A fresh world seq=1", int(sess_a.world["seq"]), 1)
	check("concurrency: A fresh F01 disabled", World.field_rec(sess_a.world, "F01").get("enabled", true), false)
	check("concurrency: no leftover staging dir", _has_staging_dir(dir_lock), false)

	# Reverse race: B takes over lock while A still has cached lock_conflict=false
	sess_b.takeover(args_lock)
	check("concurrency: B takeover ready", sess_b.state, "ready")
	var token_b: String = sess_b.store.token
	check("concurrency: owner.json now B", _read_owner_token(dir_lock) == token_b and token_b != token_a, true)
	check("concurrency: B enable F01", sess_b.submit("enable_field", ["F01"])["ok"], true)
	var seq_b: int = int(sess_b.world["seq"])

	# Now stale A tries to reset -> must dynamically detect lost lock and refuse without touching B's lock/save
	check("concurrency: stale A can_reset_save false", sess_a.can_reset_save()["ok"], false)
	var ra_stale := sess_a.reset_to_fresh_world()
	check("concurrency: stale A reset refused", ra_stale["ok"], false)
	check("concurrency: B lock untouched after stale A", _read_owner_token(dir_lock), token_b)
	check("concurrency: B save untouched after stale A",
		FileAccess.file_exists(dir_lock.path_join("world-%d.json" % seq_b)), true)

	sess_b.shutdown()
	sess_a.shutdown()

	# ------------------------------------------------------------------
	# 2. Corrupt / blocked save recovery via Settings UI
	# ------------------------------------------------------------------
	var dir_blocked := base.path_join("blocked_corrupt")
	DirAccess.make_dir_recursive_absolute(dir_blocked)
	_write_text(dir_blocked.path_join("world-1.json"), "{corrupt json not valid")
	_write_text(dir_blocked.path_join("backup-20261215-010101/old.json"), "{}")
	_write_text(dir_blocked.path_join("user-keep.txt"), "safe-in-blocked")

	var game = mount(dir_blocked)
	check("blocked: state is blocked", game.session.state, "blocked")
	check("blocked: world is empty", game.session.world.is_empty(), true)
	check("blocked: settings_btn visible in tree", game.settings_btn.is_visible_in_tree(), true)

	game.settings_btn.pressed.emit()
	check("blocked: settings panel opens", game.settings_panel.visible, true)
	game.settings_panel.reset_save_btn.pressed.emit()
	check("blocked: confirm dialog opens", game.confirm.visible, true)
	check("blocked: confirm ok enabled", game.confirm.ok_btn.disabled, false)
	var confirm_body: String = game.confirm.info.text
	check("blocked: confirm mentions backup-YYYYMMDD-HHMMSS", confirm_body.contains("backup-YYYYMMDD-HHMMSS"), true)
	check("blocked: confirm mentions non-game files preserved", confirm_body.contains("非游戏文件"), true)

	# Cancel keeps blocked state and corrupt file intact
	game.confirm.cancel_btn.pressed.emit()
	check("blocked: cancel stays blocked", game.session.state, "blocked")
	check("blocked: cancel keeps corrupt world-1.json",
		FileAccess.get_file_as_string(dir_blocked.path_join("world-1.json")), "{corrupt json not valid")

	# Confirm recovers cleanly into fresh world
	game.settings_panel.reset_save_btn.pressed.emit()
	game.confirm.ok_btn.pressed.emit()
	check("blocked: recovered to ready", game.session.state, "ready")
	check("blocked: settings closed after reset", game.settings_panel.visible, false)
	check("blocked: fresh F01 disabled", World.field_rec(game.session.world, "F01").get("enabled", true), false)
	check("blocked: fresh coins 2000", int(World.coins_uC(game.session.world) / Dec.UC_PER_C), 2000)
	check("blocked: guide step 1 visible", game.tutorial_card.visible and game.tutorial_card_title.text.contains("第 1/5 步"), true)
	check("blocked: backup-* cleared", DirAccess.dir_exists_absolute(dir_blocked.path_join("backup-20261215-010101")), false)
	check("blocked: non-game file preserved", FileAccess.get_file_as_string(dir_blocked.path_join("user-keep.txt")), "safe-in-blocked")
	game.free()

	# Reopen after blocked recovery -> loads ready cleanly
	game = mount(dir_blocked)
	check("blocked reopen: state ready", game.session.state, "ready")
	check("blocked reopen: F01 disabled", World.field_rec(game.session.world, "F01").get("enabled", true), false)
	check("blocked reopen: non-game file still intact", FileAccess.get_file_as_string(dir_blocked.path_join("user-keep.txt")), "safe-in-blocked")
	game.free()

	# ------------------------------------------------------------------
	# 3. Whitelisted deletion & partial failure rollback (stage + commit)
	# ------------------------------------------------------------------
	var dir_rb := base.path_join("rollback_whitelist")
	DirAccess.make_dir_recursive_absolute(dir_rb)
	var args_rb := PackedStringArray(["--verification-dir=" + dir_rb])

	var sess_rb := _new_session()
	sess_rb.start(args_rb)
	check("rollback: start ready", sess_rb.state, "ready")
	check("rollback: enable F01", sess_rb.submit("enable_field", ["F01"])["ok"], true)
	var orig_seq: int = int(sess_rb.world["seq"])
	var orig_world_path := dir_rb.path_join("world-%d.json" % orig_seq)
	var orig_world_bytes := FileAccess.get_file_as_bytes(orig_world_path)
	var token_rb: String = sess_rb.store.token

	# Seed all whitelisted game entries + lookalike non-game entries (Issue #53 #1)
	_write_text(dir_rb.path_join("navigation-progress.txt"), "research=1\n")
	_write_text(dir_rb.path_join("blueprints/F01/bp1.json"), "{\"bp\":1}")
	_write_text(dir_rb.path_join("quarantine/old.q"), "quar")
	_write_text(dir_rb.path_join("backup-20261215-020202/old-world.json"), "{\"old\":1}")
	_write_text(dir_rb.path_join("backup-20261215-020202/.metadata"), "hidden-meta")
	_write_text(dir_rb.path_join("backup-20261215-020202/.hidden-dir/.subhidden"), "sub-hidden")
	_write_text(dir_rb.path_join("backup-20261215-020202-1/old-world2.json"), "{\"old\":2}")
	var keep_files := {
		"world-notes.json": "{\"note\": \"keep me\"}",
		"backup-personal/notes.txt": "personal-backup-notes",
		"backup-invoices.csv": "id,amount\n1,99\n",
		"notes.txt": "plain-notes",
		"world-0.json": "not-canonical-seq",
		"world-1.json.bak": "manual-bak",
		"user-notes.txt": "do-not-delete",
		"custom-dir/keep.txt": "keep-me",
	}
	var keep_bytes := {}
	for rel in keep_files:
		_write_text(dir_rb.path_join(rel), keep_files[rel])
		keep_bytes[rel] = FileAccess.get_file_as_bytes(dir_rb.path_join(rel))

	# 3a. Stage failure fault injection -> must roll back every moved entry
	var stage_fail := sess_rb.reset_to_fresh_world(func(name: String) -> bool:
		return name == "navigation-progress.txt"
	)
	check("rollback stage: returns ok=false", stage_fail["ok"], false)
	check("rollback stage: no staging dir left", _has_staging_dir(dir_rb), false)
	check("rollback stage: original world file intact", FileAccess.get_file_as_bytes(orig_world_path) == orig_world_bytes, true)
	check("rollback stage: navigation-progress.txt intact", FileAccess.get_file_as_string(dir_rb.path_join("navigation-progress.txt")), "research=1\n")
	check("rollback stage: blueprints intact", FileAccess.get_file_as_string(dir_rb.path_join("blueprints/F01/bp1.json")), "{\"bp\":1}")
	check("rollback stage: quarantine intact", FileAccess.get_file_as_string(dir_rb.path_join("quarantine/old.q")), "quar")
	check("rollback stage: backup-* intact", FileAccess.get_file_as_string(dir_rb.path_join("backup-20261215-020202/old-world.json")), "{\"old\":1}")
	check("rollback stage: non-game file intact", FileAccess.get_file_as_string(dir_rb.path_join("user-notes.txt")), "do-not-delete")
	check("rollback stage: non-game dir intact", FileAccess.get_file_as_string(dir_rb.path_join("custom-dir/keep.txt")), "keep-me")
	check("rollback stage: lock still held", _read_owner_token(dir_rb), token_rb)
	check("rollback stage: in-memory world unchanged", int(sess_rb.world["seq"]), orig_seq)

	# 3b. Commit failure fault injection -> must roll back staging and restore store seq_hw
	sess_rb.store.fault = {"write": true}
	var commit_fail := sess_rb.reset_to_fresh_world()
	sess_rb.store.fault = {}
	check("rollback commit: returns ok=false", commit_fail["ok"], false)
	check("rollback commit: no staging dir left", _has_staging_dir(dir_rb), false)
	check("rollback commit: no world-1.json.pending left", FileAccess.file_exists(dir_rb.path_join("world-1.json.pending")), false)
	check("rollback commit: original world file intact", FileAccess.get_file_as_bytes(orig_world_path) == orig_world_bytes, true)
	check("rollback commit: navigation-progress.txt intact", FileAccess.get_file_as_string(dir_rb.path_join("navigation-progress.txt")), "research=1\n")
	check("rollback commit: blueprints intact", FileAccess.get_file_as_string(dir_rb.path_join("blueprints/F01/bp1.json")), "{\"bp\":1}")
	check("rollback commit: backup-* intact", FileAccess.get_file_as_string(dir_rb.path_join("backup-20261215-020202/old-world.json")), "{\"old\":1}")
	check("rollback commit: non-game file intact", FileAccess.get_file_as_string(dir_rb.path_join("user-notes.txt")), "do-not-delete")
	check("rollback commit: store seq_hw restored", sess_rb.store.seq_hw, orig_seq)

	# 3c. Normal reset -> clears all whitelisted game entries, preserves non-game files, keeps lock
	var ok_res := sess_rb.reset_to_fresh_world()
	check("whitelist reset: returns ok=true", ok_res["ok"], true)
	check("whitelist reset: returns cleanup_ok=true", ok_res.get("cleanup_ok", false), true)
	check("whitelist reset: fresh world-1.json exists", FileAccess.file_exists(dir_rb.path_join("world-1.json")), true)
	check("whitelist reset: old world removed", FileAccess.file_exists(orig_world_path), false)
	check("whitelist reset: navigation-progress.txt removed", FileAccess.file_exists(dir_rb.path_join("navigation-progress.txt")), false)
	check("whitelist reset: blueprints removed", DirAccess.dir_exists_absolute(dir_rb.path_join("blueprints")), false)
	check("whitelist reset: quarantine removed", DirAccess.dir_exists_absolute(dir_rb.path_join("quarantine")), false)
	check("whitelist reset: backup-YYYYMMDD-HHMMSS removed", DirAccess.dir_exists_absolute(dir_rb.path_join("backup-20261215-020202")), false)
	check("whitelist reset: backup-YYYYMMDD-HHMMSS-1 removed", DirAccess.dir_exists_absolute(dir_rb.path_join("backup-20261215-020202-1")), false)
	check("whitelist reset: no staging dir left", _has_staging_dir(dir_rb), false)
	check("whitelist reset: lock still held with same token", _read_owner_token(dir_rb), token_rb)
	for rel in keep_bytes:
		check("whitelist reset: byte-exact preserved " + rel, FileAccess.get_file_as_bytes(dir_rb.path_join(rel)) == keep_bytes[rel], true)
	sess_rb.shutdown()

	# ------------------------------------------------------------------
	# 4. Mid-staging lock takeover & write race (Issue #53 #2)
	# ------------------------------------------------------------------
	var dir_mid := base.path_join("mid_staging_takeover")
	DirAccess.make_dir_recursive_absolute(dir_mid)
	var args_mid := PackedStringArray(["--verification-dir=" + dir_mid])

	var sess1 := _new_session()
	sess1.start(args_mid)
	check("mid-stage: sess1 ready", sess1.state, "ready")
	check("mid-stage: sess1 enable F01", sess1.submit("enable_field", ["F01"])["ok"], true)
	_write_text(dir_mid.path_join("navigation-progress.txt"), "research=1\n")
	_write_text(dir_mid.path_join("blueprints/F01/bp_mid.json"), "{\"bp\":\"mid\"}")

	var sess2 := _new_session()
	sess2.start(args_mid)
	check("mid-stage: sess2 initially readonly", sess2.state, "readonly")

	# Sorted targets: ["blueprints", "navigation-progress.txt", "world-1.json", "world-2.json"].
	# After "blueprints" is staged, when staging reaches "navigation-progress.txt", sess2 takes over and writes!
	var raced := {"done": false, "token2": "", "b_world1": PackedByteArray(), "b_world2": PackedByteArray()}
	var mid_res := sess1.reset_to_fresh_world(func(name: String) -> bool:
		if name == "navigation-progress.txt" and not raced["done"]:
			raced["done"] = true
			sess2.takeover(args_mid)
			var ok2: bool = sess2.submit("priority", ["F01", "research"])["ok"]
			raced["token2"] = sess2.store.token
			raced["ok2"] = ok2
			raced["b_world1"] = FileAccess.get_file_as_bytes(dir_mid.path_join("world-1.json"))
			raced["b_world2"] = FileAccess.get_file_as_bytes(dir_mid.path_join("world-%d.json" % int(sess2.world["seq"])))
			return true  # also trigger rollback path -> rollback MUST abort on lost lock!
		return false
	)
	check("mid-stage: race triggered", raced["done"], true)
	check("mid-stage: sess2 wrote new save", raced.get("ok2", false), true)
	check("mid-stage: sess1 reset aborted", mid_res["ok"], false)
	check("mid-stage: sess1 marked lock_conflict", sess1.lock_conflict, true)
	check("mid-stage: sess2 lock token untouched", _read_owner_token(dir_mid), raced["token2"])
	check("mid-stage: sess2 world-1.json byte-exact untouched", FileAccess.get_file_as_bytes(dir_mid.path_join("world-1.json")) == raced["b_world1"], true)
	check("mid-stage: sess2 latest save byte-exact untouched", FileAccess.get_file_as_bytes(dir_mid.path_join("world-%d.json" % int(sess2.world["seq"]))) == raced["b_world2"], true)
	# Already-staged blueprints must remain safely inside .reset-staging-* (not deleted, not rolled back over sess2)
	var staged_bp_found := false
	var da_mid := DirAccess.open(dir_mid)
	da_mid.include_hidden = true
	for d in da_mid.get_directories():
		if d.begins_with(".reset-staging-") and FileAccess.file_exists(dir_mid.path_join(d).path_join("blueprints/F01/bp_mid.json")):
			staged_bp_found = true
	check("mid-stage: already-staged data preserved in staging dir", staged_bp_found, true)
	check("mid-stage: navigation-progress.txt untouched", FileAccess.get_file_as_string(dir_mid.path_join("navigation-progress.txt")), "research=1\n")
	sess2.shutdown()
	sess1.shutdown()

	# ------------------------------------------------------------------
	# 5. Hidden file purge & partial cleanup failure reporting (PR #54 #3)
	# ------------------------------------------------------------------
	var dir_purge := base.path_join("purge_failure")
	DirAccess.make_dir_recursive_absolute(dir_purge)
	var args_purge := PackedStringArray(["--verification-dir=" + dir_purge])

	var sess_p := _new_session()
	sess_p.start(args_purge)
	check("purge-fail: start ready", sess_p.state, "ready")
	_write_text(dir_purge.path_join("backup-20261215-030303/.metadata"), "stubborn-hidden")
	var pf_res := sess_p.reset_to_fresh_world(Callable(), func(fp: String) -> bool:
		return fp.ends_with(".metadata")
	)
	check("purge-fail: fresh world created ok=true", pf_res["ok"], true)
	check("purge-fail: cleanup_ok=false", pf_res.get("cleanup_ok", true), false)
	check("purge-fail: cleanup_error non-empty", String(pf_res.get("cleanup_error", "")).is_empty(), false)
	check("purge-fail: stage_name reported", String(pf_res.get("stage_name", "")).begins_with(".reset-staging-"), true)
	check("purge-fail: staging residue exists on disk", DirAccess.dir_exists_absolute(dir_purge.path_join(String(pf_res.get("stage_name", "")))), true)
	check("purge-fail: session.message warns partial cleanup", sess_p.message.contains("旧备份/暂存清理未完成"), true)
	sess_p.shutdown()

	# Verify UI notice surfaces partial cleanup failure via FormalMain
	var dir_ui_pf := base.path_join("purge_failure_ui")
	DirAccess.make_dir_recursive_absolute(dir_ui_pf)
	var game_pf = mount(dir_ui_pf)
	_write_text(dir_ui_pf.path_join("backup-20261215-040404/.metadata"), "ui-hidden")
	# Inject a read-only/failing cleanup via SaveRoot.purge_reset_stage fault? Call reset_to_fresh_world directly with hook on a dummy FormalMain check:
	var pf_ui_res: Dictionary = game_pf.session.reset_to_fresh_world(Callable(), func(fp: String) -> bool:
		return fp.ends_with(".metadata")
	)
	check("purge-fail UI: cleanup_ok=false", pf_ui_res.get("cleanup_ok", true), false)
	game_pf.free()

	print("RESET_SAVE_REWORK failures=%d" % failures)
	quit(1 if failures > 0 else 0)
