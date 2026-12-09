# A3a R9g-4 独立实际视觉验收

2026-11-04，Asia/Singapore。**结论：FAIL；168/168 要求图已逐张目视，另审24张补充图；192个已看静态变体均仍有具体差异，0 PASS。** 本次已交图片审阅完成，A3a 全状态覆盖仍为 **PARTIAL**，不宣布最终通过、关闭或 Ready。图像容量重试已解决，没有遗留未读的要求图。

唯一验收产品 SHA：`8a55224317a16254942b328dba9b38382a94f29a`。依据 R9g-4 done/报告§31与用户最新指令锁定；R9g-2、R9g-3、R9c仅作历史。R9g-2的156 FAIL不直接移植。本次验收者为独立 Codex，用户指定 GPT-6-Astra；精确服务端模型/session UUID未暴露。未参与该候选实现、设计或资源制作。

本报告中的 FAIL 包含仍不一致的 P2 布局/样式，不等于所有页面不可用。用户要求“必须和效果图一致”，不能以修复大部分问题代替通过。600字重使用 Regular fallback 是已批准的单独 P2，不据此否定本轮布局；也不把它称作600或“完全一致发布”。

## 1. 核源与包

路径缩写只用于阅读；逐图JSON/CSV均保存绝对路径：

- `R=/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`
- `P=R/product/energy-factory-art-p2-r2`
- `E=P/docs/verification/evidence/ui-layout/r3s1`
- `D=R/research/2026-10-30-ui-design-pack`
- `O=D/acceptance-final-evidence/a3a/r9g4`

已读取 R9g-4 done、报告§31/修正说明、suite-r3r9g4c、R9g-2验收基线、R9g-3 COVER决定及对照/blocked记录、R9d4、A3任务/计划、设计索引/HANDOFF与历史交接。任务头仍有R9g-2/R9c历史文字，本次明确以最新用户指令和本报告固定SHA为准。

**已验证**：suite final的HEAD为上述SHA、FINAL=true/source_unchanged=true；source manifest 2473项，其中2445个Git内输入逐项与固定提交blob的SHA256相符，0差异。另28个既有未跟踪UID辅助文件单列于核源记录，不把它们写成Git内逐字节匹配。证据提交为 `cbc212f74822e2e03d2135054799e5bd953e5c29`。源码旁证一律用 `git show <固定SHA>:<path>`，没有运行或审查可变工作树来冒充候选。

**已验证**：pages manifest 156张、terrain manifest 153张，共309个PNG全部重新计算SHA256，0不符。本次要求的156+12与额外24张均来自这两个R9g-4清单，192张尺寸/哈希匹配；所用96个原设计PNG哈希也已核对。未使用R8/R9b/R9c/R9g-2库存图补缺。

`E/r9g4/screenshots.csv` 实际不存在；不伪称已读该CSV。使用 `review-156-plus-12.json`、`pages/manifest.json`、`terrain/manifest.json`、runner记录及独立生成的 [逐图CSV](acceptance-final-evidence/a3a/r9g4/review-results.csv) 闭合索引。这是交付索引缺口，不阻塞已有PNG目视。

候选包：`R/release/2026-11-03_ui_r9g4_candidate/`，7项SHA256SUMS均独立重算匹配：

| 对象 | SHA256 |
|---|---|
| EnergyFactoryFormalF1.zip | `db930746c20513cc61b128de0f175bfc455b8fbe6a1bfb22f4731cf1a3da68ec` |
| app主程序 | `7d50d3b8c3a6a3dc4dbc3af5073c9e4268f0d5b8be53d2481e05fde4f6ca222a` |
| app内PCK | `eb63816bd64c16aba56bd15751c122859fa86d48b475b1e631ebdb04be08bf8f` |
| demo-save/world-1.json | `e7476079ffa255d59bf0390d16f2014e2f215aef00de500b01a54529b4d7ad57` |

其余README/KNOWN-ISSUES/demo README的完整哈希见 [核源JSON](acceptance-final-evidence/a3a/r9g4/provenance.json)。包哈希核对不等于包内画面独立运行验收：本轮产品启动 **0次**，包真实运行 **not-covered**。执行者记录的suite 22 jobs/0、pages 5295/0、terrain 3975/0、probe 23/0、walk 49/0、smoke/codesign退出0仅是已有执行证据，不冒充本会话实际操作。B04 214/3既有失败不关闭。

## 2. 覆盖、设计权威和评分

设计顺序：用户明确决定 > R9d4具体修订 > R9d3/R9d2/R9d对应范围 > `_authoring/data.json` 的R3-income/R3 PNG。A-01/A-05/A-INCOME-PENDING用R3-income；其他用R3；LAY-01另对照两张R9d修订图。96张原设计PNG和2张LAY修订图均重新实际读取，每批≤4图。一次4图返回发生输出容量截断，未计作已看；随后重读成功，无遗留容量blocker。

| 范围 | 本次目视 | 结论/覆盖边界 |
|---|---:|---|
| 13普通page ID × 1280/1920 × 100/125/150 × day/night | 156/156 | 每张FAIL；含新增 A-INCOME-PENDING 12张 |
| 六场地TERRAIN-F01…F06，1280@100昼夜六标签 | 12/12 | 每张FAIL；主要求合计168张，无漏看 |
| F01/F02其余10组合/场地 | 20/20 | 每张FAIL；包含宽屏100及高缩放 |
| F05/F06 1920@100昼夜 | 4/4 | 每张FAIL；补齐F01/F05/F06的两窗口100昼夜 |
| suite剩余截图（复位/pan/全场等） | 0/117目视；117/117哈希 | not-covered；其JSON测量可作旁证，不能冒充逐图目视 |
| F05/F06 125/150、F03/F04宽屏/高缩放 | 本轮未读相应PNG | PARTIAL/not-covered，不借六标签100图签全变体通过 |
| ZH-G1完整朝向/动画/四边/悬停/徽章/选框矩阵 | 仅主页面当前静帧 | PARTIAL，不批准最终造型 |

192张中96张有相同窗口/主题/比例的索引PNG，96张无精确PNG，使用同窗口100%参考与R9d4明确数值，不冒充同变体效果图。主要求168张中88张有精确索引，80张没有。TERRAIN的“精确索引”只指窗口/主题：设计是连贯地貌提案，实际是六标签主地图，**不是同UI状态**。A-INCOME-PENDING教程背景及LAY-02真实长报价也单列状态差异。缺精确图部分保持not-covered；已有明确规范的确定差异照样判FAIL，不把整页挂“缺设计”而免检。

允许且单独登记的艺术替换：F01由旧湖岸远景变为生产v3草地/林丘近景；F05由港湾全景变为生产海岸沙草近景；F06由盆地水库远景变为生产河道/草地近景。F02/F03/F04分别保持河湾、林地岩坡、峡谷身份。本次静帧未见明显旧矩形接缝，不证明全场/所有平移及动画无缝；不要求凭历史提案新增工程按钮、场地特征卡，不代表用户已批准v3/G1造型。

六项为 **L布局、E元素完整、S样式、O无裁切遮挡、C文案/真实数据语义、A关键动作同屏**。逐图每项记录PASS/FAIL/not-covered；PASS仅指已显示静态状态的该项。任一确定FAIL即该图FAIL；未知项不猜PASS。具体状态/动作执行/hover或未读变体另列，不用功能日志替代图片目视。600/P2依用户决定从本轮布局阻塞中排除，单列发布限制。

## 3. 本轮确定差异

以下不是沿用G2结论；每项均有当前PNG观察，必要时用固定源码、控件rect或原像素补证。完整影响行见逐图表。

| 编号 | 差异与实际/设计值 | 影响 |
|---|---|---|
| G4-TOOL | 左信息额外叠加spacer和HBox间距。100%地图左+20，对+12；1280@125/150土地行x87/89，对76，建造页x327/337，对316/324；高缩放按钮间距仍随字体比例增长，非固定8 | 主地图/六标签；L FAIL |
| G4-CHIP | 100%土地说明下距14（1280）/18（1920），目标12；1920左距18，目标14 | 非建造主地图/六标签100；L FAIL |
| G4-GUIDE | 1280高缩放教程按钮y644/h36，对条顶572+68=640/h36；左内容另多3px内距 | A-05、pending、F01教程；L FAIL |
| G4-RISK | A-02高缩放摘要止于“运行时热量只升不降”，没有寿命损失/热损坏直接后果；风险详情链接紧跟文字，未占风险框底部24px行 | A-02 1280@125/150昼夜；L/C FAIL，P1 |
| G4-EXP-CAPTION | caption两行自然行距21/23/27，对设计行框24/26/28；整个Label高48/52/56不等于两行分别落实 | EXP三页全部36图；L/S FAIL |
| G4-MONEY-BUTTON | 图标在购买按钮左端、报价数字在居中文本末尾；1280@100约x914与492约x1048，未形成图标+数字4px邻接组 | EXP-02全部12图；L/S FAIL |
| G4-REG-ICON | 启用费图标round(11×字体比例)，约11/13/14；R9d4要求16/18/20 | REG全部12图；S FAIL |
| G4-REG-Y | 1920@100首行y224/次行568，对222/566，整体下移2px | REG对应2图；L FAIL |
| G4-LAY-SURFACE | 采购卡平涂#18232B、旧边色/r8，对surface.card渐变#1A2A32→#13222A、边#344C56/r9 | LAY-01全部12图；S FAIL |
| G4-LAY02-SHADOW | 模态渐变已实现，外投影未启用；R3.grad默认modal_shadow=false，缺(0,24)/70/黑60% | LAY-02全部12图；S FAIL |

定点证据：[固定SHA源码片段及行号](acceptance-final-evidence/a3a/r9g4/fixed-source-excerpts.txt)、[像素取样](acceptance-final-evidence/a3a/r9g4/pixel-samples.json)、[差异定义](acceptance-final-evidence/a3a/r9g4/findings.json)。例如LAY-01 1280@100采购卡(1108,424)/(1108,594)均为RGB(24,35,43)，12图相应无文字点均同色；不是GPU未知色差被随意判错。EXP caption36张都按原PNG两行同字体字形行带测距，100示例470–480与491–501，125示例463–474与486–497，150示例480–494与507–521。布局偏差不套“默认允许1–2px”；无法定点解释的光栅差异不列确定FAIL。

没有把REG卡已批准纯底#162831误判为缺渐变：其局部样式沿R9d3§3，R9g-4 caption.scrim渐变已可见。没有把A-03@100的y636/h31误判失败。没有以教程左右按钮顺序、STATE括号正常换行、LAY-01帮助正常折行、LAY-02允许的长正文滚动臆造失败。

## 4. G2修复复核与逐页结果

各普通页均12/12实际查看。以下“已修”仅关闭该差异在已读图中的表现，不等于整页PASS。

| 页 | 当前图确认已落实 | 当前结果与剩余项 |
|---|---|---|
| A-01 | 时间块x188/100宽188，高缩放宽220/244；1920正文16/18/20；高缩放概况底框、六路径、两动作均完整；真实收入1.20/累计12.00、记录10秒 | FAIL：TOOL/CHIP；1920高缩放灰边另blocked |
| A-INCOME-PENDING | 当前—、累计0.00、等待首次结算；8设备/6路径、教程和动作可见，无假0收入 | FAIL：TOOL/CHIP/GUIDE；窄屏100教程E安全包络未闭合 |
| A-05 | 0设备/0收入及6缺少状态正确；高缩放卡底、字号、教程动作尺寸和同屏修正 | FAIL：TOOL/CHIP/GUIDE；不把空场0与未知混同 |
| A-02 | 首卡100为144、高缩放152；“滚动查看全部建筑”可见；高缩放五/四完整短卡；结束建造、确认/取消及六路径完整 | FAIL：TOOL；1280高缩放RISK仍不符；宽屏高缩放灰边另blocked |
| A-03 | 选中高亮/其他淡化、唯一底座框、设备详情、24电量/秒/0热量/590秒、六路径和移动/暂停/升级完整 | FAIL：TOOL/CHIP；宽屏高缩放灰边另blocked；不代批G1 |
| A-11 | 结束横条60高，重开次级按钮位于map+404且为深色；三卡/固定动作、未知收入—、救助未使用及清除/保留说明可读 | FAIL：TOOL/CHIP；G2横条、卡位和1920字号修正已见 |
| STATE-BANKRUPT | 单独核救助已使用状态；与A-11共享结束壳但不伪造经济原因；三卡及动作可见 | FAIL：TOOL/CHIP；括号换行未算裁切 |
| EXP-01 | 完整生产地貌/真实设备/41格金色轮廓，预览比例及旧灰余量修正；研究主按钮240/264/288；费用/余额图标、阴影可见；T1-01中文缺项明确 | FAIL：EXP-CAPTION；双条件缺失未覆盖 |
| EXP-02 | 41×12=492，980→488，科技已研究；预览/阴影/摘要图标已修，两按钮同屏 | FAIL：EXP-CAPTION、MONEY-BUTTON |
| EXP-04 | 余额400、费用492、差92、未购买/科技已研究；返回正常、确认暗金禁用，预览和阴影修复 | FAIL：EXP-CAPTION；科技与资金双缺分支未覆盖 |
| REG-LIST | 6场地身份及F01文案正确，caption透明→深色渐变已修；100六卡完整，高缩放允许滚动/换列；主按钮渐变可见 | FAIL：REG-ICON，宽屏100另REG-Y |
| LAY-01 | 26+26路径行框、“齐全”与“草稿供电路径”；预测/金额/余额分行、16/18/20图标；150底部88px区域完整，详情/载入/删除固定；未应用/不扣款/经营继续 | FAIL：LAY-SURFACE；G2行框与底栏在已读12图已修，完整G1边缘矩阵未覆盖 |
| LAY-02 | 金币图标、设备编号、采购/出售中文、992→997和7保留1出售；冻结时点与确认前重核说明、返回/确认固定；长正文允许滚动 | FAIL：LAY02-SHADOW；r0显示另needs-PM，不把未核枚举伪造成角度已闭合 |
| TERRAIN-F01…F06 | 6标签同屏、当前场地高亮正确；F01/F02补查12组合，F05/F06补查两窗口100昼夜；静帧未见旧拼接缝，F05/F06窄屏保留适配初始地块说明 | FAIL：TOOL/CHIP，F01高缩放另GUIDE；8px安全边距和未看变体仍未关闭 |

## 5. COVER、字体与未验证

依据 [用户决定](../../decisions/2026-11-03-r9g2-cover-and-600font.md)，COVER只批准**F01 1920@100**实际测量组合“适配视口 · 实际%”。本轮已读图中A-01/A-03普通宽屏显示81%，F01带教程显示79%，画布覆盖对应视口；使用实际值，不强行写同一百分比。该局部已落地，但整页仍因上述其他差异FAIL。F05/F06既有“适配初始地块”例外独立保留。

1920@125/150继续75%。A-01/A-03及已读A-02相应图仍能看到上下灰边。R9g-4的A-01/A-03测量UI125暴露约48892px²、UI150约13970px²；**needs-user/blocked**，不能把100批准扩展过去，也不指示执行者擅改缩放。`cover-comparison-24.json`仅作测量对照；本次不冒称其全部操作图片已看。

`blocked-combinations.json`仍有8条：F01 1280@100/150 × day/night × main/reset。100净V=886×455，E顶距约3.8，E高439.2；150净V=872×454，E顶距仍约3.8，不能满足8px安全边距。150六标签工具条实际62px进一步压缩净地图；这是待决/残差，不因没有明显截掉塔顶就关闭。125记录未在该blocked清单，不扩大为已证实失败；本轮不替用户批准安全边距变更。对应逐图O记not-covered并挂blocked，而不是自动PASS。

600：合法Regular fallback按用户决定记 **P2**，不阻塞本轮布局判断；正式发布前必须换可商用CJK 400/600对应face，并复验层级/字距/Windows/macOS。未伪造600来源，没有签“完全一致发布”。

其他未覆盖：完整ZH-G1专属矩阵；地貌/G1最终视觉批准；EXP科技+资金双缺、保存失败/重入；长金额极值、其他存档风险分支；hover/pressed/focus全矩阵与键鼠实际操作；包实际启动/跨平台；suite剩余117图的目视。LAY-02 r0→角度映射仍needs-PM，人民币/金币等读屏文字不当作玩家图标残留；本轮截图里可见的是正式金币图标。

## 6. 证据索引与交接

- [192条完整逐图记录JSON](acceptance-final-evidence/a3a/r9g4/review-results.json) / [CSV](acceptance-final-evidence/a3a/r9g4/review-results.csv)：固定SHA、page ID、实际绝对路径/完整SHA256、窗口/UI/主题、fixture/场景/存档序号/经营时间（来源有提供时）、设计variant/路径/哈希、六项评分、差异/blocked、对照板路径。terrain来源未提供存档序号则不编造，保留隔离fixture及场地身份。
- [192张对照板清单](acceptance-final-evidence/a3a/r9g4/boards.json)：左实际、右设计，原像素1:1、无裁剪/缩放；缺精确图及不同UI状态显式标注。高缩放LAY对照使用R9d100修订图+R9d4定值，不能把板右侧当成同变体稿。
- [309图哈希复核](acceptance-final-evidence/a3a/r9g4/all-309-hashes.json)、[最终完整性](acceptance-final-evidence/a3a/r9g4/final-integrity.json)、[核源/包哈希](acceptance-final-evidence/a3a/r9g4/provenance.json)、[目视过程记录](acceptance-final-evidence/a3a/r9g4/visual-notes.json)。

本轮只写验收报告、证据、done与研究任务交接；不改产品/设计源/release/历史验收，不commit/PR/push/merge。独立读取证据和固定源码；未替执行者补做产品实现，不替用户批准地貌/G1。协作发现：任务头候选仍滞后、指定CSV缺失、执行者少量spot-check不能替代独立全图审阅；本报告明确候选和实际覆盖，未把自动检查通过等同视觉通过。

下一步由统筹按G4具体差异安排返修，保持COVER未批组合、r0及特殊矩阵待审；再对新固定SHA复验。`a3a-r9g4.done`的work_complete仅表示本轮已交图片审阅完成，acceptance_complete=false。**本次为验收结果通知，无需重复批准已有审阅工作；A3a未关闭。**

## 7. 逐张索引

下表包含全部192张，前168条为要求图、后24条为补充；P/F/N分别为该静帧单项PASS/FAIL/not-covered，顺序L/E/S/O/C/A。每条总结果均FAIL。实际及设计完整路径/SHA、场景身份在同编号JSON/CSV中；板链接保留图像审阅入口。

| # | 图 / 原像素对照板 | 六项 L/E/S/O/C/A | 结果 | 差异；待决 | 实际SHA256前12位 |
|---:|---|---|---|---|---|
| 000 | [A-01-1280x720-100-day](acceptance-final-evidence/a3a/r9g4/boards/000-A-01-1280x720-100-day.png) | F/P/P/P/P/P | FAIL | G4-TOOL, G4-CHIP | `2e900f1b92e2` |
| 001 | [A-01-1280x720-100-night](acceptance-final-evidence/a3a/r9g4/boards/001-A-01-1280x720-100-night.png) | F/P/P/P/P/P | FAIL | G4-TOOL, G4-CHIP | `1da0b582051c` |
| 002 | [A-01-1280x720-125-day](acceptance-final-evidence/a3a/r9g4/boards/002-A-01-1280x720-125-day.png) | F/P/P/P/P/P | FAIL | G4-TOOL | `4e536a4ca36c` |
| 003 | [A-01-1280x720-125-night](acceptance-final-evidence/a3a/r9g4/boards/003-A-01-1280x720-125-night.png) | F/P/P/P/P/P | FAIL | G4-TOOL | `ca9259125447` |
| 004 | [A-01-1280x720-150-day](acceptance-final-evidence/a3a/r9g4/boards/004-A-01-1280x720-150-day.png) | F/P/P/P/P/P | FAIL | G4-TOOL | `df1b9a80803d` |
| 005 | [A-01-1280x720-150-night](acceptance-final-evidence/a3a/r9g4/boards/005-A-01-1280x720-150-night.png) | F/P/P/P/P/P | FAIL | G4-TOOL | `5869019cd296` |
| 006 | [A-01-1920x1080-100-day](acceptance-final-evidence/a3a/r9g4/boards/006-A-01-1920x1080-100-day.png) | F/P/P/P/P/P | FAIL | G4-TOOL, G4-CHIP | `281f7647cc6d` |
| 007 | [A-01-1920x1080-100-night](acceptance-final-evidence/a3a/r9g4/boards/007-A-01-1920x1080-100-night.png) | F/P/P/P/P/P | FAIL | G4-TOOL, G4-CHIP | `c11cc94ea408` |
| 008 | [A-01-1920x1080-125-day](acceptance-final-evidence/a3a/r9g4/boards/008-A-01-1920x1080-125-day.png) | F/P/P/N/P/P | FAIL | G4-TOOL；blocked | `44555d301883` |
| 009 | [A-01-1920x1080-125-night](acceptance-final-evidence/a3a/r9g4/boards/009-A-01-1920x1080-125-night.png) | F/P/P/N/P/P | FAIL | G4-TOOL；blocked | `5bdb3b8936af` |
| 010 | [A-01-1920x1080-150-day](acceptance-final-evidence/a3a/r9g4/boards/010-A-01-1920x1080-150-day.png) | F/P/P/N/P/P | FAIL | G4-TOOL；blocked | `206947b8eb20` |
| 011 | [A-01-1920x1080-150-night](acceptance-final-evidence/a3a/r9g4/boards/011-A-01-1920x1080-150-night.png) | F/P/P/N/P/P | FAIL | G4-TOOL；blocked | `bd94e556f9d9` |
| 012 | [A-INCOME-PENDING-1280x720-100-day](acceptance-final-evidence/a3a/r9g4/boards/012-A-INCOME-PENDING-1280x720-100-day.png) | F/P/P/N/P/P | FAIL | G4-TOOL, G4-CHIP；blocked | `40854ee82f8c` |
| 013 | [A-INCOME-PENDING-1280x720-100-night](acceptance-final-evidence/a3a/r9g4/boards/013-A-INCOME-PENDING-1280x720-100-night.png) | F/P/P/N/P/P | FAIL | G4-TOOL, G4-CHIP；blocked | `20444e392947` |
| 014 | [A-INCOME-PENDING-1280x720-125-day](acceptance-final-evidence/a3a/r9g4/boards/014-A-INCOME-PENDING-1280x720-125-day.png) | F/P/P/P/P/P | FAIL | G4-TOOL, G4-GUIDE | `f7f551dd7e83` |
| 015 | [A-INCOME-PENDING-1280x720-125-night](acceptance-final-evidence/a3a/r9g4/boards/015-A-INCOME-PENDING-1280x720-125-night.png) | F/P/P/P/P/P | FAIL | G4-TOOL, G4-GUIDE | `30b767992c0f` |
| 016 | [A-INCOME-PENDING-1280x720-150-day](acceptance-final-evidence/a3a/r9g4/boards/016-A-INCOME-PENDING-1280x720-150-day.png) | F/P/P/P/P/P | FAIL | G4-TOOL, G4-GUIDE | `be933d90fef3` |
| 017 | [A-INCOME-PENDING-1280x720-150-night](acceptance-final-evidence/a3a/r9g4/boards/017-A-INCOME-PENDING-1280x720-150-night.png) | F/P/P/P/P/P | FAIL | G4-TOOL, G4-GUIDE | `12dd1d3afb31` |
| 018 | [A-INCOME-PENDING-1920x1080-100-day](acceptance-final-evidence/a3a/r9g4/boards/018-A-INCOME-PENDING-1920x1080-100-day.png) | F/P/P/P/P/P | FAIL | G4-TOOL, G4-CHIP | `aacc14d26d99` |
| 019 | [A-INCOME-PENDING-1920x1080-100-night](acceptance-final-evidence/a3a/r9g4/boards/019-A-INCOME-PENDING-1920x1080-100-night.png) | F/P/P/P/P/P | FAIL | G4-TOOL, G4-CHIP | `4aba3468ad81` |
| 020 | [A-INCOME-PENDING-1920x1080-125-day](acceptance-final-evidence/a3a/r9g4/boards/020-A-INCOME-PENDING-1920x1080-125-day.png) | F/P/P/P/P/P | FAIL | G4-TOOL | `df185cf873aa` |
| 021 | [A-INCOME-PENDING-1920x1080-125-night](acceptance-final-evidence/a3a/r9g4/boards/021-A-INCOME-PENDING-1920x1080-125-night.png) | F/P/P/P/P/P | FAIL | G4-TOOL | `b4d958a67845` |
| 022 | [A-INCOME-PENDING-1920x1080-150-day](acceptance-final-evidence/a3a/r9g4/boards/022-A-INCOME-PENDING-1920x1080-150-day.png) | F/P/P/P/P/P | FAIL | G4-TOOL | `bdae9c4b1dcf` |
| 023 | [A-INCOME-PENDING-1920x1080-150-night](acceptance-final-evidence/a3a/r9g4/boards/023-A-INCOME-PENDING-1920x1080-150-night.png) | F/P/P/P/P/P | FAIL | G4-TOOL | `5124725f1de1` |
| 024 | [A-02-1280x720-100-day](acceptance-final-evidence/a3a/r9g4/boards/024-A-02-1280x720-100-day.png) | F/P/P/P/P/P | FAIL | G4-TOOL | `1ae8f8139999` |
| 025 | [A-02-1280x720-100-night](acceptance-final-evidence/a3a/r9g4/boards/025-A-02-1280x720-100-night.png) | F/P/P/P/P/P | FAIL | G4-TOOL | `2a880aa72024` |
| 026 | [A-02-1280x720-125-day](acceptance-final-evidence/a3a/r9g4/boards/026-A-02-1280x720-125-day.png) | F/P/P/P/F/P | FAIL | G4-TOOL, G4-RISK | `062dfc2e9478` |
| 027 | [A-02-1280x720-125-night](acceptance-final-evidence/a3a/r9g4/boards/027-A-02-1280x720-125-night.png) | F/P/P/P/F/P | FAIL | G4-TOOL, G4-RISK | `70f67df0d242` |
| 028 | [A-02-1280x720-150-day](acceptance-final-evidence/a3a/r9g4/boards/028-A-02-1280x720-150-day.png) | F/P/P/P/F/P | FAIL | G4-TOOL, G4-RISK | `b20f7c4e59e1` |
| 029 | [A-02-1280x720-150-night](acceptance-final-evidence/a3a/r9g4/boards/029-A-02-1280x720-150-night.png) | F/P/P/P/F/P | FAIL | G4-TOOL, G4-RISK | `a0ec06161939` |
| 030 | [A-02-1920x1080-100-day](acceptance-final-evidence/a3a/r9g4/boards/030-A-02-1920x1080-100-day.png) | F/P/P/P/P/P | FAIL | G4-TOOL | `0aff7d79f450` |
| 031 | [A-02-1920x1080-100-night](acceptance-final-evidence/a3a/r9g4/boards/031-A-02-1920x1080-100-night.png) | F/P/P/P/P/P | FAIL | G4-TOOL | `92b37d0c2bda` |
| 032 | [A-02-1920x1080-125-day](acceptance-final-evidence/a3a/r9g4/boards/032-A-02-1920x1080-125-day.png) | F/P/P/N/P/P | FAIL | G4-TOOL；blocked | `f8bc433c70e2` |
| 033 | [A-02-1920x1080-125-night](acceptance-final-evidence/a3a/r9g4/boards/033-A-02-1920x1080-125-night.png) | F/P/P/N/P/P | FAIL | G4-TOOL；blocked | `139d40a5479c` |
| 034 | [A-02-1920x1080-150-day](acceptance-final-evidence/a3a/r9g4/boards/034-A-02-1920x1080-150-day.png) | F/P/P/N/P/P | FAIL | G4-TOOL；blocked | `b2b014779f63` |
| 035 | [A-02-1920x1080-150-night](acceptance-final-evidence/a3a/r9g4/boards/035-A-02-1920x1080-150-night.png) | F/P/P/N/P/P | FAIL | G4-TOOL；blocked | `6963c5727e23` |
| 036 | [A-03-1280x720-100-day](acceptance-final-evidence/a3a/r9g4/boards/036-A-03-1280x720-100-day.png) | F/P/P/P/P/P | FAIL | G4-TOOL, G4-CHIP | `8e79016b1252` |
| 037 | [A-03-1280x720-100-night](acceptance-final-evidence/a3a/r9g4/boards/037-A-03-1280x720-100-night.png) | F/P/P/P/P/P | FAIL | G4-TOOL, G4-CHIP | `29eaf711e327` |
| 038 | [A-03-1280x720-125-day](acceptance-final-evidence/a3a/r9g4/boards/038-A-03-1280x720-125-day.png) | F/P/P/P/P/P | FAIL | G4-TOOL | `baaa3dd6a05f` |
| 039 | [A-03-1280x720-125-night](acceptance-final-evidence/a3a/r9g4/boards/039-A-03-1280x720-125-night.png) | F/P/P/P/P/P | FAIL | G4-TOOL | `c29e642880c7` |
| 040 | [A-03-1280x720-150-day](acceptance-final-evidence/a3a/r9g4/boards/040-A-03-1280x720-150-day.png) | F/P/P/P/P/P | FAIL | G4-TOOL | `9ae15680ce05` |
| 041 | [A-03-1280x720-150-night](acceptance-final-evidence/a3a/r9g4/boards/041-A-03-1280x720-150-night.png) | F/P/P/P/P/P | FAIL | G4-TOOL | `6623566011f1` |
| 042 | [A-03-1920x1080-100-day](acceptance-final-evidence/a3a/r9g4/boards/042-A-03-1920x1080-100-day.png) | F/P/P/P/P/P | FAIL | G4-TOOL, G4-CHIP | `0efc83061620` |
| 043 | [A-03-1920x1080-100-night](acceptance-final-evidence/a3a/r9g4/boards/043-A-03-1920x1080-100-night.png) | F/P/P/P/P/P | FAIL | G4-TOOL, G4-CHIP | `22754e85c736` |
| 044 | [A-03-1920x1080-125-day](acceptance-final-evidence/a3a/r9g4/boards/044-A-03-1920x1080-125-day.png) | F/P/P/N/P/P | FAIL | G4-TOOL；blocked | `7d5e0fe1fb8a` |
| 045 | [A-03-1920x1080-125-night](acceptance-final-evidence/a3a/r9g4/boards/045-A-03-1920x1080-125-night.png) | F/P/P/N/P/P | FAIL | G4-TOOL；blocked | `b21b045928ce` |
| 046 | [A-03-1920x1080-150-day](acceptance-final-evidence/a3a/r9g4/boards/046-A-03-1920x1080-150-day.png) | F/P/P/N/P/P | FAIL | G4-TOOL；blocked | `c21b1ecb54b0` |
| 047 | [A-03-1920x1080-150-night](acceptance-final-evidence/a3a/r9g4/boards/047-A-03-1920x1080-150-night.png) | F/P/P/N/P/P | FAIL | G4-TOOL；blocked | `55c02b38eed4` |
| 048 | [A-05-1280x720-100-day](acceptance-final-evidence/a3a/r9g4/boards/048-A-05-1280x720-100-day.png) | F/P/P/P/P/P | FAIL | G4-TOOL, G4-CHIP | `a34f526bae79` |
| 049 | [A-05-1280x720-100-night](acceptance-final-evidence/a3a/r9g4/boards/049-A-05-1280x720-100-night.png) | F/P/P/P/P/P | FAIL | G4-TOOL, G4-CHIP | `bbeff9576770` |
| 050 | [A-05-1280x720-125-day](acceptance-final-evidence/a3a/r9g4/boards/050-A-05-1280x720-125-day.png) | F/P/P/P/P/P | FAIL | G4-TOOL, G4-GUIDE | `04e186b5880b` |
| 051 | [A-05-1280x720-125-night](acceptance-final-evidence/a3a/r9g4/boards/051-A-05-1280x720-125-night.png) | F/P/P/P/P/P | FAIL | G4-TOOL, G4-GUIDE | `e759a81cffdf` |
| 052 | [A-05-1280x720-150-day](acceptance-final-evidence/a3a/r9g4/boards/052-A-05-1280x720-150-day.png) | F/P/P/P/P/P | FAIL | G4-TOOL, G4-GUIDE | `f537435d7615` |
| 053 | [A-05-1280x720-150-night](acceptance-final-evidence/a3a/r9g4/boards/053-A-05-1280x720-150-night.png) | F/P/P/P/P/P | FAIL | G4-TOOL, G4-GUIDE | `7386496882e5` |
| 054 | [A-05-1920x1080-100-day](acceptance-final-evidence/a3a/r9g4/boards/054-A-05-1920x1080-100-day.png) | F/P/P/P/P/P | FAIL | G4-TOOL, G4-CHIP | `ce506d3ff007` |
| 055 | [A-05-1920x1080-100-night](acceptance-final-evidence/a3a/r9g4/boards/055-A-05-1920x1080-100-night.png) | F/P/P/P/P/P | FAIL | G4-TOOL, G4-CHIP | `cee79f32df6c` |
| 056 | [A-05-1920x1080-125-day](acceptance-final-evidence/a3a/r9g4/boards/056-A-05-1920x1080-125-day.png) | F/P/P/P/P/P | FAIL | G4-TOOL | `223b20a553f5` |
| 057 | [A-05-1920x1080-125-night](acceptance-final-evidence/a3a/r9g4/boards/057-A-05-1920x1080-125-night.png) | F/P/P/P/P/P | FAIL | G4-TOOL | `0cee014a4fb5` |
| 058 | [A-05-1920x1080-150-day](acceptance-final-evidence/a3a/r9g4/boards/058-A-05-1920x1080-150-day.png) | F/P/P/P/P/P | FAIL | G4-TOOL | `0bb23252f90d` |
| 059 | [A-05-1920x1080-150-night](acceptance-final-evidence/a3a/r9g4/boards/059-A-05-1920x1080-150-night.png) | F/P/P/P/P/P | FAIL | G4-TOOL | `204e0e21cd25` |
| 060 | [A-11-1280x720-100-day](acceptance-final-evidence/a3a/r9g4/boards/060-A-11-1280x720-100-day.png) | F/P/P/P/P/P | FAIL | G4-TOOL, G4-CHIP | `954f5766068a` |
| 061 | [A-11-1280x720-100-night](acceptance-final-evidence/a3a/r9g4/boards/061-A-11-1280x720-100-night.png) | F/P/P/P/P/P | FAIL | G4-TOOL, G4-CHIP | `a96096eeffd4` |
| 062 | [A-11-1280x720-125-day](acceptance-final-evidence/a3a/r9g4/boards/062-A-11-1280x720-125-day.png) | F/P/P/P/P/P | FAIL | G4-TOOL | `c410348c808c` |
| 063 | [A-11-1280x720-125-night](acceptance-final-evidence/a3a/r9g4/boards/063-A-11-1280x720-125-night.png) | F/P/P/P/P/P | FAIL | G4-TOOL | `7e27e8e4f352` |
| 064 | [A-11-1280x720-150-day](acceptance-final-evidence/a3a/r9g4/boards/064-A-11-1280x720-150-day.png) | F/P/P/P/P/P | FAIL | G4-TOOL | `b962a7e45bef` |
| 065 | [A-11-1280x720-150-night](acceptance-final-evidence/a3a/r9g4/boards/065-A-11-1280x720-150-night.png) | F/P/P/P/P/P | FAIL | G4-TOOL | `4d0e4486ff77` |
| 066 | [A-11-1920x1080-100-day](acceptance-final-evidence/a3a/r9g4/boards/066-A-11-1920x1080-100-day.png) | F/P/P/P/P/P | FAIL | G4-TOOL, G4-CHIP | `117605718f3b` |
| 067 | [A-11-1920x1080-100-night](acceptance-final-evidence/a3a/r9g4/boards/067-A-11-1920x1080-100-night.png) | F/P/P/P/P/P | FAIL | G4-TOOL, G4-CHIP | `d41ce58275e6` |
| 068 | [A-11-1920x1080-125-day](acceptance-final-evidence/a3a/r9g4/boards/068-A-11-1920x1080-125-day.png) | F/P/P/P/P/P | FAIL | G4-TOOL | `8cccab6693b9` |
| 069 | [A-11-1920x1080-125-night](acceptance-final-evidence/a3a/r9g4/boards/069-A-11-1920x1080-125-night.png) | F/P/P/P/P/P | FAIL | G4-TOOL | `21970718a0e6` |
| 070 | [A-11-1920x1080-150-day](acceptance-final-evidence/a3a/r9g4/boards/070-A-11-1920x1080-150-day.png) | F/P/P/P/P/P | FAIL | G4-TOOL | `27c369d80f31` |
| 071 | [A-11-1920x1080-150-night](acceptance-final-evidence/a3a/r9g4/boards/071-A-11-1920x1080-150-night.png) | F/P/P/P/P/P | FAIL | G4-TOOL | `1bc1c8c58812` |
| 072 | [STATE-BANKRUPT-1280x720-100-day](acceptance-final-evidence/a3a/r9g4/boards/072-STATE-BANKRUPT-1280x720-100-day.png) | F/P/P/P/P/P | FAIL | G4-TOOL, G4-CHIP | `142a26f3f3ae` |
| 073 | [STATE-BANKRUPT-1280x720-100-night](acceptance-final-evidence/a3a/r9g4/boards/073-STATE-BANKRUPT-1280x720-100-night.png) | F/P/P/P/P/P | FAIL | G4-TOOL, G4-CHIP | `08e5db135a14` |
| 074 | [STATE-BANKRUPT-1280x720-125-day](acceptance-final-evidence/a3a/r9g4/boards/074-STATE-BANKRUPT-1280x720-125-day.png) | F/P/P/P/P/P | FAIL | G4-TOOL | `cb4eae65cca6` |
| 075 | [STATE-BANKRUPT-1280x720-125-night](acceptance-final-evidence/a3a/r9g4/boards/075-STATE-BANKRUPT-1280x720-125-night.png) | F/P/P/P/P/P | FAIL | G4-TOOL | `f647d8b53531` |
| 076 | [STATE-BANKRUPT-1280x720-150-day](acceptance-final-evidence/a3a/r9g4/boards/076-STATE-BANKRUPT-1280x720-150-day.png) | F/P/P/P/P/P | FAIL | G4-TOOL | `a92f9a5facc1` |
| 077 | [STATE-BANKRUPT-1280x720-150-night](acceptance-final-evidence/a3a/r9g4/boards/077-STATE-BANKRUPT-1280x720-150-night.png) | F/P/P/P/P/P | FAIL | G4-TOOL | `4f7695880a68` |
| 078 | [STATE-BANKRUPT-1920x1080-100-day](acceptance-final-evidence/a3a/r9g4/boards/078-STATE-BANKRUPT-1920x1080-100-day.png) | F/P/P/P/P/P | FAIL | G4-TOOL, G4-CHIP | `5398b842c3d7` |
| 079 | [STATE-BANKRUPT-1920x1080-100-night](acceptance-final-evidence/a3a/r9g4/boards/079-STATE-BANKRUPT-1920x1080-100-night.png) | F/P/P/P/P/P | FAIL | G4-TOOL, G4-CHIP | `9ce63e5f1b02` |
| 080 | [STATE-BANKRUPT-1920x1080-125-day](acceptance-final-evidence/a3a/r9g4/boards/080-STATE-BANKRUPT-1920x1080-125-day.png) | F/P/P/P/P/P | FAIL | G4-TOOL | `cbdcf97a531c` |
| 081 | [STATE-BANKRUPT-1920x1080-125-night](acceptance-final-evidence/a3a/r9g4/boards/081-STATE-BANKRUPT-1920x1080-125-night.png) | F/P/P/P/P/P | FAIL | G4-TOOL | `afb78d5e7598` |
| 082 | [STATE-BANKRUPT-1920x1080-150-day](acceptance-final-evidence/a3a/r9g4/boards/082-STATE-BANKRUPT-1920x1080-150-day.png) | F/P/P/P/P/P | FAIL | G4-TOOL | `9d78b68950b8` |
| 083 | [STATE-BANKRUPT-1920x1080-150-night](acceptance-final-evidence/a3a/r9g4/boards/083-STATE-BANKRUPT-1920x1080-150-night.png) | F/P/P/P/P/P | FAIL | G4-TOOL | `dc47a811c716` |
| 084 | [EXP-01-1280x720-100-day](acceptance-final-evidence/a3a/r9g4/boards/084-EXP-01-1280x720-100-day.png) | F/P/F/P/P/P | FAIL | G4-EXP-CAPTION | `3724248ee1cf` |
| 085 | [EXP-01-1280x720-100-night](acceptance-final-evidence/a3a/r9g4/boards/085-EXP-01-1280x720-100-night.png) | F/P/F/P/P/P | FAIL | G4-EXP-CAPTION | `d565b412f61d` |
| 086 | [EXP-01-1280x720-125-day](acceptance-final-evidence/a3a/r9g4/boards/086-EXP-01-1280x720-125-day.png) | F/P/F/P/P/P | FAIL | G4-EXP-CAPTION | `2f0d1214b3d0` |
| 087 | [EXP-01-1280x720-125-night](acceptance-final-evidence/a3a/r9g4/boards/087-EXP-01-1280x720-125-night.png) | F/P/F/P/P/P | FAIL | G4-EXP-CAPTION | `1a4c714f55e0` |
| 088 | [EXP-01-1280x720-150-day](acceptance-final-evidence/a3a/r9g4/boards/088-EXP-01-1280x720-150-day.png) | F/P/F/P/P/P | FAIL | G4-EXP-CAPTION | `7c01564d63c4` |
| 089 | [EXP-01-1280x720-150-night](acceptance-final-evidence/a3a/r9g4/boards/089-EXP-01-1280x720-150-night.png) | F/P/F/P/P/P | FAIL | G4-EXP-CAPTION | `32995989ca23` |
| 090 | [EXP-01-1920x1080-100-day](acceptance-final-evidence/a3a/r9g4/boards/090-EXP-01-1920x1080-100-day.png) | F/P/F/P/P/P | FAIL | G4-EXP-CAPTION | `564ac09f6fbf` |
| 091 | [EXP-01-1920x1080-100-night](acceptance-final-evidence/a3a/r9g4/boards/091-EXP-01-1920x1080-100-night.png) | F/P/F/P/P/P | FAIL | G4-EXP-CAPTION | `de65e0939817` |
| 092 | [EXP-01-1920x1080-125-day](acceptance-final-evidence/a3a/r9g4/boards/092-EXP-01-1920x1080-125-day.png) | F/P/F/P/P/P | FAIL | G4-EXP-CAPTION | `b15cc18a519e` |
| 093 | [EXP-01-1920x1080-125-night](acceptance-final-evidence/a3a/r9g4/boards/093-EXP-01-1920x1080-125-night.png) | F/P/F/P/P/P | FAIL | G4-EXP-CAPTION | `6574be0aa704` |
| 094 | [EXP-01-1920x1080-150-day](acceptance-final-evidence/a3a/r9g4/boards/094-EXP-01-1920x1080-150-day.png) | F/P/F/P/P/P | FAIL | G4-EXP-CAPTION | `f7723afbbbcc` |
| 095 | [EXP-01-1920x1080-150-night](acceptance-final-evidence/a3a/r9g4/boards/095-EXP-01-1920x1080-150-night.png) | F/P/F/P/P/P | FAIL | G4-EXP-CAPTION | `6d5e61874059` |
| 096 | [EXP-02-1280x720-100-day](acceptance-final-evidence/a3a/r9g4/boards/096-EXP-02-1280x720-100-day.png) | F/P/F/P/P/P | FAIL | G4-EXP-CAPTION, G4-MONEY-BUTTON | `e28376173dc3` |
| 097 | [EXP-02-1280x720-100-night](acceptance-final-evidence/a3a/r9g4/boards/097-EXP-02-1280x720-100-night.png) | F/P/F/P/P/P | FAIL | G4-EXP-CAPTION, G4-MONEY-BUTTON | `1438ddfcdb70` |
| 098 | [EXP-02-1280x720-125-day](acceptance-final-evidence/a3a/r9g4/boards/098-EXP-02-1280x720-125-day.png) | F/P/F/P/P/P | FAIL | G4-EXP-CAPTION, G4-MONEY-BUTTON | `422dbeb0810c` |
| 099 | [EXP-02-1280x720-125-night](acceptance-final-evidence/a3a/r9g4/boards/099-EXP-02-1280x720-125-night.png) | F/P/F/P/P/P | FAIL | G4-EXP-CAPTION, G4-MONEY-BUTTON | `5a99cadea362` |
| 100 | [EXP-02-1280x720-150-day](acceptance-final-evidence/a3a/r9g4/boards/100-EXP-02-1280x720-150-day.png) | F/P/F/P/P/P | FAIL | G4-EXP-CAPTION, G4-MONEY-BUTTON | `16515a775590` |
| 101 | [EXP-02-1280x720-150-night](acceptance-final-evidence/a3a/r9g4/boards/101-EXP-02-1280x720-150-night.png) | F/P/F/P/P/P | FAIL | G4-EXP-CAPTION, G4-MONEY-BUTTON | `1e2bc099c13c` |
| 102 | [EXP-02-1920x1080-100-day](acceptance-final-evidence/a3a/r9g4/boards/102-EXP-02-1920x1080-100-day.png) | F/P/F/P/P/P | FAIL | G4-EXP-CAPTION, G4-MONEY-BUTTON | `2da7ed89c5f1` |
| 103 | [EXP-02-1920x1080-100-night](acceptance-final-evidence/a3a/r9g4/boards/103-EXP-02-1920x1080-100-night.png) | F/P/F/P/P/P | FAIL | G4-EXP-CAPTION, G4-MONEY-BUTTON | `6a6e439a10a3` |
| 104 | [EXP-02-1920x1080-125-day](acceptance-final-evidence/a3a/r9g4/boards/104-EXP-02-1920x1080-125-day.png) | F/P/F/P/P/P | FAIL | G4-EXP-CAPTION, G4-MONEY-BUTTON | `f0730e122612` |
| 105 | [EXP-02-1920x1080-125-night](acceptance-final-evidence/a3a/r9g4/boards/105-EXP-02-1920x1080-125-night.png) | F/P/F/P/P/P | FAIL | G4-EXP-CAPTION, G4-MONEY-BUTTON | `7d3866b99676` |
| 106 | [EXP-02-1920x1080-150-day](acceptance-final-evidence/a3a/r9g4/boards/106-EXP-02-1920x1080-150-day.png) | F/P/F/P/P/P | FAIL | G4-EXP-CAPTION, G4-MONEY-BUTTON | `3db9ad2acea8` |
| 107 | [EXP-02-1920x1080-150-night](acceptance-final-evidence/a3a/r9g4/boards/107-EXP-02-1920x1080-150-night.png) | F/P/F/P/P/P | FAIL | G4-EXP-CAPTION, G4-MONEY-BUTTON | `8293556e27df` |
| 108 | [EXP-04-1280x720-100-day](acceptance-final-evidence/a3a/r9g4/boards/108-EXP-04-1280x720-100-day.png) | F/P/F/P/P/P | FAIL | G4-EXP-CAPTION | `22311551136b` |
| 109 | [EXP-04-1280x720-100-night](acceptance-final-evidence/a3a/r9g4/boards/109-EXP-04-1280x720-100-night.png) | F/P/F/P/P/P | FAIL | G4-EXP-CAPTION | `529c81d283d1` |
| 110 | [EXP-04-1280x720-125-day](acceptance-final-evidence/a3a/r9g4/boards/110-EXP-04-1280x720-125-day.png) | F/P/F/P/P/P | FAIL | G4-EXP-CAPTION | `be95bcb2a847` |
| 111 | [EXP-04-1280x720-125-night](acceptance-final-evidence/a3a/r9g4/boards/111-EXP-04-1280x720-125-night.png) | F/P/F/P/P/P | FAIL | G4-EXP-CAPTION | `668e6f41c25e` |
| 112 | [EXP-04-1280x720-150-day](acceptance-final-evidence/a3a/r9g4/boards/112-EXP-04-1280x720-150-day.png) | F/P/F/P/P/P | FAIL | G4-EXP-CAPTION | `58fde179c66e` |
| 113 | [EXP-04-1280x720-150-night](acceptance-final-evidence/a3a/r9g4/boards/113-EXP-04-1280x720-150-night.png) | F/P/F/P/P/P | FAIL | G4-EXP-CAPTION | `b8ef5442b1a8` |
| 114 | [EXP-04-1920x1080-100-day](acceptance-final-evidence/a3a/r9g4/boards/114-EXP-04-1920x1080-100-day.png) | F/P/F/P/P/P | FAIL | G4-EXP-CAPTION | `480d49b5642f` |
| 115 | [EXP-04-1920x1080-100-night](acceptance-final-evidence/a3a/r9g4/boards/115-EXP-04-1920x1080-100-night.png) | F/P/F/P/P/P | FAIL | G4-EXP-CAPTION | `4d220d86b44d` |
| 116 | [EXP-04-1920x1080-125-day](acceptance-final-evidence/a3a/r9g4/boards/116-EXP-04-1920x1080-125-day.png) | F/P/F/P/P/P | FAIL | G4-EXP-CAPTION | `9a67997e637d` |
| 117 | [EXP-04-1920x1080-125-night](acceptance-final-evidence/a3a/r9g4/boards/117-EXP-04-1920x1080-125-night.png) | F/P/F/P/P/P | FAIL | G4-EXP-CAPTION | `bfcd3851c044` |
| 118 | [EXP-04-1920x1080-150-day](acceptance-final-evidence/a3a/r9g4/boards/118-EXP-04-1920x1080-150-day.png) | F/P/F/P/P/P | FAIL | G4-EXP-CAPTION | `bbf88462fc72` |
| 119 | [EXP-04-1920x1080-150-night](acceptance-final-evidence/a3a/r9g4/boards/119-EXP-04-1920x1080-150-night.png) | F/P/F/P/P/P | FAIL | G4-EXP-CAPTION | `8d40ce6eb5b2` |
| 120 | [REG-LIST-1280x720-100-day](acceptance-final-evidence/a3a/r9g4/boards/120-REG-LIST-1280x720-100-day.png) | P/P/F/P/P/P | FAIL | G4-REG-ICON | `f761a5f01cdd` |
| 121 | [REG-LIST-1280x720-100-night](acceptance-final-evidence/a3a/r9g4/boards/121-REG-LIST-1280x720-100-night.png) | P/P/F/P/P/P | FAIL | G4-REG-ICON | `0cc58f2763d0` |
| 122 | [REG-LIST-1280x720-125-day](acceptance-final-evidence/a3a/r9g4/boards/122-REG-LIST-1280x720-125-day.png) | P/P/F/P/P/P | FAIL | G4-REG-ICON | `105c6d9cb668` |
| 123 | [REG-LIST-1280x720-125-night](acceptance-final-evidence/a3a/r9g4/boards/123-REG-LIST-1280x720-125-night.png) | P/P/F/P/P/P | FAIL | G4-REG-ICON | `d3b8964c5ec4` |
| 124 | [REG-LIST-1280x720-150-day](acceptance-final-evidence/a3a/r9g4/boards/124-REG-LIST-1280x720-150-day.png) | P/P/F/P/P/P | FAIL | G4-REG-ICON | `448f321a3b24` |
| 125 | [REG-LIST-1280x720-150-night](acceptance-final-evidence/a3a/r9g4/boards/125-REG-LIST-1280x720-150-night.png) | P/P/F/P/P/P | FAIL | G4-REG-ICON | `9caf215ebd2a` |
| 126 | [REG-LIST-1920x1080-100-day](acceptance-final-evidence/a3a/r9g4/boards/126-REG-LIST-1920x1080-100-day.png) | F/P/F/P/P/P | FAIL | G4-REG-ICON, G4-REG-Y | `4fb59a4793da` |
| 127 | [REG-LIST-1920x1080-100-night](acceptance-final-evidence/a3a/r9g4/boards/127-REG-LIST-1920x1080-100-night.png) | F/P/F/P/P/P | FAIL | G4-REG-ICON, G4-REG-Y | `442c48f79694` |
| 128 | [REG-LIST-1920x1080-125-day](acceptance-final-evidence/a3a/r9g4/boards/128-REG-LIST-1920x1080-125-day.png) | P/P/F/P/P/P | FAIL | G4-REG-ICON | `2f804046b526` |
| 129 | [REG-LIST-1920x1080-125-night](acceptance-final-evidence/a3a/r9g4/boards/129-REG-LIST-1920x1080-125-night.png) | P/P/F/P/P/P | FAIL | G4-REG-ICON | `142246acf0d7` |
| 130 | [REG-LIST-1920x1080-150-day](acceptance-final-evidence/a3a/r9g4/boards/130-REG-LIST-1920x1080-150-day.png) | P/P/F/P/P/P | FAIL | G4-REG-ICON | `050f414181d7` |
| 131 | [REG-LIST-1920x1080-150-night](acceptance-final-evidence/a3a/r9g4/boards/131-REG-LIST-1920x1080-150-night.png) | P/P/F/P/P/P | FAIL | G4-REG-ICON | `fd659b504ea7` |
| 132 | [LAY-01-1280x720-100-day](acceptance-final-evidence/a3a/r9g4/boards/132-LAY-01-1280x720-100-day.png) | P/P/F/P/P/P | FAIL | G4-LAY-SURFACE | `97837dab8f77` |
| 133 | [LAY-01-1280x720-100-night](acceptance-final-evidence/a3a/r9g4/boards/133-LAY-01-1280x720-100-night.png) | P/P/F/P/P/P | FAIL | G4-LAY-SURFACE | `e712ee879e0b` |
| 134 | [LAY-01-1280x720-125-day](acceptance-final-evidence/a3a/r9g4/boards/134-LAY-01-1280x720-125-day.png) | P/P/F/P/P/P | FAIL | G4-LAY-SURFACE | `6eeda7a782fc` |
| 135 | [LAY-01-1280x720-125-night](acceptance-final-evidence/a3a/r9g4/boards/135-LAY-01-1280x720-125-night.png) | P/P/F/P/P/P | FAIL | G4-LAY-SURFACE | `cb71c0b0f40a` |
| 136 | [LAY-01-1280x720-150-day](acceptance-final-evidence/a3a/r9g4/boards/136-LAY-01-1280x720-150-day.png) | P/P/F/P/P/P | FAIL | G4-LAY-SURFACE | `eefb11e5e45a` |
| 137 | [LAY-01-1280x720-150-night](acceptance-final-evidence/a3a/r9g4/boards/137-LAY-01-1280x720-150-night.png) | P/P/F/P/P/P | FAIL | G4-LAY-SURFACE | `19fac5bdceeb` |
| 138 | [LAY-01-1920x1080-100-day](acceptance-final-evidence/a3a/r9g4/boards/138-LAY-01-1920x1080-100-day.png) | P/P/F/P/P/P | FAIL | G4-LAY-SURFACE | `f15a0fdbd139` |
| 139 | [LAY-01-1920x1080-100-night](acceptance-final-evidence/a3a/r9g4/boards/139-LAY-01-1920x1080-100-night.png) | P/P/F/P/P/P | FAIL | G4-LAY-SURFACE | `ee7aac96c289` |
| 140 | [LAY-01-1920x1080-125-day](acceptance-final-evidence/a3a/r9g4/boards/140-LAY-01-1920x1080-125-day.png) | P/P/F/P/P/P | FAIL | G4-LAY-SURFACE | `9899ced86293` |
| 141 | [LAY-01-1920x1080-125-night](acceptance-final-evidence/a3a/r9g4/boards/141-LAY-01-1920x1080-125-night.png) | P/P/F/P/P/P | FAIL | G4-LAY-SURFACE | `27670a0b2ef2` |
| 142 | [LAY-01-1920x1080-150-day](acceptance-final-evidence/a3a/r9g4/boards/142-LAY-01-1920x1080-150-day.png) | P/P/F/P/P/P | FAIL | G4-LAY-SURFACE | `dcfe74f34e30` |
| 143 | [LAY-01-1920x1080-150-night](acceptance-final-evidence/a3a/r9g4/boards/143-LAY-01-1920x1080-150-night.png) | P/P/F/P/P/P | FAIL | G4-LAY-SURFACE | `df38c7bc8f61` |
| 144 | [LAY-02-1280x720-100-day](acceptance-final-evidence/a3a/r9g4/boards/144-LAY-02-1280x720-100-day.png) | P/P/F/P/N/P | FAIL | G4-LAY02-SHADOW；blocked | `afa8223f07c3` |
| 145 | [LAY-02-1280x720-100-night](acceptance-final-evidence/a3a/r9g4/boards/145-LAY-02-1280x720-100-night.png) | P/P/F/P/N/P | FAIL | G4-LAY02-SHADOW；blocked | `2f3e846ae0ae` |
| 146 | [LAY-02-1280x720-125-day](acceptance-final-evidence/a3a/r9g4/boards/146-LAY-02-1280x720-125-day.png) | P/P/F/P/N/P | FAIL | G4-LAY02-SHADOW；blocked | `0508a79ad010` |
| 147 | [LAY-02-1280x720-125-night](acceptance-final-evidence/a3a/r9g4/boards/147-LAY-02-1280x720-125-night.png) | P/P/F/P/N/P | FAIL | G4-LAY02-SHADOW；blocked | `5172a507ca0a` |
| 148 | [LAY-02-1280x720-150-day](acceptance-final-evidence/a3a/r9g4/boards/148-LAY-02-1280x720-150-day.png) | P/P/F/P/N/P | FAIL | G4-LAY02-SHADOW；blocked | `da1e7600a4fe` |
| 149 | [LAY-02-1280x720-150-night](acceptance-final-evidence/a3a/r9g4/boards/149-LAY-02-1280x720-150-night.png) | P/P/F/P/N/P | FAIL | G4-LAY02-SHADOW；blocked | `7dae8e2fa271` |
| 150 | [LAY-02-1920x1080-100-day](acceptance-final-evidence/a3a/r9g4/boards/150-LAY-02-1920x1080-100-day.png) | P/P/F/P/N/P | FAIL | G4-LAY02-SHADOW；blocked | `19b4b88a1579` |
| 151 | [LAY-02-1920x1080-100-night](acceptance-final-evidence/a3a/r9g4/boards/151-LAY-02-1920x1080-100-night.png) | P/P/F/P/N/P | FAIL | G4-LAY02-SHADOW；blocked | `62a084506db9` |
| 152 | [LAY-02-1920x1080-125-day](acceptance-final-evidence/a3a/r9g4/boards/152-LAY-02-1920x1080-125-day.png) | P/P/F/P/N/P | FAIL | G4-LAY02-SHADOW；blocked | `451bbe2ce1e7` |
| 153 | [LAY-02-1920x1080-125-night](acceptance-final-evidence/a3a/r9g4/boards/153-LAY-02-1920x1080-125-night.png) | P/P/F/P/N/P | FAIL | G4-LAY02-SHADOW；blocked | `a7ab6d79d937` |
| 154 | [LAY-02-1920x1080-150-day](acceptance-final-evidence/a3a/r9g4/boards/154-LAY-02-1920x1080-150-day.png) | P/P/F/P/N/P | FAIL | G4-LAY02-SHADOW；blocked | `e27293e5f2a1` |
| 155 | [LAY-02-1920x1080-150-night](acceptance-final-evidence/a3a/r9g4/boards/155-LAY-02-1920x1080-150-night.png) | P/P/F/P/N/P | FAIL | G4-LAY02-SHADOW；blocked | `9e06e115521b` |
| 156 | [TERRAIN-F01-1280x720-100-day](acceptance-final-evidence/a3a/r9g4/boards/156-TERRAIN-F01-1280x720-100-day.png) | F/P/P/N/P/P | FAIL | G4-TOOL, G4-CHIP；blocked | `03807c6418ef` |
| 157 | [TERRAIN-F01-1280x720-100-night](acceptance-final-evidence/a3a/r9g4/boards/157-TERRAIN-F01-1280x720-100-night.png) | F/P/P/N/P/P | FAIL | G4-TOOL, G4-CHIP；blocked | `0e81b0ce27df` |
| 158 | [TERRAIN-F02-1280x720-100-day](acceptance-final-evidence/a3a/r9g4/boards/158-TERRAIN-F02-1280x720-100-day.png) | F/P/P/P/P/P | FAIL | G4-TOOL, G4-CHIP | `d89e09cf9296` |
| 159 | [TERRAIN-F02-1280x720-100-night](acceptance-final-evidence/a3a/r9g4/boards/159-TERRAIN-F02-1280x720-100-night.png) | F/P/P/P/P/P | FAIL | G4-TOOL, G4-CHIP | `121d7d902f55` |
| 160 | [TERRAIN-F03-1280x720-100-day](acceptance-final-evidence/a3a/r9g4/boards/160-TERRAIN-F03-1280x720-100-day.png) | F/P/P/P/P/P | FAIL | G4-TOOL, G4-CHIP | `9e68923b2cef` |
| 161 | [TERRAIN-F03-1280x720-100-night](acceptance-final-evidence/a3a/r9g4/boards/161-TERRAIN-F03-1280x720-100-night.png) | F/P/P/P/P/P | FAIL | G4-TOOL, G4-CHIP | `417c00dd94be` |
| 162 | [TERRAIN-F04-1280x720-100-day](acceptance-final-evidence/a3a/r9g4/boards/162-TERRAIN-F04-1280x720-100-day.png) | F/P/P/P/P/P | FAIL | G4-TOOL, G4-CHIP | `7e0983852b5c` |
| 163 | [TERRAIN-F04-1280x720-100-night](acceptance-final-evidence/a3a/r9g4/boards/163-TERRAIN-F04-1280x720-100-night.png) | F/P/P/P/P/P | FAIL | G4-TOOL, G4-CHIP | `759b3742f5ca` |
| 164 | [TERRAIN-F05-1280x720-100-day](acceptance-final-evidence/a3a/r9g4/boards/164-TERRAIN-F05-1280x720-100-day.png) | F/P/P/P/P/P | FAIL | G4-TOOL, G4-CHIP | `3a273d8db506` |
| 165 | [TERRAIN-F05-1280x720-100-night](acceptance-final-evidence/a3a/r9g4/boards/165-TERRAIN-F05-1280x720-100-night.png) | F/P/P/P/P/P | FAIL | G4-TOOL, G4-CHIP | `7f8179ed096e` |
| 166 | [TERRAIN-F06-1280x720-100-day](acceptance-final-evidence/a3a/r9g4/boards/166-TERRAIN-F06-1280x720-100-day.png) | F/P/P/P/P/P | FAIL | G4-TOOL, G4-CHIP | `85b57e9656fc` |
| 167 | [TERRAIN-F06-1280x720-100-night](acceptance-final-evidence/a3a/r9g4/boards/167-TERRAIN-F06-1280x720-100-night.png) | F/P/P/P/P/P | FAIL | G4-TOOL, G4-CHIP | `f1d12c28bbe5` |
| 168 | [TERRAIN-F01-1280x720-125-day](acceptance-final-evidence/a3a/r9g4/boards/168-TERRAIN-F01-1280x720-125-day.png) | F/P/P/P/P/P | FAIL | G4-TOOL, G4-GUIDE | `e287bfe8cd4e` |
| 169 | [TERRAIN-F01-1280x720-125-night](acceptance-final-evidence/a3a/r9g4/boards/169-TERRAIN-F01-1280x720-125-night.png) | F/P/P/P/P/P | FAIL | G4-TOOL, G4-GUIDE | `97e63f93d6b7` |
| 170 | [TERRAIN-F01-1280x720-150-day](acceptance-final-evidence/a3a/r9g4/boards/170-TERRAIN-F01-1280x720-150-day.png) | F/P/P/N/P/P | FAIL | G4-TOOL, G4-GUIDE；blocked | `619186b34810` |
| 171 | [TERRAIN-F01-1280x720-150-night](acceptance-final-evidence/a3a/r9g4/boards/171-TERRAIN-F01-1280x720-150-night.png) | F/P/P/N/P/P | FAIL | G4-TOOL, G4-GUIDE；blocked | `2185eee2b9f4` |
| 172 | [TERRAIN-F01-1920x1080-100-day](acceptance-final-evidence/a3a/r9g4/boards/172-TERRAIN-F01-1920x1080-100-day.png) | F/P/P/P/P/P | FAIL | G4-TOOL, G4-CHIP | `e444db468d5e` |
| 173 | [TERRAIN-F01-1920x1080-100-night](acceptance-final-evidence/a3a/r9g4/boards/173-TERRAIN-F01-1920x1080-100-night.png) | F/P/P/P/P/P | FAIL | G4-TOOL, G4-CHIP | `5c6f8fcaed66` |
| 174 | [TERRAIN-F01-1920x1080-125-day](acceptance-final-evidence/a3a/r9g4/boards/174-TERRAIN-F01-1920x1080-125-day.png) | F/P/P/P/P/P | FAIL | G4-TOOL | `d184c6331a59` |
| 175 | [TERRAIN-F01-1920x1080-125-night](acceptance-final-evidence/a3a/r9g4/boards/175-TERRAIN-F01-1920x1080-125-night.png) | F/P/P/P/P/P | FAIL | G4-TOOL | `c30b2ad3d5ab` |
| 176 | [TERRAIN-F01-1920x1080-150-day](acceptance-final-evidence/a3a/r9g4/boards/176-TERRAIN-F01-1920x1080-150-day.png) | F/P/P/P/P/P | FAIL | G4-TOOL | `18be76df03a5` |
| 177 | [TERRAIN-F01-1920x1080-150-night](acceptance-final-evidence/a3a/r9g4/boards/177-TERRAIN-F01-1920x1080-150-night.png) | F/P/P/P/P/P | FAIL | G4-TOOL | `f74b491af29e` |
| 178 | [TERRAIN-F02-1280x720-125-day](acceptance-final-evidence/a3a/r9g4/boards/178-TERRAIN-F02-1280x720-125-day.png) | F/P/P/P/P/P | FAIL | G4-TOOL | `c06434945138` |
| 179 | [TERRAIN-F02-1280x720-125-night](acceptance-final-evidence/a3a/r9g4/boards/179-TERRAIN-F02-1280x720-125-night.png) | F/P/P/P/P/P | FAIL | G4-TOOL | `65b1279480a7` |
| 180 | [TERRAIN-F02-1280x720-150-day](acceptance-final-evidence/a3a/r9g4/boards/180-TERRAIN-F02-1280x720-150-day.png) | F/P/P/P/P/P | FAIL | G4-TOOL | `acd8d1c40060` |
| 181 | [TERRAIN-F02-1280x720-150-night](acceptance-final-evidence/a3a/r9g4/boards/181-TERRAIN-F02-1280x720-150-night.png) | F/P/P/P/P/P | FAIL | G4-TOOL | `1980f63448e7` |
| 182 | [TERRAIN-F02-1920x1080-100-day](acceptance-final-evidence/a3a/r9g4/boards/182-TERRAIN-F02-1920x1080-100-day.png) | F/P/P/P/P/P | FAIL | G4-TOOL, G4-CHIP | `993577eff93b` |
| 183 | [TERRAIN-F02-1920x1080-100-night](acceptance-final-evidence/a3a/r9g4/boards/183-TERRAIN-F02-1920x1080-100-night.png) | F/P/P/P/P/P | FAIL | G4-TOOL, G4-CHIP | `6b62313f812c` |
| 184 | [TERRAIN-F02-1920x1080-125-day](acceptance-final-evidence/a3a/r9g4/boards/184-TERRAIN-F02-1920x1080-125-day.png) | F/P/P/P/P/P | FAIL | G4-TOOL | `09ec64b26839` |
| 185 | [TERRAIN-F02-1920x1080-125-night](acceptance-final-evidence/a3a/r9g4/boards/185-TERRAIN-F02-1920x1080-125-night.png) | F/P/P/P/P/P | FAIL | G4-TOOL | `d63f3be81da1` |
| 186 | [TERRAIN-F02-1920x1080-150-day](acceptance-final-evidence/a3a/r9g4/boards/186-TERRAIN-F02-1920x1080-150-day.png) | F/P/P/P/P/P | FAIL | G4-TOOL | `6a1aae3af2ef` |
| 187 | [TERRAIN-F02-1920x1080-150-night](acceptance-final-evidence/a3a/r9g4/boards/187-TERRAIN-F02-1920x1080-150-night.png) | F/P/P/P/P/P | FAIL | G4-TOOL | `3d89902b3446` |
| 188 | [TERRAIN-F05-1920x1080-100-day](acceptance-final-evidence/a3a/r9g4/boards/188-TERRAIN-F05-1920x1080-100-day.png) | F/P/P/P/P/P | FAIL | G4-TOOL, G4-CHIP | `3cfa2f8dd8c1` |
| 189 | [TERRAIN-F05-1920x1080-100-night](acceptance-final-evidence/a3a/r9g4/boards/189-TERRAIN-F05-1920x1080-100-night.png) | F/P/P/P/P/P | FAIL | G4-TOOL, G4-CHIP | `0a6c1d5fec47` |
| 190 | [TERRAIN-F06-1920x1080-100-day](acceptance-final-evidence/a3a/r9g4/boards/190-TERRAIN-F06-1920x1080-100-day.png) | F/P/P/P/P/P | FAIL | G4-TOOL, G4-CHIP | `87594a1eb2a1` |
| 191 | [TERRAIN-F06-1920x1080-100-night](acceptance-final-evidence/a3a/r9g4/boards/191-TERRAIN-F06-1920x1080-100-night.png) | F/P/P/P/P/P | FAIL | G4-TOOL, G4-CHIP | `224c897dbf7e` |
