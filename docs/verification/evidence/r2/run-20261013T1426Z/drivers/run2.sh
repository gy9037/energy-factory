#!/bin/bash
# DEV ONLY (round-2 A3/A4/A5): run a SceneTree script against the git archive of 71b6749 with an isolated
# HOME, its own --log-file and --verification-dir. Never the P5 repo, never the default save.
# Usage: run.sh <headless|windowed> <label> <script path (res:// or abs)> [user args...]
GODOT="/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory/.tools/godot-macos/Godot.app/Contents/MacOS/Godot"
PROJ=/tmp/r2-run-20261013/proj-71b6749
HL="$1"; L="$2"; S="$3"; shift 3
D="/tmp/r2-run-20261013/runs-71b6749/$L"; [ -e "$D" ] && { echo "run dir exists: $D"; exit 93; }; mkdir -p "$D/save" "$D/home"
A=("$GODOT"); [ "$HL" = headless ] && A+=(--headless)
A+=(--path "$PROJ" --log-file "$D/engine.log" -s "$S" -- "--verification-dir=$D/save" "$@")
printf '%s\n' "${A[@]}" > "$D/argv.txt"
DU="/Users/guoyong/Library/Application Support/EnergyFactoryP4"
find "$DU" -maxdepth 3 -exec stat -f "%N|%z|%m" {} \; 2>/dev/null | LC_ALL=C sort > "$D/default-meta-before.txt"
(cd /tmp && HOME="$D/home" "${A[@]}" > "$D/stdout.log" 2>&1); C=$?
find "$DU" -maxdepth 3 -exec stat -f "%N|%z|%m" {} \; 2>/dev/null | LC_ALL=C sort > "$D/default-meta-after.txt"
cmp -s "$D/default-meta-before.txt" "$D/default-meta-after.txt" && U=default_unchanged || U=DEFAULT_CHANGED
echo "exit=$C label=$L $U $(grep -c '^FAIL' "$D/stdout.log") FAIL; $(grep -E 'RESULT|failures=' "$D/stdout.log" | tail -1)"
