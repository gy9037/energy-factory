# b12: writes proposals/<a..e>/proposal.json from the measured run files. Reads only O and read-only references; writes only inside O.
import json
from pathlib import Path
O = Path(__file__).resolve().parent; PR = O / 'proposals'
run_all = json.loads((PR / 'proposals-run-all.json').read_text())['cases']
run_c = json.loads((PR / 'proposals-run-c.json').read_text())['cases']
run_de = json.loads((PR / 'proposals-run-de.json').read_text())['cases']
run_e = json.loads((PR / 'proposals-run-e.json').read_text())['cases']
S = 'research/2026-10-30-ui-design-pack/pending-design-r9d8/sources/'
DEC = 'decisions/2026-11-08-r9g14-followups-offscreen-render.md'
D8 = 'research/2026-11-09-r9g14-claude-dev-batch8-wrap/report.md'
D9 = 'research/2026-11-10-r9g14-claude-dev-batch9-exp04/report.md'
P9 = 'product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r9g14b9/jobs/'
COMMON = {'status': 'review-candidate（设计者不自批；需用户/PM 决定）', 'version': 'R9d8-b12-20261110-v1',
          'pathsRelativeTo': 'R = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle（示意图路径相对 O）'}
def pick(c, keys): return {k: c[k] for k in keys if k in c}

A = {**COMMON, 'id': 'a', 'topic': '差额表区域高度（1280@150 首屏只 1 行、无金额，下方空 29px）',
 'current': {'product': 'P9 matrix-shot 1280x720-150-day-draft：列表 64px 内首行是标题句“差额表（当前预览，实际经营继续；未应用）”（layout_dialog.gd:247），按产品 1280@150 行盒 32px 只放下 1 整行，下方空 29px（D8 §2 B2、§6-1）',
   'design': '本体系 LAY-01 1280@150（B10 pages/LAY-01-1280-150-day-U3，scene.js:102）列表 64 内两行 16/26，无标题句',
   'screenshot': P9 + 'matrix-shot/screens/1280x720-150-day-draft.png'},
 'keyFinding': '按已批行框，64px 列表（上下内距 4）可放 2 整行：R9d4.md:128 LAY 行框 150% 为 28（2×28=56），本体系现稿 26（2×26=52）。产品只剩 1 行的直接原因是（1）行盒 32 而非 LAY 角色 28；（2）首行被一句与页头/页签重复的标题句占去（页头已写“草稿预览 · 未应用 · 经营继续”）。[推断：由规则行与截图得出，产品字号未在本批实测]',
 'options': [
  {'id': 'A1', 'name': '维持 64（R9d §1.2 定值），产品改为按 LAY 角色排行、标题句移出列表', 'detail': '列表行用 R9d4.md:128 LAY 正文 150% 18、行框 ≤28；“差额表（当前预览…）”不再作为列表第一行（页签“差额”+页头已表达；如需保留，放进“详情”层标题）。首屏 2 整行，下方空白 ≤8px',
   'pros': ['不改已批几何（R9d.md:28、R9d4.md:108），左栏建筑区不动', '与本体系现稿一致', '金额汇总始终在右栏“采购与余额”可见（R9d4.md:102），完整差额在“详情”层（R9d.md:63）'],
   'cons': ['单条差额按 R9d4.md:209 模板在 288 宽下约 3 行，首屏仍看不到第一条的金额', '要动产品的列表字号/行盒和标题句位置'],
   'measured': pick(run_all['a1-keep64'], ['listRect', 'visibleWholeLines', 'blankBelowLastLine', 'entryLinesAtThisWidth', 'firstEntryAmountVisible', 'buildScrollH', 'fullBuildCardsVisible']),
   'mockup': 'proposals/a/a1-keep64-LAY-01-1280-150-day-U3.png'},
  {'id': 'A2', 'name': '只在 1280@150 把列表加高到 92（3 行），建筑列表 280→252', 'detail': '左下区 [12,456,288,156]：页签 32 + 列表 92 + 操作行 32；建筑区 [12,76,288,372]，建筑滚动列表 252。左栏总高不变（R9d.md:43）',
   'pros': ['一条 3 行的差额（含金额）首屏完整可见', '建筑区仍有 2 张完整卡（R9d.md:45 要求），第 3 张露出名称行'],
   'cons': ['改已批 R9d §1.2 / R9d4.md:108 的 64 定值，只为 1280@150 一个组合开例外', '建筑列表少 28px', '若差额条目超过 3 行仍看不到金额'],
   'measured': pick(run_all['a2-list92'], ['listRect', 'visibleWholeLines', 'blankBelowLastLine', 'entryLinesAtThisWidth', 'firstEntryAmountVisible', 'buildScrollH', 'fullBuildCardsVisible', 'endPlaceRect']),
   'mockup': 'proposals/a/a2-list92-LAY-01-1280-150-day-U3.png'},
  {'id': 'A3', 'name': '1280@150 列表加高到 120（4 行），建筑列表 280→224', 'detail': '左下区 [12,428,288,184]；建筑区 [12,76,288,344]',
   'pros': ['首屏可见 1 条完整差额 + 下一条首行'],
   'cons': ['同 A2 要改定值，且建筑列表少 56px', '第 3 张建筑卡只露约 10px 上边（与 b 项同类的“露边”问题），见示意图', '收益相对 A2 很小'],
   'measured': pick(run_all['a3-list120'], ['listRect', 'visibleWholeLines', 'blankBelowLastLine', 'entryLinesAtThisWidth', 'firstEntryAmountVisible', 'buildScrollH', 'fullBuildCardsVisible', 'endPlaceRect']),
   'mockup': 'proposals/a/a3-list120-LAY-01-1280-150-day-U3.png'}],
 'basis': [S + 'R9d.md:28（左栏差额/图纸页签区 [12,484,240,128]）', S + 'R9d.md:43（左栏两区总高沿表保持；建筑列表 1280 为 280）', S + 'R9d.md:45（1280@150 至少两张完整建筑卡）',
   S + 'R9d.md:63（列表 64/160；完整差额在详情层滚动）', S + 'R9d4.md:102（采购与余额卡金额五行常驻）', S + 'R9d4.md:108（左下区 1280 页签 y484/h32、列表 y516/h64、操作行 y580/h32）',
   S + 'R9d4.md:128（LAY 专用正文 13/16/18，行框 24/26/28）', S + 'R9d4.md:209（差额行模板）', DEC + ':75（§7(b)5 整行规则保留，首屏空带接受）', D8 + ':44（1280@150 64px 只容一整行 32px，空白 29px）', D8 + ':186（§6-1）',
   'product/energy-factory-art-p2-r2/src/formal/ui/layout_dialog.gd:247（列表标题句，只读）'],
 'recommendation': 'A1',
 'why': '64 的已批定值本来能放 2 整行；空带和“只 1 行”来自产品行盒与重复标题句，不是区域太矮。改几何（A2/A3）要为单一组合破例并压缩建筑列表；而金额汇总已在右栏常驻、完整差额在详情层，首屏不必露出单条金额。若用户坚持首屏看到第一条差额的金额，再选 A2。',
 'note': '示意图在本体系 LAY-01-1280-150-day-U3 页上只改左栏两区的高度和列表内容（DOM 编辑），列表内容用 R9d4.md:209 模板占位符（{id}/{level}/{真实位置}/{金额}），不是真实数据；列表行沿用本体系现稿 16/26；滚动条未画。',
 'mark': '几何为本批实测（Chromium）；产品行盒/字号成因为推断'}

def bunit(k): return run_all[k]['measure']
B = {**COMMON, 'id': 'b', 'topic': '整块隐藏后卡片只露上边框/开口（右栏详情、1920@150 第二排节点卡）',
 'current': {'product': '第八批整行规则把文字行与“小叶卡”（≤2 行的路径节点卡）当单位，卡片背景/边框不计单位（D8 §6-2；r3_style.gd:427 `_leaf_chip`）。FLOW-CANCEL-REPAIR 1280@100：“供电路径”卡标题被整行隐藏，卡上边框露出约 10px；1920@150：路径卡第二排节点被隐藏，竖向箭头和卡体开口露出，下方空 15–50px',
   'screenshots': [P9 + 'r3s4-shot-1280-day/screens/FLOW-CANCEL-REPAIR-1280x720-100-day.png', P9 + 'r3s4-shot-1920-day/screens/FLOW-CANCEL-REPAIR-1920x1080-150-day.png']},
 'options': [
  {'id': 'B0', 'name': '接受现状', 'rule': '卡背景/边框不计单位；只看文字行与小叶卡',
   'pros': ['不改代码'], 'cons': ['露出无内容的卡边或孤立箭头，读起来像渲染残片', '与“不显示被裁半行”的初衷不一致'], 'measured': {'E1': bunit('b-E1')['cur'], 'E2': bunit('b-E2')['cur']}},
  {'id': 'B1', 'name': '卡头为整体单位（推荐）',
   'rule': '（1）卡的上边框 + 上内边距 + 标题行合为一个单位“卡头”；卡头完整放得下才画这张卡（含边框与背景），否则整卡从首屏隐藏；（2）卡内其余行（文字行、节点排）按原整行规则逐个判定；（3）连接装饰（竖箭头、横箭头）归属其后的一排，随那一排显示或隐藏；（4）卡被滚动区裁断时，卡体止于最后一个可见单位的下沿，下边开口、不画假下边框；（5）卡背景本身不是单位，不单独露出；（6）滚动区底部空白 ≤ 一个单位高，按 §7(b)5 接受（滚动条可见）',
   'pros': ['不再露出空卡边/孤立箭头', '能显示的标题与首排照常显示，空白不变大', '规则只依赖现有单位判定，易断言（卡头矩形 ⊆ 可见区，或整卡不可见）'],
   'cons': ['产品需把“卡头”加入整行判定，并处理箭头归属', '卡底开口的观感需在 Godot 复看'], 'measured': {'E1': bunit('b-E1')['head'], 'E2': bunit('b-E2')['head']}},
  {'id': 'B2', 'name': '整卡单位', 'rule': '卡片整体放得下才显示，否则整卡隐藏',
   'pros': ['规则最简单'], 'cons': ['E2 中本可显示的标题+首排也被隐藏，空白从 29 变为 120px', '比可视区高的卡永远无法满足，需另设例外'], 'measured': {'E1': bunit('b-E1')['whole'], 'E2': bunit('b-E2')['whole']}}],
 'basis': [DEC + ':75（§7(b)5 整行规则保留；滚动条可见，首屏空带接受）', DEC + ':125（§12.3 B2 滚动区首屏末行被遮）', D8 + ':40（whole_line_boxes 小叶卡整体为单位）', D8 + ':187（§6-2）',
   D9 + ':32-33（R1 按字形墨迹带判定整行）', S + 'R9d4.md:51（主界面路径卡：标题 y8/h28，上下两排节点，竖箭头槽 y96/h12）', S + 'R9d4.md:100（草稿路径卡同结构）'],
 'recommendation': 'B1',
 'why': 'B1 去掉露边与孤立箭头，同时不像 B2 那样把本可显示的内容一起藏掉；判定口径可以写成断言：每张卡要么卡头完整在可见区内，要么整卡不可见；箭头与其后一排同显同隐。',
 'mockups': ['proposals/b/b-E1-schematic.png', 'proposals/b/b-E2-schematic.png'],
 'note': '本体系没有选中设备右栏（selection panel）页，所以是局部示意，不是整页设计稿；文字行为占位，路径卡结构按 R9d4.md:51，节点状态“健康”（§8.3）。E1 模拟 1280@100（宽 304，正文 14/21），E2 模拟 1920@150（宽 440，正文 20/28）。',
 'mark': '示意几何为本批实测（Chromium 局部示意）；与产品截图的对应为推断'}

def cm(k): return pick(run_c[k], ['panel', 'rightColumnCoveredPct', 'toolbarCoveredPct', 'topBarOverlap', 'statusBarOverlap', 'bodyFont', 'cjkCharsPerLine', 'chapterRowsHiddenWhole', 'modalMask'])
C = {**COMMON, 'id': 'c', 'topic': '1280@125/150 教程浮窗位置',
 'current': {'product': '第八批规则：浮窗宽放得进导航栏与右栏之间就在其间居中，否则整窗居中（D8 §2 B2b）。1280@125 盒 [156,45]–[1123.5,675]，盖住地图标题右半；1280@150 盒 [75,24]–[1203.8,696]，覆盖整条工具条并压住右栏（D9 §6）。浮窗非模态，无遮罩',
   'screenshots': [P9 + 'matrix-shot/screens/1280x720-125-day-tutorial.png', P9 + 'matrix-shot/screens/1280x720-150-day-tutorial.png', P9 + 'matrix-shot/screens/1280x720-100-day-tutorial.png（100% 已在两栏之间，对照）'],
   'originalDesign': 'research/2026-10-30-ui-design-pack/pages-r3/TUT-02/mockup.png：原 TUT 稿是 1280@100 中心模态（约 [120,24,1040,672]，有遮罩，右栏在遮罩下）；该稿 data.json 记为“设计仍待审核”'},
 'feasibility': '可放区（地图列内、工具条下、状态栏上，各留 8）：1280@125 = [72,116,864,564]，1280@150 = [72,116,856,564]（R9d4.md:15、:21-22 推出）。正文按 R9d4.md:120 的 16/24、18/28 不缩字，正文宽 816/808，约 50/44 个汉字一行；右栏宽 336/344 时只有 15–16 字一行。',
 'options': [
  {'id': 'C0', 'name': '接受现状（整窗居中）', 'pros': ['不改'], 'cons': ['非模态面板盖住右栏 52.5%/77.9%、工具条 89.5%/98.7%（示意实测），150% 还压住顶栏 32px、状态栏 8px'],
   'measured': {'125': cm('c-125-c0'), '150': cm('c-150-c0')}, 'mockups': ['proposals/c/c0-A-01-1280-125-day-tutorial.png', 'proposals/c/c0-A-01-1280-150-day-tutorial.png']},
  {'id': 'C1', 'name': '地图列内（推荐）', 'rule': '浮窗可放区 = 左导航右缘 +8 至 右栏左缘 −8、地图工具条下缘 +8 至 状态栏上缘 −8；宽 = min(现宽, 可放区宽)，高 = min(内容高, 可放区高)；不缩字号，超出部分在正文滚动，章节/行按整行规则；100% 与 1920 现行位置不变（它们已在两栏之间）',
   'pros': ['右栏（收入、供电路径、概况）和工具条全部可见，教程提到的对象可对照看', '与第八批 100%/1920 的“两栏之间”规则同一口径，只是宽度改为随可放区收窄', '不压顶栏/状态栏，不改字号'],
   'cons': ['每行字数少（125% 50 字、150% 44 字），长行与定位按钮行会多折一行，滚动更多', '首启状态入门条（y572–688）与浮窗同时可见时会被盖住一部分（D9 §6 已记，现状同样存在）'],
   'measured': {'125': cm('c-125-c1'), '150': cm('c-150-c1')}, 'mockups': ['proposals/c/c1-A-01-1280-125-day-tutorial.png', 'proposals/c/c1-A-01-1280-150-day-tutorial.png']},
  {'id': 'C2', 'name': '按模态处理（加遮罩，尺寸用 R9d4 §5 EXP 定值）', 'rule': '125/150 打开教程时加 #030C12B8 遮罩，面板 [80,40,1120,640] / [40,24,1200,672]',
   'pros': ['与原 TUT 设计稿的中心模态一致', '覆盖右栏属于模态正常覆盖，与 EXP-g（§13.3）同一口径'],
   'cons': ['把非模态面板改成模态是行为变化（打开时不能操作地图），超出单纯排版；第八批对 g03-007 的处理方向是“不压右栏”', '150% 仍压顶栏 32px、状态栏 8px（在遮罩下）'],
   'measured': {'125': cm('c-125-c2'), '150': cm('c-150-c2')}, 'mockups': ['proposals/c/c2-A-01-1280-125-day-tutorial.png', 'proposals/c/c2-A-01-1280-150-day-tutorial.png']},
  {'id': 'C3', 'name': '停靠右栏内', 'rule': '面板放进右栏 [右栏x+8,64,右栏w−16,616]，打开时替换右栏内容',
   'pros': ['地图完全可见'], 'cons': ['正文一行只有 15–16 个汉字，章节说明折成 3–4 行，150% 首屏只放下 4 章', '打开时右栏收入/路径被替换，失去对照', '右栏宽是给卡片定的，不是给阅读长文定的'],
   'measured': {'125': cm('c-125-c3'), '150': cm('c-150-c3')}, 'mockups': ['proposals/c/c3-A-01-1280-125-day-tutorial.png', 'proposals/c/c3-A-01-1280-150-day-tutorial.png']}],
 'basis': [S + 'R9d4.md:15（顶栏 56、左导航 64、状态栏 32 于 y688、地图工具条 52）', S + 'R9d4.md:17-22（A-01/A-05 125/150 右栏与地图列 x/w）', S + 'R9d4.md:120（正文 16/24、18/28，不缩字）', S + 'R9d.md:32（不降低设置字号来塞内容）',
   S + 'R9d4.md:154（模态遮罩 #030C12B8）', S + 'R9d4.md:158-163（EXP 六组合定值）', S + 'R9d3.md:88（教程入口条：不能盖右栏）', D8 + ':50（B2b g03-007：浮窗两栏之间居中，放不下仍整窗居中）', D8 + ':188（§6-3）', D9 + ':85（§6 浮窗盒子坐标）'],
 'recommendation': 'C1',
 'why': '可放区宽 864/856 足够放下不缩字的正文（44–50 字一行），这是唯一同时不压右栏、不压工具条、不改交互语义的做法，并沿用第八批已在 100%/1920 生效的规则口径。C2 若被采纳，需要 PM 先确认教程改为模态。',
 'note': '示意在本体系 A-01 高缩放外壳（scene.html?page=MAIN）上叠一个示意教程面板；面板内容取自 _authoring/data.json 的 TUT-01–08 正文，标题“教程”，只为表达位置与可读宽度，不是教程页设计稿。C0 的矩形取自 D9 §6 的产品坐标（只画矩形，未描摹产品外观）。',
 'mark': '位置与覆盖率为本批实测（Chromium 示意）；Godot 中折行与滚动量待产品实测'}

# d: per-item verdicts
de = {(r['case'], r['variant'], r['width']): r for r in run_de['de-measure']['results']}
def tails(case, var): return {f"{w}/{f}": [t['tailEm'] for t in de[(case, var, w)]['tailsGe2em']] for w, f in [[788, 15], [897, 16], [920, 18], [889, 17], [1041, 20]]}
W2 = [
 ('W2-1', '设置状态行（settings_panel.gd:250-253）', '…默认：界面 100%、主题自动（经营时间）。', '…主题自动（经营时间）', '接受', '产品自有状态行（不在 SET 设计稿）；状态行去句号与其他状态/提示行写法一致，不改语义'),
 ('W2-2', '风险说明（formal_main.gd:57-59）', '只升不降。超过 100 热量后，', '只升不降。热量超过 100 后，', '接受', '语义不变；“热量”前置后单位仍明确，避免“100 热量”整块造成 3 em 行尾'),
 ('W2-3', '破产结局正文（overview_panel.gd:479-480）', '经营停止（本轮救助已使用）；', '经营停止，本轮救助已使用；', '接受', '括注改为分句，事实与顺序不变'),
 ('W2-4', '地形说明（information_shell.gd:990-992）', '扩建按顺序逐块开放（3 段）。', '扩建分 3 段，按顺序逐块开放。', '接受', '段数前置，信息量相同且更易读；与 R9d2.md:25“接原有真实扩建说明”不冲突'),
 ('W2-5', '草稿操作说明（layout_dialog.gd:1089-1090）', '单击草稿中的设备选中，或方向键移动格光标、Enter 选中；', '…选中，也可用方向键移动格光标、Enter 选中；', '接受', '原句“或方向键”缺动词，新句补成完整并列；操作语义不变')]
W3 = [
 ('W3-1-H02', 'H02 第 3 段', '列是 A–Z，之后是 AA–AJ', '列是 A–Z 和 AA–AJ', '其他改写：列依次是 A–Z、AA–AJ', '“和”丢了“A–Z 之后才是 AA–AJ”的顺序含义；“依次”保留顺序，Chromium 五个宽度均无 ≥2 em 行尾（原文在 920/18、1041/20 有 4.05/4.99 em，与 D8 Godot 4.00/4.95 吻合）。须产品 Godot 探针复测；若不干净则接受产品现文'),
 ('W3-2-H04', 'H04 第 2 段', '只表示开始产点：1 研究点时', '只表示已开始产点：有 1 研究点时', '接受', '加“已”“有”不改语义，更通顺'),
 ('W3-3-H05', 'H05 第 1 段', '每座设备单独付费升级', '每座设备需单独付费升级', '接受', '“需”强调义务，与原意一致'),
 ('W3-4-H05', 'H05 第 1 段', '（向上取整）。', '，向上取整。', '接受', '括注改逗号，取整仍只作用于前一句的升级价；Godot 下原文 2.94/2.70 em'),
 ('W3-5-H09', 'H09 第 1 段', '不保存钱', '不保存金币', '接受', '与游戏货币名及本设计包 LAY 保存图纸页“不保存金币”（_authoring/data.json）一致'),
 ('W3-6-H10', 'H10 第 1 段', '实际退款在成交时重新计算：该台实际建造价×10%×剩余寿命／寿命上限（向下取整）', '实际退款在成交时按该台实际建造价×10%×剩余寿命／寿命上限重新计算（向下取整）', '接受', '公式、取整与时点不变；只改语序'),
 ('W3-7-H12', 'H12 第 2 段', '从经营 06:00 开始', '从经营时间 06:00 开始', '接受', '与本段首句“经营时间决定…”用词一致'),
 ('W3-8-H14', 'H14 第 2 段', '明确阅读确认', '明确的阅读确认', '接受', '加“的”不改语义'),
 ('W3-9-H14', 'H14 第 2 段', '只表示“导览已阅”，', '只表示导览已阅，', '接受', '本设计包 TUT-08 正文已写作“只表示导览已阅”（无引号），两处统一')]
D = {**COMMON, 'id': 'd', 'topic': 'W2 5 处 / W3 9 处文案（D8 §2）', 'standard': DEC + ':124（§12.2 断行标准）、:125（§12.3 消除连接保护造成的行尾空白）',
 'method': '逐条对照设计原文（_authoring/data.json pages[H02/H04/H05/H09/H10/H12/H14].body、TUT-08.body；W2 五处为产品自有文案，设计包无原文）与产品现文（help_panel.gd:57-69，只读），看是否改了规则语义或数值；W3 另用 Chromium + 同款思源字体在 D8 的五个宽度/字号复测行尾（近似 R3.cjk 连接，非 Godot）',
 'chromiumVsGodot': 'Chromium 与 D8 Godot 结果在 H02、H09、H10、H12、H14“明确的”上吻合（误差 ≤0.1 em）；在 H04“已开始产点”、H05“，向上取整”、H14 引号上不吻合（Chromium 更宽松或更严）。因此 Chromium 只作旁证，取舍以 D8 Godot 实测为准，替代文案须由产品探针复测。',
 'W2': [{'id': i, 'where': w, 'before': b, 'after': a, 'verdict': v, 'why': y} for i, w, b, a, v, y in W2],
 'W3': [{'id': i, 'where': w, 'design': d, 'product': p, 'verdict': v, 'why': y, 'chromiumTailsGe2em': {'design': tails(i, 'design'), 'product': tails(i, 'product'), **({'alt1': tails(i, 'alt1'), 'alt2': tails(i, 'alt2')} if i == 'W3-1-H02' else {})}} for i, w, d, p, v, y in W3],
 'options': [{'id': 'D1', 'name': '全部接受产品改写（14 处）', 'pros': ['不再改代码'], 'cons': ['H02 丢失顺序含义']},
             {'id': 'D2', 'name': '13 处接受，H02 改为“列依次是 A–Z、AA–AJ”（推荐）', 'pros': ['保留 A–Z→AA–AJ 的顺序', 'Chromium 五宽度无 ≥2 em 行尾'], 'cons': ['需产品 Godot 探针复测一处']},
             {'id': 'D3', 'name': '全部回到设计原文，接受 2–5 em 行尾', 'pros': ['与设计原文逐字一致'], 'cons': ['与 §12.3 消除行尾空白的要求冲突；9 处在 Godot 中有 2.0–4.95 em 行尾（D8 W3 表）']}],
 'recommendation': 'D2', 'mockups': ['proposals/d/d-H02-920-18.png', 'proposals/d/d-H02-1041-20.png'],
 'basis': [DEC + ':124-125', D8 + ':62-99（W2 表 :62-76、W3 表 :78-99）', D8 + ':189（§6-4）', 'research/2026-10-30-ui-design-pack/_authoring/data.json（pages H02/H04/H05/H09/H10/H12/H14/TUT-08 body，只读）', 'product/energy-factory-art-p2-r2/src/formal/ui/help_panel.gd:57-69（只读）'],
 'mark': '语义判断为设计判断（待审）；行尾数值：Chromium 为本批实测，Godot 数值引自 D8'}

es = run_e['e-search']
E = {**COMMON, 'id': 'e', 'topic': 'H04“赚。”、H05“整。”段末单字（Godot 920/18）',
 'current': 'D8 §2 W3：恢复设计原文后，H04 第 1 段末行“赚。”、H05 第 1 段末行“整。”在 920/18 为单字；§12.2 标准不计（D8 §6-5）',
 'options': [
  {'id': 'E1', 'name': '接受', 'pros': ['与 §12.2 标准一致，不改任何东西'], 'cons': ['段末单字在帮助正文中显眼，是常见排版瑕疵']},
  {'id': 'E2', 'name': '段末两字连排（排版规则，不改文字）（推荐）', 'rule': 'R3.cjk 对每段末尾：最后一个汉字与其前一个汉字之间加 U+2060（不可断），使段末行至少两个汉字 + 标点；只作用于段末，不恢复词表',
   'pros': ['不改文案和语义，所有页面统一生效，不依赖具体宽度', f"Chromium 演示：H04 在宽 {es['E-H04']['W']}、H05 在宽 {es['E-H05']['W']}（Chromium 首个复现单字的宽度）由单字变为“少赚。”“取整。”，未新增 ≥2 em 行尾；五个产品宽度下两段也无新增行尾"],
   'cons': ['把一个字移到下一行，上一行行尾会多 1 em，个别宽度可能触发 ≥2 em 行尾，须产品对 14 页 × 六宽度复测', 'Chromium 在 920 不复现 Godot 的单字，示意宽度不是产品宽度']},
  {'id': 'E3', 'name': '逐处微调文案', 'detail': '如 H04 回到第七批“科研也不会让你少赚”，H05 用“（向上取整）”', 'pros': ['只影响两处'], 'cons': ['第八批刚按 W3 恢复设计原文，又改回会反复', '只对当前宽度有效，换宽度可能在别处出现单字']}],
 'measured': es, 'recommendation': 'E2', 'mockups': ['proposals/e/e-E-H04-widow-W900.png', 'proposals/e/e-E-H05-widow-W889.png', 'proposals/e/e-H04-H05-920-18.png（920/18 Chromium 不复现单字，作对照）'],
 'basis': [DEC + ':124（§12.2）', D8 + ':87、:90（H04/H05 恢复原文与段末单字）', D8 + ':190（§6-5）'],
 'mark': 'E2 效果为 Chromium 演示（推断其在 Godot 中同样有效）；待产品实测'}

for k, v in {'a': A, 'b': B, 'c': C, 'd': D, 'e': E}.items():
    (PR / k).mkdir(exist_ok=True); (PR / k / 'proposal.json').write_text(json.dumps(v, ensure_ascii=False, indent=1))
print('ok')
