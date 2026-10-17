# FT-07 S2：quote_key / intent_hash 与纯函数 apply（A03 / A04）

- **执行：** Claude（claude-opus-5-5），会话 term_69db86ce-5450-4175-9ae7-400dc9a33cdb，2026-10-17。
- **依据：**
  - `docs/FT-07-kickoff-checklist.md` v0.2 @ b697872：§6.1 第 6–9 行、§7.1 quote_key、§7.2 日志项、§8 接口、§9 A03 / A04。
  - 统筹开工指令：按 S0..S10 开工，分批提交，每批包含实现、测试和证据。
- **性质：** 执行者自测证据，不是验收结论。不自验收、不合入、不关任务。
- **快照：** 5bed0c9fde478f80a3675d012ea5740a08da9af9（S1b），叠加本批 3 个文件，叠加版本 v1–v3（§4）。
- **结论：**

  | 项 | 结果 |
  |---|---|
  | 最终运行 `ft07-v3`（叠加 v3） | **205/0 PASS**：S1b 的 146 项保持全绿（A01 63、A02 58、A05 25），新增 A03 40 项、A04 19 项 |
  | 反例对照：14 个故意改错的 layout.gd | 在最终叠加 v3 上 **14/14 被检出**（§3）。m9 在 v2 上首跑 NOT DETECTED，结果原样保留，原因和处理见 §3 |
  | 隔离与完整性 | prepare、cases 和 27 次引擎运行（每次前后各一份）共 56 份进程门禁记录，均为零实例；27 次默认根元数据前后相同；27 次快照输入不变；HOME canary 读写都被拒绝 |
  | 产品代码 | 只改 `layout.gd`、`reasons.gd`。commands / world / codec / session / UI 未改；src/formal 中除 layout.gd 自身外没有 `Layout.` 引用，Session 与 UI 仍未调用它 |
  | **待统筹确认** | §7.1 规定的采用记录在仓库中没有找到（§1 出入第 10 条） |

## 1. 本批范围

**`src/formal/model/layout.gd`（在 S1b 上追加，纯静态函数，不改入参）。**

- `quote` 增加 `intent_hash` 和 `quote_key` 两个字段：
  - 凡 ok 的报价都有这两个字段，包括带 issues 的报价。
  - 被拒绝的报价两者都为 null。
- `canonical(v)` 即 `JSON.stringify(v, "", true)`：
  - 各层字典键都排序，没有空白。
  - 只用于由字符串、整数、布尔、null、数组和字符串键字典组成的值。
  - C 金额已经是规范十进制字符串，所以不涉及浮点格式，整数原样写出。
- `intent_hash(field, items)`：对规范化后的 items 取 `{v:"layout-intent-1", field, items}`，求其规范 JSON 的 SHA-256（64 位小写 hex）。
  - items 的顺序和图纸名称都不影响结果。
  - 不读世界。
- `key_doc(cat, w, q)`：§7.1 的 `layout-quote-2` 文档，`quote_key` 是其规范 JSON 的 SHA-256。
  - 内容：`{qk_v, rules, content, catalog_sha256, field, intent:{items}, matched, sold, bought, issues, risks}`。
    - matched：`{id, kind, level, condition_class, repair_class, from, target}`。
    - sold：`{id, kind, level, condition_class, repair_class, refund_basis}`。
    - bought：`{kind, x, y, rot, purchase_C}`。
  - 数组沿用报价的固定顺序：matched / bought 按规范目标，sold 按 ID，issues 按固定次序，risks 先按 code 再按 ids。
  - `refund_basis`：
    - 健康 G（状态 ok，暂停也算）为 `{policy:"healthy_g_actual_life", paid_C, lmax_ms, status:"ok"}`，其中 lmax_ms = catalog 的 life_running_s × 1000。不含寿命和退款数字。
    - 其他行（非 G、坏 G）为 `{policy:"fixed", paid_C, condition_class, refund_C}`。
  - 不含：现金、热、寿命、实际库存量、seq / t / field_rev、funding 结果。
- `apply(cat, eco, w, intent, nonce, confirmed_qk)` → `{ok, world, reasons, quote, receipt}`，对应 §6.1 第 6–9 行。按以下顺序判定：
  1. **格式。** nonce 不是 32 位小写 hex 报 `BAD_NONCE`，confirmed_qk 不是 64 位小写 hex 报 `BAD_QUOTE_KEY`，两者都错时两条都报。此时 quote 为 null。
  2. **日志。** nonce 已在 `w.layout_txn_log` 中：报 `NONCE_CONFLICT nonce`，quote 为 null。
  3. **重算报价。** 在 w 上重新报价。intent 本身被拒绝时，返回该报价的理由。
  4. **再确认。** 新 quote_key ≠ confirmed_qk：报 `NEEDS_RECONFIRM`，quote 即新预览。
  5. **阻断理由全部列出。** 依次为：issues；资金理由（`COINS_SHORT short_C` / `AMOUNT_RANGE`，按执行时的实际退款计算）；field_rev 已到 2^53−1 时的 `REV_EXHAUSTED field`。ID_EXHAUSTED 已在 issues 中（S1b）。
  6. **生成候选。** 在 w 的深拷贝上：
     - 去掉卖出行。
     - 对应行只改 x / y / rot，其他列全部保留。
     - 新购行是 `World.new_device` 的 L0 行，ID 按目标顺序取 next_device_id、+1、…，next_device_id 移到其后。
     - coins = `funding.est_coins_uC`。
     - field_rev 只 +1 一次。
     - 有对应行的锚点或朝向真正改变时，置 `ach.a03_pending`；apply 从不清除它。
     - 收据即 §7.2 日志项：`{v:"layout-txn-1", nonce, field, quote_key, t: w.t, result:{ok:true, net_C 十进制字符串, sold, moved, bought 各自升序}}`。它的副本追加到日志，日志只保留最后 32 条（FIFO）。
  7. **校验。** `World.validate` 不通过时报 `INVARIANT`，并拒绝。

  任一拒绝时 world 就是 w 本身，未改动（ID、rev、coins、日志都不变），receipt 为 null。w 和 intent 从不被修改，返回的收据与新世界的日志不共用容器。

**`src/formal/ui/reasons.gd`。** 新增 5 个码的中文：
- NEEDS_RECONFIRM「布局、价格或风险已变化，未执行；请查看新报价后重新确认」
- REV_EXHAUSTED「场地 %s 的布局版本号已用尽，不能再改布局」
- BAD_NONCE「布局交易编号格式错误，未执行」
- BAD_QUOTE_KEY「报价确认码格式错误，未执行」
- NONCE_CONFLICT「该布局交易编号已使用过，未重复执行」

**与检查单的出入，请统筹裁定（实现已按下列方式做）：**
1. `quote` / `apply` 都多一个 `eco` 参数（同 S1b 第 1 条），apply 的签名为 `apply(cat, eco, w, intent, nonce, confirmed_qk)`。
2. 新码 `BAD_NONCE`、`BAD_QUOTE_KEY`、`REV_EXHAUSTED` 是我起的名字：§6.1 第 1 行只写「具体拒绝」，第 8 行只写「rev 耗尽」。`NEEDS_RECONFIRM`、`NONCE_CONFLICT` 用的是检查单原名。
3. intent_hash 的文档定为 `{v:"layout-intent-1", field, items}`。检查单只说 Quote 带 intent_hash、规范 items 相同即为同一经济意图，没有给出文档格式。
4. 非 G / 坏 G 的 refund_basis 写成 `{policy:"fixed", paid_C, condition_class, refund_C}`。检查单只写「存实付价、类别与固定退款C」，`"fixed"` 这个 policy 名是我起的。
5. 日志里已有的 nonce，apply 一律报 NONCE_CONFLICT，不论 field / qk 是否相同：
   - §6.1 第 2a 行「返回原收据 replayed」以及第 0、2b、3、4、5 行都属于 Session（S3），Session 须在调用 apply 之前处理。
   - apply 中的这一步只是模型自我保护，防止同一 nonce 两次进入日志。
6. 第 8 行的拒绝理由全部列出（issues → 资金 → REV_EXHAUSTED），不只给第一条。
7. 带 issues 的 ok 报价也带 qk：UI 可以照常显示并确认，apply 在第 5 步拒绝。
8. 以下不在本批，留给 S3：
   - §7.2 的日志严格校验（字段 / 类型、≤32、t 范围等，位于 codec / world）；
   - 第 9 行的 `WorldStore.commit` 与发布。

   apply 只产出经过现有 `World.validate` 的候选。
9. A04 有一项用例构造了 catalog 改动（另一个 catalog_sha256、C1 价格 51 C），用后恢复，并核对恢复后 key 回到原值。
10. **采用记录。** §7.1 末段规定：本节被独立复核、并由统筹采用固定版本之前，旧规则仍是生效源；采用记录须列明覆盖 FT-01 第 178 行相关句、FT-02 §8.2 / §8.5 / U-05 / K-13 的具体条目。
    - 仓库中没有找到 FT01-FT07-BEH-0.2 的采用记录（`git grep BEH-0.2` 只命中检查单本身）。
    - 本批依据统筹「按 S0..S10 开工」的指令和 v0.2 基线实现，没有改 FT-01 / FT-02 文件。
    - 请统筹确认：开工指令是否已涵盖这次采用；记录是否需要补写、由谁补写。
    - 若不采用，受影响的是健康 G 的 refund_basis 和依赖它的用例：A03「100 tick 后同 key 应用」，A04「600 tick 自然磨损 key 不变」「维修后回到原 key」等。

**不在本批：** S3 的严格日志、签发 / 收据 / 状态 / 提交与 pending 重试（C 组），Session 与 UI 接入，S4 的图纸存储。

## 2. runner `tests/formal/ft07_model_runner.gd`（205 项）

S1b 的 146 项未改动：对 HEAD 的 diff 中，删除行只有两行注释。参考用例由本 run 重新生成（`a01-cases-v1.json`，sha256 `e5030815…`，3550 / 3678 / 212，与 S1a / S1b 相同）。世界来源同 S1b：从 bootstrap 出发，只用真实命令，手工设置的行或字段在检查名里标为 constructed。bootstrap 的设置命令使 F01 的 field_rev 为 8（不是 0）。

| 组 | 项数 | 内容 |
|---|---|---|
| A03 应用 | 40 | **混合方案。** 卖 R1，移动 G1 / C1，转 U1，买两台 C1，net 86 C。核对：ok 且新世界 validate 干净；入参世界与意图的 `var_to_str` 不变；ID 1..7 保留，新 C1 按目标顺序取 9、10，next 11；移动行取目标坐标，其余列全部不变；新行与 `World.new_device` 的 L0 行逐字段相同；coins = 估计值 = 原值 − 86 C；field_rev 8→9 只一次，A03 置位，F02 不动；收据即唯一日志项，且与日志不共用容器；编解码后仍有效。**不刷新列。** 维修中（热修）的 G1、L1 的 C1、热的 G4、有库存的 S1 同时移动，并新购一台 S1：moved [1,2,9,10]，bought [11]，net 300；各列不刷新；新 S1 是 L0 新行，不是 #10 的副本。**A03 与 rev。** A03 只因真实的锚点或朝向变化而置位；每笔 field_rev +1；恒等交易 net 0，什么都不动；已置位的不清除；33 笔恒等交易后 field_rev 为 8 + 33，日志保留后 32 条（最早的先丢），t 为整数。**nonce / key。** 日志中已有的 nonce 报 NONCE_CONFLICT；构造 t = 2^53−1；nonce 与 key 的 7 种坏格式。**再确认。** 卖 C1 #2 按 L0 确认后执行 `Commands.upgrade`：NEEDS_RECONFIRM，返回新 key 与 UPGRADE_LOSS；用新 key 再应用，退款 5 C，net −5。R1 被 `Commands.move` 移动后也报 NEEDS_RECONFIRM。健康 G1 按 36 C 报价，100 tick 后用同一 key 应用，按实际寿命结算。**资金与上界。** coins 0 时报 COINS_SHORT 36，什么都不改，返回报价；coins INT64_MAX 时卖 R1 报 AMOUNT_RANGE；经 apply 跑 §4.3 的例子：INT64_MAX、卖 G1 36 C、买 C1 50 C，得 9223372036840775807 µC；next id 2^53−3 时买两台，ID 连续，next 2^53−1，再买三台报 ID_EXHAUSTED；field_rev 2^53−2 时一笔到 2^53−1，下一笔报 REV_EXHAUSTED；F01 关闭、coins 0、rev 2^53−1 时依次报 FIELD_DISABLED、COINS_SHORT 50、REV_EXHAUSTED。**拒绝。** 意图自身的 OCCUPIED；intent 不是字典时报 UNKNOWN_FIELD null；构造 seq 0 的世界报 INVARIANT；新码都有自己的中文；全程没有改动传入的 bootstrap |
| A04 key / hash | 19 | **规范 JSON。** 键排序、无空白、整数精确（2^53−1）、不出现浮点形式。**§7.1 文档。** 构造 G1 #1 / C1 #2 / R1 #8，卖 G1 + C1，R1 移到 (9,9)，买 U1 (9,8)：key_doc 与 §7.1 的字面文档相同；qk 是其规范 JSON 的 SHA-256，catalog_sha256 等于已载 catalog 的值。G1 为 heat_broken（构造）时，卖出项改用 fixed basis，退款 0。**不含动态值。** 一个带四类风险、移动和新购的报价，其 key_doc 任何层都没有 coins / heat / life / 库存量 / seq / t / field_rev / funding 键；STOCK_LOSS 只写 nonzero。**必变。** 先用真实命令准备：`buy_expansion` E1、热修、三次 `Commands.move` 互换 C1 #2 / #9。之后以下各项都改变 key：同价同格换 kind、目标、朝向、对应 ID、等级、状态、维修类别、卖出 basis、paid_C、rules、content、库存类、issues。构造 catalog 改动也改变 key，恢复后 key 回到原值。**不变。** coins、热、寿命、t / seq / field_rev / 日志、其他场地、发电开关、暂停、优先级、不引起 issue 变化的研究和土地、库存量、items 顺序。自然磨损 600 tick 中，只要 G1 #1 仍为 ok，每个 tick 的两个 key 都等于 tick 0 的值。G1 寿命耗尽（normal_expired）后两个 key 都变，卖出改为 fixed，退款 0。`Commands.repair` 后 key 再变（维修类别）；6 tick 修好后（ok，life 599000 ms）两个 key 回到 tick 0 的值。**intent_hash。** 等于字面文本的 SHA-256；打乱顺序、过 40 tick、L1 世界（其 qk 不同）、coins 0、改图纸名都不变；换一个目标则变。**逐字段。** §7.1 每个字段改动都会改变 key；funding、合计和报价自带的 hash / key 字段不影响 key。健康 G1 卖出行的 refund_C 不在 key 中，非 G 的 C1 固定退款在。世界只通过卖出行的 paid_C / kind 进入 key_doc：把 G1 改成 life 1 ms、heat 5（构造），key 不变 |

## 3. 反例对照（`mutant <name>`）

**做法与 S1b 相同。**
- 每个反例只对当前叠加的 layout.gd 做一处文本替换，替换锚点在文件中只出现一次。改后的文件保存在 `drivers/mutants/`。
- 运行时传同一个 `--cases=`。
- 通过条件：runner 退出 1，failures > 0，没有解析或脚本错误。
- 运行后恢复叠加副本，再核对完整性，结果均为 unchanged。

叠加 v1–v3 的 layout.gd 是同一个文件，只有 runner 不同。因为 v3 改了 runner，m1–m9 又在 v3 上各跑了一次。重跑用 `name@v3`，标签加 `-v3` 后缀，不覆盖先前的结果。

| 反例 | 改动 | v2 失败项 | v3 失败项 | 代表性失败项 |
|---|---|---|---|---|
| m1-a03-unconditional | A03 无条件置位 | 1 | 1 | A03 只因真实锚点 / 朝向变化而置位 |
| m2-no-fifo-trim | 日志不截到 32 条 | 1 | 1 | 33 笔恒等交易 |
| m3-no-reconfirm | 去掉 qk 比较 | 2 | 2 | upgrade 后、`Commands.move` 后应报 NEEDS_RECONFIRM |
| m4-healthy-basis-refund | 健康 G 的 basis 带 refund_C | 7 | 7 | 100 tick 后同 key 应用；§7.1 文档；不变项；600 tick；维修后回到原 key；健康 G1 退款不在 key 中 |
| m5-stock-amount-in-risk | STOCK_LOSS 带实际库存量 | 3 | 3 | A05 的 S1 库存风险；没有库存量键；不变项 |
| m6-rev-not-advanced | field_rev 不加 | 5 | 5 | rev 8→9；编解码；+1；33 笔；REV_EXHAUSTED 边界 |
| m7-rev-plus-two | field_rev +2 | 5 | 5 | 同 m6 |
| m8-ids-skip | 新 ID 每次 +2 | 5 | 5 | ID 9、10 与 next 11；L0 新行；收据；2^53−3 起连续 |
| m9-move-refreshes-heat | 移动行的 heat_mH 置 0（所有行） | **NOT DETECTED**（脚本错误，只跑 174 项） | 12 | 混合方案不 ok；不刷新列；等 |
| m9b-move-refreshes-g-heat | 只对有 heat 的行置 0 | — | 2 | 不刷新列；移动后的定点值 |
| m10-no-lmax | basis 不带 lmax_ms | — | 2 | §7.1 文档；qk 字面值 |
| m11-coins-in-key | key_doc 带 coins | — | 7 | 100 tick 后同 key；§7.1 文档；不变项；600 tick；维修 |
| m12-receipt-shared | 日志项与收据共用容器 | — | 1 | 收据不与日志共用容器 |
| m13-intent-doc-version | intent 文档版本改成 layout-intent-0 | — | 1 | intent_hash 字面值 |

**m9 首跑未检出（结果原样保留）。**
- 原因：最初写的 m9 把所有被移动行的 `heat_mH` 都设为 0，但非发电设备的 heat_mH 是 null。于是 `World.validate` 拒绝候选（INVARIANT），apply 也拒绝。runner 在第 1099 行读取 null 收据的 `t`，发生脚本错误（`mutant-m9-move-refreshes-heat-stderr.txt`），只跑了 174 项。驱动据此判定 `NOT DETECTED; STOP`（engine_ok false）。
- 这既说明反例写得不准，也暴露了 runner 在收据为 null 时会崩溃。处理如下：
  1. 新增 m9b，只改有 heat 的发电设备，也就是真正的「移动刷新温度」。它在 v3 上检出，2 项失败。
  2. runner 改为收据为 null 时不再访问它（叠加 v3）。m9 在 v3 上重跑：12 项失败，没有脚本错误，检出。
  3. m1–m8 在 v3 上重跑，失败项数与 v2 相同。m10–m13 只在 v3 上跑过。

## 4. 运行一览（一次只跑一个引擎）

叠加文件：

| 文件 | HEAD（5bed0c9）中 | v1 | v2 | v3 |
|---|---|---|---|---|
| src/formal/model/layout.gd | 已跟踪（S1b `00e6d29d…`），修改 | `f87a7e89bdeda4d6…` | 同 v1 | 同 v1 |
| src/formal/ui/reasons.gd | 已跟踪（S1b `75ce9b36…`），修改 | `bbb0b663eda3d32b…` | 同 v1 | 同 v1 |
| tests/formal/ft07_model_runner.gd | 已跟踪（S1b `2ef21200…`），修改 | `2e659c70fb5753ef…` | `6970aac975ed90a3…` | `7cb1d4b8e8ade6ff…` |
| tests/formal/ft07_a01_ref.py | 已跟踪，未改 | `a65188aa…` | 同 | 同 |

- v1→v2 只改 runner 的两处期望：
  - A03 的 field_rev 改为相对起始值（bootstrap 为 8，不是 0）；
  - A04 的 doc3 改为买 U1，因为按 S1b 的精确对应规则，C1 目标会对应到已有的 C1 #2，变成移动。
- v2→v3 只让 runner 在收据为 null 时不再访问它。
- 产品文件在三个版本中逐字节相同。

**与 HEAD 逐字节一致。** 快照中 world、commands、tick、dec、econ、tech、codec、catalog、session、formal_main、field_view、thermal、buildings.json 和 ft07_a01_ref.py 在每次叠加时都核对过，与 HEAD 逐字节相同。工作区 field_view.gd 有未提交的美术改动，没有进入快照。

| 标签 | 版本 | 结果 |
|---|---|---|
| parse-ft07 | v1 | PASS |
| ft07-v1 | v1 | **NOT PASS，原样保留：** 205/8。失败的是 runner 期望，产品没有问题：4 项 A03 假定 field_rev 从 0 开始；4 项 A04 的 doc3 买 C1，被对应成 C1 #2 的移动，key_doc 与预期文档不符 |
| ft07-v2 | v2 | 205/0 PASS |
| mutant-m1..m9 | v2 加反例 | m1–m8 DETECTED，m9 NOT DETECTED（§3） |
| **ft07-v3** | v3 | **205/0 PASS（最终）** |
| mutant-m1..m9-v3、m9b、m10..m13 | v3 加反例 | 14/14 DETECTED（§3） |

**驱动有两个版本。** 每个标签的 `-argv.json` 都记录了 `wrapper_sha256`：
- parse、ft07-v1、ft07-v2 和 v2 上的 m1–m9 用 `773b9e2f4fc3…`；
- ft07-v3 及其后各次运行用 `a1461d037217…`，即提交的 `drivers/ft07_run.py`。

两者只差：新增 m9b（及说明 m9 问题的注释）、`name@tag` 标签后缀和对应的说明文字。gates、隔离和判定逻辑都没有改。旧版驱动文件被原地改写，没有单独保留，只有它的 sha 在 argv 记录中。

## 5. 隔离与完整性

- **sandbox。** 与 S1b 相同：引擎和参考脚本都在 `home-and-default-protection.sb` 下运行。HOME 内只允许读本 run 目录和固定引擎 app，只允许写本 run 目录。快照内只允许写 `.godot`。两个默认存档根都拒绝写入。
- **canary。** `home-canary.json` 记录读和写都被拒绝（`['r','w']`），canary 文件前后不变。
- **启动参数。** launch guard 从 3dc7983 的 git 中取出（`drivers/launch_guard.py`）。每个标签的 `-argv.json` 记录 guard_argv、实际的 sandbox-exec argv、叠加文件 sha、HEAD 一致文件 sha 和 wrapper sha。
- **门禁与核对。**
  - 共 56 份进程门禁记录：prepare、cases 各一份，27 个引擎标签前后各一份。全部 clear，零实例。
  - 27 份默认根比较都是元数据相同，且未读内容。
  - 27 份 `-input-integrity.json` 都是 unchanged。
- **快照不提交。** `source/` 是 HEAD 的 git archive 加叠加文件，可以按 `fixed-input.json` 逐文件核对（476 个文件）。

## 6. 复现

```
cd docs/verification/evidence/ft07/run-20261017T144137Z-a03a04
python3 drivers/ft07_run.py prepare        # 需要 source/ 不存在
python3 drivers/ft07_run.py cases          # → a01-cases-vN.json
python3 drivers/ft07_run.py parse ft07
python3 drivers/ft07_run.py run <label> ft07 "--cases=$PWD/a01-cases-v1.json"
python3 drivers/ft07_run.py reoverlay      # 工作区改动后重新绑定叠加（v2、v3）
python3 drivers/ft07_run.py mutant m9b-move-refreshes-g-heat "--cases=$PWD/a01-cases-v1.json"
python3 drivers/ft07_run.py mutant m9-move-refreshes-heat@v3 "--cases=$PWD/a01-cases-v1.json"
```

路径含空格，`--cases=` 必须加引号。

## 7. 文件

- `ft07-v3/result.json`：最终 205 项明细。`ft07-v3-*.json/txt` 为 argv、退出码、标准输出和错误、门禁、默认根与完整性记录。ft07-v1、ft07-v2 同样保留。
- `a01-cases-v1.json` 和 `-meta.json`：参考用例及生成记录。
- `mutant-*/result.json`、`mutant-*-mutation.json`、`drivers/mutants/`：反例对照，包括 m9 首跑的 stderr。
- `fixed-input.json`：快照提交、选择范围、全部快照文件的 sha、叠加历史 v1–v3、引擎 sha、主机信息。
- `drivers/ft07_run.py`（由 S1b 驱动改编，换了说明和 MUTANTS，加了 `@tag`）、`drivers/launch_guard.py`、`drivers/under-test-v1/`–`v3/`。
- `SHA256SUMS`：本目录全部提交文件的校验和（不含 `source/` 和 SHA256SUMS 自身）。另有同级目录 `../run-20261017T144137Z-a03a04-home-canary/own-marker.txt`。
