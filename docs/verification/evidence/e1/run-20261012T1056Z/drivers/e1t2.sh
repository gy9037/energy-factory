#!/bin/bash
# T2: package pck (as res://) + same-version Godot 4.7.2 editor engine + external driver script.
# Usage: e1t2.sh <case> <label> <headless|windowed> <script-abs-path> [extra user args...]
source /tmp/e1env.sh
CASE="$1"; LABEL="$2"; MODE="$3"; SCRIPT="$4"; shift 4
PCK="$APP/Contents/Resources/Energy Factory P4.pck"
D="$VD/$CASE/$LABEL"; E="$EV/$CASE/$LABEL"
mkdir -p "$D/save" "$E"
GODOT="/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory/.tools/godot-macos/Godot.app/Contents/MacOS/Godot"
ARGV=("$GODOT")
[ "$MODE" = "headless" ] && ARGV+=(--headless)
ARGV+=(--main-pack "$PCK" --log-file "$D/engine.log" -s "$SCRIPT" -- "--verification-dir=$D/save" "$@")
printf '%s\n' "${ARGV[@]}" > "$E/argv.txt"
{ echo "pck_sha256 $(shasum -a 256 "$PCK" | cut -c1-64)"; echo "script_sha256 $(shasum -a 256 "$SCRIPT" | cut -c1-64)"; echo "engine_sha256 $(shasum -a 256 "$GODOT" | cut -c1-64)"; } > "$E/inputs.sha256"
START=$(python3 -c 'import time;print(time.time())')
(cd /tmp && "${ARGV[@]}" > "$D/stdout.log" 2>&1); CODE=$?
END=$(python3 -c 'import time;print(time.time())')
sed 's/\x1b\[[0-9;]*m//g' "$D/stdout.log" > "$E/stdout.log"
python3 - "$E" "$D" "$START" "$END" "$CODE" <<'PY'
import json,sys,hashlib,os,shutil
e,d,s,t,code=sys.argv[1:]
files={}
for root,_,names in os.walk(os.path.join(d,'save')):
    for n in sorted(names):
        p=os.path.join(root,n);rel=os.path.relpath(p,os.path.join(d,'save'))
        files[rel]={"bytes":os.path.getsize(p),"sha256":hashlib.sha256(open(p,'rb').read()).hexdigest()}
        dst=os.path.join(e,'out',rel);os.makedirs(os.path.dirname(dst),exist_ok=True);shutil.copyfile(p,dst)
json.dump({"tier":"T2 package pck + editor engine 4.7.2 + external driver (not template binary, not human)","exit":int(code),
  "start_unix":float(s),"end_unix":float(t),"wall":float(t)-float(s),"verification_dir":d,"out_files":files},
  open(os.path.join(e,'run.json'),'w'),ensure_ascii=False,indent=1)
print(json.dumps({"exit":int(code),"wall":round(float(t)-float(s),1),"files":len(files)}))
PY
