# R9g14 Claude 产品第九批（EXP-04“扩建 · 资金不足”落实 + 第八批两处回退）：交付报告

- 任务：`R/tasks/UI-IMPL-R3-R9g14-CLAUDE-DEV-BATCH9-EXP04.md`；依据 `R/decisions/2026-11-08-r9g14-followups-offscreen-render.md` §13、§14。
- 状态：**review**。执行者不自我验收，不宣称视觉通过。
- 执行者（两段，同一批、先后两个会话，不并行）：
  - **原会话** Claude CLI claude-opus-5-5，session `86f0a112-78be-4831-91e2-daed4b59c386`：回执 `O/acceptance.json`（2026-11-10T11:20:19+0800）；建分支、实现 X1–X7、R1、R2 第一版，提交 `f3879bf8`；headless 预跑 /tmp/r9g14b9-pre1；11:55:34 领取 GUI 窗口跑 q1/q2/q3。**12:01:42 因 API 499 Client Closed Request 中断**，窗口由统筹 12:35:55 代记结束。
  - **续做会话（本人）** Claude CLI claude-opus-5-5，session `4fb80649-a7df-44a0-8603-4ab54b349796`：回执 `O/cont1/acceptance.json`（2026-11-10T12:37:19+0800，写在任何代码改动之前）；核对 f3879bf8、修 R2、补 R2 首启状态断言、提交 `a500c270`、预跑、GUI 复核、完整 suite、本报告与交付文件。
- 仓库 `P = R/product/energy-factory-art-p2-r2`，分支 `feature/ui-r9g14-batch9-exp04`（基线 62537c90，用户已批准）：
  - `f3879bf8938dda93be4d9dadaaf3cff5e4cb205f`（原会话：X2/X5/X6/X7、R1、R2 第一版 + 测试；8 个文件）
  - **`a500c270176e2414e1c8fd4f5e6ada6932563469`**（HEAD，本人：R2 修正 + 首启状态断言；3 个文件）
  - 只逐个 `git add` 本批文件；无 `git add -A`/`.`、reset、checkout 覆盖、stash、clean；约 16.7 万历史删除项原样保留。无 push、PR、merge。

标记：**已验证** = 本人运行或实测；**原会话** = 原会话所做、本人读代码核对并经本人运行的测试/suite 覆盖；**推断** = 解释，未单独验证；**需设计决定** = 交设计/PM/统筹。before 行号指 62537c90，after 指 a500c270。

## 1. 逐项（X1–X7、R1：原会话实现，本人核对）

本人逐项读了 `git show f3879bf8 -- src tests`，对照任务表，未发现与任务表不一致之处，因此 X1–X7、R1 **未再改动**。

| # | before | after（a500c270） | 核对 |
|---|---|---|---|
| X1 EXP-b2 | 红色原因块 `problems`（Label） | 原因块保留，文字不变（“无法购买：\n· 金币不足，还差 92 金币”），仅绘制方式随 X5 变 | 断言 `X1 / X5 reason block kept, text unchanged`（ui_r3_s1_runner case_r9g14b9）。原因块未删 |
| X2 EXP-d2 | expansion_dialog.gd:300 `small_fs = [12,14,16][i]` | expansion_dialog.gd:56 `EXP_SMALL_FS = {"1280":[12,14,16], "1920":[14,16,18]}`，:312 `small_fs = EXP_SMALL_FS[cp[0]][i]` | 只在 expansion_dialog.gd 内；断言 6 组合 Esc 返回 / 预览说明 / 底注字号 + 不裁切 + 说明仍两行、底注一行。未发现与其他 1920 字级规则冲突（推断：常量只在本弹窗用，grep `EXP_SMALL_FS` 仅此一处） |
| X3 EXP-g2 | EXP_SIZES | 未改 | 断言 `X3 modal size = R9d4 §5 value` |
| X4 EXP-m | 状态行 正文+2 Medium | 未改 | 断言 `X4 status line unchanged` |
| X5 EXP-k | :185 `problems = Label.new()`，#ff8a7a | :195 `problems = money_label.gd.new()`（follow_label、body_text），:200 颜色 `REASON_RED = #ff8a7a`（沿用原色，不用候选 #efb5a6：§13 未要求改色，保持语义红色与选中面板红色原因一致） | Reasons.text（reasons.gd:6）及 formal_main.gd、layout_dialog.gd 调用方未改；断言 `Reasons.text COINS_SHORT unchanged`、`drawn as coin icon + 92 (one icon, no word 金币 after the amount)`、`colour kept #ff8a7a, regular body face`、技术不足原因无金额无图标 |
| X6 EXP-j | :341 标签 `R3.C_MUTED` | :353–354 `R3.regular()` + `TABLE_LABEL = #deeaed`；值仍 C_TEXT + bold（Medium） | 断言 `X6 table labels #deeaed, Regular 400`、`X6 table values C_TEXT, Medium` |
| X7 EXP-o | ui_r3_s1_runner.gd:1753 注释“no （不可用） suffix” | :1757 注释改为“按钮 text 保持 确认购买；禁用时 price_button 在其后绘制（不可用）注记” | 只改注释，不改行为 |
| R1 | r3_style.gd `whole_line_boxes` 用字体整行盒（ascent+descent） | r3_style.gd:422 用 `ink_band(l)`（:435）：按 TextServer 字形矩形求本行实际墨迹上下界；MoneyLabel 与空文本仍用整行盒 | 根因见 §2 |

## 2. R1 根因（原会话探针，本人复核截图）

- 原会话探针 `O/probe/r1_probe.gd`、`r1_ink_probe.gd`（输出原在 /tmp/r9g14b9-out/r1a、r1ink）：FLOW-CANCEL-REPAIR 1280@150 右栏“维修进度 0% · 剩 10 秒”字号 21，字体行盒 32 px（ascent 25 + descent 7），字形墨迹在行内 6–29 px，滚动区裁切边在行内 29 px。第八批整行规则以行盒判定“整行可见”，于是这行字形全部在屏内、只有其下 3 px 空 descent 越界时也被整行隐藏，留下约 45 px 空白（C2-R9g14B8-FCR-1280-150-PROGRESS-HIDDEN）。
- 修法：整行判定改按字形墨迹带；任一像素墨迹仍越界时照旧隐藏，因此不会重新出现半行。
- 断言：每张 FLOW-CANCEL-REPAIR 截图 `R1 维修进度 line on screen whole (ink band inside the visible rect)` + PNG 中该行中线有墨迹（ft10_12slot_runner `b9_progress_line`）；case_r9g14b9 6 窗口×缩放×day/night 无被切行。
- **已验证（本人目视）**：原会话 q1 的 FLOW-CANCEL-REPAIR 1280@150 day 右栏底部裁切图中，“维修进度 0% · 剩 10 秒”整行可见，其下为“取消维修…”按钮，无半行。night 与完整 suite 中的截图见 §5。

## 3. R2 根因与修法（本人）

**现象（原会话 GUI q2，f3879bf8）**：FIRSTRUN-tutorial 1280@100 教程浮窗盒子仍为 [77,80,937,640]，地图标题 FieldTitle [76,71,174,93] 及 ZoomPercent/−/场地总览/+/布局…（y 68–96）全部 partial。

**根因（已验证，headless 复现）**：f3879bf8 的修法是“浮窗上沿会切到地图工具条（56–108）时，改为在 `map_area` 内居中，前提是 `map_area` 放得下盒子（560 px）”。在 `_fit()` 内加临时打印（只改 /tmp 运行时副本，不写 P）后用 ft10_firstrun_runner `--job=shots` headless 复现：首启状态下 `map_area` 只有 456 px 高（108–564），因为入门条（TutorialEntry）停靠在地图列底部；而点“查看入门教程”时 `open()` → `_fit()` 正发生在入门条仍可见时（之后入门条隐藏、地图恢复到 680，但面板尺寸不变、不再重排）。于是“放不下”分支不触发，盒子停在窗口居中的 y 80。原会话的 headless 断言（case_r9g14b9 R2）用 demo 存档（无入门条，map_area 572 px）所以通过，GUI 首启截图才暴露。

**修法（a500c270）**：
- formal_main.gd:1609–1611：`tutorial_panel.place_area = map_stack`（整列：工具条 + 地图 + 入门条），不再用 `map_area`。
- tutorial_panel.gd:243–253：可放区间改为“工具条下沿 → 地图列下沿”（1280@100：108–680 = 572 px ≥ 560），在其中垂直居中 → 盒子 [77,114,937,674]。判定“是否切到工具条”与水平规则（第八批 B2b）不变。

**几何（已验证，`O/probe/r2_probe.gd` demo 状态 6 组合，修前 r2a / 修后 r2b）**：只有 1280@100 变化（80→114）；1280@125/150、1920@100/125/150 盒子位置与修前逐值相同；1280@100 盒子右缘 937 < 右栏 950，不压右栏；底缘 674 < 窗口 720，浮窗内容不被裁；地图左下地块提示 [78,641,281,668] 完全落在盒内（covered，非残边）。

**新增断言**：ft10_firstrun_runner `case_r9g14b9_r2_firstrun`（headless，真实首启状态：fresh 存档、入门条停靠、点“查看入门教程”打开）6 窗口×缩放：工具条各控件完整可见或完全遮住（1280@125 标题为已知例外，见 §6）、盒子在窗口内、放得下时不压右栏，并记录入门条确实停靠。**反证（已验证）**：把 f3879bf8 的 tutorial_panel.gd、formal_main.gd 放回 /tmp 运行时副本跑同一 runner → 1 failure（1280x720@100，盒子 [77,80,937,640]，标题与工具条 partial）；a500c270 → 46/0。

**截图复核（已验证，本人目视）**：GUI g1 `firstrun-1280x720-tutorial.png`：地图标题“F01 平原试验站”与 56%/−/场地总览/+/布局… 整行完整显示在浮窗上方，浮窗上沿在工具条下方约 6 px，右栏“收入与供电”整列未被覆盖。方法：直接查看整张 1280×720 PNG。完整 suite 中同一变体见 §5。

**12SLOT-locate / 12SLOT-tutorial 不回退（已验证）**：GUI g2（ft10_12slot_runner --job=shots，88 张）3725/0；与原会话 q3（f3879bf8）逐张 sha256 比较，11 张不同（均为 entry/menu/settings/help/locate/tutorial 的 1920 或 night 变体），每张差异只是一处约 26×26 px 的地图动画小块（PIL difference bbox，>16 的像素 96–140 个），非布局变化；1280@100 tutorial/locate 与 q3 完全相同（demo 状态下 f3879bf8 已在地图列居中）。第八批 B2b 断言（教程复看首行、浮窗不压右栏）在 tutorial runner 225/0、matrix 截图中通过。

## 4. 测试与旧断言变更

- 新增断言（原会话，f3879bf8）：case_r9g14b9（ui_r3_s1_runner.gd:4080；入口 `--case=r9g14b9`、`--case=r9g14`、spec 全量）——X2 6 组合 small_fs、X5 金币图标与数值、Reasons.text 不变、X6 颜色字重、X3/X4 不变、R1 6×2、R2 demo 状态 6 组合；ft10_12slot_runner 每张截图 R1 / R2；ft10_firstrun_runner 首启截图 R2。
- 新增断言（本人，a500c270）：ft10_firstrun_runner `case_r9g14b9_r2_firstrun`（2 条，见 §3）。
- 旧断言变更：**无**（f3879bf8 只删 1 行测试注释 X7；a500c270 未删改任何断言）。
- 已知例外（原会话设于 ft10_t1b_runner `b9_tool_row_bad`）：1280@125 地图标题被窗口居中的浮窗盖住右半——该位置属 D8 §6 / 第八批报告 §6-3“1280@125/150 浮窗位置”需设计决定，不计为失败，结果单列在 r3_records `known`。

## 5. 运行结果

**headless 预跑**（隔离运行时 /tmp/r9g14b9-rt，副本 `O/presuite/`）：
- 原会话 pre1（f3879bf8）：16 个 runner，只有 r3s1、r9g14 各 3 条 b6“export_presets.cfg / 字体许可”检查失败——从运行时目录向上找产品根，/tmp 运行时找不到（运行位置造成，与第八批相同；完整 suite 中通过）。
- 本人 pre2（a500c270 的 src；firstrun 测试改动之前同步）：spec 461/0、a1 1026/0、art 337/0、matrix 3381/0、ft03ui 206/0、ft07ui 20272/0、help 660/0、settings 143/0、tutorial 225/0、notify 137/0、pages 52/0、details 56/0、sale 319/0、firstrun 44/0；r3s1 2004/3、r9g14 1311/3（同上 3 条 b6 位置检查）。加入首启 R2 断言后单跑 firstrun（第二份运行时副本）46/0；反证 46/1（§3）。

**非 headless 复核（本人，/tmp/r9g14b9-gui2，未写 P）**：g1 firstrun --job=shots 41/0；g2 12SLOT --job=shots 3725/0（§3）。结果副本 `O/gui-selfcheck/cont1-g1|g2`；原会话 q1/q2/q3 结果副本 `O/gui-selfcheck/orig-q*`。

**完整 suite（已验证）**：
- `suite-r3r9g14b9`（2026-11-10T12:46:11–13:09:26+0800，commit a500c270）：**FINAL True**，`exit=0`。一次通过，没有 -r2。stdout 副本 `O/suite-stdout.log`（= `O/cont1/suite-stdout.log`）。
- 命令：`python3 docs/formal-art/ui_layout_run.py suite-r3r9g14b9 --suite --split-r3-shots --run-root docs/verification/evidence/ui-layout/r3s1`（在 P 内运行）。
- final-integrity：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r9g14b9/final-integrity.json`，sha256 `1b7969d3b04ff8e8b24c68f229d78b33ddfe1a4118e369f558fda13f232bb211`；pass True、source_unchanged True、head a500c270。source-manifest.json sha256 `a7802d95b5d3161b534cafc635dcfd41ee39ac6d7f713d2c3b8612cf329282ef`。
- 28 个子运行（import + 27）全部 exit 0、failures 0、unexplained errors 0，合计 **76,688 checks、0 failures**（第八批 76,105）：spec 461、a1 1026、art 337、matrix 3381、ft03ui 206、ft07ui 20322、help 660、settings 143、tutorial 225、notify 137、pages 52、details 56、sale 319、firstrun 46、matrix-shot 3725、a1-shot 988、firstrun-shot 41、r3s1 2004、r3s1-shot-1280-day 3881 / -night 3726、r3s1-shot-1920-day 3747 / -night 3582、r3s4-shot-1280-day 6581 / -night 6581、r3s4-shot-1920-day 6635 / -night 6635、r3s5-zh 1191。
- `O/screenshots.json`：**1147 行**，即 suite-r3r9g14b9 全部 PNG（字段 job、page、window、scale、theme、path、sha256；本人对文件重算，脚本 `O/scripts/shots_json.py`，0 行无法解析）。清单 sha256 `092c34d99f944fb9e1e490c59810bcfaf8cd9cf8839d727b1d7188e18706d010`。
- 与第八批 suite-r3r9g14b8-r2 按 job+文件名比 sha256：**277 / 1147 张不同**（EXP-01/02/03/04 各 12、T-06 12、STATE-HALT 10、12SLOT-locate/tutorial 各 9、FLOW-CANCEL-REPAIR 8、LAY-01/04/07/08 各 8、FIRSTRUN-tutorial 1 等）。推断原因：X2/X5/X6 作用于所有 EXP 页的扩建弹窗；R1 墨迹带规则是所有整行滚动区的共用规则，原先只差空 descent 被隐藏的行现在会显示；另有地图动画小块的渲染差异。逐页清单可由两份 screenshots.json 复算。A3 复验分组时请按此清单。

**截图复核（本人目视，工程自检，非 A3 视觉验收）**：
- R1：suite `r3s4-shot-1280-night/FLOW-CANCEL-REPAIR-1280x720-150-night.png` 右栏底部裁切（930–1280 × 480–700，放大 2×）：“维修进度 0% · 剩 10 秒”整行可见，其上“本设备已暂停”、其下“取消维修…”完整，无半行。day 见原会话 q1 裁切（§2）。副本 `O/gui-selfcheck/suite-crops/fcr150n.png`、`O/gui-selfcheck/orig-q1/q1-fcr150d.png`。
- R2：suite `firstrun-shot/firstrun-1280x720-tutorial.png` 由 firstrun-shot 子运行的 R2 断言覆盖（41/0）；GUI g1 同变体本人整张目视（§3）。
- X2/X5/X6：suite `r3s1-shot-1920-day/EXP-04-1920x1080-100-day.png` 弹窗裁切：红色原因行“· 金币不足，还差 [金币图标] 92”，“无法购买：”仍在；表格标签亮色；“Esc 返回”、预览说明、底注为放大后的次要字号。副本 `O/gui-selfcheck/suite-crops/exp04-1920-100.png`。其余 5 个 EXP-04 组合只由断言覆盖，本人未逐张目视。

## 6. 需设计决定 / 不在本批（只列不改）

- 1280@125/150 教程浮窗位置（D8 §6）：1280@125 浮窗盒子 [156,45,1123.5,675] 盖住地图标题右半（标题 [76,63,187,81]），1280@150 盒子 [75,24,1203.8,696] 覆盖整条工具条并压右栏左部——均与第八批相同，本批未动。
- 首启 1280@100：打开教程后入门条随即隐藏（截图中已不在）；若将来入门条与浮窗同时可见，浮窗下沿 674 会盖住入门条（564–680）的一部分——第八批时下沿 640 同样盖住其一部分。推断，非本批断言范围。
- 任务表“不在本批”所列各项未改。

## 7. GUI 窗口登记与释放

- 原会话：领取 2026-11-10T11:55:34+0800（`O/gui-window-start-full-ps.txt`），q1（EXP-01/02/04 + FLOW-CANCEL-REPAIR，1976/0）、q2（firstrun，41/1）、q3（12SLOT，3725/0），输出 /tmp/r9g14b9-gui；会话中断，统筹 12:35:55 代记窗口结束。
- 本人：完整 ps 952 行、Godot/Energy Factory matches=0（`O/cont1/gui-window-start-full-ps.txt`）；**领取 2026-11-10T12:44:10+0800**（截止 13:44:10）。窗口内：g1（firstrun --job=shots，41/0）、g2（12SLOT --job=shots，3725/0），输出 /tmp/r9g14b9-gui2；完整 suite（§5）。**释放 2026-11-10T13:09:54+0800**（完整 ps 921 行，matches=0——唯一命中为本人 ps/grep 命令所在 shell 自身，已排除；`O/cont1/gui-release-full-ps.txt`）。
- 登记、释放都追加在 `R/tasks/GUI-RELAY-R9G6-A3-20261104.md` 末尾；时间也记在 `O/cont1/gui-window.txt`。没有终止任何进程；没有运行 baseline-import-r1，没有触碰 native-run-01、save、writer.lock，没有启动固定包原生窗口。

## 8. /tmp 使用

- 本批（原会话与本人）新建、已于 13:11 全部删除（`ls -d /tmp/r9g14b9*` 无结果）：/tmp/r9g14b9-rt、-rt.home、-rt.import.log（原会话建的隔离运行时）、/tmp/r9g14b9-rt2、-rt2.home（本人建的第二份运行时副本，用于反证与新断言单跑）、/tmp/r9g14b9-out（探针与单 case 输出，含本人 r2b、fr0、fr1、dbg1、dbg2）、/tmp/r9g14b9-pre1(.log)（原会话预跑）、/tmp/r9g14b9-pre2(.log)（本人预跑）、/tmp/r9g14b9-gui（原会话 q1–q3）、/tmp/r9g14b9-gui2（本人 g1、g2）、/tmp/r9g14b9-crop、-crop2（截图裁切）。删除前已把结果副本复制到 O：presuite/（pre1 的 ft07ui 48 MB result.json 只留摘要与 sha256，pre2 为全量）、gui-selfcheck/、probe-results/。
- R2 调试打印只加在 /tmp 运行时副本的 tutorial_panel.gd 中，未写入 P；该副本已随运行时删除。
- 未触碰他人的 /tmp 目录。

## 9. 产物

- O = `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-11-10-r9g14-claude-dev-batch9-exp04/`：acceptance.json（原会话回执）、report.md、screenshots.json、done.json、probe/（r1_probe、r1_ink_probe、r2_probe，原会话所写，本人用 r2_probe 复跑）、scripts/（原会话所写，本人沿用）、probe-results/、presuite/、gui-selfcheck/；cont1/（本人回执、GUI ps、gui-window.txt、suite-stdout.log、suite-start/end）。
- 本批文件（逐个 git add）：f3879bf8：src/formal/formal_main.gd；src/formal/ui/{expansion_dialog,r3_style,tutorial_panel}.gd；tests/formal/{ft10_12slot_runner,ft10_firstrun_runner,ft10_t1b_runner,ui_r3_s1_runner}.gd。a500c270：src/formal/formal_main.gd；src/formal/ui/tutorial_panel.gd；tests/formal/ft10_firstrun_runner.gd。未改经济、content、存档、Session、Commands。
- 分支 feature/ui-r9g14-batch9-exp04：62537c90 → f3879bf8 → a500c270（HEAD），无 PR / push / merge。

## 10. 下一步

统筹核产物 → 独立 Claude A3 复验（与第八批 hash 不同的图）→ 统筹限定终验 → 请用户批准 SHA。
