# R9g14 Claude 产品第八批：滚动区首屏整行 + 中文断行按常规标准重做

状态：approved（2026-11-10T11:1x 用户批准 SHA 62537c90，decisions 第 14 节；统筹工程核对与 A3 复验终验见 tasks/UI-IMPL-R3-R9g14-BATCH8-A3-REVIEW.md、logs/coordinator-r9g14-batch8-a3-final-20261110.json；原：review 2026-11-09T22:32:54+0800 执行者交付，见文末“执行者交接”；原：in-progress（2026-11-09T21:06:30 派发，21:08 已验证接受；21:05 统筹创建，依据 decisions/2026-11-08-r9g14-followups-offscreen-render.md 第 12 节））
统筹：OpenCode 统筹会话（claude-opus-5-5），不实现、不自验收。
唯一主要执行者：新 Claude CLI 会话（以回执和 stream 为准），不得是此前任何 R9g14/R9d8/字体/复验会话。
R = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle；P = R/product/energy-factory-art-p2-r2；O = R/research/2026-11-09-r9g14-claude-dev-batch8-wrap。

## 基线

P 分支 feature/ui-r9g14-batch7-help，HEAD cb8dfb8a7b8401a964edf2ad0c54dc884b51cbe7（**用户未批准**，第 12 节第 1 条：在其上继续）。新建 feature/ui-r9g14-batch8-wrap。
P 工作区约 167398 个历史证据文件显示为已删除（既有状态），不得恢复、提交或清理；只 git add 本批文件。

## 问题来源（只读）

- 第七批交付：R/research/2026-11-09-r9g14-claude-dev-batch7-help/report.md（B1 机制 r3_style.gd `R3.cjk`/`CJK_WORDS`/`cjk_wrap`；B2 机制 `R3.whole_lines`；A4 的 11 处文案微调）。
- 第七批复验：R/research/2026-11-09-r9g14-batch7-a3-review/ 下 g01–g22、s01–s03 的 findings.json 与 summary.md；统筹终验 R/logs/coordinator-r9g14-batch7-a3-final-20261109.json。
- 设计图：R/research/2026-10-30-ui-design-pack/pages-r3/<PAGE>/。

## 断行标准（用户第 12 节第 2 条，本批起生效）

两个汉字之间断行**允许**，不算问题。只要求：
1. 行首不出现禁则标点（，。；：、？！）」』》等）以及“×”“→”；
2. 数字与其单位不分开（“10 秒”“120 研究点”“2000 金币”“110”）；
3. 拉丁单词与数字串不拆（“Enter”“T2-00”“F01–F06”“06:00–18:00”）；
4. 正文非段末行行尾无 ≥2 字宽空白（由大块不可断单元造成的空白要消除）。

## 范围

| # | 项 | 要求 |
|---|---|---|
| W1 | 去掉防拆词的词表 | 删除 `R3.cjk` 中 CJK_WORDS 词组连接（第七批 r3_style.gd:289 起）；保留数字+单位、“×”“→”前连接、区间连接号、WORD_SMART。检查 CJK_UNITS 中“经营”“寿命”等是否会把数字后的整段汉字连成大块，按上面标准只连真正的单位。 |
| W2 | 行尾空白 | 消除 SET-DAY、SET-NIGHT、12SLOT-settings 状态行 4–7 字行尾空白（s02/s03 记录），以及第七批复验记的其他由连接保护造成的行尾空白（g02、g04 等 findings）。 |
| W3 | 第七批 A4 的 11 处文案微调 | 逐处复核：按新标准，若恢复设计原文后（六个真实正文宽度下）行首无“→”/禁则标点、行尾无 ≥2 字空白，就恢复设计原文；仍需改的保留并写明理由。 |
| B2 | 滚动区首屏末行被遮 | 第七批 `R3.whole_lines` 已接入但截图仍半行，测试却通过，先查清原因（推断：按钮行压在滚动视口上而规则按整个视口算，或断言测的不是截图中的那个节点/时刻），写进报告，再修。必须覆盖：12SLOT-draft 差额表（1280@100，1920@100/125/150）、12SLOT-draft-selected 1920@150、LAY-01 与 LAY-04 差额表（1280@100，1920@100/125/150）、FLOW-CANCEL-REPAIR 右栏（1920@150“✓ 正常”、1280@100“供电路径”标题）、ZH-AGG 1280@100 右栏、ZH-G1BADGE-SELECTED-R0 1280@100 右栏。首屏末行完整或整行不显示；不缩字号。 |
| B2b | 12SLOT-locate 教程浮窗 | 1280@150、1920@150 内容区首行上半被“教程”标题栏裁去，改为首行完整；1920@150 浮窗右缘压住右栏左缘（g03-007），同一组件，一并查清，能修则修，否则写明原因。 |

## 不在本批

EXP-04 与 EXP-03 底栏通知条（g06-01）；FLOW-CANCEL-REPAIR 弹窗正文“G1”“120 H”内部值（g11，另批处理）；SYS-PROGRESS 空状态图标重叠（g19）；LAY-01 标签与网格标记是否重叠；A-10 页面级差异；全角“·”“×”；32 项几何 FAIL；COVER；经济/content/存档/Session/Commands；Windows 实机。看到这些只在报告里列出，不改。

## 约束

- 与第七批相同（见 tasks/UI-IMPL-R3-R9g14-CLAUDE-DEV-BATCH7-HELP.md“约束”节），suite 名 suite-r3r9g14b8；保留全部断言，旧断言只能改为新期望并逐条列出。第七批“保护词不拆”类断言按新标准改写（改为：无禁则标点行首、数字单位不分、拉丁/数字串不拆、无 ≥2 字行尾空白），逐条写旧/新。
- B2 断言必须与截图一致：在截图时刻、对截图里那个滚动区，按“视口减去压在其上的兄弟控件”计算可见区域，断言首屏末行完整或不可见；并对本表列出的每个变体在截图上做像素或几何复核（写明方法）。第七批断言通过而截图半行的教训要在报告中说明如何避免。
- 完整 suite 全量截图列入 O/screenshots.json（page、window、scale、theme、path、sha256）。
- GUI 登记与释放写入 R/tasks/GUI-RELAY-R9G6-A3-20261104.md；不碰 native-run-01/save/writer.lock；不运行 baseline-import-r1；不杀别人的进程。
- 不自我验收；完成后状态写 review。

## 交付

O/acceptance.json、O/report.md（逐项 before/after 文件:行、B2 根因、修法、旧断言变更、需设计决定）、O/screenshots.json、O/done.json。

之后：统筹核产物 → 独立 Claude A3 复验（按第 12 节断行标准，每组 ≤36 张）→ 统筹限定终验 → 请用户批准 SHA。

## 派发记录
- 2026-11-09T21:06:30+0800：launch_guarded.sh 启动，session 73926bb2-2682-43c2-b520-c2804324dde1，wrapper PID 37000，Read/Edit/Write/Glob/Grep/Bash，$35。prompt 由第七批 prompt 改写（diff 只涉及批次、目录、基线 cb8dfb8a、suite 名与补充 3）。
- 实际接受（已验证 21:08）：stream init claude-opus-5-5，session 一致；acceptance.json 已写。

## 执行者交接（2026-11-09T22:32:54+0800，Claude claude-opus-5-5，session 73926bb2-2682-43c2-b520-c2804324dde1）

- 状态：review。不自我验收，不宣称视觉通过。报告 /Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-11-09-r9g14-claude-dev-batch8-wrap/report.md；另 acceptance.json、screenshots.json（1147 行）、done.json。
- 分支 feature/ui-r9g14-batch8-wrap（基于 cb8dfb8a）：4e5b61f7 → 55d30ed3 → **62537c90**（HEAD）。只逐个 git add 本批 11 个文件；无 push/PR/merge。
- B2 根因（探针实测）：第七批把多余高度做成 ScrollContainer 自身 panel 底边距，但 Godot 按控件整矩形裁剪内容，被切行仍画在边距带内；第七批断言把视口算成“size − 边距”所以通过。没有兄弟控件压在视口上。修法：滚动区放进 MarginContainer，用其边距把 ScrollContainer 自身矩形（真实裁剪边）收到最后一整行；panel 边距只让滚到底时首行整行；供电路径节点小卡整体为一个单位。B2b：教程复看接入同一规则（locate 首行半行是滚到底时视口上沿切行，非标题栏）；浮窗放得进时在导航栏与右栏之间居中（1920@150 不再压右栏）。
- B2 断言与截图一致：覆盖共用 shot()，在截图保存后同一帧按“裁剪矩形 − 兄弟覆盖”判几何，并读刚存的 PNG 判边缘行墨迹；列出变体 38 条全部 0 墨迹、0 被切行（报告 §3）。
- W1 去掉 CJK_WORDS，只连真正单位（单位内部也连）；W2 设置状态行等 5 处由不可断单元造成的行尾空白改文案并在六个真实宽度实测；W3 第七批 15 处小改中 6 处恢复设计原文、9 处保留（有实测理由）。
- 完整 suite：suite-r3r9g14b8（55d30ed3）FINAL False，目录保留；suite-r3r9g14b8-r2（62537c90，22:07:22–22:30:24）FINAL True，28 子运行 76,105 checks / 0 failures，final-integrity sha256 a5087810039df4248620f5361d7b203fc55aec79b5f51654bcda58808b804239（pass、source_unchanged）。
- 旧断言变更逐条见报告 §3；需设计决定见报告 §6（整行隐藏后的空白、节点卡隐藏、浮窗位置、文案改动、两处段末单字等）。
- GUI：登记 21:36:37、补充 22:07、释放 22:30:45，均追加在 tasks/GUI-RELAY-R9G6-A3-20261104.md；未终止任何进程，未触碰 native-run-01/save/writer.lock，未运行 baseline-import-r1。/tmp 本批目录已清理（报告 §8）。
- 下一步：统筹核产物 → 独立 Claude A3 复验（§12.2 标准）→ 统筹限定终验 → 请用户批准 SHA。
