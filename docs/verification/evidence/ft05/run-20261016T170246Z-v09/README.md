# FT-05 V09：冷/热最坏耗时与 RECOVERING pump（只测量，不改结构）

- 执行：Claude（claude-opus-5-5），会话 term_69db86ce-5450-4175-9ae7-400dc9a33cdb，2026-10-16。
- 依据：
  - 设计 v2 R3 表 F05-V09（`docs/FT05-recovery-design.md` 第 75 行）。
  - 同文“R1/V09 冷热缓存最坏耗时验证计划”第 1–6 条（第 79–90 行）。
  - 统筹回执“按任务板与 V01–V09 映射继续推进（……未测项如实标注，保留 4ms 候选与长阻塞风险的记录）”。
- **性质：这是执行者自测证据，不是验收结论，也不是 PM 计时。** 不自验收、不合入、不关任务。
- **结论：**
  - 计划第 1–5 条的测量已在固定输入上做完，未测项见 §10。
  - 共 54 个进程（3 个 parse，51 个测量）。除测试侧 STOP 1 次（m-dense-1，§8）外全部通过。每个样本的世界和报告都等于同输入的无缓存/无剪枝参考。
  - 4 / 15 / 33 ms 仍是**未锁候选**。按计划第 6 条只记录，不判失败，也不称达标：
    - **4 ms：没有任何路径达到。** 连 dense 的 `selling` 早返回，单次 step 也要 p50 7.5 ms。
    - 恢复路径单次 step 为 4.0 s（bmid）到 53.6 s（replica）。
    - RECOVERING 中每帧只能跑 1 tick，每帧 15.4–28.1 s；`Session.start` 21.2–48.3 s。
    - dense 追赶的保存帧 177–430 ms；非保存帧最长 157 ms。
  - **长阻塞风险已确认，未解决。** 按第 6 条，结构方案只提交评审（§9）。没有改产品结构，也没有改窗口、规模或费用。

## 1. 改动范围

- **产品代码：无改动。** wrapper 每次 overlay 都断言快照内以下 6 个文件与 `git show HEAD:`（66a990e）逐字节相同：
  - `session.gd`、`operating_step.gd`、`codec.gd`、`world_store.gd`、`formal_main.gd`；
  - `tests/formal/ft05_ref_noprune_step.gd`（V05 的无缓存/无剪枝参考）。
- **测试：** 新增 `tests/formal/ft05_v09_runner.gd`，684 行，最终 sha `38f4d31b…`。每个进程只跑一种模式。
  - `--mode=matrix --fixture=F [--cold=K] [--hot=M] [--miss=J]`
    - **冷：** 每个样本都用新的 `OperatingStep`（预测缓存为空），对固定输入的新深拷贝做一次 step。step 包含 core Tick、automatic、assess 和 aid，与 Session 每 tick 的调用相同。
    - **热：** 先在一个新引擎上做一次 warm-up（记为 `warm`），再在该引擎上跑 M 份同输入的新拷贝。warm-up 存下了肯定后缀时，热样本就是精确入口命中；否则只是普通重复。
    - **miss：** 在 warm 过的引擎上改一个因果键字段（rp / coins / 研究场热），使入口键不命中。每个改动样本都有自己的参考 step。
  - `--mode=pump --fixture=F --gap=S [--frames=K] [--ui]`
    - 夹具提交到新的 verification 目录，时钟固定在锚点 + S 秒。
    - 先 `Session.start`（C0 + 首片），再逐次调用 `Session.frame()`；带 `--ui` 时改由引擎主循环驱动 `FormalMain`。直到 ONLINE、跑满 K 帧或到上限为止。
  - **计时只包在外层，不改行为：**
    - `V09Step` 继承产品的 `OperatingStep`，只给 `repair_probe` / `future_sale` 加计时，实际工作由 `super` 完成。
    - `FormalMain` 只包 `_process`。
    - 墙钟数都放在 `timing` 键或 pump 行的 `*_us` 数组下，与判定字段分开。
  - 全文见 `drivers/ft05_v09_runner-under-test-v{1,2,3}.gd`；diff 见 `drivers/v09-runner-v1-to-v2.diff`、`drivers/v09-runner-v2-to-v3.diff`。
- **驱动：**
  - `drivers/v09_run.py`（sha `55494220…`）：prepare / reoverlay / parse / run，watchdog 600 s。
  - `drivers/v09_tables.py`（sha `a4f938a3…`）：生成 `tables.json` / `tables.md`。
  - 批次脚本：`drivers/v09_seq.sh`、`v09_seq2.sh`、`v09_seq3.sh`，日志为 `seq-1/2/3.log`。

## 2. 固定负载（计划第 1 条）

**生成方式：**
- runner 的 `build()` 按 `run-20261016T060545Z-profile` 的顺序和数值重建夹具，并断言 world hash 等于 profile 的记录。
- afford 和 dusk 不是 profile 夹具，都由 d 派生，各有一项身份检查：
  - afford：d 加 1000 C；
  - dusk：d 把 t 改为 720。
- 全科技，6 场全扩建（锁定 mask，付费地）。每场先放固定设备，再用 first-fit 扫描填满剩余格子：
  - 常规类：直接用 U1 填满。
  - 恢复类：先用 G1 填（normal_expired），再用 U1 填满。售电场的 G1 热为 0，其余场为 100000。
- 全部通过 `World.validate`（`validation_errors` 为空）。

| 夹具 | 来源 | t | 钱 | N | F | 过期 | 每场构成 | world hash | 键输入 / 信封 bytes |
|---|---|---|---|---|---|---|---|---|---|
| dense | profile regular | 360 | 1000 C | 1783 | 6 | 0 | N1–N4、U1（L2）；4 G1 + 4 C1 健康；U1 填充 99–664；全部售电优先 | `0b895b59…` | 396,322 / 142,376 |
| solar | profile regular-solar | 1080 | 1000 C | 1813 | 6 | 0 | N1–N4、1 G2；U1 填充 111–676 | `615d5aad…` | 402,921 / 144,706 |
| a | profile a | 1080 | 0 | 784 | 6 | 522 | N1–N4、U1、8 R1；G1 填充 29–204；全部研究优先；F01 有 1 台 G2 | `741939a8…` | 179,334 / 69,299 |
| bmid | profile bmid | 1080 | 0 | 783 | 6 | 524 | 同上，无 G2；F03 售电优先 | `98059445…` | 178,797 / 68,907 |
| blate | profile blate | 1080 | 0 | 783 | 6 | 524 | 同上；F06 售电优先 | `85001a1a…` | 178,107 / 68,217 |
| c | profile c | 1080 | 0 | 784 | 6 | 522 | blate + 研究场 F01 的 1 台健康 G2 | `eec3a2a4…` | 178,310 / 68,275 |
| d | profile d | 1080 | 0 | 784 | 6 | 522 | blate + 售电场 F06 的 1 台健康 G2 | `48a9520b…` | 178,321 / 68,286 |
| replica | profile replica（Codex densefull 原样） | 1080 | 0 | 783 | 6 | 522 | F01 带 G6 + G2 | `77fc9e12…` | 179,103 / 69,211 |
| afford | d + 1000 C | 1080 | 1000 C | 784 | 6 | 522 | 同 d | `e1b762d5…` | 178,330 / 68,295 |
| dusk | d，t = 720 | 720 | 0 | 784 | 6 | 522 | 同 d | `05a9da1f…` | 178,320 / 68,285 |

- 每场设备构成见各 `m-*/result.json` 的 `fixture_info.fields`。
- **策略的限制：**
  - first-fit 扫描是这里指定的合法填充策略。N 是该策略下的结果，不是证明过的最大 N，也不是唯一的最坏构型。
  - 没有系统地变化场数、候选数和冷却接触密度。恢复类只有“6 场、522/524 个过期候选”一档；常规类只有 dense 和 solar 两种。
  - 旧的 174 设备合成数组和小太阳例都没有用。

## 3. 路径组（计划第 2 条）

| 路径 | 夹具 | 产品决策（冷） | q / 首个合格 | candidate / forecast ticks | 说明 |
|---|---|---|---|---|---|
| P0 早返回 | dense | `selling` | 0 / — | 0 / 0 | 本 tick 收入 > 0 |
| P0 早返回 | solar | `no_normal_sale_candidate` | 0 / — | 0 / 0 | 夜间没有候选 |
| P0 早返回 | afford | `can_afford`，不探测 | 0 / — | 0 / 0 | 钱 ≥ 最贵候选的费用。参考探测 522 个后也是 `can_afford`，只是成本不同（裁定 4） |
| P0 剪枝；P5 合格在中位 | bmid | `normal_expiry_no_funds`，急救 162 | 87 / 87 | 522 / 0 | 源谓词剪枝；参考跑满 1440 |
| P1 首次售电靠后 | d | `waiting_for_existing_capacity` | 321 / 321 | 1926 / 360 | 首次售电在预测第 360 tick，缓存 360 项 |
| P1 可达上界 | dusk | `waiting_for_existing_capacity` | 321 / 321 | 1926 / 720 | 首次售电在预测第 720 tick，缓存 720 项 |
| P2 满窗无售电 | c | `normal_expiry_no_funds`，急救 522 | 319 / 319 | 1914 / 1440 | |
| P3 热精确入口命中 | d、dusk 的热样本 | 同冷 | 321 / 321 | 1926 / 0，命中 1 | |
| P4 因果改动未命中 | 各夹具的 miss（replica 除外） | 同参考 | | | 0 命中；有预测的夹具重新预测 |
| P5 合格在末位 | blate | `normal_expiry_no_funds`，急救 521 | 321 / 321 | 1926 / 0 | 源谓词剪枝 |
| P5 全不合格 | a | `repair_cannot_restore_safe_sale` | 522 / 0 | 3132 / 0 | |
| P5 522 候选 + 冷满窗 | replica | `normal_expiry_no_funds`，急救 14（G6） | 522 / 522 | 3132 / 1440 | |

- P5 与热命中的组合是 d / dusk：按费用顺序先探测 320 个不合格候选，第 321 个合格，之后走精确入口。P5 与冷满窗的组合是 c 和 replica。
- **P1 的可达上界：**
  - 运营时间 18:00 到次日 6:00 日照为 0，共 720 tick。
  - 靠日照售电的布局，首次正收入最晚在预测第 720 tick（dusk），到不了 1440 窗口末端。
  - 1440/1441 计数边界只在 V05 的计数夹具上测过（裁定 5）。
  - 其他能推迟首次收入的机制（维修到期、散热恢复、储能）没有构造。所以不能断言 720 是所有合法布局的上界。
- **P4 的“清空”**（缓存超过 1440 项时清空）不在本轮，V05 已覆盖清缓存的生命周期。

## 4. 冷/热样本与正确性（计划第 3–5 条）

单位 ms。step 是一次 `OperatingStep.step`，不含调用方的深拷贝。深拷贝单独记为 dup：dense p50 2.8，solar 3.1–3.4，恢复类 1.3–2.1。

| 夹具 | 冷 n（进程） | 冷 p50 / p95 / max | 热 n（进程） | 热 p50 / p95 / max | miss n | 新进程首查 n | 探测 p50（冷） | 预测 p50（冷 / 热） | 其余 p50 | 参考 p50（n） |
|---|---|---|---|---|---|---|---|---|---|---|
| dense | 22（3） | 7.5 / 7.9 / 18.1 | 100（1） | 7.5 / 8.0 / 10.6 | 12 | 3 | — | — | 7.5 | 7.7（3） |
| solar | 22（3） | 5.8 / 16.2 / 27.3 | 100（1） | 5.0 / 6.3 / 9.3 | 12 | 3 | — | — | 5.0–5.8 | 4.8（3） |
| afford | 22（3） | 20.3 / 22.4 / 22.7 | 100（1） | 22.4 / 34.5 / 128.8 | 12 | 3 | — | — | 20.3–22.4 | 27,711（3） |
| bmid | 22（3） | 4,578 / 5,027 / 5,246 | 20（1） | 4,449 / 5,153 / 5,153 | 3 | 3 | 4,554 | 2.0 / 2.0 | 21 | 38,444（3） |
| d | 21（4） | 22,497 / 31,127 / 31,272 | 100（6） | 17,380 / 23,848 / 27,092 | 5 | 7 | 17,062 | 5,285 / 10 | 25 | 31,084（7） |
| dusk | 21（3） | 27,495 / 29,399 / 30,033 | 100（5） | 16,321 / 18,879 / 22,486 | 3 | 8 | 16,709 | 10,545 / 9.5 | 24 | 34,384（8） |
| c | 21（3） | 37,536 / 41,094 / 42,081 | 2（1） | 38,112（2 个） | 1 | 3 | 16,729 | 21,210 / 22,751 | 27 | 39,551（3） |
| blate | 21（3） | 16,578 / 18,523 / 20,327 | 2（1） | 19,084（2 个） | 1 | 3 | 16,553 | 2.1 / 3.1 | 24 | 40,825（3） |
| a | 21（3） | 26,277 / 27,817 / 31,637 | 1（1） | 27,575 | 1 | 3 | 26,253 | — | 24 | 28,513（3） |
| replica | 20（4） | 48,843 / 53,619 / 53,619 | 1（1） | 46,490 | 0 | 4 | 27,189 | 21,451 / 20,532 | 60 | 37,550（4） |

- 完整分布（min/p50/p95/max、超 4/15/33 ms 的计数、warm 行）在 `tables.md`；逐样本原始数据在各 `m-*/result.json` 的 `rows`。
- “新进程首查”就是每个进程的第一个冷样本。它包含进程内首次调用的初始化开销，但 Econ 编译缓存没有单独拆开计时。

**正确性（计划第 5 条）：**
- 冷、warm、热、miss 的每个样本都与同输入的参考 step 比对：世界完全相同；报告除 `recovery_reason` 外完全相同；reason 相同，或是 V05 记录过的 `can_afford` 早返回。本轮 afford 的参考 reason 也是 `can_afford`。
- 同一夹具的冷样本之间、热样本之间，决策和计数器都完全相同。
- dense / solar / afford / c / d 冷样本的 reason / candidate_ticks / forecast_ticks 与早先记录（R-V1、blayer trace，或早返回本身）一致。dusk 另有一项检查：参考的首次售电在预测第 720 tick。bmid / blate / a / replica 没有这项对早先记录的检查，只对参考。
- 没有提前判 false，没有少跑场地或候选：
  - c / replica 的预测跑满 1440 tick；
  - bmid / blate 的 0 tick 是源谓词剪枝（V05 已对参考验证过等价）。
- d 和 dusk 的热样本每次精确命中入口 1 次，预测 0 tick，探测次数与冷相同。其余夹具没有肯定后缀，热样本就是普通重复：0 命中，缓存为空。

**观察：**
1. **4 ms 没有任何路径达到。** 早返回路径没有探测和预测，单次 step 仍为：dense 7.5 ms（N 1783）、solar 5.0–5.8 ms、afford 20–22 ms（N 784）。
2. **主耗时是修复探测。** N≈784 时每个探测约 50–53 ms（d 为 17,062 / 321，a 为 26,253 / 522），单个探测就超过 33 ms。预测约 14.6–14.7 ms/tick（d 为 5,285 / 360，dusk 为 10,545 / 720，c 为 21,210 / 1440）。
3. **热缓存只省预测，不省探测。** d 的热 step p50 17.4 s，其中探测 17.3 s（占 99.8%），比冷只少了预测的 5.3 s。dusk 的首次售电推后到第 720 tick，冷 p50 27.5 s，其中预测 10.5 s；热 p50 16.3 s，探测仍占 99.8%。首次售电越靠后，热命中省下的越多，但探测这一块不变。
4. **抖动没有归因。** 主机负载不受控（1 分钟负载 10.52–41.22），最大值里含噪声：
   - solar 冷 max 27.3 ms，p50 5.8；
   - afford 热有 6/100 超过 33 ms，max 128.8 ms，而这条路径不探测；
   - d 冷 max 31.3 s，p50 22.5 s。
5. replica 产品冷 p50 48.8 s，高于参考 p50 37.5 s（参考只有 4 个样本，分别在 4 个进程开头）。其余预测类夹具都是产品比参考快（d 22.5 对 31.1，c 37.5 对 39.6）。本轮没有拆分原因，不作结论。

## 5. RECOVERING pump（计划第 4 条后半）

| label | 帧 = | 结果 | 帧数 | tick/帧 p50 / max | 帧 ms p50 / p95 / max | > 4 / 15 / 33 ms | 保存帧 ms | 主循环间隔 ms p50 / p95 / max | start ms |
|---|---|---|---|---|---|---|---|---|---|
| p-dense-s14400 | `Session.frame()` | ready，14400/14400 tick | 10351 | 1 / 3 | 11.1 / 16.7 / 430.3 | 10351 / 3363 / 34 | 209、234、430、197 | — | 272.0 |
| p-dense-s600 | `Session.frame()` | ready，600/600 | 349 | 2 / 2 | 12.6 / 16.3 / 194.3 | 349 / 58 / 2 | 194 | — | 284.6 |
| p-dense-ui120 | `FormalMain._process` | ready，120/120 | 75 | 2 / 2 | 14.8 / 16.3 / 176.8 | 75 / 33 / 1 | 177 | 28.1 / 32.7 / 202.6 | 289.7 |
| p-dense-ui3600 | `FormalMain._process` | ready，3600/3600 | 2269 | 2 / 2 | 13.9 / 16.2 / 178.5 | 2269 / 787 / 6 | 179 | 14.2 / 16.6 / 191.2 | 276.2 |
| p-c-s | `Session.frame()` | recovering，4/120（3 帧后停） | 3 | 1 / 1 | 16,877 / 18,065 / 18,065 | 3 / 3 / 3 | — | — | 41,378 |
| p-c-ui | `FormalMain._process` | recovering，4/120 | 3 | 1 / 1 | 16,420 / 18,800 / 18,800 | 3 / 3 / 3 | — | 16,478 / 18,817 / 18,817 | 39,638 |
| p-d-s | `Session.frame()` | recovering，4/120 | 3 | 1 / 1 | 16,845 / 17,701 / 17,701 | 3 / 3 / 3 | — | — | 21,214 |
| p-d-ui | `FormalMain._process` | recovering，4/120 | 3 | 1 / 1 | 16,747 / 17,844 / 17,844 | 3 / 3 / 3 | — | 16,829 / 17,859 / 17,859 | 21,156 |
| p-a-s | `Session.frame()` | recovering，3/120 | 2 | 1 / 1 | 26,989 / 26,989 / 26,989 | 2 / 2 / 2 | — | — | 27,764 |
| p-replica-s | `Session.frame()` | recovering，2/120 | 1 | 1 / 1 | 28,105 | 1 / 1 / 1 | — | — | 48,322 |

- 逐帧原始数据在各 `p-*/result.json` 的 `frames`（列名见 `frame_columns`）和 `timing.call_us` / `timing.process_us`。
- **每个 pump 的检查：**
  - 每帧至少推进 1 tick。
  - 跑完的（dense）：ONLINE，报告 tick 数等于 credit；1 次 C0 加每批 1 次提交；发布的世界等于同一 OperatingStep 的模型链。
  - 没跑完的（c/d/a/replica）：每片恰好 1 tick；逐 tick 的 t / reason / candidate_ticks 和玩法世界都等于模型链；c、d 的前几个 tick 等于 R-V1 / blayer 的参考 trace。
  - 停在检查点或 RECOVERING 中退出（`Session.shutdown` 或 `FormalMain._exit_tree`）时不提交任何东西。
- **dense（常态负载，N 1783）：**
  - `Session.frame` 按 8000 µs 预算循环跑 tick，最少 1 tick。一个 tick 本身约 7.5 ms，所以一帧通常是预算加上超出的一个 tick，即 11–16 ms。超过 15 ms 的帧占比：s14400 为 32%（3363 / 10351），s600 为 17%，ui3600 为 35%，ui120 为 44%。
  - 保存帧（每批一次提交）177–430 ms。最大的 430 ms 出现在 14400 tick 追赶的第 3 次提交（i = 7437）。
  - 非保存帧中有 30 帧超过 33 ms，最长 157.4 ms（s14400）。原因没有拆分，与主机负载的关系也没有核对。
  - UI 层主循环间隔 p50 14.2 ms，最长 191.2 ms，就是保存帧那一帧。
- **恢复类（N 784）：**
  - 帧预算切不开一个 tick，所以每帧 1 tick，每帧 15.4–28.1 s。主循环同样被冻结这么久（p-c-ui / p-d-ui 的间隔与帧时长一致）。
  - `Session.start`（C0 加首片 1 tick）为 21.2–48.3 s。
  - 每个 tick 都重新探测：c / d 每 tick 的 candidate_ticks 都是 1914 / 1926。入口命中之后（c 第 3 tick 起，d 第 2 tick 起），每帧仍要 16–18 s。
  - 这几个 pump 受 600 s watchdog 限制，只跑了 1–3 帧，没有跑到 ONLINE。
  - **推算（未测）：** 状态改变之前，每 tick 的成本大致不变。
    - d 要到预测第 360 tick 才售电。本 pump 设的 120 tick 间隔全程都在这一段里，按每 tick 约 17 s 推算要约 34 分钟。
    - a 和 replica 急救后停在 `repair_cannot_restore_safe_sale`，每 tick 27–28 s，何时结束没有测。
    - c 急救后，第 2 tick 的预测在第 5 tick 就找到售电，卡住的时间短。
- 与 R-V1（`run-20261016T111504Z-rv1`）比较：R-V1 的 dense 保存帧为 160–209 ms，本轮为 177–430 ms；R-V1 的 block 帧为 20–88 s，本轮恢复类为 15.4–28.1 s/帧（夹具和帧位置不同）。

## 6. 记录层次（计划第 4 条）对照

| 计划要求 | 本轮记录位置 |
|---|---|
| fixture/hash、N、启用 F、候选总数、输入 hash 与生成方式 | `fixture_info`（各 `m-*/result.json`、`p-*/result.json`），§2 |
| 实际 q、合格位置、candidate_ticks、forecast_ticks、cache_hits | 每个样本行：`q`、`first_eligible`、`candidate_ticks`、`forecast_ticks`、`cache_hits` |
| 剪枝 / 未命中原因 | `source_pruned`、`future_sale`、miss 行的改动字段 |
| key 序列化耗时 | `forecast_key_us`（dense / solar 13.3 ms，恢复类 5.8–6.2 ms） |
| 候选 / 未来 / 总耗时 | `probe_us`、`future_us`、`step_us`、`rest_us`、`dup_us` |
| 缓存项及序列化字节量 | `cache_entries_before/after`；`key_input_bytes`、`envelope_bytes` |
| Session.frame / main._process 最大单次阻塞与最长 pump 间隔 | §5；`timing.call_us`、`timing.process_us`、主循环间隔 |
| min / p50 / p95 / max 及最坏样本 | `tables.md`；pump 表的“longest frame”列 |
| 源 / 引擎 / 机器 / 负载 | `fixed-input.json`、`*-process-gate.json`（loadavg） |

## 7. 输入、隔离与运行

- **源快照：** `git archive 66a990e -- project.godot formal_main.tscn src/formal content assets/formal tests/formal` 导出到 `source/`，加上 runner overlay，共 468 个文件，sha256 见 `fixed-input.json`。`source/` 不提交。
- **overlay 历史：** v1 `54b8b13e`（17:04:13Z），v2 `60eff15c`（17:05:09Z），v3 `38f4d31b`（19:38:45Z）。v3 与工作树中的 runner 逐字节相同。
- **引擎与启动：**
  - Godot 4.7.2.stable.official.ed1daf0bf，用真实路径，sha `c7cccbf8…`。headless，dummy 渲染。
  - 经 FT-02 launch guard 启动（`drivers/launch_guard.py`，取自 3dc7983，sha `9c969b4d…`）。
- **机器：** MacBookPro18,2，10 CPU，macOS 15.7.4。
- **贴图导入缓存：** 只复制 `.md5` 中 source_md5 与快照 SVG 一致的 198 份缓存，不带脚本缓存（`import-cache-binding.json`）。
- **沙盒与 HOME：**
  - sandbox-exec 配置（`home-and-default-protection.sb`，说明见 `isolation.json`）与 V03 相同，只少了 V03 那条 `inputs/` 禁写规则，因为本轮没有外部输入目录。
  - HOME canary 读、写都被拒（`home-canary.json`），标记文件在 `../run-20261016T170246Z-v09-home-canary/`。
  - 默认存档根只比对元数据，不读内容，每次前后都相同。
- **每次启动：**
  - 前后都过进程门（`<label>-process-gate.json` / `after-<label>-process-gate.json`，另有 `prepare-process-gate.json`），共 109 个，全部 clear，没有终止任何进程；单引擎串行。
  - 快照完整性每次都不变；54 个 `*-stderr.txt` 全部为空；watchdog 从未触发。
  - 1 分钟负载 10.52–41.22，不受控。占 CPU 最多的是其他程序（next-server、fseventsd、opencode、BambuStudio），不是本轮进程。

| 批次 | label | overlay | 结果 |
|---|---|---|---|
| 单独 | parse-v09 | v1 | PASS |
| 单独 | m-dense-1 | v1 | **FAIL；STOP**（偏差 1） |
| 单独 | parse-v09-v2、m-dense-2、m-solar-1、m-afford-1、m-bmid-1、m-d-1、p-dense-s600、p-dense-ui120 | v2 | 全部 PASS |
| seq-1 | m-d-2…7、m-c-1/2、m-blate-1/2、m-a-1…3、m-replica-1…4；p-dense-s14400、p-dense-ui3600、p-c-s、p-c-ui、p-d-s、p-d-ui、p-a-s、p-replica-s | v2 | ALL PASS |
| seq-2 | m-dense-3/4、m-solar-2/3、m-afford-2/3、m-bmid-2/3、m-c-3、m-blate-3（每个都只多一个新进程首查） | v2 | ALL PASS |
| seq-3 | parse-v09-v3、m-dusk-1…8 | v3 | ALL PASS |

- 每个进程的墙钟、检查数和前后负载见 `tables.md` 的 “Processes” 表。

## 8. 偏差（测试侧）

1. **m-dense-1（v1）：23 项，1 项失败。**
   - 失败项是“miss: every changed entry misses (0 hits) and runs the forecast”，它要求每个 miss 样本的 forecast_ticks > 0。
   - 但 dense 在冷样本里就停在 `selling` 早返回，根本走不到预测。观察到的 miss 行都是 `selling`、0 命中、0 预测 tick，是测试写错了。
   - STOP，现场保留。v2 只改这一处：冷样本有预测时，原检查不变；冷样本没有预测时，改为检查“0 命中且 0 预测 tick”。预测类夹具的检查没有放宽。之后跑 m-dense-2。
2. **`drivers/v09_seq.sh` 的注释写“forecast tick 361”**，参考 step 实测 `first_sale_tick = forecast_ticks = 360`。表和本文都用实测值。脚本已按原样执行，注释没有改。
3. v3 只加了 dusk 夹具：一项身份检查（d 改 t = 720），一项参考检查（首次售电在预测第 720 tick）。其余夹具的逻辑不变，见 diff。

## 9. 结构方案（计划第 6 条：只提交评审，未实施）

**约束这些方案的实测事实：**
- 每个探测约 50–53 ms（1 次深拷贝 + 6 ×（Tick.step + automatic）），单个就超过 33 ms。预测约 14.7 ms/tick。
- 热入口命中只省预测。d 的热 step 仍有 17.3 s 花在探测上。
- RECOVERING 每帧最少 1 tick，8 ms 的帧预算切不开一个恢复 tick。
- 常态 dense 早返回的 step 也要 7.5 ms。加上调用方深拷贝 2.8 ms 和 Session 外部开销（R-V1 测得 5.0–5.9 ms），一帧约 11–16 ms；保存帧另外要 170–420 ms。

**可选方向（请统筹、PM 和独立门禁评估）：**
- **S1 分帧（计划第 6 条原方案）：**
  - 冻结 tick 开始时的世界和候选/预测快照。探测和预测改为可续跑的私有状态，每帧推进到预算用完；粒度要细到单个 Tick.step（约 7–15 ms），因为一个探测就超过 33 ms。
  - 推演期间不发布半个世界或报告。会改变快照的命令要拒绝还是排队，需要裁定。
  - 全部完成、validate、保存都成功后才原子发布；失败则保留原世界。
  - 退出时丢弃私有状态，不提交；重开时从已存世界确定性重算；重试从快照重来。
  - 效果：主循环不再冻结。但每个卡住 tick 的总墙钟不变（15–50 s），追赶吞吐也不变。
- **S2 降总量（行为等价，需要先证明，再按 V05 的方式对参考比对）：**
  - 探测结果缓存，键为探测能看到的输入。热路径每 tick 都重新探测同样的 321 个候选，这是 d 热 step 的主体。
  - 候选等价类。profile 指出 a / blate / d 的候选集中在 ≤ 6 类；需要先证明设备 id 和位置不影响 6 tick 投影。
- **S3 合同改动（Q3）：** 只在触发条件变化时重评。属于合同改动，交 PM。
- **我的判断，仅供评估：**
  - 只做 S1，能解决冻结，解决不了吞吐；S2 能降吞吐，但要等价证明。两者可以叠加。
  - 4 ms/tick 的候选在 N≈1800 的常态 tick 上就达不到（dense 早返回 7.5 ms），与 FT-05 的恢复逻辑无关。需要 Q2 重新定预算，或者另立常态 tick 的优化项。

## 10. 未做与限制

- **只跑了 headless（dummy 渲染）：** 没有真实渲染和 GPU 成本，没有 Windows 或低端机，没有导出包（导出包属 V08）。
- **真实墙钟的追赶连锁没有测。** pump 都用固定时钟，追赶期间墙钟走过的时间不会再产生新的 credit。
- **保存 I/O 故障的成本没有测。** 只测了正常提交；故障路径的正确性在 V06。
- 恢复类 pump 没有跑到 ONLINE（受 watchdog 限制），完整追赶的总时长没有测。
- 夹具不是证明过的最大规模（§2）。场数、候选数和冷却接触密度没有系统变化。
- P1：用日照驱动的布局，首次售电到不了 720 tick 之后；其他推迟首次收入的机制没有构造（§3）。
- P4：缓存超过 1440 项时的清空不在本轮（V05 已覆盖）。replica 没有 miss 样本。
- 没有肯定后缀的路径（bmid 20，c 2，blate 2，a 1，replica 1），热样本只是普通重复，数量也少。按计划第 3 条的定义，热 = 已证实肯定后缀的精确入口，这些路径上不存在。
- Econ 编译缓存和进程冷启动没有单独拆开，只用“新进程首查”标出。
- dense 的非保存帧尖峰（最长 157 ms）没有归因。
- 这些都是观测到的最大值，不是数学上的绝对最坏。

## 11. 需统筹裁定（汇总，一次列清）

1. **真实 demo 信封（V03 的产品偏差，阻塞 V03 通过）：** 选 A（codec 识别 `{checksum, payload}` 为 demo）还是 B（修订 §1.2）。若选 A，请一并定是否先核 checksum，以及是否覆盖 p0–p2 的形状。
2. **原名 `save.json` 静默忽略：** 是否需要扫描并给出“明确提示”。
3. **V09 长阻塞（本轮数据已补齐），连同 Q2/Q3/Q4/Q6：**
   - 恢复类单次 step 4.0–53.6 s；RECOVERING 每帧 15.4–28.1 s；start 21.2–48.3 s。
   - 常态 dense 的 step 7.5 ms，帧 11–16 ms，保存帧 177–430 ms。
   - 请在 §9 的 S1 / S2 / S3 中选择方向，并就 Q2（帧预算，4 ms 候选是否保留）给出裁定。裁定之前我不改产品结构。
4. **can_afford 早返回：** 按现状接受，还是改为先探测。本轮 afford 的决策与参考相同，成本是 20 ms 对 27.7 s。
5. **1440/1441 边界只能用计数夹具：** 是否足够。本轮合法布局可达的上界是 720 tick。
6. **升级崩溃语义：** 未提交的命令丢失、不扣钱、可以再次确认。是否符合设计。
7. **变异对照至今未做：** 是否需要。
8. **F05-O01：** 请告知隔离目录的路径，我只读核对。
