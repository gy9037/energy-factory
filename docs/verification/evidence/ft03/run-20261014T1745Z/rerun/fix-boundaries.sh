#!/bin/bash
# The reviewer's boundaries.gd line 22 calls decoded.get("world",{}).get("t"). The fixed codec now
# rejects t = 2^53+1 and returns world = null (the codec's usual reject shape), so that line hits
# "Nonexistent function 'get' in base 'Nil'", _initialize stops before quit() and Godot idles until
# the launcher timeout. v2 makes only that expression null-safe; nothing else changes.
set -eu
ROOT="$1"
cd "$ROOT"
mv boundaries.gd boundaries-v1.gd
mv boundary-source attempt1-boundary-source
mv boundary-package attempt1-boundary-package
sed 's#decoded.get("world",{}).get("t")#(decoded.get("world") if decoded.get("world") != null else {}).get("t")#' boundaries-v1.gd > boundaries.gd
diff reviewer-orig/boundaries.gd boundaries.gd > diff-boundaries-v2.gd.txt || true
shasum -a 256 boundaries-v1.gd boundaries.gd >> setup-sha256.txt
cat diff-boundaries-v2.gd.txt
