#!/bin/bash
# P5 playtest-fix (A1-A5) package launcher, run-20261013T1142Z, source f54e9fd. Copy of
# evidence/e1/run-20261012T1543Z/drivers/e1fix.sh with: the run id, package path, pck/binary sha256
# locks changed; meta() now also lists directories (incl. the default user dir itself), so a change
# of a directory's own mtime is detected too. Self-contained: no sourced env file; every path below
# is absolute; nothing outside the per-run directories is written.
#
# Usage:
#   pfix.sh t2  <case> <label> <headless|windowed> <script-abs-path> [user args...]
#   pfix.sh bin <case> <label> <seconds> [engine args...]
#
# t2  = the exported package's pck (--main-pack) + the same-version Godot 4.7.2 editor engine + an
#       external SceneTree script (T2: synthetic input; not the template binary, not a human).
# bin = the exported template binary itself (Energy Factory P4.app/Contents/MacOS/...).
#
# Every run:
# - refuses to start unless pck / binary / engine sha256 equal the values locked in LOCK.md;
# - gets a fresh directory /tmp/pfix-run-20261013T1142Z/<case>/<label>/ (refuses to reuse one) with
#   save/ (--verification-dir) and home/ (HOME for the child process: HOME isolation);
# - always passes --log-file <run dir>/engine.log;
# - records into <evidence>/<case>/<label>/: argv.txt (one argument per line), env.txt (HOME, cwd),
#   inputs.sha256 (pck, binary, engine, script, and every user arg of the form --x=<existing file>),
#   default-save-meta-before/after.txt (real default user dir: name|size|mtime only, never read),
#   stdout.log + engine.log (ANSI colour codes stripped), out/ (copy of save/), run.json.
set -u
MODE="$1"; CASE="$2"; LABEL="$3"; shift 3
RUN="run-20261013T1142Z"
P5="/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-p5"
EV="$P5/docs/verification/evidence/pfix/$RUN"
APP="/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory/builds/macos/p5-fixed-f54e9fd/Energy Factory P4.app"
PCK="$APP/Contents/Resources/Energy Factory P4.pck"
BIN="$APP/Contents/MacOS/Energy Factory P4"
GODOT="/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory/.tools/godot-macos/Godot.app/Contents/MacOS/Godot"
PCK_SHA="27542fd7a350e1fc3f6f21d70feb561b4bf428b34cd06cc5cc18fee00d8f247a"
BIN_SHA="dca3508963d6452368d0bd91bc87de3595a64f84011a2d739af80b5a28155500"
GODOT_SHA="c7cccbf8fb143e34e02fd6521e09be2c2b974f0d5db080b19071c9c570718ccf"
DEFAULT_USER="/Users/guoyong/Library/Application Support/EnergyFactoryP4"
D="/tmp/pfix-$RUN/$CASE/$LABEL"; E="$EV/$CASE/$LABEL"
sha() { shasum -a 256 "$1" | cut -c1-64; }
[ "$(sha "$PCK")" = "$PCK_SHA" ] || { echo "pck sha256 mismatch"; exit 90; }
[ "$(sha "$BIN")" = "$BIN_SHA" ] || { echo "binary sha256 mismatch"; exit 91; }
[ "$(sha "$GODOT")" = "$GODOT_SHA" ] || { echo "engine sha256 mismatch"; exit 92; }
[ -e "$D" ] && { echo "run dir exists: $D"; exit 93; }
[ -e "$E" ] && { echo "evidence dir exists: $E"; exit 94; }
mkdir -p "$D/save" "$D/home" "$E"
meta() { find "$DEFAULT_USER" -maxdepth 3 -exec stat -f "%N|%z|%m" {} \; 2>/dev/null | sed "s|$DEFAULT_USER|<default>|" | LC_ALL=C sort; }
{ echo "pck_sha256 $PCK_SHA"; echo "binary_sha256 $BIN_SHA"; echo "engine_sha256 $GODOT_SHA"; } > "$E/inputs.sha256"
if [ "$MODE" = t2 ]; then
	HL="$1"; SCRIPT="$2"; shift 2
	ARGV=("$GODOT"); [ "$HL" = headless ] && ARGV+=(--headless)
	ARGV+=(--main-pack "$PCK" --log-file "$D/engine.log" -s "$SCRIPT" -- "--verification-dir=$D/save" "$@")
	echo "script_sha256 $(sha "$SCRIPT") $SCRIPT" >> "$E/inputs.sha256"
	for a in "$@"; do v="${a#*=}"; [ "$v" != "$a" ] && [ -f "$v" ] && echo "arg_file_sha256 $(sha "$v") $v" >> "$E/inputs.sha256"; done
	TIER="T2 package pck + editor engine 4.7.2 + external driver (not template binary, not human)"
elif [ "$MODE" = bin ]; then
	SECS="$1"; shift 1
	ARGV=("$BIN" "$@" --log-file "$D/engine.log" -- "--verification-dir=$D/save" "--verification-seconds=$SECS")
	TIER="exported template binary, no input (window opens, timed self-quit)"
else
	echo "mode must be t2 or bin"; exit 95
fi
printf '%s\n' "${ARGV[@]}" > "$E/argv.txt"
printf 'HOME=%s\ncwd=/tmp\n' "$D/home" > "$E/env.txt"
meta > "$E/default-save-meta-before.txt"
START=$(python3 -c 'import time;print(time.time())')
(cd /tmp && HOME="$D/home" "${ARGV[@]}" > "$D/stdout.log" 2>&1); CODE=$?
END=$(python3 -c 'import time;print(time.time())')
meta > "$E/default-save-meta-after.txt"
sed 's/\x1b\[[0-9;]*m//g' "$D/stdout.log" > "$E/stdout.log"
[ -f "$D/engine.log" ] && sed 's/\x1b\[[0-9;]*m//g' "$D/engine.log" > "$E/engine.log"
python3 - "$E" "$D" "$START" "$END" "$CODE" "$TIER" <<'PY'
import json,sys,hashlib,os,shutil
e,d,s,t,code,tier=sys.argv[1:]
def walk(root):
    out={}
    for r,_,names in os.walk(root):
        for n in sorted(names):
            p=os.path.join(r,n);out[os.path.relpath(p,root)]={"bytes":os.path.getsize(p),"sha256":hashlib.sha256(open(p,'rb').read()).hexdigest()}
    return out
files=walk(os.path.join(d,'save'))
for rel in files:
    dst=os.path.join(e,'out',rel);os.makedirs(os.path.dirname(dst),exist_ok=True);shutil.copyfile(os.path.join(d,'save',rel),dst)
home=walk(os.path.join(d,'home'))
same=open(os.path.join(e,'default-save-meta-before.txt')).read()==open(os.path.join(e,'default-save-meta-after.txt')).read()
json.dump({"tier":tier,"exit":int(code),"start_unix":float(s),"end_unix":float(t),"wall":float(t)-float(s),"run_dir":d,
  "out_files":files,"isolated_home_files":home,"default_user_dir_unchanged":same},
  open(os.path.join(e,'run.json'),'w'),ensure_ascii=False,indent=1)
print(json.dumps({"exit":int(code),"wall":round(float(t)-float(s),1),"out":len(files),"home_files":len(home),"default_unchanged":same}))
PY
exit $CODE
