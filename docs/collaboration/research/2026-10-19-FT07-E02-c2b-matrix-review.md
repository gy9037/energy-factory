# FT-07 E02 C2b-matrix 定点独立复核

2026-10-19。结论：**保留；1 项 P2，popup 测试输入端点需返修／补证。** 本轮 **5016／1、final=false** 原样成立；12 档焦点矩阵／120 图及 16 mount 总门证据可核。现有 popup 直注与引擎窗口入口不等价，不能据该失败判产品缺陷，也不能直接补 `grab_focus`、删断言或改期望消错。正确路由后的产品行为仍待验；不判 Stage C 通过。

复核者未参与本轮执行或 PM 首验。依据[采用决策](../decisions/2026-10-19-ft07-e02-tab-expectation-v021.md)、[v0.2.1 §5.2／§7–8](2026-10-19-FT07-E02-tab-expectation-delta-v0.2.1.md)及本次派工；沿用 [code-review 技能](/Users/guoyong/.agents/skills/code-review/SKILL.md)分开核 Standards／Spec。本轮只读源码／Git／原始证据，独立 hash、PNG 解码及原图抽验，**未启动 Godot／runner／游戏／实窗，未读用户默认档内容，未改被验资料、产品或测试，无 commit**。

## 固定版本与方法

- 交付／审查开始 HEAD：`0cf3dcb6c2e831df11a3bc120ead2a4aca3e8b66`，起始跟踪树 clean。收尾曾观察到并行工作暂存的 `FT08-E02-C2b-regression.md` 及新 regression run，随后提交至 `71366bd4bb530531871640c03c87f51635744050`；仅记录路径边界，未读其结果或纳入本审。后者差异仅该报告／新 run，固定 matrix／产品／测试字节未变。
- 运行源：`574b51a39cf0dbe1f8f8cdfa25fba9bc181a74f1`；测试夹具源 `87a7790ba31fc4dfe370a2b778549ec1a40a0db7`。
- `git diff 574b51a3...0cf3dcb6` 仅新增本次报告及新 run，共 207 文件；src／tests／content／assets／project／场景／导出配置均无差异，旧证据未纳入改动。
- [原始 run](../product/energy-factory-formal-f1/docs/verification/evidence/ft08/run-20261019T120525Z-e02-c2b-matrix/README.md)：`run-20261019T120525Z-e02-c2b-matrix`。source-binding／零 overlay 与实际快照对应；103 个 src／tests／content 文件逐个对 Git，另重算 fixed-input 中 1,407 文件，均吻合。
- 本次 **205／205** 归档索引成员，旧 **527／527** 成员全量重算，合计 **732／732** 无大小／hash／集合路径问题。独立脚本 **211／211** 证据一致性检查通过；这是复算项目数，不是新增游戏功能检查数。见 [audit.py](FT07-E02-c2b-matrix-independent-evidence-20261019/audit.py)、[facts.json](FT07-E02-c2b-matrix-independent-evidence-20261019/facts.json)。
- 本次引擎日志为 `v4.7.2.stable.official.ed1daf0bf`。为判断 API 路径，另外只读取得同短 SHA 的官方 Godot 源码；固定 URL／本地副本见下文。未编译或执行这些源码，不将日志自报 SHA 等同于本轮独立验证二进制构建来源。

## Standards

**确定规范问题 0；本提交无源码改动，不强套代码气味。**

执行者将整体 FAIL、唯一失败、保护通过及未运行项分列；原 result／stderr／exit／trace／PNG／final=false 均保存。后处理 audit 首次 KeyError 与旧驱动保留，修正仅解包 trace 的 mount／record 外壳，没有改原始结果。16 个 required observer 健康没有抵消 popup 失败。

新旧证据、源码与输入保护边界可复算；报告对合成渲染、少量目视和原生／真人未验有明确限制。未发现已把 regression 未跑或 popup 未闭写成通过。发现的输入端点问题列于 Spec，不重复计为通用规范违规。

## Spec

### 已验证：12 档、120 图及观察总门的证据成立

[原 result](../product/energy-factory-formal-f1/docs/verification/evidence/ft08/run-20261019T120525Z-e02-c2b-matrix/matrix-01/result.json)的全部 rows 独立重数为 **5016／1**，分组与 summary 一致：setup **4／0**、12 matrix **4673／0**、variants **338／1**、observer final gate **1／0**。原进程 exit1，无脚本错误／watchdog；final=false 保留。唯一失败仍为 `popup Esc closes popup only`。

| 核项 | 独立结果及证据限度 |
| --- | --- |
| 12 档集合 | 1280×720／1920×1080 × UI100／125／150 × day／night，12 个唯一组合准确；地图缩放另记为 100%，未混作 UI 倍率 |
| 120 图集合 | 每档四入口＋四信息页＋研究／单售确认各一张，10 张；磁盘 PNG、矩阵记录及命名集合恰好对应，无缺图／额外冒算；86 个不同 hash 与执行者统计一致 |
| PNG／hash | 120 张逐个重算 SHA256，核 PNG 签名、全部 chunk CRC、IHDR 尺寸／格式及解压行长度，全部通过；未修改原图 |
| 焦点 bounds | 从原矩阵的 Rect2 字符串独立解析 x/y/w/h，120 个矩形均正面积、完全处于所记 viewport 中；focus key／inside／state 有对应。它证明所记录控件几何，不能独自证明焦点边框或所有内容视觉正确 |
| 非黑像素 | 原 Godot 网格采样每图 256–272 个非黑点。另用 ImageIO／CoreGraphics 独立解码全部 120 图为 RGBA8、同尺度网格重取 RGB，120 图均 >32，独立计数范围同为 256–272。见 [像素复算](FT07-E02-c2b-matrix-independent-evidence-20261019/png-pixels.json)；此为原 PNG 的解码，未重渲染 |
| 导航事件与请求 | 868 个常规完整 down/up 窗口及 baseline 齐；逐事件与对应 mount 原 trace 区间核对，actual／allowed UI 根一致。trace 96 行＝48 entry＋48 exit，全部配对；实际四种方法各12次（单售 issue/drop 及 layout 子调用） |
| 最终总门 | registered=archived=required=16，16 个实际 observer／真实 Session 基类绑定、health 全真，原 mount trace 拼接与96行原 request-trace完全一致；共用 runner 最终硬门真实执行 |

独立目视 **7 张原图**，覆盖两分辨率、三 UI 倍率、day/night、四信息页类型、入口焦点和两种确认。抽样中目标焦点框／取消按钮可见，确认面板与文字可辨；详见[抽样清单](FT07-E02-c2b-matrix-independent-evidence-20261019/visual-sample.json)。没有逐张目视120图，也没有验完所有文本、滚动区域或业务数据。比如 1920×1080/UI100/day 运营页图保留了焦点及少量控件文本，不能据非黑／bounds 将其判作完整页面内容验收。

本矩阵主要证明连续入口／开页／返回／确认取消和三种失效节点变体。没有研究提交／出售成交；没有运行 QC；不能代替本批未执行的完整 K／NAV-05／GUARD／原 E01/E02 regression。收尾看到的另批 regression 不属于此固定对象，尚未由本轮复核。

### P2／F07MAT-01：popup 测试直注跳过窗口键盘入口，期望未闭合

**判据：**采用稿 §5.2 要求 OptionButton popup 打开时，Esc 先只关最上层 popup，不穿透关页或清地图选择；方向键仍可操作筛选。该稿“合成输入根本未打开时单列待验”的条款不能用于本轮：这里已实际打开且关闭断言失败。

**原始事实（已验证）：**[固定 runner](FT07-E02-c2b-matrix-independent-evidence-20261019/source/tests/formal/ft07_e02_runner.gd) `:298–319` 通过真实 Tab／Enter 打开设备类型筛选；`popup.visible=true`。之后 `:311–315` 将 Down／Up／Esc 的 down/up **直接投给 popup 自己的 `push_input`**；最终 [variants](../product/energy-factory-formal-f1/docs/verification/evidence/ft08/run-20261019T120525Z-e02-c2b-matrix/matrix-01/variants.json) 为 `visible_after=true`。该 mount trace 为空且健康，地图身份未变。三键没有各自接收／选中项／处理状态记录，Esc 后页 visible 未独立保存，无 popup 截图；120 图属于前面的矩阵，不补这些缺项。

**本轮新增的静态定位依据：**

1. 官方同 SHA 的 [Window 源码](https://github.com/godotengine/godot/blob/ed1daf0bf/scene/main/window.cpp)（[下载副本](FT07-E02-c2b-matrix-independent-evidence-20261019/engine-sources/window.cpp)，本地 `:2004–2029`）先经窗口专用虚入口，再发窗口输入信号，最后才进入普通 viewport 输入。直接调用继承的 viewport 方法不等于走完整窗口入口。
2. [Popup 源码](https://github.com/godotengine/godot/blob/ed1daf0bf/scene/gui/popup.cpp)（[副本](FT07-E02-c2b-matrix-independent-evidence-20261019/engine-sources/popup.cpp) `:44–49`）在窗口虚入口处理 ui_cancel 并请求关闭；[PopupMenu 源码](https://github.com/godotengine/godot/blob/ed1daf0bf/scene/gui/popup_menu.cpp)（[副本](FT07-E02-c2b-matrix-independent-evidence-20261019/engine-sources/popup_menu.cpp) `:506–529,570`）也在该入口链处理上下导航。
3. [Viewport 源码](https://github.com/godotengine/godot/blob/ed1daf0bf/scene/main/viewport.cpp)（[副本](FT07-E02-c2b-matrix-independent-evidence-20261019/engine-sources/viewport.cpp) `:3489–3552`）的普通输入方法转发其嵌入子窗，或进入 input／GUI／unhandled 流程，**没有回调自身 Window 的那个虚入口**。同文件 `:3205` 显示，从真实 embedder 转发到其焦点子窗才会进入窗口入口链。

**归类与影响：**可以在源码层明确判定当前测试端点不等价，先作**测试侧输入路径返修／补证**；不再仅泛称“完全无从定位”。但本轮没有正确路由的运行对照，也没有证明实际 popup 的嵌入／原生窗口状态及焦点，故**产品正常或有缺陷仍待验**，不先要求改产品。给 popup 加 `grab_focus` 只可能改变焦点，不能让当前直注重新经过已跳过的窗口入口；它不能单独闭合本项。手工调用 hide／close、emit 关闭信号或直接设置可见性同样不能作为输入行为证据。

### 最小闭合标准（待统筹限定返修与新 run，不在本轮执行）

1. **保留 matrix-01 原始5016／1及final=false。** 只修新版本测试的事件投递／观测，不降低“popup隐藏、信息页仍在、地图／业务无动作”的期望。产品文件先保持不变。
2. 从正常 boot 连续 Tab／Enter 打开真实筛选，不由驱动注焦或鼠标补路。记录 popup 的 is_embedded／实际 embedder／窗口焦点、控件焦点及打开前后状态。若确为嵌入 popup，可验证从其真实 embedder 发送输入、由引擎转发到活动子窗的候选路径；**不能只把端点改个名字就认定正确**。若该运行实际是非嵌入／原生 popup，须找到获准且可证明到达窗口入口的通道；无法取得就继续待验，不伪装为嵌入或真人证据。
3. 逐键保存 down/up、实际窗口接收证据（如引擎真正发出的 window_input；不得手动 emit）、焦点项／选中项、popup.visible、information.visible、焦点归属、地图身份及请求 trace 起止。Down／Up 必须显示实际合法导航效果，随后 Esc 后 **popup=false、信息页=true**；无新增 Session 根、无地图误选／preview／cursor／世界／queue变化。必要时用同通道的裸 OptionButton 作校准；校准不能替代真实产品场景。
4. 新源 hash、新 run、原 result／逐键日志／截图／索引单列。保留三种来源失效变体守护；正确投递后仍不能按期望关闭、或穿透父页，才根据新证据限定最小产品修正及受影响回归。未取得这条完整链前，本项保持 P2 未闭；不只以“无请求／world未变”或补一张隐藏后的图代替。

## 边界与交接

本轮产品／测试／旧证据没有变更，独立重算支持原执行报告的失败保留和12档焦点证据。报告对 popup 失败不转绿是正确的；其“尚不能区分”的表述可由上述源码证据进一步收窄为“测试端点已发现不等价，正确路由后的产品行为待验”。

**本批未跑 regression，本轮不验并行 regression；popup修正后新run／原生／真人／Windows 未验。Stage C 继续保留，Stage D 未启动，不放行 M2。** 本复核只新增指定报告及自己的证据目录，无 commit；后续由统筹按既定链派工。完成通知，无需回复。

两轴统计：**Standards 0 项确定问题／最严重：无；Spec 1 项 P2（F07MAT-01，popup测试输入链与期望未闭），其余未运行范围不计通过。**
