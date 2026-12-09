"""Audit new source/logs and prove the strengthened gate rejects archived fix2 raw logs."""
import argparse, hashlib, json, shutil
from pathlib import Path
from ui_error_gate import classify, attempt_ok
P=Path(__file__).resolve().parents[2]
ap=argparse.ArgumentParser();ap.add_argument('--record',action='store_true');a=ap.parse_args()
N=P/'docs/verification/evidence/ui-remainder/run-20261026T180614Z-s2-fix3'
Q=P/'docs/verification/evidence/ui-remainder/run-20261026T163400Z-s2-fix2'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def load(p):return json.loads(p.read_text())
result={'sources':{},'errors':{},'historical_rejection':{}}
for name in ['fix-01','affected-01','suite-final']:
    manifest=load(N/name/'source-manifest.json')
    result['sources'][name]={'count':len(manifest),'runtime_matches':all(sha(N/name/'runtime'/p)==h for p,h in manifest.items()),'product_matches':all(sha(P/p)==h for p,h in manifest.items())}
    jobs=load(N/name/'final-integrity.json')['jobs']
    result['errors'][name]={j['name']:classify((N/name/'jobs'/j['name']/'stdout.txt').read_bytes(),(N/name/'jobs'/j['name']/'stderr.txt').read_bytes(),j['name']) for j in jobs}
for name in ['fix-01','affected-02','suite-final']:
    jobs=load(Q/name/'final-integrity.json')['jobs']
    result['historical_rejection'][name]={'blocked':not attempt_ok(Q/name),'product_errors':sum(classify((Q/name/'jobs'/j['name']/'stdout.txt').read_bytes(),(Q/name/'jobs'/j['name']/'stderr.txt').read_bytes(),j['name'])['product_trace_errors'] for j in jobs)}
if a.record:
    assert not (N/'SHA256SUMS').exists()
    tools=N/'tools';tools.mkdir()
    for name in ['ui_error_gate.py','ui_error_gate_negative.py','ui_remainder_run.py','ui_remainder_guard.py','ui_s2_finalize.py','ui_s2_fix3_audit.py']:
        shutil.copyfile(P/'docs/formal-art'/name,tools/name)
    with (N/'source-error-audit.json').open('x') as f:json.dump(result,f,indent=2)
if (N/'SHA256SUMS').exists():
    rows=(N/'SHA256SUMS').read_text().splitlines()
    result['seal']={'count':len(rows),'sha':sha(N/'SHA256SUMS'),'matches':all(sha(N/r.split('  ',1)[1])==r.split('  ',1)[0] for r in rows)}
print(json.dumps({'sources':result['sources'],'historical_rejection':result['historical_rejection'],'seal':result.get('seal')},indent=2))
