# R9g14 第七批 A3 静态视觉复验：g07 组（SET-AUTO、SET-DAY、STATE-BANKRUPT）

- 被验：suite-r3r9g14b7-r2（HEAD cb8dfb8a），O/todo.json 中 14 行（都是与第六批 hash 不同的图）；每张都已实际 Read。sha256 取自清单，本人未重算。
- 设计图：每页读了 mockup.png（1280/100/day）与 mockup-1920-100-day.png；除 SET-AUTO 1280@100 day 外，被验变体都没有同变体设计图，已在各页 JSON 中注明。
- before 图：SET-AUTO 读了 1 张，SET-DAY 2 张（1280@100、1280@125），STATE-BANKRUPT 2 张（1280@150 day、1920@100 day）。
- batch5_page_json / batch4_page_json 均为 null，没有页面级旧差异 id，旧差异按设计图直接描述为“仍在”。
- 我只在 g07 目录下新建了文件。开工时误发了 1 次 Bash 调用（命令是 `true`，无读写、无副作用），违反了“不使用 Bash”，已在 acceptance.json 记录，之后没有再用。

## 每页结果

| 页 | 行数 | PASS | FAIL | PARTIAL | not-viewed |
|---|---|---|---|---|---|
| SET-AUTO | 1 | 0 | 1 | 0 | 0 |
| SET-DAY | 6 | 0 | 6 | 0 | 0 |
| STATE-BANKRUPT | 7 | 0 | 7 | 0 | 0 |
| **组内合计** | **14** | **0** | **14** | **0** | **0** |

FAIL 主要原因是与设计不一致的旧差异，本批都没有修：
- SET-*：标题栏样式（胶囊框，无设置图标）、按钮不等宽、多出“当前界面…”状态行、关闭按钮不是实心橙色、弹窗尺寸不同；SET-DAY 1280@125/150 还缺“不读取电脑凌晨…”说明行和分隔线。
- STATE-BANKRUPT：横幅、告警卡和状态行文案与设计不同；地图缺“G1 · 寿命耗尽”标签；“布局…”是可用态；金币显示 980（设计为 0）。

## 各项判定

| 项 | 判定 | 说明 |
|---|---|---|
| A1–A5 | not-in-group | 本组没有帮助页 |
| B1 | **partial** | 上报的“经营时/间”、行首“。”（SET-DAY）和行首“）；”（STATE-BANKRUPT）已消除（对照 before 图，已验证）。但有两个后果：SET-DAY 6 张的状态行首行行尾出现 4–6 字空白；STATE-BANKRUPT 6 张出现新的拆词“已使/用”。另外，STATE-BANKRUPT 1920@100 的旧拆词“图/纸”仍在（before 图相同） |
| B2 / B3 / C1 | not-in-group | 本组页面没有这些项 |
| 连带（SET-AUTO） | 目视无变化 | 没有新问题，也没有回退 |
| batch6_issues | 无 | 本组 14 行均为空 |

## 新差异

- **C2-R9g14B7-SETDAY-STATUS-TAILGAP**（minor）：SET-DAY 全部 6 个变体，状态行在“主题自动”后断行，首行行尾空 4–6 字，第二行只剩“（经营时间）。”。对照 before 图，确认由本批改动引起；机制是词表连接加上括号/句号禁则，形成约 7 字的不可断单元（推断）。该状态行本身也是设计中没有的多余区块。
- **C2-R9g14B7-BANKRUPT-SHIYONG-SPLIT**（minor）：STATE-BANKRUPT 1280@150 day/night、1920@125 day/night、1920@150 day/night 共 6 张，告警卡出现“已使 / 用）；”拆词。1280@150 day 对照 before 图确认由本批禁则改动引起，其余变体推断同源。

## 说明

- 本组结果由统筹与其他组合并核定。
- 不并入 580 图、538 FAIL、第一批 180 图、第二批 204 图、第三批 108 图、第四批 132 图、第五批 216 图或第六批 1147 图的旧分账。
- 所有发布门槛不受影响；本复验不代批准、不签门槛、不宣称视觉通过。
- 产物：acceptance.json、page-SET-AUTO.json、page-SET-DAY.json、page-STATE-BANKRUPT.json、findings.json、summary.md（均在 `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-11-09-r9g14-batch7-a3-review/g07/`）。
