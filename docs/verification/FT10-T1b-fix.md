# FT-10 T1b-fix：T1b P2/P3 收口（交 review）

日期：2026-10-22（Asia/Shanghai；UTC 2026-10-21 21:14 起）。执行者：Claude Opus 5.5（`claude-opus-5-5`），Claude Code session `54fe8ae4-be65-4501-a3e2-09bca089c3f2`；唯一主要执行者。派工：`R/tasks/FT10-T1b-fix-dispatch.md`。**状态 review：执行者不自我验收；不关闭 FT-10/M2；不写任何 V10-01/02/08 通过；面板/入口仍是候选。**

标记：**[已验证]**＝本轮命令/运行实测；**[推断]**＝读源推理未运行；**[待验证]**＝须后续实测。R＝`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`；P＝`R/product/energy-factory-formal-f1`。

## 1. 身份

| 项 | 值 |
| --- | --- |
| 起点 | `feature/ft10-t1b-tutorial-ui` @ `d76f370e`（T1b 限定终验） |
| 分支 | `feature/ft10-t1b-fix`（`git switch -c feature/ft10-t1b-fix d76f370e`） |
| 提交 | `cfe12d3f` feat（仅 2 个产品文件）→ `2b9cee41` test（仅 t1b runner）→ docs（本报告、交接、run 与负控证据） |
| 产品 diff（相对 `d76f370e`） | `src/formal/formal_main.gd` +21/−9（74,595B／`a4ba25c8…2b74`）；`src/formal/ui/tutorial_panel.gd` +6/−3（11,927B／`85cbe05b…2ba8`）；无新文件 |
| 不变 | `content/`、五 JSON、`project.godot`、`src/formal/model`、`src/formal/session`、`src/formal/save`、schema、经济/价格/经营规则 0 diff [已验证 `git diff --stat d76f370e..HEAD -- content project.godot src/formal/model src/formal/session src/formal/save` 为空]；T1a 模型 API／`skip_all` 语义未改 |
| 测试 | `tests/formal/ft10_t1b_runner.gd` +207/−10（48,659B／`36fe2cd1…baec2`）；其它测试 0 diff |
| 外部动作 | 无 push／PR／merge |

## 2. 逐项收口（派工目标 1–7）

| # | 来源 | 做法 | 测试组 | 负控 |
| --- | --- | --- | --- | --- |
| 1 | P3-⑧ Esc index | test-only：确认打开后 `confirm.get_index()==get_child_count()-1`，且大于 recovery_results／history／tutorial_panel／dialog／layout_dlg／information；恢复卡 index 大于 history 与 tutorial_panel；Esc 关的正是绘制最上层 | `T1b-fix-esc-index` | M1 去掉 `move_child` → 2 失败，仅此组 |
| 2 | P2-① 跳过口径 | 入口卡按钮“跳过（本次不再提示）”；结果“本次不再提示：引导本来就未开启，无需保存；下次启动若仍无教程记录会再提示，需要时可从“教程…”开始”。不新增 schema、不改 T1a `skip_all`；入口持久状态留后续片 | `T1b-entry-skip`（迁移＋新增按钮/文案断言） | M6 旧文案 → 2 失败 |
| 3 | P2-④ NOT_WIRED | TUT-03..06/08 三处动作点：① 行文本后缀“（本版本未接入完成判定）”；② 可用的“从这里开始”tooltip“本版本尚未接入该步骤的完成判定，暂不会自动完成；可跳过。”；③ 启动成功结果追加“；本版本未接入该步骤的完成判定，暂不会自动完成，可跳过”。复看区原说明保留（同一常量）。TUT-01/02/07 无。T2 接入后删 `NOT_WIRED` 成员即可 | `T1b-fix-not-wired`（不开复看即断言 8 行）、`T1b-panel-view`/`-actions`/`T1b-toast`（迁移） | M2 只留复看 → 6 失败 |
| 4 | P2-⑤ 键盘入口 | **快捷键 T**：无模态、地图 IDLE、无修饰键、非 echo 时，在地图或信息页入口上按 T 打开教程面板（`_unhandled_key_input`，MapInput 之前）；Esc／关闭回到按 T 时的焦点。“教程…”tooltip 与入口卡正文写明“快捷键 T”。**未**把“教程…”加入地图焦点环：ft07ui 断言环为 5 个节点、ft07_e02/ft08_d1 以 `4-index` 计 Tab 步数，加入会破坏既有键盘用例；按钮仍 `FOCUS_NONE`。面板内部键盘不变 | `T1b-fix-key-entry`：地图/页入口 T 打开、焦点回源、地图状态不变；面板内 T 无副作用；Ctrl/Alt/Meta/Shift+T、扩建对话框下、建造中均不打开；焦点环仍 5 且不含该按钮 | M3 T 失效 → 4 失败 |
| 5 | P3-③ toast 延后 | `_completion_notice` 在教程面板或通知历史可见时不取完成队列；关闭后下一帧取一次。K4f 真值/队列/历史不变（只延后取用） | `T1b-toast`（迁移：面板开时保存→无 toast、历史已有；关闭→toast 一次）、`T1b-fix-toast-history`（历史开时保存→无 toast；Esc 关→一次；后续保存不重复） | M4 不延后 → 2 失败 |
| 6 | P3-① 卡条件 | 显示条件新增 `fid=="F01"` 与 `not _tut_legacy`。`_tut_legacy` 在本次运行中只要读到 `view.legacy==true` 即锁定（旧档首个 tick 后内存转 v1、`legacy` 变 false，锁定保证本会话不再显示卡） | `T1b-fix-entry-f01`、`T1b-fix-entry-legacy` | M5 去掉两条件 → 4 失败 |
| 7 | P3-②/④ 重居中/性能 | 只记录，未改（见 §6） | — | — |

**实际入口卡显示条件**（`formal_main.gd` `_refresh_tutorial`）：`session.state=="ready"` 且 `tutorial_view().ok` 且 `fid=="F01"` 且本运行未读到 legacy 且本会话未跳过且无排队教程动作且 `guided==false` 且 completed／skipped／seen_help 全空。即“F01、非旧档、无持久教程记录”，不是“从未触碰”。

### 2.1 迁移的既有断言（严格度）

| 组 | 原断言 | 迁移后 | 严格度 |
| --- | --- | --- | --- |
| T1b-entry-skip | 结果文本精确等于旧句 | 精确等于新句 | 不变（精确） |
| T1b-panel-view rows | TUT-03“未完成”、TUT-04“已跳过” | 加后缀精确相等 | 不变 |
| T1b-panel-view gates | TUT-04 resume `[false, ""]` | `[false, tooltip==NOT_WIRED_TIP]` | 不变（精确） |
| T1b-panel-actions | resume TUT-05 结果、TUT-05 行文本 | 加未接入说明精确相等 | 不变 |
| T1b-toast | 面板开着时保存后 toast 一次 | 面板开着：无 toast、历史已有；关闭后 toast 一次；再开面板执行动作 toast 不覆盖/不重复 | 加严（新增延后断言） |

## 3. 证据

### 3.1 受保护 run

`docs/verification/evidence/ft10/run-20261021T212155Z-t1bfix`，快照 `2b9cee41`（feat＋test），驱动＝T1b run B `ft10_run.py` 原样复制，仅改文档串（jobs/`P2_DELTA`/guard 不变；`drivers/ft10_run.py` `f31a6354…7a52`；guard `9c969b4d…9330`）；prepare→12 parse→21 headless job→6 LIFE→10 窗口 job→final，一引擎串行（UTC 21:22:11–21:28:57）。[已验证]

| 项 | 结果 |
| --- | --- |
| final | **PASS**；48 结果＝expected 精确集合（12 `PASS (compile only)`，36 `PASS`）；`declared_failures:null`、`superseded:null` |
| 合计 | 36 job **26,248 checks／0 failures** |
| 关键 job | t1b **219/0**（`t1b-01/result.json` 33,842B／`ddc0bc50…5bf7`）、t1bshot **30/0**＋6 PNG、t1a 267/0、k4f 137/0、ft07ui 19,449/0、m1 766/0、d1g1 373/0 |
| 保护 | `input_unchanged:true`、`changed_files:[]`、默认根 metadata 与 OS 监视路径一致、HOME canary 前后通过；process gate 98 个均 `games:[]`；run 后无 Godot 进程 |
| 负载 | loadavg 13.49→23.15（prepare→final gate），非低负载，仅功能结论 |
| SHA256SUMS | 2,400 文件（排除 source/、inputs/、.godot、__pycache__、canary 目录、符号链接）／`SHA256SUMS.json` `6d6612f1…ff40`；`final-integrity.json` `02508117…32d2` |
| 旧证据 | A/B/T1a 等已提交 run 0 diff（`git diff --name-only d76f370e -- docs/verification/evidence` 仅新增本 run 与负控目录） |

- ft07ui 检查数 19,449（T1b A/B 为 19,634/19,554）：该 runner 循环数随运行时状态浮动，0 failures 为判据。
- 预跑的 ft03 UI runner 既有 2 处失败（T1b 报告已记）不在回归集，本片未触及、未复跑。

### 3.2 变异负控（/tmp 预跑，证据已提交但非受保护 run）

`docs/verification/evidence/ft10/t1bfix-mutations-20261021T2120Z/`：`mutations.py`（脚本）、`mutations.json`（改动、退出码、失败组）、每个变异的 `result.json`、未变异基线 `prerun/result.json`（219/0）。每个变异只改产品，测试不动；全部被杀：

| 变异 | 改动 | 失败数（/219） | 失败组 |
| --- | --- | --- | --- |
| M1 Esc index 失效 | 删 `_open_confirm` 的 `move_child(confirm,…)` | 2 | T1b-fix-esc-index（原 T1b Esc 组不能发现，本片补上） |
| M2 NOT_WIRED 只在复看 | 去掉行后缀、tooltip、启动结果说明 | 6 | T1b-fix-not-wired、T1b-panel-view、T1b-panel-actions、T1b-toast |
| M3 键盘入口不可达 | T 判断恒假 | 4 | T1b-fix-key-entry |
| M4 toast 不延后 | `_completion_notice` 去掉面板/历史条件 | 2 | T1b-toast、T1b-fix-toast-history |
| M5 卡不限 F01/legacy | 去掉两条件 | 4 | T1b-fix-entry-f01、T1b-fix-entry-legacy |
| M6 跳过旧文案 | 恢复“跳过”与旧结果句 | 2 | T1b-entry-skip |

无 sandbox-exec／process gate／默认根检查；只作负控辅助，不替代受保护 run。

## 4. 截图

t1bshot（受保护 run 窗口模式，离屏 SubViewport 截图，非物理窗口/非物理 1920）：`run-20261021T212155Z-t1bfix/t1bshot-01/screens/` 6 张：1280×720@100、1280×720@150、1920×1080@150 各 `card` 与 `panel-review`。卡片图显示新正文“（快捷键 T）”与按钮“跳过（本次不再提示）”；panel-review 图（1920×1080@150 已目视）中可见行 TUT-03..06 带“（本版本未接入完成判定）”、TUT-01/02 不带；TUT-07/08 在滚动区下方未入画，由 headless `T1b-fix-not-wired` 断言覆盖。尺寸/SHA 见 `t1bshot-01/shots.json`；同组几何断言（卡与面板在窗内、Label 未裁切、动作在窗内、焦点可见）在 headless t1b 中亦通过。

## 5. 未验证／推断／限制

- **V10 声明门**：不写 V10-01/02/08 通过。键盘入口为“快捷键 T”，不是焦点环可达；“教程…”与入口卡按钮仍 `FOCUS_NONE`。入口卡的“跳过”无键盘等价（卡只是提示；面板内可用 T→“从这里开始”开始引导）。不宣称完整键盘可达，留 PM 判断是否足够。
- **T 的可发现性**：只在“教程…”tooltip 与入口卡正文提示；无帮助页（H 片）。键位与 H13“操作与辅助”的最终键表待 H/S 片统一，T 为本片选择 [推断：未与任何既有键冲突，产品与测试中无 `KEY_T` 使用，已 grep]。
- **跳过不持久**：仍是会话内收起；文案已改“本次不再提示”并说明下次启动会再提示。入口持久状态需 PM/后续片决定（不改 schema）。
- **legacy 已知限制**（`T1b-fix-entry-legacy` 末条以“recorded”标注实测）：旧档在本次运行中不显示卡；但首个保存把它转成 v1 空教程后，下一次启动无法区分旧档与新档（无字段），卡会出现。消除需入口状态字段/规则，超出本片。
- **F01 条件**：`formal_main` 当前不切换 `fid`（恒 F01），该条件为防御；测试以直接置 `fm.fid="F02"` 后 `_refresh_tutorial()` 验证，不是真实 F02 UI 路径。
- **toast 延后**：只覆盖教程面板与通知历史；信息页打开时完成仍可能在背后进 toast（派工未列，未改）[推断]。
- 1920×1080@150 仅离屏 SubViewport/窗口截图，非物理 1920；Windows/native/DPI/性能/24h 未测。高负载窗口只作功能结论。

## 6. 只记录项（P3-②/④）

- 入口卡收起时地图区增高、视图重居中一次（T1b KEYS 组已实测 origin 变化）；本片未改，非逐帧。新增的 F01/legacy 条件只会让卡更少出现，不新增切换路径 [推断]。
- `tutorial_view()`（含 classify）仍在每次 `_refresh` 调用；本片仅加一次布尔锁存，未测性能。

## 7. 自查（供复核）

- P1：无已知。
- P2：键盘入口采用快捷键而非焦点环（原因见 §2 #4），是否满足 V10-02/08 前的可访问性要求待 PM 裁定；legacy 转换后再现（§5）。
- P3：T 可发现性仅 tooltip/卡片正文；信息页打开时 toast 未延后。

## 8. 下一步

PM（Codex）复核：独立读 `cfe12d3f`/`2b9cee41` 与 run 证据，重点核 T 快捷键不影响 ft07ui/ft08 键盘、toast 延后不改 K4f 真值、legacy 锁存与已知限制、NOT_WIRED 三处 → 统筹终验。之后 H 片（先于 TUT-06/08 谓词）与 T2（移除 `NOT_WIRED`）。本分支不合并、不 push。
