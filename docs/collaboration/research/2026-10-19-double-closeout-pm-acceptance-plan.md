# 双收尾 PM 首验准备清单

日期：2026-10-19。角色：Codex PM；仅阅读与编写清单，不执行游戏、驱动、导入、导出或产品修改。**双收尾尚未交付；下列所有实现、证据及包验收项统一为“待交付后逐项核”，不预填通过。**

目标：接收 FT-07 S10／收尾＋FT-05 IR-02 S1/S2 修复包，并核批 D 接入及三者共存时的需求符合性、版本绑定、证据与保留项。不是重新验收整轮 P1–P4，也不据本清单宣布 M2 已就绪。

已重读 README、阶段卡、协作试点、决策地图、唯一 Idea、F1 任务与产品入口；其中阶段卡／PROJECT 的旧 P0–P4 快照不作为此次实时进度。当前依据为用户本轮指令、`tasks/F1-formal-playable.md`、实际交接及证据；已接收并应用试点规则。产品第一验与独立测试分开；本 PM 曾制作美术，不能将对批 D 的需求／交付核查冒称对自作资产的独立审查。

## 1. 路径与固定对象

绝对研究根 `R=/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`；产品根 `P=R/product/energy-factory-formal-f1`。下文 `E05=P/docs/verification/evidence/ft05`、`E07=P/docs/verification/evidence/ft07`、`E09=P/docs/verification/evidence/ft09`，不是需要执行的环境变量。`*` 表示该目录内同类实际文件；交付时须由最终索引逐文件解析，不能只留通配符。

本轮观察时间 2026-10-19 09:09（Asia/Shanghai）附近；活动分支 `feature/formal-f1-foundation`，观察 HEAD `89fc78c8a9affcb9878c2b0135e990e57bd15081`，已跟踪 diff 为空。执行仍在推进，**此 HEAD 不锁为最终交付版本**，未跟踪材料不清理、不暂存。

| 对象 | 当前可定位的版本／载体 | 本次首验固定方式与状态 |
| --- | --- | --- |
| 最终双收尾实现／报告／Mac 包 | **最终源提交、证据提交、新包路径与 SHA256 均待执行者交付** | 待交付后逐项核；分别登记实现 SHA、报告 SHA、包／PCK／成员清单及 source-overlay 关系，不拿活动 HEAD 代替交付 |
| FT-07 S1a–S9 历史输入 | 产品源 `97161edb7466d5d44b2a657ccac3049fa0e157e9`；S9 提交 `0571db2fdda8d87ab1305a8b30d6994e9224e5a6`；报告 `P/docs/verification/FT-07.md` | 待交付后逐项核；当前报告只到 S9，原生 S10 与后来 S1/S2 不在其已完成范围 |
| S9 历史固定包／S10 准备包 | `P/builds/formal-f1/97161edb7466d5d44b2a657ccac3049fa0e157e9/macos/EnergyFactoryFormalF1-FT07.zip`；报告登记 ZIP SHA256 `0e7ed7b81acfd6367384075fef4b2de3ce36f2d6186a36a826b1f0ea0477ea6d`，PCK `254a2d33d6d631365da924ba82671f66397407c33b12c5996e26c4bd1a0ca9f3` | 待交付后逐项核；本轮未重算包，不作为含 S1/S2 的最终新包；复用旧证据须附影响分析与受影响补测 |
| FT-05 S1／#131 基线 | `5b1ed92680cbbe123dc946ac356367868144ee1e`；结果提交 `e61a42dc8038e95fe17e47ed2f8d3f739192c046`，补索引 `2ed545f844663f0647dbbe3100e27fd141c27be4`；`E05/run-20261019T062000Z-v09-resume/` | 待交付后逐项核；140/0 是执行者登记的 S1 有界增量，不是 S2 成绩或原 V09 全采样 |
| FT-05 S2 实现／证明 | 证明固定稿 `3b2538038f5399c177b1b4c6288e1dd4bd9a7a66`；实现起点 `a1630509`，后续测试修正至观察 HEAD；`E05/run-20261019T073000Z-s2/` | 待交付后逐项核；当前 `source-audit.json` 仅绑定 a1630509 静态审计，最终版本须重新绑定，不能将目录名或证明接受当运行完成 |
| FT-09 批 D | `507c06261266a223e8b94b266a432886e2b165d2`；`E09/run-20261018T042954Z-artD/` | 待交付后逐项核；资源接入已单独提交，双收尾中仍需核证据及后续 S7／S1／S2 兼容，不重复制作或接入 |

以上版本来自读取文档和 git 元信息，尚未做本轮包／运行证据独立复算。最终包若另命名，执行者填写真实绝对路径，不强制沿用旧名。

## 2. 判据与已闭合的采用依据

- **FT-07 v0.2 采用记录已闭合，不再列为补交项**：`R/decisions/2026-10-19-ft07-kickoff-v02-adoption.md`。采用固定 `b697872bdcd9b89981955093e31eabfc511ffed7`、文件 SHA256 `3f2fed99edb45a1e23ec7140fe207014b5b20587eedadbd5f0a33f3adb47647b`，生效范围为行为 §7.1、技术 §6–§8 及引用 §4–§5。补记解决 `FT-07.md` §7 跨批次第 1 项和 S7 第 16 项所指的**记录缺口**；采用不等于实现验收。报告可用追加说明消除旧“未采用”措辞，不回写旧运行证据。
- FT-07 实现判据：上述固定 `P/docs/FT-07-kickoff-checklist.md` §4–§12；FT-01 内容／行为、FT-02 原合同按采用记录限定覆盖，其余仍有效。FT-07 的 S2 报价步骤与 **FT-05 的 S2 优化**是两个编号体系。
- S1/S2：`R/decisions/2026-10-17-ft05-ir02-direction.md`、`P/docs/FT05-IR-02-disposition.md` §7、`R/research/2026-10-19-FT05-S2-proofs-review.md`。独立接受的是固定证明 SHA256 `db441fc25d3ef39ac09c6cdc71f954a8595a7d68b80134a355b7d45e0e3d5e7f` 的限定论证，不是实现或性能通过。
- 批 D：`R/research/2026-10-16-FT09-art-baseline-index.md` 及附件的最终取用、批准记录；`R/research/RI-P5-formal-art-draft/2026-10-16-ft09-b04-state-motion-v004/DISPLAY-STRATEGY.md`／`INTEGRATION.md`；结合已采用的 FT-07 焦点／拖动要求。原冻结合同、五 JSON、价格／占格不因本次核查改变。

## 3. 所有交付共用的核验项

**状态：每项均待交付后逐项核。**

| ID | 必核证据路径 | 判据 |
| --- | --- | --- |
| G01 交付身份 | `P/docs/verification/FT-07.md`、`P/docs/verification/FT05-IR02-S1S2.md` 的最终版；`P/docs/handoff/FT05-FT07-Codex-resume-20261019.md`＋最终交接／索引 | 从运行中检查点更新为 review 交付；源、报告、包、模型／session、完成／失败／未验、提交与复现关系逐项明确。Claude 与临时开发 Codex 的实际产出分开登记；未暴露档位不冒充独立核实 |
| G02 输入与包身份 | 各 run 的 `fixed-input.json`、`source-audit.json`（如有）、`SHA256SUMS`、`*-input-integrity.json`／`final-input-integrity.json`；S9 的 `package/{manifest.json,manifest-result.json,pck-members.json}`；最终新包对应清单待交 | 独立重算索引与关键载荷；源码快照／overlay／引擎／模板／驱动／sandbox hash 可追溯。最终包源码、PCK 成员与所称源一致；无默认档、凭据、测试夹具等误带；旧包旧证据不覆盖。包内编辑器 `--main-pack` 证据与真实 `.app` 启动分列 |
| G03 启动与结束保护 | 各 run 的 `drivers/launch_guard.py`、`*-argv.json`、`*-process-gate.json`、`isolation.json`、`game-sandbox.sb`、`home-canary.json`、默认根前后元数据／comparison、`final-integrity.json`、stdout／stderr／exit | 现有启动守卫生成 canonical `--verification-dir`／`--log-file`，不由调用者另拼；启动前、结束后互斥与清零；不杀他人实例。默认档只查元数据不读内容，canary 真拒绝、无写入副作用。续接按现行交接保留 HOME 身份并以 sandbox 隔离；历史配置如不同须如实披露，不涂改 |
| G04 可复核性与边界 | 各 run 的 README、驱动、result、argv／process、截图索引／时间戳／用例对应、失败目录及补跑标签 | 成功断言与原始输出一致，失败／中止不删；修正后另标签，运行中 result 不算完整。测试夹具不冒称玩家进度；SubViewport、无头、系统输入、人工与实窗截图分别标明。仅按改动／失败做定点补测，旧证据复用给出理由，不重跑整轮 P1–P4 |

## 4. FT-07 S1a–S10 首验逐项表

**状态：每项均待交付后逐项核。** 下列运行名均接在 `E07/`，目录内 README＋SHA256SUMS＋实际 result／驱动为基本入口。

| ID／范围 | 必核路径 | 判据 |
| --- | --- | --- |
| F07-01 A01–A05：退款／对应／报价／纯应用 | `run-20261017T122049Z-a01/`、`run-20261017T135009Z-a02a05/`、`run-20261017T144137Z-a03a04/`；`P/tests/formal/ft07_{model_runner.gd,a01_ref.py}` | 无溢出退款与净额按精确参考；允许合法极大净交易，不因中间值误拒；同场／多格／L/T 孔、确定对应与高等级／ID顺序正确。保留设备状态、新购 L0／连续 ID／field_rev 一次、A03 只置 pending。qk 精确遵从已采用补充：普通磨损不强迫再确认，结构／身份／等级／维修类别／风险等变化须确认；纯函数不改输入 |
| F07-02 B01–B04：图纸 | `run-20261017T195146Z-s4/`；`P/tests/formal/ft07_store_runner.gd`；最终 `reg-ft07b*` | 保存只图纸、载入不应用；信封／文件名／ID／版本／rules／大小／字段严格校验，32 逻辑 ID 与删除／另存／健康代回退正确。未购／缺科技可规划，不可应用；future／mismatch 只读。故障保持原件／提交成功点、链接拒绝及随机／高水位耗尽有证据；竞态证明不足只记边界 |
| F07-03 C01–C04：身份／收据／原子事务 | `run-20261017T162750Z-s3c/`、`run-20261018T070840Z-s8/`；`P/tests/formal/ft07_session_runner.gd`；最终 FT-05 队列交叉用例 | 按清单 §6 顺序：先可信世界／参数，再查历史 L，最后新交易 ready 门；重放只读、冲突拒绝。固定私有 Intent、同代世界＋日志一次提交；HALTED pending／retry 不重新报价或重复扣退；跨重启／32 笔窗口／新轮清 I 保留图纸等齐全。S1 作业中只排队同一身份，边界重校验，排队不是成功，retry 后即 RECOVERING 仍能查原收据 |
| F07-04 D01–D05：布局弹框与呈现 | `run-20261018T000559Z-s5/`、`run-20261018T024706Z-s6/`、`run-20261018T070840Z-s8/`；最终布局／S1 UI 证据 | 独立草稿、模态挡经营输入但不暗中暂停；差额／预期余额／风险／缺钱／再确认清晰。保存图纸和应用世界故障分开；pending 关闭不冒充取消，旧点击不能套新报价，非 ready 禁新交易。即时状态不依赖 t 变化；核最长金额／中文／滚动／焦点。1280×720、1920×1080，UI100/125/150 与可达地图75–150%按最窄／最大／边界抽样，说明未测组合 |
| F07-05 E01/E02 合成与 E03/V7 原生 | `run-20261018T061544Z-s7/`；`run-20261018T113509Z-s10/{README.md,HUMAN-REVIEW.md,fixed-input.json,geo2-result.json}` 及 `drivers/{s10_run.py,s10_seed.gd,s10_step.py,s10_native.swift}`；**最终原生／人工结果目录待交** | 350ms 与6逻辑px双门槛，两种先后、快速释放、锚偏移／旋转、非法回原位、失焦／地图外取消；格光标／整机选中／M与R／Tab／模态／平移滚轮不抢操作。真实按住时长取实际单调 OS 事件，不取计划时间；晚于门槛的截图不能证实“提前无预览”。UI 与地图缩放分开核：S10 geo2 已更正“UI125%必将地图6px变7.5px”的旧说法，需以实测坐标链为准，不回写 S7 原证据 |
| F07-06 F01–F04 与最终受影响回归 | `run-20261018T084124Z-s9/{README.md,fixed-input.json,SHA256SUMS,f04-tables.md,final-integrity.json}`，`package/`、`drivers/f04_tables.py`；最终新源对应 `reg-ft07*`、`reg-ft09b04*`、`reg-ft05*`、FT03/04/M1 受影响项 | S9 数字与原始结果一致且不混作最终整合新源通过；新修改用固定最终源补影响项。性能按首场及最大合法场、模型／保存／Session／UI分层、p50/最大及 I 大小报告；F06夹具开图与玩家可用范围分开。既有 ft03_ui 文案失败单列，不隐去也不冒称新逻辑缺陷；负载等待门槛、0.5–1.2s 应用帧等须说明处置／承接，不能用 KL-05-01 的另案覆盖所有性能问题 |

## 5. FT-05 IR-02 S1＋S2 修复包首验逐项表

**状态：每项均待交付后逐项核。** 必核报告为 `P/docs/verification/FT05-IR02-S1S2.md` 最终版；原 `P/docs/verification/FT-05.md` 已知限制及收口记录保留，不把本次修复与历史 FT-05 收口混称。

| ID | 必核路径 | 判据 |
| --- | --- | --- |
| S12-01 S1 世界快照／定序／失败 | `E05/run-20261018T142614Z-s1job/`；`P/tests/formal/ft05_s1_{job_runner,session_runner}.gd`；最终对应回归 | 作业期间已发布 world／last_step／报告／存储不半发布；极小／正常／极大三预算对保留同步入口逐 tick 世界＋报告等价。tick／validate／保存写读回改名失败、取消／shutdown／重试／不同 PID 重开各有明确结果；排队命令在新世界边界重新校验，队列满／丢弃／FIFO 不重复执行 |
| S12-02 S1 进度与命令 UI | `E05/run-20261018T160256Z-s1ui/`；最终 UI／FT-07 跨模块用例及截图 | “正在评估恢复”分探测／预测真实进度；已排队／执行成功／拒绝三者不同，布局固定身份与 pending 语义一致。作业完成／失败后提示不过期；进度仅显示，不推进模拟或提前发布，队列结果能按 ID 找回；文案自测不代替 PM 口径与目视 |
| S12-03 #131 V09 基线 | `E05/run-20261019T062000Z-v09-resume/{README.md,fixed-input.json,summary.json,SHA256SUMS,final-integrity.json}`、`matrix-job-*-result.json`、`real-*-result.json`、`drivers/resume_run.py` 及各子目录 `result.json` | 十类夹具、三预算及同步／无缓存无剪枝参考有映射；S1 的 cold/warm/hot/miss、plain-repeat 和真缓存命中分列。当前140/0有界样本不冒充20冷／100热／3新进程全采样；最终哪些可复用、哪些补测写清 |
| S12-04 S2 实现不越证明边界 | `P/docs/FT05-S2-proof-draft.md` 固定稿；`R/research/2026-10-19-FT05-S2-proofs-review.md`；`E05/run-20261019T073000Z-s2/{source-audit.json,fixed-input.json}`、`P/src/formal/model/operating_step.gd` 最终 diff | 同步原函数及无缓存无剪枝参考保持可追溯。S2-a+共享前五tick／候选尾tick；S2-b类键在S5后，同assess、同场／种／级／完整S5行，仅去expired_t；G6或任何冷却接触不得入类，回退不memo、每成员原P(X)仍核。无跨tick复用、无1440预测改造、无缩窗／少跑候选／改合同规避 |
| S12-05 S2 差分与反向必要性 | 同一 S2 run 的 `drivers/s2_run.py`、`guards-01-result.json`、实际新增差分／反向／生命周期 result 与索引（待交） | 原P(X)逐候选／逐成员、整步世界／报告／错误文本与同步／无memo／无缓存参考一致；覆盖全局金额／RP／时间／他场错误、已有维修、相位、G6余数、冷却整数阈值、dur<5整体回退、取消及memo不跨assess。静态 audit／证明、单个 guards 文件、解析失败补正均不代替完整实现矩阵 |
| S12-06 成本与真实追赶 | S2最终 V09、`Session.frame`／`_process` raw及统计；S1 `real-a-cap-result.json`、`real-dense-{30,60}-result.json` 作基线；最终真实时钟补测目录待交 | 基线／尾tick／全世界回退／预测／logical candidates／classes／hits分别计；优化后不可再用candidate_ticks/6冒充q。冷／热／miss／新进程、保存帧与非提交帧、主循环间隔与process调用分开；真实wall/mono、C0／last_report／累计欠账与已发布tick可对账，不用限FPS／注入时钟掩盖吞吐 |
| S12-07 KL-05-01／M2前门禁 | 方向决定、最终 FT-05/S1S2报告、最终固定包及性能原始结果 | 卡住tick **<1s收敛线**按正式决定审，冷查不豁免、预测成本不因未优化而剔除；真实追赶至ONLINE或保留不收敛证据。S1旧基线a在cap内未收敛已披露；是否被最终修复改善待核。若仍未达，据实保留KL-05-01并交统筹，不自行解除M2前S1＋S2门禁。4/15/33ms仍为候选，常态tick／保存优化另案 |

## 6. 批 D／双收尾整合核查

**状态：每项均待交付后逐项核。** `D=E09/run-20261018T042954Z-artD`。

| ID | 必核路径 | 判据 |
| --- | --- | --- |
| D01 白名单／来源／冻结保护 | `P/docs/formal-art/{README.md,b04_import.py,b04-import-record.json}`、`P/src/formal/ui/art_b04.gd`；`D/{fixed-input.json,SHA256SUMS,import-cache-binding.json,import-after-result.json}` | 原939对交付、446接入／493未接入的范围与产品表对得上；后续若变，逐项说明，不能锁死历史计数。源→产品副本／设置／非空纹理可核，冻结v004/v005不覆盖；显示批准与运行验收分开 |
| D02 状态／交互／动效语义 | `D/reg-ft09b04-result.json` 及子目录result／`P/tests/formal/ft09_b04_runner.gd`；最终同runner及FT-07输入回归 | 正常无标、一主异常＋其余数量／详情、场地暂停单横幅、自动维护为设置且用循环样式。储能上下方向仅S1/S2/S3、取真实净变化；维修随模型且完成前不满；风机停转条件／相位／减弱动态符合登记。视觉时钟／主题刷新不改经营t／模型；不能借接入改G1合同占格 |
| D03 图片与可用性 | `D/shots-after/{result.json,screens/,compare/}` 对 `shots-before/`；重点 `st-d075.png`、`st-d150.png`、`st-fhd-d075.png`、`st-n100.png`、`crowd-d075.png`、`fp-d100.png` 与最终S10实窗图 | 核昼夜／最小倍率／密集邻接、选中及悬停在高体块下是否仍可辨，状态角标不遮关键信息。SubViewport图只证明所示构图；真实窗口／输入需另证，不用驱动输出图冒充原生截图 |
| D04 S7及S1/S2之后的承接 | 批D README §8、最终 `field_view.gd`／`selection_panel.gd`／`formal_main.gd` 相关diff；最终回归与承接记录 | D早于S7的“focus181张待接”、紧凑级75–150%不可达、reduced_motion无用户入口等逐项交代现在状态／归属；不用休眠路径测试冒充玩家可达。最终队列进度／模态／焦点与状态层无互抢；35组合仍按A显式标明未齐，不称B已完成 |

## 7. 已知限制与本次判定边界

| 在案项 | 首验必须保留的口径（仍待交付后逐项核） |
| --- | --- |
| KL-05-01 | FT-05历史可按用户决定先收口；S1＋S2为另案修复，M2试玩前门禁仍在。低收入／付不起低价候选／数百设备触发规模下的可用性须看最终实测；断言全过、单帧让出均不自动消项 |
| S2-c与1440预测 | 尚未放行；同assess类缓存不外延到下一tick；预测不改但成本照计。若越界，需另立证明／审批，不能本清单放行 |
| 35组合方案A | `2c525a4`只给五类r0／昼v005，15昼＋20夜回退v004，**待统筹裁定**。PM补全建议见`R/research/2026-10-18-v005-completion-options-assessment.md`，建议不是A已批准或B已派工；记录可见混用限制，不能凭资源加载通过抹除 |
| S10原生通道 | 现存S10目录仅准备／几何／种子，不代表原生完成。交接记录的`/usr/local/bin/orca`解析Orca.app失败是通道阻塞，不记游戏失败。CGEvent若采用须列为系统注入并披露非真人抖动；控制台／TCC／HID条件及实际输入／截图／事件时间／关闭清零证据齐备才审相应范围；人工走独立记录表，不因工具result预设NOT PASS就伪改通过。无通道时交具体阻塞与承接请求，不能用SubViewport补成V7通过；归FT-11须具体批准记录，FT-05 IR-04转FT-11不自动覆盖FT-07 V7 |
| S9性能／覆盖边界 | F06为夹具、单机Mac、UI长帧、保存帧、未定位单样本、ft03_ui既有失败、硬链接代表例／TOCTOU边界与未测UI分支按最终差异处置，不把4ms候选当硬失败，也不全归无关。Windows／睡眠／发行／全硬件未因此通过 |
| 美术／后续产品范围 | 用户外观确认不等于候选mask／岛地成本／一格G1合同已落地；本轮不新增玩法／改数据。批D聚合／focus／设置入口保留项需承接，六场夜地貌不由35建筑组合自动补齐 |

## 8. 预计需执行者随双收尾补交

**以下是交付准备项，当前状态仍统一“待交付后逐项核”，不因预期而判返修。**

1. **最终固定交付卡**：FT-07与S1/S2各自实现／报告SHA、最终统一源关系、新Mac包绝对路径／ZIP和PCK完整哈希／成员表、模型与session、复现入口；若不另打包，必须说明旧包不含哪些变更及承接方式，不能称旧包为整合新包。
2. **两份执行报告定稿**：将`FT-07.md`从S1–S9、`FT05-IR02-S1S2.md`从运行中检查点更新；失败／中止／未验／遗留／承接逐项说明。采用记录已闭合，只需引用现有决定，**不要求再补采用审批**。
3. **S2最终实现验证**：最终源绑定的audit、差分／反向／三预算／故障生命周期矩阵、原始result和SHA索引、V09分项成本、真实追赶及未收敛边界；不能只交证明或当前静态audit。保留近期驱动解析／夹具失败及修正版本链。
4. **#131采样范围对照**：当前有界140/0与原V09完整计划的差别、最终选择的冷／热／miss／新PID复测范围与理由；不得补写未运行次数，也不机械重跑无影响旧矩阵。
5. **S10实际交付或阻塞卡**：固定包、真实输入分组结果／事件单调时间／截图／原生关闭记录／final，或确切通道错误＋未覆盖用例＋正式承接请求。重新核旧驱动的包／几何／hash，不直接对新包套旧坐标；150%及人工K09b等未测项按实际披露。
6. **最终整合影响表**：S1/S2、FT-07与批D共享Session／主界面／field_view的diff及回归映射；以最终固定源补受影响事务、队列、状态、输入／进度刷新项。独立出售／FT-08、A03发奖归FT-06等后续不混成当前完成。
7. **保留项处置／承接清单**：KL-05-01、A回退、S10、D的focus／密度／减弱动态入口、UI长帧、旧ft03_ui期望、未测UI／窗口分支、导出未跟踪副产物等给现状与责任节点。未授权项继续待裁，不擅清理或替用户批准。
8. **证据可回收性**：所有应交索引、日志、驱动与截图落盘可定位；本地大包／source快照／缓存与未提交材料另给绝对路径／hash／可重建方式，旧包旧证据留存；最终进程和默认根保护证据完整。

首验输出将按“需求符合性／证据充分性／范围与副作用／保留或定点补证”分别给结论；再交统筹安排独立测试，**不自行关闭、合并或对用户放行M2**。本轮产物只是本清单，无产品修改、游戏运行、commit／PR或任务状态变更；为准备完成通知，无需逐步确认。
