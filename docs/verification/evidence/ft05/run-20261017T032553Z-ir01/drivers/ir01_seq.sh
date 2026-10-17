#!/bin/bash
# One engine at a time, stop at the first NOT PASS. Run from the run directory.
set -e -o pipefail
cd "$(dirname "$0")/.."
for pair in "ft05:ft05" "probe:probe" "reg-ft04m:ft04m" "reg-ft04s:ft04s" "reg-m1:m1" "reg-m1fb:m1fb" "reg-ft03m:ft03m"; do
  python3 drivers/ir01_run.py run "${pair%%:*}" "${pair##*:}" | head -3
done
echo "ALL PASS"
