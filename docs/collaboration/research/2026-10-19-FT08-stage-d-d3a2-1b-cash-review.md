# FT-08 D3a2-1b CASH 定点独立复核

任务归档日2026-10-19；复核完成2026-10-20（北京时间）。

**结论：通过，限本批sources／CASH-Z／adapter／precision。问题清单：无；无本批必须返修或补跑项。** 14类真实非零来源、100次成功零tick命令与后续单次保存失败／retry、10000包适配压力、精度及分页的证据可接受。PUB-D、REC／LIFE／READ／V021全组、性能、Stage D／FT-08全量／M2不因本报告通过或关闭。

本审未参与实现、参考脚本制作或自查，沿code-review技能按Standards／Spec两轴复核。**未启动游戏、引擎、parser或runner，未读取用户／默认档内容**；Python仅对固定Git／既有归档重算哈希和整数，不执行作者oracle或audit脚本。只新增本报告与自有研究证据，未改产品、测试、旧报告或被验证据，无commit／PR。精确后端模型／session本轮无可核字段，记未知。

## 1. 固定对象

| 对象 | 本审核实身份 |
| --- | --- |
| 交付 | `364fddcbecddcc14305d107f80ceaad9a46b59e9`；初读HEAD一致、tracked clean |
| 交付报告 | `product/energy-factory-formal-f1/docs/verification/FT08-Stage-D-D3a2-1b.md`，**14,093B／SHA256 `919deaadc43290f6aca31a3a0bc1ed34af4ba54da54bc239ba4719c681f0cea7`**；当前字节等于固定Git blob |
| 最终运行源 | `2ba17b17b0b65894070c3397817d7c63fd74612b` |
| 新runner | `tests/formal/ft08_d3a2_cash_runner.gd`，21,285B／`d3b86759ec0f19955455246a19cf2fc7add53c4d6bc9e9d0d15745be583f272a` |
| Python参考 | `tests/formal/ft08_cash_oracle.py`，1,523B／`60f681b37fc76a6d435f3a28a55d45a818c27320be653423d0d2117d737733d1` |
| 首轮源／产品基线 | 首源`ef5cdfb72eedda9ce23f25e5917489c9d2f359f1`；产品固定`5d028f5fbbbced786bfcbde5f0026e20ebd4cc79` |
| 判据 | [采用稿v0.2.1](2026-10-19-FT08-structure-outline-v0.2.1.md) §6.2／6.4、§13现金明细／分页；产品`FT08-Stage-D-D3a2-plan.md` §5；本次统筹限定范围 |

两run在产品`docs/verification/evidence/ft08/`：首轮`run-20261019T165922Z-d3a2-cash`、最终`run-20261019T170248Z-d3a2-cash-r2`。本审完整阅读349行runner、30行参考脚本、两行元数据修正diff，独立读取原世界／step／候选／侧车／支付／quote／receipt／事件／trace，并逐行复算10000包；没有采用作者audit PASS代替核对。

| job | 原始重数 | 实际证据层级 |
| --- | --- | --- |
| sources | **347/0** | 9个真实Session挂载，25份来源／完成／取消／拒绝／重放记录；14类均有真实非零事件 |
| zero | **328/0** | 同Session 100成功零tick命令＋真实到期保存失败＋一次retry |
| adapter | **20031/0** | 独立Obs 10000行适配包流；另有1座中性Session维持observer硬门 |
| precision | **1153/0** | 独立整数／合成平衡侧车及300包分页；另有1座中性Session |
| parse／final | PASS／PASS | parse为compile-only、runtime_checks=0，不并入业务计数 |

口径澄清：adapter的 **cases.json为37,685B、1份记录**，另有10000行包流；“37,685”不是用例数。

## Standards

**硬规范违规0，实质验证问题0，Fowler启发式列项0；最高严重度：无。**

- 产品源码／内容／资源／包及项目、导出配置相对5d零diff。从起点0a至交付只新增两份CASH测试及本批报告／证据；旧PUB测试、RecordingSession及旧证据未修改。两源各113份src/tests/content快照逐份对固定Git，合计**226份一致、无overlay**。
- 真实场景经Commands建造、World.validate、独立WorldStore.commit并释放种子writer后正常boot。`cash_mount:27–33`在实际时钟相等硬门后，冻结双钟经过12帧及零时间真实frame，要求ready／无hint／job／queue，再推进业务。没有直接写job、queue、累计值或伪造命令返回。
- 首轮347/1唯一失败是JSON小整数元数据的类型：`got=[140.0,140,5]`对`[140,140,5]`严格数组比较失败；实际买价／退款正确。`2ba17b17`仅在`:188,323`归一化R1参考价和分页ID为int，未把大金额串转float、改价格或削弱精度判据。原首轮result／stdout／final=false保留，后续三组首轮未跑不算失败。
- 作者归档自查v1曾对Godot回写的小整数除数使用Python浮点整除而AssertionError。`audit_cash_v1.py`与`artifact-audit-01-abort.json`在案；后续只归一化小整数除数，原引擎结果未改、未重跑。本审自行用Python整数复算，未调用该作者脚本。
- 四job实际argv含原sandbox守卫、独立verification-dir与log-file；归档默认目录before/after元数据逐对相等、contents_read=false，互斥前后clear，HOME canary读写均拒绝。这里只核归档保护，不访问默认目录，不声称系统调用全追踪。

## Spec

**未闭合项0；最高严重度：无。以下通过均按证据层级限定。**

### 14类真实来源及零增量对照

本审从before／after事件cursor重新提取新增项，与原added数组逐条一致；每条精确14个公开键、规范字符串amount、source／scope／device_id／nonce／单位及真实t区间均核实。每份世界的opening＋七scope闭桶＋open独立与当前币／RP相等，不把六场DTO重复展示的全局账再相加。下列是不同独立epoch的取证，不合成一条自然经营时间线。

| kind | 独立期望与原证据 |
| --- | --- |
| sale_income／research_gain | 原首步18000mE×50mC＝900000µC、6000mE×100＝600000µRP；online／F01，原step、世界余额与事件一致 |
| research_spend | T1-01真实成功，−120000000µRP／command／global，不扣C；重复拒绝无新事件 |
| upgrade／build／land | G1#1 L0→L1费用−288000000µC；新C1#9 −50000000µC；F01-E1 −492000000µC，真实土地权益增加；重复购地零增量 |
| field_enable | 真资格启用F02，−2000000000µC归F02，非global；重复拒绝零增量 |
| repair_normal | 正常耗尽手修paid_C45；另自动例有真实auto_repairs=[1]、first_aid=0，online记−45000000µC |
| repair_thermal | 热坏手修paid_C120、−120000000µC；独立取消不退款，真实完成不再付费 |
| aid_grant／aid_repair | 原probe eligible=true／id1／fee45，预测售电[0,0,0,0,0,900000]；45000000−10123456＝**34876544µC**补差，实际付−45000000µC，余额0，repair_normal保持0。真实完成不重付、不再补差 |
| layout_buy／layout_refund | 真实同笔布局卖C1#9／买R1，quote买140C／退5C，事件为−140000000与＋5000000µC两毛额，同nonce／同执行serial、不同cursor；receipt net_C=135、sold=[9]／bought=[10]，非同kind配对move |
| single_sale_refund | 真实S1#9单售＋30000000µC，有目标ID、nonce和实际receipt；不同时记layout_refund |

R1固定buildings.json为140C，计划示例100C属已披露示例错误；使用固定JSON不构成改价。来源`:90–228`全部走真实Session／Commands。两种布局取消、thermal取消、重复研究／启用／购地和两种可信重放原新增事件均为空；重放返回replayed=true，不再次入账。正常／热／自动／救助维修处理tick-start end_t后才完成，费种金额保持一次，不把完成当新付款。

### CASH-Z：100成功零tick、已发布费用留存及一次闭桶

`runner:232–268`与原100行逐一相符：build一次、upgrade一次、98次合法往返move，全部ok=true；每行T0／n0／publication1..100，真实保存seq1→101。不存在拒绝充数；open build=-50C、upgrade=-288C即时可见，逐行独立对账通过。

life_ms=1000是合法显式seed，下一真实frame因正常到期触发保存；原write故障使HALTED。失败后world与已付世界完全相同、仍T0／n0／pub100，open_cash逐字保留；真实pending.t=1及valid在线侧车保留，未预记该tick或撤回之前费用。

清fault后真实retry一次：T1／n1／pub101／seq103，两笔费用仅闭入桶一次，open全部归零；原step实际售25200mE×50＝1260000µC。币＝起始币−338C＋1.26C＝**98643260000µC**。seq高水位与publication、经营秒数分开；这里只验证单个write故障留费分支，不代验V021的W/R/N/D／十二次矩阵。

### Adapter：10000合法余额量级包与精确毛额

`runner:272–300`使用**独立CashObs**，两World余额0／2000000000000000000µC均在2^62内；真实中性Session不是10000包的业务owner。每包走原_packet→accept，未写累计总数、未伪造Session命令或自然经营。

本审逐行核10000份输入：i／event serial／publication连续1..10000，金额始终规范字符串，正负交替、opening→closing精确相接、valid=true。独立Python整数重算5000正包与5000负包：sale_income＝**10²²**，build＝**−10²²**，净0；T0／n0／无gap。固定7×14槽及毛额未被明细裁剪丢失。

adapter的256明细上限由原断言及状态路径核实，归档返回的最近64条身份实际为10000..9937；不虚称另存了adapter全部256条。下节precision另完整保留并独立重数256条四页。31.55MB左右的adapter result是测试断言细节，不是产品单DTO／活JSON大小，也不证明运行预算或内存超限／达标。

### Precision：int64外、64十进制有效位、分页及overflow

- Python整数独立重算**10组加法、15组向零截断除法**，与归档oracle和每条实际got一致；包括±int64外、相消、正负64十进制有效位边界，第65位结果拒绝。这里的“64位”指十进制有效数字，区别于int64。13项非规范／非字符串输入拒绝原断言及源码相符，未把大值交经营Dec.parse。
- 300个小额包后，四页各64条；本审逐条核事件键、单位、序号、金额正负及cursor，实际身份严格**300..45**、256条唯一无缺漏，前三页next_cursor为最后一条，第四页null。limit1/64和非法0/65/bool/字符串/null、坏cursor、已淘汰与旧epoch拒绝的原断言完整，未把环外cursor静默续新段。
- 毛额保留＋150000000／−150000000µC，与300包全量相符，不按剩余256条重算总账。
- 另一个**合成平衡侧车**先累加两类±(10^64−1)，净World余额0，再加±1触发65位累加：真实accept将统计置OBS_OVERFLOW／gap、从可信余额重建段。该案没有把64位金额写入受限World，不能称合法真实交易；4个非法scope／kind／amount包在_packet即valid=false，未作为完整统计接纳。

## 2. 完整性、身份与交接

新两索引**57＋123＝180项全量重算通过**；此前37run的3634成员及索引身份与本审上一轮保留值一致，合计**39run／3814成员**通过大小、SHA256、唯一路径及越界检查。首轮347/1／final=false、作者audit v1失败和所有旧证据未改写。四job逐断言计数与stdout／封套一致；compile-only不混入业务计数。

最终**12个required mounts**均绑定真实Session基类、健康且缺exit／溢出最终硬门PASS。JSONL与mount原数组逐条一致，**256行entry/exit＝128对**（sources54行、zero202行、两个适配job0行），嵌套单售／布局归属及100 submit＋1 retry均保留；适配包没有伪造业务trace。动态观察到8种方法，不称十方法全覆盖。继承FT07 runner/input标签按实际cash argv限定；无本批原生／真人／新键盘／截图主张。

本审归档／DTO／逐包／整数复算**54296项、0失败**，这是对已归档事实的核对，不是新引擎测试，也不扩大预算／性能结论。自有证据：[说明](FT08-stage-d-d3a2-1b-cash-independent-evidence-20261019/README.md)、[脚本](FT08-stage-d-d3a2-1b-cash-independent-evidence-20261019/audit.py)、[检查结果](FT08-stage-d-d3a2-1b-cash-independent-evidence-20261019/audit-results.json)、[索引重算](FT08-stage-d-d3a2-1b-cash-independent-evidence-20261019/index-recalculation.json)、[原始数值复算](FT08-stage-d-d3a2-1b-cash-independent-evidence-20261019/raw-recalculation.json)、[元数据修正diff](FT08-stage-d-d3a2-1b-cash-independent-evidence-20261019/metadata-normalization.diff)。

**交接：CASH本子批限定通过，无残留，可交统筹终核。** 本审不自行关闭、合并或放行后续阶段；PUB-D及既有探针注记、REC／LIFE／READ／V021全组、D3b／D4及Stage D／FT-08全量／M2保持原边界。Standards 0项／最严重无；Spec 0项／最严重无。
