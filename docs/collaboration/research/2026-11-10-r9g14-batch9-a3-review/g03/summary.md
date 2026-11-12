# R9g14 第九批 A3 静态视觉复验 · g03 组汇总

范围：BUILD-INVALID（5 张）、EXP-01（12 张）、EXP-02（12 张），共 29 张，都是第九批与第八批 hash 不同的图。工具：只用 Read 与 Write，未调用 Bash，未使用引擎、GUI 或网络。sha256 取自 todo.json，未由本人重算。

## 计数

| 页 | PASS | FAIL | PARTIAL | not-viewed | 合计 |
|---|---|---|---|---|---|
| BUILD-INVALID | 0 | 5 | 0 | 0 | 5 |
| EXP-01 | 0 | 12 | 0 | 0 | 12 |
| EXP-02 | 0 | 12 | 0 | 0 | 12 |
| **组内合计** | **0** | **29** | **0** | **0** | **29** |

29 张全部由本人 Read；没有 hash 相同可复用的行。FAIL 的原因都是与设计图的既有页面级差异，没有一张是本批引起的：
- BUILD-INVALID：两行地图头、入门条、警告框、错误条等，与第八批相同。
- EXP-01/02：弹窗正文结构与文案、表格末行、两行预览说明、底注、弹窗高度及大片留白、按钮宽度等与设计不同。按 §13 的项目不计。

读过的设计图：BUILD-INVALID mockup.png；EXP-01、EXP-02 各读 mockup.png 与 mockup-1920-100-day.png。所有变体都没有同变体（night、125、150）设计图。
读过的 before：3 张，分别是 BUILD-INVALID 1280@100 day、EXP-01 1280@100 day、EXP-01 1920@100 day。

## 各项判定

| 项 | 判定 | 说明 |
|---|---|---|
| X1 | resolved | EXP-01 红色原因块保留；EXP-02 无原因块，不适用 |
| X2 | resolved | 1920 次要文字比 before 和 1280 同缩放大一档，1280 不变；无裁切，说明两行、底注一行（字号为目视估计） |
| X3 | resolved | 100% 弹窗外框与 before 相同；125/150 未对照 before，部分为推断 |
| X4 | resolved | 状态行字号字重与 before 目视相同 |
| X5 | partial | 本组只能验证子项“无金额原因行无图标、红色、‘无法购买：’仍在”。带金额的“金币不足 [图标] 92”在 EXP-04，不在本组。partial 指覆盖不全，不是发现了缺陷 |
| X6 | resolved | 1920@100 标签从灰色变为亮色；值仍亮色加重；未取色核对 |
| R1 / R2 / B2b | not-in-group | — |
| 整行规则 | resolved | BUILD-INVALID 右栏首屏无半行，与 before 无可辨差异；本组覆盖面有限 |

## 已知旧差异

- BUILD-INVALID 的 common_page_diffs、1920@150 左栏末卡被截半、警告框小字号与空白：**仍在**。
- 警告框断行 W1/W2：无回退。
- C2-R9g14B7-G10-02：已不在。
- C2-R9g14B7-G10-01：按 §12 不计。
- EXP-01/02 的 prev_review 均为 null，没有可对照的旧结论。
- BUILD-INVALID 的变化目视看不出（与 before 无可辨差异）。推断是地图动画小块；只用 1280@100 day 的 before 核对过。

## 新差异

无（findings.json 的 new_issues 为空）。观察到红色原因行比 before 上移约 2–3px（改由 MoneyLabel 绘制），没有重叠或裁切，不记为问题。

## 需设计决定

本组页面不涉及 D9 报告第 6 节与第八批报告第 6 节所列事项。

## 分账声明

本组结果由统筹与其他组合并核定，单独分账。不并入以下旧分账：580 图、538 FAIL、第一批 180、第二批 204、第三批 108、第四批 132、第五批 216、第六批 1147、第七批 541、第八批 437。所有发布门槛不受影响。本复验不代批准，不签任何门槛，不宣称“视觉通过”。

## 产物

`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-11-10-r9g14-batch9-a3-review/g03/` 下：acceptance.json、page-BUILD-INVALID.json、page-EXP-01.json、page-EXP-02.json、findings.json、summary.md。无 commit / PR。
