# FT-08／FT-07 E02 v0.2 实施影响面盘点（实施准备／未获采用／未运行）

状态：**实施准备；未获采用；未运行**。本次仅静态读源与形成本文，不改产品／测试，不启动游戏、解析器或测试。执行者不作采用、验收或 Stage C 通过结论；Stage D 未启动。

执行者：开发-Codex（临时接替 Claude）；登记模型 **GPT-6.1-Sol xhigh**，session **term_0facade5-de10-4e10-928c-00c1d2e35a05**（运行时档位无独立核实字段）。

静态结论：工厂缝、五节点焦点环、来源上下文和两道 IDLE 守卫，可望集中在一个产品文件 `formal_main.gd`；测试可沿现有 boot 前装配路径注入真实 Session 子类。**这是源码结构支持的可行性推断，尚未证明继承转发、事件优先级或队列追踪在运行时成立。** 当前输入身份差异须在实际实施前收口，见 §1；本文不替代正在进行的 PM／Codex 定点复核。

## 1. 输入身份、源码边界与事实分类

| 对象 | 本次身份／边界 |
| --- | --- |
| 派工所列 PM v0.2 | 研究根 `research/2026-10-19-FT07-E02-tab-expectation-delta-v0.2.md`；28,769B／SHA256 `357f44ef…d64f`（派工仅给短 hash） |
| 本次实际读取同路径文件 | **31,003B／SHA256 `628fd5bdb73f22988aa5a7a9b80caa06361672781ee319fbfa6d98dfdb9ea559`**；读取时间 UTC `2026-10-19T10:15:35.829223+00:00` |
| 产品源码固定点 | **22b796da1767d6cc7c00b5b8d3aff1ef368b17e7** |
| 盘点开始 HEAD | **a1432e13919f9609416055069cf7696ec2106afa**；相对 22b，`src/formal`、`tests/formal` 无 diff；tracked 工作树 clean |
| 原 FT07 UI runner | `tests/formal/ft07_ui_runner.gd`，75,314B／SHA256 `9f9b450d8500e322028a07cf1ac9208ee4daf2084f72a74e054c003f41c1d895`；本次不改 |

**已验证（静态）**：上述文件身份和源码位置；当前同路径稿与派工身份不一致。交接文件也记载 28,769B／`357f44ef…d64f`，不能据此将实际读到的另一对象认作原固定稿。未找到可据以逐字比较的原固定快照，故不推断何人、何时改了哪些内容。

本文按派工四项盘点，并说明实际读取稿的边界。该稿 §6.2 含 `origin`／`queue_id` 和额外透明覆盖 `_run_queued()` 的要求；**这里只确认实际读取稿有此要求，不断言派工所列固定稿也有该条或已经采用**。实施前应由统筹固定最终采用对象及观察范围；本文不修改研究稿，也不新增第二套产品合同。

下文源码行号均指 22b 固定源（本次 HEAD 的对应源码相同）。标注“待验证”的事项未运行，不能折算为 PASS 或产品失败。旧 [Stage C 报告](FT08-Stage-C.md)及原 `input-c3` 469／1 FAIL 保留。

## 2. `session_factory`：boot 注入点与默认行为

当前 [formal_main.gd:38](../../src/formal/formal_main.gd:38) 有 `autostart`、`session_hook: Callable`、未限定具体脚本类型的 `session`。[_ready:111](../../src/formal/formal_main.gd:111) 创建 UI 后按 `autostart` 决定是否 boot；[boot:235](../../src/formal/formal_main.gd:235) 的现有次序为：

1. `session = Session.new()`。
2. 有效时调用 `session_hook.call(session)`。
3. 接 `session.changed`。
4. `session.start(a)`，随后刷新 UI；boot 末尾 `view.grab_focus()`。

**最小插入点（推断）**：在现有 hook 旁声明非 export 的可选 `session_factory: Callable`；只把第 1 步改为“有效工厂返回实例，否则仍为 `Session.new()`”。其余 hook／信号／start／boot 初始焦点顺序不变。不能在 hook 中替换已构造实例，也不能先 start 后换成观察器。默认分支不引用测试脚本、无新增 CLI／用户脚本加载入口，Session 的保存、队列、价格和状态机均不动。

真实 Session 无需要传入的构造参数，主控当前也没有要求 `session.get_script()` 必须等于基类脚本的判断；继承对象可提供原字段、方法和信号，结构上未见阻塞。工厂返回无效值／不兼容对象属于测试装配失败，不应悄悄回退原 Session 后宣称观察已绑定。如何在装配失败时明确暴露，应随最终稿实现并验证；本文不预写产品容错策略。

现有 [runner `_add_main`:185](../../tests/formal/ft07_ui_runner.gd:185) 已依次 `FormalMain.new()`、`autostart=false`、`add_child`、注入输入时钟和 `session_hook=pin_clocks`；[mount:174](../../tests/formal/ft07_ui_runner.gd:174) 随后才调用 boot。因此可在 `_add_main` 内、boot 前设置工厂，保留双钟 hook。不能等到 mount 的 boot 后再注入。需要同时验证：

- 默认装配实际得到原 Session；观察装配实际得到 RecordingSession，而非一个未使用的旁路日志对象。
- 两种装配使用同一固定 Session 源、合法等价档和双钟，真实业务结果一致。
- 主控仍是 `take_command_results`／`take_recoveries` 的唯一消费者；观察器不抢结果。

## 3. 焦点环、来源入口与两道守卫

### 3.1 五节点环与来源上下文

| 插入点 | 最小责任与边界 |
| --- | --- |
| [主入口创建:359](../../src/formal/formal_main.gd:359) | 已有四个真实 Button、`information_buttons[page]` 和稳定 `focus_key=map/page/<page>`；复用，不另建替身入口 |
| 新增主控内部环／入口查找 helper | 按 **M 地图→A 区域→O 运营→R 研究→D 设备→M** 显式引用当前控件；双向环绕，过滤失效／不可见／disabled；正常场景仍硬断言五节点齐全，不以过滤掩盖缺入口 |
| [FieldView focus_mode:411](../../src/formal/ui/field_view.gd:411) | 保持 `FOCUS_CLICK`。主控响应按键可主动把焦点给地图；不改为 `FOCUS_ALL` |
| [现有 `_focus_controls`:1259](../../src/formal/formal_main.gd:1259) | 仅收集 `FOCUS_ALL`，不能直接用来构造含地图的五节点环；它继续服务原模态内循环 |
| [`_open_information`:951](../../src/formal/formal_main.gd:951) | 通过现有资格／模态检查、确实打开时记录本次来源入口 key；仅 UI 内存。不可在拒绝打开或内部切页时覆盖 |
| [information.closed 连接:484](../../src/formal/formal_main.gd:484) | 当前按 `information.page` 回焦，会让 A 打开后切 D 再关闭误回 D；改为记住的来源入口，仍有效则回该入口，失效才回 M |
| [主确认 closed:477](../../src/formal/formal_main.gd:477)、[页内确认关闭:306](../../src/formal/ui/information_shell.gd:306) | 保持各自页内恢复焦点；不提前消耗“全页返回主入口”的上下文 |

[InformationShell.open／show_page:170](../../src/formal/ui/information_shell.gd:170) 已区分外部打开与内部切页；内部切页不回调主控 `_open_information`。所以“来源单值”可留在主控，无须为本项改信息壳或持久化。

普通环只在无模态、IDLE、可信世界且地图可见、无 Ctrl／Alt／Meta 时处理 Tab／Shift-Tab：非 echo 按下走一格，echo 不重复走，释放不二次迁移。无焦点时首次 Tab 到 M、Shift-Tab 到 D；其它控件持焦时保留其 GUI 遍历。来源上下文只负责整页关闭；主入口 Esc 是中性键，不擅自回图或清选。地图实际持焦的 Esc 仍沿原规则。

### 3.2 事件优先级与插入风险

当前 [`_input`:1231](../../src/formal/formal_main.gd:1231) 的入口白名单仅有 **Tab／四箭头的按下**。直接在现有早退之后追加 M／R／Esc／Space 守卫会不可达；只扩大白名单又会让这些键误入现有模态“非 Tab 即吞”的分支，导致合法模态 Esc 被提前吃掉。实施必须先区分键族，再保留各路原有职责。

| 顺位 | 处理责任 |
| --- | --- |
| 1：GUI 前、现有顶层模态优先 | 保留主确认→信息页内确认／信息页→恢复→普通对话→布局的现有判断。原 Tab 内循环与方向隔离保留；布局 dview、信息页 OptionButton 的方向键例外保留。新纳入分类的 M／R／Esc／Space／Enter 不得因此误入旧方向键吞键分支 |
| 2：无模态的既有活动状态 Tab 保护 | PRESS_DEVICE／MOVE_PREVIEW／KEY_MOVE／PAN 仍按 22b 拦 Tab，防 GUI 抢焦取消。不能先运行五节点环 |
| 3：无模态、IDLE 的主环 | 仅符合 §3.1 条件时接管 Tab；不更改 BUILD 或其它非 IDLE 行为 |
| 4：第一道 IDLE 守卫（GUI 前） | 仅四主入口持焦时，拦无 Ctrl／Alt／Meta 的 M／R／Esc／四箭头／Space 按下；保持选择、坐标、状态、焦点，不向地图或 Session 发动作。**Enter 留给真实入口 Control 激活** |
| 5：原 Control GUI 处理 | 真实地图、入口、页内控件、确认／popup 各处理其合法输入；不通过驱动补焦或 emit 伪造流程 |
| 6：原 `_unhandled_key_input` 模态路由 | [1264–1283 附近](../../src/formal/formal_main.gd:1264) 的确认、信息页、布局、恢复／对话分支保持在前；嵌套 Esc 只关顶层 |
| 7：第二道 IDLE 守卫（GUI 后） | 在原最终 [input.key 调用:1284](../../src/formal/formal_main.gd:1284) 之前，保留 session／world／input 有效性检查，再对 `input.st==IDLE && !view.has_focus()` 直接返回。拒绝未被 Control 消费的地图 fallback，不抢焦点；不套到非 IDLE |
| 8：原 MapInput | 其余仍以原参数调用 `input.key`，不在 MapInput.key 顶部新增全局 focus 门 |

两道守卫各有必要：[FieldView `_gui_input`:626](../../src/formal/ui/field_view.gd:626) 与主控最终 fallback 都能调用 MapInput。入口 Enter 的真实激活应保留，同时未消费的 Enter 不得落图；只改一处不足以覆盖两个边界。

[MapInput.key:251](../../src/formal/ui/map_input.gd:251) 中，Space 在 `!pressed` 拒绝之前维护锁存，M 可在 IDLE＋selected 下进入 KEY_MOVE，Esc 在 IDLE 清选。这些变化可完全不发 Session 请求。因此不能只以“trace 空”证明中性。保留 [focus_lost:337](../../src/formal/ui/map_input.gd:337) 及 [FieldView 失焦处理:509](../../src/formal/ui/field_view.gd:509)；按键释放、Space／PAN 收尾、真实失焦均要单测，不能靠宽泛早退留下 space 锁存。真实窗口失焦时不自动夺回前台。

## 4. RecordingSession：10 个公开副作用入口与透明性

### 4.1 签名与真实转发

测试专用子类可继承 `res://src/formal/session/session.gd`，以同签名覆盖以下方法。**未实现、未解析、未校准**；本表是按当前源核对的实施清单。

| 真实方法与源码位置 | 返回／转发要求 |
| --- | --- |
| [`submit(cmd: String, a: Array)`:240](../../src/formal/session/session.gd:240) | `Dictionary`；原参数调用 `super.submit`，保留状态／参数拒绝和真实保存 |
| [`layout_issue_nonce(field, items, shown_qk)`:405](../../src/formal/session/session.gd:405) | `Dictionary`；保留真实 I／nonce 行为 |
| [`layout_drop_nonce(n)`:497](../../src/formal/session/session.gd:497) | `Dictionary`；包括 PENDING_TXN／QUEUED／未知 nonce 的真实拒绝 |
| [`layout_apply(field, n, qk)`:522](../../src/formal/session/session.gd:522) | `Dictionary`；保留 L 重放、排队、交易与保存 |
| [`sell_issue_nonce(fid, device_id, shown_qk)`:349](../../src/formal/session/session.gd:349) | `Dictionary`；真实内部调用 layout_issue_nonce，根／子都留原记录 |
| [`sell_drop_nonce(nonce)`:388](../../src/formal/session/session.gd:388) | `Dictionary`；真实内部调用 layout_drop_nonce，不误计两次用户请求 |
| [`sell_apply(fid, device_id, nonce, confirmed_qk)`:365](../../src/formal/session/session.gd:365) | `Dictionary`；保留可信 L 重放与内部 layout_apply，不能假定每次都有子调用 |
| [`new_round()`:686](../../src/formal/session/session.gd:686) | `Dictionary`；真实重开，不 stub |
| [`retry()`:654](../../src/formal/session/session.gd:654) | `Dictionary`；真实 pending／保存重试，不改变回执语义 |
| [`takeover(args: PackedStringArray)`:980](../../src/formal/session/session.gd:980) | **void**；调用真实 super，再记完成；不造 Dictionary 返回、不吞真实错误或锁语义 |

记录必须在**方法体首行、真实方法业务拒绝之前**发生。前九个方法原样返回 super 的结果对象，日志另取受限摘要；不得用重建结果替换、修改传入数组／字典，或以记录失败为由跳过 super。`takeover` 会走真实 start，子类日志上下文不能因此丢失外层 entry／exit。

只读报价、observation_view、cash_events 等不算业务请求；查询计数可另列。`start/frame/shutdown` 属真实生命周期／经营推进，不在这十个 UI 业务入口清单内；固定双钟的零请求窗口必须排除后台队列／pending／job，LIVE 另列。该观察器不等于全系统副作用探针。

### 4.2 Trace 与队列分账

按本次实际读取稿，逐条记录 `{case_id,event_id,call_serial,root_id,depth,origin,queue_id,method,args_summary,phase}`；exit 对应 entry，并附真实结果摘要。同步嵌套用栈区分根请求与真实内部转发，保留全部记录，不按方法名消重。参数只记必要标量／操作种类／nonce／qk／受限计数，不倾倒 world、档路径或大数组。每 case 最多 **4096 条记录（entry、exit 均计入）**；溢出、未绑定、缺 exit、event_id 失配均 NOT PASS，不静默截旧记录。

[Session `_run_queued`:450](../../src/formal/session/session.gd:450) 当前先 pop 原 queue 头，再真实调 submit／layout_apply／new_round。异步续执行与先前 UI 接纳不在同一同步栈，**单靠 root_id／depth 不足以归因**。若最终采用对象确认本次读取稿 §6.2 的额外要求，子类还需透明覆盖这一私有方法：只读 peek 原队头建立有界 drain 上下文，原样调用 super 一次，随后恢复上下文；不自己 pop、不提前执行、不接管 take。

其真实公共方法再入仍逐条记录，origin=queue、queue_id=原接纳 id，并关联原 nonce／接纳回执；不能把 `_draining` 全部当可忽略背景。真实虚方法分派能否被子类观测、重入上下文能否完整恢复，须以运行校准证明。不能证明就保留 NOT PASS，不能退化为看 world 没变。**这不是第十一个公开业务接口，也不要求修改 Session 本体。**

### 4.3 不能透明观察的边界与实施门槛

1. **语言绑定前拒绝**：错误参数个数／不兼容的强类型参数，可能在进入覆盖方法体之前被语言层拒绝。首行 entry 无法承诺观察这类根本未入体调用；不能为此放宽基类签名。正常 UI 的同签名调用及 Session 方法内业务／状态／参数拒绝可按设计记录。若最终“所有参数拒绝”包括语言绑定前错误，须先明确观察合同或另审调用边界；本文不擅自削弱判据。
2. **运行时分派与错误**：静态继承关系不等于实际转发已证。引擎解析、内部分派、void 返回及错误传播均未测；真实错误导致缺 exit 时记录失败事实，不能补一个伪 exit／成功返回来凑 PASS。
3. **异步来源**：不采用／不能实现上述 drain 关联时，不能宣称已透明区分延后队列与新 UI 请求。零请求 NAV 可用无既存后台工作的干净基线，仍不能据此覆盖 queued 关闭的独立用例。
4. **UI 内部变化**：M 起预览、Esc 清选择、cursor／anchor／space／视口变化可能没有 Session trace，必须与 UI／MapInput 快照并行断言；世界不变也不足以替代请求尝试记录。
5. **真实可达路径**：不能通过手改 `_sale`／pending／队列来制造产品实际不可达的关闭分支，再称 UI 守护已证，见 §5。

这些是实施准备的限制，不是已执行失败或已经发现的产品缺陷。无须为了本次只读盘点申请游戏窗口。

## 5. 最小文件、函数与夹具改动清单（尚未执行）

| 文件 | 预计最小改动 |
| --- | --- |
| `src/formal/formal_main.gd` | factory 声明与 boot 构造分支；来源入口 UI 上下文；`_open_information`／information.closed 接线；显式五节点／入口识别 helper；`_input` 键族／优先级整理与第一道守卫；最终 fallback 前第二道守卫 |
| `tests/formal/ft07_ui_runner.gd` | `_add_main` 的 boot 前工厂注入；观察器绑定／校准、逐键窗口与连续导航矩阵；**仅在正式裁定后**替换原 E02 普通 IDLE 停地图合取假设，原其余守护保留 |
| 建议新 `tests/formal/ft07_recording_session.gd` | 测试专用真实子类、10 个公开入口、受限 trace／根子上下文；若最终采用明确要求，再加私有 drain 上下文。测试放独立类，避免主控反向依赖测试 |
| 新 run 的驱动／夹具／清单及阶段补充报告 | 固定 source／observer／runner hash，新的隔离档、双钟、trace、逐键矩阵及保护记录；旧 run 不覆盖。本轮不创建、不运行这些夹具 |

静态未见必须改 `Session`、`MapInput`、`FieldView` 或 `InformationShell` 的理由；不动五 JSON／schema／qk／交易／存档／价格规则。若真正实施时需扩大产品影响面，应先给具体不兼容证据并回报，不用测试改断言掩盖问题。

### 5.1 连续输入与基线

- 沿 boot 自带地图焦点开始，复用实际 [push_input:346](../../tests/formal/ft07_ui_runner.gd:346)／[按下释放:355](../../tests/formal/ft07_ui_runner.gd:355)／[Tab:1175](../../tests/formal/ft07_ui_runner.gd:1175)。每步含按下、释放、有限稳定帧；整个窗口 event_id 与 trace offsets 可关联。
- 新连续序列不能复用会在中途强行 `grab_focus` 的旧初始化片段。每条独立序列可以新 mount；条内不点击、不 emit pressed、不手赋 selection／cursor、不重挂载补链。[cursor_to:1161](../../tests/formal/ft07_ui_runner.gd:1161) 可计算差值后发真实箭头，不能改为直接赋值。
- 夹具覆盖空图、未选、有真实 G1 #1 已选、readonly 可浏览。#1 用合法 layout 档，通过地图真实箭头／Enter 选择，验证 main 与 view 两份 selected；只读夹具可借现有锁机制在同一验证进程内构造真实 writer／reader Session，不能占用用户档或启动另一游戏实例。
- 零请求例固定双钟、无既存 queue／pending／online job；逐步比较 focus key／层／page／地图焦点、两份选择、MapInput 状态／预览／anchor／rot／cursor／space、场与视口，以及可信 world／seq／经营值／I／队列／pending／现金明细身份。合法 LIVE 推进另列，不能混入 Tab 副作用基线。

### 5.2 观察器校准与确认路径

- 独立合法档执行真实 priority 同值拒绝：world 不变而确有一次根 entry／exit、PRIORITY_SAME。另档执行真实优先级变更／保存，与默认真实 Session 等价前置、固定双钟及返回／world／seq／回执语义对照；随机 nonce 需用可对照的确定性夹具，不比较无关锁 token 当业务差异。
- 真实单售签发或取消，验证根 sell 与子 layout 都被观测、根只计一次；再核全部十个覆盖实现确实 super 转发，不能以两个校准例代替其余方法的透明性源审。
- 四入口×8 键族（M／R／Esc／Enter／四箭头），四页中性控件同表；各键族独立基线，Enter／Esc 改层后不能仍假称后续在原层。K-F／K-B／逐节点可逆、四页往返、A 打开内部切 D 后仍回 A、回图后的箭头与多格设备 Enter 选择，均须连续实际输入。
- Space、echo／释放／修饰键、无焦点与环外焦点、节点失效／禁用分支另列；正常场景须完整五节点。原 E01／E02 活动状态、BUILD、布局方向键、确认方向键和取消／释放守护继续，不能因本项改动豁免。
- 研究合法 RP／科技正例、可退款 #1 单售正例各用独立合法档；不可卖掉 #1 后继续声称其它例仍“真实已选 #1”。签 nonce 位于确认按键窗口基线之前且保留原 trace。研究取消零根请求；未提交单售取消恰一次本 nonce 的根 sell_drop（内部 layout_drop 单列）；确认各恰一次真实 submit／sell_apply，按下＋释放不能触发两笔。
- [InformationShell `_apply_sale`:477](../../src/formal/ui/information_shell.gd:477) 在成功／queued，以及状态转为非 ready 的分支，已先 `_sale={}` 再关闭；[关闭处理:306](../../src/formal/ui/information_shell.gd:306) 只在 `_sale` 尚存在时 drop。**不能假定所有 queued／pending 关闭都会产生 drop**。只对真实可达 close 路径列 UI 用例；协议层 PENDING_TXN／QUEUED 拒绝可另做真实 Session 校准并明确层次，不手塞 `_sale` 伪造 UI。
- OptionButton 箭头及 popup 的 Enter／Esc 属原控件语义，保留主控现有例外。合成输入未真正打开 popup 时，该变体待验；本轮静态读源也不能证明原生窗口／OS 焦点或真人操作。

## 6. 交付界线与下一步

本轮只新增本文。产品／测试无改动，旧证据不改，无游戏／解析／测试运行，无新通过数量，无 M2 导出。原 `input-c3` 469／1 FAIL、Stage C 保留及 Stage D 未启动的状态不变。

实施前待统筹确认最终采用稿身份与独立复核结果；随后再按明确派工修改最小源码／测试、建新 run 验证。优先校准观察器与默认分支，确认透明性成立后再用其支撑 NAV 零请求判据。若出现类型／虚分派不兼容、队列来源不可关联或合同歧义，留证回报，不删观察、不直接改测试消错，不自行验收。
