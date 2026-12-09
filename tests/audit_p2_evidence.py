import pathlib,json,hashlib
r=pathlib.Path(__file__).resolve().parents[1];e=r/'docs/verification/evidence/p2/mac-20261008T120231Z'
d=json.loads((e/'result.json').read_text());assert d['result']=='pass'
for run in d['runs']:
 raw=json.loads((e/(run['label']+'-envelope.json')).read_text());assert hashlib.sha256(raw['payload'].encode()).hexdigest()==raw['checksum'];assert json.loads(raw['payload'])==run['payload'];assert run['exit']==0
 assert run['wallSeconds'] >= (3600 if run['label']=='one-hour' else 60)
assert d['binarySHA256']==hashlib.sha256((r/'builds/macos/p2/Energy Factory P2.app/Contents/MacOS/Energy Factory P2').read_bytes()).hexdigest()
summary={'binaryMatches':True,'runs':[{'label':x['label'],'seconds':x['wallSeconds'],'exit':x['exit'],'ticks':x['payload']['state']['core']['ticks'],'coins':x['payload']['state']['core']['coins'],'revision':x['payload']['revision'],'anchor':x['payload']['utc_anchor']} for x in d['runs']],'windowsExecuted':False,'visualInspection':False}
(e/'audit.json').write_text(json.dumps(summary,indent=2));print(json.dumps(summary))
