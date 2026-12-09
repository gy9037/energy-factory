# R9g14 第七批 A3 静态视觉复验 — g20 组小结

- 范围：ZH-G1-R0、ZH-G1-R1、ZH-G1-R2、ZH-G1-R3、ZH-G1BADGE-AGG3-R0、ZH-G1BADGE-EDGE-BOTTOM-R0、ZH-G1BADGE-EDGE-LEFT-R0、ZH-G1BADGE-EDGE-RIGHT-R0。共 32 张，是第七批与第六批 hash 不同的图（todo.json）。
- 方法：只用 Read / Write。32 张逐张实际 Read，没有同 hash 的重复图。第六批对照图读了 4 张：ZH-G1-R0 1280@100 day、ZH-G1-R0 1920@100 day、AGG3 1280@100 day、EDGE-BOTTOM 1280@100 day。sha256 取自 todo.json，本人未重算。
- 设计依据：本组 8 页的 design_dir 都是 null，没有设计图；batch5/batch4 页面级旧差异也都是 null。按 A3 第 1 节，没有效果图可对照就不能判 PASS，所以 32 行一律记 **PARTIAL**，含义是“目视未见新问题，但无法确认与设计一致”。这个口径请统筹合并时统一核定。

## 每页计数

| 页 | 图数 | PASS | FAIL | PARTIAL | not-viewed |
|---|---|---|---|---|---|
| ZH-G1-R0 | 6 | 0 | 0 | 6 | 0 |
| ZH-G1-R1 | 6 | 0 | 0 | 6 | 0 |
| ZH-G1-R2 | 6 | 0 | 0 | 6 | 0 |
| ZH-G1-R3 | 6 | 0 | 0 | 6 | 0 |
| ZH-G1BADGE-AGG3-R0 | 2 | 0 | 0 | 2 | 0 |
| ZH-G1BADGE-EDGE-BOTTOM-R0 | 2 | 0 | 0 | 2 | 0 |
| ZH-G1BADGE-EDGE-LEFT-R0 | 2 | 0 | 0 | 2 | 0 |
| ZH-G1BADGE-EDGE-RIGHT-R0 | 2 | 0 | 0 | 2 | 0 |
| **组内合计** | **32** | **0** | **0** | **32** | **0** |

## 各项判定（只限本组可见范围）

- A1–A5：本组不涉及（not-in-group）。附带观察：本组 32 张中，玩家可见文字都是“研究点”，没有看到“RP”。
- B1（连带）：resolved。警告框里“100 热量”“10 秒寿命”没有被拆开，也没有行首标点，没有因连接保护多出大段行尾空白或溢出。1920@100 “热/修更贵”跨行拆开，但第六批同样存在，属于既有问题，不是本批回退。
- B2：not-in-group。
- B3（连带）：resolved。ZH-G1-R0..R3 的悬浮标签“风机底座 · 1×1”与第六批对照，右侧宽了约 2 px，末字不再贴边。4 个 BADGE 页的“+2”标签也不贴边。
- C1：只记观察，不强判。BADGE 页 100% 下经营概况数值目视是 Medium，与第六批相同；本组没有同页的 125/150% 图可比较。
- 第六批问题：本组 32 行的 batch6_issues 都是空，没有需要处理的条目。

## 新差异（C2-R9g14B7-）

无。

已有、非本批引起的观察（minor，详见 findings.json，未加新差异前缀）：
- 1920 警告框“热/修”拆词。
- AGG3“3座”标签右内距很紧，右侧被精灵压住。
- EDGE-BOTTOM 标题副行字号比标题大，层级倒置。
- 150% 供电路径的竖向小箭头压在框边。

## 产物

`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-11-09-r9g14-batch7-a3-review/g20/` 下：acceptance.json、page-<PAGE>.json（8 个）、findings.json、summary.md。

## 声明

- 本组结果由统筹与其他组合并核定。
- 本组结果不并入 580 图、538 FAIL、第一批 180 图、第二批 204 图、第三批 108 图、第四批 132 图、第五批 216 图或第六批 1147 图的旧分账。
- 所有发布门槛不受影响。本人不代批准、不签门槛、不宣称“视觉通过”。
- 无 commit / PR。只在 g20 目录下新建了文件，没有修改其他文件。
