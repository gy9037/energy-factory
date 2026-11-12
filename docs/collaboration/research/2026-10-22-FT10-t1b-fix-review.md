# FT-10 T1b-fix P2/P3 收口：PM 首验

2026-10-22（Asia/Shanghai）。**结论：建议接受 T1b-fix 限定，P1＝0。** Esc index 防回归、NOT_WIRED 三处动作点、面板/历史 toast 延后、入口卡 F01/legacy 条件均成立；快捷键 T 可接受为 T1b 限定的键盘入口（不进焦点环），但可发现性仍是 P3。**P2 残留两处：① 面板“跳过全部引导”的无记录成功路径仍用“已关闭引导”而非“本次”口径，下次启动会再现卡；② legacy 首写转 v1 后新 PID 无法区分旧档与新档，卡会再视为新档出现。** 不关闭 FT-10/M2，不写任何 V10 项通过。

标记：[已验证]＝本轮读 Git/文件/源码/证据；[推断]＝读源推理未运行；[待验证]＝须后续实测。R＝`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`；P＝`R/product/energy-factory-formal-f1`。

## 一、身份与证据抽核

| 项 | 声明 | 本轮核对 | 判定 |
| --- | --- | --- | --- |
| 分支／HEAD | `feature/ft10-t1b-fix` @ `5d7ec0a3` | `git rev-parse`＝`5d7ec0a3c4397955e7324ca3d3b2e39241fcf7ff` | [已验证] |
| 起点 | `d76f370e`（T1b 限定终验） | `d76f370e` 为 HEAD 祖先；分支自其新建 | [已验证] |
| 提交 | `cfe12d3f` feat → `2b9cee41` test → `5d7ec0a3` docs | `git log` 三项一致；feat 仅 2 个产品文件，test 仅 t1b runner，docs 含报告/交接/run/负控 | [已验证] |
| 产品 diff | `formal_main` +21/−9、`tutorial_panel` +6/−3 | `git diff --numstat d76f370e..HEAD` 逐项一致；`formal_main` 74,595B／`a4ba25c8…2b74`，`tutorial_panel` 11,927B／`85cbe05b…2ba8` | [已验证] |
| 测试 diff | `ft10_t1b_runner.gd` +207/−10 | 48,659B／`36fe2cd1…baec2`；其它测试 0 diff | [已验证] |
| 不变 | model/session/save/content/五 JSON/project.godot 0 diff | `git diff --stat d76f370e..HEAD -- src/formal/model src/formal/session src/formal/save content project.godot` 为空；econ/world/tick/operating_step 0 diff | [已验证] |
| 锚 | `e6bfa1bb`→HEAD 11 个声明 src | 与 T1b 相同 11 个；本片无新增 src | [已验证] |
| tracked clean | 是 | `git status --porcelain --untracked-files=no` 为空 | [已验证] |
| 旧证据 | A/B/T1a 等 0 diff | 相对起点 2,468 个新 evidence 路径全在 `run-...t1bfix`（2,458）与 `t1bfix-mutations-...`（10）；两目录外 0 个 | [已验证] |
| 报告／交接 | 报告 12,280B／`fffc2512…bbfa`；交接 3,136B／`8f77d1c3…96fc` | 实测一致；未自记 SHA，本报告补记 | [已验证·补记] |
| 派工 | 本任务派工文件 | 6 项目标与 §2 一致；无扩范围 | [已验证] |

**受保护 run** `run-20261021T212155Z-t1bfix`（snapshot `2b9cee41`）[已验证]：

- `final-integrity.json`：`pass:true`、`input_unchanged:true`、`changed_files:[]`、默认根 metadata 与 OS 监视路径一致、HOME canary 前后通过；`results` 48 项与 `expected` 集合完全相等，状态仅 `PASS`／`PASS (compile only)`，`declared_failures:null`、`superseded:null`。
- 36 个 job result 的 `checks` 合计 **26,248**、`failures` 0；`t1b` **219/0**（33,842B／`ddc0bc50…5bf7`）；`t1bshot` **30/0**＋6 PNG；`t1a` 267/0；`k4f` 137/0；`ft07ui` 19,449/0；`ft08en` 133/0、`ft08sale` 319/0；`m1` 766/0；`d1g1` 373/0。
- `SHA256SUMS.json` **2,400** 文件／自 SHA `6d6612f112eb4a119996fd0d01ab03c9fed2eecfb22c4bf1f6f9a4b91305ff40`；逐文件 bytes 0 失配。
- 98 个 `*process-gate.json` 均 `games:[]`；`final-process-gate.json` `clear:true`；`final-home-canary.json` 读写均拒绝且 marker 未变；`final-input-integrity.json` 4 个输入 0 变化。
- loadavg 13.49→23.15（prepare→final gate），非低负载；只作功能结论。
- 6 PNG：1280×720@100/@150、1920×1080@150 的 card/panel-review；`shots.json` 记录尺寸/文本/SHA，SHA 与文件一致。
- 报告 §3.2 的 M1–M6 为 `/tmp` 预跑、证据已提交但非受保护 run；本轮未复跑，只作辅助。

## 二、逐项复核

### 1. Esc index 断言（P3-⑧）

[已验证] **通过。** `case_esc_index` 为 test-only：在 `_open_new_round()` 后断言 `confirm.get_index()==get_child_count()-1`，且高于 `recovery_results/history/tutorial_panel/dialog/layout_dlg/information`；恢复卡高于 history 与 tutorial panel；Esc 关闭的是绘制最上层。产品 diff 不含 Esc 行为改动；`_open_confirm`（`formal_main.gd:1302-1305`）仍执行 `move_child(confirm,get_child_count()-1)`。M1 去掉 `move_child` 只杀该组 2 条，说明断言确实锁住机制；原 T1b Esc 组不能发现该回归，本片补上。**接受。**

### 2. 跳过“本次不再提示”（P2-①）

[已验证] **入口卡路径通过；面板 skip_all 的无记录路径仍残留，列 P2。**

- 卡按钮改为“跳过（本次不再提示）”，卡正文带“快捷键 T”；结果精确为“本次不再提示：引导本来就未开启，无需保存；下次启动若仍无教程记录会再提示…”。`T1b-entry-skip` 断言按钮文案/结果/不保存/本会话收起/新 PID 再现；精确文本，未放宽。
- **残留**：面板“跳过全部引导”在 `guided=true`、但 completed/skipped/seen_help 仍空时（先开始引导再在面板跳过）走 `x["ok"]` 成功分支，结果仍是“已关闭引导（教程进度已保存；已完成、已跳过和已阅读的记录保留）”，没有“本次”或“下次会再提示”。该状态下次启动卡会再现，和卡路径的“本次”口径不一致。现有 `T1b-panel-actions` 的 skip_all 已有 completed/skipped/seen_help（卡不会再现），没有覆盖这条无记录路径；M6 只测旧卡文案。**P2：面板 skip_all 无记录成功路径需补“本次/下次会再提示”文案或同等说明，并加“开始引导→面板跳过→新 PID”用例；不改 schema/T1a 语义。**

### 3. NOT_WIRED 三处动作点（P2-④）

[已验证] **通过。** TUT-03/04/05/06/08 在三处可见：行文本后缀“（本版本未接入完成判定）”、“从这里开始”可用时 tooltip `NOT_WIRED_TIP`、启动成功结果追加说明；复看区原说明保留；TUT-01/02/07 不带。`T1b-fix-not-wired` 不开复看直接遍历 8 行，断言 03..06/08 有、01/02/07 无；`T1b-panel-view`/`-actions`/`-toast` 精确迁移；M2 只留复看杀 6 条。T2 移除路径为删 `NOT_WIRED` 成员，行/tooltip/结果/review 四处均随成员消失；无需 schema。**接受。**

### 4. 快捷键 T（P2-⑤）

[已验证] **功能通过；接受为 T1b 限定的键盘入口，不进焦点环；可发现性列 P3。**

- 代码在 `_unhandled_key_input` 的地图段、所有顶层模态之后：`pressed`、非 echo、`KEY_T`、`input.st==IDLE`、无 Ctrl/Alt/Meta/Shift 时 `_open_tutorial()` 并吞键；无世界/无 input 直接返回。测试覆盖地图 T、页入口焦点 T、面板内 T、Esc 回源、四修饰键、扩建对话框下、建造中、地图状态/世界不变；地图 Tab 环仍 5 个且不含 `教程…`，`ft07ui`/`ft08` 0 failures，避免改环破坏既有 5 节点/4-index 用例。
- **接受理由**：焦点环改动会触碰 ft07ui/ft08 的既有键盘步数；T 是真实键盘路径，焦点回源，工具提示/入口卡正文已提示，H13/帮助后续统一键表，当前作为 T1b 限定收口足够。**不接受为完整键盘可访问/V10-02/08 通过**：tooltip 需要鼠标悬停、入口卡只对新档显示，回归玩家没有持久可见的 T 提示；T 不作为焦点环/状态栏常驻提示。**P3：H13/帮助或状态栏加可见键位提示；T 的最终键表由 H/S 统一。**

### 5. `_completion_notice` 延后（P3-③）

[已验证] **面板/历史通过；信息页仍为 P3。**

- `_completion_notice` 条件新增 `tutorial_panel.visible or history.visible`；完成保存时不在面板/历史背后取队列；关闭后下一帧取一次。`T1b-toast` 迁移为“面板开时保存→无 toast、历史已有；关闭→一次；面板动作不覆盖/不重复”；`T1b-fix-toast-history` 历史开时保存→无 toast；Esc 关→一次；后续保存不重复。K4f 真值/队列/历史未改（只延后 `take_completions`）；M4 杀 2 条。
- **P3**：信息页打开时未延后；派工未列，报告已记。作为 K4f P3-6 的同类扩展，留 H/UX 收口；不阻断 T1b-fix，但不得宣称所有模态背后都不更新 toast。

### 6. 入口卡 F01/legacy（P3-①）

[已验证] **当前会话条件通过；legacy 转换后再现为 P2 已知限制。**

- `_refresh_tutorial` 新增 `fid=="F01"` 与 `not _tut_legacy`；`_tut_legacy` 在本运行读到 `view.legacy==true` 后锁存。测试：新档 F01 显示；直接置 `fm.fid="F02"` 后隐藏；回 F01 再现且不写盘；legacy 档不显示，面板显示“旧版存档”；首 tick 转 v1 内存后仍不显示，保存后仍不显示；新 PID 读到已转 v1 的空教程时显示（recorded）。M5 去两条件杀 4 条。
- **P2 已知限制**：旧档首个保存把它转成 v1 空教程后，新 PID 无字段区分旧档与新档，卡会像新档一样出现。当前不改 schema 是正确的；需在入口状态/迁移标记专门片决定，M2/玩家可见声明前收口。**接受为 T1b-fix 限定，不当作已解决。**
- **P3**：`fid=="F01"` 的测试是直接置 `fm.fid="F02"`，不是真实 F02 UI 路径（当前 formal_main 不切换 fid）；报告已写明。另 `_tut_legacy` 在 takeover 后未重置，若 takeover 载入另一档可能沿用旧锁存，属边缘，留记录。

## 三、P1／P2／P3

**P1：0。** 六项均无数据/语义破坏：Esc index 是 test-only；skip/NOT_WIRED/T 是 UI/文案/输入；toast 只延后取用；F01/legacy 只影响卡显示。隔离/经济/模型未被本片触碰。

**P2：**

1. **面板 skip_all 无记录成功路径**：结果仍是“已关闭引导…”，未用“本次/下次会再提示”口径；下次启动卡会再现。需补文案与“开始引导→面板跳过→新 PID”用例；不改 schema/T1a 语义。
2. **legacy 转换后新 PID 再现**：旧档首存转 v1 空教程后无法与新档区分；接受为已知限制，需入口状态/迁移标记后续决定，M2 前收口。

**P3：**

1. **T 可发现性**：只有 tooltip（需鼠标）与入口卡正文（只新档）；回归玩家无持久可见提示；H13/帮助/状态栏统一键表时补。
2. **信息页打开时 toast 未延后**：K4f P3-6 同类；H/UX 收口。
3. **F01 测试路径**：直接置 `fm.fid`，非真实 F02；当前无字段切换，属防御条件。
4. **`_tut_legacy` 未在 takeover 重置**：若 takeover 换档，可能沿用旧锁存；边缘。
5. 入口卡收起时地图重居中一次；非逐帧。
6. `tutorial_view`/`classify` 每次 `_refresh` 调用；有界未测性能。
7. ft07ui 检查数浮动（19,449 vs T1b 19,634/19,554）；0 failures 为判据。ft03 UI 基线 2 失败未复跑。
8. 1920×1080@150 仍为离屏 SubViewport/窗口截图；物理 1920/Windows/native/DPI/性能/24h 未测。
9. `seen_help` 无正文仍是 H 片前置；TUT-06/08 完成谓词必须后于 H。
10. `tutorial_view` 的 `legacy` 额外字段仍沿 T1a P3。

## 四、接受范围（T1b-fix 限定）

**建议接受：**

- Esc index 防回归断言（test-only；产品 Esc 行为未变；M1 锁定 `move_child`）。
- 入口卡 skip 文案/结果（卡路径）；NOT_WIRED 三处动作点；T 快捷键作为 T1b 限定键盘入口（不进焦点环，ft07ui/ft08 0）；`_completion_notice` 在教程面板/历史打开时延后、关闭后一次；入口卡 F01 条件与本次运行 legacy 锁存。
- 受保护 run：48 结果/36 job **26,248/0**、t1b 219/0、t1bshot 30/0＋6 PNG、SHA 2,400/`6d6612f1…ff40`、98 process gate、HOME/默认/输入、旧 A/B/T1a 0 diff、tracked clean、产品 diff 仅 2 文件、锚 11。
- P2 两项均记录为后续收口；P3 记录。

**不关闭/不宣称：**

- 不关闭 FT-10/M2；不写 V10-01/02/08 任何通过；不宣称完整键盘可访问、legacy 旧档已正确处理、信息页 toast 已延后、T2/帮助/设置/12 档/首次玩家/物理 1920/Windows/性能完成。
- T1b-fix 的面板/入口仍是候选；入口持久状态、legacy 转换后再现、T 键最终表需后续片决定。

## 五、下一步

1. **收口 P2-①**：面板 `skip_all` 无记录成功路径补“本次/下次会再提示”文案（或同等说明），加“开始引导→面板跳过→新 PID 再现”用例；不改 schema/T1a。
2. **记录 P2-②**：legacy 转换后新 PID 再现列入入口状态/迁移标记专门片，M2/玩家可见声明前决定；本片不改 schema。
3. **P3**：H13/帮助/状态栏补 T 可见提示与最终键表；信息页 toast 延后；F01 真实 F02 路径或明确防御；takeover 重置 `_tut_legacy`；性能/1920/物理后续。
4. **流程**：T1b-fix 复核后交 Codex 独立复核→统筹终验；H 片先于 TUT-06/08 谓词，T2 移除 `NOT_WIRED`；本分支不合并/push/关闭 FT-10/M2。

## 六、限制

- 本轮只读：未运行引擎/测试，未改 `src/`、`tests/`、`content/`、`project.godot`、旧证据、任务卡；只新增本报告。
- 运行行为来自受保护 run 与证据核对，不是本轮重跑；M1–M6 为 `/tmp` 预跑、未复跑；T 可发现性、信息页 toast、legacy 再现有/无路径、F01 真实路径、性能等仍 [待验证]/[推断]。
- 本报告是 PM 首验，不是 Codex/第三方盲审，也不替代统筹终验；未参与执行的独立审查仍需按项目链条安排。
