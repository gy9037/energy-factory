# FT-10 T1a 统筹终验（限定收口：教程核心＋TUT-01/02）

2026-10-22（Asia/Shanghai）。**结论：接受 T1a 限定收口（模型/Session 级）。** 接受 `tutorial_view`、`submit("tutorial")` 四动作、R1–R4、reasons、状态门/排队/冻结 retry、v1 元数据隔离，以及 TUT-01/02 完成与 K4f 呈现；**不关闭 FT-10/M2，不写任何 V10 项、教程面板/入口/复看、帮助、设置、12 档、首次玩家通过。**

## 一、身份与固定件

| 项 | 值 |
| --- | --- |
| 分支／HEAD | `feature/ft10-t1a-tutorial-core` @ `f26a79f3`（`4710e451` → `74ff4b5f` feat core → `e72c978a` test core → `376c5391` feat TUT → `0da75086` test TUT＋K4f 迁移 → `f26a79f3` docs） |
| 产品 diff | 相对 `4710e451` 3 文件：`model/progress.gd` +108/−8、`session/session.gd` +79/−2、`ui/reasons.gd` +14；无新增 src；锚 `e6bfa1bb`→HEAD 10 个声明 src；content/五 JSON/project.godot/schema/经济 0 diff |
| 测试 diff | 新增 `tests/formal/ft10_t1a_runner.gd` 852 行；`ft06_k4f_runner.gd` +8/−7（7 处精确期望迁移） |
| 报告／交接 | `docs/verification/FT10-T1a-tutorial-core.md` 16,475B/SHA `fc682f0a…d35e`；`docs/handoff/handoff-ft10-t1a-20261022.md` 3,147B/SHA `5338e916…5255` |
| PM 首验 | `research/2026-10-22-FT10-t1a-review.md` 16,772B/SHA `484e4c67…1e72`；P1=0、P2×5、P3×9；建议接受 T1a 限定 |
| 验收 run | `run-20261021T192938Z-t1a`：45 结果精确 PASS（34 job＝26,103/0；t1a 267/0）；`SHA256SUMS.json` 2,292 文件/SHA `4df9cf65…5681`；92 process gate `games:[]`；HOME/默认/输入保护通过 |
| 外部动作 | 无 push/PR/merge；tracked clean（仅既有未跟踪 `.uid`/证据） |

## 二、统筹独立抽核

1. **边界**：HEAD `f26a79f3`，tracked clean；相对 `4710e451` 仅 3 个声明 src；`content/`、五 JSON、`project.godot` 0 diff；锚→HEAD 10 个声明 src；旧 `docs/verification/evidence/ft06|ft08` tracked 0 diff；无新增资源。[已验证]
2. **P1-① 用户错误不进 `_fault`**：`_tutorial` 先在已发布世界私有副本上 `tutorial_action`，`TUTORIAL_BAD_ACTION/UNKNOWN_TUTORIAL/UNKNOWN_HELP/NO_CHANGE/ALREADY_COMPLETE` 原样返回 `{ok:false,reasons}`，不保存/不入队/不 `_fault`；只有真实变更才 `_progress`→`World.validate`→`_save`。Runner 对 19 条错误矩阵在普通与 tick 作业中各跑，断言 `ready`、seq/t/内存/盘/队列/通知均不变；负控 M1 43、M11 23 failures。[已验证·读源＋run]
3. **P1-② v1 元数据隔离**：每次真实写 `world` 去掉 seq/tutorial 后逐键相等；t/锚/币/RP/field_rev/devices/fields/同配置 Layout qk/`forecast_key`/`observations.publication_id`/`cash_events()` 不变；不调用 `capture_command`；`tutorial` kind 提前 return，不跑 `_a06_clean`/`_tut07`。负控 M2 42、M12 20 failures。[已验证]
4. **P1-③ 声明门**：报告/交接均为 review，只写模型/Session；V10-02 玩家可见/复看、V10-01 费用/坐标/选中 ID、V10-04 文案、V10-08 帮助均留 T1b；`seen_help` 只是模型写入点。[已验证]
5. **R1–R4/四动作**：view 无可信世界/future/invalid 全 null、不修复不显示非法 ID；R2 guided=false→null；R3 resume_id 即推荐；R4 固定顺序跳过 completed∪skipped；四动作与幂等矩阵符合 §5.1；`skip_all` 只改 guided/resume，保留 completed/skipped/seen_help/facts；`seen_help` 固定 H 序。[已验证]
6. **队列/冻结/retry/跨 PID**：tick 作业中教程动作 QUEUED（递增 id、非成功），作业后按序重校验、NO_CHANGE 不重复写；写故障→SAVE_FAILED/HALTED，冻结 payload 不变，10 次失败 retry 不切换，成功 retry 一次；HALTED view=pending，不泄露候选；新 PID 只见可信状态，无通知重放。[已验证]
7. **TUT-01/02**：TUT-01 在 `_count_sales` 的 `connected && income>0` 同点完成，任意场/建序/离线批，不等 A01 1C；退款/救助/仅库存不完成；未存 tick 不弹 toast，保存/retry 一次。TUT-02 在 `_a06_tick` 的同 ID `out>0` 点完成，manual|auto、排除 aid/thermal，A06 已 earned 仍完成，修完无出力/取消/删机不完成。完成只经 K4f `completed_delta`→`take_completions`→toast/历史，无新队列。[已验证]
8. **K4f 迁移**：`ft06_k4f_runner.gd` 7 个 `eq` 从仅 `["TUT-07"]` 改为精确 `["TUT-01","TUT-07"]`（首条 `["TUT-01"]`），仍精确相等；TUT-07 的未存/失败/重开断言原样。属 T1a 首售完成 TUT-01 的直接后果，test-only，严格度不降。[已验证]

## 三、P2 裁定

1. **TUT-01 储能放电售电口径：接受 A01 同源，不排除。** 合同 §5.2 的“本场售电>0”未限定必须发电机当 tick 出力；储能放电形成真实 tick 售电收入，属“本场售电”；“仅库存”指只有充电/库存变化而无售电收入或单售。实现与 A01 同源，避免两套定义。建议补一条 P3 回归锁定“仅储能放电、无发电机出力也完成 TUT-01”，不阻断本片。
2. **K4f 7 处期望迁移：接受，test-only 且严格度不降。** 见 §二.8；与 K4f 对 K4d 的迁移先例同类。
3. **tutorial 排队通用文案：接受留 T1b。** `_qres` 已保留 `kind:"tutorial"`/`cmd`，结果可区分；`formal_main._command_results` 仍通用“已执行/未执行”，只是呈现层，T1a 无面板，T1b 一并收口。
4. **`NO_TRUSTED_WORLD` 教程措辞：接受留 T1b。** 现文案是布局交易口吻，T1a 无教程面板；T1b 呈现时改为教程/通用措辞或返回可区分上下文。
5. **legacy 首写迁移：接受为合同 §3.1 的一次性迁移，不判 P1-② 失败；但 P1-② 的“fields/forecast_key 不变”只对 v1 世界成立。** legacy 首个真实教程动作会把 achievements/每场 ach 转 v1 默认，该次提交 `fields[i].ach` 与 `forecast_key` 会变；`case_legacy_write` 已断言经济部分逐键不变、achievements/ach 为 v1 默认。最终验收记录必须写“v1 隔离成立，legacy 首写一次性迁移”，不能笼统写“所有世界 fields/forecast_key 不变”。

## 四、P1／P2／P3

**P1：0。**

**P2：** ① TUT-01 储能放电接受同源；② K4f 迁移接受；③ 排队文案留 T1b；④ `NO_TRUSTED_WORLD` 措辞留 T1b；⑤ legacy 首写迁移限定（见 §三.5）。

**P3（记录，不阻断）：**

1. `tutorial_view` 额外 `legacy:bool` 不在合同 §5.1 字段清单；作为非持久呈现提示可接受，建议接口注释/任务记录标明或 T1b 移除。
2. `storage_state=unsaved` 以 `t != ckpt_t` 判定，不单独比较教程字段；命令即时保存、只有在线 tick 会让内存领先，属 [推断]，未专项异常路径。
3. R1 `PROGRESS_INVALID` 是通用原因，未带 `World.validate` 具体问题；可再细化。
4. TUT-01 “仅储能放电售电”与“single_sale 单售”边界未各有专测；前者按 P2-① 接受，建议补回归。
5. TUT-02 “已跳过步骤仍由真实事件完成”的 completed/skipped 共存未单测（TUT-01 有类似用例）。
6. `QUEUE_FULL` 下教程动作、takeover 后教程状态、跨独立进程并发写未测。
7. K4f 首条迁移标签仍写 “unsaved TUT-07 in memory: nothing queued”，现期望含已保存 TUT-01；建议改标签避免误读。
8. bootstrap F01 首 tick 即达 1C，TUT-01 “不等 A01”只在单元 5 uC 证明；报告已 note。
9. 物理 1920/Windows/native/DPI、性能/24h 未测；不属 T1a。
10. 本终验为统筹复核＋PM 首验（DeepSeek）；未另起 Codex/第三方盲审（资源约束）。若按 FT-10 任务卡完整链，M2 前仍需独立复核。

## 五、接受范围

- **接受**：T1a-core（`tutorial_view`、四动作、R1–R4、reasons、状态门/排队/冻结 retry、NO_CHANGE/ALREADY_COMPLETE 不保存不入队、v1 元数据隔离、`tutorial` kind 不跑 `_tut07`）；T1a-TUT（TUT-01 A01 同真值点、TUT-02 A06 同 ID 产电点 manual|auto、只经 K4f 呈现、未存不弹/保存 retry 一次/新轮/跨 PID）；K4f 迁移；证据与回归（t1a 267/0、34 job 26,103/0、45 精确 PASS、2,292 SHA、92 process gate、HOME/默认/输入保护）。
- **不接受为已完成/不关闭**：T1b 教程面板/入口/复看、Esc 栈式化；HelpUI/H01–H14/锚解析器；SettingsStore/设置任何部分；TUT-03..06/08；12 档；首次玩家；V10-01/02/04/08 任何通过；FT-10/M2；物理 1920/Windows/native/DPI/性能/24h。

## 六、下一步

1. **T1b**：教程面板/入口/复看＋Esc 栈式化（独立提交/独立回归组）；同时收口 P2-③ 排队文案、P2-④ `NO_TRUSTED_WORLD` 教程措辞；不得把 T1a 模型通过写成玩家可见 V10 通过。
2. **S0 设置类型判定探针**（docs/探针，不占产品源）：Godot 对 FIFO/socket/设备文件/硬链接的类型判定能力；供 U2 决策，建议在 T1b 引擎运行空档执行。
3. **片序**：T1b → H（H01–H11/H14；H12/H13 待 S 或正文先行）→ T2（TUT-03..06/08）→ S（U2 后）→ 12 档＋首次玩家。
4. **用户决策**：U1 首次玩家安排、U2 设置持久化范围、U3 物理 1920 证据仍待用户；不替用户定。
5. 不合并/push/关闭 FT-10/M2；用户当前 SHA 批准与合并流程仍必需。

本记录为统筹终验交付；文件自身 SHA256 由交接记录与交付通知定位。
