# FT-05 R-V1：PM 最小性能复跑（fa40e43 固定源，分层计时）

- 执行：Claude（claude-opus-5-5），会话 term_69db86ce-5450-4175-9ae7-400dc9a33cdb；2026-10-16 11:15–11:56 UTC。
- 依据：
  - 统筹转 PM 定点要求 ③：“性能复跑：按 PM 报告的最小复跑清单执行（你环境有 ps；互斥纪律照旧；4ms 候选与同步长阻塞风险由本项结论处理）”；
  - PM 复核 `research/2026-10-16-FT05-blayer-pm-check.md` §4 中“PM关键复跑”第 1–4 条，以及“不能据此关闭4ms项”。
- **性质：执行者自测证据，不是验收结论，也不是 PM 计时。**
  - 这份清单原定由 PM 续跑；本轮按统筹指令，由执行者在可以枚举进程的环境里代跑。
  - 不自验收、不合入、不关任务，没有改任何产品文件。
- 本轮是定点复核用的小矩阵，**不是**原 V09 冷 20 / 热 100 计划。

## 1. PM 清单逐条对照

| # | PM 要求 | 本轮做法 | 证据 |
|---|---|---|---|
| 1 | 每次启动前后查进程；已有实例就等待，不终止他人实例 | 每次引擎启动前后都过进程门 `/Contents/MacOS/(Godot\|Energy)\|EF-P5-TEST`，共 43 个门（含 prepare），全部 clear，没有等待，也没有终止任何进程。门里同时记 1 分钟负载和 CPU 占用最高的几个进程。运行逐个串行（`drivers/rv1_seq.sh`，遇到非 PASS 即停），任一时刻只有一个引擎。 | `*-process-gate.json`、`after-*-process-gate.json` |
| 2 | 用 fa40e43 固定源、固定引擎和原对照驱动建新研究目录副本；隔离、保护、canary、watchdog、输入 hash 全保留；不调用原包装脚本覆写旧证据 | 见 §2 | `fixed-input.json`、`isolation.json`、`home-canary.json` |
| 3 | small、large-c 满窗、large-d 入口命中各至少 3 个新进程，逐步结果、世界和计数一致；补同一合法密集常态世界的 old / new / plain Tick 对照，记录每个样本和完整调用边界 | 见 §5.1、§5.2 | `compare-*.json`、`rv1-dense-r*/result.json`（`model_rows[]`） |
| 4 | 分开列 OperatingStep 和含复制/校验/保存/UI 的实际 frame/pump；没跑的层次标未知；不缩窗口、不减候选或场地、不改数据、不提高阈值 | §5.2–§5.5 分层列出；pump 未测，见 §7。夹具与 profile/blayer 构造相同、hash 相同（驱动断言）；窗口 1440，候选全量，六场全开。 | 同上 |

## 2. 输入与隔离

- **源快照：**
  - `git archive fa40e43 -- project.godot formal_main.tscn src/formal content assets/formal tests/formal` → `source/`（不提交）。
  - 没有产品 overlay。`operating_step.gd` 的 sha 为 `816f5430…`，wrapper 有断言。
  - 加上 3 个驱动 overlay 共 468 个文件，各自的 sha256 见 `fixed-input.json`。
  - 与 blayer 快照（`run-20261016T091913Z-blayer/fixed-input.json`）逐文件比对：只多出 `tests/formal/rv1_dense.gd`，无缺失、无差异（`same_as_blayer_snapshot.identical_except_rv1_driver=true`）。
  - 快照不含 R-L1（94e6d44）。按 PM 清单第 2 项，本轮固定用 fa40e43。
    - 94e6d44 相对 fa40e43 的产品改动只有一处：`session.gd` 的 `new_round()` 和 `retry()` 在新轮发布成功后各加一行 `operating.forecast_cache.clear()`。
    - 本轮三个驱动都不调用 `new_round` 或 `retry`（grep 无匹配），所以计时路径不经过这两处改动。
    - 本证据的提交 2699353 的说明写成了“fa40e43+94e6d44”，这是笔误，以本节为准。
- **对照驱动（一字未改）：** 从 blayer `drivers/` 复制：
  - `ft05_equiv.gd`，sha `ff0baff2…`；
  - `ft05_ref_operating_step.gd`，sha `4ad09aeb…`。wrapper 断言它与 3dc7983 的原文件逐字节相同。
  - 两份的 sha 都断言等于 blayer `fixed-input.json` 中的记录。
- **新分层驱动：** `drivers/rv1_dense.gd`（v2，sha `51798d21…`）。
  - 只读产品代码。
  - `TimedStep` 继承产品的 `OperatingStep`，`step()` 只在 `super.step()` 外面包一层计时和计数。
- **引擎与启动：** Godot 4.7.2.stable.official.ed1daf0bf，真实路径，sha `c7cccbf8…`；经 3dc7983 的 FT-02 launch guard 启动（`drivers/launch_guard.py`，sha `9c969b4d…`）。
- **包装脚本：** `drivers/rv1_run.py`（sha `eebdb980…`），由 blayer 的 `ft05_b_run.py` 改编。
  - 使用新目录和新标签；不调用、不改写 blayer 的包装脚本和旧证据。
  - v1 存为 `drivers/rv1_run-v1.py`（sha `1e5334f7…`），只用于 prepare、parse-equiv 和 parse-rv1。
  - 之后全部用 v2。v2 只多了 `reoverlay` 模式和 parse 标签后缀。
  - 每次运行的 `*-argv.json` 都记录了所用 wrapper 和 runner 的 sha。
- **沙盒：** sandbox-exec，配置 `home-and-default-protection.sb`。
  - 子进程不能读写真实 HOME，例外只有本目录和只读的引擎。
  - 快照内只允许写 `.godot`；两个默认档根禁止写入。
  - HOME canary（`../run-20261016T111504Z-rv1-home-canary/own-marker.txt`）读、写都被拒绝，标记文件未变（`home-canary.json`）。
- **每次运行：**
  - verification-dir、scratch 和 log 各自独立，都在 `<label>/` 下。
  - 默认档根只比对元数据（不读内容），前后相同。
  - 快照完整性不变。
  - watchdog：run 600 s，parse 120 s；均未触发。
  - 除 parse-rv1（见 §3）外，stderr 全部为空。
- **机器：** M1 Max，10 核（`processor_count=10`）。
  - 机器上同时有其他负载。各门记录的 1 分钟负载在 23.4–50.3 之间。
  - `top_cpu` 里有 fseventsd、next-server、WindowServer、Codex、BambuStudio 等，都不是本轮的进程，未做干预。
  - **因此绝对耗时偏高、噪声大，不同轮次之间不能直接比较。**

## 3. 偏差

- **parse-rv1 STOP（驱动解析错误）：**
  - 原因：v1 驱动把自定义函数命名为 `seed()`，与 GDScript 内置的 `seed(int)` 冲突。`--check-only` 报解析错误，wrapper 判 `FAIL; STOP`。
  - 保留的现场：v1 驱动 `drivers/rv1_dense-v1-parsefail.gd`（sha `04f1f2e9…`），以及 `parse-rv1-*` 的全部文件（stderr 里有原始报错）。
  - 修正：
    - 只把该函数改名为 `seed_dir`（3 处），其余不变。
    - wrapper 加 `reoverlay` 模式：只允许重新绑定 `rv1_dense.gd`，同时断言两份对照驱动未变。
    - 绑定历史记在 `fixed-input.json` 的 `rv1_overlay_history`。
  - `parse-rv1-v2` PASS 之后才开始所有计时运行。这次 STOP 发生在驱动第一次真正运行之前，不影响任何结果。
- 除此之外没有偏差：没有缩窗口、减候选或场地、改数据、改阈值。

## 4. 夹具身份（N / F / q / hash）

口径：
- 正常耗尽 G1：`normal_expired` 设备数，即耗尽机，由本驱动从世界中计数。
- q：沿用 R-E1 勘误（`../run-20261016T091913Z-blayer/ERRATA.md`）的定义，即 profile 冷判定的 `samples[].actual_q`（等于 `probe_summary.first_eligible_position`），表示单次冷判定探测到第几个候选。q 取自 `../run-20261016T060545Z-profile/{c-v2,d-v2}/result.json`，本目录驱动没有记录它。dense 没有耗尽机，因此没有修复候选，profile `regular` 也没有 q 字段，记为 n/a。
- hash 是 `Codec.payload_text(world)` 的 sha256。驱动断言它等于 profile 记录的 world_hash，3 次运行都相同。

| 夹具 | 来源 | N | F（启用场：设备数 / 优先级） | 正常耗尽 G1 | q | t | coins_uC | 封包字节 | world hash |
|---|---|---:|---|---:|---:|---:|---:|---:|---|
| dense | profile `regular` | 1783 | 6：F01 111、F02 193、F03 229、F04 233、F05 341、F06 676，全部 sale | 0 | n/a | 360 | 1000000000 | 142376 | `0b895b5945244b981e9599cf56cce31203b2939777c3c312800ce2b64e5c1cc1` |
| large-c / block-c | profile `c-v2` | 784 | 6：F01–F05 research（62 / 87 / 105 / 109 / 145），F06 sale 276 | 522 | 319 | 1080 | 0 | 68275 | `eec3a2a4e7d3d46f3559df35fd64a29cdcc66b27192b43e2825a147dd884e449` |
| large-d / block-d | profile `d-v2` | 784 | 6：F01–F05 research（61 / 87 / 105 / 109 / 145），F06 sale 277 | 522 | 321 | 1080 | 0 | 68286 | `48a9520b158c57f0034aee82e2c61e14b669b6252d83f5eb409540b7e780161f` |
| small | blayer 的 28 个手工小例 | 未逐例记录 | 未逐例记录 | 未逐例记录 | 未逐例记录 | — | — | — | 每例见 `equiv-small-r*/result.json` 的 `cases[].start_sha` |

- small：驱动不逐例记录 N/F/耗尽台数/q。构造与 `ft05_runner` 相同：F01 基础 8 台，多数含 1 台耗尽的 G1，部分例另开 F02。
- large-c、large-d 在 equiv 结果里的 `start_sha`，就是 block-c、block-d 的 world hash，即同一夹具。
- 与 PM 报告及 R-E1 勘误一致：large-c、large-d 都是 N=784，正常耗尽 G1 都是 522，q 分别为 319 / 321。

## 5. 结果

所有计时运行均 PASS，0 失败。

| label | 次数 | 每次检查数 | 墙钟 s | 重复一致性 |
|---|---:|---:|---|---|
| parse-equiv | 1 | — | 0.5 | — |
| parse-rv1（v1 驱动） | 1 | — | 0.3 | **FAIL; STOP**（见 §3） |
| parse-rv1-v2 | 1 | — | 3.3 | — |
| equiv-small-r1..r3 | 3 | 184 | 48.5–63.6 | `compare-equiv-small.json`：3 次结果与 blayer `equiv-small` 去掉计时字段后完全相同 |
| equiv-large-c-r1..r3 | 3 | 6 | 144.0–180.9 | `compare-equiv-large-c.json`：同上 |
| equiv-large-d-r1..r3 | 3 | 6 | 138.7–203.0 | `compare-equiv-large-d.json`：同上 |
| rv1-dense-r1..r3 | 3 | 10 | 19.1–20.5 | `compare-rv1-dense.json`：3 次完全相同 |
| rv1-block-c-r1..r3 | 3 | 17 | 82.7–135.2 | `compare-rv1-block-c.json`：3 次完全相同 |
| rv1-block-d-r1..r3 | 3 | 17 | 103.5–149.2 | `compare-rv1-block-d.json`：3 次完全相同 |

“去掉计时字段后完全相同”覆盖以下内容：
- 逐步 trace：t、ok、reason、first_aid、aid_device、自动修理、破产、收入、错误数；
- 各通道的终态世界 sha；
- candidate / forecast tick 数，cache 命中数和条目数；
- dense / block 的逐帧行。

完整表格见 `tables.md`（`tables.json` 同内容），由 `drivers/rv1_tables.py` 只读汇总，不运行引擎。

### 5.1 等价复跑（OperatingStep 单层；驱动在调用方深拷贝之后才开始计时；ms）

| case | 次 | ref | new_cache | new_nocache | wrapper 墙钟 s | 启动时负载 |
|---|---|---|---|---|---:|---|
| small | r1 | 共 33625.6 | 共 3406.6 | 共 18761.7 | 63.6 | 49.67 39.10 37.91 |
| small | r2 | 共 25686.4 | 共 3296.8 | 共 14500.1 | 48.5 | 32.99 36.48 37.02 |
| small | r3 | 共 32216.7 | 共 3833.2 | 共 16512.8 | 60.8 | 31.40 35.54 36.64 |
| large-c | r1 | 72978 | 58873 | 47209 | 180.9 | 40.92 37.35 37.21 |
| large-c | r2 | 47447 | 54750 | 40442 | 144.0 | 44.26 41.87 39.31 |
| large-c | r3 | 79296 | 53127 | 36162 | 170.0 | 37.62 39.96 38.91 |
| large-d | r1 | 28803 + 40897 | 29015 + 35108 | 23162 + 44677 | 203.0 | 27.94 38.10 38.62 |
| large-d | r2 | 30177 + 26625 | 32098 + 22773 | 21323 + 23003 | 158.0 | 45.14 38.10 38.20 |
| large-d | r3 | 25274 + 27171 | 24791 + 19038 | 21121 + 19273 | 138.7 | 28.38 33.09 36.06 |

- **等价：** small、large-c、large-d 三组各 3 个新进程。new_cache、new_nocache 与 ref 的逐步报告和世界全部相同，与 blayer 原结果也全部相同。其中包括 large-c 的满 1440 窗口，以及 large-d 第二步的入口命中（`cache_hits=1`）。
- 以下只是观察，不作结论：
  - small 总耗时：ref 25.7–33.6 s，new_nocache 14.5–18.8 s，new_cache 3.3–3.8 s，方向与 blayer 相同。
  - large-c 中，new_cache（53.1–58.9 s）3 次都慢于 new_nocache（36.2–47.2 s）。blayer 原运行也是同一方向（37.3 s 对 32.1 s）。
    - PM 已经指出，这个 case 每步都在建路径键，但最终不存肯定项。
    - 驱动的通道次序是固定的（ref → new_cache → new_nocache，small 另有 ref_cache）。本轮没有拆分次序效应和建键开销，因此不下结论。
  - large-d 第二步命中入口缓存后，new_cache 仍需 19.0–35.1 s。候选探测不会因为缓存命中而消失。

### 5.2 dense 模型层（同一世界，每次 K=45 个连续样本；µs；p50 / p90 / max）

**方法：**
- 每个样本从同一个当前世界出发，三条通道在各自的调用方深拷贝上走一步，通道次序按样本轮换：
  - plain：`Tick.step`；
  - old：3dc7983 的 `OperatingStep`；
  - new：fa40e43 的 `OperatingStep`。
- 之后对 new 的结果依次计时：`World.validate`、`Codec.payload_text`、`Codec.envelope_bytes`，以及一次真实的 `WorldStore.commit`。
- new 的结果作为下一个样本的起点，t 从 360 走到 405。
- 逐样本计时在 `model_rows[].timing`。

**每个样本都检查了：**
- 三条通道都 ok；
- old 与 new 的世界和报告完全相同；
- plain 的世界与 new 完全相同；
- 结果 valid，且提交成功；
- 45 个样本的 recovery_reason 全部是 `selling`。

**注意：** 这个常态世界在 45 个 tick 里 candidate_ticks=0、forecast_ticks=0（见 Session/UI 层记录），也就是修理探测和未来售电推演都没有触发。因此这里的 OperatingStep 大致等于 Tick 本身，加上 automatic/assess 的固定开销。

| 项 | r1 | r2 | r3 |
|---|---|---|---|
| plain 调用方拷贝 | 3098 / 4197 / 5367 | 3031 / 3830 / 8206 | 2924 / 3886 / 5506 |
| plain step | 8593 / 12485 / 17450 | 8119 / 9788 / 26180 | 7665 / 9580 / 12480 |
| plain 拷贝+step | 12152 / 16870 / 21593 | 11361 / 13323 / 34386 | 10717 / 12772 / 16613 |
| old 调用方拷贝 | 2989 / 4373 / 5904 | 2977 / 4379 / 7865 | 2938 / 3463 / 5000 |
| old step | 14140 / 18608 / 24224 | 13099 / 17401 / 29946 | 13366 / 15470 / 21285 |
| old 拷贝+step | 17297 / 22318 / 27156 | 16313 / 20832 / 33510 | 16285 / 18712 / 24157 |
| new 调用方拷贝 | 3018 / 4095 / 6625 | 2967 / 4678 / 5856 | 2909 / 3934 / 6259 |
| new step | 8528 / 12390 / 14058 | 8442 / 11429 / 40327 | 8459 / 10194 / 14324 |
| new 拷贝+step | 11572 / 15767 / 18617 | 11747 / 16861 / 45562 | 11512 / 13247 / 20583 |
| validate | 18551 / 26466 / 30560 | 18318 / 23359 / 64790 | 18234 / 22552 / 31002 |
| payload_text | 12331 / 16913 / 18443 | 11563 / 16715 / 46408 | 11405 / 13310 / 14164 |
| envelope_bytes | 12975 / 18868 / 26751 | 13121 / 19165 / 30570 | 12817 / 14899 / 17626 |
| commit | 137468 / 184798 / 218895 | 139290 / 205489 / 235728 | 134879 / 155552 / 185939 |

- 3 次的 p50 范围：
  - 调用方深拷贝 2.9–3.1 ms；
  - plain step 7.7–8.6 ms；new step 8.4–8.5 ms；old step 13.1–14.1 ms。
- 对比：
  - new 与 plain 的 p50 之差在 −0.1 到 +0.8 ms 之间；
  - old 比 new 多 4.7–5.6 ms，即 B 层去掉的内部世界拷贝及合并。
- 保存路径（p50）：
  - validate 18.2–18.6 ms，payload_text 11.4–12.3 ms，envelope_bytes 12.8–13.1 ms；
  - commit 134.9–139.3 ms，p90 155.6–205.5 ms。
  - `commit` 内部还要再做一次深拷贝，然后封包、写 pending、flush、读回比对、完整 decode、rename。内部各段没有单独计时。

### 5.3 dense 实际帧（Session.frame / FormalMain._process；每次 45 帧；µs；p50 / p90 / max）

**Session 层：**
- 真实的 `Session`，打开一个新的 verification-dir。
- 墙钟和单调时钟都钉住，每次调用前各推进 1 s，因此每次 `frame()` 恰好在线走 1 tick。
- 第 15、30、45 个 tick（t=375/390/405）是保存点。

**UI 层：**
- `FormalMain` 挂在 1280×720 的 SubViewport 里，ui_scale 100，显示 F01 场的 111 台设备。
- 关掉引擎自动调用的 `_process`，每帧直接调用一次 `_process(1/60)` 并计时。这次调用包含 `session.frame()`，以及 `changed` → `_on_session` → `view.set_world` / `_refresh`。
- 之后 `await process_frame`，计作“调用后的引擎帧”。

**两层都逐帧检查：** 每帧 1 tick；状态 ready；恰好每 15 tick 保存一次；玩法世界与模型链在同一 t 的世界完全相同（`game_sha`）。

**计时口径：** `operating_step_us` 来自 `TimedStep`；`outside` 等于调用总时长减去 OperatingStep，包括：
- 在线 tick 的 `world.duplicate`；
- 保存点上的 `_save_checked`（validate + commit）；
- UI 刷新等。

| 层 | 部分 | 项 | r1 | r2 | r3 |
|---|---|---|---|---|---|
| session | 非保存帧 | 调用 | 13181 / 15726 / 28643 (n=42) | 15175 / 19229 / 22122 (n=42) | 14375 / 18265 / 33953 (n=42) |
| session | 非保存帧 | OperatingStep | 8179 / 9028 / 12480 | 8937 / 12188 / 15689 | 8951 / 10211 / 21128 |
| session | 非保存帧 | 外部 | 5027 / 6591 / 19389 | 5860 / 6933 / 8975 | 5475 / 8418 / 15234 |
| session | 保存帧 | 调用 | 165629 / 173492 / 173492 (n=3) | 171398 / 201047 / 201047 (n=3) | 190485 / 199250 / 199250 (n=3) |
| session | 保存帧 | OperatingStep | 8584 / 9051 / 9051 | 9081 / 10732 / 10732 | 9739 / 10529 / 10529 |
| session | 保存帧 | 外部 | 157045 / 164441 / 164441 | 163067 / 190315 / 190315 | 179956 / 190354 / 190354 |
| ui | 非保存帧 | `_process` 调用 | 14403 / 16500 / 18885 (n=42) | 15618 / 18521 / 26431 (n=42) | 15205 / 17124 / 20596 (n=42) |
| ui | 非保存帧 | OperatingStep | 8070 / 9507 / 10623 | 8745 / 10953 / 15545 | 8523 / 10017 / 11084 |
| ui | 非保存帧 | 外部 | 6271 / 7743 / 9850 | 6784 / 8972 / 14581 | 6331 / 7544 / 11113 |
| ui | 非保存帧 | 调用后引擎帧 | 3174 / 4123 / 6744 | 3238 / 4307 / 7165 | 3283 / 4093 / 7309 |
| ui | 保存帧 | `_process` 调用 | 160393 / 182651 / 182651 (n=3) | 167811 / 186671 / 186671 (n=3) | 179611 / 208909 / 208909 (n=3) |
| ui | 保存帧 | OperatingStep | 7881 / 8015 / 8015 | 8491 / 12119 / 12119 | 8234 / 8488 / 8488 |
| ui | 保存帧 | 外部 | 152378 / 174770 / 174770 | 159320 / 174552 / 174552 | 171377 / 200421 / 200421 |
| ui | 保存帧 | 调用后引擎帧 | 3975 / 4570 / 4570 | 4098 / 4211 / 4211 | 3700 / 4830 / 4830 |

- **非保存帧：**
  - Session 调用 p50 13.2–15.2 ms，其中 OperatingStep 8.2–9.0 ms，外部 5.0–5.9 ms。
  - UI `_process` p50 14.4–15.6 ms，外部 6.3–6.8 ms；之后的引擎帧 p50 3.2–3.3 ms。
  - 视图的 draw 信号在 `_process` 内触发 0 次，在其后的引擎帧内触发 1–2 次。
- **保存帧（每次 3 帧）：**
  - Session 调用 p50 165.6–190.5 ms；UI p50 160.4–179.6 ms，最大 208.9 ms。
  - 其中 OperatingStep 只占约 8–10 ms，其余 152–180 ms 都是保存路径。
- **无头空闲引擎帧** 约 5.7–8.4 ms（`ui_idle_engine_frame_us`，去掉前两帧），比“调用后的引擎帧”还长。这说明无头模式下的引擎帧时长主要是帧节拍，不是绘制成本。
- `_apply_theme` 2–4 µs（首次 20–25 µs）。

### 5.4 长阻塞帧（block-c / block-d；每帧一次调用；ms）

与 large-c / large-d 是同一夹具（N=784，正常耗尽 G1 522，q 分别为 319 / 321，见 §4），分别跑 Session 层和 UI 层。检查项：
- 逐帧的 t、reason、first_aid、aid_device、candidate_ticks 等于 blayer equiv ref 的轨迹；
- 缓存通道的 forecast tick 总数等于 blayer 的值；
- block-d 第二帧命中入口缓存；
- block-c 的急救帧是保存点；
- 两层逐帧的玩法世界相同；
- 结果能从 session 目录重开。

| case | 次 | 层 | 帧 | t_after | reason | 调用 | OperatingStep | 外部 | 调用后引擎帧 | 候选 tick | 推演 tick | 命中 | 保存 |
|---|---|---|---|---:|---|---:|---:|---:|---:|---:|---:|---:|---|
| block-c | r1 | session | 1 | 1081 | normal_expiry_no_funds | 88389.5 | 88061.3 | 328.2 | - | 1914 | 1440 | 0 | 是 |
| block-c | r1 | ui | 1 | 1081 | normal_expiry_no_funds | 44205.4 | 44079.0 | 126.4 | 22.9 | 1914 | 1440 | 0 | 是 |
| block-c | r2 | session | 1 | 1081 | normal_expiry_no_funds | 60512.4 | 59824.1 | 688.3 | - | 1914 | 1440 | 0 | 是 |
| block-c | r2 | ui | 1 | 1081 | normal_expiry_no_funds | 68239.2 | 68118.2 | 121.0 | 18.4 | 1914 | 1440 | 0 | 是 |
| block-c | r3 | session | 1 | 1081 | normal_expiry_no_funds | 36976.6 | 36889.9 | 86.7 | - | 1914 | 1440 | 0 | 是 |
| block-c | r3 | ui | 1 | 1081 | normal_expiry_no_funds | 43422.0 | 43314.4 | 107.6 | 59.1 | 1914 | 1440 | 0 | 是 |
| block-d | r1 | session | 1 | 1081 | waiting_for_existing_capacity | 31976.5 | 31965.1 | 11.3 | - | 1926 | 360 | 0 | 否 |
| block-d | r1 | session | 2 | 1082 | waiting_for_existing_capacity | 41401.3 | 41374.0 | 27.3 | - | 1926 | 0 | 1 | 否 |
| block-d | r1 | ui | 1 | 1081 | waiting_for_existing_capacity | 34764.5 | 34752.6 | 12.0 | 20.6 | 1926 | 360 | 0 | 否 |
| block-d | r1 | ui | 2 | 1082 | waiting_for_existing_capacity | 37281.0 | 37262.1 | 18.9 | 27.6 | 1926 | 0 | 1 | 否 |
| block-d | r2 | session | 1 | 1081 | waiting_for_existing_capacity | 36457.2 | 36453.0 | 4.2 | - | 1926 | 360 | 0 | 否 |
| block-d | r2 | session | 2 | 1082 | waiting_for_existing_capacity | 35542.3 | 35535.1 | 7.3 | - | 1926 | 0 | 1 | 否 |
| block-d | r2 | ui | 1 | 1081 | waiting_for_existing_capacity | 24043.3 | 24020.3 | 23.0 | 38.8 | 1926 | 360 | 0 | 否 |
| block-d | r2 | ui | 2 | 1082 | waiting_for_existing_capacity | 20376.2 | 20359.5 | 16.7 | 10.7 | 1926 | 0 | 1 | 否 |
| block-d | r3 | session | 1 | 1081 | waiting_for_existing_capacity | 23680.0 | 23672.6 | 7.3 | - | 1926 | 360 | 0 | 否 |
| block-d | r3 | session | 2 | 1082 | waiting_for_existing_capacity | 21578.0 | 21571.2 | 6.8 | - | 1926 | 0 | 1 | 否 |
| block-d | r3 | ui | 1 | 1081 | waiting_for_existing_capacity | 28727.8 | 28716.0 | 11.8 | 21.8 | 1926 | 360 | 0 | 否 |
| block-d | r3 | ui | 2 | 1082 | waiting_for_existing_capacity | 26968.1 | 26936.7 | 31.4 | 21.7 | 1926 | 0 | 1 | 否 |

- **block-c：** 1 帧，急救设备 ID 522，是保存点；候选 1914 tick，推演 1440 tick。
  - Session 37.0–88.4 s，UI 43.4–68.2 s。
  - OperatingStep 外部 87–688 ms（含保存）。
- **block-d：** 2 帧，reason 为 `waiting_for_existing_capacity`，每帧候选 1926 tick；推演从 360 降到 0（第二帧命中缓存）。
  - 每帧 20.4–41.4 s，都不是保存点；外部 4–31 ms。
  - 第二帧命中缓存后仍需 20.4–41.4 s：成本几乎全在修理候选探测（每帧 1926 个探测 tick），不在未来售电推演。

### 5.5 重开后的 block 结果上单独计时保存路径（ms，每次 3 个样本）

这些数据只用于归因，不在帧内计时。

| case | 次 | 调用方拷贝 | validate | envelope_bytes | commit |
|---|---|---|---|---|---|
| block-c | r1 | 2.0, 1.8, 1.9 | 14.8, 10.3, 10.2 | 5.7, 6.9, 5.6 | 74.0, 67.7, 63.9 |
| block-c | r2 | 1.6, 1.8, 2.0 | 12.0, 10.6, 9.7 | 7.3, 7.1, 6.5 | 70.6, 64.4, 66.0 |
| block-c | r3 | 1.4, 3.2, 7.5 | 15.7, 21.0, 23.6 | 9.9, 12.2, 8.2 | 117.0, 115.0, 79.3 |
| block-d | r1 | 3.1, 2.1, 3.1 | 19.2, 19.5, 11.7 | 7.8, 13.8, 9.6 | 92.1, 97.4, 108.6 |
| block-d | r2 | 1.4, 3.0, 2.5 | 11.0, 13.1, 11.9 | 6.9, 5.8, 7.7 | 69.5, 82.0, 75.5 |
| block-d | r3 | 1.2, 1.9, 1.9 | 9.5, 10.9, 9.9 | 5.7, 5.7, 5.5 | 82.4, 60.5, 65.3 |

## 6. 结论（对照 FT-02 §12.2 的未锁候选，只陈述测量结果）

FT-02 §12.2 的 4 ms/tick、15 ms/save、33 ms/frame 仍然是**未锁候选**。本轮不锁定，也不判通过或失败。以下数据都来自负载 23–50 的共享机器，绝对值偏高。

- **4 ms/tick（§12.2 口径：参考 Mac 上最密的合法布局）：**
  - dense 世界：N=1783，F=6，正常耗尽 G1 0（没有修复候选，q 为 n/a），hash `0b895b59…1cc1`。
  - new OperatingStep p50 8.4–8.5 ms，plain `Tick.step` p50 7.7–8.6 ms，**两者都高于 4 ms 候选**。
  - 高出的部分主要在 Tick 本身；new 比 plain 只多 −0.1 到 +0.8 ms。
  - 与 old（13.1–14.1 ms）相比，B 层去掉内部世界拷贝后，每 tick 少 4.7–5.6 ms。
  - 该世界不触发修理探测和未来售电推演，所以这是常态下的下限，不是上界。
- **15 ms/save：**
  - dense 上，保存帧比非保存帧多出约 146–176 ms（各次 p50 之差）。
  - 单独计时：validate 约 18 ms，commit 约 135 ms（p50），**远高于 15 ms 候选**。
  - §12.2 写的“若超标，就把序列化和读回拆到相邻两帧”目前没有实现；即使拆开，commit 单项也已超出候选。
- **33 ms/frame（§12.2 原文是“追赶时 UI 每帧”；本轮测的是在线帧，追赶 pump 未测）：**
  - dense 非保存帧：Session p50 13–15 ms、p90 15.7–19.2 ms；UI `_process` p50 14–16 ms、p90 16.5–18.5 ms，另加无头引擎帧约 3 ms。p50 和 p90 都在 33 ms 内；Session 的个别 max 达到 34.0 ms。
  - 保存帧 160–209 ms，**超出 33 ms**。
  - 真实渲染未测。
- **M1 的 174 台合成负载（平均每步 4798.602 µs）：** 与本轮夹具不是同一输入（N=174，对 1783 / 784）。不能据本轮数据判断 M1 变好或变坏，也不能关闭 P-01。
- **同步长阻塞：确认存在，B 层没有解决。**
  - 在 N=784、正常耗尽 G1 522、q 为 319 / 321 的合法六场世界里，单次在线 `frame()` 阻塞主线程 20–88 s，远超 `LONG_FRAME_US` 的 5 s；整个过程都在主线程同步完成。
  - 缓存命中只省掉未来售电推演；修理候选探测仍然每帧约 1900 tick。
  - 这是结构性的可用性风险，需要跨帧拆分、线程化等结构方案，按既有门禁另行评审。本轮不做结构改动，也不以 B 层把它消红。
  - 真实时钟下，这样的一帧之后单调时钟差 ≥ 5 s，下一帧会进入 recovering 补算（`session.gd:459`），而补算中的每个 tick 同样可能耗时数十秒。本轮时钟是钉住的，每帧只推进 1 s，这条级联路径没有测到。

## 7. 未知与限制

- 只跑了无头模式（`display_server=headless`，`video_adapter` 为空）。真实渲染/GPU、导出包、原生输入都没有测；引擎帧时长不代表绘制成本。
- 离线 recovering 批量 pump（补算预算、进度、批内保存）没有测，标为未知。
- 没有做 V09 冷 20 / 热 100。本轮每组只有 3 个新进程，样本量只够定点复核。
- dense 世界没有触发修理探测和未来售电；“常态但有耗尽机或待售”的中间形态没有测。
- 机器负载高（23–50），只能看同一次运行内的相对关系，跨轮次的绝对值不可比。
- equiv 驱动的通道次序固定，small 只存总值；dense 模型层的通道次序轮换，并逐样本保存。
- Windows 和低端机没有测。

## 8. 文件与复现

- 汇总：`tables.md` / `tables.json`。
- 每个标签对应的文件：
  - `<label>/result.json`：驱动原始输出；
  - `<label>-result.json`：wrapper 的判定；
  - `-argv`、`-process`、`-exit`、`-stdout`、`-stderr`、`-default-*`、`-input-integrity`、`-process-gate`，以及 `after-<label>-process-gate.json`；
  - `<label>/scratch/`：该次运行的验证目录，WorldStore 保留最后 3 代存档；
  - `<label>/save/godot.log`。
- `SHA256SUMS` 覆盖本目录下除 `source/` 和它自身以外的全部文件。
- 复现：
  - 准备：`python3 -B drivers/rv1_run.py prepare`
  - 解析检查：`… parse equiv`、`… parse rv1 -v2`
  - 运行：`… run <label> <equiv|rv1> --scenario=<small|large-c|large-d|dense|block-c|block-d>`
  - 串行顺序见 `drivers/rv1_seq.sh`，汇总用 `python3 -B drivers/rv1_tables.py`。
