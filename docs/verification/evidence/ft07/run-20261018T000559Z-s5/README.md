# FT-07 S5：布局弹框、独立草稿、初值 / 状态条与草稿保存（D01 / D02）

- **执行：** Claude（claude-opus-5-5），会话 term_69db86ce-5450-4175-9ae7-400dc9a33cdb，2026-10-18（UTC）。
- **依据：**
  - `docs/FT-07-kickoff-checklist.md` v0.2 @ b697872：§1 范围（全窗口布局弹框）；§3.1 的 map_input 行和 formal_main `h_*` 行；§6.2 状态表及「即时刷新」段；§8 的 layout_dialog 行；§9 D01、D02；§11 L-07、L-12；§12 S5 行。
  - S4 的图纸存储 `src/formal/save/blueprint_store.gd`（ccd66a8）。
  - 统筹指令：继续 S 链 S5，每批小批提交，附证据。
- **性质：** 执行者自测证据，不是验收结论。不自验收、不合入、不关任务。
- **快照：** 2c525a4fd5819172cb17d925b95740e5799a0bf1（批 C，在 S4 ccd66a8 之上），叠加本批 3 个文件，只有叠加 v1（§4）。
- **结论：**

  | 项 | 结果 |
  |---|---|
  | UI runner `ft07ui-v1` | **141/0 PASS**：准备 2、D01 46、D01 READ_ONLY 12、D01 BANKRUPT 13、D02 44、窗口适配 23、阶段完整性 1 |
  | 受影响回归（同一快照） | ft07b 720/0、ft07s 266/0、ft07 205/0（A01 参考用例 v1）、ft04s 176/0、ft03m 397/0（只有声明过的一行 stderr）、ft05 2629/0、m1 754/0、m1fb 71/0、ft04m 258/0（1 分钟负载降到 20 以下后才启动，§4.4），均 PASS。**ft03ui 199/1**：失败的那一项在 HEAD 上就失败，与本批无关。驱动预先声明了它；`reg-ft03ui-base` 把 formal_main.gd 换回 HEAD 版，得到同一份失败列表（§4.3） |
  | 反例对照：12 个故意改错的 layout_dialog.gd / formal_main.gd | **12/12 被检出**（§3） |
  | 隔离与完整性 | 进程门禁记录共 52 份（prepare、cases 各 1 份，25 次引擎运行前后各 1 份），全部为零实例。25 次运行的默认根元数据前后相同，快照输入不变。HOME canary 的读、写都被拒绝 |
  | 产品代码 | 新增 `src/formal/ui/layout_dialog.gd`（680 行）。修改 `src/formal/formal_main.gd`（+45 / −1）：布局按钮、挂载弹框、转发状态、按键路由。session / model / save / 其他 UI 文件未改。不签发 nonce，不应用（S6） |
  | **待统筹裁定** | §1 出入第 1–14 条。其中重点：第 4 条（状态条没有设备级告警）、第 5 条（1280×720 在 125 / 150 % 时打开即有设备在视图外）、第 12 条（ft03ui 的既有失败由谁修）、第 11 条（采用记录仍未找到，同 S2–S4） |

## 1. 本批范围

**`src/formal/ui/layout_dialog.gd`（新增）：§6.2 的全窗口弹框和独立草稿。**

- **形态。** 弹框是 formal_main 的子 Control，铺满窗口：
  - 底层是半透明遮罩，拦截鼠标（`MOUSE_FILTER_STOP`）。主场景的顶栏、建造菜单和地图都在遮罩下面，鼠标到不了。
  - 面板四周留 12 px，自上而下依次为：
    - 标题「布局（草稿预览，未应用）」和关闭按钮；
    - 状态条；
    - 草稿区：左边是草稿的种类菜单，中间是草稿视图，右边是设备信息和图纸栏；
    - 底部提示行。
- **独立的草稿宿主。** 草稿有自己的 FieldView、MapInput 和 BuildMenu，弹框本身就是这个 MapInput 的宿主（`h_*`）：
  - 选中、预览、拖动、建造、平移、缩放都只作用于草稿，主地图的 MapInput 不参与。
  - 宿主不向 Session 提交任何命令或布局事务，也不签发 nonce。
  - 草稿视图只画草稿的绘图世界 `dw`：地块（含已购扩展）和已研究科技取自真实世界，设备是虚拟的。
- **草稿的数据。** `items` 是合法布局项 `{kind, x, y, rot}`。第 i 项画成虚拟 id 为 i+1 的 L0 新设备（`World.new_device`）。真实设备的 id、热量、寿命、等级都不进入草稿，也不进入图纸（§8）。
- **初值（L-07）。** 打开时取本场当前设备的 `{kind, x, y, rot}`，经 `Layout.normalize_intent` 规范化（按种类排序）。每次打开都重新取当前布局，不沿用上次的草稿，也不沿用载入过的图纸。
- **编辑（只在 READY 时允许）。**
  - 移动：按住 350 ms 后拖动，R 旋转，松开放下（MapInput 原有的状态机）。
  - 建造：从草稿菜单选种类进入建造模式。左键或 Enter 放置，放置后模式保持；Esc 结束。
  - 移除：单击选中，然后按 Delete（或 Backspace），或点「从草稿移除选中」。
  - 检查：每次放置和移动前，先用 `normalize_intent` 检查替换后的整份草稿。有硬性原因（重叠、地形、场外、超出 mask 等）就拒绝，草稿不变，并提示原因。
  - 未购地块和缺少的科技不拒绝，只在信息栏列为「提示（可以保存为图纸，应用前需满足）」。草稿菜单列出全部种类。这与 S4 图纸存储的口径一致（出入第 7 条）。
- **状态条（§6.2「即时刷新」，L-12 最低护栏）。** `refresh_status()` 按 `session.state` 写一行：

  | 状态 | 文字（摘要） | 底色 |
  |---|---|---|
  | ready | 游戏照常经营（顶栏的保存状态）；草稿只是预览，未应用，保存图纸不改变游戏 | 深灰 |
  | halted | 故障信息。时间暂停，所有操作已暂停；草稿暂不能修改、图纸暂不能保存，请重试保存或关闭视图。另显示「重试保存」按钮，调用主场景的 `_on_retry` | 红 |
  | readonly | 只读：原因。草稿不能修改，图纸不能保存；关闭视图后可在主界面接管 | 黄褐 |
  | recovering | 正在补算离线时间 a / b 秒；草稿暂不能修改，补算完成后可继续编辑 | 蓝 |
  | bankrupt | 已破产 · 存档不再推进：草稿不能修改，图纸不能保存；关闭视图后可确认开始新一轮 | 红 |

  - 主场景有 notice 时，再加一行「经营提示：…」，例如重试的结果、离线结果已保存。
  - 主场景在两处调用它：每次 `_refresh` 的末尾（即每次会话变化，不论 t 是否前进），以及 RECOVERING 期间的每一帧。
- **离开 READY 时。** 草稿保留但锁住：
  - 草稿菜单、保存、另存、名称框、移除都禁用；
  - 按住拖动不进入移动，建造模式被拒；
  - 已打开的建造模式和确认框立即结束。

  回到 READY 后可继续编辑，草稿还是离开前的那一份。
- **图纸（只写图纸文件）。** 右栏经 S4 的 `BlueprintStore`，用世界存储的同一把写锁：
  - **列表：** 本场未删除的图纸。valid 的显示「名称（第 n 代）」，其他的显示「［不能载入：原因］名称」。下方显示「本场地图纸 used / max 份」。
  - **保存：** 没有当前图纸时，「保存图纸」新建一个 ID；「另存为新图纸」总是新建。保存过或载入过之后，按钮变为「保存到当前图纸」，写下一代。
    - 成功：提示「图纸已保存：“名称”（第 n 代）；游戏未改变」，有清理警告时附上。
    - 失败：提示「图纸未保存：…；草稿保留」，草稿和未保存标记都不变。
  - **载入（L-07）：** 只替换草稿，不应用。有未保存的编辑时先弹确认（「载入图纸会覆盖草稿」，按钮「覆盖草稿并载入」）；Esc 只关确认框。
  - **删除：** 确认后调用 `delete`。只删图纸文件，不改游戏和草稿。
- **关闭。** 只能用关闭按钮。按钮文字有三种：
  - 没有未保存的编辑：「关闭」；
  - 有：「取消并关闭（丢弃未保存的草稿）」；
  - Session 有待保存的布局事务时：「关闭视图（待保存交易仍保留）」。S5 没有入口能产生这种事务（出入第 1 条）。

  关闭会丢弃草稿，不写任何文件；已保存的图纸保留；焦点回到主地图。
- **Esc。** 从不关闭弹框（出入第 3 条）：
  - 确认框开着时，只关确认框；
  - 建造或移动时，结束该模式；
  - 其他情况下无动作。

**`src/formal/formal_main.gd`（+45 / −1）。**
- 顶栏新增「布局…」按钮。只要有世界，各状态下都显示（出入第 2 条）。tooltip 说明草稿是预览，不改变游戏，游戏照常经营。
- `_open_layout()`：先结束主地图的建造模式和输入，关闭扩展对话框和确认框，再打开弹框。不暂停经营。
- 弹框挂在扩展对话框和离线结果之前，层级在它们下面。所以弹框开着时补算完成，离线结果显示在弹框之上，Esc 先关离线结果。
- `_refresh()` 末尾和 RECOVERING 的每一帧调用 `layout_dlg.refresh_status()`。
- UI 缩放和昼夜主题同步到弹框。
- 按键：弹框可见、离线结果不可见时，未处理的按键都交给弹框（`key_input`），不再落到主地图。离线结果关闭时，弹框开着就把焦点还给草稿视图，否则还给主地图。

**与检查单的出入，请统筹裁定（实现已按下列方式做）：**
1. **S5 的边界：不签发、不应用。**
   - §12 的 S5 行是「模态/独立 DraftHost、初值/状态条与草稿保存」。本批没有差额表、再确认、应用和失败文案（S6），不调用 Session 的签发接口，也不产生 I。
   - §6.2 状态表中的「缺钱」「NEEDS_RECONFIRM」「应用保存失败 / 存在 pending」「retry 成功」四行依赖签发，本批没有做。
   - 有两段文字依赖 `session.layout_pending`：关闭按钮的「关闭视图（待保存交易仍保留）」，以及 halted 时的「未应用：保存失败；重试将保存本次交易」。这两段已经写入，但 S5 没有入口能产生 pending，所以都没有测试，留给 S6 / D04。
   - D01 要求「非 ready 立即禁签发 / 新应用，查已有收据仍只读可达」。S5 做到的是非 ready 时禁编辑、禁保存图纸；签发和收据在 S6。
2. **非 READY 时也能打开弹框。**
   - 有世界时，布局按钮在 HALTED、RECOVERING、READ_ONLY、BANKRUPT 下都可用。
   - 这时弹框是草稿的只读视图：可以看当前布局和图纸列表，不能编辑、载入、保存或删除。
   - 检查单只规定非 ready 禁签发 / 新应用，没有规定能否打开。请确认。
3. **Esc 从不关闭弹框。**
   - §6.2 / D04 要求「Esc 不隐式撤销 pending」。实现更严：任何时候 Esc 都不关弹框，以免误丢未保存的草稿。关闭只能用按钮。
   - D02 测了三种情况：草稿视图有焦点、名称框有焦点、没有控件有焦点（由主场景转给弹框）。
   - 请确认。
4. **状态条只做了最低护栏，没有设备级告警。**
   - L-12 分两档，对应 S5 / S6 / D01 / D04：
     - 最低护栏（P2）：故障 / 只读 / 追赶 / 破产即时可见，禁新交易；
     - 附加展示（P3）：真实暂停 / 缺链 / 过热可读；草稿标预览。
   - 本批做了 P2、「草稿标预览」和主场景的 notice（经营提示）。
   - 本场暂停发电、缺链、超温 / 热损坏这些设备级状态，在弹框里看不到。原因是主场景在遮罩下面，而设备面板的超温警告只在主地图选中设备时才显示。
   - D01 写的「真实告警可读」如果包括这些，需要补上。可以放在 S6（差额表也要读风险数据，§5.2），也可以另起一批。请裁定。
5. **窗口适配：1280×720 在 125 % / 150 % 时，打开即有设备在视图外。**
   - 这两档的草稿视图为 647×581 和 528×563，比起始地块窄。打开时视图对准起始地块中心，G1（格 C3）落在视图外，平移后可见。
   - runner 的检查：
     - 1920×1080 的三档和 1280×720@100 %：「打开时全部设备在视图内」；
     - 1280×720@125 / 150 %：只检查「平移后都能到达」，并在 `metrics` 中记下打开时在视图外的设备（`["C3"]`）。
   - 没有做打开时自动缩放。请裁定是否接受，或要求打开时自动缩放。
6. **草稿不跟随世界。**
   - 弹框开着时世界照常经营，但草稿不随世界变化：设备损坏、维修，以及购地后的设备变化，都不进入草稿。
   - 只有本场已购扩展变化时，草稿视图的地块会重画，草稿项不变。
   - 重新打开时才重新取当前布局。
   - 这是按 §6.2「编辑、尚未提交确认：世界照常经营；草稿私有」理解的。
7. **草稿只按硬性原因拒绝。**
   - 未购地和缺少的科技可以进入草稿和图纸，只在信息栏提示。草稿菜单列出全部种类，包括未研究的。
   - 这沿用 S4 的口径（§7.2：未购地 / 缺科技的规划可以保存，apply 时由报价拒绝）。
   - 请确认 UI 也按这个口径。
8. **接口名 `read`。** 按 S4 出入第 1 条，用 `BlueprintStore.read`，语义是 §8 的 load。
9. **保存失败留下的 `.pending`。**
   - 按 S4 的存储契约（§7.2），写入失败时 pending 原样留下，从不加载、不删除，也不进入列表。
   - UI 只提示「图纸未保存：…；草稿保留」，不提残留。
   - runner 在这一步只比较已提交的 `.json`（`committed()`），并核对列表仍为 1 份。之后的「纯取消」一步核对的是包括 pending 在内的全部文件不变。
10. **UI 层没有测试的部分。** 以下代码已写，S5 runner 没有覆盖；存储层的语义由 S4 的 ft07b 覆盖：
    - 删除图纸的确认和结果文案；
    - 只读或损坏图纸在列表中的标签；
    - 清理警告的文案；
    - 草稿中的键盘移动（M、方向键、Enter）和 Backspace 移除；
    - 另存为成功的路径。另存只在失败路径和锁定检查中走过；首次「保存图纸」走的是同一个新建 ID 的分支。
11. **采用记录仍未找到（同 S2 第 10 条、S3 第 11 条、S4 第 16 条）。**
    - S5 的解锁条件是「L-07/12 及 R3 已接受，存储接口固定」（§12）。没有找到采用记录。
    - 本批依据「继续 S 链 S5」的指令和 v0.2 基线实现。请统筹确认，并决定记录是否需要补写、由谁补写。
12. **ft03ui 的既有失败（§4.3）。**
    - 这项失败与 S5 无关。本批改了 formal_main.gd，所以把 FT-03 的 UI runner 列入回归，才发现它。
    - 该项在 HEAD 上就失败。本批没有改 `tests/formal/ft03_ui_runner.gd`，它是 FT-03 的测试文件，不在 S5 范围内。
    - 请指示由谁、在哪一批更新它的期望文字。
13. **合成输入（R-18）。**
    - runner 用 `SubViewport.push_input` 发合成事件，350 ms 的按住用注入的时钟，会话时钟固定。
    - 窗口矩阵是 SubViewport 尺寸加 UI 缩放，不是真实窗口，也没有截图。
    - 真实鼠标和真实窗口留给 S9 / F 组。
14. **reg-ft04m 按负载门槛运行（§4.4，沿用 S4 出入第 14 条的做法）。** reg-ft05 结束后主机 1 分钟负载在 50 以上。M-17 是计时项，S4 首跑就因高负载超出 4 ms 上限。所以本批没有在高负载下先跑，而是由批处理脚本等负载降到 20 以下再启动 reg-ft04m。只跑了这一次，258 / 0 PASS。驱动、快照和参数都没有改。

**不在本批：**
- S6：差额表、明确再确认、签发、应用、失败文案，以及 D03 / D04。
- S8：新轮保留图纸。
- 真实窗口、真实鼠标和截图（S9）。

## 2. runner `tests/formal/ft07_ui_runner.gd`（新增，703 行，141 项）

**参数。** `++ --scratch=<绝对路径> --out=<绝对路径>`。

**做法。**
- 在窗口大小的 SubViewport 中挂真实的 formal_main 场景，用 `--verification-dir` 打开 scratch 中的存档。存档由 `tests/formal/ft03_make_save.gd` 的 `layout` 预设写出，每个阶段一份。
- 会话时钟固定：写档前就取好 wall_ms，所以加载间隔为 0。测试不推进时钟，就不跑在线秒，也不补算。`tick_once` 恰好推进一个在线秒。
- 输入都是合成事件（出入第 13 条）。
- runner 只写 scratch 和 `--out`，不碰默认存档根。
- 起始布局规范化后为 8 项：`C1@3,3,0`、`G1@2,2,0`、`N1@4,2,0`、`N2@6,2,0`、`N3@7,2,0`、`N4@4,5,0`、`R1@7,5,0`、`U1@6,5,0`（下表记为 BOOT）。

**锁定检查（6 项）。** HALTED、RECOVERING、READ_ONLY、BANKRUPT 四种状态都做同一组检查：
1. 草稿菜单、保存、另存、名称框、移除都禁用；
2. 按住拖动草稿设备不进入移动；
3. 草稿建造模式被拒；
4. 两条保存路径都不写图纸；
5. 草稿不变；
6. Esc 不关弹框。

| 组 | 项数 | 内容 |
|---|---|---|
| 准备 | 2 | catalog 加载；scratch 为绝对路径 |
| D01 | 46 | **打开 8。** 存档就绪（t=0）；READY 下有布局按钮；按钮打开弹框；弹框铺满窗口（1280×720）；悬停在主场景的布局按钮、优先级按钮、研究按钮、建造菜单 C1 和地图格 C3 上时，命中的都是弹框里的控件（被挡住）；键盘焦点在草稿视图；主地图输入为 IDLE。**初值 7。** 草稿 = BOOT；虚拟槽位 1..8；打开时干净，提示已初始化、未应用；标题有「草稿」「未应用」；READY 状态文字；关闭按钮为「关闭」；打开没有写世界代。**经营 1。** 弹框下世界走到 t=3，草稿不变。**保存故障 17。** 草稿建造模式 C1 开着时注入写故障：存档点变为 HALTED；这一帧 t 不变（t=14）；弹框状态在同一帧改变，含「保存故障」「请重试保存或关闭视图」；弹框的重试按钮和主场景的停机条都显示；建造模式立即结束；关闭按钮仍为「关闭」（没有 pending）；锁定检查 6 项；故障未除时重试，仍 HALTED，状态条有「经营提示：重试未成功」；除去故障后重试，回到 READY，状态复原，有「重试成功」；可以编辑；草稿经过故障和重试不变。**补算 11。** 推进墙钟 200 s、预算置 0：弹框显示 RECOVERING 和补算进度，以及「草稿暂不能修改」；锁定检查 6 项；补算完成后为 READY，弹框中能读到「经营提示：离线经营结果已保存」；离线结果显示在弹框之上，弹框仍在；Esc 只关离线结果；草稿经过补算不变。**关闭 2。** 关闭后弹框隐藏，焦点回到主地图；D01 没有写图纸文件 |
| D01 READ_ONLY | 12 | 同一目录开第二个窗口，为 READ_ONLY；弹框打开，状态为「只读：」；草稿 = BOOT；锁定检查 6 项；直接调用图纸存储的 save 也被拒（没有写锁）；这个窗口什么都没写；第一个窗口仍是写者 |
| D01 BANKRUPT | 13 | 写出破产世界（预设存档加一代 `bankrupt=1`）；打开为 BANKRUPT；弹框状态为「已破产」，没有重试按钮；草稿 = BOOT；锁定检查 6 项；没有写世界代和图纸；弹框可以关闭 |
| D02 | 44 | **准备 3。** 存档就绪；草稿 = BOOT。**拖动 7。** 按住加拖动进入 MOVE_PREVIEW；拖到 C7 的预览合法；G1 只在草稿中移到 C7；草稿视图 G1 在 C7，主地图仍在 C3；世界不变；关闭按钮变为「取消并关闭（丢弃未保存的草稿）」；拖到 N1 上松开：草稿不变，提示「未移动，留在原位」。**R 2。** 移动中按 R，预览旋转；原位松开，C1 在草稿中变为 r1。**建造 5。** 草稿菜单 C1 进入草稿 BUILD；主地图输入不参与；左键在 J10 放下 C1，模式保持；同一格再放被拒；Esc 结束建造，弹框仍在。**移除 3。** 单击选中新的 C1（槽位 9）；Delete 从草稿移除；IDLE 下 Esc 不关弹框。**世界 1。** 草稿编辑没有改世界。**Esc 2。** 名称框有焦点时 Esc 不关弹框，名称不变；没有焦点控件时（由主场景转给弹框）Esc 不关弹框。**保存 5。** 写出图纸「S5 草稿一」第 1 代，提示游戏未改变；恰好一个已提交文件；存的就是草稿（规范化）；列表有它，按钮变为「保存到当前图纸」；没有写世界代。**载入 7。** 草稿再次有未保存的编辑；选中图纸后「载入」可用；载入前先确认；Esc 只关确认框，草稿保留；确认后图纸载入草稿，提示未应用；载入没有写世界；载入的草稿等于保存的编辑。**保存后取消 2。** 关闭后图纸仍在；重开时草稿 = BOOT（不是图纸），列表仍有它。**保存失败 4。** 注入写故障后另存：提示「图纸未保存…草稿保留」，草稿和未保存标记保留；没有新的已提交文件；列表仍为 1 份；关闭按钮写明丢弃。**纯取消 2。** 关闭后图纸文件（含 pending）不变；重开时未保存的草稿已丢弃。**收尾 1。** D02 没有写世界代，世界不变 |
| 窗口适配 | 23 | 1280×720、1920×1080 各 × 100 / 125 / 150 %，每档 3 项：弹框和所有草稿控件都在窗口内；草稿视图不小于 200×200；每台草稿设备平移后都能到达。另有 4 档检查「打开时全部在视图内」（1920×1080 三档、1280×720@100 %）。加上预设存档 1 项。草稿视图尺寸记在 `metrics`：1280×720 为 768×597 / 647×581 / 528×563，1920×1080 为 1408×957 / 1287×941 / 1168×923 |
| 阶段完整性 | 1 | 5 个阶段都跑到末尾。脚本错误会中止所在阶段，但不会留下失败项，所以单独核对 |

**prepare 之前对 runner 的两处补强。** 正式运行前，在临时副本上试跑过反例（不在本目录，不是证据），暴露了 runner 的两个缺口：
- l3（Esc 关闭弹框）没有被检出：当时没有 Esc 能到达 `key_input` 的用例，因为草稿视图有焦点时会自己处理 Esc。为此在 D02 加了「Esc 2」两项。
- l9 使列表为空，runner 在空列表上调用 `select(0)`，引擎报了一行索引错误。为此加了 `item_count > 0` 的保护：空列表只让检查失败，不再触发引擎错误。

补强后 runner 为 141 项。本目录的所有运行都用补强后的版本。

## 3. 反例对照（`mutant <name>`）

**做法与 S3 / S4 相同。**
- 每个反例只对当前叠加的 layout_dialog.gd 或 formal_main.gd 做一处文本替换。
- 替换锚点在文件中只出现一次。`anchors` 模式在任何引擎运行前核对了全部 12 个锚点；每个反例运行时，在创建任何目录之前再核对一次。
- 改后的文件保存在 `drivers/mutants/<文件名>-<反例名>.gd`，替换的原文和新文记录在 `mutant-*-mutation.json`。
- 默认运行 UI runner（ft07ui）。
- 通过条件：runner 退出 1，failures > 0，没有解析错误或脚本错误。
- 运行后恢复叠加副本，再核对完整性，结果都是 unchanged。12 个反例的 stderr 都为空。

所有反例都只在叠加 v1 上跑过一次，没有重跑。

| 反例 | 文件 | 改动 | 失败项 / 检查项 | 代表性失败项 |
|---|---|---|---|---|
| l1-edit-outside-ready | ld | `can_edit` 不看状态 | 12 / 141 | HALTED 时建造模式应立即结束；HALTED 下菜单、保存、名称、移除应禁用；建造模式应被拒 |
| l2-build-kept-on-halt | ld | 状态变化时不关确认框、不结束输入 | 2 / 141 | HALTED 时建造模式应立即结束；建造模式应被拒 |
| l3-esc-closes | ld | 确认框未开时 Esc 关闭弹框 | 5 / 141 | 没有焦点控件时 Esc 不应关弹框。之后的步骤因弹框已关而连带失败：草稿未再变脏、载入前没有确认 |
| l4-initial-not-normalised | ld | 初值不规范化（用世界设备的顺序） | 10 / 141 | 草稿初值应为规范化的当前布局；t=3 时草稿不变；草稿经故障和重试不变 |
| l5-load-no-confirm | ld | 有未保存编辑时载入不确认 | 2 / 141 | 载入前应先确认；Esc 只关确认框，草稿保留 |
| l6-load-keeps-dirty | ld | 载入后仍标为未保存 | 1 / 141 | 确认后图纸载入草稿，未应用（应不再是未保存） |
| l7-failed-save-clears-dirty | ld | 保存失败也清掉未保存标记 | 2 / 141 | 保存失败应提示未保存、草稿保留；关闭按钮应写明丢弃 |
| l8-close-autosaves | ld | 关闭时把未保存的草稿存成图纸 | 1 / 141 | 纯取消后图纸文件应不变 |
| l9-move-unchecked | ld | 草稿移动不检查合法性 | 19 / 141 | 拖到 N1 上应不变并提示原因；R 旋转的预览和结果。后续步骤因草稿已非法而连带失败 |
| l10-build-unchecked | ld | 草稿建造不检查合法性 | 5 / 141 | 已占用的格上放置应被拒；单击应选中新的 C1（槽位 9）；Delete 应移除它 |
| f1-no-status-on-refresh | fm | `_refresh` 末尾不调用 `refresh_status` | 9 / 141 | t 不变时弹框状态应在同一帧改变；HALTED 时应显示重试和停机条；建造模式应立即结束 |
| f2-keys-not-routed | fm | 弹框开着时不把按键交给弹框 | 4 / 141 | Delete 应从草稿移除；之后草稿未再变脏、载入前没有确认（连带） |

（ld = layout_dialog.gd，fm = formal_main.gd。）

## 4. 运行清单

### 4.1 输入

- 快照 `source/` 取自 HEAD 2c525a4 的已跟踪文件，范围是 `project.godot`、`formal_main.tscn`、`src/formal`、`content`、`assets/formal`、`tests/formal`，共 492 个文件，清单见 `fixed-input.json`。
- 只叠加下面 3 个文件。其余 77 个 `src/formal` / `tests/formal` / `content` 已跟踪文件逐字节等于 HEAD（准备时断言）。
- 叠加副本在 `drivers/under-test-v1/`。只有 v1 这一版，没有 reoverlay。

| 文件 | HEAD sha256 | 叠加 v1 sha256 |
|---|---|---|
| `src/formal/ui/layout_dialog.gd` | 新文件 | `a98e9582839406c3…` |
| `src/formal/formal_main.gd` | `c0d9c52ad8a44b19…` | `3ed53c32e94be98f…` |
| `tests/formal/ft07_ui_runner.gd` | 新文件 | `15ebba6f8b1325bd…` |

完整 sha 见 `fixed-input.json` 和各 `*-argv.json` 的 `overlay_sha256`。

- **纹理缓存。** prepare 按 `*.svg.import` 和 `*.png.import` 绑定了 205 项（SVG 203、PNG 2），都按 `.md5` 的 `source_md5` 与快照中的源文件核对。205 项都取自工作树的 `.godot/imported`（批 C 后已经重新导入）；新加的批 C 来源这次没有用到。见 `import-cache-binding.json`。

### 4.2 结果

所有 25 个标签都用同一份驱动 `1e0a12dd…`（§4.5）。

| 标签 | runner | 结果 | 检查 / 失败 | 用时 s |
|---|---|---|---|---|
| parse-ft07ui | ft07_ui_runner `--check-only` | PASS | — | 0.9 |
| ft07ui-v1 | ft07_ui_runner | PASS | 141 / 0 | 2.5 |
| 12 个反例 | ft07_ui_runner | 全部 DETECTED | 见 §3 | — |
| reg-ft03ui-base | ft03_ui_runner，formal_main.gd 为 HEAD 版（`base` 模式） | PASS（只有声明过的既有失败） | 199 / 1 | 2.3 |
| reg-ft03ui | ft03_ui_runner | PASS（只有声明过的既有失败） | 199 / 1 | 2.3 |
| reg-ft07b | ft07_store_runner | PASS | 720 / 0 | 3.6 |
| reg-ft07s | ft07_session_runner | PASS | 266 / 0 | 1.9 |
| reg-ft07 | ft07_model_runner（`--cases=a01-cases-v1.json`，sha `e50308151c488107…`，与 S3 / S4 相同） | PASS | 205 / 0 | 1.8 |
| reg-ft04s | ft04_session_runner | PASS | 176 / 0 | 22.9 |
| reg-ft03m | ft03_model_runner | PASS | 397 / 0 | 24.1 |
| reg-m1 | m1_runner | PASS | 754 / 0 | 10.2 |
| reg-m1fb | m1_feedback_runner | PASS | 71 / 0 | 3.5 |
| reg-ft05 | ft05_runner | PASS | 2629 / 0 | 129.0 |
| reg-ft04m | ft04_model_runner | PASS | 258 / 0 | 16.3 |

- reg-ft03m 的 stderr 有一行预先声明的允许错误：`ERROR: Parse JSON failed. Error at line 0: Expected 'true', 'false', or 'null', got 'not'`。它来自 t09 故意喂入的非 JSON 存档，与 S3 / S4 和 ft05/run-20261017T033948Z-ir03 的声明相同。驱动只对 ft03m 放行这一行。
- 其余标签的 stderr 都为空。
- 选这些回归的理由：本批改了 formal_main.gd，它是 FT-03 UI、FT-04 会话、M1 和 FT-05 的界面入口；FT-07 S1–S4 的 runner 与新代码同在一个快照里，一并再跑一次。S9 仍按检查单在最终版本上做一次。

### 4.3 ft03ui 的既有失败与 `base` 模式

**失败的一项在 HEAD 上就失败，与本批无关。**

- **失败项。** 「FT-04 R2 UI catch-up done: ready, t=203, report notice」。
  - `tests/formal/ft03_ui_runner.gd:840` 要求补算完成后的 notice 以「离线补算 200 秒」开头。
  - 自 6a6f80c（M1「补齐经营实绩及离线结果」）起，`formal_main.gd:129` 写的是「离线经营结果已保存：有效 %d 秒，…」。
  - 同组的状态和 t=203 都对，只是文字的期望过时。其余 198 项都通过。
- **预先声明。** 驱动在任何运行前就把这一项写进 `KNOWN_FAIL`，只对 ft03ui 有效。ft03ui 通过的条件是：引擎退出 1，并且失败列表恰好等于声明的那一项。多一项、少一项或换一项都判 FAIL。
- **`base` 模式。** 门禁、沙箱和比较与 `run` 相同，但运行期间把快照中 HEAD 已跟踪的叠加文件（只有 formal_main.gd）换回 2c525a4 的字节，运行后恢复叠加副本，再核对完整性。两个新文件留在快照里，HEAD 的代码不引用它们。`reg-ft03ui-base-base.json` 记录了换回的 sha（`c0d9c52a…`）和恢复用的叠加副本（`3ed53c32…`）。
  - `reg-ft03ui-base`（HEAD 版 formal_main）：199 / 1，失败的是同一项。
  - `reg-ft03ui`（S5 版 formal_main）：199 / 1，失败的是同一项。
- **试跑时也一样。** 准备证据前，在 HEAD 的干净副本上直接跑过 ft03_ui_runner，也是 199 / 1，失败的是同一项。那次不在本目录，不是证据。
- **没有修改。** `ft03_ui_runner.gd` 不在 S5 范围，见出入第 12 条。

### 4.4 reg-ft04m 与负载门槛

- **为什么要等。** M-17 检查稠密世界（6 个场、174 台设备）每步平均不超过 4 ms。它是计时项，受主机负载影响。
  - S4 首跑时负载 37–50，M-17 为 4184.2 µs/步，判为 FAIL（S4 出入第 14 条）。
  - 本批 reg-ft05 结束后，负载仍在 50 以上。
- **怎么等。**
  - 门槛与 S4 相同：1 分钟负载 < 20，启动前定好。
  - 批处理脚本从 00:15:57 UTC 起每 30 s 读一次 `vm.loadavg`，共读 22 次。负载从 58.72 降到 19.47（00:26:28 UTC）后，启动 reg-ft04m。
  - 等待日志原样复制为 `ft04m-load-wait.log`。末尾两行 `M-17` 是脚本 grep 的残留，没有数值。
- **结果。**
  - 258 / 0 PASS，用时 16.3 s，stderr 为空。
  - M-17 为 1718.5 µs/步，自举阶段为 97.1 µs/步，见 `reg-ft04m/result.json` 的 `timing`。S4 的 `reg-ft04m-v2` 为 3361.2 µs/步。
- **门禁记录的负载（1 / 5 / 15 分钟）。**
  - 运行前 19.47 / 27.13 / 27.87，见 `reg-ft04m-process-gate.json`；
  - 运行后 17.59 / 26.21 / 27.52，见 `after-reg-ft04m-process-gate.json`。
- **没有改动。** 驱动、快照和参数与其他标签相同。只跑了这一次，没有重跑，也没有换标签。

### 4.5 驱动版本

- `drivers/ft07_run.py` 只有一版：`1e0a12dd4caa871773ee36f875047d7a15b0a02caa3c05abf9fa3c889afa2316`。
  - 写于 prepare 之前（00:07:28 UTC），之后没有修改。
  - 25 个 `*-argv.json` 的 `wrapper_sha256` 都是这个值。
- 它由 S4 的驱动 `c9a612b1…` 改来，差别如下：
  - runner 表加了 `ft07ui` 和 `ft03ui`。这两个和 `ft07b` 一样只接收 `--scratch` 和 `--out`。
  - 新增 `KNOWN_FAIL`（§4.3）：只对 ft03ui，失败列表必须恰好等于声明的那一项。
  - 新增 `base` 模式（§4.3）。
  - `OVERLAYS` 换成本批的 3 个文件；叠加时先建父目录（`src/formal/ui` 下是新文件）。
  - `MUTANTS` 换成本批的 12 个，反例默认运行 ft07ui。
  - 缓存来源加了批 C 的 `source-after/.godot/imported`（这次没有用到，§4.1）。
  - `*-input-integrity.json` 记录从哪个叠加副本恢复，`*-result.json` 记录模式。
  - 签发、运行、门禁、比较和判定的其余逻辑没有变化。
- `drivers/launch_guard.py` 的 sha 为 `9c969b4d…`，与 S3 / S4 相同，取自 3dc7983，未改。

## 5. 隔离与完整性

- **沙箱。** 每次引擎运行都经 `sandbox-exec -f home-and-default-protection.sb`，规则说明见 `isolation.json`：
  - 子进程不能读写 HOME，只有两个例外：本运行目录，以及只读的固定引擎 app。
  - 快照内只有 `.godot` 可写。
  - 两个默认存档根（`EnergyFactoryFormalF1`、`EnergyFactoryP4`）不可写。
- **HOME canary。** 自有标记文件 `../run-20261018T000559Z-s5-home-canary/own-marker.txt`（内容为 `FT07 S5 self-owned HOME boundary canary`）。在沙箱内读、写都被拒绝，结果为 `['r','w']`，见 `home-canary.json`。
- **进程门禁。** prepare、cases 各 1 份，25 次引擎运行前后各 1 份，共 52 份 `*-process-gate.json`，全部为 `clear: true`，没有其他 Godot 实例或游戏实例。门禁也记录了负载和占用 CPU 最多的进程。门禁本身不按负载拦截，reg-ft04m 的负载门槛由批处理脚本在启动前判断（§4.4）。
- **默认根。** 25 次运行前后，默认根的元数据（mode / size / mtime / inode / nlink）全部相同。只比元数据，不读内容。见 `*-default-comparison.json`。
- **输入完整性。** 25 次运行后，快照输入都与 `fixed-input.json` 一致，见 `*-input-integrity.json`。12 个反例和 `reg-ft03ui-base` 的叠加副本都已还原并重新核对。
- **未提交的内容：**
  - `source/` 快照（11 MB）；
  - 各标签下的 `scratch/` 存档（1131 个文件）；
  - `screens/`（本批为空）；
  - `drivers/__pycache__`。

## 6. 复现

在工作树根目录执行。路径含空格，必须加引号。

```bash
E="docs/verification/evidence/ft07/run-20261018T000559Z-s5"
python3 "$E/drivers/ft07_run.py" prepare            # 快照 + 叠加 v1 + 纹理缓存 + 沙箱 + canary，不启动引擎
python3 "$E/drivers/ft07_run.py" cases              # A01 参考用例（默认种子 20261017），只供 reg-ft07 使用
python3 "$E/drivers/ft07_run.py" anchors            # 12 个锚点各出现一次；不启动引擎，不写文件
python3 "$E/drivers/ft07_run.py" parse ft07ui
python3 "$E/drivers/ft07_run.py" run ft07ui-v1 ft07ui
python3 "$E/drivers/ft07_run.py" mutant l1-edit-outside-ready   # 同理：§3 表中其余 11 个
python3 "$E/drivers/ft07_run.py" base reg-ft03ui-base ft03ui    # formal_main.gd 换回 HEAD 版
python3 "$E/drivers/ft07_run.py" run reg-ft03ui ft03ui
python3 "$E/drivers/ft07_run.py" run reg-ft07b ft07b            # 同理：ft07s
python3 "$E/drivers/ft07_run.py" run reg-ft07 ft07 "--cases=$(pwd)/$E/a01-cases-v1.json"
python3 "$E/drivers/ft07_run.py" run reg-ft04s ft04s            # 同理：ft03m、m1、m1fb、ft05
python3 "$E/drivers/ft07_run.py" run reg-ft04m ft04m            # 等 1 分钟负载 < 20 后
```

- **本目录的实际次序：**
  1. prepare → cases → anchors → parse-ft07ui → ft07ui-v1；
  2. 12 个反例（l1…l10、f1、f2）；
  3. reg-ft03ui-base → reg-ft03ui → reg-ft07b → reg-ft07s → reg-ft07；
  4. reg-ft04s → reg-ft03m → reg-m1 → reg-m1fb → reg-ft05；
  5. 等负载降下来 → reg-ft04m。

  第一次引擎运行（parse）在 00:10:53 UTC，最后一次（reg-ft04m）在 00:26:28 UTC。
- **驱动不覆盖已有结果。** 同名标签已存在时直接中止，所以复现要在新目录中进行，或换标签名。驱动按自己所在的位置确定运行目录。
- **快照的来源。** prepare 用 `git archive HEAD`。本目录的快照取自 2c525a4。在本批提交之后的 HEAD 上重做时，快照里已经包含这 3 个文件，输入与本目录不同。要逐字节复现，需先检出 2c525a4，再按 `fixed-input.json` 中的叠加 sha 放入 `drivers/under-test-v1/` 的 3 个副本。
- **引擎。** `../energy-factory/.tools/godot-macos/` 下的固定版本 4.7.2-stable，sha256 `c7cccbf8…`。

## 7. 文件

- `README.md`：本文件。
- `SHA256SUMS`：除 `source/` 和它自身之外，所有提交文件的 sha256，格式为 `sha  ./路径`。
- `fixed-input.json`：快照清单、叠加记录、与 HEAD 相等的文件。
- `import-cache-binding.json`：纹理缓存的绑定。
- 隔离：`isolation.json`、`home-and-default-protection.sb`、`home-canary.json`、`default-baseline.json`。
- A01 参考用例：`a01-cases-v1.json`、`a01-cases-v1-meta.json`。
- 门禁：`prepare-process-gate.json`、`cases-v1-process-gate.json`、`after-*-process-gate.json`。
- `ft04m-load-wait.log`：reg-ft04m 启动前的负载等待日志（§4.4），由批处理脚本写出，不是驱动的输出。
- 每个标签的记录：
  - `<label>-{argv,exit,process,process-gate,default-before,default-after,default-comparison,input-integrity,result}.json`；
  - `<label>-stdout.txt`、`<label>-stderr.txt`；
  - 反例另有 `<label>-mutation.json`；`reg-ft03ui-base` 另有 `reg-ft03ui-base-base.json`。
- `<label>/result.json`（runner 自身的输出，parse 标签没有）和 `<label>/save/godot.log`（25 个标签都有）。
- 驱动：
  - `drivers/ft07_run.py`、`drivers/launch_guard.py`；
  - `drivers/under-test-v1/`：3 个叠加副本；
  - `drivers/mutants/`：12 个反例文件。
- 同级目录中的 `../run-20261018T000559Z-s5-home-canary/own-marker.txt`。
