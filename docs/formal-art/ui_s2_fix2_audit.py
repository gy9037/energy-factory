"""Read-only result/source comparison; optional new, exclusive audit output."""
import collections, hashlib, json, sys, re
from pathlib import Path
P = Path(__file__).resolve().parents[2]
N = P/'docs/verification/evidence/ui-remainder/run-20261026T163400Z-s2-fix2'
old = P/'docs/verification/evidence/ui-remainder/run-20261026T142335Z-s2/suite-02'
def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()
def load(p): return json.loads(p.read_text())
def counts(p): return collections.Counter((r['id'], r['name']) for r in load(p)['results'])
a = counts(old/'jobs/ft07ui/result.json')
b = counts(N/'suite-final/jobs/ft07ui/result.json')
delta = [{'case': k[0], 'name': k[1], 'old': a[k], 'new': b[k]} for k in sorted(a.keys() | b.keys()) if a[k] != b[k]]
sources = {}
for name in ['fix-01', 'affected-02', 'suite-final']:
    manifest = load(N/name/'source-manifest.json')
    sources[name] = {'count': len(manifest), 'runtime_matches': all(sha(N/name/'runtime'/p)==h for p,h in manifest.items()), 'product_matches': all(sha(P/p)==h for p,h in manifest.items())}
records = load(N/'fix-01/jobs/s2/s2-records.json')
headers = [r for r in records['information'] if 'header' in r]
summary = collections.Counter((r['scale'], r['status'], r['has_override'], r['actual_style']) for r in headers)
result = {'sources':sources, 'ft07_count_delta':delta, 'header_records':len(headers), 'header_summary':[{'key':list(k),'count':v} for k,v in summary.items()], 'same_ft07_test_sha':sha(old/'runtime/tests/formal/ft07_ui_runner.gd')==sha(P/'tests/formal/ft07_ui_runner.gd'), 'header_shots':len(list((N/'fix-01/jobs/s2/screens').glob('header-*.png')))}
def normalized(counter):
    out=collections.Counter()
    for (case,name),count in counter.items():out[(case,re.sub(r'/key-\d+', '/key-N', name))]+=count
    return out
na,nb=normalized(a),normalized(b)
result['normalized_delta']=[{'case':k[0],'name':k[1],'old':na[k],'new':nb[k]} for k in sorted(na.keys()|nb.keys()) if na[k]!=nb[k]]
if (N/'SHA256SUMS').exists():
    rows=(N/'SHA256SUMS').read_text().splitlines()
    result['seal']={'count':len(rows),'sha':sha(N/'SHA256SUMS'),'matches':all(sha(N/line.split('  ',1)[1])==line.split('  ',1)[0] for line in rows)}
if '--record' in sys.argv:
    with (N/'source-and-count-audit.json').open('x') as f: json.dump(result,f,ensure_ascii=False,indent=2)
if '--normalized-record' in sys.argv:
    with (N/'normalized-count-audit.json').open('x') as f:json.dump(result['normalized_delta'],f,ensure_ascii=False,indent=2)
print(json.dumps({k:v for k,v in result.items() if k not in ['ft07_count_delta','normalized_delta']},ensure_ascii=False,indent=2))
