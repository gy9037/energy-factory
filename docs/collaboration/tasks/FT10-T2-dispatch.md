# FT-10 T2：TUT-03/04/05/06/08 谓词与 facts（派工）

状态：**PM 首验 P1=0；P2-1 H14 正文措辞微修中（T2-fix）**。分支 `feature/ft10-t2-tutorials` @ `8f6d314c`（879fbd09 feat / f7cb6859 test / fba222ed test / docs）；产品 4 src +227/−12；run `run-20261022T024609Z-t2r2` 57 结果/42 job 27,742/0、t2 197/0、t2shot 19/0、SHA 2,695/`3b50987c…be0d360c`；报告 17,954B/SHA `d15797ab…cc3cb`、交接 3,906B/SHA `ca229c7e…6dd1`；PM `2026-10-22-FT10-t2-review.md` 25,478B/SHA `be231ca0…a9b4`（P2-1 文案、P2-2/P2-3 接受）；T2-fix `feature/ft10-t2-fix`（起点 `8f6d314c`，执行者 `term_f2599522`）。执行者：Claude（Claude Code，Opus 5.5）；一个主要执行者。
工作目录：`P = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1`
研究根：`R = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle`

起点：`feature/ft10-art-integration` @ `59946374`（美术接入限定终验通过）。
新分支：`feature/ft10-t2-tutorials`（从 `59946374` 新建）。
时限：**6h 硬上限；3h 检查点**。核心谓词/真实来源未绿先保 WIP commit＋交接，不硬扛。

## 必读

1. 合同 v0.2.1 §5.1（R1–R4）、§5.2（TUT-01..08 行、facts 精确键）、§3.1、§10 I2/I4
2. T1a/T1b/T1b-fix/H/H-fix 终验（`R/research/2026-10-22-FT10-t1a-*`、`t1b-*`、`h-*`）
3. G0 复核/确认 `R/research/2026-10-22-FT10-g0-review.md`、`…g0-coordinator-confirmation.md`（Q3：TUT-03..06/08 归 FT-10，FT-06 保留 Progress 容器/复核）
4. `P/src/formal/model/progress.gd`、`session.gd`、`ui/tutorial_panel.gd`、`formal_main.gd`
5. `P/AGENTS.md`、`P/PROJECT.md`

## 目标（只做 TUT-03/04/05/06/08）

### TUT-03 科研／逐座升级

- 真实产 RP 且本轮在真实产 RP 后观察到余额 ≥1 RP → `rp_seen`。
- 实际 T1-01 资格存在且一次**真实选中设备升级到 ≥1** → `upgrade_seen`；T1-01 必须实际已研究；打开研究页/旧设备 L 不算。
- 两者成立 → 完成 TUT-03；facts 写入只在真实事件点，禁止 UI/预览/预测写入。

### TUT-04 扩建与落位

- 真实 `buy_expansion` 成功时记 `land_marks`（≤17、目录顺序、只关联本轮已购真实扩建）。
- 后来真实 build/move/layout 匹配改变该包新增 cells 的占用 → `expanded_used`；先购地后进教程仍可记录；失败/预览/纯打开不记。
- 两者成立 → 完成 TUT-04。

### TUT-05 自动维护／储能

- T2-01 已研究＋真实开启本场 `auto_maint` → `auto_enabled`；同轮真实 S 库存变化 → `stock_changed`；两者 → 完成 TUT-05。
- 开关不是“本机正在修”；不要求故意耗尽/热坏；打开面板不算。

### TUT-06 经营时段／储能

- 真实经营报告见 ≥2 个不同 phase → `phase_mask`；S 实际充电 >0／放电 >0 各一次 → `charge_seen`/`discharge_seen`；且用户明确确认 H07/H08/H12 已读（`seen_help`）→ 完成 TUT-06。
- 不要求六阶段等一整轮；可跳过/回看；确认阅读不冒称实际多赚。

### TUT-08 后期导览

- 用户明确确认 H14 已读 → 完成 TUT-08；面板标“导览已阅”，不是全部解锁/已掌握；呈现真实 22 设施/16 节点/六场下一资格与可定位入口；不新增免费资源。
- H14 正文已有；本片只接完成谓词/面板状态。

## 约束

- `advance_candidate` 只改三容器（achievements/tutorial/ach），不改币/RP/t/设备/土地/研究/锚；facts 由真实业务提供者构造，UI 不能声称。
- 所有完成只经 K4f `completed_delta`→`take_completions`→toast/历史；未存 tick 不弹，保存/retry 一次，新轮/跨 PID。
- 移除 TUT-03/04/05/06/08 的 `NOT_WIRED` 成员/提示；TUT-01/02/07 不动；TUT-06/08 必须在 H 正文/seen_help 之后（已完成）。
- 不改经济/价格/五 JSON/schema/合同/旧证据；不改 Art/Help/Settings/12 档/首次玩家；不 push/PR/merge；不自我验收。
- `progress.gd` 改动由 FT-06 复核；跑 FT-06 K3a/K4 系列回归。

## 测试与证据

- 扩展 `ft10_t1b_runner.gd` 或新 `ft10_t2_runner.gd`（真实 FormalMain/FieldView/Session）：
  - 每个 TUT 正例/反例：TUT-03 RP 前置/升级真实/T1-01 已研究/打开页不算/旧设备不算；TUT-04 购地/新增 cell 占用/失败/预览/纯打开/先购后进教程；TUT-05 T2-01/auto 开/库存变化/同轮/热坏/救助；TUT-06 两 phase/充/放/H07-H08-H12 显式确认/不足；TUT-08 H14 确认/未确认/面板导览已阅/不免费资源；
  - 保存/失败 retry/新轮/跨 PID；未存 tick 不弹/保存一次；完成顺序/去重；facts 校验/legacy/future；
  - 隔离：除 seq/tutorial 外 world/economy 不变；无 CashEvent；
  - UI：NOT_WIRED 对这些步骤消失；按钮/文案；焦点/Esc 不回退；1280/1920 截图如需要。
- 复用美术接入 run wrapper，新增 `t2`/`parse-t2`（或复用 t1b runner 组），全量回归 0 failures、final 精确 PASS；新 run；旧 run 0 diff；一引擎串行。
- 至少 5 个变异负控：facts 在预览/UI 写入、TUT-04 纯打开即完成、TUT-05 开关即完成、TUT-06 未确认 H 即完成、TUT-08 免费资源/未读即完成；等价说明。
- 3h 检查点：核心谓词未绿则 WIP＋交接，未完成 TUT 另派。

## 交付

- 提交：feat / test / docs（不夹带 `.uid` 等未跟踪生成物）。
- 报告：`P/docs/verification/FT10-T2-tutorials.md`（身份、逐 TUT 来源/谓词、测试、失败/retry、负控、未验证、P1/P2/P3）。
- 交接：`P/docs/handoff/handoff-ft10-t2-20261022.md`（review、绝对路径、run、SHA、模型/session、已做/未做/下一步）。
- 完成后交 PM 复核→统筹终验；不关闭 FT-10/M2。
