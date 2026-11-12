# off8/off24 性能只读诊断准备

**结论：固定9965候选的约14秒失败成立；现有证据足以派原执行者做受控诊断，不能据此降目标或改经济。** 本轮发现一个可先修的测量缺口：发布探针错误读取补算计数字段，且exit0不带性能断言。下一步先补测量闭环，再按新剖析结果选择语义保持优化；没有证明“必须改经济设计”或“任何逐秒实现都不可能3秒”。

接受及身份：[acceptance](2026-11-05-offline-performance-preflight-acceptance.json)；审计者 `/root/release_gate_audit`，gpt-6-astra/high，thread `01a1a6c2-1b63-7810-80a4-d2f6fa780bb1`，未参与产品实现。使用 [diagnosing-bugs技能](</Users/guoyong/.agents/skills/diagnosing-bugs/SKILL.md>)组织证据和后续闭环。统筹明确本轮只读、不跑Godot/GUI，原A3即将独占，因此**未执行技能的复现/最小化/修复阶段**，不宣称完成根因诊断；下面是已有执行证据审计、静态调用路径和未来诊断任务，不以“等待审批”掩盖未执行。

## 1. 目标依据与当前失败

实际读取P `docs/P3-contract.md:4,17–19`：≤3秒是参考机器上的**候选性能目标**，超出先剖析，不换平均收益。`docs/decisions/DR-006-p4-limited-gate.md:11`保留3秒未达风险和准确逐tick。R3/R4任务明确要求继续向≤3秒优化且不改经济/content/占地/存档契约。当前R9g6任务只授权跑新测量，不授权在UI返修中扩做业务性能改造。

R4报告§18.1的“例如8小时≤15秒”只是方案建议；现有决定搜索未发现已批准替换≤3秒的记录。`decisions/2026-10-21-m2-new-layer-perf-inconclusive-acceptance.md`接受的是M2新层特定CPU/帧/堆项INCONCLUSIVE，不是off8目标放宽或发布豁免。目标的候选属性要如实保留，也不能自行把14秒判PASS。

独立核固定源码/tests `9965ab3f0f3a61b4eb07b847989839e6e0b6dd6b`；实际PCK SHA256 `f31fb0bb0f6de8b801e8159bbb6b9a6760d1abef9ffba8c366137392675388b5`匹配汇总。两组raw与汇总逐对象一致，第一组记录的hash匹配。第二组实际1280×720，原argv/结果保存于R9g6 `perf/viewport-confirmed/`。

| 场景 | 第一组 mount→ready ms | 1280×720确认组 ms | 对3000ms目标 |
|---|---:|---:|---|
| new | 541.906 | 602.239 | 启动参考，无离线目标判定 |
| demo | 554.519 | 592.271 | 启动参考，无离线目标判定 |
| off1 | 2406.462 | 2426.656 | 当前有限样本达标 |
| off8 | 14131.095 | 14075.736 | FAIL |
| off24 | 14299.742 | 13952.140 | FAIL |

两组off8/off24均ready、world_t=28813；8设备默认科技夹具，off24是**离开24小时、有效cap8小时**，不是86400 tick验证。确认组最长帧off8=99.189ms/off24=98.521ms，不能用“最终ready”代替流畅性验收。原始真实时钟还会补处理计算期间新产生的尾段时间，不能简单拿最终t作为原离线job的tick数。

14075.736→3000至少需约4.69倍墙钟改善；3000/28800≈0.1042ms是每个有效tick的总墙钟平均预算上限，**不是CPU实测或某模块时间**。现有raw不支持把14秒全部归到经济模拟或存档。

独立索引：[evidence-audit.json](2026-11-05-offline-performance-preflight-evidence/evidence-audit.json)，含输入/脚本hash、原argv/退出结果、逐场景判定及11份固定源码快照。未运行新性能测试、未改旧raw。

## 2. 优先修正的测量闭环缺口

固定 `tests/formal/r3_release_perf_probe.gd:80–84` 遍历 `main.recovery_records`，累加 `r.get("simulated_ticks",0)`。但 `session.gd:978–981` 的last_report字段为 **ticks**；`formal_main.gd:313–324`接收这类record并由Feedback读取ticks。于是全部离线raw的`recovery_simulated_ticks=0`，而world_t实际已推进。这是**探针字段错误**，不是产品没有补算，更不是14秒结果无效。

探针还有这些需在诊断封装中明确的判定边界：

- `:59–92`达到20000帧或结束都会记录并quit(0)，没有≤3000断言；ready/bankrupt均可能跳出，种档commit失败仅写`seed.ok`。所以“命令exit0”不是性能PASS或完整恢复成功。
- `mount_to_ready`从主场景挂载开始，含场景准备/恢复/提交/渲染等待；`engine_to_probe`并不在该值内，`mount_to_first_frame`又不是纯I/O耗时。后续剖析要分层，不能改起止点缩短名义耗时。
- 应保留每个完整recovery job的ticks/credit/trunc/start/end/保存revision，明确原8小时job与真实时钟尾段；用正确字段求和，与world_t和报告对账。直接把现有0改成world_t只是另一种混口径。
- 原raw不覆盖研究后24小时cap、128设备负载或全部故障分支。它已经能证明当前8设备off8未达；不能以扩大矩阵为由延后最小失败诊断，也不能把旧24h标签当新cap覆盖。

建议原执行者先仅新增版本化诊断封装/探针修正证据：结果必须在种档失败、非预期终态、仍有tick_job/catchup、缺输出、超时或off8/off24>3000时给明确失败码，同时保留原始exit与耗时。不得覆盖这批旧失败文件，不能为“回归通过”把阈值改15秒。

## 3. 固定源码上的实际调用路径

这是一张读源定位表，**不是未测先定的热点归因**。源码快照在本报告证据目录，均来自9965 git对象；当前model/session/save路径相对R4 `5878a4cf`无diff，因此历史剖析有参考相关性，但硬件负载/运行形态、完整8小时分支和未来修改仍须重测。

| 位置 | 当前工作与诊断应记录的边界 |
|---|---|
| formal_main:301–327 | 每帧session.frame，busy状态刷新UI，接收恢复结果并刷新；记录CPU实际工作与帧等待/绘制的区别 |
| session:862–866,891–915 | 恢复预算为3×budget_us并饱和保护；先完成既定catchup，再按墙钟gap/cap创建C0，最终回ready |
| session:919–929 | C0将截断锚和固定job目标原子提交；不可为了性能丢掉或延后必要保存 |
| session:936–990 | 每批最多BATCH=3600，逐tick深拷贝before、取balance、OperatingStep、Progress、capture_step+batch_add，最后seal/提交；分别计数/计时，避免重叠相加 |
| operating_step:242–350,376–411 | 主Tick + automatic + collect/assess，必要时有repair probe和forecast跨帧子任务；已有baseline/candidate/forecast及cache计数可区分路径 |
| tick:30–109 | 每tick规范数值检查、分场地/设备、rates、Flow gather/route/check、热/寿命/维修/储能，全部验证后才写回；这些步骤不等于可以删掉的检查 |
| progress:136–200 | tick事实推进销售/连续状态/维护/教程，再通用清理；首步legacy规范化及未来版本拒绝仍有契约含义 |
| observations:185–217,253–267 | 每tick事件/现金表对账、指标，再合并batch；已有零值快捷路径和预建zeros副本，不能重复声称首次优化了这些 |

`r3_release_perf_profile.gd`将一条真实OperatingStep链路拆段，Tick和automatic另在临时副本测量，**二者已包含在operating_advance_total，不可重复加总**。`profile2`微测Flow/thermal并另测整步；它没有测完整保存/场景/观测发布路径。两者默认600秒，对长补算后维修/救助/phase/缓存状态不能直接线性外推为下限。尤其profile2单独测adjacency后又测含adjacency的_heat，不能重复累加。

旧报告§17/18的0.3–0.4ms/tick和“到不了3秒”应理解为当时实现/负载下的有界估算；不是不可优化的数学证明。也不能仅凭源码一样，就把历史profile数值冒称本次9965实测。

## 4. 安全优化边界与不能重犯的路径

允许准备并由原执行者在新任务中验证的方向，是保持同样逐秒结果和故障/保存/观测契约的实现效率：减少真正重复的临时分配、预计算不变表、严格失效的只读索引/缓存、等价的类型/访问优化。**本报告没有认定这些就是瓶颈或保证收益**；须在新测量中先证实，逐项单变量验证。

不可直接做：

- 删除`_batch_before = _batch.duplicate(true)`或别名替代。R4已尝试并撤回；`ft06_progress_runner.gd:512–548`明确检查跨帧保存pre-begin t与旧/新分类。即使五组最终JSON相同，也不能覆盖该契约测试失败。若确需改变before表示/访问接口，须单独提出等价设计与原契约处理，不删除断言。
- 改BATCH/C0提交点、略过中间revision、忽略retry/读回/结果未知、跳过checksum/输入校验来提速。也不把异步/线程化视为无风险小改；其一致性与取消/退出/错误传播需单独任务。
- 平均收益、稳态多秒跳步、丢维护/救助/phase事件、改cap/数值精度/生命周期/存档，均越过当前不改经济/content/占地/存档边界。
- 稀疏化/延迟生成观测包若改变schema、完整性、最近一秒/近60秒、现金事件排序或发布时点，属于契约变更，不能由一次性能修复擅决。内部表示优化必须证明输出与故障状态完全等价。
- 仅扩大每帧预算或移到后台线程并不能自动证明墙钟≤3秒；还须同时检查最长帧与响应，保留现有饱和/0预算极值测试。

报告§18.1还保留一次去深拷贝尝试期间ft05 V06 16失败、撤回后3次通过，关联未分离。后续必须保留这条不确定性，不能认定已知因果，也不能因为“可能间歇”忽略失败。

## 5. 可实际分派给原唯一执行者的最小诊断任务

执行者仍 `term_566c9813-01ee-409c-8ac3-2c7a5a4106c4`；由统筹在A3释放运行窗口后实际派发并取得接收。不新建产品实现者。本次仅准备，不声称以下已经执行。

1. **先建立会红的闭环。** 在新隔离目录从9965 git archive准备源/固定PCK和原8设备fixture；只修诊断层字段、超时/终态/阈值判定。沿原实际命令的`--resolution 1280x720 --main-pack <固定PCK> --script <新版本化探针> ++ --case=off8 --verification-dir=<全新目录> --out=<新raw> --theme=day`，核argv中的ASCII双短线和独立目录。先跑到真实>3000红，再保留同样off24对照。所有启动包括headless都须等A3交回，不并跑。
2. **区分CPU、提交与帧等待。** 先跑原source profile/profile2作参考，再用真实Session补算路径的有限计时/计数覆盖完整8小时；同一段不得重复记账。记录C0/批次数、实际ticks、repair/forecast/cache调用数、各批保存耗时、UI帧间隙、负载/renderer/engine/source/hash。对比有无场景的同fixtureSession路径，不用不同业务输入证明开销。仅在实验副本插测量，不能把临时instrumentation混进候选。
3. **保持最小变量。** 先复现同样8设备，不先堆新负载或改font/UI。复现后才用已有profile输出形成3–5个可证伪候选瓶颈，并列出每个应改变什么测量；未有分段证据前不定根因。保留ready全部字段及原故障向量。
4. **优化前后等价闭环。** 既有 `r3_recovery_equivalence.gd`提供固定时钟世界payload、所有保存文件hash、recovery/events/latest_step/window60对比，可先沿2h/8h/8h临坏G1/26h截断/预算0五场景建立基线；它只scrub随机epoch/cursor/episode_id，不得扩大scrub删除业务差异。它本身exit0也不是两版等价，必须显式逐字节比较；再补本次修改碰到的legacy跨帧/repair/aid/预算极值和FT04/05/06/08相关测试。
5. **停止/交付条件。** 第一交付先是“同固定失败 + 清晰分段 + 可比较基线 + 具体最小优化提案”，不要求为了交付立刻承诺3秒。若找到保持语义的具体改动，统筹按任务范围让同一执行者续修并独立审查；若只剩契约/依赖/线程方案，列准确改动与收益证据再决策，不能宣称现有授权自动覆盖。最终仍要全产品原打包探针重测off8/off24及相关suite，不以微基准替代墙钟验收。

可复用的源内诊断命令形态（**未在本审查运行**，执行前须准备全新隔离源码/输出目录）：

```text
<固定Godot4.7.2> --headless --path <9965隔离源码> --script res://tests/formal/r3_release_perf_profile.gd ++ --n=600 --out=<新证据/profile600.json>
<固定Godot4.7.2> --headless --path <9965隔离源码> --script res://tests/formal/r3_release_perf_profile2.gd ++ --n=600 --out=<新证据/profile2-600.json>
<固定Godot4.7.2> --headless --path <隔离版本源码> --script res://tests/formal/r3_recovery_equivalence.gd ++ --dir=<新空保存目录> --out=<新证据/eq8.json> --hours=8
```

它们是已存在的工具入口，不是完整性能PASS脚本。真正红/绿闭环必须把运行、数据有效性与≤3000判定组合起来。无需等用户改变目标才能先推进这次受控诊断；目标/契约调整也不能被技术准备代为批准。

## 6. 本次交付边界

完成：目标原文核对、当前raw/PCK一致性、固定源码路径、探针计数错误与缺少失败判定的静态确认、安全/契约边界及最小诊断建议。未完成：本人引擎复现、profile、最小化、任何优化、性能达标或产品验收。原14秒失败保留；无产品/测试改动、无GUI/Godot运行、无commit/PR/push/发布。
