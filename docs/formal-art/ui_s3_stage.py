"""Stage exactly the S3 review sources/docs plus sealed members, not runtime caches or old files."""
import hashlib, subprocess
from pathlib import Path
P=Path(__file__).resolve().parents[2]
N=P/'docs/verification/evidence/ui-remainder/run-20261026T185201Z-s3'
files=['src/formal/formal_main.gd','src/formal/ui/ui_art.gd','src/formal/ui/tutorial_panel.gd','src/formal/ui/help_panel.gd','src/formal/ui/settings_panel.gd','tests/formal/ft10_ui_s3_runner.gd','docs/formal-art/ui_remainder_run.py','docs/formal-art/ui_s3_closeout.py','docs/formal-art/ui_s3_stage.py','docs/verification/FT10-UI-REMAINDER-integration.md','docs/handoff/handoff-ui-remainder-integration-20261026.md']
for row in (N/'SHA256SUMS').read_text().splitlines():
    h,rel=row.split('  ',1);f=N/rel
    assert hashlib.sha256(f.read_bytes()).hexdigest()==h,rel
    files.append(str(f.relative_to(P)))
files.append(str((N/'SHA256SUMS').relative_to(P)))
existing=subprocess.check_output(['git','diff','--cached','--name-only','-z'],cwd=P).decode().rstrip('\0').split('\0')
assert not (set(existing)-{''}-set(files)),'unexpected existing stage'
# Explicit sealed list includes imported-resource descriptors needed to reproduce the runtime.
subprocess.run(['git','add','-f','--pathspec-from-file=-','--pathspec-file-nul'],cwd=P,input=('\0'.join(files)+'\0').encode(),check=True)
actual=subprocess.check_output(['git','diff','--cached','--name-only','-z'],cwd=P).decode().rstrip('\0').split('\0')
assert set(actual)==set(files),(len(actual),len(files))
print('Staged intended paths:',len(actual))
