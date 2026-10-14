#!/bin/bash
# P5 info-layer package (aa84450, user playtest P1: U-10/U-04/U-09/U-07/U-08/U-03), run-20261014T0452Z.
# Through info1.sh against EnergyFactoryP5-aa84450. HEADLESS ONLY: the user may be playing on this machine,
# so nothing here opens a window. Not run here (deferred, see LOCK.md): E1-00 (template binary, window),
# E1-01 p5_layout_runner, E1-02, E1-05 full driver (screenshots), E1-06, E1-08, E1-CMP, R2V2-A6A7, R2B-A6A7
# (all windowed T2 drivers), and 125/150% screenshots.
# - INFO/p5_info_runner: tests/p5_info_runner.gd (new in aa84450), the check of record for the six items.
# - INFO-OPS-ALERT: drivers/info_ops_alert.gd (this run), the ops page with 0-3 pinned alerts (P5.md known
#   limitation: the ops page scrolls when alerts are shown; research buttons stay in view).
# - INFO-GLYPHS: drivers/info_glyphs.gd (this run), the static-table part of E1-05 run headless against
#   drivers/static_strings_aa84450.json (generated with the locked e1 generator from an aa84450 archive).
# - E1-10: tests/p5_ui_runner.gd, p5_d1_runner.gd, p5_theme_runner.gd (as in r2v2). p5_theme_runner is
#   expected to fail exactly one check in a pck run (D5 override_not_persisted: the pck holds only .gdc),
#   as in r2v2 (30/1); from source it is 31/0.
# Project runners are tests/*.gd of the P5 working tree (tracked diff 0 vs aa84450; each run records the
# script sha256).
# Appends one line per run to RUN-LOG.txt: case/label, local start-end, exit, result line.
P5="/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-p5"
EV="$P5/docs/verification/evidence"
HERE="$EV/info1/run-20261014T0452Z"
L="$HERE/drivers/info1.sh"; T="$P5/tests"
one() {
	local c="$1" l="$2"; shift 2
	local s; s=$(date +%H:%M:%S)
	bash "$L" "$@" > /dev/null 2>&1; local code=$?
	local r; r=$(grep -hE 'E1RESULT|_RESULT|_TEST_RESULT|WATCHDOG_KILL' "$HERE/$c/$l/stdout.log" 2>/dev/null | tail -1)
	printf '%-44s %s-%s exit=%s %s\n' "$c/$l" "$s" "$(date +%H:%M:%S)" "$code" "$r" | tee -a "$HERE/RUN-LOG.txt"
}
one INFO p5_info_runner t2 INFO p5_info_runner headless "$T/p5_info_runner.gd"
one INFO-OPS-ALERT t2_ops_alert_run1 t2 INFO-OPS-ALERT t2_ops_alert_run1 headless "$HERE/drivers/info_ops_alert.gd"
one INFO-GLYPHS t2_glyphs_run1 t2 INFO-GLYPHS t2_glyphs_run1 headless "$HERE/drivers/info_glyphs.gd" "--strings=$HERE/drivers/static_strings_aa84450.json"
one E1-10 p5_ui_runner t2 E1-10 p5_ui_runner headless "$T/p5_ui_runner.gd"
one E1-10 p5_d1_runner t2 E1-10 p5_d1_runner headless "$T/p5_d1_runner.gd"
one E1-10 p5_theme_runner t2 E1-10 p5_theme_runner headless "$T/p5_theme_runner.gd"
