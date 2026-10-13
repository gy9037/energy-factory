#!/bin/bash
# DEV ONLY (round-2 batch 2, A6/A7): run a SceneTree script against a git-archive copy of the P5 source with an
# isolated HOME, its own --log-file and --verification-dir. Never the P5 repo, never the default save.
# Usage: PROJ=<project copy> RUNS=<runs root> run3.sh <headless|windowed|import> <label> [script path] [user args...]
GODOT="/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory/.tools/godot-macos/Godot.app/Contents/MacOS/Godot"
: "${PROJ:?PROJ not set}"; : "${RUNS:?RUNS not set}"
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
# Watchdog: a GDScript error can leave a SceneTree script waiting forever. MAXS seconds (default 900).
( sleep "${MAXS:-900}"; kill -0 $P 2>/dev/null && { echo "WATCHDOG_KILL after ${MAXS:-900}s" >> "$D/stdout.log"; kill $P; } ) & W=$!
wait $P; C=$?; kill $W 2>/dev/null; wait $W 2>/dev/null
find "$DU" -maxdepth 3 -exec stat -f "%N|%z|%m" {} \; 2>/dev/null | LC_ALL=C sort > "$D/default-meta-after.txt"
cmp -s "$D/default-meta-before.txt" "$D/default-meta-after.txt" && U=default_unchanged || U=DEFAULT_CHANGED
echo "exit=$C label=$L $U $(grep -c '^FAIL' "$D/stdout.log") FAIL; $(grep -E 'RESULT|failures=|PASS.*FAIL' "$D/stdout.log" | tail -1)"
