# FT-08 Stage D／D3a2-1e READ：运行交付／功能分源4075/0／动态IO未验

开发-Codex（临时执行者），登记 **GPT-6.1-Sol xhigh**／session **`term_0facade5-de10-4e10-928c-00c1d2e35a05`**；运行时档位无独立核实字段。2026-10-20（Asia/Shanghai）。本次提交测试、驱动、oracle与证据，**产品零diff；交独立复核，未自行验收**。READ整体为 **INCOMPLETE：动态IO／网络NOT RUN**，不得据五个功能job通过宣称查询零IO或READ／Stage D／FT-08／M2通过。

本报告绝对路径：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1/docs/verification/FT08-Stage-D-D3a2-1e.md`。下方“固定初始计划”保留首次准备记录的历史状态；该记录中的未运行、预计、NOT RUN不代表当前五个功能job状态。原计划另以精确23,991B／`7253ec724aa3ed977614aa7c22263217606f37eedf3fdaaa459ffde6985c0452`保存在两run的`plan-fixed.md`，未以更新稿冒充已批准身份。

## 本轮固定身份与范围

- 计划提交：`dba9d330db433e06c3fd389bd5a19e959f598a04`。
- 初轮测试：**`4ec2810b9712c9e5af4f420208f70a0b4f35c989`**，新增`tests/formal/ft08_read_runner.gd`、`ft08_read_step_probe.gd`、`ft08_read_oracle.py`。
- 授权notify夹具修正：**`b7c10dd34e20dedbc64a65820e16c32453a2cbdb`**，只改READ runner，+5/-1；13个函数逐字相同，仅`read_notify_seed`／`read_notify`改变。`carry-binding.json`固定前四job原结果hash与函数hash；分源承接，不写成同一最终源全六job通过。
- 产品固定基线：**`88eb781128dbb8a40ae64426c79bc59883eee646`**；`src/formal`／assets／content五JSON／project／scene／export均零diff，无overlay，无公共DTO／经营／价格／保存／模型变更。
- PM Q/U/C裁定：`research/2026-10-20-FT08-read-first-shell-io-ruling.md`，**8,366B／`b107f7c204ca3a17bc64cbc2d79ac4ad22d0d4c33c40295dc43d02acbf965852`**，已在两run prepare逐字校验。
- 初轮目录 **R1**：[`run-20261019T205100Z-read`](evidence/ft08/run-20261019T205100Z-read/README.md)。修正目录 **R2**：[`run-20261019T205800Z-read-notify-r2`](evidence/ft08/run-20261019T205800Z-read-notify-r2/README.md)。两者均新目录／固定Git archive，无overlay；自包含入口见各README。P为本F1产品根，R1/R2均位于`P/docs/verification/evidence/ft08/`。

## 实际结果（已运行与未运行分列）

| job | 固定源／run | checks/failures | 结论／实际覆盖 |
| --- | --- | --- | --- |
| prepare／parse | 4ec2810b／R1；b7c10dd3／R2 | 两prepare及两编译均通过；编译不计功能checks | 原启动守卫、真实App、651份源MD5匹配纹理cache；未复制脚本cache、无overlay |
| dto | 4ec2810b／R1 | **3019/0**，19.582s | 两读者各32轮，选0/1/2/9/10；waiting、实际维修／实绩／恢复、priority后stale、原查询故障、真实保存失败HALTED pending；改写读者A的嵌套dict/array不影响保留B／后续读；默认Session完整业务对照 |
| cursor | 4ec2810b／R1 | **691/0**，5.943s | 130个真实Session经营步逐项对独立整数oracle；实际售电117000000µC、RP78000000µRP，余额2117000000µC；保留256、不重复四页API64、默认32/limit1、淘汰／错误／新epoch游标；真实UI三页32与回最新，原cursor不解析 |
| browse | 4ec2810b／R1 | **148/0**，12.981s | 68座合法设备、64+4分页、22类型/6状态、隐藏选择稳定ID、跨场地清选择、四页真实刷新；信号触发原控件逻辑；首次壳C／同壳U分别留证 |
| predict | 4ec2810b／R1 | **47/0**，6.245s | 透明OperatingStep逐方法一次super、完整原属性adopt；真实begin/advance正控；同步两类查询批＋四页刷新不新增model entry、forecast/probe计数或cache；Recording/默认Session完整业务对照 |
| notify首轮 | 4ec2810b／R1 | **29/2 FAIL**，4.846s | 原8000µs未取得跨帧作业；随后未完成job为级联。未发queued命令，trace空；不判产品故障。旧final FAIL原样保留 |
| notify授权r2 | b7c10dd3／R2 | **170/0**，6.103s | 真实night→dawn forecast、原8000µs，真实priority→sale QUEUED，自然drain；queue_id/accepted_root_id、两读者＋原Main唯一take；6秒真实恢复、卡关闭／读者不清统计 |
| io | R2／自身PID能力预检 | **NOT RUN（动态通道不可用）** | fs_usage自身PID限定实际exit1：必须root；正控操作虽执行但事件不可观测，不能当正控通过；Q/U系统IO、网络/loopback及C动态syscall均未验 |
| final | R1／R2 | R1 **FAIL; STOP**；R2 **INCOMPLETE (IO not demonstrated)** | R2功能与保护完整性true、整体pass=false；没有将IO跳过写成PASS |

可承接绿项合计 **4075/0**（前四3905/0＋r2 notify170/0），8个mount／6个要求原观察器的mount，14行动态副作用trace，实际覆盖方法仅`submit`。各mount健康、entry/exit完整、事件绑定／无溢出／真实Session基类硬门均通过；**未声称READ本批执行了十个公开副作用方法**。两轮共20份自有真实保存generation副本、3张1280×720／UI150截图。首轮29/2及final FAIL另列，不被绿合计冲掉。

## notify失败分类与授权修正

R1唯一原发失败是`real multiframe online job at original8000`，实际`tick_job={}`；同run自有保存generation为t0/seq1与t1/seq2，证明真实经营步在一泵内完成。`selected job completed`为提前返回级联。未调用`m._on_priority`、未接纳queue、request-trace空；产品尚无错误证据。停止后续job，再按统筹新授权修合法夹具，**未改断言／预算／OperatingStep／Session**。

R2复用PUB真实priority命令setup，补FT05 `v5_solar`已验证的夜间等待真实未来产能边界：t=1079、关原G1、健康且有连接的G2、F02连接正常到期G1候选、现金0。全部经原Commands放置、World.validate、原Store提交后正常boot；预测／job／queue／结果均由原产品生成。首泵后已发布world仍t1079，原候选在真实`forecast`阶段、forecast_tick=9、work=13、window=1440，budget8000。**queue_id=1；接纳root=1；自然执行origin=queue、root=2、accepted_root_id=1**，原参数priority `[F01,sale]`；trace六行含原entry/exit，Main notice收到售电与队列身份。

R2保留`original8000-real-active-precondition`前后完整快照；真实恢复到t1086，summary完整6秒，原Main已消费通知数组，两读者在Main take前看到同一结果，关闭卡／信息页读者不清统计。当前probe仅6条delivery、低于既有32容量，未修PUB-D P3探针满额问题。

## Q／U／C口径、IO能力与成本边界

**Q：** `Session.observation_view/cash_events → Observations.view/cash_events → Projection/Big/World lookups`。两读者突变与before/after world/core/pending/I/queue/自有文件一致证明业务隔离；当前DTO缓存与有界query计时环允许更新。`predict`中160组同步DTO/events调用区间内不await、不写harness证据，诊断快照和JSON输出在区间外；真实OperatingStep子类观测begin/advance/assess/repair_probe/future_sale/collect/post/decide/aid等入口，各次透明一次super。两个Session实际经营正控都见begin=1、advance=1、collect=1、aid=1；Q与页面读后计数/cache不变。静态调用链补足实例观测范围，**未将静态Flow/Thermal全局函数冒充已动态hook，也未把这一项当系统零IO证明**。

**U：** 已建壳四页／真实筛选／分页／重新打开；每次查询仍受Q约束，UI只读操作不新增业务root。原Main.frame造成的合法经营／发布／保存与harness快照/hash/日志输出按真实用途分开，不把“同PID”自动解释成查询IO或自动豁免。`life_files`读取的是**自有验证根**，属于诊断，不能纳入Q零IO测量，也不是默认档读取。

**C：** R1 browse PID45611，在调用`_open_information(region)`前ticks3826949µs／wall3826ms，到`settle`首次完整可见4120123µs／wall4120ms；总经过 **293174µs（约294ms）**。原始键`begin_cpu_us/end_cpu_us`实际来自`Time.get_ticks_usec`，是单调经过时间，**不是CPU time**；保留原件并在此纠正标签解释。记录六个缩略图实例、用途和所持资源路径：F01 `assets/formal/fields/F01-v006/F01-whole-day.png`；F02 `.../F02-v009/F02-whole-day.png`；F03–F06采用`art-v004/terrain/meadow-floor-day-v004.svg`、`rock-outcrop-day-v004.svg`、`grass-cluster-day-v004.svg`。用途为首次壳场地图卡，原`FieldThumbnail.setup`本地load，非Q查询行为。后续reopen六实例／所持路径相同。

冷暖分层：首次壳`_built=false→true`，是**壳冷**；进程之前地图可能已读同类美术、驱动复制源匹配导入纹理cache、系统页缓存温度未测，因此不写“资源/磁盘冷启动”。同壳reopen为壳暖，未独立量暖open总耗时；记录中的暖window只为身份快照。资源CPU／投影CPU分离、瞬时峰值与增量内存未测，不以page_work_us或总wall替代，不涉及D3b性能通过。未移除load、未预热后宣称首open零IO，未新增网络／保存／目录扫描／每页重读；后一句为**本批零产品diff与静态端点核对**，不是未具备动态通道的系统调用证明。

**R-I实际能力：** R2自有harness PID55361、euid502；完整命令及stdout/stderr见`io-01-result.json`、`io-filesys-control-*.txt`：`/usr/bin/fs_usage -w -f filesys -t 2 55361`，exit1，原错误`'fs_usage' must be run as root...`。自有文件open/write/fsync/read/mmap操作实际执行，读4125B／mmap16B，但监测器未运行，**正控未通过**。`-h`帮助尝试exit/usage原件另存，不能当采集通道。未采集全机、未sudo／改SIP／权限／entitlement，未请求额外系统权限。filesys本就不含网络完备证明；网络通道／自有loopback未跑。未更换未验证工具凑零事件结论。

据PM裁定，**Q动态磁盘/网络＝NOT RUN，U动态归因＝NOT RUN，C syscall/冷热资源IO＝NOT RUN**。已有C时间/资源身份、静态链及功能隔离证据可供复核；IO硬结论需后续统筹安排具备通道的环境，不由本执行者扩权限。READ整体保留INCOMPLETE，不宣布关闭。

## 保护、自查与证据索引

原guard固定SHA `9c969b4d8b3f172983a495453d1e9e3cdc33f19b23e3844b706996b083d09330`，真实App路径／engine hash／argv／snapshot hash／source cache绑定／HOST／prepare gates均在两run原件。每次引擎启动前后EF-P5-TEST/Godot/Energy互斥clear；HOME读取仅本run＋真实App例外，写仅本run，默认目录和OS记录仅lstat metadata核对、canary原r/w拒绝。所有运行无watchdog／script error／stderr异常，结束无游戏实例；**未读取用户默认档内容**。

R2 [`drivers/audit_read.py`](evidence/ft08/run-20261019T205800Z-read-notify-r2/drivers/audit_read.py) 为执行者材料自查：**8778/0**。核两源／零product diff／固定计划／真实保存payload摘要／全部mount绑定健康／trace配对／实际源整数期望／新旧cursor／Q/U核心不变／真实异步根／IO未验与旧红保留。该PASS只指材料完整性，不代独立审查、功能验收或IO通过。56旧run／5705索引成员逐字未变，R1 prior-before与R2 prior-after记录一致。

| 证据 | 位置与复核用途 |
| --- | --- |
| 固定源／合同／guard／App／隔离 | 两run `fixed-input.json`、`scope-preflight.json`、`isolation.json`、`game-sandbox.sb`、`import-cache-binding.json`、各`*-argv.json`／`*-process-gate.json`／`*-input-integrity.json` |
| 实际断言与DTO／控制／页游标／正文 | R1各`JOB-01/result.json`／`cases.json`；R2 `notify-01`同名；case末条为完整累计记录，前面为运行partial，原样保留 |
| 副作用观察器硬门 | 各job `observer-runs.json`／`request-trace.jsonl`／`nav-request-baselines.json`；最终`result.json.observer_final_gate` |
| 真实自有保存 | 两run `proof-generations.json`＋`proof-generations/`，共20份原generation；payload/sha/seq/t逐一校验，仅自有根 |
| 独立整数oracle | 两run `independent-oracle.json`、generation记录；发生器测试源 `ft08_read_oracle.py`只读固定content，无产品模块import |
| 保留失败 | R1 `notify-01-result.json`／`notify-01/result.json`／空trace／`final-integrity.json`；29/2与final FAIL未被替换 |
| r2承接与绿色实绩 | R2 `carry-binding.json`、`notify-01/cases.json`前置／accepted／queue_execution_roots／commands／deliveries，原预算8000 |
| Q/U/C与能力边界 | R1 browse `cases.json`首C记录和同壳U身份；predict同步标记；R1 `static-boundaries.json`；R2 `io-01-result.json`／工具原stdout/stderr／help；没有动态零IO结论 |
| 截图 | R1 `cursor-01/screens/READ-real-cash-pagination.png`（运营页顶部，事件列表正文以case留证，非可见列表截图）；R1 `browse-01/screens/READ-pages-filter-region.png`（区域页）；R2 `notify-01/screens/READ-two-readers-after-original-Main.png`（卡关闭后运营页，非卡截图）。三张hash原件保留；已目视文字/页面可见，不扩完整UI矩阵 |
| 最终/归档 | R1 final FAIL；R2 final INCOMPLETE＋保护true；R2 `audit-read.json`与`prior-evidence-after.json`；各`SHA256SUMS.json`绑定交付原件。生成source/imported/inputs/运行save目录不混入提交，可按固定Git＋发生器重建；关键实际save已独立复制归档 |

归档差异检查：源码／报告`git diff --check`通过；包含原始证据的cached检查exit2，仅两轮`parse-read-01-stdout.txt:2`与R2 `io-tool-help.txt:22`的EOF空行。三份原输出字节保留，不裁剪以消除提示；没有产品／测试源码空白错误。

## 未验与下一步

执行者交 **review（功能限定证据）／IO保留未验**。请独立审查实际源码／快照与本报告口径；是否有限收口由PM/统筹裁定。本批未跑动态Q/U/C系统IO、网络loopback、系统资源冷热／CPU分账／内存测量；未扩V021、D3b A/B/C／8ms同域与内存预算、D4、Windows、native/真人；未出M2包。没有为IO申请额外权限或改产品规避观测。

---

## 固定初始计划（历史原文，当前运行结论以上文为准）

# FT-08 Stage D／D3a2-1e READ：实施准备／未运行

开发-Codex（临时执行者），登记 GPT-6.1-Sol xhigh／session `term_0facade5-de10-4e10-928c-00c1d2e35a05`，运行时档位无独立核实字段。2026-10-20（Asia/Shanghai），接受统筹 READ 派工。本首提交只读核对计划、现有端点、旧证据和本机诊断工具路径，固定下述实施切分。**未新增 runner／测试／探针，未启动引擎、parser、游戏、系统跟踪器，未创建 READ run。** 方案／源码推断不记运行 PASS。

读取基线 **`280efb567e7e765f48d61cb3a0f83d2889c3d53d`**，分支 `feature/formal-f1-foundation`，tracked clean；产品仍与 **`88eb781128dbb8a40ae64426c79bc59883eee646`** 相同。本次只新增本文，产品／测试零改动，旧生成物不清理或混入提交。READ 预计仅新增测试／驱动／oracle／证据；若需产品 seam、公共合同或经营／保存修改，先携具体证据报统筹。

## 1. 依据与承接范围

| 固定输入 | 本次只读核对的身份／用途 |
| --- | --- |
| [D3a2 plan](FT08-Stage-D-D3a2-plan.md) §3／§7／§9 | 26,502B／SHA256 `ff363ecf77d85b1af799edfc528a9c065e4708ed31c3e58391ffa6f848c3b06e`；真实读者、不消费、查询无预测／IO分层、旧失败保留 |
| [已采用 PM v0.2.1](../../../../research/2026-10-19-FT08-structure-outline-v0.2.1.md) | 80,940B／`eea2199b8b96ada6496c3d7eb53e1934199ba7e88d791d686f11b5316fb88084`；§2.2／§5.1／§13.2／§13.4及V08-12／14。公开参数与键不扩展，cursor不透明 |
| [LIFE 独立复核](../../../../research/2026-10-20-FT08-stage-d-d3a2-1d-life-review.md) | **13,838B／`dc2bcf3c7b61437e321c941d93ee3ad14a5c7acf64b0fe542333a9fbb49981b6`**；通过、无P1/P2/P3、无必须补跑项；限定六生命周期路径分源591/0 |
| [LIFE 限定验收](../../../../decisions/2026-10-20-ft08-life-acceptance.md) | **1,416B／`931ca10ab667d4287ce9cf464ed644f17e09377519eab94c123facb13d0a4fb4`**；同意READ接续；LIFE通过不关闭Stage D／FT-08／M2 |
| [LIFE 交付](FT08-Stage-D-D3a2-1d.md) | 37,488B／`b9a604d6f9405ec6d78f618b4f6cb50415e4404b122f4ddc23572dd340d295c5`；交付280efb56。精选readonly70＋bankrupt83＋续补438＝591，不把原553＋438相加冒称991 |

已读任务、协作手册、入口规则／PROJECT、研究根入口／阶段／唯一Idea、协作试点补充及需求地图；F1实时工作依当前任务、LIFE收口记录和本次派工，不以历史阶段快照覆盖。当前为同一Stage D的验证子批，不是阶段迁移，不重开LIFE。

旧事实可承接但不足以替代READ：Stage A有DTO隔离、初步分页；CASH有256淘汰／64条分页的独立适配压力；PUB-readers有真实queued／恢复卡与两读者；LIFE有真实状态、查询前后不变、新epoch及原Main唯一消费路径。它们没有合起来证明**当前源全部嵌套DTO无别名、真实Session的跨页读游标／UI筛选、查询不调用预测、PID级动态IO零调用**。旧PUB readers曾以budget0取得多帧，不能直接把它当READ原8000µs预算的实际多帧证明。全部旧红绿／23/2／final FAIL／audit失败原件继续保留。

## 2. 六 job 切分（均 NOT RUN）

先做固定输入与观测能力预检，再编译／静态，按 **dto → cursor → browse → predict → notify → io** 串行。每job独立自有验证根、fresh Session，夹具合法保存后正常boot；两读者是**同一真实Session的两个非消费读取者**，不拿两个不同Session充同时读者。默认Session同业务对照另设独立根、明确身份归一化，不变更原观察器基类绑定。

| job | 合法夹具／真实路径 | 独立判据与边界 |
| --- | --- | --- |
| **dto（R-D）** | 参考八台＋合法储能／散热邻接／已开始维修，实际Commands及Session.frames产生非零最近实绩；另原通知→真实短恢复产生非空summary。零样本、有效样本、结构／科技变化stale、真实write失败HALTED各fresh子例 | 两读者交错查询，分别改写返回的current_config.selected.repair、metrics数组、selected_actual.values及散热邻接ID数组、window totals／by_scope／opening、open_cash、recovery_summary、reasons／last_trusted、CashEvent数组／行。当前world、候选pending／侧车、I/L/queue、核心账及另一读者／后续新读值不变；旧DTO继续保原来源，不能与新ID串行拼接。null／waiting／stale／gap／unavailable按实际来源分列，不为通过而手填状态 |
| **cursor（R-C）** | 正常Session以固定双钟逐秒推进约130个真实online步，参考链每步有售电／科研两类事件，形成超过256条真实明细。每步原报告／实际币RP与独立整数期望留证；不靠直接向Obs塞300包代真实Session | 首读null／默认32、limit1／64，连续严格更早、不重不漏，保留最新256／truncated，UI每页32与API上限64分清。保存第一轮实际cursor作淘汰负控；真实shutdown／新Session加载后的旧epoch cursor须CURSOR_EXPIRED。非法fid／ID／limit／cursor按精确原因及null行为，无强制coerce；不解析cursor内部编号来定义业务正确性。当前账／窗口／publication不因翻页清空，明细裁剪不裁聚合 |
| **browse（R-B）** | 原Main／InformationShell四页实际刷新；合法启用F02／扩地后至少65台，跨设备第1／2页。状态夹具包括正常／耗尽／热坏／真实维修／风险；可用固定JSON种子状态须World.validate＋Codec＋实际Store保存boot，不能写Session状态 | 实际控件的类型／状态组合、空结果、清筛选、选中后被隐藏、跨场有效／无效选择、隐藏页与重新打开、运营明细最新／更早页。按固定输入设备ID及独立筛选公式核列表、计数、稳定排序、页边界与正文／source_t，不能用被验_matches作expected。隐藏选择不跳到另一设备，删除／跨场失效按合同清理；真实业务删除只作独立夹具切换边界，不混入“浏览零命令”区间。浏览不签nonce、不apply、不research、不enable_field |
| **predict（R-P）** | 在真实ready、无job／queue／pending的Session接入仅测试端透明OperatingStep观察器，完整adopt原状态／缓存后一次super转发；预热一个真实经营步作探针正控，再冻结双钟进行同步DTO查询及已建壳浏览 | 记录step／begin／advance／assess／repair_probe／future_sale／相关aid及阶段入口，原forecast_ticks／candidate_ticks／probe计数、缓存身份及内容。查询区间增量应0；不把job_progress纯读或有界计时环变化判经营。静态调用图另排除直接Flow／Thermal／Tick／ProbeJob／1440入口，动态实例spy不冒充能截获所有静态调用。对同输入默认Session比完整业务world／返回／收据。外部resume事件混入区间则保留、判该隔离区间无效，不随意减掉计数冒称0 |
| **notify（R-N）** | 合法真实在线probe／forecast多帧作业，使用真实Main命令产生一次QUEUED并自然drain；独立短恢复job由原Main通知入口／frames完成。两个只读者贯穿结果生产前后；原Main仍唯一take owner | 读者只查observation_view／cash_events，不先take再塞回。观察实际queue_id／nonce或命令参数、accepted_root_id／异步独立根、通知生产数组与Main消费前后、notice及完整恢复卡。关闭卡／切页／双读不清统计、不重复记账。正常经营导致的合法发布／出队根单列，不能断言整个活跃区间trace总数0；只读交互不新增UI业务根。队列／通知必须实际可达，禁止手填_queue／_job_kind／结果列表；8000µs下未取得多帧就是前置失败，不改为budget0凑通过 |
| **io（R-I）** | 分开测同步公共DTO／已建壳刷新／首次信息壳构建三窗口；使用本run子进程PID范围的动态系统观测，先独立自有读写正控，必要时自有loopback网络正控验证监测覆盖。启动／导入／引擎资源加载／harness输出与查询窗口分别原样记账 | 不读取用户默认档内容、不全机扫日志；确认工具权限／PID过滤／事件类别／正控／边界标记／丢失计数后，才可判对应窗口读写／网络行为。元数据相同只能证明未观察到文件变化；无写不等于无读，fs_usage filesys不自动证明零socket。若工具不可用、漏报／无法归因，记NOT RUN／INCONCLUSIVE，READ整体不以此宣称零IO。首次壳资源load边界见§5，不能预热后隐去 |

R-C的130秒是受控时钟中的真实Session经营秒，非实际等待130秒；每次+1秒原frame，未完成则原后续frame泵完，不直接调`_online_tick`、赋ckpt或改SAVE_EVERY。参考G1寿命600秒内，自动维护关闭、无额外援助／破产；若夹具产生额外现金事件，先前置失败／按原事实分类，不硬套260条公式。窗口按原60桶运行，不把130步另算性能压力。

R-B不重跑C2输入全矩阵或原生路径。控件合成信号／键事件与既有popup真实embedder入口分列；可以验证原OptionButton处理器与实际刷新，但不能仅调用内部_matches称筛选生效，也不把直接select／emit冒称真实窗口键盘。只需当前1280×720／UI150代表场景与关键状态图，12档正文／120焦点图仍承接已限定通过项，不在READ重做。

## 3. 已读端点／可用性与透明测试观察

下表行号基于产品88eb7811／读取HEAD280efb56。源码事实已读；新增测试探针是否编译／透明接入仍待实施验证。

| 文件／位置 | 已有行为与READ插入点 |
| --- | --- |
| `src/formal/session/session.gd:321–329` | observation_view／cash_events只转发同一Session.observations；不消费通知，不需要新增公开读接口／offset参数 |
| `src/formal/session/observations.gd:332–385` view | current selected规范副本、metrics／window／open／recovery深复制，调用Projection.selected；query_us有界256计时环可变。选中非法ID仍按公共原因保留其他可读部分，不能强行要求整个DTO全null |
| `observations.gd:388–415` cash_events | 默认32，合法1～64；每条深复制，最新在前；BAD_LIMIT／BAD_CURSOR／CURSOR_EXPIRED明确，旧epoch／淘汰不静默续读。分页原件与core账分开核 |
| `src/formal/ui/information_projection.gd:23–30,97–112,113–200` | current_device深复制；selected读取已封存源／有界selected_cache，不重跑经营。选中不同ID、warm／cold缓存、旧DTO被改写后新查询要分别正控。内部source／selected_cache的合法换新与query_us变化不算经营突变，不能要求全实例字节不变 |
| `src/formal/ui/information_shell.gd:172–218,218–271` | open／show_page／change_field／200ms刷新；region六场投影分帧。view state、设备选择、scroll／focus／页号可变；世界／统计不得因这些变化采新样本。切场可能合法更新Main.fid／地图视口，不把这种呈现变化误判世界变更 |
| `information_shell.gd:361–424,439–457` | 真类型／状态筛选、64设备页／选择，32事件页／更早cursor；空列表与筛选隐藏选择提示，显示与字段映射留证。额定数据Text.rated调用现eco.rates，不是未来模拟 |
| `information_shell.gd:273–357,425–438,459–499` | activate／research／enable／operation／device action／open_sale可能发业务，尤其open_sale会签nonce。READ浏览不触这些操作；分清“页面内有动作控件”和“浏览会自动执行” |
| `src/formal/ui/information_text.gd:107–153`；`commands.gd:202–215,241–268` | 额定值／操作可用性读取目录、rates、费用及状态；所读代码不调用修复probe／future_sale。调用图还须追到Econ.rates／phase、World／Big／Reasons，不能靠文件里未出现forecast字符串就证明无预测 |
| `src/formal/formal_main.gd:127–180` | 原_process先frame，再_command_results，再take_recoveries；查询者不截走结果。动态区间要记录真实业务发布与消费者阶段，不以消费后空列表推导通知没生产 |
| `src/formal/model/operating_step.gd:29,96,149,175,239,250,373–466` | 可继承透明记录step／assess／repair_probe／future_sale／begin／advance及内部阶段；预测也可能在advance内部完成，不能只包future_sale一个同步入口。保留原forecast_cache／probe状态／计数，调用一次super、原参原返回；接入时不制造job |
| `tests/formal/ft07_recording_session.gd`与UI基类最终门 | 原十方法／队列provenance保持，不把RecordingSession再派生为孙类来绕过真实Session superclass硬门。读请求本身不在十业务入口内，以独立读者记录／原trace切片证明“无额外业务根” |

拟新增 `tests/formal/ft08_read_runner.gd`、独立整数／字段oracle、只测试端OperatingStep记录器及需要的Main阶段观察器；驱动沿原launch guard／HOME保护。产品预期零diff，不改原RecordingSession／旧runner消错。Store／Observations原边界若需观察，沿已验证的完整属性／同一真实writer透明adopt，不关闭再开锁制造“接入前置”，不注入预期DTO。

**通知观察通道：** 可复用原PUB／REC Main探针的before_main_take／after_command_take／after_main_process及两读回调，每次原super一次；自有READ记录须有界并在最终门拒绝溢出／失联。原PUB探针P3容量边界不在READ修复范围，不能把记录满额后的沉默当零通知；每子例fresh、通知量远低于32并显式核满额／溢出。本通道证明主控前后交付和静态唯一take调用者，**不冒充全进程每个任意take调用的系统级计数**。如果必须新增Session seam才能观察更强命题，先报，不破原基类守卫。

## 4. 可承接证据、需要新取证之处

| 旧材料 | 承接／READ新增 |
| --- | --- |
| Stage A 观测74/0，`ft08_observation_runner.gd` | 旧公共类型／cash账／DTO隔离可参照；新源自REC修复后有不同恢复摘要回退与派生失败分支，必须新取非空嵌套改写／缓存／两读者证据，不能套旧源全部相同 |
| CASH sources／zero／adapter／precision限定通过 | 14类／精度／256明细及64分页原适配正负例不重做；READ补真实Session的130步／游标消费隔离与UI32分页。CASH适配层300包不是130步真实Session |
| D1／C2矩阵、popup／回归 | 既有正文／输入／焦点门继续保留；READ只补四页浏览／筛选／选择／分页对经营与统计无副作用，不重跑12档、所有22类经营或native |
| PUB readers／QC／D2 | 原真实queued身份、自然drain、默认Session对照、Main原消费者可复用方法；READ重新记录当前源两读者／浏览区间，不能手改缓存／清队列、不能用旧budget0保证当前8ms多帧 |
| LIFE精选591/0及验收边界 | 生命周期合法boot／HALTED／摘要重建可承接；不重走六job。READ借真实状态作DTO与浏览夹具，不借此新增“研究／成就全保留／bankrupt非空蓝图”范围或重新提出已收口LIFE缺陷 |

## 5. 动态IO／无预测的证明层级与明确待核边界

### 5.1 三种查询窗口不能混写

1. **公共DTO同步窗口：** start／Catalog读取／可信加载／真实夹具经营均已完成，固定双钟；单线程同步批调用observation_view／cash_events，不await，不在调用间写JSON／截图。边界标记前后与原调用计数关联，不让每条证据落盘充查询的IO。
2. **已构建信息壳刷新窗口：** 原四页／筛选／分页／选择／缓存warm和cold分别记录；需跨实际帧完成200ms刷新与region6场分帧。原Main可能照常frame／读通知、渲染器可能工作；只按可归因记录判断，不把整个Godot进程所有活动都未经归因算作DTO查询，亦不任意排除可疑事件。
3. **首次壳构建窗口：** 已读 `field_thumbnail.gd:15–21` 的setup有 **load(FieldArt.WHOLE[f])／terrain SVG**；`InformationShell.open:172–176`在首次open时_build，建region缩略图会到此路径。这是已知源码资源加载入口，**不是本次已观察到的系统读盘事件**。资源缓存／引擎实际IO须动态实录。不得预热后隐藏首建区间再声称“首次打开全程零IO”。

**需PM／独立审确认的合同适用边界：** §5.1的“查询不IO”与V08-14的“查询无新增磁盘／网络”如何判定首次UI壳的资源加载。本文不自行授予资源IO豁免、不改合同，也不预判成产品故障。拟同时交纯DTO、已建壳、首建壳的分层原始记录；若首次load实际读盘，准确登记路径／调用阶段／资源用途，交权威口径确认，不通过删除／屏蔽load、篡改监测范围规避。该边界不阻碍本首提交文档完成，不当作已获新产品实现授权。

### 5.2 动态工具存在不等于通道可用

本次仅以Path.exists／可执行位只读核对：`/usr/bin/fs_usage`、`/usr/sbin/dtrace`、`/usr/bin/opensnoop`、`/usr/bin/dtruss`存在且有可执行位。**没有运行其帮助、追踪、sudo、权限探测或任意游戏进程。** 未验证root／SIP／entitlement条件、attach能力、PID／子进程过滤语义、read／mmap／socket覆盖或丢包指标，不写“动态IO可测PASS”。

实施能力预检建议：选只允许本run自有PID的通道，先短时独立校准自有canary读／写／打开／必要mmap事件，网络若纳入动态零调用结论则需能覆盖socket/connect/send/recv等且有相应自有loopback正控。无外网请求、不全机抓取后再grep、不读取他人文件／进程流量；新权限需求按纪律先报，不更改SIP／系统权限／entitlement或安装系统探针。具体命令参数待读取本机工具说明及权限条件后固定，本文不编造尚未验证的可用命令。

原始捕获须有目标PID／时间窗／标记、退出码、采集是否丢失、正控是否看到；文件／网络类别、引擎资源／证据输出／查询事件分列。stdout边界标记和harness写盘是已知采集行为，只能按确切fd／路径／动作明示，不能用宽泛忽略掩盖异常。若工具报权限拒绝、正控没捕到、只能计文件系统而不能覆盖socket，保留原失败／局限，不把空日志当“零IO／零网络”。

无可用系统观测时，仍能提交静态调用图＋透明step计数＋自有文件SHA／metadata不变的**有限证据**；不能据此关闭动态IO未验项或宣称READ全通过。运行前预检若需新授权／通道，先回报；正式job出现失败即停止后续。独立可运行的非IO子项是否继续由统筹按实际通道裁定，不自行绕过失败门。

### 5.3 无预测不能只数一个入口

UI渲染／额定数据的eco.rates／phase读取不等于Flow／Thermal／未来模拟；原模型cached forecast也不能用“当前cache命中所以没耗时”掩盖调用。先绘制静态调用边界：Session两个查询→Observations→Projection／World／Big，壳refresh→Text／Tech／Commands原因／Econ额定；排除捕获／publish／Tick／Flow／Thermal／修复probe／future_sale／1440循环及IO／网络入口。

动态spy覆盖实例方法＋原经营计数，安装时完整复制原缓存及状态并核不变，正控必须在实际经营阶段看到原begin／advance，而不是让永不工作的探针报告0。同步DTO窗口应无begin／advance／assess／probe／future_sale／aid增量；UI跨帧窗口另记原Main与真实通知，不能压掉原事件。任意直接静态Flow／Thermal调用不一定经过spy，故静态图与实例动态证据缺一不可；系统IO证据亦不能由这两者代替。

## 6. 不变量、预算与实施产物

**冻结业务快照：** world全量（包括L）、pending／pending_new_round／layout_pending、侧车、I、queue及待通知数组、已发布epoch／segment／publication／eventserial／核心桶／分类／opening／summary，另取原双钟／checkpoint／可信generation及自有目录文件摘要。读者修改返回值后核另一个旧DTO与新查询；记录其相应sample_t／配置／rates／ID，不仅比最终余额。内部合法selected_cache／projection查询缓存、query_us／UI work_us有界计时环、UI fid／scroll／focus／筛选页号单列，不要求其冻结；不能用整实例hash排除一切变化，或反过来全忽略观测变化。

**活跃业务区间：** R-N有真实tick／save／queue drain，正确期望来自实际合法命令／原报告及独立整数，而非全world不变。测试读者不调用take；按阶段比较结果生产→原Main消费→两读者仍见账→卡关闭不清，明确哪些变化来自经营，哪些不得由查询产生。无需伪造队列以让读取间隙“更好观察”。

**预算：** 原 `budget_us=8000` 不提高／不改0；外层每job拟沿既有180秒watchdog，runner提前有界退出留partial。R-D双读／改写批拟各32轮；R-C约130真实online秒＋最多四API页／UI三页；R-B四页各有限循环、64/65设备边界及类型22／状态6的有界代表组合，不做全笛卡尔乘积或1000次导航；R-P短同步批／一轮已建壳导航；R-N一真实queued结果＋一短完整恢复；R-I每个采集窗数秒级、正控／冷暖分列。实际trace行／文件量／耗时逐job记，不预填通过数。超时／容量或未达前置如实FAIL／未全测，不缩断言／抬预算消错。

预计新增README自包含命令入口、固定源码／五JSON／合同／LIFE收口及本计划字节hash、driver／oracle／原guard／App身份、argv／互斥／隔离／默认目录仅metadata、fixture合法验证与真实保存、两读DTO及突变位置、筛选ID／cursor页／正文图、队列与通知阶段、step计数／缓存／静态图、动态IO原记录／正控／能力局限、原观察器trace与全mount最终硬门、所有FAIL／NOT RUN、SHA256SUMS。证据写盘在被测读窗口外；独立整数oracle不导入产品，归档audit只标执行者自查，不能替代独立复核。

后续实际实施时先提交测试／观察器／oracle，再固定**新测试源／新run**；产品应仍等于88eb7811，无overlay。本稿不提前创建目录／填虚构SHA。若报告路径后续更新，固定计划副本／Git版本与最终报告分清，driver不再把可变报告路径当不变输入。旧56个run等索引总量实施时以实际索引复算，不按本稿推算数冒称已全量审计。

## 7. 当前交接与不覆盖项

**已完成：** READ六job及真实Session／读者／筛选／预测／IO端点只读准备，LIFE验收与复核指纹核对，首建资源load边界、动态系统工具仅存在而未可用性验证的限制明确。**NOT RUN：** READ测试／探针／driver／oracle、compile／prepare、六job、动态IO权限／正控、截图、运行保护／旧索引全量复算；本次没有新的游戏或系统跟踪证据。

本批不扩V021 W/R/N/D／12次commit／11失败1成功／rename-done，不重做LIFE／REC／PUB／CASH；不跑D3b A/B/C、FT-04新增观测层成本、512KiB／16MiB／64MiB、1000次导航／8ms同域及D4全回归。不做Windows／native／真人，不出M2包，不改产品／公共DTO／五JSON／价格／经营／保存／模型。IO能力／首次壳资源边界若影响合同结论，交统筹／PM确认，不把有限“文件未变”证据当全部通过。

首提交交统筹核对切分与上述观测边界；后续按READ授权固定新源新run实施，失败即停留证。执行者交review，由非执行者独立链及统筹按范围验收；不自行关闭READ／Stage D／FT-08／M2。无PR／push／合并。本次为只读准备完成通知，无需重答已锁决策。
