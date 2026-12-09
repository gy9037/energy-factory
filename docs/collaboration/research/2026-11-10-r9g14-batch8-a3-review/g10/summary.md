# R9g14 第八批 A3 静态视觉复验 · g10 组汇总

范围：BUILD-HOVER、FLOW-ACTIVATE、FLOW-CANCEL-REPAIR，共 23 张（O/todo.json rows）。23 张都是本人 Read 过的（没有同 hash 的重复图）。只用了 Read/Write，没调用 Bash、引擎、GUI 或网络。sha256 从 todo.json 照抄，**不是本人重算的**。

## 计数

| 页 | 张数 | PASS | FAIL | PARTIAL | not-viewed |
|---|---|---|---|---|---|
| BUILD-HOVER | 3 | 0 | 3 | 0 | 0 |
| FLOW-ACTIVATE | 10 | 0 | 10 | 0 | 0 |
| FLOW-CANCEL-REPAIR | 10 | 0 | 10 | 0 | 0 |
| **合计** | **23** | **0** | **23** | **0** | **0** |

全部 FAIL，原因都是页面级旧差异，跟设计图不一致，本批不在范围内：BUILD-HOVER 缺底座高亮/占地标签，右栏不是设备详情，还多了教程卡；FLOW-ACTIVATE 弹窗背后是信息页，弹窗文案和按钮状态也不同；FLOW-CANCEL-REPAIR 背后右栏是设备详情，弹窗是 4 行文案，还多了教程卡和状态栏通知条。

## 各项判定（只针对本组可见部分）

- **W1：resolved**。去掉词表后，超温说明的断点改到了汉字之间（“寿/命”“相/邻”），按 §12 不计。“10 秒”“100 热量”“110 格”都在同一行。没有看到行首禁则标点、“×”“→”行首、数字串被拆。
- **W2：resolved**（只看到地形说明一处）。新文案“扩建分 3 段，按顺序逐块开放。”在可见变体里没有 ≥2 字的行尾空白。
- **W3：not-in-group**（本组没有帮助页）。
- **B2：partial**。
  - 已修好：任务点名的 FLOW-CANCEL-REPAIR 1280@100“供电路径”标题半行、1920@150“✓ 正常”半行，day/night 都消失了，现在整块隐藏，没有半行文字。
  - 剩余：卡片只露上边框或没有下边框、留下孤立的“↓”箭头、下方有空白。实现者已列为需设计决定（D8 §6 第 1、2 条），记 minor。
  - 回退：1280@150 day/night 把第七批完整可见的“维修进度 0% · 剩 10 秒”整行隐藏了，留下约 45 px 空白。day 已对照 before 图确认，night 是推断。
- **B2b：not-in-group**。

## 新差异

1. **C2-R9g14B8-FCR-1280-150-PROGRESS-HIDDEN**（minor，本批引起；day 已确认，night 是推断）：FLOW-CANCEL-REPAIR 1280@150 右栏的维修进度行被整行规则隐藏，第七批里这一行是完整的。实现者报告只提到“空白 29 px”，没提到原本完整的行被隐藏，请统筹判断是否升为 major。
2. **C2-R9g14B8-FCR-NODE-ARROW-ORPHAN**（minor，本批引起，已确认）：1920@150 供电路径卡只剩第一排节点和孤立的“↓”，卡片没有下边框，下方约 50 px 空白。实现者已列需设计决定。
3. **C2-R9g14B8-FCR-1280-CARD-TOP-EDGE**（minor，本批引起，已确认）：1280@100 右栏末尾只露供电路径卡的上边框，下方约 20 px 空白。实现者已列需设计决定。

## 第七批已知问题

- 已修好：FLOW-CANCEL-REPAIR 两处半行（1280@100、1920@150）。
- 按 §12 不计：FLOW-ACTIVATE 1920@100“们。”是段末单字；“搬过/来”、超温说明“寿/命”“设/施”是汉字间断行。
- 仍在：
  - 所有页面级差异；
  - FLOW-ACTIVATE 1280@125 背景地形卡首行在视口底被截去下半，状态栏也没有“主题”段；
  - 1920@150 弹窗压住背景“启用资金”行；
  - FLOW-CANCEL-REPAIR 1280@125 只露卡片上边框。
- 回退：1280@150 维修进度行，即上面第 1 条。

## 分账声明

本组结果由统筹和其他组合并核定。单独分账，不并入 580 图、538 FAIL、第一批 180、第二批 204、第三批 108、第四批 132、第五批 216、第六批 1147、第七批 541 的旧分账。所有发布门槛不受影响。本复验不代批准，不签任何门槛，不宣称“视觉通过”。

## 产物

`O/acceptance.json`、`O/page-BUILD-HOVER.json`、`O/page-FLOW-ACTIVATE.json`、`O/page-FLOW-CANCEL-REPAIR.json`、`O/findings.json`、`O/summary.md`（O = `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-11-10-r9g14-batch8-a3-review/g10`）。
