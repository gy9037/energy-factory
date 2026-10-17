# FT05 S2 等价证明稿（S2-a 优先；供统筹与 PM 审，未实施）

2026-10-17。对应 `docs/FT05-IR-02-disposition.md` §4 S2 与 P-4。

- 本稿只给证明和方案，**不改产品代码**，也不是验收结论。
- 证明针对 HEAD `ea8d75b` 上的模型代码。`730c2bf..ea8d75b` 在 `src/formal/model`、`src/formal/session`、`src/formal/content` 下没有任何差异，所以 IR-02 的行号仍然适用。
- 依赖文件的 blob（`git rev-parse --short=10 HEAD:<path>`）：

  | 文件 | blob |
  |---|---|
  | tick.gd | 5cf58d8197 |
  | operating_step.gd | 57061c1ff0 |
  | flow.gd | f831b97408 |
  | thermal.gd | 717ef41067 |
  | commands.gd | 7879400b54 |
  | world.gd | 95ba05af30 |
  | tech.gd | 8f1cf37f00 |
  | content/catalog.gd | e5b87b947f |

  `buildings.json` 的 sha256 以 `d074de16` 开头，与 `catalog.gd:13` 的锁定值相同。
- 上表任何一个文件改动后，本证明都要重审。

## 0. 结论摘要

1. **原来担心的“金币 → automatic → 本场”耦合，在 6 tick 窗口内看不到。**
   - 探测期间，automatic 最早在第一个探测 tick（τ = 0）之后开修，这时 `end_t ≥ k0+6`。
   - 窗口里最后一个 tick 的时刻是 `k0+5`，所以这些维修在窗口内都不会完成。
   - 维修完成之前，维修记录不影响产出、热或断言（引理 L2、L3）。
   - 前提是内容里所有发电机的 `normal_duration_s ≥ 5`。内容 1.0.0 中 G1–G6 都是 5。这个前提是紧的，见反例 K1。
2. **研究进度和市场价格不构成耦合。**
   - `researched` 只在命令里写（`tech.gd:36`）。
   - 价格和需求是按相位、按场的静态表。
3. **剩下的跨场通道只有“整 tick 故障屏障”。**
   - 内容包括：他场断言失败，以及金币/RP 合计的 int64 检查和 t 上界。
   - 这些通道不靠证明排除，而是做成**守卫 + 回退**：快路径一旦看到任何错误，或任何守卫不满足，就对该候选调用现行 `repair_probe` 本身。
   - 因此在所有输入上，`assess` 的返回值逐字节相同，包括错误文本。
4. **前 5 个探测 tick（τ = 0..4）与候选无关（引理 L4）。**
   - 假设维修 `end_t = k0+5`，到第 6 个 tick（τ = 5）才完成。
   - 所以每次 `assess` 只需要跑一次逐场基线（6 tick × 全世界），每个候选只需再跑 **1 个 tick × 本场**。
   - 每个候选的边际成本因此低于合同 §6:348 的估算（“每个候选 6 tick × 单场规模”）。另有每次 assess 一份固定成本：基线约等于一个现行探测。
5. **成本是读码估算，未实测。**
   - V09 a 夹具有 522 个候选，全部探测。现行约 26.6 s。
   - S2-a 基本型约 6 s；带共享前缀的 S2-a+ 约 1.0 s。
   - 能否稳定低于 1 s（P-5）要实测；不够时由 S2-b 再降。
   - 预测项（`future_sale`）不在 S2-a 范围内，见 §8。

## 1. 记号

| 记号 | 含义 |
|---|---|
| W | `assess` 被调用时的世界。本 step 的 tick 已提交，automatic 已执行（`operating_step.gd:22–31`） |
| k0 | W.t |
| X、F、fee_X | 候选发电机、它所在的场、它的当前正常维修费（`Commands.repair_quote`） |
| P(X) | 现行 `repair_probe(cat, eco, W, X.id)`（`operating_step.gd:138–156`），称为“整世界探测” |
| 窗口 | P(X) 的 6 个 tick，τ = 0..5，开始时刻 k0+τ |
| c_p | 探测起始金币，`max(0, have − fee_X·10^6)`（`:145`） |
| r0 | W.rp_uRP |
| W\|f | 场 f 的限制世界：`{t: k0, coins_uC: "0", rp_uRP: "0", researched: W.researched, fields: [f 的记录], devices: f 的设备行}`。设备行是深拷贝，按 W.devices 原顺序过滤 |

P(X) 的语义（读码）：

1. 深拷贝 W；
2. 金币置为 c_p，并设 `X.repair = {normal, end_t: k0+5, paid_C: fee_X}`；
3. 执行 6 次（`Tick.step`；`automatic`）。任何一次 `Tick.step` 返回 ok=false，P(X) 就返回 `{ok:false, error:"aid repair projection: "+str(errors)}`；
4. 否则 `eligible` = 第 6 个 tick 报告里 F 的 `income_uC > 0`，并且 X 的 `heat_mH ≤ 100000`。

## 2. 从代码读出的事实

- **E1 Tick 的全局读写**
  - `Tick.step`（`tick.gd:30–109`）读世界级字段的位置只有：
    - `t`：相位（`:32`）和 t 上界（`:42`）；
    - `coins_uC`、`rp_uRP`：只用于开头的规范检查（`:38–41`）、合计的 int64 检查（`:92–95`）和最后的写回（`:105–106`）；
    - `researched`：`rates`（`:44`）；
    - `fields`：遍历；
    - `devices`：按场分组。
  - 每个场的代码块（`:53–89`）只读 `k`、`ph`、`rates`、该场记录 `fr` 和 `by_field[fr.id]`。
  - 它只写本场的设备：`staged` 和 `stock` 以设备 id 为键。`world.gd:213–221` 保证 id 严格升序，所以 id 唯一，不会串场。
  - 收入和 RP 只是加总（`:87–88`）。
  - 未启用的场整块跳过（`:54`）。
- **E2 Flow**
  - `Flow.gather` 的价格是 `eco.phases[ph].price_mC`，需求是 `eco.demand_mE[fid][ph]`（`flow.gd:69`）。两者都是加载时算好的静态表（`econ.gd:26–27`）。
  - 发电判据是 `gen_on and status == "ok" and repair == null and not paused`（`:76`）。
  - `route`、`check` 只用本场的 g 和 o（`:113–231`）。
- **E3 热**
  - `_heat`（`tick.gd:131–200`）、`Thermal.adjacency(cat, gens, cools)` 和 `Thermal.share` 只用本场的发电机和冷却器。
  - `Thermal.g6` 不读维修记录；`out = 0` 时什么也不改（`thermal.gd` g6 头注释和 `if out == 0: return r`）。
- **E4 维修记录的读者**
  - tick 中只有两处读 `repair`：`_finish_repair`（`tick.gd:114–126`，只在 `end_t ≤ k` 时动作）和 `flow.gd:76`。
  - status 只在两处改变：`:119`（维修完成 → ok），以及 `:189–191`（仅当 status == ok 且寿命为 0 时转为耗尽）。
- **E5 研究与市场**
  - `researched` 只在 `tech.gd:36` 写入，那是研究命令。tick、automatic 和 assess 都不写它。
  - 没有动态市场：销量只受本场的 `class_req ≤ demand` 限制（`flow.gd:122`、`:216`）。
- **E6 automatic**（`operating_step.gd:61–80`）
  - 候选只能是 `status == "normal_expired"` 且 `repair == null` 的发电机。
  - 它只写 `coins_uC`（用 `Dec.fmt`）和 `repair = {normal, end_t: t + dur_s}`。
  - `dur_s` 取自 `catalog.repair_duration_s`（`commands.gd:209–212`、`catalog.gd:188–189`）。
  - 内容 1.0.0 中 G1–G6 的 `normal_duration_s` 都是 5，`thermal_duration_s` 都是 10。
- **E7 assess 的前提**（`:94–96`、`:114`）
  - 候选满足 `normal_expired`、`repair == null`、`gen_on`，所在场已启用且未暂停。
  - 只有当 `coins < fee(最贵候选)·10^6` 时才进入探测。因此 `c_p < fee_max·10^6`。内容 1.0.0 的 fee_max = ⌈600 × 3/2⌉ = 900 C。
- **E8 Dec**
  - 对任意 int，`Dec.parse(Dec.fmt(v))` 的结果是 ok（`dec.gd:13–28`）。

## 3. 跨场耦合通道

逐一对应 IR-02 S2-a 的证明义务：“共享金币和 automatic 的跨场先后顺序、研究进度、市场价格”。

| # | 通道 | 代码位置 | 处理方式 | 依据 |
|---|---|---|---|---|
| 1 | 他场收入 → 共享金币 → automatic 给本场开修 → 本场产出和热 | `:76–78` | 窗口内不可见 | L3 |
| 2 | automatic 的跨场排序（他场 expired_t 更早，先花钱） | `:69–72` | 同上，只改变维修记录和金币 | L3 |
| 3 | 假设救助扣款改变金币 | `:145` | 只经 automatic 起作用，同 1 | L3 |
| 4 | 研究进度 | `tech.gd:36` | 窗口内是常量（无命令） | E5 |
| 5 | 市场价格和需求 | `flow.gd:69` | 只取决于相位和本场的静态表 | E2、E5 |
| 6 | 相位 | `econ.gd:267` | 两边的 t 轨迹相同 | E1 |
| 7 | stock/staged 以 id 为键 | `tick.gd:50–51`、`:98–104` | id 唯一，不串场 | E1 |
| 8 | 冷却邻接 | `tick.gd:177` | 只在本场内 | E3 |
| 9 | 合计 int64 检查（金币、RP） | `tick.gd:92–95` | 精确守卫，不满足就回退 | L5 |
| 10 | 规范检查、t 上界 | `tick.gd:38–43` | 守卫，不满足就回退 | L5 |
| 11 | 整 tick 故障屏障（任一场断言失败，整 tick 不提交） | `tick.gd:96` | 基线检测，有错就回退 | L5 |

## 4. 引理

**L1（逐场独立）**
- 命题：设世界 V 的某个 tick 中所有场都没有错误、全局检查也都通过。那么这个 tick 中，场 f 的 g、o、th、errors 以及 f 的设备行新值，只取决于 (k, researched, f 的记录, f 的设备行)。
- 推论：在 V|f 上调用同一个 `Tick.step`，f 的结果相同。
- 证明：由 E1–E3。场块不读金币和 RP，不读他场的行，写入的键也不相交。
- 限制世界的金币和 RP 都从 "0" 开始，所以 6 tick 内它自己的合计检查实际上不会触发。即使触发，也只是报错，导致回退（§6），不影响正确性。

**L2（维修完成前，维修记录是惰性的）**
- 命题：设发电机在 tick k 开始时 status ≠ "ok"，并且 repair == null 或 repair.end_t > k。那么这个 tick 中，repair 的取值不影响任何输出、热、寿命、status 或断言；tick 结束后 status 仍 ≠ "ok"。
- 证明：
  - `_finish_repair` 在 `:116` 直接返回；
  - `flow.gd:76` 中 status ≠ ok，所以 on = false，与 repair 无关；
  - `_heat` 和 `g6` 不读 repair；
  - 写回只是原样复制 repair（`:103–104`）；
  - 由 E4，status 只会在完成维修时，或在 status == ok 时改变，这里两者都不成立。

**L3（automatic 在窗口内不可见）**
- 前提：所有发电机种类的 `normal_duration_s ≥ 5`。
- 命题：去掉 P(X) 中的 6 次 automatic，得到 P°(X)。P(X) 与 P°(X) 在窗口内只有三处差别：金币值；若干台 `end_t ≥ k0+6` 的维修记录；金币 int64 检查的输入。每个 τ 的逐场结果（g、o、th、errors）以及除 repair 外的全部设备列都相同。
- 证明（对 τ 归纳）：
  - 第 j 次 automatic（j = 0..5）在 tick k0+j 之后执行，此时 t = k0+j+1。它开出的维修 `end_t = k0+j+1+dur_s ≥ k0+6`。
  - 开修对象的 status 是 normal_expired（E6）。由 L2，这些设备在 τ ≤ 5 内保持惰性。
  - 场块不读金币（E1）。
  - 第 6 次 automatic 在最后一个 tick 之后执行。automatic 只写金币和维修记录，不改热，也不改报告；X 此时已是 ok，本来也不是候选。所以它不影响判定。
  - 金币检查的差别交给 L5。

**L4（假设维修在第 6 个 tick 之前是惰性的）**
- 命题：P°(X) 的前 5 个 tick（τ = 0..4）中，F 的结果与“同样的世界、但 X.repair = null”逐 tick 相同，也就与候选无关。
- 证明：
  - X 开始时是 normal_expired（E7），而 `end_t = k0+5 > k0+τ`（τ ≤ 4），由 L2 直接得出。
  - 第 5 个 tick（时刻 k0+5）中 `_finish_repair` 生效：X 变为 ok，寿命恢复满值，gen_on 保留，于是 X 开始发电。
  - 这与合同 §6:331 的“5 个维修 tick → 维修到期后首个发电 tick”一致。

**L5（全局检查与故障屏障的守卫）**
- 设：
  - 基线中，所有场在 τ = 0..4 都无错，F 以外的场在 τ = 5 也无错；
  - 候选尾 tick（§6）无错；
  - 并且满足以下守卫：
    - **G-t**：k0+5 < 2^53−1；
    - **G-r**：`Dec.parse(r0)` ok 且 r0 ≥ 0；
    - **G-c**：c_p + ΣI ≤ INT64_MAX，其中 ΣI 是 6 个 tick 全部场的收入总和；
    - **G-R**：r0 + ΣR ≤ INT64_MAX，其中 ΣR 是 6 个 tick 全部场的 RP 总和。
- 命题：P(X) 的 6 个 tick 全部提交，P(X).ok = true。
- 证明（对 τ 归纳）：
  - 由 L1、L3、L4，各场在 P(X) 中的 errors 与基线或候选尾 tick 中的相同，都为空。
  - t 上界由 G-t 保证。
  - 规范检查：c_p 由 `Dec.fmt` 产生，之后的金币和 RP 也都由 `Dec.fmt` 写入（E8），r0 由 G-r 保证。各场 RP ≥ 0 由 `Flow.check` 保证。
  - 合计检查：
    - P(X) 中 tick τ 开始时的金币不超过 `c_p + Σ_{τ'<τ} 全场收入`，因为 automatic 只扣钱；所以检查不触发是由 G-c 保证的。
    - RP 在探测内没有支出，检查条件是精确的，由 G-R 保证。
  - 求和时用 `x > MAX − y` 的形式比较，避免溢出。

**定理**
- 定义 fast(X)（§6）。它返回判定 v，或者返回“回退”。
- 若返回 v，则 P(X) = `{ok: true, eligible: v}`。
- 若返回“回退”，`assess` 就直接调用 P(X)。
- 因此在所有输入上，改造后的 `assess` 与现行版本相同：探测顺序相同，停止点相同，返回值相同，错误文本也相同。由此 `step` 的世界和报告也逐字节相同。
- 证明：
  - 由 L5，P(X).ok = true。
  - P(X) 的判定读的是第 6 个 tick 中 F 的收入和 X 的末热。由 L3、L4，这两个值等于候选尾 tick 的结果。
  - 唯一可观察的差别是剖析计数器 `candidate_ticks`，见 Q1。

## 5. 反例与必要性

| # | 构造 | 后果 | 说明 |
|---|---|---|---|
| K1 | `normal_duration_s = 4`（只在测试中改内存里的 catalog） | 他场在窗口内开始售电，金币够了；automatic 在第 0 个 tick 后给 F 的另一台 Y 开修，`end_t = k0+5`，第 5 个 tick 完成，Y 一起发电。F 的收入可能变化；有冷却器共享时，X 的冷却份额也会变 | L3 的前提是紧的。实现必须在 dur < 5 时整体回退 |
| K2 | 他场在窗口第 j 个 tick 断言失败（测试直接构造、不经 validate 的世界） | P(X).ok = false，`step` 失败；只推演本场的朴素做法会给出 ok = true | 必须有基线 + 回退 |
| K3 | r0 = INT64_MAX − 小量，他场研究优先 | P(X) 在第 j 个 tick 报 RP 合计超 int64；只计本场 RP 时可能不报 | 需要 G-R |
| K4 | k0 = 2^53−1 − 3 | P(X) 在 τ = 3 报 t 上界 | 需要 G-t。限制世界也会报这个错，同样会回退 |
| K5 | 金币合计超 int64 | 内容 1.0.0 下不可达：c_p < 9×10^8，全世界每 tick 收入上界 ≈ 11040 E/s × 1.3 × 0.08 C/E ≈ 1.15×10^9 µC，6 tick 合计远小于 9.2×10^18 | 仍按 G-c 精确计算，代价很小 |
| — | “他场收入 → 本场自动维修 → 本场热和产出” | 代码里这条通道确实存在，但 dur ≥ 5 时落在窗口之外 | 不是反例。§7 C-auto 要构造它，并验证结果相等 |

## 6. 方案（伪代码，不是实现）

`assess` 在探测循环之前保持不变。第一次需要探测时，惰性构建基线：

```
baseline(W):                          # 每次 assess 最多一次
  for f in W.fields (enabled, 原顺序):
    V = W|f
    for τ in 0..5:
      if τ == 5: S5[f] = V.duplicate(true)       # t = k0+5 时的快照
      r = Tick.step(cat, eco, V)                  # 同一个 tick 函数
      inc[f][τ] = r.income_uC; rp[f][τ] = r.rp_uRP; err[f][τ] = not r.ok
      if not r.ok: break

fast(X):                               # F = X.field
  if min normal_duration_s < 5 or not G-t or not G-r: return FALLBACK
  if any err[f][τ] for τ ≤ 4, or err[f][5] for f ≠ F: return FALLBACK
  V = S5[F].duplicate(true)
  V.X.repair = {normal, end_t: k0+5, paid_C: fee_X}
  r = Tick.step(cat, eco, V); if not r.ok: return FALLBACK
  ΣI = Σ_{τ≤4, f} inc + Σ_{f≠F} inc[f][5] + r.income_uC   (ΣR 同理)
  if not G-c(c_p, ΣI) or not G-R(r0, ΣR): return FALLBACK
  return r.income_uC > 0 and V.X.heat_mH <= 100000

探测循环（:118–123）把 repair_probe(d) 换成：
  v = fast(d); test = repair_probe(d) if v == FALLBACK else {ok: true, eligible: v}
```

- **不变的部分**：
  - 候选集合与排序（§6:340）；
  - “找到第一个合格候选就停”；
  - 不跳过任何候选，不缩小窗口；
  - 现行 `repair_probe` 原样保留，既作参考，也作回退；
  - 所有推演都在深拷贝上进行，W 不被修改（§6:338）。
- **automatic**：快路径不调用它（L3 证明它在窗口内不可见），回退路径照常调用。这一点与 §6:334 的字面写法不同，见 Q2。
- **与 S1 的衔接**：在作业里，基线可以拆成至多 6 × F 个“单场 tick”子步，每个候选尾 tick 也是一个子步。这比 IR-02 S1 设想的“一个整世界 `Tick.step`”粒度更细。
- **S2-a 基本型**（不用 L4）：每个候选在 W\|F 上跑 6 个 tick。基线仍然需要，用于 L5。证明除 L4 外全部相同。

## 7. 测试义务（实现阶段）

- **T1 逐候选差分**：在 V05、V09 全部夹具的每一次 `assess` 中，对**每一个**候选（不只是第一个合格者之前的）分别求 fast(X) 和 P(X)。
  - 不回退的必须相等。
  - 记录回退次数，预期为 0。
- **T2 整步对照**：
  - 改造版与同步参考的世界和报告逐字节相同；
  - 与无缓存、无剪枝参考 `tests/formal/ft05_ref_noprune_step.gd` 对照时，沿用 V05 的口径。
  - 参考的 `last_probes` 为每个探测记录 `sale_uC_per_tick`（F 的 6 个 tick 收入）、`heat_mH` 和 `status`（`:122–123`）。快路径按 `[inc[F][0..4], 尾 tick 收入]` 重建同口径的记录，三项都要相同。前 5 项来自基线，依据是 L4。
- **T3 构造的耦合夹具**：每个夹具都要同时满足 P(X) 与 fast 相等，或者 fast 回退。
  - **C-auto**：研究了 T2-01，F 开启 auto_maint，窗口内他场开始有收入（已有维修在 k0+1 完成，或电池放电，或跨相位），让共享金币被 automatic 花掉；
  - **C-order**：他场有 expired_t 更早的设备先花钱；
  - **C-phase**：窗口跨越相位边界；
  - **C-cool**：F 内 X 与其他发电机共享冷却器，X 的末热分别取 100000 和 100001；
  - **C-G6**：X 是 G6，带 carry；
  - **C-pre**：F 内和他场都有已在进行的正常或热维修，在窗口内完成；
  - **C-mix**：他场暂停或停用；候选跨场分布，并且维修费相同、靠场地顺序决定先后。
- **T4 守卫与回退夹具**：结果必须与 P(X) 逐字节相同，包括错误文本。
  - K2，j 取 0、3、5；
  - F 本场在 τ ≤ 4 断言失败；
  - K3，j 取 0、5；
  - K4；
  - G-c 守卫函数做单元测试（内容 1.0.0 下不可达）。
- **T5 反向对照**（证明测试能发现问题）：
  - (a) 在内存中把 dur 改为 4，去掉 dur 守卫的快路径应在 C-auto 上与 P(X) 不同，加上守卫后应回退；
  - (b) 去掉基线，K2、K3 应出现差异。
- **T6 不写真实状态**：`assess` 前后 W 的规范 JSON sha256 相同，存储写入计数为 0（§6:338）。
- **T7 成本**：按 IR-02 §7 的口径测冷、热和新进程，分别报告基线、每候选、回退的次数和耗时。

## 8. 成本（读码估算，未测）

| | 现行 | S2-a 基本型 | S2-a+（共享前缀） |
|---|---|---|---|
| 每次 assess 的固定成本 | 0 | 6·T(N) | 6·T(N) + copy(N) |
| 每个候选 | dup(N) + 6·(T(N)+auto(N)) | copy(\|F\|) + 6·T(\|F\|) | copy(\|F\|) + T(\|F\|) |

**系数**
- 取自 V09：一个探测 50–53 ms（N 784），即每设备每 tick 约 10.8 µs（含 automatic 和拷贝的摊销）。
- 基线约等于一个现行探测，约 50 ms。

**V09 a 夹具**（全部 522 个候选都会被探测，最终 `repair_cannot_restore_safe_sale`）
- 候选数等于各场的 G1 数：F01–F06 分别为 27、57、66、66、102、204。
- 各场设备数分别为 62、87、105、109、145、276。
- Σ_X |F_X| = 91 851，即现行 522 × 784 的 22.4 %。

| | 估算 |
|---|---|
| 现行 | ≈ 522 × 51 ms ≈ 26.6 s（与 V09 的量级一致） |
| S2-a 基本型 | ≈ 0.05 + 6 × 0.99 ≈ 6.0 s |
| S2-a+ | ≈ 0.05 + 0.99 ≈ 1.0 s |

**V09 d 夹具**（q = 321）
- 热查：S2-a+ 的上界在所有候选都落在 F06 时取到，约 0.05 + 321 × 276 × 10.8 µs ≈ 1.0 s。
- 冷查：仍要加上预测，约 360 × 14.7 ms ≈ 5.3 s。

**不覆盖的部分**
- `future_sale`（最多 1440 tick 的整世界预测）。
- 这一项不能按场分解：维修在 1440 tick 内会完成，金币会跨场起作用（L3 的前提不成立）。
- 卡住的稳态由入口缓存吃掉（V09 d 的热查就是只剩探测），所以 P-5 主要看热查。冷查的第一次判定靠 S1 分帧。冷查是否也要求低于 1 s，需要另行裁定（Q6）。

## 9. S2-b / S2-c 简注

- **S2-b 候选等价类**（建在 S2-a+ 之上）：
  - 判定只取决于 S5_F 和 X。
  - F 的收入只依赖场内合计：X 的额定输出加到 p0（G6 加到 gas_rated）。`route` 的收入只用合计和类请求，与发电机 id 无关。
  - 如果 X 没有冷却接触，那么 `cooled_X = 0`，`heat_X = min(h5 + heat(kind, level), 10^6)`。
  - 候选键可以取：(F, kind, level, S5 中的 heat_mH, G6 的 carry, 冷却接触集为空)。有接触的候选单独探测。
  - 尚需证明：同一类内交换候选时，`Flow.check` 和 `Thermal` 的断言结果也不变。或者每类只算代表，其余照常回退。
  - V09 的夹具里没有冷却器，类数应当很少；但自然游戏中有冷却器。
- **S2-c 跨 tick 缓存**：
  - 需要先证明平移不变性：把 t、expired_t、end_t 按 t 归一化。
  - 在 S2-a+ 之下，每次 assess 都要重跑基线，S2-c 的收益只剩下尾 tick。
  - 建议在实测证明有必要之前不做。

## 10. 请统筹 / PM 裁定

- **Q1 等价口径**：“`assess` 和 `step` 的返回值、世界与报告逐字节相同”，是否接受？剖析计数器会变化：建议 `candidate_ticks` 只统计回退时的整世界探测 tick，另加 `baseline_ticks`、`fast_probes`、`fallback_probes`。V09 的取证脚本要相应调整。
- **Q2 §6:334 的字面要求**：合同写的是 dry run 中 automatic “照常执行”。快路径没有执行 automatic，但证明了它对判定没有影响；回退路径照常执行。这算同一语义的实现，还是需要给合同加一条澄清（不改语义）？
- **Q3 内容前提 `normal_duration_s ≥ 5`**：
  - 建议做成运行时判断：不满足时快路径整体回退，不让加载失败。
  - 另一种做法是写进内容校验规则。
- **Q4 实施范围**：建议直接做 S2-a+。它与基本型的证明只差 L4。
- **Q5**：由谁做独立审查（P-4）。
- **Q6**：实测后 a 类如果仍 ≥ 1 s，是否启动 S2-b？冷查中的预测项是否也要适用 < 1 s？
