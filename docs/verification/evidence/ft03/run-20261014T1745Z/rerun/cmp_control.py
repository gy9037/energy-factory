"""Compare the control run (old bda18fe pck, our driver copy) with the reviewer's own package run.
Paths and the millisecond stamps in quarantine names are normalised; everything else must match."""
import json
import re
import sys

ROOT, REV = sys.argv[1], '/private/tmp/ft03-independent-7yo2o7bn'


def norm(path, prefix):
    t = open(path, encoding='utf-8').read().replace(prefix, '<ROOT>')
    t = re.sub(r'\.q-\d+-', '.q-<ms>-', t)
    return json.loads(t)


pairs = [
    (ROOT + '/control/package-probe-results.json', ROOT + '/control', REV + '/package-probe-results.json', REV),
    (ROOT + '/control/boundary-package/result.json', ROOT + '/control', REV + '/boundary-package/result.json', REV),
]
bad = 0
for a, pa, b, pb in pairs:
    same = norm(a, pa) == norm(b, pb)
    bad += not same
    print('SAME' if same else 'DIFFERS', a, '<->', b)
raise SystemExit(1 if bad else 0)
