#!/usr/bin/env python3
"""Export and probe the fixed M1 macOS package through the FT02 launch guard.
Usage: python3 -B docs/verification/m1_package.py RUN_ID export|probe|startup|parse
Run only in the F1 worktree. A new source SHA gets its own immutable build directory.
"""
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import plistlib
import re
import struct
import subprocess
import sys
import zipfile

ROOT = Path(__file__).resolve().parents[2]
RUN, MODE = sys.argv[1:3]
assert re.fullmatch(r"run-[0-9TZ]+", RUN)
OUT = ROOT / "docs/verification/evidence/m1" / RUN / "package"
OUT.mkdir(parents=True, exist_ok=True)
spec = importlib.util.spec_from_file_location("guard", ROOT / "docs/ft02/ft02_launch_guard.py")
guard = importlib.util.module_from_spec(spec)
spec.loader.exec_module(guard)
GODOT = ROOT / ".tools/godot-macos/Godot.app/Contents/MacOS/Godot"
SOURCE = subprocess.check_output(["git","rev-parse","HEAD"], cwd=ROOT, text=True).strip()
BUILD = ROOT / "builds/formal-f1" / SOURCE / "macos"
ZIP = BUILD / "EnergyFactoryFormalF1-M1.zip"
APP = BUILD / "unzipped/Energy Factory Formal Test.app"
BIN = APP / "Contents/MacOS/Energy Factory Formal Test"


def put(name, data):
    (OUT / name).write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n")


def sha(path):
    h = hashlib.sha256()
    with open(path,"rb") as f:
        for chunk in iter(lambda:f.read(1048576), b""):
            h.update(chunk)
    return h.hexdigest()


def exclusive():
    rows = subprocess.check_output(["ps","-axo","pid=,command="],text=True).splitlines()
    matches = [r for r in rows if re.search(r"^\s*\d+ .*?/Contents/MacOS/(Godot|Energy)",r)
               and not re.search(r"^\s*\d+ (?:/bin/[^ ]+|.*?python[^ /]*|.*?codex|.*?opencode) ",r)]
    put(MODE + "-process-gate.json", {"matches":matches,"pass":not matches,"EF-P5-TEST_checked":True})
    if matches:
        raise SystemExit("A game/editor instance is running; do not overlap")


def spawn(name, argv):
    put(name + "-argv.json", argv)
    p = subprocess.Popen(argv,cwd=ROOT,stdout=subprocess.PIPE,stderr=subprocess.PIPE,text=True)
    put(name + "-process.json", {"pid":p.pid,"argv":argv})
    try:
        stdout, stderr = p.communicate(timeout=180)
    except subprocess.TimeoutExpired:
        p.terminate()
        stdout, stderr = p.communicate(timeout=10)
        stderr += "\nPROBE TIMEOUT\n"
    (OUT / (name+"-stdout.txt")).write_text(stdout)
    (OUT / (name+"-stderr.txt")).write_text(stderr)
    put(name+"-exit.json", {"exit":p.returncode,"pid_ended":p.poll() is not None})
    print(name, "exit",p.returncode,(stdout+stderr)[-2000:],flush=True)
    return p.returncode


def launch(name, executable, engine, game=()):
    exclusive()
    status, result = guard.run(str(executable),str(OUT/name/"save"),guard.default_protected(os.environ),
        engine+["++"]+list(game),lambda argv:spawn(name,argv))
    if status != "SPAWNED" or result[1]:
        raise SystemExit("Launch failed: " + str(result))
    stderr = (OUT/(name+"-stderr.txt")).read_text()
    if "SCRIPT ERROR" in stderr or "ERROR:" in stderr or "TIMEOUT" in stderr:
        raise SystemExit("Engine/probe error; inspect " + name)


def pck_members(path):
    # Same format reader as the earlier FT03/FT04 pck_dir.py; validate payload MD5 as well.
    with open(path,"rb") as f:
        assert f.read(4) == b"GDPC"
        fmt,*engine = struct.unpack("<4I", f.read(16))
        flags, = struct.unpack("<I",f.read(4))
        base, = struct.unpack("<Q",f.read(8))
        offset, = struct.unpack("<Q",f.read(8)) if fmt >= 3 else (0,)
        f.read(64)
        assert not flags & 1
        if fmt >= 3:
            f.seek(offset)
        count, = struct.unpack("<I",f.read(4))
        members = []
        for _ in range(count):
            size, = struct.unpack("<I",f.read(4))
            name = f.read(size).rstrip(b"\0").decode()
            at, size = struct.unpack("<QQ",f.read(16))
            md5 = f.read(16).hex()
            entry_flags, = struct.unpack("<I",f.read(4))
            members.append(dict(path=name,offset=base+at,size=size,md5=md5,flags=entry_flags))
        for m in members:
            f.seek(m["offset"])
            data = f.read(m["size"])
            assert hashlib.md5(data).hexdigest() == m["md5"], m["path"]
            m["sha256"] = hashlib.sha256(data).hexdigest()
    return {"format":fmt,"engine":engine,"members":members}


if MODE == "parse":
    launch("probe-parse",GODOT,["--headless","--check-only","--path",str(ROOT),"--script","tests/formal/m1_package_probe.gd"])
elif MODE == "export":
    assert not ZIP.exists(), "Never overwrite an existing fixed package"
    # Only committed product/asset/config inputs may enter the fixed pack.
    subprocess.run(["git","diff","--exit-code","HEAD","--","src/formal","assets/formal","project.godot","export_presets.cfg","content"],cwd=ROOT,check=True)
    BUILD.mkdir(parents=True,exist_ok=True)
    launch("export",GODOT,["--headless","--path",str(ROOT),"--export-debug","macOS",str(ZIP)])
    with zipfile.ZipFile(ZIP) as z:
        z.extractall(BUILD/"unzipped")
        for info in z.infolist():
            mode = info.external_attr >> 16
            if mode:
                os.chmod(BUILD/"unzipped"/info.filename,mode)
    members = pck_members(APP/"Contents/Resources/Energy Factory Formal Test.pck")
    put("pck-members.json",members)
    names = [m["path"] for m in members["members"]]
    forbidden = [n for n in names if n.startswith(("res://tests/","res://docs/","res://assets/p5/","res://p1.","res://p2.","res://p3.","res://p4.","res://p5."))
                 or (n.startswith("res://src/") and not n.startswith("res://src/formal/"))]
    jsons = [m for m in members["members"] if m["path"].startswith("res://content/") and m["path"].endswith(".json")]
    assert len(jsons) == 5 and not forbidden, (len(jsons),forbidden)
    for m in jsons:
        assert m["sha256"] == sha(ROOT/m["path"].removeprefix("res://"))
    logical_art = [n for n in names if n.startswith("res://assets/formal/") and n.endswith((".svg", ".svg.remap"))]
    assert len(logical_art) == 198, len(logical_art)
    manifest = dict(source_sha=SOURCE,branch="feature/formal-f1-foundation",zip=str(ZIP),zip_sha256=sha(ZIP),
        zip_bytes=ZIP.stat().st_size,engine_sha256=sha(GODOT),template_sha256=sha(ROOT/".tools/export-templates/templates/macos.zip"),
        pack_members=len(names),logical_art=len(logical_art),forbidden_members=forbidden,content_jsons_match=True,
        bundle=plistlib.loads((APP/"Contents/Info.plist").read_bytes()),
        members=[{"path":str(p.relative_to(BUILD/"unzipped")),"bytes":p.stat().st_size,"sha256":sha(p)}
                 for p in sorted(APP.rglob("*")) if p.is_file()])
    put("manifest.json",manifest)
    (BUILD/"manifest.json").write_text(json.dumps(manifest,ensure_ascii=False,indent=2)+"\n")
    print("Fixed package",SOURCE,manifest["zip_sha256"],"pack members",len(names))
elif MODE == "probe":
    launch("window-probe",BIN,["--script",str(ROOT/"tests/formal/m1_package_probe.gd")],
           ["--probe-out="+str(OUT/"window-probe/out"),"--theme=day"])
    result = json.loads((OUT/"window-probe/out/result.json").read_text())
    assert result["failures"] == 0, result
elif MODE == "startup":
    launch("normal-startup",BIN,["--headless","--quit-after","8"])
    worlds = list((OUT/"normal-startup/save").glob("world-*.json"))
    assert worlds, "No formal generation at the verification root"
    put("startup-result.json",{"verification_dir_generations":[p.name for p in worlds],"native_mouse":False,"windows_tested":False})
else:
    raise SystemExit("Unknown mode")
