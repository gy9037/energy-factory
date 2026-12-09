# R9g14 第八批（滚动区首屏整行 + 中文断行重做）A3 独立静态复验（分 18 组）

状态：closed（2026-11-10T11:1x 终验完成；原 in-progress 09:25）
统筹：OpenCode 统筹会话（claude-opus-5-5），只派发和事后限定终验，不自我验收。
被验：R/research/2026-11-09-r9g14-claude-dev-batch8-wrap（分支 feature/ui-r9g14-batch8-wrap，HEAD 62537c908c4c00e57a8f8ede9c49d34880c18b10，基线 cb8dfb8a；suite-r3r9g14b8-r2；本地提交，用户未批准 SHA）。
任务：R/tasks/UI-IMPL-R3-R9g14-CLAUDE-DEV-BATCH8-WRAP.md。断行标准：decisions/2026-11-08-r9g14-followups-offscreen-render.md 第 12 节。
O = R/research/2026-11-10-r9g14-batch8-a3-review。

## 统筹工程核对（2026-11-10T09:30，已验证）

- 执行会话 73926bb2：stream 模型 claude-opus-5-5，session 一致，result success，$21.23，exit 0（2026-11-09T22:33:12）。
- 3 个 commit（4e5b61f7 → 55d30ed3 → 62537c90），git diff cb8dfb8a..62537c90 只涉及 src/formal（8 个文件）与 tests/formal（3 个文件）；指定路径工作区无未提交改动；无 push/PR/merge。
- suite-r3r9g14b8-r2：final-integrity sha256 a5087810…4239 与 done.json 一致；pass=true、source_unchanged=true、head=62537c90；28 子运行 76105 checks 0 failures。第一次 suite-r3r9g14b8（55d30ed3）final=false，目录保留。
- screenshots.json 1147 行，统筹逐个重算 sha256：0 缺失、0 不符。
- /tmp 无 r9g14b8 残留；无 Godot 进程；GUI 登记 21:36:37、释放 22:30:45。Monitor 被拒 1 次、一次 sleep 被拦，无影响。
- 统筹延误：22:33 交付，后台等待脚本未唤醒统筹，次日 09:24 用户询问后才接手（约 11 小时）。

## 口径

- 第八批与第七批逐位置比 hash：437 张变化、710 张字节相同。本轮只看 437 张；710 张沿用第七批（或更早）A3 结果（O/unchanged.json）。每行 todo 带第七批复验在同位置的结论（batch7_review，351 行有）。
- 按原设计判 PASS / FAIL / PARTIAL（A3 第 1 节）；断行按第 12 节四条判，汉字间断行不计；逐项判 W1–W3、B2、B2b；新差异前缀 C2-R9g14B8-。
- 每组 ≤36 张，共 18 组；新会话，最多 4 并发，各 $12，Read/Write/Edit，明令禁止 Bash。分组 O/groups.json，prompt 模板 O/prompt-template.txt。
- 结果单独分账，不并入 580、538、180、204、108、132、216、1147、541。不改变任何发布门槛。

## 派发记录
- 2026-11-10T09:25:54 起 waves.sh 分波派发（launch_one.sh，Read/Write/Edit，各 $12，最多 4 并发）。g02 f2f33b5b、g03 a8e610a2、g04 32a2cac5、g05 fd134fa6；后续组见各组 session-requested.txt 与 O/waves.log。
- 实际接受（已验证 09:27）：g02–g04 stream init claude-opus-5-5，session 一致，acceptance.json 已写。
- g01 首次启动失败（exit 127，“/opt/homebrew/bin/claude: No such file”）：09:25 Claude CLI 自动更新正好替换符号链接，未开出会话（输出 0 字节）。失败记录移至 g01/attempt1-failed-cli-update/ 保留（请求过的 session 94b318db 作废不复用）。relaunch-g01.sh 在全部组派出且并发 <4 后以新 session 补派。
- 10:02 g01 以新 session 1ec04c7a 补派；10:09:24 全部 18 组 exit 0。统筹 11:05 才去查（又一次延误约 55 分钟）。
- 汇总（已验证）：437 张 FAIL 357、PARTIAL 80、PASS 0；$32.24；模型全为 claude-opus-5-5；437 行所在 hash 组均有实际 Read；g11 调用 Bash 1 次（true）记违规；410 行 viewed 字段格式不规范（不影响读图核实）。
- 统筹终验：logs/coordinator-r9g14-batch8-a3-final-20261110.json。W1/W2 resolved；W3 partial；B2 主体 resolved，FLOW-CANCEL-REPAIR 1280@150“维修进度”行被整行隐藏为回退（统筹对照两图已验证）；B2b partial。
状态更新：closed（2026-11-10T11:1x，统筹终验完成，等待用户决定 SHA）。
