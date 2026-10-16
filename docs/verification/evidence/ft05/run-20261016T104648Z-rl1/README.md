# FT-05 R-L1：新轮发布成功后清预测缓存

- 执行：Claude（claude-opus-5-5），会话 term_69db86ce-5450-4175-9ae7-400dc9a33cdb；2026-10-16。
- 依据：
  - 统筹转 PM 定点要求 ①“新轮及其重试成功后清缓存未落实——按报告判据补齐”；
  - PM 复核 `research/2026-10-16-FT05-blayer-pm-check.md` 的 R-L1 最低完成标准；
  - 设计 v2 R2（`docs/FT05-recovery-design.md` 第 38、40 行）。
- **性质：执行者自测证据，不是验收结论。** 不自验收、不合入、不关任务。

## 产品改动（只有 `src/formal/session/session.gd`，+5 行）

改前 sha256 `973252db…`（与 HEAD 51c5cb6 / fa40e43 相同），改后 `4f66894c…`。完整 diff 见 `drivers/rl1-v1.diff`，改后全文见 `drivers/session-under-test-v1.gd`。

- `new_round()`：`_save(cand)` 成功后执行 `operating.forecast_cache.clear()`。
- `retry()`：重试的是待定新轮（`pending_new_round`），且 `_save` 成功后，同样清空。
- 失败路径不清缓存：提交失败时内存仍是上一轮，缓存也留在上一轮；重试成功后才清。
- 其余生命周期入口已经满足，本轮没改：
  - 打开、重开、接管（`takeover()` 调 `start()`）、内容和 Econ 加载都在 `start()` 内完成，`start()` 新建 `OperatingStep`，缓存随之清空。
  - 导入入口当前不存在。
- 只改生命周期；`operating_step.gd` 保持 HEAD 版本（wrapper 有断言），没有跨帧结构改动。
- 已知未测：`_save` 成功但存储随即转为只读时，也会清缓存（新轮已经发布）。这一路径难以构造，未单独测试。

## 测试（`tests/formal/ft05_runner.gd` 新增 `cache_lifecycle()`，+86 行）

改后 sha256 `ada958e7…`，全文见 `drivers/ft05_runner-under-test-v1.gd`。

- **矩阵：** 来源 {ONLINE（`ready`），BANKRUPT} × {直接新轮成功，写入失败后 retry 成功}，共 4 例。
- **双通道：** 每例两个真实 Session，从同一夹具出发，时钟和命令完全一致：
  - a：产品默认配置，缓存开；
  - b：`use_cache=false`，作无缓存参考。
- **夹具：** `expired()`，G1 正常耗尽，t=1080（午夜）。放一台 G2，预测为正售电，决策为 `waiting_for_existing_capacity`。
  - BANKRUPT 例：`first_aid_used=1`；两通道都关掉 G2，再走一 tick 后二次破产（`bankrupt=1`）。
- **新轮前：**
  - 断言 a 的缓存已有正条目：4 例都是 360 条；
  - 断言入口命中过：`cache_hits=1`。
- **retry 例：**
  - 以 `fault={"write":true}` 让提交失败。
  - 断言：halted、世界 hash 不变（不发布半世界）、`pending_new_round=true`、round_index 仍为 1、缓存未清（360）。
  - 墙钟推进 5 s 后清除故障，执行 `retry()`。
- **新轮发布后断言：**
  - 缓存为空（0）；
  - 状态 ready，round_index=2，coins 为初始值，设备 0 台，急救 0，破产 0；
  - 锚点等于提交时的 now（retry 例为重试时的 now，按 FT-02 §10.6 / IR-04）；
  - `last_saved_seq == store.seq_hw == seq0 + 1`（直接新轮）或 `+ 2`（失败的提交也占一个 seq，与 WorldStore 现有语义一致）；
  - pending 为空。
- **逐动作比对：** 每个 tick、每次失败、新轮之后，再加新轮后 3 个 tick，都比较 a 与 b：
  - 比较项：state、世界 payload sha、last_saved_seq、seq_hw、决策 `recovery_reason`；
  - 结果全部相同。
- **回读：** 两通道各自重开，回读的世界 hash 相同；round、锚点、coins 都正确。
- **记录：** `reg-ft05/result.json` 的 `records.V05_cache_lifecycle`，包括 cache_before/after、cache_after_failure、各个 seq、锚点和两通道的世界 sha。
- **检查数：** R-L1 共 92 项（ready direct 19、ready retry 23、bankrupt direct 23、bankrupt retry 27），全部通过。

## 输入与隔离

- **源快照：** `git archive 51c5cb6 -- project.godot formal_main.tscn src/formal content assets/formal tests/formal` → `source/`，共 465 个文件，sha256 见 `fixed-input.json`。`source/` 不提交。
  - 51c5cb6 的产品代码与 fa40e43 相同，只多了一个文档勘误。
- **覆盖（`fixed-input.json` 的 `overlay`）：** 工作树里的 `session.gd`、`ft05_runner.gd`。
- **贴图缓存：** 只放 SVG 的 `.ctex/.md5`，按 source_md5 绑定（`import-cache-binding.json`）。
- **引擎与启动：** Godot 4.7.2.stable.official.ed1daf0bf，真实路径，sha `c7cccbf8…`；经 3dc7983 的 FT-02 launch guard 启动（`drivers/launch_guard.py`，sha `9c969b4d…`）。
- **包装脚本：** `drivers/rl1_run.py`，由 blayer 的 `ft05_b_run.py` 改编：overlay 换成上面两份文件，RUNNERS 加了 m1，并断言 operating_step 与 HEAD 相同。
- **沙盒：** sandbox-exec，配置 `home-and-default-protection.sb`。
  - 子进程不能读写真实 HOME，例外只有本目录和只读的引擎。
  - 快照内只允许写 `.godot`；两个默认档根禁止写入。
  - HOME canary 读、写都被拒绝，标记文件未变（`home-canary.json`）。
- **每次启动：**
  - 前后都过进程门（`/Contents/MacOS/(Godot|Energy)|EF-P5-TEST`），19 个门全部 clear。
  - 默认档根只比对元数据（不读内容），前后相同。
  - 快照完整性不变。
  - watchdog：run 600 s，parse 120 s；均未触发。
  - 所有 stderr 为空。

## 运行结果

| label | 结果 | 检查 | 墙钟 s | 说明 |
|---|---|---|---|---|
| parse-ft05 / ft04s / ft04m / m1 | PASS | — | 0.3–0.6 | --check-only |
| reg-ft05 | PASS | 1120，0 失败 | 2.9 | 原 1028 项加 R-L1 的 92 项 |
| reg-ft05-repeat | PASS | 1120，0 失败 | 3.6 | 新进程重跑；`compare-ft05-vs-repeat.json` 去掉计时字段后完全相同 |
| reg-ft04s | PASS | 176，0 失败 | 11.6 | Session 层回归 |
| reg-ft04m | PASS | 258，0 失败 | 19.9 | 模型层回归 |
| reg-m1 | PASS | 754，0 失败 | 4.0 | M1 runner：t_repair、t_saved_commands、t_round（新轮失败/重试）、UI；项数与 m1-05 相同 |

## 未做与限制

- 只跑了 headless 模型层、Session 层和 runner 内的 UI 逻辑，没有导出包和原生输入。
- 没有做变异对照（拿掉清缓存这一行，确认 R-L1 检查会失败）。是否另开一轮变异对照仍待统筹裁决。
  - 记录中 `cache_after_failure=360` 和 `cache_after=0` 表明，缓存只在新轮发布时被清空。
- 只读转换路径、导入入口未测，原因见上文。
