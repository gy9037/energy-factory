# FT-08 REC IR-REC-01 定点独立回核

2026-10-20（北京时间）。

**结论：保留，需返修1项P2（IR-REC-01-R1）。** 原“纯零credit清空完整摘要”反例已修复，旧来源／分类／账户保留、下一真实恢复替换及正常／tail回归证据成立。但新增回退只检查`simulated_ticks==0`，也会把**真实批已提交、核心观测失败而`complete=false`的当前恢复**替换成旧的完整摘要，遮蔽合同要求的本episode不完整状态。该残留为**静态发现、未启动引擎复现**；不指控金额或保存错误。整体定点暂不通过，REC待本项闭合后交统筹终核。

本审为原问题提出者，未参与修复、测试或作者自查，沿code-review技能按Standards／Spec两轴独立核对。**只读，未运行游戏、引擎、parser、runner或作者oracle／audit，未读用户／默认档内容。** 自有Python只核固定Git、归档、整数与隔离合成保存副本，ImageIO只解码已有图。只新增本报告及自有研究证据，未改产品、测试、旧报告或旧证据，无commit／PR。精确后端模型／session无独立可核字段，记未知。

## 1. 固定对象和结果

| 对象 | 本审核实身份 |
| --- | --- |
| 交付／检查时HEAD | `0436f1a2279333e69df36b398c12e3f1b038f260`，tracked clean |
| 补交报告 | `product/energy-factory-formal-f1/docs/verification/FT08-Stage-D-D3a2-1c-IR01.md`，**9,783B／SHA256 `4e653b8e2f36497138eaac2457caa37b88ef5eccc47083aa9102ded2547f3c7a`**；磁盘等于固定Git blob |
| 修复／最终运行源 | `efc289de5af9404de246831be949edcdefc9b5ab` |
| 首红／目标红源 | `256731ffdeb59186ab5452ead979227420967a26`／`099883ac7f04986c558d6613eaf2022b0dcf6761`；产品均保持起点`9e6693e9`字节 |
| 判据 | [原独立复核IR-REC-01](2026-10-20-FT08-stage-d-d3a2-1c-rec-review.md)及其最小闭合标准；[修复批准](../decisions/2026-10-20-ft08-rec-ir01-fix-approval.md)；[采用稿v0.2.1](2026-10-19-FT08-structure-outline-v0.2.1.md) §6.3与§5.2 R02-PUB(3)故障优先级 |

三个run在产品`docs/verification/evidence/ft08/`：`run-20261019T185512Z-rec-ir01-red`、`run-20261019T185822Z-rec-ir01-red-r2`、`run-20261019T190033Z-rec-ir01`。本审完整读取单文件产品diff、159行新runner、红测取点修正及三run原件；没有以作者9186/0替代独立核对。

| job／run | 独立重数检查／失败 | 判定范围 |
| --- | --- | --- |
| 首红ir01 | **26/2，final=false** | 真实恢复已到T3600，但无hint守卫先失败；尚未命中目标摘要断言，不计目标复现 |
| 目标红r2 ir01 | **34/2，final=false** | 原入口零credit后旧完整摘要变null，真实world不变；目标反例成立 |
| 绿ir01 | **92/0** | 3600非零完整摘要→三次显式零credit保留→下一7201三批替换→真实online与两卡关闭 |
| 绿zero7201／cash7201 | **158/0、166/0** | 原normal回归，真实三批、精确现金与在线边界 |
| 绿tailw／tailr／tailn | **各248/0** | 三独立fresh原fault，末批各11失败提交＋1成功 |
| 绿合计 | **1160/0，final=true** | 同一固定源、六job；compile-only不计业务检查，不包含新静态残留反例 |

## Standards

**硬规范违规0，Fowler启发式列项0；本轴新增实质验证缺口0，最高严重度无。** 功能边界问题单列Spec，不混入本轴。

- 产品相对`9e6693e9`仅`src/formal/session/observations.gd` **+12/−3**。新增一个内存历史槽；未改Session、Commands、模型、经营、保存、Codec、WorldStore、五JSON、公共DTO键／类型／参数／values／状态枚举或P3，资源／包及项目／导出配置也未改。原normal五份runner／oracle／探针逐字未变；目标红r2与绿测试字节相同。
- 099取点修正合法：先保留实际恢复终点，只在原hint仍待处理时调用原frame，并新增“pending原resume保留摘要”断言；原ready／T／无hint守卫未删。显式zero测试走`Node.notification(APPLICATION_FOCUS_IN)→原Main._notification→原Session.frame`，不直接设／清hint、不伪造状态、job、queue、时间锚或summary。这里是合成应用通知，非真实OS焦点、native HID或真人输入。
- 新槽`:30`固定至多一份已完成摘要；`:97`深复制完整分类／六场计数／账户／有限元数据，保留原当前episode，不建历史数组、逐tick表、world或投影引用。`:72` reset清槽由源码确认，本轮未动态验new_round／takeover。六份隔离合成最新generation的payload SHA有效、键集不变且没有该私有槽；不因此声称D3b实际堆／时间预算通过。
- 两红原件与final=false均保留，首红没有冒称命中P2；旧151/2、r2 153/0、五job1068/0及audit失败未覆盖。三个run各122份src/tests/content快照，共**366份**与固定Git字节／SHA／大小一致、无overlay。
- 批准记录引用旧复核13,674B／`2d87c8df…a2e`，实际当前原报告是**13,799B／`f4110274dcb13fecb1cc2ef2913032f3898c0645d802a0704bbc3eb003f649b8`**。作者已披露，并将实际报告／批准副本封存references，本审逐字核同；本轮明确派工和批准条款的修复范围一致。此身份差异可说明、不单独阻塞本项，但**未核到的旧字节不能称已核实，不能说两个hash相同**；本审未改批准或原报告。
- 归档原guard、独立verification-dir／log、HOME canary拒读写、每job前后互斥clear、默认目录仅metadata／contents_read=false及final保护成立。本审不访问默认目录，不扩称系统调用全追踪。

## Spec

**原目标反例通过，但新增1项P2未闭合；本轴最高严重度P2。**

### IR-REC-01-R1／P2：零步判定误覆盖已提交但观测不完整的新episode

**合同判据：** 采用稿§5.2 R02-PUB(3)第167行要求核心捕获失败不拖经营，真实提交后记录gap；“恢复有缺口则本episode显式不完整”。本次批准只允许零credit／无成功恢复批回退历史。**业务批已经真实成功提交、其观测不可信，不能等同没有发生恢复。**

**静态证据，未运行：**

1. A正常完成3600，`_last_complete_recovery=A`，A.complete=true。
2. 原入口开始B的一秒真实恢复；仅用已有`fail_core_for_test`使核心捕获无效，业务world正常完成并保存到T3601。`_packet:161`生成valid=false，原`accept:287–292`明确将B设`complete=false`、closing／committed_t更新至可信world，但不把不可信包计入`simulated_ticks`，因此B仍ticks=0。这是既有故障屏障的合法组合，不需坏world、新seam或保存故障。
3. 新`view:350–353`只判ticks=0和历史存在，不看complete=false，因而返回**A.complete=true**，而非B的不完整摘要。原代码会返回B.complete=false。
4. 新`end_recovery:96–100`同样只按ticks>0分支；B结束时又把recovery赋回A，原本保留的B不完整来源被覆盖。`information_text.gd:99–103`随后呈现A的旧范围“完整”，没有B的恢复级不完整事实。

**影响／定级：P2，阻塞本修复定点通过。** 根completeness的gap仍在，所以不声称整个根DTO变valid，也不声称金额／保存错误；问题是新增历史回退遮蔽了合同要求的**本次恢复级身份、committed_t与complete=false**。这是直接由新判断与原invalid分支组合产生的回归，属于本修复边界核对，不扩审LIFE／全V021。现1160/0中的恢复包均valid，未覆盖该组合，不能证明原gap语义未改变。

**最小闭合标准：** 明确区分纯零credit检查与“有真实成功提交但观测缺口”；显式不完整状态须优先于完整历史回退，查询及end时均不能抹掉B。补A完整→B真实一秒恢复＋既有core失败→成功提交后两读者与结束状态明确B不完整的负控；核根gap、真实余额／存档仍正确、无伪造分类，并继续保留当前92/0零credit／替换链及normal／tail回归。具体实现不在本审代写；不能以只保留根gap、删断言或返回旧A完整来关闭本项。

### 原零credit反例及下一真实恢复：证据接受

本审独立读最终case的14个stage、完整提交／accept／Main分发与两卡记录：

| 实际取点 | world T／当前episode | 公开summary来源／事实 |
| --- | --- | --- |
| full3600 | 3600／3 | episode3，[0,3600)，完整3600；售448200000µC、研360000000µRP，opening2000C／0，closing2448.2C／360RP |
| 零credit一次及卡关闭后再一次 | 3600／4、5 | 仍episode3，身份／区间／分类／账户逐值相同；capture／commit／accept计数均不增，world／输入时钟／pub／segment／在线窗不变 |
| 下一实际恢复C0 | 3600／6 | 尚无成功批，继续显示episode3 |
| 三次新成功批 | 7200／10800／10801，episode6 | 改为episode6，起点3600，累计3600／7200／7201；仅成功提交边界可见，by_scope全0，opening／closing均旧closing，不重带448.2C |
| 新完整后再零credit | 10801／7 | 仍episode6完整7201，不回流episode3 |
| 下一真实online／第二卡关闭 | 10802／7 | n1／source=online，episode6摘要保留 |

新槽对**这些正常／纯零credit分支**正确；完整历史不与空的新episode混淆、getter返回深副本。两读者相同且不消费通知／改world，原运行断言核源、分类、账户和只读副作用；Main六阶段记录对应两份完整job，唯一take。两张卡分别3600秒+448.2C／+360RP和新7201秒0／0，关闭不清摘要。没有拿卡图证明运营页已做新增目视验收；原formatter不变的依赖只作静态核实。

### Normal／tail回归充分性

相同固定源重跑原normal五job **1068/0**，未削弱原断言。C0及三批3600／3600／1、现金链先600步后真实零、恢复在线n0→1、双读及完整7201结果卡均可承接；三tail各独立fresh原write／readback／rename=absent末批故障，12次提交11失败＋1成功，已发布7200／候选7201、完整侧车、输入双钟／writer冻结、不重复capture／记账成立。rename=done仍不在本次范围。

这些回归**足以承接本次已测正常及保存失败路径**；不必为统一源机械重跑旧zero3600 job，新ir01已实际完成3600。但它们只产生valid恢复包，对新增历史回退的core-gap负控不足，需按上文定点补，不要求扩成全故障／性能矩阵。

## 2. 完整性与交接

新增三索引**58＋58＋184＝300项**全量重算；此前47索引／4693成员与本审留存身份一致并全量核SHA／大小，合计**50run／4993成员**，路径唯一且不越界。两个红final=false、旧全部FAIL及旧REC报告保留；原始断言重数与stdout／封套一致，compile-only分开。

本审用固定JSON、Fraction及相位区间独立重算本run **46,812行**：新定点10802（3600＋7201恢复＋1online）、normal五job36010，核t／serial／候选与发布边界／source／phase／账户／分类及事件，不运行作者oracle。恢复间隔由受控双钟触发，实际执行对应模型步，不冒称现实等待数小时或真实系统睡眠。

六required mounts健康，66行trace为三tail的33对retry entry/exit；定点只读／经营步不发伪命令，不扩称十方法全覆盖。七PNG的SHA／CRC／1280×720与ImageIO解码／非黑通过，三tail同字节，计5种图像。本审目视新增retained3600／replaced7201两卡，与正文／原summary一致；normal五图仅文件／解码检查，不称全图目视、完整UI矩阵、native／真人／Windows或D3b预算通过。

自有归档／Git／逐行整数检查**52,655项、0失败**，同时单列**1项静态Spec残留**；不能解读为产品无缺陷或新引擎复跑。证据：[说明](FT08-stage-d-d3a2-1c-rec-ir01-independent-evidence-20261020/README.md)、[独立脚本](FT08-stage-d-d3a2-1c-rec-ir01-independent-evidence-20261020/audit.py)、[检查结果](FT08-stage-d-d3a2-1c-rec-ir01-independent-evidence-20261020/audit-results.json)、[索引重算](FT08-stage-d-d3a2-1c-rec-ir01-independent-evidence-20261020/index-recalculation.json)、[stage与整数账](FT08-stage-d-d3a2-1c-rec-ir01-independent-evidence-20261020/raw-recalculation.json)、[产品diff](FT08-stage-d-d3a2-1c-rec-ir01-independent-evidence-20261020/product-rec.diff)、[红测取点diff](FT08-stage-d-d3a2-1c-rec-ir01-independent-evidence-20261020/red-fixture-adjustment.diff)、[静态残留](FT08-stage-d-d3a2-1c-rec-ir01-independent-evidence-20261020/review-findings.json)、[图片抽查](FT08-stage-d-d3a2-1c-rec-ir01-independent-evidence-20261020/visual-review.json)、[结束状态](FT08-stage-d-d3a2-1c-rec-ir01-independent-evidence-20261020/end-state.json)。

**交接：原纯零credit链通过；整体定点保留IR-REC-01-R1／P2，需补“已提交但核心观测失败”边界并返修回退优先级。** REC暂不收口；其余已通过证据保留。LIFE／READ／V021全集、D3b／D4、性能／内存、Stage D／FT-08／M2及native／真人／Windows保持原边界。本审不关闭、合并、出包或发布。

Standards：0项／最严重无；Spec：1项未闭合／最严重P2。
