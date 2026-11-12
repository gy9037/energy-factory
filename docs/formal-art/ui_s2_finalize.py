"""S2 evidence audit, save-success mutation and sealing; never writes earlier roots."""
import argparse,hashlib,json,os,shutil,subprocess
from pathlib import Path
from ui_error_gate import classify, attempt_ok
from PIL import Image,ImageStat
P=Path(__file__).resolve().parents[2]
N=None
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def dump(path,obj):path.write_text(json.dumps(obj,ensure_ascii=False,indent=2)+'\n')
ap=argparse.ArgumentParser();ap.add_argument('--negative',action='store_true');ap.add_argument('--negative-header',action='store_true');ap.add_argument('--run-root',type=Path,required=True);ap.add_argument('--s2-attempt',default='s2-final');ap.add_argument('--suite-attempt',default='suite-02');ap.add_argument('--extra-attempt',action='append',default=[]);a=ap.parse_args()
N=a.run_root.resolve()
assert N.parent==P/'docs/verification/evidence/ui-remainder' and N.name!='run-20261026T142335Z-s2'
assert not (N/'SHA256SUMS').exists()
if a.negative or a.negative_header:
 d=N/('negative-header' if a.negative_header else 'negative-save');assert not d.exists();d.mkdir();runtime=d/'runtime';shutil.copytree(N/a.s2_attempt/'runtime',runtime)
 if a.negative_header:
  f=runtime/'src/formal/ui/ui_art.gd';before=f.read_text();needle='if owned != null and current == owned:';assert before.count(needle)==1
  text=before.replace(needle,'if false: # negative control: omit withdrawal of owned override')
 else:
  f=runtime/'src/formal/formal_main.gd';before=f.read_text();needle='"halted": save_symbol = "error"';assert before.count(needle)==1;text=before.replace(needle,'"halted": save_symbol = "save"')
 f.write_text(text)
 engine=P/'.tools/godot-macos/Godot.app/Contents/MacOS/Godot';home=d/'home';home.mkdir();env=os.environ.copy();env.update(HOME=str(home),XDG_CONFIG_HOME=str(home/'.config'),XDG_DATA_HOME=str(home/'.local/share'),XDG_CACHE_HOME=str(home/'.cache'))
 argv=[str(engine),'--headless','--path',str(runtime),'--script','tests/formal/ft10_ui_s2_runner.gd','++','--scratch='+str(d/'scratch'),'--out='+str(d/'result.json')]
 dump(d/'argv.json',{'argv':argv,'cwd':str(runtime),'home':str(home),'engine_sha':sha(engine),'test_sha':sha(runtime/'tests/formal/ft10_ui_s2_runner.gd'),'source_manifest_sha':sha(N/a.s2_attempt/'source-manifest.json'),'mutation':'omit header withdrawal' if a.negative_header else 'halted shows success instead of error','mutated_file':str(f.relative_to(runtime)),'before_sha':hashlib.sha256(before.encode()).hexdigest(),'after_sha':sha(f),'timeout':120})
 r=subprocess.run(argv,cwd=runtime,env=env,capture_output=True,timeout=120);(d/'stdout.txt').write_bytes(r.stdout);(d/'stderr.txt').write_bytes(r.stderr)
 errors=classify(r.stdout,r.stderr,'negative');dump(d/'errors.json',errors)
 result=json.loads((d/'result.json').read_text());killed=r.returncode!=0 and result['failures']>0 and b'SCRIPT ERROR' not in r.stdout+r.stderr and errors['pass']
 target_failures=[x['name'] for x in result['results'] if not x['ok'] and ('deferred removes owned normal override' in x['name'] or 'original override restored' in x['name'])]
 if a.negative_header:killed=killed and bool(target_failures)
 dump(d/'exit.json',{'exit':r.returncode,'failures':result['failures'],'killed':killed,'target_failures':target_failures,'result_sha':sha(d/'result.json')});assert killed;print('mutation killed',result['failures'])
else:
 screens=[]
 for attempt in [a.suite_attempt,a.s2_attempt]:
  for f in sorted((N/attempt).glob('jobs/*/screens/*.png')):
   im=Image.open(f).convert('RGB');colors=im.getcolors(im.width*im.height);std=max(ImageStat.Stat(im).stddev)
   screens.append({'file':str(f.relative_to(N)),'sha':sha(f),'size':im.size,'unique':len(colors),'std':std,'nonblank':len(colors)>32 and std>3,'visual':'pending non-author'})
 dump(N/'screenshots.json',screens)
 assert all(s['nonblank'] for s in screens)
 jobs=json.loads((N/a.suite_attempt/'final-integrity.json').read_text())['jobs'];s2=json.loads((N/a.s2_attempt/'jobs/s2/result.json').read_text())
 final={'status':'review','suite_checks':sum(j.get('checks') or 0 for j in jobs),'suite_failures':sum(j.get('failures') or 0 for j in jobs),'s2_checks':s2['checks'],'s2_failures':s2['failures'],'screenshots':len(screens),'negative':json.loads((N/'negative-save/exit.json').read_text()),'guard':json.loads((N/'guard-result.json').read_text()),'visual':'NOT RUN by executor','engine':'4.7.2.stable'}
 final['attempt_gates']={name:attempt_ok(N/name) for name in [a.suite_attempt,a.s2_attempt]+a.extra_attempt}
 final['error_gate_negative']=json.loads((N/'negative-error-gate/result.json').read_text())
 final['negative_header']=json.loads((N/'negative-header/exit.json').read_text())
 final['pass']=all(final['attempt_gates'].values()) and final['suite_failures']==0 and final['s2_failures']==0 and final['negative']['killed'] and final['negative_header']['killed'] and final['guard']['pass'] and final['error_gate_negative']['pass']
 dump(N/'final-integrity.json',final)
 files=[f for f in N.rglob('*') if f.is_file() and not set(f.relative_to(N).parts)&{'.godot','home','scratch','__pycache__'} and f.name!='SHA256SUMS']
 (N/'SHA256SUMS').write_text(''.join(sha(f)+'  '+str(f.relative_to(N))+'\n' for f in sorted(files)))
 print(json.dumps({'final':final,'sealed':len(files),'sha':sha(N/'SHA256SUMS')},ensure_ascii=False))
