# FT05-IR-02 S1（#116）：tick 作业化、Session 作业循环与 P-2(b) 命令排队

- **执行：** Claude（claude-opus-5-5），会话 term_69db86ce-5450-4175-9ae7-400dc9a33cdb，2026-10-18。
- **依据：**
  - `docs/FT05-IR-02-disposition.md`：§4 的 S1 方案，§7 的复验清单。
  - 裁定 P-2 选 (b)：ONLINE 作业期间，改动世界的命令排到作业边界，在新世界上重新校验后执行。
  - 裁定 P-3：只显示作业进度，不发布半个世界。
- **性质：**
  - 这是执行者自测证据，不是验收结论。不自验收、不合入、不关任务。
  - S2（降低总量）须先过独立复核，本次没有做。
- **结论：** 下表 34 步全部 PASS，`final` PASS。
  - 唯一的失败是 ft03ui 的 1 项，它是事先声明的既有失败，见 §6。
  - 第一次证据运行因 runner 的一条计时假设停止，已如实记录在 §4，没有删除也没有隐藏。

## 1. 产品改动（bb065ffe，在 4aea9561 之上）

### `src/formal/model/operating_step.gd`（+243）

- 新增可续跑作业：`begin(cat, eco, w)` / `advance(deadline_us)` / `discard()`，另有 `running()` 和 `job_progress()`。
- 阶段依次为 main → collect → probe（候选 i 的第 k tick）→ post → forecast（第 j tick）→ aid。
- 每次 `advance` 至少跑一个 `Tick.step`，然后只在 probe 和 forecast 阶段检查截止时间并让出，未完成时返回 `{}`。
- 所做的工作、顺序、计数器和缓存写入都与 `step()` 相同。完成时返回的报告等于 `step()` 的报告，`w` 等于 `step()` 后的世界。
- 同步的 `step()` 原样保留，作为参考。

### `src/formal/session/session.gd`（+188/−16）

- **执行方式：** ONLINE tick 和 RECOVERING 批次中的每个 tick 都作为作业运行，在 `budget_us` = 8000 内推进。
- **不发布中间状态：** 作业期间 `world`、`last_step`、seq、存档目录都不变，也不发 `changed`；作业完成后才走原有的 validate → `_save_checked` → 发布。
- **命令排队（P-2 b）：**
  - ONLINE 作业期间，`submit`、`layout_apply`、`new_round` 被挂起，返回 `QUEUED`（带 id，参数已复制）。
  - 队列上限 16，超过时返回 `QUEUE_FULL`。
  - 作业结束后每帧执行一条，在作业留下的新世界上重新校验。
  - 结果按 id 顺序由 `take_command_results()` 取出。
  - 只要还有挂起的命令，就不开始新 tick。
- **丢弃作业：** 以下情况丢弃作业，挂起的命令按当时状态被拒：
  - 故障：HALTED；
  - 恢复触发：RECOVERING；
  - `shutdown`。
- **显示接口：**
  - `progress()` 不计入正在进行的 tick；
  - 新增 `tick_job()`，返回 kind 和阶段位置，仅供显示（P-3）；
  - 新增 `queued()`。
- **批次循环：** 与 S1 之前相同，一个时间片跑完整的 tick，直到截止时间，至少一个。新增的一点是：作业未完成时停在作业里，下一帧接着跑。

## 2. 测试改动

| 提交 | 文件 | 内容 |
|---|---|---|
| bb065ffe | `tests/formal/ft05_s1_job_runner.gd`（新） | 作业与同步 `step()` 逐 tick 对照，三档预算：min = 截止已过，每次 advance 只跑 1 个 `Tick.step`；normal = 8000 µs；max = 一次跑完。比较报告、世界、计数器（candidate/forecast ticks、cache hits）和缓存。min 档调用次数必须恰为 1 + candidate + forecast，max 档恰为 1 次。模式有 `v05`、`v09 --fixture --ticks --hot`、`discard` |
| bb065ffe | `tests/formal/ft05_s1_session_runner.gd`（新） | J1–J7（§3 表下注），用真实 Session、真实存档目录和假时钟 |
| bb065ffe | `tests/formal/ft05_ref_noprune_step.gd` | 无剪枝参考补上作业接口，`advance` 一次跑完整个 tick。原因：`ft05_runner` 的 LaneSession 把它当作 `operating` 使用 |
| bb065ffe | `tests/formal/ft05_runner.gd` | `tick_both` 先让各 lane 的 tick 作业跑完再比较，本次运行中共 143 帧 |
| **5644bab0** | `tests/formal/ft05_v09_runner.gd` | pump 检查改为按时间片边界对照，见 §4 |

## 3. 运行（`drivers/s1job_seq.sh`，一次一个引擎，遇第一个 NOT PASS 即停）

| 标签 | runner / 参数 | 结果 |
|---|---|---|
| s1-discard | `ft05_s1_job_runner --mode=discard` | 1933 / 0 |
| s1-v05 | `--mode=v05`：V05 给 `tri()` 的每个输入，cache 开和关各比一次；另含 7 个 V05 会话夹具的轨迹 | 27026 / 0；1552 个作业例，advance 调用次数 min 187781、normal 4768、max 1552 |
| s1-v09-dense / solar / a / bmid / blate | `--mode=v09 --ticks=3 --hot` | 各 70 / 0 |
| s1-v09-afford / dusk / d / c / replica | `--mode=v09 --ticks=1 --hot` | 各 36 / 0；c 的 min 档 6710 次调用，replica 9146 次 |
| s1-sess | `ft05_s1_session_runner`，J1–J7 | 246 / 0 |
| v09pump-solar | `ft05_v09_runner --mode=pump --fixture=solar --gap=61` | 9 / 0（38 帧追完，ONLINE） |
| v09pump-dense | `--fixture=dense --gap=61 --frames=30` | 9 / 0 |
| v09pump-c | `--fixture=c --gap=61 --frames=9000 --cap=400`（新增） | 10 / 0 |
| reg-ft05 | `ft05_runner` | 2629 / 0 |
| reg-ft04s | `ft04_session_runner` | 176 / 0 |
| reg-ft07s | `ft07_session_runner` | 280 / 0 |
| reg-ft07ui | `ft07_ui_runner` | 469 / 0 |
| reg-ft03ui | `ft03_ui_runner` | 199 / 1，为声明的既有失败，见 §6 |
| reg-ft03m | `ft03_model_runner` | 397 / 0。stderr 恰有 1 行 `Parse JSON failed…got 'not'`，是声明过的，来自 t09 故意制造的坏档 |
| reg-m1 / reg-m1fb | `m1_runner` / `m1_feedback_runner` | 754 / 0；71 / 0 |
| reg-b04 | `ft09_b04_runner` | 210 / 0 |
| v03-load / reopen / reject / demo | `ft05_v03_runner`，输入是 HEAD 中 `run-20261016T161744Z-v03/inputs` 的 blob，只读 0444，sandbox 禁写 | 73 / 0；19 / 0；172 / 0；45 / 0 |

**J1–J7 依次覆盖：**
- J1：ONLINE 冻结快照。
- J2：P-2(b) 队列。
- J3：恢复触发丢弃作业。
- J4：在作业的保存点注入四种保存故障，然后 retry。
- J5：作业中途 shutdown 或崩溃，以及重开。
- J6：RECOVERING 三档预算，`progress()` 不计入进行中的 tick。
- J7：7 个 V05 会话夹具在三档预算下互相一致，并等于模型链。

**V09 夹具的覆盖范围：**
- 只比较 cache 开，这是产品配置；cache 关在 V05 的每个输入上比较。
- `--hot` 让 tick 1 在它自己留下的缓存上再跑一次。

## 4. 停止的第一次运行与 runner 修正

**停止的运行：** `run-20261018T133449Z-s1job`，HEAD bb065ffe。
- 前 15 步全部 PASS，检查数与本次相同。
- 在 `v09pump-dense` 停止：7 项中 1 项失败，失败项为 `incomplete pump: exactly one tick per slice (start and every frame)`。
- 失败时的数据：
  - 30 帧中第 4、5、13、14、15、24 帧各跑了 2 个 tick，这几帧的 call_us 约 15 ms，其余帧约 8–10 ms；
  - 结果为 recovering，共 37 tick，没有产品错误；
  - 由于这一项失败，模型链对照被跳过。
- 原始结果已复制到 `disclosed/stopped-20261018T133449Z-v09pump-dense-result.json`，wrapper 判定在 `…-wrapper-result.json`。
- 该运行目录没有入库，因为 HEAD 不同，且停在中途。

**原因：** 这条检查是 V09 runner 的计时假设，不是 S1 引入的语义变化。
- `_batch_run` 在 S1 前后都是“跑完整 tick 直到截止，至少一个”，可对照 4aea9561 中的同一函数。
- dense 的一个 tick 约 7.5–8 ms，恰在预算边缘。若第一个 tick 在 8 ms 前结束，就会再跑一个。开发试跑时恰好每帧 1 个 tick，所以没有暴露。
- 此外，S1 下重的 tick（c）会跨越几千帧，“每帧至少推进一个 tick”这条假设也不再成立。

**修正（5644bab0，只改测试）：**
- 每行新增两列：作业是否在途，以及作业位置 `[phase, probe, probe_tick, forecast_tick]`。
- 每个没有作业在途的时间片边界，都与模型链在 tick batch_t 之后的状态对照：t、最后一个 tick 的 reason、累计 candidate_ticks、gameplay 世界。要求至少有一个这样的边界。
- 每帧必须满足三者之一：开始了新 tick、完成了在途作业、在途作业的位置前进了。
- R-V1 的参考 trace 检查不再以“每片一个 tick”为前提。

**本次运行中的覆盖：**
- dense 恰好每片 1 个 tick，31 个边界全部对照。
- “一片 2 个 tick”的情况由开发试跑覆盖：`disclosed/devtrial-r5-v09pump-dense-out.json`，sha `3c99c169…`，在 sandbox 外运行，runner 文件与 5644bab0 逐字节相同（sha `6576e3d2…`），9 项 / 0 失败。其中 31 片中有 14 片是 2 tick，31 个边界全部对照通过。它不属于本证据集，只作说明。
- c 的在途边界由 `v09pump-c` 覆盖：9000 帧中 8997 个边界作业在途；4 个边界无在途作业（t 1081–1084），全部与模型链相同（含 gameplay 世界）；R-V1 的首 tick trace `[1081, normal_expiry_no_funds, 1, 522, 1914]` 一致。

## 5. V09 pump 测量（只测量，不作结论）

| 夹具 | 帧数 | call_us p50 / p95 / max | 超过 15 / 33 ms 的帧 | 备注 |
|---|---|---|---|---|
| solar（追完） | 38 | 12.0 / 29.2 / 214.3 ms | 5 / 1 | 含 1 次批次提交帧 |
| dense | 30 | 10.1 / 11.8 / 14.6 ms | 0 / 0 | |
| c | 9000 | 11.6 / 21.7 / 112.7 ms | 2643 / 106 | 同进程模型链 5 tick 用时 119.3 s |

- **c 的单帧下界是一个 `Tick.step`。**
  - 超过 33 ms 的 106 帧都只前进了一个 probe tick 或 forecast tick，例如 probe 171 从 k=1 到 k=2 用了 112.7 ms。
  - c 世界的单个 `Tick.step` 本身约 8–13 ms，sandbox 和负载下偶尔会尖峰到约 100 ms。
- **对比 S1 之前：** 一个 c tick 会同步阻塞整段，按模型链平均约 24 s / tick。S1 把它拆成每帧约一个 `Tick.step`。
- **总墙钟不变：** S1 不减少总工作量，c 追完 61 tick 仍需同等的总墙钟。这是处置方案已写明的“S1 不解决吞吐”，需要 S2 或 S3。
- **未测项：** 按 V09 口径的冷/热/新进程重测，以及真实墙钟下的追赶，都留给 #131，本次没有测。

## 6. 快照、隔离与例外

- **快照：** 用 `git archive HEAD`（5644bab0）生成，选取 `project.godot`、`formal_main.tscn`、`src/formal`、`content`、`assets/formal`、`tests/formal`。
  - 无 overlay，85 个跟踪文件断言与 HEAD 逐字节相同，见 `fixed-input.json`；
  - 产品树与 HEAD 相同，未跟踪的只有 `.uid`。
- **隔离：** 与 FT-07 S9 的 wrapper 相同：
  - sandbox-exec 下，HOME 读写由 canary 验证，见 `home-canary.json` 和 `run-20261018T142614Z-s1job-home-canary/`；
  - 两个默认存档根及受监视路径的元数据前后相同；
  - 每次启动前后都做进程门禁；
  - launch guard 为 3dc7983 的 9c969b4d；
  - 只复用与 SVG 的 md5 一致的纹理缓存，共 651 个，见 `import-cache-binding.json`；
  - WATCHDOG 1800 s，本次没有触发。
- **ft03ui 的声明例外：** `FT-04 R2 UI catch-up done: ready, t=203, report notice`。
  - 这是 6a6f80c 改了追赶完成文案后留下的过期断言，与 S9 同样声明。多一项或少一项都会判 NOT PASS。
- **不在本集中的 runner：**
  - `ft04_model_runner`：开发运行中只有 M-17 性能上限在并行负载下失败；
  - `ft07_model_runner`：需要 `--cases`。
  - 两者都不受 S1 影响，没有放进本集。

## 7. 限制与待办（未完成，不能据此声称）

- **UI 尚未接入（#132）。** `formal_main` / `layout_dialog` 还没有处理 `QUEUED` / `QUEUE_FULL`，也没有调用 `take_command_results()`，也不显示 P-3 的「正在评估恢复」和进度。
  - 现在若在 ONLINE 作业期间操作，界面会用 `reasons.gd` 的兜底格式显示原始代码，例如 `QUEUED 3`。
  - 挂起的命令仍会在作业结束后执行，但界面不显示其结果。
  - 结果列表留在内存中，`start` 时清空。
  - 普通世界的 ONLINE tick 没有 probe，一次 advance 就能做完，所以只在需要评估恢复的 tick 上才会出现这种情况。
  - #132 落地之前，不应出包或交验收。
- **成本（#131）未测：** 冷/热/新进程、`Session.frame` / `_process` 分布、真实墙钟追赶、保存帧单列，均未测。
- **S2 未开始：** S2 须经独立复核放行。S1 单独不解决卡住 tick 的总时长，也不解决 ONLINE 作业超过 1 s 时单调时间继续累积额度的问题（处置方案 §4 S1 的“不能解决”）。
- **只跑了 headless 和 runner，** 没有原生窗口，没有截图。

## 8. 文件

- `drivers/s1job_run.py`（sha `f83f039e…`）：wrapper，改编自 `ft07/run-20261018T084124Z-s9/drivers/s9_run.py`，有 `prepare`、`run <label> <key> [args]`、`final` 三个子命令。
- `drivers/s1job_seq.sh`（`8a548d2f…`）：顺序执行脚本。
- `drivers/launch_guard.py`（`9c969b4d…`）。
- `inputs/`：V03 的只读输入，带 `manifest.json`。
- `<label>/result.json`：runner 输出。
- `<label>-*.json` / `-stdout.txt` / `-stderr.txt`：wrapper 记录。
- `disclosed/`：§4 中的披露文件。
- 不入库：`source/`（快照）、各标签下的 `scratch/`（含 ft03m 故意构造的符号链接）。
- `SHA256SUMS` 覆盖本目录中所有入库文件，以及 canary 目录中的 `own-marker.txt`。
