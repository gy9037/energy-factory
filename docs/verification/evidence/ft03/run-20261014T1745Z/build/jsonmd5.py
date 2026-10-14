"""Compare md5 of the content JSON files at a commit (git show) with the md5 in a pck member list (name|size|md5).
usage: python3 -B jsonmd5.py <worktree> <commit> <pck-members.txt>"""
import hashlib
import subprocess
import sys

wt, commit, members = sys.argv[1], sys.argv[2], sys.argv[3]
pck = {}
for line in open(members, encoding='utf-8'):
    if line.startswith('#') or '|' not in line:
        continue
    name, size, md5 = line.rstrip('\n').split('|')
    pck[name] = (int(size), md5)
bad = 0
for name in sorted(pck):
    if not name.endswith('.json'):
        continue
    data = subprocess.run(['git', '-C', wt, 'show', '%s:%s' % (commit, name)], capture_output=True, check=True).stdout
    src = hashlib.md5(data).hexdigest()
    same = (len(data), src) == pck[name]
    bad += not same
    print('%s %s source %d %s pck %d %s' % ('SAME' if same else 'DIFFERS', name, len(data), src, pck[name][0], pck[name][1]))
print('json files: %d, differing: %d' % (sum(n.endswith('.json') for n in pck), bad))
raise SystemExit(1 if bad else 0)
