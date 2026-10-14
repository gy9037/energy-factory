"""lstat listing of one or more dirs without following links: rel|file|size|sha256, rel|dir, rel|link|-> target.
usage: python3 -B lslist.py <dir> [<dir> ...]   (prints to stdout; dirs given relative to the cwd are printed as given)"""
import hashlib
import os
import sys

for top in sys.argv[1:]:
    print('## ' + top)
    if not os.path.lexists(top):
        print('absent')
        continue
    rows = []
    for dp, dns, fns in os.walk(top):
        for n in dns + fns:
            p = os.path.join(dp, n)
            rel = os.path.relpath(p, top)
            if os.path.islink(p):
                rows.append('%s|link|-> %s' % (rel, os.readlink(p)))
            elif os.path.isdir(p):
                rows.append('%s|dir' % rel)
            else:
                with open(p, 'rb') as f:
                    h = hashlib.sha256(f.read()).hexdigest()
                rows.append('%s|file|%d|%s' % (rel, os.lstat(p).st_size, h))
        dns[:] = [x for x in dns if not os.path.islink(os.path.join(dp, x))]
    for r in sorted(rows):
        print(r)
