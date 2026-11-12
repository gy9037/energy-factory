from pathlib import Path
import json,html
P=Path('/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack');E=html.escape
ids=['B-01','CONTROL-LOCKED','REG-ALERT','FLOW-IMPORT','FLOW-EXPORT','FLOW-IMPORT-ERROR','A-RISK','LAY-BROKEN']
css='''/* EN-remaining1: only the eight requested design pages. No product styles. */
body.en[data-remaining] .flow-stop b{overflow-wrap:normal;word-break:normal}
body.en[data-remaining] .modalbody p{white-space:pre-line;line-height:1.75;max-width:72ch}
body.en[data-remaining] .modalfoot{flex-wrap:wrap;gap:12px}
body.en[data-remaining] .modalfoot button{min-height:44px;padding:10px 18px}
body.en[data-remaining] .control-intro{max-width:900px}
body.en[data-remaining] .control-intro p{max-width:72ch;line-height:1.7}
body.en[data-remaining] .control-summary{grid-template-columns:repeat(4,minmax(0,1fr))}
body.en[data-remaining] .control-region h2{line-height:1.35}
body.en[data-remaining] .control-region .row{flex-wrap:wrap}
body.en[data-remaining] .control-region .row strong{max-width:100%}
body.en[data-remaining="LAY-BROKEN"] .draft-workspace{grid-template-columns:240px minmax(0,1fr) 355px}
body.en[data-remaining="LAY-BROKEN"].widewindow .draft-workspace{grid-template-columns:285px minmax(0,1fr) 400px}
body.en[data-remaining="LAY-BROKEN"] .draft-report{display:flex;flex-direction:column;gap:12px;padding:12px}
body.en[data-remaining="LAY-BROKEN"] .draft-report>.flow-route,body.en[data-remaining="LAY-BROKEN"] .draft-report>.card{flex-shrink:0}
body.en[data-remaining="LAY-BROKEN"] .draft-report .actions{display:flex;flex-wrap:wrap;gap:8px;margin:0}
body.en[data-remaining="LAY-BROKEN"] .draft-report .actions button{min-height:40px;padding:8px 10px}
body.en[data-remaining="LAY-BROKEN"] .draft-report>small{line-height:1.45}
body.en[data-remaining="LAY-BROKEN"] .draft-map{overflow:auto}
body.en[data-remaining="LAY-BROKEN"] .forecast>div{padding:10px}
body.en[data-remaining="A-RISK"]{--side:420px}
body.en[data-remaining="A-RISK"] .income-strip p{line-height:1.4}
.remaining-income .row{padding:4px 0}
.remaining-income strong{font-size:1.15em}
.remaining-income p{line-height:1.4;margin-top:5px}
body.en.layoutB[data-remaining="B-01"] .body{height:calc(100% - var(--top) - 100px)}
body.en.layoutB[data-remaining="B-01"] .footer{height:100px;display:grid;grid-template-columns:repeat(4,minmax(0,1fr));grid-template-rows:auto 42px;gap:8px 16px;padding:10px 16px;align-content:center}
body.en.layoutB[data-remaining="B-01"] .footer .last{display:none}
body.en.layoutB[data-remaining="B-01"] .footer .hint{grid-column:3/5;text-align:right}
body.en.layoutB[data-remaining="B-01"] .footer button{padding:8px 16px;grid-row:2}
body.en.layoutB[data-remaining="B-01"] .aside{right:16px;top:calc(var(--top) + 70px);bottom:112px;width:390px;padding:10px;gap:8px}
body.en.layoutB[data-remaining="B-01"] .asidehead{padding-bottom:6px}
body.en.layoutB[data-remaining="B-01"] .asidebody{gap:8px}
body.en.layoutB[data-remaining="B-01"] .card{padding:8px}
body.en.layoutB[data-remaining="B-01"] .card h4{margin-bottom:6px}
body.en.layoutB[data-remaining="B-01"] .flow-route{gap:22px 18px;grid-auto-rows:54px}
body.en.layoutB[data-remaining="B-01"] .flow-stop{padding:5px 3px}
body.en.layoutB[data-remaining="B-01"] .asidefoot button{padding:8px!important}
body.en.layoutB[data-remaining="B-01"] .summary-inline{display:grid;grid-template-columns:1fr 1fr 1fr;gap:8px}
body.en.layoutB[data-remaining="B-01"] .summary-inline>div{display:flex;flex-direction:column;gap:2px}
'''
js='''const REMAINING_IDS=['B-01','CONTROL-LOCKED','REG-ALERT','FLOW-IMPORT','FLOW-EXPORT','FLOW-IMPORT-ERROR','A-RISK','LAY-BROKEN'];
window.ENGLISH_READY=false;
function remainingFinish(){
 if(!REMAINING_IDS.includes(page.id))return;
 document.body.dataset.remaining=page.id;
 const b=page.id==='B-01',risk=page.id==='A-RISK';
 if(b||risk){const inc=document.querySelector('.income-strip');if(inc)inc.innerHTML=`<div class="remaining-income"><div class="row"><span>Current income</span><strong>— /s</strong></div><div class="row"><span>Total income · Last 60 seconds</span><strong>${coin('0.00')}</strong></div><p>${risk?'No settled income recorded yet · Inspect the turbine at risk.':'No income recorded yet · Waiting for the first settlement.'}</p></div>`;}
 if(b||risk){let cards=document.querySelectorAll('.asidebody>.card');let summary=[...cards].find(c=>c.textContent.includes('Operations summary'));if(summary)summary.innerHTML='<h4>Operations summary</h4><div class="summary-inline"><div><small>Devices</small><b>8</b></div><div><small>Strategy</small><b>Sales first</b></div><div><small>Research</small><b>0 points</b></div></div>';}
 if(risk){const alert=document.querySelector('.asidebody>.alert');if(alert){document.querySelector('.income-strip').append(alert);alert.style.marginTop='8px';}}
 if(page.id==='FLOW-IMPORT')document.querySelector('.modalbody p').textContent='Choose a local save file.\\n\\nIts format, content version and integrity must be checked before you review the progress preview.\\n\\nSelecting a file does not replace your current progress.';
 if(page.id==='FLOW-EXPORT')document.querySelector('.modalbody p').textContent='Export a copy of successfully saved progress.\\n\\nContent version: 1.0.1\\nSave generation: 1\\n\\nChoose where to save the copy.';
 if(page.id==='FLOW-IMPORT-ERROR')document.querySelector('.modalbody p').textContent='Cannot import: the content versions do not match.\\n\\nYour current progress has not been replaced.\\n\\nGo back and choose another file.';
 document.title=page.id+' · English proposal · EN-remaining1';
 document.fonts.ready.then(()=>{positionWorld();for(const el of document.querySelectorAll('.maptools button'))el.childNodes.forEach(n=>{if(n.nodeType===3)n.textContent=englishText(n.textContent)});requestAnimationFrame(()=>requestAnimationFrame(()=>{window.ENGLISH_READY=true;window.REMAINING_READY=true}))});
}
remainingFinish();'''
css+='''
body.en[data-remaining] .income-strip>.remaining-income{display:block;width:100%}
body.en[data-remaining] .remaining-income .row{display:flex;width:100%;padding:2px 0;align-items:center}
body.en.layoutB[data-remaining="B-01"] .income-strip{padding:8px}
body.en.layoutB[data-remaining="B-01"] .asidehead small{display:none}
body.en.layoutB[data-remaining="B-01"] .asidehead{padding-bottom:4px}
body.en.layoutB[data-remaining="B-01"] .aside{gap:6px}
body.en.layoutB[data-remaining="B-01"] .flow-route{gap:18px}
'''
css+='''
body.en.layoutB[data-remaining="B-01"] .flow-stop:nth-child(3) .flow-arrow{bottom:-18px;height:18px;line-height:18px;z-index:2}
body.en[data-remaining="A-RISK"] .income-strip>.alert{padding:0;border:0;background:none}
body.en[data-remaining="A-RISK"] .income-strip>.alert>b{display:none}
body.en[data-remaining="A-RISK"] .income-strip>.alert p{margin:0;line-height:1.5}
body.en[data-remaining="A-RISK"] .summary-inline{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:8px}
body.en[data-remaining="A-RISK"] .summary-inline>div{display:flex;flex-direction:column;gap:2px}
'''
css+='body.en[data-remaining="A-RISK"] .asidehead small{display:none}body.en[data-remaining="A-RISK"] .asidebody{gap:8px}body.en[data-remaining="A-RISK"] .asidebody>.card{padding:10px}\n'
css+='''
body.en[data-remaining="LAY-BROKEN"] .draft-report>.flow-route{margin:0 0 4px}
body.en[data-remaining="LAY-BROKEN"] .draft-report>.card{margin-bottom:0}
body.en[data-remaining="LAY-BROKEN"] .draft-report>.actions{position:sticky;bottom:0;background:#172a32;padding:6px 0;flex-shrink:0;z-index:5}
'''
(P/'english/remaining.css').write_text(css);(P/'english/remaining.js').write_text(js)
s=(P/'_authoring/scene-en.html').read_text();s=s.replace('</style>',css+'</style>',1).replace('</body>','<script>'+js+'</script></body>');(P/'_authoring/scene-remaining-en.html').write_text(s)
D=json.loads((P/'_authoring/data.json').read_text())
info=[
('B-01','Layout B · Map and bottom command bar','Direction proposal','An immersive map with a floating, three-card local overview and a two-row bottom command bar. The four primary commands stay in one row, with status text above.','Keep the map, income semantics and real data sources shared with Layout A. This is the only B direction page; it does not specify every B state.','Eight-device example at the start of operation. Current income is unknown (—); the empty recorded-income window totals 0.00. This is not a new empty save or measured runtime.','Build / Regions / Operations / Research in the bottom bar; View operations / Expand land in the floating overview. Return and focus behavior must match the corresponding A components.','Only 1280×720, 100%, day exists in the Chinese B-01 manifest. No extra 1920 or night counterpart is claimed.','The B layout and layout-switch entry remain proposals; this design does not enable them in the product.'),
('CONTROL-LOCKED','Control center · Unlock requirements','Proposal','Explain why the multi-region control center is unavailable, using two progress rows and a next-step action. A companion card explains what becomes available.','Activate at least two regions and complete a full power path in each before this center opens. Do not create an additional research or purchase requirement.','Synthetic progress: 1/2 activated regions and 1/2 regions with complete power paths. This is an illustrative state, not observed product data.','View Riverbend requirements opens the relevant region requirements; Back to map (Esc) returns without buying or activating anything.','Two-column explanatory cards reflow long English paragraphs. Keep progress fractions and the next-step action visible; allow vertical content scrolling.','Unlock evaluation and navigation targets require an implementation contract. Do not treat this proposal as an implemented unlock.'),
('REG-ALERT','Multi-region control center · Income and risks','Proposal','Compare regional income, risk, device counts and strategy. Region thumbnails show their terrain; risk and research sections sit below.','The center opens only after two regions each have a complete power path. Red denotes a missing/stopped or imminent-stop condition; orange denotes risk. Always include text with color.','Explicit two-region synthetic fixture: total sales income 1.84/s = 1.12/s + 0.72/s; 2/6 regions; 24 research points; 8 devices per region; Riverbend turbine has 48 seconds remaining. This is not the eight-device demo.','Enter region / Locate device at risk / View research navigate to the corresponding target. Returning preserves the selected region and does not submit operations.','Wrap long risk explanations in their own rows; retain comparable values and readable region images. Full content may scroll; Back to map remains accessible.','Risk thresholds and command targets must bind to actual state. The illustrative less-than-60-second warning does not authorize a new economy or maintenance rule.'),
('FLOW-IMPORT','Import · Choose and validate a save','Proposal / needs decision','A modal with a clear three-part explanation and fixed Cancel / Choose file actions. English paragraphs are separated; the primary button wraps if necessary.','File selection alone must not replace current progress. Validate format, content version and integrity before a preview and separate replacement confirmation.','No real file selected; no fabricated path, validation success or progress preview. The screenshot is a pre-selection design fixture.','Cancel or Esc returns without mutation. Choose file is the proposed entry to a native picker; cancellation leaves current progress unchanged.','1280×720 / 1920×1080, 100%, day; modal max width 980 px, fixed header/footer, scrollable text. Native picker visuals are not covered.','No import consumer or file operation is implemented here. Preview/replacement, archive/rollback policy, supported formats and authority require explicit contract before implementation.'),
('FLOW-EXPORT','Export · Save a local copy','Proposal / needs decision','A modal separates purpose, saved-version metadata and destination selection, keeping Cancel / Choose export destination visible.','Export only a successfully committed save snapshot. Exporting a copy must not replace the active save. Never describe an in-memory pending candidate as safely saved.','Illustrative metadata: content version 1.0.1, save generation 1. A real completion timestamp and destination must come from runtime; none is fabricated here.','Cancel/Esc returns without writing. Choose export destination proposes a native destination picker. Show success only after an actual successful write; errors retain the active progress.','Metadata uses separate English lines, not a compressed sentence. Long destinations wrap in the eventual result state; no reduced font or clipped action labels.','Destination naming, overwrite confirmation and failure handling are pending contracts. This design does not authorize file access or implement export.'),
('FLOW-IMPORT-ERROR','Import failed · Current progress preserved','Proposal / needs decision','An error modal with cause, preservation result and next action in separate paragraphs. Back / Choose another file remain visible.','This example is a validation rejection before replacement. Current progress is unchanged. Do not reuse this assurance for a later write/rollback failure without actual evidence.','Illustrative error: content-version mismatch. No invented version numbers, diagnostic file paths or successful recovery.','Back/Esc closes the error without replacing progress. Choose another file returns to selection and repeats validation. Never convert invalid input into a new game.','Use full-length English explanation with natural paragraph breaks. Error color must be accompanied by the written cause.','Only the pre-replacement validation failure is designed here. Future-version, corrupt data, write failure and rollback outcomes must have truthful, separately mapped results.'),
('A-RISK','Income and power · Capacity and shutdown risk','Proposal','Retain the A overview: income with a concise inline risk explanation, functional power path, operations summary and fixed bottom actions.','Show Generation as nearing shutdown (red) and Transmission capacity risk (orange). The path remains continuous; warnings do not erase already recorded income.','Synthetic risk fixture, eight devices; no settled income is recorded in this snapshot (current —, cumulative 0.00). The Chinese note’s 12-second scenario is illustrative, not a newly defined threshold.','View operations opens detailed operational results; Expand land keeps its normal checks. Risk descriptions identify the relevant device/stage without using G1/N1/U1 as primary labels.','Inspector width 420 px for English; risk explanation sits inside income rather than adding another permanent card. Functional names stay whole; body scrolls if needed, actions remain fixed.','Capacity/lifetime risk mapping needs trusted runtime fields and thresholds. No simulation, economic change or product behavior is introduced.'),
('LAY-BROKEN','Layout draft · Missing power-path stage','Proposal','Three-column workspace: building palette, legal-placement map plus output forecast, and path/purchase results. Keep ✓ markers visible at valid locations.','The current draft lacks Transmission. Generation can exist while power sales and income remain zero. Forecasts are not settled income or wallet changes.','Seven existing devices; no new devices; purchase cost 0, estimated balance 980; estimated generation 24 power/s, sales 0, income 0.00/s, discarded power 24/s. Morning residential price 0.050/power; healthy L0, sales-first assumptions.','Choose a building then a legal ✓ location; Undo additions reverses draft edits. Save blueprint and Check and apply are proposals; before applying, recheck funds, occupancy and current device state. Esc returns to the map.','English palette 240 px / report 355 px at 1280, 285 / 400 at 1920. The forecast is three stacked labeled rows; full assumptions and action labels wrap. Each long panel scrolls without shrinking the map or text to hide content.','Draft entry, persistence and apply checks need the existing product contract. This preview performs no purchases or save changes. Keep research use and discarded power distinct when showing a connected forecast.')]
rows=[]
for id,title,classification,goal,boundary,data,actions,layout,limits in info:
 c=next(p for p in D['pages'] if p['id']==id)
 rows.append(dict(id=id,title=title,priority=c['priority'],classification=classification,review='pending',coverage='covered-design',implementation='not integrated / not verified',goal=goal,boundary=boundary,data=data,actions=actions,layout=layout,limits=limits,variants=[{k:v[k] for k in ['id','width','height','scale','theme','file']} for v in c['variants']],source='Chinese R3-income1 / '+id,actual=None))
(P/'english/remaining-spec.json').write_text(json.dumps({'revision':'EN-remaining1','pages':rows,'productIntegrated':False,'review':'pending'},ensure_ascii=False,indent=2)+'\n')
style='body{font:17px/1.7 system-ui;max-width:1120px;margin:32px auto;padding:0 24px;background:#111b24;color:#e8eff3}a{color:#b5dcea}article{border:1px solid #516574;border-radius:12px;padding:24px;margin:24px 0}dt{font-weight:bold;color:#eac58a;margin-top:16px}dd{margin:4px 0}nav{display:flex;gap:16px;flex-wrap:wrap}'
spec=f'<!doctype html><html lang="en"><meta charset="utf-8"><title>English B and proposal designs</title><style>{style}</style><h1>EN-remaining1 · B layout and proposal designs</h1><p>Eight pages / 15 Chinese-matched variants. English review pending. No product integration, economic changes or save operations.</p><nav><a href="index.html#page=B-01">Review portal</a><a href="remaining-spec.json">Specifications JSON</a></nav><p>These pages had early English renders. This focused revision corrects B footer clipping and fragmented path labels, reflows long copy and adds page-specific boundaries. It does not imply implementation or expand B beyond its one Chinese direction image. Old review decisions are retained for old variant IDs; this revision starts pending.</p>'
for row in rows:
 spec+=f'<article id="{row["id"]}"><h2>{row["id"]} · {E(row["title"])}</h2><p>{row["priority"]} · {row["classification"]} · pending</p><nav><a href="index.html#page={row["id"]}">Review this page</a><a href="../_authoring/scene-remaining-en.html?id={row["id"]}&w=1280&scale=100&theme=day">Live design preview</a></nav><dl>'
 for k in ['goal','boundary','data','actions','layout','limits']:spec+=f'<dt>{k.capitalize()}</dt><dd>{E(row[k])}</dd>'
 spec+='<dt>Keyboard and focus</dt><dd>Esc returns without submitting an operation. Actions require explicit activation. Modal focus stays within the active modal and returns to its trigger on close; default focus is the safe return action. A browser design preview is not proof of product keyboard support.</dd><dt>Actual screenshot</dt><dd>Not available. No product run was performed.</dd></dl></article>'
spec+='</html>';(P/'english/remaining.html').write_text(spec)
(P/'design-english-remaining.progress.json').write_text(json.dumps({'status':'in-progress','pages':ids,'completed':'Scoped English reflow and eight specifications','remaining':'15 renders, targeted visual/layout checks, coverage/handoff','productModified':False},indent=2))
print('prepared eight pages / 15 variants')
