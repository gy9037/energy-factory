# FT-05 剖析＋522 候选补测（无语义变更）

- 执行：Claude（claude-opus-5-5），会话 term_69db86ce-5450-4175-9ae7-400dc9a33cdb；2026-10-16。
- 依据：统筹回执“Q1 同意，先做①②和剖析/522 补测”（逐候选计时、watchdog 600s、四类用例、无语义变更先行；附常规 tick 实际影响评估）。
- **性质：测量证据，不是验收结论**。没有改产品代码。V09 正式计划（冷 20／热 100／新进程 3）**未执行**。

## 输入与隔离

- 源快照：`git archive 3dc7983 -- project.godot src/formal content` → `source/`（未提交，可由该命令复现）。
  - `fixed-input.json` 记有 56 个文件的 sha256。
  - 该范围相对 HEAD 13ae7e2 的 diff 为空。
  - 驱动只跑 model 层，headless 下不加载场景和贴图，所以不带 assets/tests。
- 引擎：真实路径 `product/energy-factory/.tools/godot-macos/Godot.app`（Godot 4.7.2.stable.official.ed1daf0bf）。
- 启动：经 FT-02 launch guard（`drivers/launch_guard.py`，取自 3dc7983:docs/ft02/ft02_launch_guard.py）。
- 隔离：sandbox-exec 配置为 `home-and-default-protection.sb`。
  - 子进程读写真 HOME 一律拒绝，只放开本目录和只读的引擎 app。
  - 快照内只允许写 .godot。
  - 两个默认档根（EnergyFactoryFormalF1/EnergyFactoryP4）禁止写入。
  - HOME 读写 canary 结果：`home-canary.json`，读写均被拒，标记文件未变。
- 每次运行：
  - 前后都过进程门，`*-process-gate.json` / `after-*-process-gate.json` 均为 clear。
  - 门的匹配式为 `/Contents/MacOS/(Godot|Energy)|EF-P5-TEST`。
  - 默认档只比对元数据（`*-default-comparison.json`，均相同），不读内容。
  - 快照和驱动做完整性校验（`*-input-integrity.json`，均未变）。
  - watchdog 600s（parse 用 120s），写进 `*-argv.json`。
  - stderr 出现 `ERROR:` 或 `SCRIPT ERROR` 即判为 STOP。
- 驱动：
  - `drivers/ft05_profile.gd`：v1 sha 060af33a…，v2 sha 24097a98…。
  - `drivers/ft05_profile_run.py`：包装脚本。
  - `drivers/ft05_profile_summary.py`：生成 `cost-table.json`。
  - 剖析类 `ProfStep` 只对 `repair_probe` / `future_sale` 外包计时，实际工作由 `super()` 完成。
  - 自身记录和进度保存的开销单列在 `instrumentation_overhead_us`，为 6–188ms。

## 运行与停止记录

| run | 结果 | 墙钟 s | 备注 |
|---|---|---|---|
| parse / parse-v2 | PASS | 0.9 / 1.2 | --check-only |
| regular / regular-solar | PASS | 3.9 / 4.7 | 驱动 v1（未用 ProfStep） |
| a | **STOP** | 175 | 数据完整，all_ok=true。退出时报 `ERROR: 1 resources still in use`，原因是驱动 v1 的 prof→lambda→prof 引用环，不是产品问题。v2 断开引用环后重跑为 a-v2 |
| a-v2 / bmid-v2 / blate-v2 / c-v2 / d-v2 / replica-v2 | PASS | 151 / 14 / 59 / 133 / 335 / 249 | 驱动 v2 |

## 夹具

- 全部是显式的全科技、付费地数据夹具，不是自然进程。每个夹具都先过 World.validate。
- 共同设置：6 场全扩建；每场 N1–N4、U1 各一台（L2）；8 台 R1（L2），研究优先；`coins=0`，`t=1080`（午夜，第 361 个未来 tick 才有日照）；剩余格子用 G1 填满（normal_expired），再用 U1 填满。

| 场景 | 类别 | 设置 |
|---|---|---|
| a | (a) 全不合格 | 全部研究优先，G1 热 100000，F01 有一台健康 G2 |
| bmid / blate | (b) 合格位置在中位 / 末位 | 售电场为 F03 / F06（售电优先），该场 G1 热 0 |
| c | (c) 合格，但 1440 tick 内都不售电 | 同 blate，另在研究场 F01 放一台健康 G2 |
| d | (d) 合格，预测命中 | 同 blate，另在售电场放一台健康 G2；第 361 tick 售电，之后走热缓存 |
| replica | Codex densefull 原样 | 3dc7983 下 ft05_cost.gd 的 densefull 原样重建：N=783，522 候选，F01 带 G6 |
| regular | 常规 tick，售电 | 6 场各 4×G1 + 4×C1 健康，t=360 |
| regular-solar | 常规 tick，夜间无候选 | 6 场各一台 G2，t=1080 |

## 成本表（`cost-table.json`）

N≈784。冷样本 3 个（1 个剖析 + 2 个普通），单位 ms。

| 场景 | 决策 | q（合格位置 k） | 探测 p50 / max | 探测合计 | 预测 tick / ms | assess 冷 min / p50 / max | 热 / 下一 tick |
|---|---|---|---|---|---|---|---|
| a-v2 | repair_cannot_restore_safe_sale | 522（无） | 47.7 / 130 | 25 769 | — | 25 886 / 29 362 / 29 592 | 卡住 step：35 070、29 260 |
| a（v1） | 同上 | 522（无） | 67.8 / 411 | 38 854 | — | 35 284 / 39 060 / 42 512 | 卡住 step：28 383、28 697 |
| bmid-v2 | 急救 id 162 | 87（87） | 49.8 / 92 | 4 468 | 0（源剪枝）/ 2.6 | 4 269 / 4 324 / 4 492 | — |
| blate-v2 | 急救 id 521 | 321（321） | 64.9 / 259 | 22 288 | 0（源剪枝）/ 2.4 | 15 973 / 18 519 / 22 390 | — |
| c-v2 | 急救 id 522 | 319（319） | 50.3 / 128 | 17 045 | 1440 / 25 624 | 42 742 / 43 534 / 46 165 | — |
| d-v2 | waiting_for_existing_capacity | 321（321） | 52.9 / 142 | 18 837 | 361 / 5 296（售电，缓存 361 键） | 23 477 / 24 209 / 27 578 | 热×10：17 724 / 20 455 / 23 188（每次命中 1 键）；下一 tick×3：19 320、19 153、20 819（缓存命中，预测 0 tick） |
| replica-v2 | 急救 id 14（G6） | 522（522） | 48.3 / 134 | 26 791 | 1440 / 29 840 | 49 674 / 55 927 / 56 809 | 卡住 step：56 652（发急救）；28 726（q=521，repair_cannot_restore_safe_sale） |

各场景的决策在全部 assess 样本中一致，世界在 assess 前后未变（payload_text 相同）。

### 单项成本（N≈784，中位，ms）

| 项目 | 耗时 ms |
|---|---|
| 深拷贝 | 1.7–2.6 |
| forecast_key | 5.7–9.1 |
| payload_text | 4.7–6.8 |
| validate | 9.9–14.9 |
| Tick.step | 7.0–10.0 |
| automatic | 0.5–0.8 |

a（v1）的 Tick.step 为 11.6、探测 p50 为 67.8，同一夹具在 v2 中为 7.0 和 47.7。同机前后相差约 1.4 倍，判断是本机后台负载波动。**本表只代表量级，不是 V09 统计。**

## 结论（测量事实 → 判断）

1. **主耗时是修复探测，不是预测。**
   - 每个探测 = 1 次深拷贝 + 6 ×（Tick.step + automatic），在 N≈784 时约 45–65ms，总耗时随合格位置 k 线性增长。
   - d 场景下，热缓存命中后 assess 仍要 17.7–23.2s：探测没有缓存，缓存只省掉了预测那 5.3s。
2. **卡住态是“每 tick 重复”的成本。**
   - 在 a-v2 与 replica 的发急救后，每个在线 tick 需要 28–35s。
   - 在线 tick 每秒一次，这意味着主线程会冻结几十秒，时钟也跟不上。
3. **冷算最坏情况**：replica 即 Codex 未测完的 522 候选夹具，现已测完：50–57s，其中 522 个探测约 27s，1440 tick 预测约 30s。
4. **行为等价降常数（B 层）的上限估算**：
   - 入口只建一次键，可省预测的约 30%：c 场景 25.6s 降到约 17–18s。
   - 探测免掉一次深拷贝，约省 4%。
   - **两者都压不进单帧，也解决不了卡住态的问题。**
5. **要明显变快，需要结构或剪枝层面的改动，须先评审，本轮未做。**
   - 例如候选等价类：同一场内 kind、level、heat、寿命等状态全同的候选，结论应该一样。a、blate、d 场景的候选都集中在 ≤6 个等价类里。这必须先证明“设备 id 和位置不影响 6 tick 投影结果”（apportion 的 key 顺序、研究完成导致的跨场耦合等），再做参考比对。
   - 也包括 v2.1 的分帧决断，以及“触发条件变化才重评”（Q3，属于合同改动）。

## 常规 tick 实际影响（M2 预算参考）

| N≈1800 的 20 个连续 tick | 旧路径：dup + Tick.step | 新路径：dup + OperatingStep.step | 增量 p50 / max |
|---|---|---|---|
| regular（售电，assess 在 `selling` 处返回） | p50 15.1 / max 28.7 | p50 17.7 / max 22.1 | +3.1 / +6.0 |
| regular-solar（夜间收入 0，`no_normal_sale_candidate`） | p50 11.5 / max 28.8 | p50 16.2 / max 23.6 | +3.6 / +9.5 |

- 两条路径得到的世界逐 tick 完全相同（same_world_as_plain_tick=true），且都通过 validate。
- **FT-05 对常态 tick 的增量**在 N≈1800 时约 +3–4ms（p50）。增量来源：
  - OperatingStep.step 内部又做了一次整世界深拷贝，而 Session 已经传入副本，这次拷贝是多余的；
  - automatic 扫描；
  - assess 扫描。
  - 去掉多余的拷贝属于 B 层等价项，待参考比对。
- **已有成本（FT-04 带入，不是 FT-05 造成的）**：
  - 在 N≈1800 时，旧路径本身 p50 就有 11.5–15.1ms。
  - 每 15 tick 或有事件时的保存点，还要加 validate（约 20ms）、payload（约 13ms）和 Store I/O（本轮未测）。
  - 这个规模下，常态 tick 不靠 FT-05 也已接近或超过 16.7ms 一帧。
- **恢复路径**：收入≤0，且有过期的普通发电机，且钱不够修。此时每个 tick 的成本为 k × 探测（N≈784 时每个 45–65ms），冷算再加最多 1440 tick 的预测。即使 k=1，也有约 50ms 卡顿。
- 小场规模（N=7）参考 Codex E：冷 105ms，热 1.4ms。M2 两重点场的实际 N 还需 PM 给出；Tick.step 大致随 N 线性增长，有了 N 就可以推算。

## 未做 / 限制

- 含 Store I/O 的真实 Session 在线 tick 本轮没测。这里只在进程内测了 dup、validate、payload_text。
- V09 正式重复计划（冷 20／热 100／新进程 3，按 P0–P5 路径分组）未执行，需等帧预算（Q2）定下。
- 单机测量，后台负载不受控，前后相差约 1.4 倍。
- `source/` 不提交，可用 `git archive 3dc7983 -- project.godot src/formal content` 复现，文件哈希见 fixed-input.json。
