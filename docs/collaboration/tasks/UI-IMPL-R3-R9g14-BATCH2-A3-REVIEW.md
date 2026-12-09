# R9g14 第二批：A3 静态独立复验（3 个页组）

状态：closed（限定接收，2026-11-08T14:10；204/204 已看，0 PASS / 204 FAIL）。此前：in-progress（13:41:10 三组启动）
统筹：OpenCode 统筹会话（claude-opus-5-5），不做本复验。
R = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle；D2 = R/research/2026-11-08-r9g14-claude-dev-batch2（实现交付，只读）；O = R/research/2026-11-08-r9g14-batch2-a3-review。

## 拆分

第二批共有 204 张新截图（190 个不同 hash），一个会话的上下文放不下，所以按页面拆成 3 个子任务。**每个子任务只有一个执行者**，各用一个新的 Claude 会话。执行者不得是：d53571e4（第一批实现）、1e9105bc（第二批实现）、ce3fca11、2dbe0028（第一批复验）、b9ed9c06、09808f8d（R9d8 设计/审查）。

| 子任务 | 页面 | 图数 / 不同 hash | 唯一可写目录 |
|---|---|---|---|
| g1 | A-02、A-03、RES-DETAIL、H02、H05 | 60 / 54 | O/g1 |
| g2 | DEV-LIST、DEV-EMPTY、DEV-DETAIL、DEV-ALERT、FLOW-UPGRADE、FLOW-REPAIR | 72 / 70 | O/g2 |
| g3 | REG-LOCKED、REG-DETAIL、OPS-LIST、OPS-DETAIL、OPS-ALERT、FLOW-ACTIVATE | 72 / 66 | O/g3 |

清单：O/<g>/todo.json（统筹从 D2/screenshots.json 切分；g1 sha256 fd254945…，g2 332aa074…，g3 660a90b8…）。

## 方法

与第一批复验相同（tasks/UI-IMPL-R3-R9g14-A3-INDEPENDENT-REVIEW.md、tasks/UI-IMPL-R3-A3-VISUAL-ACCEPTANCE.md 第 1 节）：与设计图一致才算 PASS；PARTIAL 不是 PASS；本批改动符合但页面级旧差异仍在时判 FAIL，并写“仍在：<id>”。逐张写 PASS / FAIL / PARTIAL / not-viewed。另外对第二批的 11 项逐项判定 resolved / partial / not-resolved / not-in-group，并列出以 C2-R9g14B2- 为前缀的新差异。

只读：工具只有 Read/Write/Edit，只在本组目录新建文件。无 Bash、引擎、GUI、网络。不代批准，不签门槛，不宣称视觉通过。

## 交付（每组）

O/<g>/acceptance.json、O/<g>/page-<PAGE>.json、O/<g>/findings.json、O/<g>/summary.md。

计数单独分账：不并入 580 图（337 FAIL / 243 PARTIAL）、旧 538 FAIL 或第一批 180 图。所有发布门槛保留。

## 派发记录
- 2026-11-08T13:41:10+0800：统筹用 O/launch_one.sh 后台启动 3 个 claude --print --model opus 会话，工具限 Read/Write/Edit，每组预算 $15。脚本在输出文件已存在时拒绝启动，防止重复启动。
  - g1：session c43cc722-c63c-4602-83fa-4534db57a04b，PID 55662
  - g2：session 91e4ee4d-8841-4021-b72b-cc8f41f6c98a，PID 55670
  - g3：session d887b2b0-a45c-41f5-a723-5e1c5f475f51，PID 55677
- 实际接受（已验证，13:42）：三组的 stream init 都显示 model 为 claude-opus-5-5，session 与启动值一致，并且都已写 acceptance.json。

## 统筹限定终验（2026-11-08T14:10+0800，统筹未参与复验）

- 三组都 exit 0，model 为 claude-opus-5-5，花费合计 $15.48（4.97 + 4.19 + 6.32）。
- 核对结果（已验证）：
  - 按 job/screens/file 归一化路径后，204/204 行与清单一一对应，sha 0 失配。
  - 每个不同 hash 都有实际 Read，同 hash 引用都成立，没有写到组目录以外。
  - g1、g2 各尝试过一次 Bash ls，被拒绝，没有执行。
- 结果：0 PASS / 204 FAIL，单独分账。
- 11 项判定：resolved 6 项（2、3、6、8、9、10）；partial 4 项（1、5、7、11）；not-verified 1 项（4，没有 RES-LOCKED 截图）。
- 新差异 21 项，前缀 C2-R9g14B2-。
  - 本批引起或漏改：H05-150-LEVEL-WRAP、RES-DETAIL-NOTE-SIZE、按钮金币深色圆盘（启用、热修）、DEV-EMPTY 正文“360 金币”。
  - major 级、可能早就存在：DEV-DETAIL 完整详情卡露出内部代号，FLOW-UPGRADE 按钮缺“（不可用）”、正文措辞不对，DEV-EMPTY 多出筛选行，帮助弹窗结构不同。
- 统筹抽看 DEV-DETAIL 1920/100/day、H05 1280/150/day，与复验所见一致。
- 证据：logs/coordinator-r9g14-batch2-a3-limited-review-20261108.json。不是视觉 PASS；发布门槛全部保留。
