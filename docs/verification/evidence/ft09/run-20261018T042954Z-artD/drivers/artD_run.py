"""FT09 art batch D evidence wrapper (B04 v004 state/motion layer: common badges, ground outlines, G1 rotor,
storage flow and repair progress rows). Same procedure as batch C (ft09/run-20261017T212338Z-artC/drivers/artC_run.py);
differences:
  - the overlay is field_view.gd, selection_panel.gd, formal_main.gd, the generated art_b04.gd, the new
    tests/formal/ft09_b04_runner.gd and the 446 B04 SVG copies + their 446 .import files (assets/formal/art-b04);
  - every .import already names its texture cache (path=), so the cache of BOTH sides is bound by source MD5 and
    an unbound .import is an error; the import step must change no snapshot file (no copy back to the worktree);
  - prepare also runs the importer gate `b04_import.py <research> --check` (write-free) and records the importer
    and import record hashes (both outside the fixed selection);
  - reference previews: eight B04 package previews (ZIP members, checked against the ZIP's SHA256SUMS);
  - runner keys add ft03ui (declared pre-existing failure, as FT-07 S5/S6), ft07ui, ft07s, ft07b and ft09b04.
Two snapshots of the same selection (FIXED):
  source-before = `git archive HEAD` (no overlay; asserted byte-equal to HEAD)
  source-after  = the same archive + the batch-D overlay (OVERLAY, copied from the worktree and hashed; the
                  worktree's only non-.uid changes inside FIXED must be exactly these files)
prepare: importer --check; both snapshots; SVG texture cache bound by source MD5; guard from 3dc7983; sandbox
  profiles; HOME read/write canary; default-dir metadata baseline; reference previews. No engine.
import <before|after>: pinned editor engine `--headless --path <snapshot> --import` with HOME=<run>/import-home-<side>
  (sandboxed). Records every snapshot file the importer added or changed (outside .godot).
run <label> <before|after> <shots|runner key> [args]: process gate before/after, sandboxed real-path engine via
  guard.run, 600 s watchdog, default-dir metadata compare (contents never read), snapshot integrity against the
  post-import manifest. shots = windowed drivers/artD_shots.gd; runner keys = the committed headless runners.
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
import zipfile

E = Path(__file__).resolve().parents[1]
ROOT = E.parents[4]
RESEARCH = ROOT.parents[1]/'research'
REF_SOURCE = '3dc798364fef9456c7c55b8fafbb5ecc19fed844'
SNAPS = {'before': E/'source-before', 'after': E/'source-after'}
GODOT = (ROOT/'.tools/godot-macos/Godot.app/Contents/MacOS/Godot').resolve()
APP = GODOT.parents[2]
RUNNERS = {'ft05':'tests/formal/ft05_runner.gd','ft04m':'tests/formal/ft04_model_runner.gd',
           'ft04s':'tests/formal/ft04_session_runner.gd','m1':'tests/formal/m1_runner.gd',
           'm1fb':'tests/formal/m1_feedback_runner.gd','ft03m':'tests/formal/ft03_model_runner.gd',
           'ft03ui':'tests/formal/ft03_ui_runner.gd','ft07ui':'tests/formal/ft07_ui_runner.gd',
           'ft07s':'tests/formal/ft07_session_runner.gd','ft07b':'tests/formal/ft07_store_runner.gd',
           'ft09b04':'tests/formal/ft09_b04_runner.gd'}
SCRATCH_OUT = {'ft03ui','ft07ui','ft07b','ft09b04'}
SHOTS = E/'drivers/artD_shots.gd'
FIXED = ['project.godot','formal_main.tscn','src/formal','content','assets/formal','tests/formal']
B04 = 'assets/formal/art-b04'
SVGS = sorted(str(p.relative_to(ROOT)) for p in (ROOT/B04).rglob('*.svg'))
IMPORTS = [s+'.import' for s in SVGS]
CODE = ['src/formal/ui/field_view.gd','src/formal/ui/selection_panel.gd','src/formal/formal_main.gd',
        'src/formal/ui/art_b04.gd','tests/formal/ft09_b04_runner.gd']
OVERLAY = CODE+SVGS+IMPORTS
IMPORTER = ['docs/formal-art/b04_import.py','docs/formal-art/b04-import-record.json']
ZIP = (RESEARCH/'RI-P5-formal-art-draft/deliveries/FT09-B04-state-motion-v004.zip',
       '6d939cbef5035328dc0451c0b1e23a4b83d6059796ade4ad95c6ed27db3f3468')
# Raster references: package previews (1x canvas) of eight drawn B04 sources.
REFS = ['common/badge-heat-broken-day','common/badge-paused-night','wind-body/g1-r0-day-rotorless',
        'motion/wind-rotor-day-00','motion/storage-charge-day-00','motion/repair-progress-day-03',
        'overlays/g1-r0-day-selected','overlays/s1-r0-day-hover-v005-proposal']
# Declared exception (as ir03): ft03_model_runner t09 feeds a deliberately non-JSON save; only this line.
FT03M_STDERR = "ERROR: Parse JSON failed. Error at line 0: Expected 'true', 'false', or 'null', got 'not'"
ALLOWED_STDERR = {'ft03m':[FT03M_STDERR]}
# Declared pre-existing failure (as FT-07 S5/S6 reg-ft03ui / reg-ft03ui-base): ft03_ui_runner.gd expects the
# catch-up notice to begin with "离线补算 200 秒"; since 6a6f80c (M1) formal_main.gd writes "离线经营结果已保存：…".
# Only this check, only for ft03ui, on both sides; the failed list must equal it exactly.
KNOWN_FAIL = {'ft03ui':['FT-04 R2 UI catch-up done: ready, t=203, report notice']}
WATCHDOG_S = 600
MODE = sys.argv[1]

def put(name, obj):
    (E/name).write_text(json.dumps(obj,ensure_ascii=False,indent=2)+'\n')

def sha(p):
    return hashlib.sha256(Path(p).read_bytes()).hexdigest()

def now():
    return datetime.datetime.now(datetime.timezone.utc).isoformat()

def tree(d, skip_godot=False):
    d = Path(d)
    if not d.exists():
        return None
    return {str(f.relative_to(d)):sha(f) for f in sorted(d.rglob('*'))
            if f.is_file() and not (skip_godot and f.relative_to(d).parts[0] == '.godot')}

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

def extract(head, snap):
    archive = subprocess.check_output(['git','archive',head,'--']+FIXED,cwd=ROOT)
    snap.mkdir()
    with tarfile.open(fileobj=io.BytesIO(archive)) as tar:
        for m in tar.getmembers():
            assert not m.issym() and not m.islnk() and '..' not in Path(m.name).parts
            target = snap/m.name
            if m.isdir(): target.mkdir(parents=True,exist_ok=True)
            elif m.isfile():
                target.parent.mkdir(parents=True,exist_ok=True)
                target.write_bytes(tar.extractfile(m).read())
    for rel in [str(f.relative_to(snap)) for f in snap.rglob('*') if f.is_file()]:
        assert (snap/rel).read_bytes() == subprocess.check_output(['git','show',head+':'+rel],cwd=ROOT), rel

def bind_cache(snap):
    """Copy the existing SVG texture cache (source MD5 must match). Every .import (the B04 ones included) already
    names its cache; an .import without path= is an error."""
    imported = snap/'.godot/imported'
    imported.mkdir(parents=True)
    binding = []
    for imp in sorted(snap.rglob('*.svg.import')):
        rel = str(imp.relative_to(snap))
        m = re.search(r'path="res://(\.godot/imported/[^"]+\.ctex)"',imp.read_text())
        assert m, ('.import without a cache path', rel)
        cache = ROOT/m.group(1)
        md5f = cache.with_suffix('.md5')
        svg = imp.with_suffix('')
        src_md5 = hashlib.md5(svg.read_bytes()).hexdigest()
        rec = re.search(r'source_md5="([0-9a-f]+)"',md5f.read_text())
        assert rec and rec.group(1) == src_md5, ('cache does not match source',svg)
        shutil.copyfile(cache,imported/cache.name)
        shutil.copyfile(md5f,imported/md5f.name)
        binding.append({'source':str(svg.relative_to(snap)),'source_sha256':sha(svg),'cache':m.group(1),
            'cache_sha256':sha(imported/cache.name),'source_md5_matches':True})
    return binding

def profile(writable_snap):
    """HOME reads/writes denied except this run dir (+ engine app for reads); snapshots write-denied except
    their .godot (or entirely writable for the one being imported); both default save roots write-denied."""
    p = '(version 1)\n(allow default)\n'
    for home_root in home_roots:
        p += '(deny file-read* (require-all (subpath '+json.dumps(home_root,ensure_ascii=False)+') '+''.join(
            '(require-not (subpath '+json.dumps(str(x),ensure_ascii=False)+')) ' for x in [E,APP])+'))\n'
        p += '(deny file-write* (require-all (subpath '+json.dumps(home_root,ensure_ascii=False)+') (require-not (subpath '+json.dumps(str(E),ensure_ascii=False)+'))))\n'
    for side,snap in SNAPS.items():
        if side == writable_snap:
            continue
        p += '(deny file-write* (require-all (subpath '+json.dumps(str(snap),ensure_ascii=False)+') (require-not (subpath '+json.dumps(str(snap/'.godot'),ensure_ascii=False)+'))))\n'
    for d in defaults:
        p += '(deny file-write* (subpath '+json.dumps(d,ensure_ascii=False)+'))\n'
    return p

spec = importlib.util.spec_from_file_location('guard',E/'drivers/launch_guard.py') if (E/'drivers/launch_guard.py').exists() else None

if MODE == 'prepare':
    assert not any(s.exists() for s in SNAPS.values()), 'Do not overwrite fixed input'
    assert len(SVGS) == 446, ('B04 copies', len(SVGS))
    head = subprocess.check_output(['git','rev-parse','HEAD'],cwd=ROOT,text=True).strip()
    status = subprocess.check_output(['git','status','--porcelain','--untracked-files=all','--']+FIXED,cwd=ROOT,text=True).splitlines()
    changed = sorted(l[3:] for l in status)
    uid_only = [c for c in changed if c.endswith('.uid')]
    assert [c for c in changed if not c.endswith('.uid')] == sorted(OVERLAY), changed
    # importer gate (write-free): copies, .import settings, table and record against the research package
    chk = subprocess.run(['/usr/bin/python3','-B',str(ROOT/IMPORTER[0]),str(RESEARCH),'--check'],cwd=ROOT,
        capture_output=True,text=True,timeout=300)
    importer = {'argv':['/usr/bin/python3','-B',IMPORTER[0],str(RESEARCH),'--check'],'exit':chk.returncode,
        'stdout':chk.stdout[-4000:],'stderr':chk.stderr[-4000:],
        'files':[{'path':p,'sha256':sha(ROOT/p),'git_status':subprocess.check_output(['git','status','--porcelain','--',p],cwd=ROOT,text=True).strip()} for p in IMPORTER]}
    put('importer-check.json',importer)
    assert chk.returncode == 0, 'importer --check'
    files = {}
    for side,snap in SNAPS.items():
        extract(head,snap)
        files[side] = {'base':'git archive '+head,'byte_equal_to_head':True}
    over = []
    for rel in OVERLAY:
        src = ROOT/rel
        in_head = subprocess.run(['git','cat-file','-e',head+':'+rel],cwd=ROOT).returncode == 0
        dst = SNAPS['after']/rel
        dst.parent.mkdir(parents=True,exist_ok=True)
        shutil.copyfile(src,dst)
        over.append({'path':rel,'sha256':sha(dst),'bytes':dst.stat().st_size,'in_head':in_head,
            'head_sha256':hashlib.sha256(subprocess.check_output(['git','show',head+':'+rel],cwd=ROOT)).hexdigest() if in_head else None})
    binding = {side:bind_cache(snap) for side,snap in SNAPS.items()}
    bset = {b['source'] for b in binding['before']}
    put('import-cache-binding.json',{'method':'copy only the SVG texture cache whose .md5 source_md5 equals the snapshot SVG (both sides; every .import names its cache); no script cache',
        'from':str(ROOT/'.godot/imported'),'engine_sha256':sha(GODOT),
        'count':{k:len(v) for k,v in binding.items()},'files_before':binding['before'],
        'after_extra':[b for b in binding['after'] if b['source'] not in bset],
        'after_common_equals_before':[b for b in binding['after'] if b['source'] in bset] == binding['before']})
    assert len(binding['after']) - len(binding['before']) == 446
    # reference previews (1x canvas) from the delivery ZIP, for the raster comparison only
    assert sha(ZIP[0]) == ZIP[1], 'delivery ZIP sha256'
    ref = E/'reference'
    ref.mkdir()
    refs = []
    with zipfile.ZipFile(ZIP[0]) as z:
        zs = dict(reversed(l.split('  ',1)) for l in z.read('SHA256SUMS').decode().splitlines())
        for r in REFS:
            m = 'previews/%s.png' % r
            b = z.read(m)
            assert hashlib.sha256(b).hexdigest() == zs[m], m
            name = r.replace('/','__')+'.png'
            (ref/name).write_bytes(b)
            refs.append({'zip_member':m,'sha256':zs[m],'file':'reference/'+name,'texture':'res://%s/%s.svg' % (B04,r)})
    put('reference-previews.json',{'zip':str(ZIP[0].relative_to(RESEARCH.parent)),'zip_sha256':ZIP[1],
        'use':'raster comparison reference only (not product assets)','files':refs})
    guard_bytes = subprocess.check_output(['git','show',REF_SOURCE+':docs/ft02/ft02_launch_guard.py'],cwd=ROOT)
    (E/'drivers/launch_guard.py').write_bytes(guard_bytes)
    put('fixed-input.json',{'snapshot_commit':head,'selection':FIXED,'snapshots':files,'overlay_after':over,
        'overlay_counts':{'code':len(CODE),'svg':len(SVGS),'import':len(IMPORTS)},
        'worktree_changes_in_selection':changed,'untracked_uid_ignored':uid_only,
        'outside_selection':importer['files'],
        'reference_source':REF_SOURCE,'guard_sha256':hashlib.sha256(guard_bytes).hexdigest(),
        'engine_path':str(GODOT),'engine_sha256':sha(GODOT),
        'before_files':[{'path':k,'sha256':v} for k,v in tree(SNAPS['before'],True).items()],
        'after_files':[{'path':k,'sha256':v} for k,v in tree(SNAPS['after'],True).items()]})
    spec = importlib.util.spec_from_file_location('guard',E/'drivers/launch_guard.py')

guard = importlib.util.module_from_spec(spec)
spec.loader.exec_module(guard)
defaults = guard.default_protected(os.environ)
real_home = pwd.getpwuid(os.getuid()).pw_dir
home_roots = sorted({real_home,os.environ.get('HOME',real_home)})

def spawn_fn(label, profile_name, cwd, env=None, extra=None):
    timing = {}
    def spawn(argv):
        actual = ['/usr/bin/sandbox-exec','-f',str(E/profile_name)]+argv
        put(label+'-argv.json',{'guard_argv':argv,'actual_argv':actual,'cwd':str(cwd),'watchdog_s':WATCHDOG_S,
            'sandbox_profile':profile_name,'sandbox_profile_sha256':sha(E/profile_name),
            'env_HOME':(env or os.environ).get('HOME'),'wrapper_sha256':sha(Path(__file__).resolve()),**(extra or {})})
        with open(E/(label+'-stdout.txt'),'w') as so, open(E/(label+'-stderr.txt'),'w') as se:
            t0 = time.monotonic()
            p = subprocess.Popen(actual,cwd=cwd,stdout=so,stderr=se,text=True,env=env)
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
    return spawn,timing

if MODE == 'prepare':
    for name,w in [('run-protection.sb',None),('import-before.sb','before'),('import-after.sb','after')]:
        (E/name).write_text(profile(w))
    put('isolation.json',{'HOME_identity_changed':'runs: no; import steps: HOME=<run>/import-home-<side> (editor settings/cache land in the run dir)',
        'method':'sandbox-exec: deny child HOME reads/writes except this run dir and the read-only pinned engine app; deny writes to both default save roots and to each snapshot except its .godot (import profiles: the snapshot being imported is writable, the other is not)',
        'home_roots':home_roots,'read_exceptions':[str(E),str(APP)],'write_exception':str(E),
        'profiles':{n:sha(E/n) for n in ['run-protection.sb','import-before.sb','import-after.sb']},
        'default_roots':defaults,'default_dir_check':'metadata only (mode/size/mtime/inode/nlink), contents never read'})
    gate('prepare')
    put('default-baseline.json',metadata(defaults))
    canary_dir = E.parent/(E.name+'-home-canary')
    canary_dir.mkdir(exist_ok=False)
    canary = canary_dir/'own-marker.txt'
    canary.write_text('FT09 art batch D self-owned HOME boundary canary\n')
    before = {'sha256':sha(canary),'mtime_ns':canary.stat().st_mtime_ns}
    code = 'import pathlib,sys; p=pathlib.Path(sys.argv[1]); denied=[]\nfor mode in ["r","w"]:\n try:\n  with p.open(mode) as f: f.read() if mode=="r" else f.write("bad")\n except PermissionError: denied.append(mode)\nprint(denied); assert denied==["r","w"]'
    argv = ['/usr/bin/sandbox-exec','-f',str(E/'run-protection.sb'),'/usr/bin/python3','-I','-c',code,str(canary)]
    r = subprocess.run(argv,cwd=E,capture_output=True,text=True,timeout=15)
    after = {'sha256':sha(canary),'mtime_ns':canary.stat().st_mtime_ns}
    put('home-canary.json',{'argv':argv,'exit':r.returncode,'stdout':r.stdout,'stderr':r.stderr,'before':before,'after':after,'unchanged':before==after})
    assert r.returncode == 0 and before == after
    print('prepare PASS: importer --check + before/after snapshots + texture cache + reference previews + HOME read/write canary; no engine launched')
elif MODE == 'import':
    side = sys.argv[2]
    snap = SNAPS[side]
    label = 'import-'+side
    assert not (E/(label+'-result.json')).exists(), 'Preserve prior result; do not overwrite'
    (E/label).mkdir(exist_ok=False)
    home = E/('import-home-'+side)
    home.mkdir(exist_ok=False)
    gate(label)
    pre = tree(snap,True)
    pre_cache = tree(snap/'.godot/imported')
    dbefore = metadata(defaults)
    env = dict(os.environ,HOME=str(home))
    spawn,timing = spawn_fn(label,'import-'+side+'.sb',snap,env)
    status,result = guard.run(str(GODOT),str(E/label/'save'),defaults,['--headless','--path',str(snap),'--import'],spawn)
    dafter = metadata(defaults)
    gate('after-'+label)
    post = tree(snap,True)
    post_cache = tree(snap/'.godot/imported')
    added = sorted(k for k in post if k not in pre)
    removed = sorted(k for k in pre if k not in post)
    changed = sorted(k for k in pre if k in post and pre[k] != post[k])
    cache_changed = sorted(k for k in pre_cache if post_cache.get(k) != pre_cache[k])
    cache_added = sorted(k for k in post_cache if k not in pre_cache)
    err = (E/(label+'-stderr.txt')).read_text()
    errors = [l for l in err.splitlines() if re.search(r'SCRIPT ERROR|ERROR:|Parse Error',l)]
    fatal = [l for l in errors if re.search(r'SCRIPT ERROR|Parse Error',l)]
    rec = {'snapshot':str(snap.relative_to(E)),'added':added,'removed':removed,'changed':changed,
           'added_non_uid':[a for a in added if not a.endswith('.uid')],
           'bound_cache_changed':cache_changed,'cache_added':cache_added,
           'home_files':sorted(str(f.relative_to(home)) for f in home.rglob('*') if f.is_file()),
           'stderr_error_lines':errors,'defaults_identical':dbefore == dafter}
    ok = status == 'SPAWNED' and result[1] == 0 and not timing.get('watchdog_fired') and not fatal \
        and not removed and not changed and not rec['added_non_uid'] and not cache_changed \
        and dbefore == dafter
    if side == 'after':
        bad = []
        for rel in IMPORTS:
            txt = (snap/rel).read_text()
            m = re.search(r'path="res://(\.godot/imported/[^"]+\.ctex)"',txt)
            if not (m and (snap/m.group(1)).exists() and all(s in txt for s in ['mipmaps/generate=true','compress/mode=0','svg/scale=2.0'])):
                bad.append(rel)
        rec['b04_imports'] = {'count':len(IMPORTS),'unchanged_by_import':not [r for r in IMPORTS if r in changed],
            'ctex_present_and_params_kept':not bad,'bad':bad}
        ok = ok and not bad
    put(label+'-tree-diff.json',rec)
    put('snapshot-'+side+'-manifest.json',{'taken':'after '+label,'files':[{'path':k,'sha256':v} for k,v in post.items()]})
    put(label+'-result.json',{'pass':ok,'status':'PASS' if ok else 'FAIL; STOP','guard_status':status,
        'exit':result[1] if status == 'SPAWNED' else None,'fatal_stderr':fatal,**timing})
    print(label,'PASS' if ok else 'NOT PASS; STOP',timing,{k:rec[k] for k in ('changed','added_non_uid','bound_cache_changed')},
          'added',len(added),'cache_added',len(cache_added),'errors',errors[:8])
    sys.exit(0 if ok else 1)
elif MODE == 'run':
    label,side,key,extra = sys.argv[2],sys.argv[3],sys.argv[4],sys.argv[5:]
    snap = SNAPS[side]
    manifest = E/('snapshot-'+side+'-manifest.json')
    assert manifest.exists(), 'import step first'
    assert not (E/(label+'-result.json')).exists(), 'Preserve prior result; do not overwrite'
    (E/label).mkdir(exist_ok=False)
    out = E/label
    if key == 'shots':
        script = str(SHOTS)
        engine = ['--path',str(snap),'--script',script]
        info = {'kind':'shots (windowed, SubViewport channel)','driver':'drivers/artD_shots.gd','driver_sha256':sha(SHOTS)}
        extra = ['--side='+side,'--ref='+str(E/'reference')]+extra
        game = ['--scratch='+str(out/'scratch'),'--out='+str(out/'result.json'),'--screens='+str(out/'screens')]+extra
    else:
        assert (snap/RUNNERS[key]).exists(), ('runner not in this snapshot', key, side)
        engine = ['--headless','--path',str(snap),'--script',RUNNERS[key]]
        info = {'kind':'regression (headless)','runner':RUNNERS[key],'runner_sha256':sha(snap/RUNNERS[key])}
        (out/'scratch').mkdir()
        game = ['--scratch='+str(out/'scratch'),'--out='+str(out/'result.json')]+(
            [] if key in SCRATCH_OUT else ['--screens='+str(out/'screens')])+extra
    gate(label)
    before = metadata(defaults)
    put(label+'-default-before.json',before)
    spawn,timing = spawn_fn(label,'run-protection.sb',snap,None,info)
    status,result = guard.run(str(GODOT),str(out/'save'),defaults,engine+['++']+game,spawn)
    after = metadata(defaults)
    put(label+'-default-after.json',after)
    put(label+'-default-comparison.json',{'metadata_identical':before==after,'contents_read':False})
    gate('after-'+label)
    files = json.loads(manifest.read_text())['files']
    changed = [m['path'] for m in files if sha(snap/m['path']) != m['sha256']]
    put(label+'-input-integrity.json',{'manifest':manifest.name,'changed_files':changed,'unchanged':not changed})
    err = (E/(label+'-stderr.txt')).read_text()
    errors = [l for l in err.splitlines() if re.search(r'SCRIPT ERROR|ERROR:|Parse Error',l)]
    allowed = ALLOWED_STDERR.get(key,[])
    unexpected = [l for l in errors if l not in allowed]
    declared = KNOWN_FAIL.get(key)
    rf = out/'result.json'
    rec = json.loads(rf.read_text()) if rf.exists() else None
    failed = [str(r.get('id',r.get('case','')))+' '+r['name'] if (r.get('id') or r.get('case')) else r['name']
              for r in rec['results'] if not r['ok']] if rec else None
    clean = status == 'SPAWNED' and not timing.get('watchdog_fired') and not unexpected
    engine_ok = clean and result[1] == (1 if declared else 0)
    ok = engine_ok and before == after and not changed and rec is not None and rec['checks'] > 0 and (
        failed == declared if declared else rec['failures'] == 0)
    verdict = ('PASS (declared pre-existing failure only)' if declared else 'PASS') if ok else (
        'INCOMPLETE (watchdog)' if timing.get('watchdog_fired') else 'FAIL; STOP')
    put(label+'-result.json',{'pass':ok,'status':verdict,
        'guard_status':status,'engine_ok':engine_ok,'stderr_error_lines':errors,'stderr_allowed':allowed,
        'stderr_unexpected':unexpected,'defaults_identical':before==after,'snapshot_unchanged':not changed,
        'declared_failures':declared,'checks':rec and rec['checks'],'failures':rec and rec['failures'],'failed':failed,**timing})
    print(label,verdict,timing,{'checks':rec and rec['checks'],'failed':(failed or [])[:20]},err[-1500:])
    sys.exit(0 if ok else 1)
else:
    raise SystemExit('unknown mode')
