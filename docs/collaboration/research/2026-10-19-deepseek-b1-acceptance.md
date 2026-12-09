# B1／FT07-R03 储能库存量显示：验收-DeepSeek 独立复核

日期：2026-10-19。角色：验收-DeepSeek，模型 `ollama-cloud/deepseek-v4.1-flash:1017`，session `term_31c1e6e9-496f-4c99-b727-09fda88d430c`。**结论：B1 判定 PASS，限 B1 源码修正与本次已交定点证据；未发现需要 B1 返修的阻塞项。** 不表示新导出包、原生／真人／Windows、UI150% 或 M2 整体通过；本报告不关闭任务、不合并、不放行 M2。

依据：我的验收计划 `R/research/2026-10-19-deepseek-acceptance-plan.md` §2，以及用户决定 `R/decisions/2026-10-19-m2-kl05-01-waiver.md`、任务 `R/tasks/FT07-R03-stock-display.md`。我阅读了 PM 首验 `R/research/2026-10-19-B1-pm-first-acceptance.md` 以识别争点，但**未把 PM 结论当作证据**；下列判定来自独立读取源码、git、原始结果、截图、哈希与自写只读审计脚本。

研究根 `R=/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`；产品根 `P=R/product/energy-factory-formal-f1`。本报告及审计附件仅新增在研究区；未改产品、包、执行证据或任务状态，未运行游戏／引擎／测试驱动／native，未 commit。

## 1. 固定对象与独立性

| 对象 | 本轮实际核到的身份 |
|---|---|
| 原基线 | `15d8248291b30ccdf3d0069bb586bc3ca58c514f` |
| 唯一产品 fix | `100f2b8a4d2542dd88984f6b0410b150b65f9590`；只改 `src/formal/ui/layout_dialog.gd`，+44／−4。 |
| 最终运行源 | `4db39bd7f0224ac6adc68c520d52716d5345a75b`；`4db39bd7..e6b4eb08` 无产品/测试变化。 |
| 正式交付 | `61839034`；报告 `docs/verification/FT07-R03-stock-display.md`；E3=`docs/verification/evidence/ft07/run-20261019T051330Z-r03-stock-r3/`。 |
| 报告补提交 | `e6b4eb08d65fd101a25024be6bf76e645ed8a76d`；只增加报告中的 `failure_not_rewritten` 解释；三轮证据字节未动。 |
| 当前 HEAD／树 | `e6b4eb08`；`git status --short -uno` 为空。完整 status 另有 984 项历史未跟踪 UID／缓存等，未清理、未审计；不声称全目录无副产物。 |
| 包关系 | 本轮无新包。旧 4194d26a ZIP 实算 SHA256 仍为 `2e3a9ddfddfcf531746bccba33e7c18e863e776dba3dcc295db32763bcd490f4`，**不含 B1**；M2 包须另绑定新源/包并复验。 |
| 审计附件 | `R/research/deepseek-b1-acceptance-20261019/audit.py`、`audit.json`；只做 git 查询、文件哈希、JSON/PNG 头解析和计数复算，不加载项目模块、不调用执行者驱动。 |

**独立性限制**：我没有参与 B1 实现、测试编写或取证；本轮没有引擎复跑，因此所有“游戏内行为”均来自既有原始结果与截图，不是我又跑了一遍。UI 截图来自 SubViewport 实际渲染，不是 OS 原生输入或真人试玩。执行者登记模型/session 为 `GPT-6.1-Sol xhigh` / `term_0facade5-…`，精确档位无独立运行字段可核，按登记事实记录。

## 2. 独立核到的范围与完整性

| 检查 | 我的独立结果 |
|---|---|
| 产品路径范围 | `15d82482..e6b4eb08` 的产品/内容路径只有 `src/formal/ui/layout_dialog.gd`；`tests/formal/ft07_stock_runner.gd` 新增、`tests/formal/ft07_ui_runner.gd` 仅 2＋/2− 文本断言适配；其余为 B1 文档/证据。 |
| 核心对象未变 | `layout.gd`、`session.gd`、`world.gd`、`world_store.gd`、`reasons.gd` 与五份内容 JSON 在 `15d82482` 与 `e6b4eb08` 的 git blob 逐项相同（见 `audit.json` 的 `core_blobs_equal`）。 |
| 运行源与交付分离 | `100f2b8a..4db39bd7` 只加测试/驱动，无产品变化；`4db39bd7..e6b4eb08` 无产品/测试变化；交付提交只加报告/证据。 |
| 旧证据未改 | `15d82482..e6b4eb08` 的 evidence diff 为 **184 项全部 A（新增）**，无 M/D；旧 S2-r3、S10 三轮、S10 package 等目录 diff 为空。旧 `FT-07.md`、`FT07-S10.md`、双收尾报告未改。 |
| 旧包未换 | 旧 ZIP 实算 hash 与双收尾报告一致；本轮没有可启动的新包，不能把 B1 报告贴到旧包当“已修”。 |
| 证据索引 | E1 `SHA256SUMS` 35/35、E2 37/37、E3 109/109 逐文件重算匹配；合计 181 项。 |
| E3 结果计数 | `stock-functional` 101/0、`regression-model` 205/0、`regression-session` 280/0、`regression-ui` 469/0、`stock-render` 49/0；合计 **1104/0**，五个外层 PASS；`final-integrity.pass=true`，输入未变、默认根/监视路径一致、canary 通过、结束进程清零。 |
| E1/E2 失败保留 | E1 无完整内部 result、`whole_run_pass=false`、`final.pass=false`；E2 95 检查/1 失败、`whole_run_pass=false`、`final.pass=false`；两轮 `protection_fields_pass=true`、输入/默认根/监视路径/canary 保护字段为 true。未被翻绿。 |
| UI 回归改动 | only `ft07_ui_runner.gd` 的摘要首句与结算说明断言更新；未删除费用/净额/计数/出售行/风险/后续 NEEDS_RECONFIRM 等关键检查。 |
| 截图 | 8 张 PNG 实算 SHA256 与 `visual-review.json` 一致，尺寸均 1280×720；UI100/125 各含预览、确认顶部、快照行、实时行。 |

## 3. B1-C1…C7 逐项判定

| 判据 | 我的独立依据 | 判定 |
|---|---|---|
| **B1-C1 需求完整** | `layout_dialog.gd:650-663` 的 `_stock_lines` 从已发布 `m.session.world` 按真实设备 ID 取 `stock_mE`，只对 `op=="sell"` 且 `role=="storage"` 的行输出“出售储能 #ID 类型：库存 N mE（当前值/本次报价快照）”；零也输出 `0`。E3 `zero` 组两座 S1 各 0；`operating` 组两座非零；`to-zero` 组混合 `0/2500`。 | **通过**（S1 运行样本；S2/S3 见 §6 未验项）。 |
| **B1-C2 非零更新／qk 不变** | `_quote_now:569-577` 在世界/草稿变化后重算并刷新实时段；E3 `operating` 用真实 `tick_once` 把 1500/2500 变为 **12500/13500 mE**，当前表与确认实时段同步；`quote_key` 与整个冻结 `_shown` 不变；再构造 3344/5566 仍同 qk。 | **通过**。普通 tick 由固定 harness 时钟驱动实际 Session，不是墙钟自然试玩，也不是只手改显示文本。 |
| **B1-C3 快照／当前值分离** | `_on_apply:723-741` 深复制 quote 为 `_shown`，冻结 `_shown_lines`，摘要首句“本次报价快照（已冻结，实际经营继续）”；`_refresh_confirmation_stock:666-678` 只把“执行前实时预览（当前值，实际经营继续）”追加到独立实时段，不替换 `_shown`/`_shown_lines`/qk。E3 `operating` 校验 `ask.info.text.begins_with(frozen)` 且实时值更新；`to-zero` 校验旧 1500 快照与当前 0 分列。 | **通过**。 |
| **B1-C4 跨零再确认／最新资金** | E3 `zero`：0→1 时 `d.quote["quote_key"] != key`，旧确认不执行、不写回执、不签发身份；`to-zero`：1500→0 时 qk 改变、风险变 `zero`，旧确认无交易，显式打开新摘要后才执行一次；`funding`：库存仍非零、资金归零，旧 qk 不变但执行 `COINS_SHORT` 并保留确认，资金恢复不自动成交。 | **通过**。数值跨零由测试边界发布构造，不是自然充放；但产品按现行 Session 重算风险/资金，未被 UI 绕过。 |
| **B1-C5 执行时丢弃** | E3 `operating` 在最新 **3344/5566 mE** 时用旧非零 qk 确认：两个真实 ID 从世界移除，回执 `sold=[12,13]`，双击只 1 笔；金币只增加既有 **60 C 退款**，没有把库存折成额外收入。`Layout.apply`／Session 未改。 | **通过**（源码＋行为）。收据不记录库存量，无法从收据反算“丢弃了多少 mE”；这是既有交易语义，不是 B1 缺陷。 |
| **B1-C6 最长数字／UI100、125** | E3 用只读构造世界显示 19 位 `9223372036854775807` 与 16 位 `9007199254740991` mE；UI100/125 各 4 张 PNG；长数在预览/快照/实时三处完整、允许换行、无横向截断；确认与返回按钮在视口内，纵向滚动可达。 | **通过本次版面样本**。125% 透明弹框背景与背后右栏存在叠加、对比度下降，属既有样式，不是 B1 改动；见 §6。 |
| **B1-C7 回归／范围保护** | E3 五标签 1104/0；模型 205/0 覆盖既有 qk/风险/交易，Session 280/0，UI 469/0；产品 diff 仅 UI 文件；五 JSON/schema/qk 版本/catalog 未变；E1/E2 失败保留、旧证据未改；旧包未换。 | **通过受影响范围**。不替代独立引擎复跑、最终包或 M2 验收。 |

## 4. DS-B1-01…14 逐项结果

| 编号 | 结果 | 证据／说明 |
|---|---|---|
| DS-B1-01 零库存 | **PASS** | 两座 S1 各 `0 mE（当前值）` 与 `0 mE（本次报价快照）`；风险 `zero`；qk 与基线一致。 |
| DS-B1-02 非零库存 | **PASS** | 两座 S1 1500/2500 → 12500/13500；显示精确整数 mE；S2/S3 未运行，见 §6。 |
| DS-B1-03 非零→另一非零 | **PASS** | 1500/2500 → 12500/13500 → 3344/5566；`647a9805…c8952` 三次相同；不触发再确认。 |
| DS-B1-04 非零→零 | **PASS** | 1500→0：归档断言 qk 改变；本地 scratch 旁证成交 qk `96554…a201`，≠ 操作组 `647a…c8952`；风险变 `zero`；旧确认无交易/无回执/无身份；新摘要后执行一次。 |
| DS-B1-05 确认期间非零→非零 | **PASS** | 真实 tick 后冻结前缀保持 1500/2500 快照，实时段更新 12500/13500；确认仍可按旧 qk 执行。 |
| DS-B1-06 确认期间跨零 | **PASS** | 0→1 与 1500→0 两方向均拒绝旧确认并提示重新确认；新摘要使用当前值。 |
| DS-B1-07 执行时丢弃 | **PASS** | 最新 3344/5566 时确认；`world-2` 两设备移除、回执 qk `647a…c8952`、sold `[12,13]`、net `-60`、仅 +60 C 退款；不把库存变现。收据不含库存量，见 §6。 |
| DS-B1-08 最长数字／版面 | **PASS** | 8 张 1280×720 PNG；UI100/125；19/16 位整数完整；换行/滚动；无横向截断。 |
| DS-B1-09 回归 | **PASS** | 205/280/469 全 0 失败；`ft07_ui_runner` 仅文本断言适配。 |
| DS-B1-10 多座/混合零非零 | **PASS** | 两座 S1 同卖；`zero` 两 0、`operating` 两非零、`to-zero` 混合 0/2500；每座 ID 分行。 |
| DS-B1-11 qk 非泄漏 | **PASS** | `_shown` 字符串不含 `stock_mE`，也不含 1500/2500/12500/13500/3344/5566；风险对象仅 `stock: nonzero`；qk 哈希不变。 |
| DS-B1-12 移动储能非出售 | **PASS** | 既有 `A05` 回归“S1 #10 moved with its stock: no risk”通过；B1 未改模型。 |
| DS-B1-13 显示新鲜度 | **PASS** | 真实 `tick_once` 后当前表与确认实时段更新；`_quote_now` 在世界替换后刷新。 |
| DS-B1-14 范围/存储不变 | **PASS** | 产品 diff 仅 `layout_dialog.gd`；核心 10 个 blob 相同；五 JSON/schema/qk 未变；旧证据 184 项全为新增。 |

## 5. qk／身份与执行语义的独立核对

`stock-functional/result.json` 的 `operating` 记录给出冻结 quote 的 `quote_key=647a9805f2c7b171fbc1f5111286fa17f4902dc5d8c2919e10fb6d710a5c8952`，并比较：

- 1500/2500 初始 → tick 后 12500/13500：`quote_key` 与 `var_to_str(_shown)` 均不变；
- 再构造 3344/5566：仍同 qk；
- 执行回执的 `quote_key` 也是该值，且只 1 笔。

E3 运行目录中还留有本地 scratch world（`stock-functional/scratch/r03-*`）。这些文件**未跟踪、不在 E3 109 项 SHA256SUMS 中**，只作旁证，不作为已归档证据；下表用于核对库存与成交 qk，归档结论仍以 `stock-functional/result.json`、`progress.json` 和 SHA256SUMS 为准。

| 场景（本地 scratch 旁证） | world-1 库存 #12/#13 | 成交 world | 交易 qk／内容 |
|---|---|---|---|
| zero | 0 / 0 mE | 无 world-2 交易 | 旧 0 类确认被拒绝，无日志。 |
| operating | 1500 / 2500 mE | `world-2` t=1，两设备移除 | qk `647a…c8952`，sold `[12,13]`，net `-60`，coins 98383 C（98320+60）。 |
| to-zero | 1500 / 2500 mE | `world-2`，两设备移除 | qk `96554cfd7c2affcdfb9fe42e3fb8acab155636df6d9949398820d7fe1b14a201`，**不同于 `647a…`**，sold `[12,13]`，net `-60`，coins 98380 C。 |
| funding | 1500 / 2500 mE | `world-2`，两设备移除、买 #14 | qk `0ec20c66ec9156a2050d59d5f792a5f555d72262627961a5ec5dd72fdfc1f170`，sold `[12,13]`，bought `[14]`，net `300`。 |

我对 `_shown` 文本做了泄漏扫描：不含 `stock_mE`，也不含 1500/2500/12500/13500/3344/5566；风险仍是 `STOCK_LOSS {ids, stock:"nonzero"}`。**归档结果**中，操作组 qk 为 `647a…c8952`，`to-zero` 以 `d.quote["quote_key"] != key` 断言 qk 改变；本地 scratch 旁证给出 `to-zero` 成交 qk 为 `96554…a201`，与操作组不同。模型文件未改，qk 规则仍由原 `layout.gd` 计算。

执行语义：`Layout.apply` 与 Session 文件未改；测试在最新 3344/5566 时确认，设备被移除、回执只记两 ID、金币仅 +60 C 退款。由于出售储能不按库存量计价，收据无法保留“丢弃数量”的数值；验收依据是源码未改＋行为未把库存变现，而不是从回执反算库存。

## 6. 未验项与非阻塞观察

以下不构成 B1 返修阻塞，但不能写成已验证：

1. **S2/S3 运行样本未覆盖。** 代码按 `role=="storage"` 通用（`layout_dialog.gd:657-660`，`world.gd:80-81` 对任意 storage 初始化 `stock_mE`），静态可覆盖 S1/S2/S3；运行样本只有 S1。若 M2 实际出售 S2/S3，建议在 M2/FT-07 后续补至少一台运行样本。
2. **UI150%、1920×1080、其他主题/分辨率、原生滚动未验。** 本轮只覆盖 1280×720 UI100/125。
3. **125% 透明弹框背景与背后右栏叠加。** 8 张图中可见确认文字与背后经营面板叠在一起，对比度下降；这是既有弹框样式，B1 没有改样式，不属于 B1 返修，但应列入 M2/FT-08 的视觉可读性观察，不能据此宣称“所有状态普遍可读”。
4. **原生/真人/Windows/移机未验。** 8 张 PNG 是 SubViewport 渲染，不是 OS 原生输入、真人鼠标或 Windows。
5. **无新包。** 旧 4194d26a 包不含 B1；M2 包必须用新源重新导出并绑定新的 ZIP/PCK/成员/启动保护证据，不能拿本报告贴旧包。
6. **证据元数据小观察。** `stock-functional` 与 `stock-render` 各有 2 条空 `id` 的检查（初始化阶段前置检查），不影响 1104/0 或断言内容，但报告/汇总若要按 ID 分组，应知道这两条不属于任何阶段。
7. **E3 `failure_not_rewritten=false` 的命名歧义。** 报告已解释“本轮无失败、该声明不适用”；我不把该布尔值当作“是否改写证据”的反向审计结论，证据完整性以 git diff、SHA256SUMS、原 exit/result/final 为准。
8. **交易前后 world 的本地 scratch 未归档。** `stock-functional/scratch/r03-*` 的 world 文件未跟踪、不在 109 项 SHA256SUMS 中；我只用它们作库存/成交 qk 的旁证。归档证据里 `to-zero` 的 qk 改变是运行时 `!=` 断言，不是实际哈希字符串；若后续要求“归档内可见的新旧 qk 全量对照”，需另行补一条不依赖未跟踪 scratch 的记录（不阻塞本次 B1）。

## 7. 证据链与失败保留

- E3 五标签原始内外结果一致：101/205/280/469/49，合计 1104/0；`final-integrity.pass=true`；`final-process-gate.clear=true`；`home-canary` 读写均拒；默认根/监视路径与基线一致。
- E1 `run-20261019T050535Z-r03-stock`：无完整内部 result，SCRIPT ERROR 后停止自有进程，`whole_run_pass=false`、`final.pass=false`；保护字段 true、结束门禁清零。**不把前半程当通过。**
- E2 `run-20261019T050814Z-r03-stock-r2`：95/1，失败为资金夹具选未购地导致确认未打开；产品按规则拒绝；原始失败、argv、日志、final=false 保留。
- E3 在新目录用修正后的测试源复验 1104/0；没有覆盖 E1/E2，也没有改旧双收尾证据。
- 三个 `SHA256SUMS` 共 181 项全部匹配；8 张 PNG 的 SHA256 与 `visual-review.json` 一致，尺寸均 1280×720。
- 旧包 ZIP SHA256 仍为 `2e3a9ddf…490f4`；本轮没有新包，不能据此宣称包已含 B1。

## 8. 判定与交接

**B1 判定：PASS（限 B1 源码修正与本次已交定点证据）。** 未发现需要 B1 返修的阻塞项；B1-C1…C7 与 DS-B1-01…14 均达到我计划中的通过条件。该 PASS 不等于：

- 新导出包/M2 包通过；
- 原生、真人、Windows、UI150%、其他分辨率/主题通过；
- M2 其余范围（FT-06/08/10）完成；
- P-5/KL-05-01 已通过（A1 仍是用户豁免）；
- 任务关闭、合并、发布或 M2 放行。

建议交接条件：

1. 统筹/PM 可把 B1 置为 review 通过；关闭与 M2 放行由统筹/用户决定，我不自行关闭。
2. 若进入 M2 包，必须重新导出并绑定包含 `100f2b8a` 的源/新 ZIP/PCK/成员表/启动保护；旧 4194d26a 包不能沿用。
3. 若 M2 实际出售 S2/S3，补一台 S2/S3 运行样本；否则在 M2 证据中明确“B1 运行样本仅 S1，S2/S3 静态角色覆盖”。
4. 125% 透明弹框对比度/叠加列入 M2/FT-08 视觉观察，不在 B1 内扩大重构。
5. E1/E2 失败、E3 证据、旧双收尾证据保持原样；后续复验用新目录。

绝对路径：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-19-deepseek-b1-acceptance.md`；审计附件：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/deepseek-b1-acceptance-20261019/`。

## 9. 事实等级

**已验证**：git 范围/核心 blob 未变；产品 diff 仅 `layout_dialog.gd`；E3 1104/0；E1/E2 失败保留；E1/E2/E3 共 181 项 SHA 匹配；8 张 PNG hash/1280×720；qk `647a…` 在非零数量变化中不变；`_shown` 无 `stock_mE`/库存数量；归档 `to-zero` 断言零↔非零 qk 改变；执行仅 +60 C 退款；旧证据无 M/D；旧包 hash 未变。

**推断/旁证（高置信）**：本地未跟踪 scratch 显示 `to-zero` 成交 qk `96554…` 与操作组不同，和模型源码/归档 `!=` 断言一致；S2/S3 按 `role=="storage"` 通用，静态可覆盖，但未运行；125% 透明背景为既有样式（diff 未改样式）。

**假设/待验证**：M2 包是否采用 S2/S3 出售；UI150%/1920/主题/原生/真人/Windows；新包导出与启动保护；M2 其他范围。

**限制**：本轮未运行引擎/游戏/native，未读真实用户档内容，未改产品/证据/任务，未 commit；所有游戏内行为来自既有 E3 原始结果与渲染截图，不是我的独立复跑。B1 的 PASS 仅覆盖上述已交范围。
