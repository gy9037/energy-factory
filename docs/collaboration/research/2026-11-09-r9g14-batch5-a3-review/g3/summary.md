# R9g14 第五批 A3 静态复验 g3 组：汇总

- 角色：g3 组唯一执行者（新 Claude 会话）。没有参与 R9g14 实现（d53571e4、1e9105bc、5e0afa24、0e322469、c5d3d974）、此前任何复验（ce3fca11、2dbe0028、c43cc722、91e4ee4d、d887b2b0、ea402080、30353689、c50e869b、ce1ef464、9042f7b8、6425b502），也没有参与 R9d8 设计或审查。模型名不自报。回执见 acceptance.json（accepted_at 写 unknown）。
- 对象：commit 7beec04d（以任务文件为准，本人未核仓库）的截图，O/todo.json 的 48 行（48 个不同 hash，没有 same-hash 行）。
- 读过的资料：两份任务文件；A3 任务第 1 节（读前 50 行）；V4/g3 的 summary.md、findings.json、page-FLOW-ACTIVATE.json，page-FLOW-REPAIR.json 前 12 行；D5/report.md 全文。V4/g1、g2 和 V3 各组没有读。旧差异口径来自 V4/g3。
- 设计图：FLOW-ACTIVATE、FLOW-REPAIR、EXP-04 各读一次 mockup.png 和 mockup-1920-100-day.png。FLOW-REPAIR-DISABLED 无设计图（沿用 V4 的试读记录，本人没有再试读）。
- 工具：只用了 Read 和 Write，没有用 Bash。sha256 照清单抄写，没有由本人重算。没有像素或取色工具，结论都是目视判断。只在 O（g3 目录）下新建了文件。

## 每页计数

| 页 | 行数 | PASS | FAIL | PARTIAL | not-viewed | 实际 Read | same-hash | 文件 |
|---|---|---|---|---|---|---|---|---|
| FLOW-ACTIVATE | 12 | 0 | 12 | 0 | 0 | 12 | 0 | page-FLOW-ACTIVATE.json |
| FLOW-REPAIR | 12 | 0 | 12 | 0 | 0 | 12 | 0 | page-FLOW-REPAIR.json |
| FLOW-REPAIR-DISABLED（无设计图） | 12 | 0 | 12 | 0 | 0 | 12 | 0 | page-FLOW-REPAIR-DISABLED.json |
| EXP-04 | 12 | 0 | 12 | 0 | 0 | 12 | 0 | page-EXP-04.json |
| **组内合计** | **48** | **0** | **48** | **0** | **0** | **48** | **0** | |

48 张全部 FAIL，原因是页面级差异仍在。本批两项改动在相关图上符合要求，但不能让页面变成 PASS。FLOW-ACTIVATE 的 12 个 hash 与第四批同变体 hash 完全相同，推断本页像素没有变化，但仍然逐张看过。

## 第五批 4 项判定

| # | 判定 | 要点 |
|---|---|---|
| 1 | not-in-group | |
| 2 | not-in-group | |
| 3 | **resolved** | 两个页面的禁用按钮都带标注，12/12：FLOW-REPAIR-DISABLED 为“确认热修 · [金币] 120（不可用）”，EXP-04 为“确认购买（不可用）”（与设计图写法一致）。文字完整，没有溢出、截断，也不拥挤。可用态（FLOW-ACTIVATE、FLOW-REPAIR，各 12/12）都没有出现“（不可用）”。带金额时标注放在金额之后，设计图没有示例，仍需设计决定。热修禁用态是演示态。 |
| 4 | **resolved** | 1920@100 day/night 下，禁用金币靠浅色外圈可以认出来，比第四批明显改善。没有深色圆盘，和可用态的明暗关系相反，区别明显。不透明度和亮度数值没有由本人测量。本页没有设计图可对照。 |

第四批已解决的项没有回退：可用态金色按钮金币仍有深色细描边，24/24；热修确认正文没有 G1，单位写“热量”，24/24。

## 新差异（C2-R9g14B5-）

| id | 页 / 变体 | 现象 | 严重程度 | 是否本批引起 |
|---|---|---|---|---|
| EXP04-PAGE-LEVEL-VS-DESIGN | EXP-04 12/12 | 与设计图的页面级差异 (a)-(h)：<br>- 标题字重不同，且多了“E1”；<br>- 说明从 3 行扩为 5 行，多了红色“无法购买”块；<br>- 科技行和底注文案不同；<br>- 预览图改为金色轮廓，图下说明变成两行；<br>- 按钮更宽、字重常规、底色偏暗，“返回”带焦点描边；<br>- 弹窗更高，留有大块空白，1280@125/150 下几乎占满窗口；<br>- 背景多了新手教程条，收入卡内容不同。 | major | 推断否。本组此前没有 EXP-04 复验记录，因此首次列出；是否已在别处登记，本人未核，留给统筹去重 |

未登记、只作观察的项（详见 findings.json）：
- 禁用按钮左右内边距目视略不对称，量级小，未测量。
- REPAIR-DISABLED-BG-WARN-LEFT-CLIP 仍在。
- 1280 下背景供电路径卡仍被截断。

不再看到：
- C2-R9g14B4-REPAIR-DISABLED-NO-UNAVAILABLE-LABEL
- C2-R9g14B4-REPAIR-DISABLED-COIN-FAINT-100

仍在：
- FLOW-ACTIVATE (1)-(7)，12/12。
- FLOW-REPAIR (c)(d)，12/12；(e) 只在 1920@100 出现。FLOW-REPAIR-DISABLED 参照 FLOW-REPAIR 设计，情况相同。
- C2-R9g14S-STATUSBAR-THEME-MISSING-125-150：4 页的 1280@125/150，共 16 张。
- C2-R9g14-REG-LOCKED-1920-ORPHAN-PERIOD：FLOW-ACTIVATE 1920@100。
- C2-R9g14S-REG-LOCKED-AFTER-ORPHAN-PERIOD：FLOW-ACTIVATE 1920@150（推断）。
- C2-R9g14B3-REPAIR-1280-150-BG-PATH-TITLE-OVERLAP：FLOW-REPAIR 1280@150。
- C2-R9g14B4-REPAIR-DISABLED-BG-WARN-LEFT-CLIP：FLOW-REPAIR-DISABLED 1920 三档。

## 分账与边界

- 本组结果（48 张：0 PASS / 48 FAIL / 0 PARTIAL / 0 not-viewed）由统筹与 g1、g2 两组合并核定，本人不代为合并。
- 本组结果不并入以下旧分账：580 图、538 FAIL、第一批 180 图、第二批 204 图、第三批 108 图、第四批 132 图。
- 所有发布门槛不受影响，包括 32 项几何 FAIL、性能、原生运行、Windows、英文、真人首玩、公证和用户 SHA 批准。
- 本人不批准任何事项，不签任何门槛，不宣称“视觉通过”。
- 无 commit，无 PR。
