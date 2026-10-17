#!/usr/bin/env python3
"""FT09 field terrain import (art batch A: F01 from v006; batch B: F02 from v009). Whitelist importer for the user-confirmed
six-field art, per research/2026-10-16-FT09-art-baseline-index.md §2-§3 and
research/FT09-art-baseline-20261016/runtime-selection.json.

Render mode: one whole native composite PNG per field (never also the crop tiles; never a per-cell
raster of the SVG). Only the PNG is copied into the product; the field SVG source and tile-index.json
are verified and recorded as provenance but not copied. Nothing is read from overlays/, sheets/,
checks/ or authoring/ (the mask proposal is review-only and never runtime data).

Steps per field: the delivery ZIP sha256 must equal the index value; its manifest.json sha256 must
equal the index value; the whitelisted members are extracted to a temporary staging directory (never
into the product tree), each must match the ZIP's own SHA256SUMS line and the runtime-selection
sha256; the PNG size must equal the FT-01 grid x 100x75 art cells; the SVG sha256 must equal
tile-index artwork_before_split_sha256. Only then the PNG is copied to a versioned product directory,
a Godot .import (mipmaps, lossless) is written if absent, and the table src/formal/ui/field_art.gd and
the record docs/formal-art/fields-import-record.json are generated.

usage: python3 -B docs/formal-art/field_import.py <research root> [--check]
  <research root>: the project's research/ directory (from this worktree: ../../research)
  --check: verify the committed copies, .import settings, table and record; write nothing.
Rollback: remove a field's line from FIELDS and re-run (its directory is then reported as extra by
--check and can be deleted); a field without a WHOLE entry draws the B01 v004 per-cell components.
"""
import hashlib
import json
import os
import shutil
import struct
import sys
import tempfile
import zipfile

WT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SELECTION = "FT09-art-baseline-20261016/runtime-selection.json"
BASELINE_SUMS = "FT09-art-baseline-20261016/SHA256SUMS"
DELIVERIES = "RI-P5-formal-art-draft/deliveries"
# (field, delivery ZIP, ZIP sha256, manifest.json sha256, version) - values from the baseline index §2.
FIELDS = [
    ("F01", "FT09-B03-redraw-v006-grassland.zip",
     "257144f30584523f9fdce40f8c87bb65a8c4e8a3d02d720f693e9cf098612ecf",
     "e038a8aed29fca5fee2a2693537739b9835c866e738a807087b09d0b4d25758b", "v006"),
    ("F02", "FT09-B03-F02-grassy-relief-v009.zip",
     "9760524acd31a8f0b553d93719a692d58e408fa30f89a207bd2c44ee255b85e7",
     "e51cbb81ccb50cc99149ccc721401121e1be391ba934b4c790f3191e322e150d", "v009"),
]
DST = "assets/formal/fields"
GD = "src/formal/ui/field_art.gd"
RECORD = "docs/formal-art/fields-import-record.json"
CONTENT = "content/formal-f1-content-1.0.0/fields.json"
ART_CELL = (100, 75)
NOT_IMPORTED = ["tiles/<F>/*.png and *-gutter.png (whole-PNG mode; never both)",
                "sources/fields/<F>-whole-day.svg (provenance only, not a runtime resource)",
                "tiles/<F>/tile-index.json (provenance only)",
                "overlays/<F>-occupancy-day.*, overlays/<F>-mask-proposal.json (review-only, not runtime data)",
                "sheets/, checks/, authoring/, layers/, sources/domains/",
                "night terrain (none delivered; the day composite is drawn in both themes)"]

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
"""


def sha_bytes(b):
    return hashlib.sha256(b).hexdigest()


def sha(p):
    with open(p, "rb") as f:
        return sha_bytes(f.read())


def die(msg):
    print("FAIL:", msg)
    sys.exit(1)


def png_info(b):
    if b[:8] != b"\x89PNG\r\n\x1a\n" or b[12:16] != b"IHDR":
        die("not a PNG")
    w, h = struct.unpack(">II", b[16:24])
    return {"width": w, "height": h, "bit_depth": b[24], "color_type": b[25]}


def main():
    if len(sys.argv) < 2:
        die("usage: field_import.py <research root> [--check]")
    rroot = os.path.abspath(sys.argv[1])
    check = "--check" in sys.argv[2:]
    sums = {}
    for line in open(os.path.join(rroot, BASELINE_SUMS)):
        h, p = line.rstrip("\n").split("  ", 1)
        sums[p] = h
    sel_path = os.path.join(rroot, SELECTION)
    if sums.get("runtime-selection.json") != sha(sel_path):
        die("runtime-selection.json differs from the baseline SHA256SUMS")
    sel = {t["id"]: t for t in json.load(open(sel_path))["terrain"]}
    content = json.load(open(os.path.join(WT, CONTENT)))
    grid = {f["id"]: (f["width"], f["height"]) for f in content["fields"]}
    fields = []
    copies = []  # (dest rel, bytes)
    for fid, zname, zsha, msha, ver in FIELDS:
        t = sel[fid]
        pkg_dir = t["whole"].split("/")[-4]
        if t["tile_index"].split("/")[-4] != pkg_dir:
            die("whole and tile index from different packages: " + fid)
        zpath = os.path.join(rroot, DELIVERIES, zname)
        if sha(zpath) != zsha:
            die("delivery ZIP sha256 differs: " + zname)
        members = {"png": "previews/fields/%s-whole-day.png" % fid,
                   "svg": "sources/fields/%s-whole-day.svg" % fid,
                   "tile_index": "tiles/%s/tile-index.json" % fid,
                   "manifest": "manifest.json", "sums": "SHA256SUMS"}
        if t["whole"].split(pkg_dir + "/", 1)[1] != members["png"] or \
                t["tile_index"].split(pkg_dir + "/", 1)[1] != members["tile_index"]:
            die("runtime-selection paths differ from the whitelist: " + fid)
        stage = tempfile.mkdtemp(prefix="field-import-%s-" % fid)
        try:
            with zipfile.ZipFile(zpath) as z:
                names = set(z.namelist())
                for k, m in members.items():
                    if m not in names:
                        die("member missing (flat ZIP expected): " + m)
                    z.extract(m, stage)
            data = {k: open(os.path.join(stage, m), "rb").read() for k, m in members.items()}
        finally:
            shutil.rmtree(stage)
        if sha_bytes(data["manifest"]) != msha:
            die("manifest.json sha256 differs: " + zname)
        zsums = {}
        for line in data["sums"].decode().splitlines():
            h, p = line.split("  ", 1)
            zsums[p] = h
        for k in ("png", "svg", "tile_index"):
            if zsums.get(members[k]) != sha_bytes(data[k]):
                die("ZIP SHA256SUMS mismatch: " + members[k])
        if sha_bytes(data["png"]) != t["whole_sha256"] or sha_bytes(data["tile_index"]) != t["tile_index_sha256"]:
            die("runtime-selection sha256 mismatch: " + fid)
        ti = json.loads(data["tile_index"])
        if ti.get("artwork_before_split_sha256") != sha_bytes(data["svg"]):
            die("tile-index artwork_before_split_sha256 is not the field SVG: " + fid)
        info = png_info(data["png"])
        gw, gh = grid[fid]
        if (info["width"], info["height"]) != (gw * ART_CELL[0], gh * ART_CELL[1]):
            die("PNG %dx%d is not the %dx%d grid of 100x75 cells: %s" % (info["width"], info["height"], gw, gh, fid))
        dest = "%s/%s-%s/%s-whole-day.png" % (DST, fid, ver, fid)
        copies.append((dest, data["png"]))
        fields.append({
            "field": fid, "version": ver, "render_mode": "whole native composite PNG (tiles not imported)",
            "package_zip": DELIVERIES + "/" + zname, "package_zip_sha256": zsha,
            "manifest_sha256": msha, "zip_sha256sums_sha256": sha_bytes(data["sums"]),
            "research_dir": "RI-P5-formal-art-draft/" + pkg_dir,
            "source": members["png"], "dest": dest, "sha256": sha_bytes(data["png"]),
            "bytes": len(data["png"]), "png": info, "grid": [gw, gh], "art_cell": list(ART_CELL),
            "anchor": [0, 0], "themes": ["day"],
            "provenance_not_copied": {members["svg"]: sha_bytes(data["svg"]),
                                      members["tile_index"]: sha_bytes(data["tile_index"])},
        })
    record = {
        "purpose": "FT09 field terrain import (whole-field day composites)",
        "generator": "docs/formal-art/field_import.py",
        "source_root_relative_to_repo": "research",
        "runtime_selection": SELECTION, "runtime_selection_sha256": sha(sel_path),
        "baseline_sha256sums_sha256": sha(os.path.join(rroot, BASELINE_SUMS)),
        "staging": "whitelisted ZIP members extracted to a temporary directory, verified, then removed",
        "display": "whole image anchored at cell (0,0); size = grid x 100x75 art units x 0.96 x map zoom = the map rect",
        "contract": "FT-01 v1.0.0 fields.json unchanged; the art mask proposals are not adopted (see "
                    + ", ".join("docs/formal-art/%s-%s-mask-diff.md" % (f[0], f[4]) for f in FIELDS) + ")",
        "rollback": "remove the field from FIELDS in the generator and re-run, then delete its directory; the field falls back to the B01 v004 per-cell terrain",
        "not_imported": NOT_IMPORTED,
        "fields": fields,
    }
    lines = [
        "extends RefCounted",
        "## GENERATED by docs/formal-art/field_import.py from the FT09 runtime selection. Do not edit by hand.",
        "## WHOLE[field id] = whole-field day composite (art cell 100x75, anchor at cell (0,0)), drawn once",
        "## over the map rect (0.96 x map zoom). Fields not listed keep the B01 v004 per-cell terrain.",
        "",
        "const ART_CELL := Vector2i(%d, %d)" % ART_CELL,
        "const WHOLE := {",
    ]
    for f in fields:
        lines.append("\t\"%s\": \"res://%s\"," % (f["field"], f["dest"]))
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
            if "mipmaps/generate=true" not in txt or "compress/mode=0" not in txt:
                print("import settings differ:", dest); bad += 1
        present = set()
        for d, _, fs in os.walk(os.path.join(WT, DST)):
            for n in fs:
                present.add(os.path.relpath(os.path.join(d, n), WT))
        expected = set(c[0] for c in copies) | set(c[0] + ".import" for c in copies)
        for x in sorted(present - expected):
            print("extra file:", x); bad += 1
        if open(os.path.join(WT, GD)).read() != gd:
            print("table differs:", GD); bad += 1
        if open(os.path.join(WT, RECORD)).read() != rec:
            print("record differs:", RECORD); bad += 1
        print("check: %d field(s), %d problems" % (len(fields), bad))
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
    print("imported %d field(s): %s" % (len(fields), ", ".join(c[0] for c in copies)))


main()
