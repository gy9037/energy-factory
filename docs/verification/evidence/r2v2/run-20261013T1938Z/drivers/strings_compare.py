#!/usr/bin/env python3
"""Compare two E1-05 static string tables (output of e1_05_static_strings.py). Read-only.

Usage: strings_compare.py <a.json> <b.json>
Prints: counts, whether the (text, file, english) multisets are equal, which files' line numbers moved,
and the records whose (text, file, english) position in the list differs.
"""
import json, sys

a, b = (json.load(open(p)) for p in sys.argv[1:3])
f = lambda L: [(r['text'], r['src'].split(':')[0], r['english']) for r in L]
print(f'# A {sys.argv[1]}\n# B {sys.argv[2]}')
print('records', len(a), len(b), '; english', sum(r['english'] for r in a), sum(r['english'] for r in b))
print('byte-identical lists (incl. file:line):', a == b)
print('same multiset of (text, file, english):', sorted(f(a)) == sorted(f(b)))
print('files whose line numbers differ:', sorted({x['src'].split(':')[0] for x, y in zip(a, b) if x['src'] != y['src']}))
print('positions where (text, file, english) differ (list order = file, line):')
for i, (x, y) in enumerate(zip(a, b)):
    if f([x]) != f([y]):
        print(f'  {i}: A {x["text"]!r} {x["src"]} | B {y["text"]!r} {y["src"]}')
