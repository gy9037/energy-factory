# FT-08 D3a2-1d LIFE 独立复核

2026-10-20（北京时间）。

**结论：通过（限定 LIFE 本次六条生命周期路径，分源承接591/0）。未发现须返修的问题，无本范围必须补跑项。** readonly／bankrupt 承接首轮，另四项采用通知修正后的续补；不能称同源六job全跑。旧23/2 FAIL及其后NOT RUN均保留。可交统筹终核，不自行关闭LIFE、Stage D、FT-08或放行M2。

本审未参与制作、运行或作者自查，按code-review流程分别核Standards／Spec，独立读取固定源码和原件。**未启动游戏、引擎、parser、runner或执行者oracle／audit；未触碰任何Energy Factory实例，未读用户／默认档内容。** Python仅复算Git、归档SHA、JSON和精确整数；ImageIO仅解码归档PNG。仅新增本报告及自有研究证据，无产品／测试／旧证据修改，无commit／PR。后端精确模型及session无独立核实字段，记未知。

## 固定身份与采用结果

| 对象 | 独立核实 |
| --- | --- |
| 交付／检查时HEAD | `280efb567e7e765f48d61cb3a0f83d2889c3d53d`，tracked clean |
| 被验报告 | `product/energy-factory-formal-f1/docs/verification/FT08-Stage-D-D3a2-1d.md`，**37,488B／SHA256 `b9a604d6f9405ec6d78f618b4f6cb50415e4404b122f4ddc23572dd340d295c5`**，磁盘等于固定Git blob |
| 产品 | `88eb781128dbb8a40ae64426c79bc59883eee646`；三个运行源及最终交付的产品路径均零diff |
| 判据 | 固定实施计划`b9324cf7`；D3a2总计划§7 LIFE；采用稿v0.2.1 §5.2／§6.3及原新轮保留契约 |

三个run均在产品`docs/verification/evidence/ft08/`：

| run／固定测试源 | 原始结果 | 本次采用 |
| --- | --- | --- |
| `run-20261019T195517Z-life`／`e02a219226884145f4fcbaea53c95132f256b7ec` | 六job **553/0**，final=true | readonly **70/0**、bankrupt **83/0** |
| `run-20261019T200451Z-life-positive`／`07d254256178584ad88fcce1200a4b1f6f03daa8` | recovery_halt **60/0**；round_fail **23/2**，final=false；round_ok／reload未运行 | 失败及诊断保留，不将其当绿测 |
| `run-20261019T201307Z-life-resume`／`570904f9849b392f4b609bfbe3f4892c60513d2e` | recovery_halt **60/0**、round_fail **119/0**、round_ok **172/0**、reload **87/0**，合计 **438/0**，final=true | 受影响四job全部采用 |

**精选计数70＋83＋438＝591/0。** 逐份重数`result.results[].ok`，与封套及stdout计数一致；没有将初轮553再与438相加冒称功能通过991项。原六job的其他绿测只作历史，不替代续补的非空前置。

## Standards

**硬规范违规0，判断性气味0；本轴无新增问题，最高严重度无。**

- 产品`src/content/assets/builds/project.godot/export_presets.cfg/formal_main.tscn`相对`88eb7811`无变化；未改公共DTO、经营、保存、模型、五JSON或包。测试源e02→570的tests差异仅LIFE runner，继承的Main／RecordingSession／原runner依赖未变。
- 完整读取447行LIFE runner、39行Store探针、29行整数oracle及所调用路径。探针`ft08_life_store_probe.gd:11–21,24–39`完整adopt原Store属性，唯一一次原参`super.commit`，原样返回，仅在真实末批设置已有write故障；不造世界、job、queue、I或保存成功返回。
- `570904f9`仅+4/−1：原Main接收合成`APPLICATION_FOCUS_IN`后再原Session.frame。仍要求真实两秒C0恢复／非空完整摘要／下一online n1；没有直接赋／清hint、summary或state。新轮采用原Main确认处理器与合成pressed信号。不是OS／HID／真人输入。
- 19个readonly／bankrupt及关联函数从e02到570的原始函数字节、长度、SHA全部相同；继承依赖及产品也相同。结合本次明确授权，**可以分源承接这两项，无须为同源标签重复运行**。不会将该判断扩成后续任意源均可复用。
- 三run各126份src/tests/content快照，**378份**逐份与固定Git核字节／SHA，无overlay。原guard、独立verification-dir及log、进程互斥clear、HOME canary拒读写、默认目录metadata前后一致／contents_read=false及final保护在案。本审只读归档，不访问默认目录；这些材料不冒称系统调用全追踪。

## Spec

**本范围确定问题0，最高严重度无；LIFE限定通过。**

### 1. readonly、实际锁与破产

`ft08_life_runner.gd:190–245`：原writer真实持锁、同根第二Session因实际锁冲突readonly；前移双钟900秒并调用原frame，world／DTO／明细／文件SHA不变，priority实际返回READ_ONLY，合法L只读重放无退款。接管前先正常退出自有writer，再检查锁目录消失，原takeover重建Store／Observations／epoch并ready、n0；未抢仍活动writer的锁。

无可信代而被持锁的空根确实blocked，ok=false且观测组件为null；合法seq=`2^53−1`夹具产生非锁readonly，原takeover为全状态no-op。两者没有混为可接管readonly。锁证明限于一个验证进程内两个实际Store／Session，未证明跨OS／进程崩溃锁。

`life_bankrupt:273–295`由合法耗尽seed、已用救助及到期设备，经**原经营步**从ready T0到bankrupt T1，不直接填Session.state；现金0、实际online n1。未来双钟冻结、BANKRUPT拒绝、原L重放无副作用成立；另一次实际加载可信破产代为bankrupt／n0／无旧恢复摘要。Recording与默认Session完整业务world相等。

### 2. recovery_halt：C0、跨帧、3600＋1与retry

`life_recovery_halt:298–340`先真实签发未决I1，再推进受控双钟3601秒，原frame进入C0及跨帧作业。原件记录两控制组分别多帧pump，running>0时已发布T仍0、恢复累计仍0；不是将候选进度当可信统计。

Store原记录为 **T0成功→T3600成功→T3601 write失败→T3601 retry成功**。HALTED公共world／ckpt／summary均3600，pending为3601、侧车ticks=1，I仍原非空值。四帧、双读和HALTED拒绝后完整边界不变；失败与成功提交的candidate／packet／已发布world／writer token SHA一致，清故障后原retry只接纳一次。完成summary=3601、F01／F02各3601、online n0；第二次retry=NOTHING_TO_RETRY，下一真实online才n1。真实成功档的信封／payload SHA及解码world亦与该后态相符。

队列在本例为空，不能据此新增真实QUEUED覆盖；本次正向强化的是非空I，不伪造queue。

### 3. round_fail：非空旧摘要与未决I失败保留

`life_history:155–168`的修正入口可达：原Main通知触发两秒恢复，随后原在线一步。独立按固定JSON初始06:00早高峰，以Fraction重算：G1 24E−R1 6E＝18E，每秒售电**900000µC**、科研**600000µRP**；原买C1 50C／售回5C形成真实L。

两控制组失败前均 **T3／ckpt2／seq5，现金1957700000µC、RP3034567µRP，完整旧摘要2秒（sale1800000µC／research1200000µRP）、online n1、I1**。原new_round实际write失败为HALTED／pending_new_round，旧world／epoch／发布号／窗口／open_cash／summary／events／I保留；状态变HALTED是预期变化，不要求整个根DTO字节相等。

较晚wall原retry重建新轮候选，成功时 **T3／ckpt3／seq7、2000000000µC／3034567µRP、n0／I0／summary=null、新epoch**；anchor等于较晚wall且不同于失败候选。这里按新轮重锚契约核，未错误套用普通pending全字节冻结。旧L保留且重放world／文件／DTO／现金不变，重复retry无pending可提交。

旧23/2真正失败于“非空完整历史”前置及完成门，原trace没有new_round／retry。其最后合成可信档是T2、next_job1、last_report=null、1956800000µC，符合两秒普通online而未触发C0；由原长帧阈值及通知路径定位为**旧测试触发错误**。续补保留原判据后取得真实前置，不是降期望或改产品消错。

### 4. round_ok：Main确认与成功后的清理／保留

`life_round_ok:389–422`覆盖ready／真实bankrupt×Recording／默认四路径。原Main打开确认后world不变、取消后不变，再由原确认按钮处理器成功一次；原始断言分别记录旧设备选中1→成功后0，原Main `formal_main.gd:1177–1204`也支持成功后清选择。没有驱动直接清选择代替产品。

ready分支具有非空旧两秒摘要＋online n1及真实保存的非空蓝图；成功后摘要／明细／在线窗清空、新epoch，重置不是现金收入。T不变、round+1、现金2000C；非零RP、研究数组、成就／教程、next_device_id、L保持；设备／救助／破产／catchup清除，场地仅F01启用、field_rev+1／priority保留等断言成立。

**蓝图证据细分：**原`bp_files`仅比较文件名；本审另比较ready新轮前后的`life_snapshot.files[blueprints/]`，非空文件名及**内容SHA**完全一致。原保存按钮／bp_id非空提供正控，不以两个空列表证明保留。bankrupt新轮分支没有非空蓝图正控。

**覆盖限定：**本组新轮动态研究数组只有`[T1-00]`，成就／教程为空，部分场地重置字段本来处默认值；不声称已动态验证进阶科技／任意非默认成就教程或所有重置组合。`commands.gd:329–344`从原world深复制且不覆写保留字段，结合产品未改，静态支持保留契约；这些不构成本次观测生命周期复核的阻塞项。非空RP／L的ready和失败重试正控实际存在。

### 5. reload：shutdown真实保存、两个新Session

`life_reload:425–447`关闭前确为 **T3／ckpt2／seq5、旧summary2秒／online n1**。原shutdown保存到 **T3／ckpt3／seq6**；自有归档generation信封、payload SHA、按固定World.COLS还原的devices与完整world相符。

两次新Session依次真实加载的world均逐字段等于最终T3可信代，不是旧ckpt2；原lifetime及两次reload的epoch三者各异，均ready／n0／空明细／summary=null，opening为实际币RP。保留L重放无额外现金。两个控制组最终完整业务world相等。

### 6. 默认Session、观察器与图片

精选六路径共 **27 mounts／15 required、92行trace**。required全部原基类绑定且health／最终门通过；默认mount明确explicit_default、无观察器trace，未要求原Session冒充RecordingSession。归档trace与每mount原trace集合相同，逐call entry／exit、method／root配对一致；实际8方法，两个drop_nonce未动态执行，不扩称十方法全覆盖。

**7份Recording／默认完整业务比较**相等，world无排除字段，包含L、pending／I／queue／state／ckpt。epoch／实例号／根路径／writer token不作跨实例字节等价，而按各生命周期单独核；未声称Main额外公开了其内部消费的原new_round返回。

旧4图＋续补4图共8张均SHA／PNG块CRC／1280×720结构及ImageIO像素解码通过。另目视续补ready／bankrupt各一张Recording成功后场景：2000C、空地图、未选中、新轮通知，科研分别格式化3RP／1RP，与JSON相符。它们不是确认／取消弹框或12档矩阵截图；该行为由原处理器／断言／trace及快照证明，不冒称native／真人视效验收。

## 完整性、问题清单与交接

三新增索引 **206＋87＋151＝444成员**全量重算；此前本审持有的53旧索引／5261成员再次全量重算、索引身份一致，共 **56run／5705成员**，路径唯一、不越界。旧553/0、增强60/0、23/2及final FAIL、所有既有REC／PUB／CASH红绿和旧失败均未被覆盖。三个run的77份合成保存副本逐份文件SHA、信封payload SHA、设备列式结构通过；未归档／读取默认存档或writer token内容。

原计划18,552B／`04684c32…9f78`和部分交付30,143B／`6531493e…88d1`按固定Git及本run原样副本核；当前37,488B报告明确标注历史正文。未把旧prepare绑定的计划路径误当当前报告字节。本审脚本几次适配索引可选成员数、历史稿、函数末尾空行、默认mount及初始早高峰取值时中止，均留初稿／中止记录；改为按真实固定格式严格核后通过，未改变被验原件／数字／断言，未发生引擎运行。

本审归档／源码／JSON／整数核 **6939＋7＝6946项、0失败**；不是新引擎业务测试数，也不是采用执行者自审7281/0。证据：[说明](FT08-stage-d-d3a2-1d-life-independent-evidence-20261020/README.md)、[独立脚本](FT08-stage-d-d3a2-1d-life-independent-evidence-20261020/audit.py)、[结果](FT08-stage-d-d3a2-1d-life-independent-evidence-20261020/audit-results.json)、[补核](FT08-stage-d-d3a2-1d-life-independent-evidence-20261020/supplemental-checks.json)、[索引](FT08-stage-d-d3a2-1d-life-independent-evidence-20261020/index-recalculation.json)、[原始计数与观察器](FT08-stage-d-d3a2-1d-life-independent-evidence-20261020/raw-recalculation.json)、[保存副本](FT08-stage-d-d3a2-1d-life-independent-evidence-20261020/generation-recalculation.json)、[PNG解码与抽查](FT08-stage-d-d3a2-1d-life-independent-evidence-20261020/visual-notes.md)、[闭合记录](FT08-stage-d-d3a2-1d-life-independent-evidence-20261020/review-findings.json)。

**问题清单：P1／P2／P3新增确定问题均0；无必须返修／补跑项。** 保留上述覆盖限定：分源、进阶保留项静态支持、破产路径无非空蓝图正控、单进程真实锁、HALTED空queue、合成通知／按钮及截图范围。原budget_us=8000未改，驱动wall不作D3b或8ms同域性能证明；本审不重新开放或扩大READ／V021全集、D3b／D4、Stage D／FT-08／M2、native／真人／Windows范围。

**交接：LIFE限定通过，可交统筹复核。** 不自行验收关闭、合并、出包或放行后续阶段。

Standards：0项／最高无；Spec：0项／最高无。最坏情况结果：本限定范围通过。
