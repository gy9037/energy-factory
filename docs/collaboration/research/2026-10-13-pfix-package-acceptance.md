# A1–A5 修复包证据链独立验收

日期：2026-10-13。结论：**有保留**。固定包身份、12行运行记录、pck成员及固定提交边界核对通过；E0事故/作废/隔离重导记录成立，但其默认目录内容与部分子目录未变的结论须收窄为元数据证据范围。本报告不判A1–A5行为最终通过。

固定源码：`f54e9fdee0ed692a3b81510c05b015f63e13f5f0`。证据提交：`914c765ff4255819d99bf4aadfc9de982b4a630a`，相对源码仅增加本批证据及关联P5-E1报告。证据绝对根：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-p5/docs/verification/evidence/pfix/run-20261013T1142Z/`，下称R。当前HEAD为914c765；本结论固定上述版本，不覆盖后续修复。

本会话未参与修复执行、PM复核或本批行为复测；具体模型/provider/session未由工具暴露，记unknown。只读检查包、固定源码和已有证据；未启动游戏、引擎或导出器，未访问真实默认存档内容。

独立核对结果：

| 对象 | 实际结果 |
| --- | --- |
| 最终ZIP | `product/energy-factory/builds/macos/EnergyFactoryP5-f54e9fd.zip`，65,582,586B；SHA256 `2ec4d1afb7433b393729910d967b93eba837a6cde1d59145f604b3b0fa4c1db5`；CRC检查通过 |
| 8成员 | ZIP与现有解包目录的文件集合、逐成员字节数/SHA256全部匹配 `R/build/package-manifest.txt`，无额外文件 |
| pck/二进制 | pck394,992B，SHA256 `27542fd7a350e1fc3f6f21d70feb561b4bf428b34cd06cc5cc18fee00d8f247a`；二进制 `dca3508963d6452368d0bd91bc87de3595a64f84011a2d739af80b5a28155500`，均符合LOCK及每轮输入锁 |
| 引擎/模板 | 现有编辑器SHA256 `c7cccbf8fb143e34e02fd6521e09be2c2b974f0d5db080b19071c9c570718ccf`；模板 `88df5e2e6fee99088699be66e6d42e4da4fb0c5619d054297d755a49558a4792`，与记录一致；pck头及运行日志版本为4.7.2 |
| 证据索引 | INDEX-SHA256SUMS的356项全量重算一致，无重复或未索引payload；含索引共357文件，与证据提交914c765的Git blob/集合全部一致。索引自身SHA256 `96a035591fa408307e97bc86e8b295deebf7862c8dc92736bf288ab9ed176027` |
| 12个case | RUN-TABLE、RUN-LOG与run.json集合/退出码一致；表内起止时刻对应run.json，wall与end−start一致；stdout/engine的结果及断言一致；232个out文件的集合/字节/SHA256全部匹配run.json |
| 隔离 | 12轮argv均有唯一独立verification-dir、正确用户参数分界、独立HOME与日志；输入包/引擎/脚本/参数文件哈希核对一致。12对默认目录元数据逐字节相同，isolated_home_files均为空；不将这些元数据提升为默认档内容校验 |

运行结果：11轮exit0；唯一exit1及唯一断言失败为 `E1-10/p5_theme_runner: override_not_persisted`，原失败保留。P5-E1.md:192的既有D5裁定与本轮一致：固定测试源码读取 `res://src/p5_main.gd`，实际pck无该原文、包含 `.gdc`。theme为30 PASS/1 FAIL，ui为38 PASS，d1为34 PASS；七组E1CHK分别33/14/44/75/166/73/64 PASS、0 FAIL。RUN-TABLE的P/F只统计E1CHK，P5普通PASS须看stdout；E1-08三个`E1FAIL`记录是write/verify/replace故障注入诊断，断言仍75/0，不另算测试失败。

pck名单：按[Godot 4.7.2固定读取器](https://raw.githubusercontent.com/godotengine/godot/4.7.2-stable/core/io/file_access_pack.cpp)的格式4目录结构只读解析实际pck，147项数据MD5均匹配。统一日志的`res://`前缀并排序后，实际新pck、实际351e7fc旧pck及两份导出名单逐行相同，无tests/docs/.tools/.standards。旧ZIP仍匹配其记录SHA256 `9a1240d021638bdd8d1ce89af569be166c8bb7fe2698357d9c5d95c90a5fdc14`，旧pck大小/哈希也符合旧manifest。

E0真实性与保留问题：

1. **已验证：事故和作废包没有被隐藏或混用。** `R/build-superseded-E0/`的命令未设置隔离HOME；记录11:42:40–11:43:49Z导出。保留ZIP实际存在，SHA256=`47d65183c8d0579296a2d7e97e1a7adefd6f72d7cae57368469b52a5686c0697`，8成员符合其manifest；与最终包只有二进制、pck、CodeResources三项不同，pck大小/名单相同。12轮输入哈希均锁最终包而非E0。重导脚本显式隔离HOME，其默认目录before/after元数据完全相同。
2. **中｜E0默认目录结论超过已有证据覆盖。** before只记录save/backup及5个日志文件，加默认目录自身mtime；after另列logs/objectdb_snapshots/shader_cache三目录。七个文件的大小/mtime均未变，根mtime从1791851809变1791891829，后者与E0结束同秒；但LOCK.md:68所称三个子目录大小/mtime不变缺少制作前对应行。元数据不能证明内容字节未改；采集脚本仅stat/find支持“采集未读内容”，不能证明引擎全过程没有内容访问。具体临时条目及内容副作用保持未知。建议收窄交接措辞并保留事故，不读取默认档补造内容证明。

固定边界：b7e291d→f54e9fd仅3文件、+234/−18，与LOCK一致；模型/规则/存档、assets、project.godot、export_presets均无改动。f54e9fd→914c765仅本pfix目录及关联P5-E1报告，原evidence/e1无差异。本轮开始时tracked无diff；收尾复核时同3文件出现后续未提交改动（p5_main、p5_view、p5_d1_runner），HEAD仍914c765，原3项untracked可见。按派发边界排除这些后续改动，不将本结论套用当前工作树；本批357证据文件与固定提交一致，未发现串入后续轮次。其他历史默认档事件及未跟踪文件的全过程不由Git记录证明。

交接与范围：本包为Mac debug、adhoc，11轮T2合成输入与1轮无输入模板运行按原范围记录；人工/Windows/A3–A5后续定点返修及两路行为复测仍另验。仅新增本报告，未改被验资料、产品、包或任务状态，无commit/PR/push/merge。产品结果为包/证据身份核对通过、E0影响范围保留；协作结果为失败原样留存、固定版本和事故分别记录。交统筹接收，本次为完成通知，无需回复。
