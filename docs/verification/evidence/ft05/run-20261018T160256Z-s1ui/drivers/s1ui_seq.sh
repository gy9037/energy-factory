cd "/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1" || exit 1
test "$(git rev-parse --short=8 HEAD)" = 66f2f401 || { echo "HEAD moved"; exit 1; }
UTC=$(date -u +%Y%m%dT%H%M%SZ)
E="docs/verification/evidence/ft05/run-$UTC-s1ui"
mkdir -p "$E/drivers" || exit 1
cp /tmp/ir04/s1ui_run.py "$E/drivers/s1ui_run.py" || exit 1
cp /tmp/ir04/c_345.sh "$E/drivers/s1ui_seq.sh" || exit 1
echo "RUN $E"
D="$E/drivers/s1ui_run.py"
P="/usr/bin/python3 -B"
step() {
  echo "== $* $(date -u +%H:%M:%S)"
  $P "$D" "$@" 2>&1 | tail -c 1500
  R=${PIPESTATUS[0]}
  if [ "$R" -ne 0 ]; then echo "STOP at $* (exit $R)"; exit 1; fi
}
step prepare
step run s1-ui s1ui
step run s1-sess s1sess
step run reg-ft07ui ft07ui
step run reg-ft07s ft07s
step run reg-ft04s ft04s
step run reg-m1 m1
step run reg-m1fb m1fb
step run reg-ft03ui ft03ui
step run reg-b04 b04
step run reg-ft05 ft05
step run v03-load v03 --v03-mode=load
step run v03-reopen v03 --v03-mode=reopen "--prev=$PWD/$E/v03-load/result.json"
step run v03-reject v03 --v03-mode=reject
step run v03-demo v03 --v03-mode=demo
step final
echo "ALLDONE $E"
