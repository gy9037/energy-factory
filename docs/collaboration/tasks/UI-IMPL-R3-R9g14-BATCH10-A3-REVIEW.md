# R9g14 第十批（batch-12 A1/B1/C1/D2）A3 独立静态复验（分 17 组）

> 2026-11-12 同步核对：`serial.log` 最后记录 09:47:50 补看结束；17 组 summary 与 261 条 page 结果已落盘。机械计数 205 FAIL / 56 PARTIAL / 0 PASS / 0 missing，见 [本次计数](../review-accounting.json)。原 aggregate.json 缺32条为旧计算。本次未做统筹终验，任务仍待复核；下面保留原记录。

状态：in-progress（2026-11-11T12:38 g01 实际接受，已验证）
统筹：OpenCode 统筹会话（claude-opus-5-5），只派发和事后限定终验，不自我验收。
被验：R/research/2026-11-10-r9g14-claude-dev-batch10-design（分支 feature/ui-r9g14-batch10-design，HEAD a465e3821f379bdcde70cd33309fad60231fdbd9，基线 a500c270；suite-r3r9g14b10-r2；本地提交，用户未批准 SHA）。
任务：R/tasks/UI-IMPL-R3-R9g14-CLAUDE-DEV-BATCH10-DESIGN.md（统筹工程核对见其末尾）。依据：decisions 第 12、13、15、16 节。
O = R/research/2026-11-11-r9g14-batch10-a3-review。

## 口径

- 第十批与第九批逐位置比 hash：261 张变化（256 个不同 hash）、886 张字节相同。本轮只看 261 张；886 张沿用第九批（或更早）A3 结果。每行 todo 带上一轮在同位置的结论（prev_review：168 行第九批复验，49 行第八批，44 行第七批或更早）。
- 按原设计判 PASS / FAIL / PARTIAL（A3 第 1 节）；断行按第 12 节四条；逐项判 A1、B1、C1、D2、整行规则；E2 未实现不检查；新差异前缀 C2-R9g14B10-。
- 每组 ≤20 张，共 17 组（O/groups.json，由 O/build.py 生成）；prompt 模板 O/prompt-template.txt（加入接口限制：每轮只读 1 张图、每页落盘并写 progress.md）。
- 单并发（O/serial.sh，setsid 脱离统筹进程组）：每组主会话，未写出 summary.md 则 5 分钟后派续做 cont1/cont2（同一组目录，续做者读 progress.md 只做剩余页）；连续 3 次 499 暂停 30 分钟。各 $10，Read/Write/Edit，禁止 Bash，viewed 须字面 true。日志 O/serial.log。
- 结果单独分账，不并入 580、538、180、204、108、132、216、1147、541、437、277。不改变任何发布门槛。

## 派发记录
- 2026-11-11T12:37:05 serial.sh 启动；g01 session 13589fb5-ed20-4623-aa8d-2af9fb6e02c5。
- 实际接受（已验证 12:38）：stream init claude-opus-5-5，session 一致；acceptance.json、progress.md、page-A1-build.json 已写。
- 后续组 session 见各组 session-requested.txt（续做在 gNN/contN/）。
- 2026-11-11T17:54:54 serial all done：14 组写出 summary；g06（缺 T-08 5 行、A-03/A-08 3 行与汇总）、g10（H02 12 行）、g14（LAY-07 12 行）各 3 个会话均在落盘整页前被 499 断开，INCOMPLETE。统筹 aggregate.py（含 contN 会话核对）初算：PARTIAL 56 / FAIL 173 / 缺 32；未终验。
- 2026-11-12T09:32 统筹改为逐张落盘续做：各组 prompt-cont.txt（= prompt.txt + 续做补充：每读一张被验图立即写 row-*.json）、launch_cont.sh、serial-cont.sh（g06→g10→g14，每组最多 cont3–cont8；连续 3 次 499 暂停 20 分钟）。g06 cont3 session acec9d8d-d673-4b05-aa17-66cddc296901 实际接受（已验证 09:34：acceptance-cont3.json、row-T-08×5、row-A-03 已写）。
