# b10: writes done.json (artifacts with sha256, render counts, viewed PNGs). Writes only inside O.
import json, hashlib, pathlib, datetime
O = pathlib.Path(__file__).resolve().parent
sha = lambda p: hashlib.sha256(p.read_bytes()).hexdigest()
m = json.loads((O / 'render-manifest.json').read_text())
mock = [e['png'] for e in m['entries']]
frames = [x['png'] for e in m['entries'] for x in e['extraPngs'] if not x['png'].endswith('scroll-0-top0.png')]
crops = sorted(str(p.relative_to(O)) for p in (O / 'hierarchy-600').glob('*.png'))
skip = {'claude-output.jsonl', 'claude.stderr', 'done.json'}
arts = {}
for p in sorted(O.rglob('*')):
    if p.is_file() and p.name not in skip and 'runs' not in p.relative_to(O).parts[:1]:
        arts[str(p.relative_to(O))] = sha(p)
d = {'status': 'review', 'candidateStatus': 'review-candidate (not self-approved; 32 geometry FAIL not claimed resolved)', 'version': 'R9d8-b10-20261109-v1',
     'role': 'R9d8 continuation design executor (batch-10 font revision), new Claude session, model claude-opus-5-5',
     'session': '4e785d1f-6653-4eeb-ba3f-d1295c3262d6 (launch.json session_requested; not independently verified)',
     'finishedAt': datetime.datetime.now(datetime.timezone.utc).strftime('%Y-%m-%dT%H:%M:%SZ'), 'absoluteRoot': str(O),
     'items': {
         '1_font_source_han_sans': {'result': 'done', 'mapping': 'CSS 400 -> SourceHanSansCN-Regular.otf; CSS 600 -> SourceHanSansCN-Medium.otf (usWeightClass 500, descriptor 600); font-synthesis:none; no PingFang',
                                    'fontHashesMatchFontLock': all(f['matchesFontLock'] for f in m['fontFiles']), 'pagesUsingOnlySourceHan': sum(p['fontFaceMismatchRuns'] == 0 and p['nonSourceHanRuns'] == 0 and p['pingFangGlyphs'] == 0 for p in m['fontUseProof']), 'pages': len(m['fontUseProof']),
                                    'mark': 'verified; some 600-role assignments inferred (report §1.2)'},
         '2_ballot_x': {'result': 'no occurrence of U+2717 in design source; nothing to change (selftest fallback control now uses U+2717)', 'mark': 'verified'},
         '3_rerender': {'result': 'done', 'pages': m['counts']['renderedB10'], 'gatingPass': m['counts']['gatingPass'], 'selftest': '17/17 PASS, sensitivity matrix met', 'mark': 'verified'},
         '4_font_width_impact': {'result': 'done', 'wrapsChanged': 0, 'rectsMoved': 0, 'newOverflow': 0, 'devFirstScreenChanged': 0, 'fixesMade': 0, 'needsDesignDecision': [], 'evidence': ['font-width-impact.json', 'row-gap-changes.json', 'right-slack-min.json'], 'mark': 'verified'},
         '5_medium_600_hierarchy': {'result': 'judgement written (report §5), not an approval', 'evidence': crops, 'mark': 'inferred / needs review'},
         '6_card_border_convention': {'result': 'unchanged (decision §10.4)', 'mark': 'verified'}},
     'renders': {'nodeBrowserRuns': 5, 'details': ['selftest1 exit 0 PASS 17/17', 'run1-all22 22/22', 'run2-route4-fixture2 6/6', 'run3-compare6 6/6', 'crop-sheet 7 crops'], 'nodeSyntaxChecksWithoutBrowser': 1, 'failures': 0, 'retries': 0},
     'renderedPages': m['counts']['renderedB10'], 'gatingPass': m['counts']['gatingPass'], 'carriedPages': 0, 'browserVersion': m['browserVersion'],
     'allNewPngsViewed': True, 'viewedPngs': mock + frames + crops, 'viewedCount': len(mock) + len(frames) + len(crops),
     'notViewedNote': 'scroll-0-top0.png in DEV pages are byte copies of mockup.png',
     'fontFiles': m['fontFiles'], 'inputHashes': m['inputHashes'],
     'writesOutsideO': 'none', 'b09Unchanged': True, 'b09UnchangedEvidence': 'b09-source-hashes.txt re-hashed and diffed at end: identical',
     'processes': 'no headless_shell/ms-playwright residue in ps-log; foreign Godot --headless processes (/tmp/r9g14b6-rt, pids 32892, 50857-50860) present, not started or touched by this session (inferred R9g14 batch 6)',
     'commitOrPR': 'none',
     'notDone': ['1920 DEV font size (R9d4.md:128) kept as limitation', '32 geometry FAIL, C2-DEV-SHARED-ACTION, C2-OPS-MONEY-VISIBILITY not addressed', 'Godot output glyphs may differ from Chromium (not measured)',
                 'inferred 600-role assignments and 400 kept for top-bar wallet / 100% overview values need review', 'B09 review info items R02-R04 not in scope'],
     'artifacts': arts}
(O / 'done.json').write_text(json.dumps(d, ensure_ascii=False, indent=1) + '\n')
print('viewed', d['viewedCount'], 'artifacts', len(arts), 'sourceHanPages', d['items']['1_font_source_han_sans']['pagesUsingOnlySourceHan'])
