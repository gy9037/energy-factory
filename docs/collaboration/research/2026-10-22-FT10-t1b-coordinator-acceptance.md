# FT-10 T1b 统筹终验（限定收口：入口卡/面板/复看＋Esc 栈式化）

2026-10-22（Asia/Shanghai）。**结论：接受 T1b 限定收口（UI 候选，模型/Session 仍以 T1a 为准）。** 接受教程入口卡、教程面板/复看、Esc 只关最上层、T1a P2-③/④ 文案收口；不关闭 FT-10/M2，不写 V10-01/02/08 任何通过，不宣称帮助/设置/TUT-03..06/08/12 档/首次玩家/物理 1920/Windows/性能完成。

## 一、身份与固定件

| 项 | 值 |
| --- | --- |
| 分支／HEAD | `feature/ft10-t1b-tutorial-ui` @ `d76f370e`（`f26a79f3` → `872c7043` Esc feat → `1b56c960` Esc test → `7297ca35` 入口/面板 → `ce7ff45c` 面板 test → `d76f370e` docs） |
| 产品 diff | 相对 `f26a79f3` 3 src：`formal_main.gd` +190/−25（Esc +54/−25、面板 +144/−4）、`ui/reasons.gd` +9、新 `ui/tutorial_panel.gd` 277 行/11,574B/SHA `80cc8051…1485`；model/session/content/五 JSON/project.godot/schema/经济 0 diff；锚 `e6bfa1bb`→HEAD 11 个声明 src |
| 测试 | 新 `ft10_t1b_runner.gd` 731 行/37,920B/SHA `4511ac85…70f4`；既有测试 0 diff（Esc 组在独立 run A） |
| 报告／交接 | `docs/verification/FT10-T1b-tutorial-ui.md` 18,063B/SHA `25d173cb…ea10`；`docs/handoff/handoff-ft10-t1b-20261022.md` 3,451B/SHA `7caa8a5b…70c2` |
| PM 首验 | `research/2026-10-22-FT10-t1b-review.md` 19,014B/SHA `1d8d372d…9e8d`（最终收笔；P1=0、P2×5、P3×9；接受 T1b 限定） |
| 验收 run A | `run-20261021T203707Z-t1b-esc`（snapshot `1b56c960`，仅 Esc）：47 结果/35 job **26,218/0**；SHA 2,325/`fefaab44…318c` |
| 验收 run B | `run-20261021T204425Z-t1b`（snapshot `ce7ff45c`，最终）：48 结果/36 job **26,319/0**；t1b 185/0、t1bshot 30/0＋6 PNG；SHA 2,393/`42c17f24…ba84` |
| 保护 | 两 run final PASS、input unchanged、默认根 metadata/OS 路径一致、HOME canary 前后通过、`declared_failures:null`、`superseded:null`；process gate A 96/B 98 全 `games:[]` |
| 外部动作 | 无 push/PR/merge；tracked clean（仅既有未跟踪 `.uid`/证据） |

## 二、统筹独立抽核

1. **入口卡**：`state=="ready"`、view ok、`guided==false`、completed/skipped/seen_help 全空、本会话未跳过、无教程排队时显示；显示不写盘；“开始引导”一次 `resume_step(TUT-01)` 并真实保存，隔离 t/锚/币/RP/field_rev/qk/forecast_key/devices/fields/economy，只 seq/tutorial 变；自然首售完成 TUT-01 后收起且不补写；恢复/模态下不抢。**主体成立。**
2. **面板/复看**：只经 `Session.tutorial_view()`；`reason()` 在 view 副本干跑 T1a `tutorial_action`；动作只发 `action_requested` 由宿主 `submit("tutorial")`；复看只改 UI `review_id`，不改 guided/不写世界；关闭/Esc 还焦点；面板内部 Tab/Shift+Tab/Enter/Esc 通过、不选邻机；每次动作一代保存、隔离、无 toast；新 PID 一致。**主体成立。**
3. **Esc 栈式化**：`_top_modal()` 统一优先序 confirm > information > recovery > tutorial > history > dialog > layout；Esc 只 `top.close()`；单层/多层世界/选择/MapInput/保存代不变。**PM 初疑 confirm/recovery 绘制反序，经 `_open_confirm`（`formal_main.gd:1302-1303`）`move_child(confirm,get_child_count()-1)` 排除**：confirm 始终被抬到绘制最上层；history 在 recovery 前加入，恢复卡画在历史之上，与 `_top_modal` 一致。**Esc 接受**；PM 建议补 `confirm.get_index() > recovery.get_index()` 的 P3 防回归断言。
4. **文案收口**：T1a P2-③ 排队/失败教程文案、P2-④ `NO_TRUSTED_WORLD` 教程措辞已做；`Reasons.text` 原布局文案不改。**接受。**
5. **隔离/呈现**：面板/入口操作前后 t/锚/币/RP/field_rev/qk/forecast_key/devices/fields/economy 不变，只 tutorial/seq 变，无 CashEvent；完成只经 K4f `completed_delta`→`take_completions`→toast/历史；未存 tick 不弹、保存/retry 一次。**成立。**
6. **证据**：A/B 两 run final PASS、26,218/0＋26,319/0、t1b 185/0、t1bshot 30/0＋6 PNG；旧证据 0 diff；无 Godot/残留/lock。**成立。**

## 三、P2 裁定

1. **“跳过”不持久：接受 T1b 会话内行为，改口径。** 新档 `guided=false` 时 `skip_all`＝`TUTORIAL_NO_CHANGE`，不写盘；卡本会话收起，下次启动只要仍无持久教程记录就再现。合同没有“入口已跳过”字段，T1b 不改 schema。当前条件应写“无持久教程记录”，不是“未触碰”；卡片/结果文案建议改为“本次不再提示”。入口状态留后续片（T2/S 或专门决定），不得在 T1b 擅自改 schema。
2. **无帮助正文时的 `seen_help`：接受形式确认，不证明阅读、不算 H/V10-08。** 面板明示“帮助正文待帮助页接入”；合同只要求用户明确点已阅读，形式满足。**TUT-06/08 的完成谓词必须在 H 片之后接入**，否则会出现空正文点击即完成的假完成。
3. **历史/恢复卡绘制顺序：接受调整。** 恢复卡画在历史之上，`_top_modal` 也是 recovery > history，所见即所关；confirm 由 `_open_confirm` 抬到最上，不冲突。
4. **TUT-03..06/08“未接入”提示：保留到 T2，但必须在动作点可见。** 当前 `NOT_WIRED` 只在复看 `review_text` 出现；行文本仍是“未完成”，`从这里开始` 仍可用，结果只说“已开始引导”。**要求至少一处动作点是可见的**（行文本“本版本未接入完成判定”、按钮 tooltip、启动结果说明，或在 T2 前禁用这些步骤的“从这里开始”）；T2 接入后移除。**这是 T1b 的 P2 后续收口项，不阻断本片限定接受，但在 T2/玩家可见声明前必须完成。**
5. **键盘入口：面板内部可达，入口 `FOCUS_NONE`；接受为 T1b 限定，列为 P2 可访问性缺口。** 唯一入口“教程…”与入口卡按钮无键盘直达；KEYS 组用 `pressed.emit()` 打开。后续加可聚焦入口/快捷键或把“教程…”纳入地图焦点环，在 V10-02/08 玩家可见声明前收口；不得宣称完整键盘可达。

## 四、P1／P2／P3

**P1：0。** 入口不自动 guided、复看不写、Esc 只关顶层、面板不写经济、未存不弹均有断言；confirm/recovery 反序初疑经 `_open_confirm` 排除，不构成 P1。

**P2：** ① 跳过不持久（会话内接受，改“本次不再提示”，入口状态后续；不改 schema）；② `seen_help` 无正文（形式接受，H 先于 TUT-06/08）；③ 历史/恢复卡绘制顺序接受；④ TUT-03..06/08 未接入提示需在动作点可见（T2 前收口）；⑤ 键盘入口 `FOCUS_NONE`（可访问性缺口，后续收口）。

**P3（记录，不阻断）：**

1. 入口卡条件未检查 `fid=="F01"` 与 `legacy`；F02/旧档空教程也可能显示“新手引导”；报告“F01/新档”与实现不完全一致。
2. 入口卡收起时地图区增高、视图重居中一次；非逐帧抖动。
3. `_completion_notice` 未检查 `tutorial_panel.visible`/`history.visible`；面板/历史打开时保存完成的 toast 可能在背后更新（不覆盖/不重复，但可能被遮挡）。
4. `tutorial_view`/`classify` 每次 `_refresh` 调用，有界但未测性能。
5. 复看目标文本为合同 §5.2 简述，最终文案待 PM/内容审。
6. ft07ui 检查数随运行浮动（19,634/19,554），0 failures 才是判据；ft03 UI runner 基线即有 2 处失败，未触及。
7. 1920×1080@150 仅离屏 SubViewport/窗口截图，非物理 1920；Windows/native/DPI/性能/24h 未测。
8. 建议补 `confirm.get_index() > recovery.get_index()`（及 confirm/history）的 Esc 防回归断言，锁住 `_open_confirm` 的 `move_child` 机制；不改变产品行为。
9. `tutorial_view` 的 `legacy` 额外字段仍是 T1a P3；面板已显示 legacy 提示。
10. 本终验为统筹复核＋PM 首验（DeepSeek）；未另起 Codex/第三方盲审（资源约束）。若按 FT-10 任务卡完整链，M2 前仍需独立复核。

## 五、接受范围

- **接受**：入口卡主体（不自动 guided、开始引导真实 `resume_step(TUT-01)` 并保存、自然完成收起且不补写、恢复/模态下不抢、隔离/文案/新 PID）；面板/复看（只经 `tutorial_view`/`submit("tutorial")`、四动作、禁用原因来自 T1a 动作表、复看只读、关闭还焦点、面板内部键盘/不选邻机、每次动作一代保存/隔离/无 toast）；T1a P2-③/④ 文案；Esc 只关最上层（含 confirm 绘制顺序经 `move_child` 复核）；A/B 证据（26,218/0、26,319/0、t1b 185/0、t1bshot 30/0＋6 PNG、SHA 2,325/2,393、process gate/HOME/默认/输入、旧证据 0 diff）。
- **不接受为已完成/不关闭**：Esc 的 P3 防回归断言尚未补；T1b 的 P2 后续（skip 口径/入口状态、seen_help 正文、NOT_WIRED 动作点提示、键盘入口）未收口；帮助正文/H01–H14/锚、SettingsStore/设置、TUT-03..06/08、12 档、首次玩家、V10-01/02/08 任何通过、FT-10/M2、物理 1920/Windows/native/DPI/性能/24h。

## 六、下一步

1. **T1b 收口（P2/P3）**：补 Esc index 防回归断言；入口卡/结果文案“本次不再提示”；NOT_WIRED 在动作点可见；键盘入口可聚焦；`_completion_notice` 是否延后面板/历史；`fid=="F01"`/legacy 条件按报告口径修正或记录。可作为一个 test/UI 小片（T1b-fix），不扩大范围。
2. **H 片**：HelpUI/H01–H11/H14、锚解析器（H12/H13 待 S 或正文先行）；**H 片必须先于 TUT-06/08 谓词**，避免空正文假完成。
3. **T2**：TUT-03..06/08 谓词与 facts 写入点，随 FT-06 内容可达；移除 NOT_WIRED。
4. **S0 设置类型判定探针**（docs/探针）与 **S**（U2 后）；**12 档＋首次玩家**最后。
5. 用户决策 U1/U2/U3 仍待用户；不替用户定。
6. 不合并/push/关闭 FT-10/M2；用户当前 SHA 批准与合并流程仍必需。

本记录为统筹终验交付；文件自身 SHA256 由交接记录与交付通知定位。
