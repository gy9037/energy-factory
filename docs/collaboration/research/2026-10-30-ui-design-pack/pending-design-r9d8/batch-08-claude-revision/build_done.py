# b08: write done.json with sha256 of every artifact (writes only inside O)
import json,hashlib,pathlib,datetime
O=pathlib.Path(__file__).resolve().parent;sha=lambda p:hashlib.sha256((O/p).read_bytes()).hexdigest()
m=json.loads((O/'render-manifest.json').read_text())
arts=['acceptance.json','CHANGES.md','report.md','scene.html','scene.js','scene.css','inputs.json','prepare.py','render.mjs','pslog.sh','build_manifest.py','build_done.py','check-r02-b07rule.mjs','render-manifest.json','render-manifest-all22.json','render-manifest-route4.json','render-manifest-default3.json','selftest-negative-controls.json','selftest-r02-b07rule-sensitivity.json','b07-source-hashes.txt','ps-log.txt']
pages=[{'id':e['id'],'png':e['png'],'sha256':e['sha256'],'measurements':e['measurements'],'measurementsSHA256':e['measurementsSHA256'],'gatingPass':e['gatingPass'],'knownNoise':e.get('knownNoise'),'errors':e['errors'],'extraPngs':[{'png':x['png'],'sha256':x['sha256']} for x in e['extraPngs']],'source':e['source'],'viewed':True} for e in m['entries']]
carried=[{'id':e['id'],'png':e['png'],'sha256':e['sha256'],'measurementsSHA256':e['measurementsSHA256'],'source':'carried unchanged from batch-07','viewed':('FILTERSCROLL' not in e['id']),'viewNote':'FILTERSCROLL exempt from viewing per dispatch (carried as comparison evidence)' if 'FILTERSCROLL' in e['id'] else 'viewed with Read'} for e in m['carriedEntries']]
d={'status':'review','version':'R9d8-b08-20261108-v1',
 'candidateStatus':'review-candidate; not self-approved; 32 geometry FAIL NOT claimed resolved; not for product integration before independent review + coordinator limited re-check',
 'role':'R9d8 batch-08 continuation design executor (new session; continues batch-07 c27b5afc work, no --resume); not implementer/reviewer/coordinator',
 'session':'see launch.json session_requested (0828ed89-81ba-410c-9abf-18db470cd4c7); model name not self-reported',
 'finishedAt':datetime.datetime.now(datetime.timezone.utc).strftime('%Y-%m-%dT%H:%M:%SZ'),
 'absoluteRoot':str(O),
 'inputs':{'decision':'R/decisions/2026-11-08-r9g14-followups-offscreen-render.md §6 §7 sha256 476f68a9bc03bc960ddc044bb9701e2b9cde63347e0357d3105b77bc12f7b16e','review':'R/research/2026-11-08-r9d8-batch07-independent-review/review.json sha256 e6657a578f474792afb947ccd2ab75fe8cfbe820e7c9891478010abec780c8e2','summary':'…/summary.md sha256 2a94619b6c7351f98dcd4c8c91c5a876c1ff52a27d45e50f465aed0c84897752','b07':'batch-07-claude-revision (report sha256 5027bc04…, done sha256 ede5f983…; unchanged, verified against b07-source-hashes.txt at end)'},
 'items':{
  '1_dev_viewport':'kept current scheme; FILTERSCROLL 4 + 1920 current 2 carried unchanged from B7 with hashes (carried-from-b07.json)',
  '2_arrow_rule':'B7 rule kept; deviation from R9d3.md:66 18px documented (report §1.2)',
  '3_repair_label_rest':'R9d4.md:120 body role UI150 18/28, UI125 16/24; fits (alert bottom 344/311 vs row bottom 325.5/297); verified',
  '4_income_total':'R9d4.md:124 key amount UI100 16/24; row 21->24, state row 58->60, card 88 unchanged; verified',
  '5_whole_line_rule':'kept; wording corrected: 1280@125 first screen 18 vs B6 19 (B6 showed 0 秒 of the 剩余寿命 row); verified',
  '6_b4_group_spacing':'reasonGap 6 (R9d3.md:53/R9d4.md:42), groupGap 16 (=2x8, >12 R9d4.md:32); geometry unchanged; value pending review',
  '7_main_route_125_150':'4 pages A-01-ROUTE-1280-{125,150}-{day,night}, gating 4/4, arrows no node overlap; verified',
  '8_1920_dev_type':'NOT done (limitation kept, must apply R9d4.md:128 before a formal 1920 DEV proposal)',
  'R02':'implementation changed (content-sized test) + 2 negative controls; sensitivity proven with B7 rule (FAIL)',
  'R03':'console file: URL notice -> knownNoise (1/page), errors 0, not gating',
  'R04':'card rows wrap/grow (min-height); LAY PNGs byte-identical to B7; long-name fixture not rendered (inference)',
  'R05':'occlusion sample clipped to visible ink; DEV frame reachability over all text nodes line rects; residual limits in report §2'},
 'renders':{'nodeRuns':5,'detail':['selftest PASS 13/13','r02 sensitivity check (B7 rule) expected FAIL exit 4','run1-default3 3/3','run2-all22 22/22','run3-route4 4/4'],'notStarted':'one attempt with zsh `timeout` (command not found, exit 127) - node never started','retriesAfterFailure':0,'prepareRuns':2,
  'browserVersion':m['browserVersion'],'renderedPages':len(pages),'gatingPass':sum(p['gatingPass'] for p in pages),'carriedPages':len(carried)},
 'allPngsViewed':{'rendered26':True,'domScrollFramesNonFirst12':True,'carried1920current2':True,'carriedFilterscroll4':'not viewed (exempt per dispatch; carried unchanged)','note':'3 of 26 viewed as run1 files with identical hash to final (cmp)'},
 'writesOutsideO':'none (no /tmp writes; B7 verified unchanged against b07-source-hashes.txt)',
 'processes':'no headless_shell/ms-playwright residue in any snapshot; foreign Godot --headless pid 61381 (art-p2-r2 tools, /tmp/r9g14b4-rt) seen, not started/touched by this session (inferred R9g14 batch-4)',
 'commitOrPR':'none',
 'artifacts':[{'path':a,'sha256':sha(a)} for a in arts if a not in ('build_done.py',)]+[{'path':'build_done.py','sha256':sha('build_done.py')}],
 'finalPages':pages,'carriedPages':carried,
 'notDone':['1920 DEV type scale R9d4.md:128 (decision §7(b)8) - kept as limitation','32 geometry FAIL, C2-DEV-SHARED-ACTION, C2-OPS-MONEY-VISIBILITY untouched','600 weight still rendered as 400 (font gate open)','A-01-ROUTE context areas (top bar internals at 100% sizes, tool buttons 14px) are not design proposals','main path state word 正常 vs R9d4.md:51 健康 - pending PM','1px card-border coordinate convention (children relative to padding box) - pending review','long building name wrap fixture not rendered (R04)','sprite occlusion / nested clip / placeholder negative controls not done','not Godot output; Windows/licensing/release font gates not closed'],
 'notes':'done.json does not hash itself; ps-log.txt hash taken at write time (final-check snapshot appended before)'}
(O/'done.json').write_text(json.dumps(d,ensure_ascii=False,indent=1)+'\n');print('ok',len(pages),len(carried))
