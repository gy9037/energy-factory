cd "/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1" || exit 1
UTC=$(date -u +%Y%m%dT%H%M%SZ)
E="docs/verification/evidence/ft05/run-$UTC-s1job"
mkdir -p "$E/drivers" || exit 1
cp /tmp/ir04/s1job_run.py "$E/drivers/s1job_run.py" || exit 1
cp /tmp/ir04/c_331.sh "$E/drivers/s1job_seq.sh" || exit 1
echo "RUN $E"
D="$E/drivers/s1job_run.py"
P="/usr/bin/python3 -B"
step() {
  echo "== $* $(date -u +%H:%M:%S)"
  $P "$D" "$@" 2>&1 | tail -c 1500
  R=${PIPESTATUS[0]}
  if [ "$R" -ne 0 ]; then echo "STOP at $* (exit $R)"; exit 1; fi
}
step prepare
step run s1-discard s1job --mode=discard
step run s1-v05 s1job --mode=v05
for FK in dense:3 solar:3 a:3 bmid:3 blate:3 afford:1 dusk:1 d:1 c:1 replica:1; do
  F=${FK%%:*}; K=${FK##*:}
  step run s1-v09-$F s1job --mode=v09 --fixture=$F --ticks=$K --hot
done
step run s1-sess s1sess
step run v09pump-solar v09 --mode=pump --fixture=solar --gap=61
step run v09pump-dense v09 --mode=pump --fixture=dense --gap=61 --frames=30
step run v09pump-c v09 --mode=pump --fixture=c --gap=61 --frames=9000 --cap=400
step run reg-ft05 ft05
step run reg-ft04s ft04s
step run reg-ft07s ft07s
step run reg-ft07ui ft07ui
step run reg-ft03ui ft03ui
step run reg-ft03m ft03m
step run reg-m1 m1
step run reg-m1fb m1fb
step run reg-b04 b04
step run v03-load v03 --v03-mode=load
step run v03-reopen v03 --v03-mode=reopen "--prev=$PWD/$E/v03-load/result.json"
step run v03-reject v03 --v03-mode=reject
step run v03-demo v03 --v03-mode=demo
step final
echo "ALLDONE $E"
