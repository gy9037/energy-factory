# FT-10 T1b 教程入口卡／教程面板／复看＋Esc 栈式化（交 review）

日期：2026-10-22（Asia/Shanghai；UTC 2026-10-21 19:52 起）。执行者：Claude Opus 5.5（`claude-opus-5-5`），Claude Code session `199e0db2-eae1-4f0f-9e22-f23004cebd87`；唯一主要执行者。派工：`R/tasks/FT10-T1b-dispatch.md`（5,514B／SHA `7ee19966…7877`）。**状态 review：执行者不自我验收；不关闭 FT-10/M2；不写任何 V10 项通过。** 面板/入口/复看仍是候选，待 PM 复核→统筹终验。

标记：**[已验证]**＝本轮命令/运行实测；**[推断]**＝读源推理未运行；**[待验证]**＝须后续实测。R＝`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`；P＝`R/product/energy-factory-formal-f1`。

## 1. 身份

| 项 | 值 |
| --- | --- |
| 起点 | `feature/ft10-t1a-tutorial-core` @ `f26a79f3`（T1a 限定终验） |
| 分支 | `feature/ft10-t1b-tutorial-ui`（`git switch -c … f26a79f3`） |
| 提交 | `872c7043` feat Esc（仅 `formal_main.gd`）→ `1b56c960` test Esc（新 runner，仅 ESC 组）→ `7297ca35` feat 入口卡/面板/复看 → `ce7ff45c` test 面板组 → docs（本报告、交接、run 证据） |
| 产品 diff（相对 `f26a79f3`） | `src/formal/formal_main.gd` +190/−25（Esc 提交 +54/−25，面板提交 +144/−4）；`src/formal/ui/reasons.gd` +9；新 `src/formal/ui/tutorial_panel.gd` 277 行（11,574B／`80cc8051…1485`，唯一新 UI 文件） |
| 不变 | `model/`、`session/`、`content/`、五 JSON、`project.godot`、schema、经济/价格/经营规则 0 diff [已验证 `git diff --stat f26a79f3..HEAD -- content project.godot src/formal/model src/formal/session` 为空]；T1a 模型 API 未改 |
| 测试 | 新 `tests/formal/ft10_t1b_runner.gd` 731 行（37,920B／`4511ac85…70f4`）；其它既有测试 0 diff |
| 外部动作 | 无 push／PR／merge |

## 2. 范围

做：教程入口卡、教程面板/复看、Esc 栈式化（独立 commit＋独立回归 run A）、T1a 遗留 P2-③（排队/失败教程文案）与 P2-④（`NO_TRUSTED_WORLD` 教程措辞）。
不做（按派工）：帮助正文/HelpUI/H01–H14 锚解析器、SettingsStore/设置、TUT-03..06/08 谓词、12 档、首次玩家、物理 1920/Windows/native/DPI/性能/24h、经济/五 JSON/schema/旧证据改动。

## 3. 实现

### 3.1 Esc 栈式化（`872c7043`，独立提交）

- `_top_modal()`：键、Tab、Esc 共用**一个**优先序：确认 > 信息页 > 恢复结果卡 > （T1b 面板提交后：教程面板）> 通知历史 > 扩建对话框 > 布局弹框。与原 `_input` 的 active 顺序一致；原 `_unhandled_key_input` 中“布局在恢复卡存在时不吃键”的规则由同一顺序表达（恢复卡在布局之上）。
- 原最后一支一次 `close()` dialog＋confirm＋recovery＋history（可达同时关 3 层，PM 修正口径）改为**只关 `_top_modal()`**；信息页、布局仍走各自 `key_input`（其内部 Esc 语义不变）。
- 焦点返回：每层打开时记录其覆盖的焦点（`visibility_changed`）；关闭后若下面仍有一层，焦点回到该层内被覆盖的控件，否则该层自身首控件（确认/对话框“返回/取消”、结果卡/历史“知道了”、信息页 `restore_focus`）；没有剩余层（或只剩布局）时走原目标（地图／布局草稿地图），即单层行为不变。
- 绘制顺序：通知历史改在恢复结果卡之前加入，使“历史打开时自动弹出的恢复卡”画在历史之上（原先画在下面但吃键，Esc 会关掉一张看不见的卡）。交易/恢复/布局/结果卡的既有键优先级未改。
- 不选邻机/不穿透：Esc 只调用顶层 `close()`，不触 `h_select`、MapInput、世界。

### 3.2 入口卡（`7297ca35`）

- 位置：主视图底部行（完成 toast 之上），F01；文字“新手引导：要按步骤引导你完成首次供电等内容吗？引导只给建议、不锁建造；以后也可以在“教程…”里开始、跳过或复看。”＋“开始引导”“跳过”。按钮 `FOCUS_NONE`。
- 显示条件（只读一次 `tutorial_view()`，不写）：`state==ready`、view ok、`guided==false`、completed／skipped／seen_help 均空、本会话未跳过、无排队中的教程动作。因此恢复中/HALTED/只读不显示；自然首售完成 TUT-01 后收起且不写 guided/resume/skipped。
- “开始引导”＝`submit("tutorial",["resume_step","TUT-01"])` 一次真实保存；“跳过”＝`submit("tutorial",["skip_all",""])`。
- **不随模态开关切换可见性**：首版在模态打开时隐藏，导致地图区高度变化、视图重新居中，ft07ui E02 NAV-05 “map identity preserved” 8 处失败 [已验证 预跑]；改为只随教程/Session 状态变化。模态是全窗 `MOUSE_FILTER_STOP` 遮罩，卡片按钮无焦点，故模态下点击/按键均到不了卡片（runner 以真实点击证明，见 §4）。

### 3.3 教程面板/复看（`ui/tutorial_panel.gd`）

- 全窗模态（与 `ConfirmDialog` 同式：遮罩＋居中不透明框＋滚动内容），状态栏“教程…”按钮打开（guided 时显示“教程：TUT-xx 名称…”）；位于 Esc 栈中恢复结果卡之下。
- 内容只来自宿主传入的 `Session.tutorial_view()`：引导开/关、当前推荐（R1–R4 由 T1a 计算）、已完成/跳过/已阅帮助计数、`storage_state` 文案、legacy 提示；八步逐行“已完成／已完成（待保存）／已跳过／当前推荐／未完成”（`saved_completed` 区分待保存）。
- 动作按钮：每步“从这里开始”(resume_step)、“跳过此步”(skip_step)，底部“跳过全部引导”(skip_all)，复看区每个相关帮助“标记已阅读”(seen_help)。面板只发 `action_requested`，由宿主 `submit("tutorial")`；不另造队列/状态。
- 禁用与原因：对 view 的**副本**干跑 T1a 的 `Progress.tutorial_action`，取其原因码经 `Reasons` 显示为 tooltip（ALREADY_COMPLETE／NO_CHANGE 等），与合同动作表同源；非 ready 时用 Session 拒绝原因（HALTED 等）；有排队中的教程动作时显示“上一个教程操作已排队，结果出来前不重复提交”。
- 复看（`review(id)`／`end_review()`）：仅 UI 内存，不提交、不改 guided、不写世界。只对**已到达**（completed／skipped／当前推荐）步骤显示目标与相关帮助标题；未到达步骤显示“尚未到达这一步”，不显示目标。TUT-03..06/08 显示“本版本尚未接入该步骤的完成判定，暂不会自动完成；可跳过。”
- 关闭（按钮或 Esc）后焦点回到打开前的控件（地图或信息页入口），无效时回地图。
- 完成呈现仍只经 K4f toast/历史；面板不生成通知。

### 3.4 文案收口（T1a P2-③／P2-④）

- 教程动作结果：成功“已从 TUT-xx 名称 开始引导（教程进度已保存）”等；保存失败“教程进度未保存，可重试（顶部“重试保存”）：…”；排队“已排队（第 n 号）：教程：…”，执行后“（排队第 n 号）…（教程进度已保存）”；非面板来源的排队教程结果 `_command_results` 显示“教程进度已保存／教程进度未保存：…”。
- `Reasons.tutorial_join`：`NO_TRUSTED_WORLD` 在教程语境显示“没有成功加载的可信存档，不能查看或修改教程进度”；`Reasons.text` 原文案不改（布局交易仍用原句）。

## 4. 测试（`tests/formal/ft10_t1b_runner.gd`）

真实 `FormalMain` 置于 SubViewport、固定时钟；键经 `SubViewport.push_input` 走真实 `_input`/GUI/`_unhandled_key_input`；点击同样经 `push_input`。

| 组 | 覆盖 |
| --- | --- |
| ESC（`1b56c960` 即有） | dialog／history／confirm／layout 各在恢复卡之下：一次 Esc 只关顶层、下层保留且焦点回其内控件、第二次 Esc 关下层焦点回地图；历史上的恢复卡绘制在上；四种单层各一次 Esc 关闭；全程选中 ID、MapInput 状态、世界字节、保存代不变 |
| ESC-tutorial | 面板上弹恢复卡：卡画在面板上、Esc 只关卡、焦点回面板内原控件；再 Esc 关面板回地图 |
| ENTRY | 新档（空目录）显示卡、guided=false、不写盘；开始引导＝一次 resume_step(TUT-01) 保存、隔离（除 seq/tutorial 外世界逐键、publication_id、forecast_key、cash events 不变）、卡收起、通知文案、无 toast、新 PID 一致；跳过＝skip_all→NO_CHANGE 不保存、卡收起并有明确结果、下次启动再出现；自然首售→TUT-01 完成卡收起、guided/resume/skipped 不变；恢复中从不显示、恢复卡下点击无效；扩建/结果卡/确认/布局下点击“开始引导”无效，对照组无模态时同一点击生效 |
| PANEL | 面板 view ≡ `tutorial_view()`；状态行；八步状态；禁用与 tooltip 按合同动作表（ALREADY_COMPLETE／NO_CHANGE）；复看只读（世界字节/seq/选择不变）、未到达不显示目标、跳过步显示未接入说明；四动作（resume 后序步／skip 当前／seen_help／skip_all／再 resume）每次一代保存、隔离（t/锚/币/RP/field_rev/devices/fields/同配置 qk/forecast_key/observations/cash）、文案、无 toast；新 PID 一致 |
| KEYS | 1280×720@150：Tab×40 不出面板、Shift+Tab 不出、禁用按钮不进环；方向键/M/R 不动地图；Tab 到“从这里开始(TUT-03)”按 Enter 提交一次；Esc 关闭回地图；从信息页入口打开后“关闭”回该入口；焦点控件可见在窗内 |
| QUEUE | tick 作业中：排队、非成功、卡收起、不重复提交、面板动作禁用；作业后执行一次、教程文案；他处提交的排队教程结果文案 |
| FAULT | 写故障：未保存文案、HALTED、view pending、旧选择；全部动作以 HALTED 原因禁用、复看仍可用、无卡；10 次失败 retry 不切换；成功一次切换 |
| WORDS | `NO_TRUSTED_WORLD` 教程措辞；不可用 view 下全部动作与复看禁用 |
| TOAST | 未存 tick：行显示“已完成（待保存）”、`unsaved`、无 toast、历史无；保存后 K4f toast 一次；面板动作不覆盖/不重复 toast；历史列出一次、不重放 |
| GEOM／SHOTS | 1280×720@100、@150，1920×1080@150（离屏 SubViewport）：卡与面板框在窗内、面板全部可见 Label 未裁切、底部动作在窗内、复看区在滚动视口内、焦点控件可见；`--job=shots` 窗口模式另存 PNG |

## 5. 证据

两组受保护 run，均由同一驱动（T1a `ft10_run.py` 复制，仅加 `t1b` job、`parse-t1b`；B 另加窗口 `t1bshot` 与 `P2_DELTA`＋`src/formal/ui/tutorial_panel.gd`；guard `launch_guard.py` SHA `9c969b4d…9330` 未变），一引擎串行，HOME 沙箱＋canary、默认根元数据、输入只读、固定源快照，同 T1a。[已验证]

| run | 快照 | 结果 | 合计 | 关键 job | SHA256SUMS |
| --- | --- | --- | --- | --- | --- |
| **A** `docs/verification/evidence/ft10/run-20261021T203707Z-t1b-esc`（Esc 独立回归组） | `1b56c960`（仅 Esc feat＋Esc test；无面板） | `final` **PASS**；47 结果精确集合（12 parse＝`PASS (compile only)`，35 job＝`PASS`） | 35 job **26,218 checks／0 failures** | t1b（仅 ESC 组）30/0、t1a 267/0、k4f 137/0、ft07ui 19,634/0、m1 766/0、d1g1 373/0、LIFE×6、pubd×8、k4fshot | 2,325 文件／`fefaab44…318c`；`final-integrity.json` `9cfc4ed9…2a87`；驱动 `ef67abd3…2111` |
| **B** `docs/verification/evidence/ft10/run-20261021T204425Z-t1b`（最终） | `ce7ff45c` | `final` **PASS**；48 结果精确集合（12 parse，36 job） | 36 job **26,319 checks／0 failures** | t1b **185/0**（`t1b-01/result.json` 28,473B／`5f1b1056…2878`）、t1bshot 30/0、t1a 267/0、k4f 137/0、ft07ui 19,554/0、m1 766/0、d1g1 373/0 | 2,393 文件／`42c17f24…ba84`；`final-integrity.json` `02508117…32d2`；驱动 `12dfec9a…86ad` |

- 两 run 的 `final-integrity.json`：`input_unchanged:true`、默认根 metadata 与基线一致、HOME canary 前后通过、`declared_failures:null`、`superseded:null`；process gate A 96 个、B 98 个均 `games:[]`。
- 窗口负载：A loadavg 13.28→23.92，B 21.77→19.94（`window-conditions.json`），非低负载，**仅功能结论**。
- run A 的做法：在本 worktree 临时 `git switch --detach 1b56c960` 跑（未跟踪 run 目录不受切换影响），跑完 `git switch` 回分支后再跑 B。首次尝试把 A 放在 `/tmp` worktree 时 HOME canary 按设计失败（`/tmp` 不在 HOME 沙箱保护内），该目录未进入仓库、作废。
- 未提交 `source/`、`inputs/`、canary 目录（与 T1a 同）；旧证据 tracked 0 diff。

## 6. 变异负控（`/tmp` 副本预跑，非提交证据）

每个变异在 `git archive HEAD` 的 `/tmp/t1b-mut/<名>` 副本上只改一处，运行 t1b runner（headless，`HOME=/tmp/t1b-home`、`--verification-dir` 于 scratch）。全部被杀：

| 变异 | 改动 | 失败数（/185） | 首个失败例 |
| --- | --- | --- | --- |
| M1 入口卡自动 guided | 卡显示时自动 `resume_step(TUT-01)` | 34 | entry-new “guided off…” |
| M2 复看改 guided | `review()` 发 `resume_step` | 4 | panel-review “review is read-only” |
| M3 Esc 一次关多层 | Esc 关闭全部弹层 | 9 | esc-dialog-recovery “only the card closes” |
| M4 面板写经济 | 教程动作前提交 `priority` | 25 | entry-new 隔离 / 一代保存 |
| M5 未存 tick 发 toast | 把内存 completed 并入 toast | 6 | toast “unsaved memory… no toast” |
| M6 恢复中显示卡 | 去掉 `state==ready` | 2 | entry-recovering “never shown while recovering” |
| M7 忽略 T1a 原因 | 动作按钮永不禁用 | 8 | panel-view “gates = the contract action table” |

## 7. 截图

t1bshot（run B，窗口模式，离屏 SubViewport 截图，非物理窗口/非 1920 物理屏）：`run-20261021T204425Z-t1b/t1bshot-01/screens/`

| 文件 | 尺寸@倍率 | 内容 |
| --- | --- | --- |
| `t1b-1280x720-100-card.png` | 1280×720@100 | 新档入口卡 |
| `t1b-1280x720-100-panel-review.png` | 1280×720@100 | 面板＋复看 TUT-01 |
| `t1b-1280x720-150-card.png` | 1280×720@150 | 入口卡 |
| `t1b-1280x720-150-panel-review.png` | 1280×720@150 | 面板＋复看（复看区在视口内，八步可滚动） |
| `t1b-1920x1080-150-card.png` | 1920×1080@150 | 入口卡 |
| `t1b-1920x1080-150-panel-review.png` | 1920×1080@150 | 面板＋复看 |

SHA 与几何见 `t1bshot-01/shots.json`；同组几何断言（框在窗内、Label 未裁切、动作在窗内、焦点可见）亦在 headless t1b 中执行。

## 8. 未验证／推断／限制

- **V10 声明门**：不写 V10-01/02/08 通过。本片提供 V10-02 的玩家可见入口/面板/复看候选与 V10-08 的 “Esc 只关顶层” 机制；帮助本身（H01–H14 正文、锚、定位）未做，V10-08 仍缺主体。
- **“跳过”不持久**：新档 guided 已为 false，`skip_all` 按 T1a 幂等规则为 NO_CHANGE，合同无“入口已跳过”字段；故跳过只在本会话收起卡片，下次启动（TUT-01 未完成且仍无任何教程记录时）会再出现。若需持久，需 PM 定新字段/语义（超出本片，不改 schema）。
- **seen_help 无正文**：面板按派工提供“标记已阅读”，但帮助正文属 H 片；文本标注“帮助正文待帮助页接入”。合同“用户明确点已阅读才提交”在形式上满足，阅读实质依赖 H 片。
- **TUT-03..06/08** 在面板中可开始/跳过/复看，但完成谓词未接入（T2），面板明示“暂不会自动完成”。
- 入口卡收起时地图区增高、视图重新居中一次（KEYS 组实测 origin y 变化）；属一次性布局变化 [已验证]，非逐帧抖动。
- 卡片显示条件为启发式“教程完全未触碰”（completed/skipped/seen_help 皆空且 guided=false）；`skip_all` 关闭引导但若无任何记录，下次启动会再提供卡片 [推断：合规，因只是提示、不写盘]。
- “教程…”按钮与其它顶部/状态栏按钮一样 `FOCUS_NONE`，键盘无直达入口（需鼠标打开）；打开后面板内键盘可完整操作 [已验证]。
- ft03 UI runner（不在回归集）在 `f26a79f3` 基线与本分支上同样 2 处失败（E3 测试点、FT-04 R2 catch-up 文案），属既有问题，本片未触及 [已验证 两次预跑]。
- ft07ui 检查数随运行不同（19,604／19,779／19,914 等）——该 runner 部分循环数依赖运行时状态；0 failures 才是判据 [已验证 预跑]。
- 1920@150 仅离屏 SubViewport／窗口截图，非物理 1920；Windows/native/DPI/性能/24h 未测。高负载窗口只作功能结论。
- 负控为 `/tmp` 预跑，非提交证据。

## 9. P1／P2／P3（自查，供复核）

- **P1：无已知。** 入口卡不自动 guided（M1）、复看不写（M2）、Esc 只关顶层（M3）、面板不写经济（M4）、未存不弹（M5）均有断言与负控。
- **P2**：① “跳过”不持久（§8），需 PM 决定是否接受“每次启动在未触碰时再提示”；② seen_help 在无帮助正文时的形式确认；③ Esc 绘制顺序调整（历史/恢复卡）是行为变化，虽使所见即所关，仍请 PM 确认；④ 面板对 TUT-03..06/08 的“未接入”提示是否保留到 T2。
- **P3**：① 入口卡收起时一次性视图重居中；② “教程…”无键盘直达；③ ft07ui 检查数浮动；④ 复看目标文本为合同 §5.2 的玩家语简述，最终文案待 PM/内容审；⑤ 面板对每次 `_refresh` 调一次 `tutorial_view()`（含 classify），有界未测性能。

## 10. 下一步

PM（Codex）首验：独立读源＋两组 run 证据，重点核 Esc 优先序/绘制顺序变化、入口卡条件与“跳过不持久”、面板只经 view/submit、隔离与负控 → 统筹终验。之后 H 片（HelpUI/H01–H14/锚，接入 seen_help 正文）与 T2。本分支不合并、不 push。
