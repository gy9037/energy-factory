# 交接：FT-10 T1b-fix（T1b P2/P3 收口，review）

- **状态**：review（执行者不自我验收；未关闭 FT-10/M2；未写任何 V10 通过；面板/入口仍是候选）。
- **执行者**：Claude Opus 5.5（`claude-opus-5-5`），Claude Code session `54fe8ae4-be65-4501-a3e2-09bca089c3f2`；唯一主要执行者。
- **派工**：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/tasks/FT10-T1b-fix-dispatch.md`。
- **时间**：UTC 2026-10-21 21:14 开工，约 21:35 交付（约 25 分钟）；未触 1.5h 检查点与 3h 上限；无中断。
- **分支／SHA**：`feature/ft10-t1b-fix`，自 `d76f370e`。提交：`cfe12d3f` feat → `2b9cee41` test → docs 提交（本交接、报告、run 与负控证据）。无 push／PR／merge。

## 产物（绝对路径）

- 报告：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1/docs/verification/FT10-T1b-fix.md`
- 受保护 run（快照 `2b9cee41`）：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1/docs/verification/evidence/ft10/run-20261021T212155Z-t1bfix`（final PASS；48 结果；36 job 26,248/0；t1b 219/0；t1bshot 30/0＋6 PNG；SHA256SUMS 2,400 文件／`6d6612f1…ff40`）
- 负控（/tmp 预跑，非受保护）：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1/docs/verification/evidence/ft10/t1bfix-mutations-20261021T2120Z`（M1–M6 全杀；基线 219/0）
- 产品：`src/formal/formal_main.gd`、`src/formal/ui/tutorial_panel.gd`（无新文件）
- 测试：`tests/formal/ft10_t1b_runner.gd`

## 已做

1. Esc index 防回归断言（test-only）：confirm 为最后子节点且高于 recovery/history/tutorial/dialog/layout/information；恢复卡高于 history/tutorial。
2. 入口卡“跳过（本次不再提示）”＋结果“本次不再提示…下次启动若仍无教程记录会再提示”；不改 schema/`skip_all`。
3. TUT-03..06/08 在行文本、“从这里开始”tooltip、启动结果三处写明“本版本未接入完成判定”。
4. 键盘入口：快捷键 T（地图/信息页入口，IDLE、无修饰、无模态）；地图焦点环不变（ft07ui/ft08 依赖 5 节点）。
5. `_completion_notice` 在教程面板/通知历史打开时延后，关闭后取一次；K4f 队列/真值不变。
6. 入口卡加 `fid=="F01"` 与本运行 legacy 锁存；报告写明实际条件与转换后再现的已知限制。
7. 重居中/性能只记录。

## 未做／待定

- 按派工不做：HelpUI/H01–H14/锚、设置、TUT-03..06/08 谓词、12 档、首次玩家、物理 1920/Windows/native/DPI/性能/24h、经济/五 JSON/schema/旧证据。
- 待 PM 裁定：快捷键 T 是否足以作为 V10-02/08 前的键盘入口（未进焦点环）；入口持久状态与 legacy 转换后再现（需字段/规则，后续片）；信息页打开时 toast 未延后。

## 下一步

1. PM（Codex）复核 → 统筹终验。
2. H 片（先于 TUT-06/08 谓词）→ T2（移除 `NOT_WIRED`）。
3. 本分支不合并、不 push；用户当前 SHA 批准与协调者合并仍必需。
