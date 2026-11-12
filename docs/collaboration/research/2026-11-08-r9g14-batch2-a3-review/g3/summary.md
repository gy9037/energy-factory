# R9g14 第二批 A3 静态复验 g3 组：汇总

- 角色：g3 组唯一执行者（新 Claude 会话）。没有参与 R9g14 实现（d53571e4、1e9105bc）、第一批复验（ce3fca11、2dbe0028），也没有参与 R9d8 设计或审查。模型名不自报。回执见 acceptance.json（accepted_at 写 unknown）。
- 对象：commit 357a0c29 的截图，O/g3/todo.json 的 72 行。
- 读过的资料：两份任务文件、D2/report.md（全文）、V1 两个目录的 summary.md 和 findings.json、6 页各两张设计图（1280 用 mockup.png，1920 用 mockup-1920-100-day.png）。试读 REG-LOCKED/mockup-1280-125-day.png，文件不存在。其他页的变体文件名没有逐个试读，按 V1 记录推断只有这两张。因此每页 10 行都注明“无同变体设计图”。另外，为确认 OPS-DETAIL 的滚动是不是本批引起的，读了一张第一批旧图（suite-r3r9g14/.../OPS-DETAIL-1280x720-100-day.png）。
- 方法：与设计图一致才算 PASS；PARTIAL 不算 PASS。本批改动已落实、但页面级旧差异还在的，判 FAIL，并写明“仍在：<id>”。
- 如实说明：
  - 读图过程中，有些较早读入的图片因请求上限被移出了会话上下文。各页 JSON 都是在看完该页后立即写的。
  - 写完 FLOW-ACTIVATE 之前，我把 REG-LOCKED 的 2 张设计图和 12 张产品图又读了一遍，用来核对已落盘的记录，结果一致。所以 REG-LOCKED 的设计图读了两次，超出“每张设计图最多读一次”的要求。
  - sha256 都照清单抄写，没有由本人重算。没有运行引擎、GUI 或产品，也没有取色、量像素的工具。只在 O/g3 下新建了文件。

## 每页计数

| 页 | 行数 | PASS | FAIL | PARTIAL | not-viewed | 实际 Read | same-hash | 文件 |
|---|---|---|---|---|---|---|---|---|
| REG-LOCKED | 12 | 0 | 12 | 0 | 0 | 12 | 0 | page-REG-LOCKED.json |
| REG-DETAIL | 12 | 0 | 12 | 0 | 0 | 12 | 0 | page-REG-DETAIL.json |
| OPS-LIST | 12 | 0 | 12 | 0 | 0 | 10 | 2 | page-OPS-LIST.json |
| OPS-DETAIL | 12 | 0 | 12 | 0 | 0 | 10 | 2 | page-OPS-DETAIL.json |
| OPS-ALERT | 12 | 0 | 12 | 0 | 0 | 10 | 2 | page-OPS-ALERT.json |
| FLOW-ACTIVATE | 12 | 0 | 12 | 0 | 0 | 12 | 0 | page-FLOW-ACTIVATE.json |
| **组内合计** | **72** | **0** | **72** | **0** | **0** | **66** | **6** | |

72 张全部判 FAIL，原因都是页面级旧差异，例如两栏比例、标题字重、fixture 状态和文案、背景场景、1280@125/150 首屏截断。本批改动在本组所有可见位置都已落实，没有发现本批引入的回归。

## 11 项判定（本组相关部分）

| # | 判定 | 要点 |
|---|---|---|
| 1、2、3、4、6、7、8 | not-in-group | 所在页面不在 g3。本组 72 张中没有看到“L0/L1/L2”。 |
| 5 | partial | 可见位置都已是图标+数值：REG-LOCKED 原因行“还差 [图标] 1008”，后面不重复“金币”；REG-DETAIL 实绩“收入 [图标] 1.2”；OPS 明细“售电收入 [图标] 1.2 / [图标] 0”。判 partial 的原因有三：本组没有负数金额，“[图标] -1.5”无法核对；“经营明细正文”在 OPS 36 张中都不可见；热修按钮和建造面板不在本组。 |
| 9 | resolved | REG-LOCKED 12/12 为“待启用 · 初始 64 格 · [图标] 2000”，与设计图一致。FLOW-ACTIVATE 背景 12/12 也是这样。1280@150 原因行不再折行。 |
| 10 | resolved | OPS-LIST 为“运营 · 列表 / 当前经营结果”（12/12）。OPS-DETAIL 为“运营 · 详情 / 现金与研究点明细”，页标题 12/12；右栏标题 1280@125/150 被滚出首屏，可见的部分一致。OPS-ALERT 为“运营 · 告警 / 当前经营结果”。切换口径（D2 §4-2）需设计确认。 |
| 11 | partial | 12/12 的按钮图标都清楚可见，尺寸接近正文图标，按钮文字颜色不变，day 与 night 相同。但深色垫底圆盘让按钮里的图标比正文图标暗，两者外观不完全一致。没有像素工具，无法确认。统筹如认可这种垫底方式，可改判 resolved。 |

## 新差异（C2-R9g14B2-）

| id | 页 / 变体 | 现象 | 严重程度 |
|---|---|---|---|
| C2-R9g14B2-ACTIVATE-BTN-ICON-HALO | FLOW-ACTIVATE 12/12 | 按钮金币图标下的深色圆盘形成一圈深色边，图标偏暗，与正文图标不完全相同。设计按钮不带金额，没有直接对照。 | minor |
| C2-R9g14B2-OPS-1920-HISTORY-BTN-CLIPPED | OPS-LIST、OPS-DETAIL 1920@100 day/night | 右栏底部“最新明细 / 更早明细”按钮被卡片底边截掉一半。设计图没有这两个按钮。是否本批之前就有，未核对。 | minor |
| C2-R9g14B2-OPS-ALERT-GEN-STATE-TEXT | OPS-ALERT 12/12 | 同一屏里流向图写“发电 ! 停机”，“本场发电”却写“正常”。推断属 fixture 或旧逻辑，不是本批改动。设计图节点全部正常，也没有“本场发电”行。 | minor |

第一批 id 中已看不到的：C2-R9g14-OPS-LIST-TITLE、C2-R9g14-REG-LOCKED-CARD-SUB、C2-R9g14S-REG-LOCKED-150-REASON-WRAP。C2-R9g14S-ACTIVATE-BTN-ICON-CONTRAST 中“看不清”的部分也已看不到。

仍在：
- C2-REG-DETAIL-COLUMNS
- C2-R9g14-REG-LOCKED-1920-ORPHAN-PERIOD
- C2-R9g14S-REG-LOCKED-AFTER-ORPHAN-PERIOD
- C2-R9g14S-OPS-TIME-MISMATCH
- C2-R9g14S-NIGHT-BYTE-IDENTICAL
- C2-R9g14S-STATUSBAR-THEME-MISSING-125-150
- OPS 1280@150 首屏布局（不在本批）

## 分账与边界

- 本组结果（72 张：0 PASS / 72 FAIL / 0 PARTIAL / 0 not-viewed）由统筹与 g1、g2 两组合并核定，本人不代为合并。
- 本组结果不并入 580 图（337 FAIL / 243 PARTIAL）、旧 538 FAIL，也不并入第一批 180 图的旧分账。
- 所有发布门槛不受影响，包括几何 FAIL、性能、原生、Windows、真人首玩、用户对当前 SHA 的批准等。本人不批准任何事项，不签任何门槛，不宣称“视觉通过”。
- 无 commit，无 PR。
