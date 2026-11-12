# R9g14 Claude 产品第九批：EXP-04“扩建 · 资金不足”落实 + 第八批两处回退

状态：closed（2026-11-10T19:52 用户批准 SHA a500c270，决定第 15 节；终验 logs/coordinator-r9g14-batch9-a3-final-20261110.json）；原 review（2026-11-10T13:12 续做执行者 4fb80649 交付；原 in-progress：2026-11-10T11:19:26 派发，11:20 已验证接受；11:18 统筹创建，依据 decisions/2026-11-08-r9g14-followups-offscreen-render.md 第 13、14 节）
统筹：OpenCode 统筹会话（claude-opus-5-5），不实现、不自验收。
唯一主要执行者：新 Claude CLI 会话（以回执和 stream 为准），不得是此前任何 R9g14/R9d8/字体/复验会话。
R = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle；P = R/product/energy-factory-art-p2-r2；O = R/research/2026-11-10-r9g14-claude-dev-batch9-exp04。

## 基线

P 分支 feature/ui-r9g14-batch8-wrap，HEAD 62537c908c4c00e57a8f8ede9c49d34880c18b10（**用户已批准**，第 14 节）。新建 feature/ui-r9g14-batch9-exp04。
P 工作区约 167398 个历史证据文件显示为已删除（既有状态），不得恢复、提交或清理；只 git add 本批文件。

## 依据（只读）

- 用户决定：decisions/2026-11-08-r9g14-followups-offscreen-render.md 第 13 节（EXP-04 五项）、第 14 节（第八批批准与并入项）。
- 设计对照：R/research/2026-10-30-ui-design-pack/pending-design-r9d8/batch-11-claude-revision/exp04/（exp04-diff.json、candidate-*.png、sheet-*.png）与 pages/EXP-04-*；原设计 R/research/2026-10-30-ui-design-pack/pages-r3/EXP-04/。**batch-11 候选未获批准接入**，只作对照；凡与第 13 节不一致（尤其 EXP-m），以第 13 节为准。
- 审查：R/research/2026-11-09-r9d8-batch11-independent-review/summary.md（R01–R08，重点 R02、R03）。
- 第八批：R/research/2026-11-09-r9g14-claude-dev-batch8-wrap/report.md；复验 R/research/2026-11-10-r9g14-batch8-a3-review/g01、g10 的 findings.json；统筹终验 R/logs/coordinator-r9g14-batch8-a3-final-20261110.json。

## 范围

| # | 项 | 要求 |
|---|---|---|
| X1 | EXP-b2 | 保留红色“无法购买： / · 金币不足，还差 92”原因块，不删（第 13.1 节）。不改即可，报告中写明未改。 |
| X2 | EXP-d2 | 扩建弹窗内次要文字（底注、预览说明、“Esc 返回”）在 1920 窗口改为 14/16/18（100/125/150）；1280 保持 12/14/16（expansion_dialog.gd:300 small_fs 起）。只限扩建弹窗。若与其他 1920 字级规则冲突，停下写进报告，不自行扩大。 |
| X3 | EXP-g2 | 125/150% 弹窗尺寸维持 R9d4 §5 定值（EXP_SIZES），不按内容收高；1280@150 压状态栏 8px 接受现状。不改。 |
| X4 | EXP-m | 状态行保持“正文 + 2、Medium”，不改。 |
| X5 | EXP-k | 红色原因行里的金额改为金币图标 + 数值（如“· 金币不足，还差 [金币]92”），**只限扩建弹窗**：不改 Reasons.text（reasons.gd:6）本身及其另两处调用方 formal_main.gd、layout_dialog.gd（审查 R03）。颜色沿用 #ff8a7a（或候选 #efb5a6，二选一须写明依据）。原因语义与数值不变。 |
| X6 | EXP-j | 扩建弹窗表格标签（expansion_dialog.gd:341 C_MUTED）改为正文亮色 #deeaed、字重 400；值保持亮色 Medium。只限扩建弹窗。 |
| X7 | EXP-o | tests/formal/ui_r3_s1_runner.gd:1753 注释“no （不可用） suffix”与 price_button.gd 实际行为不符，改注释为与实现一致（不改行为）。 |
| R1 | 第八批回退：FLOW-CANCEL-REPAIR 1280@150 | 第七批右栏首屏末行“维修进度 0% · 剩 10 秒”完整可见，第八批整行规则把它整行隐藏，下方留约 45px 空白（C2-R9g14B8-FCR-1280-150-PROGRESS-HIDDEN）。查清为什么空间足够却被隐藏（推断：整行判定把进度条行和下一张卡当作一个单元，或把边距算进行高），修到“放得下的整行要显示”，同时不重新出现半行。day/night 都要复核。 |
| R2 | FIRSTRUN-tutorial 1280@100 | 第八批教程浮窗移到导航栏与右栏之间后，压住地图标题“F01 平原试验站”，只露 2–3px 字形残边（C2-R9g14B8-FIRSTRUN-TUT-TITLE-SLIVER）。改为标题要么完整露出、要么被完全遮住（例如浮窗上沿上移或下移），不得出现残边；不得重新压右栏。 |

## 不在本批

D8 §6 各项需设计决定（差额表区域高度、卡片只露上边框、1280@125/150 浮窗位置、W2/W3 文案 14 处）——交设计批次；EXP-03 底栏通知条；FLOW-CANCEL-REPAIR 弹窗“G1”“120 H”；SYS-PROGRESS 图标重叠与 SYS-PROGRESS-DONE 1920@150 night 无弹窗；LAY-01 网格标记；A-10；32 项几何 FAIL；COVER；经济/content/存档/Session/Commands；Windows 实机。看到只列出，不改。

## 约束

- 与第八批相同：suite 名 suite-r3r9g14b9；保留全部断言，旧断言只能改为新期望并逐条列出旧/新。
- 新增断言：X2 六组合 small_fs；X5 原因行含金币图标且数值不变、Reasons.text 返回值不变（另两处调用方显示不变）；X6 标签颜色与字重；R1 在截图时刻该行可见且无半行；R2 地图标题与浮窗的几何关系（完整可见或完全遮住）。断言须与截图一致，并在截图上复核（写明方法）。
- 完整 suite 全量截图列入 O/screenshots.json（page、window、scale、theme、path、sha256）。
- GUI 登记与释放写入 R/tasks/GUI-RELAY-R9G6-A3-20261104.md；不碰 native-run-01/save/writer.lock；不运行 baseline-import-r1；不杀别人的进程。
- 无 push、PR、merge。不自我验收；完成后状态写 review。

## 交付

O/acceptance.json、O/report.md（逐项 before/after 文件:行、R1/R2 根因、修法、旧断言变更、需设计决定）、O/screenshots.json、O/done.json。

之后：统筹核产物 → 独立 Claude A3 复验（只看与第八批 hash 不同的图，每组 ≤36 张）→ 统筹限定终验 → 请用户批准 SHA。

## 派发记录
- 2026-11-10T11:19:26+0800：launch_guarded.sh 启动，session 86f0a112-78be-4831-91e2-daed4b59c386，wrapper PID 32304，Read/Edit/Write/Glob/Grep/Bash，$35。prompt 由第八批 prompt 改写（10 处替换：批次、目录、任务文件、基线 62537c90、suite 名、依据文件、补充 3）。
- 实际接受（已验证 11:20）：stream init claude-opus-5-5，session 一致；acceptance.json 已写。
- 2026-11-10T12:01:42 原执行会话 86f0a112 因 API 499 Client Closed Request 中断（exit 1，result 字段 success 但 is_error=true，$4.85，90 轮）。中断前已提交 f3879bf8（8 文件），headless 预跑通过（仅 3 条 /tmp 位置 b6 检查，同第八批）；GUI 窗口 11:55:34 领取，限定截图 q2 的 R2 新断言失败（FIRSTRUN-tutorial 1280@100 地图标题与工具条 6 个控件均被浮窗半遮）。未跑完整 suite、无报告。统筹已核无 Godot 进程，在 GUI-RELAY 代记窗口结束。按既定做法不用 --resume，改派新会话。
- 2026-11-10T12:36:50+0800：续做会话 cont1 启动，session 4fb80649-a7df-44a0-8603-4ab54b349796，wrapper PID 1702，$30，prompt O/cont1/prompt.txt（含中断位置、q2 失败详情、R2 修正要求）。实际接受（已验证 12:38）：stream init claude-opus-5-5，session 一致，cont1/acceptance.json 已写。

## 执行者交接（2026-11-10T13:12:12+0800，续做执行者）

- 执行者：Claude CLI claude-opus-5-5，session 4fb80649-a7df-44a0-8603-4ab54b349796（续做 cont1）。原执行会话 86f0a112-78be-4831-91e2-daed4b59c386 于 12:01:42 因 API 499 中断、不再继续；回执 O/cont1/acceptance.json（12:37:19，先于代码改动）。
- 状态：**review**。不自我验收，不宣称视觉通过。
- 原会话完成：分支 feature/ui-r9g14-batch9-exp04；commit f3879bf8（X1 不改、X2、X3/X4 不改、X5、X6、X7、R1 墨迹带整行判定、R2 第一版 + 测试）；headless pre1；GUI q1/q2/q3（q2 R2 失败）。
- 本人完成：核对 f3879bf8 与任务表（X1–X7、R1 无偏差，未再改）；R2 根因——首启时入门条停靠使 map_area 只有 456 px，浮窗“放不下”而停在 y 80；改为在地图列（MapStack）工具条下方区间居中（1280@100 盒子 [77,114,937,674]，其他 5 组合不变，不压右栏）；新增 headless 首启 R2 断言（对 f3879bf8 源码反证失败、现通过）；commit **a500c270176e2414e1c8fd4f5e6ada6932563469**（3 个文件，逐个 git add）；headless pre2；GUI g1 41/0、g2 3725/0；完整 suite **suite-r3r9g14b9 FINAL True，28 子运行 76,688 checks 0 failures**（一次通过，无 -r2）。
- GUI：领取 12:44:10、释放 13:09:54，均记入 tasks/GUI-RELAY-R9G6-A3-20261104.md；未终止任何进程。
- 产物：O/report.md、O/screenshots.json（1147 行，与第八批不同 277 张）、O/done.json、O/suite-stdout.log、O/presuite/、O/gui-selfcheck/、O/probe-results/、O/cont1/。final-integrity：P/docs/verification/evidence/ui-layout/r3s1/suite-r3r9g14b9/final-integrity.json（sha256 1b7969d3…b211）。
- 未做 / 未验证：A3 视觉复验、统筹终验、用户 SHA 批准；1280@125/150 浮窗位置仍需设计决定；大部分变化截图本人未逐张目视。无 push / PR / merge。
- 下一步：统筹核产物 → 独立 A3 复验（按 277 张变化图分组）→ 统筹限定终验 → 请用户批准 SHA。

## 统筹工程核对（2026-11-10T13:15，已验证）

- 两个执行会话：86f0a112（中断，API 499，$4.85）与续做 4fb80649（result success，exit 0，$4.88，13:13:22）；stream 模型均为 claude-opus-5-5（86f0a112 另有 1 条 <synthetic> 即 499 错误条目），session 一致；写入路径都在 O、P/src/formal、P/tests/formal、本任务文件、GUI-RELAY、/tmp/r9g14b9* 内；未见 push/merge/reset/clean/kill 命令。
- 2 个 commit：f3879bf8 → a500c270，git diff 62537c90..a500c270 除 suite 证据目录外只有 src/formal 4 个文件、tests/formal 4 个文件（+329/−6）；指定路径工作区无未提交改动；无 push/PR/merge。
- suite-r3r9g14b9：final-integrity sha256 1b7969d3…b211，pass=true、source_unchanged=true、head=a500c270；28 子运行 76688 checks 0 failures，一次通过。
- screenshots.json 1147 行，统筹逐个重算 sha256：0 缺失、0 不符。与第八批按位置比：277 张变化（274 个不同 hash），870 张字节相同；277 张中 189 张在第八批复验中看过，88 张沿用更早结论。
- 无 Godot 进程；GUI 窗口：原会话 11:55:34 领取、统筹代记结束；续做 12:44:10 领取、13:09:54 本人释放。
- 推断（未验证）：报告称 R1 改为“墨迹带”整行判定，作用于所有整行滚动区；变化图中滚动区页较多，需在复验中重点看是否重新出现半行。
- 下一步：独立 A3 复验 277 张（R/research/2026-11-10-r9g14-batch9-a3-review）。

## A3 复验与统筹终验（2026-11-10T19:1x）

- 复验 277/277（R/tasks/UI-IMPL-R3-R9g14-BATCH9-A3-REVIEW.md），终验 R/logs/coordinator-r9g14-batch9-a3-final-20261110.json：本批各项全部达成，0 PASS（既有设计差异）。待用户批准 SHA a500c270。

## 用户批准（2026-11-10T19:52）

- 用户批准 a500c270 作为新基线（不授权 push/PR/merge），原因行颜色确认 #ff8a7a；见决定第 15 节。
