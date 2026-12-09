# R9g14 第七批 A3 静态复验 · g05 组小结

范围：A-11（5 张）、A-INCOME-PENDING（3 张）、BUILD-LOCKED（1 张），共 9 张，都是第七批 hash 与第六批不同的图。9 张都实际 Read 过，没有相同 hash 的行。sha256 取自 todo.json，未由本人重算。
方法：Read 图片目视对照设计图（规则见 A3 第 1 节）；没有用 Bash、引擎、GUI 或网络。本人不代批准、不签门槛，不宣称视觉通过。

## 计数

| 页 | PASS | FAIL | PARTIAL | not-viewed |
|---|---|---|---|---|
| A-11 | 0 | 5 | 0 | 0 |
| A-INCOME-PENDING | 0 | 3 | 0 | 0 |
| BUILD-LOCKED | 0 | 1 | 0 | 0 |
| **组内合计** | **0** | **9** | **0** | **0** |

FAIL 都来自页面级旧差异，详见各 page-*.json 的“仍在：…”。对照了第六批 before 图的 4 张：A-11 1280@125 day、A-11 1920@100 night、A-INCOME-PENDING 1920@150 day、BUILD-LOCKED 1280@125 day。这 4 张与第六批目视无可见变化（hash 不同，推断为栅格级差异）。本组未见第七批通用改动带来回退。

## 各项判定

- A1–A5、B1、B2、B3：均为 not-in-group（本组没有帮助页、没有 B1/B2 上报位置、没有 LAY-01 标签）。顺带观察：本组玩家可见文字中未见“RP”。
- C1：not-in-group。本组没有 100% 变体。A-INCOME-PENDING 在 125/150% 下，经营概况数值目视为加粗（Medium）。
- 第六批问题：本组 9 行的 batch6_issues 均为空，无需处理。

## 新差异（均已验证不是本批引起）

- C2-R9g14B7-G05-01（minor）：A-11 在 1280@125 day 和 1920@100 night 下，红色卡末行出现孤字“看。”，“查看”被拆开。第六批同图已有，但未记录。
- C2-R9g14B7-G05-02（minor）：A-11 同样两个变体中，“新一轮”卡把“图纸”拆成“图/纸”。设计图不拆。第六批同图已有。
- C2-R9g14B7-G05-03（major，属口径问题）：todo.json 把 A-INCOME-PENDING 的 design_dir 记为 null，但按 A3 文档第 10 行，这一页的设计图在 pages-r3-income 下，且确实存在。本人据此对照，页面差异仍在：多出新手教程卡、缩放比例、箭头样式、收入卡层级。请统筹核对其他组里 pages-r3-income 页的 design_dir。

## 说明

- 读图偏差：A-11 实际读了 3 张设计图（1280-125-day、1280-150-night、1920-125-day），超出“每页最多 2 张”的上限，已如实记录。
- 本组结果由统筹与其他组合并核定。本组结果不并入以下旧分账：580 图、538 FAIL、第一批 180 图、第二批 204 图、第三批 108 图、第四批 132 图、第五批 216 图、第六批 1147 图。所有发布门槛不受影响。
- 产物：本目录下的 acceptance.json、page-A-11.json、page-A-INCOME-PENDING.json、page-BUILD-LOCKED.json、findings.json、summary.md。无 commit / PR。
