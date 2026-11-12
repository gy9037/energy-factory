#!/usr/bin/env python3
"""Batch8: edge-row ink on the batch-7 PNGs (before) for the listed r3s4 variants, at the batch-7 clip edge
(= the b8 clip MarginContainer rect from the headless probe3, which is where the b7 ScrollContainer ended).
Usage: python3 b2_before_ink.py PROBE3_JSON SUITE_B7 OUT_JSON"""
import json, os, sys
from PIL import Image
P3, B7, OUT = sys.argv[1:4]
def ink(path, x0, x1, y):
    im = Image.open(path).convert("L")
    px = [im.getpixel((x, y)) for x in range(int(x0), min(int(x1), im.size[0]))]
    return sum(1 for a, b in zip(px, px[1:]) if abs(a - b) > 51)
want = {"LAY-01": ["1280@100", "1920@100", "1920@125", "1920@150"], "LAY-04": ["1280@100", "1920@100", "1920@125", "1920@150"],
        "FLOW-CANCEL-REPAIR": ["1920@150", "1280@100"]}
rows = []
for r in json.load(open(P3)):
    page, w, pct = r["pv"].split("@")
    if pct and w + "@" + pct not in want.get(page, []):
        continue
    for a in r["areas"]:
        x, y, cw, ch = a["clip"]
        for theme in ["day", "night"]:
            win = "1280x720" if w == "1280" else "1920x1080"
            png = os.path.join(B7, "jobs", "r3s4-shot-%s-%s" % (w, theme), "screens", "%s-%s-%s-%s.png" % (page, win, pct, theme))
            if os.path.exists(png):
                rows.append({"variant": "%s %s@%s %s" % (page, w, pct, theme), "area": a["name"], "b7_clip_bottom": y + ch,
                             "before_ink": ink(png, x + 2, x + cw - 14, int(y + ch) - 1), "png": png})
json.dump(rows, open(OUT, "w"), ensure_ascii=False, indent=1)
for r in rows: print(r["variant"], r["area"][:12], r["b7_clip_bottom"], r["before_ink"])
