#!/usr/bin/env python3
"""FT09 art batch D: B04 v004 state/motion layer. Whitelist importer per
research/2026-10-16-FT09-art-baseline-index.md §2/§8 and research/FT09-art-baseline-20261016/runtime-selection.json
("state_motion": the complete B04 v004, 939 asset pairs, display policy user-approved).

Only what the product draws is copied (byte copies, no transform):
  common    badge-{heat-broken,overheat,normal-expired,repairing,paused,auto-maintenance}-{day,night}  (12)
  overlays  <kind>-r<deg>-<theme>-{selected,hover}[-v005-proposal] for the building art the product draws
            in that combination (art_v005.gd MAP for v005 day/r0, else art_v004)                     (352)
  motion    wind-rotor (24), storage-charge/discharge (32), repair-progress (18)                      (74)
  wind-body g1-r<deg>-<theme>-rotorless (8)
Not copied, each with its reason in the record (the 939 add up): badge-disabled (no disable mechanic),
focus overlays (no keyboard device focus yet; the S7 grid cursor adds it), the 300 per-building
lifecycle overlays (the user-approved policy draws one fixed 22 px common badge per building, not the
per-building slot canvases), and the v004 selected/hover overlays of the five v005-drawn combinations.

Gates: delivery ZIP sha256 and manifest.json sha256 equal the index §2 values and runtime-selection;
the whitelisted members, extracted to a temporary staging directory (never into the product tree),
match the ZIP's SHA256SUMS, the runtime-selection sha256, asset-list.json and the research directory
original; every SVG has no namespace prefix, declares the SVG default namespace and has width/height
equal to its viewBox size; badges are 32x32, rotor frames 100x100, storage frames 44x100, repair
samples 64x16; each overlay's profile (profiles.json) has the viewBox, placement anchor and primary
status slot of the building geometry the product draws (art_v004.gd GEOM / art_v005.gd MAP) and the
FT-01 footprint rotation of content/buildings.json; each rotorless body is derived (rotorless-
derivatives.json) from the exact frozen v004 G1 file the product holds, has that file's canvas, and its
pivot / frame offset / frame centre are recorded; motion-contract.json and display-policy.json values
are read into the generated table, never typed by hand.

Outputs: assets/formal/art-b04/<category>/<original name>.svg (+ .import, svg scale 2.0, mipmaps, if
absent), src/formal/ui/art_b04.gd and docs/formal-art/b04-import-record.json.

usage: python3 -B docs/formal-art/b04_import.py <research root> [--check]
  <research root>: the project's research/ directory (from this worktree: ../../research)
  --check: verify the committed copies, .import settings, table and record; write nothing.
Rollback: delete assets/formal/art-b04, art_b04.gd and the record and revert field_view.gd /
selection_panel.gd / formal_main.gd to the previous commit (the frozen art-v004 states/ icons are unchanged).
"""
import hashlib
import json
import os
import re
import shutil
import sys
import tempfile
import zipfile

WT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SELECTION = "FT09-art-baseline-20261016/runtime-selection.json"
BASELINE_SUMS = "FT09-art-baseline-20261016/SHA256SUMS"
DELIVERIES = "RI-P5-formal-art-draft/deliveries"
# Delivery ZIP, ZIP sha256, manifest.json sha256 - index §2 rows 26 / 38.
ZIP = ("FT09-B04-state-motion-v004.zip",
       "6d939cbef5035328dc0451c0b1e23a4b83d6059796ade4ad95c6ed27db3f3468",
       "89c4772e305afb2d9d67b7b615b01ce6e3cca2e5d8809b997de760366758714f")
ASSET_PAIRS = 939
BADGE_MODES = ["heat-broken", "overheat", "normal-expired", "repairing", "paused", "auto-maintenance"]
OVERLAY_MODES = ["selected", "hover"]
LIFECYCLE = ["paused", "overheat", "normal-expired", "heat-broken", "repairing", "auto-maintenance"]
THEMES = ["day", "night"]
SIZES = {"common": [0, 0, 32, 32], "wind": [0, 0, 100, 100], "storage": [0, 0, 44, 100], "repair": [0, 0, 64, 16]}
DST = "assets/formal/art-b04"
GD = "src/formal/ui/art_b04.gd"
RECORD = "docs/formal-art/b04-import-record.json"
V004_GD = "src/formal/ui/art_v004.gd"
V005_GD = "src/formal/ui/art_v005.gd"
V004_RECORD = "docs/formal-art/v004-import-record.json"
CONTENT = "content/formal-f1-content-1.0.0/buildings.json"
SVG_SCALE = "2.0"
NS_SVG = "http://www.w3.org/2000/svg"
PKG_JSON = ["manifest.json", "SHA256SUMS", "asset-list.json", "profiles.json", "motion-contract.json",
            "display-policy.json", "checks/rotorless-derivatives.json"]
REASONS = {
    "disabled": "badge-disabled: no disable mechanic in the product (INTEGRATION §2: a generic UI part, not a new rule)",
    "focus": "focus overlay: the product has no keyboard device focus yet; the S7 grid cursor adds it (re-run with 'focus' in OVERLAY_MODES)",
    "lifecycle": "per-building lifecycle overlay: the user-approved policy draws one fixed 22 px common badge per building "
                 "(display-policy main_badge_screen_px, '+N', aggregation); the slot canvases are the authoring library "
                 "(INTEGRATION §2: not an instruction to show every icon)",
    "superseded": "v004 selected/hover overlay of a combination the product draws with v005 art (art_v005.gd MAP); "
                  "the v005 overlay of the same combination is imported instead",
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


def num(v):
    f = float(v)
    if f != int(f):
        die("non-integer SVG/profile value: %r" % (v,))
    return int(f)


def nums(xs):
    return [num(x) for x in xs]


def norm(cells):
    mx = min(c[0] for c in cells)
    my = min(c[1] for c in cells)
    return sorted([(c[0] - mx, c[1] - my) for c in cells], key=lambda p: (p[1], p[0]))


def rot90(cells):
    h = max(c[1] for c in cells) + 1
    return norm([(h - 1 - c[1], c[0]) for c in cells])


def svg_check(name, b):
    s = b.decode("utf-8")
    m = re.search(r"<svg\b[^>]*>", s)
    if not m or not s.startswith('<svg xmlns="%s"' % NS_SVG):
        die("root does not declare the SVG default namespace: " + name)
    if re.search(r"</?[A-Za-z_][\w.-]*:", s) or re.search(r"\sxmlns:[\w.-]+=", s):
        die("namespace prefix in " + name)
    attr = dict(re.findall(r'\s([\w:-]+)="([^"]*)"', m.group(0)))
    vb = nums(attr.get("viewBox", "").replace(",", " ").split())
    if len(vb) != 4 or [num(attr.get("width", "nan")), num(attr.get("height", "nan"))] != vb[2:]:
        die("SVG width/height differ from the viewBox: " + name)
    return m.group(0), vb


def gd_table(path, name):
    """Rows of a generated table: GEOM ("K": [[..]x4]) or MAP ("K-r0-day": ["res://..", ..])."""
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
        die("usage: b04_import.py <research root> [--check]")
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
    sm = rs["state_motion"]
    zname, zsha, msha = ZIP
    if sm["current_batch"] != "B04-v004" or sm["manifest_sha256"] != msha or sm["policy_user_approved"] is not True:
        die("runtime-selection state_motion is not the approved B04 v004")
    if sm["asset_pairs"] != ASSET_PAIRS or len(sm["assets"]) != ASSET_PAIRS:
        die("runtime-selection state_motion does not list %d assets" % ASSET_PAIRS)
    pkg_rel = sm["directory"].split("research/", 1)[1]
    pkg = os.path.join(rroot, pkg_rel)
    zpath = os.path.join(rroot, DELIVERIES, zname)
    if sha(zpath) != zsha:
        die("delivery ZIP sha256 differs: " + zname)

    v004 = gd_table(V004_GD, "GEOM")
    v005 = gd_table(V005_GD, "MAP")
    # Art integration A1 added the other 35 v005 combinations of the batch C kinds; the B04 package has v005
    # outlines only for the five batch C r0/day sources, so those 35 keep the v004 outline, drawn at its own v004
    # canvas from the same top-left (the A1 canvas is the v004 one + 18 px below the same anchor).
    v005c = {k: v for k, v in v005.items() if v[0].endswith("-v005-proposal.svg")}
    a1 = {k: v for k, v in v005.items() if k not in v005c}
    v004_files = {f["dest"]: f["sha256"] for f in json.load(open(os.path.join(WT, V004_RECORD)))["files"]}
    content = json.load(open(os.path.join(WT, CONTENT)))
    four = {}
    for b in content["buildings"]:
        f = [norm(b["footprint_r0"])]
        for _ in range(3):
            f.append(rot90(f[-1]))
        four[b["id"]] = f

    # Selection: every runtime-selection asset is either imported or listed as not imported with a reason.
    sel = {}
    for a in sm["assets"]:
        if a["id"] in sel:
            die("asset id twice: " + a["id"])
        if not a["path"].startswith(sm["directory"] + "/sources/"):
            die("asset outside the package sources: " + a["id"])
        sel[a["id"]] = a
    stage = tempfile.mkdtemp(prefix="b04-import-")
    try:
        with zipfile.ZipFile(zpath) as z:
            names = set(z.namelist())
            meta = {}
            for m in PKG_JSON:
                if m not in names:
                    die("member missing (flat ZIP expected): " + m)
                z.extract(m, stage)
                meta[m] = open(os.path.join(stage, m), "rb").read()
            if sha_bytes(meta["manifest.json"]) != msha:
                die("manifest.json sha256 differs")
            zsums = {}
            for line in meta["SHA256SUMS"].decode().splitlines():
                h, p = line.split("  ", 1)
                zsums[p] = h
            for m in PKG_JSON[1:]:
                if m != "SHA256SUMS" and (zsums.get(m) != sha_bytes(meta[m]) or sha(os.path.join(pkg, m)) != zsums[m]):
                    die("package file differs from the ZIP SHA256SUMS or the research copy: " + m)
            alist = {a["id"]: a for a in json.loads(meta["asset-list.json"])}
            if sorted(alist) != sorted(sel):
                die("asset-list.json ids differ from runtime-selection")
            profiles = json.loads(meta["profiles.json"])
            contract = json.loads(meta["motion-contract.json"])
            policy = json.loads(meta["display-policy.json"])
            rotorless = {(r["rotation"], r["theme"]): r for r in json.loads(meta["checks/rotorless-derivatives.json"])}

            files = []          # record rows
            copies = []         # (dest rel, bytes)
            skipped = {k: [] for k in REASONS}
            overlay = {}
            rotor = {}
            for aid in sorted(sel):
                a = sel[aid]
                al = alist[aid]
                member = a["path"][len(sm["directory"]) + 1:]
                cat = a["category"]
                reason = None
                if cat == "common":
                    if a["mode"] not in BADGE_MODES:
                        reason = "disabled"
                elif cat == "overlays":
                    p = profiles[al["profile"]]
                    key = "%s-r%d-%s" % (p["id"], p["rotation"], p["theme"])
                    if a["mode"] == "focus":
                        reason = "focus"
                    elif a["mode"] not in OVERLAY_MODES:
                        if a["mode"] not in LIFECYCLE:
                            die("unknown overlay mode: " + aid)
                        reason = "lifecycle"
                    elif (p["family"] == "v005-proposal") != (key in v005c):
                        if p["family"] != "v004-compatible":
                            die("v005 profile without a drawn v005 building: " + aid)
                        reason = "superseded"
                elif cat not in ("motion", "wind-body"):
                    die("unknown category: " + aid)
                if reason is not None:
                    skipped[reason].append(aid)
                    continue
                if member not in names:
                    die("member missing: " + member)
                z.extract(member, stage)
                b = open(os.path.join(stage, member), "rb").read()
                h = sha_bytes(b)
                if not (h == a["sha256"] == zsums.get(member) == al["source_sha256"]) or al["source"] != member:
                    die("sha256 differs (runtime-selection / ZIP SHA256SUMS / asset-list): " + aid)
                if sha(os.path.join(rroot, a["path"].split("research/", 1)[1])) != h:
                    die("research directory original differs: " + aid)
                tag, vb = svg_check(aid, b)
                if vb != nums(al["viewbox"]) or vb[2:] != nums(al["canvas"]):
                    die("asset-list viewBox/canvas differs: " + aid)
                row = {"id": aid, "category": cat, "source": pkg_rel + "/" + member, "sha256": h, "bytes": len(b)}
                if cat == "common":
                    if vb != SIZES["common"] or aid != "badge-%s-%s" % (a["mode"], al["theme"]):
                        die("badge geometry/name: " + aid)
                    row["mode"] = a["mode"]
                elif cat == "motion":
                    mo = a["motion"]
                    if vb != SIZES[mo]:
                        die("motion frame size: " + aid)
                    row["motion"] = mo
                    if mo == "wind":
                        if aid != "wind-rotor-%s-%02d" % (al["theme"], al["frame"]):
                            die("rotor frame name: " + aid)
                    elif mo == "storage":
                        if aid != "storage-%s-%s-%02d" % (al["direction"], al["theme"], al["frame"]):
                            die("storage frame name: " + aid)
                    else:
                        k = int(aid[-2:])
                        if aid != "repair-progress-%s-%02d" % (al["theme"], k) or contract["repair"]["fractions"][k] != al["fraction"]:
                            die("repair sample fraction: " + aid)
                        row["fraction"] = al["fraction"]
                elif cat == "wind-body":
                    rot = al["rotation"]
                    r = rotorless.get((rot, al["theme"]))
                    if r is None or r["target"] != member:
                        die("rotorless derivative entry missing: " + aid)
                    frozen = "assets/formal/art-v004/buildings/g1-r%d-%s-v004.svg" % (rot, al["theme"])
                    if v004_files.get(frozen) != r["source_sha256"] or sha(os.path.join(WT, frozen)) != r["source_sha256"]:
                        die("rotorless body is not derived from the product's frozen v004 G1: " + aid)
                    g = v004["G1"][rot // 90]
                    if vb != [0, 0, g[0], g[1]] or r["frame_center"] != [50, 50]:
                        die("rotorless body canvas differs from G1 GEOM: " + aid)
                    if r["frame_offset"] * 10 != num(r["pose_phase"]) or r["frame_offset"] != rot // 30:
                        die("rotor frame offset/pose phase: " + aid)
                    pv = nums(r["pivot"])
                    rotor["r%d-%s" % (rot, al["theme"])] = ["res://%s/%s" % (DST, member[len("sources/"):])] + pv + [r["frame_offset"]]
                    row["rotorless"] = {"derived_from": r["source"], "derived_from_sha256": r["source_sha256"],
                                        "product_frozen_copy": frozen, "deleted": r["deleted"], "pivot": pv,
                                        "frame_offset": r["frame_offset"], "frame_center": r["frame_center"]}
                if cat == "overlays":
                    kind, rot, theme = p["id"], p["rotation"], p["theme"]
                    if [rot, theme] != [al.get("rotation", rot), al.get("theme", theme)] or not aid.startswith(
                            "%s-r%d-%s-%s" % (kind.lower(), rot, theme, a["mode"])):
                        die("overlay name/profile differ: " + aid)
                    pvb = nums(p["viewbox"])
                    primary = nums(p["slots"]["primary"])
                    if key in v005c:
                        m5 = v005c[key]
                        geo = m5[1:]
                        if p["placement_anchor"] != [0, 0] or pvb[:2] != [-geo[2], -geo[3]]:
                            die("v005 overlay origin differs from art_v005 MAP: " + aid)
                    else:
                        geo = v004[kind][rot // 90]
                        if pvb[:2] != [0, 0] or nums(p["placement_anchor"]) != geo[2:4]:
                            die("v004 overlay anchor differs from art_v004 GEOM: " + aid)
                        if key in a1 and (a1[key][1] != geo[0] or a1[key][2] != geo[1] + 18 or a1[key][3:7] != geo[2:6]):
                            die("A1 building is not the v004 canvas + 18 px below the same anchors: " + aid)
                    if vb != pvb or pvb[2:] != geo[0:2]:
                        die("overlay canvas differs from the drawn building canvas: " + aid)
                    if [primary[0] - pvb[0], primary[1] - pvb[1]] != geo[4:6]:
                        die("profile primary slot differs from the drawn status anchor: " + aid)
                    if norm(p["footprint"]) != four[kind][rot // 90]:
                        die("profile footprint differs from the FT-01 rotation: " + aid)
                    overlay.setdefault(key, {})[a["mode"]] = "res://%s/%s" % (DST, member[len("sources/"):])
                    row.update({"mode": a["mode"], "profile": key, "family": p["family"],
                                "drawn_building": "art_v005" if key in v005c else (
                                    "art_v005 A1 (v004 outline at its v004 canvas, same top-left)" if key in a1 else "art_v004")})
                dest = "%s/%s" % (DST, member[len("sources/"):])
                row["dest"] = dest
                copies.append((dest, b))
                files.append(row)
    finally:
        shutil.rmtree(stage)

    n_skip = sum(len(v) for v in skipped.values())
    if len(files) + n_skip != ASSET_PAIRS:
        die("imported %d + not imported %d != %d" % (len(files), n_skip, ASSET_PAIRS))
    for key, o in overlay.items():
        if sorted(o) != sorted(OVERLAY_MODES):
            die("overlay modes incomplete: " + key)
    combos = set()
    for k, rows in v004.items():
        for ri in range(4):
            for t in THEMES:
                combos.add("%s-r%d-%s" % (k, ri * 90, t))
    if set(overlay) != combos:
        die("overlay table does not cover every drawn kind/rotation/theme: %s" % sorted(combos ^ set(overlay))[:6])
    if sorted(rotor) != sorted("r%d-%s" % (r, t) for r in (0, 90, 180, 270) for t in THEMES):
        die("rotor table incomplete")
    w, s, rp = contract["wind"], contract["storage"], contract["repair"]
    if w["frames"] != 12 or w["angles"] != list(range(0, 120, 10)) or w["period"] != 120:
        die("wind contract")
    if s["frames_per_direction"] != 8 or s["allowed_buildings"] != policy["storage"]["allowed_buildings"]:
        die("storage contract")
    if rp["fractions"] != [i / 8 for i in range(9)]:
        die("repair contract")
    if sorted(policy["priority"]) != sorted(BADGE_MODES[:5]):
        die("display-policy priority modes")
    hy, lv, bk = policy["hysteresis"], policy["initial_cell_width_levels"], policy["bucket_screen_px"]

    def q(v):
        return json.dumps(v).replace(", ", ",")

    lines = [
        "extends RefCounted",
        "## GENERATED by docs/formal-art/b04_import.py from the FT09 runtime selection (B04 v004 state/motion,",
        "## display policy user-approved 2026-10-16 20:25). Do not edit by hand; re-run the generator.",
        "## Values below come from the package display-policy.json, motion-contract.json and",
        "## checks/rotorless-derivatives.json; geometry is gated against art_v004.gd GEOM / art_v005.gd MAP.",
        "",
        "const DIR := \"res://%s/\"" % DST,
        "## Map badge: one per building at this fixed screen size (logical px), never scaled down.",
        "const BADGE_PX := %d" % policy["main_badge_screen_px"],
        "## Badge source box in canvas units; the profile primary slot (= status anchor) is its top-left.",
        "const BADGE_UNITS := %d" % SIZES["common"][2],
        "## Main badge order, most severe first (information order only).",
        "const PRIORITY := %s" % q(policy["priority"]),
        "const DETAIL_MIN := %d" % lv["detail_min"],
        "const OVERVIEW_BELOW := %d" % lv["overview_below"],
        "const DETAIL_EXIT_BELOW := %d" % hy["detail_exit_below"],
        "const DETAIL_ENTER_ABOVE := %d" % hy["detail_enter_above"],
        "const OVERVIEW_ENTER_BELOW := %d" % hy["overview_enter_below"],
        "const OVERVIEW_EXIT_ABOVE := %d" % hy["overview_exit_above"],
        "const BUCKET_COMPACT := %d" % bk["compact"],
        "const BUCKET_OVERVIEW := %d" % bk["overview"],
        "const STORAGE_KINDS := %s" % q(policy["storage"]["allowed_buildings"]),
        "const WIND_FRAMES := %d" % w["frames"],
        "const WIND_FPS := %d" % w["candidate_fps"],
        "const STORAGE_FRAMES := %d" % s["frames_per_direction"],
        "const REPAIR_FRACTIONS := %s" % q(rp["fractions"]),
        "## Rotor frame canvas (units); it is drawn with its centre on the pivot.",
        "const ROTOR_UNITS := %d" % SIZES["wind"][2],
        "const ROTOR_CENTER := %s" % q(list(rotorless[(0, "day")]["frame_center"])),
        "const STORAGE_UNITS := %s" % q(SIZES["storage"][2:]),
        "const REPAIR_UNITS := %s" % q(SIZES["repair"][2:]),
        "## ROTOR[\"r<deg>-<theme>\"] = [G1 rotorless body res, pivot x, y (canvas px), frame offset]",
        "const ROTOR := {",
    ]
    for k in sorted(rotor):
        lines.append("\t\"%s\": %s," % (k, q(rotor[k])))
    lines += ["}",
              "## OVERLAY[\"<kind>-r<deg>-<theme>\"] = [selected res, hover res]: ground outlines on the canvas of the",
              "## building art the product draws for that combination (same sprite rect).",
              "const OVERLAY := {"]
    for k in sorted(overlay):
        lines.append("\t\"%s\": %s," % (k, q([overlay[k]["selected"], overlay[k]["hover"]])))
    lines += ["}", "",
              "",
              "static func badge(mode: String, theme: String) -> String:",
              "\treturn \"%scommon/badge-%s-%s.svg\" % [DIR, mode, theme]",
              "", "",
              "static func rotor_frame(theme: String, i: int) -> String:",
              "\treturn \"%smotion/wind-rotor-%s-%02d.svg\" % [DIR, theme, i]",
              "", "",
              "## dir: \"charge\" or \"discharge\".",
              "static func storage_frame(dir: String, theme: String, i: int) -> String:",
              "\treturn \"%smotion/storage-%s-%s-%02d.svg\" % [DIR, dir, theme, i]",
              "", "",
              "static func repair_frame(theme: String, i: int) -> String:",
              "\treturn \"%smotion/repair-progress-%s-%02d.svg\" % [DIR, theme, i]"]
    gd = "\n".join(lines) + "\n"
    counts = {}
    for f in files:
        k = f["category"] + ("/" + f.get("mode", f.get("motion", "")) if f["category"] != "wind-body" else "")
        counts[k] = counts.get(k, 0) + 1
    record = {
        "purpose": "FT09 art batch D: B04 v004 state/motion layer (badges, interaction outlines, wind rotor, storage flow, repair progress)",
        "generator": "docs/formal-art/b04_import.py",
        "source_root_relative_to_repo": "research",
        "runtime_selection": SELECTION, "runtime_selection_sha256": sha(sel_path),
        "baseline_sha256sums_sha256": sha(os.path.join(rroot, BASELINE_SUMS)),
        "approval": rs["approval_record"],
        "policy_source": sm["policy_source"], "policy_user_approved": sm["policy_user_approved"],
        "policy_status_note": "the package display-policy.json / DISPLAY-STRATEGY.md still say 'PM proposal'; superseded by the "
                              "approval record and runtime-selection policy_user_approved=true (index §8: confirmed 2026-10-16 20:25)",
        "package_zip": DELIVERIES + "/" + zname, "package_zip_sha256": zsha, "manifest_sha256": msha,
        "package_directory": pkg_rel,
        "package_files_sha256": {m: sha_bytes(meta[m]) for m in PKG_JSON},
        "staging": "whitelisted ZIP members extracted to a temporary directory, verified, then removed",
        "copy_transform": "none (byte copies; gate: no namespace prefix in any copied SVG)",
        "svg_import_scale": float(SVG_SCALE),
        "asset_pairs": ASSET_PAIRS,
        "imported": {"count": len(files), "by_category": dict(sorted(counts.items()))},
        "not_imported": {k: {"count": len(v), "reason": REASONS[k], "ids": v} for k, v in skipped.items()},
        "drawn_building_art": {"v005_combinations": sorted(v005c),
                               "v005_a1_combinations_with_v004_outline": sorted(a1),
                               "else": "art_v004 GEOM (all 22 kinds x 4 rotations x 2 themes)"},
        "rotor_scope": "v004 three-cell G1 geometry only (product G1 footprint = FT-01 v3); a future one-cell G1 needs new art and pivots",
        "frozen_v004_states": "assets/formal/art-v004/states/* unchanged and no longer drawn (the B04 common badges replace them)",
        "rollback": "delete assets/formal/art-b04, src/formal/ui/art_b04.gd and this record; revert the field_view/selection_panel/formal_main changes",
        "files": files,
    }
    rec = json.dumps(record, indent=1, ensure_ascii=False) + "\n"
    if check:
        bad = 0
        for dest, b in copies:
            dp = os.path.join(WT, dest)
            if not os.path.exists(dp) or sha(dp) != sha_bytes(b):
                print("copy differs:", dest); bad += 1
            ip = dp + ".import"
            txt = open(ip).read() if os.path.exists(ip) else ""
            if "svg/scale=%s" % SVG_SCALE not in txt or "mipmaps/generate=true" not in txt or "process/fix_alpha_border=true" not in txt:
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
        print("check: %d imported, %d not imported (%s), %d problems" % (
            len(files), n_skip, ", ".join("%s %d" % (k, len(v)) for k, v in skipped.items()), bad))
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
    print("imported %d (%s); not imported %d (%s)" % (
        len(files), ", ".join("%s %d" % kv for kv in sorted(counts.items())), n_skip,
        ", ".join("%s %d" % (k, len(v)) for k, v in skipped.items())))


main()
