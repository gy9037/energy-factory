"""Fresh mutation copies, never touch product or any recorded runtime."""
import argparse,json,shutil,subprocess,os,hashlib,time
from pathlib import Path
P=Path(__file__).resolve().parents[2]
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def main():
 ap=argparse.ArgumentParser();ap.add_argument('--run-root',type=Path,required=True);a=ap.parse_args();root=a.run_root.resolve();dest=root/'negative';assert not dest.exists();dest.mkdir()
 source=root/'suite-final-03/runtime';engine=P/'.tools/godot-macos/Godot.app/Contents/MacOS/Godot'
 results=[]
 for kind in ['missing','sha','slice','focus','B1','B2']:
  d=dest/kind;d.mkdir();runtime=d/'runtime';shutil.copytree(source,runtime)
  changed=[]
  if kind in ['missing','sha']:
   assets=d/'assets';shutil.copytree(P/'assets/formal/ui-remainder-v1',assets)
   f=assets/'efui-button-normal.svg'
   if kind=='missing':f.rename(assets/'missing.svg')
   else:f.write_bytes(f.read_bytes()+b' ')
   argv=['/usr/bin/python3','-B',str(P/'docs/formal-art/ui_remainder_import.py'),'--check','--dest',str(assets)]
  else:
   if kind=='slice':
    f=runtime/'src/formal/ui/ui_art.gd';t=f.read_text();t=t.replace('Vector4(32, 12, 12, 12)','Vector4(12, 12, 12, 12)');f.write_text(t);changed.append(str(f.relative_to(runtime)))
   if kind=='focus':
    f=runtime/'src/formal/ui/build_menu.gd';t=f.read_text().replace('b.focus_mode = Control.FOCUS_NONE','b.focus_mode = Control.FOCUS_ALL');f.write_text(t);changed.append(str(f.relative_to(runtime)))
   if kind=='B1':
    f=runtime/'src/formal/ui/build_menu.gd';t=f.read_text().replace('ceili((tw + icon + sep + button_lr + panel_lr + scroll_lr + scrollbar) / 2.0) * 2','ceili(tw + icon + sep)');f.write_text(t);changed.append(str(f.relative_to(runtime)))
   if kind=='B2':
    f=runtime/'src/formal/formal_main.gd';t=f.read_text().replace('if tutorial_panel != null: tutorial_panel.apply_compact_skin(s)','if tutorial_panel != null: pass # negative: restore shared margins');f.write_text(t);changed.append(str(f.relative_to(runtime)))
   script='ft10_ui_assets_probe.gd' if kind=='slice' else ('ft10_art_runner.gd' if kind in ['focus','B1'] else 'ft10_12slot_runner.gd')
   argv=[str(engine),'--path',str(runtime),'--script','tests/formal/'+script,'++','--scratch='+str(d/'scratch'),'--out='+str(d/'result.json')]
   if kind=='slice':(d/'screens').mkdir();argv+=['--screens='+str(d/'screens')]
   else:argv.insert(1,'--headless')
  home=d/'home';home.mkdir();env=os.environ.copy();env.update(HOME=str(home),XDG_CONFIG_HOME=str(home/'.config'),XDG_DATA_HOME=str(home/'.local/share'),XDG_CACHE_HOME=str(home/'.cache'))
  info={'argv':argv,'timeout':120,'engine_sha':sha(engine),'changed':changed,'source_manifest':sha(root/'suite-final-03/source-manifest.json'),'test_sha':sha(runtime/('tests/formal/'+script)) if kind not in ['missing','sha'] else sha(P/'docs/formal-art/ui_remainder_import.py')}
  (d/'argv.json').write_text(json.dumps(info,indent=2))
  started=time.monotonic()
  try:p=subprocess.run(argv,cwd=runtime,env=env,capture_output=True,timeout=120);rc=p.returncode;so=p.stdout;se=p.stderr;timeout=False
  except subprocess.TimeoutExpired as ex:rc=-9;so=ex.stdout or b'';se=ex.stderr or b'';timeout=True
  (d/'stdout.txt').write_bytes(so);(d/'stderr.txt').write_bytes(se)
  result=json.loads((d/'result.json').read_text()) if (d/'result.json').exists() else {}
  killed=rc!=0 and not timeout and b'SCRIPT ERROR' not in so+se and (kind in ['missing','sha'] or result.get('failures',0)>0)
  rec={'case':kind,'exit':rc,'timeout':timeout,'failures':result.get('failures'),'killed':killed,'elapsed':time.monotonic()-started}
  (d/'exit.json').write_text(json.dumps(rec,indent=2));results.append(rec);print(rec,flush=True)
 (dest/'results.json').write_text(json.dumps(results,indent=2));assert all(r['killed'] for r in results)
if __name__=='__main__':main()
