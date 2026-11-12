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

Night (ART-N2/N3 v2, research/2026-10-22-art-integration-plan.md and
decisions/2026-10-22-art-night-warm-random-lights.md): NIGHT lists whole-field v2 night composites from the
sealed delivery research/art-delivery-20261022-night/ (manifest.json and SHA256SUMS sha256 pinned). Gates:
the PNG sha256 = delivery SHA256SUMS = manifest N2 night_png sha256; the N2 night_svg sha256 = manifest =
SHA256SUMS; the N2 input day PNG sha256 = this field's imported day composite and the input day SVG sha256 =
its recorded provenance SVG; same size as the day composite; the fixed seed, 45 % probability and every
per-opening draw / on state recomputed from SHA256(seed|field|element_index); the lit / total / fully dark
counts agree. F01 also records the superseded old A2 composite (pinned old delivery manifest, output sha256
and role). F02 is added; F03-F06 are not imported (no product day composite / no enabled field).
The copy goes next to the day composite and the table gets WHOLE_NIGHT; a field without a WHOLE_NIGHT entry
draws its day composite in both themes (no filter). Rollback: drop the field from NIGHT and re-run.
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
# ART-N2/N3 v2 seals (research/2026-10-22-art-integration-plan.md appendix): the night delivery manifest and
# its SHA256SUMS, the fixed warm-light seed and the independent per-opening probability.
NIGHT_DELIVERY = "art-delivery-20261022-night"
N2_MANIFEST_SHA256 = "952ba395ba9607e95cd7a5644ecf583df4a8204f14b27f765b08ce7ba4a2590c"
N2_SUMS_SHA256 = "75e7c462ea04b973855e66e7bf511c21e08b16067b7798f8468876b85e9d8062"
N2_SEED = "ART-N3-20261022-1802-warm-v1"
N2_PROBABILITY = 0.45
# (field, delivery member) - v2 night composites shipped in this slice (F03-F06 not imported).
NIGHT = [
    ("F01", "N2/F01-whole-night.png"),
    ("F02", "N2/F02-whole-night.png"),
]
# Old A2 seal (superseded for F01 by v2): used only to record and verify what was replaced.
OLD_A2_DELIVERY = "art-delivery-20261022"
OLD_A2_MANIFEST_SHA256 = "b56dc70b837f7ea28826c5fb11cab36d1c851943795a35fb6ebb5f590ce3573e"
OLD_A2_MEMBER = "A2/F01-whole-night-pilot.png"
OLD_A2_SHA256 = "beb460036540bd8893e375c77447c1d7f528359fca01fdce83e23d6ca2a1cd76"
OLD_A2_ROLE = "A recommended"
RIGHTS = ("Energy Factory（reactor-idle）项目 / All rights reserved / internal use only / "
          "no third-party assets")
REPLACEMENT = ("re-run this generator against a new sealed N2/N3 delivery after review; never edit the day "
               "composites or the sealed research files; re-check rights before any release")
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
                "N2 F03-F06 night composites (no product day whole composite / no enabled field; not imported)",
                "N2 night SVG sources (provenance only, not copied)",
                "N3 12 thumbnail PNGs (research previews; the runtime thumbnail follows the art theme)",
                "superseded A2/F01-whole-night-pilot.* (old A2, replaced by the v2 N2 composite)"]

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
            "anchor": [0, 0], "themes": ["day", "night"] if fid in [n[0] for n in NIGHT] else ["day"],
            "provenance_not_copied": {members["svg"]: sha_bytes(data["svg"]),
                                      members["tile_index"]: sha_bytes(data["tile_index"])},
        })
    by_field = {f["field"]: f for f in fields}
    droot = os.path.join(rroot, NIGHT_DELIVERY)
    nman_path = os.path.join(droot, "manifest.json")
    nsums_path = os.path.join(droot, "SHA256SUMS")
    if sha(nman_path) != N2_MANIFEST_SHA256:
        die("v2 night delivery manifest.json sha256 differs")
    if sha(nsums_path) != N2_SUMS_SHA256:
        die("v2 night delivery SHA256SUMS sha256 differs")
    nsums = {}
    for line in open(nsums_path):
        h, p = line.rstrip("\n").split("  ", 1)
        nsums[p] = h
    nman = json.load(open(nman_path))
    n2 = nman.get("N2")
    if not isinstance(n2, dict) or not isinstance(n2.get("fields"), list):
        die("v2 night manifest has no N2 fields")
    n2f = {}
    for e in n2["fields"]:
        if e.get("field") in n2f:
            die("duplicate N2 field: " + str(e.get("field")))
        n2f[e.get("field")] = e
    if sorted(n2f) != ["F01", "F02", "F03", "F04", "F05", "F06"]:
        die("v2 night manifest does not list F01-F06: " + ", ".join(sorted(n2f)))
    for fid, e in n2f.items():
        light = e.get("lighting")
        if not isinstance(light, dict) or light.get("seed") != N2_SEED:
            die("v2 night seed differs: " + fid)
        states = light.get("states")
        if not isinstance(states, list) or not states:
            die("v2 night lighting states missing: " + fid)
        if light.get("total") != len(states):
            die("v2 night lighting total differs from its states: " + fid)
        seen = set()
        lit = 0
        for s in states:
            idx = s.get("element_index")
            if not isinstance(idx, int) or idx in seen:
                die("v2 night lighting element index invalid: " + fid)
            seen.add(idx)
            if abs(s.get("probability", -1) - N2_PROBABILITY) > 1e-12:
                die("v2 night lighting probability differs from 0.45: " + fid)
            draw = int(hashlib.sha256(("%s|%s|%d" % (N2_SEED, fid, idx)).encode()).hexdigest()[:16], 16) / float(1 << 64)
            if abs(draw - s.get("draw", -1)) > 1e-12:
                die("v2 night lighting draw is not SHA256(seed|field|index): " + fid)
            on = draw < N2_PROBABILITY
            if bool(s.get("on")) != on:
                die("v2 night lighting on state differs from its draw: " + fid)
            lit += 1 if on else 0
        if light.get("lit") != lit or not isinstance(light.get("fully_dark_buildings"), int) \
                or light.get("pools_follow_only_enabled_openings") is not True:
            die("v2 night lighting summary differs: " + fid)
    old_a2 = None
    oldroot = os.path.join(rroot, OLD_A2_DELIVERY)
    oldman_path = os.path.join(oldroot, "manifest.json")
    if sha(oldman_path) != OLD_A2_MANIFEST_SHA256:
        die("old A2 delivery manifest.json sha256 differs")
    oldout = json.load(open(oldman_path))["A2"]["outputs"].get(OLD_A2_MEMBER)
    if oldout is None or oldout.get("sha256") != OLD_A2_SHA256 or oldout.get("role") != OLD_A2_ROLE:
        die("old A2 output is not the pinned A recommended composite")
    oldbytes = open(os.path.join(oldroot, OLD_A2_MEMBER), "rb").read()
    if sha_bytes(oldbytes) != OLD_A2_SHA256:
        die("old A2 composite file differs from its manifest")
    old_a2 = {"delivery": OLD_A2_DELIVERY, "manifest_sha256": OLD_A2_MANIFEST_SHA256,
              "member": OLD_A2_MEMBER, "sha256": OLD_A2_SHA256, "bytes": len(oldbytes),
              "role": OLD_A2_ROLE, "replaced_by": "N2/F01-whole-night.png"}
    night = []
    for fid, member in NIGHT:
        e = n2f[fid]
        night_png = e.get("night_png") or {}
        night_svg = e.get("night_svg") or {}
        b = open(os.path.join(droot, member), "rb").read()
        if not (sha_bytes(b) == night_png.get("sha256") == nsums.get(member)):
            die("v2 night composite differs from the manifest / SHA256SUMS: " + member)
        svg_member = "N2/%s-whole-night.svg" % fid
        if night_svg.get("path", "").split(NIGHT_DELIVERY + "/", 1)[-1] != svg_member:
            die("v2 night SVG path differs: " + fid)
        svgb = open(os.path.join(droot, svg_member), "rb").read()
        if sha_bytes(svgb) != night_svg.get("sha256") or nsums.get(svg_member) != sha_bytes(svgb):
            die("v2 night SVG differs from the manifest / SHA256SUMS: " + svg_member)
        day = by_field[fid]
        input_shas = [i.get("sha256") for i in e.get("inputs", [])]
        day_svg_sha = day["provenance_not_copied"]["sources/fields/%s-whole-day.svg" % fid]
        if day["sha256"] not in input_shas or day_svg_sha not in input_shas:
            die("v2 night composite is not derived from the imported day composite: " + fid)
        if e.get("day_render_max_diff") != 0 or e.get("restored_geometry_render_max_diff") != 0 \
                or e.get("all_original_geometry_attributes_unchanged") is not True:
            die("v2 night composite does not preserve the day geometry: " + fid)
        info = png_info(b)
        if [info["width"], info["height"]] != [day["png"]["width"], day["png"]["height"]] \
                or e.get("size") != [info["width"], info["height"]]:
            die("v2 night composite size differs from the day composite: " + fid)
        if fid == "F01" and sha_bytes(b) == OLD_A2_SHA256:
            die("F01 still carries the superseded A2 composite")
        light = e["lighting"]
        dest = "%s/%s-%s/%s-whole-night.png" % (DST, fid, day["version"], fid)
        copies.append((dest, b))
        entry = {"field": fid, "source": NIGHT_DELIVERY + "/" + member,
                 "delivery": NIGHT_DELIVERY, "v2": True,
                 "manifest_sha256": N2_MANIFEST_SHA256,
                 "delivery_sha256sums_sha256": N2_SUMS_SHA256,
                 "method": "N2/N3 v2 (vector night recolour + warm random window/door lights; user choice 2026-10-22)",
                 "seed": light["seed"], "probability": N2_PROBABILITY,
                 "lighting": {"algorithm": light["algorithm"], "lit": light["lit"], "total": light["total"],
                              "off": light["total"] - light["lit"],
                              "fully_dark_buildings": light["fully_dark_buildings"],
                              "pools": light["lit"], "haloes": light["lit"],
                              "pools_follow_only_enabled_openings": True},
                 "derived_from_day_sha256": day["sha256"],
                 "dest": dest, "sha256": sha_bytes(b), "bytes": len(b), "png": info, "anchor": [0, 0],
                 "provenance_not_copied": {svg_member: sha_bytes(svgb)},
                 "rights": RIGHTS, "replacement_plan": REPLACEMENT}
        if fid == "F01":
            entry["superseded_old_a2"] = old_a2
        night.append(entry)
    record = {
        "purpose": "FT09 field terrain import (whole-field day composites; ART-N2/N3 v2 night composites for F01/F02)",
        "generator": "docs/formal-art/field_import.py",
        "source_root_relative_to_repo": "research",
        "runtime_selection": SELECTION, "runtime_selection_sha256": sha(sel_path),
        "baseline_sha256sums_sha256": sha(os.path.join(rroot, BASELINE_SUMS)),
        "night_delivery": NIGHT_DELIVERY,
        "night_manifest_sha256": N2_MANIFEST_SHA256,
        "night_sha256sums_sha256": N2_SUMS_SHA256,
        "staging": "whitelisted ZIP members extracted to a temporary directory, verified, then removed",
        "display": "whole image anchored at cell (0,0); size = grid x 100x75 art units x 0.96 x map zoom = the map rect",
        "contract": "FT-01 v1.0.0 fields.json unchanged; the art mask proposals are not adopted (see "
                    + ", ".join("docs/formal-art/%s-%s-mask-diff.md" % (f[0], f[4]) for f in FIELDS) + ")",
        "rollback": "remove the field from FIELDS / NIGHT in the generator and re-run, then delete its directory; a field without WHOLE falls back to B01 v004 per-cell terrain, a field without WHOLE_NIGHT draws its day composite in both themes",
        "not_imported": NOT_IMPORTED,
        "rights": RIGHTS,
        "fields": fields,
        "night": night,
    }
    lines = [
        "extends RefCounted",
        "## GENERATED by docs/formal-art/field_import.py from the FT09 runtime selection and the ART-N2/N3 v2",
        "## night delivery (manifest %s). Do not edit by hand." % N2_MANIFEST_SHA256,
        "## WHOLE[field id] = whole-field day composite (art cell 100x75, anchor at cell (0,0)), drawn once",
        "## over the map rect (0.96 x map zoom). Fields not listed keep the B01 v004 per-cell terrain.",
        "",
        "const ART_CELL := Vector2i(%d, %d)" % ART_CELL,
        "const WHOLE := {",
    ]
    for f in fields:
        lines.append("\t\"%s\": \"res://%s\"," % (f["field"], f["dest"]))
    lines.append("}")
    lines.append("## WHOLE_NIGHT[field id] = night composite, same size/anchor as WHOLE; fields not listed draw WHOLE in both themes.")
    lines.append("const WHOLE_NIGHT := {")
    for n in night:
        lines.append("\t\"%s\": \"res://%s\"," % (n["field"], n["dest"]))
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
        print("check: %d field(s), %d night, %d problems" % (len(fields), len(night), bad))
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
    print("imported %d field(s), %d night: %s" % (len(fields), len(night), ", ".join(c[0] for c in copies)))


main()
