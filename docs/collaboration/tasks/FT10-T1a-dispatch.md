# FT-10 T1a：教程 query/submit＋R1–R4＋TUT-01/02（派工）

状态：**dispatched（2026-10-22）**。执行者：Claude（Claude Code，Opus）；一个主要执行者。
工作目录：`P = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1`
研究根：`R = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle`

起点：`docs/ft10-kickoff` @ `4710e451`（G0 docs；产品源同 `33074937`）。
新分支：`feature/ft10-t1a-tutorial-core`（从 `4710e451` 新建）。
时限：**5h 硬上限；2.5h 检查点**。若 T1a-core runner 未绿，先保 WIP commit＋交接，T1a-TUT 另派；不用“再跑一次”吞掉超时。API 限额/压缩/退化即停，先保 WIP。

## 必读

1. `P/docs/verification/FT10-G0-inventory.md`
2. `R/research/2026-10-22-FT10-g0-review.md`（PM 复核；P1/P2 全列）
3. `R/research/2026-10-22-FT10-g0-coordinator-confirmation.md`（Q1–Q3、T1a 边界）
4. `R/research/2026-10-19-FT06-FT10-outline-v0.2.1.md` §3、§5.1、§5.2、§8 V10-02/03
5. `R/research/2026-10-14-FT01-formal-content-contract-v1.0.0.md` §1–§3、§6
6. K3a/K4f 终验：`R/research/2026-10-21-FT06-k3a-coordinator-acceptance.md`、`R/research/2026-10-22-FT06-k4f-coordinator-acceptance.md`

## 目标（分两层，core 必交，TUT 增量可延后）

### T1a-core（必交）

1. `Session.tutorial_view()`：返回只读视图，至少 `{ok, completed, skipped, seen_help, guided, resume_id, recommended, storage_state}`。
   - 严格读已存/当前可信 world；不修复非法/legacy/future ID，不暴露冻结候选；`storage_state` 区分 `pending`/`readonly`/`unavailable`（按现有 Session 状态映射）。
   - R1–R4 唯一推荐规则：R1 guided=false→null；R2 guided=true 且 resume_id 合法→resume_id；R3 resume_id 完成后清空；R4 固定 TUT-01→08 顺序取第一个不在 completed∪skipped 的 ID，均无剩余→null。
2. `Session.submit("tutorial",[action,subject])` 四动作：`skip_step`、`skip_all`、`resume_step`、`seen_help`。
   - **用户错误不得进入 `_fault`/HALTED**：非法 action/未知 ID/`NO_CHANGE`/`ALREADY_COMPLETE` 原样返回 `{ok:false,reasons}`，保持 `ready`，不保存、不入队、不发 toast。只有真实元数据变更才经 Progress 候选、`World.validate`、`_save`。
   - `skip_all` 只改 `guided`/`resume_id`，不得清 `completed`/`skipped`/`seen_help`/`facts`。
   - 队列/冻结/retry 复用现有 `_enqueue`/`retry`，不另造队列；排队结果需能区分 tutorial（P2）。
   - 每次真实教程元数据提交前后，`t`/锚、币、RP、`field_rev`、同配置 `layout` qk、`forecast_key`、devices/fields/经济不变；只有 `seq` 与 `world.tutorial` 元数据变化；无 `CashEvent`、不调用 `capture_command`。
   - `advance_candidate("tutorial")` 只改三容器，不跑 `_tut07` 尾声副作用（避免点教程按钮补完成 TUT-07）；若复用现有函数，必须显式隔离并加断言。
3. reasons 映射：新增教程错误码/文案，保持与现有 `Reasons` 风格一致；未知码有兜底。
4. 测试：`tests/formal/ft10_t1a_runner.gd`，覆盖：
   - view 正常/legacy/future/非法 ID/只读/冻结/不泄露候选；
   - 四动作正例、幂等矩阵（已 completed 的 skip_step、同 resume 的 resume_step、已存在的 seen_help、已关闭的 skip_all）、`skip_all` 保留集合；
   - 无效 action/未知 ID/NO_CHANGE/ALREADY_COMPLETE 后 `state=="ready"`、seq/t 不变、无 toast；
   - 排队/冻结/失败 retry/跨 PID 一次；
   - 元数据隔离断言（t/锚/币/RP/field_rev/qk/forecast_key/devices/fields/economy 不变）；
   - R1–R4 顺序与 resume 清除。

### T1a-TUT（增量，可在 core 绿后单独提交/延后）

1. TUT-01：在 `progress.gd` 的 `_count_sales` 同真值点（`connected && income_uC>0`，任意合法建序/位置/场/离线批）完成；不等 A01 的 1C；退款/救助/单售/仅库存不完成。
2. TUT-02：在 `_a06_tick` 的同 ID 真实产电点完成；来源 `manual|auto`（Q2 裁定），排除 aid/thermal；A06 已 earned 后仍可完成；修完无出力/取消/删机不完成。
3. 完成只经 K4f `completed_delta`→`take_completions`→toast/历史；未存 tick 的内存完成不发 toast，保存后一次；失败/retry/pending/重开不重复；不新造队列/通知/状态。
4. 正反例覆盖 TUT-01/02；新轮/跨 PID。

## 不做

- 教程面板/复看/入口（T1b）；帮助正文/HelpUI/锚解析器；Esc 栈式化；设置任何部分；TUT-03..06/08；12 档；首次玩家；性能/Windows/native/24h；不写 V10-01..10 通过。
- 不改经济/价格/五 JSON/schema/经营规则/旧证据；不 push/PR/merge；不自我验收。

## 证据与回归

- 用 K4f `docs/verification/evidence/ft06/run-20261021T183051Z-k4f/drivers/ft06_run.py` 同类保护 wrapper，新增 `t1a` job＋`parse-t1a`；`P2_DELTA` 按实际产品改动更新（只列真实改动）。
- 全量回归 0 failures、`final` 精确 PASS、无 declared/superseded；新 run 目录 `run-YYYYMMDDTHHMMSSZ-t1a`；旧 run 0 diff；一引擎串行；sandbox/HOME/默认/输入/process gate 不变。
- 变异负控至少 5 个：用户错误进 `_fault`、元数据隔离泄漏、skip_all 清集合、R4 顺序错、未存 tick 发 toast；等价变异说明。
- 2.5h 检查点：若 core runner 未绿，保 WIP＋交接；不要硬扛。

## 交付

- 提交：feat / test / docs（不夹带 `.uid` 等未跟踪生成物）。
- 报告：`P/docs/verification/FT10-T1a-tutorial-core.md`（身份、范围、实现、测试、负控、证据、未验证、P1/P2/P3）。
- 交接：`P/docs/handoff/handoff-ft10-t1a-20261022.md`（review、绝对路径、run、SHA、模型/session、已做/未做/下一步）。
- 完成后交 PM 复核→统筹终验；不关闭 FT-10/M2。
