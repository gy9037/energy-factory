# FT-08 Stage D D1 定点独立复核

日期：2026-10-19。**结论：通过，限本固定源的 D-C03-G1 显示／边界及 D-C01 正文矩阵。新增必须返修项0。** D-C02、其余 D-C03、D4最终影响映射／整合回归未由本审验收；**Stage D、FT-08、M2仍未通过**，不自行关闭、合并、启动后续或出包。

本审未参与 D1 产品实现、测试制作或执行者自查；此前 G1 收窄判据已由本审定点评审，属于同一独立复核链，不冒充新第三方盲审。按 code-review 的 Standards／Spec 两轴分别复查，主审独立核原始数据、索引与图像。**本次未启动 Godot／游戏／parser／runner，未读用户／默认档内容**；Python用于归档复算、Swift ImageIO用于读取既有PNG，不是游戏复跑。只新增本报告及本审研究证据，无产品／测试／旧件改动，无commit／PR／关闭。精确后端模型／session无本轮可核字段，记未知。

## 1. 固定身份及方法

| 对象 | 本审核实结果 |
| --- | --- |
| 总交付 | **`5d028f5fbbbced786bfcbde5f0026e20ebd4cc79`**；开始、复算及收尾读取时HEAD一致、tracked clean；不声称既存未跟踪辅助文件不存在 |
| 报告 | `product/energy-factory-formal-f1/docs/verification/FT08-Stage-D.md`，**16,439B／SHA256 `5c0b72ac8ddb6de2f5db3d2e4105e21c81562b9b78e48b723d11d8760bfda30d`**，工作树字节等于固定Git blob |
| 最终运行源 | **`924ea85920314869d66bf21f5026dc3254aee37f`**；r6 `source`中的105个src/tests/content文件逐字节等于Git；无overlay；五条产品／测试源绑定SHA全部匹配 |
| 判据 | [G1收窄稿](2026-10-19-FT08-v08-05-scope-correction.md) `c9fc106e…139a`、[定点复核](2026-10-19-FT08-v08-05-correction-review.md) `caa70fc4…b4b9c`；合同v0.2.1 `eea2199b…8084`，§1.2／6.3／7.3／V08-05／13；[Stage C PM](2026-10-19-FT08-stage-c-pm-acceptance.md)的D-C01；原件身份均保持 |
| r6证据 | `docs/verification/evidence/ft08/run-20261019T142019Z-d1-r6/`；g1-01与content-01分账，分别原始结果373/0、28,839/0，不相加成一轮游戏检查数 |

**已验证**限只读源码、固定Git、原JSON／日志／argv、独立算术、哈希及指定图像；本审没有重新认证硬件、原生输入或历史执行进程。不同失败版本按原固定源阅读。

## Standards

**新增确定违规0，未发现需单列的代码气味。**

- `728c2556→924ea859`仅三产品文件，**+37/−4**：`econ.gd`在原编译phase保留JSON的sun_factor字符串；`information_text.gd`格式化市场快照并标历史；`information_shell.gd`增加FixedMarket Label，用同一次ObservationView刷新。公开Session／DTO无第二套键；价钱展示以整数mC转换为三位C/E，不走浮点报价或未来产出模拟。
- content／五JSON、assets、Session／Observations、World／Commands／Tick／OperatingStep／Layout、save、场景／启动及导出配置相对基点无差异。产品在`721de4d5`语法修正后至总交付未再改；后续四次提交只修D1测试。未发现经营、保存、schema或导出范围漂移。
- 长夹具是**载入前明确声明的显示夹具**：研究闭包、2^62金币／RP和暂停直接设入seed；启用、扩建、建造仍走Commands；`mount_world:57–66`先World.validate、真实commit再正常boot。没有冒称自然经营所得，也没有运行中直接修改发布world／UI文本来消错。
- `settle`等待自然刷新完成；测试未写控件text、手调_refresh／_process、直接设scroll或驱动grab_focus。实际键盘／滚轮走SubViewport输入；观察器最终必需挂载／health硬门保留。content_case末尾虽主要断言world不变，本审另直接核原trace为空，支持本批“无请求”而非仅凭余额／world不变推断。
- 前五轮原final仍false，脚本中止与工具自查中止均留存；没有改失败结果或用保护通过覆盖功能失败。既有阶段及权限边界继续有效。

## Spec

**新增确定契约缺陷0。G1与D-C01在本批固定范围通过。**

### 2.1 G1字段、时钟与发布

`information_text.gd:40–65`要求DTO的world_t为可信整数、current_config.world_t相同，按原econ.phase_index取同一已发布T的当前／下一phase、居民／商业／工业两组固定价、两日照系数及剩余经营秒。无可信时点显示不可用，不填伪零。市场块标已发布T／刷新前保留该时点／不含候选；旧步仍带区间、source、phase和“历史实绩／历史固定价”。`information_shell.gd:258`以同次读取替换整块，没有拼不同发布时点。

独立从固定JSON重算18个实际点的数值与实际market_text，不执行作者oracle或产品getter；全部对应。六组剩余秒分别为：

| B（世界T） | B进入新段 | B−1／B／B＋1剩余经营秒 |
| ---: | --- | --- |
| 180 | 上午 | 1／180／179 |
| 360 | 正午 | 1／180／179 |
| 540 | 下午 | 1／180／179 |
| 720 | 晚高峰 | 1／360／359 |
| 1080（午夜） | 夜间 | 1／360／359 |
| 1440（次日06:00） | 早高峰 | 1／180／179 |

`runner:134–153`每边界以B−2合法定位档commit／boot，实际三次_online_tick产生B−1/B/B＋1；原记录含步前世界、发布世界、DTO、text和截图，不是手写UI，也没有宣称从T=0挂机。18点均为步前T−1→发布T，历史样本[T−1,T)的phase及三类历史价等于原JSON；各客户实际交付×原价等于记录收入，未随新市场价回算。午夜T1080当前夜间价0.035／0.040／0.025，历史[1079,1080)仍晚高峰价，原图与记录一致。

发布守护原记录进一步成立：

- T179从day切night并真实等待**1.100627秒**，world、market_text、history_text不变，未按现实钟扣经营秒。
- G1寿命耗尽走既有保存路径，注入真实write故障，**HALTED发布T179、冻结候选T180**；当前市场仍早高峰、剩余1，不把候选当当前。未改SAVE_EVERY。
- 清故障后调用真实控制器retry，固定时钟推进既有恢复至T182，当前上午、剩余178；恢复汇总[180,182)、实际2秒、complete、committed_t=182。**在线n/global_n=0，最近样本source=recovery；下一真实在线步T183才n=1、source=online**，符合合同§6.3。
- 归档retry请求一对entry/exit，origin仍为setup，未伪称原生UI输入或E02十方法动态全覆盖；该短恢复也不关闭D-C03完整故障／跨批／生命周期矩阵。

### 2.2 D-C01正文、长夹具、滚动与动作

独立逐读**72案**，实际viewport／UI比例／theme／source_t与标签相符：1280×720、1920×1080 × UI100/125/150 × day/night，每档四页丰富正文＋区域／研究受限正文。全部top、滚动及动作后非空页面的source_t／发布T／DTO配置T均为180；不是仅看case名或非黑图。

- **实际正文**：四页读取真实控件text／geometry，运营priority／paused／auto_maint英文初始键已刷新；包含当前市场、历史价、维护后净现金及精确长金额`4611686018427.387904`。六区域卡与16研究节点逐案存在。丰富档66设备、64＋2分页，末页实际选#66；全科技／全场启用／全场暂停及最大金额在原世界中可核，不用非零经营收入压力来证明显示。
- **多原因**：受限区域同时缺科技和金币；研究同时显示缺T5-00及缺9000 RP。研究禁用按钮仍有可滚到的解释；区域真实Enter给出原因且不签确认。r5后修正为页内真实措辞，没有删除第二原因或降低期望。
- **几何与滚动**：全部实际控件横向边界均在viewport；每案截图分段滚动连续、相邻覆盖间距不超clip高度、末端到正文底。自然滚动的顶部／底部局部裁剪不等于横向溢出，长数值换行仍可读。六个G动作逐项在clip内记录，启用按钮实际Tab获得焦点，维修／取消维修按本夹具状态禁用；没有为可见性测试执行经营动作。
- **实际只读动作与焦点**：F06进入、最新明细、T5-02已研究查阅、设备下一页及#66选择有真实Tab/Enter记录；返回来源入口后连续Tab到地图。72案world_unchanged=true、trace_rows=0，原`content-01/request-trace.jsonl`确为空，返回均为map/field；不只是“没改变余额”。79个required mount（G1 7＋正文72）均绑定真实Session／观察器、health=true，原最终硬门通过。

D-C01原“稀疏正文／只有初始英文键”取证缺口，在本固定源与声明的长／受限夹具中已有实际刷新、正文、滚动及动作证据，可通过；不外推所有玩法状态、修改世界动作、原生输入或真人理解。

## 3. 哈希、计数与旧失败

本审[只读复算](FT08-stage-d-d1-independent-evidence-20261019/audit.py)全量核**本批6个run的1265项**及先前Stage C **12个run的1123项**，合计**2388项／18个run**，字节与SHA全部匹配；旧12份索引身份也与本审前轮封存表一致。r6五条源绑定与105份源快照到Git一致。归档源码／cache排除边界沿原索引，未把排除目录冒充归档payload。

| 原批次 | 本审直接核到的结果／状态 |
| --- | --- |
| r1／r2 | 原parse FAIL；分别seed签名冲突与历史标签多括号；未进入功能运行，final=false |
| r3 | parse通过，G1脚本中止，未形成完整result.json；按规范字符串修测试比较，不编造完整判据数，final=false |
| r4 | **364/1**，原online n=2期望错误；改n=0并增恢复区间／来源／下一在线n=1，符合合同而非消错降门，final=false |
| r5 | G1 **373/0**；正文 **28,839/389**，原case绑定／观察门及研究页原因措辞失败保留，final=false |
| r6 | G1 **373/0**、正文 **28,839/0**；逐results重数与wrapper一致，final=true；引擎内耗时7.079s／121.852s，外层11.471s／126.538s，分层不混用 |

原r3/r4/r5、首轮正文失败、旧Stage C FAIL均未改绿。r4→r5仅按合同修恢复期望并加强判据；r5→r6仅补nav_case及页别双原因，观察硬门仍在，产品不动。两次归档工具ABORT（Pillow缺失／ImageIO accessor被变量遮蔽）、旧脚本及失败JSON也保留，后续自检成功不是游戏重跑。报告对实际UTC／目录标签分开说明，未仅由run名判断运行顺序。

r6真实argv为sandbox-exec＋固定App、独立verification-dir／scratch／log-file；外层无watchdog／未预期stderr。六run的input、HOME canary、默认根及watched OS元数据保护为真，**不抵消前五轮final=false**。本审不读取默认档内容来重复证明保护。

## 4. 图片抽样及限制

**455张原PNG＝正文436＋G1 19**的引用集合与索引完全相同、无重名遗漏；全部独立核SHA、PNG CRC、完整解压、尺寸，并以ImageIO重建RGBA像素取样，**455/455非黑通过**。非黑不是正文证明；正文另以上述实际text／geometry及目视交叉核。

本次全尺寸目视**12张**，范围及原SHA见[抽样表](FT08-stage-d-d1-independent-evidence-20261019/visual-samples.json)：午夜前／后2张，1280/UI150夜间运营顶部／长金额／底部3张，设备#66动作页，受限研究及受限区域2张，区域底部，1920/UI150研究末节点，1920/UI100六卡全页，恢复T182市场页。样本中当前／历史分栏、长数值换行、多原因、末尾动作／焦点与JSON相符；未声称455张全部人工目视。SubViewport合成输入／实际渲染不等于原生、真人、Windows或OS失焦验证。

本审产物：[汇总](FT08-stage-d-d1-independent-evidence-20261019/summary.json)、[4020项静态／归档断言](FT08-stage-d-d1-independent-evidence-20261019/checks.json)（0失败，不是游戏新检查数）、[全部索引重算](FT08-stage-d-d1-independent-evidence-20261019/index-recalculation.json)、[原结果重数](FT08-stage-d-d1-independent-evidence-20261019/raw-result-recount.json)、[72案复查](FT08-stage-d-d1-independent-evidence-20261019/body-case-checks.json)、[PNG元数据](FT08-stage-d-d1-independent-evidence-20261019/png-metadata.json)、[独立像素解码](FT08-stage-d-d1-independent-evidence-20261019/png-pixels.json)、[运行封套复核](FT08-stage-d-d1-independent-evidence-20261019/runtime-envelope-check.json)、[源diff](FT08-stage-d-d1-independent-evidence-20261019/product-test.diff)。

**两轴计数：Standards新增发现0、无最高项；Spec新增确定缺陷0、无最高项。D1定点通过；其余D-C02／D-C03、最终整合回归及FT-06／FT-10／原生等原门禁继续待验。** 交统筹复核，本次为完成通知，无需回复。
