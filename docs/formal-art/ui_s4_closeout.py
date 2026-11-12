"""Audit S4 originals and runtime consumers; write final before immutable seal."""
import argparse, collections, hashlib, html, json, re, shutil
from pathlib import Path
from PIL import Image, ImageStat
from ui_error_gate import attempt_ok
P=Path(__file__).resolve().parents[2]
ap=argparse.ArgumentParser();ap.add_argument('--run-root',type=Path,required=True);ap.add_argument('--verify',action='store_true');a=ap.parse_args()
N=a.run_root.resolve()
assert N.parent==P/'docs/verification/evidence/ui-remainder'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def load(p):return json.loads(p.read_text())
def dump(p,x):
    with p.open('x') as f:json.dump(x,f,ensure_ascii=False,indent=2)
if a.verify:
    rows=(N/'SHA256SUMS').read_text().splitlines()
    assert all(sha(N/r.split('  ',1)[1])==r.split('  ',1)[0] for r in rows)
    print(json.dumps({'members':len(rows),'matches':True,'sha':sha(N/'SHA256SUMS')}));raise SystemExit()
assert not (N/'SHA256SUMS').exists()
attempts=['s4-final','suite-final','s2-regression','s3-final']
sources={};totals={}
for name in attempts:
    manifest=load(N/name/'source-manifest.json')
    sources[name]={'count':len(manifest),'runtime_matches':all(sha(N/name/'runtime'/p)==h for p,h in manifest.items()),'product_matches':all(sha(P/p)==h for p,h in manifest.items())}
    assert all(sources[name][k] for k in ['runtime_matches','product_matches'])
    jobs=load(N/name/'final-integrity.json')['jobs']
    totals[name]={'checks':sum(j.get('checks') or 0 for j in jobs),'failures':sum(j.get('failures') or 0 for j in jobs),'test_errors':sum(j['errors']['total'] for j in jobs if j['name']!='import'),'import_known':sum(sum(j['errors']['known_import'].values()) for j in jobs if j['name']=='import')}
dump(N/'source-audit.json',sources)
old=P/'docs/verification/evidence/ui-remainder/run-20261026T185201Z-s3/suite-final'
def counts(root):return collections.Counter((r['id'],re.sub(r'/key-\d+','/key-N',r['name'])) for r in load(root/'jobs/ft07ui/result.json')['results'])
left,right=counts(old),counts(N/'suite-final')
audit={'same_test_sha':sha(old/'runtime/tests/formal/ft07_ui_runner.gd')==sha(P/'tests/formal/ft07_ui_runner.gd'),'old_checks':sum(left.values()),'new_checks':sum(right.values()),'old_unique':len(left),'new_unique':len(right),'missing':list(left.keys()-right.keys()),'added':list(right.keys()-left.keys()),'delta':[{'id':k[0],'name':k[1],'old':left[k],'new':right[k]} for k in sorted(left.keys()|right.keys()) if left[k]!=right[k]]}
assert audit['same_test_sha'] and not audit['missing'] and not audit['added']
dump(N/'count-audit.json',audit)
screens=[]
for name in attempts:
    for f in sorted((N/name).glob('jobs/*/screens/*.png')):
        im=Image.open(f).convert('RGB');std=max(ImageStat.Stat(im).stddev)
        colors=im.getcolors(im.width*im.height)
        screens.append({'file':str(f.relative_to(N)),'sha256':sha(f),'size':im.size,'unique_colors':len(colors),'std':std,'nonblank':len(colors)>32 and std>3,'visual':'pending non-author; executor image input unsupported'})
assert all(x['nonblank'] for x in screens)
dump(N/'screenshots.json',screens)
raw=load(N/'s4-final/jobs/s4/s4-coverage.json')
slots=collections.defaultdict(set)
required={'hud-selection','region-top','operations-top','research-top','devices-top','settings','tutorial-four-states','help-H01','notification-mixed','history-saved','confirmation','recovery-over-help'}
for row in raw['coverage']:
    slots[row['slot']].add(row['page'])
    f=Path(row['path']);assert f.is_file() and sha(f)==row['sha256']
    assert row['frame_post_draw_arrived'] and row['synced']
    assert row['size']==row['viewport']
assert len(slots)==12 and all(required<=pages for pages in slots.values())
dump(N/'coverage-audit.json',{'slots':{k:sorted(v) for k,v in slots.items()},'page_records':len(raw['coverage']),'required_pages':sorted(required),'pass':True,'physical_DPI_validated':False})
usage=[]
for asset in load(P/'docs/formal-art/ui-remainder-import-record.json')['assets']:
    key=asset['id'].removeprefix('efui-')
    rows=[r for r in raw['consumers'] if r['asset']==key]
    unique={}
    for r in rows:unique.setdefault((r['slot'],r['page'],r['property']),r)
    examples=list(unique.values())[:12]
    status='observed runtime consumer' if rows else 'blocked: no visible runtime consumer in S4 scanner'
    notes=[];supplement=[]
    if key in ['icon-error','icon-warning']:
        mode='halted' if key=='icon-error' else 'bankrupt'
        supplement=[str(p.relative_to(N)) for p in (N/'s2-regression/jobs/s2/screens').glob('save-*-'+mode+'-jobfalse-q0.png')]
        status='observed SaveState runtime consumer in S2 regression'
        notes=['Real SaveState label and exact texture assertions; test-side storage-state fixture, not disk fault injection.']
    if key in ['notice-info','notice-warning']:
        status='installed product consumer; S4 direct texture-to-screenshot proof blocked'
        notes=['formal_main.gd:486 tutorial_card notice-info' if key=='notice-info' else 'formal_main.gd:485 ro_bar / :489 panel.warn notice-warning','Hidden in supplemental fixture; original matrix entry screenshots exist but scanner did not record this style there. No claim of full runtime proof.']
    if key=='icon-chevron':
        status='blocked: imported only; no product consumer'
        notes=['Existing region/research buttons consume region/check/lock/info; no chevron assignment. Preserve native text; do not invent navigation to force coverage.']
    if key=='page-header':notes.append('SP/TP/HP 100 applied; 125/150 deferred by height; IS optional background not integrated.')
    if key.startswith('button-'):notes.append('Installed state style on a visible button is not proof that every hover/pressed/disabled state was painted in this screenshot.')
    product=P/asset['destination'].removeprefix('res://')
    assert sha(product)==asset['source_sha256']
    usage.append({'id':asset['id'],'status':status,'source_sha256':asset['source_sha256'],'product_sha256':sha(product),'source_size':asset['source_size'],'nine_slice_ltrb':asset['nine_slice_ltrb'],'observations':len(rows),'examples':examples,'supplemental_screens':supplement,'notes':notes})
assert len(usage)==46
dump(N/'asset-consumers.json',usage)
blocked=[r for r in usage if 'blocked' in r['status']]
dump(N/'blocked-list.json',{'assets':blocked,'visual_review':'All original images await non-author PM visual review; image input unavailable to executor','candidate_locations':['Compact HUD duplicated navigation/type icons omitted to preserve geometry','SP/TP/HP optional headers deferred at 125/150; IS header not applied'],'release_scope':'Not M2/Windows/physical DPI/full release acceptance'})
lines=['# S4 46-resource consumer audit','','Runtime texture identity is distinguished from installed state styles and imported-only assets.','']
for r in usage:
    lines+=['## '+r['id'],r['status'],f"SHA `{r['product_sha256']}`; size {r['source_size']}; slices {r['nine_slice_ltrb']}."]
    for e in r['examples'][:2]:lines.append(f"- `{e['node']}` / `{e['property']}`; `{e['slot']}-s4-{e['page']}.png` ({e['evidence_kind']})")
    lines.extend('- '+s for s in r['supplemental_screens']+r['notes']);lines.append('')
(N/'asset-consumers.md').write_text('\n'.join(lines))
index=['<!doctype html><meta charset="utf-8"><title>S4 original screenshot index</title><style>body{font:16px sans-serif;max-width:1200px;margin:30px auto}img{max-width:100%;height:auto}details{margin:12px 0}</style><h1>S4 native screenshots — PM visual review pending</h1><p>Original Godot SubViewport PNG, not synthetic UI or physical DPI evidence. Expand each image or open original. No visual pass claimed.</p>']
for slot in slots:
    index.append('<h2>'+html.escape(slot)+'</h2>')
    for row in raw['coverage']:
        if row['slot']!=slot:continue
        rel=str(Path(row['path']).relative_to(N));label=html.escape(row['page'])
        index.append(f'<details><summary>{label}</summary><a href="{rel}">Original {row["size"]}</a><p>{row["sha256"]}</p><img loading="lazy" src="{rel}"></details>')
index.append('<h2>Additional matrix / S2 / S3 originals</h2>')
index.extend(f'<p><a href="{r["file"]}">{r["file"]}</a></p>' for r in screens)
(N/'visual-index.html').write_text('\n'.join(index))
tools=N/'tools';tools.mkdir()
for name in ['ui_s4_closeout.py','ui_s4_negative.py','ui_remainder_run.py','ui_remainder_guard.py','ui_error_gate.py','ui_remainder_import.py']:
    shutil.copyfile(P/'docs/formal-art'/name,tools/name)
neg=load(N/'negative-results.json');guard=load(N/'guard-result.json')
final={'status':'review','scope':'S4 regression candidate; visual and explicit asset gaps remain for PM','attempt_gates':{name:attempt_ok(N/name) for name in attempts},'totals':totals,'sources':sources,'negative':neg,'guard':guard,'screenshots':len(screens),'supplemental_page_records':len(raw['coverage']),'slots':len(slots),'assets':46,'blocked_asset_entries':len(blocked),'visual':'UNVERIFIED: model cannot accept images; originals supplied to non-author PM','failed_attempts':['s4-01 5947/50: 48 incorrect map-canvas focus expectation, 2 no-device help scroll expectations; retained'],'baseline_timeout':'sibling run-20261026T200452Z-s4 preserved; complete baseline in this r2 root'}
final['pass']=all(final['attempt_gates'].values()) and guard['pass'] and len(neg)==9 and all(r['killed'] for r in neg)
dump(N/'final-integrity.json',final)
files=[f for f in N.rglob('*') if f.is_file() and not set(f.relative_to(N).parts)&{'.godot','home','scratch','__pycache__'} and f.name!='SHA256SUMS']
(N/'SHA256SUMS').write_text(''.join(sha(f)+'  '+str(f.relative_to(N))+'\n' for f in sorted(files)))
print(json.dumps({'pass':final['pass'],'totals':totals,'screenshots':len(screens),'page_records':len(raw['coverage']),'blocked_assets':[r['id'] for r in blocked],'members':len(files),'seal_sha':sha(N/'SHA256SUMS')},indent=2));assert final['pass']
