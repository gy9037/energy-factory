#!/usr/bin/env python3
"""FT09 art batch C: v005 building increments (C1/S1/C3/G2/G3, approved day/r0 only). Whitelist
importer per research/2026-10-16-FT09-art-baseline-index.md §4-§6 and
research/FT09-art-baseline-20261016/runtime-selection.json ("approved day/r0 only").

Only the five r0/day map sources are copied. Package previews are read for verification only;
lod/ PNGs and size-check SVGs are not imported (the build menu is text-only). Nothing is invented for
the other 35 combinations (r90/r180/r270 day, all night): no v005 source exists for them, and each is
listed in the record as an explicit v004 fallback (policy A, pending the coordinator's ruling); the
frozen v004 files are not modified.

Gates per kind: delivery ZIP sha256 and manifest.json sha256 equal the index §2 values; the
whitelisted members, extracted to a temporary staging directory (never into the product tree), match
the ZIP's own SHA256SUMS, the runtime-selection sha256 and the research directory original; the
package resources.json entry has anchor_in_view [12,30], footprint_change false and the FT-01
footprint_r0; the SVG root width/height equal the viewBox size and the viewBox origin is minus the
placement anchor; the B04 v004 profile for the same source gives the same viewBox, placement anchor
(0,0) and the primary status slot; the package preview is the 1x canvas size. Only then the SVG is
written to assets/formal/art-v005/buildings/ after the namespace-prefix normalization (NORMALIZATION:
the only transform; the record keeps the source and the written sha256), a Godot .import (svg scale 2.0,
mipmaps) is written if absent, and the table src/formal/ui/art_v005.gd and the record
docs/formal-art/v005-import-record.json are generated.

Geometry rows use the art_v004.gd GEOM convention in canvas px: [canvas w, h, placement anchor x, y,
status anchor x, y]; for a viewBox origin (ox, oy): anchor = (-ox, -oy), status = primary slot - origin.

usage: python3 -B docs/formal-art/v005_import.py <research root> [--check]
  <research root>: the project's research/ directory (from this worktree: ../../research)
  --check: verify the committed copies, .import settings, fallback v004 files, table and record; write nothing.
Rollback: empty KINDS (or drop a kind) and re-run, then delete the files --check reports as extra; a
combination without a MAP entry draws art_v004.
"""
import hashlib
import json
import os
import re
import shutil
import struct
import sys
import tempfile
import xml.etree.ElementTree as ET
import zipfile

WT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SELECTION = "FT09-art-baseline-20261016/runtime-selection.json"
BASELINE_SUMS = "FT09-art-baseline-20261016/SHA256SUMS"
DELIVERIES = "RI-P5-formal-art-draft/deliveries"
# Delivery ZIP, ZIP sha256, manifest.json sha256 - index §2 (same package as F01 in field_import.py).
ZIP = ("FT09-B03-redraw-v006-grassland.zip",
       "257144f30584523f9fdce40f8c87bb65a8c4e8a3d02d720f693e9cf098612ecf",
       "e038a8aed29fca5fee2a2693537739b9835c866e738a807087b09d0b4d25758b")
INC = "increments/v005-proposal/"
KINDS = ["C1", "S1", "C3", "G2", "G3"]
APPROVED = "approved day/r0 only"
ANCHOR = [12, 30]
THEMES = ["day", "night"]
DST = "assets/formal/art-v005/buildings"
GD = "src/formal/ui/art_v005.gd"
RECORD = "docs/formal-art/v005-import-record.json"
V004_RECORD = "docs/formal-art/v004-import-record.json"
CONTENT = "content/formal-f1-content-1.0.0/buildings.json"
SVG_SCALE = "2.0"
FALLBACK = "v004 (explicit fallback: no v005 source delivered; policy A pending the coordinator's ruling)"
NOT_IMPORTED = [INC + "previews/<K>-r0-day.png (verification reference only)",
                INC + "lod/<K>-32|48|64.png and <K>-size-check-source.svg (menu is text-only)",
                "v005 r90/r180/r270 day and all night variants (not delivered; nothing derived or invented)",
                "10 v005 menu derivatives (not delivered; the build menu has no icons)"]
NS_SVG = "http://www.w3.org/2000/svg"
NS0_DECL = ' xmlns:ns0="%s"' % NS_SVG
NORMALIZATION = (
    "namespace-prefix normalization (the only transform of the written copy): the delivered v005 sources "
    "(ElementTree output) put every drawing element in the SVG namespace through the prefix ns0 "
    "(<ns0:g xmlns:ns0=\"%s\">, children <ns0:...>); Godot's SVG importer (ThorVG) does not resolve namespace "
    "prefixes and drops those elements, so the texture imported fully transparent (void run "
    "ft09/run-20261017T211020Z-artC). The copy replaces '<ns0:' with '<' and '</ns0:' with '</' and removes "
    "'%s'; nothing else changes. Gates: ns0 is the only prefix, it is bound only to the SVG namespace, no "
    "attribute is prefixed, the root declares the SVG default namespace, the root tag is unchanged, and the "
    "namespace-aware ElementTree parse of the copy equals that of the source (tag, attributes, text and tail of "
    "every element). A source without ns0 is written unchanged." % (NS_SVG, NS0_DECL.strip()))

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


def num(s):
    v = float(s)
    if v != int(v):
        die("non-integer SVG size: " + s)
    return int(v)


def svg_root(b):
    m = re.search(rb"<svg\b[^>]*>", b)
    if not m:
        die("no <svg> root")
    tag = m.group(0).decode()
    attr = dict(re.findall(r'\s([\w:-]+)="([^"]*)"', tag))
    vb = [num(x) for x in attr.get("viewBox", "").replace(",", " ").split()]
    if len(vb) != 4:
        die("viewBox missing: " + tag)
    return tag, vb, num(attr.get("width", "nan")), num(attr.get("height", "nan"))


def infoset(e):
    return (e.tag, sorted(e.attrib.items()), e.text, e.tail, [infoset(c) for c in e])


def normalize_ns(k, b):
    s = b.decode("utf-8")
    prefixes = set(re.findall(r"</?([A-Za-z_][\w.-]*):", s))
    decls = set(re.findall(r'\sxmlns:([\w.-]+)="([^"]*)"', s))
    if prefixes - {"ns0"} or decls - {("ns0", NS_SVG)}:
        die("unexpected namespace prefixes in %s: %s %s" % (k, sorted(prefixes), sorted(decls)))
    if re.search(r'\s[\w.-]+:[\w.-]+="', s.replace(NS0_DECL, "")):
        die("prefixed attribute in " + k)
    if not s.startswith('<svg xmlns="%s"' % NS_SVG):
        die("root does not declare the SVG default namespace: " + k)
    n_el = len(re.findall(r"<ns0:", s))
    n_decl = s.count(NS0_DECL)
    out = s.replace("</ns0:", "</").replace("<ns0:", "<").replace(NS0_DECL, "")
    if "ns0" in out:
        die("ns0 left after normalization: " + k)
    ob = out.encode("utf-8")
    if svg_root(ob)[0] != svg_root(b)[0]:
        die("root tag changed by normalization: " + k)
    if infoset(ET.fromstring(b)) != infoset(ET.fromstring(ob)):
        die("normalized copy is not infoset-equal to the source: " + k)
    return ob, {"changed": ob != b, "ns0_elements_unprefixed": n_el, "ns0_declarations_removed": n_decl,
                "infoset_equal_to_source": True}


def png_size(b):
    if b[:8] != b"\x89PNG\r\n\x1a\n" or b[12:16] != b"IHDR":
        die("not a PNG")
    return list(struct.unpack(">II", b[16:24]))


def main():
    if len(sys.argv) < 2:
        die("usage: v005_import.py <research root> [--check]")
    rroot = os.path.abspath(sys.argv[1])
    check = "--check" in sys.argv[2:]
    base = {}
    for line in open(os.path.join(rroot, BASELINE_SUMS)):
        h, p = line.rstrip("\n").split("  ", 1)
        base[p] = h
    sel_path = os.path.join(rroot, SELECTION)
    if base.get("runtime-selection.json") != sha(sel_path):
        die("runtime-selection.json differs from the baseline SHA256SUMS")
    rs = json.load(open(sel_path))
    v5 = {}
    for a in rs["building_and_badge_sources"]:
        if INC in a["path"]:
            if a["kind"] in v5 or a["rotation"] != 0 or a["theme"] != "day" or a["status"] != APPROVED:
                die("unexpected runtime-selection v005 entry: %s" % a["id"])
            v5[a["kind"]] = a
    if sorted(v5) != sorted(KINDS):
        die("runtime-selection v005 kinds %s" % sorted(v5))
    sm = rs["state_motion"]
    b04 = os.path.join(rroot, sm["directory"].split("research/", 1)[1])
    if sha(os.path.join(b04, "manifest.json")) != sm["manifest_sha256"]:
        die("B04 manifest.json sha256 differs from runtime-selection")
    b04sums = {}
    for line in open(os.path.join(b04, "SHA256SUMS")):
        h, p = line.rstrip("\n").split("  ", 1)
        b04sums[p] = h
    prof_path = os.path.join(b04, "profiles.json")
    if b04sums.get("profiles.json") != sha(prof_path):
        die("B04 profiles.json differs from its SHA256SUMS")
    profiles = {}
    for p in json.load(open(prof_path)):
        if p.get("family") == "v005-proposal":
            profiles[p["id"]] = p
    content = json.load(open(os.path.join(WT, CONTENT)))
    fp0 = {b["id"]: b["footprint_r0"] for b in content["buildings"]}
    v004 = {f["dest"]: f for f in json.load(open(os.path.join(WT, V004_RECORD)))["files"]}

    zname, zsha, msha = ZIP
    zpath = os.path.join(rroot, DELIVERIES, zname)
    if sha(zpath) != zsha:
        die("delivery ZIP sha256 differs: " + zname)
    pkg_dir = v5[KINDS[0]]["path"].split("/")[-5]
    members = {"manifest": "manifest.json", "sums": "SHA256SUMS", "resources": INC + "resources.json"}
    for k in KINDS:
        rel = v5[k]["path"].split(pkg_dir + "/", 1)[1]
        if rel != INC + "sources/%s-r0-day-v005-proposal.svg" % k:
            die("runtime-selection path differs from the whitelist: " + k)
        members["svg:" + k] = rel
        members["preview:" + k] = INC + "previews/%s-r0-day.png" % k
    stage = tempfile.mkdtemp(prefix="v005-import-")
    try:
        with zipfile.ZipFile(zpath) as z:
            names = set(z.namelist())
            for m in members.values():
                if m not in names:
                    die("member missing (flat ZIP expected): " + m)
                z.extract(m, stage)
        data = {key: open(os.path.join(stage, m), "rb").read() for key, m in members.items()}
    finally:
        shutil.rmtree(stage)
    if sha_bytes(data["manifest"]) != msha:
        die("manifest.json sha256 differs: " + zname)
    zsums = {}
    for line in data["sums"].decode().splitlines():
        h, p = line.split("  ", 1)
        zsums[p] = h
    for key, m in members.items():
        if key not in ("manifest", "sums") and zsums.get(m) != sha_bytes(data[key]):
            die("ZIP SHA256SUMS mismatch: " + m)
    res = json.loads(data["resources"])
    if res.get("frozen_v004_unchanged") is not True:
        die("resources.json does not state frozen_v004_unchanged")
    res_assets = {a["id"]: a for a in res["assets"]}

    kinds = []
    copies = []  # (dest rel, bytes)
    table = {}
    for k in KINDS:
        svg = data["svg:" + k]
        h = sha_bytes(svg)
        if h != v5[k]["sha256"]:
            die("runtime-selection sha256 mismatch: " + k)
        orig = os.path.join(rroot, v5[k]["path"].split("research/", 1)[1])
        if sha(orig) != h:
            die("research directory original differs: " + orig)
        ra = res_assets[k]
        if ra["output"] != members["svg:" + k] or ra["anchor_in_view"] != ANCHOR or ra["footprint_change"] is not False:
            die("resources.json entry differs: " + k)
        if norm(ra["logical_footprint"]) != norm(fp0[k]):
            die("resources.json footprint differs from FT-01 footprint_r0: " + k)
        tag, vb, w, hgt = svg_root(svg)
        if [w, hgt] != vb[2:] or vb[:2] != [-ANCHOR[0], -ANCHOR[1]]:
            die("SVG root size/viewBox %s: %s" % (k, tag))
        p = profiles.get(k)
        if p is None or p["geometry_source"] != v5[k]["path"] or p["rotation"] != 0 or p["theme"] != "day":
            die("B04 v005 profile missing or for another source: " + k)
        if [num(x) for x in p["viewbox"]] != vb or p["placement_anchor"] != [0, 0]:
            die("B04 profile geometry differs from the SVG: " + k)
        if norm(p["footprint"]) != norm(fp0[k]):
            die("B04 profile footprint differs from FT-01 footprint_r0: " + k)
        primary = [num(x) for x in p["slots"]["primary"]]
        status = [primary[0] - vb[0], primary[1] - vb[1]]
        prev = data["preview:" + k]
        if png_size(prev) != vb[2:]:
            die("preview is not the 1x canvas size: " + k)
        row = [vb[2], vb[3], -vb[0], -vb[1], status[0], status[1]]
        dest = "%s/%s" % (DST, os.path.basename(members["svg:" + k]))
        out, transform = normalize_ns(k, svg)
        hd = sha_bytes(out)
        copies.append((dest, out))
        table["%s-r0-day" % k] = ["res://" + dest] + row
        combos = []
        for rot in range(4):
            for t in THEMES:
                if rot == 0 and t == "day":
                    combos.append({"rotation": 0, "theme": t, "drawn": "v005", "file": dest, "sha256": hd,
                                   "source_sha256": h})
                    continue
                f = "assets/formal/art-v004/buildings/%s-r%d-%s-v004.svg" % (k.lower(), rot * 90, t)
                if f not in v004:
                    die("v004 fallback file not in the v004 import record: " + f)
                combos.append({"rotation": rot * 90, "theme": t, "drawn": FALLBACK, "file": f,
                               "sha256": v004[f]["sha256"]})
        kinds.append({
            "kind": k, "runtime_selection_id": v5[k]["id"], "status": v5[k]["status"],
            "source": pkg_dir + "/" + members["svg:" + k], "source_sha256": h, "source_bytes": len(svg),
            "dest": dest, "dest_sha256": hd, "dest_bytes": len(out), "dest_transform": transform,
            "svg_root": tag, "geometry": {"canvas": vb[2:], "viewbox_origin": vb[:2], "placement_anchor": row[2:4],
                                          "status_anchor": row[4:6], "b04_primary_slot_in_viewbox": primary},
            "footprint_r0": [list(c) for c in norm(fp0[k])],
            "preview_not_copied": {members["preview:" + k]: sha_bytes(prev), "size": png_size(prev)},
            "package_review_status": ra.get("review_status"),
            "combinations": combos,
        })
    n_fb = sum(1 for x in kinds for c in x["combinations"] if c["drawn"] != "v005")
    record = {
        "purpose": "FT09 art batch C: v005 building increments, approved day/r0 only",
        "generator": "docs/formal-art/v005_import.py",
        "source_root_relative_to_repo": "research",
        "runtime_selection": SELECTION, "runtime_selection_sha256": sha(sel_path),
        "baseline_sha256sums_sha256": sha(os.path.join(rroot, BASELINE_SUMS)),
        "approval": rs["approval_record"],
        "package_zip": DELIVERIES + "/" + zname, "package_zip_sha256": zsha, "manifest_sha256": msha,
        "zip_sha256sums_sha256": sha_bytes(data["sums"]),
        "package_resources_json_sha256": sha_bytes(data["resources"]),
        "package_resources_status_note": "the package resources.json still says review/user review pending; "
                                         "superseded for day/r0 by the approval record and runtime-selection '%s'" % APPROVED,
        "b04_profiles": sm["profiles"], "b04_profiles_sha256": sha(prof_path),
        "staging": "whitelisted ZIP members extracted to a temporary directory, verified, then removed",
        "copy_transform": NORMALIZATION,
        "svg_import_scale": float(SVG_SCALE),
        "display": "same as art_v004: sprite top-left = footprint top-left cell - placement anchor (canvas px) x 0.96 x map zoom; "
                   "the negative viewBox origin is the placement anchor, so canvas px and anchors keep the v004 values",
        "missing_combinations": {"count": n_fb, "policy": FALLBACK,
                                 "runtime_selection_excluded": [e for e in rs["excluded"] if "v005" in e],
                                 "note": "not reported as v005 complete; each combination is listed under its kind"},
        "frozen_v004": "unchanged (separate directory assets/formal/art-v004)",
        "rollback": "drop the kind from KINDS (or empty it) and re-run, then delete the files --check reports as extra; the kind draws art_v004 in every combination",
        "not_imported": NOT_IMPORTED,
        "kinds": kinds,
    }
    lines = [
        "extends RefCounted",
        "## GENERATED by docs/formal-art/v005_import.py from the FT09 runtime selection. Do not edit by hand.",
        "## MAP[\"<kind>-r<deg>-<theme>\"] = [res path, canvas w, h, placement anchor x, y, status anchor x, y]",
        "## (canvas px, the art_v004.gd GEOM convention). Only approved v005 day/r0 sources are listed. Every",
        "## other combination draws art_v004; for %s that is an explicit fallback" % "/".join(KINDS),
        "## (%d combinations, no v005 source delivered), listed in %s." % (n_fb, RECORD),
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
        for x in kinds:
            for c in x["combinations"]:
                if c["drawn"] != "v005" and sha(os.path.join(WT, c["file"])) != c["sha256"]:
                    print("fallback v004 file differs:", c["file"]); bad += 1
        present = set()
        for d, _, fs in os.walk(os.path.join(WT, os.path.dirname(DST))):
            for n in fs:
                present.add(os.path.relpath(os.path.join(d, n), WT))
        expected = set(c[0] for c in copies) | set(c[0] + ".import" for c in copies)
        for x in sorted(present - expected):
            print("extra file:", x); bad += 1
        if open(os.path.join(WT, GD)).read() != gd:
            print("table differs:", GD); bad += 1
        if open(os.path.join(WT, RECORD)).read() != rec:
            print("record differs:", RECORD); bad += 1
        print("check: %d kind(s) x r0/day, %d explicit v004 fallbacks, %d problems" % (len(kinds), n_fb, bad))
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
    print("imported %d kind(s) r0/day: %s; %d combinations recorded as explicit v004 fallback"
          % (len(copies), ", ".join(c[0] for c in copies), n_fb))


main()
