# R9g14 Claude 产品第十批（落实 batch-12 设计方案 A1/B1/C1/D2/E2）：交付报告

- 任务：/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/tasks/UI-IMPL-R3-R9g14-CLAUDE-DEV-BATCH10-DESIGN.md
- 执行者：Claude CLI，claude-opus-5-5。原会话 7b628107-3048-4225-a426-9a4b049fe62f（21:07–22:14:53，API 499 中断，exit 1）完成 A1/B1/C1/D2 实现与 commit、E2 探针并停止、新增断言、headless presuite、/tmp GUI 自检；续做 cont1 a2920e8b-9a09-4877-b63f-73a2dd44579f（22:25 起）核对现状、代记原窗口结束、领新窗口、完整 suite、截图清单、本报告、交接。续做者没有重做已 commit 步骤。
- 仓库 P=/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2，分支 feature/ui-r9g14-batch10-design，基线 a500c270176e2414e1c8fd4f5e6ada6932563469（feature/ui-r9g14-batch9-exp04）。无 push、PR、merge。
- 状态：review。**未自我验收，未宣称视觉通过。**标记：已验证 = 有探针/测试/截图输出；推断 = 依据代码阅读。

## 0. Commit

| 项 | SHA | 文件 |
|---|---|---|
| A1 | cac665bbd08f20e1e0e92bf4a9b772196e99bf37 | src/formal/ui/layout_dialog.gd |
| B1 | a50822c49c780f6213b12650cfee333212d481f2 | src/formal/ui/r3_style.gd、src/formal/ui/supply_path.gd |
| C1 | faa24e733d9cc884a712972645c14af78b0b5587 | src/formal/ui/tutorial_panel.gd、src/formal/formal_main.gd、tests/formal/ft10_12slot_runner.gd |
| D2 | b01bf23a271bfc2436ead99b1b6ac804c5056e9c | src/formal/ui/help_panel.gd、tests/formal/ui_r3_s1_runner.gd |
| 测试 | a465e3821f379bdcde70cd33309fad60231fdbd9（HEAD） | tests/formal/ui_r3_s1_runner.gd、tests/formal/ft10_12slot_runner.gd |
| E2 | 无（停止，未提交；diff 另存 O/e2-stopped/e2-r3_style.diff） | — |

## 1. 逐项 before / after

### A1 差额表 1280@150（已验证：探针 p1→p2，GUI 自检裁切）
- before：layout_dialog.gd:246-249（a500c270）在差额列表内首行放标题句“差额表（当前预览，实际经营继续；未应用）”，1280@150 该句 lh 32、两行占 67 px，ScrollContainer 41 px（clip 64，整行 margin 23），首屏 0 行数据；DiffTotals/DiffTable lh 30（100/125 为 24/20、27/24）。
- after：layout_dialog.gd:246-249 删除标题句（选“删掉”：页头副标题已是“草稿预览 · 未应用 · 不扣款 · 经营继续”，页签已是“差额”，内容完全重复；详情弹窗标题不变）；layout_dialog.gd:681-686（_r3_skin，R3.muted(bp_used) 之后）DiffTotals/DiffTable 的 line_spacing = LAY 行框 24/26/28 − 字体高，字号不变（13*s）。差额列表区仍 64，不改 R9d 定值、不压缩建筑列表。
- 结果（p2）：1280@150 首屏 2 整行（墨迹 521–545、549–573，可见底 577）；1280@100 2 行（步距 24）、1280@125 2 行（26）；1920@100/125/150 数据行 6/6/5（改前 4/?/2）。无组合变差。首条金额仍不可见为已知结果（R03）。
- GUI 发现（不改，列入第 6 节）：1280@150 首屏第一行“采购支出 0 金币 · 出售回收 0”/第二行“金币”——数字与单位被拆开。DiffTotals 为 AUTOWRAP_ARBITRARY 且未经 R3.cjk，属既有换行问题，A1 后进入首屏可见。

### B1 卡片只露上边框（已验证：探针 p1→p3、headless 反证、GUI 自检裁切）
- before：r3_style.gd whole_line_boxes 只收文字行；FLOW-CANCEL-REPAIR 1280@100 SupplyPath 卡顶 568、可见底 584 → 露卡上沿 16 px（标题 580–603 被隐藏）；1280@125 卡顶 586、可见底 598 → 露 12 px；1920@150 首排 788–842、第二排 870–924、可见底 870 → 第二排隐藏但竖箭头（846.5–865.5，画在 grid 上）孤立可见。
- after：r3_style.gd:394-398、:406-416、:426-481（whole_line_boxes 加卡头单位：_drawn_card / card_head / label_line_boxes / whole_line_cards，及节点自报单位 whole_line_units）；r3_style.gd:555-566（whole_lines_fit：卡被切时 cut 收到卡内最后可见单位墨迹下沿）；supply_path.gd:272-281（whole_line_units：第二排单位自第一排下沿起，↓箭头归属第二排）。
- 结果（p3）：1280@100 可见底 568 = 卡顶（整卡隐藏）；1280@125 586 = 卡顶；1920@150 可见底 842 = 首排下沿（第二排与↓箭头隐藏，卡底开口，下方空 72）；1280@150、1920@100、1920@125 不变（卡完整或不被切）。
- 审查 R04 四点：
  1. 卡头高度 = 上边框 + 上内边距（StyleBox content_margin_top，探针 sb_top）+ 标题行（到墨迹下沿；探针 first_label）。实测 SupplyPath：1280@100 12+23 = 35（568→603）；1280@125 8+28 = 36（586→622）；1280@150 8+30 = 38（606→644）；1920@100 12+23 = 35（585→620）；1920@125 14+25 = 39（658→697）；1920@150 15+29 = 44（740→784）。卡头在 boxes 中是一个整体单位：要么完整可见，要么 cut 退到卡顶（整卡不可见）。
  2. 开口卡底画法：不改卡背景 StyleBox，而是把滚动区可见底（clip margin_bottom）收到卡内最后可见单位墨迹下沿（ceil）。卡自己的下边框与其下的卡背景在裁切线下，不绘制；被切卡下方是 clip 外的面板底色（1920@150 空 72 px），因此不出现假下边框或空卡底条。
  3. 滚动位置：whole_lines_fit 只确定首屏（clip 底 margin）和滚到底（ScrollContainer 顶 pad，boxes 含卡头单位，故滚到底时顶端卡头同样不被切）；滚动中途为像素级自由滚动，不保证整行/整卡——与第八批整行规则一致（第八批只管首屏与末位）。理由：中途位置由用户拖动任意决定，强制吸附需改滚动行为，超出本批范围。（推断：代码 r3_style.gd:534-590；中途位置未截图验证）
  4. 行内横向箭头：SupplyPath 的箭头作为其后节点的一部分进入单位（第二排单位从第一排下沿起，含其间的↓箭头）；同排横向箭头与该排节点在同一单位中，同显同隐。断言见第 4 节。
- 复核页：FLOW-CANCEL-REPAIR 1280@100、1920@150 GUI 自检裁切（O/gui-selfcheck/crops）；第八批接入的全部滚动区由 ft10_12slot_runner.gd shot() 每张截图（滚动 0）跑 b10_card_bad() 断言覆盖（完整 suite 全部 12SLOT 截图）。

### C1 1280@125/150 教程浮窗（已验证：探针 c1a、headless、GUI 自检裁切）
- before（a500c270）：1280@125/150 教程盒子按第九批 R2 居中在地图列工具条下，与右栏重叠。
- after：tutorial_panel.gd:230-245、:271-287（_fit 增 c1_area：可放区 = 左导航右缘 +8 到右栏左缘 −8、地图工具条下缘 +8 到状态栏上缘 −8；宽 = min(现宽, 可放区宽)，高 = min(内容高, 可放区高)，不缩字，正文内滚动，非模态）；formal_main.gd:1612（avoid_bottom = StatusBar）。
- 结果（c1a）：1280@125 可放区 = 盒子 = [72,116,936,680]（导航右 64+8、右栏左 944−8、工具条下 108+8、状态栏上 688−8）；1280@150 [72,116,928,680]（右栏 936）；正文无被切行。1280@100 [77,114,937,674] 与 1920 三档 [530,260,1390,820]/[476,225,1443.5,855]/[227,172,1355.8,907] 与第九批一致。
- 与示意图冲突：batch-12 示意 125% 可放区 [72,116,864,564] 与产品实际右栏/状态栏位置不同，按任务表规则取产品实测节点。
- GUI 发现（不改，列入第 6 节）：1280@150 收窄后正文一行以“：”开头——教程标签 AUTOWRAP_ARBITRARY 且未经 R3.cjk，既有换行方式。

### D2 H02 文案（已验证：Godot 探针 de1 五宽度）
- before：help_panel.gd:57 H02“列是 A–Z 和 AA–AJ”。
- after：help_panel.gd:59“列依次是 A–Z、AA–AJ”（注释 :50-51）。13 处 W2/W3 文案不改。
- 探针（第八批 W3 五宽度/字号 788/15、897/16、920/18、889/17、1041/20）：0 问题（无 ≥2 em 行尾、无行首标点、无段末单字）；该段五宽度均一行排完，末行余量 1.67/5.19/0.22/1.41/1.20 em。不回退。

### E2 段末两字连排 —— 停止（已验证：探针 de1、全页探针 pe2）
- 改前 grep 全部 R3.cjk 调用点（src）：help_panel.gd:76、:460、:572；settings_panel.gd:253；information_shell.gd:433、:992、:1020、:1036、:1126、:1127；overview_panel.gd:466、:480；layout_dialog.gd:1064；selection_panel.gd:552、:559、:649；tests：ui_r3_s1_runner.gd（详见 progress.md 21:36:22）。
- 规则按任务表临时实现于 R3.cjk（段末汉字与前一汉字之间加 U+2060）。段末单字消除（H04“赚。”、H05“整。”不再出现），但**新增第 12 节第 4 条（≥2 em 行尾）失败 7 条**（pe2，/tmp/r9g14b10-rte2，16276 checks / 25 failures）：
  - SET-DAY 设置状态行 1280@150、1920@150：2.50 em（“间）”变“时间）”）；
  - REG-DETAIL 1920@100：2.44 em（“扩建也不会收费买/它们”）；
  - REG-LOCKED 1920@150、FLOW-ACTIVATE 1920@150：2.39 em（“设备搬/过来。”）；
  - 帮助 H04 920/18（及 1280@150）：2.11 em（“时，科研不会让你”）；H05 920/18（及 1280@150）：2.72 em（“×1.6，向上”/“取整。”）。
  - 其余 18 条为研究效果文本逐字比较（RES-LOCKED 等 6 页 × 3，WJ 进入“发电⁠厂”），属测试期望问题，非版式失败。
- 按任务表“若某处因连排新增失败，停下写进报告，不自行改文案”：E2 停止，src 不含 E2，diff 另存 O/e2-stopped/e2-r3_style.diff。
- 例外清单（规则不适用的段，帮助正文探针中遇到）：H02 第 3 段“…行从 1 起。”段末“起”前为 NBSP（前一字非汉字，不改）。其他调用点的例外段未逐一列全（E2 已停止）。
- **需设计决定**：E2 是否接受上述 7 处 ≥2 em 行尾换取段末无单字，或改文案/改规则。

## 2. 与示意图 / 第 16 节的差异
- C1 可放区按产品实测节点（见上）。
- A1 标题句选择删除而非并入页头（页头与页签已有同义信息）。
- E2 未落实（停止）。

## 3. 测试与旧断言变更
- 旧断言（改为新期望，未删）：
  1. tests/formal/ft10_12slot_runner.gd:608（C1；ensure_control_visible 在 :615）：旧“1280@150 滚到底时全部 6 个 TUT-08 定位按钮在屏内” → 新：C1 放置时为“每个定位按钮可滚动到并可点”（ensure_control_visible），非 C1 时仍为滚到底全部可见；另加一条记录。原因：盒子收窄到 856 宽后定位按钮换行，滚到底时 F01–F04 在视口上方。
  2. tests/formal/ui_r3_s1_runner.gd:4014（D2；现行 :4018）：bc["H02"].contains("A–Z 和 AA–AJ") → contains("列依次是 A–Z、AA–AJ")。
- 新增断言：ui_r3_s1_runner.gd:4187-4306 case_r9g14b10（入口 --case=r9g14b10、r9g14、全量；A1 1280@150 首屏 2 整行无被切行、标题句不在列表；B1 卡头完整或整卡不可见、可见箭头所属排可见、被裁卡无假下边框；C1 两组合盒子在可放区内、不压右栏/工具条/顶栏/状态栏、正文无被切行；D2 H02 文本；E2 停止记录）；ft10_12slot_runner.gd:937-969 b10_card_bad() 与 :1026-1031 shot() 每张截图（滚动 0）B1 卡片断言。
- 反证：/tmp/r9g14b10-rte2 换回 a500c270 的 r3_style/supply_path → case r9g14b10 2 failures（FCR 1280@100/125 head cut + card strip；O/headless-cases/b10-negative-old-r3style）。改后 289/0（O/headless-cases/b10）。
- 断言与截图一致性复核方法：GUI 自检后由本批执行者裁切截图局部（O/gui-selfcheck/crops）目视，对照探针几何数值（卡顶/可见底/墨迹带像素行）。
- 未逐项复核：E2 单元用例未加入（E2 停止）；“全部调用点无段末单字”断言未加入（同上）。

## 4. 运行结果
- headless presuite pre1（/tmp/r9g14b10-pre1，commit a465e382 前后同内容）：a1 1026/0、matrix 3393/0、spec 461/0、ft03ui 206/0、art 337/0、ft07ui 20272/0、settings 143/0、notify 137/0、tutorial 225/0、help 660/0、sale 319/0、details 56/0、firstrun 46/0、pages 52/0；r3s1 2291/3、r9g14 1598/3（均为已知 b6 运行位置检查，在 /tmp 副本中运行时出现，非产品失败）。
- GUI 自检（原会话窗口内）：q1 ui_r3_s1 --job=shots FCR/LAY-04/LAY-01 day 1068/0；q2 12SLOT --job=shots 3805/0（/tmp/r9g14b10-gui）。
- 完整 suite：
  - 第一次 suite-r3r9g14b10（22:26:36–22:58:51，commit a465e382）：**FINAL False，exit 1**。27 个子运行 0 failures；r3s1-shot-1920-night 在 STATE-HALT（22:41:13 最后一张）之后、STATE-BANKRUPT 处无输出，达 harness 600 s 上限，被 harness 自身终止（exit -9，timeout True，60/105 张，checks None）。同批 1920-day 99.7 s，第九批 1920-night 96.5 s。目录保留：/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r9g14b10。
  - 限定复现 c1bk（/tmp/r9g14b10-rt，--wins=1920 --themes=night --pages=STATE-HALT,STATE-BANKRUPT,STATE-OFFLINE）：352/0，14 s，**未复现**（/tmp/r9g14b10-gui/c1bk）。原因未查明（推断：偶发卡住；也不能排除只在整页序列中出现的状态相关卡住，例如整行适配反复触发重排——未验证）。
  - 重跑 suite-r3r9g14b10-r2（23:00:13–23:23:08，代码不变 a465e382）：**FINAL True，exit 0**，28 子运行（含 import）error gate 全部 pass，77453 checks / 0 failures；r3s1-shot-1920-night 94.4 s、3600/0。
  - final-integrity：/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r9g14b10-r2/final-integrity.json，sha256 24a80271da4031a7bfc938089f6a274c8441c99a8e478e41b838869f6c6e1378（pass True，source_unchanged True，head a465e382）。

## 5. 截图清单
O/screenshots.json：1147 行（suite-r3r9g14b10-r2 全部 PNG，字段 job、page、window、scale、theme、path、sha256；unparsed 0），sha256 f1011faf2fc7d64dad1200cbd77e405f763cc48ddf0b20e630fc91b3ab75b6d5。与第九批 screenshots.json 同名对比：261 张 hash 不同、0 新增、0 缺失；清单另存 O/screenshots-changed-vs-b9.json（供 A3 分组复验）。变化中除 A1/B1/C1/D2 直接相关页（LAY-*、FLOW-*、H02、12SLOT-tutorial/draft 等）外，还有 EXP-03、A-*、STATE-* 等（推断：部分为与本批无关的渲染/时间文本差异，或 B1 卡头单位改变了其他滚动区的首屏 cut；本人未逐张目视）。
- 本人目视（cont1）：suite 图 FLOW-CANCEL-REPAIR 1920@150 day 右栏裁切 (1480,640)-(1920,960)（/tmp/r9g14b10-crop/c1/fcr1920150.png）：供电路径卡止于首排下沿，无↓箭头、无下边框，下方为面板底色——与探针 p3 一致。其余由原会话 GUI 自检裁切（O/gui-selfcheck/crops）。

## 6. 需设计决定 / 不在本批（只列不改）
1. suite 第一次 1920-night 卡住原因未查明（重跑通过）；建议 A3/统筹知悉。
2. E2：7 处新增 ≥2 em 行尾（见 1-E2）——接受、改文案或改规则。
3. LAY-04 差额首屏“0 金币”数字与单位拆行（DiffTotals 未经 R3.cjk，既有）。
4. 12SLOT 教程 1280@150 收窄后正文行首“：”（教程标签未经 R3.cjk，既有）。
5. B1 滚动中途位置不保证整卡（第八批规则只管首屏与末位）。
6. 任务表“不在本批”各项未动（R06 标题包号、EXP-03、FLOW-CANCEL-REPAIR“G1”“120 H”、SYS-PROGRESS、LAY-01 网格、A-10、建造列表末卡、第九批两条 minor、32 项几何 FAIL、COVER、经济/content/存档/Session/Commands、Windows 实机）。

## 7. GUI 窗口登记与释放（R/tasks/GUI-RELAY-R9G6-A3-20261104.md）
- 原会话领取 2026-11-10T22:04:16+0800（ps 907 行 matches=0，O/gui-window-start-full-ps.txt），未释放（22:14:53 中断）。
- 续做者代记“中断后结束” 2026-11-10T22:26:27+0800（ps 956 行 matches=0），同时领取新窗口 22:26:27–23:26:27（O/cont1/gui-window-start-full-ps.txt）。
- 释放：续做者释放 2026-11-10T23:00:13+0800（第一次 suite 与复现后，ps 898 行 matches=0，O/cont1/gui-release1-full-ps.txt），随即领取第二窗口 23:00:13–2026-11-11T00:00:13；第二窗口释放 2026-11-10T23:23:34+0800（ps 911 行 matches=0，O/cont1/gui-release-full-ps.txt）。确切时间见 GUI-RELAY 与 O/cont1/gui-window.txt。本人未终止任何进程。

## 8. /tmp 使用（本批新建）
/tmp/r9g14b10-rt(.home、.import.log)、/tmp/r9g14b10-rte2(.home)、/tmp/r9g14b10-pre1(.log)、/tmp/r9g14b10-gui、/tmp/r9g14b10-out、/tmp/r9g14b10-crop。均为本批自建，保留供复核（未清理他人目录）。

## 9. 产物
O=/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-11-10-r9g14-claude-dev-batch10-design：acceptance.json、cont1/acceptance.json、progress.md、report.md、screenshots.json、done.json、probe/、probe-results/、headless-cases/、headless-presuite/、gui-selfcheck/、e2-stopped/、cont1/suite-*.txt|log、cont1/gui-*-full-ps.txt。

## 10. 下一步
统筹核产物 → 独立 Claude A3 复验（与第九批 hash 不同的图）→ 统筹限定终验 → 用户决定 E2 与 SHA。
