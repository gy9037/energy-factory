# R9g14 第七批 A3 静态视觉复验 · g03 组 summary

- 组：g03；页面：12SLOT-entry、12SLOT-menu、12SLOT-draft-selected、12SLOT-locate、12SLOT-tutorial、A-01；21 张（第七批与第六批 hash 不同的图）。
- 被验：suite-r3r9g14b7-r2（HEAD cb8dfb8a，见任务文件）。21 张全部实际 Read；sha256 取自 todo.json，未由本人重算。
- 回执：acceptance.json。工具说明：会话开始时误发起 1 次 Bash（内建 `true`，无读写、无输出），此后只用 Read/Write，未改 O 以外文件。
- 判定口径：A3 第 1 节，与效果图一致才算 PASS，PARTIAL 不是 PASS。12SLOT 五页无设计图，无法对照第 1–3 条，无缺陷记 PARTIAL，有裁切/遮挡记 FAIL。A-01 按 todo.json 指定的 pages-r3/A-01 同变体设计图判定（A3 任务文件写 A-01 用 pages-r3-income，口径请统筹核定）。
- before 对照（共 5 张）：entry 1920@150 night、menu 1280@100 night、draft-selected 1280@150 day 与 1920@150 day、locate 1920@150 day。

## 计数

| 页 | PASS | FAIL | PARTIAL | not-viewed |
|---|---|---|---|---|
| 12SLOT-entry | 0 | 0 | 5 | 0 |
| 12SLOT-menu | 0 | 1 | 4 | 0 |
| 12SLOT-draft-selected | 0 | 4 | 0 | 0 |
| 12SLOT-locate | 0 | 2 | 1 | 0 |
| 12SLOT-tutorial | 0 | 1 | 1 | 0 |
| A-01 | 0 | 2 | 0 | 0 |
| **合计** | **0** | **10** | **11** | **0** |

## 各项判定

- A1–A5：不在本组（本组没有帮助页）。附带：本组 21 张玩家可见文字未见“RP”。
- B1：partial。本组不是 B1 指定页；连带检查中 draft-selected 1920@150 的“Enter”没有被拆开，但“方向键移 / 动格锚”仍把“移动”拆到两行（第六批就有，C2-R9g14B7-g03-003）。其他页未见拆词、数字与单位拆开或行首标点，也没有看到连接保护带来的新行尾空白或溢出。
- B2：partial。draft-selected 1280@150 的差额表首屏完整；任务表点名的 **1920@150 day/night 末行“余额 980 金币 → 预计 980 金币”仍被按钮行遮住下半**，与第六批目视一致，未修好（C2-R9g14B7-g03-005，major）。
- B3：不在本组。附带：draft-selected 悬浮标签“… · 3×2”末字留有右内距。
- C1：不在本组；目视分不出 Medium 和 Regular，不强判。A-01 设计稿的数值明显更粗，产品的层级比设计弱。
- 第六批问题：本组 21 行 batch6_issues 都为空，没有需要逐条处理的项。

## 新差异（C2-R9g14B7-g03-*，都不是本批引起，属既有或本批未修好）

| id | 页 / 变体 | 现象 | 严重度 |
|---|---|---|---|
| 005 | draft-selected 1920@150 d/n | 差额表首屏末行被按钮行半遮（B2 点名项未修） | major |
| 006 | locate 1920@150 d/n | 教程浮窗首行“F02 河湾工厂…”上半被标题栏裁去（第六批只记了 1280@150） | major |
| 007 | locate 1920@150 d/n、tutorial 1920@150 n | 教程浮窗压住右栏左缘，右栏多行首字被遮 | major |
| 003 | draft-selected 1920@150 d/n | “方向键移/动格锚”拆词 | minor |
| 001 | menu 1280@100 n、1920@150 d | 建造列表首屏末卡被裁（1280@100 文字行被切开） | minor |
| 004 | draft-selected 1280@150 d/n | 草稿建造列表“太阳能电站”标题下半被裁 | minor |
| 002 | menu 1280@100 n、1920@100 d/n、1920@150 d | 地图副标题字号大于标题 | minor |

A-01 对照设计的页面级差异：收入卡结构不同；已购信息从浮签移到副标题；多出“75%”；底栏缺主题段；顶栏和供电路径字号偏大；经营概况下方留空、按钮偏低；数值层级偏弱。详见 page-A-01.json，推断都是既有差异。

## 声明

- 本组结果由统筹与其他组合并核定。
- 本组结果单独分账，不并入 580 图、538 FAIL、第一批 180 图、第二批 204 图、第三批 108 图、第四批 132 图、第五批 216 图或第六批 1147 图的旧分账。
- 所有发布门槛不受影响。本人不代批准，不签任何门槛，不宣称“视觉通过”。

## 产物（O = R/research/2026-11-09-r9g14-batch7-a3-review/g03）

acceptance.json、page-12SLOT-entry.json、page-12SLOT-menu.json、page-12SLOT-draft-selected.json、page-12SLOT-locate.json、page-12SLOT-tutorial.json、page-A-01.json、findings.json、summary.md。无 commit / PR。
