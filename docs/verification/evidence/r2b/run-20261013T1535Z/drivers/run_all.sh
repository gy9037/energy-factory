#!/bin/bash
# Round-2 batch 2 (A6/A7) run set, in this order, through run3.sh against the archive of 64b8219.
# - Locked E1 drivers are run in place from evidence/e1/run-20261012T1543Z/drivers/, unchanged.
#   Where A6/A7 changed what they expect (E1-06, E1-08, E1-CMP), the locked version is run once for comparison.
#   The r2b copy next to this script is the one that checks the new behaviour.
# - The E1-05 string table is regenerated for 64b8219 with the locked generator (static_strings_64b8219.json).
# - Project runners are tests/p5_*_runner.gd of the archive (res://).
# Each run appends one line to ../RUN-LOG.txt: label, local start-end, run3.sh result line.
EV="/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-p5/docs/verification/evidence"
HERE="$EV/r2b/run-20261013T1535Z"; DR="$EV/e1/run-20261012T1543Z/drivers"; R3="$HERE/drivers/run3.sh"
one() {
	local l="$2"; local s; s=$(date +%H:%M:%S)
	local r; r=$(bash "$R3" "$@" 2>&1 | tail -1)
	printf '%-12s %s-%s %s\n' "$l" "$s" "$(date +%H:%M:%S)" "$r" | tee -a "$HERE/RUN-LOG.txt"
}
one import import
one headless d1 res://tests/p5_d1_runner.gd
one headless ui res://tests/p5_ui_runner.gd
one headless theme res://tests/p5_theme_runner.gd
one windowed E1-01-layout res://tests/p5_layout_runner.gd
one windowed E1-02 "$DR/e1_02_v3.gd"
one windowed E1-05 "$DR/e1_05_v2.gd" "--strings=$HERE/drivers/static_strings_64b8219.json"
one windowed E1-06-v2-locked "$DR/e1_06_v2.gd"
one windowed E1-06-r2b "$HERE/drivers/e1_06_r2b.gd"
one windowed E1-08-v2-locked "$DR/e1_08_v2.gd"
one windowed E1-08-v3 "$HERE/drivers/e1_08_v3.gd"
one windowed E1-CMP-v2-locked "$DR/e1_cmp_v2.gd"
one windowed E1-CMP-r2b "$HERE/drivers/e1_cmp_r2b.gd"
one windowed E1-CMPD "$DR/e1_cmpd_v2.gd"
one windowed E1-CMPP "$DR/e1_cmpp_v3.gd"
one windowed R2B-A6A7 "$HERE/drivers/r2b_a6a7.gd"
