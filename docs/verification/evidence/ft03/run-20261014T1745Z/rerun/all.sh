#!/bin/bash
# usage: all.sh <ROOT>  -- runs every mode once, in order, logging to <ROOT>/all.log
ROOT="$1"
cd "$ROOT"
for m in probes package-probes boundary-source boundary-package control/package-probes control/boundary-package model-source model-package; do
	echo "== $m $(date +%H:%M:%S)"
	python3 -B "$ROOT/run-rerun.py" "$ROOT" "$m"
	echo "exit=$?"
done
