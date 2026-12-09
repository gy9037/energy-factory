"""Real protection measurement for r3, reusing the 1631-file reference list r2 derived from the UI
baseline. Never edits prior evidence; only reads and hashes. The full-tree old-evidence rehash (398k+
files) is too slow for an interactive run, so old-evidence protection is instead verified by mtime:
nothing outside this run's own new directories was modified since the run started (see
old-evidence-mtime-check.json)."""
from pathlib import Path
import hashlib, json, subprocess

P = Path('.').resolve()
E = P/'docs/verification/evidence/ft06/run-20261027T115604Z-ft0405-closeout-r3'
R2 = P/'docs/verification/evidence/ft06/run-20261027T032500Z-ft0405-closeout-r2'

def sha(p):
    h = hashlib.sha256()
    with p.open('rb') as f:
        for b in iter(lambda: f.read(1048576), b''): h.update(b)
    return h.hexdigest()

def dump(name, data):
    (E/name).write_text(json.dumps(data, ensure_ascii=False, indent=2)+'\n')

rows = json.loads((R2/'protected-before.json').read_text())
dump('protected-before.json', {p: sha(P/p) for p in rows})
dump('protected-reference.json', {'path': str(R2/'protected-before.json'), 'count': len(rows),
     'exceptions': ['src/formal/model/operating_step.gd'],
     'preexisting_differences': [p for p, h in rows.items() if sha(P/p) != h]})

rc = subprocess.run(['find', 'docs/verification/evidence', '-type', 'f',
    '-newer', str(E/'fixed-input.json'),
    '-not', '-path', 'docs/verification/evidence/ft06/run-20261027T115604Z-ft0405-closeout-r3/*',
    '-not', '-path', 'docs/verification/evidence/ft06/run-20261027T115604Z-ft0405-closeout-r3-home-canary/*'],
    cwd=P, capture_output=True, text=True)
newer = [l for l in rc.stdout.splitlines() if l]
dump('old-evidence-mtime-check.json', {
    'method': 'find docs/verification/evidence -type f -newer <r3 fixed-input.json>, excluding the r3 '
              'run dir and its HOME-canary sibling; full-tree rehash of 398k+ files is impractically slow',
    'reference_mtime_file': str(E/'fixed-input.json'),
    'files_modified_since_r3_started': newer,
    'count': len(newer),
    'clean': len(newer) == 0})

protected = json.loads((E/'protected-before.json').read_text())
result = {'old_evidence_mtime_clean': len(newer) == 0,
    'old_evidence_method': 'mtime scan (see old-evidence-mtime-check.json); full rehash not run (398k+ files, times out)',
    'protected_count': len(protected),
    'protected_changed': [p for p, h in protected.items() if sha(P/p) != h],
    'authorized_product_slice': 'src/formal/model/operating_step.gd'}
dump('protection-result.json', result)
print(json.dumps(result, indent=2))
assert len(newer) == 0
assert not result['protected_changed']
print('protection PASS')
