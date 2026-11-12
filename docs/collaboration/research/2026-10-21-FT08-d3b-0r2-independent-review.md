# FT08-D3B-0R2｜非执行者源码／证据独立复核

2026-10-21（Asia/Shanghai）。**结论：接受限定 PARTIAL；P1/P2/P3＝0/3/1。P2-D3B0-03 继续 INCONCLUSIVE，旧 frame、本轮 repro 和 Information 组的 SIG11／exit−6 均保留 FAIL。** 没有发现需新增的产品 P1/P2；三项 P2 是既有未证门，唯一当前 P3 是本轮检查点／收尾时间纪律偏差。

接受的是固定交付的基线、复现、诊断线索及限制，**不是修复成功、性能达标、D3b 完成或统筹终验关闭**。检查点后数据不用于关闭门禁。“18:01:19 发现后立即没有新启动”不能由原始时序支持，详 D。建议停止继续校准，另立 `nav1000` 的功能／结构子任务，性能部分继续 INCONCLUSIVE；本报告不派工。

## 身份、方法与固定输入

- 复核者：本次 Codex 独立会话；`CODEX_THREAD_ID=01a15a8a-bacf-7b82-990b-d378cca4e105`；精确后端型号／档位未独立核实。
- 开始 UTC **2026-10-20 18:22:01**；45 分钟截止 **19:07:01**。UTC **18:27:17** 已形成下述独立结论，尚未读取本轮 PM 报告。先写本报告，再读 PM 作差异对照。
- **未参与执行、未参与 PM 首验、未启动引擎、未自我验收、不代替统筹终验。**
- 只读 Git 树／提交／分支／reflog、源码、JSON 和日志；用独立 Python 标准库片段重数、比较、计算 SHA256、在内存核 tar 成员与区间并集。未导入或执行仓库 parser、analyzer、runner、driver、guard、oracle；未启动 Godot／游戏／fs_usage，未 sudo/root，未建子代理。
- 唯一新增文件为本报告；不修改产品、测试、交付物、旧证据、判据或任务状态，无 commit／PR／push／merge，不接全量／D4／其他任务。
- 已恢复研究根 README、当前阶段、唯一 Idea、FT-08 任务、协作试点与需求地图、会话政策、产品 AGENTS／PROJECT及锁定规范相关章节。历史入口的旧阶段／分工不覆盖本轮明确的独立只读授权。

定位约定：`R=/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`；`P=R/product/energy-factory-formal-f1`；`E=P/docs/verification/evidence/ft08/run-20261020T173813Z-d3b0r2`；`H=E/history/run-20261020T171254Z-d3b0r2`；`O=P/docs/verification/evidence/ft08/run-20261020T132550Z-d3b0r`。源码行号绑定下列 HEAD；JSON 使用文件与字段定位。“已验证”指本会话独立静态／归档核验，不表示重新运行。

| 对象 | 已验证身份／SHA256 |
| --- | --- |
| 分支／HEAD | `test/ft08-d3b-0r2-frame-calibration`／`451ef3b073ed020852782382a4edd45f93b14a8e` |
| 父提交 | `5031b7de026da07fbaa8eb3776e4d3f75ccc9d93` |
| 产品锚／feature | `e6bfa1bbeb31353561231d1ea056ce1b10a9876f` |
| 交付报告，7,796 B | `afc3fe160e08bd3885055fb218fea17964ebe5fac9c71948cbac6983a1d93cd7` |
| 交接，2,834 B | `2a11afc8280783cde78072b6d1401cd39c7067ed8539abcf4ba7dd73565475e5` |
| D3b 计划 | `3796c547d82e1c4fe414c783d181d08920123f9ff95837292d2c5f6881175c02` |
| E/execution-package-v5.json | `1e691254f1e4121428d96d73373ec632b5267df71225b3d635c5257a4ef97128` |
| E/SHA256SUMS | `0bb5fce9a29a93fd53594fbae67d6af5b2ddee63e3fbf8373350f6df51d70db3` |
| E/analysis.json | `9a0470bd58a8f4255cd425cf9017a10406d2c8b8ec93feb1bb66d5e6ddc7a6b8` |
| E/source-manifest.json | `734313e4190e83a7ee8ecca3425c7f3a4e64cfb2c71664f184d38a1063fdb4a0` |

报告、交接均逐字等于 HEAD 的 Git blob。指定接手卡实际为 **59 行／5,901 B**，SHA `161e5e010f01570ee63f4488719d5a50322673ec52f8494a4c7db505a0d60b6e`；L54–59 仅19:0x补记，未见所述01:1x／02:13补记。不补造历史授权；当前用户明确的单任务复核授权足够完成本次只读工作。此既有入口失配不另算产品缺陷。

## 分级明细

| 级别／编号 | 裁定 |
| --- | --- |
| P1＝0 | 未建立产品业务破坏、保护失效或可信性能测量下的重大缺陷。 |
| P2-D3B0-02 | **保留 INCONCLUSIVE。** 本轮未尝试 CPU；无完整准备工作域、校准 CPU 通道或完整保守上界。 |
| P2-D3B0-03 | **保留 INCONCLUSIVE。** 原退出失败仍复现；完整 timer／deadline／可绘帧归属未完成；已有局部数据不够裁定预算。 |
| P2-D3B0-04 | **保留 INCONCLUSIVE。** 本轮未尝试堆；瞬时峰及完整新增层64MiB上界未证。 |
| P3-D3B0R2-01 | **保留，流程问题。** 45分钟停止点未执行，五组在其后启动；记录的发现时间之后仍有四组启动；收尾到提交约1h03m。新硬门不能追溯消除偏差。 |

P2-01 的旧短参考端点限定关闭不变。旧 `P3-D3B0R-01` 的入口问题在 **v5 当前 frame 入口**已修正，可认定该纠正成立；不改旧v2、不把旧0R历史计数0/3/1重写。当前0/3/1中的P3是时间纪律，不是把两个P3混成一个。READ/P2及其他任务问题不计入本子任务三项P2。

## A．边界

**已验证。** `git diff --name-status e6bfa1bb… HEAD` 共 **1,989 个 A：docs 1,960、tests 29；M/D/R及其他顶级路径为0**。父提交5031b7de→HEAD共 **253 个 A：docs 249、tests 4**。本轮四个新测试为 `ft08_d3b0r2_baseline.gd`、`ft08_d3b0r2_groups.gd`、`ft08_d3b0r2_main_only.gd`、`ft08_d3b0r2_launch.py`。

因此产品、五JSON、公共DTO、保存、旧tests／driver和旧tracked证据零diff；不是仅依产品路径白名单抽查。当前tracked status为空。两份environment登记的五JSON各5项均独立重算匹配。没有清理任何运行源／缓存或旧untracked物。

**已验证分支未移动至本轮执行时段。** 实际引用与最近reflog：0R=`788631cd…`（10月20日21:57:35+08）；bytes=`39682ad4…`（23:32:34）；C=`5031b7de…`（10月21日00:51:46）；V021原／R1=`26000546…`／`210ccc5e…`（10月20日16:21:39／16:54:37）；READ A1/B1/B2/B3/B3R1/B3R2分别为 `b9119116/5cd44bdd/1ea48be0/991ac7bf/ec024949/bd72be26`，最近移动均在10月20日11:21–15:04。feature仍e6bfa1bb，最近移动10月20日10:42:40。以上均早于本轮开始10月21日01:10:30；不把另一分支专属文件不在当前树误判为删除。

**已验证冻结源。** H与E的manifest各有 **1,559 originals**，全部路径／SHA等于固定父提交选择集合的Git archive；分别加 **1／3 overlay**，source tar为 **1,560／1,562成员**，集合和逐文件SHA全部相等。三个overlay与交付测试一致，E现场source相同成员也无漂移。两份texture tar各 **1,394文件／697组**，cache SHA、原资产SHA与source_md5均相符。H所有归档文件与原 `run-20261020T171254Z-d3b0r2` 对应原件逐字相同。

定位：`launch.py:123–149`；H/E `source-manifest.json:$.base/originals/new_test_overlays/caches`。H source tar SHA `a4d2a73e3b0adc32b9264953a7d9cabdc90357f8735757507d5c2d044ddb5002`；E source tar SHA `be24de6dae4ea42cd4192adec9927c2faa8fac2ffb4279dd166797f06009806a`。

## B．无wrapper基线与原0R复现

**已验证，直接重数每份 `result.json:$.results[]`，并独立读进程退出，未用报告总数代替。**

| 证据目录 | 检查／非true数 | 进程退出 | PID／启动UTC |
| --- | ---: | ---: | --- |
| O/frame | 42／0 | −6，FAIL | 47563／13:28:59.692 |
| H/repro | 42／0 | −6，FAIL | 88616／17:26:12.687 |
| H/baseline | 46／0 | 0 | 2002／17:36:30.968 |
| E/main | 39／0 | 0 | 34085／18:01:08.683 |
| E/shell | 39／0 | 0 | 34405／18:01:25.882 |
| E/obs | 40／0 | 0 | 34527／18:01:32.459 |
| E/projection | 41／0 | 0 | 34703／18:01:39.875 |
| E/information | 42／0 | −6，FAIL | 34826／18:01:46.242 |

三个FAIL的 `stdout.txt:4,7–8,13–14,31` 分别保留脚本绿数、signal11、recursive_mutex与AppKit terminate栈；`exit.json:$.timing`记录−6、stop=null、pid_ended=true。SIG11日志与−6返回值是不同层事实，不互换数值。空stderr不等于无崩溃，栈在stdout。基线wall6.311s，复现wall15.279s；都不是性能样本预算。

**已验证同业务／同保护，限定为插桩整体对照。** `baseline.gd:34–66` 与旧 `ft08_d3b0r_runner.gd:252–300` 都用相同boot helper、合法8台种子、原Store／Codec、四页、各推进1秒并自动20帧、Tab输入、2帧、关页、原resume通知＋2秒恢复、再等20＋3帧，原预算8000。八份 `pilot.json:$.short_recovery` **完整结构相等**，包括world、last_report、checkpoint6、budget8000；不是只比t。基线记录119 drawable frames。

H的基线与复现使用同一冻结source、engine、sandbox profile、guard和图形argv：1280×720、GL compatibility、UI150/day；引擎SHA `c7cccbf8fb143e34e02fd6521e09be2c2b974f0d5db080b19071c9c570718ccf`。原0R的environment仍有headless模板文字，但原frame实际argv及pilot为macOS图形入口，不能以模板推翻实际入口。

每个新运行的observer归档都恰有1个精确绑定Recording及1个原RealSession，health全true，registered=archived=2，原最终门未改（`ft07_ui_runner.gd:228–291`）。Recording在这里是保护挂载，空交易counts不冒充完整交易覆盖。

基线原Main/Session/Obs/Projection绑定与各页原Shell断言可核（`baseline.gd:38–45`、`H/baseline/pilot.json:$.bound_scripts`）。但“差异仅wrapper”不能理解为只替换一个类：基线同时去掉计时trace、帧/changed标记和负控，测试封套及资源预载也不同；继承base runner仍preload TimerObs而不实例化（`ft08_d3b0_runner.gd:3,94–125`）。这是同业务的插桩体系对照，不是严格单一因素实验。

**推断。** 支持“本次插桩体系相关触发，不能直接归为纯external/environment”。单次成功基线不能排除平台／时序交互，更不能证明产品在所有条件下无退出问题。

## C．Information分组与根因边界

**已验证。** `groups.gd:16–25,36–54,81–97` 为累积组：MainOnly→TimedMain（含Shell）→替换Obs→替换Projection→加SceneTree process_frame、RenderingServer pre_draw/post_draw、changed标记和旧负控。MainOnly与TimedMain包装同六方法；TimedMain继承副本相对原Main只有一处Shell preload差异。adopt保持引用并核is_same（旧Obs/Projection wrapper:5–12）。

最后一级同时增加多个因素：前三条外部信号、changed marker，以及marker overflow/missing-exit负控。stage1–4也保留input marker，但不建立三种外部帧信号。四个退出正常组与一个退出失败组支持**缩小到最后一组增量或它与既有插桩的交互**，不排除早期wrapper在组合中的贡献，也不是独立因素二分。

**假设／待验证。** 外部回调存活到退出、trace静态资源寿命或负控残留可能相关；没有逐项分离或精确native责任证明。栈不足以定位某函数为根因，不能把Information测试组名称当产品InformationShell缺陷。

**已验证候选未运行。** `groups.gd:89–94` 的 `--lifecycle-fix` 候选断开三个外部帧信号并禁用Trace；`launch.py:235–237` 只在fixed标签传入。所有实际组argv无该flag，pilot.lifecycle_fix=false；不存在新fixed job输出。`E/fixed/`是冻结文档目录，不能误认成修复运行。只有候选源码和 `incidents.json:$.late_entry_negative_control` 的拒绝记录，不构成修复成功。

## D．检查点纪律裁定

**已验证时序。** `E/initial-state.json:6–7`、`incidents.json:8–14`：开始17:10:30，45分钟点17:55:30，自报检测18:01:19。五组实际启动18:01:08.683至18:01:46.242，全部晚于45分钟点，第一组晚5分38.683秒。更精确地说，shell、obs、projection、information四组还晚于自报检测时间。因而交付报告L9“发现后停止新增实验”和incidents.response不能按“18:01:19之后立即没有新启动”承接；可能的记录时点／批处理调度原因未证，不能猜测执行者主观意图。

60分钟总上限为18:10:30。`closeout-integrity.json:$.utc=18:06:02.959194`，`final-validation.json`自报末次命令362.294秒，18:12:45记超时；HEAD提交时间实际 **18:13:27**，距起点 **62分57秒**。提交时间可独立核；362.294秒工具墙钟及早先报告落盘时点仅有执行者交付记录，不冒称本会话看到原工具回执。

**裁定：流程P3-D3B0R2-01成立且保留，现证据不足以升级为新增产品／交付P2。** 理由：超时实验、进程FAIL与NOT RUN未隐去；退出门、原预算、产品、隔离与旧证据未改；后检查点组显式不用于关闭门禁；本轮仍PARTIAL。它影响的是执行纪律和这些组的验收资格，不推翻检查点前的基线、复现及“仍缺证”的结论。不得据超时组关闭P2-03；若以后以它们宣称修复／放行或掩盖越权，应重新定级。

最终 `launch.py:187–193` 在process gate之前检查到期；实际运行版本与最终版本分别保留，差异见 `checkpoint-hard-stop.diff:3–22`。**静态已验证／运行记录有限**：incidents记录过期fixed入口exit1且未启动引擎，但没有单独完整原始命令stdout/stderr回执，故只承接“交付者记录了拒绝，源码顺序支持该结果”，不称本会话独立实跑通过。

该硬门只约束每次新启动；prepare时间起算（L130–134），不会自动扣除prepare前的任务耗时，也不硬终止已启动worker或归档命令。它不能证明后续必然遵守全任务45/60分钟盒，不能关闭本P3。

## E．P2-03／CPU／heap与计时覆盖

**已验证局部trace算术。** 从raw按width10、markers按width4独立拆分，核非负区间、父子包围与process/drawn起止一致；逐方法次数、直接子段并集扣除的exclusive、obs/projection/shell按process的union与E/analysis相等。

| 运行 | interval／marker／方法数 | 局部新增段并集（µs，跨整个短窗口） |
| --- | ---: | ---: |
| 旧0R frame | 348／356／30 | 78,223 |
| 本轮repro | 355／358／32 | 91,690 |
| main | 134／4／5 | 0（没有所选新层前缀，绝非零产品成本） |
| shell | 298／4／18 | 70,801 |
| obs | 336／4／29 | 83,417 |
| projection | 349／4／32 | 69,964 |
| information | 349／356／32 | 70,388 |

Information标记为process/pre_draw/post_draw各115、changed7、input4。没有把Main包围段全计新增层，没有把父子inclusive相加，也没有以这些局部总数作完整帧、p95或CPU。新增组数量差不能当“性能优化”；调度、深快照与动态名字登记仍污染数据（`ft08_d3b0_runner.gd:128–134`；`trace.gd:22–60`）。

**已验证未完成／待验证完整域。** `timer-coverage.json:37–53`、报告L34–38准确保留：精确原Session.frame入口／出口和absolute deadline创建传播、启动/reset/static balance、所有匿名/native与页面子回调、全工作线程归属、任意调度下完整可绘帧映射、开关扰动校正、interval overflow独立负控。原 `session.gd:720,724–734` 和Main:127–158仍是未改变的产品路径；只包Main不能证明完整Session／同帧域。实际负控是marker overflow和missing exit，不能充interval overflow正反控。

**P2-03裁定：继续 INCONCLUSIVE。** 同时保留三个frame进程FAIL；“脚本42/0”和“进程FAIL”不互相替代。即使未来生命周期候选exit0，未闭合的覆盖／deadline／扰动和样本仍阻止关闭此门。计划§4（L62–68）、§6（L91–115）要求同源、透明端点、并集归属、同一8000µs截止、20预热／100有效样本及独立类别；当前不满足，不能裁定4/8/16ms或50ms CPU通过／失败。

**P2-02/P2-04：本轮未尝试，继续 INCONCLUSIVE。** 可见新job仅compile、baseline、repro和五组，launcher白名单明确frame-only（L191,251–260）；未执行CPU/heap通道。NOT ATTEMPTED不是新失败。旧CPU/瞬时堆证据限制沿用，未以elapsed、节点数、RSS或JSON替代CPU/64MiB堆。

bytes/C限定结论沿用 `R/research/2026-10-21-FT08-d3b-bytes-coordinator-acceptance.md:3,29–47`：P2-BYTES-01/P3-BYTES-01已限定关闭，不在本任务重开，也不外推为CPU/frame/heap通过。

## F．v5、保护、索引和旧证据

**已验证v5入口。** `execution-package-v5.json:$.entry_for_short_pilot/frame_runnable_entry/prepare/source_setup/fixed`统一0R2 launcher和d3b0r2新标签，base5031b7de／产品锚／计划SHA正确；四份delivered_tests哈希均匹配。9条actual_runs的实际argv逐数组等于H/E各job argv，run-id与证据路径一致。顶层frame入口是wrapper-free baseline短入口，不是假装完整timer执行器；`measurement_entry=null`、full100未实现／未跑。

新任务若复用须独立固定base checkout＋准确overlay，不能reset交付分支；当前HEAD直接prepare会因BASE检查拒绝（`launch.py:123–145`），source_setup已披露。实际H launcher SHA `7a8cdd4e5a2cf41d26d58954a978bc05c4b9a9e5900d504e9196b86caf89afcd`，E实际launcher `fe91a0be98723f04be2c45d661c144d8fc19d549cbf0831bf124fa2f144850e2`，最终launcher `b1098e739480aaf677671fc002ee372be179ad60ae2df877575ed3d092952d69`；最终副本与交付tests逐字相同，没有把新增硬门说成旧运行时已有。

**已验证保护至源码与归档。** guard副本SHA `9c969b4d8b3f172983a495453d1e9e3cdc33f19b23e3844b706996b083d09330`与原件一致。`launch.py:44–62,149–182,193–247`保留仅lstat默认根、HOME访问隔离、canary读写拒绝、启动前后互斥、源hash绑定、180s watchdog；`guard:145–163`独占规范化log／verification路径。终止仅用自身Popen child，180s后先terminate，再最多10秒等待／kill，不能把180s称绝对总进程时长上限。

H/E canary各exit0、stdout为`['r','w']`、前后SHA相同；7＋13份process-gate全clear；9份exit的默认根metadata前后相同。当前H/E内writer.lock为0；原unmount走Main._exit_tree→session.shutdown（`ft07_ui_runner.gd:246–253`、Main:121–123），没有锁删除补救。可见源码／argv／记录未显示sudo/root/fs_usage、杀用户进程、新native／依赖／权限。metadata相同不单独证明无IO，本项不关闭READ。未自行运行新的进程探针或触碰真实默认存档。

**已验证索引与保留。**

| 索引根 | 独立重算 |
| --- | ---: |
| E最终0R2 | **246／246** |
| 旧0R `run-20261020T132550Z-d3b0r` | **376／376** |
| 旧0 `run-20261020T121053Z-d3b0` | **278／278** |
| bytes最终 `run-20261020T150825Z-d3bbytes` | **686／686** |
| C早期 `run-20261020T162006Z-d3bc` | **174／174** |
| C最终 `run-20261020T163248Z-d3bc` | **182／182** |

E的required-inputs15组、fixed-materials22组，副本和当前源文件均匹配登记SHA。旧失败及v2/v3/v4未改；v2 SHA `5731f085a6cf7db5d743b0616fb0ed871750b9195ba79b976a58251dc1ec9cdb`，v3 `bc5895540b4f3a517ea53bcc376084d4088d86828cdbc4af79024341b5e58b8d`，v4 `c1838a0bc1f3016f65d7693aca841001ab61e2a091ebdaaa3580c4f79aefaefd`。V021/READ不变由Git／引用证据约束，本轮不冒称重新遍历其所有untracked文件。

交付报告L54／final-validation写“252暂存、245哈希”是收尾时点记录；本次最终提交为253新增、最终索引246，增加的 `final-validation.json` 自身也入索引（SHA `7f74403d452d9dbd3e208e9630d7f72a704c524b320e3cc2e675d49f04892b6f`）。应使用本报告最终实数，不把差1误判为证据损坏，也不另加重复P3。

## G．下一步建议与不应做的事项

**建议／推断：停止当前校准，优先另立 `nav1000` 功能／结构子任务；不是完整nav性能job。** 新增信息已能缩小退出触发组，但生命周期候选即使成功也不能补齐完整frame/deadline、扰动、CPU、heap或样本。因此不应让再一轮通道探索成为全部后续子job的共同前置。

最小下一任务范围：固定产品锚、最新交付、已验bytes/C夹具和原保护，新test-only文件／新run；按计划L80做真实四页／选择／筛选／分页／关开1000次、≥65设备与>64真实事件、10×100块，保留原业务／mount／退出门，在0/100/250/500/750/1000记录稳定节点、订阅、引用、DTO／缓存／游标及业务不变量，必要字节规范沿用已核工具。只裁功能与所记录结构增长；瞬时堆、完整frame及其性能预算明确INCONCLUSIVE。若基础计数端点或合法夹具不能在独立时间盒内建立，交PARTIAL停，不顺带展开FT04或修产品。`ft04`后续同样可另拆完整业务／结构回归；本轮2秒恢复绝不充长FT04。

**有界生命周期修复是否值得：有诊断价值，但不建议作为立即下一步，也不值得以“关闭P2-03”为目标继续。** 若统筹另行选择先处理退出，最低方案必须在新任务中写清：只研究Information组外部回调生命周期；先把信号和负控因素分开，固定相同业务／保护；可审的具名callable、对称disconnect和退出前连接状态／Trace状态记录，不能删除业务或失败断言。现有候选只断三条外部信号，changed marker及负控效应仍须分清。

该备选建议限定**总20分钟、前15分钟最多四个预先列定的诊断worker，最后5分钟归档；不自动续轮**。任务总起点必须覆盖prepare前时间，每次新启动按绝对停点检查且给180s worker留余量；到点、同样SIG11、业务/保护失败、需新权限/native/产品seam或新根因分支即停。即便exit0，也只可报告退出条件变化，P2-03仍由完整覆盖另判。这是备选方案，不是本会话派工、授权或已运行。

**不应做：** 复跑到绿后覆盖原FAIL；把超时组补认成按时验收；因栈符号直接改产品；把基线成功称已排除一切环境因素；绕过guard/HOME/canary、增加权限或重开READ root工具链；延长watchdog／放宽预算／降低样本；将短pilot循环100次当完整性能样本；把JSON／采样峰当瞬时堆上界；直接启动全量、D4、CPU/heap探索或宣布M2 Ready。

## 仍开放项

当前P2-02/03/04和P3时间纪律、frame退出机制／候选NOT RUN、完整timer/deadline/扰动／帧映射；完整A/B/C独立worker、输入／确认／恢复矩阵、20预热/100有效性能样本、1000导航和完整FT04。旧0R历史0/3/1与旧FAIL保持历史原貌；bytes/C限定关闭不扩张。

READ INCOMPLETE／IR-READ-01/P2、V021整体、Stage D、D3b全量／D4、FT-08、FT-06/FT-10、M2、Windows/native/真人及真实OS故障仍开放。产品复核结果为真实的有限基线／复现与不充分的计量域；协作结果为证据保留和独立只读复核成立，但检查点纪律不通过，不能被PARTIAL接受掩盖。

## 与PM的最后差异对照

**阅读顺序已留证。** 本报告A–G、分级、门状态与下一步建议先独立落盘；UTC **18:30:22.456576** 计算对照前版本为 **22,952 B**，SHA256 **`60f501e5c89f2e79303a6cbcd26e1f9b64ce79a0d6eff5a9d669225945e5e345`**。这个SHA定位对照前快照，不是最终报告SHA。

当时指定PM文件尚不存在；随后的项目内查找发现已落盘。UTC **18:31:11.874629** 首次读取 `R/research/2026-10-21-FT08-d3b-0r2-review.md` 全文：**29,201 B**，SHA256 **`c82c7014672b9e844a8fcc847e765abe59612a8e49dae04d947b797537e19a1d`**。用户随后明确要求按该实际读取版本完成对照，不追随PM收尾微调。本节只绑定此快照及其中行号；不声称审过其未来版本。

| 对照项 | 一致／分歧与定位 |
| --- | --- |
| 总结论与计数 | **一致。** PM L3–7、48–59同样接受限定PARTIAL、0/3/1；不关闭任务，不将旧frame失败改绿。 |
| 边界／固定源／最终计数 | **一致。** PM L63–92与本报告A/F均为产品锚1989新增、本轮253新增、最终246项索引；1559 originals及1/3 overlay，旧引用未移动。 |
| 基线与复现 | **一致。** PM L96–112同样核46/0 exit0与42/0 SIG11／−6；完整short_recovery相等，并限定为插桩整体对照，不能称严格单一变量或完全排除环境交互。 |
| Information组／候选 | **一致。** PM L116–132与本报告C均只将最后累积增量作为诊断线索；信号、changed与负控尚未分离，候选NOT RUN，不能裁产品缺陷。 |
| 检查点时序与级别 | **一致，双方独立从process记录发现同一矛盾。** PM L140–161同样指出18:01:19之后仍有四组启动，约1h2m57s收尾，维持一项流程P3；不猜测主观原因，不用超时组关闭门禁。 |
| P2-03／CPU／heap | **一致。** PM L165–183与本报告E的局部计数／并集、覆盖缺口和三个INCONCLUSIVE相同。成功退出也不自动补齐完整timer／deadline。 |
| v5／旧证据／保护 | **一致。** PM L187–210同样区分实际版／最终版、baseline短入口和完整测量入口null、保护与旧FAIL保留；不把incidents中的拒绝登记当独立实跑。 |
| 主路线 | **一致。** PM L214–221与本报告G均建议停止校准、另立nav1000功能／结构任务，frame／CPU／堆门继续开放，FT04另案。 |
| 备选生命周期试验 | **建议细节不同，非验收事实分歧。** PM L223建议30分钟实验／45分钟交付，最多一轮无修复／断连接配对及一次确认；本报告在读PM前已建议更紧的15分钟实验／20分钟总盒、最多四个预列worker并先分离因素。保留本报告的较小投入建议，两者都不是授权，也都不以退出绿数关闭P2-03。 |

PM额外指出硬门在source hash重算前检查、真正spawn前未再次检查（L159）。本会话已独立读到 `launch.py:188–209` 的相同顺序，支持这一限定；它进一步说明硬门不是完整任务时限保障，不改变本报告D的P3裁定。PM关于cleanup应覆盖提前返回的建议也有源码依据（`groups.gd:44` 可能在L89清理前返回）；本候选未运行，不能据此新增已发生的故障。

本报告的独立证据、门状态、级别、主路线及备选时间盒均未因阅读PM而改变。PM对实际引擎二进制重算、旧报告指纹等额外检查不自动列为本会话成果；本会话的独立检查以A–F所列范围为准。双方相同结论不等于新增一次实际运行。

**最终身份重绑（已验证）：** 按用户补充要求，于 UTC **2026-10-20 18:34:59** 只读重读PM最终版，实测 **29,437 B**，SHA256 **`b685aba56044d3b21b41c577f9bb4d0b264a5b8261e00b27b88a152055762666`**。相对上述29,201 B版本，差异仅为末尾最终交付声明前新增L233–234的收口注记及空行，共236 B（核对时间、时间盒／未压缩、固定身份及工作树核对、仅新增报告／未commit）；在内存移除这两行后，字节数及SHA精确还原为29,201 B／`c82c7014672b9e844a8fcc847e765abe59612a8e49dae04d947b797537e19a1d`。无实质结论变化，本报告对照结论重绑至该最终身份，仍为 **接受限定 PARTIAL／P1/P2/P3＝0/3/1，P2-03继续INCONCLUSIVE**；既有独立证据、判断及建议差异均不变。本次只追加此条说明，不修改其他文件，更新本报告SHA后停止。

## 最终交付与停止

已完成指定A–G、P2-03与检查点裁定及固定PM快照差异对照；没有上下文压缩、降判据或超出45分钟盒。唯一新增产物为 `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-21-FT08-d3b-0r2-independent-review.md`，最终SHA256见交付回复；无commit／PR，不改任何任务状态。

**未参与执行、未参与 PM 首验、未启动引擎、未自我验收、不代替统筹终验。** 本独立复核完成即停止，不派工、不接全量／D4／其他任务。本次为完成通知，无需用户回复。
