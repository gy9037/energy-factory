# FT07 E02 Tab预期变更定点复核

日期：2026-10-19。**结论：保留。仅替换普通IDLE场景的`stay==map`有充分依据；提案§3.3／§4还须将“纯键盘回地图”及“入口持焦时地图热键隔离”列为最小产品补修和硬验收，不能仅改assert或登记缺口后记通过。** 问题清单为下列2项P2；其它旧不变量与守护保留。此结论不代统筹采用测试变更、不修改469/1、不关闭任务或放行M2。

## 固定身份与已核事实

- [提案](2026-10-19-FT07-E02-tab-expectation-delta.md)：**18,270B／131行**，SHA256 **`8118ce425021fef3e5d228eb643aacdc9881a4f095f35b59862e6e3de1ef4359`**；终检原件未变，另存[固定副本](FT07-E02-tab-independent-evidence-20261019/proposal.md)。以下“提案L”指该副本。
- 源码全部固定于 **`22b796da1767d6cc7c00b5b8d3aff1ef368b17e7`**，本审读取Git对象，保存主场景、地图、输入、信息页、scene及runner六份[源码副本](FT07-E02-tab-independent-evidence-20261019/source/src/formal/formal_main.gd)。正文源码行号均绑定该对象。未以并行HEAD替代固定源。
- runner **75,314B**，SHA256 **`9f9b450d8500e322028a07cf1ac9208ee4daf2084f72a74e054c003f41c1d895`**；与e6b4eb08对象逐字节一致。input-c3归档source中的runner、formal_main、field_view、information_shell四份也分别与固定Git对象逐字节一致；`fixed-input.json.snapshot_commit`吻合。
- 独立重算原result SHA **`ee9bd9263c717b2083c056294163d4bc371154a725a675c4fcf1ce7ae1d3a2fc`**，重数469行＝468真／1假，E01 **27/0**、E02 **35/1**。唯一假项为主场景Tab合取断言，detail=`Information_devices:<Button#291369911877> IDLE`。wrapper仍`pass=false / FAIL; STOP`，final-integrity仍pass=false；其中默认目录／输入完整性保护为真不改变功能失败。
- FT07清单SHA `3f2fed99edb45a1e23ec7140fe207014b5b20587eedadbd5f0a33f3adb47647b`、FT08 v0.2.1 SHA `eea2199b8b96ada6496c3d7eb53e1934199ba7e88d791d686f11b5316fb88084`均实算相符；读取[FT08采用记录](../decisions/2026-10-19-ft08-v021-adoption.md)。原始事实、哈希和计数见[facts.json](FT07-E02-tab-independent-evidence-20261019/facts.json)、[复核脚本](FT07-E02-tab-independent-evidence-20261019/audit_inputs.py)、[证据索引](FT07-E02-tab-independent-evidence-20261019/SHA256SUMS)。未使用作者意见替代独立判断。

## ①／② 变更依据及范围：认可

FT07原清单E02及L-08要求“Tab只焦点／不发经营命令”，没有要求每次Tab永远停留地图。已采用FT08 §2.2 L66明确四信息页入口可经Tab／Shift-Tab／Enter到达。固定runner L1271–1281却对普通主场景连续16次Tab／Shift-Tab都要求焦点等于地图，约束过强：**四入口从地图可达的焦点链不能同时保证每一步永远在地图。** 不要求每次Tab必须离图，也不固定16次后的终点；应改验完整可逆链与不变量。

提案L43–53正确拆分：仅替换`stay`，保留并分别输出`snap`、IDLE、原selection、底层cursor。原detail可独立证明焦点不在map，且显示终态IDLE；它没有逐项记录其余合取，不能反推其余全部为真。`snap`仅含seq/t/devices/coins，故需新增完整world、请求尝试和队列等观测，而非删除无副作用要求。

提案§3.1／§5对E01拖动、PRESS_DEVICE／MOVE_PREVIEW／KEY_MOVE／PAN、E02格键盘、布局与确认框的保留范围合适。固定源`formal_main:1231–1260`确有活动状态Tab吞入及顶层环绕；`information_shell:503–507`对信息页未处理地图热键封口，Enter/Tab留给Control。源码存在相应分支不等于按键消费已跑过。BUILD未纳入此次IDLE预期替换；不据本提案放宽它或重写所有旧`view.has_focus`断言。

## ③／④ 残留清单（按严重度）

### F07TAB-01／P2：固定源的普通返回路径没有通用纯键盘回图闭环

**位置：** 提案§3.3 L76–82、NAV-04 L93、下一步L128；源码`field_view:411`、`formal_main:484–486 / 1231–1243 / 1406–1407`及`information_shell:498–507`。

**已验证（静态）：** 地图为FOCUS_CLICK；信息页Esc关闭后，四个合法page始终命中`information_buttons[page].grab_focus()`，fallback到view并非普通返回路径。主场景IDLE没有自定义Tab回图分支；第二次Esc也没有“入口→地图焦点”分支。`h_cursor_ok()`要求`view.has_focus()`。Godot 4.7官方定义的FOCUS_CLICK不参与普通键盘焦点遍历；应用可另设明确返回逻辑，固定源中这条常规链尚未提供。[Godot Control焦点枚举](https://docs.godotengine.org/en/4.7/classes/class_control.html#enum-control-focusmode)。

因此已核链为“地图→入口→信息页→同入口”，未见其中不借鼠标的中性通用回图边。启动时、关闭另一个地图弹框、设备页先进入移动再取消等能调用view.grab_focus，均不足以证明此闭环：它们有额外前置／动作，在空图、无选中或readonly下也不能充当通用返回。**这是静态缺口判断，未冒称新运行实测失败。**

**处置与闭合标准：** 应列为本次新增导航接入的最小产品补修，建议仅在主图普通IDLE将地图与四入口纳入可逆焦点链，或由统筹明确采用等价的返回地图键盘路径；无需扩成所有旧按钮改造。保留Esc关闭信息页后的来源入口焦点也可以，但必须接得上真实回图路径。执行者交精确按键序列，NAV-01/04从产品初始焦点开始连续走完整环，四入口正反向均可到，回图后`view.has_focus`、原场／视口／selection／cursor正确，方向键及Enter可继续原格操作。**不能仅登记无障碍欠项便将NAV-04或E02记PASS。** 如暂不修，明确该项NOT PASS及承接责任，整体结论仍保留，豁免须另有统筹决定。

这里禁止的是驱动直接`grab_focus`伪造玩家到达；产品自己的焦点管理调用是正常实现机制。测试中途鼠标点击、pressed.emit或重挂载也不能替代这段连续键盘路径。

### F07TAB-02／P2：入口持焦时，M／Esc仍可落入地图处理

**位置：** 提案§3.1 L62、NAV-05 L94及可观测性L99；源码`formal_main:1264–1285`、`map_input:233–247 / 277–305 / 328–329`。

**静态反例：** ready、IDLE且已选真实设备，Tab到任一四入口、地图无焦点、无模态。若M事件未被入口控件消费，`_unhandled_key_input`仍无焦点门地调用`input.key`；M分支只查IDLE和非零selection，`begin_key_move`只补可编辑检查，便进入KEY_MOVE／产生预览。另一个独立Esc事件到同一fallback时，IDLE分支直接`h_select(0)`，清选择而非把焦点还给地图。方向键IDLE和Enter选机虽有`h_cursor_ok`，不能据此推论M／Esc也已保护。故无焦点反例不能只测箭头或selected=0。

这是源码可达分支及其前置的推断；具体Control消费／释放时序仍需真实InputEvent确认，旧469/1没有覆盖这些新前置，未计为旧结果新增失败。

**闭合标准：** 在地图未持焦时阻止此类地图动作落入，或将获采用的导航返回键先按UI导航消费，保持selection不被意外清除。需兼顾原已开始拖动／KEY_MOVE／PAN与释放／取消，不宜在整个MapInput顶端加一刀切焦点拒绝而破坏活动交互。NAV-05固定“已选真实#id、四入口各持焦、无信息页”与“信息页／内嵌确认持焦”两类，分别输入M、R、Esc、Enter和方向键；逐步记录IDLE／preview／anchor／cursor／selection、实际焦点及业务请求尝试。若Esc被采用为纯导航，断言只回焦、不清选／不取消经营交易；再回归GUARD-01/02。这里只要求补齐本次焦点迁移引入的边界，不新增经营快捷键。

## §4断言与可观测性的采用条件

| 组 | 独立判断／必须落实 |
| --- | --- |
| NAV-01 | 方向正确。两个方向分别从可复现起点遍历完整焦点链，四真实入口均进入、控件可见可用且焦点可辨；给每步focus_key／节点路径／事件。限定循环步数并断言确实结束；最终落某Button不足。与F07TAB-01连成闭环。 |
| NAV-02 | 保留完整world深拷贝／规范hash及原五项不变量，selected=0／真实#id两例。只比世界不变不能排除被拒请求，故请求尝试观测必须实际落地；不能以“工具未能观察”将强断言降级后仍记PASS。 |
| NAV-03/04 | 四入口各由真实键盘到达、完整Enter按下／释放打开对应page，检查无地图Enter穿透／无业务请求；Esc仅退顶层并恢复正确场、视口与来源焦点。F07TAB-01前提完成后，连续键盘回图再验方向键／Enter，不能靠信号或测试注焦。 |
| NAV-05 | 骨架合理，但须补F07TAB-02明确M／Esc及真实selection前置，不以仅箭头无cursor变化代表全部无焦点守护。控件自身合法导航／OptionButton仍可工作。 |
| GUARD-01/02 | 旧活动状态、E01拖动与E02布局／普通确认保留；补FT08内嵌确认、故障／只读适用状态。逐键检查顶层焦点、状态、预览、坐标及请求；Esc关闭层级与pending／队列不被当取消。 |
| FT08-NAV-LIVE | 独立样本正常推进经营秒，证明浏览不暂停；与固定时钟无副作用例分开，合法后台tick不得误计导航副作用。 |

提案L99–101指出的观测方向可用。旁路须记录真实提交入口的**调用尝试**，保留原实现／返回／错误传播，不用stub拦住请求后宣称零副作用；同时看FIFO、pending、I、现金侧车与世界基线。测试观察不能抢formal_main唯一take消费者或清空队列来改被测行为。若未拿到请求尝试，只能报告“世界未变、无请求未证”，相应强验收保持未通过。焦点／page／只读DTO变化可允许，不能拿整个Node快照代替世界，也不能忽略MapInput状态／预览。

## ⑤ 旧469/1与后续证据分账

**原469/1原样保留。** 接受旧stay预期过严不等于把现有失败改成成功，其它四项未分项记录也不能倒推。新测试须另固定源码／runner hash／run，列“原单条→新分项＋新增NAV／GUARD”对应及检查数；不得删除整个e02_tab、只减失败数或把469/1改写为469/0。原27/0、35/1及保护项事实见固定JSON；旧原生S10、C2／Windows／真人边界不被本合成E02覆盖。

最小回归沿提案§6：保留原E01及E02全部地图／模态／确认守护，加入NAV/GUARD并核实际产品补修影响；至少原1280×720 UI100和最窄UI150，受影响12档沿FT08既定矩阵。无需扩大重跑未变经营算法整轮；本审未启动任何运行。

本审开始工作树HEAD为`e031480f7108f410b1dffe42f3c8978ca0fd7bf2`；终检已由并行工作推进至`a1432e13919f9609416055069cf7696ec2106afa`，两次跟踪树均干净，结论始终绑定22b796da。只写指定报告及本审证据，不改产品、测试、提案、包或旧证据；不运行引擎／runner／游戏、不读用户档／默认档、不触碰实例；无commit／PR／关闭／采用。后端model/session未由工具提供，记未知。下一步由统筹固定§3.3最小路径与上述边界要求，安排最小源修正／新测试／新run；作者提案、独立静态复核、实际新运行分开。本次为复核完成通知，无需回复。
