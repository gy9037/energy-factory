# FT-08 Stage C 提交整理（草稿；非验收）

状态：**草稿／提交索引，不是验收结论**。整理基线为 1b98a38ec54d1d01a30e9bf09cc0e598ab9cf04d（2026-10-19）；popup P2 按本次派工状态记为 **待 Codex 定点复核**，不预判回核结果。

整理者：开发-Codex（临时执行者）；登记模型 **GPT-6.1-Sol xhigh**，session **term_0facade5-de10-4e10-928c-00c1d2e35a05**（运行时档位无独立核实字段）。本稿仅汇总已有提交、报告及原结果，不新增运行、源码审查或验收；**不自我验收、不宣布 Stage C 通过、不启动 Stage D**。

原 [Stage C 保留报告](FT08-Stage-C.md)及全部旧证据保持原样；该报告中的历史停点按其固定版本阅读。本稿不回写其状态，不替换任何原 FAIL，无 M2 导出。

## 1. 分批提交与证据入口

下表“结果”是各批执行记录，**不是本稿对交付作出的验收**。不同批次固定源／测试版本不同，不相加成一个总检查数，不宣称当前 HEAD 上整轮已全部重跑。

| 批次 | 源／交付提交 | 固定执行对象 | 已有执行结果与边界 | 入口 |
| --- | --- | --- | --- | --- |
| C1 | 源 **a7845327**；报告／证据 **9ce854f9** | 最小 formal_main 接线、RecordingSession、UI runner；候选编译后映射到该提交 | 57项静态清单；最终主控／观察器／UI check-only 通过。首轮解析／final失败保留；C1本身不含功能运行 | [C1报告](FT08-E02-C1.md)；[首轮run](evidence/ft08/run-20261019T104500Z-e02-c1/README.md)；[r2 run](evidence/ft08/run-20261019T110135Z-e02-c1-r2/README.md) |
| C2a | 测试源 **f1b638c1**；报告／证据 **95589a3b** | 观察最终硬门与C2b夹具；候选编译后映射到f1b638c1 | 47项静态清单、3份解析通过；健康门PASS，overflow／missing-exit／unbound／factory-null四个原始负例均实际NOT PASS。final仅表示这些预定负例被检出及保护通过，不是C2b业务通过 | [C2a报告](FT08-E02-C2a.md)；[run](evidence/ft08/run-20261019T112336Z-e02-c2a/README.md) |
| QC r2 | 夹具修正 **87a7790b**；报告／证据 **574b51a3** | git archive 87a7790b，无overlay；只跑qc | **389／0、final PASS**；真实多帧probe／单售QUEUED／自然drain／默认Session对照、HALTED冻结。首轮364／1不改 | [QC报告](FT08-E02-C2b-qc.md)；[r2 run](evidence/ft08/run-20261019T114313Z-e02-c2b-qc-r2/README.md)；[原结果](evidence/ft08/run-20261019T114313Z-e02-c2b-qc-r2/qc-02/result.json) |
| matrix | 报告／证据 **0cf3dcb6** | git archive **574b51a3**（含87a7790b夹具），无overlay；只跑matrix | **12档核心分组4673／0＋120张图**；整轮 **5016／1 FAIL、final=false**，唯一失败popup关闭。不得简称“matrix PASS” | [matrix报告](FT08-E02-C2b-matrix.md)；[run](evidence/ft08/run-20261019T120525Z-e02-c2b-matrix/README.md)；[120图](evidence/ft08/run-20261019T120525Z-e02-c2b-matrix/matrix-01/screens/) |
| popup bounded | 测试源 **9738ab24**；报告／证据 **1b98a38e** | git archive 9738ab24，无overlay；仅修测试投递／观测，只跑popup | **170／0、final PASS**；实际/root Window embedder、5条window_input＋1条关闭后普通输入；Down 0→1、Up 1→0、Esc只关popup。**P2待Codex，不自行关闭** | [popup报告](FT08-E02-C2b-popup.md)；[run](evidence/ft08/run-20261019T123620Z-e02-c2b-popup/README.md)；[逐键原记录](evidence/ft08/run-20261019T123620Z-e02-c2b-popup/popup-01/popup-events.json)；[9图](evidence/ft08/run-20261019T123620Z-e02-c2b-popup/popup-01/screens/) |
| regression | 报告／证据 **71366bd4** | git archive **0cf3dcb6**（含87a7790b／f1b638c1测试），无overlay；只跑regression | **19383／0、final PASS**；原完整E01／E02、C1 K／NAV／GUARD、布局／确认／readonly导航。实际动态7／10方法，legacy retry／new_round／takeover未调用 | [regression报告](FT08-E02-C2b-regression.md)；[run](evidence/ft08/run-20261019T121926Z-e02-c2b-regression/README.md)；[方法覆盖](evidence/ft08/run-20261019T121926Z-e02-c2b-regression/method-coverage.json) |

各原 run 的 README、source-binding／fixed-input、实际argv、原日志、result／final、SHA256SUMS为复核入口；本稿不创建第二套原始证据。C1／C2a候选overlay按各自原记录解释，不能被后续C2b“零overlay”概括覆盖。

## 2. 分批覆盖的限制

- **QC r2**：原单售接受queue_id=1，异步独立根关联accepted_root_id，8次自然pump后返回NEEDS_RECONFIRM并与默认Session一致；证明真实接纳／排队／重校验路径，不能外推为延后出售成交分支。关闭0根按实际可达路径取证，1根关闭路径未证可达。HALTED用真实写失败形成pending，关闭不改候选。
- **matrix核心**：1280×720／1920×1080 × UI100／125／150 × day／night，地图缩放另记100%。120图对应四入口、四页、研究／单售确认；焦点bounds／非黑／hash已有证据，不能代替所有内容和所有控件的完整视觉验收。隐藏／释放来源和禁用环节点变体有原运行记录。
- **popup补证**：新测试hash与旧matrix不同。PopupMenu实际嵌入/root Window，场景SubViewport未启用嵌入；投递经真实登记embedder进入引擎窗口入口，地图／完整业务不变、trace0→0。只在1280×720／UI150的该有界路径运行；不等于新hash上重新跑完12档、三种失效节点或regression。三种守护源码保留，未扩跑。
- **regression**：3284个常规导航事件，176个required mount健康；53 entry／53 exit配对。原E01/E02的3次move沿用setup来源标签，不能伪称全部具备新NAV的ui归属。GUARD-02仅Control focus-exit，不能替代OS窗口失焦。
- **十方法**：固定观察器十包装静态透明；QC r2与regression分别实际调用7种，matrix4种，popup0种。不叠加成十方法全动态覆盖。retry／new_round／takeover在本轮E02/C2b观察链未动态执行；历史其它专项记录不自动等同于这三种新观察路径的覆盖。

## 3. 原失败与负例保留

| 固定原记录 | 保留事实 | 本稿处理 |
| --- | --- | --- |
| [首轮QC qc-01](evidence/ft08/run-20261019T113322Z-e02-c2b-qc/qc-01/result.json)／[final](evidence/ft08/run-20261019T113322Z-e02-c2b-qc/final-integrity.json) | **364／1 FAIL、final=false**；“real multi-frame online job still active”前置失败 | 原记录不变；后续合法夹具r2另列，不回写成364／0 |
| [matrix-01](evidence/ft08/run-20261019T120525Z-e02-c2b-matrix/matrix-01/result.json)／[final](evidence/ft08/run-20261019T120525Z-e02-c2b-matrix/final-integrity.json) | **5016／1 FAIL、final=false**；popup直注端点不等价 | 原记录不变；170／0是新源／新run的定点补证，不覆盖整轮失败 |
| [旧input-c3](evidence/ft08/run-20261019T095000Z-input-c3/reg-original-ft07ui/result.json)／[final](evidence/ft08/run-20261019T095000Z-input-c3/final-integrity.json) | **469／1 FAIL、final=false**，固定22b796da／旧主场景stay断言 | 保留；后续已采用五节点环与新regression分列。19383／0不等于原legacy469整轮被重跑为零失败 |
| [旧details-c2回归](evidence/ft08/run-20261019T094500Z-details-c2/reg-ft07ui/result.json) | **469／10 FAIL**；对应run final=false | 保留；9项后续修正及原剩余1项的历史停点仍读原报告 |
| [C1首轮](evidence/ft08/run-20261019T104500Z-e02-c1/README.md) | parse-ui-01错误、final KeyError／FAIL及失败候选 | 原样保留，与r2编译PASS区分 |
| [C2a故障门](evidence/ft08/run-20261019T112336Z-e02-c2a/README.md) | 四个有意注入故障的原runner结果各NOT PASS | 预期故障被门检出，不把原负例结果改写为PASS |

更多早期sales／details／透底原图失败及后续22b796da补图，仍以 [Stage C保留报告](FT08-Stage-C.md)及 [独立补图run](evidence/ft08/run-20261019T095337Z-stage-c-screens/REPORT.md)为准。本稿不重写任何历史描述。

## 4. 待审与未验

1. **popup P2／F07MAT-01待Codex定点复核**。170／0仅是执行者实绩；未取得回核结论前不自行关闭。popup报告§5登记的引用稿指纹差异与执行编排遗漏也保留，不自动采用变更后的稿件。
2. **native／真人鼠键／Windows未验**，范围指本次E02/C2b交付；Control失焦／合成按键／实际渲染均不能代替。OS窗口／应用失焦及不可达／原生popup fallback分支未验。
3. **retry／new_round／takeover动态未验**，范围指本轮十方法观察链；新轮确认只打开／导航／取消，没有实际new_round提交。readonly导航通过不等于takeover通过。固定regression不调用legacy D01–D04／完整fit／S8。
4. **旧469／1等原FAIL继续保留**；其历史含义、采用后的预期变化与新分组结果需按各自固定版本审阅，不由本草稿宣布旧整轮收口。
5. Stage D的故障／性能／内存／完整业务与视觉整合等范围仍按原任务承接，本稿未执行、未评判这些项。各有限PASS不代表Stage C全部条件满足。

## 5. 提交位置与职责

本次仅新增本文件；未改产品、测试、现有Stage C保留报告或任何旧证据，未运行游戏。以上是资料整理与结果索引，**不是新的验收、审查或关闭记录**。

后续由统筹接收Codex的popup回核并安排正式审查／验收；本稿不代替其结论，不改变任务状态，**不宣布Stage C通过、不启动Stage D、不出M2包**。本次为文档草稿交付通知。
