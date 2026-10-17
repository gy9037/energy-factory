# FT-07 S3：严格日志、签发 / 收据 / 状态 / 提交与 pending 重试（C 组）

- **执行：** Claude（claude-opus-5-5），会话 term_69db86ce-5450-4175-9ae7-400dc9a33cdb，2026-10-17（UTC）。
- **依据：**
  - `docs/FT-07-kickoff-checklist.md` v0.2 @ b697872：§6.1 全部行、§6.2、§7.2「日志项与旧档」「I/L 生命周期与准入」、§8 session 行与签发段、§9 C01–C04。
  - 统筹开工指令：按 S0..S10 开工，分批提交，每批包含实现、测试和证据。
- **性质：** 执行者自测证据，不是验收结论。不自验收、不合入、不关任务。不宣布历史 IR-05 已关闭（§7.2 末段）。
- **快照：** 43e0c8e2789322cc53fe8a984457edbed1b15ecf（S2），叠加本批 5 个文件，只有叠加 v1（§4）。
- **结论：**

  | 项 | 结果 |
  |---|---|
  | 会话 runner `ft07s-v1` | **266/0 PASS**：L 72、C01 58、C02 54、C03 72、C04 10 |
  | 模型 runner `ft07-v1`（A01 参考用例 v1） | **205/0 PASS**，与 S2 相同 |
  | 受影响回归（同一快照） | ft04s 176/0、ft04m 258/0、ft03m 397/0（只有声明过的一行 stderr）、ft05 2629/0、m1 754/0、m1fb 71/0，全部 PASS。ft05 / m1 / m1fb 首跑因快照缺 PNG 导入缓存判 FAIL（runner 本身 0 失败），原样保留，补绑缓存后以 `-v2` 重跑通过（§4） |
  | 反例对照：18 个故意改错的 world.gd / session.gd | **18/18 被检出**（§3） |
  | 隔离与完整性 | prepare、cases 和 30 次引擎运行（每次前后各一份）共 62 份进程门禁记录，均为零实例；30 次默认根元数据前后相同；30 次快照输入不变；HOME canary 读写都被拒绝 |
  | 产品代码 | 改 `world.gd`（+76）、`layout.gd`（常量和 `_hex` 改为引用 World，行为不变）、`session.gd`（+156）、`reasons.gd`（+17 / −1）。codec / world_store / commands / tick / UI 未改；UI 仍未调用新接口（S5 起） |
  | **待统筹裁定** | §1 出入第 1–10 条；采用记录仍未找到（第 11 条，同 S2 第 10 条） |

## 1. 本批范围

**`src/formal/model/world.gd`：§7.2 日志严格校验。**

- 新增常量 `TXN_V = "layout-txn-1"`、`TXN_LOG_MAX = 32` 和两组键集。
- 新增 `txn_log_problems(cat, w)`，由 `World.validate` 调用，所以三处都会检查：
  - 加载：codec 解码后调用 validate。
  - 提交：WorldStore 在改名前把 pending 读回解码，不通过就不改名。
  - 命令和 `Layout.apply`：候选在提交前经 validate，不通过报 INVARIANT。

  因此坏日志既不能加载，也不能提交。它逐条列出所有违反项：
  - `layout_txn_log` 必须是数组，且不超过 32 项。
  - 每项恰好是 `{field, nonce, quote_key, result, t, v}`，v 必须是 `"layout-txn-1"`（未知版本不再往下查）。
  - nonce 是 32 位小写 hex，在窗口内唯一；quote_key 是 64 位小写 hex；field 是 catalog 已知场地。
  - t 是整数且 0 ≤ t ≤ world.t（world.t 已先通过检查，所以也在 JSON 安全范围内）。
  - result 恰好是 `{bought, moved, net_C, ok, sold}`：ok 必须是布尔 true（只记成功）；net_C 由 `Dec.parse` 判定为规范有符号十进制且在 int64 内；sold / moved / bought 都是数组，元素是 1…2^53−1 的整数，**同一项内**（单个数组内以及三个数组之间）不重复。
  - 不要求 ID 仍在当前 devices，也不要求跨日志项不重复。旧档的空 `[]` 直接有效。
  - 这里从不丢弃、截断或重置日志；FIFO 截断只在 `Layout.apply` 生成候选时发生（S2）。
- 新增 `is_hex(v, n)`（原 `Layout._hex` 移过来）。

**`src/formal/model/layout.gd`。** `TXN_V`、`LOG_MAX` 改为引用 World 的常量，`_hex` 改为调用 `World.is_hex`。其余未改；A 组 205/0 与 S2 相同。

**`src/formal/session/session.gd`：§8 四个接口与 I / L 生命周期。**

- 新状态：
  - `layout_issued`：即 I，最多 1 项，`nonce → {field, quote_key, intent_hash, intent}`，intent 是 Session 自己深拷贝的规范化意图。
  - `layout_pending`：保存失败时冻结的布局交易 `{nonce, field, quote_key, receipt}`，否则为 `{}`。
  - `_trusted`：本次 `start()` 持有的世界是加载并校验通过的或已提交的，才为 true；只有这时世界的 `layout_txn_log` 才是可信的 L（§6.1 第 0 行）。
  - `nonce_bytes`：每次调用取 16 个随机字节（`Crypto.generate_random_bytes(16)`），测试可替换；没有时间戳降级。
- `layout_quote(field, items)`：只读预览。任何有可信世界的状态都可用；没有可信世界报 `NO_TRUSTED_WORLD`。
- `layout_issue_nonce(field, items, shown_qk)` → `{ok, reasons, nonce, quote}`，按以下次序判定：
  1. 没有可信世界：`NO_TRUSTED_WORLD`。
  2. shown_qk 不是 64 位小写 hex：`BAD_QUOTE_KEY`。
  3. 状态不是 READY：该状态原有的拒绝码（HALTED / RECOVERING / READ_ONLY / BANKRUPT 等）。
  4. I 中已有一项：`CONFIRM_OPEN`。
  5. 在已发布世界上重新报价；被拒绝时返回报价的理由。
  6. 新 quote_key ≠ shown_qk：`NEEDS_RECONFIRM`，返回新预览，不签发。
  7. 生成 nonce：每次取 16 字节，转成 32 位小写 hex，与 L 中的 nonce 相撞就重取，最多 16 次。来源返回的不是恰好 16 字节的 PackedByteArray，或 16 次都相撞时，报 `NONCE_GENERATION_FAILED`。
  8. 写入 I（深拷贝），返回 nonce 和报价。调用方传入的数组不被保留。
- `layout_drop_nonce(n)`（§6.2 取消 / 编辑 / 关框）：只改内存，任何状态都可调用。n 是冻结的交易时报 `PENDING_TXN`，不取消；n 不在 I 中报 `NONCE_UNKNOWN`；否则从 I 删除。
- `layout_apply(field, n, qk)` → `{ok, reasons, receipt, replayed, quote}`，按 §6.1 的固定次序：
  - 0：没有可信世界，`NO_TRUSTED_WORLD`。
  - 1：`UNKNOWN_FIELD` / `BAD_NONCE` / `BAD_QUOTE_KEY`，全部列出。
  - 2：n 在 L 中。field 和 qk 都相同时返回原收据的副本，`replayed = true`，在任何已加载状态都如此，不报价、不执行、不写盘；否则 `NONCE_CONFLICT`。
  - 3：n 在 I 中但签发时的 field / qk 不同：`NONCE_CONFLICT`，I 保留。
  - 4：状态不是 READY：该状态的拒绝码。
  - 5：n 既不在 L 也不在 I：`NONCE_UNKNOWN`。
  - 6–9：对 I 中的意图副本在已发布世界上执行 `Layout.apply`。
    - `NEEDS_RECONFIRM`：从 I 删除 n，返回新预览。
    - `INVARIANT`：按模型故障处理（HALTED，没有可重试的内容，I 清空）。
    - 其他拒绝（如 `COINS_SHORT`）：I 和世界都不变，之后可以用同一确认再试（按执行时的实际退款结算）。
    - 候选有效：先置 `layout_pending`，再像命令一样提交。保存失败时 HALTED，候选连同 n 和收据一起冻结，由 `retry()` 重试；I 保留到该候选提交或重新加载。提交成功时返回收据副本，消息为「布局已应用，已保存（第 N 代）」。
- 生命周期：
  - `_published`（每次成功提交）：清 `layout_pending`，并从 I 删除所有已在 L 中的 nonce。
  - `_to("readonly" | "bankrupt")`：清 I 和 `layout_pending`。
  - `_fault`：清 I 和 `layout_pending`。
  - `new_round()` 成功、`retry()` 提交新一轮成功：清 I。
  - `start()`（重启、接管）：I、pending、`_trusted` 都重置。

**`src/formal/ui/reasons.gd`。**
- 新增 5 个码的中文：
  - NONCE_UNKNOWN「这次确认已失效或不存在，未执行；请重新查看摘要并确认」
  - NONCE_GENERATION_FAILED「无法生成布局交易编号，未签发确认，请重试」
  - CONFIRM_OPEN「已有一份未完成的布局确认，请先取消或完成它」
  - PENDING_TXN「这笔布局交易保存失败、等待重试，不能取消；请重试保存」
  - NO_TRUSTED_WORLD「没有成功加载的可信存档，不能查询或执行布局交易」
- NONCE_CONFLICT 改为「该布局交易编号属于另一次确认（场地或报价不同），未执行」。
- 新增 `replayed(receipt)`：「此前已应用（t=%d），本次没有重复执行」。

**与检查单的出入，请统筹裁定（实现已按下列方式做）：**
1. **码名。** `CONFIRM_OPEN`、`PENDING_TXN` 是我起的。检查单只写了「ready 且无其它有效确认 / pending」和「pending 失败 I 遵 §6.2，不因关框当撤销」。`NONCE_UNKNOWN`、`NONCE_GENERATION_FAILED`、`NO_TRUSTED_WORLD`、`NONCE_CONFLICT`、`replayed` 用的是检查单原名。
2. **NONCE_CONFLICT 的文案改了。** S2 的「该布局交易编号已使用过，未重复执行」在 S3 已不准确：同场同 key 的重放现在返回 replayed，NONCE_CONFLICT 只用于「同一 nonce、不同意图」。`Layout.apply` 内部对已在日志中的 nonce 仍报 NONCE_CONFLICT（S2 第 5 条的自我保护）；Session 会先处理 L，正常路径到不了这一步。
3. **签发的判定次序是我定的**（见上文 1–8 步）。检查单只给了 apply 的次序（§6.1），签发只写了「ready 且无其它有效确认 / pending，重新规范化并核当前 qk」。shown_qk 格式错放在状态之前，所以非 READY 时格式错的 key 报 BAD_QUOTE_KEY。
4. **「保存失败冻结 I、不许用新草稿替换」的实现方式。**
   - 保存失败后 Session 是 HALTED，签发和应用都被状态门拒绝，所以不会有新草稿替换。
   - 取消冻结的 nonce 报 PENDING_TXN。
   - I 保留到该候选提交（retry 成功）或重新加载。
   - 崩溃后重开：候选没有提交，n 既不在 L 也不在新进程的 I，所以报 NONCE_UNKNOWN，玩家须重新确认（新 nonce），只成一笔（C03 crash）。
5. **apply 报 INVARIANT 时，Session 按模型故障处理**（HALTED，没有可重试的内容，I 清空），与命令的 INVARIANT 相同。检查单没有写 Session 应如何处理。
6. **日志校验的位置和覆盖范围。**
   - 校验放在 `World.validate`，codec.gd 没有改（§8 表写的是「codec.gd / world.gd」）。
   - t 的「JSON 安全」由 0 ≤ t ≤ world.t 覆盖。
   - net_C 依赖 `Dec.parse`：`is_valid_int` 且 `str(to_int)` 与原文相同，所以 +86、086、-0、86.0、空串、数字都被拒绝。int64 越界的 net_C 没有单独构造用例。
7. **最新一代的日志版本未知时，按「无效代」处理。**
   - 走 FT-02 已有的回退：恢复到较旧的有效代（ready，带那一代的日志），坏代原样隔离。只有这一代时为 blocked。
   - 没有当作 future 只读屏障：§7.2 对日志只写了「未知版本 / 坏元素拒绝加载或提交，不静默丢日志 / 重置」，只读屏障是图纸文件的规则。
   - 回退后，较新那一代里的收据不在 L 中。请裁定这是否算「静默丢日志」，或是否应改为只读屏障。
8. **接管时旧窗口的 I。**
   - 接管方是重新 `start()`，I 为空，不会复用旧窗口的 nonce。
   - 被接管的旧窗口不知道自己失去了锁，它的 I 还在。之后它 apply 时，保存因写锁已不属于本进程而 SAVE_FAILED，于是 HALTED 并冻结；retry 仍然失败。盘上只有接管方的那一笔（C03 takeover）。
   - 检查单写的是「接管……清未提交 I」。旧窗口的 I 没有被主动清除，但它的交易不能提交。是否要求旧窗口一检测到失锁就主动清 I（锁检测属 FT-02 / UI 范围），请裁定。
9. **新一轮保存失败时，I 保留。** Session 为 HALTED，内存仍是上一轮；retry 提交新一轮时清 I，旧确认随后报 NONCE_UNKNOWN，不会在新一轮上执行。
10. **受影响回归在 S3 跑了一次。**
    - §9 说共享模块回归「在一个固定新版本做一次」。本批改了 `World.validate` 和 Session 的公共路径，所以在同一快照上把 FT-03 / 04 / 05 / M1 的 runner 各跑了一次（§4）。
    - S9 仍按检查单在最终版本上做一次。
11. **采用记录（同 S2 第 10 条，仍未解决）。**
    - S3 的解锁条件是「P-1 / §6 / §7.2 独立复核采用」。
    - `git grep TXN-0.2` 只命中检查单本身和本批 world.gd 的注释，`git grep BEH-0.2` 只命中检查单和 S2 证据。
    - 本批依据统筹「按 S0..S10 开工」的指令和 v0.2 基线实现。请统筹确认，并决定记录是否需要补写、由谁补写。

**不在本批：**
- S4 的图纸存储、删除标记和链接守卫（B 组）。
- S5 起的 UI 接入（模态、DraftHost、差额表、HALTED 警示等，D 组）。
- S8 中 A03 的 pending 和「新轮保留图纸」部分。

## 2. runner `tests/formal/ft07_session_runner.gd`（新增，1080 行，266 项）

**参数。** `--out=`、`--scratch=`。每个用例在 scratch 下用自己的 SaveRoot 子目录，不碰默认存档根。

**世界来源。** 从 bootstrap 出发，只用真实命令（研究、建造、自动维护、`new_round`、`retry`、第二窗口、接管）。直接写入的日志项或文件都在检查名里注明（如 constructed、a saved bankrupt world）。

**nonce 来源。** 测试把 `nonce_bytes` 换成计数器，以得到可预期的 nonce。真实的 Crypto 来源另测一项。

**输出。** 每项结果为 `{case, name, ok, detail}`。

| 组 | 项数 | 内容 |
|---|---|---|
| L 严格日志 | 72 | **接受 6。** 空 `[]`；1 项；满 32 项；负 net_C、无 ID（恒等布局）、t = 0；net_C 为 int64 最大值、ID 2^53−1、ID 不在当前设备中、t = world.t；F02 上 net_C 0，且两项中出现相同 ID。每种情况都核对 validate 为空、codec 判 valid、解码后日志与写入的一致。**拒绝 47。** 日志为对象或 null；33 项；项为字符串或数组；缺 t；多一个键；v 为 layout-txn-2 或非字符串；nonce 大写、31 / 33 位、非 hex、数字、窗口内重复；qk 63 位、大写、null；field 为 F99、空串、数字；t 为 −1、world.t+1、字符串、1.5；result 为数组、缺 bought、多一个键；ok 为 false、1、"true"、null；net_C 为 +86、086、-0、86.0、空串、数字；sold 不是数组；ID 为 0、−1、字符串、2^53、1.5；sold [8, 8]；同一项中 8 既 sold 又 moved。每种情况都核对 validate 的问题文本，以及 codec 判 invalid（不变量 / 数值 / 类型）。另有：payload 缺 `layout_txn_log` 字段时判 invalid（字段集），不当作 `[]`。**存储 9。** 最新一代日志版本未知时，从 world-1 恢复（ready，用该代的日志），坏代原样隔离，不修复也不删除，加载的日志就是 L，其收据可以重放；只有这一代时为 blocked，此时报价、签发、应用都报 NO_TRUSTED_WORLD（文件里的日志项不算收据），原文件保留，不写也不隔离；store 拒绝提交带坏日志的世界（读回校验，没有生成新代）；内存中的坏 L 永远不会被提交（下一条命令报 INVARIANT，HALTED，没有可重试的内容，什么都没写）。**文案 10。** 9 个码各有自己的中文；replayed 文案 |
| C01 签发 / 重放 / 取消 / 未知 | 58 | **签发与应用 9。** 签发得到下一个计数器 nonce，I 中一项，存的是规范化意图；签发不写盘，内存不变；签发后修改 UI 的 items、显示的报价和签发返回的报价，I 中的副本不变；应用用的是 I 中的副本，返回 §7.2 收据，replayed 为 false；发布的是第 2 代，日志就是这张收据，I 和 pending 为空；只结算一次（coins − net），行与计划一致；返回的收据与 L 不共用容器。**重放 5。** 同场同 key：原收据，replayed，不报价；另一个有效 key、另一个场地 F02：NONCE_CONFLICT；未知场地：UNKNOWN_FIELD（第 1 行，先于 L）；以上都不写盘，seq 高水位和内存不变。**取消与编辑 10。** 取消后 n 离开 I；取消后应用报 NONCE_UNKNOWN，不写盘；再取消报 NONCE_UNKNOWN；已有一份确认时再签发报 CONFIRM_OPEN，I 仍只有一项；n3 配另一计划的 key、配另一场地：NONCE_CONFLICT，I 保留；编辑（取消旧的、确认新的）后旧的未知，I 中只有新的；取消、编辑、冲突都不写盘；编辑后的计划可以应用（卖 C1 #9），I 清空。**再确认 6。** 用当前已不是本计划的 key 签发：NEEDS_RECONFIRM，返回新预览，不签发；格式错的 key：BAD_QUOTE_KEY；无法放置的计划：返回该计划自己的拒绝，不签发；n6 未结束时一次建造改变了 F01（命令的提交不清 I）；之后应用报 NEEDS_RECONFIRM，返回新预览，I 结束，不写盘；该确认此后为未知。**未知与伪造 11。** 格式正确但从未签发：NONCE_UNKNOWN；伪造 nonce "XYZ"、含大写、31 位、33 位、数字 5、null、空串：BAD_NONCE；第 1 行的错误一次全部列出；取消伪造或未知的 nonce：NONCE_UNKNOWN；都不写盘，I 为空。**nonce 来源 10。** 来源给 0、15、17 字节，32 位 hex 字符串，null，16 个整数的 Array：都在这一次之后报 NONCE_GENERATION_FAILED，I 为空，没有降级；15 次与 L 相撞、第 16 次不撞：用第 16 次签发；16 次都撞：NONCE_GENERATION_FAILED，没有第 17 次；来源失败都不写盘；真实 Crypto 来源：32 位小写 hex，两次不同。**FIFO 33，7 项。** 33 笔恒等交易：33 代，field_rev +33，coins 不变（net 0），I 为空；日志按序保留最新 32 笔，第一笔被挤出；被挤出的第一个 nonce 在窗口外，报 NONCE_UNKNOWN（没有收据，也不成新交易）；保留的最老一笔（#2）和最新一笔（#33）都能重放；这些回答都不写盘；重启后从盘上读回同一个 L，I 为空；重启后被挤出的报 NONCE_UNKNOWN，#2 / #33 返回收据，重启前未结束的确认报 NONCE_UNKNOWN |
| C02 按状态应答 | 54 | 每个状态都核对同一组：同场同 key 返回原收据，replayed，不报价；另一 key / 另一场地报 NONCE_CONFLICT；只读预览可用；不签发新确认，I 为空；格式正确但从未签发的 nonce 得到该状态的拒绝码，不成交易；文件、seq 高水位和内存都不变。**READY 7**（这里可以签发也可以取消，未签发的 nonce 报 NONCE_UNKNOWN）。**HALTED 7**（一条命令保存失败）。**RECOVERING（retry 之后）8**：retry 提交后，100 秒无预算追赶进入 RECOVERING，追上后回到 READY。**RECOVERING（打开时）8**：另一进程 100 秒后打开，无预算；追上后 READY，收据仍可应答。**READ_ONLY 窗口 7**：同一目录的第二个窗口。**READ_ONLY 清 I，9 项**：有一份未结束的确认，其提交时 seq 用尽，SAVE_FAILED 并转为 READ_ONLY；I、候选和冻结的交易都被清除；被清掉的确认此后报 READ_ONLY；其后同上。**BANKRUPT 8**：打开一个已保存的、L 中有收据的破产世界；从 BANKRUPT 开新一轮后为 READY，日志保留，收据仍可应答 |
| C03 提交故障 / 重试 / 新轮 / 接管 | 72 | **4 种故障 × 重试 10 项。** 故障为 `{"write":true}`、`{"readback":true}`、`{"rename":"absent"}`、`{"rename":"other"}`。每种都核对：提交失败时 SAVE_FAILED、HALTED，不发布（内存和 L 不变），没有收据；候选（日志即收据、一次结算、计划的行）与 n 和收据一起冻结，n 仍在 I；取消冻结的交易报 PENDING_TXN，仍冻结；再应用同一笔、再签发新确认都报 HALTED，没有第二个候选，也没有提交尝试；故障仍在时 retry 仍 SAVE_FAILED，冻结的载荷不变；去掉故障后 retry 提交并发布，I、候选和冻结的交易都被清除，READY；盘上和内存中都恰好一笔交易（日志 [收据]，coins 只减一次 net，计划的行，没有半个布局）；之后同一 apply 返回收据（replayed），retry 没有剩余工作；重开后仍是同一笔，收据可应答。**4 种故障 × 崩溃 4 项。** 签发；提交失败（HALTED）；崩溃后重开：没有交易（日志、coins、行都是旧的），nonce 未知，I 为空；重新确认后成一笔，用新 nonce，只结算一次。**改名已完成 2。** 改名报错，但这个候选已在最终名下：算提交成功，返回收据，不冻结。**COINS_SHORT 保留 I，5 项。** 买一台 C1 需要付钱；预览显示资金不足（不是 issue，不在 key 中）；玩家仍可确认；应用报 COINS_SHORT，I 保留，READY，不写盘；在线 2 tick 有收入后，同一确认可以应用，成一笔，I 清空。**新一轮 3。** READY 时开新一轮：提交，I 清空，旧确认报 NONCE_UNKNOWN；新一轮保存失败：HALTED，内存是上一轮，I 保留到提交；retry 提交新一轮：I 清空，旧确认报 NONCE_UNKNOWN，不会在新一轮上执行。**接管 6。** 第二窗口因锁冲突为 READ_ONLY，I 为空；接管后第二窗口可写，第一窗口的确认不在它的 I 中（未知）；第一窗口应用：锁已失去，SAVE_FAILED，HALTED，盘上什么都没有；新写入方自己确认同一计划，用自己的 nonce 成一笔；第一窗口 retry 仍失败（没有锁），盘上仍只有一笔；重开：一笔，第一窗口的 nonce 未知 |
| C04 双通道 | 10 | 两个 Session 从同一个准备好的世界出发（研究 T1-01、T1-02、T2-00、T2-01，F01 开启自动维护），同一时钟，都在线。通道 A 做 50 轮报价、签发、冲突、未知、再确认、取消，全部按预期应答，不应用；通道 B 不做布局操作。50 tick 后两边：世界 hash 相同，日志都为空，seq 和高水位相同，各代文件逐字节相同；期间两边都跨过了定期保存和自动维护，且步调一致；两边退出后各代文件仍相同。本批没有图纸存储，所以「只保存图纸」的情况留到 S4 / S5 |

## 3. 反例对照（`mutant <name>`）

**做法与 S1b / S2 相同。**
- 每个反例只对当前叠加的 world.gd 或 session.gd 做一处文本替换。替换锚点在文件中只出现一次，在创建任何目录之前就核对。
- 改后的文件保存在 `drivers/mutants/<文件名>-<反例名>.gd`，替换的原文和新文记录在 `mutant-*-mutation.json`。
- 默认运行会话 runner（ft07s）。
- 通过条件：runner 退出 1，failures > 0，没有解析或脚本错误。
- 运行后恢复叠加副本，再核对完整性，结果均为 unchanged。

所有反例都只在叠加 v1 上、用最终驱动 `f3afda38bf3a…` 跑过一次，没有重跑。

| 反例 | 文件 | 改动 | 失败项 / 检查项 | 代表性失败项 |
|---|---|---|---|---|
| w1-no-log-check | world | validate 不调用 `txn_log_problems` | 54 / 266 | L 组全部拒绝项；坏 L 不得提交 |
| w2-log-max-33 | world | `TXN_LOG_MAX` 改为 33 | 5 / 266 | 33 项被拒；FIFO 33 保留 32 笔、第一笔被挤出后为 NONCE_UNKNOWN |
| w3-nonce-repeat | world | 去掉窗口内 nonce 重复检查 | 3 / 266 | 窗口内重复 nonce；内存中的坏 L 不得提交；不写盘 |
| w4-t-future | world | t 上限从 world.t 放宽到 2^53−1 | 1 / 266 | t = world.t + 1 |
| w5-ids-per-list | world | ID 只在单个数组内去重 | 1 / 266 | 同一项中 8 既 sold 又 moved |
| s1-published-keeps-I | session | 发布后不从 I 删除已在 L 中的 nonce | 33 / **261** | 发布后 I 为空；取消；CONFIRM_OPEN 链；FIFO 33；retry 提交后清 I |
| s2-reconfirm-keeps-I | session | NEEDS_RECONFIRM 后不结束 I | 11 / 266 | 字段变化后应用报 NEEDS_RECONFIRM 且 I 结束；该确认此后为未知 |
| s3-refusal-drops-I | session | 任何拒绝都删除 I | 2 / 266 | COINS_SHORT 保留 I；有收入后同一确认可应用 |
| s4-no-confirm-open | session | 去掉 CONFIRM_OPEN | 18 / 266 | 第二份确认；n3 冲突后 I 保留 |
| s5-nonce-any-length | session | 只拒绝 0 字节 | 7 / 266 | 15 / 17 字节、32 位 hex 字符串等应报 NONCE_GENERATION_FAILED |
| s6-to-keeps-I | session | 进入 READ_ONLY / BANKRUPT 时不清 I | 2 / 266 | seq 用尽转 READ_ONLY 时清 I；READ_ONLY 下 I 为空 |
| s7-state-before-L | session | 状态门移到查 L 之前 | 12 / 266 | HALTED / RECOVERING 等状态下的收据重放和 NONCE_CONFLICT |
| s8-replay-ignores-qk | session | 重放只比较 field | 8 / 266 | 另一个有效 key 应为 NONCE_CONFLICT（READY / HALTED / …） |
| s9-issued-mismatch | session | 去掉第 3 行（I 中异意图） | 3 / 266 | n3 配另一计划的 key、另一场地应为 NONCE_CONFLICT；双通道 |
| s10-pending-cancellable | session | 冻结的交易可以取消 | 4 / 266 | 4 种故障下取消冻结交易应报 PENDING_TXN |
| s11-no-freeze | session | 保存失败不冻结 n 和收据 | 12 / 266 | 冻结内容；PENDING_TXN；故障仍在时 retry 载荷不变 |
| s12-new-round-keeps-I | session | `new_round` 成功不清 I | 1 / 266 | READY 开新一轮后旧确认应为未知 |
| s13-retry-round-keeps-I | session | retry 提交新一轮不清 I | 1 / 266 | retry 提交新一轮后旧确认应为未知 |

**s1 只跑了 261 项（结果原样保留），不是脚本错误。**
- C01 FIFO 33 组在某一笔恒等交易失败时就停止该组，所以该组只出了 2 项，不是 7 项。
- 失败的是「identity transaction 1」（从 0 计，即第二笔）：第一笔提交后它的 nonce 仍留在 I 中，所以第二笔签发报 CONFIRM_OPEN。
- stderr 为空，`engine_ok` 为 true，其余各组都完整跑完。

## 4. 运行清单

### 4.1 输入

- 快照 `source/` 从 HEAD 43e0c8e 的已跟踪文件取出（`project.godot`、`formal_main.tscn`、`src/formal`、`content`、`assets/formal`、`tests/formal`），共 477 个文件，清单见 `fixed-input.json`。
- 只叠加下面 5 个文件，其余 70 个 `src/formal` / `tests/formal` / `content` 文件逐字节等于 HEAD（准备时断言）。
- 叠加副本在 `drivers/under-test-v1/`；只有 v1 这一版，没有 reoverlay。

| 文件 | HEAD sha256 | 叠加 v1 sha256 |
|---|---|---|
| `src/formal/model/world.gd` | `f6c91e54…` | `232e66e284a0340f…` |
| `src/formal/model/layout.gd` | `f87a7e89…` | `f1873d941c7b375a…` |
| `src/formal/session/session.gd` | `4f66894c…` | `fc3978969589115e…` |
| `src/formal/ui/reasons.gd` | `bbb0b663…` | `4044ebd7a04bd6ea…` |
| `tests/formal/ft07_session_runner.gd` | 新文件 | `88c88dddc2f36e01…` |

完整 sha 见 `fixed-input.json` 和各 `*-argv.json` 的 `overlay_sha256`。

### 4.2 结果

| 标签 | runner | 驱动 | 结果 | 检查 / 失败 |
|---|---|---|---|---|
| parse-ft07s | ft07_session_runner `--check-only` | `5abbec68…` | PASS | — |
| ft07s-v1 | ft07_session_runner | `5abbec68…` | PASS | 266 / 0 |
| ft07-v1 | ft07_model_runner（A01 用例 `a01-cases-v1.json`，sha `e50308151c488107…`） | `5abbec68…` | PASS | 205 / 0 |
| reg-ft04s | ft04_session_runner | `5abbec68…` | PASS | 176 / 0 |
| reg-ft04m | ft04_model_runner | `5abbec68…` | PASS | 258 / 0 |
| reg-ft03m | ft03_model_runner | `5abbec68…` | PASS | 397 / 0 |
| reg-ft05 | ft05_runner | `5abbec68…` | **FAIL; STOP**（保留） | 2629 / 0 |
| reg-m1 | m1_runner | `5abbec68…` | **FAIL; STOP**（保留） | 754 / 0 |
| reg-m1fb | m1_feedback_runner | `5abbec68…` | **FAIL; STOP**（保留） | 71 / 0 |
| reg-ft05-v2 | ft05_runner | `f3afda38…` | PASS | 2629 / 0 |
| reg-m1-v2 | m1_runner | `f3afda38…` | PASS | 754 / 0 |
| reg-m1fb-v2 | m1_feedback_runner | `f3afda38…` | PASS | 71 / 0 |
| 18 个反例 | ft07_session_runner | `f3afda38…` | 全部 DETECTED | 见 §3 |

reg-ft03m 的 stderr 有一行预先声明的允许错误：`ERROR: Parse JSON failed. Error at line 0: Expected 'true', 'false', or 'null', got 'not'`。它来自 t09 故意喂入的非 JSON 存档，与 ft05/run-20261017T033948Z-ir03 的声明相同。驱动只对 ft03m 放行这一行。

### 4.3 reg-ft05 / reg-m1 / reg-m1fb 首跑失败与 `-v2` 重跑

**失败原因：快照缺地形整图的导入缓存，不是 S3 代码问题。**

- 三次首跑 runner 自身都是 0 失败，但 stderr 有一条未声明的错误：`ERROR: Unable to open file: res://.godot/imported/F01-whole-day.png-2ba24aae5f3076e3e7de6dc69b2d1c20.ctex.`（`field_view.gd:168` 的 `setup`）。驱动按规则判为 `FAIL; STOP`，`engine_ok` 为 false。
- 原因：准备时只按 `*.svg.import` 绑定纹理缓存（198 个），而 F01 v006 / F02 v009 地形整图（美术批次 A / B）是 PNG。工作树 `.godot/imported` 里也没有这两张整图的 ctex。
- 三次首跑的目录和全部记录原样保留，没有覆盖。

**修复：驱动新增 `bindcache` 模式，只补缓存，不启动引擎。**

- 绑定的模式从 `*.svg.import` 扩展为 `*.svg.import`、`*.png.import`，只补快照 `.godot` 里还没有的项，已有绑定不变。
- 缓存的来源按顺序取：
  1. 工作树 `.godot/imported`；
  2. 美术批次 B 的引擎导入结果 `docs/verification/evidence/ft09/run-20261017T100308Z-artB/source-after/.godot/imported`（同一固定引擎 `c7cccbf8…`，在其 after 快照上 `--headless --import` 生成）。
- 每个缓存都用 `.md5` 中的 `source_md5` 与快照里的源文件核对，一致才复制。
- 本次补了 2 项，都来自来源 2，记录在 `import-cache-binding.json` 的 `added_after_prepare`：

  | 源文件 | 源 sha256 | 缓存 | 缓存 sha256 |
  |---|---|---|---|
  | `assets/formal/fields/F01-v006/F01-whole-day.png` | `e3e0abe25e6c9e04…` | `F01-whole-day.png-2ba24aae….ctex` | `49ff09152ab496b3…` |
  | `assets/formal/fields/F02-v009/F02-whole-day.png` | `f41553e1c4001990…` | `F02-whole-day.png-690d9c90….ctex` | `23d12547f02678df…` |

- 注意：该文件顶层的 `method` 文字仍是准备时写的「只复制 SVG 缓存」，`count` 198 也只计准备时那一批；补绑的 2 项只在 `added_after_prepare` 中。

**重跑：** `reg-ft05-v2` 2629/0、`reg-m1-v2` 754/0、`reg-m1fb-v2` 71/0，全部 PASS，stderr 无未声明错误。检查数与首跑相同。

### 4.4 驱动版本

- `drivers/ft07_run.py` 只有一份，补 `bindcache` 时就地修改，旧版没有另存。
- 每个 `*-argv.json` 的 `wrapper_sha256` 记录了该次运行用的驱动：
  - `5abbec683e63f58a920214c0bb42f8a23fabdbde8badece180136eea05701d68`：前 9 个标签（parse-ft07s、ft07s-v1、ft07-v1、reg-ft04s、reg-ft04m、reg-ft03m、reg-ft05、reg-m1、reg-m1fb）。
  - `f3afda38bf3a102c66eb535d6afada324904fc58c9ccb42ec0ec0405ff45bf39`：后 21 个标签（3 个 `-v2` 和 18 个反例）。这就是提交的 `drivers/ft07_run.py`。
- 两版的差别只有缓存绑定：`CACHED` 加入 `*.png.import`、增加第二个缓存来源和 `bindcache` 模式。签发、运行、门禁、比较和判定逻辑没有变化。
- **中间有过一次失败的 bindcache（约 16:35 UTC），本 README 初版漏记，这里补上。**
  - 那一版驱动已有 `bindcache` 和 `*.png.import`，但只有工作树 `.godot/imported` 一个来源，`bind` 无条件读取 `.md5`。
  - 对 F01 整图读 `F01-whole-day.png-2ba24aae….md5` 时抛 `FileNotFoundError`，退出 1。同一脚本中后续的 `-v2` 和反例因 `|| exit 1` 都没有启动。
  - 失败发生在复制任何缓存之前（SVG 都已绑定、被跳过；F01 是第一个待补项），也在写 `import-cache-binding.json` 之前。没有启动引擎，也没有产生标签目录或记录。
  - 随后改为两个来源、只在 `.ctex` 和 `.md5` 都存在且 `source_md5` 一致时才采用，即 `f3afda38…`。之后的 bindcache（16:36:28 UTC）成功，是 `added_after_prepare` 中唯一的一条。
  - 这个中间版本没有另存，sha 也没有记录。
- `drivers/launch_guard.py` 取自 3dc7983，未改。

## 5. 隔离与完整性

- **沙箱：** 每次引擎运行都经 `sandbox-exec -f home-and-default-protection.sb`（规则说明见 `isolation.json`）：
  - 子进程不能读写 HOME，只有两个例外：本运行目录，以及只读的固定引擎 app；
  - 快照内只有 `.godot` 可写；
  - 两个默认存档根（`EnergyFactoryFormalF1`、`EnergyFactoryP4`）不可写。
- **HOME canary：** 自有标记文件 `../run-20261017T162750Z-s3c-home-canary/own-marker.txt`（内容 `FT07 S3 self-owned HOME boundary canary`）在沙箱内读、写都被拒绝，结果 `['r','w']`，见 `home-canary.json`。
- **进程门禁：** prepare、cases 各 1 份，30 次引擎运行前后各 1 份，共 62 份 `*-process-gate.json`，全部 `clear: true`，没有其他 Godot / 游戏实例。
- **默认根：** 30 次运行前后的默认根元数据（mode / size / mtime / inode / nlink）全部相同，不读内容，见 `*-default-comparison.json`。
- **输入完整性：** 30 次运行后快照输入都与 `fixed-input.json` 一致，见 `*-input-integrity.json`。18 个反例的叠加副本都已还原并重新核对。
- **未提交：** `source/` 快照、各标签下的 `scratch/` 存档、`screens/`（本批为空）、`__pycache__`、`.uid`。

## 6. 复现

在工作树根目录执行。路径含空格，必须加引号。

```bash
E="docs/verification/evidence/ft07/run-20261017T162750Z-s3c"
python3 "$E/drivers/ft07_run.py" prepare            # 快照 + 叠加 v1 + 纹理缓存 + 沙箱 + canary，不启动引擎
python3 "$E/drivers/ft07_run.py" cases              # A01 参考用例（默认种子 20261017）
python3 "$E/drivers/ft07_run.py" bindcache          # 补绑缓存，不启动引擎
python3 "$E/drivers/ft07_run.py" parse ft07s
python3 "$E/drivers/ft07_run.py" run ft07s-v1 ft07s
python3 "$E/drivers/ft07_run.py" run ft07-v1 ft07
python3 "$E/drivers/ft07_run.py" run reg-ft04s ft04s   # 同理：ft04m、ft03m、ft05、m1、m1fb
python3 "$E/drivers/ft07_run.py" mutant w1-no-log-check  # 同理：§3 表中其余 17 个
```

- 本目录的实际次序：prepare → cases → parse → ft07s-v1 → ft07-v1 → reg-ft04s / ft04m / ft03m / ft05 / m1 / m1fb（后三个首跑失败）→ bindcache → 3 个 `-v2` → 18 个反例。
- 用提交的驱动在新目录重做时，prepare 已按 SVG 和 PNG 两种模式绑定缓存，bindcache 会补 0 项。但 prepare 写入的 `method` 文字仍是「只复制 SVG 缓存」，这句没有随 `CACHED` 更新。
- 驱动拒绝覆盖已有结果：同名标签已存在时直接中止。复现需在新目录中进行，或换标签名。
- 引擎是 `../energy-factory/.tools/godot-macos/` 下的固定版本，sha256 `c7cccbf8…`。

## 7. 文件

- `README.md`：本文件。
- `SHA256SUMS`：除 `source/` 和它自身之外所有提交文件的 sha256，格式 `sha  ./路径`。
- `fixed-input.json`：快照清单、叠加记录、HEAD 相等文件。
- `import-cache-binding.json`：纹理缓存绑定（含 `added_after_prepare`）。
- `isolation.json`、`home-and-default-protection.sb`、`home-canary.json`、`default-baseline.json`：隔离。
- `a01-cases-v1.json`、`a01-cases-v1-meta.json`：A01 参考用例。
- `prepare-process-gate.json`、`cases-v1-process-gate.json`、`after-*-process-gate.json`：门禁。
- 每个标签 `<label>-{argv,exit,process,process-gate,default-before,default-after,default-comparison,input-integrity,result}.json`、`<label>-stdout.txt`、`<label>-stderr.txt`，反例另有 `<label>-mutation.json`。
- `<label>/result.json`（runner 自身输出，parse 标签没有）和 `<label>/save/godot.log`（30 个标签都有）。
- `drivers/ft07_run.py`、`drivers/launch_guard.py`、`drivers/under-test-v1/`（5 个叠加副本）、`drivers/mutants/`（18 个反例文件）。
- 同级目录 `../run-20261017T162750Z-s3c-home-canary/own-marker.txt`。
