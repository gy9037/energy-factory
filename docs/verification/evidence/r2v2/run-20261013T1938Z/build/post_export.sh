#!/bin/bash
# P5 v2 package, run-20261013T1938Z: steps after export.sh (same outputs as r2pkg/run-20261013T1835Z/build/).
# - copies the zip to builds/macos/ only if that name does not exist; unpacks with ditto to a new dir;
# - zip sha256 + listing, member manifest (path|bytes|sha256), codesign details + verify;
# - pck directory and comparison with the 9b67fd8 package (the last locked package), by stored md5+size;
# - for differing .godot cache entries: extract both with stored-md5 check and compare as sets;
# - executable compared with the 9b67fd8 one after removing the ad-hoc signature (copies under /tmp);
# - pck members from the export log (savepack lines); engine/template sha256;
# - source boundary 9b67fd8 -> 7d7278b.
# pck_dir.py, pck_extract.py, uid_cache_compare.py are unchanged copies of the r2pkg build/ tools.
# Nothing under builds/macos/ is changed except the new zip and its new unpack dir.
set -u
R=/tmp/r2v2-run-20261013T1938Z
REPO="/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-p5"
E="$REPO/docs/verification/evidence/r2v2/run-20261013T1938Z/build"
TOOLS="/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory/.tools"
M="/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory/builds/macos"
Z="$M/EnergyFactoryP5-7d7278b.zip"; U="$M/p5-fixed-7d7278b"
OLD="$M/p5-fixed-9b67fd8"; APPN="Energy Factory P4.app"
PCKR="Contents/Resources/Energy Factory P4.pck"; BINR="Contents/MacOS/Energy Factory P4"
[ -e "$Z" ] && { echo "exists: $Z"; exit 93; }
[ -e "$U" ] && { echo "exists: $U"; exit 93; }
for p in pck_dir.py pck_extract.py uid_cache_compare.py; do cp "$REPO/docs/verification/evidence/r2pkg/run-20261013T1835Z/build/$p" "$E/$p"; done
echo "--- export log error/warning lines"
grep -inE "error|warning" "$E/export-stdout.log" "$E/export-engine.log" | head; echo "(end)"
cp "$R/out/EnergyFactoryP5-7d7278b.zip" "$Z"
(cd "$M" && shasum -a 256 EnergyFactoryP5-7d7278b.zip) > "$E/package-zip.sha256"
cmp "$R/out/EnergyFactoryP5-7d7278b.zip" "$Z" && echo "zip copy identical to /tmp export"
unzip -l "$Z" > "$E/zip-listing.txt"
ditto -x -k "$Z" "$U"
(cd "$U" && find . -type f | LC_ALL=C sort | while IFS= read -r f; do echo "$f|$(stat -f %z "$f")|$(shasum -a 256 "$f" | cut -c1-64)"; done) > "$E/package-manifest.txt"
codesign -dv "$U/$APPN" > "$E/codesign.txt" 2>&1
codesign --verify --deep --strict -v "$U/$APPN" > "$E/codesign-verify.txt" 2>&1
python3 "$E/pck_dir.py" "$U/$APPN/$PCKR" > "$E/pck-directory.txt"
python3 "$E/pck_dir.py" "$OLD/$APPN/$PCKR" "$U/$APPN/$PCKR" > "$E/pck-compare-9b67fd8.txt"
grep -i "savepack" "$E/export-stdout.log" | grep -o "res://.*" > "$E/pck-members-from-export-log.txt"
# .godot cache entries: same set / order?
# (Moved to build/cache_diff.sh. The first run of this script had the block here and passed "res://..."
#  names to pck_extract.py, which keys entries without that prefix: both extracts failed with KeyError and
#  the block's output was void. cache_diff.sh, with the names fixed, was run after it and wrote
#  pck-cache-diff.txt; see RUN-LOG.txt.)
# Executable without the ad-hoc signature, against 9b67fd8.
X="$R/unsigned-compare"; mkdir -p "$X"
cp "$OLD/$APPN/$BINR" "$X/bin-9b67fd8"; cp "$U/$APPN/$BINR" "$X/bin-7d7278b"
codesign --remove-signature "$X/bin-9b67fd8"; codesign --remove-signature "$X/bin-7d7278b"
{
	echo "Executable compared with its ad-hoc signature removed (codesign --remove-signature on copies under $X):"
	for b in bin-9b67fd8 bin-7d7278b; do echo "$b $(stat -f %z "$X/$b") $(shasum -a 256 "$X/$b" | cut -c1-64)"; done
	cmp -s "$X/bin-9b67fd8" "$X/bin-7d7278b" && echo "unsigned executables identical" || echo "unsigned executables DIFFER"
} > "$E/executable-unsigned-compare.txt"
{
	mkdir -p "$R/home-version"
	echo "engine $(cd /tmp && HOME="$R/home-version" "$TOOLS/godot-macos/Godot.app/Contents/MacOS/Godot" --headless --version 2>/dev/null | tail -1) sha256 $(shasum -a 256 "$TOOLS/godot-macos/Godot.app/Contents/MacOS/Godot" | cut -c1-64)"
	echo "template $(shasum -a 256 "$TOOLS/export-templates/templates/macos.zip" | cut -c1-64) .tools/export-templates/templates/macos.zip"
} > "$E/engine-template.txt"
# Source boundary.
{
	echo "# Source boundary: 9b67fd8 (last locked package, r2pkg) -> 7d7278b (this package). Generated $(date -u +%FT%TZ)."
	echo "## commits"; git -C "$REPO" log --oneline 9b67fd8..7d7278b
	echo "## changed paths outside docs/ (git diff --stat 9b67fd8 7d7278b -- . \":(exclude)docs\")"
	git -C "$REPO" diff --stat 9b67fd8 7d7278b -- . ":(exclude)docs"
	echo "## changed paths under docs/: count"; git -C "$REPO" diff --name-only 9b67fd8 7d7278b -- docs | wc -l | tr -d ' '
	echo "## per-area check (0 = unchanged)"
	for p in assets tests src/p1_model.gd src/p2_model.gd src/p3_model.gd src/p4_model.gd src/p3_store.gd src/p3_session.gd src/p4_session.gd src/p3_main.gd src/p4_main.gd src/save_store.gd src/simulation.gd src/p5_view.gd src/p5_field_map.gd src/p5_theme.gd project.godot export_presets.cfg; do
		echo "$p: $(git -C "$REPO" diff --name-only 9b67fd8 7d7278b -- "$p" | wc -l | tr -d ' ') changed file(s)"; done
	echo "## all src/ files changed"; git -C "$REPO" diff --name-only 9b67fd8 7d7278b -- src
	echo "## full src diff"; git -C "$REPO" diff 9b67fd8 7d7278b -- src
} > "$E/source-boundary.txt"
echo "--- zip"; cat "$E/package-zip.sha256"
echo "--- manifest"; cat "$E/package-manifest.txt"
echo "--- codesign"; cat "$E/codesign-verify.txt"
echo "--- pck compare (differs / only)"; grep -vE "^same " "$E/pck-compare-9b67fd8.txt"; echo "same: $(grep -c '^same ' "$E/pck-compare-9b67fd8.txt")"
echo "--- pck members from log: $(wc -l < "$E/pck-members-from-export-log.txt") (docs/tests/.tools/.standards: $(grep -cE 'res://(docs|tests|\.tools|\.standards)/' "$E/pck-members-from-export-log.txt"))"
echo "--- cache"; cat "$E/pck-cache-diff.txt"
echo "--- exe"; cat "$E/executable-unsigned-compare.txt"
echo "--- engine"; cat "$E/engine-template.txt"
