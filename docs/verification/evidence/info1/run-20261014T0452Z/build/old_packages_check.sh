#!/bin/bash
# P5 info-layer package, run-20261014T0452Z: read-only check that the earlier P5 packages under builds/macos/
# are unchanged after this run (same kind of check as r2v2 build/old-packages-check.txt).
# - zip sha256 of 7d7278b / 9b67fd8 / f54e9fd against the values recorded when each was built;
# - p5-fixed-7d7278b/ member manifest (path|bytes|sha256, same command as post_export.sh) against
#   evidence/r2v2/run-20261013T1938Z/build/package-manifest.txt;
# - files under p5-fixed-7d7278b/ and p5-fixed-9b67fd8/ modified after this run began (find -newer the
#   evidence dir's pre-export-state.txt).
set -u
EV="/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-p5/docs/verification/evidence"
E="$EV/info1/run-20261014T0452Z/build"
M="/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory/builds/macos"
{
	echo "# Old packages after this run ($(date -u +%FT%TZ)); read-only checks"
	for p in "7d7278b 8c29ab44e8ed522e3b3fca4ba836f21810d3492adb56ac2742e33057854cf732" \
		"9b67fd8 5d50783827a2a6f47e897b5d74a65e5dd337454e32b80e2ce08bbd6c777886b5" \
		"f54e9fd 2ec4d1afb7433b393729910d967b93eba837a6cde1d59145f604b3b0fa4c1db5"; do
		set -- $p; got=$(shasum -a 256 "$M/EnergyFactoryP5-$1.zip" | cut -c1-64)
		echo "$got  EnergyFactoryP5-$1.zip  expected $2  $([ "$got" = "$2" ] && echo same || echo DIFFERENT)"
	done
	(cd "$M/p5-fixed-7d7278b" && find . -type f | LC_ALL=C sort | while IFS= read -r f; do echo "$f|$(stat -f %z "$f")|$(shasum -a 256 "$f" | cut -c1-64)"; done) > /tmp/info1-run-20261014T0452Z/manifest-7d7278b-now.txt
	cmp -s /tmp/info1-run-20261014T0452Z/manifest-7d7278b-now.txt "$EV/r2v2/run-20261013T1938Z/build/package-manifest.txt" \
		&& echo "p5-fixed-7d7278b/ member manifest identical to r2v2 build/package-manifest.txt ($(wc -l < /tmp/info1-run-20261014T0452Z/manifest-7d7278b-now.txt | tr -d ' ') files)" \
		|| echo "p5-fixed-7d7278b/ member manifest DIFFERS from r2v2 build/package-manifest.txt"
	echo "## files under p5-fixed-7d7278b/ or p5-fixed-9b67fd8/ newer than pre-export-state.txt:"
	find "$M/p5-fixed-7d7278b" "$M/p5-fixed-9b67fd8" -newer "$EV/info1/run-20261014T0452Z/pre-export-state.txt"
	echo "(no lines above = none)"
} > "$E/old-packages-check.txt"
cat "$E/old-packages-check.txt"
