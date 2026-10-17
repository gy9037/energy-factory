# FT05-IR-04：V08 最终包与原生输入

- **执行：** Claude（claude-opus-5-5），会话 term_69db86ce-5450-4175-9ae7-400dc9a33cdb，2026-10-17。
- **依据：**
  - 独立复核 `research/2026-10-17-FT05-independent-review.md` §FT05-IR-04：须补交固定包并定点验证，或由统筹正式调整 V08 归属。
  - `docs/FT05-recovery-design.md` v2 的 F05-V08 行（第 74 行）。其中两条要求：SubViewport 截图与原生鼠标/键盘证据分开列；没做原生输入不能写通过，通道受阻时交统筹补证。
- **性质：** 执行者自测证据，不是验收结论。不自验收、不合入、不关任务。
- **结论：** 分三条通道，口径不同：

  | 通道 | 结果 |
  |---|---|
  | **固定包**（ZIP/PCK/manifest/成员/argv/隔离） | 已交齐，通过。export 的严格检查因一个 `.uid` 副作用记为 NOT PASS，已裁定并披露（§1） |
  | **SubViewport**（在最终 PCK 上，信号与截图） | 40/0 通过（§3） |
  | **原生鼠标/键盘** | **未完成，不写通过。** native-aid 做了 12 步，其中 8 步满足预期，未能用原生方式退出，结果 NOT PASS。native-upgrade 和 native-bankrupt 没有运行。通道受阻：控制台正在被人使用。按 V08 交统筹补证（§4、§5） |

## 1. 固定包

| 项 | 值 |
|---|---|
| 源 | 8a1fb7fb848cf293416d18b261a1e2422d6b8bd8（feature/formal-f1-foundation）；产品树 454 个文件逐一核对 HEAD blob（`fixed-input.json`） |
| ZIP | `builds/formal-f1/8a1fb7f…/macos/EnergyFactoryFormalF1-FT05.zip`，69 813 779 B，sha256 `08d0e09102b89a37dc6617160b60667616d8b0c18418db6b32ff6cdfe71d1d29` |
| PCK | `Energy Factory Formal Test.app/Contents/Resources/Energy Factory Formal Test.pck`，5 052 448 B，sha256 `f89eaf2203cf7e59389d7ec8f53f99fba54af9a5f7e5916c462ea50870ee0f0d`，格式 4，引擎 4.7.2 |
| 引擎 / 模板 | 编辑器 sha `c7cccbf8…`；模板 sha `88df5e2e…` |
| 包成员 | 460 个：`.godot` 201、`assets` 198（逻辑美术 198）、`content` 5、`src` 54（gdc 27）、`formal_main.tscn.remap`、`project.binary` |
| 与 M1 包相比 | 只多了 `src/formal/model/operating_step.gd.remap` 和 `.gdc`，没有删减。参照 `m1/run-20261015T093548Z/package/pck-members.json` |
| 内容核对 | 禁止成员为空（含 `*.uid`）；content JSON 等于 HEAD blob；脚本集合等于 HEAD `src/formal/*.gd` 集合 |
| app 成员 | 7 个文件，各自记有 sha |
| 签名 | `codesign --verify` exit 0（valid on disk），Mach-O universal（x86_64 arm64） |
| 结束完整性 | `final-integrity.json` PASS。结束时产品树无差异，非 `.uid` 的未跟踪文件为空，ZIP 与全部 app 成员逐字节等于 manifest，默认根元数据等于基线 |

**export 的严格判据记为 NOT PASS，原文保留（`export-result.json`）。**
- 原因：`product_unchanged` 为 false，因为固定编辑器扫描时为 `operating_step.gd` 新写了一个 sidecar `src/formal/model/operating_step.gd.uid`（20 B）。该脚本在 875363c 入库时没有 `.uid`。
- 跟踪文件前后无差异。这个 `.uid` 没有进包。
- 按惯例，`.uid` 不改、不删、不提交。
- 包仍作为 8a1fb7f 的固定包使用。裁定与理由见 `export-adjudication.json`。

**argv 与隔离。** 每个标签都有 `<label>-argv.json`，同时记录 guard_argv 和实际的 sandbox-exec argv。
- 运行时显式传 `--log-file` 和 `--verification-dir`，都指向本 run 目录。
- 游戏进程在 `game-sandbox.sb` 下运行：只允许读本 run 目录、固定引擎和导出 app，拒绝写 HOME，拒绝写两个默认根。
- canary 确实被拒绝读写（`home-canary.json`，`['r','w']`）。
- 每个标签前后都做进程门禁，结束时零实例。各标签默认根元数据前后相同。

## 2. 运行一览（一次只跑一个引擎）

| 标签 | 内容 | 结果 |
|---|---|---|
| export | 固定编辑器 `--export-debug macOS` | 退出 0；严格判据 NOT PASS（§1 裁定） |
| manifest | 成员、hash、签名 | PASS（`package/manifest-result.json`） |
| pack-ui | 第一次 UI 运行 | **作废，原样保留。** 驱动定义的函数名 `seed()` 与内建函数冲突，解析失败，0 项检查 |
| pack-ui-2 | 改名为 `seed_case()` 后重跑 | 40/0 PASS |
| startup | 导出模板直接启动 | **作废，原样保留。** 回读代码把存档按旧结构解析，抛出 TypeError，没写出 result |
| startup-2 | 修正回读后重跑 | PASS：空根生成 world-1，2000 C，信封 `{payload, sha256}` |
| seed-upgrade / seed-aid / seed-bankrupt | 为原生用例生成存档 | 各 2/0 PASS（`native-<case>/save/world-1.json`） |
| native-aid | 原生会话 | NOT PASS（§4） |
| final | 结束完整性 | PASS |

## 3. SubViewport 通道（pack-ui-2，40/0）：信号和截图，不是原生输入

- **运行方式：** 固定编辑器 `--headless --main-pack <最终 PCK> --script drivers/ir04_pack.gd`。产品场景放在 SubViewport 里，用信号或节点操作驱动，然后截图。
- **内容：**
  - 照搬原 ui 用例：升级按钮可用、确认、取消不产生事务、保存、关闭、提示，过期 L0 重交被拒（不扣费、不写档），150% 适配；离线救助卡；破产态、报告、丢弃结果、新一轮确认。
  - 新增 v08 用例。
- **V08 的四类格子（1280×720 布局）：**

  | 格子 | 坐标 | 待机悬停 | 建造悬停 | 建造预览拒绝原因 |
  |---|---|---|---|---|
  | 地形 | C11 (2,10) | `C11 · 地形` | `C11 · 地形（不可建）` | `· 压到岩石等地形（永久不可建）`（TERRAIN） |
  | 未购 | B6 (1,5) | `B6 · 未购 F01-E1` | 同左 | `· 压到未购土地 F01-E1，需先购买该扩建段`（UNPURCHASED F01-E1） |
  | 已占 | C3 (2,2) | `C3 · 草地 · #1 G1` | `C3 · 可建地 · #1 G1` | `· 与已有设备 #1 重叠`（OCCUPIED 1） |
  | 可建 | J10 (9,9) | `J10 · 草地` | `J10 · 可建地` | 无原因，显示“可以建造” |

  另外两项检查：预览给出格锚坐标；`end_build` 之后建造标志关闭。
- **截图：** `pack-ui-2/screens/01–11`（升级确认、升级后、普通无标志、建造标志、移动无标志、150%、救助离线卡、破产结果、新一轮、重叠原因、地形原因）。
- 几何记录 `records.V08_geometry` 是原生用例的坐标来源。

## 4. 原生通道：native-aid（NOT PASS）

**启动。** 运行导出模板的原始入口，不带 `--script`，不用 SubViewport，没有测试钩子：
`Energy Factory Formal Test.app/Contents/MacOS/Energy Factory Formal Test --log-file … ++ --verification-dir=native-aid/save --theme=day`
- 沙箱同上。种子档是 world-1：10 C，未用救助。

**输入与观察。** 每一步单独调用一次 `drivers/ir04_step.py`：
- 激活游戏进程，前后都检查前台 pid。
- 输入用 `drivers/ir04_native` 的 CGEvent，投到 HID event tap，与真实设备同一路径。
- 观察用 `screencapture -l<窗口id>` 截游戏窗口，再用 Vision OCR 识别。
- 每一步记一行 `native-aid/steps.jsonl`。游戏内部的东西一律不读不写。

| # | 步骤 | 输入（屏幕点） | 预期 / 观察 | 结果 |
|---|---|---|---|---|
| 1 | start | — | 离线结果卡“离线经营结果”“救助1次” | 满足 |
| 2 | close-card | 点击“知道了”(1230,903) | 卡片关闭，工具栏有“离线结果” | 满足 |
| 3 | reopen-card | 点击工具栏“离线结果…”(882,391) | “有效补算168秒”“救助1次”“破产否” | 满足 |
| 4 | close-card-2 | 点击 (1230,903) | 卡片关闭 | 满足 |
| 5 | quit | Cmd+Q，helper rev1：只在 Q 事件上置 Cmd 标志 | 进程应退出 | **未满足**：30 秒内未退出 |
| 6 | after-cmdq | — | 截图，游戏仍在运行 | 满足（无预期） |
| 7 | quit-2 | Cmd+Q，helper rev2：真实按下/抬起 Cmd 键夹住 Q | 进程应退出 | **未满足** |
| 8 | select-g1 | 点击 G1 (519,512) | 选中面板“#1 G1 风力发电机”“按M 用方向键移动” | 满足 |
| 9 | key-m | M 键 | 面板“移动 #1 G1 / 方向键移动；R 旋转；Enter 放下 / Esc 取消”（OCR 记录在案；该步未设预期） | 满足 |
| 10 | key-esc | Esc 键 | “已取消移动，设备留在原位” | 满足 |
| 11 | app-menu | 点击菜单栏应用名 (143,12) | 应用菜单展开（截图可见“Quit Energy Factory Formal Test ⌘Q”） | **未满足**：OCR 只识别出“uit”，预期字串“Quit”没命中。截区还拍进了别的窗口 |
| 12 | quit-menu | 点击 (157,185) | 进程应退出 | **未满足，且此步无效**：步前前台是 Chrome；重新激活游戏会关掉已展开的菜单，这次点击很可能落在 Chrome 窗口 |

**已证实（原生）：**
- 真实鼠标点击：关卡、重开卡、选中设备。
- 真实按键：M 进入键盘移动，Esc 取消。
- 这些都送达导出包，界面按预期响应。
- 回读：world-1 → world-48；`first_aid_used` 0 → 1；10 C → 598.32 C；t 0 → 801；没有破产。

**未证实：**
- 原生退出：两次 Cmd+Q 期间游戏都在前台，但没有退出。菜单 Quit 没测成（第 12 步无效）。
- 不能据此断定“产品不响应 Cmd+Q”，也不能断定“合成事件没走到菜单快捷键”。
- `formal_main.gd` 没有关闭 `auto_accept_quit`（默认 true，见 `src/formal` grep 结果），按引擎行为，WM 关闭请求应当退出。
- 分辨这两种可能，只需要真人在游戏前台按一次物理 Cmd+Q，或点一次红色关闭钮。

**会话结束方式：**
- 04:45:37Z 用 SIGTERM 结束 pid 46750。只针对这一个进程，并先核对它的命令行就是本 run 的导出 app。没有用 HID 输入。
- `native-aid-exit.json` 记为 exit −15。SIGTERM 属异常结束，`native-aid/save/writer.lock` 留在原处。
- 结果 NOT PASS，未满足的步骤：quit、quit-2、app-menu、quit-menu。

**结果文件的驱动版本：**
- `native-aid-result.json` 由会话开始时（04:34:58Z）已载入内存的 `ir04_run.py` 旧版写出，所以键名是 `ended_by_native_cmd_q`。
- 文件在会话中改过一次（04:39:52Z）：原生退出的认定放宽为 cmdq/squit/close 三种，并忽略末尾的 restore 步。现提交的是改后版本。
- 两个版本都判 NOT PASS。
- `ir04_step.py` 每步单独调用：sclick/squit/close/restore 在 04:39:52Z 加入，第 11–12 步用的是现版本。
- `ir04_native` 在 04:37:16Z 从 rev1（sha `61f0c6d0…`）重编为 rev2（`b5f8a38c…`）：第 5 步用 rev1，第 7 步起用 rev2。

## 5. 原生通道受阻：控制台正在被人使用（`native-console-contention.json`）

- **现象：**
  - 第 7、8、12 步开始前，前台都是 Chrome（8760），而前一步结束时前台是游戏。说明步与步之间有别人在操作。
  - 04:44 抽查：HID 空闲 1.65 s，光标不在上一步留下的位置。
  - 04:44:32 再看：前台已换成 Orca（81156），光标又移动了。
  - 这段时间没有任何原生步骤在运行。
- **风险：**
  - 每一步都会移动真实光标并抢前台。
  - Cmd+Q 若在“前台检查”和“按键投递”之间遇到焦点切换，会退出用户的前台应用。若退出的是 Orca，编排终端会一起关闭。
  - 事后核对 Chrome 和 Orca 都仍在运行，没有造成损害。
  - 第 12 步的点击很可能落进了用户的 Chrome 页面。
- **处理：** 第 12 步之后不再投递任何 HID 事件。native-upgrade 和 native-bankrupt 没有启动，种子档原样保留（`native-upgrade/save/world-1.json`、`native-bankrupt/save/world-1.json`）。
- **交统筹补证，需要以下任一项：**
  1. **安排一段独占控制台的时段**（用户确认这段时间不碰这台 Mac）。届时我按同一驱动跑原生 upgrade、bankrupt、aid 重做：
     - upgrade：选中 G1 → 升级 → 确认/返回 → 确认升级 → 提示；
     - 建造：用 C1 按钮进入建造模式，悬停地形/未购/已占/可建四格并核对原因，Esc 退出；
     - bankrupt：离线结果 → 开始新一轮 → 确认，并回读存档。
     - 驱动先加一道人工输入保护：若 HID 空闲时间短于距上一步投递的时间，说明有人动过，立即中止，不投递。
     - 退出改为点击窗口红色关闭钮，不再用 Cmd+Q 组合键。
  2. **由用户手动执行同一清单**（或 M 清单形式），我提供步骤和取证方式。
  3. **由统筹正式调整 V08 原生部分的归属。**

## 6. 待裁定

1. V08 原生部分走 §5 的哪一条（1、2 或 3）。
2. 原生 Cmd+Q 没能退出导出包，目前原因未明（§4）。是否需要真人按一次物理 Cmd+Q 来确认产品行为。
3. export 严格判据因 `.uid` 副作用记 NOT PASS，按 §1 裁定接受该包。请统筹确认。

## 7. 文件

**驱动：**

| 文件 | sha | 说明 |
|---|---|---|
| `drivers/ir04_run.py` | `daae50f2…` | prepare/export/manifest/run/native/final |
| `drivers/ir04_pack.gd` | `65e6efe6…` | SubViewport 用例与种子 |
| `drivers/ir04_step.py` | `b92a5aa4…` | 原生单步 |
| `drivers/ir04_native.swift` | `0c9d30dc…` | 原生 helper 源码 |
| `drivers/ir04_native` | `b5f8a38c…` | rev2 二进制，由 `swiftc -O -o ir04_native ir04_native.swift` 编出 |

- `drivers/launch_guard.py` 与 IR-03 相同。

**记录：**
- `package/`：manifest、成员、结果；`export-*`；`export-adjudication.json`。
- 运行环境：`fixed-input.json`、`isolation.json`、`home-canary.json`、`default-baseline.json`、`watched-baseline.json`。
- 每个标签各一组 `<label>-{argv,exit,process,process-gate,default-before,default-after,default-comparison,result}.json`，以及 `-stdout.txt`、`-stderr.txt`。
- 原生会话：`native-aid/`（steps.jsonl、screens、save），`native-aid-save-{before,after}.json`，`native-console-contention.json`，`final-integrity.json`。
- 作废的运行原样保留：`pack-ui*`、`startup*`。

**不提交：** `__pycache__`、导出的 app 和 ZIP（在 `builds/`，可用 8a1fb7f 和 §1 的 hash 复现或核对）。

本目录全部提交文件的 sha256 见 `SHA256SUMS`。
