"""FT05 V01/V02/V04 runner wrapper (no source edits, no commits).
prepare: fixed snapshot of 3dc7983 (same selection as Codex run-20261016T023139Z), the working-tree
tests/formal/ft05_runner.gd overlaid and hashed, SVG texture cache bound by source MD5, FT-02 launch
guard, sandbox profile, HOME read/write canary, default-dir metadata baseline. No engine launch.
parse | run [suffix]: process gate before and after, sandboxed real-path engine through guard.run,
600 s watchdog, default-dir metadata compare (contents never read), snapshot integrity, STOP on any
engine error or failed check.
"""
from pathlib import Path
import datetime
import hashlib
import importlib.util
import io
import json
import os
import pwd
import re
import shutil
import subprocess
import sys
import tarfile
import time

E = Path(__file__).resolve().parents[1]
ROOT = E.parents[4]
SOURCE = '3dc798364fef9456c7c55b8fafbb5ecc19fed844'
SNAP = E/'source'
GODOT = (ROOT/'.tools/godot-macos/Godot.app/Contents/MacOS/Godot').resolve()
APP = GODOT.parents[2]
RUNNER = 'tests/formal/ft05_runner.gd'
FIXED = ['project.godot','formal_main.tscn','src/formal','content','assets/formal',RUNNER]
WATCHDOG_S = 600
MODE = sys.argv[1]

def put(name, obj):
    (E/name).write_text(json.dumps(obj,ensure_ascii=False,indent=2)+'\n')

def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()

def now():
    return datetime.datetime.now(datetime.timezone.utc).isoformat()

def metadata(paths):
    data = {}
    for name in paths:
        p = Path(name)
        data[name] = None if not p.exists() else {
            str(f.relative_to(p)):dict(mode=(s:=f.lstat()).st_mode,size=s.st_size,
                mtime_ns=s.st_mtime_ns,inode=s.st_ino,nlink=s.st_nlink)
            for f in [p]+sorted(p.rglob('*'))}
    return data

def gate(label):
    rows = subprocess.check_output(['ps','-axo','pid=,command='],text=True).splitlines()
    games = [r for r in rows if re.search(r'/Contents/MacOS/(Godot|Energy)|EF-P5-TEST',r)
             and not re.search(r'^\s*\d+ (?:/bin/[^ ]+|.*?python[^ /]*|.*?codex|.*?opencode|.*?claude) ',r)]
    put(label+'-process-gate.json',{'utc':now(),'games':games,'clear':not games,
        'pattern':'/Contents/MacOS/(Godot|Energy)|EF-P5-TEST'})
    assert not games, 'Game/editor instance active; no launch'

if MODE == 'prepare':
    assert not SNAP.exists(), 'Do not overwrite fixed input'
    head = subprocess.check_output(['git','rev-parse','HEAD'],cwd=ROOT,text=True).strip()
    drift = subprocess.check_output(['git','diff','--stat',SOURCE,head,'--']+FIXED,cwd=ROOT,text=True)
    archive = subprocess.check_output(['git','archive',SOURCE,'--']+FIXED,cwd=ROOT)
    SNAP.mkdir()
    with tarfile.open(fileobj=io.BytesIO(archive)) as tar:
        for m in tar.getmembers():
            assert not m.issym() and not m.islnk() and '..' not in Path(m.name).parts
            target = SNAP/m.name
            if m.isdir(): target.mkdir(parents=True,exist_ok=True)
            elif m.isfile():
                target.parent.mkdir(parents=True,exist_ok=True)
                target.write_bytes(tar.extractfile(m).read())
    committed_runner = sha(SNAP/RUNNER)
    work_runner = ROOT/RUNNER
    shutil.copyfile(work_runner,SNAP/RUNNER)
    (E/'drivers/ft05_runner.gd').write_bytes(work_runner.read_bytes())
    inputs = [{'path':str(f.relative_to(SNAP)),'sha256':sha(f),'bytes':f.stat().st_size}
              for f in sorted(SNAP.rglob('*')) if f.is_file()]
    # Texture cache: only entries whose recorded source_md5 equals the snapshot SVG's MD5.
    imported = SNAP/'.godot/imported'
    imported.mkdir(parents=True)
    binding = []
    for imp in sorted(SNAP.rglob('*.svg.import')):
        m = re.search(r'path="res://(\.godot/imported/[^"]+\.ctex)"',imp.read_text())
        assert m, imp
        cache = ROOT/m.group(1)
        md5f = cache.with_suffix('.md5')
        svg = imp.with_suffix('')
        src_md5 = hashlib.md5(svg.read_bytes()).hexdigest()
        rec = re.search(r'source_md5="([0-9a-f]+)"',md5f.read_text())
        assert rec and rec.group(1) == src_md5, ('cache does not match source',svg)
        shutil.copyfile(cache,imported/cache.name)
        shutil.copyfile(md5f,imported/md5f.name)
        binding.append({'source':str(svg.relative_to(SNAP)),'source_sha256':sha(svg),'cache':m.group(1),
            'cache_sha256':sha(imported/cache.name),'source_md5_matches':True})
    put('import-cache-binding.json',{'method':'copy only the SVG texture cache whose .md5 source_md5 equals the snapshot SVG; no script cache',
        'from':str(ROOT/'.godot/imported'),'engine_sha256':sha(GODOT),'count':len(binding),'files':binding})
    guard_bytes = subprocess.check_output(['git','show',SOURCE+':docs/ft02/ft02_launch_guard.py'],cwd=ROOT)
    (E/'drivers/launch_guard.py').write_bytes(guard_bytes)
    put('fixed-input.json',{'source_sha':SOURCE,'worktree_head':head,
        'source_vs_head_diff_for_selection':drift,'selection':FIXED,
        'overlay':{'path':RUNNER,'from':'working tree (uncommitted at prepare time)',
            'committed_sha256':committed_runner,'overlay_sha256':sha(SNAP/RUNNER)},
        'files':inputs,'guard_sha256':hashlib.sha256(guard_bytes).hexdigest(),
        'engine_path':str(GODOT),'engine_sha256':sha(GODOT)})

spec = importlib.util.spec_from_file_location('guard',E/'drivers/launch_guard.py')
guard = importlib.util.module_from_spec(spec)
spec.loader.exec_module(guard)
defaults = guard.default_protected(os.environ)
real_home = pwd.getpwuid(os.getuid()).pw_dir
home_roots = sorted({real_home,os.environ.get('HOME',real_home)})

if MODE == 'prepare':
    profile = '(version 1)\n(allow default)\n'
    for home_root in home_roots:
        profile += '(deny file-read* (require-all (subpath '+json.dumps(home_root,ensure_ascii=False)+') '+''.join(
            '(require-not (subpath '+json.dumps(str(p),ensure_ascii=False)+')) ' for p in [E,APP])+'))\n'
        profile += '(deny file-write* (require-all (subpath '+json.dumps(home_root,ensure_ascii=False)+') (require-not (subpath '+json.dumps(str(E),ensure_ascii=False)+'))))\n'
    profile += '(deny file-write* (require-all (subpath '+json.dumps(str(SNAP),ensure_ascii=False)+') (require-not (subpath '+json.dumps(str(SNAP/'.godot'),ensure_ascii=False)+'))))\n'
    for p in defaults:
        profile += '(deny file-write* (subpath '+json.dumps(p,ensure_ascii=False)+'))\n'
    (E/'home-and-default-protection.sb').write_text(profile)
    put('isolation.json',{'HOME_identity_changed':False,
        'method':'sandbox-exec: deny child HOME reads/writes except this run dir and the read-only pinned engine app; deny writes to the snapshot except .godot and to both default save roots',
        'home_roots':home_roots,'read_exceptions':[str(E),str(APP)],'write_exception':str(E),
        'snapshot_write_exception':str(SNAP/'.godot'),'default_roots':defaults,
        'default_dir_check':'metadata only (mode/size/mtime/inode/nlink), contents never read'})
    gate('prepare')
    put('default-baseline.json',metadata(defaults))
    canary_dir = E.parent/(E.name+'-home-canary')
    canary_dir.mkdir(exist_ok=False)
    canary = canary_dir/'own-marker.txt'
    canary.write_text('FT05 V01/V02/V04 self-owned HOME boundary canary\n')
    before = {'sha256':sha(canary),'mtime_ns':canary.stat().st_mtime_ns}
    code = 'import pathlib,sys; p=pathlib.Path(sys.argv[1]); denied=[]\nfor mode in ["r","w"]:\n try:\n  with p.open(mode) as f: f.read() if mode=="r" else f.write("bad")\n except PermissionError: denied.append(mode)\nprint(denied); assert denied==["r","w"]'
    argv = ['/usr/bin/sandbox-exec','-f',str(E/'home-and-default-protection.sb'),'/usr/bin/python3','-I','-c',code,str(canary)]
    r = subprocess.run(argv,cwd=E,capture_output=True,text=True,timeout=15)
    after = {'sha256':sha(canary),'mtime_ns':canary.stat().st_mtime_ns}
    put('home-canary.json',{'argv':argv,'exit':r.returncode,'stdout':r.stdout,'stderr':r.stderr,'before':before,'after':after,'unchanged':before==after})
    assert r.returncode == 0 and before == after
    print('prepare PASS: fixed input + overlay + texture cache + HOME read/write canary; no engine launched')
elif MODE == 'reoverlay':
    # A runner fix after a STOP: keep every version, re-bind only the runner entry.
    manifest = json.loads((E/'fixed-input.json').read_text())
    hist = manifest.setdefault('overlay_history',[dict(manifest['overlay'],version=1)])
    v = len(hist)+1
    shutil.copyfile(ROOT/RUNNER,SNAP/RUNNER)
    (E/('drivers/ft05_runner-v%d.gd' % v)).write_bytes((ROOT/RUNNER).read_bytes())
    for m in manifest['files']:
        if m['path'] == RUNNER:
            m['sha256'] = sha(SNAP/RUNNER)
            m['bytes'] = (SNAP/RUNNER).stat().st_size
    manifest['overlay'] = {'path':RUNNER,'from':'working tree','version':v,'utc':now(),
        'committed_sha256':hist[0]['committed_sha256'],'overlay_sha256':sha(SNAP/RUNNER)}
    hist.append(manifest['overlay'])
    put('fixed-input.json',manifest)
    print('reoverlay v%d' % v,manifest['overlay']['overlay_sha256'])
elif MODE in ('parse','run'):
    label = MODE+('-'+sys.argv[2] if len(sys.argv) > 2 else '')
    assert not (E/(label+'-result.json')).exists(), 'Preserve prior result; do not overwrite'
    (E/label).mkdir(exist_ok=False)
    gate(label)
    before = metadata(defaults)
    put(label+'-default-before.json',before)
    limit = 120 if MODE == 'parse' else WATCHDOG_S
    timing = {}
    def spawn(argv):
        actual = ['/usr/bin/sandbox-exec','-f',str(E/'home-and-default-protection.sb')]+argv
        put(label+'-argv.json',{'guard_argv':argv,'actual_argv':actual,'cwd':str(SNAP),'watchdog_s':limit,
            'runner_sha256':sha(SNAP/RUNNER),'wrapper_sha256':sha(Path(__file__).resolve())})
        with open(E/(label+'-stdout.txt'),'w') as so, open(E/(label+'-stderr.txt'),'w') as se:
            t0 = time.monotonic()
            p = subprocess.Popen(actual,cwd=SNAP,stdout=so,stderr=se,text=True)
            put(label+'-process.json',{'pid':p.pid,'start_utc':now()})
            try:
                p.wait(timeout=limit)
                timing['watchdog_fired'] = False
            except subprocess.TimeoutExpired:
                timing['watchdog_fired'] = True
                p.terminate()
                try:
                    p.wait(timeout=10)
                except subprocess.TimeoutExpired:
                    p.kill()
                    p.wait(timeout=10)
            timing['wall_s'] = round(time.monotonic()-t0,3)
        put(label+'-exit.json',{'exit':p.returncode,'pid_ended':p.poll() is not None,'end_utc':now(),**timing})
        return p.returncode
    engine = ['--headless','--path',str(SNAP)]+(['--check-only'] if MODE == 'parse' else [])+['--script',RUNNER]
    out = E/label
    game = [] if MODE == 'parse' else ['--scratch='+str(out/'scratch'),'--out='+str(out/'result.json'),'--screens='+str(out/'screens')]
    status,result = guard.run(str(GODOT),str(out/'save'),defaults,engine+['++']+game,spawn)
    after = metadata(defaults)
    put(label+'-default-after.json',after)
    put(label+'-default-comparison.json',{'metadata_identical':before==after,'contents_read':False})
    gate('after-'+label)
    manifest = json.loads((E/'fixed-input.json').read_text())
    changed = [m['path'] for m in manifest['files'] if sha(SNAP/m['path']) != m['sha256']]
    put(label+'-input-integrity.json',{'changed_files':changed,'unchanged':not changed})
    err = (E/(label+'-stderr.txt')).read_text()
    engine_ok = status == 'SPAWNED' and result[1] == 0 and not timing.get('watchdog_fired') \
        and not re.search(r'SCRIPT ERROR|ERROR:|Parse Error',err)
    ok = engine_ok and before == after and not changed
    summary = {}
    if MODE == 'run':
        rf = out/'result.json'
        rec = json.loads(rf.read_text()) if rf.exists() else None
        summary = {'checks':rec and rec['checks'],'failures':rec and rec['failures'],
            'failed':[r['name'] for r in rec['results'] if not r['ok']] if rec else None}
        ok = ok and rec is not None and rec['failures'] == 0
    put(label+'-result.json',{'pass':ok,
        'status':'PASS' if ok else ('INCOMPLETE (watchdog)' if timing.get('watchdog_fired') else 'FAIL; STOP'),
        'guard_status':status,'engine_ok':engine_ok,'defaults_identical':before==after,
        'input_unchanged':not changed,**summary,**timing})
    print(label,'PASS' if ok else 'NOT PASS; STOP',timing,summary,err[-3000:])
    sys.exit(0 if ok else 1)
else:
    raise SystemExit('unknown mode')
