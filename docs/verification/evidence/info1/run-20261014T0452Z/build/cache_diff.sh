#!/bin/bash
# P5 info-layer package, run-20261014T0452Z: why .godot/global_script_class_cache.cfg and .godot/uid_cache.bin
# differ between the 7d7278b and aa84450 pcks. Copy of evidence/r2v2/run-20261013T1938Z/build/cache_diff.sh
# with the run id and the two packages changed. Read-only on both pcks.
set -u
R=/tmp/info1-run-20261014T0452Z
E="/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-p5/docs/verification/evidence/info1/run-20261014T0452Z/build"
M="/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory/builds/macos"
PCKR="Energy Factory P4.app/Contents/Resources/Energy Factory P4.pck"
C="$R/cache-diff"; [ -e "$C" ] && { echo "exists: $C"; exit 93; }; mkdir -p "$C/A" "$C/B"
G=.godot/global_script_class_cache.cfg; B=.godot/uid_cache.bin
{
	echo "# Why $G and $B differ between the 7d7278b and aa84450 pcks"
	echo "# A = 7d7278b pck (builds/macos/p5-fixed-7d7278b), B = aa84450 pck (builds/macos/p5-fixed-aa84450)."
	echo "# Entries extracted with build/pck_extract.py into $C/<A|B>/; the stored md5 is checked on extract."
	echo "## extract A"; python3 "$E/pck_extract.py" "$M/p5-fixed-7d7278b/$PCKR" "$C/A" "$G" "$B"
	echo "## extract B"; python3 "$E/pck_extract.py" "$M/p5-fixed-aa84450/$PCKR" "$C/B" "$G" "$B"
	for x in A B; do [ -s "$C/$x/$G" ] && [ -s "$C/$x/$B" ] || { echo "extract $x missing"; exit 1; }; done
	echo "## $G: (class, path) pairs, sorted"
	pairs() { paste -d '\t' <(grep '"class"' "$1") <(grep '"path"' "$1") | LC_ALL=C sort; }
	echo "A:"; pairs "$C/A/$G"; echo "B:"; pairs "$C/B/$G"
	echo "sorted pair lists identical: $(cmp -s <(pairs "$C/A/$G") <(pairs "$C/B/$G") && echo yes || echo no)"
	echo "sorted whole lines identical: $(cmp -s <(LC_ALL=C sort "$C/A/$G") <(LC_ALL=C sort "$C/B/$G") && echo yes || echo no)"
	echo "byte-identical: $(cmp -s "$C/A/$G" "$C/B/$G" && echo yes || echo no)"
	echo "## diff A B (raw)"; diff "$C/A/$G" "$C/B/$G"
	echo "## $B (build/uid_cache_compare.py)"; python3 "$E/uid_cache_compare.py" "$C/A/$B" "$C/B/$B"
} > "$E/pck-cache-diff.txt" 2>&1
cat "$E/pck-cache-diff.txt"
