#!/bin/bash
# FT-03 S9 launcher (run-20261014T1442Z, package bda18fe). Modelled on evidence/r2v2/.../drivers/r2v2.sh,
# but every Godot process is started through the FT-02 v1.0.2 pre-launch guard (docs/ft02/ft02_launch_guard.py
# run(), via guard_run.py), which builds the verification argv
#   <godot> --log-file <C>/godot.log <engine args> ++ --verification-dir=<C> <game args>
# with C = canonical path of <run dir>/save, after refusing any overlap with the protected dirs.
#
# usage:
#   ft03run.sh bin <case> <label> <watchdog-s> [engine args...] [++ game args...]
#       the exported template binary itself
#   ft03run.sh t2  <case> <label> <watchdog-s> <driver-abs> [engine args...] [++ game args...]
#       the exported pck (--main-pack) + the same-version Godot 4.7.2 editor engine + an external
#       SceneTree driver (synthetic input; not the template binary, not a human, R-18)
# env PRESET=layout|expansion: first write that test save (tests/formal/ft03_make_save.gd, Q-02(a)) into
#   the same verification dir, from the source tree, headless, also through the guard.
#
# Every run:
# - refuses to start unless zip / pck / binary / engine sha256 equal the locked values;
# - uses a fresh /tmp/ft03-run-20261014T1442Z/<case>/<label>/ (refuses to reuse one) with save/
#   (the verification dir) and home/ (HOME for the child: HOME isolation);
# - records into <evidence>/<case>/<label>/: argv.txt (one argument per line, exactly as spawned),
#   env.txt, inputs.sha256, default-meta-before/after.txt (EnergyFactoryP4 + EnergyFactoryFormalF1 under
#   the real home: name|size|mtime only, never opened), stdout.log, godot.log (ANSI stripped), out/
#   (copy of save/ without godot.log), run.json.
set -u
MODE="$1"; CASE="$2"; LABEL="$3"; MAXS="$4"; shift 4
RUN="run-20261014T1442Z"
WT="/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1"
EV="$WT/docs/verification/evidence/ft03/$RUN"
PKG="$WT/builds/formal-f1/bda18fe/macos"
ZIP="$PKG/EnergyFactoryFormalF1.zip"
APP="$PKG/unzipped/Energy Factory Formal Test.app"
PCK="$APP/Contents/Resources/Energy Factory Formal Test.pck"
BIN="$APP/Contents/MacOS/Energy Factory Formal Test"
GODOT="$WT/.tools/godot-macos/Godot.app/Contents/MacOS/Godot"
GUARD="$WT/docs/ft02/ft02_launch_guard.py"
GRUN="/tmp/ft03/guard_run.py"
ZIP_SHA="1444efde321fdb73ee880e4125807954b14e25d734280bbb6db2eda37b8fc8bb"
PCK_SHA="2b966b81566e91d3250110bb2e25ede35ff95aa1a53cb595430dd4263988964d"
BIN_SHA="d12ff13511ee16325c0abdfbf1ef32d6a9c651ab157e29bce0c5dbbd63c9b80e"
GODOT_SHA="c7cccbf8fb143e34e02fd6521e09be2c2b974f0d5db080b19071c9c570718ccf"
P4="/Users/guoyong/Library/Application Support/EnergyFactoryP4"
F1="/Users/guoyong/Library/Application Support/EnergyFactoryFormalF1"
D="/tmp/ft03-$RUN/$CASE/$LABEL"; E="$EV/$CASE/$LABEL"
sha() { shasum -a 256 "$1" | cut -c1-64; }
[ "$(sha "$ZIP")" = "$ZIP_SHA" ] || { echo "zip sha256 mismatch"; exit 90; }
[ "$(sha "$PCK")" = "$PCK_SHA" ] || { echo "pck sha256 mismatch"; exit 91; }
[ "$(sha "$BIN")" = "$BIN_SHA" ] || { echo "binary sha256 mismatch"; exit 92; }
[ "$(sha "$GODOT")" = "$GODOT_SHA" ] || { echo "engine sha256 mismatch"; exit 93; }
[ -e "$D" ] && { echo "run dir exists: $D"; exit 94; }
[ -e "$E" ] && { echo "evidence dir exists: $E"; exit 95; }
mkdir -p "$D/home" "$E"
meta() {
	echo "# EnergyFactoryP4 (find + stat %N|%z|%m, sorted; same format as /tmp/uib/def-before2.txt)"
	find "$P4" -exec stat -f "%N|%z|%m" {} \; | sort | sed "s|$P4|<P4>|"
	echo "# EnergyFactoryFormalF1"
	if [ -e "$F1" ]; then find "$F1" -exec stat -f "%N|%z|%m" {} \; | sort | sed "s|$F1|<F1>|"; else echo "absent"; fi
}
{ echo "zip_sha256 $ZIP_SHA"; echo "pck_sha256 $PCK_SHA"; echo "binary_sha256 $BIN_SHA"; echo "engine_sha256 $GODOT_SHA"; echo "guard_sha256 $(sha "$GUARD")"; echo "guard_run_sha256 $(sha "$GRUN")"; } > "$E/inputs.sha256"
if [ "$MODE" = t2 ]; then
	SCRIPT="$1"; shift 1
	echo "driver_sha256 $(sha "$SCRIPT") $SCRIPT" >> "$E/inputs.sha256"
	EXE="$GODOT"; PRE=(--main-pack "$PCK" -s "$SCRIPT")
	TIER="T2: exported pck + editor engine 4.7.2 + external SceneTree driver (synthetic input, not the template binary, not a human)"
elif [ "$MODE" = bin ]; then
	EXE="$BIN"; PRE=()
	TIER="exported template binary (no input injected)"
else
	echo "mode must be t2 or bin"; exit 96
fi
printf 'HOME=%s\ncwd=/tmp\nPRESET=%s\n' "$D/home" "${PRESET:-}" > "$E/env.txt"
meta > "$E/default-meta-before.txt"
if [ -n "${PRESET:-}" ]; then
	echo "make_save_sha256 $(sha "$WT/tests/formal/ft03_make_save.gd")" >> "$E/inputs.sha256"
	(cd /tmp && HOME="$D/home" python3 -B "$GRUN" "$GUARD" "$GODOT" "$D/save" "$E/argv-make-save.txt" --headless --path "$WT" --script tests/formal/ft03_make_save.gd ++ "--preset=$PRESET" > "$D/make-save-stdout.log" 2>&1)
	GC=$?
	sed 's/\x1b\[[0-9;]*m//g' "$D/make-save-stdout.log" > "$E/make-save-stdout.log"
	[ -f "$D/save/godot.log" ] && sed 's/\x1b\[[0-9;]*m//g' "$D/save/godot.log" > "$E/make-save-godot.log"
	[ "$GC" = 0 ] || { echo "make_save failed rc=$GC"; meta > "$E/default-meta-after.txt"; exit 97; }
fi
START=$(python3 -c 'import time;print(time.time())')
(cd /tmp && HOME="$D/home" exec python3 -B "$GRUN" "$GUARD" "$EXE" "$D/save" "$E/argv.txt" ${PRE[@]+"${PRE[@]}"} "$@" > "$D/stdout.log" 2>&1) & P=$!
( sleep "$MAXS"; kill -0 $P 2>/dev/null && { echo "WATCHDOG_KILL after ${MAXS}s" >> "$D/stdout.log"; pkill -P $P; kill $P; } ) > /dev/null 2>&1 & W=$!
wait $P; CODE=$?; pkill -P $W 2>/dev/null; kill $W 2>/dev/null; wait $W 2>/dev/null
END=$(python3 -c 'import time;print(time.time())')
meta > "$E/default-meta-after.txt"
sed 's/\x1b\[[0-9;]*m//g' "$D/stdout.log" > "$E/stdout.log"
[ -f "$D/save/godot.log" ] && sed 's/\x1b\[[0-9;]*m//g' "$D/save/godot.log" > "$E/godot.log"
python3 -B /tmp/ft03/runjson.py "$E" "$D" "$START" "$END" "$CODE" "$TIER"
exit $CODE
