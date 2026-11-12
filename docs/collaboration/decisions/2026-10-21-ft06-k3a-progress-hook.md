# FT-06 K3a Progress 接入点裁定（统筹先行，PM 复核）

日期：2026-10-21。依据：FT-06 G0 报告 `1ed5768e`（`docs/verification/FT06-G0-inventory.md` 18,218B/SHA `9d553fd4…c438`）§8 的 Q1/Q2；合同 v0.2.1 §3.2。**本裁定只解决 K3a 第一片的接入点，不改变 FT-06 验收口径、不关闭 P1–P9、不宣称性能/内容完成。**

## Q1：命令路径 Progress 更新点

**同意 G0 建议**：在 `Session.submit` 中，命令成功返回后、唯一 `World.validate`（当前 `session.gd:273`）之前，由单一适配函数调用 `Progress.advance_candidate` 一次；Layout 路径在 `layout.gd:485` 前。

理由与约束：
- 当前 Commands 内部不调用 `World.validate`，唯一最终 validate 在 `Session.submit`；在它之前更新满足“最终 validate 前、每路径一次”，不是在 validate 之后或保存之后补字段。
- 不要求改 10 余个 Commands 函数签名；但必须覆盖 `submit`、`layout_apply`、queued/retry/new_round 等实际入口；若发现 queued root 绕过 `submit`，单独适配并留证。
- 禁止在 `World.validate` 之后、保存成功之后、或 Session 返回 UI 之后再补写进度。
- PM 在 K3a 交付时复核本裁定；若 PM 认为不满足合同，K3a 回退/调整，不关闭本项。

## Q2：在线未存 tick 的校验

**同意 G0 建议**：在线未存 tick 不新增每步 `World.validate`；进度在同一候选内推进，由下一保存点 `_save_checked` 校验。不增加每 tick 校验成本；不改变现有保存周期/锁/pending 语义。

## 边界

- 本裁定仅用于 K3a（Progress v1 容器、严格校验、normalize；不接计数/成就/教程）。
- 不改产品经济/价格/五 JSON/schema/旧证据；不改验收口径；不新增用户范围。
