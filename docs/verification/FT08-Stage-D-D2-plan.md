# FT-08 Stage D／D2（D-C02）只读准备

状态：**准备稿，未实施／未运行／未验收**。D1提交5d028f5f正在独立复核；本稿不宣称D1复核通过，也不启动D2。D1复核通过并由统筹确认后，才进入D2实施。Stage D／FT-08／M2均未通过，不导出M2包。

执行者：开发-Codex（Claude不可用期间临时接棒）；登记模型GPT-6.1-Sol xhigh，session term_0facade5-de10-4e10-928c-00c1d2e35a05（运行时档位无独立核实字段）。本次仅新增此文档，不改产品／测试／旧报告／旧证据，不跑游戏。无PR／推送／合并／任务关闭；文档归档提交以本文件git记录及交付回报为准。

## 1. 固定起点与判据

只读盘点基于产品HEAD **5d028f5fbbbced786bfcbde5f0026e20ebd4cc79**，开始时tracked clean；其固定运行源为924ea85920314869d66bf21f5026dc3254aee37f。本次只做源码阅读、原JSON计数及选定索引成员核对，**不是新增功能测试**。D2实际开工时若源已变化，须重新固定SHA及受影响差异，不能照搬本稿为运行事实。

权威范围：研究根[Stage C终验](../../../../decisions/2026-10-19-ft08-stage-c-acceptance.md)、[PM保留清单§5 D-C02](../../../../research/2026-10-19-FT08-stage-c-pm-acceptance.md:96)、[独立复核§2.3](../../../../research/2026-10-19-FT08-stage-c-codex-review.md:68)，以及[FT-08采用稿§4／§13](../../../../research/2026-10-19-FT08-structure-outline-v0.2.1.md:86)。采用稿80940B／SHA256 eea2199b8b96ada6496c3d7eb53e1934199ba7e88d791d686f11b5316fb88084；不另起qk／退款／队列规则。

D2补齐：零→正库存重确认、相关／不相关结构、目标等级／维修qk分支、S2及S3实际单售代表、真实多帧online作业后QUEUED成功成交、关闭查看及重放不重复退款。D-C03完整业务／故障／性能内存、D-C01整轮正文、原生／真人／Windows不在本批重跑范围。

## 2. 已有证据能承接什么

| 固定证据／实际结果 | 已有覆盖 | D2仍缺什么／使用边界 |
| --- | --- | --- |
| [Stage C补图run](evidence/ft08/run-20261019T095337Z-stage-c-screens/README.md)，source22b796da；sales-02 **319/0** | 实际S1正→另一正值，qk不变；正→零旧确认拒绝、旧I结束；单售退款／其他设备原列；L重放与32笔窗口、故障retry、共享形状守卫、金额边界 | cross_zero中的零库存分支是“零状态直接出售”，**没有零→正运行**。未测S2/S3与所列结构／升级维修的旧确认变化。旧sale-shared-queue确有成功与重复重放，但测试显式调用_begin_online及_online_done，不能冒充跨帧UI接受＋自然pump的完整成交链 |
| 同run details-01 **55/0**，details-render **61/0**／三张图 | 独立出售确认、冻结摘要／实时mE分栏、经营中更新、删除后清ID、逐座升级入口、保存失败retry | 升级发生在另一笔单售完成后，**不证出售确认期间等级变化的qk分支**。控件／_process调用属于原合成专项，不外推D2新变体或原生输入 |
| [B1报告](FT07-R03-stock-display.md)，产品100f2b8a、最终运行源4db39bd7；E3 stock-functional **101/0**、render49/0、8图；整批1104/0 | 布局出售中逐座mE、零→1／正→零及正→正；实际经营改变库存；冻结与实时分栏、执行时丢弃；最长数字 | B1入口为布局，且部分跨零边界是显式构造世界发布；**不能代替FT-08独立单售的自然零→正及S2/S3证据**。不重跑其整轮FT07回归，不将显示用INT64_MAX夹具当合法经营存档 |
| [QC r2](FT08-E02-C2b-qc.md)，测试87a7790b、证据574b51a3；qc-02 **389/0** | 原QC-Q0真实online probe、真实Enter接纳queue_id=1、关页0新UI根、8次自然pump；独立queue根关联accepted_root_id=3；默认Session一致。H0真实HALTED pending冻结 | Q0结果是 **NEEDS_RECONFIRM**，不是成交。保留该合法拒绝，不改变夹具／qk／判据来“修成成功”。成功链需另建case／新run；Q1/H1一根drop未证明可达，不伪造_sale凑分支 |
| [D1报告](FT08-Stage-D.md)，运行源924ea859，交付5d028f5f | G1及D-C01的固定源／保护／实际刷新等待／逐mount观察硬门取证经验 | 不以D1的373/0、28839/0或455图证明D2已做；D1评审中的待决结论保持待决 |

本轮已只读复算下列四份原results数组的检查数／失败数，并与各原SHA索引核对匹配；不相加成一个新游戏测试结果：

| 原文件（相对本目录evidence） | 字节／SHA256 |
| --- | --- |
| ft08/run-20261019T095337Z-stage-c-screens/sales-02/result.json | 41730／07b76f5c944e4797dd75d06f3837e3681def4217904d187dc2f1689a8ce00192 |
| 同run details-01/result.json | 7823／1f63a796b250f27f9653e68b1f4ba42763339ef0d35487ae01c11803b4403b68 |
| ft07/run-20261019T051330Z-r03-stock-r3/stock-functional/result.json | 83905／1498d3d2d3b91f7ea03a7e2009338ba7a0ebf0c47aa7a8a942b323abbc87cf52 |
| ft08/run-20261019T114313Z-e02-c2b-qc-r2/qc-02/result.json | 716038／fac05daba6ef108fcf972e8f9499e34fdaaf7b7125c410e910fe1126523d9d73 |

另亲读QC queue-attribution.json：origin=queue／queue_id=1／accepted_root_id=3，drain返回ok=false、NEEDS_RECONFIRM、receipt=null；其SHA256为090806db4a86f0d908c2de6396ccbfa5b132f7128218181ee4a5e8adb0c2ab7a。

源码承接已静态核对：22b796da→5d028f5f的layout.gd／single_sale.gd／Session／Observations／ft08_sale_runner／ft08_details_runner均无diff。UI的information_shell／information_text已有D1市场显示变化，不能笼统写整个UI与22b796da相同。QC基线87a7790b→当前的Session和RecordingSession相同，但ft07_e02_runner另加matrix/popup等内容，**不是整个runner字节不变**。

## 3. qk及单售语义：先固定预期，禁止按结果改规则

静态已核实，实际D2仍待运行：

- [layout.gd:353](../../src/formal/model/layout.gd:353)的layout-quote-2保留完整场地intent、每个matched ID的kind／level／condition／repair／位置、sold refund_basis、issues及risks；不含coins／实际life／heat／库存数量／seq／t／field_rev／funding。STOCK_LOSS仅含zero/nonzero；普通磨损、余额和非零库存量改变不是自动重确认理由。
- **“不相关结构”分两种**：同场远处别台虽无网络或冷却关系，仍在完整matched/intent中，移动／增删／等级等变化可能改变qk，不能强断言稳定。另一场的结构不进入本场key_doc和_risks；在本场状态／科技／库存分类均保持时，才计划作为qk稳定对照。[风险范围](../../src/formal/model/layout.gd:568)明确不读其他场。
- [single_sale.gd:11](../../src/formal/model/single_sale.gd:11)报价意图只删目标ID，其余位置／类型／旋转全keep；[候选后置](../../src/formal/model/single_sale.gd:34)再逐列守护。原确认I保存的是原意图，变更结构后**不能在执行时用当前世界重新生成意图来绕过重确认**。
- [Session.sell_apply:365](../../src/formal/session/session.gd:365)先查可信L，只读合法重放先于ready／目标存在；[共享layout_apply:522](../../src/formal/session/session.gd:522)及自然出队仍执行单售前／后置。NEEDS_RECONFIRM结束旧I；旧nonce不得偷偷重签。[layout.apply:415](../../src/formal/model/layout.gd:415)先比较qk，再走issues／funding／候选；拒绝不能退款或写收据。
- 结构变化时，冻结I的旧intent重新报价可能含move行；返回quote须原样留证，但**再次出售必须从独立单售入口重新生成“当前完整布局减目标”**，不把旧返回quote当任意布局自动提交。
- [独立确认:459](../../src/formal/ui/information_shell.gd:459)冻结target_summary；stock_current_mE和预计退款／余额另列。当前公开队列接纳键是整数queued，通知键是id；queue_id仅UI／测试关联别名，不输出第二套公共接口。
- [capture_layout:209](../../src/formal/session/observations.gd:209)单售记single_sale_refund（零退款也有一笔事件），不双记layout_refund；已成交重放不得再记一次。C/mE/UI精确显示及现金amount/uC保持原合同。

## 4. D2补证矩阵（全部是待执行计划）

下表分支各用独立合法存档；需要签确认后变更业务时，以真实Session命令或真实经营步产生，明确这是协议／API反例，不声称玩家能在同一模态中打开第二套操作。先观察qk文档差异与夹具条件，不满足就记夹具前置失败，不跳过判据。

| 编号／缺口 | 夹具与实际路径 | 固定期望及必留证据 |
| --- | --- | --- |
| D2-ZP 零→正 | 复用B1已知充电型合法布局思路：完整四网段、原G1再加3座G1，S1从0开始；预留初地合法位置，真实Commands.build后World.validate／存盘／boot。旧确认签发后真实经营一步，须记录b0>a、ch>0且目标stock>0；不能仅设置stock或猜“有发电就能充电” | old qk→new qk，STOCK_LOSS zero→nonzero；旧确认返回NEEDS_RECONFIRM，旧I结束，无sale receipt／退款事件／保存副作用。冻结快照仍0mE，实时为实际正值；再次显式确认新快照后只出售该ID，丢弃实际库存 |
| D2-SR 相关结构 | 出售一个与G邻接的C1，另有同场C1可通过真实move改变邻接集合；所有科技预先闭包，避免夹杂研究变化。分别保存当前独立单售预览和冻结intent在新世界上的quote／key_doc | qk变化／旧确认拒绝；COOLING_CHANGE的before/after及真实ID可解释。新确认必须全keep其余当前列，不能顺手把已移动别台移回旧坐标 |
| D2-SU 同场远处结构 | S1为目标，远处无冷却／网络关联的别台通过move或build改变同场完整布局；选择合法空地，逐项记录matched／intent变化 | **按完整qk保守重确认**，不是因为“看起来无关”就要求旧qk通过。旧确认不改任何设备；新确认成交时保留别台新位置／新增ID |
| D2-SX 异场结构对照 | F01目标及库存分类固定，在合法启用F02中执行move；本场所有qk输入保持，期间不推进经营。余额等已发生变化计入执行前基线 | 本场qk稳定、原nonce可按当前退款执行；F02变更在出售前后逐列保持。若实际qk变化，先输出key_doc差异定位，不把任何“异场操作”一概判为应稳定 |
| D2-L 目标等级 | 预先取得逐座L1/L2资格，目标S1或正常G1；签旧确认后真实submit upgrade，分别覆盖0→1、1→2。等级费已付，真实占地不变 | sold.level／UPGRADE_LOSS等身份变化→旧qk拒绝；新快照等级正确，退款不含已付升级费。details55的“完成其他出售后升级”不替代本例 |
| D2-R 目标维修 | G1合法normal_expired与heat_broken两个独立seed；签确认后真实repair，再各测cancel_repair；至少一个样本由真实经营步完成维修。状态／life／repair/end_t均须先符合World.validate | none↔normal／none↔thermal、完成后的condition变化按原key要求重确认。未修复／维修中坏G退款0，维修费用不退；完成后按执行时真实life退款。不得给非G储能伪造维修对象，也不强造normal直接转thermal |
| D2-ST S2、S3代表 | 当前JSON与sell入口均未把S2/S3排除于出售；**两类各至少1座**。S2取T3-00闭包，S3取T4-00闭包；用Commands.build合法落地，正库存不超过实际capacity，真实验证档载入。S2 square4与S3 v4实际cells逐格记录 | 独立单售冻结／实时mE、目标summary的真实kind/level/anchor/rot/cells、STOCK_LOSS；只卖此ID，其余原列不变。L0已付原价2400/3200C时基础退款应为240/320C；不补偿库存、不退升级费。旋转／更大容量不得靠修改JSON实现 |
| D2-QS 真QUEUED成功 | 采用下节“异场probe＋本场稳定零库存目标”候选，必须实际online多帧、UI显式确认、真实queued、自然pump、正常shared apply／save | 原fid/id/nonce/qk/intent_hash、唯一queued/id、接受根与独立drain根归属；最终ok=true、replayed=false、单笔receipt sold=[id]、moved/bought=[]、单笔single_sale_refund、layout_refund增量0；默认Session业务对照 |
| D2-QC 已排队关闭查看 | 复用QS的真实接纳，观察确认自动关闭／_sale清空后，实际Esc关闭信息页；另在成交后重开查看再关闭 | 关闭窗口不重发apply／不创建queue项，不中止原队列。保持可达的0新UI根，不恢复_sale凑drop。自然成交后同nonce合法重放只返回同receipt，无新增退款／出版／存盘；拒绝与成功分账 |
| D2-CTRL 防过度重确认 | 承接319和B1的正→正、普通磨损／余额变化；新批至少在QS或S2/S3案例中保留“qk排除项变化”的实际对照 | qk仍相同；按执行边界退款／库存结算，不能把任何经营更新都解释成NEEDS_RECONFIRM。确有condition／repair／zero分类变化则另案，不混作普通磨损 |

只读发现不是产品缺陷定级。以上预期由既有合同／key_doc推导；所有合法夹具可达性、实际返回／文案／几何仍待D2运行。不因本稿已写案例就登记测试通过。

## 5. 真多帧QUEUED成功的候选与风险

**候选方案，尚未构造／验证，不保证成交。** 原Q0出售的G1本身参与维修／救助评估，经营完成后状态／风险变动，因此拒绝是正确对照。D2另建QS，不改Q0。

1. F01放S1目标stock=0，并关闭本场发电；目标场不放正库存来源，确保该步不会充电或放电跨零。暂停发电不等于停止储能交付，须按实际stock／Flow结果确认，不能仅凭paused宣称静止。
2. F02合法启用、完整四网段／居民／一个gen_on的正常耗尽G1、自动维护关、无正库存／有效发电，余额在准备完成后构造成0。科技／资金／初地属于显式合法测试seed，不声称自然成长路线已完成。初地布局由既有建造接口检查，不直接写enabled或伪造队列。
3. 两场合并世界World.validate＋真实commit／正常boot；先在F01独立确认上固定原ID/nonce/qk，随后推进双钟1秒。沿Q0方法budget_us=0仅作为切片预算；**必须实证_job_kind=online及progress.phase为probe/forecast**，不能把预算值本身当跨帧证据。没有多帧即前置失败，不手写_job_kind／_queue／I补造结果。
4. F02经营可能救助并维修，变化发生在另一场；本场qk不包含异场设备或余额。预期F01零库存目标及其matched行／risk保持，从而原qk自然通过。必须记录执行边界的真实key_doc相等；若不相等／跨入halted或bankrupt，保留真实失败并查夹具，不能改qk或首笔Q0期望。
5. UI Enter实际接纳，关闭查看，继续自然帧pump；不暂停经营、不主动调用_online_done或_run_queued来制造成功。main是take_command_results唯一排空者，测试只读原trace／既有通知副本，不抢take结果。
6. 执行前世界必须取**作业完成后、原queue尚在时**的可信世界。Session._online在online_done后看到队列会返回（session.gd:889–891），下一帧才_run_queued；可用真实changed同步只读探针，在job空且原队列身份仍在时深拷贝world／qk／现金基线。探针不改时钟／预算／队列，不await、不执行命令。没捕获到该边界就记证据缺口，不能用接受前世界假充执行前世界。
7. 继续使用原RecordingSession及十方法透明转发／_run_queued原peek/一次super/origin=queue/accepted_root_id；不需要为此更改产品或换成不能被硬门识别的观察器孙类。默认Session独立目录以同seed/时钟/nonce/预算/实际业务序列对照，实际返回、receipt、world一致。随机epoch不要求逐字相等；实际现金按身份／分类／amount/unit对账。

主要风险：F02不能满足probe前置、真实step触发额外恢复／拒绝、F01设备condition或库存意外变化、在错误时点比较世界、UI通知被测试排空、观察器绑定丢失。均按前置／产品／测试端点分别定位；不降断言、不改合同来取得绿色结果。当前没有已验证的“不可实现”阻塞；可达性保持待验。

## 6. 每案证据与比较边界

每案至少保留四个时点：签发T0；变更／真实经营完成后的执行前T1；拒绝或保存成功后的T2；关闭／重放后的T3。qk不直接用field_rev替代，保存key_doc差异（现成私有模型格式，不新增公共DTO）。

固定记录：版本与内容SHA、合法seed及World.validate结果、真实保存／boot、fid/目标ID/kind/level/nonce/qk/intent_hash、冻结target_summary、实时stock_current_mE、quote.lines／risks／funding、I/queue/pending、真实receipt、公开返回、全部原设备列／六场设置／科技/RP/next_device_id／金币、经营T与发布高水位、实际现金事件、进程／argv／日志、UI实际text／geometry及所需截图。

- 拒绝：以T1为基线验证世界／L／现金分类／事件序号／实际保存代次无出售增量，旧I按NEEDS_RECONFIRM规则结束；先前升级／维修／经营造成的合法支出不当作出售退款。
- 成交：T2仅删除目标，目标场field_rev＋1、原格式receipt追加一次、金币仅增加执行时退款；其余设备每列及异场／科技/RP/next id不变。seq、checksum、wall锚等正常保存元数据按既有存储规则单列，不要求整个保存文件逐字等同内存候选。
- 库存：执行时丢弃的仅目标实际mE；若别台储能此前真实经营发生变化，比较T1→T2而非拿T0旧库存误判交易副作用。冻结摘要与实时栏不互写。
- 现金：按原nonce＋device_id＋kind=single_sale_refund、amount和unit=uC验证；与open_cash分类增量／金币变化／receipt的net_C一致，不双计layout_refund。零退款也有一笔真实单售事件，合法重放新增事件0。
- 队列：accepted_root_id关联原接受根，异步drain为独立root且origin=queue；queue_id／通知id／nonce/qk/目标对应。记录关闭前后trace范围、UI根与后台根，不以世界未变代替“没有请求”。
- UI：等待自然刷新与完整实际正文，再留冻结／实时／重确认拒绝／再次显式确认／queued与成交／关闭查看的代表图；精确mE不混E。D1正文矩阵沿固定影响映射承接，不重跑455图，也不以数据层PASS冒充全部新弹框几何已验。

## 7. 拟实施切分、产物与门禁

本节是后续执行建议，不是本次已做。预计产品零改动；测试拟新增D2专用runner及新run驱动，复用真实Session／原RecordingSession。旧ft08_sale_runner、QC-Q0/H0与旧证据原样保留。若发现必须改产品／测试合同，先携原失败和最小影响面交统筹，不在准备稿中预授权扩大。

1. D1复核通过／统筹确认 → 锁新SHA和原合同身份、旧索引基线；构造并提交D2测试源。先编译／静态自测；helper避开基类seed等名称，所有导航先绑定非空case/event，String金额／价格类型按实际DTO处理。
2. 先跑独立单售协议变体与S2/S3，再跑真实多帧QS/QC及所需UI代表；各stage前置非0就停止依赖步骤，原失败保留，修正源／测试另建run。不得借失败重新放宽Q0或旧回归。
3. 新run拟归docs/verification/evidence/ft08/<new-d2-run>/：自包含README、固定输入／源diff/hash、分案结果与上述四时点原始JSON、key_doc差异、request trace／全mount健康门、默认Session对照、截图／日志、SHA256SUMS及失败索引；摘要可派生，原件不重写。
4. 保护沿D1固定FT02 guard／真实App路径／验证目录及HOME读写边界／默认根元数据/canary；每次引擎前后查EF-P5-TEST/Godot/Energy，无用户试玩才启动，一引擎串行，异常停手。**本次准备没有启动引擎，不生成运行互斥PASS声明。**
5. 运行后按影响面决定是否有必要补跑现有sales/details子项；不默认重做FT07全轮、D-C01、D-C03或native。不把D2功能用时当D3性能预算结论。
6. 后续报告拟为FT08-Stage-D-D2.md，固定最终源、每案结果／失败／未验、model/session/commit/证据路径，交PM→独立复核→统筹；不自行关闭Stage D/FT-08/M2。

准备结果：既有事实与缺口已分账，可交统筹对照；没有新增范围／价格／schema／经营规则决策请求。当前等待D1复核结论与D2实施安排，本次为文档准备完成通知，无需用户回复。
