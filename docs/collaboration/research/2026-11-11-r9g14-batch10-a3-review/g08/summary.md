# R9g14 第十批 A3 静态视觉复验 · g08 组汇总

范围：SET-NIGHT、FLOW-CANCEL-REPAIR、FLOW-END、FLOW-REPAIR，共 19 张（todo.json rows）。SET-NIGHT 由前一会话完成，其余 18 张由续做会话完成（见 acceptance.json / acceptance-cont.json）。19 张均实际 Read；未读设计图与 candidate_files，页面级差异沿用 prev_review；sha256 未由本人重算。before 读了 2 张：FLOW-CANCEL-REPAIR 1280/100/day、FLOW-REPAIR 1280/150/day。

## 计数

| 页 | PASS | FAIL | PARTIAL | not-viewed |
|---|---|---|---|---|
| SET-NIGHT | 0 | 1 | 0 | 0 |
| FLOW-CANCEL-REPAIR | 0 | 6 | 0 | 0 |
| FLOW-END | 0 | 6 | 0 | 0 |
| FLOW-REPAIR | 0 | 6 | 0 | 0 |
| 合计 | 0 | 19 | 0 | 0 |

FAIL 都来自既有的页面级差异（prev_review 所列，与效果图不一致），不是第十批回退。

## 各项判定

- A1：本组不涉及（not-in-group）
- B1：已解决（resolved）。FLOW-CANCEL-REPAIR 1280@100/125 和 FLOW-REPAIR 1280@150 不再只露一条孤立的卡片上边框（对照 before 确认）；FLOW-CANCEL-REPAIR 1920@150 的孤立“↓”已消失，卡片底部开口，没有画假边框；FLOW-REPAIR 1280@100/125 的卡头完整、底部开口，按新口径合规。仍有：1920@150 裁切线下方约 75 px 空白，属既有问题，需设计决定。
- C1：本组不涉及（not-in-group）
- D2：本组不涉及（not-in-group）
- 整行规则：已解决（resolved），无回退
- 断行 §12.2：本组未见新问题，wrap_issues 都为空

## 新差异

- C2-R9g14B10-g08-01（minor，推断由第十批引起）：FLOW-CANCEL-REPAIR 1920@150 日/夜两张，第一排节点框底边紧贴裁切线，可能被裁 1–2 px，文字完整。

## 声明

本组结果由统筹与其他组合并核定。本组单独分账，不并入 580 图、538 FAIL、第一批 180、第二批 204、第三批 108、第四批 132、第五批 216、第六批 1147、第七批 541、第八批 437、第九批 277 的旧分账。所有发布门槛不受影响。本复验不代批准，不签任何门槛，也不宣称视觉通过。
