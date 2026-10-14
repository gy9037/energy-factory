#!/bin/bash
# Export the fixed commit b00ea59 (macOS release preset) and record the package identity.
# usage: export.sh   (writes /tmp/ft04/rv/build/*; refuses if the build dir already exists)
set -u
WT="/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1"
G="$WT/.tools/godot-macos/Godot.app/Contents/MacOS/Godot"
SHA=b00ea59
B="$WT/builds/formal-f1/$SHA/macos"
O=/tmp/ft04/rv/build
APP="Energy Factory Formal Test.app"
[ -e "$B" ] && { echo "$B exists"; exit 9; }
mkdir -p "$B" "$O"
cd "$WT"
[ "$(git rev-parse --short HEAD)" = "$SHA" ] || { echo "HEAD is not $SHA"; exit 9; }
git status --short src content export_presets.cfg project.godot formal_main.tscn > "$O/status-before.txt"
[ -s "$O/status-before.txt" ] && { echo "product tree not clean"; cat "$O/status-before.txt"; exit 9; }
bash /tmp/ft03/defstat.sh rv-export-before > "$O/defstat-export-before.txt"
date "+start %Y-%m-%d %H:%M:%S %z" > "$O/export-times.txt"
HOME=/tmp/godot-home "$G" --headless --path "$WT" --export-release macOS "$B/EnergyFactoryFormalF1.zip" > "$O/export-$SHA.log" 2>&1
echo "export rc=$?" | tee -a "$O/export-times.txt"
date "+end   %Y-%m-%d %H:%M:%S %z" >> "$O/export-times.txt"
bash /tmp/ft03/defstat.sh rv-export-after > "$O/defstat-export-after.txt"
mkdir "$B/unzipped"
(cd "$B/unzipped" && unzip -q ../EnergyFactoryFormalF1.zip)
unzip -l "$B/EnergyFactoryFormalF1.zip" > "$O/zip-members-$SHA.txt"
PCK="$B/unzipped/$APP/Contents/Resources/Energy Factory Formal Test.pck"
OLD="$WT/builds/formal-f1/2253b74/macos/unzipped/$APP/Contents/Resources/Energy Factory Formal Test.pck"
python3 -B "$WT/docs/verification/evidence/ft03/run-20261014T1745Z/build/pck_dir.py" "$PCK" > "$O/pck-members-$SHA.txt"
python3 -B "$WT/docs/verification/evidence/ft03/run-20261014T1745Z/build/pck_dir.py" "$OLD" "$PCK" > "$O/pck-diff-2253b74-$SHA.txt"
(cd "$WT/builds/formal-f1" && shasum -a 256 \
  $SHA/macos/EnergyFactoryFormalF1.zip \
  "$SHA/macos/unzipped/$APP/Contents/Resources/Energy Factory Formal Test.pck" \
  "$SHA/macos/unzipped/$APP/Contents/MacOS/Energy Factory Formal Test" \
  2253b74/macos/EnergyFactoryFormalF1.zip \
  "2253b74/macos/unzipped/$APP/Contents/Resources/Energy Factory Formal Test.pck" \
  "2253b74/macos/unzipped/$APP/Contents/MacOS/Energy Factory Formal Test" \
  "$G") > "$O/sha256.txt"
{
  echo "pck from zip: $(unzip -p "$B/EnergyFactoryFormalF1.zip" "$APP/Contents/Resources/Energy Factory Formal Test.pck" | shasum -a 256 | cut -c1-64)"
  echo "exe from zip: $(unzip -p "$B/EnergyFactoryFormalF1.zip" "$APP/Contents/MacOS/Energy Factory Formal Test" | shasum -a 256 | cut -c1-64)"
} > "$O/zip-member-sha256.txt"
echo "--- export log error/warning lines:"; grep -c -i -E "error|warning" "$O/export-$SHA.log"
echo "--- pck diff (non-same):"; grep -v "^same" "$O/pck-diff-2253b74-$SHA.txt"
cat "$O/sha256.txt" "$O/zip-member-sha256.txt" "$O/defstat-export-before.txt" "$O/defstat-export-after.txt"
