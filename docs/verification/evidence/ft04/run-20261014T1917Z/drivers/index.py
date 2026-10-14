"""Write INDEX-SHA256SUMS.txt (shasum -a 256 format, sorted by byte order) for every regular file under a dir.
Refuses if any link is found. usage: python3 -B index.py <dir>"""
import hashlib
import os
import sys

top = sys.argv[1]
out = os.path.join(top, 'INDEX-SHA256SUMS.txt')
rows = []
for dp, dns, fns in os.walk(top):
    for n in dns + fns:
        if os.path.islink(os.path.join(dp, n)):
            raise SystemExit('link found: ' + os.path.join(dp, n))
    for n in fns:
        p = os.path.join(dp, n)
        rel = './' + os.path.relpath(p, top)
        if rel == './INDEX-SHA256SUMS.txt':
            continue
        with open(p, 'rb') as f:
            rows.append((rel.encode('utf-8'), hashlib.sha256(f.read()).hexdigest()))
rows.sort()
with open(out, 'w', encoding='utf-8') as f:
    for rel, h in rows:
        f.write('%s  %s\n' % (h, rel.decode('utf-8')))
print('files indexed: %d' % len(rows))
