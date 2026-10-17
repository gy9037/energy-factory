"""FT05-IR-04 (V08) evidence wrapper: the fixed FT05 final package, pack runs and the native session.
Adapted from run-20261017T033948Z-ir03/drivers/ir03_run.py (isolation, gates, guard) and
docs/verification/m1_package.py (export / pck reader / manifest), which cannot be used as is: its run id
pattern rejects the -ir04 suffix and its runs only deny default-root writes (no HOME read/write deny).

prepare           guard from 3dc7983, sandbox profiles, HOME read/write canary, default-dir baseline,
                  product tree == HEAD (tracked) + the untracked list, native helper hashes. No engine.
export            M1 fixed-package procedure (m1_package.py export): pinned editor engine, --headless
                  --path <worktree> --export-debug macOS <ZIP>, through guard.run, sandbox = deny writes to
                  both default roots. ZIP must be absent; product tree must equal HEAD before and after.
manifest          pck members (MD5-verified), scripts == HEAD src/formal/*.gd, content == HEAD blobs, no
                  forbidden members, logical art 198, member delta vs the M1 pack, Info.plist, codesign,
                  app member hashes, ZIP sha256.
run LABEL KIND    one engine, game sandbox (HOME read deny except run dir / engine app / exported app;
                  HOME write deny except run dir; both default roots write-denied), guard.run, 600 s
                  watchdog, process gate before/after, default-dir metadata compare.
                  KIND: pack-ui (editor engine on the pack, windowed, SubViewport channel)
                        seed-<upgrade|aid|bankrupt> (editor engine on the pack, headless, seeds native-<case>/save)
                        startup (exported template binary, --headless --quit-after 8, fresh dir)
native CASE       the exported template binary, ordinary entry (no --script), windowed, on the seeded
                  native-<case>/save, same game sandbox; waits for the player to quit (Cmd+Q, native) with a
                  1200 s watchdog. Input and observation come from drivers/ir04_step.py (separate process).
                  Afterwards: save readback (latest generation) and the step log summary.
final             integrity of product tree / ZIP / app members; process gate; default-dir metadata.
"""
from pathlib import Path
import datetime
import hashlib
import importlib.util
import json
import os
import plistlib
import pwd
import re
import struct
import subprocess
import sys
import time
import zipfile

E = Path(__file__).resolve().parents[1]
ROOT = E.parents[4]
REF_SOURCE = '3dc798364fef9456c7c55b8fafbb5ecc19fed844'
SOURCE = '8a1fb7fb848cf293416d18b261a1e2422d6b8bd8'
GODOT = (ROOT/'.tools/godot-macos/Godot.app/Contents/MacOS/Godot').resolve()
ENGINE_APP = GODOT.parents[2]
TEMPLATE = (ROOT/'.tools/export-templates/templates/macos.zip').resolve()
BUILD = ROOT/'builds/formal-f1'/SOURCE/'macos'
ZIP = BUILD/'EnergyFactoryFormalF1-FT05.zip'
UNZ = BUILD/'unzipped'
APP = UNZ/'Energy Factory Formal Test.app'
BIN = APP/'Contents/MacOS/Energy Factory Formal Test'
PCK = APP/'Contents/Resources/Energy Factory Formal Test.pck'
PRODUCT = ['src/formal','assets/formal','content','project.godot','export_presets.cfg','formal_main.tscn']
M1_MEMBERS = ROOT/'docs/verification/evidence/m1/run-20261015T093548Z/package/pck-members.json'
WATCHDOG_S = 600
NATIVE_WATCHDOG_S = 1200
GAME_SB = E/'game-sandbox.sb'
EXPORT_SB = E/'export-deny-default-writes.sb'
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
    data = {}
    for name in paths:
        p = Path(name)
        data[name] = None if not p.exists() else {
            str(f.relative_to(p)):dict(mode=(s:=f.lstat()).st_mode,size=s.st_size,
                mtime_ns=s.st_mtime_ns,inode=s.st_ino,nlink=s.st_nlink)
            for f in [p]+(sorted(p.rglob('*')) if p.is_dir() else [])}
    return data

def gate(label):
    rows = subprocess.check_output(['ps','-axo','pid=,command='],text=True).splitlines()
    games = [r for r in rows if re.search(r'/Contents/MacOS/(Godot|Energy)|EF-P5-TEST',r)
             and not re.search(r'^\s*\d+ (?:/bin/[^ ]+|.*?python[^ /]*|.*?codex|.*?opencode|.*?claude) ',r)]
    put(label+'-process-gate.json',{'utc':now(),'games':games,'clear':not games,
        'pattern':'/Contents/MacOS/(Godot|Energy)|EF-P5-TEST'})
    assert not games, 'Game/editor instance active; no launch'

def product_state():
    diff = subprocess.run(['git','diff','--name-only',SOURCE,'--']+PRODUCT,cwd=ROOT,capture_output=True,text=True).stdout.split()
    untracked = git('status','--porcelain','--untracked-files=all','--',*PRODUCT).splitlines()
    return {'diff_vs_source':diff,'untracked':untracked,
            'untracked_non_uid':[u for u in untracked if not u.endswith('.uid')]}

spec = importlib.util.spec_from_file_location('guard',E/'drivers/launch_guard.py')
if MODE != 'prepare':
    guard = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(guard)
real_home = pwd.getpwuid(os.getuid()).pw_dir
home_roots = sorted({real_home,os.environ.get('HOME',real_home)})
WATCH = [real_home+'/Library/Saved Application State/'+BUNDLE+'.savedState',
         real_home+'/Library/Preferences/'+BUNDLE+'.plist']

def spawn_factory(label, sb, cwd, watchdog, extra_record):
    timing = {}
    def spawn(argv):
        actual = ['/usr/bin/sandbox-exec','-f',str(sb)]+argv
        put(label+'-argv.json',{'guard_argv':argv,'actual_argv':actual,'cwd':str(cwd),'watchdog_s':watchdog,
            'sandbox_profile':sb.name,'sandbox_profile_sha256':sha(sb),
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

def stderr_errors(label):
    err = (E/(label+'-stderr.txt')).read_text()
    return [l for l in err.splitlines() if re.search(r'SCRIPT ERROR|ERROR:|Parse Error',l)], err

def latest_world(d):
    files = sorted(Path(d).glob('world-*.json'))
    if not files:
        return None
    env = json.loads(files[-1].read_text())
    pl = env.get('payload')
    w = json.loads(pl) if isinstance(pl,str) else pl
    dv = w.get('devices') or {'cols':[],'rows':[]}
    if isinstance(dv,dict):  # codec stores devices column-wise: {'cols': [...], 'rows': [[...], ...]}
        w['devices'] = [dict(zip(dv['cols'],r)) for r in dv.get('rows',[])]
    return {'file':files[-1].name,'files':[f.name for f in sorted(Path(d).iterdir())],
        'envelope_keys':sorted(env.keys()),'seq':w.get('seq'),'t':w.get('t'),'round_index':w.get('round_index'),
        'coins_uC':w.get('coins_uC'),'first_aid_used':w.get('first_aid_used'),'researched':w.get('researched'),
        'bankrupt':w.get('bankrupt'),'wall_consumed_ms':w.get('wall_consumed_ms'),
        'devices':[[x['id'],x['kind'],x['x'],x['y'],x['level'],x['status']] for x in w.get('devices',[])],
        'last_report_keys':sorted(w['last_report'].keys()) if isinstance(w.get('last_report'),dict) else None}

if MODE == 'prepare':
    assert not (E/'fixed-input.json').exists(), 'Do not overwrite fixed input'
    head = git('rev-parse','HEAD').strip()
    assert head == SOURCE, head
    st = product_state()
    assert not st['diff_vs_source'] and not st['untracked_non_uid'], st
    files = [{'path':l.split('\t')[1],'blob':l.split()[2]} for l in git('ls-tree','-r',SOURCE,'--',*PRODUCT).splitlines()]
    guard_bytes = git('show',REF_SOURCE+':docs/ft02/ft02_launch_guard.py',text=False)
    (E/'drivers/launch_guard.py').write_bytes(guard_bytes)
    drivers = {p.name:sha(p) for p in sorted((E/'drivers').iterdir()) if p.is_file()}
    put('fixed-input.json',{'source_commit':SOURCE,'product_paths':PRODUCT,'product_state':st,
        'product_files':len(files),'files':files,'reference_source':REF_SOURCE,
        'guard_sha256':hashlib.sha256(guard_bytes).hexdigest(),'engine_path':str(GODOT),'engine_sha256':sha(GODOT),
        'template_path':str(TEMPLATE),'template_sha256':sha(TEMPLATE),'drivers':drivers,
        'native_helper_build':'swiftc -O -o ir04_native ir04_native.swift (Apple Swift 6.2.3, arm64-apple-macosx15.0)'})
    spec2 = importlib.util.spec_from_file_location('guard',E/'drivers/launch_guard.py')
    guard = importlib.util.module_from_spec(spec2)
    spec2.loader.exec_module(guard)
    defaults = guard.default_protected(os.environ)
    profile = '(version 1)\n(allow default)\n'
    for home_root in home_roots:
        profile += '(deny file-read* (require-all (subpath '+json.dumps(home_root,ensure_ascii=False)+') '+''.join(
            '(require-not (subpath '+json.dumps(str(p),ensure_ascii=False)+')) ' for p in [E,ENGINE_APP,UNZ])+'))\n'
        profile += '(deny file-write* (require-all (subpath '+json.dumps(home_root,ensure_ascii=False)+') (require-not (subpath '+json.dumps(str(E),ensure_ascii=False)+'))))\n'
    for p in defaults:
        profile += '(deny file-write* (subpath '+json.dumps(p,ensure_ascii=False)+'))\n'
    GAME_SB.write_text(profile)
    EXPORT_SB.write_text('(version 1)\n(allow default)\n'+''.join(
        '(deny file-write* (subpath '+json.dumps(p,ensure_ascii=False)+'))\n' for p in defaults))
    put('isolation.json',{'HOME_identity_changed':False,
        'game_runs':'sandbox-exec game-sandbox.sb: deny child HOME reads except this run dir, the pinned engine app and the exported app dir; deny HOME writes except this run dir; deny writes to both default save roots',
        'export_run':'sandbox-exec export-deny-default-writes.sb: the M1 fixed-package procedure (m1_package.py export) — deny writes to both default save roots; the editor reads the worktree and writes the ZIP under builds/ and its import cache under .godot/',
        'home_roots':home_roots,'read_exceptions':[str(E),str(ENGINE_APP),str(UNZ)],'write_exception':str(E),
        'default_roots':defaults,'watched_os_paths':WATCH,
        'default_dir_check':'metadata only (mode/size/mtime/inode/nlink), contents never read'})
    gate('prepare')
    put('default-baseline.json',metadata(defaults))
    put('watched-baseline.json',metadata(WATCH))
    canary_dir = E.parent/(E.name+'-home-canary')
    canary_dir.mkdir(exist_ok=False)
    canary = canary_dir/'own-marker.txt'
    canary.write_text('FT05 IR-04 self-owned HOME boundary canary\n')
    before = {'sha256':sha(canary),'mtime_ns':canary.stat().st_mtime_ns}
    code = 'import pathlib,sys; p=pathlib.Path(sys.argv[1]); denied=[]\nfor mode in ["r","w"]:\n try:\n  with p.open(mode) as f: f.read() if mode=="r" else f.write("bad")\n except PermissionError: denied.append(mode)\nprint(denied); assert denied==["r","w"]'
    argv = ['/usr/bin/sandbox-exec','-f',str(GAME_SB),'/usr/bin/python3','-I','-c',code,str(canary)]
    r = subprocess.run(argv,cwd=E,capture_output=True,text=True,timeout=15)
    after = {'sha256':sha(canary),'mtime_ns':canary.stat().st_mtime_ns}
    put('home-canary.json',{'argv':argv,'exit':r.returncode,'stdout':r.stdout,'stderr':r.stderr,'before':before,'after':after,'unchanged':before==after})
    assert r.returncode == 0 and before == after
    print('prepare PASS: product tree == %s, guard, sandbox profiles, HOME read/write canary; no engine launched' % SOURCE[:7])
    sys.exit(0)

defaults = guard.default_protected(os.environ)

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

if MODE == 'export':
    assert not ZIP.exists(), 'Never overwrite an existing fixed package'
    gate('export')
    st = product_state()
    put('export-product-before.json',st)
    assert not st['diff_vs_source'] and not st['untracked_non_uid'], st
    BUILD.mkdir(parents=True,exist_ok=True)
    before = metadata(defaults)
    put('export-default-before.json',before)
    spawn,timing = spawn_factory('export',EXPORT_SB,ROOT,WATCHDOG_S,{'zip':str(ZIP),'template_sha256':sha(TEMPLATE),'engine_sha256':sha(GODOT)})
    status,result = guard.run(str(GODOT),str(E/'export/save'),defaults,
        ['--headless','--path',str(ROOT),'--export-debug','macOS',str(ZIP)],spawn)
    after = metadata(defaults)
    put('export-default-after.json',after)
    st2 = product_state()
    put('export-product-after.json',st2)
    gate('after-export')
    errors,err = stderr_errors('export')
    ok = status == 'SPAWNED' and result[1] == 0 and not timing.get('watchdog_fired') and not errors \
        and ZIP.exists() and before == after and st2 == st
    if ZIP.exists():
        with zipfile.ZipFile(ZIP) as z:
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
    members = pck_members(PCK)
    put('package/pck-members.json',members)
    names = [m['path'].removeprefix('res://') for m in members['members']]
    forbidden = [n for n in names if n.startswith(('tests/','docs/','builds/','.tools/','.standards/','assets/p5/','p1.','p2.','p3.','p4.','p5.','main.tscn'))
                 or (n.startswith('src/') and not n.startswith('src/formal/')) or n.endswith('.uid')]
    jsons = [m for m in members['members'] if m['path'].removeprefix('res://').startswith('content/') and m['path'].endswith('.json')]
    content_ok = len(jsons) == 5 and all(m['sha256'] == hashlib.sha256(git('show',SOURCE+':'+m['path'].removeprefix('res://'),text=False)).hexdigest() for m in jsons)
    head_scripts = sorted(l for l in git('ls-tree','-r','--name-only',SOURCE,'--','src/formal').splitlines() if l.endswith('.gd'))
    remaps = sorted(n.removesuffix('.remap') for n in names if n.startswith('src/') and n.endswith('.gd.remap'))
    gdcs = sorted(n for n in names if n.startswith('src/') and n.endswith('.gdc'))
    scripts_ok = remaps == head_scripts and len(gdcs) == len(head_scripts)
    logical_art = [n for n in names if n.startswith('assets/formal/') and n.endswith(('.svg','.svg.remap','.svg.import'))]
    m1 = json.loads(M1_MEMBERS.read_text())
    m1_names = {m['path'].removeprefix('res://') for m in m1['members']}
    delta = {'added':sorted(set(names)-m1_names),'removed':sorted(m1_names-set(names))}
    by_top = {}
    for n in names:
        by_top[n.split('/')[0]] = by_top.get(n.split('/')[0],0)+1
    cs_verify = subprocess.run(['codesign','--verify','--deep','--strict','--verbose=2',str(APP)],capture_output=True,text=True)
    cs_info = subprocess.run(['codesign','-dv','--verbose=2',str(APP)],capture_output=True,text=True)
    manifest = dict(source_sha=SOURCE,branch='feature/formal-f1-foundation',zip=str(ZIP),zip_sha256=sha(ZIP),
        zip_bytes=ZIP.stat().st_size,pck=str(PCK.relative_to(UNZ)),pck_sha256=sha(PCK),pck_bytes=PCK.stat().st_size,
        engine_sha256=sha(GODOT),template_sha256=sha(TEMPLATE),pck_format=members['format'],pck_engine=members['engine'],
        pack_members=len(names),members_by_top=by_top,logical_art=len(logical_art),forbidden_members=forbidden,
        content_jsons=len(jsons),content_jsons_equal_head_blobs=content_ok,head_scripts=len(head_scripts),
        scripts_equal_head_set=scripts_ok,gdc=len(gdcs),main_scene_remap='formal_main.tscn.remap' in names,
        project_binary='project.binary' in names,delta_vs_m1_pack=delta,m1_pack_reference=str(M1_MEMBERS.relative_to(ROOT)),
        bundle=plistlib.loads((APP/'Contents/Info.plist').read_bytes()),
        codesign_verify={'exit':cs_verify.returncode,'out':cs_verify.stdout+cs_verify.stderr},
        codesign_info={'exit':cs_info.returncode,'out':cs_info.stdout+cs_info.stderr},
        members=[{'path':str(p.relative_to(UNZ)),'bytes':p.stat().st_size,'sha256':sha(p),'mode':oct(p.stat().st_mode & 0o777)}
                 for p in sorted(APP.rglob('*')) if p.is_file()])
    put('package/manifest.json',manifest)
    (BUILD/'manifest.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2)+'\n')
    ok = not forbidden and content_ok and scripts_ok and len(logical_art) == 198 and manifest['main_scene_remap'] \
        and manifest['project_binary'] and cs_verify.returncode == 0
    put('package/manifest-result.json',{'pass':ok,'forbidden':forbidden,'content_ok':content_ok,'scripts_ok':scripts_ok,
        'logical_art':len(logical_art),'codesign_verify_exit':cs_verify.returncode,'pack_members':len(names),'delta_vs_m1':delta})
    print('manifest','PASS' if ok else 'NOT PASS',SOURCE[:7],manifest['zip_sha256'],'members',len(names),by_top,'delta',delta)
    sys.exit(0 if ok else 1)

elif MODE == 'run':
    label,kind = sys.argv[2],sys.argv[3]
    assert not (E/(label+'-result.json')).exists(), 'Preserve prior result; do not overwrite'
    (E/label).mkdir(exist_ok=False)
    gate(label)
    before = metadata(defaults)
    wbefore = metadata(WATCH)
    put(label+'-default-before.json',before)
    driver = E/'drivers/ir04_pack.gd'
    if kind == 'pack-ui':
        exe,engine = GODOT,['--main-pack',str(PCK),'--script',str(driver)]
        game = ['--mode=ui','--scratch='+str(E/label/'scratch'),'--out='+str(E/label/'result.json'),'--screens='+str(E/label/'screens')]
        vdir = E/label/'save'
    elif kind.startswith('seed-'):
        case = kind[5:]
        assert case in ('upgrade','aid','bankrupt')
        target = E/('native-'+case)/'save'
        assert not target.exists(), 'seed target exists'
        exe,engine = GODOT,['--headless','--main-pack',str(PCK),'--script',str(driver)]
        game = ['--mode=seed','--case='+case,'--dir='+str(target),'--out='+str(E/label/'result.json')]
        vdir = E/label/'save'
    elif kind == 'startup':
        exe,engine,game = BIN,['--headless','--quit-after','8'],[]
        vdir = E/label/'save'
    else:
        raise SystemExit('unknown kind')
    spawn,timing = spawn_factory(label,GAME_SB,E,WATCHDOG_S,{'kind':kind,'executable_sha256':sha(exe),
        'pck_sha256':sha(PCK),'driver':str(driver.relative_to(E)) if exe == GODOT else None,
        'driver_sha256':sha(driver) if exe == GODOT else None})
    status,result = guard.run(str(exe),str(vdir),defaults,engine+['++']+game,spawn)
    after = metadata(defaults)
    put(label+'-default-after.json',after)
    put(label+'-default-comparison.json',{'metadata_identical':before == after,'contents_read':False,
        'watched_os_paths_identical':metadata(WATCH) == wbefore})
    gate('after-'+label)
    errors,err = stderr_errors(label)
    engine_ok = status == 'SPAWNED' and result[1] == 0 and not timing.get('watchdog_fired') and not errors
    rec = None
    extra = {}
    if kind == 'startup':
        worlds = sorted(p.name for p in vdir.glob('world-*.json'))
        extra = {'verification_dir_generations':worlds,'readback':latest_world(vdir)}
        ok = engine_ok and bool(worlds) and before == after
    else:
        rf = E/label/'result.json'
        rec = json.loads(rf.read_text()) if rf.exists() else None
        ok = engine_ok and before == after and rec is not None and rec['checks'] > 0 and rec['failures'] == 0
        if kind.startswith('seed-') and rec:
            extra = {'seed':rec['records'].get('seed'),'readback':latest_world(E/('native-'+kind[5:])/'save')}
    failed = [r['name'] for r in rec['results'] if not r['ok']] if rec else None
    put(label+'-result.json',{'pass':ok,'status':'PASS' if ok else 'FAIL; STOP','kind':kind,'guard_status':status,
        'engine_ok':engine_ok,'stderr_error_lines':errors,'defaults_identical':before == after,
        'checks':rec and rec['checks'],'failures':rec and rec['failures'],'failed':failed,**extra,**timing})
    print(label,'PASS' if ok else 'NOT PASS; STOP',timing,{'checks':rec and rec['checks'],'failed':failed},extra,err[-1500:])
    sys.exit(0 if ok else 1)

elif MODE == 'native':
    case = sys.argv[2]
    label = 'native-'+case
    vdir = E/label/'save'
    assert vdir.is_dir() and list(vdir.glob('world-*.json')), 'seed first'
    assert not (E/(label+'-result.json')).exists(), 'Preserve prior result; do not overwrite'
    gate(label)
    before = metadata(defaults)
    wbefore = metadata(WATCH)
    put(label+'-default-before.json',before)
    put(label+'-save-before.json',latest_world(vdir))
    (E/label/'screens').mkdir(parents=True,exist_ok=True)
    spawn,timing = spawn_factory(label,GAME_SB,E,NATIVE_WATCHDOG_S,{'kind':'native','executable':str(BIN),
        'executable_sha256':sha(BIN),'pck_sha256':sha(PCK),'script':None,
        'note':'ordinary product entry of the exported template binary; no --script, no SubViewport, no test hook'})
    status,result = guard.run(str(BIN),str(vdir),defaults,['++','--theme=day'],spawn)
    after = metadata(defaults)
    put(label+'-default-after.json',after)
    wafter = metadata(WATCH)
    put(label+'-default-comparison.json',{'metadata_identical':before == after,'contents_read':False,
        'watched_os_paths_before':wbefore,'watched_os_paths_after':wafter,'watched_os_paths_identical':wafter == wbefore})
    gate('after-'+label)
    errors,err = stderr_errors(label)
    steps = [json.loads(l) for l in (E/label/'steps.jsonl').read_text().splitlines()] if (E/label/'steps.jsonl').exists() else []
    readback = latest_world(vdir)
    put(label+'-save-after.json',readback)
    engine_ok = status == 'SPAWNED' and result[1] == 0 and not timing.get('watchdog_fired') and not errors
    # the session must end by a native quit step (Cmd+Q chord, app-menu Quit click or window close button)
    # that saw the process exit; the trailing 'restore' step (re-activating the previous front app) is ignored
    ends = [s for s in steps if s['action'] != 'restore']
    quit_native = bool(ends) and ends[-1]['action'] in ('cmdq','squit','close') and ends[-1].get('pid_gone') is True
    expect_fail = [s['name'] for s in steps if not s['expect_ok']]
    ok = engine_ok and before == after and quit_native and not expect_fail
    put(label+'-result.json',{'pass':ok,'status':'PASS' if ok else 'NOT PASS','guard_status':status,'engine_ok':engine_ok,
        'stderr_error_lines':errors,'defaults_identical':before == after,'steps':len(steps),
        'ended_by_native_quit':quit_native,'quit_step':ends[-1] if ends else None,
        'steps_with_unmet_expectation':expect_fail,'readback':readback,**timing})
    print(label,'PASS' if ok else 'NOT PASS',timing,{'steps':len(steps),'unmet':expect_fail},readback,err[-1200:])
    sys.exit(0 if ok else 1)

elif MODE == 'final':
    gate('final')
    manifest = json.loads((E/'package/manifest.json').read_text())
    st = product_state()
    zip_same = sha(ZIP) == manifest['zip_sha256']
    app_same = all(sha(UNZ/m['path']) == m['sha256'] for m in manifest['members'])
    base = json.loads((E/'default-baseline.json').read_text())
    cur = metadata(defaults)
    ok = not st['diff_vs_source'] and not st['untracked_non_uid'] and zip_same and app_same and cur == base
    put('final-integrity.json',{'pass':ok,'source_sha':SOURCE,'product_state':st,'zip_identical':zip_same,
        'app_members_identical':app_same,'default_metadata_identical_to_baseline':cur == base,
        'watched_os_paths':metadata(WATCH),'utc':now()})
    print('final','PASS' if ok else 'NOT PASS',st,zip_same,app_same,cur == base)
    sys.exit(0 if ok else 1)
else:
    raise SystemExit('unknown mode')
