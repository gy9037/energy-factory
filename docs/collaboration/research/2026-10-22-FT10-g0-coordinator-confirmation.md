# FT-10 G0 统筹确认与 T1a 派工依据

2026-10-22（Asia/Shanghai）。**结论：接受 FT-10 G0 盘点事实主体与 PM 复核；Q1–Q3 按 PM 裁定执行；T1a 按“T1a-core 必交＋T1a-TUT 增量”派工；U1–U3 留用户决策。** 不关闭 FT-10/M2，不宣称任何 V10 项、12 档、首次玩家、设置持久化或帮助可用通过。

## 一、身份

| 项 | 值 |
| --- | --- |
| G0 分支／HEAD | `docs/ft10-kickoff` @ `4710e451`（`90fd1dfe` inventory、`4710e451` handoff）；起点 `33074937`（K4f 限定终验） |
| G0 产物 | `docs/verification/FT10-G0-inventory.md` 25,963B/SHA `7d92f225…9c5c`；`docs/handoff/handoff-ft10-g0-20261022.md` 4,014B/SHA `8ef9595e…34c6` |
| PM 复核 | `research/2026-10-22-FT10-g0-review.md` 24,991B/SHA `71a3e87c…3ca7`（最终收笔版；此前 24,657B 为编辑中快照，不作引用）；结论接受事实主体，修正 1 个 P1 设计陷阱，T1a 接受＋缩小 |
| 盘点边界 | 相对 `33074937` 仅 docs 2 文件；无 src/tests/content/project.godot diff；tracked clean；未运行引擎 |

## 二、接受的事实与修正

- **Tutorial**：K3a 容器/校验/跨轮已有；K4f 完成呈现/历史已有；TUT-07 已收口。`tutorial_view`、`submit("tutorial")`、R1–R4、复看 UI、帮助 UI、SettingsStore **确实全无**；TUT-03..06 的 facts 只有默认/校验、无写入点；TUT-01/02 可复用 A01/A06 真值点。
- **Help**：H01–H14 只有 ID 常量；合同锚名与实际 `focus_key` 不一致，需固定映射解析器；`ops` 三段、`layout` 三键需补键（触碰 FT-08/FT-07，串行）；不得改现有 `page/*` 键。
- **Esc**：现实现该分支调用四个 `close()`，但 `confirm`/`information` 提前 return，**可达同时关闭最多三层**（dialog＋recovery＋history）；盘点的“四个”按 PM 修正。帮助/教程层加入前必须栈式化，T1b 独立提交/回归。
- **Settings**：游戏内只有 `is_link`，无非普通节点类型判定；按合同 §7.3-2，设置持久化**当前不放行**；S0 技术探针仍需做，U2 由用户决定。
- **12 档/新玩家**：新增层未建；物理 1920/Windows/DPI 未证；V10-10 ≥3 名首次玩家未安排。

## 三、Q1–Q3 裁定

- **Q1 首启引导入口**：新档保持 `guided=false`；首启显示“开始引导／跳过”卡片，只有玩家点“开始引导”才 `resume_step("TUT-01")` 并真实保存；点“跳过”才 `skip_all`。T1a 不做 UI，T1b 做入口。
- **Q2 TUT-02 是否计 auto**：计。接受 `manual|auto` 的正常自费维修，排除 aid/thermal；仍要求同 ID 修完后真实产电；A06 已 earned 时仍可完成 TUT-02。
- **Q3 TUT-03..06/08 归属**：谓词与 fact 写入点归 **FT-10**（I4 教程脚本），按片随教程实施；**FT-06 保留 Progress 公共候选层（I2）容器/校验/跨轮所有权**，`progress.gd` 改动由 FT-06 复核；不另写第二套谓词。FT-06 任务卡的“TUT-01..06/08 覆盖”改为“为 FT-10 提供 Progress 容器/复核”，TUT-01/02 留 T1a，TUT-07 不重做。
- **Q4–Q7**：不在本次三项裁定内。Q4 帮助正文起草方、Q5 设置项清单留 T1b/H/S 派工前由 PM/统筹确认；Q6 锚解析器按 PM §二(3) 固定映射表＋`NOT_FOUND` 条件；Q7 Esc 栈式化归 T1b，独立提交/回归组。均不阻塞 T1a。

## 四、T1a 派工边界

- **T1a-core（必交）**：`tutorial_view()`；`submit("tutorial",[action,subject])` 四动作（skip_step/skip_all/resume_step/seen_help）；R1–R4；reasons 映射；状态门/排队/冻结 retry；NO_CHANGE/ALREADY_COMPLETE 不保存不入队；元数据隔离。
- **T1a-TUT（增量，可延后）**：TUT-01 在 `_count_sales` 同真值点；TUT-02 在 `_a06_tick` 同 ID 产电点（manual|auto）；只经 K4f `completed_delta`/toast/历史呈现；未存 tick 不弹 toast，保存/retry 一次，新轮/跨 PID。
- **不做**：教程面板/复看/入口（T1b）；帮助正文/HelpUI/锚解析器；Esc 栈式化；设置任何部分；TUT-03..06/08；12 档；首次玩家；性能结论。
- **P1 硬门**：用户错误不得进入 `_fault`/HALTED；教程动作走独立 Session 分支，先判用户错误并原样返回 `{ok:false,reasons}`（保持 ready、不保存、不入队），只有真实元数据变更才 `_progress`/`World.validate`/`_save`；或 `advance_candidate` 用 `{ok:true,changed:false}` 表达 no-op。runner 必须断言无效动作/未知 ID/NO_CHANGE/ALREADY_COMPLETE 后 `state=="ready"`、seq/t 不变、无 toast。
- **P1 隔离门**：教程提交前后 `t`/锚、币、RP、`field_rev`、同配置 `layout` qk、`forecast_key`、devices/fields/经济不变；只有 `seq` 与 `world.tutorial` 元数据变化；无 `CashEvent`、不调用 `capture_command`。
- **P1 声明门**：T1a 无面板/入口，不得写 V10-02 或 V10-01/04 通过；只能写“模型/Session 级通过，玩家可见部分留 T1b”；未存 tick 的内存完成不得发 toast 或当持久完成。
- **时间盒**：5h 硬上限；2.5h 检查点若 T1a-core runner 未绿，保 WIP commit＋交接，T1a-TUT 另派；不用“再跑一次”吞掉超时。
- **串行**：不与 FT-04/05 S1 返修并行写 `session.gd`/`progress.gd`；T1a 起点 `4710e451`，新分支 `feature/ft10-t1a-tutorial-core`。

## 五、用户决策（不替用户定）

- **U1 首次玩家安排**：A 统筹组织 ≥3 名、各 15–20 分钟、含 Windows；B 暂不安排，V10-10 标待验。PM 建议先排档期；未排前不写通过。
- **U2 非普通节点不可得时的设置处置**：A M2 接受“设置仅本会话有效”、持久化留 FT-11；B 做原生/平台适配证明类型判定；C 从 M2 移除设置持久化。先做 S0 探针；PM 倾向 A，但这是用户的范围/成本决定。
- **U3 物理 1920 证据**：A 接受离屏 1920@150＋物理 1280 分层、物理 1920/Windows/DPI 留 FT-11；B 必须物理 1920 才进 M2。PM 倾向 A，用户定。

## 六、下一步

1. **T1a 派工**（本确认后）：T1a-core 必交＋T1a-TUT 增量；5h 上限/2.5h 检查点；PM 首验→统筹终验。
2. **S0 技术探针**（docs/探针，不占产品源）：Godot 对 FIFO/socket/设备文件/硬链接的类型判定能力；只出证据与选项，供 U2；建议在 T1a 2.5h 检查点后或 T1a-core 完成后跑，避免与 T1a 引擎运行冲突。
3. **T1b**：教程面板/复看/入口＋Esc 栈式化（独立提交/回归），T1a 后进行。
4. **H 片**：先 H01–H11/H14；H12/H13 待 S 或正文先行。
5. **T2**：TUT-03..06/08，随 FT-06 内容可达；**S**：U2 通过后；**12 档＋首次玩家**最后。
6. 不关闭 FT-10/M2；不宣称 V10/12 档/首次玩家/设置持久化/帮助可用通过。

本记录为统筹确认，不是 FT-10 验收；T1a 完成后仍需 PM 首验与统筹终验。
