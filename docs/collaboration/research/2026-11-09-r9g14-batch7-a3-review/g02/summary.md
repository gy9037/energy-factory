# R9g14 第七批 A3 静态复验 · g02 组汇总

范围：12SLOT-draft、12SLOT-help、12SLOT-settings，共 36 张（todo.json rows）。三页 design_dir 均为 null（无设计图），按任务表与 A3 第 1 节判定。没有设计图就无法确认“与效果图一致”，所以无可见缺陷的行最高只记 PARTIAL，没有记 PASS。

方法：每张 path 都实际 Read（help 1280@125、1280@150 的 night 与 day 同 hash，各只读一次，按 same-hash 照抄结果）。before 读了 3 张：draft 1280@100 day、help 1280@150 day、settings 1280@100 day。sha256 取自 todo.json，未由本人重算。工具情况：开工前误调用 Bash 两次（`echo skip`、`true`，无读写），之后只用 Read，并只在 O 下 Write。详见 acceptance.json。

## 每页计数

| 页 | PASS | FAIL | PARTIAL | not-viewed |
|---|---|---|---|---|
| 12SLOT-draft | 0 | 10 | 2 | 0 |
| 12SLOT-help | 0 | 12 | 0 | 0 |
| 12SLOT-settings | 0 | 10 | 2 | 0 |
| **组内合计** | **0** | **32** | **4** | **0** |

PARTIAL 4 张：draft 1280@150 day/night 和 settings 1280@125 day/night。这 4 张没有发现缺陷，只因为没有设计图才不能判 PASS。

help 12 张 FAIL 的共同原因是 H14 多出“本地进度（已保存）”段，实现者把它留给设计决定。如果设计决定保留这一段，1280@125 day/night 两张就没有其他可见缺陷了。

## 各项判定（本组可见部分）

- A1：resolved。H14 可见文字里没有 RP。本组看不到 H04/H11。
- A2：not-in-group。本组帮助图都是 H14。
- A3：resolved。6 种窗口×缩放下底栏都是一行四个等高按钮，保留“定位：”前缀，没有省略，底栏比第六批明显变矮。1280@150 目录 H01–H14 全部可见，当前项可见。底栏高度和多定位按钮的形式是否符合设计，因为没有设计图无法核对，实现者称需设计决定。
- A4：not-in-group（不显示 H05/H02/H10）。H14 有“不/代表”孤字、“教/程”拆词，记入新差异 004。
- A5：partial。仍在（实现者称需设计决定）：H14 本地进度段。
- B1：partial。上报项已修：draft 不再把“Enter”拆成“Ente/r”；settings 行首“）。”已消除。但 settings 状态行出现了新的 3–5 字行尾空白（新差异 002，确认由本批改动引起）。draft/help 还有词表外拆词（新差异 003、004）。
- B2：partial。help 目录顶半行已消除。draft 差额表首屏末行在 8/12 张（1280@100、1920@100/125/150，各 day/night）仍被按钮行遮住下半，只有 1280@125/150 修好。
- B3、C1：not-in-group。

## 第六批问题

- C2-R9g14B6-001（draft 1920@150 “Ente/r”）：resolved（day/night）。
- C2-R9g14B6-002（draft 1920@100 差额表末行“续”被裁）：not-resolved（day/night）。

## 新差异

| id | 页 | 变体 | 现象 | 严重度 | 是否本批引起 |
|---|---|---|---|---|---|
| C2-R9g14B7-g02-001 | 12SLOT-draft | 1280@100、1920@125、1920@150（day/night） | 差额表首屏末行被按钮行遮住下半（第六批未记的变体） | major | 否（1280@100 与 before 相同）；1920@125/150 未对照 |
| C2-R9g14B7-g02-002 | 12SLOT-settings | 除 1280@125 外 10 张 | 状态行“（经营时间）。”整体换行，首行行尾空 3–5 字 | minor | 确认（1280@100 对照 before） |
| C2-R9g14B7-g02-003 | 12SLOT-draft | 1280@100/125、1920@100/125 | 词表外拆词：“继/续”“未/应用”“选种/类” | minor | 否（推断，既有） |
| C2-R9g14B7-g02-004 | 12SLOT-help | 1280@100、1920 全部、1280@150 | “不/代表”孤字；“教/程”拆词（before 已有） | minor | “教/程”否；“不/代表”未确认 |

不作判定的观察见 findings.json 的 not_judged_observations。

## 口径声明

- 本组结果由统筹与其他组合并核定。
- 不并入 580 图、538 FAIL、第一批 180 图、第二批 204 图、第三批 108 图、第四批 132 图、第五批 216 图或第六批 1147 图的旧分账。
- 所有发布门槛不受影响。本人不代批准、不签门槛、不宣称视觉通过。

## 产物（O = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-11-09-r9g14-batch7-a3-review/g02/）

acceptance.json、page-12SLOT-draft.json、page-12SLOT-help.json、page-12SLOT-settings.json、findings.json、summary.md。无 commit / PR。
