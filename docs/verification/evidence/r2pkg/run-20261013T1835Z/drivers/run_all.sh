#!/bin/bash
# P5 unified round-2 package (9b67fd8), run-20261013T1835Z: the pfix run set (run-20261013T1142Z) in the
# same order, through r2pkg.sh against EnergyFactoryP5-9b67fd8, plus the A6/A7 checks of r2b.
# - Locked E1 drivers run in place from evidence/e1/run-20261012T1543Z/drivers/, unchanged.
# - Where A6/A7 changed what a locked driver expects (E1-06, E1-08, E1-CMP), the r2b copy
#   (evidence/r2b/run-20261013T1535Z/drivers/, committed in 9b67fd8) is the check of record; the locked
#   version is also run, labelled *_v2_locked, as a comparison that is expected to fail
#   (r2b on 64b8219: E1-06 4 fails, E1-08 3, E1-CMP 13).
# - R2B-A6A7 is the r2b A6/A7 matrix driver (100/125/150%).
# - The E1-05 string table is regenerated for 9b67fd8 with the locked generator
#   (drivers/static_strings_9b67fd8.json).
# - Project runners are tests/p5_*_runner.gd of the P5 working tree (tracked diff 0 vs 9b67fd8; sha256
#   equal to the 9b67fd8 git archive copies; each run records the script sha256).
# Appends one line per run to RUN-LOG.txt: case/label, local start-end, exit, result line.
P5="/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-p5"
EV="$P5/docs/verification/evidence"
HERE="$EV/r2pkg/run-20261013T1835Z"
L="$HERE/drivers/r2pkg.sh"; DR="$EV/e1/run-20261012T1543Z/drivers"; RB="$EV/r2b/run-20261013T1535Z/drivers"; T="$P5/tests"
one() {
	local c="$1" l="$2"; shift 2
	local s; s=$(date +%H:%M:%S)
	bash "$L" "$@" > /dev/null 2>&1; local code=$?
	local r; r=$(grep -hE 'E1RESULT|_RESULT|_TEST_RESULT|WATCHDOG_KILL' "$HERE/$c/$l/stdout.log" 2>/dev/null | tail -1)
	printf '%-44s %s-%s exit=%s %s\n' "$c/$l" "$s" "$(date +%H:%M:%S)" "$code" "$r" | tee -a "$HERE/RUN-LOG.txt"
}
one E1-00 launch-new-1280 bin E1-00 launch-new-1280 20 --resolution 1280x720
one E1-01 p5_layout_runner t2 E1-01 p5_layout_runner windowed "$T/p5_layout_runner.gd"
one E1-02 t2_dynamic_run1 t2 E1-02 t2_dynamic_run1 windowed "$DR/e1_02_v3.gd"
one E1-05 t2_font_strings_run1 t2 E1-05 t2_font_strings_run1 windowed "$DR/e1_05_v2.gd" "--strings=$HERE/drivers/static_strings_9b67fd8.json"
one E1-06 t2_contrast_r2b t2 E1-06 t2_contrast_r2b windowed "$RB/e1_06_r2b.gd"
one E1-06 t2_contrast_v2_locked t2 E1-06 t2_contrast_v2_locked windowed "$DR/e1_06_v2.gd"
one E1-08 t2_save_import_v3 t2 E1-08 t2_save_import_v3 windowed "$RB/e1_08_v3.gd"
one E1-08 t2_save_import_v2_locked t2 E1-08 t2_save_import_v2_locked windowed "$DR/e1_08_v2.gd"
one E1-CMP t2_compact_r2b t2 E1-CMP t2_compact_r2b windowed "$RB/e1_cmp_r2b.gd"
one E1-CMP t2_compact_v2_locked t2 E1-CMP t2_compact_v2_locked windowed "$DR/e1_cmp_v2.gd"
one E1-CMP t2_compact_diag_run1 t2 E1-CMP t2_compact_diag_run1 windowed "$DR/e1_cmpd_v2.gd"
one E1-CMP t2_longpath_run1 t2 E1-CMP t2_longpath_run1 windowed "$DR/e1_cmpp_v3.gd"
one R2B-A6A7 t2_a6a7_run1 t2 R2B-A6A7 t2_a6a7_run1 windowed "$RB/r2b_a6a7.gd"
one E1-10 p5_ui_runner t2 E1-10 p5_ui_runner headless "$T/p5_ui_runner.gd"
one E1-10 p5_d1_runner t2 E1-10 p5_d1_runner headless "$T/p5_d1_runner.gd"
one E1-10 p5_theme_runner t2 E1-10 p5_theme_runner headless "$T/p5_theme_runner.gd"
