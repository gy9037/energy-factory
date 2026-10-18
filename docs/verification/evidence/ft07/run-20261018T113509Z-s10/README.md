# FT-07 S10 准备：E03 / V7 原生输入（用例表、种子、驱动、人工小抄）

- **执行：** Claude（claude-opus-5-5），会话 term_69db86ce-5450-4175-9ae7-400dc9a33cdb，2026-10-18（UTC）。
- **依据：**
  - `docs/FT-07-kickoff-checklist.md` v0.2 @ b697872：§9 E01、E02、E03 / V7（「固定新包真实系统鼠标/键盘或人工复核；原生输入与合成事件分列；真实按住时长采单调OS时间」），§10 R-10、R-11，§11 L-11。
  - S7 README 第 9、13 条和 S9 README / `docs/verification/FT-07.md` 把原生输入、实窗和截图留给 S10。
  - 统筹常驻授权：按 S 表连续执行到 S10 和收尾。
- **性质：** 这一批只做**不碰控制台的准备**。没有向任何窗口投递输入，没有开实窗，没有截图。这是执行者的自测准备，不是验收结论。
- **包：** 用 S9 的固定包，不重新导出。源 97161ed，ZIP `0e7ed7b8…`，PCK `254a2d33…`，按 `../run-20261018T084124Z-s9/package/manifest.json` 核对。
- **结论：**

  | 项 | 结果 |
  |---|---|
  | prepare | PASS。产品树等于 97161ed（只有未跟踪的 `.uid`），ZIP / PCK / 7 个 app 成员等于 S9 清单。守卫 sha `9c969b4d…`。HOME canary 读、写都被拒绝。记录了默认根和受监视 OS 路径的基准（`fixed-input.json`、`isolation.json`、`home-canary.json`） |
  | 几何 `geo2` | **PASS 80/0**（UI 100 % 和 125 %）。第一次 `geo` 未通过（10 项），保留不覆盖，原因见 §3 |
  | 种子 `seedcheck` / `seedcheck2` | 都是 PASS 2/0。两份存档只差 `wall_consumed_ms`（真实时钟）。`seedcheck2` 用的是当前的 `s10_seed.gd` |
  | 步骤计划 | e01 15 步、e02 33 步、e01s 5 步。三份都只跑了 `list`（不发输入） |
  | 原生会话 | **未运行**，需要控制台（§5） |
  | 人工复核小抄 | `HUMAN-REVIEW.md`（中文，含记录表） |
  | 产品代码 | **未改** |
  | **待统筹** | §6 的 1–3 条 |

## 1. 本批范围

**做了：**
- 原生 / 合成分列的用例表（§2）。
- 驱动：
  - `s10_run.py`：包装器，负责隔离、守卫、进程门禁和默认根对比。
  - `s10_seed.gd`：在包内无头运行，生成种子和几何。
  - `s10_step.py`：步骤计划和执行。
  - `s10_native`：CGEvent 输入、窗口截图和 OCR，带 HID 空闲保护。
- 无头生成的几何和种子。
- 人工小抄。

**没做：**
- 原生会话（`native e01 / e02 / e01s`）。
- `final`。
- 产品验收和独立测试。

## 2. 用例表（原生、合成分列）

- **合成**这一列是 S7 的 `ft07ui-v1` 结果：456/0，其中 E01 27、E02 35，见 `../run-20261018T061544Z-s7/README.md`。它用 SubViewport `push_input` 和注入时钟，**不冒称原生**。
- **原生**这一列是本目录的步骤计划，现在都还没有跑。
- 坐标是窗口内容 px，取自 `geo2/result.json`。

### E01 拖动

| 清单项 | 原生步骤（e01，UI 100） | 原生判据（OCR 文本 + 单调时间） | 合成（S7） | 原生结果 |
|---|---|---|---|---|
| 350 ms 前松开只选中 | `quick-40px`（e01s 同名） | 按住 C4，移动 40 px 后松开。`lup − ldown < 340 ms`（CLOCK_UPTIME_RAW）。之后显示「#1 G1 风力发电机」「格锚 C3」，不显示「松开放下 / 已移动 / 未移动」 | 「两个门槛」8 项：移动 40 px、按住 349 ms 仍是按下 | 未跑 |
| 移动在先 | `move-first` | `ldrag#2`（6 px）距按下 < 350 ms。260 ms 的截图里没有预览；这张截图必须在按下后 350 ms 内拍完，否则记为不确定，不计入。≥ 350 ms 的截图里有「松开放下」「移动 #1 G1」。按 Esc 后显示「已取消移动，设备留在原位」 | 先移 6 px，349 ms 仍是按下，350 ms 进入预览 | 未跑 |
| 时长在先 | `hold-first`（e01s 同名）、`threshold-125`（地图 125 %） | `ldrag#1`（5 px）距按下 ≥ 350 ms。移 5 px 没有预览，移 6 px 有预览。右键（或 Esc）取消 | 按住 400 ms 后，移 5.9 px 仍是按下，移 6 px 进入预览 | 未跑 |
| 按下格偏移、R 绕锚格旋转、预览中忽略其它输入 | `drag-F7`（e01s 是短版） | 从 C4（G1 中间格）拖到 F8，预览显示「到 F7 r0」「可以放下」。按 1 次 R 到 r1，再按 3 次回到 r0。预览中按方向键、Tab、滚轮、中键拖动，预览不变，也不出现「125%」。松开后显示「已移动 #1 G1 到 F7」。指针移到 C3 后，悬停行显示「C3 · 草地」（只比对坐标和地形两段） | 「取消与预览」6 项 | 未跑 |
| 非法位置回原位 | `illegal-D4` | 预览显示「不能放下」，松开后显示「未移动，设备留在原位」 | 有 | 未跑 |
| 失焦取消 | `focus-loss`、`after-focus-loss-click` | 拖动中真实切换应用（激活 Finder），左键还按着时就显示「已取消移动…」。之后单击能选中，没有卡在拖动状态 | 用的是合成焦点通知 | 未跑 |
| 在地图外松开 | `offmap-release` | 在列头上松开，显示「在地图外松开，已取消移动，设备留在原位」 | 有（S7 新行为，第 2 条待裁定） | 未跑 |
| 长按在地图外完成 | `hold-offmap` | 预览从设备原位开始（「到 F7 r0」） | 有（S7 第 3 条待裁定） | 未跑 |
| 缩放以指针为中心 | `zoom-125`、`zoom-125-q`、`zoom-back` | 滚轮一格后，指针下仍是 F8，原 C3 那个点变成 D4。滚回后恢复 C3 | 有 | 未跑 |

### E02 键盘与焦点

| 清单项 | 原生步骤（e02，UI 100） | 原生判据 | 合成（S7） | 原生结果 |
|---|---|---|---|---|
| 格光标 | `start`、`first-arrow`、`next-arrow` | 开始时没有「光标 X·」。按第 1 下 → 显示「光标 G7 · 草地」，下一下到 H7 | 光标 6 项 | 未跑 |
| 指针按下隐藏光标 | `cursor-F9`、`press-hides-cursor`、`arrow-from-pressed` | 单击 F9 后，光标行消失。再按 ↓ 出现在 F10 | 有 | 未跑 |
| 边界、视图跟随 | `to-A1`、`to-far` | 光标停在 A1 和 P12 | 有 | 未跑 |
| 多格设备任一占格都选整机 | `enter-C3/C4/C5`、`esc-1/2`、`enter-empty-F9` | 在 C3、C4、C5 上按 Enter，都选中「#1 G1 风力发电机」，格锚都是 C3。在空地上按 Enter，变为「未选中」 | Enter 选中 7 项 | 未跑 |
| M、方向键、R、Enter、Esc | `key-move-*`、`esc-3` | 按 M 后出现「移动 #1 G1」「方向键移动 … Enter 放下」。↓ 到「到 C4 r0」，按 Enter 后「已移动 #1 G1 到 C4」。M →→ R 到「到 E4 r1」，按 Esc 取消。按 20 次 → 时停在「到 P4 r0」 | 键盘移动 7 项 | 未跑 |
| Tab 只移焦点 | `tab-main`、`arrow-after-tab` | Tab ×12、Shift+Tab ×4 后，光标仍在 C5，仍是未选中。再按 → 到 D5 | 有（第 10 条：主界面按钮不能用 Tab 到达，FT-03 既有） | 未跑 |
| 弹框 | `open-layout`、`tab-layout`、`draft-arrow`、`close-layout`、`open-confirm`、`tab-confirm`、`esc-confirm`、`map-focus-back` | 布局弹框里按 Tab 和方向键，弹框都还在；点关闭后弹框消失。「结束本轮」确认框里按 Tab 和方向键，确认框都还在；按 Esc 关闭，没有结束本轮。最后按 → 时光标到 E5 | D01 和 E02 | 未跑 |
| 平移 / 滚轮不抢长按 | 包含在 `drag-F7` 里（预览中按滚轮、中键） | 不缩放、不平移 | 有 | 未跑 |
| 弹框打开时对主地图用滚轮 | **只在人工小抄里**（K09b） | 主地图比例不变 | 没有（S7 第 11 条） | — |

### E01 在 UI 125 %（`e01s`）

- 只跑短计划：`quick-40px`、`hold-first`、`drag-F7`（R ×4）、`close`。
- C4 在初始视图里只露出 45 px，按下点取露出部分的中心（323.5, 254）。
- `geo2` 证明 UI 125 % 下地图格仍是 96×72（`formal_main.gd:5`：UI 缩放只放大 HUD 和表头）。所以 6 px 门槛按窗口 px 量，与 UI 100 % 相同。S7 第 1 条写的「UI 125 % 时 6 逻辑 px = 7.5 物理 px」对地图不成立，以这里为准。

### 会话结束

- 每个会话的最后一步是 `close`：单击窗口左上角的关闭按钮，进程必须退出。
- `native CASE` 只有在以下条件都满足时才给 PASS：
  - 引擎正常；
  - 默认根前后相同；
  - 每一步的预期都满足；
  - 没有 HID 保护中止；
  - 最后一步是 close，并且进程已经退出。

## 3. 几何：geo（第 1 次）未通过，geo2 通过

- **第 1 次 `geo`：NOT PASS，82 项里有 10 项失败。** 保留，不覆盖（`geo-result.json`、`geo/result.json`）。原因都在驱动本身：
  - **B2 在初始视图外。** B2 是未买的地，在 1280×720 的初始视图中被表头挡住，不该进计划。
  - **UI 125 % 下 C3、C4、C5 的中心在地图外。** 表头变大后，这三格只露出一部分，中心点落在表头上。
  - **缩放探针用了 B2 作 Q 点。** 读出的格是「—」。
  - **草稿视图检查也以格中心为准**，在 UI 125 % 下同样失败。
- **修正（只改驱动 `s10_seed.gd`，不改产品）：**
  - 每格记录中心和**露出部分的中心** `pt`，计划用 `pt`，断言它在地图上（露出 ≥ 24 px）。
  - 去掉 B2。
  - 缩放探针的 Q 点改为 C3。
  - 去掉草稿视图里的 C5 检查；关闭弹框后改为记录地图是否拿回焦点（`map_focus_after_close` = true）。
- **`geo2`：PASS 80/0。** 关键值（UI 100 %）：
  - 视图 [210, 92, 820, 605]；原点 [−151, −119]；格 96×72；场地 16×12。
  - 光标第一格是 G7。缩放探针：Q = C3，放大后读出「D4 · 草地 · #2 C1」。
  - 「布局」按钮 (1084, 52)，「结束本轮…」按钮 (337, 52)，弹框关闭按钮 (1248, 27.5)。
- **步骤计划里的文本判据，按以下方式避开误报：**
  - 闲置提示「方向键移动格光标…」本身就含「光标」，所以「光标已显示」用正则 `光标[A-Z]+[0-9]+`。
  - 悬停行也会出现「#1 G1」，所以选中用面板标题「#1 G1 风力发电机」。
  - HUD 按钮里也有「结束本轮」，所以确认框用「确认结束本轮」和「此操作不可撤销」。
  - 方向键会触发 `ensure_visible`，可能让视图平移。所以 e02 里唯一一次指针点格（F9）排在任何会滚动视图的光标行走之前。

## 4. 驱动和隔离

**驱动（`drivers/`）：**

| 文件 | sha256（提交时） | 说明 |
|---|---|---|
| `launch_guard.py` | `9c969b4d…` | 取自 3dc7983，`s10_run.py` 断言了 sha |
| `s10_run.py` | `ad566796…` | 模式：prepare / run LABEL KIND / native CASE / final。改编自 ir04 / s9 |
| `s10_seed.gd` | `164c7375…` | 种子用 FT-03 `layout` 预设，与 S7 合成用的世界相同；另做几何。`fixed-input.json` 里记的是 prepare 时的 `ff910a85…`。之后只改了几何部分（§3）；`geo2-argv.json` 和 `seedcheck2-argv.json` 记的是当前值 |
| `s10_step.py` | `0e3b3ae2…` | 步骤计划和执行。prepare 后改过（`fixed-input.json` 记的是 `77ebbdbb…`）。原生会话开始时，`native-CASE-argv.json` 的 `session_drivers` 会记下当时的全部驱动 hash |
| `s10_native.swift` / `s10_native` | `2c29e3bc…` / `3e6f1bb3…` | `swiftc -O`（Swift 6.2.3）编译。照 ir04 的做法，二进制和源码一起提交 |

**输入和观察：**
- 输入是在 HID 事件 tap 上发布的 CGEvent。每一步由一个进程按 CLOCK_UPTIME_RAW 定时发出，并记录每个事件实际的 uptime ns。按住时长、移动先后都按这些时间戳计算，不按计划计算。
- 观察用 `screencapture -x -o -l<窗口 id>` 截图，再用 Vision OCR 读文字（去空白和中点，折叠全角标点）。拖动中的截图在左键按住时拍。

**HID 保护：**
- `plan` 开始时，机器必须已经静止 10 s。
- 每步前后，HIDIdleTime 都必须覆盖自本工具上次事件以来的时间（容差 0.3 s），否则停下，并记为有人用了鼠标或键盘。
- 一组事件进行中，如果光标不在上一事件留下的位置，就松开所有按键并中止。

**隔离（与 S9 / ir04 相同）：**
- 游戏进程跑在 `sandbox-exec game-sandbox.sb` 下：HOME 只能读本目录、固定引擎和导出的 app，只能写本目录；两个默认存档根都禁止写。
- 每次启动前后都过进程门禁，同一时刻只允许一个引擎，不终止他人实例。
- 默认根和受监视 OS 路径（savedState、plist）只比较元数据。
- `native` 拒绝超过 120 s 的种子，否则开局会多出离线追赶和通知。

## 5. 运行步骤（需要控制台；本批未执行）

**前提：**
- 控制台会话，屏幕未锁（`drivers/s10_native locked` 返回 locked = false、onConsole = true）。
- 终端有「辅助功能」和「屏幕录制」权限。
- 输入法为 ABC。
- 会话期间没有人碰鼠标和键盘。
- 进程门禁为零。

**流程：** 在本目录下按 CASE = e01、e02、e01s 依次执行：

```
drivers/s10_native front                                   # 记下原来在前台的 PID
/usr/bin/python3 -B drivers/s10_run.py run seed-CASE seed-CASE   # 种子，紧接着开会话
/usr/bin/python3 -B drivers/s10_run.py native CASE         # 另一个进程；等窗口关闭
/usr/bin/python3 -B drivers/s10_step.py CASE plan          # 在第一个未满足的步骤处停下
/usr/bin/python3 -B drivers/s10_step.py CASE close         # 只在 plan 停在 close 之前时用
/usr/bin/python3 -B drivers/s10_step.py CASE restore PID
```

三个 CASE 都跑完后，执行 `/usr/bin/python3 -B drivers/s10_run.py final`。

**结果不覆盖：** 已有的结果会让包装器拒绝运行。重跑就开新的 run 目录。

**人工复核：**
- 如果改用人工复核，用同一个包装器（`run seed-CASE` → `native CASE`），由人按 `HUMAN-REVIEW.md` 操作。
- 这时 `native-CASE-result.json` 会是 NOT PASS，因为没有 steps.jsonl，最后一步也不是工具发的 close。这是预期的；结论以填好的记录表为准。
- 同一个 CASE 已经被自动会话用过时，人工复核要在新的 run 目录做。

## 6. 剩余风险与待统筹

1. **控制台。** 原生会话需要一段不受打扰的控制台时间，现在没有安排。请统筹选一项：
   - 安排控制台，按 §5 跑；
   - 安排人工复核，按 `HUMAN-REVIEW.md` 做；
   - 按 L-11 / P-6 写具体交接，转给 FT-11。

   安排之前，FT-07 收尾时 V7 只能写「未做」。
2. **CGEvent 算不算「真实系统鼠标/键盘」。** CGEvent 和设备事件走同一条窗口服务器路径，但它是程序生成的，没有真人的抖动。FT-05 IR-04 用的是同一做法，那一项仍在等裁定（FT-05 §7 第 2 项）。本表把它列为「原生」，与合成分开；真人抖动只能由人工复核覆盖。
3. **S7 待裁定的行为已经写进判据。** 涉及 S7 第 2 条（在地图外松开即取消）和第 3 条（长按在地图外完成时，预览从原位开始）。裁定如果改变，`offmap-release` 和 `hold-offmap` 的判据要跟着改。
4. **OCR 判据。** 只能证明「文字出现或不出现」，不能证明像素位置。小字被 OCR 读错时，结果是 NOT PASS 并停下，不会误判为通过。260 ms 和 300 ms 两张「预览前」截图如果晚于 350 ms 才拍完，会记为不确定，「移动在先 / 长按在地图外」里「350 ms 前没有预览」这一半在原生下就没有证明，届时如实列出。
5. **UI 125 % 只跑短计划。** UI 150 % 没有原生计划。
6. **e02 假设启动后地图就有键盘焦点。** 合成下成立。原生下如果不成立，会停在 `first-arrow`，这一点本身也是发现。

## 7. 文件

- `fixed-input.json`、`isolation.json`、`home-canary.json`（canary 文件在 `../run-20261018T113509Z-s10-home-canary/`）、`game-sandbox.sb`、`default-baseline.json`、`watched-baseline.json`、`prepare-process-gate.json`。
- 每次运行 `LABEL`（geo、geo2、seedcheck、seedcheck2）有这些文件：
  - `LABEL-argv.json`、`-process.json`、`-exit.json`、`-stdout.txt`、`-stderr.txt`；
  - `-process-gate.json`、`after-LABEL-process-gate.json`；
  - `-default-before/after/comparison.json`、`-result.json`；
  - `LABEL/result.json`、`LABEL/vdir/godot.log`；
  - seedcheck 还有 `LABEL/save/world-1.json`。
- 不提交：`geo/scratch/`、`geo2/scratch/`（几何用的临时存档）。
