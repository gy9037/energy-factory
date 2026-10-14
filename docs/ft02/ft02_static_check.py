#!/usr/bin/env python3
"""FT-02 proposal author check (non-shipping, no game dependency).

Reads FT-01 v1.0.0 content read-only and checks the integer representation
proposed in docs/FT-02-technical-proposal.md:
  1. input hashes match SHA256SUMS;
  2. every derived parameter is an exact multiple of the proposed quantum;
  3. int64 headroom for flows, apportion products, coins and RP;
  4. reference-cases EV01-EV08, storage feasibility and bootstrap with the
     integer per-tick aggregate order of contract section 3.3;
  5. r90 footprint rotation closes after four steps;
  6. integer proportional cooling vs an exact-rational run of the same
     process on seeded random graphs (termination bound and invariants).
Only writes the explicit --output file. This is an author check, not an
independent verification and not a product run.
"""
import argparse, hashlib, json, os, random
from fractions import Fraction as Q
from itertools import product

QE = 1000      # energy quantum: 1 mE
QH = 1000      # heat quantum: 1 mH
QL = 1000      # life quantum: 1 ms of running life
QP = 1000      # price quantum: 1 milli-C per E  -> income in micro-C
QR = 1000      # efficiency quantum: 1 milli-RP per E -> RP in micro-RP
INT64 = 2 ** 63 - 1

def d(s):
    return Q(str(s))

def sha(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        h.update(f.read())
    return h.hexdigest()

def exact(value, quantum):
    return (value * quantum).denominator == 1

def apportion(amount, weights):
    """Largest remainder; ties by key ascending. weights: list of (key, w>=0)."""
    total = sum(w for _, w in weights)
    if total == 0 or amount == 0:
        return {k: 0 for k, _ in weights}
    out, rem = {}, []
    for k, w in weights:
        out[k] = amount * w // total
        rem.append((-(amount * w % total), k))
    rem.sort()
    for i in range(amount - sum(out.values())):
        out[rem[i][1]] += 1
    return out

def route(ev):
    """Section 3.3 steps 3-6 on one field aggregate, integers in mE."""
    m = lambda key: int(d(ev[key]) * QE)
    p0, cup, cdist = m("fixed_production_E"), m("upstream_cap_E"), m("distribution_cap_E")
    sreq, rreq = m("sale_request_E"), m("research_request_E")
    stored, cap = m("stored_E"), m("store_cap_E")
    dsum = min(stored, m("discharge_cap_E"))
    csum = min(cap - stored, m("charge_cap_E"))
    gas = m("gas_cap_E")
    if not ev.get("grid_connected", True):
        return dict(sold=0, researched=0, charged=0, discharged=0, gas=0, wasted=p0, stored=stored)
    b0 = min(p0, cup)
    load = min(sreq + rreq, cdist)
    dis = min(stored, dsum, max(0, load - b0))
    pg = min(gas, max(0, cup - b0), max(0, load - b0 - dis))
    a = min(b0 + dis + pg, load)
    if ev["priority"] == "research":
        r = min(a, rreq); s = min(a - r, sreq)
    else:
        s = min(a, sreq); r = min(a - s, rreq)
    ch = 0 if dis > 0 else min(max(0, b0 - a), csum, cap - stored)
    waste = p0 + pg + dis - s - r - ch
    assert waste >= 0 and p0 + pg + dis == s + r + ch + waste
    return dict(sold=s, researched=r, charged=ch, discharged=dis, gas=pg, wasted=waste,
                stored=stored - dis + ch)

def cool_int(demand, cap, edges):
    dem, cp = dict(demand), dict(cap)
    adj = {c: sorted(g for (cc, g) in edges if cc == c) for c in cap}
    rounds = 0
    while True:
        props = {}
        for c in sorted(cp):
            w = [(g, dem[g]) for g in adj[c] if dem[g] > 0]
            if cp[c] <= 0 or not w:
                continue
            share = apportion(min(cp[c], sum(x for _, x in w)), w)
            for g, n in share.items():
                if n > 0:
                    props.setdefault(g, []).append((c, n))
        if not props:
            return dem, cp, rounds
        rounds += 1
        moved = 0
        for g in sorted(props):
            acc = min(sum(n for _, n in props[g]), dem[g])
            for c, n in apportion(acc, props[g]).items():
                cp[c] -= n; dem[g] -= n; moved += n
        assert moved >= 1

def cool_rat(demand, cap, edges):
    dem = {g: Q(v) for g, v in demand.items()}
    cp = {c: Q(v) for c, v in cap.items()}
    adj = {c: sorted(g for (cc, g) in edges if cc == c) for c in cap}
    rounds = 0
    while True:
        props = {}
        for c in sorted(cp):
            w = [(g, dem[g]) for g in adj[c] if dem[g] > 0]
            if cp[c] <= 0 or not w:
                continue
            tot = sum(x for _, x in w); amt = min(cp[c], tot)
            for g, x in w:
                props.setdefault(g, []).append((c, amt * x / tot))
        if not props:
            return dem, cp, rounds
        rounds += 1
        for g in sorted(props):
            p = sum(n for _, n in props[g]); acc = min(p, dem[g])
            for c, n in props[g]:
                take = n * acc / p
                cp[c] -= take; dem[g] -= take

def rotate(cells):
    h = max(y for _, y in cells) + 1
    r = [(h - 1 - y, x) for x, y in cells]
    mx, my = min(x for x, _ in r), min(y for _, y in r)
    return sorted((x - mx, y - my) for x, y in r)

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--content", required=True)
    ap.add_argument("--output", required=True)
    ap.add_argument("--cooling-cases", type=int, default=2000)
    ap.add_argument("--adversarial-iterations", type=int, default=15000)
    a = ap.parse_args()
    root = a.content
    rep = {"scope": "FT-02 proposal author check; no game/product execution", "failures": []}
    fail = rep["failures"].append

    sums = {}
    for line in open(os.path.join(root, "SHA256SUMS"), encoding="utf-8"):
        h, name = line.split(None, 1)
        sums[name.strip()] = h
    rep["hashes"] = {}
    for name, h in sums.items():
        got = sha(os.path.join(root, name))
        rep["hashes"][name] = got
        if got != h:
            fail("hash mismatch " + name)
    rep["hashes"]["SHA256SUMS"] = sha(os.path.join(root, "SHA256SUMS"))

    J = lambda n: json.load(open(os.path.join(root, n), encoding="utf-8"))
    B, F, T, E, R = J("buildings.json"), J("fields.json"), J("technology.json"), J("economy-time.json"), J("reference-cases.json")
    lf = B["level_factors"]
    tech = {}
    for node in T["nodes"]:
        for k, v in node["effects"].items():
            if k.endswith("_factor"):
                tech.setdefault(k, {Q(1)}).add(d(v))
    rep["tech_factor_values"] = {k: sorted(str(x) for x in v) for k, v in tech.items()}
    suns = sorted({d(p["sun_factor"]) for p in E["phases"]})
    checked = 0
    maxima = {}
    def chk(label, value, quantum, key=None):
        nonlocal checked
        checked += 1
        if not exact(value, quantum):
            fail("inexact %s = %s at quantum 1/%d" % (label, value, quantum))
        if key:
            maxima[key] = max(maxima.get(key, 0), int(value * quantum))
    for b in B["buildings"]:
        p, role, kid = b["parameters_L0"], b["role"], b["id"]
        cells = len(b["footprint_r0"])
        for lv in range(3):
            if role == "generator":
                pf = d(lf["generator"]["power"][lv]); hf = d(lf["generator"]["heat"][lv])
                sun_set = suns if p["dispatch"] == "sun" else [Q(1)]
                for tf, s in product(tech["generator_power_factor"], sun_set):
                    v = d(p["power_E_s"]) * pf * tf * s
                    chk("%s L%d power" % (kid, lv), v, QE, "gen_mE")
                    maxima["gen_mE_per_cell"] = max(maxima.get("gen_mE_per_cell", 0), int(v * QE) // cells)
                chk("%s L%d heat" % (kid, lv), d(p["heat_H_s"]) * hf, QH, "heat_mH")
                mc = d(lf["maintenance_cost"][lv])
                for key in ("normal_C_L0", "thermal_C_L0"):
                    v = d(b["maintenance"][key]) * mc
                    maxima["repair_C"] = max(maxima.get("repair_C", 0), -((-v.numerator) // v.denominator))
            elif role == "cooler":
                for tf in tech["cooling_factor"]:
                    chk("%s L%d cooling" % (kid, lv), d(p["cooling_H_s"]) * d(lf["cooler"]["cooling"][lv]) * tf, QH, "cool_mH")
            elif role == "storage":
                for tf in tech["storage_capacity_factor"]:
                    v = d(p["capacity_E"]) * d(lf["storage"]["capacity"][lv]) * tf
                    chk("%s L%d capacity" % (kid, lv), v, QE, "store_cap_mE")
                    maxima["store_mE_per_cell"] = max(maxima.get("store_mE_per_cell", 0), int(v * QE) // cells)
                for key in ("charge_E_s", "discharge_E_s"):
                    chk("%s L%d %s" % (kid, lv, key), d(p[key]) * d(lf["storage"]["rates"][lv]), QE, "store_rate_mE")
            elif role == "customer":
                chk("%s L%d service" % (kid, lv), d(p["service_E_s"]) * d(lf["customer"]["service"][lv]), QE, "service_mE")
            elif role == "research":
                chk("%s L%d load" % (kid, lv), d(p["load_E_s"]) * d(lf["research"]["load"][lv]), QE, "load_mE")
                for tf in tech["research_efficiency_factor"]:
                    chk("%s L%d efficiency" % (kid, lv), d(p["efficiency_RP_E"]) * d(lf["research"]["efficiency"][lv]) * tf, QR, "eff_milli")
            elif role == "network":
                for tf in tech["network_factor"]:
                    chk("%s L%d throughput" % (kid, lv), d(p["throughput_E_s"]) * d(lf["network"]["throughput"][lv]) * tf, QE, "net_mE")
        up = b["upgrades"]
        if up["0_to_1_C"] != -((-b["purchase_C"] * 4) // 5) or up["1_to_2_C"] != -((-b["purchase_C"] * 8) // 5):
            fail("upgrade cost differs from ceil(base*0.8/1.6) for " + kid)
    field_cells, per_field_income = {}, []
    for f in F["fields"]:
        field_cells[f["id"]] = sum(ch in "0123" for row in f["mask_rows"] for ch in row)
        market = f["market_base_E_s"]
        best = 0
        for p in E["phases"]:
            tick = 0
            for cls in ("resident", "commercial", "industrial"):
                dm = d(market[cls]) * d(p["demand_factor"][cls])
                chk("%s %s demand %s" % (f["id"], cls, p["name"]), dm, QE, "demand_mE")
                pr = d(p["price_C_E"][cls])
                chk("price %s %s" % (cls, p["name"]), pr, QP)
                tick += int(dm * QE) * int(pr * QP)
            best = max(best, tick)
        per_field_income.append(best)
    rep["field_buildable_cells"] = field_cells
    n_max = sum(field_cells.values())
    rep["max_devices_upper_bound"] = n_max
    rep["exactness_checks"] = checked
    rep["maxima_quantized"] = maxima
    flow_bound = max(field_cells.values()) * max(maxima["gen_mE_per_cell"], maxima["store_rate_mE"], maxima["service_mE"])
    weight_bound = max(maxima["store_cap_mE"], maxima["service_mE"], maxima["gen_mE"], maxima["demand_mE"], maxima["load_mE"], maxima["net_mE"])
    store_bound = n_max * maxima["store_mE_per_cell"]
    rep["int64"] = {
        "field_flow_bound_mE": flow_bound,
        "single_weight_bound_mE": weight_bound,
        "apportion_product_bound": flow_bound * weight_bound,
        "apportion_headroom_x": INT64 // (flow_bound * weight_bound),
        "all_fields_storage_bound_mE": store_bound,
    }
    # Global income per tick is bounded by market demand (not by U count):
    # every field at its own best phase, full demand sold.
    tot_income = sum(per_field_income)
    rep["int64"]["income_bound_microC_per_tick"] = tot_income
    rep["int64"]["ticks_to_overflow_coins"] = INT64 // tot_income
    rep["int64"]["years_to_overflow_coins_at_bound"] = round(INT64 // tot_income / 86400 / 365, 1)
    if rep["int64"]["apportion_headroom_x"] < 8:
        fail("apportion headroom below 8x")

    evs = []
    for ev in R["energy_vectors"]:
        got = route(ev)
        exp = {k: int(d(v) * QE) for k, v in ev["expected"].items()}
        ok = got == exp
        evs.append({"id": ev["id"], "ok": ok})
        if not ok:
            fail("%s got %s expected %s" % (ev["id"], got, exp))
    sc = R["storage_feasibility_case"]["stores"]
    dis = sum(min(int(d(s["stock_E"]) * QE), int(d(s["discharge_E_s"]) * QE)) for s in sc)
    chg = sum(min(int(d(s["capacity_E"]) * QE) - int(d(s["stock_E"]) * QE), int(d(s["charge_E_s"]) * QE)) for s in sc)
    feas_ok = dis == int(d(R["storage_feasibility_case"]["feasible_discharge_E_s"]) * QE) and chg == int(d(R["storage_feasibility_case"]["feasible_charge_E_s"]) * QE)
    if not feas_ok:
        fail("storage feasibility mismatch")
    be = R["bootstrap_expected"]["at_initial_phase_research_priority"]
    phase = [p for p in E["phases"] if p["start_hour"] * 60 <= E["initial_cycle_offset_s"] < p["end_hour"] * 60][0]
    sold = int(d(be["sold_E"]) * QE); res = int(d(be["research_E"]) * QE)
    income = sold * int(d(phase["price_C_E"]["resident"]) * QP)
    rp = res * int(d([b for b in B["buildings"] if b["id"] == "R1"][0]["parameters_L0"]["efficiency_RP_E"]) * QR)
    boot_ok = income == int(d(be["income_C"]) * 10 ** 6) and rp == int(d(be["research_RP"]) * 10 ** 6)
    if not boot_ok:
        fail("bootstrap income/RP mismatch")
    rep["reference"] = {"energy_vectors": evs, "storage_feasibility_ok": feas_ok,
                        "bootstrap_income_microC": income, "bootstrap_rp_microRP": rp, "bootstrap_ok": boot_ok}

    rot_ok = True
    for b in B["buildings"]:
        base = sorted(tuple(c) for c in b["footprint_r0"])
        cur = base
        for _ in range(4):
            cur = rotate(cur)
        rot_ok &= cur == base
    rep["rotation_four_steps_close"] = rot_ok
    if not rot_ok:
        fail("rotation does not close")

    rng = random.Random(20261014)
    worst_dev, worst_ratio, max_rounds, bound_ok, inv_ok = 0, 0.0, 0, True, True
    for _ in range(a.cooling_cases):
        nc, ng = rng.randint(1, 12), rng.randint(1, 12)
        cs, gs = list(range(1, nc + 1)), list(range(100, 100 + ng))
        edges = {(c, g) for c in cs for g in gs if rng.random() < 0.35}
        demand = {g: rng.choice([0, rng.randint(1, 2000), rng.randint(1, 120000)]) for g in gs}
        cap = {c: rng.choice([3000, 4620, 12000, 18480, 40000, 88000, rng.randint(1, 90000)]) for c in cs}
        di, ci, ri = cool_int(demand, cap, edges)
        dr, cr, rr = cool_rat(demand, cap, edges)
        max_rounds = max(max_rounds, ri)
        bound_ok &= ri <= nc + ng and rr <= nc + ng
        for g in gs:
            if di[g] < 0 or di[g] > demand[g]:
                inv_ok = False
        for c in cs:
            if ci[c] < 0:
                inv_ok = False
            if ci[c] > 0 and any(di[g] > 0 for (cc, g) in edges if cc == c):
                inv_ok = False
        dev = max([abs(Q(di[g]) - dr[g]) for g in gs] + [Q(0)])
        worst_dev = max(worst_dev, float(dev))
        if ri:
            worst_ratio = max(worst_ratio, float(dev) / ri)
    rep["cooling"] = {"cases": a.cooling_cases, "seed": 20261014, "max_rounds": max_rounds,
                      "rounds_le_C_plus_G": bound_ok, "invariants_ok": inv_ok,
                      "max_abs_deviation_mH_vs_rational": round(worst_dev, 6),
                      "max_deviation_per_round_mH": round(worst_ratio, 6)}
    if not (bound_ok and inv_ok):
        fail("cooling bound or invariant failed")

    # Structured topologies: alternating C/G chains and a checkerboard of
    # single-cell nodes the size of F06's bbox (orthogonal contacts only).
    topo = []
    def run(name, cs, gs, edges, demand, cap):
        di, ci, ri = cool_int(demand, cap, edges)
        dr, cr, rr = cool_rat(demand, cap, edges)
        ok = ri <= len(cs) + len(gs) and all(0 <= di[g] <= demand[g] for g in gs) and all(
            not (ci[c] > 0 and any(di[g] > 0 for (cc, g) in edges if cc == c)) for c in cs)
        dev = max(abs(Q(di[g]) - dr[g]) for g in gs)
        topo.append({"case": name, "C": len(cs), "G": len(gs), "edges": len(edges), "rounds_int": ri,
                     "rounds_rational": rr, "ok": ok, "max_abs_deviation_mH": round(float(dev), 6)})
        if not ok:
            fail("cooling topology failed " + name)
    for n in (8, 32, 64):
        cs = [2 * i + 1 for i in range(n)]; gs = [2 * i + 2 for i in range(n)]
        edges = {(c, g) for c in cs for g in gs if abs(c - g) == 1}
        run("chain-%d-rising" % n, cs, gs, edges, {g: 1000 * g for g in gs}, {c: 3000 for c in cs})
        run("chain-%d-random" % n, cs, gs, edges, {g: rng.randint(1, 50000) for g in gs},
            {c: rng.randint(1, 50000) for c in cs})
    w, h = 36, 26
    node = lambda x, y: y * w + x + 1
    cs = [node(x, y) for y in range(h) for x in range(w) if (x + y) % 2 == 0]
    gs = [node(x, y) for y in range(h) for x in range(w) if (x + y) % 2 == 1]
    edges = set()
    for y in range(h):
        for x in range(w):
            if (x + y) % 2 == 0:
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    if 0 <= x + dx < w and 0 <= y + dy < h:
                        edges.add((node(x, y), node(x + dx, y + dy)))
    run("checker-36x26-random", cs, gs, edges, {g: rng.randint(1, 44800) for g in gs},
        {c: rng.choice([3000, 4620, 6000]) for c in cs})
    run("checker-36x26-heavy", cs, gs, edges, {g: 44800 for g in gs}, {c: 3000 for c in cs})
    rep["cooling_topologies"] = topo

    # Adversarial hill-climb for many rounds (10 C x 10 G, degree 1-4).
    adv = []
    for seed in range(6):
        r2 = random.Random(seed)
        cs = list(range(1, 11)); gs = list(range(100, 110))
        edges = {(c, g) for c in cs for g in r2.sample(gs, r2.randint(1, 4))}
        dem = {g: r2.randint(1, 5000) for g in gs}
        cap = {c: r2.randint(1, 5000) for c in cs}
        cur = cool_int(dem, cap, edges)[2]
        for _ in range(a.adversarial_iterations):
            d2, c2, e2 = dict(dem), dict(cap), set(edges)
            x = r2.random()
            if x < 0.4:
                g = r2.choice(gs); d2[g] = max(1, d2[g] + r2.randint(-900, 900))
            elif x < 0.8:
                c = r2.choice(cs); c2[c] = max(1, c2[c] + r2.randint(-900, 900))
            else:
                e = (r2.choice(cs), r2.choice(gs))
                e2.symmetric_difference_update({e})
            s = cool_int(d2, c2, e2)[2]
            if s >= cur:
                dem, cap, edges, cur = d2, c2, e2, s
        adv.append({"seed": seed, "rounds": cur, "bound": 20, "edges": len(edges)})
        if cur > 20:
            fail("adversarial rounds above bound")
    rep["cooling_adversarial"] = {"iterations": a.adversarial_iterations, "cases": adv,
                                  "max_rounds": max(x["rounds"] for x in adv)}
    rep["failure_count"] = len(rep["failures"])
    with open(a.output, "w", encoding="utf-8") as out:
        json.dump(rep, out, ensure_ascii=False, indent=2, sort_keys=True)
        out.write("\n")
    print(json.dumps({"failures": rep["failure_count"], "exactness_checks": checked,
                      "max_devices": n_max, "cooling": rep["cooling"]}, ensure_ascii=False))

if __name__ == "__main__":
    main()
