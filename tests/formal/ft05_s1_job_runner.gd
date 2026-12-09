extends "res://tests/formal/ft05_runner.gd"
## FT05-IR-02 S1 (#116) model equivalence (test-only, never loaded by the game): OperatingStep's
## resumable job (begin / advance) against its synchronous step(), the reference, one tick at a time on
## the same pre-tick input and the same forecast cache. Every case is run by the reference and by the job
## at three budgets: min (deadline already passed: exactly one bounded work unit per advance), normal (Session's
## 8000 µs from each call) and max (one advance). Each must give the same report, world, counters
## (candidate / forecast ticks, cache hits) and cache; the min lane must make 1 + candidate + forecast
## calls, the max lane one. Cache on and off (use_cache = false) are both compared.
## --mode=v05     every pre-tick input that V05 (ft05_runner) gives tri(), with the cached lane's cache
##                at that moment, plus the model trajectories of the seven V05 session fixtures
##                (offline gap + online ticks, one OperatingStep across ticks as in a Session).
## --mode=v09 --fixture=F [--ticks=K] [--hot]
##                the V09 fixture F (ft05_v09_runner build(), hash asserted), K consecutive ticks with
##                the reference's cache carried; --hot also repeats tick 1 on the cache tick 1 left.
## --mode=v09-current | v09-legacy --fixture=F [--fixture-only]
##                explicit catalog-specific identity. v09-legacy requires the complete fixed legacy
##                runtime; it never replaces the current catalog. --fixture-only runs no model step.
##                Original v09 preserves its old anchor check and now stops before cmp on failure.
## --mode=discard  a job dropped mid-way leaves the cache as it was; a new job on a fresh copy of the
##                same input then equals the reference (retry from the snapshot).

const V09_HASH := {"dense": "0b895b5945244b981e9599cf56cce31203b2939777c3c312800ce2b64e5c1cc1",
	"solar": "615d5aadf9164e8b47262f4df24eefbc5b17f43025dc984f93069027d3510131",
	"a": "741939a84cbb20a9764fa08faad1fc4d6238d92e5be120fe73dd38177073bf42",
	"bmid": "980594453151d31a98c58659b5fbb21ac7365e4a2de6e6b1c35c52419bddb185",
	"blate": "85001a1af7b58005707c40f1079b01ae105c1f79742ea4373b5887c84684787f",
	"c": "eec3a2a4e7d3d46f3559df35fd64a29cdcc66b27192b43e2825a147dd884e449",
	"d": "48a9520b158c57f0034aee82e2c61e14b669b6252d83f5eb409540b7e780161f",
	"replica": "77fc9e12dae1119e89703edf2e72793bc49682d98c38a015a411fd2a9c50741a"}
const V09_SCENARIO := {"dense": "regular", "solar": "regular-solar", "afford": "d", "dusk": "d"}
const NORMAL_US := 8000
const FAR := 1 << 62

var mode := ""
var fixture := ""
var n_ticks := 1
var hot := false
var fixture_only := false
var cases: Array = []

## One input on the reference and on the job at the three budgets, cache on or off. Returns the
## reference's {r, w, cache} for chaining.
func cmp(label: String, w: Dictionary, cache_in: Dictionary, cached := true) -> Dictionary:
	var tag := label + (" [cache]" if cached else " [no cache]")
	var s0 := Step.new()
	s0.use_cache = cached
	s0.forecast_cache = cache_in.duplicate() if cached else {}
	var a: Dictionary = w.duplicate(true)
	var t0 := Time.get_ticks_usec()
	var r0: Dictionary = s0.step(cat, eco, a)
	var row := {"case": tag, "t": w["t"], "ok": r0["ok"], "reason": r0.get("recovery_reason", ""),
		"candidate_ticks": s0.candidate_ticks, "forecast_ticks": s0.forecast_ticks, "cache_hits": s0.cache_hits,
		"cache_in": s0.forecast_cache.size() if not cached else cache_in.size(), "cache_out": s0.forecast_cache.size(),
		"world_sha": hash_(a), "lanes": {}, "timing": {"reference_us": Time.get_ticks_usec() - t0}}
	var ref_keys: Array = s0.forecast_cache.keys()
	ref_keys.sort()
	for lane in ["min", "normal", "max"]:
		var jb := Step.new()
		jb.use_cache = cached
		jb.forecast_cache = cache_in.duplicate() if cached else {}
		var x: Dictionary = w.duplicate(true)
		var t1 := Time.get_ticks_usec()
		jb.begin(cat, eco, x)
		var calls := 0
		var longest := 0
		var r := {}
		while r.is_empty():
			var b := Time.get_ticks_usec()
			var dl := 0 if lane == "min" else (b + NORMAL_US if lane == "normal" else FAR)
			r = jb.advance(dl)
			longest = maxi(longest, Time.get_ticks_usec() - b)
			calls += 1
			if calls > 10000000: break
		var l := "%s %s" % [tag, lane]
		eq(l + " report == reference", r, r0)
		eq(l + " world == reference", hash_(x), row["world_sha"])
		eq(l + " forecast counters == reference", [jb.forecast_ticks,jb.cache_hits],[s0.forecast_ticks,s0.cache_hits])
		if jb.use_probe_fast:
			eq(l + " candidate count == original probes",jb.probe_candidates,s0.candidate_ticks/6)
		else:
			eq(l + " original candidate ticks",jb.candidate_ticks,s0.candidate_ticks)
		var keys: Array = jb.forecast_cache.keys()
		keys.sort()
		eq(l + " cache == reference", keys, ref_keys)
		ok(l + " job ended", not jb.running())
		var ticks := 1 + jb.candidate_ticks + jb.baseline_ticks + jb.probe_candidates + jb.forecast_ticks
		if lane == "min":
			eq(l + " one bounded work unit per advance", calls, ticks if r0["ok"] or r0.get("errors", []) != ["bankrupt world cannot advance"] else 1)
		if lane == "max":
			eq(l + " a single advance", calls, 1)
		row["lanes"][lane] = {"advance_calls": calls, "timing": {"total_us": Time.get_ticks_usec() - t1, "longest_call_us": longest}}
	row["tick_steps"] = 1 + s0.candidate_ticks + s0.forecast_ticks
	cases.append(row)
	return {"r": r0, "w": a, "cache": s0.forecast_cache}

## Every V05 tri() input, with the cached lane's cache as it is when tri() steps it.
func tri(label: String, w: Dictionary) -> Dictionary:
	cmp(label, w, v5c.forecast_cache, true)
	cmp(label, w, {}, false)
	return super.tri(label, w)

## The V05 session fixtures as model trajectories: gap/1000 offline ticks then the online ticks, one
## cache across them (one OperatingStep per Session), until bankrupt.
func v05_trajectories() -> void:
	var bk := v5_solar(true)
	bk["first_aid_used"] = 1
	var st := expired()
	st["researched"].append("T2-00")
	var sid := place(st, "S1")
	World.device(st, sid)["stock_mE"] = 30000
	var wd := expired()
	var gw := place(wd, "G1")
	broke(wd, gw, 0)
	World.device(wd, gw)["repair"] = {"kind": "normal", "end_t": 1440, "paid_C": 45}
	var au := expired("45000000")
	au["researched"].append_array(["T2-00", "T2-01"])
	au["fields"][0]["auto_maint"] = true
	broke(au, place(au, "G1"), 0)
	var list := [["night-dawn", v5_night(), 400000, 3], ["solar-dies", v5_solar(true), 61000, 3],
		["solar-dies-bankrupt", bk, 61000, 2], ["stock-only", st, 61000, 3], ["window-1440", wd, 61000, 3],
		["fields", v5_fields(false, "0"), 61000, 3], ["same-tick-auto", au, 61000, 3]]
	records["S1_trajectories"] = []
	for cs in list:
		for cached in [true, false]:
			var w: Dictionary = cs[1].duplicate(true)
			var cache := {}
			var n: int = cs[2] / 1000 + cs[3]
			var done := 0
			var reasons := {}
			for i in n:
				var o := cmp("S1 trajectory %s tick %d" % [cs[0], i + 1], w, cache, cached)
				if not o["r"]["ok"]: break
				done += 1
				reasons[o["r"]["recovery_reason"]] = reasons.get(o["r"]["recovery_reason"], 0) + 1
				w = o["w"]
				cache = o["cache"]
				if w["bankrupt"] == 1: break
			records["S1_trajectories"].append({"case": cs[0], "cached": cached, "ticks": done, "planned": n,
				"bankrupt": w["bankrupt"], "reasons": reasons, "world_sha": hash_(w)})

# ---- V09 fixtures: ft05_v09_runner.gd build(), same order and values (hash asserted) ----
func v9_add(w: Dictionary, used: Dictionary, fid: String, kind: String, level: int, broken: bool, heat: int) -> int:
	var f: Dictionary = cat.fields[fid]
	for y in f["h"]:
		for x in f["w"]:
			var cells := World.placed_cells(cat, kind, x, y, 0)
			var fits := true
			for c in cells:
				if used.has(c) or World.land(cat, w, fid, c.x, c.y)["state"] != "buildable":
					fits = false
					break
			if not fits: continue
			for c in cells: used[c] = true
			var id: int = w["next_device_id"]
			w["next_device_id"] += 1
			var d := World.new_device(cat, id, kind, fid, x, y, 0)
			d["level"] = level
			if broken:
				d["status"] = "normal_expired"
				d["life_ms"] = 0
				d["expired_t"] = 0
				d["heat_mH"] = heat
			w["devices"].append(d)
			return id
	return 0

func v9_open(w: Dictionary, fi: int, prio: String) -> String:
	var fid: String = cat.field_order[fi]
	var fr := World.field_rec(w, fid)
	fr["enabled"] = true
	fr["expansions_bought"] = cat.fields[fid]["expansions"].duplicate()
	fr["priority"] = prio
	return fid

func v9_build(scenario: String) -> Dictionary:
	var w := World.new_world(cat, 1792100000000)
	w["researched"] = cat.node_order.duplicate()
	w["coins_uC"] = "0"
	w["t"] = 1080
	if scenario.begins_with("regular"):
		w["coins_uC"] = "1000000000"
		w["t"] = 360 if scenario == "regular" else 1080
		for fi in 6:
			var fid := v9_open(w, fi, "sale")
			var used := {}
			for kind in ["N1", "N2", "N3", "N4", "U1"]: v9_add(w, used, fid, kind, 2, false, 0)
			if scenario == "regular":
				for i in 4: v9_add(w, used, fid, "G1", 0, false, 0)
				for i in 4: v9_add(w, used, fid, "C1", 0, false, 0)
			else:
				v9_add(w, used, fid, "G2", 0, false, 0)
			while v9_add(w, used, fid, "U1", 2, false, 0) != 0: pass
		return w
	var sale_fi := -1
	match scenario:
		"bmid": sale_fi = 2
		"blate", "c", "d": sale_fi = 5
	for fi in 6:
		var sale := fi == sale_fi
		var fid := v9_open(w, fi, "sale" if sale else "research")
		var used := {}
		for kind in ["N1", "N2", "N3", "N4", "U1"]: v9_add(w, used, fid, kind, 2, false, 0)
		for i in 8: v9_add(w, used, fid, "R1", 2, false, 0)
		if fi == 0 and scenario == "replica":
			v9_add(w, used, fid, "G6", 0, true, 0)
			v9_add(w, used, fid, "G2", 0, false, 0)
		if fi == 0 and scenario in ["a", "c"]:
			v9_add(w, used, fid, "G2", 0, false, 0)
		if sale and scenario == "d":
			v9_add(w, used, fid, "G2", 0, false, 0)
		while v9_add(w, used, fid, "G1", 0, true, 0 if sale else 100000) != 0: pass
		while v9_add(w, used, fid, "U1", 2, false, 0) != 0: pass
	return w

func v09() -> void:
	var known: bool = V09_HASH.has(fixture) or fixture in ["afford", "dusk"]
	ok("V09 known fixture", known, fixture)
	if not known: return
	var w := v9_build_input()
	var profile: String = preload("res://tests/formal/ft05_v09_runner.gd").profile_hash(w)
	records["V09_fixture"] = {"fixture": fixture, "lane": mode, "content": Catalog.CONTENT_ID,
		"catalog_sha256": cat.catalog_sha256, "profile_hash": profile, "world_sha": hash_(w),
		"devices_N": w["devices"].size(), "t": w["t"], "fixture_only": fixture_only,
		"identity_ok": false, "simulation_started": false}
	ok("V09 fixture valid", World.validate(cat, w).is_empty(), World.validate(cat, w))
	ok("V09 fixture progress is exact legal v1 default", preload("res://tests/formal/ft05_v09_runner.gd").default_progress(cat, w))
	if mode == "v09" or mode == "v09-legacy":
		eq("V09 legacy anchor requires content 1.0.0; use v09-current on current source", Catalog.CONTENT_ID, "formal-f1-content-1.0.0")
		if V09_HASH.has(fixture):
			eq("V09 fixture hash == profile world_hash", profile, V09_HASH[fixture])
		elif fixture == "afford":
			ok("afford fixture = d with coins 1000 C", profile != V09_HASH["d"] and w["coins_uC"] == "1000000000")
		else:
			ok("dusk fixture = d with t 720", profile != V09_HASH["d"] and w["t"] == 720 and w["coins_uC"] == "0")
	if mode != "v09":
		# A pending rejection is inserted before invoking the validator. Unexpected failure in a
		# nested call cannot leave an empty/green result and silently enter the simulation.
		var guard := {"name": "V09 versioned identity explicitly accepted", "ok": false,
			"detail": "identity validation did not return true"}
		results.append(guard)
		var accepted: bool = v09_identity(w, profile)
		if not accepted: return
		guard["ok"] = true
		guard["detail"] = ""
	# A fixture mismatch is a real failed run, never permission to benchmark a different input.
	if results.any(func(r): return not r["ok"]): return
	records["V09_fixture"]["identity_ok"] = true
	if fixture_only: return
	records["V09_fixture"]["simulation_started"] = true
	var cache := {}
	var w1 := {}
	for i in n_ticks:
		var o := cmp("V09 %s tick %d" % [fixture, i + 1], w, cache, true)
		if i == 0:
			w1 = o["cache"].duplicate()
		if not o["r"]["ok"] or o["w"]["bankrupt"] == 1: break
		w = o["w"]
		cache = o["cache"]
	if hot:
		cmp("V09 %s tick 1 hot" % fixture, v9_build_input(), w1, true)

func v09_require(pass_: bool, label: String) -> bool:
	ok("V09 manifest " + label, pass_)
	return pass_

func v09_sha(value) -> bool:
	if typeof(value) != TYPE_STRING: return false
	if value.length() != 64: return false
	for i in value.length():
		if not value.substr(i, 1) in "0123456789abcdef": return false
	return true

func v09_integer(value, minimum: int, label: String) -> bool:
	var number: Dictionary = Dec.json_int(value)
	return v09_require(number["ok"] and number["v"] >= minimum, label + " is a bounded integer")

func v09_identity(w: Dictionary, profile: String) -> bool:
	var path := "res://tests/formal/fixtures/s1-v09-fixtures-v1.json"
	if not v09_require(FileAccess.file_exists(path), "file exists"): return false
	var decoder := JSON.new()
	if not v09_require(decoder.parse(FileAccess.get_file_as_string(path)) == OK, "valid JSON"): return false
	var parsed = decoder.data
	if not v09_require(typeof(parsed) == TYPE_DICTIONARY, "root is dictionary"): return false
	if not v09_require(parsed.has("schema"), "schema exists"): return false
	if not v09_integer(parsed["schema"], 1, "schema"): return false
	if not v09_require(parsed["schema"] == 1, "schema is supported"): return false
	if not v09_require(parsed.has("lanes"), "lanes exists"): return false
	if not v09_require(typeof(parsed["lanes"]) == TYPE_DICTIONARY, "lanes is dictionary"): return false
	var lanes: Dictionary = parsed["lanes"]
	var lane := "legacy" if mode == "v09-legacy" else "current"
	if not v09_require(lanes.has(lane), "selected lane exists"): return false
	if not v09_require(typeof(lanes[lane]) == TYPE_DICTIONARY, "selected lane is dictionary"): return false
	var identity: Dictionary = lanes[lane]
	for key in ["content", "catalog_sha256", "fixtures"]:
		if not v09_require(identity.has(key), "lane key " + key + " exists"): return false
	if not v09_require(typeof(identity["content"]) == TYPE_STRING, "content is string"): return false
	if not v09_require(identity["content"] == Catalog.CONTENT_ID, "content matches active runtime"): return false
	if not v09_require(v09_sha(identity["catalog_sha256"]), "catalog is SHA256"): return false
	if not v09_require(identity["catalog_sha256"] == cat.catalog_sha256, "catalog matches active runtime"): return false
	if not v09_require(typeof(identity["fixtures"]) == TYPE_DICTIONARY, "fixtures is dictionary"): return false
	var fixtures: Dictionary = identity["fixtures"]
	var names := ["dense", "solar", "a", "bmid", "blate", "c", "d", "replica", "afford", "dusk"]
	if not v09_require(fixtures.size() == names.size(), "fixture set count"): return false
	for name_ in names:
		if not v09_require(fixtures.has(name_), "fixture key " + name_ + " exists"): return false
		if not v09_require(typeof(fixtures[name_]) == TYPE_DICTIONARY, "fixture " + name_ + " is dictionary"): return false
	if not v09_require(fixtures.has(fixture), "selected fixture exists"): return false
	var expected: Dictionary = fixtures[fixture]
	for key in ["profile_hash", "devices_N", "kind_counts", "boundary_devices"]:
		if not v09_require(expected.has(key), "fixture key " + key + " exists"): return false
	if not v09_require(v09_sha(expected["profile_hash"]), "profile is SHA256"): return false
	if not v09_require(profile == expected["profile_hash"], "profile matches actual fixture"): return false
	if not v09_integer(expected["devices_N"], 1, "device count"): return false
	if not v09_require(w["devices"].size() == expected["devices_N"], "device count matches actual fixture"): return false
	if not v09_require(typeof(expected["kind_counts"]) == TYPE_DICTIONARY, "kind counts is dictionary"): return false
	var expected_counts: Dictionary = expected["kind_counts"]
	var counts := {}
	var boundaries := []
	for fid in cat.field_order:
		var devices: Array = w["devices"].filter(func(d): return d["field"] == fid)
		if not v09_require(not devices.is_empty(), "actual field " + fid + " is populated"): return false
		boundaries.append(devices[0])
		boundaries.append(devices[-1])
	for d in w["devices"]: counts[d["kind"]] = counts.get(d["kind"], 0) + 1
	if not v09_require(counts.size() == expected_counts.size(), "kind set count"): return false
	for kind in expected_counts:
		if not v09_require(typeof(kind) == TYPE_STRING, "kind key is string"): return false
		if not v09_require(counts.has(kind), "kind key belongs to actual fixture"): return false
		if not v09_integer(expected_counts[kind], 1, "kind count " + kind): return false
		if not v09_require(counts[kind] == expected_counts[kind], "kind count " + kind + " matches"): return false
	if not v09_require(typeof(expected["boundary_devices"]) == TYPE_ARRAY, "boundaries is array"): return false
	var edges: Array = expected["boundary_devices"]
	if not v09_require(edges.size() == boundaries.size(), "exactly two boundaries per field"): return false
	for i in edges.size():
		if not v09_require(typeof(edges[i]) == TYPE_DICTIONARY, "boundary item is dictionary"): return false
		var edge: Dictionary = edges[i]
		var keys := ["id", "field", "kind", "x", "y", "rot", "level"]
		if not v09_require(edge.size() == keys.size(), "boundary key count"): return false
		for key in keys:
			if not v09_require(edge.has(key), "boundary key " + key + " exists"): return false
		for key in ["field", "kind"]:
			if not v09_require(typeof(edge[key]) == TYPE_STRING, "boundary " + key + " is string"): return false
		for key in ["id", "x", "y", "rot", "level"]:
			if not v09_integer(edge[key], 1 if key == "id" else 0, "boundary " + key): return false
		# Compare with actual first/last in each ordered field, not an arbitrary or duplicate id.
		var actual: Dictionary = boundaries[i]
		for key in keys:
			if not v09_require(actual[key] == edge[key], "boundary %s %s matches" % [i, key]): return false
	return true

func v9_build_input() -> Dictionary:
	var w := v9_build(V09_SCENARIO.get(fixture, fixture))
	if fixture == "afford": w["coins_uC"] = "1000000000"
	if fixture == "dusk": w["t"] = 720
	return w

## Discard / restart (S1 retry from the snapshot) on fixtures with probes and a forecast.
func discard_cases() -> void:
	records["S1_discard"] = []
	for fx in [["night", v5_night()], ["fields", v5_fields(false, "0")], ["full research", null]]:
		var w: Dictionary
		if fx[1] == null:
			w = expired()
			w["researched"] = cat.node_order.duplicate()
			w["fields"][0]["priority"] = "research"
			var sid := place(w, "S1")
			var kr: Dictionary = eco.rates(w["researched"])["kind"]
			World.device(w, sid)["stock_mE"] = kr["S1"][0]["cap"]
			var load: int = kr["R1"][0]["load"]
			while load < kr["S1"][0]["dis"]:
				if place(w, "R1") == 0: break
				load += kr["R1"][0]["load"]
		else:
			w = fx[1]
		var s0 := Step.new()
		var a: Dictionary = w.duplicate(true)
		var r0: Dictionary = s0.step(cat, eco, a)
		var total := 1 + s0.candidate_ticks + s0.forecast_ticks
		for cut in [1, 2, 7, total - 1]:
			if cut < 1 or cut >= total: continue
			var jb := Step.new()
			jb.use_probe_fast = false
			jb.forecast_cache = {"seed-entry": true}
			var x: Dictionary = w.duplicate(true)
			jb.begin(cat, eco, x)
			for i in cut:
				var mid := jb.advance(0)
				ok("%s cut %d unfinished" % [fx[0], cut], mid.is_empty())
			var prog := jb.job_progress()
			jb.discard()
			ok("%s cut %d dropped" % [fx[0], cut], not jb.running() and jb.job_progress().is_empty())
			eq("%s cut %d cache untouched" % [fx[0], cut], jb.forecast_cache, {"seed-entry": true})
			jb.forecast_cache = {}
			var y: Dictionary = w.duplicate(true)
			jb.begin(cat, eco, y)
			var r := {}
			while r.is_empty(): r = jb.advance(0)
			eq("%s cut %d restart report == reference" % [fx[0], cut], r, r0)
			eq("%s cut %d restart world == reference" % [fx[0], cut], hash_(y), hash_(a))
			var keys: Array = jb.forecast_cache.keys()
			var rk: Array = s0.forecast_cache.keys()
			keys.sort()
			rk.sort()
			eq("%s cut %d restart cache == reference" % [fx[0], cut], keys, rk)
			records["S1_discard"].append({"case": fx[0], "cut_after_calls": cut, "tick_steps": total, "progress_at_cut": prog,
				"reason": r0["recovery_reason"]})
	# begin() replaces a running job: the new one is complete and correct on its own.
	var w2 := v5_night()
	var jb2 := Step.new()
	jb2.begin(cat, eco, w2.duplicate(true))
	for i in 3: jb2.advance(0)
	var z: Dictionary = w2.duplicate(true)
	jb2.forecast_cache = {}
	jb2.begin(cat, eco, z)
	var rz := {}
	while rz.is_empty(): rz = jb2.advance(0)
	var s2 := Step.new()
	var z0: Dictionary = w2.duplicate(true)
	eq("begin() over a running job: report == reference", rz, s2.step(cat, eco, z0))
	eq("begin() over a running job: world == reference", hash_(z), hash_(z0))

func run() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--mode="): mode = a.substr(7)
		elif a.begins_with("--fixture="): fixture = a.substr(10)
		elif a.begins_with("--ticks="): n_ticks = int(a.substr(8))
		elif a == "--hot": hot = true
		elif a == "--fixture-only": fixture_only = true
	cat = Catalog.load_dir()["catalog"]
	eco = Econ.load_dir()["eco"]
	DirAccess.make_dir_recursive_absolute(scratch)
	var t0 := Time.get_ticks_usec()
	match mode:
		"v05":
			records["V05"] = []
			eq("V05 window is one operating day", eco.cycle_s, 1440)
			v05_matrix()
			v05_scenarios()
			v05_boundaries()
			v05_trajectories()
		"v09", "v09-current", "v09-legacy":
			v09()
		"discard":
			discard_cases()
		_:
			ok("known mode", false, mode)
	measures["run_us"] = Time.get_ticks_usec() - t0
	var fails := results.filter(func(r): return not r["ok"]).size()
	var lane_calls := {}
	for c in cases:
		for l in c["lanes"]:
			lane_calls[l] = lane_calls.get(l, 0) + c["lanes"][l]["advance_calls"]
	var f := FileAccess.open(out, FileAccess.WRITE)
	f.store_string(JSON.stringify({"runner": "ft05_s1_job_runner.gd", "mode": mode, "fixture": fixture, "ticks": n_ticks,
		"hot": hot, "fixture_only": fixture_only, "content": Catalog.CONTENT_ID, "catalog_sha256": cat.catalog_sha256, "args": OS.get_cmdline_user_args(), "engine": Engine.get_version_info(), "pid": OS.get_process_id(),
		"checks": results.size(), "failures": fails, "job_cases": cases.size(), "advance_calls": lane_calls,
		"measurements": measures, "cases": cases, "records": records, "results": results}, "  "))
	f.close()
	print("S1 %s %s checks=%d failures=%d cases=%d" % [mode, fixture, results.size(), fails, cases.size()])
	quit(0 if fails == 0 else 1)
