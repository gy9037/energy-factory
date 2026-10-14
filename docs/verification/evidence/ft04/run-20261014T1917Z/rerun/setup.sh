#!/bin/bash
# usage: setup.sh <ROOT>   (ROOT must not exist)
# Snapshot of a2447fb (product files identical to the fixed commit b00ea59; a2447fb only changes
# tests/formal/ft04_model_runner.gd) + driver copies (probe driver, a2447fb runners, run-rv.py).
set -eu
ROOT="$1"
WT="/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1"
REV=a2447fb
mkdir "$ROOT"
mkdir "$ROOT/snapshot" "$ROOT/drivers"
cd "$WT"
git diff --stat b00ea59 $REV > "$ROOT/b00ea59-vs-$REV.diffstat.txt"
git archive $REV content src tests docs/ft02 export_presets.cfg formal_main.tscn project.godot | tar -x -C "$ROOT/snapshot"
cp /tmp/ft04/rv/probes.gd "$ROOT/drivers/probes.gd"
git show $REV:tests/formal/ft03_model_runner.gd > "$ROOT/drivers/ft03_model_runner.gd"
git show $REV:tests/formal/ft04_model_runner.gd > "$ROOT/drivers/ft04_model_runner.gd"
cp /tmp/ft04/rv/run-rv.py /tmp/ft04/rv/setup.sh /tmp/ft04/rv/all.sh "$ROOT/"
cd "$ROOT"
shasum -a 256 drivers/* run-rv.py setup.sh all.sh > setup-sha256.txt
(cd snapshot && find . -type f | LC_ALL=C sort | xargs shasum -a 256) > snapshot-sha256.txt
echo "setup ok: $(wc -l < snapshot-sha256.txt) snapshot files; snapshot $REV"
