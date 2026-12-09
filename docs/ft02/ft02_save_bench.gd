extends SceneTree
## FT-02 proposal micro-benchmark (non-shipping; docs/* is excluded from export).
## Sizes one save commit for a synthetic payload of N device records in the
## proposed compact positional form: stringify, sha256, write+flush+close,
## read back, parse, per-record integer validation, rename. Writes only inside
## the explicit --dir (must be a throwaway absolute path, never a game default dir).
##   Godot --headless --path <tmp project> --script ft02_save_bench.gd ++ --dir=/tmp/x --devices=1885

func _init() -> void:
	var dir := ""
	var devices := 1885
	var reps := 5
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--dir="): dir = a.trim_prefix("--dir=")
		elif a.begins_with("--devices="): devices = int(a.trim_prefix("--devices="))
		elif a.begins_with("--reps="): reps = int(a.trim_prefix("--reps="))
	if not dir.is_absolute_path() or not dir.begins_with("/tmp/"):
		push_error("--dir must be an absolute /tmp/ path")
		quit(2)
		return
	DirAccess.make_dir_recursive_absolute(dir)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var recs: Array = []
	for i in devices:
		# id, kind, field, x, y, rot, level, paused, heat_mH, life_ms, status, repair_end_t, repair_kind, price_C, stock_mE
		recs.append([i + 1, rng.randi_range(0, 21), rng.randi_range(0, 5), rng.randi_range(0, 35), rng.randi_range(0, 25),
			rng.randi_range(0, 3), rng.randi_range(0, 2), 0, rng.randi_range(0, 1000000), rng.randi_range(0, 3600000),
			0, 0, 0, rng.randi_range(40, 9000), rng.randi_range(0, 26400000)])
	var state := {"format": "energy-factory-formal-f1", "schema": 1, "rules": "formal-f1-rules-1",
		"catalog": "formal-f1-content-1.0.0", "revision": 12345, "t": 86400 * 30, "utc_anchor_ms": 1791960163000,
		"coins_uC": "123456789012345678", "rp_uRP": "98765432109876", "devices": recs, "tx_log": []}
	var best := {}
	for r in reps:
		var m := {}
		var t0 := Time.get_ticks_usec()
		var text := JSON.stringify(state, "", false)
		m["stringify_ms"] = (Time.get_ticks_usec() - t0) / 1000.0
		t0 = Time.get_ticks_usec()
		var sum := text.sha256_text()
		m["sha256_ms"] = (Time.get_ticks_usec() - t0) / 1000.0
		var envelope := JSON.stringify({"payload": text, "sha256": sum})
		t0 = Time.get_ticks_usec()
		var pending := dir.path_join("pending.json")
		var f := FileAccess.open(pending, FileAccess.WRITE)
		f.store_string(envelope)
		f.flush()
		f.close()
		m["write_ms"] = (Time.get_ticks_usec() - t0) / 1000.0
		t0 = Time.get_ticks_usec()
		var back := FileAccess.get_file_as_string(pending)
		var outer = JSON.parse_string(back)
		var inner_text: String = outer["payload"]
		var ok: bool = inner_text.sha256_text() == String(outer["sha256"])
		var parsed = JSON.parse_string(inner_text)
		var n_ok := 0
		for rec in parsed["devices"]:
			var good := true
			for v in rec:
				if typeof(v) != TYPE_FLOAT or v != floorf(v) or v < 0 or v > 4.0e9:
					good = false
			if good: n_ok += 1
		m["readback_parse_validate_ms"] = (Time.get_ticks_usec() - t0) / 1000.0
		t0 = Time.get_ticks_usec()
		var rn := DirAccess.rename_absolute(pending, dir.path_join("save.json"))
		m["rename_ms"] = (Time.get_ticks_usec() - t0) / 1000.0
		m["bytes"] = envelope.to_utf8_buffer().size()
		m["ok"] = ok and n_ok == devices and rn == OK
		for k in m:
			if typeof(m[k]) == TYPE_FLOAT:
				best[k] = minf(best.get(k, 1e18), m[k])
			else:
				best[k] = m[k]
	best["devices"] = devices
	best["reps"] = reps
	best["engine"] = Engine.get_version_info().string
	print(JSON.stringify(best))
	quit(0)
