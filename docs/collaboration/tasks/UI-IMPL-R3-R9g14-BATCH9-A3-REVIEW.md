# R9g14 第九批（EXP-04 + 第八批两处回退）A3 独立静态复验（分 9 组）

状态：closed（2026-11-10T19:14 统筹终验完成，见 logs/coordinator-r9g14-batch9-a3-final-20261110.json；原 in-progress 13:17:52）
统筹：OpenCode 统筹会话（claude-opus-5-5），只派发和事后限定终验，不自我验收。
被验：R/research/2026-11-10-r9g14-claude-dev-batch9-exp04（分支 feature/ui-r9g14-batch9-exp04，HEAD a500c270176e2414e1c8fd4f5e6ada6932563469，基线 62537c90；suite-r3r9g14b9；本地提交，用户未批准 SHA）。
任务：R/tasks/UI-IMPL-R3-R9g14-CLAUDE-DEV-BATCH9-EXP04.md（统筹工程核对见其末尾）。依据：decisions 第 12、13、14 节。
O = R/research/2026-11-10-r9g14-batch9-a3-review。

## 口径

- 第九批与第八批逐位置比 hash：277 张变化（274 个不同 hash）、870 张字节相同。本轮只看 277 张；870 张沿用第八批（或更早）A3 结果。每行 todo 带上一轮在同位置的结论（prev_review：189 行来自第八批复验，88 行来自第七批或更早）。
- 按原设计判 PASS / FAIL / PARTIAL（A3 第 1 节）；EXP 扩建弹窗按第 13 节判；断行按第 12 节四条；逐项判 X1–X6、R1、R2、B2b、整行规则；新差异前缀 C2-R9g14B9-。
- 每组 ≤36 张，共 9 组（O/groups.json，由 O/build.py 生成）；新会话，最多 4 并发，各 $12，Read/Write/Edit，禁止 Bash；viewed 字段要求字面 true。prompt 模板 O/prompt-template.txt。
- 结果单独分账，不并入 580、538、180、204、108、132、216、1147、541、437。不改变任何发布门槛。

## 派发记录
- 2026-11-10T13:17:52 起 waves.sh 分波派发（launch_one.sh，Read/Write/Edit，各 $12，最多 4 并发；派发前检查 claude CLI 存在，防止第八批 g01 那样撞上自动更新）。g01 e617027c、g02 60f1d2d4、g03 1b5950c1、g04 7726c91a；后续组见各组 session-requested.txt 与 O/waves.log。
- 实际接受（已验证 13:19）：g01–g04 stream init claude-opus-5-5，session 一致，acceptance.json 已写。
- 后续组：g05 ba479852、g06 720f0f72、g07 f946eeb0、g08 d1327e2e、g09 38ab2031、g10 e4339539、g11 60391e7f、g12 799917ce、g13 c66cd486。13:33:22 全部派出，13:36:53 全部退出。
- g07（LAY-01/04/07/08）13:34、g08（SYS-PROGRESS 等 11 页）13:33 因 API 499 Client Closed Request 中断（exit 1）；g07 完成 LAY-01（8 行），g08 完成 SYS-PROGRESS、SYS-PROGRESS-DONE（9 行），已落盘部分保留计入。g07 调用 Bash 1 次（echo skip）记违规。其余 7 组 exit 0，viewed 字段全部合规。
- 13:40 未完成的 51 行按页改派新会话 g10（LAY-04/07，16）、g11（LAY-08/02，12）、g12（FLOW-RECOVERY/UPGRADE，12）、g13（H01、ZH-AGG、ZH-G1-R0–R3，11）；g07/g08 下 reassigned.json 记明改派行；aggregate.py 相应跳过。g10–g13 实际接受已验证（init claude-opus-5-5、session 一致、回执已写）。
- g10–g13（g10 e4339539、g11 60391e7f、g12 799917ce、g13 c66cd486）13:41–13:45 全部因 API 499 中断（exit 1），各自只跑了 24–33 轮、上下文 7–10 万 token，不是大上下文问题；同时段 batch-12 设计会话（d67c5b15，13:44 exit 0）与 batch-12 审查未受影响。推断：Claude 接口该时段对本机多并发长会话不稳定（未验证）。已完成部分：g12 6 行、g13 4 行计入；g10、g11 0 行。
- 13:48 剩余 41 行改派 g14（LAY-04/07，16）、g15（LAY-08/02，12）、g16（FLOW-UPGRADE、ZH-G1-R1/R2/R3，13）；并发降为 2。g10–g13 下 reassigned.json 记明改派行。g14、g15 实际接受已验证。
- g14–g16（g14 20468a99、g15 2dd4f5ef、g16 5fadc5da）13:51–13:55 全部 API 499 中断，0 行完成。统筹 13:56 停止重派。当前：236 行有结论（PARTIAL 50、FAIL 186），41 行未看（LAY-02/04/07/08、FLOW-UPGRADE、ZH-G1-R1/R2/R3）；违规 Bash 1 次（g07）。
- 499 分析（已验证，统计 research 下 11-09/11-10 全部 stream）：24 个会话出现 499，其中 22 个是在发出请求后 60.2–63.0 秒报错；无 499 的会话单次请求最长 180.6 秒（流式持续返回）。11-10 断开前最后一步均为 Read 1 张 PNG（开发会话为非 PNG）。ANTHROPIC_BASE_URL 为第三方网关 api.concertcalendar.cloud。推断（未验证）：网关在约 60 秒未收到首字节时断开，与上下文大小无直接关系；13:33 起几乎每个新会话都会撞上。统筹 OpenCode 会话本身 04:04Z 也记过一次同样的 499。
- 待用户决定：等网关恢复后单并发补派 41 行，或其他处理。
- 用户 14:3x 选“稍后单个重试”。14:32 起 serial.sh：先等 30 分钟（约 15:02），然后单并发逐组派 g17–g25（41 行拆为每组 ≤6 张；prompt 增加“每轮只读 1 张、短思考、每页即落盘”），全部正常后再派 batch-12 审查 r2；任一会话出现 499 立即停止，不继续重派。g14–g16 下 reassigned.json 记明改派行。
- 15:02 serial.sh 单并发派 g17（baf958da，LAY-04 6 张），15:05:26 API 499 中断（exit 1），0 行完成；断开那次请求 61.0 秒，前一次 53.2 秒。单并发、上下文很小时仍然断开，说明不是并发问题。脚本按约定停止，g18–g25 与 batch-12 审查 r2 均未派。仍缺 41 行。等用户处理网关后再续。
- 16:55 用户“先继续处理”（网关修改由用户研究，见 ~/.opencode/gateway-499-investigation-20261110.md）。serial2.sh 单并发依次派 g18、g26（g17 的 6 行改派，g17/reassigned.json）、g19–g25，最后派 batch-12 审查 r2；遇 499 等 30 分钟再用下一组新会话继续，连续 3 次 499 即停止；499 组的行之后另行改派。g18 8fd8eb78 实际接受已验证（init claude-opus-5-5、session 一致、回执已写）。
- serial2（g18 8fd8eb78、g26 641f7af9、g19 30a6f004、g20 8e525cae、g21 7e0c32cd、g22 283b092a、g23 3d4cd4d0、g24 9726cc8c、g25 fc20425e）16:55–18:28：7 组正常（g18、g26、g19、g20、g22、g23、g24，31 行），g21（LAY-08 6 行）17:10、g25（ZH-G1-R3 4 行）17:49 各 499 中断、0 行。合计 267/277 行有结论（PARTIAL 53、FAIL 214），缺 10 行。Bash 违规累计 6 次：g07/g16/g24 “echo skip”、g21 “echo”、g25 “true”、g23 一次只读 grep decisions 章节标题；均未写文件，记入终验。
- 18:29 serial3：g27（g21 的 6 行）、g28（g25 的 4 行）单并发，prompt 加强禁止 Bash（含 grep）；之后派 batch-12 审查 r3。g27 实际接受已验证（init claude-opus-5-5、回执已写）。
- serial3：g27（8c3d6954，LAY-08 6 行）18:32 正常完成；g28（b0748fa1，ZH-G1-R3 4 行）18:36 499，0 行。合计 273/277（PARTIAL 53、FAIL 220），缺 ZH-G1-R3 4 行。g25、g28 两次都在读 1920 大图（2.0 MB / 1.5 MB）后断开；推断（未验证）：大图让首字节变慢更易触发网关 60 秒断开，但 g08/g21 断前读的是 0.3 MB 图，并非唯一因素。
- 18:53 serial4：ZH-G1-R3 4 行拆成每组 1 张 g29–g32 单并发；之后派 batch-12 审查 r4。g29 实际接受已验证。
- serial4：g29–g32（ZH-G1-R3 每组 1 张）18:53–19:05 全部正常。277/277 行有结论（FAIL 220、PARTIAL 57、PASS 0）。g30/g32 各有 Bash 违规（echo skip / true / 只读 grep）。
- 统筹限定终验（19:1x）：见 R/logs/coordinator-r9g14-batch9-a3-final-20261110.json。X1–X6、R1、R2、B2b、整行规则全部 resolved，行级 regressed 0；统筹亲自核对 R1、R2 局部与 g04 存疑项（“还差”放大后无横线，不计）。Bash 违规共 8 次，均无写入。待用户批准 SHA a500c270。
