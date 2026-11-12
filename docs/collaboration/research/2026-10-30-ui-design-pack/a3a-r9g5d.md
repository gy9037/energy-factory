# R9g5d 第一道人机与视觉独立验收

**结论：needs-fix，整体 FAIL；特殊矩阵覆盖 PARTIAL。不是“有限 PASS”，不是最终验收通过或发布批准。** 本轮第一道审查交付完成，产品任务不能关闭。唯一统筹须将确定差异返给原执行者，修复后用新固定版本复验，再另行终验。

192/192 主清单条目、追加专项 36/36 已实际逐图目视，每批不超过 4 张源图；没有以 R9c/R9g/R9g2/R9g4 旧结论替代。主图逐项六维评分为 **150 FAIL、34 PASS、8 PARTIAL**；追加专项为 **18 FAIL、10 PASS、8 PARTIAL**。这里单张 PASS 仅针对当前快照及本轮已批准的布局验收范围，不能抵消整体验收失败、未看滚动内容、交互未验证或字体发布门槛。

## 身份、版本与证据

- 接受：2026-11-04T19:16:54.675881+08:00；模型 **gpt-6-astra**，已核本人 rollout 的 `turn_context.model`，没有据会话旧称猜测。session `01a19c3e-52f7-7951-b3a7-f4fc51a728ed`；当前 terminal ID 未暴露。最初“精确型号未暴露”的接受记录保留，后续实证补充见 [model-identity.json](acceptance-final-evidence/a3a/r9g5d/model-identity.json)。
- 参与关系：本会话为独立 A3，只参与历史审查，**未实施本轮产品或测试**。没有自修实现；只写本轮新审查证据、报告及任务交接。无 commit/push/PR/merge/发布。
- 源码／测试固定 `9d8a3f207a517508455dbe0f59599f87ea39e5ba`；报告固定 `64a1452d548265b7f9aad941875b3220299f0f5f`；执行 done 固定 `f8ea99d544912b4164d75b973533e6efcae7d366`。读源对象是固定 suite runtime，2447 个 Git blob 与固定源码核对一致，不审可变产品工作树代替它。
- `P=/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2`；`E=P/docs/verification/evidence/ui-layout/r3s1`；`N=E/r9g5d`；`S=E/suite-r3r9g5d/runtime`。本文 `S/…:行号` 均指该已核固定快照。
- 本轮独立证据目录：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/acceptance-final-evidence/a3a/r9g5d/`。
- 345 张交付图哈希（309 新场景＋36 专项）、192 清单身份、7 项包文件哈希全部一致；结束时再次核 2447 运行输入、7 包文件及已审主图／专项图，零变化。另核原 A3b 可定位图及 70 张特殊候选图哈希；哈希核验不计为目视通过。见 [provenance](acceptance-final-evidence/a3a/r9g5d/provenance.json)、[final-integrity](acceptance-final-evidence/a3a/r9g5d/final-integrity.json)。

候选目录 `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/release/2026-11-04_ui_r9g5d_candidate/`：

| 文件 | SHA256 |
|---|---|
| EnergyFactoryFormalF1.zip | `9b8590fdb700472e9157bc2f539953f0e81a4b26a9b7d1f8480d0069c6bcfbf1` |
| app 可执行文件 | `27e8524c98eb034cd868f5b77e0281765e81609ca0e707dca876bef350877013` |
| app PCK | `1ed9c701f719118447ec6d13889271fd66fd8969bca49b50e579c1f98b58349f` |
| demo-save/world-1.json | `e7476079ffa255d59bf0390d16f2014e2f215aef00de500b01a54529b4d7ad57` |

实际参考为 `_authoring/data.json` 当前 variant／图路径，加 R9d3、R9d4、R9d5 后续定值及已记录决定；192 项映射与现行 data 一致，设计图重新计算哈希。旧高缩放 PNG 被后续明确尺寸替换的部分按新定值，不把旧图溢出当目标。生产 terrain-v3 是 HANDOFF 已说明的生产适配，旧整幅方向图不能冒充直接接入层；也不能据设计的技术 pass 代用户最终地貌批准。[设计映射核对](acceptance-final-evidence/a3a/r9g5d/design-mapping-audit.json)保留当前设计图 SHA。

## 返唯一原执行者的三项确定差异

完整逐项路径、实际／设计 SHA、原因及最小修改边界在 [findings.json](acceptance-final-evidence/a3a/r9g5d/findings.json)。以下是已验证差异，不是待确认的审美建议。

| ID / 级别 | 实际与依据 | 最小返修要求 |
|---|---|---|
| **G5-TOOL-BG / P2** | 地图工具栏背景透出根色 `#14181C`，设计 `#17272D`。A-01/1280/100/day 的 (500,80) 实际 RGB(20,24,28)，设计(23,39,45)。R9d3 §1.1 保留未另改的 R3 颜色；S/src/formal/formal_main.gd:908–912、1129–1131 为根 ColorRect／透明 HBox，未提供该底色。 | 在工具栏消费者恢复设计底色，保持已成立的工具顺序、间距、布局和相机。不要改地貌补色。适用于工具栏实际露出的截图；1280@150 EXP 模态完全盖住工具栏的 6 张主图**不因这个隐藏组件判 FAIL**。 |
| **G5-GUIDE100 / P2** | 1280@100 教程按钮 y639/h28，R9d3 §2 为 y643/h28；标题实际 h20 对规定 h21，正文／说明也向上压。±1px 的明示位置容差不能覆盖 4px。A-05、pending、TERRAIN-F01 及 E8 100% 可复现。S/src/formal/formal_main.gd:835、849、853–857；N/extra/r3s1.json 的教程内部矩形可还原该位置。 | 保持整条116px、标题14px及已成立的 E8 净区，只修内部行框／间距，使按钮及正文落到规定坐标。不要回退高缩放两列布局。 |
| **G5-TOOLROW150 / P2** | 1280@150 单场地工具信息实际 `[76,58,626,47]`，首行27＋土地20；R9d4 §1.1 要求上下4、首行24＋次行20，即 y60/h44。实际土地 y85，规定 y84。不是截字，但首行／总框超出定值；六标签 E8 的紧凑分支另行满足24，不能代单场地通过。N/g4-measurements.json，S/src/formal/formal_main.gd:1817 仅设置最小高24。 | 让单场地标题及缩放文字在要求字级下落入24px行框，保持52px工具栏及共同相机基准。不要以缩字、裁字或增大工具栏消除差异。 |

上述差异已在工作中即时写入 findings／任务检查点并向本会话报告。本文不为执行者改源码／测试或自签复验。

## 逐页结果与 G4 复验

**完整逐图账本**：[review-192-results.csv](acceptance-final-evidence/a3a/r9g5d/review-192-results.csv) 与 [inventory.json](acceptance-final-evidence/a3a/r9g5d/inventory.json)。每条含固定产品 SHA、page/tag、真实路径、图 SHA、窗口/UI/主题、scene/fixture、world_t/save_seq、设计 variant/路径/SHA、布局／元素／样式／无裁切遮挡／文案／关键动作同屏六项、结论、差异及未验证。实际目视过程见 [visual-notes.json](acceptance-final-evidence/a3a/r9g5d/visual-notes.json)。

| 页／组 | 已看 | 结果 | 本轮实际核验与边界 |
|---|---:|---|---|
| A-01、A-INCOME-PENDING | 各12 | 各12 FAIL | 当前／近60秒累计、未结算与真实0分支，三卡与两动作完整；工具栏底色失败，150单场地行框失败；pending100教程也失败。 |
| A-02 | 12 | 12 FAIL | 三张核心卡、两行风险摘要与详情入口、建造栏说明／结束按钮、高缩放固定动作完整；G4 风险直接后果已补齐。底色／150行框失败。列表允许滚动，不声称22类全量已看。 |
| A-03 | 12 | 12 FAIL | 唯一底座框、其他设备淡化、移动／暂停／升级入口、寿命与路径完整；底色／150行框失败。1920高缩放 COVER 单列。 |
| A-05 | 12 | 12 FAIL | 高缩放教程按钮 y640/h36、两列文字和右栏动作成立；100%内部位置回归、地图工具栏底色未一致。 |
| A-11、STATE-BANKRUPT | 各12 | 各12 FAIL | 60px结束横条、次级深色按钮及右栏三卡／清除保留项成立；余额与救助已用／未用分别读真实夹具。底色／150行框失败；自然耗尽导致结束的完整运行链未由本会话实际运行。 |
| EXP-01/02/04 | 各12 | 各10 FAIL、2 PASS | 1280@150昼夜两张当前模态布局通过；其余露出的工具栏色差失败。真实生产预览比例、两行24/26/28 caption、4行报价、永久地形说明、研究入口与金额图标组／禁用状态均逐图看。单缺状态不能替代双缺，另审12专项。 |
| REG-LIST | 12 | 8 PASS、4 PARTIAL | 1920@100 行 y222/566、返回1280@100 y86、16/18/20金额图标、6场地文案成立。1280@125/150 下排卡未完全出现在当前滚动视口，保留4项PARTIAL。REG纯底按后续规范，不恢复被取代的旧渐变。 |
| LAY-01 | 12 | 12 PASS | 当前首屏三列、152/160/200核心卡、24/26/28行框、采购渐变、左下固定操作、88底栏及150保存／应用按钮完整。允许滚动的22建筑／全部图纸内容不计本首屏快照验证；未据此关闭交互矩阵。 |
| LAY-02 | 12 | 8 PASS、4 PARTIAL | 真实出售风扇5、992→997冻结报价与实时库存分开、阴影及固定返回／确认成立；1280高缩放的明细末行／风险在折叠视口下方，4项PARTIAL。 |
| TERRAIN-F01/F02 | 各12 | 各12 FAIL | 全六标签可见、当前完整名称／真实土地数、三卡和动作成立，已看图未见拼接缝；工具栏底色仍失败。F01@100教程位置失败，造型用户批准仍未决。 |
| TERRAIN-F03/F04 | 各2 | 各2 FAIL | 本主192只含1280@100昼夜；其他组合不能因这2张通过。当前空场、48格、缺少路径状态与地貌连续性已看，底色失败。 |
| TERRAIN-F05/F06 | 各4 | 各4 FAIL | 两窗口@100昼夜；窄屏真实适配百分比、80/100格、完整标签及右栏成立。工具栏色差失败；高缩放另有原A3b补看条目，未覆盖的组合仍开放。 |

G4 十项修正的**局部事实**可以成立，不能升级整页 PASS：工具左12／按钮距8，土地注记左14／底12，高缩放教程内部坐标，风险80框／两行24／详情行24，EXP caption与金额组，REG金额图标／1920行位置，LAY采购 `#1A2A32→#13222A`／边 `#344C56`／r9，LAY-02 原生阴影。已独立读取消费者和测试源，提取8个实际截图作业的原始 G4 断言（均0失败），见 [g4-raw-assertions.json](acceptance-final-evidence/a3a/r9g5d/g4-raw-assertions.json)。但原 G4 断言没有检查工具底色、100教程y643及单场地24px实际行框，不能用测试0失败覆盖本轮差异。

风险详情消费者：S/src/formal/ui/selection_panel.gd:524 保留全文并生成摘要；formal_main.gd:1647/1651/3247/3313 为只读详情、关闭和焦点返回，不发经济命令。S/tests/formal/ui_r3_s1_runner.gd:2271–2292 实际检查全文、100热量／10秒损耗／修后暂停、关闭/Esc、world不变及路径位置／焦点返回。该证据是合成信号／键盘调用，**本轮没有把它写成原生鼠标详情交互已通过**。

## E8、角度、B04 与 suite 数量

**E8 数值与消费链通过本轮独立读源／重算审查**，不代表整页视觉通过。8张 main/reset 实际目视；100%保持75%，共同平移(0,4)，四边约155/8.799995/155/8；150%保持75%，平移(0,0)，四边148/8.799995/148/16；地貌覆盖2px成立。见 [e8-independent-recompute.json](acceptance-final-evidence/a3a/r9g5d/e8-independent-recompute.json)。JSON拆开序列化 Rect2 的 position/size 后，用 Python float64 相加会出现7.999992的伪残差；已按引擎 Vector2 float32 的实际 end 运算重算为448，底边准确8，没有放宽阈值。保留该数值说明，未把真正旧7.799995缺陷混为同类。

S/src/formal/ui/field_view.gd:1020–1205 的 I∪全部G1上部U包络，`ceil(lo)/floor(hi)` 整数可行区间、共同 `basis.origin` 平移及平移后重新 encloses 已读；terrain_rect:255 和 sprite_rect:324 都消费该 basis，未单独移动风机。动态150→100→125→150→100共75条相关原始断言全部为真，包括六标签完整、52/116固定尺寸、真实8px与world不变，见 [e8-dynamic-assertions.json](acceptance-final-evidence/a3a/r9g5d/e8-dynamic-assertions.json)。没有声称本审查人重新原生运行该动态序列。

**r0 中文角度及冻结报价**：16张四角度专项逐看，0°／90°／180°／270°不再裸r枚举；保留／移动计划、售风扇5、992→997与固定动作正确。1280@150底部明细未全部看，8张仍PARTIAL；1920@150的8张当前快照PASS。S/src/formal/ui/layout_dialog.gd:1533 `_at` 为 rot×90；1546 深复制 `_shown`、1555保存文字；1472仅重建单独实时库存段，1571使用已展示 quote_key。静态角度文字不证明 G1 动画矩阵。

**B04 迁移审查成立**：独立读取旧214/3原始失败、新230/0原始结果及实际消费者，不以报告数字代审。三旧失败分别为画布相等、旧(2,3) hover、硬编码视野外徽章ID。现有 `_outline_rect` 保持v004旧画布／同锚点，v005只增18源像素下边；新测试实际检查draw rect及共用anchor，不仅换期望。G1当前1×1，(2,2)命中且旧延伸(2,3)为空有新增检查。`status_groups` 先按视口过滤；场地暂停不改设备gen_on／各自状态，新测试固定同视口比较组、逐设备包括离屏状态及可见覆盖。G1的程序底座框／rotorless独立路径保留。见 [b04-consumer-audit.json](acceptance-final-evidence/a3a/r9g5d/b04-consumer-audit.json)、[完整测试diff](acceptance-final-evidence/a3a/r9g5d/b04-test-diff.txt)。没有新增独立B04运行，也不关闭用户G1造型批准。

**67029→67004 差25已核**：正确旧源是 `suite-r3r9g5c2`。各作业原始result重新求和、哈希与suite摘要一致，唯一变化ft07ui 20027→20002；两边ft07测试 SHA均 `d926683e70e45554c4d5993ba55c63408b586634d1469a3ff986715e64d64bd3`。research150 Enter场景目标导航少5次Tab，每步5条保护断言，唯一规范化断言名称集合相同，目标到达／确认检查仍存在且通过。旧焦点路径经过none并绕页签，新路径通过FieldChoice到研究卡；无删除业务断言。原始事件和断言频次在 [suite-delta-audit.json](acceptance-final-evidence/a3a/r9g5d/suite-delta-audit.json)、[suite-raw-counts.json](acceptance-final-evidence/a3a/r9g5d/suite-raw-counts.json)。这里为独立读源和原始运行证据核验，不冒充本会话重跑67004项。

## 首击红绿负控与独立原生运行

已读两自然失败、强制红、replay绿、移除gate负控的实际argv/stdout/exit及探针源、trace、存档。原始入口与摘录见 [startup-raw-outcomes.json](acceptance-final-evidence/a3a/r9g5d/startup-raw-outcomes.json)，30冷启动逐项在 [startup-audit.json](acceptance-final-evidence/a3a/r9g5d/startup-audit.json)。

| 证据 | 独立核验 |
|---|---|
| first-07 自然失败 | menu选择BUILD时无焦点，后续取得焦点；首地图输入前已为IDLE，G1建造失败。此份没有完整session状态事件，不能单靠它证明全部因果。 |
| events-04 自然失败 | BUILD无焦点→focus→recovering/IDLE→ready/IDLE→首次地图输入，失败；具事件链，支持焦点恢复清掉建造意图的机制。 |
| forced-01 | 在选择后强制焦点恢复产生resume_hint，恢复后建造意图清除，首次地图输入确实失败。 |
| gate-mutant-01 | gate只返回true，8 checks/2失败：真实恢复先于菜单意图检查及G1首击均失败；不是永真门禁。 |
| replay-green-01 | 26/0；原23条全部保留，新增3条启动恢复检查。 |
| fixed-01…30 | 30个不同全新隔离目录，180/0，实际初始0设备→首次点击1台G1、2000→1640；非只读汇总状态。 |

这些诊断红绿／30次记录的包是 **8af91255edcef82969acde08a391890f90889cce**；绝不伪称它们是9d8新包。已核8af→9d8 `src/content/assets` 无差异；变化在探针/启动runner。最终9d8包另有1280/1920 probe 24/0与startup replay26/0证据，以及下述本人原生运行。旧报告§33首次无trace的失败仍无法精确追溯，不给它补造因果。

修正后的探针等待真实focus＋ready＋无resume_hint＋可编辑持续两帧，有10秒上限，未清空resume_hint或重试购买掩盖失败。该改动解决的是测试驱动在自然恢复前发意图的竞态；30次与重放只支持已测时序，不能证明所有可能交错均无问题。

**本人原生鼠标验证已执行**：Orca CLI符号链接失败如实保留，随后按用户指示改用 `mcp__cua_repl` 自身原生app API，没有换另一个Orca CLI。GUI独占开始19:20:13，实际固定包启动19:25:17，结束19:31:21（+08）。沙箱外启动批准后才运行，未把请求等待记为运行。

固定app、PID **17792**、窗口标题 Energy Factory Formal Test；1280×748外框，内容1280×720。CUA没有暴露数值window ID，身份以完整app路径、独立启动argv/PID、窗口状态、隔离存档写入相互佐证，限制明确保留。全新独立HOME及verification-dir位于本轮证据内，不使用demo存档或注入fixture。

原生鼠标(31,116)打开建造、(168,205)选G1，**第一次地图点击(442,229)** 建成D4（逻辑3,3、rot0），金币2000→1640；Esc结束预览，实际保存文件含一台G1且paid_C=360。关闭后原PID退出、writer.lock释放。见 [运行结果／动作和存档SHA](acceptance-final-evidence/a3a/r9g5d/native-run-01/result.json)、[实际截图](acceptance-final-evidence/a3a/r9g5d/native-run-01/first-build.png)。**只对此一次已初始化窗口的冷启动首击路径PASS**；不替代高缩放、快速抢焦点、全部交错或玩家首玩。

关闭后再作CUA观察出现新PID28856，虽同可执行文件却无隔离参数，窗口是旧档离线结果。未继续旧档游戏，记录身份变化后关闭；不猜重启原因，不计为第二次验证。独占已释放。执行者此前两次GUI门禁失败仍unverified；本会话新成功证据不改写其失败记录。

## A3b/A3c 和未覆盖项

三个集合严格分开：[追加36结果](acceptance-final-evidence/a3a/r9g5d/extra-36-results.json)是 E8 8张＋EXP双缺12张＋LAY角度16张；[原A3b36](acceptance-final-evidence/a3a/r9g5d/original-a3b36.json)是旧A2未验清单。本轮原清单33项可定位图均实际看过，12项与主192哈希重合，另21项补看。不能以“都36张”冒认闭合。

原清单3项 `ZH-G1BADGE-R1/R2/R3-1920x1080-100-night` 在本固定suite清单中仍无对应异常徽章截图，not-verified。虽本轮另看了1920夜间G1四朝向选中图，但没有所要求异常徽章，不能替代。T06长文主题未明确记录，仅按长文夹具查看，不能猜主题。OPS-DETAIL当前图已滚动，DEV-ALERT下部动作／寿命和LAY02部分末行未看，保留PARTIAL，不把没看当功能失败。

| 特殊矩阵 | 已实际核验 | 仍未覆盖 |
|---|---|---|
| G1四朝向／选框 | 1280@100/day单徽章4图；1920@100/night选中4图；每图低底座／唯一框／标签位置可见 | 非本轮所看组合、用户最终造型批准 |
| G1边缘／徽章 | R0夜间左／右／下边缘3图＋选中1图；热损坏+2、框与标签完整；另原ZH-AGG已看 | 顶边、所有角度×边缘×状态×窗口穷举、指定3张宽屏夜间异常徽章 |
| 动画 | B04实际消费者／rotorless及帧锚点检查已读，主图有静态帧 | 本人连续原生观察完整动画周期／暂停恢复／减弱动态矩阵未做，不以静态图充动画PASS |
| hover / pressed / focus | 1280@150昼夜hover图2张；模态返回焦点外观、原生菜单选中／首击 | 全部控件pressed瞬间、完整键盘焦点环及鼠标hover矩阵未覆盖 |
| 故障／重入 | 首击自然失败、强制红、负控、原23中保存关闭／重入的源和日志已核 | 本人原生磁盘写失败、锁争用、扩建失败／回滚／重入全矩阵未运行 |
| 极值／中文 | EXP双缺全部12图、T06长文当前视口、ZH聚合中文、DEV热损坏中文已看 | 全部中文状态／长名／金额极值／不同滚动位置未全验；English未覆盖 |

上述额外G1/hover采样共14张，精确图路径、哈希、场景和未看56张候选记录在 [special-images.json](acceptance-final-evidence/a3a/r9g5d/special-images.json)。当前没有图片容量或CUA不可用阻塞；未覆盖即未完成，不伪造“容量阻塞”理由，不将特殊矩阵关闭。

## COVER、字体与交接

`N/cover-comparison-24.json` 的六标签F01/F02初始／教程场景24条均无露边，其中F01/1920/UI100为真实79%适配，其他75%；`blocked-combinations.json`在这个集合为空。**普通A页另有灰边**：`N/gray-band-vte.json` 的 A-01、A-03 1920@125/150昼夜8条仍不可同时满足2px覆盖，实际图已看，125%例如T高度864不足V高度898。两份文件覆盖场景不同，不是空清单证明所有组合闭合。该8项逐图账本已记FAIL／needs-user；COVER只批准F01/1920@100，不擅自扩展到125/150。

E8的1280教程8px缺口可以据本轮源／实测关闭其技术疑问，但不得因此关闭别的场景或用户造型批准。600字重为合法Regular fallback，按用户决定记P2且不阻塞本轮布局评分；仍不能签“完全一致发布”，正式发布前更换字体并复验。Windows、英文、性能、真人首玩、公证、当前SHA用户批准，以及地貌/G1最终视觉批准均未由本轮关闭。

协作结果：接受时间／模型／未参与实现关系有证据；GUI窗口由本会话独占并记录释放；先前CLI失败未被误写为CUA不可用；诊断旧包、最终包、合成探针、本人原生运行分别记账。没有安排其他代理执行，没有自修后自审。

下一步由唯一统筹返原执行者三项确定修正，并安排缺失组合／未覆盖矩阵证据。返修保持当前契约、经济／存档／地貌／包边界，由执行者按授权处理；独立复验必须锁新SHA，不能沿用本报告直接签通过。统筹还需另作终验。`a3a-r9g5d.done` 仅表示这份第一道审查已交付，**不表示产品通过或任务关闭**。

本次为审查交付通知，无需回复；需用户决定的COVER扩展和最终造型仍交统筹按既有流程处理，本报告不代决定。
