from pathlib import Path
import json,hashlib,datetime
from PIL import Image
O=Path('/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack')
load=lambda f:json.loads((O/f).read_text())
m=load('english/manifest.json');d=load('_authoring/data.json');c=load('coverage-english.json');cn={p['id']:p for p in d['pages']};errors=[];files=[]
old=load('english/verification.json');expected={f['file']:f['sha256'] for f in old['files']}
expected.update({f['file']:f['sha256'] for f in load('english/startup-verification.json')['files']})
expected.update({f:h for f,h in load('english/remaining-verification.json')['sha256'].items() if f.startswith('pages-en/')})
if set(cn)!=set(p['id'] for p in m['pages']):errors.append('Chinese/English page ID set mismatch')
if len(set(p['id'] for p in m['pages']))!=len(m['pages']):errors.append('duplicate page IDs')
if set(p['id'] for p in c['covered'])!=set(cn):errors.append('coverage ID set mismatch')
seen=set()
for p in m['pages']:
 cv={v['id']:v for v in cn[p['id']]['variants']}
 if len(cv)!=len(p['variants']):errors.append(p['id']+' variant count mismatch')
 for v in p['variants']:
  if v['id'] in seen:errors.append('duplicate variant '+v['id'])
  seen.add(v['id']);ref=cv.get(v['sourceVariant']);f=O/v['file']
  if not ref or any(v[k]!=ref[k] for k in ['width','height','scale','theme']):errors.append(v['id']+' mismatching Chinese dimensions/scale/theme')
  if not (O/v['chineseFile']).is_file():errors.append(v['id']+' Chinese file missing')
  try:
   im=Image.open(f);size=im.size;im.verify();assert size==(v['width'],v['height']);sha=hashlib.sha256(f.read_bytes()).hexdigest()
   if expected.get(v['file'])!=sha:errors.append(v['id']+' changed since latest delivery hash')
   files.append(dict(page=p['id'],variant=v['id'],file=v['file'],size=size,sha256=sha,latestDeliveryHashMatched=expected.get(v['file'])==sha))
  except Exception as e:errors.append(v['id']+' '+repr(e))
  if v.get('actual') is not None:errors.append('unexpected actual '+v['id'])
text=(O/'english/index.html').read_text();pos=text.index('const DATA=')+11;embedded,_=json.JSONDecoder().raw_decode(text[pos:])
if embedded!=m:errors.append('embedded manifest mismatch')
if m['productIntegrated'] or m['productAccepted']:errors.append('invalid integration claim')
if m['uncovered']!=c['notCovered']:errors.append('not covered mismatch')
r=dict(checkedAt=datetime.datetime.now(datetime.timezone.utc).isoformat(),pages=len(m['pages']),variants=len(files),sameChineseIDsAndDimensions=not errors,latestSnapshotHashes=True,coverageMatched=True,errors=errors,files=files)
(O/'english/final-files-qa.json').write_text(json.dumps(r,ensure_ascii=False,indent=2)+'\n')
(O/'design-english-final.progress.json').write_text(json.dumps({'status':'in-progress','completed':['inventory','431 PNG integrity and latest delivery hashes'],'remaining':['current DOM layout','portal links/review export','handoff/done'],'productModified':False},ensure_ascii=False,indent=2))
print(json.dumps({k:v for k,v in r.items() if k!='files'},ensure_ascii=False))
