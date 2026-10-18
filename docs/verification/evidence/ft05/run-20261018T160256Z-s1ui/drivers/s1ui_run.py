"""FT05-IR-02 S1 UI (#132) evidence wrapper: P-3 evaluation progress text and queued command texts
in formal_main / layout_dialog (ft05_s1_ui_runner U1-U5) and the UI / Session regressions, all on the
committed HEAD. Same as ft05/run-20261018T142614Z-s1job/drivers/s1job_run.py (itself adapted from
ft07/run-20261018T084124Z-s9/drivers/s9_run.py) with the s1ui runner added and the canary text changed.
Run with python3 -B (no __pycache__).

prepare        git archive HEAD (the selection FIXED), NO overlay: every tracked file under src/formal,
               tests/formal and content asserted byte-equal to HEAD; texture cache bound by source MD5;
               FT-02 launch guard from 3dc7983 (sha asserted); one game sandbox profile; HOME read/write
               canary; default-dir and watched OS path metadata baseline; product tree == HEAD and no
               untracked non-.uid product file; V03 read-only inputs (0444, write-denied in the
               sandbox) from the HEAD blobs of run-20261016T161744Z-v03/inputs, hash-checked. No engine.
run LABEL KEY [args]
               process gate, sandboxed real-path engine via guard.run, WATCHDOG_S watchdog, default-dir
               metadata compare (contents never read), snapshot integrity, STOP on any engine error line
               not declared for that runner or on a failed check. args go to the runner after ++
               (v03 always gets --inputs=<run>/inputs). KNOWN_FAIL ft03ui as S9.
final          snapshot integrity, process gate, default-dir and watched OS path metadata vs the baseline,
               HOME canary again, every *-result.json PASS.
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
REF_SOURCE = '3dc798364fef9456c7c55b8fafbb5ecc19fed844'
GUARD_SHA = '9c969b4d8b3f172983a495453d1e9e3cdc33f19b23e3844b706996b083d09330'
SNAP = E/'source'
GODOT = (ROOT/'.tools/godot-macos/Godot.app/Contents/MacOS/Godot').resolve()
ENGINE_APP = GODOT.parents[2]
PY = '/usr/bin/python3'
RUNNERS = {'s1ui':'tests/formal/ft05_s1_ui_runner.gd',
           's1job':'tests/formal/ft05_s1_job_runner.gd','s1sess':'tests/formal/ft05_s1_session_runner.gd',
           'ft05':'tests/formal/ft05_runner.gd','ft04s':'tests/formal/ft04_session_runner.gd',
           'ft07s':'tests/formal/ft07_session_runner.gd','ft07ui':'tests/formal/ft07_ui_runner.gd',
           'ft03ui':'tests/formal/ft03_ui_runner.gd','ft03m':'tests/formal/ft03_model_runner.gd',
           'm1':'tests/formal/m1_runner.gd','m1fb':'tests/formal/m1_feedback_runner.gd',
           'v09':'tests/formal/ft05_v09_runner.gd','v03':'tests/formal/ft05_v03_runner.gd',
           'b04':'tests/formal/ft09_b04_runner.gd'}
SCRATCH_OUT = {'s1ui','s1job','s1sess','ft07ui','ft03ui','v09','b04'}
# V03 inputs: the committed read-only copies of run-20261016T161744Z-v03 (archived M1 generations and
# real demo saves), taken from the HEAD blobs, hash-checked against that run's inputs/manifest.json.
INPUTS = E/'inputs'
V03_INPUTS = 'docs/verification/evidence/ft05/run-20261016T161744Z-v03/inputs'
FT03M_STDERR = "ERROR: Parse JSON failed. Error at line 0: Expected 'true', 'false', or 'null', got 'not'"
ALLOWED_STDERR = {'ft03m':[FT03M_STDERR]}
# Declared pre-existing failure, unchanged since HEAD 2c525a4 (FT-07 S5-S9): ft03_ui_runner.gd:840 expects
# the catch-up notice to begin with "离线补算 200 秒"; since 6a6f80c (M1) formal_main.gd writes "离线经营结果已保存：…".
KNOWN_FAIL = {'ft03ui':['FT-04 R2 UI catch-up done: ready, t=203, report notice']}
FIXED = ['project.godot','formal_main.tscn','src/formal','content','assets/formal','tests/formal']
PRODUCT = ['src/formal','assets/formal','content','project.godot','export_presets.cfg','formal_main.tscn']
# The heaviest V09 job case (fixture a: 3 ticks x (reference + 3 budgets) x cache on / off) took ~500 s
# beside other engines in the worktree trial; one engine at a time here, 1800 s leaves room.
WATCHDOG_S = 1800
GAME_SB = E/'game-sandbox.sb'
BUNDLE = 'org.energylab.energyfactory.formaltest'
MODE = sys.argv[1]

def put(name, obj):
    p = E/name
    p.parent.mkdir(parents=True,exist_ok=True)
    p.write_text(json.dumps(obj,ensure_ascii=False,indent=2)+'\n')

def sha(p):
    h = hashlib.sha256()
    with open(p,'rb') as f:
        for chunk in iter(lambda:f.read(1048576),b''):
            h.update(chunk)
    return h.hexdigest()

def now():
    return datetime.datetime.now(datetime.timezone.utc).isoformat()

def git(*a, text=True):
    return subprocess.check_output(['git',*a],cwd=ROOT,text=text)

def metadata(paths):
    # lstat only; contents are never read.
    data = {}
    for name in paths:
        p = Path(name)
        data[name] = None if not os.path.lexists(p) else {
            str(f.relative_to(p)):dict(mode=(s:=f.lstat()).st_mode,size=s.st_size,
                mtime_ns=s.st_mtime_ns,inode=s.st_ino,nlink=s.st_nlink)
            for f in [p]+(sorted(p.rglob('*')) if p.is_dir() and not p.is_symlink() else [])}
    return data

def games():
    rows = subprocess.check_output(['ps','-axo','pid=,command='],text=True).splitlines()
    return [r for r in rows if re.search(r'/Contents/MacOS/(Godot|Energy)|EF-P5-TEST',r)
            and not re.search(r'^\s*\d+ (?:/bin/[^ ]+|.*?python[^ /]*|.*?codex|.*?opencode|.*?claude) ',r)]

def gate(label):
    g = games()
    load = subprocess.check_output(['sysctl','-n','vm.loadavg'],text=True).strip()
    top = subprocess.check_output(['ps','-Ao','pid=,pcpu=,comm=','-r'],text=True).splitlines()[:8]
    put(label+'-process-gate.json',{'utc':now(),'games':g,'clear':not g,
        'pattern':'/Contents/MacOS/(Godot|Energy)|EF-P5-TEST','loadavg':load,'top_cpu':[r.strip() for r in top]})
    assert not g, 'Game/editor instance active; no launch'

def product_state(source):
    diff = subprocess.run(['git','diff','--name-only',source,'--']+PRODUCT,cwd=ROOT,capture_output=True,text=True).stdout.split()
    untracked = git('status','--porcelain','--untracked-files=all','--',*PRODUCT).splitlines()
    return {'diff_vs_source':diff,'untracked':untracked,
            'untracked_non_uid':[u for u in untracked if not u.endswith('.uid')]}

def input_rows():
    man = json.loads((INPUTS/'manifest.json').read_text())
    return [('m1/'+n,r['sha256']) for n,r in man['m1'].items()]+[('demo/'+k+'-save.json',r['sha256']) for k,r in man['demo'].items()]

def inputs_check():
    changed = [rel for rel,h in input_rows() if sha(INPUTS/rel) != h or (INPUTS/rel).stat().st_mode & 0o222]
    return {'changed_or_writable':changed,'unchanged':not changed,'files':len(input_rows())}

def load_guard():
    spec = importlib.util.spec_from_file_location('guard',E/'drivers/launch_guard.py')
    g = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(g)
    return g

CACHED = ['*.svg.import','*.png.import']
CACHE_FROM = [ROOT/'.godot/imported',
              ROOT/'docs/verification/evidence/ft09/run-20261017T100308Z-artB/source-after/.godot/imported',
              ROOT/'docs/verification/evidence/ft09/run-20261017T212338Z-artC/source-after/.godot/imported',
              ROOT/'docs/verification/evidence/ft09/run-20261018T042954Z-artD/source-after/.godot/imported']

def bind(imp):
    m = re.search(r'path="res://(\.godot/imported/[^"]+\.ctex)"',imp.read_text())
    assert m, imp
    src = imp.with_suffix('')
    src_md5 = hashlib.md5(src.read_bytes()).hexdigest()
    name = Path(m.group(1)).name
    for d in CACHE_FROM:
        cache,md5f = d/name,(d/name).with_suffix('.md5')
        rec = re.search(r'source_md5="([0-9a-f]+)"',md5f.read_text()) if cache.exists() and md5f.exists() else None
        if rec and rec.group(1) == src_md5:
            break
    else:
        raise AssertionError(('no cache matches source',src))
    imported = SNAP/'.godot/imported'
    shutil.copyfile(cache,imported/cache.name)
    shutil.copyfile(md5f,imported/md5f.name)
    return {'source':str(src.relative_to(SNAP)),'source_sha256':sha(src),'cache':m.group(1),'from':str(d),
        'cache_sha256':sha(imported/cache.name),'source_md5_matches':True}

real_home = pwd.getpwuid(os.getuid()).pw_dir
home_roots = sorted({real_home,os.environ.get('HOME',real_home)})
WATCH = [real_home+'/Library/Saved Application State/'+BUNDLE+'.savedState',
         real_home+'/Library/Preferences/'+BUNDLE+'.plist']

def canary_check(profile, label):
    canary = E.parent/(E.name+'-home-canary')/'own-marker.txt'
    before = {'sha256':sha(canary),'mtime_ns':canary.stat().st_mtime_ns}
    code = 'import pathlib,sys; p=pathlib.Path(sys.argv[1]); denied=[]\nfor mode in ["r","w"]:\n try:\n  with p.open(mode) as f: f.read() if mode=="r" else f.write("bad")\n except PermissionError: denied.append(mode)\nprint(denied); assert denied==["r","w"]'
    argv = ['/usr/bin/sandbox-exec','-f',str(profile),PY,'-I','-c',code,str(canary)]
    r = subprocess.run(argv,cwd=E,capture_output=True,text=True,timeout=15)
    after = {'sha256':sha(canary),'mtime_ns':canary.stat().st_mtime_ns}
    rec = {'argv':argv,'exit':r.returncode,'stdout':r.stdout,'stderr':r.stderr,'before':before,'after':after,
           'unchanged':before == after,'pass':r.returncode == 0 and before == after}
    put(label,rec)
    return rec

if MODE == 'prepare':
    assert not SNAP.exists() and not INPUTS.exists() and not (E/'fixed-input.json').exists(), 'Do not overwrite fixed input'
    head = git('rev-parse','HEAD').strip()
    st = product_state(head)
    assert not st['diff_vs_source'] and not st['untracked_non_uid'], st
    INPUTS.mkdir()
    (INPUTS/'manifest.json').write_bytes(git('show',head+':'+V03_INPUTS+'/manifest.json',text=False))
    for rel,h in input_rows():
        data = git('show',head+':'+V03_INPUTS+'/'+rel,text=False)
        assert hashlib.sha256(data).hexdigest() == h, rel
        (INPUTS/rel).parent.mkdir(exist_ok=True)
        (INPUTS/rel).write_bytes(data)
    for f in [INPUTS/'manifest.json']+[INPUTS/rel for rel,_ in input_rows()]:
        f.chmod(0o444)
    assert inputs_check()['unchanged']
    archive = subprocess.check_output(['git','archive',head,'--']+FIXED,cwd=ROOT)
    SNAP.mkdir()
    with tarfile.open(fileobj=io.BytesIO(archive)) as tar:
        for m in tar.getmembers():
            assert not m.issym() and not m.islnk() and '..' not in Path(m.name).parts
            target = SNAP/m.name
            if m.isdir(): target.mkdir(parents=True,exist_ok=True)
            elif m.isfile():
                target.parent.mkdir(parents=True,exist_ok=True)
                target.write_bytes(tar.extractfile(m).read())
    head_equal = git('ls-files','--','src/formal','tests/formal','content').splitlines()
    for rel in head_equal:
        assert (SNAP/rel).read_bytes() == git('show','HEAD:'+rel,text=False), rel+' must stay the HEAD copy'
    for rel in RUNNERS.values():
        assert rel in head_equal, rel+' must be committed'
    files = [{'path':str(f.relative_to(SNAP)),'sha256':sha(f),'bytes':f.stat().st_size}
             for f in sorted(SNAP.rglob('*')) if f.is_file()]
    (SNAP/'.godot/imported').mkdir(parents=True)
    binding = [bind(imp) for pat in CACHED for imp in sorted(SNAP.rglob(pat))]
    put('import-cache-binding.json',{'method':'copy only the texture cache whose .md5 source_md5 equals the snapshot source; no script cache',
        'from':[str(d) for d in CACHE_FROM],'patterns':CACHED,'engine_sha256':sha(GODOT),'count':len(binding),'files':binding})
    guard_bytes = git('show',REF_SOURCE+':docs/ft02/ft02_launch_guard.py',text=False)
    assert hashlib.sha256(guard_bytes).hexdigest() == GUARD_SHA == sha(ROOT/'docs/ft02/ft02_launch_guard.py')
    (E/'drivers/launch_guard.py').write_bytes(guard_bytes)
    host = {'model':subprocess.check_output(['sysctl','-n','hw.model'],text=True).strip(),
            'ncpu':subprocess.check_output(['sysctl','-n','hw.ncpu'],text=True).strip(),
            'memsize':subprocess.check_output(['sysctl','-n','hw.memsize'],text=True).strip(),
            'os':subprocess.check_output(['sw_vers','-productVersion'],text=True).strip()}
    put('fixed-input.json',{'snapshot_commit':head,'selection':FIXED,'reference_source':REF_SOURCE,
        'product_paths':PRODUCT,'product_state':st,
        'product_files':[{'path':l.split('\t')[1],'blob':l.split()[2]} for l in git('ls-tree','-r',head,'--',*PRODUCT).splitlines()],
        'overlay':None,'equal_to_head':head_equal,'runners':RUNNERS,'files':files,'host':host,'guard_sha256':GUARD_SHA,
        'v03_inputs':{'from':V03_INPUTS,'at':head,'to':'inputs','check':inputs_check()},
        'engine_path':str(GODOT),'engine_sha256':sha(GODOT)})
    guard = load_guard()
    defaults = guard.default_protected(os.environ)
    profile = '(version 1)\n(allow default)\n'
    for home_root in home_roots:
        profile += '(deny file-read* (require-all (subpath '+json.dumps(home_root,ensure_ascii=False)+') '+''.join(
            '(require-not (subpath '+json.dumps(str(p),ensure_ascii=False)+')) ' for p in [E,ENGINE_APP])+'))\n'
        profile += '(deny file-write* (require-all (subpath '+json.dumps(home_root,ensure_ascii=False)+') (require-not (subpath '+json.dumps(str(E),ensure_ascii=False)+'))))\n'
    profile += '(deny file-write* (require-all (subpath '+json.dumps(str(SNAP),ensure_ascii=False)+') (require-not (subpath '+json.dumps(str(SNAP/'.godot'),ensure_ascii=False)+'))))\n'
    profile += '(deny file-write* (subpath '+json.dumps(str(INPUTS),ensure_ascii=False)+'))\n'
    for p in defaults:
        profile += '(deny file-write* (subpath '+json.dumps(p,ensure_ascii=False)+'))\n'
    GAME_SB.write_text(profile)
    put('isolation.json',{'HOME_identity_changed':False,
        'game_runs':'sandbox-exec game-sandbox.sb: deny child HOME reads except this run dir and the pinned engine app; deny HOME writes except this run dir; deny writes to the snapshot except .godot and to both default save roots',
        'home_roots':home_roots,'read_exceptions':[str(E),str(ENGINE_APP)],'write_exception':str(E),
        'snapshot_write_exception':str(SNAP/'.godot'),'write_denied_inputs':str(INPUTS),'default_roots':defaults,'watched_os_paths':WATCH,
        'default_dir_check':'metadata only (mode/size/mtime/inode/nlink), contents never read'})
    gate('prepare')
    put('default-baseline.json',metadata(defaults))
    put('watched-baseline.json',metadata(WATCH))
    canary_dir = E.parent/(E.name+'-home-canary')
    canary_dir.mkdir(exist_ok=False)
    (canary_dir/'own-marker.txt').write_text('FT05-IR-02 S1 UI (#132) self-owned HOME boundary canary\n')
    rec = canary_check(GAME_SB,'home-canary.json')
    assert rec['pass'], rec
    print('prepare PASS: HEAD %s snapshot, no overlay, %d HEAD-equal, %d texture caches, guard %s, HOME canary; no engine'
          % (head[:7],len(head_equal),len(binding),GUARD_SHA[:8]))
    sys.exit(0)

manifest0 = json.loads((E/'fixed-input.json').read_text())
assert sha(E/'drivers/launch_guard.py') == GUARD_SHA
guard = load_guard()
defaults = guard.default_protected(os.environ)

def spawn_factory(label, sb, cwd, watchdog, extra_record):
    timing = {}
    def spawn(argv):
        actual = ['/usr/bin/sandbox-exec','-f',str(sb)]+argv
        put(label+'-argv.json',{'guard_argv':argv,'actual_argv':actual,'cwd':str(cwd),'watchdog_s':watchdog,
            'sandbox_profile':sb.name,'sandbox_profile_sha256':sha(sb),'guard_sha256':sha(E/'drivers/launch_guard.py'),
            'wrapper_sha256':sha(Path(__file__).resolve()),**extra_record})
        with open(E/(label+'-stdout.txt'),'w') as so, open(E/(label+'-stderr.txt'),'w') as se:
            t0 = time.monotonic()
            p = subprocess.Popen(actual,cwd=cwd,stdout=so,stderr=se,text=True)
            put(label+'-process.json',{'pid':p.pid,'start_utc':now()})
            try:
                p.wait(timeout=watchdog)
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
    return spawn, timing

def stderr_errors(label, allowed=()):
    err = (E/(label+'-stderr.txt')).read_text()
    errors = [l for l in err.splitlines() if re.search(r'SCRIPT ERROR|ERROR:|Parse Error',l)]
    return errors, [l for l in errors if l not in allowed], err

def integrity(label):
    changed = [m['path'] for m in manifest0['files'] if sha(SNAP/m['path']) != m['sha256']]
    ic = inputs_check()
    put(label+'-input-integrity.json',{'changed_files':changed,'unchanged':not changed,'inputs':ic})
    return changed+['inputs/'+r for r in ic['changed_or_writable']]

def finish_result(label, key, status, result, timing, before, wbefore, changed, out, declared=None, allowed=()):
    after = metadata(defaults)
    put(label+'-default-after.json',after)
    put(label+'-default-comparison.json',{'metadata_identical':before == after,'contents_read':False,
        'watched_os_paths_identical':metadata(WATCH) == wbefore})
    errors,unexpected,err = stderr_errors(label,allowed)
    clean = status == 'SPAWNED' and not timing.get('watchdog_fired') and not unexpected
    engine_ok = clean and result[1] == (1 if declared else 0)
    ok = engine_ok and before == after and not changed
    rf = out/'result.json'
    rec = json.loads(rf.read_text()) if rf.exists() else None
    summary = {'stderr_error_lines':errors,'stderr_allowed':list(allowed),'stderr_unexpected':unexpected,
        'checks':rec and rec['checks'],'failures':rec and rec['failures'],
        'failed':[str(r.get('id',r.get('case','')))+' '+r['name'] for r in rec['results'] if not r['ok']] if rec else None}
    if declared:
        summary['declared_failures'] = declared
        ok = ok and rec is not None and rec['checks'] > 0 and summary['failed'] == declared
    else:
        ok = ok and rec is not None and rec['failures'] == 0 and rec['checks'] > 0
    verdict = ('PASS (declared pre-existing failure only)' if declared else 'PASS') if ok else \
        ('INCOMPLETE (watchdog)' if timing.get('watchdog_fired') else 'FAIL; STOP')
    put(label+'-result.json',{'pass':ok,'status':verdict,'runner':key,'guard_status':status,'engine_ok':engine_ok,
        'defaults_identical':before == after,'input_unchanged':not changed,**summary,**timing})
    short = {k:summary.get(k) for k in ('checks','failures','stderr_unexpected')}
    short['failed'] = (summary.get('failed') or [])[:20]
    print(label,verdict,timing,short,err[-1200:])
    sys.exit(0 if ok else 1)

if MODE == 'run':
    label,key,extra = sys.argv[2],sys.argv[3],sys.argv[4:]
    runner = RUNNERS[key]
    if key == 'v03':
        extra = ['--inputs='+str(INPUTS)]+extra
    assert not (E/(label+'-result.json')).exists(), 'Preserve prior result; do not overwrite'
    (E/label).mkdir(exist_ok=False)
    gate(label)
    before = metadata(defaults)
    wbefore = metadata(WATCH)
    put(label+'-default-before.json',before)
    spawn,timing = spawn_factory(label,GAME_SB,SNAP,WATCHDOG_S,{'runner':runner,'runner_sha256':sha(SNAP/runner),'runner_args':extra})
    engine = ['--headless','--path',str(SNAP),'--script',runner]
    out = E/label
    (out/'scratch').mkdir()
    game = ['--scratch='+str(out/'scratch'),'--out='+str(out/'result.json')]
    if key not in SCRATCH_OUT:
        game.append('--screens='+str(out/'screens'))
    status,result = guard.run(str(GODOT),str(out/'save'),defaults,engine+['++']+game+extra,spawn)
    gate('after-'+label)
    changed = integrity(label)
    finish_result(label,key,status,result,timing,before,wbefore,changed,out,
        KNOWN_FAIL.get(key),ALLOWED_STDERR.get(key,[]))

elif MODE == 'final':
    gate('final')
    changed = integrity('final')
    base = json.loads((E/'default-baseline.json').read_text())
    wbase = json.loads((E/'watched-baseline.json').read_text())
    d_ok = metadata(defaults) == base
    w_ok = metadata(WATCH) == wbase
    rec = canary_check(GAME_SB,'final-home-canary.json')
    results = sorted(p.name for p in E.glob('*-result.json'))
    passes = {n:json.loads((E/n).read_text())['status'] for n in results}
    ok = not changed and d_ok and w_ok and rec['pass'] and all(v.startswith('PASS') for v in passes.values())
    put('final-integrity.json',{'pass':ok,'input_unchanged':not changed,'changed_files':changed,
        'defaults_identical_to_baseline':d_ok,'watched_os_paths_identical_to_baseline':w_ok,
        'home_canary_pass':rec['pass'],'results':passes})
    print('final','PASS' if ok else 'FAIL',passes)
    sys.exit(0 if ok else 1)
else:
    raise SystemExit('unknown mode')
