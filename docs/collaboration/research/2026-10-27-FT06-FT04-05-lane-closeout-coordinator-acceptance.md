# FT-06 FT-04/05 lane 收口 — 统筹终验（accepted-limited）

2026-10-28 01:20（Asia/Shanghai）。统筹：OpenCode 会话 `ses_e82f7c96affe17Vc7rtK159FTe`。
**声明：统筹未参与本 lane 的代码、测试或证据执行；本终验只做独立读源、读证据、复算和范围核对，不冒充第三方盲审。** 执行者为 Claude Sonnet 5（`ses_e82f26b91ffe…`）；PM 首验与 P2 复验由 Claude Opus 5.5 代理（`ses_e8215a9fbffe…`），原因见 §4。

`R = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle`；`P = R/product/energy-factory-art-p2-r2`。

## 一、结论

**accepted-limited**：接受 FT-04/05 lane 收口的 V06/V03 修复、V05/S2/S3 test-only 迁移、combined 56/56 tracked job 证据与 protection 结果；**不**接受其为“FT-04/05 全绿”或单次完整 run 全绿，**不**关闭 FT-04/05、FT-06、M2，**不**代表 Windows、首次玩家、性能或 UI 合并通过。

- P1 = 0；P2 = 0（PM 首验 P2-1/P2-2 已在 `ba0d867c` 关闭）；P3 = 已知项，见 §5。
- 分支：`feature/ft0405-lane-closeout`，HEAD `ba0d867c`（父 `677747b7` → `f62fd71d` → `5ae3b8b2` → base `e66f5e66`）。**未 push / 未 PR / 未 merge。**

## 二、身份与交付

| 项 | 值 |
|---|---|
| base | `e66f5e6641d5e30055b72a03c5324ab43b4a6aa5`（UI S1–S4 accepted-limited） |
| lane cherry-pick | `5ae3b8b2`（`23f0a29c` test-only，3 文件 +26 行） |
| r3 检查点 | `f62fd71d`（V06 修复；50 results，`v03load` 8 failures 后 STOP，报 blocked） |
| r4 增量 | `677747b7`（`ft05_v03_runner.gd`：`a04_streak=17`、7 处 command 进度；7 job + 3 parse 重跑） |
| P2 补证 | `ba0d867c`（docs/tools-only：交接 r4 段、报告 §11.8/§11.9、`combine` 子命令、P3 文档修正） |
| 产品 diff | `git diff e66f5e66..ba0d867c -- src/formal assets/formal content project.godot export_presets.cfg formal_main.tscn` **只有** `src/formal/model/operating_step.gd`（+4/−1，forecast_key 去 `fields[].ach`） |
| test diff | 4 个 `.gd`：`ft05_runner.gd`、`ft05_s1_job_runner.gd`、`ft05_v03_runner.gd`、`ft05_v09_runner.gd`；另新增 5 个 `.py` 工具/驱动 |
| r3 run | `P/docs/verification/evidence/ft06/run-20261027T115604Z-ft0405-closeout-r3/`（50 results：49 PASS + v03load FAIL 8） |
| r4 run | `P/docs/verification/evidence/ft06/run-20261027T143225Z-ft0405-closeout-r4/`（10 results：7 job + 3 parse，全 PASS） |
| combined | `combined-final-summary.json`：**56/56 PASS**，46 carried + 10 fresh，missing/unexpected/overlap 空，`r3_v03load_fail_not_carried_forward: true` |
| protection | `protection-result.json`：`pass: true`，1631 受保护文件 0 改；旧证据 mtime 代理 clean；全量 398k+ rehash 未跑（已声明局限） |
| 报告 | `P/docs/verification/FT06-FT04-05-lane-closeout.md`（§1–10 r3、§11 r4、§11.9 P2/P3） |
| 交接 | `P/docs/handoff/handoff-ft06-ft04-05-lane-closeout-20261027.md`（r3 段保留、r4 段新增） |

## 三、统筹独立核对 [已验证]

1. **产品范围**：`git diff --stat e66f5e66..ba0d867c -- src/formal assets/formal content project.godot export_presets.cfg formal_main.tscn` = 仅 `operating_step.gd` 4+/1−。没有 content/五 JSON/schema/save/UI 产品改动。
2. **r4 证据身份**：`tests/formal/ft05_v03_runner.gd` 最后触碰仍是 `677747b7`，raw SHA `e10e2bb9af263f66f10ef387219768f190d5db848a7c92cdff0ae2e5445f7f3e`；`677747b7..ba0d867c` 只改 3 个 docs/tools 文件，未碰 `.gd`/证据目录。
3. **V06**：`ft05_runner.gd` 的 V06 upgrade reference 在 `Commands.upgrade` 后补 `ProgressF5.advance_candidate(...,{"kind":"command","cmd":"upgrade"})`；r3 `ft05-01-result.json` 2,642 checks / 0 failures。
4. **V03**：`ft05_v03_runner.gd` 的 `resume_progress` F01 `a04_streak=17`（17 个有效售电 tick，`progress.gd:_count_streaks` 每 tick +1）；play 序列 7 处 command `advance_candidate`（priority/research/upgrade/priority/repair/paused on/off）逐一对齐 `session.gd:306`；`econ()` 未改、断言未放宽。r4 7 job：v03load 100/0、v03demo 45/0、v03reject 172/0、v03reopen 19/0、s1v09afford 43/0、v09mafford 12/0、v09pump 10/0。
5. **combined 可复现**：按文档命令
   `python3 tests/formal/ft0405_closeout_prepare_r4.py combine <r3> <r4> <new-dir>`
   实跑成功；`json.load` 比较 `carried-results.json` 与 `combined-final-summary.json` 均与 r4 已提交版本完全相同（新文件仅多一个末尾换行，字段/数值一致）。脚本要求输出目录不存在，避免覆盖已提交证据。
6. **PM 复核**：PM 首验 `research/2026-10-27-FT06-FT04-05-lane-closeout-pm-review.md`（15,698B / SHA `f6421f17…c29b5`）为 pass-with-limitations，P1=0/P2=2；复验 `research/2026-10-27-FT06-FT04-05-lane-closeout-pm-recheck.md`（12,049B / SHA `821552c2…b307f`）确认 P2-1/P2-2 关闭、无新 P1/P2，允许统筹终验。PM 独立重算 combined 56/56 一致，并补做已入库 r2/r3/r4 证据 git blob 重哈希（2,789/2,999/1,918 文件，0 mismatch、0 missing）。
7. **P2 关闭**：交接已有完整 “## r4 增量修复” 段（`677747b7`、r4 run、7 job、56/56、protection、未验项、`accepted-limited` 建议）；报告 §11.8 指向该段，§11.9 记录 P2/P3。`combine` 已入库并可复算。

## 四、验收边界与独立性

- 本终验的“接受”只到 **lane 收口的 tracked 56/56 job 宇宙**（pinned driver 的 47 job + 9 parse），不是一次完整单 run；r3 的 46 个 PASS 原样携带、r4 的 10 个新跑，combined 已明确来源与依赖。
- **PM 首验/复验为 Claude Opus 代理，不是 Codex/GPT 盲审**：`gpt-6-astra`、`gpt-5.6-terra` 均因 provider codex `usage_limit_reached` 不可用；`gpt-oss:20b` 试审因多处事实错误被判无效、未落盘。执行者为 Claude Sonnet 5，PM 代理与其同属 Claude 家族，独立性仅体现在不同 session、未参与执行。若 GPT/Codex 额度恢复，可补一次异族复核；在此之前本接受保持 limited。
- 统筹未参与执行；本报告不冒充第三方盲审。

## 五、已知 P3（不阻断，但不得被 56/56 掩盖）

1. `ft05_v03_runner.gd:203-204` 注释“G1 surplus is wasted”与“no waste”措辞矛盾；为保 r4 source SHA 未改，登记为 known P3。
2. `677747b7` 额外提交了约 66 个 `tests/formal/*.gd.uid` 及证据目录 `.uid` 噪声；建议后续加 `.gitignore` 或在交接说明。
3. protection 的旧证据为 mtime 代理；PM 已补做已入库证据 git blob 重哈希（0 mismatch/0 missing），但**未跟踪旧证据**仍未覆盖；全量 398k+ 内容哈希未跑。
4. 报告 numstat 的“added/removed”措辞实际是新增/删除行数合计；不影响数值。
5. 交接 “PM 首验后”子节标题与 `23:xx` 占位时间、报告 §11.9 “below”方向等文档措辞小问题。
6. **交接第 129–130 行“`operating_step.gd` 不在保护集内”表述不准确**：它在 1631 项保护集内，只是被登记为唯一授权产品例外；以本报告和报告 §7 为准。
7. `combine` 脚本的 `depends_on_ft05_v03_runner: false` 当前是写死值；PM 已确认 46 项实际不依赖该文件，但未来复用脚本时应改为计算值。
8. `a04_streak=17` 未逐帧复算；依据是恢复批 17 个有效售电 tick、`_count_streaks` 合同规则和在线实测值；PM 接受该口径。

## 六、未验 / 不声明

- FT-04/05 “全绿”作为单次完整 run：**不声明**；只接受 tracked 56/56 combined 证据。
- M2、FT-06 全量、FT-10 全量、Windows/native、首次玩家、性能、设置持久化：均未验，不声明。
- 全量旧证据内容哈希、未跟踪旧证据：未覆盖。
- UI S1–S4 的 `e66f5e66` 用户当前 SHA 批准/合并：仍未做；本 lane HEAD `ba0d867c` 包含 UI base + lane 修复，合并需用户另行批准。
- 分支未 push/PR/merge。

## 七、建议下一步

1. 用户对当前候选 `ba0d867c` 做 SHA 批准/合并决定（会同时包含 UI S1–S4 与 FT-04/05 lane 修复）；未批准前保持本地分支。
2. 合并/批准后，按既定优先级接 FT-06 覆盖/证据、首次玩家体验、M2 打包；Windows/native 与性能另列。
3. GPT/Codex 额度恢复后，可补一次异族 PM 复核；在此之前本 accepted-limited 不升级为“全绿/已关闭”。

## 八、证据索引

- 报告 `P/docs/verification/FT06-FT04-05-lane-closeout.md`；交接 `P/docs/handoff/handoff-ft06-ft04-05-lane-closeout-20261027.md`。
- r3 `P/docs/verification/evidence/ft06/run-20261027T115604Z-ft0405-closeout-r3/`；r4 `.../run-20261027T143225Z-ft0405-closeout-r4/`。
- PM 首验 `R/research/2026-10-27-FT06-FT04-05-lane-closeout-pm-review.md`；PM 复验 `R/research/2026-10-27-FT06-FT04-05-lane-closeout-pm-recheck.md`。
- 派单 `R/tasks/FT0405-LANE-CLOSEOUT-dispatch.md`、`R/tasks/FT0405-LANE-CLOSEOUT-resume-20261027.md`、`R/tasks/FT0405-LANE-CLOSEOUT-pm-review-dispatch.md`。
- 提交：`f62fd71d`（r3）、`677747b7`（r4）、`ba0d867c`（P2 docs/tools）。

## 九、2026-10-29 用户批准与合并范围（追加）

用户 2026-10-29 对本次 accepted-limited 终验回复“按你建议推进”。统筹核对后只做 **lane → UI 分支的本地 fast-forward**：`feature/ui-remainder-integration` 从 `e66f5e66` 前移到 `ba0d867c`；**未 push、未 PR、未 merge `main`**。原因：`origin/main` 仍是 P0 `7e1c46ba`，本地 HEAD 比它多 359 commits，包含 P1–P4 的 open PR（#5/#6/#8/#10）与 FT-06/FT-10/美术/UI；直接合 main 会绕过 P1–P4 的 Windows/首次玩家门禁。决定记录 `decisions/2026-10-29-ft0405-lane-merge-scope.md`。本次批准不改变本报告的 accepted-limited 边界；FT-04/05/FT-06/M2 仍未关闭。
