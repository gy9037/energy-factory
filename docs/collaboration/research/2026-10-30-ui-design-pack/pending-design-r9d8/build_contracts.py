from pathlib import Path
import json, hashlib, struct, datetime, html, os
R=Path(__file__).resolve().parents[3]
D=R/'research/2026-10-30-ui-design-pack'
O=Path(__file__).resolve().parent
VERSION='R9d8-contracts-20261105-v1'
TASK=R/'tasks/UI-IMPL-R3-R9d8-PENDING-DESIGN-COVERAGE.md'
now=lambda: datetime.datetime.now(datetime.timezone.utc).isoformat()
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def write(p,obj):
 p=Path(p);p.parent.mkdir(parents=True,exist_ok=True);p.write_text(json.dumps(obj,ensure_ascii=False,indent=2)+'\n')
def rel(p): return str(Path(p).relative_to(R))
source_paths={
 'R9d':D/'r9-design-decisions.md','R9d2':D/'r9-design-addendum.md',
 'R9d3':D/'r9-design-precheck-response.md','R9d4':D/'r9-design-a3-response.md',
 'R9d5':D/'r9d5-decision-evidence.md','HANDOFF':D/'HANDOFF.md',
 'AUTHORING':D/'_authoring/data.json','INCOME_QA':D/'_authoring/income-text-verification.json',
 'A3_PLAN':D/'a3-visual-acceptance-plan.md',
 'GAP_AUDIT':R/'research/2026-11-05-r9g6-design-reference-gap-audit.md',
 'GAP_MAP':R/'research/2026-11-05-r9g6-design-reference-gap-evidence/all-192-reference-map.json',
 'A3_CURRENT':D/'acceptance-final-evidence/a3a/r9g6/main-192.json',
 'DECISION_1102':R/'decisions/2026-11-02-r9-f01-copy-and-1280-fields.md',
 'DECISION_1103':R/'decisions/2026-11-03-r9g2-cover-and-600font.md'}
A=json.loads(source_paths['AUTHORING'].read_text()); pages={p['id']:p for p in A['pages']}
M=json.loads(source_paths['GAP_MAP'].read_text()); CURRENT=json.loads(source_paths['A3_CURRENT'].read_text())
def citation(k,section,needle=None):
 p=source_paths[k];lines=p.read_text().splitlines(); n=next((i+1 for i,l in enumerate(lines) if needle and needle in l),None)
 return {'source':k,'path':rel(p),'sha256':sha(p),'section':section,'line':n}
def image_ref(pid,w,s,t,role):
 p=pages[pid];v=next(v for v in p['variants'] if v['width']==w and v['scale']==s and v['theme']==t)
 f=D/v['file'];b=f.read_bytes();assert b[:8]==b'\x89PNG\r\n\x1a\n';size=list(struct.unpack('>II',b[16:24]));assert size==[w,v['height']]
 return {'page':pid,'variant':v.get('id'),'path':rel(f),'sha256':sha(f),'size':size,'scale':s,'theme':t,'role':role,'wholeTargetReference':False}
def base(m):
 c=CURRENT[m['index']];assert c['record']['page']==m['page']
 return {'version':VERSION,'createdAt':now(),'status':'review','kind':'component-design-contract-not-full-page-PNG',
 'a3Index':m['index'],'page':m['page'],'window':[int(v) for v in m['window'].split('x')],
 'uiScale':m['scale'],'theme':m['theme'],'existingExactPNG':m['index_exact'],
 'wholePageReferenceComplete':False,'independentContractAcceptance':'pending','a3ResultUnchanged':c['result'],
 'auditSnapshotResult':m['snapshot_result'],'a3Evidence':{'path':rel(source_paths['A3_CURRENT']),'sha256':sha(source_paths['A3_CURRENT']),
 'index':m['index'],'actualImageSHA256':c.get('actual_sha256'),'geometryUsedForDesign':False,'imageViewed':False},
 'productRuntimeVerifiedByThisTask':False,'userVisualApprovedTerrain':False,'userVisualApprovedG1':False,
 'sources':[],'parents':[],'componentRules':{},'uncovered':[],
 'acceptanceBoundary':'非设计者先审合同与继承适用性；统筹限定复核后供原A3使用。不得据本合同将PARTIAL/FAIL改PASS；布局、元素、样式、无裁切、中文语义、首屏动作六轴精确标准不变。'}
def shell(w,s):
 # Only normative design coordinates. No actual screenshot rectangles are consumed.
 if w==1280 and s==100:
  return {'coordinateSystem':'window logical px; [x,y,w,h]', 'right':[950,56,330,624], 'income':[964,134,303,88], 'path':[964,232,303,164], 'summary':[964,406,303,164], 'actions':[[964,632,148,35],[1120,632,147,35]],'toolbar':[64,56,886,52],'mapWithoutTutorial':[64,108,886,572], 'tutorialIfConsumerActive':[64,564,886,116],'mapWithTutorial':[64,108,886,456], 'toolButtons':{'group':[724,68,214,28],'widths':[30,72,30,58],'gap':8},'authority':'R9d3 §1/2; exact low-scale heights are minimums where text growth explicitly permitted'}
 if w==1280:
  rx,rw,cx,cw,mw=(944,336,954,316,880) if s==125 else (936,344,946,324,872)
  return {'coordinateSystem':'window logical px; [x,y,w,h]','right':[rx,56,rw,632], 'income':[cx,128,cw,128],'path':[cx,266,cw,176],'summary':[cx,452,cw,184], 'actions':[[cx,644,(cw-8)/2,36],[cx+(cw+8)/2,644,(cw-8)/2,36]], 'toolbar':[64,56,mw,52],'mapWithoutTutorial':[64,108,mw,580],'tutorialIfConsumerActive':[64,572,mw,116],'mapWithTutorial':[64,108,mw,464], 'toolButtons':{'widths':[30,72,30,58],'gap':8,'height':36,'rightInset':12},'incomeRowsRelative':[[8,28],[36,28],[72,48]],'pathRowsRelative':{'title':[8,28],'upper':[40,56],'arrow':[96,12],'lower':[108,56],'nodeWidth':(cw-40)/3,'nameStateEach':28},'summaryRowsRelative':{'title':[8,28],'data':[[40,32],[72,32],[104,32],[136,32]]},'authority':'R9d4 §1.1–1.3; replaces obsolete 1280 high-scale geometry'}
 if s==100:
  return {'coordinateSystem':'window logical px; [x,y,w,h]', 'right':[1550,64,370,972], 'income':[1564,142,343,88],'path':[1564,240,343,164],'summary':[1564,414,343,164], 'actions':{'y':988,'height':35,'innerX':1564,'innerWidth':343,'gap':8,'widthRule':'split remaining width; no ellipsis'}, 'toolbar':[72,64,1478,52],'mapWithoutTutorial':[72,116,1478,920], 'tutorialIfConsumerActive':[72,920,1478,116], 'mapWithTutorial':[72,116,1478,804],'toolButtons':{'group':[1324,76,214,28],'widths':[30,72,30,58],'gap':8},'minimumHeightRule':'R9d3 permits natural content growth for 16px text, subsequent cards flow downward; fixed bottom actions stay visible. No measured font-fit claim.', 'authority':'R9d3 §1.2, §2; 11-03 COVER scope must be checked separately'}
 return {'coordinateSystem':'window logical px; unresolved positions are deliberately null', 'rightWidth':400 if s==125 else 430,'rightX':1520 if s==125 else 1490,'cardCount':3,'bodyFont':18 if s==125 else 20,'mapToolbarHeight':52,'tutorialHeightIfConsumerActive':116,'incomeRect':None,'pathRect':None,'summaryRect':None,'actionsRect':None,'authority':'R9d3 §1.4 fixes structure/right widths/fonts but not exact high-wide rows. A-01 same-condition PNG is component appearance reference only; old defects are not promoted to normative geometry.','requires':'needs-design/PM: high-wide row positions after font measurement; no derivation from current product rectangles'}
def common():
 return {'version':VERSION,'status':'review','priority':['用户已批准限定决定','R9d4明确覆盖项','R9d3/R9d2/R9d各作用域','R3-income1未覆盖部分'],
 'fonts':{'fallback':'current legal Regular; no replacement/no synthetic bold','requestedWeights':[400,600],'releaseP2':'600 remains open under 11-03 decision; R9g7/g8 experiments are not product fallback regressions','noSizeReduction':True},
 'colors':{'surface.card':['#1A2A32','#13222A'],'surface.income':['#223C38','#172B30'],'surface.guide':['#22383E','#152630'],'button.primary':['#EDBA70','#D59A4B'],'button.disabled':{'fill':'#665139','border':'#81704F','text':'#C4B28E'}},
 'geometryTokens':{'cardRadius':9,'incomeRadius':7,'buttonRadius':6,'wholeAsideRadius':0,'cardBorder':1,'noWholeAsideRoundedFrame':True},
 'dayNight':'UI geometry/tokens stay the same; use actual night art for night. Never darken a day screenshot or multiply UI scale into map scale.',
 'tutorial':{'height':116,'conditional':'Only when real consumer is active; page ID or demo-8 alone does not prove consumer on/off.', 'title':'新手教程','body':'先建造风力发电机，再补齐供电路径。','note':'打开入门教程，了解建造与供电步骤。','buttons':['跳过','查看入门教程'],'noGuide':'No fake 1/5 or automatic steps. Skip is not completion.','source':'R9d3 §2; R9d4 §1.3 high layout'},
 'map':'Initial logical block and all G1 visible-frame envelope: margins >=8 logical px; terrain T covers V.grow(2). Entire shared basis moves; no separate art stretch or pure-color filler. D7 75%, except approved measured combinations only.',
 'openDecisions':['COVER125/150 remains needs-user; no new global guard','final terrain/G1 user visual approval false','font/amount scope unchanged','natural bankrupt branch evidence belongs to sole product executor'],
 'independentReviewChecklist':['Check parent file/hash/dimensions and condition equality','Read precisely overridden regions and unchanged-region boundaries','Reject copied data/state from parent A-01/A-05','Check geometry arithmetic and font ink, not only component boxes','Require same-condition full-page composition or explicitly accepted precise contract before A3 whole-page scoring','Preserve every old A3 result and its image identity']}
def emit(rows,batch):
 dest=O/batch;dest.mkdir(exist_ok=True)
 for x in rows:
  n=f"{x['page']}-{x['window'][0]}x{x['window'][1]}-{x['uiScale']}-{x['theme']}"
  write(dest/(n+'.json'),x)
 write(dest/'manifest.json',{'version':VERSION,'batch':batch,'status':'review','createdAt':now(),'count':len(rows),'wholePageExactPNGAdded':0,'entries':[{'a3Index':x['a3Index'],'file':f"{x['page']}-{x['window'][0]}x{x['window'][1]}-{x['uiScale']}-{x['theme']}.json",'sha256':sha(dest/f"{x['page']}-{x['window'][0]}x{x['window'][1]}-{x['uiScale']}-{x['theme']}.json"),'wholePageReferenceComplete':False} for x in rows]})
 return rows
def batch1():
 rows=[]
 for m in M:
  if m['page']!='A-INCOME-PENDING' or m['index_exact']:continue
  w=int(m['window'].split('x')[0]);s=m['scale'];t=m['theme'];x=base(m)
  x['sources']=[citation('HANDOFF','§1/2/6 income contract','**收入与预测数据契约**'),citation('R9d3','§1/2','收入必须保留'),citation('R9d4','§1/4','### 1.2'),citation('DECISION_1103','§1/2')]
  x['parents']=[image_ref('A-INCOME-PENDING',w,100,'day','pending values/state only; not target theme/scale'),image_ref('A-01',w,s,t,'same-condition shared shell, typography hierarchy, art direction only; no earning data or notification inheritance'),image_ref('A-05',w,s,t,'tutorial component provenance only if real consumer active; never empty state/background/data')]
  x['componentRules']={'income':{'current':'—','unit':'/秒','total':'0.00','totalLabel':'累计收入 · 近60秒','recordedSeconds':0,'sold':None,'message':'等待首次结算 · 尚无收入记录','balance':980,'clock':'06:00','money':'official coin icon + number, no C','fixture':'design snapshot: existing demo 8 devices / complete chain / no saved settlement record; not new empty save','runtimeBinding':'latest saved settlement income; window60 gross sales; UI reads true data, never hardcode fixture','prohibited':['copy A-01 1.20/12.00/992 or 已记录10秒','copy A-05 empty2000/尚未产生收入','turn unknown current into 0','turn accumulated income into wallet or lifetime income']},'shell':shell(w,s),'path':{'sequence':['发电','升压','输电','降压','配电','接入'],'arrangement':'3×2 snake, lower row right to left, continuous arrows','fixture':'structure complete; per-node health must use real states, not fabricated all-healthy from chain alone'},'summary':'Inherited component slots only; counts/world state real, does not introduce a fourth card','actions':['查看运营','扩建土地'],'tutorial':common()['tutorial'],'theme':{'ui':'same tokens','scene':'same-condition A-01 art only as direction; current v3/G1 composition remains separate candidate, not user approved'},'inheritanceProof':[{'from':'A-01','allow':'same default main kind and default state, both 8-device complete-chain fixtures','exclude':'income card contents, wallet/time, notifications, tutorial active state, camera overrides'},{'from':'pending100day','allow':'waiting state values and current/total distinction; same page ID','exclude':'100% layout as high-scale geometry; day texture as night'},{'from':'A-05','allow':'only shared tutorial consumer rules','exclude':'empty map/2000 balance/missing chain/full-page appearance'}]}
  x['uncovered']=['No new matching full-page PNG; independent applicability review required; no automatic whole-page PASS','Production terrain/G1 final appearance remains unapproved; original R3 art is not current production pixel authority','No GUI/native font/ink or keyboard/runtime verification','Tutorial consumer active state not present in main-192 metadata: implementation must prove active/inactive; conditional geometry must not be used to pick convenient branch']
  if w==1920 and s>100:x['uncovered']+=['High-wide exact income/path/summary/action rows not numerically locked by old contract; needs-design/PM with authorized font/static measure, no product tracing','COVER125/150 needs-user; no 80%/77% assignment or renderer cover rewrite']
  if w==1920 and s==100:x['uncovered']+=['11-03 COVER only measured manifest entries; pending page alias not automatically authorized. Require same-consumer V/T/E scope proof before applying.']
  rows.append(x)
 return emit(rows,'batch-01-pending')
def snapshot():
 entries=[]
 for key,p in source_paths.items():
  assert p.exists(),p
  entries.append({'id':key,'path':rel(p),'sha256':sha(p),'readAt':now()})
 write(O/'source-hashes.json',{'version':VERSION,'sources':entries,'identity':json.loads((O/'acceptance.json').read_text()),'productCoordinatesNotUsed':True})
 write(O/'common-contract.json',common())
 write(O/'pending-source-extract.json',{'sourceSHA256':sha(source_paths['AUTHORING']),'pages':[pages[p] for p in ['A-INCOME-PENDING','A-01','A-05']],'note':'Original authoring snapshot, includes historical variants/actual paths; none are new runtime evidence.'})
def checkpoint(batch,text):
 with TASK.open('a') as f:f.write('\n### R9d8 '+batch+' 可审查检查点 '+now()+'\n\n'+text+'\n')
if __name__=='__main__':
 snapshot();r=batch1();checkpoint('批1/pending10','已交 `research/2026-10-30-ui-design-pack/pending-design-r9d8/batch-01-pending/manifest.json`：10条件逐一合同、父图路径/hash、收入绑定、定值几何/覆写范围及未闭合项。新增精确整页PNG=0；不会把合同或错条件父图当整页PASS。1920高缩放行位/镜头与教程消费者身份留明，原A3判定不动。继续STATE有限继承/EXP/REG-LAY清单，不等待额外开工。');print('batch1 written:',len(r))
