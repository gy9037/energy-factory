# R9g14 Claude 产品返修第五批：帮助正文排版与禁用态

状态：closed（限定接收，2026-11-09T10:25）。此前：review（执行者 10:06 交付；统筹工程核对 10:08 完成，独立 A3 复验进行中）。此前：review（2026-11-09T10:05 执行者 Claude session c5d3d974 交付，见文末“执行者交接”）。此前：in-progress（2026-11-09T09:13:43 启动，执行者已写回执；用户 09:10 决定，见 decisions/2026-11-08-r9g14-followups-offscreen-render.md 第 8 节）
统筹：OpenCode 统筹会话（claude-opus-5-5），不实现、不自验收。
唯一主要执行者：新 Claude CLI 会话（以回执和 stream 为准）。不得是此前任何 R9g14/R9d8 会话（d53571e4、1e9105bc、5e0afa24、0e322469、ce3fca11、2dbe0028、c43cc722、91e4ee4d、d887b2b0、ea402080、30353689、c50e869b、ce1ef464、9042f7b8、6425b502、b9ed9c06、09808f8d、c27b5afc、b1dc695b、0828ed89、24eca1bc）。
R = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle；P = R/product/energy-factory-art-p2-r2；V4 = R/research/2026-11-08-r9g14-batch4-a3-review；O = R/research/2026-11-09-r9g14-claude-dev-batch5。

## 基线

P 分支 feature/ui-r9g14-batch4，HEAD 57d43e6291624c0862fced9f66f108b4b435a73e（第四批；用户 2026-11-09 已批准该 SHA；未 push/merge）。从它新建 feature/ui-r9g14-batch5。

注意：P 工作区有约 167398 个历史证据文件显示为已删除（D），这是 11-05 以前就存在的状态，不是本批造成。不得恢复、提交或清理它们；只 git add 本批文件。

## 范围（只做这些）

| # | id | 改动 | 依据 |
|---|---|---|---|
| 1 | C2-R9g14B4-HELP-JUSTIFY-LOOSE-LINE | help_panel.gd：取消帮助正文两端对齐（HORIZONTAL_ALIGNMENT_FILL），恢复左对齐。同时保留第四批的目的：H05 首行不得因“等级 0→等级 1→等级 2”整串不可断而在“单独付费升级，”后提前折行留大段空白（继续允许“→”后断行，“等级 n”内部不断）。若左对齐后仍有大段行尾空白，先查明原因（不可断字符、AUTOWRAP_WORD_SMART 对中文的断词行为等），用可控断点解决，不得用拉伸字距 | V4/g2 |
| 2 | C2-R9g14B4-H02-150-ORPHAN-HANG / C2-R9g14B4-H02-1920-150-GOUMAI-SPLIT | H02：150% 下不出现行尾孤立单字（“行 / 从 1 起。”）；1920@150 “购买”不被拆到两行。可用词内不可断（如 U+2060）保护“购买”“从 1 起”等短词，或微调断点；不改文意。H02/H05 及其余帮助页 1280/1920×100/125/150 下核对，确认没有新孤字和拆词 | V4/g2 |
| 3 | C2-R9g14B4-REPAIR-DISABLED-NO-UNAVAILABLE-LABEL | 禁用态金色主按钮（price_button 禁用时）文字附“（不可用）”，与 FLOW-ACTIVATE 设计图中不可用按钮的写法一致；先查清设计图的确切写法和位置再实现；只在 disabled 时出现 | V4/g3；pages-r3/FLOW-ACTIVATE |
| 4 | C2-R9g14B4-REPAIR-DISABLED-COIN-FAINT-100 | 禁用金币在 1920@100 下要能辨认：可调 COIN_DISABLED 的透明度/明度，或保留描边的淡色版本；仍须明显区别于可用态，不出现深色圆盘 | V4/g3 |

## 不在本批

字体打包/替换（用户尚未决定，不引入任何字体文件，不改 BODY_FACES 和 R3.bold）；600 字重；FLOW-REPAIR-DISABLED 背景警示条图标裁切（REPAIR-DISABLED-BG-WARN-LEFT-CLIP）与背景路径卡截断，只在报告中复核并记录；A-03 day 选中框；RES 右卡内容与设计差异；温度/热量措辞；32 项几何 FAIL；R9d8 设计候选；COVER、经济、content、存档、Session、Commands。遇冲突写进报告“需设计决定”，不改。

## 约束

与第四批相同（tasks/UI-IMPL-R3-R9g14-CLAUDE-DEV-BATCH4.md“约束”节），suite 名改为 suite-r3r9g14b5：
- 只改与上表直接相关的 P/src、P/tests；保留全部断言，旧断言只能改为新期望并逐条列出；每项新增针对真实可见文本或布局的断言（第 1 项断言帮助正文不是 FILL；第 2 项断言“购买”“从 1 起”不被拆；第 3 项断言禁用时含“（不可用）”、可用时不含）。
- 只 git add 本批文件；禁止 git add -A / . / reset / checkout 覆盖 / stash / clean；无 push/PR/merge。
- GUI 登记与释放写入 R/tasks/GUI-RELAY-R9G6-A3-20261104.md；不运行 baseline-import-r1，不碰 native-run-01/save/writer.lock；不杀别人的进程（自己启动的卡住进程可停，但必须在报告中写明 PID 与原因）。
- 完整 suite：`python3 docs/formal-art/ui_layout_run.py suite-r3r9g14b5 --suite --split-r3-shots --run-root docs/verification/evidence/ui-layout/r3s1`，要求 final-integrity pass、source_unchanged=true。受影响页（全部帮助页 H01–H13 中有截图的页、FLOW-REPAIR、FLOW-REPAIR-DISABLED、FLOW-ACTIVATE）1280/1920×100/125/150×day/night 列入 screenshots.json。不覆盖旧证据。
- 不自我验收；完成后状态写 review。

## 交付

O/acceptance.json（开工前）、O/report.md、O/screenshots.json（page、window、scale、theme、path、sha256）、O/done.json。

之后：统筹核产物 → 独立 Claude A3 静态复验 → 统筹限定终验。

## 派发记录
- 2026-11-09T09:13:43+0800：统筹用 research/launch_guarded.sh 启动，session c5d3d974-1ef2-46e3-9db3-45368acf2056，PID 46610，工具 Read/Edit/Write/Glob/Grep/Bash，预算 $30。
- 实际接受（已验证 09:15）：stream init model claude-opus-5-5，session 一致；acceptance.json 已写。

## 执行者交接（2026-11-09T10:05:48+0800，Claude claude-opus-5-5，session c5d3d974-1ef2-46e3-9db3-45368acf2056）

- 状态：review。不自我验收，不宣称视觉通过。
- 基线 57d43e62（已核，分支 feature/ui-r9g14-batch4）→ 新分支 feature/ui-r9g14-batch5，commit 7beec04d9ac4f5015a390cca98b2065194e8ecdf。只逐个 add 本批 4 个文件（help_panel.gd、price_button.gd、selection_panel.gd、ui_r3_s1_runner.gd）。无 push/PR/merge。工作树原有删除/未跟踪原样保留。
- 完成（详见 O/report.md）：
  - 1 帮助正文改回左对齐（不再 FILL）。查明 H05 行尾空白原因：“等⁠级 0→”不可断（WJ+NBSP，加上 UAX#14 LB23 数字与→不断）。在每个“→”前加 U+200B 可控断点，首行空白由 34–57px 降到 0–7px；1280@150 仍为 34px（约 1.9 字）。
  - 2 H02“购⁠买”“行⁠从 1 起”用 U+2060 连接：150% 下没有孤立的“行”，1920@150“购买”不拆。同类单字孤行 H03“按⁠钮”顺手修正（超出表述，已在报告列明）。H01–H14 在 6 档实际宽度下没有单字段末行，保护词不拆；其余页断行与第四批逐行相同。
  - 3 禁用的金色 price_button 末尾绘制“（不可用）”，与 FLOW-ACTIVATE、EXP-04 设计一致，按钮按需加宽；可用时不出现；暗色热修按钮不加。
  - 4 禁用金币 COIN_DISABLED alpha 0.62→0.9，禁用时改为浅色外圈、无阴影。截图实测浅圈亮度 0.63–0.67、亮边 0.54–0.56，禁用底 0.33，12 张全部通过；几何仍在金币 +2px 以内。
- 测试：
  - case_r9g14b5 122/0。
  - headless r9g14（b1–b5）501/0、spec 1194/0，另外 12 个相关 runner 全部 0 失败。
  - ft10_ui_s3 1613/215，与 57d43e62 完全相同（既有问题，不在 suite 中）。
  - GUI 自检 1104/0。
  - suite-r3r9g14b5 FINAL True，28 个子运行，71,312 checks，0 failures；final-integrity pass、source_unchanged=true，sha256 20cdc43599db7f3887fff9e708a93d9b338a34346335d2a132edda6cad142ce8。
  - 11 条旧断言改为新期望，逐条列在报告第 2 节。
- 截图：O/screenshots.json 216 行（H01–H14、FLOW-REPAIR、FLOW-REPAIR-DISABLED、FLOW-ACTIVATE、EXP-04，各 12 张）。
- 需设计决定：
  - H05 次行以“→”开头；
  - H02 150% 第 3 段行尾空白 73/100px；
  - 中文一般断行（词内拆分、标点 + 单字行尾）；
  - 带金额时“（不可用）”的位置；
  - 禁用态仍是演示态。
  - BG-WARN 左缘裁切和 1280 背景路径卡截断已复核，仍在，未改。
- GUI：2026-11-09T09:32:50 登记，10:02:52 释放，relay 已追加，ps matches=0。没有终止任何进程，没有碰 native-run-01/save/writer.lock，没有运行 baseline-import-r1。
- 产物：/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-11-09-r9g14-claude-dev-batch5/（acceptance.json、report.md、screenshots.json、done.json、suite-stdout.log、headless-presuite/、gui-selfcheck/、probe/、gui-*-full-ps.txt、gui-window.txt）。
- 下一步：统筹核对产物 → 独立 Claude A3 静态复验 → 统筹限定终验。用户 SHA 批准、Windows 和原生门槛保留。

## 统筹工程核对（2026-11-09T10:08，限定，不是视觉验收）

- stream：claude-opus-5-5，session c5d3d974 一致，$8.10，exit 0；写入无越界；无 kill 命令。
- commit 7beec04d9ac4f5015a390cca98b2065194e8ecdf，父 57d43e62，4 个文件；src/tests/content 无未提交改动。本地提交，无 push，用户未批准 SHA。
- suite-r3r9g14b5：final-integrity sha256 20cdc435…42ce8，pass，source_unchanged=true，28 job，71312 checks，0 failures。
- screenshots.json 216 行（H01–H14、FLOW-ACTIVATE/REPAIR/REPAIR-DISABLED、EXP-04），0 缺失，0 哈希不符。
- 执行者列出需设计决定：H05 次行以“→”开头；H02 第 3 段 150% 行尾空白；带金额时“（不可用）”的位置；禁用态仍为演示态（EXP-04 除外）。

## 统筹限定终验（2026-11-09T10:25）

见 R/logs/coordinator-r9g14-batch5-a3-final-20261109.json。三组 216/216 实际看过：0 PASS / 216 FAIL（页面级旧差异仍在）。第五批 4 项：3、4 resolved；1、2 partial（字距拉松已消除，但 H05 次行以“→”开头、H05 1280@150 首行空白、H02/H10 150% 行尾空白）。新记既有 major：H04/H11 显示 RP、H11 缺第三段、帮助底栏定位按钮竖向堆叠（1280@150 目录被截）、EXP-04 页面级差异。统筹抽看 3 张，与复验一致。限定接收；commit 7beec04d 本地，未 push，用户未批准 SHA；全部门槛不变。
- 2026-11-09T10:24 用户批准 SHA 7beec04d9ac4f5015a390cca98b2065194e8ecdf（决定第 10 节）；push/PR/merge 仍未授权。
