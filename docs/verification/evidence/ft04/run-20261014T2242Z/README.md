# FT-04 全面复核两项残留定点修复：运行证据 run-20261014T2242Z

本文件是实现者的运行记录，不是验收结论。时间为本机 +0800，2026-10-15（目录名用 UTC 起始时间）。

- 复核报告：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-15-FT04-full-review.md`（结论“保留”）
  - F04-FULL-01（中/P2）：最终离线批保存失败后，重试成功却不发离线结果通知。
  - F04-FULL-02（低/P3）：普通在线 tick 可以发布越过 2^53−1 的时间锚。
- WT = `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1`，分支 feature/formal-f1-foundation。
- 引擎：WT/.tools/godot-macos，`4.7.2.stable.official.ed1daf0bf`（identity/godot-version.txt，sha256 见 identity/godot-sha256.txt）。headless，`HOME=/tmp/godot-home`。主机 macOS 15.7.4 arm64，Python 3.13.15。
- 本次未改 M1-01（最小正常维修入口）和 M1-02（热风险提示）。

## 提交

| 提交 | 时间 | 内容 |
|---|---|---|
| `bd9cd6c0d03a51a2dc0480d997a8dd6d0c2df065` | 06:36:38 | 只改 tests/formal/ft04_session_runner.gd：S-08 事件保存点（到期 / 维修完成的 tick 在第 15 tick 前提交；故障保留前一 tick；重试；崩溃）。产品不变（e9aaa27 上 140/0）。 |
| `0726aa2657ceaa9199419f43b6da9977fb59fe9e` | 06:40:15 | 修复：src/formal/session/session.gd（+10 −2）；runner 新增 S-09（20 项）、S-10（16 项），140 → 176 项。 |

e9aaa27 → 0726aa2 的完整差异：identity/diff-e9aaa27-0726aa2.txt（只动 session.gd 和 ft04_session_runner.gd 两个文件）。

## 修复说明

### F04-FULL-01：通知在提交成功之后统一发出

- **原来**：只有 `_batch_run` 在最后一批 `_save_checked(b)` 成功后才执行 `if last: report_new = true`。
  - 这一批提交失败时，会话进入 HALTED，并冻结 `pending`。
  - 之后 `retry()` 调 `_save(pending)` 成功，再直接 `_resume()`，但不经过 `_batch_run` 的这一行。
  - 结果是报告已经写进存档和内存，`report_new` 却仍为 false，formal_main 的 `_process` 不显示离线结果。
- **现在**：删掉 `_batch_run` 里的那两行，改在 `_save(w)` 提交成功、`_published(c)` 之前判断：
  `if world.get("catchup") != null and w["catchup"] == null: report_new = true`。
  - 判断的意思是：内存里正在跑的作业被这次已提交的 w 关闭了。这正是“最后一批及其新 last_report”（FT-02 §10.7）。
  - 首次提交和 `retry()` 冻结载荷都走 `_save`，所以两者用同一条件、在同一时点发通知。每次关闭作业只发一次，因为提交后内存的 catchup 已是 null。
  - 提交失败时直接 return，不发通知，所以不会提前显示未提交的报告。
  - 第 1 批（作业仍开着）的提交，以及在线保存点（内存本来就没有作业）都不满足条件。

### F04-FULL-02：在线候选锚越界时，发布和保存之前就拦下

- **原来**：`_online_tick` 在候选上 `wall_consumed_ms += 1000` 后，非保存点直接 `world = c`。
  - 锚越过 Dec.MAX_JSON_INT = 2^53−1 时，内存里就是 World.validate 不接受的世界（"int wall_consumed_ms"）。
- **现在**：加 1000 之后立刻检查 `c["wall_consumed_ms"] > Dec.MAX_JSON_INT`。越界就调 `_fault("内部校验失败：int wall_consumed_ms")` 并 return。
  - 走 FT-02 §9.5 的错误候选屏障：不发布、不保存，`pending` 清空，没有可重试的内容。内存和检查点保持上一 tick。
  - 不夹到上限：等于 2^53−1 仍合法，照常发布或保存。
  - t 的上界已由 Tick.step 自身拦截（b00ea59，错误 "t + 1 above 2^53 - 1"），会话不再重复检查，只在测试里覆盖。

## 反例复跑（复核者探针，旧 e9aaa27 对新 0726aa2）

驱动：复核者原文件 `/private/tmp/ft04-full-independent-a3pwo0sd/session_probes.gd`（sha256 ead8505d…1b37）。副本见 drivers/session_probes.reviewer-original.gd。

唯一的改动是把数据根目录从写死的 const ROOT 改为 `--scratch=` 参数，写到本次 scratch 目录：
- 改写脚本：drivers/adapt_probe.py
- 改写结果：drivers/session_probes_adapted.gd（fb5cf948…374c）
- 差异：drivers/session_probes.adapt.diff，共 2 处

两个产品都在 git archive 出的快照上运行（不是 WT 本身）。原始输出在 probes/old.json、probes/new.json 和对应的 .log。对照表在 probes/COMPARE.txt：

| 字段 | 旧 e9aaa27 | 新 0726aa2 |
|---|---|---|
| 正常对照 after.report_new | true | true |
| 正常对照 after state / t | ready / 100 | ready / 100 |
| 重试：失败那次 state / published_t / pending_t / report_new | halted / 0 / 100 / false | halted / 0 / 100 / false |
| 重试：retry() ok | true | true |
| 重试：之后 state / t / catchup / last_report.ticks | ready / 100 / null / 100 | 相同 |
| **重试：之后 report_new** | **false** | **true** |
| 重试：之后 World.validate | [] | [] |
| 锚：之前 state / t / anchor / problems | ready / 0 / 9007199254740491 / [] | 相同 |
| **锚：1 秒后 state / t / anchor / ckpt_t** | **ready / 1 / 9007199254741491 / 0** | **halted / 0 / 9007199254740491 / 0** |
| **锚：1 秒后 World.validate** | **["int wall_consumed_ms"]** | **[]** |

旧产品复现了两个反例，新产品两个都不再出现。正常对照两边相同。

## 新增测试（tests/formal/ft04_session_runner.gd，0726aa2）

逐项结果见 tests/ft04_session.json，S-09 和 S-10 全部 ok。

**S-09 离线结果通知（20 项）**，对应 01 的完成判据：

- **正常对照**：
  - 打开时（C0，作业开着）不发通知。
  - 最后一批提交后发一次，报告是作业 1、100 ticks。
  - 再在线 20 秒（含 t 115 保存点）不再发。
- **最后一批 readback 故障 → 固定载荷重试**：
  - 故障时 halted 且不发；内存仍在 C0，不显示未提交的报告。
  - 冻结的最后一批是 t 100、作业已关、报告 100 ticks；halted 期间不发。
  - retry ok，重试载荷与冻结载荷逐字相同，之后 ready、t 100、报告已提交。
  - 通知由重试提交发出一次；之后在线 20 秒不再发；再次 retry 被拒。
  - 经济状态等于 120 次普通 step（没有重复结算）。
- **两批中的第 1 批故障**（墙钟 +3700 s）：
  - halted 时不发；第 1 批重试成功后作业仍开着，也不发。
  - 第 2 批（最后一批）提交后发一次；经济状态等于 3700 次普通 step。

**S-10 时间上界（16 项）**，对应 02 的完成判据：

- **锚恰好到 2^53−1（普通 tick）**：
  - t 1、锚 2^53−1 照常发布，且 validate 为空。
  - 下一 tick 进入 halted，消息为“内部校验失败：int wall_consumed_ms”。
  - 内存仍是 t 1 / 2^53−1；检查点仍是 t 0、一代；没有冻结内容可重试。
  - halted 期间不再出 tick；退出保存不提交任何东西。
- **复核反例（锚 2^53−1−500）**：halted，不发布；内存仍合法，磁盘不变。
- **锚恰好在保存点到 2^53−1**：t 15 以锚 2^53−1 保存；下一 tick halted，内存和检查点不变。
- **t 恰好到 2^53−1**：照常发布且合法；下一 tick 被 Tick.step 拦下（"t + 1 above 2^53 - 1"），内存不变。

S-01 至 S-08 原样保留。

## 回归（在 0726aa2 快照上运行）

| 项 | 结果 | 文件 |
|---|---|---|
| 导入 新 / 旧 | rc 0，0 条 ERROR | tests/import-new.log、tests/import-old.log |
| ft04_session | `checks=176 failures=0` | tests/ft04_session.{json,log} |
| ft04_model | `checks=258 failures=0` | tests/ft04_model.{json,log} |
| ft03_model | `checks=389 failures=0` | tests/ft03_model.{json,log} |
| ft03_ui | `checks=199 failures=0` | tests/ft03_ui.{json,log} |
| 静态门 ft03_gates.py | `files=23 presets=2 failures=0` | tests/gates.log |

Godot 在脚本解析失败时也可能 rc=0，所以一律以汇总行 `checks=… failures=0` 判定。

- 快照不变：跑完 runner 后和跑完变异后，0726aa2 快照与初始 sha256 清单相比都是 0 个文件变化（identity/snapshot-check-after-*.txt）。
- WT 不变：WT 只通过 git archive / rev-parse / status 读取，`git status --short`（去掉 .uid）前后都为空且相同（identity/wt-status-*.txt）。

## 回退检查（旧产品 e9aaa27）

| 组合 | 结果 |
|---|---|
| 旧产品 + 旧 runner | `checks=120 failures=0`（revert/old-product-old-runner.log） |
| 旧产品 + 新 runner | `checks=176 failures=7`（revert/old-product-new-runner.log） |

7 个失败都落在新加的检查上：
- S-09“raised by the retry commit”1 项：得到 false，期望 true。
- S-10 共 6 项：
  - 普通 tick 恰好到上界后继续 ready，锚到 9007199254741991 及以上（3 项）；
  - 复核反例被发布，validate 出 "int wall_consumed_ms"（2 项）；
  - 保存点到上界后继续出 tick（1 项）。

## 变异（在 0726aa2 快照上逐个应用，跑完立即还原）

清单：drivers/mutlist.txt。每个变异的 diff、应用输出、runner 日志和 json 在 mutants/，汇总在 mutants/SUMMARY.txt。**20 个全部被抓到**（rc 1）。

| 变异 | 内容 | 失败数 |
|---|---|---|
| fmut0 | 回退 01（通知放回 `_batch_run`） | 1 |
| fmut1 | 回退 02（删掉锚检查） | 6 |
| fmut2 | 提交前就发通知 | 1 |
| fmut3 | 越界时把锚夹到 2^53−1，不进 halted | 6 |
| fmut4 | `>` 改成 `>=`（恰好等于上界也拦） | 5 |
| fmut5 | 每次没有作业的提交都发通知 | 2 |
| smut0–6、11–13 | 既有会话变异（session.gd） | 8 / 10 / 32 / 1 / 7 / 4 / 17 / 8 / 4 / 4 |
| smut7–10 | 既有 UI 变异（formal_main.gd，ft03_ui） | 2 / 1 / 4 / 1 |

## 默认目录检查

用 drivers/defstat.sh 检查 `~/Library/Application Support/EnergyFactoryP4`，只做 find + stat 元数据，不打开任何文件内容。原始输出在 defstat/def-before.txt、defstat/def-after.txt，路径前缀已替换为 `<P4>`。

| 时点 | 结果 |
|---|---|
| 运行前 | `P4 SAME lines=39 sha=c6719d91240a02b5`，`F1 default dir absent` |
| 运行后 | 同上 |

## 局限

- 全部是 headless 运行，没有真实窗口，也没有真人输入。
- 重试这条路径只在会话层断言 `session.report_new`。formal_main `_process` 读取并清掉 `report_new`、显示“离线补算 … 秒”这一步，只有 ft03_ui 的一项既有检查覆盖正常路径（“catch-up done: ready, t=203, report notice”）。重试路径没有新增 UI 层检查，也没有截图。smut7–10 不涉及通知。
- 复核者探针改了数据根目录（见 drivers/session_probes.adapt.diff）。探针逻辑和反例参数没有改。
- 本次没有导出新包。M1 包等定点复验通过后再做。

## 复现

```
bash drivers/r4run.sh <新的空目录>
```

r4run.sh 依赖以下路径：`/tmp/ft04/r4/`（fmut.py、adapt_probe.py、summ.py、mutlist.txt）、`/tmp/ft04/smut.py`、`/tmp/ft03/defstat.sh`，以及复核者探针原路径。这些文件的副本都在 drivers/。

本次实际命令是 `/tmp/ft04/r4/go.sh`，即 `bash /tmp/ft04/r4/r4run.sh /tmp/ft04/r4/run-20261014T2242Z`；ROOT/ev 原样复制到本目录。步骤和时间戳见 RUN-STEPS.txt，各步返回码和汇总行见 RESULTS.txt。

## 索引

INDEX-SHA256SUMS.txt 覆盖本目录所有文件（含本 README）。

- 运行时由 summ.py 生成 129 项。
- 复制进 WT 后只新增了本 README 和 drivers/reindex.py，然后用 drivers/reindex.py 重新生成。reindex.py 与 summ.py 的索引段逻辑相同，只重写索引文件。
- 其余 129 个文件与运行目录 `/tmp/ft04/r4/run-20261014T2242Z/ev` 逐字节相同（diff -r）。
