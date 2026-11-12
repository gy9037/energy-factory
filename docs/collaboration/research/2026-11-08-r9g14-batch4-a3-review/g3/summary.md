# R9g14 第四批 A3 静态复验 g3 组：汇总

- 角色：g3 组唯一执行者（新 Claude 会话）。没有参与 R9g14 实现（d53571e4、1e9105bc、5e0afa24、0e322469）、此前任何复验（ce3fca11、2dbe0028、c43cc722、91e4ee4d、d887b2b0、ea402080、30353689、c50e869b），也没有参与 R9d8 设计或审查。模型名不自报。回执见 acceptance.json（accepted_at 写 unknown）。
- 对象：commit 57d43e62（以任务文件为准，本人未核仓库）的截图，O/todo.json 的 36 行（36 个不同 hash，没有 same-hash 行）。
- 读过的资料：两份任务文件；A3 任务第 1 节（读前 60 行）；V3/g3 的 summary.md、findings.json、page-FLOW-ACTIVATE.json、page-FLOW-REPAIR.json；D4/report.md 全文。V3/g1、g2 和 V2 各组没有读，旧差异口径来自 V3/g3（其中已引用 V2/g2、V2/g3）。
- 设计图：FLOW-ACTIVATE、FLOW-REPAIR 各读一次 mockup.png 和 mockup-1920-100-day.png。另外试读了 FLOW-ACTIVATE/mockup-1280-125-day.png 和 FLOW-REPAIR-DISABLED/mockup.png，都返回“文件不存在”。
- 工具：只用了 Read 和 Write，没有用 Bash。sha256 照清单抄写，没有由本人重算。没有像素或取色工具，结论都是目视判断。只在 O（g3 目录）下新建了文件。

## 每页计数

| 页 | 行数 | PASS | FAIL | PARTIAL | not-viewed | 实际 Read | same-hash | 文件 |
|---|---|---|---|---|---|---|---|---|
| FLOW-ACTIVATE | 12 | 0 | 12 | 0 | 0 | 12 | 0 | page-FLOW-ACTIVATE.json |
| FLOW-REPAIR | 12 | 0 | 12 | 0 | 0 | 12 | 0 | page-FLOW-REPAIR.json |
| FLOW-REPAIR-DISABLED（无设计图） | 12 | 0 | 12 | 0 | 0 | 12 | 0 | page-FLOW-REPAIR-DISABLED.json |
| **组内合计** | **36** | **0** | **36** | **0** | **0** | **36** | **0** | |

36 张全部 FAIL，原因是页面级旧差异仍在（见“仍在”）。本批改动在这些图上大体符合要求。FLOW-REPAIR-DISABLED 没有设计图，不满足 A3 第 1 节“与效果图一致”的 PASS 条件；而且它的弹窗与 FLOW-REPAIR 相同，参照 FLOW-REPAIR 设计图也带着同样的旧差异。

## 第四批 5 项判定

| # | 判定 | 要点 |
|---|---|---|
| 1 | not-in-group | 附带观察：确认框正文中的数字仍显得粗。D4 已说明这属于全局 600 字重，需设计决定。 |
| 2 | **resolved** | 24/24：金币有深色细描边，100/125/150 × day/night 都清楚可辨（1920@100 也可辨），没有深色圆盘。限制：“+2px”上限没有由本人实测；按钮内的描边金币和正文的实心金币读感不同，本人推断可以接受；FLOW-REPAIR 设计图中按钮内金币更小、偏灰，属于已列的需设计决定。 |
| 4(a) | not-in-group | |
| 4(b) | **resolved** | 24/24（FLOW-REPAIR 与 DISABLED）：“设备：#1 风力发电机（等级 0）”，没有 G1；“当前温度 120 热量”，没有“ H”。“温度”配“热量”的措辞是否统一，留给设计决定。 |
| 3 | not-in-group | |
| 5 | **partial** | 场景已存在，禁用外观明确，金币变淡，没有深色圆盘。不能确认或未满足的地方：无设计图；目视金币是灰琥珀色，不是中性灰，色值只能引用 D4 的断言；1920@100 下金币很淡；这是测试置禁用的演示态，产品中不存在该状态；按钮文字没有“（不可用）”。统筹如果接受演示态补证，可以改判为 resolved。 |

## 新差异（C2-R9g14B4-）

| id | 页 / 变体 | 现象 | 严重程度 | 是否本批引起 |
|---|---|---|---|---|
| REPAIR-DISABLED-COIN-FAINT-100 | FLOW-REPAIR-DISABLED 1920@100 day/night | 禁用按钮内金币很淡，只能勉强认出 | minor | 是（新增场景首次显示该状态） |
| REPAIR-DISABLED-NO-UNAVAILABLE-LABEL | FLOW-REPAIR-DISABLED 12/12 | 禁用按钮没有设计不可用态的“（不可用）”标注 | minor | 由新增场景暴露，推断不是本批改动引起 |
| REPAIR-DISABLED-BG-WARN-LEFT-CLIP | FLOW-REPAIR-DISABLED 1920 三档 day/night | 背景红色提示条左缘的小符号只露出局部，推断是图标被裁切（在遮罩下） | minor | 推断否 |

另有两项观察，没有登记为新差异（详见 findings.json）：
- FLOW-REPAIR 1280@100/125 和 DISABLED 的 1280 三档中，背景供电路径卡被底部按钮行截断，推断是滚动区底边裁切。
- FLOW-REPAIR 1920@125 的弹窗宽约 855，未见 (e)。这与 V3 的记录不同。

不再看到：C2-R9g14B3-GOLD-BTN-COIN-LOW-CONTRAST；热修确认正文中的“G1”和“ H”。

仍在：
- FLOW-ACTIVATE 旧差异 (1)-(7)，12/12。
- FLOW-REPAIR 旧差异 (c)(d)，12/12，其中 (c) 的代号和 H 已去掉，其余仍在；(e) 见于 1920@100。FLOW-REPAIR-DISABLED 参照 FLOW-REPAIR 设计图，情况相同。
- C2-R9g14S-STATUSBAR-THEME-MISSING-125-150：三页 1280@125/150，共 12 张。
- C2-R9g14-REG-LOCKED-1920-ORPHAN-PERIOD：FLOW-ACTIVATE 1920@100 day/night。
- C2-R9g14S-REG-LOCKED-AFTER-ORPHAN-PERIOD：FLOW-ACTIVATE 1920@150，属推断。
- C2-R9g14B3-REPAIR-1280-150-BG-PATH-TITLE-OVERLAP：FLOW-REPAIR 1280@150 day/night。

## 分账与边界

- 本组结果（36 张：0 PASS / 36 FAIL / 0 PARTIAL / 0 not-viewed）由统筹与 g1、g2 两组合并核定，本人不代为合并。
- 本组结果不并入 580 图、538 FAIL、第一批 180 图、第二批 204 图或第三批 108 图的旧分账。
- 所有发布门槛不受影响，包括 32 项几何 FAIL、性能、原生运行、Windows、英文、真人首玩、公证和用户 SHA 批准。本人不批准任何事项，不签任何门槛，不宣称“视觉通过”。
- 无 commit，无 PR。
