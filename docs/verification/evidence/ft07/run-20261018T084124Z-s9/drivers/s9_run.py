"""FT-07 S9 wrapper: one affected regression on the fixed new version, the F group (F01 fixed package,
F02 launch guard, F03 stand-in negatives, F04 layout scale measurement) and the Mac package evidence.
Adapted from ft07/run-20261018T070840Z-s8/drivers/ft07_run.py (snapshot, overlay, gates, isolation,
evidence layout) and ft05/run-20261017T042000Z-ir04/drivers/ir04_run.py (export / pck reader / manifest /
package runs / final). Run with python3 -B (no __pycache__).

prepare        git archive HEAD (the selection FIXED), overlay the one new test file
               tests/formal/ft07_perf_runner.gd (F04, measure only), assert every other tracked file under
               src/formal, tests/formal and content byte-equal to HEAD, texture cache bound by source MD5,
               FT-02 launch guard from 3dc7983 (sha asserted), one game sandbox profile and the export
               profile, HOME read/write canary, default-dir and watched OS path metadata baseline; product
               tree == HEAD and no untracked non-.uid product file. No engine.
cases          the A01 Python exact reference on the snapshot content (as S8), for the ft07 model runner.
parse KEY | run LABEL KEY [args]
               snapshot runs as S8: process gate, sandboxed real-path engine via guard.run, 600 s watchdog,
               default-dir metadata compare (contents never read), snapshot integrity, STOP on any engine
               error line not declared for that runner or on a failed check. KNOWN_FAIL ft03ui as S8.
               A driver-only flag --render (never passed to the game) drops --headless (real renderer).
export         the M1 / FT-05 fixed-package procedure: pinned editor engine, --headless --path <worktree>
               --export-debug macOS <ZIP>, through guard.run; ZIP must be absent; product tree == HEAD
               before and after; deny writes to both default roots.
manifest       pck members (MD5-verified), scripts == HEAD src/formal/*.gd, content == HEAD blobs, every
               HEAD art source under assets/formal has its .import member, no forbidden members, member
               delta vs the FT-05 IR-04 pack, Info.plist, codesign --verify, app member hashes, ZIP sha256.
pack LABEL KIND [args]
               KIND startup: the exported template binary, --headless --quit-after 8, fresh verification dir.
               KIND perf: the pinned editor engine on the pack (--main-pack PCK) with the perf runner copy
               drivers/ft07_perf_runner.gd (asserted equal to the overlay), --render as above.
f02            every *-argv.json of this run: argv made by the guard (one --log-file = <vdir>/godot.log,
               one --verification-dir = the same canonical dir, after ++), sandbox prefix; the guard
               self-test (python3 -I launch_guard.py selftest, sandboxed, temp dirs only, never spawns).
f03            stand-in negatives on a temp tree (guard.fixture: stand-in default roots U / P4 and links),
               every case through guard.run with the pinned engine and a real (sandboxed) spawn: each
               negative must REJECT with no spawn call, no new Godot process and the stand-in tree
               unchanged (lstat only, contents never read); two controls must spawn and the engine log
               must land in the canonical dir. Canonical target changed: the driver wraps os.makedirs for
               one call so that a link is re-pointed between check 1 and check 2 (the guard file is not
               changed). HOME canary again, process gate around every case, the temp tree removed at the end.
final          product tree / ZIP / app members / snapshot integrity, process gate, default-dir and watched
               OS path metadata vs the baseline.
"""
from pathlib import Path
import datetime
import hashlib
import importlib.util
import io
import json
import os
import plistlib
import pwd
import re
import shutil
import struct
import subprocess
import sys
import tarfile
import tempfile
import time
import zipfile

E = Path(__file__).resolve().parents[1]
ROOT = E.parents[4]
REF_SOURCE = '3dc798364fef9456c7c55b8fafbb5ecc19fed844'
GUARD_SHA = '9c969b4d8b3f172983a495453d1e9e3cdc33f19b23e3844b706996b083d09330'
SNAP = E/'source'
GODOT = (ROOT/'.tools/godot-macos/Godot.app/Contents/MacOS/Godot').resolve()
ENGINE_APP = GODOT.parents[2]
TEMPLATE = (ROOT/'.tools/export-templates/templates/macos.zip').resolve()
PY = '/usr/bin/python3'
REF = 'tests/formal/ft07_a01_ref.py'
CONTENT = 'content/formal-f1-content-1.0.0'
PERF = 'tests/formal/ft07_perf_runner.gd'
RUNNERS = {'ft07ui':'tests/formal/ft07_ui_runner.gd','ft03ui':'tests/formal/ft03_ui_runner.gd',
           'ft07b':'tests/formal/ft07_store_runner.gd','ft07s':'tests/formal/ft07_session_runner.gd',
           'ft07':'tests/formal/ft07_model_runner.gd',
           'ft04s':'tests/formal/ft04_session_runner.gd','ft04m':'tests/formal/ft04_model_runner.gd',
           'ft03m':'tests/formal/ft03_model_runner.gd','ft05':'tests/formal/ft05_runner.gd',
           'm1':'tests/formal/m1_runner.gd','m1fb':'tests/formal/m1_feedback_runner.gd',
           'ft09b04':'tests/formal/ft09_b04_runner.gd','perf':PERF}
MODEL_ONLY = {'ft07'}
SCRATCH_OUT = {'ft07ui','ft03ui','ft07b','ft09b04','perf'}
FT03M_STDERR = "ERROR: Parse JSON failed. Error at line 0: Expected 'true', 'false', or 'null', got 'not'"
ALLOWED_STDERR = {'ft03m':[FT03M_STDERR]}
# Declared pre-existing failure, unchanged since HEAD 2c525a4 (S5-S8): ft03_ui_runner.gd:840 expects the
# catch-up notice to begin with "离线补算 200 秒"; since 6a6f80c (M1) formal_main.gd writes "离线经营结果已保存：…".
KNOWN_FAIL = {'ft03ui':['FT-04 R2 UI catch-up done: ready, t=203, report notice']}
FIXED = ['project.godot','formal_main.tscn','src/formal','content','assets/formal','tests/formal']
PRODUCT = ['src/formal','assets/formal','content','project.godot','export_presets.cfg','formal_main.tscn']
NEW = [PERF]
OVERLAYS = {rel:ROOT/rel for rel in NEW}
WATCHDOG_S = 600
GAME_SB = E/'game-sandbox.sb'
EXPORT_SB = E/'export-deny-default-writes.sb'
BUNDLE = 'org.energylab.energyfactory.formaltest'
FT05_MEMBERS = ROOT/'docs/verification/evidence/ft05/run-20261017T042000Z-ir04/package/pck-members.json'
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
    assert not SNAP.exists() and not (E/'fixed-input.json').exists(), 'Do not overwrite fixed input'
    head = git('rev-parse','HEAD').strip()
    st = product_state(head)
    assert not st['diff_vs_source'] and not st['untracked_non_uid'], st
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
    vdir = E/'drivers/under-test-v1'
    vdir.mkdir(parents=True)
    rows = []
    for rel,src in OVERLAYS.items():
        assert not (SNAP/rel).exists() and subprocess.run(['git','ls-files','--error-unmatch',rel],cwd=ROOT,capture_output=True).returncode != 0
        shutil.copyfile(src,SNAP/rel)
        shutil.copyfile(src,vdir/Path(rel).name)
        rows.append({'path':rel,'from':str(src),'tracked_at_head':False,'new_file':True,'overlay_sha256':sha(SNAP/rel),
                     'copy':str((vdir/Path(rel).name).relative_to(E))})
    head_equal = [p for p in git('ls-files','--','src/formal','tests/formal','content').splitlines() if p not in OVERLAYS]
    for rel in head_equal:
        assert (SNAP/rel).read_bytes() == git('show','HEAD:'+rel,text=False), rel+' must stay the HEAD copy'
    shutil.copyfile(ROOT/PERF,E/'drivers/ft07_perf_runner.gd')
    ov = {'version':1,'utc':now(),'files':rows,'equal_to_head':head_equal,
          'pack_copy':{'path':'drivers/ft07_perf_runner.gd','sha256':sha(E/'drivers/ft07_perf_runner.gd')}}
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
    unz = ROOT/'builds/formal-f1'/head/'macos/unzipped'
    put('fixed-input.json',{'snapshot_commit':head,'selection':FIXED,'reference_source':REF_SOURCE,
        'product_paths':PRODUCT,'product_state':st,
        'product_files':[{'path':l.split('\t')[1],'blob':l.split()[2]} for l in git('ls-tree','-r',head,'--',*PRODUCT).splitlines()],
        'overlay':ov,'overlay_history':[ov],'files':files,'host':host,'guard_sha256':GUARD_SHA,
        'engine_path':str(GODOT),'engine_sha256':sha(GODOT),'template_path':str(TEMPLATE),'template_sha256':sha(TEMPLATE)})
    guard = load_guard()
    defaults = guard.default_protected(os.environ)
    profile = '(version 1)\n(allow default)\n'
    for home_root in home_roots:
        profile += '(deny file-read* (require-all (subpath '+json.dumps(home_root,ensure_ascii=False)+') '+''.join(
            '(require-not (subpath '+json.dumps(str(p),ensure_ascii=False)+')) ' for p in [E,ENGINE_APP,unz])+'))\n'
        profile += '(deny file-write* (require-all (subpath '+json.dumps(home_root,ensure_ascii=False)+') (require-not (subpath '+json.dumps(str(E),ensure_ascii=False)+'))))\n'
    profile += '(deny file-write* (require-all (subpath '+json.dumps(str(SNAP),ensure_ascii=False)+') (require-not (subpath '+json.dumps(str(SNAP/'.godot'),ensure_ascii=False)+'))))\n'
    for p in defaults:
        profile += '(deny file-write* (subpath '+json.dumps(p,ensure_ascii=False)+'))\n'
    GAME_SB.write_text(profile)
    EXPORT_SB.write_text('(version 1)\n(allow default)\n'+''.join(
        '(deny file-write* (subpath '+json.dumps(p,ensure_ascii=False)+'))\n' for p in defaults))
    put('isolation.json',{'HOME_identity_changed':False,
        'game_runs':'sandbox-exec game-sandbox.sb: deny child HOME reads except this run dir, the pinned engine app and the exported app dir; deny HOME writes except this run dir; deny writes to the snapshot except .godot and to both default save roots',
        'export_run':'sandbox-exec export-deny-default-writes.sb (the M1 / FT-05 fixed-package procedure): deny writes to both default save roots; the editor reads the worktree and writes the ZIP under builds/ and its import cache under .godot/',
        'home_roots':home_roots,'read_exceptions':[str(E),str(ENGINE_APP),str(unz)],'write_exception':str(E),
        'snapshot_write_exception':str(SNAP/'.godot'),'default_roots':defaults,'watched_os_paths':WATCH,
        'default_dir_check':'metadata only (mode/size/mtime/inode/nlink), contents never read'})
    gate('prepare')
    put('default-baseline.json',metadata(defaults))
    put('watched-baseline.json',metadata(WATCH))
    canary_dir = E.parent/(E.name+'-home-canary')
    canary_dir.mkdir(exist_ok=False)
    (canary_dir/'own-marker.txt').write_text('FT07 S9 self-owned HOME boundary canary\n')
    rec = canary_check(GAME_SB,'home-canary.json')
    assert rec['pass'], rec
    print('prepare PASS: HEAD %s snapshot + %d overlay, %d HEAD-equal, %d texture caches, guard %s, HOME canary; no engine'
          % (head[:7],len(OVERLAYS),len(head_equal),len(binding),GUARD_SHA[:8]))
    sys.exit(0)

manifest0 = json.loads((E/'fixed-input.json').read_text())
SOURCE = manifest0['snapshot_commit']
BUILD = ROOT/'builds/formal-f1'/SOURCE/'macos'
ZIP = BUILD/'EnergyFactoryFormalF1-FT07.zip'
UNZ = BUILD/'unzipped'
APP = UNZ/'Energy Factory Formal Test.app'
BIN = APP/'Contents/MacOS/Energy Factory Formal Test'
PCK = APP/'Contents/Resources/Energy Factory Formal Test.pck'
HEAD_EQUAL = manifest0['overlay']['equal_to_head']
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

def integrity(label, restore=()):
    for rel,cur_copy in restore:
        shutil.copyfile(cur_copy,SNAP/rel)
    changed = [m['path'] for m in manifest0['files'] if sha(SNAP/m['path']) != m['sha256']]
    put(label+'-input-integrity.json',{'changed_files':changed,'unchanged':not changed})
    return changed

def latest_world(d):
    files = sorted(Path(d).glob('world-*.json'))
    if not files:
        return None
    env = json.loads(files[-1].read_text())
    pl = env.get('payload')
    w = json.loads(pl) if isinstance(pl,str) else pl
    dv = w.get('devices') or {'cols':[],'rows':[]}
    if isinstance(dv,dict):
        w['devices'] = [dict(zip(dv['cols'],r)) for r in dv.get('rows',[])]
    return {'file':files[-1].name,'files':[f.name for f in sorted(Path(d).iterdir())],
        'envelope_keys':sorted(env.keys()),'seq':w.get('seq'),'t':w.get('t'),'round_index':w.get('round_index'),
        'coins_uC':w.get('coins_uC'),'researched':w.get('researched'),'devices':len(w.get('devices',[]))}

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
    if rec and key == 'perf':
        summary['display_server'] = rec.get('display_server')
        summary['video_adapter'] = rec.get('video_adapter')
    verdict = ('PASS (declared pre-existing failure only)' if declared else 'PASS') if ok else \
        ('INCOMPLETE (watchdog)' if timing.get('watchdog_fired') else 'FAIL; STOP')
    put(label+'-result.json',{'pass':ok,'status':verdict,'runner':key,'guard_status':status,'engine_ok':engine_ok,
        'defaults_identical':before == after,'input_unchanged':not changed,**summary,**timing})
    short = {k:summary.get(k) for k in ('checks','failures','stderr_unexpected','display_server')}
    short['failed'] = (summary.get('failed') or [])[:20]
    print(label,verdict,timing,short,err[-2000:])
    sys.exit(0 if ok else 1)

if MODE == 'cases':
    n = 1
    while (E/('a01-cases-v%d.json' % n)).exists():
        n += 1
    name = 'a01-cases-v%d.json' % n
    seed = sys.argv[2] if len(sys.argv) > 2 else '20261017'
    argv = ['/usr/bin/sandbox-exec','-f',str(GAME_SB),PY,'-I',str(SNAP/REF),str(SNAP/CONTENT),str(E/name),seed]
    gate('cases-v%d' % n)
    t0 = time.monotonic()
    r = subprocess.run(argv,cwd=E,capture_output=True,text=True,timeout=300)
    doc = json.loads((E/name).read_text()) if r.returncode == 0 else None
    put('a01-cases-v%d-meta.json' % n,{'argv':argv,'exit':r.returncode,'stdout':r.stdout,'stderr':r.stderr,
        'wall_s':round(time.monotonic()-t0,3),'python':subprocess.check_output([PY,'--version'],text=True).strip(),
        'reference_sha256':sha(SNAP/REF),'buildings_json_sha256':sha(SNAP/CONTENT/'buildings.json'),
        'output':name,'output_sha256':sha(E/name) if doc else None,'counts':doc and doc['counts'],
        'reference_read_buildings_sha256':doc and doc['buildings_json_sha256']})
    assert r.returncode == 0 and doc['buildings_json_sha256'] == sha(SNAP/CONTENT/'buildings.json'), r.stderr
    print('cases', name, doc['counts'])

elif MODE in ('parse','run'):
    if MODE == 'parse':
        label,key,extra = 'parse-'+sys.argv[2],sys.argv[2],[]
    else:
        label,key,extra = sys.argv[2],sys.argv[3],sys.argv[4:]
    render = '--render' in extra
    extra = [a for a in extra if a != '--render']
    runner = RUNNERS[key]
    assert not (E/(label+'-result.json')).exists(), 'Preserve prior result; do not overwrite'
    (E/label).mkdir(exist_ok=False)
    gate(label)
    before = metadata(defaults)
    wbefore = metadata(WATCH)
    put(label+'-default-before.json',before)
    spawn,timing = spawn_factory(label,GAME_SB,SNAP,120 if MODE == 'parse' else WATCHDOG_S,
        {'runner':runner,'runner_sha256':sha(SNAP/runner),'render':render,
         'overlay_sha256':{rel:sha(SNAP/rel) for rel in OVERLAYS},
         'head_equal_sha256':{rel:sha(SNAP/rel) for rel in HEAD_EQUAL}})
    engine = ([] if render else ['--headless'])+['--path',str(SNAP)]+(['--check-only'] if MODE == 'parse' else [])+['--script',runner]
    out = E/label
    if MODE == 'parse':
        game = []
    elif key in MODEL_ONLY:
        game = ['--out='+str(out/'result.json')]+extra
    elif key in SCRATCH_OUT:
        (out/'scratch').mkdir()
        game = ['--scratch='+str(out/'scratch'),'--out='+str(out/'result.json')]+extra
    else:
        (out/'scratch').mkdir()
        game = ['--scratch='+str(out/'scratch'),'--out='+str(out/'result.json'),'--screens='+str(out/'screens')]+extra
    status,result = guard.run(str(GODOT),str(out/'save'),defaults,engine+['++']+game,spawn)
    gate('after-'+label)
    changed = integrity(label)
    if MODE == 'parse':
        after = metadata(defaults)
        errors,unexpected,err = stderr_errors(label)
        ok = status == 'SPAWNED' and result[1] == 0 and not timing.get('watchdog_fired') and not errors and before == after and not changed
        put(label+'-result.json',{'pass':ok,'status':'PASS' if ok else 'FAIL; STOP','guard_status':status,
            'stderr_error_lines':errors,'defaults_identical':before == after,'input_unchanged':not changed,**timing})
        print(label,'PASS' if ok else 'FAIL; STOP',timing,errors,err[-1500:])
        sys.exit(0 if ok else 1)
    finish_result(label,key,status,result,timing,before,wbefore,changed,out,
        KNOWN_FAIL.get(key),ALLOWED_STDERR.get(key,[]))

elif MODE == 'export':
    assert not ZIP.exists() and not UNZ.exists(), 'Never overwrite an existing fixed package'
    gate('export')
    st = product_state(SOURCE)
    put('export-product-before.json',st)
    assert git('rev-parse','HEAD').strip() == SOURCE and not st['diff_vs_source'] and not st['untracked_non_uid'], st
    BUILD.mkdir(parents=True,exist_ok=True)
    before = metadata(defaults)
    put('export-default-before.json',before)
    spawn,timing = spawn_factory('export',EXPORT_SB,ROOT,WATCHDOG_S,{'zip':str(ZIP),'template_sha256':sha(TEMPLATE),'engine_sha256':sha(GODOT)})
    status,result = guard.run(str(GODOT),str(E/'export/save'),defaults,
        ['--headless','--path',str(ROOT),'--export-debug','macOS',str(ZIP)],spawn)
    after = metadata(defaults)
    put('export-default-after.json',after)
    st2 = product_state(SOURCE)
    put('export-product-after.json',st2)
    gate('after-export')
    errors,_,err = stderr_errors('export')
    ok = status == 'SPAWNED' and result[1] == 0 and not timing.get('watchdog_fired') and not errors \
        and ZIP.exists() and before == after and st2 == st
    if ZIP.exists():
        with zipfile.ZipFile(ZIP) as z:
            for info in z.infolist():
                assert '..' not in Path(info.filename).parts and not info.filename.startswith('/')
            z.extractall(UNZ)
            for info in z.infolist():
                mode = info.external_attr >> 16
                if mode:
                    os.chmod(UNZ/info.filename,mode)
    put('export-result.json',{'pass':ok,'guard_status':status,'exit':result[1] if status == 'SPAWNED' else None,
        'stderr_error_lines':errors,'defaults_identical':before == after,'product_unchanged':st2 == st,
        'zip':str(ZIP),'zip_sha256':sha(ZIP) if ZIP.exists() else None,**timing})
    print('export','PASS' if ok else 'NOT PASS; STOP',timing,errors,err[-1500:])
    sys.exit(0 if ok else 1)

elif MODE == 'manifest':
    def pck_members(path):
        # Same reader as docs/verification/m1_package.py pck_members (payload MD5 validated).
        with open(path,'rb') as f:
            assert f.read(4) == b'GDPC'
            fmt,*engine = struct.unpack('<4I',f.read(16))
            flags, = struct.unpack('<I',f.read(4))
            base, = struct.unpack('<Q',f.read(8))
            offset, = struct.unpack('<Q',f.read(8)) if fmt >= 3 else (0,)
            f.read(64)
            assert not flags & 1
            if fmt >= 3:
                f.seek(offset)
            count, = struct.unpack('<I',f.read(4))
            members = []
            for _ in range(count):
                size, = struct.unpack('<I',f.read(4))
                name = f.read(size).rstrip(b'\0').decode()
                at,size = struct.unpack('<QQ',f.read(16))
                md5 = f.read(16).hex()
                entry_flags, = struct.unpack('<I',f.read(4))
                members.append(dict(path=name,offset=base+at,size=size,md5=md5,flags=entry_flags))
            for m in members:
                f.seek(m['offset'])
                data = f.read(m['size'])
                assert hashlib.md5(data).hexdigest() == m['md5'], m['path']
                m['sha256'] = hashlib.sha256(data).hexdigest()
        return {'format':fmt,'engine':engine,'members':members}
    members = pck_members(PCK)
    put('package/pck-members.json',members)
    names = [m['path'].removeprefix('res://') for m in members['members']]
    forbidden = [n for n in names if n.startswith(('tests/','docs/','builds/','.tools/','.standards/','assets/p5/','p1.','p2.','p3.','p4.','p5.','main.tscn'))
                 or (n.startswith('src/') and not n.startswith('src/formal/')) or n.endswith('.uid')]
    head_content = sorted(l for l in git('ls-tree','-r','--name-only',SOURCE,'--','content').splitlines() if l.endswith('.json'))
    jsons = [m for m in members['members'] if m['path'].removeprefix('res://').startswith('content/') and m['path'].endswith('.json')]
    content_ok = sorted(m['path'].removeprefix('res://') for m in jsons) == head_content and all(
        m['sha256'] == hashlib.sha256(git('show',SOURCE+':'+m['path'].removeprefix('res://'),text=False)).hexdigest() for m in jsons)
    head_scripts = sorted(l for l in git('ls-tree','-r','--name-only',SOURCE,'--','src/formal').splitlines() if l.endswith('.gd'))
    remaps = sorted(n.removesuffix('.remap') for n in names if n.startswith('src/') and n.endswith('.gd.remap'))
    gdcs = sorted(n for n in names if n.startswith('src/') and n.endswith('.gdc'))
    scripts_ok = remaps == head_scripts and len(gdcs) == len(head_scripts)
    head_art = sorted(l for l in git('ls-tree','-r','--name-only',SOURCE,'--','assets/formal').splitlines() if l.endswith(('.svg','.png')))
    art_missing = [a for a in head_art if a+'.import' not in names]
    logical_art = [n for n in names if n.startswith('assets/formal/') and n.endswith(('.svg','.svg.remap','.svg.import'))]
    prev = json.loads(FT05_MEMBERS.read_text())
    prev_names = {m['path'].removeprefix('res://') for m in prev['members']}
    delta = {'added':sorted(set(names)-prev_names),'removed':sorted(prev_names-set(names))}
    by_top = {}
    for n in names:
        by_top[n.split('/')[0]] = by_top.get(n.split('/')[0],0)+1
    cs_verify = subprocess.run(['codesign','--verify','--deep','--strict','--verbose=2',str(APP)],capture_output=True,text=True)
    cs_info = subprocess.run(['codesign','-dv','--verbose=2',str(APP)],capture_output=True,text=True)
    manifest = dict(source_sha=SOURCE,branch='feature/formal-f1-foundation',zip=str(ZIP),zip_sha256=sha(ZIP),
        zip_bytes=ZIP.stat().st_size,pck=str(PCK.relative_to(UNZ)),pck_sha256=sha(PCK),pck_bytes=PCK.stat().st_size,
        engine_sha256=sha(GODOT),template_sha256=sha(TEMPLATE),pck_format=members['format'],pck_engine=members['engine'],
        pack_members=len(names),members_by_top=by_top,logical_art=len(logical_art),head_art_sources=len(head_art),
        art_sources_without_import_member=art_missing,forbidden_members=forbidden,
        content_jsons=len(jsons),content_jsons_equal_head_blobs=content_ok,head_scripts=len(head_scripts),
        scripts_equal_head_set=scripts_ok,gdc=len(gdcs),main_scene_remap='formal_main.tscn.remap' in names,
        project_binary='project.binary' in names,delta_vs_ft05_ir04_pack=delta,ft05_pack_reference=str(FT05_MEMBERS.relative_to(ROOT)),
        bundle=plistlib.loads((APP/'Contents/Info.plist').read_bytes()),
        codesign_verify={'exit':cs_verify.returncode,'out':cs_verify.stdout+cs_verify.stderr},
        codesign_info={'exit':cs_info.returncode,'out':cs_info.stdout+cs_info.stderr},
        members=[{'path':str(p.relative_to(UNZ)),'bytes':p.stat().st_size,'sha256':sha(p),'mode':oct(p.stat().st_mode & 0o777)}
                 for p in sorted(APP.rglob('*')) if p.is_file()])
    put('package/manifest.json',manifest)
    (BUILD/'manifest.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2)+'\n')
    ok = not forbidden and content_ok and scripts_ok and not art_missing and manifest['main_scene_remap'] \
        and manifest['project_binary'] and cs_verify.returncode == 0
    put('package/manifest-result.json',{'pass':ok,'forbidden':forbidden,'content_ok':content_ok,'scripts_ok':scripts_ok,
        'art_missing':art_missing,'logical_art':len(logical_art),'codesign_verify_exit':cs_verify.returncode,
        'pack_members':len(names),'delta_vs_ft05_ir04':{k:len(v) for k,v in delta.items()}})
    print('manifest','PASS' if ok else 'NOT PASS',SOURCE[:7],manifest['zip_sha256'],'members',len(names),by_top,
          'art',len(head_art),'logical',len(logical_art),'delta',{k:len(v) for k,v in delta.items()})
    sys.exit(0 if ok else 1)

elif MODE == 'pack':
    label,kind,extra = sys.argv[2],sys.argv[3],sys.argv[4:]
    render = '--render' in extra
    extra = [a for a in extra if a != '--render']
    assert not (E/(label+'-result.json')).exists(), 'Preserve prior result; do not overwrite'
    assert sha(PCK) == json.loads((E/'package/manifest.json').read_text())['pck_sha256']
    (E/label).mkdir(exist_ok=False)
    gate(label)
    before = metadata(defaults)
    wbefore = metadata(WATCH)
    put(label+'-default-before.json',before)
    vdir = E/label/'save'
    if kind == 'startup':
        exe,engine,game = BIN,['--headless','--quit-after','8'],[]
    elif kind == 'perf':
        copy = E/'drivers/ft07_perf_runner.gd'
        assert sha(copy) == manifest0['overlay']['pack_copy']['sha256'] == sha(SNAP/PERF)
        (E/label/'scratch').mkdir()
        exe = GODOT
        engine = ([] if render else ['--headless'])+['--main-pack',str(PCK),'--script',str(copy)]
        game = ['--scratch='+str(E/label/'scratch'),'--out='+str(E/label/'result.json')]+extra
    else:
        raise SystemExit('unknown kind')
    spawn,timing = spawn_factory(label,GAME_SB,E,WATCHDOG_S,{'kind':kind,'render':render,'executable':str(exe),
        'executable_sha256':sha(exe),'pck_sha256':sha(PCK)})
    status,result = guard.run(str(exe),str(vdir),defaults,engine+['++']+game,spawn)
    gate('after-'+label)
    changed = integrity(label)
    if kind == 'perf':
        finish_result(label,'perf',status,result,timing,before,wbefore,changed,E/label)
    after = metadata(defaults)
    put(label+'-default-after.json',after)
    put(label+'-default-comparison.json',{'metadata_identical':before == after,'contents_read':False,
        'watched_os_paths_identical':metadata(WATCH) == wbefore})
    errors,_,err = stderr_errors(label)
    worlds = sorted(p.name for p in vdir.glob('world-*.json'))
    engine_ok = status == 'SPAWNED' and result[1] == 0 and not timing.get('watchdog_fired') and not errors
    ok = engine_ok and bool(worlds) and before == after and not changed
    put(label+'-result.json',{'pass':ok,'status':'PASS' if ok else 'FAIL; STOP','kind':kind,'guard_status':status,
        'engine_ok':engine_ok,'stderr_error_lines':errors,'defaults_identical':before == after,
        'verification_dir_generations':worlds,'readback':latest_world(vdir),**timing})
    print(label,'PASS' if ok else 'NOT PASS; STOP',timing,worlds,latest_world(vdir),err[-1500:])
    sys.exit(0 if ok else 1)

elif MODE == 'f02':
    assert not (E/'f02-result.json').exists()
    rows = []
    for f in sorted(E.glob('*-argv.json')):
        a = json.loads(f.read_text())
        g,act = a['guard_argv'],a['actual_argv']
        cut = g.index('++')
        logs = [i for i,x in enumerate(g) if x == '--log-file' or x.startswith('--log-file=')]
        vds = [x for x in g if x.startswith('--verification-dir')]
        vdir = vds[0].split('=',1)[1] if len(vds) == 1 else None
        good = (len(logs) == 1 and logs == [1] and len(vds) == 1 and g.index(vds[0]) == cut+1
                and vdir is not None and g[2] == vdir+'/godot.log' and guard.canonical(vdir) == vdir
                and act[:3] == ['/usr/bin/sandbox-exec','-f',str(E/a['sandbox_profile'])] and act[3:] == g
                and a.get('guard_sha256') == GUARD_SHA)
        rows.append({'argv_file':f.name,'executable':g[0],'log_file':g[2],'verification_dir':vdir,
                     'sandbox_profile':a['sandbox_profile'],'ok':good})
    gate('f02')
    argv = ['/usr/bin/sandbox-exec','-f',str(GAME_SB),PY,'-I','-B',str(E/'drivers/launch_guard.py'),'selftest']
    r = subprocess.run(argv,cwd=E,capture_output=True,text=True,timeout=120)
    gate('after-f02')
    lines = r.stdout.splitlines()
    st_ok = r.returncode == 0 and 'selftest: ALL PASS' in lines and sum(l.startswith('PASS ') for l in lines) == 25 \
        and not any(l.startswith('FAIL') for l in lines)
    ok = bool(rows) and all(x['ok'] for x in rows) and st_ok
    put('f02-result.json',{'pass':ok,'guard_sha256':GUARD_SHA,'guard_source':REF_SOURCE+':docs/ft02/ft02_launch_guard.py',
        'worktree_guard_sha256':sha(ROOT/'docs/ft02/ft02_launch_guard.py'),'argv_files':len(rows),
        'argv_all_guard_made':all(x['ok'] for x in rows),'argv':rows,
        'selftest':{'argv':argv,'exit':r.returncode,'stdout':r.stdout,'stderr':r.stderr,'pass':st_ok}})
    print('f02','PASS' if ok else 'NOT PASS',len(rows),'argv files; selftest',r.returncode,lines[-1:] if lines else r.stderr[-500:])
    sys.exit(0 if ok else 1)

elif MODE == 'f03':
    assert not (E/'f03-result.json').exists()
    probe = E/'drivers/f03_probe.gd'
    probe_bytes = b'extends SceneTree\n\n\nfunc _initialize() -> void:\n\tprint("ft07-s9-f03-probe")\n\tquit()\n'
    if not probe.exists():
        probe.write_bytes(probe_bytes)
    assert probe.read_bytes() == probe_bytes
    gate('f03')
    canary = canary_check(GAME_SB,'f03-home-canary.json')
    real_before = metadata(defaults)
    wbefore = metadata(WATCH)
    T = os.path.realpath(tempfile.mkdtemp(prefix='ft07-s9-f03-'))
    assert not T.startswith(real_home+'/')
    U,P4,W = guard.fixture(T)
    sup = os.path.dirname(U)
    os.symlink(W+'/target_a',W+'/swap_u')
    os.symlink(W+'/target_b',W+'/swap_safe')
    protected = defaults+[U,P4]
    home = os.path.join(T,'home')
    work_meta = lambda: metadata([W])
    neg = [
        ('alias: absolute link -> stand-in default root U', W+'/alias_u', [], None),
        ('alias: relative link -> stand-in U', W+'/alias_rel', [], None),
        ('alias: link -> ancestor of stand-in U', W+'/alias_home', [], None),
        ('alias: link in a middle segment, into stand-in U', W+'/mid/Application Support/'+guard.OWN+'/run1', [], None),
        ('alias: case variant of stand-in U', sup+'/'+guard.OWN.lower()+'/run1', [], None),
        ('alias: link -> stand-in legacy root P4', W+'/alias_p4', [], None),
        ('alias: dot-dot into stand-in U', W+'/../home/Library/Application Support/'+guard.OWN, [], None),
        ('ancestor: vdir = stand-in data root (parent of U)', sup, [], None),
        ('inside: absent subdir of stand-in U', U+'/run1', [], None),
        ('loop: directory link loop', W+'/loop_a/x', [], None),
        ('log: godot.log is a link to a stand-in protected file', W+'/lk', [], None),
        ('log: godot.log is a dangling link into stand-in U', W+'/dangle', [], None),
        ('log: godot.log is a hard link of a stand-in protected file', W+'/hard', [], None),
        ('log: godot.log is a directory', W+'/dirlog', [], None),
        ('non-absolute: relative path', 'work/new', [], None),
        ('non-absolute: empty path', '', [], None),
        ('canonical target changed into stand-in U between check 1 and check 2', W+'/swap_u', [], (W+'/swap_u',U)),
        ('canonical target changed to another safe dir between check 1 and check 2', W+'/swap_safe', [], (W+'/swap_safe',W+'/target_c')),
        ('caller passes its own --log-file', W+'/new2', ['--log-file',U+'/godot.log'], None),
        ('caller passes its own --verification-dir', W+'/new3', ['++','--verification-dir='+U], None),
    ]
    ctl = [('control: absent safe dir', W+'/new1', W+'/new1'),
           ('control: link alias -> safe dir (argv uses the real path)', W+'/alias_safe', W+'/target')]
    cases = []
    calls = []
    for i,(name,vdir,rest,swap) in enumerate(neg+[(n,v,[],None) for n,v,_ in ctl]):
        is_ctl = i >= len(neg)
        label = 'f03-%02d' % (i+1)
        gate(label)
        hb = metadata([home])
        wb = work_meta()
        existed = os.path.lexists(vdir) if vdir.startswith('/') else None
        n0 = len(calls)
        spawn_real,timing = spawn_factory(label,GAME_SB,E,120,{'case':name,'negative':not is_ctl})
        def spawn(argv, _s=spawn_real):
            calls.append(argv)
            return _s(argv)
        engine = ['--headless','--path',str(SNAP),'--script',str(probe)]+rest
        hook = None
        real_mk = os.makedirs
        if swap:
            link,new_target = swap
            def swap_mk(path, mode=0o777, exist_ok=False, _l=link, _t=new_target):
                real_mk(path,mode,exist_ok)
                os.unlink(_l)
                os.symlink(_t,_l)
            hook = {'link':link.replace(T,'$T'),'before':os.readlink(link).replace(T,'$T'),'after':new_target.replace(T,'$T'),
                    'how':'os.makedirs wrapped for this guard.run call only: the real makedirs runs, then the link is re-pointed (between check 1 and check 2)'}
            os.makedirs = swap_mk
        try:
            res,out = guard.run(str(GODOT),vdir,protected,engine,spawn)
        finally:
            os.makedirs = real_mk
        gate('after-'+label)
        ha = metadata([home])
        wa = work_meta()
        procs = games()
        row = {'case':name,'label':label,'negative':not is_ctl,'vdir':vdir.replace(T,'$T'),'extra_engine_args':[x.replace(T,'$T') for x in rest],
               'result':res,'reason':str(out).replace(T,'$T') if res == 'REJECT' else None,'spawn_calls':len(calls)-n0,
               'standin_tree_identical':ha == hb,'godot_processes_after':procs,'hook':hook}
        if not is_ctl:
            row['vdir_lexists_unchanged'] = existed is None or os.path.lexists(vdir) == existed
            row['work_tree_diff'] = sorted(k for k in set(wb[W])|set(wa[W]) if wb[W].get(k) != wa[W].get(k))
            row['ok'] = res == 'REJECT' and len(calls) == n0 and ha == hb and not procs and row['vdir_lexists_unchanged'] \
                and not (E/(label+'-argv.json')).exists()
        else:
            real = dict((n,r) for n,_,r in ctl)[name]
            lg = real+'/godot.log'
            st = os.lstat(lg) if os.path.lexists(lg) else None
            regular = st is not None and (st.st_mode & 0o170000) == 0o100000 and st.st_nlink == 1
            has = regular and b'ft07-s9-f03-probe' in open(lg,'rb').read()
            row['real_path'] = real.replace(T,'$T')
            row['argv'] = [x.replace(T,'$T') for x in out[0]] if res == 'SPAWNED' else None
            row['exit'] = out[1] if res == 'SPAWNED' else None
            row['log_regular_with_probe_line'] = has
            row['ok'] = res == 'SPAWNED' and len(calls) == n0+1 and out[0][2] == lg and out[1] == 0 and has \
                and ha == hb and not procs and not timing.get('watchdog_fired')
            row['timing'] = dict(timing)
        cases.append(row)
    real_after = metadata(defaults)
    shutil.rmtree(T)
    end = {'temp_tree_removed':not os.path.lexists(T),'godot_processes':games()}
    gate('f03-end')
    ok = all(c['ok'] for c in cases) and canary['pass'] and real_after == real_before and end['temp_tree_removed'] \
        and not end['godot_processes'] and metadata(WATCH) == wbefore
    put('f03-result.json',{'pass':ok,'temp_root':'$T = '+T,'standin':{'U':U.replace(T,'$T'),'P4':P4.replace(T,'$T'),'work':W.replace(T,'$T')},
        'protected':[p.replace(T,'$T') for p in protected],'engine':str(GODOT),'probe':str(probe.relative_to(E)),
        'probe_sha256':sha(probe),'negatives':len(neg),'controls':len(ctl),
        'negatives_rejected_without_spawn':sum(c['ok'] for c in cases if c['negative']),
        'controls_spawned':sum(c['ok'] for c in cases if not c['negative']),
        'home_canary_pass':canary['pass'],'real_default_metadata_identical':real_after == real_before,
        'watched_os_paths_identical':metadata(WATCH) == wbefore,'end':end,
        'metadata_method':'lstat mode/size/mtime_ns/inode/nlink of every entry, contents never read (the control log is read only in the control dir)',
        'cases':cases})
    for c in cases:
        print('%s %s %-75s %s %s' % ('PASS' if c['ok'] else 'FAIL',c['label'],c['case'][:75],c['result'],c['reason'] or c.get('exit')))
    print('f03','PASS' if ok else 'NOT PASS',end)
    sys.exit(0 if ok else 1)

elif MODE == 'final':
    gate('final')
    pk = json.loads((E/'package/manifest.json').read_text())
    st = product_state(SOURCE)
    zip_same = sha(ZIP) == pk['zip_sha256']
    app_same = all(sha(UNZ/m['path']) == m['sha256'] for m in pk['members'])
    changed = [m['path'] for m in manifest0['files'] if sha(SNAP/m['path']) != m['sha256']]
    overlay_same = all(sha(ROOT/f['path']) == f['overlay_sha256'] for f in manifest0['overlay']['files'])
    base = json.loads((E/'default-baseline.json').read_text())
    wbase = json.loads((E/'watched-baseline.json').read_text())
    cur,wcur = metadata(defaults),metadata(WATCH)
    ok = not st['diff_vs_source'] and not st['untracked_non_uid'] and zip_same and app_same and not changed \
        and overlay_same and cur == base and wcur == wbase
    put('final-integrity.json',{'pass':ok,'source_sha':SOURCE,'product_state':st,'zip_identical':zip_same,
        'app_members_identical':app_same,'snapshot_changed_files':changed,'worktree_overlay_identical':overlay_same,
        'default_metadata_identical_to_baseline':cur == base,'watched_os_paths_identical_to_baseline':wcur == wbase,'utc':now()})
    print('final','PASS' if ok else 'NOT PASS',st,zip_same,app_same,changed,overlay_same,cur == base,wcur == wbase)
    sys.exit(0 if ok else 1)
else:
    raise SystemExit('unknown mode')
