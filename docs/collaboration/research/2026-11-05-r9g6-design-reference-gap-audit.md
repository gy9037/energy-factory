# R9g6 设计参考缺口静态独立审计

**结论：44个PARTIAL不能都分派成设计补图。** 本审计固定 A3 `10:10:33+08` 快照：已看96/192，39 PASS、12 FAIL、44 PARTIAL、1 blocked；剩余96未看。44中30个无对应精确PNG，另14个已有精确PNG；24个结束状态条目还存在自然分支执行证据缺口，其中10个同时缺图。本报告不修改A3逐图判定，不判未看图通过或失败。

## 1. 身份与证据时间边界

本人 `/root/release_gate_audit`，实际thread `01a1a6c2-1b63-7810-80a4-d2f6fa780bb1`；自身rollout已核模型 `gpt-6-astra/high`。接受时间和参与关系见 [本人回执](2026-11-05-r9g6-design-reference-gap-audit-acceptance.json)。我曾审发布及字体材料，未参与产品、原设计或A3清单制作；此次只读静态审计，不是新的逐图视觉验收，也不称盲审。

派工时引用84图检查点；实际读取时原A3已推进至96图，因此保存当时 `main-192.json` 和 `visual-checkpoint.json` 字节快照，避免与继续推进的原文件混淆。快照及SHA在 [read-source.json](2026-11-05-r9g6-design-reference-gap-evidence/read-source.json)。固定产品来源 `9965ab3f0f3a61b4eb07b847989839e6e0b6dd6b`，没有用当前工作副本反推设计规范。

读源涵盖R/P规则、协作补充、任务、authoring索引、R3收入/结束状态设计源、R9d/d2/d3/d4/d5、严格A3计划与原raw；[来源hash清单](2026-11-05-r9g6-design-reference-gap-evidence/source-hashes.json)。未运行Godot、GUI或浏览器；未修改产品、原设计、A3证据、R9d8任务。R9d8仍是统筹prepared任务，本人未向原设计发送任务或记录其接受。

## 2. 已看44个PARTIAL的准确分账

| 组/索引 | A3数量与缺口 | 现有设计依据 | 最小后续责任 |
|---|---|---|---|
| A-INCOME-PENDING：13–17、19–23 | 10；无相应缩放/主题PNG，A3样式not-covered | authoring仅两尺寸100/day；HANDOFF:129收入语义；R9d3:59收入、:61–67昼夜共用UI主题；:84–88同消费者教程；R9d4:50收入行框、:62高缩放教程 | 原设计补10条件的版本化参考映射/匹配效果图；不能用A-01正常收入或A-05空场替代8设备待结算 |
| A-11：60–71 | 12；全部已有精确尺寸/主题PNG，语义分支not-covered | R9d4:182–192已规定真实结束原因、救助已/未使用、无记录及停止状态 | 原执行者交真实自然结束分支证据；原设计只核真实分支与既有语义对应，不需要重造12张相同尺寸图 |
| STATE-BANKRUPT：72–83 | 12；72/78已有精确PNG，其余10缺PNG；全部仍缺自然分支证明 | R9d4:184明确与A-11同结束状态壳，:186–192六组合和真实分支合同 | 设计交有限继承映射或补10张匹配参考；自然分支另由原执行者取证，不由设计图片关闭 |
| EXP-01：85–89、91–95 | 10；缺精确PNG，已有布局及语义条款 | R9d4:152–180六组合精确模态、金额/表格/动作、真实科技锁定；R9d2:31–54清除文案 | 原设计按已锁规格补对应参考，不重问布局方向或改变科技/金额；原A3继续复核 |

上表30个缺精确PNG＝pending10＋STATE10＋EXP01 10。另14个是A-11 12＋STATE两个100/day，不能再计为缺图。24个结束状态语义缺口＝A-11 12＋STATE12，与缺图集合有10个重叠，**不相加成54个不同条目**。

### 已有契约能复用到哪里

- **昼夜UI样式继承明确**：R9d3:61“昼夜共用UI主题”，R9d4 §4固定渐变/边框/字号。因此不需要另创夜间按钮配色。但地图/设备昼夜、背景状态与全部布局参考不能由“UI同主题”自动证明；禁止将day整图调暗冒充night。
- **STATE结束壳继承明确**：R9d4:184不是两套经济页面，后续:188–192覆盖真实语义。它晚于A3计划的旧表；然而A3计划:39禁止把A-11文件冒充STATE专属变体，:71要求版本化覆盖关系。可以把R9d4作为设计正式映射依据，不能擅自将A-11路径填写为STATE的exact图并改判PASS。即使1920/100/day两页PNG字节相同，也不能外推其余变体已交付。
- **EXP布局与状态继承明确**：R9d4:154三状态共用布局；158–163给两尺寸×三缩放的精确模态、两列与头尾尺寸，175–178区分锁定/可购买/资金不足/双条件动作。无需重新设计六套布局，但仍缺新版匹配参考图及其来源登记。
- **pending局部继承充分、整页映射未闭合**：收入数据已有确切合同；教程同消费者与A-01/A-05外壳可提供局部条款。但A-05是新档空场，pending是demo8设备/无记录，不能借其整页身份。原设计须显式列局部来源、差异及覆盖范围，不能靠产品当前坐标倒推一套“正好通过”的设计。

以上是设计契约适用性，**不等于用户最终视觉批准**。authoring条目仍标设计pending；地貌/G1最终批准和产品当前SHA批准没有因此取得。

## 3. 全192条静态参考覆盖及后续潜在缺口

逐条按 `pages[].variants` 的width/scale/theme精确匹配，核文件存在及SHA：**96条有精确PNG、96条没有；没有发现A3漏映射的现成authoring精确变体。** 全部绝对路径、SHA、索引及快照判定见 [all-192-reference-map.json](2026-11-05-r9g6-design-reference-gap-evidence/all-192-reference-map.json)，分组见 [gap-summary.json](2026-11-05-r9g6-design-reference-gap-evidence/gap-summary.json)。这里的“精确”只指索引窗口/比例/主题匹配，不证明场景分支一致或图已获得用户批准。

后96条当时未由A3目视，静态发现66个潜在缺图条目，**不记新的PARTIAL**：

| 组 | 缺图索引 | 现有依据与注意事项 |
|---|---|---|
| EXP-02 | 97–101、103–107 | 与EXP01同六组合；确认购买与真实报价，R9d4:176 |
| EXP-04 | 109–113、115–119 | 同六组合；资金不足与双条件分支分开，R9d4:177–180；不让科技参考掩盖资金状态 |
| REG-LIST | 121–125、127–131 | R9d3 §3，三列短卡、宽屏尺寸与高缩放允许列表滚动；F01用户批准短句；缺图不是重新定义六区域内容 |
| LAY-01 | 133–137、139–143 | R9d §1六组合＋R9d4 §3行框/固定操作＋R9d2 §1已批准F05/F06窄屏例外；别把主地图栏宽套草稿 |
| LAY-02 | 145–149、151–155 | R9d2 §3冻结报价/实时库存/最新草稿时点；R9d4:213长报价正文滚动、动作固定；短/长/变化分支仍需实际匹配 |
| TERRAIN-F01 | 168–171、174–177 | 缺两尺寸125/150昼夜；v3来源、摄像机合同可引用，但COVER125/150未批准不能在补图里偷改 |
| TERRAIN-F02 | 178–181、184–187 | 同样8格；按本图manifest计算，不套F01几何；生产适配/六标签态与旧proposal差异需单列 |

F03/F04本192集合仅1280/100昼夜；F05/F06为两尺寸100昼夜，均有索引文件。不能由此声称它们拥有完整12格或六标签激活的同状态设计。原A3计划:44–56已提醒TERRAIN属于方向参考，状态匹配仍需逐图核定。

### 现成但不在authoring的LAY参考

以下文件可供原A3核现有修订关系；不是新发现的高缩放PNG，也不是已审通过。来源R9d `r9-design-decisions.md:79`；A3计划:64已明确两PNG须绑定R9d修订、125/150/night不能仅凭HTML切换计已有PNG，后续局部还受R9d4覆盖。

- `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/r9-design/LAY-01-1280.png`；1280×720；SHA256 `e7812ee2a1be56280067e8d648d19027ceb94f15f8520f1a2bfc746bacd15d33`。
- `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/r9-design/LAY-01-1920.png`；1920×1080；SHA256 `4187151d16925d136212e6ae188f876b2df5c2f9400b6f434b29d8b3f5a3c60e`。

机器记录：[supplemental-design-references.json](2026-11-05-r9g6-design-reference-gap-evidence/supplemental-design-references.json)。两图是F01/100/day示意；HTML支持切换不等于已有匹配图片，更不能凭静态示意关闭运行矩阵。

## 4. 可直接交原设计的最小清单

R9d8现prepared仅pending10，范围本身准确。建议先保持该批，接受后逐批回写实际映射；不要未经记录直接扩成44张返工。

1. **pending10**：两尺寸分别补100/night、125/day+night、150/day+night；复用既有源中的8设备待结算快照、明确当前“—”/累计0.00/等待首次结算，逐条绑定R9d3收入/教程及R9d4高缩放条款。设计源和产品截图分账，manifest写revision、目标条件、父参考/继承条款、hash、实际覆盖/未覆盖项。
2. **STATE10参考映射**：以R9d4 §6为准明确从A-11只继承结束壳，不继承伪造经济结果；对已/未救助、权威结束原因、无记录给原规范对应。原设计无权把当前980金币受控置位图改成自然破产已验。若要复用A-11已有图，应交明确版本化映射供独立审查/A3裁定，不能改旧索引伪造原来就有。
3. **EXP三状态每组10**：原设计可按同一六组合合同连续准备，分别绑定真实锁定/可购/资金不足动作；不增加第三个禁购按钮、不还原“迷雾”、不篡改资金。EXP01是当前已显露缺口，EXP02/04是静态预见，原A3尚未读的条目仍未验证。
4. **REG/LAY/地形后续批**：按上表建立明确缺图/局部继承表，再按统筹确认的现有设计范围补参考。COVER125/150与地貌/G1最终批准仍列待决定；无授权不重排视口或修改字体/占地/经济去消除差异。

A3计划:48、64、66、71、75明确不许默默把严格效果图对照改成“只按文字”。因此可验证契约很有价值，但**不足以由设计者或本审计直接将缺图格转PASS**；交付形式的适用性要先独立审查、统筹限定复核，再交原A3继续逐图。若原设计认为无需新增某图，应逐格给现成精确文件/有限继承依据和剩余视觉证明，不能只写“同壳通用”。

## 5. G6-SCENE-A01DAY原始证据只读核对

**已验证：声明的纯online捕获夹具实际包含恢复链；触发原因未知。** 本节原始文件均在R9g6当次capture目录，不是R9g9或后续重跑替代。没有把收入金额差异推成经济算法失败，也不将其与原生首击认定同因。

原目录：`P/docs/verification/evidence/ui-layout/r3s1/r9g6/pages/`。`pages-scenes.json`、`pages/manifest.json`、`pages/r3s1.json`的全部12条A-01关键字段完全一致：首条1280/100/day `world_t=10`、`save_seq=3`、income n5/total6.00/current1.20，notice为离线有效1秒；另外11条n10/12.00、save_seq1、无notice。原PNG hash `ec2dc151053c2ffbcbc96457e616a6f1e57dcbd142a15ac066daf23400a0fae8`，1280×720。完整原路径/hash/字段及argv、PID72700、exit0见 [raw audit](2026-11-05-r9g6-design-reference-gap-evidence/scene-a01day-raw-audit.json)。6603检查/0失败只代表原断言结果，不能解释夹具身份矛盾。

在原 `pages/scratch/s-A-01-1280x720-100-day/` 留存的保存封装 `payload` 内进一步核得：

| 原文件与SHA256 | 已读取payload事实 |
|---|---|
| `world-2.json`：`f879133f6391827fa0b3eaa43932b9765cde881abad8e58c0048b3707194c1c1` | seq2/t4；catchup.job1、start_t4、target_t5、credit_ms1000、rep_ticks0；last_report=null |
| `world-3.json`：`a4fe446974c97ffc9ad1631af1d8190d2c13e413f7fce05cbd07b66ae340a491` | seq3/t5；catchup=null；last_report.job1/ticks1/credit_ms1000/coins_uC1200000 |
| `world-4.json`：`66293565a225754e0c2a7f16d6a41ace231e5e03453fca2793a8e74c72f385a4` | seq4/t10、coins_uC992000000；catchup=null；仍保留上述last_report |

原night对照 `s-A-01-1280x720-100-night/world-1.json` seq1/t0、`world-2.json` seq2/t10/coins992000000，catchup/last_report均null。完整绝对路径/hash/字段在 [retained-save-files](2026-11-05-r9g6-design-reference-gap-evidence/a01-retained-save-files.json)。关闭后持久化seq4不等于截图时save_seq3；二者时点必须分开，不用后存档替掉截图raw。

固定测试源码静态旁证（副本在本证据目录fixed-source）：`ui_r3_s1_runner.gd:493–513`要求demo后ticks10却固定返回“10 s online”；`:150–158`对mount恢复hint处理一次；`:172–175`等待world推进和idle；`:827–845`在截图旁记录income/seq。另有独立income-live案例`:262–269`检查n10，不能把那个案例通过移用给当前截图。上述只能帮助确定复验观测点，**不证明是哪次事件触发了恢复，也不替代诊断trace**。

### 交独立复验的证据准则

原唯一执行者应保留上述原失败，交新固定SHA/driver hash/引擎与包hash、干净隔离目录、PID/argv和真实时序。至少记录seed/mount、每个online步、focus/visibility/resume通知、resume_hint/queued/job、恢复开始/保存/完成、capture前后world_t/window60.n/latest_step/total/seq/last_report与notice。先复现，再用可控反例区分触发条件；不能删恢复路径、清notice、硬填n10或只改fixture名掩盖误标。

复验须同时覆盖原首条冷启动捕获和后续正常对照，明确“纯online fixture”不应含恢复job；另保留正常焦点恢复场景以证明产品恢复行为仍有效。若合法运行确走过恢复，须如实标明该场景和时序，不能再作为原纯online场景通过。保存原失败、红/绿及未解释项，由原A3独立重跑/核图后决定G6-SCENE-A01DAY是否闭合。新重跑成功不删除旧失败，也不自动关闭G6-NATIVE-FIRST-CLICK。

结束状态复验另需自然 `OperatingStep` 权威分支、救助使用与恢复评估、真实收入记录及结束原因；固定 `model/operating_step.gd:48–68` 表明自然置bankrupt发生于已有救助的恢复评估分支。当前截图直接置位只证明壳/显示受控状态，不证明自然可达性。这里不给经济改法、不新定破产条件。

## 6. 交付边界

已交静态完整缺口清单和可复用依据；未改A3原判、未实施设计/产品/夹具修复，未跑图或抢GUI。字体fallback、COVER未决及Windows/英文/性能/真人首玩/公证/用户批准保持开放。无commit、PR、push、merge或发布。本审计交唯一统筹复核；原A3继续其独立验收职责。
