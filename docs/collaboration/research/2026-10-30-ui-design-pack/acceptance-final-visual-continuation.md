# R8 中文最终候选独立视觉续审 A1

日期：2026-11-02。交付状态：**review / needs-fix；A1 目视工作完成，不是产品验收全通过。**

## 身份、范围与证据方式

- 验收者：Codex，开发者上下文提供的模型身份为 GPT-6；用户指定本续审上下文标识为 **GPT-6-Astra**。精确服务端模型 ID / 当前工具 session ID 未暴露，不能独立认证 Astra 后缀。分派记录将本验收角色关联到 `term_1e2c566c`，此为分派来源标识。
- 固定对象：R8 中文候选 `7c7a9d3f968be4f7c4a30fde3efbeea03e65ee5d`，`release/2026-11-02_ui_r3_final_cn/`。不对正在变化的 R9 工作区作完成性判断。
- 已恢复 R9 分派、上轮两份验收报告、R8 screenshots.csv、terrain v3 的 manifest/HANDOFF/registration/independent-review、G1 的 HANDOFF/manifest，以及协作规则。设计语义参考 `_authoring/data.json`；本轮是剩余代表截图与资源包的独立目视，不声称完成这些页面的设计 PNG 逐像素对照。
- 图片能力实际可用：本轮共看见 **51 个 PNG 图像文件**，其中 25 个页面截图、14 个 terrain v3 状态图、8 个 G1 诊断排图、4 个徽章截图。每个 G1 排图含 static/hover/selected 三个视图，共 24 个资源视图；合计 67 个逻辑视图。每批最多 4 张，G1 每批一个三视图排图。未发生图像输入错误。可见内容包括绿色场地、右侧收入与六段供电路径、居中锁接管对话框、夜间蓝色地貌及低塔选框，非仅凭工具成功文本判读。
- **本会话产品实际运行次数：0。** 产品部分是已有 suite-r3r8 截图的独立目视。新执行的是 SHA 校验及供审阅使用的 G1 SVG 栅格渲染，不是启动游戏。先核对 CSV 再读 29 张产品截图，29/29 SHA 匹配；14/14 地貌图、24/24 G1 SVG 与对应资源 manifest 匹配。
- 原 30 图记录、上轮十页结论和原生运行证据来源全部保留；本轮没有复审 A-01/A-05/A-09/A-02/A-03/SET-AUTO/T-06/H01/REG-LIST/LAY-01。徽章专用探针属于本轮资源审核，其中 R0 是既有证据的再次阅读，不计为新增唯一证据。

## A. 剩余 P0 页面结果

以下 `pass` 只限所列前景的布局、文案与按钮可见性。`needs-fix` 不等于功能失败：多数页面仍显示已确认的 R8 地貌 v2 问题，不能因局部文案可读而判整页通过。所有行的点击、保存、接管、结算等功能行为均未在本轮实测。窗口“1280 / 1920”分别指 1280×720 / 1920×1080，UI 都为 100%。

| 页面 | 已看窗口 / 主题 | 逐页结论 | 实际目视及限制 |
|---|---|---|---|
| A-04 | 1280、1920 / day | needs-fix | 八设备与边界在总览可见；收入 1.20/秒、累计 12、六段绿色路径和底部按钮可读。地图仍有直线矩形林带/草地接缝，继承 V-P1-01。此页不泛称已看到灰边。 |
| A-06 | 1280、1920 / day | needs-fix | 七设备、输电缺失红色，其余阶段绿色；当前/累计 0 与红色说明相符。1920 两侧灰边与地貌接缝可见。只确认零收入的表达，不证明经济计算。 |
| A-07 | 1280、1920 / day | needs-fix | 居中“离线经营结果（已计入存档）”完整；600 秒、净增 597.6、无需领取和“知道了”可读。1280 后方 toast 的查看报告动作被前景挡住；前景关闭按钮完整。R8 自动弹完整报告仍属既有 D1 决策边界，不能把该图当 toast-only 已实现；背景地貌问题保留。 |
| A-08 | 1280、1920 / day | needs-fix | 黄色只读横条解释其他窗口、禁止建造/保存及接管前提；接管按钮可见，扩建按钮置灰；无明显文字裁切。背景继承 V-P1-01，真实锁行为未测。 |
| A-10 | 1280、1920 / day | needs-fix | 红色保存失败横条、经营暂停、重试按钮、顶部失败状态清楚；“注入”为故障测试夹具文字。旧收入记录仍显示，不能据此推断还在结算。背景地貌问题保留。 |
| A-11 | 1280、1920 / day | needs-fix | 本轮结束、破产、援助未用、帮助/开启新一轮及保留字段说明可读；但同页“经营停止”与“发电机 运行中”并列，新增 A1-P2-01。强制破产夹具中资金 980 不作为经济算法错误证据。 |
| A-INCOME-PENDING | 1280 / day | needs-fix | 当前收入“—”、累计 0、等待首次结算清楚区分未知与零；六段绿、八设备及引导可读。背景 V-P1-01 未关闭。 |
| T-01 | 1280 / day | needs-fix | 空场地、资金 2000、设备 0、收入 0、六段红；1/5 入门引导、跳过/查看入门教程完整。只确认首屏入口，地貌接缝仍在。 |
| T-07 | 1280 / day | needs-fix | 30 秒离线 toast 与底部引导同时可见，无对话框遮住引导；两设备和缺失路径状态可读。可支持“存在非模态表示”的截图事实，不能证明自动展示调度。背景问题保留。 |
| T-08 | 1280 / day | pass（有限） | 接管确认框解释“使用中或残留锁”、关闭其他窗口、成功重新载入/失败继续只读；默认“保持只读”，两按钮完整。只通过该对话框视觉，未测试接管或证明陈旧锁身份。 |
| SET-DAY | 1280 / day | pass（有限） | 白天与 100% 选中；自动昼夜说明、语言选项禁用态、关闭/重置及本会话说明可读，无遮挡。保存偏好行为未测。 |
| SET-NIGHT | 1280 / **night** | pass（有限） | 夜间选中且背景转暗，其他设置可读。CSV 对此页没有要求中的 day 代表图，实际审核 night，**day 单列未覆盖**。 |
| STATE-BLOCKED | 1280 / day | pass（有限） | 内容版本不兼容阻断说明及动作完整，没有可操作地图露出；仅界面可读，原文件保护依据仍是上一独立运行会话，不冒充本轮实测。 |
| STATE-READONLY | 1280 / day | needs-fix | 只读说明、禁用扩建、接管动作可见；夹具与 A-08 同源，背景问题保留。 |
| STATE-HALT | 1280 / day | needs-fix | 暂停保存故障、重试及底部拒绝操作说明可读；夹具与 A-10 同源，背景问题保留。 |
| STATE-BANKRUPT | 1280 / day | needs-fix | “援助已使用”与 A-11 的未用状态有区别；破产/结束动作可读，仍有“发电机 运行中”的状态歧义，A1-P2-01。 |
| STATE-OFFLINE | 1280 / day | needs-fix | 离线 toast 与成就卡堆叠；“接通第一条供电链”的“链”单独换行，卡片和较高的“知道了”按钮占右上地图，部分设备被遮住。文字与按钮没有互相覆盖；通知密度另列待设计评估，不夸大为按钮不可达。背景 V-P1-01 保留。 |
| STATE-EMPTY | 1280 / day | needs-fix | 空地图与初始引导可读，与 T-01 同类夹具；无设备/零收入表达明确，背景地貌仍需修复。 |
| STATE-STALE-LOCK | 1280 / day | not-verified（陈旧锁） | 实际是 A-08 同类 `other-window lock` 只读夹具，未提供锁过期身份。可以确认只读横条可读，**不能确认 stale-lock 专属状态覆盖**。 |
| STATE-ERROR | 无 | not-verified / not covered | R8 CSV 无截图。本轮未构造、不以 HALT/BLOCKED 冒名替代，不记产品失败。 |

19 个有图页面：4 个有限 pass、14 个 needs-fix、1 个专属状态 not-verified；另有无图 STATE-ERROR。不同窗口一致仅指已看的六页双窗口，不外推完整矩阵。图号、绝对路径、SHA 和存档元数据见附录及清单。

## B. terrain-production-v3 资源包

独立看了 F01–F06 的 day/night 初始状态（12 图），以及 F01 day-stage-2、F05 day-stage-3 清除后的代表图（2 图）。读取的是原尺寸状态图，实际模型显示可能缩放，细小像素边缘不作逐像素保证。资源 manifest/HANDOFF 的既有独立 review pass 不替代本次目视。

| 场地 | day / night 初始目视 | 清除后 / 结论 |
|---|---|---|
| F01 | 山缘、右侧森林与连续草地，没有旧式矩形草坪贴片边；局部小树团偏锐利。夜间轮廓可辨。 | day-stage-2 清除后草地连续，永久外缘仍在，无矩形擦除痕。接缝专项 pass。 |
| F02 | 河流、浅滩、石岸连续；部分孤立树团与底图清晰度有差异。 | 未看清除后。接缝专项 pass，清晰度待修整。 |
| F03 | 山缘、草地、岩团完整，右侧森林较硬较锐。 | 未看清除后。接缝专项 pass，风格融合待修整。 |
| F04 | 橙色峡谷底图与右侧大岩壁锐度明显不同；左上细长岩条像缩小的地貌，与附近大岩体尺度不统一；夜间仍可见差异。 | 未看清除后。没有旧矩形草坪拼缝，但 A1-P2-02 needs-fix。 |
| F05 | 沙岸/水面连续、林缘在陆地侧；孤立灌木及下方小群落偏锐利。 | day-stage-3 清除后岸线与草地连续，中部保留地形不是未清理断言。接缝专项 pass。 |
| F06 | 河流与右侧大林丘结构连续，林丘和零散岩团局部锐度偏高。 | 未看清除后。接缝专项 pass，融合待修整。 |

**V-P1-01 的“矩形拼接”在这 14 张资源组合图中得到实质改善，专项有限通过；“运行时灰底露边”仍 not-verified，整项不关闭。** 资源画布内没有看到旧式大灰洞，不等于地图缩放/平移/适配时不会越出画布。registration 的统一坐标与外扩 padding 只是结构证据，不能证明运行视口结果。`base-cleared` 单层有透明区，完整状态应由底层及永久/阶段地貌组合，不要求每张单层 PNG 全不透明。

本审核资源快照中的 `userVisualApproved=false`、`productIntegrated=false`、`productionReady=false` 保留；**地貌 v3 未进入所审核的 R8 候选**。这不是对并行 R9a 当前接入进度的断言。没有用户视觉批准，也没有本轮产品接入验证。资源包总评为 **needs-fix（P2 融合问题）/ 可供后续集成复验，不能作为发布通过**。

## C. G1-lower-v1 资源包

源 SVG 的四朝向 × day/night 静态图与 hover/selected 共 24 个资源均核对 SHA。为保证不把 SVG 文本当图片，用 librsvg 生成 8 个证据排图：每图依次 static、hover、selected；保持源坐标及统一 2× 缩放，截取底座周边，覆盖层在模型下面。文件只写入验收 evidence，未修改资源。此诊断图验证形状/框关系，不代表游戏中的真实像素尺寸或图层行为。横向朝向 overlay 画布高度与静态图不同，渲染未强行拉成同一高度。

| 检查项 | 已验证结果 | 结论 |
|---|---|---|
| r0/r90/r180/r270，day/night static | 低塔、转子、底座及右侧机箱可辨；日夜轮廓一致，没有诊断裁切损失；夜色仍能辨出塔和机箱。 | pass（资源静态可辨，非用户造型批准） |
| 四朝向 hover/selected | 白天 hover 细边与 selected 粗亮边、夜间蓝边可区分；框从转子附近延伸到底座下方很远，包住低塔大部，底部空白明显。 | needs-fix；支持 V-P2-03 保持开放，不据此宣称逻辑占地错误。 |
| R8 四朝向 day 徽章专用图 | 左上低塔的红色状态徽章与 `+2` 遮住上部，四张都难以看清转子；下部底座可见。既有探针记录的重叠数值仅作佐证，结论来自实际图片。 | needs-fix；V-P2-02 仍需设计新锚点/避让规则。 |

G1 HANDOFF 的“未接入”是资源交付阶段的记录；R8 的已核 SHA 徽章截图及既有交付记录表明低塔已在这个候选中出现。不能把历史 HANDOFF 当作 R8 未使用 G1 的证明。用户视觉批准依然未获得。本轮不设计锚点、不挑选最终样式、不替设计/用户批准。夜间产品徽章、高 UI 缩放、动画/多帧及运行时 hover 命中不在本轮覆盖。

## P1 / P2 与后续责任

| ID | 级别 | A1 处理 | 状态 / 后续 |
|---|---|---|---|
| V-P1-01 | P1 | R8 剩余多页仍显示 v2 缺陷；v3 资源接缝专项明显改善，运行灰边未验证。 | 保持开放；待 R9a/R9b 固定版本的实际适配、缩放、平移截图复验。 |
| V-P1-02 | P1 | 本轮未重审 LAY-01。 | 原结论原样保留，待 R9b。 |
| V-P2-01 | P2 | 本轮不重审 REG-LIST/F01 文案修复。 | 原结论保留，待设计决定及 R9b。 |
| V-P2-02 | P2 | 四朝向徽章均遮低塔上部。 | 未解决，仍需锚点设计与产品复验。 |
| V-P2-03 | P2 | 独立资源排图再次显示框下方大空白。 | 未解决，仍需底座框视觉规则；不改逻辑 1×1。 |
| A1-P2-01 | P2（新增） | A-11 双窗口、STATE-BANKRUPT 同时表达“经营停止”与“发电机 运行中”。 | needs-fix：需明确设备标签表达历史状态还是当前运行状态，消除停止经营时的当前状态歧义；不推断模拟仍在运行。 |
| A1-P2-02 | P2（新增） | terrain v3 部分孤立障碍群落锐度/尺度与底图不同，F04 左上细岩条和右侧大岩壁最突出。 | needs-fix：交设计/资源作者评估融合与尺度；不由验收者修改或批准。 |

没有新增经证实的 P1。STATE-OFFLINE 的孤字换行和通知占图面积作为版式观察保留，尚无需求阈值/交互证据支持升级为新增阻断问题。既有 D1 自动离线报告决策、1280@125/150 塔顶以及其他项目/发布开放项，不因本轮而关闭。

## 未验证矩阵与独立声明

| 边界 | 本轮状态 |
|---|---|
| 产品功能、按钮点击/键盘可达、锁接管、保存/重开、离线计算 | 未运行；画面可见不等于功能通过。前一会话运行结果仍归原执行者。 |
| STATE-ERROR | 无 R8 证据，not covered。 |
| STATE-STALE-LOCK 专属陈旧锁夹具 | 未覆盖；现有图只能支持普通只读外观。 |
| SET-NIGHT 的 day 代表图 | CSV 无该变体；只验 night，不冒名。 |
| 其余 13 页的 1920、其他 UI 缩放/主题/语言 | 本轮未看；六个重点页仅补 1920@100 day。 |
| terrain v3 的运行视口灰边、布局/碰撞、全部购地阶段、夜间清除后、建筑/HUD 叠加 | 未验证；资源画布目视不代替产品集成。 |
| G1 夜间运行徽章、125/150%、动画、运行命中与可点击性 | 未验证。 |
| 原十页复验、A2 剩余页面、R9a/R9b 完整性 | 不在 A1；等待固定版本证据。 |
| 用户批准、第三方资源发布条款、性能、公证、Windows、英文、真人首玩 | 未验证/未批准；不从自动化或截图推出。 |

本人未参与产品实现、资源制作或设计决策。本轮仅独立读取和目视、生成审阅用证据、记录结论；未修改产品、设计或 release，未 commit/push/merge，未宣布发布。G1 诊断渲染是审阅辅助，不是补做产品或设计。没有替用户批准地貌 v3/G1 新造型，也没有代替统筹终验。

上轮 acceptance-final-visual.md 与 acceptance-final.md 的结论和历史阻塞保留。此报告与追加清单供统筹接收，任务仍处于 review / needs-fix。交付完成标记仅表示 A1 已交付。

## 附录：本轮实际读图清单

下面逐图记录绝对路径、固定 SHA 与身份。与机器可读 `acceptance-final-evidence/visual-review-manifest.json` 的 A1 追加项一一对应。产品存档身份为既有 probe 元数据，不是本轮打开的存档；不具备身份的徽章探针明确写 unknown。G1 源 SVG 路径及 SHA 另附在清单的 `source_assets` 中。

### A1-P01

A-04；1280x720；UI 100%；day；CSV 第 156 行；needs-fix。场景/存档：{"fixture": "demo-8 · 10 s online", "state": "ready", "save_seq": 1, "world_t": 10, "theme_mode": "auto", "theme_source": "自动（经营时间）"}

- 图片：[A-04-1280x720-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/screens/A-04-1280x720-100-day.png)
- SHA256：`9d0d82ab6dfa145f28d4ca2301d7c024061bfb691e2538cf9bf3a5f8269d8d54`

### A1-P02

A-04；1920x1080；UI 100%；day；CSV 第 162 行；needs-fix。场景/存档：{"fixture": "demo-8 · 10 s online", "state": "ready", "save_seq": 1, "world_t": 10, "theme_mode": "auto", "theme_source": "自动（经营时间）"}

- 图片：[A-04-1920x1080-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/screens/A-04-1920x1080-100-day.png)
- SHA256：`813723e8a65e482aa379bd0e1ae131b60f48c05b694fecc890e1e84d1621bf44`

### A1-P03

A-06；1280x720；UI 100%；day；CSV 第 180 行；needs-fix。场景/存档：{"fixture": "demo-7 without N2 · 10 s online", "state": "ready", "save_seq": 1, "world_t": 10, "theme_mode": "auto", "theme_source": "自动（经营时间）"}

- 图片：[A-06-1280x720-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/screens/A-06-1280x720-100-day.png)
- SHA256：`4cac404f6696a8cfa9a73d8170dc6b2ba57ac7c671c4d6e32ae583c81a04c3dc`

### A1-P04

A-06；1920x1080；UI 100%；day；CSV 第 186 行；needs-fix。场景/存档：{"fixture": "demo-7 without N2 · 10 s online", "state": "ready", "save_seq": 1, "world_t": 10, "theme_mode": "auto", "theme_source": "自动（经营时间）"}

- 图片：[A-06-1920x1080-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/screens/A-06-1920x1080-100-day.png)
- SHA256：`b4e55af51a9f7b86c8c0b7050f3565f9383af7515404073cf28c1d38fc803d5c`

### A1-P05

A-07；1280x720；UI 100%；day；CSV 第 192 行；needs-fix。场景/存档：{"fixture": "demo-8 · 600 s offline", "state": "ready", "save_seq": 3, "world_t": 600, "theme_mode": "auto", "theme_source": "自动（经营时间）"}

- 图片：[A-07-1280x720-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/screens/A-07-1280x720-100-day.png)
- SHA256：`22b65d56a0e658e16b74bacaedc38a1a39f914f3d20d044facf8020a5bb939ab`

### A1-P06

A-07；1920x1080；UI 100%；day；CSV 第 198 行；needs-fix。场景/存档：{"fixture": "demo-8 · 600 s offline", "state": "ready", "save_seq": 3, "world_t": 600, "theme_mode": "auto", "theme_source": "自动（经营时间）"}

- 图片：[A-07-1920x1080-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/screens/A-07-1920x1080-100-day.png)
- SHA256：`38a87a55da9e78a8aa51f94d47f7bc38a611fbd9d81a045b48703936a70f3d17`

### A1-P07

A-08；1280x720；UI 100%；day；CSV 第 204 行；needs-fix。场景/存档：{"fixture": "demo-8 · other window holds the lock", "state": "readonly", "save_seq": 1, "world_t": 0, "theme_mode": "auto", "theme_source": "自动（经营时间）"}

- 图片：[A-08-1280x720-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/screens/A-08-1280x720-100-day.png)
- SHA256：`e21a943263b038653b1bc6114029936256e36232c8e36a9aefe21113b3f23f9e`

### A1-P08

A-08；1920x1080；UI 100%；day；CSV 第 210 行；needs-fix。场景/存档：{"fixture": "demo-8 · other window holds the lock", "state": "readonly", "save_seq": 1, "world_t": 0, "theme_mode": "auto", "theme_source": "自动（经营时间）"}

- 图片：[A-08-1920x1080-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/screens/A-08-1920x1080-100-day.png)
- SHA256：`a632a4a3c0f6aa296e92571e4f4d44afaa6877b37a035d1b9020df004cb585ff`

### A1-P09

A-10；1280x720；UI 100%；day；CSV 第 228 行；needs-fix。场景/存档：{"fixture": "demo-8 · 10 s online · save fault", "state": "halted", "save_seq": 1, "world_t": 10, "theme_mode": "auto", "theme_source": "自动（经营时间）"}

- 图片：[A-10-1280x720-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/screens/A-10-1280x720-100-day.png)
- SHA256：`2df1982c9bd9c4f72a37ba9c26f0e130ed1f017b413dbcc3d1f5aa5ec27a3ac4`

### A1-P10

A-10；1920x1080；UI 100%；day；CSV 第 234 行；needs-fix。场景/存档：{"fixture": "demo-8 · 10 s online · save fault", "state": "halted", "save_seq": 1, "world_t": 10, "theme_mode": "auto", "theme_source": "自动（经营时间）"}

- 图片：[A-10-1920x1080-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/screens/A-10-1920x1080-100-day.png)
- SHA256：`cde73d825fa0c5a5152e98d3122c2eb65669758fdf58b37c80e43b3636100ab8`

### A1-P11

A-11；1280x720；UI 100%；day；CSV 第 240 行；needs-fix。场景/存档：{"fixture": "demo-8 · bankrupt round", "state": "bankrupt", "save_seq": 1, "world_t": 0, "theme_mode": "auto", "theme_source": "自动（经营时间）"}

- 图片：[A-11-1280x720-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/screens/A-11-1280x720-100-day.png)
- SHA256：`ff33948b185a6e8d46f03ff94c1480bb3c665b40beccabc09ba1b5ceca66cbf5`

### A1-P12

A-11；1920x1080；UI 100%；day；CSV 第 246 行；needs-fix。场景/存档：{"fixture": "demo-8 · bankrupt round", "state": "bankrupt", "save_seq": 1, "world_t": 0, "theme_mode": "auto", "theme_source": "自动（经营时间）"}

- 图片：[A-11-1920x1080-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/screens/A-11-1920x1080-100-day.png)
- SHA256：`5f872ba0b0faab7470f0cd7e8c5b2ca8c9518fe47e185c7d7e8721632510f1c8`

### A1-P13

A-INCOME-PENDING；1280x720；UI 100%；day；CSV 第 252 行；needs-fix。场景/存档：{"fixture": "demo-8 · t=0", "state": "ready", "save_seq": 1, "world_t": 0, "theme_mode": "auto", "theme_source": "自动（经营时间）"}

- 图片：[A-INCOME-PENDING-1280x720-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/screens/A-INCOME-PENDING-1280x720-100-day.png)
- SHA256：`da724e45ea9e9d11e0542b5b4e55f27387f7947f99f422541a37282b0abe6a4f`

### A1-P14

T-01；1280x720；UI 100%；day；CSV 第 486 行；needs-fix。场景/存档：{"fixture": "new save · empty (= A-05)", "state": "ready", "save_seq": 1, "world_t": 0, "theme_mode": "auto", "theme_source": "自动（经营时间）"}

- 图片：[T-01-1280x720-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/screens/T-01-1280x720-100-day.png)
- SHA256：`9e731b750b65c619af6351ac8de9805abbe0d7c1713d0f6374c18b3ada90908f`

### A1-P15

T-07；1280x720；UI 100%；day；CSV 第 510 行；needs-fix。场景/存档：{"fixture": "new save G1 + C1 (no sale yet) · 30 s offline", "state": "ready", "save_seq": 3, "world_t": 30, "theme_mode": "auto", "theme_source": "自动（经营时间）"}

- 图片：[T-07-1280x720-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/screens/T-07-1280x720-100-day.png)
- SHA256：`a2b2223a40ebeb99155054f3f461e473d75bb510c6af9cdd4935aa4a4a4fe180`

### A1-P16

T-08；1280x720；UI 100%；day；CSV 第 522 行；pass-limited。场景/存档：{"fixture": "demo-8 · other window holds the lock · takeover confirmation", "state": "readonly", "save_seq": 1, "world_t": 0, "theme_mode": "auto", "theme_source": "自动（经营时间）"}

- 图片：[T-08-1280x720-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/screens/T-08-1280x720-100-day.png)
- SHA256：`5fd6ae1b88de147afc05a6bd2a10945f664fad44da94371d99182cfb3f3ea549`

### A1-P17

SET-DAY；1280x720；UI 100%；day；CSV 第 390 行；pass-limited。场景/存档：{"fixture": "demo-8 · 10 s online", "state": "ready", "save_seq": 1, "world_t": 10, "theme_mode": "day", "theme_source": "本会话设置"}

- 图片：[SET-DAY-1280x720-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/screens/SET-DAY-1280x720-100-day.png)
- SHA256：`bb6d171bc5311e4da0c4dcb96cad1626bc83c0056f2bb22c63d79771ea2dbace`

### A1-P18

SET-NIGHT；1280x720；UI 100%；night；CSV 第 396 行；pass-limited。场景/存档：{"fixture": "demo-8 · 10 s online", "state": "ready", "save_seq": 1, "world_t": 10, "theme_mode": "night", "theme_source": "本会话设置"}

- 图片：[SET-NIGHT-1280x720-100-night.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/screens/SET-NIGHT-1280x720-100-night.png)
- SHA256：`d320c3b8765f2e65f35e8d01df91ed29bf16219a1f92e0445536b19c5c123b55`

### A1-P19

STATE-BLOCKED；1280x720；UI 100%；day；CSV 第 414 行；pass-limited。场景/存档：{"fixture": "content 1.0.0 save (mismatch) (= A-09)", "state": "blocked", "save_seq": 0, "world_t": null, "theme_mode": "auto", "theme_source": "自动（经营时间）"}

- 图片：[STATE-BLOCKED-1280x720-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/screens/STATE-BLOCKED-1280x720-100-day.png)
- SHA256：`7203d727d771766d1cb8f7d6b3454ca95388493258e6069817fba6002347e485`

### A1-P20

STATE-READONLY；1280x720；UI 100%；day；CSV 第 462 行；needs-fix。场景/存档：{"fixture": "demo-8 · other window holds the lock (= A-08)", "state": "readonly", "save_seq": 1, "world_t": 0, "theme_mode": "auto", "theme_source": "自动（经营时间）"}

- 图片：[STATE-READONLY-1280x720-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/screens/STATE-READONLY-1280x720-100-day.png)
- SHA256：`e21a943263b038653b1bc6114029936256e36232c8e36a9aefe21113b3f23f9e`

### A1-P21

STATE-HALT；1280x720；UI 100%；day；CSV 第 438 行；needs-fix。场景/存档：{"fixture": "demo-8 · 10 s online · save fault (= A-10)", "state": "halted", "save_seq": 1, "world_t": 10, "theme_mode": "auto", "theme_source": "自动（经营时间）"}

- 图片：[STATE-HALT-1280x720-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/screens/STATE-HALT-1280x720-100-day.png)
- SHA256：`2df1982c9bd9c4f72a37ba9c26f0e130ed1f017b413dbcc3d1f5aa5ec27a3ac4`

### A1-P22

STATE-BANKRUPT；1280x720；UI 100%；day；CSV 第 402 行；needs-fix。场景/存档：{"fixture": "demo-8 · bankrupt round · aid used", "state": "bankrupt", "save_seq": 1, "world_t": 0, "theme_mode": "auto", "theme_source": "自动（经营时间）"}

- 图片：[STATE-BANKRUPT-1280x720-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/screens/STATE-BANKRUPT-1280x720-100-day.png)
- SHA256：`3df64b7206be50becfbd8b6bbfcd53b3e1c7e88e06b02033f3297e2ecf71b0e7`

### A1-P23

STATE-OFFLINE；1280x720；UI 100%；day；CSV 第 450 行；needs-fix。场景/存档：{"fixture": "demo-8 · 30 s offline · tutorial guided", "state": "ready", "save_seq": 3, "world_t": 30, "theme_mode": "auto", "theme_source": "自动（经营时间）"}

- 图片：[STATE-OFFLINE-1280x720-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/screens/STATE-OFFLINE-1280x720-100-day.png)
- SHA256：`7338780e78e133e3cbbb67501ce5a4e4c056c11f8851ca3c7ace714b6598d3a7`

### A1-P24

STATE-EMPTY；1280x720；UI 100%；day；CSV 第 426 行；needs-fix。场景/存档：{"fixture": "new save · empty (= A-05)", "state": "ready", "save_seq": 1, "world_t": 0, "theme_mode": "auto", "theme_source": "自动（经营时间）"}

- 图片：[STATE-EMPTY-1280x720-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/screens/STATE-EMPTY-1280x720-100-day.png)
- SHA256：`9e731b750b65c619af6351ac8de9805abbe0d7c1713d0f6374c18b3ada90908f`

### A1-P25

STATE-STALE-LOCK；1280x720；UI 100%；day；CSV 第 474 行；not-verified-stale-lock-identity。场景/存档：{"fixture": "demo-8 · other window holds the lock (= A-08)", "state": "readonly", "save_seq": 1, "world_t": 0, "theme_mode": "auto", "theme_source": "自动（经营时间）"}

- 图片：[STATE-STALE-LOCK-1280x720-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s1-shot/screens/STATE-STALE-LOCK-1280x720-100-day.png)
- SHA256：`e21a943263b038653b1bc6114029936256e36232c8e36a9aefe21113b3f23f9e`

### A1-T01

F01；day；initial；资源画布 [2000, 1200]；非游戏窗口，无 UI 缩放/存档；manifest SHA 匹配。

- 图片：[day-stage-0.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/terrain-production-v3/F01/states/day-stage-0.png)
- SHA256：`ece46d6bcf22f5cae73bd6aae7ee696345f4ce679cf56c9d3b93b01cfeab47b8`

### A1-T02

F02；day；initial；资源画布 [2400, 1500]；非游戏窗口，无 UI 缩放/存档；manifest SHA 匹配。

- 图片：[day-stage-0.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/terrain-production-v3/F02/states/day-stage-0.png)
- SHA256：`462a46b4f6ce0574f12513a4fa0675669b443cf2e92ff3059fdd14096e6eff0a`

### A1-T03

F03；day；initial；资源画布 [2800, 1650]；非游戏窗口，无 UI 缩放/存档；manifest SHA 匹配。

- 图片：[day-stage-0.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/terrain-production-v3/F03/states/day-stage-0.png)
- SHA256：`f2f9154c81531ce9803013cfb61e788be913cf5447bd5fd026a94a96dd2c148c`

### A1-T04

F04；day；initial；资源画布 [3200, 1500]；非游戏窗口，无 UI 缩放/存档；manifest SHA 匹配。

- 图片：[day-stage-0.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/terrain-production-v3/F04/states/day-stage-0.png)
- SHA256：`6dba067c419fdafbefde6ac1424a2d203bf9253e52392f5fb262407758c36d34`

### A1-T05

F05；day；initial；资源画布 [3200, 1950]；非游戏窗口，无 UI 缩放/存档；manifest SHA 匹配。

- 图片：[day-stage-0.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/terrain-production-v3/F05/states/day-stage-0.png)
- SHA256：`90072e6480112048b78511092ed73a59e2f736372854b60ac4f01581576935a6`

### A1-T06

F06；day；initial；资源画布 [4000, 2250]；非游戏窗口，无 UI 缩放/存档；manifest SHA 匹配。

- 图片：[day-stage-0.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/terrain-production-v3/F06/states/day-stage-0.png)
- SHA256：`62e814873f48d389e9047f3b3b82ce88b6ca0f5fcbe736419618b74138b93472`

### A1-T07

F01；night；initial；资源画布 [2000, 1200]；非游戏窗口，无 UI 缩放/存档；manifest SHA 匹配。

- 图片：[night-stage-0.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/terrain-production-v3/F01/states/night-stage-0.png)
- SHA256：`d4fbb139c0eeb4dffaef5642fd94f185a96665badea084182daa37f518408a62`

### A1-T08

F02；night；initial；资源画布 [2400, 1500]；非游戏窗口，无 UI 缩放/存档；manifest SHA 匹配。

- 图片：[night-stage-0.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/terrain-production-v3/F02/states/night-stage-0.png)
- SHA256：`55969cbd7876aaeff0cbb57d7065483c5462e53c7aa5b75b99846a79ced21d23`

### A1-T09

F03；night；initial；资源画布 [2800, 1650]；非游戏窗口，无 UI 缩放/存档；manifest SHA 匹配。

- 图片：[night-stage-0.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/terrain-production-v3/F03/states/night-stage-0.png)
- SHA256：`b3a7b10385c663b159c67d13c04ed9d90b90946f78b81b4ce32402dacac4042d`

### A1-T10

F04；night；initial；资源画布 [3200, 1500]；非游戏窗口，无 UI 缩放/存档；manifest SHA 匹配。

- 图片：[night-stage-0.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/terrain-production-v3/F04/states/night-stage-0.png)
- SHA256：`250255a5faa09080f8d1d0ba6e9c28b01a8b5912c8d5d80c4137c29503b4d887`

### A1-T11

F05；night；initial；资源画布 [3200, 1950]；非游戏窗口，无 UI 缩放/存档；manifest SHA 匹配。

- 图片：[night-stage-0.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/terrain-production-v3/F05/states/night-stage-0.png)
- SHA256：`cb65817265511d27fb64ade82d4b51b233623c581c54a6b71b7f053135395da5`

### A1-T12

F06；night；initial；资源画布 [4000, 2250]；非游戏窗口，无 UI 缩放/存档；manifest SHA 匹配。

- 图片：[night-stage-0.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/terrain-production-v3/F06/states/night-stage-0.png)
- SHA256：`a0ac728d3af8f80816efa0aa67e94c6bdaea88b6ce6b4c9060eb97b27821e5fb`

### A1-T13

F01；day；all_cleared；资源画布 [2000, 1200]；非游戏窗口，无 UI 缩放/存档；manifest SHA 匹配。

- 图片：[day-stage-2.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/terrain-production-v3/F01/states/day-stage-2.png)
- SHA256：`39a9be0c494aa34014e019400c4d4d52ae393d4471ab009981be6077c444c5d8`

### A1-T14

F05；day；all_cleared；资源画布 [3200, 1950]；非游戏窗口，无 UI 缩放/存档；manifest SHA 匹配。

- 图片：[day-stage-3.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/terrain-production-v3/F05/states/day-stage-3.png)
- SHA256：`1319107253ca424b412fc859cd90307946ca415d50e24459a023d79edf1a2cf1`

### A1-G01

r0；day；static/hover/selected 三视图；诊断渲染非游戏；源资源 3/3 SHA 匹配。

- 图片：[g1-r0-day-inspection.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/acceptance-final-evidence/continuation-g1-renders/g1-r0-day-inspection.png)
- SHA256：`e3017beb95372ba3c9cda219856a8a9f78fe08bca2041df293814c5606bad1f6`

### A1-G02

r0；night；static/hover/selected 三视图；诊断渲染非游戏；源资源 3/3 SHA 匹配。

- 图片：[g1-r0-night-inspection.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/acceptance-final-evidence/continuation-g1-renders/g1-r0-night-inspection.png)
- SHA256：`314011c6b1cc35ecf40aba0635c47b99aaef211b9921348924fadb4cbfaa153c`

### A1-G03

r90；day；static/hover/selected 三视图；诊断渲染非游戏；源资源 3/3 SHA 匹配。

- 图片：[g1-r90-day-inspection.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/acceptance-final-evidence/continuation-g1-renders/g1-r90-day-inspection.png)
- SHA256：`e5ff33cdf6a9c6eb8626c15797d55a4bc8403ec38a5e9fefed5239273682429c`

### A1-G04

r90；night；static/hover/selected 三视图；诊断渲染非游戏；源资源 3/3 SHA 匹配。

- 图片：[g1-r90-night-inspection.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/acceptance-final-evidence/continuation-g1-renders/g1-r90-night-inspection.png)
- SHA256：`52b5a6132a5933f79415b80d579d25a8ab51f28d8b1a46e2d7930e399ca517e1`

### A1-G05

r180；day；static/hover/selected 三视图；诊断渲染非游戏；源资源 3/3 SHA 匹配。

- 图片：[g1-r180-day-inspection.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/acceptance-final-evidence/continuation-g1-renders/g1-r180-day-inspection.png)
- SHA256：`534ddca9c048771b67c44e7c73e1aef286319a9f413e555037cfdf26cd38bb71`

### A1-G06

r180；night；static/hover/selected 三视图；诊断渲染非游戏；源资源 3/3 SHA 匹配。

- 图片：[g1-r180-night-inspection.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/acceptance-final-evidence/continuation-g1-renders/g1-r180-night-inspection.png)
- SHA256：`041a20209284fe0503b5b81996e7691a28632c8649b53e8fd23c8210a58f0057`

### A1-G07

r270；day；static/hover/selected 三视图；诊断渲染非游戏；源资源 3/3 SHA 匹配。

- 图片：[g1-r270-day-inspection.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/acceptance-final-evidence/continuation-g1-renders/g1-r270-day-inspection.png)
- SHA256：`0f47e238166ee234330e86bf50f2e2c0b12e55f1db6eddf8445b1d267e8facfb`

### A1-G08

r270；night；static/hover/selected 三视图；诊断渲染非游戏；源资源 3/3 SHA 匹配。

- 图片：[g1-r270-night-inspection.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/acceptance-final-evidence/continuation-g1-renders/g1-r270-night-inspection.png)
- SHA256：`748d2accc2a6651f348c4f7036492210780575aa8f4e07e3ae28290863982a5e`

### A1-B01

ZH-G1BADGE-R0；1280x720；UI 100%；day；CSV 第 1088 行。场景：G1 徽章四朝向探针，save identity unknown；旧图再次目视：True。

- 图片：[ZH-G1BADGE-R0-1280x720-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s5-zh/screens/ZH-G1BADGE-R0-1280x720-100-day.png)
- SHA256：`97f67c355388f44f62d20134f74f14d1b15259f613ce2d1afa68edea2a1647d5`

### A1-B02

ZH-G1BADGE-R1；1280x720；UI 100%；day；CSV 第 1090 行。场景：G1 徽章四朝向探针，save identity unknown；旧图再次目视：False。

- 图片：[ZH-G1BADGE-R1-1280x720-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s5-zh/screens/ZH-G1BADGE-R1-1280x720-100-day.png)
- SHA256：`1b6fa2fddc5afe8b03dc0cf05cdfd8e205322c45b6750521a660e03b77030bb8`

### A1-B03

ZH-G1BADGE-R2；1280x720；UI 100%；day；CSV 第 1092 行。场景：G1 徽章四朝向探针，save identity unknown；旧图再次目视：False。

- 图片：[ZH-G1BADGE-R2-1280x720-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s5-zh/screens/ZH-G1BADGE-R2-1280x720-100-day.png)
- SHA256：`9a60d6546bf6802632dea3f8341046be36cad93c306def6deca07ca72858b5e5`

### A1-B04

ZH-G1BADGE-R3；1280x720；UI 100%；day；CSV 第 1094 行。场景：G1 徽章四朝向探针，save identity unknown；旧图再次目视：False。

- 图片：[ZH-G1BADGE-R3-1280x720-100-day.png](/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r8/jobs/r3s5-zh/screens/ZH-G1BADGE-R3-1280x720-100-day.png)
- SHA256：`8d9d4449333ba570c32fb897842a568c039a3e5fc2c014d81bebb059e07a50a0`
