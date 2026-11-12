# FT-08 Stage D／D3a2-1f V021-01：等待期只读计划

**v0.1／实施准备，未实施、未运行、未验收。** 2026-10-20（Asia/Shanghai）。开发-Codex（临时执行者）；登记 **GPT-6.1-Sol xhigh**／session **`term_0facade5-de10-4e10-928c-00c1d2e35a05`**，运行时档位无独立核实字段。读取基线 **`b3089cd004d83d0ce4f3f9b742afdfa1bd881a82`**，分支 `feature/formal-f1-foundation`，tracked clean；产品仍与 **`88eb781128dbb8a40ae64426c79bc59883eee646`** 相同。

本次授权只包括阅读 D3a2 plan §8、现有端点／旧证据，新增本文。**没有修改产品／测试／旧证据，没有创建 run、runner、driver、oracle，没有运行引擎／parser／游戏／系统跟踪器。** 文中的 job、探针、次数和数值均为后续执行计划／判据，不能记作实测 PASS。

READ 保留 IR-READ-01/P2：五个功能 job 分源4075/0、原 notify29/2、旧 final FAIL 与 R2 INCOMPLETE 不变。用户 IO A/B/C 尚待答复：**A 到即暂停本计划工作，按统筹另给的精确命令／时间窗／sudo边界转 IO；B 按新环境派工；C 也须由统筹续派实施，本文不自动授权 V021。** 不补测 IO，不申请权限，不启动 V021／D3b／D4，不出 M2 包。

绝对路径：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1/docs/verification/FT08-Stage-D-D3a2-1f-plan.md`。下文 P 为本 F1 产品根，R 为研究根 `P/../..`；源码行号均针对本次 b3089cd0 Git 对象。原 PROJECT／阶段页较早历史不覆盖本次 F1 任务／handoff 与统筹派工。

## 1. 判据、采用对象与身份

| 固定材料 | 本次只读核对的身份／用途 |
| --- | --- |
| [D3a2 plan](FT08-Stage-D-D3a2-plan.md) §8 | **26,502B／`ff363ecf77d85b1af799edfc528a9c065e4708ed31c3e58391ffa6f848c3b06e`**；W/R/N/D、T16自然保存、冻结侧车、12尝试及零间隙 |
| [V021-01增补 v0.2.1a](../../../../research/2026-10-19-FT08-v021a-v021-01-addendum.md) | **16,716B／`27cc3d9f0a8def94cc21686e6b5452ecb96a207322a86e40328278911d22db28`**；S0–S8 是保存失败子例的优先配方，替代父稿普通第二步保存失败前提 |
| [增补独立定点核](../../../../research/2026-10-19-FT08-v021a-v021-01-recheck.md) | **8,100B／`a1006f23aec7e51a1597b939dd897ad0493cc01aa22b1793e5c71d3368e281f9`**；通过仅指配方／静态可达性，未运行 |
| [v0.2.1采用记录及补记](../../../../decisions/2026-10-19-ft08-v021-adoption.md) | 本次现场 **5,908B／`f86d21f10a51eaf9813aca7bf71f95ee447363672e7c67bbf59beeabdf5520e7`**；已采用增补，不等于实现验收 |
| PM合同／技术稿 | `research/2026-10-19-FT08-structure-outline-v0.2.1.md`，80,940B／`eea2199b8b96ada6496c3d7eb53e1934199ba7e88d791d686f11b5316fb88084`；技术v0.1.2 78,668B／`4c15571b26272da8014933827bee5da4f499759fae19bc7089c4bcb59c500ef8`。不修改两份已固定稿，保存子例共同引用增补 |
| [READ交付](FT08-Stage-D-D3a2-1e.md) | **38,332B／`73be329b0b946c4de242c6875e73540a52f49e2914fd22731f718ab2dafe8b7a`**；仅承接保护／观察器及功能事实，不关闭动态IO缺口 |

READ 复核结论按统筹当前“保留 IR-READ-01/P2”承接。本次读到 `research/2026-10-20-FT08-stage-d-d3a2-1e-read-review.md` 的现场身份是 **17,247B／`690c8ea6900b5838d80ac930a526e687e328a1d4117cc4dcc6c563bc13efd68a`**，与 handoff 的17,235B／38c870ac…8834不同；这是只读发现的材料身份差异，**未改原件、未持有旧版字节、不猜测修改原因，也不把现场版冒充此前固定对象**。本 V021 计划不以该差异放行实施；如后续要绑定READ复核为执行输入，由统筹先确认固定身份。A/B/C 权限边界与P2保留不受此发现改变。

## 2. 旧证据可承接什么、还缺什么

本次读取了以下已有 result 的计数／身份及对应源码／报告，未执行旧 runner、oracle 或 audit；不重做已通过项，不改旧红绿原件。

| 已有原件 | 已证范围／本次读到的计数 | 不能替代 V021 的部分 |
| --- | --- | --- |
| [Stage A obs-03](evidence/ft08/run-20261019T084600Z-observation-a3/obs-03/result.json)；10,065B／`454dd9eabff4fddee6c59373afdf0caf8eb8e44076b1a0aee1be271bf1f4a763` | **74/0**；`ft08_observation_runner.gd:86–114` 的真实检查点、侧车serial、retry接纳及原有窗口基础 | 旧案 ckpt0→T15，使用 `_online_tick`，只少量 write/retry；没有 t1建C1→ckpt1→T16、三类11失败1成功或D负控；不能因测试名有V021就关闭增补 |
| [PUB-N r3](evidence/ft08/run-20261019T164020Z-d3a2-pub-r3/pubn-01/result.json)；389,076B／`ee11aba61cf58ded2ef50008da7c9256226cc573a8c9796a58dbb564e3aadf67` | **80/0**；真实frame首步、T1建C1、同值priority拒绝、第二步；核心捕获先于下一发布、建造费闭桶 | 第二步差值2−1=1不保存；不是故障命中／十二次提交证明；原r3 readers65/4及final FAIL仍保留 |
| [CASH-Z报告](FT08-Stage-D-D3a2-1b.md) | 100个真实成功零tick命令、当前桶费用、到期触发单次write失败／retry；限定已验，原sources347/1不变 | 其T1保存由正常到期触发，包含升级／move费用，不符本案全健康八台／固定50C建造／T16周期触发 |
| [REC tailw](evidence/ft08/run-20261019T183300Z-rec-five/tailw-01/result.json)／[tailr](evidence/ft08/run-20261019T183300Z-rec-five/tailr-01/result.json)／[tailn](evidence/ft08/run-20261019T183300Z-rec-five/tailn-01/result.json) | 各 **248/0**；真实T7201末批、原fault、11失败＋1成功、真实锁／seq；透明Store／Obs探针模式可借鉴 | 恢复批与本案online窗口不同；未含D，也非t1建造费与n15→n16；不能原样复用目标固定7201的Store spy |
| [LIFE交付](FT08-Stage-D-D3a2-1d.md)／[READ交付](FT08-Stage-D-D3a2-1e.md) | LIFE限定591/0、真实生命周期／失败新轮／重载；READ功能4075/0、真实双读、Main唯一take、原8000µs | 不重做LIFE；不能把其零credit摘要回退或新epoch重载等同本案同Session零间隙retry；READ动态IO仍未验 |

REC三份上述原result只读指纹：W 498,930B／`48a34bd89df1a1b8c437ffc5166d1a10dd465ebd02e9fafd559b9a067a18fa13`；R 498,870B／`d9471114c04b4ff427e633be3a98dc463f37c56c46c793ff0291d55473291a8f`；N 499,310B／`389edb55063c028c049ea31261f16d54bf3fd2d3fd537a71b4f0003932854886`。只用于界定旧范围，不将旧产品源498dcbbb当未来V021最终源；现产品已含后续REC修正88eb7811。

## 3. 当前真实路径和透明观察可用性

| 当前文件／行／函数 | 实际行为、计划取点与限制 |
| --- | --- |
| `session.gd:117` start；`ft08_life_runner.gd:18–30,99–111` 工厂／boot | 现有测试工厂可在原Main.boot调用Session.start前注入原wall/mono Callable。种子Store先正常close释放自己的锁，再原Session加载；T0真实frame后硬核ready／钟相等／无resume_hint／job／queue。不直接赋Session世界、ckpt或状态 |
| `session.gd:240–285` submit | 原Commands→World.validate→capture_command→_save；成功build才形成ckpt1和open build费用；PRIORITY_SAME在capture前拒绝，不消费serial／成功发布／保存 |
| `session.gd:861–894,922–943` online | 每秒双钟＋1000ms／1000000µs，由真实frame开始原OperatingStep；候选满足`t−ckpt_t>=15`才周期保存。读真实报告各事件空、income/RP/寿命／热；未完作业保持双钟继续frame，不调用 `_online_tick` 绕过调度 |
| `session.gd:620–652` _save/_save_checked | 验证通过才进Store；可重试失败保留旧world与pending，readonly失败是另一路，本案若命中就前置失败，不改断言迁就 |
| `world_store.gd:330–408` commit | 原实际文件／锁、seq_hw＋1、候选深复制换seq、写pending／读回／改名／验证目标；既有fault含W/R/N/D。可只在测试端继承Store，完整adopt原实例状态／同一writer token、逐属性相等后替换；每commit原参数、一次super、原返回，无重新open或伪造成功world |
| `session.gd:594–610` _published | Store已成功后才world切换→Obs.accept→清pending/侧车→last_saved_seq/ckpt更新。**Store return不是Session已发布完成时点**，不能在该peek要求world/ckpt已16 |
| `observations.gd:160–191,283–325` capture_step/accept | `_packet`捕获就增加内部event_serial，accept才增加publication／在线桶／明细。测试端原PubObs模式可完整adopt当前属性及同一projection，capture／accept各一次super；必须保留近期REC新增槽，不能照抄旧属性白名单漏状态 |
| `session.gd:654–681,712–770` retry/_resume/_recover | retry重存冻结候选，不重跑tick；成功后原_resume可短暂进入recovering，再按credit<1000直接ready。两钟固定且gap0时无C0／catchup／新模拟秒；不能因状态名短暂recovering就判有真实补算 |
| `observations.gd:80–105` begin/end_recovery | 当前内部episode_count可能为零credit检查分配尝试编号；无成功恢复批时end不新分段、不清在线窗，回退最近完整摘要。记录编号与状态路径，但不把内部编号＋1等同真实补算episode；硬门是无C0／job／恢复批、epoch/segment/n16与实际账不变 |
| `ft07_recording_session.gd:19–55,111–124` | 保持原RecordingSession直接继承真实Session，submit/retry透明entry/exit及case/event来源；不再派生一个改基类的Session探针，不弱化最后绑定／health／缺exit／4096溢出门。默认Session独立fresh根作同业务对照，明确标explicit_default |

`ft08_rec_store_probe.gd` 的目标是T7201／末批，`ft08_life_store_probe.gd`只控制write；它们可作透明性参考，**不能直接拿来声称已支持本案T16／四种故障**。若获实施授权，拟新增专用测试Store探针；产品已有fault足够，不需产品seam、公开setter、argv故障入口或公共DTO扩展。

提交／接纳边界用四点合证：①原Store super返回成功（可信目标已在盘、Session可能仍旧T15）；②原Obs.accept enter/exit（world已换T16、在线账仅加一次，ckpt可能尚在_published内部未更新）；③原Session.changed首次出现完整T16/ckpt16（状态可能处于零credit检查）；④retry返回后的ready。回调只读、同步、有界、不await、不发业务、不抢take；**不把中间peek误标为整个_published函数exit**。如这些原边界不足以满足独立复核，不擅加产品hook，先报具体缺口。

## 4. 四 job 切分和执行顺序（全部 NOT RUN）

拟新 `ft08_v021_runner.gd`／专用Store probe／独立整数oracle／专用driver，名称待实施时固定。**当前没有创建任何上述文件或run。** prepare／parse为协议步骤，不算业务job。获新派工后按 **write → readback → rename_absent → rename_done** 串行；首个原发失败、硬门失败、脚本错误、超时或互斥冲突即停，保留partial／旧FAIL，不继续依赖job。

| job／别名 | fresh lanes与前置 | 本job范围／计数 |
| --- | --- | --- |
| `write`／W | RecordingSession和默认Session各自fresh根，分别完整重走S0–S8 | 原write故障；每lane目标区间12 commit尝试：首次失败＋10次失败retry＋第11次retry成功。提交前后冻结与一次接纳 |
| `readback`／R | 与W完全分根、重新种子／boot／t1建造／T15 | 原读回故障，同样12／11／1；不拿W抵R |
| `rename_absent`／N | 与W/R分根、完整配方 | 原改名目标缺失故障，同样12／11／1；不能用done／other当absent |
| `rename_done`／D | 两个独立fresh根，完整S0–S5，然后T16设done | 本次目标commit仅1次且成功，非HALTED；再真实retry=NOTHING_TO_RETRY、无新commit／账／tick，不执行10次失败循环 |

每lane bootstrap种子commit与T1建造commit单列，**不计入12**。若仅这两次成功保存，预计seed seq1、s_build2，W/R/N目标seq3…14、最终14；D目标seq3。每lane必须以实际s_build为基准核验，不能用改seq/清目录凑数字。首次失败到成功区间三故障合计36目标尝试／33失败／3成功，D另1成功；默认lane另计，报告不混成一个Session或把默认对照重复算覆盖项。

Recording lane仅实际调用submit(build)、submit(priority同值拒绝)、retry；不声称十方法全部动态执行，不制造queue／nonce／L来增加数量。每个请求有独立事件标签，默认lane仍接受原最终mount健康门与完整业务对照。

## 5. 合法种子、真实S0–S8与独立整数期望

锚 **A=1700000000000ms**，仅F01启用／T1-00，参考八座L0按原reference-cases坐标，由原Commands构造；gen_on=true、heat0、life600000ms、无repair/auto/aid/破产/catchup。原八台成本1020C，**建链后额外设置2000C／RP0为明确测试种子**，不是自然新档剩余金额。World.validate／Codec实际校验、原Store真实commit、正常close，原Session start前注入双钟A/0；不写ckpt_t。与常用LIFE seed的RP1234567、当前真实墙钟不同，不能直接未经覆盖前置就复用。

每秒wall＋1000ms、mono＋1000000µs，原Session.frame推进；未完成作业保持两钟不动继续原frames。不得一次跳16秒、调用 `_to`／`_recover`／`_online_tick`、直接写hint/job/pending/summary、改SAVE_EVERY或强制停止经营。启动通知由原Main自然处理，冻结钟经过既有12帧＋原零时间frame；若仍有hint或真实恢复，不清标志掩盖，留前置失败。

| 点 | 真实请求／已发布状态 | t／ckpt／n | coins_uC／rp_uRP | 窗口与open |
| --- | --- | --- | --- | --- |
| S0 | 合法种子原保存后加载ready | 0／0／0 | 2000000000／0 | opening真实种子，明细／open空 |
| S1 | 真实在线[0,1) | 1／0／1 | 2000900000／600000 | sale900000、RP600000，open空 |
| S2 | `submit(build,[F01,C1,9,9,0])`实际成功 | 1／1／1 | 1950900000／600000 | open.build=-50000000；新ID9，格合法不改变原链 |
| S3 | `submit(priority,[F01,research])`实际拒绝 | 1／1／1 | 同S2 | PRIORITY_SAME，snapshot／commit/capture/发布数量不增 |
| S4 | 真实在线[1,2) | 2／1／2 | 1951800000／1200000 | build闭入在线窗，open清零 |
| S5 | 逐秒真实到T15 | 15／1／15 | 1963500000／9000000 | sale13500000、build-50000000、RP9000000；open全零 |
| S6 W/R/N | 只在此设置fault，真实[15,16)进入commit后失败 | 已发布15／1／15；pending16 | 旧1963500000／9000000；候选1964400000／9600000 | 旧发布桶／明细／opening／配置不变，pending packet完整冻结 |
| S7 W/R/N | 同fault实际retry10次均失败 | 同S6 | 同S6 | 无再次capture、无accept／重复收入 |
| S8 W/R/N | 清fault，第11次retry实际成功 | 16／16／16 | 1964400000／9600000 | sale14400000、build-50000000、RP9600000；open全零 |
| D | S5后T16 done实际成功 | 16／16／16 | 同S8 | 同S8，额外retry拒绝且所有账不增 |

独立oracle只读取固定JSON，以整数／Decimal计算：offset360、k0…15全在早高峰；G1 24E，科研6E×0.10，居民售18E×0.050C/E，每步900000µC／600000µRP。对j≥1：`coins=2000000000+j*900000-(50000000 if build已成功 else 0)`，`RP=j*600000`。所有已闭合及open中的有符号费用直接相加，不把50C费用回滚或重复扣；不能调用被验Obs.reconciles自证期望。

每步核原报告`t=j-1`、币/RP、phase、repaired/expired/auto_repairs空、first_aid0、bankrupt0、正常满冷却热0与G1寿命`600000-j*1000`；S6真实候选t16−ckpt1=15，并核实际Store入口＋1。若前置出现到期／修复／救助／额外保存／队列，立即失败，不改期望。F01及global_n=已提交在线秒数，其他未启用场n0但根全局区间正确；n不等于commit次数、publication或seq。

两读者在S5、每次失败、S8各保留独立DTO/events；失败时旧DTO／旧值不被候选污染，成功后旧已返回容器仍原样，最新读到新版本。派生源/selected_actual记录已发布sample_t与config/rates/publication，失败不能提前显示T16；S8清fault后仅真实冻结packet发布，不从活world补造报告。本案不再人为注入core/seal/query失败或hold来混淆故障分层。

## 6. W/R/N/D故障矩阵、冻结与seq边界

| fault | 原分支实际作用／必须命中 | 文件事实预期／不可误判 |
| --- | --- | --- |
| W `{"write":true}` | Store打开pending并写半份字节，返回原注入写失败 | 自有pending可能存在且不能decode完整封套；不是目录完全没变化、也不是已提交world |
| R `{"readback":true}` | 原pending完整写入后，只在比较用读回缓冲中翻一位，返回字节不符 | 磁盘pending可能本身完整合法，不能要求它必损坏；目标json未成功提交。记录“故障缓冲”与“落盘原字节”分层 |
| N `{"rename":"absent"}` | 原改名返回ERR且目标不存在 | 完整pending保留、无新成功target，HALTED/pending冻结；不删失败物、不把pending算可信代 |
| D `{"rename":"done"}` | 原实际rename已完成，模拟返回ERR，原代码校验target hash=候选后成功 | 正确target存在，pending已移走，ok=true、ready、pending空、ckpt16；无失败循环。再retry确切NOTHING_TO_RETRY，不再commit |

故障字段只在测试端控制既有`store.fault`，不改产品返回。每次commit记录原fault／真实锁／token摘要／seq前后／输入world／原结果；不凭“曾设fault”推断命中，不用测试替身返回期待world。W/R/N各首次＋十次失败明确SAVE_FAILED、ro_reason空、同pending业务载荷、同 `_obs_pending` 完整值/hash/serial（含sealed结果）；**Store输入副本依法换seq／封套hash，Session冻结pending不应跟着换业务内容。** 失败期间last_saved_seq=s_build，seq_hw=s_build+1…+11；成功为+12。

特别区分捕获与发布：`Observations._packet:161`在S6捕获就增加内部event_serial，因此不能要求S6所有Obs私有成员与S5逐字相同。应要求**已发布DTO的窗口/金额/事件/版本保持**，候选packet serial在S6形成后S7保持，S8只accept原packet、不重新capture。publication_id在无其他发布时S5为16、失败保持16、S8为17；内部捕获serial可提前为17。query_us/selected_cache等合法只读缓存不当业务增量；核心账和真实events必须冻结。

对照按每lane完整world／候选业务／返回原因／期望分类逐项核，world不排除业务字段；随机epoch、cursor标识、实例ID、锁token与时间测量列为独立身份，不以删除整个DTO／receipt代替比较。若有必须追加白名单的实际差异先列字段及原因，不能像旧IR-D2-01那样声称除epoch外全等而实际另删关键字段。

## 7. 零间隙恢复边界与一次接纳证明

从S6推进后固定 **wall=A+16000／mono=16000000**，整个11失败→成功期间不再前移。候选anchor同wall，成功后原 `_resume→_recover` 真实gap0／catchup=null。必须同时记录：

1. **可信保存边界**：Store实际返回ok及target封套hash/seq，Session尚旧态的peek如实标注。
2. **一次接纳**：原accept enter/exit与S6 packet相同，pub16→17、n15→16、钱/RP只加一步；重试阶段原OperatingStep begin/advance／capture_step计数不再增。使用既有透明Step/Obs观察模式，不替换模型结果。
3. **完整发布与返回**：原changed首次完整T16/ckpt16，以及retry返回ready后，world/币RP/epoch/segment/n16一致、open0；没有C0 commit／catchup／batch／额外step／实际恢复通知。不能只查返回ready遗漏中间半发布，也不能把accept内部尚未更新ckpt的瞬间错判失败。
4. **零credit与实际恢复分开**：原状态可能短暂recovering，内部episode_count可能增加；这不是§6.3“有真实补算”的episode。单列内部尝试编号／真实committed标志，硬核segment不重开、线上n16不被清空、公共summary不伪造恢复秒。若出现真实C0或无成功批却清n16，留偏差先报，不手动清hint／改summary／删断言。
5. **读者及呈现**：双读／切到运营页（如取图）只查发布事实，不take、不触发新业务；原Main仍唯一消费。卡/页关闭不能清账；本案没有真实恢复完成通知，不为了打开恢复卡手填通知。与新Session重载后新epoch n0分开，后者不纳本批。

原Main启动／焦点通知可能请求恢复，必须记录真实来源；不可屏蔽通知制造虚假全在线。如果影响固定前置就保留FAIL，以具体时序说明后再获有界修法，不把V021变成READ通知重跑。

## 8. 拟实施文件、预算与证据

**获授权后才创建：** 新V021 runner、测试端Store/Obs观察、独立Python oracle及新run驱动。优先复用现有Main工厂／原RecordingSession／launch_guard，**不改旧runner／观察器原硬门来消错**。Store/Obs/OperatingStep透明adopt必须验证全部原属性、同一真实Store锁与projection缓存、一次super／原参原返回、无溢出；如需产品seam、修改Session/Store/Codec/公开DTO或扩大合同，先停报。

预算为既有 **`budget_us=8000`**，不改0／不提高，也不追加第二个8ms。每job外层沿用180s watchdog候选；每实际step拟5s或512pumps先到即止、retry不前移模拟钟；超时如实未全测而非自动抬限。四job各两lane、每lane16个真实在线步／一次建造／一次同值拒绝，W/R/N各11次真实retry（10失败＋1成功）；D一次NOTHING_TO_RETRY。每laneStore日志上限32、Obs边界128、step明细16，超限硬失败；三fault日志每lane13次Store入口（build1＋目标12）在预算内，seed保存另列。记录wall／pump量用于复核过程，不当D3b性能结论。

证据拟包括以下自包含文件；当前均未创建：

| 原件 | 必须能复核的内容 |
| --- | --- |
| 固定输入／README／manifest | 实际新源SHA、三份采用材料／五JSON／runner/oracle/driver/hash，产品零diff与无overlay；只跑四job；parse仅编译，不计业务checks |
| seed/boot/锁／步骤流 | A/0 start前注入、合法参考链／显式2000C种子、实际World.validate/Codec／种子commit和正常释放锁，T0ready硬门；S0–S8逐步时钟／报告／t/ckpt/币RP/n/分类/open |
| trigger／commit-attempts | 候选16−ckpt1=15、原报告空事件、实际Store入口；W/R/N12／11／1，D1成功；fault命中、seq／s_build／last_saved_seq、真实锁/token摘要／文件返回，不把seed/build算入目标区间 |
| frozen／accept／changed／return | 旧已发布DTO、pending／侧车全部与hash/serial、Store前后、accept原记录、changed与retry返回；不混event_serial与publication，不把Store-return叫Session已完成发布 |
| 双读／对照／trace | 两读者前后DTO/events、完整world默认对照及身份字段名单，真实submit/retry的case/event entry/exit；原全mount绑定health／缺exit／overflow硬门 |
| 自有保存副本／失败物 | 关键generation和每次pending的原字节／大小／hash／可decode分类；只自有验证根，pending不充可信档；正常退出后自己的锁释放，不删用户/外部锁 |
| 保护／索引／报告 | 每次launch前后EF-P5-TEST/Godot/Energy互斥、原guard及真实App/argv/hash、HOME边界、默认目录仅metadata／canary、stdout/stderr/退出/final、所有FAIL和NOT RUN、SHA256SUMS；独立读者可按README精确重建 |

不在查询区间写证据；诊断快照／自有保存hash读取／Store的真实保存IO按用途记账，**不借本V021声称READ Q/U/C动态零IO**。测试持有的原DTO、流和JSON不是产品堆预算；不由日志大小判断512KiB DTO／16MiB JSON／64MiB堆，不跑1000次导航／A/B/C／FT04新增成本，不宣称8ms或预算达标。

## 9. 不覆盖项、风险出口和当前停点

- 本批仅V021-01保存子配方：不重做PUB/GAP／派生失败、CASH14来源／10000包、REC3600/7201、LIFE、READ五功能或动态IO。旧FAIL、READ IR-READ-01/P2与M2不可交付边界保留。
- 不扩rename-other、真实满盘／只读权限／链接／崩溃、电源丢失、跨PID重新加载、Windows／native／真人；逻辑fault不冒充这些OS实故障。D是已完成提交的成功负控，不是第4种失败。
- 不改产品／五JSON/schema／价格／经营规则／保存模型／公共DTO，不出M2、PR／push／合并；产品原有保存IO不等于查询IO。
- 若出现额外commit、真实恢复／通知、只读或无锁、fault未命中、snapshot/trace观测失联、跨源身份不一致，先保留真实结果及未运行后续，报具体根因；不赋ckpt/state/queue／降budget／改期望凑通过。
- 实施须统筹后续明确派工，执行者交review，独立读取源码／证据后由既定验收链裁定，不自行关闭V021／Stage D／FT-08／M2。IO用户A方案优先级高于本计划；无答复不当作许可。

**本次停点：只读盘点完成，仅新增本文；所有V021 job与运行验证均NOT RUN。** 当前没有PR／运行提交或新证据目录，文档归档commit完成后另向统筹回报SHA／字节hash，随后继续待命。本次是计划交付通知，无需用户重答已定合同或提前批准实施。
