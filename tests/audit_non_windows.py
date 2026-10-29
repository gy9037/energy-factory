import hashlib,json,pathlib
r=pathlib.Path(__file__).resolve().parents[1];out={}
for label,rel in [('p3-real24','p3/mac-20261009T025953Z'),('p4-export','p4/export-20261010T025401Z')]:
 e=r/'docs/verification/evidence'/rel;record=json.loads((e/'result.json').read_text())
 assert record['status'] in ['real-revisit-pass','pass']
 audited=[]
 for run in record['runs']:
  name=run['label'];raw=json.loads((e/(name+'-envelope.json')).read_text())
  assert hashlib.sha256(raw['payload'].encode()).hexdigest()==raw['checksum']
  assert json.loads(raw['payload'])==run['payload'] and run['exit']==0
  audited.append({'phase':name,'pid':run['pid'],'wall':run.get('wall',run.get('wallSeconds')),'ticks':run['payload']['state']['game']['core']['ticks']})
 out[label]={'runs':audited,'closedWallSeconds':record.get('closedWallSeconds'),'binarySHA256':record['binarySHA256']}
assert out['p3-real24']['closedWallSeconds']>=86400
assert out['p4-export']['runs'][0]['wall']>=7200
(r/'docs/verification/evidence/p4/non-windows-raw-audit.json').write_text(json.dumps(out,indent=2));print(json.dumps(out))
