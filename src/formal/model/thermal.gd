extends RefCounted
## FT-04 heat and life part of the one-second step (FT-01 §1, §4; FT-02 §5.3–§5.6). Integers only:
## heat mH, life ms, G6 remainders in 1/D. Pure functions on plain values; tick.gd applies them to
## staged copies of the generator rows.

const World = preload("res://src/formal/model/world.gd")
const Flow = preload("res://src/formal/model/flow.gd")
const Dec = preload("res://src/formal/model/dec.gd")

const OVERHEAT_MH := 100000      # heat_mH > this is overheated (100 H; exactly 100 H is not)
const OVERHEAT_WEAR_MS := 10000  # extra life loss per tick that ends overheated
const WEAR_MS := 1000            # normal life loss per running tick (G6: at full output)
const DIRS := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]


static func _sum(a: Array) -> int:
	var s := 0
	for v in a:
		s += v
	return s


## External orthogonal neighbours of the rotated occupied cells, including reachable L/T recesses.
## Uses the same four directions and occupied cells as adjacency(), without requiring a generator.
static func contact_cells(footprint: Array) -> Array:
	var neighbours := {}
	for cell in footprint:
		for direction in DIRS:
			neighbours[cell + direction] = true
	for cell in footprint:
		neighbours.erase(cell)
	return neighbours.keys()


## C–G contacts of one field (FT-02 §5.5): for each cooler row, the ascending indices of the
## generator rows with a real cell orthogonally next to one of its real cells. A pair counts once
## however many edges touch. Only real cells count (L/T holes do not).
static func adjacency(cat, gens: Array, cools: Array) -> Array:
	var at := {}
	for gi in gens.size():
		var d: Dictionary = gens[gi]
		for c in World.placed_cells(cat, d["kind"], d["x"], d["y"], d["rot"]):
			if not at.has(c):
				at[c] = []
			at[c].append(gi)
	var out: Array = []
	for d in cools:
		var seen := {}
		for c in World.placed_cells(cat, d["kind"], d["x"], d["y"], d["rot"]):
			for dv in DIRS:
				for gi in at.get(c + dv, []):
					seen[gi] = true
		var lst: Array = seen.keys()
		lst.sort()
		out.append(lst)
	return out


## Integer proportional cooling share (FT-02 §5.5; U-01: this process is the rules-1 definition).
## cap[ci]: cooling of cooler ci (mH); dem[gi]: heat of generator gi after the add and the clamp;
## adj: adjacency(); c_ids / g_ids: device ids, apportion ties go to the lower id.
## Each round every cooler with capacity left proposes min(cap, Σ demand of its neighbours with
## demand left), split by their demand; every generator accepts min(Σ proposals, demand), split by
## proposal; the rest stays with the cooler. Stops when nobody proposes; rounds ≤ |C|+|G|.
## Returns {cooled: per G, used: per C, rounds, errors}.
static func share(cap: Array, dem: Array, adj: Array, c_ids: Array, g_ids: Array) -> Dictionary:
	var nc := cap.size()
	var ng := dem.size()
	var cl: Array = cap.duplicate()
	var dl: Array = dem.duplicate()
	var by_g: Array = []
	for gi in ng:
		by_g.append([])
	for ci in nc:
		for gi in adj[ci]:
			by_g[gi].append(ci)
	var rounds := 0
	var errors: Array = []
	while true:
		var prop: Array = []
		var any := false
		for ci in nc:
			var p := {}
			if cl[ci] > 0:
				var idx: Array = []
				var keys: Array = []
				var ws: Array = []
				for gi in adj[ci]:
					if dl[gi] > 0:
						idx.append(gi)
						keys.append(g_ids[gi])
						ws.append(dl[gi])
				var parts := Flow.apportion(mini(cl[ci], _sum(ws)), keys, ws)
				for j in idx.size():
					if parts[j] > 0:
						p[idx[j]] = parts[j]
						any = true
			prop.append(p)
		if not any:
			break
		rounds += 1
		if rounds > nc + ng:
			errors.append("cooling share did not stop within |C|+|G| = %d rounds" % (nc + ng))
			break
		for gi in ng:
			var idx: Array = []
			var keys: Array = []
			var ws: Array = []
			for ci in by_g[gi]:
				if prop[ci].has(gi):
					idx.append(ci)
					keys.append(c_ids[ci])
					ws.append(prop[ci][gi])
			if idx.is_empty():
				continue
			var take := mini(_sum(ws), dl[gi])
			var parts := Flow.apportion(take, keys, ws)
			for j in idx.size():
				cl[idx[j]] -= parts[j]
			dl[gi] -= take
	var cooled: Array = []
	var used: Array = []
	for gi in ng:
		cooled.append(dem[gi] - dl[gi])
		if dl[gi] < 0 or dl[gi] > dem[gi]:
			errors.append("generator %d cooled outside [0, demand]" % g_ids[gi])
	for ci in nc:
		used.append(cap[ci] - cl[ci])
		if cl[ci] < 0 or cl[ci] > cap[ci]:
			errors.append("cooler %d used outside [0, capacity]" % c_ids[ci])
		elif cl[ci] > 0:
			for gi in adj[ci]:
				if dl[gi] > 0:
					errors.append("cooler %d has capacity left next to generator %d with heat left" % [c_ids[ci], g_ids[gi]])
	return {"cooled": cooled, "used": used, "rounds": rounds, "errors": errors}


## One tick of G6 heat and wear (FT-02 §5.4, rules-1): actual output out of rated (mE), heat_rate =
## heat at full output (mH per tick), remainders over the fixed D = World.G6_D (never rescaled on
## upgrade or T5-01). out = 0 changes nothing. Returns {add_mH, wear_ms, carry_heat, carry_life, errors}.
static func g6(out: int, rated: int, heat_rate: int, carry_heat: int, carry_life: int) -> Dictionary:
	var r := {"add_mH": 0, "wear_ms": 0, "carry_heat": carry_heat, "carry_life": carry_life, "errors": []}
	var d := World.G6_D
	if rated <= 0 or d % rated != 0 or out < 0 or out > rated or heat_rate < 0 \
			or carry_heat < 0 or carry_heat >= d or carry_life < 0 or carry_life >= d:
		r["errors"].append("G6 step input out of range: out %d rated %d heat %d carry %d/%d" % [out, rated, heat_rate, carry_heat, carry_life])
		return r
	if out == 0:
		return r
	var ok_ := out * (d / rated)
	if heat_rate > (Dec.INT64_MAX - carry_heat) / ok_ or WEAR_MS > (Dec.INT64_MAX - carry_life) / ok_:
		r["errors"].append("G6 numerator above int64")
		return r
	var nh := heat_rate * ok_ + carry_heat
	var nl := WEAR_MS * ok_ + carry_life
	r["add_mH"] = nh / d
	r["carry_heat"] = nh % d
	r["wear_ms"] = nl / d
	r["carry_life"] = nl % d
	return r
