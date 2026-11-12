# b11: render-manifest.json. Source = runs/run6-final.json (final combined run: --pending --exp), re-hash every PNG/measurements file,
# verify O/fonts against the FL font lock, collect per-page font-use proof (CDP platform fonts per text node). Writes only inside O.
import json, hashlib, pathlib
O = pathlib.Path(__file__).resolve().parent
R = O.parents[3]; FL = R / 'research/2026-11-09-font-lock-source-han-sans'; B10 = O.parent / 'batch-10-claude-revision'
sha = lambda p: hashlib.sha256(pathlib.Path(p).read_bytes()).hexdigest()
flm = json.loads((FL / 'fonts-manifest.json').read_text()); lock = {pathlib.Path(f['path']).name: f['sha256'] for f in flm['files']}
fonts = []
for n in ['SourceHanSansCN-Regular.otf', 'SourceHanSansCN-Medium.otf', 'LICENSE.txt']:
    h = sha(O / 'fonts' / n); fonts.append({'file': 'fonts/' + n, 'sha256': h, 'bytes': (O / 'fonts' / n).stat().st_size, 'fontLockSha256': lock[n], 'matchesFontLock': h == lock[n], 'sameAsB10Copy': h == sha(B10 / 'fonts' / n)})
assert all(f['matchesFontLock'] and f['sameAsB10Copy'] for f in fonts)
run = json.loads((O / 'runs/run6-final.json').read_text())
srcNow = {k: sha(O / k) for k in run['inputHashes']}
assert srcNow == run['inputHashes'], 'sources changed after the final run'
pages = []
for e in run['entries']:
    m = json.loads((O / e['measurements']).read_text()); pf = m['platformFonts']; fl = m['fontLoadEvidence']
    assert sha(O / e['png']) == e['sha256']
    b10png = B10 / 'pages' / e['id'] / 'mockup.png'
    pages.append({'id': e['id'], 'condition': e['condition'], 'png': e['png'], 'sha256': e['sha256'], 'measurements': e['measurements'], 'measurementsSHA256': sha(O / e['measurements']),
                  'gating': e['gating'], 'gatingPass': e['gatingPass'], 'reported': {k: v for k, v in e['reported'].items() if k in ('backgroundUnderMask', 'inkFullyHidden', 'inkOutsideParentContentBox', 'canvasDomAdvanceMismatchOver1px', 'textNodes')},
                  'b10SamePage': ({'sha256': sha(b10png), 'byteIdentical': sha(b10png) == e['sha256']} if b10png.exists() else None),
                  'fontUseProof': {'glyphTallyByCssWeight': pf['glyphTallyByCssWeight'], 'fontFaceMismatchGlyphRuns': len(pf['fontFaceMismatch']), 'nonSourceHanRuns': len(pf['nonSourceHan']),
                                   'facesLoaded': [f for f in fl['faces'] if f['family'] == 'SHSCN'], 'check400': fl['check400'], 'check600': fl['check600'], 'bodyFamily': fl.get('bodyFamily'), 'fontSynthesis': fl.get('fontSynthesis'),
                                   'onlyRegularAnd Medium'.replace(' ', ''): all(k in ('400:SourceHanSansCN-Regular', '600:SourceHanSansCN-Medium') for k in pf['glyphTallyByCssWeight']),
                                   'placeholderNotCovered': m['reported'].get('notMeasurable')}})
st = json.loads((O / 'selftest-negative-controls.json').read_text())
extra = [{'png': p, 'sha256': sha(O / p)} for p in sorted(str(x.relative_to(O)) for x in (O / 'exp04').glob('*.png'))]
sheets = json.loads((O / 'exp04/sheets.json').read_text())
man = {'version': 'R9d8-b11-20261109-v1', 'status': 'review-candidate (not self-approved; 32 geometry FAIL not claimed resolved)', 'renderer': run['renderer'], 'browserVersion': run['browserVersion'], 'deviceScaleFactor': run['deviceScaleFactor'],
       'finalRun': 'runs/run6-final.json', 'mode': run['mode'], 'inputHashes': run['inputHashes'], 'inputHashesVerifiedNow': True,
       'fontFiles': fonts, 'fontLock': str(FL / 'fonts-manifest.json'), 'fontMapping': 'CSS 400 -> SourceHanSansCN-Regular.otf; CSS 600 -> SourceHanSansCN-Medium.otf (usWeightClass 500, decision §10.2); font-synthesis:none',
       'selftest': {'file': 'selftest-negative-controls.json', 'pass': st['pass'], 'checks': len(st['res']['checks']), 'checksTrue': sum(1 for v in st['res']['checks'].values() if v), 'sensitivityAllExpectationsMet': st['sensitivityAllExpectationsMet'],
                    'new600Controls': {k: st['res']['checks'][k] for k in ('w6_fixture_600_uses_Medium', 'w6_negative_wrongFace_reported', 'loadedCheck_negative_missingFace_fails')}},
       'pages': pages, 'counts': {'pages': len(pages), 'gatingPass': sum(p['gatingPass'] for p in pages), 'fontFaceMismatchPages': sum(p['fontUseProof']['fontFaceMismatchGlyphRuns'] > 0 for p in pages), 'nonSourceHanPages': sum(p['fontUseProof']['nonSourceHanRuns'] > 0 for p in pages)},
       'exp04Images': extra, 'exp04Sheets': sheets, 'notReRendered': 'the other 31 b10 pages (LAY 16 + fixture 2 + ROUTE 3 + DEV 6 + FILTERSCROLL 4) are not re-rendered: their scene code is unchanged (only pending() line 126 and new EXP code changed); A-01-ROUTE-1280-125-day was re-rendered as a control and is byte-identical to b10'}
(O / 'render-manifest.json').write_text(json.dumps(man, ensure_ascii=False, indent=1))
print(json.dumps(man['counts']), json.dumps(man['selftest']['new600Controls']), [ (p['id'], p['fontUseProof']['glyphTallyByCssWeight'], (p['b10SamePage'] or {}).get('byteIdentical')) for p in pages])
