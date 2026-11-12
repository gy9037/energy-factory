# R9g13 F01 Claude r2 独立复审

状态：review / limited acceptance + needs revision。固定锚定修正可有限接收；生成物分类仍有一个确定缺口，不能据此认定 F01 工具全部合格，更不是性能等价、原生或产品发布验收。

本人接受：2026-11-06T09:31:40.376784+08:00。审查者 `/root/release_gate_audit`；实际 `gpt-6-astra/high`，session `01a1a6c2-1b63-7810-80a4-d2f6fa780bb1`（本人 rollout turn_context 2026-11-06T01:31:24.820Z）。未参与原 F01/r1/r2 实现；曾审上述前置交付，非盲审。本批只读原件，在独立证据目录冻结字节及运行纯 Python 分类控制；无引擎、GUI、产品/交付源码改写，无 commit/PR/发布。

## 固定交付与实际读源

D：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-30-ui-design-pack/performance-equivalence-r9g13`。本报告证据：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-11-06-r9g13-f01-claude-r2-independent-review-evidence`。

- 比较器固定 SHA256 `577602176864ae74d3d4738dd30a03783fe9a9bd8d92ad1547967f3df83f673b`；控制源码 `851f2b14ee9c5be23a4c4f540fcf68b63512fecf7c6cfca73c29d0c8ef5e2fa3`。已全文读两脚本、README、delivery、acceptance、原 r1 独审及正式结果。
- 统筹提供的 Claude 模型/session 为 `claude-opus-5-5` / `f2367e5c-2af6-46da-9ba3-819237f8fe3d`，09:30:29.947855 exit0。Claude 自写 acceptance 留模型 metadata 待统筹填写；本审不把该占位值当已自证型号。
- 实读 `f01-claude-r2/controls/20261106T093058-ab3b8c29/control-results.json`：40/40 符合其各自期望，比较器/控制 hash 对应本次固定源；未重复整批运行。正控不等于正式全场景等价正控。
- `coordinator-delivery-verification.json` 记录旧 11631 件仅 compare 改动、P HEAD95fbad8f8618e8faf484a84250953a2674208abe、受检 tracked/cached 空；这是统筹的范围验证，本批不冒称另重算全部旧件。当前审查冻结和末次漂移检查单独保存。

## 已验证：上批共同漂移缺口已有限修正

`compare_semantics.py:42–55,171–222,284–325`。四个常量分别锚定 frozen-inputs、static-checkpoint-2、vectors、binding；不仅与当次 authorized-input-hashes 相同，我另与之前本人独审保存的四份快照逐字节 SHA 比对，4/4一致。因此不是仅由本次候选自报新的可信根。2457 冻结输入 + 5 已审 overlay 的内容身份为 `b485bb949d109a379b21e504778141fc33e71b0d53bd7fbc236a8085727cfa2f`。

正式 `run()` 明确调用 `load_fixed_anchor(D)`；定义 JSON 无 anchor 注入口。helper 允许小锚是合成控制接口，未被正式入口用作可信根。基线集合必须完全等于上述锚；候选仅可有声明的一处 src 内容差异，若该处为 Session，另容许由本 lane Session 可逆派生的 observed_session 差异。共同改基础源、共同改 runner/trace_observations 不能再靠两 lane 一致蒙混。固定 vectors 字节和 14 个唯一 id 也经锁定。四文件任意变化、联动重写 authorized 清单均不能改变源码内 pins；B8 通过正式入口用 toy lane 被拒的证据与源逻辑一致。

同源码但不同 metadata/目录的拒绝、严格 candidate_count 0/1、唯一声明、可逆观察副本等旧约束保留。独立 AST 比较确认 `compare`、`check_declared_change`、`check_observer_binding`、canonical/count/hash identity 辅助函数与 r1 一致；完整 14 向量循环与 r1 及原 F01 前版本均一致。逐行 transcript 字节、实际次数、seed、save blob 内容地址及引用、断言非空等未删弱。详见 `independent-static-checks.json`。

## 确定 finding R2-GEN-01：editor 宽规则接收未知源码/资源

位置：固定比较器第64行 `.godot/editor/[A-Za-z0-9_.\-]+`；第225–228行分类；第262–273行接受清单；第304–310行把登记生成物与批准源分开。

09:34:33 本人在冻结比较器上实际执行 `load_generated → source_map → verify_generated`，不是仅做 regex 匹配。独立脚本 `independent-generated-controls.py` 与 raw `independent-generated-control-results.json` 表明：

| 合成路径 | 实际结果 |
|---|---|
| `.godot/editor/evil.gd` | 接受为 godot-editor-state，从 approved map 排除 |
| `.godot/editor/evil.gd.uid` | 同上 |
| `.godot/editor/evil.tscn` | 同上 |
| `.godot/evil.gd` | 拒绝：outside narrow rules |
| `.godot/uid_cache.bin` | 已有规则正控接受 |

前3项是未知源码/资源，未获得已知 editor 状态文件的依据，却能仅凭文件名字符集、自己登记的 hash/size 与合成 log hash 越过分类。内容 hash 证明字节，不证明它是允许的生成类型。原40项 D3/D4/D5/D10只覆盖其他路径，未覆盖这个宽规则，因此40/40不反驳本反例。

边界：这仅证明分类/批准集合排除逻辑有缺口；没有运行引擎，没有证明 Godot 会载入或执行这些文件，没有进行完整正式 run() 正控，也不把尚未实际导入记作运行 FAIL。

最小返修：当前无真实导入依据，可直接去掉 editor 宽规则，使未知 editor 文件 fail closed；确需允许时只能逐个提供已核状态文件名/后缀及来源，不能退化成目录或任意扩展名放行。保留前三负控和 uid_cache 正控，所有已登记源/资源/.uid/.import 的 hash 与全集校验仍必须保留。不必为此修改运行产品、向量或启动引擎。

## 生成物分离的有效部分与保留范围

单独清单绑定 lane、runtime tree、input manifest digest、批准内容 identity、raw log hash；逐文件 size/hash、重复/碰撞/路径/符号链接检查仍存在。不登记则未知文件拒绝；批准输入被改仍拒绝。此方向已实现，但 editor 规则须返修。其余 provisional 分类不在本批被追认成真实 Godot 产物；raw log 的 hash 也不能单独证明实际 import 发生活动。

C2 正控使用真实冻结 Session 加注释并重新派生副本，只是 map/两文件观察绑定的正控；A组是 helper 小锚；B组有正式入口负控；D组是生成分离集成控制。它们不等于完整2462输入、14向量真实结果的正式 `run()` 正控。README已如实承认无该正控。

候选 materializer 仍未实现，正式候选数仍0；真实导入产生集合、.import/.uid 是否改变、实际完整正式正控均待授权实际验证。下一 Claude 仅应修工具分类并补上述控制，随后再次独审；不能把本审的锚定有限接收升级成优化候选、性能通过或发布通过。原32FAIL、旧538、所有C2、原生UNKNOWN、13–14秒>3秒失败及发布门槛保持；未运行为待验证。

完成时间：2026-11-06T09:36:29.240064+08:00。报告交统筹有限复核；不自签任务关闭。
