# FT-10 H：HelpUI＋H01–H11/H14＋锚解析器（交 review）

日期：2026-10-22（Asia/Shanghai；UTC 2026-10-21 21:41 起）。执行者：Claude Opus 5.5（`claude-opus-5-5`），Claude Code session `28e946de-3ccd-4592-a96d-d783eb57538e`；唯一主要执行者。派工：`R/tasks/FT10-H-dispatch.md`。**状态 review：执行者不自我验收；不关闭 FT-10/M2；不写 V10-08 或任何 V10 项通过；H12/H13 不冒充设置可用。**

2026-10-22 S 后续：`settings/ui_scale`、`settings/theme` 已接线到会话级设置面板，H12/H13 正文已更新；H01–H11/H14 及其他设置锚不变。以 `FT10-S-session-settings.md` 为准。

标记：**[已验证]**＝本轮命令/运行实测；**[推断]**＝读源推理未运行；**[待验证]**＝须后续实测。R＝`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`；P＝`R/product/energy-factory-formal-f1`。

## 1. 身份

| 项 | 值 |
| --- | --- |
| 起点 | `feature/ft10-t1b-fix` @ `5d7ec0a3`（T1b-fix 限定终验） |
| 分支 | `feature/ft10-h-help`（`git switch -c feature/ft10-h-help 5d7ec0a3`） |
| 提交 | `b4f9bb3b` feat（5 个产品文件）→ `1267818f` test（仅新 h runner）→ docs（本报告、交接、run 与负控证据） |
| 产品 diff（相对 `5d7ec0a3`） | `formal_main.gd` +321/−4（89,362B／`87ee2059…`）；**新** `ui/help_panel.gd` 329 行（23,056B／`0baf8eaf…`）；`ui/information_shell.gd` +9（27,224B／`17192786…`）；`ui/layout_dialog.gd` +4（46,189B／`726fb50c…`）；`ui/tutorial_panel.gd` +7/−4（12,202B／`e35a611c…`） |
| 不变 | `content/`、五 JSON、`project.godot`、`src/formal/model`、`session`、`save`、schema、经济/价格/经营规则 0 diff [已验证 `git diff --stat 5d7ec0a3..HEAD -- content project.godot src/formal/model src/formal/session src/formal/save` 为空]；T1a `seen_help` 模型写入点原样复用；`page/*` 既有键未改名 |
| 锚 | `e6bfa1bb`→HEAD 13 个声明 src（T1b 的 11 个＋`help_panel.gd`＋`information_shell.gd`） |
| 测试 | 新 `tests/formal/ft10_h_runner.gd` 833 行（38,647B／`4453ca38…`，继承 t1b runner 夹具）；其它测试 0 diff |
| 外部动作 | 无 push／PR／merge |

### scope 变更（派工要求列明）

- **新增 1 个 UI 文件** `src/formal/ui/help_panel.gd`（派工上限 1 个）。
- 触碰 FT-08 `information_shell.gd`（补 `page/operations/flow` 键）与 FT-07 `layout_dialog.gd`（补 `layout/*` 键），均为派工点名的补键；单写者串行。
- 触碰 T1b `tutorial_panel.gd`：复看里的帮助行加“阅读…”（打开该主题帮助），并把“（帮助正文待帮助页接入）”改为“（正文见“阅读…”）”；**保留**原“标记已阅读”按钮与 T1b 断言（见 §8 P2-1）。
- 运行包装 `P2_DELTA` 增加 `help_panel.gd`、`information_shell.gd`（其余三文件已在列）。

## 2. 实现

### 2.1 HelpUI（`help_panel.gd`＋`formal_main.gd`）

- `open_help(help_id="", ctx={})`（HelpUI.open）：入口 **F1**（无修饰键）、状态栏“帮助…”（FOCUS_NONE，同“教程…”）、教程复看帮助行“阅读…”。`help_id` 空时按当前位置选主题：信息页 region→H06、operations→H01（现金明细键→H10、风险键→H03）、research→H04、devices→H02（升级键→H05、维修/取消维修→H03、出售→H10）；布局→H09；恢复卡→H11；通知历史→H14；扩建对话框→H06；教程面板→复看/推荐步骤的首个帮助；确认框按 tag（upgrade→H05、heat_repair/cancel_repair→H03，其余 H11）；HALTED/只读/恢复中→H11；地图有选中→H02，否则 H01。
- context＝`{fid, device_id, source_key}`：信息页打开时取页内场地/设备，否则地图场地/选中；设备不在该场则 0。不使用行号/屏幕坐标。
- 地图输入须 IDLE（BUILD 时先结束建造，只改 UI 状态）；布局草稿输入须 IDLE。
- 面板：左列 14 主题（可滚动、可 Tab）、右侧标题/正文/“已阅读”状态/定位按钮/说明，底部“标记已阅读”“关闭（Esc）”、结果行。
- **只读**：面板不调用 Session；打开/浏览/定位不写世界、不花钱/RP、不推进 tick、不提交经营命令、不改地图选择。
- 模态顺序：打开时 `move_child` 到最上，`_top_modal()` 在 help 可见且其上没有更晚打开的确认/恢复卡时返回 help；Esc 只关 help（栈式化沿 T1b）；Tab 被困在 help 内。帮助打开期间到来的恢复结果卡被抬到 help 之上（恢复结果优先，先被 Esc 关）；K4f 完成 toast 在 help 可见时延后，关闭后一次。
- `return_to_source()`：关闭后若打开前的焦点控件仍在、可见、可聚焦且属于现在的顶层，就还给它；否则回该层安全位置——信息页→**本页标题按钮**（有确认框则其“返回”）、布局→草稿地图（有确认则“返回”）、教程面板→其关闭、确认/扩建→“返回”、地图→地图视图。**从不选邻近设备/下一项/别场**。实现中发现并修复：Godot 4 已释放对象 `== null` 为真，原写法会跳过回退；改用显式 `_help_restore` 标志（H-return-sold 组覆盖）。

**派工“帮助层最后且可关闭”的解释（请 PM 确认）**：合同 §6 写“帮助在顶层模态内可只读查看…Esc 只关最上层帮助…恢复结果卡与布局确认并存时按原优先等待，教程 toast 最后且可关闭”。本实现取：帮助可在任何层之上打开并为顶层（可关闭）；之后到来的恢复结果卡优先压在帮助之上；toast 最后（帮助打开时不弹）。定位请求遇到下方有确认/恢复/扩建/历史/教程面板/布局（页面锚）或信息页（布局锚）时**不穿透**，只保留 1 条（最后一次）到该层关闭后重新校验（§2.3）。

### 2.2 H01–H14 正文

`HelpPanel.BODIES`（UI 文案，非经济/合同真值；不改五 JSON），每条 `SOURCE` 标注依据：

| ID | 依据 | runner 断言的关键事实 |
| --- | --- | --- |
| H01 供电链 | v0.2.1 §6；FT-01 §3.1/§3.3/§9.1 | N1–N4 四段、缺一段全部弃掉 |
| H02 占地与建造 | §6；FT-01 §2.1/§8.1 | L 形、R 旋转、AA–AJ、永久禁建 |
| H03 热／维护／救助 | §6；FT-01 §4/§5 | 100 H、10 寿命秒、5 秒/10 秒、T2-01、救助、不要求故意热坏 |
| H04 科研与优先 | §6、§5.3；FT-01 §3.2/§3.3/§7/附录D | 120 RP、1 RP 时缺 119 RP、需求已满弃电不少赚 |
| H05 单座升级 | §6；FT-01 §2.2 | T1-01/T4-01、×0.8/×1.6 |
| H06 土地与启用 | §6；FT-01 §6 | F01 免费、两段/三段、永久禁建 |
| H07 储能 | §6；FT-01 §2.3/§3.3 | mE、1 E＝1000 mE、不同秒充放 |
| H08 需求／电价 | §6；FT-01 §1/§3.2/附录C | 固定、六个时段、1440 |
| H09 图纸与布局 | §6；FT-01 §8.2 | 两步、确认应用、同一场地 |
| H10 出售与资金 | §6；FT-01 §4/§8.2/§9.1 | 10%、坏 G 退 0、净结算 |
| H11 保存与恢复 | §6；FT-01 §1/§9.1 | 重试保存、8/16/24 小时、知道了 |
| H12 两个时钟 | §6、§7（设置未接入）；FT-01 §1 | 06:00–18:00、1440、“尚未接入” |
| H13 操作与辅助 | §6；FT-01 §8.1/§9.2；T1b-fix T 键 | 350 毫秒、6 像素、M、F1、T、Delete、“尚未接入” |
| H14 内容与版本 | §6；FT-01 §2/§6/§7 | 16 节点、22 设施、6 场、云存档未启用、导览已阅；另显示**已保存**本地进度（`saved_history`＋view） |

- 事实与源码/数据交叉核对：T1-01 120 RP、T2-01、T4-01、T3-02/T5-02 离线上限取自 `technology.json`；阈值 100 H、额外损耗 10、1440/360、退款 0.10 取自 `economy-time.json`；350 ms／6 px 取自 `map_input.gd:16-17`；缩放 75–150% 取自 `grid_basis.gd:8`；右键取消 `field_view.gd:653`；F1 在源与测试中无其它用途（grep）。[已验证·读源]
- H12/H13：**正文先行**；`settings/{display,ui_scale,motion,theme,keys,save}` 一律 `NOT_FOUND`（`SETTINGS_NOT_WIRED`），正文明说设置页本版本未接入、缩放/主题目前只能启动参数或本地时钟。未实现任何 SettingsStore/设置 UI。
- 正文无强迫热坏/付费教学（H03 明说教程不会要求故意热坏；runner 另断言无“付费购买/充值”）。正文未交 PM/内容审，**待审**。

### 2.3 锚解析器（固定映射表）

`formal_main.ANCHOR_TABLE`＋`resolve_anchor(a)`（纯解析与校验，无副作用）＋`request_anchor(a, ctx)->{ok,reasons,deferred}`：

| 合同锚 | 现 focus_key（导航） | 成功 | NOT_FOUND（`why`） |
| --- | --- | --- | --- |
| `region.field/Fxx` | `page/region/Fxx`（既有；区域卡按钮） | 打开/切到区域页并聚焦该卡；**不**启用/进场 | 场地未知 `FIELD_UNKNOWN` |
| `ops.field/Fxx/flow` | **新** `page/operations/flow`（运营页流向正文 Label，FOCUS_CLICK，不进 Tab 环，持焦点时黄框高亮） | 运营页、页内场地＝Fxx（不移动地图场地） | 未知 `FIELD_UNKNOWN`；未启用 `FIELD_NOT_ENABLED` |
| `ops.field/Fxx/cash` | `page/operations/events/latest`（既有“最新明细”，紧邻现金明细） | 同上；不按下按钮 | 同上 |
| `ops.field/Fxx/risk` | `page/operations/risks`（既有“定位风险设备”） | 同上；不按下 | 同上 |
| `research.node/T*-*` | `page/research/<nid>`（既有） | 研究页，滚动到并聚焦该节点（禁用按钮也可聚焦）；**不**研究 | 节点未知 `TECH_UNKNOWN` |
| `devices/Fxx/{id}/select` | `page/devices/Fxx/<id>`（既有列表行） | 设备页、页内场地/设备＝Fxx/id、翻到其所在 64 台页；**不改地图选择** | 设备不存在 `DEVICE_GONE`；不在该场 `DEVICE_OTHER_FIELD`；被当前筛选隐藏 `DEVICE_FILTERED`（提示“清除筛选”） |
| `devices/Fxx/{id}/{upgrade,repair,sell}` | `page/devices/Fxx/<id>/<action>`（既有动作按钮） | 同上，聚焦动作按钮；**不**打开确认/不出售 | 同上；非发电设备 repair `NO_REPAIR` |
| `layout/save`、`layout/apply` | **新** meta `layout/save`、`layout/apply`（`layout_dialog.gd`） | 打开布局草稿（草稿＝现布局，只读）并聚焦按钮；按钮原为 FOCUS_NONE，定位时临时 FOCUS_ALL，失焦后恢复 | — |
| `layout/confirm` | **新** meta `layout/confirm`（布局应用确认 ask） | 仅当应用确认已打开：聚焦其“返回”（安全默认，不确认） | 未打开 `NO_APPLY_CONFIRM`（帮助不替你打开/确认） |
| `settings/*` | —（S 片） | — | `SETTINGS_NOT_WIRED` |
| 其它（含 `help/progress/Axx`、未知动作） | — | — | `ANCHOR_UNKNOWN` |

- NOT_FOUND 时**什么都不打开、不选、不改焦点**（runner 逐项比对页面可见性/页/页内设备/场地/布局/焦点/世界/选择）。
- 下方有阻挡层：`ok:true, deferred:true`，只保留最后 1 条，帮助保持打开并说明；该层关闭后 `_help_frame` 重新 `request_anchor`（重新校验，可能变为 NOT_FOUND，结果写到通知行），不自动应用任何交易。
- 关闭因定位打开的信息页时，焦点回帮助来源的地图入口（若来源是 `map/page/*`），否则回地图。

### 2.4 `seen_help` 显式提交

- 帮助面板“标记已阅读”→ host `_tutorial_action("seen_help", id)`（T1b 同一路径，T1a `submit("tutorial")` 写入点原样）。门控＝T1a `Progress.tutorial_action` 干跑原因（已读→`TUTORIAL_NO_CHANGE`）或 host 的状态原因（HALTED/排队等）。
- 打开、浏览 14 个主题、定位均**不**记录（runner 断言 seq/磁盘/view 不变）。结果文案同 T1b（“已记录 Hxx 已阅读（教程进度已保存）”／“教程进度未保存，可重试…”），同时写到帮助结果行与通知行。
- 不实现 TUT-06/08 谓词；H14 已读不完成任何步骤（runner 断言 completed 仍空）。

### 2.5 T1b-fix P2-1 收口

`_tutorial_result` 的 `skip_all` 成功分支：若保存后 view 的 completed/skipped/seen_help 全空（下次启动卡会再现），文案为“已关闭引导（教程进度已保存）；本次不再提示：目前还没有完成、跳过或已阅读的记录，下次启动若仍无教程记录会再提示，需要时可从“教程…”开始”；有记录时保持 T1b 原文案。不改 schema/T1a 语义。

## 3. 测试（`ft10_h_runner.gd`，真实 FormalMain SubViewport，真 Session/WorldStore）

| 组 | 内容 |
| --- | --- |
| H-open-map/pages/device-action/layout/confirm/tutorial | F1／帮助…／阅读… 从地图（无选中 H01、有选中 H02）、四页（H06/H01/H04/H02）、设备动作键（H05/H03/H10）、布局（H09）、升级确认之上（H05）、教程复看（H02、F1→H01）打开；帮助为顶层、绘制在确认/教程面板之上、焦点在主题；浏览 14 主题；Esc 只关帮助、下层保持、焦点回源；全程 `ro()`（世界字节/已存 seq/选择/场地/地图输入/现金事件数/观察发布 id/教程选择）不变 |
| H-bodies | 14 主题标题/正文＝常量、关键事实齐全、有来源注、无付费教学；H14 已存进度行；H12/H13 settings 锚 NOT_FOUND；H11 无锚有说明 |
| H-anchor-pages / not-found / filter / layout | 上表全部成功与 NOT_FOUND 分支（含 `research.node/T5-03` 滚动入视、禁用研究按钮聚焦、ops flow 高亮/失焦清除、`help/progress/A01`、`devices/…/move`、6 个 settings、筛选隐藏→清除后可定位、layout 临时焦点模式恢复、layout/confirm 以真实 ask 控件＋夹具文本打开时聚焦“返回”且未确认） |
| H-anchor-ui | 点帮助内定位按钮→区域页 F01 卡；关闭该页回帮助来源入口；UI 内 NOT_FOUND（选中 C1 的 repair）说明且帮助不关、选择不变 |
| H-deferred | 确认框之下定位→保留不执行；第二次替换（最多 1 条）；关帮助后仍保留；关确认（未确认）后执行一次并重新校验；保留期间筛选变化→重新校验 NOT_FOUND，什么都不开 |
| H-return-sold / map | 来源设备行在帮助打开期间被**真实单售**（`sell_quote/issue_nonce/apply`）→关闭回本页标题，不选邻机；该锚随即 DEVICE_GONE；地图/入口/被禁用来源 |
| H-esc-* / H-toast-behind-help | 帮助打开时经 host `_open_recovery_results` 到来的恢复卡压在其上、先关；帮助在恢复卡之上打开时先关帮助；帮助在信息页/布局/教程面板之上只关帮助；TUT-01 在帮助打开时保存→无 toast、历史有、关闭后 toast 一次 |
| H-seen / seen-readonly-state / seen-fault | 打开/浏览/定位不记；点击一次保存（`act` 隔离：仅 seq/tutorial 变，t/锚/币/RP/field_rev/devices/fields/qk/forecast_key/observations/cash 不变，无 toast）；再次 NO_CHANGE 不保存；H14 固定序；新 PID 一致；HALTED 下按钮带状态原因、正文可读；保存故障→未保存可重试、10 次失败不切换、成功一次；失败未 retry 新 PID 只见可信状态 |
| H-skip-no-record / with-record | 开始引导→面板跳过全部→新文案（通知行＝面板）、一次保存、隔离（iso_lite）、本会话不再显示卡、新 PID 卡再现；有记录时 T1b 原文案、新 PID 无卡 |
| H-keys | Ctrl/Alt/Meta/Shift+F1 不开；F1 开；Tab×30 不出帮助且覆盖 14 主题/标记/关闭；Enter 切主题；焦点可见；帮助内再按 F1 不叠开；T 不开教程；方向/M/R 不触地图 |
| H-geom-* | 1280×720@100、@150、1920×1080@150（离屏 SubViewport）：14 主题逐个——框在窗内、Label 不裁切、**正文完整在可视区（无需滚动）**、按钮与定位按钮在窗内、焦点可见；另测信息设备页之上 |

## 4. 证据

### 4.1 受保护 run

`docs/verification/evidence/ft10/run-20261021T220333Z-h`，快照 `1267818f`（feat＋test），驱动＝T1b-fix `ft10_run.py` 复制，仅加 `h`／`hshot`／`parse-h`、`P2_DELTA`＋2 文件、canary 文案（`drivers/ft10_run.py` `c3bbda81…827f`；guard 不变 `9c969b4d…9330`）；prepare→13 parse→20 headless job→6 LIFE→12 窗口 job→final，一引擎串行（UTC 22:04:00–22:12:10）。[已验证]

| 项 | 结果 |
| --- | --- |
| final | **PASS**；51 结果＝expected 精确集合（13 `PASS (compile only)`，38 `PASS`）；`declared_failures:null`、`superseded:null` |
| 合计 | 38 job **27,360 checks／0 failures** |
| 关键 job | h **610/0**（`h-01/result.json` 96,201B／`935714b2…13bb8`）、hshot **93/0**＋12 PNG、t1b 219/0、t1bshot 30/0、t1a 267/0、k4f 137/0、ft07ui 19,854/0、ft08en 133/0、ft08sale 319/0、m1 766/0、d1g1 373/0、pubd×8 与 LIFE×6 全 0 失败 |
| 保护 | `input_unchanged:true`、`changed_files:[]`、默认根 metadata 与 OS 监视路径一致、HOME canary 前后通过；process gate 104 个均 `games:[]` |
| 负载 | loadavg 12.85→29.01（prepare→final gate），非低负载，仅功能结论 |
| SHA256SUMS | 2,498 文件（排除 source/、inputs/、.godot、__pycache__、canary 目录、符号链接）／`SHA256SUMS.json` 409,639B／`d86868c2…1473`；`final-integrity.json` `b46b4f12…1964` |
| 旧证据 | 已提交 run 0 diff（`git diff --name-only 5d7ec0a3 -- docs/verification/evidence` 仅本 run 与负控目录） |

- ft07ui 检查数 19,854（T1b-fix 19,449）：该 runner 循环数随运行时状态浮动，0 failures 为判据。ft03 UI runner 既有 2 处失败（T1b 报告已记）不在回归集，未复跑。

### 4.2 变异负控（/tmp 预跑，证据已提交但非受保护 run）

`docs/verification/evidence/ft10/h-mutations-20261021T2201Z/`（`mutations.py`、`mutations.json`、每变异 `result.json`、未变异 `prerun/result.json` 610/0、README）。每个变异只改 `formal_main.gd`，runner 不动；**8/8 被杀**：

| 变异 | 改动 | 失败数（/610） | 失败组 |
| --- | --- | --- | --- |
| M1 锚失败选邻机 | DEVICE_GONE 时改取本场首台 | 1 | H-return-sold |
| M2 打开帮助即 seen_help | `open_help` 末尾提交 seen_help | 26 | H-open-*、H-seen、H-keys 等 12 组 |
| M3 帮助写世界 | 打开帮助时提交 priority 命令 | 16 | H-open-*、H-anchor-ui、H-deferred 等 9 组 |
| M4 Esc 关多层 | 关帮助后再关其下层 | 7 | H-esc-layers、H-open-confirm、H-open-tutorial 等 |
| M5 return_to_source 丢失 | 有效来源也不还焦点 | 5 | H-open-device-action、H-open-tutorial、H-return-map |
| M6 不延后定位 | 阻挡层判定失效 | 1＋runner 中断（603 checks） | H-deferred |
| M7 P2-1 旧文案 | 去掉无记录分支 | 1 | H-skip-no-record |
| M8 帮助不在顶层 | `_top_modal` 不返回 help | 51 | 13 组 |

等价说明：M1 只被“真实单售后定位”杀（`devices/F01/999` 因无 id 可替代仍 NOT_FOUND，属变异实现局限，不是漏测：真实已删设备组会失败）。无 sandbox-exec／process gate；只作负控辅助。

## 5. 截图

hshot（受保护 run 窗口模式，离屏 SubViewport 截图，**非物理窗口/非物理 1920**）：`run-20261021T220333Z-h/hshot-01/screens/` 12 张：1280×720@100、@150、1920×1080@150 各 H03、H13（最长正文）、H14、信息设备页之上 H02。执行者目视 1280×720@150 H13 与 1920×1080@150 设备页之上 H02：正文完整、焦点框在当前主题、1280@150 主题列表可滚动（H01/H02 滚出顶部，属列表滚动）。尺寸/SHA/正文见 `hshot-01/shots.json`。

## 6. 未验证／推断／限制

- **声明门**：不写 V10-08 通过——只完成 H01–H11/H14 正文与可定位、Esc/返回的本片部分；H12/H13 设置部分、设置锚、12 档主题/125% 全档、首次玩家均未做。
- 正文是执行者依 FT-01/v0.2.1 起草（G0 Q4 建议路线），**未经 PM/内容审**。
- `help/progress/Axx`（合同 §6 帮助“进度”页）未实现，当前 `ANCHOR_UNKNOWN`；H14 内联显示已保存进度计数作为替代说明 [待 PM 裁定]。
- `layout/confirm` 成功分支用真实 ask 控件＋夹具文本（未走真实报价应用流程），只证明解析/聚焦，不证明应用流程。
- 帮助在“恢复中/只读/破产”状态未专门测（HALTED 已测）[推断：open_help 只依赖有世界，按钮门控走同一 `_tutorial_blocked`]。
- 1920×1080@150 仅离屏；物理 1920/Windows/native/DPI/性能/24h 未测；高负载窗口只作功能结论。

## 7. 自查 P1／P2／P3（供复核）

- **P1**：无已知。
- **P2-1**：教程复看帮助行仍保留直接“标记已阅读”（T1b 既有、断言未改），玩家可不打开正文就确认；现在正文一键可达（“阅读…”）。是否改为“只能在帮助面板确认”需 PM 裁定（会改 T1b 断言）。TUT-06/08 接谓词前建议定。
- **P2-2**：派工“帮助层最后”的解释（§2.1）需 PM 确认；若要求帮助不能盖在确认/恢复卡之上，需改为只在无高优先层时打开。
- **P2-3**：`ops cash/risk` 映射到既有按钮（不是段落）；`flow` 是可点击聚焦的 Label（不进 Tab 环）。键盘用户在运营页无法 Tab 到 flow 段，只能经帮助定位或鼠标。
- **P3**：`HELP_TITLES` 在 `tutorial_panel.gd` 与 `help_panel.gd` 各一份；定位暂存请求不随 takeover 清除；BUILD 时打开帮助会结束建造模式（只 UI）；信息页打开后首 0.2 秒“重试保存”按钮可见（FT-08 既有 `_refresh` 节流，见 1920 截图背景，非本片改动）；`_help_frame` 每帧常数开销；T 的可发现性已写入 H13，但 H13 本身要经 F1/帮助…进入。

## 8. 时间与检查点

UTC 21:41 开工，22:12 受保护 run final PASS（约 31 分钟，核心 HelpUI/锚解析绿），未触 3h 检查点；无 WIP 提交。

## 9. 下一步

PM（Codex）复核：独立读 `b4f9bb3b`／`1267818f` 与 run 证据，重点核锚表与 NOT_FOUND 不选邻机、deferral 与模态解释（P2-2）、seen_help 只显式提交、正文事实与来源（内容审）、P2-1 教程行直接确认 → 统筹终验。之后：S0/S（settings 锚与 H12/H13 设置部分）、T2（TUT-03..06/08；TUT-06/08 依赖本片 seen_help 正文）。本分支不合并、不 push。
