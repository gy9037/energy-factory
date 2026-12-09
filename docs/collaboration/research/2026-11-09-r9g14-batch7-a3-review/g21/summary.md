# R9g14 第七批 A3 静态复验 · g21 组小结

- 范围：8 页 × 2 变体（1280x720@100 day/night）= 16 张，全部第七批 hash 与第六批不同的图；16/16 已实际 Read（无同 hash 复用）。
- 设计依据：8 页 design_dir 均为 null，**无设计图**；页面级旧差异（batch5/batch4 page json）均为 null。按任务表与 A3 第 1 节第 4、5 条判定，PASS 只表示未见裁切/遮挡/溢出/拆词/内部值，**没能对照效果图确认布局/元素/样式一致**，不是“视觉通过”。
- before 对照：只读了 1 张（ZH-G1BADGE-NORMAL-R0 1280@100 day，第六批），原尺寸目视无可辨差别；hash 差异推断为像素级变化（未验证）。

## 每页计数

| 页 | PASS | FAIL | PARTIAL | not-viewed |
|---|---|---|---|---|
| ZH-G1BADGE-NORMAL-R0 | 2 | 0 | 0 | 0 |
| ZH-G1BADGE-NORMAL-R1 | 2 | 0 | 0 | 0 |
| ZH-G1BADGE-NORMAL-R2 | 2 | 0 | 0 | 0 |
| ZH-G1BADGE-NORMAL-R3 | 2 | 0 | 0 | 0 |
| ZH-G1BADGE-OVERHEAT-R0 | 2 | 0 | 0 | 0 |
| ZH-G1BADGE-OVERHEAT-R1 | 2 | 0 | 0 | 0 |
| ZH-G1BADGE-OVERHEAT-R2 | 2 | 0 | 0 | 0 |
| ZH-G1BADGE-OVERHEAT-R3 | 2 | 0 | 0 | 0 |
| **组内合计** | **16** | **0** | **0** | **0** |

（全部 PASS 都是“无设计图口径”。）

## 各项判定

- A1–A5、B1、B2、B3、C1：**不在本组**（本组无帮助页、无滚动区首屏页、无 LAY-01 标签）。顺带看到的：玩家可见文字无“RP”；文字无拆词或行首标点；“+2”计数牌没贴边。C1 只有 100% 变体，没法和 125/150% 比，不强判。
- 连带（通用改动有没有带来回退）：**resolved**——16 张都没看到回退或新问题。
- 第六批问题：本组 0 条。

## 新差异

无（C2-R9g14B7- 前缀 0 条）。

只是观察、没定为差异的两点（没有设计图，无法判定）：OVERHEAT 态警示徽章和风机附属方块在地图上重叠；NORMAL 态徽章是红框火焰样图标。都没有证据表明是本批改动引起的。

## 说明

- 本组结果由统筹与其他组合并核定。
- 不并入 580 图、538 FAIL、第一批 180 图、第二批 204 图、第三批 108 图、第四批 132 图、第五批 216 图或第六批 1147 图的旧分账。
- 所有发布门槛不受影响；本人不代批准、不签门槛、不宣称视觉通过。
- 工具：开工前误调用过一次 Bash（只执行了 `echo skip`，没有读写），之后没再用；没有运行引擎、GUI 或网络；没有修改 O 以外的任何文件。sha256 都取自 todo.json，本人没有重算。
- 产物（均在 `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-11-09-r9g14-batch7-a3-review/g21/`）：acceptance.json、page-ZH-G1BADGE-{NORMAL,OVERHEAT}-R{0..3}.json（8 个）、findings.json、summary.md。无 commit/PR。
