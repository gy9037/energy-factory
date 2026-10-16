# FT-05 V05：预测等价与排除（缓存开／关＋无缓存无剪枝参考）

- 执行：Claude（claude-opus-5-5），会话 term_69db86ce-5450-4175-9ae7-400dc9a33cdb；2026-10-16。
- 依据：设计 v2 R3 表 F05-V05（`docs/FT05-recovery-design.md` 第 71 行）、R2 缓存与 6/1440 边界规则；统筹回执“按任务板与 V01–V09 映射继续推进”。
- **性质：执行者自测证据，不是验收结论。** 不自验收、不合入、不关任务。

## 1. 改动范围

- **产品代码：无改动。** `session.gd`（sha `4f66894c…`）与 `operating_step.gd`（sha `816f5430…`）与 HEAD 26e5c6d 相同；wrapper 每次 overlay 都断言快照内两者与 `git show HEAD:` 逐字节相同。
- **测试：**
  - `tests/formal/ft05_runner.gd`：+463/−2，最终 sha `ef40e34e…`，全文 `drivers/ft05_runner-under-test-v3.gd`，diff `drivers/v05-runner-v3.diff`。新增 `forecast_equivalence()`，在 `run()` 中排在 `cache_lifecycle()` 之后。
  - 新文件 `tests/formal/ft05_ref_noprune_step.gd`：139 行，sha `958d4ded…`，只供测试，游戏不加载。全文 `drivers/ft05_ref_noprune_step-under-test-v3.gd`。

## 2. 三条通道与判据

**三条通道**，输入相同（同一合法世界），命令和时钟也相同：

| 通道 | 对象 | 说明 |
|---|---|---|
| C | `OperatingStep`（产品默认，缓存开） | 被测对象 |
| U | `OperatingStep`，`use_cache=false` | 只去掉缓存 |
| R | `ft05_ref_noprune_step.gd` | 无缓存、无剪枝参考 |

参考通道 R 的特点：
- 与产品共用核心 `Tick.step` 和 `OperatingStep.automatic`。
- 不用预测缓存。
- 不用能源来源谓词。
- 不用“所有候选都付得起就直接 `can_afford`”的提前返回。
- 每个候选都按 费用→场→id 的顺序探测；第一个合格者即选中者。
- 未来推演总是走到首次正收入，或走满窗口（`eco.cycle_s` = 1440）。
- 额外暴露每次探测的逐 tick 售电、第 6 tick 热量，以及首次未来售电所在的 1 起 tick 序号（`last_first_sale`）。

**每一步（`tri()`）的判据：**
1. 三条通道 `step` 都成功。
2. C 与 U：完整报告与世界 payload sha 都相同。
3. C 与 R：完整报告（只去掉 `recovery_reason`）与世界 sha 都相同。
4. `recovery_reason` 三条通道相同，唯一例外见下面“允许的差异”。
5. C 只在入口键事先已在缓存中时才命中。

**允许的差异：**
- 场景：所有候选的费用都付得起，C/U 不探测，直接返回 `can_afford`（candidate_ticks=0）；R 全部探测后，无一合格，返回 `repair_cannot_restore_safe_sale`。
- 两者都不救助，世界相同。证明：钱 ≥ 最高费用 ≥ 任一合格者的费用，所以有合格者时也只会是 `can_afford`。
- `recovery_reason` 只放在 `last_step` 里，不存档；`src/` 内除 `operating_step.gd` 外没有任何读取者。该差异列入第 8 节待裁定。

**Session 级（`v05_sessions()`）：**
- 三个真实 Session，从同一夹具、同一间隔和时钟出发。C 用 Session 自建的 OperatingStep；U、R 由 `LaneSession` 在 `_resume` 前放入，因为 `start()` 会同步跑第一批恢复。
- 比较时点：恢复完成后、每个在线 tick 后。
- 比较项：state、世界 sha、`last_saved_seq`、`seq_hw`、`recovery_reason`。
- 最后三条通道各自重开，比较回读 sha。

**无副作用：**
- `v5_pure()` 对冻结的候选世界在三条通道上调用 `assess`（含探测与推演），前后 sha 相同。
- Session 级三条通道的 `seq_hw` 每步都相同：R 多跑了几万 tick 推演，也没有多出任何提交。

## 3. 因果矩阵（`v05_matrix()`）

**基准夹具：**
- 夜间太阳世界：预 tick t=1079，判定在 00:00。
- 正常耗尽的 G1 #1 是唯一候选；钱 10 C，低于修理费 45 C。
- 另有一台 G2，06:00（t=1440）首次售电，即推演第 361 tick。
- 另放一台空 S1，和一台关机、带余数（carry_heat=12345、carry_life=67890）的 G6，让键里每个因果列都在夹具中出现。

**基准结果：**
- 冷启动：三条通道都返回 `waiting_for_existing_capacity`，forecast_ticks [361,361,361]，R 首售 361。
- 再跑一次（热）：C 入口命中 1 次，0 tick 推演；U/R 仍为 361。

**每个变异的做法：**
- 新建一条 C，先用基准步预热，并断言基准的入口键已缓存。
- 然后改一列，跑三通道。
- 因果列必须换键且不命中。
- 被忽略列必须同键、命中 1 次、推演 0 tick、决策不变。

| 变异（因果列） | 三通道决策 | forecast C/U/R | R 首售 |
|---|---|---|---|
| t 1078（早 1 tick） | waiting | 362/362/362 | 362 |
| t 720（傍晚） | waiting | 720/720/720 | 720 |
| t 1500（白天） | selling | 0/0/0 | — |
| 钱 +1 µC | waiting | 361×3 | 361 |
| RP +1 µRP | waiting | 361×3 | 361 |
| 科技 +T1-01 | waiting | 361×3 | 361 |
| F01 priority=research | waiting | 361×3 | 361 |
| F01 暂停 | no_normal_sale_candidate | 0/0/0 | — |
| G2 关机 | normal_expiry_no_funds，救助 #1 | 0/0/1440 | 0 |
| G2 level 1 | waiting | 361×3 | 361 |
| S1 stock 1 mE | selling | 0/0/0 | — |
| G2 热 +5000 mH | waiting | 361×3 | 361 |
| G2 life −1000 ms | waiting | 361×3 | 361 |
| G2 status heat_broken | normal_expiry_no_funds，救助 #1 | 0/0/1440 | 0 |
| G1#1 expired_t 1 | waiting | 361×3 | 361 |
| G1#1 热 +5000 mH | waiting | 361×3 | 361 |
| G6 carry_heat +1 | waiting | 361×3 | 361 |
| G6 carry_life +1 | waiting | 361×3 | 361 |
| first_aid_used 1 | waiting | 361×3 | 361 |
| repair end_t +1（维修基准，见下） | waiting | 6/6/6 | 6 |
| repair end_t −1 | waiting | 4/4/4 | 4 |
| repair paid_C +1 | waiting | 5/5/5 | 5 |

- **被忽略列**：seq +1、wall_consumed_ms +5000、round_index +1、next_device_id +7、next_job +1。五列都同键、命中 1 次、C 推演 0 tick，U/R 都是 361，决策不变。
- **维修基准**：预 tick t=200，G1 #1 在 t=200 付费开修（end 205，钱 0）；另一台正常耗尽的 G1 是候选，正在进行的维修算作现有产能。
- 22 个因果变异全部换键、未命中；“G2 关机 / heat_broken”两例中，C/U 由来源谓词剪掉推演（0 tick），R 走满 1440 tick，决策和世界都相同。

## 4. 场景（`v05_scenarios()`）

**太阳提前坏：**
- 夹具：G2 热 150000、life 1000。
- 三通道都救助 #1（`normal_expiry_no_funds`）；C/U 剪枝，R 走满 1440。

**库存暂售：**
- 夹具：S1 库存为 2.5 倍放电率，连跑 5 步。
- 前 3 步 selling；第 4 步收入为 0，三通道都救助 #1；第 5 步（已在维修）为 `no_normal_sale_candidate`。

**全科研：**
- 夹具：全部科技，priority=research，S1 满库存；加 R1 直到耗电 ≥ 放电率（且 < G1 出力）。
- 库存存在，来源谓词不能剪枝；但库存全被科研吃掉，永远不售电。
- 三通道都走满 1440 tick，然后救助 #1。

**混合坏机：**
- 夹具：#1 heat_broken，#9 正常耗尽。
- 只探测 #9，救助 #9。

**多场不同费：**
- 夹具：F01、F02 各一条完整链。F02 的 G1 是 L0，费用较低，但 150000 mH、无冷却，第 6 tick 过热；F01 的 G1 是 L1，费用较高。断言 F02 费用低于 F01。
- 钱 0：探测顺序 [F02, F01]，合格 [false, true]，救助 F01 的设备；candidate_ticks [12,12,12]。
- F01 也过热：无人合格，三通道都 `repair_cannot_restore_safe_sale`。
- 钱 = F01 的费用：
  - 无人合格：即第 2 节的“允许的差异”，candidate_ticks [0,0,12]，无救助。
  - F01 合格：三通道都 `can_afford`。

**同 tick 自动修：**
- 夹具：T2-01，钱 45 C。
- 本 tick 自动开修 #1（auto_repairs [1]）；另一台正常耗尽的 G1 等待它，三通道都 waiting，R 首售 6。

**G6 余数：**
- 连跑 3 步，都在售电；余数逐步变化（`records.V05_g6_carries`），三条通道每步世界都相同。

## 5. 边界（`v05_boundaries()`）

**第 6 tick 热量：**
- 先用 R 标定：靠近 C1 的 G1 在 6 个探测 tick 内热量净变 −20000 mH。
- 预 tick 热 120000：第 6 tick 恰为 100000，合格，救助。
- 预 tick 热 120001：第 6 tick 为 100001，拒绝，返回 `repair_cannot_restore_safe_sale`。
- 两例探测的逐 tick 售电都是 [0,0,0,0,0,1200000]：维修在 s+5 结束，只有第 6 tick 售电。

**第 6 与第 7 tick（日出）：**
- 夹具：只有一台正常耗尽的 G2。另断言 t=1439 无日照、t=1440 有日照。
- 预 tick 1434：日出落在第 6 tick，售电 [0,0,0,0,0,1680000]，合格，救助。
- 预 tick 1433：日出落在第 7 tick，6 tick 内无售电，不补算，返回 `repair_cannot_restore_safe_sale`。同一世界交给 `probe_ticks=7` 的 R，就会合格并救助，说明正是边界在起作用。

**1440 与 1441（推演窗口）：**
- 夹具：一台 G1 的正常维修 end_t 设为 1440 或 1441，在 s=1 判定。
- end_t=1440：首售落在窗口第 1440 tick，计入，三通道都 waiting，forecast [1440,1440,1440]。
- end_t=1441：首售在第 1441 tick，不计入，三通道都救助 #1。同一世界交给 `window=1441` 的 R，会在 1441 看到售电并等待，说明正是边界在起作用。
- 限制：这是计数夹具。它能通过 validate，但命令造不出来（正常维修 5 s）。

**窗口中途的缓存条目：**
- 先让 C 缓存“推演 100 tick 处”的状态，并断言该键确实在缓存中。
- 再从起点查询：入口键不在缓存中，0 命中，三通道都推演 361 tick。
- 说明中途条目不被使用，窗口不会被延长。

**无副作用：**
- `v5_pure` 对热边界两例、窗口两例和夜间基准，三条通道 `assess` 前后候选世界 sha 都不变。

## 6. Session 级（`v05_sessions()`）

表中数据是恢复完成后、在线 tick 之前的记录；之后每个在线 tick，三通道都比较一次。

| 例 | 间隔 ms | 恢复后状态 | forecast C/U/R | candidate | C 命中 | 在线 tick |
|---|---|---|---|---|---|---|
| night-dawn | 400000 | ready，t=1479，400 tick 后跨过日出 | 361 / 65341 / 65341 | 2166×3 | 360 | 3 |
| solar-dies | 61000 | ready，first_aid_used=1 | 0 / 0 / 1440 | 6×3 | 0 | 3 |
| solar-dies-bankrupt | 61000 | bankrupt，事件 tick 停，dropped_ticks=60 | 0 / 0 / 1440 | 6×3 | 0 | 2 |
| stock-only | 61000 | ready，first_aid_used=1 | 0 / 0 / 1440 | 6×3 | 0 | 3 |
| window-1440 | 61000 | ready，等待 | 1440 / 86010 / 86010 | 366×3 | 60 | 3 |
| fields | 61000 | ready，first_aid_used=1 | 0 / 0 / 1440 | 42×3 | 0 | 3 |
| same-tick-auto | 61000 | ready | 6 / 21 / 21 | 36×3 | 5 | 3 |

- 每个时点三通道的 state、世界 sha、seq 和决策都相同；三通道各自重开后，回读 sha 也相同。
- 回读 sha 不等于关闭前的世界 sha（solar-dies-bankrupt 除外）。原因是 `shutdown()` 在 `state == "ready"` 且 `t != ckpt_t` 时会再提交一次检查点（`session.gd:531`），seq 因此加 1。这是既有语义；破产例不提交，所以两者相等。

## 7. 输入、隔离与运行

- **源快照：** `git archive 26e5c6d -- project.godot formal_main.tscn src/formal content assets/formal tests/formal` → `source/`，加上两份测试 overlay，共 466 个文件，sha256 见 `fixed-input.json`。`source/` 不提交。
- **overlay 历史**（`fixed-input.json` 的 `overlay_history`）：

  | 版本 | runner sha | 参考 sha |
  |---|---|---|
  | v1 | `38407a91` | `958d4ded` |
  | v2 | `87108379` | `958d4ded` |
  | v3 | `ef40e34e` | `958d4ded` |

  每版的 runner 全文和 diff 都在 `drivers/`。
- **引擎与启动：**
  - Godot 4.7.2.stable.official.ed1daf0bf，真实路径，sha `c7cccbf8…`。
  - 经 3dc7983 的 FT-02 launch guard 启动（`drivers/launch_guard.py`，sha `9c969b4d…`）。
  - 包装脚本 `drivers/v05_run.py`，由 R-L1 的 `rl1_run.py` 改编：overlay 换成 runner 加参考；断言 session/operating_step 与 HEAD 相同；parse 可带版本后缀。
  - 第一次 parse 用的是加后缀之前的 wrapper（sha `b3d04d3c`），之后各次为 `5548597b`；每次的 sha 都记录在 `*-argv.json`。
- **沙盒与 HOME：**
  - sandbox-exec，配置 `home-and-default-protection.sb`，子进程不能读写真实 HOME（例外只有本目录和只读的引擎），两个默认档根禁止写入。
  - HOME canary 读、写都被拒绝，标记文件未变。
- **每次启动：**
  - 前后都过进程门，25 个门全部 clear；未等待，未终止任何进程。
  - 串行单引擎。
  - 默认档根只比对元数据，前后相同。
  - 快照完整性不变。
  - stderr 除 parse-ft05 v1 外全部为空。

| label | 结果 | 检查 | 墙钟 s | 说明 |
|---|---|---|---|---|
| parse-ft05（overlay v1） | **FAIL；STOP** | — | 0.5 | 偏差 1 |
| parse-ft05-v2（v2） | PASS | — | 1.5 | |
| ft05-v05（v2） | **FAIL；STOP** | 1874，6 失败 | 69.1 | 偏差 2 |
| parse-ft05-v3（v3） | PASS | — | 3.0 | |
| ft05-v05-v2（v3） | PASS | 1874，0 失败 | 79.3 | R-L1 后的 1120 项加 V05 新增 754 项 |
| ft05-v05-v2-repeat（v3） | PASS | 1874，0 失败 | 91.9 | 新进程；`compare-ft05-v2-vs-repeat.json` 去掉计时字段后完全相同 |
| parse-ft04m / ft04s / m1 | PASS | — | 0.6–1.4 | |
| reg-ft04m | PASS | 258，0 失败 | 23.5 | |
| reg-ft04s | PASS | 176，0 失败 | 11.8 | |
| reg-m1 | PASS | 754，0 失败 | 3.9 | |

- V05 新增 754 项，按结果顺序分段：窗口常量 1、矩阵 345、场景 189、边界 73、Session 146。
  - 其中名称含 `V05` 的 712 项；另 42 项是 Session 夹具的 `legal fixture v05-*` 和 `commit fixture v05-*`（7 例 × 3 通道 × 2）。
  - 第一个 V05 检查之前的 1100 项和之后的 20 项（ui），名称与 R-L1 那次运行相同。
- V05 各段耗时（ft05-v05-v2 / repeat，秒）：矩阵 10.6/12.3、场景 1.7/2.8、边界 4.2/7.7、Session 56.6/64.7。只作记录，不作性能结论。

**偏差：**
1. **parse-ft05 v1：** `var at := h == h_eq` 中 `h` 来自未定型数组，无法推断类型，解析失败（`parse-ft05-stderr.txt`）。STOP，现场保留。只改为 `var at: bool = …`，reoverlay v2，parse-ft05-v2 通过后才开跑。
2. **ft05-v05：** 6 项失败，全是 `V05 session * readback identical`，是测试写错了：把回读 sha 当成关闭前的 sha 来比，而关闭会再提交一次检查点（第 6 节）。
   - 失败明细在 `ft05-v05/result.json`：6 例中三通道的回读 sha 两两相同，只是不等于关闭前的 sha。其余 1868 项通过。
   - 只改了这一判据：回读改为三通道之间相互比较，并另记 `readback_sha`。reoverlay v3 后重跑。
   - 没有放宽其它检查，没有改夹具、阈值或数据。

## 8. 未做、限制与待裁定

**待裁定：**
- 多场全付得起时的 `can_afford` 提前返回：决策和世界都等价，`recovery_reason` 与参考不同（第 2 节）。请统筹裁定是按现状接受（理由只作诊断，不存档、无界面读取），还是改为先探测再判钱。后者会增加探测成本，并需要另起产品改动和复验。
- 1440/1441 只能用计数夹具（第 5 节）。太阳夜间最长只有 360 tick，命令造不出“正好第 1440 tick 首售”的自然世界。请裁定计数夹具是否足够。

**未做：**
- 未做变异对照：没有故意拿掉缓存键中的某一列，再确认矩阵会失败。
- 只跑了 headless 模型层、Session 层；没有导出包，没有原生输入。
- R 与产品共用 `Tick.step` 和 `automatic`。所以这是“缓存与剪枝等价”的证据，不是核心 Tick 正确性的独立证据；后者见 FT04 的 runner。
