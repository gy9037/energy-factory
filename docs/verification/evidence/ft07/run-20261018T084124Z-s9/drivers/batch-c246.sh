W="/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1"
cd "$W" || exit 1
R="docs/verification/evidence/ft07/run-20261018T084124Z-s9"
D="$R/drivers/s9_run.py"
H="$R/drivers/worktree_scan.py"
{ echo "# load readings written by the batch script /tmp/ir04/c_245.sh (copied as drivers/batch-c245.sh), not by the driver. Threshold fixed before waiting: 1-min and 5-min load both < 20, read every 30 s, no reading cap. Lines: UTC time, next label, vm.loadavg."
  grep -E ' load \{' /tmp/ir04/c_245.out; } > "$R/load-wait.log"
cp /tmp/ir04/c_245.sh "$R/drivers/batch-c245.sh"
cp /tmp/ir04/c_246.sh "$R/drivers/batch-c246.sh"
waitload() {
  while true; do
    L=$(sysctl -n vm.loadavg)
    echo "$(date -u +%H:%M:%S) $1 load $L" | tee -a "$R/load-wait.log"
    A=$(echo "$L" | awk '{print ($2<20 && $3<20) ? "ok" : "wait"}')
    [ "$A" = "ok" ] && break
    sleep 30
  done
}
step() {
  lab=$1; shift
  /usr/bin/python3 -B "$@" > /tmp/ir04/c_246_$lab.log 2>&1
  rc=$?
  tail -c 900 /tmp/ir04/c_246_$lab.log; echo; echo "$lab rc=$rc"
  [ $rc -eq 0 ] || exit 1
}
step mark "$H" mark export
step export "$D" export
step scan "$H" diff export
step manifest "$D" manifest
step startup "$D" pack pack-startup startup
waitload pack-perf
step packperf "$D" pack pack-perf perf --k=5
step f03 "$D" f03
step f02 "$D" f02
step final "$D" final
echo ALL_DONE
