#!/bin/bash
# Source tests at HEAD (a2447fb) + revert checks of the two fixed files against c99a096.
# Output: /tmp/ft04/rv/final/ (head.txt, import/model/ui/gates/ft04 logs+json, revert-*, rc.txt).
WT="/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1"
G="$WT/.tools/godot-macos/Godot.app/Contents/MacOS/Godot"
O=/tmp/ft04/rv/final
rm -rf $O; mkdir -p $O/scratch-model $O/scratch-ui
cd "$WT"
bash /tmp/ft03/defstat.sh rv-final-before > $O/defstat-before.txt
{
  echo "start $(date '+%Y-%m-%d %H:%M:%S %z')"
  echo "HEAD $(git rev-parse HEAD)"
  echo "git status --short -- src content tests project.godot export_presets.cfg formal_main.tscn (excluding *.uid):"
  git status --short -- src content tests project.godot export_presets.cfg formal_main.tscn | grep -v '\.uid$'
  echo "(end of status)"
  shasum -a 256 src/formal/model/tick.gd src/formal/model/world.gd src/formal/model/dec.gd tests/formal/ft03_model_runner.gd tests/formal/ft04_model_runner.gd "$G"
} > $O/head.txt
HOME=/tmp/godot-home "$G" --headless --path "$WT" --import > $O/import.log 2>&1
echo "import rc=$?" >> $O/rc.txt
HOME=/tmp/godot-home "$G" --headless --path "$WT" --script tests/formal/ft03_model_runner.gd ++ --scratch=$O/scratch-model --out=$O/model.json > $O/model.log 2>&1
echo "ft03 model rc=$?" >> $O/rc.txt
HOME=/tmp/godot-home "$G" --headless --path "$WT" --script tests/formal/ft03_ui_runner.gd ++ --scratch=$O/scratch-ui --out=$O/ui.json > $O/ui.log 2>&1
echo "ft03 ui rc=$?" >> $O/rc.txt
python3 -B tests/formal/ft03_gates.py > $O/gates.log 2>&1
echo "gates rc=$?" >> $O/rc.txt
HOME=/tmp/godot-home "$G" --headless --path "$WT" --script tests/formal/ft04_model_runner.gd ++ --out=$O/ft04.json > $O/ft04.log 2>&1
echo "ft04 model rc=$?" >> $O/rc.txt
# revert checks: current runners against the pre-fix (c99a096) file; the script restores and hash-checks
bash /tmp/ft04/rv/revert_check.sh src/formal/model/tick.gd c99a096 ft04 tick-c99a096 > $O/revert-tick-c99a096.txt 2>&1
bash /tmp/ft04/rv/revert_check.sh src/formal/model/world.gd c99a096 ft03 world-c99a096 > $O/revert-world-c99a096.txt 2>&1
{
  echo "after revert checks:"
  git status --short -- src content tests project.godot export_presets.cfg formal_main.tscn | grep -v '\.uid$'
  echo "(end of status)"
  shasum -a 256 src/formal/model/tick.gd src/formal/model/world.gd
  echo "end $(date '+%Y-%m-%d %H:%M:%S %z')"
} >> $O/head.txt
bash /tmp/ft03/defstat.sh rv-final-after > $O/defstat-after.txt
cat $O/rc.txt
grep -h -E "FT03_MODEL|FT03_UI|FT04_MODEL|FT03_GATES" $O/*.log
cat $O/revert-*.txt
cat $O/head.txt $O/defstat-before.txt $O/defstat-after.txt
