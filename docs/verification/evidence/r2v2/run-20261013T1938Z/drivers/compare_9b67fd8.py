#!/usr/bin/env python3
"""Compare this run (7d7278b package) with the r2pkg run (9b67fd8 package). Read-only on both evidence dirs.

Usage: compare_9b67fd8.py <r2pkg run dir> <r2v2 run dir>

1. Check-name sets (E1CHK PASS/FAIL + name, or runner PASS/FAIL + name) per driver/runner, same pairs as
   r2pkg's compare_r2b_check_names.sh, plus R2V2-A6A7 against r2pkg's R2B-A6A7 (names only in R2V2 are the
   new fix-1/2 checks; names only in R2B would be lost checks).
2. Result values unchanged (fix 1/2 are display only): for every A6/A7 case, the card's lines computed from
   the report (`*_lines_from_report`: processed seconds + cap, coin change, research change, risk line) and
   the R-01 233 s case (`*_r01_life_end_stops_output_not_simulation`) must have identical detail text in
   r2pkg R2B-A6A7, r2v2 R2B-A6A7 and r2v2 R2V2-A6A7.
"""
import os, re, sys

old, new = sys.argv[1:3]


def log(root, rel):
    p = os.path.join(root, rel, 'stdout.log')
    return open(p, encoding='utf-8').read().splitlines() if os.path.exists(p) else None


def names(lines, kind):
    if kind == 'e1':
        return sorted(' '.join(l.split()[1:3]) for l in lines if l.startswith('E1CHK '))
    return sorted(' '.join(l.split()[:2]) for l in lines if re.match(r'^(PASS|FAIL) ', l))


def details(lines, pat):
    out = {}
    for l in lines:
        m = re.match(r'^E1CHK (PASS|FAIL) (\S+) (.*)$', l)
        if m and re.search(pat, m.group(2)):
            out[m.group(2)] = (m.group(1), m.group(3))
    return out


print('# 1. check-name sets: r2v2 (7d7278b) vs r2pkg (9b67fd8)')
pairs = [('e1', 'E1-02/t2_dynamic_run1', 'E1-02/t2_dynamic_run1'),
         ('e1', 'E1-05/t2_font_strings_run1', 'E1-05/t2_font_strings_run1'),
         ('e1', 'E1-06/t2_contrast_r2b', 'E1-06/t2_contrast_r2b'),
         ('e1', 'E1-08/t2_save_import_v3', 'E1-08/t2_save_import_v3'),
         ('e1', 'E1-CMP/t2_compact_r2b', 'E1-CMP/t2_compact_r2b'),
         ('e1', 'E1-CMP/t2_compact_diag_run1', 'E1-CMP/t2_compact_diag_run1'),
         ('e1', 'E1-CMP/t2_longpath_run1', 'E1-CMP/t2_longpath_run1'),
         ('e1', 'R2B-A6A7/t2_a6a7_run1', 'R2B-A6A7/t2_a6a7_run1'),
         ('e1', 'R2V2-A6A7/t2_a6a7_v2_run1', 'R2B-A6A7/t2_a6a7_run1'),
         ('pf', 'E1-10/p5_d1_runner', 'E1-10/p5_d1_runner'),
         ('pf', 'E1-10/p5_ui_runner', 'E1-10/p5_ui_runner'),
         ('pf', 'E1-10/p5_theme_runner', 'E1-10/p5_theme_runner')]
for kind, n, o in pairs:
    a, b = log(new, n), log(old, o)
    if a is None or b is None:
        print(f'MISSING {n} / {o}')
        continue
    na, nb = names(a, kind), names(b, kind)
    if na == nb:
        print(f'same  {n} ({len(na)} checks) = r2pkg {o}')
    else:
        only_new, only_old = sorted(set(na) - set(nb)), sorted(set(nb) - set(na))
        print(f'DIFF  {n} ({len(na)}) vs r2pkg {o} ({len(nb)}): only in r2v2 {len(only_new)}, only in r2pkg {len(only_old)}')
        fails = [x for x in na if x.startswith('FAIL')]
        print(f'      FAIL entries in r2v2: {len(fails)}; only-in-r2pkg: {only_old[:10]}')
        # Group the r2v2-only names by their check suffix (the part after the scale + case id).
        sfx = re.compile(r'_(busy_[a-z0-9_]+|card_only_after_commit|settled_commit_failed_no_card|notice_empty_while_settling|'
                         r'no_stale_notice_when_card_appears|save_failure_kept_no_stale_notice|after_close_no_stale_notice)$')
        groups = {}
        for x in only_new:
            m = sfx.search(x)
            groups.setdefault(m.group(1) if m else 'other: ' + x, []).append(x)
        for g in sorted(groups):
            print(f'      r2v2-only {g}: {len(groups[g])}')

print()
print('# 2. result values: card lines from the report, and R-01 233 s, in three runs')
pat = r'(_lines_from_report|_r01_life_end_stops_output_not_simulation)$'
A = details(log(old, 'R2B-A6A7/t2_a6a7_run1'), pat)
B = details(log(new, 'R2B-A6A7/t2_a6a7_run1'), pat)
C = details(log(new, 'R2V2-A6A7/t2_a6a7_v2_run1'), pat)
print(f'checks: r2pkg R2B {len(A)}, r2v2 R2B {len(B)}, r2v2 R2V2 {len(C)}; same names: {sorted(A) == sorted(B) == sorted(C)}')
bad = 0
for k in sorted(A):
    if not (k in B and k in C and A[k] == B[k] == C[k]):
        bad += 1
        print(f'DIFF {k}\n  r2pkg R2B : {A[k]}\n  r2v2 R2B  : {B.get(k)}\n  r2v2 R2V2 : {C.get(k)}')
print(f'identical status + detail text in all three: {len(A) - bad} / {len(A)}')
for k in sorted(A):
    if k.endswith('_lines_from_report'):
        m = re.search(r'"lines": (\{[^}]*\})', A[k][1])
        print(f'  {k}: {m.group(1) if m else A[k][1][:160]}')
    else:
        print(f'  {k}: {A[k][1][:200]}')
