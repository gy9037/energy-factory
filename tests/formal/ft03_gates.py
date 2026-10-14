#!/usr/bin/env python3
"""FT-03 static gates (K-18, Q-11/U-12). Run from the project root: python3 tests/formal/ft03_gates.py

G1  inside src/formal/ and formal_main.tscn, "user://" and "EnergyFactoryP4" appear only in
    src/formal/save/save_root.gd (the single save-root resolver).
G2  nothing under src/formal/ or formal_main.tscn loads old code: p1..p5 scripts/scenes, src/main.gd,
    src/save_store.gd, src/simulation.gd, main.tscn.
G3  project.godot: main scene is formal_main.tscn, custom user dir is EnergyFactoryFormalF1.
G4  every export preset: include_filter carries the content JSON, exclude_filter drops the old entries
    and builds/ (an unpacked package under builds/ must not be packed again).
Exit status 0 only if every gate passes.
"""
import os
import re
import sys

ROOT = os.getcwd()
FAIL = []


def rel(p):
    return os.path.relpath(p, ROOT)


def formal_files():
    out = []
    for d, _, fs in os.walk(os.path.join(ROOT, "src", "formal")):
        for f in fs:
            if f.endswith((".gd", ".tscn", ".tres")):
                out.append(os.path.join(d, f))
    main = os.path.join(ROOT, "formal_main.tscn")
    if os.path.exists(main):
        out.append(main)
    else:
        FAIL.append("G3 formal_main.tscn missing")
    return sorted(out)


def read(p):
    with open(p, encoding="utf-8") as fh:
        return fh.read()


OLD = re.compile(r"res://(src/(p[1-5]_[^\"']*|main\.gd|save_store\.gd|simulation\.gd)|p[1-5]\.tscn|main\.tscn)")
ALLOWED_G1 = os.path.join("src", "formal", "save", "save_root.gd")

files = formal_files()
for p in files:
    t = read(p)
    r = rel(p)
    for word in ("user://", "EnergyFactoryP4"):
        if word in t and r != ALLOWED_G1:
            FAIL.append("G1 %s names %s" % (r, word))
    for m in OLD.finditer(t):
        FAIL.append("G2 %s loads old %s" % (r, m.group(0)))

proj = read(os.path.join(ROOT, "project.godot"))
if 'run/main_scene="res://formal_main.tscn"' not in proj:
    FAIL.append("G3 main_scene is not formal_main.tscn")
if 'config/custom_user_dir_name="EnergyFactoryFormalF1"' not in proj:
    FAIL.append("G3 custom_user_dir_name is not EnergyFactoryFormalF1")

pre = read(os.path.join(ROOT, "export_presets.cfg"))
blocks = re.split(r"^\[preset\.\d+\]$", pre, flags=re.M)[1:]
if not blocks:
    FAIL.append("G4 no export presets")
NEED_EX = ["main.tscn", "p1.tscn", "p2.tscn", "p3.tscn", "p4.tscn", "p5.tscn", "src/main.gd",
           "src/p1_*", "src/p2_*", "src/p3_*", "src/p4_*", "src/p5_*", "src/save_store.gd",
           "src/simulation.gd", "docs/*", "tests/*", "builds/*"]
for i, b in enumerate(blocks):
    inc = re.search(r'^include_filter="([^"]*)"', b, re.M)
    exc = re.search(r'^exclude_filter="([^"]*)"', b, re.M)
    if not inc or "content/formal-f1-content-1.0.0/*.json" not in inc.group(1).split(","):
        FAIL.append("G4 preset %d include_filter lacks content JSON" % i)
    have = exc.group(1).split(",") if exc else []
    for n in NEED_EX:
        if n not in have:
            FAIL.append("G4 preset %d exclude_filter lacks %s" % (i, n))

print("FT03_GATES files=%d presets=%d failures=%d" % (len(files), len(blocks), len(FAIL)))
for f in FAIL:
    print("  " + f)
sys.exit(1 if FAIL else 0)
