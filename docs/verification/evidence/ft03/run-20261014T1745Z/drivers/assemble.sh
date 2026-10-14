#!/bin/bash
# Copy the FT-03 fix build records and the counterexample rerun into the evidence dir.
# Links are never copied (rsync --no-links); dirs that hold links or many scratch files are recorded as lstat listings.
set -eu
WT="/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1"
E="$WT/docs/verification/evidence/ft03/run-20261014T1745Z"
R=/private/tmp/ft03-fixrerun-20261015T0200
P4="/Users/guoyong/Library/Application Support/EnergyFactoryP4"
[ -d "$E/tests" ] || { echo "run final-tests.sh first"; exit 9; }
[ -e "$E/build" ] && { echo "build exists"; exit 9; }
mkdir -p "$E/build/superseded-dbf92fb" "$E/rerun" "$E/defstat" "$E/drivers"

# build: 2253b74 package
cp /tmp/ft03fix/export-2253b74.log /tmp/ft03fix/zip-members-2253b74.txt /tmp/ft03fix/pck-members-2253b74.txt /tmp/ft03fix/pck-diff-2253b74.txt "$E/build/"
cp "$WT/docs/verification/evidence/ft03/run-20261014T1442Z/build/pck_dir.py" "$E/build/pck_dir.py"
cp /tmp/ft03fix/jsonmd5.py "$E/build/jsonmd5.py"
python3 -B /tmp/ft03fix/jsonmd5.py "$WT" 2253b74 /tmp/ft03fix/pck-members-2253b74.txt > "$E/build/source-json-md5.txt"
(cd "$WT/builds/formal-f1" && shasum -a 256 \
  2253b74/macos/EnergyFactoryFormalF1.zip \
  "2253b74/macos/unzipped/Energy Factory Formal Test.app/Contents/Resources/Energy Factory Formal Test.pck" \
  "2253b74/macos/unzipped/Energy Factory Formal Test.app/Contents/MacOS/Energy Factory Formal Test" \
  bda18fe/macos/EnergyFactoryFormalF1.zip \
  "bda18fe/macos/unzipped/Energy Factory Formal Test.app/Contents/Resources/Energy Factory Formal Test.pck" \
  "bda18fe/macos/unzipped/Energy Factory Formal Test.app/Contents/MacOS/Energy Factory Formal Test" \
  "$WT/.tools/godot-macos/Godot.app/Contents/MacOS/Godot") > "$E/build/sha256.txt"
# superseded first export of dbf92fb (packed builds/.../icon.icns; not used for any rerun)
cp /tmp/ft03fix/export-dbf92fb.log "$E/build/superseded-dbf92fb/export-dbf92fb.log"
cp /tmp/ft03fix/zip-members.txt "$E/build/superseded-dbf92fb/zip-members.txt"
cp /tmp/ft03fix/pck-members.txt "$E/build/superseded-dbf92fb/pck-members.txt"
cp /tmp/ft03fix/pck-diff.txt "$E/build/superseded-dbf92fb/pck-diff-vs-bda18fe.txt"

# rerun: everything except the snapshot, scratch dirs, probe-data dirs, empty homes and links
rsync -a --no-links --exclude=/snapshot --exclude=scratch --exclude=probe-data --exclude=package-probe-data --exclude=home "$R/" "$E/rerun/"
cp /tmp/ft03fix/rerun/setup.sh "$E/rerun/setup.sh"
(cd "$R" && python3 -B /tmp/ft03fix/lslist.py probe-data package-probe-data control/package-probe-data \
  bin-new/verification bin-qlink/verification bin-qlink/outside-q bin-future/verification \
  control/bin-qlink/verification control/bin-qlink/outside-q control/bin-future/verification \
  bin-new/home bin-qlink/home bin-future/home control/bin-qlink/home control/bin-future/home \
  probes/home package-probes/home boundary-source/home boundary-package/home control/package-probes/home \
  control/boundary-package/home model-source/home model-package/home) > "$E/rerun/lstat-listing.txt"
(cd "$R" && python3 -B /tmp/ft03fix/lslist.py model-source/scratch model-package/scratch) > "$E/rerun/lstat-listing-model-scratch.txt"
cp /tmp/ft03fix/lslist.py "$E/rerun/lslist.py"

# default-dir metadata snapshots (EnergyFactoryP4 name|size|mtime; never opened), path replaced by <P4>
for f in /tmp/ft03/def-fix-*.txt /tmp/ft03/def-fixfinal-*.txt; do sed "s|$P4|<P4>|" "$f" > "$E/defstat/$(basename "$f")"; done
sed "s|$P4|<P4>|" /tmp/uib/def-before2.txt > "$E/defstat/baseline-def-before2.txt"
cp /tmp/ft03/defstat.sh "$E/drivers/defstat.sh"
cp /tmp/ft03fix/final-tests.sh /tmp/ft03fix/assemble.sh "$E/drivers/"
find "$E" -type l
du -sh "$E"
find "$E" -type f | wc -l
