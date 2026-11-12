# FT-08 D3a2-1a PUB-D（执行验证完成，交 review／未验收）

开发-Codex（临时执行者），登记 GPT-6.1-Sol xhigh／session `term_0facade5-de10-4e10-928c-00c1d2e35a05`，运行时档位无独立核实字段。按研究根批准记录 `decisions/2026-10-20-ft08-pub-d-seam-approval.md`，采用30,673B／SHA256 `98d60551bc9ca172f710d21021686ea79ba11acd7153183dba4bb32bfe8c712c` 的[固定计划](FT08-Stage-D-D3a2-1a-PUB-D-plan.md)，文档提交 `f1ee3aed85d5aba82cfaa61018d84b3f96bc72a9`。

以下为首提交检查点记录；最终运行结果与范围见后文。

此首提交固定三份产品文件的内部Result／默认false入口与原publish/view失败处理，以及新PUB-D runner／独立Python整数oracle、PUB-S固定属性结构断言适配。产品只改 information_projection.gd、observations.gd、information_text.gd；其余业务／Session／保存／Codec／WorldStore／模型／五JSON／公共DTO键类型参数values状态枚举不改。

原函数try_seal返回失败，不影响已发布source；accept时publish消费失败，drop的只有派生表而非核心账，保留至多一个同身份完成DTO。selected失败Result不携带预期DTO，view从原缓存决定stale或unavailable。查询故障清除可读最新封存；封存故障清除须下一真实步封存发布。内部error不新增公开键/原因码。旧DTO中last_trusted用于可信缓存边界，Text仅在这个已有字段非空的stale分支加故障提示，避免将普通config/rates stale误标成故障；默认正常文案不变。

测试计划为八个独立job：s0／s1／p0／p1／identity／readers（seal、project两种各自真实Main）／boundary／default；真实合法保存boot、真实Session/Commands/frames、原observer硬门，guard的畸形输入负控单列standalone adapter，不冒充真实业务。default包含原PUB-N/G/S受影响回归；历史默认DTO逐字段对照与独立整数账oracle分开标记。P3探针不改，限额下逐阶段核完整，不静默省略。

首提交时仅Python AST／diff静态检查；尚未跑引擎、parse或八job。后续新源新run固定commit、无产品overlay；旧PUB/CASH原件及全部FAIL保留。运行结果待本报告追加，不据此检查点宣布PUB-D／PUB整体／Stage D／FT-08／M2通过，不出M2包／PR／push／合并。

## 首轮编译失败（原件保留）

源 `6d09f9a597b43b18983cf8532673650eae544947`，`run-20261019T173021Z-pub-d` prepare PASS、parse-pub-d-01 FAIL；新runner常量 Projection 与 Godot 内建类型重名，未进入任何业务job。只将测试别名改为 DProjection，产品不变；原parse错误及final FAIL保留，新源新run继续。

## r2 结果与默认回归调度失败（保留）

固定源 `7456421c`、run `run-20261019T173219Z-pub-d-r2`：prepare／parse PASS；s0 116/0、s1 158/0、p0 64/0、p1 120/0、identity 52/0、readers 198/0、boundary 86/0；default 265/5 FAIL，final FAIL。七组原PASS保留，不以最后组失败擦除；default未转PASS。

五失败均在组合回归第二次挂载的PUB-N：command快照resume_hint=true，下一真实步source=recovery、n=0；trace额外accept后capture recovery，实际不是期望的第二在线秒。core币/RP仍正确，无stderr/脚本错误。触发机制为真实resume信号导致恢复（已记录），具体OS focus通知来源仍属时序推断，不据此判产品回归。只在新runner pub_mount内让原Main于冻结双钟处理12帧启动通知，再真实frame，并加ready/T0/无resume/无job/无queue硬门；不赋值resume_hint，不改原经营断言／产品／P3。新固定源新run仅补default，旧265/5及final FAIL保留。


## 最终固定版本与分批结果

产品实现固定 **`6d09f9a597b43b18983cf8532673650eae544947`**；后续两次仅测试／报告修正，产品字节未再变。新源／新run均无overlay：

| run／固定测试源 | 实际结果 | 使用范围 |
| --- | --- | --- |
| `run-20261019T173021Z-pub-d`／6d09f9a5 | prepare PASS；parse FAIL；final FAIL | 只保留原内建类型重名错误，八业务组均 NOT RUN |
| [r2](evidence/ft08/run-20261019T173219Z-pub-d-r2/README.md)／`7456421c995afa2d4a6c55e1ce034e702424080d` | parse PASS；七组 PASS；default265/5 FAIL；final FAIL | 本批七个失败主例／身份／双读／保存边界的实际源；不将本run改称全PASS |
| [r3 default-only](evidence/ft08/run-20261019T173846Z-pub-d-default-r3/README.md)／`3aeae57718028dc006a73b8cb92afb3ca79c1c37` | prepare／parse PASS；default265/0 PASS；final PASS | 只补默认对照＋原PUB-N/G/S，不重跑七组，不冒称本run八组全跑 |

r2全SHA以fixed-input和Git为准；两选定run之间仅新runner增加12帧冻结启动通知排空与硬门、报告更新，三份产品／原Session／原Main探针／RecordingSession／五JSON完全相同。不能将多个run合写为“同一源八组final PASS”。

| 选定job | 检查／失败 | 关键已验证边界 |
| --- | --- | --- |
| D-S0／s0-01 | **116/0** | 原try_seal失败Result、真实首步core有效；无完成DTO→unavailable；清开关与零tick真实build仍不能补样本；下一真实步source恢复 |
| D-S1／s1-01 | **158/0** | 一份真实旧sample跨两次失败发布及真实build保留，stale／旧版本／原values；无旧全局表；清故障后真实新步恢复最新sample |
| D-P0／p0-01 | **64/0** | 真实成功封存、首次查询失败无缓存→unavailable；清故障同pub同source直接valid，无经营／accept／保存增量 |
| D-P1／p1-01 | **120/0** | 同pub热缓存失败返回原旧DTO；后续成功publish正常清cache，失败查询转unavailable；连续source替换后只用最终封存 |
| D-ID／identity-01 | **52/0** | 有效异ID／异场／非法／真实单售删除不串缓存；正常id0及waiting；真实new_round新epoch清源／缓存／开关 |
| D-R／readers-01 | **198/0** | seal、project各一个真实多帧online＋queued priority→sale自然drain；两读者不take；真实Main唯一消费与通知；真实六秒恢复结果卡不受阻 |
| D-B／boundary-01 | **86/0** | G1合法寿命2000ms、首步有效后第二步真实到期保存write故障；未发布失败seal侧车不破坏旧source；清开关不改冻结Result，真实retry后core只接纳一次 |
| D-DEFAULT／default-01（r3） | **265/0** | 默认false、历史正常DTO逐字段对照、独立整数账、standalone缺槽／下标／身份失败返回；原PUB-N/G/S回归及四次挂载启动硬门 |

均为执行者限定验证，非独立验收。默认组原265/5及final FAIL仍保留；r3通过说明采用冻结启动排空后的原在线断言成立，不把旧恢复路径当“产品错误已修”。未改产品处置这次测试时序。

## Result、原处理层与实际恢复证据

- 原Projection脚本绑定精确核对，故障只设默认false的两个bool。真实capture_exit原包valid=true、sealed为`{ok:false,value:null,error:SEAL_UNAVAILABLE}`；Session继续真实业务，原publish使派生source不可用，未进入OBS_GAP／_segment。查询原selected返回失败且value=null，由原view读取自身完成缓存；测试没有提供stale/unavailable DTO。
- s0 T1：n1、售电900000µC、RP600000µRP、pub1、segment1。清开关仍无表；真实C1 build−50C在T1为pub2，仍unavailable；下一真实T2 n2／售电1800000／RP1200000，pub3／sample_t1／config2／valid。
- s1真实warm sample_t0／pub1／config1、全部values固定。T2及T3 seal失败，T2的真实build使当前config2；core仍累计三步、售电2700000／RP1800000／build−50000000，pub4；旧sample0原values保留，stale并披露旧last_trusted。清故障只读仍stale；真实T4后sample3／config2／pub5／valid。核心从未清窗／重记。
- p0清查询故障不推进时间：同source/sample0／pub1变valid，原world／seq／core逐字相同；p1热缓存同pub旧值stale，正常T2/T3成功publish后cache按原逻辑清空，所以失败读unavailable；清故障只投影最后sample2／pub4／config2，不回流sample0。
- id0聚合页无需逐座表，core／41标量仍可查询；具体设备失败的root/page为stale或unavailable、core_status保持valid。真实参数失败仍BAD_DEVICE_ID／NOT_FOUND；旧DTO去掉_field/_trusted，不新增公共Reason码／根键／role values。
- D-B的capture只产生失败Result，保存未成功时published source与core保持T1／n1／pub1；pending为第二步失败seal，清开关不替换它。retry真实发布T2／n2／pub2后旧完成DTOstale，仍不是“清开关立即复原丢失样本”。此例只限write故障，不替代V021完整十二次矩阵。
- D-R两种故障各有独立真实job、queued身份、异步root/accepted_root_id及Main消费前后；默认时钟排空与probe/forecast多帧守卫未弱化，未造job/queue或赋值resume_hint。原readers的六秒真实恢复聚合／无假在线尾窗、结果卡关闭不改统计继续通过。Main探针每例记录数低于原32上限，P3源码字节不变。

## 证据入口、归档核对与截图

r2每个job的`pub-d-snapshots.json`含失败前后／清除／恢复、内部Result、core／world／source/cache／版本、双读、原capture/accept序列；`cases.json`另含真实命令返回、原step、冻结pending与retry、队列根、通知和页面正文。`result.json`、observer-runs、request-trace.jsonl保留原件，parse及所有FAIL不覆写。

选定八组共**12个required mounts／36行trace**，原observer硬门全部通过；36行包含entry/exit及drain_peek/return，不能统称36行entry/exit。实际动态见submit、sell_issue_nonce、sell_apply、layout_issue_nonce、layout_apply、retry、new_round七种method；不声称十方法全动态覆盖。24份公开快照由Python归档审计再核精确键集、金额规范串、七scope分类与独立整数期望、真实源与缓存身份、两读者一致。历史DTO对照仅归一化随机epoch／普通整数元数据，财务值仍字符串；这是默认兼容性对照，与Python整数期望分开，不假称历史DTO是独立数值oracle。

[artifact-audit.json](evidence/ft08/run-20261019T173846Z-pub-d-default-r3/artifact-audit.json)／[scope-audit.json](evidence/ft08/run-20261019T173846Z-pub-d-default-r3/scope-audit.json)均为执行者仅读产物审计PASS，**不是另一位审查者或引擎复跑**。旧39个FT08索引／3814个成员前后SHA与大小一致，包含旧PUB/CASH原失败；新增三个run各自建SHA256SUMS，不覆盖旧索引。

scope审计核产品仅三文件变化、五JSON与基线逐字相同、Session／Codec／WorldStore／模型／P3未改，并核**39份隔离合成测试generation**的payload SHA及无seam私有键；这些合成档原字节另存r3 `committed-envelopes/`，映射见envelope-archive-map，供移机只读复核。未读取默认档内容。观测公开快照最大JSON约8636B只是本组小夹具计量，不代表D3b内存／性能验收。

真实设备页1280×720／UI150的截图及正文：

- [封存冷态不可用](evidence/ft08/run-20261019T173219Z-pub-d-r2/s0-01/screens/D-S0-unavailable.png)、[封存下一真实步恢复](evidence/ft08/run-20261019T173219Z-pub-d-r2/s0-01/screens/D-S0-recovered.png)。
- [封存热态旧实绩](evidence/ft08/run-20261019T173219Z-pub-d-r2/s1-01/screens/D-S1-stale.png)：当前t3／旧sample0并列，明确保留旧实绩，经营余额／当前寿命不改成旧值。
- [查询不可用](evidence/ft08/run-20261019T173219Z-pub-d-r2/p0-01/screens/D-P0-unavailable.png)、[查询无新tick恢复](evidence/ft08/run-20261019T173219Z-pub-d-r2/p0-01/screens/D-P0-recovered-without-tick.png)。
- D-R继承结果卡相同文件名，两分支记录及最终文件SHA均为`c8a5c03301ce19d5c66568aaa1737f5920bac23e795d52c4586d62897effbd89`，**为同字节结果卡图，不计两张不同截图**。共六个PNG文件；各分支另有独立原始case/queue/trace，不能只凭共有图片代验两分支。

执行者目视核对stale、unavailable及下一步恢复三图，文字／来源时点可读；另外两张及结果卡有实际hash/尺寸与正文记录，不扩称逐图人工验收／12档矩阵／native／真人。

## 保护、剩余项与交审

每次引擎前后EF-P5-TEST／Godot／Energy互斥clear、进程已结束；原FT02守卫9c969b4d、真实App／完整argv、源／runner／oracle绑定、651纹理源MD5匹配。HOME boundary canary拒读写、默认档仅metadata不读内容、watched OS与baseline一致，snapshot/只读inputs未变；无非预期stderr／watchdog。新证据README给出重建命令，源／缓存／临时HOME不整体入库；合成generation仅按上节逐文件封存。

本批功能与合同接口不扩大，独立复核仍需核失败分层／错误返回／实际原产品处理、默认no-op、两条恢复路径与范围；本执行者不自行验收。显式失败入口不声称捕获任意GDScript异常／OOM／引擎崩溃；派生类型守卫仅覆盖所列可检测缺项／下标。P3满额省略未修；PUB-D通过前PUB整体保留，Stage D／FT-08／M2未宣布通过；REC／LIFE／READ／V021全组／D3b／D4／Windows／native／真人均未因此完成。无M2包／PR／push／合并。

本次为限定交付通知，无需回复；后续交由统筹安排Codex独立复核。
