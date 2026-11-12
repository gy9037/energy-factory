# R9g14 第七批 A3 静态视觉复验：g17 组（H14、LAY-01、LAY-02）

- 被验：suite-r3r9g14b7-r2 中第七批 hash 与第六批不同的 32 张（清单 `O/todo.json`）。sha256 取自清单，未由本人重算。
- 方法：A3 第 1 节（与效果图一致才算 PASS，PARTIAL 不是 PASS）。每张 path 都实际看过；同 hash 的 2 行（H14 1280@125 night、1280@150 night）照抄 day 结果。设计图每页读 2 张（mockup.png、mockup-1920-100-day.png），其余变体没有同变体设计图。before_path 读了 2 张：LAY-01 1280@100 day、LAY-02 1920@100 day。
- 工具说明：开工前误调用过一次 Bash（`echo noop`，无读写），违反“不使用 Bash”的约定，已在 acceptance.json 中披露；此后只用 Read/Write。

## 每页计数

| 页 | 张数 | PASS | FAIL | PARTIAL | not-viewed |
|---|---|---|---|---|---|
| H14 | 12 | 0 | 12 | 0 | 0 |
| LAY-01 | 12 | 0 | 12 | 0 | 0 |
| LAY-02 | 8 | 0 | 8 | 0 | 0 |
| **合计** | **32** | **0** | **32** | **0** | **0** |

FAIL 的主要原因是页面级旧差异仍在：H14 有 HELP-DIALOG-STRUCTURE、本地进度段和底栏按钮形式；LAY-01/LAY-02 整页结构与设计不同。这些都不是本批的修复范围。

## 各项判定（只看本组页面）

| 项 | 判定 | 要点 |
|---|---|---|
| A1 | resolved（H14） | 没有“RP” |
| A2 | not-in-group | — |
| A3 | partial | H14 不再竖向堆叠，一行四个等高按钮，底栏高度接近设计；所有变体都是全文，没有去前缀或省略；1280@150 目录完整，当前项可见。但形式与设计的单个“定位相关入口”不同（需设计决定） |
| A4 | resolved（排版）；文案偏离另记 | 行尾空白都不到 2 字，没有拉松或孤字；“明确的”和去掉引号的“导览已阅”与设计原文不同 |
| A5 | 仍在（实现者称需设计决定） | H14 本地进度段仍在 |
| B1 | partial | “导览已 / 阅”已经不拆；“教 / 程”（1280@150）仍拆 |
| B2 | not-resolved（差额表组件，非本组指定项） | LAY-01 有 8/12 张差额表首屏末行被按钮行半遮，第六批就有，本批没有改善，和实现者的断言结论不一致 |
| B3 | partial | day 右内距正常（resolved）；night 下层 ✓ 从标签末端透出，和“1”重叠 |
| C1 | not-in-group | 只记了观察：目视分不出字重，不判 |

第六批问题：本组 32 行 batch6_issues 都是空的，不需要处理。

## 新差异

| ID | 页 / 变体 | 严重度 | 是否由本批引起 |
|---|---|---|---|
| C2-R9g14B7-LAY01-DIFF-TABLE-HALF-LINE | LAY-01 1280@100、1920@100/125/150 day/night；LAY-02 背景 | major | 否（确认：第六批就有）；B2 修复在这里没有生效 |
| C2-R9g14B7-LAY01-NIGHT-TAG-CHECK-SHOWTHROUGH | LAY-01 night 6 张 | minor | 推断否 |
| C2-R9g14B7-H14-1280-150-JIAOCHENG-SPLIT | H14 1280@150 day/night | minor | 否（第五批已记） |
| C2-R9g14B7-LAY01-WORD-SPLIT | LAY-01/LAY-02 背景，多变体 | minor | 推断否 |
| C2-R9g14B7-LAY01-BUILD-LIST-HALF-CARD-1280-150 | LAY-01 1280@150 | minor | 推断否 |

详见 `findings.json` 和 `page-*.json`。

## 声明

- 本组结果由统筹与其他组合并核定。
- 不并入 580 图、538 FAIL、第一批 180 图、第二批 204 图、第三批 108 图、第四批 132 图、第五批 216 图或第六批 1147 图的旧分账。
- 所有发布门槛不受影响。本人不代批准、不签门槛、不宣称视觉通过。
- 产物（均在 O 下）：acceptance.json、page-H14.json、page-LAY-01.json、page-LAY-02.json、findings.json、summary.md。无 commit/PR。
