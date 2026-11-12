import datetime,hashlib,json,pathlib,subprocess,time,shutil,os
r=pathlib.Path(__file__).resolve().parents[1]
e=r/'docs/verification/evidence/p4'/datetime.datetime.now(datetime.timezone.utc).strftime('export-%Y%m%dT%H%M%SZ');e.mkdir()
exe=r/'builds/macos/p4-fixed-5a64ad4/Energy Factory P4.app/Contents/MacOS/Energy Factory P4'
save=e/'save';save.mkdir()
source=r/'docs/verification/evidence/p4/natural-20261009T042223Z/run-1-envelope.json'
shutil.copyfile(source,save/'save.json')
record={'status':'running','recorderPID':os.getpid(),'binarySHA256':hashlib.sha256(exe.read_bytes()).hexdigest(),'seedSHA256':hashlib.sha256(source.read_bytes()).hexdigest(),'seed':'copy of completed natural run-1; continued economy, not a new natural run','runs':[]}
def persist(): (e/'result.json').write_text(json.dumps(record,indent=2))
try:
 for label,seconds in [('two-hour',7200),('reopen',60)]:
  start=time.monotonic();utc=datetime.datetime.now(datetime.timezone.utc).isoformat()
  args=[str(exe),'--',f'--verification-dir={save}',f'--verification-seconds={seconds}']
  with (e/(label+'.log')).open('w') as log:
   p=subprocess.Popen(args,stdout=log,stderr=subprocess.STDOUT)
   record['active']={'pid':p.pid,'argv':args,'startUTC':utc};persist()
   try:
    while p.poll() is None:
     time.sleep(2)
     assert time.monotonic()-start<seconds+180
     assert 'ERROR:' not in (e/(label+'.log')).read_text()
   finally:
    if p.poll() is None:p.kill();p.wait()
  assert p.returncode==0 and time.monotonic()-start>=seconds
  raw=(save/'save.json').read_bytes();env=json.loads(raw);assert hashlib.sha256(env['payload'].encode()).hexdigest()==env['checksum']
  payload=json.loads(env['payload']);assert not payload['state']['game']['bankrupt']
  (e/(label+'-envelope.json')).write_bytes(raw)
  record['runs'].append({'label':label,'pid':p.pid,'exit':p.returncode,'wall':time.monotonic()-start,'payload':payload});persist()
  if (save/'viewport.png').exists():shutil.copyfile(save/'viewport.png',e/(label+'.png'))
  record['runs'][-1]['screenshotExists']=(e/(label+'.png')).exists();persist()
 record['status']='pass'
except Exception as ex:record['status']='failed';record['error']=repr(ex);raise
finally:persist();print(e)
