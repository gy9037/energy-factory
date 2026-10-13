#!/bin/bash
# Compare E1CHK / PASS / FAIL check-name sets between r2pkg runs and the r2b runs on 64b8219.
E="/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-p5/docs/verification/evidence"
N="$E/r2pkg/run-20261013T1835Z"; O="$E/r2b/run-20261013T1535Z/runs"
ls "$O"
e1() { grep -h "^E1CHK" "$1" | awk '{print $2, $3}' | sort; }
pf() { grep -hE "^(PASS|FAIL) " "$1" | awk '{print $1, $2}' | sort; }
while read -r kind n o; do
	[ -f "$O/$o/stdout.log" ] || { echo "MISSING r2b $o"; continue; }
	if [ "$kind" = e1 ]; then a=$(e1 "$N/$n/stdout.log"); b=$(e1 "$O/$o/stdout.log"); else a=$(pf "$N/$n/stdout.log"); b=$(pf "$O/$o/stdout.log"); fi
	if [ "$a" = "$b" ]; then echo "same  $n ($(echo "$a" | wc -l | tr -d ' ') checks) = r2b $o"; else echo "DIFF  $n vs r2b $o"; diff <(echo "$b") <(echo "$a") | head -6; fi
done <<'L'
e1 E1-02/t2_dynamic_run1 E1-02
e1 E1-05/t2_font_strings_run1 E1-05
e1 E1-06/t2_contrast_r2b E1-06-r2b
e1 E1-06/t2_contrast_v2_locked E1-06-v2-locked
e1 E1-08/t2_save_import_v3 E1-08-v3
e1 E1-08/t2_save_import_v2_locked E1-08-v2-locked
e1 E1-CMP/t2_compact_r2b E1-CMP-r2b
e1 E1-CMP/t2_compact_v2_locked E1-CMP-v2-locked
e1 E1-CMP/t2_compact_diag_run1 E1-CMPD
e1 E1-CMP/t2_longpath_run1 E1-CMPP
e1 R2B-A6A7/t2_a6a7_run1 R2B-A6A7
pf E1-10/p5_d1_runner d1
pf E1-10/p5_ui_runner ui
pf E1-10/p5_theme_runner theme
L
