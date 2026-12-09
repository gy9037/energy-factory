# FT-08 Stage D／D3a-2 只读准备：PUB／CASH／REC／LIFE／READ／V021-01

**实施准备，未实施／未运行／未验收。** 编写日期2026-10-20（Asia/Shanghai）。开发-Codex（Claude不可用期间临时接棒）；登记GPT-6.1-Sol xhigh／session `term_0facade5-de10-4e10-928c-00c1d2e35a05`（运行时档位无独立核实字段）。本轮读取基线 **2b37254a066f951a28f708510d70567609e5f693**，tracked clean；产品仍为 **5d028f5fbbbced786bfcbde5f0026e20ebd4cc79**。

本次只新增本文，不改产品／测试／旧证据，不启动引擎、parser或游戏，不创建新运行目录。**D3a1正在定点复核，只有复核通过并由统筹派工后才实施D3a2。** 本稿不将计划、端点建议或源码推断记为运行PASS，不启动D3b/D4，不宣布Stage D／FT-08／M2通过，不出包。

## 1. 判据与版本

- [合同v0.2.1](../../../../research/2026-10-19-FT08-structure-outline-v0.2.1.md)：80,940B／SHA256 `eea2199b8b96ada6496c3d7eb53e1934199ba7e88d791d686f11b5316fb88084`。重点§5.2/R02-PUB、§5.3、§6、§13.4、§14.1、V08-07/08/12/14。
- [V021-01增补](../../../../research/2026-10-19-FT08-v021a-v021-01-addendum.md)：16,716B／`27cc3d9f0a8def94cc21686e6b5452ecb96a207322a86e40328278911d22db28`。[采用补记](../../../../decisions/2026-10-19-ft08-v021-adoption.md)只核配方可达，不等于跑过。其T16保存子例优先于父稿普通第二步故障描述。
- [D3总准备稿](FT08-Stage-D-D3-plan.md)：26,154B／`cf53102f373ec1ca386ca36b454ea6af72a49ca19cd07740a4820b762e4bf565`。本稿细化D3a2，不更改D3a1／D3b或合同预算。
- [D3a1交付](FT08-Stage-D-D3a1.md)：10,230B／`7afb76f04f6f9171733ad293f68e7e36b325a6d2fa06ae6ee3a268d1df2ab0ab`，本次仍待独立复核；功能job及WIN临时大预算不替代下述故障／恢复或D3b性能证明。

上述字节/hash在本次只读核对；不修改固定稿。[任务](../../../../tasks/FT-08-information-pages.md)、Stage C限定终验和D-C03仍为范围依据。当前Session／Observations／Projection／WorldStore／formal_main／RecordingSession相对D1交付5d028f5f无diff，可按固定身份承接旧证据，但不能笼统称所有旧runner／源相同。

## 2. 既有证据与缺口

| 固定已有证据 | 能承接 | D3a2仍须补，不能用旧数量代替 |
| --- | --- | --- |
| Stage A：8343a72f，[obs-03原件](evidence/ft08/run-20261019T084600Z-observation-a3/obs-03/result.json)，74/0；原SHA `454dd9eabff4fddee6c59373afdf0caf8eb8e44076b1a0aee1be271bf1f4a763` | 初始零样本／启用零tick现金、0/1/59/60/61、双读取非消费／DTO改写隔离；hold旧实绩／core gap；256明细／64页／cursor；短3步恢复；一次真实检查点失败retry | 连续真实发布夹零tick命令、至少两实际帧派生滞后／仅派生故障／连续替换；14来源全账、100次真实零tick＋10000适配；3600/7201／末批11失败1成功；完整生命周期／真实readonly接管；采用T16 W/R/N/D。原检查点只在T15、一次失败retry，不等于V021全集 |
| QC r2：[qc-02](evidence/ft08/run-20261019T114313Z-e02-c2b-qc-r2/qc-02/result.json)，389/0，夹具87a7790b；原SHA `fac05daba6ef108fcf972e8f9499e34fdaaf7b7125c410e910fe1126523d9d73` | 真实probe多帧／queued／自然drain拒绝、默认Session对照、HALTED关闭冻结、observer最终门 | 原Q0合法NEEDS_RECONFIRM不改；H0未retry或接管。不能由四mount/389检查推导完整发布／故障／十方法动态通过 |
| D1：[G1原件](evidence/ft08/run-20261019T142019Z-d1-r6/g1-01/result.json)，373/0；原SHA `2c32dcbaf623d0910963041b601953c5311d1605c9c9c6f936cc6a69063bfdc0` | 发布T179／pending180分离，真实到期触发保存write失败；retry后恢复2步至182、online n0，下一步183 n1；原结果卡接入 | 非周期T16／三类11失败1成功，非3600/7201／末批冻结，也非双读者连续业务或全生命周期 |
| D2限定通过：740c7c7d，849/0＋93/0 | 单售分类／可信重放不重复、真实队列成功、关闭不发新业务根；原Q0/H0不变 | 仅对相关单售子项承接。按IR-D2-01限定默认对照为完整世界／执行边界＋返回摘要／收据＋九现金业务键，不称所有版本元数据一致 |
| D3a1交付：2b37254a，待复核；NET336/0、TECH744/0、WIN161/0等 | 真实frame窗口／启用场局部n、pause真零、单pump三步；研究真实global支出、热修后停机等原始样本 | 不把三步或单笔global事件充作R02-PUB／14分类／100零tick／恢复／生命周期。等待复核，不由本稿签收 |

QC原result为716,038B；与其queue-attribution等其他文件身份分开，未来硬预检以表列指纹及实际固定源为准。

本次只读重数上述74/0、389/0、373/0并核hash，不声称重做其游戏或全索引。原Stage A解析FAIL、QC364/1、旧matrix5016/1、D1失败轮、D2首崩溃、D3a1 NET333/3与各final=false持续原样保留。

## 3. 公共夹具、时钟及测试端点

真实业务夹具先按固定JSON／合法Commands建造、启用、研究前置处理，再World.validate／Codec／真实隔离commit，释放种子writer后正常Session.boot。测试资金／科技／坏机／热量seed明确标注，不冒充自然成长。所有时钟在start前注入；后续只按该案规程推进，不让测试墙钟耗时触发意外C0。不得赋`ckpt_t`／`_job_kind`／`_queue`／pending制造命中，也不替换Tick／预测结果。

| 现有端点／静态位置（固定本基线） | 拟用法／限制 |
| --- | --- |
| Session `_online_done`:922–945、`_published`:594–610；`_save`:620–638 | 区分普通内存发布与成功commit。同步记录实际业务发布边界及核心状态，才允许后续命令／tick覆盖源；不能只看最后余额／last_report |
| Observations `capture_step`:160、`capture_command`:187、`capture_layout`:209、`accept`:275 | 故障层分开；保存前已有完整packet，失败随`_obs_pending`冻结，成功才进已发布账。私有event_serial可在捕获时分配；检查已发布事件身份／publication不增，**不错误要求私有分配器在失败时回到原值**。retry沿原serial不另分 |
| `fail_core_for_test`:35；Projection `hold_for_test`:10 | 前者使真实捕获packet无效，适合受控core gap；后者保留同ID旧DTO或返回null，可测stale／等待，不能冒充仅派生错误或CPU切片预算 |
| Projection `publish`:47、`selected`:55 | 单最新sealed source与单selected_cache；可跨两实际帧保持旧DTO并继续核心发布。当前无独立“派生封存／查询失败”hook，需先提出只测试端可控失败端点；不能靠脚本异常停机／直接写unavailable字段凑通过 |
| Store `fault`:39、`commit`:330–409 | W/R/N/D均走真实代码。拟新增**测试专用透明Store spy**：commit只记录入口参数／seq／返回，严格一次`super.commit(w)`；不能返回伪结果／改变候选。故障注入控制器与只读spy记录分开 |
| Store spy接入可行性（待编译／运行证实） | Session无Store工厂。建议在ready、无job/queue/pending且世界等于可信检查点时，先关闭**自己**原Store释放锁，spy同根真实open并核同world／seq，才将Session.store指向它；不复制token／手改锁。录入前后world／epoch／ckpt／锁状态，接入阶段IO单列。UI仍用原RecordingSession，不引入破坏最终基类绑定的Session孙类；不可透明接入时先报端点缺口 |
| `take_command_results`:468、`take_recoveries`:947；formal_main `_process`:127／`_command_results`:162 | 页面／Obs／测试读者不take；主控仍唯一排空者。测试只读通知列表／主控结果卡，或用host测试观察器包裹一次super记录前后，不抢消费者 |
| Session `start`:117、`_to`:198、`retry`:654、`new_round`:686、`takeover`:980 | start会重建Observations／OperatingStep；测试故障对象或spy必须按实际生命周期重新绑定，不能以为start前注入owner仍在。takeover沿同一RecordingSession实例调用super.start，检查observer entry/exit仍完整，不修改observer原守卫 |

上述是实施建议，不是已验证的注入API或扩大产品修改许可。产品预期零diff；确需新产品seam／处理缺陷先携固定证据报统筹，不能在准备期落代码。

## 4. PUB：R02-PUB与双读结果卡

建议拆为PUB-N正常链、PUB-G核心gap、PUB-D仅派生失败、PUB-S连续替换，各独立根。

**PUB-N正常链**：参考八台、只需T1-00、全新G1/C1、research优先，余额专设2000C/RP0。实际frame首步[0,1)后n1、sale=900000µC、RP=600000µRP、币2000.90C；t1真实build C1(9,9)后仍n1、open build=-50000000µC、币1950.90C／ckpt1；同值priority=research为PRIORITY_SAME拒绝；再一步[1,2)后n2、sale累计1800000µC、build=-50000000µC、open空、币1951.80C／RP1.20。

严格T0案起点无历史selected_actual，以完整零样本页DTO／waiting作为可保留旧页；强制首步后的新派生至少跨两个**实际帧**滞后，期间继续首步／build／第二步核心发布。若要检验已有完整历史selected DTO的保留，另建真实预热一步的对照，明确其新起点n／T／余额，不回写T0或硬套上述2000C公式。逐次实际发布留核心账／原step、packetserial、world_t、config/rates、derived source_t/publication、frame_id；首步事实在命令清空last_step之前已接纳。只读changed探针不能await或改业务。记录首步raw报告后续确被覆盖／清空，不以“保留原报告所以测试没覆盖风险”替代。

**PUB-G**：首步前受控`fail_core_for_test`，真实world仍到T1／2000.90C／RP0.60；首次成功业务发布才标gap／缺失[0,1)，新segment opening取可信余额、n0，不能补一条900000“售电收入”。故障候选若尚未保存成功，旧已发布窗不能先清；此分支可与V021副本结合，但normal案与gap案不混记完整统计通过。清故障再真实步，逐段检查新可信账，不凭最后金额猜旧类。

**PUB-D**：只有派生封存／查询不可用，核心n／cash／publication照常完整，UI分项应标stale或unavailable并保自身来源；不得重置核心／重记钱。现有hold只能证明滞后。未来测试替身只能制造输入不可用／失败条件，**不可直接提供预期completeness来代产品错误处理**；无透明端点或实际暴露缺口时留FAIL/未验并报，不用脚本崩溃或把hold改名蒙混。

**PUB-S**：连续多个真实发布替换正在滞后的准备源，最多一最新源／共享准备态＋有界旧页DTO，不能累积raw报告／全局逐座表。新ID／fid不匹配时旧DTO不能移花接木；释放hold后来源只能是封存版本，不能拼旧id数组和新活world。

双读结果卡：同一Session两个并存只读订阅／保存视图＋真实主控卡，不是两个Session对照。可用测试标签展示两个DTO身份，同时真实信息页和结果卡工作；不新建业务owner／采样器，不占用take。至少真实一次queued结果与一次完整恢复episode分发，通知被主控读完后两读者再查仍保账；卡只关呈现不清统计。异步根按原queued/id／accepted_root_id归属；已有QC拒绝及D2成交可承接交易语义，新案只补多读者／通知不丢。

## 5. CASH：14来源、零tick与精度三层分账

每来源至少有一笔非零实际事件及原支付／收据／报告，拒绝／重复／取消另作零增量对照。采用独立小seed，不用“全科技已购”世界再要求研究一个已购节点成功。

| 规范kind（单位） | 实际来源夹具／独立期望边界 |
| --- | --- |
| sale_income（uC） | 参考首步18,000mE×50mC=900000；跨phase使用每步原价 |
| repair_normal（uC） | G1 L0正常耗尽手修真实支付45C；另T2-01合法开启自动正常维护，真实auto_repairs中的目标只记一次，不归下一秒 |
| repair_thermal（uC） | G1 L0热坏手动热修实际120C；完成／取消不退也不再扣 |
| aid_grant／aid_repair（uC） | 合法耗尽G1、可救助完整链、first_aid_used=0、余额10.123456C，实际eligible后补差34.876544C并支付45C，候选余额0。须实证probe/aid_device及原paid_C；不直接写aid事件，不再重复记repair_normal；修复完成无第二笔 |
| build／upgrade（uC） | 真实新建C1付50C、逐座G1 L0→1按288C；world/原from_level／paid数据留证，非当前等级反推 |
| land／field_enable（uC） | 通过真实资格后buy_expansion／enable_field；各自JSON eid/fid实际费用及净地，取消／重复无增量；启用F02费用2000C归F02，非global假账户 |
| layout_buy／layout_refund（uC） | 真实通用layout一笔卖备用C1（原价50→退5C）、买不同kind R1（100C），预查真实quote确为sell/buy而非同kind被配成move。同执行两毛额-100／+5C，不拿净-95代替；nonce／qk／receipt固定 |
| single_sale_refund（uC） | 独立S1单售退30C，只一条且有真实device_id/nonce；原layout_refund不双记；零退款坏G可承接D2另案 |
| research_gain／research_spend（uRP） | 参考首步600000；真实研究T1-01花120000000，scope=global，购买不扣C、不自动升级；重复不多记。D3a1原样本可按未变源影响承接 |

全局币/RP只以六场scope＋真正global各加一次；global不再存六场副本。维护净现金公共有符号式为`sale_income + repair_normal + repair_thermal + aid_repair`，援助补差／购置等分列；显示正数费用才用减法。检查CashEvent**14键**及规范source/scope/kind/amount/unit，不能混淆“14类”与“14键”；nonce无交易关联为null。窗口＋open＋opening独立对账，不只用余额差猜分类。

**CASH-Z（真实Session）**：受控双钟同T至少100个成功零tick命令，可交替合法move并穿插实际付费build/upgrade等，逐项确认ok，不拿PRIORITY_SAME等拒绝充成功数。n始终0、T不变、现金即时可见；之后一个真实frame推进并闭桶，仅n1；先前已发布open命令遇后续tick保存失败不得回滚。事务/费用/保存序列仍实际执行，不为速度伪造命令结果。

**CASH-A（适配压力）**：单独Obs适配层，同t输入10000个合法分类/金额发布包，独立整数期望。可用在World合法余额界内交替的正负同额包，分别累加收入／支出超int64、净余额仍合法；明确是适配压力，不是10000真实Session命令。每包对账前后余额和serial，只保固定7×14类／256明细，n0；不得手工写累计总数伪造接纳。实际经营序列与适配包不得混成一种“自然经营”结果。

**CASH-P（精度／分页）**：独立大整数参考核int64±边界、规范64十进制有效位及第65位拒绝，负零／前导零／非字符串非法。64位十进制范围是展示累计的边界，不能塞64位数进受2^62约束的world并称合法交易；10000个合法世界余额量级包也不自动达到10^64，须分层单元／受控overflow/gap案。成功普通包不得gap；故障/超界案不得宣称完整统计。

明细：跨过256后保留最新整条、truncated=true，limit=64及1/边界／非法bool、cursor逐页严格更早（同执行多类可同serial，需用各条cursor区分）；四个64页不可重叠／缺条，旧环外／旧epoch为CURSOR_EXPIRED，不静默续新段。裁剪不丢总类账，加载不能从L恢复现金。输入非法scope/kind/amount作为适配负例，输出unit按真实kind固定；不创造第二套公开输入／现金键。

## 6. REC：真实3600／7201、末批冻结与结果卡

两种合法seed分账：空／零流验证真实批边界和无假尾窗；有参考链的非零现金seed验证分类。后者G1寿命600秒、无额外维护时先按原JSON独立逐相位求前600步收入/RP，后续真实零仍模拟；如资金／策略触发维护、救助或破产须按实际前置另算／修seed，不把意外早停当完整7201。

1. 保存/boot正常后由原恢复触发（实际受控离线间隔／resume_hint）进入recovering，记录C0真实target／credit／trunc；不直接设状态／catchup。双钟固定目标后不随测试耗时增加。3600恰一批、7201应为3600＋3600＋1；按真实committed_t取点，不能用旧FT04的7200替换末尾1。
2. `_batch_run`每完成实际tick捕获入私有固定合计，逐tick报告不积压；批commit前窗口/summary只显示已提交边界。成功批才加ticks/field_ticks／现金，包含所有已启用场、只有一episode。
3. **末批故障注入必须在真实commit前**。建议透明Store spy仅对候选T7201／目标episode末批设置既有fault；或预算切片下取得可证明的T7200边界后外部设置，但不能假定changed回来一定能赶在同pump末批之前。注入器另标测试控制，spy记录不写业务世界；实际没命中则前置失败，不改target／ckpt补造。
4. W/R/N代表故障与各10次失败retry后成功按V08-12分案记录；末批首次失败＋10次retry失败＋清fault后一次成功的计数边界须明确。冻结期间已提交7200账保持，pending同末批1步／侧车同serial；成功仅加1，不重加前两批。retry保持输入wall/mono，避免额外C0；epoch不重开，episode不中途重建，结束才新在线segment n0/open空，下一在线真实步n1。
5. 保存进度／候选与已发布量分区；恢复不保尾60逐秒环、不按last_report均摊在线桶，不给cap外/预测/未模拟秒造账。最后一步可标source=recovery及sample_t=7200，不能称在线60秒。真实主控收原episode完整批通知并展示合计3600/7201，不只读末尾1步。

证据至少有clocks、C0/target、每批commit前后world/summary、原报告压缩实际计数与分类、末批pending/packet/seq、重试序列、结果卡实际text/完整通知批数、结束segment及下一在线步。不为“证明无尾环”把7201份全报告长期留在产品；测试按有界流式JSONL独立归档。长任务未跑完按实际标未全测；不把成本优化扩为本批产品改造，D3b另测性能。

## 7. LIFE与READ：真实状态、重建与不消费

| 分支 | 真实制造／操作 | 必核不变量与端点风险 |
| --- | --- | --- |
| readonly→takeover | 同一自建验证根一个实际Store持锁，另Session真实start读为readonly；控制写者正常退出后仅对自己的已释放／陈旧测试锁调用takeover(args)再真实start | 起点只读不推进/不保存；接管新epoch／n0，从可信币/RP开账，不扫L。写者未退出不得抢锁；不删用户/外部进程锁。区分有可信readonly与无可信blocked，非锁只读reason不能接管 |
| bankrupt | 合法first_aid_used=1、耗尽无力恢复售电的seed，经真实OperatingStep判定；另可信破产档正常加载对照 | 仍读真实已发布账，不按墙钟添样本，拒新业务／合法L重放只读；破产停止不能被当计划目标全部恢复完成 |
| recovering／halted | 真实离线跨批／真实write等故障，不用`_to`替代 | progress/running候选不进可信summary；HALTED pending冻结，浏览不改候选／I／队列；普通拒绝保留原原因 |
| failed new_round→retry | 有旧窗和真实L的世界，实际new_round注入保存失败；再清fault实际retry | 失败不清旧epoch/桶/明细，pending_new_round保持；成功才重建新轮、清窗/明细一次，保留原业务L而非旧现金；新轮候选按retry时锚重建，不能套普通pending字节全同断言 |
| successful new_round | 独立ready或bankrupt确认真实命令，记录十入口trace | 新epoch，从新轮币RP开账，重置不是收入/费用；重复通知／重放旧L不多计。对应控制器／确认来源分明，不把仅打开确认当提交 |
| trusted reload／takeover | 独立新Session正常加载已提交档；迁入自身验证根，不读默认档 | 新epoch n0；两次加载不重建旧明细。与同Session零间隙retry维持n16完全分案；关闭Session可能正常存未检查点world，必须记录并从新可信档比较 |
| READ双视图／浏览 | 同Session两读者反复调用observation_view/cash_events，修改返回嵌套容器；真实切四页、筛选／选择／事件翻页，固定双钟 | world/pending/队列/I/L/核心窗/已发布身份不变；合法读缓存/计时环可变但不写经营。坏ID/fid/cursor/limit按公共原因，不强制coerce。页面查询不得发nonce/apply或抢take |

LIFE所涉retry/new_round/takeover必须有原RecordingSession动态entry/exit、case/event来源及最终health；takeover返回void就记录null／实际后态，不假造ok布尔。默认Session同业务对照按完整世界、实际收据、返回摘要及明确字段白名单比较，随机epoch/cursor分开；不沿IR-D2-01再声称“只排除epoch/cursor其余全等”。

READ无预测证据采用三部分：查询调用图静态排除IO／网络／Flow/Thermal/救助/1440入口；只测试端透明OperatingStep spy记录begin/advance/forecast等计数，必要时仅在ready且无job时接入、保留真实缓存；查询前后本验证目录文件／业务trace不变。**文件未变不证明没读文件，step计数不覆盖任意直接静态调用**；需要OS动态IO/网络零调用证明但未获可用观测通道时，明确测量缺口，不用元数据比较冒充系统调用审计或擅扩权限。不得修改查询实现来回避被测调用。

唯一take：主控 `_process` 调一次 `_command_results`及take_recoveries；读者不得预排空后再把副本塞回。记录真实生产通知列表大小／id／job、主控调用前后、实际notice/结果卡及两读者版本，已消费列表空不等于结果丢失。重复changed／关闭卡／切页不再接纳现金。不存在“唯一take意味着只许一个只读查询者”的限制。

## 8. V021-01：独立W/R/N/D配方与硬计数

严格按增补S0–S8，不复用总准备稿或旧runner的T15简称：A=1700000000000，启动前注入wall=A/mono0；参考八台／2000C/RP0／T1-00／正常G1、冷却充分、无repair/auto/aid/catchup。首步T1后实际建C1(9,9)50C形成ckpt1，同值priority拒绝；逐frame到T15，n15／币1963.50C／RP9，私有open全0；每步实际报告无额外保存事件。

| 点／变体 | 必须实际命中及保留的原值 |
| --- | --- |
| 保存触发 | 候选T16−ckpt1=15，真实报告repaired/expired/auto_repairs空、first_aid=0、bankrupt=0；实际Store.commit入口＋1，非仅fault开关存在 |
| W/R/N | write/readback/rename-absent各独立根从S0重走。S6首次失败＋S7十次retry失败＋清fault的S8第11次retry成功；**在这个失败→成功区间12次commit/11失败/1成功**，不把种子commit及T1建造commit算入12 |
| 失败发布边界 | 旧T15/ckpt1/n15／币1963500000µC/RP9000000µRP；冻结候选T16／币1964400000/RP9600000，packet同serial；已发布events/窗口不先加，也不回滚旧建造费 |
| seq／存盘 | 以建造成功seq=s_build，首次尝试s_build+1，十次失败后high-water=s_build+11，成功s_build+12。Store候选依法换seq/envelope，业务pending保持；last_saved_seq成功前仍s_build。失败pending真实保留，不要求磁盘完全无变化，不当可信档 |
| S8一次接纳 | T16=ckpt16，n16，sale14400000µC、build−50000000µC、RP9600000µRP、open空，币1964.40C。逐tick身份与published高水位仅多一次；不重跑tick、不重复分类／事件 |
| 双钟／零间隙 | S6起wall=A+16000、mono16000000固定。成功提交后_resume见gap0/catchup=null；无新C0／实际恢复job，不清在线n16、不新epoch。记录原子commit边界及retry返回ready两点，不能只查其一 |
| D成功负控 | rename-done实际目标字节等于候选即成功，T16/ckpt16/n16，非HALTED；只一次本次commit，没有11次失败；再次retry=NOTHING_TO_RETRY，无新增账。D不得混入失败次数 |

普通两步PUB-N的第二步不触发保存，另案保持；不能为凑异常改SAVE_EVERY／赋ckpt／新增每步保存。若额外到期／维修保存、双钟漂移／C0、未持锁等前置不符，就保留原FAIL并修合法夹具开新run，不能改本表期望。V021失败保存与故意core gap、仅派生失败分层判，不能互相抵证明。

## 9. 建议实施顺序、产物与风险出口

建议D3a1复核通过后：先提交新D3a2 runner/jobs及透明test spy，静态／编译核输入/基类/一次super与故障白名单；按 **PUB正常／滞后→CASH真实及适配→V021-W/R/N/D→REC跨批／末批故障→LIFE／READ／结果卡整合** 分job串行。仅派生失败端点先定点确认；缺端点不阻塞可独立完成的正常PUB/CASH等，但在交付矩阵明确该分支NOT RUN/未证，不宣布整组通过。任何产品修改需求先报，不直接加hook或改合同。

建议每新run自包含：源及五JSON／采用增补／已通过复核hash、夹具及验证、spy接入和实际锁信息、双钟输入、steps/packets/publications、commit-attempts/seq、core/derived/source身份、14分类独立账、cursor全页ID、真实queue/通知及主控消费前后、双读DTO及text、原request trace/全mount硬门、真实App/启动守卫/隔离/默认根元数据/canary/日志/进程、原失败索引与SHA256SUMS。数据压缩不删原金额／身份；不保用户路径/凭据或默认档内容。

风险出口：观察器4096每case上限与10000包分层；适配压力不走十方法trace冒充请求，100真实命令有独立有界case；REC长时/帧数与测试截图成本单列；测试持有DTO／日志不算产品无界缓存；expected来源只用原JSON和独立整数计算，不用Observations.reconciles等被验函数自证。缺exit／溢出／未绑定即NOT PASS，失败依赖立即停，历史原件不改。新源/新夹具新run；不把未执行写产品失败，不改旧final=false。

本稿仅只读准备完成；D3a1尚待复核，D3a2/D3b/D4均未启动。下一步由统筹核端点与范围后派工，执行者交review→独立链→统筹验收；不自行关闭Stage D／FT-08／M2，原生/真人/Windows仍归既定FT11/12。无产品／测试改动、无新运行／PR／push／合并。本次为准备文档完成通知，无需重答已定决策。
