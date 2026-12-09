# R9g14 第四批 A3 静态复验 g1 组：汇总

- 角色：g1 组唯一执行者（新 Claude 会话）。我没有参与 R9g14 实现（d53571e4、1e9105bc、5e0afa24、0e322469）、此前任何复验（ce3fca11、2dbe0028、c43cc722、91e4ee4d、d887b2b0、ea402080、30353689、c50e869b），也没有参与 R9d8 设计或审查。模型名不自报。回执见 `acceptance.json`（accepted_at 写 unknown）。
- 对象：commit `57d43e62`（feature/ui-r9g14-batch4）的截图。依据 D4/report.md 和任务文件，本人没有核对仓库。范围是 `O/todo.json` 的 48 行：DEV-EMPTY、DEV-DETAIL、A-02、A-03，每页 12 行。
- 读过的资料：两份任务文件、A3 验收第 1 节、V3/g1 的 summary.md 和 findings.json、V2/g1 的 summary.md 和 findings.json、D4/report.md。V3/g2、g3 的文件没有读，因为它们的页面不在本组。
- 设计图：
  - DEV-EMPTY、DEV-DETAIL：只读了 `mockup.png` 和 `mockup-1920-100-day.png`。其余变体注明“无同变体设计图”，没有列目录核实。
  - A-02：读了 8 张同变体设计图。1280@150 night 和 1920 night 共 4 张没读，用同缩放的 day 设计图作参照。
  - A-03：读了 6 张 day 同变体设计图。6 张 night 没读，同样用 day 设计图作参照。
  - 每张设计图最多读了一次。
- 实际 Read 了 46 张产品图。DEV-EMPTY 1280@125/150 night 两行的清单 hash 与对应 day 相同，标为 `same-hash-as`，结果照抄。sha256 都照清单抄写，没有由本人重算。
- 另外读了 2 张第三批旧图作对照，不计入被验行：DEV-EMPTY 1280@150 day 和 A-02 1920@100 day。
- 只在 O 下新建了文件。没有运行引擎、GUI 或产品。
- **过程说明**：开工前我误触发了一次 Bash 调用，命令只是 `echo`，没有读写任何文件。这违反了“不要使用 Bash”的要求，在此如实记录。之后只用了 Read 和 Write。

## 每页计数

| 页 | 行数 | PASS | FAIL | PARTIAL | not-viewed | 实际 Read | same-hash | 文件 |
|---|---|---|---|---|---|---|---|---|
| DEV-EMPTY | 12 | 0 | 12 | 0 | 0 | 10 | 2 | page-DEV-EMPTY.json |
| DEV-DETAIL | 12 | 0 | 12 | 0 | 0 | 12 | 0 | page-DEV-DETAIL.json |
| A-02 | 12 | 0 | 12 | 0 | 0 | 12 | 0 | page-A-02.json |
| A-03 | 12 | 0 | 12 | 0 | 0 | 12 | 0 | page-A-03.json |
| **组内合计** | **48** | **0** | **48** | **0** | **0** | **46** | **2** | |

48 张全部判 FAIL，原因都是页面级旧差异仍在（按 V3/g1、V2/g1 的口径记“仍在：<id>”）。本批第 1 项在 DEV-EMPTY 上已落实；副作用核对显示其余三页设计本就加粗的关键数值没有受影响。

## 第四批 5 项判定

| # | 项 | 判定 | 要点 |
|---|---|---|---|
| 1 | DEV-EMPTY 正文金额字重 | **resolved** | 12/12 张中“360”“1×1”目视为常规字重，与同句中文一致。与第三批同变体旧图对照，旧图数字明显加粗。字宽、基线正常，没有上下错位；金币图标的尺寸、颜色、基线不变。该页整体仍 FAIL。 |
| 1-副作用 | DEV-DETAIL / A-02 / A-03 加粗数值 | 未受影响 | DEV-DETAIL 值行（0 / 0 热量 / 590 秒 / T1-01）、A-02 设备参数、价格和卡片、A-03 参数格（24 / 0 / 590）中的数字仍是原主题字面。A-02 1920@100 与第三批旧图目视一致。DEV-DETAIL 1920 完整详情卡内数字变为常规，这是 D4 声明的预期变化，字形和基线正常。 |
| 2 | 金色按钮金币对比 | not-in-group | 属 g3 |
| 3 | H05 等级链折行 | not-in-group | 属 g2 |
| 4 | 残余内部代号 | not-in-group | 属 g2/g3；本组页面中没有看到 kind 代号 |
| 5 | 禁用态补证 | not-in-group | 属 g3 |

## 新差异（C2-R9g14B4-）

| id | 页 / 变体 | 严重度 | 是否本批引起 | 内容 |
|---|---|---|---|---|
| A03-DAY-SELECT-BOX-FAINT | A-03 day 6 张 | minor | 否（推断） | day 变体中风机底座的黄色选中框几乎看不到，night 变体可见；设计图各变体都有明显黄框。D4 称 A-03 多个变体与第三批逐字节相同。本人没有对照第三批 A-03 旧图，也没有查到此前的同类记录，统筹可以合并到旧 id。 |

本批改动本身没有引入新差异。

## 仍在的旧差异（摘要，详见 findings.json c 段）

- **DEV-EMPTY**：EXTRA-FILTER-BAR；BODY-WORDING；常规字重标题；实线框（设计为虚线框）；STATUSBAR-THEME-MISSING-125-150；NIGHT-BYTE-IDENTICAL。
- **DEV-DETAIL**：PANEL-CONTENT 非代号部分；UPGRADE-VALUE-ORPHAN-CHAR；NAV-BUILD-NOT-ACTIVE；FULLCARD-SCROLL-CUT（1920@150）；RESIDUAL-TECH-WORDING；V1 DEV-LIST 同类。
- **A-02**：V1 (a)–(g) 同类；PRICE-SUB-STYLE；CARD-THOUSANDS；焦点描边压字。
- **A-03**：SUBTITLE-SIZE；按钮文案；设备详情链接；缩放文字；CARD-WEIGHT。
- **四页共有**：
  - 其他拉丁字母和数字仍是 600 字重。这属于 D4 §4-1 的全局字重问题，需设计决定。
  - 32 项几何 FAIL。

## 分账与边界

- 本组结果（48 行：0 PASS / 48 FAIL / 0 PARTIAL / 0 not-viewed）**由统筹与 g2、g3 两组合并核定**，本人不代为合并。
- 本结果**不并入** 580 图、538 FAIL、第一批 180 图、第二批 204 图或第三批 108 图的旧分账。
- **所有发布门槛不受影响**，包括 32 项几何 FAIL、性能、原生运行、Windows、英文、真人首玩、公证和用户 SHA 批准。本人不批准任何事项，不签任何门槛，不宣称“视觉通过”。
- 限制：
  - 只能目视静态截图，字重和尺寸都是目测估计，没有做像素测量。
  - sha256 没有重算。
  - A-02 有 4 张、A-03 有 6 张 night 同变体设计图没读。
  - DEV-EMPTY、DEV-DETAIL 是否还有其他同变体设计图，没有核实。
  - 1280 下 DEV-DETAIL 的完整详情卡在首屏外，看不到。
- commit / PR：无。
