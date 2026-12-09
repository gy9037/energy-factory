#!/usr/bin/env python3
"""UI-LAYOUT-A: macOS universal release export of one committed SHA, launch smoke, and the packaged
m1_package_probe. Usage: python3 docs/formal-art/ui_layout_export.py SHA EVIDENCE_DIR
- source = `git archive SHA` of the exported paths only (never the dirty tree) into builds/formal-f1/<sha>/source
- export = pinned editor engine --export-release macOS (preset.1, its pinned macos.zip template)
- smoke  = the app binary itself, --headless --quit-after, isolated HOME + --verification-dir
- probe  = pinned engine --main-pack <app pck> --script tests/formal/m1_package_probe.gd (SHA version)
Every log is grepped for 'UI art SVG failed' / 'UI art SVG missing'. One engine at a time."""
import hashlib, json, os, shutil, subprocess, sys, zipfile
from pathlib import Path
P = Path(__file__).resolve().parents[2]
ENGINE = P/'.tools/godot-macos/Godot.app/Contents/MacOS/Godot'
SHA = subprocess.check_output(['git','rev-parse',sys.argv[1]], cwd=P, text=True).strip()
EV = Path(sys.argv[2]).resolve()
BUILD = P/'builds/formal-f1'/SHA[:8]
APP_NAME = 'Energy Factory Formal Test.app'
BAD = ['UI art SVG failed', 'UI art SVG missing']
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def dump(p, x): p.parent.mkdir(parents=True, exist_ok=True); p.write_text(json.dumps(x, ensure_ascii=False, indent=2)+'\n')
def idle(): assert subprocess.run(['pgrep','-f','Godot'], capture_output=True).returncode != 0, 'engine active'
def run(name, argv, cwd, env, timeout=600):
    idle()
    d = EV/name; d.mkdir(parents=True, exist_ok=True)
    dump(d/'argv.json', {'argv': argv, 'cwd': str(cwd)})
    try:
        pr = subprocess.run(argv, cwd=cwd, env=env, capture_output=True, timeout=timeout); rc, so, se = pr.returncode, pr.stdout, pr.stderr
    except subprocess.TimeoutExpired as e:
        rc, so, se = -9, e.stdout or b'', e.stderr or b''
    (d/'stdout.txt').write_bytes(so); (d/'stderr.txt').write_bytes(se)
    text = (so+se).decode('utf-8', 'replace')
    logs = [p for p in d.rglob('*.log')]
    for p in logs: text += p.read_text('utf-8', 'replace')
    hits = [l for l in text.splitlines() if any(b in l for b in BAD)]
    rec = {'name': name, 'exit': rc, 'svg_error_lines': hits, 'script_error': 'SCRIPT ERROR' in text}
    dump(d/'exit.json', rec); print(rec, flush=True)
    return rec
def main():
    assert EV.parent == P/'docs/verification/evidence/ui-layout', EV
    assert not BUILD.exists(), 'never overwrite a build'
    EV.mkdir(parents=True, exist_ok=False)
    src = BUILD/'source'; src.mkdir(parents=True)
    paths = ['assets','content','src','export_presets.cfg','formal_main.tscn','project.godot']
    ar = subprocess.run(['git','archive',SHA]+paths, cwd=P, capture_output=True, check=True).stdout
    subprocess.run(['tar','-x','-C',str(src)], input=ar, check=True)
    tools = src/'.tools'; tools.mkdir()
    (tools/'export-templates').symlink_to((P/'.tools/export-templates').resolve())
    home = EV/'home'; home.mkdir()
    env = os.environ.copy(); env.update(HOME=str(home), XDG_CONFIG_HOME=str(home/'.config'), XDG_DATA_HOME=str(home/'.local/share'), XDG_CACHE_HOME=str(home/'.cache'))
    out = {'source_sha': SHA, 'build_dir': str(BUILD), 'engine_sha256': sha(ENGINE)}
    out['import'] = run('import', [str(ENGINE),'--headless','--editor','--path',str(src),'--import'], src, env, 300)
    zp = BUILD/'macos/EnergyFactoryFormalF1.zip'; zp.parent.mkdir(parents=True)
    out['export'] = run('export', [str(ENGINE),'--headless','--path',str(src),'--export-release','macOS',str(zp)], src, env, 600)
    assert zp.exists(), 'no zip'
    un = BUILD/'macos/unzipped'; un.mkdir()
    subprocess.run(['ditto','-x','-k',str(zp),str(un)], check=True)
    app = un/APP_NAME
    binp = next((app/'Contents/MacOS').iterdir())
    pck = app/'Contents/Resources'/(APP_NAME[:-4]+'.pck')
    out['zip'] = {'path': str(zp), 'bytes': zp.stat().st_size, 'sha256': sha(zp)}
    out['app'] = {'path': str(app), 'binary': str(binp), 'binary_sha256': sha(binp), 'pck': str(pck), 'pck_bytes': pck.stat().st_size, 'pck_sha256': sha(pck)}
    out['lipo'] = subprocess.run(['lipo','-info',str(binp)], capture_output=True, text=True).stdout.strip()
    out['universal'] = 'x86_64' in out['lipo'] and 'arm64' in out['lipo']
    with zipfile.ZipFile(zp) as z: out['zip_members'] = len(z.namelist())
    sm = EV/'smoke/save'; sm.mkdir(parents=True)
    out['smoke'] = run('smoke', [str(binp),'--log-file',str(EV/'smoke/godot.log'),'--quit-after','240','++','--verification-dir='+str(sm),'--theme=day'], un, env, 180)
    out['smoke']['generations'] = sorted(p.name for p in sm.glob('world-*.json'))
    probe = BUILD/'probe-driver'; probe.mkdir()
    pd = subprocess.run(['git','show',f'{SHA}:tests/formal/m1_package_probe.gd'], cwd=P, capture_output=True, check=True).stdout
    (probe/'m1_package_probe.gd').write_bytes(pd)
    out['probe_driver_sha256'] = sha(probe/'m1_package_probe.gd')
    ps = EV/'probe/save'; ps.mkdir(parents=True); po = EV/'probe/out'
    out['probe'] = run('probe', [str(ENGINE),'--log-file',str(EV/'probe/godot.log'),'--main-pack',str(pck),'--script',str(probe/'m1_package_probe.gd'),'++','--verification-dir='+str(ps),'--probe-out='+str(po),'--theme=day'], un, env, 300)
    r = json.loads((po/'result.json').read_text()) if (po/'result.json').exists() else {}
    out['probe']['checks'] = r.get('checks'); out['probe']['failures'] = r.get('failures')
    out['pass'] = bool(out['export']['exit'] == 0 and out['universal'] and out['smoke']['exit'] == 0 and out['smoke']['generations']
        and out['probe']['exit'] == 0 and r.get('failures') == 0 and r.get('checks')
        and not any(out[k]['svg_error_lines'] or out[k]['script_error'] for k in ['export','smoke','probe']))
    dump(EV/'export-result.json', out); dump(BUILD/'manifest.json', out)
    idle(); print('EXPORT PASS', out['pass'], flush=True)
    return 0 if out['pass'] else 1
if __name__ == '__main__': raise SystemExit(main())
