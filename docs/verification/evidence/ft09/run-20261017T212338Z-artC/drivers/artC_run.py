"""FT09 art batch C evidence wrapper (v005 C1/S1/C3/G2/G3 day/r0 building increments). Same procedure as batches
A/B (ft09/run-20261017T100308Z-artB/drivers/artB_run.py); differences: the overlay (field_view.gd, generated
art_v005.gd, five v005 SVGs and their .import templates), the SVG cache binding skips the new .import templates
(no cache exists yet; the import step creates it), the after-import copies the five engine-written .import files
back to the worktree, and prepare copies the package previews (ZIP members, checked against the ZIP's SHA256SUMS)
into reference/ for the raster comparison (the sandboxed engine cannot read the research directory).
Two snapshots of the same selection (FIXED):
  source-before = `git archive HEAD` (no overlay; asserted byte-equal to HEAD)
  source-after  = the same archive + the batch-C overlay (OVERLAY, copied from the worktree and hashed; the
                  worktree's only non-.uid changes inside FIXED must be exactly these files)
prepare: both snapshots; SVG texture cache bound by source MD5; guard from 3dc7983; sandbox profiles; HOME
  read/write canary; default-dir metadata baseline; reference previews. No engine.
import <before|after>: pinned editor engine `--headless --path <snapshot> --import` with HOME=<run>/import-home-<side>
  (sandboxed). Records every snapshot file the importer added or changed (outside .godot).
run <label> <before|after> <shots|runner key> [args]: process gate before/after, sandboxed real-path engine via
  guard.run, 600 s watchdog, default-dir metadata compare (contents never read), snapshot integrity against the
  post-import manifest. shots = windowed drivers/artC_shots.gd; runner keys = the committed headless runners.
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
           'm1fb':'tests/formal/m1_feedback_runner.gd','ft03m':'tests/formal/ft03_model_runner.gd'}
SHOTS = E/'drivers/artC_shots.gd'
FIXED = ['project.godot','formal_main.tscn','src/formal','content','assets/formal','tests/formal']
KINDS = ['C1','S1','C3','G2','G3']
SVGS = ['assets/formal/art-v005/buildings/%s-r0-day-v005-proposal.svg' % k for k in KINDS]
IMPORTS = [s+'.import' for s in SVGS]
OVERLAY = ['src/formal/ui/field_view.gd','src/formal/ui/art_v005.gd']+SVGS+IMPORTS
ZIP = (RESEARCH/'RI-P5-formal-art-draft/deliveries/FT09-B03-redraw-v006-grassland.zip',
       '257144f30584523f9fdce40f8c87bb65a8c4e8a3d02d720f693e9cf098612ecf')
# Declared exception (as ir03): ft03_model_runner t09 feeds a deliberately non-JSON save; only this line.
FT03M_STDERR = "ERROR: Parse JSON failed. Error at line 0: Expected 'true', 'false', or 'null', got 'not'"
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
    """Copy the existing SVG texture cache (source MD5 must match). New .import templates (no path= yet: the five
    v005 files in the after overlay) are not bound; the import step creates their cache."""
    imported = snap/'.godot/imported'
    imported.mkdir(parents=True)
    binding, unbound = [], []
    for imp in sorted(snap.rglob('*.svg.import')):
        rel = str(imp.relative_to(snap))
        m = re.search(r'path="res://(\.godot/imported/[^"]+\.ctex)"',imp.read_text())
        if not m:
            assert rel in IMPORTS, ('unbound .import outside the overlay', rel)
            unbound.append(rel)
            continue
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
    return binding, unbound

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
    head = subprocess.check_output(['git','rev-parse','HEAD'],cwd=ROOT,text=True).strip()
    status = subprocess.check_output(['git','status','--porcelain','--untracked-files=all','--']+FIXED,cwd=ROOT,text=True).splitlines()
    changed = sorted(l[3:] for l in status)
    uid_only = [c for c in changed if c.endswith('.uid')]
    assert [c for c in changed if not c.endswith('.uid')] == sorted(OVERLAY), changed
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
    put('import-cache-binding.json',{'method':'copy only the SVG texture cache whose .md5 source_md5 equals the snapshot SVG; no script cache; new v005 .import templates are left for the import step',
        'from':str(ROOT/'.godot/imported'),'engine_sha256':sha(GODOT),
        'count':{k:len(v[0]) for k,v in binding.items()},'files':binding['before'][0],
        'after_bound_equals_before':binding['after'][0] == binding['before'][0],
        'unbound_new_templates':{k:v[1] for k,v in binding.items()}})
    # reference previews (1x canvas) from the delivery ZIP, for the raster comparison only
    assert sha(ZIP[0]) == ZIP[1], 'delivery ZIP sha256'
    ref = E/'reference'
    ref.mkdir()
    refs = []
    with zipfile.ZipFile(ZIP[0]) as z:
        zs = dict(reversed(l.split('  ',1)) for l in z.read('SHA256SUMS').decode().splitlines())
        for k in KINDS:
            m = 'increments/v005-proposal/previews/%s-r0-day.png' % k
            b = z.read(m)
            assert hashlib.sha256(b).hexdigest() == zs[m], m
            (ref/(k+'-r0-day.png')).write_bytes(b)
            refs.append({'zip_member':m,'sha256':zs[m],'file':'reference/%s-r0-day.png' % k})
    put('reference-previews.json',{'zip':str(ZIP[0].relative_to(RESEARCH.parent)),'zip_sha256':ZIP[1],
        'use':'raster comparison reference only (not product assets)','files':refs})
    guard_bytes = subprocess.check_output(['git','show',REF_SOURCE+':docs/ft02/ft02_launch_guard.py'],cwd=ROOT)
    (E/'drivers/launch_guard.py').write_bytes(guard_bytes)
    put('fixed-input.json',{'snapshot_commit':head,'selection':FIXED,'snapshots':files,'overlay_after':over,
        'worktree_changes_in_selection':changed,'untracked_uid_ignored':uid_only,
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
    canary.write_text('FT09 art batch C self-owned HOME boundary canary\n')
    before = {'sha256':sha(canary),'mtime_ns':canary.stat().st_mtime_ns}
    code = 'import pathlib,sys; p=pathlib.Path(sys.argv[1]); denied=[]\nfor mode in ["r","w"]:\n try:\n  with p.open(mode) as f: f.read() if mode=="r" else f.write("bad")\n except PermissionError: denied.append(mode)\nprint(denied); assert denied==["r","w"]'
    argv = ['/usr/bin/sandbox-exec','-f',str(E/'run-protection.sb'),'/usr/bin/python3','-I','-c',code,str(canary)]
    r = subprocess.run(argv,cwd=E,capture_output=True,text=True,timeout=15)
    after = {'sha256':sha(canary),'mtime_ns':canary.stat().st_mtime_ns}
    put('home-canary.json',{'argv':argv,'exit':r.returncode,'stdout':r.stdout,'stderr':r.stderr,'before':before,'after':after,'unchanged':before==after})
    assert r.returncode == 0 and before == after
    print('prepare PASS: before/after snapshots + texture cache + reference previews + HOME read/write canary; no engine launched')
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
    expect_changed = sorted(IMPORTS) if side == 'after' else []
    err = (E/(label+'-stderr.txt')).read_text()
    errors = [l for l in err.splitlines() if re.search(r'SCRIPT ERROR|ERROR:|Parse Error',l)]
    fatal = [l for l in errors if re.search(r'SCRIPT ERROR|Parse Error',l)]
    rec = {'snapshot':str(snap.relative_to(E)),'added':added,'removed':removed,'changed':changed,
           'added_non_uid':[a for a in added if not a.endswith('.uid')],
           'bound_cache_changed':cache_changed,'cache_added':cache_added,
           'home_files':sorted(str(f.relative_to(home)) for f in home.rglob('*') if f.is_file()),
           'stderr_error_lines':errors,'defaults_identical':dbefore == dafter}
    ok = status == 'SPAWNED' and result[1] == 0 and not timing.get('watchdog_fired') and not fatal \
        and not removed and changed == expect_changed and not rec['added_non_uid'] and not cache_changed \
        and dbefore == dafter
    if side == 'after':
        rec['svg_imports'] = {}
        for rel in IMPORTS:
            txt = (snap/rel).read_text()
            m = re.search(r'path="res://(\.godot/imported/[^"]+\.ctex)"',txt)
            row = {'template_sha256':pre[rel],'engine_written_sha256':post[rel],
                'ctex':m and m.group(1),'ctex_exists':bool(m) and (snap/m.group(1)).exists(),
                'ctex_sha256':sha(snap/m.group(1)) if m and (snap/m.group(1)).exists() else None,
                'uid':(re.search(r'uid="([^"]+)"',txt) or [None,None])[1],
                'params_kept':all(s in txt for s in ['mipmaps/generate=true','compress/mode=0','svg/scale=2.0'])}
            rec['svg_imports'][rel] = row
            ok = ok and row['ctex_exists'] and row['params_kept']
        if ok:
            for rel in IMPORTS:
                assert sha(ROOT/rel) == pre[rel], ('worktree .import changed since prepare', rel)
                shutil.copyfile(snap/rel,ROOT/rel)
                rec['svg_imports'][rel]['copied_to_worktree'] = True
                rec['svg_imports'][rel]['worktree_sha256_after_copy'] = sha(ROOT/rel)
    put(label+'-tree-diff.json',rec)
    put('snapshot-'+side+'-manifest.json',{'taken':'after '+label,'files':[{'path':k,'sha256':v} for k,v in post.items()]})
    put(label+'-result.json',{'pass':ok,'status':'PASS' if ok else 'FAIL; STOP','guard_status':status,
        'exit':result[1] if status == 'SPAWNED' else None,'fatal_stderr':fatal,**timing})
    print(label,'PASS' if ok else 'NOT PASS; STOP',timing,{k:rec[k] for k in ('changed','added_non_uid','bound_cache_changed')},
          'added',len(added),'errors',errors[:8])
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
        info = {'kind':'shots (windowed, SubViewport channel)','driver':'drivers/artC_shots.gd','driver_sha256':sha(SHOTS)}
        extra = ['--side='+side,'--ref='+str(E/'reference')]+extra
    else:
        engine = ['--headless','--path',str(snap),'--script',RUNNERS[key]]
        info = {'kind':'regression (headless)','runner':RUNNERS[key],'runner_sha256':sha(snap/RUNNERS[key])}
    gate(label)
    before = metadata(defaults)
    put(label+'-default-before.json',before)
    spawn,timing = spawn_fn(label,'run-protection.sb',snap,None,info)
    game = ['--scratch='+str(out/'scratch'),'--out='+str(out/'result.json'),'--screens='+str(out/'screens')]+extra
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
    allowed = [FT03M_STDERR] if key == 'ft03m' else []
    unexpected = [l for l in errors if l not in allowed]
    rf = out/'result.json'
    rec = json.loads(rf.read_text()) if rf.exists() else None
    failed = [r['name'] for r in rec['results'] if not r['ok']] if rec else None
    engine_ok = status == 'SPAWNED' and result[1] == 0 and not timing.get('watchdog_fired') and not unexpected
    ok = engine_ok and before == after and not changed and rec is not None and rec['checks'] > 0 and rec['failures'] == 0
    put(label+'-result.json',{'pass':ok,
        'status':'PASS' if ok else ('INCOMPLETE (watchdog)' if timing.get('watchdog_fired') else 'FAIL; STOP'),
        'guard_status':status,'engine_ok':engine_ok,'stderr_error_lines':errors,'stderr_allowed':allowed,
        'stderr_unexpected':unexpected,'defaults_identical':before==after,'snapshot_unchanged':not changed,
        'checks':rec and rec['checks'],'failures':rec and rec['failures'],'failed':failed,**timing})
    print(label,'PASS' if ok else 'NOT PASS; STOP',timing,{'checks':rec and rec['checks'],'failed':failed},err[-1500:])
    sys.exit(0 if ok else 1)
else:
    raise SystemExit('unknown mode')
