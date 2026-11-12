# R9g14 第七批 A3 静态视觉复验 · g19 组汇总

- 执行者：新 Claude 会话（模型名不自报；session 以统筹记录为准），未参与 R9g14 实现、此前各批复验、R9d8 设计/审查/字体锁定。
- 方法：只用 Read/Write/Edit 目视读 PNG；对照 pages-r3 设计图与 A3 第 1 节（与效果图一致才算 PASS，PARTIAL 不是 PASS）。sha256 均取自 todo.json，**未由本人重算**。
- 21 行全部实际 Read（无同 hash 复用）；读了 10 张设计图（每页 ≤2 张）、8 张第六批 before 图（每页 ≤2 张）。
- 逐页明细：`page-<PAGE>.json`；汇总判定：`findings.json`。

## 每页计数

| 页 | 行数 | PASS | FAIL | PARTIAL | not-viewed |
|---|---|---|---|---|---|
| REG-DETAIL | 4 | 0 | 4 | 0 | 0 |
| REG-LOCKED | 6 | 0 | 6 | 0 | 0 |
| SYS-PROGRESS-DONE | 2 | 0 | 2 | 0 | 0 |
| RES-DETAIL | 2 | 0 | 2 | 0 | 0 |
| RES-LOCKED | 2 | 0 | 2 | 0 | 0 |
| FLOW-RECOVERY | 2 | 0 | 2 | 0 | 0 |
| SYS-PROGRESS | 1 | 0 | 1 | 0 | 0 |
| ZH-AGG | 2 | 0 | 2 | 0 | 0 |
| **合计** | **21** | **0** | **21** | **0** | **0** |

FAIL 的主要原因是早已存在的页面级差异（SYS-PROGRESS-DONE 弹窗缺失、FLOW-RECOVERY/SYS-PROGRESS 弹窗结构与设计不同、RES 页 BACKCHIP/SPLIT/COPY/WEIGHT、REG 页的多余行、文案与字重等）。这些差异在第六批同位置图里都有，本批没有处理。

## 各项判定

- A1–A5：本组不涉及（not-in-group）。
- **B1：partial**
  - 已解决：RES-DETAIL 的“倒/计时”、RES-LOCKED 的“显/示”已消除（4 行）；REG-LOCKED 的“11/0”现在是完整的“110 格”；REG-DETAIL 1280@125 的“。64/格”不再拆开；REG 两页的行首孤立“。”已消除。
  - 新问题：禁止“。”出现在行首后，前一个字被一起带到下一行，于是 REG-DETAIL 1920@100、REG-LOCKED 1920@100/150 共 6 行出现末行孤字“们。”或“来。”，并拆开了“它们”“搬过来”。
  - 未确认：REG 两页 1280@125 的地形卡正文被视口底边裁去下半，后面的行看不到。
- B2：本组不涉及。顺带观察：ZH-AGG 右栏首屏末行（供电路径节点行）仍被按钮行半遮。第六批已有此问题，本批的整行规则没有覆盖到这里。
- B3：本组不涉及。顺带观察：ZH-AGG 的“风机底座 · 1×1”标签右内距已加宽，末字不再贴边，和 B3 的改动一致。
- C1：本组不涉及。顺带观察：在 SYS-PROGRESS-DONE 两个变体上，经营概况数值的字重目视分不出差别，不强判。
- 第六批问题：本组 21 行的 batch6_issues 全部为空，没有需要逐条处理的项。

## 新差异（前缀 C2-R9g14B7-）

| ID | 页 / 变体 | 现象 | 严重度 | 是否本批引起 |
|---|---|---|---|---|
| REG-DETAIL-1920-ORPHAN | REG-DETAIL 1920@100 day/night | 地形卡末行只有孤字“们。” | minor | day 对照 before 确认；night 推断 |
| REG-LOCKED-1920-100-ORPHAN | REG-LOCKED 1920@100 day/night | 地形卡末行只有孤字“们。” | minor | 推断 |
| REG-LOCKED-1920-150-ORPHAN | REG-LOCKED 1920@150 day/night | “启用之后”末行只有孤字“来。”，拆开“搬过来” | minor | day 对照 before 确认；night 推断 |
| SYS-PROGRESS-EMPTY-ICON-OVERLAP | SYS-PROGRESS 1920@125 night | 空状态图标压在“· 暂无”上 | major | 否：第六批已存在，此处补记 |
| ZH-AGG-RIGHT-SCROLL-HALF-ROW | ZH-AGG 1280@100 day/night | 右栏供电路径节点行被按钮行半遮 | major | 否：第六批已存在，整行规则未覆盖 |
| ZH-AGG-WARN-WORD-SPLIT | ZH-AGG 1280@100 day/night | 警示框“损/失”拆词 | minor | 否：第六批已存在 |

## 边界声明

- 本组结果由统筹与其他组合并核定。
- 不并入 580 图、538 FAIL、第一批 180 图、第二批 204 图、第三批 108 图、第四批 132 图、第五批 216 图或第六批 1147 图的旧分账。
- 所有发布门槛不受影响。本人不代批准、不签门槛、不宣称视觉通过。
