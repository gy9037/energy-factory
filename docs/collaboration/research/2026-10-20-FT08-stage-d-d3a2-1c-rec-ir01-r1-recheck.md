# FT-08 REC IR-REC-01-R1 定点独立回核

2026-10-20（北京时间）。

**结论：通过，IR-REC-01-R1／P2闭合，无功能残留或必须补跑项，可交统筹终核。** 提交标志正确区分纯零credit与已提交但核心观测无效的B；B的来源、committed_t、complete=false与根gap在accept时及结束后保留，金额／实际存档正确。原92/0零credit／替换链及normal／tail回归可承接。附**1项非阻塞P3材料勘误**：补交报告把修前A绝对episode号写成3，原件实际为2；不影响修复因果或测试判据。本审不自行关闭REC整体、Stage D、FT-08或放行M2。

本审为原R1提出者，未参与修复、测试或作者自查，沿code-review技能分Standards／Spec两轴回核。**只读，未启动游戏、引擎、parser、runner或作者oracle／audit，未读用户／默认档内容。** Python只核固定Git、归档SHA、JSON与整数；B保存副本仅为本批隔离合成fixture。只新增本报告及自有研究证据，未改产品、测试或旧证据，无commit／PR。精确后端模型／session无独立可核字段，记未知。

## 1. 固定对象与结果

| 对象 | 本审核实身份 |
| --- | --- |
| 交付／检查时HEAD | `76d3ec489bd7e74fe046d4f7e9724b70b4fd4595`，tracked clean |
| 补交报告 | `product/energy-factory-formal-f1/docs/verification/FT08-Stage-D-D3a2-1c-IR01-R1.md`，**8,583B／SHA256 `52dc3baa8fa8122200cf6af9248d54e58f8c1f83fb64d9dba6eb60c899662709`**；磁盘等于固定Git blob |
| 修复／最终运行源 | `88eb781128dbb8a40ae64426c79bc59883eee646` |
| 红测源 | `6f044171f90ff18c3d099910fffc3e2ff7f9c997`；产品等于起点`0436f1a2`，红绿测试字节相同 |
| 判据 | [上轮R1独立判据与反例](2026-10-20-FT08-stage-d-d3a2-1c-rec-ir01-recheck.md)；[修复批准的R1追加](../decisions/2026-10-20-ft08-rec-ir01-fix-approval.md)；采用稿v0.2.1 §5.2 R02-PUB(3)及§6.3 |

本审完整读取产品+7/−3 diff、95行新R1 runner、原accept／保存发布路径和原始证据，未采用作者9523/0代替独立核对。run在产品`docs/verification/evidence/ft08/`：首prepare `run-20261019T192222Z-rec-r1-red`，红r2 `run-20261019T192407Z-rec-r1-red-r2`，绿 `run-20261019T192559Z-rec-r1`。

| job／run | 独立重数 | 实际证据范围 |
| --- | --- | --- |
| 首prepare | **ABORT，0业务检查** | 旧driver绑定未更新的批准hash；未启动引擎、无fixed-input／final，不算产品失败 |
| 红r1 | **40/2，final=false** | B真实C0／一秒批保存成功且根gap，但公开摘要仍旧A完整；目标断言及完成门失败 |
| 绿r1 | **48/0** | 新B在accept时／ready结束／双读后均明确不完整，T7金额及原Codec／存档一致 |
| 绿ir01 | **92/0** | 原完整3600／7201、纯零credit、下一真实恢复替换、两卡关闭链 |
| 绿zero7201／cash7201 | **158/0、166/0** | 原normal三批／精确账／完整卡及在线边界 |
| 绿tailw／tailr／tailn | **各248/0** | 原三种末批保存故障，分别11失败提交＋1成功 |
| 绿合计 | **1208/0，final=true** | 同一固定源七job；compile-only不并入业务数 |

## Standards

**硬规范违规0，Fowler启发式列项0；材料精度注记1项P3（非阻塞）。**

- 产品仅`src/formal/session/observations.gd` **+7/−3**，新增一个内存bool，无第二历史表。Session、Commands、保存、Codec、WorldStore、模型、五JSON、公共DTO键／类型／参数／values／状态枚举、文本、P3、资源／包及项目／导出配置均未改。原ir01及normal五份测试／oracle／探针字节未变，未删断言；红绿使用同一新R1测试。
- 新测试由真实Commands建种子、实际保存boot和原Session帧完成A六步，原Main合成应用通知触发B一秒恢复，仅使用既有core-failure seam；不改packet.valid、不手填DTO、不伪造job／queue／保存返回，不直接清hint。A取六步使B新增金额容易辨识，不代替本轮另跑的原完整3600／7201链。
- 两个成功prepare run各123份src/tests/content快照，**246份**逐份核大小／SHA与固定Git一致、无overlay；首abort本来无快照，不虚增源计数。原guard、独立verification-dir／log、互斥前后clear、HOME canary、默认目录仅metadata／contents_read=false及final保护在案。本审不访问默认目录，不声称系统调用全追踪。
- 批准与原review身份差异已披露：当前回核实际13,213B／`11a442a90bb840c4980095257a603042fa701ed1c06851309c638a818f386183`，不是派工引用的13,210B／f08f2628…97cd；当前批准含明确R1追加。按当前实际副本及本轮明确派工核范围，不将未持有旧字节称已核实、不改原研究记录。该说明不单独阻塞本项。

### R1-N01／P3：修前绝对episode号误写

补交报告第51–52行“修前实际”将A完成及错误回退写为episode3，并将修后A写“相同”。红r2原件实际为：启动baseline1、**A `…:2`**、B当前episode3，但公开错误回退仍A `…:2`／complete=true／committed_t6。绿原件baseline2、A `…:3`、B `…:4`／complete=false／committed_t7。

应按run分列绝对号，或统一写A／B来源而不固定绝对号。代码及原断言按各自epoch／baseline核相对身份，并未依赖报告的错误数字；真实金额、目标失败、B身份和修复结论不受影响，**不阻塞R1通过**。本审未改被验报告。

## Spec

**R1功能残留0；本轴最高严重度无。**

### 内部提交标志和回退优先级

- `observations.gd:31,73,83`：只增加内部bool，reset及真正新begin置false，原in_recovery guard先返回，因此同episode的保存retry不会重新清除标志。reset行为由源码静态核实，未扩称动态LIFE全组通过。
- `accept:283–289`：空包先return，C0不置位；只有in_recovery且source=recovery的非空包置true，**先于valid分支**。这表示真实恢复业务已经发布，不表示统计可信。`Session._save:621–635`失败先return，成功才经`_published:594–602`以已发布world调用accept；不存在capture阶段提前置位或保存失败也置位的新通道。
- `view:354–357`和`end_recovery:98–102`仅在无提交时回退last complete。有提交但core无效时保留当前B，原invalid分支的gap／closing／committed_t／不累计可信分类继续有效；B不完整时不更新last complete。纯零credit及C0无实际批仍保留旧完整来源，正常批成功后显示当前新来源。
- 标志是Observations内存状态，不进world／Codec payload，不改变公共封套或状态枚举；原segment／gap路径保留，没有把统计无效改成业务失败或补猜收入。

### 红绿反例、金额和保存独立核对

本审逐份读取红绿`R1-save-and-gap`、最终stages、原commit／accept及各自`B-committed-generation.json`：

| 事实 | 红与绿实际结果 |
| --- | --- |
| A六步 | sale=6×18000mE×50mC＝**5400000µC**；RP=6×6000mE×100＝**3600000µRP**；A完整、账户2005400000µC／3600000µRP |
| B真实一秒 | 原C0 T6与末批T7均commit成功，world／checkpoint=7，余额**2006300000µC／4200000µRP**；第七capture valid=false，不影响真实经营／保存 |
| 根故障 | 两run均status=core_status=gap、原因OBS_GAP，没有抹掉根故障 |
| 红公开摘要 | 错误回A.complete=true／committed_t6，目标失败确实命中；非保存失败 |
| 绿公开摘要 | **当前B自己的episode、committed_t7、complete=false**；accept时与结束后的summary相同，双读后不变 |
| 绿分类边界 | B.simulated_ticks=0、by_scope全0，t_begin=t_end=6，opening=A closing、closing=真实T7账户；没有把未可信统计伪改成一秒完整账或凭余额差补售电 |

原引擎断言确认原Codec返回valid且decoded world等于已发布world。本审另核信封／payload SHA，按固定`World.COLS`将保存的`devices {cols,rows}`还原为行字典，再与原decoded world／Store成功返回world逐字段相等；没有运行Godot Codec，也没有把测试提供的成功world冒充磁盘档。两份payload无内部bool／历史槽键，保存与模型格式不变。

本审归档脚本首轮曾直接比较列式wire payload与已解码devices列表而中止；payload SHA和其余字段原本一致。已保留[自有中止记录](FT08-stage-d-d3a2-1c-rec-ir01-r1-independent-evidence-20261020/audit-01-abort.json)及失败脚本，按固定Codec列式表示正确还原后重算通过，未改原件或弱化字段／数值判据；它不是产品／引擎失败。

### 原链和正常／tail回归

原ir01 **92/0**在新源重新完成：完整3600非零摘要→两次原入口纯零credit仍保留旧来源／分类／账户→下一7201三批成功后替换累计→再零credit保留新来源→真实online与两卡关闭不清统计。C0空包后仍旧摘要，三次纯零前后均无capture／commit／accept增量；直接支持无提交不置位。

normal **1068/0**保留三批3600／3600／1、零／现金账、完整7201卡、结束n0→下一online n1及双读Main唯一take。三tail各独立fresh原write／readback／rename=absent，末批12次提交11失败＋1成功，已发布7200、候选7201、完整侧车serial、输入双钟／writer冻结；失败无重捕获，成功只接纳一次。原in_recovery guard和成功后accept时序可承接本标志的retry边界，未要求扩成全V021或rename=done。

本回核认为上述**原反例＋纯零保留链＋正常／保存失败回归充分，无本项必须补跑项**；没有以短A六步替换原3600／7201验证。

## 2. 完整性、限制与交接

三个新增索引**6＋60＋202＝268项**全量重算通过，包含prepare abort原件；旧50索引／4993成员与本审留存身份一致并再次核大小／SHA，合计**53run／5261成员**，路径唯一、不越界。旧151/2、r2 153/0、1068/0、1160/0、双红及全部旧audit失败保留。

七job原断言重数与stdout／封套一致，共1208/0；原句“作者9523/0”是含重叠归档核对的自审，不替代独立审查。本审按固定JSON的精确Fraction及相位重新核**46,819行**：R1七行（前六valid、第七invalid）、ir01 10802、normal 36010；无可信分类与真实经营金额分开核。这里是受控双钟推进间隔后实际执行模型步，非现实离线等时等待／系统睡眠验证。

7个required mounts绑定／基类／health及最终门通过，66行trace为三tail的33对retry，不扩称十方法全动态。七张结果卡PNG与上轮已核文件同SHA（5种字节图像），可承接既有解码及限定目视记录，无需重复目视；**本批没有B运营页新增截图**，其“统计不完整”展示依赖原formatter静态路径与实际DTO证明，不冒称页面实窗、native／真人／Windows。原budget_us=8000未改，新增bool／历史槽的全局性能与内存仍归最终源D3b，不以常量结构或runner wall替代量测。

本审归档／Git／整数检查**52,546项、0失败**，Spec残留0，另记非阻塞P3材料项1；不是新引擎复跑。证据：[说明](FT08-stage-d-d3a2-1c-rec-ir01-r1-independent-evidence-20261020/README.md)、[独立脚本](FT08-stage-d-d3a2-1c-rec-ir01-r1-independent-evidence-20261020/audit.py)、[检查结果](FT08-stage-d-d3a2-1c-rec-ir01-r1-independent-evidence-20261020/audit-results.json)、[索引重算](FT08-stage-d-d3a2-1c-rec-ir01-r1-independent-evidence-20261020/index-recalculation.json)、[红绿原事实](FT08-stage-d-d3a2-1c-rec-ir01-r1-independent-evidence-20261020/raw-recalculation.json)、[产品diff](FT08-stage-d-d3a2-1c-rec-ir01-r1-independent-evidence-20261020/product-rec-r1.diff)、[闭合与P3记录](FT08-stage-d-d3a2-1c-rec-ir01-r1-independent-evidence-20261020/review-findings.json)、[PNG身份](FT08-stage-d-d3a2-1c-rec-ir01-r1-independent-evidence-20261020/png-recalculation.json)、[结束状态](FT08-stage-d-d3a2-1c-rec-ir01-r1-independent-evidence-20261020/end-state.json)。

**交接：IR-REC-01-R1定点通过，无功能残留，可交统筹终核；请随文档维护勘误R1-N01的修前episode号。** 不自行关闭REC整体或放行后续阶段；LIFE／READ／V021全集、D3b／D4、全局性能／内存、Stage D／FT-08／M2及native／真人／Windows保持原边界，无关闭、合并、出包或发布操作。

Standards：硬违规0／气味0，非阻塞材料项1／最严重P3；Spec：0项未闭合／最严重无。
