# R9g13 独立静态预审

状态：review（限定静态预审，发现 F01 待返修）；本人实际接受 2026-11-06T07:50:15.691480+08:00。

身份：`/root/release_gate_audit`，session `01a1a6c2-1b63-7810-80a4-d2f6fa780bb1`；实际模型证据 `{"timestamp": "2026-11-05T23:49:55.026Z", "model": "gpt-6-astra", "effort": "high"}`，来自本人 rollout 最新 turn_context。未参与产品或本实验实现，曾审 R9g10 诊断及后续 UI 证据；非盲审。

范围：冻结 07:18 第二静态检查点，检查分支、别名/保存边界、scrub、候选区分及完整计时口径。无 GUI/引擎，不代运行或验收，不关闭原生、32 FAIL 或发布门槛。无 commit/PR。

## 审查结论

**可有限接收固定输入、可逆测量插桩与真实分支配方的静态准备；不能接收“比较器已拒绝同基线冒充候选”的表述。** F01 已单项报告统筹，正式候选等价结论前须修验证工具。当前候选数 0，本批没有运行 Godot、GUI 或产品；未运行不记失败，不阻塞原执行者已获授权的有界基线/热点诊断。R9g11 的 32 FAIL、A3 新原生真实输入 0、原 OS 触发 UNKNOWN、视觉 P1 与所有发布门槛保持。

以下路径以 `E=research/2026-11-06-r9g13-static-preflight-review-evidence`，`D=research/2026-10-30-ui-design-pack/performance-equivalence-r9g13` 为前缀。源码行号均指 **E/snapshot 的 07:18 字节**；若原执行者后来改动，不能以本报告覆盖新版。

## 已验证的身份与固定输入

- `static-checkpoint-2.json` 时间 2026-11-06T07:18:04.403599+08:00；42 个所列文件实际 SHA256 全符，另保存检查点自身，共 43 份独立副本。`E/snapshot-manifest.json` 记录读取时哈希。
- 基线 `9965ab3f0f3a61b4eb07b847989839e6e0b6dd6b` 的 2,457 文件 / 355,697,132 字节，逐项 SHA256、长度、Git blob 及实际 git ls-tree 映射一致；15 引用副本一致。不是仅采信 freeze 报告。
- 07:52 独立复算时 P HEAD 为 `95fbad8f8618e8faf484a84250953a2674208abe`，model/session/save/content 对基线空 diff；src/tests/content/assets 对 HEAD 空 diff。这里不声称旧/新 UI 相同。
- 7 个测量副本的 28 个函数包装逐项参数转发；去除计时入口、包装和四处调用探针后，正文与顺序还原基线。observed_session 只替换 Observations preload，逆变换与基线 Session 全字节一致。before 完整 `duplicate(true)` 保留。
- 独立结果 `E/static-recheck.json`；复核脚本 `E/independent-static-audit.py`。本脚本仅文件/Git/Python 比较，不启动引擎，不写执行者目录。

## F01：需要原唯一执行者定点返修比较器

冻结 `compare_semantics.py:35` **已有** definition.candidate_count==1；`:36–50` 用两个 manifest 文件的 SHA 不同，逐文件核存在和哈希。`materialize_runtime.py:37–42` 的 manifest 含 created/runtime_tree/kind 等非源码元数据，因此相同源码在不同目录/时间也有不同 digest。当前未核规范化 path→内容 SHA 的实差异、manifest.candidate_count 与 definition 的一致性、候选唯一允许 diff，无法据此拒绝同一 baseline 两次。

独立执行冻结 Python 比较器的纯合成控制已复现：两 lane 源内容完全一致，各 manifest.candidate_count=0，仅 definition 声明 1、元数据和目录不同；14 组合成记录使当前函数返回 pass=true。证据 `E/synthetic-comparator-control/audit-result.json`，文件均明确 synthetic。**这不是游戏等价结果，也不表示执行者实际提交了假候选。**

最小修正：完整清单文件校验继续保留，另计算仅源码内容的规范身份；候选必须有真实、唯一、预声明路径/前后 hash/差异，观察副本按各 lane 实际源绑定，不能仅改目录/时间/观察工具来制造“候选”。补同源异元数据、额外未声明变化的负控及真实允许单候选正控。无需修改产品、经济或测试语义。单项记录 `E/finding-01-source-content-identity.md`；其中旧初稿行号已注明更正，本版行号为实际 `nl -ba` 回读。

## 分支与保存取证的静态充分性及边界

| 对象 | 已读到的实际接线 | 运行后仍须核对 |
| --- | --- | --- |
| 原五向量 | old-2h/8h/broken/26h-cap/budget0 保留，固定 wall/mono，完整 tick 数断言 7200 或 28800 | 原 broken 不因此升级为 repair/aid 覆盖；全部真实 result/trace 及分支计数，基线失败即保留原红 |
| 付费维修 | vector_runner:58–78 设置真实过期 G1；真实 Commands.repair 与 Progress.advance_candidate 构造种子，再恢复 40 秒；末尾要求 normal completion+A06 | 覆盖的是已付费种子后的恢复，不是 Session.submit/原生付款；“paid once / row saved / row removed”的向量文字没有全部独立断言，须读 seed/逐步事实/保存字节核对，不以 A06 一项替代整条原 FT06 |
| 自动维修/急救 | researched 技术链及 auto_maint 设置对应 FT06 实配方；0 钱急救，40 秒恢复；要求 auto start/repair complete，急救 exactly1 且 aid_grant/aid_repair 有事件、无 A06 | 报告引用真实计数及具体 tick/事件；不拿设置开关或配方存在当命中；thermal、取消/移动/无输出等原 FT06 分支不是这 14 向量新增覆盖 |
| legacy | 三 legacy 容器依 FT06 构造；_progress 比较 legacy→v1 恰一次，C0 前检查容器不变 | 首次业务 tick/保存的真实归一化与无追溯成就需原 trace；只有 classify 次数不能独立证明全部成就内容 |
| 跨帧 before | budget0 + 过期无钱配方来自 FT06 K3a-batch-before；每个暂停帧检查 before.t=batch.t−1、对象/同路径嵌套容器独立、同 tick 完整 payload 不变，要求 crossed>0 | 真正跨帧次数、消费后清空/前进仍看 trace；shared_container 检查同 key/index 的重叠，不是任意跨位置对象图证明；本任务仍禁止改变完整 deepcopy，不得据此批准借用可变容器 |
| 保存失败 | fault_at=2：已有种子提交；Session C0 为第1次 _save，首批提交第2次才注入。write/readback/rename-absent 真 hook；10次失败 retry 加首次=11，清故障后成功；rename-done 要求成功且无可重试 pending | 精确确认 C0→批保存/故障入口、11次失败→第12次成功、每次 seq_hw+1、已发布账/侧车不先变化且一次接纳，不以总次数替代时序 |

固定 Session `_save` 调真正 Store.commit，retry 调 `_save` 同 pending；Store 先复制 world、分配新 seq，再写 pending/读回/rename，失败保留 pending。trace_session:69–83 在每次调用前后归档原始结果、seq、pending/侧车与全部当时存档字节，成功 publication 单独记录，足以支持逐次独立审；不只保留最后三代。初始种子提交在 TraceSession 外，但已检查 commit ok 并立即归档种子实际代；退出要求无未观察提交。由于旧有效代每次都已归档，后续轮换不丢失早期保存证据。

明确取证限制：vector_runner:160–176 已断言重试期间 world/pending/侧车/tick 数不变，但 **没有单独断言每次 seq+1**；该要求仍须用 save_begin/save_end 做逐次检验或由原执行者补独立检查。首次失败前后已发布观测没有在同一 check 内比较，须对原 published/packet/batch 记录复核。这里尚未产生真实失败物，不记这些条件已通过。

FT08 V021-01 是在线 t=16、ckpt=1 的周期保存配方；本实验是 legacy 40秒恢复批，虽借用 3故障+rename-done、11失败/12尝试与 seq/侧车契约，**不能据此关闭 V021-01 在线周期保存或原 FT08 完整验收**。

scrub 实际仍仅 epoch/cursor/episode_id，与冻结 R9g10 原函数一致；完整 before/candidate world 用 payload 文本保留，seq/金额/业务字段未新增剔除。比较器逐行原字节比对，任意不等/缺尾会拒绝，不做数值容差。它当前依赖 result 的计数与 pass，以及生成器保证 trace 结构；交付时还应独立核 tick/保存/闭合事件数与原 raw，不能把自报计数作为唯一证据。

## 真实完整场景计时口径

`measurement-overlay/r9g13/native_profile.gd` 实例化完整 formal_main 场景，注入测量 Session，1280×720；mount 起点在 add_child 前，ready 在已 ready 且 tick_job/queued 清空后；保留 pending/catchup/viewport、120秒/20000帧上界、初始 job=28800 与原 >3000ms 断言。真实 wall/mono 未替换，8h/24h 的 cap 仍由产品算；总 simulated ticks 可含真实尾段，不能只打印28800或把进程约15秒混为 mount→ready。

支持复用种子原字节，记录 hash、anchor 和实际 seed_age；串行运行使 seed 随真实时间变老，需要分别报告初始28800与尾段，不改时钟来强配。该完整路径沿旧8设备 DEMO，不能冒称128组件上界或所有场景达标；P3-contract:4/19/31 的候选性能目标与后续范围决策均不被本实验关闭。

计时器 enter/leave 使用同一个静态栈，子 inclusive 仅从父 exclusive 扣一次；不重置 Session-start 早期数据，operating/capture/outside 三类可区分 Dec/Flow 等来源。snapshot 为深副本；单作业完成快照发生在 _save 中，外层 Session 可能仍开栈，报告已明示。只能对完整关闭区间做可加的 exclusive 分解，不能把父子 inclusive 相加，也不能直接将两个含未闭合父 span 的中途快照相减作为所有父函数的“尾段耗时”。每份末态核 open_stack 空、mismatches 空及预期调用数。

测量不是零扰动：每次 enter/leave 的字典/栈/时钟操作、包装返回与计时累加本身占时；部分探针开销落入父 exclusive，叶计时不含完整自身探针成本。真实 deadline 也会因插桩更早跨帧，可能增加渲染/尾段。因此热点优先级只是候选依据，必须与未插桩同输入完整路径对照，报告绝对差与比例及竞争负载。不能从 profile exclusive 直接推导优化后收益或3秒达标。语义 trace 的逐 tick 深复制/JSON/写盘更不能作为性能样本。

当前 native_profile 总是使用 measurement_session，没有已完成的“无插桩候选性能对照”；报告把它列未来步骤是准确的，不判未实施为失败。最多一个候选必须等真实热点检查点后定义所有权/失效边界，先满足14向量基线与候选实差异核验、再跑相同完整口径；禁止跨 tick 共享、裁剪 deepcopy/校验/C0/批保存、换预算或 cap。

## 交接

本批交 review 给唯一统筹作有限复核。原唯一执行者负责 F01 验证工具返修和获授权的隔离运行；本人未替其实现、未选择性能候选、不代跑，不修改产品/测试/原证据。后续运行/源码变化需新身份链和 hash。本报告不批准产品接入、几何、字体、COVER 扩围，也不关闭原生、视觉、Windows、英文、性能、真人首玩、公证或用户当前 SHA 批准。

最终现场差异复核：2026-11-06T07:55:15.003117+08:00，对07:18清单发现 0 个已变化文件，详 E/end-drift-check.json。新版不由旧静态结论自动覆盖。统筹已通知原执行者07:52:34接受 F01 返修；本审查不另行派工。
