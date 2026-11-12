from pathlib import Path
import json
O=Path(__file__).resolve().parents[1];A=O/'_authoring'
d=json.loads((A/'data.json').read_text());qa=A/'qa-summary.json'
if qa.exists():d['qa']=json.loads(qa.read_text())
js='const D='+json.dumps(d,ensure_ascii=False,separators=(',',':')).replace('<','\\u003c')+';'
scene='<!doctype html><html lang="zh-CN"><meta charset="utf-8"><title>Energy Factory 设计画布</title><style>'+((A/'scene.css').read_text()+(A/'revision.css').read_text()+(A/'revision3.css').read_text())+'</style><body><script>'+js+'</script><script>'+((A/'scene.js').read_text().replace('document.body.innerHTML=main();',(A/'revision.js').read_text()+'\n'+(A/'revision3.js').read_text()+'\ndocument.body.innerHTML=main();')+'\nrevisionFinish();revision3Finish();')+'</script></body></html>'
(A/'scene.html').write_text(scene)
html='''<!doctype html><html lang="zh-CN"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Energy Factory · 全界面设计审核</title><style>'''+(A/'portal.css').read_text()+'''</style></head><body>
<header class="top"><div class="topline"><div class="brand">ENERGY FACTORY / 设计审核</div><div class="metrics" id="metrics"></div><div class="topright"><button id="export" class="primary">导出审核 JSON</button><button id="copy">复制 JSON</button><button id="import">恢复审核 JSON</button><input id="importFile" class="hidden" type="file" accept=".json,application/json"></div></div><div class="toolbar"><div class="tabs"><button data-tab="feedback">10 项反馈</button><button data-tab="design">全部设计</button><button data-tab="assets">资源图库</button><button data-tab="coverage">覆盖表</button><button data-tab="decisions">待决问题</button><button data-tab="evidence">交付记录</button></div><input id="search" type="search" placeholder="搜索名称 / ID / 状态 / 来源…" aria-label="搜索设计与资源"><select id="filter" aria-label="审核状态筛选"><option value="all">全部审核状态</option><option value="pending">pending · 待审核</option><option value="confirmed">confirmed · 已确认</option><option value="rejected">rejected · 已驳回</option><option value="needs-fix">needs-fix · 需修改</option></select><small id="storage"></small></div></header>
<div class="layout"><aside class="sidebar" id="sidebar" aria-label="分类导航"></aside><main class="content" id="content"></main></div>
<dialog class="dialog" id="lightbox" aria-labelledby="lightTitle"><div class="lighthead"><strong id="lightTitle"></strong><button id="original">适应 / 原尺寸</button><button id="closeLight" autofocus>关闭（Esc）</button></div><div class="lightbody" id="lightbody"></div></dialog>
<dialog class="dialog" id="copyDialog" aria-label="手动复制审核 JSON"><div class="lighthead"><strong>剪贴板不可用，请复制以下 JSON</strong><button id="copyClose">关闭</button></div><textarea class="exporttext" id="copyText" aria-label="审核 JSON"></textarea></dialog><div class="notification hidden" id="notification" role="status"></div>
<script>'''+js+'const LIVE_TEMPLATE='+json.dumps(scene,ensure_ascii=False).replace('<','\\u003c')+';</script><script>'+(A/'portal.js').read_text()+'''</script></body></html>'''
(O/'index.html').write_text(html)
print('assembled',len(d['pages']),'pages',len(html),'bytes')
