# FT-10 T2-fix：H14 正文 P2-1 文案收口（派工）

状态：**统筹限定终验通过（2026-10-22 11:45；T2 文案项关闭）**。分支 `feature/ft10-t2-fix` @ `3c67d44a`；产品仅 `help_panel.gd` H14 一句、tests +7；run `run-20261022T031756Z-t2fix` 57 结果/42 job **27,956/0**、h 652/0、t2 198/0、SHA 2,695/`244e8f00…`；报告 6,398B/SHA `daba8cd7…`、交接 3,386B/`64a69362…`；PM 确认 `2026-10-22-FT10-t2-fix-pm-confirm.md` 6,245B/SHA `a1d1d3e7…5475`；统筹 `2026-10-22-FT10-t2-coordinator-acceptance.md` 8,350B/SHA `b27d13da…0073`。P2-1 关闭，无新 P1/P2；不关闭 FT-10/M2。执行者：Claude（Claude Code，Opus 5.5）；产品源单写者。
工作目录：`P = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1`
研究根：`R = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle`

起点：`feature/ft10-t2-tutorials` @ `8f6d314c`（T2 已交付 review；PM 首验 P2-1）。
新分支：`feature/ft10-t2-fix`（从 `8f6d314c` 新建）。
时限：**2h 硬上限；1h 检查点**。

## 必读

1. PM T2 首验 `R/research/2026-10-22-FT10-t2-review.md`（P2-1 §三）
2. T2 报告 `P/docs/verification/FT10-T2-tutorials.md`、交接
3. `P/src/formal/ui/help_panel.gd` H14 正文、`tests/formal/ft10_h_runner.gd`、`tests/formal/ft10_t2_runner.gd`

## 唯一目标（P2-1）

- 把 H14 正文“已知限制：设置页尚未接入。八段教程都按真实经营事件判定完成（TUT-06 还需确认已阅读 H07、H08、H12）。”改为准确表述，建议采用 PM §三：
  > 已知限制：设置页尚未接入。教程按真实经营事件或明确阅读确认判定完成（TUT-06 还需确认已阅读 H07、H08、H12；TUT-08 需确认已阅读本页 H14）。确认已阅读本页只表示“导览已阅”，不代表全部解锁或已掌握。完成历史见“通知历史…”。
- 只改这一句文案；不改谓词/facts/UI 结构/其他 Help 正文/经济/五 JSON/schema/合同/旧证据。
- 更新受影响测试的精确断言（h H14 正文、t2 T2-ui-T08 等），保持精确相等、严格度不降；不改测试意图。
- 重跑 h/t2 至少两组；最好跑全量回归（沿用 T2 run wrapper）0 failures、final 精确 PASS；新 run 目录；旧 T2 run 0 diff。
- 更新 T2 报告的“P2-1 已收口”状态/新 run/新 SHA；交接更新。若全量 run 时间不够，至少 h+t2+parse，并在报告明确未跑全量；但优先全量。

## 不做

- 不做 PM P3（仅 H14 seen→tick、恢复批、layout_apply 失败 retry、导览按钮 on-screen、H 标签、t2 恒真断言等）——另立 test-only 小片；不改 predicates；不做 Help/Settings/12 档/首次玩家/美术；不 push/PR/merge；不自我验收。

## 交付

- 提交：feat（文案）→ test（断言）→ docs（报告更新/交接/run 证据）。
- 报告：更新 `P/docs/verification/FT10-T2-tutorials.md` 的 P2-1/新 run；或新增 `P/docs/verification/FT10-T2-fix.md`（二选一，交接写清）。
- 交接：`P/docs/handoff/handoff-ft10-t2-fix-20261022.md`。
- 完成后交 PM 复核（短确认）→统筹终验；不关闭 FT-10/M2。
