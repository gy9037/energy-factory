# R9g14 Claude 产品第八批（滚动区首屏整行 + 中文断行按常规标准重做）：交付报告

- 任务：`R/tasks/UI-IMPL-R3-R9g14-CLAUDE-DEV-BATCH8-WRAP.md`；标准：`R/decisions/2026-11-08-r9g14-followups-offscreen-render.md` §12（§12.2 断行标准）。问题来源（只读）：第七批报告、第七批 A3 复验 g01–g22 / s01–s03 findings.json、统筹终验 `R/logs/coordinator-r9g14-batch7-a3-final-20261109.json`。
- 执行者：Claude CLI，模型 claude-opus-5-5，session `73926bb2-2682-43c2-b520-c2804324dde1`（取自 O/session-requested.txt）。回执 `acceptance.json`，accepted_at 2026-11-09T21:07:22+08:00，写在动代码之前。
- 状态：**review**。本人不自我验收，不宣称视觉通过。
- 仓库 `P = R/product/energy-factory-art-p2-r2`：
  - 基线：开工前核对 HEAD `cb8dfb8a7b8401a964edf2ad0c54dc884b51cbe7`，分支 feature/ui-r9g14-batch7-help，`git status --untracked-files=no -- src tests` 为空。
  - 新建分支 `feature/ui-r9g14-batch8-wrap`，commit：
    - `4e5b61f771ffad92f5036a37149534f0787fb2a9`（W1/W2/W3/B2/B2b + 测试）
    - `55d30ed375e3f7487b1d6857b6931cc05460d418`（B2：供电路径节点小卡作为整行单位——GUI 自检发现 FLOW-CANCEL-REPAIR 1920@150 第二排节点卡被切开；第一次完整 suite 在此 commit 上运行，FINAL False）
    - **`62537c908c4c00e57a8f8ede9c49d34880c18b10`**（HEAD；仅测试：G4 阈值断言接受新文案“热量超过 100”；像素检查跳过被另一全窗层盖住的边缘；第二次完整 suite 在此 commit 上运行，见 §3）
  - 只逐个 `git add` 本批 11 个文件（§9）。没有 `git add -A`/`.`、reset、checkout 覆盖、stash、clean；工作树原有约 16.7 万个历史删除项原样保留。无 push、PR、merge。

标记：**已验证** = 本人运行或实测；**推断** = 本人解释，未单独验证；**需设计决定** = 交设计/PM/统筹。before 行号指 cb8dfb8a，after 指 62537c90（HEAD）。

## 1. B2 根因（先探针后修改；已验证）

**现象**：第七批 `R3.whole_lines` 已接入，断言通过，截图仍半行（LAY-04 1280@100、12SLOT-draft、FLOW-CANCEL-REPAIR 1920@150 等）。

**探针**（`probe/b2_geom_probe.gd`，headless，/tmp 运行时，按截图任务同样的 stage_page 摆好状态；结果 `probe-results/probe1/out.json`）：在截图时刻对每个整行滚动区导出控件矩形、panel 外边距、内容中每行文字的全局 y、以及压在其上的非后代控件。四个变体（LAY-04 1280@100 / 1920@150、FLOW-CANCEL-REPAIR 1920@150 / 1280@100）结果一致：

| 变体 | ScrollContainer 矩形底 | 第七批 panel 底边距 | panel 内容区底 | 落在边距带内的行 |
|---|---|---|---|---|
| LAY-04 1280@100 | 580 | 9 | 571 | [571, 591] |
| LAY-04 1920@150 | 940 | 23 | 917 | [917, 947] |
| FLOW-CANCEL-REPAIR 1920@150 | 914 | 17 | 897 | [897, 919]（“✓ 正常”） |
| FLOW-CANCEL-REPAIR 1280@100 | 588 | 8 | 580 | [580, 603]（“供电路径”标题） |

- 压在滚动区上的兄弟控件：无（列出的“重叠”只是左侧建造列表在其自身裁剪区内的卡片、或 1280@100 的整窗确认弹窗），**任务表的推断“按钮行压在滚动视口上”不成立**。
- **根因**：第七批把多余高度做成 ScrollContainer 自身 `panel` 样式的底部内边距。Godot 4.7 的 ScrollContainer 按**控件整矩形**裁剪内容，不按 panel 内容区裁剪；内边距只缩短了滚动页长，被切的那一行仍画在边距带里，在控件底边被切成半行（截图中正好露上半）。
- **断言为何通过**：第七批 `_b7_cut_lines` 把视口底算成 `size − panel 边距`，即正好是被切行的顶，所以“无被切行”。断言测的是正确的节点、正确的时刻，但用错了“可见区域”的定义。
- 像素佐证（`b2-before-ink.json`，第七批 PNG）：在第七批控件底边内侧一像素行上，相邻像素亮度跳变 >51/255 的次数，LAY-01/LAY-04 1280@100 = 71、1920@125 = 118、1920@150 = 92，FLOW-CANCEL-REPAIR 1280@100 = 15、1920@150 = 12（有文字被边缘切过）。

## 2. 逐项 before / after

### B2 滚动区首屏末行（已验证几何 + 截图像素）

| 文件:行 | before | after |
|---|---|---|
| r3_style.gd:328-397 → 346-492 | `whole_lines` 给 ScrollContainer 的 panel 加底边距；`whole_line_boxes` 按标签顶 + 上边距排行 | `whole_lines`（:358）把滚动区放进一个 MarginContainer（“clip”，继承原名称与尺寸标志，TabContainer 页签名“差额”不变），`whole_lines_fit`（:439）用 clip 的底边距把 **ScrollContainer 自身矩形（真实裁剪边）** 收到最后一整行的行底；panel 底边距只用来让滚动到底时首行从整行开始（12SLOT-locate）；`whole_line_boxes`（:394）按标签垂直对齐放行，小叶卡（无嵌套面板、≤2 行文字的 PanelContainer，即供电路径节点卡，`_leaf_chip` :427）整体作为一个单位 |
| 接入点（不变）| layout_dialog.gd:242（差额表）、selection_panel.gd:159（右栏详情：FLOW-CANCEL-REPAIR、ZH-AGG、ZH-G1BADGE-SELECTED-R0、DEV-* 等同一滚动区）、help_panel.gd:176（目录） | 同；新增 tutorial_panel.gd:121-123（教程复看，B2b） |

- 修后探针（`probe-results/probe3/out.json`，LAY-01/LAY-04/FLOW-CANCEL-REPAIR × 六种窗口×缩放）：ScrollContainer 矩形底正好落在下一行的行顶（LAY-04 1280@100：底 571 = 下一行顶 571；1920@150 FLOW-CANCEL-REPAIR：底 897 = “✓ 正常”行顶），被切行 0。
- 未缩字号、未改内容；仍可滚到底（合成用例断言）。末行被整行隐藏后，滚动区下方留一条空白（≤ 一行高）。1280@150 差额表 64 px 只容一整行 32 px，可见文字区 35 px、空白 29 px（**需设计决定**，见 §6）。

### B2b 12SLOT-locate 教程浮窗（已验证几何）

- 首行被“教程”标题裁去的原因（探针 `probe/b2b_tour_probe.gd`，`probe-results/probe2`）：locate 截图是复看滚动到底的状态；滚动到底时视口上沿落在行中间（1280@150 行 [58,90] 对视口顶 68；1920@150 行 [199,231] 对 216）——同一滚动区在滚动 0 时底边也切行（1280/1920@100 的 TUT 按钮行、@150 的一行）。与标题栏无关，是滚动区边缘。
- 修法：tutorial_panel.gd:121-123 接入同一整行规则（底边由 clip 边距、到底时首行由 panel 边距对齐）。修后（`probe-results/probe4`）六种窗口×缩放在滚动 0 与滚动到底两个状态均无被切行。
- g03-007 右缘压住右栏：浮窗原本按整窗居中（1920@150 盒子 395–1523.75，右栏左缘 1490，压 34 px）。修法 tutorial_panel.gd:78-82、213-228 + formal_main.gd:1606-1607：宿主把左侧导航栏与右栏传给浮窗；浮窗宽度放得进二者之间时，在二者之间居中，否则仍整窗居中。结果：1920@150 → 227–1355.75（离右栏 134 px）；1280@100（860 宽放得进 64–950）→ 77–937，也不再压右栏；1280@125/150 放不下，仍整窗居中盖住右栏大部分（与第七批相同，**需设计决定**是否接受）；1920@100/125 本来不压，位置不变。

### W1 去掉防拆词词表（已验证）

| 文件:行 | before | after |
|---|---|---|
| r3_style.gd:276-313 → 276-336 | `CJK_WORDS`（接入站、导览、已阅、倒计时、经营时间、研究点、科研点、只能、出售、确认、当前、售电、寿命、显示、热量）字间加 WJ；`CJK_UNITS` 含“经营”“寿命”“%”；只连数字与单位首字 | 删除 `CJK_WORDS`；`CJK_UNITS`（:294）只留真正单位：经营秒、寿命秒、研究点、科研点、电量/秒、分钟、小时、毫秒、像素、金币、热量、秒、天、格、台、座、个、段、次、种、倍、代、mE、E；数字与单位间空格换 NBSP（无空格加 WJ），**多字单位内部也加 WJ**（原来靠词表）；`unit_pattern()`（:304）供测试共用 |
| 同上 | “×”“→”前 WJ；区间连接号后 WJ | 保留；另在“×”后紧跟数字时加 U+200B 允许在“×”后断行（“价×10%×剩余”不再是 ~4 字不可断块；行尾为“×”、下行以数字开头，均不违反 §12.2） |

- “经营”“寿命”检查结论：第七批 “10 秒寿命” 由“秒”匹配后再由词表把“寿命”连上；“60 经营秒”只连到“经营”首字，“经营秒”内部靠词表。现改为整单位“经营秒”“寿命秒”，不再有“经营”“寿命”单独作单位；“10 秒寿命”= 10 秒 + 名词，可在“秒”后断。
- 断言：case_r9g14b8 “number + unit never split”（8–16 em × 12–21 px）、“no word joins inside 倒计时 / 当前售电 / 接入站”、`CJK_WORDS` 常量已不存在、`CJK_UNITS` 无“经营”“寿命”。

### W2 行尾空白（已验证测量）

方法：headless 探针 `probe/pages_probe.gd` 把 r3s1 + r3s4 全部页面 × 1280/1920 × 100/125/150（day）按截图任务摆好，跑与截图任务相同的 shot_checks；b7 的屏上标签检查本批加入 §12.2 第 4 条（非段末行行尾 ≥2 em 即失败）。第一次（W1 后）发现下列行尾空白，均是“大块不可断单元”造成；逐处用候选文案在六个真实宽度/字号下测量（`probe/w2_cand_probe.gd`，`probe-results/w2c/out.json`），选唯一或最小改动且六宽度全部干净的一条：

| 位置（复验编号） | 文件:行 before → after | before | after | 原因（实测） |
|---|---|---|---|---|
| SET-DAY / SET-NIGHT / 12SLOT-settings 状态行（s01/s02/s03、g02-002、g07、g09） | settings_panel.gd:250-251 → 250-253 | …默认：界面 100%、主题自动（经营时间）。 | …主题自动（经营时间） | 第七批 4–7 字空白来自词表把“（经营时间）。”连成一块；去词表后仍剩“间）。”（ICU 不许在“）”“。”前断）在 1280@100 / 1920@100 留 2.42 em。去掉末尾“。”后最小单元为“间）”，空白必 <2 em。该行不在 SET 设计图中（产品自有行） |
| A-02 / BUILD-INVALID / BUILD-PLACE / A1-build 风险说明（g01、g04、g10） | formal_main.gd:57 → 57-59 | 只升不降。超过 100 热量后， | 只升不降。热量超过 100 后， | “100 热量”是数字+单位不可拆单元，1920@125/150 在“超过”后留 3.00 em；其余候选（逗号连接、改“只会上升”）同样 3.00 em |
| STATE-BANKRUPT 结局正文 | overview_panel.gd:479 → 479-480 | 经营停止（本轮救助已使用）； | 经营停止，本轮救助已使用； | “用）；”不可断，1920@125 留 2.33 em |
| REG-DETAIL / REG-LOCKED / FLOW-ACTIVATE 地形说明 | information_shell.gd:990 → 990-992 | 扩建按顺序逐块开放（3 段）。 | 扩建分 3 段，按顺序逐块开放。 | “（3 段）。”整块，1280@150 留 2.11 em |
| 12SLOT-draft / LAY-02/04/07/08 草稿操作说明 | layout_dialog.gd:1089 → 1089-1090 | 单击草稿中的设备选中，或方向键移动格光标、Enter 选中； | …选中，也可用方向键移动格光标、Enter 选中； | “Enter”整词下移，1920@150 留 2.20 em；“或用方向键”在 1280@100 留 2.00 em，故用“也可用” |

- 第七批复验记的其他由连接保护造成的现象（“客/户”“它/们”“搬过/来”“已使/用”“储/能”“相/邻”“设/施”“只表/示”“重/复”等）按 §12.2 属允许的汉字间断行，不再处理。
- 修后同一探针第二次（`probe-results/pages2/result.json`）：16,276 checks、0 failures（含全部屏上 B1 标签按真实宽度的 §12.2 四条与 B2 几何）。
- T-07 行尾“·”（g09 T07-SEP-TAIL）：去词表后“当前售电”可断，探针下 T-07 六个变体无 ≥2 em 行尾（已验证测量；截图待 A3）。

### W3 第七批 A4 的 11 处文案（已验证测量）

方法：`probe/w3_probe.gd`（`probe-results/w3a/out.json`），新 `R3.cjk` 下逐处恢复设计原文（设计 `_authoring/data.json`，“RP/L0/100 H”等按已批准的“研究点/等级 0/100 热量”替换），在 788/15、897/16、920/18、889/17、1041/20 测行首与 ≥2 em 行尾。

| 页 | 第七批改动 | 本批 | 实测（设计原文） |
|---|---|---|---|
| H01 | 最后再由客户接入站 | **恢复** 再由客户接入站 | 干净 |
| H02 | 列是 A–Z 和 AA–AJ | 保留 | 920/18 4.00 em、1041/20 4.95 em（“A–Z，之后是 AA–AJ”中 “AA–AJ，”不可断） |
| H03 | 钱不够时就跳过 | **恢复** 钱不够就跳过 | 干净 |
| H04 | 科研也不会让你少⁠赚 | **恢复** 科研不会让你少赚 | 无行首/行尾问题；920/18 段末单字“赚。”（§12.2 不计） |
| H04 | 只表示已开始产点：有 1 研究点时 | 保留 | 897/16 3.56 em |
| H05 | 每座设备需单独付费升级 | 保留 | 788/15 2.27、889/17 2.06、897/16 2.00 em |
| H05 | 需要升级两次 | **恢复** 需要两次 | 无行首/行尾问题；920/18 段末单字“整。”（§12.2 不计） |
| H05 | ，向上取整。 | 保留 | 889/17 2.94、1041/20 2.70 em |
| H09 | 不保存金币 | 保留 | 897/16 2.06 em |
| H10 | 按该台…重新计算（向下取整） | 保留 | 788/15 2.53、889/17 2.29、1041/20 2.05 em（加了“×”后可断仍不够） |
| H10 | 现金明细分别列出 | **恢复** 现金明细列出 | 干净 |
| H12 | 首次新档从经营时间 06:00 | 保留 | 920/18 2.33 em |
| H13 | 按 R 旋转 | **恢复** R 旋转 | 干净 |
| H14 | 明确的阅读确认 | 保留 | 788/15 2.53、889/17 2.29、1041/20 2.05 em（后接“（TUT-06”不可断） |
| H14 | 只表示导览已阅， | 保留 | 788/15 2.67、889/17 2.41、1041/20 2.20 em |

- help_panel.gd：BODY_COPY 51-64 → 56-69（6 处恢复）；说明注释新增 45-49。恢复后六宽度 × 14 页：0 行首问题、0 处 ≥2 em 行尾、0 处数字单位/拉丁数字串拆开；段末单字只有 H04“赚。”、H05“整。”（920/18）。
- 早于第七批的手工连接（等⁠级、购⁠买、按⁠钮、判⁠断、行⁠从 1 起）不属 CJK_WORDS，未改。

## 3. 测试与断言

### B2 断言如何与截图一致（避免第七批教训）

1. **在截图时刻、对截图里那个滚动区**：在共用基类 ft10_12slot_runner.gd 覆盖 `shot()`（:951）——父类保存 PNG 后、不再经过任何帧，立即对画面上每个整行滚动区检查，并把结果写入该截图记录（r3s1.json / shots.json 的 `b8_whole_lines`）。matrix-shot、a1-shot、r3s1/r3s4 全部 shot 子运行、r3s5-zh 都经过这一处。
2. **可见区域定义**（`b8_visible_rect` :875）：ScrollContainer 自身矩形（真实裁剪边，**不减 panel 边距**），与各级裁剪祖先求交，再减去后画、非祖先非后代、覆盖其宽度一半以上的兄弟按钮/标签/面板（从其覆盖的一侧切掉）。另一全窗层（信息页、布局草稿弹窗、整窗模态框，与滚动区只共享主窗口）不是兄弟控件，不计入（否则 DEV-*、FLOW-SELL 页把盖住右栏的信息页误判为切行）。
3. **几何断言**（`b8_cut_lines` :899）：滚动 0 时检查底边、滚动到底时检查顶边；任何文字行/按钮/小叶卡跨边即失败。
4. **像素断言**（`b8_edge_ink` :936）：读取刚保存的 PNG，在可见区边缘内侧一像素行上数相邻像素亮度跳变 >51/255 的次数，须 ≤ 6（第七批半行截图为 12–118，整行边缘为 0–4，卡片竖边框每条 2 次）。被另一全窗层面板盖住 ≥90% 宽度的边缘（`b8_edge_covered` :920）记为 covered、不做像素检查。
5. 局限（如实）：像素法只能看到“边缘那一像素行穿过字形”的切行；第七批 LAY-01/LAY-04 1920@100 的半行在该行只有 5 次跳变（≤6），像素法单独不能发现，靠几何断言。

### 旧断言变更（逐条；没有删除断言）

| 文件:行 before → after | 旧期望 | 新期望 | 原因 |
|---|---|---|---|
| ui_r3_s1_runner.gd:3735 → 3748 `_b7_break_problems` | 词表词拆开为问题；数字+单位按旧单位表；可选孤字 | §12.2：数字+单位（`R3.unit_pattern`）拆开、拉丁词/数字串拆开（`B8_RUN` :3776）、行首禁则/×/→、可选 ≥2 em 行尾；孤字只在 orphans=true 时返回 | 用户 §12.2 标准；“保护词不拆”改写 |
| :3768 → 3782 `_b7_cut_lines` | 视口底 = scroll + size − panel 边距 | 改用截图可见区（`b8_cut_lines`） | B2 根因 |
| :3794 → 3801（截图变体）帮助目录无被切行 | 同上旧算法、任意滚动位置两边 | 新算法：滚动 0 查底、到底查顶 | 同上 |
| :3798 → 3805（截图变体）帮助正文 | 无拆词/单位拆/行首/≥2 em/孤字 | §12.2 四条（含 ≥2 em）；孤字另记 r3_records（信息，不判失败） | §12.2 |
| :3814 → 3824（截图变体）屏上 B1 标签 | WORD_SMART + 无拆词/单位/行首 | WORD_SMART + §12.2 四条（**新增**真实宽度下 ≥2 em 行尾）；另把草稿操作说明加入检查 | W2 |
| :3818 → 3828（截图变体）整行滚动区首屏 | 旧算法 | 可见区 = 裁剪矩形 − 兄弟覆盖 | B2 |
| :3854 → 3864 帮助 H01–H14 六宽度 | 无拆词、≥2 em、孤字 | §12.2（含 ≥2 em），不含孤字 | §12.2 / W3 |
| :3862 → 3873 `R3.cjk` 期望串 | “倒⁠计⁠时”“寿⁠命”等词表连接 | 无词连接；单位内部 WJ；“×”后 ZWSP；新增“1440 经营秒”“10 寿命秒”样例 | W1 |
| :3873-3876 → 3885-3888 B1 上报位置样例文本 | 旧文案（逐块开放（3 段）、经营停止（本轮救助已使用）、或方向键、…（经营时间）。） | 与产品新文案一致 | W2 文案改动 |
| :3891 → 3904 B1 对照组 | 不加词连接时 T-07 会拆“当前/售电” | 不经 `R3.cjk` 时上报位置文本在某宽度会把数字与单位拆开 | 汉字间断行已允许，原对照无意义 |
| :3923-3924 → 3942-3945 B2 合成用例 | 直接调用 `whole_lines_fit`；旧算法无被切行；可滚到底 | 放入 100 px VBox 后调用 `whole_lines`：clip 为 MarginContainer、ScrollContainer 矩形 = 100 − 边距、新算法无被切行；滚到底时首行整行且末行可见 | B2 |
| :3365 → 3372（截图变体）b5 帮助无段末单字 | 无 | 除 H04“赚。”、H05“整。”外无 | W3 恢复设计原文（§12.2 不计孤字） |
| :3469 → 3479 b5 帮助六宽度无段末单字 | [] | 恰为 [H04 920/18 赚。, H05 920/18 整。]（新增的仍失败） | 同上 |
| :2409 → 2414 G4 风险详情保留阈值 | 含“100 热量” | 含“100 热量”或“热量超过 100” | W2 文案 |
| ft07_ui_runner.gd:1869-1871 → 1869-1876 差额页签可用 ≥40 px | 页签子节点（ScrollContainer）高 ≥40 | 页签子节点（clip，原 ScrollContainer 所占区域）高 ≥40；明细里记可见文字区高（1280@150 为 35 px） | B2 结构变化：页签子节点现为 clip |

### 新增断言

- `case_r9g14b8`（ui_r3_s1_runner.gd:3985；入口 `--case=r9g14b8`、`--case=r9g14`、spec 全量）：W1 单位表、数字+单位不拆、无词连接；W3 六处恢复 + 九处保留；W2 设置状态行 6 窗口×缩放 × 3 主题模式按真实宽度 §12.2；B2 各整行区都在 clip 内；B2b 教程复看 6 窗口×缩放滚动 0 与到底无被切行、浮窗在窗口内且放得下时不压右栏。
- `shot()` 覆盖（ft10_12slot_runner.gd:951）：每张截图的整行区几何 + 像素断言（见上）。

### 运行结果

**headless 预跑（已验证；/tmp/r9g14b8-rt；副本 `O/headless-presuite/`，4e5b61f7 内容 + 后续测试改动前）**：spec 461/0、a1 1026/0、art 337/0、matrix 3381/0、ft03ui 206/0、ft07ui 20272/0、help 660/0、settings 143/0、tutorial 225/0、notify 137/0、pages 52/0、details 56/0、sale 319/0、firstrun 44/0、case_r9g14b8 194/0；r3s1 1523/3、r9g14 830/3——3 条均为 b6 “export_presets.cfg / 字体许可”检查：它从运行时目录向上找产品根，/tmp 运行时找不到（运行位置造成；完整 suite 中通过，见下）。stderr 无 ERROR 行。

**非 headless 自检（/tmp/r9g14b8-gui，未写 P）**：q1（LAY-04、FLOW-CANCEL-REPAIR day）552/0；q2（LAY-01、LAY-04、FLOW-CANCEL-REPAIR、FLOW-REPAIR day）1316/0（加入节点小卡规则后）；q3m/q3r 3709/6、362/1（像素检查误把盖在右栏上的弹窗/信息页计为墨迹）→ 修后 q4m（matrix 全部截图）3701/0、q4r（DEV-ALERT、A-02、DEV-DETAIL、FLOW-CANCEL-REPAIR day）892/0。本人目视了 LAY-04 1280@100、FLOW-CANCEL-REPAIR 1920@150 / 1280@100 的新截图裁剪（工程自检，非 A3 视觉验收）。

**完整 suite**：
- 第一次 `suite-r3r9g14b8`（21:41–22:04，commit 55d30ed3）**FINAL False**：r3s1-shot-1280 day/night 各 2 条 G4 阈值断言仍找旧文案“100 热量”；matrix-shot 6 条、r3s4-shot-1280 day/night 各 1 条本批像素检查把盖在右栏上的布局草稿弹窗/信息页内容计为边缘墨迹。其余子运行 0 失败。目录原样保留：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r9g14b8/`；stdout 副本 `O/suite-stdout.log`。
- 第二次 `suite-r3r9g14b8-r2`（22:07:22–22:30:24，commit 62537c90）：**FINAL True**，`exit=0`。stdout 副本 `O/suite-r2-stdout.log`。
- 命令：`python3 docs/formal-art/ui_layout_run.py suite-r3r9g14b8-r2 --suite --split-r3-shots --run-root docs/verification/evidence/ui-layout/r3s1`（名称与任务指定不同：runner 拒绝覆盖已有目录，第一次目录作为证据保留）。
- final-integrity：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r9g14b8-r2/final-integrity.json`
  - sha256 `a5087810039df4248620f5361d7b203fc55aec79b5f51654bcda58808b804239`
  - **pass=true，source_unchanged=true**，head=`62537c908c4c00e57a8f8ede9c49d34880c18b10`
  - `no_settings_files=false`，原因同前几批：隔离的 editor_settings。
- source-manifest.json sha256 `8816d8cc71dfc153a67aefe05fdfc896da6bf4a5dd655f3eafe6e0cf9e572377`。第一次 suite final-integrity sha256 `e0aceaf3aba95dac9905b31925de7d656cb24943e3f91e07ac341081cc9bf830`。
- 28 个子运行（import + 下表 27 个）全部 exit 0、failures 0、error gate pass（import 只有基线已知 formal_main.tscn 两条），合计 **76,105 checks、0 failures**（第七批 74,936；增量主要是每张截图的本批 B2 几何/像素断言、屏上标签 ≥2 em 断言与 case_r9g14b8）。

| job | checks | job | checks |
|---|---|---|---|
| spec | 461 | a1 | 1026 |
| art | 337 | matrix | 3381 |
| ft03ui | 206 | ft07ui | 20272 |
| help | 660 | settings | 143 |
| tutorial | 225 | notify | 137 |
| pages | 52 | details | 56 |
| sale | 319 | firstrun | 44 |
| matrix-shot | 3701 | a1-shot | 988 |
| firstrun-shot | 39 | r3s1 | 1523 |
| r3s1-shot-1280-day | 3881 | r3s1-shot-1280-night | 3726 |
| r3s1-shot-1920-day | 3747 | r3s1-shot-1920-night | 3582 |
| r3s4-shot-1280-day | 6575 | r3s4-shot-1280-night | 6575 |
| r3s4-shot-1920-day | 6629 | r3s4-shot-1920-night | 6629 |
| r3s5-zh | 1191 |  |  |

- **B2 列出变体逐一复核（已验证，截图像素 + 几何）**：`scripts/b2_pixel_check.py` 从截图记录读出截图时刻的可见区，独立重读 PNG 计算边缘行跳变（结果 `O/b2-pixel-check.json`，504 条边缘，最大 2，>6 的 0 条；被全窗层盖住的边缘另记 covered）。任务表列出的变体（day/night 各一）：12SLOT-draft 1280@100、1920@100/125/150；12SLOT-draft-selected 1920@150；LAY-01、LAY-04 1280@100、1920@100/125/150；FLOW-CANCEL-REPAIR 1920@150、1280@100；ZH-AGG 1280@100；ZH-G1BADGE-SELECTED-R0 1280@100；12SLOT-locate 1280@150、1920@150（顶边，滚到底）——共 38 条，全部 ink 0、几何被切行 0。对照第七批同变体（`O/b2-before-ink.json`）：71–118（LAY 1280@100、1920@125/150）、12–15（FLOW-CANCEL-REPAIR），1920@100 为 5（像素法局限，见上）。12SLOT-draft 的右栏详情滚动区被布局草稿全窗弹窗盖住（covered，不在屏上）。
- 本人目视（工程自检，非 A3）：LAY-04 1280@100（两整行后空白）、FLOW-CANCEL-REPAIR 1920@150（第二排节点卡整块隐藏）/1280@100（“供电路径”卡标题整块隐藏）、12SLOT-locate 1920@150（首行“F03 林间台地…”完整；浮窗在导航栏与右栏之间，不压右栏）。

## 4. 截图

- `O/screenshots.json`：**1147 行**，即 suite-r3r9g14b8-r2 全部 PNG（不限受影响页），字段 job、page、window、scale、theme、path、sha256（本人对文件重算，脚本 `O/scripts/shots_json.py`，0 行无法解析）。清单 sha256 `ce56ff0186c2fb04ccb442714a67ba1cf5920b8ec5c0a4775fa410071464e01a`。r3s4-shot-1280-day 135、r3s4-shot-1280-night 135、r3s4-shot-1920-day 135、r3s4-shot-1920-night 135、r3s1-shot-1280-day 105、r3s1-shot-1920-day 105、r3s1-shot-1280-night 102、r3s1-shot-1920-night 102、matrix-shot 88、r3s5-zh 75、a1-shot 24、firstrun-shot 6；非 R3 命名归一规则同第六、七批（matrix 为 12SLOT-<状态>，a1 为 A1-<状态>，ZH 变体 theme 记 n/a）。
- day 与 night 同 hash 52 对（与第六、七批相同，已知 C2-R9g14S-NIGHT-BYTE-IDENTICAL）。

## 5. 不在本批（看到只列出，未改）

EXP-04/EXP-03 底栏通知条（g06-01）；FLOW-CANCEL-REPAIR 弹窗正文“G1”“120 H”（g11）；SYS-PROGRESS 空状态图标重叠（g19）；LAY-01 标签与网格标记重叠（s01/g17）；A-10 页面级差异；全角“·”“×”；32 项几何 FAIL；COVER；Windows 实机。另见到但不在任务表 B2 清单、未接入整行规则的滚动区：建造列表首屏末卡被裁（12SLOT-menu、BUILD-PLACE、LAY-01 1280@150、12SLOT-draft-selected 1280@150，g03-001/-004、g06-05、g17）；REG-DETAIL/REG-LOCKED 1280@125 左栏地形卡被视口底边半遮（g19，非滚动区接入点）。

## 6. 需设计决定

1. 整行规则隐藏末行后滚动区下方留空白（≤ 一行高）。最大的是 1280@150 差额表：64 px 区域只显示一整行，空白 29 px；FLOW-CANCEL-REPAIR 1280@150 右栏空白 29 px。是否接受，或调整差额表区域高度（当前 R9d §1.2 固定 64/160）。
2. 1280@100 的“供电路径”卡标题与 1920@150 第二排节点卡按规则整块隐藏，只露卡片上边框/上半边框（卡片背景不是文字行，未计入整行单位）。
3. 教程浮窗：1920@150、1280@100 改为在导航栏与右栏之间居中；1280@125/150 放不下，仍整窗居中压住右栏。
4. W2 文案改动 5 处（§2 W2 表）与 W3 保留的 9 处第七批改动，偏离设计原文或产品原文，请确认。设置状态行去掉句末“。”。
5. H04“赚。”、H05“整。”在 920/18 为段末单字（§12.2 不计，按 W3 规则恢复设计原文的结果）。
6. 第七批遗留仍有效：帮助底栏多定位按钮形式、H12“电脑凌晨”、H10/H11/H14 多出内容、C1 顶栏金币字重、H04“科研点（研究点）”。

## 7. GUI 窗口登记与释放

- 预检/登记：完整 ps 976 行，Godot/Energy Factory matches=0（`gui-window-start-full-ps.txt`）；登记 **2026-11-09T21:36:37+0800**，截止 22:36:37（上一条为第七批 18:04:27 释放）。窗口内一次补充说明（22:07，第一次 suite FINAL False 后改名重跑 -r2）。
- 窗口内：/tmp 自检 q1、q2、q3m、q3r、q4m、q4r；suite-r3r9g14b8（失败，保留）；suite-r3r9g14b8-r2（通过）。
- **释放 2026-11-09T22:30:45+0800**（完整 ps 910 行，matches=0，`gui-release-full-ps.txt`）。登记、补充、释放都追加在 `R/tasks/GUI-RELAY-R9G6-A3-20261104.md` 末尾；时间也记在 `O/gui-window.txt`。
- 没有终止任何进程；没有运行 baseline-import-r1，没有触碰 native-run-01、save、writer.lock，没有启动固定包原生窗口。

## 8. /tmp 使用

- 本批新建并已删除（22:32，`ls -d /tmp/r9g14b8*` 无结果）：/tmp/r9g14b8-rt、/tmp/r9g14b8-rt.home、/tmp/r9g14b8-rt.import.log（隔离运行时）、/tmp/r9g14b8-rt2、/tmp/r9g14b8-rt2.home（第二份运行时副本，供预跑进行时并行测试）、/tmp/r9g14b8-out（探针与单 case 输出）、/tmp/r9g14b8-pre1、-pre2、-pre3（headless 预跑）、/tmp/r9g14b8-gui（非 headless 自检）、/tmp/r9g14b8-crop（截图裁剪）、/tmp/r9g14b8-py（编辑与校准脚本）、/tmp/r9g14b8-cjk.gd、/tmp/r9g14b8-wl.gd（代码片段）。删除前已把结果副本复制到 O：headless-presuite/（pre2）、headless-pre1/、headless-pre3/、headless-cases/（b7case、b8case）、probe-results/、gui-selfcheck/（q1–q4 的 result/stdout/stderr/r3s1.json/shots.json；PNG 未保留）、scripts/edits/（fix1–9.py 等）。
- 未触碰他人的 /tmp 目录（r9g14b2–b7 等）。

## 9. 产物与本批文件

- O = `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-11-09-r9g14-claude-dev-batch8-wrap/`：acceptance.json、report.md、screenshots.json、done.json、suite-stdout.log、suite-r2-stdout.log、suite-*-start/end、headless-presuite/、probe/（b2_geom_probe、b2b_tour_probe、w3_probe、w2_cand_probe、pages_probe，及第七批沿用的 break/help/cand/static/wl/tag 探针副本）、probe-results/（probe1–4、w3a、w2c、pages1、pages2）、gui-selfcheck/、scripts/（gd/hl/gui/mkrt/sync/presuite/probe/shots_json/b2_pixel_check/b2_before_ink）、b2-before-ink.json、b2-pixel-check.json、gui-*-full-ps.txt、gui-window.txt。
- 本批 11 个文件（逐个 git add）：src/formal/formal_main.gd；src/formal/ui/{r3_style,help_panel,settings_panel,tutorial_panel,information_shell,overview_panel,layout_dialog}.gd；tests/formal/{ui_r3_s1_runner,ft10_12slot_runner,ft07_ui_runner}.gd。未改经济、content、存档、Session、Commands。
- 分支 feature/ui-r9g14-batch8-wrap：4e5b61f7 → 55d30ed3 → 62537c90（HEAD），无 PR / push / merge。
- 下一步：统筹核产物 → 独立 Claude A3 复验（§12.2 断行标准）→ 统筹限定终验 → 请用户批准 SHA。
