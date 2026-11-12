# FT-08 Stage D D3a-1 定点独立复核

任务归档日：2026-10-19；复核完成：2026-10-20（北京时间）。

**结论：保留，仅一项 P2 补证残留 IR-D3a1-01。** NET／OPP／HEAT／TECH／WIN 及 ID 的逐台汇总、共享散热证据可接受；ID 中“升级、科研各自使旧样本失效”的断言被先前 move 的 stale 状态遮蔽，尚不能关闭 V08-06 对应条款。未发现确定的产品算法缺陷；不要求先改产品。补齐下列两个独立子例后可定点回核，无需因此重跑六组。D3a2／D3b／D4不在本审范围，Stage D／FT-08／M2不因本报告通过或关闭。

本审未参与本批制作或自查，按 code-review 技能的 Standards／Spec 两轴复核。**未启动游戏、引擎、parser或runner，未读取用户／默认档内容**；Python仅重算归档哈希和整数，Swift ImageIO仅解码原PNG。只新增本报告与自有研究证据，未改产品、测试、被验报告或旧证据，无commit／PR。模型／session精确后端字段本轮不可核，记未知。

## 1. 固定身份与方法

| 对象 | 已核身份／实际边界 |
| --- | --- |
| 交付 | `2b37254a066f951a28f708510d70567609e5f693`；初读HEAD一致、tracked clean |
| 交付报告 | `product/energy-factory-formal-f1/docs/verification/FT08-Stage-D-D3a1.md`，**10,230B／SHA256 `7afb76f04f6f9171733ad293f68e7e36b325a6d2fa06ae6ee3a268d1df2ab0ab`**；当前字节等于固定Git blob |
| 最终运行源 | `41eb7f3e8ea1e6945a9e2aaa99a577d8654acdbf`；runner **22,361B／SHA256 `302e12d9abf85b6a231d17cb8ed9e48949ebaafa0281a529d9c2b5ad8c8e7ff1`** |
| 首轮源 | `b082a8a5c9f553ac835a9c3b0767a4ef50c208ce`；NET 333/3、final=false，原件保留 |
| 产品基线 | `5d028f5fbbbced786bfcbde5f0026e20ebd4cc79`；本批产品零diff |
| 判据 | [采用稿 v0.2.1](2026-10-19-FT08-structure-outline-v0.2.1.md) §7.1–7.3、V08-03/04/06/07/09/11；产品 `FT08-Stage-D-D3-plan.md:46–62` 及本批明确功能范围 |

两轮路径均在产品 `docs/verification/evidence/ft08/`：首轮 `run-20261019T153343Z-d3a1`、最终 `run-20261019T154224Z-d3a1-r2`。本审完整阅读新runner、逐组读取cases／result／observer／trace，并回查真实挂载、Session、Commands与观测投影源码；未执行作者驱动或作者自查脚本。

审中HEAD前移至 `253e34b375c55ed20f81e47e12fea88850521b09`，仅新增 `docs/verification/FT08-Stage-D-D3a2-plan.md`。被审源、报告、测试及证据无变，收尾tracked clean；本结论仍固定2b交付，不复核或放行新D3a2计划。

## Standards

**确定规范违规0，独立列项0，最高严重度：无。**

- 相对5d产品基线，`src/`、`content/`、`assets/`、`builds/`及所核项目／导出配置零diff；相对D2交付740只新增 `tests/formal/ft08_d3a1_runner.gd`，旧测试与RecordingSession未改。两轮各107份src/tests/content快照逐文件对固定Git核实，合计214份，无overlay。
- 合法测试seed与自然成长分账：显式资金、研究闭包、库存、热量／坏机状态在boot前设置；设备通过Commands落地。继承 `ft08_d1_runner.gd:57–67` 执行World.validate→真实WorldStore.commit→关闭种子writer→正常boot；`ft07_ui_runner.gd:214–244` 先安装RecordingSession及双钟再boot。新runner `:93–102` 走真实Session.frame／自然后续帧；没有给job／queue／pending赋假值，也没有以伪预测代结算。
- 第二U1修正合法：首轮接入上限60E小于66E需求，不能用原夹具支持预期。41eb仅在NET相关夹具及OPP真实例补第二U1，**原数值期望未降低、产品未改**。新run与旧333/3 FAIL分开，首轮预引擎Python拼接断言中止另有记录，不混作游戏失败。
- 归档保护记录支持隔离纪律：本审重比各job默认目录before/after元数据完全相等，comparison记`contents_read=false`；互斥前后门clear、HOME canary读写均拒绝，真实argv含sandbox、独立verification-dir与log-file。本审仅读取这些归档，不访问默认目录；元数据及保护记录不扩大成独立系统调用全追踪证明。
- 通用result继承的runner/input标签不替代实际argv。本批实际是SubViewport渲染、控制器API与calibration命令；报告已注明没有新键盘／原生／真人覆盖，不用空导航日志证明这些项目通过。

## Spec

**独立问题1项，最高严重度P2；其余下列功能证据在明示范围内可接受。**

### IR-D3a1-01／P2：升级与科研的失效子例未分别取证

**判据：** 采用稿 `:248`／V08-06 `:310` 要求移位、升级、科技变化后，旧实绩标旧并保留其来源，只在下一真实发布恢复当前配置下有效实绩。不能以多个动作合并后的最终valid代替每种失效条件。

**已验证事实：** `ft08_d3a1_runner.gd:275–283` 先move散热器并查询stale，随后连续upgrade G1、research T2-02，最后推进下一步，只查询valid。`id-01/cases.json`只有original、move后的stale和三动作后的fresh；没有upgrade-only／research-only的发布前取点。

| 原始取点 | world_t | 当前config／rates | 旧／新样本及状态 |
| --- | --- | --- | --- |
| 初始逐座实绩 | 1 | 1／1 | sample_t=0、valid |
| move后 | 1 | 2／1 | sample_t=0、源config/rates=1/1、stale |
| upgrade＋research＋下一步后 | 2 | 3／2 | sample_t=1、源config/rates=3/2、valid |

**静态反例推理（未修改或运行变异体）：** 若遗漏upgrade的配置失效，或遗漏research的科技代次失效，现有测试仍可能通过：move已经让旧样本stale；下一真实步又会封存当时版本，最后valid不要求之前曾分别失效。因此119/0不能单独支撑交付报告第11／45行的全部覆盖表述。

**这不是已证产品缺陷。** 当前 `observations.gd:191–204,287–288` 对upgrade记录affected field、对research递增rates；`src/formal/ui/information_projection.gd:102` 同时比较源config与rates。源码方向符合合同，原始版本增量也成立；缺的是分别作用于旧实绩的运行证据。

**最小闭合标准：** 两个各自从已valid真实样本开始的子例（可独立mount，或每例之间先取得新的valid样本）：

1. 只做一次真实逐座upgrade，尚未经营下一步时取完整DTO：旧sample_t／源版本／原值不变、当前config改变、该旧实绩stale；随后真实frame发布新一步，来源及版本更新为valid。
2. 只做一次真实research，同样在下一步之前取点：旧样本和原值保留、当前rates改变、旧实绩stale；下一真实步更新为valid。

两例不得先用move或其他结构变化制造stale；保留真实命令返回、原始source/current版本、前后DTO、下一step及observer硬门。补证应新run，旧119/0和报告保留；仅调整措辞不足以关闭该V08-06条款。

### 六组功能核实

| 组 | 原始计数／挂载 | 本审核实与结论边界 |
| --- | --- | --- |
| NET | **336/0；10** | 参考24E=18售+6研、0.90C/0.60RP；切售电优先后1.20C/0RP。分别缺N1–N4均真零、无U仍研6弃18。上游96→80E、上游弃16／总弃24；配电80E分62售+18研；储能真实充12或放12E。重算守恒、历史价、原step→DTO及库存递推均合。 |
| OPP | **33/0；1** | 24/5/6是明确模型输入向量：售5研6弃13，去科研售5弃19；不冒称World可达。另真实固定JSON世界96E／两U接入120E／需求66E，移除R前后均售66E、收入3.30C；实际页面全文无虚构“损失收入／少赚”。 |
| ID | **119/0；1** | 15个稳定ID；逐U/R/S/G回加场合计；两库存1234/56789mE放电合13234，产48000、研30000、售31234mE、RP4200000µRP。售电居民13014、商业18220mE，收入1743900µC。两C各已分3000mH、两G各总受冷3000／残热3000，ΣC.used=ΣG.cooled=6000；无逐C→G边量。两N1各显示本场176000mE，不重复相加。move失效与合并后的下一步更新成立；**upgrade／research各自失效仍保留，见上项**。 |
| HEAT | **121/0；6** | 手算结算后100000mH仅正常损寿1s；100001mH另损10s。寿命耗尽分别normal_expired／heat_broken；告警不自动关机。暂停150H残热不自然冷却、仍损寿；非G拒修。真实热修→修中移动→取消不退款并关机→重修，处理tick-start end_t后发布T11，repair=null、ok、关机、150H保留。共享冷却由ID同源例承接。 |
| TECH | **744/0；46** | 固定JSON共16节点；T1-00是World.validate要求的合法初始已知节点，只验初始／重复拒绝，不能造缺它的非法世界。其余15节点分别缺条件、全前置但差1µRP、成功＋重复；逐一重算缺失原因、费用、一笔command/global/research_spend/uRP与余额。T1-01记录含后续真实tick的收入／RP，已按实际事件分账；两G下一步仍L0。研究资格不等于自动升级；不代验FT06自然解锁链。 |
| WIN | **161/0；1** | 真实frame的0/1/59/60/61，n=min(T,60)，暂停后的真零仍有效。T59真实启用F02时n=0、随后1/2（本地n取result逐断言，未伪称每点另留完整F02 DTO）。T61窗口[1,61)整桶淘汰首个非零样本，导航不清窗。单次frame无await记录T62/63/64、publication64/65/66，三次均n60；临时budget=1000000µs后恢复8000，**仅功能，不证明8ms或同帧预算**。 |

独立期望核自合同、固定JSON与单独整数运算；未调用待验Observations／Projection／Text生成期望。逐台原始case只为六个代表角色保留完整详情DTO／页面，全部15台的逐ID断言和原report数组均在result／cases中；不称15台均另有截图。未知ID及跨场选择清空有断言，不扩大成本轮完整删除／缓存变异矩阵。

## 2. 索引、失败与图像

- **新两索引55＋166＝221项，全部独立重算大小／SHA256并检查路径唯一与不越界。** 连同此前21个run的2,562项及其索引身份，合计**23个run／2,783成员全过**。旧before/after名单与本审上轮保留名单一致；首轮NET333/3、final=false未被替换，其他五组当轮未运行不算失败。
- 六组result逐断言重数与各封套一致；compile-only PASS的runtime_checks=0，不混入业务计数。**65/65 required mounts**绑定及health／最终硬门通过；JSONL与observer原数组逐条一致，**76对entry/exit＝152行**，配对参数／root／depth／origin一致。实际动态请求origin均calibration，不声明十入口全动态覆盖。
- **8张PNG**重算SHA、签名、全部chunk CRC和1280×720尺寸；ImageIO独立解码8/8、非黑网格8/8。本审逐张目视8张原图，对照ID／sample_t／现时点及显示数值：六角色设备、热修后停机及OPP页均相符。OPP流量正文位于截图下方，本审以cases完整text核实，未称该图显示全部流量。
- 完整性复算共**3,793项检查、0失败**，这是归档／算术核对，不抵消上述1项覆盖缺口，也不冒称新一轮引擎验证。归档hash链可核不等于对截图采集过程作独立现场见证。

自有证据：[目录说明](FT08-stage-d-d3a1-independent-evidence-20261019/README.md)、[复算脚本](FT08-stage-d-d3a1-independent-evidence-20261019/audit.py)、[检查结果](FT08-stage-d-d3a1-independent-evidence-20261019/audit-results.json)、[索引重算](FT08-stage-d-d3a1-independent-evidence-20261019/index-recalculation.json)、[原始数值复算](FT08-stage-d-d3a1-independent-evidence-20261019/raw-recalculation.json)、[问题原证据](FT08-stage-d-d3a1-independent-evidence-20261019/finding.json)、[图像解码](FT08-stage-d-d3a1-independent-evidence-20261019/png-pixels.json)、[逐图目视记录](FT08-stage-d-d3a1-independent-evidence-20261019/visual-review.json)。

## 3. 交接

请补 **IR-D3a1-01两例**后交定点回核；当前为**保留，不需先返修产品**。D3a2的PUB／CASH／REC／LIFE／READ／V021，D3b的同源A/B/C／预算／内存／FT04成本，以及D4均未由本审执行或验收。旧性能限制、生命周期／方法覆盖限制及原生／真人／Windows边界继续在案；不得以本轮功能计数替代后续门禁。本审不自行关闭、合并、放行M2或开游戏复跑。
