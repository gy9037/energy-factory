# FT-05 V06/V07：事务故障／新轮，在线离线／报告对账

- 执行：Claude（claude-opus-5-5），会话 term_69db86ce-5450-4175-9ae7-400dc9a33cdb；2026-10-16。
- 依据：设计 v2 R3 表 F05-V06、F05-V07（`docs/FT05-recovery-design.md` 第 72、73 行）；统筹回执“按任务板与 V01–V09 映射继续推进”。
- **性质：执行者自测证据，不是验收结论。** 不自验收、不合入、不关任务。

## 1. 改动范围

- **产品代码：无改动。** wrapper 每次 overlay 都断言快照内 `session.gd`、`operating_step.gd` 和已提交的参考 `tests/formal/ft05_ref_noprune_step.gd` 与 `git show HEAD:`（cdff2b9）逐字节相同。
- **测试：** 只改 `tests/formal/ft05_runner.gd`，+432/−2，最终 sha `06ddab6d…`。全文见 `drivers/ft05_runner-under-test-v3.gd`，diff 见 `drivers/v0607-runner-v3.diff`。
  - 新增 `FaultSession`：在第 N 次 `_save` 时注入一次存储故障。用于离线任务的 C0、批次提交，这些提交在 `start()` 里同步发生，外部来不及设置。
  - 把 `reopen()` 的打开部分抽成 `open_dir()`，`reopen()` 仍是先 `shutdown()` 再打开，行为不变。新增 `crash_reopen()`：只 `store.close()`、不提交，模拟崩溃。
  - 新增 `transactions_v06()`、`rounds_v06()`、`reconcile_v07()`、`bankrupt_v07()`，在 `run()` 中排在 `sessions()` 之后、`cache_lifecycle()` 之前。

## 2. V06 事务与故障（`transactions_v06()`，344 项）

**四类事件 × 四种故障 × {重试, 崩溃}，共 32 例。**

| 事件 | 夹具 | 事件内容 |
|---|---|---|
| 升级 | T1-01 | 命令 `upgrade [1,0]` |
| 自动开修 | T2-00/01，1000 C，F01 自动维护，G1 #1 损坏 | 在线 1 秒，tick 内自动开修 |
| 救助 | 正常耗尽、无钱、无售电 | 在线 1 秒，首次救助 |
| 二次破产 | 同上，救助已用 | 在线 1 秒，破产 |

故障由 `WorldStore.fault` 注入：`write`（写入失败）、`readback`（读回字节不符）、`rename absent`（目标不存在）、`rename other`（改名报错且目标内容不同）。

**参考通道：** 同夹具、不注入故障；事件只提交一次，然后再在线 2 秒。结果与纯模型（`OperatingStep` 在副本上跑同样秒数，无 Session、无存档）的经济状态相同。

**每例的判据：**
1. 事件被拒；`message` 含对应故障文字。
2. 不抢先发布：世界 hash、`last_step` hash、`last_saved_seq` 都不变；`seq_hw` 只加 1（尝试也计数）。
3. `pending` 里有该事件（等级 / 修理记录 / 救助＋修理 / 破产标记）。
4. 停机期间命令和新轮都返回 HALTED；再过 2 秒，世界不动。
5. **重试：** 一次成功；经济状态、t、锚点与参考通道相同；事件只发生一次（升级只扣一次费，救助不刷新）；再次重试返回 NOTHING_TO_RETRY；关闭重开后回读相同。
6. **崩溃（不提交直接关库）：**
   - 自动开修、救助、二次破产：从检查点按墙钟重算，结果与参考通道相同，事件只一次。离线报告：破产例 bankrupt=1、dropped_ticks=2；其余为 0/0。
   - 升级：命令未提交即丢失，没有扣钱；按 2 秒重算，与“未升级的纯模型 2 秒”相同，等级 0。再次确认升级，只扣一次费。
   - `rename other` 的崩溃例：打开时 `world-2.json` 信封无效，从 world-1 恢复并隔离该文件（`open_notes` 3 条）。
7. 另有 4 例 `rename done`（改名报错但目标已是候选）：按已提交处理，发布、无 pending，回读相同。

## 3. V06 新轮（`rounds_v06()`，26 项）

- **起点：** ONLINE（在线 3 秒、未存档）与 BANKRUPT（10 C＋G1 损坏，第 1 tick 破产）。夹具带 FT05 状态：N1 已升级、F01 自动维护、F02 已启用、救助已用。
- **故障：** 新轮提交用 `rename absent` 拒绝。判据：内存保留原轮（hash、round_index=1、seq 不变），`pending_new_round`=true，状态 halted。
- 随后墙钟前进 5 秒，再分两路：
  - **重试：** 发布第 2 轮，锚点等于重试时的墙钟；初始资金、无设备、救助 0、破产 0；t 保留（ONLINE 3、BANKRUPT 1）；科技保留；场重置为“只 F01 启用、无自动维护、未暂停”。重开回读相同。
  - **崩溃：** 重开得到原轮，从检查点重算，等于纯模型 8 秒（BANKRUPT 在第 1 tick 停）；之后再发起新轮成功，锚点等于当前墙钟。
- 与已有覆盖的关系：R-L1（`cache_lifecycle`，92 项）覆盖新轮／重试清缓存；M1 t_round 覆盖“写入失败后改名缺失、崩溃重放”。本节补的是 ONLINE/BANKRUPT 两个起点和 FT05 状态的组合。

## 4. V07 在线离线对账（`reconcile_v07()` / `bankrupt_v07()`，51 项）

**多场夹具（`v07_world()`，显式构造，不是自然解锁）：**
- F01：基础布局，G1 升到 L1，损坏后已付费人工正常修理；另放一台半满的 S1。
- F02：直接启用，按 content `reference-cases.json` 的 `bootstrap_other_fields` 建造，开自动维护，其 G1 寿命剩 12 秒。
- t0=160，距第一个时段边界 20 秒；钱 1000 C。
- 61 秒纯模型中：经过时段 1、2；两场都售电；修好 2 次，自动开修 1 次；S1 库存 288000→0 mE。四项都有断言，防止夹具退化。
- 未出现：救助、热损、研究点（`rp_uRP` 为 0）、离线封顶截断（`trunc_ms` 为 0）。

**同一输入走四条时间路径，结果都等于纯模型（经济状态、t=t0+61、锚点=a0+61000）：**

| 路径 | 做法 | 报告 |
|---|---|---|
| online | 在线 61 秒 | 无 |
| offline | 离线 61 秒后打开 | ticks 61，修好 2 |
| sleep | 在线 20 秒，然后一帧内墙钟跳 41 秒 | 只含 41 秒 |
| reopen | 在线 30 秒，退出，31 秒后重开 | 只含 31 秒 |

- 报告只覆盖离线部分：ticks、dropped、bankrupt、金币增量与纯模型对应区段相同；每条有报告的路径只有一个通知。
- offline 报告的 credit_ms、trunc_ms、修好次数、救助、热损、研究点增量与纯模型相同。

**报告提交失败（`FaultSession`，`write`）：**
- 拒 C0 或拒唯一批次（61 秒任务），各 × {重试, 崩溃}：
  - 停机时报告、t、通知都不超前，`report_new`=false。
  - 拒 C0 时任务在 pending 里；拒批次时任务已存、报告在 pending 里且内容正确。
  - 两路最终都与干净离线路径相同（状态、经济、t、锚点、报告、1 个通知）。
- 两批任务（3700 秒 > BATCH 3600）：干净运行等于纯模型。拒最后一批时，第一批已存（t0+3600、rep_ticks 3600），没有报告、没有通知；重试和崩溃都与干净运行相同。

**事件 tick 破产（`bankrupt_v07()`）：**
- 夹具：无钱、救助已用、G1 寿命 10 秒，第 11 tick 破产。
- 在线、离线都停在第 11 tick，锚点 a0+11000。离线报告 ticks 11、dropped_ticks 50（=61−11）、bankrupt 1，一个通知。
- 墙钟再过 1 小时，重开并跑 5 帧：仍是破产、t 不变、round_index 1、seq_hw 不变、报告不变、无通知、未开新轮。

## 5. 输入、隔离与运行

- **源快照：** `git archive cdff2b9 -- project.godot formal_main.tscn src/formal content assets/formal tests/formal` → `source/`，加上 runner overlay，共 466 个文件，sha256 见 `fixed-input.json`。`source/` 不提交。
- **overlay 历史：** v1 `410304be`，v2 `cbc4f347`，v3 `06ddab6d`。每版全文和 diff 都在 `drivers/`。
- **引擎与启动：**
  - Godot 4.7.2.stable.official.ed1daf0bf，真实路径，sha `c7cccbf8…`。
  - 经 3dc7983 的 FT-02 launch guard 启动（`drivers/launch_guard.py`，sha `9c969b4d…`）。
  - wrapper `drivers/v0607_run.py`（sha `e6abafc2…`），由 V05 的 `v05_run.py` 改编：只 overlay runner；参考文件也断言等于 HEAD。
- **沙盒与 HOME：** 与 V05 相同的 sandbox-exec 配置；HOME canary 读、写都被拒绝，标记文件未变。
- **每次启动：** 前后都过进程门，25 个门全部 clear，未终止任何进程；串行单引擎；默认档根只比对元数据，前后相同；快照完整性不变；stderr 除 parse-ft05 v1 外全部为空。

| label | 结果 | 检查 | 墙钟 s | 说明 |
|---|---|---|---|---|
| parse-ft05（v1） | **FAIL；STOP** | — | 0.4 | 偏差 1 |
| parse-ft05-v2（v2） | PASS | — | 1.8 | |
| ft05-v0607（v2） | **FAIL；STOP** | 2409，1 失败 | 76.5 | 偏差 2 |
| parse-ft05-v3（v3） | PASS | — | 1.5 | |
| ft05-v0607-v2（v3） | PASS | 2409，0 失败 | 88.8 | V05 运行的 1874 项加本次 535 项 |
| ft05-v0607-v2-repeat（v3） | PASS | 2409，0 失败 | 76.7 | 新进程，见下 |
| parse-ft04m / ft04s / m1 | PASS | — | 0.4–1.7 | |
| reg-ft04m | PASS | 258，0 失败 | 23.8 | |
| reg-ft04s | PASS | 176，0 失败 | 11.7 | |
| reg-m1 | PASS | 754，0 失败 | 3.5 | |

- 新增 535 项：名称含 `V06` 的 370 项，含 `V07` 的 51 项，另 114 项是夹具的 `legal fixture v06-*/v07-*` 和 `commit fixture v06-*/v07-*`。
- 其余 1874 项的名称和顺序与 V05 的 `ft05-v05-v2` 相同。
- **重复运行：** `compare-v2-vs-repeat.json` 中检查名称和结果完全相同；去掉计时字段后有 4 处不同，都是 `rename other` 崩溃例的隔离提示文字。差别只在运行目录名和隔离文件名里的真实毫秒时间戳（`world-2.json.q-<ms>-0`），不是模型结果。

**偏差：**
1. **parse-ft05 v1：** `var label := "…"+lane` 中 `lane` 来自未定型数组，无法推断类型（`parse-ft05-stderr.txt`）。STOP，现场保留。只改为 `var label: String = …`，reoverlay v2。
2. **ft05-v0607：** 1 项失败，`V07 report fault C0 retry == clean offline`，原因是测试写错了：重试 C0 后 Session 处于 `recovering`，要继续跑帧才会完成离线任务（与 `start()` 后一样），测试却在重试后立即比较。
   - 失败明细在 `ft05-v0607/result.json`；其余 2408 项通过。
   - 只在该处重试后加了“`recovering` 时继续 `frame()`”。reoverlay v3 后重跑。没有放宽检查，没有改夹具或数据。

## 6. 未做与限制

- 故障都由测试钩子 `WorldStore.fault` 注入，不是真实磁盘错误。
- `shutdown()` 里的检查点提交不经过 `_save`，本次没有对它注入故障。
- 新轮只用了 `rename absent` 一种故障；其余三种只在四类事件上覆盖。
- “界面不抢先发布”只核对了 Session 发布给界面的 `world`、`last_step`、`last_saved_seq` 和通知；没有渲染或观察 UI 节点。
- 升级崩溃按“未提交的命令丢失、未扣钱、可再次确认”判定。如设计意图不同，请裁定。
- V07 夹具里没有救助、热损、研究点和离线封顶截断；这几项在 V05 场景（救助）和 FT04 runner 中另有覆盖，本次未在多场对账中组合。
- 只跑了 headless 的模型层和 Session 层；没有导出包，没有原生输入。
