# b10: merge all22 + route4+fixture2 + compare6 manifests (all 34 pages re-rendered with Source Han Sans CN; nothing carried),
# re-hash every PNG/measurements file, verify O/fonts against the FL font lock, collect per-page font-use proof. Writes only inside O.
import json, hashlib, pathlib, datetime
O = pathlib.Path(__file__).resolve().parent; B9 = O.parent / 'batch-09-claude-revision'
FL = O.parents[3] / 'research/2026-11-09-font-lock-source-han-sans'
sha = lambda p: hashlib.sha256(pathlib.Path(p).read_bytes()).hexdigest()
runs = {k: json.loads((O / f'render-manifest-{k}.json').read_text()) for k in ['all22', 'route4+fixture2', 'compare6']}
ih = runs['all22']['inputHashes']
assert all(r['inputHashes'] == ih for r in runs.values()), 'input hashes differ between runs'
# font lock check
flm = json.loads((FL / 'fonts-manifest.json').read_text())
lock = {pathlib.Path(f['path']).name: f['sha256'] for f in flm['files']}
fonts = []
for n in ['SourceHanSansCN-Regular.otf', 'SourceHanSansCN-Medium.otf', 'LICENSE.txt']:
    h = sha(O / 'fonts' / n); fonts.append({'file': 'fonts/' + n, 'sha256': h, 'bytes': (O / 'fonts' / n).stat().st_size, 'fontLockSha256': lock[n], 'matchesFontLock': h == lock[n]})
assert all(f['matchesFontLock'] for f in fonts)
assert ih['fonts/SourceHanSansCN-Regular.otf'] == fonts[0]['sha256'] and ih['fonts/SourceHanSansCN-Medium.otf'] == fonts[1]['sha256']
b9m = json.loads((B9 / 'render-manifest.json').read_text())
b9png = {e['id']: e['sha256'] for e in b9m['entries'] + b9m.get('carriedEntries', [])}
mism = []; entries = []; fontProof = []
for mode, r in runs.items():
    for e in r['entries']:
        for k, p in [('sha256', e['png']), ('measurementsSHA256', e['measurements'])]:
            if sha(O / p) != e[k]: mism.append(p)
        for x in e['extraPngs']:
            if sha(O / x['png']) != x['sha256']: mism.append(x['png'])
        e['source'] = f'b10 rendered ({mode})'
        e['pngVsB09'] = 'NEW' if e['id'] not in b9png else ('byte-identical to b09' if b9png[e['id']] == e['sha256'] else 'changed vs b09')
        mm = json.loads((O / e['measurements']).read_text()); pf = mm['platformFonts']; fe = mm['fontLoadEvidence']
        fontProof.append({'id': e['id'], 'documentFontsStatus': fe['status'], 'faces': fe['faces'], 'check400': fe['check400'], 'check600': fe['check600'], 'bodyFontFamily': fe['bodyFamily'], 'fontSynthesis': fe['bodySynthesis'],
                          'textNodesChecked': pf['nodes'], 'glyphTallyByCssWeight': pf['glyphTallyByCssWeight'], 'fontFaceMismatchRuns': len(pf['fontFaceMismatch']), 'nonSourceHanRuns': len(pf['nonSourceHan']),
                          'pingFangGlyphs': sum(v for k, v in pf['faceGlyphTally'].items() if 'PingFang' in k)})
        entries.append(e)
m = {'version': 'R9d8-b10-20261109-v1', 'status': 'review-candidate', 'engineRun': False, 'visibleGUI': False, 'renderer': runs['all22']['renderer'], 'browserVersion': runs['all22']['browserVersion'], 'deviceScaleFactor': 1,
     'font': runs['all22']['font'], 'fontFiles': fonts, 'fontLock': str(FL / 'fonts-manifest.json'),
     'fontUseProofMethod': 'per page: document.fonts faces (SHSCN 400/600 status loaded) + document.fonts.check; per text node: CDP CSS.getPlatformFontsForNode, every glyph run must be SourceHanSansCN-Regular (CSS weight 400) or SourceHanSansCN-Medium (CSS weight 600); gating key fontFaceMismatchGlyphRuns + sourceHanFacesNotLoaded',
     'fontUseProof': fontProof, 'inputHashes': ih, 'runs': {k: r['run'] for k, r in runs.items()}, 'detectorRule': 'b09 (unchanged in b10)', 'generatedAt': datetime.datetime.now(datetime.timezone.utc).isoformat(),
     'counts': {'renderedB10': len(entries), 'carried': 0, 'gatingPass': sum(e['gatingPass'] for e in entries), 'pngChangedVsB09': sum(e['pngVsB09'] == 'changed vs b09' for e in entries), 'pngByteIdenticalToB09': sum(e['pngVsB09'] == 'byte-identical to b09' for e in entries),
                'extraScrollFramesNonFirst': sum(max(0, len(e['extraPngs']) - 1) for e in entries), 'pagesWithFontFaceMismatch': sum(p['fontFaceMismatchRuns'] > 0 for p in fontProof), 'pagesWithPingFang': sum(p['pingFangGlyphs'] > 0 for p in fontProof),
                'knownNoiseConsoleErrorsPerPage': sorted({e.get('knownNoise') for e in entries}), 'nonNoiseErrors': sum(e['errors'] for e in entries)},
     'hashMismatches': mism, 'entries': entries}
(O / 'render-manifest.json').write_text(json.dumps(m, ensure_ascii=False, indent=1) + '\n')
print(json.dumps(m['counts']), 'mismatches', mism, 'browser', m['browserVersion'])
