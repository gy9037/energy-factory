# FT-07 S7：格光标与拖动加固（E01 / E02，合成输入）

- **执行：** Claude（claude-opus-5-5），会话 term_69db86ce-5450-4175-9ae7-400dc9a33cdb，2026-10-18（UTC）。
- **依据：**
  - `docs/FT-07-kickoff-checklist.md` v0.2 @ b697872：§1 拖动加固一条；§9 E01、E02、E03；§10 R-11；§11 L-08、L-09；§12 S7 行（「格光标 / 拖动加固、缩放 / 焦点、E 组合成」）。
  - FT-03 已有的输入状态机 `src/formal/ui/map_input.gd`（IDLE / PRESS_DEVICE / MOVE_PREVIEW / KEY_MOVE / BUILD / PAN）和 S5 的草稿视图。
  - 统筹常驻授权：按 S 表从 S7 连续执行到 S10 / 收尾，每批小批提交并附证据。
- **性质：** 执行者自测证据，不是验收结论。不自验收、不合入、不关任务。
- **快照：** 507c06261266a223e8b94b266a432886e2b165d2（批 D），叠加本批 5 个文件，只有叠加 v1（§4）。
- **结论：**

  | 项 | 结果 |
  |---|---|
  | UI runner `ft07ui-v1` | **456/0 PASS**：准备 2、D01 50、D01 READ_ONLY 14、D01 BANKRUPT 15、D02 44、D03 28、D03 COINS_SHORT 21、D04 28、**E01 27、E02 35**、D05 窗口适配 191、阶段完整性 1 |
  | 受影响回归（同一快照） | ft07b 720/0、ft07s 266/0、ft07 205/0（A01 参考用例 v1）、**ft09b04 210/0（批 D 的 B04 状态层，本批新加入回归）**、ft04s 176/0、ft03m 397/0（只有声明过的一行 stderr）、ft05 2629/0、m1 754/0、m1fb 71/0，均 PASS。**ft03ui 199/1**：与 S5 / S6 相同的既有失败，驱动预先声明；`reg-ft03ui-base` 把 5 个叠加文件都换回 HEAD 版，失败列表相同（§4.3） |
  | reg-ft04m | **首跑 258/1 FAIL**：M-17 计时项 4365.5 µs/步，超过 4 ms。启动时 1 分钟负载 12.83（已低于 20 的门槛），5 分钟负载 20.84。结果原样保留。门槛加上「5 分钟负载也 < 20」后，以 `reg-ft04m-v2` 重跑，**258/0 PASS**，2330.3 µs/步（§4.4） |
  | 反例对照：44 个故意改错的 map_input.gd / field_view.gd / formal_main.gd / layout_dialog.gd | **44/44 被检出**（S5 的 12 个、S6 的 13 个在 S7 叠加上重跑，S7 新增 19 个，§3）。另有 1 个拟定的反例（拖动中方向键不吞）在合成输入下检不出，没有放进反例集，见出入第 9 条 |
  | 隔离与完整性 | 进程门禁记录共 120 份（prepare、cases 各 1 份，59 次引擎运行前后各 1 份），全部为零实例。59 次运行的默认根元数据前后相同，快照输入不变。HOME canary 的读、写都被拒绝 |
  | 产品代码 | `src/formal/ui/map_input.gd` +76 / −16（292 → 352 行）；`src/formal/ui/field_view.gd` +68 / −2（840 → 906）；`src/formal/formal_main.gd` +30 / −4（1220 → 1246）；`src/formal/ui/layout_dialog.gd` +16 / −2（1093 → 1107）。session / model / save 未改 |
  | **待统筹裁定** | §1 出入第 1–17 条。重点：第 2 条（在地图外松开改为取消）、第 5 条（键盘移动 / 建造的锚点夹在场地内）、第 6 条（光标外观为本批自定）、第 9 条（拖动中方向键被吞，合成输入下没有反例对照）、第 10 条（主界面按钮不能用 Tab 到达，FT-03 既有）、第 14 条（reg-ft04m 首跑失败与门槛加严） |

## 1. 本批范围

**E01 拖动加固（`map_input.gd`，L-09）。**

- **门槛不变。** `HOLD_MS = 350`、`DRAG_PX = 6.0`，两者都满足才进入移动预览，先后不限（FT-03 已实现，本批补边界测试）。6 px 按地图视图的本地坐标（逻辑 px）量，与地图缩放无关。
- **在地图外松开 = 取消（新）。** 预览中在表头、视图外或场地外松开，不再按指针下的原始格提交，而是取消：「在地图外松开，已取消移动，设备留在原位」。不发命令，不存档。主界面和草稿的预览提示都加了「在地图外松开取消」。
- **长按在地图外完成（新）。** 按住设备、移出地图后才满 350 ms 时，预览从设备自己的位置开始，而不是从地图外的原始格开始。
- **拖过表头（新）。** 预览中指针移到表头或地图外时，预览停在上一个锚点，回到地图内再继续跟随。
- **预览中按键与滚轮。** 方向键、Tab、滚轮、中键都不改变预览：不缩放、不平移、焦点不离开地图（滚轮在按下 / 预览中不缩放是 FT-03 已有规则，本批补测）。
- **取消路径。** Esc、右键、失焦、在地图外松开四种，设备都留在原位。
- **`_commit_move` 返回是否真的移动了**，供光标跟随使用。

**E02 键盘格光标（`map_input.gd` / `field_view.gd` / `formal_main.gd` / `layout_dialog.gd`，L-08）。**

- **光标。** `map_input` 新增 `cursor`（格坐标，初始为无）。地图有焦点时：
  - 第一下方向键只把光标放在视图中心的格上，之后每下移动一格，夹在场地内；
  - Enter 选中光标处的设备（多格设备的任一占格都选中整机），空地上清除选择；
  - M 移动所选设备（FT-03 已有），方向键移锚点、R 旋转、Enter 放下、Esc 取消；
  - 光标在被移动的设备上时随设备走（`cursor_rides`）；放下成功后光标留在设备新位置，取消或放下失败时回到原处（`cursor_back`）。
- **焦点跟随。** 每次键盘操作后 `field_view.follow()` 做最小平移，让光标格（放置时为预览的整个足迹）留在地图区内，再按原有规则夹持。光标到 A1 或对角时视图跟过去。
- **显示。** 只在地图有焦点、且最近一次地图操作是键盘时画光标：琥珀色 `#f2c14e` 3 px 框，下面一层半透明深色 5 px 描边，向内缩 3 px；所在的行、列表头像悬停一样点亮。鼠标按下即隐藏，光标移到按下的格。
- **状态条。** 键盘移动光标后写「光标 F9 · 草地」；指针悬停格变化或鼠标按下后，回到描述指针（新信号 `pointer_pressed`，为的是指针已停在同一格、悬停不变时也能交回）。
- **主界面「未选中」面板** 多一行「方向键移动格光标，Enter 选中光标处设备」；草稿的提示同样加上。
- **草稿视图** 有自己的光标（`layout_dialog` 的宿主回调 `h_cursor_ok` 要求弹框可见且草稿视图有焦点），每次打开弹框重置为无。
- **键盘移动 / 建造的锚点夹在场地格内（新）。** 原来方向键可以把锚点一直移到场地外。现在锚点留在场地格上；足迹仍可伸出右、下边，预览照常说明不合法的原因。
- **拖动中方向键被吞掉（新）。** 按下、预览、平移中，方向键返回已处理，不交给界面焦点导航，以免焦点离开地图而取消拖动。

**宿主回调（新）。** `h_follow()`、`h_cursor_ok()`、`h_cursor_clamp(c)`，主场景（`formal_main.gd`）和草稿（`layout_dialog.gd`）各实现一份。

**与检查单的出入，请统筹裁定（实现已按下列方式做）：**
1. **6 px 的度量。** 按地图视图的本地坐标量（L-09「6 逻辑 px」、FT-03 Q-09）。E01 在地图缩放 100 % 和 125 % 下都测了 5.9 px 仍是按下、6 px 进入预览，所以门槛不随地图缩放变。E01 只在 UI 缩放 100 % 下跑；UI 125 / 150 % 时 6 逻辑 px 对应 7.5 / 9 物理 px，没有测。
2. **在地图外松开改为取消。** 以前在表头或场地外松开，会按指针下的原始格提交（落在场地外时被拒并提示原因）。现在一律取消，设备留在原位，不发命令。理由：表头盖住地图边缘的格，松开在表头上时玩家看不到落点。请确认。
3. **长按在地图外完成时，预览从设备原位开始。** 也可以改为不进入预览（视为按下取消）。请确认。
4. **拖过表头时预览不动。** 与第 2 条配套：预览只跟随地图内的格。
5. **键盘移动 / 建造的锚点夹在场地格内。** L-09「平移 / 键盘全图可达」要求键盘能到全图。锚点不夹持时可以移出场地，预览跟着移出视图，玩家看不到。现在锚点停在场地格上，足迹仍可伸出右、下边（预览说明不合法）。请确认。
6. **光标外观是本批自定的。** 琥珀色 `#f2c14e` 框加深色描边、行列表头点亮。检查单只写「可见格光标」，没有规定样式；这个颜色没有对照美术规格登记，也没有做对比度测量。请美术 / PM 裁定，必要时换成规格色。
7. **第一下方向键只放置光标，不移动。** 放在视图中心的格上。Enter 在还没有光标时，也把光标放到视图中心并选中那里的设备（这一路径没有测，见第 12 条）。
8. **状态条的交接。** 键盘移动光标后描述光标；悬停格变化或鼠标按下后描述指针。只有鼠标移动、但悬停格不变时，状态条仍描述光标。
9. **拖动中方向键被吞，合成输入下没有反例对照。**
   - 拟定的反例 `e3-arrows-not-swallowed`（按下 / 拖动中方向键返回未处理）在工作树上预跑时没有被检出：runner 已加「草稿拖动中按方向键，焦点和预览都保持」，但在 headless 的 SubViewport 合成输入下，未处理的方向键也没有让焦点离开地图，预览照样保持。
   - 所以它没有放进本目录的反例集（S7 新增 19 个，不是 20 个）。这一行为只有正向检查，没有反例对照，留给 S10 的原生输入（E03）。
10. **Tab 只移动焦点（E02）。**
    - 主界面：顶栏和面板的按钮在 FT-03 / M1 时就设为 `FOCUS_NONE`，只有地图可获键盘焦点，所以 Tab / Shift-Tab 不离开地图，不发命令，不改选择。主界面按钮不能用键盘到达，本批没有改。
    - 布局弹框：打开时焦点在草稿视图；Tab / Shift-Tab 在弹框控件间循环，不出弹框，不发命令。
    - 确认框：打开时焦点在按钮上；Tab 和方向键不出确认框，地图光标不动；Esc 关确认框后焦点回到地图。
    - 若要求主界面按钮也能用键盘到达，需要另定焦点顺序。请裁定。
11. **E02「平移 / 滚轮不抢长按 / 弹框」。** 长按和预览中，滚轮不缩放、中键不平移，已测。弹框打开时对主地图滚轮 / 平移，本批没有单独测。S5 的 D01 测了弹框覆盖整个窗口、主地图在弹框下面、键盘焦点在草稿视图上，没有对主地图发滚轮事件。
12. **UI 层没有测试的分支。** 以下代码已写，runner 没有走到：
    - BUILD 模式下的方向键（锚点夹持、光标跟随锚点）；
    - 平移中（`PAN` 且由按下转入）方向键被吞；
    - 还没有光标时按 Enter（放到视图中心并选中）；
    - 放下失败时光标回到原处（只测了 Esc 取消时回原处）。
13. **合成输入（R-11）。** SubViewport `push_input` 合成事件；350 ms 用注入时钟（`now_ms`），不是 `create_timer`；会话时钟固定。不能证明真人抖动、系统快捷键和真实焦点切换，原生输入留给 S10（E03 / V7），与合成结果分列。
14. **reg-ft04m 首跑失败，门槛加严后重跑（§4.4）。**
    - 首跑按 S4–S6 的门槛（1 分钟负载 < 20）启动，当时 1 分钟 12.83、5 分钟 20.84，主机上另有 next-server、4 个 opencode 等进程占用 CPU。M-17 为 4365.5 µs/步（自举 236.7 µs/步，约为 S6 的 2.3 倍），超过 4 ms，判 FAIL。结果原样保留。
    - 门槛改为「1 分钟和 5 分钟负载都 < 20」，以新标签 `reg-ft04m-v2` 重跑，258/0 PASS，2330.3 µs/步（自举 101.1）。驱动、快照和参数都没有改。
    - 本批没有改 FT-04 代码，也没有改这项检查。S4 第 14 条请求的固定负载门槛仍未裁定；建议以后按「1 分钟和 5 分钟都 < 20」执行。请裁定。
15. **ft03ui 的既有失败（S5 第 12 条、S6 第 13 条）仍待指示。** 本批没有改 `tests/formal/ft03_ui_runner.gd`，失败项与 S5、S6 相同（§4.3）。
16. **解锁条件。** §12 中 S7 的条件是「L-08/09 已定，保留系统输入待证边界」。本批按 v0.2 §11 中 L-08、L-09 的选定口径实现，系统输入边界见第 13 条。S6 第 12 条（S2–S5 与 U-05 的采用记录）仍未闭合，S7 不依赖 U-05。
17. **批 D 的 B04 runner 加入回归。** 本批改了 `field_view.gd`，B04 状态层也画在这里，所以把 `tests/formal/ft09_b04_runner.gd` 加进回归（210/0）。纹理缓存的来源列表也加了批 D 的目录，实际 651 项都取自工作树的 `.godot/imported`（§4.1）。

**不在本批：**
- S8：A03 只 pending、新轮保留图纸 / 清 I 与文案。
- S9：一次受影响回归、F 组、Mac 固定包与 FT-07 报告。
- S10：本批的原生输入（E03 / V7）。
- 等裁定的事项：S6 第 5–7 条（收据列表、库存量、设备级告警），本批第 10 条（主界面按钮的键盘可达）。

## 2. runner `tests/formal/ft07_ui_runner.gd`（+354 / −3，1090 → 1441 行，456 项）

**参数和做法与 S5 / S6 相同**（`++ --scratch=<绝对路径> --out=<绝对路径>`；真实 formal_main 场景挂在 SubViewport 里；会话时钟固定；合成输入；只写 scratch 和 `--out`）。E01、E02 各用 `tests/formal/ft03_make_save.gd` 的 `layout` 预设写一份存档：G1 #1 占 C3–C5（格 (2,2)–(2,4)）。按住时长用 runner 注入的时钟 `now_ms`，不等真实时间。删掉的 3 行是文件头说明和阶段完整性列表（加 E01、E02）。

| 组 | 项数 | 内容 |
|---|---|---|
| E01 | 27 | **准备 2。** 存档就绪；G1 #1 在 C3。**两个门槛 8。** 按下设备进入 PRESS_DEVICE；移动 40 px、按住 349 ms 仍是按下；350 ms 前松开只选中；先移 6 px 再按到 349 ms 仍是按下、按到 350 ms 进入预览（移动在先）；按住 400 ms 不动仍是按下，再移 5.9 px 仍是按下，移 6 px 进入预览（时长在先）。**取消与预览 6。** Esc 取消、不动；右键取消、不动；预览保持按下格的偏移；R 绕固定锚格旋转，四下回到 r0；预览中方向键 / Tab / 滚轮 / 中键：预览不变、不缩放、不平移、焦点仍在地图。**放下 2。** 合法位置松开移到 F7（「已移动 #1 G1 到 F7 r0」）；与 #2 重叠时不动并写原因。**失焦与地图外 5。** 失焦取消，之后松开不起作用；拖过列表头时预览停在上一个锚点；在地图外松开取消（原文）；长按在地图外完成时预览在设备原位。**地图缩放 125 % 4。** 空闲时滚轮放大到 125 %；400 ms 后 5.9 px 仍是按下，6 px 进入预览；被取消的拖动都没有移动任何设备 |
| E02 | 35 | **准备 1。** **光标 6。** 地图没有焦点时方向键不出光标；有焦点时第一下放在视图中心（G7）并画出；状态条「光标 G7 · 草地」；下一下移一格；到 A1 和对角都停住，视图跟过去（记录了平移后的原点）。**Enter 选中 7。** 光标在 C3、C4、C5 上按 Enter 都选中 #1，每次 Esc 清除选择；空地上 Enter 清除选择。**键盘移动 7。** M 进入 KEY_MOVE；方向键移锚点，光标随行；Enter 放下（「已移动 #1 G1 到 C4 r0」）；再移到 E4 r1，光标随行到 E5；Esc 不动，光标回原处；把锚点一直往右移，停在场地最后一列，足迹留在视图内；Esc 后没有移动任何设备。**鼠标交接 3。** 光标在 F9 画出，状态条描述它；鼠标在同一格按下（悬停不变），光标隐藏，状态条回到指针；下一下方向键从按下的格继续。**Tab 与弹框 11。** 主界面 Tab / Shift-Tab 16 次，焦点不离开地图，不发命令，不选中；布局弹框打开时焦点在草稿视图，Tab / Shift-Tab 不出弹框；草稿视图第一下方向键把自己的光标放在中心，Enter 选中光标下的草稿设备；草稿中拖动时按方向键，焦点和预览都保持，Esc 取消，草稿不变；关闭后重开，按方向键之前没有草稿光标；确认框打开时焦点在按钮上，Tab 和方向键不出确认框，地图光标不动，Esc 关确认框后焦点回到地图 |

其余各组（D01–D05）的项数和内容与 S6 相同。

**prepare 之前对代码和 runner 的修改。** 正式运行前，在工作树上试跑 runner，并在 `/tmp` 的副本上预跑了全部拟定反例（不在本目录，不是证据）：
- **鼠标按在悬停的同一格时，状态条不交回指针。** 悬停没有变化，`hover_changed` 不触发。加了 `pointer_pressed` 信号，runner 加「鼠标在同一格按下」的检查（反例 k11 检它）。
- **`e7` 的锚点在文件中出现两次。** 换成 `focus_lost` 里完整的 match 块，只出现一次。
- **`k12`（打开弹框不重置草稿光标）没有被检出。** runner 加「关闭后重开，按方向键之前没有草稿光标」。
- **`e3`（拖动中方向键不吞）没有被检出。** runner 加了草稿拖动中按方向键的检查，仍检不出，于是从反例集中去掉（出入第 9 条）。

修改后 runner 为 456 项。本目录的所有运行都用修改后的版本。

## 3. 反例对照（`mutant <name>`）

**做法与 S5 / S6 相同。**
- 每个反例只对当前叠加的一个文件做一处文本替换。
- 替换锚点在文件中只出现一次。`anchors` 模式在任何引擎运行前核对了全部 44 个锚点；每个反例运行时，在创建任何目录之前再核对一次。
- 改后的文件保存在 `drivers/mutants/<文件名>-<反例名>.gd`，替换的原文和新文记录在 `mutant-*-mutation.json`。
- 默认运行 UI runner（ft07ui）。
- 通过条件：runner 退出 1，failures > 0，没有解析错误或脚本错误。
- 运行后恢复叠加副本，再核对完整性，结果都是 unchanged。44 个反例的 stderr 都为空。
- **S5 的 12 个、S6 的 13 个** 锚点在 S7 叠加上仍各出现一次，原样重跑。失败列表与 S6 证据中的逐项相同（25 个都相同），表中只列项数，改动和代表性失败项见 S6 README §3：l1 17、l2 2、l3 5、l4 13、l5 2、l6 1、l7 2、l8 1、l9 19、l10 5、f1 13、f2 38、a1 3、a2 5、a3 2、a4 5、a5 4、a6 4、a7 2、a8 9、a9 3、a10 3、a11 1、a12 2、a13 1（各 / 456）。
- **S7 新增 19 个**，见下表。拟定的 `e3-arrows-not-swallowed` 没有放进来（出入第 9 条），所以编号跳过 e3。

所有反例都只在叠加 v1 上跑过一次，没有重跑。

| 反例 | 文件 | 改动 | 失败项 / 检查项 | 失败项 |
|---|---|---|---|---|
| e1-offmap-release-commits | mi | 在地图外松开不取消，照常提交 | 1 / 456 | 在地图外松开应取消 |
| e2-hold-offmap-raw | mi | 长按在地图外完成时，锚点取指针下的原始格 | 1 / 456 | 长按在地图外完成时，预览应在设备原位 |
| e4-wheel-zooms-mid-drag | mi | 按下 / 预览中滚轮照常缩放 | 2 / 456 | 预览中方向键 / Tab / 滚轮 / 中键不应改变任何东西；之后空闲时的滚轮应放大到 125 %（连带：拖动中已放大一档，实际到 150 %） |
| e5-hold-349ms | mi | `HOLD_MS` 349 | 2 / 456 | 40 px + 349 ms 应仍是按下；6 px 后 349 ms 应仍是按下 |
| e6-drag-5px | mi | `DRAG_PX` 5.0 | 2 / 456 | 400 ms 后 5.9 px 应仍是按下（100 % 和 125 % 各一项） |
| e7-focus-loss-keeps-drag | mi | 失焦时不取消指针拖动（只取消键盘移动） | 8 / 456 | 失焦应取消预览；之后松开不应起作用；后续地图外各项连带 |
| e8-offmap-motion-raw | mi | 拖过表头时预览跟随指针下的原始格 | 1 / 456 | 拖过列表头时预览应停在上一个锚点 |
| k1-cursor-unclamped | mi | 光标移动不夹在场地内 | 2 / 456 | 光标应停在 A1、停在对角，视图跟过去 |
| k2-first-arrow-moves | mi | 第一下方向键从「无」移动，而不是放在视图中心 | 4 / 456 | 第一下应在视图中心；状态条；下一下移一格；草稿视图同样 |
| k3-anchor-unclamped | mi | 键盘移动 / 建造的锚点不夹在场地内 | 1 / 456 | 键盘移动的锚点应留在场地内，足迹留在视图内 |
| k4-enter-no-select | mi | 空闲时 Enter 不选中光标处的设备 | 10 / 456 | C3 / C4 / C5 上 Enter 应选中 #1；之后的键盘移动各项连带；草稿视图 Enter 同样 |
| k5-no-follow | fv | `follow()` 不让光标格保持可见 | 4 / 456 | 光标到 A1、到对角时视图应跟过去；鼠标交接与主界面 Tab 两项连带（视图原点一直停在 (−151, −119)，后续步骤的前提不成立） |
| k6-press-keeps-cursor | mi | 鼠标按下不隐藏光标 | 1 / 456 | 鼠标按下应隐藏光标，状态条回到指针 |
| k7-cursor-without-focus | fm | 主界面不要求地图有焦点就移动光标 | 4 / 456 | 地图没有焦点时方向键不应出光标；之后三项连带 |
| k8-esc-keeps-ridden-cursor | mi | 键盘移动 Esc 后光标留在随行到的位置 | 1 / 456 | Esc 后不动，光标应回原处 |
| k9-cursor-not-riding | mi | 光标不随被键盘移动的设备走 | 4 / 456 | 方向键移锚点时光标应随行；Enter 放下；E4 r1 时光标到 E5；Esc 回原处 |
| k10-status-not-kbd | fm | 键盘操作后状态条仍描述指针 | 2 / 456 | 状态条应写光标所在格（G7、F9 两处） |
| k11-press-keeps-status | fm | 去掉 `pointer_pressed` 的连接 | 1 / 456 | 鼠标在同一格按下后，状态条应回到指针 |
| k12-draft-cursor-kept | ld | 打开弹框时不重置草稿光标 | 1 / 456 | 重开弹框后，按方向键之前应没有草稿光标 |

（mi = map_input.gd，fv = field_view.gd，fm = formal_main.gd，ld = layout_dialog.gd。）

## 4. 运行清单

### 4.1 输入

- 快照 `source/` 取自 HEAD 507c062 的已跟踪文件，范围与 S6 相同（`project.godot`、`formal_main.tscn`、`src/formal`、`content`、`assets/formal`、`tests/formal`），共 1386 个文件，清单见 `fixed-input.json`。比 S6 的 492 个多，是因为批 D 在 `assets/formal` 下加了 B04 的资源。
- 只叠加下面 5 个文件，5 个都在 HEAD 中已跟踪，本批没有新文件。其余 77 个 `src/formal` / `tests/formal` / `content` 已跟踪文件逐字节等于 HEAD（准备时断言）。
- 叠加副本在 `drivers/under-test-v1/`。只有 v1 这一版，没有 reoverlay。

| 文件 | HEAD sha256 | 叠加 v1 sha256 |
|---|---|---|
| `src/formal/ui/map_input.gd` | `36be251427dd497c…` | `e6785057b43a8c66…` |
| `src/formal/ui/field_view.gd` | `6a831de3d51055af…` | `4c18c57bc98a11f9…` |
| `src/formal/ui/layout_dialog.gd` | `375ade05e2b30eec…` | `982911a810846e6e…` |
| `src/formal/formal_main.gd` | `7f3590e9747e8758…` | `7cc92b37f5cd283b…` |
| `tests/formal/ft07_ui_runner.gd` | `7c8d6e55654baacd…` | `d3a20caa85ffe5e6…` |

完整 sha 见 `fixed-input.json` 和各 `*-argv.json` 的 `overlay_sha256`。layout_dialog.gd 和 ft07_ui_runner.gd 的 HEAD 列等于 S6 证据中的叠加 v1（S6 已提交）；formal_main.gd 在 S6 之后由批 D 改过。

- **纹理缓存。** prepare 按 `*.svg.import` 和 `*.png.import` 绑定了 651 项（SVG 649、PNG 2），都按 `.md5` 的 `source_md5` 与快照中的源文件核对，都取自工作树的 `.godot/imported`。见 `import-cache-binding.json`。
- **A01 参考用例。** `a01-cases-v1.json` sha `e50308151c488107…`（refund 3550、funding 3678、sum 212），与 S3–S6 相同。

### 4.2 结果

所有 59 个标签都用同一份驱动 `7fbeecd6…`（§4.5）。

| 标签 | runner | 结果 | 检查 / 失败 | 用时 s |
|---|---|---|---|---|
| parse-ft07ui | ft07_ui_runner `--check-only` | PASS | — | 1.0 |
| ft07ui-v1 | ft07_ui_runner | PASS | 456 / 0 | 9.2 |
| 44 个反例 | ft07_ui_runner | 全部 DETECTED | 见 §3 | 每个约 8–14 |
| reg-ft03ui-base | ft03_ui_runner，5 个叠加文件为 HEAD 版（`base` 模式） | PASS（只有声明过的既有失败） | 199 / 1 | 3.9 |
| reg-ft03ui | ft03_ui_runner | PASS（只有声明过的既有失败） | 199 / 1 | 3.7 |
| reg-ft07s | ft07_session_runner | PASS | 266 / 0 | 2.0 |
| reg-ft07b | ft07_store_runner | PASS | 720 / 0 | 5.9 |
| reg-ft07 | ft07_model_runner（`--cases=a01-cases-v1.json`） | PASS | 205 / 0 | 3.0 |
| reg-ft09b04 | ft09_b04_runner | PASS | 210 / 0 | 4.0 |
| reg-ft04s | ft04_session_runner | PASS | 176 / 0 | 17.9 |
| reg-ft03m | ft03_model_runner | PASS | 397 / 0 | 14.8 |
| reg-m1fb | m1_feedback_runner | PASS | 71 / 0 | 2.3 |
| reg-m1 | m1_runner | PASS | 754 / 0 | 4.5 |
| reg-ft05 | ft05_runner | PASS | 2629 / 0 | 86.5 |
| reg-ft04m | ft04_model_runner | **FAIL**（M-17 计时项） | 258 / 1 | 26.4 |
| reg-ft04m-v2 | ft04_model_runner | PASS | 258 / 0 | 26.2 |

- reg-ft03m 的 stderr 有一行预先声明的允许错误：`ERROR: Parse JSON failed. Error at line 0: Expected 'true', 'false', or 'null', got 'not'`，来自 t09 故意喂入的非 JSON 存档，与 S3–S6 的声明相同。驱动只对 ft03m 放行这一行。
- 其余标签的 stderr 都为空。
- 回归范围在 S6 的基础上加了 ft09b04（出入第 17 条）。本批改了 map_input.gd、field_view.gd（FT-03 / FT-04 / M1 / FT-05 界面和草稿视图都用）和 formal_main.gd。S9 仍按检查单在最终版本上做一次。

### 4.3 ft03ui 的既有失败与 `base` 模式

- **失败项。** 「FT-04 R2 UI catch-up done: ready, t=203, report notice」，与 S5 §4.3、S6 §4.3 相同：`tests/formal/ft03_ui_runner.gd` 期望的 notice 文字早于 6a6f80c（M1），其余 198 项都通过。
- **预先声明。** 驱动的 `KNOWN_FAIL` 与 S6 相同，只对 ft03ui 有效，失败列表必须恰好等于声明的那一项。
- **`base` 模式。** 本批 5 个叠加文件在 HEAD 中都已跟踪，所以运行期间 5 个都换回 507c062 的字节，运行后恢复叠加副本，再核对完整性。`reg-ft03ui-base-base.json` 记录了每个文件换回的 sha 和恢复用的叠加副本。
  - `reg-ft03ui-base`（HEAD 版）：199 / 1，失败的是同一项。
  - `reg-ft03ui`（S7 版）：199 / 1，失败的是同一项。
- **没有修改。** `ft03_ui_runner.gd` 不在本批范围，见出入第 15 条。

### 4.4 reg-ft04m：首跑失败与 `-v2` 重跑

- **为什么要等。** M-17 检查稠密世界（6 个场、174 台设备）每步平均不超过 4 ms，是计时项，受主机负载影响（S4 第 14 条）。
- **首跑 `reg-ft04m`。**
  - reg-ft05 在 06:28:24 UTC 结束。批处理脚本按 S4–S6 的门槛（1 分钟负载 < 20）在 06:29:33 读到 12.83，立即启动。等待日志 `ft04m-load-wait.log`，末两行是脚本对结果的摘要。
  - 门禁记录的负载（1 / 5 / 15 分钟）：运行前 12.83 / 20.84 / 21.59，运行后 16.25 / 20.87 / 21.57。占 CPU 最多的是 next-server（95.4 %）和 4 个 opencode 进程（各 47–57 %），见 `reg-ft04m-process-gate.json` 的 `top_cpu`。
  - 结果 258 / 1 FAIL。失败项是 M-17「dense world mean step ≤ 4 ms (FT-02 §12.2 candidate; economy part only)」，实测 4365.5 µs/步，自举 236.7 µs/步（S6 为 1816.4 / 102.0），见 `reg-ft04m/result.json` 的 `timing`。其余 257 项通过，stderr 为空。
  - 结果原样保留，没有删除或覆盖。
- **重跑 `reg-ft04m-v2`。**
  - 判断：1 分钟负载刚降下来，5 分钟负载仍在 20 以上，主机仍然繁忙。所以门槛加上「5 分钟负载也 < 20」，在启动前定好，写在等待日志首行。
  - 批处理脚本从 06:30:31 UTC 起每 30 s 读一次，共读 7 次，06:33:31 时为 14.79 / 19.69，启动。等待日志 `ft04m-v2-load-wait.log`。
  - 门禁记录的负载：运行前 14.79 / 19.69 / 21.07，运行后 15.10 / 19.38 / 20.92。
  - 结果 258 / 0 PASS，用时 26.2 s，stderr 为空。M-17 为 2330.3 µs/步，自举 101.1 µs/步。
- **没有改动。** 两次的驱动、快照和参数相同，只换了标签。本批没有改 FT-04 代码，也没有改 M-17。门槛的裁定见出入第 14 条。

### 4.5 驱动版本

- `drivers/ft07_run.py` 只有一版：`7fbeecd64d81193dd4b3751d3acc7560a1d49416567889262e1f111b6340b337`。
  - 写于 prepare 之前（06:15:44 UTC），之后没有修改。
  - 59 个 `*-argv.json` 的 `wrapper_sha256` 都是这个值。
- 它由 S6 的驱动 `c02acaaa…` 改来，差别如下：
  - 文件头说明换成 S7；快照提交为 507c062。
  - `OVERLAYS` 换成本批的 5 个文件（`map_input.gd`、`field_view.gd`、`layout_dialog.gd`、`formal_main.gd`、runner）；`NEW` 为空。
  - `RUNNERS` 加 `ft09b04`（`tests/formal/ft09_b04_runner.gd`），它和 ft07ui / ft03ui / ft07b 一样拿 `--scratch=` 和 `--out=`。
  - 纹理缓存的来源加批 D 的 `ft09/run-20261018T042954Z-artD/source-after/.godot/imported`（本次没有用到）。
  - `MUTANTS` 为 S5 的 12 个、S6 的 13 个加 S7 的 19 个。
  - canary 文字改为 S7。
  - 签发、运行、门禁、比较和判定的其余逻辑没有变化。
- `drivers/launch_guard.py` 的 sha 为 `9c969b4d…`，与 S3–S6 相同，取自 3dc7983，未改。
- **一个废弃的目录。** 第一次生成驱动时（`run-20261018T061530Z-s7`），生成脚本漏了文件头说明末尾的换行，驱动有语法错误，prepare 没有运行。这个目录里只有 `drivers/ft07_run.py`，没有启动过引擎，已删除，没有提交。本目录是重新生成的。

## 5. 隔离与完整性

- **沙箱。** 每次引擎运行都经 `sandbox-exec -f home-and-default-protection.sb`，规则说明见 `isolation.json`：
  - 子进程不能读写 HOME，只有两个例外：本运行目录，以及只读的固定引擎 app。
  - 快照内只有 `.godot` 可写。
  - 两个默认存档根（`EnergyFactoryFormalF1`、`EnergyFactoryP4`）不可写。
- **HOME canary。** 自有标记文件 `../run-20261018T061544Z-s7-home-canary/own-marker.txt`（内容为 `FT07 S7 self-owned HOME boundary canary`）。在沙箱内读、写都被拒绝，结果为 `['r','w']`，见 `home-canary.json`。
- **进程门禁。** prepare、cases 各 1 份，59 次引擎运行前后各 1 份，共 120 份 `*-process-gate.json`，全部为 `clear: true`，没有其他 Godot 实例或游戏实例。门禁也记录了负载和占用 CPU 最多的进程。门禁本身不按负载拦截，reg-ft04m / reg-ft04m-v2 的负载门槛由批处理脚本在启动前判断（§4.4）。
- **默认根。** 59 次运行前后，默认根的元数据（mode / size / mtime / inode / nlink）全部相同（`metadata_identical: true`）。只比元数据，不读内容（`contents_read: false`）。见 `*-default-comparison.json`。
- **输入完整性。** 59 次运行后，快照输入都与 `fixed-input.json` 一致（`changed_files` 全部为空），见 `*-input-integrity.json`。44 个反例和 `reg-ft03ui-base` 的叠加副本都已还原并重新核对（45 份记录有 `restored_from`）。
- **未提交的内容：**
  - `source/` 快照（19 MB）；
  - 各标签下的 `scratch/` 存档（2527 个文件）；
  - `reg-m1fb/screens/`、`reg-ft05/screens/`（本批为空目录）。

## 6. 复现

在工作树根目录执行。路径含空格，必须加引号。

```bash
E="docs/verification/evidence/ft07/run-20261018T061544Z-s7"
python3 "$E/drivers/ft07_run.py" prepare            # 快照 + 叠加 v1 + 纹理缓存 + 沙箱 + canary，不启动引擎
python3 "$E/drivers/ft07_run.py" anchors            # 44 个锚点各出现一次；不启动引擎，不写文件
python3 "$E/drivers/ft07_run.py" parse ft07ui
python3 "$E/drivers/ft07_run.py" run ft07ui-v1 ft07ui
python3 "$E/drivers/ft07_run.py" mutant e1-offmap-release-commits   # 同理：§3 表中其余 43 个
python3 "$E/drivers/ft07_run.py" cases              # A01 参考用例（默认种子 20261017），只供 reg-ft07 使用
python3 "$E/drivers/ft07_run.py" base reg-ft03ui-base ft03ui    # 5 个叠加文件换回 HEAD 版
python3 "$E/drivers/ft07_run.py" run reg-ft03ui ft03ui
python3 "$E/drivers/ft07_run.py" run reg-ft07s ft07s            # 同理：ft07b
python3 "$E/drivers/ft07_run.py" run reg-ft07 ft07 "--cases=$(pwd)/$E/a01-cases-v1.json"
python3 "$E/drivers/ft07_run.py" run reg-ft09b04 ft09b04
python3 "$E/drivers/ft07_run.py" run reg-ft04s ft04s            # 同理：ft03m、m1fb、m1、ft05
python3 "$E/drivers/ft07_run.py" run reg-ft04m-v2 ft04m         # 等 1 分钟和 5 分钟负载都 < 20 后
```

- **本目录的实际次序：**
  1. prepare（06:16:11 UTC）→ anchors → parse-ft07ui → ft07ui-v1；
  2. 44 个反例（l1…l10、f1、f2、a1…a13、e1、e2、e4…e8、k1…k12）；
  3. cases（06:25:44）→ reg-ft03ui-base → reg-ft03ui → reg-ft07s → reg-ft07b → reg-ft07 → reg-ft09b04；
  4. reg-ft04s → reg-ft03m → reg-m1fb → reg-m1 → reg-ft05；
  5. 等 1 分钟负载 < 20 → reg-ft04m（FAIL，保留）；
  6. 等 1 分钟和 5 分钟负载都 < 20 → reg-ft04m-v2。

  第一次引擎运行（parse）在 06:16:12 UTC 开始，最后一次（reg-ft04m-v2）在 06:33:58 UTC 结束。
- **驱动不覆盖已有结果。** 同名标签已存在时直接中止，所以复现要在新目录中进行，或换标签名。驱动按自己所在的位置确定运行目录。
- **快照的来源。** prepare 用 `git archive HEAD`。本目录的快照取自 507c062。在本批提交之后的 HEAD 上重做时，快照里已经包含这 5 个文件的新版本，输入与本目录不同。要逐字节复现，需先检出 507c062，再按 `fixed-input.json` 中的叠加 sha 放入 `drivers/under-test-v1/` 的 5 个副本。
- **引擎。** `../energy-factory/.tools/godot-macos/` 下的固定版本 4.7.2-stable，sha256 `c7cccbf8…`。

## 7. 文件

- `README.md`：本文件。
- `SHA256SUMS`：除 `source/` 和它自身之外，所有提交文件的 sha256，格式为 `sha  ./路径`。
- `fixed-input.json`：快照清单、叠加记录、与 HEAD 相等的文件。
- `import-cache-binding.json`：纹理缓存的绑定。
- 隔离：`isolation.json`、`home-and-default-protection.sb`、`home-canary.json`、`default-baseline.json`。
- A01 参考用例：`a01-cases-v1.json`、`a01-cases-v1-meta.json`。
- 门禁：`prepare-process-gate.json`、`cases-v1-process-gate.json`、`after-*-process-gate.json`。
- 负载等待日志（§4.4），由批处理脚本写出，不是驱动的输出：
  - `ft04m-load-wait.log`：reg-ft04m 启动前；
  - `ft04m-v2-load-wait.log`：reg-ft04m-v2 启动前，首行写明门槛。
- 每个标签的记录：
  - `<label>-{argv,exit,process,process-gate,default-before,default-after,default-comparison,input-integrity,result}.json`；
  - `<label>-stdout.txt`、`<label>-stderr.txt`；
  - 反例另有 `<label>-mutation.json`；`reg-ft03ui-base` 另有 `reg-ft03ui-base-base.json`。
- `<label>/result.json`（runner 自身的输出，parse 标签没有，共 58 份）和 `<label>/save/godot.log`（59 个标签都有）。
- 驱动：
  - `drivers/ft07_run.py`、`drivers/launch_guard.py`；
  - `drivers/under-test-v1/`：5 个叠加副本；
  - `drivers/mutants/`：44 个反例文件。
- 同级目录中的 `../run-20261018T061544Z-s7-home-canary/own-marker.txt`。
