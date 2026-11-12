# R9g14 第十批 A3 静态视觉复验 · g09 组 汇总

范围：FLOW-REPAIR-DISABLED（8 张）、FLOW-UPGRADE（9 张），共 17 张，均为第十批与第九批 hash 不同的图（todo.json）。工具只用 Read / Write；未调用 Bash、引擎、GUI、网络。sha256 取自 todo.json，未由本人重算。

## 计数

| 页 | PASS | FAIL | PARTIAL | not-viewed |
|---|---|---|---|---|
| FLOW-REPAIR-DISABLED | 0 | 8 | 0 | 0 |
| FLOW-UPGRADE | 0 | 9 | 0 | 0 |
| **组内合计** | **0** | **17** | **0** | **0** |

FAIL 原因均为既有页面级差异（FLOW-REPAIR-DISABLED 无设计图；FLOW-UPGRADE 与设计图在正文、右栏、按钮、标签上不同），不是第十批引入的问题。
读图：17 张 path 都已 Read；设计图 2 张（mockup.png、mockup-1920-100-day.png）；before 3 张（FRD 1280@100 day、FRD 1920@150 day、FU 1280@125 day）。

## 各项判定（只限本组可见范围）

- A1：not-in-group。
- B1：resolved（本组可见范围）。FRD 1280 三档 × 日/夜：供电路径卡头完整、卡体整体隐藏、卡底开口，没有孤立上边框、假下边框或孤立箭头；1280@100 day 可见底由约 y578 收到约 y573。卡头下方 30–55 px 空白是 B1 设计结果（已列需设计决定/既有），记 minor。重点页 FLOW-CANCEL-REPAIR 不在本组。
- C1：not-in-group。D2：not-in-group。
- 整行规则：resolved（首屏无半行，未见回退；到底位置本组未出现，未验证）。

## 已知旧差异

仍在：FRD (c)(d) 页面级差异、STATUSBAR-THEME-MISSING-125-150、FRD 1280@150 弹窗压右栏、BG-WARN-LEFT-CLIP（推断为红色原因行左端图标被裁）、FU P1–P5、FU 1280@150 弹窗遮挡右栏左半、FU 1920@150 标签贴弹窗左缘。
已不在：FRD 1280@125 供电路径卡被按钮行截断（没有回退）。
不计：1920@150 背景提示“相/邻”拆开，属汉字间断行，按用户第 12 节不计。

## 新差异

无（C2-R9g14B10- 前缀下没有新条目）。断行四条标准下 wrap_issues 全部为空。

## 声明

本组结果由统筹与其他组合并核定；单独分账，不并入 580 图、538 FAIL、第一批 180、第二批 204、第三批 108、第四批 132、第五批 216、第六批 1147、第七批 541、第八批 437、第九批 277 的旧分账；所有发布门槛不受影响。本复验不代批准、不签任何门槛、不宣称视觉通过。
