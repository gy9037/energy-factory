# R9g14 Claude 产品返修第五批：交付报告

- 任务：`R/tasks/UI-IMPL-R3-R9g14-CLAUDE-DEV-BATCH5.md`。依据：第四批 A3 复验 `R/research/2026-11-08-r9g14-batch4-a3-review/g2|g3`（findings.json、summary.md；g1 已读，不涉及本批），设计图 `R/research/2026-10-30-ui-design-pack/pages-r3/{FLOW-ACTIVATE,EXP-04,H02,H05}/`。
- 执行者：Claude CLI，模型 claude-opus-5-5（启动参数 `--model opus`），session `c5d3d974-1ef2-46e3-9db3-45368acf2056`。回执 `acceptance.json`，accepted_at 2026-11-09T09:14:05+0800，写在动代码之前。
- 状态：**review**。本人不自我验收，不宣称视觉通过。
- 仓库 `P = R/product/energy-factory-art-p2-r2`：
  - 基线：开工前核对 HEAD `57d43e6291624c0862fced9f66f108b4b435a73e`，分支 feature/ui-r9g14-batch4，src/tests 无改动。
  - 新建分支 `feature/ui-r9g14-batch5`，**commit `7beec04d9ac4f5015a390cca98b2065194e8ecdf`**，父提交 57d43e62。
  - 只逐个 `git add` 本批 4 个文件（3 src、1 test）。没有用 `git add -A`/`.`，没有 reset、checkout 覆盖、stash、clean。工作树原有约 16.7 万个历史删除和未跟踪项原样保留。无 push、PR、merge。

标记：**已验证** = 本人运行或实测；**推断** = 本人解释，未单独验证；**需设计决定** = 交设计/PM/统筹。行号 before 指 57d43e62，after 指 7beec04d。

## 1. 逐项 before / after

### 1 C2-R9g14B4-HELP-JUSTIFY-LOOSE-LINE（帮助正文取消两端对齐）

**原因核实（已验证，headless 探针 `probe/lines.gd`、`probe/variants.gd`，结果 `probe/lines-b4.txt` / `lines-b5.txt`）**

- 左对齐后，H05 首行在“每座设备单独付费升级，”后提前折行，行尾空白 50 / 48 / 34 / 50 / 52 / 57 px（1280@100/125/150、1920@100/125/150）。
- 原因不是 AUTOWRAP_WORD_SMART 对中文的断词：中文仍逐字可断。真正原因是最小不可断单元“等⁠级 0→”：
  - “等⁠级”由 WJ（U+2060）连接，“级 0”由 NBSP 连接，这两处是第三批有意设置的；
  - 数字和其后的“→”之间按 UAX #14 LB23（NU × AL）本来就不可断。
  - 所以“等级 0→”约 4 字宽，放不进行尾剩余宽度。
- 第四批 report 说“→ 后本来可断”是对的，但“→ 前”不可断，第四批没提到。

**做法：可控断点，不拉伸字距。** 在“等级 n”与其后的“→”之间加零宽空格 U+200B。“等级 n”内部仍然不断，“→”之后仍然可断。

| 文件:行 | before | after |
|---|---|---|
| help_panel.gd:175-180 → 179-181 | `horizontal_alignment = HORIZONTAL_ALIGNMENT_FILL`；`justification_flags = WORD_BOUND\|KASHIDA\|SKIP_LAST_LINE` | `horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT`；删除 justification_flags 设置 |
| help_panel.gd:42 → 46（H05 正文） | `等⁠级 0→等⁠级 1→等⁠级 2` | `等⁠级 0​→等⁠级 1​→等⁠级 2`（每个 → 前加 U+200B） |
| help_panel.gd:—→37-40 | — | 注释：原因（LB23）和断点做法 |

**H05 首行行尾空白（已验证，suite 记录 `r3s1.json` 中 r9g14b5 help 一项）**

| 变体 | before（左对齐时） | after | 首行末 / 次行首 |
|---|---|---|---|
| 1280@100 | 50 px | 7 px | …升级，等级 0 / →等级 1→等级 2… |
| 1280@125 | 48 px | 3 px | …等级 0→等级 1 / →等级 2… |
| 1280@150 | 34 px | **34 px（不变）** | …单独付费升级， / 等级 0→… |
| 1920@100 | 50 px | 7 px | …等级 0 / →等级 1… |
| 1920@125 | 52 px | 4 px | 同上 |
| 1920@150 | 57 px | 0 px | 同上 |

- 1280@150 字号 18，“等级 0”约 50px，放不进 34px，所以首行仍在“，”后折行。34px 约 1.9 字，是不拆“等级 n”时的最小可能空白。
- 副作用：大多数档次下次行以“→”开头（例如“→等级 1→等级 2 需要两次”）。见第 4 节第 1 条。

### 2 C2-R9g14B4-H02-150-ORPHAN-HANG / C2-R9g14B4-H02-1920-150-GOUMAI-SPLIT

| 文件:行 | before | after |
|---|---|---|
| help_panel.gd:39 → 43（H02 第 2 段） | `在合法位置购买（新建为…` | `在合法位置购⁠买（…`（U+2060） |
| help_panel.gd:39 → 43（H02 第 3 段） | `行从 1 起。`（只有“从 1 起”不断） | `行⁠从 1 起。`（“行从 1 起”整体不断） |
| help_panel.gd:40 → 44（H03 第 2 段） | `没有维修按钮。` | `没有维修按⁠钮。` |

没有改文意，只加了不可见的连接符。

**断行结果（已验证）**

| 位置 | before | after |
|---|---|---|
| H02 第 3 段 1280@150 | “…AA–AJ，行” / “从 1 起。”；行尾空白 55px | “…AA–AJ，” / “行从 1 起。”；行尾空白 **73px** |
| H02 第 3 段 1920@150 | 同上；80px | 同上；**100px** |
| H02 第 2 段 1920@150 | “…在合法位置购” / “买（新建…”；18px | “…在合法位置” / “购买（新建…”；38px |
| H03 第 2 段 1920@125/150 | 段末行只有一个“钮。”（孤字，第四批即存在） | 段末行“按钮。” |

- H02 第 3 段行尾空白变大，原因是“行从 1 起。”整体移到下一行。这是“不留孤立的‘行’”与“从 1 起不拆”同时满足时的必然结果，见第 4 节第 2 条。
- H03 一项（已验证）：核对“其余帮助页”时发现的同类单字孤行，第四批 suite 已存在，不是新引入的。本人顺手用同样做法修正，未改其它内容。这一处超出任务表原文，特此列明。

**其余帮助页核对（已验证，探针在 6 种实际正文宽度/字号下逐行排版 H01–H14）**

- 实际宽度/字号：1280：788/15、897/16、920/18；1920：788/15、889/17、1041/20。数值取自第四批 suite 记录，与本批 suite 记录一致。
- H01、H04、H06–H14 的正文没有改动，断行位置与第四批**逐行相同**（`lines-b4.txt` 与 `lines-b5.txt` 的 diff 只涉及 H02、H03、H05）。改回左对齐不改变断行位置。所以这些页没有新孤字或新拆词。
- 改后 H01–H14 在全部 6 档下：没有单字段末行（ORPHAN1 = 0）；购买、行从 1 起、从 1 起、按钮、等级 n 都没有被拆开。
- 仍存在的旧现象（第四批即有，未改，见第 4 节第 3 条）：
  - 两字段末行：H01“收入。”、H09“半卖。”、H12“接入。”、H03“按钮。”。
  - 普通词在行尾被拆开，例如“倒计/时”“救/助”“持/久化”。
  - 约 20 处“标点 + 单字”行尾，例如“…，没”。

### 3 C2-R9g14B4-REPAIR-DISABLED-NO-UNAVAILABLE-LABEL

**设计写法（已验证，读设计图）**

- FLOW-ACTIVATE 的 mockup.png 与 mockup-1920-100-day.png：不可用金色主按钮写作“确认启用（不可用）”。
  - 全角括号直接接在按钮文字末尾，没有空格或“·”。
  - 颜色与按钮文字相同（禁用文字色）。
  - 按钮为暗金底。
- EXP-04 设计图写作“确认购买（不可用）”，规则相同。
- 带金额时的写法设计中没有示例。本批放在金额之后，即“确认热修 · [金币] 120（不可用）”。见第 4 节第 4 条。

| 文件:行 | before | after |
|---|---|---|
| price_button.gd:—→38-41 | — | `var disabled_note := "（不可用）"`；"" 表示不加 |
| price_button.gd:67-73 → 109-117（price_rects） | 宽度只含前缀/金币/金额/后缀 | 禁用时加入 note 宽度，新增 `"note"` 矩形，位于整组最后 |
| price_button.gd:—→138-139（_draw） | — | 禁用时用禁用文字色在末尾画 note。`text` 属性本身不变 |
| price_button.gd:55-58 → 68-100 | — | `_fit_note()`：note 显示时，按钮最小宽度至少等于绘制宽度 + 禁用样式左右内边距；恢复可用时还原调用方原来的最小宽度。`note_shown()`、`visible_text()`（测试用，返回玩家可见文字） |
| selection_panel.gd:—→509 | — | 选中面板暗色“热修…”按钮 `disabled_note = ""`：它不是金色主按钮，而且在 R3 中不会以禁用态显示 |

**影响面（已验证）**

- 所有禁用的金色 price_button 都会显示“（不可用）”。
- 产品中实际会出现的是扩建确认的“确认购买”（EXP-04 / EXP-01 资金也不足时），现在显示“确认购买（不可用）”，**与 EXP-04 设计图一致**。
- 热修确认和启用确认在产品中不会禁用（第四批已核实），只有测试演示页 FLOW-REPAIR-DISABLED 中出现。
- 可用态不显示 note，FLOW-REPAIR、FLOW-ACTIVATE、EXP-02 已逐变体断言。

### 4 C2-R9g14B4-REPAIR-DISABLED-COIN-FAINT-100

**原因（已验证，读 SVG 和第四批截图）**

- 金币图标是深棕底（#71532c）加浅金描边（#e6be76）。
- 禁用乘色 (0.78,0.78,0.78,0.62) 之后，描边在暗金禁用底（#665139）上几乎消失。
- 第四批的深色外圈在深色底上也起不到作用。

| 文件:行 | before | after |
|---|---|---|
| price_button.gd:30 → 29-32 | `COIN_DISABLED := Color(0.78, 0.78, 0.78, 0.62)` | `Color(0.78, 0.78, 0.78, 0.9)`：仍去饱和、变暗，只提高不透明度 |
| price_button.gd:—→33-37 | — | `coin_outline_disabled := Color("#C4B28E", 0.9)`：禁用时用浅色外圈（取禁用文字色） |
| price_button.gd:101 → 147（coin_shadow） | 禁用时阴影 alpha × 0.62 | 禁用时不画阴影 |
| price_button.gd:113 → 159（coin_ring） | 禁用时深色外圈 alpha × 0.62 | 禁用时改用浅色外圈；coin_outline 为透明的按钮（暗色热修）仍然不画 |

**几何不变（已验证，断言）**：外圈仍在“金币绘制半径 + coin_size/16”以内（100% 时 +1px，外径 ≤ 直径 +2px），所以是描边，不是圆盘。

**截图像素（已验证，suite 每张禁用态截图都断言）**

| 指标 | 数值 |
|---|---|
| 禁用底面亮度 | 0.328 |
| 浅色外圈亮度（各方向最亮点的中位数） | 0.634–0.665 |
| 金币自身亮边亮度 | 0.539–0.563 |
| 断言阈值 | 外圈 ≥ 底 + 0.2；亮边 ≥ 底 + 0.15；底 ≤ 0.45 |

- 1280/1920 × 100/125/150 × day/night 共 12 张，全部通过。
- 与可用态的区别：可用态是亮金底（0.725）配深色外圈（0.236），即深圈亮底；禁用态是暗底配浅圈，明暗关系相反。
- 本人只看了 1920@100 的按钮裁剪，作为工程自检：金币可辨认，后面接“120（不可用）”。

## 2. 测试与断言

### 旧断言变更（逐条；没有删除断言，只改为新期望）

文件 tests/formal/ui_r3_s1_runner.gd，行号为 after。

1. :2718 R9g14b2 H05 链：期望文本从 `等⁠级 0→等⁠级 1→等⁠级 2` 改为 `等⁠级 0​→等⁠级 1​→等⁠级 2`（加入 U+200B）。
2. :2988 R9g14b3 FLOW-ACTIVATE：`COIN_DISABLED == (0.78,0.78,0.78,0.62)` 改为 `== (0.78,0.78,0.78,0.9)`。
3. :3042 `_ring_ok`：外圈颜色条件由“亮度 < 0.2”改为“可用时 < 0.2，禁用时 > 0.5”。几何条件不变。
4. :3081 R9g14b4 逐变体：由“正文 FILL + SKIP_LAST_LINE + 不含 DO_NOT_SKIP_SINGLE_LINE”改为“正文 LEFT”。
5. :3084-3085 R9g14b4 逐变体：由“首行排满宽度”（`_first_line_fill`）改为“首行行尾空白 ≤ 2 字”（新 `_first_line_tail`）。H02/H05 实际最大值为 34px@18。
6. :3098-3099 R9g14b4 禁用演示：由“COIN_DISABLED alpha 0.62；外圈和阴影 alpha 乘以 0.62”改为“alpha 0.9；外圈 == coin_outline_disabled；阴影 alpha 0”。
7. :3203 R9g14b4 case：由“FILL/SKIP_LAST_LINE/不含 DO_NOT_SKIP + WORD_SMART”改为“LEFT + WORD_SMART”。
8. :3215 R9g14b4 case：H02 期望由 `行从 1 起。` 改为 `行⁠从 1 起。`。
9. :3224-3227 R9g14b4 矩阵（H02/H05/H09 × 字号 14–21 × 宽度 300–890）：
   - 原断言是“每个两端对齐的首行都排满”。
   - 现在改为“首行后面的第一个不可断单元永远不是整个‘等级 n→’”。
   - 用第四批文本时这条会失败（单元为“等⁠级 0→”）。
   - 本人曾试过更严格的“首行贪心（空白 < 下一单元宽）”，但这个近似在单独测量拉丁“L”和收尾标点时有误差，导致 3 例误报，所以收窄到原问题本身。
10. :3257 R9g14b4 FLOW-ACTIVATE/REPAIR 禁用：由“外圈 alpha = coin_outline.a × COIN_DISABLED.a”改为“外圈 == coin_outline_disabled 且亮度 > 0.5”。
11. :3266 R9g14b4 FLOW-REPAIR-DISABLED：由“外圈 alpha < coin_outline.a，COIN_DISABLED 0.62”改为“浅色外圈、无阴影、COIN_DISABLED 0.9”。几何条件不变。

**另外发现（未改）**

- 第四批的“H05 每个 → 后可断”（after :3214）用的是 `_soft_breaks(…, 1.0, WORD_SMART)`。WORD_SMART 带 BREAK_ADAPTIVE，宽度为 1px 时会在每个字形处断开，所以这条断言恒为真，没有检验力。
- 本批新增 `_break_opportunities`（只用 WORD_BOUND，无 ADAPTIVE），并用它重新断言“→ 前后都可断”“等级 n 内无断点”。旧断言原样保留，未改。

### 新增断言

**`case_r9g14b5()`（:3410 起）**

- 入口：spec 会运行它；`--case=r9g14` 会连同运行；也可用 `--case=r9g14b5` 单独运行。
- headless 共 122 checks。

| 项 | 断言内容 |
|---|---|
| 第 1 项 | 帮助正文不是 FILL，是 LEFT；用 WORD_BOUND 断点核对，H05 每个“→”前后都可断，等级 n 内无断点 |
| 第 2 项 | H01–H14 在 6 种实际宽度/字号下：没有单字段末行；购买、行从 1 起、从 1 起、按钮、等级 n 都不被拆开；H05 首行空白 ≤ 2 字且贪心。对照组：第四批 H02 文本在 1920@150 下确实会拆“购买”和“行从” |
| 第 3 项 | 独立 PriceButton：可用时 `visible_text()=="确认购买"`；禁用时为“确认购买（不可用）”而 `text` 不变，最小宽度容纳 note；恢复后 note 消失，最小宽度还原。暗色热修按钮 note 为空。1920 × 100/125/150 下：FLOW-REPAIR-DISABLED 为“确认热修 · [金币]120（不可用）”，且 note 在按钮内边距之内；FLOW-REPAIR、FLOW-ACTIVATE 可用、不含“不可用” |
| 第 4 项 | 禁用金币 alpha ≥ 0.85；浅色外圈；无阴影；不超出金币 +2px；浅圈与深圈明暗相反 |

**截图矩阵逐变体检查**

- `_r9g14b5_shot_checks`（:3335，接入 flow_checks）：
  - H01–H14：正文 LEFT 且不是 FILL；保护词不拆；无单字段末行；H05 首行不在整条链前折行。
  - FLOW-REPAIR、FLOW-REPAIR-DISABLED、FLOW-ACTIVATE、EXP-01/02/04 的金色按钮：禁用时以“（不可用）”结尾，可用时不含；绘制宽度 + 内边距 ≤ 按钮宽度。
  - FLOW-REPAIR-DISABLED 文字精确等于“确认热修 · [金币]120（不可用）”。
  - EXP-04 文字精确等于“确认购买（不可用）”。
- `_r9g14b5_after_shot`（:3402）：读取**保存的 PNG**，断言禁用金币可辨认，阈值见第 1 节第 4 项。

### 运行结果（已验证）

**headless 预跑**

- 在临时 runtime `/tmp/r9g14b5-rt` 中运行，隔离 HOME。结果副本在 `O/headless-presuite/`。

| runner | checks | failures |
|---|---|---|
| ui_r3_s1 `--case=r9g14b5` | 122 | 0 |
| ui_r3_s1 `--case=r9g14`（b1–b5，改第 9 条后重跑） | 501 | 0 |
| ui_r3_s1 spec（同上重跑） | 1194 | 0 |
| ft10_h / ft08_details / ft10_t1b / ft10_12slot / ft10_layout_a1 | 660 / 56 / 225 / 3381 / 1026 | 0 |
| ft08_pages / ft08_sale / ft10_layout_spec / ft03_ui / ft10_art / ft10_s | 52 / 319 / 461 / 206 / 337 / 143 | 0 |
| ft10_ui_s3 | 1613 | **215** |

- 第 9 条首次运行时，r9g14all 和 spec 各有 1 个失败，就是上面说的贪心近似误报。收窄后重跑都为 0。原始失败日志已被重跑覆盖，失败内容记在本节第 9 条。
- **ft10_ui_s3 的 215 个失败是既有问题（已验证）**：
  - 在同一 runtime 中把 4 个文件换回 57d43e62 版本重跑，结果同样是 1613 / 215（`headless-presuite/ft10_ui_s3_base.*`）。
  - 失败都是 scale roundtrip 图标纹理和尺寸类（settings icon exists、help exact texture、32*s），与本批无关。
  - 该 runner 只在 `--s3` 模式下运行，不在 `--suite` 中。第四批没有运行它。

**非 headless 自检**

- 在 GUI 窗口内、临时 runtime 中运行。
- 限定页面：FLOW-REPAIR-DISABLED、FLOW-ACTIVATE、H05、H02、H03、EXP-04，1280/1920 × 100/150 × day。
- 结果：1104 checks，0 failures。副本在 `O/gui-selfcheck/`，没有写入 P 的证据目录。

**完整 suite**

- 命令：`python3 docs/formal-art/ui_layout_run.py suite-r3r9g14b5 --suite --split-r3-shots --run-root docs/verification/evidence/ui-layout/r3s1`
- 目录：`P/docs/verification/evidence/ui-layout/r3s1/suite-r3r9g14b5/`，新建，没有覆盖旧证据。stdout 副本在 `O/suite-stdout.log`，末尾 `FINAL True`、`exit 0`。
- final-integrity：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r9g14b5/final-integrity.json`
  - sha256 `20cdc43599db7f3887fff9e708a93d9b338a34346335d2a132edda6cad142ce8`
  - **pass=true，source_unchanged=true**，head=`7beec04d9ac4f5015a390cca98b2065194e8ecdf`
  - `no_settings_files=false`，原因与前几批相同：隔离的 `editor_settings-4.7.tres`。
- source-manifest.json sha256 `914456b204840c8682983bb48ec6c81d694af52c8788ea6de348891e0997096c`。
- 28 个子运行全部 exit 0、failures 0、无 SCRIPT ERROR，合计 **71,312 checks、0 failures**。

| job | checks（Δ vs b4） | job | checks（Δ） |
|---|---|---|---|
| spec | 461 | r3s1 | 1194（+120） |
| a1 / a1-shot | 1026 / 964 | r3s1-shot-1280-day / night | 3599 / 3468（各 +15，EXP 按钮检查） |
| art | 337 | r3s1-shot-1920-day / night | 3453 / 3318（各 +15） |
| matrix / matrix-shot | 3381 / 3559 | r3s4-shot-1280-day / night | 5789 / 5789（各 +153） |
| ft03ui | 206 | r3s4-shot-1920-day / night | 5843 / 5843（各 +153） |
| ft07ui | **20272（−25）** | r3s5-zh | 1135 |
| help / settings / tutorial / notify | 660 / 143 / 225 / 137 | pages / details / sale / firstrun / firstrun-shot | 52 / 56 / 319 / 44 / 39 |
| import | exit 0 | | |

- r3s4 的增量来自 H01–H14 和三个确认页的 b5 逐变体检查。
- ft07ui −25：第四批报告记录过同一导航用例 `NAV-confirm-research-*` 实例数在不同运行间有 ±5×5 的波动，第四批是 +25。本批没有改 ft07ui 或研究确认流程，推断是同一波动，未逐项核对。

## 3. 新截图

- `O/screenshots.json`：216 行，字段 page、window、scale、theme、path、sha256，sha256 由本人对文件重算。清单 sha256 `23af2e93d640618c67e45161816d6d4546934fb8c20228c3631fd1dbda3a56e3`。
- 覆盖 18 页，每页 1280/1920 × 100/125/150 × day/night 共 12 张：
  - H01–H14，均有截图；
  - FLOW-REPAIR、FLOW-REPAIR-DISABLED、FLOW-ACTIVATE；
  - 第 3 项影响面抽查 EXP-04，位于 r3s1-shot 任务。
- day 与 night 同 hash 的有 28 对，即 H01–H14 各自的 1280@125/150。属已知旧问题 C2-R9g14S-NIGHT-BYTE-IDENTICAL，不是本批引入。第四批只列了 H02/H05，所以只看到其中 4 对。
- 本人只看了以下几张作为工程自检，**不是 A3 视觉验收**：
  - GUI 自检：FLOW-REPAIR-DISABLED 1920@100 按钮裁剪、H05 1920@100 正文裁剪；
  - suite：FLOW-REPAIR-DISABLED 1920@100 全图和 1280@100 全图、H02 1920@150 正文。

## 4. 需设计决定 / 观察

1. **H05 次行以“→”开头（需设计决定）**：
   - 为了让首行不因整条“等级 0→”链而提前折行，“→”前加了断点。大多数档次下次行以“→等级 1→等级 2…”开头。
   - 如果不接受行首箭头，可选做法有两种：接受约 2–3 字的行尾空白（第四批左对齐时的状态），或者改写这句文案（例如不用箭头链）。改文案属文意范围，本批未做。
   - 1280@150 仍有 34px（约 1.9 字）空白，在不拆“等级 n”的前提下无法消除。
2. **H02 第 3 段 150% 行尾空白（需设计决定）**：
   - “不孤立‘行’”和“从 1 起不拆”同时满足，只能把“行从 1 起。”整体移到下一行。上一行行尾空白在 1280@150 为 73px（约 4 字），在 1920@150 为 100px（约 5 字）。
   - 替代做法：改为“行号从 1 起”这类微调文案，或接受“行从 / 1 起”的拆法。任务要求不改文意、“从 1 起”不拆，所以本批未采用。
3. **中文正文的一般断行（观察，未改）**：Godot/ICU 对中文逐字断行，没有中文禁则以外的词感。所有帮助页仍有以下现象，第四批即存在，本批没有新增：
   - 普通词在行尾被拆开（“倒计/时”“救/助”等）；
   - “标点 + 单字”行尾（约 20 处）；
   - 两字段末行（收入。半卖。接入。按钮。）。

   如果要系统处理，需要词表或文案规范，属设计决定。
4. **带金额的不可用写法（需设计决定）**：设计只有无金额的“确认启用（不可用）”“确认购买（不可用）”。本批把“（不可用）”放在金额之后：“确认热修 · [金币] 120（不可用）”。按钮因此变宽，1280@150 下仍在弹窗内（已断言）。另一种写法是禁用时隐藏金额，只写“确认热修（不可用）”。
5. **禁用态仍是演示态**（同第四批第 4 节第 3 条）：热修、启用确认在产品中不会禁用。产品中实际出现“（不可用）”的是扩建确认（EXP-04）。
6. **任务要求复核、未修改的项**：
   - REPAIR-DISABLED-BG-WARN-LEFT-CLIP：1920 各档背景右栏红色提示条“不能维修：金币不足…”左缘仍有一个只露出一部分的小符号，本批未改。本人放大看了 1920@100，确认仍在。
   - 背景供电路径卡截断：1280@100 下右栏供电路径卡被底部“移动 / 恢复发电 / 升级”按钮行截断，只露出第一行，本批未改。
7. **超出任务表原文的一处**：H03“按⁠钮”。理由见第 1 节第 2 项。
8. 任务明确排除的项都没有改动：字体打包、BODY_FACES、R3.bold、600 字重、A-03、RES、温度/热量措辞、32 项几何、R9d8、COVER、经济、content、存档、Session、Commands。
9. 未运行：ft08_d1_runner、ft08_pub_d_runner（原因同前几批）。没有原生运行或固定包运行，所有原生和 Windows 门槛保留。Windows 上的断行和字体没有验证。

## 5. GUI 窗口登记与释放

- 预检：完整 ps 1068 行，Godot/Energy Factory matches=0（`O/gui-preflight-full-ps.txt`）。
- 登记：2026-11-09T09:32:50+0800，截止 10:32:50（≤60 分钟），已追加到 `R/tasks/GUI-RELAY-R9G6-A3-20261104.md` 末尾。登记前完整 ps 1067 行，matches=0（`O/gui-window-start-full-ps.txt`）。上一条是第四批 2026-11-08T23:30:06 的释放记录。
- 窗口内运行了两项：
  - 临时 runtime 中的限定页非 headless 自检（exit 0）。
  - suite-r3r9g14b5：09:33:27 开始，10:02:34 结束，FINAL True。
- 释放：2026-11-09T10:02:52+0800。完整 ps 930 行，matches=0（`O/gui-release-full-ps.txt`），已在 relay 追加释放记录。时间也记在 `O/gui-window.txt`。
- 没有终止任何进程，包括本人自己的进程（本批没有卡住的进程）。没有运行 baseline-import-r1，没有触碰 native-run-01、save 或 writer.lock，没有启动固定包原生窗口。

## 6. 产物与下一步

- O = `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-11-09-r9g14-claude-dev-batch5/`
- 文件：acceptance.json、report.md、screenshots.json、done.json、suite-stdout.log、headless-presuite/、gui-selfcheck/、probe/（探针脚本和逐行断行表）、gui-*-full-ps.txt、gui-window.txt。
- commit 7beec04d，分支 feature/ui-r9g14-batch5，无 PR。
- 下一步：统筹核对产物 → 独立 Claude A3 静态复验 → 统筹限定终验。
- 建议复验重点：
  - H05 行首“→”；
  - H02 150% 第 3 段行尾空白；
  - H01–H14 左对齐后的整体观感；
  - 禁用按钮的“（不可用）”位置和金币可辨认度；
  - EXP-04 与设计的一致性。
- 用户对当前 SHA 的批准、Windows 和原生等门槛全部保留。
