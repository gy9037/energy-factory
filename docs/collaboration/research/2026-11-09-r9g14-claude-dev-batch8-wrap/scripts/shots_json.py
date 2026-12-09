#!/usr/bin/env python3
"""Batch6: list every PNG of a suite run with page/window/scale/theme parsed from the file name and sha256 recomputed.
Usage: python3 -I shots_json.py SUITE_DIR OUT_JSON"""
import hashlib, json, os, re, sys
S, OUT = sys.argv[1], sys.argv[2]
R3 = re.compile(r'^(?P<page>.+)-(?P<w>\d+x\d+)-(?P<s>\d+)-(?P<t>day|night)\.png$')
A1 = re.compile(r'^a1-(?P<w>\d+x\d+)@(?P<s>\d+)-(?P<state>.+)\.png$')
MX = re.compile(r'^(?P<w>\d+x\d+)-(?P<s>\d+)-(?P<t>day|night)-(?P<state>.+)\.png$')
ZV = re.compile(r'^(?P<page>ZH-.+)-(?P<w>\d+x\d+)-(?P<s>\d+)-(?P<v>long|short)\.png$')
FR = re.compile(r'^firstrun-(?P<w>\d+x\d+)-(?P<state>.+)\.png$')
rows = []
for d, _, fs in os.walk(os.path.join(S, "jobs")):
    for f in sorted(fs):
        if not f.endswith(".png"): continue
        p = os.path.join(d, f); job = os.path.relpath(p, os.path.join(S, "jobs")).split(os.sep)[0]
        r = {"job": job, "page": None, "window": None, "scale": None, "theme": None}
        m = R3.match(f) if job.startswith(("r3s1", "r3s4", "r3s5")) else None
        if m: r.update(page=m["page"], window=m["w"], scale=int(m["s"]), theme=m["t"])
        elif (m := A1.match(f)): r.update(page="A1-" + m["state"], window=m["w"], scale=int(m["s"]), theme="day")
        elif (m := MX.match(f)): r.update(page="12SLOT-" + m["state"], window=m["w"], scale=int(m["s"]), theme=m["t"])
        elif (m := ZV.match(f)): r.update(page=m["page"] + "-" + m["v"], window=m["w"], scale=int(m["s"]), theme="n/a (variant long/short)")
        elif (m := FR.match(f)): r.update(page="FIRSTRUN-" + m["state"], window=m["w"], scale=100, theme="day")
        r["path"] = p; r["sha256"] = hashlib.sha256(open(p, "rb").read()).hexdigest()
        rows.append(r)
rows.sort(key=lambda r: (r["job"], r["path"]))
json.dump(rows, open(OUT, "w"), ensure_ascii=False, indent=1)
print(len(rows), "unparsed", sum(1 for r in rows if r["page"] is None))
