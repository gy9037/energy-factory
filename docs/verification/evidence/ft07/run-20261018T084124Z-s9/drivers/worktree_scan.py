"""FT-07 S9 helper (not the driver): whole-worktree record around the export (FT-05 §6.1 lesson: the strict
export criterion only covered the product paths, the editor also wrote .uid / .import files elsewhere).

mark NAME   record git status (untracked, not ignored) and the start time in worktree-NAME-before.json.
diff NAME   list every path under the worktree (except .git) whose lstat mtime or ctime is at or after the
            start time, and the untracked-set delta; write worktree-NAME-delta.json. lstat only, contents
            are never read. Paths inside this run directory are counted separately (the driver writes there).
Run with python3 -B.
"""
from pathlib import Path
import json
import os
import subprocess
import sys
import time

E = Path(__file__).resolve().parents[1]
ROOT = E.parents[4]
CANARY = E.parent/(E.name+'-home-canary')

def untracked():
    out = subprocess.check_output(['git','status','--porcelain','-z','--untracked-files=all'],cwd=ROOT)
    return sorted(r[3:].decode() for r in out.split(b'\0') if r.startswith(b'?? '))

def put(name, obj):
    (E/name).write_text(json.dumps(obj,ensure_ascii=False,indent=2)+'\n')

mode,name = sys.argv[1],sys.argv[2]
if mode == 'mark':
    assert not (E/('worktree-%s-before.json' % name)).exists()
    put('worktree-%s-before.json' % name,{'start_ns':time.time_ns(),'untracked':untracked()})
elif mode == 'diff':
    before = json.loads((E/('worktree-%s-before.json' % name)).read_text())
    t0 = before['start_ns']
    touched,inside = [],0
    for d,dirs,files in os.walk(ROOT):
        if d == str(ROOT) and '.git' in dirs:
            dirs.remove('.git')
        for f in dirs+files:
            p = Path(d)/f
            s = p.lstat()
            if max(s.st_mtime_ns,s.st_ctime_ns) >= t0:
                if p == E or E in p.parents or p == CANARY or CANARY in p.parents:
                    inside += 1
                else:
                    touched.append(str(p.relative_to(ROOT)))
    after = untracked()
    groups = {}
    for t in touched:
        k = t.split('/')[0] if not t.startswith('.godot/') else '.godot/'+t.split('/')[1]
        groups[k] = groups.get(k,0)+1
    put('worktree-%s-delta.json' % name,{'start_ns':t0,'end_ns':time.time_ns(),
        'touched_outside_run_dir':sorted(touched),'touched_by_top_dir':groups,'touched_inside_run_dir':inside,
        'untracked_new':sorted(set(after)-set(before['untracked'])),
        'untracked_gone':sorted(set(before['untracked'])-set(after)),'contents_read':False})
    print('touched outside', len(touched), groups, 'untracked new', len(set(after)-set(before['untracked'])))
