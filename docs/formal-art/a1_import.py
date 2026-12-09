#!/usr/bin/env python3
"""Art integration A1: v005 building combinations (C1/S1/C3/G2/G3, all four rotations x day/night) and the
10 v005 menu SVGs, per research decisions/2026-10-22-art-a1-a2-user-choice.md (A1 fixed-camera re-layout
accepted; warm v005 night lights coexist with the cool v004 ones) and tasks/ART-INTEGRATION-dispatch.md.

Source: the sealed delivery research/art-delivery-20261022/ (manifest.json sha256 pinned below; the
delivery's own SHA256SUMS lists every file). Its 35 A1 map SVGs are derived from the five approved r0/day
v005 sources that batch C (v005_import.py) already imported; each A1 source sha256 must equal the
v005-import-record.json source sha256 of its kind, and the five batch C product copies must still equal
their recorded sha256 (they are not rewritten here).

Gates per map: file sha256 = manifest sha256 = delivery SHA256SUMS; the SVG has no namespace prefix and
declares the SVG default namespace; root width/height = viewBox size = manifest canvas; viewBox origin =
minus the manifest placement anchor; manifest footprint = the FT-01 footprint_r0 rotated rot/90 times
(Shapes.rot90 rule); the same-rotation art_v004.gd GEOM row has the same width, height - 18, the same
placement and status anchors (the v005 canvas is 18 px taller, below). Menus: 100x100, viewBox 0 0 100 100,
source sha256 = the kind's r0/day source. Copies are byte-for-byte (no transform). Only then the SVGs are
written to assets/formal/art-v005/{buildings,menu}/, a Godot .import (svg scale 2.0, mipmaps) is written if
absent, and the table src/formal/ui/art_v005.gd (40 MAP rows: 5 batch C r0/day + 35 A1) and the record
docs/formal-art/a1-import-record.json are generated. The menus are registered only: the build menu has no
icon slot, nothing reads them.

usage: python3 -B docs/formal-art/a1_import.py <research root> [--check]
  <research root>: the project's research/ directory (from this worktree: ../../research)
  --check: verify the committed copies, .import settings, batch C copies, table and record; write nothing.
Rollback: set A1_KINDS = [] and re-run (the table falls back to the five batch C r0/day rows, every other
combination draws art_v004), then delete the files --check reports as extra.
"""
import hashlib
import json
import os
import re
import sys

WT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DELIVERY = "art-delivery-20261022"
MANIFEST_SHA = "b56dc70b837f7ea28826c5fb11cab36d1c851943795a35fb6ebb5f590ce3573e"
DECISION = "decisions/2026-10-22-art-a1-a2-user-choice.md"
A1_KINDS = ["C1", "S1", "C3", "G2", "G3"]
ROTS = [0, 90, 180, 270]
THEMES = ["day", "night"]
TALLER = 18
MENU_SIZE = [100, 100]
DST = "assets/formal/art-v005/buildings"
MENU_DST = "assets/formal/art-v005/menu"
GD = "src/formal/ui/art_v005.gd"
V004_GD = "src/formal/ui/art_v004.gd"
RECORD = "docs/formal-art/a1-import-record.json"
V005_RECORD = "docs/formal-art/v005-import-record.json"
CONTENT = "content/formal-f1-content-1.0.0/buildings.json"
SVG_SCALE = "2.0"
NS_SVG = "http://www.w3.org/2000/svg"
RIGHTS = {
    "origin": "project-original vector art: deterministic re-layout / night recolour of the approved v005 r0/day "
              "sources (FT09 B03 package); no original-game code or resources, no third-party bitmap, no font payload, "
              "no generative model (delivery manifest rights)",
    "source_authorship": "Energy Factory（reactor-idle）项目",
    "license": "All rights reserved / 保留所有权利; internal use only; no third-party assets; release rights review pending",
    "limits": "fixed-camera re-layout, not a rotated picture (G2/C1/S1 look alike in all rotations, G3 panels "
              "always face south); warm v005 night lights coexist with the cool v004 ones (user choice 4); "
              "the current build menu uses the v2 B 32px role-symbol icons; the A 100x100 menu stays reference-only",
    "replacement_plan": "a new sealed delivery (changed a1_build.py LAYOUT/WARM/NIGHT tables or an art-author "
                        "redraw) re-imported through this script after review; unifying the v004 lights needs its "
                        "own approved slice; release needs the rights review",
}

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


def sha_bytes(b):
    return hashlib.sha256(b).hexdigest()


def sha(p):
    with open(p, "rb") as f:
        return sha_bytes(f.read())


def die(msg):
    print("FAIL:", msg)
    sys.exit(1)


def norm(cells):
    mx = min(c[0] for c in cells)
    my = min(c[1] for c in cells)
    return sorted([(c[0] - mx, c[1] - my) for c in cells], key=lambda p: (p[1], p[0]))


def rot90(cells):
    """Shapes.rot90: (x, y) -> (h - 1 - y, x), normalized."""
    h = max(c[1] for c in cells) + 1
    return norm([(h - 1 - c[1], c[0]) for c in cells])


def num(s):
    v = float(s)
    if v != int(v):
        die("non-integer SVG size: " + s)
    return int(v)


def svg_root(name, b):
    s = b.decode("utf-8")
    if re.search(r"</?[A-Za-z_][\w.-]*:", s) or re.search(r"\sxmlns:[\w.-]+=", s):
        die("namespace prefix in " + name)
    if not s.startswith('<svg xmlns="%s"' % NS_SVG):
        die("root does not declare the SVG default namespace: " + name)
    m = re.search(r"<svg\b[^>]*>", s)
    attr = dict(re.findall(r'\s([\w:-]+)="([^"]*)"', m.group(0)))
    vb = [num(x) for x in attr.get("viewBox", "").replace(",", " ").split()]
    if len(vb) != 4 or [num(attr.get("width", "nan")), num(attr.get("height", "nan"))] != vb[2:]:
        die("SVG width/height differ from the viewBox: " + name)
    return m.group(0), vb


def gd_table(path, name):
    out = {}
    body = open(os.path.join(WT, path)).read().split("const %s := {" % name, 1)[1].split("\n}", 1)[0]
    for line in body.strip().splitlines():
        m = re.match(r'\s*"([^"]+)": (.*),$', line)
        if not m:
            die("cannot parse %s row: %s" % (path, line))
        out[m.group(1)] = json.loads(m.group(2))
    return out


def main():
    if len(sys.argv) < 2:
        die("usage: a1_import.py <research root> [--check]")
    rroot = os.path.abspath(sys.argv[1])
    check = "--check" in sys.argv[2:]
    droot = os.path.join(rroot, DELIVERY)
    mpath = os.path.join(droot, "manifest.json")
    if sha(mpath) != MANIFEST_SHA:
        die("delivery manifest.json sha256 differs from the pinned value")
    dsums = {}
    for line in open(os.path.join(droot, "SHA256SUMS")):
        h, p = line.rstrip("\n").split("  ", 1)
        dsums[p] = h
    if dsums.get("manifest.json") != MANIFEST_SHA:
        die("delivery SHA256SUMS does not list the pinned manifest.json")
    man = json.load(open(mpath))
    if man["counts"]["A1_maps"] != 35 or man["counts"]["A1_menus"] != 10:
        die("delivery counts differ")
    a1 = man["A1"]
    v004 = gd_table(V004_GD, "GEOM")
    v5rec = json.load(open(os.path.join(WT, V005_RECORD)))
    v5 = {k["kind"]: k for k in v5rec["kinds"]}
    content = json.load(open(os.path.join(WT, CONTENT)))
    fp0 = {b["id"]: norm(b["footprint_r0"]) for b in content["buildings"]}

    table = {}
    copies = []  # (dest rel, bytes)
    batch_c = []
    for k in sorted(v5):
        r = v5[k]
        dp = os.path.join(WT, r["dest"])
        if sha(dp) != r["dest_sha256"]:
            die("batch C product copy differs from v005-import-record.json: " + r["dest"])
        g = r["geometry"]
        table["%s-r0-day" % k] = ["res://" + r["dest"]] + g["canvas"] + g["placement_anchor"] + g["status_anchor"]
        batch_c.append({"key": "%s-r0-day" % k, "dest": r["dest"], "sha256": r["dest_sha256"],
                        "source_sha256": r["source_sha256"], "imported_by": "docs/formal-art/v005_import.py (batch C)"})

    maps = []
    seen = set()
    for e in a1["maps"]:
        k, rot, theme = e["kind"], e["rot"], e["theme"]
        if k not in A1_KINDS:
            continue
        key = "%s-r%d-%s" % (k, rot, theme)
        if key in seen or key in table or rot not in ROTS or theme not in THEMES:
            die("unexpected or duplicate A1 map: " + key)
        seen.add(key)
        name = "%s-r%d-%s-v005-a1.svg" % (k, rot, theme)
        if e["file"] != "A1/svg/" + name:
            die("A1 map file name differs: " + e["file"])
        b = open(os.path.join(droot, e["file"]), "rb").read()
        h = sha_bytes(b)
        if not (h == e["sha256"] == dsums.get(e["file"])) or len(b) != e["bytes"]:
            die("sha256/bytes differ (file / manifest / SHA256SUMS): " + e["file"])
        src = v5[k]
        if e["source_sha256"] != src["source_sha256"] or not src["source"].endswith(e["source"]):
            die("A1 source is not the batch C approved r0/day source: " + key)
        tag, vb = svg_root(e["file"], b)
        geo = e["geometry"]
        if vb != geo["viewbox"] or vb[2:] != geo["canvas"] or vb[:2] != [-geo["placement_anchor"][0], -geo["placement_anchor"][1]]:
            die("SVG root differs from the manifest geometry: " + key)
        f = fp0[k]
        for _ in range(rot // 90):
            f = rot90(f)
        if norm(geo["footprint"]) != f:
            die("manifest footprint differs from the FT-01 rotation: " + key)
        g4 = v004[k][rot // 90]
        vcheck = {"canvas_w_eq_v004": geo["canvas"][0] == g4[0],
                  "canvas_h_eq_v004_plus_18": geo["canvas"][1] == g4[1] + TALLER,
                  "placement_anchor_eq_v004": geo["placement_anchor"] == g4[2:4],
                  "status_anchor_eq_v004": geo["status_anchor"] == g4[4:6]}
        if not all(vcheck.values()) or not all(e["geometry_check_vs_v004_same_rot"].values()):
            die("geometry differs from the same-rotation art_v004 GEOM: %s %s" % (key, vcheck))
        dest = "%s/%s" % (DST, name)
        copies.append((dest, b))
        table[key] = ["res://" + dest] + geo["canvas"] + geo["placement_anchor"] + geo["status_anchor"]
        maps.append({"key": key, "kind": k, "rot": rot, "theme": theme, "source_file": DELIVERY + "/" + e["file"],
                     "sha256": h, "bytes": len(b), "dest": dest, "copy": "byte-for-byte",
                     "derived_from": src["source"], "derived_from_sha256": e["source_sha256"],
                     "method": e["method"], "svg_root": tag,
                     "geometry": {"canvas": geo["canvas"], "viewbox": vb, "placement_anchor": geo["placement_anchor"],
                                  "status_anchor": geo["status_anchor"], "footprint": geo["footprint"]},
                     "v004_same_rot_geom": g4, "geometry_check_vs_v004_same_rot": vcheck,
                     "warm_light_elements": e.get("warm_light_elements")})
    want = {"%s-r%d-%s" % (k, r, t) for k in A1_KINDS for r in ROTS for t in THEMES} - {"%s-r0-day" % k for k in A1_KINDS}
    if seen != want:
        die("A1 maps differ from the 35 missing combinations: missing %s extra %s" % (sorted(want - seen), sorted(seen - want)))

    menus = []
    for e in a1["menus"]:
        k, theme = e["kind"], e["theme"]
        if k not in A1_KINDS:
            continue
        name = "%s-menu-%s-v005-a1.svg" % (k, theme)
        if e["file"] != "A1/menu/" + name or theme not in THEMES:
            die("A1 menu file name differs: " + e["file"])
        b = open(os.path.join(droot, e["file"]), "rb").read()
        h = sha_bytes(b)
        if not (h == e["sha256"] == dsums.get(e["file"])) or len(b) != e["bytes"]:
            die("sha256/bytes differ (file / manifest / SHA256SUMS): " + e["file"])
        if e["source_sha256"] != v5[k]["source_sha256"]:
            die("menu source is not the batch C approved r0/day source: " + name)
        tag, vb = svg_root(e["file"], b)
        if vb != [0, 0] + MENU_SIZE or e["canvas"] != MENU_SIZE:
            die("menu is not 100x100: " + name)
        dest = "%s/%s" % (MENU_DST, name)
        copies.append((dest, b))
        menus.append({"kind": k, "theme": theme, "source_file": DELIVERY + "/" + e["file"], "sha256": h,
                      "bytes": len(b), "dest": dest, "copy": "byte-for-byte", "canvas": MENU_SIZE,
                      "derived_from_sha256": e["source_sha256"], "fit": "whole r0/day source scaled to fit (no "
                      "separate composition)", "ui": "not displayed: the build menu has no icon slot"})
    if len(menus) != 2 * len(A1_KINDS):
        die("menus: %d" % len(menus))

    record = {
        "purpose": "Art integration A1: v005 C1/S1/C3/G2/G3 in all four rotations x day/night (35 A1 combinations "
                   "added to the 5 batch C r0/day ones) and 10 registered v005 menu SVGs",
        "generator": "docs/formal-art/a1_import.py",
        "decision": DECISION,
        "dispatch": "tasks/ART-INTEGRATION-dispatch.md",
        "source_root_relative_to_repo": "research",
        "delivery": DELIVERY, "delivery_status": man["status"], "delivery_revision": man["revision"]["id"],
        "manifest_sha256": MANIFEST_SHA,
        "delivery_sha256sums_sha256": sha(os.path.join(droot, "SHA256SUMS")),
        "source_package": man["source_package"],
        "rights": RIGHTS,
        "copy_transform": "none: every copy is byte-for-byte (the A1 SVGs use the default SVG namespace, no ns0 prefix)",
        "svg_import_scale": float(SVG_SCALE),
        "display": "same as art_v004 / batch C: sprite top-left = footprint top-left cell - placement anchor (canvas px) "
                   "x 0.96 x map zoom; the v005 canvas is 18 px taller than v004 below the same anchor; hit test by "
                   "the real footprint only. B04 selected/hover outlines of the 35 A1 combinations stay the v004 "
                   "overlays, drawn at their own v004 canvas size from the same top-left (field_view _outline_rect)",
        "table": {"file": GD, "rows": len(table), "batch_c_r0_day": len(batch_c), "a1": len(maps)},
        "supersedes": V005_RECORD + " missing_combinations (35 explicit v004 fallbacks): kept as the batch C history; "
                      "no C1/S1/C3/G2/G3 combination falls back to v004 any more",
        "frozen_v004": "unchanged (assets/formal/art-v004, art_v004.gd)",
        "rollback": "set A1_KINDS = [] and re-run, then delete the files --check reports as extra; the five kinds "
                    "draw batch C r0/day and art_v004 elsewhere",
        "batch_c": batch_c,
        "maps": maps,
        "menus": menus,
    }
    lines = [
        "extends RefCounted",
        "## GENERATED by docs/formal-art/a1_import.py (batch C r0/day + art integration A1). Do not edit by hand.",
        "## MAP[\"<kind>-r<deg>-<theme>\"] = [res path, canvas w, h, placement anchor x, y, status anchor x, y]",
        "## (canvas px, the art_v004.gd GEOM convention; v005 canvases are 18 px taller below the same anchor).",
        "## %s: all four rotations x day/night (%d rows); every other kind draws art_v004." % ("/".join(sorted(v5)), len(table)),
        "## Sources and hashes: docs/formal-art/v005-import-record.json (r0/day), %s (A1)." % RECORD,
        "",
        "const MAP := {",
    ]
    for key in sorted(table):
        lines.append("\t\"%s\": %s," % (key, json.dumps(table[key]).replace(", ", ",")))
    lines.append("}")
    gd = "\n".join(lines) + "\n"
    rec = json.dumps(record, indent=1, ensure_ascii=False) + "\n"
    if check:
        bad = 0
        for dest, b in copies:
            dp = os.path.join(WT, dest)
            if not os.path.exists(dp) or sha(dp) != sha_bytes(b):
                print("copy differs:", dest); bad += 1
            ip = dp + ".import"
            txt = open(ip).read() if os.path.exists(ip) else ""
            if "svg/scale=%s" % SVG_SCALE not in txt or "mipmaps/generate=true" not in txt:
                print("import settings differ:", dest); bad += 1
        present = set()
        for root in (DST, MENU_DST):
            for d, _, fs in os.walk(os.path.join(WT, root)):
                for n in fs:
                    present.add(os.path.relpath(os.path.join(d, n), WT))
        expected = set(c[0] for c in copies) | set(c[0] + ".import" for c in copies)
        expected |= set(x["dest"] for x in batch_c) | set(x["dest"] + ".import" for x in batch_c)
        for x in sorted(present - expected):
            print("extra file:", x); bad += 1
        if open(os.path.join(WT, GD)).read() != gd:
            print("table differs:", GD); bad += 1
        if not os.path.exists(os.path.join(WT, RECORD)) or open(os.path.join(WT, RECORD)).read() != rec:
            print("record differs:", RECORD); bad += 1
        print("check: %d MAP rows (%d batch C r0/day + %d A1), %d menus, %d problems"
              % (len(table), len(batch_c), len(maps), len(menus), bad))
        sys.exit(1 if bad else 0)
    for dest, b in copies:
        dp = os.path.join(WT, dest)
        os.makedirs(os.path.dirname(dp), exist_ok=True)
        with open(dp, "wb") as o:
            o.write(b)
        if not os.path.exists(dp + ".import"):
            with open(dp + ".import", "w") as o:
                o.write(IMPORT_TEMPLATE)
    with open(os.path.join(WT, GD), "w") as o:
        o.write(gd)
    with open(os.path.join(WT, RECORD), "w") as o:
        o.write(rec)
    print("imported %d A1 maps and %d menus; table %d rows (%d batch C r0/day + %d A1)"
          % (len(maps), len(menus), len(table), len(batch_c), len(maps)))


main()
