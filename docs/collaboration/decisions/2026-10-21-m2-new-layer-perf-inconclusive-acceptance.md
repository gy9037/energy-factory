# M2 新层性能门 INCONCLUSIVE 接受与 D4／FT-06 恢复（用户决定 A）

日期：2026-10-21 15:02（Asia/Shanghai）。用户通过飞书回复「A」，选择：**把 Stage D 三个新层性能门按 INCONCLUSIVE 作为已知风险接受，立即做 D4 限定收口，然后用 Claude 开 FT-06→FT-10；不占本地 Codex 额度。**

## 决定

1. **接受范围**：Stage D 的新层 CPU 主线程、完整可绘帧/timer、窗口堆峰三项，按 **INCONCLUSIVE 已知风险** 接受，作为 M2 前的可接受限制。
   - 这是风险接受，不是性能通过；不得写成 8ms/16ms/p95、512KiB DTO、16MiB JSON、64MiB 堆或完整帧 PASS。
   - 既有 0R2/0R3/0R4 的 FAIL、INCONCLUSIVE 与证据原样保留。
2. **D4 限定收口**：立即执行 D4（固定最终源、影响映射、受影响整合/回归、缺口/失败索引，交 PM/统筹验收）；D4 内不再重开 CPU/frame/heap 校准，也不新增 native/root/产品 seam。
3. **FT-06／FT-10**：D4 后立即用 Claude 按任务顺序开始 FT-06，随后 FT-10；本地 Codex 额度保留给关键验收/复核，不作为实现者。
4. **M2 范围不变**：M2 包仍须 FT-08 D4＋FT-06＋FT-10 完成；此前不出部分 M2 包；固定分时价、U-05 动态电价另案，均不变。
5. **风险记录**：性能/内存可能不达标，M2 试玩可能暴露卡顿或峰值问题；若出现，另立任务处理，不追溯改写本决定或旧证据。用户可随时要求恢复测量。
6. **边界**：不改产品/五 JSON/schema/价格/经营规则/旧证据；不新增权限；无 PR/push/merge/发布；验收链（执行者→PM→统筹，必要时独立复核）不省略。

## 依据与关系

- 0R4 终验：`research/2026-10-21-FT08-d3b-0r4-coordinator-acceptance.md`（6,003B/SHA `ca6c043ec925648eae298be2bb3946a9ad25577de1ec3ed98f6924436e0e2569`）。
- D3b 状态：`research/2026-10-21-FT08-d3b-status.md`（03:36；本次接受不改变其开放项）。
- 先例 A1：`decisions/2026-10-19-m2-kl05-01-waiver.md` 仅豁免 P-5/KL-05-01；本次是用户对新层三门的明确风险接受，不把 A1 扩大解释。
- Stage D 计划：`product/energy-factory-formal-f1/docs/verification/FT08-Stage-D.md` §2 D4。

## 不改变

- FT-08 全量 V08、Stage D 整体、FT-06、FT-10、M2 的验收结论仍按各自任务完成；P2-03-B、P2-02、P2-04 保持 INCONCLUSIVE 记录。
- READ INCOMPLETE、IR-READ-01/P2、r9 NOT RUN、V021 整体、旧 FAIL 全部保持开放。
