#!/bin/bash
# FT05 V09 batch: one engine at a time, stop at the first non-PASS (STOP: artifacts kept, no rerun here).
# Heavy fixtures are split over several processes so that each stays inside the 600 s watchdog; every
# process starts with a new forecast cache, so its first sample is also a new-process first query.
cd "$(dirname "$0")/.." || exit 2
W=drivers/v09_run.py
run() { echo "== $(date -u +%H:%M:%S) $*"; python3 $W run "$@" 2>&1 | tail -1 | cut -c1-400; [ "${PIPESTATUS[0]}" -eq 0 ] || { echo "STOP at $1"; exit 1; }; }
# P1/P3: d (cold first sale at forecast tick 361, then the exact cached entry); hot 10 already in m-d-1
run m-d-2 v09 --mode=matrix --fixture=d --cold=8 --hot=12
run m-d-3 v09 --mode=matrix --fixture=d --cold=9 --hot=12
run m-d-4 v09 --mode=matrix --fixture=d --hot=22
run m-d-5 v09 --mode=matrix --fixture=d --hot=22
run m-d-6 v09 --mode=matrix --fixture=d --hot=22
run m-d-7 v09 --mode=matrix --fixture=d --cold=1 --miss=4
# P2: c (cold, full 1440 window, no sale; no positive suffix, so "hot" is a plain repeat)
run m-c-1 v09 --mode=matrix --fixture=c --cold=10 --miss=1
run m-c-2 v09 --mode=matrix --fixture=c --cold=10 --hot=2
# P5: blate (late qualified candidate), a (all 522 unqualified), replica (522 candidates)
run m-blate-1 v09 --mode=matrix --fixture=blate --cold=10 --hot=2 --miss=1
run m-blate-2 v09 --mode=matrix --fixture=blate --cold=10
run m-a-1 v09 --mode=matrix --fixture=a --cold=7 --hot=1
run m-a-2 v09 --mode=matrix --fixture=a --cold=7 --miss=1
run m-a-3 v09 --mode=matrix --fixture=a --cold=7
run m-replica-1 v09 --mode=matrix --fixture=replica --cold=5 --hot=1
run m-replica-2 v09 --mode=matrix --fixture=replica --cold=5
run m-replica-3 v09 --mode=matrix --fixture=replica --cold=5
run m-replica-4 v09 --mode=matrix --fixture=replica --cold=5
# RECOVERING pump: Session.frame() loop and FormalMain in the engine main loop
run p-dense-s14400 v09 --mode=pump --fixture=dense --gap=14400
run p-dense-ui3600 v09 --mode=pump --fixture=dense --gap=3600 --ui
run p-c-s v09 --mode=pump --fixture=c --gap=120 --frames=3
run p-c-ui v09 --mode=pump --fixture=c --gap=120 --frames=3 --ui
run p-d-s v09 --mode=pump --fixture=d --gap=120 --frames=3
run p-d-ui v09 --mode=pump --fixture=d --gap=120 --frames=3 --ui
run p-a-s v09 --mode=pump --fixture=a --gap=120 --frames=2
run p-replica-s v09 --mode=pump --fixture=replica --gap=120 --frames=1
echo "== $(date -u +%H:%M:%S) ALL PASS"
