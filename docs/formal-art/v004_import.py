#!/usr/bin/env python3
"""M1 art import: copy the FT09 B01 + B02 v004 map sources the formal game draws into
assets/formal/art-v004/, write their Godot .import settings, generate the geometry table
src/formal/ui/art_v004.gd and the import record docs/formal-art/v004-import-record.json.

Only B01/B02 v004 (user style-confirmed per the M1 checklist) are read. B03 field components and
B04 state motion are not imported. Every copied file must match both the batch SHA256SUMS and the
asset sha256 in resource-entries.json, and every map footprint must equal the FT-01 rotation of
content/buildings.json footprint_r0 (r90: (x,y) -> (h-1-y, x), normalised); otherwise it stops.

usage: python3 -B docs/formal-art/v004_import.py <research art dir> [--check]
  --check: verify the committed copies, .gd table and record against the sources; write nothing.
"""
import hashlib
import json
import os
import sys

WT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
BATCHES = [
    ("B01", "2026-10-14-ft09-b01-early-eight-v004"),
    ("B02", "2026-10-14-ft09-b02-remaining-fourteen-v004"),
]
# Only what the M1 field view draws. B01 package entries (FT09-B01-*).
STATES = ["paused", "overheat", "normal-expired", "heat-broken", "repairing"]
TERRAIN = ["meadow-floor", "land-grid-corners", "grass-cluster", "rock-outcrop", "rock-fringe",
           "land-purchase-overlay"]
THEMES = ["day", "night"]
DST = "assets/formal/art-v004"
GD = "src/formal/ui/art_v004.gd"
RECORD = "docs/formal-art/v004-import-record.json"
SVG_SCALE = "2.0"

IMPORT_TEMPLATE = """[remap]

importer="texture"
type="CompressedTexture2D"

[params]

compress/mode=0
compress/high_quality=false
compress/lossy_quality=0.7
compress/uastc_level=0
compress/rdo_quality_loss=0.0
compress/hdr_compression=1
compress/normal_map=0
compress/channel_pack=0
mipmaps/generate=true
mipmaps/limit=-1
roughness/mode=0
roughness/src_normal=""
process/channel_remap/red=0
process/channel_remap/green=1
process/channel_remap/blue=2
process/channel_remap/alpha=3
process/fix_alpha_border=true
process/premult_alpha=false
process/normal_map_invert_y=false
process/hdr_as_srgb=false
process/hdr_clamp_exposure=false
process/size_limit=0
detect_3d/compress_to=1
svg/scale=%s
editor/scale_with_editor_scale=false
editor/convert_colors_with_editor_theme=false
""" % SVG_SCALE


def sha(p):
    with open(p, "rb") as f:
        return hashlib.sha256(f.read()).hexdigest()


def die(msg):
    print("FAIL:", msg)
    sys.exit(1)


def norm(cells):
    mx = min(c[0] for c in cells)
    my = min(c[1] for c in cells)
    return sorted([(c[0] - mx, c[1] - my) for c in cells], key=lambda p: (p[1], p[0]))


def rot90(cells):
    h = max(c[1] for c in cells) + 1
    return norm([(h - 1 - c[1], c[0]) for c in cells])


def main():
    if len(sys.argv) < 2:
        die("usage: v004_import.py <research art dir> [--check]")
    src_root = os.path.abspath(sys.argv[1])
    check = "--check" in sys.argv[2:]
    content = json.load(open(os.path.join(WT, "content/formal-f1-content-1.0.0/buildings.json")))
    fp0 = {b["id"]: b["footprint_r0"] for b in content["buildings"]}
    files = []  # (batch, src_rel, dst_rel)
    geom = {}
    batches = []
    for tag, d in BATCHES:
        bdir = os.path.join(src_root, d)
        sums = {}
        for line in open(os.path.join(bdir, "SHA256SUMS")):
            h, p = line.rstrip("\n").split("  ", 1)
            sums[p] = h
        re_ = json.load(open(os.path.join(bdir, "resource-entries.json")))
        batches.append({"batch": re_["batch"], "status_field": re_["status"], "dir": d,
                        "resource_entries_sha256": sha(os.path.join(bdir, "resource-entries.json")),
                        "sha256sums_sha256": sha(os.path.join(bdir, "SHA256SUMS"))})
        asset_sha = {}
        for e in re_["entries"]:
            for a in e.get("assets", []):
                asset_sha[a["path"]] = a["sha256"]
            if "kind" not in e:
                continue
            k = e["kind"]
            if k in geom:
                die("kind twice: " + k)
            four = [norm(fp0[k])]
            for _ in range(3):
                four.append(rot90(four[-1]))
            if norm(e["footprint_r0"]) != four[0]:
                die("footprint_r0 differs from content: " + k)
            rows = [None] * 4
            for g in e["geometry"]:
                if g["use"] != "map":
                    continue
                ri = g["rotation"] // 90
                if norm(g["footprint"]) != four[ri]:
                    die("footprint %s r%d %s differs from FT-01 rotation" % (k, g["rotation"], g["theme"]))
                vb = g["viewbox"]
                if vb[0] != 0 or vb[1] != 0:
                    die("viewbox origin " + k)
                row = [vb[2], vb[3]] + g["placement_anchor"] + g["status_anchor"]
                top = 84 if k == "G1" else 30
                if g["placement_anchor"] != [12, top]:
                    die("placement anchor %s %s" % (k, g["placement_anchor"]))
                if rows[ri] is None:
                    rows[ri] = row
                elif rows[ri] != row:
                    die("day/night geometry differs %s r%d" % (k, g["rotation"]))
                rel = "sources/buildings/%s-r%d-%s-v004.svg" % (k.lower(), g["rotation"], g["theme"])
                files.append((tag, d, rel, "%s/buildings/%s" % (DST, os.path.basename(rel)), asset_sha.get(rel)))
            if None in rows:
                die("missing rotation " + k)
            geom[k] = rows
        if tag == "B01":
            for s in STATES:
                for t in THEMES:
                    rel = "sources/states/%s-%s-v004.svg" % (s, t)
                    files.append((tag, d, rel, "%s/states/%s" % (DST, os.path.basename(rel)), asset_sha.get(rel)))
            for s in TERRAIN:
                for t in THEMES:
                    rel = "sources/terrain/%s-%s-v004.svg" % (s, t)
                    files.append((tag, d, rel, "%s/terrain/%s" % (DST, os.path.basename(rel)), asset_sha.get(rel)))
        for f in files:
            if f[1] != d:
                continue
            p = os.path.join(bdir, f[2])
            h = sha(p)
            if sums.get(f[2]) != h:
                die("SHA256SUMS mismatch " + p)
            if f[4] != h:
                die("resource-entries sha256 mismatch " + p)
    if sorted(geom) != sorted(fp0):
        die("kinds differ from content: %s" % sorted(set(fp0) ^ set(geom)))
    record = {
        "purpose": "M1 formal art import (map buildings, used state icons, F01 terrain components)",
        "generator": "docs/formal-art/v004_import.py",
        "source_root_relative_to_repo": "research/RI-P5-formal-art-draft",
        "batches": batches,
        "not_imported": ["B03 field components (review)", "B04 state motion (review)",
                         "menu icons", "previews/sheets", "states/auto-maintenance (no M1 trigger)",
                         "terrain/earth-floor, terrain/stone-scatter (unused by the F01 view)"],
        "svg_import_scale": float(SVG_SCALE),
        "display": "art cell 100x75 -> game cell 96x72 (ratio 0.96) x map zoom; sprite top-left = footprint top-left cell - placement_anchor",
        "files": [{"batch": f[0], "source": f[1] + "/" + f[2], "dest": f[3], "sha256": f[4]} for f in files],
    }
    lines = [
        "extends RefCounted",
        "## GENERATED by docs/formal-art/v004_import.py from the FT09 B01/B02 v004 resource-entries.json",
        "## (map geometry; day and night identical). Do not edit by hand; re-run the generator.",
        "## GEOM[kind][rot index 0..3] = [viewbox w, viewbox h, placement anchor x, y, status anchor x, y]",
        "## in art units (ground cell 100x75, display ratio 0.96 to the 96x72 game cell).",
        "",
        "const DIR := \"res://%s/\"" % DST,
        "const SVG_SCALE := %s" % SVG_SCALE,
        "const ART_CELL := Vector2i(100, 75)",
        "const RATIO := 0.96",
        "const STATE_SIZE := 30",
        "const STATES := %s" % json.dumps(STATES),
        "const TERRAIN := %s" % json.dumps(TERRAIN),
        "const GEOM := {",
    ]
    for k in sorted(geom):
        lines.append("\t\"%s\": %s," % (k, json.dumps(geom[k]).replace(" ", "")))
    lines.append("}")
    gd = "\n".join(lines) + "\n"
    rec = json.dumps(record, indent=1, ensure_ascii=False) + "\n"
    if check:
        bad = 0
        for f in files:
            dp = os.path.join(WT, f[3])
            if not os.path.exists(dp) or sha(dp) != f[4]:
                print("copy differs:", f[3]); bad += 1
            ip = dp + ".import"
            if not os.path.exists(ip) or "svg/scale=%s" % SVG_SCALE not in open(ip).read() or "mipmaps/generate=true" not in open(ip).read():
                print("import settings differ:", f[3]); bad += 1
        present = set()
        for sub in ["buildings", "states", "terrain"]:
            p = os.path.join(WT, DST, sub)
            for n in os.listdir(p):
                if n.endswith(".svg"):
                    present.add("%s/%s/%s" % (DST, sub, n))
        extra = present - set(f[3] for f in files)
        for x in sorted(extra):
            print("extra file:", x); bad += 1
        if open(os.path.join(WT, GD)).read() != gd:
            print("geometry table differs:", GD); bad += 1
        if open(os.path.join(WT, RECORD)).read() != rec:
            print("record differs:", RECORD); bad += 1
        print("check: %d files, %d kinds x 4 rotations, %d problems" % (len(files), len(geom), bad))
        sys.exit(1 if bad else 0)
    for f in files:
        dp = os.path.join(WT, f[3])
        os.makedirs(os.path.dirname(dp), exist_ok=True)
        with open(os.path.join(src_root, f[1], f[2]), "rb") as a, open(dp, "wb") as b:
            b.write(a.read())
        ip = dp + ".import"
        if not os.path.exists(ip):
            with open(ip, "w") as b:
                b.write(IMPORT_TEMPLATE)
    with open(os.path.join(WT, GD), "w") as b:
        b.write(gd)
    os.makedirs(os.path.dirname(os.path.join(WT, RECORD)), exist_ok=True)
    with open(os.path.join(WT, RECORD), "w") as b:
        b.write(rec)
    print("imported %d files, %d kinds x 4 rotations" % (len(files), len(geom)))


main()
