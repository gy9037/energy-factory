# FT-08 v0.2.1 独立验收复核（最终对象）

日期：2026-10-19。角色：验收-DeepSeek，模型 `ollama-cloud/deepseek-v4.1-flash:1017`，session `term_31c1e6e9-496f-4c99-b727-09fda88d430c`。**总体判定：设计条款通过（R1/R2/R3/R02-PUB 闭合；R4/R5/R6 条款已闭合）；整体采用保留（待统筹采用记录与后续实现/实测）。** 未发现需要返修设计主体的 P1/P2；仅有 2 项 P3 文档一致性修正。本报告不改产品、不跑游戏、不关闭任务、不放行 M2。

## 1. 固定对象与独立性

| 对象 | 实算身份 |
|---|---|
| v0.2.1 合同 | `research/2026-10-19-FT08-structure-outline-v0.2.1.md`，80,940B／497 行，SHA256 `eea2199b8b96ada6496c3d7eb53e1934199ba7e88d791d686f11b5316fb88084`。 |
| v0.2.1 交接 | `research/2026-10-19-FT08-v021-handoff.md`，10,104B／59 行，SHA256 `5e1ab2b78701e3309f0906f0b31b484fd51a56406056b847b75c4aa6745ea927`。 |
| 技术提案 v0.1.2 | `research/2026-10-19-FT08-technical-proposal.md`，78,668B／476 行，SHA256 `4c15571b26272da8014933827bee5da4f499759fae19bc7089c4bcb59c500ef8`。 |
| 产品基线 | `e6b4eb08d65fd101a25024be6bf76e645ed8a76d`；`git status --short -uno` 为空；未跟踪历史材料未审计。B1 已关闭。 |
| 内容基线 | 五 JSON hash 与 v0.2.1 表一致：buildings `d074de16…572f`、fields `bd4fbfd4…ec12`、technology `5c5515d6…2980`、economy-time `03ad6824…ee5`、reference-cases `4f09c128…886d`。 |
| 旧对象 | v0.2 `67f6c848…adc62`、旧交接 `aa30f6c0…5867`、技术 v0.1.1 `1c7300c1…21c01` 均按交接保留，未被原位覆盖。 |

方法：只读 v0.2.1、交接、技术 v0.1.2，以及 `session.gd`、`commands.gd`、`layout.gd`、`flow.gd`、`tick.gd`、`operating_step.gd`、`econ.gd` 和五 JSON；未启动引擎／游戏／runner／GUI，未读用户档，未改产品、合同、证据或任务状态，未 commit。未把 PM／Codex 结论当验收证据；本稿只做设计合同与源码一致性核对，不是实现或运行验收。

## 2. 结论摘要

- **R1 接口表：闭合。** §13.1–13.5 是唯一公开接口源，10 个方法、`ok`／`null`、`Cell`／`count`、`TargetSummary` 19 键、`ObservationView` 14 根键、`CashEvent` 14 键、`queued:int`→通知 `id` 均有定义；技术 v0.1.2 已按同表同步。
- **R2 观察/现金：闭合。** `ObservationView` 根键与 `latest_step.selected_actual`、`window60`、`open_cash`、`recovery_summary`、`completeness` 已固定；`CashEvent` 使用 `amount`＋`unit`，RP 单独 `uRP`；实际金额来源、恢复聚合另列、R02-PUB 核心先捕获、派生可分帧，均已写明。
- **R3 预算：闭合为设计上限。** §8.1 明确 48／41／14→55／62／344／386；§8.2.1 明确观测占用现有 `budget_us=8000` 同一墙钟截止域，不追加 8ms；A/B/C、p95/max、JSON/堆和首次 50ms 测量法齐全。**这是待实现/待测目标，不是性能 PASS。**
- **R4/R5/R6：条款闭合，采用记录未闭合。** §14.2 已给出 R4（O08-01/02 纳入 FT-08）、R5（六场别名）、R6（C 门禁/FT-06/10 完成边界）的拟采用文字；仍需统筹正式记录版本/hash/范围，PM 未自行采用。
- **固定价/C/IR08-06/07：通过。** 固定价为只读六时段；C 门禁为 FT-08/06/10 完成后再出 M2；IR08-06 只做 C/G 合计不造逐边量，IR08-07 不把科研耗电×价当损失收入。
- **未发现 P1/P2 设计返修**；仅 2 项 P3 文档一致性：交接 §4 对技术 §4.5 的“仍有一句旧符号式”已过时；v0.2.1 §6.2 的人类费用口径建议标注“费用绝对值”，避免与 §13.4 有符号公共键混用。

## 3. R1：唯一接口表（10 方法）

| # | 方法 | 关键返回／语义 | 判定 |
|---|---|---|---|
| 1 | `Commands.field_enable_reasons(cat,world,fid)` | `Reason[]`；未知场单独 `UNKNOWN_FIELD`。 | 闭合 |
| 2 | `Commands.enable_field(cat,world,fid)` | `{ok,world,reasons}`；只有 `world`，无 `world_candidate`；成功候选、失败原 world。 | 闭合 |
| 3 | `Session.field_enable_quote(fid)` | `ok/reasons/fid/enabled/fee_C/initial_cells/initial_cell_count/required_tech/missing_tech/coins_uC/catalog_identity`；`Cell` 0 起算，y→x，F02=64；未知标量 null。 | 闭合 |
| 4 | `Session.submit("enable_field",[fid])` | 原 `ok/reasons`，实际排队才 `queued:int`；不泄露候选 world。 | 闭合 |
| 5 | `Session.sell_quote(fid,device_id)` | `ok/reasons/field/device_id/quote/stock_current_mE/target_summary`；非储能 stock null；外层 `ok` 不点亮成交。 | 闭合 |
| 6 | `Session.sell_issue_nonce(fid,device_id,shown_qk)` | 增加 `nonce/quote/target_summary`；不新增“资金必须充足才签发”门。 | 闭合 |
| 7 | `Session.sell_apply(fid,device_id,nonce,confirmed_qk)` | `ok/reasons/receipt/replayed/quote`；仅实际排队加 `queued:int`；旧 L 重放 `quote=null`。 | 闭合 |
| 8 | `Session.sell_drop_nonce(nonce)` | `ok/reasons`；拒绝取消的 `QUEUED` 不新增 `queued` 键。 | 闭合 |
| 9 | `Session.observation_view(fid,selected_id=0)` | `ObservationView`；未知场/非法 ID/外场选择有原因；无可信 world 时根 ok=false 且块为 null。 | 闭合 |
| 10 | `Session.cash_events(before_cursor=null,limit=32)` | `{ok,reasons,events,next_cursor,truncated,epoch,segment_id,publication_id}`；limit 1～64；非消费。 | 闭合 |

其他 R1 点：

- **`ok`**：查询 `ok` 只表示“本次查询无理由拒绝”，不代表成交/签发/保存；嵌套 `quote.ok` 与资金另看。签发不新增资金门；apply 仍按最新校验。**闭合。**
- **`null`**：所有必列键存在；未知费/库存/检查点/目标用 null，不用 0 假充；未知场 cells=[]/count=0。**闭合。**
- **`Cell`/`count`**：`initial_cells` 为 0 起算 `{x,y}` 数组，mask 字符 0 格按 y→x、唯一、count 等于数组与 Catalog 初地数；F02=64。**闭合。**
- **`TargetSummary`**：19 键（field/device_id/kind/display_name/level/anchor/rot/cells/status/gen_on/repair_kind/repair_paid_C/life_ms/heat_mH/stock_snapshot_mE/refund_C/risks/quote_key/snapshot_t）；由同一报价世界与 quote 构建；快照与实时分开；非 G / 非 S 用 null，G 未修 repair_paid_C=0。**闭合。**
- **`ObservationView`**：14 根键（ok/reasons/epoch/segment_id/publication_id/world_t/checkpoint_t/state/current_config/latest_step/window60/open_cash/recovery_summary/completeness）；`selected_actual` 只在 latest_step 内；无 `current_field/device_actual` 根别名；子键已定义。**闭合。**
- **`CashEvent`**：14 键（epoch/segment_id/event_serial/publication_id/source/t_begin/t_end/kind/scope/device_id/nonce/amount/unit/cursor）；不再使用 `signed_amount_uC/origin`；12 C＋2 RP，单位固定。**闭合。**
- **`queued`/`queue_id`**：现 `_enqueue` 返回 `queued:int` 与 `QUEUED.arg`，`_qres` 通知 `id` 等于该整数；`queue_id` 只是 UI 本地别名，不是公共键、不是第二队列。**闭合**（已核源码 `session.gd:310-322`）。

## 4. R2／R02-PUB：观察、现金与发布先后

### 4.1 观察与现金

- **唯一所有者**：Session `observations`；四页读同一版本；`formal_main` 继续唯一排空 `take_command_results`/`take_recoveries`；页面不得抢消费。**闭合。**
- **窗口**：最多 60 个真实完成且发布的在线秒桶；每场 n；`global_n` 桶数；0/1/59/60/61、同帧多发布、新场 n=0、暂停仍计、导航不清、加载/新轮清、恢复不混入。**闭合。**
- **当前秒**：`open_cash(T)` 立即显示、不入均速；下一成功 tick 并入桶；保存失败保留已发布命令；恢复 opening 包含旧 open_cash，不重复。**闭合。**
- **恢复**：固定采用聚合另列，不做恢复尾 60；每批真实 tick 固定分类合计，成功发布才入 episode；在线恢复后 n=0 重新累计；无假样本。**闭合。**
- **实际金额来源**：售电用 `out.income_uC` 和逐客户；维修用实际 `paid_C`（手动/自动 ID），非数量×现费率；`aid_grant`/`aid_repair` 分开；build/upgrade/land/field_enable 用执行时实际费；layout_buy/refund 与 single_sale_refund 用实际 quote 毛额，不用净额/余额差；research gain/spend 用 uRP。**闭合。**
- **有符号字段**：§13.4 明确 `amount` 为规范有符号串，维修/购置为负，收入/退款为正；`research_spend` 为负 uRP。技术 v0.1.2 §4.5 已改为同一口径，示例 0.90C 售电＋3C 维修 = −2.10C。**闭合。**
- **有界累计**：64 位十进制、不交给 int64 `Dec.parse`；均值分子/分母；明细 256 条，分类合计不受裁剪；cursor 过期返回 `CURSOR_EXPIRED`。**闭合。**

### 4.2 R02-PUB 发布边界

v0.2.1 §5.2 的四步（预捕获核心→一次接纳→核心失败 gap→仅派生分帧）与技术 v0.1.2 §4.1.1 一致：

1. 普通在线在 `world`/`last_step` 覆盖前捕获；命令在 `paid_C`/报价仍可读时捕获；保存路径在 commit 前冻结侧车；恢复每个真实 tick 先合入私有批合计。
2. 成功发布时同一不可重入边界接纳核心桶/分类/open_cash/恢复合计及高水位，再发 changed、允许下一业务；不先推进多个 world 再补账，不持逐发布 raw 报告队列。
3. 核心捕获失败不阻塞/回滚业务，记 gap、缺失边界，以可信 world 金币/RP 开新 segment，n=0；不补零/猜分类；保存未成功时 gap 随候选等待。
4. 仅设备/页面派生可分帧，最多一份最新源/准备任务＋一份旧 DTO；不读被覆盖的 `last_step`/活 world 拼历史；核心不可分帧。

**闭合。** 这也回应了现源码 `last_step` 只末步、`last_report` 批聚合、`take_*` 消费性、自动维修只给 ID、布局回执只有净额等缺口。

## 5. R3：预算 48/41/14→55/62/344/386 与 8000µs

- **槽数**：§8.1 明确 48 是每场经营标量**上限**，41 是当前已定义，14 是另计的 12C＋2RP；当前每场 41＋14=55，预留 48＋14=62；六场＋global 当前 344、预留 386。`presence/身份/封套/余额`另计，不藏进槽数。技术 v0.1.2 §7.1 同公式。**闭合。**
- **字节**：每桶≤48KiB、60 桶≤2.8125MiB；每标量保守≤104B、386 槽约 40,144B；最新逐座≤5MiB；总 JSON≤16MiB；静态堆增量≤64MiB；DTO≤512KiB。**可作为设计上限；未实测。**
- **8000µs**：§8.2.1 选定“占用同一墙钟截止域，不预约追加 8ms”：核心同步捕获/接纳消耗原 `budget_us=8000` 的时间；不重置/延长 deadline、不改队列/tick/保存/时间锚；派生只用剩余时间或后续帧；p95 8ms/max16ms 是新增总成本上限，不是额外额度；核心不能完整完成才 gap，模型本来慢不算漏采许可；常规 gap 不算达标。**闭合为设计约束。**
- **测量**：A/B/C、20 预热、≥100 原始样本、p95=ceil(0.95N)、max、JSON/堆、首次 50ms 累计 CPU、真实可见延迟、pending/队列/推进延迟；不拿 A1 旧豁免抵账。**方法闭合；结果待实现。**
- **注意**：本项是**待实现/待测目标**，不是性能 PASS；预算超限或常规 gap 是返修，不是验收通过。

## 6. R4／R5／R6：条款闭合，采用记录未闭合

| 条件 | v0.2.1 文本 | 状态 |
|---|---|---|
| **R4／O08-01＋O08-02** | §14.2：独立单售纳入 FT-08，执行 §4/§13 共享事务；在线 60 秒/现金/恢复观测按 §5～8/§13；不是 FT-07 布局弹框替代；未验不得称设备/账目页完整。若改单列，须正式范围/M2 依赖变更及新 hash。 | **合同文字闭合；采用记录待统筹。** |
| **R5／O08-03** | §14.2：采用 F01田野小镇/F02草原牧地/F03针叶林地/F04山城街区/F05滨海港湾/F06江边城区六别名；Fxx/原 JSON/mask/价格/存档身份不变；未采用保持统一旧名，不半页新旧；候选净地/G1占格不一并采用。 | **合同文字闭合；采用记录待统筹。** |
| **R6／C 门禁／FT-06/10** | §14.2：不先交部分用户 M2；FT-08 四页＋单售＋观测实际完成；FT-06 22/16/6/17＋6 成就，F01/F02 自然主线、后四场合法夹具基础可玩；FT-10 可跳过/复看/进度真实的教学、设置、帮助；三任务经适用链后统筹组织新包/用户 M2；M3/平台/原生/真人保留。 | **合同文字闭合；采用记录待统筹。** |

**注意**：R4/R5/R6 是供统筹记录的“拟采用文字”，不是 PM 已采用，也不等于用户新批准或实现通过。采用记录必须固定 PM v0.2.1 与技术 v0.1.2 的实际 hash，不能只写“按最新版”。**采用条件未闭合。**

## 7. 固定价、C 门禁、IR08-06/07

- **固定价**：§1.2、V08-05、§13.4 与技术 §6.4 一致：只读现有六时段固定价/日照/需求/优先分配；显示当前/下一确定时段；无 U-05 动态价、价格编辑/滑杆、价格—效率关系、高价客户优先、新报价规则；五 JSON/规则不变。**通过。**
- **C 门禁**：v0.2.1 §10.1/§14.2 R6 与用户 C＋固定价一致：FT-08/06/10 完成并过适用链前不交部分 M2；B1 已关闭但旧 4194d26a 包不含 B1，新包须重导/绑定；A1 只豁免旧 P-5，C2 原生遗留归 FT-11；M3/平台/真人保留。**条款通过；采用记录待统筹。**
- **IR08-06**：§7.1：C 行本机总能力/已分/剩余；G 行全部相邻 C 合计受冷；关系线/ID 只表示真实正交接触；不造逐 C→G 边量；当前几何与上一经营秒实绩分时点；`field_rev` 非唯一失效键，priority/repair/gen_on/科技代次另失效。**通过。**
- **IR08-07**：§7.2：展示实际科研耗电/RP 与未满足售电请求，不把科研耗电×现价叫“少赚”；固定反例产 24、需求 5、科研 6、实售 5、弃 13，取消科研仍最多售 5。**通过。**

## 8. P3 文档一致性修正（不影响设计主体）

| ID | 位置 | 问题 | 建议 |
|---|---|---|---|
| **D1/P3 交接过时** | `2026-10-19-FT08-v021-handoff.md` §4 | 交接称“技术稿仍有 1 句 `sale_income−repair_normal−...` 需同步”；但最终技术 v0.1.2（`4c15571b…0ef8`）§4.5 已改为 `sale_income + repair_normal + repair_thermal + aid_repair`，并有 −2.10C 反例。该句对最终对象已不成立。 | 更新交接 §4 为“已在 v0.1.2 修正”，或采用记录只引实际 v0.1.2 hash，不再要求执行者修一句已修正的文案；不重开设计。 |
| **D2/P3 人类公式标签** | v0.2.1 §6.2 | §6.2 用“售电收入−普通维修−热维修−救助”的人类费用口径；§13.4 的公共 `repair_*` 已是负值，必须相加。两处不矛盾，但同一文档可能被实现误读。 | 在 §6.2 公式旁加“费用取正数绝对值的人类口径；公共有符号键见 §13.4，维修键直接相加”。不改经济规则。 |

这两项是文档级收口，不是 P1/P2 设计返修，也不阻塞 R1/R2/R3 的条款闭合；但采用记录/交接应避免保留过时说法。

## 9. 事实与限制

**已验证（静态）**：三对象 hash/字节/行数；产品 HEAD/跟踪树；五 JSON hash；`_enqueue` 返回 `queued:int`、`_qres` 通知 `id`；`layout_apply` L 先于状态/目标；`layout_issued` 单未决；`QUEUE_MAX=16`；`TXN_LOG_MAX=32`；`Layout.apply` 只在 moved 非空置 A03；`last_step` 仅末步、`last_report` 批聚合；`Flow` ID 数组/N 合计；`OperatingStep` auto_repairs/first_aid 字段；`field_rev` 在 priority/repair/gen_on 不增；`Thermal` 无逐边矩阵；`Commands` 无 sell/enable；`budget_us=8000`。

**推断（高置信）**：R1/R2/R3/R02-PUB 的条款可直接进入实现；接口表已足够防止两稿分歧；预算/性能/内存仍需实现后实测；R4/R5/R6 不记录会导致范围/别名/C 门禁不可判；技术 v0.1.2 已修正的符号式不应再被交接当成返修项。

**假设/待验证**：技术 v0.1.2 的实际实现映射；FT-06 启用接口落地；预算/内存 A/B/C 实测；单售共享守卫/旧收据实现；原生/真人/Windows；M2 新包。

**限制**：本报告是设计合同复核，不是实现/运行验收；未启动引擎/游戏/native；未读真实用户档；未改产品、合同、五 JSON、证据或任务状态，未 commit。v0.2.1 仍是待采用固定稿，不是开工许可。

## 10. 交接结论

- **设计条款：通过。** R1（10 方法/唯一表/ok/null/Cell/count/TargetSummary/ObservationView/CashEvent/queued）闭合；R2（观察/现金/恢复/实际金额/R02-PUB）闭合；R3（55/62/344/386、8000µs 占用、测量法）闭合为设计约束。
- **整体采用：保留。** 仅剩 R4/R5/R6 的统筹采用记录、技术 v0.1.2 最终 hash 锁定，以及实现/预算/原生/真人/Windows 的后续证据；这些不是设计返修。
- **建议**：统筹在采用记录中固定 v0.2.1 `eea2199b…8084`、技术 v0.1.2 `4c15571b…0ef8`，记录 R4/R5/R6；更新交接 §4 的过时符号句；进入实施后按 V08-01…15、V08-14 预算和 R02-PUB 反例取证。PM/DeepSeek 不代统筹采用，不关闭 FT-08 或放行 M2。

绝对路径：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-19-deepseek-ft08-v021-review.md`。
