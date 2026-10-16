"""FT05 R-V1 wrapper: PM minimal performance rerun (research copy; no product edit, no commits).
prepare: git archive fa40e43 (fixed source, no product overlay), copy the original blayer equivalence
driver and 3dc7983 reference into drivers/, overlay them plus the new layered driver rv1_dense.gd,
check the snapshot equals the blayer snapshot file-for-file (only rv1_dense.gd extra), hash
everything, SVG texture cache bound by source MD5, FT-02 launch guard, sandbox profile, HOME
read/write canary, default-dir metadata baseline. Never calls or rewrites the blayer wrapper.
parse <runner> | run <label> <runner> [args]: process gate before/after (also load average and the
top CPU rows), sandboxed real-path engine via guard.run, 600 s watchdog, default-dir metadata compare
(contents never read), snapshot integrity, STOP on any engine error or failed check.
compare <name> <a> <b> [...]: result.json files equal to the first after dropping wall-clock keys.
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
SNAP_COMMIT = 'fa40e43efd6586c590c37b32bc87bc60cb787b72'
REF_SOURCE = '3dc798364fef9456c7c55b8fafbb5ecc19fed844'
BLAYER = E.parent/'run-20261016T091913Z-blayer'
SNAP = E/'source'
GODOT = (ROOT/'.tools/godot-macos/Godot.app/Contents/MacOS/Godot').resolve()
APP = GODOT.parents[2]
PRODUCT = 'src/formal/model/operating_step.gd'
PRODUCT_SHA = '816f543005eb0017d1e7ada04ef35cad625b78fed1c1d317ec26b78f7471b06f'
DRIVER = 'tests/formal/ft05_equiv.gd'
REF = 'tests/formal/ft05_ref_operating_step.gd'
RV1 = 'tests/formal/rv1_dense.gd'
RUNNERS = {'equiv':DRIVER,'rv1':RV1}
FIXED = ['project.godot','formal_main.tscn','src/formal','content','assets/formal','tests/formal']
OVERLAYS = {DRIVER:E/'drivers/ft05_equiv.gd',REF:E/'drivers/ft05_ref_operating_step.gd',RV1:E/'drivers/rv1_dense.gd'}
CLOCK_KEYS = {'timing','measurements','measures','elapsed_ms'}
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
    load = subprocess.check_output(['sysctl','-n','vm.loadavg'],text=True).strip()
    top = subprocess.check_output(['ps','-Ao','pid=,pcpu=,comm=','-r'],text=True).splitlines()[:8]
    put(label+'-process-gate.json',{'utc':now(),'games':games,'clear':not games,
        'pattern':'/Contents/MacOS/(Godot|Energy)|EF-P5-TEST','loadavg':load,'top_cpu':[r.strip() for r in top]})
    assert not games, 'Game/editor instance active; no launch (wait for the coordinator)'

def strip(o):
    if isinstance(o,dict): return {k:strip(v) for k,v in o.items() if k not in CLOCK_KEYS}
    if isinstance(o,list): return [strip(v) for v in o]
    return o

if MODE == 'compare':
    name = sys.argv[2]
    paths = [Path(x) if Path(x).is_absolute() else E/x for x in sys.argv[3:]]
    recs = [json.loads(p.read_text()) for p in paths]
    base = strip(recs[0])
    names = [[(r['name'],r['ok']) for r in x['results']] for x in recs]
    rec = {'files':[{'path':str(p),'sha256':sha(p),'checks':len(n),'failures':x['failures'],
                     'identical_to_first_without_clock':strip(x) == base,'result_names_and_ok_identical':n == names[0]}
                    for p,x,n in zip(paths,recs,names)],
           'dropped_keys':sorted(CLOCK_KEYS)}
    rec['all_identical_without_clock'] = all(f['identical_to_first_without_clock'] for f in rec['files'])
    put('compare-%s.json' % name,rec)
    print(json.dumps(rec,indent=1))
    sys.exit(0 if rec['all_identical_without_clock'] else 1)

if MODE == 'prepare':
    assert not SNAP.exists(), 'Do not overwrite fixed input'
    blayer = json.loads((BLAYER/'fixed-input.json').read_text())
    bfiles = {m['path']:m['sha256'] for m in blayer['files']}
    for rel,src in OVERLAYS.items():
        if rel == RV1: continue
        shutil.copyfile(BLAYER/'drivers'/src.name,src)
        assert sha(src) == bfiles[rel], ('original control driver changed',rel)
    archive = subprocess.check_output(['git','archive',SNAP_COMMIT,'--']+FIXED,cwd=ROOT)
    SNAP.mkdir()
    with tarfile.open(fileobj=io.BytesIO(archive)) as tar:
        for m in tar.getmembers():
            assert not m.issym() and not m.islnk() and '..' not in Path(m.name).parts
            target = SNAP/m.name
            if m.isdir(): target.mkdir(parents=True,exist_ok=True)
            elif m.isfile():
                target.parent.mkdir(parents=True,exist_ok=True)
                target.write_bytes(tar.extractfile(m).read())
    assert sha(SNAP/PRODUCT) == PRODUCT_SHA, 'fa40e43 operating_step.gd is not the B-layer version'
    rows = []
    for rel,src in OVERLAYS.items():
        before = sha(SNAP/rel) if (SNAP/rel).exists() else None
        shutil.copyfile(src,SNAP/rel)
        rows.append({'path':rel,'from':str(src),'snapshot_before_sha256':before,'overlay_sha256':sha(SNAP/rel)})
    ref_bytes = subprocess.check_output(['git','show',REF_SOURCE+':'+PRODUCT],cwd=ROOT)
    assert (SNAP/REF).read_bytes() == ref_bytes, 'reference copy differs from 3dc7983'
    inputs = [{'path':str(f.relative_to(SNAP)),'sha256':sha(f),'bytes':f.stat().st_size}
              for f in sorted(SNAP.rglob('*')) if f.is_file()]
    mine = {m['path']:m['sha256'] for m in inputs}
    extra = sorted(set(mine)-set(bfiles))
    missing = sorted(set(bfiles)-set(mine))
    differ = sorted(p for p in set(mine)&set(bfiles) if mine[p] != bfiles[p])
    same = {'blayer_fixed_input':str(BLAYER/'fixed-input.json'),'blayer_snapshot_commit':blayer['snapshot_commit'],
            'extra':extra,'missing':missing,'differ':differ,
            'identical_except_rv1_driver':extra == [RV1] and not missing and not differ}
    assert same['identical_except_rv1_driver'], same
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
    put('fixed-input.json',{'snapshot_commit':SNAP_COMMIT,'selection':FIXED,'reference_source':REF_SOURCE,
        'product_overlay':None,'product_sha256':PRODUCT_SHA,'overlay':{'utc':now(),'files':rows,
        'reference_equals_3dc7983':True},'same_as_blayer_snapshot':same,'files':inputs,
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
    canary.write_text('FT05 R-V1 self-owned HOME boundary canary\n')
    before = {'sha256':sha(canary),'mtime_ns':canary.stat().st_mtime_ns}
    code = 'import pathlib,sys; p=pathlib.Path(sys.argv[1]); denied=[]\nfor mode in ["r","w"]:\n try:\n  with p.open(mode) as f: f.read() if mode=="r" else f.write("bad")\n except PermissionError: denied.append(mode)\nprint(denied); assert denied==["r","w"]'
    argv = ['/usr/bin/sandbox-exec','-f',str(E/'home-and-default-protection.sb'),'/usr/bin/python3','-I','-c',code,str(canary)]
    r = subprocess.run(argv,cwd=E,capture_output=True,text=True,timeout=15)
    after = {'sha256':sha(canary),'mtime_ns':canary.stat().st_mtime_ns}
    put('home-canary.json',{'argv':argv,'exit':r.returncode,'stdout':r.stdout,'stderr':r.stderr,'before':before,'after':after,'unchanged':before==after})
    assert r.returncode == 0 and before == after
    print('prepare PASS: fa40e43 snapshot == blayer snapshot + rv1 driver; texture cache; HOME read/write canary; no engine launched')
elif MODE == 'reoverlay':
    # Only the new layered driver may be re-bound after a STOP; the control drivers stay byte-fixed.
    manifest = json.loads((E/'fixed-input.json').read_text())
    hist = manifest.setdefault('rv1_overlay_history',[{'version':1,'sha256':sha(E/'drivers/rv1_dense-v1-parsefail.gd'),
        'kept_as':'drivers/rv1_dense-v1-parsefail.gd','stop':'parse-rv1: user func seed() shadowed by the GDScript builtin seed(int)'}])
    before = sha(SNAP/RV1)
    shutil.copyfile(E/'drivers/rv1_dense.gd',SNAP/RV1)
    for m in manifest['files']:
        if m['path'] in (DRIVER,REF): assert sha(SNAP/m['path']) == m['sha256']
        if m['path'] == RV1:
            m['sha256'] = sha(SNAP/RV1)
            m['bytes'] = (SNAP/RV1).stat().st_size
    hist.append({'version':len(hist)+1,'utc':now(),'snapshot_before_sha256':before,'sha256':sha(SNAP/RV1),
                 'wrapper_sha256':sha(Path(__file__).resolve()),'reason':sys.argv[2] if len(sys.argv) > 2 else ''})
    put('fixed-input.json',manifest)
    print('reoverlay rv1 v%d' % hist[-1]['version'],hist[-1]['sha256'][:12])
elif MODE in ('parse','run'):
    if MODE == 'parse':
        label,runner,extra = 'parse-'+sys.argv[2]+(sys.argv[3] if len(sys.argv) > 3 else ''),RUNNERS[sys.argv[2]],[]
    else:
        label,runner,extra = sys.argv[2],RUNNERS[sys.argv[3]],sys.argv[4:]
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
            'runner':runner,'runner_sha256':sha(SNAP/runner),'product_sha256':sha(SNAP/PRODUCT),
            'wrapper_sha256':sha(Path(__file__).resolve())})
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
    engine = ['--headless','--path',str(SNAP)]+(['--check-only'] if MODE == 'parse' else [])+['--script',runner]
    out = E/label
    game = [] if MODE == 'parse' else ['--scratch='+str(out/'scratch'),'--out='+str(out/'result.json'),'--screens='+str(out/'screens')]+extra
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
        ok = ok and rec is not None and rec['failures'] == 0 and rec['checks'] > 0
    put(label+'-result.json',{'pass':ok,
        'status':'PASS' if ok else ('INCOMPLETE (watchdog)' if timing.get('watchdog_fired') else 'FAIL; STOP'),
        'guard_status':status,'engine_ok':engine_ok,'defaults_identical':before==after,
        'input_unchanged':not changed,**summary,**timing})
    print(label,'PASS' if ok else 'NOT PASS; STOP',timing,summary,err[-3000:])
    sys.exit(0 if ok else 1)
else:
    raise SystemExit('unknown mode')
