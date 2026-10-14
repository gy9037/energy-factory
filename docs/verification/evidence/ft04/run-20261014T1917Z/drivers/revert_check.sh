#!/bin/bash
# Runs the current runner against the pre-fix version (<rev>) of one source file, then restores the
# working-tree file and verifies its hash. Output: /tmp/ft04/rv/revert/<tag>/
# usage: revert_check.sh <src path rel to WT> <rev> <ft03|ft04> <tag>
WT="/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1"
G="$WT/.tools/godot-macos/Godot.app/Contents/MacOS/Godot"
F="$1"; REV="$2"; RUN="$3"; TAG="$4"
D=/tmp/ft04/rv/revert/$TAG
rm -rf "$D"; mkdir -p "$D/scratch"
cd "$WT"
cp "$F" "$D/fixed.gd"
before=$(shasum -a 256 "$F" | awk '{print $1}')
git show "$REV:$F" > "$F"
echo "running $RUN against $REV:$F ($(shasum -a 256 "$F" | awk '{print $1}')); runner $(shasum -a 256 tests/formal/${RUN}_model_runner.gd | cut -c1-16)"
if [ "$RUN" = "ft03" ]; then
  HOME=/tmp/godot-home "$G" --headless --path "$WT" --script tests/formal/ft03_model_runner.gd ++ --scratch="$D/scratch" --out="$D/out.json" > "$D/run.log" 2>&1
else
  HOME=/tmp/godot-home "$G" --headless --path "$WT" --script tests/formal/ft04_model_runner.gd ++ --out="$D/out.json" > "$D/run.log" 2>&1
fi
echo "godot rc=$?"
grep -E "^FAIL|FT03_MODEL|FT04_MODEL|SCRIPT ERROR" "$D/run.log" | head -40
cp "$D/fixed.gd" "$F"
after=$(shasum -a 256 "$F" | awk '{print $1}')
if [ "$before" = "$after" ]; then echo "restored OK $after"; else echo "RESTORE MISMATCH"; fi
