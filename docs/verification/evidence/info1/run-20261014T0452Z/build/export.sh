#!/bin/bash
# P5 info-layer package (user playtest P1: U-03/U-04/U-07/U-08/U-09/U-10), run-20261014T0452Z: export of
# feature/p5-visual-demo @ aa84450. Copy of evidence/r2v2/run-20261013T1938Z/build/export.sh with only the
# run id, source hash and paths changed. Same method as there:
# - export source is a git archive of aa84450 outside the repo, plus a .tools symlink (templates);
# - HOME is isolated for the editor; --log-file is given; the editor runs --headless;
# - the real default user dir is recorded before/after as metadata only (name|size|mtime, including
#   the directory itself and subdirectories, find -maxdepth 3); its contents are never read;
# - what the editor writes under the isolated HOME is listed afterwards.
# The zip is written under /tmp first. It is copied to builds/macos/ only if that name does not exist.
set -u
R=/tmp/info1-run-20261014T0452Z
REPO="/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-p5"
TOOLS="/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory/.tools"
GODOT="$TOOLS/godot-macos/Godot.app/Contents/MacOS/Godot"
SRC="$R/src-aa84450"
H="$R/home-export"
E="$REPO/docs/verification/evidence/info1/run-20261014T0452Z/build"
OUT="$R/out/EnergyFactoryP5-aa84450.zip"
DEF="/Users/guoyong/Library/Application Support/EnergyFactoryP4"
for p in "$SRC" "$H" "$R/out"; do [ -e "$p" ] && { echo "exists: $p"; exit 93; }; done
mkdir -p "$SRC" "$H" "$R/out" "$E"
git -C "$REPO" archive aa84450 > "$R/src-aa84450.tar"
tar -x -C "$SRC" -f "$R/src-aa84450.tar"
ln -s "$TOOLS" "$SRC/.tools"
meta() { find "$DEF" -maxdepth 3 -exec stat -f "%N|%z|%m" {} \; 2>/dev/null | sed "s|$DEF|<default>|" | LC_ALL=C sort; }
meta > "$E/default-userdir-meta-before.txt"
find "$H" > "$E/isolated-home-before.txt"
ARGV=("$GODOT" --headless --path "$SRC" --export-debug macOS "$OUT" --log-file "$R/export-engine.log")
printf '%s\n' "${ARGV[@]}" > "$E/export-argv.txt"
{
  echo "archive $(shasum -a 256 "$R/src-aa84450.tar" | cut -c1-64) $R/src-aa84450.tar ($(tar -tf "$R/src-aa84450.tar" | grep -vc '/$') files)"
  echo "start $(date -u +%FT%TZ)"
  echo "cwd /tmp, HOME=$H"
  echo "argv: see export-argv.txt (one argument per line)"
} > "$E/export-cmd.txt"
(cd /tmp && HOME="$H" "${ARGV[@]}" > "$R/export-stdout.log" 2>&1)
rc=$?
{ echo "exit $rc"; echo "end $(date -u +%FT%TZ)"; } >> "$E/export-cmd.txt"
meta > "$E/default-userdir-meta-after.txt"
find "$H" -exec stat -f '%N|%z|%m' {} \; | sed "s|$H|<isolated-home>|" | LC_ALL=C sort > "$E/isolated-home-after.txt"
# Evidence copies of both logs with ANSI colour codes stripped; the raw files stay under $R.
sed 's/\x1b\[[0-9;]*m//g' "$R/export-stdout.log" > "$E/export-stdout.log"
[ -f "$R/export-engine.log" ] && sed 's/\x1b\[[0-9;]*m//g' "$R/export-engine.log" > "$E/export-engine.log"
cat "$E/export-cmd.txt"
echo "--- default dir (before vs after)"
diff "$E/default-userdir-meta-before.txt" "$E/default-userdir-meta-after.txt" && echo "identical"
echo "--- isolated home: app user dir entries"
grep "EnergyFactoryP4" "$E/isolated-home-after.txt"
exit $rc
