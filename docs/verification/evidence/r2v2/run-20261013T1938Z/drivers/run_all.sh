#!/bin/bash
# P5 v2 package (7d7278b, PM package check fixes 1/2), run-20261013T1938Z. Through r2v2.sh against
# EnergyFactoryP5-7d7278b. Not the full P1-P4 rounds: the new R2V2-A6A7 driver plus the r2pkg run set
# (evidence/r2pkg/run-20261013T1835Z/drivers/run_all.sh) in the same order, without its three
# *_v2_locked comparisons (their failure sets are explained there and did not change).
# - R2V2-A6A7 (drivers/r2v2_a6a7.gd, this run) is the check of record for fixes 1/2: busy card text/bar
#   follow the job on every pump (0 -> several non-zero batches -> done, monotonic, <= total), the
#   result card only after the commit, and (live _process frames) no stale settlement / revision
#   notice when the card appears, save failure + detail kept, 100/125/150%.
# - R2B-A6A7 (the r2b driver, unchanged bytes) is run as well: the A6/A7 matrix of record so far.
# - Locked E1 drivers run in place from evidence/e1/run-20261012T1543Z/drivers/, unchanged; for E1-06,
#   E1-08, E1-CMP the r2b copies (evidence/r2b/run-20261013T1535Z/drivers/) are the checks of record,
#   as in r2pkg.
# - The E1-05 string table is regenerated for 7d7278b with the locked generator
#   (drivers/static_strings_7d7278b.json; same strings as 9b67fd8, see STRINGS-compare-9b67fd8.txt).
# - Project runners are tests/p5_*_runner.gd of the P5 working tree (tests/ unchanged 9b67fd8..7d7278b;
#   tracked diff 0 vs 7d7278b; each run records the script sha256).
# Appends one line per run to RUN-LOG.txt: case/label, local start-end, exit, result line.
P5="/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-p5"
EV="$P5/docs/verification/evidence"
HERE="$EV/r2v2/run-20261013T1938Z"
L="$HERE/drivers/r2v2.sh"; DR="$EV/e1/run-20261012T1543Z/drivers"; RB="$EV/r2b/run-20261013T1535Z/drivers"; T="$P5/tests"
one() {
	local c="$1" l="$2"; shift 2
	local s; s=$(date +%H:%M:%S)
	bash "$L" "$@" > /dev/null 2>&1; local code=$?
	local r; r=$(grep -hE 'E1RESULT|_RESULT|_TEST_RESULT|WATCHDOG_KILL' "$HERE/$c/$l/stdout.log" 2>/dev/null | tail -1)
	printf '%-44s %s-%s exit=%s %s\n' "$c/$l" "$s" "$(date +%H:%M:%S)" "$code" "$r" | tee -a "$HERE/RUN-LOG.txt"
}
one R2V2-A6A7 t2_a6a7_v2_run1 t2 R2V2-A6A7 t2_a6a7_v2_run1 windowed "$HERE/drivers/r2v2_a6a7.gd"
one E1-00 launch-new-1280 bin E1-00 launch-new-1280 20 --resolution 1280x720
one E1-01 p5_layout_runner t2 E1-01 p5_layout_runner windowed "$T/p5_layout_runner.gd"
one E1-02 t2_dynamic_run1 t2 E1-02 t2_dynamic_run1 windowed "$DR/e1_02_v3.gd"
one E1-05 t2_font_strings_run1 t2 E1-05 t2_font_strings_run1 windowed "$DR/e1_05_v2.gd" "--strings=$HERE/drivers/static_strings_7d7278b.json"
one E1-06 t2_contrast_r2b t2 E1-06 t2_contrast_r2b windowed "$RB/e1_06_r2b.gd"
one E1-08 t2_save_import_v3 t2 E1-08 t2_save_import_v3 windowed "$RB/e1_08_v3.gd"
one E1-CMP t2_compact_r2b t2 E1-CMP t2_compact_r2b windowed "$RB/e1_cmp_r2b.gd"
one E1-CMP t2_compact_diag_run1 t2 E1-CMP t2_compact_diag_run1 windowed "$DR/e1_cmpd_v2.gd"
one E1-CMP t2_longpath_run1 t2 E1-CMP t2_longpath_run1 windowed "$DR/e1_cmpp_v3.gd"
one R2B-A6A7 t2_a6a7_run1 t2 R2B-A6A7 t2_a6a7_run1 windowed "$RB/r2b_a6a7.gd"
one E1-10 p5_ui_runner t2 E1-10 p5_ui_runner headless "$T/p5_ui_runner.gd"
one E1-10 p5_d1_runner t2 E1-10 p5_d1_runner headless "$T/p5_d1_runner.gd"
one E1-10 p5_theme_runner t2 E1-10 p5_theme_runner headless "$T/p5_theme_runner.gd"
