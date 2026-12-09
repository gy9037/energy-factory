"""Index only a completed FT08 run's evidence; never archive source/cache or fixture saves."""
from pathlib import Path
import hashlib
import json
import sys

root = Path(__file__).resolve().parents[2]
run = (root / sys.argv[1]).resolve()
assert run.is_relative_to(root / 'docs/verification/evidence/ft08')
assert (run / 'final-integrity.json').is_file()
assert not (run / 'SHA256SUMS.json').exists(), 'Do not overwrite an evidence index'
files = []
for p in sorted(run.rglob('*')):
    rel = p.relative_to(run)
    if not p.is_file() or p.is_symlink():
        continue
    if any(n in rel.parts for n in ('source', '__pycache__', 'scratch', 'save', '.godot')):
        continue
    if p.suffix not in ('.json', '.txt', '.sb', '.py', '.gd', '.png'):
        continue
    files.append(p)
rows = [dict(path=str(p.relative_to(run)), bytes=p.stat().st_size,
             sha256=hashlib.sha256(p.read_bytes()).hexdigest()) for p in files]
index = run / 'SHA256SUMS.json'
index.write_text(json.dumps({'files': rows, 'excluded': ['source', 'scratch', 'save', '.godot'],
                            'scope': 'new FT08 evidence only; fixed source in git'},
                           ensure_ascii=False, indent=2) + '\n')
stage = Path('/private/tmp') / (run.name + '-stage-paths')
stage.write_bytes(b'\0'.join(str(p.relative_to(root)).encode() for p in files + [index]) + b'\0')
print(json.dumps({'files': len(rows), 'index': str(index.relative_to(root)), 'pathspec': str(stage)}))
