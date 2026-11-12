# R9g10 离线性能诊断 — review，3秒目标仍FAIL

实际执行者gpt-6-astra/high，session01a1a071-9775-7920-99bb-616047351bf3，唯一主要执行者。09:49接受排队，15:02:56实际开始；R9g9检查点和R9g8隔离review之后串行执行。固定产品source9965ab3f、HEADf1e1ae23；PCK f31fb0bb0f6de8b801e8159bbb6b9a6760d1abef9ffba8c366137392675388b5，Godot4.7.2固定二进制，src/tests/content/契约无diff。没有产品优化或新产品commit。

## 真实红闭环

版本化perf-probe-v2保留原mount→ready起止点，实际1280×720/8设备、全新隔离档、真实墙钟/单调时钟；仅纠正ticks字段、增加job/revision记录与失败条件。种档失败、非ready、剩余catchup/tick_job/queued、超时、缺输出及off8/off24>3000明确失败；运行器还核脚本错误和退出码。原探针/旧raw不改，v1静态准备和v2运行副本均保留。

|运行|mount→ready ms|最长帧 ms|ticks含尾段|exit|
|---|---:|---:|---:|---:|
|off8|13311.039|96.552|28812|1|
|off24|13442.367|92.402|28812|1|
|profile-full8|13805.003|95.798|28813|1|
|fine-full8|13915.880|89.752|28813|1|
|quiet-fine-full8|14015.819|97.216|28813|1|

前两项仅因>3000失败，其余有效性条件成立，不能把最终ready判性能通过。首job固定28800ticks/credit28800000ms；off8原始trunc945ms（种档至加载经过时间），off24 trunc57600891ms；真实计算时间另产生尾job12ticks，合计28812。默认cap仍8小时，off24绝非86400ticks。job-accounting.json逐job列start/end、credit/trunc、C0/终批revision，来自实际保存前后快照，不拿world_t替ticks。探针ready时revision与后续关闭存档代次分开，不拿最后目录文件覆盖测量瞬间。

## 完整8小时分段

原profile600/profile2均实际新跑exit0：前600tick中Operating约0.124ms/tick、capture0.082、before深拷贝0.049、Progress0.043、batch_add0.026。Tick/automatic包含在Operating内；thermal adjacency包含_heat，不能重复累加；600tick外推9.4秒只是参考，不是完整8小时下限。

第一轮profile-full8的Operating子类在Session.start被重置，缺Operating细分，不能当其耗时0；原raw保留。fine-session.gd从固定git对象复制，仅加计时、将一条capture+batch_add表达式顺序展开为临时值以分别计时，原deepcopy/逐tick/校验/C0/BATCH/保存/观察全部保留；unified diff可审。不装入候选包。fine与quiet复测的固定时钟8小时完整world/files/recovery/events/latest_step/window60逐字节等于原基线，尚不是所有故障向量的优化等价证明。

最终quiet完整场景计时（同一段只加exclusive）：

|区段|exclusive ms|占已计时区段|
|---|---:|---:|
|operating.advance|4808.455|40.75%|
|observations.capture_step|2148.551|18.21%|
|session._batch_run|1561.029|13.23%|
|before.deep_copy|1176.821|9.97%|
|session._progress|1142.798|9.69%|
|observations.batch_add|558.840|4.74%|
|session._to|183.979|1.56%|
|operating.begin|113.151|0.96%|
|observations.balance|43.724|0.37%|
|session._save|39.311|0.33%|
|session.start|9.856|0.08%|
|session.frame|7.066|0.06%|
|session._save_checked|3.124|0.03%|
|session._published|1.503|0.01%|
|observations.seal_batch|0.402|0.00%|
|session._c0|0.134|0.00%|

已计时Session合计11798.744ms，mount减计时余量2217.075ms。这是进程内elapsed区段，不冒称CPU采样；child rusage另记录整进程user/system（含启动与退出）。余量混合UI/初始化/绘制/帧等待/计时自身开销，不能全归渲染或等待。无场景同8设备/固定时钟完整Session另测，quiet elapsed=10835.544ms；它没有真实墙钟尾段，不把两个不同起止的差额直接归UI。

这批8设备正常向量Operating forecast/repair候选/cache计数均0；不能以零值推出全游戏无需这些路径。独立broken向量仍包含已存在修理/救助语义，保留原输出。C0/提交约几十毫秒、发布约毫秒级，当前证据不支持将14秒主因归存档，也不支持删保存来提速。全程仍逐秒处理；没有调整预算、cap、经济或存档。

## 五向量基线与契约

原r3_recovery_equivalence脚本逐字节复制，2h/8h/8h-broken/26h-cap/8h-budget0各两个新目录，全部ready/exit0，五对JSON逐字节相同（equivalence-comparison.json）。完整world payload、每保存文件hash、recovery/events/latest_step/window60均参与；只沿原脚本scrub epoch/cursor/episode_id，没有扩大scrub。固定时钟ANCHOR1800000000000、mono1000000；不是自然等待8/26小时。profile-session8、fine-session8和quiet-fine-session8也与原8h基线一致。

FT06跨帧before深拷贝/legacy及repair/aid/预算极值合同与原断言未改；本轮未实施产品优化，未重跑全suite，也不以五向量替代其故障覆盖。后续优化必须重跑FT04/05/06/08相关测试及完整suite。R4去深拷贝期间旧V06不确定失败继续保留，未归因、未关闭；绝不以本轮最终JSON一致允许删除before快照。

## 可证伪热点候选与最小后续建议（尚未实施）

1. Operating.advance约四成已计时区段：先在同8h及broken向量内细分Flow/heat/规范数值处理，再只尝试严格失效的只读索引或重复查询去重；预测应降低Operating区段及总墙钟，若仅微测改善而完整路径不变则否定。不得跳逐秒校验/事件。
2. 观察capture+batch_add约两成以上：按真实现金事件/字段核临时字典分配，候选仅是等价构造/不变模板复用；完整events/window60/保存发布顺序必须逐字节不变。若别名污染/故障发布时点改变立即否定，不稀疏采样。
3. Progress约一成：剖析重复classification/可证明不变查表，严格保留legacy首候选规范化、跨帧pre-begin语义及未来版本拒绝；须先FT06反例，不以8h正常样本证明全域缓存安全。
4. 批次未分解exclusive仍约一成：可能包含计时字典开销、计数/临时对象/调度；应先进一步细分再作实现决定，不直接当deepcopy或保存。before深拷贝单列约一成，合同要求保留；当前不建议删除、别名或改变表示。
5. mount外层余量约2秒混合项：用同负载帧时间线隔离初始化、busy UI刷新和渲染等待，候选只去重复UI重建；须不延迟用户反馈或改变经营预算，真实mount→ready仍是判据。未测得纯等待，不先将余量作为可优化收益。

这些是可检验建议，不是根因唯一认定/收益承诺。3秒仍差约4倍以上；本任务只诊断，到review停止优化范围，后续语义保持实现由统筹具体分派并独立审查。

## GUI/负载背景与封存

本人逐读统筹rollout限定时间内js调用及本job process/exit，coordinator-overlap-comparison.json列UTC与+08精确交集：15:13:56项目切页在fine启动前；15:14:04切页落fine-full8；15:14:14读取与15:14:23切页落fine-session8。实际发消息15:15:20及15:16:19在引擎退出后。调用派发时间不是OS完成时刻，不擅归因/定责；没有证据表明统筹操作批准按钮。前两off8/off24未见这批切页重叠。quiet复测时段未发现统筹js调用；名称不代表机器完全无其他负载。所有旧测量保留，不以复测抹去背景。

实际子运行/失败码/argv/CPU与clock原始输出、script hash、fine diff、job账、等价文件和manifest全部封存。完整ps无引擎、各隔离save无锁；本人释放GUI，回执gui-released.json。此为诊断交付通知，无需用户回复；只交review，不自验收。下序已接受R9g12→R9g11，另登记有界窗口后启动引擎；字体fallback/COVER与全部发布门槛保持。无push/PR/merge/发布。
