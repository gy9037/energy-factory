# b11 item 1: weight-change impact vs batch-10 (read only) for the re-rendered pages.
# V10 R01: left and right slack are compared SEPARATELY (no min over both sides); texts present in only one version are listed in BOTH directions;
# same-row gap (label right ink -> value left ink inside the same .metric row) is reported.
from pathlib import Path
import json
O = Path(__file__).resolve().parent
B10 = O.parent / 'batch-10-claude-revision'
PAGES = ['A-INCOME-PENDING-1280-100-night-guide-off', 'A-INCOME-PENDING-1280-100-night-guide-on', 'A-01-ROUTE-1280-125-day']

def keyed(m):
    seen, out = {}, {}
    for r in m.get('ink', []):
        t = r.get('text') or ''; n = seen.get(t, 0); seen[t] = n + 1; out[(t, n)] = r
    return out

def sides(rec):
    pib = rec.get('parentInnerBox'); res = []
    for l in rec.get('lines', []):
        ib = l.get('visInk') or l.get('inkBox')
        if pib and ib and l.get('inkVisible'):
            res.append({'left': round(ib[0] - pib[0], 3), 'right': round(pib[0] + pib[2] - (ib[0] + ib[2]), 3)})
    return {'left': min((s['left'] for s in res), default=None), 'right': min((s['right'] for s in res), default=None)}

def ink_x(rec):
    xs = [(l.get('visInk') or l.get('inkBox')) for l in rec.get('lines', []) if l.get('inkVisible')]
    return (min(b[0] for b in xs), max(b[0] + b[2] for b in xs)) if xs else None

out = {'method': 'pair text nodes by (text, occurrence); width = sum of line rangeWidth; left/right slack = visible ink to the left/right edge of the b09-rule reference parent inner box, reported separately; same-row gap = value ink left - label ink right for consecutive texts in the same metric parent row', 'pages': {}}
for pid in PAGES:
    a = json.loads((B10 / 'pages' / pid / 'measurements.json').read_text()); b = json.loads((O / 'pages' / pid / 'measurements.json').read_text())
    ka, kb = keyed(a), keyed(b)
    rows = []
    for k, rb in kb.items():
        ra = ka.get(k)
        if ra is None: continue
        wa = round(sum(l.get('rangeWidth', 0) for l in ra.get('lines', [])), 3); wb = round(sum(l.get('rangeWidth', 0) for l in rb.get('lines', [])), 3)
        sa, sb = sides(ra), sides(rb)
        changed = ra.get('fontWeight') != rb.get('fontWeight') or abs(wa - wb) > 0.5 or len(ra.get('lines', [])) != len(rb.get('lines', [])) or any(sa[s] is not None and sb[s] is not None and abs(sa[s] - sb[s]) > 0.5 for s in ('left', 'right'))
        if changed:
            rows.append({'text': k[0], 'occurrence': k[1], 'weightB10': ra.get('fontWeight'), 'weightB11': rb.get('fontWeight'), 'fontSize': rb.get('fontSize'), 'widthB10': wa, 'widthB11': wb, 'delta': round(wb - wa, 3),
                         'linesB10': len(ra.get('lines', [])), 'linesB11': len(rb.get('lines', [])), 'parent': rb.get('parent'), 'parentInnerBox': rb.get('parentInnerBox'),
                         'leftSlackB10': sa['left'], 'leftSlackB11': sb['left'], 'rightSlackB10': sa['right'], 'rightSlackB11': sb['right']})
    # same-row gaps in metric rows (label, value) for both versions
    def gaps(m):
        inks = m.get('ink', []); res = {}
        for i in range(len(inks) - 1):
            p, q = inks[i], inks[i + 1]
            if p.get('parent') == 'metric' and q.get('parent') == 'metric' and p.get('parentInnerBox') == q.get('parentInnerBox'):
                x1, x2 = ink_x(p), ink_x(q)
                if x1 and x2: res[p['text'] + ' | ' + q['text']] = round(x2[0] - x1[1], 3)
        return res
    ga, gb = gaps(a), gaps(b)
    rectChanges = [{'id': r, 'b10': a['rects'][r], 'b11': b['rects'].get(r)} for r in a.get('rects', {}) if b['rects'].get(r) and any(abs(x - y) > 0.5 for x, y in zip(a['rects'][r], b['rects'][r]))]
    out['pages'][pid] = {'pngIdenticalToB10': (B10 / 'pages' / pid / 'mockup.png').read_bytes() == (O / 'pages' / pid / 'mockup.png').read_bytes(),
                         'changedTexts': rows, 'wrapChanges': [r for r in rows if r['linesB10'] != r['linesB11']],
                         'onlyInB10': [k[0] for k in ka if k not in kb], 'onlyInB11': [k[0] for k in kb if k not in ka], 'rectChanges': rectChanges,
                         'sameRowGapChanges': {k: {'b10': ga[k], 'b11': gb.get(k)} for k in ga if gb.get(k) is not None and abs(ga[k] - gb[k]) > 0.5},
                         'sameRowGapMinB11': min(gb.values()) if gb else None,
                         'gatingB10vsB11': {'b10': {k: (len(v) if isinstance(v, list) else v) for k, v in a['failures'].items()}, 'b11': {k: (len(v) if isinstance(v, list) else v) for k, v in b['failures'].items()}},
                         'reportedB10vsB11': {k: [len(a['reported'][k]) if isinstance(a['reported'].get(k), list) else a['reported'].get(k), len(b['reported'][k]) if isinstance(b['reported'].get(k), list) else b['reported'].get(k)] for k in ('inkOutsideParentContentBox', 'canvasDomAdvanceMismatchOver1px', 'inkFullyHidden')}}
(O / 'weight-impact-b10-b11.json').write_text(json.dumps(out, ensure_ascii=False, indent=1))
for pid, p in out['pages'].items():
    print(pid, 'identical' if p['pngIdenticalToB10'] else 'changed', 'wrapChanges', len(p['wrapChanges']), 'rectChanges', len(p['rectChanges']), 'only10', p['onlyInB10'], 'only11', p['onlyInB11'], 'gapMin', p['sameRowGapMinB11'])
    for r in p['changedTexts']: print('  ', r['text'], r['weightB10'], '->', r['weightB11'], 'w', r['widthB10'], '->', r['widthB11'], 'L', r['leftSlackB10'], '->', r['leftSlackB11'], 'R', r['rightSlackB10'], '->', r['rightSlackB11'], 'box', r['parentInnerBox'])
    print('  gaps', p['sameRowGapChanges'])
    print('  gating same:', p['gatingB10vsB11']['b10'] == p['gatingB10vsB11']['b11'], p['reportedB10vsB11'])
