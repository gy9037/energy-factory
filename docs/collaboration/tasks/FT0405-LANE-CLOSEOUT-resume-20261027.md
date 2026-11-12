# FT-04/05 lane 收口：恢复执行（Claude）

状态：**resumed（2026-10-27 19:20 Asia/Shanghai）**。统筹：OpenCode（本会话 `ses_e82f7c96affe17Vc7rtK159FTe`）；执行者：Claude（subagent，单主执行者）；PM 首验：GPT-6 Astra（Codex 额度受限，用户 2026-10-27 授权改用 opencode GPT）。
原派单：`R/tasks/FT0405-LANE-CLOSEOUT-dispatch.md`。中断交接：`P/docs/handoff/handoff-ft06-ft04-05-lane-closeout-20261027.md`。
`R = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle`；`P = R/product/energy-factory-art-p2-r2`。

## 一、统筹接手时核对到的现场

- 分支 `feature/ft0405-lane-closeout` 在 `5ae3b8b2`（`23f0a29c` 的无冲突 cherry-pick，3 个 test 文件 +26 行）。
- 工作树未提交候选 5 文件：`src/formal/model/operating_step.gd`（唯一产品改动）、`tests/formal/ft05_runner.gd`、`ft05_s1_job_runner.gd`、`ft05_v03_runner.gd`、`ft05_v09_runner.gd`；另有未跟踪 handoff。候选内容与交接一致。
- `run-20261027T032500Z-ft0405-closeout-r2`：40+ job PASS，含 9 个已观察 S3、18 个 HASH fixture、4 个非 HASH、`ft04m`/`ft04s`。`ft05` 在 2,641 checks 后 **1 failure：`V06 upgrade online == model`**，batch `FAIL; STOP`。`protection-result.json` 被 final gate 记为 `FAIL; preparation aborted`。
- 未跑（因 STOP）：`ft05s1s`、`s1ui`、`s1discard`、`s1v05`、`s2v05`、`s2guards`、`v03demo`、`v03load`、`v03reject`、`v03reopen` 及最终 protection/final。
- 无 Godot/引擎进程；r2 是当前唯一运行根。

## 二、V06 失败判定（统筹读源，待执行者独立复核）

`ft05_runner.gd:1060` 的 V06 reference 比较 online 与 model 的 `econ()`。失败 detail 显示两个世界**经济列完全相同**，唯一差异是 `tutorial.facts.upgrade_seen`：online `true`，model `false`。

原因：Session 在 `session.gd:306` 对 command 调用 `_progress(before, cand, {"kind":"command","cmd":cmd})`，`progress.gd:_command_facts` 会置 `upgrade_seen`；而 V06 的 model reference 只对 tick 调 `ProgressF5.advance_candidate`，`Commands.upgrade` 后没有补 command 进度事件。这是 FT-06 进度协议引入后 model reference 的保真缺口，不是经济差异。

**允许的 test-only 修复**：在 `ft05_runner.gd` 的 V06 upgrade reference 中，`Commands.upgrade(cat,w,1,0)` 之后、`mref()` 之前，按 Session 合同调用
`ProgressF5.advance_candidate(cat, w, up, {"kind":"command","cmd":"upgrade"})`，
并断言 `ok`；使 model 也产生同一 command 进度事实。**不得**把 `achievements`/`tutorial`/`fields[].ach` 从 `econ()` 排除，不得放宽断言，不得改 `progress.gd`/`commands.gd`/`session.gd`。
若独立复核发现经济列差异、或根因不是这一进度事实：**停并报 blocked**，不扩范围。

## 三、本轮目标

1. 落实上述 V06 reference 修复；保持 S1/S2/S3 现有迁移不变。
2. 新建 **r3 run 根**（`...-ft0405-closeout-r3`），用新的 `fixed-input.json` 绑定当前 5 文件 SHA（产品唯一例外仍是 `operating_step.gd`），完整跑 FT-04/05 矩阵与全部 22 NOT RUN；先跑 `ft05` 确认 V06 归零，再按原顺序跑完。不得覆盖/删除 r2 与更早失败证据。
3. 修复 `protection` 的准备失败并重跑：受保护 1631 文件、旧证据 0 diff、默认档一致、输入不变、HOME canary、process gate 全部要有实测结果；不得把“预计数量”当实测。
4. 正式报告 `P/docs/verification/FT06-FT04-05-lane-closeout.md`，交接 `P/docs/handoff/handoff-ft06-ft04-05-lane-closeout-20261027.md`（更新为最终版，不新建第二个同名）。报告必须含：身份表、产品 diff（只允许 `operating_step.gd`）、test diff、逐 job checks/failures、22 NOT RUN 逐项结果、V06 根因与修复、run manifest/SHA、保护与未验项、r2→r3 差异说明。
5. 全部通过后提交到 `feature/ft0405-lane-closeout`（不 push/PR/merge），记录 commit SHA。若仍有失败或 NOT RUN，如实登记并交 `accepted-limited` 候选，不得自宣全绿。

## 四、边界与节奏

- 产品只许改 `src/formal/model/operating_step.gd` 的 `forecast_key` 及其最小回归；其他仅 tests/docs/evidence。
- 不 push/PR/merge；不关闭 FT-06/FT-04/FT-05/M2；不宣称 Windows/首次玩家/性能通过。
- 一引擎串行；发现范围外真实产品缺陷立即停并报 blocked。
- 本轮 3h 硬上限；1h 检查点更新 handoff。到点先交当前产物与明确状态。

## 五、验收路径

执行者交 review（报告 + commit SHA + r3 final）→ Codex PM 首验（用户授权额度受限时改用 opencode `concertcalendar/gpt-6-astra`，独立读源/证据）→ 统筹终验。接受范围只到本 lane；FT-04/05 全绿需 0 failures 且全部预期 job 有结果或经 PM/用户明确登记。

## 六、2026-10-27 22:15 第二次恢复：V03 授权与增量 r4

r3 已交付 `f62fd71d`（报告 21,877B、交接 6,360B、r3 证据已提交，未 push）。V06 已 PASS（ft05 2,642/0），但 `v03load` 8 failures 后 STOP，6 job 未跑；执行者按“根因不同即停”正确报 blocked。

统筹独立读 `v03load-01-stdout.txt` 与 `ft05_v03_runner.gd` 后确认：8 条失败全部是 **test-only** 的 V03 model reference/期望缺口，不是经济或产品差异：

1. `saved/memory F01 exact ach`：在线 `a04_streak=17`（恢复批 17 个售电 tick，`progress.gd:_count_streaks` 每个有效售电 tick +1），测试却按 `default_field_ach` 期望 0。应改为 17，并在注释写明合同依据。
2. `play` 的 6 条：model reference 只用 `Commands.upgrade/repair/field_switch` 改世界，未像 Session 那样在成功 command 后调用 `ProgressV03.advance_candidate(...,{"kind":"command","cmd":...})`，导致 `tutorial.completed`（TUT-03）、`upgrade_seen`、A06 等进度事实缺失；经济列完全一致。按 V06 同一模式补 command 进度事实即可。
3. 这不是新产品缺陷，属于 PM 2026-10-22 已批准的 S2 test-only 迁移范围；本授权只允许改 `tests/formal/ft05_v03_runner.gd`，产品仍只许 `operating_step.gd` 的既有 `forecast_key` 改动。

**增量执行要求（不重复 r3 已完成的 49 个 PASS）：**

- 新建 r4 run 根，新 `fixed-input.json`/overlay（只 `ft05_v03_runner.gd` SHA 变化）。
- 先单跑 `v03load`；PASS 后跑 `v03demo`、`v03reject`、`v03reopen`，再跑 `s1v09afford`、`v09mafford`、`v09pump`（共 7 个）。
- r3 的 49 个 PASS 结果原样保留，不复制、不改写；在 r4 写 `carried-results.json`，逐 job 记录 r3 结果路径、result SHA、runner 文件 SHA、以及“该 runner 不依赖 `ft05_v03_runner.gd`”的核对结论；combined final 校验每个预期结果的状态与来源。不得把 r3 的 `v03load` FAIL 当 PASS 携带。
- `protection` 必须产出真实 `pass: true` 的结果（不是 r3 那种缺 `pass` 的 FAIL 形态）；旧证据全量 rehash 不可行时保留 mtime 代理并在报告声明局限。
- 更新报告/交接（加 r4 段，不覆盖 r3 blocked 记录），提交到同一分支（不 push/PR/merge）。若 V03 修复后仍出现经济差异或新产品缺陷，停并报 blocked。
- 新 3h 窗口；1h 检查点。PM 首验仍由 GPT-6 Astra 在交付后做。
