# FT-07 E02 Tab 预期变更提案（只读核对）

2026-10-19；Codex PM。**结论：建议仅替换“主场景IDLE下每次Tab/Shift-Tab仍停在地图”的旧预期，补四信息入口键盘可达；无经营命令、无误选、光标坐标不变、模态／确认框防穿透继续是硬断言。** 这是预期变更提案，**待Codex独立复核、统筹记录采用后，由执行者改测试并出新run**；本稿不把当前469/1改称通过，不代实现验收、任务关闭或M2放行。

本轮只读源码和已有原始证据、只写本文件；未改产品／测试／固定合同／包／旧证据，未跑引擎／游戏／runner、未触游戏窗口，无commit／PR。实际后端model/session工具未提供，记未知。

研究根 `R=/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`；产品根 `P=R/product/energy-factory-formal-f1`。以下产品路径相对P，研究与decisions相对R；**所有源码行号固定于 `22b796da1767d6cc7c00b5b8d3aff1ef368b17e7` Git对象**，不以并行工作树新行号替代。

## 1. 已验证的对象与469/1事实

| 对象 | 固定身份／本轮核查 |
| --- | --- |
| 原FT07判据 | `research/2026-10-17-FT07-kickoff-checklist-v0.2.md:319,361`：E02格光标／Enter/M/方向键/R/Enter/Esc，**Tab只焦点、不发经营命令**；SHA256 `3f2fed99edb45a1e23ec7140fe207014b5b20587eedadbd5f0a33f3adb47647b`；`research/2026-10-17-FT07-kickoff-pm-review.md:88`同样保留UI焦点链 |
| 新已采用判据 | `research/2026-10-19-FT08-structure-outline-v0.2.1.md` §2.1/2.2、§11、V08-13；80940B，SHA256 `eea2199b8b96ada6496c3d7eb53e1934199ba7e88d791d686f11b5316fb88084`；采用记录 `decisions/2026-10-19-ft08-v021-adoption.md`，不改经营／地图操作规则 |
| 旧runner | `tests/formal/ft07_ui_runner.gd`在e6b4eb08与22b796da**字节相同**；SHA256 `9f9b450d8500e322028a07cf1ac9208ee4daf2084f72a74e054c003f41c1d895`。没有把已修改测试误当原回归 |
| 实际新run | `docs/verification/evidence/ft08/run-20261019T095000Z-input-c3/`；`fixed-input.json`的snapshot_commit为上述22b796da完整SHA。归档source中runner、formal_main、field_view、information_shell四份字节均与该Git对象吻合 |
| 原始结果 | 同run `reg-original-ft07ui/result.json`：**469 checks、1 failure，468条ok=true**；其SHA256 `ee9bd9263c717b2083c056294163d4bc371154a725a675c4fcf1ce7ae1d3a2fc`。E01=27/0、E02=35/1；不是本PM新跑结果 |
| 失败原文／detail | `id="E02"`，name见§2；`detail="Information_devices:<Button#291369911877> IDLE"`。实际终态焦点为设备信息入口，不是地图，足以解释旧stay条件为false |
| wrapper／保护 | 同run `reg-original-ft07ui-result.json`仍`pass=false,status="FAIL; STOP",469/1`；`final-integrity.json`仍pass=false，同时input_unchanged/defaults_identical_to_baseline/watched_os_paths_identical_to_baseline/home_canary_pass=true。**保护项真不等于功能已通过**，原FAIL保留 |

执行者`docs/verification/FT08-FT07-input-delta.md:5–16`还记录前轮源b165b9d7／details-c2有469/10及修源方向，属于历史。此处已核的是22b796da／input-c3原始469/1，不能改前轮或用后轮将其失败抹掉。

## 2. 旧断言原文及其适用边界

固定源码 `tests/formal/ft07_ui_runner.gd:1271–1281`：

```gdscript
## Tab only moves focus: never a command, never out of an open modal / confirm, arrows stay there.
func e02_tab(s1: String) -> void:
    var v = m.view
    var inp = m.input
    var c0: Vector2i = inp.cursor
    var stay := true
    for i in 16:
        tab(i >= 12)
        stay = stay and sv.gui_get_focus_owner() == v
    ok("main scene: Tab / Shift-Tab keep focus on the map, no command, nothing selected",
        stay and snap() == s1 and ist() == "IDLE" and m.selected == 0 and inp.cursor == c0, ...)
```

上段末尾`...`仅省略detail格式化，条件原文完整；原`ok`行在1280，条件在1281。`tab()`在1175–1182通过SubViewport.push_input发真正的Tab按下／释放（后4次带Shift），不是手工改焦点。`snap()`在236–237仅含seq/t/devices/coins，session时钟注入固定见194–198。

必须拆开看五个合取项：

| 旧条件 | 处置建议 |
| --- | --- |
| 每次`gui_get_focus_owner()==v` | **替换。** 旧主场景没有可Tab进入的四信息入口时的测试假设，新采用范围明确增加入口。FT07行为合同本来是“Tab只焦点”，没有永久禁止离开地图 |
| `snap()==s1` | 保留并补更完整的无业务副作用证明，见§4。不能因第一项过时一并删 |
| `ist()=="IDLE"` | 保留本fixture的IDLE前提与结果；不能把拖动／KEY_MOVE中的Tab也改成自由导航 |
| `m.selected==0` | 保留未选中fixture；再补已有选择时Tab不换ID，不把focus当设备selection |
| `inp.cursor==c0` | 保留潜在地图格坐标；焦点离图时可隐藏视觉光标，不能要求此时`v.kbd_cursor()`仍显示c0，也不能清底层坐标蒙混 |

**本轮证明边界：** 原始合取失败只记录统一detail，没有逐一输出其它四项。已核焦点部分必定不合旧预期，但不能据“唯一失败”反推该合取其它部分全真、四入口都可达或键盘回图已经通过；必须新断言拆开取证。

## 3. 新预期与当前实现的只读对应

### 3.1 合同已经要求、建议据此替换的部分

1. **主场景普通IDLE／无顶层模态：** Tab/Shift-Tab用于焦点导航，能双向到达区域／运营／研究／设备四个**真实可见可用入口**；只导航不打开页面、不发经营命令、不新选设备、不移格光标。
2. **入口上Enter：** 只打开该入口对应信息页，页面内有实际可见焦点；不同时触发地图Enter选机／放下／购买，不默认确认启用／研究／出售。进入页不是业务完成。
3. **信息页／确认框／布局已打开：** 焦点留当前顶层容器；信息页Esc回来源地图界面并按已有导航上下文还焦点／视口，嵌套确认Esc只关确认。旧地图上开的确认框Esc回地图焦点仍应成立，不能把所有close统一换成任意入口。
4. **地图有焦点时：** 原方向键格光标／Enter选整机／M移动／R／Enter提交／Esc取消不变；地图无焦点时方向键不能暗中移动地图格光标。地图focus、UI focus和device selection分开验证。
5. **浏览不暂停后台：** 固定时钟的无副作用子例必须世界不变；刻意推进真实测试时钟的另一个信息页子例则应正常经营，不用“世界不变”要求错误冻结模拟。

### 3.2 固定源的静态证据（不代实际新键盘测试）

| 代码位置@22b796da | 已核实现／影响 |
| --- | --- |
| `formal_main.gd:356–364` | 构造四个Button `Information_region/operations/research/devices`，稳定focus_key=`map/page/<page>`，pressed绑定_open_information；未设为旧按钮的FOCUS_NONE |
| `formal_main.gd:951–955` | _open_information做模态门禁、结束建造／focus_lost后打开页；这不是新经营命令。只读逻辑支持Enter应走页面路径，实际GUI按键消费须运行证据 |
| `information_shell.gd:170–182` | open/show_page显示目标页并`nav[page].grab_focus()`；`key_input:503–507`处理Esc并吞地图热键，Tab/Enter保留Control焦点动作 |
| `formal_main.gd:1231–1256` | GUI前处理Tab/方向键：主图PRESS_DEVICE/MOVE_PREVIEW/KEY_MOVE/PAN中的Tab先吞；顶层模态内环绕focus controls；布局自己的dview方向键保留、OptionButton方向键保留，其余模态方向键吞掉防落地图 |
| `formal_main.gd:477–486` | 普通confirm关闭：若信息页仍开则restore_focus，否则view.grab_focus；信息页关闭通常回对应信息入口，fallback到view。这是两种不同返回场景，不应把原confirm回图断言删除 |
| `field_view.gd:411`及`formal_main.gd:1406–1407` | 地图设置为FOCUS_CLICK，地图格键盘资格取view.has_focus。**源码不是“地图已加入新Tab循环”的证据**；回图键盘路径须独立验证，不能用测试grab_focus代替玩家操作 |

### 3.3 无障碍补充提案：地图可重新获得键盘焦点

**建议一并交独立复核的细化，尚未采用／未确认实现满足：** 四入口可达之后，纯键盘应能回到实际地图，继续原E02格操作。推荐把地图与四入口纳入一个可逆、可说明的导航闭环；也可沿已批准的明确“返回地图焦点”键盘路径，但必须提供真实按键步骤和可见焦点，不得靠鼠标或驱动`grab_focus()`完成所谓键盘返回。

不从FOCUS_CLICK这个静态枚举直接断言运行必不可达，不在本轮擅自规定引擎遍历实现／改FOCUS_ALL。当前信息页关闭回入口的静态路径**不能单独证明地图重获焦点**。因此只把旧`stay==map`改为“focus非null／落任一Button”还不充分；这项若新验证找不到路径，是需登记的键盘可达缺口，不能借本预期变更豁免。具体闭环／备选路径的采用和是否需要产品小修交独立复核／统筹，作者不先改源。

这只细化已有地图键盘与新入口可达性，不新增经营快捷键、重新绑定系统或要求所有旧FOCUS_NONE按钮本次全部改造。`docs/verification/FT-07.md:216`旧“主界面按钮FOCUS_NONE，Tab不可达”只能作当时局限；当前四个新入口已不适用该总括语，旧未改按钮仍按原限制分账。

## 4. 建议替代／补充断言（待复核后由执行者实施）

把原一条合取拆成下列可复核组，**不是删除E02或将469总数作为不可改变指标**。实际断言数量由拆分结果决定，交差分清单与新结果；旧469/1保持原状。

| 建议ID | 固定前提／实际输入 | 必须断言／证据 |
| --- | --- | --- |
| E02-NAV-01 四入口双向可达 | 新挂载IDLE，固定session时钟，无模态；先记录基线焦点，再以真实Tab/Shift-Tab遍历，不用pressed.emit/grab_focus跳到目标 | 正／反方向均实际遍历四入口，逐步记录focus_key/节点路径/visible/disabled/焦点可见。遍历有限并能退出，不硬套“16次最后某节点”；不能只证明最终Information_devices |
| E02-NAV-02 导航无副作用 | 每次Tab之后独立比较；未选中和预先选中真实#id各一个 | 无新增经营命令／队列／确认nonce／现金事件；完整world与保存seq/t/币RP/设备/场地/科技/救助不变；IDLE、selection原ID、inp.cursor原坐标，信息页仍未打开。焦点换入口不等于选择设备 |
| E02-NAV-03 Enter只开对应页 | 对四入口各经键盘到达后单次Enter，重置或独立夹具避免串状态 | page与入口一致、可见焦点在页内，无地图Enter穿透、无启用/研究/买卖等业务动作、选择与当前场上下文正确；不能仅用信号直接emit证明键盘激活 |
| E02-NAV-04 返回与地图复用 | 信息页Esc／返回后验证来源焦点与场视口；按§3.3经待采用的真实键盘路径回地图，再发一方向键／Enter | 回图界面不等于地图有焦点，需view.has_focus真实成立；格光标继续原坐标后按规则移动，Enter原整机选中行为仍有效。不要为掩盖路径缺失在中间强行grab_focus；该细化先交独立核 |
| E02-NAV-05 无地图焦点 | 焦点在四入口或信息页；发方向键／地图热键的适用子例 | 底层地图cursor/anchor/selection/布局不变；控件自己的合法导航可变化。信息页过滤OptionButton的方向键应仍能用，不把“防穿透”做成全部键盘失灵 |
| E02-GUARD-01 旧活动状态 | PRESS_DEVICE/MOVE_PREVIEW/KEY_MOVE/PAN的Tab／Shift-Tab，按原E01/E02夹具取点 | 不被新主入口抢焦取消持有／拖动／键移／平移；状态/预览锚/视口保持，原取消/释放/箭头经营语义不变。**IDLE导航新预期不扩大到这些状态**；BUILD未在本项静态拦截清单，不据本稿改其规则 |
| E02-GUARD-02 顶层模态 | 原布局／普通确认＋FT08信息页内嵌确认、只读／故障状态适用入口 | Tab/Shift-Tab仅在顶层可用控件；箭头不落主图，布局dview自己的箭头仍有效；Esc只关顶层、不确认、不取消已排队/保存候选；原业务与地图坐标守恒逐项保留 |
| FT08-NAV-LIVE 后台守护 | 独立可经营样本、信息页打开，真实推进一个或多个测试经营秒 | 后台按真实规则继续；UI导航不发送额外业务命令，不能为无副作用测试暂停业务。归FT08对应整合case，可引用同源证据，不冒认本旧runner已测 |

**无命令证据不能只靠snap：** 原snap只比较seq/t/devices/coins，既未覆盖RP／fields，也无法排除“发了一个被拒命令所以world未变”。建议测试端旁路计数／记录现有真实提交入口（submit、layout_apply/sell_apply/new_round等）的**调用尝试**，不替换真实返回、不吞掉错误；再与原队列/pending/I及cash基线、完整可信world深拷贝／规范hash比较。若测试环境无法观察请求尝试，明确“仅证世界无变化、未证无请求”，不得冒称更强断言已过。

无副作用比较用同一可信边界／session时钟固定，排除启动自动加载／恢复；不在真实后台推进时把合法tick视作Tab副作用。UI page/focus/派生DTO的只读缓存变化允许，不应拿整个Node状态hash代替经营world。

## 5. E02和E01必须保留的旧守护／现有证据

| 固定runner行／既有断言 | 处置／input-c3原始结果 |
| --- | --- |
| 1197–1215 地图无焦点无cursor、有焦点首箭头／逐格／边界跟随 | **保留**。改主场景Tab不能使无焦点箭头仍操控地图或让地图键盘能力消失；这组现旧证据未报失败 |
| 1216–1225 多格任一格Enter选整机／空地清选 | **保留**。新入口Enter需新增防串，不替换这组地图Enter |
| 1231–1267 M/箭头/R/Enter/Esc与鼠标接管 | **保留**。KEY_MOVE期间Tab不能离焦取消；不以导航变更移除按键提交／取消与cursor_rides验证 |
| 1282–1294 布局初始draft焦点、Tab/Shift-Tab不出弹框、draft箭头不动主图 | **原断言保留**；本run相应ok=true，包括`layout modal: Tab / Shift-Tab stay inside it, no command` |
| 1298–1315 草稿拖动方向键吞、焦点与预览保持、Esc取消／重开无cursor | **保留**；`draft drag: arrows swallowed, focus and the move preview kept`原结果true。主入口可Tab不解释草稿拖动失焦 |
| 1319–1333 普通确认Tab及四箭头不出、主cursor不动、无命令、Esc回map | **原断言保留**；本run`confirm: Tab and arrows stay inside it; the map cursor does not move; no command`及`Esc closes the confirm and the map gets focus back`均true。这个fixture从map开确认，所以回map仍正确 |
| E01 1091–1100 拖动中箭头/Tab/滚轮/中键 | **原断言保留**；本runok=true，detail为MOVE_PREVIEW且focus=true。22b796da已修源的这部分不能再标“测试预期过时” |

22b796da差分仅涉及formal_main GUI前Tab/方向键保护及information_shell确认底色；本稿只对主场景IDLE焦点假设给变更提案，不为其中任何产品修改作整体通过结论。其余468条ok=true是原始运行事实，后续若改源／改焦点链仍须实际回归确认，不保证永久不受影响。

## 6. 对无障碍、旧FT07证据和后续复验的影响

- **影响范围可收窄到E02主场景焦点预期及新增导航交叉守护。** E02格键盘/模态、E01拖动/取消、D01–D05/S8等原合同不被替代。不要用搜索替换把所有`view.has_focus`或“返回地图”断言删掉。
- 旧FT07各固定源/包/合成输入证据仍保留其当时边界，当前FT08增加四入口后要说明测试与合同版本差异。旧FT07报告及input-c3的FAIL不回写；采用后新测试/新源/新run单列，附旧→新断言对应及新增数，不能“豁免1项”后直接宣称469/0。
- **无障碍未由此完成：** 四入口正反可达、焦点视觉与纯键盘回地图、页面内Tab/Enter/Esc和内嵌确认必须真实按键验证；不能用旧FOCUS_NONE局限豁免新入口。181份focus资产未接不等于通用可见焦点可省，原生／真人／Windows／系统快捷键仍未由本合成run验证。
- 最小复验建议：原FT07 UI runner原E01/E02模态守护完整保留，在新source中跑更新后的runner及新增导航组；FT08已有页面／确认输入用例按影响面复跑，至少覆盖1280×720 UI100原E02基线及最窄UI150、主题／1920等沿V08-13完整12档的受影响矩阵。新增cases如单独驱动需与同一源绑定，不能只跑一条绿结果即放行整个FT08。
- 不要求为此次预期细化重跑整轮P1–P4或未变算法全矩阵；若真实输入守卫/取消/保存行为改变，按实际diff补相应守护。旧S10整体NOT PASS、e02/e01s/真人未验及C2转FT11等记录原样保留；这个E02是合成runner章节，不等于原生S10 e02已验。

## 7. 待独立复核／执行者下一步（本稿不分派）

1. Codex定点核：旧`stay==map`与新采用四入口可达冲突是否成立；替换仅限IDLE部分，其它四不变量和模态/拖动守护不得删。
2. 核§3.3地图纯键盘返回细化与§4断言/可观测性；若要求补产品焦点路径，单列最小改动和理由，不能让执行者仅改assert掩盖可达缺口；本稿不先指定引擎实现或假定已修。
3. 通过并由统筹记录后，执行者才更新测试／必要的最小源变更和对应报告，固定新SHA／新run，保留原469/1与前轮失败。测试变更、产品输入修复、合成运行复验、原生／用户证据分别列。

**产品意见：** 有依据的旧预期定点替代可推进，尚不构成当前实现全部输入通过；地图键盘返回／复合断言剩余不变量仍需新证据。**协作结果：** 读取实际固定源码和raw确认469/1，作者未改测试来抹失败；已采用新合同／待采用具体细化／未验证运行分开。本次为提案交付通知，无需用户重答已定四页需求；后续由统筹安排独立核与执行者改测。
