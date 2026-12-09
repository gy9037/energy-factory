"""Stage only S4 sources/docs and verified sealed members, plus retained timeout baseline."""
import hashlib, subprocess
from pathlib import Path
P=Path(__file__).resolve().parents[2]
N=P/'docs/verification/evidence/ui-remainder/run-20261026T200452Z-s4-r2'
files=['tests/formal/ft10_ui_s4_runner.gd','docs/formal-art/ui_remainder_run.py','docs/formal-art/ui_s4_negative.py','docs/formal-art/ui_s4_closeout.py','docs/formal-art/ui_s4_stage.py','docs/verification/FT10-UI-REMAINDER-integration.md','docs/handoff/handoff-ui-remainder-integration-20261026.md']
for row in (N/'SHA256SUMS').read_text().splitlines():
    h,rel=row.split('  ',1);f=N/rel
    assert hashlib.sha256(f.read_bytes()).hexdigest()==h,rel
    files.append(str(f.relative_to(P)))
files.append(str((N/'SHA256SUMS').relative_to(P)))
for name in ['s0.json','protected-before.json']:
    files.append('docs/verification/evidence/ui-remainder/run-20261026T200452Z-s4/'+name)
existing=subprocess.check_output(['git','diff','--cached','--name-only','-z'],cwd=P).decode().rstrip('\0').split('\0')
assert not(set(existing)-{''}-set(files)),'unexpected staged paths'
subprocess.run(['git','add','-f','--pathspec-from-file=-','--pathspec-file-nul'],cwd=P,input=('\0'.join(files)+'\0').encode(),check=True)
actual=subprocess.check_output(['git','diff','--cached','--name-only','-z'],cwd=P).decode().rstrip('\0').split('\0')
assert set(actual)==set(files)
print('Staged intended paths:',len(actual))
