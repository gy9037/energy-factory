#!/usr/bin/env python3
"""E1-05 v2 static string list (input for e1_05_v2.gd --strings=).

Usage: e1_05_static_strings.py <P5 project dir> <out.json>

Rule (stated here because the f4e899a list's generator was not kept):
- every src/*.gd file, comments stripped (a '#' outside a string literal ends the line);
- every double-quoted literal that contains a non-ASCII character (UI text, Chinese messages);
- plus, in src/p3_store.gd and src/p3_session.gd only, every literal containing a space, '.' or '/'
  (the store's own messages and file names, the F3 source; those files are unchanged);
- "english" = no CJK character and a run of 3+ Latin letters.
Escapes \\n \\t \\" \\\\ are decoded. One record per (text, file:line); order = file, line.
"""
import json, os, re, sys

p5, out = sys.argv[1], sys.argv[2]
cjk = re.compile(r'[\u2e80-\uffff]')
latin3 = re.compile(r'[A-Za-z]{3,}')


def literals(line):
    i, n, res = 0, len(line), []
    while i < n:
        c = line[i]
        if c == '#':
            break
        if c in '"\'':
            q, j, buf = c, i + 1, []
            while j < n and line[j] != q:
                if line[j] == '\\' and j + 1 < n:
                    buf.append({'n': '\n', 't': '\t', '"': '"', "'": "'", '\\': '\\'}.get(line[j + 1], '\\' + line[j + 1]))
                    j += 2
                    continue
                buf.append(line[j])
                j += 1
            if q == '"':
                res.append(''.join(buf))
            i = j + 1
            continue
        i += 1
    return res


recs = []
src = os.path.join(p5, 'src')
for name in sorted(os.listdir(src)):
    if not name.endswith('.gd'):
        continue
    store = name in ('p3_store.gd', 'p3_session.gd')
    with open(os.path.join(src, name), encoding='utf-8') as f:
        for ln, line in enumerate(f, 1):
            for t in literals(line):
                if t == '':
                    continue
                keep = any(ord(ch) > 127 for ch in t) or (store and any(ch in t for ch in ' ./'))
                if keep:
                    recs.append({'text': t, 'src': 'src/%s:%d' % (name, ln),
                                 'english': bool(latin3.search(t)) and not cjk.search(t)})
with open(out, 'w', encoding='utf-8') as f:
    json.dump(recs, f, ensure_ascii=False, indent=0)
print(json.dumps({'strings': len(recs), 'english': sum(r['english'] for r in recs), 'out': out}))
