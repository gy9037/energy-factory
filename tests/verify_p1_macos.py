"""Real-time exported P1 GUI soak with explicit synthetic fixture and reopen."""
import datetime, hashlib, json, pathlib, subprocess, tempfile, time
root=pathlib.Path(__file__).resolve().parents[1]
out=root/'docs/verification/evidence/p1'/('mac-'+datetime.datetime.now(datetime.timezone.utc).strftime('%Y%m%dT%H%M%SZ'))
out.mkdir()
exe=root/'builds/macos/p1/Energy Factory P1.app/Contents/MacOS/Energy Factory P1'
save=pathlib.Path(tempfile.mkdtemp(prefix='energy-p1-gui-'))
report={'started':datetime.datetime.now(datetime.timezone.utc).isoformat(),'mode':'GUI non-headless','fixture':'synthetic 5000 coins/100RP/unlocked g2,battery; public commands replace g1 each240s to exercise production without P2 repair','exeSHA256':hashlib.sha256(exe.read_bytes()).hexdigest(),'runs':[]}
def run(label,seconds,fixture):
 args=[str(exe),'--',f'--verification-dir={save}',f'--verification-seconds={seconds}']
 if fixture:args.append('--verification-fixture')
 start=time.monotonic();utc=datetime.datetime.now(datetime.timezone.utc).isoformat()
 with (out/(label+'.log')).open('w') as log:
  process=subprocess.Popen(args,stdout=log,stderr=subprocess.STDOUT)
  try:process.wait(timeout=seconds+90)
  finally:
   if process.poll() is None:process.kill();process.wait()
 elapsed=time.monotonic()-start
 raw=(save/'save.json').read_bytes();(out/(label+'-envelope.json')).write_bytes(raw)
 envelope=json.loads(raw);assert hashlib.sha256(envelope['payload'].encode()).hexdigest()==envelope['checksum']
 payload=json.loads(envelope['payload'])
 report['runs'].append({'label':label,'pid':process.pid,'utcStart':utc,'wallSeconds':elapsed,'exit':process.returncode,'payload':payload})
 assert process.returncode==0 and elapsed>=seconds
 assert 'ERROR:' not in (out/(label+'.log')).read_text()
 return payload
try:
 a=run('thirty-minute',1800,True)
 assert a['state']['ticks']==1800 and len(a['state']['fields'])==2
 assert all(f['flow']['produced']==10000 for f in a['state']['fields'])
 (out/'viewport.png').write_bytes((save/'p1-viewport.png').read_bytes())
 b=run('reopen-sixty',60,False)
 assert b['state']['ticks']==1860 and b['revision']>a['revision'] and b['utc_anchor']>=a['utc_anchor']
 assert b['state']['coins']>a['state']['coins']
 report['result']='pass'
except Exception as exc:
 report['result']='failed';report['error']=str(exc);raise
finally:
 report['finished']=datetime.datetime.now(datetime.timezone.utc).isoformat()
 (out/'result.json').write_text(json.dumps(report,indent=2))
print(json.dumps({'out':str(out),'result':report['result']}))
