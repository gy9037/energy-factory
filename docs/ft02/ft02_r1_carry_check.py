"""FT-02 v1.0.1 R1 author check: G6 proportional heat/life with a fixed-denominator carry.

Pure Python 3 (fractions only). No Godot, no product code, no saves, no network.
This is an arithmetic/state-transition model check by the author; it is NOT the product
implementation and NOT an independent test.

usage: python3 -B ft02_r1_carry_check.py --content <FT-01 v1.0.0 dir> --output <out.json>
"""
import argparse
import hashlib
import json
import os
import random
from fractions import Fraction as Q
from math import lcm

I63 = (1 << 63) - 1
F53 = 1 << 53
HEAT_CAP = 1_000_000
HEAT_LIMIT = 100_000
EXTRA_WEAR = 10_000
FAIL = []


def fail(msg):
    FAIL.append(msg)
    if len(FAIL) > 50:
        raise SystemExit("too many failures: " + "; ".join(FAIL[:5]))


def check(cond, msg):
    if not cond:
        fail(msg)


def sha(path):
    return hashlib.sha256(open(path, "rb").read()).hexdigest()


def compile_g6(root):
    B = json.load(open(os.path.join(root, "buildings.json"), encoding="utf-8"))
    T = json.load(open(os.path.join(root, "technology.json"), encoding="utf-8"))
    g6 = next(b for b in B["buildings"] if b["id"] == "G6")
    lf = B["level_factors"]["generator"]
    tfs = {Q(1)} | {Q(n["effects"]["generator_power_factor"]) for n in T["nodes"]
                    if "generator_power_factor" in n["effects"]}
    rated, heat = {}, {}
    for lv in range(3):
        h = Q(g6["parameters_L0"]["heat_H_s"]) * Q(lf["heat"][lv]) * 1000
        assert h.denominator == 1
        heat[lv] = int(h)  # mH per tick at full output; T5-01 does not raise heat (FT-01 §2)
        for tf in sorted(tfs):
            r = Q(g6["parameters_L0"]["power_E_s"]) * Q(lf["power"][lv]) * tf * 1000
            assert r.denominator == 1
            rated[(lv, tf)] = int(r)
    life_max = g6["maintenance"]["life_running_s"] * 1000
    return rated, heat, life_max, sorted(tfs)


def step(coef, out, rated, carry, D):
    """Proposed rules-1 step. Returns (integer quanta emitted, new carry). Raises on illegal input."""
    if not (0 <= out <= rated and 0 <= carry < D and D % rated == 0 and coef >= 0):
        raise ValueError("illegal step input")
    k = D // rated                      # divide first (exact), then multiply
    num = coef * out * k + carry
    if num > I63:
        raise OverflowError("numerator exceeds int64")
    return divmod(num, D)


def old_step(coef, out, rated, carry):
    return divmod(coef * out + carry, rated)


def apportion(A, weights):
    """FT-02 §5.1 largest remainder, ties by id ascending. weights: list of (id, w)."""
    W = sum(w for _, w in weights)
    if W == 0:
        return {i: 0 for i, _ in weights}
    base = {i: A * w // W for i, w in weights}
    rem = sorted(weights, key=lambda iw: (-(A * iw[1] % W), iw[0]))
    left = A - sum(base.values())
    for i, _ in rem[:left]:
        base[i] += 1
    return base


# ---------------------------------------------------------------- device model
def new_dev(i, life_max):
    return dict(id=i, level=0, gen_on=True, heat=0, life=life_max, status="ok", repair=None,
                ch=0, cl=0)


def new_ledger():
    return dict(h_start=0, h_exact=Q(0), h_int=0, h_clamp=0, h_cool=0,
                w_exact=Q(0), w_int=0, w_extra=0, w_floor=0, seg=0)


SCHEMA_COLS = ["id", "level", "gen_on", "heat", "life", "status", "repair_kind", "repair_end", "ch", "cl"]


def to_json(devs, tf, k):
    rows = []
    for d in devs:
        rk, re_ = (d["repair"] or (None, None))
        rows.append([d["id"], d["level"], d["gen_on"], d["heat"], d["life"], d["status"], rk, re_, d["ch"], d["cl"]])
    return json.dumps({"t": k, "tf": str(tf), "cols": SCHEMA_COLS, "rows": rows}, separators=(",", ":"))


def as_int(v, lo, hi):
    """Godot reads every JSON number as float: accept only integer-valued, in range, |x|<=2^53."""
    if isinstance(v, bool) or not isinstance(v, float):
        raise ValueError("not a JSON number")
    if v != v or abs(v) > F53 or v != int(v):
        raise ValueError("not an exact integer")
    x = int(v)
    if not (lo <= x <= hi):
        raise ValueError("out of range")
    return x


def from_json(text, D, life_max):
    o = json.loads(text, parse_int=float)  # emulate Godot JSON.parse_string number typing
    if o["cols"] != SCHEMA_COLS:
        raise ValueError("column header")
    devs = []
    for r in o["rows"]:
        d = dict(id=as_int(r[0], 1, F53), level=as_int(r[1], 0, 2), gen_on=r[2],
                 heat=as_int(r[3], 0, HEAT_CAP), life=as_int(r[4], 0, life_max), status=r[5],
                 repair=None, ch=as_int(r[8], 0, D - 1), cl=as_int(r[9], 0, D - 1))
        if not isinstance(d["gen_on"], bool) or d["status"] not in ("ok", "normal_expired", "heat_broken"):
            raise ValueError("enum")
        if r[6] is not None:
            if r[6] not in ("normal", "thermal"):
                raise ValueError("repair kind")
            d["repair"] = (r[6], as_int(r[7], 0, F53))
        devs.append(d)
    return devs, Q(o["tf"]), as_int(o["t"], 0, F53)


def state_hash(devs, tf, k):
    return hashlib.sha256(to_json(devs, tf, k).encode()).hexdigest()


class World:
    def __init__(self, n, ctx):
        self.ctx = ctx
        self.devs = [new_dev(i + 1, ctx["life_max"]) for i in range(n)]
        self.led = {d["id"]: new_ledger() for d in self.devs}
        self.tf = Q(1)
        self.field_paused = False
        self.k = 0
        self.cov = {}

    def cover(self, key):
        self.cov[key] = self.cov.get(key, 0) + 1

    def rated(self, d):
        return self.ctx["rated"][(d["level"], self.tf)]

    def running(self, d):
        return d["status"] == "ok" and d["repair"] is None and d["gen_on"] and not self.field_paused

    def tick(self, demand, cooling):
        D, life_max = self.ctx["D"], self.ctx["life_max"]
        k = self.k
        # step 1: due repairs complete; life refilled -> life carry segment restarts (heat/heat carry kept)
        for d in self.devs:
            if d["repair"] and d["repair"][1] <= k:
                kind = d["repair"][0]
                d["life"], d["status"], d["repair"], d["cl"] = life_max, "ok", None, 0
                if kind == "thermal":
                    d["gen_on"] = False
                L = self.led[d["id"]]
                L.update(w_exact=Q(0), w_int=0, w_extra=0, w_floor=0, seg=L["seg"] + 1)
                self.cover("repair_complete_" + kind)
        run = [d for d in self.devs if self.running(d)]
        cap = sum(self.rated(d) for d in run)
        pg = min(cap, demand)
        alloc = apportion(pg, [(d["id"], self.rated(d)) for d in run])
        check(sum(alloc.values()) == pg, "apportion sum")
        for d in self.devs:
            L = self.led[d["id"]]
            out = alloc.get(d["id"], 0)
            r = self.rated(d)
            check(out <= r, "out exceeds rated")
            if out == 0:
                self.cover("out_zero")
            elif out == r:
                self.cover("out_full")
            elif out * 1000 < r:
                self.cover("out_small_lt_0.1pct")
            hc = self.ctx["heat"][d["level"]]
            a, d["ch"] = step(hc, out, r, d["ch"], D)
            w, d["cl"] = step(1000, out, r, d["cl"], D)
            L["h_exact"] += Q(hc * out, r)
            L["w_exact"] += Q(1000 * out, r)
            L["h_int"] += a
            L["w_int"] += w
            raw = d["heat"] + a
            d["heat"] = min(HEAT_CAP, raw)          # U-03: clamp after add, before cooling
            if raw > HEAT_CAP:
                L["h_clamp"] += raw - HEAT_CAP
                self.cover("heat_clamp")
            c = min(d["heat"], cooling[d["id"]])
            d["heat"] -= c
            L["h_cool"] += c
            extra = EXTRA_WEAR if d["heat"] > HEAT_LIMIT else 0
            if extra:
                self.cover("overheat_extra")
            L["w_extra"] += extra
            nl = d["life"] - w - extra
            if nl < 0:
                L["w_floor"] += -nl
                nl = 0
                self.cover("life_floor_clamp")
            if nl == 0 and d["life"] > 0 and d["status"] == "ok":
                d["status"] = "heat_broken" if d["heat"] > HEAT_LIMIT else "normal_expired"
                self.cover("expire_" + d["status"])
            d["life"] = nl
        self.k += 1
        self.verify()

    def verify(self):
        D, life_max = self.ctx["D"], self.ctx["life_max"]
        for d in self.devs:
            L = self.led[d["id"]]
            # exact identities (heat: device lifetime; life: since creation or last repair refill)
            check(L["h_int"] + Q(d["ch"], D) == L["h_exact"], "heat carry identity")
            check(L["w_int"] + Q(d["cl"], D) == L["w_exact"], "life carry identity")
            check(0 <= L["h_exact"] - L["h_int"] < 1, "heat error bound")
            check(0 <= L["w_exact"] - L["w_int"] < 1, "life error bound")
            check(d["heat"] == L["h_start"] + L["h_int"] - L["h_clamp"] - L["h_cool"], "heat reconciliation")
            check(d["life"] == life_max - L["w_int"] - L["w_extra"] + L["w_floor"], "life reconciliation")
            check(0 <= d["ch"] < D and 0 <= d["cl"] < D, "carry range")

    # commands (between ticks); each asserts upgrade/move/tech never touch heat/life/carry
    def snapshot(self, d):
        return (d["heat"], d["life"], d["ch"], d["cl"])

    def cmd(self, rng):
        op = rng.choice(["upgrade", "upgrade", "research", "move", "toggle", "field", "repair", "repair",
                         "cancel", "none", "none", "none"])
        d = rng.choice(self.devs)
        before = self.snapshot(d)
        if op == "upgrade" and d["status"] == "ok" and d["repair"] is None and d["level"] < 2:
            d["level"] += 1
            self.cover("upgrade_L%d" % d["level"])
        elif op == "research" and self.tf == 1:
            self.tf = self.ctx["tfs"][-1]
            self.cover("research_T5-01")
        elif op == "move":
            self.cover("move")              # position is not modelled; state must be kept as a whole
        elif op == "toggle":
            d["gen_on"] = not d["gen_on"]
            self.cover("toggle_gen_on")
        elif op == "field":
            self.field_paused = not self.field_paused
            self.cover("field_pause_toggle")
        elif op == "repair" and d["status"] != "ok" and d["repair"] is None:
            kind = "normal" if d["status"] == "normal_expired" else "thermal"
            d["repair"] = (kind, self.k + (5 if kind == "normal" else 10))
            self.cover("repair_start_" + kind)
        elif op == "cancel" and d["repair"] is not None:
            d["repair"] = None
            d["gen_on"] = False
            self.cover("repair_cancel")
        check(self.snapshot(d) == before, "command changed heat/life/carry: " + op)

    def save_reload(self):
        text = to_json(self.devs, self.tf, self.k)
        devs, tf, k = from_json(text, self.ctx["D"], self.ctx["life_max"])
        check(to_json(devs, tf, k) == text, "save/reload not byte-stable")
        self.devs, self.tf, self.k = devs, tf, k
        self.cover("save_reload")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--content", required=True)
    ap.add_argument("--output", required=True)
    ap.add_argument("--sequences", type=int, default=300)
    ap.add_argument("--ticks", type=int, default=600)
    a = ap.parse_args()
    rated, heat, life_max, tfs = compile_g6(a.content)
    ratings = sorted(set(rated.values()))
    D = lcm(*ratings)
    ctx = dict(rated=rated, heat=heat, life_max=life_max, tfs=tfs, D=D)
    rep = dict(scope="Author arithmetic/state-model check for FT-02 v1.0.1 R1; not product code, not independent test",
               inputs={n: sha(os.path.join(a.content, n)) for n in ("buildings.json", "technology.json")},
               script_sha256=sha(__file__),
               g6_rated_mE={"L%d x%s" % (lv, tf): v for (lv, tf), v in sorted(rated.items())},
               g6_heat_mH_full_output=heat, g6_life_max_ms=life_max, D=D)
    check(D == 340340000, "D differs from PM candidate")
    check(all(D % r == 0 for r in ratings), "rating does not divide D")

    # 1. PM counterexample: old algorithm vs fixed denominator
    seq = [(140000, 139), (182000, 42)]
    co, cn, so, sn, ex = 0, 0, 0, 0, Q(0)
    for r, o in seq:
        x, co = old_step(1000, o, r, co)
        y, cn = step(1000, o, r, cn, D)
        so, sn, ex = so + x, sn + y, ex + Q(1000 * o, r)
    rep["counterexample"] = dict(exact_ms=str(ex), old_int=so, old_error=str(ex - so), old_violates=ex - so >= 1,
                                 new_int=sn, new_carry=cn, new_error=str(ex - sn),
                                 new_identity=sn + Q(cn, D) == ex)
    check(ex - so >= 1 and 0 <= ex - sn < 1 and sn + Q(cn, D) == ex, "counterexample")

    # 2. replay of the PM 40000-step candidate check with the PM seed and structure
    pm_ratings = [140000, 182000, 238000, 154000, 200200, 261800]  # PM list order matters for rng.choice
    check(sorted(pm_ratings) == ratings, "PM rating list differs from compiled content")
    rng = random.Random(20261014)
    mx, n2 = 0, 0
    for coef in (1000, 6000, 7500, 9600):
        fr, integer, res = Q(0), 0, 0
        for _ in range(10000):
            r = rng.choice(pm_ratings)
            o = rng.randrange(r + 1)
            num = coef * o * (D // r) + res
            mx = max(mx, num)
            x, res = step(coef, o, r, res, D)
            integer += x
            fr += Q(coef * o, r)
            check(fr - integer == Q(res, D) and 0 <= fr - integer < 1, "pm replay")
            n2 += 1
    rep["pm_replay"] = dict(steps=n2, max_numerator=mx, equals_pm_reported=mx == 3267296925600)
    check(mx == 3267296925600, "PM replay max numerator differs")

    # 3. edge outputs at every rating/coefficient, extreme carries
    coefs = sorted(set(heat.values()) | {1000})
    n3 = 0
    for r in ratings:
        for c in coefs:
            for o in (0, 1, 2, r // 2, r - 1, r):
                for carry in (0, 1, D // 2, D - 1):
                    x, nc = step(c, o, r, carry, D)
                    check(x + Q(nc, D) == Q(c * o, r) + Q(carry, D), "edge identity")
                    if o == 0:
                        check(x == 0 and nc == carry, "zero output must not wear")
                    if o == r:
                        check(x == c and nc == carry, "full output exact")
                    n3 += 1
    rep["edge_cases"] = n3

    # 4. every ordered rating switch, with worst-case carries and long alternation
    rng = random.Random(4)
    n4 = 0
    for r1 in ratings:
        for r2 in ratings:
            for c in coefs:
                car, integer, fr = D - 1, 0, Q(D - 1, D)
                for t in range(200):
                    r = r1 if t % 2 == 0 else r2
                    o = rng.choice([0, 1, rng.randrange(r + 1), r - 1, r])
                    x, car = step(c, o, r, car, D)
                    integer += x
                    fr += Q(c * o, r)
                    check(fr - integer == Q(car, D) and 0 <= fr - integer < 1, "switch")
                    n4 += 1
    rep["rating_switch_steps"] = n4

    # 5. bounds and illegal inputs
    cmax = max(coefs)
    bound = cmax * D + (D - 1)
    rep["int64_bound"] = dict(max_coef=cmax, max_numerator_bound=bound, int64_max=I63,
                              headroom_factor=I63 // bound, k_max=D // min(ratings))
    check(bound < I63, "int64 bound")
    illegal = 0
    for args in [(1000, 1, 140000, D), (1000, 1, 140000, -1), (1000, 140001, 140000, 0), (1000, 1, 141000, 0)]:
        try:
            step(*args, D)
        except ValueError:
            illegal += 1
    rep["illegal_step_rejected"] = illegal
    check(illegal == 4, "illegal step accepted")
    bad_loads = 0
    base_text = to_json([new_dev(1, life_max)], Q(1), 0)
    for bad in ('-1', str(D), str(D + 1), '1.5', '"5"', 'true', 'null', str(F53 + 2)):
        t = base_text.replace(',0,0]]', ',0,' + bad + ']]')
        assert t != base_text
        try:
            from_json(t, D, life_max)
        except (ValueError, TypeError):
            bad_loads += 1
    rep["illegal_carry_load_rejected"] = dict(cases=8, rejected=bad_loads)
    check(bad_loads == 8, "illegal carry load accepted")

    # 6. random device sequences: multi-unit apportion, upgrade+tech, pause, move, repair,
    #    overheat extra wear, heat clamp, life floor, save/reload; full ledger reconciliation each tick
    cov = {}
    n6 = 0
    for s in range(a.sequences):
        rng = random.Random(1000 + s)
        w = World(rng.choice([1, 2, 3, 4]), ctx)
        for d in w.devs:  # a loaded save may hold any legal heat; covers the 1 000 000 mH clamp
            if rng.random() < 0.25:
                d["heat"] = w.led[d["id"]]["h_start"] = rng.choice([HEAT_LIMIT, HEAT_CAP - 20000, HEAT_CAP])
        regime = {}
        for t in range(a.ticks):
            if t % 40 == 0:
                regime = {d["id"]: rng.choice([0, 0, 3000, 8000, 12000, 30000]) for d in w.devs}
            if rng.random() < 0.08:
                w.cmd(rng)
            if rng.random() < 0.05:
                w.save_reload()
            demand = rng.choice([0, 1, 7, rng.randrange(1, 900000), 10 ** 7])
            w.tick(demand, regime)
            n6 += 1
        for k_, v in w.cov.items():
            cov[k_] = cov.get(k_, 0) + v
    rep["random_sequences"] = dict(sequences=a.sequences, ticks_each=a.ticks, world_ticks=n6, coverage=dict(sorted(cov.items())))
    for key in ("upgrade_L1", "upgrade_L2", "research_T5-01", "heat_clamp", "overheat_extra", "life_floor_clamp",
                "expire_normal_expired", "expire_heat_broken", "repair_complete_normal", "repair_complete_thermal",
                "repair_cancel", "save_reload", "out_small_lt_0.1pct", "out_full", "out_zero", "field_pause_toggle"):
        check(cov.get(key, 0) > 0, "coverage missing " + key)

    # 7. online (save+reload after every tick) vs batch (one save at the end): same command/tick script
    rng = random.Random(77)
    script = []
    for t in range(3600):
        script.append(("cmd", rng.random()) if rng.random() < 0.02 else ("tick", rng.choice([0, 5, 123456, 10 ** 7])))
    hashes = []
    for mode in ("online_save_each_tick", "batch_3600"):
        w = World(3, ctx)
        crng = random.Random(5)
        for kind, v in script:
            if kind == "cmd":
                w.cmd(crng)
            else:
                w.tick(v, {1: 4000, 2: 0, 3: 9000})
                if mode == "online_save_each_tick":
                    w.save_reload()
        w.save_reload()
        hashes.append(state_hash(w.devs, w.tf, w.k))
    rep["online_vs_batch"] = dict(hashes=hashes, equal=hashes[0] == hashes[1])
    check(hashes[0] == hashes[1], "online vs batch hash")

    rep["failures"] = FAIL
    rep["ok"] = not FAIL
    with open(a.output, "w", encoding="utf-8") as f:
        json.dump(rep, f, ensure_ascii=False, indent=1)
        f.write("\n")
    print(json.dumps(dict(ok=rep["ok"], failures=len(FAIL), D=D, world_ticks=n6, output=a.output)))
    raise SystemExit(0 if rep["ok"] else 1)


if __name__ == "__main__":
    main()
