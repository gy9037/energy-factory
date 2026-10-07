extends SceneTree
const Sim = preload("res://src/simulation.gd")
const Store = preload("res://src/save_store.gd")
var failures: int = 0

func check(condition: bool, label: String) -> void:
	if not condition:
		failures += 1
		push_error(label)
	else:
		print("PASS " + label)

func _init() -> void:
	var expected: String = "600|1860|600|1800|true"
	for n in range(100):
		var s: Dictionary = Sim.advance(Sim.build(Sim.initial()), 600)
		check(Sim.canonical(s) == expected, "determinism_%03d" % n)
	var base: String = OS.get_environment("TMPDIR").path_join("energy-factory-test-" + str(Time.get_ticks_usec()))
	var store = Store.new(base)
	var first: Dictionary = Sim.advance(Sim.build(Sim.initial()), 585)
	check(store.commit(first, 1000585).ok, "first_commit")
	var later: Dictionary = Sim.advance(first, 15)
	for stage in ["write", "verify", "replace"]:
		store.failure_stage = stage
		check(not store.commit(later, 1000600).ok, "failure_" + stage)
		check(store.anchor == 1000585 and store.revision == 1, "failed_anchor_" + stage)
		var probe = Store.new(base)
		var loaded: Dictionary = probe.load_state()
		check(Sim.canonical(loaded.state) == Sim.canonical(first) and probe.anchor == 1000585, "disk_unchanged_" + stage)
	store.failure_stage = ""
	check(store.commit(later, 1000600).ok, "retry_commit")
	var restored = Store.new(base)
	check(Sim.canonical(restored.load_state().state) == expected and restored.anchor == 1000600, "state_anchor_pair")
	check(not restored.commit(later, 1000500).ok, "backward_anchor_rejected")
	var uncertain_dir: String = base.path_join("uncertain")
	var uncertain = Store.new(uncertain_dir)
	check(uncertain.commit(first, 1000585).ok, "postrename_baseline")
	uncertain.failure_stage = "postrename_readback"
	check(not uncertain.commit(later, 1000600).ok, "postrename_unknown_result")
	check(not uncertain.writable and uncertain.revision == 1 and uncertain.anchor == 1000585, "postrename_memory_not_advanced")
	uncertain.failure_stage = ""
	check(not uncertain.commit(later, 1000700).ok, "postrename_retry_locked")
	var disk_primary: Dictionary = uncertain.decode_file(uncertain.path_for("save.json"))
	check(disk_primary.status == "valid" and int(disk_primary.payload.revision) == 2 and int(disk_primary.payload.utc_anchor) == 1000600, "postrename_disk_complete_new_revision")
	var restarted = Store.new(uncertain_dir)
	var new_state: Dictionary = restarted.load_state()
	check(Sim.canonical(new_state.state) == expected and restarted.anchor == 1000600 and restarted.revision == 2, "postrename_restart_primary_pair")
	var corrupt := FileAccess.open(uncertain.path_for("save.json"), FileAccess.WRITE)
	corrupt.store_string("broken after unknown outcome")
	corrupt.close()
	var fallback = Store.new(uncertain_dir)
	var old_state: Dictionary = fallback.load_state()
	check(old_state.recovered and Sim.canonical(old_state.state) == Sim.canonical(first) and fallback.anchor == 1000585 and fallback.revision == 1, "postrename_restart_backup_pair")
	var file := FileAccess.open(base.path_join("save.json"), FileAccess.WRITE)
	file.store_string("broken")
	file.close()
	var recovery = Store.new(base)
	var recovered: Dictionary = recovery.load_state()
	check(recovered.recovered and Sim.canonical(recovered.state) == Sim.canonical(first), "corrupt_primary_backup_recovery")
	var future := {"format": "energy-factory-p0", "schema": 99}
	var text := JSON.stringify(future)
	file = FileAccess.open(base.path_join("save.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify({"payload": text, "checksum": text.sha256_text()}))
	file.close()
	var blocked = Store.new(base)
	check(blocked.load_state().status == "blocked" and not blocked.commit(first, 1000700).ok, "future_version_preserved")
	print("P0_TEST_RESULT failures=%d" % failures)
	quit(1 if failures else 0)
