"""Stage only the explicit S2 candidate files and sealed evidence members."""
import subprocess
from pathlib import Path
P=Path(__file__).resolve().parents[2]
N=P/'docs/verification/evidence/ui-remainder/run-20261026T163400Z-s2-fix2'
files=['src/formal/ui/ui_art.gd','src/formal/formal_main.gd','src/formal/ui/information_shell.gd',
       'tests/formal/ft10_ui_s2_runner.gd','docs/formal-art/ui_remainder_guard.py',
       'docs/formal-art/ui_remainder_run.py','docs/formal-art/ui_s2_finalize.py',
       'docs/formal-art/ui_s2_fix2_audit.py','docs/formal-art/ui_s2_stage.py',
       'docs/verification/FT10-UI-REMAINDER-integration.md',
       'docs/handoff/handoff-ui-remainder-integration-20261026.md']
files += [str((N/row.split('  ',1)[1]).relative_to(P)) for row in (N/'SHA256SUMS').read_text().splitlines()]
files.append(str((N/'SHA256SUMS').relative_to(P)))
for i in range(0,len(files),100):subprocess.run(['git','add','-f','--',*files[i:i+100]],cwd=P,check=True)
print('Staged explicit candidate paths:',len(files))
