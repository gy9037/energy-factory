# b12 (from b11 builder): render-manifest.json. Source = runs/run1-final.json (final combined run: --pending --exp), re-hash every PNG/measurements file,
# verify O/fonts against the FL font lock, collect per-page font-use proof (CDP platform fonts per text node). Writes only inside O.
import json, hashlib, pathlib
O = pathlib.Path(__file__).resolve().parent
R = O.parents[3]; FL = R / 'research/2026-11-09-font-lock-source-han-sans'; B10 = O.parent / 'batch-11-claude-revision'  # b12: comparison baseline = B11 (variable name kept)
sha = lambda p: hashlib.sha256(pathlib.Path(p).read_bytes()).hexdigest()
flm = json.loads((FL / 'fonts-manifest.json').read_text()); lock = {pathlib.Path(f['path']).name: f['sha256'] for f in flm['files']}
fonts = []
for n in ['SourceHanSansCN-Regular.otf', 'SourceHanSansCN-Medium.otf', 'LICENSE.txt']:
    h = sha(O / 'fonts' / n); fonts.append({'file': 'fonts/' + n, 'sha256': h, 'bytes': (O / 'fonts' / n).stat().st_size, 'fontLockSha256': lock[n], 'matchesFontLock': h == lock[n], 'sameAsB11Copy': h == sha(B10 / 'fonts' / n)})
assert all(f['matchesFontLock'] and f['sameAsB11Copy'] for f in fonts)
run = json.loads((O / 'runs/run1-final.json').read_text())
srcNow = {k: sha(O / k) for k in run['inputHashes']}
assert srcNow == run['inputHashes'], 'sources changed after the final run'
pages = []
for e in run['entries']:
    m = json.loads((O / e['measurements']).read_text()); pf = m['platformFonts']; fl = m['fontLoadEvidence']
    assert sha(O / e['png']) == e['sha256']
    b10png = B10 / 'pages' / e['id'] / 'mockup.png'
    pages.append({'id': e['id'], 'condition': e['condition'], 'png': e['png'], 'sha256': e['sha256'], 'measurements': e['measurements'], 'measurementsSHA256': sha(O / e['measurements']),
                  'gating': e['gating'], 'gatingPass': e['gatingPass'], 'reported': {k: v for k, v in e['reported'].items() if k in ('backgroundUnderMask', 'inkFullyHidden', 'inkOutsideParentContentBox', 'canvasDomAdvanceMismatchOver1px', 'textNodes')},
                  'b11SamePage': ({'sha256': sha(b10png), 'byteIdentical': sha(b10png) == e['sha256']} if b10png.exists() else None),
                  'fontUseProof': {'glyphTallyByCssWeight': pf['glyphTallyByCssWeight'], 'fontFaceMismatchGlyphRuns': len(pf['fontFaceMismatch']), 'nonSourceHanRuns': len(pf['nonSourceHan']),
                                   'facesLoaded': [f for f in fl['faces'] if f['family'] == 'SHSCN'], 'check400': fl['check400'], 'check600': fl['check600'], 'bodyFamily': fl.get('bodyFamily'), 'fontSynthesis': fl.get('fontSynthesis'),
                                   'onlyRegularAnd Medium'.replace(' ', ''): all(k in ('400:SourceHanSansCN-Regular', '600:SourceHanSansCN-Medium') for k in pf['glyphTallyByCssWeight']),
                                   'placeholderNotCovered': m['reported'].get('notMeasurable')}})
st = json.loads((O / 'selftest-negative-controls.json').read_text())
PRR = {k: json.loads((O / 'proposals' / f'proposals-run-{k}.json').read_text()) for k in ('all', 'c', 'de', 'e')}
props = []
for x in sorted((O / 'proposals').glob('*/*.png')):
    rel = str(x.relative_to(O))
    run_k = 'c' if rel.startswith('proposals/c/') else 'de' if (rel.startswith('proposals/d/') or rel.endswith('920-18.png')) else 'e' if rel.startswith('proposals/e/') else 'all'
    case = next(c for c in PRR[run_k]['cases'].values() if isinstance(c, dict) and c.get('png') == rel)
    assert case['sha256'] == sha(x), rel
    props.append({'png': rel, 'sha256': case['sha256'], 'run': f'proposals/proposals-run-{run_k}.json', 'fontProof': case['fontProof']})
man = {'version': 'R9d8-b12-20261110-v1', 'status': 'review-candidate (not self-approved; 32 geometry FAIL not claimed resolved)', 'renderer': run['renderer'], 'browserVersion': run['browserVersion'], 'deviceScaleFactor': run['deviceScaleFactor'],
       'finalRun': 'runs/run1-final.json', 'mode': run['mode'], 'inputHashes': run['inputHashes'], 'inputHashesVerifiedNow': True,
       'fontFiles': fonts, 'fontLock': str(FL / 'fonts-manifest.json'), 'fontMapping': 'CSS 400 -> SourceHanSansCN-Regular.otf; CSS 600 -> SourceHanSansCN-Medium.otf (usWeightClass 500, decision §10.2); font-synthesis:none',
       'selftest': {'file': 'selftest-negative-controls.json', 'pass': st['pass'], 'checks': len(st['res']['checks']), 'checksTrue': sum(1 for v in st['res']['checks'].values() if v), 'sensitivityAllExpectationsMet': st['sensitivityAllExpectationsMet'],
                    'controls600': {k: st['res']['checks'][k] for k in ('w6_fixture_600_uses_Medium', 'w6_negative_wrongFace_reported', 'loadedCheck_negative_missingFace_fails')}},
       'pages': pages, 'counts': {'pages': len(pages), 'gatingPass': sum(p['gatingPass'] for p in pages), 'fontFaceMismatchPages': sum(p['fontUseProof']['fontFaceMismatchGlyphRuns'] > 0 for p in pages), 'nonSourceHanPages': sum(p['fontUseProof']['nonSourceHanRuns'] > 0 for p in pages)},
       'proposalImages': props, 'proposalBrowserVersions': sorted({v['browser'] for v in PRR.values()}), 'proposalRenderer': 'proposals/render-proposals.mjs (chromium.launch({headless:true}), deviceScaleFactor 1)',
       'proposalsSuperseded': 'proposals-run-all.json de-measure block is superseded by proposals-run-de.json (run1 measured before SHSCN was requested; see ps-log NOTE). d/e PNGs come from the de/e runs.',
       'notReRendered': 'other b10/b11 pages are not re-rendered (scene code outside exp04() unchanged). The 2 PENDING pages and A-01-ROUTE-1280-125-day were re-rendered in run1-final as controls and are byte-identical to B11.'}
(O / 'render-manifest.json').write_text(json.dumps(man, ensure_ascii=False, indent=1))
print(json.dumps(man['counts']), json.dumps(man['selftest']['controls600']), len(props), [ (p['id'], p['fontUseProof']['glyphTallyByCssWeight'], (p['b11SamePage'] or {}).get('byteIdentical')) for p in pages])
