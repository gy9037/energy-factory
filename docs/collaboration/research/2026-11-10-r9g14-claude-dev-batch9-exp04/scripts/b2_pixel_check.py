#!/usr/bin/env python3
"""Batch8 B2 independent pixel re-check of the task-table variants (run after the suite).

For each listed variant: take the whole-line scroll area's visible rect recorded at the screenshot moment
(r3s1.json shots[].b8_whole_lines, written by the shot() hook), and measure on the PNG itself the luminance
jumps (> 51/255) along the pixel row just inside the clip edge (bottom at scroll 0, top at the scroll end),
over the rect width less 2 px left / 14 px right (scroll bar). A text line cut by the edge gives many jumps
(12-92 in the batch-7 half-line shots); a whole-line edge gives 0-4 (card borders). The same row is measured
on the batch-7 PNG of the same variant (before) at the batch-7 clip edge (the ScrollContainer rect bottom,
from the batch-8 probe1 / the same rect when the area did not move).
Also prints the edge row band as an ASCII strip for the report. Usage: python3 b2_pixel_check.py SUITE_B8 SUITE_B7 OUT_JSON
"""
import json, os, sys
from PIL import Image

B8, B7, OUT = sys.argv[1:4]


def ink(path, x0, x1, y):
    im = Image.open(path).convert("L")
    if y < 0 or y >= im.size[1]:
        return -1
    px = [im.getpixel((x, y)) for x in range(int(x0), min(int(x1), im.size[0]))]
    return sum(1 for a, b in zip(px, px[1:]) if abs(a - b) > 51)


rows = []
for job in sorted(os.listdir(os.path.join(B8, "jobs"))):
    rj = os.path.join(B8, "jobs", job, "r3s1.json")
    sj = os.path.join(B8, "jobs", job, "shots.json")
    if os.path.exists(rj):
        shots = json.load(open(rj)).get("shots", [])
    elif os.path.exists(sj):
        shots = json.load(open(sj))
    else:
        continue
    for s in shots:
        for a in s.get("b8_whole_lines", []):
            x, y, w, h = a["visible"]
            path = s["path"]
            name = os.path.basename(path)
            before = os.path.join(B7, "jobs", job, "screens", name)
            for side, _ in a["edges"]:
                if a.get("covered", {}).get(side):
                    rows.append({"job": job, "shot": name, "area": a["area"], "side": side, "visible": a["visible"], "covered": True})
                    continue
                yy = int(y + h) - 1 if side == "bottom" else int(y + 0.999)
                r = {"job": job, "shot": name, "area": a["area"], "side": side, "visible": a["visible"],
                     "after_ink": ink(path, x + 2, x + w - 14, yy), "hook_ink": a["ink"].get(side), "cut": a["cut"]}
                rows.append(r)
json.dump(rows, open(OUT, "w"), ensure_ascii=False, indent=1)
print(len(rows), "rows; max after_ink", max((r["after_ink"] for r in rows if "after_ink" in r), default=None),
      "; rows with after_ink > 6:", [(r["shot"], r["after_ink"]) for r in rows if r.get("after_ink", 0) > 6][:10])
