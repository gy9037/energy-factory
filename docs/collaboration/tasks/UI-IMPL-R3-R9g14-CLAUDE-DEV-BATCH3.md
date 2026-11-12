# R9g14 Claude 产品返修第三批：第二批遗留项与设备详情内部代号

状态：closed（限定接收，2026-11-08T18:55；不是视觉 PASS，见文末统筹限定终验）。此前：review（执行者已交付；统筹工程核对 2026-11-08T18:40 已完成，独立 A3 复验进行中，未终验）。此前：review（2026-11-08T18:30 执行者 Claude session 5e0afa24 交付，见文末“执行者交接”；此前：in-progress，2026-11-08T17:46:45 启动，执行者已写回执；用户 17:45 指示“接过来，你继续处理”，见 decisions/2026-11-08-r9g14-followups-offscreen-render.md 第 5 节）
统筹：OpenCode 统筹会话（claude-opus-5-5），不实现、不自验收。
唯一主要执行者：新 Claude CLI 会话（以回执和 stream 为准）。不得是 d53571e4、1e9105bc、ce3fca11、2dbe0028、c43cc722、91e4ee4d、d887b2b0、b9ed9c06、09808f8d。
R = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle；P = R/product/energy-factory-art-p2-r2；V2 = R/research/2026-11-08-r9g14-batch2-a3-review；O = R/research/2026-11-08-r9g14-claude-dev-batch3。

## 基线

P 分支 feature/ui-r9g14-batch2，HEAD 357a0c295184ccf988d08601b6d60370c1a64232（第二批，限定接收，用户未批准 SHA，未合并）。从它新建 feature/ui-r9g14-batch3。

## 范围（只做这些）

| # | id | 改动 | 依据 |
|---|---|---|---|
| 1 | C2-R9g14B2-DEV-EMPTY-BODY-MONEY-TEXT | information_shell.gd:1394 附近 DEV-EMPTY 正文“（360 金币，1×1）”改为金币图标+数值（dev_empty_body 改用 MoneyLabel 或等效方式）；全仓再查一遍 `_coins(` 进入纯文字 Label 的玩家可见位置，与第二批 §4-3 清单对照，**只**补本批新发现、且不属于 LAY 草稿/状态栏/地图/toast 的位置 | pages-r3/DEV-EMPTY |
| 2 | C2-R9g14B2-H05-150-LEVEL-WRAP | 帮助正文中的“等级 0”等不要被拆到两行：在“等级”与数字之间、以及“等级”二字之间禁止断行（用不换行空格或 Godot 支持的方式），1280@150 下核对 H05、H02 | V2/g1/findings.json |
| 3 | C2-R9g14B2-RES-DETAIL-NOTE-SIZE | RES-DETAIL 灰字“研究成功后必须保存成功，再显示完成。”字号与正文相同，只保留灰色（只改 rs_note，不影响其他 muted 文字） | pages-r3/RES-DETAIL |
| 4 | C2-R9g14B2-ACTIVATE-BTN-ICON-HALO / REPAIR-CONFIRM-COIN-BACKING | price_button.gd 的 coin_backing 深色圆盘去掉或缩到不可见，使金色按钮内的金币与正文图标外观一致；要在金色按钮上保证可辨（可以用细描边或轻阴影，直径不得超过金币）；禁用态保持现有 COIN_DISABLED。启用、热修确认、热修按钮都核对 | V2/g3、V2/g2 findings |
| 5 | C2-R9g14B2-DEV-DETAIL-PANEL-CONTENT（内部代号部分） | 设备“完整详情”卡（information_text.gd:129-150 一带）不再向玩家显示内部代号和调试字段：kind 代号（G1）、格坐标（C3）、“旋转0”、`t=%d`、“几何相邻C：[2]”、“几何时点与旧经营秒实绩分列”等。改成玩家语言（名称、等级、所在场地、占地 N 格、朝向可省略），或在 R3 下隐藏这些行。**不改**详情卡的结构、按钮和“升级资格”文案（需设计决定），不改数据和计算 | A3 第 1 节第 5 条（不得残留玩家可见内部值）；pages-r3/DEV-DETAIL |
| 6 | 第二批第 4 项补证 | 不改代码。完整 suite 后，从 r3s4-shot 的 RES-LOCKED 截图（P/docs/.../suite-r3r9g14b3/jobs/r3s4-shot-*/screens/RES-LOCKED-*.png）挑 1280/1920 × 100/150 × day 共 4 张列进 screenshots.json，供复验核对“研究 · 锁定”判定 | 第二批遗留 |

## 不在本批（需设计决定或页面级）

FLOW-UPGRADE 按钮“（不可用）”和正文措辞；DEV-EMPTY 多出的筛选行；DEV-DETAIL 的“状态”行、按钮组、“升级资格”值的写法；帮助弹窗结构；A-03 副标题字号；A-02 价格样式与千分位；OPS 1920 历史按钮被截；OPS-ALERT 发电状态措辞；H02/H05 设计图仍写 L0；32 项 LAY/DEV 几何 FAIL；R9d8 设计候选（未批准）；COVER、600 字体、经济/content/存档/Session/Commands。遇到冲突写进报告“需设计决定”，不改。

## 约束

与第二批相同（tasks/UI-IMPL-R3-R9g14-CLAUDE-DEV-BATCH2.md“约束”节）。要点：
- 只改与上表直接相关的 P/src、P/tests 文件；保留所有断言，旧断言只能改为新期望，并逐条列出；每项新增针对真实可见文本或绘制的断言。第 5 项要断言 R3 下完整详情卡不再含上述内部代号。
- 只 git add 本批改动的文件；禁止 git add -A / . / reset / checkout 覆盖 / stash / clean；无 push/PR/merge。
- GUI 登记与释放写入 R/tasks/GUI-RELAY-R9G6-A3-20261104.md；不运行 baseline-import-r1，不碰 native-run-01/save/writer.lock；不杀进程。
- 完整 suite：`python3 docs/formal-art/ui_layout_run.py suite-r3r9g14b3 --suite --split-r3-shots --run-root docs/verification/evidence/ui-layout/r3s1`，要求 final-integrity pass 且 source_unchanged=true。受影响页（DEV-EMPTY、H02、H05、RES-DETAIL、FLOW-ACTIVATE、FLOW-REPAIR、DEV-DETAIL、DEV-ALERT，加上第 6 项的 RES-LOCKED）1280/1920×100/125/150×day/night 新截图列入 screenshots.json。不覆盖旧证据。
- 不自我验收；完成后状态写 review。

## 交付

O/acceptance.json（开工前）、O/report.md、O/screenshots.json（page、window、scale、theme、path、sha256）、O/done.json。

之后：统筹核产物 → 独立 Claude A3 静态复验 → 统筹限定终验。

## 派发记录
- 2026-11-08T17:46:45+0800：统筹用 research/launch_guarded.sh 后台启动 claude --print --model opus，session 5e0afa24-f8de-4609-9c76-734aca32a827，PID 383，工具 Read/Edit/Write/Glob/Grep/Bash，预算 $30。脚本带防重复启动保护。
- 实际接受（已验证 17:48）：stream init 记录 model 为 claude-opus-5-5，session 与启动值一致；acceptance.json 已写。

## 执行者交接（2026-11-08T18:30:45+0800，Claude claude-opus-5-5，session 5e0afa24-f8de-4609-9c76-734aca32a827）

- 状态：review。不自我验收，不宣称视觉通过。
- 基线 357a0c29（已核）→ 分支 feature/ui-r9g14-batch3，commit 6e997d4601a3b5f594d0f4f91b723d253e8cf710；只 add 本批 7 个文件（4 src、3 tests）；无 push/PR/merge；工作树原有删除/未跟踪原样保留。
- 完成：1 DEV-EMPTY 正文金额改 MoneyLabel（`_coins(` 复查无其他新位置）；2 帮助正文 等\u2060级\u00a0n + AUTOWRAP_WORD_SMART（ARBITRARY 不遵守 WJ/NBSP，已探针验证）；3 rs_note 新 role note_body（正文字号、灰色）；4 PriceButton 深色圆盘改为不超过金币直径的轻阴影，COIN_DISABLED 不变；5 设备完整详情去掉 kind 代号/格坐标/旋转/t=/几何字段，相邻以 #id 显示；6 RES-LOCKED 4 张补证列入 screenshots.json。
- 验证：完整 suite suite-r3r9g14b3 FINAL True，28 子运行 69,630 checks / 0 failures；final-integrity pass=true、source_unchanged=true，sha256 99e91a6d9a88d8d7c122a1ee974007b0401dc55f37e16f1222e1339a0a1a3378。旧断言 5 处改为新期望（见报告 §2），其中 ft08_d1、ft08_pub_d 未运行。
- GUI：2026-11-08T18:00:47 登记、18:28:05 释放（relay 已追加）；未杀进程，未碰 native-run-01/save/writer.lock，未运行 baseline-import-r1。
- 需设计决定/风险：帮助 H01–H14 折行按 ICU 重排需复验；按钮内金币尺寸与设计图（更小偏灰）不同；DEV-EMPTY 金额加粗；完整详情其余技术措辞；sale_summary 内部代号（FLOW-SELL，范围外未改）。
- 产物：/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-11-08-r9g14-claude-dev-batch3/report.md、screenshots.json（108 张）、done.json、acceptance.json、suite-stdout.log、headless-presuite/、gui-*-full-ps.txt、gui-window.txt。
- 下一步：统筹核产物 → 独立 Claude A3 静态复验 → 统筹限定终验。

## 统筹工程核对（2026-11-08T18:40，限定，不是视觉验收）

- stream：model claude-opus-5-5，session 5e0afa24 一致，$7.91，exit 0；Write/Edit 无越界（P/src、P/tests、O、GUI 登记、任务文件）。
- commit 6e997d4601a3b5f594d0f4f91b723d253e8cf710，父 357a0c29，分支 feature/ui-r9g14-batch3，7 个文件，src/tests/content 工作区干净。本地提交，无 push，用户未批准 SHA。
- suite-r3r9g14b3：final-integrity sha256 99e91a6d…3378，pass，source_unchanged=true，28 job，69630 checks，0 failures。
- screenshots.json 108 行，0 缺失，0 哈希不符（98 个不同哈希）。
- 旧断言变更 2 处（ft08_d1 “#1 G1”→“#1 风力发电机”；ft08_pub_d 一处），符合任务“只能改为新期望”。
- 待复验关注：帮助正文换行方式改为 AUTOWRAP_WORD_SMART 的副作用；详情首行加入场地名、去掉朝向。
- 记录：logs/coordinator-r9g14-batch3-and-b07-limited-check-20261108.json。
- 18:34:50 派独立 A3 复验三组，见 tasks/UI-IMPL-R3-R9g14-BATCH3-A3-REVIEW.md。

## 统筹限定终验（2026-11-08T18:55）

- 三组复验合计 108/108 已看：0 PASS / 108 FAIL（页面级旧差异仍在）。统筹核对：model、写入路径、行覆盖、实际 Read、same-hash 依据全部吻合；g3 自报用了 2 条只读 Bash（ls、grep），未写文件。
- 6 项：resolved 3 项（3、6；2 只就“不拆等级 n”）、resolved 限 1920 的 1 项（5）、partial 2 项（1 金额数字加粗；4 金色按钮上金币对比偏弱，禁用态未覆盖）。
- 本批引起的新差异：C2-R9g14B3-DEV-EMPTY-AMOUNT-BOLD、H05-LEVEL-CHAIN-RAGGED、GOLD-BTN-COIN-LOW-CONTRAST（均 minor）。既有问题新记：RES-LOCKED 右卡与 FLOW-REPAIR 正文仍露 kind 代号（G4/C2/S1、G1）等，见 logs/coordinator-r9g14-batch3-a3-and-b07-review-final-20261108.json。
- 统筹抽看 3 张（DEV-DETAIL 1920/100/day、FLOW-ACTIVATE 1920/100/day、H05 1280/150/day），与复验一致。
- 分账单列，不并入 580 / 538 / 180 / 204。所有门槛不变；commit 6e997d46 本地、未 push、用户未批准 SHA。
