"""FT-03 S9 run record: copy <run>/save (except godot.log) to <evidence>/out/, hash it, list the isolated
HOME, compare the default-dir metadata before/after. usage: runjson.py E D start end code tier"""
import hashlib
import json
import os
import shutil
import sys

e, d, s, t, code, tier = sys.argv[1:]


def walk(root):
    out = {}
    if not os.path.isdir(root):
        return out
    for r, dirs, names in os.walk(root):
        dirs.sort()
        for n in sorted(names):
            p = os.path.join(r, n)
            if os.path.islink(p) or not os.path.isfile(p):
                out[os.path.relpath(p, root)] = {"not_regular": True}
                continue
            with open(p, "rb") as f:
                out[os.path.relpath(p, root)] = {"bytes": os.path.getsize(p), "sha256": hashlib.sha256(f.read()).hexdigest()}
    return out


save = os.path.join(d, "save")
files = walk(save)
for rel in files:
    if rel == "godot.log" or files[rel].get("not_regular"):
        continue
    dst = os.path.join(e, "out", rel)
    os.makedirs(os.path.dirname(dst), exist_ok=True)
    shutil.copyfile(os.path.join(save, rel), dst)
home = walk(os.path.join(d, "home"))


def read(n):
    with open(os.path.join(e, n)) as f:
        return f.read()


same = read("default-meta-before.txt") == read("default-meta-after.txt")
rec = {"tier": tier, "exit": int(code), "start_unix": float(s), "end_unix": float(t), "wall_s": round(float(t) - float(s), 2),
       "run_dir": d, "vdir_files": files, "isolated_home_files": home, "default_dirs_metadata_unchanged": same}
with open(os.path.join(e, "run.json"), "w") as f:
    json.dump(rec, f, ensure_ascii=False, indent=1)
print(json.dumps({"exit": int(code), "wall_s": rec["wall_s"], "vdir_files": len(files), "home_files": len(home), "default_unchanged": same}))
