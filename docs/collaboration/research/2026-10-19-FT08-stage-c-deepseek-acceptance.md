# FT-08 Stage C 跨模型验收复核

日期：2026-10-19。角色：验收-DeepSeek，模型 `ollama-cloud/deepseek-v4.1-flash:1017`，session `term_31c1e6e9-496f-4c99-b727-09fda88d430c`。**总体判定：Stage C 可接受，限 Stage C 的运营／设备／独立单售接入及已采用 E02 输入补修、请求观察子门；但不是 FT-08 全量 V08、Stage D、原生／真人、M2 的通过。** 另有一项条款级保留：运营页当前没有“下一时段／日照／剩余经营秒”显示，PM/Codex 的 V08-05“页面接入通过”表述过宽；须把该项明确纳入 D-C03，或按 V08-05 补实现后再称该子项通过。未发现其他未披露的确定产品缺陷。

本报告只读：未启动游戏／引擎／runner／GUI，未读用户档，未改产品、测试、证据或任务状态，未 commit。PM 首验与 Codex 复核只作对照，不作为本报告通过依据。

## 1. 固定对象与实算身份

| 对象 | 实算结果 |
|---|---|
| 总提交 | `728c2556f2b960c46e34cbbcdefd5d8e0dc7815b`；该 commit 仅新增 `docs/verification/FT08-Stage-C-submission.md`。 |
| Stage C submission | 9,596B；SHA256 `a51cd3bfec0c3b16380e987140deaff88cafc1b290f347551ab6921dba0e0590`；工作树文件与 `728:path` 的 blob 一致。 |
| PM 首验 | 19,220B；SHA256 `a12044d3f0e7eb535b3c3ddf430de53f0e7e2c5e606a098fe52f51b8bda9c71d`；结论限 Stage C。 |
| Codex 复核 | 15,530B；SHA256 `7e85a5c873c1bdda0a95b6e01dc07aa35038dc97d6d26898a2023eb31b76bb97`；结论限 Stage C。 |
| 合同／采用 | v0.2.1 `eea2199b…8084`；采用记录 `decisions/2026-10-19-ft08-v021-adoption.md`；任务 `tasks/FT-08-information-pages.md` 明确 C 为运营＋设备＋独立单售，D 为整合／矩阵／故障／性能。 |
| 产品基线 | HEAD `728c2556`；`git status --short -uno` 为空；Stage C 产品 diff 从 `eb1f9291` 为 7 文件 +629/−18；content/assets/`project.godot`/`formal_main.tscn` 未变。C1 `a7845327` 至 728 无产品/内容差异，后续提交只加测试与证据。 |

## 2. 独立证据复算

### 2.1 索引与结果计数

我重读 12 个 run 的 `SHA256SUMS.json`，逐文件重算 **1,123/1,123** 条目（SHA/字节均匹配；12 个 run 含 PM 未纳的最早 sales 失败 run 31 条；PM 的 11 run/1,092 是其子集，不冲突）。逐结果 JSON 重数：

| 批次 | 我的计数 | 与声明 |
|---|---:|---|
| stage-c-screens：sales-02 / details-01 / details-render | 319/0、55/0、61/0 | 一致 |
| QC r2 `qc-02` | 389/0 | 一致 |
| matrix `matrix-01` | 5,016/1；核心 4,673/0、variants 338/1、setup 4、gate 1 | 一致 |
| regression `regression-01` | 19,383/0；E01 27、E02 39、K 3,838、NAV 15,270、GUARD 205、setup 3、gate 1 | 一致 |
| popup `popup-01` | 170/0 | 一致 |
| C2a 五门 | healthy 4/0；overflow 4/1；missing-exit 4/1；unbound 3/1；factory-null 3/1 | 一致；负例 gate=false |
| C1 | 57 项静态／check-only；首轮解析失败保留 | 与报告一致，未当作功能运行 |

这些是归档/结果检查数，不是新增游戏运行数；不同源、不同测试版本不能相加成“当前 HEAD 整轮 PASS”。**Stage C 的分批计数真实。**

### 2.2 旧 FAIL、索引与保护

| 旧对象 | 我的复算 | 保留状态 |
|---|---|---|
| `input-c3/reg-original-ft07ui` | 469/1；结果 SHA `ee9bd926…a2fc`；final=false | 原样；`204b0e33..728` 目录 diff 空。 |
| `matrix-01` | 5,016/1；SHA `a96319fd…8ebe`；final=false；唯一失败 `popup Esc closes popup only` | 原样；`0cf3dcb6..728` 目录 diff 空。 |
| 首轮 QC `qc-01` | 364/1；SHA `fc518d96…b6e`；final=false | 原样；`4b842616..728` 目录 diff 空。 |
| `details-c2/reg-ft07ui` | 469/10；SHA `84b0be92…a5dd`；final=false | 原样；`22b796da..728` 目录 diff 空。 |

新 `regression 19,383/0` 是采用五节点环后的新分组，不是把 469/1 或 469/10 改写成零失败；新 `popup 170/0` 是新测试源的定点补证，不是把 matrix 5,016/1 改成 5,016/0。旧 C1 解析失败、C2a 负例、sales-01 258/2、details-c 258/2 等也保留。**旧 FAIL/计数/索引真实，未被抹平。**

### 2.3 产品范围与证据层级

- Stage C 产品改动 7 文件：`formal_main`、`single_sale`、`observations`、`session`、`information_shell`、`information_text`、`reasons`；content、World/Tick/Commands/Layout、save 主体及 export preset 未变；未发现改 schema／价格／经营算法。
- Stage C 补图是 SubViewport／合成渲染，非原生；regression 的 `GUARD-02` 是 Control focus-exit，不是 OS 窗口失焦；popup 170/0 是实际 embedder→window_input 的有界路径，不是 native/真人全量。证据层级披露正确。
- 132 张有效截图我按声明来源核到：3 张业务补图＋120 张 matrix＋9 张 popup；各 run 另有 source 资产 PNG，不计入 132。未声称逐张目视全部。

## 3. Stage C 范围与通过线

Stage C 任务范围是运营＋设备＋独立单售；区域／研究在 Stage B，Stage D 承接整合／完整业务／视觉矩阵／故障／性能内存。按此边界，Stage C 的运营页、设备详情、单售、B1 确认、E02 C1/C2a、QC、matrix、popup、regression 证据**支持限 Stage C 的接入通过**。但有一个具体内容缺口：

### 3.1 保留项 G1：V08-05 的“下一时段／日照／剩余秒”未在运营页出现

- v0.2.1 §1.2 明确固定价要“显示下一确定时段”；V08-05 要求“当前／下一价分开”，v0.2.1 §2.1 运营页要求含当前/下一时段。
- 当前实现 `information_text.gd:44-56` 只显示“固定分时价”、最近一步 phase 名称和该步三类价格；全文件及 `information_shell.gd` 未检索到“下一时段／下一/剩余经营秒／日照”文本或控件。`information_text.operations` 没有 next phase、next sun、remaining seconds。
- PM 首验把“V08-05 页面接入”列入本阶段通过，Codex 复核也只写“固定价”，D-C03 仅用“时段”概括。这不是已证产品失败（Stage D 可承接完整时段），但**若 Stage C 声称 V08-05 页面接入通过，则表述过宽**；若 Stage D 承接，必须在 D-C03 明确点名“下一时段价格／日照／剩余经营秒”并给出补验判据。
- 建议：二选一——(a) 在 Stage C/D 前补这一显示并加定点证据；或 (b) 把 PM/Codex 的 V08-05 通过表述收窄为“当前固定价／当前时段接入通过；下一时段/日照/剩余秒归 D-C03”，D-C03 增列该具体字段。**不把它悄悄归入“时段”而不点名。**

这属于条款级保留，不需要否定其余 Stage C 证据；但若不处理，Stage C 的 V08-05 页面接入不能算完整。

## 4. D-C01～03 与 L-C01～06 的合理性

| 项 | 我的判断 | 说明 |
|---|---|---|
| **D-C01／V08-13 P2** | **合理，必须承接** | matrix 抽图运营页只有页壳/英文键名，补图 150% 有正常正文；不能证明 12 档正文完整。D 应等真实刷新完成，记录 text/source_t/geometry 并逐 12 档核四页关键正文、长金额、多原因、六卡/16 节点/密集列表及滚动动作；若正文持续缺失或动作不可达，按产品问题返修。 |
| **D-C02／单售变体** | **合理，但必须点名 B1 双向跨零** | 319/0 覆盖正库存变化、正→零、零库存出售，但未覆盖零→正、S2/S3、真实 queued 后成功成交/关闭不重复退款、目标等级/维修/结构风险分支。D 必须补这些；不能把 Q0 合法拒绝当成功成交。零→正是 B1 明确要求，不能只以“正→零”代替。 |
| **D-C03／完整业务、故障、预算** | **合理，需补 G1** | 网络/科研反例、逐座遥测、时段、0/1/59/60/61、多步/恢复、零 tick 现金、发布故障/retry、查询只读、A/B/C 性能/内存均未由 Stage C 的导航计数替代。D 须补；G1 的 next/sun/remaining 应写入此项。 |
| **L-C01／十方法动态** | **合理** | 采用稿是十包装静态透明＋指定动态校准，不要求每轮十种全调；regression 实际 7/10，retry/new_round/takeover 未调，后续相关整合补真实请求边界；不能反过来说项目完全没测 retry（旧 319/55 有真实 retry）。 |
| **L-C02／QC-Q1/H1** | **合理** | 正常 queued 与非 ready 先清 `_sale`，0 根符合源；不伪造 `_sale` 凑 1 根。未来真实保留同 nonce 的关闭路径再测。 |
| **L-C03／native、真人、Windows、OS 失焦** | **合理待验** | GUARD Control 失焦≠OS 失焦；归 FT-11/12 获准通道；无通道继续待验，不记失败。 |
| **L-C04／popup native/fallback** | **合理限定** | 170/0 只证实际嵌入路径；native/fallback 未跑；将来走 fallback 须证事件达窗、上下导航/Esc 顶层边界。 |
| **L-C05／旧 FAIL** | **合理** | 旧 469/1、5016/1 等保留；新 run 不覆盖旧失败；发布材料分版列。 |
| **L-C06／编排问题** | **合理保留** | popup 引用身份断言失败后继续执行，功能定点通过不等于编排修复；下批硬前置失败应停手/新预检，不能把旧断言改绿。 |

## 5. 未披露问题／过度声明检查

- **唯一实质保留是 G1**：运营页缺“下一时段/日照/剩余秒”，PM/Codex 的 V08-05 页面接入表述过宽；D-C03 只写“时段”不够具体。
- **D-C01 已披露** matrix 运营图只有页壳；不是未披露。
- **D-C02 已披露** 单售零→正/S2/S3/queued 成功；不是未披露。
- **D-C03 已披露** 完整业务/故障/预算；但 G1 需点名。
- **旧 FAIL 已保留**；无改写。
- **Stage C submission** 是草稿、明确非验收；PM/Codex 通过限 Stage C；没有宣称 FT-08/Stage D/M2。
- **计数**：PM 11/1092 与 Codex 12/1123 是子集关系，均真实；不是冲突。
- **产品范围**：7 文件 +629/−18；content/schema/价格未变；单售/观测是授权范围；没有发现未披露的经营规则改动。
- **popup L-C06** 是流程保留，不是产品缺陷。

## 6. 判定与交接

**Stage C 判定：可接受，限 Stage C 的运营／设备／独立单售接入与已采用 E02 输入/观察子门；不是 FT-08 全量 V08、Stage D、原生/真人/Windows 或 M2 的通过。** 结论成立的前提是把 G1 处理为以下之一：

1. **收窄表述**：PM/Codex 的 V08-05“页面接入通过”改为“当前固定价/当前时段接入通过；下一时段、日照、剩余经营秒未实现，归 D-C03”，并在 D-C03 增列该具体字段；或
2. **补实现/补证**：在 Stage C/D 前实现并验证下一时段价格、日照、剩余经营秒及跨六时段边界。

若不接受上述收窄/补证，则 **返修到 V08-05 运营页条款**；其余 Stage C 证据可保留，不需重跑全部 P1–P4。

其余 D-C01/C02/C03、L-C01～06 的边界合理；旧 FAIL、计数、索引、产品范围均已独立复核。Stage C 不是 Stage D 启动授权，不关闭 FT-08、不出 M2、不改产品/测试。

绝对路径：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-19-FT08-stage-c-deepseek-acceptance.md`。

## 7. 事实等级与限制

**已验证（静态/归档复算）**：728 提交身份；submission hash；12 run/1123 索引；各结果计数；旧 469/1、469/10、364/1、5016/1 及 final=false；旧目录 diff 空；产品 diff 7 文件/内容未变；C1 至 HEAD 产品无差异；C2a 五门计数；matrix 唯一失败；regression 分组；popup 170；132 张有效截图来源；运营页无 next/sun/remaining（源码检索）。

**推断（高置信）**：G1 是 V08-05 页面接入的实质缺项；PM/Codex 未把它点名为独立 D-C03 项，属于表述过宽；D-C01 若是刷新/捕获原因则 Stage D 可定点查，若是实际内容不刷新则为产品缺陷。

**假设/待验证**：D-C01 根因；D-C02 零→正/S2/S3/queued 成功；D-C03 完整业务/故障/预算；原生/真人/Windows；Stage D 结果；M2 包。

**限制**：本报告未运行游戏/引擎/native，未读用户档，未改产品/测试/证据/任务，未 commit；Stage C 是设计/实现阶段，不是 FT-08 全量验收。
