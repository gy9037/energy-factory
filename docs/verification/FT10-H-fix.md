# FT-10 H-fix：Esc 三层（P1-①）＋教程行 seen_help 收口（P2-1）（交 review）

日期：2026-10-22（Asia/Shanghai；UTC 2026-10-21 22:42 起）。执行者：Claude Opus 5.5（`claude-opus-5-5`），Claude Code session `e9c2c882-ff6f-4728-aa20-8a2a4cf00bbc`；唯一主要执行者。派工：`R/tasks/FT10-H-fix-dispatch.md`；PM 首验：`R/research/2026-10-22-FT10-h-review.md`。**状态 review：执行者不自我验收；不关闭 FT-10/M2；不写 V10-08／H／FT-10／M2 或任何 V10 项通过；H 仍先于 TUT-06/08。**

标记：**[已验证]**＝本轮命令/运行实测；**[推断]**＝读源推理未运行；**[待验证]**＝须后续实测。R＝`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`；P＝`R/product/energy-factory-formal-f1`。

## 1. 身份

| 项 | 值 |
| --- | --- |
| 起点 | `feature/ft10-h-help` @ `4fd351f4`（H 交 review；PM 首验 P1-①） |
| 分支 | `feature/ft10-h-fix`（`git switch -c feature/ft10-h-fix 4fd351f4`） |
| 提交 | `47f7cc51` feat（2 个产品文件）→ `2eff5284` test（2 个 runner）→ docs（本报告、交接、run 与负控证据） |
| 产品 diff（相对 `4fd351f4`） | `src/formal/formal_main.gd` +7/−4（89,658B／`f16e4c01…`）；`src/formal/ui/tutorial_panel.gd` +5/−5（12,270B／`e7697560…`） |
| 测试 diff | `tests/formal/ft10_h_runner.gd` +179（47,580B／`49f31deb…`）；`tests/formal/ft10_t1b_runner.gd` +25/−4（50,241B／`a1223c02…`） |
| 不变 | `content/`、五 JSON、`project.godot`、`src/formal/model`、`session`、`save`、schema、经济/价格/经营规则 0 diff [已验证 `git diff --stat 4fd351f4..2eff5284 -- content project.godot src/formal/model src/formal/session src/formal/save` 为空]；T1a `seen_help` 语义/写入点不变；`help_panel.gd` 0 diff |
| 旧证据 | 已跟踪 evidence 0 diff [已验证 `git diff --name-only 4fd351f4 -- docs/verification/evidence` 为空]；新增只在 `run-20261021T224727Z-hfix` 与 `hfix-mutations-20261021T2247Z` |
| 外部动作 | 无 push／PR／merge |

## 2. 实现

### 2.1 P1-① `_top_modal`（`formal_main.gd`）

- **改前**：help 可见时只看 confirm/recovery 是否“有”层高于 help；有就落到 `_top_below_help()` 的固定序（confirm 先于 recovery），忽略实际绘制 index。“确认→F1→恢复卡”时返回被遮住的 confirm，Esc 取消了看不见的确认。
- **改后**：help 可见时，在 help 与“高于 help 的 confirm/recovery”中取 **index 最大者**（可见最上层）；help 本身最高时返回 help。无 help 时仍走 `_top_below_help()` 固定序（confirm > information > recovery > …），交易优先不变。
- `_top_below_help()`、`_open_recovery_results`（恢复卡抬到 help 之上）、`_focus_below`、`_help_returned`、`_input`（Tab 环）均未改；它们都经 `_top_modal()` 取顶层，因此 Esc／Tab／方向键／焦点回落同时改为跟随可见最上层。
- 未选“禁止 help 盖 confirm/recovery”替代方案：H-open-confirm（升级确认之上 F1）保持可用，帮助可读范围不收窄，无需另记决定。

### 2.2 P2-1 教程复看行（`tutorial_panel.gd`）

- 复看里的帮助行**移除**直接“标记已阅读”按钮，只保留标题/状态与“阅读…”（打开该主题帮助面板、显示正文）；`help_rows[hid]` 为 `{row, text, read}`。
- 确认只在帮助面板正文旁的“标记已阅读”（H 既有 `seen_requested` → `_tutorial_action("seen_help", id)` → `submit("tutorial",["seen_help",id])`），门控沿用 `HelpPanel` 的 T1a 干跑原因。
- 行文案：已读“Hxx 标题：已阅读（正文见“阅读…”）”；未读“Hxx 标题：未确认（点“阅读…”看正文，读完在帮助里标记已阅读）”。
- schema／T1a `seen_help` 语义不变；TUT-06/08 谓词仍未实现。

## 3. 测试

### 3.1 新增（`ft10_h_runner.gd`）

| 组 | 内容 |
| --- | --- |
| Hfix-esc-confirm-help-card | 真实路径：选 G1→`_open_upgrade`→F1（H05）→host `_open_recovery_results`。断言绘制 index confirm < help < 恢复卡、history 关闭；`_top_modal()`＝恢复卡、`_top_below_help()` 仍＝confirm；Tab 留在恢复卡内。Esc 1：只关恢复卡，help/confirm 留、tag 仍 upgrade、help 为顶、焦点回 help 原焦点、help 仍高于 confirm；Esc 2：关 help，confirm 为顶、焦点回 confirm 原焦点；Esc 3：关 confirm（取消未确认），顶层 null、焦点回地图。每步 `ro()`（世界字节/已存 seq/选择/场地/地图输入/现金事件数/观察发布 id/教程选择）不变（未升级、未保存） |
| Hfix-esc-no-help-order | 无 help：confirm＋恢复卡并存时 confirm 为顶；Esc 先关 confirm、卡留；再关卡；只读 |
| Hfix-top-index | 构造绘制序（非全部可由按键到达，已注明）：help 可见时 6 种 confirm/help/卡排列均返回最后绘制者；help 隐藏时两种排列均返回 confirm |
| Hfix-tutorial-no-direct-seen | 教程面板全树无“已阅读”文字或 `SeenHelp` 名按钮；H01/H02 行文案说明先读正文；按下两行全部可用按钮（只有“阅读…”，打开的帮助以 Esc 关）→ `action_requested` 0 次、seq 不变、内存/磁盘 `seen_help` 为空；Tab×30 焦点环内无“标记已阅读”且不保存 |
| Hfix-tutorial-read-then-seen | 行“阅读…”→帮助 H02 为顶、正文＝`BODIES["H02"]`、未确认、按钮可用、未保存；帮助内“标记已阅读”经 `act`：一次保存、仅 seq/tutorial 变（t/锚/币/RP/field_rev/devices/fields/qk/forecast_key/observations/cash 不变）、无 toast、通知行＝面板结果；磁盘＝内存、面板未发请求；Esc 关帮助、复看留、焦点回“阅读…”、行显示已阅读；新 PID 一致 |

### 3.2 迁移（严格度不降，说明）

- **T1b-panel-review**（`ft10_t1b_runner.gd`）：原断言行内按钮 H01 `disabled`＋tooltip＝NO_CHANGE、H02 可用。改为：行键集合精确＝`[row,text,read]`、H01/H02 行按钮文字精确＝`["阅读…"]`；原门控断言**搬到帮助面板**：经“阅读…”打开 H01→`seen_btn` disabled＋NO_CHANGE，H02→可用、tooltip 空；Esc 只关帮助、复看保留。标题“已阅读/未确认”文案断言保留（标签名由“body marked pending”改为“with their state”）。
- **T1b-panel-actions**：原“复看中 seen_help(H02)”直接按行按钮。改为“阅读…”→正文已开（topic/正文断言）→帮助内 `seen_btn` 走同一 `act`（同一期望视图、同一结果文案、同样隔离）→Esc 关帮助、面板显示 H02 已阅读；后续 skip_all/resume 断言不变。
- **H-open-tutorial**：原断言全部保留，新增“H02 行唯一按钮＝阅读…”。

## 4. 证据

### 4.1 受保护 run

`docs/verification/evidence/ft10/run-20261021T224727Z-hfix`，快照 `2eff5284`（feat＋test），驱动＝H `ft10_run.py` 复制，只改 docstring 与 canary 文案（`drivers/ft10_run.py` `0102fbdc…5406d`；guard 不变 `9c969b4d…9330`）；job／parse／`P2_DELTA` 不变（本片只改已在列的 `formal_main.gd`、`tutorial_panel.gd`）。prepare→13 parse→20 headless job→6 LIFE→12 窗口 job→final，一引擎串行（UTC 22:47:38–22:55:19）。[已验证]

| 项 | 结果 |
| --- | --- |
| final | **PASS**；51 结果＝expected 精确集合（13 `PASS (compile only)`，38 `PASS`）；`declared_failures:null`、`superseded:null` |
| 合计 | 38 job **27,140 checks／0 failures** |
| 关键 job | **h 650/0**（H 610＋40；`h-01-result.json` `4f64af00…cab86`）、hshot 93/0＋12 PNG、**t1b 224/0**（219＋5）、t1bshot 30/0、t1a 267/0、k4f 137/0、**ft07ui 19,589/0**、**ft08en 133/0**、**ft08sale 319/0**、m1 766/0、d1g1 373/0、pubd×8 与 LIFE×6 全 0 失败 |
| 保护 | `input_unchanged:true`、`changed_files:[]`、默认根 metadata 与 OS 监视路径一致、HOME canary 前后通过；process gate 104 个均 `games:[]`，`final-process-gate.json` `clear:true` |
| 负载 | loadavg 12.84→23.38（prepare→final gate），非低负载，仅功能结论 |
| SHA256SUMS | 2,503 文件（排除 source/、inputs/、.godot、__pycache__、canary 目录、符号链接）／`SHA256SUMS.json` 410,218B／`6473d56a…8b67` |

- 检查数差异：h +40、t1b +5（新/迁移断言）；ft07ui 19,589（H 19,854）——该 runner 循环数随运行时状态浮动（H 报告已记），0 failures 为判据。合计 27,360＋40＋5−265＝27,140。ft03 UI runner 既有 2 处失败不在回归集，未复跑。
- `run-20261021T224727Z-hfix-home-canary` 为 canary 目录，同 H 不提交。

### 4.2 变异负控（/tmp 预跑，证据已提交但非受保护 run）

`docs/verification/evidence/ft10/hfix-mutations-20261021T2247Z/`（`mutations.py`、`mutations.json`、每变异每 runner `result.json`/stdout/stderr、未变异 `prerun/` h 650/0、t1b 224/0、README）。**5/5 被杀**：

| 变异 | 改动 | 失败数 | 失败组 |
| --- | --- | --- | --- |
| MA 固定 confirm 优先 | `_top_modal` 还原为 H 版（有层高于 help→`_top_below_help`） | h 6/650 | Hfix-esc-confirm-help-card、Hfix-top-index（即 P1-① 复现） |
| MB 不取 index 最大 | 固定序中首个高于 help 的层 | h 1/650 | Hfix-top-index |
| MC P2-1 仍直接提交 | 恢复教程行“标记已阅读”直接 `seen_help` | h 12/650；t1b 1/224 | H-open-tutorial、Hfix-tutorial-no-direct-seen、Hfix-tutorial-read-then-seen；T1b-panel-review |
| MD help 不让恢复卡 | help 可见即返回 help（Esc 关 help 不关卡） | h 8/650 | H-esc-recovery-over-help、Hfix-esc-confirm-help-card、Hfix-top-index |
| ME 恢复卡不抬到 help 之上 | 去掉 `_open_recovery_results` 的 `move_child` | h 8/650 | H-esc-recovery-over-help、Hfix-esc-confirm-help-card |

等价说明：MB 只被构造绘制序的 Hfix-top-index 杀。可达状态下 help 为顶时键/Tab 被困在 help 内，confirm 不会在 help 之上新开，故 confirm 与恢复卡不会同时高于 help；此时 MB 与修复等价。构造用例保证“取 index 最大”的语义不被未来改动削弱。首次以 `git archive`（无导入缓存）为基底时预跑卡在首次导入，已中止、无结果保留；改用已导入的开发副本并 `cmp` 确认与 `2eff5284` 一致（130 个跟踪文件 0 差异）。

## 5. 未验证／推断／限制

- 声明门：不写 V10-08／H／FT-10／M2 通过；P1-① 修复后由 PM 判断是否可称“Esc 只关可见最上层”。
- 恢复卡用 host `_open_recovery_results`＋夹具记录（与 H-esc-* 同路径），未经真实离线恢复 `take_recoveries` 触发 [推断：`_process` 走同一函数]。
- 帮助在 history／扩建对话框／信息页内确认之上的组合仍未单测（PM P3-6）；`_top_modal` 对这些层不在 help 之上比较 [推断：它们不会在 help 打开后新开]。
- 帮助面板内“标记已阅读”现为唯一确认入口；正文是否“读完”无法机器判断，仍是“打开正文＋明确点击”。
- 1920×1080@150 仅离屏；物理 1920/Windows/native/DPI/性能/24h 未测；高负载窗口只作功能结论。

## 6. 自查 P1／P2／P3（供复核）

- **P1**：无已知。
- **P2**：无新增。PM 的 P2-3（ops flow Tab）、P2-4（`help/progress/Axx`）按派工未做，仍开放。
- **P3**：教程行未读文案变长（1280×720@150 几何组 t1bshot/geom 通过、无裁切）；`Hfix-top-index` 用 `move_child` 构造状态，测试后关闭全部层并卸载。

## 7. 时间与检查点

UTC 22:42 开工；22:47 feat/test 提交后受保护 run，22:55 final PASS；23:10 负控完成（约 30 分钟 P1 绿）。未触 1.5h 检查点与 3h 上限；无 WIP 提交。

## 8. 下一步

PM（Codex）复核：独立读 `47f7cc51`／`2eff5284` 与 run 证据，重点核 `_top_modal` 三层与无 help 序、迁移断言严格度、教程行无直接确认 → 统筹终验。之后：P2-3／P2-4 收口片、S0/S（settings）、T2（TUT-03..06/08）。本分支不合并、不 push。
