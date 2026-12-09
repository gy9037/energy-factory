# R9g14 第九批 A3 静态视觉复验 · g05 组汇总

范围：STATE-HALT、STATE-STALE-LOCK、T-06、T-08、A-02、A-03、A-08，共 36 张（todo.json rows，均为第九批与第八批 hash 不同的图）。只用 Read/Write，未调用 Bash、引擎、GUI 或网络。sha256 取自 todo.json，未由本人重算。

## 逐页计数

| 页 | 张数 | PASS | PARTIAL | FAIL | not-viewed | 备注 |
|---|---|---|---|---|---|---|
| STATE-HALT | 10 | 0 | 0 | 10 | 0 | 读 before 1 张（1280/125/day） |
| STATE-STALE-LOCK | 5 | 0 | 0 | 5 | 0 | |
| T-06 | 12 | 0 | 0 | 12 | 0 | 可见变化只在备份目录时间戳 |
| T-08 | 5 | 0 | 0 | 5 | 0 | |
| A-02 | 1 | 0 | 0 | 1 | 0 | 对照同变体设计图；读 before 1 张 |
| A-03 | 1 | 0 | 0 | 1 | 0 | 对照同变体设计图 |
| A-08 | 2 | 0 | 0 | 2 | 0 | 1280/100/night 与 STATE-STALE-LOCK 1280/100/night 同 hash，按 same-hash 照录；读 before 1 张 |
| **合计** | **36** | **0** | **0** | **36** | **0** | viewed=true 35 张，same-hash 1 张 |

FAIL 全部源于与效果图的既有设计差异（横幅/弹窗文案、收入卡写法、底栏消息条、主题段、焦点描边、分隔线内缩、1920 字号层级等），不是本批引起。

## 本批各项判定

- X1、X2、X3、X4、X5、X6：not-in-group（本组无 EXP 页、无扩建弹窗）。
- R1：not-in-group（无 FLOW-CANCEL-REPAIR）。
- R2：not-in-group（无 FIRSTRUN-tutorial）。
- B2b：not-in-group（无 12SLOT-locate / 12SLOT-tutorial）。
- 整行规则不回退：**resolved（只限本组样本）**。只有 A-02 1280@150 night 左栏建造列表是首屏被裁的可滚动区：末张卡两行文字完整，仅卡片下边框被裁，与 before 目视一致。其余 35 张没有被裁的文字行。本组看不到墨迹带规则让原先隐藏的行重新出现的例子，所以只能说明这些图里没有回退。
- 断行 §12.2：36 张未见四条标准下的问题；按 §12 不计的汉字间断行有 STATE-HALT 1280@150 day/night“请重 / 试保存。”和 STATE-STALE-LOCK 1280@150 night“已 / 关闭后可接管。”。
- 连带变化：没有看到文字消失、截断或布局跳动。已读 before 的 3 张（STATE-HALT 1280/125/day、A-02 1280/150/night、A-08 1280/100/night）与 before 目视无可辨差异。T-06 的 hash 变化推断来自备份目录时间戳。

## 旧问题（prev_review）

- 未解决：STATE-HALT P1–P6、C2-R9g14B7-G08-03（1920@125 概况标题间距）、STATE-STALE-LOCK 各项设计差异、T-06 R1–R7 与 1920 字号层级、T-08 全部设计差异、A-02 与 A-03 全部设计差异。
- C2-R9g14B7-G08-02（1920@125 night“0研究点”缺空格）：本图看起来像有窄空格，但无法确认，**保守记为未解决**，请统筹核定。
- 不计：C2-R9g14B7-G08-01（汉字间断行，§12）。

## 新差异

无 C2-R9g14B9- 新差异。以下各项都推断为既有，可见的 before 均与本批一致，因此不单列：A-08 横幅文案与设计不同；A-08 与 STATE-STALE-LOCK 共用同一只读画面；125% 收入卡第二、三行之间有空隙。本组没有看到 D9 §6 列为“需设计决定”的事项。

## 声明

- 本组结果由统筹与其他组合并核定。
- 本组单独分账，不并入 580 图、538 FAIL、第一批 180、第二批 204、第三批 108、第四批 132、第五批 216、第六批 1147、第七批 541、第八批 437 的旧分账。
- 所有发布门槛不受影响（32 项几何 FAIL、性能、原生、Windows、英文、真人首玩、公证等）。
- 本人不代批准，不签任何门槛，不宣称视觉通过。

## 产物

O = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-11-10-r9g14-batch9-a3-review/g05/
acceptance.json、page-STATE-HALT.json、page-STATE-STALE-LOCK.json、page-T-06.json、page-T-08.json、page-A-02.json、page-A-03.json、page-A-08.json、findings.json、summary.md。无 commit / PR。
