# FT-07 E02 Tab预期变更 v0.2.1：存量队列与新UI请求分账

2026-10-19；Codex PM。**本版只收口v0.2独立复核残留的一项P2：已有队列续执行与新UI请求分账。** 两项焦点补修／守卫设计沿用，不重开四页需求或Session行为。主焦点方案已获设计复核接受不等于已实现；本稿待Codex仅核§6分账子条款，再由统筹记录采用。旧469/1、S10/C2及其它未验均不翻绿，不关闭任务／放行M2。

本轮另存本研究文件，v0.2原件保留31,003B／628fd5bd…a559不改，不改产品／测试／包／旧证据，不运行游戏／引擎／runner、不触碰窗口，无commit／PR／分派。文中的代码接线与测试步骤均是**未来实施要求**。作者后端精确model/session工具未提供，记未知。

研究根 `R=/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`；产品根 `P=R/product/energy-factory-formal-f1`。下文产品路径相对P，其余相对R。源码判断始终绑定 **22b796da1767d6cc7c00b5b8d3aff1ef368b17e7**，不以并行HEAD代替。

## 1. 固定输入与本版修订范围

| 输入 | 身份／本版使用边界 |
| --- | --- |
| v0.2审中观察稿／本版底稿 | `research/2026-10-19-FT07-E02-tab-expectation-delta-v0.2.md`；31,003B，SHA256 `628fd5bdb73f22988aa5a7a9b80caa06361672781ee319fbfa6d98dfdb9ea559`；只复制成新版本，不再改此原件；观察稿未自动采用 |
| 本轮独立复核 | `research/2026-10-19-FT07-E02-v02-recheck.md`；11834B／SHA256 `959f857b13d0dee739cb97ea4c5ec50964cd281b278637a2efbe8151386684c3`；终判绑定派工副本28,769B／`357f44ef7f92de5fd3146cc1b102abbdc2f1de2e3265a1648db571b6453dd64f`，保留项仅§6队列分账；不以628观察稿覆盖357的保留结论 |
| 父提案 | `research/2026-10-19-FT07-E02-tab-expectation-delta.md`；18270B，SHA256 `8118ce425021fef3e5d228eb643aacdc9881a4f095f35b59862e6e3de1ef4359`；保留原字节，不能拿其中较弱的“缺口登记／观测不足”替代本版硬门 |
| 独立复核 | `research/2026-10-19-FT07-E02-tab-delta-recheck.md`；统筹简报给11391B／dbc0d4dd…a618，本轮实际读取为11463B／`ed9877af6ffcb3145b066cd4554d1af2363aad7ef965efe4bd0b0200e111b30d`，**此为v0.2当时身份记录；本轮复核的`prior-review-identity-note.json`已解释仅末段终检HEAD更正、两项正文不变，详见本轮独立复核，不回写旧件**；正文两项与本轮用户指令一致，按两项授权修订，不扩审或回写评审。F07TAB-01普通返回无通用键盘回图边；F07TAB-02入口持焦时M/Esc可落入地图。本版逐项响应 |
| 已采用范围 | FT08 v0.2.1 §2.2／V08-13，SHA256 `eea2199b8b96ada6496c3d7eb53e1934199ba7e88d791d686f11b5316fb88084`及`decisions/2026-10-19-ft08-v021-adoption.md`；FT07 E02/L-08仍要求Tab只焦点、不发经营动作，未要求每次Tab停图 |
| 原runner／原run | `tests/formal/ft07_ui_runner.gd:1271–1281`，e6至22b字节未变；原断言原文 `main scene: Tab / Shift-Tab keep focus on the map, no command, nothing selected`。原input-c3的469/1、E01 27/0、E02 35/1及FAIL均保留，见§8 |
| 本版选择 | 主控在GUI前管理**普通IDLE的固定五节点Tab环**，保留地图FOCUS_CLICK；加入口非焦点IDLE热键隔离＋最终MapInput fallback守卫；用透明真实Session观察器落实“请求尝试”证据。**没有把两P2改为低优先后置项** |

父稿关于其它地图／模态／经营规则、旧证据分账、FT08整合、原生／真人／Windows边界继续适用；本版对不确定的导航细化作出单一选择，不要求用户重答四页需求，不扩成所有旧按钮的无障碍重做。

## 2. 已核源事实与最小影响面

| 固定源位置@22b | 静态事实／因此需修的位置 |
| --- | --- |
| `src/formal/formal_main.gd:235–248` | boot用Session.new、session_hook后start，最后由**产品自己**view.grab_focus；测试可从该真实初始焦点开始，不需驱动注焦 |
| 同文件`:356–364,484–486` | 四主入口及map/page/*键存在；信息页关闭按当前page回入口、不是通用回地图。源方需要明确返回入口，再连上Tab环 |
| `src/formal/ui/field_view.gd:411,509–514` | 地图FOCUS_CLICK；失焦会调用MapInput.focus_lost，重获焦点重绘。单改地图FOCUS_ALL并依赖引擎猜序可能牵动方向键，**本版不选此方案** |
| `formal_main.gd:1231–1256` | 已在GUI前保护活动状态Tab／顶层模态Tab和方向键；**保留其优先级**，只在无模态的IDLE分支接五节点环与入口热键保护 |
| 同文件`:1264–1285` | 模态先路由，之后目前无焦点门地调用input.key；应在该最终fallback前加IDLE焦点门，不能把整个MapInput开头一刀切拒绝 |
| `map_input.gd:236–247,277–305` | M在IDLE/已选设备时可进入KEY_MOVE，Esc在IDLE直接清selection；箭头/Enter的局部h_cursor_ok不足以保护M/Esc。MapInput原活动操作不改 |
| `information_shell.gd:291–312,456–495,503–507` | 信息页吞地图热键，确认取消可能真实调用sell_drop_nonce；确认Enter可能合法submit/sell_apply。**模态的合法UI请求须明列，不可全部要求零，也不可宽松允许任意请求** |

建议真正实施的产品影响面仅：**formal_main.gd**（焦点环／返回入口上下文／IDLE守卫／一个默认透明Session工厂测试缝）；保持FieldView、MapInput、Session经营／保存主体不动。测试侧增加RecordingSession子类及新导航组、拆旧合取断言。若执行者发现必须动更多源，先给具体原因和等价影响面，不借本稿重写输入系统。

## 3. F07TAB-01：确定的中性、可逆键盘回图闭环

### 3.1 产品行为选定

固定顺序 **M → A → O → R → D → M**：

| 符号 | 实际Control／稳定身份 |
| --- | --- |
| M | main.view（FieldView）；记录时映射为map/field，不依赖临时实例号 |
| A | information_buttons[region]，map/page/region，区域 |
| O | information_buttons[operations]，map/page/operations，运营 |
| R | information_buttons[research]，map/page/research，研究 |
| D | information_buttons[devices]，map/page/devices，设备 |

1. 主控在 `_input` **GUI遍历前**，仅无顶层模态、MapInput为IDLE、可信世界／地图可见时接管无Ctrl/Alt/Meta的Tab／Shift-Tab；普通Tab走+1，Shift-Tab走−1，按该五节点序列环绕。每次非echo按下走一格并标handled；echo吞而不重复走，释放不触发第二次迁移。其它修饰组合不新设经营快捷键。
2. 五节点使用**当前真实Control引用**，过滤不可见／已释放／disabled节点；正常主场景及readonly可浏览场景应有地图＋四入口全部有效，缺任何应有节点在相应case失败，不以过滤掩盖未接入口。没有可信世界的阻断页不启用此环，保留其原键盘行为。
3. 当前focus在环内则按索引走；无focus但地图场景仍合法时，首次Tab定位M，首次Shift-Tab定位D；不自动发任何经营动作。焦点位于其它控件时不劫持该控件自己的遍历，保持原GUI行为，另测其回接，不扩造全应用focus表。
4. 由**产品主控响应真实按键**调用目标Control.grab_focus是正常实现；禁止的是驱动在序列中grab_focus、鼠标点击、pressed.emit、重挂载补回焦点。地图仍保持FOCUS_CLICK，Tab进入地图由此显式管理，不依赖其普通GUI可遍历性。
5. 导航只改UI焦点／可见焦点反馈：不改field／selection／inp.cursor或anchor／world／优先，不新建预览、nonce、队列或保存。地图失焦时视觉格框可隐藏，底层坐标保留；回图后依原规则继续。
6. 信息页Enter打开时在主控记**本次来源入口key**（仅UI内存、单一值）；内部切到另一页也不改此来源。Esc／“返回地图”关闭页后回该仍有效来源入口，若来源失效才回M；不沿当前page误换原来源。嵌套确认Esc只关确认并回页内原控件，不能提前使用主入口返回上下文。
7. **主场景入口上的Esc不作为回图键。** 它在本次IDLE隔离中是中性无动作，保持原selection；通用回图已由五节点Tab环提供。地图实际有焦点时Esc仍按旧E02清选／取消，不能全局禁用Esc。

### 3.2 精确输入序列（全部真实按下＋释放）

共同前置：合法隔离档、无顶层模态、IDLE，产品boot自行把focus给M。每序列从实际初始M连续走，**中途不靠驱动注焦／鼠标／重挂载**；分别覆盖空图、未选、已选真实#id及readonly可浏览场景。各独立序列可以各自新挂载，不能在一条失败序列中重挂载掩断链。

| 用例 | 连续按键／期望focus轨迹 |
| --- | --- |
| K-F 正向整环 | Tab×5：M→A→O→R→D→M；每步记录真实focus，四入口各经过一次、末步回图 |
| K-B 反向整环 | Shift-Tab×5：M→D→R→O→A→M；不允许默认键盘遍历永远困在四按钮 |
| K-PAIR 可逆 | 对环上每节点，Tab再Shift-Tab回原节点；反向再正向同理，五节点全部覆盖，不改变选择或格坐标 |
| K-A 页面往返 | M，Tab→A，Enter→区域页焦点，Esc→A，Tab×4→M；或Esc后Shift-Tab×1→M |
| K-O 页面往返 | M，Tab×2→O，Enter→运营页，Esc→O，Tab×3→M；反向返回为Shift-Tab×2 |
| K-R 页面往返 | M，Tab×3→R，Enter→研究页，Esc→R，Tab×2→M；反向返回为Shift-Tab×3 |
| K-D 页面往返 | M，Tab×4→D，Enter→设备页，Esc→D，Tab×1→M；反向返回为Shift-Tab×4 |
| K-SOURCE 跨页仍回真来源 | M→A→Enter；在页内仅用Tab/Enter切到设备页；Esc必须回**A**，不因当前page=devices回D；再Shift-Tab→M。记录内部控件链，不发任何设备动作 |
| K-RESUME 地图原能力 | K-F/K-B/页面往返实际回M后，view.has_focus为真；方向键按原格步进，Enter在G1任一占格仍选整机。有既存格cursor时从原坐标继续；无cursor时沿首箭头放到视口中心旧规则 |

没有selected或readonly时也必须K-F/K-B/K页面往返可行，不许以“先点设备移动再取消”当回图方法。真实焦点可见／按钮可达是硬条件；纯静态设置环顺序、测试直接调用导航helper或只记录最终D均不合格。

## 4. F07TAB-02：最小源守卫及活动状态兼容

### 4.1 主控两道边界（不改MapInput原动作）

**第一道：GUI前只拦新入口会漏入地图的中性热键。** 保留当前顶层模态判断与活动状态Tab保护。`active==null && input.st==IDLE && focus在四个主入口`时，对无Ctrl/Alt/Meta的M/R/Esc/四箭头／Space按下标handled并返回，不给地图，也不换焦点／清选／起预览。Tab走§3环；**Enter留给入口Control正常激活页面**，不能提前一并吞掉。信息页／嵌套确认／布局的M/Esc/Enter不走这一分支，仍由其真实顶层处理。

入口的方向键在此定义为中性不操作地图／不跨节点，主入口移动焦点用Tab／Shift-Tab；信息页内OptionButton原生方向键**仍正常**，不把“隔离地图”扩成全UI方向键失效。

**第二道：`_unhandled_key_input`原有模态分支之后、最终`input.key(...)`之前，加** `input.st==IDLE && !view.has_focus()` 的焦点拒绝，直接返回，不调用MapInput、不抢焦点、不改变selection。保留session/world/input有效性检查。这会挡住未被Control消费的Enter等fallback，也覆盖其它非地图焦点的IDLE漏入；它位于GUI之后，不挡住控件自己的合法Enter／文字编辑。

下列是**接线次序示意，非本轮写入的产品代码**：先定顶层模态并保其路由；无模态才判断活动状态Tab保护；然后仅IDLE做五节点Tab环／四入口中性热键隔离。`_unhandled_key_input`仍先跑原模态分支，最后才做IDLE且无map焦点的拒绝，再沿原参数调用input.key。GUI前处理不得把Enter或模态Esc一起吃掉；GUI后拒绝也不能让PRESS_DEVICE/MOVE_PREVIEW/KEY_MOVE/PAN丢原取消／释放。

两道守卫不向Session发任何新命令，也不在MapInput.key函数顶部加全局focus判断。Space／按键释放不能留下锁存：地图FOCUS_EXIT已调用focus_lost清space，既有释放／真实失焦收尾仍有效；新增守卫不把旧活动状态的释放丢掉。执行者必须按实际事件优先级实现，不能只在测试里忽略M/Esc。

### 4.2 状态分流表（守卫不得一刀切）

| 前提／MapInput状态 | Tab／Shift-Tab | M/R/Esc/Enter/方向键与释放 |
| --- | --- | --- |
| 无模态、IDLE、map有焦点 | §3环迁出／迁回 | 原地图选择／格光标／M进入KEY_MOVE／R适用性／Esc不变；事件不得被新增入口处理抢走 |
| 无模态、IDLE、四入口持焦 | §3环 | M/R/Esc/箭头/Space中性；Enter只开对应页。未处理fallback不进MapInput，既有#id必须保持 |
| 无模态、IDLE、其它非map焦点 | 保留其GUI规则 | GUI先处理；落到最终fallback时拒绝地图动作，不主动改其它控件焦点 |
| PRESS_DEVICE／MOVE_PREVIEW／KEY_MOVE／PAN | 原22b GUI前吞Tab，不能迁入口导致失焦取消 | **不受新增IDLE拒绝影响**，保留原拖动/键移/平移的R、方向键、Enter、取消／鼠标或Space释放语义；按原用例实际分支验证，不臆造每个状态都同样响应所有键 |
| 真窗口／应用失焦 | 不以新Tab环擅自抢回窗口 | 原focus_lost清理／取消保持；取消后回IDLE，后续无map焦点不能从M/Esc偷偷启动新操作 |
| 信息页／内嵌确认／布局／普通确认／恢复层 | 当前**顶层**内循环 | 沿原模态路由；布局dview方向键继续操作其草稿；页内OptionButton可用；其它箭头不落主图。Esc只关顶层；合法确认请求见§6允许表 |
| BUILD | 不纳本次IDLE环替代，不改其现有规则 | 本版不重定义建造键；原BUILD相关回归保留，若实际diff破坏则返修，不能拿本导航变更豁免 |

## 5. NAV-05硬反例矩阵（含真实selection）

### 5.1 共同夹具／逐键隔离

- 使用实际合法隔离档中的真实G1 #1，设备正常、可编辑；通过产品boot的M焦点与原E02 `cursor_to`**实际方向键／Enter**选中它，确认main.selected/view.selected均为1且MapInput=IDLE。cursor_to只可计算步数后发键，不可赋cursor／selection或注焦。
- 到每个四入口用§3真实Tab链。每键族M、R、Esc、Enter、Left/Right/Up/Down **各自独立子例／独立基线**；Enter/Esc会变层，不能串在一例里后还声称后续键仍从相同前置开始。正向／反向遍历均有样本，未选中/空图另做对照，但不能代替selected=#1。
- 每步记录输入按下／释放、modifier/echo、投递前后focus_key／层／page／view.has_focus、selection两份、MapInput.st/preview/anchor/rot/cursor/space、场id/视口、可信worldhash与请求trace区间；不只截末态。UI等待有限帧至完成稳定边界，不用重置焦点／状态帮通过。

### 5.2 上下文×键族的明确预期

| 上下文 | M／R | Esc | Enter | 四箭头 |
| --- | --- | --- | --- | --- |
| 四主入口各持焦、map无焦点、selected=#1、IDLE | 仍IDLE、无新preview／anchor／旋转、#1保留、无任何请求尝试 | 焦点仍该入口、#1保留；**不得清选／隐式回图／取消交易**；无请求 | 仅打开对应信息页／页内焦点，map仍未误选／进入KEY_MOVE；无业务请求。观察完整按下/释放防页内二次激活 | 主入口中性、map cursor/selection/视口不变、无请求；不能靠“箭头本来有h_cursor_ok”省M/Esc |
| 四信息页、页内中性导航／返回控件持焦，保留selected=#1 | 不传地图，页可保持；无请求 | 只关页回原来源入口，#1/field/cursor/视口保留；无请求 | 仅该中性控件的导航／返回作用；不点业务按钮，不能产生业务请求 | 主地图不动；页面控件合法导航依既有合同；不能整体禁掉页内合法方向键 |
| 设备页筛选OptionButton持焦 | 不传地图；原控件合法输入可保留 | 按真实最上层处理：若下拉popup开则先关popup，不穿透再关页或清map选择 | 下拉选择是UI过滤而非地图Enter；选中设备若被过滤隐藏沿原“失效不选下一台”规则，不凭此改世界 | 原筛选选择能变化，但主cursor/anchor/布局不动；日志标popup/控件层，不将其正常动作算地图请求 |
| 页内“研究确认”取消按钮持焦、主地图仍选#1 | 仍此确认内，无MapInput变化、无请求 | 只关确认，研究页保留／回源控件；无submit／无经济变化 | 在取消按钮上只取消：无业务请求；在**确认按钮**上的独立正例必须真实submit研究一次，见§6 | 顶层确认焦点不越界，主cursor/#1不动，无请求 |
| 页内“单售确认”取消按钮持焦、目标为当前真实#1 | 同上，不意外移机／旋转或出售 | 只结束未提交确认：允许对本nonce的**一次根sell_drop_nonce**及其真实内部转发，不准sell_apply／其它业务；world/#1不变 | 取消按钮同Esc；确认按钮上的独立正例仅对显示#1产生一次根sell_apply、保存／退款沿真规则，不能再出地图Enter或第二笔 | 仅顶层确认，无MapInput/目标改变，无请求；不以合法取消请求允许任意操作 |

单售正例使用**独立合法可退款档**，不能卖完#1还拿其余子例当“已选真实#1”；打开确认时签nonce发生在基线之前并保留trace，不能把这个正常签发与按键窗口混淆。研究正例的科技/RP由合法夹具声明，结果是实际提交不是stub。HALTED/pending或queued关闭查看的追加守护：若真实close路径尝试drop，只允许本nonce一次根drop且按原PENDING_TXN／QUEUED拒绝保持交易，不假称取消了已接纳业务。

NAV-05结果必须给四入口×8键族（M/R/Esc/Enter/四箭头）逐项表；四页中性控件同表；两类内嵌确认分别覆盖。总数以实际适用组合列明，不能用若干截图或selected=0的一例替代。popup若平台未由合成输入真实打开，标该变体待验，不能把未测项合并成PASS。

## 6. 请求尝试观测的落地方案（硬门，不能降级）

### 6.1 选定实现：真实Session透明子类＋一个默认工厂缝

固定源FormalMain.boot在235行直接`Session.new()`，现session_hook在实例创建之后调用，**不能只说“接hook就已经能观察所有请求”**。选定：formal_main增加未export、无CLI入口的可选`session_factory: Callable`（或等效同一测试注入名），默认无效时仍构造原Session；验证驱动沿原autostart=false挂载，在boot前设置它，返回 `RecordingSession extends真实Session`。现session_hook仍在创建后/start前按原顺序注入双钟，formal_main依然唯一take消费者。产品默认路径不用记录器，不改变Session算法／保存／队列，也不加载任意用户脚本。

测试子类只放tests/或新run驱动源中，构造和所有业务实现继承原Session。覆盖下列**全部**公开副作用入口，在**第一行、任何状态/参数拒绝之前**记录entry，然后原参数转发`super.<same_method>`，原样返回原结果／传播原错误；不得替换成返回成功／失败的stub，不得阻止真实方法执行。若子类不兼容真实Session类型或无法透明转发，这是需返修的实现问题，**不准删观测后通过**。

| 必须观察的方法@22b | 本意／不能漏的分支 |
| --- | --- |
| submit(cmd,args) | 所有建造/移位/研究/切换/维修/购地/启用，含HALTED/readonly/参数拒绝前的尝试 |
| layout_issue_nonce / layout_drop_nonce / layout_apply | 确认I变更、旧收据重放、排队与实际交易尝试 |
| sell_issue_nonce / sell_drop_nonce / sell_apply | FT08单售根请求；其内部若转发layout方法亦记录子调用，不能错当两个用户交易 |
| new_round / retry / takeover | 重开/保存重试/接管的意外热键路径，含void真实转发，不改锁或结果语义 |

layout_quote/sell_quote/field_enable_quote/observation_view/cash_events等只读方法可有单独查询计数，但**不混入零业务请求的计数**；正常看页允许只读查询。新增实际源若出现其它副作用公开入口，执行者先补覆盖映射并固定hash，不在未记录状态直接沿本表称全部可观察。

### 6.2 Trace格式／有界与校准

每次入口记录 `{case_id,event_id,call_serial,root_id,depth,origin,queue_id,method,args_summary,phase}`，phase=entry；真实返回再记同身份exit/result_summary，含ok/reason_codes/queued（若有）。root_id由最外层调用建立，内部super路径再次经其它覆盖入口时depth+1；保留原始全部记录，不按方法名去重。args仅fid、id、操作种类、有效nonce/qk或规范摘要，不写凭据／默认档路径／整个world／大数组。每子例最多4096条，溢出／缺exit／observer未绑定／event_id无法关联**立即使该子例NOT PASS**，不静默丢旧条。

驱动先确认实际m.session.get_script为RecordingSession、其继承的真实Session源hash与该run固定源一致，工厂默认分支仍为原Session；不得仅存在一个未接入的日志对象。新run存观察器源hash、覆盖方法列表与每例baseline/end offsets。按键观察窗口含完整按下、释放及处理所需帧，不在按下后立刻清记录漏释放触发。

**强制正向校准（另一个独立隔离档／case，不能污染NAV基线）：**

1. 真实submit已是当前值的priority，按原规则被PRIORITY_SAME拒绝，world不变但entry/exit必须记录**一次根请求**；证明“被拒尝试”可见。
2. 真实submit改到另一个priority，应产生真实候选／保存及场地值变化，记录一次根请求并与原真实Session对照结果一致；证明记录器不是只记日志／伪造返回而跳过super。另保留一条单售签发或取消的实际嵌套根/子trace，证明不误双计用户请求。
3. NAV各“零请求”子例必须真实trace区间为空；若记录器根本未生效，上述校准先失败，不能靠空列表PASS。静态源审逐个确认10个方法实际super转发，运行校准不是其余方法可以stub的许可。

### 6.2.1 零请求NAV与存量queued严格分例

**零请求NAV前置硬门：** 除固定双钟，还必须只读断言Session无已有`_queue`、无pending保存候选／`layout_pending`、`_job_kind==""`（无online或batch job）、无进行中恢复批次；记录基线状态及`_queue_id`。等待真实作业自然完成后再建立基线，不能清队列／丢候选／改作业字段来造空。单售普通未决确认可以有本例自身签发的I，但不是pending保存；其允许取消动作另按§6.3，不混入零请求例。校准与存量队列另用隔离case。

NAV窗口仍含按下、释放及正常处理帧。固定双钟并不冻结已有job或queue，故前置不满足时该次零请求NAV **NOT PASS／需重建合法前置**，不能把随后真实续执行当热键新请求，亦不能忽略记录而PASS。

### 6.2.2 透明_run_queued上下文与身份匹配

仅测试RecordingSession额外覆盖真实`_run_queued()`：**只读peek当前队首**，在观察器自身有界上下文中记`drain_id`、原`queue_id=e.id`、`kind`、`field`、`nonce=e.n`、`quote_key=e.qk`及操作摘要／摘要hash，随后**立即调用一次`super._run_queued()`**。原方法仍唯一pop并执行。返回后记录真实续调用结果及原队列结果的非消费快照，恢复观察器自身上下文。不得await、先pop、重排／清队列、暂停pump、改`_draining`／时钟／业务字段、另调apply代执行，或用记录条件阻止super；观测异常留存并使测试失败，不改变业务分支。上下文与trace沿用每例4096条上限，溢出不得丢弃后PASS。

固定源依据：`session.gd:450–463`在原方法pop后再次调用submit／layout_apply／new_round；`:875–878`即使钟不动也可在后续帧自然drain。子类只在这个真实原方法的动态调用范围内把续调用标为`origin=queue`；退出即撤销该观察上下文，**不能仅因_draining=true就豁免**。同步子调用继承origin与queue_id，但异步drain创建自己的root_id，另用`accepted_root_id`关联早先接受的根，不能伪装为早先sell_apply仍在同步栈内。

每条queue根必须同时匹配**关闭基线已经存在的同一queue_id＋nonce＋field／qk／操作身份**，关联真实QUEUED接受返回和结果。至少一个必交例选择真实单售／布局交易，不能用无nonce的另一命令替代。单售最初可为`origin=ui`的sell_apply→嵌套layout_apply接受；延后实际入口是`origin=queue`的layout_apply，方法名不同但同nonce／qk／原I中的目标#id，不能要求再调sell_apply。匹配失败仍记录实际origin=queue并判NOT PASS，不归为“旧交易可忽略”。

关闭事件引发的新根一律`origin=ui`，包括被拒尝试；普通同步嵌套不另计UI根。`event_id`记录实际触发事件；异步queue用独立drain事件关联`close_case_id`及接受事件，不冒充关闭键触发。直接校准调用与setup单列上下文／offset，不能混入按键UI计数。未能判明来源则NOT PASS，不猜来源。

### 6.2.3 可达关闭路径：0或1次UI根，HALTED候选冻结

**QC-Q0（新run必交，存量queued正向归属）：** 在真实合法S1多帧online作业期间，经真实单售确认取得QUEUED回执；在该同步输入返回后、下一次自然pump前只读记录基线：队首为刚接受的唯一原交易（同queue_id／nonce／qk／#id）、接受trace、I摘要、world/seq/t、job状态、信息页／确认框／`_sale`状态及原`_queue_id`。不能直接写_queue、伪造回执，或额外阻塞pump来保留窗口；夹具未真的queued即不满足本例，不能拿普通成功冒充。随后通过真实可达Esc／关闭路径结束查看，记录完整按下／释放和自然帧，让原job完成、原queue按原规则执行。

固定源`information_shell.gd:477–495`在queued／成功或非ready失败后**先清_sale再close**，所以这次确认关闭及随后信息页关闭的正常路径是 **UI根0**；不得恢复_sale／重新签发nonce来制造drop。设置基线前的原sell_apply接受另有setup offset，不计作关闭期间的新请求。若确认框已自动关，明确写“确认已自动关闭→关闭信息页”，不能谎称又取消了该交易。

**QC-Q1／QC-H1（仅真实可达才适用）：** 若实际源与输入序列证明关闭时仍保留同一基线nonce，`_confirmation_closed:306–312`可发 **恰1个UI根sell_drop_nonce**，其layout_drop_nonce是嵌套子调用。queued应按真实返回拒绝QUEUED，pending应拒绝PENDING_TXN（`session.gd:497–502`）；不能撤销／重发。须交触发路径、关闭前_sale与顶层路由证据。正常queued路径没有_sale就按QC-Q0的0判，不能为凑1次补调drop；未证实可达的1次分支列“不适用／未证明”，不伪报运行PASS，也不阻塞已具备的QC-Q0取证。

**QC-H0（真实HALTED pending守护）：** 用既有合法保存失败夹具形成候选，基线记录pending／layout_pending的nonce、候选及receipt摘要、I、world/seq与保存故障。关闭查看只按真实顶层路径，正常_sale已清路径为UI根0；若恢复层不允许关闭，测按键被该层处理且候选不变，披露未发生关闭。观察窗口不发retry／takeover／new_round，**HALTED pending候选及身份冻结**，关闭不能清除／更换／提交候选。真实保留_sale的1次路径按上条原样拒绝；不得绕开恢复层造可达性。

“队列保留”只指**关闭不撤销／不重发**：原项可自然出队；窗口内不得新增UI apply、不得新建queue项（原_queue_id不增加），每个原id的续执行及结果均逐条关联。不要求队列长度恒定或world永远不动。可成交且保存成功则只原交易的一次成交／退款；真实规则拒绝则无该交易提交；真实保存失败则进入原HALTED路径。合法job与原交易造成的world变化另记，不能为凑“成功”跳过qk重校验或重发。单靠队列最后空／world未变不足以证明无重复请求。

### 6.2.4 新run必须交的分账证据

| 证据（新run内建议文件名） | 必须能复核的内容／失败线 |
| --- | --- |
| `nav-request-baselines.json` | 各零请求例无queue／pending／job／恢复批次，双钟、world身份、trace起止offset；前置缺项不得PASS |
| `queue-close-baseline.json`＋`request-trace.jsonl` | 至少一条QC-Q0真实QUEUED接受、原id／nonce／field／qk／目标与原I摘要；接受区间和关闭区间分开，0或1按可达路径预先固定而非结果后放宽 |
| `queue-drain-trace.jsonl`＋`queue-attribution.json` | 原队首peek→立即super→真实续入口／原返回与结果→同id身份映射；异步独立root_id与accepted_root_id，原_queue_id前后不增；不得抢主控take或只凭相同方法名归属 |
| `halted-close-before-after.json` | 原pending候选／nonce／receipt／I／world身份保持；真实路由与0／1根判据，不能以普通ready取消代替HALTED |
| `request-calibrations.json`＋原始trace | §6.2的真实priority拒绝、成功／默认Session对照、单售签发或取消的同步嵌套校准全部保留；missing／overflow／observer失联／来源不明即NOT PASS |

上述文件名为交付约定，**本轮只写提案，尚无新run运行结果**。必须锁定新source／测试／RecordingSession hash及证据索引；至少一个实际QC-Q0与校准缺交时不能只交静态推演／脚注后认定请求硬门通过。Session经营、保存、队列与HALTED语义均不改；新run沿原隔离档／日志守卫及互斥纪律。

只读观测Queue/Pending/I/现金侧车：深拷贝现Session字段和既有非消费DTO/事件游标，不能调用take_command_results/take_recoveries抢主控结果，不清队列、不改nonce或世界帮通过。Session日志证明请求尝试；MapInput状态/preview/selection仍须单独测，因为**M起KEY_MOVE与Esc清选择可能完全不发Session请求**。

### 6.3 每类按键窗口的允许请求表

| 子例 | 允许根请求／补充不变量 |
| --- | --- |
| 主场景Tab/Shift-Tab；四入口M/R/Esc/箭头；入口Enter开页；页内中性导航 | **0**，包含被拒请求也必须0；world完整payload/seq/t/币RP/设备/土地/研究/救助、队列/pending/I、现金明细身份不变（固定双钟） |
| 页内／研究确认中性M/R/箭头；研究取消Esc/Enter | 0；只改合法UI层／焦点，主MapInput/selection不动 |
| 单售未决确认取消Esc/取消按钮Enter | 恰1根sell_drop_nonce，参数只能该冻结nonce；真实内部layout_drop_nonce作为子调用保留。world与#id不变、只释放自己的I；严禁sell_apply/submit/new_round |
| 研究确认按钮Enter | 恰1根submit(research,[显示的nid])，合法真实结果/保存；没有地图Enter/另一submit。按下/释放合起来只一笔 |
| 单售确认按钮Enter | 恰1根sell_apply(显示fid,#id,nonce,qk)；实际内部layout_apply为子调用，真实单次成交/保存/退款，不再冒出drop/submit/其它交易。若fixture前置导致拒绝/排队须按真实结果核，不能直接当合法成交正例通过 |
| 已queued/pending关闭查看（独立于零请求NAV） | **UI根按真实可达路径预定0或1**：QC-Q0／正常_sale已清关闭为0；仅实际保留同一nonce的QC-Q1／QC-H1允许1个被拒sell_drop_nonce（layout_drop为子）。自然drain单列origin=queue，只认基线原queue_id＋nonce／qk／操作身份；无新增UI apply／新queue项。HALTED pending冻结；详§6.2.1–6.2.4，不能事后按实测根数放宽 |
| 独立后台LIVE样本 | 无用户额外根命令；真实在线/自动维护不因看页暂停，允许按规则进度变化；与固定时钟零副作用case分账，不把合法tick当Tab副作用 |

不得只将“无请求未证”写进已PASS结果脚注：**无可用trace、覆盖遗漏、校准失败、缺返回或记录溢出时，NAV-02/NAV-05相关强判据为NOT PASS／待补，整体继续保留**。世界不变不能替代它；真请求可见也不能替代无误选／无新预览的状态断言。

## 7. 旧守护保留与新的最小复验包

### 7.1 只替换的旧假设

仅将runner1277–1281中普通IDLE“每次焦点都等map”的stay假设，改为§3实际五节点环；其snap/IDLE/原selection/底层cursor约束拆开输出，不连带删。新增加的trace、完整world和真实#id反例须落实，不允许只改name或排除失败行。

### 7.2 必须原样承接的路径

| 原组／固定行 | 新版不可豁免的内容 |
| --- | --- |
| E02 1197–1225 | 无map焦点无格光标；有焦点方向键/边界跟随、多格任一占格Enter选整机、空地清选。导航回图后也要这些能力可继续 |
| E02 1231–1267 | M→KEY_MOVE、方向键/R/Enter提交、Esc恢复cursor/不移动、鼠标接管；新增IDLE guard不能阻止已开始的键移 |
| E02 1282–1315 | 布局初始draft焦点／Tab和Shift-Tab圈内、dview自己箭头有效且不动主图、草稿拖动方向键吞／焦点不丢、取消／重开 |
| E02 1319–1333 | 地图开普通confirm的Tab/箭头留顶层、无命令/主cursor不动、Esc关闭后仍回map；不能统一改成任何入口即可 |
| E01 1091–1100及原完整E01 | PRESS_DEVICE／MOVE_PREVIEW中箭头/Tab/滚轮/中键不抢焦；合法/非法释放/离图/取消/缩放/6px+350ms规则原样，KEY_MOVE/PAN另给Tab+释放守护 |
| 新FT08交叉 | 信息页、筛选OptionButton/popup、内嵌确认／HALTED/readonly及预览边界；不改退款/qk/队列/I/存档/经营规则 |

最小新run应包含：

- **原FT07 UI runner保留完整E01/E02地图及模态子例**、替代合取的NAV拆分；新五节点连续K序列和所选真实#id的NAV-05全矩阵；GUARD-01/02活动状态／窗口真失焦取消后防新漏入。
- RecordingSession真实绑定／10方法源审／拒绝+成功校准／单售嵌套校准／各键区间请求trace，完整快照与MapInput/焦点日志；不能只交最终无差异world。
- 至少1280×720 UI100原E02基线与最窄UI150；受影响12档沿FT08 V08-13逐项继承或补证，焦点可见／可达真实截图、非黑像素与目视。UI倍率／地图缩放分开，不能以图片保存成功证明可操作。
- 默认工厂真Session与记录器子类在同样合法输入、真实返回和world效果的对照，证明观察缝不改产品行为；新增factory只供测试，不变经营API或保存协议。
- 固定源fullSHA／测试与observer hash／新run/argv/隔离HOME/verification与日志守卫／默认根仅元数据前后canary／互斥/结束清零／原始结果及SHA256SUMS。未授权窗口不启动；本轮没有运行。

不重跑未变经营算法整轮P1–P4，不要求把所有旧FOCUS_NONE按钮一起重做；若实际最小源diff超出上述输入/测试缝，按真实影响补守护。合成SubViewport输入仍不证明原生／真人／Windows或系统快捷键；旧S10 NOT PASS与C2/FT11承接不翻绿。popup／真窗口失焦的证据层次单列，不能把driver直接通知当真人动作。

## 8. 旧结果与固定交付纪律

派工357／审中628／本v0.2.1分版保留，不互相替换判定。前轮评审身份差异已由本轮独立复核解释，见§1；仍不改旧评审。独立再核仅绑定本新文件实际hash的§6队列分账子条款，不重开已获设计接受的焦点环与源守卫。

原证据根 `P/docs/verification/evidence/ft08/run-20261019T095000Z-input-c3/` 保留：

- `reg-original-ft07ui/result.json`：469 checks／1 failure，SHA256 `ee9bd9263c717b2083c056294163d4bc371154a725a675c4fcf1ce7ae1d3a2fc`；原唯一合取失败detail为Information_devices、IDLE，不能倒推剩余合取部分都真。
- wrapper的FAIL; STOP、final-integrity.pass=false不改；保护项为真只证其保护范围。旧E01=27/0、E02=35/1及原469检查中468条true保持原事实。
- 新源/新测试/新run另记录实际检查数和“旧1合取→新NAV/GUARD”的对应；**不能扣掉1失败、改写旧469/1为469/0、删整个e02_tab或只给豁免说明便写PASS**。

本v0.2.1另存新文件、不回写v0.2／父提案／独立报告；成稿后固定字节与SHA以交接回复为准。再修须另版，避免独立审期间同名稿变化。当前HEAD后来是否有文档提交不改变本稿固定22b来源，也不代表建议已经落地。

## 9. 两P2闭合线、责任与本轮状态

| 项 | 本版可供独立核的明确选择／实现后通过线 |
| --- | --- |
| F07TAB-01/P2 | §3主控固定五节点环＋来源入口；K-F/K-B/K-PAIR/四页往返/K-SOURCE/K-RESUME均连续真实按键走通；空/无选/真实#id/readonly都能中性回map。不靠测试注焦/鼠标/移动取消。失败是产品补修未闭，不能旧断言豁免 |
| F07TAB-02/P2 | §4仅IDLE的入口GUI前热键隔离＋最终fallback焦点门，保活动四状态／模态优先；§5 NAV-05真实#id×四入口/四页/内嵌确认分别测M/R/Esc/Enter/四箭头；§6请求attempt实际可见并正校准。无状态变化但有被拒请求仍失败 |

**下一步：** 交统筹以本稿完整hash安排Codex只核§6“已有队列续执行／新UI请求分账”子条款；本稿不自动采用。定点复核及采用后执行者按既定范围作最小源修正＋测试更新＋新run。若实现反馈无法透明观测或只能靠鼠标回图，回报具体阻塞并保持保留，不自行选弱化方案；本PM不派工/不验收关闭。

**本轮产品结果：** 完成队列分账子条款修订；来源／同一原id与nonce／可达0或1根／至少一条存量queued运行证据要求已写定，实际新run待执行。**协作结果：** 派工357／审中628／v0.2.1固定对象分账；v0.2保持不变，作者不自称独立通过，请求不可观察不降级PASS。尚未验证的是新源实际输入／trace／活动守护／原生等，不是另一个已确认运行失败。本次为提案交付通知，无需用户重答已定需求。

历史自查沿录：v0.2曾记录24项文档／表格代入检查，不算本轮新增运行。本v0.2.1只做版本隔离、§6分账条款与来源静态核对；实际项数与hash见交接，不运行产品／引擎／驱动，不代独立复核。
