# REC IR-REC-01-R1／P2 补交（已修复补证／待独立回核）

开发-Codex（临时执行者），登记GPT-6.1-Sol xhigh／session `term_0facade5-de10-4e10-928c-00c1d2e35a05`；运行时档位无独立核实字段。2026-10-20。交Codex回核，不自行关闭R1／REC／Stage D／FT-08／M2；无PR、push、合并、发布或出包。

## 依据、身份与边界

按本轮用户明确R1派工及研究根 `decisions/2026-10-20-ft08-rec-ir01-fix-approval.md` 的R1追加执行。当前批准记录**2466B／SHA `bc8b7bec830afac379965597ca76c2b794c4741574e956a1f496b28124ca9a54`**；回核实际**13213B／`11a442a90bb840c4980095257a603042fa701ed1c06851309c638a818f386183`**，与派工13210B／f08f2628…97cd不同，已在执行中告知，按实际字节绑定并留references副本；不声称身份匹配、不改研究根原件。修复范围逐项依据用户本轮明确授权及当前R1追加，未扩展合同。

| 对象 | 固定身份 |
| --- | --- |
| 起点 | `0436f1a2279333e69df36b398c12e3f1b038f260`，tracked clean |
| 测试先行 | `6f044171`：新增R1 runner／本报告准备稿，产品未改 |
| 产品修复／最终运行源 | **`88eb781128dbb8a40ae64426c79bc59883eee646`**；仅 `src/formal/session/observations.gd` **+7/−3** |

新增一个内部布尔 `_recovery_committed`，不是历史表／DTO键。reset及新begin置false（原in_recovery guard保留，retry不重置已有episode）；非空recovery包进入原accept、在valid分支之前置true，因为该入口在业务实际保存之后。C0空包不置位。view/end用此标志判历史回退，已提交但core无效的B保留自身来源、committed_t及complete=false，不更新last complete；纯零credit仍回退原完整摘要。

原invalid分支的gap／余额／committed_t、可信分类不累计、原segment处理、经营／Session／Commands／保存／Codec／WorldStore／模型／五JSON、公共DTO键／类型／参数／values结构／状态枚举均未改。没有第二历史表，没有改文本文件，没有清hint、手填summary、改原包valid或删断言。完整R1产品diff见新绿run `product-rec.diff`。reset布尔由源码静态核实，本轮不冒称动态LIFE全组通过。

## 原件与七job结果

证据根为 `docs/verification/evidence/ft08/`。

| run | 源／执行 | 实际结论 |
| --- | --- | --- |
| `run-20261019T192222Z-rec-r1-red` | 6f044171；prepare | **PREPARE ABORT保留**，未启动引擎／parser／业务job、无fixed-input／final。复用驱动还绑定上轮批准hash088a…，而根记录已追加R1；不是产品或测试失败 |
| `run-20261019T192407Z-rec-r1-red-r2` | 6f044171；只更正driver批准原件绑定 | prepare／parse PASS；**r1 40/2 FAIL、final=false保留**，目标反例命中 |
| `run-20261019T192559Z-rec-r1` | 88eb7811；无overlay | prepare／parse及**七job1208/0、final PASS**；R1红绿测试逐字相同，仅产品修复转绿 |

| 新绿job | 检查／失败 | 实际driver wall秒 |
| --- | --- | --- |
| r1 | **48/0** | 4.501 |
| ir01 | **92/0** | 28.891 |
| zero7201 | **158/0** | 19.069 |
| cash7201 | **166/0** | 20.810 |
| tailw | **248/0** | 20.360 |
| tailr | **248/0** | 19.037 |
| tailn | **248/0** | 19.790 |

compile-only不计业务数。原92/0完整3600／7201零credit替换链及normal五job1068/0在同一新源复跑，原文件／断言均未改；不拿旧绿结果混作本轮通过。原budget_us=8000未变，wall不是D3b性能或内存门禁。

## 新R1反例与独立整数期望

新runner真实Commands建合法现金链、保存boot、原Session.frame完成**A完整6秒**。用短A使B一秒的真实账户变化明显可辨；原完整3600／7201链由独立ir01 job保留，未缩小或替代。固定JSON下研究优先：每步售18E×0.05C=900000µC，科研6E×0.10RP=600000µRP。

A摘要complete=true、simulated_ticks=6、售5400000µC／研3600000µRP；从2000000000µC／0到**2005400000µC／3600000µRP**。随后仅开既有fail_core_for_test，经Node.notification(APPLICATION_FOCUS_IN)→原Main→原Session.frame进行**B真实一秒恢复**。合成通知不称真人／native或真实OS焦点；不直接赋hint／状态／job／queue。

B原C0及一秒批均真实成功commit，原Codec直接读隔离generation为valid，decoded world逐值等于已发布world：**T7、checkpoint7、2006300000µC／4200000µRP**。该原字节副本在红绿各自 `r1-01/B-committed-generation.json`，不是测试提供的成功world。B包ticks=1／valid=false，根status及core_status仍gap、理由OBS_GAP。七个实际capture中前六valid、第七invalid；经营收入／RP仍按原模型增加。

| 取点 | 修前实际 | 修后实际 |
| --- | --- | --- |
| A完成 | episode3，6秒完整，真实分类／账户 | 相同 |
| B业务保存后accept与结束 | 根gap、worldT7正确，但summary回成A episode3／complete=true／committed_t6 | **B episode4／complete=false／committed_t7**，两读者及ready结束状态均明确B |
| B账户／分类 | A旧摘要会遮蔽本次恢复级事实 | B opening为A closing；closing为实际T7账户；by_scope仍默认零、simulated_ticks0，明确不完整，不据余额差伪造收入 |

B的`t_begin=t_end=6`仍表示既有故障屏障未接纳可信统计区间；**committed_t=7**表示业务已提交到7，不能把simulated_ticks0解释成业务未运行。修复没有把t_end或统计tick伪改成7／1。accept-time与end后的B摘要一致，根gap优先级、保存、金额未改。红run40/2唯一业务失败是“B保留当前不完整”，另一个是runner完成门；保存与根gap等前置已通过，不把它们误判失败。

## 保留链、tail与保护

原ir01 92/0再次证明：A完整3600→原入口零credit两次仍保留旧来源／分类／账户→下一7201按成功三批替换累计→再零credit保留新来源→真实online及两卡关闭不清统计。normal 1068/0仍证明完整7201、零／现金、在线n0→1、双读／完整Main卡。三tail各fresh mount，write／readback／rename=absent末批**11次失败提交＋1成功**，候选／侧车serial／双钟／writer冻结、无重捕获或重复记账，原判据保留；不扩称rename=done。

共**7个required mounts**绑定／真实基类／health／最终硬门通过，66行请求trace仍是三tail33对retry entry/exit；R1／ir01只读和经营步不伪造十方法覆盖。原P3不改。绿run逐tick合计**46819行**（R1 7＋ir01 10802＋normal 36010）；R1分类无效不等于经营金额为零，两者在原流分别记录。

原启动guard hash9c969b4d…93330、真实App路径／SHA、独立verification-dir和日志、每job前后游戏互斥clear、HOME拒读写canary、默认目录仅lstat metadata／内容不读写、输入完整性／只读及651份匹配MD5纹理缓存均在归档。成功prepare的红绿各自final保护通过，红final仍false；首个prepare abort无引擎，不伪造其运行保护记录或final。

作者自查 `audit_normal.py` **6595/0**、`audit_ir01_regression.py` **2895/0**、`audit_r1.py` **33/0**，合计**9523/0**（含重叠归档核对，不称互不重叠的独立测试）。它们是执行者自查，不是独立验收。**50旧run／4993旧成员**全量大小／SHA未变：151/2、r2 153/0、1068/0、旧IR01红绿／1160及旧audit失败全部保留。旧REC／IR01固定报告未改，执行者未修改研究根文件；只有新批准记录的当前绑定追加进入新run。

本轮沿用ir01／normal的七份结果卡PNG，5种字节图像，头／hash核对且与上轮相同；未新增B运营页截图、不声称B页面目视、完整UI矩阵、native／真人或Windows。原formatter对complete=false的“统计不完整”分支未改，B数据来源由上述真实DTO／源码证明。

## 回核与剩余

新绿run `README.md`→`fixed-input.json`／`rec-r1-binding.json`／scope→`product-rec.diff`→`r1-01/cases.json`的R1-save-and-gap及最后stages／7行ticks／B原generation→原92及五normal→final／三audit／三个run的SHA256SUMS。references封存实际回核与R1批准，身份差异、首个prepare abort均如实留证；不要在旧目录重跑覆盖。

交Codex回核IR-REC-01-R1，**不自行关闭P2／REC／Stage D／FT-08／M2**。没有公共键、保存／模型或第二历史表改动；LIFE／READ／V021全组、D3b／D4、性能／内存、native／真人／Windows及M2包均未运行或放行。布尔与原摘要槽的成本仍留最终源D3b核查，不拿常量结构或runner wall声称门禁通过。
