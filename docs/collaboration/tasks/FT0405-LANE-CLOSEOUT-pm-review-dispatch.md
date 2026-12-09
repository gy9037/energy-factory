# FT-04/05 lane 收口：PM 首验派单（GPT-6 Astra）

状态：**dispatched（2026-10-27 22:55 Asia/Shanghai）**。PM：opencode `concertcalendar/gpt-6-astra`（用户授权：Codex 额度受限）。只读审查，不写产品/证据/报告；输出到 `R/research/2026-10-27-FT06-FT04-05-lane-closeout-pm-review.md`。PM 首验不等于统筹终验，不关闭任务。

`R = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle`；`P = R/product/energy-factory-art-p2-r2`。

## 交付身份

- 分支 `feature/ft0405-lane-closeout`，base `e66f5e66`。
- `f62fd71d`：r3 检查点（V06 修复；50 PASS，`v03load` 8 failures 后 STOP，报 blocked）。
- `677747b7`：r4 增量修复（`tests/formal/ft05_v03_runner.gd` only；7 job + 3 parse 重跑；报告 §11；未 push/PR/merge）。
- 报告 `P/docs/verification/FT06-FT04-05-lane-closeout.md`；交接 `P/docs/handoff/handoff-ft06-ft04-05-lane-closeout-20261027.md`。
- r3 `P/docs/verification/evidence/ft06/run-20261027T115604Z-ft0405-closeout-r3/`；r4 `.../run-20261027T143225Z-ft0405-closeout-r4/`。

## 必核项

1. **身份与范围**：`git diff e66f5e66..677747b7 -- src/formal assets/formal content project.godot export_presets.cfg formal_main.tscn` 只有 `operating_step.gd`（4+/1−，forecast_key 去 `ach`）；test diff 5 文件（`ft05_runner.gd` V06、`ft05_v03_runner.gd` r4、`ft05_s1_job_runner.gd`、`ft05_v09_runner.gd`）＋工具脚本/证据；无 content/save/UI/schema/经济改动；未 push/merge；工作树仅 `.uid` 未跟踪。
2. **V06**：`ft05_runner.gd` 的 V06 upgrade reference 在 `Commands.upgrade` 后补 `ProgressF5.advance_candidate(...,{"kind":"command","cmd":"upgrade"})`，与 `session.gd:306` 合同一致；`econ()` 未改、断言未放宽；r3 `ft05` 2,642/0。
3. **V03**：`ft05_v03_runner.gd` 的 `resume_progress` F01 `a04_streak=17` 是否有合同依据（17 个有效售电 tick，`progress.gd:_count_streaks` +1/tick）；7 处 command `advance_candidate` 是否逐一对齐 Session（priority/research/upgrade/priority/repair/paused on/off），`before` 是否为命令前世界（注意 GDScript 引用，commands 内部 `duplicate(true)`）；`econ()` 未改；r4 v03load 100/0、v03demo 45/0、v03reject 172/0、v03reopen 19/0、s1v09afford 43/0、v09mafford 12/0、v09pump 10/0。
4. **证据与 gate**：r3 50 结果（r3 v03load FAIL 不得携带）；r4 10 结果（7 job + 3 parse）；`carried-results.json` 46 项逐项 result SHA/runner SHA/`depends_on_ft05_v03_runner:false`；抽核 3–5 个 carried 结果的 SHA 与 r3 文件一致，并抽核对应 runner 是否真的不依赖 `ft05_v03_runner.gd`；`combined-final-summary.json` 56/56、无缺/无重/无重叠是否为计算而非硬编码（读生成脚本）。
5. **r4 部分 final 的裁定**：r4 的 `final-integrity-complete.json` 是 `pass:false`（10/56，`not_run:{}`），而 `combined-final-summary.json` 是 56/56。请明确：前者是否只是部分 run 的诚实结果、后者是否可作 lane 级 gate；是否要求补一个正式的 combined final 文件（若要求，列为 P2/P1）。
6. **protection**：`protection-result.json` `pass:true`（1631 受保护 0 改；旧证据 mtime 代理、非全量 rehash）——方法局限是否可接受，列 P2/P3。
7. **报告/交接**：§11 是否保留 r3 blocked 记录、不覆盖 r2/r3 证据；报告数字/路径/SHA 与磁盘一致；“56/56”是否只限 pinned driver 的 FT-04/05-outside-K4a/K4b 宇宙；13 vs 22 NOT RUN 订正是否成立。
8. **未验项**：Windows/首次玩家/性能/全量旧证据 rehash 未做，不得被 56/56 掩盖。

## 输出

`R/research/2026-10-27-FT06-FT04-05-lane-closeout-pm-review.md`：结论（pass / needs-fix / pass-with-limitations）、P1/P2/P3、逐项 [已验证]/[推断]/[假设]、证据路径与行号、对 r4 部分 final 的明确裁定、是否允许进入统筹终验。60 分钟内；只读，不跑 Godot，不改 P。
