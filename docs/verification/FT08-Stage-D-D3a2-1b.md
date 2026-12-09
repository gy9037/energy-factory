# FT-08 Stage D／D3a2-1b CASH（交 review，未验收）

开发-Codex（临时执行者）；登记GPT-6.1-Sol xhigh／session `term_0facade5-de10-4e10-928c-00c1d2e35a05`，运行时档位无独立核实字段。起点 `0a2a6b572ffce7a4ac767a72c4a77517c28ec64b`；产品基线 `5d028f5fbbbced786bfcbde5f0026e20ebd4cc79`。按本次统筹派工及D3a2 plan §5实施；PUB并行复核，不据本批覆盖PUB-D未验。

首提交固定新 `ft08_d3a2_cash_runner.gd` 与独立Python整数oracle，四个job：sources（14类真实Session／Commands／经营步来源，含实际付费／报价／收据／救助probe）、zero（100个真实成功零tick命令及下一实际保存失败保留／一次retry闭桶）、adapter（10000同t合法余额界内适配包）、precision（int64／规范64十进制位／65位拒绝／四页×64及256淘汰／受控overflow）。本提交时尚未编译／运行，不作为交付PASS。

计划示例勘误：`CASH layout_buy`提到R1售价100C，固定buildings.json实际R1 purchase_C=140。以已采用固定JSON为权威，真实quote核买R1−140C、卖备用C1＋5C两毛额，不能用净−135代替，不改任何价格／合同／五JSON；已在开工时报告。Oracle仅读JSON与Python整数，无产品代码导入。

层级分开：sources／zero是真实Session保存／经营序列；adapter是单独Obs._packet→accept输入10000包，两个合法世界余额0／2000000000000000000µC交替、正负毛额各10000000000000000000000，净额0、不伪造累计值／不造10000真实命令。precision的64位超界为独立整数／合成平衡故障侧车，不将64位金额塞进受限world称合法交易。适配job另有中性真实挂载保持原observer硬门，不把这座中性Session冒充适配包业务owner。

全部真实夹具经Commands／World.validate／隔离保存释放种子锁／正常boot；原session_factory与RecordingSession不改。启动后先冻结双钟经12帧，真实零时间frame及实际时钟相等／ready硬门，之后才推进业务。沿实际App／原启动守卫／HOME边界／默认档元数据／互斥纪律，固定commit新run，无overlay，先parse再四job串行；失败保留、不弱化判据，产品预期零diff。

仅CASH子批，不跑REC／LIFE／READ／V021全组／D3b／D4；CASH-Z单次故障留费不代验V021十二次矩阵。未宣布Stage D／FT-08／M2通过，不出包／PR／push／合并。完成交review，旧证据不改；独立审查／终验由统筹另派。

## 首轮失败与参考端点修正

首源 `ef5cdfb72eedda9ce23f25e5917489c9d2f359f1`，`run-20261019T165922Z-d3a2-cash`：prepare／parse PASS，sources **347/1 FAIL**，final FAIL；后续三job未跑。25份来源／完成／取消／重复记录包含全部14类真实非零事件。唯一失败got=[140.0,140,5]／want=[140,140,5]：Godot把JSON的普通数值元数据解成float，数组严格比较不等，实际quote买140／退5正确。

只对独立参考中小整数元数据R1价、分页ID显式int归一化；所有µC／µRP／大整数输入和期望仍用规范十进制字符串，不把金额转float或弱化精度判据。分页同一边界预先同步修正，未先跑失败再隐去。产品／原观察器／真实命令／14来源判据不变，固定新源新run；首轮原FAIL及保护记录完整保留。

## 最终固定运行与结果

固定测试源 **`2ba17b17b0b65894070c3397817d7c63fd74612b`**，无overlay；[最终run入口](evidence/ft08/run-20261019T170248Z-d3a2-cash-r2/README.md)。产品相对5d028f5f零diff；三份旧PUB测试／原RecordingSession／旧报告及证据均未修改。新runner及Python参考字节、SHA、引擎／守卫／完整argv／快照113份src/tests/content逐字绑定见source-bindings与fixed-input。

| 实际job | 检查／失败 | 本批已验证 | 不代表 |
| --- | --- | --- | --- |
| prepare／parse-cash-01 | PASS／PASS | 固定源、保护、compile-only | 编译不算业务检查 |
| sources-01 | **347/0 PASS** | 9个真实Session挂载、25份来源／完成／拒绝／取消／重放记录、14类均有非零事件 | 不把9个独立epoch的金额相加为一条经营时间线 |
| zero-01 | **328/0 PASS** | 100个真实成功零tick命令、真实后续保存失败保留费用、一次retry后闭桶一次 | 不代验V021的W/R/N/D十二次矩阵 |
| adapter-01 | **20,031/0 PASS** | 单独Obs的10000合法余额量级包、逐行原输入及serial／publication／前后账 | 不是10000个真实Session命令或自然经营 |
| precision-01 | **1,153/0 PASS** | 独立整数参考、int64外／64十进制位、分页／淘汰、受控overflow及非法适配输入 | 合成64位金额侧车不是合法World交易 |
| final | **PASS** | 四job＋parse齐备，源／只读输入／HOME／默认档保护一致 | 不代表Stage D／FT-08／M2验收通过 |

上述是执行者验证，非独立验收。各job按来源分列，不以总检查数关闭其他组。

## 14类真实来源与原始凭据

所有新事件均核**14个公开键**精确集合：epoch／segment_id／event_serial／publication_id／source／t_begin／t_end／kind／scope／device_id／nonce／amount／unit／cursor。kind的14类覆盖与DTO的14键为两道判据；金额始终规范字符串，C类为uC、RP类为uRP。普通命令无交易nonce时为null，独立出售有真实device_id与nonce；布局两毛额同serial、两个不同cursor，不拿事件条数当执行次数。

| kind | 本轮真实非零来源与独立期望 |
| --- | --- |
| sale_income／research_gain | 参考八台真实首步：18000mE×50mC＝900000µC；6000mE×100＝600000µRP，均online／F01；原step保留 |
| research_spend | 真实买T1-01，−120000000µRP，command／global，不扣C；重复拒绝无新增事件 |
| upgrade | G1 #1真实L0→L1、from_level0，−288000000µC，目标ID与前后设备均保留 |
| build | C1 #9真实新建，−50000000µC；此前预置夹具建造未计入这份新Session观测历史 |
| land | 真实buy_expansion F01-E1，−492000000µC，F01购买列表确有E1；重复不二扣。净41格为固定内容，不改地价／经营规则 |
| field_enable | 具备真实T2-00资格，enable_field F02，−2000000000µC归F02，非global；重复拒绝 |
| repair_normal | G1 L0正常耗尽手修实际paid_C45，command／F01／#1；独立自动例真实开启T2-01自动维护后实际auto_repairs=[1]，online只记−45000000µC、first_aid=0 |
| repair_thermal | G1 L0热坏手修实际paid_C120，−120000000µC；完成与独立取消例不退也不再收费 |
| aid_grant／aid_repair | 合法完整链耗尽G1，初始10123456µC，真实probe eligible=true、id1、fee_C45、预测售电序列[0,0,0,0,0,900000]；真实aid_device1／first_aid1，精确补34876544µC、支付−45000000µC、余额0。repair_normal=0，不双记；完成后不重付 |
| layout_buy／layout_refund | 真实通用布局卖备用C1 #9、买不同kind R1，同笔报价／nonce／qk／receipt：buy_C140／refund_C5，−140000000与＋5000000µC两毛额；非配对move、非净额替代；取消／可信重放无现金增量 |
| single_sale_refund | 独立S1 #9单售，＋30000000µC，有真实device_id9／nonce；不再记layout_refund；取消／可信重放不二记 |

每个cash_check保留before／after完整世界、公开DTO、原step、实际返回／报价／收据、new events与独立期望。手动／自动／救助修复完成均核原费用只一次；thermal-cancel单列，未用完成/取消推算退款。全局余额独立以opening＋七scope的window＋open现金/RP各加一次，**不将每场DTO中重复显示的全局桶再乘六**。维护费用按有符号字段相加；救助补差不是售电，升级费不由新等级反推。新首步位于固定早高峰，本批未另跑全日边界；D1 G1既有历史价证据不被重写或扩称本批新时段矩阵。

## CASH-Z：100次真实成功、未推进的当前秒

同一Session受控双钟、T0：真实build C1一次／upgrade G1一次／交替合法move C1 98次，**100个返回逐项ok=true**；没有PRIORITY_SAME或其他拒绝充数。每项记录cmd／args／完整返回／实际DTO，T始终0、n始终0，publication1..100；成功保存seq1→101。open build=-50000000µC、upgrade=-288000000µC即时可见，逐项独立对账。

夹具G1 life_ms=1000（合法显式seed），故下一真实frame的一步生产后正常到期，触发实际保存。只开原write故障：进入HALTED、pending.t1及真实完整侧车保留；已发布world仍T0、n0，open_cash与第100命令后逐字相同，不回滚先前成功费用。清故障后真实retry一次成功，T1／n1，费用各只闭入桶一次、open归零；本步L1实际售25200mE×50mC=1260000µC。最终币98643260000µC，等于起始币−338C＋1.26C；最终seq103，**seq高水位不是经营发布次数**。这是现金保留的单个故障分支，不关闭后续V021矩阵。

## CASH-A：10000合法适配包，分开于真实经营

单独CashObs实例，两个World.new_world合法世界只在coins_uC=0／2000000000000000000之间交替，固定T0、RP0；两状态均经过真实World.validate，金额在2^62内。每包走原_packet的分类／规范字符串／逐包opening→closing对账及真实accept，不写累计总数、不注入Session命令或模型结果。10000份原包流在`adapter-01/adapter-10000.jsonl`，每行i／serial／publication／kind／amount／opening／closing／valid，全部逐行保留。

独立Python重算5000正包与5000负包：sale_income=**10000000000000000000000**、build=**−10000000000000000000000**，毛额超过int64但净0且World余额一直合法。每次publication和event_serial各增一次、无gap／无桶；终局n0、T0、余额0。固定7×14分类槽、明细256／truncated=true，裁剪不丢毛额。此数字规模不是自然经营预算或64位十进制上限压力的替代证明。

该job的中性真实Session仅维持原启动／观察器硬门；10000包不属于它的trace，不能把中性挂载称10000业务交易。原result约31.55MB是**测试断言原包详情**，不是产品单DTO／活观测JSON大小；保留原字节，不裁剪原日志。本批不据测试日志量判断512KiB／16MiB／64MiB或CPU预算，D3b仍未跑。

## CASH-P：精度、分页与故障层级

- Python int独立参考核10组加法、15组截断除法，含int64正负边界外、正负抵消、64十进制有效位边界。第65位结果拒绝；负零／前导零／指数／小数／非字符串等13项非法输入拒绝，金额未经过float或原Dec.parse。
- 单独适配实例300份小额合法余额包，最新整条保留256；四个64条页的cursor身份严格为300..45，完全无重叠／缺条，末页next_cursor=null。规范limit1／64、非法0／65／bool／字符串／null、非法cursor、已淘汰cursor／旧epoch均按合同报错，不静默续新段。分类毛额＋150000000／−150000000µC保留，不随明细裁剪减少。
- 64位overflow为**另一个合成平衡侧车负控**：gross两类±(10^64−1)使净World余额仍0；再加±1触发65位累加，真实accept标gap／重建段。这些gross不称可由受限World产生的合法交易；从未把64位金额写进World。非法scope／kind／非字符串amount／负零等4包在_packet即valid=false，未冒称完整统计。

## 保护、完整性与交审

两run真实App、原FT02守卫、HOME边界／独立verification／日志保护；每次引擎前后EF-P5-TEST/Godot/Energy互斥clear、进程已结束。默认档仅元数据不读内容不写，default／watched OS一致；HOME canary拒读写、固定源／只读输入未变，无未预期stderr／watchdog。原脚本／driver／实际argv／引擎SHA／纹理MD5绑定和失败stdout均归档。驱动第二行继承PUB的“No CASH”注释属于旧文案；实际RUNNERS、D3a2_CASH_only、argv、scope-not-run和四job原件均明确本批CASH，**不改执行后驱动字节**以保wrapper SHA身份。README说明重建入口和范围。

选定四job共12个required mount，原RecordingSession及基类绑定／health／缺exit／溢出最终硬门全通过，JSONL与mount trace逐条一致，共256行entry/exit（sources54、zero202、两个适配job0）。100个submit＋一次retry真实记录；适配包没有伪造业务trace。source含真实嵌套单售/布局接口；未声称十方法全动态覆盖。原result继承FT07 runner/input元数据，实际以cash脚本／argv为准；本批API calibration，无原生／真人输入、新键盘或截图主张。

`drivers/audit_cash.py`／`artifact-audit.json`为执行者仅读归档核对：Python int独立重算七scope账、14非零类、100成功命令、10000行包和10^22毛额、256分页身份、12mount／256trace，以及源／保护。首版归档自检在Godot回写的普通除数元数据上误用Python浮点整除，产生AssertionError；保留`audit_cash_v1.py`及`artifact-audit-01-abort.json`后，只归一化该小整数除数，复核通过。未改原证据、未重跑引擎；这个失败是证据自检工具问题，不是产品或精度job失败。

首轮sources347/1／final=false原样保留，后续三job在首轮NOT RUN；r2是新源新run。旧37个FT08 run的3634个索引成员及索引SHA前后完全一致，见prior-evidence-before/after；含PUB五run及全部旧FAIL。新两run分别建SHA256SUMS，不把git archive生成source、inputs／.godot缓存、隔离save/scratch、uid整体入库；按README与固定源可重建。

**本CASH子批交review，执行者不自行验收／关闭任务。** REC／LIFE／READ／V021全组／D3b／D4均未启动；PUB-D保留原未验、PUB复核由统筹另行处理。Stage D／FT-08／M2未宣布通过，无M2包／PR／push／合并。协作上范围／固定源／失败及勘误已明确分列，未将测试工具失败移作产品缺陷或以数量关闭未验项。本次为限定交付通知，无需回复；下一步由统筹安排独立审查。
