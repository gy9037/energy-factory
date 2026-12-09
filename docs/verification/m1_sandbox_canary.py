#!/usr/bin/env python3
"""Prove the M1 macOS deny-write profile on a disposable canary, never a user's save.
Usage: python3 -B docs/verification/m1_sandbox_canary.py <absolute evidence dir>
"""
import json
import re
from pathlib import Path
import subprocess
import sys

out = Path(sys.argv[1])
assert out.is_absolute()
root = Path(__file__).resolve().parents[2]
assert out.is_relative_to(root / "docs/verification/evidence/m1")
attempt = sys.argv[2] if len(sys.argv) > 2 else ""
assert re.fullmatch(r"[a-z0-9]*",attempt)
name = "sandbox-canary" + ("-"+attempt if attempt else "")
fixture = out / name
fixture.mkdir(exist_ok=True)
marker = fixture / "marker.txt"
assert not marker.exists(), "Use a fresh canary"
marker.write_text("ORIGINAL\n")
before = marker.stat()
profile = out / (name+".sb")
profile.write_text("(version 1)\n(allow default)\n(deny file-write* (subpath " + json.dumps(str(fixture),ensure_ascii=False) + "))\n")
argv = ["/usr/bin/sandbox-exec","-f",str(profile),sys.executable,"-B","-c",
        "import pathlib,sys; pathlib.Path(sys.argv[1]).write_text('OVERWRITE')",str(marker)]
p = subprocess.run(argv,capture_output=True,text=True,timeout=10)
after = marker.stat()
good = p.returncode != 0 and "PermissionError" in p.stderr and marker.read_text() == "ORIGINAL\n" and before.st_mtime_ns == after.st_mtime_ns
(out / (name+"-result.json")).write_text(json.dumps(dict(argv=argv,exit=p.returncode,
    denied=good,marker_contents_preserved=marker.read_text() == "ORIGINAL\n",marker_mtime_identical=before.st_mtime_ns == after.st_mtime_ns,
    stdout=p.stdout,stderr=p.stderr),indent=2)+"\n")
print("sandbox canary denied write:",good)
raise SystemExit(0 if good else 1)
