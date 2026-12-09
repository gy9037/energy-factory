# PUB-D IR-PUBD-01／P2 定点补交（已实现／待独立回核）

执行登记：开发-Codex（临时），GPT-6.1-Sol xhigh；session `term_0facade5-de10-4e10-928c-00c1d2e35a05`。运行时档位无独立核实字段。2026-10-20。无PR、push、合并或M2导出。

依据研究根 `research/2026-10-20-FT08-stage-d-d3a2-1a-pub-d-review.md` IR-PUBD-01及统筹本轮定点授权。结果为**本项实现及补证完成，交Codex独立回核**；未自行验收关闭PUB-D／PUB／Stage D／FT-08／M2。

## 固定源与最小改动

| 对象 | 固定身份／范围 |
| --- | --- |
| 原PUB-D交付 | `8c8485b39e3966b9a01123d63241037128317c37`；原报告13,418B／`d70ad32b933144db27db2c5c7448f16716be5ca202d8773bdd644b2ba39c6646`及批准计划30,673B／`98d60551bc9ca172f710d21021686ea79ba11acd7153183dba4bb32bfe8c712c`均未改 |
| 回归测试先行／修前源 | `1556a978`；新增 `tests/formal/ft08_pub_d_packed_runner.gd`及本补交报告草稿，产品保持旧字节 |
| 产品修复／最终运行源 | `498dcbbb4c2431bcf51c0095826ed58a5bd5a54d`；同一测试未再修改，无overlay |
| 产品差异 | 相对8c8485b3只有 `src/formal/ui/information_projection.gd:44` 一行：Array仍 `duplicate(true)`，白名单三类Packed改用无参 `duplicate()` |

普通Array继续嵌套深复制；三类Packed的类型、值和互不影响由引擎原生复制负责。未改变白名单、Result、public DTO键／类型／参数／values／状态枚举、经营、价格、保存、Codec、WorldStore、模型、五JSON、其他产品文件或P3。完整产品diff见修后run的 `product-ir01.diff`。

## 新run与实际结果

证据根均为产品 `docs/verification/evidence/ft08/`。

| run | 固定源／执行 | 结论 |
| --- | --- | --- |
| `run-20261019T181128Z-pubd-ir01-red` | 1556a978；prepare／parse通过，packed 59/2 | **修前FAIL、final=false原样保留**。Array正控先完成；首个PackedInt32Array在 `_copy_arrays:44` 报 `Expected 0 argument(s)`，`script_error_stop=true`、无watchdog；Int64/String未继续执行，不将其记失败或已测 |
| `run-20261019T181348Z-pubd-ir01` | 498dcbbb；prepare／parse及六job串行通过 | **836/0，final PASS**；各job见下表，无不相关全组运行 |

| 修后job | 检查／失败 | 主证据 |
| --- | --- | --- |
| packed | **97/0** | 四类真实报告等值适配、原产品try_seal／publish／selected、类型／值／双向无别名；Array嵌套深复制；结构负控 |
| s0 | **117/0** | 无缓存封存失败→unavailable；清故障／零tick命令仍不补造，下一真实经营步封存恢复 |
| s1 | **163/0** | 热缓存跨连续封存失败保留原sample0／values并stale；下一真实步sample3恢复valid |
| p0 | **65/0** | 无缓存查询失败→unavailable；清故障重读当前封存sample0，同t1不新增业务即恢复 |
| p1 | **125/0** | 原缓存stale；后续publish替换并清cache；清查询故障只读最新sample2／t3 |
| default | **269/0** | 历史健康G1 DTO、默认两开关false、缺槽／短数组／错发布边界负控、原PUB-N/G/S真实回归 |

检查数按本轮原件记录；旧八组不重写、不与本轮计数合并为同源全组PASS。compile-only不计业务检查。运行均4.484–5.307秒量级，此为驱动wall记录，**不是性能验收**。

## 正控与oracle边界

由合法保存boot的真实Session发布一经营步，得到原报告 `t=0`、G1 id1出力24000mE、产热1000mH、总冷却1000mH、余热0、寿命599000ms，C1邻接索引 `[[0]]`。不伪造job、queue、预测或期望DTO。

四个适配器各自从真实报告深副本开始：Array不转换；Int32／Int64只把 `heat.ids` 转为等值Packed；String只把 `heat.status` 转为等值PackedString。引擎先验证整个报告JSON值等同，再调用真实 `try_seal`，核实际复制容器类型和值；真实内部publish／selected与原健康DTO对照。仅修改适配器源／独立封存副本，各方向互不影响；真实Session的world、last_step、已发布source保持原值。Array另将嵌套c_adj元素分别改900003／900004，证明仍保留deep语义。原值、sealed-before、类型标签、两向改值及DTO均在 `packed-01/cases.json`。

缺 `heat.out` 返回 `SEAL_INPUT_INVALID`；独立封存适配器的out空数组触发 `PROJECT_INPUT_INVALID`。这些负控每个容器子例后使用新鲜普通Array报告运行，共各四次；不冒称四种容器的全部非法数据矩阵。default另保留错world_t的 `PUBLISH_ID_MISMATCH`。测试未给产品注入stale/unavailable成品DTO。

先跑修前原代码明确区分三项假设：Packed API参数不兼容／转换破坏值／真实源或发布边界错误。实际Array先完成、等值判据通过、Packed复制参数报错，定位第一项；修后同一测试四类均通过。

## 观察器、保护、原件与审计

六job共**9个required mounts**，绑定／真实基类／health／最终硬门均通过；归档JSONL与mount trace逐条一致，共**12行**（含drain，不冒称12行entry/exit或十方法全动态覆盖）。packed只读适配器子例trace为空属实际未发业务命令；真实经营步仍由原Session执行。完整方法覆盖不扩称。

真实App路径、原启动守卫hash `9c969b4d…93330`、source archive、无overlay、输入只读、651份匹配MD5纹理缓存、每次前后游戏互斥clear及HOME canary均见固定输入／argv／保护记录。默认档仅核lstat元数据，内容未读写；新红绿run各自before/after／final元数据与watched OS路径相等。未运行native、CGEvent、真人或Windows。

**44个旧run／4272个旧索引成员**全量大小／SHA不变，包括原PUB-D八组、parse FAIL、default 265/5及原final=false、原PUB/CASH/REC失败。`drivers/audit_ir01.py`复核固定Git／新源输入／原件／容器数据／观察器／恢复时点／PNG头，最终 **7226/0 PASS**，是执行者归档审计，不是独立验收。

归档审计首轮有一项错误预期：把封存h与含额外 `rounds/errors` 的完整热报告直接全字典比较；14个实际复制槽值均一致。已保留 `audit-01-fail.json`，审计改为固定14槽的集合与逐值相等，不改产品／引擎测试／原结果。该失败与引擎836/0分层记录。

新run保留**5份1280×720 PNG文件**（S0／P0不可用图字节相同，非五个不同图像）。执行者只目视 `s0-01/screens/D-S0-recovered.png` 与 `s1-01/screens/D-S1-stale.png` 两图：前者t2/sample1有效；后者当前t3/sample0明确旧实绩及派生暂不可用。其余只作生成／PNG头及哈希核对，不扩称完整UI矩阵。

## 回核入口与剩余

从修后run `README.md`开始，读 `fixed-input.json`、`product-ir01.diff`、`packed-01/cases.json`／`result.json`、四恢复job的 `pub-d-snapshots.json`、default原件、`final-integrity.json`、`audit-ir01.json`及两run `SHA256SUMS.json`。新driver的prepare不覆盖固定输入，审阅者勿在原run重跑。

本补交交Codex核 IR-PUBD-01；独立回核通过前PUB-D／PUB整体／Stage D／FT-08／M2均不通过。原identity/readers/boundary八组中未受影响部分仍按旧限定证据承接，本轮未机械重跑。P3不修。REC checkpoint `0ef77b86` 保留首轮151/2与zero3600 r2 153/0／final PASS；zero7201/cash7201/tailw/tailr/tailn仍待跑，未扩LIFE／READ／V021／D3b／D4。
