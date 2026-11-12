# R9g14 第八批 A3 静态视觉复验 · g11 组小结

- 范围：FLOW-END（7 张）、FLOW-REPAIR（8 张）、FLOW-REPAIR-DISABLED（8 张），共 23 张，都是第八批 hash 与第七批不同的图（suite-r3r9g14b8-r2，HEAD 62537c90）。
- 方法：用 Read 逐张实际查看全部 23 张（没有同 hash 合并）；设计图读了 4 张（FLOW-END、FLOW-REPAIR 各 mockup.png 与 mockup-1920-100-day.png，都只读一次）；FLOW-REPAIR-DISABLED 没有设计图。before 只读了 1 张：FLOW-REPAIR-1280x720-100-day（第七批）。sha256 取自 todo.json，没有由本人重算。
- 断行按决定第 12 节四条判，两个汉字之间的断行不计。
- 工具违规如实记录：写回执前误调用 1 次 Bash（`true`，没有输出，没有读写文件）；之后只用 Read 与 Write，写文件只在 O/g11 下。已记入 acceptance.json。

## 每页结果

| 页 | PASS | FAIL | PARTIAL | not-viewed |
|---|---|---|---|---|
| FLOW-END | 0 | 7 | 0 | 0 |
| FLOW-REPAIR | 0 | 8 | 0 | 0 |
| FLOW-REPAIR-DISABLED | 0 | 8 | 0 | 0 |
| **组内合计** | **0** | **23** | **0** | **0** |

FAIL 都来自原有的页面级差异：弹窗正文和右栏结构与设计不同，1280@125/150 状态栏缺“主题”段，1920 DISABLED 红条左缘被裁。本批改动没有在这些图上造成新的断行问题。DISABLED 没有设计图，无法判 PASS。

## 各项判定

- **W1：resolved（本组范围）。** 可见文字没有出现行首禁则标点或“×”“→”，数字与单位没有拆开，拉丁/数字串没有拆开。1920 超温警示框现为“10 秒寿 / 命；…散热设施 / 能降温。”，属汉字间断行，不计。
- **W2：resolved（本组范围）。** 本组不含 W2 改动的文案；可见的非段末行没有 ≥2 字行尾空白。1280@125/150 背景超温框大部分被弹窗遮住，无法判断，没有计入。
- **W3：not-in-group。B2b：not-in-group。**
- **B2：not-in-group。** 本组页不在 B2 清单里，但用的是同一个右栏滚动区，所以连带看了：1280 的 12 张 FLOW-REPAIR / DISABLED 已没有半行文字，第七批的“节点被按钮行截去下半”已不在（对照 before 确认）。

## 第七批已知问题

- 已修好：右栏供电路径卡被截成半行（共 8 行有此记录）。
- 按 §12 不计：C2-R9g14B6-r09-01、C2-R9g14B7-REPAIR-BG-WARN-REWRAP-SPLIT（“设 / 施”这个拆点也已不在）。
- 仍在：FLOW-END 页面级 (1)(2)(3)；FLOW-REPAIR / DISABLED 页面级 (c)(d)(e)；STATUSBAR-THEME-MISSING-125-150；BG-WARN-LEFT-CLIP。

第七批文中 (1)(2)(3)、(c)(d)(e) 的原定义本人没有读取；各页 JSON 里的页面级差异是本人对照设计图重新描述的。

## 新差异

- **C2-R9g14B8-g11-01（minor，确认由本批引起）**
  - 位置：FLOW-REPAIR / FLOW-REPAIR-DISABLED 1280 全部 12 张。
  - 现象：右栏“供电路径”卡整行隐藏后只露标题或上边框，卡片没有底边。DISABLED 1280@100 卡片下方约有 50px 空白。
  - 实现者已在 D8 §6 第 1、2 条列为需设计决定，不判为本批未修。

## 声明

- 本组结果由统筹与其他组合并核定。
- 本组单独分账，不并入 580 图、538 FAIL、第一批 180、第二批 204、第三批 108、第四批 132、第五批 216、第六批 1147、第七批 541 的旧分账。
- 所有发布门槛不受影响。
- 本人不代批准，不签门槛，不宣称视觉通过。

产物（O = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-11-10-r9g14-batch8-a3-review/g11/）：acceptance.json、page-FLOW-END.json、page-FLOW-REPAIR.json、page-FLOW-REPAIR-DISABLED.json、findings.json、summary.md。
