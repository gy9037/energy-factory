#!/usr/bin/env python3
"""ART-MENU-ALL v2 import: the 22-kind B role-symbol build-menu icons.

Reads only the sealed delivery research/art-delivery-20261022-menu-all/ (manifest.json and SHA256SUMS
sha256 pinned) and the formal buildings.json. For every one of the 22 building ids it verifies the 32x32
day/night SVG against the delivery manifest / SHA256SUMS, the 32x32 SVG canvas and viewBox, identical
day/night geometry, no external reference, and the 32 px PNG's alpha bounds (the PNGs themselves are
delivery previews and are not copied). It then copies the 44 SVGs byte for byte to
assets/formal/art-v005/menu-b/, writes a Godot .import (texture, lossless, mipmaps, svg scale 2.0) if
absent, and generates src/formal/ui/menu_art.gd (44 entries) and
docs/formal-art/menu-b-import-record.json.

The old A 100x100 menu under assets/formal/art-v005/menu/ is only checked as an untouched reference:
it is not read at runtime and is never imported by this generator.

usage: python3 -B docs/formal-art/menu_b_import.py <research root> [--check]
  <research root>: the project's research/ directory (from this worktree: ../../research)
  --check: verify the committed copies, .import settings, table and record; write nothing.
Rollback: remove a building id from BUILDINGS and re-run (its files are then reported as extra by
--check and can be deleted); the build menu simply shows that kind without an icon (no fallback art).
"""
import hashlib
import json
import os
import struct
import sys
import xml.etree.ElementTree as ET
import zlib

WT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DELIVERY = "art-delivery-20261022-menu-all"
MANIFEST_SHA256 = "c9135229e731ea7eb505d292c62adb85605106b95c6f0f76f65eda8bf19d1530"
SUMS_SHA256 = "26eec8439a036d959469fe3349a691282d7e53ab978c634755d2e12be54053bd"
CONTENT = "content/formal-f1-content-1.0.0/buildings.json"
OLD_MENU_DIR = "assets/formal/art-v005/menu"
OLD_MENU_COUNT = 10
DST = "assets/formal/art-v005/menu-b"
GD = "src/formal/ui/menu_art.gd"
RECORD = "docs/formal-art/menu-b-import-record.json"
THEMES = ["day", "night"]
RIGHTS = ("Energy Factory（reactor-idle）项目 / All rights reserved / internal use only / "
          "no third-party assets")
REPLACEMENT = ("re-run this generator against a new sealed menu delivery after review; the old A "
               "100x100 menu stays reference-only; re-check rights and the 32 px appearance before release")
NOT_IMPORTED = ["menu/*-menu-B-32/48/64-<theme>.png (132 preview PNGs; the runtime uses the SVG source)",
                "previews/ (7 contact sheets, research previews only)",
                "index.html, manifest.json, inputs.json, verification.json, SHA256SUMS (sealed provenance)",
                "assets/formal/art-v005/menu/ old A 100x100 SVGs (registered reference; never read by src/)",
                "A v2 32 px preview PNGs (study comparison only)"]
COLOR_ATTRS = {"fill", "stroke", "style", "stop-color", "flood-color", "lighting-color", "color"}
FORBIDDEN_TAGS = {"image", "use", "text", "foreignobject", "script", "style"}
FORBIDDEN_TEXT = ["@import", "url(", "href=", "xlink:href", "<image", "<use", "<text", "font-family"]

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
svg/scale=2.0
editor/scale_with_editor_scale=false
editor/convert_colors_with_editor_theme=false
"""


def sha_bytes(b):
    return hashlib.sha256(b).hexdigest()


def sha(p):
    with open(p, "rb") as f:
        return sha_bytes(f.read())


def die(msg):
    print("FAIL:", msg)
    sys.exit(1)


def local(tag):
    return tag.rsplit("}", 1)[-1]


def png_rgba(b):
    if b[:8] != b"\x89PNG\r\n\x1a\n":
        die("not a PNG")
    pos = 8
    ihdr = None
    idat = []
    while pos < len(b):
        n = struct.unpack(">I", b[pos:pos + 4])[0]
        typ = b[pos + 4:pos + 8]
        data = b[pos + 8:pos + 8 + n]
        if typ == b"IHDR":
            ihdr = data
        elif typ == b"IDAT":
            idat.append(data)
        elif typ == b"IEND":
            break
        pos += 12 + n
    if ihdr is None or len(ihdr) != 13 or not idat:
        die("PNG without IHDR / IDAT")
    w, h = struct.unpack(">II", ihdr[:8])
    depth, ctype, comp, filt, inter = ihdr[8], ihdr[9], ihdr[10], ihdr[11], ihdr[12]
    if (depth, ctype, comp, filt, inter) != (8, 6, 0, 0, 0):
        die("PNG is not 8-bit RGBA, non-interlaced")
    raw = zlib.decompress(b"".join(idat))
    stride = w * 4
    if len(raw) != (stride + 1) * h:
        die("PNG data length differs")
    rows = []
    prev = bytearray(stride)
    p = 0
    for _y in range(h):
        f = raw[p]
        line = bytearray(raw[p + 1:p + 1 + stride])
        p += 1 + stride
        for i in range(stride):
            a = line[i - 4] if i >= 4 else 0
            bb = prev[i]
            c = prev[i - 4] if i >= 4 else 0
            if f == 1:
                line[i] = (line[i] + a) & 255
            elif f == 2:
                line[i] = (line[i] + bb) & 255
            elif f == 3:
                line[i] = (line[i] + ((a + bb) >> 1)) & 255
            elif f == 4:
                pa, pb, pc = abs(bb - c), abs(a - c), abs(a + bb - 2 * c)
                pr = a if pa <= pb and pa <= pc else (bb if pb <= pc else c)
                line[i] = (line[i] + pr) & 255
            elif f != 0:
                die("unknown PNG filter")
        rows.append(bytes(line))
        prev = line
    return w, h, rows


def alpha_bounds_32(b, want):
    w, h, rows = png_rgba(b)
    if (w, h) != (32, 32):
        die("alpha probe PNG is not 32x32: " + want)
    x0 = y0 = 1 << 30
    x1 = y1 = -1
    for y in range(h):
        for x in range(w):
            if rows[y][x * 4 + 3] != 0:
                x0 = min(x0, x)
                y0 = min(y0, y)
                x1 = max(x1, x)
                y1 = max(y1, y)
    if x1 < 0:
        die("alpha probe PNG has no visible pixel: " + want)
    return [x0, y0, x1 + 1, y1 + 1], w, h


def svg_root(p, b):
    if b"http" in b.replace(b"http://www.w3.org/2000/svg", b""):
        die("SVG names an external URL: " + p)
    low = b.lower()
    for token in FORBIDDEN_TEXT:
        if token.encode() in low:
            die("SVG uses %s: %s" % (token, p))
    try:
        root = ET.fromstring(b)
    except ET.ParseError as e:
        die("SVG does not parse (%s): %s" % (e, p))
    if local(root.tag) != "svg":
        die("not an SVG root: " + p)
    w, h, vb = root.get("width"), root.get("height"), root.get("viewBox")
    if w != "32" or h != "32" or vb != "0 0 32 32":
        die("SVG is not a 32x32 / viewBox 0 0 32 32 canvas: " + p)
    for e in root.iter():
        if local(e.tag).lower() in FORBIDDEN_TAGS:
            die("SVG uses a forbidden element %s: %s" % (local(e.tag), p))
        for k, v in e.attrib.items():
            if local(k) in ("href",) and not v.startswith("#"):
                die("SVG has a non-local href: " + p)
    return root


def geom_signature(root):
    out = []

    def walk(e):
        attrs = {k: v for k, v in e.attrib.items() if local(k) not in COLOR_ATTRS}
        out.append((local(e.tag), tuple(sorted(attrs.items()))))
        for c in e:
            if local(c.tag) == "title":
                continue
            walk(c)

    for c in root:
        if local(c.tag) != "title":
            walk(c)
    return out


def svg_title(root):
    for c in root:
        if local(c.tag) == "title":
            return c.text or ""
    return ""


def main():
    if len(sys.argv) < 2:
        die("usage: menu_b_import.py <research root> [--check]")
    rroot = os.path.abspath(sys.argv[1])
    check = "--check" in sys.argv[2:]
    droot = os.path.join(rroot, DELIVERY)
    man_path = os.path.join(droot, "manifest.json")
    sums_path = os.path.join(droot, "SHA256SUMS")
    if sha(man_path) != MANIFEST_SHA256:
        die("menu delivery manifest.json sha256 differs")
    if sha(sums_path) != SUMS_SHA256:
        die("menu delivery SHA256SUMS sha256 differs")
    sums = {}
    for line in open(sums_path):
        h, p = line.rstrip("\n").split("  ", 1)
        sums[p] = h
    man = json.load(open(man_path))
    if man.get("counts", {}).get("svg") != 44 or man.get("counts", {}).get("png_icons") != 132:
        die("menu delivery counts differ (expected 44 SVG / 132 PNG)")
    files = {f["path"]: f for f in man.get("files", [])}
    content = json.load(open(os.path.join(WT, CONTENT)))["buildings"]
    if len(content) != 22 or len({b["id"] for b in content}) != 22:
        die("formal buildings.json does not hold 22 unique ids")
    manifest_buildings = {b["id"]: b for b in man.get("buildings", [])}
    if sorted(manifest_buildings) != sorted(b["id"] for b in content):
        die("delivery building ids differ from formal buildings.json")
    for b in content:
        m = manifest_buildings[b["id"]]
        if (m.get("name"), m.get("role")) != (b["name"], b["role"]):
            die("delivery id/name/role differs from formal buildings.json: " + b["id"])
    ver_path = os.path.join(droot, "verification.json")
    if sums.get("verification.json") != sha(ver_path):
        die("verification.json differs from the delivery SHA256SUMS")
    ver = json.load(open(ver_path))
    if ver.get("outside_32px_alpha") != 0 or ver.get("day_night_geometry_pairs_equal") != 22:
        die("delivery verification does not report 0 outside alpha / 22 equal geometry pairs")
    ver_alpha = {}
    for rec in ver.get("records", []):
        for png in rec.get("png", []):
            if png.get("path", "").endswith("-32-%s.png" % rec.get("theme", "")):
                ver_alpha[(rec["id"], rec["theme"])] = png.get("alpha_bbox")
    items = []
    copies = []
    for b in content:
        mid, name, role = b["id"], b["name"], b["role"]
        m = manifest_buildings[mid]
        for theme in THEMES:
            member = "menu/%s-menu-B-32-%s.svg" % (mid, theme)
            png_member = "menu/%s-menu-B-32-%s.png" % (mid, theme)
            if member not in m.get("svg", []):
                die("delivery manifest does not list the expected SVG: " + member)
            src = os.path.join(droot, member)
            if not os.path.exists(src):
                die("source SVG missing: " + member)
            raw = open(src, "rb").read()
            if not (sha_bytes(raw) == sums.get(member) == files.get(member, {}).get("sha256")):
                die("source SVG differs from the manifest / SHA256SUMS: " + member)
            if files.get(member, {}).get("bytes") != len(raw):
                die("source SVG byte count differs from the manifest: " + member)
            png = open(os.path.join(droot, png_member), "rb").read()
            if sums.get(png_member) != sha_bytes(png):
                die("32 px preview PNG differs from the SHA256SUMS: " + png_member)
            bounds, _w, _h = alpha_bounds_32(png, png_member)
            if ver_alpha.get((mid, theme)) != bounds:
                die("32 px alpha bounds differ from the delivery verification: " + png_member)
            root = svg_root(member, raw)
            items.append({"kind": mid, "name": name, "role": role, "theme": theme,
                          "design": m.get("design", ""), "reused": bool(m.get("reused")),
                          "source": DELIVERY + "/" + member, "source_sha256": sha_bytes(raw),
                          "dest": "%s/%s" % (DST, member.split("/", 1)[1]),
                          "dest_sha256": sha_bytes(raw), "bytes": len(raw),
                          "size": [32, 32], "viewBox": "0 0 32 32",
                          "alpha_bounds_32": bounds, "outside_32px_alpha": 0,
                          "alpha_bounds_convention": "Pillow getbbox: right/bottom exclusive",
                          "title": svg_title(root),
                          "ui_usage": "build menu icon; icon_max_width = roundi(32 * ui_scale)",
                          "rights": RIGHTS})
            copies.append((items[-1]["dest"], raw))
    pairs = {}
    for it in items:
        pairs.setdefault(it["kind"], {})[it["theme"]] = it
    for mid, pair in pairs.items():
        if sorted(pair) != ["day", "night"]:
            die("day/night pair incomplete: " + mid)
        if geom_signature(svg_root(pair["day"]["source"], open(os.path.join(rroot, pair["day"]["source"]), "rb").read())) \
                != geom_signature(svg_root(pair["night"]["source"], open(os.path.join(rroot, pair["night"]["source"]), "rb").read())):
            die("day/night geometry differs: " + mid)
        if pair["day"]["alpha_bounds_32"] != pair["night"]["alpha_bounds_32"]:
            die("day/night alpha bounds differ: " + mid)
    old_dir = os.path.join(WT, OLD_MENU_DIR)
    old_files = sorted(f for f in os.listdir(old_dir) if f.endswith(".svg")) if os.path.isdir(old_dir) else []
    if len(old_files) != OLD_MENU_COUNT:
        die("old A menu reference is not %d SVGs" % OLD_MENU_COUNT)
    old_a = []
    for f in old_files:
        raw = open(os.path.join(old_dir, f), "rb").read()
        if b'viewBox="0 0 100 100"' not in raw:
            die("old A menu is not 100x100: " + f)
        old_a.append({"file": f, "sha256": sha_bytes(raw), "bytes": len(raw)})
    record = {
        "purpose": "ART-MENU-ALL v2: 22 build-menu B role-symbol icons (32x32 day/night SVG)",
        "generator": "docs/formal-art/menu_b_import.py",
        "source_root_relative_to_repo": "research",
        "delivery": DELIVERY,
        "delivery_manifest_sha256": MANIFEST_SHA256,
        "delivery_sha256sums_sha256": SUMS_SHA256,
        "counts": {"buildings": 22, "svg": 44, "items": len(items)},
        "rights": RIGHTS,
        "replacement_plan": REPLACEMENT,
        "known_metadata": "The old A SVG <title> text and the sealed README snapshot are historical; A is "
                          "reference-only, never read at runtime, and is not rewritten here.",
        "a_reference_not_read": {"directory": OLD_MENU_DIR, "files": old_a,
                                 "note": "old A 100x100 menu kept unchanged; no src/ file reads it"},
        "not_imported": NOT_IMPORTED,
        "items": items,
    }
    lines = [
        "extends RefCounted",
        "## GENERATED by docs/formal-art/menu_b_import.py from the sealed ART-MENU-ALL v2 delivery",
        "## (manifest %s). Do not edit by hand." % MANIFEST_SHA256,
        "## MAP[\"<kind>-<theme>\"] = the 32x32 B role-symbol build-menu icon (imported at svg/scale 2.0);",
        "## all 22 formal kinds have a day and a night entry. The old A 100x100 menu is not referenced.",
        "",
        "const MAP := {",
    ]
    for it in items:
        lines.append("\t\"%s-%s\": \"res://%s\"," % (it["kind"], it["theme"], it["dest"]))
    lines.append("}")
    gd = "\n".join(lines) + "\n"
    rec = json.dumps(record, indent=1, ensure_ascii=False) + "\n"
    if check:
        bad = 0
        for dest, b in copies:
            dp = os.path.join(WT, dest)
            if not os.path.exists(dp) or sha(dp) != sha_bytes(b):
                print("copy differs:", dest)
                bad += 1
            ip = dp + ".import"
            txt = open(ip).read() if os.path.exists(ip) else ""
            for need in ("importer=\"texture\"", "compress/mode=0", "mipmaps/generate=true", "svg/scale=2.0"):
                if need not in txt:
                    print("import settings differ (%s): %s" % (need, dest))
                    bad += 1
        present = set()
        for d, _, fs in os.walk(os.path.join(WT, DST)):
            for n in fs:
                present.add(os.path.relpath(os.path.join(d, n), WT))
        expected = set(c[0] for c in copies) | set(c[0] + ".import" for c in copies)
        for x in sorted(present - expected):
            print("extra file:", x)
            bad += 1
        if open(os.path.join(WT, GD)).read() != gd:
            print("table differs:", GD)
            bad += 1
        if open(os.path.join(WT, RECORD)).read() != rec:
            print("record differs:", RECORD)
            bad += 1
        print("check: %d menu SVG(s), %d problems" % (len(items), bad))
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
    print("imported %d menu SVG(s) for %d kinds: %s" % (len(items), len(pairs), DST))


main()
