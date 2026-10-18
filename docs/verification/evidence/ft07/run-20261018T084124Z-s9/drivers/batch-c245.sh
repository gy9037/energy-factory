W="/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1"
cd "$W" || exit 1
D="docs/verification/evidence/ft07/run-20261018T084124Z-s9/drivers/s9_run.py"
waitload() {
  while true; do
    L=$(sysctl -n vm.loadavg)
    echo "$(date -u +%H:%M:%S) $1 load $L"
    A=$(echo "$L" | awk '{print ($2<20 && $3<20) ? "ok" : "wait"}')
    [ "$A" = "ok" ] && break
    sleep 30
  done
}
step() {
  lab=$1; shift
  waitload "$lab"
  /usr/bin/python3 -B "$D" "$@" > /tmp/ir04/c_245_$lab.log 2>&1
  rc=$?
  tail -c 700 /tmp/ir04/c_245_$lab.log; echo; echo "$lab rc=$rc"
  [ $rc -eq 0 ] || exit 1
}
step perfh run perf-headless perf --k=7
step perfr run perf-render perf --k=7 --render
step ft04m run reg-ft04m ft04m
echo ALL_DONE
