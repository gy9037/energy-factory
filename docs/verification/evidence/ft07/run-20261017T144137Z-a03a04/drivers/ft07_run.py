"""FT-07 S2 wrapper (A03: §6.1 rows 6-9 / §7.2 pure apply; A04: §7.1 quote_key / §8 intent_hash; A01 / A02 /
A05 kept), adapted from ft07/run-20261017T135009Z-a02a05/drivers/ft07_run.py (same gates, isolation and
evidence layout).
prepare: git archive HEAD (S1b 5bed0c9, selection below), overlay the S2 working copies (src/formal/model/layout.gd,
src/formal/ui/reasons.gd and tests/formal/ft07_model_runner.gd, all modified on top of S1b), hash everything, SVG
texture cache bound by source MD5, FT-02 launch guard from 3dc7983, sandbox profile, HOME read/write canary,
default-dir metadata baseline. Every other snapshot file is the HEAD copy; the files the runner reaches, the
Python reference and field_view.gd (uncommitted art work in the worktree) are re-asserted byte-equal to HEAD on
every overlay.
cases: run the snapshot copy of the Python exact reference (sandboxed, python3 -I) on the snapshot content
dir and write a01-cases-vN.json (never overwritten) plus its metadata.
reoverlay: re-bind the overlays after a STOP (every version kept under drivers/under-test-vN/).
parse <key> [vN] | run <label> <key> [args]: process gate (load average, top CPU) before/after, sandboxed
real-path engine via guard.run, 600 s watchdog, default-dir metadata compare (contents never read),
snapshot integrity, STOP on any engine error or failed check. One engine at a time.
mutant <name> [args]: negative control. Same gates and isolation as run, but the snapshot layout.gd is
replaced by one MUTANTS replacement of the current overlay (kept under drivers/mutants/); it passes only if
the runner exits 1 with failures > 0 and no parse/script error. The overlay copy is restored before the
snapshot integrity check. Pass the same --cases= as run, so that A01 stays green and only the mutated
behaviour can fail. <name>@<tag> reruns the same mutant on a later overlay under the label mutant-<name>-<tag>
(and mutant copy layout-<name>-<tag>.gd); no earlier result is overwritten.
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
PY = '/usr/bin/python3'
RUNNER = 'tests/formal/ft07_model_runner.gd'
REF = 'tests/formal/ft07_a01_ref.py'
CONTENT = 'content/formal-f1-content-1.0.0'
RUNNERS = {'ft07':RUNNER}
FIXED = ['project.godot','formal_main.tscn','src/formal','content','assets/formal','tests/formal']
NEW = []
OVERLAYS = {rel:ROOT/rel for rel in ['src/formal/model/layout.gd','src/formal/ui/reasons.gd',RUNNER]}
HEAD_EQUAL = ['src/formal/model/world.gd','src/formal/model/commands.gd','src/formal/model/tick.gd',
              'src/formal/model/dec.gd','src/formal/model/econ.gd','src/formal/model/tech.gd',
              'src/formal/save/codec.gd','src/formal/content/catalog.gd','src/formal/session/session.gd',
              'src/formal/formal_main.gd','src/formal/ui/field_view.gd','src/formal/model/thermal.gd',
              CONTENT+'/buildings.json',REF]
WATCHDOG_S = 600
MODE = sys.argv[1]
LAYOUT = 'src/formal/model/layout.gd'
# Negative controls: one textual replacement each on the current layout.gd overlay. Each must make the
# runner fail (exit 1, failures > 0, no parse error); the overlay copy is restored and re-hashed after.
MUTANTS = {
    # §6.1 row 8: A03 set by every applied transaction, not only by a real anchor / rot change.
    'm1-a03-unconditional': ('\tif not moved.is_empty():\n\t\tfr["ach"]["a03_pending"] = true\n',
                             '\tfr["ach"]["a03_pending"] = true\n'),
    # §7.2: the log is not trimmed to LOG_MAX (FIFO 32).
    'm2-no-fifo-trim': ('\twhile txl.size() > LOG_MAX:\n\t\ttxl.pop_front()\n', ''),
    # §6.1 row 7: a changed quote_key is not sent back for reconfirmation.
    'm3-no-reconfirm': ('\tif q["quote_key"] != confirmed_qk:\n\t\treturn _applied(false, w, [_r("NEEDS_RECONFIRM")], q, null)\n', ''),
    # §7.1: the healthy generator basis carries its current refund (natural wear would change the key).
    'm4-healthy-basis-refund': ('"status": "ok"}', '"status": "ok", "refund_C": Dec.fmt(l["refund_C"])}'),
    # §7.1: the actual stock amount enters the STOCK_LOSS risk (and so the key).
    'm5-stock-amount-in-risk': ('"stock": st})', '"stock": st, "stock_mE": d["stock_mE"]})'),
    # §6.1 row 8: field_rev not advanced / advanced twice.
    'm6-rev-not-advanced': ('\tfr["field_rev"] += 1\n', ''),
    'm7-rev-plus-two': ('\tfr["field_rev"] += 1\n', '\tfr["field_rev"] += 2\n'),
    # §4.3 / §6.1 row 8: the new ids are not consecutive.
    'm8-ids-skip': ('\t\t\t\tnext_id += 1\n', '\t\t\t\tnext_id += 2\n'),
    # §6.1 row 8: a moved row's heat is refreshed (every column but x / y / rot must be kept).
    'm9-move-refreshes-heat': ('\t\t\td["rot"] = t["rot"]\n',
                               '\t\t\td["rot"] = t["rot"]\n\t\t\tif d.has("heat_mH"):\n\t\t\t\td["heat_mH"] = 0\n'),
    # m9 as first written also set heat_mH = 0 on non-generator rows (null there), which World.validate
    # rejects (INVARIANT), so it never reached the column check. m9b refreshes only a generator's heat
    # (a valid world), so only the A03 kept-column checks can catch it. m9 and its run are kept as run.
    'm9b-move-refreshes-g-heat': ('\t\t\td["rot"] = t["rot"]\n',
                                  '\t\t\td["rot"] = t["rot"]\n\t\t\tif d["heat_mH"] != null:\n\t\t\t\td["heat_mH"] = 0\n'),
    # §7.1: lmax_ms left out of the healthy basis.
    'm10-no-lmax': ('"lmax_ms": cat.kinds[d["kind"]]["life_running_s"] * 1000, ', ''),
    # §7.1: coins enter the key document.
    'm11-coins-in-key': ('"risks": q["risks"].duplicate(true)}', '"risks": q["risks"].duplicate(true), "coins_uC": w["coins_uC"]}'),
    # §7.2: the log keeps the receipt container itself (receipt and world share it).
    'm12-receipt-shared': ('txl.append(entry.duplicate(true))', 'txl.append(entry)'),
    # §8: another intent document version (the literal canonical text no longer hashes to intent_hash).
    'm13-intent-doc-version': ('const INTENT_V := "layout-intent-1"', 'const INTENT_V := "layout-intent-0"'),
}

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
    assert not games, 'Game/editor instance active; no launch'

def overlay(version):
    rows = []
    vdir = E/('drivers/under-test-v%d' % version)
    vdir.mkdir(parents=True,exist_ok=False)
    for rel,src in OVERLAYS.items():
        before = sha(SNAP/rel) if (SNAP/rel).exists() else None
        shutil.copyfile(src,SNAP/rel)
        shutil.copyfile(src,vdir/Path(rel).name)
        tracked = subprocess.run(['git','ls-files','--error-unmatch',rel],cwd=ROOT,capture_output=True).returncode == 0
        rows.append({'path':rel,'from':str(src),'tracked_at_head':tracked,'new_file':rel in NEW,
                     'snapshot_before_sha256':before,'overlay_sha256':sha(SNAP/rel),
                     'copy':str((vdir/Path(rel).name).relative_to(E))})
    for rel in HEAD_EQUAL:
        assert (SNAP/rel).read_bytes() == subprocess.check_output(['git','show','HEAD:'+rel],cwd=ROOT), rel+' must stay the HEAD copy'
    return {'version':version,'utc':now(),'files':rows,'equal_to_head':HEAD_EQUAL}

if MODE == 'prepare':
    assert not SNAP.exists(), 'Do not overwrite fixed input'
    head = subprocess.check_output(['git','rev-parse','HEAD'],cwd=ROOT,text=True).strip()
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
    host = {'model':subprocess.check_output(['sysctl','-n','hw.model'],text=True).strip(),
            'ncpu':subprocess.check_output(['sysctl','-n','hw.ncpu'],text=True).strip(),
            'os':subprocess.check_output(['sw_vers','-productVersion'],text=True).strip()}
    put('fixed-input.json',{'snapshot_commit':head,'selection':FIXED,'reference_source':REF_SOURCE,
        'overlay':ov,'overlay_history':[ov],'files':files,'host':host,
        'guard_sha256':hashlib.sha256(guard_bytes).hexdigest(),
        'engine_path':str(GODOT),'engine_sha256':sha(GODOT)})

spec = importlib.util.spec_from_file_location('guard',E/'drivers/launch_guard.py')
guard = importlib.util.module_from_spec(spec)
spec.loader.exec_module(guard)
defaults = guard.default_protected(os.environ)
real_home = pwd.getpwuid(os.getuid()).pw_dir
home_roots = sorted({real_home,os.environ.get('HOME',real_home)})
PROFILE = E/'home-and-default-protection.sb'

if MODE == 'prepare':
    profile = '(version 1)\n(allow default)\n'
    for home_root in home_roots:
        profile += '(deny file-read* (require-all (subpath '+json.dumps(home_root,ensure_ascii=False)+') '+''.join(
            '(require-not (subpath '+json.dumps(str(p),ensure_ascii=False)+')) ' for p in [E,APP])+'))\n'
        profile += '(deny file-write* (require-all (subpath '+json.dumps(home_root,ensure_ascii=False)+') (require-not (subpath '+json.dumps(str(E),ensure_ascii=False)+'))))\n'
    profile += '(deny file-write* (require-all (subpath '+json.dumps(str(SNAP),ensure_ascii=False)+') (require-not (subpath '+json.dumps(str(SNAP/'.godot'),ensure_ascii=False)+'))))\n'
    for p in defaults:
        profile += '(deny file-write* (subpath '+json.dumps(p,ensure_ascii=False)+'))\n'
    PROFILE.write_text(profile)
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
    canary.write_text('FT07 S2 self-owned HOME boundary canary\n')
    before = {'sha256':sha(canary),'mtime_ns':canary.stat().st_mtime_ns}
    code = 'import pathlib,sys; p=pathlib.Path(sys.argv[1]); denied=[]\nfor mode in ["r","w"]:\n try:\n  with p.open(mode) as f: f.read() if mode=="r" else f.write("bad")\n except PermissionError: denied.append(mode)\nprint(denied); assert denied==["r","w"]'
    argv = ['/usr/bin/sandbox-exec','-f',str(PROFILE),PY,'-I','-c',code,str(canary)]
    r = subprocess.run(argv,cwd=E,capture_output=True,text=True,timeout=15)
    after = {'sha256':sha(canary),'mtime_ns':canary.stat().st_mtime_ns}
    put('home-canary.json',{'argv':argv,'exit':r.returncode,'stdout':r.stdout,'stderr':r.stderr,'before':before,'after':after,'unchanged':before==after})
    assert r.returncode == 0 and before == after
    print('prepare PASS: HEAD snapshot + %d overlays + texture cache + HOME read/write canary; no engine launched' % len(OVERLAYS))
elif MODE == 'cases':
    n = 1
    while (E/('a01-cases-v%d.json' % n)).exists():
        n += 1
    name = 'a01-cases-v%d.json' % n
    seed = sys.argv[2] if len(sys.argv) > 2 else '20261017'
    argv = ['/usr/bin/sandbox-exec','-f',str(PROFILE),PY,'-I',str(SNAP/REF),str(SNAP/CONTENT),str(E/name),seed]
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
elif MODE in ('parse','run','mutant'):
    mutant = None
    if MODE == 'parse':
        label,key,extra = 'parse-'+sys.argv[2]+''.join('-'+x for x in sys.argv[3:4]),sys.argv[2],[]
    elif MODE == 'run':
        label,key,extra = sys.argv[2],sys.argv[3],sys.argv[4:]
    else:
        # NAME[@TAG]: the tag only names the result (a rerun of one mutant on a later overlay), never the edit.
        mutant,_,tag = sys.argv[2].partition('@')
        label,key,extra = 'mutant-'+mutant+('-'+tag if tag else ''),'ft07',sys.argv[3:]
    runner = RUNNERS[key]
    assert not (E/(label+'-result.json')).exists(), 'Preserve prior result; do not overwrite'
    (E/label).mkdir(exist_ok=False)
    gate(label)
    if mutant:
        manifest0 = json.loads((E/'fixed-input.json').read_text())
        cur_copy = E/manifest0['overlay']['files'][[f['path'] for f in manifest0['overlay']['files']].index(LAYOUT)]['copy']
        src = (SNAP/LAYOUT).read_text()
        assert src == cur_copy.read_text(), 'snapshot layout.gd must be the current overlay before mutating'
        old,new = MUTANTS[mutant]
        assert src.count(old) == 1, ('mutation anchor must occur once',mutant)
        (E/'drivers/mutants').mkdir(exist_ok=True)
        mfile = E/('drivers/mutants/layout-%s.gd' % (mutant+('-'+tag if tag else '')))
        assert not mfile.exists(), 'Preserve prior mutant copy; do not overwrite'
        mfile.write_text(src.replace(old,new))
        shutil.copyfile(mfile,SNAP/LAYOUT)
        put(label+'-mutation.json',{'mutant':mutant,'file':LAYOUT,'base_copy':str(cur_copy.relative_to(E)),
            'base_sha256':sha(cur_copy),'mutant_copy':str(mfile.relative_to(E)),'mutant_sha256':sha(mfile),
            'old':old,'new':new})
    before = metadata(defaults)
    put(label+'-default-before.json',before)
    limit = 120 if MODE == 'parse' else WATCHDOG_S
    timing = {}
    def spawn(argv):
        actual = ['/usr/bin/sandbox-exec','-f',str(PROFILE)]+argv
        put(label+'-argv.json',{'guard_argv':argv,'actual_argv':actual,'cwd':str(SNAP),'watchdog_s':limit,
            'runner':runner,'runner_sha256':sha(SNAP/runner),
            'overlay_sha256':{rel:sha(SNAP/rel) for rel in OVERLAYS},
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
    game = [] if MODE == 'parse' else ['--out='+str(out/'result.json')]+extra
    status,result = guard.run(str(GODOT),str(out/'save'),defaults,engine+['++']+game,spawn)
    after = metadata(defaults)
    put(label+'-default-after.json',after)
    put(label+'-default-comparison.json',{'metadata_identical':before==after,'contents_read':False})
    gate('after-'+label)
    if mutant:
        shutil.copyfile(cur_copy,SNAP/LAYOUT)
    manifest = json.loads((E/'fixed-input.json').read_text())
    changed = [m['path'] for m in manifest['files'] if sha(SNAP/m['path']) != m['sha256']]
    put(label+'-input-integrity.json',{'changed_files':changed,'unchanged':not changed,
        'mutant_restored_from':str(cur_copy.relative_to(E)) if mutant else None})
    err = (E/(label+'-stderr.txt')).read_text()
    clean = status == 'SPAWNED' and not timing.get('watchdog_fired') and not re.search(r'SCRIPT ERROR|ERROR:|Parse Error',err)
    engine_ok = clean and result[1] == (1 if mutant else 0)
    ok = engine_ok and before == after and not changed
    summary = {}
    if MODE in ('run','mutant'):
        rf = out/'result.json'
        rec = json.loads(rf.read_text()) if rf.exists() else None
        summary = {'checks':rec and rec['checks'],'failures':rec and rec['failures'],
            'failed':[r['id']+' '+r['name'] for r in rec['results'] if not r['ok']] if rec else None}
        if mutant:
            ok = ok and rec is not None and rec['failures'] > 0
            summary['detected'] = ok
        else:
            ok = ok and rec is not None and rec['failures'] == 0 and rec['checks'] > 0
    put(label+'-result.json',{'pass':ok,
        'status':('DETECTED (mutant rejected)' if ok else 'NOT DETECTED; STOP') if mutant else
            ('PASS' if ok else ('INCOMPLETE (watchdog)' if timing.get('watchdog_fired') else 'FAIL; STOP')),
        'guard_status':status,'engine_ok':engine_ok,'defaults_identical':before==after,
        'input_unchanged':not changed,**summary,**timing})
    print(label,'PASS' if ok else 'NOT PASS; STOP',timing,summary,err[-3000:])
    sys.exit(0 if ok else 1)
else:
    raise SystemExit('unknown mode')
