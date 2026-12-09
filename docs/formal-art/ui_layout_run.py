#!/usr/bin/env python3
"""Fresh isolated source/runtime for each invocation; no old evidence reuse or product engine import."""
import argparse, hashlib, json, os, shutil, subprocess, time
from pathlib import Path
from ui_error_gate import classify, job_ok
P=Path(__file__).resolve().parents[2]
BASE=None
ENGINE=P/'.tools/godot-macos/Godot.app/Contents/MacOS/Godot'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def dump(p,x):p.parent.mkdir(parents=True,exist_ok=True);p.write_text(json.dumps(x,ensure_ascii=False,indent=2)+'\n')
def main():
    global BASE
    ap=argparse.ArgumentParser();ap.add_argument('name');ap.add_argument('--suite',action='store_true');ap.add_argument('--header-regression',action='store_true');ap.add_argument('--info-regression',action='store_true');ap.add_argument('--s2',action='store_true');ap.add_argument('--s3',action='store_true');ap.add_argument('--targeted',action='store_true');ap.add_argument('--artshots',action='store_true');ap.add_argument('--run-root',type=Path,required=True);ap.add_argument('--split-r3-shots',action='store_true',help='Partition the unchanged R3 shot matrix by window/theme; each job retains its 600s limit');a=ap.parse_args()
    BASE=a.run_root.resolve()
    assert BASE.parent==P/'docs/verification/evidence/ui-layout'
    assert not (BASE/'SHA256SUMS').exists(),'sealed root immutable'
    run=BASE/a.name;assert not run.exists(),'never overwrite an attempt'
    run.mkdir(parents=True)
    runtime=run/'runtime';runtime.mkdir()
    source={}
    for folder in ['src','tests','content','assets','scenes']:
        root=P/folder
        if not root.exists():continue
        for p in root.rglob('*'):
            if p.is_file() and not p.is_symlink():
                rel=p.relative_to(P);dest=runtime/rel;dest.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(p,dest);source[str(rel)]=sha(p)
    shutil.copyfile(P/'project.godot',runtime/'project.godot');source['project.godot']=sha(P/'project.godot')
    dump(run/'source-manifest.json',source)
    home=run/'home';home.mkdir();env=os.environ.copy();env.update(HOME=str(home),XDG_CONFIG_HOME=str(home/'.config'),XDG_DATA_HOME=str(home/'.local/share'),XDG_CACHE_HOME=str(home/'.cache'))
    assert subprocess.run(['pgrep','-f','^'+str(ENGINE)],capture_output=True).returncode!=0,'engine active'
    # Source copy has no .godot cache or stale extension_list; import only this isolated runtime.
    jobs=[]
    def job(name,argv,timeout=600):
        d=run/'jobs'/name;d.mkdir(parents=True,exist_ok=True)
        script=argv[argv.index('--script')+1] if '--script' in argv else None
        dump(d/'argv.json',{'argv':argv,'cwd':str(runtime),'home':str(home),'timeout_seconds':timeout,'engine_sha256':sha(ENGINE),'test_sha256':sha(runtime/script) if script else None,'source_manifest_sha256':sha(run/'source-manifest.json')})
        t=time.monotonic()
        try:
            proc=subprocess.run(argv,cwd=runtime,env=env,capture_output=True,timeout=timeout);rc=proc.returncode;so=proc.stdout;se=proc.stderr;timed=False
        except subprocess.TimeoutExpired as e:rc=-9;so=e.stdout or b'';se=e.stderr or b'';timed=True
        (d/'stdout.txt').write_bytes(so);(d/'stderr.txt').write_bytes(se)
        result=json.loads((d/'result.json').read_text()) if (d/'result.json').exists() else {}
        rec={'name':name,'exit':rc,'timeout':timed,'elapsed_seconds':round(time.monotonic()-t,3),'checks':result.get('checks'),'failures':result.get('failures'),'script_errors':b'SCRIPT ERROR' in so+se,'result_sha':sha(d/'result.json') if result else None}
        errors=classify(so,se,name);dump(d/'errors.json',errors)
        rec['errors']=errors;rec['error_gate_sha256']=sha(Path(__file__).with_name('ui_error_gate.py'))
        dump(d/'exit.json',rec);jobs.append(rec);print(rec,flush=True)
        return job_ok(rec,errors)
    good=job('import',[str(ENGINE),'--headless','--editor','--path',str(runtime),'--import'],180)
    if good:
        scripts=[('probe','ft10_ui_assets_probe.gd',True)]
        if a.suite:
            scripts=[('spec','ft10_layout_spec_runner.gd',False),('a1','ft10_layout_a1_runner.gd',False),('art','ft10_art_runner.gd',False),('matrix','ft10_12slot_runner.gd',False),('ft03ui','ft03_ui_runner.gd',False),('ft07ui','ft07_ui_runner.gd',False),('help','ft10_h_runner.gd',False),('settings','ft10_s_runner.gd',False),('tutorial','ft10_t1b_runner.gd',False),('notify','ft06_k4f_runner.gd',False),('pages','ft08_pages_runner.gd',False),('details','ft08_details_runner.gd',False),('sale','ft08_sale_runner.gd',False),('firstrun','ft10_firstrun_runner.gd',False),('matrix-shot','ft10_12slot_runner.gd',True),('a1-shot','ft10_layout_a1_runner.gd',True),('firstrun-shot','ft10_firstrun_runner.gd',True),('r3s1','ui_r3_s1_runner.gd',False),('r3s1-shot','ui_r3_s1_runner.gd',True),('r3s4-shot','ui_r3_s1_runner.gd',True),('r3s5-zh','ui_r3_s1_runner.gd',True)]
        if a.targeted: scripts=[('art','ft10_art_runner.gd',False),('matrix','ft10_12slot_runner.gd',False),('matrix-shot','ft10_12slot_runner.gd',True)]
        if a.header_regression: scripts=[('settings','ft10_s_runner.gd',False),('tutorial','ft10_t1b_runner.gd',False),('help','ft10_h_runner.gd',False),('art','ft10_art_runner.gd',False),('matrix','ft10_12slot_runner.gd',False),('ft03ui','ft03_ui_runner.gd',False),('matrix-shot','ft10_12slot_runner.gd',True)]
        if a.artshots: scripts=[('artshot','ft10_art_runner.gd',True)]
        if a.name.startswith('r3s1-only-'): scripts=[('r3s1','ui_r3_s1_runner.gd',False),('r3s1-shot','ui_r3_s1_runner.gd',True)]
        if a.s2: scripts=[('s2','ft10_ui_s2_runner.gd',True)]
        if a.s3: scripts=[('s3','ft10_ui_s3_runner.gd',True)]
        if a.name.startswith('s4-'): scripts=[('s4','ft10_ui_s4_runner.gd',True)]
        if a.name.startswith('notice-'): scripts=[('notice','ft10_ui_notice_runner.gd',True)]
        if a.name.startswith('spec-'): scripts=[('spec','ft10_layout_spec_runner.gd',False)]
        if a.name.startswith('a2q-'): scripts=[('a1','ft10_layout_a1_runner.gd',False)]
        if a.name.startswith('panel-'): scripts=[('m1','m1_runner.gd',False),('b04','ft09_b04_runner.gd',False),('ft05v03','ft05_v03_runner.gd',False),('ft05','ft05_runner.gd',False),('m1fb','m1_feedback_runner.gd',False),('notice','ft10_ui_notice_runner.gd',True)]
        if a.info_regression:scripts=[('pages','ft08_pages_runner.gd',False),('details','ft08_details_runner.gd',False),('sale','ft08_sale_runner.gd',False)]
        if a.split_r3_shots:
            expanded=[]
            for name,script,window in scripts:
                if name in ['r3s1-shot','r3s4-shot']:
                    expanded.extend((name+'-'+win+'-'+theme,script,window) for win in ['1280','1920'] for theme in ['day','night'])
                else: expanded.append((name,script,window))
            scripts=expanded
        for name,script,window in scripts:
            jd=run/'jobs'/name;scratch=run/'scratch'/name;scratch.mkdir(parents=True)
            argv=[str(ENGINE),'--path',str(runtime),'--script','tests/formal/'+script,'++','--scratch='+str(scratch),'--out='+str(jd/'result.json')]
            if window:
                (jd/'screens').mkdir(parents=True)
                argv+=['--screens='+str(jd/'screens')]
                if name!='probe':argv+=['--job=shots']
                if name=='r3s4-shot' or name.startswith('r3s4-shot-'):argv+=['--pageset=s4']
                if name=='r3s5-zh':argv+=['--job=zh']
                if name.startswith(('r3s1-shot-','r3s4-shot-')):
                    _,_,win,theme=name.split('-');argv+=['--wins='+win,'--themes='+theme]
            else:argv.insert(1,'--headless')
            good=job(name,argv) and good
    unchanged=all(sha(runtime/rel)==h for rel,h in source.items())
    final={'pass':bool(good and unchanged),'source_unchanged':unchanged,'jobs':jobs,'head':subprocess.check_output(['git','rev-parse','HEAD'],cwd=P,text=True).strip(),'source_manifest_sha256':sha(run/'source-manifest.json'),'runtime':str(runtime),'no_settings_files':not any('settings' in p.name.lower() for p in home.rglob('*') if p.is_file()),'note':'New runtime .godot only; product cache not used; dirty product changes pinned by source manifest'}
    final['settings_name_matches']=[str(p.relative_to(home)) for p in home.rglob('*') if p.is_file() and 'settings' in p.name.lower()]
    final['settings_note']='editor_settings-4.7.tres is isolated Godot editor config; not product persistence. Product NOFILE tested by settings runner.'
    dump(run/'final-integrity.json',final);print('FINAL',final['pass'],flush=True)
    return 0 if final['pass'] else 1
if __name__=='__main__':raise SystemExit(main())
