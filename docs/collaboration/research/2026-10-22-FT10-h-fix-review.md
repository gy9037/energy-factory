# FT-10 H-fix（Esc 三层 P1＋教程行 seen_help）：PM 复核

2026-10-22（Asia/Shanghai）。**结论：建议接受 H-fix 限定，P1＝0。** P1-① 已修复：help 可见时 `_top_modal` 返回 help/confirm/recovery 中绘制 index 最大者；无 help 时 confirm > recovery 的既有交易优先不变；“确认→F1→恢复卡”三层 Esc 依次关卡→关 help→关 confirm，焦点/选择/世界/保存代不变。P2-1 已收口：教程复看行只剩“阅读…”，确认只在帮助正文旁；T1b 断言迁移严格度不降，T1a `seen_help` 语义/schema 未改。**可称“帮助/确认/恢复卡栈的 Esc 只关可见最上层”；不可称 V10-08/H/FT-10/M2 通过。** P2-3（ops flow 页内 Tab）、P2-4（help/progress/Axx）仍未做，属 H 后续；其余为 P3。不关闭 FT-10/M2。

标记：[已验证]＝本轮读 Git/文件/源码/证据；[推断]＝读源推理未运行；[待验证]＝须后续实测。R＝`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`；P＝`R/product/energy-factory-formal-f1`。

## 一、身份与证据抽核

| 项 | 声明 | 本轮核对 | 判定 |
| --- | --- | --- | --- |
| 分支／HEAD | `feature/ft10-h-fix` @ `7f389e4e` | `git rev-parse`＝`7f389e4ef8fad00b8a8b83acf63c1a905270653f` | [已验证] |
| 起点 | `4fd351f4`（H 交 review） | `4fd351f4` 为 HEAD 祖先；分支自其新建 | [已验证] |
| 提交 | `47f7cc51` feat → `2eff5284` test → `7f389e4e` docs | `git log` 三项一致；feat 2 个产品文件，test 2 个 runner，docs 含报告/交接/run/负控 | [已验证] |
| 产品 diff | `formal_main` +7/−4、`tutorial_panel` +5/−5 | `git diff --numstat 4fd351f4..HEAD` 逐项一致；`formal_main` 89,658B／`f16e4c01…7031`，`tutorial_panel` 12,270B／`e7697560…f8fa` | [已验证] |
| 测试 diff | `ft10_h_runner` +179；`ft10_t1b_runner` +25/−4 | 47,580B／`49f31deb…f83f`；50,241B／`a1223c02…a51f`；其它测试 0 diff | [已验证] |
| 不变 | model/session/save/content/五 JSON/project.godot 0 diff；`help_panel` 0 diff | `git diff --stat 4fd351f4..HEAD -- src/formal/model src/formal/session src/formal/save content project.godot src/formal/ui/help_panel.gd` 为空；T1a `seen_help` 写入点/schema 未改 | [已验证] |
| 锚 | `e6bfa1bb`→HEAD 13 个声明 src | 与 H 相同 13 个；本片无新增/删除 src | [已验证] |
| tracked clean | 是 | `git status --porcelain --untracked-files=no` 为空 | [已验证] |
| 旧证据 | 已提交 run 0 diff | 相对起点 2,527 个新 evidence 路径全在 `run-...hfix`（2,504）与 `hfix-mutations-...`（23）；两目录外 0 个 | [已验证] |
| 报告／交接 | 报告 12,121B／`a69dce07…8f11`；交接 3,946B／`ee1ab476…bc8f` | 实测一致；未自记 SHA，本报告补记 | [已验证·补记] |
| 派工 | 本任务派工文件 | P1-①/P2-1 目标与 §2 一致；P2-3/P2-4 明确不做 | [已验证] |

**受保护 run** `run-20261021T224727Z-hfix`（snapshot `2eff5284`）[已验证]：

- `final-integrity.json`：`pass:true`、`input_unchanged:true`、`changed_files:[]`、默认根 metadata 与 OS 监视路径一致、HOME canary 前后通过；`results` 51 项与 `expected` 完全相等，状态仅 `PASS`／`PASS (compile only)`，`declared_failures:null`、`superseded:null`。
- 38 个 job result 的 `checks` 合计 **27,140**、`failures` 0；`h` **650/0**（103,153B／`d05cfdd2…e1b0`）；`t1b` **224/0**；`hshot` **93/0**＋12 PNG；`t1bshot` 30/0、`t1a` 267/0、`k4f` 137/0、`ft07ui` **19,589/0**、`ft08en` 133/0、`ft08sale` 319/0、`m1` 766/0、`d1g1` 373/0。
- `SHA256SUMS.json` **2,503** 文件／自 SHA `6473d56a9d5b74d5b46472298490d89a77e62989bb4f4e0de55f6eaf734d8b67`；逐文件 bytes 0 失配。
- 104 个 `*process-gate.json` 均 `games:[]`；`final-process-gate.json` `clear:true`；HOME/默认/输入保护通过；loadavg 12.84→23.38，非低负载；只作功能结论。
- 12 PNG 与 H 相同配置（1280×720@100/@150、1920×1080@150 的 H03/H13/H14/设备页 H02）；`shots.json` SHA 与文件一致。
- 报告 §4.2 的 MA–ME 为 `/tmp` 预跑、证据已提交但非受保护 run；本轮未复跑，只作辅助。

## 二、P1-① 复核：Esc 三层

[已验证·读源＋run] **通过。**

- `_top_modal` 改后（`formal_main.gd:1836-1848`）：help 可见时 `top=help`，依次在 `[confirm,recovery_results]` 中取 `layer.visible && layer.get_index() > top.get_index()` 的最高绘制者；help 本身最高则返回 help。**无 help** 时仍 `_top_below_help()` 固定序（confirm > information > recovery > …）。
- `_top_below_help`、`_open_recovery_results`（恢复卡抬到 help 之上）、`_focus_below`、`_help_returned`、`_input`（Tab 环）未改；它们经 `_top_modal` 自动跟随可见最上层。
- `Hfix-esc-confirm-help-card`：真实升级确认→F1（H05）→host `_open_recovery_results`；断言 index `confirm < help < recovery`、`_top_modal()==recovery`、`_top_below_help()==confirm`、Tab 留在卡内；Esc 1 只关卡（help/confirm 留、tag 仍 upgrade、help 为顶、焦点回 help 原焦点）；Esc 2 关 help（confirm 为顶、焦点回 confirm 原焦点）；Esc 3 关 confirm（取消未确认）、顶层 null、焦点回地图；每步 `ro()`（世界/已存 seq/选择/场地/输入/现金/观察/教程选择）不变，未升级未保存。
- `Hfix-esc-no-help-order`：无 help 时 confirm+card 并存仍 confirm 顶；Esc 先 confirm、卡留；再关卡；只读。
- `Hfix-top-index`：help 可见 6 种 confirm/help/card 绘制排列均返回最后绘制者；help 隐藏两种排列均返回 confirm；验证“index 最大”不是只对可达顺序成立。构造状态已注明并关闭全部层。
- MA（还原固定 confirm 优先）h 6/650、MB（不取 index 最大）h 1/650、MD（help 不让卡）h 8、ME（卡不抬高）h 8，均被杀；MA/MB 覆盖本 P1 语义。

**可称范围**：**帮助/确认/恢复卡栈的 Esc 只关可见最上层成立**，包括“确认→F1→恢复卡”三层；无 help 的交易优先不变。**不等于 V10-08 全通过**：H 的 P2-3/P2-4、H12/H13 设置、历史/对话框/信息页内确认组合、物理 1920 等仍未收口。

## 三、P2-1 复核：教程复看行 seen_help

[已验证·读源＋run] **通过。**

- `tutorial_panel.gd` 复看帮助行只保留标题/状态与“阅读…”；`help_rows[hid]` 精确为 `{row,text,read}`，无 `SeenHelp`/“标记已阅读”按钮；行文案：未读“点‘阅读…’看正文，读完在帮助里标记已阅读”，已读“正文见‘阅读…’”。
- 确认只在帮助面板正文旁：`seen_requested`→host `_tutorial_action("seen_help",id)`→T1a `submit("tutorial",["seen_help",id])`；门控沿用 HelpPanel 的 T1a 干跑原因。T1a `seen_help` 语义/写入点/schema 未改；TUT-06/08 仍未实现。
- `Hfix-tutorial-no-direct-seen`：教程面板全树无“标记已阅读”按钮或 `SeenHelp` 名按钮（行状态文字仍可含“已阅读”）；两行可用按钮只有“阅读…”；逐一按下→帮助打开→Esc，`action_requested` 0 次、seq 不变、内存/磁盘 `seen_help` 为空；Tab×30 焦点环无“标记已阅读”。
- `Hfix-tutorial-read-then-seen`：“阅读…”→H02 正文为顶/正文正确/未确认/按钮可用/未保存；帮助内“标记已阅读”一次保存、仅 seq/tutorial 变（t/锚/币/RP/field_rev/devices/fields/qk/forecast_key/observations/cash 不变）、无 toast、通知行＝面板结果、磁盘＝内存；Esc 关帮助、复看留、焦点回“阅读…”，行显示已阅读；新 PID 一致。
- **T1b 迁移严格度**：`T1b-panel-review` 行键集合精确 `[row,text,read]`、H01/H02 行按钮精确 `[阅读…]`；原 H01 disabled＋NO_CHANGE、H02 可用门控搬到帮助面板（经阅读…打开后检查 `seen_btn`），Esc 只关帮助、复看保留；`T1b-panel-actions` 由“行内 seen”改为“阅读…→正文→帮助内 seen”，同一 `act` 期望视图/结果/隔离；`H-open-tutorial` 原断言保留并加“唯一按钮＝阅读…”。未发现放宽。
- MC（恢复行内直接 seen）h 12/t1b 1，被杀；说明迁移确实约束了 direct seen。

## 四、P1／P2／P3

**P1：0。** H-fix 未引入新的数据/语义/分层问题；P1-① 已修复并有真实三层路径与构造 index 覆盖。

**P2：**

1. **P2-3（H 遗留，未做）**：`ops.field/Fxx/flow` 仍是只读 Label、不在 Tab 环；cash/risk 映射既有可聚焦按钮。H-fix 未改，仍不宣称 V10-08 完整键盘；页内 Tab 归后续片。
2. **P2-4（H 遗留，未做）**：`help/progress/Axx` 仍 `ANCHOR_UNKNOWN`；H14 内联计数只是替代摘要，不是合同锚；V10-08/M2 前收口。
3. P2-1 已关闭（见 §三）；P2-2 帮助单层/恢复卡解释已由 P1-① 修复后成立。

**P3（记录，不阻断）：**

1. `Hfix-top-index` 用 `move_child` 构造绘制序，部分状态不可由按键到达；报告已注明，测试后关闭全部层。
2. 帮助在 history／扩建对话框／信息页内确认之上的组合仍未单测；`_top_modal` 的 help 比较仍只列 confirm/recovery（当前用户路径不会让这些层在 help 后新开）[推断]。
3. 恢复卡仍用 host `_open_recovery_results`＋夹具记录，未经真实离线 `take_recoveries` 触发；`_process` 走同一函数 [推断]。
4. deferred 在帮助仍开时不执行；结果文案要求关帮助；记录。
5. `layout/confirm` 成功分支仍用真实 ask＋夹具文本，未走完整报价/应用流程。
6. 教程行未读文案变长；1280×720@150 几何组/截图通过、无裁切。
7. 信息页打开时 `_completion_notice` 未延后；H 已记，H-fix 未改。
8. H12/H13 settings、内容最终措辞、legacy 转 v1 后新 PID 卡再现、takeover 清 deferred、目标查找防御、1920/物理/Windows/性能等仍在 H/后续记录。
9. ft03 UI 基线 2 失败未复跑；ft07ui 检查数浮动，0 failures 为判据。

## 五、接受范围（H-fix 限定）

**建议接受：**

- P1-① 修复：help 可见时 `_top_modal` 取 help/confirm/recovery 中 index 最大者；无 help 仍 confirm > recovery；三层真实路径、无 help 序、构造 index、Tab/焦点/世界/选择/未升级未保存均通过；MA–ME 负控覆盖。
- P2-1 收口：教程复看行无直接“标记已阅读”，只能“阅读…”→帮助正文→帮助内确认；T1b 迁移精确、严格度不降；T1a 语义/schema 未改。
- 受保护 run：51 结果/38 job **27,140/0**、h 650/0、t1b 224/0、hshot 93/0＋12 PNG、ft07ui 19,589/0、ft08 0 failures、SHA 2,503/`6473d56a…8b67`、104 process gate、HOME/默认/输入、旧证据 0 diff、tracked clean、产品 diff 仅 2 文件、help_panel 0 diff、锚 13。
- **可称“帮助/确认/恢复卡栈的 Esc 只关可见最上层”**；不称 V10-08/H/FT-10/M2 通过。

**不关闭/不宣称：**

- 不关闭 FT-10/M2；不写 V10-08/H/FT-10/M2 或任何 V10 通过；P2-3/P2-4 仍未做；Help/H 的 settings、help/progress、内容最终审、physical 1920/Windows/native/DPI/性能/24h 仍未完成。
- H-fix 的 P1/P2-1 收口不等同 H 整体验收；H 仍为 review/候选。

## 六、下一步

1. H-fix 复核后交 Codex 独立复核→统筹终验；可接受 H-fix 限定。
2. **P2-3** ops flow 页内 Tab/焦点环（若产品要求）与 **P2-4** `help/progress/Axx`（FT-06/帮助进度页）作为 H 后续收口；不改 schema。
3. P3：历史/对话框组合、真实 recovery 触发、deferred 帮助仍开、layout/confirm 全流程、信息页 toast、H12/H13 settings、内容审、legacy、takeover、1920/物理。
4. H 仍先于 TUT-06/08；T2 移除 `NOT_WIRED`；S0/S 后再补 H12/H13 设置锚；本分支不合并/push/关闭 FT-10/M2。

## 七、限制

- 本轮只读：未运行引擎/测试，未改 `src/`、`tests/`、`content/`、`project.godot`、旧证据、任务卡；只新增本报告。
- 运行行为来自受保护 run 与证据核对，不是本轮重跑；MA–ME 为 `/tmp` 预跑、未复跑；Hfix-top-index 构造态、真实 recovery、history/dialog 组合、内容审等仍 [推断]/[待验证]。
- 本报告是 PM 复核，不是 Codex/第三方盲审，也不替代统筹终验；未参与执行的独立审查仍需按项目链条安排。
