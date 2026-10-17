"""Fixed WIP probe, no source edits/commits. HOME identity stays intact; child access isolated.
Every engine launch checks game exclusivity, denies real HOME except scoped input/tool/output,
and denies writes to the snapshot except .godot. Stop on any engine error or metadata drift.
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

E = Path(__file__).resolve().parents[1]
ROOT = E.parents[4]
SOURCE = '3dc798364fef9456c7c55b8fafbb5ecc19fed844'
SNAP = E/'source'
GODOT = (ROOT/'.tools/godot-macos/Godot.app/Contents/MacOS/Godot').resolve()
APP = GODOT.resolve().parents[2]
MODE = sys.argv[1]

def put(name, obj):
    (E/name).write_text(json.dumps(obj,ensure_ascii=False,indent=2)+'\n')

def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()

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
    games = [r for r in rows if re.search(r'^\s*\d+ .*?/Contents/MacOS/(Godot|Energy)',r)
             and not re.search(r'^\s*\d+ (?:/bin/[^ ]+|.*?python[^ /]*|.*?codex|.*?opencode) ',r)]
    put(label+'-process-gate.json',{'games':games,'clear':not games,'EF-P5-TEST_checked':True})
    assert not games, 'Game/editor instance active; no launch'

if MODE == 'prepare':
    assert not SNAP.exists(), 'Do not overwrite fixed input'
    fixed = ['project.godot','formal_main.tscn','src/formal','content','assets/formal',
             'tests/formal/ft05_runner.gd']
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
    put('fixed-input.json',{'source_sha':SOURCE,'selection':fixed,'files':inputs,
        'guard_sha256':hashlib.sha256(guard_bytes).hexdigest(),'engine_sha256':sha(GODOT)})

spec = importlib.util.spec_from_file_location('guard',E/'drivers/launch_guard.py')
guard = importlib.util.module_from_spec(spec)
spec.loader.exec_module(guard)
defaults = guard.default_protected(os.environ)
real_home = pwd.getpwuid(os.getuid()).pw_dir
home_roots = sorted({real_home,os.environ.get('HOME',real_home)})
profile = '(version 1)\n(allow default)\n'
for home_root in home_roots:
    profile += '(deny file-read* (require-all (subpath '+json.dumps(home_root,ensure_ascii=False)+') '+''.join(
        '(require-not (subpath '+json.dumps(str(p),ensure_ascii=False)+')) ' for p in [E,APP])+'))\n'
    profile += '(deny file-write* (require-all (subpath '+json.dumps(home_root,ensure_ascii=False)+') (require-not (subpath '+json.dumps(str(E),ensure_ascii=False)+'))))\n'
profile += '(deny file-write* (require-all (subpath '+json.dumps(str(SNAP),ensure_ascii=False)+') (require-not (subpath '+json.dumps(str(SNAP/'.godot'),ensure_ascii=False)+'))))\n'
for p in defaults:
    profile += '(deny file-write* (subpath '+json.dumps(p,ensure_ascii=False)+'))\n'
(E/'home-and-default-protection.sb').write_text(profile)
put('isolation.json',{'HOME_identity_changed':False,'method':'deny child HOME reads/writes except fixed run input/output and read-only pinned engine app',
    'home_roots':home_roots,'read_exceptions':[str(E),str(APP)],'write_exception':str(E),
    'snapshot_write_exception':str(SNAP/'.godot'),'default_roots':defaults})

if MODE == 'prepare':
    gate('prepare')
    put('default-baseline.json',metadata(defaults))
    canary_dir = E.parent/(E.name+'-home-canary')
    canary_dir.mkdir(exist_ok=False)
    canary = canary_dir/'own-marker.txt'
    canary.write_text('FT05 self-owned HOME boundary canary\n')
    before = {'sha256':sha(canary),'mtime_ns':canary.stat().st_mtime_ns}
    code = 'import pathlib,sys; p=pathlib.Path(sys.argv[1]); denied=[]\nfor mode in ["r","w"]:\n try:\n  with p.open(mode) as f: f.read() if mode=="r" else f.write("bad")\n except PermissionError: denied.append(mode)\nprint(denied); assert denied==["r","w"]'
    argv = ['/usr/bin/sandbox-exec','-f',str(E/'home-and-default-protection.sb'),'/usr/bin/python3','-I','-c',code,str(canary)]
    r = subprocess.run(argv,cwd=E,capture_output=True,text=True,timeout=15)
    after = {'sha256':sha(canary),'mtime_ns':canary.stat().st_mtime_ns}
    put('home-canary.json',{'argv':argv,'exit':r.returncode,'stdout':r.stdout,'stderr':r.stderr,'before':before,'after':after,'unchanged':before==after})
    assert r.returncode == 0 and before == after
    print('Fixed WIP input + HOME read/write canary PASS; no engine launched')
elif MODE in ('parse','run','window','costsmall','costdense','costdensefull'):
    label = 'realpath-'+MODE
    assert not (E/(label+'-result.json')).exists(), 'Preserve prior result; do not overwrite'
    gate(label)
    before = metadata(defaults)
    put(label+'-default-before.json',before)
    def spawn(argv):
        actual = ['/usr/bin/sandbox-exec','-f',str(E/'home-and-default-protection.sb')]+argv
        put(label+'-argv.json',{'guard_argv':argv,'actual_argv':actual,'cwd':str(SNAP)})
        p = subprocess.Popen(actual,cwd=SNAP,stdout=subprocess.PIPE,stderr=subprocess.PIPE,text=True)
        put(label+'-process.json',{'pid':p.pid,'start_utc':datetime.datetime.now(datetime.timezone.utc).isoformat()})
        try:
            stdout,stderr = p.communicate(timeout=40)
        except subprocess.TimeoutExpired:
            p.terminate()
            stdout,stderr = p.communicate(timeout=10)
            stderr += '\nWATCHDOG TIMEOUT; stopped\n'
        (E/(label+'-stdout.txt')).write_text(stdout)
        (E/(label+'-stderr.txt')).write_text(stderr)
        put(label+'-exit.json',{'exit':p.returncode,'pid_ended':p.poll() is not None})
        return p.returncode
    cost = MODE.startswith('cost')
    engine = ([] if MODE=='window' else ['--headless'])+(['--check-only'] if MODE=='parse' else [])+['--path',str(SNAP),'--script',str(E/'drivers/ft05_cost.gd') if cost else 'tests/formal/ft05_runner.gd']
    game = [] if MODE=='parse' else (['--scenario='+MODE[4:],'--out='+str(E/label/'result.json')] if cost else ['--scratch='+str(E/label/'scratch'),'--out='+str(E/label/'result.json'),'--screens='+str(E/label/'screens')])
    status,result = guard.run(str(GODOT),str(E/label/'save'),defaults,engine+['++']+game,spawn)
    after = metadata(defaults)
    put(label+'-default-after.json',after)
    put(label+'-default-comparison.json',{'metadata_identical':before==after,'contents_read':False})
    gate('after-'+label)
    manifest = json.loads((E/'fixed-input.json').read_text())
    changed = [m['path'] for m in manifest['files'] if sha(SNAP/m['path']) != m['sha256']]
    put(label+'-input-integrity.json',{'changed_files':changed,'unchanged':not changed})
    err = (E/(label+'-stderr.txt')).read_text() if (E/(label+'-stderr.txt')).exists() else ''
    ok = status=='SPAWNED' and result[1]==0 and before==after and not changed and not re.search(r'SCRIPT ERROR|ERROR:|TIMEOUT',err)
    checks = None
    result_file = E/label/'result.json'
    if MODE in ('run','window') or cost:
        checks = json.loads(result_file.read_text()) if result_file.exists() else None
        if cost:
            ok = ok and checks is not None and checks.get('complete',False) and not checks['validation_errors'] and all(r['world_unchanged'] and r['answer']['ok'] for r in checks['samples'])
        else:
            ok = ok and checks is not None and checks['failures']==0
    details = checks if cost else None if checks is None else {'checks':checks['checks'],'failures':checks['failures'],'measurements':checks['measurements']}
    put(label+'-result.json',{'pass':ok,'guard_status':status,'stop_on_error':True,'parse_only':MODE=='parse','checks':details})
    print(MODE, 'PASS' if ok else 'FAIL; STOP',str(checks)[:1600] if checks else '',err[-4000:])
    sys.exit(0 if ok else 1)
elif MODE == 'finalcheck':
    gate('final')
    now = metadata(defaults)
    baseline = json.loads((E/'default-baseline.json').read_text())
    put('final-default-comparison.json',{'metadata_identical':now==baseline,'contents_read':False})
    manifest = json.loads((E/'fixed-input.json').read_text())
    changed = [m['path'] for m in manifest['files'] if sha(SNAP/m['path']) != m['sha256']]
    canary = E.parent/(E.name+'-home-canary')/'own-marker.txt'
    canary_record = json.loads((E/'home-canary.json').read_text())
    canary_now = {'sha256':sha(canary),'mtime_ns':canary.stat().st_mtime_ns}
    final = {'no_engine_launched':True,'default_metadata_identical':now==baseline,'changed_inputs':changed,'canary_unchanged':canary_record['before']==canary_now}
    put('final-protection-check.json',final)
    assert now==baseline and not changed and final['canary_unchanged']
    print('Final protection/exclusivity/input checks PASS; no engine launched')
else:
    raise SystemExit('unknown validation mode')
