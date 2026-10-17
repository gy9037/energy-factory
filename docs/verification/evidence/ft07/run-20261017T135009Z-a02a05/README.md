# FT-07 S1b：布局意图规范化、确定对应、最终放置、错误分层与风险（A02 / A05）

- **执行：** Claude（claude-opus-5-5），会话 term_69db86ce-5450-4175-9ae7-400dc9a33cdb，2026-10-17。
- **依据：**
  - `docs/FT-07-kickoff-checklist.md` v0.2 @ b697872（已采用为基线）：§5.1 意图与报价、§5.2 风险、§9 A02 / A05。
  - 统筹开工指令：按 S0..S10 开工，分批提交，每批包含实现、测试和证据。
- **性质：** 执行者自测证据，不是验收结论。不自验收、不合入、不关任务。
- **快照：** df6e79abf0f779f7a7a7250a2100802e67a5eb96（S1a），叠加本批 4 个文件（§5）。
- **结论：**

  | 项 | 结果 |
  |---|---|
  | 最终运行 `ft07-v2`（叠加 v1） | **146/0 PASS**（A01 63 项保持全绿，新增 A02 58 项、A05 25 项） |
  | 反例对照：8 个故意改错的 layout.gd | **8/8 被检出**（§4） |
  | 隔离与完整性 | prepare、cases 和 11 次引擎运行（每次前后各一份）共 24 份进程门禁记录，均为零实例；默认根元数据前后相同；快照输入不变；HOME canary 读写都被拒绝 |
  | 产品代码 | 只改 `layout.gd`、`reasons.gd`。commands / world / session / UI 未改，Session 与 UI 仍未调用 layout.gd |

## 1. 本批范围

**`src/formal/model/layout.gd`（在 S1a 上追加，纯静态函数，不改入参）。**

- `normalize_intent(cat, field, items)` → `{ok, field, items, reasons}`（§5.1 第 1 项）：
  - 输出的 items 是新建的 `{kind,x,y,rot}`，按 kind → y → x → rot 排序，与调用方的顺序无关。
  - 理由全部列出，不只给第一条，顺序为：
    1. `UNKNOWN_FIELD`（单独返回）；items 不是数组时 `BAD_ITEM null`；
    2. `BAD_ITEM i`：第 i 项（输入下标）不是恰好 kind / x / y / rot 四个键，或 kind 不是字符串，或 x / y / rot 不是整数；
    3. 再按排序后的顺序逐项给出 `UNKNOWN_KIND`、`BAD_ROTATION`、`OUT_OF_FIELD 项`、`TERRAIN 项`；
    4. 最后是 `OCCUPIED {a, b}`：每一对共用场地格的目标一条（完全重复也算），a 在排序中先于 b。
  - 锚点在场地外时先拒绝，不再生成格子，所以 ±2^62、INT64_MIN / MAX 不会被截成 32 位 Vector2i 后回绕到场内。
  - 未购土地和缺科技不在这里拒绝：布局可以用到它们，由 quote 作为 issue 报出。
- `match_rows(rows, items)`（§5.1 第 2 项）：
  - 先让种类、锚点、朝向完全相同的行保持原位；
  - 其余按种类分组，行按等级降序、ID 升序，依次取剩余目标（目标按 y / x / rot 排序）；
  - 每行最多用一次，多出的行卖出（按 ID 升序），多出的目标按 L0 新购。结果与行和目标的顺序无关。
- `quote(cat, eco, w, intent)` → `{ok, reasons, field, items, lines, buy_C, refund_C, net_C, funding, issues, risks}`：
  - intent 在内部重新规范化。被拒绝时 `ok=false`，只返回理由，lines / issues / risks 为空，funding 为 null。
  - lines：每个排序后的目标一行 keep / move / buy，然后是按 ID 排序的 sell 行。每行字段为 op、id、kind、level、condition_class、repair_class、from、target、refund_C、purchase_C。
  - 金额：B、R 用 S1a 的带检查合计，`net = B − R`，funding 用 S1a 的 `funding(coins, net)`。
  - issues（§5.1 第 4–5 项）：先释放本场地自己的所有格子，再把最终集合一次落位。顺序为 `FIELD_DISABLED`、`UNPURCHASED`（按 eid）、`TECH_MISSING`（按节点）、`ID_EXHAUSTED`。`COINS_SHORT` / `AMOUNT_RANGE` 只出现在 funding 中。不读其他场地。
- `_risks`（§5.2）：按 code 再按 ids 排序。
  - `STOCK_LOSS {ids, stock: zero|nonzero}`、`UPGRADE_LOSS {ids, level}`、`REPAIR_LOSS {ids, repair_class}`：每个被卖出的相应行一条。
  - `CHAIN_BREAK {ids, before, after}`：售电链类别（step_up / transmission / step_down / distribution / customer）在之前有、之后没有时一条。ids 是丢失类别中被卖出的行，before / after 为前后存在的类别。
  - `RESEARCH_STOP {ids, before, after: []}`：之前有科研设备、之后一台都没有时一条，与 CHAIN_BREAK **分开**。
  - `COOLING_CHANGE {ids:[g], before, after, after_new}`：对应上的发电设备，其正交相邻冷却设备集合（`Thermal.adjacency`）发生变化时一条。before / after 是对应行的冷却 ID，after_new 是新购的冷却目标。

**`src/formal/ui/reasons.gd`。**
- OUT_OF_FIELD / TERRAIN 带目标时写出目标；OCCUPIED 带 `{a,b}` 时写出两个目标。都不提「购买土地」。
- 新增 UNKNOWN_FIELD、UNKNOWN_KIND、BAD_ROTATION、BAD_ITEM 的中文。BAD_ITEM 显示从 1 开始的项号。
- 新增 `target(cat, it)`，格式为「G1 名称（x,y）朝向 r」。
- 旧的单参数形式（build 的 `OCCUPIED #id` 等）不变。

**与检查单的出入，请统筹裁定（实现已按下列方式做）：**
1. `quote` 多一个 `eco` 参数：catalog 中没有网络级别，CHAIN_BREAK 的类别取自 `Econ` 的 stage。
2. 意图内部的重叠用 `OCCUPIED {a, b}` 表示，放在理由的最后。build 的 OCCUPIED 仍是设备 ID。
3. OUT_OF_FIELD / TERRAIN 的 arg 是目标 dict（build 中这两个码没有 arg）。
4. 新码 `BAD_ITEM`：检查单只列了 UNKNOWN_FIELD / UNKNOWN_KIND / BAD_ROTATION，没有覆盖项本身格式错误的情况。
5. TECH_MISSING 只看**新购**的种类：移动已有设备不需要科技（A02-issue 有构造用例）。UNPURCHASED 则看最终集合的全部格子，移到未购土地的自有设备也算。
6. quote_key / intent_hash 放到 S2，和 apply 一起做。
7. 还没有场地启用命令，F02 启用用例是在副本上直接设 `enabled=true`（已标为构造）。

**不在本批：** S2 的 qk / hash 与 apply（A03 / A04），以及 ID、rev、日志 t 的上界和「失败时什么都不改」。

## 2. runner `tests/formal/ft07_model_runner.gd`（146 项）

A01 的 63 项（S1a）原样保留，参考用例由本 run 重新生成（`a01-cases-v1.json`，sha256 `e5030815…`，3550 / 3678 / 212，与 S1a 相同）。

**世界来源。** 世界从 bootstrap 出发，只用真实命令（`Commands.build / upgrade / repair / buy_expansion`、`Tech.research`）。手工设置的行或字段在检查名里标为 constructed。bootstrap 是 F01 上 ids 1–8，全部朝向 0：G1(2,2)、C1(3,3)、N1(4,2)、N2(6,2)、N3(7,2)、N4(4,5)、U1(6,5)、R1(7,5)，剩余 980 C。

| 组 | 项数 | 内容 |
|---|---|---|
| A02-norm | 21 | 规范顺序；返回新 dict；6 次打乱结果相同；UNKNOWN_FIELD（F99、null、7）；BAD_ITEM（非数组、缺键、多键、浮点 x、整数 kind、字符串、字符串 rot、null，按输入下标）；UNKNOWN_KIND / BAD_ROTATION 按排序；场外锚点含 ±2^62 和 INT64 边界；G1 跨场地边缘同时报 OUT_OF_FIELD 与 TERRAIN；F01 岩石与 F02 水面；完全重复、跨三格、同锚点不同朝向的重叠对；混合理由的顺序；被拒绝报价的结构；理由中文不走兜底文本、写出目标、不出现「购」或「扩建」 |
| A02-match | 24 | 原样不动；精确优先（L0 #9 保持 (9,2)，L1 #1 取另一个目标）；两台 G1 互换位置等于同一集合；每行只用一次，第三台按 L0 新购；L0 按 ID；L2 #10 优先；混合方案的行、合计、funding 与风险；行与目标各打乱 6 次结果相同（11 个和 6 个目标）；U1 / R1 对换；G1 压着自己的旧格下移；卖 U1 并在原格买 C1；移走 N2 后在原格买 C1；7 种 × 4 朝向的孔洞（L 形 1 个、T 形 2 个）用 C1 填满合法，填到占用格只报一条 OCCUPIED；G4 / R2 互嵌；G4 原地转 4 个朝向；F02 的行不出现在 F01 报价中 |
| A02-issue | 13 | F02 未启用报 FIELD_DISABLED；zone 1 / zone 2 报 UNPURCHASED E1 / E2（按 eid），跨区 N1 报一条；自有设备移到未购土地也报；买下 E1 后只剩 E2；TECH_MISSING T2-00、T4-00 各一次；构造研究回退：移动不需要科技，新购需要；下一个 ID 为 2^53−2 / 2^53−1 时与 `Commands.build` 的边界一致；四类 issue 同时出现时的顺序；余额 0 时 COINS_SHORT 36 只出现在 funding；bootstrap 卖 G1 + C1、买 N1：B 120、R 41、net 79、剩 901 C；行对象逐字段核对 |
| A05 | 25 | 只卖 R1：只有 RESEARCH_STOP；只卖 U1：只有 CHAIN_BREAK(customer)；N2；N1..N4 合成一条；U1 + R1 分两条；空场地：五类 CHAIN_BREAK 加 RESEARCH_STOP；移动 R1 无风险；R2 / U2 替换后类别保持；S1 空与 1500 mE（构造）；带库存移动 S1 无风险；UPGRADE_LOSS L1 / L2；多条风险排序；构造损坏 G1 后用 `Commands.repair`：卖出报 REPAIR_LOSS、退款 0，维修中移动的行类别；冷却 7 例（移走、仍相邻、G1 移走、卖 C1、新购 C1 在 after_new、新购 G1 无风险、卖 G1 无风险）；报价前后世界与意图的 `var_to_str` 不变，两次报价相同，报价不与世界或意图共用容器 |

## 3. 反例对照（`mutant <name>`）

**做法。**
- 每个反例只对当前叠加的 layout.gd（`drivers/under-test-v1/layout.gd`）做一处文本替换，替换锚点在文件中只出现一次。改后的文件保存在 `drivers/mutants/`。
- 运行时的门禁、sandbox、guard 与正式运行相同，也传同一个 `--cases=`，所以 A01 保持全绿，失败只来自被改的行为。
- 通过条件：runner 退出 1，failures > 0，并且没有解析或脚本错误。运行后把快照恢复为叠加副本，再做完整性核对，结果均为 unchanged。

| 反例 | 改动 | 失败项数 | 代表性失败项 |
|---|---|---|---|
| m1-no-exact-priority | 去掉精确优先 | 3 | 精确优先；混合方案；移走 N2 后买 C1 |
| m2-level-ascending | 等级改为升序 | 4 | 三目标两行；L2 #10 优先；混合方案的行与风险 |
| m3-own-cells-block | 不先释放自有格（占用即 OCCUPIED） | 5 | U1 / R1 对换；G1 压旧格下移；卖 U1 买 C1；移走 N2；G4 原地旋转 |
| m4-research-as-chain-break | 科研停写成 CHAIN_BREAK | 4 | 只卖 R1；U1 + R1；空场地；多条风险排序 |
| m5-cooling-ignored | 不报冷却变化 | 7 | 混合方案风险；冷却各例 |
| m6-no-canonical-sort | 去掉规范排序 | 18 | 规范顺序；打乱不变；理由顺序；对应与报价 |
| m7-no-overlap-check | 不报意图内重叠 | 5 | 各重叠对；混合理由顺序；孔洞填到占用格 |
| m8-other-field-rows | 报价读入其他场地的行 | 1 | F02 的行不出现在 F01 报价中 |

## 4. 运行一览（一次只跑一个引擎）

叠加文件：

| 文件 | HEAD（df6e79a）中 | 叠加 sha256（v1） |
|---|---|---|
| src/formal/model/layout.gd | 已跟踪（S1a `280f0211…`），修改 | `00e6d29d6f894eef…` |
| src/formal/ui/reasons.gd | 已跟踪（S1a `2a0ea30f…`），修改 | `75ce9b36aa019fe0…` |
| tests/formal/ft07_model_runner.gd | 已跟踪（S1a `c151c7db…`），修改 | `2ef21200d31c3805…` |
| tests/formal/ft07_a01_ref.py | 已跟踪，未改 | `a65188aa4c8eda08…` |

**与 HEAD 逐字节一致。** 快照中 world、commands、tick、dec、econ、tech、codec、catalog、session、formal_main、field_view 和 buildings.json 在叠加时都核对过，与 HEAD 逐字节相同。工作区 field_view.gd 有未提交的美术改动，没有进入快照。

| 标签 | 版本 | 结果 |
|---|---|---|
| parse-ft07 | v1 | PASS |
| ft07-v1 | v1 | **NOT PASS，原样保留：** 141/1。我在 shell 中没有给 `--cases=$PWD/…` 加引号，路径中的空格（`Idea Lab`）把参数截断，唯一失败项是「reference case file given」。这是操作错误，与 runner 和产品无关 |
| **ft07-v2** | v1 | **146/0 PASS（最终）**：同一叠加，参数加引号 |
| mutant-m1..m8 | v1 加反例 | 8/8 DETECTED（§3） |

## 5. 隔离与完整性

- **sandbox。** 引擎和参考脚本都在 `home-and-default-protection.sb` 下运行。HOME 内只允许读本 run 目录和固定引擎 app，只允许写本 run 目录。快照内只允许写 `.godot`。两个默认存档根都拒绝写入。
- **canary。** `home-canary.json` 记录读和写都被拒绝（`['r','w']`），canary 文件前后不变。
- **启动参数。** launch guard 从 3dc7983 的 git 中取出（`drivers/launch_guard.py`）。每个标签的 `-argv.json` 记录 guard_argv、实际的 sandbox-exec argv、叠加文件 sha 和 HEAD 一致文件 sha。
- **门禁与核对。** 每个标签前后都做进程门禁（含 load average 和 top CPU），结束时零实例。默认根只比较元数据，不读内容，每个标签前后都相同。`-input-integrity.json` 显示快照无变化。
- **快照不提交。** `source/` 是 HEAD 的 git archive 加叠加文件，可以按 `fixed-input.json` 逐文件核对。

## 6. 复现

```
cd docs/verification/evidence/ft07/run-20261017T135009Z-a02a05
python3 drivers/ft07_run.py prepare        # 需要 source/ 不存在
python3 drivers/ft07_run.py cases          # → a01-cases-vN.json
python3 drivers/ft07_run.py parse ft07
python3 drivers/ft07_run.py run <label> ft07 "--cases=$PWD/a01-cases-v1.json"
python3 drivers/ft07_run.py mutant m1-no-exact-priority "--cases=$PWD/a01-cases-v1.json"
```

路径含空格，`--cases=` 必须加引号（见 ft07-v1）。

## 7. 文件

- `ft07-v2/result.json`：最终 146 项明细。`ft07-v2-*.json/txt` 为 argv、退出码、标准输出和错误、门禁、默认根与完整性记录。
- `a01-cases-v1.json` 和 `-meta.json`：参考用例及生成记录。
- `mutant-*/result.json`、`mutant-*-mutation.json`、`drivers/mutants/`：反例对照。
- `fixed-input.json`：快照提交、选择范围、全部快照文件的 sha、叠加历史 v1、引擎 sha、主机信息。
- `drivers/ft07_run.py`（驱动，由 a01 驱动改编，只换了说明、canary 文本和 MUTANTS）、`drivers/launch_guard.py`、`drivers/under-test-v1/`。
- `SHA256SUMS`：本目录全部提交文件的校验和（不含 `source/` 和 SHA256SUMS 自身）。另有同级目录 `../run-20261017T135009Z-a02a05-home-canary/own-marker.txt`。
