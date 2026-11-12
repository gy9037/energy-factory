# R9d8-b12-20261110-v1：相对 batch-11（R9d8-b11-20261109-v1）的逐条差异

状态：review-candidate。设计者不自批，也不宣称 32 项几何 FAIL 已解决。

- **B11 原样保留。** 本批没有写入 B11。复制前把 B11 的 175 个文件（不含 claude-output.jsonl）的 sha256 记入 `b11-source-hashes.txt`；收尾时重算为 `b11-source-hashes-end.txt`，`diff` 输出为空（B11-UNCHANGED）。
- **B11 源文件副本**在 `b11-copy-baseline/`，包括 scene.html、scene.js、scene.css、inputs.json、prepare.py、render.mjs、selftest.html、build_manifest.py、build_done.py、pslog.sh、compare_b10.py，以及 exp04/sheet.mjs。可以直接用 `diff -u b11-copy-baseline/scene.js scene.js` 对比。
- **依据：**
  - 用户决定 `R/decisions/2026-11-08-r9g14-followups-offscreen-render.md` §12、§13、§14；
  - B11 审查 `R/research/2026-11-09-r9d8-batch11-independent-review/summary.md`（R01–R08）；
  - 产品报告 D8 §2、§6 和 D9 §1、§3、§6。

## A. 第 1 项：EXP-04 按 §13 回改（scene.js `exp04()`）

| # | 位置（b12 scene.js） | b11 | b12 | 依据 |
|---|---|---|---|---|
| A1 EXP-m | :243-244、:271 | 状态行用卡标题角色 `ctitle`：1280 14/18/20，1920 16/18/20 | 改用 `stfs = body + 2`：1280 16/18/20，1920 18/20/22；字重 600（Medium）不变；行框 28/30/32 不变 | §13.4；V11 R01；产品 expansion_dialog.gd:343-346（只读核对） |
| A2 EXP-k | :246、:274-275 | “无法购买：”和“· 金币不足，还差 [金币]92”用 #efb5a6 | 改为 #ff8a7a（产品 REASON_RED）。金币图标 + 数值的写法不变；这是扩建弹窗内部的写法，不涉及 Reasons.text 的其他调用方 | §13.5；D9 §1 X5；见报告 §1.2 关于颜色的说明 |
| A3 EXP-d2 | :245（只改注释） | 1920 14/16/18 / 1280 12/14/16 已按推荐画，注释写“NEEDS USER DECISION” | 数值不变；注释改为“已决 §13.2” | §13.2 |
| A4 EXP-g2 | :287-290 measurements | 只记录 `topBarOverlap` | 新增 `statusBarOverlap`（1280 为 0/0/8，1920 为 null）、`modalBottom`、`sizeDecision`；弹窗尺寸不变 | §13.3；V11 R02；R9d4.md:15（状态栏 y688） |
| A5 EXP-j | 无改动 | 表格标签 #deeaed、400 | 不变（已与 §13.5 一致） | §13.5 |
| A6 EXP-b2 | 无改动 | 保留红色原因块 | 不变 | §13.1 |
| A7 | :287 `fonts`/`reasonColor`/`tableLabel` | — | measurements 增加这些字段，便于复核 | — |
| A8 | :294 `revisions` | — | 新增 `b12-EXP-m-status-body+2`、`b12-EXP-k-reason-ff8a7a`、`b12-EXP-g2-statusbar-overlap-measured` | — |
| A9 | prepare.py:43、:45；render.mjs:19 | 版本 b11 | 版本号改为 R9d8-b12-20261110-v1；`derivedFrom` 改为 b11 | — |

**说明（如实）：** scene.js 和 render.mjs 文件头注释仍写 “R9d8-b11 …”。最终渲染（run1-final）之后没有再改源文件，以免输入 hash 与 manifest 不一致。实际版本号以 render.mjs:19 的 `VERSION`、inputs.json 的 `version` 为准。

**输出变化（`exp04-b11-b12-diff.json`，脚本 `compare_b11_exp.py`）：**

- 6 页的关键矩形（16 个 data-rect）都没有变化。
- 门槛计数与 B11 相同，都是 0。
- 字形统计与 B11 逐项相同。
- fontFaceMismatch 为 0，非思源字形为 0。

| 页 | 状态行字号 | 状态行墨迹框宽 | 原因块颜色 |
|---|---|---|---|
| 1280@100 | 14 → 16 | 140 → 160 | #efb5a6 → #ff8a7a |
| 1280@125 | 18 → 18（不变） | 不变 | 同上 |
| 1280@150 | 20 → 20（不变） | 不变 | 同上 |
| 1920@100 | 16 → 18 | 160 → 180 | 同上 |
| 1920@125 | 18 → 20 | 180 → 200 | 同上 |
| 1920@150 | 20 → 22 | 200 → 220 | 同上 |

1280@125/150 在 b11 用的卡标题角色正好等于“正文 + 2”，所以这两页只有颜色变化。

## B. V11 遗留项

| # | 项 | 处理 |
|---|---|---|
| B1 | R04（B11 报告 §1.4 写 600 字形 +7） | **更正为 +8。** B10 → B11 的 PENDING guide-off 页 Medium 字形从 38 增加到 46（本批读取两份 measurements 核对）。“8 台”按 3 个字形计，即“8”、空格、“台” |
| B2 | R05（B11 报告/CHANGES 写 scene.js 第 126 行） | **更正为 B11 scene.js 第 128 行。** 126 是 B10 的行号（本批 grep 核对：B10 :126，B11 :128） |
| B3 | R06（标题中的“E1”依据） | 列入“需 PM 确认”。“扩建 E1 · 资金不足”的包号来自产品标题格式与产品测试，不来自已批规则：R9d4 §5 没有规定标题文字；R9d2.md:46 中的同类标题“扩建完成 · 障碍清理”不带包号。设计稿继续照产品画，没有改动 |
| B4 | R07（需用户决定条目的描述不完整） | 报告 §1.3 逐条补全，已决的标“已决 §13”。b2 写明三处都在说缺钱；d2 写明与 1920 整体字级一起落实，并同样作用于 EXP-01/02；g2 写明 150% 压住状态栏 8px |
| B5 | R08（背景差异漏列） | 报告 §1.4 补列两处：P7 状态栏写“自动跟踪运营时间”（按 V11 记录），本体系写“演示布局”；P7 1920 地图工具条写“适配视口 · 79%”。这两处都只是背景（调用现场的状态栏/工具条现状），不属于弹窗设计，不改设计语义 |

## C. 第 2 项：方案示意（新增，不改既有设计页）

| # | 文件 | 内容 |
|---|---|---|
| C1 | `proposals/render-proposals.mjs` | 方案渲染器，只用 headless Chromium。a：在本体系 LAY-01-1280-150-day-U3 页上，加载后用 DOM 编辑左栏高度；b：局部示意 HTML；c：在 A-01 高缩放外壳上叠加示意教程面板；d/e：帮助正文断行测量与示意 |
| C2 | `proposals/d/copy-cases.json` | 用 W3 的 9 处 + H02 两个替代写法 + E 段末两字连排，从产品 help_panel.gd 原文（只读）生成的测试文本 |
| C3 | `build_proposals.py` → `proposals/<a..e>/proposal.json` | 每项包括：现状、方案、依据文件:行、利弊、实测、推荐、示意图路径 |
| C4 | `proposals/proposals-run-{all,c,de,e}.json` | 各次方案运行的原始记录 |

**没有改动：**
- scene.js 中 `exp04()` 以外的代码，以及 scene.css、selftest.html。
- 其他 B10/B11 页面没有重渲染。PENDING 两页和 A-01-ROUTE-1280-125-day 作为对照重渲染，结果与 B11 **逐字节相同**。

## D. 没有改动的内容

- 经济数值、金额、规则语义、文案（EXP-04 文字与 B11 相同）。
- 弹窗尺寸（R9d4 §5 定值）。
- COVER125/150：背景地图仍为 75%。
- 卡框约定（b09）。
- 字体文件：与 B11 副本及 FL 字体锁 hash 一致，见 render-manifest `fontFiles`。
- 产品截图只用来列现状与差异，不是设计来源。c 项 C0 矩形取自 D9 §6 的坐标数值，没有描摹产品外观。
