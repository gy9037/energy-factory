# FT-08 D3a2-1a PUB-D 独立复核

复核日期：2026-10-20（北京时间）。

**结论：保留，1项P2（IR-PUBD-01）。** 八组既有证据、主要受控失败分层、缓存身份及两条恢复路径可接受，分源测试可以按实际范围承接；但新类型白名单接受的Packed数组与复制调用不兼容，尚未满足固定计划§3的类型兼容判据。需定点修正和补证后再收口PUB-D／原IR-PUB-01；不因本报告放行PUB整体、Stage D、FT-08或M2。

本审未参与方案、实现或作者自查，沿已采用code-review技能分Standards／Spec两轴核对。**未启动游戏、引擎、parser或runner，未运行作者oracle／audit，未读取用户／默认档内容。** Python只读固定Git、归档与合成测试generation，独立重算哈希／整数；Swift ImageIO只解码已有PNG。只新增本报告与自有研究证据，未改产品、测试、旧报告及被验证据，无commit／PR。复核模型为Codex；精确后端模型／session无可独立核验字段，记未知。

## 1. 固定对象与证据层级

| 对象 | 本审核实身份 |
| --- | --- |
| 固定交付 | `8c8485b39e3966b9a01123d63241037128317c37` |
| 交付报告 | `product/energy-factory-formal-f1/docs/verification/FT08-Stage-D-D3a2-1a-PUB-D.md`，**13,418B／SHA256 `d70ad32b933144db27db2c5c7448f16716be5ca202d8773bdd644b2ba39c6646`**；磁盘字节等于固定Git blob |
| 批准与判据 | [seam批准记录](../decisions/2026-10-20-ft08-pub-d-seam-approval.md)；产品固定计划`FT08-Stage-D-D3a2-1a-PUB-D-plan.md`，提交`f1ee3aed85d5aba82cfaa61018d84b3f96bc72a9`，**30,673B／`98d60551bc9ca172f710d21021686ea79ba11acd7153183dba4bb32bfe8c712c`**；[原PUB独立复核](2026-10-19-FT08-stage-d-d3a2-1a-pub-review.md)的IR-PUB-01 |
| 产品实现 | `6d09f9a597b43b18983cf8532673650eae544947`；r2、r3与交付的产品字节均相同 |
| 七组选定测试源 | `7456421c995afa2d4a6c55e1ce034e702424080d` |
| default-only选定源 | `3aeae57718028dc006a73b8cb92afb3ca79c1c37` |
| 比较起点 | 前批CASH交付`364fddcbecddcc14305d107f80ceaad9a46b59e9`；不将本批批准的三份产品修改误称零diff |

本审完整读取三份产品diff、315行新runner、24行整数参考、继承PUB／双读／观察器相关路径及原结果；未以作者artifact-audit PASS代替独立核对。审计时HEAD已前进至`7cbdeb16`，后续又新增REC测试提交；结论始终固定在上述交付，不将后续REC纳入。结束状态及相对固定对象差异另存自有证据。

三个run在产品`docs/verification/evidence/ft08/`：`run-20261019T173021Z-pub-d`、`run-20261019T173219Z-pub-d-r2`、`run-20261019T173846Z-pub-d-default-r3`。

| 选定job | 原始检查／失败 | 来源及实际层级 |
| --- | --- | --- |
| s0／s1 | **116/0、158/0** | r2；封存冷态、热态真实Session／Commands／步进 |
| p0／p1 | **64/0、120/0** | r2；查询冷态、热态及连续源替换 |
| identity | **52/0** | r2；异ID／异场／非法ID、真实单售删除及new_round |
| readers | **198/0** | r2；seal与project各一份真实Main／多帧queue／六秒恢复 |
| boundary | **86/0** | r2；真实第二步到期触发write失败、pending与retry |
| default | **265/0** | r3；历史G1正常DTO对照、原PUB-N/G/S及standalone结构负控 |

compile-only不计业务检查。八组选取不是同一测试源的一次final PASS；r2的final仍为FAIL。

## Standards

**硬规范违规0，独立列出的实质验证问题0，Fowler启发式列项0；本轴最高严重度：无。** 以下是已验证边界，不替代下一轴的兼容性缺陷。

- 起点至交付产品仅`src/formal/session/observations.gd`、`src/formal/ui/information_projection.gd`、`src/formal/ui/information_text.gd`三份批准文件变化。Session、Main、MapInput、FieldView、InformationShell、Codec、WorldStore、模型、五JSON、资源、包、项目及导出配置未改。没有引入公开setter、argv／配置／保存字段；新Result和故障标记留在内部。
- 三run的115份src/tests/content源快照各自逐份与对应Git提交比对，共**345份一致、无overlay**。产品在实现、r2、r3、交付间相同。旧证据无修改／删除；继承PUB-S的属性断言只适配获批的内部状态形状，未降低公开DTO或业务判据。
- 首轮新runner常量`Projection`与Godot内建类型重名，parse FAIL、final=false保留，八业务组确实未运行。r2只改测试别名为`DProjection`。r2 default的265/5、final=false原件保留；五项失败对应第二次PUB-N挂载收到resume_hint后真实走recovery／n0，而非期望在线步。币／RP正确；具体OS focus来源仍属推断，未认定产品已修复此来源。
- r3只在新runner的`pub_mount:49–53`增加冻结双钟12帧、真实零时间`Session.frame()`及ready／T0／无resume／job／queue硬门，没有赋值hint或清除业务状态。r2七组与r3 default可分别承接，**不要求仅为统一测试源机械重跑八组**。未来兼容性修复仍须按影响面补回归。
- 八组选定记录共**12个required mounts／36行trace**，绑定、基类与最终health门均通过；JSONL逐条等于mount内原数组、调用entry/exit配对完整。36行含drain记录，未误称36行entry/exit。动态方法范围仍是报告列出的七种，不扩称十方法全执行。
- 归档argv均含独立`--verification-dir=`与日志路径，原sandbox／HOME canary／互斥前后clear在案。默认目录before/after元数据相等、contents_read=false，watched OS路径与baseline一致。本审只核归档，不访问这些默认目录，也不声称完成系统调用全追踪。

## Spec

**1项P2未闭合；本轴最高严重度：P2。**

### IR-PUBD-01／P2：接受Packed数组的守卫与实际复制API不兼容

**已验证事实：** 固定计划§3第54行要求类型守卫接受Array／Packed数组；新`information_projection.gd:37–38`明确将`PackedInt32Array`、`PackedInt64Array`、`PackedStringArray`列为可接受类型，但`:41–44`对所有类型一律调用`duplicate(true)`。Godot 4.7的这三类Packed数组只有无参`duplicate()`，没有Array的deep参数。见官方[PackedInt64Array](https://docs.godotengine.org/en/4.7/classes/class_packedint64array.html#class-packedint64array-method-duplicate)、[PackedInt32Array](https://docs.godotengine.org/en/4.7/classes/class_packedint32array.html#class-packedint32array-method-duplicate)、[PackedStringArray](https://docs.godotengine.org/en/4.7/classes/class_packedstringarray.html#class-packedstringarray-method-duplicate)方法签名。

**静态反例，未运行：** 从一份真实合法报告副本出发，只把`r.fields[0].heat.ids`转换成等值`PackedInt64Array`，其他世界、报告和值不变，再调用原产品`try_seal`。该值通过本实现的白名单，进入复制处时却带了该类型不支持的参数，无法按承诺完成复制／正常Result。`PackedInt32Array`同理；合法字符串槽改成等值`PackedStringArray`也遇到相同问题。此处无需模拟OOM或任意异常，问题就在本批声明支持的有限类型分支。

**影响与定级限制：** 旧freeze已有相同复制写法，本批重构后新增了明确接受这些类型的守卫，未补齐其行为；这是本批完成标准缺口，**不是已证明当前Array路径的新回归或真实游戏崩溃**。当前`flow.gd:50–59`、`tick.gd:133–135`使用普通Array，八组现有证据没有Packed正向用例。因此既有八组PASS仍有效，但不能据它们确认计划中的Packed兼容性。

**最小闭合标准：** 普通Array继续深复制；所接受的Packed类型按其无参API复制，保持容器／值和无别名语义。补普通Array、PackedInt32Array、PackedInt64Array、PackedStringArray的合法正向测试，至少覆盖真实报告等值转换后try_seal成功、源／副本互不影响，并保留已有缺槽／下标失败Result负控；针对共享复制路径补默认及封存／查询恢复回归。测试应留新源、新run及旧失败，不在本审直接改代码或执行。若要收窄承诺而非实现支持，应先正式修订采用判据，不能仅删除正向用例。

### 受控失败、缓存与恢复主链：限定接受

`Projection:12–15,48–94`的两个开关默认false，无外部开启路径。try_seal只生成内部`{ok,value,error}`，失败capture不改已发布source/cache；原Observations接受核心后才publish，失败drop的是派生表，未return跳过核心明细、未reset／清窗／制造OBS_GAP。selected的失败value=null，不携带测试提供的DTO；原view据自身缓存决定stale或unavailable，合法查询的公开ok仍true。真实gap优先级保留。Text只补既有状态的提示，正常无样本仍waiting，未把0值伪装成实绩。

缓存仍至多一份完成DTO；`cached_selected:97–104`核活设备存在、field／id／kind、epoch／segment，返回副本并去掉私有`_field/_trusted`。未保留旧全局表，未用活world补造旧逐座分配。sample_t／source／pub／config／rates／values保留；当前配置寿命与旧样本并列，而非将旧样本贴成当前时点。

本审读取24份公开快照，独立核公开根键、G1角色values键、既有状态枚举、两读者一致及七scope整数对账；所有world余额与账相符。正常小夹具独立期望为起始2000000000µC＋每秒900000µC−实际build的50000000µC，RP每秒600000µRP，未运行作者Python参考。

| 分支 | 原始证据独立核对结果 |
| --- | --- |
| S0 | T1/pub1/n1核心有效、无缓存→unavailable。清seal开关和T1真实零tick build（pub2）仍无派生表；真实T2后pub3/sample1/config2恢复valid，未从活world补样本 |
| S1 | warm sample0/pub1/config1原值跨T2/T3失败封存及build保留，T3/pub4核心售2700000、RP1800000、build−50000000，旧DTO明确stale；只清开关仍stale，真实T4后sample3/pub5/config2恢复 |
| P0 | 首次查询失败无缓存→unavailable，但真实封存仍在；清project开关，同world／core／source／pub直接读出sample0，未新增经营／accept／保存 |
| P1 | 同pub热缓存失败返回原sample0；后续成功publish按原逻辑清cache，失败读转unavailable；连续替换后清故障只读取最终sample2/pub4，不回流旧值 |
| 身份 | 真实其他C1、异场F02、非法ID、id0、真实单售删除及new_round均未串缓存。原BAD_DEVICE_ID／NOT_FOUND未改；新epoch清源／缓存／开关。kind及segment守卫另由源码核，不扩称所有身份分支均动态独测 |
| 保存边界 | 合法life_ms=2000，第一步已发布；第二步capture出失败seal后真实write失败，HALTED仍T1/n1/pub1，source与核心逐字不变。冻结pending保留`SEAL_UNAVAILABLE`；清开关不替换pending，真实retry后只发布T2/n2/pub2一次，旧DTOstale；重复读不重记核心 |

两种恢复路径不同且均有原件：**seal清除必须下一真实经营步重新封存；project清除可只读最新已封存源。** 清bool本身不发changed，截图恢复经既有页面重取／invalidate，不声称自动刷新、无新tick或任意异常均被捕获。

### 双读Main、通知及默认兼容性

seal／project各自一份真实多帧online任务，priority→sale真实排队，queue_id=1、自然14 pumps后执行root_id=2／accepted_root_id=1；测试未伪造job／queue。两份case各含完整六阶段Main记录，命令／恢复take由主控消费，读者不抢take；原现金、队列与通知均继续。真实六秒恢复到T7，结果卡净+1320000µC、维修1次，n0恢复聚合没有伪在线尾窗；关闭卡不重记统计。共有结果卡图字节相同只计一个文件，两分支由各自case／trace证明。

旧P3 Main探针32容量问题未改也未据此关闭；本批每例记录小于30且完整六阶段有硬门，当前两份证据未受满额省略影响。相关方法动态覆盖仍按实际七种，不扩大。

default的健康G1 DTO与旧PUB-S同场景历史DTO逐字段相同，本审仅归一化随机epoch，未用浮点近似放宽金额。六角色公式／公开values键经产品diff静态核实未改；**动态历史对照只证明G1小夹具，不扩称六角色全动态默认兼容**。缺heat.out、空out下标、错world_t边界的standalone负控由真实产品函数返回错误，明确区别于真实业务例；本批缺的正是上文Packed合法正控。

## 2. 哈希、截图与最终交接

三个新增索引**35＋209＋100＝344项**全量重算大小／SHA256／唯一安全路径；此前39索引的3814项与本审CASH留存身份一致，并再次重算内容，合计**42run／4158成员一致**。首轮parse FAIL、r2 default265/5、原final=false及旧PUB/CASH失败均保留。八组每条原断言重新计数与封套／stdout相符；报告分源、失败与NOT RUN声明准确。

另核**39份隔离合成generation**原文件SHA及payload UTF-8 SHA，无seam／cache私有键；这是研究测试档，不是用户或默认档，不据此增加保存schema。三个run保护记录中inputs未变、默认目录仅元数据、canary拒读写均与原档一致。

六个原PNG逐份SHA／1280×720尺寸／CRC通过，ImageIO解码成功，256点网格均非黑；本审目视六图：S0不可用及下一真实步恢复、S1当前t3／旧sample0的明确旧实绩提示、P0不可用及同t1无新tick恢复、六秒离线结果卡。文字／时点与原快照、正文、卡记录一致。范围只是这六图，未做12档／native／真人验证；图片本身也不单独证明业务因果。

本审归档／Git／DTO／整数核对**5116项、0失败**，同时单列**1项静态Spec残留**，不是“产品无缺陷”或新引擎测试结果。自有证据：[说明](FT08-stage-d-d3a2-1a-pub-d-independent-evidence-20261020/README.md)、[审计脚本](FT08-stage-d-d3a2-1a-pub-d-independent-evidence-20261020/audit.py)、[核对结果](FT08-stage-d-d3a2-1a-pub-d-independent-evidence-20261020/audit-results.json)、[全量索引](FT08-stage-d-d3a2-1a-pub-d-independent-evidence-20261020/index-recalculation.json)、[原始数值](FT08-stage-d-d3a2-1a-pub-d-independent-evidence-20261020/raw-recalculation.json)、[stdout计数](FT08-stage-d-d3a2-1a-pub-d-independent-evidence-20261020/stdout-recalculation.json)、[产品diff](FT08-stage-d-d3a2-1a-pub-d-independent-evidence-20261020/product.diff)、[分源diff](FT08-stage-d-d3a2-1a-pub-d-independent-evidence-20261020/r2-to-r3.diff)、[残留与反例](FT08-stage-d-d3a2-1a-pub-d-independent-evidence-20261020/review-findings.json)、[图片核对](FT08-stage-d-d3a2-1a-pub-d-independent-evidence-20261020/visual-review.json)、[结束状态](FT08-stage-d-d3a2-1a-pub-d-independent-evidence-20261020/end-state.json)。结束HEAD为`f3066e67`、tracked clean，相对固定交付仅增加后续REC文档／测试，固定产品、PUB-D计划／报告／测试与42索引未变。

**交接：保留IR-PUBD-01／P2，返修点仅复制函数的Packed兼容性及其正控。** 主受控故障证据与分源承接可接受；原IR-PUB-01待该项闭合后再收口。既有P3注记、REC／LIFE／READ／V021全组、D3b／D4、性能、Stage D／FT-08／M2、Windows／native／真人保持原边界。本审不关闭、合并或放行后续阶段。Standards 0项／最高无；Spec 1项／最高P2。
