# R9g14 第四批 A3 独立静态复验（分 3 组）

状态：closed（2026-11-08T23:55 三组交付，统筹限定终验完成）。此前：in-progress（2026-11-08T23:38:24 三组启动，均已写回执；此前 ready）
统筹：OpenCode 统筹会话（claude-opus-5-5），只派发和事后限定终验，不自我验收。
被验：R/research/2026-11-08-r9g14-claude-dev-batch4（commit 57d43e6291624c0862fced9f66f108b4b435a73e，分支 feature/ui-r9g14-batch4，本地提交，用户未批准 SHA）。
统筹工程核对：R/logs/coordinator-r9g14-batch4-and-b08-limited-check-20261108.json（132 张截图，0 缺失，0 哈希不符；suite-r3r9g14b4 pass，70545 checks，0 failures）。

## 分组与执行者

每组一个新 Claude 会话，只有 Read/Write/Edit，只写本组目录 R/research/2026-11-08-r9g14-batch4-a3-review/<g>/。执行者不得是此前任何 R9g14 或 R9d8 会话。

| 组 | 页面 | 张数 | 对应第四批项 |
|---|---|---|---|
| g1 | DEV-EMPTY、DEV-DETAIL、A-02、A-03 | 48 | 1（含副作用核对） |
| g2 | H02、H05、RES-LOCKED、RES-DETAIL | 48 | 3、4(a) |
| g3 | FLOW-ACTIVATE、FLOW-REPAIR、FLOW-REPAIR-DISABLED | 36 | 2、4(b)、5 |

## 口径

- 方法依据 R/tasks/UI-IMPL-R3-A3-VISUAL-ACCEPTANCE.md 第 1 节：PARTIAL 不是 PASS。
- 结果单独分账，不并入 580 图、旧 538 FAIL、第一批 180、第二批 204、第三批 108。
- 不改变任何发布门槛（32 项几何 FAIL、性能、原生运行、Windows、英文、真人首玩、公证、用户 SHA 批准）。

## 派发记录
- 2026-11-08T23:38:24+0800 用 launch_one.sh 启动三组，工具 Read/Write/Edit，各 $15：g1 ce1ef464-0f2e-472d-ae3e-399c2dec0b05（48 张）；g2 9042f7b8-552e-4845-a9c3-14a8b249a913（48 张）；g3 6425b502-1723-4c4c-83fd-7b1e23df138c（36 张）。
- 实际接受（已验证 23:40）：三组 init 均为 claude-opus-5-5，session 一致，acceptance.json 已写，各 1 个进程。

## 统筹限定终验（2026-11-08T23:55）

见 R/logs/coordinator-r9g14-batch4-a3-and-b08-review-final-20261108.json。三组复验 132/132 实际看过：0 PASS / 132 FAIL（页面级旧差异仍在）。第四批 5 项：1、2、4(a)、4(b) resolved；3、5 partial。本批引起新差异 HELP-JUSTIFY-LOOSE-LINE、H02-150-ORPHAN-HANG 等（minor）。统筹抽看 3 张，与复验一致。限定接收；commit 57d43e62 本地，未 push，用户未批准 SHA；全部门槛不变。
