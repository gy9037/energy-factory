from pathlib import Path
import json,datetime
O=Path('/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack')
def read(f):return json.loads((O/f).read_text())
def write(f,d):(O/f).write_text(json.dumps(d,ensure_ascii=False,indent=2)+'\n')
spec=read('english/remaining-spec.json'); by={r['id']:r for r in spec['pages']}; rev='EN-R3-income1-1+startup1+remaining1'
m=read('english/manifest.json');m['revision']=rev;m['remainingSupplement']={'revision':'EN-remaining1','pages':list(by),'variants':15,'status':'pending','productIntegrated':False};m['updatedAt']=datetime.datetime.now(datetime.timezone.utc).isoformat()
for p in m['pages']:
 if p['id'] in by:
  r=by[p['id']];p.update(name=r['title'],remainingSpec=r,designClass=r['classification'],revision='EN-remaining1',status='pending',previewFile=f'_authoring/scene-remaining-en.html?id={p["id"]}&w=1280&scale=100&theme=day',specFile=f'english/remaining.html#{p["id"]}')
  for v in p['variants']:v['id']=v['sourceVariant']+'--en-remaining1'
write('english/manifest.json',m)
f=O/'english/index.html';s=f.read_text();start=s.index('const DATA=')+len('const DATA=');_,end=json.JSONDecoder().raw_decode(s[start:]);s=s[:start]+json.dumps(m,ensure_ascii=False,separators=(',',':'))+s[start+end:]
s=s.replace('EN-R3-income1-1 + startup1 ·','EN-R3-income1-1 + startup1 + remaining1 ·')
anchor="$('#prev').onclick="
block='''if(p.remainingSpec){const r=p.remainingSpec;document.querySelector('.cols').innerHTML=`<section class="spec"><h2>${E(r.classification)} · EN-remaining1</h2><p>${E(r.goal)}</p><p><b>Layout:</b> ${E(r.layout)}</p><p><b>Actions:</b> ${E(r.actions)}</p><p><a href="../${p.previewFile}">Live English design preview</a> · <a href="remaining.html#${p.id}">Full English design card</a></p></section><section class="spec"><h2>Data, recovery and limits</h2><p>${E(r.data)}</p><p><b>Boundary:</b> ${E(r.boundary)}</p><p><b>Unresolved:</b> ${E(r.limits)}</p><p>No actual screenshot. Design pending; not integrated or product-accepted.</p><p><a href="remaining-spec.json">Specifications</a> · <a href="remaining-layout-qa.json">15 scoped layout checks</a></p></section>`;}
'''
if 'if(p.remainingSpec)' not in s:s=s.replace(anchor,block+anchor,1)
s=s.replace("status:'covered-design',variants:p.variants.length", "status:'covered-design',designClass:p.designClass||'See Chinese classification',variants:p.variants.length")
s=s.replace('<td>covered / pending review</td>', '<td>covered / pending review${p.designClass?\' · \'+E(p.designClass):\'\'}</td>')
f.write_text(s)
c=read('coverage-english.json');c['revision']=rev;c['remainingSupplement']=m['remainingSupplement']
for p in c['covered']:
 if p['id'] in by:p.update(revision='EN-remaining1',classification=by[p['id']]['classification'],state='covered-design / pending',integrated=False,spec='english/remaining.html#'+p['id'])
write('coverage-english.json',c)
d=read('_authoring/data.json');d['englishDesign']['remainingSupplement']=m['remainingSupplement'];d['englishDesign']['currentRevision']=rev
key='B方向与proposal八页英文重排'
d['coverage']=[x for x in d['coverage'] if x.get('surface')!=key]
d['coverage'].append(dict(surface=key,source='English design / R3-income1',line=0,pages=list(by),status='covered',note='EN-remaining1：8页15个同ID同尺寸英文变体及专属规格。B-01仅1280×720方向稿；其余7页两尺寸。proposal身份不变，pending，未接入/未产品验收。english/remaining.html。'))
write('_authoring/data.json',d)
f=O/'HANDOFF.md';s=f.read_text();section='''
英文定向修订：**EN-remaining1**，入口 [B及proposal英文审核](english/index.html#page=B-01)、[八页专属规格](english/remaining.html)。修订已有8页/15变体，英文总数仍为155页/431变体，不重复计为新增页；保持原page ID、尺寸、缩放与主题。B-01按中文只交1280×720/100%/day一张，其余七页各交1280×720及1920×1080/100%/day。版本化英文审核ID重新pending，旧审核记录不删除、不继承。离线以本目录的english、pages-en及相关assets/authoring一起保留；中文内嵌大文件仍为先前快照，本次未重打包。
'''
if '**EN-remaining1**' not in s:s=s.replace('## 2) 用户已确认',section+'\n## 2) 用户已确认')
section='''
EN-remaining1 覆盖修订（英文设计covered不等于产品实现）：

| 优先级 | 设计分类 | Page ID | 英文交付/未闭合 |
|---|---|---|---|
| P0 | proposal | `CONTROL-LOCKED`、`A-RISK`、`LAY-BROKEN` | 同ID两尺寸；英文covered-design / pending；解锁、风险来源、草稿应用契约待实现与验收 |
| P1 | proposal | `REG-ALERT`、`FLOW-IMPORT`、`FLOW-EXPORT`、`FLOW-IMPORT-ERROR` | 同ID两尺寸；英文covered-design / pending；中控台与文件操作未接入 |
| P1 | 方向proposal | `B-01` | 中文同规格一张；底栏与三卡完整，其他B状态仍not covered |

专属规格明示合成场景而非运行证据：B-01/A-RISK为无结算记录（当前—、累计0）；REG-ALERT为两区域独立示例；LAY-BROKEN为断链预测24发电/0售电/0收入。导入错误只承诺“验证拒绝、替换前未动现有进度”，不能套用于写入/回滚失败。原生文件选择器、英文产品运行与B其他状态的not covered边界不变。15张本轮检查见 `english/remaining-layout-qa.json` 和 `english/remaining-verification.json`；原419张旧检查为历史快照，不替代本次修订检查。
'''
if 'EN-remaining1 覆盖修订' not in s:s=s.replace('## 4) 资源就绪',section+'\n## 4) 资源就绪')
s=s.replace('**尚未完成 / 不得当作现成产品交付**：','- EN-remaining1的八页英文图：`pages-en/<ID>/`；专属文案/数据与边界 `english/remaining-spec.json`，可读卡 `english/remaining.html`，排版参考 `english/remaining.css`、`remaining.js`及 `_authoring/scene-remaining-en.html`。长文重排、不缩字裁字；仅作设计参考，不将原型DOM改写当成产品本地化实现。\n\n**尚未完成 / 不得当作现成产品交付**：') if 'EN-remaining1的八页英文图' not in s else s
s+='\n本轮 EN-remaining1 仅修改八页英文设计、排版和规格、英文/主门户coverage、交接与设计验证记录；未改产品代码、内容、经济或存档，未运行产品，未发测试包、未 commit / PR，未声称英文接入。\n' if '本轮 EN-remaining1 仅修改' not in s else ''
f.write_text(s)
f=O/'english/design-notes.html';s=f.read_text();note='<section><h2>EN-remaining1 · 八页定向修订</h2><p>B-01与七个proposal页共15变体重排；总数仍155页/431变体。B底部命令栏及三卡、风险摘要、草稿三栏和导入导出长文已重新排版。英文pending，未接入产品。</p><p><a href="remaining.html">专属规格与边界</a> · <a href="remaining-verification.json">本轮验证</a></p></section>'
if 'EN-remaining1 ·' not in s:s=s.replace('</body>',note+'</body>') if '</body>' in s else s.replace('</html>',note+'</html>')
f.write_text(s)
print('updated manifest, portals, coverage and six-section HANDOFF')
