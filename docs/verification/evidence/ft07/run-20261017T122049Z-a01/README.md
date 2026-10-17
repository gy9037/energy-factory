# FT-07 S1a：退款、C 级合计与资金判定（A01）

- **执行：** Claude（claude-opus-5-5），会话 term_69db86ce-5450-4175-9ae7-400dc9a33cdb，2026-10-17。
- **依据：**
  - `docs/FT-07-kickoff-checklist.md` v0.2 @ b697872（已采用为基线）：§4.1 退款、§4.2 合计与资金、§4.3 必测值、§9 A01。
  - 统筹开工指令：按 S0..S10 开工，分批提交，每批包含实现、测试和证据。
- **性质：** 执行者自测证据，不是验收结论。不自验收、不合入、不关任务。
- **快照：** 3b2538038f5399c177b1b4c6288e1dd4bd9a7a66，叠加本批 4 个文件（§5）。
- **结论：**

  | 项 | 结果 |
  |---|---|
  | 最终运行 `a01-3`（叠加 v4） | **63/0 PASS** |
  | A01-ref：Python 精确参考与 GDScript 逐条比对 | 退款 3550/3550，资金 3678/3678，合计 212/212；全部行和列表调用后不变 |
  | §4.3 必测值 | 全部写成字面量，全部通过（§3） |
  | 反例对照：4 个故意改错的 layout.gd | **4/4 被检出**（§4） |
  | 隔离与完整性 | 每个标签前后都过进程门禁；默认根元数据前后相同；快照输入不变；HOME canary 读写都被拒绝 |

## 1. 本批范围

**新增 `src/formal/model/layout.gd`。** 纯静态函数，不碰 Session、UI 或磁盘，也不修改入参。

- `refund_C(cat, row)` 返回 `{ok, C, err}`（§4.1）：
  - 非发电设备：`floor(paid_C/10)`。
  - 损坏的发电设备（normal_expired 或 heat_broken，维修中也算）：0。
  - 完好的发电设备（开或停都算）：`(p div D)·life + ((p mod D)·life) div D`，其中 `D = 10·lmax_ms`。这样从不形成 `p·life`。
  - 越界行一律拒绝（`ok=false`，`err` 取 `kind` / `paid_C` / `status` / `life_ms`），从不截断。越界指：kind 未知、paid_C 不是整数或不在 `[0, 2^53−1]`、状态不合法、`life_ms` 不在 `[0, lmax]`。
- `sum_C(values)`：带检查的 C 级合计。遇到负数、非整数，或和超过 INT64_MAX 时返回 `ok=false`，不回绕。
- `funding(coins_uC, net_C)`（§4.2）：把余额拆成 `c = q·10^6 + r`，q 向下取整，`0 ≤ r < 10^6`，再算 `q_after = q − net`：
  - `q_after < 0` → `COINS_SHORT`，缺口 `−q_after` C；
  - `q_after > 9223372036854`，或 `q_after = 9223372036854` 且 `r > 775807` → `AMOUNT_RANGE`；
  - 其余放行，余额为 `q_after·10^6 + r`。
  - 两道前置判断只在超出当前内容上界时才起作用（`B ≤ 6364800`，`R ≤ 843073850243756664`），防止 `q − net` 本身溢出。
  - 对任意 int64 输入对都给出精确结果。

**修改 `src/formal/ui/reasons.gd`。** 新增 `AMOUNT_RANGE` 的中文：「交易后的金币余额超出可保存范围，未执行」。

**不改变现有行为。** 目前只有 layout.gd 会产生 AMOUNT_RANGE，而 Session 和 UI 都还没有调用 layout.gd。

**不在本批：**
- S1b：normalize_intent、匹配、最终放置、错误分层与风险，以及 UNKNOWN_FIELD / UNKNOWN_KIND / BAD_ROTATION 文本，A02/A05。
- S2：qk 与 apply，A03/A04。
- §4 中需要 apply 才能测的部分：ID、rev、日志 t 的上界，以及「失败时不改任何东西」。

## 2. 精确参考 `tests/formal/ft07_a01_ref.py`

**独立性。** 参考不按 layout.gd 的商/余数分解来算，而是用 Python 大整数和直接公式：
- 退款：`paid·life // (10·lmax)`；
- 资金：`final = c − net·10^6`，`final < 0` 时缺口为 `ceil(−final/10^6)`。

各种类的角色和寿命直接读 `buildings.json`，不经过 catalog。runner 会核对参考读到的 22 种设备与 catalog 一致。

**生成方式。** 驱动在 sandbox 中以 `python3 -I` 运行快照里的参考脚本。
- 参数：内容目录 `source/content/formal-f1-content-1.0.0`，seed 20261017。
- 输出：`a01-cases-v1.json`（sha256 `e5030815…`）。元数据在 `a01-cases-v1-meta.json`，含 Python 3.9.6、参考 sha 和 buildings.json sha。
- 所有整数都写成规范十进制字符串，以免超过 2^53 后丢失精度。
- 行内字段带类型标记（int / float / string / null / 缺失），所以能测非整数和缺字段的行。

**用例构成：**

| 类 | 内容 |
|---|---|
| 退款 3550 | 每种发电设备：paid 边界（0、1、9、10、11，`D±1`，2D，售价，7×售价，`2^53−1`，`2^53−2`，`⌊(2^53−1)/D⌋·D`）× life 边界（0、1、L/3、L/2、L−1、L）× 3 种状态；非发电设备的 paid 边界；非发电设备的发电列为垃圾值或缺失（应忽略）；kind、paid、status、life 各类坏值；状态已坏时 life 的坏值应忽略；1500 行随机（paid 按对数均匀，life 均匀） |
| 资金 3678 | 余额边界（INT64_MIN 附近、0 附近、13.5/14/14.000001 C、`Q_MAX·10^6` 附近、INT64_MAX 附近）× net 边界（INT64_MIN、`−R` 上界、±`Q_MAX`、`B` 上界、14、−36 等）；300 个随机余额，各取 6 个 net，使 `q_after` 恰为 −1、0、1、`Q_MAX−1`、`Q_MAX`、`Q_MAX+1`；1500 对随机值（含内容上界内和整个 int64 范围） |
| 合计 212 | 空列表，INT64_MAX 与 INT64_MAX+1，两个一半，负数项，浮点项，字符串项，null，936×`⌊(2^53−1)/10⌋`，936×6800；200 组随机 |

**比对方式。** runner 用带类型的签名逐条比对，例如 `true|int:36|`，或 `false|COINS_SHORT:4|int:4|null`。因此 36、36.0 和 "36" 不会被当成相等。

## 3. runner `tests/formal/ft07_model_runner.gd`（63 项）

| 组 | 数据来源 | 内容 |
|---|---|---|
| A01-00（2） | — | catalog 和 econ 加载成功 |
| A01-fix（36） | **构造行**：`World.new_device` 后改字段，或直接给 funding/sum_C 传值 | 见下方必测值列表 |
| A01-ref（6） | Python 参考 | 参考读到的种类与 catalog 一致；退款 3550、资金 3678、合计 212 条全部相等；调用不修改行或列表 |
| A01-nat（16） | **自然进度**：只用真实命令（`Commands.build/upgrade/repair/set_gen_on`、`Tech.research`）和 `Tick.step` | 见下方自然进度列表 |
| A01-load（3） | 构造存档经 `Codec.envelope_bytes` 编码再 `decode` | paid `2^53−1` 编解码后仍为 valid，类型为 int，退款 900719925474099；paid `2^53` 在加载时判 invalid，refund_C 拒绝该行；life 1 ms 时 valid，退款 0 |

**A01-fix 覆盖的必测值：**
- 退款：
  - G1 满寿命退 36，半寿命退 18；损坏（两种状态，维修中也一样）退 0；L2 仍退 36；暂停时半寿命退 18；S1 退 30。
  - paid `2^53−1`：life 600000 退 900719925474099，life 599999 退 900718424274223。paid `2^53` 被拒绝。
  - 调用前后行不变。内容中最大 lmax 为 2400000。
- 资金（c 为余额）：
  - c=INT64_MAX：net 14 剩 9223372036840775807；net 0 剩 INT64_MAX；net −1 → AMOUNT_RANGE。
  - c=INT64_MIN：net −9223372036855 剩 224192 µC；net −9223372036854 缺 1；net 1 缺 9223372036856。
  - 小额：20 C 剩 6；10 C 缺 4；13.5 C 缺 1；14 C 剩 0；14.000001 C 剩 1 µC；−0.5 C 加收入 1 C 剩 0.5 C。
  - 边界：INT64_MAX−5 µC 加退款 900719925474099 → AMOUNT_RANGE；`Q_MAX` 边界 r=999999 → AMOUNT_RANGE，r=775807 恰好得到 INT64_MAX。
- 合计：
  - 多笔出售 R=84；零退款时 R=0。
  - 936 行上界：843073850243756664 和 6364800。
  - 溢出、负数、浮点项都拒绝；INT64_MAX+0 放行。
- 显示：
  - net_C 写成规范串后能往返。
  - AMOUNT_RANGE 有自己的中文。COINS_SHORT 能完整显示 13 位缺口。

**A01-nat 的自然进度：**
- bootstrap 后：G1 退 36；7 个非发电设备都退 `floor(paid/10)`。
- G1 经 600 tick 自然磨损到 normal_expired，每个 tick 都核对退款 = `floor(360·life/6000000)`。300000 ms 时为 18。
- 在 450000 ms 处分出一支，用 set_gen_on 暂停：暂停时 27，20 tick 后仍是 27，寿命保持不变。
- 到期后退 0。开始普通维修后仍退 0。维修完成后 paid_C 仍为 360（不含维修费），退款按 life 计（35）。
- 研究 T1-01 后升级 L0→L1：扣 288 C，paid_C 仍为 360，退 36。再过 300 tick 退 18。
- 走 T2 路线建 G4，不放冷却：93 tick 过热到 heat_broken，每个 tick 都核对。坏后退 0；开始热修后仍退 0。
- 再建 3 台 G1 和 1 台 S1：30 tick 内电池自然充到 360000 mE，退款仍为 30。另有一项**构造**检查：L2 满储 600000 mE 的 S1 仍退 30。

**自然进度中的构造步骤，如实说明：**
- `built_world` 先注入 RP 和金币，用于研究和建造，之后恢复原值。
- 维修前也注入了金币。
- 被测的量（paid_C、life、status、level、stock）全部来自命令和 tick，没有手写。

## 4. 反例对照（`mutant <name>`）

**做法。**
- 每个反例只对当前叠加的 layout.gd（`drivers/under-test-v4/layout.gd`）做一处文本替换。改后的文件保存在 `drivers/mutants/`。
- 运行时的门禁、sandbox 和 guard 与正式运行相同。
- 通过条件：runner 退出 1，failures > 0，并且没有解析或脚本错误。
- 运行后把快照恢复为叠加副本，再做完整性核对，结果均为 unchanged。

| 反例 | 改动 | 被检出的失败项 |
|---|---|---|
| m1-refund-direct-product | 完好发电设备的退款直接算 `p·life/D`（int64 溢出） | 4 项：A01-fix 两个 `2^53−1` 字面量；A01-ref 退款 3287/3550；A01-load 的 `2^53−1` |
| m2-funding-direct-final | 资金直接算 `c − net·10^6`（溢出后回绕） | 5 项：INT64_MAX/net −1、INT64_MIN/net 1、INT64_MAX−5 µC 加大额退款、`Q_MAX` 且 r=999999；A01-ref 资金 2186/3678 |
| m3-no-rmax-at-qmax | 去掉 `q_after = Q_MAX` 时对 `r > 775807` 的判断 | 2 项：`Q_MAX` 且 r=999999 的字面量；A01-ref 资金 3609/3678 |
| m4-broken-refunds-life | 删掉「损坏退 0」分支 | 6 项：4 个损坏或维修中的字面量（life 字段仍为满值）、多笔出售 R=84、A01-ref 退款 2328/3550 |

**说明。** m4 在自然进度组没有被检出，因为自然到期或过热时 life 已经是 0。所以「损坏但 life 字段仍满」这一类必须靠构造行和参考用例来测。这正是 A01 中自然进度与边界构造分开列的原因。

## 5. 运行一览（一次只跑一个引擎）

叠加文件和各版本：

| 文件 | HEAD 中 | 叠加 sha256（v4） |
|---|---|---|
| src/formal/model/layout.gd | 新文件 | `280f0211c085e125…`（v1–v4 相同） |
| src/formal/ui/reasons.gd | 已跟踪，修改 | `2a0ea30ff561ecf7…`（v1–v4 相同） |
| tests/formal/ft07_model_runner.gd | 新文件 | `c151c7db226e32b3…`（v4） |
| tests/formal/ft07_a01_ref.py | 新文件 | `a65188aa4c8eda08…`（v1–v4 相同） |

**改动过的只有 runner。** v1→v2 为 3 个变量补上显式类型（解析错误）。v2→v3 让条数比较用 `int()`。v3→v4 改为让 S1 自然充电，并新增满储构造项。各版本副本在 `drivers/under-test-vN/`。

**与 HEAD 逐字节一致。** 快照中 world、commands、tick、dec、econ、tech、codec、catalog、session、formal_main、field_view 和 buildings.json 每次叠加都重新核对，都与 HEAD 逐字节相同。工作区里 field_view.gd 有未提交的美术改动，但没有进入快照。

| 标签 | 版本 | 结果 |
|---|---|---|
| parse-ft07-v1 | v1 | **NOT PASS，原样保留。** runner 第 269、345、400 行无法推断类型（runner 自身问题） |
| parse-ft07-v2 | v2 | PASS |
| a01-1 | v2 | **NOT PASS，原样保留：** 59/3。3 条全是参考比对项：用例本身全部相等（3550/3678/212），但 JSON 解析出的条数是浮点 3550.0，与 int 比较不相等。属于 runner 问题，不是产品问题 |
| parse-ft07-v3 / a01-2 | v3 | PASS / 62/0 PASS。S1 的 30 tick 中电池未接入，库存为 0，因此 v4 改为自然充电 |
| parse-ft07-v4 / **a01-3** | v4 | PASS / **63/0 PASS（最终）** |
| mutant-m1..m4 | v4 加反例 | 4/4 DETECTED（§4） |

## 6. 隔离与完整性

- **sandbox。** 每个引擎和参考脚本都在 `home-and-default-protection.sb` 下运行。HOME 内只允许读本 run 目录和固定引擎 app，只允许写本 run 目录。快照内只允许写 `.godot`。两个默认存档根都拒绝写入。
- **canary。** `home-canary.json` 记录读和写都被拒绝（`['r','w']`），canary 文件前后不变。
- **启动参数。** launch guard 从 3dc7983 的 git 中取出（`drivers/launch_guard.py`）。每个标签的 `-argv.json` 同时记录 guard_argv、实际的 sandbox-exec argv、叠加文件 sha 和 HEAD 一致文件 sha。
- **门禁与核对。** 每个标签前后都做进程门禁（含 load average 和 top CPU），结束时零实例。默认根只比较元数据，不读内容，每个标签前后都相同。`-input-integrity.json` 显示快照无变化。
- **快照不提交。** `source/` 是 HEAD 的 git archive 加叠加文件，可以从 `fixed-input.json` 逐文件核对。

## 7. 复现

```
cd docs/verification/evidence/ft07/run-20261017T122049Z-a01
python3 drivers/ft07_run.py prepare        # 需要 source/ 不存在
python3 drivers/ft07_run.py cases          # → a01-cases-vN.json
python3 drivers/ft07_run.py parse ft07 v1
python3 drivers/ft07_run.py run <label> ft07 --cases=$PWD/a01-cases-v1.json
python3 drivers/ft07_run.py mutant m1-refund-direct-product --cases=$PWD/a01-cases-v1.json
```

也可以在任意快照上直接运行：`Godot --headless --path <快照> --script tests/formal/ft07_model_runner.gd ++ --out=<json> --cases=<python3 tests/formal/ft07_a01_ref.py <内容目录> <cases.json> 的输出>`。

## 8. 文件

- `a01-3/result.json`：最终 63 项明细。`a01-3-*.json/txt` 为 argv、退出码、标准输出和错误、门禁、默认根与完整性记录。
- `a01-cases-v1.json` 和 `-meta.json`：参考用例及生成记录。
- `mutant-*/result.json`、`mutant-*-mutation.json`、`drivers/mutants/`：反例对照。
- `fixed-input.json`：快照提交、选择范围、全部快照文件的 sha、叠加历史 v1–v4、引擎 sha、主机信息。
- `drivers/ft07_run.py`（驱动）、`drivers/launch_guard.py`、`drivers/under-test-v1..v4/`。
- `SHA256SUMS`：本目录全部提交文件的校验和（不含 `source/` 和 SHA256SUMS 自身）。另有同级目录 `../run-20261017T122049Z-a01-home-canary/own-marker.txt`。
