# FT-10 H：HelpUI＋H01–H11/H14＋锚解析器（派工）

状态：**dispatched（2026-10-22）**。执行者：Claude（Claude Code，Opus）；一个主要执行者。
工作目录：`P = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1`
研究根：`R = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle`

起点：`feature/ft10-t1b-fix` @ `5d7ec0a3`（T1b-fix 限定终验通过）。
新分支：`feature/ft10-h-help`（从 `5d7ec0a3` 新建）。
时限：**6h 硬上限；3h 检查点**。核心 HelpUI/锚解析未绿先保 WIP commit＋交接，不硬扛。

## 必读

1. G0 盘点 `P/docs/verification/FT10-G0-inventory.md`、G0 PM 复核 `R/research/2026-10-22-FT10-g0-review.md`、统筹确认 `R/research/2026-10-22-FT10-g0-coordinator-confirmation.md`
2. T1a/T1b/T1b-fix 终验与 PM 复核（`R/research/2026-10-22-FT10-t1a-*`、`t1b-*`、`t1b-fix-*`）
3. 合同 v0.2.1 §6（帮助/模态/焦点/返回）、§5.1（seen_help）、§8 V10-08；FT-01 §6
4. FT-08 结构稿稳定锚（`R/research/2026-10-19-FT08-*` / G0 盘点 §2.2）
5. `P/AGENTS.md`、`P/PROJECT.md`

## 目标

### 1. HelpUI

- 新增帮助面板（建议 `ui/help_panel.gd`，最多 1 个新 UI 文件；如复用现有模态也可，报告说明），支持：
  - `open(anchor, context)`：从当前焦点/页面打开对应帮助；
  - `return_to_source()`：关闭后回到打开前的控件/页面；失效时回安全位置，**不得选邻近设备/下一项**；
  - 只读：不写 world、不花钱/RP、不推进 tick、不提交经营命令；
  - 与现有模态优先级/Esc 栈式化（T1b）一致：Esc 只关最上层；恢复结果卡/布局确认/交易确认/教程面板存在时按既有优先序；帮助层最后且可关闭；
  - 1280×720@100/150、1920×1080@150 离屏可读；焦点可见、文字不裁切；截图入证据。

### 2. H01–H14 内容

- 按合同 §6/FT-01 §6 的主题写 H01–H14 的帮助正文（UI 文案；来源标注合同条目/行；不改五 JSON、不作为经济/合同真值；交 PM/内容审）。
- **本片做 H01–H11/H14**；H12/H13 的 settings 部分依赖 `settings/*` 锚（S 片），本片可正文先行、锚 `NOT_FOUND` 或待 S 补齐；不得实现 SettingsStore/设置 UI。
- 帮助正文应简明、可定位、无强迫损坏/付费教学；不把打开帮助当完成。

### 3. 锚解析器

- 合同锚：`region.field/Fxx`、`ops.field/Fxx/{flow,cash,risk}`、`research.node/T*-*`、`devices/Fxx/{id}/{select,upgrade,repair,sell}`、`layout/{save,apply,confirm}`、`settings/*`。
- 实现**固定映射表**：合同锚 → 现有 `focus_key`＋导航调用（`information_shell`/`formal_main`/`layout_dialog`），每个锚返回成功或 `NOT_FOUND`；失败不得选邻近控件/下一台设备；不改现有 `page/*` 键。
- `ops.field/{flow,cash,risk}` 与 `layout/{save,apply,confirm}` 目前无稳定键，需补 key（触碰 `information_shell.gd`/`layout_dialog.gd`，单写者串行）；`settings/*` 在 S 片前返回 `NOT_FOUND`/正文先行。
- `return_to_source` 记录打开前焦点/页面；帮助层关闭后还焦点；信息页/设备/研究/布局入口各测。

### 4. `seen_help` 显式提交

- 帮助面板“标记已阅读”只在用户明确点击时 `submit("tutorial",["seen_help",id])`；不得自动/打开即记；T1a 的 `seen_help` 模型写入点复用。
- H 片不实现 TUT-06/08 完成谓词（T2）；但 H 必须先于 TUT-06/08，避免空正文假完成。

### 5. T1b-fix P2-1 顺带收口

- 面板 `skip_all` 无记录成功路径文案改为“本次不再提示/下次启动若仍无教程记录会再提示”口径；补“开始引导→面板跳过→新 PID 再现”用例；不改 schema/T1a 语义。

## 不做

- SettingsStore/设置任何部分（S 片）；TUT-03..06/08 完成谓词（T2）；12 档；首次玩家；物理 1920/Windows/native/DPI/性能/24h；不改经济/价格/五 JSON/schema/经营规则/旧证据；不 push/PR/merge；不自我验收。
- 不把帮助/教程写成 V10-08 或 FT-10/M2 通过；H12/H13 不得冒充设置可用。

## 测试与证据

- 新 `tests/formal/ft10_h_runner.gd` + 真实 `FormalMain` SubViewport UI 用例：
  - HelpUI 从 region/ops/research/devices/layout/settings 各入口打开；锚成功/`NOT_FOUND`；不选邻机；`return_to_source` 回原控件/页面；
  - Esc 只关最上层、与交易/恢复/布局/教程面板优先序；焦点可见/键盘可达；
  - 只读：world/seq/币/RP/tick/选择不变；无 CashEvent；
  - H01–H11/H14 正文可见；H12/H13 `NOT_FOUND`/正文先行；`seen_help` 只在显式点击提交，一次、保存/失败/重开；
  - T1b-fix P2-1 skip_all 文案/用例；
  - 1280×720@100/150、1920@150 离屏截图/几何；文字不裁切。
- 复用 T1b-fix `ft10_run.py` 保护 wrapper，新增 `h`/`parse-h`；`P2_DELTA` 按实际新增 src 更新；全量回归 0 failures、final 精确 PASS；新 run 目录；旧 run 0 diff；一引擎串行。
- 至少 5 个变异负控：锚失败选邻机、打开帮助即 seen_help、帮助写世界、Esc 关多层、`return_to_source` 丢失；等价说明。
- 3h 检查点：HelpUI/锚解析核心未绿则 WIP＋交接；不硬扛。

## 交付

- 提交：feat / test / docs（不夹带 `.uid` 等未跟踪生成物）；如新增 `help_panel.gd` 在报告“scope 变更”列明。
- 报告：`P/docs/verification/FT10-H-help.md`（身份、范围、锚映射表、实现、测试、截图、负控、未验证、P1/P2/P3）。
- 交接：`P/docs/handoff/handoff-ft10-h-20261022.md`（review、绝对路径、run、SHA、模型/session、已做/未做/下一步）。
- 完成后交 PM 复核→统筹终验；不关闭 FT-10/M2。
