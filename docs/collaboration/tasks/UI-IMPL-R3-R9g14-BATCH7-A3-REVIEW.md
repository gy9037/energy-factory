# R9g14 第七批（帮助页集中修 + 换行与滚动区）A3 独立静态复验（分 22 组）

状态：closed（2026-11-09T20:40 统筹限定终验完成；原：in-progress 19:38 创建并分波派发）
统筹：OpenCode 统筹会话（claude-opus-5-5），只派发和事后限定终验，不自我验收。
被验：R/research/2026-11-09-r9g14-claude-dev-batch7-help（分支 feature/ui-r9g14-batch7-help，HEAD cb8dfb8a7b8401a964edf2ad0c54dc884b51cbe7，基线 74df50d6；suite-r3r9g14b7-r2；本地提交，用户未批准 SHA）。
任务：R/tasks/UI-IMPL-R3-R9g14-CLAUDE-DEV-BATCH7-HELP.md。
O = R/research/2026-11-09-r9g14-batch7-a3-review。

## 统筹工程核对（2026-11-09T19:35，已验证）

- 执行会话 c4c215a1：stream 模型 claude-opus-5-5，session 一致，result success，$20.23，exit 0（18:06:35）。
- 写入：src/formal/ui/r3_style.gd（产品，范围内）与 O 下文件；其余产品改动经 Bash/git 落在本批 11 个文件。git diff 74df50d6..cb8dfb8a 只涉及 src/formal/ui 8 个文件与 tests/formal 3 个文件；指定路径工作区无未提交改动。
- 无 kill、push、merge、git add -A、reset、stash；未触碰 native-run-01/save/writer.lock；/tmp 用后已删（ls /tmp 无 r9g14b7 残留）。ScheduleWakeup 未用；Monitor 被拒 1 次（无影响）。
- final-integrity sha256 81a554d8…ed14ca 与 done.json 一致；pass=true、source_unchanged=true、head=cb8dfb8a。
- screenshots.json 1147 行，统筹逐个重算 sha256：0 缺失、0 不符。
- 统筹延误：18:06 交付，后台等待脚本未唤醒统筹，19:29 才接手（约 80 分钟）。

## 口径

- 第七批与第六批（suite-r3r9g14b6-r2）逐位置比 hash：541 张变化、606 张字节相同。本轮只看 541 张；606 张沿用第六批 A3 结果（清单 O/unchanged-606.json）。第六批 95 张 font-issue 中，93 张在变化集内；2 张（12SLOT-locate 1280@150 day/night，“首行上半被标题栏裁去”，不在第七批范围）字节未变，沿用为未解决。
- 按原设计判 PASS / FAIL / PARTIAL（A3 第 1 节），并逐项判 A1–A5、B1–B3、C1 与第六批问题的 resolved / not-resolved；新差异前缀 C2-R9g14B7-。
- 每组 ≤36 张（≤3 页，小页最多 8 页），共 22 组；新会话，最多 4 并发，各 $12，Read/Write/Edit。分组 O/groups.json，prompt 模板 O/prompt-template.txt。
- 结果单独分账，不并入 580、538、180、204、108、132、216、1147。不改变任何发布门槛。

## 派发记录
- 2026-11-09T19:38:31+0800 起 waves.sh 分波派发（launch_one.sh，Read/Write/Edit，各 $12，最多 4 并发）。g01 dd8f2e3c、g02 84e52657、g03 b254f741、g04 8e456285；后续组 session 见各组 session-requested.txt 与 O/waves.log。
- 实际接受（已验证 19:40）：g01–g04 stream init 均为 claude-opus-5-5，session 一致，acceptance.json 已写。g05–g22 待前组退出后自动启动，接受情况在终验时逐组核对。
- 2026-11-09T20:23:12 g01–g22 全部退出，均 exit 0、result success、模型 claude-opus-5-5，无 499；合计约 $39。541/541 有结果：PASS 16、PARTIAL 67、FAIL 458、not-viewed 0（aggregate.py → O/aggregate.json）。新差异 69 条（major 14，minor 55，均标“非本批引起”或本批未修好）。10 组违规调用 Bash：9 组为 true/echo 空命令，g01 另有一次只读 ls（列第六批复验目录），无写入。
- 统筹疏漏（已验证）：生成 todo.json 时按 issues-index 的 dict 字段取问题，实际该字段是字符串，batch6_issues 只在 4 行非空（应为 95 行）。主复验因此未逐条核第六批 95 条问题（各组 B 项多按任务表与目视判，结论仍有效）。20:25 另派补查组 s01–s03（新会话 f455d62c、3dbfa8ca、06e7ff95，各 $12，只核 95 条 resolved/not-resolved/changed），20:26 已验证 init 与回执。
- 2026-11-09T20:28 统筹抽看 1 张（LAY-04 1280@100 day，suite-r3r9g14b7-r2 r3s4-shot-1280-day）：左下差额表首屏末行“采购支出 0 金币 · 出售回收 0 金币”下半被“详情/载入/删除”按钮行遮住，与 g18 “B2 not-resolved”一致；与实现者“屏上每个整行规则滚动区首屏末行完整”断言不符（推断：按钮行压在滚动视口上，整行规则未扣按钮行高度，或截图断言未覆盖此处）。
- 2026-11-09T20:34 补查 s01–s03 全部 exit 0（$4.86，无 Bash，O 外无写入，逐行读图核对无缺）。第六批问题 108 条：resolved 47、changed 47（原问题消失但断点移位产生新拆词或 4–7 字行尾空白）、not-resolved 14（B2 差额表/取消热修右栏半行、12SLOT-locate 首行被标题栏裁、LAY-01 中栏短文案）。
- 2026-11-09T20:40 统筹限定终验（logs/coordinator-r9g14-batch7-a3-final-20261109.json）：A1/A2/A3/B3 resolved；A4/A5/B1 partial；B2 大部分未修。第七批未达本批范围，建议不以 cb8dfb8a 为终版，在其上开第八批。结果单独分账，门槛不变。
