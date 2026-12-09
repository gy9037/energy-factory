from build_contracts import *
import collections, urllib.parse, shutil

# File-only verification; no raster decoding, rendering, native app or browser launch.
checks=[]; errors=[];warnings=[];rows=[];manifest_paths=sorted(O.glob('batch-*/manifest.json'))
expected=[10,10,30,36]
for mf,n in zip(manifest_paths,expected):
 m=json.loads(mf.read_text());assert m['count']==len(m['entries'])==n
 assert m['wholePageExactPNGAdded']==0
 for e in m['entries']:
  p=mf.parent/e['file'];assert sha(p)==e['sha256'];x=json.loads(p.read_text());rows.append((p,x));assert x['status']=='review';assert x['wholePageReferenceComplete'] is False
  assert x['page']==M[x['a3Index']]['page'] and x['uiScale']==M[x['a3Index']]['scale']
  assert x['theme']==M[x['a3Index']]['theme'];assert x['a3ResultUnchanged']==CURRENT[x['a3Index']]['result']
  for src in x['sources']:
   assert (R/src['path']).exists();assert sha(R/src['path'])==src['sha256']
  for parent in x['parents']:
   f=R/parent['path'];assert f.exists();assert sha(f)==parent['sha256']
   b=f.read_bytes();assert list(struct.unpack('>II',b[16:24]))==parent['size'];assert parent['wholeTargetReference'] is False
   if parent['page']=='A-01' or (parent['page']=='A-11' and x['page']=='STATE-BANKRUPT'):
    assert parent['size']==x['window'] and parent['scale']==x['uiScale'] and parent['theme']==x['theme']
  if x['page']=='A-INCOME-PENDING':
   v=x['componentRules']['income'];assert (v['current'],v['total'],v['recordedSeconds'],v['balance'])==('—','0.00',0,980)
   g=x['componentRules']['shell']
   for name in ['income','path','summary','toolbar','mapWithoutTutorial','mapWithTutorial','tutorialIfConsumerActive']:
    if isinstance(g.get(name),list):
     a,b,w,h=g[name];assert a>=0 and b>=0 and a+w<=x['window'][0] and b+h<=x['window'][1]
   if 'income' in g:assert g['income'][1]+g['income'][3]<=g['path'][1] and g['path'][1]+g['path'][3]<=g['summary'][1]
  if x['page'].startswith('EXP-'):
   g=x['componentRules']['geometry'];a,b,w,h=g['modal'];assert a>=0 and b>=0 and a+w<=x['window'][0] and b+h<=x['window'][1]
   for k in ['leftBody','rightBody','preview']:
    xx,yy,ww,hh=g[k];assert a<=xx and xx+ww<=a+w and b<=yy and yy+hh<=b+h-g['footerHeight']
   assert g['rightRowsRelative']['heightTotal']<=g['rightBody'][3]
   cap=g['captionRelative'];assert cap['y']+cap['lines']*cap['lineHeight']<=g['leftBody'][3]
   for k in ['secondary','primary']:
    xx,yy,ww,hh=g['buttons'][k];assert a<=xx and xx+ww<=a+w and b+h-g['footerHeight']<=yy and yy+hh<=b+h
   ex=x['componentRules']['example'];assert ex['cost']==ex['addedCells']*ex['pricePerCell'];assert ex['shortfall']==max(0,ex['cost']-ex['balance'])
   if ex['after'] is not None:assert ex['after']==ex['balance']-ex['cost']
  if x['page']=='LAY-01':
   g=x['componentRules']['geometry'];assert g['left'][0]+g['left'][2]+8==g['mapColumn'][0];assert g['mapColumn'][0]+g['mapColumn'][2]+8==g['right'][0]
   assert g['purchase'][1]+g['purchase'][3]<=g['bottom'][1]
   assert g['leftFixedActions'][1]+32+8==g['bottom'][1]
   assert g['map'][1]+g['map'][3]==g['left'][1]+g['left'][3]
   for b in g['fixedButtons'].values():assert g['bottom'][0]<=b[0] and b[0]+b[2]<=g['bottom'][0]+g['bottom'][2] and b[1]==g['bottom'][1] and b[3]==40
 checks.append({'batch':mf.parent.name,'count':n,'jsonIdentityHashParentsGeometry':'pass-file-only'})
assert len(rows)==86 and len({x['a3Index'] for p,x in rows})==86
assert len([x for p,x in rows if not x['existingExactPNG']])==80
# Preserve fixed read sources. Keep original A3 evidence untouched.
sources=json.loads((O/'source-hashes.json').read_text());(O/'sources').mkdir(exist_ok=True)
for src in sources['sources']:
 p=R/src['path'];assert sha(p)==src['sha256'];target=O/'sources'/(src['id']+p.suffix)
 shutil.copyfile(p,target);src['frozenCopy']=str(target.relative_to(O));assert sha(target)==src['sha256']
write(O/'source-hashes.json',sources)
# Static portal: no image preloading; links open one existing image only on explicit click.
E=html.escape
cards=[]
for p,x in rows:
 label=f"#{x['a3Index']} {x['page']} · {x['window'][0]}×{x['window'][1]} · {x['uiScale']}% · {x['theme']}"
 refs=''.join(f'<li>{E(q["role"])} <a href="{urllib.parse.quote(os.path.relpath(R/q["path"],O),safe="/.-_")}" target="_blank" rel="noopener">单独打开 {E(q["page"])} / {q["scale"]}% / {E(q["theme"])}</a><small>{E(q["path"])}<br>SHA256 {q["sha256"]}</small></li>' for q in x['parents'])
 cite=''.join(f'<li>{E(c["source"])} {E(c["section"])}，原文件行 {c.get("line") or "见章节"}；SHA256 {c["sha256"]}</li>' for c in x['sources'])
 unc=''.join('<li>'+E(v)+'</li>' for v in x['uncovered'])
 cards.append(f'<article data-key="{E(label.lower())}" data-batch="{E(p.parent.name)}"><details><summary>{E(label)} <span>review · 合同/清单</span></summary><p>原A3结果：{E(x["a3ResultUnchanged"])}；已有本页同条件PNG：{x["existingExactPNG"]}；新整页参考完成：false。</p><p><a href="{E(str(p.relative_to(O)))}">独立JSON合同</a> · 不是产品截图，不代表用户批准。</p><h3>具体规格 / 继承范围</h3><pre>{E(json.dumps(x["componentRules"],ensure_ascii=False,indent=2))}</pre><h3>仍未覆盖</h3><ul>{unc}</ul><h3>父参考（按需单张打开）</h3><ul>{refs}</ul><h3>固定条款来源</h3><ul>{cite}</ul></details></article>')
page='''<!doctype html><html lang="zh-CN"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>R9d8 逐条件合同审核</title><style>body{background:#101b23;color:#dbe8ec;font:16px/1.65 system-ui,sans-serif;margin:0}main{max-width:1160px;margin:auto;padding:24px}a{color:#a4d6ff}h1{font-size:26px}small{display:block;overflow-wrap:anywhere;color:#b3c3cd}header{background:#1b2b35;padding:20px;border:1px solid #50646e}input,select{font:inherit;background:#20353f;color:#fff;border:1px solid #76939f;padding:9px;margin:8px}article{margin:12px 0;background:#162831;border:1px solid #35515c;border-radius:9px}summary{cursor:pointer;padding:14px}summary span{float:right;color:#edc37e}details>p,details>h3,details>ul,details>pre{margin:14px 20px}pre{white-space:pre-wrap;overflow-wrap:anywhere;font-size:14px;line-height:1.65;background:#0c1820;padding:16px}li{margin:8px 0}.warning{border-left:3px solid #edba70;padding:12px;background:#332d22}[hidden]{display:none}</style><main><header><h1>R9d8 · 静态设计合同 / 覆盖清单</h1><p>版本 R9d8-contracts-20261105-v1 · review · 原设计执行，不是独立验收。</p><p>pending10 → STATE10 → EXP30 → REG/LAY36；另列地形16个未决。新增精确整页PNG <b>0</b>。既有图片不预载；需要时只点开单张。</p><p class="warning">这不是新的产品运行门户或像素等价效果图。合同适用性须经非设计者独立审查与统筹限定复核；未定几何、COVER、最终地貌/G1、字体/金额保持开放。A3六轴精确标准与原判定不变。</p><p><a href="../r9d8-pending-design-coverage.md">交付报告</a> · <a href="source-hashes.json">读源/hash</a> · <a href="verification.json">文件级核对</a> · <a href="batch-04-reg-lay/terrain-unresolved.json">地形未决清单</a> · <a href="common-contract.json">共享规则</a></p></header><label>搜索 <input id="search" placeholder="页ID、1280、150、night…"></label><label>批次 <select id="batch"><option value="">全部</option><option>batch-01-pending</option><option>batch-02-state</option><option>batch-03-exp</option><option>batch-04-reg-lay</option></select></label><p id="count"></p>'''+''.join(cards)+'''</main><script>const search=document.getElementById('search'),batch=document.getElementById('batch'),items=[...document.querySelectorAll('article')];function filter(){const words=search.value.toLowerCase().trim().split(/\\s+/).filter(Boolean);let n=0;for(const e of items){e.hidden=!words.every(w=>e.dataset.key.includes(w))||(batch.value&&e.dataset.batch!==batch.value);if(!e.hidden)n++;}document.getElementById('count').textContent=`显示 ${n} / ${items.length} 条；Tab、Enter 可展开，Esc 收起。`;}search.oninput=filter;batch.onchange=filter;document.addEventListener('keydown',e=>{if(e.key==='Escape')document.querySelectorAll('details[open]').forEach(x=>x.open=false)});filter();</script></html>'''
(O/'index.html').write_text(page)
# HTML link existence and no autoloading imagery/network dependencies.
from html.parser import HTMLParser
class Links(HTMLParser):
 def __init__(self):super().__init__();self.refs=[];self.images=0
 def handle_starttag(self,tag,attrs):
  a=dict(attrs)
  if tag=='img':self.images+=1
  if 'href' in a:self.refs.append(a['href'])
l=Links();l.feed(page);assert l.images==0
for href in l.refs:
 if href=='verification.json':continue
 assert (O/urllib.parse.unquote(href)).exists(),href
assert 'http://' not in page and 'https://' not in page
verification={'version':VERSION,'checkedAt':now(),'status':'pass-file-only','batches':checks,'contractCount':86,'missingVariantContractsOrInventory':80,'existing100DayInventory':6,'uniqueParentImages':len({q['path'] for p,x in rows for q in x['parents']}),'parentHashAndPNGHeaderChecked':True,'sourcesHashUnchanged':True,'sourcesFrozen':len(sources['sources']),'portalLocalLinksChecked':len(l.refs),'portalImageAutoloadCount':0,'newExactFullPagePNG':0,'seenProductImages':0,'nativeOrBrowserRun':False,'fontInkMeasured':False,'visualAcceptancePerformed':False,'errors':errors,'limitations':['Rectangle arithmetic is not font/layout rendering verification','Original A3 six-axis review not rerun or modified','Contract adoption and open geometry decisions require independent review/PM; no whole-page gap auto-closure']}
write(O/'verification.json',verification)
write(O/'manifest.json',{'version':VERSION,'status':'review','createdAt':now(),'batches':[{'path':str(p.relative_to(O)),'sha256':sha(p),'count':json.loads(p.read_text())['count']} for p in manifest_paths],'portal':'index.html','verification':'verification.json','sourceHashes':'source-hashes.json','report':'../r9d8-pending-design-coverage.md','fullPagePNGAdded':0,'wholePageReferenceGapsClosed':0,'A3ResultsModified':False,'terrainUnresolvedCount':16,'contractAdoption':'awaiting non-designer independent review and coordinator limited acceptance'})
print(json.dumps(verification,ensure_ascii=False,indent=2))
