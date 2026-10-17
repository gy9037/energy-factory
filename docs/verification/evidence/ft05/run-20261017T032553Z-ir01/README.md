# FT05-IR-01：金额 int64 回绕修复与反例证据

- **执行：** Claude（claude-opus-5-5），会话 term_69db86ce-5450-4175-9ae7-400dc9a33cdb，2026-10-17。
- **依据：**
  - 独立复核 `research/2026-10-17-FT05-independent-review.md` §FT05-IR-01，含其完成判据。
  - FT-02 §6：同规则推演，差额精确。
  - FT-02 §9.5：故障屏障，发布或提交前拒绝。
  - FT-02 第 156、190 行：金币是规范的 int64 十进制字符串，加载时不设非负下界。
- **性质：** 执行者自测证据，不是验收结论。不自验收、不合入、不关任务。
- **结论：** 下面的命令全部 PASS，结果为 `ALL PASS`。
  - 复核者原探针逐字节重跑：28 项，2 项按设计失败，见 §3。
  - ft05 全量：2629 项，0 失败，其中 IR01 共 184 项。
  - 5 个回归 runner 全部 0 失败。

## 1. 产品改动（提交 875363c，在 b3d73bf 之上）

| 位置 | 原式 | 现式 |
|---|---|---|
| `operating_step.gd` 救助分支 | `fee − coins`。差额超出 int64 时回绕，复核者在最低值处看到负的 grant 并已提交 | 先判断 `coins < 0 且 fee > INT64_MAX + coins`（只用不溢出的比较）。超出就让 step `ok=false`，error 为 `aid grant <fee> - (<coins>) above int64` |
| `operating_step.gd` repair_probe 投影 | `max(0, coins − fee)`，先减后截零，减法本身可能下溢 | 先比较：`coins > fee` 时取 `coins − fee`，否则取 `"0"` |
| `commands.gd` 中 build(68)、expansion(122)、upgrade(180)、repair(232) 的 `COINS_SHORT` | `cost − have` 再取整，会回绕成负值 | `Dec.short_C(cost, have)`：两边各自向下取整到 C 再相减，余数部分另行进位，不出现 `cost − have` |
| `dec.gd` | — | 新增 `coins_floor_C`，向下取整，对 −2^63 精确；新增 `short_C` |
| `formal_main.gd` | `_signed` 未被使用，其中的 `absi` 也会回绕 | 删除 |

**拒绝路径。** step 返回 `ok=false` 后，Session 调 `_fault`，状态进入 `halted`：
- 不发布本步结果，不写新代，内存中的世界保持原值；
- 重开后读到的仍是原代，下一步会得到同样的拒绝。

这符合复核判据中的“在发布或提交前明确拒绝并保留原世界”。**没有新增任何加载下界**：九个输入在 World 和 Codec 下都合法，见 §2 的“输入合法”一项。

**另一条已有上界（不是新加的）。** 离线追赶的报告 `last_report.coins_uC` 受 `World.MONEY_ABS = 2^62` 约束（`world.gd:27`、`:288`，即 FT-02 的“绝对值有界”）。可表示但大于 2^62 的救助差额：
- 在线路径：正常提交；
- 离线路径：`_batch_run` 中 `_save_checked` 的校验拒绝，状态 `halted`，提示 `内部校验失败：last_report range coins_uC`，不写新代。

这是现有的报告字段上界，本次只把它如实记入用例表，没有放宽也没有收紧。

**测试稳定性修正。** V06 的 retry 例在 retry 之后，会像 open_dir 那样泵帧，直到状态离开 `recovering`。原因是 `_resume` 走 8 ms 的 `_recover` 预算，高负载下一帧做不完。产品语义不变。

## 2. ft05 runner 新增 `money_bounds()`（184 项）

费用为 45 C 的固定合法布局（G1 正常耗尽），九个初始金币：

| 初始金币 µC | 正确差额 µC | 离线预期 | step | 在线 | 离线 |
|---|---|---|---|---|---|
| 0 | 45000000 | ready | ok | seq2，金币 0，救助已用 1 | ready，report 金币 0 |
| −1 | 45000001 | ready | ok | 同上 | ready，report 1 |
| −2^62 = −4611686018427387904 | 4611686018472387904 | ready | ok | 同上 | ready，report 4611686018427387904（恰为 2^62） |
| −4611686018427387905 | 4611686018472387905 | report | ok | 同上 | halted，report 超 2^62，不写新代 |
| −9223372036000000000 | 9223372036045000000 | report | ok | 同上 | 同上 |
| −9223372036809775807 | 9223372036854775807（= INT64_MAX） | report | ok | 同上 | 同上 |
| −9223372036809775808 | 2^63，不可表示 | grant | **ok=false** | **halted，seq1 不变**，重开仍是原代 | halted，提示 aid grant，不写新代 |
| −9223372036809775809 | 超出 int64 | grant | ok=false | 同上 | 同上 |
| −2^63 | 超出 int64 | grant | ok=false | 同上 | 同上 |

每个金额都检查以下各项：
- 输入合法：`World.validate` 为空，`Codec` 判为 valid。
- 投影与金币 0 时相同，且为纯函数。
- 升级、建造、扩建、修理的 `COINS_SHORT` 等于按精确整数算出的期望值，并且为正。
- 对话框里的已有金额和费用文本一致。
- 救助成功的情况：grant 精确且为正；付款后余额为 0；输出合法；显示文本正确；在线提交的 grant 等于期望。
- 救助被拒的情况：没有回绕；在线 halted 且没有发布；halt 原因正确；没有可重试的内容；重开后保持原代。
- 离线：halted 发生在批次提交之前，原因按上表；重开后得到同样的拒绝，不产生新代。

另有 `coins_floor_C` 的 8 个边界（含 ±int64 端点）和 `short_C` 的 7 个边界（含 `short_C(INT64_MAX, −2^63) = 18446744073710`）。

## 3. 复核者探针：修复前后对照

- 探针为 `drivers/reviewer-probe.gd`，sha `69ccee75…`。它与复核证据 `FT05-independent-review-evidence/` 中的 `probe.gd` 逐字节相同，运行时复制进快照的 `tests/review/ir01_probe.gd`。
- 修复前的结果，即复核者的 probe2，在 `reviewer-probe2-prefix-result.json`：28 项 / 4 失败。
- 修复后的结果在 `probe/result.json`：28 项 / 2 失败。

| 初始金币 µC | 修复前 last_step grant | 修复前提交 | 修复后 |
|---|---|---|---|
| 0 | 45000000 | seq2，金币 0 | 相同 |
| −1 | 45000001 | seq2，金币 0 | 相同 |
| −9223372036809775808 | **−9223372036854775808**（回绕），显示 `−9223372036854.775808` | ready，提交 seq2，金币 0，救助已用 1 | step 拒绝：`aid grant … above int64`。halted，seq1 保持，金币保持原值，救助未用，没有 grant，显示 0 |
| −2^63 | **−9223372036809775808**（回绕） | 同上 | 同上 |

- 升级 `COINS_SHORT` 由修复前的负数（约 −9.22 万亿 C，复核者 2 项失败）变为正确的正数：9223372037098 和 9223372037143。
- 修复后剩下的 2 项失败是 `step succeeds -9223372036809775808` 和 `step succeeds -9223372036854775808`。
  - 这是复核者探针按修复前行为写的断言，现在 step 按设计拒绝。
  - 复核判据写明“修复验收不要求极端档继续成功运行”。
  - wrapper 只把这两项预声明为预期失败，并预期 exit 1。多一项或少一项都会判 NOT PASS。

## 4. 运行与回归（`drivers/ir01_seq.sh`，一次一个引擎，遇第一个 NOT PASS 即停）

| 标签 | runner | 结果 | 声明的例外 |
|---|---|---|---|
| ft05 | `tests/formal/ft05_runner.gd` | 2629 / 0 | — |
| probe | `tests/review/ir01_probe.gd`（复核者原件） | 28 / 2（exit 1） | 仅上述两项 |
| reg-ft04m | `ft04_model_runner.gd` | 258 / 0 | — |
| reg-ft04s | `ft04_session_runner.gd` | 176 / 0 | — |
| reg-m1 | `m1_runner.gd` | 754 / 0 | — |
| reg-m1fb | `m1_feedback_runner.gd` | 71 / 0 | — |
| reg-ft03m | `ft03_model_runner.gd` | 389 / 0 | stderr 恰有 1 行 `ERROR: Parse JSON failed…got 'not'`，来自 t09 的“not json”故意坏档，M1 证据中也有同一行 |

**快照。** 用 `git archive HEAD`（875363c）生成，选取 `project.godot`、`formal_main.tscn`、`src/formal`、`content`、`assets/formal`、`tests/formal`。
- 无 overlay，断言与 HEAD 逐字节相同（`fixed-input.json`）；
- 探针是唯一的附加文件，sha 已核对。

**隔离。** 每次运行都有以下保护：
- sandbox-exec 拒绝子进程读写 HOME，只放行本 run 目录和固定引擎（`isolation.json`、`home-canary.json`，canary 目录为 `run-20261017T032553Z-ir01-home-canary/`）；
- 两个默认存档根前后逐项相同（`<label>-default-comparison.json`）；
- 每次启动前后都做进程门禁（`<label>-process-gate.json`、`after-<label>-process-gate.json`），结束时零实例；
- 只复用与快照 SVG 的 md5 一致的纹理缓存，不复用脚本缓存（`import-cache-binding.json`）。

**不在本集中的 runner。** `ft03_ui_runner` 在开发运行中有 1 项失败：`catch-up done … notice begins_with 离线补算 200 秒`。
- 这是既有的过期断言：6a6f80c（fix(M1)）改了 `formal_main.gd:124` 的追赶完成提示文案后，没有同步改这条断言。
- 它与金额算术无关，本次不改，留作单独小项待排。

## 5. 限制

- 九个金额都是构造的输入。它们被现行加载合同接受，但没有证明自然经营能到达这些金额，这与复核结论一致。
- 只跑了 headless 和 runner。“显示”只核对了 `Feedback.amount` 的文本，没有截图，没有原生输入（属于 V08）。
- 离线 2^62 报告上界是现有合同，是否需要另作说明（例如提示文案），交统筹或 PM 定。

## 6. 文件

- `drivers/ir01_run.py`（sha `ad407084…`）：wrapper，改编自 V06/V07 的 `v0607_run.py`，含 `prepare` 和 `run <label> <runner>`。
- `drivers/ir01_seq.sh`（`a7839807…`）：顺序执行脚本。
- `drivers/launch_guard.py`（`9c969b4d…`）：启动守卫。
- `drivers/reviewer-probe.gd`：探针。
- 每个标签各有一组 `<label>-{argv,exit,process,process-gate,default-before,default-after,default-comparison,input-integrity,result}.json`，以及 `-stdout.txt`、`-stderr.txt`，和 `<label>/` 下的 `result.json` 与运行目录。
- 快照 `source/` 和 `__pycache__` 不提交，可由 875363c 复现。
- 本目录全部提交文件的 sha256 见 `SHA256SUMS`。
