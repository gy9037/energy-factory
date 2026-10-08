import pathlib,json,hashlib
r=pathlib.Path(__file__).resolve().parents[1];e=r/'docs/verification/evidence/p1/mac-20261008T071239Z'
result=json.loads((e/'result.json').read_text());assert result['result']=='pass'
assert result['runs'][0]['wallSeconds']>=1800 and result['runs'][1]['wallSeconds']>=60
for run in result['runs']:
 raw=json.loads((e/(run['label']+'-envelope.json')).read_text());assert hashlib.sha256(raw['payload'].encode()).hexdigest()==raw['checksum']
 assert json.loads(raw['payload'])==run['payload'] and run['exit']==0
assert result['exeSHA256']==hashlib.sha256((r/'builds/macos/p1/Energy Factory P1.app/Contents/MacOS/Energy Factory P1').read_bytes()).hexdigest()
out={'runs':[{'label':x['label'],'wallSeconds':x['wallSeconds'],'exit':x['exit'],'ticks':x['payload']['state']['ticks'],'coins':x['payload']['state']['coins'],'research':x['payload']['state']['research'],'revision':x['payload']['revision']} for x in result['runs']], 'binaryMatch':True,'checksumPairs':True,'visualInspection':False,'windowsRun':False}
(e/'audit.json').write_text(json.dumps(out,indent=2));print(json.dumps(out))
