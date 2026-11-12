"""S4 isolated mutations, target assertion required; source runtimes remain immutable."""
import argparse, hashlib, json, os, shutil, subprocess, sys
from pathlib import Path
from ui_error_gate import classify
P=Path(__file__).resolve().parents[2]
ap=argparse.ArgumentParser();ap.add_argument('--run-root',required=True,type=Path);a=ap.parse_args()
N=a.run_root.resolve()
assert N.parent==P/'docs/verification/evidence/ui-remainder' and not (N/'SHA256SUMS').exists()
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def dump(p,x):
    with p.open('x') as f:json.dump(x,f,ensure_ascii=False,indent=2)
engine=P/'.tools/godot-macos/Godot.app/Contents/MacOS/Godot'
cases=[
 ('slice','src/formal/ui/ui_art.gd','Vector4(32, 12, 12, 12)','Vector4(12, 12, 12, 12)','ft10_ui_s2_runner.gd','mounted header slice'),
 ('focus','src/formal/ui/ui_art.gd','icon.focus_mode = Control.FOCUS_NONE','icon.focus_mode = Control.FOCUS_ALL','ft10_ui_s3_runner.gd','noninteractive'),
 ('save','src/formal/formal_main.gd','"halted": save_symbol = "error"','"halted": save_symbol = "save"','ft10_ui_s2_runner.gd','halted'),
 ('header','src/formal/ui/ui_art.gd','if owned != null and current == owned:','if false: # mutation','ft10_ui_s2_runner.gd','deferred removes owned normal override'),
 ('pending','src/formal/ui/tutorial_panel.gd','return "step-pending"','return "icon-check"','ft10_ui_s3_runner.gd','transition pending exact texture'),
 ('unread','src/formal/ui/help_panel.gd','("check" if topic in view["seen_help"] else "help")','("check" if topic in view["seen_help"] else "check")','ft10_ui_s3_runner.gd','read false exact texture'),
 ('mixed','src/formal/formal_main.gd','icon.visible = not completion_shown[pair[2]].is_empty()','icon.visible = not completion_shown[pair[2]].is_empty() and pair[1] != "tutorial"','ft10_ui_s3_runner.gd','toast type visible tutorial'),
]
results=[]
for name,file,needle,replacement,script,target in cases:
    d=N/('negative-'+name);d.mkdir();runtime=d/'runtime'
    shutil.copytree(N/'suite-final/runtime',runtime)
    f=runtime/file;before=f.read_text();assert before.count(needle)==1,(name,before.count(needle))
    f.write_text(before.replace(needle,replacement))
    home=d/'home';home.mkdir();env=os.environ.copy()
    env.update(HOME=str(home),XDG_CONFIG_HOME=str(home/'.config'),XDG_DATA_HOME=str(home/'.local/share'),XDG_CACHE_HOME=str(home/'.cache'))
    argv=[str(engine),'--headless','--path',str(runtime),'--script','tests/formal/'+script,'++','--scratch='+str(d/'scratch'),'--out='+str(d/'result.json')]
    dump(d/'argv.json',{'argv':argv,'cwd':str(runtime),'home':str(home),'timeout':120,'engine_sha':sha(engine),'test_sha':sha(runtime/'tests/formal'/script),'source_manifest_sha':sha(N/'suite-final/source-manifest.json'),'file':file,'before_sha':hashlib.sha256(before.encode()).hexdigest(),'after_sha':sha(f),'target':target})
    r=subprocess.run(argv,cwd=runtime,env=env,capture_output=True,timeout=120)
    (d/'stdout.txt').write_bytes(r.stdout);(d/'stderr.txt').write_bytes(r.stderr)
    errors=classify(r.stdout,r.stderr,name);dump(d/'errors.json',errors)
    result=json.loads((d/'result.json').read_text())
    hits=[x['name'] for x in result['results'] if not x['ok'] and target in x['name']]
    rec={'case':name,'exit':r.returncode,'failures':result['failures'],'target_failures':hits,'errors':errors['total'],'killed':r.returncode==1 and bool(hits) and errors['pass']}
    dump(d/'exit.json',rec);results.append(rec);print(name,rec['killed'],rec['failures'],flush=True)
    assert rec['killed']
for name in ['missing','sha']:
    d=N/('negative-'+name);d.mkdir();assets=d/'assets'
    shutil.copytree(P/'assets/formal/ui-remainder-v1',assets)
    f=assets/'efui-button-normal.svg'
    if name=='missing':f.rename(assets/'missing.svg')
    else:f.write_bytes(f.read_bytes()+b' ')
    argv=[sys.executable,'-B',str(P/'docs/formal-art/ui_remainder_import.py'),'--check','--dest',str(assets)]
    dump(d/'argv.json',{'argv':argv,'tool_sha':sha(P/'docs/formal-art/ui_remainder_import.py'),'mutation':name})
    r=subprocess.run(argv,capture_output=True,timeout=60)
    (d/'stdout.txt').write_bytes(r.stdout);(d/'stderr.txt').write_bytes(r.stderr)
    rec={'case':name,'exit':r.returncode,'killed':r.returncode!=0 and b'efui-button-normal' in r.stdout+r.stderr}
    dump(d/'exit.json',rec);results.append(rec);print(name,rec['killed'],flush=True);assert rec['killed']
dump(N/'negative-results.json',results)
