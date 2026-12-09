#!/usr/bin/env python3
"""Guarded M1 verification. Only writes inside this F1 worktree.

Usage: python3 -B docs/verification/m1_verify.py RUN_ID baseline|regression|m1|after
Every Godot invocation passes the FT02 pre-launch guard and a fresh verification dir.
No default save contents are read. GUI/export verification is recorded separately.
"""
import importlib.util
import json
import os
from pathlib import Path
import re
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[2]
spec = importlib.util.spec_from_file_location("guard", ROOT / "docs/ft02/ft02_launch_guard.py")
guard = importlib.util.module_from_spec(spec)
spec.loader.exec_module(guard)
RUN, MODE = sys.argv[1:3]
assert re.fullmatch(r"run-[0-9TZ]+", RUN), RUN
OUT = ROOT / "docs/verification/evidence/m1" / RUN
OUT.mkdir(parents=True, exist_ok=True)
GODOT = str(ROOT / ".tools/godot-macos/Godot.app/Contents/MacOS/Godot")


def put(name, value):
    (OUT / name).write_text(json.dumps(value, indent=2, ensure_ascii=False) + "\n")


def exclusive():
    rows = subprocess.check_output(["ps", "-axo", "pid=,command="], text=True).splitlines()
    # Match executables, not task prompts containing the names.
    games = [r for r in rows if re.search(r"^\s*\d+ (?:\S*?/)?[^\n]*?/Contents/MacOS/(?:Godot|Energy)[^\n]*", r)
             and not re.search(r"^\s*\d+ (?:/bin/[^ ]+|.*?python[^ /]*|.*?codex|.*?opencode) ", r)]
    tests = [r for r in rows if "EF-P5-TEST" in r and re.search(r"/Contents/MacOS/", r)
             and not re.search(r"(?:codex|opencode|/bin/zsh|python)", r)]
    found = sorted(set(games + tests))
    put("process-gate-" + MODE + ".json", {"matches": found, "pass": not found})
    if found:
        raise SystemExit("Running game/test instance: stop before spawning")


def metadata():
    out = {}
    for base in guard.default_protected(os.environ):
        p = Path(base)
        if not p.exists():
            out[base] = None
            continue
        entries = {}
        for f in [p] + sorted(p.rglob("*")):
            s = f.lstat()
            entries[str(f.relative_to(p))] = dict(mode=s.st_mode, size=s.st_size,
                mtime_ns=s.st_mtime_ns, inode=s.st_ino, nlink=s.st_nlink)
        out[base] = entries
    return out


def command(name, argv):
    put(name + "-argv.json", argv)
    p = subprocess.run(argv, cwd=ROOT, capture_output=True, text=True, timeout=180)
    (OUT / (name + "-stdout.txt")).write_text(p.stdout)
    (OUT / (name + "-stderr.txt")).write_text(p.stderr)
    put(name + "-exit.json", {"exit": p.returncode})
    print(name, "exit", p.returncode, (p.stdout + p.stderr)[-600:], flush=True)
    return p.returncode


def godot(name, script):
    exclusive()
    attempt = 1
    base = name
    while (OUT / (name + "-argv.json")).exists():
        attempt += 1
        name = base + "-%02d" % attempt
    d = str(OUT / name / "launch")
    scratch = str(OUT / name / "scratch")
    result = str(OUT / name / "result.json")
    rest = ["--headless", "--path", str(ROOT), "--script", script, "++",
            "--scratch=" + scratch, "--out=" + result]
    status, detail = guard.run(GODOT, d, guard.default_protected(os.environ), rest,
                              lambda argv: command(name, argv))
    if status != "SPAWNED":
        raise SystemExit("guard rejected: " + str(detail))
    text = (OUT / (name + "-stderr.txt")).read_text()
    # ft03_model deliberately loads invalid JSON; the runner asserts quarantine/refusal.
    expected_json_errors = base == "ft03_model" and "JSON failed" in text and "SCRIPT ERROR" not in text
    if detail[1] or "SCRIPT ERROR" in text or ("ERROR:" in text and not expected_json_errors):
        return 1
    return 0


if MODE == "baseline":
    exclusive()
    put("default-before.json", metadata())
    command("initial-status", ["git", "status", "--short"])
    command("guard-selftest", [sys.executable, "-B", "docs/ft02/ft02_launch_guard.py", "selftest"])
    command("art-check", [sys.executable, "-B", "docs/formal-art/v004_import.py",
        str(ROOT.parents[1] / "research/RI-P5-formal-art-draft"), "--check"])
    command("static-gates", [sys.executable, "-B", "tests/formal/ft03_gates.py"])
elif MODE in ("regression", "m1"):
    names = ["ft03_model", "ft04_model", "ft04_session", "ft03_ui"] if MODE == "regression" else ["m1"]
    failures = sum(godot(n, "tests/formal/" + n + "_runner.gd") for n in names)
    raise SystemExit(1 if failures else 0)
elif MODE == "after":
    exclusive()
    current = metadata()
    put("default-after.json", current)
    same = current == json.loads((OUT / "default-before.json").read_text())
    put("default-comparison.json", {"metadata_identical": same, "contents_read": False})
    print("Default metadata identical:", same)
    raise SystemExit(0 if same else 1)
else:
    raise SystemExit("Unknown mode")
