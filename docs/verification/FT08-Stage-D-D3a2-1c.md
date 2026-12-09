# FT-08 Stage D／D3a2-1c REC（六job补交完毕／待独立复核）

开发-Codex（临时执行者），登记 GPT-6.1-Sol xhigh／session `term_0facade5-de10-4e10-928c-00c1d2e35a05`，运行时档位无独立核实字段。接受统筹 REC-only 派工，起点 `8c8485b39e3966b9a01123d63241037128317c37`、tracked clean；PUB-D并行独立复核，本批不改其报告／代码／旧run或结论。依据 [D3a2 plan §6](FT08-Stage-D-D3a2-plan.md)，26,502B／SHA256 `ff363ecf77d85b1af799edfc528a9c065e4708ed31c3e58391ffa6f848c3b06e`，及已采用v0.2.1的V08-12／恢复分账条款。

**当前补交：** PUB-D IR-PUBD-01已由独立回核通过，按统筹授权以最终产品 `498dcbbb`／测试源 `177f978b` 新run跑其余五job，**1068/0、final PASS**。zero3600沿用r2 **153/0**；六job为分源证据承接，合计1221/0，未冒称同源六job全跑。详见末节。下列初始计划／首轮／中断点为历史记录，原失败保留。

## 实施切分

| job | 真实路径／独立期望 |
| --- | --- |
| zero3600 | 合法空场seed／实际保存boot，固定双钟增加3600秒，由Session.frame长帧触发C0及一批3600；零分类但实际field_ticks=3600，不是无样本／提前结束 |
| zero7201 | 同样真实空场，C0 target7201，批3600＋3600＋1；每次成功commit后观测仅接纳相应实际秒数；末步source=recovery，不产生尾60在线窗 |
| cash7201 | 固定参考八台链，G1正常寿命600秒、C1足够散热、科研优先、自动维护关、起始2000C足以自行维修但本例不下维修命令；独立按固定JSON分相位累计前600个真实经营步，此后真实零仍完整模拟到7201。若实际出现额外维修／救助／破产则前置失败，不假称完整7201 |
| tailw | 零流合法seed，原Store write故障仅命中候选T7201末批；首次失败＋10次真实retry仍失败，再清故障一次成功；前7200已提交账不变，末批1步／侧车serial冻结，成功只加1 |
| tailr | 同上，原readback故障；独立fresh挂载，不复用tailw的world／锁／pending |
| tailn | 同上，原rename=absent故障；不混入rename=done负控，后者归V021全矩阵 |

每job独立合法seed／保存／boot、冻结双钟处理启动通知并核T0/ready/no-resume/job/queue，再推进指定真实间隔，不设catchup／job／状态，不用模型替身或伪造预测。原Session／Commands／OperatingStep／Codec／WorldStore／观测层与五JSON预期零diff；如发现必须改产品，先报。

新增runner／独立Python整数oracle；透明Store spy继承原Store、adopt现有完整状态／同一真实writer token，仅commit前按候选T选择既有fault、一次super、原参原返回，记录前后身份与结果，不提供成功world。观察器继承原Observations，capture_step及accept各一次super；逐tick原数值按固定零槽省略约定写流式JSONL，不在产品或测试内攒7201份全报告。新增测试spy不关闭／重开同目录写锁。

原Main仍唯一消费take_command_results／take_recoveries；批commit前后读取公开DTO及结果卡：恢复合计应是完整3600／7201，不只尾批1秒。一个C0 job可跨三个批次，完整通知是该job聚合，不把三次批commit误要求为三张结果卡。结束在线段n=0／global_n=0／open空，随后真实下一在线步n=1。

## 已读端点与故障边界

- `src/formal/session/session.gd:710–824`：_resume/_recover/_c0/_batch_run；BATCH=3600，原8ms预算。_obs_batch只在批成功提交后accept，C0只创建真实catchup不捕捉假tick。
- `session.gd:615–678`：_save／retry；Store返回后才发布内存，失败pending冻结，retry不重跑tick。双钟在重试全程固定为目标anchor，禁止额外C0掩盖末批计数。
- `src/formal/save/world_store.gd:330–408`：原write／readback／rename-absent逻辑。spy在实际commit前辨识T7201＋catchup=null的完整末批候选，不依赖changed回调能赶在下一批前。
- `src/formal/session/observations.gd:77–94,220–234,275–319`：一episode跨HALTED/retry保持、实际批合计／field_ticks、结束新在线段；仅封存末步逐座源，不保恢复尾60环。
- `src/formal/formal_main.gd:134–157`：真实Main收完整recovery records／合计卡；读者不得抢take。原RecordingSession最后health／trace／exit／overflow／绑定硬门沿用。

## Oracle、证据与预算

独立Python只读五JSON，用整数／精确十进制比例计算每真实秒相位、18E居民交付×当期价、6E科研×0.10、G1前600步寿命；不导入产品Flow／Tick／Observations。起始偏移360秒，前600步期望收入448200000µC／科研360000000µRP（实施时仍按实际JSON复算，不用报告常数代替输入）；无维护费用，之后零流。零流与非零链分账，不将零流证明冒充现金分类证明。

证据计划：真实C0输入/credit/trunc/target、逐tick流、每次commit尝试及真实锁／seq、core与candidate边界、末批pending/侧车serial、11失败＋1成功重试序列、双钟前后、原通知/结果卡正文及截图、结束段和下一在线步；源/runner/oracle/driver/原guard/argv/hash、HOME拒读写canary／默认档仅metadata、互斥与退出、所有原FAIL与新run索引。失败即停，未执行不得写失败。

原`budget_us=8000`不提高；每job watchdog候选180秒，runner内按真实耗时／泵数有界，超过则如实未全测并保留partial流，不自动改预算凑PASS。每tick流只记录原serial/t/真实币RP/非零分类及计数，固定7×14槽中未列者明示为0，原金额／身份不舍弃；批边界与故障另留完整DTO／world／侧车。计时／JSON量不作D3b A/B/C／8ms同域／512KiB／16MiB／64MiB通过结论。

本首提交仅固定实施范围／端点，尚未新增runner或跑引擎。后续固定新源/new run，先编译再六job串行；不扩到LIFE／READ／V021全集／D3b／D4、cap外长恢复或Windows/native/真人，不改已通过项／旧证据，不自行验收PUB／REC／Stage D／FT-08／M2，不出包／PR／push／合并。

## 首轮zero3600失败与分类（保留）

源f3066e67，run-20261019T175639Z-rec：prepare/parse PASS，zero3600 151/2 FAIL、final FAIL；其余五job NOT RUN。实际已完成3600步、一批/C0/完整结果卡/下一online n1，未触发watchdog或脚本错误。

失败①绝对episode_count期望1，但boot零秒resume已用掉一个编号，真实3600episode为:2；应在真实T0取baseline并严格核本次只增加1、不换epoch。失败②end时摘要完整3600，卡片/frames等待后before_online已为null；changed记录真实T3600从episode:2结束又进入:3、0步后ready/null；下一online本身不是清除点。现有begin_recovery会替换summary、end_recovery的0步分支清null。这是实际新空episode行为，非本例已证明的经营/保存缺陷；保留观察项，交PM判其历史呈现口径，不改产品。

测试只调整业务取点：本次恢复结束后立即推进下一真实online步，保留摘要相等/n1断言，并严格守无额外episode/ready/no-resume，再做真实Main结果卡等待与截图；新增透明begin/end和应用resume通知记录，不屏蔽信号/不赋resume_hint/不清状态。此修正不宣称空episode后的历史保留已通过；原FAIL不改。首轮为实际31.527秒，合同指定3600步不缩成短模型；为核对该真实合同跳过重复缩小实验，以固定原组做有界回核。优先验证本例，再按统筹安排处理PUB-D IR-PUBD-01，其他REC job暂不续跑。

## zero3600 定点回核检查点

固定源 `e66c45ea0a4d97092a811b4a2109dc18d6a0d22e`，新run `run-20261019T180412Z-rec-zero-r2`，prepare／parse PASS、zero3600 **153/0 PASS**、final PASS。本轮只跑zero3600，不将五个未跑job写成PASS；产品相对8c8485b3零diff。起点episode=2，真实3600后episode=3，紧接online后episode=3，完整3600摘要保留／online n1；begin/end及平台通知原记录在cases.json。本结果不关闭额外零秒episode后的历史摘要呈现观察项。

按统筹新优先级，固化本检查点及首轮151/2／final FAIL后转PUB-D IR-PUBD-01；zero7201/cash7201/tailw/tailr/tailn仍NOT RUN。未验收REC／Stage D／M2。


## PUB-D通过后续跑五job（最终产品源补交／待独立复核）

统筹授权依据：研究根 `research/2026-10-20-FT08-stage-d-d3a2-1a-pub-d-ir01-recheck.md`，**10,320B／SHA256 `39e5f66741f0625fc43b8c46dc48eb70297b6c2ea5dd43b9987eab5b9c9a141a`**，IR-PUBD-01通过无残留；统筹限定收口PUB/PUB-D，P3保留。REC不复审或改写该结论。

新run：`docs/verification/evidence/ft08/run-20261019T183300Z-rec-five/`。固定**测试／源 `177f978bee04c091584aeb8aaf37e0fb94c462f0`**，**产品与 `498dcbbb4c2431bcf51c0095826ed58a5bd5a54d` 完全相同**；本轮REC产品／测试零diff，无overlay。五份REC测试文件与zero3600 r2源e66c45ea逐字相同；中间PUB-D只修一行Packed复制，普通Array深复制不变。驱动比较基线显式改为已回核最终产品498dcbbb，不再拿旧8c作零diff基线。prepare绑定回核原件hash，RUNNERS仅含这五job、parse指向同一REC runner；不重跑zero3600。

| job | 检查／失败 | 驱动实际wall秒 | 实际边界 |
| --- | --- | --- | --- |
| zero7201 | **158/0 PASS** | 20.815 | 合法F01/F02空场；global 7201，两个enabled field各7201；三批3600/3600/1，无假online尾窗 |
| cash7201 | **166/0 PASS** | 19.250 | 合法参考链／科研优先，真实7201秒；前600步产出，随后零流；无额外维修／救助／破产 |
| tailw | **248/0 PASS** | 16.659 | 末批候选T7201、原write故障；11次失败提交后一次成功 |
| tailr | **248/0 PASS** | 18.386 | 独立fresh seed／保存boot；原readback故障，同样11失败＋1成功 |
| tailn | **248/0 PASS** | 18.281 | 独立fresh seed／保存boot；原rename=absent故障，同样11失败＋1成功；不是rename=done |
| 本run合计 | **1068/0、final PASS** | — | prepare／parse PASS；compile-only不计业务检查，无脚本错误或watchdog |

原预算 `budget_us=8000` 未改；以上是带测试观测／文件I/O的驱动wall记录，不是D3b性能、8ms同域最坏值或内存通过结论。

### 实际恢复、现金与失败冻结

五job各自boot后episode baseline=2，真实7201恢复episode=3，下一真实online仍3。每例捕获7201恢复步＋1真实online步，即**7202行**；合计**36,010行**逐tick原数据。`ticks.jsonl`保留serial／source／t／candidate与已发布t／原整数金额／phase／事件／双钟anchor；原固定7×14未列槽精确为零。独立Python整数oracle不导入产品模块，逐行比对相位、现金分类、余额／RP及字段，归档审计确认一致。

现金例前600步实际累计**448200000µC／360000000µRP**，完整7201摘要closing **2448200000µC／360000000µRP**，即+448.2C／+360RP；所有其他scope／费用类为0。G1自然寿命耗尽允许在原经营结果中出现，不伪称7201秒持续发电；没有自动维修、完成维修、救助或破产导致提前终止。零流及tail例全分类均0，F01/F02各7201与global7201分开计数，不把field计数相加当全局秒。

三批只有原Store成功commit后才accept，实际边界T3600／T7200／T7201，C0 target=7201／credit_ms=7201000／trunc=0且只一次。末批失败时已发布world／checkpoint／摘要均7200；pending候选7201、侧车[t_begin7200,t_end7201,ticks1]。每个tail保留首次失败＋10次真实retry失败，再清原fault后1次真实retry成功。共**12次末批commit尝试、11失败＋1成功**，候选全值、侧车全值／serial、wall／mono双钟、同一真实writer token的SHA保持；失败retry不recapture、不新增统计，成功只accept原末批1次。

恢复结束在线窗n/global_n均0、区间null，latest source=recovery／[7200,7201]；紧接真实online后T7202、n/global_n=1、source=online，完整7201摘要仍保留。真实Main唯一take完整job通知；两个只读读者不抢take。每例结果卡都是完整7201秒，不是尾批1秒／一批3600秒；cash卡+448.2C／+360RP，关闭不再结算。真实平台通知／begin-end／展示后的取点在各case保留，不屏蔽OS信号、不赋resume_hint或job状态。

### 保护、硬门、旧件及归档自查

每job前后互斥clear，真实Godot App路径／SHA、原guard `9c969b4d…93330`、独立verification-dir／log路径、HOME拒读写canary与默认档保护均在argv／isolation／保护记录。默认档只核lstat元数据，未读写内容；final输入、默认目录／watched OS路径及canary均通过。651份纹理缓存仅取源MD5相符者，未借用脚本缓存。

**5个required mounts**全部绑定／真实基类／health／最终硬门通过；**66行请求trace**为三tail各11个retry的entry/exit，正常两例未发业务命令，动态仅证明retry，不扩称十方法全覆盖。JSONL与mount原数组一致；其他透明Store／Observations探针各一次super、原参原返回，原观察器门未弱化。

`drivers/audit_rec.py`最终 **6092/0 PASS**，只读固定Git／自有合成证据，核五job原断言、逐tick整数、批边界、失败冻结、Main／双读、图头／SHA和保护，属于执行者归档自查，**不替代独立审查**。自查首轮误将commit的2键wall/mono字典与snapshot的6键完整时钟字典直接比较，已保存 `audit-01-fail.json`及 `drivers/audit_rec_01_failed.py`；候选／侧车／writer／对应wall-mono实际均一致，仅改归档比较字段，产品／测试／引擎原结果没改且未重跑。失败脚本仅历史留证，不是复核执行入口。

此前**46个run／4496个索引成员**全量字节／SHA不变，包括首轮zero3600 151/2、final FAIL与zero3600 r2 153/0／final PASS、PUB-D parse/default/红测等全部旧失败。原件不覆盖；本批不重跑zero3600。新run保留**5份1280×720 PNG文件**，三tail的图字节相同，实际3种图像。执行者仅目视cash7201与tailn两图：完整7201秒、现金／RP和保存／无需领取说明正确；其余只核PNG头和SHA，不扩称完整UI矩阵。

另复制本run隔离合成fixture的**45份保存文件（12份committed generation＋33份失败pending）**至`saved-artifacts/`，来源／大小／SHA／payload校验记录在manifest；write故障的11份pending不可解析，其余pending不是已提交档，不能据文件存在就称成交／接纳。12份有效generation的payload SHA均相符。这里只读自有合成scratch，不接触默认档／用户档，不增加保存schema。

复核入口：新run `README.md`→`fixed-input.json`／`scope-preflight.json`／`pubd-recheck-binding.json`→五job `cases.json`／`ticks.jsonl`／`result.json`→`final-integrity.json`→`audit-rec.json`／`SHA256SUMS.json`。原job目录不可重复执行覆盖；固定源与重建边界见README。

### 交接边界

REC六job按上述分源原件交**review**，不自行验收REC／Stage D／FT-08／M2，不出M2包。首轮显示的“额外零秒episode之后历史summary清空”仍是待PM判定的旧观察项，本轮只验证同episode立即下一online步保留，不把它关闭掩盖。LIFE／READ／V021全集（含rename=done）／D3b／D4、内存与性能、Windows／native／真人均未运行或放行。没有新产品／测试修改、PR、push、合并或发布。
