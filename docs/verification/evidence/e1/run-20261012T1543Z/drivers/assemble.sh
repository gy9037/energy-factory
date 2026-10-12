#!/bin/bash
# DEV helper: assemble a driver = header (4 lines) + shared lib (lines 5-103) [+ cmp helpers] + body.
# Usage: assemble.sh <out.gd> <header-line-2> <header-line-3> [with-helpers:0|1] <body>
set -e
cd /tmp/e1fix-dev/drv
OUT="$1"; H2="$2"; H3="$3"; WH="$4"; BODY="$5"
{
  echo "extends SceneTree"
  echo "# $H2"
  echo "# $H3"
  echo ""
  cat lib.part
  if [ "$WH" = 1 ]; then
    echo ""
    echo "# ---- measuring helpers: same text as e1_cmp_v2.gd ----"
    cat cmp_helpers.part
  fi
  cat "$BODY"
} > "$OUT"
wc -l "$OUT"
