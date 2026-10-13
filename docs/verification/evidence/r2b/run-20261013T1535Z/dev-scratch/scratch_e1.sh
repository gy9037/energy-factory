#!/bin/bash
# DEV ONLY: locked E1 drivers, run in place against the scratch copy (pre-commit), to see which
# expectations the A6/A7 change touches. Results are not evidence.
export PROJ=/tmp/r2b/scratch RUNS=/tmp/r2b/runs-scratch MAXS=900
DR="/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-p5/docs/verification/evidence/e1/run-20261012T1543Z/drivers"
for x in "$@"; do
  L="${x%%=*}"; S="${x#*=}"
  case "$S" in /*|res://*) ;; *) S="$DR/$S";; esac
  rm -rf "$RUNS/$L"; /tmp/r2b/run3.sh windowed "$L" "$S"
done
