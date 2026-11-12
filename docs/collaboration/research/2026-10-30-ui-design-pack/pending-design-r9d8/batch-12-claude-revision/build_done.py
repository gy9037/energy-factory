# b12: done.json (status review). Hashes every artifact in O except harness files; writes only inside O.
import json, hashlib, pathlib, datetime, subprocess
O = pathlib.Path(__file__).resolve().parent
sha = lambda p: hashlib.sha256(p.read_bytes()).hexdigest()
HARNESS = {'claude-output.jsonl', 'claude.stderr', 'launch.json', 'session-requested.txt', 'prompt.txt', 'done.json', 'exit.json'}
files = sorted(p for p in O.rglob('*') if p.is_file() and p.name not in HARNESS and '__pycache__' not in p.parts)
man = json.loads((O / 'render-manifest.json').read_text())
newPngs = [p['png'] for p in man['pages']] + [p['png'] for p in man['proposalImages']]
done = {'status': 'review', 'candidateStatus': 'review-candidate (not self-approved; 32 geometry FAIL not claimed resolved)', 'version': 'R9d8-b12-20261110-v1',
 'session': 'd67c5b15-7c98-4b45-9e1a-1366eaf269a1 (launch.json session_requested; not independently verified in-session)', 'model': 'claude-opus-5-5',
 'finishedAt': datetime.datetime.now().astimezone().isoformat(timespec='seconds'),
 'items': {
  '1_exp04_revert_s13': {'result': 'done (review-candidate)', 'pages': [p['png'] for p in man['pages'] if p['id'].startswith('EXP-04')], 'diffVsB11': 'exp04-b11-b12-diff.json',
     'summary': 'EXP-m status body+2 600; EXP-k reason #ff8a7a with coin icon; EXP-g2 statusBarOverlap measured (1280@150 = 8px); b2/d2/j unchanged (already per §13); rects/gating/glyph tallies identical to B11; V11 R04/R05 corrected, R06 to PM, R07/R08 documented'},
  '2_proposals': {'result': 'done (review-candidate; user/PM decision needed)', 'files': [f'proposals/{k}/proposal.json' for k in 'abcde'], 'recommendations': {'a': 'A1', 'b': 'B1', 'c': 'C1', 'd': 'D2', 'e': 'E2'}},
  '3_user_decision_list': {'result': 'done', 'where': 'report.md 末节“需用户决定”（5 条）'}},
 'renders': {'browserRuns': 7, 'crashes': 0, 'partiallyInvalidRunsRedone': 2, 'notStarted': 1,
   'details': ['selftest attempt0: shell timeout missing, exit 127, node not started', 'selftest1 20/20 PASS', 'run1-final 9/9 gatingPass, 3 controls byte-identical to B11',
               'proposals all: a/b/c ok; d/e measurement invalid (font not yet requested) -> redone', 'proposals c: whole-row clipping fix, 8 PNG', 'proposals e: width search invalid (same font issue), 2 PNG deleted',
               'proposals de: 120 measurements + 3 PNG', 'proposals e: widths 900/889, 2 PNG'], 'retryLimitExceeded': False},
 'allNewPngsViewed': True, 'viewedPngs': newPngs, 'viewedCount': len(newPngs),
 'fontProof': 'EXP/control pages: only Regular/Medium, mismatch 0; proposals: only Regular/Medium; d/e 5 PNGs have 1 counted mismatch each from the off-screen preload node (CDP attributes the child span 600 glyph to the 400 parent) - not visible text',
 'b11Unchanged': True, 'b11HashCheck': 'b11-source-hashes.txt vs b11-source-hashes-end.txt: identical (175 files)',
 'writesOutsideO': 'none', 'tmpUsed': False, 'git': 'none (no commit / PR)',
 'notDone': ['Godot measurement of every proposal (Chromium only; product probes needed for D2 H02 alt and E2)', 'scene.js / render.mjs header comments still say b11 (left unchanged after the final run to keep input hashes; version is in render.mjs VERSION and inputs.json)',
             'EXP-04 dual-condition state, night variants, 1920 global type scale, 32 geometry FAIL, D8 §6-6 legacy items: out of scope',
             'PM confirmations: R06 title pack id; §13.5 colour wording (#efb5a6 -> #ff8a7a)'],
 'artifacts': [{'path': str(p.relative_to(O)), 'sha256': sha(p)} for p in files]}
(O / 'done.json').write_text(json.dumps(done, ensure_ascii=False, indent=1))
print(len(files), done['viewedCount'])
