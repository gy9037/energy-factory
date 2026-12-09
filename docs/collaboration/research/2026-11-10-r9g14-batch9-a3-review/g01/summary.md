# R9g14 第九批 A3 静态视觉复验 · g01 组汇总

- 范围：O/todo.json rows 共 33 张（第九批 suite-r3r9g14b9 中与第八批 hash 不同的图），9 页。本人对 33 张 path 全部实际 Read（无同 hash 重复）。读了 before 1 张：A1-fit 1280@125。
- 设计图：本组 9 页 design_dir 均为 null，无设计图。按 A3 §1，无法确认与效果图一致，最好只能记 PARTIAL。
- 工具：只用 Read / Write，只在本目录新建文件；未调用 Bash，未运行引擎/GUI/网络。sha256 取自 todo.json，未由本人重算。

## 每页计数

| 页 | 张数 | PASS | PARTIAL | FAIL | not-viewed |
|---|---|---|---|---|---|
| A1-build | 2 | 0 | 2 | 0 | 0 |
| A1-default | 2 | 0 | 2 | 0 | 0 |
| A1-fit | 2 | 0 | 2 | 0 | 0 |
| A1-selected | 3 | 0 | 3 | 0 | 0 |
| FIRSTRUN-tutorial | 1 | 0 | 1 | 0 | 0 |
| 12SLOT-locate | 9 | 0 | 7 | 2 | 0 |
| 12SLOT-tutorial | 9 | 0 | 7 | 2 | 0 |
| 12SLOT-entry | 3 | 0 | 3 | 0 | 0 |
| 12SLOT-settings | 2 | 0 | 2 | 0 | 0 |
| **合计** | **33** | **0** | **29** | **4** | **0** |

4 张 FAIL 都是 12SLOT-locate / 12SLOT-tutorial 1280@150 day/night：教程浮窗整窗居中，压住右栏和顶栏（major，既有）。这一项已列为需设计决定（D8 §6 / D9 报告 §6），不算本批未修。

## 各项判定

| 项 | 判定 | 依据 |
|---|---|---|
| X1–X6 | not-in-group | 本组没有扩建弹窗图 |
| R1 | not-in-group | 本组没有 FLOW-CANCEL-REPAIR 图 |
| R2 | **resolved** | FIRSTRUN-tutorial 1280@100：浮窗上沿约 y 114，位于工具条下方。地图标题“F01 平原试验站”和工具条完整可见，没有残边；浮窗右缘约 937，右栏从约 950 开始，不压右栏；浮窗内容完整 |
| B2b 不回退 | **resolved** | 18 张 locate/tutorial 图中，首行都没被标题栏裁掉；1920@150 和 1280@100 都不压右栏。1280@100 两页的浮窗也随 R2 下移，地图标题露出来了 |
| 整行规则不回退 | **resolved** | 本组所有滚动区的首屏首行和末行都没有半行；原本整行隐藏的定位按钮行仍是整行隐藏，没有变成半行。本组没看到“原来隐藏的行重新出现”的情况 |

## 已知旧差异（prev_review）

- 已不在：C2-R9g14B8-FIRSTRUN-TUT-TITLE-SLIVER；12SLOT-locate 1280@100 浮窗压地图标题；设置页行尾约 5 字空白（仍保持已修）。
- 仍在、不计（已列需设计决定）：1280@150 浮窗压右栏/顶栏；定位按钮行整行隐藏后下方约一行空白。
- 仍在（既有，非本批）：A1-build 建造列表末卡被截断；“当前收入”标签比数值大；FIRSTRUN 说明行左缘不齐；1920@125 浮窗标题没有折叠条；12SLOT-entry 1280@125 的“75%”对齐。

## 新差异

- C2-R9g14B9-12SLOT-ENTRY-1920-150-TUTCARD-SMALL（minor，非本批引起，推断）：1920@150 下新手教程卡正文明显小于右栏正文。
- C2-R9g14B9-12SLOT-SETTINGS-TITLE-BAR-TIGHT（minor，非本批引起，推断）：“设置 · 仅本次会话”标题文字贴近标题条下边框。
- 本组没有发现由第九批引起的新截断、溢出、遮挡或断行问题（§12.2 四条均无）。

## 说明

- 本组结果由统筹与其他组合并核定。本组不代批准、不签门槛、不宣称视觉通过。
- 单独分账，不并入 580 图、538 FAIL、第一批 180、第二批 204、第三批 108、第四批 132、第五批 216、第六批 1147、第七批 541、第八批 437 的旧分账。
- 所有发布门槛（32 项几何 FAIL、性能、原生、Windows、英文、真人首玩、公证等）不受影响。
- 产物：acceptance.json、page-A1-build.json、page-A1-default.json、page-A1-fit.json、page-A1-selected.json、page-FIRSTRUN-tutorial.json、page-12SLOT-locate.json、page-12SLOT-tutorial.json、page-12SLOT-entry.json、page-12SLOT-settings.json、findings.json、summary.md（均在本目录）。
