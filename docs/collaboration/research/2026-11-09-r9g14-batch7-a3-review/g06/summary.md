# R9g14 第七批 A3 静态视觉复验 — g06 组小结

范围：BUILD-PLACE（12 张）、BUILD-REMOTE（3 张）、EXP-03（12 张），共 27 张。都是第七批 hash 与第六批不同的图，三页在 todo.json 中均为“连带（无本页指定项）”。
方法：逐张 Read 被验 PNG（27 张 hash 各不相同，全部实际看过）；设计图共读了 5 张（BUILD-PLACE、EXP-03 各读 mockup.png 和 mockup-1920-100-day.png，BUILD-REMOTE 只读 mockup.png），均没有同变体设计图；before 共读了 4 张（BUILD-PLACE 2 张、BUILD-REMOTE 1 张、EXP-03 1 张），用来判断是否回退。sha256 取自 todo.json，未由本人重算。没有使用 Bash、引擎、GUI 或网络。

## 计数

| 页 | PASS | FAIL | PARTIAL | not-viewed |
|---|---|---|---|---|
| BUILD-PLACE | 0 | 12 | 0 | 0 |
| BUILD-REMOTE | 0 | 3 | 0 | 0 |
| EXP-03 | 0 | 12 | 0 | 0 |
| **组内合计** | **0** | **27** | **0** | **0** |

FAIL 的原因是与设计图之间的页面级差异仍在：地图美术、卡头第二行和缩放百分比、右栏收入卡和警告框、底栏主题段、125/150% 版式、新手教程卡、EXP-03 底栏通知条等，细节见各 page-*.json 的 common_design_diffs。这几页 batch5_page_json 和 batch4_page_json 都是 null，没有既有差异 id 可引用，差异全部按设计图直接比对得出。读过的 4 张 before 与第七批同位置目视没有可分辨差异，没有发现本批回退。

## 各项判定

- A1–A5：不在本组（本组没有帮助页）。本组可见文字中没有“RP”。
- B1：partial。没看到本批引起的新拆词，数字和单位（如“100 热量”）没有拆开。但存在通用断行保护没覆盖到的残留：BUILD-PLACE 警告框“热/修”“会发/生”；EXP-03 1280@100 day 底栏通知条的句号“。”单独折行。这些在第六批已存在，不是本批回退。
- B2：不在本组。本组没有整行规则的接入区域，也没看到相关异常。
- B3：resolved（连带）。BUILD-PLACE 上的“风机底座 · 1×1”标签末字不贴边，没有回退。
- C1：只记观察，不强判。经营概况数值在 100% 和 125/150% 下目视粗细接近，Medium 和 Regular 无法可靠分辨。
- 第六批问题：本组 27 行 batch6_issues 全部为空，没有需要逐条处理的项。

## 新差异（前缀 C2-R9g14B7-）

- g06-01 **major**：EXP-03 1280@100 day 底栏通知条单行放不下，“。”折到被裁的第二行，通知框溢出底栏。对照第六批确认不是本批引起，第六批复验没有记录这一项。
- g06-02 minor：BUILD-PLACE 1920@100 警告框把“热修”拆在两行。day 已对照第六批，确认不是本批引起。
- g06-03 minor：BUILD-PLACE 1920@125/150 警告框把“发生”拆在两行。推断不是本批引起。
- g06-04 minor：BUILD-PLACE 警告框下半大片空白。不是本批引起。
- g06-05 minor：BUILD-PLACE 150% 和 1920@125 下左列末张卡片被截。设计图末卡也被截，且不在 B2 接入区域。
- g06-06 minor：BUILD-REMOTE 和 EXP-03 1280@125/150 收入卡有空行，经营概况卡下方空白。BUILD-REMOTE 已对照第六批，不是本批引起；EXP-03 推断相同。
- g06-07 minor：EXP-03 1920@150 通知条上下内距只有约 1–2px。推断不是本批引起。

## 声明

- 本组结果由统筹与其他组合并核定。本人不代批准，不签任何门槛，不宣称视觉通过。
- 本组结果单独分账，不并入 580 图、538 FAIL、第一批 180 图、第二批 204 图、第三批 108 图、第四批 132 图、第五批 216 图或第六批 1147 图的旧分账。
- 所有发布门槛不受影响。
- 产物（均在 g06 目录下新建）：acceptance.json、page-BUILD-PLACE.json、page-BUILD-REMOTE.json、page-EXP-03.json、findings.json、summary.md。没有 commit 或 PR。
