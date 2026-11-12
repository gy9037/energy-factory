# FT-03 修复版定点复验

2026-10-15，独立验收 Codex；对象：交付 `5df0151`、源/包 `2253b7471f3fe63d89ff5cd160883bb0f3636657`、测试修订 `6fb909c6421e0027ad49d12903b928af303452c7`。仅定点复验原评审的三处契约缺口及回归。

**结论：保留，不能回报无保留的“FT-03 修复版定点通过”。F03-01、F03-03 闭合；F03-02 原结构与关系反例已修复，但仍有一项低严重度金额下界残留。** 不自行关闭 FT-03。被验资料、包、产品、旧证据未改，无 commit/PR，未操作现存游戏实例，未读取默认档内容。

## 已验证

- 新证据 `run-20261014T1745Z` 索引 **173/173** 全量 SHA256 相符；规范化索引的 `./` 后，固定提交的174文件恰为173条加索引，固定字节全部一致。
- ZIP SHA256 `2fc581c68ceb08a46dda65699246da74b9f0389acd6e0c03481d5f571175f7ad`，7成员与解包相等；可执行 `aef26c5e6f7db7ea5d7170326f54fddf6439adccfc2480c6829d383821e151fa`；PCK `d23e200e7e2b24794ba3614d9dec4b85b51feaafc4b35c0df0eef28f116cd27a`，52项实际数据MD5正确，五JSON等于固定源，无builds/tests/docs泄漏。旧bda18fe ZIP仍为原哈希；作者归档的旧PCK两组对照与本会话上轮原结果，经仅路径/隔离文件时间戳归一化后 **2/2 相同**。
- 临时固定源码快照及新实际 PCK 独立复跑 model，分别 **363/0、363/0**，exit=0，墙钟14.113/14.525s。已交 UI188/0、FT04 171/0及两份作者model363/0的结果行数/逐条ok独立核实，未冒称本次再跑UI/FT04。363项包括原247，以及链接29、追赶47、版本9和其余数字边界回归。
- 所有独立运行均headless、临时HOME、新verification-dir、固定FT02预启动守卫；PCK用同版本编辑器引擎＋main-pack＋外部脚本，不冒称模板二进制人工操作。P4默认树39节点mode/size/mtime_ns前后相等，F1默认目录仍不存在。模型故意坏JSON报错及环境系统CA查询诊断保留，未当作业务失败。

| 原项 | 定点结果 |
| --- | --- |
| F03-01 根内链接 | **闭合（本例/已测平台范围）**。原world文件链接不再读入根外档：blocked、locked=false、world_seq=null；原quarantine目录链接不再搬坏代到根外：readonly、outside_files=[]。源码落实扫描及各I/O守卫；回归覆盖文件/目录/悬空链接、锁/owner/pending、打开后的提交目标与清理链接。Windows junction和检查后替换路径竞态仍不在本次已验范围；后者是合同已排除的TOCTOU，不作为新增返修。 |
| F03-03 未来/不匹配版本 | **闭合**。schema2含新增小数字段时返回future，Session blocked、建造拒绝、无quarantine、新代；world1/2原地保留。源码在本版全payload数字/键校验前识别最小身份；版本回归9项通过。 |
| F03-02 追赶载入 | **原关系反例闭合，范围残留待修**。缺键档拒绝；按本版13键补齐的target86400/credit1000档明确按target/额度关系拒绝；有效完整job对照valid。47项回归与源码覆盖键集、编号、额度/截断/进度/锚/报告。旧探针的短名rep_coins被键集拒绝，不以这条替代关系测试；本版键名与FT02模型短名的文档映射由PM确认。残留见下。 |

## 唯一残留：F03-02 金额下界（低，已验证）

固定 [world.gd](../product/energy-factory-formal-f1/src/formal/model/world.gd) 第285–288行用 `absi(m["v"]) > MONEY_ABS`，声明 `MONEY_ABS=2^62`。从全部键/关系正确的C0对照（job1、next_job2、target1、credit1000、anchor0）仅把 `catchup.rep_coins_uC` 改为规范字符串 **`"-9223372036854775808"`**，即−2^63；源码与实际新PCK均得到 `World.validate=[]`、`Codec.decode.kind="valid"`，对照金额0亦valid。金额绝对值明显超过2^62，违反该修复声称的范围及FT02最低校验要求。本轮未消费该报告金额，不猜测下游损失，也无证据表明正常游戏自然产生此值。

原因推断：最小int64的绝对值不可在int64表示，使用absi做范围判定绕过下界。**最小完成判据：**直接检查 `v < -MONEY_ABS or v > MONEY_ABS` 等不溢出的上下界；补−2^63、±2^62合法、两侧越界，并覆盖共享金额字段。新固定源/PCK确认该档invalid，正常job/report仍valid后可定点闭合，不必重开整轮审查。

独立原始记录：`/private/tmp/ft03fix-ft04-independent-ojc_9gq_/`；`probes.gd`保留原反例并新增完整键对照/关系及金额范围例；`probe-results.json`、`package-probe-results.json`、`fix-model-source/`、`fix-model-package/`、`ft03-artifact-audit.json`与默认元数据文件承载实际结果。未提交这些临时文件。原评审未测的真实OS输入、实窗合法释放、Q05和M1守护继续保留，本次不扩审它们。
