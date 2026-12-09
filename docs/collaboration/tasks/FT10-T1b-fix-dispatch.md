# FT-10 T1b-fix：P2/P3 收口（派工）

状态：**dispatched（2026-10-22）**。执行者：Claude（Claude Code，Opus）；一个主要执行者。
工作目录：`P = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1`
研究根：`R = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle`

起点：`feature/ft10-t1b-tutorial-ui` @ `d76f370e`（T1b 限定终验通过）。
新分支：`feature/ft10-t1b-fix`（从 `d76f370e` 新建）。
时限：**3h 硬上限；1.5h 检查点**。核心未绿先保 WIP commit＋交接，不硬扛。

## 必读

1. T1b 终验 `R/research/2026-10-22-FT10-t1b-coordinator-acceptance.md`
2. T1b PM 复核 `R/research/2026-10-22-FT10-t1b-review.md`（P2/P3 全列）
3. T1b 报告 `P/docs/verification/FT10-T1b-tutorial-ui.md`
4. 合同 v0.2.1 §5.1/§6；T1a 终验 `R/research/2026-10-22-FT10-t1a-coordinator-acceptance.md`

## 目标（只收口 P2/P3，不扩范围）

1. **Esc index 防回归断言**（P3，test-only）：在 `ft10_t1b_runner.gd` 显式断言 `confirm.get_index() > recovery_results.get_index()`（以及 confirm/history 的同类顺序），锁住 `_open_confirm` 的 `move_child(confirm,get_child_count()-1)` 机制；不改产品行为。
2. **“跳过”文案/口径**（P2-①）：入口卡/结果文案改为“本次不再提示”（不是“不会再提示”）；不新增 schema、不改 T1a `skip_all` 语义；入口状态留后续片。
3. **NOT_WIRED 动作点可见**（P2-④）：对 TUT-03..06/08，在行文本/按钮 tooltip/启动结果至少一处明确“本版本未接入完成判定”；或在 T2 前禁用这些步骤的“从这里开始”。不能只在复看区。T2 接入后移除。
4. **键盘入口**（P2-⑤）：让“教程…”入口可聚焦/可从地图或状态栏 Tab 到达，或提供明确快捷键；面板内部键盘保持不变；不得破坏 ft07ui/ft08 既有键盘/焦点用例；如无法安全实现，明确 blocked 并保留 `FOCUS_NONE` + 记录，不硬塞。
5. **`_completion_notice` 延后**（P3-③）：教程面板/通知历史打开时，不更新/不弹完成 toast（或至少不在背后覆盖），关闭后再取；不改变 K4f 真值/队列。
6. **入口卡条件**（P3-①）：至少加 `fid=="F01"` 限制；legacy 档按报告口径处理（显示“旧档未记录教程”提示，或记录为已知不显示），不得把旧档当新档新手引导；报告写明实际条件。
7. **视图重居中/性能**（P3-②/④）：只记录，不强制改；若容易避免逐次重排可做，但不扩大。

## 不做

- 帮助正文/HelpUI/H01–H14/锚解析器（H 片）；SettingsStore/设置；TUT-03..06/08 完成谓词（T2）；12 档；首次玩家；物理 1920/Windows/native/DPI/性能/24h；不改经济/价格/五 JSON/schema/经营规则/旧证据；不 push/PR/merge；不自我验收。
- 不把 T1b-fix 写成 V10-01/02/08 或 FT-10/M2 通过；面板/入口仍是候选。

## 测试与证据

- 在 `tests/formal/ft10_t1b_runner.gd` 增加上述断言/用例；必要时新增少量 test-only helper；不改既有断言语义（除明确迁移并说明严格度）。
- 全量回归 0 failures、final 精确 PASS、无 declared/superseded；复用 T1b B run 的 `ft10_run.py` wrapper，新增/复用 `t1b`/`parse-t1b`；新 run 目录 `run-YYYYMMDDTHHMMSSZ-t1bfix`；旧 A/B/T1a run 0 diff；一引擎串行。
- 若 UI 文案/入口变化，补 1280×720@100/150（和 1920@150 离屏如已有）截图/几何断言；不新增资源。
- 至少 3 个变异负控：Esc index 断言失效、NOT_WIRED 只在复看、键盘入口不可达；等价说明。
- 1.5h 检查点：核心未绿则 WIP＋交接；不硬扛。

## 交付

- 提交：feat / test / docs（不夹带 `.uid` 等未跟踪生成物）。
- 报告：`P/docs/verification/FT10-T1b-fix.md`。
- 交接：`P/docs/handoff/handoff-ft10-t1b-fix-20261022.md`（review、绝对路径、run、SHA、模型/session、已做/未做/下一步）。
- 完成后交 PM 复核→统筹终验；不关闭 FT-10/M2。
