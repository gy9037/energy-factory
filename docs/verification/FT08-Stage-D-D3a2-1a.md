# FT-08 Stage D／D3a2-1a PUB（限定交 review；PUB-D 待验）

开发-Codex（临时执行者）；登记GPT-6.1-Sol xhigh／session `term_0facade5-de10-4e10-928c-00c1d2e35a05`，运行时档位无独立核实字段。起点 `8d6150aa9d05f2c97334fc305c38f24922a217e4`，产品基线 `5d028f5fbbbced786bfcbde5f0026e20ebd4cc79`。前置IR-D3a1-01回核通过：研究根 `research/2026-10-19-FT08-stage-d-d3a1-ir01-recheck.md` 8,941B／`d98156fe031b32214325112b255a614756ad4a8d4247d7f7a1789eb7a5df43d5`。范围按D3a2 plan §4与统筹本次PUB派工，不关闭其他组。

首提交固定新runner `ft08_d3a2_pub_runner.gd`，四个串行job：pubn／pubg／pubs／readers。此提交时尚未编译／运行；失败将以新run保留，不改旧证据。pubn锁定2000C/RP0种子、真实首步／T1建C1／同值priority拒绝／第二步，核n1/n2、售电900000/1800000µC、建造-50000000µC、余额/RP；派生hold跨两个实际帧。pubg只用原fail_core hook核真实业务继续、缺[0,1)、可信余额开段／不补旧钱。pubs先真实预热一步，保留已完成DTO，再连续真实发布替换单源并解hold核最新版本，和T0正常链分别记账。

两个只测试端透明探针：Observations probe在T0无历史时逐项复制原实例所有脚本属性，保留原epoch及同一projection对象，DTO恒等后才替换Session.observations；capture_step／capture_command／accept严格一次super，原packet原样返回，仅读记录前后真实核心与业务时间／原报告位置。Main probe沿用真实Session工厂、真实RecordingSession十方法观察器；_command_results／_process严格一次super，在真实主控take前后仅peek通知及双读DTO，不调用take、不改经营。探针日志设128/32上限并硬失败，测试证据保留的历史不称产品内存预算。若编译或透明性断言不成立，保留失败先定位，不改产品。

双读结果卡采用合法晚期破机／零币夹具触发真实多帧S1 online probe，真实主场景priority命令QUEUED，自然出队、独立queue root＋accepted_root_id，主控唯一take；两并存DTO读者在take前后仅读。后续真实6秒长帧触发完整恢复episode，主控接收并打开真实恢复结果卡，关闭只影响呈现。此处仅补PUB通知不丢，不代验REC长恢复或CASH/LIFE全集。

**PUB-D端点缺口／NOT RUN：** 产品只有`fail_core_for_test`和Projection `hold_for_test`。hold只证明派生滞后，不能证明派生封存／查询失败；无独立透明失败端点或可达的受控派生错误处理入口。本批不伪造completeness、不以脚本崩溃或清空source冒充产品错误处理，也不把PUB-S改名为PUB-D。已先报统筹，等待定点处置；产品预期零diff，未授权扩大产品seam。

新run使用固定commit、无overlay、实际App／原守卫／HOME边界／默认档元数据／EF-P5-TEST互斥；先parse再按四job串行，异常停并保留。仅本PUB子批，**不跑CASH／REC／LIFE／READ／V021／D3b／D4，不宣布Stage D／FT-08／M2通过**；无出包／PR／push／合并。完成交review，PUB-D仍明确未验。

## 首轮执行／测试元数据枚举修正

固定首源 `54170fd53c32ced82cd5bf1feb97e95a2eeb35cc`，`run-20261019T162954Z-d3a2-pub`：prepare／parse PASS，PUB-N79/0、PUB-G54/0；PUB-S99/3 FAIL。三失败均是属性枚举误把Godot编辑器类别标题`information_projection.gd`当第四个状态属性；原结果明确 got=[该标题,source,selected_cache,hold_for_test]。旧DTO保留／跨帧／单source替换／最终最新版本等其余判据通过，但本轮job和final仍FAIL，readers NOT RUN。

只按原引擎`PROPERTY_USAGE_CATEGORY`过滤非状态标题，保留实际状态字段集合必须恰为source／selected_cache／hold_for_test的断言。透明adopt同样过滤类别元数据，不再把`observations.gd`标题当成员复制；其余原状态全部逐项恒等。产品／观察器／经营判据不变，修正后固定新源／新run；失败原件不改写。

r2固定源 `3c02dadfa81f284b6fcde99d3d86422e10c2520d`，`run-20261019T163327Z-d3a2-pub-r2`：PUB-N79/0、G54/0、S99/0；readers37/2 FAIL，final FAIL。readers在首个多帧job硬前置失败：T0、job空、无trace／排队，尚未进入双读通知验例。只补仅读双钟／调度进度及失败边界入cases，另固定新源单跑readers定位；不降低必须真实多帧／真实QUEUED判据，也不将N/G/S扩大成readers通过。

诊断源 `8e055260241732e2f68a79c3dd1ac4912dc10254`／`run-20261019T163807Z-pub-readers-diag`：parse PASS，readers39/2、final FAIL。原cases明确测试mono=0→1000000，而Session mono约4245800→4247880、acc仅约150535→153713µs，没有获得一秒经营信用。根因是测试 `_add_main` 单行`fm.input.clock=func(): return now_ms; fm.session_hook=pin_clocks`使后段赋值落入lambda内且在return后不可达。**旧三组PASS只保留其实际结果，不能用作已受控双钟的交付证明**；此前“所有时钟start前绑定”在这些轮次未落实，登记为验证基建问题，非产品缺陷。

定点修正仅拆开测试赋值行，boot后新增两实际Callable返回值与测试双钟精确相等硬前置。保留原多帧／真实队列／经营整数判据；新固定源重跑四组，不改产品、旧结果或观察器。

r3固定源 `64bcbe80bc6cecad1fa9deacc306c3a2731dba1c`／`run-20261019T164020Z-d3a2-pub-r3`：parse PASS，PUB-N80/0、G51/0、S96/0；readers65/4 FAIL、final FAIL。读者例实际接纳了priority→sale、queue_id1，但待执行前进入RECOVERING；Main probe原记录`before_main_take.commands[0].result`为`RECOVERING`拒绝，旧priority不变且queue root为空是拒绝未执行的实际结果。不是同值拒绝，也未被双读者抢take。Session._to在离开ONLINE时按合同拒绝队列；源码／冻结双钟支持启动focus/resume事件中断这个推断，但旧轮未记录完整平台事件链，不冒称已重现精确触发源。

只修readers启动时序：冻结双钟经过12个真实帧，让主控自然处理启动事件，再真实零时间frame；硬核T0／ready／无resume_hint／无job／无queue／无sample，才启动真实多帧作业。seed priority明确research，真实主控目标为sale，原自然drain／队列provenance／结果卡判据不变。新源仅跑readers，r3三组固定源证据独立引用，不笼统称同一个源下四组通过。

## 最终固定对象与已验证范围

以下是执行者运行与归档自检，非独立验收。产品仍固定5d028f5f，产品路径／五JSON／schema／价格／经营规则均零diff；旧runner／RecordingSession／旧报告和证据未改。四个job均经合法Commands夹具、World.validate、隔离WorldStore.commit释放种子锁后真实boot；显式2000C/RP0或晚期科技／零币／破机seed不冒称自然成长。

| job／实际证据 | 固定源 | 检查／失败 | 结论及边界 |
| --- | --- | --- | --- |
| [r3 pubn-01](evidence/ft08/run-20261019T164020Z-d3a2-pub-r3/pubn-01/result.json) | `64bcbe80bc6cecad1fa9deacc306c3a2731dba1c` | **80/0 PASS** | 受控双钟、首步／建C1／同值拒绝／第二步核心捕获与发布 |
| [r3 pubg-01](evidence/ft08/run-20261019T164020Z-d3a2-pub-r3/pubg-01/result.json) | 同上 | **51/0 PASS** | 原fail_core真实业务成功后gap／缺区间与新段余额，不把断档补零 |
| [r3 pubs-01](evidence/ft08/run-20261019T164020Z-d3a2-pub-r3/pubs-01/result.json) | 同上 | **96/0 PASS** | 连续真实发布只保单最新source／有界旧selected DTO；新ID/fid不挪用 |
| r3 readers-01／final | 同上 | **65/4 FAIL／final=false** | 原失败保留，前三job不因后续失败改写；不能称r3整轮PASS |
| [r4 readers-01](evidence/ft08/run-20261019T164436Z-pub-readers-r4/readers-01/result.json) | `517988e3ed8a517d1127146a136c1eb43024f437` | **94/0 PASS** | 启动时序修正后真实QUEUED、自然drain、同Session双读＋主控唯一take、真实短恢复卡 |
| r4 parse／final | 同上 | **PASS／PASS** | 仅readers配置；不包括未在r4重跑的N/G/S |
| PUB-D | 产品固定基线 | **NOT RUN** | 缺透明独立派生失败端点；不被hold／PUB-S或其他PASS代替 |

64bcbe80→517988e3测试差异仅readers启动前置、失败入证及说明；N/G/S依据r3固定源独立交付。不同轮check数量受新增硬门与实际changed回调次数影响，不以合计数量代替范围。各源／三个测试脚本字节与SHA、实际引擎与守卫、无overlay清单见各run `source-bindings.json`／`fixed-input.json`／argv。parse仅编译，不计经营功能通过。

### PUB-N：首步事实先捕获，不依赖后续存活的raw报告

T0 n0、pub0、无selected_actual。hold自首步前开启；真实frame发布T1后n1／pub1、sale=900000µC／research_gain=600000µRP、币2000900000µC。派生跨两个实际引擎帧仍无伪旧DTO、分项stale，核心账保留。T1真实建C1(9,9)费用50000000µC：仍n1，pub2、ckpt1、open build=-50000000、币1950900000µC；此时内部last_step确已清空。随后同值research优先真实拒绝PRIORITY_SAME，不增publication／账目。第二真实步到T2，n2／pub3、sale累计1800000µC、build仅一次并闭入window／open归零、币1951800000µC、RP1200000µRP；释放hold后逐座来源为sample_t1、valid。

原 `capture_accept_log` 严格12项：每次capture enter/exit→accept enter/exit，共online、command、online三次。首步capture_exit时Session.world仍T0，真实packet已含[0,1)及900000售电；accept后首步账已完整，才有build capture；命令清空last_step不丢旧事实，第二步覆盖原报告前后无延期回填。`changed_boundaries` 同步只读记录每个已发布边界，probe没有await、重入业务或返回替代值。测试证据保存原packet／step副本不属于产品待发布raw队列，也不据此声称性能达标。

### PUB-G：真实提交继续，断档显式保留

首步前只开原fail_core；真实经营仍到T1／2000.90C／0.60RP。成功发布才出现OBS_GAP缺[0,1)，segment1→2，n0、latest=null、事件空；新opening为真实可信2000900000µC／600000µRP，不发明900000收入条目。清hook后下一真实步到T2，当前新段n1、区间[1,2)、sale仅900000µC、币2001.80C／RP1.20；gap披露继续保留，最新逐座样本t1 valid。这不是整段统计无缺口的PASS，也没有把失败保存／retry分支算已验；后者仍留V021等后续范围。

### PUB-S：连续替换与旧完成DTO

与T0正常链分开：先真实预热T1，缓存G1的sample_t0／pub1／来源config1及life599000。hold后连续发布到T2、T3、T4，中间T2真实建C1；产品单sealed source.t依次1／2／3，旧selected_cache始终一份sample0，旧source版本和整个values保留且stale。每次跨至少两实际帧；不同ID／跨场不能借用这份旧DTO。真实脚本状态字段恰为source、selected_cache、hold_for_test（编辑器类别标题排除），未出现逐发布历史队列／第二张全量报告表。

释放后只用最新sealed t3／config2恢复valid；life596000（600000−4×1000）与旧599000不同，未拼接旧ID数组和当前活world数值。四个真实核心桶全在、sale3600000µC、build仅-50000000µC。本批只核对象／来源有界和正确性，**不是512KiB／16MiB／64MiB或CPU预算实测**，这些仍归D3b。

### 双读与真实主控结果卡

r4在同一真实Session中保留reader_a／reader_b两份只读DTO视图，查询前后核世界与命令／恢复通知数组不变；不是两个Session，也不称双窗口／真人操作。冻结双钟先经过12个真实帧及零时间frame，T0无业务样本，resume_hint=false；前后实际Session时钟与注入值逐项相等。之后1秒推进，真实S1在线probe跨帧，world仍T0；主场景真实`_on_priority`接纳priority research→sale，queue_id1、初始root1。

自然14个后续帧完成原作业并执行队列，worldT1、priority=sale。真实执行root2／origin=queue／queue_id1／accepted_root_id1，返回ok；Main probe在主控take之前记录两读者仍能看到完整pending成功返回，主控随后消费一次，真实notice为“（排队第1号）已改为售电优先”。读者没有take；队列和观察器未伪造。

再推进真实6秒长帧，走原Session恢复触发与batch保存，完整episode从T1到T7；主控接收一条真实job聚合：有效6秒、维修完成1次、金币净+1320000µC、RP0、未破产。两读者在主控take前看到同一完整episode，take后账仍可查、通知为空；online n0，无假尾60。真实恢复结果卡显示“有效补算6秒／+1.32C／维修1次”，关卡只改呈现，不清统计。

[`readers-01/screens/PUB-two-readers-real-recovery-card.png`](evidence/ft08/run-20261019T164436Z-pub-readers-r4/readers-01/screens/PUB-two-readers-real-recovery-card.png)：1280×720，SHA256 `c8a5c03301ce19d5c66568aaa1737f5920bac23e795d52c4586d62897effbd89`；执行者已目视该1张，主要结果文字可读、与原聚合一致。仅此真实主场景／SubViewport渲染和API calibration路径，无原生／真人输入或新键盘矩阵主张。基类result中的FT07 runner/input为继承元数据，以实际argv／本报告说明为准。

## 保护、完整性与未完成

五个run的原失败、结果、stdout/stderr、argv／guard／profile、固定源绑定和索引均分别保留；新源新run，不覆盖失败。每次引擎前后EF-P5-TEST/Godot/Energy互斥clear、进程结束，默认档只查元数据且前后一致、watched OS一致、HOME canary拒绝读写、源和只读输入未变，无未预期stderr／watchdog。旧时钟漏绑定影响验证夹具，**不改变HOME／默认目录隔离保护**，但其旧功能PASS不被冒充最终受控证据。

选定N/G/S＋r4 readers共4个required mount全部bound／真实Session基类bound／健康，缺exit／溢出／未绑定的原最终硬门完整保留；归档JSONL与每mount trace逐条一致，共12行（N4／G0／S2／readers6，含真实drain边界），不声称十方法全动态覆盖。两个测试探针没有溢出，不修改原观察器。`drivers/audit_pub.py`／`artifact-audit.json`为执行者仅读产物校验，核上述整数／来源／通知归属／图hash，不是独立复核或新引擎运行。

旧32个FT08 run的3186个索引成员及索引SHA前后完全一致，见prior-evidence-before/after。新五run另建SHA256SUMS；不整体入库git archive生成source、inputs／.godot缓存、隔离save/scratch或uid，移机重建入口见各README。旧D3a1、IR01及其他报告未改。

**本子批限定交review，PUB-D保留NOT RUN／待统筹定点处置。** 尚无独立派生封存／查询失败证明；不得据其他PASS关闭R02-PUB全部故障条款。本批未实施新产品seam、未自行验收或关闭任务。CASH／长恢复REC／LIFE／READ全组／V021／D3b／D4均未启动，Stage D／FT-08／M2未宣布通过；无M2包／PR／push／合并。协作上已逐次报告端点缺口／夹具问题、保留失败并固定源，未静默改判据。此为限定交付通知，无需回复；后续由统筹安排独立审查与PUB-D派工。
