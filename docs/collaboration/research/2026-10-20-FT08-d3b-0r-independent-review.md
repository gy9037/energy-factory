# FT08-D3B-0R｜非执行者源码／证据独立复核

2026-10-20（Asia/Shanghai）。**结论：接受限定 PARTIAL。P1/P2/P3＝0/3/1。** P2-D3B0-01 仅在“可编译、可运行、短业务参考端点”范围可 CLOSED；P2-D3B0-02/03/04 仍 INCONCLUSIVE；frame 进程 FAIL 原样保留。未证实产品性能超限，也未发现应新增的产品 P1/P2。唯一 P3 为执行包 v2 顶层短入口仍指向旧 D3b-0 driver。

建议接受本批校准事实，下一步另立 **bytes-counts／F-dense 结构数量**可独立判定子任务；不把继续 D3b-0R2 的 CPU／frame／heap 工具探索设为这些子任务的统一前置条件。完整 D3b 性能／堆预算、1000 导航、完整 FT04 和 D4 继续不放行。本复核不关闭任务、不代替统筹终验，也不授权下一任务启动。

## 身份、方法与独立性

复核者为本次 Codex 独立会话，`CODEX_THREAD_ID=01a159b4-d853-76a3-9713-8db41f93afd2`；未独立核实精确后端模型／档位。开始 UTC **14:28:24**（北京时间 22:28:24），45 分钟截止 UTC **15:13:24**。用户在中途明确要求网络中断后继续落盘，范围与已形成结论未改变。

**未参与执行、未参与 PM 首验、未启动引擎、未自我验收、不代替统筹终验。** 本会话未启动 Godot／游戏／Godot parser／仓库 runner、driver、oracle、analyze／fs_usage；未 sudo/root、未派工或创建子代理，未接 D3b 全量／D4。只用只读 Git、源码／日志阅读和独立 Python 标准库片段核 JSON、计数、比较、哈希及内存中的 tar 成员；未导入或运行交付验证程序。以下“已验证”指本次独立静态／证据核验，归档运行不是本会话重跑。

先读取源码和原始证据形成 A–H、分级及建议，再首次写入本报告；PM 首验报告最后才读，差异对照另附文末。仅新增本文件；不改产品、测试、交付报告、交接、执行包、旧证据、判据或任务状态；无 commit／PR／push／merge。

已恢复 README、当前阶段、唯一 Idea、协作试点补充、需求地图、产品 AGENTS／PROJECT、FT-08 任务及会话政策，核锁定规范第 3、7、18–21、23 节。历史入口里的旧阶段／分工不覆盖本轮明确的独立只读复核授权。已读指定 D3b-0 统筹终验、旧 PM／独立复核、D3b 计划和本次交付件。

**输入缺项（已验证，不冒称已读）：** `R/tasks/coordinator-handoff-20261020-1655.md` 实际为 59 行、5,901 B，SHA256 `161e5e010f01570ee63f4488719d5a50322673ec52f8494a4c7db505a0d60b6e`，只到 19:0x 补记；没有所指 21:58／22:22 补记。旧 0R 交接也登记了此前补记缺失。固定 Git／交付件及本轮用户指令足以核验本任务；不据此补造统筹放行，不另计本交付 P3。

定位约定：

- `R=/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`
- `P=R/product/energy-factory-formal-f1`
- `E=P/docs/verification/evidence/ft08/run-20261020T132550Z-d3b0r`
- `E0=P/docs/verification/evidence/ft08/run-20261020T121053Z-d3b0`
- `runner=P/tests/formal/ft08_d3b0r_runner.gd`
- `base_runner=P/tests/formal/ft08_d3b0_runner.gd`
- `launch=P/tests/formal/ft08_d3b0r_launch.py`
- `报告=P/docs/verification/FT08-Stage-D-D3b-0R-calibration.md`
- 源码行号绑定下列 HEAD；JSON 定位使用文件与键路径，数组下标从 0 起。

## 固定身份与指纹

以下均已独立核验；报告／交接还逐字等于 HEAD 对应 Git blob。

| 对象 | 固定值／SHA256 |
| --- | --- |
| 分支／HEAD | `test/ft08-d3b-0r-calibration`／`788631cd0db13b0bac74838778ea8226bfb6ce6b` |
| 实现／证据提交 | `19b75c4cc83ee10a32af78b08140c2922f6202b9` |
| 父交付 | `f4392d2da347ed7a64ef3cdcc6e91921ea414ecd` |
| 产品锚 | `e6bfa1bbeb31353561231d1ea056ce1b10a9876f` |
| 报告 | `cbdbe3e2caebbaf09a52d4ca788d351dc89c565b9af72f2f770d28ebfc21dd15` |
| 交接 | `3270cac32d87e5a21e83e12b4e3b7820a3cb9dbb8a27a6a97c64d40a21065bf4` |
| D3b 计划 | `3796c547d82e1c4fe414c783d181d08920123f9ff95837292d2c5f6881175c02` |
| E/execution-package-v2.json | `5731f085a6cf7db5d743b0616fb0ed871750b9195ba79b976a58251dc1ec9cdb` |
| E/SHA256SUMS | `8743deefbd3bd93dcd46980e36e5f7487ae9f78810311803a43949a6e67a69cc` |
| E/analysis.json | `8a2e63974e754ec5407b2415e7e491b1a54fb64e11a695d6304495a577733e69` |
| E/closeout-integrity.json | `7ea581bd43f9b232566f88851270eeb1408b9c655916f27150fc6ef592d16da8` |
| E/source-fixed.tar.gz | `4112824ce677cecc7ba49c66de80fa7233114dfa63f12fedc86358839a70e88b` |
| E/texture-cache.tar.gz | `2b02d59697d59839f90997531a7d32e833d23b0d0f9a636fdabef9420901d640` |

## 分级明细

| 级别／编号 | 裁定与影响 |
| --- | --- |
| P1 | **0**。现有证据未建立产品业务破坏、越权或可信测量下的重大性能缺陷。 |
| P2-D3B0-01 | **限定 CLOSED，不计开放项。** 原候选落成 test-only 参考端点，短业务／保存／队列对照成立；不扩张为完整输入、恢复、独立 worker 或性能基线全验收。 |
| P2-D3B0-02 | **开放，INCONCLUSIVE。** 无校准主线程 CPU 或完整准备工作域的保守 CPU 上界，不能裁定 50ms。详 D。 |
| P2-D3B0-03 | **开放，INCONCLUSIVE；包含 frame 执行 FAIL。** 局部计时覆盖扩大，但完整新增可绘帧成本、原 deadline 端点仍不足，退出崩溃未定因。详 E。 |
| P2-D3B0-04 | **开放，INCONCLUSIVE。** 有限间隔采样只能提供采样峰下界，不能证明瞬时峰及 64MiB 增量上界。详 F。 |
| P3-D3B0R-01 | **开放，非阻塞元数据缺陷。** v2 `$.entry_for_short_pilot` 遗留旧 driver／旧 run-id 后缀，和六个新入口冲突；复用前应在新版本修正，旧证据保持原字节。详 G。 |

因此开放计数 **P1/P2/P3＝0/3/1**。三个 P2 沿原编号，不另把 frame FAIL 重复计一个 P2；它仍是独立的运行失败事实，不能被脚本检查数消除。P3 不影响已发生的六个短校准实际入口归属，但不能继续把 v2 顶层字段当可直接执行指令。

## A．交付边界

**已验证。** `git diff --name-status e6bfa1bb HEAD` 为 **676 个新增 A 路径：docs 660、tests 16，M/D/R 和其他顶级目录均 0**。其中 D3b-0 原有 284 个；本次相对 `f4392d2d` 新增 **392 个：docs 379、tests 13**。新测试为 `ft08_d3b0r_*`，原 D3b-0 driver／runner／timer 未改。锚上已有产品、五 JSON、公共 DTO、保存、旧 tests／driver／旧证据均零 diff；没有只以部分产品白名单替代全路径检查。核查时 tracked status 为空，未清理既有 untracked 运行源／缓存。

提交链实际为 `f4392d2d → 19b75c4c → 788631cd`。读分支引用及各自最近 reflog，feature、D3b-0、V021-R1、READ 最后移动均早于本次执行开始 21:10:41：

| 分支 | 当前提交／最后移动（北京时间） |
| --- | --- |
| feature/formal-f1-foundation | `e6bfa1bb…`／10:42:40 |
| test/ft08-d3b-0-calibration | `f4392d2d…`／20:27:40 |
| test/ft08-v021-01-r1 | `210ccc5e571720b351d8a741adc7e7ce41c06449`／16:54:37 |
| docs/ft08-read-r9-a1 | `b91191160070b54961b0e4fd7237c36eaee83a27`／11:21:41 |
| READ B1／B2／B3 | `5cd44bdd…`／12:24:49；`1ea48be0…`／13:16:33；`991ac7bf…`／14:21:44 |
| READ B3R1／B3R2 | `ec024949…`／14:39:38；`bd72be2604347cd71bb17c8aca4bfa8748f2227c`／15:04:32 |

V021 原 BLOCKED 分支仍 `26000546397cef4fe3c93da745c4a7d768bb5b65`。旧分支提交对象未移动不等于当前分支包含所有旧分支文件；未把不在当前工作树的旧证据误称删除。

**已验证归档绑定。** 内存读取 `source-fixed.tar.gz`，其 **1548 成员＝1537 originals＋11 GDScript overlays**；每个 original 的 Git blob 哈希与固定父源相符，SHA256 与 manifest 相符，11 overlay 与交付源码逐字相同。现场 `E/source` 的同一 1548 文件也逐项匹配。纹理 archive **1394 成员／697 对 cache+md5**，各 cache SHA、资产 source_md5 绑定全部匹配。未发现源／overlay 漂移。

定位：`E/source-manifest.json:$.base/$.originals/$.new_test_overlays/$.caches`，`launch:123–148,195–197`。这证明冻结源可核对，不把现场 untracked `source/` 当唯一可重建物。

## B．计数、失败与索引

**已验证，直接从每份 `results[]` 重数，不采用 analysis／closeout 总数代替。**

| E 下 job | results 数／非 true 数 | timing.exit | 运行裁定 |
| --- | ---: | ---: | --- |
| business | 276／0 | 0 | 短业务检查通过 |
| queue | 148／0 | 0 | 短队列检查通过 |
| channels | 18／0 | 0 | 有限通道实验完成 |
| dense | 1020／0 | 0 | 合法构造／结构检查通过 |
| frame | 42／0 | **-6** | **FAIL** |

四个正常退出 job 合计 **1462／0**；全部脚本数组合计 1504／0 不能称整轮通过。实际六个校准 argv 与 v2 `$.calibration_jobs[].actual_argv` 逐项相同；compile 归档 exit0，只证明执行者当时编译完成，本复核未重新编译。

frame `stdout.txt` 先记录 `checks=42 failures=0`，随后 `handle_crash: Program crashed with signal 11` 和 C++ 回溯；`exit.json:$.timing` 为 `exit=-6, stop=null, pid_ended=true`。**“日志 SIG11”与“进程返回 -6”是两个分别记录的事实，不把 -6 改写为 -11。** 回溯包含 AppKit terminate 路径，支持退出阶段异常的限定；不能据符号栈确定根因。

`launch:232–239` 先留 exit／metadata，再以 exit0 和无 stop 为硬门；`ft08_d3b0r_analyze.py:36–50` 也按进程退出独立标 FAIL。原 `frame` 目录唯一、launcher 禁覆盖，归档中未见该 frame 再跑或改绿。此为对交付范围的核验，不声称掌握全部机器历史。

**旧失败已验证保留：**

- `E/history/run-20261020T131650Z-d3b0r/business/result.json`：**240／3**，布局 Esc 探针预期失败、step 时仍 recovering、job 未到结束。
- `E/history/run-20261020T132240Z-d3b0r/business/result.json`：**238／2**，参考启动固定时钟门失败、job 未到结束。
- 旧 D3b-0 `run-20261020T115600Z-d3b0/channels/result.json`：**72／1**，SHA `7e8568e1b715c664a27cb54c24300f7dbdf217bf9900b7b6107cd475b6b3a653`。
- 旧 D3b-0 `run-20261020T120541Z-d3b0/channels/result.json`：**8／3**，SHA `838118b1b14ed99317d93e952d1f0722372f8a9b0019368fcd0c7bd29e1112d1`。

本轮 history-index 的 **189 项**同时核“原现场／副本／登记 SHA”，全部相同。`E/SHA256SUMS` **376／376**、`E0/SHA256SUMS` **278／278**重新计算通过。没有用 history 覆盖原件，没有把早期 channels 成功重复加进最终 1462。失败原因说明与失败原件分开：早期失败不自动证明产品回归，未完成意外恢复也不算长 FT04 成功。

## C．P2-01：短参考端点可限定 CLOSED

**已验证候选等价。** `ft08_d3b0r_reference_session.gd` 与 `E0/candidates/ft08_d3b0_reference_session.gd` 逐字相同，SHA `09605f6537d1a90446f5beb2023fa35b74e3803764110a1f287f56bb2846a1cd`。Main 只将候选 Session preload 文件名换为 0R；归一化该一处路径后逐字相等。本轮 Main SHA `0979d05d58c47f8c540dccaa0562d3cf9b47ba0156b5bdd268249776cb335eae`。

亲读 `E/A_full-session.diff` 与 `E/A_full-main.diff`：删除观测实例／侧车／capture／accept／DTO 转发和信息导航／壳／dirty／相应输入分支；原模型、经营、Store／Codec、保存、双钟、队列和原 8000µs 预算保留。产品 `session.gd:724–804,894–943` 的 frame／absolute deadline／业务提交路径与参考差分相互核对，未发现借参考模式换算法或追加预算。

**已验证短业务原始数据。** 对 `E/business/pilot.json:$.business[]` 各行的 `initial/returns/final/publications` 整体与 B 深比较，七 lane 全等：A_full、B、C_region、C_operations、C_research、C_devices、原 Recording。全部终态 t16／ckpt16／seq4、每 lane 18 次发布；包括真实建造、同值拒绝、固定 nonce、出售收据、完整 world／金额／保存／队列／双钟。不是挑几个摘要字段相等。

对 `E/queue/pilot.json:$.business[]` 的 `initial/accepted/final/deliveries/publications` 整体比较，A_full、A_partial、B、C（operations）、Recording 五 lane 全等；forecast361、候选1，实际 queue1，终态 t1080／ckpt1080／seq2、两次发布，三段 Main 消费顺序一致。`runner:184–199` 由原 frame、原 Main priority 请求与自然 drain 完成；仅 delivery 的探针 `frame_id` 被排除，未删业务字段。

独立将 7×3＝**21 份 F-ref** 和 5×2＝**10 份 F-aid** `final.generations` 与各自 scratch 原保存信封逐份比较，**31／31 相同**。snapshot 本身保留世界、pending、issued、队列、收据／恢复与时钟，见 `base_runner:128–147,170–213`。

**已验证身份门独立。** 原 `ft07_ui_runner.gd:261–291` 对 Recording／RealSession 的 exact binding、health、全 mount 归档硬门未改。五 job 原门合计 **15 mount／5 required Recording**，每 job 均有 required mount；两个 A_full 参考实例另列 `reference_mounts`，不是原门的 explicit_default。`runner:102–150,166–208` 显式核参考脚本／基类、启动时钟、完成和 writer 释放；参考队列探针 `ft08_d3b0r_reference_queue.gd:9–29` 仍只调用一次原 Main 消费路径。

**已验证差异披露，未验证完整输入域。** `runner:70–93` 和 `business/pilot.json:$.ui_contract` 显示 A 焦点环1项、B5项，地图 Tab 分别留 FieldView／到 Information_region；双方布局 Esc 都保持打开，显式 close 关闭，confirmation.closed 回调恢复地图焦点且 world 不变。该控制只发 closed 信号，不是完整确认交易。C 的信息模态／恢复卡延后路径保留，A 删除信息层产生的差异已在 `variant-contract-v2.json:$.A_full`、报告 L39–41 明示。

**裁定：可关闭短参考端点缺口。** 未跑完整输入组合、确认／恢复卡仲裁矩阵、A 的长恢复／失败重试透明性，以及 A/B/C 独立匹配 worker。正确性 runner 同进程预载所有变体，不能作为 A 的独立堆／冷启动基线。完整性能所需的这些条件仍是后续任务前置条件；本限定 CLOSED 不等于完整 A-B-C 差或所有变体透明性已验证。

## D．P2-02：50ms CPU 仍 INCONCLUSIVE

**已验证固定运行时的反射与正控记录。** `runner:211–229` 在实际 OS 对象上取方法表并查询 `has_method("get_process_cpu_time")`；`E/channels/pilot.json:$.cpu` 记录 **false**，候选只含 memory/thread 方法，`performance_time_process=0.0`。

| 正控 | elapsed_us | 归档结果 |
| --- | ---: | --- |
| 空载 | 1 | 主线程 caller/main 均1 |
| 主线程20万次循环 | 5234 | 算术结果840004，caller/main 均1 |
| 请求等待20ms | 25133 | 等待时间进入 elapsed |
| 自有线程循环＋主线程 join | 6014 | 算术结果840004，不能归为主线程 CPU |

frame 的348段 caller ID也均1，只覆盖已记录回调，不证明初始化、资源或工作线程的全部 CPU。`Performance.TIME_PROCESS` 该次为0亦不是“CPU为0”；未建立计数器含义／有效测量通道。

**裁定：保持 P2-02。** 原始字段为 elapsed／t0／t1，报告 L45–49 没有改名 CPU，也没有声称 50ms 通过或失败。证据只能确认这版运行时没有所试的方法，不能泛化为任何 CPU 通道都不可能。首次完整准备工作域、线程归属和保守上界仍待验证，不能以 API 名称或已知循环的 elapsed 替代。

## E．P2-03：完整帧仍 INCONCLUSIVE，frame FAIL 保留

**已验证 wrapper 静态透明边界。** 四个 wrapper 文件 main／obs／projection／shell 共 **58** 个 Trace.enter 包装方法；逐方法签名与原方法相同，每方法一次 super、原参数原返回。`ft08_d3b0r_main_shell.gd` 与原 Main 的唯一差异是 InformationShell preload 路径。Obs／Projection 的 adopt 按原脚本属性引用转移并 `is_same` 校验（两文件 L5–12）；没有改原 Session／Recording 基类。

`ft08_d3b0r_trace.gd:3–60` 使用32768×10 interval及8192×4 marker预分配槽，有 interval overflow、marker overflow、missing-exit显式标记；方法名登记／stack仍有开销。已运行的窗外负控是 marker overflow 和 missing-exit（`runner:291–297`），不冒称 interval 容量溢出也有单独运行负控。

**独立重算原始 trace：**

- `frame/pilot.json:$.trace.raw` 分成 **348段**，markers分成 **356条**，**30方法**；process／pre_draw／post_draw各115，changed7、input_dispatch4。
- Main_process114、Shell_process114、Main_input4、Main_refresh13、Shell_invalidate19；capture_step6、try_seal5、accept6、publish5、selected2；batch_add2、seal_batch1、begin/end recovery各1。
- 无负时长、缺失退出或进入／退出counter不一致；父先于子且区间包围；新层区间涉及的process组都有各一个process/pre_draw/post_draw标记。
- 对 obs／projection／shell 类区间按process独立并集合并，inclusive总和 **147,926µs**，去重总并集 **78,223µs**。本会话另写只读算术重算的逐process并集、逐方法独占均与 analysis 相同。

**这不是完整帧总成本，也不是 p95。** 原 Session 初始化／reset／static balance、匿名回调／native GUI dispatch、引擎资源线程、精确 frame／absolute deadline 取点仍缺；Main_process 是包围上下文，不能全部算新增层。frame 沿用正确性 changed 深快照，动态名字登记和探针本身污染成本；没有可用于全新 wrapper 的完整扰动校正。`analysis.json:$.trace.not_covered/measurement_pollution`、`timer-coverage.json`、报告 L53–61 均保留限制；未把相同帧号或多个 p95 相加。

短恢复由 `runner:277–286` 的原 application-resumed 通知、wall＋2000ms／mono冻结触发，原8000预算，在线4tick后完成C0／两tick／批封存／保存，终t6／ckpt6／ready。此诊断路径不是长 FT04，也没有 A/B/C 对照与100个episode。

**裁定：P2-03保持开放；frame进程明确 FAIL。** 退出发生在脚本结果之后并不能豁免退出门；原FAIL、栈和exit已保留，归档没有重跑改绿。根因**待验证**，不能指定为产品回归、wrapper缺陷、纯引擎问题或无害退出噪声。4/8/16ms门均不能据此通过。

## F．P2-04：堆峰仍 INCONCLUSIVE；64KiB 需精确措辞

**已验证采样实现与原始记录。** `ft08_d3b0r_heap.gd:11–25` 用自有Thread和预分配槽记录 `t0/current/t1`；请求间隔500µs。`runner:230–246` 先128MiB触页／释放建立历史峰，再采8MiB和12次64KiB短命分配，join后输出。

从 `channels/pilot.json:$.heap.samples` 独立分组得到 **36次读数**；相邻读起点间隔 **751–2744µs**，最长读调用包围区间 **1972µs**。不是固定500µs实际采样；观测最大间隔也不是未来调度上界。

128MiB历史峰为 **170,218,785 B**。8MiB pulse 的 `[申请起点,触页完成,释放后]` 为 `[1636918,1637764,1642279]µs`，全区间5361µs、触页后区间4515µs；六个读区间与触页后窗口相交，另一个在触页完成前读到同值。采样最大值 **44,872,241 B** 等于 held_current，历史peak不变，支持该次短命分配可见；不代表所有短命分配可见。

**64KiB的准确限定（独立核验）：**

1. 12次申请起点至释放后为2–35µs，**12个“触页完成→释放后”区间均没有与任何采样读区间重叠**；包括微秒量化成0的窗口，不是零分配成本。
2. **不能写“12次64KiB分配全都完全漏采”。** `$.heap.pulses[10]`（第10个64KiB pulse）的 t0/touched/freed为 **1658673／1658687／1658689µs**；第31次样本（0起样本30，即 flat samples[90:93]）为 **[1658685,36552121,1658686]**。它在触页完成前已经读到 **36,552,121 B**，恰等于该pulse的held_current。
3. 用闭区间判断申请全窗口时，另外有两个样本边界恰碰 t0，但读数仍低于对应held_current，不能据一微秒边界证明捕获。其余9个64KiB全申请窗口没有读区间重叠。由这些数据能确认实际存在采样空窗，不能把“post-touch无重叠”扩大为“所有分配均未被检测”。

报告 L69 的“12个持有窗无相交”按其分析采用的 touched→freed 定义成立；交接的“均漏采”只能沿此窄定义承接。`analyze.py:80–85` 明确用 `pulse[1]..pulse[2]` 判相交，未测试完整分配区间。本报告补清口径，不回写原件，也不因这处精细限定另增重复P2或P3。

**裁定：保持 P2-04。** 样本最大值只能作为观测工作窗峰值的下界；没有瞬时峰保证、分配速率／总额上界或匹配独立A/B/C worker，不能证明64MiB新层增量。未见用RSS／节点数／JSON替代静态堆，也未增加native扩展／依赖／权限。更短请求间隔或更大正控本身不能补成严格瞬时上界。

## G．执行包 v2、保护和未做项

**已验证 P3-D3B0R-01。** `execution-package-v2.json:$.entry_for_short_pilot` 仍为：

```text
python3 -B tests/formal/ft08_d3b0_driver.py <prepare|compile|channels|business|queue|frame> <fresh-run-id-ending-d3b0>
```

它指向旧driver、旧后缀且不含dense；原driver还固定产品锚，不能代表本次父源f4392d2d的0R入口。六个 `$.calibration_jobs[].runnable_entry` 则正确指向 `ft08_d3b0r_launch.py`，run-id后缀d3b0r，source_setup／prepare／实际argv／证据位置／180s门可审且和原件相符。故不是跑错程序的证据，但顶层字段有误导风险。建议未来修订版本删除或明确标为历史字段，统一到0R入口；不改本轮冻结包。

**已验证非全量执行器。** 六个完整测量job的 `measurement_entry` 均为null、明确NOT IMPLEMENTED；没有可承接的100样本执行实现，不能循环短pilot冒充完整job。

| 设计job | 实际开放依赖／本复核解释 |
| --- | --- |
| cpu-pump | P2-03；完整新增段、原deadline及自动pump域 |
| ui-first-refresh | P2-02/03；完整准备CPU／可绘帧 |
| bytes-counts | `depends_on_open_gates=[]`、独立子job候选；normalizer、所有权／共享身份端点及完整用例尚未实现／运行 |
| heap-peak | P2-04；匹配独立worker和瞬时峰证明 |
| nav1000 | P2-03/04；帧、峰值及引用增长跟踪 |
| ft04-cost | P2-03/04；完整episode／新增帧／堆；长恢复与冻结retry未跑 |

完整性能worker仍需与A_full匹配。bytes-counts条目的通用 `baseline_dependency` 继承了“完整成本需要匹配worker”文字；结合空依赖表及 `extra_required` 的“no CPU/frame/heap dependency”，不能据此强加A差分／CPU／frame／heap前置门。绝对JSON字节和容器结构可以另行裁定，且不因此裁定真实堆。

20预热／100样本、六排列轮换、C四页分池、nearest-rank p95、180s worker及2.606小时量级估算均为设计而非执行结果。完整操作／episode才算样本，不能拿pump/tick充数；超时partial、不挑最快100、不覆盖失败的分片规则已写在 `$.sharding`，未发现放宽N或预算。

**保护已验证至源码和归档证据。** `E/drivers/launch_guard.py` 与原guard逐字相同，SHA `9c969b4d8b3f172983a495453d1e9e3cdc33f19b23e3844b706996b083d09330`。`launch:44–62,149–171,186–239` 保留默认根仅lstat、HOME访问隔离、自有外侧canary、启动前后互斥、180s watchdog和只处置自有child PID。canary实际拒读／拒写、前后SHA相同；六个exit默认根metadata前后相同；14份归档process gate均clear。当前E各scratch没有writer.lock，参考lane也记录原Session退出释放；没有锁删除补救。

源码／实际argv／incidents未显示sudo/root/fs_usage或新增native依赖，沙箱拒绝分别作为引擎前事件保留，不当作运行失败。元数据相等不单独证明无IO；此处不借保护记录关闭READ合同。final-process-gate是执行者当时的记录，本复核没有另行运行进程探针来冒充独立运行验收。

**明确未做：** D3b全量／D4、1000有效导航、完整512KiB／16MiB门、独立worker堆差、完整50ms／4/8/16ms预算、长FT04／全部retry、Windows／原生交互／真人。frame虽使用macOS图形后端，仍是合成测试路径，不据此称原生用户交互验收。

## H．下一步建议与最小任务包

**建议，尚未执行／未派工：接受PARTIAL，先转可独立判定子job。** 这一顺序可以交付可判结果，不要求先解决当前无法证明的瞬时堆峰；也不表示绕过任何依赖性能门。`P/docs/verification/FT08-Stage-D-D3b-plan.md:78,119–142` 支持将绝对字节／结构与真实堆、CPU区分。

**最小下一任务：bytes-counts，含F-dense结构数量承接。**

1. 固定产品锚／0R交付／五JSON／规范编码与所有权清单；新test-only文件、新run-id和新证据，不改旧证据。先修新执行包的P3入口歧义，不原地修历史v2。保留原guard、HOME／canary／互斥、180s和业务／mount硬门。
2. 审查可独立运行的UTF-8规范normalizer：稳定键序、无空白、原标量类型／十进制及完整金额ID、Packed数组透明转换；不能用字符数或int→float简化。共享引用只有身份端点证明才去重，相等内容不当同对象；无法证明时给保守上界和限制。序列化／oracle留在独立字节测量域，不称堆或CPU成本。
3. 按固定计划覆盖真实0/1/59/60/61窗、同t100成功命令、256明细／64分页、六场dense、恢复／pending冻结、活恢复与最近完整摘要及暂存副本；逐状态列单DTO≤524288B、全活JSON≤16777216B和容器数量。实测合法世界和schema最长字段上界分列，不把适配输入冒充真实经营。
4. 已有dense可以作为夹具结构输入。本复核从 `dense/pilot.json:$.dense.fields[]`、五JSON的原footprint逐设备独立还原占地和接触，核936台／1802占地格／1924唯一设备对／2296接触边，无重叠或落在非净地；mask净地1885。958命令＝5启场＋17扩建＋936建造，全部成功，fields设备合并与world设备完全相同。原构造脚本 `runner:302–370` 走Commands与Store，但科技closure和初始资金是声明的测试seed，不是自然成长或最大布局证明。**dense Main.boot／长经营未跑**，其Recording mount在L371是独立F-ref保护参考。未来运行dense业务必须另留真实boot／业务证据，不能借本结构复核宣称动态通过。
5. 交付逐状态原始结构、编码／所有权版本、真实业务与保存对照、进程exit／全部FAIL／NOT RUN、SHA索引及未覆盖清单。未实现的端点明示未证；不顺带运行全量性能、nav1000或长FT04。

**D3b-0R2的裁定：现在不推荐作为统一下一步。** 若后续要判性能，由统筹另立有明确成功条件和停点的端点任务：先隔离frame退出异常，再验证完整timer／deadline／可绘帧和无正确性历史污染的计量lane；CPU需真实计数器或完整保守上界；heap需新的可审瞬时峰／分配上界方法，不能只调快采样率。已有FAIL不覆写，新attempt链接原失败；需要新增native扩展／权限／依赖的方案先提出具体变更，当前不授权。

**不应做：** 不立即重跑frame到绿，不把SIG11归为无害后忽略退出，不把78,223µs称完整成本／p95，不把样本峰称瞬时上界，不把短pilot循环100次，不增预算／watchdog／删业务／减少N，不重开READ root IO工具链，不修改产品seam、五JSON、公共DTO、保存或旧tests，不启动D3b全量／D4。

## 仍开放项与交付边界

本轮三项P2、P3入口歧义、frame退出根因；完整A/B/C独立worker及未覆盖的输入／确认／恢复透明性；CPU／可绘帧／瞬时堆预算、512KiB／16MiB、100样本、1000导航、长FT04／完整retry仍开放。V021整体、READ INCOMPLETE／IR-READ-01/P2、旧FAIL、Stage D、FT-08、FT-06／FT-10、M2、Windows／原生交互／真人／真实OS故障均未因本次PARTIAL接受而关闭。

产品复核结果是可承接的短参考端点、合法夹具结构与通道限制；协作复核结果是独立阅读／重数／失败保留成立，发现一项P3和接手卡补记缺项。当前仅交独立复核报告，统筹终验仍待其独立完成。

## 与PM首验的最后对照

此节在上述独立结论首次落盘之后补充；首次落盘前未读 `R/research/2026-10-20-FT08-d3b-0r-review.md`。

**阅读顺序已留证。** UTC **14:44:43** 先计算本报告对照前版本：28,666 B，SHA256 **`0451c15703f6c026be5b9f7503f1710e577d580f530ca2b21fe9c10593878fdc`**；然后首次读取PM报告全文。该哈希定位对照前版本，不是最终报告哈希。

PM报告为37,249 B，SHA256 **`d5b399631ba104e784d49bf223ac939e39ef318c3e059bc453a3d36fbd36b763`**。对照结果如下：

| 对照项 | 一致／分歧及定位 |
| --- | --- |
| 接受范围／分级 | **一致，无实质分歧。** PM L3–9、258–267同样接受限定PARTIAL，0/3/1；不作终验关闭或性能放行。 |
| A_full | **一致。** PM L119–146与本报告C均核候选等价、7／5 lane及31份保存；只关闭短参考端点，完整输入／恢复／worker仍待验证。 |
| CPU | **一致。** PM L150–161同样区分固定运行时反射、elapsed正控与尚未建立的CPU／完整上界。 |
| frame | **一致。** PM L169–184同样重算348／356／30、147926／78223µs；局部诊断不可判完整帧，SIG11与exit-6分别保留，根因待验证。 |
| heap精确限定 | **一致，独立读raw得到同一反例。** PM L190–208也定位pulse[10]与flat samples[90–92]，确认触页完成前采到一次64KiB分配；“12个post-touch窗无交集”不等于“12次分配全漏检”。 |
| P3入口 | **一致，同一项，不重复计数。** PM L231–239定位v2顶层旧driver／旧标签；应在未来新版修正，不覆盖冻结v2。 |
| 下一步 | **一致。** PM L269–284同样建议先规范bytes/counts及F-dense结构核验，0R2有具体问题再另立；不放行全量／D4。 |

没有因读到PM结论而调整本报告的级别、门状态或路线建议。PM另有更细的request trace展开核对；本报告不把该项直接列为本会话独立重算成果。双方的同结论来自各自只读核对，也不等于新增一次实际运行。

## 最终交付与停止声明

本报告已完成A–H、三个未证门与frame FAIL裁定、最小后续建议及PM最后对照。未发生上下文压缩；用户通知网络中断后，本会话沿同一任务先落盘再对照，未降低判据或接新任务。

唯一产物：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-20-FT08-d3b-0r-independent-review.md`。无commit／PR，不改任务状态。最终SHA256由交付回复给出；上方对照前SHA不充当最终SHA。

**未参与执行、未参与 PM 首验、未启动引擎、未自我验收、不代替统筹终验。** 本次复核完成即停止，不派工、不接全量／D4／其他任务。本次为完成通知，无需用户回复。
