# FT-08 D3a2-1c REC 独立复核

2026-10-20（北京时间）。

**结论：保留，1项P2（IR-REC-01）。** 真实3600／三批7201、零流及现金链、三类末批失败冻结／retry、双读与Main完整结果卡、恢复后在线n0→1的限定证据可接受，分源承接合理。但额外零秒episode会清空上一份完整恢复摘要，属于已发生的历史呈现缺陷，违反采用稿§6.3的保留／替换要求，**阻塞REC限定范围无保留通过**。不是经营金额丢失、保存损坏或未测项；不将其降为无须处置的观察注记。

本审未参与实现、测试或作者自查，沿code-review技能按Standards／Spec两轴独立核对。**未启动游戏、引擎、parser、runner或作者oracle／audit，未读取用户／默认档内容。** Python只读固定Git、既有归档及隔离合成保存副本，独立重算SHA和整数；ImageIO只解码原PNG。只新增本报告与自有研究证据，未改产品、测试、旧报告或旧证据，无commit／PR。精确后端模型／session无独立可核字段，记未知。

## 1. 固定对象与判据

| 对象 | 本审核实身份 |
| --- | --- |
| 交付／检查时HEAD | `9e6693e972c4249ec40f59389df81e831907b17d`，tracked clean |
| 交付报告 | `product/energy-factory-formal-f1/docs/verification/FT08-Stage-D-D3a2-1c.md`，**15,526B／SHA256 `6cf0ee4b25355e21f74382120cdc31f6965c7696609c2f54c0cffd75521719ef`**；磁盘等于固定Git blob |
| 新五job测试源 | `177f978bee04c091584aeb8aaf37e0fb94c462f0`；产品等于已回核的`498dcbbb4c2431bcf51c0095826ed58a5bd5a54d` |
| zero3600 r2 | `e66c45ea0a4d97092a811b4a2109dc18d6a0d22e`；产品为PUB-D原版，普通Array路径与最终修复相同 |
| 判据 | [采用稿v0.2.1](2026-10-19-FT08-structure-outline-v0.2.1.md) §6.3、V08-07／12、§13 recovery_summary；产品`FT08-Stage-D-D3a2-plan.md` §6，26,502B／`ff363ecf77d85b1af799edfc528a9c065e4708ed31c3e58391ffa6f848c3b06e` |

本审完整读取REC runner 214行、oracle 35行、Store／Observations／Main透明探针及相关原产品调度／提交／通知／显示路径，逐份读取原case、提交及接纳记录，没有把执行者6092/0当成独立验收。

run均位于产品`docs/verification/evidence/ft08/`：首轮`run-20261019T175639Z-rec`，zero3600 r2 `run-20261019T180412Z-rec-zero-r2`，新五job `run-20261019T183300Z-rec-five`。

| job／run | 独立重数检查／失败 | 实际证据层级 |
| --- | --- | --- |
| zero3600首轮 | **151/2，final=false** | 实际3600步及结果卡已完成；episode绝对编号期望错误，以及零秒episode后summary保留断言失败；后者为本审P2事实来源 |
| zero3600 r2 | **153/0，final=true** | 基线episode＋1；同episode立即下一在线步n1并保留摘要 |
| zero7201 | **158/0** | 两个合法enabled空场，三批3600／3600／1，真实零亦计各场7201 |
| cash7201 | **166/0** | 真实参考八台链，前600步发电／科研，后6601恢复步为真实零，完整模拟7201 |
| tailw／tailr／tailn | **各248/0** | 三次独立fresh mount，原write／readback／rename=absent末批故障，各11失败提交＋1成功 |
| 合计 | **新五job1068/0；分源六job1221/0** | 新run final=true；compile-only不计业务检查，不冒称同源六job全跑 |

## Standards

**硬规范违规0，独立列出的实质验证问题0，Fowler启发式列项0；本轴最高严重度：无。** 下列合规及证据通过不抵消Spec轴的历史呈现缺陷。

- 最终产品相对`498dcbbb`的src／五JSON／资源／包／项目与导出配置零diff。本批未改Session、模型、保存、Codec、WorldStore、公开DTO或P3。五份REC测试自zero3600 r2的e66至177逐字相同；两产品之间仅已独立通过的Packed复制一行，当前REC普通Array路径不变。**可分源承接，不要求机械重跑zero3600**。
- Store探针`:13–22`逐属性adopt真实对象，保留同一真实writer/token与锁；`:25–46`仅在候选T7201且catchup=null／last_report存在时设置原故障，唯一一次super.commit、原参原返回，不关锁重开、不提供伪成功world。Observations的capture／accept及begin／end均各一次super，逐tick流式记录而非在产品积攒全报告；Main通知探针调用原super，不屏蔽resume、不抢take。
- runner从合法World／Commands建种子、真实保存／boot开始，启动通知排空后核ready／T0／无resume/job/queue；固定输入双钟后由长帧走原C0／批任务。未赋catchup／job／queue或暂停标记，没有把模拟替身当真实Session。
- r2将episode断言改成启动时基线＋1，正确排除boot已消耗的零秒编号；把“立即下一online”取点移至UI等待之前，仍保留摘要相等及无额外episode硬门。这个取点可证明同episode边界，**不能证明或修复额外零秒episode后的历史保留**；首151/2及原final=false未改写。
- 作者归档audit首轮把commit的wall/mono两键字典与snapshot六键时钟字典直接比较；`audit-01-fail.json`及失败脚本原件保留，四部分candidate／sidecar／writer／对应wall-mono本就相同。后续仅修比较字段，未重跑或改引擎结果；本审自行重算，不执行该脚本。
- 三run共**360份src/tests/content快照**逐份与对应固定Git核SHA、大小及字节，无overlay。归档原guard、独立verification-dir／log、HOME拒读写canary、进程互斥前后clear与final保护成立。六个被承接job默认目录元数据逐对相等、contents_read=false；本审不访问这些目录，不声称系统调用全追踪。

## Spec

**1项P2未闭合；本轴最高严重度：P2。**

### IR-REC-01／P2：零credit恢复清掉最近完整摘要，未有新汇总替换

**判据：** 采用稿§6.3第217行要求最近恢复汇总另卡保留至下一次恢复替换，确认卡只关闭呈现；同节要求汇总仅累计真实步、成功批，公开§13也只允许已成功提交的边界。下一次恢复的有效汇总可以替换历史，零步检查后直接null没有提供替换结果。

**已验证事实：** 首轮`zero3600-01/cases.json`明确保留：

| 原件取点 | world t／状态 | recovery_summary |
| --- | --- | --- |
| end／恢复结束changed | 3600／ready | episode `…:2`，完整3600步，committed_t=3600 |
| 后续changed | 3600／recovering | 新episode `…:3`，simulated_ticks=0，尚无新经营步／成功批 |
| 再后续changed／before_online | 3600／ready | **null** |
| next_online | 3601／ready | 仍null，不能由下一在线步找回旧分类摘要 |

当前产品`observations.gd:77–84`在begin_recovery直接覆盖旧summary；`:87–94`在0步／完整分支置null。`Session._online:868–873`的resume_hint可进入这条路径，`_recover:749–757`在credit不足1秒时直接结束；它不需要新批提交。`information_text.gd:99–103`只在非null时显示最近恢复分类／起止／账户，因此这是可见历史信息被删除，不能仅称内部episode编号变化。原件中的额外零秒转换已发生，具体OS focus信号来源仍是推断，**不依赖该来源猜测即可确认缺陷**。

**独立定级：P2，阻塞REC限定通过。** 世界金额／generation和Main完整结果卡并未丢失，不定为P1或保存缺陷；但运营页承诺的最近恢复分类、范围和前后余额消失，属于本次REC合同内功能缺口。作者明确披露、r2正确取点和本轮1068/0都不能将它降为P3观察项或已闭合；本审没有据它否定其余已验证批提交／现金链。

**最小闭合：** 按当前合同保留上一份已提交完整摘要，零credit／无实际成功恢复批不得把它置空；下一次实际恢复按已成功提交批正确替换并累计，保持一份有界汇总及原保存／模型语义。补“完成3600或7201恢复→原入口触发零credit检查→旧summary／分类／账户／episode可信来源保留→下一实际恢复成功后正确替换”的定点反例及正常回归，另核两读者／卡关闭不清统计。不得靠删断言、跳过通知、清resume_hint或手填summary转绿。修复方案若超现授权须先交统筹；本审不改产品。若另采零秒清除语义，则须正式修订采用合同，不能以当前报告的观察注记代替决定。

### 其余REC主链：限定接受

本审对新五job的**36,010行**及zero3600 r2的**3,601行**逐行核捕获serial、真实t／候选t／已发布t、source、原phase、已启用场、精确币／RP／非零分类、anchor、事件及seal标记。每新job为7201个recovery＋1个online，未把7201次候选捕获当7201次发布。这里是受控双钟推进间隔后实际执行对应经营步，不是现实等待1／2小时或真实系统睡眠验证。

- **真实C0与三批：** 五例均只有一次C0，target=7201、credit_ms=7201000、trunc_ms=0，不捕获假tick。成功后才accept3600／3600／1，对应已发布T3600／7200／7201，packet serial分别1／3601／7201；此前候选不进公开合计。两空场F01/F02各7201，global仍7201而非14402；非启用场0。
- **独立现金期望：** 从固定JSON用Fraction及相位区间重新计算，未导入Flow／Tick／Observations或运行作者oracle。G1=24E、R1=6E、U1需求始终足够、C1=3H覆盖G1=1H；研究优先售18E。前600步相位1／2／3／4各180／180／180／60步，收入`18×(180×.050＋180×.040＋180×.030＋60×.055)`＝**448.2C**；科研`600×6×.10`＝**360RP**。第600步正常耗尽，后6601步恢复真实零；无维修／救助／破产或早停。closing精确**2448200000µC／360000000µRP**，其余七scope／费用类别全0，与逐tick及批侧车相符。
- **三类独立尾故障：** tailw／r／n有不同挂载根、epoch和writer token，未复用pending或锁。每案C0＋前两批成功，末批原fault首次失败＋10次真实retry失败，清fault后第11次retry成功：**12次末批commit、11失败＋1成功**。11失败期间world／ckpt／已接纳摘要保持7200；候选7201、完整侧车[7200,7201)、ticks1／serial7201、输入wall／mono、同token／locked保持。失败retry不再capture；成功只接纳末批一次。Store seq高水位照原协议递增，不误要求失败尝试不占序号。rename只证absent，不冒充done矩阵。
- **结束段：** 完整摘要结束后segment=2，在线n／global_n=0、t区间null、open全0，latest source=recovery／[7200,7201)；紧接真实在线T7202后n=1、source=online，同episode完整摘要保留。此证据不跨额外零秒episode，仍受IR-REC-01约束。
- **双读／Main：** 每案三阶段before_main_take→after_command_take→after_main_process完整；两只读视图相同且没有take，Main收到一份完整7201 job记录后唯一清通知，未把尾批1秒或单批3600当总时长。现金卡+448.2C／+360RP，零流卡0；关闭不重新结算。5个新required mounts健康，66行请求trace恰为三tail的33对retry entry/exit，原数组与JSONL一致；加旧r2为6mounts，不扩称十方法动态覆盖。原P3源码及容量限制未改，本批记录低于上限。

## 2. 完整性、图像及交接

新增索引**197项全量重算通过**；此前46索引／4496成员与本审PUB-D IR01留存身份一致并再次全量核大小／SHA，合计**47run／4693成员**，路径唯一且不越界。首151/2、其final=false、zero3600 r2和PUB-D parse／default／红测等旧原件全部保留。原始检查数、stdout及封套一致；compile-only不混入业务总数。

`saved-artifacts/`的45份均为隔离合成fixture副本，大小／SHA／路径与manifest一致：12份committed generation及33份pending。12份generation和22份可解析pending的payload SHA相符；write故障11份pending不可解析，属于已披露原失败字节。pending文件存在或payload自洽不等于提交／接纳成功，判定仍取原Store结果与已发布边界。本审只读这些归档副本，不读取原scratch或用户档。

五PNG文件逐份SHA／CRC／1280×720尺寸及ImageIO解码／非黑通过；三tail为同字节图，共3种图像。本审目视cash7201与tailn：完整7201秒、前者+448.2C／+360RP、保存／无需领取说明与原case一致。其余仅文件／解码检查，不称全图目视、12档、native／真人或Windows通过。原budget_us=8000未改；带探针／I/O的运行wall不作D3b性能或内存门禁结论。

自有归档／Git／逐tick／整数检查**45,191项、0失败**，**另列1项已有原件支持的P2**，不以审计0失败声称产品无缺陷。证据：[说明](FT08-stage-d-d3a2-1c-rec-independent-evidence-20261020/README.md)、[独立脚本](FT08-stage-d-d3a2-1c-rec-independent-evidence-20261020/audit.py)、[检查结果](FT08-stage-d-d3a2-1c-rec-independent-evidence-20261020/audit-results.json)、[索引重算](FT08-stage-d-d3a2-1c-rec-independent-evidence-20261020/index-recalculation.json)、[数值与旧反例](FT08-stage-d-d3a2-1c-rec-independent-evidence-20261020/raw-recalculation.json)、[问题判据](FT08-stage-d-d3a2-1c-rec-independent-evidence-20261020/review-findings.json)、[图片抽查](FT08-stage-d-d3a2-1c-rec-independent-evidence-20261020/visual-review.json)、[结束状态](FT08-stage-d-d3a2-1c-rec-independent-evidence-20261020/end-state.json)。

**交接：保留IR-REC-01／P2，请按§6.3修复零秒episode后的历史摘要保留。** 其余REC主链及分源结果可承接，无其他确定缺陷；REC暂不收口。LIFE／READ／V021全集、D3b／D4、性能／内存、Stage D／FT-08／M2及Windows／native／真人保持原边界。本审不关闭、合并、出包或发布。

Standards：0项／最严重无；Spec：1项未闭合／最严重P2。
