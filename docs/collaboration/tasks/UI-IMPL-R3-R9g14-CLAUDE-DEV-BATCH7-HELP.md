# R9g14 Claude 产品第七批：帮助页集中修 + 换字体后的换行与滚动区修复

状态：closed-not-approved（20:40 统筹限定终验：B2 大部分未修、B1 新拆词；21:05 用户暂不批准 SHA，转第八批 tasks/UI-IMPL-R3-R9g14-CLAUDE-DEV-BATCH8-WRAP.md；此前：review，统筹工程核对通过 19:35，A3 复验派发中，见 tasks/UI-IMPL-R3-R9g14-BATCH7-A3-REVIEW.md；2026-11-09T18:06 执行者交付，见文末“执行者交接”；原：in-progress（2026-11-09T16:43:30 启动，执行者已写回执；用户 16:42“按推荐来”，见 decisions/2026-11-08-r9g14-followups-offscreen-render.md 第 11 节））
统筹：OpenCode 统筹会话（claude-opus-5-5），不实现、不自验收。
唯一主要执行者：新 Claude CLI 会话（以回执和 stream 为准），不得是此前任何 R9g14/R9d8/字体会话。
R = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle；P = R/product/energy-factory-art-p2-r2；O = R/research/2026-11-09-r9g14-claude-dev-batch7-help。

## 基线

P 分支 feature/ui-r9g14-batch6-font，HEAD 74df50d62698684740a24228083df0a1f861d6bb（用户已批准 SHA；未 push/merge）。新建 feature/ui-r9g14-batch7-help。
P 工作区约 167398 个历史证据文件显示为已删除（既有状态），不得恢复、提交或清理；只 git add 本批文件。

## 问题来源（只读）

- 第五批复验：R/research/2026-11-09-r9g14-batch5-a3-review/g1、g2 的 summary.md 与 findings.json（帮助页事项）。
- 第六批复验：R/research/2026-11-09-r9g14-batch6-font-a3-review/issues-index.json（95 张 font-issue 按页汇总，含路径与描述）及各组 summary.md。
- 设计图：R/research/2026-10-30-ui-design-pack/pages-r3/<PAGE>/。

## 范围

| # | 项 | 要求 |
|---|---|---|
| A1 | H04、H11 玩家可见“RP” | 改为“研究点”（A3 第 1 节第 5 条禁止内部值）。全局扫描其他玩家可见“RP”，一并列出并修。 |
| A2 | H11 缺第三段 | 按 pages-r3/H11 设计图补“首次指导尚未结束时…引导卡保持可见。”（以设计图原文为准）。 |
| A3 | 帮助底栏定位按钮竖向堆叠（H04、H09、H12、H13、H14；1280@150 目录被截、当前项看不到） | 按设计改为一行等高按钮，底栏高度回到设计；多按钮放不下时的处理（缩短按钮文字、省略、换为更少按钮）以设计图为准，写明。1280@150 当前选中目录项必须可见。 |
| A4 | H05 次行以“→”开头；H05 1280@150 首行行尾空白；H02/H10 150% 行尾空白 | 在新字体下重新设定断点或调整文案，使行首不出现“→”、行尾无 ≥2 字空白；不得重新引入两端对齐拉松、孤字或拆词。 |
| A5 | H12 开发用语“持久化尚未接入”；H03“100 H” | H12 按设计图文案；H03 改为“100 热量”。H10 多出的“需要先在地图或设备页选中…”、H11 缺定位入口、H14 多出的本地进度段：对照设计图，能按设计改的改，有理由保留的写明（需设计决定）。 |
| B1 | 换字体后拆词、数字与单位拆开、行首标点/运算符（约 15 处，见 issues-index.json：H01、H04、H08、H10、H13、H14/12SLOT-help、T-07、12SLOT-settings、12SLOT-draft、FLOW-REPAIR/FLOW-CANCEL-REPAIR、RES-DETAIL、RES-LOCKED、REG-LOCKED、REG-DETAIL、SET-DAY/SET-NIGHT、STATE-BANKRUPT） | 用可控方式（WJ U+2060/NBSP 连接、受控断点、或必要时微调文案）消除；不得用缩字号、两端对齐解决。建议写一个通用的中文断行保护（词组、数字+单位、行首禁则标点与“×”“→”），说明适用范围；逐条列出修法。STATE-BANKRUPT 行首“；”若第五批已存在也一并修。 |
| B2 | 滚动区末行被按钮行半遮（12SLOT-draft、12SLOT-draft-selected 1920@150、LAY-04 差额表；12SLOT-help 目录顶半行；FLOW-CANCEL-REPAIR 1920@150 “✓正常”） | 让首屏末行完整显示或整行隐藏（按 R9d4 首屏整行规则），不缩字号。 |
| B3 | LAY-01 悬浮标签“风机底座 · 1×1”末字贴边 | 标签留出与其他标签一致的右内距。 |
| C1 | 600 角色统一 | 概况数值在 100% 下也用 Medium（与 125/150% 一致）；钱包金额、游戏名保持 Regular。列出改动位置。 |

## 不在本批

EXP-04 页面级差异；全角“·”“×”分隔符替换（用户已决接受现状）；32 项几何 FAIL；COVER；经济/content/存档/Session/Commands；Windows 实机。

## 约束

- 与第六批相同（见 tasks/UI-IMPL-R3-R9g14-CLAUDE-DEV-BATCH6-FONT.md“约束”节），suite 名 suite-r3r9g14b7；保留全部断言，旧断言只能改为新期望并逐条列出。
- 新增断言：帮助页玩家可见文本无“RP”；H11 第三段存在；帮助底栏按钮单行且等高；B1 列出的每处在对应变体下不拆（能用文本布局测量的就测量）；B2 各处首屏末行完整或不可见；C1 字面为 Medium。
- 完整 suite 全量截图列入 O/screenshots.json（page、window、scale、theme、path、sha256）。
- GUI 登记与释放写入 R/tasks/GUI-RELAY-R9G6-A3-20261104.md；不碰 native-run-01/save/writer.lock；不运行 baseline-import-r1；不杀别人的进程。
- 不自我验收；完成后状态写 review。

## 交付

O/acceptance.json、O/report.md（逐项 before/after 文件:行、修法、需设计决定）、O/screenshots.json、O/done.json。

之后：统筹核产物 → 独立 Claude A3 复验（每组 ≤3 页，避免上下文过大）→ 统筹限定终验。

## 派发记录
- 2026-11-09T16:43:30+0800：launch_guarded.sh 启动，session c4c215a1-a45b-43bd-b545-0e8c6ca90c29，PID 302，Read/Edit/Write/Glob/Grep/Bash，$35。
- 实际接受（已验证 16:45）：stream init claude-opus-5-5，session 一致；acceptance.json 已写。


## 执行者交接（2026-11-09T18:06+0800，Claude CLI claude-opus-5-5，session c4c215a1-a45b-43bd-b545-0e8c6ca90c29）

- 状态：**review**。不自我验收，不宣称视觉通过。回执 R/research/2026-11-09-r9g14-claude-dev-batch7-help/acceptance.json（accepted_at 2026-11-09T16:44:04+0800）。
- 分支 feature/ui-r9g14-batch7-help（基于 74df50d6）：8b195c95 → 588075d7 → 4ba244b1 → **cb8dfb8a（HEAD）**。只逐个 git add 本批 11 个文件；无 push / PR / merge。
- 完成：A1（H04/H11 RP→研究点，全源码扫描无玩家可见 RP）、A2（H11 第三段）、A3（帮助底栏单行等高，放不下时去“定位：”前缀/省略；1280@150 当前目录项可见）、A4（H05 “→”不再行首；六个真实正文宽度下 H01–H14 无 ≥2 em 行尾空白，靠 11 处文案微调）、A5（H03 100 热量、H12 设计文案）、B1（R3.cjk 断行保护 + WORD_SMART，覆盖上报各处）、B2（R3.whole_lines 首屏整行，差额表/右栏详情/帮助目录）、B3（数字结尾标签右内距 +2 px）、C1（经营概况数值实测已是 Medium，新增断言，无产品改动）。
- 测试：suite-r3r9g14b7-r2 FINAL True，28 子运行 74,936 checks 0 failures；final-integrity sha256 81a554d8…ed14ca，source_unchanged=true，head cb8dfb8a。第一次 suite-r3r9g14b7（588075d7）FINAL False（本批 lambda 引擎错误 + 3 条文字比较），目录保留。旧断言变更逐条见报告 §2。
- 需设计决定：底栏多定位目标形式；H12 “电脑凌晨”与删去“自动”；H10 选中设备提示、H11 缺定位入口、H14 本地进度行保留；A4 文案微调；C1“钱包金额 Regular”与顶栏金币 Medium（第六批）不一致；H04“科研点（研究点）”。
- GUI：2026-11-09T17:16:35 登记，18:04:27 释放（R/tasks/GUI-RELAY-R9G6-A3-20261104.md）；未终止任何进程，未碰 native-run-01/save/writer.lock，未运行 baseline-import-r1。
- /tmp：本批新建目录用完已删除，列表见报告 §6。
- 产物：R/research/2026-11-09-r9g14-claude-dev-batch7-help/{report.md, screenshots.json（1147 行）, done.json, acceptance.json, suite-stdout.log, suite-r2-stdout.log, headless-presuite/, headless-presuite2/, gui-selfcheck/, probe/, scripts/, gui-*-full-ps.txt}。
- 下一步：统筹核产物 → 独立 Claude A3 复验 → 统筹限定终验。

