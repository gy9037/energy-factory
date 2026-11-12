# R9g14 第七批 A3 静态视觉复验 · g11 组小结

范围：FLOW-CANCEL-REPAIR（12）、FLOW-END（4）、FLOW-REPAIR（10），共 26 张第七批 hash 变化图（suite-r3r9g14b7-r2）。26 张全部实际 Read（没有重复 hash）。设计图：三页各读 mockup.png，FLOW-CANCEL-REPAIR / FLOW-REPAIR 另读 mockup-1920-100-day.png；FLOW-END 没读 1920 设计图（本页 1920 只有 150/night 一行），按 mockup.png 判，已注明。before 图读了 4 张（FLOW-CANCEL-REPAIR 2 张，FLOW-END 1 张，FLOW-REPAIR 1 张）。sha256 照清单抄写，本人没有重算。工具只用了 Read/Write。

## 计数

| 页 | PASS | FAIL | PARTIAL | not-viewed |
|---|---|---|---|---|
| FLOW-CANCEL-REPAIR | 0 | 12 | 0 | 0 |
| FLOW-END | 0 | 4 | 0 | 0 |
| FLOW-REPAIR | 0 | 10 | 0 | 0 |
| **组内合计** | **0** | **26** | **0** | **0** |

FAIL 的原因是页面级差异，这些差异本批都没有修，所有行仍在：
- **FLOW-CANCEL-REPAIR**：标题多了“（#1）”，而且是常规字重；正文从 2 行变成 4 行，里面有内部值 G1 和“120 H”；背景是选中设备的右栏加新手教程条，状态栏显示“发电停机”；“继续维修”带焦点描边；1920@100 弹窗偏窄。
- **FLOW-END**：标题字重不对；正文从 4 行变成 6 行，文案和设计不同；“返回”带焦点描边。
- **FLOW-REPAIR**：沿用第五批口径 (c)(d)(e)，另有 C2-R9g14S-STATUSBAR-THEME-MISSING-125-150（1280@125）。

## 各项判定

- **A1–A5、B3**：不在本组（not-in-group）。
- **B1：resolved。**
  - FLOW-REPAIR 10 行、FLOW-CANCEL-REPAIR 10 行看不到“秒寿/命”“10/秒”这类拆词。没有数字和单位被拆开，也没有行首标点。
  - FLOW-CANCEL-REPAIR 1280@100 的 day/night 两张，超温卡被弹窗遮住大半，记 partial。
  - 没看到连接保护带来的行尾空白或溢出。
  - 限定：本组行的第六批 batch6_issues 都是空的，所以只能证明本组这些行没有拆词。
- **B2：not-resolved（FLOW-CANCEL-REPAIR 右栏）。**
  - 任务表点名的 1920@150 “✓ 正常”半行，day 和 night 两张都还在，与第六批图目视相同。
  - 1280@100 的 day/night 两张，“供电路径”标题也是半行，被“取消维修…”压住。
  - 其余 8 行达成。
- **C1**：不是本组指定项。FLOW-END 100% 与 125/150% 的概况数值目视分不出字重，不强判。
- **FLOW-END 连带检查**：未见回退。

## 第六批问题

本组 26 行的 batch6_issues 都是空的，没有需要逐条处理的项。

## 新差异

前缀 C2-R9g14B7-，3 条都不是本批引起，均已对照 before 确认：

1. **C2-R9g14B7-CANCEL-REPAIR-1920-150-PATH-HALFLINE**（major）：1920@150 day/night，右栏供电路径“✓ 正常”半行。这条说明 B2 在该变体没有生效，不是回退。
2. **C2-R9g14B7-CANCEL-REPAIR-1280-100-PATH-TITLE-HALFLINE**（major）：1280@100 day/night，“供电路径”标题半行被按钮压住。
3. **C2-R9g14B7-CANCEL-REPAIR-INTERNAL-H-G1**（major）：12 张全部，弹窗正文有玩家可见的“G1”“120 H”，另有“120不退还”缺空格。依据是 A3 第 1 节第 5 条。这条可能已经在别处登记过，请统筹去重。

另有观察项，未登记：FLOW-REPAIR 1280@100/125 的右栏路径卡被按钮截断，这是旧观察，仍在；“相/邻”跨行断开。

## 声明

- 本组结果由统筹与其他组合并核定。
- 不并入 580 图、538 FAIL、第一批 180 图、第二批 204 图、第三批 108 图、第四批 132 图、第五批 216 图或第六批 1147 图的旧分账。
- 所有发布门槛不受影响。
- 本人不代批准，不签任何门槛，不宣称视觉通过。

产物：`O/acceptance.json`、`O/page-FLOW-CANCEL-REPAIR.json`、`O/page-FLOW-END.json`、`O/page-FLOW-REPAIR.json`、`O/findings.json`、`O/summary.md`（O = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-11-09-r9g14-batch7-a3-review/g11）。没有 commit/PR。
