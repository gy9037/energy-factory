"""FT-07 S4 wrapper (B group B01-B04: blueprint store §7.2 / §8 on the world store's lock and link guard;
the FT-07 S3 session / model runners and the FT-03/04/05/M1 runners as regression), adapted from
ft07/run-20261017T162750Z-s3c/drivers/ft07_run.py (same gates, isolation and evidence layout).
prepare: git archive HEAD (S3 e39d4e1, selection below), overlay the S4 working copies
(src/formal/save/blueprint_store.gd and tests/formal/ft07_store_runner.gd new; src/formal/save/world_store.gd
modified on top of S3), hash everything, texture cache bound by source MD5, FT-02 launch guard from 3dc7983,
sandbox profile, HOME read/write canary, default-dir metadata baseline. Every other tracked file under
src/formal, tests/formal and content is re-asserted byte-equal to HEAD on every overlay (field_view.gd is
uncommitted art work in the worktree; the snapshot holds its HEAD copy).
cases: run the snapshot copy of the Python exact reference (sandboxed, python3 -I) on the snapshot content
dir and write a01-cases-vN.json (never overwritten) plus its metadata; only the ft07 model regression reads it.
reoverlay: re-bind the overlays after a STOP (every version kept under drivers/under-test-vN/).
parse <key> | run <label> <key> [args]: process gate (load average, top CPU) before/after, sandboxed real-path
engine via guard.run, 600 s watchdog, default-dir metadata compare (contents never read), snapshot integrity,
STOP on any engine error line not declared for that runner or on a failed check. One engine at a time.
The store runner ft07b gets --scratch=<label>/scratch --out=; the other session-level runners also --screens=;
the model runner ft07 only --out=.
mutant <name>[@tag] [key] [args]: negative control. Same gates and isolation as run, but one snapshot file
(blueprint_store.gd or world_store.gd, per MUTANTS) is replaced by one textual replacement of its current
overlay (kept under drivers/mutants/); it passes only if the runner (default ft07b) exits 1 with failures > 0
and no parse/script error. The anchor is checked before anything is created; the overlay copy is restored
before the snapshot integrity check.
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
BRUNNER = 'tests/formal/ft07_store_runner.gd'
REF = 'tests/formal/ft07_a01_ref.py'
CONTENT = 'content/formal-f1-content-1.0.0'
RUNNERS = {'ft07b':BRUNNER,'ft07s':'tests/formal/ft07_session_runner.gd','ft07':'tests/formal/ft07_model_runner.gd',
           'ft04s':'tests/formal/ft04_session_runner.gd','ft04m':'tests/formal/ft04_model_runner.gd',
           'ft03m':'tests/formal/ft03_model_runner.gd','ft05':'tests/formal/ft05_runner.gd',
           'm1':'tests/formal/m1_runner.gd','m1fb':'tests/formal/m1_feedback_runner.gd'}
MODEL_ONLY = {'ft07'}
STORE_ONLY = {'ft07b'}
# Declared exception (same as ft05/run-20261017T033948Z-ir03): ft03_model_runner t09 feeds a deliberately
# non-JSON save; the engine logs this one parse error. Only this line, only for ft03m.
FT03M_STDERR = "ERROR: Parse JSON failed. Error at line 0: Expected 'true', 'false', or 'null', got 'not'"
ALLOWED_STDERR = {'ft03m':[FT03M_STDERR]}
FIXED = ['project.godot','formal_main.tscn','src/formal','content','assets/formal','tests/formal']
BS = 'src/formal/save/blueprint_store.gd'
WS = 'src/formal/save/world_store.gd'
NEW = [BS,BRUNNER]
OVERLAYS = {rel:ROOT/rel for rel in [BS,WS,BRUNNER]}
HEAD_EQUAL = [p for p in subprocess.check_output(['git','ls-files','--','src/formal','tests/formal','content'],
              cwd=ROOT,text=True).splitlines() if p not in OVERLAYS]
WATCHDOG_S = 600
MODE = sys.argv[1]
# Negative controls: one textual replacement each on the current overlay of one file. Each must make the
# store runner fail (exit 1, failures > 0, no parse error); the overlay copy is restored and re-hashed after.
MUTANTS = {
    # B01 / L-06: classify parses an envelope over 256 KiB (no size check before the parse).
    'b1-no-size-cap': (BS,'\tif bytes.size() > MAX_BYTES:\n\t\treturn _k("unknown", "超过 256 KiB 上限，未解析")\n',''),
    # B01: a name of 41 code points accepted.
    'b2-name-41': (BS,'const NAME_MAX := 40','const NAME_MAX := 41'),
    # B01: leading Unicode spaces kept.
    'b3-no-front-trim': (BS,'\twhile a < b and s.unicode_at(a) in SPACES:\n\t\ta += 1\n',''),
    # B03: the payload's gen not bound to the file name.
    'b4-gen-unbound': (BS,'if p["blueprint_id"] != want["id"] or p["gen"] != want["gen"] or p["op"] != want["op"] \\',
                       'if p["blueprint_id"] != want["id"] or p["op"] != want["op"] \\'),
    # B03 / L-06: a newer schema treated as damaged (skipped towards an older generation).
    'b5-future-skipped': (BS,'return _k("future", ','return _k("invalid", '),
    # B03 / L-06: other rules / content treated as damaged.
    'b6-mismatch-skipped': (BS,'return _k("mismatch", ','return _k("invalid", '),
    # B03: future / mismatch / unknown IDs writable.
    'b7-barriers-writable': (BS,'return state in ["future", "mismatch", "unknown", "blocked", "deleted"]',
                             'return state in ["blocked", "deleted"]'),
    # B04: a damaged / future delete mark is passed over (falls back to the save generations below it).
    'b8-mark-falls-back': (BS,'\t\tif c["op"] == "delete":\n\t\t\te["gen"] = c["gen"]\n',
                           '\t\tif c["op"] == "delete" and c["kind"] == "valid":\n\t\t\te["gen"] = c["gen"]\n'),
    # B02: a deleted ID keeps its quota share.
    'b9-quota-counts-deleted': (BS,'if not (ids[id]["state"] in ["residue", "deleted"]):',
                                'if not (ids[id]["state"] in ["residue"]):'),
    # B02: a pending-only residue takes a quota share.
    'b10-quota-counts-residue': (BS,'if not (ids[id]["state"] in ["residue", "deleted"]):',
                                 'if not (ids[id]["state"] in ["deleted"]):'),
    # B02: read-only IDs take no quota share.
    'b11-quota-skips-readonly': (BS,'if not (ids[id]["state"] in ["residue", "deleted"]):',
                                 'if not (ids[id]["state"] in ["residue", "deleted", "future", "mismatch", "unknown", "blocked"]):'),
    # B02: a 33rd ID accepted.
    'b12-quota-33': (BS,'if _used(s["ids"]) >= MAX_IDS:','if _used(s["ids"]) > MAX_IDS:'),
    # B02: four healthy generations kept.
    'b13-keep-4': (BS,'const KEEP := 3','const KEEP := 4'),
    # B04: delete leaves the healthy save generations in place.
    'b14-delete-keeps-gens': (BS,'if not _clean(field, e, 0):','if not _clean(field, e, KEEP - 1):'),
    # B03: a pending name does not raise the high-water mark.
    'b15-hw-skips-pending': (BS,'\t\te["hw"] = Dec.MAX_JSON_INT if g < 0 else maxi(e["hw"], g)\n\t\tif pn["op"] != "pending":\n',
                             '\t\tif pn["op"] != "pending":\n\t\t\te["hw"] = Dec.MAX_JSON_INT if g < 0 else maxi(e["hw"], g)\n'),
    # B03: an over-range name does not raise the high-water mark to 2^53 - 1.
    'b16-over-range-ignored': (BS,'e["hw"] = Dec.MAX_JSON_INT if g < 0 else maxi(e["hw"], g)',
                               'e["hw"] = e["hw"] if g < 0 else maxi(e["hw"], g)'),
    # B03: a new ID may take a "<hex>." prefix already present in the field dir.
    'b17-taken-ignored': (BS,'if not taken.has(h):','if h != "":'),
    # B03: 17 draws before giving up.
    'b18-id-tries-17': (BS,'const ID_TRIES := 16','const ID_TRIES := 17'),
    # §7.2 / B03: an existing pending name is written over (the target is still checked before the rename).
    'b19-pending-overwritten': (BS,'\tif _exists(target) or _exists(pending):\n\t\treturn "目标或 pending 已存在，不覆盖"\n',''),
    # B02: the rename trusted without comparing the final name's bytes.
    'b20-rename-trusted': (BS,'if WorldStore._sha(_bytes(target)) != sha:','if WorldStore._sha(_bytes(target)) == "":'),
    # B04 / L-05: a lost lock (owner.json gone or another token) not noticed before a write.
    'b21-no-lock-recheck': (BS,'\tif not ws._lock_is_mine():\n\t\treturn "写锁已不属于本进程"\n',''),
    # B04: the entries of the field dir are not link-guarded during the scan.
    'b22-scan-no-entry-guard': (BS,'\t\tif not _guard(field, [_dir(field).path_join(n)]):\n\t\t\treturn {"ok": false, "error": ws.ro_reason, "ids": {}, "taken": {}}\n',''),
    # B04: the commit does not guard the target / pending names before the existence check.
    'b23-commit-no-name-guard': (BS,'\tif not _guard(field, [target, pending]):\n\t\treturn ws.ro_reason\n\tif _exists(target) or _exists(pending):\n',
                                 '\tif _exists(target) or _exists(pending):\n'),
    # B04: opening the world does not see a link at blueprints/ itself.
    'w1-open-misses-bp-dir': (WS,'n in [QUAR_DIR, LOCK_DIR, BP_DIR]','n in [QUAR_DIR, LOCK_DIR]'),
    # B04: opening the world does not see a link among the entries of blueprints/ (a field dir).
    'w2-open-misses-field-dir': (WS,'\tfor sub in [QUAR_DIR, LOCK_DIR, BP_DIR]:\n','\tfor sub in [QUAR_DIR, LOCK_DIR]:\n'),
    # B04: opening the world does not see a link inside blueprints/<field>/.
    'w3-open-misses-field-entries': (WS,'\tif not out.has(BP_DIR) and DirAccess.dir_exists_absolute(_p(BP_DIR)):\n','\tif false:\n'),
    # B04 / L-05: the lock counted as ours whatever token owner.json holds.
    'w4-lock-token-ignored': (WS,'j.data.get("token") == token','true'),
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

# Texture caches copied into the snapshot .godot, each bound to its source by the .md5 source_md5 (SVG and
# the F01 v006 / F02 v009 terrain PNG of art batches A/B, both committed at HEAD).
CACHED = ['*.svg.import','*.png.import']
# Where a cache is taken from, in order: the worktree .godot, then the engine-written import of art batch B
# (same pinned engine, `--headless --import` on its after snapshot; it holds the F01 / F02 whole-day ctex).
CACHE_FROM = [ROOT/'.godot/imported',
              ROOT/'docs/verification/evidence/ft09/run-20261017T100308Z-artB/source-after/.godot/imported']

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
    binding = [bind(imp) for pat in CACHED for imp in sorted(SNAP.rglob(pat))]
    put('import-cache-binding.json',{'method':'copy only the texture cache whose .md5 source_md5 equals the snapshot source; no script cache',
        'from':[str(d) for d in CACHE_FROM],'patterns':CACHED,'engine_sha256':sha(GODOT),'count':len(binding),'files':binding})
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
    canary.write_text('FT07 S4 self-owned HOME boundary canary\n')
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
elif MODE == 'bindcache':
    # Add the caches of CACHED patterns that the snapshot .godot does not hold yet (no engine launched; the
    # snapshot manifest never covers .godot). Earlier bindings are kept; the additions are appended.
    doc = json.loads((E/'import-cache-binding.json').read_text())
    have = {b['source'] for b in doc['files']}
    added = [bind(imp) for pat in CACHED for imp in sorted(SNAP.rglob(pat))
             if str(imp.with_suffix('').relative_to(SNAP)) not in have]
    doc.setdefault('added_after_prepare',[]).append({'utc':now(),'patterns':CACHED,'count':len(added),'files':added})
    put('import-cache-binding.json',doc)
    print('bindcache added',[b['source'] for b in added])
elif MODE == 'reoverlay':
    manifest = json.loads((E/'fixed-input.json').read_text())
    ov = overlay(len(manifest['overlay_history'])+1)
    known = {m['path'] for m in manifest['files']}
    for m in manifest['files']:
        if m['path'] in OVERLAYS:
            m['sha256'] = sha(SNAP/m['path'])
            m['bytes'] = (SNAP/m['path']).stat().st_size
    assert all(rel in known for rel in OVERLAYS)
    manifest['overlay'] = ov
    manifest['overlay_history'].append(ov)
    put('fixed-input.json',manifest)
    print('reoverlay v%d' % ov['version'],[r['overlay_sha256'][:12] for r in ov['files']])
elif MODE == 'anchors':
    # No engine, nothing written: every mutation anchor occurs exactly once in the current overlay.
    counts = {name:(SNAP/target).read_text().count(old) for name,(target,old,new) in MUTANTS.items()}
    print(json.dumps(counts,indent=1))
    assert all(c == 1 for c in counts.values()), 'anchor count != 1'
elif MODE in ('parse','run','mutant'):
    mutant = None
    if MODE == 'parse':
        label,key,extra = 'parse-'+sys.argv[2]+''.join('-'+x for x in sys.argv[3:4]),sys.argv[2],[]
    elif MODE == 'run':
        label,key,extra = sys.argv[2],sys.argv[3],sys.argv[4:]
    else:
        # NAME[@TAG]: the tag only names the result (a rerun of one mutant on a later overlay), never the edit.
        mutant,_,tag = sys.argv[2].partition('@')
        rest = sys.argv[3:]
        key = rest.pop(0) if rest and rest[0] in RUNNERS else 'ft07b'
        label,extra = 'mutant-'+mutant+('-'+tag if tag else ''),rest
    runner = RUNNERS[key]
    assert not (E/(label+'-result.json')).exists(), 'Preserve prior result; do not overwrite'
    if mutant:
        target,old,new = MUTANTS[mutant]
        manifest0 = json.loads((E/'fixed-input.json').read_text())
        cur_copy = E/manifest0['overlay']['files'][[f['path'] for f in manifest0['overlay']['files']].index(target)]['copy']
        src = (SNAP/target).read_text()
        assert src == cur_copy.read_text(), 'snapshot file must be the current overlay before mutating'
        assert src.count(old) == 1, ('mutation anchor must occur once',mutant)
        mfile = E/('drivers/mutants/%s-%s.gd' % (Path(target).stem,mutant+('-'+tag if tag else '')))
        assert not mfile.exists(), 'Preserve prior mutant copy; do not overwrite'
    (E/label).mkdir(exist_ok=False)
    gate(label)
    if mutant:
        (E/'drivers/mutants').mkdir(exist_ok=True)
        mfile.write_text(src.replace(old,new))
        shutil.copyfile(mfile,SNAP/target)
        put(label+'-mutation.json',{'mutant':mutant,'file':target,'runner':key,'base_copy':str(cur_copy.relative_to(E)),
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
    if MODE == 'parse':
        game = []
    elif key in MODEL_ONLY:
        game = ['--out='+str(out/'result.json')]+extra
    elif key in STORE_ONLY:
        (out/'scratch').mkdir()
        game = ['--scratch='+str(out/'scratch'),'--out='+str(out/'result.json')]+extra
    else:
        (out/'scratch').mkdir()
        game = ['--scratch='+str(out/'scratch'),'--out='+str(out/'result.json'),'--screens='+str(out/'screens')]+extra
    status,result = guard.run(str(GODOT),str(out/'save'),defaults,engine+['++']+game,spawn)
    after = metadata(defaults)
    put(label+'-default-after.json',after)
    put(label+'-default-comparison.json',{'metadata_identical':before==after,'contents_read':False})
    gate('after-'+label)
    if mutant:
        shutil.copyfile(cur_copy,SNAP/target)
    manifest = json.loads((E/'fixed-input.json').read_text())
    changed = [m['path'] for m in manifest['files'] if sha(SNAP/m['path']) != m['sha256']]
    put(label+'-input-integrity.json',{'changed_files':changed,'unchanged':not changed,
        'mutant_restored_from':str(cur_copy.relative_to(E)) if mutant else None})
    err = (E/(label+'-stderr.txt')).read_text()
    errors = [l for l in err.splitlines() if re.search(r'SCRIPT ERROR|ERROR:|Parse Error',l)]
    allowed = ALLOWED_STDERR.get(key,[])
    unexpected = [l for l in errors if l not in allowed]
    clean = status == 'SPAWNED' and not timing.get('watchdog_fired') and not unexpected
    engine_ok = clean and result[1] == (1 if mutant else 0)
    ok = engine_ok and before == after and not changed
    summary = {'stderr_error_lines':errors,'stderr_allowed':allowed,'stderr_unexpected':unexpected}
    if MODE in ('run','mutant'):
        rf = out/'result.json'
        rec = json.loads(rf.read_text()) if rf.exists() else None
        summary.update({'checks':rec and rec['checks'],'failures':rec and rec['failures'],
            'failed':[str(r.get('id',r.get('case','')))+' '+r['name'] for r in rec['results'] if not r['ok']] if rec else None})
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
    short = {k:summary.get(k) for k in ('checks','failures','stderr_unexpected')}
    short['failed'] = (summary.get('failed') or [])[:20]
    print(label,'PASS' if ok else 'NOT PASS; STOP',timing,short,err[-3000:])
    sys.exit(0 if ok else 1)
else:
    raise SystemExit('unknown mode')
