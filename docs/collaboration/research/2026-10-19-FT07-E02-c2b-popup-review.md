# FT-07 E02 C2b-popup：F07MAT-01 定点复核

2026-10-19。结论：**通过，F07MAT-01 定点闭合，未发现残留项。** 结论仅限固定新测试的嵌入 popup 输入路径与本次证据；旧 matrix-01 **5016／1、final=false** 保留，不改判旧运行，不代 Stage C／其它组／原生或真人验收。

复核角色未参与执行或 PM 首验。对照[前次 F07MAT-01 最小闭合标准](2026-10-19-FT07-E02-c2b-matrix-review.md)及本次统筹明确派工，只读核源码、原始记录与截图，独立重算哈希／状态。沿用 [code-review 技能](/Users/guoyong/.agents/skills/code-review/SKILL.md)的 Standards／Spec 两轴，不直接采用执行者 PASS。本轮未启动引擎、parser、runner、游戏或实窗，未读默认用户档内容；仅新增本报告及自己的复核证据，无产品／测试／被验资料修改，无 commit。

## 固定身份与证据实绩

- 测试源：`9738ab24fa8f3f5f3b40019e5b3b912e31eaeb38`，父 `71366bd4bb530531871640c03c87f51635744050`。差异仅 `tests/formal/ft07_e02_runner.gd`，**+176／−19**；**27,647B／SHA256 `bcfe8ea9a332e4d2fafd4925cd82f6fb09b33820cc905c1da7e774036706aaa3`**。
- 报告／证据：`1b98a38ec54d1d01a30e9bf09cc0e598ab9cf04d`；[执行者报告](../product/energy-factory-formal-f1/docs/verification/FT08-E02-C2b-popup.md)实际 **10,463B／SHA256 `3891837e3748608e99f7ebb19fe64cb0c5f5efe702671e284630c2d68423dd25`**，与派工完全一致。审查开始该 HEAD、跟踪树 clean。
- [新 run](../product/energy-factory-formal-f1/docs/verification/evidence/ft08/run-20261019T123620Z-e02-c2b-popup/README.md)：`run-20261019T123620Z-e02-c2b-popup`，零 overlay；103 个 src／tests／content 文件逐个对固定 Git，快照 1,407 文件重算通过。
- 原始 result 全部 rows 独立重数为 **170／0**：setup **4／0**、popup **165／0**、观察总门 **1／0**；exit0、final=true。parse-popup-01 只作编译证据，不计功能数量。
- 新索引 **80／80**、旧索引 **979／979** 成员全量重算，合计 **1,059／1,059** 通过；旧资料仅核保全，不重审其业务结论。独立脚本 **85／85** 一致性检查通过，见 [audit.py](FT07-E02-c2b-popup-independent-evidence-20261019/audit.py) 与 [facts.json](FT07-E02-c2b-popup-independent-evidence-20261019/facts.json)，不冒充新增游戏测试。

## Standards

**确定问题 0，未单列代码气味。**

测试提交未改产品、五 JSON、共用 UI runner 或 RecordingSession；交付提交仅新增报告／新证据。原三种隐藏／释放／禁用节点守护尾段逐字节保留。

新增被动 Node 与信号回调只读状态、追加取证数组；未设置 handled、转发事件、改变焦点或业务。没有强制嵌入／native 模式、驱动 grab_focus、鼠标补路、手动 hide／close／emit。没有用“不再测 Esc”或降低期望消错。

执行报告明确披露引用身份断言失败后编排仍继续，未把该静态检查标通过；此已知编排问题不由本次 F07MAT-01 功能复核代为关闭。详见末节身份说明。

## Spec

**F07MAT-01 的输入路由、实际效果、无副作用及新旧证据四条闭合线均满足；残留 0。**

### ① 真实 embedder 与引擎窗口入口已经补证

[固定 runner](FT07-E02-c2b-popup-independent-evidence-20261019/source/ft07_e02_runner.gd) `:327–354` 沿祖先 Viewport 的 `get_embedded_subwindows()` 查真实成员，没有假造 GDScript get_embedder 方法或把场景 sv 改名作为 sender；`:379–437` 正常 boot 后，连续 Tab／Enter 打开类型筛选，再由找到的实际 embedder 发送。

[原始 popup-events](../product/energy-factory-formal-f1/docs/verification/evidence/ft08/run-20261019T123620Z-e02-c2b-popup/popup-01/popup-events.json)交叉核对成立：

- PopupMenu **is_embedded=true／force_native=false／is_native_menu=false／window_id=-1**。
- 场景 SubViewport 的 embedding=false、登记列表空；**/root Window** 的 embedding=true，列表包含同一 popup 的 instance_id／完整路径；sender 的 class／path／instance_id 与该真实 root 一致。
- opening 前 TypeFilter 有真实控件焦点、popup 不可见；Enter 后 popup 可见并有窗口焦点，起始焦点项0。没有驱动抢焦点。
- `:390–396` 的 window_input／id_focused／lifecycle 回调仅记录；`:437` 从 root embedder 投递。五个原始接收记录均来自同一真实 popup、键码／physical keycode／pressed／事件tag一致；不是手动发信号。

这补上前轮“直注 popup 自身跳过 Window 虚入口”的缺口，与前审固定官方引擎源码解释的子窗转发链相符。引擎源码 hash 的引用身份已核到本地原副本；本轮仍不独立认证引擎二进制的编译来源。

### ② 六个半事件效果准确，Esc 未穿透关页

下表由原始半事件逐个重算；没有只采用派生 proof-summary：

| 输入 | popup window_input | root 普通 _input | 焦点项前→后 | popup／信息页 |
| --- | ---: | ---: | --- | --- |
| Down/down | 1 | 0 | 0→1 | true／true |
| Down/up | 1 | 0 | 1→1 | true／true |
| Up/down | 1 | 0 | 1→0 | true／true |
| Up/up | 1 | 0 | 0→0 | true／true |
| Esc/down | 1 | 0 | 0→−1 | false／true |
| Esc/up | 0 | 1 | −1→−1 | false／true |

两次真实 id_focused 信号依次为 **1、0**；popup_hide 绑定 **Esc/down**，并保留真实 about_to_popup。OptionButton.selected 始终0——此处是焦点浏览，不冒称按 Enter 提交了筛选。Esc 抬起时 popup 已隐藏，原始普通接收器 `/root` 收到该 release，信息页仍可见，不能要求已关闭 popup 再接一次 release。

源码 `:442–460` 保留真实接收／导航变化／“popup隐藏且信息页仍在”的硬断言；不可达路径仍会记 NOT PASS，未把正常关闭改为免责分支。不可达／原生 fallback 未在本次执行。

### ③ 完整业务／地图／trace 不变

六个半事件的 before／after 独立逐值比较，均与打开后的基线相同：完整 world、I、pending、layout_pending、queue、queue_id、非消费 cash 侧车；地图 field、两份 selection、MapInput状态、cursor／anchor／rot／Space／preview／origin／zoom。每半事件 trace **0→0**，最终也为0→0，无 Session entry，不只比较余额或 world.t。

唯一 required mount 的 observer／真实 Session 基类实际绑定、health=true、trace为空；注册／归档／required 均为1，最终总门通过。空 trace 与实际控件接收／焦点效果同时存在，避免把“根本没送进去”误作无副作用。十入口动态覆盖在本 run 为0，不外推它们都执行过。

### ④ 产品未改、原期望与旧 FAIL 保留

`git diff 9738ab24^ 9738ab24` 及固定源码核对支持“仅测试改动”；实际修正是 sender 与观测，不改产品补行为。旧 matrix 目录从 `0cf3dcb6` 到新交付无 Git 差异，205个归档成员 hash 仍匹配；原始 **5016／1、final=false** 未覆盖。新170／0是独立 bounded run，不能改写旧矩阵为5016／0。

### ⑤ 九张原图与文件身份可核

原 popup-events 中截图集合、磁盘 [screens](../product/energy-factory-formal-f1/docs/verification/evidence/ft08/run-20261019T123620Z-e02-c2b-popup/popup-01/screens/) 与清单恰好9张，全部 SHA256／PNG签名／chunk CRC／zlib行长度／1280×720尺寸通过。9个文件共6个不同 hash；同画面保留原字节，没有要求为去重而改图。

独立目视 **7个原文件，覆盖全部6种不同hash画面**：before-sv、open-sv、open/down/up/esc-embedder、esc-sv。root 图可见高亮0→1→0及关闭后消失；sv图保留设备页和TypeFilter。两个viewport分开捕获，root底图本来为空，**不是完整产品原生窗口截图**。同hash的down-sv／up-sv与open-sv一致，不虚报逐张独立目视，也不判整页内容完整视觉验收。

## 身份说明、保留边界与交接

执行报告已记录引用 matrix-review 派工身份 `11,740B／a374d3ff…f8ba` 与读到的末版 `12,181B／b357cc66…df7` 不同。后者是本独立角色前报告收尾追加并行 regression 提交边界后的实际定稿；**F07MAT-01判据未改**。本次采用用户明确列出的五项定点要求，不将漂移静态检查冒称成功。原静态断言失败但编排继续属于另列已知流程问题；本报告不为它出修复通过结论。

本次只闭合 **嵌入 popup 合成输入** 的 F07MAT-01。未重跑新测试 hash 上的 qc／12档 matrix／regression／三种失效节点；原生／真人／Windows、不可达／原生路径未验。**不自行关闭 Stage C、不启动 Stage D、不放行 M2**；后续由统筹按既定链复核终验。本次为完成通知，无需回复。

两轴统计：**Standards 0项新增确定问题／最严重：无；Spec 0项残留，F07MAT-01定点通过。**
