# R9g14 第七批 A3 静态视觉复验 — g12 组小结

范围：FLOW-REPAIR-DISABLED（10 张）、FLOW-UPGRADE（11 张）、H01（12 张），共 33 张。被验图是 suite-r3r9g14b7-r2 中 hash 与第六批不同的图。方法：用 Read 目视查看 PNG，未重算 sha256，未运行引擎或 GUI。产物都在本目录：acceptance.json、page-*.json、findings.json、summary.md。

## 计数

| 页 | PASS | FAIL | PARTIAL | not-viewed |
|---|---|---|---|---|
| FLOW-REPAIR-DISABLED | 0 | 10 | 0 | 0 |
| FLOW-UPGRADE | 0 | 11 | 0 | 0 |
| H01 | 0 | 12 | 0 | 0 |
| **组内合计** | **0** | **33** | **0** | **0** |

H01 1280@125 和 1280@150 的 day/night 两两同 hash，night 行写 same-hash-as，照抄 day 的结果。其余 31 张都单独看过。

FAIL 的原因：FLOW-REPAIR-DISABLED 没有设计图，而且页面级旧差异仍在。FLOW-UPGRADE 与设计图在正文文案和行数、分隔线、焦点描边、背景右栏上都不一致。H01 的旧差异 HELP-DIALOG-STRUCTURE 仍在，弹窗宽度与设计也不一致。

## 各项判定

- **A1**：not-in-group。顺带看到：H01 玩家可见文字里没有“RP”。
- **A2**：not-in-group。
- **A3**：resolved（H01 12/12）。
  - 底栏是一行三个等高按钮，高度接近设计。
  - 定位按钮文字放得下，保留了“定位：”前缀，没有省略号。
  - 1280@150 下目录完整，当前项可见。
  - H01 在第六批就已经是单行，所以本页只能证明没有回退。
- **A4**：partial（H01）。
  - 已做到：没有 ≥2 字的行尾空白，没有拉松。
  - 问题一：文案“最后再由客户接入站”偏离设计，实现者称需设计决定。
  - 问题二：这处文案在 1280@150 引入新拆词“客/户”“弃/掉”。
- **A5**：not-in-group。
- **B1**：partial。
  - H01：“接入/站”已经消除，但“多/少”12/12 仍在，1280@150 又出现新拆词。
  - FLOW-REPAIR-DISABLED 背景右栏：“秒寿/命”已经消除，但 1920 三档出现“设/施”“相/邻”。
- **B2**：not-in-group。
- **B3**：resolved（连带）。FLOW-* 两页的“风机底座 · 1×1”标签末字不再贴边。
- **C1**：not-in-group，本组不判断。

第六批问题：本组 33 行的 batch6_issues 全部为空，没有需要逐条处理的。

## 新差异

| ID | 页 / 变体 | 现象 | 严重度 | 是否本批引起 |
|---|---|---|---|---|
| C2-R9g14B7-H01-1280-150-NEW-WORD-SPLIT | H01 1280@150 day/night | “最后再由客 / 户接入站”“但电全部弃 / 掉” | minor | 确认 |
| C2-R9g14B7-REPAIR-BG-WARN-REWRAP-SPLIT | FLOW-REPAIR-DISABLED 1920@100/125/150 | 背景超温提示“散热设 / 施”（100%）、“相 / 邻”（125/150%） | minor | 100%：确认；125/150%：推断 |

另有一项观察，不编号：H01 1280@125 第 1 段的次行以“（U）”开头。

仍然存在、但不在本批范围的旧差异，见 findings.json 的 carried_unresolved_not_in_scope。

## 声明

- 本组结果由统筹与其他组合并核定。
- 本组结果不并入以下任何旧分账：580 图、538 FAIL、第一批 180 图、第二批 204 图、第三批 108 图、第四批 132 图、第五批 216 图、第六批 1147 图。
- 所有发布门槛不受影响。本人不代批准、不签门槛、不宣称视觉通过。
- 工具使用：开工时误调用过一次 Bash（`echo noop`，没有读写），之后只用 Read，并只在本目录写文件。已在 acceptance.json 中记录。
