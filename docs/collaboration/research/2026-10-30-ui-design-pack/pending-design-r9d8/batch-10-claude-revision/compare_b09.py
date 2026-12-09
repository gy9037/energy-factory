# b10 item 4: font-width impact list. Compares every b10 page measurements.json with the same page id in batch-09 (read only).
# Output: font-width-impact.json (per page: wraps, width deltas, rect deltas, tight slack, DEV first-screen, non-gating reports).
from pathlib import Path
import json
O = Path(__file__).resolve().parent
B9 = O.parent / 'batch-09-claude-revision'

def load(p):
    return json.loads(p.read_text())

def inner_slack(rec, line):
    pib = rec.get('parentInnerBox')
    ib = line.get('visInk') or line.get('inkBox')
    if not pib or not ib:
        return None
    return round(min(pib[0] + pib[2] - (ib[0] + ib[2]), ib[0] - pib[0]), 3)

def key_inks(m):
    seen = {}
    out = {}
    for r in m.get('ink', []):
        t = r.get('text') or ''
        n = seen.get(t, 0); seen[t] = n + 1
        out[(t, n)] = r
    return out

result = {'method': 'match text nodes by (text, occurrence index); width = sum of line rangeWidth; slack = min distance of visible ink to the left/right edge of the reference parent inner box (b09 detector reference); rects = [data-rect] boxes', 'pages': {}}
for pd in sorted((O / 'pages').iterdir()):
    mid = pd.name
    m10 = load(pd / 'measurements.json')
    b9p = B9 / 'pages' / mid / 'measurements.json'
    if not b9p.exists():
        result['pages'][mid] = {'b09': 'missing'}; continue
    m9 = load(b9p)
    k10, k9 = key_inks(m10), key_inks(m9)
    wraps, widths, tight, missing = [], [], [], []
    for k, r10 in k10.items():
        r9 = k9.get(k)
        if r9 is None:
            missing.append(k[0]); continue
        l10, l9 = r10.get('lines', []), r9.get('lines', [])
        w10 = round(sum(l.get('rangeWidth', 0) for l in l10), 3); w9 = round(sum(l.get('rangeWidth', 0) for l in l9), 3)
        if len(l10) != len(l9):
            wraps.append({'text': k[0], 'b09Lines': [l.get('text') for l in l9], 'b10Lines': [l.get('text') for l in l10], 'weight': r10.get('fontWeight'), 'fontSize': r10.get('fontSize')})
        if abs(w10 - w9) > 0.5:
            widths.append({'text': k[0], 'b09': w9, 'b10': w10, 'delta': round(w10 - w9, 3), 'weight': r10.get('fontWeight'), 'fontSize': r10.get('fontSize')})
        s10 = [inner_slack(r10, l) for l in l10 if l.get('inkVisible')]
        s10 = [s for s in s10 if s is not None]
        s9 = [inner_slack(r9, l) for l in l9 if l.get('inkVisible')]
        s9 = [s for s in s9 if s is not None]
        if s10 and min(s10) < 4 and (not s9 or min(s10) < min(s9) - 0.5):
            tight.append({'text': k[0], 'parent': r10.get('parent'), 'slackB09': min(s9) if s9 else None, 'slackB10': min(s10)})
    rects = []
    for rid, r10 in m10.get('rects', {}).items():
        r9 = m9.get('rects', {}).get(rid)
        if r9 and any(abs(a - b) > 0.5 for a, b in zip(r10, r9)):
            rects.append({'id': rid, 'b09': r9, 'b10': r10})
    page = {'wraps': wraps, 'widthChanges': len(widths), 'widthDeltaRange': [min((w['delta'] for w in widths), default=0), max((w['delta'] for w in widths), default=0)], 'widthChangesDetail': widths,
            'tightSlackUnder4px': tight, 'rectChanges': rects, 'textsOnlyInB10': missing,
            'reportedB09': {k: (len(v) if isinstance(v, list) else v) for k, v in m9.get('reported', {}).items() if k in ('inkOutsideParentContentBox', 'canvasDomAdvanceMismatchOver1px', 'inkFullyHidden')},
            'reportedB10': {k: (len(v) if isinstance(v, list) else v) for k, v in m10.get('reported', {}).items() if k in ('inkOutsideParentContentBox', 'canvasDomAdvanceMismatchOver1px', 'inkFullyHidden')},
            'b09DetectorRule': m9.get('detectorRule')}
    if 'scrollEvidence' in m10:
        s10, s9 = m10['scrollEvidence'], m9.get('scrollEvidence', {})
        f10 = [t.split(':', 1)[1] for t in s10['firstScreenFullyVisible']]; f9 = [t.split(':', 1)[1] for t in s9.get('firstScreenFullyVisible', [])]
        page['devScroll'] = {'firstScreenCountB09': s9.get('firstScreenCount'), 'firstScreenCountB10': s10['firstScreenCount'], 'scrollMaxB09': s9.get('scrollMax'), 'scrollMaxB10': s10['scrollMax'],
                             'clientHeightB09': s9.get('clientHeight'), 'clientHeightB10': s10['clientHeight'], 'framesB09': len(s9.get('frames', [])), 'framesB10': len(s10['frames']),
                             'lostFromFirstScreen': [t for t in f9 if t not in f10], 'gainedOnFirstScreen': [t for t in f10 if t not in f9],
                             'snapB09': (m9.get('geometry', {}).get('candidate') or {}).get('scrollSnap'), 'snapB10': (m10.get('geometry', {}).get('candidate') or {}).get('scrollSnap'),
                             'neverFullyVisibleB10': s10['neverFullyVisibleInAnyFrame']}
    result['pages'][mid] = page
(O / 'font-width-impact.json').write_text(json.dumps(result, ensure_ascii=False, indent=1))
for mid, p in result['pages'].items():
    if 'wraps' not in p:
        print(mid, p); continue
    print(mid, 'wraps', len(p['wraps']), 'widthChg', p['widthChanges'], p['widthDeltaRange'], 'tight', len(p['tightSlackUnder4px']), 'rects', [r['id'] for r in p['rectChanges']], 'rep', p['reportedB09'], '->', p['reportedB10'], p.get('devScroll', {}).get('firstScreenCountB09'), p.get('devScroll', {}).get('firstScreenCountB10'))
