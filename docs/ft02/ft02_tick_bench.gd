extends SceneTree
## FT-02 proposal micro-benchmark (non-shipping; docs/* is excluded from export).
## Synthetic struct-of-arrays tick loop shaped like FT-01 section 3.3/4: generator
## output, heat and life, integer proportional cooling (proposal/accept rounds),
## per-field routing, per-battery and per-lab largest-remainder apportion.
## It is NOT the product model and proves nothing about final code. It only sizes
## the GDScript cost per tick on one machine for the FT-02 budget estimate.
## Run from a throwaway project (never the game project or a default save dir):
##   Godot --headless --path <tmp project> --script ft02_tick_bench.gd ++ --devices=1885 --ticks=3000

const CELLS := [128, 210, 246, 250, 358, 693]
const HEAT_LIMIT := 100000
const HEAT_CAP := 1000000

var rng := RandomNumberGenerator.new()
var nf := CELLS.size()
var g_field := PackedInt32Array()
var g_power := PackedInt64Array()
var g_heat_add := PackedInt64Array()
var g_heat := PackedInt64Array()
var g_life := PackedInt64Array()
var g_life_cap := PackedInt64Array()
var g_in_start := PackedInt32Array()
var g_in_len := PackedInt32Array()
var g_in_edge := PackedInt32Array()
var g_prop := PackedInt64Array()
var c_cap := PackedInt64Array()
var c_left := PackedInt64Array()
var c_start := PackedInt32Array()
var c_len := PackedInt32Array()
var e_g := PackedInt32Array()
var e_c := PackedInt32Array()
var e_prop := PackedInt64Array()
var s_stock := PackedInt64Array()
var s_cap := PackedInt64Array()
var s_rate := PackedInt64Array()
var r_load := PackedInt64Array()
var r_eff := PackedInt64Array()
var f_up := PackedInt64Array()
var f_dist := PackedInt64Array()
var f_sale := PackedInt64Array()
var f_rreq := PackedInt64Array()
var f_s_idx: Array = []
var f_r_idx: Array = []
var coins := 0
var rp := 0
var rounds_max := 0
var rounds_sum := 0
var tmp_w := PackedInt64Array()
var tmp_o := PackedInt64Array()

func _init() -> void:
	var devices := 1885
	var ticks := 3000
	var seed := 1
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--devices="): devices = int(a.trim_prefix("--devices="))
		elif a.begins_with("--ticks="): ticks = int(a.trim_prefix("--ticks="))
		elif a.begins_with("--seed="): seed = int(a.trim_prefix("--seed="))
	rng.seed = seed
	_build(devices)
	for t in 200:
		_tick(t)
	rounds_max = 0
	rounds_sum = 0
	var t0 := Time.get_ticks_usec()
	for t in ticks:
		_tick(200 + t)
	var dt := Time.get_ticks_usec() - t0
	var per := float(dt) / ticks
	print(JSON.stringify({"engine": Engine.get_version_info().string, "devices": devices,
		"G": g_power.size(), "C": c_cap.size(), "edges": e_g.size(), "S": s_cap.size(), "R": r_load.size(),
		"ticks": ticks, "usec_per_tick": snappedf(per, 0.1), "est_86400_ticks_s": snappedf(per * 86400.0 / 1e6, 0.1),
		"cool_rounds_max": rounds_max, "cool_rounds_mean": snappedf(float(rounds_sum) / ticks, 0.01),
		"coins": coins, "rp": rp}))
	quit(0)

func _build(devices: int) -> void:
	var total_cells := 0
	for c in CELLS: total_cells += c
	var g_of_field: Array = []
	var c_edges: Array = []
	for f in nf:
		var n := maxi(6, devices * CELLS[f] / total_cells)
		var ng := n * 40 / 100
		var nc := n * 30 / 100
		var ns := maxi(1, n * 10 / 100)
		var nr := maxi(1, n * 5 / 100)
		var gl: Array = []
		var pf := 0
		for i in ng:
			gl.append(g_power.size())
			g_field.append(f)
			var p := rng.randi_range(10, 60) * 1000
			pf += p
			g_power.append(p)
			g_heat_add.append(rng.randi_range(3, 44) * 1000)
			g_heat.append(0)
			var cap := rng.randi_range(600, 3600) * 1000
			g_life_cap.append(cap)
			g_life.append(rng.randi_range(1, cap / 1000) * 1000)
		g_of_field.append(gl)
		for i in nc:
			c_cap.append([3000, 4620, 12000, 18480, 40000, 88000][rng.randi_range(0, 5)])
			var deg := rng.randi_range(1, 4)
			var picked := {}
			for k in deg:
				picked[gl[rng.randi_range(0, gl.size() - 1)]] = true
			var keys := picked.keys()
			keys.sort()
			c_edges.append(keys)
		var sl := PackedInt32Array()
		for i in ns:
			sl.append(s_cap.size())
			s_cap.append(rng.randi_range(2000, 26400) * 1000)
			s_stock.append(0)
			s_rate.append(rng.randi_range(30, 180) * 1000)
		f_s_idx.append(sl)
		var rl := PackedInt32Array()
		var rsum := 0
		for i in nr:
			rl.append(r_load.size())
			var ld := rng.randi_range(6, 200) * 1000
			rsum += ld
			r_load.append(ld)
			r_eff.append([100, 150, 220][rng.randi_range(0, 2)])
		f_r_idx.append(rl)
		f_up.append(pf)
		f_dist.append(pf + pf / 4)
		f_sale.append(pf)
		f_rreq.append(rsum)
	var per_g: Array = []
	per_g.resize(g_power.size())
	for i in per_g.size(): per_g[i] = []
	for c in c_edges.size():
		c_start.append(e_g.size())
		c_len.append(c_edges[c].size())
		for g in c_edges[c]:
			per_g[g].append(e_g.size())
			e_g.append(g)
			e_c.append(c)
	e_prop.resize(e_g.size())
	c_left.resize(c_cap.size())
	g_prop.resize(g_power.size())
	for g in per_g.size():
		g_in_start.append(g_in_edge.size())
		g_in_len.append(per_g[g].size())
		for e in per_g[g]: g_in_edge.append(e)

func _apportion(amount: int, n: int) -> void:
	# largest remainder over tmp_w[0..n), ties by lower index; result in tmp_o
	var total := 0
	for k in n: total += tmp_w[k]
	if total == 0 or amount == 0:
		for k in n: tmp_o[k] = 0
		return
	var given := 0
	var keys := PackedInt64Array()
	keys.resize(n)
	for k in n:
		var prod := amount * tmp_w[k]
		var q := prod / total
		tmp_o[k] = q
		given += q
		keys[k] = ((prod - q * total) << 12) | (4095 - k)
	var left := amount - given
	if left > 0:
		keys.sort()
		for j in left:
			tmp_o[4095 - (keys[n - 1 - j] & 4095)] += 1

func _ensure_tmp(n: int) -> void:
	if tmp_w.size() < n:
		tmp_w.resize(n)
		tmp_o.resize(n)

func _cool() -> void:
	var nc := c_cap.size()
	for c in nc: c_left[c] = c_cap[c]
	var rounds := 0
	while true:
		e_prop.fill(0)
		g_prop.fill(0)
		var any := false
		for c in nc:
			var cl := c_left[c]
			if cl <= 0: continue
			var st := c_start[c]
			var ln := c_len[c]
			_ensure_tmp(ln)
			var tot := 0
			for k in ln:
				var h := g_heat[e_g[st + k]]
				tmp_w[k] = h if h > 0 else 0
				tot += tmp_w[k]
			if tot == 0: continue
			_apportion(mini(cl, tot), ln)
			for k in ln:
				if tmp_o[k] > 0:
					e_prop[st + k] = tmp_o[k]
					g_prop[e_g[st + k]] += tmp_o[k]
					any = true
		if not any: break
		rounds += 1
		for g in g_prop.size():
			var ps := g_prop[g]
			if ps == 0: continue
			var acc := mini(ps, g_heat[g])
			var st := g_in_start[g]
			var ln := g_in_len[g]
			_ensure_tmp(ln)
			for k in ln: tmp_w[k] = e_prop[g_in_edge[st + k]]
			_apportion(acc, ln)
			for k in ln:
				c_left[e_c[g_in_edge[st + k]]] -= tmp_o[k]
			g_heat[g] -= acc
	rounds_max = maxi(rounds_max, rounds)
	rounds_sum += rounds

func _tick(t: int) -> void:
	var phase := ((360 + t) % 1440) / 240
	var demand_pct: int = [75, 90, 120, 100, 130, 80][phase]
	var p0 := PackedInt64Array()
	p0.resize(nf)
	var ng := g_power.size()
	for i in ng:
		if g_life[i] > 0:
			p0[g_field[i]] += g_power[i]
			g_heat[i] = mini(g_heat[i] + g_heat_add[i], HEAT_CAP)
			g_life[i] -= 1000
	_cool()
	for i in ng:
		if g_heat[i] > HEAT_LIMIT: g_life[i] -= 10000
		if g_life[i] <= 0: g_life[i] = g_life_cap[i]
	for f in nf:
		var sale := f_sale[f] * demand_pct / 100
		var b0 := mini(p0[f], f_up[f])
		var load := mini(sale + f_rreq[f], f_dist[f])
		var sl: PackedInt32Array = f_s_idx[f]
		var n := sl.size()
		_ensure_tmp(n)
		var dsum := 0
		var csum := 0
		for k in n:
			var i := sl[k]
			dsum += mini(s_stock[i], s_rate[i])
			csum += mini(s_cap[i] - s_stock[i], s_rate[i])
		var dis := mini(dsum, maxi(0, load - b0))
		var a := mini(b0 + dis, load)
		var sold := mini(a, sale)
		var res := mini(a - sold, f_rreq[f])
		var ch := 0 if dis > 0 else mini(maxi(0, b0 - a), csum)
		if dis > 0 or ch > 0:
			for k in n:
				var i := sl[k]
				tmp_w[k] = mini(s_stock[i], s_rate[i]) if dis > 0 else mini(s_cap[i] - s_stock[i], s_rate[i])
			_apportion(dis if dis > 0 else ch, n)
			for k in n:
				s_stock[sl[k]] += (-tmp_o[k] if dis > 0 else tmp_o[k])
		var rl: PackedInt32Array = f_r_idx[f]
		var m := rl.size()
		_ensure_tmp(m)
		for k in m: tmp_w[k] = r_load[rl[k]]
		_apportion(res, m)
		for k in m: rp += tmp_o[k] * r_eff[rl[k]]
		coins += sold * 35
