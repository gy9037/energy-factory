# FT-05 B 层两项（入口建键＋免重复世界拷贝）与无缓存参考的等价证据

- 执行：Claude（claude-opus-5-5），会话 term_69db86ce-5450-4175-9ae7-400dc9a33cdb；2026-10-16。
- 依据：统筹回执“B 层两项加速（入口建键／免重复世界拷贝）批准推进——按设计 v2 ‘入口缓存约束待核后实现’：先出与无缓存版结果一致的对照验证；合入前留统筹/PM 过目”。结构性跨帧改动不在本轮。
- **性质：执行者自测证据，不是验收结论。** 不自验收、不合入、不关任务。

## 产品改动（只有 `src/formal/model/operating_step.gd`）

改前 sha256 `4ad09aeb…`（与 3dc7983 相同），改后 `816f5430…`。完整 diff 见 `drivers/operating_step-v1.diff`；改后全文见 `drivers/operating_step-under-test-v1.gd`。

1. **免重复世界拷贝：** `step()` 原地推进调用方传入的世界。
   - 删除 `w.duplicate(true)` 和末尾的 `w.merge(c,true)`。
   - 调用方本来就传私有候选：
     - Session `_online_tick` 传 `world.duplicate(true)`，只有成功时才发布。
     - `_batch_run` 推进 `_batch`；失败时 `_fault` 清空 `_batch`。
   - 契约写在函数注释里：ok=false 时 w 可能已部分推进，调用方必须丢弃。
   - `repair_probe`/`future_sale` 的副本保留：每个候选和预测窗口都必须从同一基态出发，这些副本不是重复的。
2. **入口建键（设计 v2 R2 / FT05-recovery-design.md 第 21、42 行）：**
   - 缓存只在预测入口查一次。
   - 未命中就跑满窗口（≤ cycle_s = 1440），不再在窗口中途查缓存。中途命中会借用已存后缀，把本次窗口延长到 1440 以上。
   - 路径 key 只在 use_cache 打开时构建，只用于在正售电后存入肯定后缀。
   - 清缓存判断也移到 use_cache 分支内。
   - use_cache=false 时完全不建 key。改前即使关缓存，每步也要序列化并哈希一次。
   - forecast_key 覆盖 Tick/automatic 读取的全部世界字段：t、coins、rp、researched、fields、devices，另加 first_aid_used。这与设计 R2 的 key 表一致，本轮未改 key。

## 输入与隔离

- **源快照：** `git archive 2a074c5 -- project.godot formal_main.tscn src/formal content assets/formal tests/formal` → `source/`，共 467 个文件，sha256 见 `fixed-input.json`。`source/` 不提交。
- **覆盖（`fixed-input.json` 的 `overlay`）：**
  - `src/formal/model/operating_step.gd` ← 工作树改后版本（816f5430…）。
  - `tests/formal/ft05_ref_operating_step.gd` ← `git show 3dc7983:src/formal/model/operating_step.gd`（4ad09aeb…），作为参考实现。
  - `tests/formal/ft05_equiv.gd` ← `drivers/ft05_equiv.gd`（ff0baff2…），即对照驱动，不是产品测试。
- **贴图缓存：** 只放 SVG 的 `.ctex/.md5`，并按 source_md5 绑定快照（`import-cache-binding.json`）；不复制 script cache。
- **引擎：** 真实路径 Godot 4.7.2.stable.official.ed1daf0bf，sha c7cccbf8…，经 FT-02 launch guard（`drivers/launch_guard.py`）启动。
- **包装脚本：** `drivers/ft05_b_run.py`，模式 prepare / reoverlay / parse / run / compare。
- **沙盒：** sandbox-exec，配置 `home-and-default-protection.sb`。
  - 子进程不能读写真实 HOME，例外只有本目录和只读引擎。
  - 快照内只允许写 .godot；两个默认档根禁止写入。
  - HOME canary 读、写都被拒，标记文件未变（`home-canary.json`，标记在同级目录 `-home-canary/`）。
- **每次运行：**
  - 前后都过进程门，均为 clear。
  - 默认档只比对元数据（不读内容），均相同。
  - 快照完整性未变。
  - watchdog：run 600s，parse 120s。
  - stderr 出现 `ERROR:` / `SCRIPT ERROR` 即判 STOP；还要求 `failures == 0`。

## 对照方法（`drivers/ft05_equiv.gd`）

| 通道 | 实现 | 作用 |
|---|---|---|
| ref | 3dc7983 原版，use_cache=false | 无缓存参考：step 内深拷贝＋merge，key 照建但从不查 |
| new_cache | 改后版本，默认缓存开 | 待验产品配置 |
| new_nocache | 改后版本，use_cache=false | 待验无缓存配置 |
| ref_cache | 3dc7983 原版，逐 tick 查缓存 | 仅供参考，只在 small 里跑 |

- **发布方式：** 每条通道每步都在私有深拷贝上推进，只有 ok 才发布，与 Session 相同。
- **逐步比较：** 每一步比较报告 JSON（排序键）的 sha 和 `Codec.payload_text(w)` 的 sha，各通道必须与 ref 相同。
- **预测步数：**
  - new_nocache 每步的 forecast ticks 必须与 ref 相同。
  - new_cache 的总数必须 ≤ ref。
- **覆盖断言：** 每个用例另有断言，确认确实走到了预期分支：理由码、急救、破产、自动修、预测窗口长度、入口命中、失败路径。
- **契约（`contract`）：** 同一失败输入下：
  - 改后 step 返回 ok=false，调用方副本已部分推进；
  - 原版 step 返回 ok=false，调用方字典不变；
  - 两者失败报告相同。
- **Session 失败路径：** 在线 tick 和离线批量在投影失败时进入 halted，世界不发布、不存档，`_batch` 被清空。

## 用例（`equiv-small/result.json` 的 `cases`；预测步数 = 整个用例合计）

| 用例 | 步数 | 覆盖 | ref / new_nocache / new_cache 预测步数（入口命中） |
|---|---|---|---|
| aid | 30 | normal_expiry_no_funds → 急救 → selling | 0 / 0 / 0 |
| bankrupt | 4 | 急救已用后破产 | 0 / 0 / 0 |
| exclusion-missing / pause-unit / pause-field / heat | 8 | no_normal_sale_candidate（缺网段、关机、暂停场、heat_broken） | 0 |
| exclusion-repair-wait | 8 | 已在维修 → no_normal_sale_candidate，完工后 selling | 0 |
| exclusion-research | 8 | 研究优先、售电全被 R1 吸收 → repair_cannot_restore_safe_sale | 0 |
| exclusion-funds | 8 | can_afford | 0 |
| overheat-probe | 8 | 起始热 100000 mH，维修试探后超阈值 → repair_cannot_restore_safe_sale | 0 |
| t2-order | 30 | T2 自动修排序＋预测 | 21 / 21 / 6（5） |
| t2-current-income | 30 | 当 tick 收入计入自动修 | 0 |
| t2-commands | 80 | 8 条指令：暂停开/关、自动开/关、关机/开机成功；报修被拒（STATUS_CHANGED），取消被拒（NOT_REPAIRING） | 0 |
| two-field-fee-order | 12 | 两场按费用排序后急救 | 15 / 15 / 5（4） |
| night-solar-420 | 420 | waiting_for_existing_capacity ↔ selling，含 4 条指令 | 64980 / 64980 / 520（358） |
| solar-sweep t=700/719/720/721/760/900/1080/1300/1438/1439 | 各 3 | 夜间放 G2 后的等待窗口（最长 720） | 例：t720 为 2157 / 2157 / 720（2） |
| full-window | 12 | F02 研究场吸收全部出力，跑满 1440 仍无售电 → 急救 | 1440 / 1440 / 1440 |
| fail-tlimit | 3 | t = 2^53−4：“aid repair projection: t + 1 above 2^53 - 1” | 0 |
| fail-rp-overflow | 3 | rp = INT64_MAX：“aid repair projection: rp_uRP … above int64” | 0 |

大场景（与 ft05 profile 的 build() 相同构型，单独进程）：

| 场景 | 步数 | 结果 | candidate_ticks | ref / new_nocache / new_cache 预测步数 |
|---|---|---|---|---|
| large-bmid | 2 | 急救，设备 162 | 1044 | 5 / 5 / 5 |
| large-c | 1 | 跑满 1440 窗口后急救，设备 522 | 1914 | 1440 / 1440 / 1440 |
| large-d | 2 | waiting | 3852 | 719 / 719 / 360（1） |

## 运行结果

| label | 结果 | 检查 | 墙钟 s | 说明 |
|---|---|---|---|---|
| parse-equiv | PASS | — | 0.5 | --check-only |
| equiv-small | PASS | 184，0 失败 | 40.5 | 全部用例各通道 diff_steps = 0；ref_cache 也是 0 |
| equiv-small-repeat | PASS | 184，0 失败 | 45.2 | 新进程重跑。`compare-equiv-small-vs-repeat.json`：去掉计时字段后完全相同 |
| equiv-large-bmid | PASS | 5，0 失败 | 36.6 | |
| equiv-large-c | PASS | 6，0 失败 | 108.4 | |
| equiv-large-d | PASS | 6，0 失败 | 126.7 | |
| reg-ft04m | PASS | 258，0 失败 | 17.9 | 改后快照上的回归 |
| reg-ft04s | PASS | 176，0 失败 | 11.8 | Session 层回归 |
| reg-ft05 | PASS | 1028，0 失败 | 2.4 | V01/V02/V04 runner 回归 |

所有 stderr 为空，watchdog 均未触发。

## 耗时（单次样本，仅供参考，不作性能结论）

small 各通道合计 ms：

| 运行 | ref | new_nocache | new_cache | ref_cache |
|---|---|---|---|---|
| equiv-small | 21747 | 11983 | 2401 | 2506 |
| equiv-small-repeat | 23918 | 13053 | 2812 | 2957 |

- new_nocache 比 ref 少约 45%。这包含两部分：关缓存后不再建 key，以及 step 不再深拷贝＋merge。两者没有分开测。
- 大场景，每通道单次：

  | 场景 | ref ms | new_nocache ms | new_cache ms |
  |---|---|---|---|
  | large-bmid | 11473 | 13054 | 10643 |
  | large-c | 37822 | 32135 | 37273 |
  | large-d | 44500 | 41287 | 39660 |

  - 耗时主要花在候选试探（candidate_ticks 1044–3852），噪声大于差值。
- **观察：** large-c 跑满 1440 窗口仍无售电时，new_cache 每 tick 仍要为大世界建路径 key（JSON 序列化＋sha256），最终一条也不存。所以它与 ref 相近，比 new_nocache 慢约 5 s。这是“只存肯定后缀”的固有成本，本轮不改，留给 v2.1 评审（如增量 key、按场摘要）。

## 未做与限制

- 等价证据只覆盖上表的有限用例和构型，不是穷举证明。
- **未构造的边界：**
  - 首笔正售电恰在窗口第 1440 步（应计入）、第 1441 步（不计）：现有合法构型最远只达到 720 步才售电，另有跑满 1440 仍无售电。
  - 窗口中途遇到已有缓存条目：所有用例中 ref_cache 与 new_cache 的预测步数都相同，说明没有出现旧实现的中途命中。新实现从代码上不在中途查缓存。
  - 上述两项属于 V05/V09，未在本轮补齐。
- 只跑了 headless 模型层和 Session 层；没有 UI 帧预算或 Session.frame/main._process 的阻塞测量，也没有导出包。
- 没有做变异或反例对照（故意改坏产品代码，确认对照会失败）。
- 尚未做：结构性方案（等价类剪枝、分帧、重评触发）、设计 v2.1、V03、V05–V09。Q2/Q3/Q4/Q6 仍待统筹裁决。
