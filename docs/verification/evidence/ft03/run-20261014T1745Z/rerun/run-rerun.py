"""FT-03 fix rerun of the independent-review counterexamples (adapted from the reviewer's
/private/tmp/ft03-independent-7yo2o7bn/run-independent.py).

usage: python3 -B run-rerun.py <ROOT> <mode>
Every run goes through the FT-02 v1.0.2 launch guard (snapshot copy, docs/ft02/ft02_launch_guard.py
run()), with a fresh HOME = <ROOT>/<mode>/home and verification dir <ROOT>/<mode>/verification.
Source runs use --path <ROOT>/snapshot (git archive of the fixed commit). Package runs use
--main-pack <pck> with cwd = the run dir (no project files there), so res:// is the pck only.
"""
import importlib.util
import json
import os
import subprocess
import sys
import time
from pathlib import Path

ROOT = Path(sys.argv[1])
mode = sys.argv[2]
SNAP = ROOT / 'snapshot'
WT = Path('/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1')
G = WT / '.tools/godot-macos/Godot.app/Contents/MacOS/Godot'
APP = 'macos/unzipped/Energy Factory Formal Test.app/Contents/Resources/Energy Factory Formal Test.pck'
NEW = WT / 'builds/formal-f1/2253b74' / APP
OLD = WT / 'builds/formal-f1/bda18fe' / APP
FIX = str(SNAP / 'tests/formal/fixtures')

# mode -> (driver dir, pck or None for source, driver, extra game args)
MODES = {
    'probes': (ROOT, None, 'probes.gd', []),
    'package-probes': (ROOT, NEW, 'probes.gd', ['--package-probe']),
    'boundary-source': (ROOT, None, 'boundaries.gd', []),
    'boundary-package': (ROOT, NEW, 'boundaries.gd', ['--boundary-package']),
    'control/package-probes': (ROOT / 'control', OLD, 'probes.gd', ['--package-probe']),
    'control/boundary-package': (ROOT / 'control', OLD, 'boundaries.gd', ['--boundary-package']),
    'model-source': (ROOT / 'drivers', None, 'ft03_model_runner.gd', ['@runner']),
    'model-package': (ROOT / 'drivers', NEW, 'ft03_model_runner.gd', ['@runner', '--fixture-dir=' + FIX]),
}
ddir, pck, drv, extra = MODES[mode]
out = ROOT / mode
out.mkdir()
home = out / 'home'
home.mkdir()
os.environ['HOME'] = str(home)
spec = importlib.util.spec_from_file_location('guard', SNAP / 'docs/ft02/ft02_launch_guard.py')
guard = importlib.util.module_from_spec(spec)
spec.loader.exec_module(guard)

game = []
for a in extra:
    if a == '@runner':
        game += ['--scratch=' + str(out / 'scratch'), '--out=' + str(out / 'result.json')]
    else:
        game.append(a)
driver = str(ddir / drv)
if pck is None:
    rest = ['--headless', '--path', str(SNAP), '--script', driver, '++'] + game
    cwd = SNAP
else:
    rest = ['--headless', '--main-pack', str(pck), '--script', driver, '++'] + game
    cwd = out
start = time.time()


def spawn(argv):
    (out / 'argv.json').write_text(json.dumps(argv, ensure_ascii=False, indent=2) + '\n')
    p = subprocess.run(argv, cwd=cwd, env=os.environ.copy(), capture_output=True, timeout=300)
    (out / 'stdout.log').write_bytes(p.stdout)
    (out / 'stderr.log').write_bytes(p.stderr)
    return p.returncode


verdict, info = guard.run(str(G), str(out / 'verification'), guard.default_protected(os.environ), rest, spawn)
code = info[1] if verdict == 'SPAWNED' else 2
meta = {'mode': mode, 'verdict': verdict, 'exit': code, 'HOME': str(home), 'cwd': str(cwd),
        'pck': str(pck) if pck else None, 'driver': driver, 'wall_s': round(time.time() - start, 3)}
(out / 'run.json').write_text(json.dumps(meta, ensure_ascii=False, indent=2) + '\n')
print(json.dumps(meta, ensure_ascii=False))
if (out / 'result.json').exists() and mode.startswith('model'):
    o = json.loads((out / 'result.json').read_text())
    print(json.dumps({'checks': o['checks'], 'failures': o['failures'],
                      'failed': [x for x in o['results'] if not x['ok']]}, ensure_ascii=False))
print('stdout_tail:', '\n'.join((out / 'stdout.log').read_text().splitlines()[-2:])[:3000])
print('stderr_tail:', '\n'.join((out / 'stderr.log').read_text().splitlines()[-3:]))
raise SystemExit(code)
