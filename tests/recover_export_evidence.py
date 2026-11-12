"""Supplement failed collector without overwriting its raw evidence."""
import datetime,hashlib,json,pathlib,shutil,subprocess,time
r=pathlib.Path(__file__).resolve().parents[1]
old=r/'docs/verification/evidence/p4/export-20261009T084639Z'
e=r/'docs/verification/evidence/p4'/datetime.datetime.now(datetime.timezone.utc).strftime('export-supplement-%Y%m%dT%H%M%SZ');e.mkdir()
exe=r/'builds/macos/p4-fixed-5a64ad4/Energy Factory P4.app/Contents/MacOS/Energy Factory P4'
original=json.loads((old/'result.json').read_text());assert hashlib.sha256(exe.read_bytes()).hexdigest()==original['binarySHA256']
raw=(old/'two-hour-envelope.json').read_bytes();env=json.loads(raw)
assert hashlib.sha256(env['payload'].encode()).hexdigest()==env['checksum']
payload=json.loads(env['payload']);assert payload['revision']==989
save=e/'save';save.mkdir();(save/'save.json').write_bytes(raw)
record={'original':str(old),'originalSHA256':hashlib.sha256(raw).hexdigest(),'originalCollectorFailed':True,'originalWallMeasurement':'Exact monotonic duration lost before append; startUTC and file mtime are corroboration only','binarySHA256':original['binarySHA256'],'originalEnvelopeMtimeUTC':datetime.datetime.fromtimestamp((old/'two-hour-envelope.json').stat().st_mtime,datetime.timezone.utc).isoformat()}
start=time.monotonic();args=[str(exe),'--',f'--verification-dir={save}','--verification-seconds=60']
with (e/'reopen.log').open('w') as log:
 p=subprocess.Popen(args,stdout=log,stderr=subprocess.STDOUT);p.wait(timeout=240)
record.update(pid=p.pid,exit=p.returncode,wallSeconds=time.monotonic()-start,argv=args)
assert p.returncode==0 and record['wallSeconds']>=60
shutil.copyfile(save/'save.json',e/'reopen-envelope.json')
if (save/'viewport.png').exists():shutil.copyfile(save/'viewport.png',e/'reopen.png')
record['screenshotExists']=(e/'reopen.png').exists()
(e/'result.json').write_text(json.dumps(record,indent=2));print(e)
