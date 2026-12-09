# R9g14 第七批 A3 静态复验 · g10 组小结

范围：STATE-READONLY、A-07、BUILD-HOVER、BUILD-INVALID、FLOW-ACTIVATE，共 18 张图（都是第七批 hash 与第六批不同的图）。18 张都实际读过，没有两张 hash 相同。只用了 Read/Write/Edit；sha256 是从 todo.json 抄来的，本人没有重算。本人不代批准，不签任何门槛，不宣称“视觉通过”。

## 计数

| 页 | 张数 | PASS | FAIL | PARTIAL | not-viewed |
|---|---|---|---|---|---|
| STATE-READONLY | 2 | 0 | 2 | 0 | 0 |
| A-07 | 2 | 0 | 2 | 0 | 0 |
| BUILD-HOVER | 4 | 0 | 4 | 0 | 0 |
| BUILD-INVALID | 4 | 0 | 4 | 0 | 0 |
| FLOW-ACTIVATE | 6 | 0 | 6 | 0 | 0 |
| **合计** | **18** | **0** | **18** | **0** | **0** |

18 张全部 FAIL，原因都是页面级旧差异仍在，例如：
- A-07：设计是地图右上角的非模态“离线报告可查看”提示卡，产品是屏幕中央的模态对话框。
- BUILD-HOVER：没有底座高亮和占地标签，右栏也不是设备详情。
- BUILD-INVALID：多出散热警告框和错误条，还多出新手教程卡。
- STATE-READONLY：只读横幅和收入卡的文案、结构与设计不同，状态栏多出大号提示。
- FLOW-ACTIVATE：背景是 REG-LOCKED 页，按钮是可用态，与设计不同（第五批口径 (1)–(7)）。

逐行明细见各 page-*.json。

## 各项判定

- A1–A5：本组没有帮助页（not-in-group）。
- B1（连带）：**partial**。
  - FLOW-ACTIVATE 背景 REG-LOCKED 页：
    - “11/0”拆数字已消除（1280@125 两张）。
    - 孤立“。”已消除，但 1920@100 两张的末行变成单字“们。”，仍是孤字末行。
  - BUILD-INVALID 散热警告框：
    - “100 / 热量”和“热 / 损坏”两处拆分已修好。
    - 但出现新的“发 / 生”拆词，首行也多了行尾空白，4 张都一样，**由本批引起**。
  - 其余 8 张与第六批同位置对比，看不出变化。
- B2：not-in-group。
- B3：not-in-group。本组的悬浮标签末字都是中文，没有贴边。
- C1：只作观察。100% 和 150% 下经营概况数值的目视字重相近，无法确认是不是 Medium，不强判。
- 第六批问题（batch6_issues）：本组 18 行全部为空。
- 旧 id：
  - C2-R9g14S-STATUSBAR-THEME-MISSING-125-150：1280@125 仍在，1920@150 已不在。
  - C2-R9g14-REG-LOCKED-1920-ORPHAN-PERIOD：孤立句号的形态已不在，变成孤字“们。”。
  - REG-LOCKED-AFTER-ORPHAN-PERIOD：该行末尾在图中看不到，无法判断。

## 新差异

| id | 页/变体 | 现象 | 严重度 | 是否本批引起 |
|---|---|---|---|---|
| C2-R9g14B7-G10-01 | BUILD-INVALID 1920@125/150 day/night | 散热警告框“会发 / 生热损坏”把“发生”拆开 | minor | 确认（对照第六批 125 day 同位置） |
| C2-R9g14B7-G10-02 | 同上 | 警告框首行“超过”后约 2–3 字宽的行尾空白（目测） | minor | 确认 |

## 口径声明

- 本组结果由统筹与其他组合并核定。
- 不并入以下旧分账：580 图、538 FAIL、第一批 180 图、第二批 204 图、第三批 108 图、第四批 132 图、第五批 216 图、第六批 1147 图。
- 所有发布门槛不受影响。

产物（O = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-11-09-r9g14-batch7-a3-review/g10）：acceptance.json、page-STATE-READONLY.json、page-A-07.json、page-BUILD-HOVER.json、page-BUILD-INVALID.json、page-FLOW-ACTIVATE.json、findings.json、summary.md。没有 commit/PR。
