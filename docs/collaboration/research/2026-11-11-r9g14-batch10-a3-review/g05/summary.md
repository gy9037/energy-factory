# R9g14 第十批 A3 静态视觉复验 — g05 组汇总

范围：STATE-HALT、STATE-READONLY、STATE-STALE-LOCK（todo.json 13 张，均为第十批与第九批 hash 不同的图）。
STATE-HALT 由前一会话完成；STATE-READONLY、STATE-STALE-LOCK 与汇总由续做会话完成（见 acceptance.json、acceptance-cont.json、progress.md）。

## 计数

| 页 | PASS | FAIL | PARTIAL | not-viewed |
|---|---|---|---|---|
| STATE-HALT | 0 | 7 | 0 | 0 |
| STATE-READONLY | 0 | 1 | 0 | 0 |
| STATE-STALE-LOCK | 0 | 5 | 0 | 0 |
| **合计** | **0** | **13** | **0** | **0** |

全部 13 张 path 均由执行会话实际 Read（viewed: true），无同 hash 照抄行。FAIL 均来自既有设计差异（横幅文案/按钮位、收入卡写法、状态栏通知条与主题段、“布局…”可用与 75% 读数等），不是第十批引起。

## 本批各项

- A1 差额表：not-in-group
- B1 卡片：not-in-group（本组卡片均完整可见，无被裁卡场景；未见回退）
- C1 教程浮窗：not-in-group
- D2 H02 帮助：not-in-group
- 整行规则：resolved（13 张首屏均无半行；本组无滚动到底画面）

## 断行（§12 四条）

0 条。汉字间断行（HALT 1280@150 “请重 / 试保存。”、STALE-LOCK 1280@150 “已 / 关闭后可接管。”）按 §12 不计。

## 新差异

无。观察：STATE-STALE-LOCK 与 STATE-READONLY 的横幅、状态栏文案完全相同，两态画面不可区分（设计中陈旧锁为“存档仍被占用”），属既有设计差异 S1，非第十批引起。

## 说明

本组结果由统筹与其他组合并核定；单独分账，不并入 580 图、538 FAIL、第一批 180、第二批 204、第三批 108、第四批 132、第五批 216、第六批 1147、第七批 541、第八批 437、第九批 277 的旧分账；所有发布门槛不受影响。本复验不代批准、不签门槛、不宣称视觉通过。sha256 均取自 todo.json，未由本人重算。
