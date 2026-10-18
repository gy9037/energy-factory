# FT-07 S9：一次受影响回归、F 组、Mac 固定包与证据

- **执行：** Claude（claude-opus-5-5），会话 term_69db86ce-5450-4175-9ae7-400dc9a33cdb，2026-10-18（UTC）。
- **依据：**
  - `docs/FT-07-kickoff-checklist.md` v0.2 @ b697872：§12 S9 行（「一次受影响回归、F组、Mac固定包/证据与FT-07报告 | S1–S8，启动前守卫/数值与事务故障必过；未验逐项列出」）。
  - 同一文件 §9 F01–F04、共同纪律，§10 R-09（「F04分层固定负载实测，不先宣称O(N)或达标」），PM-R6。
  - 统筹常驻授权：按 S 表从 S7 连续执行到 S10 / 收尾，每批小批提交并附证据。
- **性质：** 执行者自测证据，不是验收结论。不自验收、不合入、不关任务。
- **快照：** 97161edb7466d5d44b2a657ccac3049fa0e157e9（S8）。只叠加一个新测试文件 `tests/formal/ft07_perf_runner.gd`（F04，只测量），只有叠加 v1。产品文件全部等于 HEAD。
- **FT-07 报告：** `docs/verification/FT-07.md`（与本目录同一提交）。
- **结论：**

  | 项 | 结果 |
  |---|---|
  | 受影响回归（同一快照，各跑一次） | ft07ui 469/0、ft07s 280/0、ft07b 720/0、ft07 205/0（A01 参考用例 v1）、ft09b04 210/0、ft04s 176/0、ft03m 397/0（只有声明过的一行 stderr）、m1 754/0、m1fb 71/0、ft05 2629/0、ft04m 258/0，均 PASS。**ft03ui 199/1**：与 S5–S8 相同的既有失败，驱动预先声明（§4.3） |
  | 启动前守卫 / 数值 / 事务故障 | 守卫：F02、F03 全部通过（下两行）。数值：ft07 的 A01 与 Python 精确参考逐项相同，ft03m / ft04m 通过。事务故障：ft07s 的 C 组（日志、签发、收据、提交、pending 重试）和 ft07b 的 B 组（图纸存储故障、链接守卫）通过 |
  | F01 固定包 | ZIP `0e7ed7b8…`（71 313 483 B），PCK `254a2d33…`（7 227 672 B，1378 个成员）。成员清单通过：脚本等于 HEAD，content 等于 HEAD，美术无缺失，无禁带成员，`codesign --verify` 退出 0。导出的程序在新 verification 目录启动，写出 `world-1.json`（第 1 轮、0 台设备）（§2） |
  | F02 启动守卫 | 20 份 argv 全部由 `ft02_launch_guard.py`（sha `9c969b4d…`，取自 3dc7983，与工作树相同）生成。守卫自测 `selftest: ALL PASS` |
  | F03 替身反例 | 20 个反例全部 REJECT，`spawn` 调用 0 次；2 个对照都启动，日志落在 canonical 目录。替身目录与真实默认根的元数据前后相同，临时目录已删除，结束时没有 Godot 进程（§3） |
  | F04 规模测量 | 无头 552/0、真实渲染 552/0、包内 494/0（k=5）。只测量，不设门槛，不宣称 O(N)。F06 上 UI 确认帧 0.5–1.2 s，超过 FT-02 候选值很多（§1 出入第 1 条，§2.3） |
  | 隔离与完整性 | 进程门禁 87 份，全部零实例；16 次运行的默认根元数据前后相同；快照输入不变；HOME canary 读、写都被拒绝；最终核对 ZIP、app 成员、快照、叠加和默认根都与基准一致（§5） |
  | 产品代码 | **未改**。只新增测试文件 `tests/formal/ft07_perf_runner.gd`（711 行） |
  | **待统筹裁定** | §1 出入第 1–12 条。重点：第 1 条（F06 上的 UI 长帧，R-09 是否上调）、第 2 条（F06 由数据夹具打开）、第 6 条（导出在运行目录外留下的未跟踪文件） |

## 1. 本批范围

**做了什么：**
- **受影响回归。** 在固定快照上把 formal 的 12 个 runner 各跑一次（parse 之外）。
- **F 组。** F01 导出与成员清单、包启动；F02 守卫生成的 argv 与守卫自测；F03 替身反例；F04 分层测量（模型、存档、会话、界面），无头、真实渲染、包内三次分开记录。
- **报告。** 本目录 README 与 `docs/verification/FT-07.md`（S1–S9 汇总、未验项、待裁定汇总）。

**与检查单的出入，请统筹裁定：**

1. **F06 上的 UI 长帧（R-09「严重卡顿上调」）。**
   - 在 dense6 F06（本场 676 台）上，「确认应用」那一帧（签发 + 应用 + 保存 + 下一帧）p50 / max 为：无头 521.4 / 691.4 ms，真实渲染 472.8 / 507.5 ms，包内 800.2 / 1228.9 ms。打开弹框的帧在真实渲染下为 676.1 ms。
   - 帧间隔超过 FT-02 候选 33 ms 的次数：无头 24 / 41，真实渲染 40 / 41，包内 23 / 31。
   - FT-02 的 4 / 15 / 33 ms 候选未锁定，本批只计数，不判通过或失败。R-09 写明「严重卡顿上调」，是否上调、是否要求在 S1+S2（#116）或另案处理，请统筹裁定。
2. **F06 由数据夹具打开。**
   - 当前产品没有打开 F02–F06 的命令。「最大实际可用场地」若按当前产品能到达的范围，只有 F01。
   - 本批照 FT-05 V09 的 dense 夹具做法，在数据上打开全部场地并买齐扩建，再在 F06 上测；首场 F01 同时测。dense6 的世界 hash 与 FT-05 dense 相同（runner 断言）。
   - 请确认 F06 这一规模可以作为 F04 的「最大场地」。
3. **夹具金额。** 夹具把金币设为 `PERF_COINS`（`perf_coins_uC` = 100000000000000），使所有买入都有足够资金。这是夹具值，不是游戏中可达的余额。
4. **复杂度。** 本批只有两种本场规模（111–128 台和 676–693 台）和四种全局规模（111、676、1783、1885 台），不足以拟合复杂度，所以不宣称 O(N)，也没有给静态算术估计。所有数字都来自真实运行。
5. **单次长时间的 replace_half。** 会话层在 dense_f06 上的一次 replace_half 应用（含保存）无头为 1046.3 ms；同一用例在真实渲染下 118.7 ms，包内 182.1 ms。这一项每次运行只采一个样本，没有重跑，原因未查。
6. **导出在运行目录外留下的文件。**
   - 导出按 M1 / FT-05 的做法以工作树为 `--path`。编辑器扫描了整个工作树，在运行目录外动了 329 个路径（全部是未跟踪文件，没有跟踪文件被修改，§5.1）：
     - `.godot/` 127 个；`builds/` 18 个（本批 ZIP 所在目录）；`tests/formal` 3 个（目录和 2 个 `.uid`）；
     - S7 运行目录 51 个、S8 运行目录 65 个（证据 `.gd` 的 `.uid`）；批 D 运行目录 65 个（59 个 `.import`、1 个 `.uid`、5 个目录）。
   - 这些证据目录中的图片和脚本没有进包（PCK 成员只有 `.godot`、`assets`、`content`、`src` 和两个工程文件）。新增的未跟踪文件都没有提交，也没有删除。
   - 与 FT-05 §6.1 同类。是否清理、由谁清理，请统筹裁定。
7. **包内测量不是导出的程序。**
   - `pack-perf` 用固定编辑器引擎 4.7.2 加 `--main-pack <PCK>` 运行 runner 的副本：被测的是包内的产品脚本和资源，runner 本身在包外。
   - 导出的模板程序只用于 `pack-startup`（启动、写出第一代存档、退出）。
   - `pack-perf` 的 k = 5，工作树上两次是 k = 7。k 在批处理脚本中运行前写定（`drivers/batch-c246.sh`）。
8. **负载。** 测量时本机有其他进程（next-server、opencode、fseventsd、BambuStudio）。
   - 三次测量和 reg-ft04m 都在「1 分钟和 5 分钟负载都 < 20」之后启动（§4.4），但不是空闲机器。
   - 无头和真实渲染之间的差别（例如 dense6 F06 rotate_1x1 报价 54.8 / 118.3 对 28.7 / 29.2 ms）不能归因于渲染方式。
9. **截图。** F01 列了截图，本批没有截图：没有实窗矩阵，真实渲染测量在 SubViewport 中完成。实窗、截图和原生输入在 S10（V7 / E03）。各运行的 PID 在 `<label>-process.json`。
10. **reg-ft04m 的负载门槛（S4 第 14 条起，S8 第 8 条）仍待裁定。** 本批沿用同一门槛，258 / 0 PASS。M-17 计时 2533.7 µs/步（自举 157.0），S8 为 1842.2。
11. **ft03ui 的既有失败（S5 第 12 条起，S8 第 9 条）仍待指示。** 本批没有改 `tests/formal/ft03_ui_runner.gd`。
12. **`drivers/f04_tables.py` 在运行后改过。**
    - 它只读各标签的 `result.json`，生成 `f04-tables.md`，不启动引擎，不影响任何结果。
    - 运行后我改了几次：加入各分段列（规范化 / 排序 / 匹配 / 问题 / 风险计算 / qk 文档 / 深拷贝），加入超候选计数，并补了列的说明。
    - 本目录只保存最终版（sha `8c73d6b4…`），中间版本没有保存。用它重新生成的表与提交的 `f04-tables.md` 相同（§6）。

**不在本批：**
- S10：原生输入（E03 / V7）、实窗与截图、产品验收、独立测试。
- KL-05-01（FT-05 同步长阻塞）：继续另案，本批的报价测量不用于消项。
- 等裁定的事项：见 `docs/verification/FT-07.md` §7。

## 2. F01 与 F04

### 2.1 固定包

- **导出。** 做法与 M1 / FT-05 IR-04 相同：
  - 固定编辑器引擎，`--headless --path <工作树> --export-debug macOS <ZIP>`，经守卫启动；
  - ZIP 事先不存在；导出前后产品树都等于 HEAD；沙箱禁止写两个默认存档根。
  - 用时 300.1 s，退出 0，没有 ERROR 行。stderr 只有一条 WARNING：编辑器发现 FT-05 证据目录中另一个 `project.godot` 并跳过该目录。
- **ZIP：** `builds/formal-f1/97161edb7466d5d44b2a657ccac3049fa0e157e9/macos/EnergyFactoryFormalF1-FT07.zip`，sha256 `0e7ed7b81acfd6367384075fef4b2de3ce36f2d6186a36a826b1f0ea0477ea6d`，71 313 483 B。按共同纪律，ZIP 不提交。
- **PCK：** sha256 `254a2d33d6d631365da924ba82671f66397407c33b12c5996e26c4bd1a0ca9f3`，7 227 672 B，格式 4，引擎 4.7.2。
- **成员（`package/manifest.json`、`package/pck-members.json`）。**
  - 1378 个，都按 MD5 核对：`.godot` 654、`assets` 651、`content` 5、`src` 66、remap 1、`project.binary` 1。
  - 33 个 `.gdc` 对应 HEAD 的 `src/formal/*.gd`；content 等于 HEAD 的 blob；HEAD 中 `assets/formal` 的 649 个美术源都有对应的导入成员；没有禁带成员。
  - 与 FT-05 IR-04 的包相比 +918 / −0。`codesign --verify` 退出 0。app 成员的 hash 在清单中。
- **启动（`pack-startup`）。**
  - 导出的模板程序，`--headless --quit-after 8`，新的 verification 目录。
  - 写出 `world-1.json` 后退出 0：seq 1，第 1 轮，`coins_uC` 2000000000，已研究 T1-00，0 台设备。

### 2.2 F04 runner（`tests/formal/ft07_perf_runner.gd`，711 行）

- **只测量。** 不改产品文件，任何耗时都不是判据。退出码只反映检查项（夹具 hash、数量、意图结果、信封大小等）。
- **夹具。** 做法同 `tests/formal/ft05_v09_runner.gd` 的 `build("regular")`：全部科技、买齐扩建；每个开放场地 N1–N4 + U1（L2）、4 × G1、4 × C1，其余可建格按行扫描放 U1（L2，rot 0）。
  - `dense6`：六个场地都开放（世界 hash 等于 FT-05 dense）。全局 1783 台；F01 111、F06 676。
  - `dense_f01` / `dense_f06`：只开放 F01 / F06。全局 111 / 676 台。
  - `max_u1`：六个场地，每个可建格一台 U1（L2）。全局 1885 台；F01 128、F06 693。
- **意图（F01、F06 各一组）。** keep；rotate_1x1（每台 1×1 设备转一次，即移动）；sell_half；replace_half（每隔一台 U1 换成同格 C1，即卖 + 买）；mixed；sell_all；buy_all（sell_all 之后的世界上重新放回原布局）。
- **分层。**
  - 模型：每个夹具 / 场地 / 意图采 k 次。报价各段单独计时（规范化、排序、匹配、问题、风险、qk 文档），然后整个报价、纯 apply；在候选世界上计深拷贝、`World.validate`、编码、解码。
  - 存档：`WorldStore.commit`，真实写到 scratch。
  - 会话：真实 Session，k 次 rotate_1x1 的报价 / 签发 / 应用（含保存），再一次 replace_half；每次签发后记 I 的大小。
  - 界面：真实 formal 主场景放在 1280×720 SubViewport（UI 100%）中，`_process` 计时；打开弹框后每轮重建差额表、点「应用」、确认应用；记录每次主循环间隔。
- **三次运行。**
  - `perf-headless`：工作树快照，`--headless`，k = 7。视口由 dummy 渲染器处理，界面数字不含真实绘制。
  - `perf-render`：工作树快照，不加 `--headless`，k = 7。显示 macOS / Apple M1 Max，144 Hz，vsync 1；SubViewport 每帧由真实渲染器绘制。
  - `pack-perf`：包内（§1 出入第 7 条），`--headless`，k = 5。
- `--render` 是驱动的参数，不传给游戏，只是去掉 `--headless`。

### 2.3 F04 摘要

每格为 k 次样本的 **p50 / max**，单位 ms，不取平均。完整表格（全部 42 个模型用例、所有分段）见 `f04-tables.md`。三列分别是无头 / 真实渲染 / 包内，不合并。

**模型层：整个报价（`Layout.quote`）**

| 夹具 | 场 | 意图 | N本场 / N全局 | 留/移/买/卖 | 风险 | 无头 | 真实渲染 | 包内 |
|---|---|---|---|---|---|---|---|---|
| dense6 | F01 | keep | 111 / 1783 | 111/0/0/0 | 0 | 4.7 / 6.1 | 4.6 / 5.2 | 6.0 / 6.3 |
| dense6 | F01 | replace_half | 111 / 1783 | 62/0/49/49 | 51 | 6.0 / 7.0 | 6.0 / 6.4 | 6.0 / 8.4 |
| dense6 | F06 | keep | 676 / 1783 | 676/0/0/0 | 0 | 28.0 / 33.2 | 24.6 / 26.1 | 32.0 / 34.5 |
| dense6 | F06 | rotate_1x1 | 676 / 1783 | 8/668/0/0 | 0 | 54.8 / 118.3 | 28.7 / 29.2 | 35.4 / 40.0 |
| dense6 | F06 | replace_half | 676 / 1783 | 344/0/332/332 | 335 | 46.4 / 118.4 | 36.0 / 37.9 | 46.2 / 56.2 |
| max_u1 | F06 | rotate_1x1 | 693 / 1885 | 0/693/0/0 | 0 | 37.0 / 80.5 | 28.7 / 29.1 | 47.0 / 61.2 |
| max_u1 | F06 | replace_half | 693 / 1885 | 347/0/346/346 | 346 | 39.5 / 72.1 | 32.8 / 36.8 | 46.8 / 57.4 |

**模型层：dense6 F06 rotate_1x1 的其余分段（候选世界，信封 145 981 B）**

| 分段 | 无头 | 真实渲染 | 包内 |
|---|---|---|---|
| 匹配 | 7.4 / 29.2 | 6.1 / 6.1 | 6.1 / 8.1 |
| 排序 | 5.4 / 7.4 | 2.3 / 2.5 | 2.3 / 3.6 |
| apply（纯） | 74.4 / 399.0 | 52.1 / 55.3 | 60.0 / 85.3 |
| 原世界深拷贝 | 6.7 / 7.5 | 4.0 / 4.8 | 4.1 / 4.6 |
| 校验 | 24.8 / 49.0 | 16.9 / 17.8 | 21.1 / 22.2 |
| 编码 | 15.5 / 51.7 | 12.1 / 13.5 | 12.7 / 17.0 |
| 解码 | 152.7 / 361.2 | 109.9 / 111.5 | 122.8 / 146.8 |

**存档层：`WorldStore.commit`（都 ≤ 1 048 576 B 上限）**

| 夹具 | N全局 | 信封 B | 无头 | 真实渲染 | 包内 |
|---|---|---|---|---|---|
| dense_f01 | 111 | 10 733 | 9.4 / 10.2 | 9.1 / 9.8 | 12.8 / 17.2 |
| dense_f06 | 676 | 55 129 | 49.5 / 66.2 | 49.0 / 50.6 | 59.9 / 87.5 |
| dense6 | 1783 | 142 381 | 142.5 / 246.5 | 127.1 / 129.2 | 188.5 / 273.2 |
| max_u1 | 1885 | 150 313 | 140.0 / 159.1 | 133.5 / 154.4 | 230.6 / 325.2 |

**会话层：`layout_apply`（含保存）与 I 大小**

| 夹具 | 场 | N本场 / N全局 | 无头 | 真实渲染 | 包内 | I（条目 / 项 / JSON B） | replace_half 单次应用（无头 / 渲染 / 包内） |
|---|---|---|---|---|---|---|---|
| dense6 | F01 | 111 / 1783 | 162.4 / 246.4 | 153.6 / 163.4 | 291.5 / 418.9 | 1 / 111 / 4069 | 160.3 / 156.3 / 255.3 |
| dense6 | F06 | 676 / 1783 | 212.5 / 240.1 | 189.0 / 196.8 | 329.2 / 539.3 | 1 / 676 / 24160 | 290.1 / 201.7 / 404.6 |
| dense_f01 | F01 | 111 / 111 | 23.2 / 33.1 | 16.9 / 18.4 | 40.0 / 318.1 | 1 / 111 / 4069 | 24.4 / 20.1 / 58.9 |
| dense_f06 | F06 | 676 / 676 | 114.5 / 155.9 | 101.8 / 107.9 | 176.9 / 579.1 | 1 / 676 / 24160 | **1046.3** / 118.7 / 182.1 |
| max_u1 | F06 | 693 / 1885 | 316.8 / 501.5 | 198.6 / 208.5 | 304.8 / 377.8 | 1 / 693 / 24751 | 320.2 / 216.2 / 307.8 |

会话层的报价和签发：dense6 F06 无头 31.4 / 40.0 和 32.4 / 75.0，max_u1 F06 无头 39.5 / 59.0 和 43.8 / 73.7（其余见表）。

**界面层（SubViewport 1280×720，UI 100%）**

- 「确认」= 签发 + 应用 + 保存；「帧」= 该动作 + 随后一帧。
- 超候选 = 帧间隔中超过 4 / 15 / 33 ms 的个数 / 帧间隔总数。真实渲染开了 vsync（144 Hz），每个间隔至少约 6.9 ms，所以「超 4 ms」在真实渲染下总是全部，不能与无头比较。

| 夹具 | 场 | N本场 | 确认（无头 / 渲染 / 包内） | 帧：确认（无头 / 渲染 / 包内） | 最大帧（无头 / 渲染 / 包内） | 超候选（无头 / 渲染 / 包内） |
|---|---|---|---|---|---|---|
| dense6 | F06 | 676 | 345.7 / 447.2；304.9 / 338.0；515.2 / 847.0 | 521.4 / 691.4；472.8 / 507.5；800.2 / 1228.9 | 691.4；676.1；1228.9 | 36/36/24 / 41；41/41/40 / 41；28/28/23 / 31 |
| dense6 | F01 | 111 | 178.1 / 213.5；178.4 / 193.5；247.6 / 360.9 | 199.8 / 245.7；210.9 / 225.1；284.5 / 402.7 | 245.7；225.1；402.7 | 28/17/0 / 41；41/19/5 / 41；24/13/8 / 31 |
| max_u1 | F06 | 693 | 356.9 / 405.1；314.3 / 328.2；402.3 / 455.7 | 505.8 / 564.5；469.2 / 478.5；566.7 / 693.6 | 564.5；478.5；693.6 | 32/23/17 / 41；41/39/23 / 41；23/17/14 / 31 |

- `_process` 本身每帧不超过 0.9 ms，只有真实渲染 dense6 F06 的一帧为 14.9 ms。长帧来自动作本身（重建差额表、应用、保存）及其后一帧，不是 `_process`。
- 启动、打开弹框、重建差额表、点「应用」的耗时和帧见 `f04-tables.md`。

## 3. F02 与 F03

### 3.1 F02

- 本目录全部 20 份 `*-argv.json`（12 个回归、parse-perf、两次 perf、export、pack-startup、pack-perf、F03 的两个对照）：
  - argv 都由守卫生成：`++` 之前恰好一个 `--log-file <vdir>/godot.log` 和一个 `--verification-dir`，是同一个 canonical 目录；前面是沙箱前缀。
  - 驱动从不自己拼这两个参数。
- 守卫 `drivers/launch_guard.py` 取自 3dc7983:`docs/ft02/ft02_launch_guard.py`，sha256 `9c969b4d8b3f172983a495453d1e9e3cdc33f19b23e3844b706996b083d09330`，与工作树中的文件相同。
- 自测：`python3 -I launch_guard.py selftest`，在沙箱内，只用临时目录，不启动进程，结果 `selftest: ALL PASS`。见 `f02-result.json`。

### 3.2 F03

- 在临时目录 `$T` 中建替身默认根 U（`$T/home/Library/Application Support/EnergyFactoryFormalF1`）、P4 和各种链接（`guard.fixture`）。
- 每个用例都经 `guard.run`，用固定引擎和真实（沙箱内）的 spawn，探针脚本为 `drivers/f03_probe.gd`。

| 用例 | 结果 | 守卫给出的原因 |
|---|---|---|
| 绝对链接 / 相对链接 / 祖先链接 / 中间段链接 → 替身 U；大小写变体；`..` 进入 U；vdir = U 的父目录；U 下不存在的子目录（8 个） | REJECT，spawn 0 | overlaps protected dir（替身 U） |
| 链接 → 替身旧根 P4 | REJECT，spawn 0 | real path names the legacy demo dir |
| 目录链接环 | REJECT，spawn 0 | cannot canonicalise |
| `godot.log` 为链接（指向受保护文件）/ 悬空链接 | REJECT，spawn 0 | godot.log is a link |
| `godot.log` 为受保护文件的硬链接 | REJECT，spawn 0 | godot.log has another hard link |
| `godot.log` 为目录 | REJECT，spawn 0 | godot.log is not a regular file |
| 相对路径 / 空路径 | REJECT，spawn 0 | not an absolute path |
| 两次检查之间 canonical 目标改到替身 U | REJECT，spawn 0 | overlaps protected dir |
| 两次检查之间 canonical 目标改到另一个安全目录 | REJECT，spawn 0 | real path changed while creating it |
| 调用者自带 `--log-file` / `--verification-dir` | REJECT，spawn 0 | launcher owns … |
| 对照：不存在的安全目录；链接别名 → 安全目录（argv 用真实路径） | SPAWNED | 引擎日志落在 canonical 目录 |

- **canonical 目标的更换。** 驱动只对一次 `os.makedirs` 调用做包装，在第一次和第二次检查之间把链接改指向。守卫文件没有改。
- **记录。** 每个用例前后都有进程门禁（`f03-NN-process-gate.json`）；watchdog 600 s，未触发；互斥模式包含 `EF-P5-TEST`。
- **元数据。** 替身目录和真实默认根前后递归比较 lstat 的 mode / size / mtime_ns / inode / nlink，不读内容（只读了对照目录中的日志）。
- **结束。** HOME canary 再测一次，读写都被拒绝（`f03-home-canary.json`）；临时目录已删除；没有 Godot 进程。
- 真实默认根不作破坏性反例。见 `f03-result.json`。

## 4. 运行清单

### 4.1 输入

- 快照 `source/` 取自 HEAD 97161ed 的已跟踪文件，范围与 S8 相同（`project.godot`、`formal_main.tscn`、`src/formal`、`content`、`assets/formal`、`tests/formal`），共 1387 个文件，清单见 `fixed-input.json`。
- **叠加 v1。** 只有一个新文件 `tests/formal/ft07_perf_runner.gd`（`cecb5bf3ac76eb15…`，HEAD 中没有）。副本在 `drivers/under-test-v1/`；包内测量用的副本 `drivers/ft07_perf_runner.gd` 与它相同（驱动断言）。
- **其余文件。** `src/formal`、`tests/formal`、`content` 的其余已跟踪文件逐字节等于 HEAD（prepare 断言）。prepare 时产品树没有差异，未跟踪的只有 `src/formal` 下 10 个既有 `.uid`。
- **纹理缓存。** 按 `*.svg.import` / `*.png.import` 绑定 651 项，都按 `.md5` 的 `source_md5` 与快照中的源文件核对，取自工作树的 `.godot/imported`。见 `import-cache-binding.json`。
- **A01 参考用例。** `a01-cases-v1.json`（默认种子 20261017），与 S3–S8 相同，只供 reg-ft07 使用。

### 4.2 结果

| 标签 | runner / 动作 | 结果 | 检查 / 失败 | 用时 s |
|---|---|---|---|---|
| parse-perf | ft07_perf_runner `--check-only` | PASS | — | 0.9 |
| reg-ft07ui | ft07_ui_runner | PASS | 469 / 0 | 10.5 |
| reg-ft07s | ft07_session_runner | PASS | 280 / 0 | 1.9 |
| reg-ft07b | ft07_store_runner | PASS | 720 / 0 | 3.4 |
| reg-ft09b04 | ft09_b04_runner | PASS | 210 / 0 | 2.8 |
| reg-ft04s | ft04_session_runner | PASS | 176 / 0 | 12.4 |
| reg-ft03m | ft03_model_runner | PASS | 397 / 0 | 14.6 |
| reg-m1 | m1_runner | PASS | 754 / 0 | 4.3 |
| reg-m1fb | m1_feedback_runner | PASS | 71 / 0 | 2.2 |
| reg-ft05 | ft05_runner | PASS | 2629 / 0 | 102.8 |
| reg-ft07 | ft07_model_runner（`--cases=a01-cases-v1.json`） | PASS | 205 / 0 | 1.6 |
| reg-ft03ui | ft03_ui_runner | PASS（只有声明过的既有失败） | 199 / 1 | 2.1 |
| perf-headless | ft07_perf_runner，k = 7 | PASS | 552 / 0 | 97.9 |
| perf-render | ft07_perf_runner，k = 7，真实渲染 | PASS | 552 / 0 | 84.5 |
| reg-ft04m | ft04_model_runner | PASS | 258 / 0 | 21.6 |
| export | 导出 ZIP | PASS | — | 300.1 |
| pack-startup | 导出的模板程序 | PASS | — | 3.0 |
| pack-perf | ft07_perf_runner，包内，k = 5 | PASS | 494 / 0 | 92.2 |
| f03（f03-01…f03-22） | 20 个反例 + 2 个对照 | PASS | 22 / 0 | 对照 1.3、0.4 |
| f02、final | 不启动引擎（f02 的守卫自测不启动进程） | PASS | — | — |

- reg-ft03m 的 stderr 有一行预先声明的允许错误：`ERROR: Parse JSON failed. Error at line 0: Expected 'true', 'false', or 'null', got 'not'`，来自 t09 故意喂入的非 JSON 存档，与 S3–S8 相同。驱动只对 ft03m 放行这一行。
- export 的 stderr 见 §2.1；其余标签的 stderr 都为空。
- 所有运行都只跑了一次，没有重跑，没有失败后保留的 NOT PASS 记录。

### 4.3 ft03ui 的既有失败

- 失败项「FT-04 R2 UI catch-up done: ready, t=203, report notice」，与 S5–S8 相同：`tests/formal/ft03_ui_runner.gd` 期望的 notice 文字早于 6a6f80c（M1），其余 198 项都通过。
- 驱动的 `KNOWN_FAIL` 与 S8 相同，只对 ft03ui 有效，失败列表必须恰好等于这一项。
- 本批没有叠加产品文件，所以没有 `base` 模式运行（S8 的 `reg-ft03ui-base` 已证明换回 HEAD 后失败相同）。

### 4.4 负载等待

- **门槛。** 「1 分钟和 5 分钟负载都 < 20」，每 30 s 读一次，不设读数上限，在等待前固定，写在 `load-wait.log` 首行。只用于 perf-headless、perf-render、reg-ft04m、pack-perf 这四次计时运行，由批处理脚本判断，不是驱动。
- **读数。**
  - perf-headless 前 14 次：08:51:50 首读 36.50 / 25.60，08:58:21 达标（13.15 / 19.21）。
  - perf-render 前 55 次：09:27:02 达标（15.41 / 19.65）。
  - reg-ft04m 前 1 次：09:28:29（14.24 / 18.17）。
  - pack-perf 前 1 次：09:35:14（18.75 / 19.29）。
- **门禁记录的负载（1 / 5 分钟）。** perf-headless 13.15 / 19.21，perf-render 15.41 / 19.65，reg-ft04m 14.24 / 18.17，export 18.57 / 17.99，pack-perf 18.75 / 19.29。占 CPU 最多的是 next-server、opencode、fseventsd、BambuStudio（`*-process-gate.json` 的 `top_cpu`）。
- **日志的写法。**
  - 前三次的读数由 `drivers/batch-c245.sh` 写到它自己的输出，`drivers/batch-c246.sh` 开始时把这些行连同首行说明写进 `load-wait.log`。
  - pack-perf 的读数由 `batch-c246.sh` 直接追加。
  - 两份脚本都是 `/tmp/ir04/` 下原脚本的副本。

### 4.5 驱动版本

- `drivers/s9_run.py` 只有一版：`10c9b56035e4269aeb5670c21f8905339c0aa26fe1ed3215a41c22c5ea93e223`（759 行）。
  - 写于 prepare 之前，之后没有修改。所有 `*-argv.json` 的 `wrapper_sha256` 都是这个值。
  - 由 S8 的驱动（快照、叠加、门禁、隔离、证据布局）和 FT-05 IR-04 的驱动（导出、PCK 读取、成员清单、包运行、final）改写而成。新写的部分：F02 / F03 模式、`--render`、`pack perf`。
- `drivers/launch_guard.py` 与 S3–S8 相同，取自 3dc7983，未改。
- `drivers/f03_probe.gd`：F03 对照用的探针（`dca596c82c7ac95e…`，6 行）。
- `drivers/worktree_scan.py`：导出前后对工作树做 lstat 快照和差异（`8a7749e3bac34efe…`），不读内容。
- `drivers/batch-c245.sh`、`drivers/batch-c246.sh`：两份批处理脚本（§4.4）。
- `drivers/f04_tables.py`：运行后改过，见 §1 出入第 12 条。

## 5. 隔离与完整性

- **沙箱。** 每次引擎运行都经 `sandbox-exec -f game-sandbox.sb`（导出用 `export-deny-default-writes.sb`），规则说明见 `isolation.json`：
  - 子进程不能读 HOME，只有三个例外：本运行目录、固定引擎 app、解包后的 app。也不能写 HOME，只有本运行目录例外。
  - 快照内只有 `.godot` 可写。
  - 两个默认存档根（`EnergyFactoryFormalF1`、`EnergyFactoryP4`）不可写；导出的配置也禁止写这两个根。
- **观察的系统路径。** `org.energylab.energyfactory.formaltest` 的 savedState 和 prefs plist，前后元数据相同。
- **HOME canary。** 自有标记文件 `../run-20261018T084124Z-s9-home-canary/own-marker.txt`（内容为 `FT07 S9 self-owned HOME boundary canary`）。prepare 和 F03 两次在沙箱内读、写都被拒绝（`home-canary.json`、`f03-home-canary.json`）。
- **进程门禁。** 共 87 份 `*-process-gate.json`，全部 `clear: true`：
  - 运行前及其他 22 份：prepare、cases-v1、f02、final，以及 F03 以外的 18 个运行标签各 1 份；
  - 运行后 41 份（`after-*`）：这 18 个标签、f02，以及 F03 的 22 个用例；
  - F03 共 24 份（`f03-*`）：22 个用例各 1 份，另有开始（`f03-process-gate.json`）和结束（`f03-end-process-gate.json`）各 1 份；
  - 模式为 `/Contents/MacOS/(Godot|Energy)|EF-P5-TEST`，门禁也记录负载和占 CPU 最多的进程。
- **默认根。**
  - 16 次运行有前后比较（`*-default-comparison.json`），元数据（mode / size / mtime / inode / nlink）全部相同，观察的系统路径也相同；只比元数据，不读内容。
  - export 的比较在 `export-result.json`（`defaults_identical`），F03 的在 `f03-result.json`。parse-perf 只有运行前记录。
  - final 再与 prepare 的基准比较一次，相同。
- **输入完整性。** 17 次快照运行后，快照输入都与 `fixed-input.json` 一致（`changed_files` 全部为空）。
- **final（`final-integrity.json`）。** 源 sha 97161ed 未变；ZIP 和 app 成员与清单相同；快照没有改动；工作树中的叠加文件与副本相同；默认根和观察路径与基准相同。

### 5.1 导出对工作树的影响

- `worktree_scan.py mark` 在导出前对工作树做 lstat 快照（`worktree-export-before.json`，44 551 个未跟踪项），导出后 `diff` 写出 `worktree-export-delta.json`。
- **运行目录外动了 329 个路径**（mtime 或 inode 变化，或新出现）：

  | 位置 | 数量 |
  |---|---|
  | `.godot/imported` | 119（含目录本身） |
  | `.godot` 其余（目录、`editor/` 3、`uid_cache.bin`、`global_script_class_cache.cfg`、`exported/` 2） | 8 |
  | `builds/` | 18 |
  | `tests/`（`tests/formal` 目录和 2 个 `.uid`） | 3 |
  | `docs/`（S7、S8、批 D 的运行目录，见 §1 出入第 6 条） | 181 |

- **其他统计。** 运行目录内 22 个。新出现的未跟踪文件 132 个：运行目录内 17 个，其余 115 个都是 `.uid`。消失的未跟踪文件 0 个。不读内容（`contents_read: false`）。
- **跟踪文件未变。** 导出前后 `git diff` 为空。

**未提交的内容：**
- `source/` 快照；
- 各标签下的 `scratch/` 和存档以外的工作文件；
- 所有 `.uid`（含 `drivers/` 下 2 个）；
- ZIP 和解包后的 app（在 `builds/` 下）。

## 6. 复现

在工作树根目录执行。路径含空格，必须加引号。

```bash
E="docs/verification/evidence/ft07/run-20261018T084124Z-s9"
D="$E/drivers/s9_run.py"
python3 -B "$D" prepare                  # 快照 + 叠加 v1 + 纹理缓存 + 守卫 + 沙箱 + canary + 基准，不启动引擎
python3 -B "$D" parse perf
python3 -B "$D" cases                    # A01 参考用例，只供 reg-ft07 使用
python3 -B "$D" run reg-ft07ui ft07ui    # 同理：ft07s、ft07b、ft09b04、ft04s、ft03m、m1、m1fb、ft05
python3 -B "$D" run reg-ft07 ft07 "--cases=$(pwd)/$E/a01-cases-v1.json"
python3 -B "$D" run reg-ft03ui ft03ui
# 以下各项先等 1 分钟和 5 分钟负载都 < 20（drivers/batch-c245.sh）
python3 -B "$D" run perf-headless perf --k=7
python3 -B "$D" run perf-render perf --k=7 --render
python3 -B "$D" run reg-ft04m ft04m
# drivers/batch-c246.sh
python3 -B "$E/drivers/worktree_scan.py" mark export
python3 -B "$D" export
python3 -B "$E/drivers/worktree_scan.py" diff export
python3 -B "$D" manifest
python3 -B "$D" pack pack-startup startup
python3 -B "$D" pack pack-perf perf --k=5   # 先等负载
python3 -B "$D" f03
python3 -B "$D" f02
python3 -B "$D" final
python3 -B "$E/drivers/f04_tables.py" perf-headless perf-render pack-perf   # 由 result.json 重新生成 f04-tables.md
```

- **本目录的实际次序（UTC）：**
  1. prepare（叠加 08:46:56）→ parse-perf（08:46:58）→ cases；
  2. reg-ft07ui → reg-ft07s → reg-ft07b → reg-ft09b04 → reg-ft04s → reg-ft03m → reg-m1 → reg-m1fb → reg-ft05 → reg-ft07 → reg-ft03ui（08:49:59 结束）；
  3. 等负载 → perf-headless（08:58:21–08:59:59）→ 等负载 → perf-render（09:27:03–09:28:27）→ reg-ft04m（09:28:30–09:28:51）；
  4. mark → export（09:30:00–09:35:00）→ diff → manifest → pack-startup（09:35:11）→ pack-perf（09:35:15–09:36:47）；
  5. f03（f03-21、f03-22 两个对照在 09:37:00–09:37:03）→ f02 → final（09:37:05）。
- **驱动不覆盖已有结果。** 同名标签或 ZIP 已存在时直接中止，所以复现要在新目录中进行，或换标签名，并先移走 ZIP。
- **快照的来源。** prepare 用 `git archive HEAD`。要逐字节复现，需先检出 97161ed，再按 `fixed-input.json` 的 sha 放入 `drivers/under-test-v1/ft07_perf_runner.gd`（或检出含本目录的提交，那时 `tests/formal/ft07_perf_runner.gd` 已在 HEAD 中，overlay 的「新文件」断言需相应调整）。
- **引擎。** `../energy-factory/.tools/godot-macos/` 下的固定版本 4.7.2-stable（编辑器 sha `c7cccbf8fb143e34…`，模板 sha `88df5e2e6fee9908…`）。
- **重新生成表。** `f04_tables.py` 只读 `result.json`，输出与提交的 `f04-tables.md`（sha `ebb7846056559303…`）相同。

## 7. 文件

- `README.md`：本文件。
- `SHA256SUMS`：除 `source/` 和它自身之外，所有提交文件的 sha256，格式为 `sha  ./路径`。
- `fixed-input.json`：快照清单、叠加记录、与 HEAD 相等的文件、产品树状态。
- `import-cache-binding.json`：纹理缓存的绑定。
- 隔离：`isolation.json`、`game-sandbox.sb`、`export-deny-default-writes.sb`、`home-canary.json`、`default-baseline.json`、`watched-baseline.json`。
- A01 参考用例：`a01-cases-v1.json`、`a01-cases-v1-meta.json`。
- 门禁：`*-process-gate.json`、`after-*-process-gate.json`、`f03-NN-process-gate.json`。
- `load-wait.log`：计时运行前的负载读数（§4.4），不是驱动的输出。
- 每个标签的记录：`<label>-{argv,exit,process,process-gate,default-before,default-after,default-comparison,input-integrity,result}.json`（按标签不同，个别缺省见 §5）、`<label>-stdout.txt`、`<label>-stderr.txt`。
- `<label>/result.json`（runner 自身的输出，parse、export、pack-startup、F03 对照没有）和 `<label>/save/godot.log`。
- F 组：`export-result.json`、`package/{manifest.json, manifest-result.json, pck-members.json}`、`pack-startup-result.json`、`f02-result.json`、`f03-result.json`、`f03-home-canary.json`、`final-integrity.json`、`worktree-export-before.json`、`worktree-export-delta.json`。
- `f04-tables.md`：F04 全部测量表，由 `drivers/f04_tables.py` 生成。
- 驱动：`drivers/s9_run.py`、`drivers/launch_guard.py`、`drivers/f03_probe.gd`、`drivers/worktree_scan.py`、`drivers/f04_tables.py`、`drivers/batch-c245.sh`、`drivers/batch-c246.sh`、`drivers/ft07_perf_runner.gd`（包内测量用副本）；`drivers/under-test-v1/ft07_perf_runner.gd`（叠加副本）。
- 同级目录中的 `../run-20261018T084124Z-s9-home-canary/own-marker.txt`。
- `tests/formal/ft07_perf_runner.gd` 随本目录提交，与叠加副本相同。
