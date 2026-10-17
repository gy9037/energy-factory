#!/usr/bin/env python3
"""FT-07 A01 exact reference (kickoff checklist v0.2 @ b697872, §4.1/§4.2).

Independent of src/formal/model/layout.gd: Python big integers and the direct formulas
  refund_C = paid_C * life_ms // (10 * lmax_ms)        (healthy generator)
  final_uC = coins_uC - net_C * 10^6                    (one net transaction)
instead of the quotient/remainder decomposition the GDScript uses. Kind roles and lives are read
from the content dir's buildings.json, not from the catalog.

Writes the case file read by tests/formal/ft07_model_runner.gd (--cases=). Every integer is a
canonical decimal string so that values above 2^53 survive JSON. Row fields are typed:
{"i": "<int>"} int, {"f": <float>} float, {"s": "<str>"} string, {"n": true} null; an absent
key is a missing field.

Usage: ft07_a01_ref.py <content_dir> <out.json> [seed]
"""
import hashlib
import json
import random
import sys
from pathlib import Path

I64MAX = 2**63 - 1
I64MIN = -2**63
U = 10**6
JMAX = 2**53 - 1
Q_MAX, R_MAX = divmod(I64MAX, U)
STATUSES = ["ok", "normal_expired", "heat_broken"]
# §4.2 content bounds: 936 cells, single refund <= floor((2^53-1)/10), purchase <= 6800 C.
R_BOUND = 936 * (JMAX // 10)
B_BOUND = 936 * 6800


def is_int(v):
    return type(v) is int


def refund(kinds, row):
    """(ok, C, err). Validation order: kind, paid_C, then (generators only) status, life_ms."""
    k = row.get("kind")
    if not (isinstance(k, str) and k in kinds):
        return (False, 0, "kind")
    p = row.get("paid_C")
    if not is_int(p) or p < 0 or p > JMAX:
        return (False, 0, "paid_C")
    role, life_s = kinds[k]
    if role != "generator":
        return (True, p // 10, "")
    st = row.get("status")
    if not (isinstance(st, str) and st in STATUSES):
        return (False, 0, "status")
    if st != "ok":
        return (True, 0, "")
    lmax = life_s * 1000
    life = row.get("life_ms")
    if not is_int(life) or life < 0 or life > lmax:
        return (False, 0, "life_ms")
    return (True, p * life // (10 * lmax), "")


def funding(c, net):
    """(ok, reason, short_C, est_uC). Decided by the exact final balance only."""
    final = c - net * U
    if final < 0:
        short = (-final + U - 1) // U
        if short > I64MAX:  # beyond the content bounds: the shortfall itself is not an int64
            return (False, "AMOUNT_RANGE", 0, None)
        return (False, "COINS_SHORT", short, None)
    if final > I64MAX:
        return (False, "AMOUNT_RANGE", 0, None)
    return (True, None, 0, final)


def sum_c(values):
    s = 0
    for v in values:
        if not is_int(v) or v < 0 or s + v > I64MAX:
            return (False, 0)
        s += v
    return (True, s)


def enc(v):
    if v is None:
        return {"n": True}
    if isinstance(v, bool):
        raise ValueError("bool not used")
    if is_int(v):
        return {"i": str(v)}
    if isinstance(v, float):
        return {"f": v}
    return {"s": v}


MISSING = object()


def main():
    content = Path(sys.argv[1])
    out = Path(sys.argv[2])
    seed = int(sys.argv[3]) if len(sys.argv) > 3 else 20261017
    rng = random.Random(seed)
    bfile = content / "buildings.json"
    raw = bfile.read_bytes()
    kinds = {}
    for b in json.loads(raw)["buildings"]:
        life = (b.get("maintenance") or {}).get("life_running_s")
        kinds[b["id"]] = (b["role"], life)
    gens = sorted(k for k, v in kinds.items() if v[0] == "generator")
    others = sorted(k for k, v in kinds.items() if v[0] != "generator")
    price = {b["id"]: b["purchase_C"] for b in json.loads(raw)["buildings"]}

    refunds = []

    def add_row(tag, **fields):
        row = {k: v for k, v in fields.items() if v is not MISSING}
        ok, c, err = refund(kinds, row)
        refunds.append({"tag": tag, "row": {k: enc(v) for k, v in row.items()},
                        "want": {"ok": ok, "C": str(c), "err": err}})

    # generators: paid edges x life edges x status
    for k in gens:
        L = kinds[k][1] * 1000
        D = 10 * L
        p_edges = sorted({0, 1, 9, 10, 11, D - 1, D, D + 1, 2 * D - 1, 2 * D, price[k], 7 * price[k],
                          JMAX - 1, JMAX, JMAX // 3, (JMAX // D) * D, (JMAX // D) * D - 1})
        l_edges = sorted({0, 1, L // 2, L // 3, L - 1, L})
        for p in p_edges:
            for life in l_edges:
                for st in STATUSES:
                    add_row("g-edge", kind=k, paid_C=p, status=st, life_ms=life)
    # non-generators: paid edges; life/status fields are ignored whatever they hold
    for k in others:
        for p in sorted({0, 1, 9, 10, 11, 19, price[k], JMAX - 1, JMAX}):
            add_row("non-g", kind=k, paid_C=p, status=None, life_ms=None)
        add_row("non-g-garbage-gen-cols", kind=k, paid_C=price[k], status="bogus", life_ms=-5)
        add_row("non-g-missing-gen-cols", kind=k, paid_C=price[k])
    # invalid rows (never clamped)
    g, n = "G1", "S1"
    L1 = kinds[g][1] * 1000
    for bad in [MISSING, None, "G9", "", 7]:
        add_row("bad-kind", kind=bad, paid_C=360, status="ok", life_ms=L1)
    for kk in [g, n]:
        for bad in [MISSING, None, -1, JMAX + 1, I64MAX, 360.0, "360"]:
            add_row("bad-paid", kind=kk, paid_C=bad, status="ok", life_ms=L1)
    for bad in [MISSING, None, "OK", "broken", 1]:
        add_row("bad-status", kind=g, paid_C=360, status=bad, life_ms=L1)
    for bad in [MISSING, None, -1, L1 + 1, I64MAX, 1.5, "600000"]:
        add_row("bad-life", kind=g, paid_C=360, status="ok", life_ms=bad)
        add_row("bad-life-broken-ignored", kind=g, paid_C=360, status="normal_expired", life_ms=bad)
    # random generators: log-uniform paid, uniform life
    for _ in range(1500):
        k = rng.choice(gens)
        L = kinds[k][1] * 1000
        p = rng.randint(0, 2 ** rng.randint(0, 53) - 1)
        life = rng.randint(0, L)
        st = rng.choice(STATUSES + ["ok", "ok"])
        add_row("g-random", kind=k, paid_C=p, status=st, life_ms=life)

    fund = []

    def add_f(tag, c, net):
        assert I64MIN <= c <= I64MAX and I64MIN <= net <= I64MAX
        ok, reason, short, est = funding(c, net)
        fund.append({"tag": tag, "coins_uC": str(c), "net_C": str(net),
                     "want": {"ok": ok, "reason": reason, "short_C": str(short),
                              "est_coins_uC": None if est is None else str(est)}})

    c_edges = sorted({I64MIN, I64MIN + 1, I64MIN + U - 1, -U - 1, -U, -U + 1, -1, 0, 1, U - 1, U, U + 1,
                      13_500_000, 14_000_000, 14_000_001, 20 * U, 10 * U,
                      (Q_MAX - 1) * U + 999_999, Q_MAX * U - 1, Q_MAX * U, Q_MAX * U + R_MAX - 1,
                      I64MAX - 1, I64MAX})
    n_edges = sorted({I64MIN, -I64MAX, -R_BOUND, -(JMAX // 10), -9223372036855, -9223372036854,
                      -Q_MAX - 1, -U, -36, -1, 0, 1, 14, 50, B_BOUND, Q_MAX, Q_MAX + 1, 9223372036855,
                      9223372036856, I64MAX})
    for c in c_edges:
        for net in n_edges:
            add_f("edge-x-edge", c, net)
    # targeted: net chosen so that q - net hits -1, 0, Q_MAX, Q_MAX + 1 exactly
    for _ in range(300):
        c = rng.randint(I64MIN, I64MAX)
        q = c // U
        for qa in (-1, 0, 1, Q_MAX - 1, Q_MAX, Q_MAX + 1):
            net = q - qa
            if I64MIN <= net <= I64MAX:
                add_f("boundary-qa", c, net)
    # random within the content bounds and across int64
    for _ in range(1500):
        c = rng.choice([rng.randint(I64MIN, I64MAX), rng.randint(-10**12, 10**12),
                        rng.randint(I64MAX - 10**13, I64MAX), rng.randint(I64MIN, I64MIN + 10**13)])
        net = rng.choice([rng.randint(-R_BOUND, B_BOUND), rng.randint(-10**7, B_BOUND),
                          rng.randint(I64MIN, I64MAX), rng.randint(-10**13, 10**13)])
        add_f("random", c, net)

    sums = []

    def add_s(tag, values):
        ok, v = sum_c(values)
        sums.append({"tag": tag, "values": [enc(x) for x in values], "want": {"ok": ok, "v": str(v)}})

    add_s("empty", [])
    add_s("one-max", [I64MAX])
    add_s("max-plus-1", [I64MAX, 1])
    add_s("max-plus-0", [I64MAX, 0])
    add_s("halves", [I64MAX // 2, I64MAX // 2 + 1])
    add_s("halves-over", [I64MAX // 2 + 1, I64MAX // 2 + 1])
    add_s("negative", [5, -1, 3])
    add_s("float", [5, 1.0])
    add_s("string", [5, "1"])
    add_s("null", [None])
    add_s("R-bound-936", [JMAX // 10] * 936)
    add_s("B-bound-936", [6800] * 936)
    for _ in range(200):
        size = rng.randint(0, 40)
        hi = rng.choice([100, 10**6, JMAX // 10, I64MAX // 8, I64MAX // 2])
        add_s("random", [rng.randint(0, hi) for _ in range(size)])

    doc = {"reference": "tests/formal/ft07_a01_ref.py", "baseline": "docs/FT-07-kickoff-checklist.md@b697872 §4",
           "seed": seed, "buildings_json_sha256": hashlib.sha256(raw).hexdigest(),
           "kinds": {k: {"role": v[0], "life_running_s": v[1]} for k, v in sorted(kinds.items())},
           "counts": {"refund": len(refunds), "funding": len(fund), "sum": len(sums)},
           "refund": refunds, "funding": fund, "sum": sums}
    out.write_text(json.dumps(doc, ensure_ascii=False, separators=(",", ":")) + "\n")
    print(json.dumps(doc["counts"]))


if __name__ == "__main__":
    main()
