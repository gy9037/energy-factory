#!/bin/bash
# Round-2 batch 2 (A6/A7) self-test runs. One SceneTree script per run against the git archive of 64b8219,
# extracted to /tmp/r2b/proj-64b8219. Each run gets an isolated HOME, its own --log-file and
# --verification-dir under /tmp/r2b/runs-64b8219/<label>. It never uses the P5 repo or the default save.
# Before and after each run, stat metadata of the default save dir is written (its contents are not read).
# A watchdog stops a run after MAXS seconds (default 900), in case a GDScript error leaves a script waiting.
# Usage: run3.sh <headless|windowed|import> <label> [script path (res:// or abs)] [user args...]
GODOT="/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory/.tools/godot-macos/Godot.app/Contents/MacOS/Godot"
PROJ=/tmp/r2b/proj-64b8219; RUNS=/tmp/r2b/runs-64b8219
HL="$1"; L="$2"; shift 2
D="$RUNS/$L"; [ -e "$D" ] && { echo "run dir exists: $D"; exit 93; }; mkdir -p "$D/save" "$D/home"
A=("$GODOT")
if [ "$HL" = import ]; then
  A+=(--headless --path "$PROJ" --log-file "$D/engine.log" --import)
else
  S="$1"; shift
  [ "$HL" = headless ] && A+=(--headless)
  A+=(--path "$PROJ" --log-file "$D/engine.log" -s "$S" -- "--verification-dir=$D/save" "$@")
fi
printf '%s\n' "${A[@]}" > "$D/argv.txt"
DU="/Users/guoyong/Library/Application Support/EnergyFactoryP4"
find "$DU" -maxdepth 3 -exec stat -f "%N|%z|%m" {} \; 2>/dev/null | LC_ALL=C sort > "$D/default-meta-before.txt"
(cd /tmp && HOME="$D/home" exec "${A[@]}" > "$D/stdout.log" 2>&1) & P=$!
# The watchdog's stdio goes to /dev/null and its sleep is killed with it, so a caller reading this script's
# output through a pipe is not held open until the sleep ends.
( sleep "${MAXS:-900}"; kill -0 $P 2>/dev/null && { echo "WATCHDOG_KILL after ${MAXS:-900}s" >> "$D/stdout.log"; kill $P; } ) > /dev/null 2>&1 & W=$!
wait $P; C=$?; pkill -P $W 2>/dev/null; kill $W 2>/dev/null; wait $W 2>/dev/null
find "$DU" -maxdepth 3 -exec stat -f "%N|%z|%m" {} \; 2>/dev/null | LC_ALL=C sort > "$D/default-meta-after.txt"
cmp -s "$D/default-meta-before.txt" "$D/default-meta-after.txt" && U=default_unchanged || U=DEFAULT_CHANGED
echo "exit=$C label=$L $U $(grep -c '^FAIL' "$D/stdout.log") FAIL; $(grep -E 'RESULT|failures=' "$D/stdout.log" | tail -1)"
