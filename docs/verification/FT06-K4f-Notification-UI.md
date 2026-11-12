# FT-06 K4f：正式通知 UI 与完成呈现

2026-10-22（Asia/Shanghai）。执行者：Claude（Claude Code，模型 `claude-opus-5-5`）。**交 PM 验收→统筹终验；执行者不自我验收。** 不关闭 FT-06、不宣称 M2；不做 TUT-01..06/08、A07、FT-10。

标记：[已验证]＝本轮运行/读源核对；[推断]＝读源推理未独立运行；[未验证]＝未执行。

依据：派工 `R/tasks/FT06-K4f-dispatch.md`；合同 `R/research/2026-10-19-FT06-FT10-outline-v0.2.1.md` §3.2（成功保存／通知、失败／retry／重开进程两行）、§5.2（TUT-07 行、图纸来源桥及定序里的 UI 串行要求）、§6（恢复中不弹教学确认、教程 toast 最后且可关闭）；`R/research/2026-10-14-FT01-formal-content-contract-v1.0.0.md` §7（A01–A06 名称）；K4e 统筹终验 `R/research/2026-10-22-FT06-k4e-coordinator-acceptance.md`、PM 首验 `…k4e-review.md` P2 #1/#2、P3 #2/#5。R＝`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`；P＝`R/product/energy-factory-formal-f1`。

## 1. 身份

| 项 | 值 |
| --- | --- |
| 分支 | `feature/ft06-k4f-notification-ui`，起点 `feature/ft06-k4e-tut07` @ `5fda8540`；无 upstream／push／PR／merge |
| 提交 | `54905783` feat(ft06) 产品；`9a7c1dcf` test(ft06) K4f runner；`f38a5bf4` test(ft06) K4d UI 断言迁移；docs 提交 |
| 产品 diff（相对 `5fda8540`） | 4 文件，均在派工白名单内：`formal_main.gd` +128/−12、`model/progress.gd` +17、`session/session.gd` +60/−1、`ui/layout_dialog.gd` +42/−6 |
| 测试 diff | 新增 `tests/formal/ft06_k4f_runner.gd` 576 行；`ft06_k4d_runner.gd` +5/−4（见 §5 迁移） |
| 未改 | 经济/价格/五 JSON/schema/世界顶层字段/保存周期/锁/pending 语义/合同/旧证据；无新 UI 文件、无新美术或第三方资源 [已验证·git diff] |
| 验收 run | `P/docs/verification/evidence/ft06/run-20261021T183051Z-k4f/`（snapshot `f38a5bf4`） |
| 驱动 | 复制 K4e `ft06_run.py`：新增 headless `k4f`、`parse-k4f`，及窗口 `k4fshot`（同 runner `--job=shots`，用于真实渲染截图）；`P2_DELTA` 集合不变（K4f 只动已列的 4 个文件，注释说明）；guard SHA 不变 |

## 2. 实现 [已验证·读源＋测试]

### 2.1 Session：同一生产点、同一消费者（`session.gd`）

- `_published`（`:641`，仅在 commit 成功后被调用）在 K4d 成就 delta 之后，以同样方式计算教程 delta：`Progress.completed_delta(_saved_completed, 已发布 world.tutorial.completed)` 去重入 `_tutorials`、按 TUT-01..08 排序，`_saved_completed` 更新为已发布集合。加载已存档时 `_saved_completed = completed_of(world)`（只读已存集合，不重放）；`start()` 清空。
- `take_completions()`（`:1099`）：一次取走 `{achievements, tutorials}`——formal_main 唯一消费者只调它；K4d 的 `take_achievements()` 保留（测试兼容，只取成就）。没有第二条通道或第二个消费者，也不碰 FT-08 的队列。
- `saved_history()`（`:1108`）：最近一次可信已存世界的 earned/completed 副本（不读未存内存）；上界即 ACH_IDS 6、TUT_IDS 8。不新增世界字段或持久日志。
- `tutorial_bridge(field)`（`:1116`）：最近一次桥记录 `{status, receipt}`。`save_blueprint`/`_record_save` 每次返回时写 `_bridge`；排队记录执行时同样更新。查询时：`queued` 但队列里已无 `tutorial_save`（离开 ONLINE 被拒）→ `unrecorded`；`pending` 但已非 HALTED 或冻结候选已清（模型故障/只读/重开）→ `unrecorded`；冻结的桥候选经 retry 成功提交时，`_published` 把 `pending` 改为 `saved`。
- `progress.gd:435/443`：`completed_of`、`completed_delta`（与 K4d `earned_of`/`earned_delta` 同形）。

### 2.2 正式通知呈现（`formal_main.gd`）

- **追加式 toast 行** `CompletionToast`（状态栏上方，只在有内容时显示）：`成就已达成并保存：A01 接通第一条供电链、…` 一行、`教程完成并保存：TUT-07 双场／布局` 一行（教程行在最后），右侧“知道了”关闭。新取到的 id 与已显示的合并（按 A01..A06／TUT-01..08 稳定排序，天然 ≤6／≤8）。**不再写 `notice`**：命令/恢复/布局结果的 notice 行保持原样，toast 也不被后续 notice 吞掉。
- **时机** `_completion_notice`（`:184`）：沿 K4d 条件，只在 ready/bankrupt/readonly 且确认框、布局弹框、扩建框、恢复结果卡都未打开时取队列——恢复中延后到 ready，结果卡/交易确认存在时 toast 最后出现。通知只读 Session 队列；不回写 world、不补存、不发奖励。
- **通知历史** 状态栏右侧“通知历史…”按钮→复用现有 `ConfirmDialog` 实例 `NotificationHistoryPanel`（不新增 UI 文件），列 `saved_history()`：成就（已保存 n／6）、教程（已保存完成 n／8），空集显示“暂无”；打开不重放 toast、不改游戏；Esc/关闭按钮关闭。面板底色设为不透明以保证可读。
- **名称表** `COMPLETION_NAMES`（`:40`）：纯 UI 呈现 ID→短名。A01–A06 取 FT-01 §7 表；**TUT-01..08 取 FT06/FT10 合同 v0.2.1 §5.2 表**（FT-01 §7 只有成就，没有教程名称——与派工“名称只来自 FT-01 §7”字面不完全一致，交 PM 裁定）。未知 ID 回退显示 ID。不改五 JSON、不作为经济/合同真值。

### 2.3 TUT-07 图纸桥 UI 串行门（`layout_dialog.gd`）

- `bridge_waiting()`（`:1075`）：只读 `Session.tutorial_bridge(本对话框场地)`，状态为 `queued`/`pending` 时为真——**按场地**限定，只串行化该引导流程；无桥记录、其它场地、`saved`/`same`/`unrecorded` 均不阻断，普通布局应用与经营队列顺序不变、无经济门槛。
- `_apply_block()`（`:600`）在“交易待重试”之后、状态原因之前返回 `图纸已存，教学记录处理中；结果明确后再应用`：“应用到游戏…”按钮禁用。`_confirm_apply()`（`:765`）在签发 nonce 前再查一次（绕过按钮直接确认也被拒，不签发、不应用）。
- 图纸消息的教学注记随桥结果实时更新（`_refresh_bridge_note`，`refresh_status` 每次调用；只在消息仍是该次保存消息时替换）：`queued`/`pending`→“处理中；结果明确后再应用”（pending 另注“记录保存失败，重试保存后才明确”）；`saved`→“布局教学已记录”；`same`→“已有记录（无需重复）”；`unrecorded`→“教学记录未保存／未记录：现在应用不会计入布局教学（TUT-07），可之后重新保存图纸再应用”。这同时收口 K4e P3 #2（排队后消息不更新）。

## 3. 测试（`tests/formal/ft06_k4f_runner.gd`）

| case | 要点（派工测试项） |
| --- | --- |
| K4f-names（6） | A01/A06/TUT-07 名称；A07/TUT-99 回退；14 个 id 全有名称且只有这些；toast 文案成就在前教程在后；合并稳定去重、8 上界；`completed_delta` 顺序；`completed_of` legacy；历史行计数/名称/“暂无” |
| K4f-queue / untaken（1、2、5） | 真实 S→A→E：内存完成未存→无通知、历史无；保存后 `["TUT-07"]` 一次（同批 A03 按序）；取后空；后续 31 次 tick 的保存不重复；多次保存未取→队列仅一条；队列 ≤8/≤6 |
| K4f-fault-E / bridge / dropped / queue-refused（3） | E 保存点写故障：冻结含 TUT-07、盘无；冻结时与 5 次失败 retry 均无通知；成功 retry 一次；之后无。桥记录保存失败：`pending`、receipt＝真实保存、F02 无桥；失败 retry 仍 pending；成功 retry→`saved`、stage saved、无完成通知。冻结记录被模型故障清→`unrecorded`。作业中排队的记录被恢复触发拒绝→`unrecorded`，拒绝结果进命令结果 |
| K4f-reload / unsaved（4） | 新进程：无 toast 重放、历史＝已存世界（earned＋TUT-07）、之后保存仍无；仅内存 A01 不进历史 |
| K4f-recovery（5） | applied 已存后 3700 s 补算：批提交完成 TUT-07，ready 后一次、之后空 |
| K4f-ui / deferred / recovery（7） | 真实 FormalMain 1280×720：E 未存无 toast；真实命令（改优先级）提交完成→notice＝“已改为科研优先”且 toast 同时含 TUT-07/A03 名称、教程行最后、在状态栏上方不重叠、窗口内不裁切；下一条命令 notice 不吞 toast；后续保存 toast 不变不重复；关闭后不再出现、notice 保留；历史面板含名称、world/保存代不变、不重放、Esc 关闭。结果卡打开时保存→toast 等卡关闭后才出现。补算 3700 s：恢复中从未显示、ready 后先恢复结果卡、关卡后才出 toast，恢复 notice 保留 |
| K4f-gate-queued / pending / unrecorded（8） | 真实对话框：无保存时不门控；作业中保存→`queued`、按钮禁用＋等待文案、消息“处理中”；绕过按钮直接确认→不签发 nonce、仍 idle、等待文案；作业结束记录→`saved`、门解除、消息更新为“已记录”，随后引导应用→applied。记录保存失败→pending/HALTED、门文案优先于状态原因、消息含“重试”；失败 retry 仍 pending；成功 retry→saved/ready、门解除、消息更新。排队记录被拒→`unrecorded`、消息“未保存／未记录…不会计入”、不门控、flow idle |
| K4f-shot-*（7，窗口 `k4fshot`） | 1280×720@100% toast＋命令 notice 同屏；1920×1080@150% 通知历史（重开不重放 toast、面板/文字/关闭按钮在窗口内不裁切、历史按钮在窗口内）；另 1280×720@150% toast＋notice。PNG＋SHA 记录于 `k4fshot-01/shots.json` |

**负控（变异，`/tmp` 预跑 headless k4f，非提交证据）**：

| 变异 | 结果 |
| --- | --- |
| M1 通知早于 commit（`take_completions` 从内存世界算教程 delta） | 11 failures |
| M2 保存后不更新 `_saved_completed`（失败/保存重复） | 7 |
| M3 toast 合并不去重（队列越界） | 2 |
| M4 toast 写入 notice（覆盖 command notice） | 2 |
| M5 `_confirm_apply` 不复查门（绕过 UI 门） | 2 |
| M6 `_apply_block` 不查门（按钮不门控） | 2 |
| M7 retry 提交冻结桥候选不改 `saved` | 3 |
| M8 历史从内存世界取 | 2 |
| M9 toast 不等恢复结果卡 | 2 |
| M10 Session 队列去重去掉 | **0（等价）**：`_saved_completed` 只增不减，delta 本身不会重复入队，去重是冗余防御（与 K4d 同理）[已验证·读源] |

## 4. 新 run 结果（`run-20261021T183051Z-k4f`）

| job | 结果 | checks／failures |
| --- | --- | --- |
| parse ×10（ft06/k4a–k4f/life/pubd/d1） | PASS (compile only) | — |
| **k4f**（headless） | PASS | **137／0** |
| **k4fshot**（窗口，截图） | PASS | **23／0** |
| k4e／k4d／k4c／k4b／k4a／ft06 | PASS | 118／59／92／97／80／351，0 |
| ft03mb／ft04s／ft05s1s | PASS | 397／176／247，0 |
| ft07m／ft07s／ft07st／ft07ui | PASS | 205／280／720／19,649，0 |
| ft08en／ft08sale／m1 | PASS | 133／319／766，0 |
| LIFE ×6（窗口，真实 Main 场景含新 toast 消费） | PASS | 131／196／70／83／60／87，0 |
| pub_d ×8（窗口） | PASS | 1,087／0 |
| d1 g1（窗口） | PASS | 373／0 |
| **final** | **PASS** | 43 结果精确集合＋精确状态；`declared_failures:null`、`superseded:null` |

- 合计 33 个运行 job **25,936 项、0 failures**，首跑即绿、无失败 run [已验证]。
- 保护 [已验证]：prepare 产品 diff 白名单（相对 `c231d27f` 的 7 文件集合不变）通过；sandbox HOME r/w 拒绝（home canary 前后）、输入不变、默认根 metadata 与基线一致、OS 监视路径一致、每 job 前后 `games:[]`；watchdog 未触发；一引擎串行。
- 窗口：loadavg 11.06 → 22.61（`window-conditions.json` 由 gate 记录事后汇总；本片未用 caffeinate），**非低负载，仅功能**。ft07ui 19,649（K4e 19,734）、pub_d 计数仍有运行时重复次数波动，0 failures，不作覆盖等价证明。
- 截图（`k4fshot-01/screens/`，`shots.json` 记录 toast/notice/历史文本）：`k4f-toast-notice-1280x720-100.png` SHA `294c423b…`；`k4f-history-1920x1080-150.png` `214e83bd…`；`k4f-toast-notice-1280x720-150.png` `0a39194a…`。人工目视：文字完整、未被状态栏遮挡、历史面板不透明可读。
- `SHA256SUMS.json`：2,190 文件（自身 SHA `dc17fe36…d02a`）；source/、inputs/、.godot、符号链接 57 不列、不提交（同 K4e）。旧证据各 run tracked 0 diff。

## 5. 测试迁移与 scope

- **K4d UI 断言迁移（`f38a5bf4`，test-only，3 处）**：K4d `K4d-ui-notice` 原读 notice 行里的 `成就已达成并保存：A01`。K4f 按派工把成就移出 notice 行（追加式 toast），故三条断言改读 toast 行（保存前无、保存后含 `成就已达成并保存：A01`、之后不重复），且前/后两条仍要求 notice 行不含“成就”；中间清理由 `fm.notice=""` 改为关闭 toast。严格度不降。
- **scope 变更**：无。产品只改派工列出的 4 个文件；未新增 UI 文件（历史面板复用 `ConfirmDialog`）。驱动新增 1 个窗口 job（截图需真实渲染；headless 无图像）。
- **派工字面差异（交 PM 裁）**：教程短名不在 FT-01 §7（只有 A01–A06），取自合同 v0.2.1 §5.2 表。

## 6. 设计取舍（交 PM 复核）

1. **toast 跨保存累积、关闭才清空**：未关闭时新完成并入同一 toast（稳定排序），不按时间堆叠；关闭不影响已存记录，历史随时可看。
2. **历史只列已保存完成项**（未达成不列），计数给出上界 6／8；不写“未完成”以免暗示 TUT-01..06/08 已可达成。
3. **门按场地且只看桥状态**：`pending` 时 Session 本已 HALTED、任何应用都被拒，门只提供明确文案；`queued` 只持续到当前 tick 作业结束（通常 1–2 帧）。经营队列本身仍保证 FIFO（记录先于其后排队的应用执行），门只是 UI 串行。
4. **`unrecorded` 不门控**：结果已明确（未记录），按派工只做明确提示；用户仍可应用（不计入 TUT-07）。
5. 图纸消息“游戏未改变”字样保留（K4e P3 #1 建议改写；ft07ui D02 断言依赖该字样，本片不动）。
6. `takeover()` 重新 `start()` 会清空未取队列与桥状态（已存进度不丢，只可能少一次提示）[推断，未专项]。

## 7. 未验证／保留

- 1920×1080@150% 由 1920×1080 的 SubViewport 离屏渲染（窗口 job 内），非真实 1920 物理窗口；Windows/其它 DPI 未跑。
- 通知历史面板的 Tab 焦点环：已接入现有模态焦点捕获分支（`_input` active=history），未专项键盘遍历测试；屏幕阅读器/可访问性未做。
- toast 无自动消失计时（只手动关闭）；动效/减弱动态未涉及。
- TUT-01..06/08、§5.1 教程动作/只读视图、A07、FT-10、FT-04/05 全量、自然新档、跨独立进程、性能/Windows/native/24h 未做；FT-06 不关闭。

## 8. P1／P2／P3（执行者自评，供 PM 参考，不作验收）

- P1：无已知。
- P2：教程短名来源与派工字面不一致（§5）；1920 物理窗口未跑。
- P3：toast 无自动消失；历史面板键盘遍历/可访问性未专项；takeover 清队列未专项；“游戏未改变”文案。

## 9. 交付

无 push／PR／merge；执行者不验收。交接：`P/docs/handoff/handoff-ft06-k4f-notification-ui-20261022.md`。
