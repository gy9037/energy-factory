# FT-08 E02 C2b-popup（bounded 170／0 PASS；交 review）

执行者：开发-Codex（临时接替 Claude）；登记模型 **GPT-6.1-Sol xhigh**，session **term_0facade5-de10-4e10-928c-00c1d2e35a05**（运行时档位无独立核实字段）。仅测试端点返修与有界补证，不代 PM／独立验收。

**固定新测试的 popup-only：170 检查／0 失败，final PASS。** 真实 PopupMenu 为嵌入窗口，实际 embedder 是 **/root Window**；从该 embedder 投递后，真实窗口信号证明 Down／Up／Esc 到达窗口入口。Down 焦点项 **0→1**，Up **1→0**；Esc 后 **popup=false／information=true**，地图／业务不变，trace **0→0**。

旧 matrix-01 **5016／1、final=false 原样保留**。本次不改产品，不重跑 qc／matrix／regression，不宣布 Stage C／D；F07MAT-01 是否闭合由统筹安排复核。

## 1. 固定版本、单文件范围与基线

测试源提交：**9738ab24fa8f3f5f3b40019e5b3b912e31eaeb38**，父源 **71366bd4bb530531871640c03c87f51635744050**。仅修改 tests/formal/ft07_e02_runner.gd，**+176／−19**；新文件 **27,647B／SHA256 bcfe8ea9a332e4d2fafd4925cd82f6fb09b33820cc905c1da7e774036706aaa3**。

- 旧 popup 直接 push_input 跳过 Window._input_from_window 的源码定位已由复核给出；原 matrix FAIL 是保留基线。本次按用户明确的 bounded 指令缩至 popup，不重复旧整轮，也不另猜产品缺陷。
- 新增 popup-only 入口、被动记录及实际 embedder 投递；matrix 分支仍调用同一 popup 变体，再接原有隐藏／释放／禁用节点守护。三种守护的原函数尾部逐字节保留。
- 产品、五 JSON、共享 ft07_ui_runner.gd／ft07_recording_session.gd 均不变。没有改变嵌入模式／force_native、grab_focus、手工 hide／close／emit、鼠标补路或原生输入。
- 新测试在不可达／原生路径会记录 NOT RUN 并保持 NOT PASS，不降低原行为期望；本轮实际路径可达，该不可达分支未执行。

新 run：[run-20261019T123620Z-e02-c2b-popup](evidence/ft08/run-20261019T123620Z-e02-c2b-popup/README.md)。git archive 固定 9738ab24、**零 overlay**；103 个 src／tests／content 文件等于固定源，全部快照文件前后 hash 相同。[source-binding](evidence/ft08/run-20261019T123620Z-e02-c2b-popup/source-binding.json)、[fixed-input](evidence/ft08/run-20261019T123620Z-e02-c2b-popup/fixed-input.json)与 [argv](evidence/ft08/run-20261019T123620Z-e02-c2b-popup/popup-01-argv.json)绑定实际执行；驱动只允许 popup runtime，renderer 开启，无 headless／原生输入。

## 2. 实际类型、embedder 与窗口入口

本轮从正常 boot 连续 Tab／Enter 打开设备页与类型筛选，使用真实 OptionButton.get_popup()，没有注焦。

| 项目 | 实测 |
| --- | --- |
| Popup 类型 | PopupMenu（Window 子类），实际路径在 TypeFilter 下 |
| 窗口模式 | is_embedded=true；force_native=false；is_native_menu=false；window_id=-1 |
| 场景 SubViewport | gui_embed_subwindows=false，无登记的 popup |
| 实际 embedder | **/root，class=Window，gui_embed_subwindows=true**；其 get_embedded_subwindows() 列表确实含该 PopupMenu 的实例 ID／路径 |
| 打开时窗口焦点 | popup.has_focus=true，root.has_focus=true；这是引擎窗口状态，不外推为 OS 前台／真人焦点 |
| 打开时控件焦点 | 场景 viewport 仍指向 TypeFilter；popup 内部控件焦点为空，焦点项=0 |
| Down／Up 后 | popup 内部 PopupMenuItems 控件获得焦点，焦点项实际 1／0 |
| Esc 后 | popup Window focus=false，内部控件焦点为空，TypeFilter 焦点保留，信息页仍在 |

实际 sender 通过祖先 Viewport 的 **已登记子窗成员关系**发现，而不是把场景 sv 改名当 embedder。引擎的 Window.get_embedder 为 C++ 内部接口，本测试没有假造该方法或设属性。

投递路径为 **实际 root embedder.push_input → 引擎 _sub_windows_forward_input → PopupMenu 的 Window._window_input → _input_from_window → window_input 信号**。同日志短 SHA ed1daf0bf 的本地官方源码解释该链：viewport.cpp:3205 转发到窗口入口；window.cpp:2004–2029 先调虚入口、再发 window_input；popup.cpp:44–49 处理 ui_cancel。文件 hash 见 [engine-route-sources](evidence/ft08/run-20261019T123620Z-e02-c2b-popup/engine-route-sources.json)。这是输入链依据，不冒称独立验证了引擎二进制构建来源。

## 3. 逐键接收、焦点及不变量

原始 [popup-events](evidence/ft08/run-20261019T123620Z-e02-c2b-popup/popup-01/popup-events.json)保存 opening 前后、实际窗口 ancestry／登记列表、窗口与控件焦点、六个 down/up 半事件、引擎信号回调、选择项、可见性、完整业务／地图身份及 trace 起止。

| 投递半事件 | popup window_input | 普通 embedder _input | 焦点项／结果 |
| --- | --- | --- | --- |
| Down/down | 1 | 0 | 0→1，真实 id_focused(1) |
| Down/up | 1 | 0 | 保持 1，popup／信息页仍开 |
| Up/down | 1 | 0 | 1→0，真实 id_focused(0) |
| Up/up | 1 | 0 | 保持 0，popup／信息页仍开 |
| Esc/down | 1 | 0 | 真实 popup_hide；popup=false，信息页=true |
| Esc/up | 0 | **1** | popup 已关闭，抬起回到 /root 普通 viewport；信息页保持打开 |

五条 window_input 是引擎真正发出的信号，回调只记录、不转发或手动 emit。Esc/up 不再送已关闭 popup；被动 Node._input 记录实际 root 普通接收。它不处理输入、不设置 handled、不改焦点或产品字段。六次投递都记录 sender、键码／physical keycode、pressed、同步 handled 及前后快照。

Down／Up 是焦点项浏览，OptionButton.selected 始终 **0**；本轮没有按 Enter 提交筛选，不将焦点移动冒称选择提交。Esc 正常关闭最上层 popup，未穿透关信息页或清地图选择。

每个半事件 **trace 0→0**，无任何 Session entry；完整 world／I／pending／layout_pending／queue／queue_id／cash_events 与地图 field／选择／状态／cursor／anchor／rot／Space／preview／origin／zoom 均相同。不是只比较世界 t 或余额。

[popup-proof-summary](evidence/ft08/run-20261019T123620Z-e02-c2b-popup/popup-proof-summary.json)逐项复算 sender 成员关系、五条窗口接收与一条普通接收、两次真实 id_focused、关闭与业务／地图不变量；[observer-runs](evidence/ft08/run-20261019T123620Z-e02-c2b-popup/popup-01/observer-runs.json)的唯一 required mount 实际绑定真实 Session 基类且健康，request-trace.jsonl 为空。本轮十包装动态覆盖为 **0**，不把健康总门等同于方法全执行。

## 4. 运行结果与截图

prepare、parse-popup-01（check-only）、popup-01、final 均 **PASS**；引擎记录 **1,813ms**，外层进程 **12.609s**，90s watchdog 未触发。正常 exit0，无脚本／解析／stderr 错误。

| 分组 | 检查／失败 |
| --- | --- |
| C2 setup | 4／0 |
| E02 popup | **165／0** |
| observer final gate | 1／0 |
| 合计 | **170／0** |

原 [result](evidence/ft08/run-20261019T123620Z-e02-c2b-popup/popup-01/result.json)、[variants](evidence/ft08/run-20261019T123620Z-e02-c2b-popup/popup-01/variants.json)、stdout／stderr／exit／argv／保护记录均归档。

[screens/](evidence/ft08/run-20261019T123620Z-e02-c2b-popup/popup-01/screens/)共 **9 张原 PNG**：before 的 sv；open／down／up／esc 各 sv＋实际 embedder。9 图的原 hash、PNG CRC／解压行长度／尺寸均复核通过，见 [screenshot-audit](evidence/ft08/run-20261019T123620Z-e02-c2b-popup/screenshot-audit.json)。执行者实际查看全部 9 图，见 visual-review.json。

其中 root/embedder 图显示 popup 的焦点高亮 0→1→0 与 Esc 后消失；sv 图显示设备信息页保持可见。**两个 viewport 分开捕获**：测试 root 的底图为空，场景在独立 SubViewport，不能把 root 图当作整个产品画面，也没有拼图冒充同一原生截图。该补证只针对 popup 路由和行为，不是整体页面视觉验收。

## 5. 保留、保护与引用身份差异

旧 **979 个索引成员**执行前后重算一致：包括 matrix 原 **5016／1／final=false／120 图**、QC 首轮 FAIL 与 r2 PASS、regression 19383／0、C2a 故障门及 C1／Stage C 原失败。本轮没有重写旧证据、没有把旧 matrix 结果转绿。

prepare／解析／popup 前后／final 互斥检查均无 Godot／Energy／EF-P5-TEST；真实 App 路径、固定 FT02 guard、sandbox-exec、独立 verification／scratch／日志；HOME 身份不改，自有 canary 的读写拒绝验证通过。默认保存根只核元数据、不读内容；默认根和 watched OS 路径元数据相同，固定源／不可写输入 hash 不变，进程结束。

引用稿有已发现的身份漂移：派工给出的 matrix-review 为 **11,740B／a374d3ff0e8d52f94f6a065e11c0a91b0abe7a274c73f5622ec896add051f8ba**；本地实际读到 **12,181B／b357cc66c3b638625bbcec12c72447f11c1b6737f833add85fbb1344a9e65df7**。观察副本与 [review-identity](evidence/ft08/run-20261019T123620Z-e02-c2b-popup/review-identity.json)归档，**不自动采用为新的合同版本**；本次范围直接来自用户明确的六项 bounded 指令。

提交前静态脚本的引用身份断言未过，但编排没有以该 exit_code 阻止后续仅测试源提交；这是执行编排遗漏，已回报，未标为引用核对通过。测试源随后固定、解析和有界运行通过；产品未改，后续依赖步骤显式检查退出码。身份差异与功能实绩分列，不混成一个 PASS。

## 6. 交接与限制

测试端点的不等价已在本次嵌入 popup 路径中修正并补齐接收／状态证据，**交 review**；不自行关闭 F07MAT-01 或 Stage C。

- 本轮只跑 popup；三种失效节点守护源码保留，未重跑。qc／12档matrix／regression 也未重跑，新测试 hash 上不冒称其全部复验。
- 产品不变；前批 regression 交付为 **71366bd4**（固定旧测试源，19383／0），不能混记为本轮新测试全量通过。
- 原生／真人／Windows、不可达／原生 fallback 分支未验；无 OS 输入或用户窗口要求。
- **Stage C 保留，Stage D 未启动，无 M2 包**。

下一步由统筹安排 PM／独立定点复核本次固定测试与证据。此次为结果通知，无需回复以重复授权本次运行。
