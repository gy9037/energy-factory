# FT-10 T1b：教程面板/入口/复看＋Esc 栈式化（派工）

状态：**dispatched（2026-10-22）**。执行者：Claude（Claude Code，Opus）；一个主要执行者。
工作目录：`P = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1`
研究根：`R = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle`

起点：`feature/ft10-t1a-tutorial-core` @ `f26a79f3`（T1a 已限定终验通过）。
新分支：`feature/ft10-t1b-tutorial-ui`（从 `f26a79f3` 新建）。
时限：**5h 硬上限；2.5h 检查点**。若面板/入口核心未绿，先保 WIP commit＋交接，不硬扛。

## 必读

1. T1a 终验 `R/research/2026-10-22-FT10-t1a-coordinator-acceptance.md`；T1a PM 复核 `R/research/2026-10-22-FT10-t1a-review.md`
2. G0 盘点 `P/docs/verification/FT10-G0-inventory.md`、G0 PM 复核 `R/research/2026-10-22-FT10-g0-review.md`、统筹确认 `R/research/2026-10-22-FT10-g0-coordinator-confirmation.md`
3. 合同 v0.2.1 §5.1（R1–R4、教程 query/submit/复看）、§6（帮助/模态/焦点/Esc）、§8 V10-02/V10-08
4. FT-01 §1–§3、§6、§8；K4f 通知/历史终验 `R/research/2026-10-22-FT06-k4f-coordinator-acceptance.md`
5. `P/AGENTS.md`、`P/PROJECT.md`

## 目标

### 1. 教程入口卡（首启显式，不自动 guided）

- 新档 `guided=false` 时，在 F01 显示醒目的“开始引导／跳过”卡片；**只有玩家点“开始引导”**才 `submit("tutorial",["resume_step","TUT-01"])` 并真实保存；点“跳过”才 `skip_all`。不得静默把新档改成 `guided=true`。
- 若玩家先自行建造并真实售电、TUT-01 已按真值完成，卡片应收起/不再要求补写；不得补写历史。
- 卡片不得抢交易/恢复/布局/结果卡的输入；恢复中不弹；关闭/跳过有明确结果。
- 入口卡归 T1b；T1a 的模型 API 不改。

### 2. 教程面板/复看

- 新增教程面板（建议 `ui/tutorial_panel.gd`，最多 1 个新 UI 文件；如复用现有 `ConfirmDialog` 也可，报告说明），显示 `Session.tutorial_view()`：
  - 当前推荐 `recommended`、`guided`、`resume_id`、completed/skipped/seen_help；
  - 动作：`skip_step`、`skip_all`、`resume_step`、`seen_help`；按钮禁用/原因来自 T1a reasons；
  - 只读复看：打开面板/复看不改变 guided、不重启教程、不写世界；关闭后回到原焦点；
  - 不显示未达成/未解锁内容；不把“打开面板/查看”当完成；不新增经济/奖励。
- 面板只经 T1a `tutorial_view`/`submit`，不另造队列/状态；完成呈现仍只经 K4f toast/历史。
- 1280×720@100/150、1920×1080@150 离屏（若可）；文字不裁切、焦点可见、Esc/关闭可用；截图入证据。

### 3. Esc 栈式化（独立提交/独立回归组）

- 现 `formal_main.gd` 的 Esc 分支会同时关闭 dialog/recovery/history；改为**只关最上层**，按现有模态优先级（确认/信息/布局/结果卡/帮助/教程面板/对话框/历史）逐层关闭，关闭后还焦点到来源控件；不得一次关多层。
- 不得改变交易/恢复/布局/结果卡的既有优先级；帮助/教程层加入后按合同 §6 仲裁。
- 该改动会影响 ft07ui/ft08 键盘用例；作为独立 commit＋独立回归组，不与面板代码混在一起验收；必要的 test-only 迁移需说明严格度。

### 4. 不做

- 帮助正文/HelpUI/H01–H14/锚解析器（H 片）；SettingsStore/设置任何部分；TUT-03..06/08；12 档；首次玩家；物理 1920/Windows/native/DPI/性能/24h；不改经济/价格/五 JSON/schema/经营规则/旧证据；不 push/PR/merge；不自我验收。
- 不把 T1a 的模型通过写成玩家可见 V10 通过；T1b 完成后面板/入口仍是候选，需 PM/统筹验收。

## 测试与证据

- 新 `tests/formal/ft10_t1b_runner.gd` + 必要的真实 `FormalMain` SubViewport UI 用例，覆盖：
  - 入口卡：新档显示、开始引导→真实 resume_step 保存、跳过→skip_all、自然完成→收起、恢复中不弹、不抢其他卡；
  - 面板：view 字段、四动作、禁用/原因、复看不改 guided/不写世界、关闭还焦点、键盘遍历；
  - Esc：各层单独/组合时只关最上层、焦点返回、不选邻机、不穿透；
  - 经济/元数据隔离：面板/入口操作前后 t/锚/币/RP/field_rev/qk/forecast_key/devices/fields/economy 不变；只 tutorial/seq 变；无 CashEvent；
  - K4f toast/历史不被覆盖/重复；未存 tick 不弹；
  - 截图/可读性、1280×720@100/150、1920@150 离屏；文字不裁切。
- 复用 T1a `ft10_run.py` 保护 wrapper，新增 `t1b`/`parse-t1b`；`P2_DELTA` 按实际新增文件更新；全量回归 0 failures、final 精确 PASS；新 run 目录；旧 run 0 diff；一引擎串行。
- 至少 5 个变异负控：入口卡自动 guided、复看改 guided、Esc 一次关多层、面板写经济、未存 tick 发 toast；等价说明。
- 2.5h 检查点：核心面板/入口未绿则 WIP＋交接，Esc 可另派；不硬扛。

## 交付

- 提交：feat / test / docs（不夹带 `.uid` 等未跟踪生成物）；Esc 独立 commit。
- 报告：`P/docs/verification/FT10-T1b-tutorial-ui.md`（身份、范围、实现、测试、截图、负控、未验证、P1/P2/P3）。
- 交接：`P/docs/handoff/handoff-ft10-t1b-20261022.md`（review、绝对路径、run、SHA、模型/session、已做/未做/下一步）。
- 完成后交 PM 复核→统筹终验；不关闭 FT-10/M2。
