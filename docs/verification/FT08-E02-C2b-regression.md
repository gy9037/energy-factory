# FT-08 E02 C2b-regression（固定 job 19383／0 PASS；交 review）

执行者：开发-Codex（临时接替 Claude）；登记模型 **GPT-6.1-Sol xhigh**，session **term_0facade5-de10-4e10-928c-00c1d2e35a05**（运行时档位无独立核实字段）。本报告为执行者证据交付，不代 PM／独立验收。

**固定 regression job：19383 检查／0 失败，final PASS。** 本轮只跑该 job，产品／测试／popup 均未改。实际动态覆盖 **7／10 方法**；new_round／retry／takeover 未执行，不能把新轮确认框导航当成新轮提交。**Stage C 继续保留、Stage D 未启动**；matrix 的 popup FAIL 不变。

## 1. 固定输入与授权边界

新 run：[run-20261019T121926Z-e02-c2b-regression](evidence/ft08/run-20261019T121926Z-e02-c2b-regression/README.md)。

Source 为 **0cf3dcb6c2e831df11a3bc120ead2a4aca3e8b66**，git archive 固定源，**零 overlay**。ft07_e02_runner.gd 等于夹具提交 **87a7790ba31fc4dfe370a2b778549ec1a40a0db7**；UI runner／observer 等于 **f1b638c16a393fdb7bca84bf4966b4c434adb5e4**。103 个 src／tests／content 文件与固定源逐字节相同，实际快照前后不变。

| 文件 | SHA256 |
| --- | --- |
| src/formal/formal_main.gd | 03edd26ead59330a69bc622105310aec637928861486752db1c6c359cddd9abb |
| tests/formal/ft07_recording_session.gd | 0b230a2e9f8140d1294eb31d844274457486c96d2cb653714ead4a0701c1841b |
| tests/formal/ft07_ui_runner.gd | f06c657c47438edbcaec98fd63aec3f3bae92041e155f69f3198e813574d1ccf |
| tests/formal/ft07_e02_runner.gd | 411804cc039da795731ae94069c38cb07999973437111e68204a8111fc65e625 |

新驱动只提供 regression 运行分支（另有 prepare／check-only parse／final），引擎实际参数 **--headless --job=regression**；不提供 qc／matrix／all／legacy 运行入口。测试使用真实场景与 Session、合成键鼠事件／注入时钟，**不声称原生、真人或 Windows 验证**。

[source-binding](evidence/ft08/run-20261019T121926Z-e02-c2b-regression/source-binding.json)、[fixed-input](evidence/ft08/run-20261019T121926Z-e02-c2b-regression/fixed-input.json)、[actual argv](evidence/ft08/run-20261019T121926Z-e02-c2b-regression/regression-01-argv.json)及 README 绑定源码、驱动、引擎、guard 与实际命令。采用依据仍为 [E02 v0.2.1 采用记录](../../../../decisions/2026-10-19-ft07-e02-tab-expectation-v021.md)及 C1／C2a 已交源；未改变合同或 popup 判据。

**开跑前发现的范围边界已报统筹**：固定 regression 入口只调用 e01／e02／e02_navigation／e02_nav_matrix／e02_guards，不调用 legacy D01–D04／完整 fit／s8_new_round。实际 retry 与新轮提交位于后者。[job-scope](evidence/ft08/run-20261019T121926Z-e02-c2b-regression/job-scope.json)保存固定源摘录。本轮遵守明确的 regression-only，不用 overlay／改入口／另跑 legacy 补出覆盖；未覆盖项另列，待后续明确派工。

## 2. 执行结果

prepare **PASS**；parse-regression-01 **PASS（check-only，非功能检查）**；regression-01 **PASS**；final **PASS**。引擎记录 **97,270ms**，外层进程 **102.383s**，正常退出 0；stderr 无错误、无脚本／解析错误、无 watchdog。

| 原始分组 | 检查／失败 | 实际覆盖 |
| --- | --- | --- |
| C2 setup | 3／0 | scratch／内容前置 |
| E01 | **27／0** | 完整既有 E01：主图拖动阈值／偏移／旋转、拖中键仲裁、合法／非法释放、取消／离图及 125% 地图缩放边界 |
| E02 | **39／0** | 完整既有 E02：地图光标、逐格选择／键移、采用的五节点 Tab 环、布局模态 Tab／草稿键鼠、主确认框 Tab／箭头／Esc |
| E02 K | **3838／0** | UI100／150，empty／unselected／selected／readonly 四上下文；五节点正反环／互逆、四页回来源、页内切换仍回原来源、连续回地图及恢复光标选择 |
| E02 NAV-05 | **15270／0** | UI100／150；四入口／四页 × M／R／Esc／Enter／四箭头；研究／单售确认中性键、取消及真实正向提交 |
| E02 GUARD | **205／0** | PRESS_DEVICE／MOVE_PREVIEW／KEY_MOVE／PAN 中 Tab 不夺焦点；Control focus-exit、无焦点 IDLE 守卫、echo Tab、Space 不粘滞 |
| observer final gate | 1／0 | 全部 mount 绑定／health／entry-exit 硬门 |
| 合计 | **19383／0** | **仅固定 regression job 通过，交 review** |

原始 [result](evidence/ft08/run-20261019T121926Z-e02-c2b-regression/regression-01/result.json)、[nav-key-events](evidence/ft08/run-20261019T121926Z-e02-c2b-regression/regression-01/nav-key-events.json)、[nav-request-baselines](evidence/ft08/run-20261019T121926Z-e02-c2b-regression/regression-01/nav-request-baselines.json)、[observer-runs](evidence/ft08/run-20261019T121926Z-e02-c2b-regression/regression-01/observer-runs.json)保留。

本轮 **3284 条常规导航事件**记录键码／down-up／前后状态／trace 区间／允许与实际根；**176 个 required mount** 全部实际绑定 RecordingSession 与真实 Session 基类，health=true、无缺 exit／溢出／失联。K-readonly-100／150 由独立真实 writer 持锁、UI Session 正常进入 readonly；不是手设状态。GUARD 的 focus-exit 是 Control 层，**不是操作系统窗口失焦**。

原 E01/E02 保留既有 fixture／focus 操作；新增 K／NAV／GUARD 按其固定路径使用实际 boot／键盘事件。没有为获得通过注入新的焦点跳转或替换断言。旧 input-c3 469／1 的原 run 未改；本次不是 legacy 全量重跑，不将旧整轮失败改成 PASS。

## 3. 十包装静态与本轮动态方法覆盖

[method-coverage](evidence/ft08/run-20261019T121926Z-e02-c2b-regression/method-coverage.json)直接从原始 request-trace 的 mount／record 外壳解包统计，按 **mount＋call_serial** 复核 **53 entry／53 exit** 及 method／root／origin／queue_id／accepted_root_id 配对，未改原 trace。

| 方法 | entry／exit | 本轮实际角色 |
| --- | --- | --- |
| submit | **5／5** | 3 次 move（原 E01/E02，记录 origin=setup）；2 次真实研究确认（origin=ui） |
| layout_issue_nonce | **18／18** | 真实 sell_issue_nonce 下的 layout 子调用 |
| layout_drop_nonce | **4／4** | 真实 sell_drop_nonce 下的 layout 子调用 |
| layout_apply | **2／2** | 真实 sell_apply 下的 layout 子调用 |
| sell_issue_nonce | **18／18** | 单售确认打开，UI 顶层根 |
| sell_drop_nonce | **4／4** | Esc／Enter 取消单售确认，UI 顶层根 |
| sell_apply | **2／2** | UI100／150 各一次真实确认出售，#1 实际消失，UI 顶层根 |
| new_round | **0／0 — 未执行** | 只打开／取消主新轮确认框，没有提交新轮 |
| retry | **0／0 — 未执行** | legacy D01／D04 保存故障／恢复路径未被固定 job 调用 |
| takeover | **0／0 — 未执行** | readonly 导航已测，未执行接管 |

十个固定包装源码各有 **1 处真实 super 调用**；本轮仅 **7 种方法动态覆盖**，不能把 OBSERVED_METHODS 声明列表写成全覆盖。原 E01/E02 的 3 次 move 沿用观察器初始 setup 标签，**保留原标签，不伪称 ui 事件归属齐全**；新增 NAV 的 50 次 entry（含子调用）为 ui。顶层根共 29 个，子调用 24 个；没有 queue 来源。

5 次 submit 中 4 次成功、1 次真实 **OCCUPIED 拒绝**，原错误返回有记录且对应 E01 非法释放判据通过；这是预期拒绝，不是测试失败。其余 nonce／apply 返回均 ok=true。NAV 正向研究实际解锁 T1-01，单售实际出售 #1；取消路径保留独立 drop 根和 layout 子调用。

本轮没有执行 QC 既有队列／自然 drain／HALTED，未复跑十包装校准，也没有重注入 C2a 故障门反例；这些沿用旧 run 的已交证据，不重复计数。request-calibrations 及 QC／matrix 专属数组为空占位，不能算覆盖。

## 4. 保护、保留与归档

prepare／编译／regression 前后及 final 互斥检查均无 Godot／Energy／EF-P5-TEST；真实 App 路径、固定 FT02 guard、sandbox-exec、独立 verification／scratch／日志。HOME 身份不改，子进程 HOME 读写边界与自有 canary 的 read/write 拒绝验证通过。默认档只核元数据，不读内容；默认根及 watched OS 路径元数据相同，固定源／不可写输入 hash 不变、进程已结束。

执行前后重算旧 **732 个索引成员**保持原字节，包括 matrix 的 205 项新证据／120 图／原 FAIL、QC 首轮 FAIL 与 r2 PASS、C2a 四类 NOT PASS、C1／Stage C 原失败。未改旧报告、旧索引或 popup 产品／测试。

新证据保留 raw result／stdout／stderr／argv／trace／观察健康／fixture 保存／保护记录，并提供派生 summary 与 audit；新 SHA256SUMS.json 逐文件列 hash。可再生成的 source／inputs／.godot／__pycache__ 不归档，固定提交／manifest／缓存绑定保留重建边界；不得在当前 run 原地覆盖重跑。

## 5. 交接与未完成项

**已完成**：固定 regression job 五组、观察总门、隔离／互斥／保护、真实方法统计与旧证据保留。产品／测试／观察器零改动，仅新增本报告及新 run，交 review。

**未完成／未验证**：

- 本轮未调用 legacy 实际 retry／new_round，takeover 同样未验；若要求这些方法的动态补测，需要另行限定旧方法／job 范围，不能由本次 PASS 掩盖。
- matrix popup 唯一失败保持原 FAIL，定点复核由统筹另行安排；本轮没有修改或运行 popup。
- 原生／真人／Windows、OS 窗口失焦、完整 legacy D01–D04／fit／S8 均未跑；没有新截图任务。
- **Stage C 未宣布通过，Stage D 未启动，无 M2 导出。**

协作结果：范围差异在运行前已报明，按固定源／唯一 job 执行，实际与未执行分列、未扩跑或改测试。此次为结果通知；下一步是统筹安排本报告复核及明确未覆盖 legacy 方法的后续范围。
