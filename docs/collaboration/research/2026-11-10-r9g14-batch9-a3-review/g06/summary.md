# R9g14 第九批 A3 静态视觉复验 · g06 组汇总

- 范围：O/todo.json 36 张（第九批 suite-r3r9g14b9 中 hash 与第八批不同的图）。36 张全部本人 Read，无 hash 相同行。
- 工具：只用 Read 与 Write/Edit（只写 g06 目录）；未调用 Bash，未用引擎、GUI 或网络。sha256 取自 todo.json，未由本人重算。
- 判定口径：A3 第 1 节（与效果图一致才算 PASS）；断行按用户决定 §12；需设计决定事项按 D9 §6 / D8 §6 判 minor 并注明。
- 本人不代批准，不签任何门槛，不宣称“视觉通过”。

## 1. 每页计数

| 页 | 张数 | PASS | FAIL | PARTIAL | not-viewed |
|---|---|---|---|---|---|
| BUILD-LOCKED | 4 | 0 | 4 | 0 | 0 |
| BUILD-PLACE | 1 | 0 | 1 | 0 | 0 |
| STATE-OFFLINE | 4 | 0 | 4 | 0 | 0 |
| T-07 | 5 | 0 | 5 | 0 | 0 |
| SET-NIGHT | 2 | 0 | 2 | 0 | 0 |
| FLOW-CANCEL-REPAIR | 8 | 0 | 8 | 0 | 0 |
| FLOW-END | 6 | 0 | 6 | 0 | 0 |
| FLOW-REPAIR | 4 | 0 | 4 | 0 | 0 |
| FLOW-REPAIR-DISABLED | 2 | 0 | 2 | 0 | 0 |
| **组内合计** | **36** | **0** | **36** | **0** | **0** |

FAIL 原因都是与效果图的页面级差异（各页 page-*.json 的 page_level_diffs），以前就有，不是本批引起。FLOW-REPAIR-DISABLED 没有设计图，无法判 PASS。

## 2. 各项判定

| 项 | 判定 | 依据 |
|---|---|---|
| X1–X6 | not-in-group | 本组没有扩建弹窗 |
| R1 | **resolved** | FLOW-CANCEL-REPAIR 1280@150 day/night：右栏“维修进度 0% · 剩 10 秒”整行完整可见（y≈580），下方紧接“取消维修…”，无半行。对照第八批 day before 确认当时该行被整行隐藏。night 的第八批状态以 prev 记录为准，本人未读 night before |
| R2 | not-in-group | 本组没有 FIRSTRUN-tutorial |
| B2b | not-in-group | 本组没有 12SLOT 页 |
| 整行规则不回退 | **resolved** | 36 张都没有只露上半或下半的文字行。第八批的开口卡片（只露上边框 / 只露标题 / 第一排节点 + 孤立“↓”）保持原样，没有以半行形式重新出现。重新出现的完整行只有 R1 那一行，属预期 |

已读 before（第八批同位置）：FLOW-CANCEL-REPAIR 1280@150 day、1280@100 day，FLOW-END 1280@125 day，BUILD-LOCKED 1280@100 night。除 R1 那一行外，目视与 before 都看不出差异；hash 不同推断来自地图动画小块。

## 3. 上轮已知问题（prev_known，详见 findings.json）

- 已解决：C2-R9g14B8-FCR-1280-150-PROGRESS-HIDDEN（1280@150 day/night）。第八批已消除的 SEP-TAIL（T-07）和 SET-NIGHT 行尾空白，本批没有再出现。
- 仍在：各页页面级差异（D1–D7 / Q1–Q5 / S1–S7 / (1)–(4) / (c)(d) 这些是前几轮复验组的代号，本人没读到定义，按本人独立列出的差异核对，没有一项消失）。另有 STATE-OFFLINE 地图顶部窄深色带、C2-R9g14B7-G08-05 状态栏提示竖向内距不足、STATUSBAR-THEME-MISSING-125-150、FLOW-REPAIR 1280@150 弹窗压右栏、BUILD-PLACE 末卡轻微裁切与警告框留白。
- 不计（已列需设计决定，minor，不算本批未修）：FLOW-CANCEL-REPAIR / FLOW-REPAIR / FLOW-REPAIR-DISABLED 右栏卡片只露上边框或标题、1920@150 只剩第一排节点和“↓”、约 50 px 空白。

## 4. 新差异

无。本组 36 张没有发现第九批引起的新截断、溢出、遮挡、半行或断行问题（findings.json new_issues 为空）。

## 5. 分账与门槛

- 本组结果由统筹与其他组合并核定。
- 本组单独分账，不并入 580 图、538 FAIL、第一批 180、第二批 204、第三批 108、第四批 132、第五批 216、第六批 1147、第七批 541、第八批 437 的旧分账。
- 所有发布门槛不受影响（32 项几何 FAIL、性能、原生、Windows、英文、真人首玩、公证等不变）。

## 6. 产物

`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-11-10-r9g14-batch9-a3-review/g06/` 下：acceptance.json、page-BUILD-LOCKED.json、page-BUILD-PLACE.json、page-STATE-OFFLINE.json、page-T-07.json、page-SET-NIGHT.json、page-FLOW-CANCEL-REPAIR.json、page-FLOW-END.json、page-FLOW-REPAIR.json、page-FLOW-REPAIR-DISABLED.json、findings.json、summary.md。无 commit / PR。
