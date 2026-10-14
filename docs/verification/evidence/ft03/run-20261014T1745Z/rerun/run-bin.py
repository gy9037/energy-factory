"""Template-binary smoke for the FT-03 fix: the exported executable itself, headless, no input, through
the FT-02 v1.0.2 launch guard, fresh HOME, cwd = the run dir.

usage: python3 -B run-bin.py <ROOT> <mode>
modes (prefix control/ = the old bda18fe package, same seed):
  bin-new      empty verification dir                      -> expect world-1.json created
  bin-qlink    world-1 valid, world-2 "{}", quarantine/ -> link to <run>/outside-q/
               old code moved world-2 into outside-q (F03-01); fixed code must move nothing
  bin-future   world-1 valid, world-2 = hash-correct schema 2 with new_ratio 0.5
               old code quarantined world-2 (F03-03); fixed code must keep it in place
Seeds: world-1 / world-2 bytes are copied from the probes run of this ROOT (written by the codec).
Records before.txt / after.txt: lstat listing of the verification dir and the outside dir
(name, type, size, sha256, link target).
"""
import hashlib
import importlib.util
import json
import os
import subprocess
import sys
import time
from pathlib import Path

ROOT = Path(sys.argv[1])
mode = sys.argv[2]
WT = Path('/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1')
APPREL = 'macos/unzipped/Energy Factory Formal Test.app/Contents/MacOS/Energy Factory Formal Test'
BIN = WT / ('builds/formal-f1/bda18fe/' if mode.startswith('control/') else 'builds/formal-f1/2253b74/') / APPREL
case = mode.split('/')[-1]
PD = ROOT / 'probe-data'
out = ROOT / mode
out.mkdir(parents=False)
home = out / 'home'
home.mkdir()
vdir = out / 'verification'
outside = out / 'outside-q'
os.environ['HOME'] = str(home)
spec = importlib.util.spec_from_file_location('guard', ROOT / 'snapshot/docs/ft02/ft02_launch_guard.py')
guard = importlib.util.module_from_spec(spec)
spec.loader.exec_module(guard)

if case in ('bin-qlink', 'bin-future'):
    vdir.mkdir()
    (vdir / 'world-1.json').write_bytes((PD / 'quarantine-root/world-1.json').read_bytes())
    if case == 'bin-qlink':
        outside.mkdir()
        (vdir / 'world-2.json').write_bytes(b'{}')
        os.symlink(str(outside), str(vdir / 'quarantine'))
    else:
        (vdir / 'world-2.json').write_bytes((PD / 'future-schema-root/world-2.json').read_bytes())


def listing(d):
    rows = []
    if not os.path.lexists(d):
        return ['%s: absent' % d.name]
    for dp, dns, fns in os.walk(d):
        for n in sorted(dns + fns):
            p = Path(dp) / n
            st = os.lstat(p)
            rel = str(p.relative_to(d))
            if os.path.islink(p):
                rows.append('%s|link|-> %s' % (rel, os.readlink(p)))
            elif p.is_dir():
                rows.append('%s|dir' % rel)
            else:
                h = hashlib.sha256(p.read_bytes()).hexdigest()
                rows.append('%s|file|%d|%s' % (rel, st.st_size, h))
        dns[:] = [x for x in dns if not os.path.islink(Path(dp) / x)]
    return sorted(rows)


def snap(tag):
    lines = ['# ' + tag, '## verification'] + listing(vdir) + ['## outside-q'] + listing(outside)
    (out / (tag + '.txt')).write_text('\n'.join(lines) + '\n')


snap('before')
rest = ['--headless', '--quit-after', '120']
start = time.time()


def spawn(argv):
    (out / 'argv.json').write_text(json.dumps(argv, ensure_ascii=False, indent=2) + '\n')
    p = subprocess.run(argv, cwd=out, env=os.environ.copy(), capture_output=True, timeout=120)
    (out / 'stdout.log').write_bytes(p.stdout)
    (out / 'stderr.log').write_bytes(p.stderr)
    return p.returncode


verdict, info = guard.run(str(BIN), str(vdir), guard.default_protected(os.environ), rest, spawn)
code = info[1] if verdict == 'SPAWNED' else 2
snap('after')
bsha = hashlib.sha256(BIN.read_bytes()).hexdigest()
meta = {'mode': mode, 'verdict': verdict, 'exit': code, 'HOME': str(home), 'cwd': str(out),
        'binary': str(BIN), 'binary_sha256': bsha, 'wall_s': round(time.time() - start, 3)}
(out / 'run.json').write_text(json.dumps(meta, ensure_ascii=False, indent=2) + '\n')
print(json.dumps(meta, ensure_ascii=False))
print((out / 'before.txt').read_text())
print((out / 'after.txt').read_text())
raise SystemExit(code)
