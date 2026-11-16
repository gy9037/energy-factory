# C5r2 恢复观察路径独立审查

审查者 `/root/acceptance_audit`，未参与候选实现。本轮只读源码及执行者已保存证据，没有启动引擎、修改产品、整合或提交。候选位于 `.local/energy-factory-collaboration/acceptance-fixes-20261115/perf-candidate5-r2-project`；基线 `perf-current-project`。执行证据相对根为 `research/2026-11-15-acceptance-fixes/implementation/perf-candidate5-r2/`；本报告配套 `perf-candidate5-r2-review.json` 保存独立重算的 hash、逐向量字节比较及运行摘要。

## 结论

**在 Session 自身创建并维护的完整合法 batch 结构范围内，未发现必须返修的源码问题；可以作为局部性能候选继续受控整合与复测。** 这不是任意 malformed Dictionary 的通用行为等价证明，也不是 PERF 验收关闭。产品尚未整合；原生 off8/off24 和原 3000 ms 标准仍未通过。

C5r1 子类方案拒收理由真实存在：兼容测试没有结果产物，stdout 7 次 SCRIPT ERROR。C5r2 保留原 `Session.Observations` 基类身份、增添原基类方法，实际新路径兼容测试 14/0，修复不是回退旧路径。

## 已验证的源码约束

- 五个变更文件与 `source.json` before/after hash 全部匹配。Observations 基线全文是新文件逐字节前缀；原 `capture_step`、`batch_add`、`accept`、projection、command/online 路径未改。新 `step_events`（observations.gd:438）与旧 capture_step 的事件生成片段逐字节相等，包括零收入、零研究事件和维修/援助顺序。Session 仅第 961 行恢复调用变更；`Session.Observations` 常量仍原类。
- `compact_cells`（454）保留输入事件顺序的逐 cell 累加和规范数值校验，遇未知 scope/kind 或溢出保留此前部分结果；有效时按 `scope_index * KINDS.size() + kind_index` 排序，等于原 SCOPES/KINDS 嵌套顺序。不是按事件输入顺序做总余额对账，因此保留“先溢出后抵消仍失败”的行为。
- `compact_reconciles`（465）保留非法 opening 的空字符串处理、零项跳过、币/RP 分流和 after 直接比较。原 invalid-before + empty-after 的非理想 true 没有被顺手修正。`compact_merge`（474）按同一枚举顺序写入，晚项失败仍保留已成功写入的早项。
- `capture_recovery`（484）每 tick 仍生成事件、推进 serial、实际计算 valid、metrics 和 class income 守恒。batch 已无效时只短路后续 cash merge，仍更新 ticks、t_end、closing、field_ticks、latest fields、phase；不跳过后续 tick 校验。首 serial、opening duplicate、full cash 初始化及最终 seal 维持原契约。
- Session 的 `_batch_before` 深拷贝、进度门禁、wall_consumed、恢复预算、sealed/pending、保存及发布顺序未触碰；不存在以浅拷贝或减少保存来换收益的改动。新增数据只在观察路径中，权威 world 没有新增写入。

## 真实候选观测与测试有效性

测试 helper `tests/formal/recovery_tick_record.gd` 只把真实 compact cells 展开为原完整 cash 日志形状，直接使用已算出的 valid/fields/serial，不调用旧 capture_step、不重算 valid、不返回替代业务 DTO。Rec 的新 hook 调 `_record_step`；Pub 新入口记录 enter，真实 hook 记录 exit。实际生产 hook 是无日志 no-op。当前探针读取或复制数据，没有修改 hook 传入对象。

`valid-differential.gd` 的 Prototype 名字虽沿用旧实验命名，但实际 preload 的确是候选 `res://src/formal/session/observations.gd`；reference 与 fast 是独立实例。4912/0 包括合法真实 World/Operating 产生的 normal-zero、援助、多场地、fail_core、enabled 切换，完整 batch、serial、输入不变和 seal 比较，另有未知枚举/非法字符串的 event 边界。没有拿 prototype 结果冒充真实候选。

补充 `capture-edges.gd` 已完整读取：73/0，14 条记录。覆盖非法 before/after 两资产、上述非理想 true、64→65 位、逆序事件但枚举先溢出、class income 不守恒、未知 scope、valid→invalid→valid 和合法目标晚 cell 溢出。断言比较完整 batch、串号、采样数量、原输入，并显式检查晚失败的早位写入。这里的目标 batch 人工设置了合法非零余额来制造溢出，属于受控边界输入，不声称自然游戏存档会到达该值。

独立重算确认：2h、8h、broken、26h cap、budget0 五向量基线/候选完整 result.json 逐字节相同。六故障套件 176、247、97、92、351、74 项，两边所有原始 results 行完全一致、0 FAIL。Rec R1 基线/候选各 48/0，compatibility 各 14/0；候选最后一次 actual fail_core 仍业务提交但 OBS_GAP，逐 tick serial/valid 和 Pub 顺序证据存在。当前正式运行 execution.json 均 exit0、无 SCRIPT ERROR；r1 失败单列，没有隐藏。此结论不是全库覆盖或真实 OS 焦点验证。

## 限制与后续必要动作

1. **性能尚未验收。** r2 ABBA 四输出同 hash；CPU 基线 11.106/10.747 s，候选 9.643/10.347 s，均值改善 8.52%。wall 候选 9.770/15.880 s 波动明显，且无开跑前 quiet-host 证据。不能沿用 r1 约 14% 的较好数值，不证明稳定 wall 收益，更未达到 3 s 标准。
2. **不承诺 malformed 内部 batch 等价。** 稀疏 merge 不再访问没有源非零项的目标 row；缺 scope/kind、非字典 row 等非法内部结构可能与原完整遍历发生不同错误。Session initializer 产生完整 7×14 字典且只有受校验 merge 写入；在这个当前调用边界内没有发现缺结构的真实路径。若以后把新方法当外部通用 API，须明确前置条件或另外补输入验证与错误契约。
3. 原事件生成现在保留两份，是为不修改 reference 和缩小风险；以后更改事件规则必须同步两份并保留真实入口逐 tick 差分。当前并无不一致。
4. 整合时带入两份透明探针和 helper，不能只整合两个生产文件再宣称原故障探针仍有效。冻结整合后 hash，复跑适当真实新路径/保存失败/发布断言及原生性能，PERF 保持开放。

本独审不签未执行的 GUI、原生性能或整库验证。无产品改动、commit、PR、外发。
