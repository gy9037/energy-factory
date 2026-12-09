# FT08-V021-01-R1 非执行者源码／原始证据独立复核

日期：2026-10-20（Asia/Shanghai）。**结论：独立复核通过，仅限 FT08-V021-01-R1 的测试实现与本轮归档执行证据。P1/P2/P3＝0/0/1；唯一 P3 为已提示、经本会话独立确认的结果元数据说明瑕疵，不阻塞本任务。** 不把 48,914/0 写成 V021 全部、Stage D、FT-08 或 M2 通过。统筹终验和仍开放事项见末节。

## 身份、阅读顺序与方法

R＝`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`；P＝`R/product/energy-factory-formal-f1`；E＝`P/docs/verification/evidence/ft08/run-20261020T083112Z-v021-r1`；X＝`E/execution-v021`。源码路径默认相对 P，研究／决定／任务路径相对 R。行号指本次固定文件，JSON 数组下标从 0 起。

**声明：未参与执行、未参与 PM 首验、未启动引擎、未自我验收、不代替统筹终验。** 本会话没有启动 Godot／游戏／项目 parser／runner／driver／oracle／fs_usage，没有 sudo/root、派工、D3b/D4、产品或测试修补、旧证据改写、commit/PR/push/merge。唯一新增文件为本报告。复核使用文件阅读、只读 Git、SHA256、标准库 JSON 读取／逐项重数／整数比较；没有导入或调用被验 Python 模块，没有重新运行产品 Codec 或被验断言。

本轮 UTC 10:48:50 开始，依用户顺序先读 16:55 交接卡、READ 限定承接决定、R1 报告、R1 交接、readiness、会话政策，再读产品 AGENTS/PROJECT、FT-08 任务、计划／增补／recheck／采用决定及相关源码、原件。另核根入口、唯一 Ready Idea、协作补充、需求地图及锁定规范 §3/7/18/19/20/21/23。两处 STANDARD 的 SHA256 均为 `6c561dc8f7d07399c3115d75b2c39aa5c198a440040135b8db674e171c7a07a3`。较早阶段页和 PROJECT 的历史快照不覆盖本任务固定对象。

用户重试指令作为同一复核任务的继续。本轮至独立结论落盘没有再发生网络失败或上下文压缩；未通过网络取资料。模型身份为 Codex／GPT-6 系列；精确后端、推理档及 session ID 无独立暴露字段，记未知，不借用执行者或 PM handle。

**独立性顺序：本报告 A–D、问题分级和通过结论先由源码／原件形成并落盘；此时尚未读取 `research/2026-10-20-FT08-v021-r1-review.md`。用户任务已告知 P3 题目，因此不冒称对该题目完全盲审。PM 文件最后只用于对照，结果追加在专节。**

## 固定对象：自行核得的 Git 与 SHA256

| 对象 | 实际核得 |
| --- | --- |
| 分支／HEAD | `test/ft08-v021-01-r1`／`210ccc5e571720b351d8a741adc7e7ce41c06449`；首次 tracked status 为空 |
| 产品锚／feature 指针 | 两者均为 `e6bfa1bbeb31353561231d1ea056ce1b10a9876f` |
| R1 代码提交 | `d4affa9fb06f0a37814f1a7c6f00a0156141ed0b`，父 `26000546397cef4fe3c93da745c4a7d768bb5b65` |
| BLOCKED 历史 | `26000546` 的父为 `a95ca3883d2051d93bb7a2fda92742f093bb82e9`，后者父为产品锚；完整链保留在任务分支 |
| 执行源投影 | `549aeae02661469e92f09b659efcff2c1152fa17`；父 `a95ca3883d2051d93bb7a2fda92742f093bb82e9`；树 `896d4432e5a223e983fb75adeca73e04dcfb9c47` |
| R1 报告 | `docs/verification/FT08-Stage-D-D3a2-1f-r1.md`，8,742B，`af822008e92715ec2c5be3b56f08a3231818f0021135b7e863b6ea5d75fc7d4b` |
| R1 交接 | `docs/handoff/handoff-ft08-v021-01-r1-20261020.md`，3,570B，`9e02bcf1013ea9208fbc45ab8f2f3c013a1b41a00b6309bbb679124f47950f9b` |
| E/SHA256SUMS | 1,517 个互异成员；`731f7384cd7b5dbd0adb3e926b84f4d63f944f6eaac3f8fc8a69209a0b02d16e` |
| E/source-binding.json | `465925a10901cf73045524de95c9eb5df35c850a5387af2896f3786a355fee02` |
| X/manifest.json | `f828d1043f8d7db38baed46f5627085bfd1e5afd46b74472a218f5d886c50605` |
| E/closeout-integrity.json | `34a08f7b5699027db074f67c96a90350ff13a014267628a3fd96d2d9ed8095a7` |

已逐项重算 `X/preparation.json.inputs[0:16]` 及归档副本 hash。计划 `a85d07fa…63cc`、增补 `27cc3d9f…db28`、recheck `a1006f23…81f9`、采用决定 `f86d21f1…20e7`、readiness `da5d2db8…afed`、READ 限定决定 `b8e92a07…51c9`、READ 复核 `690c8ea6…d68a` 均对应固定输入。readiness 中关于 `_published` 顺序的勘误已用于源码对照，没有沿用旧计划“accept 后清 pending”的不精确描述。

## A. 源码实现、透明性与投影

**A1 已验证：五个 V021 文件逐行亲读；透明探针没有替代业务结果。**

| 文件及本次 SHA256 | 关键定位与判断 |
| --- | --- |
| `tests/formal/ft08_v021_runner.gd`；`6b63b4a69a11595efea51775279394f13e0e7381d0616133bc1a06f612f89391` | L153–188：合法种子真实 commit/close，再原 Main boot；L124–138：真实 frame 与固定双钟；L195–260：真实 submit/retry、故障和完整判据；L278–292：两 fresh lane 与原 `_finish` |
| `tests/formal/ft08_v021_store_probe.gd`；`805f36b73c0b16c3ec6e1296754a3426b82b7d66e268a8b70b64e171b09b92a0` | L10–19：枚举原 script 全属性，数组／字典深复制，其余保持引用，逐属性相等；L47–57：原参一次 `super.commit(w)`，返回原 `result`；未 reopen/close 原运行 Store、换 token 或造成功返回 |
| `tests/formal/ft08_v021_observations_probe.gd`；`1906b592b587698d78400a9a9f7d99cee92e538cb894ad32f4414ffe44bd0069` | L9–18：全属性 adopt、同 projection；L21–61：同步内存 mark，128 条上限，capture/accept/begin/end 各一次 super；无 await、业务请求或 take |
| `tests/formal/ft08_v021_oracle.py`；`791000d724500d6dc189ab3fc8dda0f1989e4d1ecc3322ebf7eb754a04051aae` | L12–45：只读取五 JSON，Decimal／整数配方，不导入产品或 Observations；本会话另读内容并独立核 17 行算术，没有调用 generate |
| `tests/formal/ft08_v021_driver.py`；`48710445ca7a28889157a6e10913727a32f16f918312a0cc49c7288db401b560` | L83–107：固定路径、差异、输入 hash 与 guard 门；L176–222：源／引擎／保护门；L233–261：双 lane 完整业务对照和次数／文件分类；L265–294：编译先行、四 job 串行、首硬失败 STOP |

八份 `X/<job>/<lane>/adopt.json` 与原源码顶层 `var` 集合逐项相等：Store **9** 槽、Obs **29** 槽、OperatingStep **15** 槽。Obs 包括 `_last_complete_recovery`、`_recovery_committed`；八份 `same_token/same_dir_access/same_projection/lock_is_mine` 全 true。原 Store 属性定位 `src/formal/save/world_store.gd:25–39`；Obs 属性 L11–41；Step probe 为未改的 `tests/formal/ft08_read_step_probe.gd:6–49`。同锁不仅靠 adopt 标记：每次 commit 原件均为 locked/lock_is_mine=true，单 lane 的 token SHA 恒定。

原 Main 工厂先 hook 双钟再 start（`src/formal/formal_main.gd:238–242`）；`ft08_rec_main_probe.gd:7–14` 不屏蔽平台通知；`ft08_pub_main_probe.gd:9–29` 仍委托真实 Main take。原 Main 的 `take_recoveries/take_command_results` 在 L148/164，V021 没有新增消费者。changed 回调 L79–85 同步只读、有界；保存副本 IO 在 Store 观察层明确发生，不冒充 READ 查询零 IO。

**A2 已验证：fault 完整落在既有 Store/Session 路径；预算和断言未削弱。** 原 `world_store.gd:330–408` 的 seq、真实 pending、半写、读回缓冲翻位、absent、done/target hash 路径保持原样；`session.gd:620–675` 原保存与 retry 返回保持原样。新 runner 只在 L217–221 设置既有 `store.fault`，成功前清同一 fault；没有赋 Session world/ckpt/job/pending/summary 来凑输出。

原 `budget_us=8000`（Session L65）、同一在线 deadline（L879–890）和 recovery deadline（L712–758）不变。runner L128–136、L243–261 仍执行 5s/512 pumps、16 步、一次接纳与上限门；driver L154–155、L279–287 保留每 job 两 lane 共用 180s，Store32/Obs128/trace4096 等限制。原观察器缺 exit、绑定及 overflow 门在 `ft07_recording_session.gd:38–52,158–165`、`ft07_ui_runner.gd:139–169,256–291`，并未改写或绕过。

**A3 已验证：投影是可定位的同源码执行对象，不是任务 HEAD。** 对两个父子 diff 直接比较，`a95ca388→549aeae` 与 `26000546→d4affa9f` 的 runner patch 完全相同；旧 runner 全字节做 `snap(`→`snap_state(` 替换恰好 8 次即得到现文件，无其他字节变化。父类 `ft07_ui_runner.gd:320` 的 `snap() -> String` 保持原样。

`git diff e6bfa1bb 549aeae --name-status` 恰为五个 V021 文件的 A；`549aeae→210ccc5e` 在 driver FIXED 六组路径内零 diff。Git archive 读出的 **1,447** 文件集合与 manifest 一致，hash 全相等，并与现存执行快照 `/private/tmp/ft08-v021-01-source-szi6cd1x` 全字节相等；`source-code.tar.gz` 的 **121** 文件也逐字对应。任务 HEAD 相对锚为 docs 1,572 路径、tests 5 路径，没有产品路径。任务分支继承完整 BLOCKED 提交，source projection 只省去不在执行固定路径中的归档 docs。

`E/source-projection.commit.txt` 与 `git cat-file commit 549aeae` 原字节相同，SHA `e65f01965201ba7d6c6818680046d56048d772aeca888941c99e9739a1b23527`；pack SHA `fe86312f240b205c0e1dbc4ada4f9be82b49585f581bcbef31437f06fa151641`。未安装 pack 或写 Git 对象，异仓恢复操作未重演。`X` 名称满足原 driver 的 `-v021` 门，外层 E 是本轮新 R1 根。

**推断：**在本次固定源与有限负载内，上述透明性足以支持原产品路径的保存／发布结论；不外推任何未来版本、任意超限负载或真实 OS 故障。

## B. 原始证据、计数与业务边界

**B1 已验证：四份 `result.json.results[]` 全部逐项遍历，重新统计 `ok`，与汇总字段相符。** 每个 W/R/N job 含 recording 6,802 项、default 6,802 项及 setup/completion/final gate 共 5 项；D 两 lane 各 4,041 项加 5 项。

| X 下 job | checks／断言 failed | 每 lane 目标尝试／预期故障／成功 | `result.json` SHA256 |
| --- | ---: | --- | --- |
| write | 13,609／0 | 12／11／1 | `e5ddad880d06f7bb13a0fd3a94a91452e3c711add8aa4693de24aac9c8584b05` |
| readback | 13,609／0 | 12／11／1 | `e442ac31e6a04afd7c74200d586af2dedeb51c194c4034c7cc6712e237779f94` |
| rename_absent | 13,609／0 | 12／11／1 | `6a8111bd73f150fc96d53548d71357dd89b4b8d1cf92243a88a9cedaec29d5d7` |
| rename_done | 8,087／0 | 1／0／1，随后 NOTHING_TO_RETRY | `bd3676ba6cf6e42987c0993b4befe5cc3cd631426df6d05b4dee5a6fdf0909be` |

合计 **48,914/0**；目标提交 **74＝66 次预期故障返回＋8 次成功**。seed、build、shutdown 不混入目标数；每 lane `commit-attempts.json[0]` 为 build，目标为 `[1:]`。W/R/N 共 13 条 Store 记录／lane，D 2 条。四 job 八 lane 的 steps 原件都是 16 行，合计 **128**。未把 66 次 `ok=false` 的注入结果算作断言 FAIL，也未将编译 checks=0 算作业务检查。

**B2 已验证：八 lane 的 seed、S0–S8、步骤报告与独立算术一致。** 亲读五 JSON 中 G1=24E、R1=6E/0.10RP/E、居民早高峰价0.050、C1=50C，以及原参考八台。种子八台成本1020C；2000C/RP0 为明确测试余额。八份 seed 均有 World validation=[]、Codec valid、原 commit seq1 和 closed_locked=false；S0 世界等于该可信种子返回，wall=A/mono0、ready，无恢复作业。

| 取点 | world.t／ckpt／n | coins_uC／rp_uRP | 原件结论 |
| --- | --- | --- | --- |
| S1 | 1／0／1 | 2000900000／600000 | 第一个真实 frame 步；无保存 |
| S2、S3 | 1／1／1 | 1950900000／600000 | submit 实建 C1(9,9,0)、ID9、支付50C；S3 PRIORITY_SAME，除 stage 标签外完整快照相同 |
| S4 | 2／1／2 | 1951800000／1200000 | build 费用闭入窗口、open 清零 |
| S5 | 15／1／15 | 1963500000／9000000 | 只有 seed/build 成功保存；pub16，Store 已观察1次 |
| W/R/N S6、十次 S7 | 15／1／15 | 同 S5 | 候选 t16、1964400000／9600000；t16−ckpt1=15，自然触发 |
| S8；D S6-success | 16／16／16 | 1964400000／9600000 | sale14400000、build−50000000、research_gain9600000；open 全0 |

对全部阶段重数七 scope×14 分类的 closed/open 值，金额公式为 `2000000000+j×900000−(已建造?50000000:0)`、RP=`j×600000`；未调用被验 `reconciles`。对128份实际 step 逐条核 `report.t=j−1/phase=1/income=900000/rp=600000`，repaired/expired/auto_repairs=[]、first_aid=bankrupt=0、errors=[]，双钟逐秒同步、真实寿命600000−j×1000／热0。实际 max step 为238ms，pumps 全0，仅证明未超本测试5s/512上限。

**B3 已验证：冻结、一次接纳与四取点。** W/R/N 的 `stages.json[6:17]` 为 S6＋十次 S7，逐字段核同 pending/packet、完整 canonical SHA、serial17 和 step_calls；旧 world/step/projection source/boundary、DTO current_config/latest_step/window60/open_cash、events 均保持 S5 值，pub仍16。候选 input 的 seq保持2，Store 每次原协议改封套 seq3…14；成功 seq14，D seq3，不把跳号当重复经营。

| 边界 | 八 lane 实际取值／定位 |
| --- | --- |
| Store-return | 最后目标 `commit-attempts.json[-1].store_return`：仍旧 world.t15/ckpt1/pub16/n15；原 result 已 ok、可信 target 已落盘 |
| accept enter/exit | `observation-boundaries.json[66]` 为目标 enter，`[67]` 为 exit；enter world16/pending空/ckpt1/pub16/n15；exit pub17/n16、ckpt仍1；目标 packet 等于 capture exit，W/R/N 又等于 S6 冻结 packet |
| 完整 changed | W/R/N `changed.json[27]` 已 world16/ckpt16/pub17/n16，state=recovering；`[28]` ready。D `[16]` ready；不是把 accept 内部当完整发布 |
| retry 返回 | W/R/N `success-retry-return.json` 为原 ok/reasons=[]，随后同同步调用栈的 S8 已ready；D `nothing-to-retry-return.json` 为原拒绝原因，S6-D-success 与 S8 除标签外全等 |

每 lane 16 个 capture_step_exit、17 个 accept_enter（含1次建造），`packet.t_end=16` 的 accept_enter 恰1次；W/R/N retry 后 Step 计数仍16。S6后双钟固定1700000016000/16000000；所有候选、changed、Obs 边界均无 catchup/真实恢复批，world.next_job仍1，无额外 C0 commit。W/R/N 内部 episode_count 1→2，但 begin/end 的 simulated_ticks=0，最终 recovery_summary=null、_recovery_committed=false、原 epoch/segment1/n16 保留；D episode_count仍1。八份 `main.json` 的 notifications/delivery/recovery_records 都为空。零credit尝试编号未冒充真实补算。

**B4 已验证：读者和故障落盘原件。** 每份 `readers.json.held` 与 `original_values` 全值相等；W/R/N各13对、D各2对，最早是S5旧DTO/events，最后为S8新DTO/events。事件31→33，仅多一秒 sale/RP，建造项保留。对双 lane 的全部 stage 键再次比较，仅规范化精确 epoch 及其冒号前缀，包含 driver 原比较未列出的 hash 键，四 job 差异均0。

遍历全部 **1,174 条** `commit-attempts[].files_before/files_after` 文件记录，逐条核副本 bytes/SHA；完整封套独立核 payload SHA，并将列式 devices 展开后与原 `decoded_world` 全值比较。此数含重复保留的原件副本，不是1,174次提交。W的286条重复记录为截断pending、不可读完整JSON；R/N全部完整pending的payload/hash合法，目标json缺失；D正确target存在、pending已移走。各目标原错误分别为“写入失败（注入）”“读回字节不符”“改名失败，目标不存在：未提交（pending 保留）”；成功返回 world 只相对 input 合法替换 seq。未运行产品 Codec，未将 R 的故障比较缓冲误说成落盘pending损坏。

**B5 已验证：最终观察器门真实保留且归档完整。** 四份 `observer_final_gate` 都为 ok=true、required_mounts=1、registered=archived=2、failures=[]。每份 `observer-runs.json[0]` 为 RecordingSession 且 base_bound=true；`[1]` 为 explicit_default=true 的真实 Session，不是遗漏 mount。

逐条核 `request-trace.jsonl` 与 archive trace 相同：W/R/N各26行、13对 entry/exit（build、priority、11 retry），D6行、3对；call_serial/case/event/root/method/args身份配对，没有缺 exit 或多余 exit。health.errors=[]、记录数低于4096；只覆盖本任务实际调用的方法，不冒称十方法均动态运行。W/R/N第一次故障来自 frame，不在 retry request trace，故 trace 的 SAVE_FAILED exit 是10次而非11次；与 Store 11次预期故障完全相容。

### B 原件 SHA 定位索引

上文所有八 lane 原件均已读。以下数字为已全量校验的 **E/SHA256SUMS 实际行号**，可直接取得对应文件完整 SHA256；索引自身指纹见固定对象表。列顺序为 `commit-attempts / stages / observation-boundaries / changed / readers`，文件均位于 X 对应 job/lane。

| job/lane | SHA256SUMS 行号 |
| --- | --- |
| write/recording | 1468 / 1476 / 1470 / 1467 / 1472 |
| write/default | 1252 / 1260 / 1254 / 1251 / 1256 |
| readback/recording | 463 / 471 / 465 / 462 / 467 |
| readback/default | 247 / 255 / 249 / 246 / 251 |
| rename_absent/recording | 895 / 903 / 897 / 894 / 899 |
| rename_absent/default | 679 / 687 / 681 / 678 / 683 |
| rename_done/recording | 957 / 966 / 960 / 956 / 962 |
| rename_done/default | 926 / 935 / 929 / 925 / 931 |

例如 write/recording 的 `stages.json` SHA 为 `03abbf13e8939a8d15b2bf6f65f9f176e77a58ab57ca2d590774254173f2564d`，commit-attempts 为 `49f099aacc2f32371f2f99e179fe1888444957eaed37c9bf79d3fc64fef2d9d5`，observation-boundaries 为 `19d296e347b65b95b10f42515313594679ae73b9217270adfd82560b90ad9250`。四 job 的 observer/trace 索引分别为1270/1480、265/475、697/907、944/969。

## C. 旧证据、产品保护与限制

**C1 已验证：原 BLOCKED 没有被本轮绿色结果覆盖。** 原根 `P/docs/verification/evidence/ft08/run-20261020T074254Z-v021` 的 SHA256SUMS 重数49，成员全部存在且相符，索引 SHA `4d80e35863477540a325dad658431d953b68deba2529e848f3003d2022cf102c`；49成员＋索引共50文件与 `26000546` Git 原字节全等。与 `E/original-evidence-integrity-before.json` 中原索引指纹一致。

`prior-blocked/provenance.json.copies` 的16份副本全部与源原件同字节、同SHA。原 STOP 仍是 compile-only hard gate failure；原 final 仍为 BLOCKED、compile FAIL; STOP、business_checks=0、四job八lane NOT RUN。原stderr仍有 `snap() -> Dictionary` 与父 `snap() -> String` 冲突。即便原 compile_exit=0，错误文本仍使旧 guard 失败；R1未把它改成PASS。

**C2 已验证：产品与旧测试零改动。** 从锚 `git archive` 直接读取并与现场逐字比较1506个产品/内容/资源/配置文件（src/content/assets及project.godot/formal_main.tscn/export_presets.cfg），差异0；与 closeout 的1506项路径/hash也一致。锚中 **124个 tests 文件** 逐字未改，包含旧driver、RecordingSession和父runner。五 JSON、公共DTO与保存实现位于上述集合内；未只凭作者 `product_changed=false` 下结论。

| 原源码 | SHA256 |
| --- | --- |
| `src/formal/session/session.gd` | `d9f24496ab8aabde683fb4b4af38e605d516ed00752aa021c5d67f783001c242` |
| `src/formal/save/world_store.gd` | `c1ac80432d58878428c1201f6ce38e432e02946cbe87b0bc0a556dc6f9b2e0eb` |
| `src/formal/session/observations.gd` | `f3a69f6b3e82762898e5d9906a715ab791cfc658105c8682822dfb938c959d46` |

**C3 已验证：本轮索引完整、保护档与日志相互一致。** E的1517个SHA成员全部匹配，无重名、缺失或未索引普通文件（排除索引自身）。原guard和实际引擎文件重新hash，分别为 `9c969b4d8b3f172983a495453d1e9e3cdc33f19b23e3844b706996b083d09330`、`c7cccbf8fb143e34e02fd6521e09be2c2b974f0d5db080b19071c9c570718ccf`。版本4.7.2.stable.official.ed1daf0bf来自原stdout/日志，未启动引擎查询。

亲读 guard `docs/ft02/ft02_launch_guard.py:36–45,114–163`：保护真实与隔离默认根、规范化目录、log目标检查前后各一次、guard拥有日志和verification参数。亲读 X/game-sandbox.sb（SHA `0ba30913cfc340d1e24e523e80e734d52f06754d74e5dda4acb34b5e7c8f418b`）及driver L130–167：HOME读写边界、只允许本run与引擎App所需路径、保护源和inputs；canary正控退出0，before/after hash相同。`home-canary.json` SHA `4744aa595a1ab9642b271798d4af58303a69c0e8569a39e8c6efd2d210adfebd`。本会话未重演canary。

五份 `argv.json.actual_argv` 均为原 sandbox-exec→实际Godot→headless／固定snapshot／V021 runner；HOME均为X/home。每次 `launch-result` 的 exit0、pid_ended=true、aborted=null、stderr空，stdout与godot.log一致。compile一次3.425s、业务0；四job依序9.779/6.087/3.939/3.132s。11份mutex记录（prepare及五次launch前后）全部games=[]；五次前后默认目录/OS watch metadata与prepare基线完整相等。本会话只读归档metadata，不读取真实默认档内容；“历史未读默认内容”由固定启动路径、保护配置和执行记录合证，不外推成内核级零IO证明。

四份 locks-after 均released=true。当前对X和固定snapshot只读查找writer.lock均无；归档五PID已结束，另以普通用户只读 `ps -p 56978,64146,64726,65009,65102 -o pid=,comm=` 得exit1/空输出（均无匹配）。首次本会话沙箱内ps被拒，按工具权限流程获准后重查；没有将拒绝当“无进程”，没有启动／终止任何用户进程或删除锁。

**C4 已验证：异常原样保留，报告限界与原件一致。** `source-preparation-environment-failure.json`（SHA `4e99433d4790f512602fa23ca7a42a08d472cae713ab0bb06b071eb1e940d8a0`）保留引擎前git write-tree exit128，记录普通用户宿主重试，不混入compile/business FAIL。`archive-whitespace-check.json`（SHA `be64402b768752ebccd5e6063dddef2e6cabbd10faf15596f85329064b3b3252`）保留exit2及完整路径：原引擎日志EOF空行、STANDARD硬换行空格、fix.diff上下文前缀；不是产品源码或断言失败。本会话未为了使diff-check好看而改原件。

R1报告/交接的数字、source/HEAD区分、半写/R/N/D分类、readonly/零gap边界、旧FAIL和未做项与原件相符。`partial.json.failed=false`且snapshot等于S8（除stage标签），固定文件名不表示本轮未完成。`commands.json`记录prepare/check/jobs各一次，与五次launch和独立目录相容；它是归档证据，不冒充本会话亲历该历史执行。

**推断／待验证：**固定源码和归档证据支持所述逻辑故障路径；无本会话动态复跑。真实性能/8ms/p95/内存、直接syscall/内核IO、全OS、真实权限/满盘/崩溃仍待相应任务验证。未用当前保护成功替代那些未覆盖事项。

## D. 结果元数据 P3 的独立判断

**D1 已验证：题述准确。** 四份 `X/<job>/result.json` 的 `$.runner` 都为 `tests/formal/ft07_ui_runner.gd`，`$.input` 都为“synthetic InputEvent via SubViewport.push_input; injected clock for the 350 ms hold; pinned session clocks (not real mouse, R-18)”。原来源是未改的 `tests/formal/ft07_ui_runner.gd:153–155`；V021 L292继承原 `_finish`，stdout也继承其L168的FT07_UI前缀。

实际执行入口由四份 `argv.json.actual_argv/guard_argv` 的 `--script tests/formal/ft08_v021_runner.gd`、固定source hash、`results[].id` 的V021/job/lane、完整S0–S8原件共同确定。四job的nav-key-events/nav-request-baselines/request-calibrations均空；V021业务驱动是测试直接调用原Session frame/submit/retry和固定双钟，不能因模板文字称为执行了FT07拖拽/350ms hold或真实鼠标。

**D2 推断／分级：P3，非阻塞。** 这两个描述字段会误导只读result标题的消费者，但未用于计算49k断言、故障次数、源码绑定或放宽启动门；实际入口与原件链无歧义，未损害本任务必要判据。确认1项，不能因字段两处或四文件重复计为多个问题。

| ID／级别 | 影响与最小处理 |
| --- | --- |
| IR-V021-R1-META-01／P3 | 本报告作为补记：FT07文字是继承模板，真实入口／输入方式按上文证据解释。保留旧result及旧父runner原字节；如未来复用结果摘要，另在新任务/新run明确真实runner与input，不要求为本轮重跑、不改业务期望或现有封存件。 |

P1＝0、P2＝0，故无阻塞返修点。P3＝1为已提示问题的独立确认；本会话未新增另一问题，也不关闭其后续文档管理状态。

## 与 PM 首验的一致／分歧

独立 A–D 与结论落盘时，本文件阶段性 SHA256 为 `df8b9333d4025cfa38dae1421ba4594552c223d428d895cbeddcafa2273024bd`；随后才首次读取 PM 首验全文。该阶段性指纹用于标记阅读顺序，不是最终交付指纹，不另建第二份产物。

最后对照的 PM 文件为 `R/research/2026-10-20-FT08-v021-r1-review.md`，28,127B，现场 SHA256 **`9e313a27f642128f2eaa46a3d8b067010dff094214c9f2b9e4d4583940fc434d`**。没有因 PM 结论调整先前独立分级。

| 对照点 | 与 PM 一致／分歧 |
| --- | --- |
| 结论与范围（PM L7–11） | 一致：仅本次改名与固定运行证据通过；不是V021/Stage D/FT-08/M2通过，仍待统筹终验 |
| P1/P2/P3（PM L17–21） | 一致：0/0/1。本文 IR-V021-R1-META-01 与 PM 的 V021-R1-PM-01 是同一问题；不能叠加成2项。来源、影响与最小文档补记方式均一致 |
| 修复与源投影（PM L55–66、163–172） | 一致：8处改名、同一patch、原driver严格门不变；任务HEAD保留BLOCKED历史，549aeae仅为固定执行源 |
| 计数与业务边界（PM L70–149） | 一致：48914/0、74/66/8、128步、自然T16/ckpt1、冻结与一次接纳、四取点、旧读者、零credit不清n16及原最终门 |
| 产品／旧证据／保护（PM L153–211） | 一致：1506产品与旧tests不变、旧49成员和16副本保留、R1索引1517、guard/engine/HOME、metadata与清理证据满足本次边界 |
| 验证方法范围 | 非结论分歧：PM L168另记pack内存解包，L193另记651缓存绑定逐项核对，L209另记重获归档diff-check输出；本会话只核pack完整SHA/原commit对象、源码archive/snapshot及归档异常原件，**不把PM这些额外操作算成本人已执行**。本文对1174条保存副本记录独立核bytes/hash/payload/decoded_world，并额外比较全部stage键（含hash）；与PM的74目标封套重建是互补的读取方法 |

**实质结论分歧：无。** 本次没有增加P1/P2，没有借PM报告替代自己的源码或原件判断，也没有将本次同系列新会话复核冒称已完成特定其他模型的复核。

## 仍开放项与交付边界

本报告只给出非执行者源码／原件复核结论，**统筹终验仍待其独立记录；项目适用的跨模型／其他验收门不因本报告取消**；未操作任务关闭或阶段迁移。READ仍INCOMPLETE，既有IR-READ-01/P2、r9 NOT RUN、旧FAIL和C/U/内核/直接syscall发布前风险原样保留；本次新增问题计数不重复计入它们。

D3b/D4、FT-08全量、Stage D、FT-06/FT-10、M2、Windows/native/真人、真实OS故障和性能/内存预算不在本轮通过范围。本报告不授权或承接后续任务，不派工，不合并、不发布。

产品结果：本限定子配方的固定源、8 lane原件、计数和保护链得到独立回核。协作结果：先独立形成结论、后比对PM；旧失败与投影源身份保留，审查者未补做关键实现。完成通知无需用户重复确认既定范围。

证据强度总括：**已验证**为本会话亲读固定源码、重新计算字节／SHA／计数及归档原件之间的关系；**推断**为该固定运行所支持的路径与隔离结论；**假设**没有被用来填补硬判据；**待验证**为上述未覆盖环境／预算及后续验收。历史运行不是本会话重演。

唯一新增产物绝对路径：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-20-FT08-v021-r1-independent-review.md`。无commit/PR。已完成本报告及PM对照；最终只核文档与保护对象未变后停止，不接其他任务。
