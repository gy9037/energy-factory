# FT-08 D3a2-1a PUB 定点独立复核

任务归档日2026-10-19；复核完成2026-10-20（北京时间）。

**结论：保留。PUB-N／G／S与readers在本批明示范围内限定通过；PUB-D保留NOT RUN／待验，不能关闭R02-PUB全部故障条款。** 未发现已测路径必须返修产品的新确定缺陷；一项P2合同补证残留及一项非阻塞P3探针注记分别见Spec／Standards。无需因PUB-D未验否定已核正常链或重跑全部四组；它也不因已披露而免测。

本审未参与制作或自查，沿code-review技能按两轴核对。**未启动游戏、引擎、parser或runner，未读取用户／默认档内容**；Python仅重算固定Git／归档，Swift ImageIO仅解码原PNG。只新增本报告和自有研究证据，未改产品、测试、旧报告或被验证据，无commit／PR。精确后端模型／session本轮无可核字段，记未知。

## 1. 固定对象与证据身份

| 对象 | 本审核实 |
| --- | --- |
| 交付 | `0a2a6b572ffce7a4ac767a72c4a77517c28ec64b`；初读HEAD一致、tracked clean |
| 报告 | `product/energy-factory-formal-f1/docs/verification/FT08-Stage-D-D3a2-1a.md`，**15,329B／SHA256 `4787b5e68520c1ec7b8b49299c18fc6e0185d42ef966144df5b1e785de341768`**；字节等于固定Git blob |
| N/G/S有效运行源 | `64bcbe80bc6cecad1fa9deacc306c3a2731dba1c`；runner16,846B／`bbfad29c81b66ee82c3ff188313c92656d0e501daf5c155afa04dae709c02648` |
| readers有效运行源 | `517988e3ed8a517d1127146a136c1eb43024f437`；runner17,904B／`89cd73b37e5dae79512f71847a33c820bd54e6b7322ec98e96b22e1472511c5b` |
| 两透明探针 | Observations probe2,233B／`e357cbdf1d5d3137f06d220a4453bd95e8c194bbbd21bf387a73b54fde9aca01`；Main probe1,445B／`4fbf2d32be11cf78b7092b1e125b596e537ecc06d9c65c96fd39b686b59ac335`；两有效源一致 |
| 产品基线／本轮起点 | 产品`5d028f5fbbbced786bfcbde5f0026e20ebd4cc79`；起点`8d6150aa9d05f2c97334fc305c38f24922a217e4` |
| 判据 | [采用稿v0.2.1](2026-10-19-FT08-structure-outline-v0.2.1.md) §5.2 R02-PUB、§14.1、V08-12／14；产品`FT08-Stage-D-D3a2-plan.md` §4。仅本PUB子批，不扩为CASH／长REC／LIFE／READ／V021或预算验收 |

证据根为产品`docs/verification/evidence/ft08/`。本审完整阅读三份新测试文件、各次修正差异、有效cases／原step／capture_accept_log／changed边界／trace／通知／保护记录，回查原Session／Observations／Projection／Main消费者；未执行作者驱动或audit脚本。

| run后缀（完整名称见自有索引） | 固定源 | 原始实绩及状态 |
| --- | --- | --- |
| 162954Z-d3a2-pub | `54170fd5` | N79/0、G54/0、S99/3；readers未跑；final=false |
| 163327Z-d3a2-pub-r2 | `3c02dadf` | N79/0、G54/0、S99/0、readers37/2；final=false |
| 163807Z-pub-readers-diag | `8e055260` | readers39/2；final=false |
| 164020Z-d3a2-pub-r3 | `64bcbe80` | **N80/0、G51/0、S96/0**；readers65/4；final=false |
| 164436Z-pub-readers-r4 | `517988e3` | **readers94/0**；final=true，仅该配置 |

不将r3三组和r4读者拼成“同一源／同一run整轮PASS”。64bc→517测试差异仅readers启动前置、失败入证等；N/G/S以r3固定源为身份。

收尾HEAD前移至`ef5cdfb72eedda9ce23f25e5917489c9d2f359f1`，只新增CASH子批报告和两个测试文件；本批产品、PUB测试、报告及证据未变，tracked clean。本审仍固定0a交付，不审查或执行该后续CASH提交。

## Standards

**硬规范违规0，Fowler启发式气味0；验证工具注记1项，P3非阻塞。**

- 相对5d产品源码／内容／资源／包及项目、导出配置零diff；从8d至交付仅新增三个测试和报告／证据。旧runner、RecordingSession及旧证据无改写。五源各111份src/tests/content快照逐文件对Git，**555份一致、无overlay**。
- 合法seed经Commands建造、World.validate、真实WorldStore.commit及释放writer后正常boot；2000C/RP0或晚期科技／零币／破机是明确测试前置，不称自然成长。readers以budget=0让原S1作业跨帧，不写job／queue／hint，不暂停或改写自然出队；之后恢复8000µs。这是功能取证，不能作为预算合格证据。
- Observations probe `:9–19`在T0复制全部27个原脚本状态属性、逐项恒等，保留原epoch和同一projection对象；类别标题过滤不删除实际状态。`:36–53`的capture_step、capture_command、accept各一次原参super，日志仅读副本，捕获packet原样返回。Main probe `:9–29`的两覆盖各一次super；探针和双读者均未调用take、清通知或将已消费副本塞回。
- 当前实际日志远未到限：N/G/S/readers capture分别12／8／20／24条，readers delivery6条；无观察器溢出、缺exit或未绑定。产品内存预算不包括这些测试侧历史副本，反之也不能以测试日志状态字段数量证明产品512KiB／16MiB／64MiB达标。

### IR-PUB-02／P3：Main探针满额时部分阶段静默省略

`tests/formal/ft08_pub_main_probe.gd:18,25`以`pub_delivery.size()<32`决定是否追加after_command_take／after_main_process，跳过时不置overflow；只有`:12`的before路径在已满时置位。

**静态反例，未运行变异／压力测试：** 原size=30时，before追加至31、after_command追加至32，after_main_process不记录而overflow仍false。故“任意丢记录都会硬失败”不能由该实现保证。本次仅6条，两次完整三阶段序列都在原件中，**未触发该边界，不影响本批接受，不要求因此重跑**。后续扩大该探针负载前，应使所有丢阶段分支明确失败，或另核每个interesting批次的三阶段完整性；本次不改测试。

## Spec

**限定已测项满足；保留1项P2（已披露PUB-D），最高严重度P2。**

### PUB-N：核心事实在下一业务前完整捕获／接纳

- T0等待；真实frame首步到T1时，n1／pub1／sale900000µC／RP600000µRP／币2000900000µC。hold自首步前开启，selected=null而派生stale，不造旧DTO。跨两个实际引擎帧（frame3→5）后，两读视图和完整核心不变。
- T1真实建C1(9,9)后仍n1，pub2／ckpt1，open build=-50000000µC，币1950900000µC；内部last_step已清空。真实同值priority=research被PRIORITY_SAME拒绝，不增加接受日志／publication／账目。
- 第二真实步T2为n2／pub3：sale1800000、build仅-50000000且已闭桶、open build=0，币1951800000µC、RP1200000µRP。释放hold后只取sample_t1的valid实绩。
- 原capture_accept_log恰12项、三组capture enter/exit→accept enter/exit。首步capture_exit时world仍T0，packet已带[0,1)和900000售电；accept后n1及首步账已完整，才开始build capture。capture_exit与accept_enter packet逐份相等。changed边界含同pub重复通知，账不因此重记；不等后续raw报告存活再补事实。

### PUB-G：业务继续，断档显式而不猜账

只注入原fail_core_for_test，真实业务仍到T1、2000.90C／0.60RP；成功发布后segment1→2，OBS_GAP精确缺[0,1)，n0／latest=null／事件空。新opening取可信2000900000µC／600000µRP，未补造首步收入条目。清故障后真实T2仅接纳[1,2)的一秒、sale900000µC，world余额2001.80C／RP1.20；gap仍披露，最新逐座t1样本valid。此项通过指故障分层行为成立，**不指缺口被修复或统计全段完整**；保存失败／retry仍不在本分支通过范围。

### PUB-S：单最新封存源与一份旧完成DTO

真实预热T1取得sample0／pub1／life599000，然后hold并连续真实发布T2/T3/T4，中间T2真实建C1。原sealed source.t依次1/2/3替换；旧selected_cache始终sample0，旧来源版本及整个values保留、状态stale，每次至少跨两个实际帧。新ID／跨场不挪用旧缓存的断言成立。

释放后只取最新封存t3／config2／valid，life=600000−4×1000=596000，未用旧ID配当前world值。四个核心桶、sale3600000µC、build一次-50000000均在。源码状态为source／selected_cache／hold_for_test，支持本次单源对象边界；**不据此证明真实CPU切片、有界字节峰值或预算通过**。

### readers：真实队列、双读取与主控唯一take

冻结双钟先经12个真实帧和零时间frame，T0／ready／无hint／job／queue／sample，实际Session双钟与注入值相等。推进1秒后原S1 online/probe仍在T0；主场景`_on_priority`提交research→sale，真实QUEUED1、接受root1。自然14个后续帧完成原作业并出队，T1／priority=sale、队列空；真实执行root2、origin=queue、queue_id1、accepted_root_id1，结果ok。无伪job／queue或重排。

Main取前两读者看同一完整DTO与pending成功结果；随后原Main消费一次，通知带“排队第1号／已改为售电优先”。再推进真实6秒长帧，原恢复episode从T1→T7：六个真实capture区间[1,2)…[6,7)连续，实际现金合1320000µC，RP不变；主控收到1条完整6秒聚合／维修1次。两读者在Main取前可见同一episode，取后通知空、可查询账仍在；online n0，无假尾60。

delivery原件恰两次三阶段：before_main_take→after_command_take→after_main_process。第二次在after_command_take时恢复结果仍未消费，after_main_process才由原Main.take_recoveries排空，recovery_records与真实结果卡一致。结果卡“6秒／+1.32C／维修1次”可核；关卡只改呈现的原断言通过。本批双读是同Session两份只读视图，不是双窗口／真人操作，也不替代READ全组、长REC或十方法全动态覆盖。

### IR-PUB-01／P2：PUB-D待验，可保留但不能豁免

报告把PUB-D明确列NOT RUN，**该交付状态可接受，PUB整体仍须保留**。hold只造成滞后，不证明“仅派生封存／查询失败，核心账不清、不重记”的§5.2(4)／§14.1(c)。N／G／S及readers不能替代此条。

静态边界：`observations.gd:182,317,349`分别直接调用freeze／publish／selected；当前未见独立派生失败结果向分项状态传播的明确分支。**这既不足以认定真实可达崩溃，也不能保证只补一个测试hook就能闭合**。不得在测试替身直接提供预期stale／unavailable DTO来冒充原产品错误处理。

最小后续处置：先固定受控失败模型与端点，证明替身只制造封存输入不可用／投影失败返回，由原产品处理。若无法进入既有非致命屏障，则需另交最小内部seal／project可失败返回seam及分层处理方案，获统筹安排后实施；不改经营、保存、公共DTO键或五JSON。若封存与查询走不同错误分支，应分别补证或说明共享路径及仍未覆盖项。

闭合证据至少应有：真实业务正常推进且core n／cash／publication完整、不清窗、不重记；派生栏明确stale／unavailable及可信来源；清故障后只用最新封存版本恢复；真实命令／发布／双读／Main结果通知不被故障阻断。不得以脚本崩溃、清source、关观测、hold改名代验；保存故障候选侧车及性能仍按V021／D3b另案，不由本补例抵账。本审不自行修改或授权产品seam。

## 2. 原失败、完整性与图像

- 五轮新索引**97＋117＋57＋117＋60＝448项全量重算通过**；此前32run的3186成员及索引身份与本审上轮保留值完全一致。合计**37run／3634成员**大小、SHA256、路径唯一及越界检查全过。旧D3a1／IR01与其他报告／测试未改。
- 首轮S99/3来自编辑器类别标题误入状态枚举，修正只过滤PROPERTY_USAGE_CATEGORY。早期时钟漏绑定有真实诊断：测试mono0→1000000，实际Session mono约4245800→4247880，未获得1秒信用；这些旧PASS仅保留其原状态，未当最终受控证明。r3增加boot双钟精确相等硬门后N/G/S有效通过。
- readers37/2、诊断39/2、r3的65/4及各final=false原件未覆盖。r3的RECOVERING拒绝原payload在`readers-01/result.json`已通过断言“two readers saw pending real result before main take”的detail内（不是该轮cases.json）；可见真实ok=false／RECOVERING及无queue执行root。启动focus/resume的完整事件因果链未复现，报告已按推断保留；r4只改启动取证时序，不把拒绝改成成功期望。
- 有效四job逐断言重数**80/0、51/0、96/0、94/0**与stdout／封套一致；compile-only不混业务计数。4个required mounts健康，JSONL与observer原数组一致，**12行＝N4/G0/S2/readers6**；其中readers含drain_peek／return，不误说12行全是entry/exit。
- 唯一原PNG重算签名／全部chunk CRC／1280×720／SHA `c8a5c03301ce19d5c66568aaa1737f5920bac23e795d52c4586d62897effbd89`；ImageIO解码与非黑通过，已目视原图，结果卡及下方通知与原聚合一致。无原生输入或新UI矩阵主张。
- 本审归档／整数／DTO复算共**4448项、0失败**；这不抵消PUB-D待验及探针P3，也不冒称引擎复跑。选定四job的默认元数据原件逐对一致、contents_read=false；其余轮按归档final保护记录核实，未扩大成独立系统调用审计。

自有证据：[说明](FT08-stage-d-d3a2-1a-pub-independent-evidence-20261019/README.md)、[复算脚本](FT08-stage-d-d3a2-1a-pub-independent-evidence-20261019/audit.py)、[检查结果](FT08-stage-d-d3a2-1a-pub-independent-evidence-20261019/audit-results.json)、[索引重算](FT08-stage-d-d3a2-1a-pub-independent-evidence-20261019/index-recalculation.json)、[原数据复算](FT08-stage-d-d3a2-1a-pub-independent-evidence-20261019/raw-recalculation.json)、[两项记录](FT08-stage-d-d3a2-1a-pub-independent-evidence-20261019/review-findings.json)、[图像解码](FT08-stage-d-d3a2-1a-pub-independent-evidence-20261019/png-pixels.json)、[目视记录](FT08-stage-d-d3a2-1a-pub-independent-evidence-20261019/visual-review.json)。

交接：N/G/S＋readers限定通过，PUB整体保留PUB-D待验；P3不阻塞这四项。本审不关闭任务、不启动后续运行、不合并或放行M2。Standards工具注记1项／最严重P3（硬违规0）；Spec残留1项／最严重P2。CASH／长REC／LIFE／READ全组／V021／D3b／D4及Stage D／FT-08全量／M2均未因本报告通过。
