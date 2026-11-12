# b12: compare EXP-04 measurements B11 -> B12 (six pages). Reads B11 read-only; writes only O/exp04-b11-b12-diff.json.
import json, sys
from pathlib import Path
O = Path(__file__).resolve().parent; B11 = O.parent / 'batch-11-claude-revision'
IDS = [f'EXP-04-{w}-{u}-day' for w in (1280, 1920) for u in (100, 125, 150)]
FIELDS = ('rect', 'fontSize', 'fontWeight', 'color', 'lineCount', 'lineHeight')
def load(p): return json.loads(p.read_text())
def inkmap(m):
    seen, out = {}, {}
    for e in m['ink']:
        k = e['text']; n = seen.get(k, 0); seen[k] = n + 1; out[(k, n)] = e
    return out
res = {'version': 'R9d8-b12-20261110-v1', 'method': 'pair text nodes by (text, occurrence); report fields that differ; geometry.exp diff; gating; glyph tally', 'pages': {}}
for pid in IDS:
    a = load(B11 / 'pages' / pid / 'measurements.json'); b = load(O / 'pages' / pid / 'measurements.json')
    ga, gb = a['geometry']['exp'], b['geometry']['exp']
    gdiff = {k: [ga.get(k), gb.get(k)] for k in sorted(set(ga) | set(gb)) if ga.get(k) != gb.get(k)}
    ia, ib = inkmap(a), inkmap(b); changed = []
    for k in sorted(set(ia) | set(ib), key=str):
        ea, eb = ia.get(k), ib.get(k)
        if ea is None or eb is None: changed.append({'text': k[0], 'occ': k[1], 'only': 'b12' if ea is None else 'b11'}); continue
        d = {f: [ea.get(f), eb.get(f)] for f in FIELDS if ea.get(f) != eb.get(f)}
        if d: changed.append({'text': k[0], 'occ': k[1], **d})
    ra = {c['id']: c['rect'] for c in a['containment']}; rb = {c['id']: c['rect'] for c in b['containment']}
    rdiff = {k: [ra.get(k), rb.get(k)] for k in sorted(set(ra) | set(rb)) if ra.get(k) != rb.get(k)}
    res['pages'][pid] = {
        'geometryExpChanged': gdiff, 'keyRectChanged': rdiff, 'textNodesChanged': changed,
        'gatingB11': {k: (v if isinstance(v, int) else len(v)) for k, v in a['failures'].items()}, 'gatingB12': {k: (v if isinstance(v, int) else len(v)) for k, v in b['failures'].items()},
        'glyphTallyB11': a['platformFonts']['glyphTallyByCssWeight'], 'glyphTallyB12': b['platformFonts']['glyphTallyByCssWeight'],
        'fontFaceMismatchB12': len(b['platformFonts']['fontFaceMismatch']), 'nonSourceHanB12': len(b['platformFonts']['nonSourceHan']),
        'pngSHA256': [a['pngSHA256'], b['pngSHA256']]}
(O / 'exp04-b11-b12-diff.json').write_text(json.dumps(res, ensure_ascii=False, indent=1))
for pid, r in res['pages'].items():
    print(pid, 'geom', json.dumps(r['geometryExpChanged'], ensure_ascii=False)[:300])
    print('  rects', json.dumps(r['keyRectChanged'])[:200])
    print('  texts', len(r['textNodesChanged']), json.dumps([{k: v for k, v in t.items() if k != 'rect'} | ({'rect': t['rect']} if 'rect' in t else {}) for t in r['textNodesChanged']], ensure_ascii=False)[:900])
    print('  glyph', r['glyphTallyB11'], '->', r['glyphTallyB12'], 'mismatch', r['fontFaceMismatchB12'], 'nonSH', r['nonSourceHanB12'])
