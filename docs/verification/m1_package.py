#!/usr/bin/env python3
"""Export and probe the fixed M1 macOS package through the FT02 launch guard.
Usage: python3 -B docs/verification/m1_package.py RUN_ID MODE [--source=FULL_SHA] [--attempt=LABEL]
MODE: export|manifest|probe|startup|parse|feedback|feedback-window|feedback-pack|session|real-parse|real-seed|real-long|real-short|final
macOS engine processes always deny writes to both default game directories (M1-IR-03).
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
SUITE = next((a[8:] for a in sys.argv[3:] if a.startswith("--suite=")), "m1")
assert SUITE in ("m1","ft05")
PROTECT_DEFAULTS = sys.platform == "darwin"
PREFIX = "protected-" if PROTECT_DEFAULTS else ""
ATTEMPT = next((a[10:] for a in sys.argv[3:] if a.startswith("--attempt=")), "")
assert not ATTEMPT or re.fullmatch(r"[a-z0-9]+", ATTEMPT)
if ATTEMPT:
    PREFIX += "attempt" + ATTEMPT + "-"
assert re.fullmatch(r"run-[0-9TZ]+", RUN)
OUT = ROOT / "docs/verification/evidence" / SUITE / RUN / "package"
OUT.mkdir(parents=True, exist_ok=True)
spec = importlib.util.spec_from_file_location("guard", ROOT / "docs/ft02/ft02_launch_guard.py")
guard = importlib.util.module_from_spec(spec)
spec.loader.exec_module(guard)
GODOT = ROOT / ".tools/godot-macos/Godot.app/Contents/MacOS/Godot"
SOURCE = next((a[9:] for a in sys.argv[3:] if a.startswith("--source=")),
              subprocess.check_output(["git","rev-parse","HEAD"], cwd=ROOT, text=True).strip())
assert re.fullmatch(r"[0-9a-f]{40}", SOURCE)
BUILD = ROOT / "builds/formal-f1" / SOURCE / "macos"
ZIP = BUILD / ("EnergyFactoryFormalF1-FT05.zip" if SUITE == "ft05" else "EnergyFactoryFormalF1-M1.zip")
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


def default_metadata():
    data = {}
    for base in guard.default_protected(os.environ):
        p = Path(base)
        data[base] = None if not p.exists() else {
            str(f.relative_to(p)): dict(mode=(s := f.lstat()).st_mode,size=s.st_size,
                mtime_ns=s.st_mtime_ns,inode=s.st_ino,nlink=s.st_nlink)
            for f in [p] + sorted(p.rglob("*"))}
    return data


def exclusive():
    rows = subprocess.check_output(["ps","-axo","pid=,command="],text=True).splitlines()
    matches = [r for r in rows if re.search(r"^\s*\d+ .*?/Contents/MacOS/(Godot|Energy)",r)
               and not re.search(r"^\s*\d+ (?:/bin/[^ ]+|.*?python[^ /]*|.*?codex|.*?opencode) ",r)]
    put(PREFIX+MODE + "-process-gate.json", {"matches":matches,"pass":not matches,"EF-P5-TEST_checked":True})
    if matches:
        raise SystemExit("A game/editor instance is running; do not overlap")


def spawn(name, argv):
    put(name + "-argv.json", argv)
    actual = argv
    before = None
    if PROTECT_DEFAULTS:
        assert sys.platform == "darwin", "This process sandbox is macOS-only"
        profile = "(version 1)\n(allow default)\n" + "".join(
            "(deny file-write* (subpath " + json.dumps(p,ensure_ascii=False) + "))\n"
            for p in guard.default_protected(os.environ))
        sb = OUT / "deny-default-writes.sb"
        sb.write_text(profile)
        actual = ["/usr/bin/sandbox-exec","-f",str(sb)] + argv
        before = default_metadata()
        put(name+"-default-before.json",before)
    put(name+"-actual-argv.json",actual)
    p = subprocess.Popen(actual,cwd=ROOT,stdout=subprocess.PIPE,stderr=subprocess.PIPE,text=True)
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
    if before is not None:
        after = default_metadata()
        put(name+"-default-after.json",after)
        put(name+"-default-comparison.json",{"metadata_identical":before == after,"contents_read":False})
        assert before == after, "Process sandbox run changed protected directory metadata"
    print(name, "exit",p.returncode,(stdout+stderr)[-2000:],flush=True)
    return p.returncode


def launch(name, executable, engine, game=(), save_root=None):
    exclusive()
    name = PREFIX + name
    status, result = guard.run(str(executable),str(save_root or OUT/name/"save"),guard.default_protected(os.environ),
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


if MODE in ("ft05", "ft05-window", "ft05-pack", "ft05-parse"):
    assert SUITE == "ft05"
    name = PREFIX+MODE
    driver = ROOT/"tests/formal/ft05_runner.gd"
    assert not (OUT/(name+"-argv.json")).exists(), "Use a fresh --attempt= label; preserve failed evidence"
    (OUT/(name+"-driver.gd")).write_bytes(driver.read_bytes())
    put(name+"-driver.json",{"path":str(driver),"sha256":sha(driver)})
    engine = ["--headless"] if MODE in ("ft05","ft05-parse") else []
    if MODE == "ft05-parse": engine += ["--check-only"]
    engine += (["--main-pack",str(APP/"Contents/Resources/Energy Factory Formal Test.pck")] if MODE == "ft05-pack" else ["--path",str(ROOT)])
    engine += ["--script",str(driver)]
    launch(MODE,GODOT,engine,["--scratch="+str(OUT/name/"scratch"),"--out="+str(OUT/name/"result.json"),"--screens="+str(OUT/name/"screens")])
    if MODE != "ft05-parse":
        result = json.loads((OUT/name/"result.json").read_text())
        assert result["failures"] == 0
elif MODE == "real-parse":
    launch(MODE,GODOT,["--headless","--check-only","--path",str(ROOT),"--script","tests/formal/m1_recovery_realtime.gd"])
elif MODE in ("real-seed", "real-long", "real-short"):
    name = PREFIX+MODE
    (OUT/name).mkdir(parents=True,exist_ok=True)
    driver = ROOT/"tests/formal/m1_recovery_realtime.gd"
    put(name+"-driver.json",{"path":str(driver),"sha256":sha(driver),"product_source_sha":SOURCE})
    launch(MODE,GODOT,["--main-pack",str(APP/"Contents/Resources/Energy Factory Formal Test.pck"),"--script",str(driver)],
        ["--recovery-mode="+MODE.removeprefix("real-"),"--out="+str(OUT/name/"result.json"),"--screens="+str(OUT/name/"screens")],
        save_root=OUT/"real-recovery/save")
    result = json.loads((OUT/name/"result.json").read_text())
    assert result["failures"] == 0
elif MODE in ("feedback", "feedback-window", "feedback-pack", "session"):
    name = PREFIX+MODE
    driver = ROOT/("tests/formal/ft04_session_runner.gd" if MODE == "session" else "tests/formal/m1_feedback_runner.gd")
    put(name+"-driver.json",{"path":str(driver),"sha256":sha(driver)})
    engine = ["--headless"] if MODE in ("feedback", "session") else []
    engine += (["--main-pack",str(APP/"Contents/Resources/Energy Factory Formal Test.pck")] if MODE == "feedback-pack" else ["--path",str(ROOT)])
    engine += ["--script",str(driver)]
    launch(MODE,GODOT,engine,["--scratch="+str(OUT/name/"scratch"),"--out="+str(OUT/name/"result.json"),"--screens="+str(OUT/name/"screens")])
    result = json.loads((OUT/name/"result.json").read_text())
    assert result["failures"] == 0
elif MODE == "parse":
    launch("probe-parse",GODOT,["--headless","--check-only","--path",str(ROOT),"--script","tests/formal/m1_package_probe.gd"])
elif MODE in ("export", "manifest"):
    if MODE == "export":
        assert not ZIP.exists(), "Never overwrite an existing fixed package"
    # Only committed product/asset/config inputs may enter the fixed pack.
    subprocess.run(["git","diff","--exit-code",SOURCE,"--","src/formal","assets/formal","project.godot","export_presets.cfg","content"],cwd=ROOT,check=True)
    BUILD.mkdir(parents=True,exist_ok=True)
    if MODE == "export":
        launch("export",GODOT,["--headless","--path",str(ROOT),"--export-debug","macOS",str(ZIP)])
        with zipfile.ZipFile(ZIP) as z:
            z.extractall(BUILD/"unzipped")
            for info in z.infolist():
                mode = info.external_attr >> 16
                if mode:
                    os.chmod(BUILD/"unzipped"/info.filename,mode)
    members = pck_members(APP/"Contents/Resources/Energy Factory Formal Test.pck")
    put("pck-members.json",members)
    names = [m["path"].removeprefix("res://") for m in members["members"]]
    forbidden = [n for n in names if n.startswith(("tests/","docs/","assets/p5/","p1.","p2.","p3.","p4.","p5."))
                 or (n.startswith("src/") and not n.startswith("src/formal/"))]
    jsons = [m for m in members["members"] if m["path"].removeprefix("res://").startswith("content/") and m["path"].endswith(".json")]
    assert len(jsons) == 5 and not forbidden, (len(jsons),forbidden)
    for m in jsons:
        assert m["sha256"] == sha(ROOT/m["path"].removeprefix("res://"))
    logical_art = [n for n in names if n.startswith("assets/formal/") and n.endswith((".svg", ".svg.remap", ".svg.import"))]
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
    put("probe-driver.json",{"path":str(ROOT/"tests/formal/m1_package_probe.gd"),"sha256":sha(ROOT/"tests/formal/m1_package_probe.gd"),"product_source_sha":SOURCE})
    # Export templates ignore external script flags. Drive the immutable PCK with the pinned
    # editor engine; the template binary's ordinary entry is a separate startup test.
    launch("pack-window-probe",GODOT,["--main-pack",str(APP/"Contents/Resources/Energy Factory Formal Test.pck"),
        "--script",str(ROOT/"tests/formal/m1_package_probe.gd")],
           ["--probe-out="+str(OUT/(PREFIX+"pack-window-probe")/"out"),"--theme=day"])
    result = json.loads((OUT/(PREFIX+"pack-window-probe")/"out/result.json").read_text())
    assert result["failures"] == 0, result
elif MODE == "startup":
    launch("normal-startup",BIN,["--headless","--quit-after","8"])
    worlds = list((OUT/(PREFIX+"normal-startup")/"save").glob("world-*.json"))
    assert worlds, "No formal generation at the verification root"
    put(PREFIX+"startup-result.json",{"verification_dir_generations":[p.name for p in worlds],"native_mouse":False,"windows_tested":False})
elif MODE == "status":
    exclusive()
    print("No game/editor instances; no engine launched")
elif MODE == "final":
    exclusive()
    manifest = json.loads((OUT/"manifest.json").read_text())
    product_same = subprocess.run(["git","diff","--quiet",SOURCE,"--","src/formal","assets/formal","content","project.godot","export_presets.cfg"],cwd=ROOT).returncode == 0
    zip_same = sha(ZIP) == manifest["zip_sha256"]
    pack_same = all(sha(BUILD/"unzipped"/m["path"]) == m["sha256"] for m in manifest["members"])
    put("final-integrity.json",dict(source_sha=SOURCE,product_tree_identical=product_same,zip_identical=zip_same,
        app_members_identical=pack_same,default_metadata=default_metadata(),pending_native_mouse=True,pending_windows=True))
    assert product_same and zip_same and pack_same
    print("Final source/ZIP/app integrity: PASS; no game instances")
else:
    raise SystemExit("Unknown mode")
