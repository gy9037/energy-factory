# R9g14 第五批 A3 独立静态复验（分 3 组）

状态：closed（2026-11-09T10:25 三组交付，统筹限定终验完成）。此前：in-progress（2026-11-09T10:08:28 三组启动，均已写回执；此前 ready）
统筹：OpenCode 统筹会话（claude-opus-5-5），只派发和事后限定终验，不自我验收。
被验：R/research/2026-11-09-r9g14-claude-dev-batch5（commit 7beec04d9ac4f5015a390cca98b2065194e8ecdf，分支 feature/ui-r9g14-batch5，本地提交，用户未批准 SHA）。
统筹工程核对：R/logs/coordinator-r9g14-batch5-font-b09-limited-check-20261109.json（216 张，0 缺失，0 哈希不符；suite-r3r9g14b5 pass，71312 checks，0 failures）。

## 分组

| 组 | 页面 | 张数 | 对应第五批项 |
|---|---|---|---|
| g1 | H01–H07 | 84 | 1、2 |
| g2 | H08–H14 | 84 | 1、2（全帮助页副作用） |
| g3 | FLOW-ACTIVATE、FLOW-REPAIR、FLOW-REPAIR-DISABLED、EXP-04 | 48 | 3、4 |

## 口径

- 方法依据 R/tasks/UI-IMPL-R3-A3-VISUAL-ACCEPTANCE.md 第 1 节：PARTIAL 不是 PASS。
- 结果单独分账，不并入 580、旧 538 FAIL、第一批 180、第二批 204、第三批 108、第四批 132。
- 不改变任何发布门槛。

## 派发记录
- 2026-11-09T10:08:28+0800 launch_one.sh 启动，Read/Write/Edit，各 $15：g1 b70af9da-ef02-4dcd-8cc7-41dc223683f2（84 张）；g2 dfcbabc2-956f-4a91-8e54-e224c2e54b5f（84 张）；g3 9ef1d3d6-151d-4f75-85cf-918cf18e6611（48 张）。
- 实际接受（已验证 10:10）：三组 init 均为 claude-opus-5-5，session 一致，acceptance.json 已写，各 1 个进程。

## 统筹限定终验（2026-11-09T10:25）

见 R/logs/coordinator-r9g14-batch5-a3-final-20261109.json。三组 216/216 实际看过：0 PASS / 216 FAIL（页面级旧差异仍在）。第五批 4 项：3、4 resolved；1、2 partial（字距拉松已消除，但 H05 次行以“→”开头、H05 1280@150 首行空白、H02/H10 150% 行尾空白）。新记既有 major：H04/H11 显示 RP、H11 缺第三段、帮助底栏定位按钮竖向堆叠（1280@150 目录被截）、EXP-04 页面级差异。统筹抽看 3 张，与复验一致。限定接收；commit 7beec04d 本地，未 push，用户未批准 SHA；全部门槛不变。
