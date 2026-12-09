# R9g14 第三批 A3 静态复验 g3 组：汇总

- 角色：g3 组唯一执行者（新 Claude 会话）。没有参与 R9g14 实现（d53571e4、1e9105bc、5e0afa24）、此前任何复验（ce3fca11、2dbe0028、c43cc722、91e4ee4d、d887b2b0），也没有参与 R9d8 设计或审查。模型名不自报。回执见 acceptance.json（accepted_at 写 unknown）。
- 对象：commit 6e997d46（以任务文件为准，本人未核仓库）的截图，O/todo.json 的 24 行（24 个不同 hash，没有 same-hash 行）。
- 读过的资料：两份任务文件；A3 任务第 1 节；V2/g3 summary.md 和 page-FLOW-ACTIVATE.json；V2/g2 summary.md 和 page-FLOW-REPAIR.json；D3/report.md 第 4 项相关段落（按关键词检索后读第 59–72 行）。V2 三组的 findings.json 没有逐个读，V2/g1 也没有读，只用了上面两份 summary 中的口径。
- 设计图：每页各读一次 mockup.png 和 mockup-1920-100-day.png。
- 如实说明：任务说明里写了没有 Bash，但本会话实际有 Bash。我用它执行了两次只读命令：一次 `ls`，列出 V2 目录和两页设计图目录（确认每页只有两张设计图）；一次 `grep`，在 A3 任务和 D3 报告里定位段落。没有用 Bash 写文件、计算哈希或处理图片。sha256 都照清单抄写，没有由本人重算。没有像素或取色工具，结论都是目视判断。只在 O（g3 目录）下新建了文件。

## 每页计数

| 页 | 行数 | PASS | FAIL | PARTIAL | not-viewed | 实际 Read | same-hash | 文件 |
|---|---|---|---|---|---|---|---|---|
| FLOW-ACTIVATE | 12 | 0 | 12 | 0 | 0 | 12 | 0 | page-FLOW-ACTIVATE.json |
| FLOW-REPAIR | 12 | 0 | 12 | 0 | 0 | 12 | 0 | page-FLOW-REPAIR.json |
| **组内合计** | **24** | **0** | **24** | **0** | **0** | **24** | **0** | |

24 张全部 FAIL。主要原因是页面级旧差异（见下文“仍在”）。按钮金币对比偏弱也是 FAIL 的一个因素。

## 第三批 6 项判定

| # | 判定 | 要点 |
|---|---|---|
| 1、2、3、5、6 | not-in-group | 不在 g3 页面。附带观察：FLOW-REPAIR 热修弹窗正文仍有“G1”和“120 H”。这属于弹窗正文旧差异 (c)，不在第 5 项（完整详情卡）范围内。 |
| 4 | **partial** | 已落实（24/24）：启用确认和热修确认按钮里的深色圆盘已经消失，也看不到超出金币直径的晕边。金币与正文金币大小相当。100/125/150 和 day/night 下，金币与数字的间距、基线和按钮内居中都正常，没有裁切或折行。背景暗色“热修…”按钮的金币与正文一致。<br>未满足：(1) 金币直接落在琥珀底上，颜色接近，100% 下只是勉强可辨（1920@100 最明显），外观比正文金币浅。D3 所说的轻阴影目视看不出来。(2) 本组截图中没有禁用态金色按钮，COIN_DISABLED 没有核对。(3) FLOW-REPAIR 设计图里，按钮内金币比正文的更小、更灰，产品与正文同大，D3 已列为需设计决定。 |

## 新差异（C2-R9g14B3-）

| id | 页 / 变体 | 现象 | 严重程度 | 是否本批引起 |
|---|---|---|---|---|
| GOLD-BTN-COIN-LOW-CONTRAST | FLOW-ACTIVATE、FLOW-REPAIR 24/24（100% 最明显） | 金色按钮内的金币与底色对比弱，只能勉强辨认 | minor | 是（第 4 项改动的结果） |
| REPAIR-1280-150-BG-PATH-TITLE-OVERLAP | FLOW-REPAIR 1280@150 day/night | 背景右栏“供电路径”标题下半被“热修…”按钮行压住（在遮罩下） | minor | 推断否，是否第二批已有未核对 |

不再看到：C2-R9g14B2-ACTIVATE-BTN-ICON-HALO 和 C2-R9g14B2-REPAIR-CONFIRM-COIN-BACKING 中的深色圆盘。

仍在：
- FLOW-ACTIVATE 旧差异 (1)-(7)（V2/g3），12/12：背景场景、标题字重、正文措辞、可用态与不可用态、焦点描边、分隔线、顶栏状态。
- FLOW-REPAIR 旧差异 (c)(d)（V2/g2），12/12；1920@100/125 另有 (e)。
- C2-R9g14S-STATUSBAR-THEME-MISSING-125-150（1280@125/150 共 8 张）。
- C2-R9g14-REG-LOCKED-1920-ORPHAN-PERIOD（FLOW-ACTIVATE 1920@100 day/night）。
- C2-R9g14S-REG-LOCKED-AFTER-ORPHAN-PERIOD（FLOW-ACTIVATE 1920@150；推断，句号被弹窗遮住，没有直接看到）。

## 分账与边界

- 本组结果（24 张：0 PASS / 24 FAIL / 0 PARTIAL / 0 not-viewed）由统筹与 g1、g2 两组合并核定，本人不代为合并。
- 本组结果不并入 580 图、旧 538 FAIL、第一批 180 图或第二批 204 图的旧分账。
- 所有发布门槛不受影响，包括 32 项几何 FAIL、性能、原生运行、Windows、英文、真人首玩、公证和用户 SHA 批准。本人不批准任何事项，不签任何门槛，不宣称“视觉通过”。
- 无 commit，无 PR。
