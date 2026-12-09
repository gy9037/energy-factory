# R9g14 第六批（字体接入）A3 独立静态复验（分 14 组）

状态：closed（2026-11-09T14:30 统筹限定终验完成）。此前：in-progress（2026-11-09T12:09 统筹创建并分波派发）
统筹：OpenCode 统筹会话（claude-opus-5-5），只派发和事后限定终验，不自我验收。
被验：R/research/2026-11-09-r9g14-claude-dev-batch6-font（HEAD 74df50d62698684740a24228083df0a1f861d6bb，suite 在 d14d6696；分支 feature/ui-r9g14-batch6-font；本地提交，用户未批准 SHA）。
统筹工程核对：R/logs/coordinator-r9g14-batch6-font-b10-check-20261109.json。

## 口径

- 本轮只看换字体带来的问题（缺字、截断溢出、换行、字重层次、符号、数字），结果为 font-ok / font-issue，不重新判定页面整体 PASS/FAIL。
- 1147 张全量截图，按页面顺序分 14 组（每组 ≤84 张），最多 5 个会话并发，各 $12 上限。
- 结果单独分账，不并入 580、538、180、204、108、132、216。不改变任何发布门槛。

## 派发记录
- 2026-11-09T12:09:26+0800 起 waves.sh 分波派发（launch_one.sh，Read/Write/Edit，各 $12，最多 5 并发）。session：g01 235824ae、g02 febea2d2、g03 a0b94556、g04 2d5772a2、g05 896b3b69、g06 e4408d99、g07 cfbbae5e、g08 860ce819、g09 795c0c6c、g10 ae89b45f、g11 46aec4c5、g12 4e276270、g13 da65b29c、g14 3bd3296c（完整 uuid 见各组 session-requested.txt）。
- 实际接受（已验证 12:11）：g01–g05 init 均为 claude-opus-5-5，session 一致，acceptance.json 已写。g06–g14 待前一波退出后自动启动，接受情况在终验时逐组核对。
- 2026-11-09T12:15–12:55：14 组全部退出。只有 g12（84/84）和 g14（75/75）正常完成；其余 12 组和 batch-10 审查都中途报 `API Error: 499 Client Closed Request`（exit 1），已落盘的页结果保留。断线时上下文约 14–25 万 token，推断与请求过大有关（未证实）。
- 12:56 统筹续跑同一会话（research/resume_guarded.sh）：第一次脚本 session 参数为空，`--resume` 报参数错误后立即退出，未产生任何工作（各组 exit-resume.json 记录）。12:57 用 resume_guarded2.sh 修正后重试（resume2.json / exit-resume2.json）。g01、g02、g04 续跑后立即再次 499；g03、g05、g06 等继续工作中。
- 计划：续跑结束后，仍未完成的页另派新会话（新组号，只含剩余页），已有会话的已落盘结果不重做。
- 13:09 续跑结束：12 组续跑全部再次 499（exit 1），新增落盘极少。累计 733/1147 张已有结果（691 font-ok / 42 font-issue）；剩余 414 张、36 页。
- 14:00:38 起派补看组 r01–r12（每组 3 页、24–36 张，新会话，最多 4 并发，各 $12，waves-r.sh；session 见各组 session-requested.txt）。r01–r04 已写回执。

## 统筹限定终验（2026-11-09T14:30）

见 R/logs/coordinator-r9g14-batch6-font-a3-final-20261109.json。g01–g14 中 12 组因 API 499 中断，补看组 r01–r12 全部完成；1147/1147 实际看过：1052 font-ok / 95 font-issue（全部 minor，0 blocker，0 major）。无缺字、无按钮/卡片溢出。问题两类：换字体后的拆词、数字与单位拆开、行首标点或运算符（约 15 处）；行高 +1~2px 使滚动区末行半行被遮（5 处）；另 LAY-01 悬浮标签贴边。字重层次可分辨但 1280@100 偏弱。统筹抽看 3 张一致。4 个复验会话用了无害 Bash（echo skip / true），已记录。限定接收；HEAD 74df50d6 本地，用户未批准 SHA；门槛不变。
