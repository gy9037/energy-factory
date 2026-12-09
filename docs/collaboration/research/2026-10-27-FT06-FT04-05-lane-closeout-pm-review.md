# FT-06 FT-04/05 lane 收口 PM 首验（代理）

- 日期：2026-10-27
- 派单：`R/tasks/FT0405-LANE-CLOSEOUT-pm-review-dispatch.md`
- 审查对象：分支 `feature/ft0405-lane-closeout`，r3 `f62fd71d` + r4 `677747b7`（均未 push）
- 路径约定：`P=/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2`，`R=/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`
- 性质：**PM 首验（第一道验收）**，不是统筹终验，不关闭任务
- 方式：只读。未改 P、证据或产品报告；未运行 Godot；未 push 或 merge。本文件是唯一写入的文件。

---

## 0. 代理身份声明

- 本审查由 **Claude Opus（provider `concertcalendar`，model `claude-opus-5-5`）代理 PM（Codex）** 完成，**不是 Codex/GPT 盲审**，也不冒充 Codex/GPT 盲审。
- 代理原因 [已验证]：opencode 下的 GPT 模型（`gpt-6-astra`、`gpt-5.6-terra`）都被 codex `usage_limit_reached` 挡住，无法调用。
- 曾用 `gpt-oss:20b` 试审，结果作废、未落盘 [已验证]。原因是行号与事实错误：它把 V06 修复定位在 93–98 行，实际在 `ft05_runner.gd` 约 1059–1064 行；还把 `ft05_v03_runner.gd:89` 的 tick 调用（`{"kind":"tick"}`）当成 command 调用。
- 执行者自述为 Claude Sonnet 5，与本审查者同属 Claude 家族。因此本审查的"独立性"只是**不同 session、未参与执行**，不是不同模型家族。统筹终验时应考虑这一点；如条件允许，GPT/Codex 额度恢复后可补一次异族复核。

---

## 1. 结论

**pass-with-limitations**：允许进入统筹终验，前提是登记下面的 P2 项（建议补一个 docs-only 提交）。

| 级别 | 数量 | 摘要 |
|---|---|---|
| P1 | 0 | 无阻断问题 |
| P2 | 2 | ① 交接文件声称有 r4 段，实际没有；报告 §11.8 引用悬空；全文没有 `677747b7`。② `combined-final-summary.json` / `carried-results.json` 没有入库生成脚本，数值正确但不可复现 |
| P3 | 7 | `.uid` 噪声提交；V03 第 203/204 行注释矛盾；报告 §5.2/§5.5 计数错误；"22 NOT RUN" 口径表述；mtime 保护代理的局限；派单"test diff 5 文件"不准确；§2 numstat 基准未注明 |

**对 r4 部分 final 的裁定**：r4 `final-integrity-complete.json` 的 `pass:false` 是部分运行的**诚实结果，不算缺陷**。lane 级 gate 以 `combined-final-summary.json` 为准，本审查已独立重算并确认一致。但该 combined 文件是一次性生成的，缺少入库脚本，列为 P2 而不是 P1（详见 §3.5）。

---

## 2. 问题清单

### P1

无。

### P2-1 交接和报告缺少 r4 记录 [已验证]

- `P/docs/handoff/handoff-ft06-ft04-05-lane-closeout-20261027.md`：
  - 第 1 行标题、第 10–11 行声称有"r4 段（本次新增）"，但全文 86 行**没有任何 r4 段**，grep 不到 `677747b7`。
  - `git diff f62fd71d..677747b7` 对该文件只改了头部。
  - 第 16 行状态仍是"blocked (r3 时点)"；第 71–81 行"建议下一步"仍是 r3 时点的内容。
- `P/docs/verification/FT06-FT04-05-lane-closeout.md` §11.8（第 652–656 行）写"SHA 记录在交接 r4 段"，但这个段落不存在，引用悬空。报告全文也 grep 不到 `677747b7`。
- 依据：`R/tasks/FT0405-LANE-CLOSEOUT-resume-20261027.md` §六（第 45–62 行）的 r4 授权明确要求"更新报告/交接（加 r4 段）"。
- 处理建议：执行者补一个 docs-only 提交，在交接里加入 r4 段（含 `677747b7`、r4 run 目录、10 fresh + 46 carried = 56/56、未验项），更新状态行和下一步，并让报告 §11.8 能找到实际落点。这类改动不影响产品或证据，不需要重跑。

### P2-2 combined/carried 缺少入库生成脚本 [已验证]

- `P/docs/verification/evidence/ft06/run-20261027T143225Z-ft0405-closeout-r4/combined-final-summary.json` 和 `carried-results.json`（mtime 22:59/23:00）在仓库里找不到生成它们的脚本：
  - `P/tests/formal/ft0405_closeout_prepare_r4.py` 只有 `prepare` 和 `protect` 两个子命令，grep 不到 combined 或 carried；
  - r4 driver `drivers/ft0405_run.py` 只生成本 run 目录的 final（第 400–419 行）。
- 本审查用 python 独立重算后，数值完全一致（见 §3.4），因此**结果可信**。但别人无法用入库脚本复现这一步，审计链条有缺口。
- 处理建议：补一个正式的 combined final 生成脚本（例如在 `ft0405_closeout_prepare_r4.py` 加 `combine` 子命令），输入 r3/r4 run 目录，输出与现有 JSON 字节一致或字段一致的结果。或者至少在报告里写明生成方法和可复算命令。可以和 P2-1 一起做成一个 docs/tools-only 提交。

### P3

1. **`.uid` 噪声** [已验证]：`677747b7` 额外提交了 66 个 `tests/formal/*.gd.uid` 和若干证据目录下的 `.uid`，都是 Godot sidecar，与修复无关。建议以后加入 `.gitignore`，或在交接里说明。
2. **V03 注释矛盾** [已验证]：`P/tests/formal/ft05_v03_runner.gd` 第 203 行注释写"G1 surplus is wasted"，第 204 行写"no waste"，互相矛盾。`a04_streak=17` 由在线实测确认（见 §3.3），只是注释需要澄清。
3. **报告计数错误** [已验证]：
   - §5.2 第 188 行写"49 model/session jobs PASS… sum ≈ 49,740"。实测 r3 是 40 个 run job PASS，checks 合计 54,339，另有 9 个 parse PASS，加 1 个 FAIL（v03load），共 50 个 results。第 189–191 行写"41 run jobs"，这是含 v03load 的数。
   - §5.5 写"r3 ran and PASSED 7"，但只列了 6 个（ft05s1s、s1discard、s1ui、s1v05、s2guards、s2v05）。
4. **"22 NOT RUN"口径** [已验证]：§5.5 说 r2 final 缺 13 项，这一点成立。但派单里的 22 来自 `R/research/2026-10-22-FT06-ft0405-migration-review.md:21`（r1/pre 阶段 `final-integrity.not_run` 22 项），两者口径不同。报告把 22 称为"unverified"不准确，应改成"口径不同（r1/pre 对比 r2）"。
5. **mtime 保护代理的局限** [已验证]：r4 protection 用 mtime 加 1631 个受保护文件的哈希做检查，旧证据只看 mtime。本审查补做了 git blob 重哈希，覆盖 r2/r3/r4 已入库证据（2789/2999/1918 个文件，0 mismatch，0 missing），部分弥补了这一局限。**未跟踪的旧证据仍未覆盖。**
6. **派单"test diff 5 文件"不准确** [已验证]：有改动的 `.gd` 实际是 4 个，另外新增了 5 个 `.py` 工具（见 §3.1）。报告 r3 §2 写的 4 个文件是对的。这是派单的笔误，不是执行问题。
7. **§2 numstat 基准未注明** [已验证]：报告第 59–63 行的 numstat 是相对 `5ae3b8b2` 的，不是相对 base。相对 base 的数字是 23/8/43(r3)/34。建议注明基准。

---

## 3. 逐项证据（派单第 1–8 项）

### 3.1 第 1 项：身份与范围 [已验证]

- HEAD 是 `677747b7`（2026-10-27 23:06 +0800），父链为 `f62fd71d`（22:04）→ `5ae3b8b2` → `e66f5e66`，未 push。
- 产品 diff 只有 `src/formal/model/operating_step.gd`（+4/−1），在 `f62fd71d` 引入：第 171–175 行附近，forecast_key 改为用 `w["fields"].duplicate(true)` 复制后再 erase `ach`。
- 测试 `.gd` 改动有 4 个：`ft05_runner.gd`、`ft05_s1_job_runner.gd`、`ft05_v03_runner.gd`、`ft05_v09_runner.gd`。
- 新增 5 个 py 工具：`ft0405_closeout_batch.py`、`ft0405_closeout_batch_r3.py`、`ft0405_closeout_prepare.py`、`ft0405_closeout_prepare_r4.py`、`ft0405_closeout_protect_r3.py`。
- 没有 content、save、UI 或 schema 改动。
- `git status --untracked-files=no` 干净。未跟踪文件只有 `.uid`，以及更早 run 的 home-canary/scratch 目录，与本 lane 无关。

### 3.2 第 2 项：V06 修复 [已验证]

- `P/tests/formal/ft05_runner.gd:1059-1064`：在 `Commands.upgrade(cat,w,1,0)` 之后调用 `ProgressF5.advance_candidate(cat,w,up,{"kind":"command","cmd":"upgrade"})`，并断言返回 ok。第 1064 行的 `eq(... econ(mref(up,t2)))` 断言**没有改动**，即没有放宽期望值。
- 这与产品路径一致：`P/src/formal/session/session.gd:306` 中是 `_progress(world,res["world"],{"kind":"command","cmd":cmd})`。
- 同一 diff 里还有：v07_trace 的前置 progress（约第 1228–1238 行），以及 V05 新增的两个变异用例 `v5_next_round_metadata` 和 `"ach sale_uC only"`。
- r3 `ft05-01-result.json` 结果为 2642/0。

### 3.3 第 3 项：V03 修复 [已验证 / 推断]

- [已验证] `P/tests/formal/ft05_v03_runner.gd` 的 `econ()`（第 68–71 行）和 META（第 34 行）没有改动。
- [已验证] 第 89 行是 `mref` 里的 tick 调用（`{"kind":"tick"}`），**不是** command 调用。gpt-oss 试审在这里判断错了。
- [已验证] 7 处 command progress 调用：

  | 行 | cmd | 对应的 Session 操作 |
  |---|---|---|
  | 300 | priority | submit("priority") |
  | 312 | research | submit("research") |
  | 330 | upgrade | 升级按钮 |
  | 343 | priority | submit("priority") |
  | 363 | repair | 修理按钮 |
  | 375 | paused | submit("paused", true) |
  | 382 | paused | submit("paused", false) |

  这些 cmd 字符串都和 `session.gd:288-301` 的分派一致。
- [已验证] `before` 引用（`sh_pre_*`）是安全的。`Commands.set_priority/upgrade/field_switch/repair`（`commands.gd:186/219/235/274`）和 `Tech.research`（`tech.gd:35`）都会先 `w.duplicate(true)` 再修改，所以 before 确实是命令执行前的世界。
- `a04_streak=17` 的依据：
  - [已验证] M1 `world-5.json` 的 `last_report` 为 job 2，ticks 17，coins_uC 20,400,000，repairs 0。world-4 的 t=115，world-5 的 t=132。只启用了 F01，priority=sale，配置为 G1 风电（24 E/s，constant）、N1–N4 网络和 U1（resident 60）。
  - [已验证] `P/src/formal/model/progress.gd:472-491` 中 `_count_streaks` 的规则是：p>0、sold/research>0 且 waste==0 时 +1，否则清零。
  - [推断] 要连续 17 次 +1，每个 tick 的 waste 都必须为 0；第 203 行注释"G1 surplus is wasted"与此看起来矛盾（见 P3-2）。
  - [已验证] r3 stdout 显示在线运行的实际值就是 17。r4 v03load 100/0 也证明 Session 路径实测为 17。
  - **本审查没有逐 tick 复算 waste**，这部分依赖在线实测加代码规则推断。
- [已验证] r4 结果：

  | job | 结果 |
  |---|---|
  | v03load | 100/0 |
  | v03demo | 45/0 |
  | v03reject | 172/0 |
  | v03reopen | 19/0 |
  | s1v09afford | 43/0 |
  | v09mafford | 12/0 |
  | v09pump | 10/0 |
  | 3 个 parse | PASS (compile only) |

  v03load 的 stderr 为空，watchdog 为 false。
- [已验证] r4 driver 和 r3 driver 只有 3 处差异：watchdog、base_diff 断言、diff_vs_source 断言，与报告 §11.2 一致。断言是按实际状态调整的，**没有放宽允许的文件集合**。overlay 里只有 `ft05_v03_runner.gd` 的 SHA 变了（`791102e5…` → `e10e2bb9…`），当前文件 SHA 与 overlay 一致。

### 3.4 第 4/5 项：gate 与 carried 结果 [已验证]

用 python 独立重算 `r4/carried-results.json` 和 `r4/combined-final-summary.json`：

- carried 共 46 项：
  - `r3_result_sha256` 全部与 r3 run 目录里的文件一致（0 mismatch）；
  - `runner_sha256` 全部与当前 runner 文件一致；
  - `r3_status` 全部与 r3 文件一致。
- r3 和 r4 的 expected 集合相同，都是 56 项。carried 46 项加 fresh 10 项，overlap、missing、unexpected 都为空。**v03load 没有被 carried**，它是 r4 重新跑的。
- `combined_status` 与重算结果完全相同。
- carried 涉及的 runner 有：ft04_model、ft04_session、ft05_runner、ft05_s1_session、ft05_s1_ui、ft05_s2（13 项）、ft05_s1_job（11 项）、ft05_v09（12 项）。
- 依赖链：s1_session→ft05_runner；s1_ui→s1_session；s2→s1_job；s1_job→ft05_runner + ft05_v09；ft05_runner / ft05_v09→ft05_ref_noprune_step。**没有任何 `.gd` 引用 `ft05_v03_runner.gd`**，所以 `depends_on_ft05_v03_runner:false` 成立。这意味着 r4 只改 v03 runner 后，carry 其余 46 项是合理的。
- r3 `final-integrity-complete.json`：50 个 results，`pass:false`，唯一失败是 v03load（`FAIL; STOP`），另缺 6 项。
- r2 final：44 个 results，缺 13 项，并带有 `protection-result.json: FAIL; preparation aborted`。

### 3.5 对 r4 部分 final 的裁定

- [已验证] r4 driver 里 `NOT_RUN = {}`（`drivers/ft0405_run.py:73`），而第 408–412 行的 final 要求 JOBS+PARSES 共 56 项全部出现在本 run 目录。r4 只跑了 10 项，所以 `pass:false` 是**按设计的诚实输出**，不是隐瞒失败，也不是产品失败。
- [已验证] lane 级 gate 应以 `combined-final-summary.json` 为准，它已通过 §3.4 的独立重算。
- 裁定：**接受 combined 作为 lane gate**。可复现性的缺口按 P2-2 处理，不升级为 P1，因为结果已被独立复算，且 carried 的前提（依赖隔离、SHA 一致）都成立。

### 3.6 第 6 项：保护 [已验证]

- r4 `protection-result.json`：`pass:true`，1631 个受保护文件 0 改动；`old-evidence-mtime-check.json` count 为 0。`pass` 是在 `prepare_r4.py` 的 protect 分支里算出来的，不是手写的。
- `protected-reference.json` 的 `preexisting_differences` 为空。1631 个文件中 49 个在 `src/`，0 个在 `tests/`，**测试文件不在保护集内**（这符合预期，因为本 lane 本来就要改测试）。
- r3 的 `protection-result.json` 没有 `pass` 键，r4 已补上。
- 补充校验：本审查对 r2/r3/r4 已入库证据做了 git blob 重哈希，2789/2999/1918 个文件，0 mismatch，0 missing。见 P3-5。

### 3.7 第 7 项：报告与交接 [已验证]

- 报告 §1–10 保留了 r3 的 blocked 记录。`f62fd71d..677747b7` 对报告的 diff 是 +289/−3，只改了标题和状态行，§11（第 376 行起）是追加内容。r2/r3 证据没有被改动（blob 校验通过）。
- 交接缺 r4 段、§11.8 引用悬空，见 P2-1。
- 计数错误和"22"口径问题，见 P3-3、P3-4。
- 56/56 的范围：只限于 pinned driver 的 JOBS+PARSES（`drivers/ft0405_run.py:35-62`，docstring 写的是"FT-04/05 runners outside the K4a/K4b set"）。报告 §11.5（第 592–595 行）和 §11.7（第 640–643 行）已声明这一范围。**56/56 不等于全量回归。**

### 3.8 第 8 项：未验项 [已验证]

以下项目未做，报告 §9（第 342–361 行）和 §11.7 已声明。**不得被 56/56 或任务关闭掩盖**：

- Windows 平台运行；
- 首次玩家体验；
- 性能；
- 全量旧证据 rehash（本审查只补了已入库部分，见 P3-5）；
- K4a/K4b 集合以外的回归，不在本 lane 范围内。

---

## 4. 是否允许进入统筹终验

**允许**，条件如下：

1. 登记 P2-1 和 P2-2。建议执行者先补一个 docs/tools-only 提交（交接 r4 段、§11.8 落点、combined 生成脚本或可复算说明），再由统筹终验核对；也可以由统筹决定作为终验时的已知遗留。
2. P3 可以在同一个提交里顺手修，也可以登记后延后处理。
3. 统筹终验时应注意：本首验是同家族（Claude）代理完成的，不是 Codex/GPT 盲审。

---

## 5. 审查局限

- 未运行 Godot。所有运行结论都来自已入库的证据文件，以及对其中 JSON、stdout 的读取和重算。
- `a04_streak=17` 的逐 tick waste==0 没有逐帧复算，依赖在线实测加代码规则推断。
- git blob 校验只覆盖已入库证据，未跟踪的旧证据没有覆盖。
- 审查者与执行者同属 Claude 家族，独立性有限（见 §0）。
- 本文件只是 PM 首验，不关闭任务，也不宣布 Ready。
