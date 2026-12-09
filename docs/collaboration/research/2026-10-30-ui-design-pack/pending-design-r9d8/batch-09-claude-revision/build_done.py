# b09: write done.json (sha256 of every deliverable). Writes only inside O.
import json,hashlib,pathlib,datetime
O=pathlib.Path(__file__).resolve().parent
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
man=json.loads((O/'render-manifest.json').read_text())
skip={'claude-output.jsonl','claude.stderr','done.json'}
arts={str(p.relative_to(O)):sha(p) for p in sorted(O.rglob('*')) if p.is_file() and p.name not in skip and 'runs/' not in str(p.relative_to(O)) and 'b08-copy-baseline' not in str(p.relative_to(O))}
newpng=[e['png'] for e in man['entries']]+[x['png'] for e in man['entries'] for x in e['extraPngs'] if not x['png'].endswith('scroll-0-top0.png')]
d={'status':'review','candidateStatus':'review-candidate (not self-approved; 32 geometry FAIL not claimed resolved)','version':'R9d8-b09-20261109-v1',
 'role':'R9d8 continuation design executor (batch-09), new Claude session','session':'6ad72355-d5a5-484d-bfea-dc7bde33718b (launch.json session_requested)',
 'finishedAt':datetime.datetime.now(datetime.timezone.utc).strftime('%Y-%m-%dT%H:%M:%SZ'),'absoluteRoot':str(O),
 'items':{
  '1_state_word_healthy':{'result':'done','changes':['scene.js:69 route() default states 正常->健康 (main 100%, PENDING 2 pages)','scene.js:146 mainHi route(...,健康,mainhi) (ROUTE 4 pages)'],'unchanged':'LAY draft 齐全 (R9d4.md:110); DEV device states; 零级健康估算 copy','mark':'verified'},
  '2_border_convention':{'result':'done','convention':'card rect = outer box incl. 1px border; spec offsets from outer edge; W = outer width; CSS = spec - 1','evidence':'inset-evidence.json (24 pages, |left-right| <= 0.016 px = 1/64 LayoutUnit; b08 was 9/7 outer)','mark':'implementation verified; choice of outer-box convention = needs review'},
  '3_long_name_large_amount_fixture':{'result':'done','pages':['pages/LAY-01-1280-150-night-U3-fixture-long','pages/LAY-01-1280-150-day-U3-fixture-long'],'evidence':'name 3 lines, footprint wrapped to new row, card [21,261,255,150] contained, gatingPass','mark':'verified (UI150 draft palette only)'},
  '4_R01_detector_blind_spot':{'result':'done','control':'fixedItemWiderThanContainer','sensitivity':'selftest-rule-sensitivity.json (b09 T, b08 F, b07 T, noskip F)','otherChecksUnchanged':True,'mark':'verified'},
  '5_R03_citations':{'result':'done','fixes':['R9d4.md:24 -> :15','R9d4.md:38 -> :36','R9d4.md:22-36 -> :19-20 (+ :15, :32, :36)'],'mark':'verified against source text'},
  '6_R04_discriminating_control':{'result':'done','control':'contentSizedFlexItem_overflowContainer (noskip F, others T); noFalsePositive labelled false-positive guard only','mark':'verified'}},
 'renders':{'nodeBrowserRuns':5,'details':['selftest1 exit 4 (designer expectation error for noskip; detector unchanged)','selftest2 exit 0 PASS 15/15, matrix all met','run1-default3 3/3','run2-all22 22/22','run3-route4-fixture2 6/6'],'nodeSyntaxChecksWithoutBrowser':2,'syntaxChecksPsNote':'2 node syntax checks ran without before-snapshot; disclosed in ps-log.txt','retries':'selftest re-run once after correcting expectation only'},
 'renderedPages':len(man['entries']),'gatingPass':man['counts']['gatingPassRendered'],'pngByteIdenticalToB08':[e['id'] for e in man['entries'] if e['pngVsB08']=='byte-identical to b08'],
 'allNewPngsViewed':True,'viewedPngs':newpng,'viewedCount':len(newpng),
 'carriedPages':[{'id':e['id'],'png':e['png'],'sha256':e['sha256'],'from':'batch-08 (originally batch-07)','viewedThisBatch':False} for e in man['carriedEntries']],
 'browserVersion':man['browserVersion'],'font':man['font'],'inputHashes':man['inputHashes'],
 'writesOutsideO':'none','b08Unchanged':'verified (b08-source-hashes.txt re-diffed at end)','processes':'chrom hits = user Google Chrome / WPS only; 0 headless_shell/ms-playwright residue. final-check (01:28:47Z, after all renders) shows Godot --headless pid 84306 (--path /tmp/r9g14b5-rt, ft10_12slot_runner.gd) not started by this session, inferred R9g14 batch-5; not touched. Absent from all earlier snapshots.','commitOrPR':'none',
 'notDone':['1920 DEV type scale R9d4.md:128 - kept as limitation','600 weight rendered as 400 (font gate open)','32 geometry FAIL, C2-DEV-SHARED-ACTION, C2-OPS-MONEY-VISIBILITY untouched',
  'outer-box vs padding-box convention choice pending review/PM','long-name fixture covers draft palette only; draft-first header / main cards long names are R9d4.md:106 needs-PM','carried 6 comparison pages not re-measured with b09 detector',
  'sprite occlusion / nested clip / placeholder negative controls not done','A-01-ROUTE context areas are not design proposals','not Godot output; Windows/licensing/release font gates not closed'],
 'artifacts':arts}
(O/'done.json').write_text(json.dumps(d,ensure_ascii=False,indent=1)+'\n')
print(len(arts),'artifacts;',len(newpng),'viewed pngs')
