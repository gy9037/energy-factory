# FT-08 PUB-D IR-PUBD-01 定点独立回核

2026-10-20（北京时间）。

**结论：通过。IR-PUBD-01／P2按原判据闭合，无本项残留、无必须补跑项，可交统筹终核。** 一行产品修复正确区分Array深复制与Packed无参复制；四种容器正控、结构负控及默认／封存／查询恢复回归证据成立。原PUB-D复核唯一P2已消除；本报告不自行关闭PUB整体、Stage D、FT-08或放行M2。

本审为原问题提出者，未参与修复或作者自查，沿code-review技能分Standards／Spec两轴复核。**只读；未运行游戏、引擎、parser、runner或作者oracle／audit，未读取用户／默认档内容。** 自有Python仅核固定Git、归档哈希、JSON及整数；ImageIO只解码已有图片。只新增本报告和自有研究证据，未改产品、测试或旧证据，无commit／PR。精确后端模型／session无独立可核字段，记未知。

## 1. 固定身份与结果

| 对象 | 本审核实身份 |
| --- | --- |
| 交付／检查时HEAD | `177f978bee04c091584aeb8aaf37e0fb94c462f0`，tracked clean |
| 补交报告 | `product/energy-factory-formal-f1/docs/verification/FT08-Stage-D-D3a2-1a-PUB-D-IR01.md`，**7,439B／SHA256 `f1006bc1735062052d2bce559fdcbe79e2a54f06fe1e68c1588d5958d54f153f`**，磁盘等于固定Git blob |
| 修前源 | `1556a978deadf8a7c2e05d701a17b19909341d76`；产品与原PUB-D交付`8c8485b3`相同 |
| 修复／最终运行源 | `498dcbbb4c2431bcf51c0095826ed58a5bd5a54d`；产品与最终交付相同 |
| 原判据 | [上轮独立复核](2026-10-20-FT08-stage-d-d3a2-1a-pub-d-review.md)的IR-PUBD-01及最小闭合标准；固定PUB-D计划§3、[seam批准范围](../decisions/2026-10-20-ft08-pub-d-seam-approval.md) |

红run为产品`docs/verification/evidence/ft08/run-20261019T181128Z-pubd-ir01-red/`，绿run为`run-20261019T181348Z-pubd-ir01/`。红绿测试文件逐字相同；绿六组确为同一固定源，未把旧八组混入本轮总数。

| job | 本审重数检查／失败 | 证据性质 |
| --- | --- | --- |
| 红packed | **59/2，final=false** | 普通Array已完成；首个PackedInt32Array复制参数错误，停止后Int64／String未执行 |
| 绿packed | **97/0** | 四类等值真实报告适配，原try_seal／publish／selected，类型／值／无别名及结构负控 |
| 绿s0／s1 | **117/0、163/0** | 封存冷／热态故障与下一真实步恢复 |
| 绿p0／p1 | **65/0、125/0** | 查询冷／热态、同源只读恢复及连续源替换 |
| 绿default | **269/0** | 默认false、历史健康G1 DTO、原PUB-N/G/S及错发布边界负控 |
| 绿合计 | **836/0，final=true** | 六组逐条原断言与stdout／驱动封套一致；compile-only不计业务检查 |

## Standards

**硬规范违规0，实质验证问题0，Fowler启发式列项0；本轴最高严重度：无。**

- 产品相对`8c8485b3`仅`src/formal/ui/information_projection.gd:44`一行改为：`duplicate(true) if from[key] is Array else from[key].duplicate()`。白名单、内部Result、缓存和其他产品代码不变；公共DTO／方法／values／状态枚举、经营、价格、保存、Codec、WorldStore、模型、五JSON及P3无diff。资源、包、项目／导出配置亦未改。同期REC仅文档／测试，在本审只核旧件哈希，不作REC行为结论。
- 新runner由原PUB-D runner继承，非packed job直接调用原父逻辑。packed组由合法保存boot和真实经营一步取得报告，只适配其副本；产品projection脚本绑定有硬断言，没有注入期望DTO、伪job／queue／命令返回。结束核真实world、last_step及Session已发布source未变。
- 两run各121份src/tests/content快照逐份核SHA／大小与固定Git，共**242份一致、无overlay**。红绿测试相同，修复只作用于产品一行，不靠测试改期望转绿；继承PUB-D／PUB、RecordingSession及Main／Observations探针未修改。
- 红测原stderr明确`PackedInt32Array`的`Expected 0 argument(s)`，堆栈落在`_copy_arrays:44`；原59/2、script_error_stop=true、watchdog=false、final=false保留。未执行的两类不记失败或已测。绿stderr无非预期错误，六组均正常完成。
- 作者另一次归档audit因拿14个封存槽与含rounds/errors的完整热报告比较而失败；`audit-01-fail.json`保留，copied_value_differences为空。后续只修审计比较范围，未改引擎结果或本轮测试。它不是业务836/0的一部分，也不替代本审。
- 归档sandbox／独立verification-dir／log-file、HOME canary与进程互斥前后clear在案；默认目录仅元数据，before／after相等、contents_read=false，final保护通过。本审未访问默认目录，不扩称系统调用全追踪。

## Spec

**原IR-PUBD-01已闭合；新增或残留问题0；本轴最高严重度：无。**

### 四类合法复制与无别名

本审完整读取新runner的84行和四份原case。`:34–50`每例从真实报告副本开始；Int32／Int64只转换`heat.ids`，String只转换`heat.status`，Array不转换。实际原生typeof、整个报告序列化等值、封存后类型／值、原publish成功及selected DTO相等都有独立的原断言，不把JSON中已退化为普通列表的内容单独当作Packed类型证明。

原报告为t0，G1 id1出力24000mE、产热1000mH、冷却1000mH、余热0、磨损1000ms、寿命599000ms、status=ok；C1邻接`[[0]]`。本审对每例**14个实际复制槽逐值重比**，与真实报告一致；没有要求复制原计划未纳入的rounds/errors。selected保留原sample0、online、pub1、config1和公开values，金额／出力精度未变。

`:55–68`两方向修改均有原始结果：数字源改900001、封存副本改900002，字符串源／副本分别改SOURCE／COPY，彼此保持独立；初始值仍在封存前快照与真实报告中。Array另对嵌套`c_adj[0][0]`将源／副本分别改900003／900004，原值0不串改，证明继续deep复制。测试结束还核真实Session的world／报告／source原件不变。**修复覆盖了原反例，没有仅以成功返回替代类型、值与别名判据。**

### 负控与恢复回归

`:71–80`每个容器子例之后另用新鲜普通Array报告：缺heat.out返回`SEAL_INPUT_INVALID`；成功封存后把独立适配器out设空，真实selected返回`PROJECT_INPUT_INVALID`。default另用错world_t核`PUBLISH_ID_MISMATCH`。共四份缺槽及四份短数组结果一致；这些是结构负控，**不扩称四类容器全部畸形输入矩阵或真实游戏故障**。

本审独立读17份公开快照，重核七scope及世界整数账，起始2000000000µC＋每秒900000µC−真实build的50000000µC、RP每秒600000µRP均相等；两读者同一公开DTO，核心始终valid。

| 回归 | 独立核实的时点及来源边界 |
| --- | --- |
| s0 | T1冷seal失败→unavailable；清开关及T1零tick build仍无source；真实T2后sample1／pub3恢复valid |
| s1 | warm sample0原identity／values跨T2、T3失败封存及build保持stale；只清开关不恢复，下一真实T4才sample3／pub5有效 |
| p0 | 失败时真实封存仍在、无完成缓存→unavailable；清故障后同T1／pub1／world／core／source只读恢复sample0 |
| p1 | 同pub保留旧sample0为stale；新publish按原逻辑清cache，失败读unavailable；连续替换后清故障仅得到最终sample2／pub4，不回流旧样本 |
| default | 健康G1 DTO与旧default快照除随机epoch外逐字段相同，两开关false；原PUB-N/G/S实际完成，启动排空及原观察器硬门保留 |

动态默认DTO对照仍只限G1夹具，不扩称六角色全动态覆盖。原identity／readers／保存boundary本轮未机械重跑；一行修复未改其产品路径，按[上轮固定证据](2026-10-20-FT08-stage-d-d3a2-1a-pub-d-review.md)的限定范围承接，不能写成本轮同源八组全跑。原P3容量注记未修，仍保持原边界。

## 2. 完整性与交接

新红绿索引**55＋169＝224项**全量核大小、SHA256、唯一路径及不越界。**44个旧索引／4272成员**前后身份一致并全量重算；其中42索引／4158成员与本审上轮独立留存相符，另两批REC只核完整性。合计**46run／4496成员一致**；原八组、parse FAIL、default265/5及旧final=false、原PUB/CASH失败均未改写。

绿六组共**9个required mounts／12行trace**，绑定／真实基类／health和最终硬门通过，JSONL与mount原数组逐条一致；12行含drain，不称12行entry/exit或十方法全覆盖。packed为只读standalone适配器，真实Session经营步有capture记录，但未发业务命令，空请求trace符合实际范围。

五个PNG文件的SHA／CRC／1280×720及ImageIO解码／非黑检查全部通过，实际只有四种字节图像（S0/P0不可用图相同）。本审目视新S0恢复图和S1旧实绩图：分别当前t2／sample1有效、当前t3／sample0明确旧实绩／派生暂不可用，与DTO一致；其余仅作文件解码与哈希核，不声称全图目视或完整UI矩阵。

自有归档／Git／整数核对**5080项、0失败**，与引擎原836/0分开记录，不是新引擎复跑。证据：[说明](FT08-stage-d-d3a2-1a-pub-d-ir01-independent-evidence-20261020/README.md)、[独立脚本](FT08-stage-d-d3a2-1a-pub-d-ir01-independent-evidence-20261020/audit.py)、[核对结果](FT08-stage-d-d3a2-1a-pub-d-ir01-independent-evidence-20261020/audit-results.json)、[全量索引](FT08-stage-d-d3a2-1a-pub-d-ir01-independent-evidence-20261020/index-recalculation.json)、[原始数值](FT08-stage-d-d3a2-1a-pub-d-ir01-independent-evidence-20261020/raw-recalculation.json)、[一行产品diff](FT08-stage-d-d3a2-1a-pub-d-ir01-independent-evidence-20261020/product-ir01.diff)、[目视范围](FT08-stage-d-d3a2-1a-pub-d-ir01-independent-evidence-20261020/visual-review.json)、[结束状态](FT08-stage-d-d3a2-1a-pub-d-ir01-independent-evidence-20261020/end-state.json)。

**交接：IR-PUBD-01定点通过，无残留清单，可交统筹终核。** 不复审无关REC内容；LIFE／READ／V021全组、D3b／D4、性能、Stage D／FT-08／M2及Windows／native／真人不因本报告完成。无关闭／合并／发布操作。

Standards：0项／最严重无；Spec：0项未闭合／最严重无。
