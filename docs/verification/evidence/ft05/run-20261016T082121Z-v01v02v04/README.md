# FT-05 ① 升级/CAS（V01）＋ ② 升级效果、维修/暂停/T2 自动（V02/V04）runner 运行证据

- 执行：Claude（claude-opus-5-5），会话 term_69db86ce-5450-4175-9ae7-400dc9a33cdb；2026-10-16。
- 依据：统筹回执“先做①升级/CAS（V01），再做②维修/暂停/T2 自动（V02/V04）”。
- **性质：执行者自测证据，不是验收结论。** 没有改产品代码（src/content/assets 均为 3dc7983 原样）。只改了 `tests/formal/ft05_runner.gd`。

## 输入与隔离

- 源快照：`git archive 3dc7983 -- project.godot formal_main.tscn src/formal content assets/formal tests/formal/ft05_runner.gd` → `source/`。
  - 选取范围与 Codex `run-20261016T023139Z` 相同，共 454 个文件，sha256 见 `fixed-input.json`。
  - 该范围相对 HEAD fe43076 的 diff 为空。
  - `source/` 不提交，可由上述命令复现。
- runner 覆盖：
  - 快照里的 `tests/formal/ft05_runner.gd` 换成工作树版本，`fixed-input.json` 的 `overlay` / `overlay_history` 记录了 committed sha 与每个覆盖版本的 sha。
  - v1 = `drivers/ft05_runner.gd`，v2 = `drivers/ft05_runner-v2.gd`（与提交的 runner 一致）。
- 贴图缓存：
  - 198 个 SVG 的 `.ctex/.md5` 只放进 `source/.godot/imported`，取自工作树 `.godot/imported`。
  - 只有 `.md5` 里的 source_md5 等于快照内 SVG 的 MD5 时才复制，见 `import-cache-binding.json`。
  - 没有复制 script cache。
  - 引擎 sha c7cccbf8… 与 Codex 运行时相同。
- 引擎与启动：
  - 引擎为真实路径 `product/energy-factory/.tools/godot-macos/Godot.app`（4.7.2.stable.official.ed1daf0bf）。
  - 经 FT-02 launch guard 启动（`drivers/launch_guard.py`，取自 3dc7983）。
  - 包装脚本：`drivers/ft05_v_run.py`，模式为 prepare / reoverlay / parse / run。
- 隔离：sandbox-exec，配置为 `home-and-default-protection.sb`。
  - 子进程读写真实 HOME 一律拒绝，例外只有本目录和只读引擎 app。
  - 快照内只允许写 .godot。
  - 两个默认档根禁止写入。
  - HOME canary：读、写均被拒，标记文件未变（`home-canary.json`）。
- 每次运行：
  - 前后都过进程门（`*-process-gate.json`、`after-*-process-gate.json`），均为 clear。
  - 默认档只比对元数据，均相同，不读内容。
  - 快照完整性（`*-input-integrity.json`）均未变。
  - watchdog：run 600s，parse 120s。
  - stderr 出现 `ERROR:` / `SCRIPT ERROR` 即判 STOP；run 还要求 `failures == 0`。

## 运行与停止记录

| label | runner | 结果 | 墙钟 s | 说明 |
|---|---|---|---|---|
| parse | v1 | **STOP** | 0.7 | runner 第 807 行多了一个 `]`，Parse Error，属 runner 自身错误。改正后用 `reoverlay` 生成 v2 |
| parse-v2 | v2 | PASS | 1.7 | --check-only |
| run-v2 | v2 | PASS | 4.1 | 1028 项检查，0 失败，stderr 为空 |
| run-v2-repeat | v2 | PASS | 2.5 | 新进程重跑：`records` 与全部 1028 项 `results` 都和 run-v2 逐项相同 |

## 覆盖内容（`run-v2/result.json`；`records.V01/V02/V04` 为逐例原始值）

### V01 升级/CAS（`upgrades()`，以及 sessions/ui 中的 V01 部分）

- 每个 kind 的逐级升级：
  - 价格只扣一次，只有 level 改变，邻格不变，field_rev 不变。
  - 不能跳级（L0→L2）。
  - 同一级的二次确认被拒（LEVEL_CHANGED），且不再扣费。
  - 升满后不能再升。
  - 拿 L1 的旧确认去升已到 L2 的设备，被拒。
  - 新建设备从 L0 开始。
  - 升级后的世界通过 validate。
- Session：
  - 同一个 L0 确认连续提交两次，只存一次（seq +1、+0），只扣一次费。
  - 重新打开后能读回结果。
  - 写入失败时世界冻结，重试后只扣一次费（`records.V01_session`）。
- UI 提示与过期确认：`records.V01_ui`。

### V02 升级效果（`effects()`）

对每一级 L0/L1/L2：经 `Commands.upgrade` 升级（只改 level），通过 validate；在副本上走一 tick，把实测值与按 `eco.rates` 推算的期望值逐项比较。

| 用例 | 观察项 |
|---|---|
| G1 | 出力、加热、磨损、售出 |
| C1 | c_cap / c_used / cooled / 剩余热 |
| S1 充电 | 存量 123000 → 充入 chg |
| S1 满容量 | 升级只放大容量，不补满；下一 tick 才按 chg 充 |
| S1 放电 | 发电机关闭时，售出 + 研究 = dis |
| U1 单台 | min(svc, 市场需求)。L1/L2 的服务能力已超过夜间住宅需求 66000，所以实测封顶在 66000 |
| U1 两台 | 按服务能力比例分配：33000/33000 → 38500/27500 → 44000/22000 |
| R1 | 负荷 = load，RP = load × eff；断电时 L2 也不产 RP |
| N2 | 出力 p0 > thr 时，c_up = b0 = thr，上游弃电 waste_up = p0 − thr |
| N4 | 需求 > thr 时，c_dist = load = a = sold = thr |
| G6 | 跨级时 carry_heat/carry_life 连续；出力 po 介于 0 和 rated 之间（受需求或通道限制），每级的 k 不同 |
| Session S1 | 满存量时升级：只存一次（seq +1），读回存量不变，在线 tick 按新容量充电 |

### V04 维修 / 暂停 / T2 自动（`maintenance()`、`pausing()`、`automatic_cases()`、`maintenance_session()`）

- 维修中途的指令（normal 5s / thermal 10s；每条指令只改自己那一列，不扣费、不退费，只有移动会让 field_rev +1）：

  | 维修 | 指令 | end_t 时 gen_on | end_t 时出力 |
  |---|---|---|---|
  | normal | 无 | 开 | rated |
  | normal | 关一次 | 关 | 0 |
  | normal | 关再开 | 开 | rated |
  | normal | 移动（仍邻 C1） | 开 | rated |
  | normal | 暂停场 | 开 | 0 |
  | thermal | 无 / 关一次 / 关再开 / 移动 | 关（热修完成强制关机） | 0 |

  - end_t 之前不出力、不完工；end_t 当 tick 完工，repaired 记录正确，寿命恢复（当 tick 出力时为满寿命 − 1000）。
  - 维修期间每 tick 照常冷却 3000 mH。
  - 出力为 0 的用例，再开机或取消暂停后，下一 tick 出 rated。
- 取消维修：
  - 不完工、不出力，已付费用不退。
  - 再次取消返回 NOT_REPAIRING。
  - 重新报修会再扣一次费，gen_on 保持关。
  - 重复报修返回 ALREADY_REPAIRING；对同一状态的开关返回 GEN_SAME；被拒的指令不改变世界。
- 暂停：
  - 暂停不改 field_rev 和设备；重复暂停返回 SWITCH_SAME。
  - 暂停中储能照常放电售电：p0=0，s_dis = 售出 = 12000，收入 600000 µC。
  - 残热：150000 mH 时被冷却 3000，过热磨损 10000，寿命归 0，变为 heat_broken，expired_t = k。
  - 低于阈值时只冷却，不磨损。
  - G6 不调度，carry 不变，寿命不变。
- T2 自动：
  - 开关：没有 T2-01 时拒绝（TECH_MISSING）；打开后 field_rev 不变；重复打开返回 SWITCH_SAME。
  - 排序为 expired_t → 场 → id：
    - 例子：id11（F01，t3）→ id9（F02，t3，id 更小但场在后）→ id10（F01，t5）；
    - 钱只够三份时，第 4 个 id12 跳过，不改它；
    - 立即再跑一遍不会重复开修。
  - 排除：heat_broken、关机、已在维修、暂停场、开关关闭、没有 T2-01。取消暂停或打开开关后能恢复，各扣一份费。
  - 当 tick 收入计入：
    - tick 前钱 = 费 − 收入，tick 后正好够，自动修并扣到 0；
    - 少 1 µC 则不修；
    - 两种情况都不触发急救，reason=selling。
  - 当 tick 到期当 tick 修：expired_t = k，end_t = k+1+5，在 t=6 完工，期间不会重复开修。
- Session：暂停 开/关、自动 开/关、关机、报修、取消、开机，共 8 条指令。
  - 每条只存一次（seq +1）。
  - 同样的指令再提交一次被拒（理由码分别为 SWITCH_SAME / GEN_SAME / ALREADY_REPAIRING / NOT_REPAIRING），不存档。
  - 重新打开后 coins/devices/fields 都能读回。
  - 报修费只扣一次，取消也不退。

## 未做与限制

- 只跑 headless 的模型层和 Session 层（UI 用 SubViewport 跑逻辑，不截图），不含导出包、窗口矩阵和真实在线时钟。
- 没有做变异或反例对照（故意改坏产品代码，确认这些检查会失败）。需要的话另开一轮，在独立快照里做。
- 期望值都由 `eco.rates` 和规则推算，与产品使用同一份内容数据；内容数据本身是否正确不在本轮范围内。
- 尚未做：V03、V05–V09、B 层等价项、设计 v2.1。Q2/Q3/Q4/Q6 仍待统筹裁决。
