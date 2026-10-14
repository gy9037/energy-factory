import hashlib, json, os, re, sys

# usage: summ.py <ev dir>
# 1) probes/COMPARE.txt: the reviewer's counterexample fields, old vs new
# 2) mutants/SUMMARY.txt and revert/SUMMARY.txt: rc/summary, -/+ lines, first FAIL lines
# 3) INDEX-SHA256SUMS.txt over every file in ev
EV = sys.argv[1]


def sha(p):
    return hashlib.sha256(open(p, "rb").read()).hexdigest()


def pick(d):
    r = d["retried_report"]
    n = d["normal_report"]
    a = d["anchor_bound"]
    return [
        ("normal: after.report_new", n["after"]["report_new"]),
        ("normal: after state/t", [n["after"]["state"], n["after"]["t"]]),
        ("retry: halted attempt state/published_t/pending_t/report_new",
         [r["after_attempt"]["state"], r["after_attempt"]["published_t"], r["after_attempt"]["pending_t"], r["after_attempt"]["report_new"]]),
        ("retry: retry() ok", r["retry"].get("ok")),
        ("retry: after state/t/catchup/last_report.ticks", [r["after"]["state"], r["after"]["t"], r["after"]["catchup"], (r["after"]["last_report"] or {}).get("ticks")]),
        ("retry: after.report_new", r["after"]["report_new"]),
        ("retry: after World.validate", r["after"]["world_problems"]),
        ("anchor: before state/t/anchor/problems", [a["before"]["state"], a["before"]["t"], a["before"]["anchor"], a["before"]["world_problems"]]),
        ("anchor: after state/t/anchor/ckpt_t", [a["after"]["state"], a["after"]["t"], a["after"]["anchor"], a["after"]["ckpt_t"]]),
        ("anchor: after World.validate", a["after"]["world_problems"]),
    ]


out = ["# reviewer probe (session_probes.gd, data root moved to scratch): field  | old e9aaa27 | new 0726aa2"]
po = os.path.join(EV, "probes", "old.json")
pn = os.path.join(EV, "probes", "new.json")
if os.path.exists(po) and os.path.exists(pn):
    old = pick(json.load(open(po)))
    new = pick(json.load(open(pn)))
    for (k, vo), (_, vn) in zip(old, new):
        out.append("%s | %s | %s%s" % (k, json.dumps(vo, ensure_ascii=False), json.dumps(vn, ensure_ascii=False), "" if vo == vn else "   <- differs"))
else:
    out.append("MISSING probe json")
open(os.path.join(EV, "probes", "COMPARE.txt"), "w").write("\n".join(out) + "\n")
print("\n".join(out))


def summarize(sub, tags):
    res = []
    for tag in tags:
        lp = os.path.join(EV, sub, tag + ".log")
        if not os.path.exists(lp):
            res.append("%s  (no log)" % tag)
            continue
        log = open(lp).read().splitlines()
        summ = [x for x in log if re.match(r"^FT0[34]_(MODEL|UI|SESSION) ", x)]
        fails = [x for x in log if x.startswith("FAIL")]
        dp = os.path.join(EV, sub, tag + ".diff")
        pm = ""
        if os.path.exists(dp):
            diff = open(dp).read().splitlines()
            plus = sum(1 for x in diff if x.startswith("+") and not x.startswith("+++"))
            minus = sum(1 for x in diff if x.startswith("-") and not x.startswith("---"))
            pm = "(-%d +%d lines)  " % (minus, plus)
        res.append("%s  %s%s" % (tag, pm, summ[-1] if summ else "NO SUMMARY LINE"))
        for f in fails[:4]:
            res.append("    " + f[:240])
        if len(fails) > 4:
            res.append("    ... %d more FAIL lines" % (len(fails) - 4))
    return res


mt = [l.split()[0].replace(".py", "") + l.split()[2] for l in open(os.path.join(EV, "drivers", "mutlist.txt")) if l.strip()]
ms = summarize("mutants", mt)
open(os.path.join(EV, "mutants", "SUMMARY.txt"), "w").write("\n".join(ms) + "\n")
rs = summarize("revert", ["old-product-old-runner", "old-product-new-runner"])
open(os.path.join(EV, "revert", "SUMMARY.txt"), "w").write("\n".join(rs) + "\n")
print("\n".join(rs))
print("\n".join(ms))

idx = []
for root, _, fs in os.walk(EV):
    for f in fs:
        p = os.path.join(root, f)
        r = os.path.relpath(p, EV)
        if r == "INDEX-SHA256SUMS.txt":
            continue
        idx.append("%s  %s" % (sha(p), r))
idx.sort(key=lambda x: x.split("  ", 1)[1])
open(os.path.join(EV, "INDEX-SHA256SUMS.txt"), "w").write("\n".join(idx) + "\n")
print("index entries:", len(idx))
