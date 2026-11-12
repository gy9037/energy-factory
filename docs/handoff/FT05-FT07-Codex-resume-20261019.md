# 2026-10-19 Claude 会话退化后临时接手：执行检查点

开发-Codex（临时）已按统筹实际派工接收，一个主要执行者；Claude 当前不并行改本树。登记模型/session 沿角色记录 `GPT-6.1-Sol xhigh` / `term_0facade5-de10-4e10-928c-00c1d2e35a05`，运行时未暴露可独立核实档位。此为执行检查点，不是验收或双收尾交付；按最终口径持续执行，批次提交后不等待新指令。

## 固定断点

- 接入前 HEAD `f3c43e26da6acd6d7bd71f3bcb06b9d4bf4f9b25`，已跟踪改动只有 `tests/formal/ft05_v09_runner.gd`，64行新增/1行修改。先原样保留并提交 **93cf6985**，信息注明接棒自 Claude 未提交半程。
- **5b1ed926** 接通 #131 的 `--job matrix` 与 `--real/--online/--fps`：原固定时钟 pump 保留；真实时钟另有路径，记录后续 C0/last_report、发布边界、帧分布及同步模型对账。该固定版本运行于 `docs/verification/evidence/ft05/run-20261019T062000Z-v09-resume/`。目录名是运行标识，实际启动时间以各process/argv记录UTC为准。
- 只在 F1 改动；五 JSON / schema / rules / demo / 美术不改。历史未跟踪uid与运行材料不清理、不整批暂存。工作分支 `feature/formal-f1-foundation`，本会话不自验收、不合main。
- 批D实际已在 **507c0626** 完成提交，证据 `docs/verification/evidence/ft09/run-20261018T042954Z-artD/`；任务表仍列待续的事实差异交统筹以源码/证据更正，不重做资源接入。

## 当前连续队列

1. 完成 #131 固定S1基线矩阵和真实墙钟pump，留证后进入S2，不能将该测量混称S2成绩。
2. S2-a+及其上S2-b按已接受证明落地：局部六tick基线、共享前五tick、每候选/严格等价类尾tick；不改1440预测、不做S2-c。同步step/repair_probe和无缓存无剪枝参考原样保留。类键必须在S5建好之后创建；G6/任何冷却接触排除，GEN_COLS仅去expired_t，回退不memo，每个成员走自己的原P(X)。
3. S2各预算/逐成员/无缓存参考及故障生命周期验证；相应V09计数分原全世界candidate_ticks、baseline_ticks、tail_ticks、logical candidates、classes/class_hits/fallback，禁止继续用candidate_ticks/6冒充优化后q。性能门禁仍按决定，冷查不豁免；达不到如实保留KL-05-01，不越权改预测。
4. FT-07 S10执行收尾、批D证据核对、双收尾一次性交review。产品验收/独立复验由统筹另派，不由执行者宣布通过。

## 原生通道

读computer-use技能并按其当前CLI选择执行 `orca skills get computer-use --json`，实际错误：`Unable to determine Orca.app path from symlink: /usr/local/bin/orca`。不尝试其它Orca可执行文件，不冒称CUA通过。FT-07原有S10 CGEvent驱动/固定包/用例表/HID空闲保护已在 `run-20261018T113509Z-s10/`，尚须按该purpose-built路径核对控制台/TCC/输入条件，不能用SubViewport合成事件冒充V7。如确实无通道，保留具体不可解证据与承接请求，继续先完成其它已授权工作。

## 验证纪律

每次引擎前查所有Godot/Energy/EF-P5-TEST、每次结束清零；一个引擎串行，不能杀其它进程。固定git archive、真实App路径、显式verification-dir/log、真实默认根deny-write；本轮沿已使用sandbox的HOME访问隔离（身份变量不替换），自建canary读写拒绝、默认根只查元数据不读用户内容。每次结果绑定source/driver/engine/profile哈希；失败保留，常规可解驱动缺陷定点修正后新标签复跑，不覆盖失败。无外发消息/新权限/费用/合同扩展。

当前完成数字、提交和下一步以本文件后续追加及最终两份执行报告为准；尚未运行的S2代码只记草稿，不能以证明接受代替实现验证。

## 2026-10-19 继续执行检查点（取消停止点后）

统筹明确因Claude新会话`auth_unavailable`取消停止点，恢复完整队列；用户后续裁定S10先走原生自动（CGEvent），不得冒充真人/人工复核，HID空闲>=10s/未锁/无人操作，首个失败保留并转人工或FT11。最新采用记录为研究根`decisions/2026-10-19-ft07-kickoff-v02-adoption.md`，不再列“采用记录缺失”，也不以采用当实现验收。

- 当前提交HEAD **78e89597**（固化两次S2验证基建失败，69文件；大日志精确gzip+原始字节hash）。产品代码仍是a1630509的S2-a+/b；S2-r3完整固定测试源**89fc78c8**，88 HEAD-equal/651缓存绑定。
- #131基线已完成140/0并提交e61a42dc/2ed545f8；注意a的12s真实泵未收敛，不得称性能解决。
- S2-r3：guards101/0、V05 3546/0，十场V09全部逐成员/原P(X)/独立无剪枝参考/三预算×memo对照通过；另有post-main边界注入fallback196/0，原作业/优化作业完整报告、世界与原错误文本一致。
- replica原引擎退出0、1596/0；结束门禁误匹配统筹`opencode2-bin --prompt ... EF-P5-TEST`。修正仅验证脚本的已知agent可执行名排除，六条捕获/合成进程回放通过；保留原误报并用recover-postflight补核成功，未重跑引擎。原traceback行号因脚本后续编辑可能对不上，须按argv中的wrapper SHA和drivers/versions副本读。
- 在途：`s2_run.py tail`，d/dusk精确热入口与下一tick补充、S1 job/Session取消重开、FT05/FT04/FT07/批D受影响回归。成本已备每场20独立冷、d/dusk各100真热，其余场2普通重复（无肯定入口，不冒称热）；每场3新进程首查、3因果miss、6真实时钟FPS泵。未跑前不报成本通过。
- S10当前包导出脚本在`docs/verification/evidence/ft07/run-20261019T080000Z-s10-package/drivers/package_run.py`，零overlay，沿S9隔离/守卫/成员核对；尚未prepare/export。native目录同级`run-20261019T080000Z-s10`，SOURCE从包manifest固定读取。native_all.py自动串行geo2→e01/e02/e01s，保护中止/首个失败即停、只清理验证自有PID，final核保护；未实际发输入。两个TCC preflight为true。当前输入源系统拼音，只读记录，不改用户设置；按实际行为判读。
- 不要将旧S9包97161ed当作当前S1+S2包。导出要求HEAD==prepare源，先不要在prepare与export之间提交。源产品路径必须干净；报告/证据之外的历史uid、source缓存和scratch保留未跟踪，不整批暂存。R2未压缩异常原始日志约2.26GB仍在本地；已入库压缩文件约15MB。
- 待完成：tail→S10固定包/原生自动/final→S2完整成本及final（全过程一引擎）→更新FT07、S1S2与双收尾报告/人工核对表、SHA索引、显式路径提交→一次性交review。独立验收/终验后再关闭；P-5冷查目标不豁免，未放行S2-c/1440预测改造，不越权解决。

## S10本轮处置与继续（2026-10-19 02:00 UTC后）

- S2模型证据已提交**4194d26a**（model19,951/0），全部受影响回归随后通过，成本前总计**57,577/0**，源仍89fc78c8。
- 内部S10包源4194d26a，ZIP2e3a9ddf…490f4、PCK6a708c1b…85930。导出初结果NOT PASS仅因新增未跟踪repair_probe_job.gd.uid；唯一差异补核PASS，原结果保留，未重导出。manifest/启动/F02/package final均PASS。
- S10 geo2 80/0；30s空闲观察52次，屏幕未锁，HID最大7.2262s<10，e01未生成seed/未开原生窗口/未投输入，e02/e01s随即NOT RUN。native final保护PASS。
- 统筹最新：用户“稍等，处理好后告知开始”。**native挂起，不自行重试**；用户开始后统筹另派，在新run目录补跑，保持10s空闲/未锁/不抢前台。S2重复成本和双收尾继续，不等待native。
- 当前`run-20261019T004500Z-s2-r3/drivers/s2_run.py costs`串行运行；原生无在途游戏。S10报告docs/verification/FT07-S10.md及人工表均已写明NOT RUN，不把几何/保护通过当输入通过。

## 最终执行交付（2026-10-19；覆盖上列“在途／等待首次开始”状态）

本段为最新事实；上文保留检查点时间边界。当前执行链已交 **review**，未自验收／关任务／合main／推送。Claude不可用期间临时切换有统筹明确授权，登记模型/session同本文件首段。没有新增范围决策，本次为完成通知，无需回复；后续由统筹派未参与实现者验收。

### Git与实现

- 分支`feature/formal-f1-foundation`；接棒起点f3c43e26，93cf6985原样保存Claude WIP，5b1ed926完成#131；a1630509／0fc36a5e为S2实现／边界澄清，89fa9cc3／89fc78c8修验证runner。最终S2验证固定源 **89fc78c8a9affcb9878c2b0135e990e57bd15081**。
- 4194d26a固化模型19,951/0并作为内部固定包源；7b50fcd5包／首次准备，0cca6310／dd5e13b1回归／成本归档检查点，9b37e8b0补S10入口／UID边界，**dbbba8c2**归档三轮native原证据。最终成本、报告和本备忘随本次交付提交，交付commit以git log及回报为准；上述运行源不会改为报告HEAD。
- 产品仅相对接棒修改`operating_step.gd`并新增`repair_probe_job.gd`。共享Session／布局／输入／存储／批D十文件blob与接棒相同；验证源→包源→交付产品差异零，`integration-audit.json`可核。**无未提交产品WIP**。
- 历史未跟踪UID/source/cache/scratch以及R2原始异常日志保留，不清理、不暂存。R2约2.26GB原日志禁止再整体读取／解析；精确gzip及hash已在78e89597归档。最终显式证据清单排除私有提示词、保存数据和缓存。

### 最终验证与native处置

- #131／S1：140/0；a场旧12s泵未收敛，只作S1基线。S2-r3：**59完成标签／57,865检查／0失败**（模型15／回归8／主成本10／额外首查20／真实泵6）；final保护PASS，默认根／监视路径／固定输入一致、canary拒读写、零游戏。
- 主测200cold、10warm、d/dusk各100真肯定入口命中，其它场各2普通重复；每场3miss标签的dense/solar第三条实际无变更，另20新进程首查。replica cold最大 **31,273.394ms**；c/d/dusk/replica均超过1s，**P-5／KL-05-01／M2性能门禁保留**。新进程前参考可能预热Econ；G6/密集冷却最大规模完整压力矩阵仍未测，不冒称全域最坏上界。
- 六真实泵全部ready、ONLINE 3s段完成，无cap／in-flight；最大process帧24.32–282.33ms，包含commit／保存另列。切native时旧c无外层结果、exit未知；部分文件hash留存，新`real-c-30-resume1`替代。其余已完成标签保留，无并跑。
- 用户11:08“你可以使用了”后用同包三新目录原生自动（CGEvent）：031345Z窗口等待0步骤失败；032136Z窗口等待已修、quick250.5ms后自身HID误判而停；032721Z最后一次仅修HID后检，e01前8步通过，第9步offmap中途F2／硬编码F7期望不符而停，最终取消设备F7原位正确。三轮均保护final PASS，原始用例NOT PASS不改；e01后续/e02/e01s未运行，人工34记录栏全空。
- PM只读分析`research/2026-10-19-FT07-native-offmap-preview-analysis.md`及统筹采用：**P3／低驱动期望／用例表述问题**。该连续路线出界前最后预览锚F2，原设备位置F7；未来此路径应预期F2，其他路径依实际最后预览锚，不能全局替换。已追加FT07-S10.md回执；不改产品／驱动、不重跑native，不新增该候选的M2产品阻塞。

### 下一步、未决与关键陷阱

1. 统筹派非主要执行者复核S2类键／回退／原P(X)与独立参考／Session原子发布；性能未过与正确性通过分列。不自行做S2-c或1440预测改造、不豁免冷查。
2. S10后续驱动修订／新run／人工或FT11待统筹派工，本周期停止native；原生自动不能写真人，人工核对表不由自动步骤代填。启动前始终10s空闲／未锁／不抢前台，不能按旧97161ed包或旧坐标启动。
3. FT07采用记录已存在：研究根`decisions/2026-10-19-ft07-kickoff-v02-adoption.md`；采用不是实现验收。批D507c0626已完成，210/0复用，不重复接入；939登记仅446接入，focus181等不可达／未用范围保留。批C35组合v004回退、v005仅五类r0昼、A/B用户裁定待定不越权补美术。
4. FT07主报告§5全部遗留、F06长帧、ft03ui既有199/1文案断言、UI150／Windows／睡眠退出／实体抖动等未验，以及FT06／FT08／FT10／FT11承接见双收尾责任表，不能用本轮断言总数关闭。
5. 隔离保持HOME身份不变／真实默认根deny-write／仅元数据；真实App路径、argv和日志目录canonical核对。不要再读R2巨大日志；不要整批git add；每个exec会话应等退出再暂存／提交，避免曾发生的空暂存竞态。

### 最终证据入口（相对F1）

- `docs/verification/FT05-IR02-S1S2.md`、`FT-07.md`、`FT07-S10.md`、`FT05-FT07-dual-closeout-20261019.md`：合同边界、结果、版本、P3回执和完整未验台账。
- `docs/verification/evidence/ft05/run-20261019T062000Z-v09-resume/`：#131/S1。
- `docs/verification/evidence/ft05/run-20261019T004500Z-s2-r3/`：summary／results-table／cost-tables／final-integrity／driver-version-index／integration-audit／pause-for-native／cost-resume-map／interrupted-cost-evidence／SHA256SUMS；9个wrapper版本，59完成＋1中断argv均绑定。
- `docs/verification/evidence/ft07/run-20261019T080000Z-s10-package/`：新包manifest、启动／F02／保护；ZIP SHA256 `2e3a9ddfddfcf531746bccba33e7c18e863e776dba3dcc295db32763bcd490f4`，源4194d26a。
- `docs/verification/evidence/ft07/run-20261019T080000Z-s10/`：首次NOT RUN、self-contained README、UID-BOUNDARY.json、HUMAN-REVIEW.md。
- `docs/verification/evidence/ft07/run-20261019T031345Z-s10-native/`、`run-20261019T032136Z-s10-native-retry/`、`run-20261019T032721Z-s10-native-final/`：69／78／120项校验索引，最后根原第9行副本／候选记录／两张关键PNG，原steps不改。

提交空白检查边界：旧中断`real-c-30-stdout.txt`原始字节末尾有空行，`git diff --cached --check`仅对此告警。为保留暂停时固定的原始hash不修日志；排除此单一原始证据后的提交空白检查通过，代码／报告无该告警。
