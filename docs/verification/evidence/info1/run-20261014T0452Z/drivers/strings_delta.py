#!/usr/bin/env python3
"""Multiset delta of two E1-05 static string tables (output of e1_05_static_strings.py). Read-only.

Usage: strings_delta.py <a.json> <b.json>
strings_compare.py (r2v2 copy) compares by list position, which is only readable when both lists have the same
records. This prints, per file, the (text, english) records only in A (removed) and only in B (added), counted
as multisets (line numbers ignored), plus whether any added record is English (no CJK, 3+ Latin letters).
"""
import collections, json, sys

a, b = (json.load(open(p)) for p in sys.argv[1:3])
key = lambda r: (r['src'].split(':')[0], r['text'], r['english'])
ca, cb = collections.Counter(map(key, a)), collections.Counter(map(key, b))
removed, added = ca - cb, cb - ca
print(f'# A {sys.argv[1]}\n# B {sys.argv[2]}')
print('records', len(a), len(b), '; removed', sum(removed.values()), '; added', sum(added.values()),
      '; english added', sum(n for k, n in added.items() if k[2]))
for name, c in (('removed (only in A)', removed), ('added (only in B)', added)):
    print(f'## {name}')
    for (f, t, en), n in sorted(c.items()):
        print(f'  {f}  x{n}  {"EN " if en else ""}{t!r}')
