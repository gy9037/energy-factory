# FT-10 H-fix：Esc 三层 P1＋seen_help 直接确认收口（派工）

状态：**dispatched（2026-10-22）**。执行者：Claude（Claude Code，Opus）；一个主要执行者。
工作目录：`P = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1`
研究根：`R = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle`

起点：`feature/ft10-h-help` @ `4fd351f4`（H 已交付 review；PM 首验发现 P1-①）。
新分支：`feature/ft10-h-fix`（从 `4fd351f4` 新建）。
时限：**3h 硬上限；1.5h 检查点**。P1 未绿先保 WIP commit＋交接，不硬扛。

## 必读

1. H PM 复核 `R/research/2026-10-22-FT10-h-review.md`（P1-① 全文）
2. H 报告 `P/docs/verification/FT10-H-help.md`
3. T1b/T1b-fix 终验与复核（Esc 栈、help 层）
4. 合同 v0.2.1 §6；T1a `seen_help` 模型

## 目标

### 1. P1-①（必须修）

**问题**：`_top_modal()` 在 help 可见时只看 confirm/recovery 是否有更高 index；若有就走 `_top_below_help()` 的固定优先序 confirm > recovery，忽略实际绘制 index。可达顺序“确认→F1 帮助→恢复卡到来”会让 Esc 关闭被遮住的 confirm，而可见的 recovery 不动。

**修复要求**：
- help 可见且 confirm/recovery 的 index 高于 help 时，返回**其中 index 最大者**（可见最上层），不按固定优先序；help 本身 index 最高时返回 help。
- 无 help 时保持既有 confirm > recovery 交易优先不变。
- 新增三层用例：升级确认→F1→恢复卡；断言 recovery index 最高、Esc 只关 recovery、help/confirm 保留；再 Esc 关 help；再 Esc 关 confirm；焦点/选择/世界/保存代不变。
- 补/保留 confirm/recovery/history/help 的 index 断言；重跑 h、ft07ui、ft08。
- 若选择“禁止 help 盖 confirm/recovery”替代方案，必须说明对既有 H-open-confirm 的影响并另记决定；优先按 index 最大者修复，保持帮助可读范围。

### 2. P2-1（同片收口，T2 前必须）

- 教程复看行的“标记已阅读”不得在未读正文时直接提交 `seen_help`：改为先打开该主题帮助面板/正文，或在帮助面板内确认；移除/改写教程行直接按钮。
- 迁移 T1b `T1b-panel-review`/`H-open-tutorial` 断言（精确、严格度不降）；新增“教程行→打开正文→确认→保存”和“未打开正文不能直接确认”用例。
- 不改 schema/T1a `seen_help` 语义；TUT-06/08 仍不实现。

### 3. 不做

- `help/progress/Axx`（P2-4，留后续 H2/FT-06 帮助进度页）；ops flow 页内 Tab（P2-3，留后续）；Settings/SettingsStore；TUT-03..06/08；12 档；首次玩家；物理 1920/Windows/native/DPI/性能/24h；不改经济/价格/五 JSON/schema/经营规则/旧证据；不 push/PR/merge；不自我验收。
- 不把 H-fix 写成 V10-08/H/FT-10/M2 通过；H 仍先于 TUT-06/08。

## 测试与证据

- 在 `tests/formal/ft10_h_runner.gd`（及必要 t1b 组）增加 P1 三层用例、P2-1 迁移/新用例；不改既有断言语义（除明确迁移并说明）。
- 全量回归 0 failures、final 精确 PASS、无 declared/superseded；复用 H `ft10_run.py` wrapper（`h`/`parse-h`/`hshot`），新 run 目录 `run-YYYYMMDDTHHMMSSZ-hfix`；旧 H/T1b/T1a run 0 diff；一引擎串行。
- 至少 4 个变异负控：`_top_modal` 固定 confirm 优先、不返回 index 最大、P2-1 仍直接提交、help 不关恢复卡；等价说明。
- 1.5h 检查点：P1 未绿则 WIP＋交接；不硬扛。

## 交付

- 提交：feat / test / docs（不夹带 `.uid` 等未跟踪生成物）。
- 报告：`P/docs/verification/FT10-H-fix.md`。
- 交接：`P/docs/handoff/handoff-ft10-h-fix-20261022.md`（review、绝对路径、run、SHA、模型/session、已做/未做/下一步）。
- 完成后交 PM 复核→统筹终验；不关闭 FT-10/M2。
