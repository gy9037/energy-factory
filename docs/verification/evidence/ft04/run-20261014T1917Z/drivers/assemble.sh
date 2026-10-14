#!/bin/bash
# Copy the b00ea59 build records, the guarded counterexample rerun, the HEAD a2447fb source tests and the
# revert checks into the evidence dir. Links are never copied (rsync --no-links); snapshot/, scratch/
# and home/ are recorded as lstat listings only.
set -eu
WT="/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1"
E="$WT/docs/verification/evidence/ft04/run-20261014T1917Z"
R=$(cat /tmp/ft04/rv/ROOT.txt)
P4="/Users/guoyong/Library/Application Support/EnergyFactoryP4"
[ -e "$E" ] && { echo "$E exists"; exit 9; }
mkdir -p "$E/build" "$E/rerun" "$E/tests/revert" "$E/defstat" "$E/drivers"

# build: b00ea59 package records (defstat stdout of the export goes to defstat/)
for f in export-b00ea59.log export-times.txt status-before.txt zip-members-b00ea59.txt pck-members-b00ea59.txt \
  pck-diff-2253b74-b00ea59.txt sha256.txt zip-member-sha256.txt; do cp "/tmp/ft04/rv/build/$f" "$E/build/$f"; done
cp "$WT/docs/verification/evidence/ft03/run-20261014T1745Z/build/pck_dir.py" "$E/build/pck_dir.py"

# rerun: everything except the snapshot, scratch dirs, homes and links
rsync -a --no-links --exclude=/snapshot --exclude=scratch --exclude=home "$R/" "$E/rerun/"
cp /tmp/ft04/rv/all.log "$E/rerun/all.log"
(cd "$R" && python3 -B /tmp/ft03fix/lslist.py probes-source/home probes-package/home control/probes-package-2253b74/home \
  ft03-model-source/home ft03-model-package/home ft04-model-source/home ft04-model-package/home) > "$E/rerun/lstat-listing-homes.txt"
(cd "$R" && python3 -B /tmp/ft03fix/lslist.py ft03-model-source/scratch ft03-model-package/scratch) > "$E/rerun/lstat-listing-model-scratch.txt"
cp /tmp/ft03fix/lslist.py "$E/rerun/lslist.py"

# tests: HEAD a2447fb source tests + revert checks (scratch dirs as listings)
F=/tmp/ft04/rv/final
for f in head.txt rc.txt import.log model.log model.json ui.log ui.json gates.log ft04.log ft04.json \
  revert-tick-c99a096.txt revert-world-c99a096.txt; do cp "$F/$f" "$E/tests/$f"; done
cp "$F/defstat-before.txt" "$E/tests/defstat-stdout-before.txt"
cp "$F/defstat-after.txt" "$E/tests/defstat-stdout-after.txt"
for t in tick-c99a096 world-c99a096; do
  mkdir -p "$E/tests/revert/$t"
  cp /tmp/ft04/rv/revert/$t/run.log /tmp/ft04/rv/revert/$t/out.json "$E/tests/revert/$t/"
done
(cd "$F" && python3 -B /tmp/ft03fix/lslist.py scratch-model scratch-ui) > "$E/tests/lstat-listing-scratch.txt"

# default-dir metadata (EnergyFactoryP4 name|size|mtime; never opened), path replaced by <P4>
for f in /tmp/ft03/def-rv-*.txt; do sed "s|$P4|<P4>|" "$f" > "$E/defstat/$(basename "$f")"; done
sed "s|$P4|<P4>|" /tmp/uib/def-before2.txt > "$E/defstat/baseline-def-before2.txt"
cp /tmp/ft04/rv/build/defstat-export-before.txt "$E/defstat/stdout-export-before.txt"
cp /tmp/ft04/rv/build/defstat-export-after.txt "$E/defstat/stdout-export-after.txt"

# drivers
cp /tmp/ft03/defstat.sh /tmp/ft04/rv/export.sh /tmp/ft04/rv/probes.gd /tmp/ft04/rv/show.py /tmp/ft04/rv/revert_check.sh \
  /tmp/ft04/rv/final-tests.sh /tmp/ft04/rv/assemble.sh "$E/drivers/"
cp "$WT/docs/verification/evidence/ft03/run-20261014T1745Z/drivers/index.py" "$E/drivers/index.py"
(cd "$R" && for m in probes-source probes-package control/probes-package-2253b74; do python3 -B /tmp/ft04/rv/show.py $m/result.json | sed "s|^|$m  |"; done) > "$E/rerun/probes-compact.txt"
find "$E" -type l
du -sh "$E"
find "$E" -type f | wc -l
