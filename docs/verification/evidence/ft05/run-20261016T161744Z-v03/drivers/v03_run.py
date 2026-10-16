"""FT05 V03 wrapper, adapted from run-20261016T151750Z-v0607/drivers/v0607_run.py (no commits while it
runs; the new runner stays an untracked working-tree file until the evidence is committed). No product
file is overlaid: every snapshot file except the runner overlay is the HEAD copy, and session.gd,
operating_step.gd, codec.gd, world_store.gd, formal_main.gd and the reference step are re-asserted
byte-equal to HEAD on every overlay.
prepare: git archive HEAD (selection below), overlay only tests/formal/ft05_v03_runner.gd (new file),
hash everything, SVG texture cache bound by source MD5, FT-02 launch guard from 3dc7983, sandbox
profile, HOME read/write canary, default-dir metadata baseline; and the read-only inputs:
  inputs/m1/world-{3,4,5}.json  copied from the archived M1 run (evidence/m1/run-20261015T093548Z/
      package/real-recovery/save), each equal to that run's SHA256SUMS line and to the HEAD blob;
  inputs/demo/p4-save.json, p3-save.json  copied from the read-only demo repositories, each equal to
      the blob at that repository's HEAD;
  all chmod 0444, hashes in inputs/manifest.json.
reoverlay: re-bind the runner overlay after a STOP (every version kept).
parse <runner> | run <label> <runner> [args]: process gate before/after, sandboxed real-path engine via
guard.run, 600 s watchdog, default-dir metadata compare (contents never read), snapshot and inputs
integrity, STOP on any engine error or failed check. Runner v03 always gets --inputs=<run>/inputs;
--prev=<result.json> additionally hashes the previous process's directory before and after.
compare <a> <b>: two result.json files equal after dropping wall-clock fields.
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
PRODUCTS = ROOT.parent
REF_SOURCE = '3dc798364fef9456c7c55b8fafbb5ecc19fed844'
SNAP = E/'source'
INPUTS = E/'inputs'
GODOT = (ROOT/'.tools/godot-macos/Godot.app/Contents/MacOS/Godot').resolve()
APP = GODOT.parents[2]
RUNNER = 'tests/formal/ft05_v03_runner.gd'
RUNNERS = {'v03':RUNNER,'ft05':'tests/formal/ft05_runner.gd','ft04m':'tests/formal/ft04_model_runner.gd',
           'ft04s':'tests/formal/ft04_session_runner.gd','m1':'tests/formal/m1_runner.gd'}
FIXED = ['project.godot','formal_main.tscn','src/formal','content','assets/formal','tests/formal']
HEAD_EQUAL = ['src/formal/session/session.gd','src/formal/model/operating_step.gd','src/formal/save/codec.gd',
              'src/formal/save/world_store.gd','src/formal/formal_main.gd','tests/formal/ft05_ref_noprune_step.gd',
              'tests/formal/ft05_runner.gd']
OVERLAYS = {RUNNER:ROOT/RUNNER}
M1_RUN = 'docs/verification/evidence/m1/run-20261015T093548Z'
M1_SAVE = M1_RUN+'/package/real-recovery/save'
M1_FILES = ['world-3.json','world-4.json','world-5.json']
DEMO = {'p4':('energy-factory-p5','docs/verification/evidence/p4/export-20261010T025401Z/save/save.json'),
        'p3':('energy-factory','docs/verification/evidence/p3/mac-20261009T005623Z/save/save.json')}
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

def tree(d):
    d = Path(d)
    return {str(f.relative_to(d)):sha(f) for f in sorted(d.rglob('*')) if f.is_file()} if d.exists() else None

def gate(label):
    rows = subprocess.check_output(['ps','-axo','pid=,command='],text=True).splitlines()
    games = [r for r in rows if re.search(r'/Contents/MacOS/(Godot|Energy)|EF-P5-TEST',r)
             and not re.search(r'^\s*\d+ (?:/bin/[^ ]+|.*?python[^ /]*|.*?codex|.*?opencode|.*?claude) ',r)]
    put(label+'-process-gate.json',{'utc':now(),'games':games,'clear':not games,
        'pattern':'/Contents/MacOS/(Godot|Energy)|EF-P5-TEST'})
    assert not games, 'Game/editor instance active; no launch'

def overlay(version):
    rows = []
    for rel,src in OVERLAYS.items():
        before = sha(SNAP/rel) if (SNAP/rel).exists() else None
        shutil.copyfile(src,SNAP/rel)
        rows.append({'path':rel,'from':str(src),'snapshot_before_sha256':before,'overlay_sha256':sha(SNAP/rel)})
    shutil.copyfile(ROOT/RUNNER,E/('drivers/ft05_v03_runner-under-test-v%d.gd' % version))
    for rel in HEAD_EQUAL:
        assert (SNAP/rel).read_bytes() == subprocess.check_output(['git','show','HEAD:'+rel],cwd=ROOT), rel+' must stay the HEAD copy'
    tracked = subprocess.run(['git','ls-files','--error-unmatch',RUNNER],cwd=ROOT,capture_output=True).returncode == 0
    return {'version':version,'utc':now(),'files':rows,'runner_tracked_at_head':tracked,
            'equal_to_head':HEAD_EQUAL,'runner_copy':'drivers/ft05_v03_runner-under-test-v%d.gd' % version}

def strip(o):
    if isinstance(o,dict): return {k:strip(v) for k,v in o.items() if k not in CLOCK_KEYS}
    if isinstance(o,list): return [strip(v) for v in o]
    return o

def inputs_check():
    man = json.loads((INPUTS/'manifest.json').read_text())
    rows = [(INPUTS/'m1'/n,r['sha256']) for n,r in man['m1'].items()]+[(INPUTS/'demo'/(k+'-save.json'),r['sha256']) for k,r in man['demo'].items()]
    changed = [str(p.relative_to(E)) for p,h in rows if sha(p) != h or p.stat().st_mode & 0o222]
    return {'changed_or_writable':changed,'unchanged':not changed,'files':len(rows)}

if MODE == 'compare':
    a,b = [Path(x) if Path(x).is_absolute() else E/x for x in sys.argv[2:4]]
    ra,rb = [json.loads(p.read_text()) for p in (a,b)]
    na,nb = [[(r['name'],r['ok']) for r in x['results']] for x in (ra,rb)]
    rec = {'a':str(a),'b':str(b),'a_sha256':sha(a),'b_sha256':sha(b),'dropped_keys':sorted(CLOCK_KEYS),
           'identical_without_clock':strip(ra) == strip(rb),'result_names_and_ok_identical':na == nb,
           'a_checks':len(na),'b_checks':len(nb)}
    put('compare-%s.json' % sys.argv[4],rec)
    print(json.dumps(rec,indent=1))
    sys.exit(0)

if MODE == 'prepare':
    assert not SNAP.exists() and not INPUTS.exists(), 'Do not overwrite fixed input'
    head = subprocess.check_output(['git','rev-parse','HEAD'],cwd=ROOT,text=True).strip()
    # read-only inputs first: archived M1 generations and the real demo saves
    sums = {}
    for line in (ROOT/M1_RUN/'SHA256SUMS').read_text().splitlines():
        h,_,rel = line.partition('  ')
        sums[rel] = h
    (INPUTS/'m1').mkdir(parents=True)
    (INPUTS/'demo').mkdir()
    man = {'m1':{},'demo':{}}
    for n in M1_FILES:
        src = ROOT/M1_SAVE/n
        rel = 'package/real-recovery/save/'+n
        blob = subprocess.check_output(['git','show','HEAD:'+M1_SAVE+'/'+n],cwd=ROOT)
        b = src.read_bytes()
        assert b == blob and hashlib.sha256(b).hexdigest() == sums[rel], n
        (INPUTS/'m1'/n).write_bytes(b)
        os.chmod(INPUTS/'m1'/n,0o444)
        man['m1'][n] = {'sha256':sums[rel],'bytes':len(b),'source':M1_SAVE+'/'+n,
            'sha256sums':M1_RUN+'/SHA256SUMS','equals_sha256sums_line':True,'equals_head_blob':True,
            'source_commit':subprocess.check_output(['git','log','-1','--format=%H','--',M1_SAVE+'/'+n],cwd=ROOT,text=True).strip()}
    for k,(repo,rel) in DEMO.items():
        rp = PRODUCTS/repo
        rhead = subprocess.check_output(['git','rev-parse','HEAD'],cwd=rp,text=True).strip()
        blob = subprocess.check_output(['git','show','HEAD:'+rel],cwd=rp)
        b = (rp/rel).read_bytes()
        assert b == blob, k
        (INPUTS/'demo'/(k+'-save.json')).write_bytes(b)
        os.chmod(INPUTS/'demo'/(k+'-save.json'),0o444)
        env = json.loads(b)
        man['demo'][k] = {'sha256':hashlib.sha256(b).hexdigest(),'bytes':len(b),'repository':repo,
            'repository_head':rhead,'path':rel,'equals_head_blob':True,'envelope_keys':sorted(env),
            'payload_format':json.loads(env['payload']).get('format')}
    (INPUTS/'manifest.json').write_text(json.dumps(man,ensure_ascii=False,indent=2)+'\n')
    os.chmod(INPUTS/'manifest.json',0o444)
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
    ov = overlay(1)
    files = [{'path':str(f.relative_to(SNAP)),'sha256':sha(f),'bytes':f.stat().st_size}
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
    put('fixed-input.json',{'snapshot_commit':head,'selection':FIXED,'reference_source':REF_SOURCE,
        'overlay':ov,'overlay_history':[ov],'files':files,'inputs_manifest':'inputs/manifest.json',
        'inputs_manifest_sha256':sha(INPUTS/'manifest.json'),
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
    profile += '(deny file-write* (subpath '+json.dumps(str(INPUTS),ensure_ascii=False)+'))\n'
    for p in defaults:
        profile += '(deny file-write* (subpath '+json.dumps(p,ensure_ascii=False)+'))\n'
    (E/'home-and-default-protection.sb').write_text(profile)
    put('isolation.json',{'HOME_identity_changed':False,
        'method':'sandbox-exec: deny child HOME reads/writes except this run dir and the read-only pinned engine app; deny writes to the snapshot except .godot, to inputs/, and to both default save roots',
        'home_roots':home_roots,'read_exceptions':[str(E),str(APP)],'write_exception':str(E),
        'snapshot_write_exception':str(SNAP/'.godot'),'write_denied_inputs':str(INPUTS),'default_roots':defaults,
        'demo_repositories':'read by prepare only (git show / file read), outside the sandboxed engine',
        'default_dir_check':'metadata only (mode/size/mtime/inode/nlink), contents never read'})
    gate('prepare')
    put('default-baseline.json',metadata(defaults))
    canary_dir = E.parent/(E.name+'-home-canary')
    canary_dir.mkdir(exist_ok=False)
    canary = canary_dir/'own-marker.txt'
    canary.write_text('FT05 V03 self-owned HOME boundary canary\n')
    before = {'sha256':sha(canary),'mtime_ns':canary.stat().st_mtime_ns}
    code = 'import pathlib,sys; p=pathlib.Path(sys.argv[1]); denied=[]\nfor mode in ["r","w"]:\n try:\n  with p.open(mode) as f: f.read() if mode=="r" else f.write("bad")\n except PermissionError: denied.append(mode)\nprint(denied); assert denied==["r","w"]'
    argv = ['/usr/bin/sandbox-exec','-f',str(E/'home-and-default-protection.sb'),'/usr/bin/python3','-I','-c',code,str(canary)]
    r = subprocess.run(argv,cwd=E,capture_output=True,text=True,timeout=15)
    after = {'sha256':sha(canary),'mtime_ns':canary.stat().st_mtime_ns}
    put('home-canary.json',{'argv':argv,'exit':r.returncode,'stdout':r.stdout,'stderr':r.stderr,'before':before,'after':after,'unchanged':before==after})
    assert r.returncode == 0 and before == after
    print('prepare PASS: HEAD snapshot + 1 test overlay (new V03 runner) + read-only M1/demo inputs + texture cache + HOME read/write canary; no engine launched')
elif MODE == 'reoverlay':
    manifest = json.loads((E/'fixed-input.json').read_text())
    ov = overlay(len(manifest['overlay_history'])+1)
    for m in manifest['files']:
        if m['path'] in OVERLAYS:
            m['sha256'] = sha(SNAP/m['path'])
            m['bytes'] = (SNAP/m['path']).stat().st_size
    manifest['overlay'] = ov
    manifest['overlay_history'].append(ov)
    put('fixed-input.json',manifest)
    print('reoverlay v%d' % ov['version'],[r['overlay_sha256'][:12] for r in ov['files']])
elif MODE in ('parse','run'):
    if MODE == 'parse':
        # optional version suffix (parse v03 v2): a STOPped parse keeps its label and artifacts
        label,key,extra = 'parse-'+sys.argv[2]+''.join('-'+x for x in sys.argv[3:4]),sys.argv[2],[]
    else:
        label,key,extra = sys.argv[2],sys.argv[3],sys.argv[4:]
    runner = RUNNERS[key]
    if MODE == 'run' and key == 'v03':
        extra = ['--inputs='+str(INPUTS)]+extra
    prev = [x[7:] for x in extra if x.startswith('--prev=')]
    prev_dir = json.loads(Path(prev[0]).read_text())['records']['final']['dir'] if prev else None
    assert not (E/(label+'-result.json')).exists(), 'Preserve prior result; do not overwrite'
    (E/label).mkdir(exist_ok=False)
    gate(label)
    before = metadata(defaults)
    put(label+'-default-before.json',before)
    if prev_dir: put(label+'-prev-dir-before.json',{'dir':prev_dir,'files':tree(prev_dir)})
    limit = 120 if MODE == 'parse' else WATCHDOG_S
    timing = {}
    def spawn(argv):
        actual = ['/usr/bin/sandbox-exec','-f',str(E/'home-and-default-protection.sb')]+argv
        put(label+'-argv.json',{'guard_argv':argv,'actual_argv':actual,'cwd':str(SNAP),'watchdog_s':limit,
            'runner':runner,'runner_sha256':sha(SNAP/runner),
            'head_equal_sha256':{rel:sha(SNAP/rel) for rel in HEAD_EQUAL},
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
    if prev_dir: put(label+'-prev-dir-after.json',{'dir':prev_dir,'files':tree(prev_dir)})
    gate('after-'+label)
    manifest = json.loads((E/'fixed-input.json').read_text())
    changed = [m['path'] for m in manifest['files'] if sha(SNAP/m['path']) != m['sha256']]
    ic = inputs_check()
    put(label+'-input-integrity.json',{'changed_files':changed,'unchanged':not changed,'inputs':ic})
    err = (E/(label+'-stderr.txt')).read_text()
    engine_ok = status == 'SPAWNED' and result[1] == 0 and not timing.get('watchdog_fired') \
        and not re.search(r'SCRIPT ERROR|ERROR:|Parse Error',err)
    ok = engine_ok and before == after and not changed and ic['unchanged']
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
        'input_unchanged':not changed,'inputs_unchanged':ic['unchanged'],**summary,**timing})
    print(label,'PASS' if ok else 'NOT PASS; STOP',timing,summary,err[-3000:])
    sys.exit(0 if ok else 1)
else:
    raise SystemExit('unknown mode')
