# REC IR-REC-01／P2 定点补交（已修复并补证／待独立回核）

开发-Codex（临时执行者）；登记 GPT-6.1-Sol xhigh／session `term_0facade5-de10-4e10-928c-00c1d2e35a05`，运行时档位无独立核实字段。2026-10-20。交Codex定点回核，**不自行验收REC／Stage D／FT-08／M2**。无PR、push、合并、包导出或发布。

依据用户明确IR-REC-01修复授权及研究根 `decisions/2026-10-20-ft08-rec-ir01-fix-approval.md`。承认原报告称待判观察的零秒episode清摘要是§6.3合同内P2；本补交修该缺陷，旧REC报告／151/2／r2 153/0／五job1068/0及audit初轮失败字节均不改。

## 身份与单文件改动

身份预检发现：派工及批准记录引用复核13,674B／`2d87c8df…a2e`，当前磁盘实际为**13,799B／SHA256 `f4110274dcb13fecb1cc2ef2913032f3898c0645d802a0704bbc3eb003f649b8`**。已在执行中告知统筹；没有声称二者哈希相同、没有修改或恢复研究根文件。实际文件IR01条款与本轮用户明确列出的修复范围一致，按明确授权执行；三个run均绑定实际字节及批准记录hash。实际复核／批准记录副本另留修后run `references/`，便于复核，不冒充13,674B原件。

| 对象 | 固定提交／事实 |
| --- | --- |
| 起点 | `9e6693e972c4249ec40f59389df81e831907b17d`，tracked clean；产品含498dcbbb |
| 首个提交 | `256731ff`：新定点测试＋本报告准备稿，产品未改 |
| 测试取点修正 | `099883ac`：保存真实恢复终点；若原通知仍有hint，由原frame消费并断言摘要保留，原无hint守卫不删 |
| 产品修复／最终运行源 | **`efc289de5af9404de246831be949edcdefc9b5ab`**；12行新增／3行替换，仅 `src/formal/session/observations.gd` |

产品新增唯一内存槽 `_last_complete_recovery`。成功且完整的恢复在end时以完整已提交摘要替换该槽；现有 `recovery` 仍负责当前episode累计。尚无成功批时query保留旧完成来源，第一批成功后按当前真实累计显示；零步／无成功批结束回退最近完整摘要。`reset`清空槽是源码静态核实，本轮不冒称动态new_round／takeover已验。

这是**一个历史摘要槽＋原当前episode**，不是第二份历史表／环或逐tick缓存。槽包含固定7×14分类、六场计数、两账户及有限元数据；不引用world、逐tick报告、全局投影表或UI历史。原segment／gap分支、核心捕获／发布、经营时钟、Session／Commands／保存／Codec／WorldStore／模型／五JSON、公共DTO键／类型／参数／values结构／状态枚举均未改。`information_text.gd`未改，原运营页formatter继续读取非null recovery_summary；此处代码依赖静态核实，不声称新增运营页截图。

## 新run与红绿结果

均在 `docs/verification/evidence/ft08/`，固定源无overlay，先prepare／parse再运行；每次互斥／HOME／默认档保护不变。

| run | 源／执行 | 原始结论 |
| --- | --- | --- |
| `run-20261019T185512Z-rec-ir01-red` | 256731ff，prepare／parse PASS | **26/2 FAIL、final=false保留**。已ready/T3600，新增无hint守卫先失败；由完整谓词与记录可确定hint仍待处理，具体OS来源不扩称。尚未到目标摘要断言，不算目标P2已复现 |
| `run-20261019T185822Z-rec-ir01-red-r2` | 099883ac，prepare／parse PASS | **34/2 FAIL、final=false保留**。实际3600完整摘要→原Main通知／零credit→summary null，world及账户／发布边界未变，准确命中目标；停止后续链 |
| `run-20261019T190033Z-rec-ir01` | efc289de；prepare／parse PASS | **六job1160/0、final PASS**；定点测试与红r2逐字相同，只改产品，未靠更改期望转绿 |

| 修后job | 检查／失败 | driver wall秒 |
| --- | --- | --- |
| ir01 | **92/0** | 29.812 |
| zero7201 | **158/0** | 18.909 |
| cash7201 | **166/0** | 19.974 |
| tailw | **248/0** | 18.505 |
| tailr | **248/0** | 17.449 |
| tailn | **248/0** | 18.140 |

compile-only不计业务检查。normal五job仍1068/0；原runner／oracle／Store、Observations、Main探针与上一批逐字相同，六job同一产品／测试源。未机械重跑旧zero3600 job；新定点自身真实完成3600现金恢复及下一7201恢复。wall是带测试I/O的执行记录，不是D3b性能或内存门禁。

## 定点实际来源／账户／替换

合法参考链由真实Commands建种子、实际保存boot；原Session.frame／原OperatingStep完成现金3600恢复。前600步收入**448200000µC／360000000µRP**，随后机组自然耗尽、零流，无维修／救助／破产。初始2000000000µC／0，closing **2448200000µC／360000000µRP**。

| 取点 | world t／当前episode序号 | 公开summary可信来源／实际内容 |
| --- | --- | --- |
| full3600 | 3600／3 | episode3；[0,3600]、完整3600，原非零分类和opening／closing |
| 原零credit入口后 | 3600／4 | **仍episode3，逐值相同**；零capture／commit／accept，原world、账户、pub／segment／online窗不变 |
| 原结果卡关闭后再次零credit | 3600／5 | **仍episode3**，两读者一致、不take、不清统计 |
| 下一实际恢复C0 | 3600／6 | 尚无成功批，仍episode3，不把空的新episode覆盖历史 |
| 实际第一／第二／尾批接纳后 | 7200／10800／10801，episode6 | **改为episode6**；起点3600，累计3600／7200／7201，只取原Store成功提交边界 |
| 新完整7201 | 10801／6 | [3600,10801]、完整7201；本次分类全零，opening／closing均旧closing，没有把上次448.2C重复带入 |
| 再次零credit | 10801／7 | **仍episode6**，没有回流旧episode3 |
| 下一真实online／第二张卡关闭 | 10802／7 | n=1／source=online，仍保留episode6完整7201摘要 |

原入口采用 **Node.notification(APPLICATION_FOCUS_IN)→真实Main._notification→原Session.frame**。这是合成应用通知，不称真人、native HID或实际OS焦点事件。测试不直接赋／清resume_hint、_to、job、queue或summary。初轮取点修正只让真实frame消费已有通知并检查保留，原守卫和摘要断言均在。

两张真实Main结果卡分别完整3600（+448.2C／+360RP）和新的7201（0／0），Main为唯一take方；两个观察读者只读，不消费通知／修改world。关闭仅隐藏卡；随后旧／最新摘要保持。定点10802个真实capture＝3600＋7201恢复＋1online，零credit没有假tick；加normal 36010行，共**46812行**逐tick原值／source／serial／整数账户／分类／phase全部核对一致。

## 回归、保护与归档

normal zero7201／cash7201再次验证3600/3600/1批成功后accept、7201完整合计、在线n0→1、双读／完整Main卡。三tail各独立fresh mount，原write／readback／rename=absent末批故障均**首次＋10次retry失败，再清故障一次成功**：12次末批commit、11失败＋1成功；7200已发布边界／7201候选／侧车serial／双钟／writer冻结，不重捕获或重复记账。旧断言不删，rename=done仍归V021未跑。

六job共**6个required mounts**健康绑定／真实基类／最终硬门通过，**66行请求trace**为normal三tail的33对真实retry entry/exit。定点及正常只读／经营路径不伪造十方法覆盖；原P3不改，探针记录在容量内。

原guard hash `9c969b4d…93330`、真实Godot App路径／SHA、独立verification-dir及日志、每job前后游戏互斥clear、HOME拒读写canary、默认目录仅lstat metadata、输入完整性／只读、651份匹配MD5纹理缓存均在归档。三个run final保护均成立，两个红run仍final FAIL。未读写默认／用户档内容，未native／真人／Windows，也不声称完整系统调用追踪。

作者归档自查：`drivers/audit_normal.py` **6291/0**（normal、固定源、47旧索引），`drivers/audit_ir01.py` **2895/0**（两红原件、目标反例、来源替换、10802行与两卡）；合并是**执行者自查9186/0**，不替代独立审查。新自查无失败；旧audit初轮失败原件未动。**47旧run／4693旧索引成员**全量大小／SHA不变，包括151/2、r2 153/0、五job1068/0及所有旧FAIL。

新绿run留**7份PNG文件、5种不同字节图像**（三tail图相同），实际目视只新定点的retained3600／replaced7201两张结果卡；normal图只头／SHA核对且与上一批相同，不称全图目视或完整UI矩阵。运营页新截图未单独取证，数据保留和原formatter依赖按上述DTO／源码证明。

另留六份本run隔离合成最新generation副本，payload SHA通过且新增内存槽未入payload；不将其称用户／默认档或全保存故障矩阵。每run独立SHA256SUMS索引，源码／import cache／可再生成inputs／原scratch不入提交；原argv、manifest、参考生成器及六份合成保存副本可移机核对，路径依赖先核，不把路径错误算产品失败。

## 交接

从新绿run `README.md`→`fixed-input.json`／`rec-ir01-approval-binding.json`／`scope-preflight.json`→`product-rec.diff`→`ir01-01/cases.json`／`ticks.jsonl`／`result.json`→两卡→normal五job→`final-integrity.json`／两个audit／三个run的`SHA256SUMS.json`复核。原目录不可重跑覆盖。

本项实现与证据完成，交Codex回核IR-REC-01；**未自行将P2／REC／Stage D／FT-08／M2关闭**。旧“零秒清空为待定观察”的口径由本P2修复补交承接，但关闭仍等独立结论。第二历史表、公共DTO／保存／经营改动均未发生；LIFE／READ／V021全集、D3b／D4、全局性能／内存、native／真人／Windows、M2包均不因本次通过。新增一个摘要槽的成本留待最终源D3b量测，不拿runner wall或常量槽数冒充内存门禁。
