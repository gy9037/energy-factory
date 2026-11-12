# FT-06 K4f：正式通知 UI 与完成呈现（派工）

状态：**dispatched（2026-10-22）**。执行者：Claude（Claude Code，Opus）；一个主要执行者。
工作目录：`P = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1`
研究根：`R = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle`

起点：`feature/ft06-k4e-tut07` @ `5fda8540`（K4e 已统筹终验通过；不要重做 K3a/K3a-P2/K4a–K4e 已验收切片）。
新分支：`feature/ft06-k4f-notification-ui`（从 `5fda8540` 新建）。
时限：150 分钟；API 限额、上下文压缩、退化或反复空转时**立即停**，先保 WIP commit（不 reset/checkout），写交接，不硬扛。

## 必读（先读再动手）

1. `R/research/2026-10-22-FT06-k4e-coordinator-acceptance.md`
2. `R/research/2026-10-22-FT06-k4e-review.md`
3. `P/docs/verification/FT06-K4e-TUT-07.md`
4. `P/docs/verification/FT06-K4d-Notification-Delta.md`
5. `R/research/2026-10-19-FT06-FT10-outline-v0.2.1.md` §3.2、§5.2（TUT-07 行、图纸来源桥及定序）、§6 通知边界
6. `R/research/2026-10-14-FT01-formal-content-contract-v1.0.0.md` §7（A01–A06 名称/触发；通知名称的唯一来源）
7. `P/AGENTS.md`

## 本片目标（只做这些）

### 1. 正式完成通知

- 成就与教程完成的通知从“覆盖现有 notice 行”改为**追加式呈现**：不得覆盖/吞掉 command notice、恢复通知、布局/故障/结果卡。
- 通知只在**成功保存/提交之后**产生；保存失败、pending/HALTED、retry 失败、recovery 未 ready、新 PID 加载均不得发“已达成”通知，也不得重复通知。
- 恢复批完成时合并延后到 ready；交易/故障/恢复结果卡/布局确认存在时，教程通知最后且可关闭（合同 §6）。
- 通知只负责呈现，不是真值；不得回写 world、不得补存、不得二次奖励。

### 2. TUT-07 `completed_delta` 呈现

- K4e 已返回 `completed_delta` 但未接通知。本片把它接入**同一** Session→formal_main 单一消费者，显示“教程完成：TUT-07 双场/布局”一类可读提示。
- 只在 TUT-07 真实完成且随成功保存提交后显示一次；旧位/重放/失败/重开不得补发。
- 不新增第二套队列/通知通道；沿用现有 `take_*` 单一消费者模型（可扩展现有队列，不抢 FT-08 的队列）。

### 3. 通知历史与名称

- 增加有界“通知历史”入口（按钮/面板均可），至少显示**已持久保存**的成就/教程完成记录；加载旧档可看到历史记录，但**不重放 toast**。
- 历史只从已保存 world 的 achievements/tutorial completed 派生即可，不新增 world 顶层字段、不新增持久化日志；上界与合同一致（成就 ≤6、教程 ≤8）。
- 成就/教程名称只来自 FT-01 §7 合同文本，做成 UI 呈现表（ID→短名）；未知 ID 回退显示 ID；不得改五个内容 JSON、不得把名称写成经济/合同真值。
- 通知队列本身有界：成就 ≤6、教程 ≤8；稳定顺序（A01..A06、TUT-01..08）；同轮重复保存不重复入队。

### 4. TUT-07 图纸桥 UI 串行门（PM 建议同片收口）

- 图纸保存后，若桥记录为 `pending`（含 HALTED/retry）或 `queued`（作业运行中），布局对话框的“应用到游戏”确认必须被阻止，并显示“图纸已存，教学记录处理中；结果明确后再应用”。
- 只有桥结果明确为已记录（`saved`/`same`）后才解除该引导的应用确认；失败/`unrecorded` 必须明确说明“教学记录未保存/未记录”，不得让用户误以为应用会计入 TUT-07；不得改变普通经营队列顺序或加经济门槛。
- 该门只串行化 TUT-07 引导流程，不阻断普通布局应用；实现需有可测的 Session 状态查询，不靠 UI 猜。

### 5. 截图与可读性

- 用真实 `FormalMain`（真实 Session/真实保存）产出至少：
  - 1280×720 默认缩放下“完成通知 + 命令 notice 同时可见”的截图；
  - 1920×1080 @ 150% 缩放下通知历史面板可读、不裁切（若现有窗口矩阵无法稳定跑 1920，则用 1280@150% 并在报告说明）。
- 截图入 `docs/verification/evidence/ft06/run-*`，记 SHA；检查文本不溢出、不被状态栏裁切；不引入新美术资源/第三方资源。

## 测试与证据

- 新增 `tests/formal/ft06_k4f_runner.gd`（可 extends K4e runner），至少覆盖：
  1. 成功保存后成就/教程通知入队；command notice 不被覆盖；
  2. 队列有界、顺序稳定、重复保存去重；
  3. 保存失败/pending/retry 失败不发通知；成功 retry 只发一次；
  4. 旧档加载不重放 toast，历史可读；
  5. TUT-07 `completed_delta` 只呈现一次；恢复批延后 ready；
  6. 名称映射与未知 ID 回退；
  7. 真实 UI：通知与命令 notice 并存、历史面板打开/关闭、截图；
  8. 图纸桥 pending/queued 时应用确认被阻止；记录成功后才解除；`unrecorded` 明确提示。
- 用 `P/docs/verification/evidence/ft06/run-20261021T171825Z-k4e/drivers/ft06_run.py` 的同类保护 wrapper，新增 `k4f` job 与 `parse-k4f`；`P2_DELTA` 按实际产品改动更新（只列真实改动，不静默扩项）。
- 全量回归 0 failures、`final` 精确 PASS、无 declared/superseded；新 run 目录 `run-YYYYMMDDTHHMMSSZ-k4f`，旧 run 0 diff；一引擎串行；sandbox/HOME/默认档保护不变。
- 至少 5 个变异负控（通知早于 commit、失败重复、队列越界、覆盖 command notice、绕过 UI 门）；等价变异必须说明。

## 边界（硬约束）

- 产品源码优先只改 `formal_main.gd`、`progress.gd`、`session.gd`、`layout_dialog.gd`；如必须新增 1 个 UI 文件，必须在报告“scope 变更”节单列并交 PM/统筹裁定，不静默扩项。
- 不改经济/价格/五 JSON/schema/保存周期/锁/pending 语义/合同/旧证据；不做 TUT-01..06/08、A07、FT-10、FT-04/05 全量、性能/Windows/native/24h。
- 不 push/PR/merge；不自我验收；执行者交 `review`。
- 不跑第二引擎；不覆盖旧 run；不把聊天当交接。

## 交付

- 提交：feat / test / docs（不夹带 `.uid` 等未跟踪生成物）。
- 报告：`P/docs/verification/FT06-K4f-Notification-UI.md`（身份、范围、实现、测试、截图、负控、未验证、P1/P2/P3）。
- 交接：`P/docs/handoff/handoff-ft06-k4f-notification-ui-20261022.md`（状态 review、绝对路径、run、SHA、模型/session、已做/未做/下一步）。
- 完成后交 PM 复核→统筹终验；不关闭 FT-06、不宣称 M2。
