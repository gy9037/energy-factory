# R9g10 离线性能诊断独立审查

状态：**review；独立接受有界诊断结论及后续热点范围，不验收性能达标。** 13秒性能失败成立；本轮没有产品优化，五向量不是优化后等价证明，≤3秒目标不变。

## 接受、角色与证据

本人 `/root/release_gate_audit`，thread `01a1a6c2-1b63-7810-80a4-d2f6fa780bb1`，实际 `gpt-6-astra/high`（自身 rollout 本轮 turn_context 已核）。接受时间2026-11-05 15:18:26 +08，见[接受回执](2026-11-05-r9g10-independent-review-acceptance.json)。曾做性能静态预查、字体及首击审查，未实现或运行本轮实验/产品，不称盲审。实读 R/P AGENTS、任务、协作规则与性能合同，并从固定 `9965ab3f0f3a61b4eb07b847989839e6e0b6dd6b` 取源。

首份运行中快照178文件明确标 unsealed，位于 [snapshot-manifest.json](2026-11-05-r9g10-independent-evidence/snapshot-manifest.json)，不覆盖原件。独立校核脚本 [recheck.py](2026-11-05-r9g10-independent-evidence/recheck.py) 和 [recheck.json](2026-11-05-r9g10-independent-evidence/recheck.json) 只读字节/原始结果，没有启动 Godot、GUI 或任何产品进程。后续正式封存另记，不将首快照冒充最终全集。

原执行者于15:22:14.691977 +08交review并本人释放GUI。本审查已核正式报告 `research/2026-10-30-ui-design-pack/r9g10-offline-performance-diagnostic.md` SHA256 **`ad481cfe4ffa48461e4d3df30168f98f7f36a10e24570e6cefa08b9904895643`** 与delivery相符；**196/196 manifest文件的hash和bytes全符**。正式字节保存到本证据目录 `sealed-snapshot/`，独立结果见 [sealed-checks.json](2026-11-05-r9g10-independent-evidence/sealed-checks.json)。GUI释放仅引用该时点回执/各子运行已退出，不把它外推为本报告完成时没有后续新引擎。

## 原性能失败和时间口径

| 运行 | mount→ready | 进程 elapsed | 初始job / 尾段ticks | 退出及结果 |
|---|---:|---:|---:|---|
| off8 | 13311.039 ms | 15.061453 s | 28800 / 12 | exit1；唯一失败为>3000ms |
| off24 | 13442.367 ms | 15.072350 s | 28800 / 12 | exit1；唯一失败为>3000ms |
| profile-full8 | 13805.003 ms | 15.259770 s | 28800 / 13 | exit1 |
| fine-full8 | 13915.880 ms | 15.460991 s | 28800 / 13 | exit1 |
| quiet-fine-full8 | 14015.819 ms | 15.697818 s | 28800 / 13 | exit1 |

off8/off24是实时wall/mono、1280×720、UI100、8设备、实际导出PCK、Apple M1 Max的独立新目录样本。探针从 root.add_child(main) 前计 mount，包含场景初始化/首帧等待/恢复；process elapsed还包含引擎加载、种档、写报告、退出和driver轮询，不能混称13秒与15秒两个恢复结果。首帧分别577.148/531.981ms；longest_frame从首帧之后开始统计，不能拿其96.552/92.402ms当整个启动过程最坏帧。

种档 anchor 在创建前读取，初次C0稍后执行：off8初始credit28800000ms、trunc945ms；off24 credit同值、trunc57600891ms。默认cap28800秒，因此off24并未模拟86400秒。初始job1完结后，运行实际耗时产生job2，credit12707/12887ms，完成12 ticks。正确计数来自 recovery_jobs[].ticks 之和28812，并有保存边界/seq旁证，不能由旧错误字段 simulated_ticks=0说未补算，也不能仅用world_t替代逐job口径。

终态ready，tick_job/catchup空、queued=0、最终保存revision12；原失败exit1保留。探针检查种档失败、viewport、28800初始ticks、残留工作和有界超时；driver保留脚本错误/缺输出/超时而非自动改成功。本轮未触发所有这些负面分支，静态存在断言不等于它们都做过故障注入。

**字段解释修正：** 正式 `job-accounting.json` 的 `save_elapsed_us` 是C0保存前到终批保存后的**整个job跨度**，包含模拟与帧等待；off8 job1为12685339µs，等于14499202−1813863。该job的9次save边界单次耗时相加仅33332µs。不得把前者误读为存档耗时；应保留原字段，并在消费报告中称其job边界跨度或追加更准确字段名。正式报告没有据此归因存档，故此命名问题不推翻诊断结论。

产品 `docs/P3-contract.md:19` 明确“参考机器离线≤3秒为性能目标，超出先剖析，不直接换平均数”；本次满足剖析任务的一部分，不满足性能门槛。也未建立全部参考机器/Windows/最大合法档位性能矩阵。

## 计时副本可信范围

初版 `profile-session.gd._init()` 安装 profile-operating，但固定 `session.gd:146` 的 start 随即重置 `operating=OperatingStep.new()`。因此 profile-full8/profile-session8没有 operating.begin/advance 项是**观测缺项**，不能解读为零耗时；batch_run的exclusive中仍含这些未细分操作。原副本/结果保留。

fine-session 是固定Session的隔离副本：保留原运算，重命名原方法并用计时wrapper调用，在实际batch调用点包裹deep_copy/balance/begin/advance/capture_step/batch_add/seal_batch。本人移除已声明计时与wrapper、还原唯一拆开的capture_step表达式后，与固定Session逐字节相同。run/fine/quiet三份启动manifest登记的所有GDScript hash均与读取时文件相符；fine副本hash `6db14e7943b24e486e225daefc5e69031b17d390a811eb1a63e47648d6bced6b`。

profile-clock以栈计算inclusive和exclusive，离开子段将elapsed加入父child后相减。本人数值核验四个fine/quiet运行：open_stack空，**全部exclusive之和精确等于session.start+session.frame顶层inclusive**；不存在把父子inclusive全部相加当总耗时的问题。计时基于Time.get_ticks_usec，是段内墙钟而非线程CPU；调度、日志及计时器自身开销仍可能落入相关段。进程child_cpu是另一口径，不拿两者混算。

| 不重叠段，秒 | fine-full8 | quiet-fine-full8 | quiet固定钟session8 |
|---|---:|---:|---:|
| operating.advance | 4.7823 | 4.8085 | 4.6665 |
| observations.capture_step | 2.1252 | 2.1486 | 2.0413 |
| batch_run其余exclusive | 1.5789 | 1.5610 | 1.2150 |
| before.deep_copy | 1.2060 | 1.1768 | 1.0946 |
| session._progress | 1.1245 | 1.1428 | 1.1198 |
| observations.batch_add | 0.5546 | 0.5588 | 0.5352 |
| session._save exclusive | 0.039附近 | 0.0393 | 0.0312 |

fine-full8/quiet-full8总计时分别11.773793/11.798744秒，mount分别13.915880/14.015819秒。剩余时间包含Session段外的UI/帧等待/初始化和调度，不能全归因渲染或GPU。固定钟headless没有实时尾段、UI场景和逐帧引擎等待，不能用其10秒替代全场景13秒验收。

profile600/profile2-600仅600 tick微基准，涉及分拆副本重复测量；其Tick total、Operating total、thermal adjacency及_heat互有包含关系，不能相加。全28800路径细分确认了主要热点类别，但尚未把Operating内部全部时间分配到Flow/Thermal，微基准的投影9.4秒也不是8小时恢复实际耗时。

## 等价基线的实际覆盖

`r3_recovery_equivalence.gd` 与固定源码字节相同；五组a/b都以同一脚本、同PCK、相同固定wall/mono重复，各输出JSON字节完全一致。只 scrub epoch/cursor/episode_id；world payload、保留下来的保存文件hash、recovery/events/latest_step/window60都参加比较。五组结果的已留保存文件hash逐个符合，全部运行目录54份存档envelope有效。

| 向量 | 终态与模拟量 | 实际覆盖限制 |
|---|---|---|
| 2h | ready / 7200 ticks | 正常8设备固定钟 |
| 8h | ready / 28800 | 正常8设备固定钟 |
| 8h-broken | ready / 28800、9设备 | 加一台临坏G1；实际report repairs/first_aid/heat_broken均0，不能凭名称声称维修/救助已跑 |
| 26h-cap | ready / 28800 | trunc64800000ms，验证18小时截断；不是26小时有效模拟 |
| 8h-budget0 | ready / 28800，28792帧 | 极小预算拆帧；不是所有跨帧恢复、故障/legacy分支 |

profile-session8、fine-session8、quiet-fine-session8的输出各与eq-8h-a字节相同，支持该单一向量下计时副本未改变所记录输出。**没有优化版，不能称“优化后五向量等价”。** 五向量也不覆盖全部legacy、repair/aid、保存失败重试、全部合法容量和随机ID语义；原script输出files只列运行结束仍保留的3代文件，不能称每一次历史提交文件均保全。fine save_boundaries另提供C0与8个批次的计时/元数据，不等于各代完整payload。

FT06 before跨帧断言仍有效：before必须是每tick前的独立精确快照，不能删 `_batch_before = _batch.duplicate(true)` 或改成别名。原R4去复制尝试及V06不确定失败未被本轮消除；旧失败、相关FT04/05/06/08断言和scrub范围不得放宽。

## 统筹Orca导航的时间背景

已读并保留 `logs/coordinator-run934-actual-dispatch.json` 和执行者coordinator-gui-call-times。fine-full8进程15:13:59.184–15:14:14.633；统筹15:14:04.875选择会话与之重叠。fine-session8为15:14:14.646–15:14:25.840；统筹15:14:14.653读AX/截图、15:14:23.691切页与之重叠。15:13:49/56发生于fine子进程前，但是否仍有延迟工作不由调用起始时间保证。

正式coordinator-overlap-comparison还登记off8期间15:03:02.204“恢复现有会话操作文档”的工具调用，非本批Orca切页；不能把“前两样本没有这批导航”改写成“完全没有任何统筹工具活动”。off24无该表内同期调用。这里只按调用派发记录列背景，不把文档恢复称为已证抢焦点。

quiet补轮15:18:13.960–15:18:29.645和15:18:29.658–15:18:41.080，在已登记的这些统筹导航/发信动作之后，仍约14秒、热点相近。其含义是**补一组无已登记同期统筹GUI调用的重复测量**，不是绝对机器空载证明。不得把性能失败归因这些导航，也不能宣称前轮完全未受影响；原污染背景不删除，quiet不会覆盖原fine。

## 可交原唯一执行者的最小后续建议

下列是待统筹裁定的隔离实验候选，不是本报告授权产品优化。每次只改一个可证伪点，先固定基线，再做同输入逐tick/批次输出和全场景性能对照。

1. **优先细分Operating内部并验证纯派生计算复用。** 全程约4.8秒最多；固定Tick.step/Flow/Thermal的600 tick数据仅指方向。先对真实28800路径细分，若测试缓存场地设备分类/静态邻接，明确布局、旋转、类型、场地、状态和版本失效键；逐秒Flow/热量/寿命/售电仍全跑。不能据“停产尾段”跳过整段tick。
2. **观察数据对象生成和汇总。** capture_step约2.1秒、batch_add约0.56秒；定位observations.gd:193的_packet/metrics/zeros/现金合并的分配和转换。可以提出保持完全输出与独立所有权的构造优化实验；不得删逐tick收入、valid校验、field_ticks、serial、开闭余额、最后真实步或发布边界，不把共享可变零表当副本。
3. **保持FT06快照的复制成本。** 约1.1–1.2秒已实测，但即使全部消除也远不够3秒。仅研究等价的独立完整快照表示或构造；先有接口/字段及alias不变量证明，再经统筹判范围。默认保留当前deep copy；跨帧legacy/成就/教程/repair/aid测试必须补到实际触发分支。
4. **进度路径的重复索引/转换。** _progress约1.1秒，固定Progress.advance_candidate每tick执行销售、连续条件、A06和教程检查。先逐子阶段测，再考虑同一调用内复用纯索引；不得跳成就/教程事件或将before改成步后世界。若优化只改善这一项，不承诺3秒。
5. **保持保存语义。** 本样本_save约40ms，优先级明显低于上述热点；没有依据通过减少C0/批次保存、跳World.validate或异步写入追3秒。batch_run剩余约1.56秒也需继续测量分解，不能全部算成可删业务开销。

任何下一步均需真实repair/aid/legacy/failure向量、FT06跨帧断言和原相关suite；最终重新固定新源/PCK，原off8/off24完整场景≤3秒及独立审查仍须完成。本人不运行/实现、不改经济/content/占地/存档，无commit/PR/push/merge/发布。

## R9g9 身份补充接续核对

按统筹要求只读新增 `native-first-click-r9g9/launch-identity-supplement.json`，15:15:14.391123 +08，SHA256 **`8807a5677defa0f64f592a3da9efa32ec3bdeba721275d9529942a59e89afdb6`**。10轮记录的原launch hash、argv、PID/start及实际argv[0]当前文件hash均匹配，历史exe字段原样保留。Godot实验为 `c7cccbf8…`，正式exe为 `904e399c…`，PCK仍 `f31fb0bb…`，diag-main仍 `4bf01af5…`。

这项追加已充分澄清此前独立报告指出的“launch.exe_sha256错误代表实际Godot”问题，**无需再重复要求同一字段澄清**。补充明确写 `_now` 且承认launch未冻结实际加载脚本字节；replay1/2/3等旧轮不由当前脚本hash追认加载版本，diag-native1也不因此变成成功加载诊断。故加载时字节缺口、默认档误启动、00覆盖和原A3 OS触发UNKNOWN继续保留；身份澄清不是原生复验通过。本接续报告追加新事实，不改前一审查的历史hash与当时结论。
