# UI R3 中文候选 R3 · 独立验收

日期：2026-11-01，Asia/Shanghai；实际运行约 18:15–18:20。

## 1. 结论

**总体：needs-fix / 中文完整视觉验收不通过；包身份与已测试核心流程 PASS（有限范围）。**

本次实际启动了 release 中的 macOS 可执行文件，并用固定 Godot 加载候选目录中的 PCK 独立复跑既有驱动。不是只读取实现者报告。未发现已测试路径的崩溃、存档丢失或包身份不一致；但地貌、布局草稿仍明显未达到确认设计，不能用自动化全绿替代整体视觉通过。阻塞完整设计验收的缺口已列出，停止扩展测试，留交统筹决定范围/返修。

| 区域 | 结论 | 依据 |
|---|---|---|
| 候选身份 | PASS | SHA256SUMS 7/7；ZIP 内七个文件与候选 app 逐字节哈希一致 |
| 原生 app 首次进入 | PASS | 隔离新档，1280×720 客户区，2000 金币/0 设备/新手引导条/自动白天 |
| packaged first-run walkthrough | PASS | 本次独立运行 exit 0，47 checks / 0 failures |
| m1_package_probe | PASS | 本次 1280 与 1920 各 exit 0，23 checks / 0 failures |
| 保存→退出进程→重开 | PASS（有限） | release 可执行文件两个独立进程均 exit 0，8 台设备位置与科研优先保留，存档校验通过 |
| 旧 1.0.0 档 blocked | PASS | 实际加载复制旧档，blocked、无可信地图/余额，原 world 文件哈希不变 |
| 白天/夜晚 | PASS（有限） | 候选 PCK 分别以 day/night 启动，有实际昼夜截图；默认新档跟经营时间为白天 |
| 指定十页视觉抽查 | 部分 PASS；整体 FAIL | 下表逐页区分新截图、既有截图复核与未验证行为 |
| 性能 ≤3 秒 | FAIL（引用并复核已有测量） | 8h 13.652–14.400 s；未独立重测，不运行 8 小时补算 |

## 2. 固定对象与证据定位

以下路径缩写在全文唯一对应这些绝对路径：

- **R**：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`
- **P**：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2`
- **C**：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/release/2026-11-01_ui_r3_candidate_r3`
- **D**：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack`
- **E（本次新证据）**：`/private/var/folders/bx/rfrw3l4x1sl0yhnx6vb1j63h0000gp/T/opencode/ef-r3-acceptance-ca5vmu_o`
- **X（实现者既有导出证据）**：`P/docs/verification/evidence/ui-layout/r3-r3-export`
- **S（实现者既有矩阵）**：`P/docs/verification/evidence/ui-layout/r3s1/suite-r3r3`

本次只向项目写本报告。隔离存档、日志、既有驱动的原样副本及机器核对 JSON 在 E，未向产品或设计目录写测试脚本/截图。E 属临时目录，后续清理前需由统筹保留其中证据；本次未改产品证据目录。

产品来源：`e00d360488a1c007d38abb560484023aa26c8256`；报告提交后的工作树 HEAD 为 `1e4c90d7780143e3d1560c863bd9d8ad7728b424`，分支 `feature/ui-design-pack-r3`。运行对象始终是 C 的固定包，不用 HEAD 重新导出。

设计基准：`D/HANDOFF.md` 的 R3-income1 中文确认稿；A-01/A-05 使用 `pages-r3-income`，其余八页使用 `pages-r3`，未误用历史 `pages/actual` 作为当前产品。

### 包哈希（本次重新计算）

| 对象 | SHA-256 |
|---|---|
| `C/EnergyFactoryFormalF1.zip`（68,147,257 B，报告记录） | `5916595ab4a0a1439ad0493d25c64dfd0f850955a04ed856a8955c5978b1cc90` |
| `C/Energy Factory Formal Test.app/Contents/MacOS/Energy Factory Formal Test` | `eedfc501fca4389f560e2d43427b52eecb7765d5b742ecffa369e09c870ebb1f` |
| 同 app `Contents/Resources/Energy Factory Formal Test.pck` | `58750444a4ba42904c5b42dcfb5ece3070f16230b395d3b64baac5534756ddbb` |
| `C/demo-save/world-1.json` | `ba49316404ef1dfaa901e843ee96c8e2a770c78249c51598e5b62785915fb70f` |

执行 `shasum -a 256 -c SHA256SUMS.txt`，包括 README、KNOWN-ISSUES、demo README 的 7 项全部 OK。又读取 ZIP 成员并与 release app 对比，7/7 相同，含 executable、PCK、签名资源与 Info.plist。见 `E/identity.json`。未把同引擎 binary 哈希当成足以识别产品，PCK 也单独核验。

## 3. 实际运行与恢复

### 3.1 原生候选、新档和输入限制

直接执行 C 内的 app binary，参数 `--resolution 1280x720 --position 40,60 --log-file E/native1280.log ++ --verification-dir=E/native-save`，PID 8448。Orca 实际窗口为 1280×748，含 28 px 原生标题栏，客户区 1280×720；截图 `E/native1280-first.png`。自动主题首屏为白天，经营时钟约 06:03，2000 金币/0 研究点/0 设备、六段红色缺少提示、查看入门教程可见。

**原生点击未完成**：Orca 返回 `window_not_focused`，`--restore-window` 后仍被拒绝；换关闭按钮也未产生成功点击。因此不声称原生鼠标操作、设置按钮点击、原生关闭按钮通过。AppleScript quit 返回 -128（用户取消），该次退出不作为正常退出证据；之后确认该 PID 已退出。后续使用既有 packaged 驱动及独立进程的 `--quit-after 180` 有界正常退出完成可程序化验证，不把桌面焦点限制算成产品失败。

### 3.2 候选 PCK 独立复跑

引擎：`P/.tools/godot-macos/Godot.app/Contents/MacOS/Godot`，实算 SHA `c7cccbf8fb143e34e02fd6521e09be2c2b974f0d5db080b19071c9c570718ccf`，与 X 导出记录一致。使用 `--main-pack C/.../Energy Factory Formal Test.pck --script <E 内原样驱动副本> ++ --verification-dir=<E 下独立目录>`。并未加载源码工作树作为产品。

| 本次 run | 驱动来源 | exit / 结果 | 新证据 |
|---|---|---|---|
| probe 1280 | `P/builds/formal-f1/e00d3604/probe-driver/m1_package_probe.gd` | 0；23/0 | `E/probe/{argv.json,exit.json,out/result.json}` |
| walkthrough 1280 | `X/walk/driver/firstrun_walkthrough.gd` | 0；47/0 | `E/walk/{argv.json,exit.json,out/result.json}` |
| probe 1920 | 同一个 probe 原样副本 | 0；23/0 | `E/probe1920/{exit.json,out/result.json}` |
| content-100 blocked | `X/migration/open_probe.gd`，复制 `X/migration/content-100/save` | 0；state=blocked；world 哈希前后相等 | `E/blocked/{argv.json,result.json,screen.png}` |
| 演示档 day/night | 同 open_probe，分别复制 C/demo-save | 两次 0；state=ready | `E/demo1920/`、`E/demo1920-night/` |

probe 驱动 SHA：`6934940c1292d0433c70e5d750e3869f85029fa2ae0d4c270dee264d3c6278a0`；walkthrough：`76c7a84ef63182163d0524ea7c4e926fd73724d271cb76b701e0e8a59b677d29`。

走查实际覆盖新档→入门教程→逐张建筑卡→G1/C1/N1–N4/U1/R1→真实售电→区域/运营/设备/帮助→科研优先→T1-01 研究→E1 购买→保存与场景重建恢复。输入为 Godot 合成 Viewport 事件，部分关闭/确认为信号；科研积累虚拟时钟每帧推进 1 秒约 60 倍，其余按驱动实时时钟。**不是不熟悉游戏的真人首次玩家，也不是全程原生鼠标。**

驱动里的 `shutdown → Main 重建` 是同进程恢复，因此另做下一节跨进程验证。probe 内单纯 `view.set_art_theme("night")` 的截图实际仍可能被主场景主题刷新回 day，本次不将 `probe*/out/03-chain-night.png` 文件名视为夜景证据。夜景依据是独立 `--theme=night` run 的 `E/demo1920-night/screen.png`：蓝色场地与底栏夜晚均可见。

### 3.3 保存、退出和独立进程重开

复制本次 probe 建成的存档到 `E/native-cycle-save`。两次直接运行 C 内 binary（1920×1080、`--quit-after 180`、相同 verification-dir），第一次退出后才启动第二次，两个进程均 exit 0。Godot 有界正常退出及自动保存已发生；未冒称手点保存/关闭按钮。

| 项 | 第一次退出 | 第二次重开并退出 |
|---|---|---|
| 最新存档 | world-16.json | world-19.json |
| 世界 t | 131 | 137 |
| 金币（µC） | 1097600000 | 1103000000 |
| 研究点（µRP） | 76800000 | 80400000 |
| 设备 | 8 台 | 同 8 台，ID/种类/场地/坐标相同 |
| F01 策略 | research | research |
| payload SHA 验证 | PASS | PASS |

证据：`E/native-cycle-1/`、`E/native-cycle-2/` 的 result/log/world 文件，独立解包核对 `E/audit.json`。原生进程启动均指定隔离目录；本次未主动访问/写用户正式存档，未做正式存档前后全盘审计。结束时 `pgrep -fl 'Energy Factory Formal Test'` 无残留匹配进程。

## 4. 十个指定区域的设计抽查

每批最多四张，只看指定代表图，不宣称 942 图全目视。表中 **S1图**=`S/jobs/r3s1-shot/screens/<ID>-1280x720-100-day.png`，**S4图**=`S/jobs/r3s4-shot/screens/<ID>-1280x720-100-day.png`。所引用 A-02/A-03/A-09/SET-AUTO/T-06/LAY-01 六张图均按对应 `r3s1.json` 的 SHA 重新核过，6/6 相符，见 E/audit.json；这些是既有截图的独立目视，不是本次重新触发相同页面的证明。

| Page ID / 区域 | 结论 | 观察及差异 | 实际证据 |
|---|---|---|---|
| A-01 主界面 | 功能 PASS；完整视觉 FAIL | 真实售电出现 1.20/秒及递增累计；三卡、六段连续箭头可读。地图仍旧地貌，1920 有大面积纯色边；与确认设计连续地貌明显不同 | 新 `E/walk/out/03-chain-day.png`、`E/probe1920/out/02-chain-day.png`；对照 `D/pages-r3-income/A-01/mockup.png` |
| A-05 新档 | 首次进入 PASS；完整视觉 FAIL | 2000 金币、0 收入、0 设备、六段缺失、入门教程条均可见。用“查看入门教程”而非暗示 GUIDE 已实现，与后续任务约束一致；地貌差异同上 | 新 `E/native1280-first.png`；设计 `D/pages-r3-income/A-05/mockup.png` |
| A-09 blocked | PASS（拒绝进入与保留档） | 无地图/余额伪数据，显示不兼容原因及新开一局保留旧档；本次旧 world 字节不变。未实际确认新开一局 | 新 `E/blocked/screen.png`、result.json；S1图；设计 `D/pages-r3/A-09/mockup.png` |
| A-02 建造 | 核心 PASS；视觉限定 | 八种建筑通过卡片/地图建成。既有图的 22 类/四分类/三卡/取消确认/合法绿勾可见，G1 预览框围底座；警告框竖条压文字仍存在，P2 | 新 walk 47/0；S1图；设计 `D/pages-r3/A-02/mockup.png` |
| A-03 选中 | PASS（代表状态） | G1 金色底座框、其他建筑淡化、三卡、移动/暂停/升级可见；probe 真正选中并暂停/恢复通过。未验全部建筑遮挡 | 新 `E/probe/out/02-chain-day.png`、probe 23/0；S1图；设计 `D/pages-r3/A-03/mockup.png` |
| SET-AUTO | 视觉 PASS（有限）；交互未独立复跑 | 当前自动/100%/简体中文为金色，经营 06–18 时白天与无时钟回退说明明确。原生设置点击受焦点限制；设计金色关闭按钮仍未完全一致，但未见文字遮挡 | S1图；设计 `D/pages-r3/SET-AUTO/mockup.png`；默认自动行为见新档截图 |
| T-06 旧档确认 | 视觉 PASS；行为未独立复跑 | 标题、备份目录、失败尝试回滚并显示实际位置、返回/确认可见，没有笼统保证失败必然恢复。使用真实 blocked 背景优于设计的演示地图背景；未点击确认、未做备份失败注入 | S1图；设计 `D/pages-r3/T-06/mockup.png` |
| H01 帮助 | PASS（代表页） | 本次打开/关闭通过；十四主题、H01 正文、来源页/定位/标已读按钮可读，没有本张裁字。未独立点击定位和已读 | 新 `E/walk/out/03f-help.png`；设计 `D/pages-r3/H01/mockup.png` |
| REG-LIST 区域 | 导航 PASS；地貌视觉 FAIL | 本次打开/返回通过，六卡和条件按钮可见。F03–F06 为逐格图，F01/F02 也不是确认的连续景观；不是最终视觉 | 新 `E/walk/out/03b-region.png`；设计 `D/pages-r3/REG-LIST/mockup.png` |
| LAY-01 草稿 | FAIL（完整设计，P1） | 仍全屏旧式布局、单行代号/C 建筑按钮、长报价列表；设计的两行建筑卡、采购余额卡、预测发电/售电/收入、常驻可建✓未完成。已有“草稿未应用/经营继续”、供电路径，但不足以声明本页设计落地 | S4图；设计 `D/pages-r3/LAY-01/mockup.png`；未独立操作草稿应用 |

1920×1080 新渲染见 `E/probe1920/out/01-initial.png`、02-chain-day.png 及 `E/demo1920{,-night}/screen.png`；1280 见 native1280-first 和 probe/walk。day/night 演示档会按实际离线时间补算约 3191/3196 秒，出现自动结果卡，**不是健康新档，也不能用此时 0 收入误判收入功能**。本次没有跑 8h 场景。

## 5. P1 / P2 与交付阻塞

严重度口径：P1 阻止“已按确认中文设计完成”的整体结论；P2 可局部修正或明确接受的偏差，不等于核心流程不可运行。以下地貌/预测等是已披露依赖，不归咎于实现者偷偷遗漏，也不隐含授权实现新契约。

| ID | 等级 | 问题 / 状态 | 后续验收条件 |
|---|---|---|---|
| AC-R3-01 | P1 | A 主场地及 REG-LIST 未达到确认地貌，1920 实际地图外有大块纯色留边；生产分层在 HANDOFF/任务中原已标未完成 | 统筹明确本候选只验 UI 功能的限定，或交付地貌生产层并复验；不能称整体效果稿落地 |
| AC-R3-02 | P1 | LAY-01 结构仍旧版，预测与常驻合法提示未接；报告虽明确 blocked，整页视觉仍 FAIL | 确认缺失契约后完成，或正式缩小中文整体验收范围；不得按有供电路径一项判整页 PASS |
| AC-R3-03 | P2 | **本次新确认的清单缺漏**：离线结果卡仍为“金币净变 +597.6 C；科研点净变 0 RP”。KNOWN-ISSUES 只明确列草稿残留；报告 §17.3 的修复范围不覆盖此卡，不能推断全部货币文案统一 | 补齐中文单位或把此卡列入未修范围。证据 `E/demo1920/screen.png`、night 同样可见 |
| AC-R3-04 | P2 | 建造警告竖条压住换行文字；既有报告归 P3，本次按中文可读性列 P2 | 保持风险文字完整可读，定点复拍 A-02 |
| AC-R3-05 | P2 / 决策待定 | C-03 1280 塔顶裁切为已知项，本次代表 G1 位于 (2,2)，不足以独立验证报告的 118–178 px 数值或全部初始边界 | 沿 KNOWN-ISSUES 决定缩放/美术/接受；本次不追认已修，不将不同位置截图当反证 |
| AC-R3-06 | P2 / 性能目标未达 | 8h/24h cap 补算已有实测超过 3 秒；不是本次新跑出的失败 | 保留未达标；优化另立项或由有权者明确接受该边界 |

此外布局草稿 C/设备代号残留为已有缺口，归 AC-R3-02；SET-AUTO 关闭按钮等外观差异未单列阻塞。未发现新增已测试核心流程 P1（崩溃/不可恢复/破坏档）。P1 指完整设计交付缺口，而不是自动化探针失败。

## 6. 性能及代码边界复核（未独立重测）

读取 `P/docs/verification/UI-IMPL-R3-S1.md` §17.1、X/perf/perf-summary.json，并独立汇总全部 15 个 `X/perf/<case>-<0..2>/result.json`，与摘要一致（原文件次序不同不影响数值）。

| 场景 | 既有三次测量 mount_to_ready | ≤3 s |
|---|---|---|
| 新档冷启动 | 398.139–419.799 ms | PASS |
| 演示档冷启动 | 435.830–461.191 ms | PASS |
| 1h | 2271.047–2296.736 ms | PASS |
| 8h | 13651.945–14400.187 ms | FAIL |
| 24h，按8h封顶 | 13923.450–14224.689 ms | FAIL |

这些是 **mount_to_ready**，不等于 OS 启动到完全可操作总耗时；例如 off8-0 另记 engine_to_probe_ms=865。已有测量 CPU 为 Apple M1 Max，摘要披露负载约 30–56。报告中的“约 7 秒 CPU 下限”是该剖析及当前逐秒路径的估算，不能当成所有硬件或所有逐秒算法必然无法低于 3 秒的证明。

独立读 diff：`git diff 8dad8678 e00d3604 -- src/formal/model src/formal/save content` 无改动；R2→R3 的 session 改动为 observations 的零值运算短路/预建零表、RECOVERING 预算三倍及饱和 deadline。没有发现本 diff 改经济模型、存档格式或内容。`merge_cash` 跳过零依赖内部合法值不变量，本次未对任意非法调用输入作泛化证明。

X/equivalence 中 2h、8h、8hb、26h、2h0 五组 old/new JSON 本次实际逐字节比较均相同，见 E/audit.json；这复核已有记录一致性，**不是独立重跑等价场景，也未重新读取该实验所有实际存档生成过程**。性能全部注明未独立重测；未运行真实 8h/24h 补算或性能基准。

## 7. 未验证边界、交接与结束

- 125%/150% 全交叉矩阵、全部942图、其它建筑/全部区域/全部状态未独立运行；C-03 定量未独立复现。
- SET-AUTO 面板交互、T-06 真实备份/取消/失败回滚、草稿应用、readonly/halt/满盘/异常锁恢复未独立复跑；不能用截图存在替代行为通过。
- 原生鼠标/键盘焦点、手点保存与原生关闭未通过测试通道；已清楚记录 API/合成输入与跨进程结果，未把它们说成真人验收。
- 英文、Windows、Intel Mac 实机、公证、正式发行、8h性能独立测量未做；本报告不关闭 M2/相关主任务。
- 自动结果卡仍覆盖回访画面（实际观察），其是否改为不自动弹出为既有待决定，不擅自改行为。
- 无产品、设计稿、候选包、任务板修改；无 commit/PR/push/merge。无需执行者修代码来支撑本次结论。下一步交统筹处理上列 P1 范围和 P2 返修，不建议把本报告概括成“R3全部验收通过”。

产品结果：核心已测流程有限通过，完整视觉 needs-fix。协作结果：验收者独立启动固定候选并产生新证据，既有报告复核与新跑严格分开；明确记录原生输入限制和未验证部分。本次验收交付通知，无需回复；后续范围/修复由统筹安排。

**独立验收 Agent：OpenCode GPT-6 Astra；未参与实现；未改产品。**
