# Read-only: re-run the generator's A-spec §2 token comparison against the current spec text
# and the committed B tokens.json, without running the generator (which would rewrite assets).
import hashlib, json, re, sys
from pathlib import Path

R = Path(sys.argv[1])
spec = R / 'RI-P5-A-spec-draft.md'
tok = json.loads((R / 'RI-P5-assets-draft' / 'tokens.json').read_text())
txt = spec.read_text()
sec2 = txt[txt.index('## 2.'):txt.index('## 3.')]
rows = re.findall(r'^\|(\w+) / [^|]*\|(#[0-9a-f]{6})\|(#[0-9a-f]{6})\|$', sec2, re.M)
print('spec sha256', hashlib.sha256(spec.read_bytes()).hexdigest())
print('section2 sha256', hashlib.sha256(sec2.encode()).hexdigest(), 'chars', len(sec2))
print('tokens.json top keys', sorted(tok.keys()))
ui = None
for k in ('ui', 'UI', 'tokens'):
    if k in tok and isinstance(tok[k], dict) and 'day' in tok[k]:
        ui = tok[k]
        break
if ui is None:
    print('no ui day/night table found; keys above')
    sys.exit(2)
mismatch = [k for k, dv, nv in rows if (ui['day'].get(k), ui['night'].get(k)) != (dv, nv)]
missing = sorted(set(ui['day']) - {k for k, _, _ in rows})
print('rows', len(rows), 'mismatch', mismatch, 'missingInA', missing)
print('tokens.json aSpecSync', tok['aSpecSync']['sha256'], tok['aSpecSync']['tokens'], tok['aSpecSync']['mismatch'])
