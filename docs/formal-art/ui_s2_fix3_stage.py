"""Stage explicit fix3 candidate and immutable sealed evidence members only."""
import subprocess
from pathlib import Path
P=Path(__file__).resolve().parents[2]
N=P/'docs/verification/evidence/ui-remainder/run-20261026T180614Z-s2-fix3'
files=['src/formal/ui/ui_art.gd','docs/formal-art/ui_remainder_run.py','docs/formal-art/ui_s2_finalize.py',
       'docs/formal-art/ui_error_gate.py','docs/formal-art/ui_error_gate_negative.py',
       'docs/formal-art/ui_s2_fix3_audit.py','docs/formal-art/ui_s2_fix3_stage.py',
       'docs/verification/FT10-UI-REMAINDER-integration.md','docs/handoff/handoff-ui-remainder-integration-20261026.md']
files += [str((N/row.split('  ',1)[1]).relative_to(P)) for row in (N/'SHA256SUMS').read_text().splitlines()]
files.append(str((N/'SHA256SUMS').relative_to(P)))
for i in range(0,len(files),100):subprocess.run(['git','add','-f','--',*files[i:i+100]],cwd=P,check=True)
print('Explicit staged paths:',len(files))
