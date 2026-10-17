#!/bin/bash
# One engine at a time, stop at the first NOT PASS. Run from anywhere; works in the run directory.
set -e -o pipefail
cd "$(dirname "$0")/.."
E="$(pwd)"
run() { python3 drivers/ir03_run.py run "$@" | head -3; }
run v03-demo v03 --v03-mode=demo --prev=
run v03-reject v03 --v03-mode=reject --prev=
run v03-load v03 --v03-mode=load --prev=
run v03-reopen v03 --v03-mode=reopen "--prev=$E/v03-load/result.json"
for pair in "reg-ft03m:ft03m" "reg-ft05:ft05" "reg-ft04m:ft04m" "reg-ft04s:ft04s" "reg-m1:m1" "reg-m1fb:m1fb"; do
  run "${pair%%:*}" "${pair##*:}"
done
echo "ALL PASS"
