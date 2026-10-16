#!/bin/bash
# FT05 V09 batch 3: runner overlay v3 adds the "dusk" fixture (d with t = 720), the latest first future
# sale a sun-driven layout can reach (forecast tick 720). 20 cold / 100 hot / >= 3 new processes, plus
# misses; every process stays well inside the 600 s watchdog. Same stop rule.
cd "$(dirname "$0")/.." || exit 2
W=drivers/v09_run.py
run() { echo "== $(date -u +%H:%M:%S) $*"; python3 $W run "$@" 2>&1 | tail -1 | cut -c1-400; [ "${PIPESTATUS[0]}" -eq 0 ] || { echo "STOP at $1"; exit 1; }; }
run m-dusk-1 v09 --mode=matrix --fixture=dusk --cold=10
run m-dusk-2 v09 --mode=matrix --fixture=dusk --cold=10
run m-dusk-3 v09 --mode=matrix --fixture=dusk --hot=20
run m-dusk-4 v09 --mode=matrix --fixture=dusk --hot=20
run m-dusk-5 v09 --mode=matrix --fixture=dusk --hot=20
run m-dusk-6 v09 --mode=matrix --fixture=dusk --hot=20
run m-dusk-7 v09 --mode=matrix --fixture=dusk --hot=20
run m-dusk-8 v09 --mode=matrix --fixture=dusk --cold=1 --miss=3
echo "== $(date -u +%H:%M:%S) ALL PASS"
