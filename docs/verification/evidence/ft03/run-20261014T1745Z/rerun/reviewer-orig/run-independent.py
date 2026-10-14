import importlib.util
import json
import os
import subprocess
import sys
import time
from pathlib import Path

A = Path(__file__).parent
SNAP = A / 'snapshot'
G = Path('/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1/.tools/godot-macos/Godot.app/Contents/MacOS/Godot')
mode = sys.argv[1]
out = A / mode
out.mkdir()
home = out / 'home'
home.mkdir()
os.environ['HOME'] = str(home)
spec = importlib.util.spec_from_file_location('guard', SNAP / 'docs/ft02/ft02_launch_guard.py')
guard = importlib.util.module_from_spec(spec)
spec.loader.exec_module(guard)
start = time.time()

if mode == 'gates':
    argv = [sys.executable, '-B', str(SNAP / 'tests/formal/ft03_gates.py')]
    p = subprocess.run(argv, cwd=SNAP, env=os.environ.copy(), capture_output=True, timeout=60)
    verdict, code = 'STATIC', p.returncode
    (out / 'stdout.log').write_bytes(p.stdout)
    (out / 'stderr.log').write_bytes(p.stderr)
else:
    driver = str(A / 'probes.gd') if mode in ('probes','package-probes') else 'tests/formal/ft03_' + mode + '_runner.gd'
    rest = ['--headless', '--path', str(SNAP), '--script', driver,
            '++', '--scratch=' + str(out / 'scratch'), '--out=' + str(out / 'result.json')]
    if mode == 'package-probes':
        pck = G.parents[4] / 'builds/formal-f1/bda18fe/macos/unzipped/Energy Factory Formal Test.app/Contents/Resources/Energy Factory Formal Test.pck'
        # Explicit known package path; no source project resources are loaded.
        pck = Path('/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1/builds/formal-f1/bda18fe/macos/unzipped/Energy Factory Formal Test.app/Contents/Resources/Energy Factory Formal Test.pck')
        rest = ['--headless','--main-pack',str(pck),'--script',driver,'++','--package-probe']
    def spawn(argv):
        (out / 'argv.json').write_text(json.dumps(argv, ensure_ascii=False, indent=2) + '\n')
        p = subprocess.run(argv, cwd=SNAP, env=os.environ.copy(), capture_output=True, timeout=120)
        (out / 'stdout.log').write_bytes(p.stdout)
        (out / 'stderr.log').write_bytes(p.stderr)
        return p.returncode
    verdict, info = guard.run(str(G), str(out / 'verification'), guard.default_protected(os.environ), rest, spawn)
    code = info[1] if verdict == 'SPAWNED' else 2

meta = {'mode': mode, 'verdict': verdict, 'exit': code, 'HOME': str(home), 'cwd': str(SNAP),
        'wall_s': round(time.time()-start,3), 'snapshot': '8c0859a; product source equals bda18fe'}
(out / 'run.json').write_text(json.dumps(meta, ensure_ascii=False, indent=2) + '\n')
print(json.dumps(meta, ensure_ascii=False))
if (out / 'result.json').exists():
    o = json.loads((out / 'result.json').read_text())
    print(json.dumps({'checks': o['checks'], 'failures': o['failures'],
                      'failed_results': [x for x in o['results'] if not x['ok']]}, ensure_ascii=False))
print('stdout_tail:', '\n'.join((out / 'stdout.log').read_text().splitlines()[-3:]))
print('stderr_tail:', '\n'.join((out / 'stderr.log').read_text().splitlines()[-3:]))
raise SystemExit(code)
