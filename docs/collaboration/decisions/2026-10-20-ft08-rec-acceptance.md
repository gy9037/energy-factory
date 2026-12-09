# FT-08 REC 限定验收（2026-10-20）

- 状态：REC 六 job 与 IR-REC-01／R1 修复按明示范围限定通过；不是 Stage D、FT-08 或 M2 验收。
- 依据：REC 交付 `9e6693e9`（报告 15,526B/SHA `6cf0ee4b…19ef`）；Codex REC 复核 `research/2026-10-20-FT08-stage-d-d3a2-1c-rec-review.md`（保留 IR-REC-01/P2）；IR-REC-01 补交 `0436f1a2`（报告 9,783B/SHA `4e653b8e…3c7a`）；R1 补交 `76d3ec48`（报告 8,583B/SHA `52dc3baa…2709`）；R1 回核 `research/2026-10-20-FT08-stage-d-d3a2-1c-rec-ir01-r1-recheck.md` 12,521B/SHA `bdbfcc3a…0477`，结论通过、P2 闭合、无功能残留，另 1 项非阻塞 P3 材料勘误（修前 A 绝对 episode 号 3 应为 2）。
- 验证事实：zero3600 r2 153/0（源 e66c45ea）；五 job 1,068/0（zero7201 158/0、cash7201 166/0、tailw/tailr/tailn 各 248/0，源 177f978b）；R1 修复绿测 1,208/0（r1 48/0、ir01 92/0、zero7201 158/0、cash7201 166/0、三 tail 各 248/0，源 88eb7811）；红测 40/2、34/2、26/2 与所有旧 FAIL/审计失败保留。产品修复仅 `observations.gd`：一份有界最近完整摘要 + 内部 `_recovery_committed` 标志；不改经营、保存、Codec、WorldStore、模型、五 JSON、公共 DTO 键/类型/参数/values/状态枚举。
- 范围与限制：分源承接（zero3600 与五 job/R1 不同测试源）；不写成同源六 job 全跑。R1-N01/P3 文档勘误保留，不阻塞。REC 不覆盖 LIFE/READ/V021 全集、rename=done、D3b/D4、性能/内存、Windows/native/真人或 M2。
- 后续：LIFE 子批按 D3a2 计划启动；随后 READ、V021-01 W/R/N/D、D3b/D4，最后 Stage D 独立验收。
