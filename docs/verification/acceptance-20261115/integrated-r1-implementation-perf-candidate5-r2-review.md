# PERF C5r2：逐秒稀疏观测累计候选（独审通过，已整合局部修复）

执行者 `/root/acceptance_fixes`；继承 Codex（精确后端未暴露），session见source.json。原产品stage4现已叠加本C5r2五文件，integration.json记录独审后逐文件哈希守卫整合；冻结候选runtime和5文件精确hash/patch在source.json、candidate.patch，post-checks.json确认运行后源码未变、原Observations全文仍是候选文件逐字节前缀。

## 改动与边界

原Session.Observations仍指原基类。仅恢复循环由旧capture_step→batch_add临时完整98-cell cash组合，改为同基类新增capture_recovery逐tick构造真实事件、固定枚举顺序稀疏累计；原capture_step/batch_add及原reference不改。保留0事件、canonical校验、每tick实际invalid、串号、采样、metrics/class守恒、field_ticks、first serial、opening/closing、short-circuit累计、最终sealed与保存发布顺序。没有跨秒跳算/预算变更/去校验/FT06 before浅化。

测试透明hook在真实新路径完成有效性/metrics后记录实际cells/valid/fields/serial，原生产hook为空。测试helper只将真实cells展开成原日志形状，不调用旧capture或重新判valid；Rec/Pub探针因此继续实际观测新入口。C5r1换子类导致原probe基类身份与入口缺失，已用同compatibility-probe真实复现7 SCRIPT ERROR；r1不整合。r2基线/候选14/0并保留原始逐tick日志，验证第7tick真实core失效仍保存业务而显式gap、实际serial与publication顺序。

## 已执行

- valid-differential：实际r2 Obs分别独立实例运行旧reference与新入口，4912/0；正常到0收益720tick、援助、多场地、故障flag、enabled切换、逐tick完整batch/serial/原输入/最终seal。Prototype符号已直接指实际res://base，不使用旧实验子类。
- capture-edges：73/0，实际入口覆盖非法before/after coin/RP、原invalid-before+empty-after非理想true、单cell64→65溢出、逆序输入但固定enum先overflow再抵消、metrics不守恒、unknown scope部分cash、有效→无效→有效完整batch仍推进fields/time但停止cash、完整合法cash目标晚cell溢出保留早cell成功写入。**不签任意malformed内部batch缺结构的通用等价。**
- r3_recovery_equivalence 原scrub未扩大，新当前基线与候选2h/8h/broken/26h cap/budget0，五个完整JSON逐字节相同；equivalence.json和每向量原始文件/hash/argv/实际执行日志保存。
- 原故障suite基线/候选串行：FT04 176/0，FT05 S1 247/0，FT06 K4b 97/0，K4c 92/0，Progress 351/0，FT08 observation74/0。所有case/name/ok逐项一致，checks>0、每进程exit0、零SCRIPT ERROR；fault-comparison.json。此矩阵不是整库全部测试。
- 原FT08 IR-REC-01-R1：基线/候选各48/0，未改原runner，Python原独立整数oracle生成；实际Main→Session→Store→透明Rec，两读者/7tick/无效B已提交存档/gap等。该job无需截图等待，实际headless，无GPU图与真实OS焦点证明；完整argv/result/ticks在baseline-rec-r1、candidate-rec-r1。

所有测试错误保留：attempt1 inline lambda使start未运行；attempt2 JSONfloat比较和两个不同日志probe互adopt错误假设；attempt3未计resume原有空accept。最终probe基线/候选均通过，不把这些测试错误记产品缺陷。

## 性能证据及未完成

8h ABBA四输出同9e471…；baseline CPU11.106/10.747s，candidate9.643/10.347s，CPU均值下降8.52%。wall baseline11.805/11.004s，candidate9.770/15.880s，后者明显波动；未保存开跑前quiet-host证明，不宣称稳定wall收益，详screen8-comparison.json。与C5r1之前CPU约14%不同，不能选择性沿用最好数值。

原生off8/off24及原3000ms判据尚未通过，目标仍未达；性能未完成。audit/perf-candidate5-r2-review.md/json独审未发现合法Session-owned batch范围返修项；按既有授权已整合这5文件。受控原生复测与最终目标仍未完成，后续继续主热点优化。未commit/push，无新PR；parent PR16不含本候选。
