#!/usr/bin/env python3
"""RUN-TABLE.txt for this run dir: one line per <case>/<label> with a run.json, in RUN-LOG order.

Usage: run_table.py <run dir>
Columns: case/label, local start-end (RUN-LOG.txt), exit (run.json), script sha256[:8] (inputs.sha256, '-' for
bin), last result line of stdout.log, [P<E1CHK PASS count>/F<E1CHK FAIL count>]; runner PASS/FAIL lines are
counted as [Rp<n>/Rf<n>].
"""
import json, os, re, sys

root = sys.argv[1]
order = []
for l in open(os.path.join(root, 'RUN-LOG.txt'), encoding='utf-8'):
    m = re.match(r'^(\S+/\S+)\s+(\d\d:\d\d:\d\d-\d\d:\d\d:\d\d)\s', l)
    if m:
        order.append((m.group(1), m.group(2)))
out = []
for cl, t in order:
    d = os.path.join(root, cl)
    rj = json.load(open(os.path.join(d, 'run.json')))
    sha = '-'
    for l in open(os.path.join(d, 'inputs.sha256')):
        if l.startswith('script_sha256 '):
            sha = l.split()[1][:8]
    log = open(os.path.join(d, 'stdout.log'), encoding='utf-8').read().splitlines()
    res = [l for l in log if re.search(r'E1RESULT|_RESULT|WATCHDOG_KILL', l)]
    p = sum(l.startswith('E1CHK PASS') for l in log)
    f = sum(l.startswith('E1CHK FAIL') for l in log)
    rp = sum(bool(re.match(r'^PASS ', l)) for l in log)
    rf = sum(bool(re.match(r'^FAIL ', l)) for l in log)
    cnt = f'[P{p}/F{f}]' + (f' [Rp{rp}/Rf{rf}]' if rp or rf else '')
    out.append(f'{cl:<44} {t} exit={rj["exit"]} {sha:<8} {(res[-1] if res else "-")}  {cnt}  default_unchanged={rj["default_user_dir_unchanged"]}')
open(os.path.join(root, 'RUN-TABLE.txt'), 'w', encoding='utf-8').write('\n'.join(out) + '\n')
print('\n'.join(out))
