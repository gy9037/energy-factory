"""Derive a new protected run from the pinned migration driver; never edit prior evidence."""
from pathlib import Path
import hashlib, json, subprocess, sys

P = Path(__file__).resolve().parents[2]
E = P/'docs/verification/evidence/ft06/run-20261027T032500Z-ft0405-closeout'
OLD = 'docs/verification/evidence/ft06/run-20261021T144623Z-ft0405m-r1/drivers/ft0405_run.py'
CHANGED = ['src/formal/model/operating_step.gd', 'tests/formal/ft05_runner.gd',
           'tests/formal/ft05_v03_runner.gd', 'tests/formal/ft05_v09_runner.gd',
           'tests/formal/ft05_s1_job_runner.gd']

def sha(p):
    h = hashlib.sha256()
    with p.open('rb') as f:
        for b in iter(lambda: f.read(1048576), b''): h.update(b)
    return h.hexdigest()

def dump(name, data):
    (E/name).write_text(json.dumps(data, ensure_ascii=False, indent=2)+'\n')

def scan():
    return {str(p.relative_to(P)): sha(p) for p in (P/'docs/verification/evidence').rglob('*')
            if p.is_file() and not p.is_symlink() and E not in p.parents
            and not any(x.startswith('run-20261027T032500Z-ft0405-closeout') for x in p.parts)}

if sys.argv[1] == 'prepare':
    E.mkdir(exist_ok=True)
    (E/'drivers').mkdir(exist_ok=True)
    assert not (E/'old-evidence-before.json').exists(), 'do not overwrite baseline'
    dump('old-evidence-before.json', scan())
    protected = P/'docs/verification/evidence/ui-remainder/run-20261026T124045Z/protected-before.json'
    rows = json.loads(protected.read_text())
    dump('protected-before.json', {p: sha(P/p) for p in rows})
    dump('protected-reference.json', {'path':str(protected),'count':len(rows),
         'exceptions':['src/formal/model/operating_step.gd'],
         'preexisting_differences':[p for p,h in rows.items() if sha(P/p)!=h]})
    dump('overlay.json', {p:sha(P/p) for p in CHANGED})
    src = subprocess.check_output(['git','show','3269b4db:'+OLD],cwd=P,text=True)
    src = src.replace("BASE = 'a2d0c681a920b7dfeab2d91c06a215cb6e6ecd41'", "BASE = 'e66f5e6641d5e30055b72a03c5324ab43b4a6aa5'")
    start = src.index('NOT_RUN = ')
    end = src.index("INPUTS = E/'inputs'",start)
    src = src[:start]+'NOT_RUN = {}\n'+src[end:]
    src = src.replace("assert not st['diff_vs_source'] and not st['untracked_non_uid'], st",
        "assert st['diff_vs_source'] == ['src/formal/model/operating_step.gd'] and not st['untracked_non_uid'], st")
    needle = "    head_equal = git('ls-tree'"
    idx = src.index(needle)
    src = src[:idx]+"    overlay = json.loads((E/'overlay.json').read_text())\n    for rel,h in overlay.items():\n        assert sha(ROOT/rel) == h\n        shutil.copyfile(ROOT/rel,SNAP/rel)\n"+src[idx:]
    src = src.replace("assert (SNAP/rel).read_bytes() == git('show',head+':'+rel,text=False), rel+' must stay the pinned source copy'",
        "assert sha(SNAP/rel) == overlay[rel] if rel in overlay else (SNAP/rel).read_bytes() == git('show',head+':'+rel,text=False), rel")
    src = src.replace("'overlay':[]", "'overlay':overlay")
    src = src.replace("LIFE_JOBS = {}", "JOBS['v09pump'] = ('tests/formal/ft05_v09_runner.gd', ['--mode=pump','--fixture=dense','--gap=2','--frames=100000','--cap=30'])\nLIFE_JOBS = {}")
    src = src.replace("assert base_diff == [], ('test-only lane: product source must equal a2d0c681', base_diff)", "assert base_diff == [], ('committed product must equal accepted UI base; explicit hashed overlay follows', base_diff)")
    src = src.replace('product == a2d0c681', 'product base == e66f5e66 plus explicit overlay')
    (E/'drivers/ft0405_run.py').write_text(src)
    print(E, flush=True)
    subprocess.run([sys.executable,str(E/'drivers/ft0405_run.py'),'prepare','HEAD'],cwd=P,check=True)
elif sys.argv[1] == 'retry':
    previous = E
    E = E.with_name(E.name+'-r2')
    E.mkdir(exist_ok=False)
    (E/'drivers').mkdir()
    for name in ['old-evidence-before.json','protected-before.json','protected-reference.json','overlay.json']:
        (E/name).write_bytes((previous/name).read_bytes())
    src=(previous/'drivers/ft0405_run.py').read_text()
    cache=P/'docs/verification/evidence/ui-remainder/run-20261026T213525Z-s4-fix/notice-03/runtime/.godot/imported'
    assert cache.is_dir()
    src=src.replace("CACHE_FROM = [ROOT/'.godot/imported',", "CACHE_FROM = [Path("+repr(str(cache))+"),ROOT/'.godot/imported',")
    (E/'drivers/ft0405_run.py').write_text(src)
    subprocess.run([sys.executable,str(E/'drivers/ft0405_run.py'),'prepare','HEAD'],cwd=P,check=True)
elif sys.argv[1] == 'protect':
    E = E.with_name(E.name+'-r2')
    before=json.loads((E/'old-evidence-before.json').read_text()); after=scan()
    protected=json.loads((E/'protected-before.json').read_text())
    result={'old_evidence_count':len(before),'old_evidence_changed':[p for p,h in before.items() if after.get(p)!=h],
        'old_evidence_added':sorted(set(after)-set(before)), 'protected_count':len(protected),
        'protected_changed':[p for p,h in protected.items() if sha(P/p)!=h],
        'authorized_product_slice':'src/formal/model/operating_step.gd'}
    dump('protection-result.json',result); print(json.dumps(result))
    assert not result['old_evidence_changed'] and not result['old_evidence_added']
    assert not result['protected_changed']
