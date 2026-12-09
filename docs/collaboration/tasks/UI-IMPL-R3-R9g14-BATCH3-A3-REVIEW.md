# R9g14 第三批 A3 独立静态复验（分 3 组）

状态：closed（限定接收，2026-11-08T18:55；108/108 已看，0 PASS / 108 FAIL）。此前：in-progress（2026-11-08T18:34:50 三组启动，均已写回执；此前 ready）
统筹：OpenCode 统筹会话（claude-opus-5-5），只派发和事后限定终验，不自我验收。
被验：R/research/2026-11-08-r9g14-claude-dev-batch3（commit 6e997d4601a3b5f594d0f4f91b723d253e8cf710，分支 feature/ui-r9g14-batch3，本地提交，用户未批准 SHA）。
统筹工程核对：R/logs/coordinator-r9g14-batch3-and-b07-limited-check-20261108.json（108 张截图，0 缺失，0 哈希不符；suite-r3r9g14b3 pass，69630 checks，0 failures）。

## 分组与执行者

每组一个新 Claude 会话，只有 Read/Write/Edit，只写本组目录 R/research/2026-11-08-r9g14-batch3-a3-review/<g>/。执行者不得是此前任何 R9g14 或 R9d8 会话（d53571e4、1e9105bc、5e0afa24、ce3fca11、2dbe0028、c43cc722、91e4ee4d、d887b2b0、b9ed9c06、09808f8d、c27b5afc）。

| 组 | 页面 | 张数 | 对应第三批项 |
|---|---|---|---|
| g1 | DEV-EMPTY、DEV-DETAIL、DEV-ALERT | 36 | 1、5 |
| g2 | H02、H05、RES-DETAIL、RES-LOCKED | 48 | 2、3、6（第二批第 4 项） |
| g3 | FLOW-ACTIVATE、FLOW-REPAIR | 24 | 4 |

## 口径

- 方法依据 R/tasks/UI-IMPL-R3-A3-VISUAL-ACCEPTANCE.md 第 1 节：PARTIAL 不是 PASS。
- 结果单独分账，不并入 580 图、旧 538 FAIL、第一批 180 图或第二批 204 图。
- 不改变任何发布门槛（32 项几何 FAIL、性能、原生运行、Windows、英文、真人首玩、公证、用户 SHA 批准）。

## 派发记录
- 2026-11-08T18:34:50+0800 用 launch_one.sh（防重复启动）启动三组，工具 Read/Write/Edit，各 $15：
  - g1 session ea402080-10dc-4cdd-8ce3-23fa9aa4c662（36 张）
  - g2 session 30353689-6ef6-4c5f-a893-8d04c0f2954b（48 张）
  - g3 session c50e869b-fec7-4822-b899-12df2e852d34（24 张）
- 实际接受（已验证 18:36）：三组 stream init 都是 claude-opus-5-5，session 与启动值一致，acceptance.json 已写，各只有 1 个进程。
- 完成：g3 18:40:21、g1 18:42:07、g2 18:45:07，exit 均 0，合计 $6.48。

## 统筹限定终验（2026-11-08T18:55）

- 三组复验合计 108/108 已看：0 PASS / 108 FAIL（页面级旧差异仍在）。统筹核对：model、写入路径、行覆盖、实际 Read、same-hash 依据全部吻合；g3 自报用了 2 条只读 Bash（ls、grep），未写文件。
- 6 项：resolved 3 项（3、6；2 只就“不拆等级 n”）、resolved 限 1920 的 1 项（5）、partial 2 项（1 金额数字加粗；4 金色按钮上金币对比偏弱，禁用态未覆盖）。
- 本批引起的新差异：C2-R9g14B3-DEV-EMPTY-AMOUNT-BOLD、H05-LEVEL-CHAIN-RAGGED、GOLD-BTN-COIN-LOW-CONTRAST（均 minor）。既有问题新记：RES-LOCKED 右卡与 FLOW-REPAIR 正文仍露 kind 代号（G4/C2/S1、G1）等，见 logs/coordinator-r9g14-batch3-a3-and-b07-review-final-20261108.json。
- 统筹抽看 3 张（DEV-DETAIL 1920/100/day、FLOW-ACTIVATE 1920/100/day、H05 1280/150/day），与复验一致。
- 分账单列，不并入 580 / 538 / 180 / 204。所有门槛不变；commit 6e997d46 本地、未 push、用户未批准 SHA。
