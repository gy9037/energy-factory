# FT-10 开工门禁 G0＋缺口盘点＋首片计划（docs-only，交 review）

日期：2026-10-22（Asia/Shanghai；UTC 2026-10-21 18:48 起）。执行者：Claude Opus 5.5（`claude-opus-5-5`），Claude Code session `15be5146-5d26-4ca3-a151-324cbc0ed383`。派工：`R/tasks/FT10-G0-dispatch.md`（4,691B／SHA `afcf79f1…5652`）。**本文件只做盘点、影响面与首片建议；未改 src／tests／content／project.godot／旧证据，未启动 Godot 或游戏，未 push／PR／merge。不自我验收，不宣称 FT-10／FT-06／M2 任何部分完成。** 第一片实施须 PM 复核→统筹确认后再开。

标记：**[已验证]**＝本轮实际命令／读源得到；**[推断]**＝依据读源推理，未运行；**[待验证]**＝须实测；**[合同]**＝v0.2.1 设计要求（待实现，不是现状）。源行号均指 `33074937`。

R＝`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`；P＝`R/product/energy-factory-formal-f1`。

---

## G0-1 身份与固定件

| 项 | 值 |
| --- | --- |
| 起点 | `feature/ft06-k4f-notification-ui` @ `330749370827d64b39565bf16c8011ead3b5ee76`（K4f 限定终验通过，`R/research/2026-10-22-FT06-k4f-coordinator-acceptance.md`） |
| 本分支 | `docs/ft10-kickoff`，`git switch -c docs/ft10-kickoff 33074937`；[已验证] `git diff --quiet 33074937 -- src tests content project.godot` 为真 |
| 工作树 | tracked clean；既有未跟踪 `.uid`／旧证据辅助物（非本人，不清理） |
| 合同 | v0.2.1 `R/research/2026-10-19-FT06-FT10-outline-v0.2.1.md` [已验证] 70,758B／`1caad9a5d7404f905290d3eea81ea9e5e090b61cc4228d205775a82d33d2c57d`，与采用记录一致 |
| FT-01 | `R/research/2026-10-14-FT01-formal-content-contract-v1.0.0.md` [已验证] 49,640B／`c8053d6d9979d04b8c3d24e5eb733b8b69b306002febc12355ffc933e5c52e6c` |
| 五 JSON | [已验证] `content/formal-f1-content-1.0.0/` buildings `d074de16…0572f`、economy-time `03ad6824…6ee5`、fields `bd4fbfd4…7ec12`、reference-cases `4f09c128…886d`、technology `5c5515d6…2980`，与合同 §1 一致 |
| 外部动作 | 无 push／PR／merge／引擎运行 |

---

## G0-2 现状与能力盘点

### 2.1 Tutorial

**持久容器** [已验证·读源]：`model/progress.gd:23-35,65-77` 已有 `world.tutorial={v,completed,skipped,seen_help,guided,resume_id,facts}` 的 v1 默认值，`_tutorial_problems:692-723` 严格校验（ID 有序唯一、`resume_id` 须未完成未跳过且要求 `guided=true`、facts 精确键、`land_marks` 只关联已购包、`layout_flow` 6 条），新轮 `advance_candidate:134-139` 保留 completed/skipped/seen_help/guided/resume_id、重置 facts。容器、校验、跨轮表是 FT-06 K3a 地基，FT-10 直接复用，不重造。

| 能力（合同 §5.1） | 现状 | 依据 |
| --- | --- | --- |
| `Session.tutorial_view()`（含 `saved_completed`、`recommended`、`storage_state`） | **无** | session.gd 无该函数；仅有 `saved_history()`:1108（已存 earned/completed，K4f） |
| `Session.submit("tutorial",[action,subject])`（skip_step/skip_all/resume_step/seen_help） | **无** | `submit:270-318` 的 match 无 `tutorial`，落入 `UNKNOWN_COMMAND` |
| 推荐唯一规则 R1–R4 | **无** | progress.gd 无 recommended 计算 |
| `TutorialUI.review/end_review`（只读复看） | **无** | ui/ 无教程面板 |
| `HelpUI.open/return_to_source` | **无** | ui/ 无帮助面板 |
| 成功保存后教程完成呈现 | **有（K4f）** | `_published:641-672` 生成 `_tutorials`；`take_completions:1099`；`formal_main.gd:184 _completion_notice`；名称表 `formal_main.gd:39-44` |
| 教程元数据候选排队先例 | **部分**：`tutorial_save` 队列种类（图纸桥） | `_run_queued:492`、`_record_save_run:1069-1086`；可作 `submit("tutorial")` 排队/冻结/retry 的形状先例 |

**TUT-01..08 完成逻辑** [已验证·读源]：

| ID | 完成谓词现状 | facts 写入 | 判断 |
| --- | --- | --- | --- |
| TUT-01 首次供电 | **缺** | 无需新 fact；`_count_sales:182-210` 已逐场判 `connected && income_uC>0`（A01 同源） | 可在同一 tick 处理内加一行完成判定，不新增 fact |
| TUT-02 热与维护 | **缺** | 无需新 fact；`_a06_tick:347-371` 在 A06 已 earned 后仍跟踪行（`_earn` 只去重，不提前返回），完成点 `_a06_drop` 可复用 | 来源须排除 aid（已排除）；是否计 auto 见 §5 Q2 |
| TUT-03 科研／升级 | **缺** | `rp_seen`／`upgrade_seen` 仅默认值与校验，**无写入点** | 需 tick（RP）＋command（upgrade）两处提供者 |
| TUT-04 扩建与落位 | **缺** | `land_marks`／`expanded_used` 仅校验，**无写入点** | 需 buy_expansion＋build/move/layout 占用新增 cells |
| TUT-05 自动维护／储能 | **缺** | `auto_enabled`／`stock_changed` **无写入点** | 需 field_switch(auto_maint)＋tick 库存变化 |
| TUT-06 时段／储能 | **缺** | `phase_mask`／`charge_seen`／`discharge_seen` **无写入点**；还要求 seen_help H07/H08/H12 | 依赖 `seen_help` 动作 |
| TUT-07 双场／布局 | **有（K4e/K4f）** | `layout_flow` S→A→E、`_tut07:270-288`、桥 UI 门 | 已限定终验，本任务不重复 |
| TUT-08 后期导览 | **缺** | 只需 seen_help H14 | 依赖 `seen_help` 动作与 H14 内容 |

**§5.1 R1–R4 差距**：全部未实现；`resume_id` 的清除仅 `_tut07:285-286` 一处（TUT-07 完成时）。R4 的“固定 TUT-01→08、跳过 completed∪skipped”与 R3 “resume_id 不回退”都需新纯函数；当前 `completed_of:435` 可复用读集合。

**K3a 容器的已知边界** [已验证·读源]：`progress.gd:16-17` 注释与 `advance_candidate:133-170` 的 kind 只有 `new_round/layout_apply/blueprint_save/tick/command`；没有 `tutorial` 元数据 kind。新增时必须保持“只改三容器、不改币/RP/t/设备/土地/研究”。

### 2.2 Help（H01–H14 与稳定锚）

| 项 | 现状 |
| --- | --- |
| H01–H14 ID | **仅 ID 常量** `progress.gd:24 HELP_IDS`（校验 seen_help 用）；无帮助正文、无帮助页、无 `help/progress/Axx` |
| 合同锚（FT-08 v0.2.1 :358 锁定）`region.field/Fxx`、`ops.field/Fxx/{flow,cash,risk}`、`research.node/T*-*`、`devices/Fxx/{id}/{select,upgrade,repair,sell}`、`layout/{save,apply,confirm}` | **名称不存在于源**。实际控件稳定键为 `page/region/Fxx`（`information_shell.gd:274`）、`page/research/<nid>`（:283）、`page/devices/Fxx/<id>/<action>`（:406,427）、`map/page/<page>`（`formal_main.gd:466`）。语义可映射，但需 FT-10 提供**解析器**（锚→focus_key＋导航调用），不得更名 FT-08 已用键 |
| `ops.field/Fxx/{flow,cash,risk}` | [推断] 运营页有 `show_risks:357`、`events_latest:439`（cash）等入口，但无 per-section 稳定 focus_key；flow/cash/risk 三段定位需在 FT-08 运营页上补 key（触碰 FT-08 文件，串行点） |
| `layout/{save,apply,confirm}` | [推断] `layout_dialog.gd` 有保存/应用/确认按钮，无 `layout/*` 键；需补 |
| `settings/*` | 无（设置面板不存在） |
| 导航可复用 | `activate_card:273`、`research_request:282`、`locate_tech:289`、`choose_device:419`、`device_action:425`、`clear_filters:361`、`restore_focus:340`（按 focus_key 还焦点） |
| `request_anchor(anchor,context)` | **无** |
| 模态与 Esc | `formal_main.gd:1439-1462 _unhandled_key_input` 按 confirm → information → layout（恢复卡不在时）→ dialog/confirm/recovery/history 链处理；**最后一支一次 Esc 同时关闭 dialog/confirm/recovery_results/history 四个**（:1452-1458），不符合合同“Esc 只关最上层”——加入帮助/教程层前必须改成栈式；`_input:1388-1437` 有 Tab 焦点环与 active 判定（history>…>dialog>layout_dlg） |
| 恢复卡／布局确认／交易确认优先级 | 现有：recovery_results 与 layout_dlg 并存时 layout 不吃键（:1446）；K4f toast 在恢复/确认存在时延后（`_completion_notice`）。帮助/教程只读层的仲裁位置**未定义**，需加入同一 active 判定 |
| 焦点返回 | 信息页有 `_information_source_key`（`formal_main.gd:1098`）回源先例；“失效不选邻机”需新逻辑（`choose_device` 对已删 ID 的行为 [待验证]） |

### 2.3 Settings

| 项 | 现状 |
| --- | --- |
| SettingsStore／`settings_view/preview/cancel/save/restore_defaults` | **无**（src 全文无 settings 读写） |
| `settings-<gen>.cfg`／`.pending` 分代 | **无**；可参照 `blueprint_store.gd` 的分代命名、信封 `{payload,sha256}`、≤256KiB 先验大小、pending 不加载、同 writer.lock、链接守卫 |
| SaveRoot／writer token | 有：`save_root.gd:resolve`（`--verification-dir`）、`world_store.gd:140-175` `writer.lock/owner.json` token、`_lock_is_mine`、`_guard`/`_link` |
| 链接检测 | 仅 `DirAccess.is_link`（`world_store.gd:86-90`） |
| **非普通节点（FIFO/socket/设备）识别** | **游戏内无**。仅 Python 启动守卫 `docs/ft02/ft02_launch_guard.py` 在引擎启动前对 `godot.log` 做非普通文件/硬链接数检查（FT-02 §11.1）。合同 §7.3-2 明文：无类型判定 API 证据则**该环境设置持久化不放行**。[推断] Godot 4.7.2 脚本层无 lstat 类 API，须技术适配证据 |
| UI 缩放 100/125/150 | **部分**：仅 CLI `--ui-scale=`（`formal_main.gd:318-336`）；`set_ui_scale:369-378` 覆盖 HUD/view/dialog/layout_dlg；头注释 :5 称“只缩 HUD 和头部条”，信息页/历史/确认是否全覆盖 [待验证] |
| 主题 auto/day/night | **部分**：CLI `--theme=day|night`，否则本地时钟（`_apply_theme:357`，每 1s 检查 :146-149）；无会话内切换 UI、无“恢复自动” |
| 减弱动态 reduced_motion | **无** |
| 窗口 mode/尺寸偏好 | **无** |
| 优先级 会话>CLI>已存>默认 | 仅 CLI>默认两层 |
| 设置失败与世界 HALTED 区分 | 无设置 IO，故无交叉；世界侧 `_save:682` 失败→halted/readonly。实现时设置失败**不得**调用 `_to("halted")` |

### 2.4 12 档／新玩家流程／V10

- **12 档矩阵**（合同 §8.3，与 V08-13 同表）：FT-08 D4 有 1280×720 与 1920×1080@150 离屏截图先例；K4f 统筹 P2-2：**1920@150 为离屏 SubViewport，不是物理 1920**。FT-10 新增层全部未测。
- **默认档保护**：沿 FT-02 启动守卫＋`--verification-dir`＋默认根元数据 canary（FT-06 G0-5 驱动模式）。设置文件新增路径须进守卫与清理白名单（合同 §7.3 末）[合同]。
- **启动/首次玩家流程**：`world.gd:new_world` 直接 v1 进度，`guided=false`（默认不引导）。合同未规定首启是否自动 `resume_step(TUT-01)`；R2 下 guided=false 推荐恒 null——**首次启动引导入口需裁定**（§5 Q1）。
- **V10-01..10 现状**：

| ID | 现状 |
| --- | --- |
| V10-01 首次供电两建序 | TUT-01 谓词缺；建造/自然路径已有 FT-08/FT-06 自测 |
| V10-02 R1–R4、跳过/续看/失败 retry/跨 PID | 全缺（query/submit 未实现） |
| V10-03 八段谓词、T07-C1..C8 | T07 已有 K4e/K4f 证据；其余七段缺 |
| V10-04 维护/热坏隔离档 | A06 来源已有（K4c）；TUT-02 文案/谓词缺 |
| V10-05 12 档 | 新增层未建 |
| V10-06 本地主题时钟/优先级/减弱动态 | 仅 CLI 与时钟主题；其余缺 |
| V10-07 设置故障矩阵 | 全缺；持久化受非普通节点门阻断 |
| V10-08 H01–14、Esc 只关顶层 | 全缺；现 Esc 一次关多层（见 2.2） |
| V10-09 保存退出／设置未存说明 | 世界侧既有；设置侧缺 |
| V10-10 ≥3 首次玩家 | 未安排；agent 不得冒充 |

### 2.5 依赖

| 依赖 | 对 FT-10 | 判定 |
| --- | --- | --- |
| K3a Progress 容器/校验/跨轮 | 教程持久化地基 | **已具备**（复用） |
| K4f 通知 UI／历史／`completed_delta` | 教程完成呈现 | **已具备**；首片必须复用，不另造队列/通知 |
| K4e TUT-07＋桥 UI 门 | TUT-07 | 已具备，不重复 |
| TUT-01..06/08 facts 提供者 | 完成谓词 | 合同 §10 I2 Progress 归 FT-06 主责、FT-10 共用；任务卡 FT-06 “下一步…或 TUT-01..06/08 覆盖”。**归属需裁定**（§5 Q3）；建议 FT-10 片内按段落随教程实施，共享 progress.gd 串行 |
| FT-08 稳定锚/导航/四页 | 帮助定位 | FT-08 D4 限定收口；锚名需解析器＋少量补键（ops 三段、layout 三键），触碰 information_shell/layout_dialog，**须串行**；帮助片前置 |
| FT-06 全量 22/16/6/17/6、自然 F01/F02 | TUT-03..06/08 真实可达、V10-01 自然路径 | 不阻首片（TUT-01/02 只需 F01 起始链）；TUT-04/05/06/08 片前应有对应内容可达证据 |
| FT-04/05 并行 lane（`3269b4db` 15 失/22 NOT RUN） | `forecast_key` 含 `fields`（`operating_step.gd:171-172`，含 `fields[i].ach`） | 首片若只改 `world.tutorial`（顶层）则不进 forecast_key [已验证·读源]；但 lane S1 返修与首片同改共享源时须串行 |
| 设置类型判定 API 证据 | SettingsStore 持久化 | **硬前置**；可先做技术探针（不改产品）或回报阻塞 |
| 美术 A1/A1+A2 用户选择 | 教程/帮助视觉 | 不阻首片（首片无新美术） |

可并行：设置类型判定能力调研（docs/探针，不写共享源）、帮助正文起草（PM/内容侧）、首次玩家日程（统筹）。不可并行：任何触碰 session.gd／progress.gd／formal_main.gd／information_shell.gd／layout_dialog.gd 的片（单写者）。

---

## G0-3 影响面与风险

### 3.1 预计改动面（全 FT-10，按片分摊）

| 文件 | 改动 | 片 |
| --- | --- | --- |
| `model/progress.gd` | `recommended(w)` R1–R4 纯函数；`tutorial` 元数据 kind（四动作转换表）；TUT-01..06/08 谓词与 facts 写入 | T1a 起 |
| `session/session.gd` | `tutorial_view()`；`submit("tutorial")` 分支（状态门、排队、冻结 retry、`TUTORIAL_NO_CHANGE` 不保存）；不调用 `observations.capture_command`（无 CashEvent） | T1a |
| `ui/reasons.gd` | 新原因中文映射：`TUTORIAL_BAD_ACTION/UNKNOWN_TUTORIAL/UNKNOWN_HELP/TUTORIAL_NO_CHANGE/TUTORIAL_ALREADY_COMPLETE` | T1a |
| `formal_main.gd` | 教程面板入口、Esc 栈式化、帮助/教程层加入 active 仲裁、设置面板入口、settings 生效（缩放/主题/动效） | T1b/H/S |
| 新 `ui/tutorial_panel.gd`、`ui/help_panel.gd`、`ui/settings_panel.gd` | 新文件（建议沿 confirm_dialog/information_shell 风格） | T1b/H/S |
| 新 `save/settings_store.gd` | 分代/信封/同锁/守卫 | S |
| `ui/information_shell.gd`、`ui/layout_dialog.gd` | 补 `ops.field/*/*`、`layout/*` 稳定键（FT-08 文件，串行） | H |
| `save/world_store.gd`／`save_root.gd` | 设置名进守卫/白名单；**不改世界提交语义** | S |
| `model/commands.gd`、`model/layout.gd` | 原则上不改；TUT-04 占用新增 cells 判定若需 before/after 对比，放 Progress 侧 | — |

### 3.2 数据／持久化风险

- **原子域分离**：设置文件与世界文件不同原子域；图纸与世界已是非原子（K4e 桥）。设置保存失败只标“仅本次有效”，不得进入 halted/pending（P1 级若违反）。
- **教程元数据写走世界 commit**：`submit("tutorial")` 必须真实保存，失败冻结同载荷 retry（合同 §5.1 状态门）；它会递增世界 seq，但不得改 t/锚/币/RP/field_rev/qk。[已验证·读源] qk `layout.gd:key_doc:362-384` 不含 tutorial/ach；`forecast_key` 不含 `world.tutorial`。
- **只读/跨 PID**：readonly 时持久教程动作拒绝；离开 ready 时 `_to:228-243` 已对全部排队项发拒绝结果（[已验证·读源]），排队的教程动作沿此路径得到明确“未执行”，不当成功；`takeover()`:1161 仅在 readonly/blocked 下重新 `start()`，清桥状态与未取完成提示（K4f P3-4），已存教程状态不丢。
- **默认根/链接/非普通节点**：设置持久化在无类型判定证据前**不可放行**（合同 §7.3-2）；硬链接只能“不写已存在名字”（§7.3-3）。
- **容量**：tutorial ≤8KiB（`MAX_TUTORIAL`）已有校验；TUT facts 均为 bool/位集/≤17 marks，增长有界 [推断]。设置 ≤128 名×16KiB。12 档不涉存档容量。

### 3.3 UI 风险

- 1280×720@150 可读性；1920×1080 物理窗口在本机不可得时只能离屏（K4f P2-2），须分层记录。
- 模态/焦点：现 Esc 一次关四层（`formal_main.gd:1452-1458`）——新增帮助层若沿用会穿透关闭恢复卡/确认，**须先栈式化**；帮助返回不选邻机；toast 在历史/信息页打开时背后更新（K4f P3-6）。
- 恢复/布局/交易/结果卡仲裁：帮助只读可在顶层模态内查看，定位请求最多保留 1 条到关闭后重校验（合同 §6）——需单独仲裁状态，不能复用 `_held`。

### 3.4 验收风险

- ≥3 名首次玩家各 15–20 分钟（V10-10）：需统筹组织；无人员=待验，不得由 agent/PM 冒充。
- 原生/合成/Windows 分列；物理 1920/DPI 未得；性能 INCONCLUSIVE（用户 A）与 24h 风险延续，不写 PASS。
- 引擎运行受 EF-P5-TEST 互斥/一引擎串行；高负载窗口只出功能结论（K4f 先例）。

---

## G0-4 第一片实施建议：**T1a 教程状态／query／submit＋TUT-01/02（模型＋Session，无新面板）**

**选择理由**：三候选中唯一既不被外部硬门阻断、又能复用 K3a/K4f 已收口地基并独立验收的切片。设置片被非普通节点 API 证据门阻断持久化（只能做会话预览，验收价值低）；帮助片需 14 段正文（内容来源待定）＋FT-08 文件补键＋Esc 栈式化，面更宽。T1a 的 `seen_help` 动作同时为后续帮助片准备“已阅读”写入点。

**范围**

1. `Progress`：`recommended(w)`（R1–R4 唯一规则，纯函数，只读已发布 world）；`advance_candidate` 新 kind `tutorial`（`skip_step/skip_all/resume_step/seen_help` 按合同 §5.1 动作效果表，只改 `world.tutorial` 元数据；`TUTORIAL_NO_CHANGE`／`TUTORIAL_ALREADY_COMPLETE` 返回）；**TUT-01** 在 `tick` 处理内（与 `_count_sales` 同一 `connected && income_uC>0` 真值），**TUT-02** 在 `_a06_tick` 同 ID 产电完成点（manual，auto 视 Q2）；完成时清同名 `resume_id`（合同“正常完成当前 resume”）。
2. `Session`：`tutorial_view()` 返回 `{ok,reasons,v,completed,saved_completed,skipped,seen_help,guided,resume_id,recommended,storage_state}`（深拷贝、无副作用、不读 pending）；`submit("tutorial",[action,subject])`：状态门（非 ready 拒绝原因同 `_refusal`）、tick 作业中排队（复用 `_enqueue`，`queued` 非成功）、`World.validate`→`_save`、失败冻结同载荷 `retry()` 一次生效；不调用 `observations.capture_command`。
3. `reasons.gd` 新原因中文映射。
4. 完成呈现**只经 K4f**：TUT-01/02 进入 `world.tutorial.completed` 后由 `_published` 的 `completed_delta` → `take_completions` → `CompletionToast`，名称取 `COMPLETION_NAMES` 现有条目；**不另造队列/通知/状态**。

**不做**：教程面板/复看 UI（T1b）、帮助正文与 HelpUI、锚解析器、Esc 栈式化、设置任何部分、TUT-03..06/08、12 档、首次玩家、性能结论；不改经济/五 JSON/价格/经营规则/保存格式/锁/pending 语义/FT-08 页面。

**合同依据**：v0.2.1 §3.1（tutorial v1 键集、guided/resume_id 关系）、§3.2（唯一入口、未存不通知、失败冻结）、§4（跨轮保留/重置）、§5.1（接口、R1–R4、动作效果表、状态门）、§5.2（TUT-01/02 行）、§8.2 V10-02 及 V10-01/V10-04 的谓词部分；决定 `2026-10-21-ft06-k3a-progress-hook.md` Q1/Q2（最终 validate 前单一适配、每路径一次）。

**预计文件/测试/证据**

- src：`model/progress.gd`、`session/session.gd`、`ui/reasons.gd`（3 文件，无新增 src 文件）。
- tests：新 `tests/formal/ft10_t1a_runner.gd`，至少：
  - R1–R4 全分支（V10-02 原文例：03/04 未完未跳默认 03；`resume_step(04)`→04 即使缺条件；`skip_step(04)` 清 resume→03；`skip_all`→guided=false/resume=null/推荐 null；完成 resume 后按序找下一项）；未知动作/ID、NO_CHANGE 不保存不入队、ALREADY_COMPLETE。
  - 元数据写前后 t/币/RP/field_rev/同配置 qk/`forecast_key` 不变，仅 seq 与 tutorial 变化；无 CashEvent。
  - 状态门：halted/pending/readonly/bankrupt/recovering 拒绝；tick 作业中 `queued` 且一次执行；真实保存故障（沿 V021-01 合法触发夹具）下公开推荐不变、10 次失败 retry 不切换、成功一次切换；失败未 retry 新 PID 只见上次可信状态。
  - TUT-01：两种合法建序首次真实售电→完成；未接通/无收入不完成；退款/救助/单售不完成；未存 tick 内存满足不发 toast，保存后一次（经 K4f）。
  - TUT-02：manual normal 修完→同 ID 产电→完成；aid/thermal/取消/删机不完成；修完无产电不完成；A06 已 earned 时仍可完成 TUT-02。
  - 新轮：completed/skipped/guided/resume_id 保留；跨 PID 一致。
- 回归：ft06_progress、ft06_k4a..k4f、ft04_session、ft05_s1_session、ft07_session/store、ft08_enable、ft08_life、ft08_pub_d、ft08_d1 g1（FT-06 G0-5 列表＋K4 系列）。
- 证据：`docs/verification/evidence/ft10/run-<UTC>-t1a/`，沿 FT-06 驱动模式（启动守卫、sandbox HOME canary、默认根元数据、固定源快照、一引擎串行、SHA256SUMS.json）；报告 `docs/verification/FT10-T1a-tutorial-state.md`。

**时间盒**：实现＋runner 约 2.5–3.5 有效小时，运行与报告约 1 小时；单次派工 ≤5h，超时先保 WIP commit＋交接。[推断，非承诺]

**依赖**：PM/统筹确认本 G0 与 Q1–Q3；起点锚 `33074937`＋本 docs commit（或统筹指定的新锚）；与 FT-04/05 lane S1 返修不得同时写 session/progress。

**风险**

- **P1 候选**：元数据写若误走 `capture_command` 或改 field_rev/qk，会破坏 FT-07/FT-08 语义——runner 必须断言。设置/教程失败误改世界 halted——本片不涉设置，但教程保存失败**应**走世界 halted（它就是世界 commit），需在报告中写清两者区别。
- **P2**：TUT-02 auto 来源口径（Q2）；首启 guided 默认（Q1）影响 V10-01 体验但不影响本片模型验收；排队教程动作在状态离开 ready 时须经 `_to` 得到拒绝结果（runner 断言，`_qres` 的 kind 需能区分 tutorial）。
- **P2**：无 UI 时 V10-02 只能模型/Session 级验收，“玩家可见”部分留 T1b，不得写 V10-02 通过。

**后续片序建议**（供统筹排序，非承诺）：T1b 教程面板/复看/入口（含 Esc 栈式化）→ H 帮助 H01–14＋锚解析器＋FT-08 补键 → T2 TUT-03..06/08 谓词（随 FT-06 内容可达）→ S0 设置类型判定技术探针（可提前并行，docs/探针）→ S 设置（门通过后）→ 12 档＋整合＋首次玩家。

---

## G0-5 待裁定问题

**必须用户决定**

- **U1 首次玩家观察安排**：≥3 名、各 15–20 分钟（V10-10，合同已定人数）——具体人员/设备/时间与 Windows 设备由用户/统筹提供；无人员时 FT-10 只能“待验”。
- **U2 设置持久化无法证明非普通节点识别时的处置**：合同规定“不放行”。若技术探针证明 Godot 无可用 API，是否接受“设置仅本会话有效”进 M2，或要求原生扩展/平台适配（新增依赖/成本）——属范围与成本，须用户定。
- **U3 12 档物理 1920 窗口**：本机无法真实 1920 时，是否接受离屏证据＋FT-11 承接（K4f P2-2 同类）。

**PM／统筹可裁定**

- **Q1 首次启动引导入口**：新档 `guided=false`→R2 推荐恒 null。是否首启显示“开始引导”入口（用户点击才 `resume_step(TUT-01)`），或自动开启？合同“后续开启须显式 resume_step、不能由切页／重开悄悄开启”针对 skip_all 后；新档默认值建议 PM 明确（建议：显式入口，不自动写盘）。
- **Q2 TUT-02 来源**：合同 §5.2 “A06 同源的正常自费修完”——auto 维护也由玩家资金支付，A06 计 manual|auto。TUT-02 是否同计 auto？（建议：同 A06，manual|auto，排除 aid/thermal。）
- **Q3 TUT-03..06/08 谓词归属**：合同 §10 I2 Progress 归 FT-06、I4 教程脚本归 FT-10；FT-06 任务卡把“TUT-01..06/08 覆盖”列为候选下一步。建议统一归 FT-10 按片实施（同执行者、共享 progress.gd 串行），FT-06 不再单列，避免双源。
- **Q4 帮助正文来源**：H01–H14 文案由 PM 起草交执行者，还是执行者依 FT-01/v0.2.1 起草交 PM 审？（建议后者，按合同 §6 表逐条绑定事实来源。）
- **Q5 设置项最终清单**：合同 §7.1 payload 仅 window/ui_percent/reduced_motion/theme_mode；FT-01 §9.2 提到“快捷键查看”。确认快捷键仅只读展示（H13/`settings/keys`），不入 payload。
- **Q6 锚名**：FT-08 已用 `page/*` focus_key；FT-10 以解析器把合同锚映射到现键，而非改名。请确认。
- **Q7 Esc 栈式化**：现 `formal_main.gd:1452-1458` 一次关多层；FT-10 引入帮助层前改为只关最上层，属行为变更（影响 ft07ui/ft08 现有键盘用例），归 T1b 还是单独片。

---

## G0-6 未验项与限制

- 本轮未运行任何引擎/测试；所有“已有”结论来自读源与既往终验记录，未复核运行结果。
- 行号仅对 `33074937`；`[推断]` 项（Godot 无类型判定 API、ui_scale 覆盖面、`choose_device` 对已删 ID 行为、ops/layout 稳定键缺失细节）均待实现前核。
- 不宣称 FT-10 任何 V10 项、12 档、首次玩家、设置持久化或帮助可用；不宣称 FT-06/FT-08/M2 完成。
- 外部动作：仅本分支本地 commit；无 push／PR／merge。
