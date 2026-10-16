"""FT05 profiling run wrapper (no source edits, no commits).
prepare: fixed source snapshot of 3dc7983 (src unchanged at 13ae7e2), FT-02 launch guard, sandbox
profile, HOME read/write canary, default-dir metadata baseline. No engine launch.
parse | <scenario>: process gate (no game/editor/EF-P5-TEST instance) before and after, sandboxed
real-path engine through guard.run, 600 s watchdog (stdout/partial result kept on timeout),
default-dir metadata compare (contents never read), snapshot integrity, stop on any engine error.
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
DRIVER = E/'drivers/ft05_profile.gd'
SCENARIOS = ['regular','regular-solar','a','bmid','blate','c','d','replica']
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
    fixed = ['project.godot','src/formal','content']
    drift = subprocess.check_output(['git','diff','--stat',SOURCE,head,'--']+fixed,cwd=ROOT,text=True)
    archive = subprocess.check_output(['git','archive',SOURCE,'--']+fixed,cwd=ROOT)
    SNAP.mkdir()
    inputs = []
    with tarfile.open(fileobj=io.BytesIO(archive)) as tar:
        for m in tar.getmembers():
            assert not m.issym() and not m.islnk() and '..' not in Path(m.name).parts
            target = SNAP/m.name
            if m.isdir(): target.mkdir(parents=True,exist_ok=True)
            elif m.isfile():
                target.parent.mkdir(parents=True,exist_ok=True)
                target.write_bytes(tar.extractfile(m).read())
                inputs.append({'path':m.name,'sha256':sha(target),'bytes':target.stat().st_size})
    (SNAP/'.godot').mkdir(exist_ok=True)
    guard_bytes = subprocess.check_output(['git','show',SOURCE+':docs/ft02/ft02_launch_guard.py'],cwd=ROOT)
    (E/'drivers/launch_guard.py').write_bytes(guard_bytes)
    put('fixed-input.json',{'source_sha':SOURCE,'worktree_head':head,
        'source_vs_head_diff_for_selection':drift,'selection':fixed,
        'selection_note':'model-only headless driver: no scene/texture is loaded, so assets/tests are not part of the input',
        'files':inputs,'guard_sha256':hashlib.sha256(guard_bytes).hexdigest(),
        'engine_path':str(GODOT),'engine_sha256':sha(GODOT),
        'driver_and_wrapper_sha':'recorded per run in <label>-argv.json'})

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
    canary.write_text('FT05 profile self-owned HOME boundary canary\n')
    before = {'sha256':sha(canary),'mtime_ns':canary.stat().st_mtime_ns}
    code = 'import pathlib,sys; p=pathlib.Path(sys.argv[1]); denied=[]\nfor mode in ["r","w"]:\n try:\n  with p.open(mode) as f: f.read() if mode=="r" else f.write("bad")\n except PermissionError: denied.append(mode)\nprint(denied); assert denied==["r","w"]'
    argv = ['/usr/bin/sandbox-exec','-f',str(E/'home-and-default-protection.sb'),'/usr/bin/python3','-I','-c',code,str(canary)]
    r = subprocess.run(argv,cwd=E,capture_output=True,text=True,timeout=15)
    after = {'sha256':sha(canary),'mtime_ns':canary.stat().st_mtime_ns}
    put('home-canary.json',{'argv':argv,'exit':r.returncode,'stdout':r.stdout,'stderr':r.stderr,'before':before,'after':after,'unchanged':before==after})
    assert r.returncode == 0 and before == after
    print('prepare PASS: fixed input + HOME read/write canary; no engine launched')
elif MODE == 'parse' or MODE in SCENARIOS:
    label = MODE+('-'+sys.argv[2] if len(sys.argv) > 2 else '')
    assert not (E/(label+'-result.json')).exists(), 'Preserve prior result; do not overwrite'
    (E/label).mkdir(exist_ok=False)
    gate(label)
    before = metadata(defaults)
    put(label+'-default-before.json',before)
    limit = 120 if MODE == 'parse' else WATCHDOG_S
    timing = {}
    driver_sha = sha(DRIVER)
    def spawn(argv):
        actual = ['/usr/bin/sandbox-exec','-f',str(E/'home-and-default-protection.sb')]+argv
        put(label+'-argv.json',{'guard_argv':argv,'actual_argv':actual,'cwd':str(SNAP),'watchdog_s':limit,
            'driver_sha256':driver_sha,'wrapper_sha256':sha(Path(__file__).resolve())})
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
    engine = ['--headless','--path',str(SNAP)]+(['--check-only'] if MODE == 'parse' else [])+['--script',str(DRIVER)]
    game = [] if MODE == 'parse' else ['--scenario='+MODE,'--out='+str(E/label/'result.json')]
    status,result = guard.run(str(GODOT),str(E/label/'save'),defaults,engine+['++']+game,spawn)
    after = metadata(defaults)
    put(label+'-default-after.json',after)
    put(label+'-default-comparison.json',{'metadata_identical':before==after,'contents_read':False})
    gate('after-'+label)
    manifest = json.loads((E/'fixed-input.json').read_text())
    changed = [m['path'] for m in manifest['files'] if sha(SNAP/m['path']) != m['sha256']]
    if sha(DRIVER) != driver_sha: changed.append(str(DRIVER))
    put(label+'-input-integrity.json',{'changed_files':changed,'unchanged':not changed})
    err = (E/(label+'-stderr.txt')).read_text()
    engine_ok = status == 'SPAWNED' and result[1] == 0 and not timing.get('watchdog_fired') \
        and not re.search(r'SCRIPT ERROR|ERROR:|Parse Error',err)
    ok = engine_ok and before == after and not changed
    rec = None
    if MODE != 'parse':
        rf = E/label/'result.json'
        rec = json.loads(rf.read_text()) if rf.exists() else None
        ok = ok and rec is not None and rec.get('complete',False) and rec.get('all_ok',False) \
            and not rec['validation_errors']
    put(label+'-result.json',{'pass':ok,'complete':bool(rec and rec.get('complete')),
        'status':'PASS' if ok else ('INCOMPLETE (watchdog)' if timing.get('watchdog_fired') else 'FAIL; STOP'),
        'guard_status':status,'engine_ok':engine_ok,'defaults_identical':before==after,
        'input_unchanged':not changed,**timing})
    print(label,'PASS' if ok else 'NOT PASS; STOP',timing,err[-3000:])
    sys.exit(0 if ok else 1)
else:
    raise SystemExit('unknown mode')
