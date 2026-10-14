#!/bin/bash
# FT-04 full-review residual fix evidence: F04-FULL-01 (P2) / F04-FULL-02 (P3), fix commit 0726aa2.
# usage: r4run.sh <ROOT>   (ROOT must not exist)
# Reads the worktree only through git (archive / rev-parse / status); never writes into it.
# ROOT/ev = the evidence to archive; ROOT/new, ROOT/old (git-archive snapshots) and ROOT/scratch are
# working copies (not archived).
set -u
ROOT="$1"
WT="/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1"
G="$WT/.tools/godot-macos/Godot.app/Contents/MacOS/Godot"
NEW=0726aa2
OLD=e9aaa27
D=/tmp/ft04/r4
PROBE=/private/tmp/ft04-full-independent-a3pwo0sd/session_probes.gd
mkdir "$ROOT" || exit 2
EV="$ROOT/ev"; SN="$ROOT/new"; SO="$ROOT/old"; SC="$ROOT/scratch"
mkdir -p "$SN" "$SO" "$SC" "$EV/drivers" "$EV/identity" "$EV/defstat" "$EV/probes" "$EV/revert" "$EV/tests" "$EV/mutants"
L="$EV/RUN-STEPS.txt"; R="$EV/RESULTS.txt"
step() { echo "$(date '+%Y-%m-%dT%H:%M:%S%z') $*" | tee -a "$L"; }

# rg <project> <outdir> <tag> <runner> : one runner, rc + summary line appended to RESULTS
rg() {
  local P="$1" O="$2" T="$3" N="$4" A=()
  case "$N" in
    ft04_model) A=() ;;
    *) rm -rf "$SC/$T"; mkdir -p "$SC/$T"; A=("--scratch=$SC/$T") ;;
  esac
  HOME=/tmp/godot-home "$G" --headless --path "$P" --script "tests/formal/$N""_runner.gd" ++ ${A[@]+"${A[@]}"} --out="$O/$T.json" > "$O/$T.log" 2>&1
  local rc=$?
  echo "$T rc=$rc $(grep -E '^FT0[34]_(MODEL|UI|SESSION) ' "$O/$T.log" | tail -1)" | tee -a "$R"
}

# probe <project> <tag> : the reviewer's counterexample probe (data root moved to scratch)
probe() {
  rm -rf "$SC/probe-$2"; mkdir -p "$SC/probe-$2"
  HOME=/tmp/godot-home "$G" --headless --path "$1" --script "$EV/drivers/session_probes_adapted.gd" ++ --scratch="$SC/probe-$2" --out="$EV/probes/$2.json" > "$EV/probes/$2.log" 2>&1
  echo "probe-$2 rc=$?" | tee -a "$R"
}

step "start ROOT=$ROOT NEW=$NEW OLD=$OLD"
cp "$D/r4run.sh" "$D/mutlist.txt" "$D/fmut.py" "$D/adapt_probe.py" "$D/summ.py" /tmp/ft04/smut.py /tmp/ft03/defstat.sh "$EV/drivers/"
cp "$PROBE" "$EV/drivers/session_probes.reviewer-original.gd"
python3 "$D/adapt_probe.py" "$PROBE" "$EV/drivers/session_probes_adapted.gd" | tee -a "$L"
diff -u --label reviewer/session_probes.gd --label adapted/session_probes_adapted.gd "$PROBE" "$EV/drivers/session_probes_adapted.gd" > "$EV/drivers/session_probes.adapt.diff"
shasum -a 256 "$PROBE" "$EV/drivers/session_probes_adapted.gd" | tee -a "$L"

step "identity"
( cd "$WT" && git rev-parse $NEW bd9cd6c $OLD HEAD origin/feature/formal-f1-foundation && git log --format='%H %ad %s' --date=iso -n 3 $NEW ) > "$EV/identity/git.txt" 2>&1
( cd "$WT" && git diff --stat $OLD $NEW && git diff $OLD $NEW -- src ) > "$EV/identity/diff-$OLD-$NEW.txt" 2>&1
( cd "$WT" && git status --short | grep -v '\.uid$' ) > "$EV/identity/wt-status-before.txt" 2>&1
"$G" --version > "$EV/identity/godot-version.txt" 2>&1
( cd "$WT" && shasum -a 256 .tools/godot-macos/Godot.app/Contents/MacOS/Godot ) > "$EV/identity/godot-sha256.txt"
( sw_vers; uname -m; python3 --version ) > "$EV/identity/host.txt" 2>&1

step "snapshots $NEW / $OLD"
( cd "$WT" && git archive $NEW content src tests docs/ft02 export_presets.cfg formal_main.tscn project.godot ) | tar -x -C "$SN"
( cd "$WT" && git archive $OLD content src tests docs/ft02 export_presets.cfg formal_main.tscn project.godot ) | tar -x -C "$SO"
( cd "$SN" && find . -type f | LC_ALL=C sort | xargs shasum -a 256 ) > "$EV/identity/snapshot-new-sha256.txt"
( cd "$SO" && find . -type f | LC_ALL=C sort | xargs shasum -a 256 ) > "$EV/identity/snapshot-old-sha256.txt"
echo "snapshot files: new $(wc -l < "$EV/identity/snapshot-new-sha256.txt") old $(wc -l < "$EV/identity/snapshot-old-sha256.txt")" | tee -a "$L"

step "defstat before"
bash /tmp/ft03/defstat.sh r4-before > "$EV/defstat/stdout-before.txt" 2>&1
sed 's#^/Users/guoyong/Library/Application Support/EnergyFactoryP4#<P4>#' /tmp/ft03/def-r4-before.txt > "$EV/defstat/def-before.txt"
cat "$EV/defstat/stdout-before.txt" | tee -a "$L"

step "import"
HOME=/tmp/godot-home "$G" --headless --path "$SN" --import > "$EV/tests/import-new.log" 2>&1
echo "import-new rc=$? error_lines=$(grep -c -E 'ERROR|SCRIPT ERROR|Parse Error' "$EV/tests/import-new.log")" | tee -a "$R"
HOME=/tmp/godot-home "$G" --headless --path "$SO" --import > "$EV/tests/import-old.log" 2>&1
echo "import-old rc=$? error_lines=$(grep -c -E 'ERROR|SCRIPT ERROR|Parse Error' "$EV/tests/import-old.log")" | tee -a "$R"

step "counterexample probes (reviewer probe, old $OLD then new $NEW)"
probe "$SO" old
probe "$SN" new

step "runners on new $NEW"
rg "$SN" "$EV/tests" ft04_session ft04_session
rg "$SN" "$EV/tests" ft04_model ft04_model
rg "$SN" "$EV/tests" ft03_model ft03_model
rg "$SN" "$EV/tests" ft03_ui ft03_ui
( cd "$SN" && python3 tests/formal/ft03_gates.py ) > "$EV/tests/gates.log" 2>&1
echo "gates rc=$? $(tail -1 "$EV/tests/gates.log")" | tee -a "$R"
( cd "$SN" && shasum -a 256 -c "$EV/identity/snapshot-new-sha256.txt" | grep -v ': OK$' ) > "$EV/identity/snapshot-check-after-runners.txt"
echo "new snapshot changed files after runners: $(wc -l < "$EV/identity/snapshot-check-after-runners.txt")" | tee -a "$L"

step "revert check: old product $OLD with the new runner, and the old runner"
cp "$SO/tests/formal/ft04_session_runner.gd" "$EV/revert/ft04_session_runner.$OLD.gd"
rg "$SO" "$EV/revert" old-product-old-runner ft04_session
cp "$SN/tests/formal/ft04_session_runner.gd" "$SO/tests/formal/ft04_session_runner.gd"
rg "$SO" "$EV/revert" old-product-new-runner ft04_session
cp "$EV/revert/ft04_session_runner.$OLD.gd" "$SO/tests/formal/ft04_session_runner.gd"
rm "$EV/revert/ft04_session_runner.$OLD.gd"

step "mutants on new $NEW"
while read -r tool rel idx runner; do
  [ -z "$tool" ] && continue
  tag="${tool%.py}$idx"
  f="$SN/$rel"
  cp "$f" "$ROOT/bak"
  if python3 "$EV/drivers/$tool" "$f" "$idx" > "$EV/mutants/$tag.apply.txt" 2>&1; then
    diff -u --label "a/$rel" --label "b/$rel" "$ROOT/bak" "$f" > "$EV/mutants/$tag.diff"
    printf '%s %s ' "$tag" "$rel" >> "$R"
    rg "$SN" "$EV/mutants" "$tag" "$runner" > /dev/null
    tail -1 "$R"
  else
    echo "$tag $rel APPLY FAILED: $(tail -1 "$EV/mutants/$tag.apply.txt")" | tee -a "$R"
  fi
  cp "$ROOT/bak" "$f"
done < "$D/mutlist.txt"
( cd "$SN" && shasum -a 256 -c "$EV/identity/snapshot-new-sha256.txt" | grep -v ': OK$' ) > "$EV/identity/snapshot-check-after-mutants.txt"
echo "new snapshot changed files after mutants: $(wc -l < "$EV/identity/snapshot-check-after-mutants.txt")" | tee -a "$L"

step "defstat after"
bash /tmp/ft03/defstat.sh r4-after > "$EV/defstat/stdout-after.txt" 2>&1
sed 's#^/Users/guoyong/Library/Application Support/EnergyFactoryP4#<P4>#' /tmp/ft03/def-r4-after.txt > "$EV/defstat/def-after.txt"
cat "$EV/defstat/stdout-after.txt" | tee -a "$L"
( cd "$WT" && git status --short | grep -v '\.uid$' ) > "$EV/identity/wt-status-after.txt" 2>&1
if cmp -s "$EV/identity/wt-status-before.txt" "$EV/identity/wt-status-after.txt"; then echo "worktree status unchanged" | tee -a "$L"; else echo "WORKTREE STATUS CHANGED" | tee -a "$L"; fi

step "summary + index"
python3 "$D/summ.py" "$EV" | tee -a "$L"
step "done"
