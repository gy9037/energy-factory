# 正式界面 A/B 双布局：只读实现拆解与工作量估算

> ## 2026-10-29 用户决定（覆盖本文的 layout-only 边界）
>
> - **先把 A 全部完成**，不做 A1a 快修；B 后置，等 A 测试构建后再启动。
> - **按效果图实现**：除布局外，新增地图 overlay——设备圆形节点、名称/状态标签、电力连线、“未接通”标记；由真实设备数据驱动，不硬编码效果图位置/数值。
> - **新增“全场/适应场地”缩放档**：保证 1280×720 与 1920×1080 都能看到当前场地的完整边界；保留 75/100/125/150 档。效果图里的地图节点画法不再是“不实现”的差异，纳入 A。
> - 因此 A 的工作量在原 52–82h 上预计上浮约 10–20h（overlay＋全场缩放＋测试），以 A0/A1 实测为准；B 仍为 +30–48h。
> - 其余 D1–D11 按本文推荐值锁定；A/B 切换仍后置到 B，A 阶段只做 A。

- 日期：2026-10-29
- 角色：UI 技术负责人（子代理，只读拆解）
- 依据版本：`P = product/energy-factory-art-p2-r2`，分支 `fix/export-include-ui-svg` @ `3efd9d9f`（基于 accepted-limited `ba0d867c`）。工作树中 `src/`/`tests/` 只有 `.uid` 和 `__pycache__` 未跟踪文件，没有产品改动。
- 输入：`research/2026-10-29-ui-layout-mockups/`（README、mockup.html、4 张 PNG）；`P/src/formal/formal_main.gd`（2383 行）、`P/src/formal/ui/*.gd`、`P/tests/formal/*`；`onboarding/current-stage.md`；`decisions/2026-10-22-u2-settings-session-only.md`。
- 边界：**只读**。没有改 P，没有跑 Godot，没有 push/merge。本文只是计划和估算，**没有实现，也没有验收**。
- 标记：**[已验证]** = 读源码/文件得到的事实（带行号）；**[推断]** = 由事实推出、还没运行验证；**[估算]** = 工作量判断。

---

## 0. 结论

1. **两个都保留不会让工作量翻倍。** 做法是“一套组件实例 + 一个纯函数布局表 + 两种摆放方式”。业务接线、`h_*` 地图宿主、弹窗仲裁、帮助锚点、教程逻辑都只写一次。**[估算]** A 单独做（含测试）约 **52–82 小时**；B 在 A 之上增加约 **30–48 小时**，大约是 A 的 **55–60%**。如果做成两套独立 UI，按 2×A 计约 104–164 小时，而且以后每次 UI 改动都要做两遍、测两遍。
2. **节点路径耦合比想象中低，但几何假设耦合比较高。** **[已验证]** 测试里只有 9 处用硬路径（`Root/TopBar` 1 处、`Root/Body` 1 处、`Root/StatusBar` 7 处，分布在 5 个文件）；绝大多数测试通过宿主成员变量访问（`fm.menu / fm.panel / fm.view / fm.tutorial_card / fm.completion_bar / fm.notice_label …`）。真正会被布局改动影响的是几何/状态断言，例如“初始缩放 100%”“建造菜单在地图左边”“菜单宽 ≥250*s”“toast 在状态栏上方”“卡片始终可见”。
3. **A 先做的推荐顺序**：A0 基线（只动测试）→ A1 外壳 + 默认概览 + 75% + 建造面板收起 + 左下卡片/右上 toast → A2 建造态/选中态/1920/125–150 适配，**完成后出第一个给用户的测试构建** → B1 B 外壳 + 指挥栏 + 滑出详情 + 会话内切换 → B2 底部建造面板 + 尺寸适配 + B 子矩阵，再出第二个测试构建（默认仍为 A）。跨启动记住布局单独做 P 片，**它和 U2=A（设置仅会话、不写设置文件）冲突，需要先由用户/PM 决定**。
4. **开工前需要用户/PM 拍板 11 项**（§8），其中 4 项会直接改变实现范围：离线 ≥60 秒结果卡是否还自动弹出（D1）、A/B 切换入口放在哪（D2，和现有“布局…”草稿同名）、保存故障/只读条是否作为“无全宽横条”的例外（D3）、1280@150% 建造态的宽度不够时怎么处理（D6）。
5. **需要提前告诉用户的预期差**：**[已验证/推断]** ① 效果图里地图上的圆形节点、虚线连接和标签不是现在 FieldView 的画法。layout-only 片不会改地图渲染，地图仍是现有 v005/B04 美术。② 1280×720 的 A 布局在 75% 下**放不下完整的 F01 场地**（16×12 格 = 1152×648 px，地图区约 886×602），只能完整显示 8×8 的初始地块；1920 下能放下 F01，F02–F06 在两种尺寸下都放不下。

---

## 1. 现状拆解

### 1.1 当前节点树 **[已验证 `formal_main.gd:507-828`]**

```
FormalMain (Control, formal_main.tscn，全屏)
├─ ColorRect (bg)
├─ Root (VBoxContainer, separation 0)
│  ├─ TopBar (PanelContainer → HFlowContainer，可换行)
│  │   标题 / Coins / 可建格 / RP / 已研究 / OperatingTime / Priority(Button) / Research(MenuButton)
│  │   / Expansions(HBox: Exp_F01-E1…) / NewRound / SaveState / RecoveryHistory / AutoMaintenance
│  │   / FieldGeneration / Layout("布局…"=布局草稿)
│  ├─ OperatingFeedback (Label，两行本场实绩)
│  ├─ InformationNavigation (HFlow: Information_region/operations/research/devices，focus_key map/page/*)
│  ├─ HaltBar (全宽，保存故障 + Retry)
│  ├─ ReadOnlyBar (全宽，只读 + Takeover)
│  ├─ Body (HBoxContainer)
│  │   ├─ BuildMenu (build_menu.gd，常驻，宽 = required_width ≥ 250*s)
│  │   ├─ FieldView (EXPAND_FILL)
│  │   └─ SelectionPanel (selection_panel.gd，最小宽 250*s，默认显示“未选中”帮助)
│  ├─ Blocked (CenterContainer，无世界时替代 Body)
│  ├─ TutorialEntry (全宽卡片：文字 + TutorialStart/TutorialSkip)
│  ├─ CompletionToast (全宽：两个图标 + CompletionText + CompletionClose)
│  └─ StatusBar (Hover / Notice / Tutorial / Help / Settings / NotificationHistory)
└─ 覆盖层（FormalMain 直接子节点，按 add 顺序决定 z 序和 _top_modal 仲裁）
   LayoutDialog / ExpansionDialog / ConfirmDialog / NotificationHistoryPanel / TutorialPanel
   / RecoveryResults / InformationPages / HelpPanel / SettingsPanel
```

### 1.2 状态与尺寸逻辑分布 **[已验证]**

| 关注点 | 位置 | 现状 |
|---|---|---|
| 显示/隐藏总控 | `_refresh()` 901–971 | `body/blocked/halt/ro/按钮` 可见性、文案、禁用状态都在这里 |
| 教程卡 | `_refresh_tutorial()` 1614–1626 | `tutorial_card.visible = ready ∧ F01 ∧ 未 legacy ∧ 未关闭 ∧ 未排队 ∧ 未引导 ∧ 无完成/跳过/看过帮助` |
| 完成 toast | `_completion_notice()` 228–237，`_refresh_completions()` 271 | 只在 ready/bankrupt/readonly 且没有弹窗时取队列 |
| 离线结果 | `_process()` 207–217 | 有效 ≥60 秒**自动打开** RecoveryResults 弹窗；notice 行写摘要（对应 FT-02 §688“≥60 s 弹收益卡”） |
| 命令结果 | `notice` → `notice_label` | 唯一的命令结果通道（测试引用 36 次 / 7 个文件） |
| 默认右侧 | `_fill_panel()` 1152 | 未选中时显示“未选中 + 操作提示”空白页 |
| UI 缩放 | `set_ui_scale()` 453–467 | `Theme.default_font_size = 16*s`；`panel.custom_minimum_size = 250*s`；菜单宽度自行测量 |
| 初始缩放 | `field_view.gd:542-557 _place_initial` | `basis.zi = 1`（100%），以初始地块（zone "0"）居中；`grid_basis.gd:8` ZOOMS=[75,100,125,150] |
| 场地切换时保留视口 | `information_shell.gd:361-369` | 每个场地各自记住 `origin/zi` |
| 菜单宽度 | `build_menu.gd:37-71` | 100% 时 250*s；125/150 时按最长文字实测，**可能大于 250*s** |
| 建造态 | `building_kind()` 895，`menu.refresh(..., building)` | 建造模式下菜单出现“结束建造” |
| 键盘 | `_input` 2180 / `_unhandled_key_input` 2226 | Tab 环 = 地图 + 4 个 information_buttons；菜单/工具按钮 FOCUS_NONE |
| 设置 | `settings_panel.gd`，`boot()` 377 | 仅本会话（U2=A）；CLI 支持 `--ui-scale=` 和 `--theme=` |

### 1.3 与 A 效果图的差距

| A 区域（1280 / 1920） | 现状对应 | 判定 |
|---|---|---|
| 顶栏 56/64：品牌、天/时间、金币/RP/E/s/科技 chip，右侧存档小字 + 铃铛/帮助/设置 | TopBar 是 HFlow，混了 14 个控件，会换行 | **重构**：只保留 chip 和右侧图标；其他按钮迁走（见 §1.4）。`top_coins/top_rp/top_save/operating_time` 这些 Label 实例**复用** |
| 左导航 64/72：总览/建造/设备/研究/区域/成就 + 教程/设置 | InformationNavigation（横排 4 个）+ 状态栏按钮 | **新增** NavRail；`information_buttons` 指向新按钮，并保持 `focus_key map/page/*` 不变 |
| 建造面板 0/208（1920 下 0/240），默认收起 | BuildMenu 常驻，≥250*s | **复用实例**，新增收起/展开；A2 改成两行卡片才能塞进 208 |
| 中央地图 + 浮层（场地 chip、缩放 −/75%/+、布局、本场目标卡、左下教程卡、右上 toast） | FieldView 本体可复用；没有任何浮层 | **新增** MapStack 浮层层；FieldView **复用**（只增加初始缩放参数） |
| 右侧 300/340：默认“本场概览”（全链状态、能量流 5 段、设备列表、进度），建造态显示建造详情，选中态 320/360 显示设备详情 | SelectionPanel，默认是“未选中”空白 | **新增** OverviewPanel（只读投影）；SelectionPanel **复用**，负责建造/选中/移动 |
| 底部 40/44 状态条：全链状态 / 本场实绩 / 提示 / 日志·帮助·设置 | StatusBar：Hover + Notice + 4 个按钮；OperatingFeedback 是独立两行 | **重排**：`hover_label/notice_label` 实例必须保留并保持可见 |
| “无全宽横条” | HaltBar/ReadOnlyBar/TutorialEntry/CompletionToast 都是全宽 | 教程卡/toast **改为浮层**；Halt/RO 需要决策（D3） |

### 1.4 顶栏现有控件迁移建议（每个都要在 A 和 B 里**可见且可点**，不能留只给测试用的隐藏节点）

| 控件（成员变量） | 测试引用 | A 中的位置建议 | B 中的位置建议 |
|---|---|---|---|
| `prio_btn` / `auto_btn` / `field_gen_btn` | 6 / 0 / 0 | 概览面板“运营”段 | 详情滑出面板的概览页或运营页 |
| `research_btn`（MenuButton） | 3 | 概览“研究”行（或左导航“研究”进信息页） | 指挥栏“研究” |
| `exp_box` / `Exp_*` | 5（ft03 用 `get_node("Exp_F01-E1")`） | 概览“扩建”段（节点名保持不变） | 同一实例，跟随概览 |
| `round_btn`（结束本轮/新一轮，危险操作） | 1 | 概览底部或“更多”区，D4 决定 | 同左 |
| `layout_btn`（布局草稿） | 25 | 地图工具“布局” | 同一实例 |
| `recovery_btn`（离线结果…） | — | toast 里的“查看离线报告”和铃铛菜单 | 同左 |
| `history_btn` / `tutorial_btn` / `help_btn` / `settings_btn` | 若干 | 铃铛/导航/顶栏右侧图标；成员变量只保留一个实例，其他入口是调用同一函数的辅助按钮 | 同左 |
| `operating_feedback` | 0（fm.* 无引用） | 拆成状态条摘要 + 概览“本场实绩” | 指挥栏右侧摘要 |

---

## 2. 共享组件与两个布局壳

### 2.1 原则

- **一份组件实例。** 切换布局时只**改变父节点**（reparent）和矩形，不复制实例。这样信号、成员变量、`_cover_focus`/`_help_source` 引用、`_top_modal()` 仲裁都只有一份。
- **布局数据是纯函数。** 新增 `ui/layout_spec.gd`：`rects(layout: "A"|"B", viewport: Vector2i, ui_scale: float, state: "default"|"build"|"selected") -> Dictionary`。它把 README 的尺寸表（56/64、64/72、0/208/240、300/320/340/360、40/44、安全边 14/18；B 的 48/56、96/108）变成像素矩形。壳只负责套用这些矩形，测试直接拿同一张表做断言，不在测试里重复写数字。
- **业务归属不动。** `formal_main.gd` 继续负责 session、命令、`h_*`、弹窗、帮助锚点、教程动作；壳和浮层只做摆放和可见性。
- **“提供”和“显示”分开**（教程卡和 toast 用）：`_tutorial_offered()` 和 `toast_pending` 是逻辑状态；最终显示 = 逻辑状态 ∧ 布局上下文允许（不在建造/选中态，或 B 的底部建造面板没打开）。

### 2.2 结构（文字图）

```
FormalMain (formal_main.gd：业务/宿主/弹窗，不变)
├─ Bg
├─ Root (VBoxContainer，两种布局都保留)          ← 保住 "Root/TopBar|Body|StatusBar" 三条路径
│  ├─ TopBar   [共享：品牌 + ResourceChips + 存档小字 + 铃铛/帮助/设置]
│  ├─ Body     (Control，由 LayoutShell 按 LayoutSpec 摆放子节点)
│  │   ├─ NavRail      [共享 nav_rail.gd；A=64/72 带文字，B=浮动 42/54 只有图标 + tooltip]
│  │   ├─ BuildMenu    [共享 build_menu.gd；A=左侧抽屉，B=底部面板（横向变体）]
│  │   ├─ MapStack
│  │   │   ├─ FieldView              [共享，不改渲染]
│  │   │   └─ MapOverlay (MOUSE_FILTER_IGNORE 容器)
│  │   │       ├─ FieldTabs / MapTools(−/75%/+/布局) / ObjectiveCard
│  │   │       ├─ AlertBanner  ← halt_bar / ro_bar 迁到这里（D3）
│  │   │       ├─ TutorialDock ← tutorial_card（实例与名字不变）
│  │   │       └─ ToastStack   ← completion_bar + 离线 toast（+ 可选的系统提示）
│  │   ├─ Inspector    [共享 inspector 容器：OverviewPanel | SelectionPanel 两种模式]
│  │   │               A=右侧固定栏；B=右侧滑出，只在选中时出现
│  │   └─ Blocked      (无世界时替代 Body 内容，语义不变)
│  └─ StatusBar [共享节点；A=40/44 状态条，B=96/108 指挥栏（建造/运营/研究/设备 + 目标 + notice 行）]
└─ 覆盖层（不变，仍挂在 FormalMain 下，z 序和仲裁不变）
```

新增文件（都在 `src/formal/ui/`）：`layout_spec.gd`（纯函数）、`layout_shell.gd`（套用矩形、reparent、状态切换）、`nav_rail.gd`、`overview_panel.gd`（只读：全链状态/能量流用 `Feedback.reasons/network/summary` 和已发布的 `session.last_step`，设备列表读 `world.devices`，进度读 `tutorial_view/saved_history`，**不新增计算**）、`map_overlay.gd`（场地 chip、缩放工具、目标卡、TutorialDock、ToastStack、AlertBanner）、`command_bar.gd`（B 专用的 StatusBar 内容，B1 才加）。

### 2.3 避免复制两套的具体约束

- 不允许出现 `if layout == "B"` 散落在 `formal_main.gd` 各处。布局分支只能出现在 `layout_spec.gd` 和 `layout_shell.gd`，组件里最多有一个“紧凑/横向”变体开关（BuildMenu 横向、NavRail 只显示图标）。
- `information_buttons`、`help_btn` 等成员变量只指向一个实例；多个入口通过调用同一个 `_open_*` 函数实现。
- `_map_focus_ring()` 只跟着 NavRail 走，A 和 B 的焦点顺序一致。

---

## 3. 实现切片

> 每片都是独立分支，基于 `3efd9d9f` 叠加（`feature/ui-layout-a0|a1|a2|b1|b2`），走 Issue → 分支 → 验证 → PM → 统筹流程，不合 main。每片都要满足：`src/formal/{model,session,save,content}`、五个 JSON、存档 schema、导出配置 **0 diff**（用 path-filter 的 `git diff --stat` 证明）。

### A0 基线（只动测试，约 3–5 小时 [估算]）
- 在 `3efd9d9f` 上跑现有 UI runner 和 12 档矩阵，保存基线结果和截图（后面区分“布局改了”和“功能坏了”时要对照它）。
- 新增测试辅助函数 `ui_part(name)`（测试侧），把 9 处硬路径改成通过它访问。可选：宿主提供 `func ui_part(n)` 只读访问器，只算一行产品改动，如果要严格 test-only 就放到 A1。
- 新增 `tests/formal/ft10_layout_spec_runner.gd` 的骨架（纯函数表测试，A1 再填内容）。

### A1 外壳 + 默认概览 + 75% + 建造面板收起 + 卡片/toast（约 22–32 小时，含测试 [估算]）
产品改动：
- `formal_main.gd`：重写 `_build_ui()`（507–828），Root 下改为 TopBar/Body/StatusBar；迁移顶栏控件（§1.4）；`_refresh()` 增加 `shell.apply_state()`；拆出 `_tutorial_offered()`（1619 行的谓词原样保留）；离线 toast 状态（`_process` 207–217，**按 D1 推荐保留 ≥60 秒自动弹卡**，另外加一个常驻 toast）；`set_ui_scale()` 里 `panel` 宽度改由 LayoutSpec 决定。
- `field_view.gd`：新增 `initial_zoom_index`（默认 1 不变；主地图由宿主设为 0 = 75%），只改 `_place_initial` 中的 `basis.zi = 1`。**布局草稿 `layout_dialog.gd` 的 dview 默认不变（D7）。**
- 新增 `layout_spec.gd`、`layout_shell.gd`（只实现 A）、`nav_rail.gd`、`overview_panel.gd`、`map_overlay.gd`。
- `build_menu.gd`：只加收起/展开（visible 和宽度槽位），**卡片样式留到 A2**。A1 展开时仍是现有列表宽度，作为已知差距写进交付说明。
- `help_panel.gd` / `tutorial_panel.gd`：把“顶栏/左侧菜单/红色故障条/‘离线结果…’/顶部‘重试保存’”改成不依赖布局的说法（需要 PM 审文案）。

测试改动：
- `ft03_ui_runner.gd:369` 初始缩放断言 100% → 75%（主地图）；`:342-348` HUD 最小尺寸在 1280@150 必须仍能放下。
- `ft10_12slot_runner.gd`：`menu_record`（299–327）调用前先展开建造面板；`bar_record` 和 top/body/status 顺序（182–189）保留；卡片断言（493–506）在默认态下保持“可见、在窗口内、不被裁切”。
- `ft06_k4f_runner.gd:393-395, 573-574`“toast 在状态栏上方”在右上 toast 下仍成立，保留，另外加“不与 MapTools/目标卡重叠”。
- `ft10_t1b_runner.gd`：卡片断言（42 处）区分“提供”（`fm._tutorial_offered()`）和“可见”（`is_visible_in_tree()`）；`:392-405` 弹窗下点击无效的断言保留。
- `ft10_ui_notice_runner.gd:114-116` 地图最小 400×300 保留；`ft10_ui_s4_runner.gd` 的消费者覆盖（45/46 设计）要重新核对，新布局不能丢掉任何已登记的消费者。
- `ft10_layout_spec_runner.gd`：A × {1280,1920} × {100,125,150} × default 的矩形表测试。挂载真实 FormalMain 做几何断言：矩形与表一致；浮层之间不重叠；浮层容器不吃地图点击（在 TutorialDock/ToastStack 之外点地图要命中格子）。

### A2 建造态 / 选中态 / 1920 / 125–150（约 14–22 小时，含测试 [估算]）
- `build_menu.gd`：改成两行卡片（名称一行，价格·占格·产能一行），宽度 208/240 × s；分类页签可选，**搜索框推迟（D10）**，因为它会抢地图键盘焦点。`required_width()` 的规则从“≥250*s”改为“卡片宽度预算”。
- `selection_panel.gd`：选中态 320/360 的分区样式（数据 2×2 格、电网连接、动作按钮），文字**仍由宿主 `_fill_panel` 组织**，不改文案来源。
- `layout_spec.gd`：build/selected 状态和 1280@150 规则（D6）。
- 测试：`ft10_art_runner.gd`（菜单宽度/图标断言，约 7 处）和 `ft10_12slot_runner.gd:316-321` 的“≥250*s / 210*s 文字预算”换成新预算；layout runner 补全 build/selected × 2 尺寸 × 3 缩放；完整跑 12 档。
- **完成后出第一个用户测试构建**（macOS，延续 `release/2026-10-29_formal_test` 的流程，同样做导出冒烟和 `m1_package_probe`）。

### B1 B 外壳 + 指挥栏 + 滑出详情 + 会话内切换（约 16–24 小时，含测试 [估算]）
- `layout_spec.gd` 增加 B；`layout_shell.gd` 增加 `arrange_b()`（reparent）；`nav_rail.gd` 增加浮动/只显示图标的变体（tooltip 必填）；新增 `command_bar.gd`；Inspector 只在 `selected != 0` 时滑出（不做动画或用短 tween；`reduced_motion` 还没实现，所以默认不动画）。
- 切换入口：`settings_panel.gd` 增加一行“界面布局：A 工作台 / B 沉浸式（仅本次）”（D2）；`boot()` 增加 `--ui-layout=A|B` 启动参数（和 `--ui-scale` 同样处理，非法值回退 A 并写 notice）。
- 切换规则：先结束建造（`input.end_build()`）；只在地图输入空闲时允许；reparent 后焦点回到地图；FieldView 的 `origin/zi`、选中状态保持不变。
- 测试：layout runner 增加 B default/selected；新增切换不变量用例（见 §5.4）；`ft10_s_runner.gd` 的设置面板焦点环/按钮枚举随新增行更新；NOFILE 断言（320–336）**保持不变**。

### B2 B 底部建造面板 + 尺寸适配 + B 子矩阵（约 14–24 小时，含测试 [估算]）
- `build_menu.gd` 增加横向底部面板变体（卡片高度 52，横向滚动，按钮 FOCUS_NONE 不变）；B 打开底部建造面板时隐藏教程卡。
- 1280/1920 × 100/125/150 调参；B 子矩阵（§5.3）；截图。
- **出第二个测试构建**（A 和 B 都在，默认 A）。

### P 跨启动记住布局（单独一片，约 8–14 小时 + 评审 [估算]，需要先决策 D9）
见 §6。

---

## 4. 默认状态与显示规则

### 4.1 默认值
- 每次启动和每次切换布局后：建造面板**收起**；右侧显示**本场概览**（A）；B 的详情面板默认收起；主地图第一次进入每个场地时是 **75%**，以初始地块居中（之后按 `viewport_by_field` 记住的视口）；布局 = **A**（或 `--ui-layout`）。
- 界面上没有全宽横条：教程在地图左下，toast 在地图右上堆叠，命令结果在状态条（A）或指挥栏（B）的 notice 行。

### 4.2 显示规则表 **[建议，需 PM 确认]**

| 状态 | 教程卡（左下） | 离线 toast / 完成 toast（右上） | notice 行 | 保存故障/只读提示 | 右侧（A） |
|---|---|---|---|---|---|
| 默认（空闲，未选中） | 提供时显示 | 有内容就显示 | 显示 | 一直显示 | 概览 |
| 建造（BUILD，或从 BUILD 进入的 PAN） | **隐藏**（仍是“提供”状态） | **隐藏**（不清除） | 显示 | 一直显示 | 建造详情（SelectionPanel） |
| 选中 / 移动预览 / 键盘移动 | **隐藏** | **隐藏** | 显示 | 一直显示 | 设备详情 |
| 有弹窗在最上层 | 被遮挡，点击无效（现有 t1b 语义） | 同左；完成 toast 仍等弹窗关闭后才取队列（现有 228–231 行） | 显示 | 显示 | 不变 |
| recovering / halted / readonly / bankrupt | 按现有谓词（只有 ready 时提供） | 离线 toast 在恢复完成后出现 | 显示 | halted/readonly 显示，不可关闭 | 概览（只读状态） |
| 无世界（Blocked） | 无 | 无 | — | 跟随现有 blocked 文案 | 无 |

- 回到默认态（Esc 结束建造、取消选中）时，被隐藏的卡片/toast **恢复显示**，不会被当成已关闭。只有 × / 知道了 / 跳过才会关闭。
- 离线：**推荐（D1）** ≥60 秒仍自动弹出 RecoveryResults（FT-02 §688 和 M1-IR 契约不变），关闭后右上保留“离线经营结果已保存 · 查看离线报告 →”toast，直到用户点 ×；<60 秒只出 toast。如果改成“只出 toast”，属于契约变更，会牵动 16 个 runner 中 107 处 `recovery_results.visible`。
- tooltip：所有只有图标的控件（B 导航、顶栏右侧图标、缩放 ±）必须有 `tooltip_text`，同一动作在 A 和 B 中文字一致；地图不用 tooltip，悬停信息仍走状态条的 `hover_label`（B 放进指挥栏）；tooltip 不随状态切换变化。

---

## 5. 测试影响

### 5.1 依赖盘点 **[已验证，grep 计数]**

| 依赖类型 | 实际情况 | 影响 |
|---|---|---|
| 硬节点路径 | `Root/StatusBar` ×7、`Root/TopBar` ×1、`Root/Body` ×1（ft10_12slot、ft06_k4f、ft10_ui_notice、ft03、ft10_ui_s2） | 结构保住这三条路径时为 0；否则改用 `ui_part()` |
| 成员变量 | `recovery_results` 107 处 / 16 个文件、`tutorial_card` 42 / 4、`notice_label` 36 / 7、`completion_bar` 29 / 5、`layout_btn` 25 / 5、`top_save` 21 / 3、`information_buttons` 约 28 / 7 | 实例和变量名不变就不受影响 |
| 节点名 | `TutorialStart/Skip`、`Exp_F01-E*`、`States`、`Problems`、`UIResourceIcon`、overlay `Title` | 名字保持不变 |
| 几何 | `ft10_12slot` 173–189（顶栏/状态条在窗口内、上下顺序）、299–327（菜单在地图左侧、≥250*s、地图 ≥400）、387–409（状态条子控件在条内）；`ft03` 342–369（HUD 最小尺寸、初始 100% 居中）；`ft06_k4f` toast 在状态条上方；`ft10_ui_notice` 地图 ≥400×300 | **A1/A2 需要修改，逐条登记** |
| 缩放 | `ft03:369` 断言 `zi == 1`；`ft07_ui:1875` 草稿初始 100%；`ft10_art:845` 依赖 75% 是最小缩放 | 主地图改 75% 只影响 ft03；草稿保持 100% 时 ft07 不动 |
| 截图数 | `ft10_12slot:74` 要求 ≥12×4；当前受保护 run 是 60 张矩阵 PNG + 75 张既有 | 12 档维度不变；新增截图放进独立 runner 单独计数 |
| 设置/NOFILE | `ft10_s:320-336` 规定设置面板和 formal_main 源码中不得出现 FileAccess/ConfigFile/user:// /.cfg，存档根和默认根里不得有设置文件 | A/B 会话内切换不受影响；P 片必须改这条规则（需要决策） |

### 5.2 防止把“布局改了”误判成“功能失败”
1. **断言分四层**：(a) 业务不变量（world 数据、已保存序号、现金事件、观察 id、教程视图、存档树哈希）在布局片中**禁止修改**，一旦失败就当成真实回归，停下处理；(b) 可达性（在窗口内、可见、不被裁切、中心点击能命中）与布局无关，保留；(c) 几何规格只出现在 layout runner 里，数值来自 `LayoutSpec`；(d) 旧几何假设（菜单在左、toast 在状态条上方、100% 初始）迁移到 (b) 或 (c)。
2. **测试差异台账**：每条被改的断言记录“原断言 → 新断言 → 原因（对应 README 哪条规格/哪个决策）→ 属于哪一层”，交给 PM 逐条核对。
3. **A0 基线对照**：同一 runner 在 `3efd9d9f` 和新分支上的失败集合做差，新增失败必须能在台账里找到对应条目。
4. **产品路径守卫**：model/session/save/content/五个 JSON 必须 0 diff，沿用现有 protection 工具。

### 5.3 矩阵
| 名称 | 维度 | 用例数 | 说明 |
|---|---|---|---|
| LayoutSpec 纯表 | {A,B} × {1280,1920} × {100,125,150} × {default,build,selected} | 36 | 无需挂载，几毫秒；确认地图 ≥400×300、矩形不重叠、和 README 数值一致 |
| 挂载几何 | 同上 36 组 + day/night 各一张 A/B 默认截图 | 36（+4 张夜间截图） | 真实 FormalMain，断言矩形 = 表、可达、点击穿透 |
| 现有 12 档 | A × 2 尺寸 × 3 缩放 × 2 主题 | 12 | 行为不变，只做 §5.1 的迁移 |
| B 子矩阵 | B × 2 尺寸 × {100,150} × day | 4 | 设置/教程卡/帮助锚点/弹窗仲裁/Tab 环 |
| 切换不变量 | A→B→A × {默认, 选中, 建造中, 弹窗开着} | 4 组 | world/seq/存档树不变；不写文件；选中/缩放/origin 保留；建造被结束；焦点回到地图 |
| 回归 | ft03_ui、ft05_s1_ui、ft07_ui、ft06_k4f、ft10_t1b/t2/h/s/art、ft10_ui_s2–s4/notice、m1_package_probe | 全部 | 每片都完整跑一次 |

### 5.4 1280/1920 的风险点 **[推断，算术]**
- 1280@150 A 建造态：导航 96 + 建造面板 312 + 右侧 450 = 858，地图约 422 px，刚好高于 400 的下限；但现在的菜单在 150% 时测量宽度 >375，如果不改成卡片布局就会超出 → D6。
- 1280@100 A 默认：地图区约 916×624（扣掉 30×22 的坐标标尺后约 886×602），F01 在 75% 下是 1152×648，**放不下整个场地**；1920 下约 1508×972，能放下 F01。

---

## 6. 持久化

- **会话内切换（B1 就做）：可行，风险低。** 和现有 ui_scale/theme 一样，放在设置面板 + 启动参数，不写文件，`ft10_s` 的 NOFILE 断言不用改。
- **跨启动记住（P 片）：技术上可行，但和已生效的决定冲突。** `decisions/2026-10-22-u2-settings-session-only.md` 规定 M2 设置**不读也不写**任何设置文件，持久化统一留到 FT-11（含 §7.3-1..8 的分代、损坏、并发、恢复条款）。可选方案：
  1. **推荐**：把“布局偏好”并入 FT-11，与 scale/theme 一起持久化，避免出现“布局记住了、缩放没记住”的不一致。需要用户确认提前 FT-11 或者把它拆小。
  2. 单独一个最小偏好文件（只存 `ui_layout`）：需要修改 U2=A 决策；只能由 `save_root.gd` 统一给出路径（它是唯一允许出现 `user://` 的文件）；读取失败时回退 A；原子写入可复用存档层的写法。但 U2 附带记录的 rename 到 FIFO/socket 目标的风险还没修，需要一起处理或明确豁免。测试上 NOFILE 要从“没有任何设置文件”改成“只允许声明过的这一个文件”。约 8–14 小时 + 评审。
  3. **不推荐**：写进存档 world，会碰存档/schema，违反“不碰存档”。
- 无论选哪种，`--ui-layout=` 启动参数优先级最高，测试和打包冒烟都用它，不依赖持久化。

---

## 7. 工作量 **[估算，单个熟悉代码库的执行者，不含等待时间]**

| 项目 | 产品 | 测试 | 合计 | 说明 |
|---|---|---|---|---|
| A0 基线 | 0 | 3–5 | 3–5 | 只动测试 |
| A1 | 14–20 | 8–12 | 22–32 | 外壳、导航、概览、浮层、控件迁移、75%、文案 |
| A2 | 8–12 | 6–10 | 14–22 | 卡片菜单、选中详情、125/150 和 1920 适配 |
| **A 小计** | 22–32 | 17–27 | **39–59** | |
| PM/统筹返修（按 S1–S4 经验，大多有 1–2 轮） | | | +13–23 | **A 合计约 52–82** |
| B1 | 10–14 | 6–10 | 16–24 | 外壳、指挥栏、滑出面板、切换 |
| B2 | 8–14 | 6–10 | 14–24 | 底部建造面板、B 子矩阵 |
| **B 增量** | 18–28 | 12–20 | **30–48** | 已包含约 1 轮返修；约为 A 的 55–60% |
| P 持久化（可选，等 D9） | 5–8 | 3–6 | 8–14 | 不含决策流程 |

- **为什么不是翻倍**：共享部分（业务接线、OverviewPanel、MapOverlay、SelectionPanel/BuildMenu 卡片化、文案、测试分层、A0 基线、LayoutSpec 框架）在 A 中一次付清，约占 A 的 60–70%。B 只增加摆放方式、指挥栏、两个组件变体、切换逻辑和一个 4 档子矩阵。A 中为 B 做的准备（单实例 + 纯函数布局 + 提供/显示分离）约 4–8 小时，已计入 A。
- **推荐顺序与可交付物**：A0 → A1（可选：给 PM 看的内部预览包，带已知差距）→ A2 → **用户测试构建 #1（只有 A）** → B1 → B2 → **用户测试构建 #2（A+B 可切换，默认 A）** → 视 D9 决定是否做 P。
- 不确定性主要来自：D1/D3/D6 的选择、1280@150 宽度调参、帮助文案评审轮数、12 档受保护 run 的耗时（上次 46 个 job 共 34,462 个检查）。

---

## 8. 风险、未知与待决项

### 8.1 风险
| # | 风险 | 级别 | 应对 |
|---|---|---|---|
| R1 | 几何断言被布局改动牵动（菜单宽度、初始缩放、toast 位置、卡片可见性） | 中 | §5.2 分层 + 台账 + A0 基线 |
| R2 | 1280@150 建造态宽度紧张（约 422 px，菜单实测宽度超 312） | 中高 | A2 改卡片 + D6 |
| R3 | 75% 在 1280 下放不下整个 F01；效果图里的地图节点画法不是现在的渲染 | 中（预期） | 交付前写明；不在 layout-only 片中改地图美术 |
| R4 | 离线改成 toast 可能违反 FT-02 §688 / M1-IR 契约 | 高（如果选 toast-only） | D1 推荐“弹卡 + toast” |
| R5 | “布局”同名：现有“布局…”是布局草稿，A/B 切换如果也叫布局会混淆 | 中 | D2：切换放设置面板，文案用“界面布局” |
| R6 | 浮层容器吃掉地图点击/滚轮 → MapInput 失效 | 中 | 浮层根节点 MOUSE_FILTER_IGNORE；增加点击穿透断言 |
| R7 | 焦点/键盘：Tab 环、`focus_key map/page/*`、帮助锚点 `_navigation_control`；搜索框抢键 | 中 | 导航沿用原 focus_key；推迟搜索 |
| R8 | reparent 时机：在拖动/建造/弹窗中切换 | 中 | 只在输入空闲时切换并先结束建造；切换不变量测试 |
| R9 | 帮助/教程文案提到具体位置（顶栏、左侧菜单、故障条、“离线结果…”），而且有 body exact 断言 | 中 | 改成不依赖布局的文案，PM 审 |
| R10 | 主题/缩放：README 的规格是 100% 下的数值；125/150 时 SVG 皮肤按缩放采样 | 低中 | LayoutSpec 统一乘 s；12 档覆盖 |
| R11 | 新图标（总览/建造/缩放等）属于新资产，需要登记来源、许可和替换节点 | 低中 | 优先复用 ui-remainder-v1 的 46 个设计；新资产另开美术小片 |
| R12 | 导出：新脚本自动包含；新 SVG 走现有 include_filter `*.svg` 和 `ui_art.gd` 导出回退 | 低 | 每个构建都跑导出冒烟和 `m1_package_probe` |
| R13 | 栈风险：本工作叠在未合并的 UI S1–S4 + lane + 修复分支之上，`origin/main` 仍是 P0 | 中 | 只叠加，不合并；每片保留 SHA，等用户批准 |
| R14 | 概览/目标卡的新文案和数值来源（如“全链未接通”、能量流各段、“本场目标”） | 中 | 只读投影已发布的 step/world/tutorial_view；目标卡内容由 PM 定，A1 可以先不做 |

### 8.2 需要用户/PM 决定
| ID | 问题 | 推荐 |
|---|---|---|
| D1 | 离线 ≥60 秒：保留自动结果卡 + toast，还是只用 toast（契约变更） | 保留弹卡 + toast |
| D2 | A/B 切换入口 | 设置面板“界面布局（仅本次）”+ `--ui-layout`；地图工具“布局”继续指向布局草稿 |
| D3 | 保存故障/只读是否作为“无全宽横条”的例外 | 作为地图顶部横幅（只占中央列，不可关闭） |
| D4 | 优先级/自动维护/暂停/扩建/结束本轮迁到哪里 | 放在概览“运营/扩建”段；结束本轮放在概览底部“更多” |
| D5 | 左导航是否增加“运营”（效果图里没有，B 指挥栏有） | 增加 |
| D6 | 1280@150 建造态宽度不够时怎么办 | 建造面板展开时右侧收成窄标签；或者建造面板以浮层方式盖在地图上 |
| D7 | 布局草稿的初始缩放是否也改成 75% | A1 保持 100%，减少 ft07_ui 改动 |
| D8 | 主验收尺寸（README Q5 还没回答） | 1280×720 为主，1920 为副 |
| D9 | 跨启动记忆：并入 FT-11，还是修改 U2=A 单独做一个文件 | 并入 FT-11 |
| D10 | 建造面板的搜索/分类页签 | 搜索推迟；页签在 A2 可选 |
| D11 | 新图标资产 | 先复用现有资产，新图标另开美术片 |

### 8.3 未验证 / 未知
- 本报告中的数字（地图像素、宽度预算）是根据源码常量**算出来的**，没有在 Godot 中实测；`build_menu.required_width()` 在 125/150 下的真实值要在 A0 基线中记录。
- 没有统计 12 档受保护 run 的实际耗时；工作量不含 PM/统筹的排队等待时间。
- 不能宣称：已实现、已验收、M2、FT-10 全量、设置持久化、Windows/native、首次玩家体验。
