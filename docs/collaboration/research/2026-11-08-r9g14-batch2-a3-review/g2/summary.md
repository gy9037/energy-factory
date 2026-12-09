# R9g14 第二批 A3 静态复验：g2 组汇总

- 角色：g2 组唯一执行者（新 Claude 会话）。没有参与 R9g14 实现（d53571e4、1e9105bc）、第一批复验（ce3fca11、2dbe0028），也没有参与 R9d8 设计或审查。模型名不自报。
- 对象：`O/todo.json` 72 行（70 个不同 hash），页面为 DEV-LIST、DEV-EMPTY、DEV-DETAIL、DEV-ALERT、FLOW-UPGRADE、FLOW-REPAIR。截图来自 `suite-r3r9g14b2`。commit 357a0c29 以 D2/report.md 为准，本人没有核对仓库。
- 方法：
  - 先读两份任务文件、A3 任务第 1 节、V1 两个目录的 summary.md、V1 findings.json（前 74 行）、V1 page-DEV-LIST.json 和 page-FLOW-REPAIR.json，以及 D2/report.md。
  - 每页先读 `mockup.png`（1280/100/day）和 `mockup-1920-100-day.png`，再逐张读产品图。每页另试读一个其他变体文件名，都不存在。其余 60 行按“无同变体设计图”判定，用同宽度 100/day 设计图作参照。没有 Bash，没有列目录。
  - 判定口径与 V1 相同：本批改动符合、但页面级旧差异仍在时判 FAIL。
- 实际 Read 了 70 张产品图。DEV-EMPTY 1280@125/150 night 两行与 day 的清单 hash 相同，标为 `same-hash-as`，结果照抄。sha256 照清单抄写，未由本人重算。只在 O/g2 下新建了文件。

## 每页计数

| 页 | 行数 | PASS | FAIL | PARTIAL | not-viewed | 实际 Read | same-hash | 文件 |
|---|---|---|---|---|---|---|---|---|
| DEV-LIST | 12 | 0 | 12 | 0 | 0 | 12 | 0 | page-DEV-LIST.json |
| DEV-EMPTY | 12 | 0 | 12 | 0 | 0 | 10 | 2 | page-DEV-EMPTY.json |
| DEV-DETAIL | 12 | 0 | 12 | 0 | 0 | 12 | 0 | page-DEV-DETAIL.json |
| DEV-ALERT | 12 | 0 | 12 | 0 | 0 | 12 | 0 | page-DEV-ALERT.json |
| FLOW-UPGRADE | 12 | 0 | 12 | 0 | 0 | 12 | 0 | page-FLOW-UPGRADE.json |
| FLOW-REPAIR | 12 | 0 | 12 | 0 | 0 | 12 | 0 | page-FLOW-REPAIR.json |
| **组内合计** | **72** | **0** | **72** | **0** | **0** | **70** | **2** | |

72 张全部 FAIL。本批与本组有关的改动大多已落实，FAIL 的原因是页面级差异（旧的，或本组首次记录的），见下文。DEV-EMPTY、DEV-DETAIL、DEV-ALERT、FLOW-UPGRADE 第一批没有截图，这四页的差异由本人首次记录，没有旧图，无法判断是否本批之前就有。

## 11 项判定

| # | 项 | 判定 | 要点 |
|---|---|---|---|
| 1 | RES-DETAIL 文案 | not-in-group | 属 g1 |
| 2 | 等级 key/value | resolved | DEV-DETAIL、DEV-ALERT 24/24 显示“等级 / 0”，没有 L。派发提示里的“值写 1”来自 D2 测试夹具；本组 fixture 中设备未升级，显示 0 是正常的 |
| 3 | DEV-EMPTY 标题 | resolved | 12/12 显示“设备 · 空态” |
| 4 | 研究 · 锁定判定 | not-in-group | — |
| 5 | 其余“N 金币”改为图标 | **partial** | FLOW-REPAIR 热修按钮 12/12 为“热修…（[图标] 120 · 10 秒）”：图标和文字在按钮内、居中、未裁切，150% 下单行、不溢出（限定：按钮在遮罩下被压暗，设计图背景也没有这个面板）。完整详情、升级费用、告警横幅的金额都已是图标。**DEV-EMPTY 正文仍是文字“360 金币”**，设计图是图标；D2 的已处理和未处理清单都没有列出这一处 |
| 6 | L0/L1/L2 残留 | resolved | 本组 72 行都没有看到。FLOW-UPGRADE 显示“等级 0→等级 1 / 新建仍为等级 0” |
| 7 | A-03 副标题 | not-in-group | 附带观察：FLOW 页背景副标题为灰色“已建设 · 状态”，不含等级 |
| 8 | DEV-LIST 行尾 | resolved | 36/36 列表行（DEV-LIST/DETAIL/ALERT）都是“#n 名称” |
| 9 | REG-LOCKED 卡 | not-in-group | — |
| 10 | OPS-LIST 标题 | not-in-group | — |
| 11 | 启用按钮图标 | not-in-group | 副作用：FLOW-REPAIR 确认按钮的金币垫了深色圆盘（见新差异） |

## 新差异（C2-R9g14B2-）

| id | 页 | 严重度 | 内容 |
|---|---|---|---|
| DEV-EMPTY-BODY-MONEY-TEXT | DEV-EMPTY 12/12 | major | 正文是“360 金币”，设计是“[图标] 360”；属第 5 项范围内漏掉的位置 |
| DEV-EMPTY-EXTRA-FILTER-BAR | DEV-EMPTY 12/12 | major | 设计中没有的筛选行和场地下拉；空态卡是实线（设计虚线）；标题字重和底栏状态色也不同 |
| DEV-EMPTY-BODY-WORDING | DEV-EMPTY 12/12 | minor | 产品写“本场”，设计写“新档空场” |
| DEV-DETAIL-PANEL-CONTENT | DEV-DETAIL/ALERT 24/24 | major | 多出状态行和按钮；升级资格、热量的文案与设计不同；多出“完整详情”卡，含 G1/C3/旋转0/t=10 等内部字段 |
| DEV-UPGRADE-VALUE-ORPHAN-CHAR | DEV-DETAIL/ALERT 1280@125 共 4 张 | minor | 升级资格值折行后，“良”字单独占一行 |
| DEV-NAV-BUILD-NOT-ACTIVE | DEV-DETAIL/ALERT 24/24 | minor | 左侧导航“建造”没有高亮 |
| DEV-ALERT-BANNER | DEV-ALERT 12/12 | minor | 横幅缺“边界状态提案：”前缀，标点不同；多一个“只看风险设备”按钮；“热损坏”用红字 |
| UPGRADE-BTN-UNAVAILABLE-LABEL | FLOW-UPGRADE 12/12 | major | 按钮写“确认升级”，设计写“确认升级（不可用）” |
| UPGRADE-BODY-COPY | FLOW-UPGRADE 12/12 | major | 正文 4 行，措辞和费用位置都与设计的 3 行不同（等级写法不计） |
| REPAIR-CONFIRM-COIN-BACKING | FLOW-REPAIR 12/12 | minor | 第 11 项副作用：确认按钮金币带深色圆盘，比设计图里小而灰的图标更醒目。应与 g3 FLOW-ACTIVATE 的判定统一口径 |

旧差异仍在：
- V1 FLOW-REPAIR (c)(d)：正文扩写、G1/H、焦点描边、背景选中面板。12/12 仍在。
- V1 DEV-LIST (c)(d)(e)(f)：12/12 仍在。
- 32 项 LAY/DEV 首屏几何 FAIL：仍在，不展开。
- 1280@125/150 底栏缺主题段：仍在。
- DEV-EMPTY 1280@125/150 night 与 day 字节相同：仍在。

## 分账与边界

- **本组结果（72 行：0 PASS / 72 FAIL / 0 PARTIAL / 0 not-viewed）由统筹与 g1、g3 两组合并核定**，本人不代为合并。
- 本结果**不并入** 580 图（337 FAIL / 243 PARTIAL）、旧 538 FAIL，也不并入第一批 180 图的分账。
- **所有发布门槛不受影响**，包括几何 FAIL、性能 FAIL、原生、Windows、真人首玩、公证、用户 SHA 批准等。本人不批准任何事项，不签任何门槛，不宣称“视觉通过”。
- 未覆盖：按钮禁用态和悬停态；热修按钮在没有遮罩时的颜色；其他同变体设计图是否存在（没有列目录）。
- commit / PR：无。
