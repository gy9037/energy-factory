"""S3-only evidence: isolated mutations, raw gates, source/old-run audit, final-before-seal."""
import argparse, collections, hashlib, json, os, re, shutil, subprocess
from pathlib import Path
from PIL import Image, ImageStat
from ui_error_gate import classify, attempt_ok

P = Path(__file__).resolve().parents[2]
ap = argparse.ArgumentParser()
ap.add_argument('--run-root', type=Path, required=True)
ap.add_argument('--negative', action='store_true')
ap.add_argument('--verify', action='store_true')
a = ap.parse_args()
N = a.run_root.resolve()
assert N.parent == P/'docs/verification/evidence/ui-remainder'
def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()
def load(p): return json.loads(p.read_text())
def dump(p, obj):
    with p.open('x') as f: json.dump(obj, f, ensure_ascii=False, indent=2)
if a.verify:
    rows = (N/'SHA256SUMS').read_text().splitlines()
    assert all(sha(N/r.split('  ',1)[1]) == r.split('  ',1)[0] for r in rows)
    print(json.dumps({'members':len(rows),'sha':sha(N/'SHA256SUMS'),'matches':True}))
    raise SystemExit()
assert not (N/'SHA256SUMS').exists(), 'sealed root immutable'
if a.negative:
    for name, file, needle, replacement, target in [
        ('pending-as-check','src/formal/ui/tutorial_panel.gd','return "step-pending"','return "icon-check"','transition pending exact texture'),
        ('unread-as-check','src/formal/ui/help_panel.gd','("check" if topic in view["seen_help"] else "help")','("check" if topic in view["seen_help"] else "check")','read false exact texture'),
        ('mixed-type-hidden','src/formal/formal_main.gd','icon.visible = not completion_shown[pair[2]].is_empty()','icon.visible = not completion_shown[pair[2]].is_empty() and pair[1] != "tutorial"','toast type visible tutorial'),
    ]:
        d=N/('negative-'+name+'-r2');d.mkdir();runtime=d/'runtime'
        shutil.copytree(N/'s3-final/runtime',runtime)
        f=runtime/file;before=f.read_text();assert before.count(needle)==1
        f.write_text(before.replace(needle,replacement))
        home=d/'home';home.mkdir();env=os.environ.copy()
        env.update(HOME=str(home),XDG_CONFIG_HOME=str(home/'.config'),XDG_DATA_HOME=str(home/'.local/share'),XDG_CACHE_HOME=str(home/'.cache'))
        engine=P/'.tools/godot-macos/Godot.app/Contents/MacOS/Godot'
        argv=[str(engine),'--headless','--path',str(runtime),'--script','tests/formal/ft10_ui_s3_runner.gd','++','--scratch='+str(d/'scratch'),'--out='+str(d/'result.json')]
        dump(d/'argv.json',{'argv':argv,'cwd':str(runtime),'home':str(home),'timeout':120,'engine_sha':sha(engine),'test_sha':sha(runtime/'tests/formal/ft10_ui_s3_runner.gd'),'source_manifest_sha':sha(N/'s3-final/source-manifest.json'),'mutation':name,'file':file,'before_sha':hashlib.sha256(before.encode()).hexdigest(),'after_sha':sha(f)})
        r=subprocess.run(argv,cwd=runtime,env=env,capture_output=True,timeout=120)
        (d/'stdout.txt').write_bytes(r.stdout);(d/'stderr.txt').write_bytes(r.stderr)
        errors=classify(r.stdout,r.stderr,name);dump(d/'errors.json',errors)
        result=load(d/'result.json')
        hits=[x['name'] for x in result['results'] if not x['ok'] and target in x['name']]
        killed=r.returncode==1 and result['failures']>0 and bool(hits) and errors['pass']
        dump(d/'exit.json',{'exit':r.returncode,'timeout':False,'checks':result['checks'],'failures':result['failures'],'target_failures':hits,'killed':killed,'result_sha':sha(d/'result.json')})
        print(name,killed,result['failures']);assert killed
    raise SystemExit()

attempts=['s3-final','s2-regression','suite-final']
sources={}
for name in attempts:
    manifest=load(N/name/'source-manifest.json')
    sources[name]={'count':len(manifest),'runtime_matches':all(sha(N/name/'runtime'/p)==h for p,h in manifest.items()),'product_matches':all(sha(P/p)==h for p,h in manifest.items())}
assert all(x['runtime_matches'] and x['product_matches'] for x in sources.values())
dump(N/'source-audit.json',sources)
old=P/'docs/verification/evidence/ui-remainder/run-20261026T180614Z-s2-fix3/suite-final'
def counts(root):
    return collections.Counter((r['id'],re.sub(r'/key-\d+','/key-N',r['name'])) for r in load(root/'jobs/ft07ui/result.json')['results'])
left,right=counts(old),counts(N/'suite-final')
count_audit={'same_test_sha':sha(old/'runtime/tests/formal/ft07_ui_runner.gd')==sha(P/'tests/formal/ft07_ui_runner.gd'),'old_checks':sum(left.values()),'new_checks':sum(right.values()),'old_unique':len(left),'new_unique':len(right),'missing':list(left.keys()-right.keys()),'added':list(right.keys()-left.keys()),'delta':[{'id':k[0],'name':k[1],'old':left[k],'new':right[k]} for k in sorted(left.keys()|right.keys()) if left[k]!=right[k]]}
dump(N/'count-audit.json',count_audit)
assert count_audit['same_test_sha'] and not count_audit['missing'] and not count_audit['added']
screens=[]
for name in attempts:
    for f in sorted((N/name).glob('jobs/*/screens/*.png')):
        im=Image.open(f).convert('RGB');colors=im.getcolors(im.width*im.height);std=max(ImageStat.Stat(im).stddev)
        screens.append({'file':str(f.relative_to(N)),'sha256':sha(f),'size':im.size,'unique_colors':len(colors),'std':std,'nonblank':len(colors)>32 and std>3,'source':'Godot SubViewport; not physical DPI','visual':'not inspected: model image input unavailable'})
assert screens and all(x['nonblank'] for x in screens)
dump(N/'screenshots.json',screens)
mapping={
 'icon-settings':'settings_panel.refresh: SessionNote', 'icon-tutorial':'tutorial_panel._refresh_symbols: Status; formal_main._refresh_completion_symbols: tutorial type',
 'icon-help':'help_panel.apply_symbols: unread SeenState; tutorial related-help Text', 'icon-notifications':'formal_main._open_history: Title and nonempty Info',
 'icon-achievement':'formal_main._refresh_completion_symbols: achievement type (including mixed)',
 'step-current':'tutorial_panel.step_symbol: recommended', 'step-pending':'tutorial_panel.step_symbol: remaining known steps', 'step-skipped':'tutorial_panel.step_symbol: skipped',
 'icon-check':'tutorial completed/review/help read; help SeenState read; existing research done',
 'icon-empty':'history Info only both saved arrays empty; existing devices/events empty', 'icon-info':'tutorial Result generic text; existing information states',
}
usage=[]
for row in load(P/'docs/formal-art/ui-remainder-import-record.json')['assets']:
    key=row['id'].removeprefix('efui-')
    usage.append({'id':row['id'],'source_sha256':row['source_sha256'],'product_sha256':sha(P/row['destination'].removeprefix('res://')),'source_size':row['source_size'],'nine_slice_ltrb':row['nine_slice_ltrb'],'S3_consumer':mapping.get(key),'status':'S3 exercised' if key in mapping else 'inherited S1/S2; not newly claimed S3','inherited_plan_consumers':row['planned_consumers'],'evidence':'s3-final/jobs/s3/s3-records.json and screenshots.json' if key in mapping else 'S1/S2 acceptance; s2-regression / suite-final where exercised','limitations':'46 imported does not mean every candidate location applied; Title optional_header height gate and textual compact HUD retained'})
dump(N/'asset-usage.json',usage)
(N/'screenshots-index.md').write_text('# S3 candidate screenshots\n\nNative Godot SubViewport, not physical DPI. Visual review pending non-author.\n\n'+'\n'.join('- `'+x['file']+'` — '+x['sha256'] for x in screens)+'\n')
tools=N/'tools';tools.mkdir()
for name in ['ui_s3_closeout.py','ui_remainder_run.py','ui_remainder_guard.py','ui_error_gate.py','ui_s2_finalize.py','ui_remainder_import.py']:
    shutil.copyfile(P/'docs/formal-art'/name,tools/name)
negatives={name:load(N/name/'exit.json') for name in ['negative-pending-as-check-r2','negative-unread-as-check-r2','negative-mixed-type-hidden-r2','negative-save']}
totals={}
for name in attempts:
    jobs=load(N/name/'final-integrity.json')['jobs']
    totals[name]={'checks':sum(j.get('checks') or 0 for j in jobs),'failures':sum(j.get('failures') or 0 for j in jobs),'test_errors':sum(j['errors']['total'] for j in jobs if j['name']!='import')}
final={'status':'review','scope':'S3 only; S4 not started','attempt_gates':{name:attempt_ok(N/name) for name in attempts},'totals':totals,'guard':load(N/'guard-result.json'),'negative':negatives,'screenshots':len(screens),'sources':sources,'visual':'unverified; image input unavailable','failed_attempts':['suite-01: matrix4/help1/matrix-shot4 layout failures; preserved'],'early_attempts':['s3-01: original display fixtures 1430/0','affected-02: product-final, before additional S3 test coverage, 8557/0']}
final['pass']=all(final['attempt_gates'].values()) and final['guard']['pass'] and len(negatives)==4 and all(x['killed'] for x in negatives.values())
dump(N/'final-integrity.json',final)
files=[f for f in N.rglob('*') if f.is_file() and not set(f.relative_to(N).parts)&{'.godot','home','scratch','__pycache__'} and f.name!='SHA256SUMS']
(N/'SHA256SUMS').write_text(''.join(sha(f)+'  '+str(f.relative_to(N))+'\n' for f in sorted(files)))
print(json.dumps({'pass':final['pass'],'totals':totals,'screenshots':len(screens),'members':len(files),'sha':sha(N/'SHA256SUMS')},indent=2))
assert final['pass']
