# R9g14 Claude 产品返修第一批：C2 已锁定文案/标题/金币图标/坐标

状态：closed（限定验收，2026-11-08T10:30+0800；只覆盖本批 10 项工程范围，不是视觉 PASS，见文末统筹终验）。此前：review（执行者 2026-11-07T09:20:49+0800 交 review）。此前：in-progress。2026-11-07T08:38 统筹以 `claude --print --model opus` 后台启动（PID 20650，launch.json）；执行者 08:39:01 本人写 acceptance.json（model claude-opus-5-5 / session d53571e4-a9bc-4e79-96c8-8f95dbeb0652，stream init 同值），统筹已读回执、核新分支 feature/ui-r9g14-c2-locked-copy 已建。尚无交付。
统筹：OpenCode 统筹会话（claude-opus-5-5，用户 2026-11-07 指示“接受统筹角色，开发相关工作安排 Claude 处理”）。
唯一主要执行者：Claude CLI 新会话（model/session 以其 acceptance.json 与 stream 日志实际值为准）。
R = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle；P = R/product/energy-factory-art-p2-r2；E = R/research/2026-10-30-ui-design-pack/acceptance-final-evidence/a3a/r9g11-capture2。

## 背景

原执行者 Codex（01a1a071）已于 2026-11-06 08:42 被用户取消，不恢复。用户决定 Claude 优先（decisions/2026-11-06-claude-first-openai-api-fallback.md；tasks/STOP-CODEX-AND-MIGRATE-20261106.md）。A3 静态累计 580 图 337 FAIL / 243 PARTIAL / 0 PASS，C2 差异长期无产品执行者接收。本批是 R9g11 原返修任务（tasks/UI-IMPL-R3-R9g11-A3-RESIDUAL.md）的串行接续，只取**规范已锁定、不需要设计决定**的确定差异。

固定基线：P HEAD `95fbad8f8618e8faf484a84250953a2674208abe`（feature/ui-design-pack-r9），src/tests/content/assets/project.godot tracked/cached 2026-11-07 统筹核为空 diff（仅旧 .uid 未跟踪）。

## 本批范围（只做这些）

| id | 内容 | 依据 |
|---|---|---|
| C2-A03-LEVEL-TEXT | 玩家可见 `L{n}` → `等级 {n}`，保留真实 level 不加 1（formal_main.gd 约 2569/2661/2729/2803/2823 等玩家可见处） | research/2026-10-30-ui-design-pack/r9-design-a3-response.md §7 第205行；E/finding-C2-A03-LEVEL-TEXT.json |
| C2-RES-PAGE-TITLE / C2-CL-RES-LIST-TITLE / C2-CL-RES-LOCKED-TITLE / C2-DEV-LIST-TITLE | 页标题：研究 · 告警 / 研究 · 列表 / 研究 · 锁定 / 设备 · 列表（information_shell.gd 约914/917） | pending-design-r9d8/sources/AUTHORING.json 页名、pages-r3/<PAGE>/mockup*.png；E/claude-batch08/summary.md |
| C2-CL-RES-CARD-STATUS-TEXT | T1-00 卡末行“已生效”→设计“初始科技”（仅初始科技卡，其他真实状态不改） | pages-r3 RES-LIST/RES-ALERT mockup；claude-batch08 |
| C2-FLOW-REPAIR-MONEY / C2-REG-DETAIL-MONEY / C2-OPS-MONEY-VISIBILITY（仅图标部分 P2） | 金额统一为金币图标+数值（复用 src/formal/ui/money_label.gd 的 icon-coins 方式），按钮与正文一致 | 对应 finding JSON |
| C2-SHELL-125-Y | 1280@125 顶栏 time/coins/rp y7→y8，h40 | R9d4 §1.1；finding-C2-SHELL-125-Y.json |

## 明确不在本批（留待设计/用户，不得自行改）

32 项 LAY 长名/DEV 首屏几何 FAIL；C2-CL-RES-DETAIL-SPLIT 分栏、C2-CL-RES-BACKCHIP、C2-CL-RES-CARD-WEIGHT 字重/卡高、C2-CL-FLOW-END-MODAL-STYLE、C2-STATE-BANNER-GEOMETRY、C2-FIT-BUILD-GRAY、C2-A03-RISK-PATH-CLIP、C2-DEV-SHARED-ACTION、OPS 1280@150 首屏布局（P1 layout 部分）；C2-OPS-CLOCK-SPLIT（显示契约需定位）；C2-CL-RES-ALERT-RETRY-BTN（保存重试为真实功能，不删）；RES-DETAIL/RES-LOCKED/FLOW-END 文案扩写（需设计确认）；COVER125/150、600 字体、地貌/G1。遇到属于上述范围的冲突，写入报告“需设计决定”，不改。

## 约束

- 只改 P/src 与 P/tests 中与上表直接相关的文件；不改经济/content/占地/存档/Session/Commands。保留所有现有断言；与锁定规范冲突的旧断言（如 ft10_layout_a1_runner.gd:293/306 断言 L0）只能改为锁定规范期望，并在报告逐条列出原断言→新断言及依据。为每项新增针对真实可见文本的断言。
- Git：从 95fbad8f 新建分支 `feature/ui-r9g14-c2-locked-copy`；只 `git add` 本批明确改动的文件，**禁止** `git add -A`/`git add .`/reset/checkout 覆盖/清理历史证据（工作树有约17万条历史删除/未跟踪状态，原样保留）。无 push/PR/merge。
- 引擎：先 headless 跑受影响的 runner；需要非 headless 截图或完整 suite 前，先完整 `ps` 确认无 Godot/Energy Factory，在 R/tasks/GUI-RELAY-R9G6-A3-20261104.md 末尾追加本人有界窗口（≤60 分钟）登记，结束后追加释放。正常子运行不中途终止。不得运行或复用用户已取消的 R9g13 `run_job.py --name baseline-import-r1`，不碰 native-run-01/save/writer.lock。
- 验证：受影响定向测试 + 新增断言；完整 suite 使用 `python3 docs/formal-art/ui_layout_run.py <新名> --suite --split-r3-shots --run-root docs/verification/evidence/ui-layout/r3s1`（新名如 suite-r3r9g14），要求 final-integrity pass 且 source_unchanged=true；受影响页面 1280/1920×100/125/150×day/night 新截图。不覆盖任何旧证据目录。
- 不自我验收、不宣称视觉通过/发布；完成后状态写 review。

## 交付

- 开工前写 R/research/2026-11-07-r9g14-claude-dev-batch1/acceptance.json：实际 model、session、时间、已读文件及 sha256、接受范围。
- 报告 R/research/2026-11-07-r9g14-claude-dev-batch1/report.md：逐项 before/after（文件:行）、commit SHA、测试结果（checks/failures）、suite 目录与 final-integrity、新截图路径+sha256、未做项/需设计决定项、GUI 窗口登记与释放时间。
- 结束写 R/research/2026-11-07-r9g14-claude-dev-batch1/done.json。

之后流程：统筹核产物 → 独立 Claude 会话（未参与实现）A3 静态复验受影响页 → 统筹限定终验。所有发布门槛保留。

## 执行者交接（Claude claude-opus-5-5，session d53571e4-a9bc-4e79-96c8-8f95dbeb0652，2026-11-07T09:20:49+0800）

- 完成：本批 10 个 id 均已实现（见报告 §1）。分支 feature/ui-r9g14-c2-locked-copy，commit 8345166fc6d6463d4af6dfeb9092939bdf897ad1，共 9 个文件。无 push/PR/merge。
- 验证（已验证）：suite-r3r9g14 final-integrity pass=true、source_unchanged=true，28 个子运行合计 69,232 checks、0 failures；新增 case_r9g14 126 checks 和逐变体检查。新截图 180 张，见 screenshots.json。
- 旧断言变更：ft10_layout_a1_runner.gd:293/306 两处 L0 改为“等级 0”（依据 §7）。
- 需设计决定：RES-DETAIL “逐座等级上限 L1” 文案、等级 key/value 行的值形式、DEV-EMPTY 标题、RES-LOCKED 判定口径、finding 以外的“N 金币”文字（详见报告 §4）。
- GUI：08:50:41 登记，09:17:37 释放，ps matches=0。
- 产物：R/research/2026-11-07-r9g14-claude-dev-batch1/{acceptance.json, report.md, done.json, screenshots.json, headless-presuite/, gui-*-full-ps.txt}。
- 下一步：统筹核对产物 → 独立 A3 静态复验 → 统筹限定终验。

## 统筹核产物与限定终验（OpenCode 统筹 claude-opus-5-5，2026-11-08T10:30+0800；未参与实现或复验，不是第三方盲审）

- 核产物（已验证）：8345166f 的父提交是 95fbad8f，只含声明的 9 个文件。7 个 src diff 已全部读过，都只涉及显示文本、金币图标绘制和 125 品牌块最小高度，没有经济、content、存档、Session 或 Commands 改动。工作树里 src/tests/content 的已跟踪文件没有未提交改动。final-integrity.json sha256 fc993c44… 重算一致：pass、source_unchanged，28 job、69,232 checks、0 failures，全部 exit 0，error gate 全部通过。180 张截图重算 sha256，0 失配。
- 独立复验：tasks/UI-IMPL-R3-R9g14-A3-INDEPENDENT-REVIEW.md，session ce3fca11，结论见该任务。
- 统筹抽看 3 张（RES-LOCKED 1280/100、FLOW-REPAIR 1920/100、A-03 1280/125），所见与复验一致。
- 结论：**限定接受（accept-limited）**。本批 10 项中，6 项经独立复验判 resolved，4 项 partial：A03-LEVEL-TEXT、REG-DETAIL-MONEY、OPS-MONEY-VISIBILITY、SHELL-125-Y。看过的 125 张为 0 PASS / 125 FAIL，原因都是旧差异或需设计决定的项目，另有 55 张 not-viewed 未覆盖。这些 FAIL 单独分账，不并入 580 图累计。
- 统筹补充发现：报告漏列了几处玩家可见的 L0 文案（formal_main.gd:2869、3327；information_shell.gd:1439；help_panel H02/H05），已并入需设计决定清单。
- 证据：logs/coordinator-r9g14-batch1-limited-final-review-20261108.json。
- 仍开放：55 张未看、§4 需设计决定、32 项几何 FAIL、13–14 秒性能 FAIL、原生、Windows、英文、真人首玩、公证、用户当前 SHA 批准。无 push/PR/merge。

### 补看追加（2026-11-08T12:10）
补看 55 张已完成，180/180 已看：0 PASS / 180 FAIL。本批 10 项最终结果：resolved 7 项；partial 3 项（A03-LEVEL-TEXT、REG-DETAIL-MONEY 的卡片措辞、SHELL-125-Y 的 1px）。新开放：启用按钮内金币图标对比度偏低，按钮由 PriceButton 自绘。见 logs/coordinator-r9g14-supplement55-limited-review-20261108.json。
