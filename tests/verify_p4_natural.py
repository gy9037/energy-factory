"""Three independent, real-time scripted fresh worlds, not three human players."""
import datetime,hashlib,json,pathlib,subprocess,time
r=pathlib.Path(__file__).resolve().parents[1]
e=r/'docs/verification/evidence/p4'/datetime.datetime.now(datetime.timezone.utc).strftime('natural-%Y%m%dT%H%M%SZ')
e.mkdir()
exe=r/'.tools/godot-macos/Godot.app/Contents/MacOS/Godot'
records=[];active=[]
try:
 for n,seconds in enumerate([7200,2705,2705],1):
  save=e/f'save-{n}';log=(e/f'run-{n}.log').open('w')
  args=[str(exe),'--path',str(r),'--script','tests/p4_natural_gui.gd','--',f'--verification-dir={save}',f'--verification-seconds={seconds}']
  p=subprocess.Popen(args,stdout=log,stderr=subprocess.STDOUT)
  active.append((n,seconds,save,log,p,time.monotonic(),args))
 while active:
  time.sleep(2)
  for item in active[:]:
   n,seconds,save,log,p,start,args=item
   text=(e/f'run-{n}.log').read_text()
   if 'ERROR:' in text or 'SCRIPT ERROR' in text:raise RuntimeError(f'run {n} error')
   if time.monotonic()-start>seconds+150:raise TimeoutError(f'run {n}')
   if p.poll() is None:continue
   log.close();assert p.returncode==0 and time.monotonic()-start>=seconds
   assert 'NATURAL_OBSERVATION_PASS' in text
   raw=(save/'save.json').read_bytes();env=json.loads(raw)
   assert hashlib.sha256(env['payload'].encode()).hexdigest()==env['checksum']
   data=json.loads(env['payload']);assert data['state']['game']['active_b']
   (e/f'run-{n}-envelope.json').write_bytes(raw)
   records.append({'run':n,'pid':p.pid,'seconds':time.monotonic()-start,'exit':p.returncode,'argv':args,'payload':data})
   active.remove(item)
 log=(e/'reopen.log').open('w');start=time.monotonic()
 p=subprocess.Popen([str(exe),'--path',str(r),'res://p4.tscn','--',f'--verification-dir={e/"save-1"}','--verification-seconds=60'],stdout=log,stderr=subprocess.STDOUT)
 p.wait(timeout=150);log.close();assert p.returncode==0
 records.append({'phase':'reopen','pid':p.pid,'seconds':time.monotonic()-start,'exit':p.returncode})
 (e/'reopen-envelope.json').write_bytes((e/'save-1/save.json').read_bytes())
 status='pass'
except Exception as ex:
 status=repr(ex);raise
finally:
 for _,_,_,log,p,_,_ in active:
  if p.poll() is None:p.kill();p.wait()
  log.close()
 (e/'result.json').write_text(json.dumps({'status':status,'runs':records,'engineSHA256':hashlib.sha256(exe.read_bytes()).hexdigest(),'sourceHead':subprocess.check_output(['git','rev-parse','HEAD'],cwd=r,text=True).strip(),'observations':'scripted familiar operator, three independent fresh saves; no injected funds or unlocks; not three people'},indent=2))
 print(e)
