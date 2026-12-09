import datetime,json,pathlib,subprocess,sys,os
r=pathlib.Path(__file__).resolve().parents[1]
e=r/'docs/verification/evidence/p4'/datetime.datetime.now(datetime.timezone.utc).strftime('natural-%Y%m%dT%H%M%SZ');e.mkdir(parents=True)
runs=[]
engine=r/'.tools/godot-macos/Godot.app/Contents/MacOS/Godot'
for n,seconds in [(1,7200),(2,2705),(3,2705)]:
 save=e/f'save-{n}';log=e/f'run-{n}.log';cmd=[str(engine),'--path',str(r),'--script','tests/p4_natural_gui.gd','--',f'--verification-dir={save}',f'--verification-seconds={seconds}']
 f=log.open('w');p=subprocess.Popen(cmd,stdout=f,stderr=subprocess.STDOUT);f.close();runs.append({'run':n,'pid':p.pid,'seconds':seconds,'startUTC':datetime.datetime.now(datetime.timezone.utc).isoformat(),'argv':cmd,'save':str(save),'log':str(log)})
record={'status':'running','sourceHead':subprocess.check_output(['git','rev-parse','HEAD'],cwd=r,text=True).strip(),'runs':runs,'operator':'scripted familiar operator; three independent natural saves, not three human players'}
(e/'launcher.json').write_text(json.dumps(record,indent=2));print(json.dumps({'directory':str(e),'runs':runs}))
