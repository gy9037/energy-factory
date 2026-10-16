#!/bin/bash
# Sequential R-V1 runs; stop at the first non-PASS. Args: label:runner:arg ...
cd "/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1/docs/verification/evidence/ft05/run-20261016T111504Z-rv1" || exit 9
for spec in "$@"; do
  IFS=: read -r label runner arg <<< "$spec"
  echo "=== $label $(date -u +%H:%M:%S) load $(sysctl -n vm.loadavg)"
  python3 -B drivers/rv1_run.py run "$label" "$runner" "$arg" > "/tmp/rv1-$label.log" 2>&1
  rc=$?
  tail -c 1500 "/tmp/rv1-$label.log"
  echo
  if [ $rc -ne 0 ]; then echo "STOP at $label rc=$rc"; exit $rc; fi
done
echo "ALL DONE $(date -u +%H:%M:%S)"
