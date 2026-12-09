"""P2-01 supplement: exact coverage, original hashes, unchanged product and final-before-seal."""
import argparse, hashlib, html, json, shutil, subprocess
from pathlib import Path
from PIL import Image, ImageStat
from ui_error_gate import attempt_ok
P = Path(__file__).resolve().parents[2]
V = P/'docs/verification/evidence/ui-remainder/run-20261026T200452Z-s4-r2'
ap = argparse.ArgumentParser()
ap.add_argument('--run-root', type=Path, required=True)
ap.add_argument('--verify', action='store_true')
ap.add_argument('--stage', action='store_true')
a = ap.parse_args(); N = a.run_root.resolve()
assert N.parent == V.parent and N != V
def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()
def load(p): return json.loads(p.read_text())
def dump(p, data):
    with p.open('x') as f: json.dump(data, f, ensure_ascii=False, indent=2)
def members():
    return sorted(f for f in N.rglob('*') if f.is_file() and not set(f.relative_to(N).parts)&{'.godot','home','scratch','__pycache__'} and f.name!='SHA256SUMS')
if a.verify or a.stage:
    rows = dict((r.split('  ',1)[1],r.split('  ',1)[0]) for r in (N/'SHA256SUMS').read_text().splitlines())
    assert set(rows)=={str(f.relative_to(N)) for f in members()}
    assert all(sha(N/p)==h for p,h in rows.items())
    if a.stage:
        files=['tests/formal/ft10_ui_notice_runner.gd','docs/formal-art/ui_remainder_run.py','docs/formal-art/ui_notice_closeout.py','docs/verification/FT10-UI-REMAINDER-integration.md','docs/handoff/handoff-ui-remainder-integration-20261026.md']
        files += [str((N/p).relative_to(P)) for p in rows]+[str((N/'SHA256SUMS').relative_to(P))]
        assert not subprocess.check_output(['git','diff','--cached','--name-only'],cwd=P).strip()
        subprocess.run(['git','add','-f','--pathspec-from-file=-','--pathspec-file-nul'],cwd=P,input=('\0'.join(files)+'\0').encode(),check=True)
    print(json.dumps({'members':len(rows),'seal_sha256':sha(N/'SHA256SUMS'),'verified':True,'staged':a.stage}));raise SystemExit()
assert not (N/'SHA256SUMS').exists()
attempts=['notice-03','related-settings-modal','related-save']
sources={}; totals={}
old=load(V/'s4-final/source-manifest.json')
product={p:h for p,h in old.items() if not p.startswith('tests/')}
for name in attempts:
    manifest=load(N/name/'source-manifest.json')
    assert all(sha(P/p)==h and sha(N/name/'runtime'/p)==h for p,h in manifest.items())
    assert all(manifest[p]==h for p,h in product.items())
    sources[name]={'members':len(manifest),'sha256':sha(N/name/'source-manifest.json'),'runtime_and_worktree_match':True,'product_matches_V':True}
    jobs=load(N/name/'final-integrity.json')['jobs']
    totals[name]={'checks':sum(j['checks'] or 0 for j in jobs),'failures':sum(j['failures'] or 0 for j in jobs),'test_errors':sum(j['errors']['total'] for j in jobs if j['name']!='import')}
assert subprocess.check_output(['git','diff','afb8496d','--','src','assets','content','scenes','project.godot'],cwd=P)==b''
dump(N/'source-audit.json',{'attempts':sources,'product_reference':str(V/'s4-final/source-manifest.json'),'product_members':len(product),'product_sha256_unchanged':True})
raw=load(N/'notice-03/jobs/notice/notice-consumers.json')
expected={(f'{w}-{p}-{t}',s) for w in ['1280x720','1920x1080'] for p in [100,125,150] for t in ['day','night'] for s in ['tutorial-entry','selection-warning','readonly-lock','blocked-lock']}
actual=[(r['slot'],r['scene']) for r in raw['consumers']]
assert len(actual)==48 and len(set(actual))==48 and set(actual)==expected
imports=load(P/'docs/formal-art/ui-remainder-import-record.json')
assets={r['id']:r for r in imports['assets']}
index=['<!doctype html><meta charset="utf-8"><title>S4 P2-01 originals</title><h1>S4 P2-01: originals, PM visual review pending</h1>']
for r in raw['consumers']:
    asset=assets['efui-'+r['texture_key'].split('@')[0]]
    source=Path(imports['source_root'])/asset['source']
    assert sha(source)==r['product_sha256']==asset['source_sha256']
    r['source_path']=str(source);r['source_sha256']=sha(source)
    r['source_size']=asset['source_size'];r['source_slice_ltrb']=asset['nine_slice_ltrb']
    assert r['visible_in_tree'] and r['inside'] and r['texture_match'] and r['style_type']=='StyleBoxTexture'
    assert r['texture_margin_ltrb']==[12*r['scale']]*4 and r['content_margin_ltrb']==[0]*4
    assert r['focus_mode']==0 and r['text_mouse_filter']==2
    assert all(c['encloses'] for c in r['clipping_ancestors'])
    shot=r['screenshot'];f=Path(shot['path'])
    assert shot['synced'] and shot['frame_post_draw_arrived'] and sha(f)==shot['sha256']
    assert shot['ui_percent']==round(r['scale']*100) and r['theme']==r['slot'].split('-')[-1]
    rel=str(f.relative_to(N));r['png_relative']=rel
    index.append(f'<h2>{html.escape(r["slot"]+" / "+r["scene"])}</h2><p>{html.escape(r["node"])}<br>{html.escape(r["text"])}</p><a href="{rel}">Original PNG</a><p>{shot["sha256"]}</p><img loading="lazy" style="max-width:100%" src="{rel}">')
assert len(raw['isolation'])==48 and all(r['before']==r['after'] for r in raw['isolation'])
dump(N/'asset-consumers.json',raw)
(N/'visual-index.html').write_text('\n'.join(index))
screens=[]
for name in attempts:
    for f in sorted((N/name).glob('jobs/*/screens/*.png')):
        im=Image.open(f).convert('RGB');std=max(ImageStat.Stat(im).stddev)
        assert std>3 and len(im.getcolors(im.width*im.height))>32
        screens.append({'file':str(f.relative_to(N)),'sha256':sha(f),'size':im.size,'nonblank':True,'visual':'unverified: executor image input unsupported'})
dump(N/'screenshots.json',screens)
reference={'new_run':False,'suite':str(V/'suite-final'),'suite_final_sha256':sha(V/'suite-final/final-integrity.json'),'suite_checks':28485,'suite_failures':0,'negative':str(V/'negative-results.json'),'negative_sha256':sha(V/'negative-results.json'),'V_seal_sha256':sha(V/'SHA256SUMS'),'note':'Referenced existing full suite and nine negatives; not rerun here. Product bytes unchanged.'}
dump(N/'referenced-baseline.json',reference)
tools=N/'tools';tools.mkdir()
for name in ['ui_notice_closeout.py','ui_remainder_run.py','ui_remainder_guard.py','ui_error_gate.py']:
    shutil.copyfile(P/'docs/formal-art'/name,tools/name)
guard=load(N/'guard-result.json')
final={'status':'review','scope':'S4 P2-01 direct notice consumer supplement only','attempt_gates':{n:attempt_ok(N/n) for n in attempts},'totals':totals,'sources':sources,'guard':guard,'coverage':{'slots':12,'scenes':4,'unique_records':48,'isolation_records':48},'screenshots':len(screens),'reference':reference,'visual':'UNVERIFIED; non-author PM required','retained_failures':['notice-01: 2271/102 plus 24 errors from test serialization of empty world; wrong no-world settings expectations; U3 does not emit heat warning','notice-02: 2163/36; U3 wrong fixture; changed test to G1; no product change'],'limits':['SubViewport not physical DPI','No S5/Windows/performance/font/chevron work','No self acceptance'],'model':'concertcalendar/gpt-6-astra','session':'new execution session; ID unavailable'}
final['pass']=all(final['attempt_gates'].values()) and guard['pass']
dump(N/'final-integrity.json',final)
files=members()
with (N/'SHA256SUMS').open('x') as f:f.write(''.join(sha(p)+'  '+str(p.relative_to(N))+'\n' for p in files))
print(json.dumps({'pass':final['pass'],'members':len(files),'screens':len(screens),'totals':totals,'seal_sha256':sha(N/'SHA256SUMS')},indent=2));assert final['pass']
