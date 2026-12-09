# FT-04/05 lane 收口：S1 产品切片＋S2/S3 test-only 迁移

状态：**accepted-limited（2026-10-28 01:20 Asia/Shanghai）**。交付 `feature/ft0405-lane-closeout` @ `ba0d867c`（r3 `f62fd71d` → r4 `677747b7` → P2 docs/tools `ba0d867c`）；终验 [coordinator-acceptance](../research/2026-10-27-FT06-FT04-05-lane-closeout-coordinator-acceptance.md)。原执行者 OpenCode DeepSeek 于 12:49 `ft05` V06 失败后中断；恢复派单见 [FT0405-LANE-CLOSEOUT-resume-20261027.md](FT0405-LANE-CLOSEOUT-resume-20261027.md)。执行者：Claude（单主执行者）；PM 首验（Claude Opus 代理，GPT 额度不可用）、统筹终验。不自我验收，不 push/PR/merge。

工作目录：`P = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2`
分支：`feature/ft0405-lane-closeout`，起点 `e66f5e66`（UI S1–S4 已接受限定 HEAD；产品代码等于已接受 UI 候选）。
研究根：`R = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle`

## 依据

- PM 独立裁定：`R/research/2026-10-22-FT06-ft0405-migration-review.md`（15 failures／22 NOT RUN 三类处置）。
- 并行 lane：`test/ft06-ft04-05-reference-migration` @ `3269b4db`，其中 test-only 迁移提交 `23f0a29c`；报告/交接在 `3269b4db` 的 `docs/verification/FT06-FT04-05-migration.md`、`docs/handoff/handoff-ft06-ft04-05-migration-20261021.md`。
- FT-06 任务卡：`R/tasks/FT-06-content-achievements.md`；K4f 终验：`R/research/2026-10-22-FT06-k4f-coordinator-acceptance.md`。

## 目标

把 FT-04/05 参考链 lane 从 15 failures／22 NOT RUN 推到可验收状态：S1 产品切片（forecast 缓存键排除进度容器）＋V05 test-only 合法化、S2 V03 经济字节＋v1 进度迁移、S3 V09 `profile_hash` 去进度迁移，并补跑完整矩阵。不得把“迁移主体通过”写成 FT-04/05 全绿；仍失败/NOT RUN 必须逐项登记。

## 执行步骤

1. **迁移主体**：把 `23f0a29c` cherry-pick 到本分支（只允许 3 个 test 文件 +26 行；冲突仅可 test-only 解决）。保留 `econ()`／`game()` 比较函数与断言意图。
2. **S1 产品切片**：`src/formal/model/operating_step.gd:171 forecast_key` 目前把 `fields`（含 `ach`）放进 key。改为排除每场 `fields[].ach`（进度容器），保留字段的经济列；补缓存键回归：仅 `ach` 变化必须同 key/命中/同决策，经济字段变化仍 miss。随后 test-only 合法化 `ft05_runner.gd` 的 `round_index +1` 变异：同步每场 `fields[].ach.round_index` 及 `tutorial.facts.layout_flow[].round_index`（按 v1 合同），断言仍为 ignored/same key。
3. **S2 test-only**：`ft05_v03_runner.gd` 的 V03 不再要求 FT05 恢复 M1 world-5 整 world 字节相等；改为经济 payload 完全一致＋`Progress.classify == "v1"`＋`World.validate == []`＋A01/对应 `sale_uC`/`ach` 的预期恢复。`v03reopen` 级联应随 `v03load` 归零。
4. **S3 test-only**：`ft05_v09_runner.gd` 新增 `profile_hash(w)`，去掉 `achievements`／`tutorial`／`fields[].ach` 后 hash；保留旧 `HASH` 常量与 profile 锚点，另加 fixture progress 为合法 v1 默认的独立断言。替换 v09/s1v09/s2v09/v09m 的 HASH 比较；不得重定旧锚点。
5. **补跑**：先跑 9 个已观察 S3 job；再跑 4 个非 HASH NOT RUN（s1v09 dusk、s2v09 afford/dusk、v09m dusk）；再跑 18 个 HASH fixture；最后 V05/V03 与完整 FT-04/05 矩阵（约 95 分钟）。新 run 根目录，不覆盖旧 run/失败证据；保护 1631 普通文件与旧证据 0 diff。
6. **交付 review**：报告 `P/docs/verification/FT06-FT04-05-lane-closeout.md`、交接 `P/docs/handoff/handoff-ft06-ft04-05-lane-closeout-20261027.md`；报告含身份表、产品 diff（只允许 `operating_step.gd`）、test diff、逐 job checks/failures、22 NOT RUN 补跑结果、run manifest/SHA、保护与未验项。

## 边界

- 产品只许改 `src/formal/model/operating_step.gd` 的 `forecast_key` 及其最小回归；不改经济／五 JSON／schema／save／UI／content／project.godot。
- 其他改动仅限 tests/docs/evidence；不得删除或放宽断言来“变绿”；语义变更必须写清合同依据。
- 不 push／PR／merge；不关闭 FT-06／FT-04／FT-05／M2；不宣称 Windows／首次玩家／性能通过。
- 一引擎串行；发现范围外真实产品缺陷立即停并报 blocked，不扩范围。
- 3h 硬上限／1.5h 检查点；到点先交当前产物与交接。

## 验收

执行者交 review → Codex PM 首验（独立读源/证据，核产品切片与三类迁移）→ 统筹终验。接受范围只到本 lane；FT-04/05 全绿需 0 failures 且 22 NOT RUN 全部有结果或经用户/PM 明确登记；否则只能 accepted-limited。
