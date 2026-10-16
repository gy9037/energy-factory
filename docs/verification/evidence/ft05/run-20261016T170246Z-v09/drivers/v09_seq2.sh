#!/bin/bash
# FT05 V09 batch 2 (after seq-1 ALL PASS): new-process first queries up to >= 3 processes per fixture.
# seq-1 left dense / solar / afford / bmid at 1 process and c / blate at 2; each run below is one more
# process whose first (cold) sample is a new-process first query. Same overlay v2, same stop rule.
cd "$(dirname "$0")/.." || exit 2
W=drivers/v09_run.py
run() { echo "== $(date -u +%H:%M:%S) $*"; python3 $W run "$@" 2>&1 | tail -1 | cut -c1-400; [ "${PIPESTATUS[0]}" -eq 0 ] || { echo "STOP at $1"; exit 1; }; }
run m-dense-3 v09 --mode=matrix --fixture=dense --cold=1
run m-dense-4 v09 --mode=matrix --fixture=dense --cold=1
run m-solar-2 v09 --mode=matrix --fixture=solar --cold=1
run m-solar-3 v09 --mode=matrix --fixture=solar --cold=1
run m-afford-2 v09 --mode=matrix --fixture=afford --cold=1
run m-afford-3 v09 --mode=matrix --fixture=afford --cold=1
run m-bmid-2 v09 --mode=matrix --fixture=bmid --cold=1
run m-bmid-3 v09 --mode=matrix --fixture=bmid --cold=1
run m-c-3 v09 --mode=matrix --fixture=c --cold=1
run m-blate-3 v09 --mode=matrix --fixture=blate --cold=1
echo "== $(date -u +%H:%M:%S) ALL PASS"
