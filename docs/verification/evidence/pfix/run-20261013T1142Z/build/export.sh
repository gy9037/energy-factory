#!/bin/bash
# Re-export f54e9fd with HOME isolated. The first export (E0) ran with the real HOME and bumped the
# default user dir's own mtime. This run records the default dir (including the dir entry itself)
# before/after and what the editor writes under the isolated HOME.
set -u
R=/tmp/pfix-run-20261013T1142Z
REPO="/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-p5"
TOOLS="/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory/.tools"
GODOT="$TOOLS/godot-macos/Godot.app/Contents/MacOS/Godot"
SRC="$R/src2-f54e9fd"
H="$R/home-export"
E="$R/E0b"
OUT="$R/out2/EnergyFactoryP5-f54e9fd.zip"
DEF="/Users/guoyong/Library/Application Support/EnergyFactoryP4"
mkdir -p "$SRC" "$H" "$E" "$R/out2"
git -C "$REPO" archive f54e9fd | tar -x -C "$SRC"
ln -s "$TOOLS" "$SRC/.tools"
meta() { stat -f '%N|%z|%m' "$DEF" "$DEF"/* "$DEF"/logs/* | sed "s|$DEF|<default>|"; }
meta > "$E/default-userdir-meta-before.txt"
find "$H" > "$E/isolated-home-before.txt"
{
  echo "start $(date -u +%FT%TZ)"
  echo "HOME=$H $GODOT --headless --path $SRC --export-debug macOS $OUT --log-file $E/export-engine.log"
} > "$E/export-cmd.txt"
HOME="$H" "$GODOT" --headless --path "$SRC" --export-debug macOS "$OUT" --log-file "$E/export-engine.log" > "$E/export-stdout.raw" 2>&1
rc=$?
{ echo "exit $rc"; echo "end $(date -u +%FT%TZ)"; } >> "$E/export-cmd.txt"
meta > "$E/default-userdir-meta-after.txt"
find "$H" -exec stat -f '%N|%z|%m' {} \; | sed "s|$H|<isolated-home>|" > "$E/isolated-home-after.txt"
cat "$E/export-cmd.txt"
echo "--- default dir diff (before vs after)"
diff "$E/default-userdir-meta-before.txt" "$E/default-userdir-meta-after.txt" && echo "identical"
echo "--- isolated home: app user dir entries"
grep "EnergyFactoryP4" "$E/isolated-home-after.txt"
