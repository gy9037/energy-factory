# R9g14 第一批 A3 静态独立复验：汇总

- 角色：A3 静态视觉独立复验者（新 Claude 会话）。没有参与 R9g14 实现（实现者 session d53571e4）、设计或此前的 A3 判定。模型名不自报，由统筹按 API 元数据核对。
- 对象：commit `8345166f`（feature/ui-r9g14-c2-locked-copy）；`R/research/2026-11-07-r9g14-claude-dev-batch1/screenshots.json` 中的 180 张图。
- 方法：先读 A3 任务第 1 节、batch08 写法示例、D/report.md 和 10 个 finding 的原记录。A-02/A-03/A-05 读了全部 12 张设计 PNG，并逐张对比 12 个变体。其余页只有 1280/100/day 和 1920/100/day 两张设计图，只在这两个条件下做完整比对；其他变体只核本批明确合同（文案、图标、标题）。合同符合但仍有与缩放、主题无关的页面级旧差异时，按 batch08 口径判 FAIL，不用 PARTIAL。需要确认是否本批改动时，对照了 r9g11-capture2 旧图（A-02/A-03/A-05 125、FLOW-REPAIR 100、OPS-LIST 100）。
- **覆盖不完整**：受会话上下文和预算限制，后 6 页只看了代表图，**55 张标 not-viewed**。这些图不能算作通过。
- sha256 照清单抄写，未由本人重算（无 Bash）。没有运行引擎、GUI 或产品。只在 O 下新建了文件。

## 每页计数

| 页 | 看过 | PASS | FAIL | PARTIAL | not-viewed | 检查点 |
|---|---|---|---|---|---|---|
| A-02 | 12 | 0 | 12 | 0 | 0 | page-A-02.json |
| A-03 | 12 | 0 | 12 | 0 | 0 | page-A-03.json |
| A-05 | 12 | 0 | 12 | 0 | 0 | page-A-05.json |
| RES-LIST | 12 | 0 | 12 | 0 | 0 | page-RES-LIST.json |
| RES-ALERT | 12 | 0 | 12 | 0 | 0 | page-RES-ALERT.json |
| RES-DETAIL | 12 | 0 | 12 | 0 | 0 | page-RES-DETAIL.json |
| RES-LOCKED | 12 | 0 | 12 | 0 | 0 | page-RES-LOCKED.json |
| DEV-LIST | 12 | 0 | 12 | 0 | 0 | page-DEV-LIST.json |
| FLOW-REPAIR | 12 | 0 | 12 | 0 | 0 | page-FLOW-REPAIR.json |
| FLOW-ACTIVATE | 7 | 0 | 7 | 0 | 5 | page-FLOW-ACTIVATE.json |
| REG-DETAIL | 3 | 0 | 3 | 0 | 9 | page-REG-DETAIL.json |
| REG-LOCKED | 2 | 0 | 2 | 0 | 10 | page-REG-LOCKED.json |
| OPS-DETAIL | 3 | 0 | 3 | 0 | 9 | page-OPS-DETAIL.json |
| OPS-LIST | 1 | 0 | 1 | 0 | 11 | page-OPS-LIST.json |
| OPS-ALERT | 1 | 0 | 1 | 0 | 11 | page-OPS-ALERT.json |
| **合计** | **125** | **0** | **125** | **0** | **55** | |

说明：
- RES-LIST 的 10 张无同变体设计图的变体，本批合同（标题、初始科技）全部符合，判 FAIL 只因字重（CARD-WEIGHT）。如果统筹认为没有同变体设计图时不应据字重判定，这 10 张应改为 PARTIAL（见 page-RES-LIST.json）。
- OPS-DETAIL、OPS-LIST、OPS-ALERT 的 1920 设计图未读；OPS-DETAIL 1920/100/day 的 FAIL 依据是与缩放无关的页面级差异。
- 清单里有 hash 相同的图：1280@125/150 的 night 与 day 相同（r3s4 各页）；OPS-LIST 与 OPS-DETAIL 的 1920/100 也相同。本人只 Read 过其中一个路径的，另一个路径照样标 not-viewed。

## 10 项判定

| id | 判定 | 要点 |
|---|---|---|
| C2-A03-LEVEL-TEXT | partial | A-03、DEV-LIST、FLOW-REPAIR 共 36 张都显示“等级 0”，没有“L0”，也没有“等级 等级”。未判 resolved 的原因：RES-DETAIL 仍有“逐座等级上限 L1”（§4-1）；A-03 设计图副标题本身不含等级；key/value 等级行在截图中都不可见。 |
| C2-RES-PAGE-TITLE | resolved | RES-ALERT 12/12 显示“研究 · 告警” |
| C2-CL-RES-LIST-TITLE | resolved | 12/12 显示“研究 · 列表” |
| C2-CL-RES-LOCKED-TITLE | resolved | 12/12 显示“研究 · 锁定”；RES-DETAIL 仍为“研究 · 详情” |
| C2-DEV-LIST-TITLE | resolved | 12/12 显示“设备 · 列表” |
| C2-CL-RES-CARD-STATUS-TEXT | resolved | RES-LIST 与 RES-ALERT 共 24/24 显示“初始科技” |
| C2-FLOW-REPAIR-MONEY | resolved | 热修按钮 12/12 为“[图标] 120”。启用按钮扩展部分只看了 7/12，若要求全覆盖可降为 partial |
| C2-REG-DETAIL-MONEY | partial | 看过的 5 张都已图标化并右对齐。但 24 张中有 19 张未看；REG-LOCKED 卡片副行多了“启用费”，千分位也与设计不同 |
| C2-OPS-MONEY-VISIBILITY（仅图标部分） | partial | 看过的 5 张中电价和资金都已图标化。但 36 张中有 31 张未看；1280@150 首屏看不到居民电价和资金（P1 layout 未改） |
| C2-SHELL-125-Y | partial | 目视无法确认 1px，依赖实现者的 rect 记录；三块控件与品牌块和旧图相比看不出差别 |

## 新差异（C2-R9g14-）

| id | 性质 | 内容 | 代表图 |
|---|---|---|---|
| C2-R9g14-OPS-LIST-TITLE | 既有，非回归 | OPS-LIST 标题为“运营 · 详情”，设计为“运营 · 列表”；右栏标题为“现金与研究点明细”，设计为“当前经营结果”。旧图相同。OPS-LIST 与 OPS-DETAIL 的 1920/100 截图 hash 相同 | r3s4-shot-1280-day/screens/OPS-LIST-1280x720-100-day.png |
| C2-R9g14-A03-SUBTITLE-LEVEL-VS-MOCKUP | 需设计确认 | 设计副标题是灰色“已建设 · 运行中”，不含等级；产品是琥珀色“已建设 · 等级 0 · 运行中” | r3s1-shot-1280-day/screens/A-03-1280x720-100-day.png |
| C2-R9g14-DEV-LIST-ROW-LEVEL-SUFFIX | 既有（文字随本批变化） | 设计列表行没有等级后缀；产品每行带“· 等级 0”。设计详情面板中的等级值仍写作“L0” | r3s4-shot-1280-day/screens/DEV-LIST-1280x720-100-day.png |
| C2-R9g14-REG-LOCKED-CARD-SUB | 本批改动后的细节 | 产品为“启用费 [图标] 2,000”，设计为“[图标] 2000” | r3s4-shot-1280-day/screens/REG-LOCKED-1280x720-100-day.png |
| C2-R9g14-REG-LOCKED-1920-ORPHAN-PERIOD | 排版 | 地形说明末尾的句号单独占一行（未核对是否在本批之前就有） | r3s4-shot-1920-day/screens/REG-LOCKED-1920x1080-100-day.png |

回归检查（详见 findings.json b_regression_checks）：
- 确认按钮改为自绘后，文字颜色、居中都未见回归；禁用态不在截图中。
- 金币图标的大小和基线、key/value 右对齐，都未见回归。
- 未见“等级 等级”。
- 125 时品牌块未见位移。

## §4 五项“需设计决定”的图面事实

见 findings.json c_design_decision_facts。只陈述事实，不替设计做决定。其中 §4-5 列出的仍为文字“N 金币”的行，在对应效果图中都不存在，所以没有可对照的图标形式。

## 分账与边界

- 本结果（看过 125 张：0 PASS / 125 FAIL / 0 PARTIAL；另有 55 张 not-viewed）**不改变**原静态累计 580 图（337 FAIL / 243 PARTIAL / 0 PASS）与旧 538 FAIL 的分账，是否合并由统筹决定。
- 32 项几何 FAIL、13–14 秒性能 FAIL，以及原生、Windows、真人首玩、公证等门槛，都不受本结果影响。
- 本结果不代表任何发布门槛通过。本人不代为批准，不签发布或任何门槛，也不宣称“视觉通过”。
- 55 张 not-viewed 需要另安排复验后才能补齐覆盖。
