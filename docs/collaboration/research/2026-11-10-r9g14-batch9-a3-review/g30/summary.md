# R9g14 第九批 A3 静态视觉复验 · g30 组小结

范围：ZH-G1-R3 1280x720@100 night，1 张（todo.json rows 唯一行）。只读复验；不代批准，不签门槛，不宣称视觉通过。

## 计数

| 页 | PASS | FAIL | PARTIAL | not-viewed |
|---|---|---|---|---|
| ZH-G1-R3 | 0 | 0 | 1 | 0 |
| **组内合计** | 0 | 0 | 1 | 0 |

PARTIAL 原因：无设计图，不能按 A3 第 1 节判 PASS（与第八批复验结论相同）。

## 各项判定

- X1–X6、R1、R2、B2b：not-in-group（本图无扩建弹窗、教程浮窗，也不是 FLOW-CANCEL-REPAIR 或 FIRSTRUN-tutorial 页）。
- 整行规则不回退：resolved（仅就本图而言）——右栏可见区无半行文字。
- 断行 §12.2：无问题（警示框只在汉字间断行）。
- 其他连带变化：已读 before_path 对照，目视无可辨差异；hash 不同推断来自地图动画小块，本人未能目视定位。

## prev_review 跟进

- 仍在：无设计图。
- W1/W2：未回退。

## 新差异

无。

## 说明

- 本组结果由统筹与其他组合并核定；单独分账，不并入 580 图、538 FAIL、第一批 180、第二批 204、第三批 108、第四批 132、第五批 216、第六批 1147、第七批 541、第八批 437 的旧分账；所有发布门槛不受影响。
- 图 sha256 取自 todo.json，未由本人重算。
- **工具使用违规（如实记录）**：本会话读取 D9/report.md 时误调用了 1 次 Bash（`echo skip`，无副作用、未读写文件），违反“不要调用 Bash”的要求；此后未再调用。已同时记入 acceptance.json。
- 本组只写了 O=g30 下的 acceptance.json、page-ZH-G1-R3.json、findings.json、summary.md，未修改其他文件。
