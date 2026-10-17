"""FT05-IR-01 evidence wrapper, adapted from run-20261016T151750Z-v0607/drivers/v0607_run.py.
Everything under test is committed: the snapshot is `git archive HEAD` with NO overlay (asserted byte-equal
to HEAD). One addition: the independent reviewer's probe, copied byte-for-byte from
research/FT05-independent-review-evidence/2026-10-17/probe.gd to tests/review/ir01_probe.gd (sha recorded,
not edited), so its pre-fix counterexamples are re-run on the fixed source.
prepare: snapshot + probe copy, hash everything, SVG texture cache bound by source MD5, FT-02 launch guard
from 3dc7983, sandbox profile, HOME read/write canary, default-dir metadata baseline.
run <label> <runner>: process gate before/after, sandboxed real-path engine via guard.run, 600 s watchdog,
default-dir metadata compare (contents never read), snapshot integrity. Pass = engine clean + 0 failures,
except the two declared exceptions below (each matched exactly, nothing else tolerated).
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
SNAP = E/'source'
GODOT = (ROOT/'.tools/godot-macos/Godot.app/Contents/MacOS/Godot').resolve()
APP = GODOT.parents[2]
REVIEW = ROOT.parents[1]/'research/FT05-independent-review-evidence/2026-10-17'
PROBE_SRC = REVIEW/'probe.gd'
PROBE = 'tests/review/ir01_probe.gd'
RUNNERS = {'ft05':'tests/formal/ft05_runner.gd','ft04m':'tests/formal/ft04_model_runner.gd',
           'ft04s':'tests/formal/ft04_session_runner.gd','m1':'tests/formal/m1_runner.gd',
           'm1fb':'tests/formal/m1_feedback_runner.gd','ft03m':'tests/formal/ft03_model_runner.gd',
           'probe':PROBE}
FIXED = ['project.godot','formal_main.tscn','src/formal','content','assets/formal','tests/formal']
# Declared exception 1: ft03_model_runner t09 feeds a deliberately non-JSON save; the engine logs this
# one parse error (same text in m1/run-20261015T025253Z/ft03_model-stderr.txt). Only this exact line.
FT03M_STDERR = "ERROR: Parse JSON failed. Error at line 0: Expected 'true', 'false', or 'null', got 'not'"
# Declared exception 2: the reviewer probe checks 'step succeeds' for every input. For the two inputs
# whose exact grant is not an int64 the fix refuses the step (FT02 §9.5; review completion criterion:
# "不要求极端档继续成功运行"), so exactly these two checks must fail and no other.
PROBE_EXPECTED_FAILS = ['step succeeds -9223372036809775808','step succeeds -9223372036854775808']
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
    dirty = subprocess.check_output(['git','status','--porcelain','--']+FIXED,cwd=ROOT,text=True)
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
    for rel in [str(f.relative_to(SNAP)) for f in SNAP.rglob('*') if f.is_file()]:
        assert (SNAP/rel).read_bytes() == subprocess.check_output(['git','show',head+':'+rel],cwd=ROOT), rel
    (SNAP/PROBE).parent.mkdir(parents=True)
    shutil.copyfile(PROBE_SRC,SNAP/PROBE)
    assert sha(SNAP/PROBE) == sha(PROBE_SRC)
    shutil.copyfile(PROBE_SRC,E/'drivers/reviewer-probe.gd')
    pre = REVIEW/'probe2/result.json'
    shutil.copyfile(pre,E/'reviewer-probe2-prefix-result.json')
    inputs = [{'path':str(f.relative_to(SNAP)),'sha256':sha(f),'bytes':f.stat().st_size}
              for f in sorted(SNAP.rglob('*')) if f.is_file()]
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
    guard_bytes = subprocess.check_output(['git','show',REF_SOURCE+':docs/ft02/ft02_launch_guard.py'],cwd=ROOT)
    (E/'drivers/launch_guard.py').write_bytes(guard_bytes)
    put('fixed-input.json',{'snapshot_commit':head,'selection':FIXED,'overlay':None,
        'snapshot_equals_head':True,'worktree_dirty_in_selection':dirty.splitlines(),
        'reviewer_probe':{'from':str(PROBE_SRC),'to':PROBE,'sha256':sha(PROBE_SRC),'byte_equal':True,
            'prefix_result':str(pre),'prefix_result_sha256':sha(pre)},
        'reference_source':REF_SOURCE,'files':inputs,
        'guard_sha256':hashlib.sha256(guard_bytes).hexdigest(),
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
    canary.write_text('FT05 IR-01 self-owned HOME boundary canary\n')
    before = {'sha256':sha(canary),'mtime_ns':canary.stat().st_mtime_ns}
    code = 'import pathlib,sys; p=pathlib.Path(sys.argv[1]); denied=[]\nfor mode in ["r","w"]:\n try:\n  with p.open(mode) as f: f.read() if mode=="r" else f.write("bad")\n except PermissionError: denied.append(mode)\nprint(denied); assert denied==["r","w"]'
    argv = ['/usr/bin/sandbox-exec','-f',str(E/'home-and-default-protection.sb'),'/usr/bin/python3','-I','-c',code,str(canary)]
    r = subprocess.run(argv,cwd=E,capture_output=True,text=True,timeout=15)
    after = {'sha256':sha(canary),'mtime_ns':canary.stat().st_mtime_ns}
    put('home-canary.json',{'argv':argv,'exit':r.returncode,'stdout':r.stdout,'stderr':r.stderr,'before':before,'after':after,'unchanged':before==after})
    assert r.returncode == 0 and before == after
    print('prepare PASS: HEAD snapshot (no overlay) + reviewer probe copy + texture cache + HOME read/write canary; no engine launched')
elif MODE == 'run':
    label,key = sys.argv[2],sys.argv[3]
    runner = RUNNERS[key]
    assert not (E/(label+'-result.json')).exists(), 'Preserve prior result; do not overwrite'
    (E/label).mkdir(exist_ok=False)
    gate(label)
    before = metadata(defaults)
    put(label+'-default-before.json',before)
    timing = {}
    def spawn(argv):
        actual = ['/usr/bin/sandbox-exec','-f',str(E/'home-and-default-protection.sb')]+argv
        put(label+'-argv.json',{'guard_argv':argv,'actual_argv':actual,'cwd':str(SNAP),'watchdog_s':WATCHDOG_S,
            'runner':runner,'runner_sha256':sha(SNAP/runner),'wrapper_sha256':sha(Path(__file__).resolve())})
        with open(E/(label+'-stdout.txt'),'w') as so, open(E/(label+'-stderr.txt'),'w') as se:
            t0 = time.monotonic()
            p = subprocess.Popen(actual,cwd=SNAP,stdout=so,stderr=se,text=True)
            put(label+'-process.json',{'pid':p.pid,'start_utc':now()})
            try:
                p.wait(timeout=WATCHDOG_S)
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
    out = E/label
    engine = ['--headless','--path',str(SNAP),'--script',runner]
    game = ['--scratch='+str(out/'scratch'),'--out='+str(out/'result.json'),'--screens='+str(out/'screens')]
    status,result = guard.run(str(GODOT),str(out/'save'),defaults,engine+['++']+game,spawn)
    after = metadata(defaults)
    put(label+'-default-after.json',after)
    put(label+'-default-comparison.json',{'metadata_identical':before==after,'contents_read':False})
    gate('after-'+label)
    manifest = json.loads((E/'fixed-input.json').read_text())
    changed = [m['path'] for m in manifest['files'] if sha(SNAP/m['path']) != m['sha256']]
    put(label+'-input-integrity.json',{'changed_files':changed,'unchanged':not changed})
    err = (E/(label+'-stderr.txt')).read_text()
    errors = [l for l in err.splitlines() if re.search(r'SCRIPT ERROR|ERROR:|Parse Error',l)]
    allowed = [FT03M_STDERR] if key == 'ft03m' else []
    unexpected = [l for l in errors if l not in allowed]
    rf = out/'result.json'
    rec = json.loads(rf.read_text()) if rf.exists() else None
    failed = [r['name'] for r in rec['results'] if not r['ok']] if rec else None
    expect_fail = PROBE_EXPECTED_FAILS if key == 'probe' else []
    want_exit = 1 if expect_fail else 0
    engine_ok = status == 'SPAWNED' and result[1] == want_exit and not timing.get('watchdog_fired') and not unexpected
    ok = engine_ok and before == after and not changed and rec is not None and rec['checks'] > 0 \
        and sorted(failed) == sorted(expect_fail)
    put(label+'-result.json',{'pass':ok,
        'status':'PASS' if ok else ('INCOMPLETE (watchdog)' if timing.get('watchdog_fired') else 'FAIL; STOP'),
        'guard_status':status,'engine_ok':engine_ok,'expected_exit':want_exit,'stderr_error_lines':errors,
        'stderr_allowed':allowed,'stderr_unexpected':unexpected,'defaults_identical':before==after,
        'input_unchanged':not changed,'checks':rec and rec['checks'],'failures':rec and rec['failures'],
        'failed':failed,'expected_failed':expect_fail,**timing})
    print(label,'PASS' if ok else 'NOT PASS; STOP',timing,{'checks':rec and rec['checks'],'failed':failed},err[-1500:])
    sys.exit(0 if ok else 1)
else:
    raise SystemExit('unknown mode')
