# R9g14 第六批（字体接入）A3 静态视觉复验 — r06 组（补看组）汇总

- 范围：O/todo.json 36 行，页面 STATE-BANKRUPT、STATE-READONLY、STATE-STALE-LOCK。被验截图来自 suite-r3r9g14b6-r2（第六批，commit d14d6696）；before 来自 suite-r3r9g14b5。
- 方法：只用 Read 看 PNG，在本目录下用 Write 新建文件。sha256 抄自 todo.json，**未由本人重算**。没有用引擎、GUI 或网络。
- 过程如实记录：开工前误调用了两次 Bash（`echo skip`、`true`），没有读写、没有副作用，但违反了“不使用 Bash”的要求；此后未再使用。acceptance.json 中也已记录。
- 实际 Read 的被验图共 25 张：BANKRUPT 12、READONLY 12、STALE-LOCK 1。STALE-LOCK 其余 11 行的 sha256 与 READONLY 同变体完全相同，按规则标为 same-hash-as 并照抄结果。
- 读了 4 张 before（每页不超过 2 张）：BANKRUPT 1280@150 day、1280@125 day；READONLY 1280@150 day、1920@100 day。未读设计图。

## 计数

| 页 | 行数 | font-ok | font-issue | not-viewed |
|---|---:|---:|---:|---:|
| STATE-BANKRUPT | 12 | 8 | 4 | 0 |
| STATE-READONLY | 12 | 12 | 0 | 0 |
| STATE-STALE-LOCK | 12 | 12 | 0 | 0 |
| **组内合计** | **36** | **32** | **4** | **0** |

本组没有 blocker 或 major。

## 问题列表（详见 findings.json）

1. **C2-R9g14B6-r06-01（minor）** STATE-BANKRUPT 1920×1080@125（day、night 各一张）：红色卡片正文第二行以“；”开头，出现行首标点。没有对照该变体的 before，是否由换字体引起**未确认**。
2. **C2-R9g14B6-r06-02（minor）** STATE-BANKRUPT 1920×1080@150（day、night 各一张）：同一卡片第二行以“）；”开头。没有对照该变体的 before，是否由换字体引起**未确认**。
   - 推断：这两处可能是既有问题。依据是同页 1280@150 的“）；”行首在第五批 before 中完全相同（已对照）。本页 before 配额已用完，这两处请统筹或其他组核对第五批 1920@125/150。

## 未计入的观察

- 缺字：25 张图都没有看到方块、问号或回退字形；“✓”“—”“…”“×”都正常显示。
- 符号：“·”分隔符（顶栏日期、副标题、地块标签、“累计收入 · 近60秒”、底栏提示）和“8×8”中的“×”在全角下明显偏松，但都没有溢出或截断，属实现者列出的需设计决定项 1。本组页面没有建造提示里的“×”前缀，无法评估那一处。
- 省略号从第五批的“...”变成单字形“…”，按钮内显示完整。
- 已对照第五批确认**不是本批引入**的问题：BANKRUPT 1280@150 的“）；”行首；BANKRUPT“图/纸保留”拆词（1280@125，1920@100 推断相同）；READONLY 1280@150 横幅三行断行；READONLY 1920@100 底部提示条文字贴近下缘。
- 数字和拉丁字母：980、0.00、8 台、0 研究点、F01、75%/79%、06:00 都清楚；右对齐的值列整齐。

## 字重层次（总体观察）

- 加粗角色用 Medium：页标题“本轮已结束/收入与供电”、卡片标题“本轮状态/新一轮/供电路径/经营概况”、右列值“本轮已停止/已使用/8 台/售电优先”、供电节点名。它们和 Regular 正文**仍能分辨**，但差别小，主要靠字号和颜色区分。字号最小的 1920@100 档层次最弱，但不影响读取，没有记为 font-issue。
- 第五批中右列值（如“本轮已停止”）在部分档位是常规字重，本批统一为 Medium，标签与值的对比反而更清楚一些。

## 声明

- 本组结果由统筹与其他组合并核定。
- 本组不判定页面整体 PASS/FAIL，不宣称“视觉通过”，不代批准，不签任何门槛。
- 本组结果不并入 580 图、538 FAIL、第一批 180 图、第二批 204 图、第三批 108 图、第四批 132 图或第五批 216 图的旧分账。
- 所有发布门槛不受影响。
- 产物（均在 /Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-11-09-r9g14-batch6-font-a3-review/r06/）：acceptance.json、page-STATE-BANKRUPT.json、page-STATE-READONLY.json、page-STATE-STALE-LOCK.json、findings.json、summary.md。
