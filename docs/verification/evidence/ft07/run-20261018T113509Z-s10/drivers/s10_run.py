"""FT-07 S10 wrapper: E03 / V7 on the fixed FT-07 package (S9, source 97161ed) with real system input.
Adapted from ft05/run-20261017T042000Z-ir04/drivers/ir04_run.py (isolation, gates, guard, native session) and
ft07/run-20261018T084124Z-s9/drivers/s9_run.py (the fixed package and its manifest). Run with python3 -B.
No export here: the package is the S9 one, checked against the S9 manifest (ZIP / PCK / app members).

prepare           product tree == SOURCE (HEAD may only add evidence), the S9 ZIP / PCK / app members ==
                  S9 manifest, guard from 3dc7983 (sha asserted), game sandbox profile, HOME read/write
                  canary, default-dir and watched OS path baseline, native helper hash and build. No engine,
                  no window, no input.
run LABEL KIND    one engine on the pack (pinned editor engine, --headless --main-pack PCK --script
                  drivers/s10_seed.gd), game sandbox, guard.run, 600 s watchdog, process gate before / after,
                  default-dir metadata compare. KIND:
                    geo         geometry and texts at UI 100 / 125 for the step plans (records.geo)
                    seedcheck   the seed procedure into LABEL/save (driver check only, never played)
                    seed-CASE   the start save of native-CASE (CASE e01 | e02 | e01s); make it right before
                                `native CASE`: the session refuses a seed older than SEED_MAX_AGE_S (a longer
                                gap would add an offline catch-up and its notice to the start screen)
native CASE       the exported template binary, ordinary entry (no --script), windowed, on native-CASE/save,
                  same game sandbox, ++ --theme=day --ui-scale=<100 | 125>; waits for the window close
                  (1200 s watchdog). Input and observation come from drivers/s10_step.py (separate process).
                  PASS needs: engine ok, defaults unchanged, every step's expectation met, no HID-guard
                  abort, the last step = close with the process gone.
final             product tree / ZIP / app members == S9 manifest, process gate, default-dir and watched
                  OS path metadata vs the baseline.
"""
from pathlib import Path
import datetime
import hashlib
import importlib.util
import json
import os
import pwd
import re
import subprocess
import sys
import time

E = Path(__file__).resolve().parents[1]
ROOT = E.parents[4]
REF_SOURCE = '3dc798364fef9456c7c55b8fafbb5ecc19fed844'
GUARD_SHA = '9c969b4d8b3f172983a495453d1e9e3cdc33f19b23e3844b706996b083d09330'
SOURCE = '97161edb7466d5d44b2a657ccac3049fa0e157e9'
GODOT = (ROOT/'.tools/godot-macos/Godot.app/Contents/MacOS/Godot').resolve()
ENGINE_APP = GODOT.parents[2]
BUILD = ROOT/'builds/formal-f1'/SOURCE/'macos'
ZIP = BUILD/'EnergyFactoryFormalF1-FT07.zip'
UNZ = BUILD/'unzipped'
APP = UNZ/'Energy Factory Formal Test.app'
BIN = APP/'Contents/MacOS/Energy Factory Formal Test'
PCK = APP/'Contents/Resources/Energy Factory Formal Test.pck'
S9_MANIFEST = ROOT/'docs/verification/evidence/ft07/run-20261018T084124Z-s9/package/manifest.json'
PRODUCT = ['src/formal','assets/formal','content','project.godot','export_presets.cfg','formal_main.tscn']
CASES = {'e01':100,'e02':100,'e01s':125}
SEED_MAX_AGE_S = 120
WATCHDOG_S = 600
NATIVE_WATCHDOG_S = 1200
GAME_SB = E/'game-sandbox.sb'
BUNDLE = 'org.energylab.energyfactory.formaltest'
DRIVER = E/'drivers/s10_seed.gd'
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

def gate(label):
    rows = subprocess.check_output(['ps','-axo','pid=,command='],text=True).splitlines()
    games = [r for r in rows if re.search(r'/Contents/MacOS/(Godot|Energy)|EF-P5-TEST',r)
             and not re.search(r'^\s*\d+ (?:/bin/[^ ]+|.*?python[^ /]*|.*?codex|.*?opencode|.*?claude) ',r)]
    load = subprocess.check_output(['sysctl','-n','vm.loadavg'],text=True).strip()
    put(label+'-process-gate.json',{'utc':now(),'games':games,'clear':not games,'loadavg':load,
        'pattern':'/Contents/MacOS/(Godot|Energy)|EF-P5-TEST'})
    assert not games, 'Game/editor instance active; no launch'

def product_state():
    diff = subprocess.run(['git','diff','--name-only',SOURCE,'--']+PRODUCT,cwd=ROOT,capture_output=True,text=True).stdout.split()
    untracked = git('status','--porcelain','--untracked-files=all','--',*PRODUCT).splitlines()
    return {'diff_vs_source':diff,'untracked':untracked,
            'untracked_non_uid':[u for u in untracked if not u.endswith('.uid')]}

def package_state():
    m = json.loads(S9_MANIFEST.read_text())
    bad = [x['path'] for x in m['members'] if sha(UNZ/x['path']) != x['sha256']]
    return {'manifest':str(S9_MANIFEST.relative_to(ROOT)),'zip_sha256':sha(ZIP),'zip_identical':sha(ZIP) == m['zip_sha256'],
            'pck_sha256':sha(PCK),'pck_identical':sha(PCK) == m['pck_sha256'],'app_members':len(m['members']),
            'app_members_differing':bad,'source_sha':m['source_sha']}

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
    return {'file':files[-1].name,'files':[f.name for f in sorted(Path(d).iterdir())],'seq':w.get('seq'),
        't':w.get('t'),'coins_uC':w.get('coins_uC'),'wall_consumed_ms':w.get('wall_consumed_ms'),
        'devices':[[x['id'],x['kind'],x['x'],x['y'],x.get('rot'),x.get('status')] for x in w.get('devices',[])]}

real_home = pwd.getpwuid(os.getuid()).pw_dir
home_roots = sorted({real_home,os.environ.get('HOME',real_home)})
WATCH = [real_home+'/Library/Saved Application State/'+BUNDLE+'.savedState',
         real_home+'/Library/Preferences/'+BUNDLE+'.plist']
GUARD = E/'drivers/launch_guard.py'

def load_guard():
    assert sha(GUARD) == GUARD_SHA, 'launch guard changed'
    spec = importlib.util.spec_from_file_location('guard',GUARD)
    g = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(g)
    return g

def spawn_factory(label, cwd, watchdog, extra_record):
    timing = {}
    def spawn(argv):
        actual = ['/usr/bin/sandbox-exec','-f',str(GAME_SB)]+argv
        put(label+'-argv.json',{'guard_argv':argv,'actual_argv':actual,'cwd':str(cwd),'watchdog_s':watchdog,
            'sandbox_profile':GAME_SB.name,'sandbox_profile_sha256':sha(GAME_SB),
            'wrapper_sha256':sha(Path(__file__).resolve()),**extra_record})
        with open(E/(label+'-stdout.txt'),'w') as so, open(E/(label+'-stderr.txt'),'w') as se:
            t0 = time.monotonic()
            p = subprocess.Popen(actual,cwd=cwd,stdout=so,stderr=se,text=True)
            put(label+'-process.json',{'pid':p.pid,'start_utc':now(),'start_wall_ms':int(time.time()*1000)})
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

if MODE == 'prepare':
    assert not (E/'fixed-input.json').exists(), 'Do not overwrite fixed input'
    head = git('rev-parse','HEAD').strip()
    st = product_state()
    assert not st['diff_vs_source'] and not st['untracked_non_uid'], st
    pk = package_state()
    assert pk['zip_identical'] and pk['pck_identical'] and not pk['app_members_differing'] and pk['source_sha'] == SOURCE, pk
    guard_bytes = git('show',REF_SOURCE+':docs/ft02/ft02_launch_guard.py',text=False)
    assert hashlib.sha256(guard_bytes).hexdigest() == GUARD_SHA
    GUARD.write_bytes(guard_bytes)
    guard = load_guard()
    defaults = guard.default_protected(os.environ)
    swift = subprocess.run(['swiftc','--version'],capture_output=True,text=True)
    drivers = {p.name:sha(p) for p in sorted((E/'drivers').iterdir()) if p.is_file()}
    put('fixed-input.json',{'source_commit':SOURCE,'head_at_prepare':head,'product_paths':PRODUCT,'product_state':st,
        'package':pk,'reference_source':REF_SOURCE,'guard_sha256':GUARD_SHA,'engine_path':str(GODOT),
        'engine_sha256':sha(GODOT),'executable':str(BIN.relative_to(ROOT)),'executable_sha256':sha(BIN),'drivers':drivers,
        'native_helper_build':'swiftc -O -o s10_native s10_native.swift',
        'swiftc_version':(swift.stdout+swift.stderr).strip(),'cases':CASES,'seed_max_age_s':SEED_MAX_AGE_S})
    profile = '(version 1)\n(allow default)\n'
    for home_root in home_roots:
        profile += '(deny file-read* (require-all (subpath '+json.dumps(home_root,ensure_ascii=False)+') '+''.join(
            '(require-not (subpath '+json.dumps(str(p),ensure_ascii=False)+')) ' for p in [E,ENGINE_APP,UNZ])+'))\n'
        profile += '(deny file-write* (require-all (subpath '+json.dumps(home_root,ensure_ascii=False)+') (require-not (subpath '+json.dumps(str(E),ensure_ascii=False)+'))))\n'
    for p in defaults:
        profile += '(deny file-write* (subpath '+json.dumps(p,ensure_ascii=False)+'))\n'
    GAME_SB.write_text(profile)
    put('isolation.json',{'HOME_identity_changed':False,
        'game_runs':'sandbox-exec game-sandbox.sb: deny child HOME reads except this run dir, the pinned engine app and the exported app dir; deny HOME writes except this run dir; deny writes to both default save roots',
        'home_roots':home_roots,'read_exceptions':[str(E),str(ENGINE_APP),str(UNZ)],'write_exception':str(E),
        'default_roots':defaults,'watched_os_paths':WATCH,
        'default_dir_check':'metadata only (mode/size/mtime/inode/nlink), contents never read'})
    gate('prepare')
    put('default-baseline.json',metadata(defaults))
    put('watched-baseline.json',metadata(WATCH))
    canary_dir = E.parent/(E.name+'-home-canary')
    canary_dir.mkdir(exist_ok=False)
    canary = canary_dir/'own-marker.txt'
    canary.write_text('FT-07 S10 self-owned HOME boundary canary\n')
    before = {'sha256':sha(canary),'mtime_ns':canary.stat().st_mtime_ns}
    code = 'import pathlib,sys; p=pathlib.Path(sys.argv[1]); denied=[]\nfor mode in ["r","w"]:\n try:\n  with p.open(mode) as f: f.read() if mode=="r" else f.write("bad")\n except PermissionError: denied.append(mode)\nprint(denied); assert denied==["r","w"]'
    argv = ['/usr/bin/sandbox-exec','-f',str(GAME_SB),'/usr/bin/python3','-I','-c',code,str(canary)]
    r = subprocess.run(argv,cwd=E,capture_output=True,text=True,timeout=15)
    after = {'sha256':sha(canary),'mtime_ns':canary.stat().st_mtime_ns}
    put('home-canary.json',{'argv':argv,'exit':r.returncode,'stdout':r.stdout,'stderr':r.stderr,'before':before,'after':after,'unchanged':before==after})
    assert r.returncode == 0 and before == after
    print('prepare PASS: product tree == %s, S9 package == manifest, guard, sandbox, HOME canary; no engine launched' % SOURCE[:7])
    sys.exit(0)

guard = load_guard()
defaults = guard.default_protected(os.environ)

if MODE == 'run':
    label,kind = sys.argv[2],sys.argv[3]
    assert not (E/(label+'-result.json')).exists(), 'Preserve prior result; do not overwrite'
    (E/label).mkdir(exist_ok=False)
    gate(label)
    before = metadata(defaults)
    wbefore = metadata(WATCH)
    put(label+'-default-before.json',before)
    out = E/label/'result.json'
    if kind == 'geo':
        game = ['--mode=geo','--scratch='+str(E/label/'scratch'),'--out='+str(out)]
        target = None
    elif kind == 'seedcheck':
        target = E/label/'save'
        game = ['--mode=seed','--dir='+str(target),'--out='+str(out)]
    elif kind.startswith('seed-') and kind[5:] in CASES:
        target = E/('native-'+kind[5:])/'save'
        assert not target.exists(), 'seed target exists'
        game = ['--mode=seed','--dir='+str(target),'--out='+str(out)]
    else:
        raise SystemExit('unknown kind')
    vdir = E/label/'vdir'
    spawn,timing = spawn_factory(label,E,WATCHDOG_S,{'kind':kind,'executable_sha256':sha(GODOT),
        'pck_sha256':sha(PCK),'driver':str(DRIVER.relative_to(E)),'driver_sha256':sha(DRIVER)})
    status,result = guard.run(str(GODOT),str(vdir),defaults,
        ['--headless','--main-pack',str(PCK),'--script',str(DRIVER),'++']+game,spawn)
    after = metadata(defaults)
    put(label+'-default-after.json',after)
    put(label+'-default-comparison.json',{'metadata_identical':before == after,'contents_read':False,
        'watched_os_paths_identical':metadata(WATCH) == wbefore})
    gate('after-'+label)
    errors,err = stderr_errors(label)
    engine_ok = status == 'SPAWNED' and result[1] == 0 and not timing.get('watchdog_fired') and not errors
    rec = json.loads(out.read_text()) if out.exists() else None
    ok = engine_ok and before == after and rec is not None and rec['checks'] > 0 and rec['failures'] == 0
    extra = {'seed':rec['records'].get('seed'),'readback':latest_world(target)} if rec and target else {}
    failed = [r['name'] for r in rec['results'] if not r['ok']] if rec else None
    put(label+'-result.json',{'pass':ok,'status':'PASS' if ok else 'FAIL; STOP','kind':kind,'guard_status':status,
        'engine_ok':engine_ok,'stderr_error_lines':errors,'defaults_identical':before == after,
        'checks':rec and rec['checks'],'failures':rec and rec['failures'],'failed':failed,**extra,**timing})
    print(label,'PASS' if ok else 'NOT PASS; STOP',timing,{'checks':rec and rec['checks'],'failed':failed},err[-1500:])
    sys.exit(0 if ok else 1)

elif MODE == 'native':
    case = sys.argv[2]
    pct = CASES[case]
    label = 'native-'+case
    vdir = E/label/'save'
    assert vdir.is_dir() and list(vdir.glob('world-*.json')), 'seed first'
    assert not (E/(label+'-result.json')).exists(), 'Preserve prior result; do not overwrite'
    seed = json.loads((E/('seed-'+case)/'result.json').read_text())['records']['seed']
    age_s = (time.time()*1000-seed['now_ms'])/1000
    assert 0 <= age_s <= SEED_MAX_AGE_S, 'seed is %.0f s old; make a new seed right before the session' % age_s
    pk = package_state()
    assert pk['zip_identical'] and pk['pck_identical'] and not pk['app_members_differing'], pk
    gate(label)
    before = metadata(defaults)
    wbefore = metadata(WATCH)
    put(label+'-default-before.json',before)
    put(label+'-save-before.json',{'seed_age_s':round(age_s,1),**latest_world(vdir)})
    (E/label/'screens').mkdir(parents=True,exist_ok=True)
    spawn,timing = spawn_factory(label,E,NATIVE_WATCHDOG_S,{'kind':'native','case':case,'ui_scale_pct':pct,
        'executable':str(BIN),'executable_sha256':sha(BIN),'pck_sha256':sha(PCK),'script':None,
        'session_drivers':{p.name:sha(p) for p in sorted((E/'drivers').iterdir()) if p.is_file()},
        'note':'ordinary product entry of the exported template binary; no --script, no SubViewport, no test hook'})
    status,result = guard.run(str(BIN),str(vdir),defaults,['++','--theme=day','--ui-scale=%d' % pct],spawn)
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
    ends = [s for s in steps if s['action'] != 'restore']
    closed = bool(ends) and ends[-1]['action'] == 'close' and ends[-1].get('pid_gone') is True
    unmet = [s['name'] for s in steps if not s['expect_ok']]
    guard_aborts = [s['name'] for s in steps if s.get('hid_guard',{}).get('ok') is False or s.get('native',{}).get('aborted')]
    ok = engine_ok and before == after and closed and not unmet and not guard_aborts
    put(label+'-result.json',{'pass':ok,'status':'PASS' if ok else 'NOT PASS','case':case,'ui_scale_pct':pct,
        'guard_status':status,'engine_ok':engine_ok,'stderr_error_lines':errors,'defaults_identical':before == after,
        'steps':len(steps),'ended_by_close':closed,'close_step':ends[-1] if ends else None,
        'steps_with_unmet_expectation':unmet,'hid_guard_or_cursor_aborts':guard_aborts,'readback':readback,**timing})
    print(label,'PASS' if ok else 'NOT PASS',timing,{'steps':len(steps),'unmet':unmet,'aborts':guard_aborts},readback,err[-1200:])
    sys.exit(0 if ok else 1)

elif MODE == 'final':
    gate('final')
    st = product_state()
    pk = package_state()
    base = json.loads((E/'default-baseline.json').read_text())
    cur = metadata(defaults)
    ok = not st['diff_vs_source'] and not st['untracked_non_uid'] and pk['zip_identical'] and pk['pck_identical'] \
        and not pk['app_members_differing'] and cur == base
    put('final-integrity.json',{'pass':ok,'source_sha':SOURCE,'product_state':st,'package':pk,
        'default_metadata_identical_to_baseline':cur == base,'watched_os_paths':metadata(WATCH),
        'watched_os_paths_identical_to_baseline':metadata(WATCH) == json.loads((E/'watched-baseline.json').read_text()),'utc':now()})
    print('final','PASS' if ok else 'NOT PASS',st,pk,cur == base)
    sys.exit(0 if ok else 1)
else:
    raise SystemExit('unknown mode')
