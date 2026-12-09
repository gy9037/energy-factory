# 剩余 UI 素材产品接入方案

日期：2026-10-26（Asia/Singapore）  
编制：Codex，产品经理／方案作者；未参与本包素材制作。本文件是下一执行任务的实施输入，不是产品接入验收报告，也不由方案作者替执行者自验关闭。

**建议：在 FT10-art-v2 产品接入交接收口后，由单一 Astra 执行者按四个分片接入，先验证共用九宫格与缩放，再铺开页面。46 个设计逐项如下；不增加玩法、持久设置或保存逻辑。** 素材包已经统筹接受限定，下一任务仍须提交真实 Godot 运行证据，并经 Codex PM 首验、OpenCode 统筹终验。

## 1. 范围、固定输入与开始条件

- `R` = `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`。
- `D` = `R/research/art-ui-remainder-20261024`。
- `P` = `R/product/energy-factory-art-p2-r2`。
- 本方案固定产品基线：`44be722b5d49c08b3fac9e271554699a90cf4228`。读取了用户指定的 10 个消费者；本次逐文件 SHA 与该提交的 Git blob 内容一致。源码行号均指此基线。
- 素材输入：D 的 `mapping.md`、`manifest.json`、`inventory.md`、`HANDOFF.md`；46 设计／92 美术文件，B0=14、B1=11、B2=21。方案编制时独立复算现封存 **273/273 匹配**。附录固定关键输入 SHA。
- 接受依据：[统筹终验](2026-10-26-art-ui-remainder-coordinator-acceptance.md)。素材包接受限定不覆盖 Godot 导入、真实 125%、运行时布局／焦点、Windows、性能或发行权利。manifest 中历史 review_candidate/pending 字段不回写，接受状态以正式任务与终验记录为准。
- inventory 的盘点 HEAD `30b63068`、最终 inputs `11451350` 与本方案 `44be722b` 是不同快照，不能相互冒充；下一任务另建产品导入记录，不修改 D 的历史 inputs。

**编制期间发生的基线变化［已验证］：** P 的 HEAD 推进到 `54e1a3fccfd36be05e26feac5ecd2da67377df70`，相对 `44be722b` 仅改 `tests/formal/ft06_k4f_runner.gd`、`ft10_12slot_runner.gd`、`ft10_art_runner.gd`（截图等待上界／watchdog）。10 个目标消费者及本方案保护文件 SHA 仍与初始快照一致；tracked clean，但存在大量既有未跟踪证据／UID，**不称整个工作树 clean，不清理它们**。本方案继续固定用户指定基线；测试调用须以开工时新 HEAD 的 runner 参数为准。

**结束核对快照（17:15，UTC+08）：** HEAD 又推进到 `a67eb8987e8137db346783411cec8b18749420c7`；相对 `54e1a3fc` 的 2078 个变化路径全部位于 `docs/`，包括前置接入报告／交接／运行证据。本次没有审验这些新增交付，不能据提交存在就宣布前置任务验收通过。再次复算：指定消费者 10/10、核心保护文件 12/12、D 原封存文件 273/273 均与本次开始快照相同，tracked status 仍为空。后续采用哪个最新 HEAD，由 S0 正式固定。

### S0 开工闸口（下一任务执行，不在本次执行）

1. 统筹确认 `tasks/FT10-ART-V2-INTEGRATION-dispatch.md` 对应执行已交接收口；同一产品树无并行写入者。不得把“素材已接受”视为产品前置任务已完成。
2. 固定新的完整 HEAD、工作树状态、引擎版本、系统／字体环境、模型和 OpenCode session；比较新 HEAD 与本方案的消费者 SHA。若只变测试，记录适配；若 UI 结构／状态分支变化，先补映射差异，不照旧行号盲改。
3. 冻结本任务允许修改清单、现有产品美术、五 JSON、模型／schema／save store、已封存旧证据的路径与 SHA。对既有未跟踪文件先登记归属，不删除、不加入本任务提交。现有活跃证据目录待前置任务封存后再冻结，不能边写边宣称 0 diff。
4. 由统筹正式分派新执行任务后实施；本文不新建任务、不分派、不创建分支／commit／PR，不授权外发或发布。

## 2. 消费者与实现边界

下面的简称均为 P 内路径。表中行号用于定位入口，最终以固定 SHA 的内容为准。

| 简称 | 文件／入口 | 已读取的结构与接入约束 |
|---|---|---|
| FM | `src/formal/formal_main.gd`：`set_ui_scale` 437、`_build_ui` 453、`_refresh` 833、`_refresh_save` 908、设置 1949、模态／焦点 2046 起 | TopBarPanel→HFlow；资源原生 Label；HaltBar／ReadOnlyBar／TutorialEntry／CompletionToast；底部 StatusBar。每次缩放重建 Theme，皮肤必须同步重挂；通知和保存图标更新须覆盖逐帧忙碌状态。 |
| SP | `src/formal/ui/settings_panel.gd`：`_ready`、`_fit` 135、`open/refresh` | 会话缩放／主题 ButtonGroup；Title、SessionNote、Status、NotWired、HSeparator；不能新增 SettingsStore。 |
| HP | `src/formal/ui/help_panel.gd`：`_ready`、`_fit` 171、`show_topic` 216、`refresh` 323 | 14 主题；左右滚动区、TopicTitle／SeenState／anchors；看帮助与标记已读是不同操作。 |
| IS | `src/formal/ui/information_shell.gd`：`_ready` 65、`_build` 114、`show_page` 197、`_refresh` 236、设备刷新 394 | 四信息页、6 区域卡、16 科技项、运营文本／事件、64 项设备分页；原页头是导航，不存在可直接换图的独立四页 Title。 |
| TP | `src/formal/ui/tutorial_panel.gd`：`_ready`、`_fit` 180、`step_state` 252、`refresh` 268 | Status／Note／ReviewBox、8 步、6 定位按钮、结果和页脚；保留“待保存”、跳过／回看／推荐等真实状态文字。 |
| OP | `src/formal/ui/operating_feedback.gd`：`amount_fixed/clock/reasons/summary` | **RefCounted 文本格式化器，不是控件**。本任务不改它；能源图放 FM 的 OperatingFeedback Label 旁，不向此文件塞纹理，也不解析中文字符串重组数据。 |
| SEL | `src/formal/ui/selection_panel.gd`：`_ready/show_info/show_states` | Details、Problems、Warn、B04States；移动／清除／升级等按钮均保持 FOCUS_NONE，B04 图和帧不替换。 |
| CD | `src/formal/ui/confirm_dialog.gd`：`_ready/_fit/open` | Dim＋居中 Box＋Title＋滚动区内 Info＋Confirm／Cancel；初次焦点 Cancel、更新不抢焦点。 |
| BM | `src/formal/ui/build_menu.gd`：`_apply_art` 34、`setup` 42、`refresh` 98 | 22 种已有菜单图，32*s；250*s 宽；FOCUS_NONE。setup 会重建按钮，皮肤要随创建应用；不能覆盖既有 Button.icon。草图菜单也复用此类。 |
| RR | `src/formal/ui/recovery_results.gd`：`_ready/show_report` | 继承 CD，隐藏 Cancel，结果文案明确已计入存档；共享底板／按钮即可继承，无需为复用而改业务报告。 |

### 2.1 建议的产品文件组织［设计建议，尚未实现］

- 导入 `P/assets/formal/ui-remainder-v1/`：优先逐字节复制 **46 个 SVG**，校验 D/manifest 的 SHA。46 PNG 是同源检查／备用，不重复导入为另 46 个设计。原 92 文件保持不变；本轮不重新绘制／清洗 SVG。
- 新增小型 UI 资源／样式辅助文件，例如 `src/formal/ui/ui_art.gd`：缓存纹理，按资源 ID 取图，按 scale 创建按钮／面板 StyleBox，给明确控件施加皮肤；只接收已有视图状态，不提交业务命令，不拥有存档。避免每帧遍历整棵树或读取文件。
- 新增 `docs/formal-art/ui_remainder_import.py`（或沿用现有导入器的小型扩展）与 `ui-remainder-import-record.json`，记录 46 项的输入 SHA、目标路径、源／显示尺寸、切片、权利、来源、实际消费者与导入设置。`--check` 只读并对缺失／错 SHA／重复 ID 非零退出。新增的美术登记 JSON 不得混入五份玩法 JSON 或 save schema。
- 修改范围限 FM 和有必要的上述 UI 消费者、UI 辅助文件、导入记录、新验证 runner。OP 保持 0 diff；RR 若仅继承样式也保持 0 diff。布局对话框／扩建对话框不是本次逐文件审读范围，不做专门换肤；但 BM／CD 复用产生的影响纳入回归。
- 不全局覆盖所有 `PanelContainer`，避免给地图容器、遮罩、缩略图套上新边框。已有本地 StyleBoxFlat override（SP／HP／TP、FM 历史窗、IS ActionConfirmation 等）会遮住继承 Theme，应在明确位置替换，保留它们原本的遮挡、间距与模态语义。
- FM `set_ui_scale` 创建 Theme 后重建／挂接本任务样式；晚建按钮（BM.setup、IS 动态列表）使用同一入口。主题 day/night 不新造第二套 UI 素材，沿用这一套 UI 板件，已有场景／菜单日夜切换照旧。

### 2.2 尺寸与九宫格统一口径

`s = UI 百分比 / 100`，只取 1、1.25、1.5；不乘地图缩放或操作系统缩放第二次。

- 表内“源／基准”来自 manifest，单位为 SVG 源逻辑像素；九宫格顺序始终 **左／上／右／下**。纹理切片与文字 content margin 分开设置，按钮文字安全区建议左右 16*s、上下 8*s，不能把 16 当按钮纹理切片 12。
- `I`：32*s 正方形，实际 32／40／48 px，等比显示；独立装饰 `TextureRect` 不拦鼠标、不获焦点。Button.icon 仅在原来没有业务图标的按钮上加；保留原文本和 tooltip。
- `B`：源 96×40，目标基准 96*s×40*s，再按原生文字／容器扩展。不能把所有按钮硬设 96 宽或为了塞新皮肤缩字；已有紧凑按钮的具体高度由 S1 实测确认。
- `S`：源 96×48 条板，横向填原容器，竖向随原生换行内容增长，基准高 48*s；`C` 为源 96×40 的资源 chip，随标签宽度增长。源最小尺寸不等于每个容器强塞一块固定矩形。
- `P96`：源 96×96，拉伸到现有面板；BM／SEL 宽继续 250*s，SP 宽 min(760*s, viewport−48)，TP 860*s×560*s、HP 980*s×600*s、CD 800*s×440*s 继续各自 `_fit` 的 viewport clamp。面板高度／滚动口由原布局决定，不按 96*s 铺方块。
- 页头源 96×48、左切片 32，不能误用全边 12；底板是可选背景，保留原 Title／导航顺序，不为它硬加一行或强增标题高度。实际标题区必须容得下切片和文本，否则该处留待验证，不能裁角硬塞。
- SVG 2×导入只是原 mapping 的采样建议，**不是已验证配置**。若导入后纹理宽高为源的 q 倍，取样切片需按 q 换算，而屏幕边框期望随 s 变化；不能把 `texture_margin`、content margin、节点 scale 全部乘一遍。StyleBoxTexture 的九宫格纹理边距用于分割纹理，expand margin 是外扩绘制范围，两者不能代替文字内边距。[Godot 官方 StyleBoxTexture 文档](https://docs.godotengine.org/en/stable/classes/class_styleboxtexture.html)
- S1 先用按钮／面板／页头各一件证明 100／125／150 的边角厚度、中心拉伸与最小布局。若当前引擎的导入分辨率与 StyleBox 绘制无法得到所需边框尺度，再选择从同一 SVG 按三个尺度栅格化并缓存等可追溯方案，记录参数与派生物；不改源图、不用 1×PNG 整体放大蒙混，不在未验证前批量铺开。

## 3. 46 件逐项接入表

“替换”指替换现有控件的默认／程序样式；“新增”仅指新增视觉装饰／底板，不增功能。板件／图标均不得烧录中文。表内列出主落点及受控复用，不要求 manifest 所列每个文件都强行放每张图。额外样式消费者来自上述实际控件审读，须在产品导入记录登记，不能回写已封存 mapping。

### B0：14 件

| ID | 实际消费者 | 替换／新增与状态 | 源／基准 px → 显示 | 九宫格 L/T/R/B |
|---|---|---|---|---|
| `efui-button-normal` | FM 现有操作／导航；SP、HP、IS、CD、BM；TP、SEL 与 RR 经共用按钮样式复用 | 替换默认底板；enabled 且未 hover／按下／选中 | 96×40 → B | 12/12/12/12 |
| `efui-button-hover` | 同 normal 的现有按钮 | 替换 hover 底板；仅指针悬停且可用，不冒充焦点或选中 | 96×40 → B | 12/12/12/12 |
| `efui-button-pressed` | 同 normal 的现有按钮 | 替换瞬时按下底板；不改变 pressed 信号／持久状态 | 96×40 → B | 12/12/12/12 |
| `efui-button-disabled` | 上述按钮的原 disabled 分支；BM 只读、IS 不可操作项等 | 替换 disabled 底板；原因文本和 tooltip 保留；不因此改变可用条件 | 96×40 → B | 12/12/12/12 |
| `efui-button-focus` | SP／HP／IS／CD／TP 原可键盘聚焦按钮；RR 继承 CD；FM 原导航按钮 | 新增透明焦点叠层；只随真实 focus；不为 BM／SEL／FM 原 FOCUS_NONE 按钮启用焦点 | 96×40 → B，叠加原底板 | 12/12/12/12 |
| `efui-resource-strip` | FM TopBarPanel → 现有 HFlow 资源／操作栏 | 替换该 Panel 背景；normal；保持 HFlow 换行 | 96×48 → S，横向填满，随内容增高 | 12/12/12/12 |
| `efui-resource-chip` | FM top_coins／top_land／top_rp／top_tech／operating_time／top_save 周围 | 新增资源组底板；normal；原 Label 引用与动态文本不变 | 96×40 → C，宽随文本；SaveState 可换行 | 12/12/12/12 |
| `efui-icon-coins` | FM top_coins 旁 | 新增资源图标；normal；不把 OP 文本拆成新数值组件 | 32×32 → I | 无 |
| `efui-icon-land` | FM top_land 旁 | 新增土地提示图标；normal；不新增土地购买状态 | 32×32 → I | 无 |
| `efui-icon-rp` | FM top_rp 旁 | 新增研究点图标；normal；数值／单位原样 | 32×32 → I | 无 |
| `efui-icon-tech` | FM top_tech 旁 | 新增科技汇总图标；normal；长科技列表仍由 Label 显示 | 32×32 → I | 无 |
| `efui-icon-clock` | FM operating_time 旁；top_save 的忙碌状态槽 | 新增；时间常态＋ready 有 job／q>0 或 recovering 的处理中提示 | 32×32 → I | 无 |
| `efui-icon-save` | FM top_save 旁唯一保存状态槽，_refresh_save 同步更新 | 新增；仅 ready 且 job 空且 q=0；所有非成功状态禁止沿用，见 §4 | 32×32 → I | 无 |
| `efui-icon-energy` | FM OperatingFeedback Label 旁；消费 OP.summary 的展示处 | 新增能源汇总引导图标；normal；保留完整原生 summary，不改 OP | 32×32 → I | 无 |

### B1：11 件

| ID | 实际消费者 | 替换／新增与状态 | 源／基准 px → 显示 | 九宫格 L/T/R/B |
|---|---|---|---|---|
| `efui-panel` | BM、SEL 外层 PanelContainer；IS 四页背景的明确容器 | 替换／新增普通面板底；normal；IS 背景依旧阻止穿透，不覆盖地图 | 96×96 → P96，BM／SEL 宽 250*s | 16/16/16/16 |
| `efui-dialog` | SP.box、HP.box、TP.box、CD.box；RR／FM History／IS ActionConfirmation 复用 CD | 替换现有弹窗 StyleBoxFlat／默认底板；normal；保留 dim／内容滚动与局部遮挡 | 96×96 → P96，沿各自 _fit | 16/16/16/16 |
| `efui-card` | IS 6 个 region_cards 的现有 PanelContainer | 替换默认卡底；normal；不替换缩略图，也不以皮肤表示已购买土地 | 96×96 → P96，卡宽随页、内容自增高 | 16/16/16/16 |
| `efui-card-inset` | TP ReviewBox 内信息分组；IS 运营详情／事件文本外的明确展示组 | 新增内嵌信息底板；normal；只包已有内容，不改变 Scroll／焦点锚点所有者 | 96×96 → P96，现有文本区域宽度 | 16/16/16/16 |
| `efui-selection` | BM 当前选中种类；SP scale/theme；HP 当前主题；IS 当前页 nav | 新增／替换选中底板；由原选中变量驱动；不覆盖 BM.icon；IS 不改 toggle_mode | 96×40 → B；选中底层＋原焦点叠层 | 12/12/12/12 |
| `efui-notice-neutral` | FM Notice 普通反馈；TP Note 无警告时 | 新增中性条底；没有可靠语义标签的普通消息一律 neutral，不解析中文猜级别 | 96×48 → S，随原 Label 换行 | 12/12/12/12 |
| `efui-notice-info` | FM TutorialEntry；TP 推荐／说明信息区 | 替换程序蓝底／新增信息底；仅现有引导说明，不创造新推荐 | 96×48 → S | 12/12/12/12 |
| `efui-notice-warning` | FM ReadOnlyBar；SEL Warn；TP 明确未保存／只读提示 | 替换黄底／新增警示底；按现有字段和 visibility，文字继续说明原因 | 96×48 → S | 12/12/12/12 |
| `efui-notice-error` | FM HaltBar；SEL Problems | 替换红底／新增问题底；保存故障或已有 Problems 可见，不把普通不可用一律标错误 | 96×48 → S | 12/12/12/12 |
| `efui-notice-success` | FM CompletionToast | 替换现有成功条背景；仍只来自已持久化 completion 队列，知晓只关闭 | 96×48 → S | 12/12/12/12 |
| `efui-divider` | SP 现有 HSeparator；IS 展示组需要分隔处 | 替换／新增视觉分隔；normal；不增加可聚焦元素 | 64×4 → 宽随容器，高 4*s；仅横向伸展 | 0/0/0/0 |

### B2：21 件

| ID | 实际消费者 | 替换／新增与状态 | 源／基准 px → 显示 | 九宫格 L/T/R/B |
|---|---|---|---|---|
| `efui-page-header` | SP／TP／HP 原 Title 区；IS 原导航区域的可选背景 | 新增页头底板；normal；不改变 Title 顺序或硬加高度；过小处登记待验 | 96×48 → 横向填原标题区；源基准 96×48，按 §2.2 | 32/12/12/12 |
| `efui-icon-region` | IS nav[region]；FM InformationNavigation 对应现有按钮受控复用 | 新增区域导航图标；normal，当前页由 selection 表示 | 32×32 → I | 无 |
| `efui-icon-operations` | IS nav[operations]；FM 同页导航 | 新增运营导航图标；normal，业务风险不借此编码 | 32×32 → I | 无 |
| `efui-icon-research` | IS nav[research]；FM 同页导航 | 新增研究导航图标；normal，不替换研究名称／RP文字 | 32×32 → I | 无 |
| `efui-icon-devices` | IS nav[devices]；FM 同页导航 | 新增设备页导航图标；normal；不替换 22 种建筑菜单图 | 32×32 → I | 无 |
| `efui-icon-settings` | SP Title 旁；FM 既有设置入口受控复用 | 新增设置入口／标题图；normal；保留“仅本次会话” | 32×32 → I | 无 |
| `efui-icon-tutorial` | TP Title 旁；FM 既有教程入口受控复用 | 新增教程入口／标题图；normal；入口动态名称及进度仍原生 | 32×32 → I | 无 |
| `efui-icon-help` | HP Title／TopicTitle 区；FM 既有帮助入口受控复用 | 新增帮助图标；normal；不表示已读，不自动触发 seen | 32×32 → I | 无 |
| `efui-icon-notifications` | FM 既有历史入口／History 标题 | 新增历史／通知入口图；normal；不新增消息系统或未读计数 | 32×32 → I | 无 |
| `efui-icon-achievement` | FM CompletionToast 中已有 achievement 类型结果旁 | 新增成就提示；只有既有 achievement completion 才显示；混合批次仍保留整段文字 | 32×32 → I | 无 |
| `efui-icon-empty` | IS devices 过滤后确为空的展示区；FM History 无 saved_history 的既有空态 | 新增空态提示；只依已有投影／列表为空；不把未加载或锁定当空 | 32×32 → I；不放大为插画 | 无 |
| `efui-icon-lock` | IS 科技前置未满足项旁；FM top_save readonly 槽 | 新增锁提示；前置不足按已有 reasons 区分，RP 不足不自动等同“科技锁”；只读与其他错误区分 | 32×32 → I | 无 |
| `efui-icon-check` | IS 已研究科技；TP completed 步；HP SeenState 已读 | 新增完成／已读装饰；按真实字段；TP 未持久化仍保留“待保存”；不能充当失败保存的成功图 | 32×32 → I | 无 |
| `efui-icon-warning` | FM ReadOnlyBar／bankrupt 保存槽；SEL Warn | 新增警告符号；已有条件；**不替换** B04 设备风险角标／动画 | 32×32 → I；不改 B04 28px 图 | 无 |
| `efui-icon-error` | FM HaltBar／top_save halted 槽 | 新增故障符号；只在已有故障条件显示，解除后即时清除 | 32×32 → I | 无 |
| `efui-icon-info` | FM 一般说明；TP Note；HP 帮助说明区 | 新增信息引导图；normal；不暗示成功、已读或可提交 | 32×32 → I | 无 |
| `efui-icon-chevron` | IS 科技前置跳转／区域进入等既有导航按钮的装饰 | 新增向前导航提示；仅已有可导航控件；不新造折叠控件／手势 | 32×32 → I；空间不足先保文字，登记该落点未接入 | 无 |
| `efui-icon-back` | IS Back 现有按钮 | 新增返回图标；normal；原“返回地图（Esc）”与 close/焦点恢复保持 | 32×32 → I | 无 |
| `efui-step-current` | TP 8 步各自状态槽，step_state 的 recommended 分支 | 新增 current 图标；沿既有优先级，completed／skipped 优先 | 32×32 → I | 无 |
| `efui-step-pending` | TP 8 步状态槽，既非 completed／skipped／recommended 的“未完成” | 新增 pending 图标；不等于按钮 disabled，不新建锁定／解锁规则 | 32×32 → I | 无 |
| `efui-step-skipped` | TP 8 步状态槽，既有 skipped 分支 | 新增 skipped 图标；回看／恢复操作和动态文字不变 | 32×32 → I | 无 |


### 不强行套用的映射

- manifest 的 OP 消费者是展示意图，实际 OP 无 Control：所有对应图标挂 FM 控件，OP 保持字节不变。land／tech／save 不凭此新增到经营汇总。
- lock 在 TP／HP 不是强制项：当前步“未完成”、帮助“未读”、按钮暂不可点各有原生文案，不能统一换成锁。锁已在 IS／SaveState 有真实消费者，不为覆盖文件列表编造锁状态。
- 图标复用到 FM 入口、SEL 皮肤、TP 按钮等属于产品展示接入映射的细化，下一任务记录这些增补落点。layout_dialog 等宽泛候选不等于本次要直接编辑。
- 目标是 46 件各有实际、可解释的消费证据；若某候选位置容不下图标／页头，应保原文字和可操作性并逐项报待验，不以“已经导入”充当“已接入”，不删文字凑 46/46。

## 4. 必须保持的行为契约

### 4.1 按钮、焦点、模态与几何

1. 保持每个原控件的 `focus_mode`、`focus_key`、名称、引用、signal、tooltip 和 disabled 条件。BM、SEL 以及 FM 原有 FOCUS_NONE 操作按钮继续 FOCUS_NONE；SP／HP／TP／CD 的原焦点行为照旧。IS operations_text 的 FOCUS_CLICK 锚点不能改成 Tab 停靠点。
2. 新装饰设 `mouse_filter=IGNORE`、`focus_mode=FOCUS_NONE`；弹窗原 dim 的 STOP 不变。不要因皮肤透明改变鼠标阻断、点地图穿透、Esc 只关顶层、帮助覆盖确认框／恢复结果的优先级。
3. normal／hover／pressed／disabled 为底层样式，selection 表示真实选择，focus 为透明叠层。原 disabled 条件优先；选中项可复用 selection 表示 hover_pressed，但不能为了皮肤改变 ButtonGroup、IS 导航 toggle_mode 或发第二次命令。disabled 的原因文本仍可读。
4. 保持 BM／SEL 250*s 宽、22 种菜单图 32*s、价格和所需格子文字、当前选择标记与 tooltip。新选择底板不覆盖已有建筑 icon。长标签应按既有规则裁切／tooltip，不能把数字或单位换成图片。
5. 包装 Label 时保留对象引用／公开名称，检查既有 runner 对节点路径的依赖；优先背景或相邻装饰，确需局部加容器才改路径引用。不得把旧断言删除成“找到任意一个按钮即可”。
6. FM 顶部已经 HFlow，底部 StatusBar 是 HBox 且同时容纳动态教程／状态文字：先测 1280@150。可在 UI 层把操作区改为适当 Flow／自适应布局，但不得挤掉返回、关闭、状态、数字，或让地图最小区域塌陷。需要超出局部布局的改版时登记阻塞，不改字号逃避。

### 4.2 保存成功勾与动态文字（P2-01 强制延续）

每次 `_refresh_save()` 更新原文本时同源刷新图标，初始／未知／状态退出时先清空或明确赋值；不依赖“上一帧是什么图”。规则只读原 session 状态，不能为显示图标改变队列或推进保存。

| 原状态与额外条件 | 槽位图标 | 保持的文字／负断言 |
|---|---|---|
| ready，tick_job 空，queued=0 | icon-save（含勾） | 原“已保存 · 第 n 代”及 root_tag；这是唯一允许 save 的状态 |
| ready，tick_job 非空，q 可为 0 或 >0 | icon-clock | 原试修／预测进度、操作将排队、排队数；不得 save/check |
| ready，job 空，q>0 | icon-clock | 原字符串虽以“已保存”开头，仍保留剩余队列文字；不得按字符串或 ready 单独判成功 |
| halted | icon-error | 原“保存故障”＋root_tag；不得 save/check |
| readonly | icon-lock | 原“只读”＋root_tag；不得 save/check |
| recovering，含 total=0、total>0、追加 job 的情况 | icon-clock | 原 done+running / total、暂不能操作和 job_text；不得 save/check |
| bankrupt | icon-warning | 原“已破产 · 存档不再推进”＋root_tag；不得 save/check |
| 其他／未就绪 | 无图标 | 原状态字符串，清理残留成功勾 |

这里的 check 禁令针对**保存状态槽**；TP 已完成步骤图标表示步骤完成，仍必须保留“待保存”限定，不能借教程勾宣称保存成功。至少测试 success→各非成功→success 的往返，覆盖同为 ready 但 job／q 变化，验证无需切页／重开才更新。

### 4.3 设置、教程、帮助、通知和业务数据

- 设置仅当前会话：100／125／150、auto／day／night、恢复默认继续原实现；不引入 settings 文件、SettingsStore、ConfigFile、pending 文件、默认根回退或额外 world command。NOTE、NOT_WIRED、状态来源文案完整保留；减弱动态／窗口模式／快捷键查看继续明确未接入。
- UI scale 只改显示，theme 只改既有画面；不动经营时钟、tick、收益、价格／费用、RP、研究门槛、购买／出售／维修／扩建语义。
- TP 只展示原 tutorial view；8 步 completed／skipped／recommended／未完成沿 `step_state` 的原优先级。08 Tour 完成、待保存、readonly 等限定不得省略；不以图标替换状态文本，不从 disabled 推导新教程状态。
- TP 的 view.ok=false 时保留原“教程进度不可用”和各步“—”，清除旧状态图，不把无法读取的进度绘成 pending／completed；HP／IS 同样不以缺失数据猜完成或锁定。
- HP 保留全部 14 主题正文、跳转锚点、滚动与已读分支；打开／看图不等于提交 seen。新 check 不能触发写入。
- CompletionToast 仍只消费既有持久完成队列；知晓只关闭，历史页只读 saved_history，不重新发奖、不补触发通知。混合成就／教程结果不得被单一图标遮盖类型和全文。
- CD／RR 继续保留确认快照、取消不扣费、重复提交防护、恢复结果“已计入存档”等契约。皮肤不能重新计算经济摘要。
- **保护区必须 0 diff**：五 JSON（附录列出）、整个玩法模型／经济逻辑、session 状态机／命令／投影的数据契约、schema、world_store／blueprint_store／save_root 以及其他持久化实现；原 B04 和既有菜单／场地图文件也不重画、不替换。OP 格式化器保持 0 diff。若发现已有业务错误另报，不借接图修业务。

## 5. 接入顺序、分片与建议执行者

建议由 **OpenCode 中的 Astra 单一主执行者**承担产品接入，使用正式分派时记录的模型／新 session。熟悉本包的执行者可以复用知识，但不能自验通过。Codex 做非执行者 PM 首验；OpenCode 统筹做最终证据／范围复核。任何审查者若补写关键实现，对该部分另安排未参与实现者复核。

下表是下一任务工程量估算，不是本次只读方案的用时；不同时启动多个产品写入者。建议先分派 S1，收首片证据后再继续，沿一条主执行任务串行推进。

| 分片 | 内容与依赖 | 时间盒（工程估算） | 片尾可复核交付／停止条件 |
|---|---|---|---|
| S0 | 前置产品任务交接、HEAD／旧证据／保护文件冻结 | 30 分钟 | 输入清单与新基线；有并行写入或消费者漂移未解释则不开始 S1 |
| S1 共用按钮／面板／状态条 | 46 SVG 导入登记；小型样式助手；先三件缩放试片，再五按钮态、条板、面板／卡／选择／分隔；替换明确的本地 override | 2–3 小时，前 45–60 分钟只解决九宫格与 Theme 重建 | 三尺度按钮／面板／页头样本、FOCUS_NONE、原文本／几何不退化；样式随 scale 切换仍在。若边角或1280@150基本布局失败，暂停铺开 |
| S2 页面头／符号 | 资源 icon、SaveState 全分支、四信息页导航／卡／状态／空态、原返回／前进符号 | 2–3 小时 | 每件资源的实际消费者清单；保存状态及往返负断言；区域／运营／研究／设备真实数据页；不改 OP 或投影 |
| S3 设置／教程／帮助／通知 | 三面板页头与图标、教程四状态、已读、历史空态、保存后通知；处理底部布局密度 | 2–3 小时 | 会话设置无写盘，8 步／14 主题／模态叠层，混合通知与历史；所有 46 件有落点或显式阻塞 |
| S4 回归与交接 | 12 槽矩阵、针对共享 UI 的原 runner、人工目视、封存新证据、保护区与旧证据差异 | 2–3 小时 | 机器结果＋真实截图＋人工记录＋SHA＋未验项；不能用素材 HTML 图代替产品图 |

合计预计 **8.5–12.5 个有效工时**，建议分两个工作时段；非作者首验／统筹复核另留 1–2 小时。若任一片超时，先交当前成果、固定 SHA、失败复现和下一步，不跳过回归来凑时间，不自动扩大美术范围。缩放方案若需较大重构，应重新估时和拆片，不能把估算说成保证。

## 6. 下一执行任务的测试矩阵与证据要求

本节都是**待执行**，本次未启动 Godot、未导入资源、未生成产品运行截图。既有浏览器合成图仅用于素材对照，不证明运行结果。

### 6.1 12 个显示组合（逐槽执行，禁止抽样代替）

| 槽位 | 窗口／viewport | UI scale | theme |
|---|---|---|---|
| 01 | 1280×720 | 100% | day |
| 02 | 1280×720 | 100% | night |
| 03 | 1280×720 | 125% | day |
| 04 | 1280×720 | 125% | night |
| 05 | 1280×720 | 150% | day |
| 06 | 1280×720 | 150% | night |
| 07 | 1920×1080 | 100% | day |
| 08 | 1920×1080 | 100% | night |
| 09 | 1920×1080 | 125% | day |
| 10 | 1920×1080 | 125% | night |
| 11 | 1920×1080 | 150% | day |
| 12 | 1920×1080 | 150% | night |

每槽通过真实设置按钮切换，记录请求值和生效值；day/night 确定性固定，auto 另测跨本地日夜边界／恢复默认，不把 auto 算第 13/14 槽。截图清单同时记录物理窗口、渲染 viewport、UI scale、系统 DPI；离屏 SubViewport 和物理窗口证据分别标明。

每槽至少覆盖 9 个页面视图：①主 HUD＋建造／选中详情，②区域，③运营，④研究，⑤设备，⑥设置，⑦教程，⑧帮助，⑨完成通知／历史（通知与历史需要分图时增加）。形成 **至少 108 条页面截图记录**；一张图无法覆盖滚动下半部则补图，不拼一张缩略联系表替代原图。确认框／恢复结果另补，12 槽都做几何与可达性断言，极限 1280@150 day/night 必须有真实完整截图。所有截图应供非作者逐槽目视，原分辨率可打开。

### 6.2 各类验证的退出标准

| 类别 | 场景／操作 | 必须证明的结果 |
|---|---|---|
| 导入与覆盖 | 46 SVG、所有样式ID、实际消费者表 | 输入 SHA 全匹配；无 missing resource／占位／重复设计；每 ID 至少一个真实使用处截图与节点／style 属性；不只统计 preload |
| 九宫格 | 12／16／32 左边缘三种；窄／宽／高内容，三尺度；正常／选中／focus | 四角不变形、不被文字覆盖、边厚按比例、中心可伸展、focus 透明叠加；不通过 expand_margin 伪装修字；UI 切回 100% 不残留150%样式 |
| 可读性／几何 | 12 槽、长中文、长保存root_tag、最大资源数字／科技列表、64 设备、14 帮助正文、教程顶底 | 中文无豆腐／乱码／裁字；图标32*s保持语义；返回／关闭／操作与滚动条可达；无未预期横向溢出；设备64/分页数量和列表焦点不变 |
| 按钮状态 | normal→hover→press→release、disabled、selected＋hover、focus＋selected | 视觉与真实状态一致；一次操作只一次原信号；禁用不提交；BM图标／价格仍在；FOCUS_NONE 在所有 scale/theme 保持 |
| 保存状态 | §4.2 全部行，job+q>0、q>0无job、recovering total=0/>0＋job，往返切换 | 成功勾仅唯一成功分支；所有非成功槽无save/check；原动态文本、代次、队列、补算数值与旧逻辑一致，状态结束不残留clock／error |
| 焦点／模态 | Tab／Shift-Tab／Enter／Esc，CD首次／更新，Help覆盖Confirm／Recovery，关闭恢复原锚点，IS返回地图 | 无新装饰进入焦点环；焦点不逃出顶层；一次Esc只关顶层；无点击穿透；不改地图快捷键／BM建造与SEL移动清除行为 |
| 设置无持久化 | 全12槽、恢复默认、关闭重开、退出重启；观察隔离save root及原默认根 | 明确无settings文件（含ConfigFile、pending、临时设置文件），无新增 world command／seq；同会话生效，重启按原默认／启动参数；默认根只读监测不清理 |
| 教程／帮助 | 8步 completed/skipped/recommended/未完成，08 Tour，待保存；H01–H14／已读与未读，跳转锚点 | 原投影字段／进度不变；看帮助不自动标已读；跳过／回看／恢复仍原行为；状态文字与图同时一致 |
| 通知／历史 | 新完成已保存／未保存、混合completion、知晓、空历史／长历史、再打开 | 仅持久后呈现；关闭不发奖；历史不重播；成就图不遮教程结果；不改序号／奖励账 |
| 共享类旁路 | 草图内BM、CD调用者、RR、IS交易确认／取消，区域缩略图与B04热簇 | 共用皮肤不破坏前置FT10-art-v2；原建筑32*s、区域画面、B04图／帧原样；取消无副作用／确认契约仍成立 |
| 数据与证据保护 | 前后path+SHA和git diff；冻结时钟的纯UI操作；业务动作单独比对 | 五JSON／model／schema／save store／OP／既有美术0diff；纯UI操作world/seq/现金/RP/历史等不变；需要真实提交的旧测试按既定预期，不能错误要求所有动作世界都不变 |
| 旧证据0diff | S0冻结的全部既有证据含未跟踪文件；D当前273封存与P1旧清单 | 文件集合和字节均不变；新证据新目录；旧运行中断后不删失败日志，不覆盖既有run，不重新生成旧SHA清单 |

### 6.3 复用现有 runner，新增缺口验证

已阅读现有 runner 的用途／入口；以开工时固定版本为准，不把其旧 PASS 搬来充新结果：

- `tests/formal/ft10_s_runner.gd`：设置打开／缩放／主题／默认／NOFILE／模态／焦点／锚点／几何；`ft10_12slot_runner.gd`：12 槽真实设置按钮矩阵，教程／帮助等既有覆盖。**原 runner 不等于已检查全部 46 件／九宫格／保存图标，应新增这些断言。**
- `ft10_art_runner.gd`：已有菜单图、场景、缩略图、B04、几何回归；特别保留 250*s／32*s 与1280@150热簇证据。
- `ft08_pages_runner.gd`：四信息页、区域6卡／研究16项、焦点、状态门禁、确认取消；共享确认受影响时复跑 `ft08_details_runner.gd`／`ft08_sale_runner.gd` 相关 UI 案例。
- `ft10_t1b_runner.gd`、`ft10_h_runner.gd`、`ft06_k4f_runner.gd`：教程、帮助焦点、持久后完成通知；BM／CD 共用影响另跑 `ft03_ui_runner.gd`、`ft07_ui_runner.gd` 相关流程。B04／经营文字如受共享布局影响，运行 `ft09_b04_runner.gd`、`m1_feedback_runner.gd` 的对应回归。
- 建议新增 `tests/formal/ft10_ui_assets_runner.gd`：资源使用覆盖、StyleBox参数、12槽新页截图、保存状态切换、文字对照／新装饰不获焦点。测试应通过真实控件和已有会话测试夹具，不能只 mock 一个成功 Label 或绕过真实状态分支。

使用已存在的隔离验证入口和显式绝对 `--scratch`／`--out`；截图参数遵循相应 runner 的 `--screens` 与 `--job` 支持项。新输出示例：`P/docs/verification/evidence/ft10/run-<UTC>-ui-remainder/`，每次重跑另建子目录或新 run，记录引擎二进制／版本、完整命令、退出码、超时／watchdog。验证目录不得指向真实玩家存档或旧封存。不要为本任务升级引擎或安装插件。

### 6.4 交付证据包（下一执行任务）

1. `HANDOFF.md`：基线／最终HEAD、允许范围／实际diff、模型session、执行命令、验证结果、失败／未验、下一步、commit/PR事实。作者状态止于 review 或明确 blocked。
2. `asset-usage.json`：46 行，一行一个设计，源SHA、产品SHA、消费者文件／函数／节点或style槽、状态、源尺寸、实际显示尺寸、切片、截图路径；PNG备用不计第二件。未落图的资源明确 unused/blocked，不能声称46/46已接入。
3. `matrix-results.json`＋原始日志：12 槽与各场景独立结果、实际控件rect、可见性、字体、焦点／状态、SaveState条件和实际icon、数据前后摘要；不可只存一个总PASS。
4. 原生 PNG 和 `screenshots-index.md`：窗口/viewport/scale/theme/场景/来源区分＋SHA。抽取对应基线/新版本左右同字段对照时，用同存档／同钟／同UI状态，保留原图，不拿素材包的“部件子集代表页”假装完整产品before/after。
5. `visual-review.md`：人工逐槽的实际目视范围、中文、32px语义、裁切、按钮状态、页对应、风格观察与待修项；机械PASS不等于视觉通过。执行者看不了图时须明确，交给有目视能力的非作者，不写“目视通过”。
6. `protected-before/after`、`old-evidence-before/after` 的路径＋SHA清单／差异报告、D273核验日志与旧P1清单SHA保全、新证据独立 `SHA256SUMS`。旧14张空白 `D/evidence/pages-*.png` 仅撤回／负控记录；可参考的是 `evidence/p1-r1/`、`evidence/p2-save/`，两者都不替代真实产品证据。
7. 至少两项独立负控：测试副本中故意给非成功保存槽保留save应被抓到；测试副本中错页／隐藏目标／空白截图应判无效。只在测试夹具或临时副本做，不改D或正式交付输入，也不把注入版作为最终产品。

验收门槛：46项消费可追溯、12槽与契约测试通过、无未解释保护区／旧证据差异、无阻断视觉问题。未通过项保留，不以“素材包已接受”关闭产品任务。Codex 非作者PM首验后，OpenCode统筹复核证据、范围和未验项；不把这一次接入自动等同FT-10／M2／发布完成。

## 7. 风险、未验项与明确不做

| 风险／未确定项 | 应对与处理边界 |
|---|---|
| SVG采样倍数、九宫格、125%边缘舍入尚无引擎证据 | S1先做三类板件的三尺度样本；参数实测后再铺，记录导入和显示坐标，不能仅按HTML预览推断 |
| Theme重建、本地override、动态重建按钮令皮肤丢失 | 固定统一应用入口；往返100→150→125→100、页面重开、BM重建与设备分页检查；不逐帧重建纹理 |
| 新图标／边距挤占1280@150的地图、底部和模态可视区 | 保持原几何合同、优先文字／关闭可达；只做必要UI容器适配；无法满足则报具体控件／rect，不删内容 |
| 带勾图标传播到故障／只读／排队状态 | 按§4.2单一状态槽显式赋值；测试状态往返与动态文字；不以ready或文字包含“已保存”判成功 |
| 样式共享影响布局工具／交易确认／恢复结果 | 不直接扩改未审读模块；共享BM／CD必须回归调用处，保存和经济故障另立问题 |
| 新HEAD与并行证据写入 | S0固定新HEAD、前置交接与证据集合；本方案不覆盖并行变更，不清理现有未跟踪文件 |
| 大量动态项的纹理／StyleBox分配与64设备滚动性能 | 缓存纹理和按scale复用样式；记录与基线相同场景的耗时／帧表现，具体性能预算沿既有产品约束，未测不声称通过 |
| 用户审美／新玩家图标理解、Windows字体、无障碍、正式发行权利 | 本次未验；保留原生文字和tooltip，不将internal use only扩展为发布许可；另排平台／用户／发行验证 |

**本次明确不做：** 不改产品／素材／任务／旧封存，不运行Godot、不生成运行证据，不分派、不提交commit/PR。仅新增此Markdown方案及必要临时核对数据。

**下一执行任务明确不做：** 不重画46件或B04／建筑／场景，不改经济、五JSON、schema、save store、玩法状态机；不接设置持久化／减弱动态／窗口模式／快捷键页，不新增功能或奖励／未读系统；不修无关业务问题，不扩大为整个UI重设计，不升级引擎，不做发布／商店物料／Windows验收。若上述范围成为必要条件，先留阻塞供统筹拆任务。

## 8. 本次只读核对结论与输入 SHA

- ［已验证］46个ID／14+11+21与manifest一致；本方案逐项对应；10个指定消费者在固定44be722b的内容与读取快照一致；D现封存273项逐项匹配；编制期间54e1a3fc仅推进3个测试文件，目标消费者／保护文件未变。
- ［设计建议］本文接入点、布局方案、导入组织、执行估时和测试扩展尚未实现，不是运行结论。
- ［待验证］全部Godot导入／九宫格、12槽、交互、性能、真实字体与视觉结果；本次没有运行Godot或改产品，不能声称产品接入已通过。
- 不宣称整个P工作目录本次前后0diff：有其他任务活动和未跟踪产物；这里能证明的是固定输入内容匹配和本任务只写方案。下一任务旧证据0diff须在S0明确封存边界后实测。

以下 SHA256 是方案读取时固定输入；路径以 D 或 P 为根。对资产逐项SHA以固定的manifest＋SHA256SUMS为唯一表，不在本文重抄92行。

### D 文档与封存

| D相对路径 | SHA256 |
|---|---|
| `mapping.md` | `c10cbe3a7097cf48bc8e69744cd978947ff6af462ea1b45c0c541cd01f26b27b` |
| `manifest.json` | `67b7aec5e398048d1a014fdd5be9a0d90130d472d2ceeb6744e8ca616bd51835` |
| `inventory.md` | `f3769824ea08470e8c887b28f5871c9d20568062dc803849381a0adabcd01d00` |
| `HANDOFF.md` | `f7818a1fbc59f82f5ea4610f2ddaf3389cf245f254552661105bc0fdd9f4d405` |
| `SHA256SUMS` | `4fb5d9455609fcc79c82cb2183e27277722ad6e065c383c5bcc0e94d02b4e5a5` |

### P 的 10 个指定消费者

| P相对路径 | SHA256（44be722b） |
|---|---|
| `src/formal/formal_main.gd` | `7d6956bb9e82f7725a7b74f1e650a00b615d13e990fb37610313d9840fcba702` |
| `src/formal/ui/settings_panel.gd` | `7522246a094fd553d06c2152ee101d4bf88e5992fd696b87e57b7f336aa6fc0f` |
| `src/formal/ui/help_panel.gd` | `b6af858114e970275c0a13a1c1b658e177def7eafdf217b3fc4d2b356cdee55c` |
| `src/formal/ui/information_shell.gd` | `ebdfc759ce110d7126f3ac3510617bea2d9a7659ade215d472881abc4fbbc64f` |
| `src/formal/ui/tutorial_panel.gd` | `81894d6e4f79aaf23fdea357148a450eba866f437306e85bba4b9e2c1b4be709` |
| `src/formal/ui/operating_feedback.gd` | `46048f3edcb52623bc66496fda391a1a6e0bc0981eedbe6926c2b1249c2c953a` |
| `src/formal/ui/selection_panel.gd` | `4ce8254e71a6881c7afb053fd8961330d113bd2966b314462b68ee55daf3da6e` |
| `src/formal/ui/confirm_dialog.gd` | `52d29711415818f58ccb2965733030c20c1637761c92dd15a5de73d0d46a9c1f` |
| `src/formal/ui/build_menu.gd` | `20455a7e57c7ff728b182785804dbf8e0834b8f006c90f8670574461e5e1e499` |
| `src/formal/ui/recovery_results.gd` | `b20329b033c110f25ce039fc6719035daaefc4c1140995619bd1af1320b68cad` |

### 核心保护文件（完整目录保护范围仍以 §4.3 为准）

| P相对路径 | SHA256 |
|---|---|
| `content/formal-f1-content-1.0.0/buildings.json` | `d074de16fedec3d47231bde449a7b7856593363444204c41d8080d3a7450572f` |
| `content/formal-f1-content-1.0.0/economy-time.json` | `03ad6824d352888b435e4a66906abf70455a7b155e2db1c8bd340e933a156ee5` |
| `content/formal-f1-content-1.0.0/fields.json` | `bd4fbfd46cd50c8c5809ace18a9b88cf8c61c7a20dbbecbbe8c461c932d7ec12` |
| `content/formal-f1-content-1.0.0/technology.json` | `5c5515d6f018ea64585e0ad1568a5d3b57af7512490e7ed40e4a0a212cee2980` |
| `content/formal-f1-content-1.0.0/reference-cases.json` | `4f09c128f0f9a9db15b25c45d2a5093e11136e8affed71273724c8ea446f886d` |
| `src/formal/save/world_store.gd` | `9ded524a122be2811e51bbb7e6e4f6349c194c8ed55a867dd874c0e95292f5da` |
| `src/formal/save/blueprint_store.gd` | `2a66798a0ecafe35387c565a21d4077cb02a87ef65e7f7cabe44dcc618e79dee` |
| `src/formal/save/save_root.gd` | `aa815c53f7ada03e89706b9de800c37910d9f9fe9f0044d034cf0be88cd033d9` |
| `src/formal/model/world.gd` | `24c2f890b030b81ce0dc08a663ea7c6f098e85eb5283d6db807b869a9a9ca686` |
| `src/formal/model/econ.gd` | `51ce8d76a30ac806c0c038c18bfa0e9b95b6aa9e4767338fb909f27878617f01` |
| `src/formal/session/session.gd` | `fc2d9c48564b4874723506f6ca7ed2630d2a65194b24f5818eb69d62e69eca70` |
| `src/formal/ui/operating_feedback.gd` | `46048f3edcb52623bc66496fda391a1a6e0bc0981eedbe6926c2b1249c2c953a` |

### 规则与追溯入口

- R 的 `AGENTS.md`、`README.md`、`onboarding/current-stage.md`、唯一 Idea 与 `onboarding/collaboration-pilot.md`／`.scratch/requirements-wayfinding/map.md`：本次按正式记录恢复阶段与角色；不因方案写作推进阶段。
- P 的 `AGENTS.md`／`PROJECT.md` 与锁定规范第3、7、19、20、21、23节：范围、输入、证据、非作者审查与收口规则。职责以用户已确认的OpenCode统筹／Codex PM／单执行者结构为准。
- 素材交付 [HANDOFF](art-ui-remainder-20261024/HANDOFF.md)、[mapping](art-ui-remainder-20261024/mapping.md)、[manifest](art-ui-remainder-20261024/manifest.json)、[inventory](art-ui-remainder-20261024/inventory.md) 与[统筹终验](2026-10-26-art-ui-remainder-coordinator-acceptance.md)。
- 本次无commit／PR，无外部消息；未修改任务状态或接受记录。方案后续由统筹转为正式执行任务，实施完成后再验收。
