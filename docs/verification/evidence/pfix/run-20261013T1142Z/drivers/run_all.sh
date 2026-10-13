#!/bin/bash
# P5 playtest-fix package (f54e9fd), run-20261013T1142Z: the E1 fix-recheck run set of run-20261012T1543Z,
# in the same order, through pfix.sh against the new package. The E1 drivers are used unchanged from
# evidence/e1/run-20261012T1543Z/drivers/ (committed; each run records the script sha256). Only the E1-05
# string table is regenerated for f54e9fd (drivers/static_strings_f54e9fd.json, same generator).
# The project runners are tests/p5_*_runner.gd of the f54e9fd working tree.
# Appends one line per run to RUN-LOG.txt: case/label, local start-end, exit, result line.
P5="/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-p5"
EV="$P5/docs/verification/evidence/pfix/run-20261013T1142Z"
L="$EV/drivers/pfix.sh"; DR="$P5/docs/verification/evidence/e1/run-20261012T1543Z/drivers"; T="$P5/tests"
one() {
	local c="$1" l="$2"; shift 2
	local s; s=$(date +%H:%M:%S)
	bash "$L" "$@" > /dev/null 2>&1; local code=$?
	local r; r=$(grep -hE 'E1RESULT|_RESULT|_TEST_RESULT' "$EV/$c/$l/stdout.log" 2>/dev/null | tail -1)
	printf '%-44s %s-%s exit=%s %s\n' "$c/$l" "$s" "$(date +%H:%M:%S)" "$code" "$r" | tee -a "$EV/RUN-LOG.txt"
}
one E1-00 launch-new-1280 bin E1-00 launch-new-1280 20 --resolution 1280x720
one E1-01 p5_layout_runner t2 E1-01 p5_layout_runner windowed "$T/p5_layout_runner.gd"
one E1-02 t2_dynamic_run1 t2 E1-02 t2_dynamic_run1 windowed "$DR/e1_02_v3.gd"
one E1-05 t2_font_strings_run1 t2 E1-05 t2_font_strings_run1 windowed "$DR/e1_05_v2.gd" "--strings=$EV/drivers/static_strings_f54e9fd.json"
one E1-06 t2_contrast_run1 t2 E1-06 t2_contrast_run1 windowed "$DR/e1_06_v2.gd"
one E1-08 t2_save_import_run1 t2 E1-08 t2_save_import_run1 windowed "$DR/e1_08_v2.gd"
one E1-CMP t2_compact_run1 t2 E1-CMP t2_compact_run1 windowed "$DR/e1_cmp_v2.gd"
one E1-CMP t2_compact_diag_run1 t2 E1-CMP t2_compact_diag_run1 windowed "$DR/e1_cmpd_v2.gd"
one E1-CMP t2_longpath_run1 t2 E1-CMP t2_longpath_run1 windowed "$DR/e1_cmpp_v3.gd"
one E1-10 p5_ui_runner t2 E1-10 p5_ui_runner headless "$T/p5_ui_runner.gd"
one E1-10 p5_d1_runner t2 E1-10 p5_d1_runner headless "$T/p5_d1_runner.gd"
one E1-10 p5_theme_runner t2 E1-10 p5_theme_runner headless "$T/p5_theme_runner.gd"
