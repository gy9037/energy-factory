#!/bin/bash
# usage: defstat.sh <tag>  -> writes /tmp/ft03/def-<tag>.txt (sorted stat of EnergyFactoryP4), cmp with /tmp/uib/def-before2.txt
# also reports whether EnergyFactoryFormalF1 default dir exists (metadata only).
set -u
D="/Users/guoyong/Library/Application Support/EnergyFactoryP4"
F="/Users/guoyong/Library/Application Support/EnergyFactoryFormalF1"
OUT="/tmp/ft03/def-$1.txt"
find "$D" -exec stat -f "%N|%z|%m" {} \; | sort > "$OUT"
if cmp -s "$OUT" /tmp/uib/def-before2.txt; then echo "P4 SAME lines=$(wc -l < "$OUT") sha=$(shasum -a 256 "$OUT" | cut -c1-16)"; else echo "P4 DIFFERS"; diff "$OUT" /tmp/uib/def-before2.txt | head -5; fi
if [ -e "$F" ]; then echo "F1 DEFAULT DIR EXISTS"; find "$F" -exec stat -f "%N|%z|%m" {} \; | sort > "/tmp/ft03/deff1-$1.txt"; wc -l < "/tmp/ft03/deff1-$1.txt"; else echo "F1 default dir absent"; fi
