# R9g14 第三批 A3 静态复验 g1 组：汇总

- 角色：g1 组唯一执行者（新 Claude 会话）。我没有参与 R9g14 实现（d53571e4、1e9105bc、5e0afa24）、此前任何复验（ce3fca11、2dbe0028、c43cc722、91e4ee4d、d887b2b0），也没有参与 R9d8 设计或审查。模型名不自报。回执见 acceptance.json（accepted_at 写 unknown）。
- 对象：commit `6e997d46`（feature/ui-r9g14-batch3）的截图，以 D3/report.md 和任务文件为准，本人没有核对仓库。范围是 `O/todo.json` 的 36 行（DEV-EMPTY、DEV-DETAIL、DEV-ALERT 各 12 行）。
- 读过的资料：两份任务文件、A3 验收第 1 节、V2 g1/g2/g3 三份 summary.md、V2/g2/findings.json、D3/report.md。
- 设计图：每页只读了 `mockup.png`（1280/100/day）和 `mockup-1920-100-day.png`，每张各读一次。试读 `DEV-EMPTY/mockup-1280-125-day.png`，文件不存在。没有 Bash/Glob，无法列目录，不能排除还有其他同变体设计图。其余 30 行注明“无同变体设计图”。
- 方法：与设计图一致才算 PASS，PARTIAL 不算 PASS。本批改动已落实、但页面级旧差异还在的，判 FAIL，并写明“仍在：<id>”。
- 实际 Read 了 34 张产品图。DEV-EMPTY 1280@125/150 night 两行的清单 hash 与对应 day 相同，标为 `same-hash-as`，结果照抄。sha256 都照清单抄写，没有由本人重算。只在 O 下新建了文件，没有运行引擎、GUI 或产品。

## 每页计数

| 页 | 行数 | PASS | FAIL | PARTIAL | not-viewed | 实际 Read | same-hash | 文件 |
|---|---|---|---|---|---|---|---|---|
| DEV-EMPTY | 12 | 0 | 12 | 0 | 0 | 10 | 2 | page-DEV-EMPTY.json |
| DEV-DETAIL | 12 | 0 | 12 | 0 | 0 | 12 | 0 | page-DEV-DETAIL.json |
| DEV-ALERT | 12 | 0 | 12 | 0 | 0 | 12 | 0 | page-DEV-ALERT.json |
| **组内合计** | **36** | **0** | **36** | **0** | **0** | **34** | **2** | |

36 张全部判 FAIL。主要原因是页面级旧差异仍在：DEV-EMPTY 多出筛选行；DEV-DETAIL/ALERT 多出状态行、按钮组和完整详情卡，“升级资格”写法不同，导航未高亮，告警横幅不同，1280@125/150 首屏被截断。本批两项改动在所有可见位置都已落实；唯一由本批引入的新差异是金额数字加粗（minor）。

## 第三批 6 项判定

| # | 项 | 判定 | 要点 |
|---|---|---|---|
| 1 | DEV-EMPTY 正文金额 | **partial** | 12/12 显示“（[图标] 360，1×1）”，没有“金币”二字。图标的尺寸、基线、琥珀色与设计一致；正文居中、单行、未截断。数值“360”在 1280 下加粗，设计为常规字重（C2-R9g14B3-DEV-EMPTY-AMOUNT-BOLD）。若认可 MoneyLabel 统一加粗，可改判 resolved |
| 2 | H05/H02 等级折行 | not-in-group | 属 g2 |
| 3 | RES-DETAIL 灰字字号 | not-in-group | 属 g2 |
| 4 | PriceButton 金币圆盘 | not-in-group | 属 g3；本组截图中没有金色 PriceButton |
| 5 | 完整详情内部代号 | **resolved** | 1920 的 12 张中完整详情卡可见。可见文本里没有 G1/C3/旋转0/t=/几何相邻C/[2]/“几何时点…分列”。改写后的“#1 风力发电机 · 等级 0 · F01 平原试验站 · 占地 1 格”“第 9 秒”“相邻散热设施：#2。”通顺，没有截断或重叠；125% 正常折行。限定：1280 的 12 张中该卡在首屏外，无法目视；125/150 只能看到卡片上半 |
| 6 | RES-LOCKED 补证 | not-in-group | 属 g2 |

## 新差异（C2-R9g14B3-）

| id | 页 / 变体 | 严重度 | 是否本批引起 | 内容 |
|---|---|---|---|---|
| DEV-EMPTY-AMOUNT-BOLD | DEV-EMPTY，1280 共 6 张明显 | minor | 是（MoneyLabel） | 正文金额数字加粗，设计为常规字重 |
| DEV-DETAIL-FULLCARD-SCROLL-CUT | DEV-DETAIL 1920@150 day/night | minor | 否（推断） | 完整详情第 4 段第二行被滚动区底边切去下半 |
| DEV-FULLCARD-RESIDUAL-TECH-WORDING | DEV-DETAIL/ALERT 1920 共 12 张 | minor | 否 | 仍有“逐座实绩…有效”“发电开关开”“总受冷/残热”“资格 T1-01 / T4-01”等技术式措辞；D3 §4-4 已列为需设计决定 |

未判定的观察：night 变体中设备图标呈去饱和蓝灰色。没有夜间设计图，本批也未改图标，所以未判定。

## 仍在的旧差异

C2-R9g14B2-DEV-EMPTY-EXTRA-FILTER-BAR、DEV-EMPTY-BODY-WORDING、DEV-DETAIL-PANEL-CONTENT（非代号部分：状态行、按钮组、升级资格/热量写法、完整详情卡本身）、DEV-UPGRADE-VALUE-ORPHAN-CHAR、DEV-NAV-BUILD-NOT-ACTIVE、DEV-ALERT-BANNER；V1 DEV-LIST 同类；C2-R9g14S-STATUSBAR-THEME-MISSING-125-150 同类；C2-R9g14S-NIGHT-BYTE-IDENTICAL 同类（DEV-EMPTY）；32 项 LAY/DEV 首屏几何 FAIL。以上按任务表都不属于本批回归。

## 分账与边界

- 本组结果（36 行：0 PASS / 36 FAIL / 0 PARTIAL / 0 not-viewed）**由统筹与 g2、g3 两组合并核定**，本人不代为合并。
- 本结果**不并入** 580 图、旧 538 FAIL、第一批 180 图或第二批 204 图的旧分账。
- **所有发布门槛不受影响**，包括 32 项几何 FAIL、性能、原生运行、Windows、英文、真人首玩、公证和用户 SHA 批准。本人不批准任何事项，不签任何门槛，不宣称“视觉通过”。
- 限制：只能目视静态截图，字重和尺寸都是目测估计；sha256 未重算；1280 的完整详情卡不可见。
- commit / PR：无。
