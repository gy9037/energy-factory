# R9g14 Claude 产品返修第三批：交付报告

- 任务：`R/tasks/UI-IMPL-R3-R9g14-CLAUDE-DEV-BATCH3.md`。依据：第二批 A3 复验 `R/research/2026-11-08-r9g14-batch2-a3-review/g1|g2|g3/findings.json`，以及 pages-r3 设计图。
- 执行者：Claude CLI，模型 claude-opus-5-5（启动参数 `--model opus`），session `5e0afa24-f8de-4609-9c76-734aca32a827`。回执 `acceptance.json`，时间 2026-11-08T17:47:39+0800。
- 状态：**review**。本人不自我验收，不宣称视觉通过。
- 仓库 `P = R/product/energy-factory-art-p2-r2`。
  - 基线：开工前核对 `357a0c295184ccf988d08601b6d60370c1a64232`（feature/ui-r9g14-batch2），与要求一致。
  - 新分支 `feature/ui-r9g14-batch3`，**commit `6e997d4601a3b5f594d0f4f91b723d253e8cf710`**，父提交为 357a0c29。
  - 没有 push、PR 或 merge。
- 只 `git add` 了本批 7 个文件：4 个 src，3 个 tests。没有用 `git add -A`/`.`，也没有执行 reset/checkout/stash/clean。工作树原有的约 16.7 万条历史删除和约 2455 个未跟踪项（含旧 `.uid`）原样保留。

标记说明：**已验证** = 本人运行或实测得到；**推断** = 本人解释，未单独验证；**需设计决定** = 交设计/PM/统筹决定。

## 1. 逐项 before / after

行号说明：before 指 357a0c29，after 指 6e997d46。

### 1 C2-R9g14B2-DEV-EMPTY-BODY-MONEY-TEXT

| 文件:行 | before | after |
|---|---|---|
| information_shell.gd:516→516 | `dev_empty_body=_tag(_label(ev,""),"empty_body")` | `_money_label(ev,"")`。文字仍是“…（360 金币，1×1）。”，绘制为“（[图标] 360，1×1）”。follow_label 沿用 empty_body 的灰色和居中 |

全仓复查 `_coins(`（src 共 8 处调用，information_shell.gd:965/1012/1024/1027/1166/1191×2/1396）：

- 只有 1396（DEV-EMPTY）原先进入纯文字 Label，本批已改。
- 其余位置的去向：
  - `rd_rows` / `cash_rows["coins"]` 是 `_row(...,money=true)` 生成的 MoneyLabel。
  - 确认框正文 `info` 是 MoneyLabel，确认按钮是 PriceButton。
  - 965 是网格卡的 meta "full"：已启用场地时进入 rd_sub（MoneyLabel）；未启用场地的 rd_sub 被 982 覆盖。
- 结论：没有其他新发现。

不经 `_coins(` 的“N 金币”字面（如 build_menu tooltip、field_view 雾区、layout_dialog、toast、formal_main 状态栏，以及 sale_summary 等），与第二批 §4-3 清单相同，按任务表排除。

### 2 C2-R9g14B2-H05-150-LEVEL-WRAP

| 文件:行 | before | after |
|---|---|---|
| help_panel.gd:36/39/43→38/41/45（H02/H05/H09 正文） | `等级 0`、`等级` | `等⁠级 0`、`等⁠级`：用 WORD JOINER 禁止“等级”二字之间断行，用 NBSP 禁止“等级”与数字之间断行 |
| help_panel.gd:169→172-173 | 正文 Label 为 `AUTOWRAP_ARBITRARY` | 改为 `AUTOWRAP_WORD_SMART` |
| help_panel.gd:34-35 | — | 新增注释 |

原因（**已验证**）：本人在 Godot 4.7.2 下用探针测试 `shaped_text_get_line_breaks`。ARBITRARY 模式在任何字符间都可以断行，WJ/NBSP 对它无效。WORD 和 WORD_SMART 模式使用 ICU 断行，会遵守 WJ/NBSP，中文仍可在字间换行。所以必须同时改换行模式。

影响面（**推断，需复验**）：

- 帮助弹窗 H01–H14 的正文都改用 ICU 断行。中文仍按字换行，但 ICU 不在句号、逗号等标点之前断行（避头尾）。
- 因此各帮助页的折行位置可能与第二批不同。例如任务表列为不在本批的“H02 1920@150 孤立句号”可能随之消失，本人没有逐张核对。

### 3 C2-R9g14B2-RES-DETAIL-NOTE-SIZE

| 文件:行 | before | after |
|---|---|---|
| information_shell.gd:432→432 | rs_note 用 role `"muted"`（13*s） | 改用新 role `"note_body"` |
| information_shell.gd:588→589-590（`_skin`） | — | `"note_body"`：字号 `body_fs`（与 rs_effects 正文相同），颜色 `R3.C_MUTED` |

只有 rs_note 使用这个 role，其他 muted 文字（如 rd_reasons，13*s）不变。测试已断言这两点。

### 4 C2-R9g14B2-ACTIVATE-BTN-ICON-HALO / REPAIR-CONFIRM-COIN-BACKING

| 文件:行 | before | after |
|---|---|---|
| price_button.gd:15-18→15-22 | `coin_backing := Color("#172630")`，绘制直径等于 coin_size 的深色圆盘 | `coin_backing := Color(0.141,0.110,0.071,0.45)` 作为轻阴影色；新增 `COIN_ART_RATIO = 24/32`（SVG 中金币外缘是 r11+描边1，占 32 格的 24）和 `COIN_SHADOW_DY = 1/16` |
| price_button.gd:74-75→78-80 | `draw_circle(center, coin_size*0.5, coin_backing)` | 改为 `coin_shadow()`：阴影半径等于金币实际绘制半径（直径 0.75×coin_size，**不超过金币**），向下偏移 max(1px, coin_size/16) |
| price_button.gd:—→84-93 | — | 新增 `coin_shadow()`。禁用态时阴影 alpha 再乘 `COIN_DISABLED.a` |

- 图标本身仍用 `icon-coins`，不着色。禁用态的 `COIN_DISABLED (0.78,0.78,0.78,0.62)` 不变（已断言）。
- 选中面板的暗色“热修…”按钮仍为 TRANSPARENT（selection_panel.gd:505，未改），不画阴影。
- 适用范围：确认启用、确认热修、扩建确认等所有金色 PriceButton。
- 本人抽看了 FLOW-ACTIVATE 1920@150 day：按钮内只剩琥珀金币和底部的轻阴影，深色外圈已消失。这是工程自检，不是视觉验收。

### 5 C2-R9g14B2-DEV-DETAIL-PANEL-CONTENT（内部代号部分）

文件为 information_text.gd，`device()` 函数，用于设备“完整详情”卡。数据和计算没有改动。

| 文件:行 | before | after |
|---|---|---|
| :129→131 首行 | `#1 G1 风力发电机 · 等级 0 · F01 · C3 · 旋转0 · 实际占地1格` | `#1 风力发电机 · 等级 0 · F01 平原试验站 · 占地 1 格`（与页头“F01 平原试验站”写法一致；朝向省略） |
| :130→132 | `当前配置 t=10：…` | `当前额定：…` |
| :135→137 | `逐座实绩 t=9 · 在线 · 有效` | `逐座实绩 第 9 秒 · 在线 · 有效` |
| :141→143（散热设施） | `正交相邻发电机：[1]` | `相邻发电设备：#1` |
| :149→151（发电设备） | `当前几何相邻C：[2]；几何时点与旧经营秒实绩分列。` | `相邻散热设施：#2。`（没有相邻时显示“无”） |
| :150→152 | `预计t=%d完成` | `预计第 %d 秒完成` |
| :—→161-166 | — | 新增 `ids()`，把编号数组格式化为“#2、#5” |

详情卡的结构、按钮、“状态”行和“升级资格”值都没有改。

### 6 第二批第 4 项补证：RES-LOCKED

没有改代码。screenshots.json 列出了 RES-LOCKED 全部 12 张。供复验核对“研究 · 锁定”的 4 张（1280/1920 × 100/150 × day）是：

- `…/suite-r3r9g14b3/jobs/r3s4-shot-1280-day/screens/RES-LOCKED-1280x720-100-day.png`
- `…/r3s4-shot-1280-day/screens/RES-LOCKED-1280x720-150-day.png`
- `…/r3s4-shot-1920-day/screens/RES-LOCKED-1920x1080-100-day.png`
- `…/r3s4-shot-1920-day/screens/RES-LOCKED-1920x1080-150-day.png`

截图任务中的逐变体断言“RES-LOCKED page title = 研究 · 锁定”（`_r9g14_info_checks`）全部通过（r3s4-shot 0 failures）。

## 2. 测试与断言

### 旧断言变更（没有删除断言；只改为新期望）

| 文件:行（before→after） | 原断言 | 新断言 | 依据 |
|---|---|---|---|
| ui_r3_s1_runner.gd:2682→2690 | `BODIES[H02/H05].contains("等级")` | `contains("等⁠级")` | 第 2 项 |
| ui_r3_s1_runner.gd:2683→2691 | `BODIES["H05"].contains("等级 0→等级 1→等级 2")` | `contains("等⁠级 0→等⁠级 1→等⁠级 2")` | 第 2 项 |
| ui_r3_s1_runner.gd:2779→2786-2788 | `b.coin_backing.a > 0.0`（有深色圆盘）且金币在按钮内 | 阴影直径 ≤ 0.75×coin_size，alpha < 0.6，且金币在按钮内 | 第 4 项 |
| ft08_d1_runner.gd:370 | 详情含 `"#1 G1"` | 含 `"#1 风力发电机"` | 第 5 项。**该 runner 需要专用 job/oracle 参数，本批未运行** |
| ft08_pub_d_runner.gd:143、187 | `"逐座实绩 t=1"` / `"逐座实绩 t=0"` | `"逐座实绩 第 1 秒"` / `"逐座实绩 第 0 秒"` | 第 5 项。**该 runner 需要截图/oracle，不在 suite 中，本批未运行** |

### 新增断言（ui_r3_s1_runner.gd）

**`case_r9g14b3()`**（:2873 起）。spec 会调用它；也可以用 `--case=r9g14b3` 单独运行，`--case=r9g14` 会连同运行。共 68 checks：

- **第 1 项**：新档 DEV-EMPTY 中，正文是 MoneyLabel，原生文字透明。文字保留“（360 金币，”，绘制结果含“360”、不含“金币”。颜色为 C_MUTED。
- **第 2 项**：
  - 帮助正文的 autowrap 为 WORD_SMART，显示的 H05 含 `等⁠级 0`。
  - 对 H02/H05/H09，在字号 14/18/21、宽度 160–900（步长 5）下，用与 Label 相同的 TextServer 断行调用核对：“等级”和“等级 n”内部都没有断行。
  - 反向对照：旧的 ARBITRARY 模式加纯文本确实会断开（old_split > 0），证明这条检查有效。
- **第 3 项**：rs_note 字号等于 rs_effects 字号；rs_note 为 C_MUTED，rs_effects 为 C_TEXT；rd_reasons 仍是 13*s。
- **第 5 项**：G1 和 C1 的完整详情首行与“#id 名称 · 等级 n · F01 场地名 · 占地 N 格”完全一致。用 `_detail_internal()` 检查不含任何 kind 代号、本机格坐标、“旋转”、“t=”、“几何”、“相邻C”或“[”。相邻编号以 #id 显示。金额仍画成图标。维修行为“预计第 42 秒完成”。
- **第 4 项**：
  - FLOW-ACTIVATE 1280@100/150：阴影直径 ≤ 绘制金币直径；水平居中；下移在 0–2px 之间；alpha < 0.6；不再是 #172630。COIN_DISABLED 不变，禁用态阴影变淡。
  - FLOW-REPAIR 1280@150：“确认热修”按钮同样不带深色圆盘。
  - 选中面板的“热修”暗色按钮不画阴影。

**截图矩阵逐变体检查**：

- 新增 `_r9g14b3_shot_checks`（接入 flow_checks）：H02/H05 按每个变体的**实际正文宽度和字号**核对“等级 n”没有被拆开；FLOW-REPAIR/FLOW-ACTIVATE 确认按钮不带深色圆盘。
- 新增 `_r9g14b3_info_checks`（接入 `_r9g14_info_checks`）：DEV-EMPTY 金额图标；RES-DETAIL 灰字与正文同字号；DEV-DETAIL/DEV-ALERT 完整详情不含内部代号。
- r3s4 每个截图任务因此 +33 checks。

### 运行结果（已验证）

**headless 预跑**：在临时 runtime `/tmp/r9g14b3-scratch` 运行，使用隔离的 HOME。结果副本在 `O/headless-presuite/`。

| runner | checks | failures |
|---|---|---|
| ui_r3_s1 `--case=r9g14`（含 b2、b3） | 263 | 0 |
| ui_r3_s1 spec | 956 | 0 |
| ft10_h / ft08_details / ft10_t1b | 660 / 56 / 225 | 0 |
| ft10_12slot / ft10_layout_a1 / ft08_pages / ft08_sale / ft10_layout_spec | 3381 / 1026 / 52 / 319 / 461 | 0 |

**完整 suite**：

- 命令：`python3 docs/formal-art/ui_layout_run.py suite-r3r9g14b3 --suite --split-r3-shots --run-root docs/verification/evidence/ui-layout/r3s1`
- 目录：`P/docs/verification/evidence/ui-layout/r3s1/suite-r3r9g14b3/`，新建，没有覆盖旧证据。stdout 副本为 `O/suite-stdout.log`，末尾为 `FINAL True`、`exit 0`。
- final-integrity：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r9g14b3/final-integrity.json`
  - sha256 `99e91a6d9a88d8d7c122a1ee974007b0401dc55f37e16f1222e1339a0a1a3378`
  - 结果 **pass=true，source_unchanged=true**，head=6e997d46
  - `no_settings_files=false`，原因与前两批相同（隔离 editor_settings）
- source-manifest.json sha256 `12a80f956774a736c33ec21939ccf51eb12f5f045dffba109f59fda504d699e4`。
- 28 个子运行全部 exit 0、failures 0、无 SCRIPT ERROR，合计 **69,630 checks、0 failures**。
- 与第二批 suite-r3r9g14b2（69,430）相比：r3s1 888→956（+68）；r3s4-shot 四个任务各 +33（共 +132）。其余子运行计数完全相同，ft07ui 也是 20272。

| job | checks | job | checks |
|---|---|---|---|
| spec | 461 | r3s1 | 956 |
| a1 | 1026 | r3s1-shot-1280-day/night | 3578 / 3447 |
| art | 337 | r3s1-shot-1920-day/night | 3432 / 3297 |
| matrix | 3381 | r3s4-shot-1280-day/night | 5448 / 5448 |
| ft03ui | 206 | r3s4-shot-1920-day/night | 5504 / 5504 |
| ft07ui | 20272 | r3s5-zh | 1135 |
| help / settings / tutorial / notify | 660 / 143 / 225 / 137 | pages / details / sale / firstrun | 52 / 56 / 319 / 44 |
| matrix-shot / a1-shot / firstrun-shot | 3559 / 964 / 39 | import | exit 0 |

## 3. 新截图

- 受影响的 9 页，每页 1280/1920 × 100/125/150 × day/night 共 12 张，合计 **108 张**：DEV-EMPTY、H02、H05、RES-DETAIL、FLOW-ACTIVATE、FLOW-REPAIR、DEV-DETAIL、DEV-ALERT、RES-LOCKED。
- 清单为 `O/screenshots.json`，字段 page、window、scale、theme、path、sha256。sha256 由本人对文件重算。清单本身的 sha256 为 `aa0decfffbac54dcf52b4b97292fc58595aeeda14372a8b5f57560f72e7c490c`。
- day 与 night 同 hash 的有 10 对：DEV-EMPTY、H02、H05、RES-DETAIL、RES-LOCKED 各自的 1280@125/150。这与已知旧问题 C2-R9g14S-NIGHT-BYTE-IDENTICAL 同类，不是本批引入。
- 本人只抽看了以下几张，作为工程自检，**不是 A3 视觉验收**：
  - H05 1280@150 day：“等级 0→等级 1→等级 2”整词换到下一行，没有拆开。
  - FLOW-ACTIVATE 1920@150 day：按钮内金币已没有深色外圈。
  - DEV-EMPTY 1280@100 day：显示“（[图标] 360，1×1）”。
  - DEV-DETAIL 1920@100 day：完整详情为玩家语言。
  - RES-DETAIL 1280@100 day：灰字与正文同字号。

## 4. 需设计决定 / 观察

1. **设计图与实现的差异（需设计决定）**：FLOW-REPAIR 设计图中按钮内的金币明显小于正文图标，而且偏灰。任务表第 4 项要求“与正文图标外观一致”，所以本批保持正文尺寸，只去掉了圆盘。如果要按设计图缩小按钮内金币，需设计确认。
2. **帮助正文换行模式**：第 2 项需要 WORD_SMART，因此 H01–H14 的折行都按 ICU 规则重排（中文避头尾）。需要复验各帮助页 125/150 是否有新的折行问题。本人只看了 H05 1280@150。
3. **DEV-EMPTY 金额加粗（观察）**：金额数字“360”显示为加粗，这是 MoneyLabel 对数值的既有绘制方式。设计图中不加粗。第二批 g1 记录过同类问题（帮助正文数字/英文局部加粗），本批未改。
4. **完整详情的其余措辞（需设计决定，未改）**：
   - 卡片本身在设计图中不存在。
   - “升级资格”值、“状态”行、按钮组都属于任务表排除项。
   - 正文仍含技术性用语，如“逐座实绩 … 有效”、“mE”（储能行，ft08_details 断言该单位）、“资格 T1-01／T4-01”。这些不属于本批点名的内部代号，是否继续简化需设计决定。
5. **任务表外发现（未改）**：出售确认 `sale_summary`（information_text.gd:168）仍含 kind 代号、格坐标、“旋转%d”和“t=%d”，属于 FLOW-SELL 页，不在本批范围。
6. **任务明确排除的项目都没有改动**：FLOW-UPGRADE 按钮与措辞、DEV-EMPTY 筛选行、DEV-DETAIL 状态行/按钮组/升级资格、帮助弹窗结构、A-03 副标题字号、A-02 价格样式与千分位、OPS 历史按钮被截、OPS-ALERT 措辞、H02/H05 设计图仍写 L0、32 项几何、R9d8、COVER、600 字体、经济/content/存档/Session/Commands。
7. **未运行**：ft08_d1_runner、ft08_pub_d_runner（需要专用参数或截图 oracle，不在 suite 中）。两者的期望已按第 5 项更新，但没有实际运行。原生/固定包运行也没有做，所有原生门槛仍然保留。

## 5. GUI 窗口登记与释放

- 预检：完整 ps 993 行，Godot/Energy Factory matches=0（`O/gui-preflight-full-ps.txt`）。
- 登记：2026-11-08T18:00:47+0800，截止 19:00:47（≤60 分钟），已追加到 `R/tasks/GUI-RELAY-R9G6-A3-20261104.md` 末尾。
  - 登记前完整 ps 993 行，matches=0（`O/gui-window-start-full-ps.txt`）。
  - 说明：第一次采集时唯一的匹配是本人执行 ps 的 shell 自身（命令行中含“godot”字样）；重采时排除了自身 PID。第一次的登记写入因此被条件判断拦下，没有写入。
- 释放：2026-11-08T18:28:05+0800。suite 正常结束后完整 ps 847 行，matches=0（`O/gui-release-full-ps.txt`），已在 relay 追加释放记录。时间也记在 `O/gui-window.txt`。
- 没有终止任何进程。没有运行 baseline-import-r1，没有触碰 native-run-01、save 或 writer.lock，没有启动固定包原生窗口。headless 预跑都在 `/tmp/r9g14b3-scratch` 隔离 HOME 下进行。

## 6. 下一步

统筹核对产物 → 独立 Claude A3 静态复验（建议重点看 H01–H14 的换行变化和金色按钮的金币）→ 统筹限定终验。用户对当前 SHA 的批准、Windows 和原生等门槛全部保留。
