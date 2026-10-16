# FT-07 拖动与布局弹框事务——开工清单、影响面与实现计划 v0.1（预写）

> **状态：未开工。** 本文只列计划、接口草案、影响面和风险。没有写实现代码，没有运行 Godot，也没有改任何合同。
> 回报统筹后，等 §2 的前置条件逐项落定再动代码。
> FT-05 独立复核如有返修，优先处理返修，本计划顺延。
> 基线：分支 `feature/formal-f1-foundation` HEAD `769e5e7`（FT-03 已收口；FT-04 已收口；FT-05 在独立复核中）。

## 0. 输入（只读，本次已重算 sha256）

| 输入 | 路径 | sha256 |
| --- | --- | --- |
| FT-01 合同 v1.0.0（§4 退款、§8 输入与布局弹框、A03） | `research/2026-10-14-FT01-formal-content-contract-v1.0.0.md` | `c8053d6d9979d04b8c3d24e5eb733b8b69b306002febc12355ffc933e5c52e6c` |
| F1 方案（§3.4 布局弹框、§8 任务拆分 FT-07 行、§9 V6） | `research/2026-10-14-formal-first-playable-plan.md` | `10b50aa8c7fb047881714412d4047ae50f150158496a9ae309801c66aeccaae7` |
| FT-02 技术提案 v1.0.2（`79e814c`；§7 命令、§8 图纸与事务、§9 原子保存、§14 K 项与 FI 表） | `product/energy-factory-formal-f1/docs/FT-02-technical-proposal.md` | `558ad7f6007a24fbb01ee1e9d14e3e87ad0406badd7e180349daf1156b107e19` |
| FT-02 独立复核（IR-05） | `research/2026-10-14-FT02-independent-review.md` | `0bd8b51b5fb179950f6fb049264cf52b92bf4e2da24e22c191821c7b95deed00` |
| FT-02 PM 核稿（nonce 窗口、U-05、U-11） | `research/2026-10-14-FT02-pm-check.md` | `105947993c1ee5053ff7d0f27633fcc0d2910efc23239c084c43379599edb4f8` |
| M1 范围 A+（出售后置） | `decisions/2026-10-15-m1-scope-aplus.md` | `3d7dff1184e9e007b49bec495920ccbcbcb33c9f060109fa1deda14ba8b86257` |
| FT-03 开工清单（Q-01～Q-13） | `product/energy-factory-formal-f1/docs/FT-03-kickoff-checklist.md` | `f7cb35f76adac1077c96e00cabc5416c0166048361d336997e38175e328fdcb2` |
| FT-03 验证记录（保留项 R-18/V7、Q-05） | `product/energy-factory-formal-f1/docs/verification/FT-03.md` | `8931dab475dd3ec0562bd79804f2242db471b98f80e187efaca61643001318a4` |
| 任务板 | `tasks/F1-formal-playable.md` | `1bc2ccc8e03dad7ac7c42f761c2fb217931b0b2da84cb7f2564a581e082ada65` |

路径除标注外均相对 `reactor-idle/`。FT-01 v1.1 的几份提案（`research/2026-10-15-FT01-v1.1-*.md`）未生效，本文不引用；合同仍按 v1.0.0。

方案对 FT-07 的定义（方案第 210 行）：保存图纸、取消、应用；清楚列出多余和欠缺、报价和净交易金币校验；保留 ID、级别、热、维修；非法、缺钱或保存故障时不得半应用；先只做同场地，不顺带做跨场共享。验收见方案 V6（第 238 行）和 V7。M2 里程碑包含长按拖动和布局弹框（任务板第 34 行）。

## 1. 范围

**做（FT-07）**
- **拖动加固**。FT-03 已实现长按 350 ms 且移动 ≥6 px 的移动预览、R、右键/Esc、非法回原位、M 键移动、中键/Space 平移、滚轮缩放（`src/formal/ui/map_input.gd`）。FT-07 只补以下几项：
  - 按 PM 裁定补 Q-05 键盘选机；
  - 按 PM 裁定补 Q-08 边缘自动卷动；
  - 把 Q-06/07/09/13 由“提议口径”改为裁定口径；
  - 补真实输入证据（V7 / R-18）。
- **退款函数**：FT-01 §4 第 109 行，按实付价、剩余寿命和坏 G 计算。目前代码里没有任何出售或退款实现。
- **对应与报价**：纯函数。包括 FT-02 §8.2 的对应算法、逐行退款和采购、问题列表、风险标记、`quote_key`。
- **应用事务**：一条命令。包括 nonce 准入（含 IR-05 补的分支）、再确认、资金式、候选副本一次性卖出/移动/保留/买入/净结算、`field_rev+1`、写日志，然后原子保存。
- **`layout_txn_log` 的结构校验**（编解码和不变量两处），窗口 32 笔。
- **图纸存储**：独立文件、新名写入→读回→删旧、每个 id 取最新有效文件、U-11 限制、链接守卫（K-18）、故障注入。
- **布局弹框 UI**：
  - 全窗口模态，世界继续运行，告警仍可读；
  - 地图草稿、种类清单、缺/余/金额；
  - 保存图纸、应用、取消；
  - 再确认摘要；
  - 图纸失败和应用失败分开报。
- **A03 标记**：应用成功且至少一台锚或朝向变化时，置 `ach.a03_pending`。
- **新一轮文案**：`formal_main.gd:915` 现在写着“保留……图纸”，FT-07 之后才成真。图纸是独立文件，新一轮不触碰它们。

**不做**
- 跨场复制、共享蓝图、交易中升级（方案 §3.4）。
- 导入 demo 档时生成图纸（FT-01 §8.2）。
- A03 的“随后该场真实售电”判定与发奖。成就系统目前只有存储字段，`src/formal` 里没有判定代码，归属见 L-10。
- 独立的“出售/拆除”入口。归属待定，见 L-03。
- 22 内容和六场接入（FT-06），信息面板（FT-08），教学（FT-10），正式美术的新素材（FT-09 接入）。

## 2. 开工前置条件（逐项落定才动代码）

| # | 条件 | 现状 | 由谁定 |
| --- | --- | --- | --- |
| P-1 | **IR-05 补齐**。要补的是：图纸 `rules` 的必填位置和缺失处理；日志是否存 `field`；已签发未提交的 nonce 改意图时走哪个分支；成功、取消、重新报价时何时从“未结束”集合移除；外加三个用例。 | 未补。FT-02 v1.0.2 第 29 行写明“FT-07 前补齐”。本文 §7.2 给出草案，供写成 FT-02 v1.0.3 | Claude 起草 → 统筹指定复核方（K-12/K-13 原由独立测试会话审） |
| P-2 | **U-05 版本化**：运行中 G 的退款每 1.5–20 s 降 1 C，是否反复要求再确认。 | PM 已给方向（报价明示“按执行时寿命结算”，普通磨损不打断，结构/费用/风险变化才再确认，钱不够就拒），但与 FT-01 §8.2 现文不同。FT-02 第 436 行写明“FT-07 前待 PM 版本化补充、统筹记录后才生效”。它直接决定 `quote_key` 的组成，见 L-01 | PM 版本化 → 统筹记录 |
| P-3 | **出售归属**：独立出售/拆除命令放不放进 FT-07。 | M1 已把出售后置（`decisions/2026-10-15-m1-scope-aplus.md` 第 8 行），没有任务行认领。FT-07 无论如何要写退款函数和卖出行，见 L-03 | 统筹 |
| P-4 | **风险标记清单**。FT-02 第 382 行写的是“具体标记由 FT-07 定”。 | 本文 L-04 给出提议 | PM 确认 |
| P-5 | **FT-03 遗留裁定**：Q-05 键盘选机；Q-06/07/09/13 已按提议实现，待确认；Q-08 边缘卷动。 | 见 `FT-03.md` §5、§8.5 | PM |
| P-6 | **V7 真实输入通道**（系统级鼠标/键盘，或人工）。 | FT-03 未做（R-18）；M1 试玩时 Codex 的 CUA 通道出过异常 | 统筹 |
| P-7 | **`Crypto.generate_random_bytes`**。FT-02 第 408 行写着“未验证”。 | **已有在用证据**：`src/formal/save/world_store.gd:133` 的写者锁 token 就是 `Crypto.new().generate_random_bytes(16).hex_encode()`，凡是打开存储的测试都会走到。nonce 直接复用同一调用。复核时可把这一行从“未验证”改为“已在用” | 不需要裁定，供复核核对 |

P-1 和 P-2 不定，§7.1 的 `quote_key` 和 §7.2 的准入就没法定稿。P-3 只影响范围，不阻塞 S1–S3。

## 3. 影响面（代码现状，均为只读核对，行号以 `769e5e7` 为准）

### 3.1 已有、FT-07 直接复用

| 位置 | 现状 | FT-07 怎样用 |
| --- | --- | --- |
| `src/formal/ui/map_input.gd:9-13` | 状态 `IDLE/PRESS_DEVICE/MOVE_PREVIEW/KEY_MOVE/BUILD/PAN`；`HOLD_MS=350`、`DRAG_PX=6.0`；时钟可注入 | 场内拖动不改语义。草稿编辑用同一个状态机，换一个宿主（§8 的 `DraftHost`） |
| `map_input.gd:58/86/108/113/125/137` | `left_down` 按下格偏移；`motion`/`tick` → `_check_hold`；`left_up` → `_commit_move`（位置不变则不发命令） | 同上 |
| `map_input.gd:171/179/221/277/289` | 右键/Esc/失焦取消；`key()` 处理 Space、方向键、R、M、Enter；长按期间 `wheel()` 不缩放 | Q-05/Q-08 落在 `key()` 和 `motion()` |
| `src/formal/model/commands.gd:20` | `placement_reasons(cat,w,fid,kind,x,y,rot,self_id)`：mask、购地、重叠 | 草稿合法性检查；应用时整组落位后的最终校验 |
| `commands.gd:59` | `build`：扣 `purchase_C`、`next_device_id++`、`field_rev+1`、ID 上限检查 | 买入 L0 的规则一致，但要在同一候选副本里批量做，不能逐条调用 `build`（会逐条校验资金） |
| `commands.gd:83` | `move`：CAS（`STALE`/`NO_CHANGE`），保留全部列，`field_rev+1` | 匹配设备“状态整体保留”的语义一致。不能逐条调用：两台对换位置时中间态会撞格（R-03） |
| `commands.gd:184` | `upgrade` 不改 `paid_C` | 退款基数 = `paid_C`，升级费天然不进基数，符合 FT-01 第 109 行 |
| `commands.gd:279` | `adjacent_coolers` | 风险标记 `COOLING_CHANGE` |
| `src/formal/model/world.gd:14-18` | `COLS` 含 `paid_C`、`life_ms`、`status`、`repair`、`stock_mE`；`G_STATUS=[ok, normal_expired, heat_broken]` | 退款与风险标记的输入 |
| `world.gd:350` | 寿命上限 = `life_running_s × 1000` | 退款分母 |
| `world.gd:36/47` | 场记录 `ach.a03_pending`；新档 `layout_txn_log: []` | A03 标记；日志载体 |
| `src/formal/save/world_store.gd:312-390` | `commit`：锁 → seq 高水位 → `.pending` → 读回 sha + 解码 → 改名 → 保留 3 代；测试用 `fault{write,readback,rename}`（第 36 行） | 应用事务直接走这条保存路径；图纸存储照这套故障注入写法 |
| `world_store.gd:124/133` | 单写者锁；`Crypto` token | 图纸写入同样要求持锁；nonce 生成 |
| `src/formal/session/session.gd:173-213` | `submit`：仅 `ready` 接受 → 命令 → `World.validate` → `_save`；失败进 HALTED 并冻结候选，或进 READ_ONLY | 应用复用同一护栏，但返回值要带新报价和日志结果，所以单独开方法（§8） |
| `session.gd:241/274` | `_save` 失败冻结 `pending`；`retry()` 原载荷重存 | 应用保存失败后，重试走 `retry()`。日志项在冻结的载荷里，所以“同一 nonce 只成一笔”由载荷保证 |
| `src/formal/ui/confirm_dialog.gd` | 全窗遮罩 `MOUSE_FILTER_STOP`，`open(tag, head, lines, ok_text)` 可原地刷新，信号 `confirmed`/`closed` | 再确认摘要的样板 |
| `src/formal/formal_main.gd:861/867/921` | `_open_confirm`/`_fill_confirm`/`_on_confirm`：每次刷新都从实时世界重组 | 弹框里的实时刷新照此做 |
| `formal_main.gd:997` | `_unhandled_key_input`：有弹框时吞键，只放 Esc | 布局弹框挂进这条路由 |
| `formal_main.gd:1014-1107` | `h_*` 宿主函数（命中、占用、选择、预览、建造、移动、拒绝、提示、平移、缩放） | `DraftHost` 实现同一组接口 |
| `src/formal/ui/field_view.gd:198` | `set_world(w)` 由整个世界驱动绘制 | 弹框里放第二个 FieldView，喂“草稿世界”（世界副本，本场设备换成草稿项） |

### 3.2 缺口（FT-07 新增或修改）

| 位置 | 缺口 |
| --- | --- |
| `commands.gd`（全文 312 行） | 没有出售和退款。第 250 行的“no refund”说的是维修取消 |
| `src/formal/save/codec.gd:93` | `layout_txn_log` 只检查“是数组”：不查元素结构、长度 ≤32、nonce 唯一、`field` 合法（IR-05） |
| `world.gd:157` `validate` | 不涉及日志 |
| `world_store.gd:91/107` | `_guard`/`_scan_links` 只覆盖 `world-*`、隔离区、`writer.lock`。`blueprints/` 要加入链接扫描和逐次 I/O 守卫（K-18） |
| `session.gd` | 没有 nonce、已签发集合、布局命令、模态的概念 |
| `formal_main.gd` | 没有布局入口、没有弹框、没有卖出 UI |
| `map_input.gd` | 没有键盘选机（Q-05），没有边缘卷动（Q-08） |

## 4. 退款（FT-01 §4 第 109–110 行）

`refund_C(cat, d) = floor(paid_C × 0.10 × 系数)`，用整数实现为 `paid_C × num / (10 × den)`：
- 非 G：系数 1，即 `paid_C / 10`。
- G 且 `status == ok`：系数 = `life_ms / lmax`，即 `paid_C × life_ms / (10 × lmax)`。最大中间值约 6800 × 2.4×10⁶，远小于 int64 上限。
- G 且 `status ∈ {normal_expired, heat_broken}`：0。维修进行中的 G 状态仍是坏类，所以也是 0，见 L-04 的 `REPAIR_LOSS`。
- 升级费、维修费不入基数（`paid_C` 只在建造时写入）。

合同例子都要进测试：
- G1 L0 满寿命 36 C，半寿命 18 C，耗尽或热坏 0 C；
- G1 升过级仍按 360 C 计，退 36 C；
- S1 退 30 C，库存丢失。

## 5. 对应与报价（FT-02 §8.2，纯函数）

1. 先保留 kind、锚、rot 三者完全相同的现有设备。
2. 剩余设备按 kind 分组，按等级降序、id 升序；目标槽按 `y→x→rot` 排序；依次配对，每个 id 只用一次。
3. 多出的设备卖出，缺的槽买入 L0。
4. 逐行列出：id、等级、维修类别、来源→目标、退款或采购额、问题、风险。再给合计采购、合计退款、净额、预计余额。
5. 问题列表：
   - 草稿项越出 mask 或落在未购地：`LAND_UNPURCHASED`，不自动购地；
   - 科技未解锁：`TECH_MISSING`；
   - 场未启用；
   - 图纸只读（content/rules 不符）；
   - 设备 ID 将耗尽。
6. 有任何问题时只能预览，不能应用。

**落位检查是整组的**：在候选副本里先移除本场全部现有设备的占格，再一次放入最终集合（保留、移动、买入），最后对最终占格做一次全量检查。两台对换位置是合法的（R-03）。

## 6. 应用事务（FT-02 §8.3）

步骤：
1. 第 0 步 nonce 准入，按 §7.2 的表。
2. 在已提交 tick 上重算报价。`quote_key` 不同 → `NEEDS_RECONFIRM` 并附新报价，世界不变。
3. 资金式：`coins_uC + 退款合计×10⁶ ≥ 采购合计×10⁶`。不满足 → `COINS_SHORT` 并附差额，世界不变。合同例：20+36≥50 余 6；10+36<50 差 4。
4. 候选副本一次性完成：卖出、移动/保留、买入 L0（`next_device_id` 连续分配）、净结算、`field_rev+1`、日志追加、超过 32 笔挤掉最旧。若至少一台匹配设备的锚或 rot 变了，置 `ach.a03_pending=true`。
5. `World.validate` 全量校验 → `_save`。成功才换入内存。保存失败进 HALTED，`retry()` 原载荷重存，日志项随载荷，所以不会重复扣钱或退钱。

## 7. 与 FT-02 契约的接入点

| K 项 | FT-07 的落点 |
| --- | --- |
| K-11 命令在 tick 间执行、CAS、保存后换入 | 应用是一条命令，复用 `submit` 的护栏（§3.1） |
| K-12 图纸只含允许字段、独立版本、不覆盖写 | `blueprint_store.gd`（§8）；测试见 §9 B 组 |
| K-13 对应、quote_key、资金式、nonce 准入 | `layout.gd` 与 `session.layout_apply`；测试见 §9 A、C 组 |
| K-14/K-15 原子保存、故障屏障 | 应用不另写保存路径，走 `world_store.commit` + HALTED/retry |
| K-18 默认目录保护、链接守卫 | `blueprints/` 并入 `_scan_links`/`_guard`；测试一律隔离 HOME |
| FI 11 / 24 / 25（FT-02 第 1028、1041、1042 行） | 同 nonce 重放（含重启后）；第 33 笔挤出后重放；同 nonce 异意图 |

### 7.1 `quote_key` 组成（取决于 P-2/U-05）

FT-02 §8.2 现文：`sha256(规范 JSON{field, 对应表(id, 等级, 维修类别, 目标槽), 每行退款 C, 每行采购 C, 问题列表, 风险标记})`；不含现金、温度、寿命倒计时，库存只取“是否为零”。

- **按现文（U-05 选 a）**：运行中 G 的退款每降 1 C，`quote_key` 就变；卖出清单里有运行中的 G5/G6 时，大约每 1.5–1.8 s 就要求再确认一次。
- **按 PM 方向（草案，待版本化）**：
  - 运行中 G 的行在 `quote_key` 中只记类别 `"running_g_settle_at_execution"`，不记金额；
  - 非 G 和坏 G 的退款是定值，照旧计入；
  - 预览显示当前金额，并注明“按执行时寿命结算”；
  - 执行时用实际退款做资金式，不够就 `COINS_SHORT`，世界不变，同一 nonce 可在钱够后再提交；
  - G 由运行变为坏（类别变化）、维修类别变化、风险标记变化，都会改变 `quote_key`，从而要求再确认。

两种做法 FT-07 都不先实现，等 PM 版本化后照写。

### 7.2 IR-05 补齐草案（拟写入 FT-02 v1.0.3 §8，供复核）

**图纸必填字段**
- 字段：`format`、`schema`、`content`、`rules`、`blueprint_id`、`field`、`name`、`items`。
- 缺任何一个、多出未知字段、类型不符，都算**无效文件**：不加载、不当作最新代、在列表里提示“已忽略损坏图纸”。
- `content` 或 `rules` 与当前不同，算**只读**：可以看，不能应用，要等显式迁移。

**日志项**
- 结构：`{v:"layout-txn-1", nonce, field, quote_key, result, t}`。
- `field` 显式存储，不靠 `quote_key` 间接判断。
- `result` 只存可核字段：`{ok, net_C, sold:[id], moved:[id], bought:[id]}`。
- 编解码检查：元素结构、≤32、nonce 为 32 位小写 hex 且唯一、`field` 是已知场。

**准入转移表**

会话内存里的“已签发未结束”集合记作 `I`，`I[n] = (field, quote_key)`。日志窗口记作 `L`。

| 条件 | 结果 | `I` 的变化 |
| --- | --- | --- |
| (a) n ∈ L，意图相同 | 返回记录结果，不执行 | 移除 n（若在） |
| (b) n ∈ L，意图不同 | `NONCE_CONFLICT`，世界不变 | 不变 |
| (e) n ∉ L，n ∈ I，意图不同 **【新增】** | `NONCE_CONFLICT`，世界不变 | 不变（原意图保留） |
| (d) n ∉ L，n ∈ I，意图相同 | 执行 1–5 步 | 见下 |
| (c) n ∉ L，n ∉ I | `NONCE_UNKNOWN`，世界不变，界面重新报价并签发新 nonce | 不变 |

**从 `I` 移除的时机**
- 每次发布（提交成功并换入内存，包括 `retry()` 成功）之后，移除新日志里出现的全部 nonce。这保证 nonce 滑出窗口后命中 (c)，不会再成交。
- `NEEDS_RECONFIRM`：移除旧 nonce，为新报价签发新 nonce。
- 玩家取消或关闭确认摘要：移除。
- `COINS_SHORT`：保留（同一 nonce 同一意图可重试）。
- 保存失败进 HALTED：保留，直到 `retry()` 成功后按第一条移除。
- 进 READ_ONLY 或进程重启：`I` 清空（`I` 本来就不落盘）。

**新增用例**
- 已签发未提交的 nonce 换场地或换 `quote_key` → `NONCE_CONFLICT`。
- 取消后用同一 nonce 重放 → `NONCE_UNKNOWN`。
- 同一进程内第 33 笔把它挤出窗口后重放 → `NONCE_UNKNOWN`，不再成交。

## 8. 模块与接口草案（文件名为提议）

| 模块 | 接口 | 说明 |
| --- | --- | --- |
| `src/formal/model/layout.gd`（新） | `refund_C(cat, d) -> int`；`match(cat, w, field, items) -> Array`；`quote(cat, w, field, bp) -> Quote`；`apply(cat, w, field, nonce, qk, now_t) -> {ok, world, reasons, quote?, result?}` | 纯函数，不碰 I/O；`Quote = {lines, buy_C, refund_C, net_C, est_coins_C, issues, risks, quote_key}` |
| `src/formal/save/blueprint_store.gd`（新） | `list(field)`、`load(field, id)`、`save(field, id or null, name, items) -> {ok, id, error}`、`delete`（看 L-05）；`fault{write, readback, delete_old}` | 文件 `blueprints/<field>/<id>.<gen16>.json`，id 是 16 字节随机 hex；持写者锁才可写；U-11 全部限制；每次 I/O 前过链接守卫 |
| `world_store.gd`（改） | `_scan_links`/`_guard` 覆盖 `blueprints/` | K-18 |
| `codec.gd`、`world.gd`（改） | `layout_txn_log` 元素校验 | IR-05 |
| `session.gd`（改） | `layout_issue_nonce(field, qk) -> nonce`；`layout_drop_nonce(n)`；`layout_apply(field, nonce, qk) -> {ok, reasons, quote?, result?}` | 仅 `ready` 接受；内部复用 `submit` 的校验与保存段；(a) 分支不保存 |
| `src/formal/ui/layout_dialog.gd`（新） | `open(field)`、`close()`；内部有草稿 FieldView、种类清单、差额表、按钮（保存图纸 / 另存 / 应用 / 取消）、实时状态条 | 全窗模态；草稿编辑走 `MapInput` + `DraftHost` |
| `formal_main.gd`（改） | 布局入口按钮；弹框打开时禁用地图输入和其它经营按钮，键盘路由进弹框；每次发布后刷新报价 | “模态只阻断其它经营命令” |
| `map_input.gd`（改，视 PM 裁定） | Q-05 格光标选机；Q-08 边缘卷动 | |

**刷新节奏**：弹框打开期间，只在已发布的 `world.t` 变化或草稿变化时重算报价，不每帧重算。

## 9. 测试与证据计划

新增 runner：
- `tests/formal/ft07_model_runner.gd`
- `ft07_store_runner.gd`
- `ft07_session_runner.gd`
- `ft07_ui_runner.gd`

回归：ft03/ft04/ft05/m1 各 runner 全量重跑。

| 组 | 内容 | 对应验收 |
| --- | --- | --- |
| A 模型 | 见下方 A 组细目 | K-13、V6、C06 |
| B 图纸存储 | 见下方 B 组细目 | K-12、K-18、V6 |
| C 会话 | 见下方 C 组细目 | K-13、K-15、FI 11/24/25、V6、V8 |
| D UI | 见下方 D 组细目 | V6、FT-01 §8.2 |
| E 拖动 | 见下方 E 组细目 | FT-01 §8.1、V7 |
| F 包 | Mac 导出、包成员清单、验证 argv、默认目录递归 stat 对比、前后进程清零 | K-18、C08 |

**A 模型**
- §4 退款全部例子；
- 对应算法：
  - 确定性：同一输入、随机打乱设备顺序，结果一致；
  - 高等级优先保留；
  - 每个 id 只用一次；
  - 对换位置合法；
- `quote_key` 不随温度、寿命、现金、库存数量变化（库存零↔非零除外；运行中 G 的处理按 U-05）；
- 资金式 20+36 / 10+36；
- 匹配设备的 ID、等级、热、寿命、维修、库存逐列不变；
- `field_rev` 只加 1；
- A03 标记有无两种情况；
- 日志 FIFO 32；
- 问题列表使应用被拒。

**B 图纸存储**
- 只含允许字段：故意塞入经济字段的文件会被拒；
- 永不覆盖：旧文件在读回成功前字节和 inode 都不变；
- 故障注入 write/readback/delete_old；
- 最新一代损坏时回退到上一代有效文件；
- 32 份上限；
- 名称 trim 后 1–40 码点、拒绝控制字符；
- 解析前 256 KiB 上限；
- 缺 `rules` → 无效；
- content/rules 不符 → 只读；
- `blueprints/` 被替换为链接 → 拒绝；
- 只读模式下保存被拒。

**C 会话**
- 准入表五个分支，加上 IR-05 新增三例；
- FT-02 §8.3 原有六例，含重启后重放（在窗口内 / 不在窗口内）；
- 保存失败 → HALTED → `retry()` → 只成一笔，钱不重复扣也不重复退；
- 世界在弹框期间继续 tick；
- BANKRUPT/RECOVERING/READ_ONLY 状态下应用被拒。

**D UI**
- 弹框期间其它经营命令被阻断（仿 `ft03_ui_runner.gd:678` 的 `t_dialog_blocked`）；
- 草稿上长按拖动、R、建造、移除；
- `quote_key` 变了就显示再确认；
- 双击应用只成一笔；
- 图纸失败和应用失败的文案分开；
- 取消后存档目录和世界字节不变；
- Esc 的行为。

**E 拖动**
- 在 `ft03_ui_runner.gd:449` 的 t11 基础上补 Q-05/Q-08 的合成事件用例；
- V7 真实输入按 P-6 的安排做；
- 驱动按住时长一律用 OS 时钟，不用 `create_timer`（FT-03 驱动曾提前到期 316–342 ms）。

**纪律**
- 每次引擎运行前后做进程门禁；同一时间只跑一个引擎；HOME 隔离；结束时实例清零。
- 证据目录 `docs/verification/evidence/ft07/run-<UTC>/`，不收 `source/` 和 `__pycache__`。

## 10. 风险

| 编号 | 风险 | 对策 |
| --- | --- | --- |
| R-01 | U-05 未定就实现，`quote_key` 要返工 | P-2 定之前只做 S1 中与 U-05 无关的部分 |
| R-02 | UI 把一次应用拆成多条 buy/sell/move | 只暴露一条 `layout_apply`；runner 断言一次应用只产生一代存档 |
| R-03 | 逐台移动时中间态撞格，导致合法的对换被拒 | 整组落位，最后统一检查（§5） |
| R-04 | 已签发集合只在内存，崩溃窗口内有歧义 | 提交点就是改名成功；重启后 `I` 为空，只认日志（窗口内返回记录结果，否则 `NONCE_UNKNOWN`） |
| R-05 | 弹框期间 tick 继续，自动维修（T2）会改变维修类别，导致反复再确认 | 这是合同要求的再确认，不屏蔽；在摘要里说明原因（`field_rev` 只用来解释原因，FT-02 §8.4） |
| R-06 | HALTED 期间弹框仍开着，玩家以为已应用 | 弹框显示保存故障并给出重试入口；`retry()` 成功后按 nonce 查日志，显示“已应用” |
| R-07 | 图纸目录是新的 I/O 面，可能绕过 K-18 | 并入 `_scan_links`/`_guard`，每次 I/O 前检查；测试用临时替身目录 |
| R-08 | 草稿 FieldView 和主 FieldView 共享状态 | 用独立实例，喂草稿世界副本；不与主视图共用选择和预览 |
| R-09 | 报价重算的开销（每个已发布 tick 一次） | O(本场设备数)；V09 测量方式下对 784 台规模补一次测量（只测不改） |
| R-10 | 真实输入（V7）仍然缺证据 | P-6 |
| R-11 | 合成事件不能代表真实鼠标的长按抖动 | 列入 V7 人工或 CUA 项；不在报告里声称已覆盖 |
| R-12 | 出售归属未定，导致退款和风险逻辑写两遍 | `refund_C` 和风险标记放在 `layout.gd` 公共部分，将来的独立出售直接复用 |

## 11. 待决项（不猜；开工前或开工时由对应方定）

| 编号 | 事项 | 提议 | 决定方 |
| --- | --- | --- | --- |
| L-01 | U-05：运行中 G 的退款是否进 `quote_key` | 按 PM 方向，见 §7.1 草案 | PM 版本化 → 统筹记录 |
| L-02 | IR-05 补齐稿的复核方 | §7.2 写成 FT-02 v1.0.3，交原 K-12/K-13 复核方 | 统筹 |
| L-03 | 独立出售/拆除放哪里 | (a) FT-07 顺带做 `sell(id, expect_status)` 和确认框，复用 `refund_C` 和风险标记；(b) FT-07 只做应用里的卖出行，独立出售另行分派 | 统筹 |
| L-04 | 风险标记清单 | `STOCK_LOSS`：卖出的储能库存非零。`COOLING_CHANGE`：任一保留 G 的相邻散热设施集合变了。`CHAIN_BREAK`：N1–N4 任一级、全部用电端或全部科研由有变无（FT-01 第 78 行：网段连接不看地面相邻，所以按级别有无判断）。`UPGRADE_LOSS`：卖出的设备等级大于 0。`REPAIR_LOSS`：卖出的设备正在维修。全部计入 `quote_key` | PM |
| L-05 | 图纸的保存、另存、删除语义（有 32 份上限） | 保存 = 同 id 新一代；另存 = 新 id；删除需确认；暂不做改名 | PM |
| L-06 | 有问题的草稿能否保存 | mask 内且不重叠才能保存；未购地和科技问题允许保存但要标出，应用时拒绝 | PM |
| L-07 | 打开弹框时草稿的初值 | 默认取本场当前布局；可以从已存图纸中选一份载入 | PM |
| L-08 | Q-05 键盘选机（FT-03 遗留） | FT-03 提议：格光标、方向键、Enter 选中、M 移动、出视口自动卷动 | PM |
| L-09 | 确认 Q-06/07/09/13；决定 Q-08 边缘自动卷动 | 现行实现见 `FT-03.md` §5 | PM |
| L-10 | A03 “随后该场真实售电”的判定和发奖归谁 | FT-07 只置 `a03_pending`；判定归成就系统（M3 的 6 个成就样例） | 统筹 |
| L-11 | V7 真实输入通道 | 系统级输入，或人工小抄项 | 统筹 |
| L-12 | 弹框里显示哪些告警和状态 | 至少显示会话状态（保存故障、只读、破产）和本场停电或过热告警 | PM（与 FT-08/FT-10 协调） |

## 12. 开工顺序（收到通知、前置条件落定后）

| 步 | 内容 | 依赖 |
| --- | --- | --- |
| S0 | 基线：记录 HEAD 和 runner 全绿；进程门禁 | — |
| S1 | `refund_C`、对应算法、问题列表、风险标记（纯函数）+ A 组 | L-04 |
| S2 | `quote_key` 与 `apply` 纯函数 + A 组剩余 | P-2/L-01 |
| S3 | 日志结构校验（codec/validate）+ 会话准入与 `layout_apply` + C 组 | P-1/L-02 |
| S4 | `blueprint_store` + 链接守卫 + B 组 | P-1、L-05 |
| S5 | 弹框骨架：模态、阻断、状态条、草稿 FieldView、`DraftHost` | L-07、L-12 |
| S6 | 差额表、再确认摘要、应用和失败文案 + D 组 | S2–S5 |
| S7 | 拖动加固：Q-05/Q-08 + E 组合成部分 | L-08/L-09 |
| S8 | A03 标记；新一轮文案核对 | — |
| S9 | 全量回归、Mac 包、证据目录、`docs/verification/FT-07.md` | — |
| S10 | V7 真实输入（按 L-11 的安排）→ 交 PM 验收 | L-11 |

S1 和 S4 中与待决项无关的部分，可以在裁定期间先做，但要等统筹放行。

## 13. 本稿未做的事

- 没有写或改任何产品代码和测试代码，没有运行 Godot，没有导出包。
- 没有修改 FT-01、FT-02 或任何合同。§7.1、§7.2 只是草案。
- 没有决定 U-05、出售归属、风险标记、Q-05/Q-08。
- 不涉及 FT-05 的复核对象，也不涉及 `docs/verification/FT-05.md` 的处理。
