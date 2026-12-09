"""Serial bounded matrix for r3; result set is never shortened to turn incomplete work green."""
from pathlib import Path
import datetime, json, subprocess, sys
P=Path(__file__).resolve().parents[2]
E=P/'docs/verification/evidence/ft06/run-20261027T115604Z-ft0405-closeout-r3'
driver=E/'drivers/ft0405_run.py'
fixed=json.loads((E/'fixed-input.json').read_text())
first=['s1v09dense','s1v09solar','s2v09dense','s2v09solar','v09mdense','v09msolar','v09reala','v09realdense30','v09realdense60']
nonhash=['s1v09dusk','s2v09afford','s2v09dusk','v09mdusk']
hashjobs=[prefix+fx for prefix in ['s1v09','s2v09','v09m'] for fx in ['a','blate','bmid','c','d','replica']]
order=list(fixed['parses'])+first+nonhash+hashjobs
order += [j for j in fixed['jobs'] if j not in order]
deadline=datetime.datetime.fromisoformat('2026-10-27T22:20:00+08:00').timestamp()
for job in order:
    if datetime.datetime.now().timestamp() >= deadline:
        print('DEADLINE stop before',job,flush=True); break
    result=E/(job+('-03' if job=='s2v09dusk' else '-01')+'-result.json')
    if result.exists():
        if not json.loads(result.read_text())['pass']: break
        continue
    print(datetime.datetime.now().isoformat(),job,flush=True)
    rc=subprocess.run([sys.executable,str(driver),job],cwd=P).returncode
    if rc:
        print('STOP on failed job',job,flush=True); break
subprocess.run([sys.executable,str(driver),'final'],cwd=P)
