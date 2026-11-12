# R9g14 第一批 A3 静态复验补看（55 张）：汇总

- 角色：补看者（新 Claude 会话）。我没有参与 R9g14 实现（session d53571e4）、第一次复验（session ce3fca11）或设计。模型名不自报。
- 对象：O/todo-55.json 列出的 55 张，即第一次复验（V）中标为 not-viewed 的部分。
- 方法：读了任务 `tasks/UI-IMPL-R3-R9g14-A3-SUPPLEMENT-55.md`、A3 验收任务第 1 节、V/summary.md、V/findings.json、V/page-FLOW-ACTIVATE.json、V/page-OPS-DETAIL.json、D/report.md 第 1 节，以及 E 下 4 个原 finding。每页先读设计图（FLOW-ACTIVATE 只读了 1920 设计图，因为本页 5 张都是 1920；其余 5 页 1280 和 1920 设计图都读了），再逐张读产品图。
- 判定口径与 V 相同：本批合同符合、但仍有页面级旧差异时，判 FAIL；没有同变体设计图时也按这个口径，并注明原因。
- 实际 Read 了 49 张不同的图。另有 6 行的 sha256 与已读图相同，标为 `same-hash-as`，结果照抄。sha256 照清单抄写，未由本人重算。没有运行引擎、GUI 或产品，只在 O 下新建文件。

## 每页计数

| 页 | 行数 | PASS | FAIL | PARTIAL | not-viewed | 实际 Read | same-hash | 检查点 |
|---|---|---|---|---|---|---|---|---|
| FLOW-ACTIVATE | 5 | 0 | 5 | 0 | 0 | 5 | 0 | page-FLOW-ACTIVATE.json |
| REG-DETAIL | 9 | 0 | 9 | 0 | 0 | 9 | 0 | page-REG-DETAIL.json |
| REG-LOCKED | 10 | 0 | 10 | 0 | 0 | 10 | 0 | page-REG-LOCKED.json |
| OPS-DETAIL | 9 | 0 | 9 | 0 | 0 | 8 | 1 | page-OPS-DETAIL.json |
| OPS-LIST | 11 | 0 | 11 | 0 | 0 | 8 | 3 | page-OPS-LIST.json |
| OPS-ALERT | 11 | 0 | 11 | 0 | 0 | 9 | 2 | page-OPS-ALERT.json |
| **合计** | **55** | **0** | **55** | **0** | **0** | **49** | **6** | |

55 张全部 FAIL，原因都是页面级旧差异。本批合同（金额改为金币图标+数值）在所有可见位置都已落实。

## 三项重新判定

| id | 判定 | 要点 |
|---|---|---|
| C2-FLOW-REPAIR-MONEY（启用按钮部分） | resolved | 加上 V 看过的 7 张，12/12 都是“确认启用 · [图标] 2,000”，文字颜色、居中正常。限定：按钮内图标小且偏灰，与 FLOW-REPAIR 设计是否一致，我没有独立核对（见 S-ACTIVATE-BTN-ICON-CONTRAST）。如果统筹认为图标样式属于本 id，应降为 partial。 |
| C2-REG-DETAIL-MONEY | partial | 24/24 的金额都已图标化、右对齐，覆盖缺口已补齐。仍判 partial 是因为 REG-LOCKED 卡片副行“启用费 [图标] 2,000”与设计“[图标] 2000”不一致（仍在：C2-R9g14-REG-LOCKED-CARD-SUB）。如果副行措辞另立 id，图标部分可视为已落实。 |
| C2-OPS-MONEY-VISIBILITY（仅图标部分） | resolved | 36/36 中，凡可见的电价和资金都是图标+数值。部分 1280@125/150 图首屏没有或只露半行，这些图只能说明可见部分没问题。 |

**P1 layout 单独说明（不在本批）**：1280@150 首屏可见性没有改，问题仍在。OPS-DETAIL 首屏看不到居民电价和资金；OPS-LIST 的居民电价被截半；OPS-ALERT 的电价和资金全部在首屏外。

## 新差异（C2-R9g14S-）

| id | 性质 | 内容 | 代表图 |
|---|---|---|---|
| C2-R9g14S-ACTIVATE-BTN-ICON-CONTRAST | 需对照确认 | 启用按钮内金币图标小，灰褐色，在琥珀色按钮上对比低；正文图标是琥珀实心 | FLOW-ACTIVATE-1920x1080-150-day |
| C2-R9g14S-REG-LOCKED-150-REASON-WRAP | 排版 | 1280@150 原因行折行后，“币”字单独占一行 | REG-LOCKED-1280x720-150-day / night |
| C2-R9g14S-REG-LOCKED-AFTER-ORPHAN-PERIOD | 排版 | 1920@150“启用之后”正文的句号单独占一行 | REG-LOCKED-1920x1080-150-day / night |
| C2-R9g14S-OPS-TIME-MISMATCH | 既有 / fixture | 同屏顶栏 06:09，经营时间 06:10 | OPS 三页全部 |
| C2-R9g14S-NIGHT-BYTE-IDENTICAL | 事实记录 | OPS 三页 1280@125/150 的 night 与 day 截图字节相同；信息页 night 主题只让预览图变暗 | OPS-LIST-1280x720-125-night |
| C2-R9g14S-STATUSBAR-THEME-MISSING-125-150 | 既有（未核对） | 1280@125/150 状态栏没有“主题：…”段 | REG-DETAIL-1280x720-150-day |

旧差异仍在：C2-R9g14-OPS-LIST-TITLE（11/11）、C2-R9g14-REG-LOCKED-CARD-SUB（10/10）、C2-R9g14-REG-LOCKED-1920-ORPHAN-PERIOD（1920/100/night 和 FLOW-ACTIVATE 背景中也能看到）、C2-REG-DETAIL-COLUMNS。

重点检查结果：
- 金币图标大小和基线：未见问题。
- key/value 右对齐：未见问题。
- 确认按钮自绘文字的居中和颜色：未见问题；图标对比度见上。
- night 下 MoneyLabel 颜色：与 day 一致，未见问题。

## 分账与边界

- 本结果（55 张：0 PASS / 55 FAIL / 0 PARTIAL / 0 not-viewed）与第一次复验（125 张 FAIL、55 张 not-viewed）合并后的 180 张计数，**由统筹核定**，本人不代为合并。
- 本结果**不改变** 580 图（337 FAIL / 243 PARTIAL / 0 PASS）和 538 FAIL 的旧分账。
- **所有发布门槛不受影响**，包括几何 FAIL、性能 FAIL、原生、Windows、真人首玩、公证等。本人不批准任何事项，不签任何门槛，不宣称“视觉通过”。
- 未覆盖：FLOW-ACTIVATE 1280 设计图和 FLOW-REPAIR 设计图没有读；禁用态和其他确认框不在这 55 张中。
- commit / PR：无。
