# FT-08 REC IR-REC-01 修复批准（2026-10-20）

- 状态：批准最小产品修复与补证；不是 REC 通过、Stage D 或 M2 放行。
- 依据：Codex REC 复核 `research/2026-10-20-FT08-stage-d-d3a2-1c-rec-review.md`（13,674B/SHA `2d87c8df…a2e`；保留 IR-REC-01/P2）；采用稿 v0.2.1 §6.3 要求最近恢复汇总保留至下一次恢复替换。
- 缺陷：完整 3600/7201 恢复后，原入口触发零 credit episode，`begin_recovery` 覆盖旧 summary、`end_recovery` 零步分支置 null，导致最近恢复摘要／分类／账户从运营页消失；不是金额或保存丢失。
- 批准范围：在 `observations.gd`（必要时 `information_text.gd`）增加至多一份有界的“最近完整恢复摘要”保留，供零 credit／无成功恢复批的 episode 结束后回退展示；下一次实际成功恢复按已提交批正确替换，不同时保留历史表。不得改经营、保存、Codec、WorldStore、模型、五 JSON、公共 DTO 键/类型/方法参数/values/状态枚举；不得清 resume_hint、删断言或手填 summary。
- 必测：完成 3600 或 7201 恢复→原入口触发零 credit 检查→旧 summary／episode 来源／分类／账户保留；下一实际恢复成功后正确替换并累计；两读者与结果卡关闭不清统计；正常恢复、tail 三例回归。新源新 run，保留首轮 151/2、zero3600 r2 153/0、五 job 1068/0 及 audit 初轮失败。
- 停止条件：若需第二份历史表、改保存/模型/公共合同或超过两份产品文件，先停止回报。修复后交 Codex 定点回核，再决定 REC 限定收口。
- R1 追加（2026-10-20）：Codex 回核发现 IR-REC-01-R1/P2——当前回退以 `simulated_ticks==0` 判断，会把“已有真实成功提交但核心观测失败、complete=false”的新 episode 替换成旧完整摘要。批准在 `observations.gd` 用内部“本 episode 是否有真实成功提交”标志区分纯零 credit 与不完整恢复；有任何已提交批时显式保留当前不完整 B（含 episode/committed_t/complete=false），历史回退只在无提交的纯零 credit 检查时使用。不得新增公共 DTO 键、不得删根 gap 或旧断言、不得伪造分类。补 A 完整→B 一秒恢复+既有 core 失败→成功提交后两读者/结束状态 B 不完整、根 gap/余额/保存正确；保留 92/0 零 credit/替换链与 normal/tail 回归。新源新 run，旧红/绿/FAIL 保留。
