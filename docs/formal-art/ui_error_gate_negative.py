"""Inject product ERROR into zero-exit evidence; exercise the shared runner/finalize gates."""
import argparse, hashlib, json, subprocess, sys
from pathlib import Path
from ui_error_gate import classify, job_ok, attempt_ok
ap=argparse.ArgumentParser();ap.add_argument('--run-root',type=Path,required=True);a=ap.parse_args()
root=a.run_root.resolve();assert not (root/'SHA256SUMS').exists()
d=root/'negative-error-gate';d.mkdir()
def dump(p,obj):p.write_text(json.dumps(obj,indent=2)+'\n')
message="ERROR: The object does not have any 'meta' values with the key 'ui_header_owned'.\n   at: get_meta (core/object/object.cpp:1053)\n       [0] optional_header (res://src/formal/ui/ui_art.gd:108)\n"
code='import sys; sys.stderr.write('+repr(message)+')'
argv=[sys.executable,'-c',code]
p=subprocess.run(argv,capture_output=True,timeout=10)
jobdir=d/'jobs'/'s2';jobdir.mkdir(parents=True)
(jobdir/'stdout.txt').write_bytes(p.stdout);(jobdir/'stderr.txt').write_bytes(p.stderr)
dump(jobdir/'argv.json',{'argv':argv,'exit':p.returncode,'injection':'synthetic raw product missing-meta ERROR; not a Godot run','gate_sha':hashlib.sha256(Path(__file__).with_name('ui_error_gate.py').read_bytes()).hexdigest()})
errors=classify(p.stdout,p.stderr,'s2');dump(jobdir/'errors.json',errors)
checks=[]
for count in [0,1]:
    j={'name':'s2','checks':count,'failures':0,'exit':p.returncode,'timeout':False,'script_errors':False}
    dump(jobdir/'result.json',{'checks':count,'failures':0})
    dump(d/'final-integrity.json',{'pass':True,'source_unchanged':True,'jobs':[j]})
    checks.append({'checks':count,'failures':0,'exit':p.returncode,'error_gate_blocked':not errors['pass'],
                   'runner_blocked':not job_ok(j,errors),'finalize_blocked':not attempt_ok(d)})
known="ERROR: Cannot open file 'res://formal_main.tscn'.\n   at: load (scene/resources/resource_format_text.cpp:1442)\nERROR: Failed loading resource: res://formal_main.tscn.\n   at: _load (core/io/resource_loader.cpp:317)\n"
cases={'known_import':classify('',known,'import'),'same_errors_outside_import':classify('',known,'s2'),
       'known_plus_product':classify('',known+message,'import'),'duplicate_known':classify('',known+known,'import'),
       'clean_zero_checks':job_ok({'name':'s2','checks':0,'failures':0,'exit':0,'timeout':False,'script_errors':False},classify('','','s2'))}
passed=all(c['error_gate_blocked'] and c['runner_blocked'] and c['finalize_blocked'] for c in checks)
passed=passed and cases['known_import']['pass'] and cases['known_import']['total']==2 and all(not cases[k]['pass'] for k in ['same_errors_outside_import','known_plus_product','duplicate_known']) and not cases['clean_zero_checks']
dump(d/'result.json',{'pass':passed,'checks':checks,'classification_cases':cases})
print('error gate negative PASS=',passed);assert passed
