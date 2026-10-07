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
