# FT-05 S1＋S2 / FT-07 双收尾（2026-10-19，执行交review）

开发-Codex（临时执行者），登记 `GPT-6.1-Sol xhigh` / `term_0facade5-de10-4e10-928c-00c1d2e35a05`；运行时未暴露独立档位核实字段。Claude鉴权`auth_unavailable`后按统筹恢复完整执行链，停止点已取消。交付状态为 **review，等待未参与实现者验收**。

## 当前交付

| 工作 | 状态与固定证据 |
|---|---|
| #131接棒及完成 | 93cf6985原样提交Claude64行WIP；5b1ed926接通job矩阵/真实墙钟/online/fps，140/0。源5b1ed926，证据`run-20261019T062000Z-v09-resume`，e61a42dc/2ed545f8归档 |
| S2-a+ / S2-b | a1630509实现；只做共享前缀和同assess严格类，不做S2-c/预测改造。固定验证源89fc78c8，模型19,951/0已在4194d26a归档；受影响回归全部通过，成本前合计57,577/0 |
| S2-r2失败收口 | 78e89597保存解析/夹具错误两次失败与保护证据；后续修正重新固定源验证通过。不是产品失败。R2巨大原日志精确gzip及原始hash入库，原始大文件留本地 |
| FT07 S10 / 批D | 7b50fcd5归档固定新包/启动/成员/几何/隔离final和首次NOT RUN；dbbba8c2归档随后三轮原生自动。批D此前507c0626，本轮210/0，不重做资源接入 |
| 回归/成本归档检查点 | 0cca6310归档全部受影响回归37,626/0及前8场重复成本；不是完整成本/真实泵通过声明 |
| 完整主测/补交 | dd5e13b1归档十场20冷主测131/0及首查检查点；9b37e8b0补S10自包含README/UID边界，原N索引38项。历史fixed-input、原始运行和包未改 |
| 原生与人工 | 首次准备NOT RUN保留。用户11:08开始后新目录三轮原生自动（CGEvent）；最后e01前8步通过，第9步中途F2/期望F7而停，最终取消/F7原位正确。原始整体NOT PASS、e01后续/e02/e01s与真人未验。PM/统筹定候选P3驱动期望问题；不改产品、不重跑native |
| 重复成本/收敛 | 10主测＋20额外首查＋6真实墙钟泵全部完成，288检查/0失败；S2-r3共59标签57,865/0。六泵均完成连续ONLINE 3s且退出ready，pending=0，保护final PASS。冷查最大31,273.394ms，P-5/KL-05-01/M2门禁保留 |

报告：[S1＋S2](FT05-IR02-S1S2.md)、[FT07主报告](FT-07.md)、[S10补充](FT07-S10.md)、[人工核对表](evidence/ft07/run-20261019T080000Z-s10/HUMAN-REVIEW.md)。

## 关键合同与边界

- FT07 v0.2采用已补记：研究根`decisions/2026-10-19-ft07-kickoff-v02-adoption.md`，固定b697872 / SHA256 `3f2fed99edb45a1e23ec7140fe207014b5b20587eedadbd5f0a33f3adb47647b`；采用与实现验收分开。
- S2证明接受源为研究根`research/2026-10-19-FT05-S2-proofs-review.md`，证明稿SHA256 `db441fc25d3ef39ac09c6cdc71f954a8595a7d68b80134a355b7d45e0e3d5e7f`。原同步算法块逐字节未变；无缓存/无剪枝参考未变。
- P-5卡住tick<1s包括冷查；4/15/33ms仍分别按原候选记录。保留1440窗口/价格/候选顺序/判定，不为过门禁缩场地、删候选或改规则；性能未通过须另案评审。
- 原生自动（CGEvent）、SubViewport合成输入、真人鼠标/键盘分别列证；S10部分运行/整体NOT PASS及真人未验单列，不用成本结果抵销。

## 固定包与保护

内部固定包源`4194d26addd992b2d33c9d0334f4bb637476c109`，ZIP SHA256 `2e3a9ddfddfcf531746bccba33e7c18e863e776dba3dcc295db32763bcd490f4`，PCK `6a708c1ba18ccf9ef70d59b3a84e8557233962d5670831ab0ed85ab3b9585930`，位于`builds/formal-f1/<源>/macos/`。导出原NOT PASS因唯一新增未跟踪UID而触发严格状态比较；补核确认跟踪产品、快照、默认根与ZIP身份一致，原失败保留，未重导出。包final与native保护final均PASS。

每个引擎前后查Godot/Energy/EF-P5-TEST，一引擎串行；HOME身份不替换，游戏用sandbox访问隔离和真实默认根deny-write；默认档只核元数据。S2 final 59外层结果全PASS、输入／默认根／监视路径一致、canary拒读写、零游戏。三轮native各自保护final PASS，不冒称用例通过。只改F1工作树；历史uid/source/cache/scratch及R2原始大日志保留未跟踪，不混入产品提交。

优先切native时旧`real-c-30`退出未知，不计通过；原部分结果／argv／日志与hash留存，`cost-resume-map.json`明确由新标签`real-c-30-resume1`替代。native结束后才续c/d/replica，不丢已完成标签、不覆盖失败，不并跑游戏。

## 证据入口（相对F1根）

- `docs/verification/evidence/ft05/run-20261019T062000Z-v09-resume/`：S1基线与#131；summary/SHA256SUMS已提交。
- `docs/verification/evidence/ft05/run-20261019T073000Z-s2/`、`run-20261019T002500Z-s2-r2/`：基建失败与保护/压缩原证据。
- `docs/verification/evidence/ft05/run-20261019T004500Z-s2-r3/`：S2模型/原P(X)/独立参考、错误文本回退、热入口后续tick、S1/Session/FT05/FT07/批D回归、重复成本/真实墙钟泵。
- `docs/verification/evidence/ft07/run-20261019T080000Z-s10-package/`：导出/补核/成员/启动/F02/final。
- `docs/verification/evidence/ft07/run-20261019T080000Z-s10/`：几何80/0、权限只读检查、52次空闲记录、NOT RUN、final与人工表。
- `docs/verification/evidence/ft07/run-20261019T031345Z-s10-native/`、`run-20261019T032136Z-s10-native-retry/`、`run-20261019T032721Z-s10-native-final/`：同包三次原生自动，分别69／78／120项SHA索引。最后run有原始步骤第9行精确副本、连续路径／HID／前台、22张原窗截图与候选结构化记录；不混入真人证据。
- `docs/handoff/FT05-FT07-Codex-resume-20261019.md`：交接来源、版本与运行陷阱。以git实际和各argv固定source/driver/engine/profile hash复核。

## 验收与未验承接

1. 统筹派未参与实现者核S2类键/回退/原参考等价、Session原子发布/重试重开及实际性能成本；当前执行者不作独立验收。
2. 本周期native已按授权最后一次失败即停。PM候选分析与统筹采用回执已追加S10报告：未来驱动此固定路径应预期F2／出界前最后预览锚，不能把F7原设备位置作通用冻结锚；不全局替换其它路径。后续驱动修订／定点验证待统筹派工，本轮不实施。真人抖动、人工K09b、UI150%和Windows待人工或FT11。
3. FT07旧S1–S9未验分支、F06布局确认长帧、ft03ui既有文案断言、FT06/FT08后续范围按主报告承接，不能由本轮保护/模型PASS消项。
4. 完成PM/独立/统筹验收链后再由统筹更新关闭状态。当前不宣布M2 Ready。

## 整合影响与旧证据复用

S2证据根`integration-audit.json`按固定git blob核对：相对接棒f3c43e26，只改`operating_step.gd`并新增`repair_probe_job.gd`；Session/formal_main/field_view/selection_panel/map_input/layout_dialog/art_b04/layout/blueprint_store/world_store共10文件相同。S2验证源89fc78c8→包源4194d26a→交付工作树产品差异为零，未跟踪UID另行披露，不把未跟踪材料称产品源码提交。

| 影响面 | 本轮实际证据 / 复用理由 |
|---|---|
| S2物理探测/类缓存 | guards、V05、十场V09逐成员原P(X)/无memo/独立参考，三预算；fallback和hot-next-tick补证，合计19,951/0，**15个模型标签** |
| Session私有作业/边界/排队/重试重开 | reg-s1job、reg-s1sess、reg-ft05、reg-ft04s、reg-ft07s；既有S1全链和UI固定证据保留，调度/布局/存储代码相同 |
| 进度/布局/输入 | reg-ft07ui 469/0与新包geo2 80/0；S2快路径内部阶段映射回已有probe进度。UI合成不抵原生；最后CGEvent e01部分证据／整体NOT PASS，后两组和人工未验 |
| 状态/美术 | reg-b04 210/0；批D507c0626及`docs/verification/evidence/ft09/run-20261018T042954Z-artD/`前后截图按原固定版本复用；本轮不重复制作/接入 |
| 包与保护 | 含S1/S2/FT07/批D的同一4194d26a新包，成员/启动/F02/final；未用97161ed旧S9包冒充整合新包 |

## 保留项与责任节点

| 项 | 当前事实 / 下一责任节点 |
|---|---|
| KL-05-01 / P-5 / M2 | c冷查20.60–27.45s，replica冷查最大31.273s；d/dusk真热最大340.901／264.995ms。全部成本／六泵已测不等于性能线通过；门禁保留，预测/S2-c另案由统筹派评审，不越权优化或放行 |
| 性能覆盖边界 | 固定六场夹具的观测max，不是任意混合场的最坏上界。最大规模G6/密集冷却回退未另做20/100压力矩阵，只有正确性差分；后续优化案仍需承接 |
| S10原生自动 | 首轮窗口等待／第二轮自身CGEvent误触HID属驱动基建问题；第三轮e01第9步原始NOT PASS保留，PM定offmap候选P3驱动期望问题，不新增M2产品阻塞。e01后续/e02/e01s未验；不再本周期重试，后续由统筹派工 |
| 真人/人工、Windows、UI150%、系统焦点/物理抖动 | 人工核对表全部结果栏空白；由统筹安排人工或FT11，当前不关闭V7；FT05 IR-04既有FT11归属不自动等于FT07 V7已获验收 |
| 批D接入范围 | 按PM最新索引核对：939对登记，446接入；focus181未接、lifecycle300未直接取用、disabled2、superseded10。不是939对全部可达/验收；来源见研究根research/2026-10-19-FT09-batchD-index-evidence-consistency.md |
| 批D交互/设置入口 | focus、紧凑级75–150%不可达、reduced_motion无用户入口等按批D/FT07报告保留，待统筹分派FT08/FT10/FT11相应项；运行分支测试不冒称玩家可达 |
| 批C35组合及候选mask | 仅五类r0/昼v005；15昼＋20夜回退v004，方案A/补全方案B按最新正式裁定承接，本轮未替用户批准。A/B地貌候选mask不替正式占格/费用合同 |
| FT07性能/故障/UI遗留 | 主报告§5全部保留：F06夹具应用长帧0.5–1.2s、replace_half异常样本、ft03ui既有文案断言、负载门槛、未测UI/提示/Tab/滚动/链接竞态等分别由统筹定级/派补证；不统统归KL-05-01 |
| 后续产品范围 | A03发奖归FT06，独立出售/运营看板等FT08，教学设置FT10；未实现项未因“双收尾”消失。Mac退出/Windows/睡眠/掉电持久性按既有FT11台账 |
| 导出副产物/本地材料 | 新repair_probe_job.gd.uid、历史UID/source/cache/scratch及约2.26GB R2原日志未跟踪保留；无清理动作。可重建快照用git archive固定源，缓存绑定见import-cache-binding.json，大包路径/hash已列 |

本次为执行交付通知，无需逐步确认；PM首验→独立复核→统筹终验按已有派工接续。产品目标/门禁、作者交替、失败保留与未验去向均落盘；当前仅能报告记录与保护执行结果，不能冒称整个协作试点或独立验收通过。

协作结果：Claude未提交半程先原样固化，再以固定源连续验证；启动等待、自身CGEvent误触HID、offmap期望混淆均保留原失败与有界授权差异，PM定点分析回执和执行自测分开记录。旧入口／UID索引缺口已补自包含说明，移机运行仍未验。六份SHA索引共1306项逐文件核对及派生计数一致性见[归档核对记录](FT05-FT07-archive-check-20261019.json)。这只证明本轮执行记录和保护的核对结果；人工／独立验收及整体协作方式有效性保持待验证。本次为完成通知，无需回复。
