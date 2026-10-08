import datetime,hashlib,json,pathlib,subprocess,tempfile,time
r=pathlib.Path(__file__).resolve().parents[1]
e=r/'docs/verification/evidence/p2'/('mac-'+datetime.datetime.now(datetime.timezone.utc).strftime('%Y%m%dT%H%M%SZ'));e.mkdir(parents=True)
exe=r/'builds/macos/p2/Energy Factory P2.app/Contents/MacOS/Energy Factory P2'
save=pathlib.Path(tempfile.mkdtemp(prefix='p2-gui-'))
report={'started':datetime.datetime.now(datetime.timezone.utc).isoformat(),'fixture':'synthetic5000coins/100RP; both fields active; auto unlocked and enabled; two normal generators; no direct state change after startup','binarySHA256':hashlib.sha256(exe.read_bytes()).hexdigest(),'runs':[]}
try:
 for label,seconds in [('one-hour',3600),('reopen',60)]:
  args=[str(exe),'--',f'--verification-dir={save}',f'--verification-seconds={seconds}']
  if label=='one-hour':args.append('--verification-fixture')
  start=time.monotonic()
  with (e/(label+'.log')).open('w') as log:
   p=subprocess.Popen(args,stdout=log,stderr=subprocess.STDOUT)
   try:
    deadline=time.monotonic()+seconds+90
    while p.poll() is None:
     time.sleep(1)
     if 'ERROR:' in (e/(label+'.log')).read_text():raise RuntimeError('Engine error during run; stop promptly and preserve log')
     if time.monotonic()>deadline:raise TimeoutError('Run deadline exceeded')
   finally:
    if p.poll() is None:p.kill();p.wait()
  raw=(save/'save.json').read_bytes();(e/(label+'-envelope.json')).write_bytes(raw)
  envelope=json.loads(raw);assert hashlib.sha256(envelope['payload'].encode()).hexdigest()==envelope['checksum']
  payload=json.loads(envelope['payload'])
  report['runs'].append({'label':label,'pid':p.pid,'wallSeconds':time.monotonic()-start,'exit':p.returncode,'payload':payload})
  assert p.returncode==0 and report['runs'][-1]['wallSeconds']>=seconds
  assert payload['state']['core']['ticks']==(3600 if label=='one-hour' else 3660)
  assert not payload['state']['bankrupt'] and payload['state']['aid']==0
  assert 'ERROR:' not in (e/(label+'.log')).read_text()
  viewport=save/'p2-viewport.png'
  assert viewport.exists(), 'Viewport screenshot missing; run not fully verified'
  (e/(label+'.png')).write_bytes(viewport.read_bytes())
 report['result']='pass'
except Exception as ex:report['result']='failed';report['error']=str(ex);raise
finally:
 report['finished']=datetime.datetime.now(datetime.timezone.utc).isoformat();(e/'result.json').write_text(json.dumps(report,indent=2))
print(json.dumps({'path':str(e),'result':report['result']}))
