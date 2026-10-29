import datetime,hashlib,json,pathlib,shutil,subprocess,time
r=pathlib.Path(__file__).resolve().parents[1];old=r/'docs/verification/evidence/p3/mac-20261009T025953Z'
previous=json.loads((old/'result.json').read_text());now=datetime.datetime.now(datetime.timezone.utc)
gap=(now-datetime.datetime.fromisoformat(previous['closedUTC'])).total_seconds();assert gap>=86400
e=r/'docs/verification/evidence/p3'/now.strftime('real24-supplement-%Y%m%dT%H%M%SZ');e.mkdir();save=e/'save';save.mkdir()
raw=(old/'initial-envelope.json').read_bytes();(save/'save.json').write_bytes(raw)
exe=r/'builds/macos/p3-fixed-633812f/Energy Factory P3.app/Contents/MacOS/Energy Factory P3'
assert hashlib.sha256(exe.read_bytes()).hexdigest()==previous['binarySHA256']
args=[str(exe),'--',f'--verification-dir={save}','--verification-seconds=60'];start=time.monotonic()
with (e/'reopen.log').open('w') as log:
 p=subprocess.Popen(args,stdout=log,stderr=subprocess.STDOUT);p.wait(timeout=180)
assert p.returncode==0
env=json.loads((save/'save.json').read_text());assert hashlib.sha256(env['payload'].encode()).hexdigest()==env['checksum']
payload=json.loads(env['payload']);assert payload['report']['processed_seconds']==28800 and payload['report']['capped']
shutil.copyfile(save/'save.json',e/'reopen-envelope.json')
if (save/'viewport.png').exists():shutil.copyfile(save/'viewport.png',e/'reopen.png')
result={'status':'pass','originalDirectory':str(old),'originalClosedUTC':previous['closedUTC'],'startUTC':now.isoformat(),'realClosedUTCSeconds':gap,'originalBytesSHA256':hashlib.sha256(raw).hexdigest(),'binarySHA256':previous['binarySHA256'],'pid':p.pid,'argv':args,'exit':p.returncode,'wallSeconds':time.monotonic()-start,'payload':payload,'limits':'empty original world; UTC wall wait, no clock manipulation; original recorder remains untouched'}
(e/'result.json').write_text(json.dumps(result,indent=2));print(e)
