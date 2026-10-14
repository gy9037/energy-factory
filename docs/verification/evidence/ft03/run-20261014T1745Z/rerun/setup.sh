#!/bin/bash
# usage: setup.sh <ROOT>   (ROOT must not exist)
# Snapshot of the fixed commit + copies of the reviewer drivers with only the hard-coded root changed.
set -eu
ROOT="$1"
WT="/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1"
REV=/private/tmp/ft03-independent-7yo2o7bn
mkdir "$ROOT"
mkdir "$ROOT/snapshot" "$ROOT/drivers" "$ROOT/control" "$ROOT/reviewer-orig"
cd "$WT"
git archive 2253b74 content src tests docs/ft02 export_presets.cfg formal_main.tscn project.godot | tar -x -C "$ROOT/snapshot"
for f in probes.gd boundaries.gd run-independent.py; do cp "$REV/$f" "$ROOT/reviewer-orig/$f"; done
for d in "$ROOT" "$ROOT/control"; do
	for f in probes.gd boundaries.gd; do
		sed "s#/private/tmp/ft03-independent-7yo2o7bn#$d#g" "$REV/$f" > "$d/$f"
	done
done
cp "$WT/tests/formal/ft03_model_runner.gd" "$ROOT/drivers/ft03_model_runner.gd"
cp /tmp/ft03fix/rerun/run-rerun.py "$ROOT/run-rerun.py"
cd "$ROOT"
shasum -a 256 reviewer-orig/* probes.gd boundaries.gd control/probes.gd control/boundaries.gd drivers/ft03_model_runner.gd run-rerun.py > setup-sha256.txt
for f in probes.gd boundaries.gd; do diff reviewer-orig/$f $f > diff-$f.txt || true; diff reviewer-orig/$f control/$f > diff-control-$f.txt || true; done
(cd snapshot && find . -type f | LC_ALL=C sort | xargs shasum -a 256) > snapshot-sha256.txt
echo "setup ok: $(wc -l < snapshot-sha256.txt) snapshot files"
