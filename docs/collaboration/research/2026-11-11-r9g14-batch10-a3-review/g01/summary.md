# R9g14 第十批 A3 静态视觉复验 · g01 组汇总

范围：A1-build、A1-selected、A1-default、12SLOT-draft，共 16 张（todo.json rows，均为第十批 hash 与第九批不同的图）。16 张全部本人 Read（viewed=true），无同 hash 复用；未读任何 before_path、设计图或 candidate 示意图（本组 design_dir 均为 null）。工具只用 Read 与 Write/Edit（仅 O 目录），未调用 Bash。

## 计数

| 页 | 张数 | PASS | FAIL | PARTIAL | not-viewed |
|---|---|---|---|---|---|
| A1-build | 1 | 0 | 0 | 1 | 0 |
| A1-selected | 2 | 0 | 0 | 2 | 0 |
| A1-default | 1 | 0 | 0 | 1 | 0 |
| 12SLOT-draft | 12 | 0 | 0 | 12 | 0 |
| **合计** | **16** | **0** | **0** | **16** | **0** |

全部 PARTIAL 的原因：本组无设计图，无法按 A3 第 1 节确认与效果图一致；PARTIAL 不是 PASS。

## 各项判定

- A1 差额表：**resolved**。12 张 12SLOT-draft 均无标题句；1280@150 首屏 2 整行无半行（首条金额不可见属已知 R03）；其余组合行数均多于 before（1280@100/125：0→2；1920@100/125：→6 条；1920@150：→4 条）。
- B1 卡片：**not-in-group**（本组无 B1 重点页；可见整行滚动区无被裁卡）。建造列表末卡被裁/下一卡上边框细线仍在（不在本批，未顺带改善）。
- C1、D2：**not-in-group**。
- 整行规则不回退：**resolved**（本组首屏图未见半行）。

## 新差异

- C2-R9g14B10-G01-001（minor，推断由 A1 使其可见）：12SLOT-draft 1280@150 day/night 差额首屏“出售回收 0 / 金币”数字与单位拆行。D10 报告 §6-3 已列需设计决定/既有。

## 说明

本组结果由统筹与其他组合并核定；单独分账，不并入 580 图、538 FAIL、第一批 180、第二批 204、第三批 108、第四批 132、第五批 216、第六批 1147、第七批 541、第八批 437、第九批 277 的旧分账；所有发布门槛不受影响。本复验不代批准、不签门槛、不宣称视觉通过。

产物：acceptance.json、progress.md、page-A1-build.json、page-A1-selected.json、page-A1-default.json、page-12SLOT-draft.json（附过程笔记 page-12SLOT-draft.partial.md）、findings.json、summary.md，均在 /Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-11-11-r9g14-batch10-a3-review/g01/。
