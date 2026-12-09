# R9g13 性能等价隔离实验：静态检查点

记录时间：2026-11-06T07:05:07.033005+08:00。状态：**静态准备 in-progress；未运行引擎，未选候选，未形成运行或验收结论。**

唯一执行者实际模型 `gpt-6-astra/high`，session `01a1a071-9775-7920-99bb-616047351bf3`（term566c9813）。本人于 `2026-11-06T06:54:01.968282+08:00` 接受任务全文及 run972；模型依据为本 session 最新 turn_context，接受回执与输入 hash 见 [acceptance.json](performance-equivalence-r9g13/acceptance.json)。本执行者不担任统筹，不派第二实现者。

## 已验证的静态事实

- 当前产品 HEAD `95fbad8f8618e8faf484a84250953a2674208abe`，产品 UI 固定源 `554d8782387e102a9b1f6c4b973659af14882477`。定点 `src/tests/content/assets` 对 HEAD 空 diff；本轮没有产品改动或新 commit。
- 诊断基线 `9965ab3f0f3a61b4eb07b847989839e6e0b6dd6b` 的 **2,457 文件 / 355,697,132 字节**已导出到 `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/performance-equivalence-r9g13/baseline/source/`，逐文件 SHA256 与 Git blob 实核一致。未 reset 产品工作树，未引擎导入。当前 HEAD 的 `src/formal/model`、`src/formal/session`、`src/formal/save`、`content` 对此基线空 diff；这不等于当前 UI 与基线相同。
- 两份独立报告实算 SHA256 符合派工：R9g10 `a57ace5c772bf6f8d508f7ab310759d8321a730f62a0ddc4977641addea829a3`；R9g11 `45933801be84fdc5cfc57df860d6c9979df51bd5afe24e58b998d6b49abad8da`。与合同/旧探针等共 15 个引用输入固定副本，见 [frozen-inputs.json](performance-equivalence-r9g13/frozen-inputs.json)。旧原件未改。
- 已生成 **7 个计时源码副本、1 个共享计时器**，覆盖 28 个函数及 before/余额/begin/advance 四处调用。位置为 `measurement-overlay/`，逐文件差异在 `measurement-diffs/`。只是测量，不是候选，不安装到产品。
- [static-checks.json](performance-equivalence-r9g13/static-checks.json) 的 10 组静态检查通过：固定输入 hash、引用副本、包装参数转发、去掉插桩后还原原函数正文/顺序，以及产品定点 diff。**未调用 Godot 解析；静态通过不证明 GDScript 编译、运行或语义等价。**

## 分支向量准备与取证要求

[vectors.json](performance-equivalence-r9g13/vectors.json) 保留原五组 2h / 8h / broken / 26h-cap / 8h-budget0，并映射九组新增向量：付费修复、自动维护、真实急救、legacy、legacy 跨帧 before、legacy 批保存 write/readback/rename-absent 三种失败与 rename-done 成功负控。向量规格、语义 trace 驱动与逐字节比较器现已落盘并完成静态接线，**未经过 Godot 解析或实际执行**；实际计数全部为 null/not-run。

复用固定测试的真实配方：FT06 `ft06_k4c_runner.gd` 的 `case_real_a06_manual` / `case_real_a06_auto_aid`；`ft06_progress_runner.gd:469` 起的真实补算、C0 legacy 保持、批保存重试与 `:512` 跨帧 before。FT08 V021-01 补充固定保存失败不发布、冻结侧车、序号每次尝试推进且重试不重算。原 R10 broken 的 repair/aid 计数 0 保持原样，不能拿它当新增覆盖。

正式运行要记录每 tick 的完整 before/candidate/实际报告及观测关键结果，逐批聚合/发布与全部 commit 尝试，包括失败 pending 和每一代实际封套，不能只看结束剩下的三代。跨 lane 比较只移除 `epoch/cursor/episode_id`，不得增加 seq 或经济字段 scrub。单 lane 重试的 seq 增长按合同另作断言，不拿它放宽 baseline/candidate 字节对照。任一必需分支未触发、基线失败或别名/跨帧断言失败均保留原红并停止等价结论。

## 计时准备

完整场景的真实 28,800 tick 路径仍须在新有界窗口运行。副本将 Operating.advance 的调用分解到 Tick、Flow.gather/route/check、热量与邻接/分配、Econ.rates、Dec.parse/fmt；将 capture_step 分解到 packet/zeros/add_cash/reconciles/metrics，并保留 Session、before 完整深拷贝、进度、批保存与发布计时。

共享调用栈输出 inclusive/exclusive 两种墙钟区间；父子 inclusive 不能相加，也不能声称为线程 CPU。实际运行还须核空栈/无配对错误，并与未插桩的完整路径对照，说明插桩扰动及真实尾段。没有减少 deepcopy、逐秒、校验、C0、批保存或延迟发布。当前候选数 **0**；热点实测检查点之前不选候选，之后最多一个，且仅隔离实验，不许可产品接入。

## 当前运行门禁与后续

本次最新授权明确：“接收后先静态工作，不领取GUI/启动引擎；等root确认三方投递完成并再次协调后才按本人有界窗口运行”。本人没有领取 GUI，没有启动 Godot/产品/解析/导出，也没有使用旧释放记录作为新启动许可。**旧审批已返回；当前不是等待旧审批，而是尚未收到新的三方投递完成与串行运行协调。**

语义 trace 驱动、保存边界归档与比较器已静态接线；下一步是在协调条件满足后新核本人 GUI 交接、完整 ps/锁和有界窗口，再建立带默认根保护的隔离运行环境，实际解析/基线分支验证→完整 profile 检查点→至多一个候选→全部语义向量→同环境原 mount→ready off8/off24 对照。性能结论保留历史 **13–14 秒 > 3 秒 FAIL**，不以 headless/micro 或改预算代替完整场景。

R9g11 不重开；32 几何 FAIL 与新包原生视觉未通过保持，设计候选未批准不接入。字体 fallback、COVER 未决与其他发布门槛不变。无 push/PR/merge/发布；本报告不是验收，不创建 done，也不将任务关闭。

最新产物入口：[static-checkpoint-2.json](performance-equivalence-r9g13/static-checkpoint-2.json)。本检查点通知无需用户重复批准既定静态工作；运行前继续服从唯一统筹的明确串行条件。

## 第二个静态检查点 2026-11-06T07:18:04.403599+08:00

持续静态工作新增以下实际文件，均位于 `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/performance-equivalence-r9g13/`：

- `semantic-overlay/r9g13/vector_runner.gd`：14 向量驱动草稿，固定 wall/mono，仅测试夹具，不冒称原生用户路径。付费修复种子明确由真实 Commands.repair + Progress.advance_candidate 构造；实际恢复交给 Session。repair/auto/aid/legacy 的必需计数、A06/急救事件、跨帧完整 before 与嵌套容器独立性均有断言。
- `trace_session.gd` / `trace_observations.gd` / `trace_bus.gd`：逐 tick 完整 before/candidate/report/capture_step；保存前后与每次失败重试记录；每代封套/失败 pending 以实际字节 SHA256 归档，不只留最终三代。C0 legacy 容器保持、十一笔实际失败与成功重试不重算、退出不得产生未观察提交均有检查。必须先实际触发，不能以这些断言的存在当通过。
- `observed_session.gd`：仅将固定 Session 的 Observations preload 指向证据子类，原函数正文不变；`prepare_semantic_observer.py` 保留可逆绑定与源 hash。候选 lane 必须按其自身源码重新生成此观察副本，不能套基线正文掩盖 Session 差异。
- `compare_semantics.py`：比较全部 14 个向量的真实种子与 canonical JSONL **原字节**，不再做 scrub；验证实际分支计数、保存 blob 及引用完整性、两 lane 源 manifest，并拒绝相同源 digest 冒充候选。候选定义必须引用真实热点检查点与 hash，当前不存在候选定义，也未执行此正式比较。只对独立 synthetic 控制文件检查了等字节/金额差异/缺尾三种比较器行为，不是游戏测试通过。
- `measurement-overlay/r9g13/native_profile.gd` / `measurement_session.gd`：原完整 formal scene 的 mount→ready 探针接到细分计时副本，保留原 **3,000ms、首作业 28,800 tick、pending/queue/viewport/超时**断言及退出尾段；支持复用同一 seed 字节并记录真实 seed age，时钟仍为真实 wall/mono。每个完成作业另取 profile 快照区分初始 28,800 与真实尾段；调用栈中途快照明确不当最终空栈结论。
- 计时器额外区分 Operating.advance 内、capture_step 内、外部三种上下文，避免把校验/UI 的 Dec 调用混报为 Operating 热点。inclusive/exclusive 与扰动限制保持；语义 trace 的大量复制/写盘不是性能样本。
- `materialize_runtime.py`：只复制固定输入及指定观察/计时 overlay，生成逐文件输入 manifest；不运行引擎、不创建候选。以后运行要用独立 `runtime-*`，不得在冻结的 `baseline/source` 中导入或运行。本轮此物化脚本尚未执行。

静态检查：6 个 Python 文件 AST 解析、两类 overlay 字面资源引用、观测副本单 preload 可逆性、原 native 断言尾段原字节保持，以及之前的 10 组源完整性检查。GDScript 编译/运行、真实分支计数、热点收益、候选等价均未验证。初次临时 `>3000` 字符串计数检查因错误文本也含同样片段返回 false；后续按整个断言尾段原字节核实，阈值未改，详 static-driver-checks.json。

07:05 的首个检查点是持续编辑中的静态准备快照，未封存；其部分脚本/向量 hash 已被后续静态修改取代，不能拿旧 hash 校验当前工作文件。该历史记录保留，最新文件 hash 以第二检查点为准。固定基线/15引用及所有旧运行 raw 从未改动。本轮无引擎子进程、无本人 GUI 领取，无新的运行窗口登记；不声称其他 Agent 当前是否运行（本轮未查全机 ps）。等待的是当前明确协调前置条件，不是旧审批。
