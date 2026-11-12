# R9g14 Claude 产品返修第四批：交付报告

- 任务：`R/tasks/UI-IMPL-R3-R9g14-CLAUDE-DEV-BATCH4.md`。依据：第三批 A3 复验 `R/research/2026-11-08-r9g14-batch3-a3-review/g1|g2|g3`（findings.json、summary.md），以及 `R/research/2026-10-30-ui-design-pack/pages-r3/<PAGE>/` 设计图。
- 执行者：Claude CLI，模型 claude-opus-5-5（启动参数 `--model opus`），session `0e322469-a75b-40a0-9dd2-903b530a26f7`。回执 `acceptance.json`，accepted_at 2026-11-08T22:35:14+0800，回执写在动代码之前。
- 状态：**review**。本人不自我验收，不宣称视觉通过。
- 仓库 `P = R/product/energy-factory-art-p2-r2`：
  - 基线：开工前核对为 `6e997d4601a3b5f594d0f4f91b723d253e8cf710`，分支 feature/ui-r9g14-batch3，与任务一致。
  - 新建分支 `feature/ui-r9g14-batch4`，**commit `57d43e6291624c0862fced9f66f108b4b435a73e`**，父提交为 6e997d46。
  - 没有 push、PR 或 merge。
- 只 `git add` 了本批 7 个文件：6 个 src，1 个 test。没有用 `git add -A` 或 `.`，没有执行 reset、checkout 覆盖、stash 或 clean。工作树原有的大量历史删除和未跟踪项原样保留。
  - 说明：第一次 `git add` 时 zsh 没有拆分文件列表变量，add 失败，随后的 commit 也没有执行（HEAD 仍是 6e997d46，暂存区为空，已核对）。之后逐个写出 7 个文件重新 add，再 commit。

标记说明：**已验证** = 本人运行或实测得到；**推断** = 本人解释，未单独验证；**需设计决定** = 交设计、PM 或统筹决定。行号中 before 指 6e997d46，after 指 57d43e62。

## 1. 逐项 before / after

### 1 C2-R9g14B3-DEV-EMPTY-AMOUNT-BOLD

**加粗来源（已验证）。** 不是 MoneyLabel 的绘制代码，也不是 theme 中的覆盖。

- 项目没有打包字体，`R3.bold()` 原样返回基础字体（r3_style.gd:212-213）。
- Godot 4.7.2 的内置默认字体是 **Open Sans SemiBold（字重 600）**。中文字形不在其中，会回退到系统常规字体（实测字面为 PingFang，字重 400）。
- 所以同一句话中，数字和拉丁字母是 600，中文是 400。DEV-EMPTY 的"360，1×1"由此显得加粗。
- 探针结果：`THEME ["PingFang HK/Regular/400/idx23", "Open Sans SemiBold/SemiBold/600/idx0"]`。
- 这个现象是全局的。普通 Label 中的 F01、Esc、2,000 等也一样。本批只改 MoneyLabel 的正文跟随模式，没有改全局字体（"600 字体"不在本批）。

**改动**

| 文件:行 | before | after |
|---|---|---|
| money_label.gd:—→11-19 | — | 新增 `body_text := false`（默认关闭），`BODY_FACES`（PingFang SC / Microsoft YaHei UI / Microsoft YaHei / Noto Sans CJK SC / Noto Sans SC / Source Han Sans SC），以及静态缓存 |
| money_label.gd:—→25-40 | — | 新增 `body_font(base)`：SystemFont，字重 400，`fallbacks=[主题字体]`。新增 `draw_font()`：仅在 follow_label 且 body_text 时返回正文字面，否则返回主题字体 |
| money_label.gd:41/45/81→68/72/108 | 富文本和 `display_width()` 都用 `get_theme_font("font")` | 都改为 `draw_font()`，绘制与测量使用同一字面；缓存键加入 body_text |
| information_shell.gd:245-246→245-247 | `_money_label(parent,text)` | `_money_label(parent,text,body:=true)`，设置 body_text |
| information_shell.gd:278→279 | `_money_label(h,"")`（值行） | `_money_label(h,"",false)`：值行保持主题字面 |
| selection_panel.gd:—→319、324 | — | 选中面板的 body 和 problems 设为 body_text=true；参数格数值 `stat_vals` 不变 |

**字面一致性（已验证）。** 正文字面实际解析为 "PingFang HK"，与主题中文回退报告的名称相同，但集合中的索引不同（idx0 与 idx23）。我比较了 33 个常用汉字（这是本场的设备页、热量、维修等），字形轮廓和字宽**完全一致（DIFF 0）**。拉丁字母和数字改由 PingFang 常规体绘制。

**逐处核对（全部 follow_label 的 MoneyLabel，`case_r9g14b4` 已逐个断言）**

| 位置 | role | 结果 |
|---|---|---|
| information_shell rd_sub / rd_reasons / rd_stats | small / muted / small | 改为常规正文字面 |
| event_text、operations_text（OperationsFlow）、catalog_detail | small | 改为常规正文字面 |
| dev_empty_body（DEV-EMPTY） | empty_body | 改为常规正文字面（本项主诉） |
| device_detail（DEV-DETAIL 完整详情） | small | 改为常规正文字面 |
| selection_panel body / problems | — | 改为常规正文字面 |
| `_row(...,money=true)` 的值行（cash_rows 等） | val | **不变**（主题字面），值行在设计中是加粗关键数值 |
| selection_panel stat_vals（A-03 设备参数 24 / 0 / 600） | — | **不变**；A-03 设计中这些值是加粗的 |
| alert_body（非 follow_label） | alert_body | 不变（`body_text` 只在跟随模式下生效） |

**A-02 / A-03 / DEV-DETAIL 副作用核对（已验证，用纯 Python 逐像素比较第三批与第四批截图）**

- A-02 1280@100/150 与第三批**逐字节相同**。A-03 1280@150、1920@100/150 也相同。
- A-03 1280@100 只有地图上约 26×26px 的一块不同（bbox 243,172–268,197，风机位置）。A-02 1920@100 也只有一块不同（590,337–616,364）。推断是风机动画相位不同。右侧面板裁剪后与第三批**完全一致**。
- DEV-DETAIL 1920@100 的差异只在完整详情卡区域（1146,684–1784,983），即本项的预期变化：卡内数字变为常规字重。

### 2 C2-R9g14B3-GOLD-BTN-COIN-LOW-CONTRAST

| 文件:行 | before | after |
|---|---|---|
| price_button.gd:18→22 | `coin_backing` alpha 0.45 | alpha 0.55（阴影略加深，仍 < 0.6） |
| price_button.gd:—→23、27-28 | — | `coin_outline := Color(0.180,0.122,0.047,0.85)`（深棕）；`COIN_OUTLINE_W = 1/16` |
| price_button.gd:—→87-89（`_draw`） | — | 在金币外侧画一圈细描边：`draw_arc`，抗锯齿，48 段 |
| price_button.gd:—→104-115 | — | 新增 `coin_ring()`：描边内径等于金币绘制半径（不压到金币），宽度为 `coin_size/16`（100% 时 1px，125% 时 1.125px，150% 时 1.25px）；外径 = 金币绘制半径 + 宽度。禁用态 alpha 乘 `COIN_DISABLED.a` |
| selection_panel.gd:—→508 | — | 暗色"热修…"按钮 `coin_outline = TRANSPARENT`（与 coin_backing 一样不画） |

- 外径约束（已验证，断言）：100% 时金币绘制直径 12px，描边外径 14px，正好是 +2px。其他缩放按 coin_size/16 等比例放大。阴影的最远点（半径 + 下移）也不超出这个范围。
- 没有恢复成深色圆盘：描边只在金币外缘。禁用态的金币仍使用 `COIN_DISABLED`（未改）。
- 截图像素实测（已验证，suite 截图逐变体断言）：金色底面亮度 0.725；描边带每个方向取最暗像素，中位数为 0.236（100%）和 0.217（150%）。亮度差约 0.49 ≥ 0.2，全部启用态变体通过。
- 本人只看了一张放大裁剪（FLOW-ACTIVATE 1280@100，工程自检）：金币外圈有清楚的深色细边。

### 3 C2-R9g14B3-H05-LEVEL-CHAIN-RAGGED

**原因核实（已验证）。** 审查推测"→ 两侧都不断、整串不可断"，**与实测不符**。

- 在 Godot ICU 断行下，H05 的断行机会是：`… | 升 | 级， | 等级_0→ | 等级_1→ | 等级_2  | 需 | …`。也就是说，第三批代码中"→"之后**本来就可以断行**。
- 行尾空白的真正原因是最小不可断单元"等级 0→"（约 4 个字宽，1920@100 时约 65px）放不进行尾剩余的约 55px。只要"等级 n"内部不能断，这种不超过一个单元宽度的参差就会存在。

**做法：帮助正文改为两端对齐。** 这是中文正文的常规排法。断行位置不变，行尾剩余宽度平均分配到该行的字间。

- 已验证：Godot 的 `shaped_text_fit_to_width` 对中文有效，每个字间约 +1.44px，"等级"内部不加间距。

| 文件:行 | before | after |
|---|---|---|
| help_panel.gd:—→175-180 | 正文左对齐 | `horizontal_alignment = FILL`；`justification_flags = WORD_BOUND \| KASHIDA \| SKIP_LAST_LINE`。去掉了默认标志中的 DO_NOT_SKIP_SINGLE_LINE，因此单行段落和每段末行都不拉伸 |
| help_panel.gd:38→39（H02 正文） | `行从 1 起。` | `行从 1 起。`（"从 1 起"内部不断） |
| help_panel.gd:—→36 | — | 注释：→ 后保持可断 |

- "→"之后的文本没有加入任何不可断字符，H05 正文本身没有改动。
- H05 1920@100（工程自检，非验收）：首行"…单独付费升级，"现在排满到右边；各段末行左对齐；第三段单行没有被拉伸。
- H02 150%：
  - 1920@150 末行由孤立的"起。"变为"从 1 起。"（4 个字），"从 1 起"内部不断。
  - 但上一行末尾留下了一个孤立的"行"字。
  - 而且该行提前断开后，两端对齐使字距明显变松（"同 场 移 动 和 旋 转…"）。**见第 4 节需设计决定第 2 条。**
- 影响面：H01–H14 所有帮助正文都改为两端对齐，非末行全部排满。只抽看了 H05 1920@100 和 H02 1920@150。

### 4 残余内部代号

| 文件:行 | before | after |
|---|---|---|
| information_shell.gd:1114→1115-1116（RES-LOCKED / RES-DETAIL 右卡解锁清单） | `"解锁 "+k+" "+名称`，即"解锁 G4 燃煤发电厂" | `"解锁 "+名称`，即"解锁 燃煤发电厂 / 解锁 散热器组 / 解锁 储能电池柜" |
| formal_main.gd:3340→3340-3341（热修确认正文） | `设备：#%d %s %s（等级 %d）`，即"#1 G1 风力发电机" | `设备：#%d %s（等级 %d）`，即"设备：#1 风力发电机（等级 0）" |
| formal_main.gd:3344→3345 | `当前温度 %s H；维修不降温；热修后暂停` | `当前温度 %s 热量；维修不降温；热修后暂停`（例："当前温度 120 热量；…"） |

- "启用资格 F02 河湾工厂（仍需支付启用费）"：场地代号与名称同时显示，与页头"F01 平原试验站"的写法一致，按任务表保留。RES-LOCKED 设计图中没有这份清单（右卡是等级科技的说明文字），无法直接对照，见第 4 节。
- 只改了玩家可见字符串。数据、计算和按钮都没有改。

### 5 禁用态补证

**事实（已验证，读源码）**：产品中没有任何状态会让"带金币的金色主按钮"处于禁用态。

- 热修确认在资金不足时**不禁用**：formal_main.gd:3318 每次重组都把 `ok_btn.disabled` 置为 false，资金不足由提交时报告。
- 启用确认在资金不足时不会打开（`field_enable_quote` 不通过时只显示消息）。
- 扩建确认禁用时按钮文字是"确认购买"，不带金币（expansion_dialog.gd:499-500）。
- 升级确认的按钮也不带金额。

因此按"不改业务规则"，新增**演示态**截图页 `FLOW-REPAIR-DISABLED`（ui_r3_s1_runner.gd:49-62 PAGES_S4、758-761、794-801）：

- 夹具在挂载前把余额设为 50 金币，热修费 120，正文显示"当前余额 [图标] 50，不足（还差 [图标] 70）"。
- 打开热修确认后，**由测试把按钮置为禁用**。fixture 字段写明"confirm button disabled (presentation)"。
- 截图前后都断言按钮仍为禁用。
- 断言内容：带金币和 120；`COIN_DISABLED == (0.78,0.78,0.78,0.62)`；描边和阴影的 alpha 都乘以 0.62；描边外径不超过金币直径 +2px，即没有深色圆盘。
- 截图像素：禁用底色亮度约 0.33，描边约 0.22，只做记录，不作对比度断言。
- 本页共 12 张截图（1280/1920 × 100/125/150 × day/night），列入 screenshots.json。**这是演示态，不是产品态**，见第 4 节第 3 条。

## 2. 测试与断言

### 旧断言变更

**没有删除或改写任何旧断言。** 第三批的旧断言在新代码下全部原样通过：

- 阴影 alpha < 0.6（新值 0.55）。
- 阴影直径 ≤ 0.75×coin_size。
- `等⁠级 0→等⁠级 1→等⁠级 2`。
- WORD_SMART。
- "解锁 " 开头。

本批只新增断言。

### 新增断言（tests/formal/ui_r3_s1_runner.gd）

**`case_r9g14b4()`（:3153 起）**：spec 会运行它，`--case=r9g14` 会连同运行，也可以用 `--case=r9g14b4` 单独运行。共 120 checks：

- **第 1 项**：
  - DEV-EMPTY 正文是 SystemFont，字重 ≤ 500，不是主题字体；富文本与 `display_width()` 使用同一字面。
  - 断言主题字面字重 ≥ 600（记录原因）。
  - 打开四个信息页并选中 G1 后，遍历全部 follow_label MoneyLabel：正文类（≥ 8 个，实测 10 个）全部为常规字面；值行和参数格（≥ 3 个）全部为主题字面；alert_body 不变。
- **第 2 项**：
  - FLOW-ACTIVATE 和 FLOW-REPAIR 在 100/125/150 下：描边外径 ≤ 金币绘制半径 + coin_size/16；描边内径 ≥ 金币半径；阴影的最远点也在这个范围内；描边颜色亮度 < 0.2；描边宽度 = coin_size/16。
  - 禁用态描边按 COIN_DISABLED.a 变淡；选中面板暗色按钮不画描边。
- **第 3 项**：
  - 正文为 FILL、SKIP_LAST_LINE、不含 DO_NOT_SKIP_SINGLE_LINE、WORD_SMART。
  - H05 每个"→"之后都有断行机会。
  - H02 含 `行从 1 起。`。
  - H02/H05/H09 在字号 14/16/18/21、宽度 300–890 下，"等级 n"和"从 1 起"都不被拆开，且每个需要对齐的首行都能排满到宽度（`shaped_text_fit_to_width`）。
- **第 4 项**：
  - T2-00、T1-01 的研究效果不含任何 kind 代号，并且包含"解锁 <名称>"。
  - 热修确认正文在 100/125/150 下不含 kind 代号，含"设备：#1 风力发电机（等级 0）"，匹配 `当前温度 [0-9.]+ 热量；`，不含" H；"。
- **第 5 项**：FLOW-REPAIR-DISABLED 为禁用态，带 120 和"不足（还差 70 金币）"；没有深色圆盘，描边已变淡。

**截图矩阵逐变体检查**

- `_r9g14b4_shot_checks`（:3067，接入 flow_checks）：
  - H02/H05 按**实际正文宽度和字号**断言：对齐方式；"从 1 起"、"等级 n"不被拆开；首行排满。
  - FLOW-ACTIVATE、FLOW-REPAIR、FLOW-REPAIR-DISABLED 断言描边几何。
  - FLOW-REPAIR 和 FLOW-REPAIR-DISABLED 断言正文没有代号、没有" H；"。
  - 禁用态页的各项断言。
  - A-03：参数格数值保持主题字面，面板正文为常规字面。
- `_r9g14b4_after_shot`（:3101，在 case_shots 保存截图后调用）：读取**保存的 PNG**，断言描边比金色底面暗（亮度差 ≥ 0.2）。禁用态页断言截图后按钮仍为禁用。
- `_r9g14b4_info_checks`（:3113，接入 `_r9g14_info_checks`）：DEV-EMPTY 和 DEV-DETAIL 的正文字面；RES-LOCKED 和 RES-DETAIL 研究效果没有代号，并含名称。

### 运行结果（已验证）

**headless 预跑**：在临时 runtime `/tmp/r9g14b4-rt` 运行，使用隔离 HOME，结果副本在 `O/headless-presuite/`。

| runner | checks | failures |
|---|---|---|
| ui_r3_s1 `--case=r9g14`（b1–b4） | 381 | 0 |
| ui_r3_s1 spec | 1074 | 0 |
| ui_r3_s1 `--case=r9g14b4`（改对齐标志后重跑） | 120 | 0 |
| ft10_h（改标志前 / 后） | 660 / 660 | 0 |
| ft08_details / ft10_t1b / ft10_12slot / ft10_layout_a1 | 56 / 225 / 3381 / 1026 | 0 |
| ft08_pages / ft08_sale / ft10_layout_spec / ft03_ui / ft10_art | 52 / 319 / 461 / 206 / 337 | 0 |

说明：预跑跑完后，我把帮助正文的 `justification_flags` 改为显式值（去掉 DO_NOT_SKIP_SINGLE_LINE），并重跑了 b4 和 ft10_h。之后的完整 suite 使用的是最终提交。

**非 headless 自检**：在 GUI 窗口内、临时 runtime 中运行，限定 7 页、1280/1920 × 100/150 × day，结果为 1198 checks、0 failures。副本在 `O/gui-selfcheck/`，没有写入 P 的证据目录。

**完整 suite**

- 命令：`python3 docs/formal-art/ui_layout_run.py suite-r3r9g14b4 --suite --split-r3-shots --run-root docs/verification/evidence/ui-layout/r3s1`
- 目录：`P/docs/verification/evidence/ui-layout/r3s1/suite-r3r9g14b4/`，新建，没有覆盖旧证据。stdout 副本为 `O/suite-stdout.log`，末尾 `FINAL True`、`exit 0`。
- final-integrity：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r9g14b4/final-integrity.json`
  - sha256 `2d49a42239829cadccc78b1709116a9b62ebd2ed80af6429b7d8008429e8c26d`
  - **pass=true，source_unchanged=true**，head=`57d43e6291624c0862fced9f66f108b4b435a73e`
  - `no_settings_files=false`，原因与前几批相同：唯一命中是隔离的 `editor_settings-4.7.tres`。
- source-manifest.json sha256 `9d8f694d9d1e686544c37e832274477a6d2f4a51f667e11b078b714ed5360ee4`。
- 28 个子运行全部 exit 0、failures 0、无 SCRIPT ERROR，合计 **70,545 checks、0 failures**。

| job | checks（Δ vs b3） | job | checks（Δ） |
|---|---|---|---|
| spec | 461 | r3s1 | 1074（+118） |
| a1 | 1026 | r3s1-shot-1280-day / night | 3584 / 3453（各 +6，A-03 检查） |
| art | 337 | r3s1-shot-1920-day / night | 3438 / 3303（各 +6） |
| matrix | 3381 | r3s4-shot-1280-day / night | 5636 / 5636（各 +188） |
| ft03ui | 206 | r3s4-shot-1920-day / night | 5690 / 5690（各 +186） |
| ft07ui | **20297（+25）** | r3s5-zh | 1135 |
| help / settings / tutorial / notify | 660 / 143 / 225 / 137 | pages / details / sale / firstrun | 52 / 56 / 319 / 44 |
| matrix-shot / a1-shot / firstrun-shot | 3559 / 964 / 39 | import | exit 0 |

- r3s4 的增量来自新页 FLOW-REPAIR-DISABLED（每个任务 3 张截图）和第四批的逐变体检查。
- **ft07ui 的 +25（已验证现象，原因为推断）**：我按检查名对比了第三批和第四批的 result.json。多出的全部是 `NAV-confirm-research-*` 键盘导航检查，多了 5 个实例，每个 5 项，全部通过；没有任何检查项被删除。本批没有改 ft07ui 或研究确认流程，推断是该导航用例的迭代次数在不同运行间有波动，没有进一步核实。

## 3. 新截图

- `O/screenshots.json`：132 行，字段 page、window、scale、theme、path、sha256，sha256 由本人对文件重算。清单本身的 sha256 为 `30251fc207e12862dd4a49c965b9fa5f2bc985e41116b17c5b051fa1fd9b4b23`。
- 覆盖 11 页，每页 1280/1920 × 100/125/150 × day/night 共 12 张：
  - 受影响页：DEV-EMPTY、FLOW-ACTIVATE、FLOW-REPAIR、H02、H05、RES-LOCKED、RES-DETAIL。
  - 新增场景：FLOW-REPAIR-DISABLED。
  - 第 1 项副作用抽查：DEV-DETAIL、A-02、A-03。A-02/A-03 位于 r3s1-shot 任务，其余位于 r3s4-shot。
- day 与 night 同 hash 的有 10 对：DEV-EMPTY、H02、H05、RES-LOCKED、RES-DETAIL 各自的 1280@125/150。与第三批完全相同，属已知旧问题 C2-R9g14S-NIGHT-BYTE-IDENTICAL，不是本批引入。
- 本人只抽看了下列几张，作为工程自检，**不是 A3 视觉验收**：
  - H05 1920@100（GUI 自检）
  - FLOW-REPAIR-DISABLED 1280@150（GUI 自检）
  - FLOW-ACTIVATE 1280@100 按钮放大裁剪（GUI 自检）
  - DEV-EMPTY 1280@100 正文裁剪（GUI 自检）
  - suite 中的 H02 1920@150、DEV-DETAIL 1920@100 完整详情卡裁剪、RES-LOCKED 1280@100 右卡裁剪

## 4. 需设计决定 / 观察

1. **全局拉丁字重（需设计决定）**：根因是 Godot 内置的 Open Sans SemiBold，本批只修了跟随模式的正文。以下位置的数字和英文仍是 600：
   - 普通 Label：页头"F01"、按钮"Esc"、筛选行"0–0 / 0 台"等。
   - 确认框正文：热修确认中的"120""10 秒"等，因为 confirm_dialog 的 info 不是 follow_label。
   - 研究右卡中的"F02"。
   - 帮助正文中的"T1-01"等。

   是否改为全局使用正文字面属于"600 字体"与全局字体决策，本批未改。
2. **帮助正文两端对齐的副作用（需设计决定）**：在提前断行的行上（例如 H02 1920@150 第三段第 1 行），字距会明显变松。H02 1920@150 现在是"…，行 / 从 1 起。"，孤立"起。"变成了孤立"行"加 4 字末行。如果不接受字距变松，替代做法有两种：只对 H05 对齐，或者接受最多约一个"等级 n→"宽度的行尾空白。H01–H14 其他页没有逐张核对。
3. **禁用态补证只能是演示态（需设计决定）**：产品中没有任何"带金币的金色主按钮禁用态"。热修确认在资金不足时是否应当禁用按钮，是业务规则问题，本批未改。
4. **"启用资格 F02 河湾工厂"**：保留了场地代号和名称。RES-LOCKED 设计图的右卡是等级科技说明，没有解锁清单（第三批 g2 已记为需设计决定），本批只去掉了 kind 代号。
5. **任务表外发现（未改）**：同一文件中，取消维修确认（FLOW-CANCEL-REPAIR）的正文仍有"取消 #%d %s"（kind 代号，formal_main.gd:3356），以及"保留当前温度 %s H"（:3358）。出售确认 `sale_summary` 的代号问题见第三批报告。
6. **PingFang 字面名称**：正文字面和主题中文回退都报告为 "PingFang HK"，但集合索引不同（idx0 与 idx23）。已用 33 个汉字验证轮廓一致，其他字没有逐个核对。Windows 和 Linux 上依次尝试 Microsoft YaHei / Noto / Source Han，**没有在这些平台上运行过**，Windows 验收门槛保留。
7. **流程说明**：
   - 本人的一个 headless 探针脚本在 `_init` 中出错后没有退出（无窗口，CPU 0.7%）。我用 TaskStop 停止了**本会话自己启动的这个后台任务**，没有动其他进程。此后的探针都加了 60 秒 alarm。
   - 另有两个 sleep 等待循环被我停止或超时，它们都不是 Godot 进程。
8. 任务明确排除的项都没有改动：FLOW-UPGRADE、DEV-EMPTY 筛选行、DEV-DETAIL 状态行/按钮组/升级资格/其余技术措辞、帮助弹窗结构、A-03/A-02 样式、OPS、32 项几何、R9d8、COVER、600 字体、经济/content/存档/Session/Commands。
9. 未运行：ft08_d1_runner、ft08_pub_d_runner（原因同第三批）。原生运行和固定包运行都没有做，所有原生门槛保留。

## 5. GUI 窗口登记与释放

- 预检：完整 ps 1004 行，Godot/Energy Factory matches=0（`O/gui-preflight-full-ps.txt`）。
- 登记：2026-11-08T23:00:10+0800，截止 2026-11-09T00:00:10+0800（≤60 分钟），已追加到 `R/tasks/GUI-RELAY-R9G6-A3-20261104.md` 末尾。登记前完整 ps 1003 行，matches=0（`O/gui-window-start-full-ps.txt`）。
- 窗口内运行了两项：
  - 临时 runtime 中的限定页非 headless 自检（exit 0）。
  - suite-r3r9g14b4：23:02:31 开始，23:29:53 结束，FINAL True。
- 释放：2026-11-08T23:30:06+0800。完整 ps 906 行，matches=0（`O/gui-release-full-ps.txt`），已在 relay 追加释放记录。时间也记在 `O/gui-window.txt`。
- 没有终止任何 Godot 或产品进程。没有运行 baseline-import-r1，没有触碰 native-run-01、save 或 writer.lock，没有启动固定包原生窗口。

## 6. 下一步

统筹核对产物 → 独立 Claude A3 静态复验 → 统筹限定终验。建议复验重点：

- H01–H14 两端对齐后的字距。
- 金色按钮金币描边在 100% 下的观感。
- DEV-DETAIL、OPS、REG 正文字重的变化。
- 禁用态演示页。

用户对当前 SHA 的批准、Windows 和原生等门槛全部保留。commit 为 57d43e62，无 PR。
