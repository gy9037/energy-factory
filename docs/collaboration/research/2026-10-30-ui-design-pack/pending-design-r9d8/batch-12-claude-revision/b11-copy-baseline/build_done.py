# b11: done.json (status review). Hashes every artifact in O except the harness transcript files; writes only inside O.
import json, hashlib, pathlib, datetime
O = pathlib.Path(__file__).resolve().parent
sha = lambda p: hashlib.sha256(p.read_bytes()).hexdigest()
skip = {'claude-output.jsonl', 'claude.stderr', 'done.json'}
arts = [{'path': str(p.relative_to(O)), 'sha256': sha(p), 'bytes': p.stat().st_size} for p in sorted(O.rglob('*')) if p.is_file() and p.name not in skip]
man = json.loads((O / 'render-manifest.json').read_text())
viewed = [f'pages/{p["id"]}/mockup.png' for p in man['pages']] + [f'exp04/{n}' for n in ('sheet-1280-100-day.png', 'sheet-1920-100-day.png', 'sheet-125-150-day.png')]
done = {
 'status': 'review', 'candidateStatus': 'review-candidate (not self-approved; 32 geometry FAIL not claimed resolved)', 'version': 'R9d8-b11-20261109-v1',
 'role': 'R9d8 continuation design executor (batch-11), new Claude session, model claude-opus-5-5; not product implementer / re-verifier / reviewer / coordinator',
 'session': '78f1af1c-21f5-4792-af27-9cf5e9c0e8ef (launch.json session_requested; not independently verified)',
 'finishedAt': datetime.datetime.now(datetime.timezone.utc).strftime('%Y-%m-%dT%H:%M:%SZ'), 'absoluteRoot': str(O),
 'items': {
  '1_600_role_sync': {'result': 'done', 'change': 'scene.js pending() line 126: 100% overview values 400 -> 600 (Medium); labels 400; wallet amount and game name stay 400; no other 600 role changed; no conflicting position found',
                      'rerendered': ['A-INCOME-PENDING-1280-100-night-guide-off', 'A-INCOME-PENDING-1280-100-night-guide-on'], 'control': 'A-01-ROUTE-1280-125-day byte-identical to b10',
                      'selftest': '20/20 PASS incl. w6_fixture_600_uses_Medium, w6_negative_wrongFace_reported, loadedCheck_negative_missingFace_fails (V10 R03)',
                      'widthImpact': 'weight-impact-b10-b11.json: widths +0.235 / 0 / +0.203 px; left and right slack compared separately; 0 wraps, 0 rect changes, 0 one-sided texts, gating and reported counts unchanged', 'mark': 'verified'},
  '2_exp04_design_comparison': {'result': 'done (review-candidate)', 'diffTable': 'exp04/exp04-diff.json (17 items; V5E a-h all still present in P7)', 'candidates': 'exp04/candidate-{1280,1920}-{100,125,150}-day.png = pages/EXP-04-*/mockup.png',
                                'userDecisions': ['EXP-b2', 'EXP-d2', 'EXP-g2'], 'productTowardDesign': ['EXP-j', 'EXP-k', 'EXP-m'], 'dialogSizeSuggestion': 'keep R9d4 §5 six-combination values (product already matches); content-fit alternative listed as EXP-g2',
                                'mark': 'rule/source lines verified; role assignments for i/j/m and some colours inferred'}},
 'renders': {'browserRuns': 10, 'failedRuns': 2, 'gatingFailedRenders': 1, 'details': ['selftest1 exit0 20/20', 'run1-pending3 3/3', 'run2-exp6 0/6 (head/foot into border + background-under-mask counted; fixed)', 'run3-exp6 6/6 (seams, missing guide; fixed)', 'run4-exp6 6/6 (seams; fixed)', 'run5-exp6 6/6', 'sheet attempt1 FAIL (about:blank file: images)', 'sheet retry2 FAIL (root depth)', 'sheet retry3 OK', 'run6-final 9/9 (final manifest source; PNGs byte-identical to run1/run5)'],
             'syntaxChecksWithPs': 4, 'nodeCallsWithoutPs': 4, 'nodeCallsWithoutPsNote': "3 x 'node --check' before the first snapshot and 1 x 'node -e' path check between sheet attempts 2 and 3; no browser; recorded in ps-log.txt"},
 'renderedPagesFinal': man['counts']['pages'], 'gatingPassFinal': man['counts']['gatingPass'], 'browserVersion': man['browserVersion'],
 'allNewPngsViewed': True, 'viewedPngs': viewed, 'viewedCount': len(viewed), 'viewedNote': 'exp04/candidate-*.png are byte copies of pages/EXP-04-*/mockup.png; intermediate run2-run5 renders were also viewed; run6-final PNGs are byte-identical to the viewed ones',
 'fontFiles': man['fontFiles'], 'fontProof': {'pagesWithMismatch': man['counts']['fontFaceMismatchPages'], 'pagesWithNonSourceHan': man['counts']['nonSourceHanPages']},
 'inputHashes': man['inputHashes'], 'writesOutsideO': 'none', 'b10Unchanged': True, 'b10UnchangedEvidence': 'b10-source-hashes.txt (255 files) re-hashed and diffed at end: identical',
 'processes': 'no headless_shell / ms-playwright residue and no Godot process in any ps snapshot', 'commitOrPR': 'none',
 'notDone': ['1920 main-interface background not in the design system: EXP-04 1920 variants render the modal over an empty masked canvas',
             'EXP-04 double-condition state (R9d4.md:178), night variants, EXP-g2 alternative sizes not rendered',
             'three user decisions pending (EXP-b2, EXP-d2, EXP-g2); EXP-j/k/m product-toward-design proposals need PM acceptance',
             'Chromium composite, not Godot output; glyph widths/feel need product-side measurement',
             '32 geometry FAIL, C2-DEV-SHARED-ACTION, C2-OPS-MONEY-VISIBILITY, 1920 DEV font size not addressed',
             'other 31 b10 pages not re-rendered (scene code unchanged; one control byte-identical)'],
 'artifacts': arts}
(O / 'done.json').write_text(json.dumps(done, ensure_ascii=False, indent=1))
print(len(arts), 'artifacts;', done['viewedCount'], 'viewed')
