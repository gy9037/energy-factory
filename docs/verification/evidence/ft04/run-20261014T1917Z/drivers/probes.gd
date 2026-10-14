extends SceneTree
## Review-counterexample probes for the two residuals fixed in b00ea59. Records raw observations
## only (no pass/fail): the same driver runs on the source snapshot, on the new pck and on the old
## 2253b74 pck (control). Uses only APIs present in both versions (no Dec.INT64_MAX).
## usage: Godot --headless (--path <snapshot> | --main-pack <pck>) --script <this> ++ --out=<json>
##
## FT-03 recheck (research/2026-10-15-FT03-fix-recheck.md): control C0 (job 1, next_job 2, target 1,
##   credit 1000, anchor 0, money 0) and C0 with catchup.rep_coins_uC = -2^63; every shared money key
##   at ±2^62, ±(2^62+1), -2^63, 2^63-1; normal job / report records.
## FT-04 review P2 (research/2026-10-15-FT04-independent-review.md): Commands bootstrap, research
##   priority, both balances 2^63-1; and a world with a battery charge where coins / RP land exactly
##   on 2^63-1 or one above.

const Catalog = preload("res://src/formal/content/catalog.gd")
const World = preload("res://src/formal/model/world.gd")
const Commands = preload("res://src/formal/model/commands.gd")
const Dec = preload("res://src/formal/model/dec.gd")
const Codec = preload("res://src/formal/save/codec.gd")
const Econ = preload("res://src/formal/model/econ.gd")
const Tick = preload("res://src/formal/model/tick.gd")
const Tech = preload("res://src/formal/model/tech.gd")

const A0 := 1760000000000
const H_MS := 3600000
const I64 := 9223372036854775807
const P62 := 4611686018427387904

var cat
var eco


func _initialize() -> void:
	var out := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.substr(6)
	var lr: Dictionary = Catalog.load_dir()
	var er: Dictionary = Econ.load_dir()
	var res := {"engine": Engine.get_version_info()["string"], "catalog_ok": lr["ok"], "econ_ok": er["ok"]}
	if lr["ok"] and er["ok"]:
		cat = lr["catalog"]
		eco = er["eco"]
		res["ft03"] = ft03()
		res["ft04"] = ft04()
	var f := FileAccess.open(out, FileAccess.WRITE)
	f.store_string(JSON.stringify(res, " ", false) + "\n")
	f.close()
	print("RV_PROBES catalog_ok=%s econ_ok=%s out=%s" % [lr["ok"], er["ok"], out])
	quit(0)


func vc(w: Dictionary) -> Dictionary:
	return {"validate": World.validate(cat, w), "codec": Codec.decode(cat, Codec.envelope_bytes(w))["kind"]}


func ft03() -> Dictionary:
	var c0 := World.new_world(cat, 0)
	c0["next_job"] = 2
	c0["catchup"] = {"job": 1, "start_t": 0, "target_t": 1, "start_anchor_ms": 0, "trunc_ms": 0, "credit_ms": 1000,
		"wall0_ms": 1000, "rep_ticks": 0, "rep_coins_uC": "0", "rep_rp_uRP": "0", "rep_repairs": 0, "rep_first_aid": 0,
		"rep_heat_broken": 0}
	var c63: Dictionary = c0.duplicate(true)
	c63["catchup"]["rep_coins_uC"] = "-9223372036854775808"
	# normal running job (t 3600 of 10800) and finished-job report
	var mid := World.new_world(cat, A0)
	mid["next_job"] = 2
	mid["t"] = 3600
	mid["catchup"] = {"job": 1, "start_t": 0, "target_t": 10800, "start_anchor_ms": A0, "trunc_ms": 0, "credit_ms": 3 * H_MS,
		"wall0_ms": A0 + 3 * H_MS, "rep_ticks": 3600, "rep_coins_uC": "-1500000", "rep_rp_uRP": "250000", "rep_repairs": 0,
		"rep_first_aid": 0, "rep_heat_broken": 0}
	mid["wall_consumed_ms"] = A0 + 3600 * 1000
	var done := World.new_world(cat, A0)
	done["next_job"] = 2
	done["t"] = 10800
	done["wall_consumed_ms"] = A0 + 10800 * 1000
	done["last_report"] = {"job": 1, "ticks": 10800, "dropped_ticks": 0, "credit_ms": 10800 * 1000, "trunc_ms": 0,
		"bankrupt": 0, "coins_uC": "123000000", "rp_uRP": "0", "repairs": 0, "first_aid": 0, "heat_broken": 0}
	var rows: Array = []
	var vals := [str(P62), "-" + str(P62), str(P62 + 1), "-" + str(P62 + 1), "-9223372036854775808", str(I64)]
	for rec in [["catchup", mid, ["rep_coins_uC", "rep_rp_uRP"]], ["last_report", done, ["coins_uC", "rp_uRP"]]]:
		for k in rec[2]:
			for v in vals:
				var x: Dictionary = rec[1].duplicate(true)
				x[rec[0]][k] = v
				var r := vc(x)
				rows.append({"record": rec[0], "key": k, "value": v, "validate": r["validate"], "codec": r["codec"]})
	return {"C0": vc(c0), "C0_rep_coins_minus_2^63": vc(c63), "normal_job_mid": vc(mid), "normal_report_done": vc(done),
		"money_matrix": rows}


func bootstrap() -> Dictionary:
	var rc = JSON.parse_string(FileAccess.get_file_as_string(Catalog.DEFAULT_DIR.path_join("reference-cases.json")))
	var w := World.new_world(cat, 0)
	for b in rc["bootstrap_F01"]:
		var r := Commands.build(cat, w, "F01", b["kind"], int(b["anchor"][0]), int(b["anchor"][1]), int(b["rotation"]))
		if not r["ok"]:
			return {"bootstrap_error": r["reasons"]}
		w = r["world"]
	return w


## Legal F01 world: Commands bootstrap; RP injected and T1-01, T1-02, T2-00 bought with the research
## command; coins injected and 3 more G1 + 1 S1 placed with Commands.build at the first free anchor
## (row-major scan, rotation 0); then coins / RP set to 0. Same construction as the FT-04 runner M-16.
func legal_storage_world() -> Dictionary:
	var w := bootstrap()
	if w.has("bootstrap_error"):
		return {"error": w["bootstrap_error"]}
	w["rp_uRP"] = str(660 * Tech.URP_PER_RP)
	for n in ["T1-01", "T1-02", "T2-00"]:
		var r := Tech.research(cat, w, n)
		if not r["ok"]:
			return {"error": [n, r["reasons"]]}
		w = r["world"]
	w["coins_uC"] = str(10000 * Dec.UC_PER_C)
	for kind in ["G1", "G1", "G1", "S1"]:
		var placed := false
		for y in 32:
			for x in 32:
				if not placed:
					var r := Commands.build(cat, w, "F01", kind, x, y, 0)
					if r["ok"]:
						w = r["world"]
						placed = true
		if not placed:
			return {"error": "no free anchor for " + kind}
	w["coins_uC"] = "0"
	w["rp_uRP"] = "0"
	return w


func step_obs(w: Dictionary, bat_id: int) -> Dictionary:
	var before := JSON.stringify(w)
	var vb := World.validate(cat, w)
	var r := Tick.step(eco, w)
	var o := {"validate_before": vb, "ok": r["ok"], "errors": r["errors"], "income_uC": r["income_uC"], "rp_gain_uRP": r["rp_uRP"],
		"coins_uC_after": w["coins_uC"], "rp_uRP_after": w["rp_uRP"], "t_after": w["t"],
		"world_byte_identical": JSON.stringify(w) == before, "validate_after": World.validate(cat, w)}
	if bat_id >= 0:
		o["battery_stock_after"] = World.device(w, bat_id)["stock_mE"]
	return o


func ft04() -> Dictionary:
	var wr := bootstrap()
	if wr.has("bootstrap_error"):
		return wr
	World.field_rec(wr, "F01")["priority"] = "research"
	wr["coins_uC"] = str(I64)
	wr["rp_uRP"] = str(I64)
	var res := {"review_probe_bootstrap_research_both_2^63-1": step_obs(wr, -1)}
	# Legal world (World.validate = []) with sale, research and a battery charge in one tick
	var bw := legal_storage_world()
	if bw.has("error"):
		res["legal_storage_world_error"] = bw["error"]
		return res
	var bid := -1
	for dv in bw["devices"]:
		if dv["kind"] == "S1":
			bid = dv["id"]
	res["boundary_world"] = {"devices": bw["devices"].map(func(dv): return "%d %s (%d,%d)" % [dv["id"], dv["kind"], dv["x"], dv["y"]]),
		"researched": bw["researched"], "t": bw["t"], "priority": World.field_rec(bw, "F01")["priority"]}
	var dry: Dictionary = bw.duplicate(true)
	var d := step_obs(dry, bid)
	res["boundary_dry_run"] = d
	var inc := {"coins_uC": d["income_uC"], "rp_uRP": d["rp_gain_uRP"]}
	for key in ["coins_uC", "rp_uRP"]:
		for over in [0, 1]:
			var wb: Dictionary = bw.duplicate(true)
			wb[key] = str(I64 - inc[key] + over)
			var o := step_obs(wb, bid)
			o["start_" + key] = str(I64 - inc[key] + over)
			res["%s_at_2^63-1-%d%s" % [key, inc[key], "+1" if over == 1 else ""]] = o
	return res
