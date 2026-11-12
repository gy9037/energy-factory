#!/usr/bin/env python3
"""S0 byte baselines and final guards, including pre-existing untracked evidence."""
import argparse, hashlib, json, platform, subprocess
from pathlib import Path
P=Path(__file__).resolve().parents[2]
R=P.parents[1]
RUN=None
def sha(p):
    h=hashlib.sha256()
    with p.open('rb') as f:
        for b in iter(lambda:f.read(1048576),b''):h.update(b)
    return h.hexdigest()
def dump(name,x):
    RUN.mkdir(parents=True,exist_ok=True)
    (RUN/name).write_text(json.dumps(x,ensure_ascii=False,indent=2)+'\n')
def scan(roots,base):
    out={}
    for root in roots:
        paths=[root] if root.is_file() else root.rglob('*')
        for p in paths:
            if p.is_file() and not p.is_symlink():out[str(p.relative_to(base))]=sha(p)
    return out
def protection():
    roots=[P/x for x in ['content','src/formal/model','src/formal/session','src/formal/save','project.godot','assets','src/formal/ui/operating_feedback.gd','src/formal/ui/field_view.gd','src/formal/ui/art_b04.gd','src/formal/ui/art_v004.gd','src/formal/ui/art_v005.gd','src/formal/ui/menu_art.gd','src/formal/ui/field_art.gd']]
    data=scan(roots,P)
    return {k:v for k,v in data.items() if not k.startswith('assets/formal/ui-remainder-v1/')}
def old_evidence():
    data=scan([P/'docs/verification/evidence'],P)
    return {k:v for k,v in data.items() if not k.startswith(str(RUN.relative_to(P))+'/')}
def source_seal():
    d=R/'research/art-ui-remainder-20261024'; rows=(d/'SHA256SUMS').read_text().splitlines()
    assert sha(d/'manifest.json')=='67b7aec5e398048d1a014fdd5be9a0d90130d472d2ceeb6744e8ca616bd51835'
    assert sha(d/'SHA256SUMS')=='4fb5d9455609fcc79c82cb2183e27277722ad6e065c383c5bcc0e94d02b4e5a5'
    for row in rows:
        h,path=row.split('  ',1);assert sha(d/path)==h,path
    return {'count':len(rows),'pass':True,'manifest':sha(d/'manifest.json'),'seal':sha(d/'SHA256SUMS')}
def main():
    global RUN
    ap=argparse.ArgumentParser();ap.add_argument('--after',action='store_true');ap.add_argument('--run-root',type=Path,required=True);ap.add_argument('--session',default='ses_e88eca664ffeSarT5GvRd7EYPH');a=ap.parse_args()
    RUN=a.run_root.resolve()
    assert RUN.parent==P/'docs/verification/evidence/ui-remainder' and RUN.name!='run-20261026T124045Z'
    assert not (RUN/'SHA256SUMS').exists(),'sealed root immutable'
    if not a.after:
        assert not (RUN/'s0.json').exists(),'baseline immutable'
        plan=R/'research/2026-10-26-ui-assets-integration-plan.md'
        assert sha(plan)=='3b5e68490096820bd17f0179d2f01f76168bcd3ba001f9e9a3ee297acd244040'
        names=['formal_main.gd']+['ui/'+x+'.gd' for x in ['settings_panel','help_panel','information_shell','tutorial_panel','operating_feedback','selection_panel','confirm_dialog','build_menu','recovery_results']]
        diffs=[];cons=[]
        for n in names:
            f='src/formal/'+n;old=subprocess.check_output(['git','show','44be722b:'+f],cwd=P)
            h=sha(P/f);equal=h==hashlib.sha256(old).hexdigest()
            cons.append({'file':f,'sha256':h,'matches_plan_baseline':equal})
            if not equal:diffs.append(f)
        dump('s0.json',{'head':subprocess.check_output(['git','rev-parse','HEAD'],cwd=P,text=True).strip(),'branch':subprocess.check_output(['git','branch','--show-current'],cwd=P,text=True).strip(),'tracked_status':subprocess.check_output(['git','status','--short','--untracked-files=no'],cwd=P,text=True),'existing_untracked':subprocess.check_output(['git','ls-files','--others','--exclude-standard'],cwd=P,text=True).splitlines(),'system':platform.platform(),'consumers':cons,'consumer_drift':diffs,'plan_sha':sha(plan),'source_seal':source_seal(),'model':'concertcalendar/gpt-6-astra','session':'ses_e88eca664ffeSarT5GvRd7EYPH','allow':['assets/formal/ui-remainder-v1','src/formal/ui/ui_art.gd','src/formal/formal_main.gd','src/formal/ui/{settings_panel,help_panel,information_shell,tutorial_panel,selection_panel,confirm_dialog,build_menu}.gd','docs/formal-art/ui*','tests/formal/ft10_ui_assets*','docs/verification/FT10-UI-REMAINDER-integration.md','docs/verification/evidence/ui-remainder','docs/handoff/handoff-ui-remainder-integration-20261026.md']})
        identity=json.loads((RUN/'s0.json').read_text());identity['session']=a.session;dump('s0.json',identity)
        dump('protected-before.json',protection());dump('old-evidence-before.json',old_evidence())
        print('S0 captured; consumer differences:',diffs)
    else:
        out={'source_seal':source_seal()}
        for kind,actual in [('protected',protection()),('old-evidence',old_evidence())]:
            before=json.loads((RUN/(kind+'-before.json')).read_text())
            assert not (RUN/(kind+'-after.json')).exists(),'after snapshot exists'
            dump(kind+'-after.json',actual)
            out[kind]={'before':len(before),'after':len(actual),'changed':[k for k,v in before.items() if actual.get(k)!=v],'added':sorted(set(actual)-set(before))}
        out['pass']=all(not out[k]['changed'] and not out[k]['added'] for k in ['protected','old-evidence'])
        dump('guard-result.json',out);print(json.dumps(out,ensure_ascii=False));assert out['pass']
if __name__=='__main__':main()
