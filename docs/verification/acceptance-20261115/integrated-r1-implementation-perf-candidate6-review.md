# PERF C6 flow纯函数缓存候选（独审通过，已整合局部改进）

唯一执行者 `/root/acceptance_fixes`，基于冻结已审C5r2；source.json固定路径/hash，candidate.patch仅flow.gd新增有界6场地缓存，原route完整主体改名route_uncached保留。产品现已按单文件before hash守卫叠加C6，见integration.json。

## 契约

比较完整实际gather输入（包括所有嵌套值），miss保存输入与结果的深副本；hit返回新的结果深副本，调用者不能污染cache，不跨用可变旧report。只缓存F01至F06最多6项，未知field调用原函数。重算gather、每tick Flow.check、热量、进度、故障、时间、保存、观察都未更改。缓存跨Session的重复输入必须仍完全相等才命中；不同目录/科技派生值已含在完整input中。该范围针对实际canonical primitive gather输入，不把错误结构/脚本异常接口作通用兼容承诺。

## 已执行

- research prototype 397/0（49变体）后实际candidate直接 route vs route_uncached再397/0；完整结果/原check诊断同，重复调用，改返回值不污染下次、改原输入不读取旧值，容量<=6。原生计时30k复杂gather输入旧564/537ms、prototype214/222ms只是局部实验，非完整产品提速百分比。
- 原ft04_model_runner基线C5r2与C6各258/0、实际exit0零SCRIPT ERROR；覆盖独立flow/heat参考、随机world、维修/热/储能/燃气等原断言。
- 五完整r3_recovery_equivalence：2h/8h/broken/26h cap/budget0全部字节相同，原scrub未扩大。equivalence.json及每原始result/argv/execution保留。
- 六保存/进度/观察故障suite已实际完成：FT04 176/0、FT05 S1 247/0、FT06 K4b97/0、K4c92/0、Progress351/0、FT08 observation74/0；基线C5r2与C6均exit0零SCRIPT ERROR，case/name/ok逐项相同，fault-comparison.json与真实execution保存。

## 性能限制

8hABBA四完整JSON同9e471…；C5r2基线CPU9.459/10.549s，C6 9.053/9.425s，均值增量下降7.64%。wall基线9.771/14.648s，候选9.352/9.789s；host波动明显，未保存pre-run quiet-host证明。另broken向量CPU候选10.529s稍高于基线10.283s，不宣称所有场景都更快。原生3000ms目标仍未达到；这不是最终验收。

audit/perf-candidate6-review.md/json已完成独审：canonical gather/串行调用范围无必须返修项。无commit/push。C5r2已审整合单独记录，本C6现已独审后整合；原生性能验证仍待进行。

覆盖限定：397项直接使用F01/F02；六项上限为源码白名单证明，未声称六场地轮换或跨Session实测。out.has(gas_out)仅正常返回形状guard，不是Flow.check通过；原check仍逐tick执行。
