# C6 Flow 缓存独立审查

审查者 `/root/acceptance_audit`，2026-11-16。只读审查冻结源码及执行者原始执行证据；没有启动引擎、修改产品、整合或提交。候选 `.local/energy-factory-collaboration/acceptance-fixes-20261115/perf-candidate6-project`，基线为已审 C5r2 冻结 runtime。证据目录 `research/2026-11-15-acceptance-fixes/implementation/perf-candidate6/`；独立重算详同目录本报告配套 `audit/perf-candidate6-review.json`。

## 结论

**未发现当前 canonical gather 输入及串行调用范围内的必须返修问题，可受控整合复验。** 缓存复用的是完整输入的纯函数结果；不省略 gather、tick 检查、保存或观察。PERF 3000 ms 目标继续开放，本报告不签性能验收，也不宣称任意 malformed 输入通用等价。

## 源码与副作用边界（已验证）

独立比较冻结基线/候选 `src/tests/content/assets` 共 2484 文件，仅 `src/formal/model/flow.gd` 有差异。before `7193ce1e2688a55b65f3d7c0c764105392eecd2a34195424c66c9a091a0f1ee6`，after `116bde243567afb7965a88b7ec9d0595d8d5790a0daa6ebe1e5522adf0f87418`，均符合 source.json。移除新增 wrapper 并把 route_uncached 名字复原后，**整个 flow.gd 逐字节等于基线**，原 check 也完全保留。

- `flow.gd:118` 比较缓存 input 与完整 g，没有挑掉 phase、priority、price/demand、设备顺序、IDs、储能、效率、errors 等字段。不是散列比较，故不存在未处理的 hash 碰撞。多余字段会导致保守 miss。
- miss 在完成原 route 后深拷贝输入和输出入缓存；对 caller 返回原 out，与缓存输出不是同一个嵌套 Array。hit 返回新的 `duplicate(true)`，调用者修改旧 report 不会污染缓存。gather 只产生 primitive 字符串/整数及其 Array/Dictionary，当前没有 Object/Resource 引用逃过 deep duplicate 的问题。
- 仅固定 F01–F06 可以写缓存，每个 field 覆盖一项；其余 field 走原算法。源码没有其它写 `_route_cache` 的产品路径，最多 6 项。缓存结果的大小仍与当前场地合法设备规模相关，“6 项”不等于固定字节数。
- route_uncached（131 起）只读取 g，调用同文件确定性 apportion/_sum 和固定 KEYS3，无 Session/world/catalog 全局状态、时钟或随机输入。因此同场地来自另一个存档或不同内容目录，只要 gather 输出全同就应产生同结果；不同科技派生值/价格/IDs 已在 g 中，改变即 miss。这是**源码推断**，不是另做了跨 Session 场景操作。
- 调用点包括 `tick.gd:72–75`、`operating_step.gd:110–111、392–393` 的援助预测、`layout_dialog.gd:1174–1175` 的草稿预测，均先 gather。预览会替换同场地缓存项，但下一次真实 tick 会完整比较，不会沿用不同草稿结果。Tick 仍追加 g.errors 并执行 Flow.check 后才写世界；热、进度、时间、存储、Observations 文件均未改。
- 当前 src 未发现 Thread/WorkerThreadPool 的并发模型入口。本审查不承诺 static Dictionary 对未来并发写的安全性；若后来并行计算，需再处理同步/局部缓存。

## 证据覆盖（已核原始结果，不是重跑）

`route-differential.gd` 实际 preload 冻结候选 Flow；直接对其 route 与完整保留的 route_uncached，比对完整输出和 check 诊断。49 变体、397/0，argv 确指 C6 runtime。每个变体重复 3 次并污染返回 class_sold、cu_sold、添加 alien 字段；之后检查源输入未变，并修改输入 price 再与 uncached 比较。覆盖实际嵌套 primitive 叶变化，能够检出常见浅拷贝和旧值命中。

限定：该探针直接使用 F01/F02，`size <= 6` 是当前实例检查，不能说已经实测六场地轮换/跨 Session 生命周期；六项上限来自上面白名单源码证明。空数组增删/未知 field 任意 malformed 结构不是这 49 变体的完整穷举。无需为简单且已证明的上限推迟本候选，但不可扩大测试措辞。

原 `ft04_model_runner` 两边 258/0，258 行 id/name/ok 相同。原始 results 唯一差异是 M-17 计时 detail（1648.1 vs 1663.2 µs/step，bootstrap 96.3 vs 89.8）；不是语义差异，也不能称模型原始 JSON 全同。

五完整恢复向量 2h/8h/broken/26h cap/budget0 的 result.json **独立重算逐字节一致**；未扩 scrub。六故障套件 FT04 176、FT05 247、K4b 97、K4c 92、Progress 351、Observation 74 项，两边 0 FAIL，原始 results 所有行完全一致。所有本轮正式执行 execution.json exit0，stdout 无 SCRIPT ERROR。运行脚本/argv 与冻结源码及结果 hash 已记录在配套 JSON。

## 性能与错误域限制

8h ABBA 相对 C5r2：基线 CPU 9.459/10.549 s，C6 9.053/9.425 s，均值下降 7.64%；四次输出同 hash。wall 9.771/14.648 与 9.352/9.789 s，有明显 host 波动且无 pre-run quiet-host 证明。broken 候选 CPU 略慢；不据局部 30k route microbenchmark 宣称整产品数倍提速，不宣称所有场景都加速。原生 off8/off24 和 3000 ms 判据仍需继续。

Dictionary `==` 不构成任意 Variant 类型的严格结构/错误合同；本候选仅用于经过当前 gather 生成的 canonical primitive 结构。若外部调用传入非 String field、缺少数组、异类型数字、Object 等，wrapper 可改变错误发生位置，缓存命中也可能绕过 malformed 的旧错误。当前产品调用均走 gather，没找到该异常域进入的真实路径。不得把此候选升级为任意输入校验 API。

`out.has("gas_out")` 只说明原 route 返回了最终正常结果形状，并不代表 Flow.check 已通过；有诊断的相同输入仍会返回同结果，且 Tick 每次继续执行原 check。不能把这个 guard 写成“仅缓存验证成功输入”。

整合建议：按单文件 before hash 守卫应用，冻结并核对整合产物与已测候选，再按父协调者安排受控复验及性能分析。source.json 的 status 仍写“unintegrated C5r2”，与现在 C5r2 已整合的事实过时，宜修正文档，但不影响这里固定的基线 hash。无产品改动、commit、PR、外发。
