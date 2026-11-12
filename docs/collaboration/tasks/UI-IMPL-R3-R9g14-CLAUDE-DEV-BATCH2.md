# R9g14 Claude 产品返修第二批：等级文案、页标题、金币图标统一

状态：closed（限定接收，2026-11-08T14:10；11 项中 6 项 resolved、4 项 partial、1 项 not-verified；不是视觉 PASS，见文末统筹终验）。此前：review（执行者 2026-11-08T13:35:52+0800 交 review；未自我验收）。此前：in-progress（2026-11-08T12:43:12 启动，执行者 12:43:51 写回执；用户 2026-11-08T12:40 批准按建议执行，见 decisions/2026-11-08-r9g14-followups-offscreen-render.md 第 3、4 节）
统筹：OpenCode 统筹会话（claude-opus-5-5），只统筹。
唯一主要执行者：新 Claude CLI 会话，model 和 session 以其回执为准；不得由已参与 R9g14 复验或 R9d8 设计/审查的会话（ce3fca11、2dbe0028、b9ed9c06、09808f8d）担任。
R = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle；P = R/product/energy-factory-art-p2-r2；D1 = R/research/2026-11-07-r9g14-claude-dev-batch1；O = R/research/2026-11-08-r9g14-claude-dev-batch2。

## 基线

P 分支 feature/ui-r9g14-c2-locked-copy，HEAD 8345166fc6d6463d4af6dfeb9092939bdf897ad1（第一批，限定接受，用户尚未批准 SHA，未合并）。从它新建分支 feature/ui-r9g14-batch2。

## 本批范围（只做这些）

| # | id | 内容 | 依据 |
|---|---|---|---|
| 1 | C2-A03-LEVEL-TEXT / RES-DETAIL 文案 | information_shell.gd 约 1099 行“逐座等级上限 L%d…”改为设计图文案：“等级科技只取得逐座升级资格，不批量升级，不改变占地。满足条件后一次扣 研究点 并立即生效，没有倒计时。”，加灰字“研究成功后必须保存成功，再显示完成。”。其他科技的效果行（解锁 X 等）保留 | pages-r3/RES-DETAIL/mockup*.png |
| 2 | 等级 key/value 行 | 维持第一批做法：标签“等级”，值写“0”，不写“L0”。只核对，不改 | 决定第 2 项 |
| 3 | DEV-EMPTY 标题 | 改为“设备 · 空态” | AUTHORING.json DEV-EMPTY；pages-r3/DEV-EMPTY |
| 4 | 研究 · 锁定判定 | 维持现口径，不改 | 决定第 4 项 |
| 5 | 其余“N 金币”文字 | 统一为金币图标 + 数值（复用 MoneyLabel / icon-coins 方式），不改金额和文案语义。位置见 D1/report.md §4 第 5 条：REG-LOCKED 原因行、OPS 明细事件行、选中面板热修按钮、建造面板价格、区域卡实绩收入；另行搜出同类玩家可见处一并处理并在报告中列出 | 决定第 5 项 |
| 6 | 残留 L0/L1/L2 | 改为“等级 n”：formal_main.gd 约 2869、3327；information_shell.gd 约 1439；help_panel.gd 的 H02/H05；另行全量搜索玩家可见的 `L%d`/`"L"+` 残留 | 决定第 6 项；r9-design-a3-response.md §7 |
| 7 | A-03 副标题 | 去掉等级，按设计图写“已建设 · <真实状态>”（运行中时为“已建设 · 运行中”），颜色按设计图；等级仍在正文/参数中显示 | pages-r3/A-03 |
| 8 | DEV-LIST 行尾 | 去掉“· 等级 n”后缀 | pages-r3/DEV-LIST |
| 9 | REG-LOCKED 卡启用费 | 卡片副行改为“[金币图标] 2000”：去掉“启用费”前缀和千分位（只限此卡片位置；免费仍写“免费”）。确认弹窗正文不在此条 | pages-r3/REG-LOCKED |
| 10 | OPS-LIST 标题 | 页标题“运营 · 列表”；右栏标题“当前经营结果” | pages-r3/OPS-LIST |
| 11 | C2-R9g14S-ACTIVATE-BTN-ICON-CONTRAST | PriceButton 内金币图标与正文金币图标一致（同一资源、不做灰褐着色），禁用态可另行降饱和；文字颜色不变 | R/research/2026-11-08-r9g14-a3-supplement-55/summary.md |

## 不在本批

32 项 LAY/DEV 几何 FAIL、DEV 首屏 dock、OPS 1280@150 首屏布局、OPS-CLOCK-SPLIT、C2-R9g14S-OPS-TIME-MISMATCH、night 主题字节相同、状态栏主题段、1920@150 孤立句号、R9d8 设计候选的任何几何（batch-06 未批准，不得接入）、COVER、600 字体、经济/content/占地/存档/Session/Commands。遇到冲突写入报告“需设计决定”，不改。

## 约束

与第一批相同（tasks/UI-IMPL-R3-R9g14-CLAUDE-DEV-BATCH1.md“约束”节），要点：
- 只改与上表直接相关的 P/src、P/tests 文件；保留所有断言；与本批决定冲突的旧断言改为新期望并逐条列出；为每项新增针对真实可见文本的断言。
- 只 `git add` 本批明确改动的文件；禁止 `git add -A`/`git add .`/reset/checkout 覆盖/清理；工作树既有未跟踪与删除状态原样保留。无 push/PR/merge。
- GUI：先 headless 跑受影响 runner；非 headless 截图或完整 suite 前完整 `ps` 确认无 Godot/Energy Factory，在 R/tasks/GUI-RELAY-R9G6-A3-20261104.md 末尾追加本人窗口登记（≤60 分钟），结束后追加释放。不运行 baseline-import-r1，不碰 native-run-01/save/writer.lock。
- 完整 suite：`python3 docs/formal-art/ui_layout_run.py suite-r3r9g14b2 --suite --split-r3-shots --run-root docs/verification/evidence/ui-layout/r3s1`，要求 final-integrity pass 且 source_unchanged=true；受影响页 1280/1920×100/125/150×day/night 新截图。不覆盖旧证据目录。
- 不自我验收；完成后状态写 review。

## 交付

O/acceptance.json（开工前）、O/report.md（逐项 before/after 文件:行、commit SHA、测试 checks/failures、suite 与 final-integrity、新截图 path+sha256、需设计决定、GUI 登记/释放）、O/screenshots.json、O/done.json。

之后：统筹核产物 → 独立 Claude 会话 A3 静态复验 → 统筹限定终验。

## 派发记录
- 2026-11-08T12:43:12+0800：统筹在后台启动 claude --print --model opus，session 1e9105bc-966f-46dc-8282-2513ba3b145d，工具为 Read/Edit/Write/Glob/Grep/Bash，预算 $40，wrapper PID 23618，claude PID 23620。
- **统筹失误（如实记录）**：12:43:19 统筹把同一条启动命令重复执行了一次（wrapper 24027）。Claude 以“Session ID already in use”拒绝，立即 exit 1，**没有产生第二个执行者**，只有 PID 23620 一个执行者。
  - 第二次启动的重定向截断了 claude-output.jsonl 和 claude.stderr，stream 开头约 12.8KB 变成 NUL，init 记录丢失。
  - 错误的 exit.json、stderr 和 launch.json 已改名保留为 *-duplicate-launch-24027.*。
  - 补救：身份改用 acceptance.json 和后续 assistant 消息核对。
- 实际接受（已验证）：O/acceptance.json 中 accepted=true，时间 12:43:51，基线 HEAD 8345166f。stream 中 assistant 消息显示 model 为 claude-opus-5-5，session 为 1e9105bc，与启动一致。

## 执行者交接（Claude claude-opus-5-5，session 1e9105bc-966f-46dc-8282-2513ba3b145d，2026-11-08T13:35:52+0800）

- 完成：本批 11 项都已处理（第 2、4 项只核对，未改）。逐项 before/after 见报告 §1。分支 feature/ui-r9g14-batch2，commit 357a0c295184ccf988d08601b6d60370c1a64232（父提交 8345166f），共 11 个文件（9 个 src、2 个 tests）。无 push/PR/merge。
- 验证（已验证）：suite-r3r9g14b2 final-integrity pass=true、source_unchanged=true，sha256 aa14670b6fea6ed730de47b37c5b33cc5df026c416acae73f347b9333508ef58；28 个子运行合计 69,430 checks、0 failures。新增 case_r9g14b2，r3s4 每个截图任务另加 51 个逐变体 checks。新截图 204 张（17 页 × 12 变体），见 screenshots.json。ft08_d1 需要专用参数，不在 suite 内，未运行。
- 旧断言变更：ft10_layout_a1_runner.gd:294 和 ui_r3_s1_runner.gd:2483/2494/2501（A-03 副标题去掉等级），:2514/2515（DEV-LIST 行尾），:2576（REG-LOCKED 卡副行）。都改为本批决定的新期望，没有删除断言。逐条见报告 §2。
- 需设计决定：发电设备的 A-03 面板看不到等级；OPS 列表/详情的切换口径；未处理的 LAY/状态栏/地图/toast 等“N 金币”；其他科技灰字结构；REG-LOCKED 副行保留“待启用 · 初始 N 格 ·”。见报告 §4。
- GUI：13:04:58 登记，13:32:10 释放，释放时 ps matches=0。未终止任何进程。
- 产物：R/research/2026-11-08-r9g14-claude-dev-batch2/{acceptance.json, report.md, screenshots.json, done.json, headless-presuite/, gui-*-full-ps.txt, gui-window.txt, suite-stdout.log}。
- 下一步：统筹核产物 → 独立 Claude 会话 A3 静态复验 → 统筹限定终验。

## 统筹限定核对（2026-11-08T13:40+0800，统筹未参与实现）

- 已验证：
  - exit 0，费用 $10.69；stream 中 model 为 claude-opus-5-5，session 1e9105bc。
  - 工具调用 Bash 102、Read 16、Write 2，只有 1 次报错；Write/Edit 没有落在范围外。
  - Bash 中没有 git add -A/reset/stash/clean/push/merge/kill/baseline-import，命中的 3 处都是在声明“不做”这些操作的文本里。
  - HEAD 357a0c29，父提交 8345166f，分支 feature/ui-r9g14-batch2，共 11 个文件（9 个 src、2 个 tests）；src/tests/content 已跟踪文件没有未提交改动。
  - final-integrity sha 为 aa14670b…，pass=true，source_unchanged=true，head 一致；28 个 job 全部 exit 0，69430 checks，0 failures。
  - 204 张截图 0 缺失、0 hash 不符；Godot/claude 进程残留为 0。
- 抽看 3 张：OPS-LIST 1280/100/day、REG-LOCKED 1280/150/day、FLOW-ACTIVATE 1920/150/night。
  - 标题、右栏、副行金额与原因行图标、按钮图标都按任务改了。
  - FLOW-ACTIVATE 按钮内的图标变成深色圆盘加金色描边，与正文的琥珀色图标仍不完全相同，交给复验判定。
- 这不是视觉验收。下一步：A3 独立复验（tasks/UI-IMPL-R3-R9g14-BATCH2-A3-REVIEW.md，三组已启动）。

## 统筹限定终验（2026-11-08T14:10）

A3 独立复验三组见 tasks/UI-IMPL-R3-R9g14-BATCH2-A3-REVIEW.md 和 logs/coordinator-r9g14-batch2-a3-limited-review-20261108.json。

- 本批工程范围限定接收，SHA 357a0c29 未获用户批准，未合并。
- 遗留进入后续批次：
  - H05 150% 时“等级”被拆到两行；
  - RES-DETAIL 灰字字号；
  - PriceButton 深色圆盘晕边；
  - DEV-EMPTY 正文金额漏改；
  - 第 4 项缺 RES-LOCKED 截图核对；
  - 报告 §4 的 5 项需设计决定。
