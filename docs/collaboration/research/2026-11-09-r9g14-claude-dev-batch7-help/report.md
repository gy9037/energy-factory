# R9g14 Claude 产品第七批（帮助页集中修 + 换字体后的换行与滚动区）：交付报告

- 任务：`R/tasks/UI-IMPL-R3-R9g14-CLAUDE-DEV-BATCH7-HELP.md`。问题来源（只读）：第五批 A3 g1/g2 summary.md + findings.json；第六批 A3 issues-index.json；设计图 `R/research/2026-10-30-ui-design-pack/pages-r3/<PAGE>/`（本人读了 H04、H10、H11、H12、H14 的 mockup.png，并用 `_authoring/data.json` 核对 H05/H10/H12/H14 设计原文）。
- 执行者：Claude CLI，模型 claude-opus-5-5，session `c4c215a1-a45b-43bd-b545-0e8c6ca90c29`（取自 O/session-requested.txt，会话内未独立核对）。回执 `acceptance.json`，accepted_at 2026-11-09T16:44:04+0800，写在动代码之前。
- 状态：**review**。本人不自我验收，不宣称视觉通过。
- 仓库 `P = R/product/energy-factory-art-p2-r2`：
  - 基线：开工前核对 HEAD `74df50d62698684740a24228083df0a1f861d6bb`，分支 feature/ui-r9g14-batch6-font，src/tests 无改动。
  - 新建分支 `feature/ui-r9g14-batch7-help`，commit：
    - `8b195c95583e651fcda7f4eca16dbc72a5b67016`（全部事项 + 测试）
    - `588075d71d6754ed38f8f5336e1ddd9dd245e621`（整行规则在滚动区显示/重排时重算——GUI 自检发现切页签后未重算；第一次完整 suite 在此 commit 上运行，FINAL False）
    - `4ba244b1a7c4df701c8339a8a307c1faf7f2a607`（整行规则回调改为绑定的静态 Callable：lambda 捕获已释放滚动区时引擎报 “Lambda capture … was freed”，被 error gate 判为未解释错误）
    - **`cb8dfb8a7b8401a964edf2ad0c54dc884b51cbe7`**（HEAD；RES-DETAIL 截图变体断言改为比较可见文字；第二次完整 suite suite-r3r9g14b7-r2 在此 commit 上运行，FINAL True）
  - 只逐个 `git add` 本批 11 个文件（§8）。没有 `git add -A`/`.`、reset、checkout 覆盖、stash、clean。工作树原有约 16.7 万个历史删除/未跟踪项原样保留。无 push、PR、merge。

标记：**已验证** = 本人运行或实测；**推断** = 本人解释，未单独验证；**需设计决定** = 交设计/PM/统筹。before 行号指 74df50d6，after 指 cb8dfb8a（HEAD）。

## 1. 逐项 before / after

### A1 玩家可见“RP”→“研究点”（已验证）

| 文件:行 | before | after |
|---|---|---|
| help_panel.gd:46 → 54 (H04) | 科研点（RP）/ 现有 RP / 扣 RP / 120 RP / （≥1 RP）/ 1 RP 时还差 119 RP | 科研点（研究点）/ 现有研究点 / 扣研究点 / 120 研究点 / （≥1 研究点）/ 有 1 研究点时还差 119 研究点 |
| help_panel.gd:53 → 61 (H11) | 金币和 RP 变化 | 金币和研究点变化 |

- 设计图写法是“现有 研究点 和缺额”（前后带空格，是设计稿替换 RP 的痕迹，推断）；产品按中文排版不加空格。H04 首句按设计保留“科研点（研究点）”。
- 全局扫描（已验证，suite 断言 case_r9g14b7）：src/formal 全部 GDScript 字符串字面量（去注释）中 `\bRP\b` 只剩 3 处，均不显示给玩家：formal_main.gd:966 节点名 `top_rp.name = "RP"`；model/flow.gd:227、model/tick.gd 的英文内部不变量消息。content JSON 无 RP。帮助页每个截图变体另断言可见文字（正文、标题、按钮、提示、tooltip）无 RP。

### A2 H11 第三段（已验证）

- help_panel.gd:53 → 61：末尾加 `\n首次指导尚未结束时，离线摘要先以非模态提示显示；可手动打开完整结果，引导卡保持可见。`（与 pages-r3/H11/mockup.png 及 data.json 原文逐字一致）。

### A3 帮助底栏（已验证几何；视觉待 A3）

| 文件:行 | before | after |
|---|---|---|
| help_panel.gd:198-203 → 217-224 | `anchors_box = HFlowContainer`（最小宽 = 最宽子项，2–3 个定位按钮竖向堆叠，返回/标记被拉高） | `HBoxContainer`，一行；`hb`（按钮行）成员化 |
| — → help_panel.gd:361-399 | — | `_fit_footer()`：按钮行最小宽 > 底栏内宽时，第 1 级去掉“定位：”前缀（完整文字放 tooltip）；仍放不下时第 2 级定位按钮均分剩余宽度并以省略号截断；`footer_row_width()` |
| help_panel.gd:253 → 283-286；463 → 537 | — | apply_r3 / _build_anchors 末尾调用 `_fit_footer()`；行间距随缩放 `10*s` |

- 处理方式与设计的关系（**需设计决定**）：设计图每页只有一个“定位相关入口”按钮，未画 2–3 个定位目标的页面。本批保留每个定位目标一个按钮（定位行为与既有测试不变），放在同一行；放不下时缩短文字、再省略。改为单个“定位相关入口”+菜单属于交互变更，未做。
- 实测（headless case_r9g14b7 + 截图矩阵逐变体）：1280@100/125/150、1920@100/150 下 H01–H14 底栏全部单行等高；1280@150 当前选中目录项全部可见；目录无半行被裁。各变体的 anchor_fit 级别记在 r3s1.json（`r9g14b7 … help footer`）。

### A4 H05“→”行首 / 行尾空白（已验证，按六个真实正文宽度测量）

- 断点：H05 去掉第五批 `​`（“→”前断点），`R3.cjk` 在“→”前加 WJ，箭头不再可能出现在行首（扫描 fs 14–21、宽 300–1100 断言）。
- 行尾空白：在 788/15、897/16、920/18、889/17、1041/20（1280/1920 × 100/125/150 的真实正文宽/字号）下，对 H01–H14 全部段落测量每个非末行的行尾空白，并要求 < 2 em、无行首标点/×/→、无单字末行。为满足这一点做了以下文案微调（help_panel.gd BODY_COPY，after 行 51–64）：

| 页 | before | after | 原因（实测） |
|---|---|---|---|
| H01 | 再由客户接入站 | 最后再由客户接入站 | “接入站”整词后首行空白 2.25–2.73 em |
| H02 | 格子坐标的列是 A–Z，之后是 AA–AJ，行从 1 起。 | 格子坐标的列是 A–Z 和 AA–AJ，行从 1 起。 | 150% 行尾 4.0/4.95 em（第五批 H02-150-TAIL-GAP） |
| H03 | 钱不够就跳过 | 钱不够时就跳过 | 1041/20 “救/助”拆开 |
| H04 | 科研不会让你少赚；只表示开始产点：1 研究点时 | 科研也不会让你少⁠赚；只表示已开始产点：有 1 研究点时 | 920/18 孤字“赚。”；897/16 行尾 3.56 em |
| H05 | 每座设备单独付费升级，…需要两次、…（向上取整）。 | 每座设备需单独付费升级，…需要升级两次、…，向上取整。 | 首行 2.0–2.27 em（第五批 H05-1280-150-FIRST-LINE-GAP）、920 孤字“整）。” |
| H09 | 不保存钱、等级 | 不保存金币、等级 | 897/16 行尾 2.06 em |
| H10 | 实际退款在成交时重新计算：该台实际建造价×10%×剩余寿命／寿命上限（向下取整） | 实际退款在成交时按该台实际建造价×10%×剩余寿命／寿命上限重新计算（向下取整） | “价×10%×”是 4.3 em 不可断单元，行尾 3.1–4.5 em（第五批 H10-150-TAIL-GAP） |
| H10 | 现金明细列出售电收入 | 现金明细分别列出售电收入 | 920/18 “出售、”行尾 2.11 em |
| H12 | （见 A5）首次新档从经营 06:00 开始 | 首次新档从经营时间 06:00 开始 | “06:00”单元前行尾 2.33–3.73 em |
| H13 | R 旋转，Enter 确认 | 按 R 旋转，Enter 确认 | 788/15 “Enter”前 2.0 em |
| H14 | 明确阅读确认…只表示“导览已阅”， | 明确的阅读确认…只表示导览已阅， | 引号+逗号使“已阅”，”成 3.6 em 单元 |

- 没有用两端对齐、缩字号、拉字距。结果：六个宽度 × 14 页，0 处 ≥2 em 行尾、0 处行首标点、0 处孤字、0 处保护词拆开（case_r9g14b7 与逐变体断言）。
- 局限（推断）：只对这六个真实宽度保证；窗口尺寸不同（非 1280/1920）时仍可能出现 2 em 级空白。

### A5 H12 / H03 / H10 / H11 / H14（已验证文字；其余需设计决定）

| 页 | before | after |
|---|---|---|
| H03 | 热量高于 100 H 为超温 | 热量高于 100 热量为超温（任务表写法；设计图该处为“100 热量 为超温”，未加空格） |
| H12 | …1440 经营秒；当前时段在运营页查看。/ 经营 06:00–18:00 为白天 / 不读取电脑时间 / 可在设置页手动选择白天、夜晚或自动。…本版本设置仅本次会话有效、不保存，持久化尚未接入。 | …1440 经营秒。/ 06:00–18:00 为白天 / 首次新档从经营时间 06:00 开始，不读取电脑凌晨来决定画面。/ 可在设置手动选择白天或夜晚。主题仅影响画面，不改变经营规则。本版本设置仅本次会话生效。 |

- H12 照设计原文，包括“不读取电脑凌晨来决定画面”（设计 data.json 原文；产品设置页 AUTO_NOTE 已用同一写法）。**需设计决定**：“电脑凌晨”读起来不通，疑为“电脑时间”；设计删掉了“自动”选项说明，但设置页仍有“自动”。
- 保留未改（**需设计决定**）：
  - H10 多出“需要先在地图或设备页选中一台设备，才能定位到它。”：H10 的“出售”定位目标需要设备上下文，无设备时该按钮不出现，这行解释为什么少一个定位入口；删除会让少按钮无说明。建议设计给出更贴切措辞。
  - H11 缺“定位相关入口”：契约 §6 H11 无定位目标，产品显示“保存状态在顶栏与故障条…”说明；加按钮需新增定位目标（超出本批）。
  - H14 多出“本地进度（已保存）：…”：来自存档的只读进度（ft10_h 测试覆盖的既有功能），设计未画；建议设计决定保留或移除。
  - H14“已知限制…持久化尚未接入”与设计原文一致，未改。

### B1 换字体后的拆词 / 数字与单位 / 行首标点（已验证测量）

通用机制（r3_style.gd:276-398 新增）：
- `R3.cjk(text)`（:299）：① CJK_WORDS（:289：接入站、导览、已阅、倒计时、经营时间、研究点、科研点、只能、出售、确认、当前、售电、寿命、显示、热量）字间加 U+2060 WJ；② 数字与 CJK_UNITS（秒、小时、格、台、段、次、金币、研究点、热量、经营、寿命…）之间的空格换 NBSP，直接相连加 WJ；③“×”“→”前加 WJ（前面是空格则换 NBSP）；④ 区间“A–Z / F01–F06 / 06:00–18:00”的连接号后加 WJ。幂等；WJ 零宽、NBSP 即空格，不改变可见字符。`R3.plain()` 去掉这些连接符供比较。
- `R3.cjk_wrap(label)`（:318）：改为 AUTOWRAP_WORD_SMART（ICU UAX#14：行首禁“，。；：、）”等、拉丁词和数字不拆）。探针 `probe/break_probe.gd` 实测：ARBITRARY 模式会把“，”“。”“110”“Enter”拆到行首/行内，WORD_SMART 不会；ICU 无中文词典，CJK 字间仍可任意断，故需词表。
- 适用范围：只用于下表标签与帮助正文；不用于两端对齐文本、单行标签、地图绘制。词表刻意保持短（每个连接都会变成更大的不可断单元）。

| 问题（issues-index） | 文件:行 before → after | 修法 |
|---|---|---|
| H01 客户接/入站、H04 倒计/时 与 119/RP、H08 只/能、H10 出/售 与 ×10%× 行首、H13 确/认、H14 导览已/阅、12SLOT-help | help_panel.gd 显示 BODIES[h] → BODIES 为 `static var`（:65）= `R3.cjk(BODY_COPY[h])` | 词表 + 数字单位 + ×/→ |
| T-07 当前/售电 | overview_panel.gd:158、466 | cjk_wrap + cjk |
| STATE-BANKRUPT 行首“；” | overview_panel.gd:97、479 | cjk_wrap（ICU 禁“；”行首）+ cjk |
| 12SLOT-settings / SET-DAY / SET-NIGHT 经营时/间、行首“。”“）。” | settings_panel.gd:180-181（_wrap 全部改 WORD_SMART）、250-252（status cjk） | |
| 12SLOT-draft “Ente/r” | layout_dialog.gd:446（DraftInfo WORD_SMART）、1058（cjk） | |
| FLOW-REPAIR / FLOW-CANCEL-REPAIR 秒寿/命、10/秒 | selection_panel.gd:552、559、649（warn 已是 WORD_SMART；文字 cjk） | |
| RES-DETAIL 倒/计时、RES-LOCKED 显/示 | information_shell.gd:432-433（rs_effects / rs_note cjk_wrap）、1124-1125（cjk） | |
| REG-LOCKED 11/0、孤立“。”；REG-DETAIL 行首“。” | information_shell.gd:364、377（rd_terrain / rd_ops cjk_wrap）、990、1018、1034（cjk） | |

- 断言：上表各处原文经 cjk 后在 12/14/16/18/21 px × 9–40 em 全部宽度下无保护词/数字单位拆开、无行首标点（对照组：不加连接时 T-07 文本确实会拆“当前/售电”）；挂载后这些标签 autowrap = WORD_SMART；截图矩阵逐变体对屏上这些标签按真实宽度与字号再测一次。
- 未处理：issues-index 中 12SLOT-locate“首行上半被标题栏裁去”、LAY-01 中栏回退短文案不在任务表，未改。

### B2 滚动区首屏整行（已验证几何）

- r3_style.gd:328-398 `R3.whole_lines(sc)`（:333） / `whole_line_boxes` / `whole_lines_fit`：给 ScrollContainer 自身的 `panel` 样式加底部内边距 = 视口中最后一整行以下的剩余高度，使首屏（滚动 0）末行完整或不显示；不改字号、不改内容，仍可滚到底。在滚动区尺寸变化、显示（切页签）、重排（sort_children）时以绑定的静态 Callable 延迟重算（588075d7 / 4ba244b1 两次修正：最初只挂 resized，草稿差额页签切换后未重算；lambda 捕获被释放的滚动区时引擎报错）。
- 接入：layout_dialog.gd:242（差额表：12SLOT-draft、draft-selected、LAY-04）；selection_panel.gd:159（右栏详情：FLOW-CANCEL-REPAIR “✓ 正常”）；help_panel.gd:176（目录：12SLOT-help）。
- 12SLOT-help 1280@150 目录顶部半行：A3 底栏单行后目录不再需要滚动（逐变体断言“无目录行被视口切开”“当前项可见”）。

### B3 LAY-01 悬浮标签右内距（已验证尺寸）

- field_view.gd:1518-1519 → 1518-1524：`_tag_size` 对末字为拉丁/数字/“×”的标签宽度 +2 px（文字仍距左 4 px）。原因（探针 `probe/tag_probe.gd` + 截图放大）：思源的数字几乎无右侧边距，CJK 字约 1 px，所以“1×1”末字贴边。断言：“风机底座 · 1×1”宽 = 文字 + 10，“风力发电机 · 正常”= 文字 + 8。

### C1 600 角色（已验证运行时字面；无产品改动）

- 实测（case_r9g14b7，1280@100/125/150、1920@100/150）：经营概况 3 个数值（overview_panel.gd:293 `summary_rows` 的 `R3.bold`）在 100% 也已是 Medium（set_skin 对所有缩放都设置），所以产品无需改动；新增断言锁定。R9d8-B10-R04 指出的 100%/125-150 不一致在设计稿一侧（推断）。
- **需设计决定**：任务写“钱包金额、游戏名保持 Regular”。实测顶栏金币 `top_coins` 自第六批起为 Medium（formal_main.gd:676，第六批断言“coins (600 role) = Medium”），游戏名 top_title 字面见 r3s1.json 记录。本批未改顶栏金币，请确认“钱包金额”是否指顶栏金币；若是需改为 Regular，则与第六批已批准断言冲突。

## 2. 测试与断言

### 旧断言变更（逐条；没有删除断言）

| 文件:行（after） | 旧期望 | 新期望 | 原因 |
|---|---|---|---|
| ui_r3_s1_runner.gd:2731 | H05 含 `等级 0​→等级 1​→` | 含 `等级 0⁠→等级 1⁠→` | A4 箭头不得行首 |
| ui_r3_s1_runner.gd:3241-3245 | 首行永不止于整个“等级 n→”单元之前 | 首行永不止于孤立“→”之前（“等级 n→”现为一个单元） | 同上 |
| ui_r3_s1_runner.gd:3449 | H05 每个“→”前后都可断 [true,true] | 前不可断、后可断 [false,true] | 同上 |
| ui_r3_s1_runner.gd:319 | income_message.text 以“已记录 10 秒 · 售电 ”开头 | 对 R3.plain(text) 判断 | 标签带 cjk 连接符 |
| ui_r3_s1_runner.gd:2740-2741、2748 | rs_effects / rs_note 文字逐字相等 | 对 R3.plain 逐字相等 | 同上 |
| ui_r3_s1_runner.gd:2693（截图变体 RES-DETAIL） | [rs_effects.text, rs_note.text] = [LEVEL_TECH_TEXT, LEVEL_TECH_NOTE] | 对 R3.plain 相等 | 同上（第一次 suite 发现） |
| ft10_h_runner.gd:284-291 | 事实 “100 H”“120 RP”“119 RP”、H12“尚未接入”；在 body.text 中找 | “100 热量”“120 研究点”“119 研究点”、H12“仅本次会话生效”；在 R3.plain(body.text) 中找 | A1/A5 文案；连接符 |
| ft10_h_runner.gd:296、298-299、760 | H14 进度行、已知限制行在 body.text 逐字 | 在 R3.plain 中逐字；已知限制行改为“明确的阅读确认…只表示导览已阅，” | A4 文案；连接符 |
| ft10_s_runner.gd:505-510 | H12 含“设置页”“持久化尚未接入”“06:00–18:00” | 含“可在设置手动选择白天或夜晚”“仅本次会话生效”、不含“持久化尚未接入”、含“06:00–18:00” | A5 设计文案 |

### 新增断言

- `case_r9g14b7`（ui_r3_s1_runner.gd:3821 起；入口 spec、`--case=r9g14`、`--case=r9g14b7`）：A1 帮助与全源码 RP 扫描；A2 H11 第三段；A5 H03/H12；A4/B1 帮助六宽度（行尾 <2 em、行首、孤字、保护词）与 H05 箭头扫描；cjk 规则单元测试与幂等；B1 各上报文本宽度扫描及对照组；B1 标签 autowrap；B2 整行规则合成对照（规则前切行、规则后不切、仍可滚到底）与接入；B3 标签宽度；A3/C1 五种窗口×缩放下 H01–H14 底栏单行等高、当前目录项可见、经营概况数值 Medium。
- `_r9g14b7_shot_checks`（:3780，接入 flow_checks）：截图矩阵每个变体——帮助底栏单行等高且在底栏内、无可见 RP、当前目录项可见、目录无被切行、正文按真实宽度/字号无拆词/行首标点/≥2 em 行尾/孤字；屏上 B1 标签 WORD_SMART 且不拆；屏上每个整行规则滚动区首屏末行完整。

### 运行结果

**headless 预跑（已验证；8b195c95 内容，/tmp/r9g14b7-rt；结果副本 `O/headless-presuite/`）**：r3s1 1330/0、r9g14 637/0（含 b7 89 项）、a1 1026/0、matrix 3381/0、spec 461/0、art 337/0、ft03ui 206/0、ft07ui 20272/0、help 660/0、settings 143/0、tutorial 225/0、notify 137/0、pages 52/0、details 56/0、sale 319/0、firstrun 44/0。（首轮 r3s1 有 4 条、r9g14 3 条为“标签带连接符后逐字比较”，即上表旧断言 319/2740/2741/2748，改后重跑 0。）

**非 headless 自检（/tmp/r9g14b7-gui，未写 P；结果副本 `O/gui-selfcheck/`）**：q1（H01–H05、H09–H14、LAY-01、LAY-04、FLOW-CANCEL-REPAIR、FLOW-REPAIR × 2 窗 × 3 档 × day）4894/2——LAY-01/LAY-04 1280@100 差额表末行被切 → 588075d7 修复；q4（LAY-01、LAY-04、FLOW-CANCEL-REPAIR、H13、H14）1646/0。

**完整 suite**：
- 第一次：`suite-r3r9g14b7`（17:19:51–17:41:52，commit 588075d7）**FINAL False**：a1 / ft03ui / details 的 error gate 各有 1–3 条 “ERROR: Lambda capture at index 0 was freed”（本批整行规则的 lambda，测试结束释放界面时触发，checks 本身 0 失败）；r3s4-shot 四个子运行各 3 条 RES-DETAIL 文字逐字比较（标签带连接符）。目录原样保留：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r9g14b7/`，final-integrity sha256 `0ed661737df8b88761bdc41541be6db061ee60041ecc17fa31a3f30406c7e0b8`；stdout 副本 `O/suite-stdout.log`。教训：headless 预跑时本人只看了 checks/failures，没看 stderr；修复后第二次 headless 预跑（`O/headless-presuite2/`，4ba244b1 内容）16 个 runner 全部 0 失败、stderr 无 ERROR 行。
- 修复后：`python3 docs/formal-art/ui_layout_run.py suite-r3r9g14b7-r2 --suite --split-r3-shots --run-root docs/verification/evidence/ui-layout/r3s1`（17:42:34–18:04:09，commit cb8dfb8a）。名称与任务指定不同，原因是 runner 拒绝覆盖已有目录且旧证据不得覆盖。stdout 副本 `O/suite-r2-stdout.log`，末尾 `FINAL True`、`exit=0`。
- final-integrity：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r9g14b7-r2/final-integrity.json`
  - sha256 `81a554d8c8d1db01ea76793ab8bc560c4e831c659a0ae06ddb2a6451d6ed14ca`
  - **pass=true，source_unchanged=true**，head=`cb8dfb8a7b8401a964edf2ad0c54dc884b51cbe7`
  - `no_settings_files=false`，原因同前几批：隔离的 editor_settings。
- source-manifest.json sha256 `1f8e518b07a17c70b8e48323dd60113c6eb470dfba32596768e8afba9acca5b9`。
- 28 个子运行全部 exit 0、failures 0、error gate pass（import 只有基线已有 2 条 formal_main.tscn 已知错误），合计 **74,936 checks、0 failures**（第六批 72,315）。

| job | checks | job | checks |
|---|---|---|---|
| spec | 461 | r3s1 | 1330（+87，case_r9g14b7 等） |
| a1 / a1-shot | 1026 / 964 | r3s1-shot-1280-day / night | 3845 / 3690 |
| art | 337 | r3s1-shot-1920-day / night | 3711 / 3546 |
| matrix / matrix-shot | 3381 / 3559 | r3s4-shot-1280-day / night | 6410 / 6410 |
| ft03ui | 206 | r3s4-shot-1920-day / night | 6464 / 6464 |
| ft07ui | 20322（实例数在运行间波动，见前批） | r3s5-zh | 1135 |
| help / settings / tutorial / notify | 660 / 143 / 225 / 137 | pages / details / sale / firstrun / firstrun-shot | 52 / 56 / 319 / 44 / 39 |


## 3. 截图

- `O/screenshots.json`：**1147 行**，即 suite-r3r9g14b7-r2 全部 PNG（不限受影响页），字段 job、page、window、scale、theme、path、sha256（本人对文件重算，脚本 `O/scripts/shots_json.py`，0 行无法解析）。清单 sha256 `7b6fd729179551d43a42b0e08a333ae689cc0e956261ed3900a0d7b6dcdc9a69`。r3s4-shot 540、r3s1-shot 414、matrix-shot 88、r3s5-zh 75、a1-shot 24、firstrun-shot 6；非 R3 命名归一规则同第六批。
- day 与 night 同 hash 52 对（与第六批相同，已知 C2-R9g14S-NIGHT-BYTE-IDENTICAL）。
- 本人只看了第一次 suite 的 H09 1280@150 day 一张全图（底栏一行 5 个等高按钮、目录 H01–H14 全部可见），以及 LAY-01 旧图的标签裁剪。所见同时有“不保 / 存金币”这类词表外的普通断行。这是工程自检，**不是 A3 视觉验收**。

## 4. 需设计决定（汇总）

1. 帮助底栏多定位目标的形式：现为一行多个定位按钮（必要时去前缀/省略）；设计只画了单个“定位相关入口”。
2. H12 设计原文“不读取电脑凌晨来决定画面”疑为笔误；设计删去“自动”说明。
3. H10 选中设备提示行、H11 缺定位入口、H14 本地进度行：保留，理由见 A5。
4. A4 为消除行尾空白做的 11 处文案微调（§1 A4 表）偏离设计原文，请设计确认或给出替代写法。
5. C1“钱包金额保持 Regular”与产品顶栏金币 Medium（第六批）不一致，见 C1。
6. H04 首句“科研点（研究点）”照设计；两个名词并列是否保留。

## 5. GUI 窗口登记与释放

- 预检/登记：完整 ps 913 行，Godot/Energy Factory matches=0（`gui-window-start-full-ps.txt`）；登记 **2026-11-09T17:16:35+0800**，截止 18:16:35（上一条为第六批 11:59:31 释放）。窗口内两次补充说明（17:20:00 改用 588075d7；17:42:29 改名重跑 -r2）。
- 窗口内：/tmp 自检 q1–q4、suite-r3r9g14b7（失败，保留）、suite-r3r9g14b7-r2（通过）。
- **释放 2026-11-09T18:04:27+0800**（完整 ps 930 行，matches=0；唯一命中为本人执行 ps 的 shell 命令行本身，`gui-release-full-ps.txt`）。登记、补充、释放都追加在 `R/tasks/GUI-RELAY-R9G6-A3-20261104.md` 末尾；时间也记在 `O/gui-window.txt`。
- 没有终止任何进程（包括本人的）；没有运行 baseline-import-r1，没有触碰 native-run-01、save、writer.lock，没有启动固定包原生窗口。

## 6. /tmp 使用

- 本批新建：/tmp/r9g14b7-rt、/tmp/r9g14b7-rt.home、/tmp/r9g14b7-rt.import.log（隔离运行时）、/tmp/r9g14b7-out、/tmp/r9g14b7-pre1、/tmp/r9g14b7-pre2（headless 结果）、/tmp/r9g14b7-pre2.log、/tmp/r9g14b7-suite2-*、/tmp/r9g14b7-gui（非 headless 自检）、/tmp/r9g14b7-crop（截图裁剪）、/tmp/r9g14b7-c1.py、-c2.py、-c3.py（文案候选）、/tmp/r9g14b7-suite-start、-suite-end、-suite-stdout.log。结果副本已复制到 O（headless-presuite/、headless-presuite2/、gui-selfcheck/q1–q4 的 result/stdout/stderr、suite-*-start/end、scripts/c1–c3.py）后，以上本人新建的 /tmp 路径已全部删除（18:0x，`ls -d /tmp/r9g14b7*` 无结果）。截图自检的 PNG 未保留。
- 未触碰他人的 /tmp 目录（r9g14b2–b6 等）。

## 7. 产物与下一步

- O = `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-11-09-r9g14-claude-dev-batch7-help/`：acceptance.json、report.md、screenshots.json、done.json、suite-stdout.log、suite-r2-stdout.log、headless-presuite/、headless-presuite2/、probe/（break_probe、help_lines、cand、static_probe、wl_probe、tag_probe）、scripts/（gd/hl/gui/mkrt/sync/presuite/cand/shots_json）、gui-*-full-ps.txt、gui-window.txt。
- 分支 feature/ui-r9g14-batch7-help：8b195c95 → 588075d7 → 4ba244b1 → cb8dfb8a（HEAD），无 PR / push / merge。
- 下一步：统筹核产物 → 独立 Claude A3 复验（每组 ≤3 页）→ 统筹限定终验。用户对当前 SHA 的批准、Windows 实机等门槛全部保留。

## 8. 本批文件（逐个 git add）

src/formal/ui/{r3_style,help_panel,field_view,information_shell,layout_dialog,overview_panel,selection_panel,settings_panel}.gd；tests/formal/{ui_r3_s1_runner,ft10_h_runner,ft10_s_runner}.gd。未改经济、content、存档、Session、Commands。
