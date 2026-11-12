# FT-08 E02 C2b-qc（qc-02 通过；首轮 FAIL 保留；交 review）

执行者：开发-Codex（临时接替 Claude）；登记模型 **GPT-6.1-Sol xhigh**，session **term_0facade5-de10-4e10-928c-00c1d2e35a05**（运行时档位无独立核实字段）。本报告为执行者证据交付，不代独立验收。

范围仅 `qc`，未跑 matrix／regression，未启动 Stage D、未判 Stage C 通过、无 M2 导出。C2a gate 及各旧 run 原字节保留。

## 1. 首轮固定输入与实绩

run：[run-20261019T113322Z-e02-c2b-qc](evidence/ft08/run-20261019T113322Z-e02-c2b-qc/README.md)。固定 source **95589a3b7c075907f63afdaa886fd2925aacb8a8**；三份测试与 **f1b638c16a393fdb7bca84bf4966b4c434adb5e4** 逐字节相同，git archive 无 overlay。十个公开方法各一次真实 super 的源码覆盖不变。新驱动只能执行 `--job=qc`，无 matrix／regression／all 入口。

`qc-01`：**364 检查／1 失败，4.333s，FAIL; STOP**，无脚本错误、无 watchdog；final **FAIL 保留**。

| 分组 | 原结果 | 可得结论 |
| --- | --- | --- |
| C2 setup | 3／0 | 目录／内容与分组前置 |
| E02 calibration | 17／0 | 真实 priority 拒绝、成功与默认 Session 对照、单售根／layout 子调用校准通过 |
| QC-Q0 | **190／1** | 唯一失败 `QC-Q0 real multi-frame online job still active`；其余计数包括导航／合法 fixture 前置，不能称 Q0 已通过 |
| QC-H0 | **153／0** | 真实 write 保存失败进入 HALTED，关闭前后 world／pending／layout_pending／I／queue／queue_id 全相同；正常 `_sale` 已清，关闭窗口 UI 根 0，trace offset 8→8，页面实际关闭 |
| observer final gate | 1／0 | 4 个 mount 均归档，3 required observer 绑定真实 Session 基类且 health=true；另 1 个为事先声明的默认 Session 对照 |

Q0 在跨帧前置失败后直接返回，**没有提交其单售、没有 QUEUED 接纳／queue baseline／natural drain／accepted_root_id 或该笔默认 Session 对照**；对应两个数组为空、queue 根 0。不能因观察总门健康或 H0 通过而把 Q0 转绿。首轮失败处只断言 job kind 等于 online，没有记录实际 kind／phase；未执行的新诊断不得补写成该轮事实。

原始 [result](evidence/ft08/run-20261019T113322Z-e02-c2b-qc/qc-01/result.json)、[观察档案](evidence/ft08/run-20261019T113322Z-e02-c2b-qc/qc-01/observer-runs.json)、[H0 前后](evidence/ft08/run-20261019T113322Z-e02-c2b-qc/qc-01/halted-close-before-after.json)、[派生摘要](evidence/ft08/run-20261019T113322Z-e02-c2b-qc/summary.json)与失败源摘录都保留。派生 `queue-drain-trace.jsonl` 为空，明确标 NOT RUN，不伪造异步 trace。

本次实际 entry 涉及 submit、sell_issue_nonce／drop_nonce／apply 及真实 layout 子调用共 7 种；new_round／retry／takeover 没有在该运行中执行，不能称十入口全部动态覆盖。十入口固定源码及 C2a 故障门证据另列，校准／关闭／后台来源分账不变。

## 2. 根因与获指示的修法

**静态根因确认：测试将 `budget_us=0` 错当作必定跨帧。** [OperatingStep.advance](../../src/formal/model/operating_step.gd:250) 至少执行一个 Tick，仅在已执行 Tick 且阶段为 probe／fast／forecast 时按 deadline 让出；collect 中的 selling／无候选／can_afford 可以直接走 aid 完成。原合法 8 设施正常售电／980C 夹具未保证进入可拆阶段，故不是多帧前置的充分条件。现有单条失败不足以判产品经营或队列缺陷。

统筹随后明确要求保留 FAIL、构造真实多帧合法夹具后新 run。具体修法已回报：仅测试 seed 改为 G1 正常耗尽（life=0／expired_t=0）、余额 0，完整四网段／居民／gen_on 保留、自动维护关闭；先通过 World.validate 并真实存盘，再正常 boot。该前置避开 selling／can_afford，进入真实维修 probe；保留原 online 跨帧断言，并新增 pump 前后 job／phase／work／candidate-t 记录。默认 Session 使用相同 seed／双钟／nonce／预算。不伪造 job／queue、不放宽 qk／关闭／归属断言，不改产品。

本节记录的是修正方案；实际新源／run／结果另附，首轮原始结果不回写。

## 3. 保护与旧证据

prepare、每次 engine 前后及 final 查无 Godot／Energy／EF-P5-TEST；真实 App 路径、固定 FT02 guard、独立 verification／log／scratch，沿既有 HOME 身份不改＋读写边界／canary 保护。默认根仅元数据核对、不读内容，OS 路径元数据及候选／输入前后相同，结束清零。保护通过与业务 FAIL 分列。

运行前重算旧 C2a／C1／details-c/c2/input-c3 共 **397 个索引成员**不变，C2a 四类实际 NOT PASS 保持；旧 469／1 不改。首轮没有改产品／测试／观察器或旧证据，只新增本报告与新 run。

## 4. 定点夹具修正与第二轮固定源

首轮失败归档提交 **4b842616**，其 result／final=false／原 argv／源摘录／trace 均保持。随后按统筹的具体修法，只改 `tests/formal/ft07_e02_runner.gd`，提交 **87a7790ba31fc4dfe370a2b778549ec1a40a0db7**，**+34／−2**：

- QC-Q0 改为前述合法耗尽／零现金 seed，World.validate＋真实初始存盘＋正常 boot，通过实际箭头／Enter 选中 #1。
- 增加 pump 前后 job kind／phase／work／候选 t／时钟／resume_hint 的只读诊断；保留原 `real multi-frame online job still active` 断言，另检查真实可拆阶段。
- 产品、观察器、共用 UI runner 与 f1b638c1／95589a3b 对应字节不变；无 job／queue 伪造、无 pause pump、无 qk 或断言放宽。

新测试 runner **17,816B／SHA256 `411804cc039da795731ae94069c38cb07999973437111e68204a8111fc65e625`**。第二轮 [run-20261019T114313Z-e02-c2b-qc-r2](evidence/ft08/run-20261019T114313Z-e02-c2b-qc-r2/README.md) git archive 固定 87a7790b、零 overlay；[source-binding](evidence/ft08/run-20261019T114313Z-e02-c2b-qc-r2/source-binding.json)逐文件绑定实际执行快照。

## 5. 第二轮实绩与协议／来源证据

解析 `parse-qc-02` **PASS（check-only）**；`qc-02` **389／0，4.101s，PASS**；final **PASS**（QC 与保护，不代 Stage C 验收）。分组：setup 3／0、校准 17／0、QC-Q0 **165／0**、QC-H0 **203／0**、观察总门 1／0。检查数含实际导航／前置步骤，各轮按真实结果列示，不将首轮 364／1 或旧 469／1改写。

### QC-Q0：真实多帧、接受、关闭与异步 drain

[job-stage-before-after](evidence/ft08/run-20261019T114313Z-e02-c2b-qc-r2/qc-02/job-stage-before-after.json)记录：pump 前 ready、job 空、t=0、resume_hint=false；推进双钟 1s 后，实际 **job_kind=online、phase=probe、probes=1**，内存仍 t=0、私有候选 t=1。这证明本例真正进入多帧作业，不只设置预算或字段。

| 事件／身份 | 实际记录 |
| --- | --- |
| 原交易目标 | F01／G1 **#1**；实际单售 nonce `0102030405060708090a0b0c0d0e0f10`；qk `b8dbd45b76d956e3f86b42fb81a1a536a57ab3d5da993cdbd1cbb2fc618ba54e` |
| 接受 | 真实 Enter down/up 返回 QUEUED；UI 根 **3 sell_apply**，同步 layout 子调用接纳 **queue_id=1**；读基线时唯一原项、I／目标／nonce／qk／intent_hash 对应 |
| 关闭路径 | 源已自动关确认并清 `_sale`，随后实际 Esc 关信息页；**0 个新 UI 根**，没有补发 drop 或 apply |
| 自然推进 | **8 个实际帧 pump**，原 job／queue 自然结束；原 `_queue_id` 最终仍 **1**，没有新增 UI apply／queue 项 |
| 异步执行 | **root_id=5 layout_apply、depth=0、origin=queue、queue_id=1、accepted_root_id=3**，事件 `drain/1/1`，关联接受事件 `QC-Q0/accept`；不是把旧 sell_apply 保持在同步栈里 |
| 原返回 | `ok=false / NEEDS_RECONFIRM`：原作业按经营规则改变了报价风险／状态，延后执行真实重校验拒绝旧 qk；没有重发或强求成交 |

原 [接受／关闭基线](evidence/ft08/run-20261019T114313Z-e02-c2b-qc-r2/qc-02/queue-close-baseline.json)、[队列归属与默认对照](evidence/ft08/run-20261019T114313Z-e02-c2b-qc-r2/qc-02/queue-attribution.json)、[完整请求 trace](evidence/ft08/run-20261019T114313Z-e02-c2b-qc-r2/qc-02/request-trace.jsonl)均可复核。派生 [queue-drain-trace](evidence/ft08/run-20261019T114313Z-e02-c2b-qc-r2/queue-drain-trace.jsonl)有 **4 条** peek／根 entry／exit／return，按原记录过滤，源 hash 与规则另记，不重写原 trace。

默认对照使用真正 `res://src/formal/session/session.gd`，同 seed／双钟／nonce／预算，实际同样多帧、QUEUED、8 次 frame pump；**最终完整 world 相同，真实返回也为 NEEDS_RECONFIRM 且摘要相同**。校准的拒绝／成功／默认 Session 对照与单售同步嵌套另有 17／0，不以世界未变代替请求记录。此处证明真实队列接纳／重校验拒绝的一条完整路径，**不外推为延后出售成交分支已测**。

### QC-H0 与观察总门

QC-H0 独立合法档中，真实写失败产生 HALTED pending；关闭前后 world／pending／layout_pending／I／queue／queue_id 均完全相同。确认已自动关、`_sale` 已清，实际关页 **UI 根 0，trace offset 8→8**；未 retry、接管或提交候选。候选／nonce／receipt／I 的原始前后快照见 [H0](evidence/ft08/run-20261019T114313Z-e02-c2b-qc-r2/qc-02/halted-close-before-after.json)。没有为凑 1 根恢复 `_sale`；QC-Q1／H1 未证可达，不能称该分支通过。

所有 **4 个 mount 均归档**，其中 3 个 required observer 绑定真实 Session 基类、health=true、entry／exit 完整；另外 1 个是事先声明的真实默认 Session 校准。总门实际通过，队列来源已实测；十个包装源码仍各一次 super，本轮实际调用 7 种入口，new_round／retry／takeover 未执行。缺 exit／溢出／失联的强失败门沿 C2a 的真实负例证据保留，不把“本轮未出现故障”当成重新测过这些反例。

第二轮 prepare／parse／QC／final 的候选／输入和默认根／OS 元数据保护均通过，HOME canary 通过、前后互斥无实例。首轮 FAIL 原样保留；matrix／regression／popup／原生／真人／Windows 均未运行。

## 6. 当前结论与下一步

**本次 QC 有限范围通过，交 review**；无当前 QC 编译／运行阻塞。首轮缺少多帧前置的失败由合法测试夹具修正，不改产品或放宽判据。C2a、首轮及旧运行字节继续核对，原 469／1 等不翻绿。

等待统筹组织本次复核并明确后续 matrix／regression 与渲染通道；不自行开跑。剩余 12 档／120 张图与目视、popup／失效节点、K/NAV/GUARD／原 E01/E02 回归，以及真实窗口／真人／Windows 均仍待验。Stage C 继续保留，Stage D 未启动，不出 M2 包。

两轮 qc job 写出的 `matrix-12.json`／`variants.json` 为空占位，不代表执行过这些组，不计入覆盖或通过数量。
