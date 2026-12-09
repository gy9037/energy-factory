from pathlib import Path
import json,hashlib,os,datetime
O=Path(__file__).resolve().parent;R=O.parents[3];D=R/'research/2026-10-30-ui-design-pack'
a=json.loads((D/'_authoring/data.json').read_text());tm=json.loads((D/'terrain-production-v3/manifest.json').read_text());gm=json.loads((D/'g1-lower-v1/manifest.json').read_text())
assets={};sources=[]
def asset(path):
 p=Path(path);key=str(p.relative_to(R)) if p.is_relative_to(R) else str(p);assets[key]={'path':str(p),'sha256':hashlib.sha256(p.read_bytes()).hexdigest()};return p.as_uri()
icons={k:asset(D/v) for k,v in a['icons'].items()}
menus={k:{t:asset(D/p) for t,p in v.items()} for k,v in a['menus'].items()}
sprites={k:{t:dict(vv,url=asset(D/vv['file'])) for t,vv in v.items()} for k,v in a['sprites'].items()}
for t in ['day','night']:
 v=next(v for v in gm['assets'] if v['id']=='buildings-r0-'+t);sprites['G1'][t]={'url':asset(D/'g1-lower-v1'/v['file']),'geom':[124,321,12,181.5],'base':[62,219]}
f=next(f for f in tm['fields'] if f['id']=='F01');terrain={}
for t in ['day','night']:
 z=f['themes'][t];terrain[t]=[asset(D/'terrain-production-v3'/z[k]) for k in ['base','permanentOuter','permanentInner']]+[asset(D/'terrain-production-v3'/p) for p in z['obstacles'].values()]
cols=a['demo']['devices']['cols'];devices=[dict(zip(cols,row)) for row in a['demo']['devices']['rows']]
# b10: design font = Source Han Sans CN 2.005R (user decision §9/§10), local copies in O/fonts, byte-identical to the FL font lock
FONTS=[O/'fonts/SourceHanSansCN-Regular.otf',O/'fonts/SourceHanSansCN-Medium.otf',O/'fonts/LICENSE.txt']
paths=[D/'r9-design-decisions.md',D/'r9-design-precheck-response.md',D/'r9-design-a3-response.md',D/'r9-design-addendum.md',D/'r9d5-decision-evidence.md',D/'_authoring/data.json',D/'_authoring/scene.css',D/'_authoring/revision.css',D/'_authoring/revision3.css',D/'g1-lower-v1/manifest.json',D/'terrain-production-v3/manifest.json',D/'r9g11-geometry-request.md',R/'research/2026-11-06-r9g11-independent-static-review.md',R/'product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/r9g11/geometry-request.json',D/'pages-r3/DEV-ALERT/mockup.png',D/'pages-r3-income/A-01/mockup-1280-100-night.png',D/'pages-r3-income/A-INCOME-PENDING/mockup.png',*FONTS]
for p in paths:sources.append({'path':str(p),'sha256':hashlib.sha256(p.read_bytes()).hexdigest()})

# b11 item 2: EXP-04 inputs from the read-only content contract (no economy/rule change; values copied, sha256 recorded)
CT=R/'product/energy-factory-art-p2-r2/content/formal-f1-content-1.0.1'
fj=json.loads((CT/'fields.json').read_text());tj=json.loads((CT/'technology.json').read_text())
F1=next(f for f in fj['fields'] if f['id']=='F01');E1=next(e for e in F1['expansions'] if e['id']=='F01-E1')
def walk(o):
 if isinstance(o,dict):
  if o.get('id')==E1['technology_requires'] and 'name' in o: return o
  for v in o.values():
   r=walk(v)
   if r: return r
 if isinstance(o,list):
  for v in o:
   r=walk(v)
   if r: return r
T1=walk(tj)
cells=[[x,y] for y,row in enumerate(F1['mask_rows']) for x,ch in enumerate(row) if ch==E1['zone']]
assert len(cells)==E1['new_buildable_cells'] and E1['cost_C']==E1['unit_C']*E1['new_buildable_cells']
for q in [CT/'fields.json',CT/'technology.json',D/'pending-design-r9d8/sources/R9d4.md',D/'pending-design-r9d8/sources/R9d2.md',D/'pages-r3/EXP-04/mockup.png',D/'pages-r3/EXP-04/mockup-1920-100-day.png']:sources.append({'path':str(q),'sha256':hashlib.sha256(q.read_bytes()).hexdigest()})
EXP04={'field':{'id':F1['id'],'name':F1['name'],'width':F1['width'],'height':F1['height'],'mask_rows':F1['mask_rows']},'expansion':E1,'zoneCells':cells,'tech':{'id':T1['id'],'name':T1['name']},
 'fixture':{'balance':400,'researched':[E1['technology_requires']],'state':'coins only (R9d4.md:177 EXP-04 资金不足且科技已满足)','note':'same fixture semantics as the product EXP-04 fixture (demo world + T1-01 researched + 400 coins); design values, not a product screenshot'},
 'shortfall':E1['cost_C']-400,'contentContract':'formal-f1-content-1.0.1'}
inputs={'version':'R9d8-b12-20261110-v1','status':'review-candidate; geometry proposal; not approved','derivedFrom':'R9d8-b11-20261109-v1 (batch-11-claude-revision, unchanged; itself derived from b10/b09/b08/b07/b06)','icons':icons,'menus':menus,'sprites':sprites,'terrain':terrain,'buildings':a['catalog']['buildings']['buildings'],'devices':devices,'font':{'family':'SHSCN (CSS @font-face alias, scene.css)','typeface':'Source Han Sans CN / 思源黑体 CN 2.005R','faces':[{'cssWeight':400,'roles':'body and every 400 role','postscript':'SourceHanSansCN-Regular','usWeightClass':400,'file':str(FONTS[0]),'sha256':hashlib.sha256(FONTS[0].read_bytes()).hexdigest()},{'cssWeight':600,'roles':'every 600 role (decision §10.2: Medium carries 600)','postscript':'SourceHanSansCN-Medium','usWeightClass':500,'file':str(FONTS[1]),'sha256':hashlib.sha256(FONTS[1].read_bytes()).hexdigest()}],'license':{'file':str(FONTS[2]),'sha256':hashlib.sha256(FONTS[2].read_bytes()).hexdigest(),'name':'SIL OFL 1.1'},'fontLock':'research/2026-11-09-font-lock-source-han-sans/fonts-manifest.json','fontSynthesis':'none','pingFangUsed':False},'clock':'06:00','balance':980,'pending':next(p for p in a['pages'] if p['id']=='A-INCOME-PENDING')['incomeExample'],'assets':assets,'sources':sources,'userApprovedTerrain':False,'userApprovedG1':False,'mapCell':[72,54],'mapSourceScale':.72,'exp04':EXP04,'producer':'HTML/CSS/real existing SVG and PNG layers, offscreen Chromium; no product screenshot raster used'}
(O/'inputs.json').write_text(json.dumps(inputs,ensure_ascii=False,indent=2)+'\n')
HEAD='<!doctype html><html lang="zh-CN"><meta charset="utf-8"><title>R9d8 静态设计候选 b12</title><link rel="stylesheet" href="scene.css"><main id="canvas"></main><script>window.INPUT='
(O/'scene.html').write_text(HEAD+json.dumps(inputs,ensure_ascii=False,indent=2)+'\n;</script><script src="scene.js"></script></html>')
print('Prepared',len(assets),'referenced original assets;',len(sources),'fixed inputs')
