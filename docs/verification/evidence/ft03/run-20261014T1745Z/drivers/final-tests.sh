#!/bin/bash
# Final source checks at HEAD for the FT-03 fix evidence (import, FT-03 model, FT-03 UI, FT-04 model, gates),
# with the default-dir metadata check before and after.
# usage: final-tests.sh <evidence tests dir (must not exist)>
set -u
WT="/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1"
G="$WT/.tools/godot-macos/Godot.app/Contents/MacOS/Godot"
E="$1"
S=/tmp/ft03fix/final
[ -e "$S" ] && { echo "scratch exists: $S"; exit 9; }
[ -e "$E" ] && { echo "evidence dir exists: $E"; exit 9; }
mkdir -p "$S/model" "$S/ui" "$E"
cd "$WT"
{ echo "HEAD $(git rev-parse HEAD)"; echo "# git status --short of tracked product/test paths (empty = clean)"; git status --short --untracked-files=no -- src content tests docs/ft02 export_presets.cfg project.godot formal_main.tscn; echo "# engine sha256 $(shasum -a 256 "$G" | cut -c1-64)"; date "+start %Y-%m-%dT%H:%M:%S%z"; } > "$E/head.txt"
bash /tmp/ft03/defstat.sh fixfinal-before > "$E/defstat-before.txt"
HOME=/tmp/godot-home "$G" --headless --path "$WT" --import > "$S/import.log" 2>&1; echo "import rc=$?" >> "$E/rc.txt"
HOME=/tmp/godot-home "$G" --headless --path "$WT" --script tests/formal/ft03_model_runner.gd ++ --scratch="$S/model" --out="$E/model.json" > "$S/model.log" 2>&1; echo "model rc=$?" >> "$E/rc.txt"
HOME=/tmp/godot-home "$G" --headless --path "$WT" --script tests/formal/ft03_ui_runner.gd ++ --scratch="$S/ui" --out="$E/ui.json" > "$S/ui.log" 2>&1; echo "ui rc=$?" >> "$E/rc.txt"
HOME=/tmp/godot-home "$G" --headless --path "$WT" --script tests/formal/ft04_model_runner.gd ++ --out="$E/ft04.json" > "$S/ft04.log" 2>&1; echo "ft04 rc=$?" >> "$E/rc.txt"
python3 -B tests/formal/ft03_gates.py > "$S/gates.log" 2>&1; echo "gates rc=$?" >> "$E/rc.txt"
bash /tmp/ft03/defstat.sh fixfinal-after > "$E/defstat-after.txt"
date "+end %Y-%m-%dT%H:%M:%S%z" >> "$E/head.txt"
for f in import model ui ft04 gates; do sed 's/\x1b\[[0-9;]*m//g' "$S/$f.log" > "$E/$f.log"; done
cat "$E/head.txt" "$E/rc.txt" "$E/defstat-before.txt" "$E/defstat-after.txt"
grep -h -E "FT0[34]_|checks=|files=" "$E"/*.log
echo "error lines per log:"; for f in import model ui ft04 gates; do echo "$f $(grep -c -E 'ERROR|SCRIPT ERROR|WARNING' "$E/$f.log")"; done
