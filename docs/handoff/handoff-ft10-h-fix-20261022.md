# 交接：FT-10 H-fix（Esc 三层 P1-①＋教程行 seen_help 收口 P2-1，review）

- **状态**：review（执行者不自我验收；未关闭 FT-10/M2；未写 V10-08／H／FT-10／M2 或任何 V10 通过；H 仍先于 TUT-06/08）。
- **执行者**：Claude Opus 5.5（`claude-opus-5-5`），Claude Code session `e9c2c882-ff6f-4728-aa20-8a2a4cf00bbc`；唯一主要执行者。
- **派工**：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/tasks/FT10-H-fix-dispatch.md`；PM 首验：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-22-FT10-h-review.md`。
- **时间**：UTC 2026-10-21 22:42 开工，22:55 受保护 run final PASS，23:10 负控完成，随后写报告/交接（约 40 分钟）；未触 1.5h 检查点与 3h 上限；无中断、无 WIP 提交。
- **分支／SHA**：`feature/ft10-h-fix`，自 `4fd351f4`。提交：`47f7cc51` feat → `2eff5284` test → docs 提交（本交接、报告、run 与负控证据）。无 push／PR／merge。

## 产物（绝对路径）

- 报告：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1/docs/verification/FT10-H-fix.md`
- 受保护 run（快照 `2eff5284`）：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1/docs/verification/evidence/ft10/run-20261021T224727Z-hfix`（final PASS；51 结果精确集合；38 job 27,140/0；h 650/0；t1b 224/0；ft07ui 19,589/0；ft08en 133/0；ft08sale 319/0；hshot 93/0＋12 PNG；SHA256SUMS 2,503 文件／`6473d56a…8b67`；104 process gate 全 `games:[]`）
- 负控（/tmp 预跑，非受保护）：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1/docs/verification/evidence/ft10/hfix-mutations-20261021T2247Z`（MA–ME 5/5 全杀；基线 h 650/0、t1b 224/0）
- 产品：`src/formal/formal_main.gd`（`_top_modal`）、`src/formal/ui/tutorial_panel.gd`（复看帮助行）
- 测试：`tests/formal/ft10_h_runner.gd`（新 5 组＋H-open-tutorial 1 断言）、`tests/formal/ft10_t1b_runner.gd`（T1b-panel-review／T1b-panel-actions 迁移）

## 已做

1. **P1-①**：help 可见时 `_top_modal()` 返回 help 与其上 confirm/recovery 中绘制 index 最大者；无 help 时 confirm > recovery 固定序不变。新增“升级确认→F1→恢复卡”三层用例（Esc 依次关卡→帮助→确认，焦点/选择/世界/保存代不变）、无 help 序用例、构造绘制序 index 用例；重跑 h/ft07ui/ft08（及全量 51）0 failures。
2. **P2-1**：教程复看帮助行移除直接“标记已阅读”，只留“阅读…”；确认只在帮助面板正文旁。迁移 T1b-panel-review（门控断言搬到帮助面板、精确）、T1b-panel-actions（阅读…→正文→帮助内确认，同一 `act`）、H-open-tutorial；新增“未打开正文不能直接确认”与“教程行→打开正文→确认→保存→新 PID”用例。
3. 变异负控 5 个：固定 confirm 优先、不取 index 最大、P2-1 仍直接提交、help 不让恢复卡、恢复卡不抬高；MB 的等价说明见报告 §4.2。
4. 未选“禁止 help 盖 confirm/recovery”替代方案；H-open-confirm 不受影响，无需另记决定。

## 未做

- 按派工不做：`help/progress/Axx`（P2-4）、ops flow 页内 Tab（P2-3）、Settings/SettingsStore、TUT-03..06/08、12 档、首次玩家、物理 1920/Windows/native/DPI/性能/24h、经济/价格/五 JSON/schema/经营规则/旧证据。
- 帮助在 history／扩建对话框／信息页内确认之上的组合仍未单测（PM P3-6）；恢复卡仍用 host `_open_recovery_results`＋夹具记录触发。

## 下一步

1. PM（Codex）复核 `47f7cc51`／`2eff5284` 与 run 证据 → 统筹终验。
2. 后续：P2-3／P2-4 收口、S0/S（settings 锚、H12/H13 设置部分）、T2（TUT-03..06/08）。
3. 本分支不合并、不 push；用户当前 SHA 批准与协调者合并仍必需。
